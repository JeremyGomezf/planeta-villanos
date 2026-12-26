-- Los campamentos de cada tierra (ver Territorios). Cada uno existe solo mientras hay algún
-- jugador cerca, para no mover a cientos de personajes que nadie ve. Pelean para el bando que
-- tenga su tierra, si alguno la conquistó.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Planeta = require(Compartido:WaitForChild("Planeta"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Bandos = require(script.Parent.Bandos)
local Combatiente = require(script.Parent.Combatiente)
local Conquista = require(script.Parent.Conquista)
local Enemigos = require(script.Parent.Enemigos)
local Frascos = require(script.Parent.Frascos)
local Herramientas = require(script.Parent.Herramientas)
local IA = require(script.Parent.IA)
local Perfiles = require(script.Parent.Perfiles)
local Personajes = require(script.Parent.Personajes)
local Territorios = require(script.Parent.Territorios)

local CERCA, LEJOS = 260, 340 -- studs a los que un campamento aparece y desaparece
local MAXIMO = 80 -- enemigos a la vez en todo el servidor
local REAPARECER = 45 -- segundos que tarda en volver cada uno
local ESPACIO = 35 -- nadie vuelve con un jugador más cerca que esto
local CAIDO = 4 -- segundos que se queda el cuerpo en el suelo
local ARMA = 0.2 -- probabilidad de que deje su arma a quien no la tenga
local ALTO = 60 -- desde qué altura se busca el suelo; más arriba, en Ciudad Doble, cuelga la otra ciudad
local HONDO = 110 -- y hasta qué profundidad: El Hueco es un pozo

type Puesto = {
	Quien: string,
	Lugar: Vector3, -- donde está de pie; se pasea por ahí
	Ocupante: Combatiente.Combatiente?,
	Vuelve: number, -- la hora en que se puede volver a ocupar
}

type Campamento = {
	Tierra: string,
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

for tierra, territorio in Territorios do
	for _, datos in territorio.Campamentos do
		local punto = Planeta.Punto(tierra, datos[1], datos[2])
		local alto = territorio.Alto or ALTO
		local suelo = Zonas.Suelo(punto + Esfera.Arriba(punto) * alto, alto + HONDO)
		if not suelo then
			warn("No hay dónde poner un campamento en " .. tierra)
			continue
		end
		local centro = suelo + Esfera.Arriba(suelo) * 3
		local campamento: Campamento = {
			Tierra = tierra,
			Centro = centro,
			Puestos = {},
			Activo = false,
			Grupo = setmetatable({}, { __mode = "k" }) :: any,
		}
		for i = 3, #datos do
			local giro = 2 * math.pi * i / (#datos - 2)
			table.insert(campamento.Puestos, {
				Quien = datos[i],
				Lugar = lugarCerca(centro, giro, 5 + #datos * 0.7),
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

-- Para quién pelean ahora.
local function alistar(campamento: Campamento, puesto: Puesto)
	local c = puesto.Ocupante
	local equipo = Conquista.Dueno(campamento.Tierra) or Enemigos[puesto.Quien].Diseno.Equipo
	if c and c.Equipo ~= equipo then
		Combatiente.CambiarEquipo(c, equipo)
	end
end

local function ocupar(campamento: Campamento, puesto: Puesto)
	local miembro = Enemigos[puesto.Quien]
	local lugar = puesto.Lugar + Esfera.Arriba(puesto.Lugar) * (Personajes.Altura(miembro.Diseno) - 2)
	local c = Personajes.Crear(
		miembro.Diseno,
		Esfera.Marco(lugar, campamento.Centro - lugar) * CFrame.Angles(0, math.random() * 2, 0)
	)
	if not c then
		return
	end
	puesto.Ocupante = c
	vivos += 1
	alistar(campamento, puesto)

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
		local jugador = c.UltimoAtacante and c.UltimoAtacante.Jugador
		if jugador then
			local suerte, arma = Bandos.Suerte(jugador), miembro.Arma
			if arma and math.random() < ARMA * suerte and not Perfiles.De(jugador).Armas[arma] then
				Herramientas.SoltarArma(arma, c.Raiz.Position)
			elseif math.random() < (miembro.Suero or 0) * suerte then
				Frascos.Soltar(Frascos.AlAzar(), c.Raiz.Position)
			end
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
				alistar(campamento, puesto)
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
