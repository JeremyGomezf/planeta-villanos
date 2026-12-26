-- Lo que se ve y se oye de la pelea. No decide daño: dibuja lo que pasa.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Estado = require(Compartido:WaitForChild("Estado"))
local Poderes = require(Compartido:WaitForChild("Poderes"))
local Camara = require(script.Parent:WaitForChild("Camara"))
local Poses = require(script.Parent:WaitForChild("Poses"))

-- De la biblioteca de Roblox (ProSoundEffects), libres para cualquier juego.
-- "Desde" salta el silencio del principio.
local SONIDOS: { [string]: { Id: number, Volumen: number, Desde: number, Tono: number } } = {
	Aire = { Id = 9113305631, Volumen = 0.45, Desde = 0.3, Tono = 1.2 },
	Golpe1 = { Id = 9126229280, Volumen = 0.8, Desde = 0.16, Tono = 1 },
	Golpe2 = { Id = 9126229927, Volumen = 0.8, Desde = 0.25, Tono = 1 },
	Fuerte = { Id = 9125484709, Volumen = 1, Desde = 0, Tono = 1.1 },
	Bloqueo = { Id = 9117197627, Volumen = 0.4, Desde = 0, Tono = 1 },
	Suelo = { Id = 9118693444, Volumen = 0.8, Desde = 0.37, Tono = 0.9 },
	Rayo = { Id = 9116478524, Volumen = 1.6, Desde = 0.12, Tono = 1.3 },
	Pozo = { Id = 9120696698, Volumen = 1.4, Desde = 0.55, Tono = 0.75 },
	Paso = { Id = 9114374049, Volumen = 1.5, Desde = 1.1, Tono = 1.1 },
	Hueso = { Id = 9113544988, Volumen = 1.6, Desde = 0.1, Tono = 1 },
	Furia = { Id = 9125484526, Volumen = 1.2, Desde = 0, Tono = 0.85 },
	Esquive = { Id = 9120734010, Volumen = 0.8, Desde = 0.36, Tono = 1.3 },
}

-- Las texturas de humo y chispas que trae Roblox.
local HUMO = "rbxasset://textures/particles/smoke_main.dds"
local CHISPA = "rbxasset://textures/particles/sparkles_main.dds"
local POLVO = Color3.fromRGB(190, 186, 178)
local SOMBRA = Color3.fromRGB(28, 28, 32)
local HUESO = Color3.fromRGB(226, 218, 190)

local jugador = Players.LocalPlayer

local Efectos = {}

local function animar(objeto: Instance, segundos: number, metas: { [string]: any })
	TweenService:Create(objeto, TweenInfo.new(segundos, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), metas):Play()
end

local function parte(segundos: number, propiedades: { [string]: any }): Part
	local p = Instance.new("Part") :: any
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	for nombre, valor in propiedades do
		p[nombre] = valor
	end
	p.Parent = workspace
	Debris:AddItem(p, segundos)
	return p
end

local function ancla(posicion: Vector3, segundos: number): Attachment
	local punto = Instance.new("Attachment")
	punto.Parent = workspace.Terrain
	punto.WorldPosition = posicion
	Debris:AddItem(punto, segundos)
	return punto
end

local function sonar(nombre: string, posicion: Vector3)
	local datos = SONIDOS[nombre]
	local sonido = Instance.new("Sound")
	sonido.SoundId = "rbxassetid://" .. datos.Id
	sonido.Volume = datos.Volumen
	sonido.TimePosition = datos.Desde
	sonido.PlaybackSpeed = datos.Tono * (0.93 + math.random() * 0.14)
	sonido.RollOffMinDistance = 15
	sonido.RollOffMaxDistance = 220
	sonido.Parent = ancla(posicion, 3)
	sonido:Play()
end

local function emisor(propiedades: { [string]: any }): ParticleEmitter
	local nuevo = Instance.new("ParticleEmitter") :: any
	for nombre, valor in propiedades do
		nuevo[nombre] = valor
	end
	return nuevo
end

local function chispas(posicion: Vector3, cantidad: number)
	local salen = emisor({
		Enabled = false,
		Texture = CHISPA,
		Size = NumberSequence.new(0.35, 0),
		Speed = NumberRange.new(10, 26),
		Lifetime = NumberRange.new(0.12, 0.3),
		Acceleration = Vector3.new(0, -50, 0),
		SpreadAngle = Vector2.new(180, 180),
	})
	salen.Parent = ancla(posicion, 0.5)
	salen:Emit(cantidad)
end

local function polvo(posicion: Vector3, cantidad: number, tamano: number, color: Color3?)
	local sale = emisor({
		Enabled = false,
		Texture = HUMO,
		Color = ColorSequence.new(color or POLVO),
		Size = NumberSequence.new(tamano * 0.4, tamano),
		Transparency = NumberSequence.new(0.55, 1),
		Speed = NumberRange.new(tamano * 1.5, tamano * 4),
		Lifetime = NumberRange.new(0.3, 0.7),
		Drag = 4,
		SpreadAngle = Vector2.new(80, 80),
	})
	sale.Parent = ancla(posicion, 1)
	sale:Emit(cantidad)
end

local function pies(modelo: Model): Vector3
	return modelo:GetPivot().Position - Vector3.new(0, 2.8, 0)
end

local Dibujar: { [string]: (any) -> () } = {}

function Dibujar.Golpe(d)
	local nombre = if d.Combo < 4 then "Golpe" .. d.Combo elseif d.Tipo == "Normal" then "Golpe4" else "Golpe" .. d.Tipo
	Poses.Reproducir(d.Personaje, nombre)
	sonar("Aire", d.Personaje:GetPivot().Position)
end

-- El choque en sí: polvo, sonido y una pausa muy corta que le da peso.
function Dibujar.Choque(d)
	local posicion = d.Objetivo:GetPivot().Position
	polvo(posicion + Vector3.new(0, 0.8, 0), if d.Fuerte then 10 else 4, if d.Fuerte then 3 else 1.5)
	sonar("Golpe" .. math.random(1, 2), posicion)
	if d.Fuerte then
		sonar("Fuerte", posicion)
	else
		Poses.Reproducir(d.Objetivo, "Golpeado" .. math.random(1, 2))
	end
	Poses.Congelar(d.Atacante, if d.Fuerte then 0.1 else 0.05)
	Poses.Congelar(d.Objetivo, 0.05)
	if d.Objetivo == jugador.Character or d.Atacante == jugador.Character then
		Camara.Temblar(posicion, (if d.Fuerte then 1.1 else 0.45) * (if d.Objetivo == jugador.Character then 1.3 else 1))
	end
end

-- Choques que esta pantalla ya mostró antes de que el servidor los confirmara.
local adelantados: { [Model]: number } = {}

function Dibujar.Impacto(d)
	if d.Atacante == jugador.Character and os.clock() - (adelantados[d.Objetivo] or 0) < 0.7 then
		adelantados[d.Objetivo] = nil
	else
		Dibujar.Choque(d)
	end
end

function Dibujar.Bloqueado(d)
	local posicion = d.Objetivo:GetPivot().Position
	local frente = (d.Origen - posicion).Unit
	chispas(posicion + frente * 1.5 + Vector3.new(0, 1, 0), 8)
	sonar("Bloqueo", posicion)
	Camara.Temblar(posicion, 0.3)
end

function Dibujar.GuardiaRota(d)
	local posicion = d.Objetivo:GetPivot().Position
	chispas(posicion, 24)
	sonar("Bloqueo", posicion)
end

-- Rocas que se levantan alrededor de donde cae el golpe.
function Dibujar.Crater(d)
	local filtro = Estado.SoloMapa()
	for i = 1, 11 do
		local giro = math.rad(360 / 11 * i + math.random(-10, 10))
		local lugar = d.Posicion + Vector3.new(math.cos(giro), 0, math.sin(giro)) * d.Radio
		local suelo = workspace:Raycast(lugar + Vector3.new(0, 3, 0), Vector3.new(0, -6, 0), filtro)
		if suelo then
			local arriba = CFrame.lookAt(suelo.Position, d.Posicion)
				* CFrame.Angles(math.rad(-math.random(20, 42)), 0, math.rad(math.random(-14, 14)))
			local abajo = arriba - Vector3.new(0, 2.6, 0)
			local material = suelo.Material
			local color = if suelo.Instance == workspace.Terrain
				then workspace.Terrain:GetMaterialColor(material)
				else suelo.Instance.Color
			local roca = parte(3.4, {
				Size = Vector3.new(2, 1.3, 2.6) * (0.75 + math.random() * 0.6),
				CFrame = abajo,
				Color = color,
				Material = material,
			})
			animar(roca, 0.12, { CFrame = arriba })
			task.delay(2.6, animar, roca, 0.7, { CFrame = abajo })
		end
	end
	polvo(d.Posicion, 26, d.Radio)
	sonar("Suelo", d.Posicion)
	Camara.Temblar(d.Posicion, 1.6)
end

function Dibujar.Esquive(d)
	local nombre = d.Tipo
	if nombre == "Lateral" then
		local derecha = d.Personaje:GetPivot().RightVector:Dot(d.Direccion) > 0
		nombre = if derecha then "Derecha" else "Izquierda"
	end
	Poses.Reproducir(d.Personaje, "Esquive" .. nombre)
	polvo(pies(d.Personaje), 8, 2.5)
	sonar("Esquive", d.Personaje:GetPivot().Position)
end

function Dibujar.Escape(d)
	Poses.Reproducir(d.Personaje, "EsquiveAtras")
	polvo(pies(d.Personaje), 14, 3.5)
	sonar("Esquive", d.Personaje:GetPivot().Position)
end

-- Lo que aparece en la mano mientras se prepara un poder.
local EN_LA_MANO: { [string]: { [string]: any } } = {
	LanzaSolar = {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(7, 0.25, 0.25),
		Color = Poderes.LanzaSolar.Color,
		Material = Enum.Material.Neon,
	},
	PozoNegro = { Shape = Enum.PartType.Ball, Size = Vector3.one * 1.4, Color = Color3.new() },
}

function Dibujar.Carga(d)
	Poses.Reproducir(d.Personaje, d.Poder)
	local mano = d.Personaje:FindFirstChild("RightHand") :: BasePart?
	local propiedades = EN_LA_MANO[d.Poder]
	if mano and propiedades then
		local objeto = parte(Poderes[d.Poder].Preparacion + 0.02, propiedades)
		-- Siempre apunta al frente del personaje, sin girar con la mano.
		task.spawn(function()
			while objeto.Parent and mano.Parent do
				objeto.CFrame = CFrame.lookAlong(mano.Position, d.Personaje:GetPivot().LookVector)
					* CFrame.Angles(0, math.rad(90), 0)
				RunService.PreRender:Wait()
			end
		end)
	end
end

function Dibujar.Rayo(d)
	local largo = (d.Hasta - d.Desde).Magnitude
	if largo < 0.1 then
		return
	end
	local haz = parte(0.3, {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(largo, 0.6, 0.6),
		CFrame = CFrame.lookAt(d.Desde:Lerp(d.Hasta, 0.5), d.Hasta) * CFrame.Angles(0, math.rad(90), 0),
		Color = d.Color,
		Material = Enum.Material.Neon,
		CastShadow = false,
	})
	animar(haz, 0.28, { Size = Vector3.new(largo, 0.05, 0.05), Transparency = 1 })
	chispas(d.Hasta, 14)
	polvo(d.Hasta, 12, 4)
	sonar("Rayo", d.Desde)
	Camara.Temblar(d.Desde, 0.9)
	Camara.Temblar(d.Hasta, 0.9)
end

-- Una esfera negra que se traga el polvo de alrededor.
function Dibujar.Area(d)
	local esfera = parte(d.Duracion + 0.3, {
		Shape = Enum.PartType.Ball,
		Size = Vector3.one * 0.5,
		Position = d.Centro + Vector3.new(0, 5, 0), -- arriba, para no tapar a los atrapados
		Color = Color3.new(),
	})
	animar(esfera, 0.3, { Size = Vector3.one * 5 })
	task.delay(d.Duracion, animar, esfera, 0.3, { Size = Vector3.one * 0.1 })

	local zona = parte(d.Duracion + 1, {
		Size = Vector3.new(d.Radio * 2, 1, d.Radio * 2),
		Position = d.Centro - Vector3.new(0, 2, 0),
		Transparency = 1,
	})
	local entra = emisor({
		Texture = HUMO,
		Color = ColorSequence.new(SOMBRA),
		Size = NumberSequence.new(2.5, 1),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Shape = Enum.ParticleEmitterShape.Cylinder,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
		Speed = NumberRange.new(d.Radio * 1.2, d.Radio * 1.5),
		Lifetime = NumberRange.new(0.6, 0.8),
		Rate = 90,
	})
	entra.Parent = zona
	task.delay(d.Duracion, function()
		entra.Enabled = false
	end)
	sonar("Pozo", d.Centro)
	Camara.Temblar(d.Centro, 0.8)
end

-- Se deshace en humo y aparece del otro lado.
function Dibujar.Impulso(d)
	for i = 0, 3 do
		polvo(d.Desde:Lerp(d.Hasta, i / 3), 8, 3.5, SOMBRA)
	end
	sonar("Paso", d.Desde)
end

function Dibujar.Aparicion(d)
	local suelo = d.Posicion - Vector3.new(0, 3, 0)
	for i = 1, 7 do
		local giro = math.rad(360 / 7 * i)
		local base = suelo + Vector3.new(math.cos(giro), 0, math.sin(giro)) * 2.4
		local hueso = parte(0.7, {
			Size = Vector3.new(0.45, 4 + math.random() * 2, 0.45),
			CFrame = CFrame.new(base - Vector3.new(0, 3, 0))
				* CFrame.Angles(math.sin(giro) * 0.35, 0, -math.cos(giro) * 0.35),
			Color = HUESO,
		})
		animar(hueso, 0.15, { CFrame = hueso.CFrame + Vector3.new(0, 3.6, 0) })
		task.delay(0.35, animar, hueso, 0.3, { CFrame = hueso.CFrame - Vector3.new(0, 3, 0) })
	end
	polvo(suelo, 16, 4)
	sonar("Hueso", d.Posicion)
end

-- Una sacudida y, mientras dura la furia, humo oscuro saliendo del cuerpo.
function Dibujar.Furia(d)
	Poses.Reproducir(d.Personaje, "Desatar")
	local posicion = d.Personaje:GetPivot().Position
	polvo(pies(d.Personaje), 30, 8)
	sonar("Furia", posicion)
	Camara.Temblar(posicion, 2)

	local pecho = d.Personaje:FindFirstChild("UpperTorso")
	if pecho then
		local sale = emisor({
			Texture = HUMO,
			Color = ColorSequence.new(SOMBRA),
			Size = NumberSequence.new(1.2, 2.6),
			Transparency = NumberSequence.new(0.5, 1),
			Speed = NumberRange.new(2, 4),
			Lifetime = NumberRange.new(0.5, 0.9),
			Rate = 22,
			SpreadAngle = Vector2.new(30, 30),
		})
		sale.Parent = pecho
		Debris:AddItem(sale, d.Duracion)
	end
end

-- Muestra un golpe propio al instante, si parece que va a entrar.
function Efectos.Adelantar(atacante: Model, objetivo: Model, fuerte: boolean)
	if
		objetivo:GetAttribute("Bloqueando")
		or Estado.Activo(objetivo, "IntocableHasta")
		or Estado.Activo(objetivo, "DerribadoHasta")
	then
		return
	end
	adelantados[objetivo] = os.clock()
	Dibujar.Choque({ Atacante = atacante, Objetivo = objetivo, Fuerte = fuerte })
end

function Efectos.Dibujar(tipo: string, datos: { [string]: any })
	-- Un personaje pudo desaparecer mientras llegaba el aviso.
	for _, nombre in { "Personaje", "Objetivo", "Atacante" } do
		if datos[nombre] and not datos[nombre]:IsDescendantOf(workspace) then
			return
		end
	end
	Dibujar[tipo](datos)
end

-- La guardia y la protección de recién aparecido se ven en todos los personajes.
local function vigilar(modelo: Instance)
	if not modelo:IsA("Model") then
		return
	end
	local function guardia()
		if modelo == jugador.Character then
			return -- la suya ya se muestra al pulsar la tecla
		elseif modelo:GetAttribute("Bloqueando") then
			Poses.Reproducir(modelo, "Bloqueo")
		else
			Poses.Soltar(modelo, "Bloqueo")
		end
	end
	local escudo: ForceField? = nil
	local function proteccion()
		local falta = (modelo:GetAttribute("IntocableHasta") or 0) - Estado.Ahora()
		if falta > 1 and not escudo then
			escudo = Instance.new("ForceField")
			escudo.Parent = modelo
		elseif falta <= 0 and escudo then
			escudo:Destroy()
			escudo = nil
		end
		if escudo then
			task.delay(falta, proteccion)
		end
	end
	modelo:GetAttributeChangedSignal("Bloqueando"):Connect(guardia)
	modelo:GetAttributeChangedSignal("IntocableHasta"):Connect(proteccion)
	guardia()
	proteccion()
end

CollectionService:GetInstanceAddedSignal(Estado.ETIQUETA):Connect(vigilar)
for _, modelo in CollectionService:GetTagged(Estado.ETIQUETA) do
	vigilar(modelo)
end

return Efectos
