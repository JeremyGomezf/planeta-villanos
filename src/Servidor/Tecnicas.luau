-- Los ataques propios de los enemigos y los jefes. Todos avisan con una pose antes de pegar.
-- Los números de cada uno están con su gente (ver Enemigos); aquí, lo que hace cada pieza.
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

type Combatiente = Combatiente.Combatiente

export type Tecnica = {
	Pieza: string,
	Pose: string, -- ver Cliente/Poses
	Aviso: number, -- lo que dura la pose antes de pegar
	Recuperacion: number, -- lo que tarda en poder hacer otra cosa
	Enfriamiento: number,
	Desde: number?, -- a qué distancia del rival la usa
	Hasta: number,
	Dano: number,
	[string]: any,
}

local LEJOS = 200 -- a los que estén a más de estos studs ni se les mira
local FIJO = 0.22 -- en lo último del aviso ya no gira: ahí se le puede esquivar
local VUELO = { 0.4, 1.4 } -- lo menos y lo más que tarda en caer lo que se lanza
local A_SU_LADO = 4 -- hasta dónde trae a quien atrae

local function frente(c: Combatiente): Vector3
	return Esfera.Frente(c.Raiz.CFrame, Esfera.Arriba(c.Raiz.Position))
end

-- "Atrae" son los segundos que tarda en traerlo a su lado; "Roba", la parte del daño que se
-- cura con él.
local function golpear(c: Combatiente, t: Tecnica, rival: Combatiente, origen: Vector3)
	local hacia = Esfera.Hacia(origen, rival.Raiz.Position)
	local afuera = if hacia.Magnitude > 1 then hacia.Unit else frente(c)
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
		c.Humanoide.Health += t.Dano * t.Roba
	end
end

-- Cada pieza avisa a los jugadores con un número: ellos dicen si les dio (ver Ataque).
local Pieza: { [string]: (Combatiente, Tecnica, BasePart) -> () } = {}

-- Un golpe amplio al frente.
function Pieza.Barrido(c, t)
	local numero = Ataque.Numerar()
	local desde, hacia = Zonas.Parado(c.Modelo), frente(c)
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
function Pieza.Onda(c, t)
	local numero = Ataque.Numerar()
	local desde = Zonas.Parado(c.Modelo)
	local centro = Zonas.Suelo(desde, 6) or desde
	Avisos.Efecto("Onda", {
		Personaje = c.Modelo,
		Centro = centro,
		Radio = t.Radio,
		Velocidad = t.Velocidad,
		Numero = numero,
	})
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

-- Corre en línea recta llevándose a quien encuentre. Si algo lo frena en seco, se aturde.
function Pieza.Embestida(c, t)
	local cuerpo = Cuerpo.De(c.Modelo)
	local marca = c.Interrupciones
	local hacia = frente(c)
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
	repeat
		hacia = Esfera.Plano(hacia, Esfera.Arriba(c.Raiz.Position)).Unit
		cuerpo.Mirar, cuerpo.Avance = hacia, hacia * t.Velocidad
		local desde, ahora = Zonas.Parado(c.Modelo), hacia
		for _, rival in Combatiente.Rivales(c, LEJOS) do
			if not revisados[rival] and Zonas.Barre(desde, ahora, rival.Raiz, t.Radio, t.Angulo) then
				revisados[rival] = true
				Ataque.Revisar(numero, rival, function(raiz, recorte)
					return Zonas.Barre(desde, ahora, raiz, t.Radio - recorte, t.Angulo)
				end)
			end
		end
		RunService.Heartbeat:Wait()
		lleva = os.clock() - inicio
		choca = lleva > 0.2
			and c.Raiz.AssemblyLinearVelocity.Magnitude < t.Velocidad * 0.35
			and Zonas.HayPared(desde, desde + hacia * (t.Radio + 2))
	until choca or lleva > dura or c.Interrupciones ~= marca or not Combatiente.Vivo(c)
	cuerpo.Avance = nil
	if choca then
		local suelo = Zonas.Suelo(Zonas.Parado(c.Modelo) + hacia * 3, 6)
		if suelo then
			Avisos.Efecto("Crater", { Posicion = suelo, Radio = 8 })
		end
		Dano.Quebrar(c, t.Choque)
	end
end

-- Lanza algo que cae donde está el rival o, si va corriendo, un poco por delante.
function Pieza.Lanzamiento(c, t, objetivo)
	-- Sale de encima del hombro: el servidor no ve la pose, así que no sabe dónde tiene la mano.
	local desde = c.Raiz.Position
		+ Esfera.Arriba(c.Raiz.Position) * c.Raiz.Size.Y * 1.1
		+ frente(c) * c.Raiz.Size.X / 2
	local hasta = objetivo.Position
	local segundos = math.clamp((hasta - desde).Magnitude / t.Velocidad, VUELO[1], VUELO[2])
	local arriba = Esfera.Arriba(hasta)
	hasta += Esfera.Plano(objetivo.AssemblyLinearVelocity, arriba) * segundos * math.random()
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
		for _, rival in Combatiente.Rivales(c, LEJOS) do
			Ataque.Revisar(numero, rival, function(raiz, recorte)
				return Zonas.Estalla(hasta, raiz, t.Radio - recorte)
			end)
		end
	end)
end

-- Salta hasta donde está el rival y al caer pega a su alrededor.
function Pieza.Salto(c, t, objetivo)
	local cuerpo = Cuerpo.De(c.Modelo)
	local marca = c.Interrupciones
	local hacia = Esfera.Hacia(c.Raiz.Position, objetivo.Position)
	local rumbo = if hacia.Magnitude > 1 then hacia.Unit else frente(c)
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
	local parado = Zonas.Puno(c.Modelo, frente(c))
	local suelo = Zonas.Suelo(parado, 6) or parado - Esfera.Arriba(parado) * 3
	Avisos.Efecto("Estallido", { Personaje = c.Modelo, Posicion = suelo, Radio = t.Radio, Numero = numero })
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
local function brotar(c: Combatiente, t: Tecnica, lugares: { Vector3 })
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

-- "EnFila" salen en línea recta hacia el rival. Si no, bajo los pies de los que estén cerca,
-- por turnos: quien no se mueve, los recibe todos.
function Pieza.Brotes(c, t)
	if t.EnFila then
		local lugares = {}
		local punto, hacia = Zonas.Parado(c.Modelo), frente(c)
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
			local rivales = Combatiente.Rivales(c, t.Hasta * 1.3)
			if #rivales == 0 or not Combatiente.Vivo(c) then
				return
			end
			local raiz = rivales[(i - 1) % #rivales + 1].Raiz
			-- Un poco por delante de quien va corriendo.
			local punto = raiz.Position + Esfera.Plano(raiz.AssemblyLinearVelocity, Esfera.Arriba(raiz.Position)) * 0.25
			local suelo = Zonas.Suelo(punto, 30)
			if suelo then
				brotar(c, t, { suelo })
			end
			task.wait(t.Cada)
		end
	end)
end

-- Un rayo recto, a la altura del rival. Se esquiva hacia un lado.
function Pieza.Haz(c, t, objetivo)
	local raiz, arriba = c.Raiz, Esfera.Arriba(c.Raiz.Position)
	local desde = raiz.Position + arriba * raiz.Size.Y * 0.3 + frente(c) * raiz.Size.X / 2
	local hacia = objetivo.Position - desde
	local lejos = math.max(Esfera.Plano(hacia, arriba).Magnitude, 4)
	local rumbo = (frente(c) * lejos + arriba * hacia:Dot(arriba)).Unit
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

local Tecnicas = {}

-- Una que ya esté lista y sirva a esa distancia, al azar.
function Tecnicas.Elegir(c: Combatiente, lista: { Tecnica }, distancia: number): Tecnica?
	local ahora = Estado.Ahora()
	local posibles = {}
	for _, t in lista do
		if distancia >= (t.Desde or 0) and distancia <= t.Hasta and ahora >= (c.Listas[t] or 0) then
			table.insert(posibles, t)
		end
	end
	return if #posibles > 0 then posibles[math.random(#posibles)] else nil
end

-- Se planta, hace la pose y sigue al rival con la vista. Dice si llegó al final sin que lo
-- interrumpieran.
function Tecnicas.Avisar(c: Combatiente, t: { [string]: any }, objetivo: BasePart?): boolean
	local cuerpo = Cuerpo.De(c.Modelo)
	local marca = c.Interrupciones
	cuerpo.Destino, cuerpo.Direccion = nil, Vector3.zero
	Combatiente.Exponer(c)
	Combatiente.Poner(c, "OcupadoHasta", t.Aviso + t.Recuperacion)
	Avisos.Efecto("Tecnica", {
		Personaje = c.Modelo,
		Pose = t.Pose,
		Aviso = t.Aviso,
		Sonido = t.Sonido,
		Lanza = if t.Pieza == "Lanzamiento" then t.Que else nil,
		Color = if t.Pieza == "Haz" then t.Color else nil,
		Radio = t.Radio,
	})
	local pega = os.clock() + t.Aviso
	while os.clock() < pega do
		if c.Interrupciones ~= marca or not Combatiente.Vivo(c) then
			cuerpo.Mirar = nil
			return false
		end
		if objetivo and pega - os.clock() > FIJO then
			local hacia = Esfera.Hacia(c.Raiz.Position, objetivo.Position)
			cuerpo.Mirar = if hacia.Magnitude > 1 then hacia.Unit else cuerpo.Mirar
		end
		RunService.Heartbeat:Wait()
	end
	return true
end

-- Hace la técnica de principio a fin.
function Tecnicas.Usar(c: Combatiente, t: Tecnica, objetivo: BasePart)
	local cuerpo = Cuerpo.De(c.Modelo)
	c.Listas[t] = Estado.Ahora() + t.Enfriamiento
	if Tecnicas.Avisar(c, t, objetivo) then
		local marca = c.Interrupciones
		Pieza[t.Pieza](c, t, objetivo)
		local fin = os.clock() + t.Recuperacion
		while os.clock() < fin and c.Interrupciones == marca and Combatiente.Vivo(c) do
			RunService.Heartbeat:Wait()
		end
	end
	cuerpo.Mirar = nil
end

return Tecnicas
