-- Prepara a cualquier personaje para pelear y crea los que controla el juego.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Cuerpo = require(Compartido:WaitForChild("Cuerpo"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Combatiente = require(script.Parent.Combatiente)
local Derribo = require(script.Parent.Derribo)
local Objetos = require(script.Parent.Objetos)

type Combatiente = Combatiente.Combatiente

-- Animaciones básicas de Roblox, libres para cualquier juego.
local ANIMACION_QUIETO = "rbxassetid://507766388"
local ANIMACION_CAMINAR = "rbxassetid://913402848"
local ANIMACION_CORRER = "rbxassetid://913376220"

local MEMORIA_ATAQUE = 10 -- segundos que cuenta el último ataque para la baja

-- Cómo se ve: números de artículos del catálogo de Roblox.
export type Aspecto = {
	Piel: Color3,
	Cabeza: number?,
	Pantalon: number?,
	Sombrero: number?,
	Lentes: number?,
	Ropa: { { any } }?, -- prendas con volumen, de dentro hacia fuera: { número, tipo }
	Alto: number?, -- 1 es lo normal en todas las medidas
	Ancho: number?,
	TamanoCabeza: number?,
	Esbelto: number?, -- de 0 a 1: más alto y con las piernas más largas
	EnLaMano: { Objeto: string, Mano: string, Agarre: CFrame }?,
}

export type Diseno = {
	Nombre: string,
	Color: Color3?, -- de un solo color, como los muñecos
	Aspecto: Aspecto?, -- o con cara y ropa
	Vida: number,
	Velocidad: number,
	Equipo: string,
	Dueno: Combatiente?,
	Fuerza: number?,
	Aguante: number?, -- ver Combatiente
	Quiebre: number?,
	Gigante: boolean?,
	Giro: number?, -- lo rápido que se vuelve
	SeLeeDe: number?, -- a cuántos studs se lee su nombre; sin esto no lo lleva
	Zancada: number?, -- studs entre un paso y otro, si se oyen de lejos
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
	-- De sostenerlo se encarga Compartido/Cuerpo, así que hay que avisar cuando muere.
	c.Humanoide.EvaluateStateMachine = false
	local muerto = false
	c.Humanoide.HealthChanged:Connect(function(vida)
		if vida <= 0 then
			muerto = true
			c.Humanoide:ChangeState(Enum.HumanoidStateType.Dead)
		elseif muerto then
			c.Humanoide.Health = 0 -- la regeneración de Roblox no levanta a un muerto
		end
	end)
	c.Humanoide.Died:Once(function()
		Combatiente.Interrumpir(c)
		Derribo.Soltar(modelo, true)
		if not Cuerpo.De(modelo) then
			Cuerpo.Nuevo(modelo) -- al morir, Roblox pasa el cuerpo del jugador al servidor
		end
		local culpable = c.UltimoAtacante
		if culpable and Personajes.AlVencer and Estado.Ahora() - c.MomentoAtacado < MEMORIA_ATAQUE then
			Personajes.AlVencer(culpable, c)
		end
	end)
	return c
end

-- Devuelve cómo ajustar el paso a la velocidad que lleva. Un cuerpo más alto da pasos más
-- largos, así que a la misma velocidad los da más despacio.
local function animar(humanoide: Humanoid, alto: number): (number) -> ()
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
	local pasos = {
		Caminar = { Pista = cargar(ANIMACION_CAMINAR, Enum.AnimationPriority.Movement), Normal = 8 },
		Correr = { Pista = cargar(ANIMACION_CORRER, Enum.AnimationPriority.Movement), Normal = 16 },
	}
	return function(velocidad: number)
		velocidad /= alto
		local toca = if velocidad < 0.5 then nil elseif velocidad < 11 then pasos.Caminar else pasos.Correr
		for _, paso in pasos do
			if paso ~= toca and paso.Pista.IsPlaying then
				paso.Pista:Stop(0.2)
			end
		end
		if toca then
			if not toca.Pista.IsPlaying then
				toca.Pista:Play(0.15)
			end
			toca.Pista:AdjustSpeed(velocidad / toca.Normal)
		end
	end
end

local function describir(aspecto: Aspecto): HumanoidDescription
	local d = Instance.new("HumanoidDescription")
	for _, parte in { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" } do
		(d :: any)[parte .. "Color"] = aspecto.Piel
	end
	d.Head = aspecto.Cabeza or 0
	d.Pants = aspecto.Pantalon or 0
	d.HatAccessory = tostring(aspecto.Sombrero or "")
	d.FaceAccessory = tostring(aspecto.Lentes or "")
	d.HeightScale = aspecto.Alto or 1
	d.WidthScale = aspecto.Ancho or 1
	d.DepthScale = aspecto.Ancho or 1
	d.HeadScale = aspecto.TamanoCabeza or 1
	if aspecto.Esbelto then
		d.BodyTypeScale = aspecto.Esbelto
		d.ProportionScale = 0
	end
	local prendas = {}
	for orden, prenda in aspecto.Ropa or {} do
		table.insert(prendas, {
			Order = orden,
			AssetId = prenda[1],
			AccessoryType = prenda[2],
			IsLayered = true,
		})
	end
	d:SetAccessories(prendas, false)
	return d
end

-- Armar un personaje tarda, así que se arma uno de cada aspecto y luego se copia.
local moldes: { [any]: Model | boolean } = {}
local function molde(diseno: Diseno): Model
	local clave: any = diseno.Aspecto or (diseno.Color :: Color3):ToHex()
	while moldes[clave] == false do
		task.wait() -- ya se está armando
	end
	if not moldes[clave] then
		moldes[clave] = false
		local bien, modelo = pcall(function()
			local descripcion = describir(diseno.Aspecto or { Piel = diseno.Color :: Color3 })
			return Players:CreateHumanoidModelFromDescriptionAsync(descripcion, Enum.HumanoidRigType.R15)
		end)
		moldes[clave] = if bien then modelo else nil
		if not bien then
			error(modelo, 0) -- por ejemplo, si el catálogo no responde
		end
	end
	return moldes[clave] :: Model
end

function Personajes.Crear(diseno: Diseno, lugar: CFrame): Combatiente?
	local modelo = molde(diseno):Clone()
	modelo.Name = diseno.Nombre
	modelo.ModelStreamingMode = Enum.ModelStreamingMode.Atomic -- que nunca llegue a medias
	local humanoide = modelo:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoide.MaxHealth = diseno.Vida
	humanoide.Health = diseno.Vida
	humanoide.WalkSpeed = diseno.Velocidad
	humanoide.UseJumpPower = false
	-- Encima de la cabeza solo llevan nombre los jugadores y los jefes; los demás, nada
	-- más su vida.
	humanoide.DisplayName = diseno.Nombre
	humanoide.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Subject
	humanoide.NameDisplayDistance = diseno.SeLeeDe or 0
	humanoide.HealthDisplayDistance = diseno.SeLeeDe or 60
	modelo:SetAttribute("Zancada", diseno.Zancada)
	local alto = if diseno.Aspecto then diseno.Aspecto.Alto or 1 else 1
	local enLaMano = diseno.Aspecto and diseno.Aspecto.EnLaMano
	if enLaMano then
		Objetos.EnLaMano(modelo, enLaMano.Objeto, enLaMano.Mano, enLaMano.Agarre)
	end
	modelo:PivotTo(lugar)
	modelo.Parent = workspace
	-- Lo mueve siempre el servidor; si no, pasaría al jugador más cercano.
	local raiz = modelo:FindFirstChild("HumanoidRootPart") :: BasePart
	raiz:SetNetworkOwner(nil)
	local cuerpo = Cuerpo.Nuevo(modelo)
	cuerpo.Giro = diseno.Giro
	local caminar = animar(humanoide, alto)

	local c = Personajes.Preparar(modelo, {
		Equipo = diseno.Equipo,
		Dueno = diseno.Dueno,
		Fuerza = diseno.Fuerza,
		Aguante = diseno.Aguante,
		Quiebre = diseno.Quiebre,
		Gigante = diseno.Gigante,
	})
	if not c then
		return nil
	end
	task.spawn(function()
		while Combatiente.Vivo(c) do
			local golpeando = Estado.Ahora() < c.UltimoGolpe + 0.4
			local velocidad, salto = Estado.Movimiento(modelo, true, golpeando)
			humanoide.WalkSpeed = math.min(velocidad, diseno.Velocidad)
			humanoide.JumpHeight = salto
			local pasos = Esfera.Plano(raiz.AssemblyLinearVelocity, cuerpo.Arriba).Magnitude
			caminar(if cuerpo.Estado == "Suelo" then pasos else 0)
			RunService.Heartbeat:Wait()
		end
	end)
	return c
end

Cuerpo.Empezar()

return Personajes
