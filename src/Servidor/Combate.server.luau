-- Entrada de los jugadores al combate: prepara sus personajes, revisa lo que
-- piden, lleva la cuenta de bajas y elige dónde aparece cada quien.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Planeta = require(Compartido:WaitForChild("Planeta"))
local Ataque = require(script.Parent.Ataque)
local Avisos = require(script.Parent.Avisos)
local Combatiente = require(script.Parent.Combatiente)
local Frascos = require(script.Parent.Frascos)
local Golpes = require(script.Parent.Golpes)
local Herramientas = require(script.Parent.Herramientas)
local Personajes = require(script.Parent.Personajes)
local Piezas = require(script.Parent.Piezas)

type Combatiente = Combatiente.Combatiente

local RETRASO_MAXIMO = 0.25 -- segundos que se compensan a una conexión lenta
local ATRASO_MAXIMO = 28 -- studs que un jugador puede ir por delante de lo que ve el servidor
local LEJOS = 45 -- studs sin nadie cerca para que un punto de aparición esté libre

-- Un número o vector roto (NaN) nunca es igual a sí mismo.
local function numero(valor: any): number?
	return if type(valor) == "number" and valor == valor then valor else nil
end

local function punto(valor: any): Vector3?
	if typeof(valor) == "Vector3" and valor == valor and valor.Magnitude < 1e5 then
		return valor
	end
	return nil
end

local function horizontal(c: Combatiente, valor: any): Vector3?
	local v = punto(valor)
	v = v and Esfera.Plano(v, Esfera.Arriba(c.Raiz.Position))
	return if v and v.Magnitude > 0.01 then v.Unit else nil
end

-- Dónde está el jugador según su pantalla. Se acepta si queda cerca de donde lo
-- ve el servidor y sin una pared en medio.
local function posicion(c: Combatiente, valor: any): Vector3
	local actual = c.Raiz.Position
	local dicha = punto(valor)
	if dicha and (dicha - actual).Magnitude < ATRASO_MAXIMO then
		if not workspace:Raycast(actual, dicha - actual, Estado.SoloMapa()) then
			return dicha
		end
	end
	return actual
end

local function vista(datos: any, desde: Vector3): Ataque.Vista
	local vistos = {}
	if type(datos.Objetivos) == "table" then
		for _, modelo in datos.Objetivos do
			if typeof(modelo) == "Instance" then
				vistos[modelo] = true
			end
		end
	end
	return Ataque.VistaDeJugador(desde, vistos)
end

local acciones: { [string]: (Combatiente, any, number, Vector3) -> () } = {}

function acciones.Golpe(c, datos, momento, desde)
	local direccion = horizontal(c, datos.Direccion)
	if direccion then
		Golpes.Golpear(c, direccion, tostring(datos.Tipo), momento, desde)
	end
end

-- Llega en el instante en que un golpe o un poder da en el blanco.
function acciones.Conectar(c, datos, _momento, desde)
	Ataque.Conectar(c, vista(datos, desde))
end

-- Le dio un ataque de un personaje del juego.
function acciones.Recibir(c, datos)
	Ataque.Recibir(c, numero(datos.Numero) or 0)
end

function acciones.Embestir(c, datos, momento, desde)
	local direccion = horizontal(c, datos.Direccion)
	if direccion then
		Golpes.Embestir(c, vista(datos, desde), direccion, momento)
	end
end

function acciones.Bloquear(c, datos)
	Golpes.Bloquear(c, datos.Activo == true)
end

function acciones.Esquivar(c, datos, momento)
	local direccion = horizontal(c, datos.Direccion)
	if direccion then
		Golpes.Esquivar(c, tostring(datos.Tipo), direccion, momento)
	end
end

function acciones.Escapar(c, datos)
	Golpes.Escapar(c, horizontal(c, datos.Direccion) or c.Raiz.CFrame.RightVector)
end

function acciones.Poder(c, datos, momento)
	local objetivo = punto(datos.Objetivo)
	if objetivo then
		Piezas.Lanzar(c, tostring(datos.Id), objetivo, momento)
	end
end

function acciones.Beber(c)
	Frascos.Beber(c)
end

function acciones.Furia(c, _datos, _momento, desde)
	Piezas.Desatar(c, desde)
end

Avisos.Accion.OnServerEvent:Connect(function(jugador: Player, nombre: any, datos: any)
	local accion = if type(nombre) == "string" then acciones[nombre] else nil
	local c = Combatiente.Obtener(jugador.Character)
	if not accion or not c or type(datos) ~= "table" then
		return
	end
	local ahora = Estado.Ahora()
	local momento = math.clamp(numero(datos.Momento) or ahora, ahora - RETRASO_MAXIMO, ahora)
	accion(c, datos, momento, posicion(c, datos.Posicion))
end)

Personajes.AlVencer = function(ganador, vencido)
	if ganador.Jugador and vencido.Jugador then
		ganador.Jugador.leaderstats.Bajas.Value += 1
	end
end

local puntos: { [SpawnLocation]: Planeta.Tierra } = {}
for _, objeto in workspace:GetDescendants() do
	if objeto:IsA("SpawnLocation") then
		puntos[objeto] = Planeta.En(objeto.Position)
	end
end

local function estaLibre(lugar: SpawnLocation, jugador: Player): boolean
	for _, otro in Players:GetPlayers() do
		local _, raiz = nil, nil
		if otro.Character then
			_, raiz = Estado.Vivo(otro.Character)
		end
		local ocupado = raiz or otro.RespawnLocation
		if otro ~= jugador and ocupado and (lugar.Position - ocupado.Position).Magnitude < LEJOS then
			return false
		end
	end
	return true
end

-- Quien cae vuelve a la misma tierra, al azar entre los puntos que no tienen a
-- nadie cerca. Si están todos ocupados, al más cercano de otra.
local function elegirPunto(jugador: Player, desde: Vector3)
	local tierra = Planeta.En(desde)
	local aqui, mejor, menor = {}, jugador.RespawnLocation, math.huge
	for lugar, suya in puntos do
		if estaLibre(lugar, jugador) then
			local distancia = (lugar.Position - desde).Magnitude
			if suya == tierra then
				table.insert(aqui, lugar)
			elseif distancia < menor then
				mejor, menor = lugar, distancia
			end
		end
	end
	jugador.RespawnLocation = if #aqui > 0 then aqui[math.random(#aqui)] else mejor
end

-- Roblox avisa que hay personaje antes de colocarlo, y lo coloca derecho según el
-- mundo. Aquí se espera a que lo haga y se para en su punto según el planeta.
local function pararEnSuPunto(jugador: Player, personaje: Model)
	local limite = os.clock() + 1
	repeat
		RunService.Heartbeat:Wait()
	until personaje:GetPivot().Position.Magnitude > 1 or os.clock() > limite
	local lugar = jugador.RespawnLocation
	if lugar and personaje.Parent then
		personaje:PivotTo(lugar.CFrame * CFrame.new(0, 4, 0))
	end
end

local function alAparecer(jugador: Player, personaje: Model)
	local c = Personajes.Preparar(personaje, { Equipo = "Jugador" .. jugador.UserId, Jugador = jugador })
	if c then
		task.spawn(pararEnSuPunto, jugador, personaje)
		Combatiente.Poner(c, "IntocableHasta", Ajustes.Proteccion.Aparecer)
		Herramientas.Dar(jugador, personaje)
		Frascos.AlAparecer(jugador, c)
		c.Humanoide.Died:Once(function()
			local desde = c.Raiz.Position
			task.wait(Players.RespawnTime - 0.3)
			elegirPunto(jugador, desde)
		end)
	end
end

local function alEntrar(jugador: Player)
	elegirPunto(jugador, Planeta.LLEGADA)
	local marcador = Instance.new("Folder")
	marcador.Name = "leaderstats"
	local bajas = Instance.new("IntValue")
	bajas.Name = "Bajas"
	bajas.Parent = marcador
	marcador.Parent = jugador

	jugador.CharacterAdded:Connect(function(personaje)
		alAparecer(jugador, personaje)
	end)
	if jugador.Character then
		alAparecer(jugador, jugador.Character)
	end
end

Players.RespawnTime = 4
Players.PlayerAdded:Connect(alEntrar)
for _, jugador in Players:GetPlayers() do
	task.spawn(alEntrar, jugador)
end
