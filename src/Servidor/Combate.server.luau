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
local Bandos = require(script.Parent.Bandos)
local Combatiente = require(script.Parent.Combatiente)
local Frascos = require(script.Parent.Frascos)
local Golpes = require(script.Parent.Golpes)
local Herramientas = require(script.Parent.Herramientas)
local Misiones = require(script.Parent.Misiones)
local Perfiles = require(script.Parent.Perfiles)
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

-- Gasta el frasco o la piedra que tiene en la mano. Si le pegan mientras tanto, no.
function acciones.Usar(c)
	local cosa = c.Modelo:FindFirstChildOfClass("Tool")
	if
		not cosa
		or not (cosa:GetAttribute("Suero") or cosa:GetAttribute("Piedra"))
		or not Estado.Libre(c.Modelo)
		or c.Modelo:GetAttribute("Bloqueando")
		or Estado.Activo(c.Modelo, "OcupadoHasta")
	then
		return
	end
	local bebe = cosa:GetAttribute("Suero") ~= nil
	Combatiente.Poner(c, "OcupadoHasta", Ajustes.Suero.Trago)
	Avisos.Efecto(if bebe then "Beber" else "Aprender", { Personaje = c.Modelo })
	local marca = c.Interrupciones
	task.wait(Ajustes.Suero.Trago)
	if c.Interrupciones ~= marca or not Combatiente.Vivo(c) or cosa.Parent ~= c.Modelo then
		return
	elseif bebe then
		Frascos.Beber(c, cosa)
	else
		Herramientas.Aprender(c, cosa)
	end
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
	if not vencido.Jugador then
		Misiones.Cayo(vencido)
	elseif ganador.Jugador and ganador.Jugador.Parent then
		local perfil = Perfiles.De(ganador.Jugador)
		perfil.Bajas += 1
		ganador.Jugador.leaderstats.Bajas.Value = perfil.Bajas
		Combatiente.SumarEscape(ganador, 100)
	end
end

-- Irse del juego a media pelea cuenta como perderla.
Players.PlayerRemoving:Connect(function(jugador)
	local c = Combatiente.DeJugador(jugador)
	if c and c.Humanoide.Health > 0 then
		Personajes.Acreditar(c)
	end
end)

-- El escape también vuelve solo, despacio.
task.spawn(function()
	while true do
		local segundos = task.wait(1)
		for _, jugador in Players:GetPlayers() do
			local c = Combatiente.Obtener(jugador.Character)
			if c and (c.Modelo:GetAttribute("Escape") or 0) < 100 then
				Combatiente.SumarEscape(c, segundos * Ajustes.Escape.PorSegundo)
			end
		end
	end
end)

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

-- Quien cae vuelve a la misma tierra, a uno de los dos puntos más cercanos que no tengan a
-- nadie al lado. Si están todos ocupados, al más cercano de otra.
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
	table.sort(aqui, function(a, b)
		return (a.Position - desde).Magnitude < (b.Position - desde).Magnitude
	end)
	jugador.RespawnLocation = if #aqui > 0 then aqui[math.random(math.min(#aqui, 2))] else mejor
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
	local c = Personajes.Preparar(personaje, { Equipo = Bandos.Equipo(jugador), Jugador = jugador })
	if c then
		task.spawn(pararEnSuPunto, jugador, personaje)
		Combatiente.Poner(c, "IntocableHasta", Ajustes.Proteccion.Aparecer)
		Herramientas.Dar(jugador)
		Frascos.AlAparecer(jugador, c)
		Herramientas.DarPiedras(jugador)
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
	task.spawn(function()
		bajas.Value = Perfiles.De(jugador).Bajas
	end)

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
