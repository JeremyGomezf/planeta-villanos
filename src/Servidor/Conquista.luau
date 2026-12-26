-- De quién es cada tierra con jefe. El bando que lo vence planta ahí su bandera y tiene que
-- quedarse a defenderla mientras sube, porque los de la tierra vienen a tirarla. Si llega arriba,
-- la tierra es suya: los campamentos pelean para el bando y cada tanto le dejan un frasco. La
-- pierde cuando otros vencen al jefe. Vale dentro de cada servidor.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Avisos = require(script.Parent.Avisos)
local Banderas = require(script.Parent.Banderas)
local Bandos = require(script.Parent.Bandos)
local Combatiente = require(script.Parent.Combatiente)
local Enemigos = require(script.Parent.Enemigos)
local Frascos = require(script.Parent.Frascos)
local IA = require(script.Parent.IA)
local Personajes = require(script.Parent.Personajes)
local Territorios = require(script.Parent.Territorios)

local SUBE = 120 -- segundos que tarda la bandera en llegar arriba
local EMPIEZA = 0.1 -- a qué altura se planta: lo que tarda en caer es lo que hay para llegar a ella
local CERCA = 45 -- studs a los que cuenta quien la defiende y quien la disputa
local DISPUTADA = 3 -- con rivales y sin nadie que la defienda, baja así de rápido
local OLEADAS = { 6, 45, 84 } -- en qué segundos vienen a tirarla
local DE_LEJOS = 42 -- desde dónde vienen
local APARTE = 15 -- a cuánto del lugar del jefe se planta, para que no le estorbe al volver
local TRIBUTO = 180 -- cada cuántos segundos le dejan un frasco al bando
local DEBILITA = 0.08 -- la vida que pierde cada jefe por cada otra tierra que tenga el mismo bando
local MINIMO = 0.6

type Tierra = {
	Dueno: string?,
	Bandera: Model?,
	Turno: number, -- cambia cada vez que la bandera es otra
}

local tierras: { [string]: Tierra } = {}
for nombre, territorio in Territorios do
	if territorio.Regentes then
		tierras[nombre] = { Turno = 0 }
	end
end

local Conquista = {}

function Conquista.Dueno(nombre: string): string?
	local tierra = tierras[nombre]
	return tierra and tierra.Dueno
end

-- A qué parte de su vida quedan los jefes de esa tierra: si un bando domina el mapa, es más
-- fácil quitarle lo que tiene.
function Conquista.Debilidad(nombre: string): number
	local dueno, otras = Conquista.Dueno(nombre), -1
	if not dueno then
		return 1
	end
	for _, tierra in tierras do
		otras += if tierra.Dueno == dueno then 1 else 0
	end
	return math.max(1 - DEBILITA * otras, MINIMO)
end

local function quitar(tierra: Tierra)
	tierra.Dueno = nil
	tierra.Turno += 1
	if tierra.Bandera then
		Avisos.Efecto("Llegada", { Posicion = tierra.Bandera:GetPivot().Position })
		tierra.Bandera:Destroy()
		tierra.Bandera = nil
	end
end

-- Los que están junto a la bandera: los del bando y los demás jugadores.
local function alrededor(lugar: Vector3, bando: string): (number, number)
	local propios, ajenos = 0, 0
	for _, jugador in Players:GetPlayers() do
		local c = Combatiente.Obtener(jugador.Character)
		if c and Combatiente.Vivo(c) and (c.Raiz.Position - lugar).Magnitude < CERCA then
			if c.Equipo == bando then
				propios += 1
			else
				ajenos += 1
			end
		end
	end
	return propios, ajenos
end

-- Dónde plantarla: cerca del jefe, a la vista y sin una pared en medio.
local function sitio(centro: Vector3): Vector3
	local ojos = centro + Esfera.Arriba(centro) * 4
	local giro = math.random() * 2 * math.pi
	for i = 1, 8 do
		local marco = Esfera.Marco(ojos) * CFrame.Angles(0, giro + i * math.pi / 4, 0)
		local suelo = Zonas.Suelo((marco * CFrame.new(0, 0, APARTE)).Position, 10)
		if suelo and not Zonas.HayPared(ojos, suelo + Esfera.Arriba(suelo) * 4) then
			return suelo
		end
	end
	return centro
end

-- Vienen algunos de los que cuidaban los campamentos.
local function oleada(nombre: string, lugar: Vector3, cuantos: number)
	local posibles = {}
	for _, campamento in Territorios[nombre].Campamentos do
		table.move(campamento, 3, #campamento, #posibles + 1, posibles)
	end
	local grupo: { [BasePart]: number } = setmetatable({}, { __mode = "k" }) :: any
	local giro = math.random() * 2 * math.pi
	for i = 1, cuantos do
		local miembro = Enemigos[posibles[math.random(#posibles)]]
		local marco = Esfera.Marco(lugar) * CFrame.Angles(0, giro + i * 0.35, 0)
		local punto = (marco * CFrame.new(0, 0, DE_LEJOS)).Position
		local suelo = Zonas.Suelo(punto + Esfera.Arriba(punto) * 15, 40)
		if not suelo then
			continue
		end
		local pies = suelo + Esfera.Arriba(suelo) * (Personajes.Altura(miembro.Diseno) + 0.5)
		local c = Personajes.Crear(miembro.Diseno, Esfera.Marco(pies, lugar - pies))
		if c then
			Avisos.Efecto("Llegada", { Posicion = pies })
			local forma = table.clone(miembro.Forma :: IA.Comportamiento)
			forma.Radio, forma.Correa, forma.Grupo = CERCA * 2, CERCA * 3, grupo
			forma.Centro = function()
				return lugar
			end
			IA.Pelear(c, forma)
			c.Humanoide.Died:Once(function()
				task.wait(4)
				c.Modelo:Destroy()
			end)
			task.delay(SUBE, function()
				if Combatiente.Vivo(c) then
					Avisos.Efecto("Llegada", { Posicion = c.Raiz.Position })
					c.Modelo:Destroy()
				end
			end)
		end
	end
end

-- La sube mientras la defiendan. Dice si llegó arriba.
local function izar(nombre: string, lugar: Vector3, bando: string): boolean
	local tierra = tierras[nombre]
	local turno, bandera = tierra.Turno, tierra.Bandera :: Model
	local parte, lleva, van = EMPIEZA, 0, 0
	while true do
		local segundos = task.wait(0.2)
		if tierra.Turno ~= turno then
			return false
		end
		local propios, ajenos = alrededor(lugar, bando)
		lleva += segundos
		if propios == 0 then
			parte -= segundos / SUBE * (if ajenos > 0 then DISPUTADA else 1)
		elseif ajenos == 0 then
			parte += segundos / SUBE
		end
		if parte <= 0 or parte >= 1 then
			return parte >= 1
		end
		Banderas.Subir(bandera, parte)
		if OLEADAS[van + 1] and lleva > OLEADAS[van + 1] and propios > 0 then
			van += 1
			task.spawn(oleada, nombre, lugar, math.min(propios + 1, 5))
		end
	end
end

-- Cayó su jefe. "bando" es el de quienes lo vencieron, si tienen; "centro", el suelo donde vive.
function Conquista.Disputar(nombre: string, centro: Vector3, bando: string?)
	local tierra = tierras[nombre]
	if tierra.Dueno ~= nil and tierra.Dueno == bando then
		return
	end
	if tierra.Dueno then
		Avisos.Decir(`{tierra.Dueno}: perdieron {nombre}.`)
	end
	quitar(tierra)
	if not bando then
		return
	end
	local turno, lugar = tierra.Turno, sitio(centro)
	tierra.Bandera = Banderas.Plantar(bando, lugar)
	Avisos.Efecto("Bandera", { Posicion = lugar })
	task.spawn(function()
		if not izar(nombre, lugar, bando) then
			if tierra.Turno == turno then
				quitar(tierra)
			end
			return
		end
		tierra.Dueno = bando
		Avisos.Efecto("Bandera", { Posicion = lugar, Arriba = true })
		Avisos.Decir(`{bando}: {nombre} es suya.`)
		while task.wait(TRIBUTO) and tierra.Turno == turno do
			if #game:GetService("Teams")[bando]:GetPlayers() == 0 then
				quitar(tierra)
				break
			end
			if alrededor(lugar, bando) > 0 then
				Frascos.Soltar(Frascos.AlAzar(), lugar, function(jugador)
					return Bandos.De(jugador) == bando
				end)
			end
		end
	end)
end

-- De quién fue la victoria: el bando con más gente entre los que pelearon.
function Conquista.Vencedor(jugadores: { Player }): string?
	local cuenta: { [string]: number } = {}
	local mejor: string? = nil
	for _, jugador in jugadores do
		local bando = Bandos.De(jugador)
		if bando then
			cuenta[bando] = (cuenta[bando] or 0) + 1
			if not mejor or cuenta[bando] > cuenta[mejor] then
				mejor = bando
			end
		end
	end
	return mejor
end

return Conquista
