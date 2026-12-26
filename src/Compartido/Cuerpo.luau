-- El cuerpo de quien camina por el planeta: gravedad hacia el centro, suelo, salto y
-- nado. El Humanoid de Roblox solo sabe caminar con el "arriba" del mundo, así que
-- aquí le sostenemos, movemos y enderezamos nosotros; él sigue llevando la vida, los
-- estados y las animaciones. Lo mueve quien simula al personaje: cada jugador al suyo
-- y el servidor a los demás. La gravedad de Workspace está en cero.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Esfera = require(script.Parent.Esfera)
local Estado = require(script.Parent.Estado)

local FUERZA = { Suelo = 420, Aire = 130, Agua = 420, Avance = 2500 } -- cuánto acelera, en studs/s²
local BAJADA = 1.6 -- cuánto puede bajar el suelo sin que los pies se despeguen
local PIERNAS = { Sube = 14, Baja = 25 } -- lo firmes que son al acomodarse a su altura
local SUBIR, LEVANTAR = 28, 12 -- lo más rápido que suben un escalón o a alguien caído
local LISO = 0.36 -- más empinado que esto (coseno), no se pisa
local FLOTAR = 1.1 -- lo que queda el centro del cuerpo bajo el agua al flotar
local HONDO = 1.6 -- con el agua más arriba que esto, nada
local GIRO = 16 -- lo rápido que se vuelve, en radianes por segundo
local TUMBADO = math.rad(55) -- cuánto se echa hacia delante al nadar
local LEVANTARSE = 0.35 -- segundos que tarda en ponerse de pie tras una caída
local LLEGAR = 1 -- a esta distancia de su destino se detiene
local APARTAR = 14 -- lo rápido que se quita de encima de otro
local VACIO = 600 -- sin nada en todo esto hacia abajo, es que ese trozo de mapa aún no ha cargado
local CAMBIO = 8 -- si se mueve más que esto en un paso, es que lo pusieron en otro sitio
local DESPLOME = 6 -- lo rápido que se tiende una criatura, en radianes por segundo; las grandes, menos
local ENORME = 5 -- con el cuerpo más ancho que esto, no se aparta de nadie

-- Las criaturas son una sola malla: no tienen articulaciones que soltar y se tienden enteras.
local DE_ESPALDAS = CFrame.Angles(math.rad(88), 0, 0)
local DE_LADO = CFrame.Angles(0, 0, math.rad(88)) -- los animales

local EN_PANTALLA = RunService:IsClient() -- el servidor siempre tiene el mapa entero

local ESTADOS = {
	Suelo = Enum.HumanoidStateType.Running,
	Aire = Enum.HumanoidStateType.Freefall,
	Agua = Enum.HumanoidStateType.Swimming,
	Suelto = Enum.HumanoidStateType.Physics,
	Muerto = Enum.HumanoidStateType.Dead,
}

local Cuerpo = {}
Cuerpo.__index = Cuerpo

local vivos: { [Model]: any } = {}

function Cuerpo.De(modelo: Model?): any
	return if modelo then vivos[modelo] else nil
end

local function crear(clase: string, padre: Instance, propiedades: { [string]: any }): any
	local objeto = Instance.new(clase) :: any
	for nombre, valor in propiedades do
		objeto[nombre] = valor
	end
	objeto.Parent = padre
	return objeto
end

-- De pie no roza con nada: si no, pegado a una pared saltaría menos. Caído, sí.
local function rozar(modelo: Model, roza: boolean)
	for _, parte in modelo:GetDescendants() do
		if parte:IsA("BasePart") and parte.CanCollide then
			local fisica = PhysicalProperties.new(parte.Material)
			local tiene = parte.CurrentPhysicalProperties
			parte.CustomPhysicalProperties = PhysicalProperties.new(
				tiene.Density,
				if roza then fisica.Friction else 0,
				tiene.Elasticity,
				if roza then fisica.FrictionWeight else 100,
				tiene.ElasticityWeight
			)
		end
	end
end

function Cuerpo.Nuevo(modelo: Model): any
	local humanoide = modelo:WaitForChild("Humanoid") :: Humanoid
	local raiz = modelo:WaitForChild("HumanoidRootPart") :: BasePart
	local arriba = Esfera.Arriba(raiz.Position)
	local centro = crear("Attachment", raiz, { Name = "Centro" })
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Exclude
	filtro.FilterDescendantsInstances = { modelo }
	filtro.RespectCanCollide = true
	filtro.IgnoreWater = true

	local tendido, grueso = nil, 0
	if modelo:GetAttribute("Criatura") then
		local malla = modelo:WaitForChild("Cuerpo") :: BasePart
		if malla:FindFirstChild("LowerTorso", true) then
			tendido, grueso = DE_ESPALDAS, malla.Size.Z * 0.36
		else
			tendido, grueso = DE_LADO, malla.Size.X * 0.4
		end
	end

	local c = setmetatable({
		Modelo = modelo,
		Humanoide = humanoide,
		Raiz = raiz,
		Direccion = Vector3.zero, -- hacia dónde va; su largo es la fuerza, de 0 a 1
		Destino = nil :: Vector3?, -- si lo tiene, va solo hasta ahí
		Avance = nil :: Vector3?, -- velocidad de un esquive, en vez de la de caminar
		Mirar = nil :: Vector3?, -- hacia dónde mira, si no es hacia donde va
		Giro = nil :: number?, -- lo rápido que se vuelve, si no es lo normal
		Saltar = false,
		Estado = "Aire", -- Suelo, Aire, Agua, Suelto o Muerto
		Arriba = arriba,
		frente = Esfera.Frente(raiz.CFrame, arriba),
		antes = raiz.Position,
		filtro = filtro,
		tendido = tendido :: CFrame?,
		grueso = grueso, -- a qué altura queda del suelo cuando está tendida
		despega = 0,
		dePie = 0,
		pesos = nil :: { [BasePart]: VectorForce }?,
		mover = crear("LinearVelocity", raiz, {
			Name = "Mover",
			Attachment0 = centro,
			RelativeTo = Enum.ActuatorRelativeTo.World,
			MaxForce = 0,
		}),
		derecho = crear("AlignOrientation", raiz, {
			Name = "Derecho",
			Mode = Enum.OrientationAlignmentMode.OneAttachment,
			Attachment0 = centro,
			MaxTorque = 1e6,
			Responsiveness = 60,
			CFrame = Esfera.Enderezar(raiz.CFrame.Rotation, arriba),
		}),
		peso = crear("VectorForce", raiz, {
			Name = "Peso",
			Attachment0 = centro,
			ApplyAtCenterOfMass = true,
			RelativeTo = Enum.ActuatorRelativeTo.World,
			Force = Vector3.zero,
		}),
	}, Cuerpo)
	humanoide.EvaluateStateMachine = false
	rozar(modelo, false)
	vivos[modelo] = c
	modelo.Destroying:Once(function()
		vivos[modelo] = nil
	end)
	return c
end

-- Se vuelve de golpe hacia una dirección.
function Cuerpo:Girar(direccion: Vector3)
	local arriba = Esfera.Arriba(self.Raiz.Position)
	local frente = Esfera.Plano(direccion, arriba)
	if frente.Magnitude < 0.01 then
		return
	end
	local giro = CFrame.lookAlong(Vector3.zero, frente, arriba)
	self.frente = frente.Unit
	self.derecho.CFrame = giro
	self.Raiz.CFrame = giro + self.Raiz.Position
end

function Cuerpo:Cambiar(estado: string)
	if self.Estado == estado then
		return
	end
	if estado == "Suelo" and self.Estado == "Aire" then
		self.Humanoide:ChangeState(Enum.HumanoidStateType.Landed)
	end
	self.Estado = estado
	self.Humanoide:ChangeState(ESTADOS[estado])
end

-- Suelto, cada parte pesa por su cuenta para que caiga como un muñeco.
function Cuerpo:Soltar(suelto: boolean)
	if suelto == (self.pesos ~= nil) then
		return
	end
	self.mover.Enabled = not suelto
	self.derecho.Enabled = not suelto or self.tendido ~= nil
	self.peso.Enabled = not suelto
	rozar(self.Modelo, suelto)
	if suelto then
		self.pesos = {}
		for _, parte in self.Modelo:GetDescendants() do
			if parte:IsA("BasePart") and not parte.Massless then
				local ancla = crear("Attachment", parte, { Name = "Peso" })
				self.pesos[parte] = crear("VectorForce", ancla, {
					Attachment0 = ancla,
					ApplyAtCenterOfMass = true,
					RelativeTo = Enum.ActuatorRelativeTo.World,
				})
			end
		end
	else
		for _, fuerza in self.pesos do
			fuerza.Parent:Destroy()
		end
		self.pesos = nil
		if not self.tendido then
			self.frente = Esfera.Frente(self.Raiz.CFrame, self.Arriba)
		end
		self.dePie = os.clock() + LEVANTARSE
	end
end

-- El suelo bajo los pies: a qué distancia del centro del cuerpo está y su inclinación.
-- Nadie se queda de pie sobre otro: si pisa a alguien, dice también hacia dónde apartarse.
function Cuerpo:Suelo(alcance: number): (number?, Vector3?, Vector3?)
	local raiz, arriba = self.Raiz, self.Arriba
	local pies = Vector3.new(raiz.Size.X * 0.7, 0.2, raiz.Size.X * 0.7)
	local marco = CFrame.lookAlong(raiz.Position, self.frente, arriba)
	local filtro, aparta = if raiz.Size.X > ENORME then Estado.SoloMapa() else self.filtro, nil
	local choque = workspace:Blockcast(marco, pies, -arriba * alcance, filtro)
	local otro = choque and choque.Instance:FindFirstAncestorOfClass("Model")
	if otro and CollectionService:HasTag(otro, Estado.ETIQUETA) then
		local humanoide = Estado.Vivo(otro)
		if humanoide and not humanoide.PlatformStand then
			aparta = Esfera.Plano(raiz.Position - choque.Instance.Position, arriba)
			aparta = if aparta.Magnitude > 0.1 then aparta.Unit else self.frente
		end
		filtro = Estado.SoloMapa()
		choque = workspace:Blockcast(marco, pies, -arriba * alcance, filtro)
	end
	-- Un jugador no sube de un paso a lo que le llega más arriba de la cadera: ahí tiene que saltar.
	local alta = EN_PANTALLA and choque and (raiz.Position - choque.Position):Dot(arriba) < raiz.Size.Y / 2
	if choque and (alta or choque.Normal:Dot(arriba) < LISO) then
		-- Eso, una arista o una pared: lo que cuenta es lo que haya justo debajo.
		choque = workspace:Raycast(raiz.Position, -arriba * alcance, filtro)
	end
	if not choque or choque.Normal:Dot(arriba) < LISO then
		return nil, nil, aparta
	end
	return (raiz.Position - choque.Position):Dot(arriba), choque.Normal, aparta
end

-- En el aire solo se empuja hacia los lados; subir y bajar es cosa del peso.
function Cuerpo:EnElAire(velocidad: Vector3, fuerza: number)
	local mover, arriba = self.mover, self.Arriba
	local derecha = self.frente:Cross(arriba)
	mover.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	mover.PrimaryTangentAxis = self.frente
	mover.SecondaryTangentAxis = derecha
	mover.PlaneVelocity = Vector2.new(velocidad:Dot(self.frente), velocidad:Dot(derecha))
	mover.MaxForce = fuerza
end

-- Sale por el aire a esa velocidad.
function Cuerpo:Lanzar(velocidad: Vector3)
	local raiz = self.Raiz
	self:EnElAire(Esfera.Plano(velocidad, self.Arriba), raiz.AssemblyMass * FUERZA.Aire)
	self.despega = os.clock() + 0.15
	raiz.AssemblyLinearVelocity = velocidad
	self.Estado = "Aire"
	self.Humanoide:ChangeState(Enum.HumanoidStateType.Jumping)
end

function Cuerpo:Brincar(velocidad: number)
	self:Lanzar(Esfera.Plano(self.Raiz.AssemblyLinearVelocity, self.Arriba) + self.Arriba * velocidad)
end

local function rapidezAlCaer(alto: number): number
	return DESPLOME / math.max(alto / 3, 1) ^ 0.8
end

-- Los segundos que una criatura tarda en llegar al suelo desde que la tumban.
function Cuerpo.Desplome(modelo: Model): number?
	local humanoide = modelo:FindFirstChildOfClass("Humanoid")
	local raiz = modelo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not humanoide or not raiz or not modelo:GetAttribute("Criatura") then
		return nil
	end
	return math.rad(88) / rapidezAlCaer(humanoide.HipHeight + raiz.Size.Y / 2)
end

-- Una criatura cae como un árbol: gira sobre sus pies y queda encima del suelo, sin hundirse.
local function tender(c: any)
	local raiz, arriba = c.Raiz, c.Arriba
	local alto = c.Humanoide.HipHeight + raiz.Size.Y / 2
	local rapidez = rapidezAlCaer(alto)
	c.derecho.CFrame = CFrame.lookAlong(Vector3.zero, Esfera.Plano(c.frente, arriba), arriba) * c.tendido
	c.derecho.MaxAngularVelocity = rapidez
	c.derecho.Responsiveness = 20

	local derecha = math.clamp(raiz.CFrame.UpVector:Dot(arriba), 0, 1) -- 1 es de pie y 0, tendida
	local apoyo = alto * derecha + c.grueso * (1 - derecha)
	local distancia = c:Suelo(alto + 1)
	if distancia and distancia < apoyo then
		local velocidad = raiz.AssemblyLinearVelocity
		local plana = Esfera.Plano(velocidad, arriba) * 0.9
		local cae = Esfera.Plano(raiz.CFrame.UpVector, arriba)
		if derecha > 0.1 and cae.Magnitude > 0.05 then
			plana = cae.Unit * alto * derecha * rapidez
		end
		local sube = math.max(velocidad:Dot(arriba), math.min((apoyo - distancia) * 10, 30))
		raiz.AssemblyLinearVelocity = plana + arriba * sube
	end
end

local function caer(c: any)
	local peso = Esfera.GRAVEDAD
	if Esfera.Altura(c.Raiz.Position) < 0 and Esfera.HayMar(c.Raiz.Position) then
		peso *= 0.1
	end
	if c.tendido then
		tender(c)
	end
	for parte, fuerza in c.pesos do
		fuerza.Force = Esfera.Arriba(parte.Position) * (-peso * parte:GetMass())
	end
	c:Cambiar(if c.Humanoide.Health > 0 then "Suelto" else "Muerto")
end

function Cuerpo:Paso(dt: number)
	local raiz, humanoide = self.Raiz, self.Humanoide
	if not raiz:IsDescendantOf(workspace) then
		return
	end
	local arriba = Esfera.Arriba(raiz.Position)
	self.Arriba = arriba
	if (raiz.Position - self.antes).Magnitude > CAMBIO then
		self.frente = Esfera.Frente(raiz.CFrame, arriba) -- mira hacia donde lo dejaron
	end
	self.antes = raiz.Position

	local suelto = humanoide.PlatformStand or humanoide.Health <= 0
	self:Soltar(suelto)
	if suelto then
		caer(self)
		return
	end

	if self.Destino then
		local falta = Esfera.Hacia(raiz.Position, self.Destino)
		self.Direccion = if falta.Magnitude > LLEGAR then falta.Unit else Vector3.zero
		if falta.Magnitude <= LLEGAR then
			self.Destino = nil
		end
	end

	local masa = raiz.AssemblyMass
	local sube = raiz.AssemblyLinearVelocity:Dot(arriba)
	local alto = humanoide.HipHeight + raiz.Size.Y / 2
	local hondo = -Esfera.Altura(raiz.Position)
	local cae = math.max(-sube, 0) * dt -- lo que baja de aquí al siguiente paso
	local distancia, normal, aparta = nil, nil, nil
	if os.clock() > self.despega then
		distancia, normal, aparta = self:Suelo(alto + math.max(BAJADA, cae + 0.3))
	end
	local pisa = distancia ~= nil and (distancia < alto + cae + 0.3 or self.Estado == "Suelo")
	local orilla = if self.Estado == "Agua" then -0.6 else FLOTAR - 0.4
	local nada = hondo > orilla
		and os.clock() > self.despega
		and not (pisa and hondo < HONDO)
		and Esfera.HayMar(raiz.Position)

	local mover = self.mover
	local paso = humanoide.WalkSpeed
	local direccion: Vector3 = self.Direccion
	local avance = self.Avance and Esfera.Plano(self.Avance, arriba)
	local va = avance or Esfera.Plano(direccion, arriba) * paso + (aparta or Vector3.zero) * APARTAR
	local inclina = CFrame.identity
	local peso = 0
	if nada then
		-- Cerca de la superficie se queda a flote, salvo que mire bien hacia abajo.
		local empuje = if avance then 0 else direccion:Dot(arriba)
		if hondo < FLOTAR + 1.5 and empuje > -0.55 then
			empuje = 0
		end
		if self.Saltar then
			empuje = 1
		end
		local flota = if empuje ~= 0 then empuje * paso * 0.85 else math.clamp((hondo - FLOTAR) * 3, -8, 8)
		mover.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		mover.VectorVelocity = va * 0.85 + arriba * flota
		mover.MaxForce = masa * (if avance then FUERZA.Avance else FUERZA.Agua)
		if va.Magnitude > 2 then
			inclina = CFrame.Angles(-TUMBADO, 0, 0)
		end
		self:Cambiar("Agua")
		if self.Saltar and hondo < FLOTAR + 0.5 then
			self:Brincar(45)
		end
	elseif pisa then
		-- Sigue la pendiente y mantiene las piernas a su altura.
		local falta = alto - distancia
		local firme = if falta > 0 then PIERNAS.Sube else PIERNAS.Baja
		local tope = if os.clock() < self.dePie then LEVANTAR else SUBIR
		local vertical = math.clamp(falta * firme, -40, tope) - normal:Dot(va) / normal:Dot(arriba)
		if sube < vertical - 8 then
			raiz.AssemblyLinearVelocity += arriba * (vertical - sube) -- al caer, frenan de golpe
		end
		mover.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		mover.VectorVelocity = va + arriba * vertical
		mover.MaxForce = masa * (if avance then FUERZA.Avance else FUERZA.Suelo)
		self:Cambiar("Suelo")
		if self.Saltar and humanoide.JumpHeight > 0 then
			self:Brincar(math.sqrt(2 * Esfera.GRAVEDAD * humanoide.JumpHeight))
		end
	else
		peso = Esfera.GRAVEDAD
		if EN_PANTALLA and sube < 1 and not workspace:Raycast(raiz.Position, arriba * -VACIO, Estado.SoloMapa()) then
			peso, va = 0, Vector3.zero -- espera quieto a que cargue el suelo, en vez de atravesarlo
			raiz.AssemblyLinearVelocity = Vector3.zero
		end
		self:EnElAire(va, masa * (if avance then FUERZA.Avance else FUERZA.Aire))
		if self.Estado ~= "Aire" or (sube < 0 and humanoide:GetState() == Enum.HumanoidStateType.Jumping) then
			self.Estado = "Aire"
			humanoide:ChangeState(Enum.HumanoidStateType.Freefall)
		end
	end
	self.peso.Force = arriba * (-peso * masa)

	local mirar = Esfera.Plano(if humanoide.AutoRotate then self.Mirar or direccion else Vector3.zero, arriba)
	if mirar.Magnitude < 0.05 then
		mirar = Esfera.Plano(self.frente, arriba)
	end
	self.frente = mirar.Unit
	self.derecho.MaxAngularVelocity = self.Giro or (if self.Mirar then 60 else GIRO)
	self.derecho.Responsiveness = if os.clock() < self.dePie then 14 else 60
	self.derecho.CFrame = CFrame.lookAlong(Vector3.zero, mirar, arriba) * inclina
end

-- Mueve a todos los cuerpos creados desde aquí. Se llama una vez en cada lado.
local empezado = false
function Cuerpo.Empezar()
	if empezado then
		return
	end
	empezado = true
	RunService.PreSimulation:Connect(function(dt)
		for _, c in vivos do
			c:Paso(dt)
		end
	end)
end

return Cuerpo
