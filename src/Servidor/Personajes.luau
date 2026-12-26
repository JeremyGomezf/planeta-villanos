-- Prepara a cualquier personaje para pelear y crea los que controla el juego.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Cuerpo = require(Compartido:WaitForChild("Cuerpo"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Combatiente = require(script.Parent.Combatiente)
local Derribo = require(script.Parent.Derribo)
local Objetos = require(script.Parent.Objetos)

type Combatiente = Combatiente.Combatiente

-- Cómo camina cada uno: animaciones de Roblox, libres para cualquier juego. Las que llevan
-- dos números son { animación, a cuántos studs por segundo avanza sin patinar }.
type Andar = { Quieto: number, Caminar: { number }, Correr: { number } }
local ANDARES: { [string]: Andar } = {
	Normal = { Quieto = 507766388, Caminar = { 913402848, 8 }, Correr = { 913376220, 16 } },
	Zombi = { Quieto = 616158929, Caminar = { 616168032, 7.5 }, Correr = { 616163682, 15 } },
	Bestia = { Quieto = 1083195517, Caminar = { 1083178339, 12 }, Correr = { 1083216690, 13 } },
	Vampiro = { Quieto = 1083445855, Caminar = { 1083473930, 10 }, Correr = { 1083462077, 20 } },
	Robot = { Quieto = 616088211, Caminar = { 616095330, 11 }, Correr = { 616091570, 13 } },
	Anciano = { Quieto = 845397899, Caminar = { 845403856, 10 }, Correr = { 845386501, 13 } },
	Guerrero = { Quieto = 657595757, Caminar = { 657552124, 11 }, Correr = { 657564596, 14 } },
	Volador = { Quieto = 616006778, Caminar = { 616013216, 10 }, Correr = { 616010382, 20 } },
}
local CADERA = 3 -- a cuántos studs del suelo la tiene alguien normal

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
}

export type Diseno = {
	Nombre: string,
	Color: Color3?, -- de un solo color, como los muñecos
	Aspecto: Aspecto?, -- o con cara y ropa
	Criatura: string?, -- o una de ServerStorage.Criaturas: una sola malla con huesos dentro
	Escala: number?, -- solo para las criaturas
	Flota: number?, -- a cuántos studs del suelo va
	Andar: string?, -- ver ANDARES; a los animales los mueve Cliente/Criaturas
	Golpes: string?, -- con qué pose pega, si no es a puñetazos (ver Cliente/Poses)
	EnLaMano: { Objeto: string, Mano: string, Agarre: CFrame, Talla: number? }?,
	Jinete: { Criatura: string, Escala: number, Hueso: string, Lugar: CFrame }?, -- quien lo monta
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

-- Le cuenta la baja a quien lo atacó hace poco.
function Personajes.Acreditar(c: Combatiente)
	local culpable = c.UltimoAtacante
	if culpable and Personajes.AlVencer and Estado.Ahora() - c.MomentoAtacado < MEMORIA_ATAQUE then
		Personajes.AlVencer(culpable, c)
	end
end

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
		Personajes.Acreditar(c)
	end)
	return c
end

-- Devuelve cómo ajustar el paso a la velocidad que lleva. Un cuerpo más alto da pasos más
-- largos, así que a la misma velocidad los da más despacio.
local function animar(humanoide: Humanoid, alto: number, andar: Andar): (number) -> ()
	local animador = humanoide:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoide)
	local function cargar(numero: number, prioridad: Enum.AnimationPriority): AnimationTrack
		local animacion = Instance.new("Animation")
		animacion.AnimationId = "rbxassetid://" .. numero
		local pista = animador:LoadAnimation(animacion)
		pista.Priority = prioridad
		pista.Looped = true
		return pista
	end
	cargar(andar.Quieto, Enum.AnimationPriority.Idle):Play(nil, nil, 1 / math.sqrt(alto))
	local pasos = {
		Caminar = { Pista = cargar(andar.Caminar[1], Enum.AnimationPriority.Movement), Normal = andar.Caminar[2] },
		Correr = { Pista = cargar(andar.Correr[1], Enum.AnimationPriority.Movement), Normal = andar.Correr[2] },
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

-- Lo sientan encima: va pegado a un hueso y ni pesa ni choca. Su pose la pone Cliente/Efectos.
local function montar(modelo: Model, jinete: any)
	local encima = ServerStorage.Criaturas[jinete.Criatura]:Clone()
	encima:ScaleTo(jinete.Escala)
	encima.Name = "Jinete"
	encima.Humanoid:Destroy()
	encima.Head:Destroy()
	for _, parte in encima:GetDescendants() do
		if parte:IsA("BasePart") then
			parte.CanCollide, parte.CanQuery, parte.CanTouch, parte.Massless = false, false, false, true
		end
	end
	local silla = modelo:FindFirstChild(jinete.Hueso, true) :: Bone
	local asiento = Instance.new("Attachment")
	asiento.Name = "Asiento"
	asiento.CFrame = jinete.Lugar:Inverse()
	asiento.Parent = encima.HumanoidRootPart
	local union = Instance.new("RigidConstraint")
	union.Attachment0, union.Attachment1 = silla, asiento
	union.Parent = asiento
	encima:PivotTo(silla.WorldCFrame * jinete.Lugar)
	encima.Parent = modelo
end

-- Una criatura a su tamaño. Escalar no cambia lo que la separa del suelo.
local function criar(diseno: Diseno): Model
	local modelo = ServerStorage.Criaturas[diseno.Criatura :: string]:Clone()
	local humanoide = modelo:FindFirstChildOfClass("Humanoid") :: Humanoid
	local cadera, escala = humanoide.HipHeight, diseno.Escala or 1
	modelo:ScaleTo(escala)
	humanoide.HipHeight = cadera * escala + (diseno.Flota or 0)
	modelo:SetAttribute("Criatura", diseno.Criatura)
	if diseno.Jinete then
		montar(modelo, diseno.Jinete)
	end
	return modelo
end

-- Alguien que no pelea: está de pie en su sitio y nadie le puede pegar.
function Personajes.Persona(diseno: Diseno, lugar: CFrame): Model
	local modelo = criar(diseno)
	local raiz = modelo:FindFirstChild("HumanoidRootPart") :: BasePart
	local humanoide = modelo:FindFirstChildOfClass("Humanoid") :: Humanoid
	modelo.Name = diseno.Nombre
	modelo.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	raiz.Anchored = true
	humanoide.EvaluateStateMachine = false
	humanoide.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	modelo:PivotTo(lugar * CFrame.new(0, humanoide.HipHeight + raiz.Size.Y / 2, 0))
	modelo.Parent = workspace
	animar(humanoide, 1, ANDARES[diseno.Andar or "Normal"])
	return modelo
end

-- Armar un personaje tarda, así que se arma uno de cada aspecto y luego se copia.
local moldes: { [any]: Model | boolean } = {}
local function molde(diseno: Diseno): Model
	local clave: any = if diseno.Criatura then diseno else diseno.Aspecto or (diseno.Color :: Color3):ToHex()
	while moldes[clave] == false do
		task.wait() -- ya se está armando
	end
	if not moldes[clave] then
		moldes[clave] = false
		local bien, modelo = pcall(function()
			if diseno.Criatura then
				return criar(diseno)
			end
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

-- A qué altura del suelo queda el centro de alguien de pie: ahí hay que ponerlo.
function Personajes.Altura(diseno: Diseno): number
	local modelo = molde(diseno) :: any
	return modelo.Humanoid.HipHeight + modelo.HumanoidRootPart.Size.Y / 2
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
	modelo:SetAttribute("Golpes", diseno.Golpes)
	local enLaMano = diseno.EnLaMano
	if enLaMano then
		Objetos.EnLaMano(modelo, enLaMano.Objeto, enLaMano.Mano, enLaMano.Agarre, enLaMano.Talla)
	end
	modelo:PivotTo(lugar)
	modelo.Parent = workspace
	-- Lo mueve siempre el servidor; si no, pasaría al jugador más cercano.
	local raiz = modelo:FindFirstChild("HumanoidRootPart") :: BasePart
	raiz:SetNetworkOwner(nil)
	local cuerpo = Cuerpo.Nuevo(modelo)
	cuerpo.Giro = diseno.Giro
	local caminar: ((number) -> ())? = nil
	if not diseno.Criatura or diseno.Andar then
		local cadera = humanoide.HipHeight + raiz.Size.Y / 2 - (diseno.Flota or 0)
		caminar = animar(humanoide, cadera / CADERA, ANDARES[diseno.Andar or "Normal"])
	end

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
			if caminar then
				local pasos = Esfera.Plano(raiz.AssemblyLinearVelocity, cuerpo.Arriba).Magnitude
				caminar(if cuerpo.Estado == "Suelo" then pasos else 0)
			end
			RunService.Heartbeat:Wait()
		end
	end)
	return c
end

Cuerpo.Empezar()

return Personajes
