-- Las cosas que alguien lleva en la mano, armadas con piezas básicas, y los frascos de suero.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local MADERA = Color3.fromRGB(74, 48, 32)
local METAL = Color3.fromRGB(150, 146, 138)
local LATON = Color3.fromRGB(168, 134, 72)
local LADRILLO = Color3.fromRGB(142, 74, 56)
local CUERO = Color3.fromRGB(46, 30, 22)
local DE_METAL = Enum.Material.Metal

type Pieza = {
	Tamano: Vector3,
	Lugar: CFrame?, -- respecto a la primera
	Color: Color3,
	Material: Enum.Material?,
	Forma: Enum.PartType?,
	Transparencia: number?,
}

local OBJETOS: { [string]: { Pieza } } = {
	Maletin = {
		{ Tamano = Vector3.new(0.5, 1.2, 1.7), Color = MADERA },
		{ Tamano = Vector3.new(0.54, 0.08, 1.74), Lugar = CFrame.new(0, 0.15, 0), Color = CUERO },
		{ Tamano = Vector3.new(0.14, 0.14, 0.6), Lugar = CFrame.new(0, 0.72, 0), Color = CUERO },
		{ Tamano = Vector3.new(0.6, 0.18, 0.14), Lugar = CFrame.new(0, 0.2, 0.5), Color = LATON, Material = DE_METAL },
		{ Tamano = Vector3.new(0.6, 0.18, 0.14), Lugar = CFrame.new(0, 0.2, -0.5), Color = LATON, Material = DE_METAL },
	},
	Ladrillo = {
		{ Tamano = Vector3.new(0.6, 0.55, 1.2), Color = LADRILLO, Material = Enum.Material.Brick },
	},
}

-- El manojo de El Casero: un aro con cinco llaves que cuelgan en abanico.
local manojo: { Pieza } = {}
for i = 1, 12 do
	table.insert(manojo, {
		Tamano = Vector3.new(0.28, 0.28, 0.75),
		Lugar = CFrame.Angles(math.rad(30 * i), 0, 0) * CFrame.new(0, 1.25, 0),
		Color = METAL,
		Material = DE_METAL,
	})
end
for i = -2, 2 do
	local cuelga = CFrame.new(i * 0.22, 0, 0) * CFrame.Angles(math.rad(i * 24), 0, 0) * CFrame.new(0, -1.3, 0)
	local color = if i % 2 == 0 then LATON else METAL
	local function poner(tamano: Vector3, lugar: CFrame, forma: Enum.PartType?)
		table.insert(manojo, {
			Tamano = tamano,
			Lugar = cuelga * lugar,
			Color = color,
			Material = DE_METAL,
			Forma = forma,
		})
	end
	poner(Vector3.new(0.22, 1.5, 1.5), CFrame.new(0, -0.55, 0), Enum.PartType.Cylinder)
	poner(Vector3.new(0.24, 2.6, 0.34), CFrame.new(0, -2.4, 0))
	poner(Vector3.new(0.2, 0.34, 0.7), CFrame.new(0, -3.5, 0.45))
	poner(Vector3.new(0.2, 0.3, 0.5), CFrame.new(0, -2.95, 0.35))
end
OBJETOS.Manojo = manojo

local Objetos = {}

Objetos.PARADO = CFrame.Angles(0, 0, math.rad(90)) -- los cilindros de Roblox vienen acostados
Objetos.PUNTA_ABAJO = CFrame.Angles(math.rad(-43), 0, 0) -- la malla de la aguja viene inclinada

local function crear(pieza: Pieza): Part
	local parte = Instance.new("Part")
	parte.Shape = pieza.Forma or Enum.PartType.Block
	parte.Size = pieza.Tamano
	parte.Color = pieza.Color
	parte.Material = pieza.Material or Enum.Material.SmoothPlastic
	parte.Transparency = pieza.Transparencia or 0
	parte.CanCollide = false
	parte.CanQuery = false
	parte.CanTouch = false
	parte.Massless = true
	return parte
end

-- Las une a la primera, que es la que se sostiene.
local function unir(piezas: { Pieza }): Part
	local base = crear(piezas[1])
	for i, pieza in piezas do
		if i > 1 then
			local parte = crear(pieza)
			parte.CFrame = base.CFrame * (pieza.Lugar or CFrame.identity)
			parte.Parent = base
			local union = Instance.new("WeldConstraint")
			union.Part0, union.Part1 = base, parte
			union.Parent = parte
		end
	end
	return base
end

-- Se lo pone en la mano, que mira hacia abajo con el brazo suelto. Las criaturas son una
-- sola malla: su mano es un hueso. Lo que no está arriba es una malla de ServerStorage.Objetos;
-- "talla" la agranda para quien sea más grande.
function Objetos.EnLaMano(modelo: Model, nombre: string, mano: string, agarre: CFrame, talla: number?)
	local objeto = if OBJETOS[nombre] then unir(OBJETOS[nombre]) else ServerStorage.Objetos[nombre]:Clone()
	objeto.Name = nombre
	if talla then
		objeto.Size *= talla
		agarre = agarre.Rotation + agarre.Position * talla
	end
	local lugar = modelo:FindFirstChild(mano, true)
	if lugar and lugar:IsA("Bone") then
		local agarrado = Instance.new("Attachment")
		agarrado.CFrame = agarre:Inverse()
		agarrado.Parent = objeto
		local union = Instance.new("RigidConstraint")
		union.Attachment0, union.Attachment1 = lugar, agarrado
		union.Parent = objeto
	else
		local union = Instance.new("Weld")
		union.Part0, union.Part1 = lugar :: BasePart, objeto
		union.C0 = agarre
		union.Parent = objeto
	end
	objeto.Parent = modelo
end

-- Una malla de ServerStorage.Objetos para llevarla en la mano o dejarla en el suelo.
function Objetos.Suelto(nombre: string): BasePart
	local objeto = ServerStorage.Objetos[nombre]:Clone() :: BasePart
	objeto.Anchored = false
	objeto.CanCollide = false
	objeto.CanQuery = false
	objeto.CanTouch = false
	objeto.Massless = true
	return objeto
end

-- La piedra de un poder. El color se lo pone quien la use.
function Objetos.Piedra(): BasePart
	local piedra = ReplicatedStorage:WaitForChild("Mallas").Roca:Clone() :: MeshPart
	piedra.Size *= 0.9 / math.max(piedra.Size.X, piedra.Size.Y, piedra.Size.Z)
	piedra.TextureID = ""
	piedra.Material = Enum.Material.Slate
	piedra.Anchored = false
	piedra.CanCollide = false
	piedra.CanQuery = false
	piedra.CanTouch = false
	piedra.Massless = true
	return piedra
end

-- Un frasco de laboratorio con el líquido de ese color. La tapa queda hacia su +X.
function Objetos.Frasco(color: Color3, escala: number?): Part
	local piezas: { Pieza } = {
		{
			Tamano = Vector3.new(1.1, 0.6, 0.6),
			Color = Color3.fromRGB(214, 226, 226),
			Material = Enum.Material.Glass,
			Forma = Enum.PartType.Cylinder,
			Transparencia = 0.6,
		},
		{
			Tamano = Vector3.new(0.72, 0.5, 0.5),
			Lugar = CFrame.new(-0.14, 0, 0),
			Color = color,
			Forma = Enum.PartType.Cylinder,
		},
		{
			Tamano = Vector3.new(0.24, 0.42, 0.42),
			Lugar = CFrame.new(0.62, 0, 0),
			Color = METAL,
			Material = DE_METAL,
			Forma = Enum.PartType.Cylinder,
		},
	}
	for _, pieza in piezas do
		pieza.Tamano *= escala or 1
		pieza.Lugar = if pieza.Lugar then CFrame.new(pieza.Lugar.Position * (escala or 1)) else nil
	end
	return unir(piezas)
end

return Objetos
