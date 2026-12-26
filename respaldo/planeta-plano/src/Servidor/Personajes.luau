-- Prepara a cualquier personaje para pelear y crea los que controla el juego.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Estado = require(Compartido:WaitForChild("Estado"))
local Combatiente = require(script.Parent.Combatiente)
local Derribo = require(script.Parent.Derribo)

type Combatiente = Combatiente.Combatiente

-- Animaciones básicas de Roblox, libres para cualquier juego.
local ANIMACION_QUIETO = "rbxassetid://507766388"
local ANIMACION_CORRER = "rbxassetid://913376220"

local MEMORIA_ATAQUE = 10 -- segundos que cuenta el último ataque para la baja

export type Diseno = {
	Nombre: string,
	Color: Color3,
	Vida: number,
	Velocidad: number,
	Equipo: string,
	Dueno: Combatiente?,
	Fuerza: number?,
}

local Personajes = {}

-- Se llama con quien venció y quien cayó.
Personajes.AlVencer = nil :: ((Combatiente, Combatiente) -> ())?

function Personajes.Preparar(modelo: Model, opciones: Combatiente.Opciones): Combatiente?
	local c = Combatiente.Registrar(modelo, opciones)
	if not c then
		return nil
	end
	c.Humanoide.BreakJointsOnDeath = false
	c.Humanoide.Died:Once(function()
		Combatiente.Interrumpir(c)
		Derribo.Soltar(modelo, true)
		local culpable = c.UltimoAtacante
		if culpable and Personajes.AlVencer and Estado.Ahora() - c.MomentoAtacado < MEMORIA_ATAQUE then
			Personajes.AlVencer(culpable, c)
		end
	end)
	return c
end

local function animar(humanoide: Humanoid)
	local animador = humanoide:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoide)
	local function cargar(id: string, prioridad: Enum.AnimationPriority): AnimationTrack
		local animacion = Instance.new("Animation")
		animacion.AnimationId = id
		local pista = animador:LoadAnimation(animacion)
		pista.Priority = prioridad
		pista.Looped = true
		return pista
	end
	cargar(ANIMACION_QUIETO, Enum.AnimationPriority.Idle):Play()
	local correr = cargar(ANIMACION_CORRER, Enum.AnimationPriority.Movement)
	humanoide.Running:Connect(function(velocidad)
		if velocidad > 1 then
			if not correr.IsPlaying then
				correr:Play(0.15)
			end
			correr:AdjustSpeed(velocidad / 16)
		else
			correr:Stop(0.2)
		end
	end)
	humanoide.StateChanged:Connect(function(_, nuevo)
		if nuevo ~= Enum.HumanoidStateType.Running then
			correr:Stop(0.2)
		end
	end)
end

-- Armar un personaje tarda, así que se arma uno por color y luego se copia.
local moldes: { [string]: Model } = {}
local function molde(color: Color3): Model
	local clave = color:ToHex()
	if not moldes[clave] then
		local descripcion = Instance.new("HumanoidDescription")
		for _, parte in { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" } do
			(descripcion :: any)[parte .. "Color"] = color
		end
		moldes[clave] = Players:CreateHumanoidModelFromDescriptionAsync(descripcion, Enum.HumanoidRigType.R15)
	end
	return moldes[clave]
end

function Personajes.Crear(diseno: Diseno, lugar: CFrame): Combatiente?
	local modelo = molde(diseno.Color):Clone()
	modelo.Name = diseno.Nombre
	local humanoide = modelo:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoide.MaxHealth = diseno.Vida
	humanoide.Health = diseno.Vida
	humanoide.WalkSpeed = diseno.Velocidad
	humanoide.UseJumpPower = false
	-- Encima de la cabeza solo llevan nombre los jugadores; estos, nada más su vida.
	humanoide.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Subject
	humanoide.NameDisplayDistance = 0
	humanoide.HealthDisplayDistance = 60
	modelo:PivotTo(lugar)
	modelo.Parent = workspace
	-- Lo mueve siempre el servidor; si no, pasaría al jugador más cercano.
	local raiz = modelo:FindFirstChild("HumanoidRootPart") :: BasePart
	raiz:SetNetworkOwner(nil)
	animar(humanoide)

	local c = Personajes.Preparar(modelo, { Equipo = diseno.Equipo, Dueno = diseno.Dueno, Fuerza = diseno.Fuerza })
	if not c then
		return nil
	end
	task.spawn(function()
		while Combatiente.Vivo(c) do
			local golpeando = Estado.Ahora() < c.UltimoGolpe + 0.4
			local velocidad, salto = Estado.Movimiento(modelo, true, golpeando)
			humanoide.WalkSpeed = math.min(velocidad, diseno.Velocidad)
			humanoide.JumpHeight = salto
			RunService.Heartbeat:Wait()
		end
	end)
	return c
end

return Personajes
