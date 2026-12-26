-- La cámara de la pelea: tiembla con los golpes y sigue al enemigo fijado. Solo
-- decide hacia dónde mira; el zoom y las paredes los resuelve la de Roblox.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local CamaraEsfera = require(script.Parent:WaitForChild("CamaraEsfera"))

local jugador = Players.LocalPlayer

local temblor = 0
local lado = 0
local seguido: BasePart? = nil

local Camara = {}

-- Más suave cuanto más lejos.
function Camara.Temblar(posicion: Vector3, fuerza: number)
	local distancia = (workspace.CurrentCamera.Focus.Position - posicion).Magnitude
	temblor = math.max(temblor, fuerza * math.clamp(1.2 - distancia / 60, 0, 1))
end

function Camara.Seguir(parte: BasePart?)
	seguido = parte
	CamaraEsfera.Guiada = parte ~= nil
end

-- El giro y la inclinación van por separado: así da la vuelta por un lado y no por el suelo.
-- Se calcula como si el suelo fuera plano y luego se inclina con el planeta.
local function girar(camara: Camera, objetivo: Vector3, avance: number)
	local suelo = Esfera.Enderezar(CFrame.identity, CamaraEsfera.Arriba)
	local hacia = suelo:VectorToObjectSpace(objetivo)
	local lejos = Vector2.new(hacia.X, hacia.Z).Magnitude
	if lejos < 2 then
		return -- lo tiene encima o debajo: girar marearía
	end
	local inclinacion, giro = suelo:ToObjectSpace(camara.CFrame.Rotation):ToOrientation()
	local meta = math.atan2(hacia.Y, lejos) * 0.5 - math.rad(Ajustes.Fijar.Inclinacion)
	local falta = (math.atan2(-hacia.X, -hacia.Z) - giro + math.pi) % (2 * math.pi) - math.pi
	camara.CFrame = suelo
			* CFrame.fromOrientation(inclinacion + (meta - inclinacion) * avance, giro + falta * avance, 0)
		+ camara.CFrame.Position
end

-- Justo antes de que la cámara de Roblox se acomode: ella parte de esta dirección.
RunService:BindToRenderStep("CamaraDePelea", Enum.RenderPriority.Camera.Value - 1, function(paso)
	local personaje = jugador.Character
	local humanoide = personaje and personaje:FindFirstChildOfClass("Humanoid")
	local raiz = humanoide and humanoide.RootPart
	if not humanoide or not raiz then
		return
	end
	CamaraEsfera.Volver()
	local camara = workspace.CurrentCamera
	local avance = 1 - math.exp(-paso * Ajustes.Fijar.Rapidez)
	if seguido then
		girar(camara, seguido.Position - camara.Focus.Position, avance)
	end

	-- Con alguien fijado se corre a un lado, para que tu cuerpo no lo tape. Con
	-- Mayús o en primera persona no hace falta.
	local fija = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
	lado += ((if seguido and not fija then Ajustes.Fijar.Lado else 0) - lado) * avance
	temblor = if temblor > 0.02 then temblor * math.exp(-paso * 11) else 0
	local r = Random.new()
	local sacudida = Vector3.new(r:NextNumber(-1, 1), r:NextNumber(-1, 1), r:NextNumber(-1, 1)) * temblor
	humanoide.CameraOffset = raiz.CFrame:VectorToObjectSpace(camara.CFrame.RightVector * lado) + sacudida
end)

CamaraEsfera.Empezar()

return Camara
