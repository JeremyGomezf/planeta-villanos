-- Mueve al personaje propio: velocidad, esquives y avances. Cada jugador simula
-- a su personaje, así que responde al instante aunque la conexión sea lenta.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Estado = require(Compartido:WaitForChild("Estado"))

local PLANO = Vector3.new(1, 0, 1)
local ADELANTO = 0.2 -- un salto pulsado un poco antes de tiempo también cuenta
local jugador = Players.LocalPlayer

local Movimiento = {}

local ultimoSalto = 0
local golpeandoHasta = 0
local caminandoDesde: number? = nil
local avance = 0 -- cambia para cancelar el avance anterior

function Movimiento.Mirar(raiz: BasePart, direccion: Vector3)
	raiz.CFrame = CFrame.lookAlong(raiz.Position, direccion)
end

-- Camina más lento y mantiene la vista al frente mientras golpea.
function Movimiento.MarcarGolpe(segundos: number)
	golpeandoHasta = os.clock() + segundos
end

local function avanzar(
	raiz: BasePart,
	direccion: Vector3,
	velocidad: number,
	segundos: number,
	revisar: (() -> boolean)?
)
	avance += 1
	local este = avance
	local ancla = Instance.new("Attachment")
	local motor = Instance.new("LinearVelocity")
	motor.Attachment0 = ancla
	motor.RelativeTo = Enum.ActuatorRelativeTo.World
	motor.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	motor.MaxAxesForce = Vector3.new(1e5, 0, 1e5) -- sin fuerza vertical: la gravedad sigue
	motor.VectorVelocity = direccion * velocidad
	motor.Parent = ancla
	ancla.Parent = raiz

	task.spawn(function()
		local inicio = os.clock()
		while os.clock() - inicio < segundos and avance == este and raiz.Parent do
			local parte = (os.clock() - inicio) / segundos
			motor.VectorVelocity = direccion * velocidad * (1 - 0.5 * parte * parte)
			if revisar and revisar() then
				break
			end
			RunService.Heartbeat:Wait()
		end
		ancla:Destroy()
	end)
end

function Movimiento.Paso(raiz: BasePart, direccion: Vector3)
	avanzar(raiz, direccion, 15, 0.12)
end

function Movimiento.Esquivar(
	personaje: Model,
	raiz: BasePart,
	tipo: string,
	direccion: Vector3,
	alChocar: ((Vector3) -> ())?
)
	local esquive = Ajustes.Esquive[tipo]
	avanzar(raiz, direccion, esquive.Velocidad, esquive.Duracion, function()
		if Estado.Activo(personaje, "AturdidoHasta") or Estado.Activo(personaje, "DerribadoHasta") then
			return true
		end
		if tipo == "Frente" and alChocar then
			for _, enemigo in Estado.Enemigos(personaje) do
				local separacion = enemigo.Position - raiz.Position
				local plana = separacion * PLANO
				if plana.Magnitude < esquive.Contacto and math.abs(separacion.Y) < 5 and plana:Dot(direccion) > 0 then
					alChocar(if plana.Magnitude > 0.1 then plana.Unit else direccion)
					return true
				end
			end
		end
		return false
	end)
end

-- Recorre los puntos atravesando personajes. Al llegar mira hacia "mirar".
function Movimiento.Cruzar(raiz: BasePart, puntos: { Vector3 }, mirar: Vector3, segundos: number)
	avance += 1
	local este = avance
	local inicio = os.clock()
	local parte = 0
	while parte < 1 and avance == este and raiz.Parent do
		parte = math.min((os.clock() - inicio) / segundos, 1)
		local tramo, resto = math.modf(1 + parte * (#puntos - 1))
		raiz.CFrame = CFrame.lookAlong(puntos[tramo]:Lerp(puntos[tramo + 1] or puntos[tramo], resto), mirar)
		raiz.AssemblyLinearVelocity = Vector3.zero
		RunService.PreSimulation:Wait()
	end
end

function Movimiento.SaltoPulsado(): boolean
	return os.clock() - ultimoSalto < ADELANTO
end

-- Justo después de que Roblox lee los controles, porque el personaje borra el dato al saltar.
RunService:BindToRenderStep("LeerSalto", Enum.RenderPriority.Input.Value + 1, function()
	local humanoide = jugador.Character and jugador.Character:FindFirstChildOfClass("Humanoid")
	if humanoide and humanoide.Jump then
		ultimoSalto = os.clock()
	end
end)

RunService.Heartbeat:Connect(function()
	local personaje = jugador.Character
	local humanoide = personaje and Estado.Vivo(personaje)
	if not personaje or not humanoide or not personaje:GetAttribute("Equipo") then
		return
	end
	local golpeando = os.clock() < golpeandoHasta
	if humanoide.MoveDirection.Magnitude < 0.1 or golpeando or not Estado.Libre(personaje) then
		caminandoDesde = nil
	else
		caminandoDesde = caminandoDesde or os.clock()
	end
	local corriendo = caminandoDesde ~= nil and os.clock() - caminandoDesde > Ajustes.Velocidad.EmpezarACorrer
	local velocidad, salto = Estado.Movimiento(personaje, corriendo, golpeando)
	humanoide.WalkSpeed = velocidad
	humanoide.JumpHeight = salto
	humanoide:SetStateEnabled(Enum.HumanoidStateType.Jumping, salto > 0)
	humanoide.AutoRotate = not golpeando and not Estado.Activo(personaje, "AturdidoHasta")
end)

return Movimiento
