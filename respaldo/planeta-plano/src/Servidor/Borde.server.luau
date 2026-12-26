-- El planeta da la vuelta: quien sale por un lado del mar entra por el opuesto.
-- La niebla de altamar (Cliente/Ambiente) tapa el cambio.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Estado = require(Compartido:WaitForChild("Estado"))
local Planeta = require(Compartido:WaitForChild("Planeta"))

local AVISO = 120 -- studs antes del borde donde se empieza a cargar el otro lado
local ENTRADA = 20 -- studs que quedan hasta el borde al salir por el otro lado

local cargado: { [Player]: Vector3 } = {}

-- A dónde lleva el borde desde aquí, o nil si todavía está más lejos que `margen`.
local function otroLado(punto: Vector3, margen: number): Vector3?
	local function eje(valor: number): number
		if math.abs(valor) < Planeta.BORDE - margen then
			return valor
		end
		return -math.sign(valor) * (Planeta.BORDE - ENTRADA)
	end
	local destino = Vector3.new(eje(punto.X), punto.Y, eje(punto.Z))
	return if destino ~= punto then destino else nil
end

local function revisar(jugador: Player)
	local personaje = jugador.Character
	if not personaje then
		return
	end
	local _, raiz = Estado.Vivo(personaje)
	if not raiz then
		return
	end
	local proximo = otroLado(raiz.Position, AVISO)
	if not proximo then
		cargado[jugador] = nil
		return
	end
	local antes = cargado[jugador]
	if not antes or (antes - proximo).Magnitude > AVISO then
		cargado[jugador] = proximo
		task.spawn(pcall, jugador.RequestStreamAroundAsync, jugador, proximo)
	end
	local destino = otroLado(raiz.Position, 0)
	if destino then
		personaje:PivotTo(personaje:GetPivot() + (destino - raiz.Position))
	end
end

Players.PlayerRemoving:Connect(function(jugador)
	cargado[jugador] = nil
end)

while true do
	for _, jugador in Players:GetPlayers() do
		revisar(jugador)
	end
	task.wait(0.2)
end
