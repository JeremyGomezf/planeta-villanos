-- Lo que se ve y se oye de la pelea. No decide daño: dibuja lo que pasa.
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")

local Mallas = ReplicatedStorage:WaitForChild("Mallas") -- rocas, troncos, cristales y manos
local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Armas = require(Compartido:WaitForChild("Armas"))
local Cuerpo = require(Compartido:WaitForChild("Cuerpo"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Poderes = require(Compartido:WaitForChild("Poderes"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Camara = require(script.Parent:WaitForChild("Camara"))
local Poses = require(script.Parent:WaitForChild("Poses"))

-- De la biblioteca de Roblox (ProSoundEffects), libres para cualquier juego.
-- "Desde" salta el silencio del principio. "Dura" es para los que siguen sonando después de
-- tres segundos.
type Sonido = { Id: number, Volumen: number, Desde: number, Tono: number, Dura: number? }
local SONIDOS: { [string]: Sonido } = {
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
	Llaves = { Id = 9113849435, Volumen = 5, Desde = 0.9, Tono = 0.8 },
	Cadena = { Id = 9113763820, Volumen = 0.6, Desde = 1.15, Tono = 0.85 },
	Barrido = { Id = 9120728815, Volumen = 1.6, Desde = 0.1, Tono = 0.75 },
	Pisada = { Id = 9116478399, Volumen = 0.9, Desde = 0.12, Tono = 0.85 },
	Quebrado = { Id = 9125404769, Volumen = 1.2, Desde = 0, Tono = 0.9 },
	Ladrillo = { Id = 9119037874, Volumen = 0.9, Desde = 0.03, Tono = 1 },
	Escombro = { Id = 9125869505, Volumen = 1.6, Desde = 0, Tono = 0.75 },
	Frasco = { Id = 9114595903, Volumen = 1, Desde = 0, Tono = 1 },
	Beber = { Id = 9114171957, Volumen = 3, Desde = 0.4, Tono = 1.1 },
	Rugido = { Id = 9113980319, Volumen = 3, Desde = 0.2, Tono = 0.9 },
	Bufido = { Id = 9125467848, Volumen = 2, Desde = 0.13, Tono = 0.95 },
	Bramido = { Id = 9114300941, Volumen = 1.5, Desde = 0.2, Tono = 0.7 },
	Chillido = { Id = 9125474863, Volumen = 0.6, Desde = 1.3, Tono = 1.1 },
	Siseo = { Id = 9125475729, Volumen = 4.5, Desde = 0.04, Tono = 1 },
	Ladrido = { Id = 9120790555, Volumen = 1.4, Desde = 0.2, Tono = 0.85 },
	Aullido = { Id = 9120790529, Volumen = 0.9, Desde = 0.34, Tono = 0.85 },
	Murcielagos = { Id = 9125386815, Volumen = 5, Desde = 0.3, Tono = 1 },
	Alas = { Id = 9120774193, Volumen = 1.5, Desde = 0.22, Tono = 0.9 },
	Cuerno = { Id = 9114820307, Volumen = 0.9, Desde = 0.32, Tono = 0.9, Dura = 5 },
	Trueno = { Id = 9120016241, Volumen = 1.4, Desde = 0.43, Tono = 1, Dura = 6 },
	Servo = { Id = 9118327718, Volumen = 1.6, Desde = 0.02, Tono = 0.9 },
	Zumbido = { Id = 9114277757, Volumen = 2.4, Desde = 0.02, Tono = 1 },
	Descarga = { Id = 9114277402, Volumen = 1.8, Desde = 0.17, Tono = 0.85 },
	Latigo = { Id = 9120663217, Volumen = 0.9, Desde = 0.19, Tono = 0.9 },
	Escudo = { Id = 9119072660, Volumen = 0.5, Desde = 0, Tono = 0.9 },
	Hielo = { Id = 9114857473, Volumen = 0.9, Desde = 0.4, Tono = 0.85 },
	Vidrio = { Id = 9114615010, Volumen = 1.2, Desde = 0.29, Tono = 0.8 },
	Madera = { Id = 9120801590, Volumen = 0.8, Desde = 0.44, Tono = 0.8 },
	Viscoso = { Id = 9113519564, Volumen = 0.8, Desde = 0.02, Tono = 0.7 },
}

-- Las texturas de humo y chispas que trae Roblox.
local HUMO = "rbxasset://textures/particles/smoke_main.dds"
local CHISPA = "rbxasset://textures/particles/sparkles_main.dds"
local POLVO = Color3.fromRGB(190, 186, 178)
local SOMBRA = Color3.fromRGB(28, 28, 32)
local HUESO = Color3.fromRGB(226, 218, 190)
local TIERRA = Color3.fromRGB(112, 92, 72)
local BREA = Color3.fromRGB(26, 22, 24)
local CENTELLA = Color3.fromRGB(196, 220, 255)
local ORO = Color3.fromRGB(236, 190, 84)
local GRUMO = { TextureID = "", Material = Enum.Material.CrackedLava, Color = Color3.fromRGB(255, 130, 40) }

-- Lo que tiran los enemigos: una malla de ReplicatedStorage.Mallas estirada hasta ese largo o,
-- si no la tiene, una pieza sencilla. "Polvo" es el que levanta al caer. Lo que alguien ya
-- lleva en la mano sale de ahí tal cual: de eso solo importa cómo vuela.
type Proyectil = {
	Polvo: number,
	Suena: string,
	Malla: string?,
	Largo: number?,
	Aspecto: { [string]: any }?,
	Vuela: string?, -- "Recto", como una lanza; "Disco", como un plato; si no, dando tumbos
	Vuelve: boolean?, -- regresa a la mano
}
local PROYECTILES: { [string]: Proyectil } = {
	Ladrillo = {
		Polvo = 2.5,
		Suena = "Ladrillo",
		Aspecto = {
			Size = Vector3.new(0.6, 0.55, 1.2),
			Color = Color3.fromRGB(142, 74, 56),
			Material = Enum.Material.Brick,
		},
	},
	Escombro = {
		Polvo = 8,
		Suena = "Escombro",
		Aspecto = {
			Size = Vector3.new(7.5, 5, 6),
			Color = Color3.fromRGB(148, 138, 126),
			Material = Enum.Material.Concrete,
		},
	},
	Piedra = { Polvo = 2.5, Suena = "Ladrillo", Malla = "Roca", Largo = 1.6 },
	Roca = { Polvo = 7, Suena = "Escombro", Malla = "Roca", Largo = 5.5 },
	Penasco = { Polvo = 13, Suena = "Escombro", Malla = "Roca", Largo = 14 },
	Hielo = {
		Polvo = 6,
		Suena = "Hielo",
		Malla = "Roca",
		Largo = 5,
		Aspecto = { TextureID = "", Material = Enum.Material.Ice, Color = Color3.fromRGB(186, 220, 240) },
	},
	Tronco = { Polvo = 7, Suena = "Madera", Malla = "Tronco", Largo = 13 },
	Brea = { Polvo = 3, Suena = "Viscoso", Malla = "Roca", Largo = 1.8, Aspecto = GRUMO },
	Goteron = { Polvo = 9, Suena = "Viscoso", Malla = "Roca", Largo = 7.5, Aspecto = GRUMO },
	Retazo = {
		Polvo = 11,
		Suena = "Escombro",
		Malla = "Roca",
		Largo = 9.5,
		Aspecto = { TextureID = "", Material = Enum.Material.Grass, Color = Color3.fromRGB(98, 124, 66) },
	},
	EscudoLuna = { Polvo = 3, Suena = "Escudo", Vuela = "Disco", Vuelve = true },
	Lanza = { Polvo = 3, Suena = "Escudo", Vuela = "Recto" },
	Martillo = { Polvo = 9, Suena = "Trueno", Vuelve = true },
}

-- Lo que estiran para agarrar a alguien de lejos.
local TIRAS: { [string]: { Color: Color3, Ancho: number } } = {
	Brea = { Color = BREA, Ancho = 0.7 },
	Vendas = { Color = Color3.fromRGB(196, 180, 146), Ancho = 0.5 },
	Hilo = { Color = ORO, Ancho = 0.4 },
}

local GOLPES = { 1, 2, 1, 3 } -- qué pose toca en cada golpe del combo a quien pega a su manera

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

-- "talla" es lo grande que es quien lo hace: los enormes suenan más grave y más lejos.
local function sonar(nombre: string, posicion: Vector3, talla: number?)
	local datos, grande = SONIDOS[nombre], talla or 1
	local dura = datos.Dura or 3
	local sonido = Instance.new("Sound")
	sonido.SoundId = "rbxassetid://" .. datos.Id
	sonido.Volume = datos.Volumen
	sonido.TimePosition = datos.Desde
	sonido.PlaybackSpeed = datos.Tono * (0.93 + math.random() * 0.14) / math.sqrt(grande)
	sonido.RollOffMinDistance = 15 * grande
	sonido.RollOffMaxDistance = 220 * grande
	sonido.Parent = ancla(posicion, dura)
	sonido:Play()
	task.delay(dura - 0.8, animar, sonido, 0.8, { Volume = 0 })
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
		Acceleration = Esfera.Arriba(posicion) * -50,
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

-- Una malla de las que comparten todos, estirada hasta ese largo.
local function malla(segundos: number, nombre: string, largo: number, propiedades: { [string]: any }?): MeshPart
	local m = Mallas[nombre]:Clone() :: any
	m.Size *= largo / math.max(m.Size.X, m.Size.Y, m.Size.Z)
	for propiedad, valor in propiedades or {} do
		m[propiedad] = valor
	end
	m.Parent = workspace
	Debris:AddItem(m, segundos)
	return m
end

local function sobre(posicion: Vector3, altura: number): Vector3
	return posicion + Esfera.Arriba(posicion) * altura
end

local function pies(modelo: Model): Vector3
	return sobre(Zonas.Parado(modelo), -2.8)
end

-- Cuántas veces más grande que alguien normal es.
local function talla(modelo: Model): number
	local raiz = modelo:FindFirstChild("HumanoidRootPart") :: BasePart?
	return if raiz then math.max(raiz.Size.X / 2.6, 1) else 1
end

-- Las manos de las criaturas son huesos.
local function lugarDe(mano: Instance): Vector3
	return if mano:IsA("Bone") then mano.TransformedWorldCFrame.Position else (mano :: BasePart).Position
end

-- De dónde le sale un rayo: de la mano o, si no tiene, de la punta de abajo.
local function punta(modelo: Model): Vector3
	local mano = modelo:FindFirstChild("RightHand", true)
	if mano then
		return lugarDe(mano)
	end
	local cuerpo = modelo:FindFirstChild("Cuerpo") :: BasePart?
	local cadera = cuerpo and cuerpo:FindFirstChild("Cadera") :: Bone?
	if not cuerpo or not cadera then
		return modelo:GetPivot().Position
	end
	return cadera.TransformedWorldCFrame * (Vector3.new(0, -cuerpo.Size.Y / 2, 0) - cadera.Position)
end

-- El color del suelo tal como se ve: cada material del terreno tiene su propio tinte.
local function colorDe(suelo: RaycastResult): Color3
	local terreno = workspace.Terrain
	if suelo.Instance ~= terreno then
		return (suelo.Instance :: BasePart).Color
	end
	-- La celda de la superficie puede estar vacía; entonces manda la de más adentro.
	for hondo = 1, 5, 2 do
		local esquina = terreno:WorldToCell(suelo.Position - suelo.Normal * hondo) * 4
		local region = Region3.new(esquina, esquina + Vector3.one * 4)
		local indice = terreno:ReadVoxelChannels(region, 4, { "SolidMaterialIndex" }).SolidMaterialIndex[1][1][1]
		if indice > 0 then
			local _, _, color = terreno:GetMaterialSlot(indice)
			return color
		end
	end
	return terreno:GetMaterialColor(suelo.Material)
end

-- Una barra de luz que se apaga.
local function barra(desde: Vector3, hasta: Vector3, grueso: number, color: Color3, segundos: number)
	local largo = (hasta - desde).Magnitude
	if largo < 0.1 then
		return
	end
	local haz = parte(segundos + 0.02, {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(largo, grueso, grueso),
		CFrame = CFrame.lookAt(desde:Lerp(hasta, 0.5), hasta) * CFrame.Angles(0, math.rad(90), 0),
		Color = color,
		Material = Enum.Material.Neon,
		CastShadow = false,
	})
	animar(haz, segundos, { Size = Vector3.new(largo, 0.05, 0.05), Transparency = 1 })
end

-- Algo que sale de golpe del suelo, se queda un momento y se vuelve a hundir.
local function brota(objeto: BasePart, suelo: Vector3, inclina: number, segundos: number)
	local alto = objeto.Size.Y
	local fuera = Esfera.Marco(suelo) * CFrame.Angles(0, math.random() * 6.3, 0) * CFrame.Angles(inclina, 0, 0)
	local dentro = fuera * CFrame.new(0, -alto * 0.6, 0)
	objeto.CFrame = dentro
	animar(objeto, 0.13, { CFrame = fuera * CFrame.new(0, alto * 0.42, 0) })
	task.delay(segundos, animar, objeto, 0.45, { CFrame = dentro })
end

-- El suelo en algún sitio al azar alrededor de un punto.
local function sueloCerca(centro: Vector3, radio: number): Vector3
	local giro = CFrame.Angles(0, math.random() * 6.3, 0)
	local lugar = (Esfera.Marco(centro) * giro * CFrame.new(0, 1, radio)).Position
	return Zonas.Suelo(lugar, 6) or centro
end

-- Rocas que se levantan en ruedo alrededor de un punto y vuelven a hundirse.
local function rocas(centro: Vector3, radio: number, cuantas: number, tamano: number, segundos: number)
	local filtro = Estado.SoloMapa()
	local arriba = Esfera.Arriba(centro)
	for i = 1, cuantas do
		local giro = math.rad(360 / cuantas * i + math.random(-10, 10))
		local lugar = (Esfera.Marco(centro) * CFrame.Angles(0, giro, 0) * CFrame.new(0, 3, radio)).Position
		local suelo = workspace:Raycast(lugar, arriba * -6, filtro)
		if suelo then
			local fuera = CFrame.lookAt(suelo.Position, centro, arriba)
				* CFrame.Angles(math.rad(-math.random(20, 42)), 0, math.rad(math.random(-14, 14)))
			local dentro = fuera - arriba * 2.6 * tamano
			local roca = parte(segundos + 0.8, {
				Size = Vector3.new(2, 1.3, 2.6) * tamano * (0.75 + math.random() * 0.6),
				CFrame = dentro,
				Color = colorDe(suelo),
				Material = suelo.Material,
			})
			animar(roca, 0.12, { CFrame = fuera })
			task.delay(segundos, animar, roca, 0.7, { CFrame = dentro })
		end
	end
end

local Dibujar: { [string]: (any) -> () } = {}

function Dibujar.Golpe(d)
	local arma = Armas.De(d.Personaje)
	local suyos = if arma then arma.Golpes else d.Personaje:GetAttribute("Golpes")
	local nombre = if d.Combo == 4 and d.Tipo ~= "Normal"
		then "Golpe" .. d.Tipo
		elseif suyos then suyos .. GOLPES[d.Combo]
		else "Golpe" .. d.Combo
	Poses.Reproducir(d.Personaje, nombre, if arma then arma.Preparacion else nil)
	sonar("Aire", d.Personaje:GetPivot().Position, if arma then 1.6 else nil)
end

-- Donde le dan a uno grande: en el lado de quien pega y a su altura.
local function borde(modelo: Model, quien: Vector3): Vector3
	local raiz = modelo:FindFirstChild("HumanoidRootPart") :: BasePart
	local arriba = Esfera.Arriba(raiz.Position)
	local hacia = Esfera.Plano(quien - raiz.Position, arriba)
	local alto = raiz.Size.Y / 2
	local bajo = (raiz.Position - pies(modelo)):Dot(arriba)
	local fuera = if hacia.Magnitude > 0.1 then hacia.Unit * math.min(raiz.Size.X * 0.55, hacia.Magnitude) else hacia
	return raiz.Position + fuera + arriba * math.clamp((quien - raiz.Position):Dot(arriba), 1 - bajo, alto)
end

-- El choque en sí: polvo, sonido y una pausa muy corta que le da peso. A los que aguantan
-- los golpes no se les mueve la pose, para que se siga viendo lo que preparan.
function Dibujar.Choque(d)
	local posicion = d.Objetivo:GetPivot().Position
	local firme = d.Objetivo:GetAttribute("Firme")
	if firme then
		posicion = borde(d.Objetivo, d.Atacante:GetPivot().Position)
	end
	polvo(sobre(posicion, 0.8), if d.Fuerte then 10 else 4, if d.Fuerte then 3 else 1.5)
	sonar("Golpe" .. math.random(1, 2), posicion)
	if d.Fuerte then
		sonar("Fuerte", posicion)
	elseif not firme and Estado.Vivo(d.Objetivo) then
		Poses.Reproducir(d.Objetivo, "Golpeado" .. math.random(1, 2))
	end
	Poses.Congelar(d.Atacante, if d.Fuerte then 0.1 else 0.05)
	if not firme then
		Poses.Congelar(d.Objetivo, 0.05)
	end
	if d.Objetivo == jugador.Character or d.Atacante == jugador.Character then
		local cuanto = if d.Objetivo == jugador.Character then 1.3 else 1
		Camara.Temblar(posicion, (if d.Fuerte then 1.1 else 0.45) * cuanto)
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
	chispas(sobre(posicion + frente * 1.5, 1), 8)
	sonar("Bloqueo", posicion)
	Camara.Temblar(posicion, 0.3)
end

function Dibujar.GuardiaRota(d)
	local posicion = d.Objetivo:GetPivot().Position
	chispas(posicion, 24)
	sonar("Bloqueo", posicion)
end

function Dibujar.Crater(d)
	rocas(d.Posicion, d.Radio, 11, 1, 2.6)
	polvo(d.Posicion, 26, d.Radio)
	sonar("Suelo", d.Posicion)
	Camara.Temblar(d.Posicion, 1.6)
end

-- Un objeto que se va a tirar, todavía sin colocar.
local function proyectil(que: string, segundos: number): BasePart
	local datos = PROYECTILES[que]
	return if datos.Malla
		then malla(segundos, datos.Malla, datos.Largo or 1, datos.Aspecto)
		else parte(segundos, datos.Aspecto or {})
end

-- La pose con que un enemigo avisa lo que va a hacer.
function Dibujar.Tecnica(d)
	local modelo: Model = d.Personaje
	Poses.Reproducir(modelo, d.Pose, d.Aviso)
	if d.Sonido then
		sonar(d.Sonido, modelo:GetPivot().Position, talla(modelo))
	end
	if d.Color then
		-- Un rayo se va juntando en la punta: chispas que acuden y una luz que crece.
		local claro = d.Color:Lerp(Color3.new(1, 1, 1), 0.7)
		local centro = parte(d.Aviso, { Shape = Enum.PartType.Ball, Color = claro, Material = Enum.Material.Neon })
		local alrededor = parte(d.Aviso + 0.4, { Size = Vector3.one * (2 + d.Radio * 1.5), Transparency = 1 })
		local acuden = emisor({
			Texture = CHISPA,
			Color = ColorSequence.new(d.Color),
			LightEmission = 1,
			LockedToPart = true,
			Shape = Enum.ParticleEmitterShape.Sphere,
			ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
			Size = NumberSequence.new(0.15 + d.Radio * 0.25, 0.05),
			Speed = NumberRange.new(alrededor.Size.X * 1.6),
			Lifetime = NumberRange.new(0.3),
			Rate = 70,
		})
		acuden.Parent = alrededor
		local luz = Instance.new("PointLight")
		luz.Color, luz.Range = d.Color, 10 + d.Radio * 4
		luz.Parent = alrededor
		local inicio = os.clock()
		while centro.Parent and modelo.Parent do
			local junto = (os.clock() - inicio) / d.Aviso
			centro.Size = Vector3.one * (0.1 + d.Radio * 0.3 * junto)
			centro.Position = punta(modelo)
			alrededor.Position = centro.Position
			luz.Brightness = 4 * junto
			RunService.PreRender:Wait()
		end
		acuden.Enabled, luz.Enabled = false, false
		return
	end
	local enLaMano = d.Lanza and modelo:FindFirstChild(d.Lanza)
	if enLaMano and enLaMano:IsA("MeshPart") then
		-- Lo que tira sale de su mano; un momento después ya tiene otro, o le volvió.
		task.wait(d.Aviso)
		enLaMano.LocalTransparencyModifier = 1
		task.wait(if PROYECTILES[d.Lanza].Vuelve then 1.6 else 1)
		enLaMano.LocalTransparencyModifier = 0
	elseif d.Lanza then
		-- Si no lo llevaba, lo arranca del suelo; lo pequeño le cabe en una mano.
		local derecha, izquierda = modelo:FindFirstChild("RightHand", true), modelo:FindFirstChild("LeftHand", true)
		if not derecha or not izquierda then
			return
		end
		local pesa = PROYECTILES[d.Lanza].Polvo > 4
		task.wait(d.Aviso * 0.38)
		if pesa then
			polvo(lugarDe(derecha), 14, PROYECTILES[d.Lanza].Polvo * 0.75)
			sonar("Escombro", lugarDe(derecha))
		end
		local objeto = proyectil(d.Lanza, d.Aviso * 0.62)
		while objeto.Parent and modelo.Parent do
			local medio = if pesa then lugarDe(derecha):Lerp(lugarDe(izquierda), 0.5) else lugarDe(derecha)
			objeto.CFrame = Esfera.Marco(medio, modelo:GetPivot().LookVector)
				* CFrame.new(0, objeto.Size.Y * 0.32, 0)
				* CFrame.Angles(0, if objeto.Size.Z > objeto.Size.Y * 2 then math.rad(90) else 0, 0)
			RunService.PreRender:Wait()
		end
	end
end

-- Una tira que sale de la mano como un látigo, ondeando, llega lejos y vuelve.
local function estirar(mano: Instance, hasta: Vector3, datos: { [string]: any })
	local de = if mano:IsA("Attachment") then mano else mano:FindFirstChildOfClass("Attachment")
	if not de then
		return
	end
	local extremo = ancla(lugarDe(mano), 0.6)
	local tira = Instance.new("Beam")
	tira.Attachment0, tira.Attachment1 = de :: Attachment, extremo
	tira.Color = ColorSequence.new(datos.Color)
	tira.Width0, tira.Width1 = datos.Ancho, datos.Ancho * 0.25
	tira.FaceCamera = true
	tira.LightInfluence = 1
	tira.Transparency = NumberSequence.new(0)
	tira.Segments = 24
	local vaiven = (hasta - lugarDe(mano)).Magnitude * (if math.random() < 0.5 then 0.35 else -0.35)
	tira.CurveSize0, tira.CurveSize1 = vaiven, vaiven
	tira.Parent = extremo
	animar(tira, 0.4, { CurveSize0 = -vaiven * 0.7, CurveSize1 = -vaiven })
	animar(extremo, 0.1, { WorldPosition = hasta })
	task.wait(0.17)
	animar(extremo, 0.35, { WorldPosition = lugarDe(mano) })
end

function Dibujar.Barrido(d)
	local suelo = pies(d.Personaje)
	local marco = Esfera.Marco(suelo, d.Hacia)
	if d.Que then
		sonar("Latigo", suelo)
		local cuantas = math.clamp(math.round(d.Angulo / 13), 1, 4)
		for i = 1, cuantas do
			local lado = if d.Que == "Brea" and i % 2 == 0 then "LeftHand" else "RightHand"
			local mano = d.Personaje:FindFirstChild(lado, true)
			local giro = math.rad(d.Angulo * 0.8 * ((i - 0.5) / cuantas - 0.5))
			if mano then
				local hasta = (marco * CFrame.Angles(0, giro, 0) * CFrame.new(0, 3, -d.Radio)).Position
				task.spawn(estirar, mano, hasta, TIRAS[d.Que])
			end
		end
		return
	end
	sonar("Barrido", suelo, math.max(d.Radio / 14, 1))
	if d.Personaje:FindFirstChild("Manojo") then
		sonar("Cadena", suelo)
	end
	local lados = math.min(d.Angulo * 0.45, 180)
	for giro = -lados, lados, lados / 2 do
		polvo((marco * CFrame.Angles(0, math.rad(giro), 0) * CFrame.new(0, 0, -d.Radio * 0.8)).Position, 3, d.Radio / 4)
	end
	if d.Radio > 18 then
		Camara.Temblar(suelo, 1.4)
	end
end

-- Una onda de rocas que se abre desde donde pegó. Las de los titanes levantan rocas más
-- grandes y más separadas.
function Dibujar.Onda(d)
	local grande = math.clamp(d.Radio / 32, 1, 2)
	polvo(d.Centro, 30, 9 * grande)
	sonar("Suelo", d.Centro, grande)
	sonar("Escombro", d.Centro, grande)
	Camara.Temblar(d.Centro, 2.4 * grande)
	for radio = 5 * grande, d.Radio, 6 * grande do
		task.delay(radio / d.Velocidad, function()
			rocas(d.Centro, radio, 6 + math.floor(radio / 2.5 / grande), grande, 0.25)
		end)
	end
end

-- "Humo": se deshace en él mientras corre.
function Dibujar.Embestida(d)
	local modelo: Model = d.Personaje
	local cuerpo = modelo:FindFirstChild("Cuerpo") :: BasePart?
	sonar(if d.Radio > 6 then "Quebrado" else "Esquive", modelo:GetPivot().Position)
	local fin = os.clock() + d.Segundos
	while os.clock() < fin and modelo:IsDescendantOf(workspace) do
		local suelo = pies(modelo)
		if d.Que == "Humo" and cuerpo then
			polvo(sobre(suelo, 3), 7, 4.5, SOMBRA)
			cuerpo.LocalTransparencyModifier = 0.75
		else
			polvo(suelo, 5, d.Radio * 0.85)
			Camara.Temblar(suelo, 0.6 * (d.Radio / 7) ^ 2)
		end
		task.wait(0.07)
	end
	if d.Que == "Humo" and cuerpo then
		cuerpo.LocalTransparencyModifier = 0
	end
end

-- Lleva algo por el aire de un sitio a otro. "alto" es lo que sube a medio camino.
local function volar(
	objeto: BasePart,
	desde: Vector3,
	hasta: () -> Vector3,
	alto: number,
	segundos: number,
	vuela: string?
)
	local vueltas = Vector3.new(math.random(4, 9), math.random(-3, 3), math.random(-3, 3))
	local inicio, avance = os.clock(), 0
	local antes = desde
	repeat
		avance = math.min((os.clock() - inicio) / segundos, 1)
		local meta = hasta()
		local arriba = Esfera.Arriba(meta)
		local ahora = desde:Lerp(meta, avance) + arriba * (4 * alto * avance * (1 - avance))
		local rumbo = if (ahora - antes).Magnitude > 0.01 then ahora - antes else meta - desde
		if vuela == "Recto" then
			objeto.CFrame = CFrame.lookAlong(ahora, rumbo, arriba) * CFrame.Angles(math.rad(-90), 0, 0)
		elseif vuela == "Disco" then
			local giro = CFrame.Angles(0, 0, avance * segundos * 26)
			objeto.CFrame = Esfera.Marco(ahora) * CFrame.Angles(math.rad(82), 0, 0) * giro
		else
			local giro = vueltas * avance
			objeto.CFrame = CFrame.new(ahora) * CFrame.Angles(giro.X, giro.Y, giro.Z)
		end
		antes = ahora
		RunService.PreRender:Wait()
	until avance >= 1
end

function Dibujar.Proyectil(d)
	local datos = PROYECTILES[d.Que]
	local suyo = d.Personaje and d.Personaje:FindFirstChild(d.Que)
	local objeto: BasePart
	if suyo and suyo:IsA("MeshPart") then
		objeto = suyo:Clone()
		objeto:ClearAllChildren()
		objeto.LocalTransparencyModifier = 0
		objeto.Anchored = true
		objeto.Parent = workspace
		Debris:AddItem(objeto, d.Segundos + 1.5)
	else
		objeto = proyectil(d.Que, d.Segundos + 0.5)
	end
	local lejos = (d.Hasta - d.Desde).Magnitude
	sonar("Aire", d.Desde)
	volar(objeto, d.Desde, function()
		return d.Hasta
	end, if datos.Vuela then lejos * 0.05 else 2 + lejos * 0.16, d.Segundos, datos.Vuela)
	polvo(d.Hasta, 12, datos.Polvo)
	sonar(datos.Suena, d.Hasta)
	if d.Radio > 6 then
		local grande = math.clamp(d.Radio / 9, 1, 1.8)
		rocas(d.Hasta, d.Radio * 0.55, 9, grande, 1.4)
		sonar("Suelo", d.Hasta, grande)
		Camara.Temblar(d.Hasta, 1.8 * grande)
	end
	if datos.Vuelve and d.Personaje:IsDescendantOf(workspace) then
		volar(objeto, d.Hasta, function()
			return punta(d.Personaje)
		end, 3, math.clamp(lejos / 130, 0.25, 0.7), datos.Vuela)
	end
	objeto:Destroy()
end

function Dibujar.Salto(d)
	local suelo = pies(d.Personaje)
	polvo(suelo, 10, d.Radio * 0.4)
	sonar(if d.Radio > 10 then "Barrido" else "Esquive", suelo, talla(d.Personaje))
end

-- Cae con todo su peso.
function Dibujar.Estallido(d)
	local grande = math.clamp(d.Radio / 12, 0.6, 2)
	polvo(d.Posicion, 14 + 10 * grande, 6 * grande)
	sonar("Suelo", d.Posicion, math.max(grande, 1))
	if d.Radio > 10 then
		rocas(d.Posicion, d.Radio * 0.5, 11, grande, 1.6)
		sonar("Escombro", d.Posicion, math.max(grande, 1))
	end
	Camara.Temblar(d.Posicion, 1.3 * grande)
end

function Dibujar.Haz(d)
	local desde = punta(d.Personaje)
	barra(desde, d.Hasta, d.Radio * 0.9, d.Color, 0.35)
	barra(desde, d.Hasta, d.Radio * 0.35, Color3.new(1, 1, 1), 0.28)
	chispas(d.Hasta, 16)
	polvo(d.Hasta, 12, 2 + d.Radio)
	sonar("Descarga", desde)
	Camara.Temblar(desde, 0.9)
	Camara.Temblar(d.Hasta, 0.9)
end

-- Un rayo quebrado que cae del cielo, con alguna rama.
local function relampago(suelo: Vector3)
	local arriba = Esfera.Arriba(suelo)
	local marco = Esfera.Marco(suelo)
	local function quebrado(desde: Vector3, hasta: Vector3, tramos: number, desvio: number, grueso: number)
		local antes = desde
		for i = 1, tramos do
			local ahora = desde:Lerp(hasta, i / tramos)
			if i < tramos then
				ahora += (marco.RightVector * (math.random() - 0.5) + marco.LookVector * (math.random() - 0.5)) * desvio
				if grueso > 0.4 and math.random() < 0.35 then
					local rama = ahora + (hasta - desde).Unit * 12 + marco.RightVector * math.random(-9, 9)
					quebrado(ahora, rama, 3, 3, grueso * 0.4)
				end
			end
			barra(antes, ahora, grueso, CENTELLA, 0.26)
			antes = ahora
		end
	end
	quebrado(suelo + arriba * 85 + marco.RightVector * math.random(-14, 14), suelo, 8, 9, 0.9)
	local punto = ancla(suelo + arriba * 3, 0.4)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness = CENTELLA, 45, 6
	luz.Parent = punto
	animar(luz, 0.35, { Brightness = 0 })
end

-- Lo que sale del suelo: cómo se nota antes, varias veces por segundo, y qué pasa al reventar.
-- Si son varios en fila, "Sale" recibe también dónde está el de al lado.
type Brote = { Avisa: (Vector3, any) -> (), Sale: (Vector3, any, Vector3?) -> () }
local BROTES: { [string]: Brote } = {
	Manos = {
		Avisa = function(lugar, d)
			polvo(sueloCerca(lugar, d.Radio * math.random() * 0.8), 3, 1.8, TIERRA)
		end,
		Sale = function(lugar, d)
			for i = 1, 7 do
				local alto = 3 + math.random() * 1.8
				local suelo = if i == 1 then lugar else sueloCerca(lugar, d.Radio * (0.35 + math.random() * 0.45))
				brota(malla(1.4, "Mano", alto), suelo, math.rad(math.random(-18, 18)), 0.55)
			end
			polvo(lugar, 16, 4, TIERRA)
			sonar("Hueso", lugar)
			sonar("Suelo", lugar)
		end,
	},
	Relampago = {
		Avisa = function(lugar, d)
			chispas(sobre(sueloCerca(lugar, d.Radio * math.random() * 0.6), 0.4), 5)
		end,
		Sale = function(lugar, d)
			relampago(lugar)
			chispas(sobre(lugar, 1), 24)
			polvo(lugar, 12, 5)
			rocas(lugar, d.Radio * 0.5, 7, 0.7, 0.9)
			sonar("Trueno", lugar)
		end,
	},
	Trazo = {
		Avisa = function(lugar, d)
			barra(sobre(lugar, 90), lugar, 0.22, d.Color, 0.2)
			chispas(sobre(lugar, 0.3), 3)
		end,
		Sale = function(lugar, d)
			barra(sobre(lugar, 90), lugar, d.Radio * 1.1, d.Color, 0.4)
			barra(sobre(lugar, 90), lugar, d.Radio * 0.5, Color3.new(1, 1, 1), 0.3)
			polvo(lugar, 14, 5)
			rocas(lugar, d.Radio * 0.6, 9, 0.8, 1)
			sonar("Descarga", lugar)
			sonar("Suelo", lugar)
		end,
	},
	Cristales = {
		Avisa = function(lugar, d)
			polvo(sueloCerca(lugar, d.Radio * math.random() * 0.5), 2, 3)
		end,
		Sale = function(lugar, d)
			local racimo = malla(1.8, "Cristales", d.Radio * (1.1 + math.random() * 0.5))
			brota(racimo, lugar, math.rad(math.random(-14, 14)), 0.95)
			polvo(lugar, 8, 5)
			sonar("Vidrio", lugar)
		end,
	},
	Brea = {
		Avisa = function(lugar, d)
			-- Se va juntando en burbujas.
			local suelo = sueloCerca(lugar, d.Radio * math.random() * 0.75)
			local gota = parte(0.75, {
				Shape = Enum.PartType.Ball,
				Size = Vector3.one * 0.6,
				Position = suelo,
				Color = BREA,
				Material = Enum.Material.CrackedLava,
			})
			animar(gota, 0.6, { Size = Vector3.one * (2 + math.random() * 1.6) })
		end,
		Sale = function(lugar, d)
			local aspecto = { TextureID = "", Color = BREA, Material = Enum.Material.CrackedLava }
			for _ = 1, 4 do
				local alto = d.Radio * (0.7 + math.random() * 0.6)
				local suelo = sueloCerca(lugar, d.Radio * math.random() * 0.5)
				brota(malla(1.2, "Cristales", alto, aspecto), suelo, math.rad(math.random(-24, 24)), 0.35)
			end
			polvo(lugar, 16, 4, BREA)
			sonar("Viscoso", lugar)
			sonar("Suelo", lugar)
		end,
	},
	Puntadas = {
		Avisa = function(lugar, d)
			local suelo = sueloCerca(lugar, d.Radio * math.random() * 0.5)
			polvo(suelo, 2, 2.5)
			chispas(sobre(suelo, 0.3), 2)
		end,
		-- Un hilo grueso que sale del suelo, da la vuelta en el aire y se vuelve a clavar.
		Sale = function(lugar, d, vecino)
			local radio = d.Radio * 0.75
			local marco = if vecino
				then Esfera.Marco(lugar, vecino - lugar) * CFrame.Angles(0, math.rad(90), 0)
				else Esfera.Marco(lugar) * CFrame.Angles(0, math.random() * 6.3, 0)
			local function punto(parte: number): Vector3
				return Vector3.new(math.cos(math.pi * parte), math.sin(math.pi * parte) * 1.2, 0) * radio
			end
			for i = 1, 9 do
				local a, b = punto((i - 1) / 9), punto(i / 9)
				local tramo = marco * CFrame.lookAt((a + b) / 2, b, Vector3.zAxis) * CFrame.Angles(0, math.rad(90), 0)
				local dentro = tramo - Esfera.Arriba(lugar) * radio * 1.4
				local hilo = parte(1.3, {
					Shape = Enum.PartType.Cylinder,
					Size = Vector3.new((b - a).Magnitude + 0.35, 0.9, 0.9),
					CFrame = dentro,
					Color = ORO,
					Material = Enum.Material.Metal,
				})
				animar(hilo, 0.12, { CFrame = tramo })
				task.delay(0.55, animar, hilo, 0.4, { CFrame = dentro })
			end
			polvo(lugar, 10, 4)
			sonar("Escudo", lugar)
			sonar("Suelo", lugar)
		end,
	},
}

function Dibujar.Brotes(d)
	local forma = BROTES[d.Que]
	for i, lugar in d.Lugares do
		task.spawn(function()
			local sale = os.clock() + d.Retraso + (i - 1) * d.Cada
			while os.clock() < sale - 0.1 do
				forma.Avisa(lugar, d)
				task.wait(0.11)
			end
			task.wait(sale - os.clock())
			forma.Sale(lugar, d, d.Lugares[i + 1] or d.Lugares[i - 1])
			Camara.Temblar(lugar, 0.9)
		end)
	end
end

-- Se queda sin aguante: por un rato no puede defenderse.
function Dibujar.Quebrado(d)
	local posicion = d.Personaje:GetPivot().Position
	Poses.Reproducir(d.Personaje, "Quebrado")
	task.delay(d.Segundos, Poses.Soltar, d.Personaje, "Quebrado")
	polvo(pies(d.Personaje), 14, 5)
	sonar("Quebrado", posicion)
	Camara.Temblar(posicion, 1)
end

function Dibujar.Beber(d)
	Poses.Reproducir(d.Personaje, "Beber")
	task.delay(0.35, sonar, "Beber", d.Personaje:GetPivot().Position)
end

-- Aprieta la piedra de un poder hasta deshacerla.
function Dibujar.Aprender(d)
	local modelo: Model = d.Personaje
	Poses.Reproducir(modelo, "Aprender")
	local piedra = modelo:FindFirstChildOfClass("Tool")
	local mango = piedra and piedra:FindFirstChild("Handle") :: BasePart?
	if not mango then
		return
	end
	local color = mango.Color
	task.wait(Ajustes.Suero.Trago)
	if mango:IsDescendantOf(modelo) then
		polvo(mango.Position, 16, 2, color)
		sonar("Ladrillo", mango.Position)
	end
end

function Dibujar.Frasco(d)
	sonar("Frasco", d.Posicion)
end

-- El poder de un jefe, hecho piedra, vuela hasta quien lo venció.
function Dibujar.Alma(d)
	local aspecto = { TextureID = "", Material = Enum.Material.Slate, Color = d.Color }
	local piedra = malla(d.Segundos + 0.5, "Roca", 1.3, aspecto)
	local luz = Instance.new("PointLight")
	luz.Color, luz.Range, luz.Brightness = d.Color:Lerp(Color3.new(1, 1, 1), 0.4), 12, 2
	luz.Parent = piedra
	polvo(d.Desde, 14, 4, d.Color)
	sonar("Paso", d.Desde)
	volar(piedra, d.Desde, function()
		return d.Objetivo:GetPivot().Position
	end, 8, d.Segundos)
	polvo(piedra.Position, 8, 1.6, d.Color)
	sonar("Ladrillo", piedra.Position)
	piedra:Destroy()
end

function Dibujar.Llegada(d)
	polvo(d.Posicion, 18, 5)
	sonar("Paso", d.Posicion)
end

-- Quien da una misión le habla a este jugador: se vuelve hacia él, dice lo suyo por partes y, si
-- le cuenta por dónde queda una tierra, la señala. Luego vuelve a mirar la fogata.
local hablando: { [Model]: number } = {}
function Dibujar.Habla(d)
	local persona: Model = d.Personaje
	local raiz = persona.PrimaryPart or persona:FindFirstChild("HumanoidRootPart") :: BasePart
	local normal: CFrame = raiz:GetAttribute("Normal") or raiz.CFrame
	raiz:SetAttribute("Normal", normal)
	local turno = (hablando[persona] or 0) + 1
	hablando[persona] = turno
	local function mirar(hacia: Vector3)
		animar(raiz, 0.35, { CFrame = Esfera.Marco(raiz.Position, hacia) })
	end
	if jugador.Character then
		mirar(jugador.Character:GetPivot().Position - raiz.Position)
	end
	for i, texto in d.Dice do
		TextChatService:DisplayBubble(persona:FindFirstChild("Head") or raiz, texto)
		if i == #d.Dice and d.Senala then
			task.wait(0.8)
			if hablando[persona] == turno then
				mirar(d.Senala - raiz.Position)
				Poses.Reproducir(persona, "Senalar")
			end
		end
		task.wait(1.2 + #texto * 0.035)
		if hablando[persona] ~= turno then
			return
		end
	end
	task.wait(3)
	if hablando[persona] == turno then
		animar(raiz, 0.6, { CFrame = normal })
	end
end

-- Plantan la bandera de un bando o llega arriba del todo.
function Dibujar.Bandera(d)
	polvo(d.Posicion, 16, 4, TIERRA)
	sonar(if d.Arriba then "Cuerno" else "Madera", d.Posicion, 2)
end

-- Un gigante tarda en llegar al suelo y se nota cuando lo hace.
function Dibujar.Derrumbado(d)
	local grande = math.clamp(talla(d.Personaje), 1, 3)
	task.wait(Cuerpo.Desplome(d.Personaje) or 0.9)
	local posicion = pies(d.Personaje)
	polvo(posicion, 34, 9 + 3 * grande)
	sonar("Suelo", posicion, grande)
	sonar("Quebrado", posicion, grande)
	Camara.Temblar(posicion, 2 + grande)
end

-- Cómo queda algo apoyado en una cara y lo que mide entonces a lo alto. Elige la que tenga más
-- abajo, pero prefiere quedar acostado que parado.
local function apoyado(giro: CFrame, medida: Vector3, arriba: Vector3): (CFrame, number)
	local mejor, alto, lado = -1, 0, arriba
	for nombre, eje in { X = giro.XVector, Y = giro.YVector, Z = giro.ZVector } do
		local parecido, mide = eje:Dot(arriba), (medida :: any)[nombre]
		if math.abs(parecido) / mide > mejor then
			mejor, alto, lado = math.abs(parecido) / mide, mide, eje * math.sign(parecido)
		end
	end
	local gira = lado:Cross(arriba)
	if gira.Magnitude > 0.001 then
		giro = CFrame.fromAxisAngle(gira.Unit, lado:Angle(arriba)) * giro
	end
	return giro, alto
end

-- Por el aire, dando tumbos con la gravedad del planeta, hasta quedarse quieto y hundirse. Su
-- pivote tiene que estar en el centro.
local function arrojar(cosa: PVInstance, medida: Vector3, velocidad: Vector3)
	local eje = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5).Unit
	local rapidez, botes = 4 + math.random() * 7, 0
	local ancho = medida.Magnitude
	while cosa.Parent and botes < 4 do
		local dt = RunService.PreRender:Wait()
		local marco = cosa:GetPivot()
		local arriba = Esfera.Arriba(marco.Position)
		velocidad -= arriba * 130 * dt
		local giro = CFrame.fromAxisAngle(eje, rapidez * dt) * marco.Rotation
		local acostado, alto = apoyado(giro, medida, arriba)
		if botes > 0 then
			giro = giro:Lerp(acostado, 1 - math.exp(-14 * dt))
		end
		local lugar = marco.Position + velocidad * dt
		local suelo = if velocidad:Dot(arriba) < 0 then Zonas.Suelo(lugar, ancho) else nil
		if suelo and (lugar - suelo):Dot(arriba) < alto / 2 then
			lugar = suelo + arriba * alto / 2
			velocidad = Esfera.Plano(velocidad, arriba) * 0.45 - arriba * velocidad:Dot(arriba) * 0.3
			rapidez *= 0.3
			botes += 1
			if botes == 1 then
				polvo(suelo, 5, 1 + ancho * 0.2)
			elseif botes == 4 then
				giro = acostado
			end
		end
		cosa:PivotTo(giro + lugar)
	end
	task.wait(1.5 + math.random())
	local marco, hondo = cosa:GetPivot(), 0
	while cosa.Parent and hondo < ancho do
		hondo += RunService.PreRender:Wait() * (2 + ancho)
		cosa:PivotTo(marco - Esfera.Arriba(marco.Position) * hondo)
	end
	cosa:Destroy()
end

-- Un árbol o un poste se vence por la base, del lado contrario al golpe.
local function derribar(copia: Model, hacia: Vector3, alto: number)
	local marco = copia:GetPivot()
	local base, arriba = marco.Position, Esfera.Arriba(marco.Position)
	local eje = arriba:Cross(hacia).Unit
	local giro, rapidez = 0, 0.5
	while copia.Parent and giro < 1.5 do
		local dt = RunService.PreRender:Wait()
		rapidez += dt * 5 * math.sin(giro + 0.25)
		giro += rapidez * dt
		copia:PivotTo(CFrame.new(base) * CFrame.fromAxisAngle(eje, giro) * marco.Rotation)
	end
	for parte = 0.3, 1, 0.35 do
		polvo(base + hacia * alto * parte, 7, 3 + alto / 10)
	end
	sonar("Suelo", base + hacia * alto * 0.6)
	Camara.Temblar(base + hacia * alto * 0.6, 0.5 + alto / 40)
	task.wait(2)
	marco = copia:GetPivot()
	local hondo = 0
	while copia.Parent and hondo < 6 do
		hondo += RunService.PreRender:Wait() * 5
		copia:PivotTo(marco - arriba * hondo)
	end
	copia:Destroy()
end

-- Lo esconde aquí hasta que el servidor lo quite. Cuando lo devuelva será este mismo, así que
-- se deja como estaba.
local function esconder(modelo: Model)
	local antes: { [BasePart]: { boolean } } = {}
	for _, parte in modelo:GetDescendants() do
		if parte:IsA("BasePart") then
			antes[parte] = { parte.CanCollide, parte.CanQuery }
			parte.LocalTransparencyModifier, parte.CanCollide, parte.CanQuery = 1, false, false
		end
	end
	modelo.AncestryChanged:Once(function()
		for parte, tenia in antes do
			parte.LocalTransparencyModifier, parte.CanCollide, parte.CanQuery = 0, tenia[1], tenia[2]
		end
	end)
end

-- Algo del mapa que se rompe. Lo que se mueve es una copia.
function Dibujar.Rotura(d)
	local modelo: Model = d.Que
	local marco, medida = modelo:GetBoundingBox()
	local base, arriba = modelo:GetPivot().Position, Esfera.Arriba(marco.Position)
	local hacia = Esfera.Plano(base - d.Desde, arriba)
	hacia = if hacia.Magnitude > 0.1 then hacia.Unit else marco.LookVector
	local copia = if d.Como == "Parte" then nil else modelo:Clone()
	esconder(modelo)
	sonar(d.Suena, base, math.clamp(medida.Y / 12, 1, 2.5))
	polvo(sobre(base, 1), 10, 2 + medida.Y / 8)
	if copia then
		for _, parte in copia:GetDescendants() do
			if parte:IsA("BasePart") then
				parte.CanCollide, parte.CanQuery = false, false
			end
		end
		copia.Parent = workspace
		Debris:AddItem(copia, 9)
		if d.Como == "Cae" then
			derribar(copia, hacia, medida.Y)
		else
			local fuerza = math.clamp(16 / medida.Magnitude, 0.55, 1.3)
			local velocidad = hacia * (24 + math.random() * 14) + arriba * (30 + math.random() * 14)
			copia.WorldPivot = marco
			arrojar(copia, medida, velocidad * fuerza)
		end
		return
	end
	local que = if d.Suena == "Vidrio" then "Cristales" else "Roca"
	local grande = math.clamp((medida.X * medida.Y * medida.Z) ^ (1 / 3) * 0.45, 0.7, 5)
	for _ = 1, 8 do
		local pedazo = malla(9, que, grande * (0.5 + math.random() * 0.9))
		local lejos = Vector3.new(math.random() - 0.5, math.random(), math.random() - 0.5)
		pedazo.CFrame = (marco - arriba * medida.Y / 2) * CFrame.new(lejos * medida)
		local lado = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 24
		local velocidad = hacia * (8 + math.random() * 22) + arriba * (12 + math.random() * 24) + lado
		task.spawn(arrojar, pedazo, pedazo.Size * 0.8, velocidad)
	end
end

-- Dónde se le pega cada roca de la coraza y lo grande que es.
local PLACAS: { { any } } = {
	{ "UpperTorso", CFrame.new(-0.3, 0.3, -0.62), 1.7 },
	{ "UpperTorso", CFrame.new(0.5, -0.25, -0.62), 1.4 },
	{ "UpperTorso", CFrame.new(0.2, 0.35, 0.66), 1.9 },
	{ "UpperTorso", CFrame.new(-0.4, -0.3, 0.6), 1.4 },
	{ "RightUpperArm", CFrame.new(0.36, 0.42, 0), 1.5 },
	{ "LeftUpperArm", CFrame.new(-0.36, 0.42, 0), 1.5 },
	{ "RightLowerArm", CFrame.new(0.3, -0.1, 0), 1.2 },
	{ "LeftLowerArm", CFrame.new(-0.3, -0.1, 0), 1.2 },
	{ "RightUpperLeg", CFrame.new(0.3, 0, -0.3), 1.2 },
	{ "LeftUpperLeg", CFrame.new(-0.3, 0, -0.3), 1.2 },
}

-- Rocas con musgo que se le pegan al cuerpo y se le caen al acabarse o cuando se la rompen.
function Dibujar.Coraza(d)
	local modelo: Model = d.Personaje
	local suelo = pies(modelo)
	rocas(suelo, 4, 8, 0.6, 0.4)
	polvo(suelo, 14, 4, TIERRA)
	sonar("Escombro", suelo)
	local placas: { BasePart } = {}
	for i, datos in PLACAS do
		local cuerpo = modelo:FindFirstChild(datos[1]) :: BasePart?
		if cuerpo then
			local musgo = { TextureID = "", Material = Enum.Material.Grass, Color = d.Color }
			local placa = malla(d.Segundos + 9, "Roca", datos[3], if i % 3 == 0 then nil else musgo)
			placa.Anchored, placa.Massless = false, true
			local union = Instance.new("Weld")
			union.Part0, union.Part1 = cuerpo, placa
			union.C0 = datos[2] * CFrame.Angles(i * 1.7, i * 2.9, i * 0.8)
			union.Parent = placa
			table.insert(placas, placa)
		end
	end
	local fin = os.clock() + d.Segundos
	task.wait(0.4) -- lo que puede tardar en llegar que está firme
	while os.clock() < fin and modelo:IsDescendantOf(workspace) and modelo:GetAttribute("Firme") do
		task.wait(0.05)
	end
	local centro = modelo:GetPivot().Position
	sonar("Quebrado", centro)
	for _, placa in placas do
		if placa.Parent then
			local lugar = placa.CFrame
			placa:ClearAllChildren()
			placa.Anchored = true
			placa.CFrame = lugar
			local afuera = (lugar.Position - centro) * 9 + Esfera.Arriba(centro) * (10 + math.random() * 10)
			task.spawn(arrojar, placa, placa.Size * 0.8, afuera)
		end
	end
end

-- Se impulsa en una pared o se cuelga de un borde.
function Dibujar.Apoyo(d)
	Poses.Reproducir(d.Personaje, d.Pose)
	polvo(d.Lugar, 6, 1.6)
	sonar("Esquive", d.Lugar)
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
	local poder = Poderes[d.Poder]
	if poder.Pose then
		Dibujar.Tecnica({
			Personaje = d.Personaje,
			Pose = poder.Pose,
			Aviso = poder.Preparacion,
			Sonido = poder.Sonido,
			Lanza = if poder.Pieza == "Lanzamiento" then poder.Que else nil,
		})
		return
	end
	Poses.Reproducir(d.Personaje, d.Poder)
	local mano = d.Personaje:FindFirstChild("RightHand") :: BasePart?
	local propiedades = EN_LA_MANO[d.Poder]
	if mano and propiedades then
		local objeto = parte(poder.Preparacion + 0.02, propiedades)
		-- Siempre apunta al frente del personaje, sin girar con la mano.
		task.spawn(function()
			while objeto.Parent and mano.Parent do
				objeto.CFrame = Esfera.Marco(mano.Position, d.Personaje:GetPivot().LookVector)
					* CFrame.Angles(0, math.rad(90), 0)
				RunService.PreRender:Wait()
			end
		end)
	end
end

function Dibujar.Rayo(d)
	if (d.Hasta - d.Desde).Magnitude < 0.1 then
		return
	end
	barra(d.Desde, d.Hasta, 0.6, d.Color, 0.28)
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
		Position = sobre(d.Centro, 5), -- arriba, para no tapar a los atrapados
		Color = Color3.new(),
	})
	animar(esfera, 0.3, { Size = Vector3.one * 5 })
	task.delay(d.Duracion, animar, esfera, 0.3, { Size = Vector3.one * 0.1 })

	local zona = parte(d.Duracion + 1, {
		Size = Vector3.new(d.Radio * 2, 1, d.Radio * 2),
		CFrame = Esfera.Marco(sobre(d.Centro, -2)),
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
	local suelo = sobre(d.Posicion, -3)
	local arriba = Esfera.Arriba(suelo)
	for i = 1, 7 do
		-- En ruedo, bajo tierra e inclinados hacia fuera.
		local dentro = Esfera.Marco(suelo)
			* CFrame.Angles(0, math.rad(360 / 7 * i), 0)
			* CFrame.new(0, -3, 2.4)
			* CFrame.Angles(0.35, 0, 0)
		local hueso = parte(0.7, {
			Size = Vector3.new(0.45, 4 + math.random() * 2, 0.45),
			CFrame = dentro,
			Color = HUESO,
		})
		animar(hueso, 0.15, { CFrame = dentro + arriba * 3.6 })
		task.delay(0.35, animar, hueso, 0.3, { CFrame = dentro })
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

-- Con un escudo se cubre de otra manera.
function Efectos.Guardia(modelo: Model, arriba: boolean)
	if arriba then
		local arma = Armas.De(modelo)
		Poses.Reproducir(modelo, if arma and arma.Aguanta then "BloqueoConEscudo" else "Bloqueo")
	else
		Poses.Soltar(modelo, "Bloqueo")
		Poses.Soltar(modelo, "BloqueoConEscudo")
	end
end

-- Quién tiene que estar a la vista para dibujar cada cosa. Pudo desaparecer mientras llegaba
-- el aviso o estar tan lejos que Roblox todavía no lo haya mandado a esta pantalla.
local NECESITA: { [string]: { string } } = {
	Bloqueado = { "Objetivo" },
	GuardiaRota = { "Objetivo" },
	Impacto = { "Objetivo", "Atacante" },
	Rotura = { "Que" },
	Alma = { "Objetivo" },
}
for _, tipo in {
	"Golpe",
	"Esquive",
	"Escape",
	"Carga",
	"Furia",
	"Tecnica",
	"Barrido",
	"Embestida",
	"Salto",
	"Haz",
	"Quebrado",
	"Beber",
	"Derrumbado",
	"Apoyo",
	"Aprender",
	"Coraza",
} do
	NECESITA[tipo] = { "Personaje" }
end

function Efectos.Dibujar(tipo: string, datos: { [string]: any })
	for _, nombre in NECESITA[tipo] or {} do
		if not datos[nombre] or not datos[nombre]:IsDescendantOf(workspace) then
			return
		end
	end
	Dibujar[tipo](datos)
end

-- Los pasos de un gigante se oyen y hacen temblar el suelo.
local function pisar(modelo: Model, zancada: number)
	local antes, andado = modelo:GetPivot().Position, 0
	while modelo:IsDescendantOf(workspace) do
		local ahora = modelo:GetPivot().Position
		andado += Esfera.Hacia(antes, ahora).Magnitude
		antes = ahora
		if andado > zancada and Estado.Vivo(modelo) then
			andado = 0
			local suelo, grande = pies(modelo), math.sqrt(talla(modelo))
			sonar("Pisada", suelo, grande)
			polvo(suelo, 4, 3 * grande)
			Camara.Temblar(suelo, 0.35 * grande)
		end
		task.wait(0.05)
	end
end

-- La guardia y la protección de recién aparecido se ven en todos los personajes. A quien se
-- aleja y vuelve ya se le estaba vigilando.
local vigilados: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local function vigilar(modelo: Instance)
	local humanoide = modelo:IsA("Model") and modelo:WaitForChild("Humanoid", 5) :: Humanoid?
	if not humanoide then
		return -- se fue antes de terminar de llegar
	end
	local zancada = modelo:GetAttribute("Zancada")
	if zancada then
		task.spawn(pisar, modelo, zancada)
	end
	if vigilados[modelo] then
		return
	end
	vigilados[modelo] = true
	if modelo:GetAttribute("Criatura") then
		-- Una criatura caída no se suelta como un muñeco: se queda tendida.
		local function tendida()
			if Estado.Activo(modelo, "DerribadoHasta") or not Estado.Vivo(modelo) then
				Poses.Reproducir(modelo, "Tumbado")
			else
				Poses.Soltar(modelo, "Tumbado")
			end
		end
		modelo:GetAttributeChangedSignal("DerribadoHasta"):Connect(tendida)
		humanoide:GetPropertyChangedSignal("Health"):Connect(function()
			if humanoide.Health <= 0 then
				tendida()
			end
		end)
		local jinete = modelo:FindFirstChild("Jinete") :: Model?
		if jinete then
			Poses.Reproducir(jinete, "Montado")
		end
	end
	local function guardia()
		if modelo ~= jugador.Character then -- la suya ya se muestra al pulsar la tecla
			Efectos.Guardia(modelo, modelo:GetAttribute("Bloqueando"))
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
	task.spawn(vigilar, modelo)
end

-- Se van bajando desde el principio, para que nada salga gris ni mudo la primera vez.
task.spawn(function()
	local cosas: { Instance } = { Mallas }
	for _, datos in SONIDOS do
		local sonido = Instance.new("Sound")
		sonido.SoundId = "rbxassetid://" .. datos.Id
		table.insert(cosas, sonido)
	end
	ContentProvider:PreloadAsync(cosas)
end)

return Efectos
