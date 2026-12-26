-- Los sonidos del cuerpo (pasos, saltos, chapuzones) los pone Roblox según el estado del
-- Humanoid. En este planeta le faltan dos cosas: el estado de los demás jugadores, que con
-- su máquina de estados apagada no llega por la red, y la fuerza de las caídas, que él
-- mide con el "arriba" del mundo. Aquí se deducen de lo que se ve.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))

local LEJOS = 150 -- desde aquí ya no se oye a nadie
local HOLGURA = 1 -- cuánto puede quedar el suelo por debajo de los pies
local HONDO = 1.6 -- con el agua más arriba que esto, nada: como en Compartido/Cuerpo

local Tipo = Enum.HumanoidStateType
local jugador = Players.LocalPlayer
local vistos: { [Model]: { Estado: Enum.HumanoidStateType, Baja: number } } = {}

local function deducir(humanoide: Humanoid, raiz: BasePart, sube: number, mapa: RaycastParams): Enum.HumanoidStateType
	if humanoide.Health <= 0 then
		return Tipo.Dead
	elseif humanoide.PlatformStand then
		return Tipo.Physics
	end
	local arriba = Esfera.Arriba(raiz.Position)
	local pies = humanoide.HipHeight + raiz.Size.Y / 2
	local pisa = workspace:Raycast(raiz.Position, -arriba * (pies + HOLGURA), mapa) ~= nil
	local hondo = -Esfera.Altura(raiz.Position)
	if hondo > -0.7 and not (pisa and hondo < HONDO) and Esfera.HayMar(raiz.Position) then
		return Tipo.Swimming
	elseif pisa then
		return Tipo.Running
	elseif sube > 5 and humanoide:GetState() ~= Tipo.Freefall then
		return Tipo.Jumping
	end
	return Tipo.Freefall
end

local function sonar(raiz: BasePart, nombre: string, volumen: number)
	local sonido = raiz:FindFirstChild(nombre)
	if sonido and sonido:IsA("Sound") and volumen > 0 then
		sonido.Volume = math.min(volumen, 1)
		sonido.TimePosition = 0
		sonido.Playing = true
	end
end

-- Al tocar el suelo o el agua, con los mismos volúmenes que usa Roblox.
local function caer(raiz: BasePart, estado: Enum.HumanoidStateType, baja: number)
	if estado == Tipo.Swimming then
		sonar(raiz, "Splash", 0.28 + (baja - 100) * 0.72 / 250)
	elseif estado == Tipo.Running and baja > 75 then
		sonar(raiz, "Landing", (baja - 50) / 50)
	end
end

RunService.Heartbeat:Connect(function()
	local oido = workspace.CurrentCamera.CFrame.Position
	local mapa: RaycastParams? = nil
	for _, otro in Players:GetPlayers() do
		local personaje = otro.Character
		local humanoide = personaje and personaje:FindFirstChildOfClass("Humanoid")
		local raiz = humanoide and humanoide.RootPart
		if not personaje or not humanoide or not raiz or (raiz.Position - oido).Magnitude > LEJOS then
			continue
		end

		local sube = raiz.AssemblyLinearVelocity:Dot(Esfera.Arriba(raiz.Position))
		local estado = humanoide:GetState()
		local visto = vistos[personaje]
		if not visto then
			vistos[personaje] = { Estado = estado, Baja = 0 }
			personaje.Destroying:Once(function()
				vistos[personaje] = nil
			end)
			if otro ~= jugador then
				humanoide:ChangeState(Tipo.Landed) -- el primer cambio de estado Roblox no lo anuncia
			end
			continue
		end
		if estado ~= visto.Estado then
			if visto.Estado == Tipo.Freefall then
				caer(raiz, estado, visto.Baja)
			end
			visto.Estado = estado
		end
		visto.Baja = -sube

		if otro ~= jugador then
			mapa = mapa or Estado.SoloMapa()
			local nuevo = deducir(humanoide, raiz, sube, mapa :: RaycastParams)
			if nuevo ~= estado then
				humanoide:ChangeState(nuevo)
			end
		end
	end
end)
