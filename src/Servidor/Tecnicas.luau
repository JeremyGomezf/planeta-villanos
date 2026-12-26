-- Los ataques propios de los enemigos y los jefes. Todos avisan con una pose antes de pegar.
-- Los números de cada uno están en Banda; aquí está lo que hace cada pieza.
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

local function frente(c: Combatiente): Vector3
	return Esfera.Frente(c.Raiz.CFrame, Esfera.Arriba(c.Raiz.Position))
end

local function golpear(c: Combatiente, t: Tecnica, rival: Combatiente, origen: Vector3)
	local hacia = Esfera.Hacia(origen, rival.Raiz.Position)
	local afuera = if hacia.Magnitude > 1 then hacia.Unit else frente(c)
	Dano.Golpear(c, rival, {
		Dano = t.Dano,
		Origen = origen,
		Aturdir = t.Aturdir,
		Derribo = t.Derribo,
		Empuje = afuera * (t.Lejos or 0) + Esfera.Arriba(rival.Raiz.Position) * (t.Arriba or 0),
		RompeGuardia = t.RompeGuardia,
		Fuerte = true,
	})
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
		Que = t.Que,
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
