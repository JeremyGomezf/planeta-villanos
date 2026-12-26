-- Fijar a un enemigo: la cámara lo sigue, tu personaje lo mira y los ataques van
-- hacia él.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Camara = require(script.Parent:WaitForChild("Camara"))

local jugador = Players.LocalPlayer

local fijado: BasePart? = nil

-- Un punto blanco sobre el enemigo fijado.
local marca = Instance.new("BillboardGui")
marca.Name = "Fijado"
marca.Size = UDim2.fromOffset(8, 8)
marca.AlwaysOnTop = true
marca.Enabled = false
marca.ResetOnSpawn = false
local punto = Instance.new("Frame")
punto.Size = UDim2.fromScale(1, 1)
punto.BackgroundColor3 = Color3.new(1, 1, 1)
punto.Parent = marca
local redondo = Instance.new("UICorner")
redondo.CornerRadius = UDim.new(1, 0)
redondo.Parent = punto
marca.Parent = jugador:WaitForChild("PlayerGui")

local function fijar(enemigo: BasePart?)
	fijado = enemigo
	marca.Adornee = enemigo
	marca.Enabled = enemigo ~= nil
	Camara.Seguir(enemigo)
end

-- El enemigo a la vista más cercano al centro de la pantalla. Dos studs de
-- distancia pesan lo mismo que un grado, para preferir al que tienes al lado.
local function buscar(personaje: Model): BasePart?
	local camara = workspace.CurrentCamera
	local arriba = Esfera.Arriba(camara.Focus.Position)
	local mirada = Esfera.Plano(camara.CFrame.LookVector, arriba)
	local mejor, menor = nil, math.huge
	for _, enemigo in Estado.Enemigos(personaje) do
		local hacia = enemigo.Position - camara.CFrame.Position
		local angulo = math.deg(mirada:Angle(Esfera.Plano(hacia, arriba)))
		local distancia = (enemigo.Position - camara.Focus.Position).Magnitude
		local puntaje = angulo + distancia / 2
		if
			angulo < Ajustes.Fijar.Angulo
			and distancia < Ajustes.Fijar.Alcance
			and puntaje < menor
			and not workspace:Raycast(camara.CFrame.Position, hacia, Estado.SoloMapa())
		then
			mejor, menor = enemigo, puntaje
		end
	end
	return mejor
end

local Fijar = {}

function Fijar.Objetivo(): BasePart?
	return fijado
end

function Fijar.Alternar()
	local personaje = jugador.Character
	fijar(if fijado or not personaje then nil else buscar(personaje))
end

-- Se suelta solo si alguno de los dos muere o si se aleja demasiado.
RunService.Heartbeat:Connect(function()
	if not fijado then
		return
	end
	local personaje = jugador.Character
	local enemigo = fijado.Parent
	if
		not personaje
		or not enemigo
		or not Estado.Vivo(personaje)
		or not Estado.Vivo(enemigo :: Model)
		or (fijado.Position - personaje:GetPivot().Position).Magnitude > Ajustes.Fijar.Perder
	then
		fijar(nil)
	end
end)

return Fijar
