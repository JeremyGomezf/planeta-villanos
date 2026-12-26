-- Mueve al personaje propio: caminar, velocidad, esquives y avances. Cada jugador
-- simula a su personaje, así que responde al instante aunque la conexión sea lenta.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Cuerpo = require(Compartido:WaitForChild("Cuerpo"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local CamaraEsfera = require(script.Parent:WaitForChild("CamaraEsfera"))
local Controles = require(script.Parent:WaitForChild("Controles"))

local ADELANTO = 0.2 -- un salto pulsado un poco antes de tiempo también cuenta
local A_MANO = 2.6 -- hasta dónde llega a tocar una pared, desde el centro del cuerpo
local RODILLAS = Vector3.new(1.6, 1.2, 0.2) -- lo que ocupan, para ver si chocan con algo bajo
local jugador = Players.LocalPlayer

local Movimiento = {}

-- Se llama al apoyarse en una pared o subirse a un borde, con la pose y el lugar.
Movimiento.AlApoyarse = nil :: ((string, Vector3) -> ())?

local cuerpo: any = nil
local ultimoSalto = 0
local golpeandoHasta = 0
local caminandoDesde: number? = nil
local turno = 0 -- cambia para cancelar el avance anterior
local saltaba = false
local apoyos = 0 -- cuántas veces se apoyó en una pared desde que dejó el suelo
local trepandoHasta = 0

local function alAparecer(personaje: Model)
	cuerpo = Cuerpo.Nuevo(personaje)
end
jugador.CharacterAdded:Connect(alAparecer)
if jugador.Character then
	task.spawn(alAparecer, jugador.Character)
end

-- Hacia dónde camina, al ras del suelo. Vale cero si está quieto.
function Movimiento.Direccion(): Vector3
	return if cuerpo then Esfera.Plano(cuerpo.Direccion, cuerpo.Arriba) else Vector3.zero
end

function Movimiento.Mirar(_raiz: BasePart, direccion: Vector3)
	if cuerpo then
		cuerpo:Girar(direccion)
	end
end

-- Camina más lento y mantiene la vista al frente mientras golpea.
function Movimiento.MarcarGolpe(segundos: number)
	golpeandoHasta = os.clock() + segundos
end

local function avanzar(
	raiz: BasePart,
	rumbo: () -> Vector3,
	velocidad: number,
	segundos: number,
	revisar: (() -> boolean)?
)
	turno += 1
	local este = turno
	local propio = cuerpo
	if not propio then
		return
	end
	propio.Avance = rumbo() * velocidad
	task.spawn(function()
		local inicio = os.clock()
		while os.clock() - inicio < segundos and turno == este and raiz.Parent do
			local parte = (os.clock() - inicio) / segundos
			propio.Avance = rumbo() * velocidad * (1 - 0.5 * parte * parte)
			if revisar and revisar() then
				break
			end
			RunService.Heartbeat:Wait()
		end
		if turno == este then
			propio.Avance = nil
		end
	end)
end

-- Cuánto se inclina una superficie que cuenta como pared.
local function esPared(choque: RaycastResult?): boolean
	return choque ~= nil and math.abs(choque.Normal:Dot(cuerpo.Arriba)) < 0.4
end

-- El que da con cada golpe, salvo que tenga algo justo enfrente: si no, se le subiría a lo bajo.
function Movimiento.Paso(raiz: BasePart, direccion: Vector3)
	local piernas = cuerpo.Humanoide.HipHeight + raiz.Size.Y / 2 - 1.5
	local rodillas = Esfera.Marco(raiz.Position - cuerpo.Arriba * piernas, direccion)
	if esPared(workspace:Blockcast(rodillas, RODILLAS, direccion * A_MANO, Estado.SoloMapa())) then
		return
	end
	avanzar(raiz, function()
		return direccion
	end, 15, 0.12)
end

-- El lateral gira con la cámara o, si se le da un rival, alrededor de él.
function Movimiento.Esquivar(
	personaje: Model,
	raiz: BasePart,
	tipo: string,
	direccion: Vector3,
	rival: BasePart?,
	alChocar: ((Vector3) -> ())?
)
	local esquive = Ajustes.Esquive[tipo]
	local function vista(): CFrame
		local desde = raiz.Position
		return Esfera.Marco(desde, if rival then rival.Position - desde else workspace.CurrentCamera.CFrame.LookVector)
	end
	local desdeLaVista = vista():VectorToObjectSpace(direccion)
	if rival then
		desdeLaVista = Vector3.xAxis * math.sign(desdeLaVista.X) -- sin acercarse ni alejarse
	end
	local function rumbo(): Vector3
		return if tipo == "Lateral" then vista():VectorToWorldSpace(desdeLaVista) else direccion
	end
	avanzar(raiz, rumbo, esquive.Velocidad, esquive.Duracion, function()
		if Estado.Activo(personaje, "AturdidoHasta") or Estado.Activo(personaje, "DerribadoHasta") then
			return true
		end
		if tipo == "Frente" and alChocar then
			local arriba = Esfera.Arriba(raiz.Position)
			for _, enemigo in Estado.Enemigos(personaje) do
				local separacion = enemigo.Position - raiz.Position
				local plana = Esfera.Plano(separacion, arriba)
				if
					plana.Magnitude < esquive.Contacto
					and math.abs(separacion:Dot(arriba)) < 5
					and plana:Dot(direccion) > 0
				then
					alChocar(if plana.Magnitude > 0.1 then plana.Unit else direccion)
					return true
				end
			end
		end
		return false
	end)
end

-- Corre en línea recta sin bajar el ritmo.
function Movimiento.Embestir(personaje: Model, raiz: BasePart, direccion: Vector3, velocidad: number, segundos: number)
	avanzar(raiz, function()
		return direccion
	end, velocidad, segundos, function()
		direccion = Esfera.Plano(direccion, Esfera.Arriba(raiz.Position)).Unit
		cuerpo.Avance = direccion * velocidad
		return not Estado.Libre(personaje)
	end)
end

-- Recorre los puntos atravesando personajes. Al llegar mira hacia "mirar".
function Movimiento.Cruzar(raiz: BasePart, puntos: { Vector3 }, mirar: Vector3, segundos: number)
	turno += 1
	local este = turno
	local inicio = os.clock()
	local parte = 0
	if cuerpo then
		cuerpo.Avance = nil
		cuerpo:Girar(mirar)
	end
	while parte < 1 and turno == este and raiz.Parent do
		parte = math.min((os.clock() - inicio) / segundos, 1)
		local tramo, resto = math.modf(1 + parte * (#puntos - 1))
		raiz.CFrame = Esfera.Marco(puntos[tramo]:Lerp(puntos[tramo + 1] or puntos[tramo], resto), mirar)
		raiz.AssemblyLinearVelocity = Vector3.zero
		RunService.PreSimulation:Wait()
	end
end

function Movimiento.SaltoPulsado(): boolean
	return os.clock() - ultimoSalto < ADELANTO
end

-- Con el dedo, Roblox salta solo al toparse con algo que se puede subir de un brinco.
local function topaConEscalon(): boolean
	if UserInputService.PreferredInput ~= Enum.PreferredInput.Touch or not cuerpo.Humanoide.AutoJumpEnabled then
		return false
	end
	local hacia = Movimiento.Direccion()
	if cuerpo.Estado ~= "Suelo" or hacia.Magnitude < 0.5 then
		return false
	end
	local centro, arriba, mapa = cuerpo.Raiz.Position, cuerpo.Arriba, Estado.SoloMapa()
	hacia = hacia.Unit * 2.2
	local choque = workspace:Raycast(centro - arriba * 0.8, hacia, mapa)
	return choque ~= nil
		and choque.Normal:Dot(arriba) < 0.4
		and not workspace:Raycast(centro + arriba * (Ajustes.Salto - 3), hacia * 1.5, mapa) -- los pies van 3 más abajo
end

-- Vuelve a saltar apoyándose en la pared que tenga más cerca.
local function saltarEnPared()
	local centro, arriba, mapa = cuerpo.Raiz.Position, cuerpo.Arriba, Estado.SoloMapa()
	local marco = Esfera.Marco(centro, cuerpo.Raiz.CFrame.LookVector)
	local pared: RaycastResult? = nil
	for i = 0, 7 do
		local hacia = (marco * CFrame.Angles(0, math.rad(45 * i), 0)).LookVector
		local choque = workspace:Raycast(centro, hacia * A_MANO, mapa)
		if esPared(choque) and (not pared or choque.Distance < pared.Distance) then
			pared = choque
		end
	end
	local salud = cuerpo.Humanoide.Health / cuerpo.Humanoide.MaxHealth
	if not pared or apoyos >= math.ceil(Ajustes.Pared.Saltos * salud) then
		return
	end
	apoyos += 1
	local fuera = Esfera.Plano(pared.Normal, arriba).Unit
	local lleva = Esfera.Plano(cuerpo.Raiz.AssemblyLinearVelocity, arriba)
	lleva -= fuera * lleva:Dot(fuera)
	cuerpo:Lanzar(lleva + fuera * Ajustes.Pared.Afuera + arriba * Ajustes.Pared.Arriba)
	if Movimiento.AlApoyarse then
		Movimiento.AlApoyarse("Apoyo", pared.Position)
	end
end

-- Si va por el aire contra algo y el borde le queda a mano, se sube.
local function trepar()
	local hacia = Movimiento.Direccion()
	if hacia.Magnitude < 0.5 or os.clock() < trepandoHasta then
		return
	end
	hacia = hacia.Unit
	local centro, arriba, mapa = cuerpo.Raiz.Position, cuerpo.Arriba, Estado.SoloMapa()
	local pared = workspace:Raycast(centro - arriba, hacia * A_MANO, mapa)
	if not esPared(pared) then
		return
	end
	local encima = centro + arriba * (Ajustes.Trepar.Alto + 0.5)
	local adentro = hacia * ((pared :: RaycastResult).Distance + 1)
	if
		workspace:Raycast(centro, encima + arriba * 2 - centro, mapa)
		or workspace:Raycast(encima, adentro + hacia, mapa)
	then
		return -- hay un techo o la pared sigue hacia arriba
	end
	local borde = workspace:Raycast(encima + adentro, arriba * -(Ajustes.Trepar.Alto + 1.5), mapa)
	if not borde or borde.Normal:Dot(arriba) < 0.7 then
		return
	end
	local falta = (borde.Position - centro):Dot(arriba) + 3.6 -- lo que miden las piernas y un poco más
	local sube = math.sqrt(2 * Esfera.GRAVEDAD * math.max(falta, 0))
	if cuerpo.Raiz.AssemblyLinearVelocity:Dot(arriba) > sube then
		return -- con el salto que lleva ya le alcanza
	end
	trepandoHasta = os.clock() + 0.4
	cuerpo:Lanzar(hacia * Ajustes.Trepar.Rapidez + arriba * sube)
	if Movimiento.AlApoyarse then
		Movimiento.AlApoyarse("Trepar", borde.Position)
	end
end

-- Justo después de que Roblox lee los controles: hacia dónde se camina según la cámara.
RunService:BindToRenderStep("Caminar", Enum.RenderPriority.Input.Value + 1, function()
	if not cuerpo or not cuerpo.Raiz.Parent then
		return
	end
	local mando = Controles.Mando()
	local camara = workspace.CurrentCamera.CFrame
	if cuerpo.Estado == "Agua" then
		cuerpo.Direccion = camara:VectorToWorldSpace(mando)
	else
		local derecha = Esfera.Plano(camara.RightVector, cuerpo.Arriba)
		derecha = if derecha.Magnitude > 0.01 then derecha.Unit else camara.RightVector
		cuerpo.Direccion = derecha * mando.X - cuerpo.Arriba:Cross(derecha) * mando.Z
	end
	cuerpo.Mirar = if CamaraEsfera.DeFrente then camara.LookVector else nil
	local salta = cuerpo.Humanoide.Jump
	cuerpo.Saltar = salta or topaConEscalon()
	if salta then
		ultimoSalto = os.clock()
	end
	if cuerpo.Estado ~= "Aire" then
		apoyos = 0
	elseif cuerpo.Humanoide.JumpHeight > 0 and not cuerpo.Avance then
		if salta and not saltaba then
			saltarEnPared()
		else
			trepar()
		end
	end
	saltaba = salta
end)

RunService.Heartbeat:Connect(function()
	local personaje = jugador.Character
	local humanoide = personaje and Estado.Vivo(personaje)
	if not personaje or not humanoide or not personaje:GetAttribute("Equipo") then
		return
	end
	local golpeando = os.clock() < golpeandoHasta
	if Movimiento.Direccion().Magnitude < 0.1 or golpeando or not Estado.Libre(personaje) then
		caminandoDesde = nil
	else
		caminandoDesde = caminandoDesde or os.clock()
	end
	local corriendo = caminandoDesde ~= nil and os.clock() - caminandoDesde > Ajustes.Velocidad.EmpezarACorrer
	local velocidad, salto = Estado.Movimiento(personaje, corriendo, golpeando)
	humanoide.WalkSpeed = velocidad
	humanoide.JumpHeight = salto
	humanoide.AutoRotate = not golpeando and not Estado.Activo(personaje, "AturdidoHasta")
end)

Cuerpo.Empezar()

return Movimiento
