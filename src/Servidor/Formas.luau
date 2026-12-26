-- Lo que hace cada pieza de ataque. Las usan los ataques de los enemigos y los jefes (ver
-- Tecnicas) y los poderes de los jugadores (ver Piezas). Cada una avisa a los jugadores con un
-- número: ellos dicen si les dio (ver Ataque).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Cuerpo = require(Compartido:WaitForChild("Cuerpo"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Ataque = require(script.Parent.Ataque)
local Avisos = require(script.Parent.Avisos)
local Combatiente = require(script.Parent.Combatiente)
local Dano = require(script.Parent.Dano)
local Rompible = require(script.Parent.Rompible)

type Combatiente = Combatiente.Combatiente

-- Los números de una pieza: los de una técnica o los de un poder.
type Numeros = { Pieza: string, Dano: number, [string]: any }

-- De dónde sale un ataque y a dónde va.
export type Tiro = {
	Desde: Vector3, -- donde está parado, a la altura del centro de un jugador
	Hacia: Vector3, -- al ras del suelo
	Hasta: Vector3, -- el punto al que apunta
	Rival: BasePart?, -- a quién apunta un personaje del juego: si corre, le calcula por delante
}

local LEJOS = 200 -- a los que estén a más de estos studs ni se les mira
local VUELO = { 0.4, 1.4 } -- lo menos y lo más que tarda en caer lo que se lanza
local A_SU_LADO = 4 -- hasta dónde trae a quien atrae
local BUSCA = 24 -- lo que brota bajo los pies elige entre los que estén así de cerca del punto

-- "Atrae" son los segundos que tarda en traerlo a su lado; "Roba", la parte del daño que se
-- cura con él.
local function golpear(c: Combatiente, t: Numeros, rival: Combatiente, origen: Vector3)
	local hacia = Esfera.Hacia(origen, rival.Raiz.Position)
	local afuera = if hacia.Magnitude > 1
		then hacia.Unit
		else Esfera.Frente(c.Raiz.CFrame, Esfera.Arriba(c.Raiz.Position))
	local empuje = afuera * (t.Lejos or 0) + Esfera.Arriba(rival.Raiz.Position) * (t.Arriba or 0)
	if t.Atrae then
		empuje -= afuera * math.max(hacia.Magnitude - A_SU_LADO - c.Raiz.Size.X / 2, 0) / t.Atrae
	end
	local resultado = Dano.Golpear(c, rival, {
		Dano = t.Dano,
		Origen = origen,
		Aturdir = t.Aturdir,
		Derribo = t.Derribo,
		Empuje = empuje,
		Dura = t.Atrae,
		RompeGuardia = t.RompeGuardia,
		Fuerte = true,
	})
	if t.Roba and resultado == "Dado" then
		c.Humanoide.Health = math.min(c.Humanoide.Health + t.Dano * t.Roba, c.Humanoide.MaxHealth)
	end
end

-- El centro de su cuerpo. El de un jugador, según su pantalla.
local function centroDe(c: Combatiente, tiro: Tiro): Vector3
	return if c.Jugador then tiro.Desde else c.Raiz.Position
end

local Formas: { [string]: (Combatiente, Numeros, Tiro) -> () } = {}

-- Un golpe amplio al frente.
function Formas.Barrido(c, t, tiro)
	local numero = Ataque.Numerar()
	local desde, hacia = tiro.Desde, tiro.Hacia
	Avisos.Efecto("Barrido", {
		Personaje = c.Modelo,
		Hacia = hacia,
		Radio = t.Radio,
		Angulo = t.Angulo,
		Que = t.Que,
		Numero = numero,
	})
	if t.Grieta then
		local suelo = Zonas.Suelo(desde + hacia * t.Radio * 0.6, 6)
		if suelo then
			Avisos.Efecto("Crater", { Posicion = suelo, Radio = t.Grieta })
		end
	end
	if t.Grieta or t.Radio > 12 then
		Rompible.Golpear(desde + hacia * t.Radio * 0.6, t.Radio * 0.5, desde)
	end
	Ataque.Abrir(numero, 0, function(rival)
		golpear(c, t, rival, desde)
	end)
	for _, rival in Combatiente.Rivales(c, LEJOS) do
		Ataque.Revisar(numero, rival, function(raiz, recorte)
			return Zonas.Barre(desde, hacia, raiz, t.Radio - recorte, t.Angulo)
		end)
	end
end

-- Una onda que se abre por el suelo. A quien esté en el aire le pasa por debajo.
function Formas.Onda(c, t, tiro)
	local numero = Ataque.Numerar()
	local desde = tiro.Desde
	local centro = Zonas.Suelo(desde, 6) or desde
	Avisos.Efecto("Onda", {
		Personaje = c.Modelo,
		Centro = centro,
		Radio = t.Radio,
		Velocidad = t.Velocidad,
		Numero = numero,
	})
	Rompible.Golpear(centro, t.Radio * 0.6, centro)
	Ataque.Abrir(numero, t.Radio / t.Velocidad, function(rival)
		golpear(c, t, rival, desde)
	end)
	for _, rival in Combatiente.Rivales(c, LEJOS) do
		local tarda = Esfera.Hacia(centro, rival.Raiz.Position).Magnitude / t.Velocidad
		task.delay(tarda, Ataque.Revisar, numero, rival, function(raiz, recorte)
			return Zonas.Moja(centro, raiz, t.Radio - recorte)
		end)
	end
end

-- Corre en línea recta llevándose a quien encuentre. Si algo lo frena en seco, se aturde. A un
-- jugador lo mueve su pantalla (ver Cliente/Movimiento); los demás no se tiran por un barranco.
function Formas.Embestida(c, t, tiro)
	local cuerpo = Cuerpo.De(c.Modelo)
	local marca = c.Interrupciones
	local hacia = tiro.Hacia
	local dura = t.Largo / t.Velocidad
	local numero = Ataque.Numerar()
	Avisos.Efecto("Embestida", {
		Personaje = c.Modelo,
		Segundos = dura,
		Velocidad = t.Velocidad,
		Radio = t.Radio,
		Angulo = t.Angulo,
		Que = t.Que,
		Numero = numero,
	})
	Ataque.Abrir(numero, dura, function(rival)
		golpear(c, t, rival, Zonas.Parado(c.Modelo) - hacia * t.Radio)
	end)
	local revisados: { [Combatiente]: boolean } = {}
	local inicio, lleva, choca = os.clock(), 0, false
	local rompe = 0
	repeat
		hacia = Esfera.Plano(hacia, Esfera.Arriba(c.Raiz.Position)).Unit
		if cuerpo then
			cuerpo.Mirar, cuerpo.Avance = hacia, hacia * t.Velocidad
		end
		local desde, ahora = Zonas.Parado(c.Modelo), hacia
		for _, rival in Combatiente.Rivales(c, LEJOS) do
			if not revisados[rival] and Zonas.Barre(desde, ahora, rival.Raiz, t.Radio, t.Angulo) then
				revisados[rival] = true
				Ataque.Revisar(numero, rival, function(raiz, recorte)
					return Zonas.Barre(desde, ahora, raiz, t.Radio - recorte, t.Angulo)
				end)
			end
		end
		if t.Radio > 6 and os.clock() > rompe then
			rompe = os.clock() + 0.12
			Rompible.Golpear(desde + hacia * t.Radio, t.Radio * 0.6, desde)
		end
		RunService.Heartbeat:Wait()
		lleva = os.clock() - inicio
		choca = lleva > 0.2
			and c.Raiz.AssemblyLinearVelocity.Magnitude < t.Velocidad * 0.35
			and Zonas.HayPared(desde, desde + hacia * (t.Radio + 2))
	until choca
		or lleva > dura
		or (cuerpo and Zonas.HayBarranco(desde + hacia * (t.Radio / 2 + 3)))
		or c.Interrupciones ~= marca
		or not Combatiente.Vivo(c)
	if cuerpo then
		cuerpo.Avance = nil
	end
	if choca then
		local suelo = Zonas.Suelo(Zonas.Parado(c.Modelo) + hacia * 3, 6)
		if suelo then
			Avisos.Efecto("Crater", { Posicion = suelo, Radio = 8 })
		end
		if t.Choque then
			Dano.Quebrar(c, t.Choque)
		end
	end
end

-- Lanza algo que cae donde está el rival o, si va corriendo, un poco por delante.
function Formas.Lanzamiento(c, t, tiro)
	-- Sale de encima del hombro: el servidor no ve la pose, así que no sabe dónde tiene la mano.
	local centro = centroDe(c, tiro)
	local desde = centro + Esfera.Arriba(centro) * c.Raiz.Size.Y * 1.1 + tiro.Hacia * c.Raiz.Size.X / 2
	local hasta = tiro.Hasta
	local segundos = math.clamp((hasta - desde).Magnitude / t.Velocidad, VUELO[1], VUELO[2])
	local arriba = Esfera.Arriba(hasta)
	if tiro.Rival then
		hasta += Esfera.Plano(tiro.Rival.AssemblyLinearVelocity, arriba) * segundos * math.random()
	end
	local pared = workspace:Raycast(desde, hasta - desde, Estado.SoloMapa())
	hasta = if pared then pared.Position else Zonas.Suelo(hasta, 40) or hasta
	local numero = Ataque.Numerar()
	Avisos.Efecto("Proyectil", {
		Personaje = c.Modelo,
		Desde = desde,
		Hasta = hasta,
		Que = t.Que,
		Segundos = segundos,
		Radio = t.Radio,
		Numero = numero,
	})
	Ataque.Abrir(numero, segundos, function(rival)
		golpear(c, t, rival, hasta)
	end)
	task.delay(segundos, function()
		if t.Radio > 6 then
			Rompible.Golpear(hasta, t.Radio * 0.8, desde)
		end
		for _, rival in Combatiente.Rivales(c, LEJOS) do
			Ataque.Revisar(numero, rival, function(raiz, recorte)
				return Zonas.Estalla(hasta, raiz, t.Radio - recorte)
			end)
		end
	end)
end

-- Salta hasta donde está el rival y al caer pega a su alrededor.
function Formas.Salto(c, t, tiro)
	if Zonas.HayBarranco(tiro.Hasta) then
		return
	end
	local cuerpo = Cuerpo.De(c.Modelo)
	local marca = c.Interrupciones
	local hacia = Esfera.Hacia(c.Raiz.Position, tiro.Hasta)
	local rumbo = if hacia.Magnitude > 1 then hacia.Unit else tiro.Hacia
	cuerpo.Mirar = rumbo
	cuerpo.Avance = rumbo * math.min(hacia.Magnitude, t.Hasta) / t.Segundos
	cuerpo:Brincar(Esfera.GRAVEDAD * t.Segundos / 2)
	Avisos.Efecto("Salto", { Personaje = c.Modelo, Radio = t.Radio })
	local inicio, lleva = os.clock(), 0
	repeat
		RunService.Heartbeat:Wait()
		lleva = os.clock() - inicio
		local cayo = lleva > 0.2 and cuerpo.Estado ~= "Aire"
	until cayo or lleva > t.Segundos * 1.6 or c.Interrupciones ~= marca or not Combatiente.Vivo(c)
	cuerpo.Avance = nil
	if c.Interrupciones ~= marca or not Combatiente.Vivo(c) then
		return
	end

	local numero = Ataque.Numerar()
	local parado = Zonas.Puno(c.Modelo, rumbo)
	local suelo = Zonas.Suelo(parado, 6) or parado - Esfera.Arriba(parado) * 3
	Avisos.Efecto("Estallido", { Personaje = c.Modelo, Posicion = suelo, Radio = t.Radio, Numero = numero })
	if t.Radio > 8 then
		Rompible.Golpear(suelo, t.Radio * 0.7, suelo)
	end
	Ataque.Abrir(numero, 0, function(rival)
		golpear(c, t, rival, suelo)
	end)
	for _, rival in Combatiente.Rivales(c, LEJOS) do
		Ataque.Revisar(numero, rival, function(raiz, recorte)
			return Zonas.Estalla(suelo, raiz, t.Radio - recorte)
		end)
	end
end

-- Lugares del suelo que se marcan y revientan un momento después, uno tras otro.
local function brotar(c: Combatiente, t: Numeros, lugares: { Vector3 })
	local numero = Ataque.Numerar()
	local cada = t.Cada or 0
	Avisos.Efecto("Brotes", {
		Personaje = c.Modelo,
		Lugares = lugares,
		Retraso = t.Retraso,
		Cada = cada,
		Radio = t.Radio,
		Que = t.Que,
		Color = t.Color,
		Numero = numero,
	})
	Ataque.Abrir(numero, t.Retraso + #lugares * cada, function(rival)
		golpear(c, t, rival, rival.Raiz.Position)
	end)
	for i, lugar in lugares do
		task.delay(t.Retraso + (i - 1) * cada, function()
			for _, rival in Combatiente.Rivales(c, LEJOS) do
				Ataque.Revisar(numero, rival, function(raiz, recorte)
					return Zonas.Estalla(lugar, raiz, t.Radio - recorte)
				end)
			end
		end)
	end
end

-- Entre quiénes elige lo que brota: los que están cerca de quien ataca o, si apunta un jugador,
-- los que están cerca de donde apuntó.
local function cercanos(c: Combatiente, t: Numeros, tiro: Tiro): { Combatiente }
	if tiro.Rival then
		return Combatiente.Rivales(c, t.Hasta * 1.3)
	end
	local lista = {}
	for _, rival in Combatiente.Rivales(c, LEJOS) do
		if (rival.Raiz.Position - tiro.Hasta).Magnitude < (t.Busca or BUSCA) then
			table.insert(lista, rival)
		end
	end
	table.sort(lista, function(a, b)
		return (a.Raiz.Position - tiro.Hasta).Magnitude < (b.Raiz.Position - tiro.Hasta).Magnitude
	end)
	return lista
end

-- "EnFila" salen en línea recta hacia el rival. Si no, bajo los pies de los que estén cerca,
-- por turnos: quien no se mueve, los recibe todos.
function Formas.Brotes(c, t, tiro)
	if t.EnFila then
		local lugares = {}
		local punto, hacia = tiro.Desde, tiro.Hacia
		for i = 1, t.Cuantos do
			punto += hacia * (if i == 1 then c.Raiz.Size.X / 2 + t.EnFila else t.EnFila)
			local suelo = Zonas.Suelo(punto + Esfera.Arriba(punto) * 6, 24)
			if not suelo then
				break
			end
			table.insert(lugares, suelo)
			punto = suelo + Esfera.Arriba(suelo) * 3
			hacia = Esfera.Plano(hacia, Esfera.Arriba(punto)).Unit
		end
		brotar(c, t, lugares)
		return
	end
	task.spawn(function()
		for i = 1, t.Cuantos do
			local rivales = cercanos(c, t, tiro)
			if (#rivales == 0 and tiro.Rival) or not Combatiente.Vivo(c) then
				return
			end
			local punto = tiro.Hasta
			if #rivales > 0 then
				-- Un poco por delante de quien va corriendo.
				local raiz = rivales[(i - 1) % #rivales + 1].Raiz
				punto = raiz.Position
					+ Esfera.Plano(raiz.AssemblyLinearVelocity, Esfera.Arriba(raiz.Position)) * 0.25
			end
			local suelo = Zonas.Suelo(punto, 30)
			if suelo then
				brotar(c, t, { suelo })
			end
			task.wait(t.Cada)
		end
	end)
end

-- Un rayo recto, a la altura del rival. Se esquiva hacia un lado.
function Formas.Haz(c, t, tiro)
	local centro = centroDe(c, tiro)
	local arriba = Esfera.Arriba(centro)
	local desde = centro + arriba * c.Raiz.Size.Y * 0.3 + tiro.Hacia * c.Raiz.Size.X / 2
	local hacia = tiro.Hasta - desde
	local lejos = math.max(Esfera.Plano(hacia, arriba).Magnitude, 4)
	local rumbo = (tiro.Hacia * lejos + arriba * hacia:Dot(arriba)).Unit
	local pared = workspace:Raycast(desde, rumbo * t.Largo, Estado.SoloMapa())
	local hasta = desde + rumbo * (if pared then pared.Distance else t.Largo)
	local numero = Ataque.Numerar()
	Avisos.Efecto("Haz", {
		Personaje = c.Modelo,
		Desde = desde,
		Hasta = hasta,
		Radio = t.Radio,
		Color = t.Color,
		Numero = numero,
	})
	Ataque.Abrir(numero, 0, function(rival)
		golpear(c, t, rival, desde)
	end)
	for _, rival in Combatiente.Rivales(c, LEJOS) do
		Ataque.Revisar(numero, rival, function(suya, recorte)
			return Zonas.Cruza(desde, hasta, suya, t.Radio - recorte)
		end)
	end
end

return Formas
