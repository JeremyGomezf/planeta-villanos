-- Lo que cada jugador conserva de una visita a otra: poderes, armas, frascos, bajas, a qué
-- jefes venció, su bando y sus misiones. Se guarda en los almacenes de Roblox cada dos minutos,
-- al salir y al cerrarse el servidor.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Armas = require(Compartido:WaitForChild("Armas"))
local Poderes = require(Compartido:WaitForChild("Poderes"))
local Sueros = require(Compartido:WaitForChild("Sueros"))

export type Perfil = {
	Barra: { string }, -- el poder que lleva en cada casilla
	Poderes: { [string]: boolean }, -- los que aprendió, los lleve o no
	Armas: { [string]: boolean },
	Frascos: { [string]: boolean }, -- los que no se ha bebido
	Suero: string?, -- el último que se bebió
	Bajas: number,
	Vencidos: { [string]: boolean }, -- a qué jefes
	Bando: string?,
	Misiones: { [string]: any },
}

local ALMACEN = "Jugadores"
local CADA = 120 -- segundos entre una guardada y otra
local INTENTOS = if RunService:IsStudio() then 1 else 5
local ABANDONADA = 180 -- segundos sin noticias de otro servidor para quitarle la partida

local perfiles: { [Player]: Perfil } = {}
-- De quiénes se pudo leer lo guardado. A los demás no se les guarda nada: se borraría lo suyo.
local leidos: { [Player]: boolean } = {}

local hay, almacen = pcall(function()
	return DataStoreService:GetDataStore(ALMACEN)
end)

local function nuevo(): Perfil
	local perfil: Perfil = {
		Barra = {},
		Poderes = {},
		Armas = {},
		Frascos = {},
		Bajas = 0,
		Vencidos = {},
		Misiones = {},
	}
	for id, poder in Poderes do
		if not poder.De then
			perfil.Poderes[id] = true
			perfil.Barra[poder.Orden] = id
		end
	end
	return perfil
end

-- Lo guardado, puesto sobre un perfil nuevo. Lo que ya no exista en el juego se queda fuera.
local function revisar(datos: any): Perfil
	local perfil = nuevo()
	local function copiar(campo: string, existe: { [string]: any }?)
		for id, valor in if type(datos[campo]) == "table" then datos[campo] else {} do
			if type(id) == "string" and (not existe or existe[id]) then
				(perfil :: any)[campo][id] = valor
			end
		end
	end
	copiar("Poderes", Poderes)
	copiar("Armas", Armas.Todas)
	copiar("Frascos", Sueros)
	copiar("Vencidos")
	copiar("Misiones")
	for casilla, id in if type(datos.Barra) == "table" then datos.Barra else {} do
		local poder = Poderes[id]
		if poder and poder.Orden == casilla and perfil.Poderes[id] then
			perfil.Barra[casilla] = id
		end
	end
	perfil.Suero = if Sueros[datos.Suero or ""] then datos.Suero else nil
	perfil.Bajas = tonumber(datos.Bajas) or 0
	perfil.Bando = if type(datos.Bando) == "string" then datos.Bando else nil
	return perfil
end

local function clave(jugador: Player): string
	return "Jugador" .. jugador.UserId
end

-- Mientras un servidor tiene a un jugador, los demás no leen lo suyo: esperan a que lo suelte.
local function sesion(): { [string]: any }
	return { Servidor = game.JobId, Hora = os.time() }
end

local function esDeOtro(datos: any): boolean
	local suya = datos and datos.Sesion
	return suya ~= nil and suya.Servidor ~= game.JobId and os.time() - suya.Hora < ABANDONADA
end

local function leer(jugador: Player): Perfil?
	for intento = 1, INTENTOS do
		local ocupado = false
		local bien, datos = pcall(function()
			return almacen:UpdateAsync(clave(jugador), function(antes: any)
				ocupado = esDeOtro(antes) and intento < INTENTOS
				if ocupado then
					return nil
				end
				antes = antes or {}
				antes.Sesion = sesion()
				return antes
			end)
		end)
		if bien and not ocupado then
			return revisar(datos)
		elseif intento < INTENTOS then
			task.wait(intento * 1.5)
		end
	end
	return nil
end

local function guardar(jugador: Player, alSalir: boolean)
	local perfil = perfiles[jugador]
	if not perfil or not leidos[jugador] then
		return
	end
	local datos = table.clone(perfil) :: any
	datos.Sesion = if alSalir then nil else sesion()
	for intento = 1, INTENTOS do
		if perfiles[jugador] ~= perfil then
			return -- mientras tanto se fue, y eso ya lo guardó
		end
		local bien = pcall(function()
			almacen:UpdateAsync(clave(jugador), function(antes: any)
				return if esDeOtro(antes) then nil else datos
			end)
		end)
		if bien then
			return
		end
		task.wait(intento)
	end
	warn("No se pudo guardar lo de " .. jugador.Name)
end

local function alEntrar(jugador: Player)
	if perfiles[jugador] then
		return
	end
	local perfil = if hay then leer(jugador) else nil
	if jugador.Parent then
		perfiles[jugador] = perfil or nuevo()
		leidos[jugador] = perfil ~= nil
		jugador:SetAttribute("SinGuardar", perfil == nil) -- se lo cuenta Cliente/Noticias
	end
end

local Perfiles = {}

-- El de un jugador. Si acaba de entrar, espera a que se lea.
function Perfiles.De(jugador: Player): Perfil
	while not perfiles[jugador] and jugador.Parent do
		task.wait()
	end
	return perfiles[jugador] or nuevo()
end

-- Tras algo que costó conseguir, sin esperar a la siguiente vuelta.
function Perfiles.Guardar(jugador: Player)
	task.spawn(guardar, jugador, false)
end

Players.PlayerAdded:Connect(alEntrar)
for _, jugador in Players:GetPlayers() do
	task.spawn(alEntrar, jugador)
end

local function alSalir(jugador: Player)
	guardar(jugador, true)
	perfiles[jugador], leidos[jugador] = nil, nil
end
Players.PlayerRemoving:Connect(alSalir)

game:BindToClose(function()
	local faltan = 0
	for jugador in perfiles do
		faltan += 1
		task.spawn(function()
			alSalir(jugador)
			faltan -= 1
		end)
	end
	while faltan > 0 do
		task.wait()
	end
end)

task.spawn(function()
	while true do
		task.wait(CADA)
		for jugador in table.clone(perfiles) do
			guardar(jugador, false)
		end
	end
end)

return Perfiles
