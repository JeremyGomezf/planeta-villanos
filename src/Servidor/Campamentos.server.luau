-- Los campamentos de la banda de El Casero en Metrópolis Rota. Cada uno existe solo
-- mientras hay algún jugador cerca, para no mover a cientos de personajes que nadie ve.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Planeta = require(Compartido:WaitForChild("Planeta"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Banda = require(script.Parent.Banda)
local Combatiente = require(script.Parent.Combatiente)
local Frascos = require(script.Parent.Frascos)
local IA = require(script.Parent.IA)
local Personajes = require(script.Parent.Personajes)

local CERCA, LEJOS = 260, 340 -- studs a los que un campamento aparece y desaparece
local MAXIMO = 60 -- enemigos a la vez en todo el servidor
local REAPARECER = 45 -- segundos que tarda en volver cada uno
local ESPACIO = 35 -- nadie vuelve con un jugador más cerca que esto
local CAIDO = 4 -- segundos que se queda el cuerpo en el suelo
local TECHO = 60 -- desde qué altura se busca el suelo; más arriba cuelga la otra ciudad

-- Dónde está cada uno, en studs al este y al norte del centro de su tierra, y quiénes son.
-- A menos de 160 studs de un jefe se meterían en su pelea.
-- Las Colinas Tranquilas no tienen: ahí nadie molesta.
local CAMPAMENTOS: { [string]: { { any } } } = {
	["Ciudad Doble"] = {
		{ 140, 60, "Cobrador", "Cobrador", "Ladrillero" },
		{ -228, 102, "Cobrador", "Cobrador", "Ladrillero", "Portero" },
		{ 24, -264, "Cobrador", "Cobrador", "Cobrador" },
		{ -72, 246, "Ladrillero", "Ladrillero", "Portero" },
		{ 204, 168, "Cobrador", "Cobrador", "Ladrillero", "Portero" },
	},
	["Ciudad Vigilada"] = {
		{ 150, 174, "Cobrador", "Cobrador", "Portero" },
		{ -30, -210, "Cobrador", "Cobrador", "Ladrillero" },
		{ 222, -24, "Cobrador", "Ladrillero", "Ladrillero" },
		{ -198, 102, "Cobrador", "Cobrador", "Cobrador", "Portero" },
	},
	["La Cúspide"] = {
		{ 84, 144, "Cobrador", "Cobrador", "Portero" },
		{ -216, 90, "Cobrador", "Cobrador", "Ladrillero" },
		{ -168, -168, "Portero", "Portero" },
	},
	["Bosque de Piedra"] = {
		{ -198, -60, "Cobrador", "Cobrador", "Ladrillero", "Portero" },
		{ 120, -102, "Cobrador", "Cobrador", "Cobrador" },
		{ -114, 156, "Ladrillero", "Ladrillero", "Cobrador" },
		{ 168, 48, "Cobrador", "Cobrador", "Portero" },
	},
	["Colina de los Telones"] = {
		{ 0, 156, "Cobrador", "Cobrador", "Ladrillero" },
		{ 114, 120, "Cobrador", "Cobrador", "Portero" },
		{ -72, 60, "Cobrador", "Ladrillero", "Ladrillero" },
	},
	["Ciudad Jardín"] = {
		{ 114, 72, "Cobrador", "Cobrador", "Ladrillero" },
		{ -18, -132, "Cobrador", "Cobrador", "Portero" },
		{ -168, 72, "Cobrador", "Cobrador", "Cobrador" },
	},
	["Ciudad Ley"] = {
		{ 66, 12, "Cobrador", "Cobrador", "Portero" },
		{ -12, -174, "Cobrador", "Cobrador", "Ladrillero" },
		{ 186, 30, "Cobrador", "Cobrador", "Cobrador" },
	},
	["Villa Miniatura"] = {
		{ -66, -120, "Cobrador", "Cobrador", "Ladrillero" },
		{ 72, -126, "Cobrador", "Portero" },
		{ 114, 60, "Cobrador", "Cobrador", "Cobrador" },
	},
	["Patio de Demolición"] = {
		{ -18, -60, "Ladrillero", "Ladrillero", "Portero" },
		{ -72, 126, "Ladrillero", "Cobrador", "Cobrador" },
		{ -162, 24, "Ladrillero", "Ladrillero", "Portero", "Portero" },
	},
}

type Puesto = {
	Quien: string,
	Lugar: Vector3, -- donde está de pie; se pasea por ahí
	Ocupante: Combatiente.Combatiente?,
	Vuelve: number, -- la hora en que se puede volver a ocupar
}

type Campamento = {
	Centro: Vector3,
	Puestos: { Puesto },
	Activo: boolean,
	Grupo: { [BasePart]: number }, -- lo comparten todos (ver IA)
}

local campamentos: { Campamento } = {}
local vivos = 0

-- Un sitio donde se pueda estar de pie alrededor del centro.
local function lugarCerca(centro: Vector3, giro: number, lejos: number): Vector3
	local punto = (Esfera.Marco(centro) * CFrame.Angles(0, giro, 0) * CFrame.new(0, 0, lejos)).Position
	local suelo = Zonas.Suelo(punto + Esfera.Arriba(punto) * 4, 10)
	local parado = suelo and suelo + Esfera.Arriba(suelo) * 3
	return if parado and not Zonas.HayPared(centro, parado) then parado else centro
end

for tierra, lista in CAMPAMENTOS do
	for _, datos in lista do
		local punto = Planeta.Punto(tierra, datos[1], datos[2])
		local suelo = Zonas.Suelo(punto + Esfera.Arriba(punto) * TECHO, TECHO + 30)
		if not suelo then
			warn("No hay dónde poner un campamento en " .. tierra)
			continue
		end
		local centro = suelo + Esfera.Arriba(suelo) * 3
		local campamento: Campamento = {
			Centro = centro,
			Puestos = {},
			Activo = false,
			Grupo = setmetatable({}, { __mode = "k" }) :: any,
		}
		for i = 3, #datos do
			local giro = 2 * math.pi * i / (#datos - 2)
			table.insert(campamento.Puestos, {
				Quien = datos[i],
				Lugar = lugarCerca(centro, giro, 7),
				Vuelve = 0,
			})
		end
		table.insert(campamentos, campamento)
	end
end

local function jugadorMasCercano(punto: Vector3): number
	local menor = math.huge
	for _, jugador in Players:GetPlayers() do
		if jugador.Character then
			menor = math.min(menor, (jugador.Character:GetPivot().Position - punto).Magnitude)
		end
	end
	return menor
end

local function ocupar(campamento: Campamento, puesto: Puesto)
	local miembro = Banda[puesto.Quien]
	local arriba = Esfera.Arriba(puesto.Lugar)
	local c = Personajes.Crear(
		miembro.Diseno,
		Esfera.Marco(puesto.Lugar + arriba, campamento.Centro - puesto.Lugar) * CFrame.Angles(0, math.random() * 2, 0)
	)
	if not c then
		return
	end
	puesto.Ocupante = c
	vivos += 1

	-- Mientras no hay nadie, cambia de sitio de vez en cuando.
	local paseo, cambia = puesto.Lugar, os.clock() + math.random(4, 14)
	local forma = table.clone(miembro.Forma :: IA.Comportamiento)
	forma.Grupo = campamento.Grupo
	forma.Centro = function()
		if os.clock() > cambia then
			cambia = os.clock() + math.random(6, 16)
			paseo = lugarCerca(campamento.Centro, math.random() * 2 * math.pi, math.random(4, 13))
		end
		return paseo
	end
	IA.Pelear(c, forma)

	c.Humanoide.Died:Once(function()
		puesto.Vuelve = os.clock() + REAPARECER
		if c.UltimoAtacante and c.UltimoAtacante.Jugador and math.random() < (miembro.Suero or 0) then
			Frascos.Soltar(Frascos.AlAzar(), c.Raiz.Position)
		end
		task.wait(CAIDO)
		c.Modelo:Destroy()
	end)
	c.Modelo.Destroying:Once(function()
		vivos -= 1
		puesto.Ocupante = nil
	end)
end

while true do
	for _, campamento in campamentos do
		local distancia = jugadorMasCercano(campamento.Centro)
		if campamento.Activo and distancia > LEJOS then
			campamento.Activo = false
			for _, puesto in campamento.Puestos do
				if puesto.Ocupante then
					puesto.Ocupante.Modelo:Destroy()
				end
			end
		elseif distancia < CERCA then
			campamento.Activo = true
			for _, puesto in campamento.Puestos do
				if
					not puesto.Ocupante
					and os.clock() > puesto.Vuelve
					and vivos < MAXIMO
					and jugadorMasCercano(puesto.Lugar) > ESPACIO
				then
					ocupar(campamento, puesto)
				end
			end
		end
	end
	task.wait(1)
end
