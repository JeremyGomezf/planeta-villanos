-- Las banderas de los bandos: un asta entre piedras y la tela, que sube y baja por ella.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Objetos = require(script.Parent.Objetos)

local ALTO = 24 -- studs del suelo a la punta
local GRUESO = 0.55

local Banderas = {}

-- "parte" va de 0, al pie, a 1, arriba del todo.
function Banderas.Subir(bandera: Model, parte: number)
	local tela, asta = bandera:FindFirstChild("Tela") :: BasePart, bandera.PrimaryPart :: BasePart
	local abajo, arriba = tela.Size.Y / 2 + 2, ALTO - tela.Size.Y / 2 - 0.8
	tela.CFrame = asta.CFrame
		* Objetos.PARADO:Inverse()
		* CFrame.new(0, abajo + (arriba - abajo) * parte - ALTO / 2, -(GRUESO + tela.Size.Z) / 2)
end

function Banderas.Plantar(bando: string, suelo: Vector3, hacia: Vector3?): Model
	local marco = Esfera.Marco(suelo, hacia)
	local bandera = Instance.new("Model")
	bandera.Name = "Bandera"

	local asta = Instance.new("Part")
	asta.Name = "Asta"
	asta.Shape = Enum.PartType.Cylinder
	asta.Size = Vector3.new(ALTO, GRUESO, GRUESO)
	asta.Material = Enum.Material.Wood
	asta.Color = Color3.fromRGB(92, 64, 44)
	asta.CFrame = marco * CFrame.new(0, ALTO / 2, 0) * Objetos.PARADO
	asta.CanCollide, asta.CanQuery, asta.CanTouch = false, false, false
	asta.Anchored = true
	asta.Parent = bandera
	bandera.PrimaryPart = asta

	local pie = Objetos.Suelto("Asta")
	pie.Name = "Pie"
	pie.CFrame = marco * CFrame.new(0, pie.Size.Y / 2 - 0.4, 0)
	pie.Anchored = true
	pie.Parent = bandera

	local tela = Objetos.Suelto(bando)
	tela.Name = "Tela"
	tela.Anchored = true
	tela.Parent = bandera
	Banderas.Subir(bandera, 0)
	bandera.Parent = workspace
	return bandera
end

return Banderas
