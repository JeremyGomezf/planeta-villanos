-- Inclina la cámara de Roblox con el planeta. Es la misma cámara (acercar, girar,
-- bloqueo con Mayús, dedos, mando, paredes): solo cambia cuál es su "arriba".
local RunService = game:GetService("RunService")

local Esfera = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartido"):WaitForChild("Esfera"))
local Clasica = require(script.Parent:WaitForChild("Controles")).CamaraClasica :: any

local SUAVE = 1.5 -- studs en los que la cámara empieza a apartarse del mar
local opciones = UserSettings():GetService("UserGameSettings")

local CamaraEsfera = {
	Arriba = Vector3.yAxis,
	Guiada = false, -- si alguien más decide hacia dónde mira (al fijar a un enemigo)
	DeFrente = false, -- si el cuerpo mira hacia donde mira ella: Mayús, primera persona o fijar
}

local ultima: CFrame? = nil -- dónde quedó la cámara, sin contar paredes ni mar
local puesta: CFrame? = nil -- y como se vio al final
local antes: Vector3? = nil
local mar = 0 -- de 0 a 1: si debajo hay mar

-- Le quita a la cámara lo que se le sumó al final. Si alguien la movió desde entonces, se
-- queda como está.
function CamaraEsfera.Volver()
	local camara = workspace.CurrentCamera
	if ultima and camara.CFrame == puesta then
		camara.CFrame = ultima
	end
end

-- Roblox da por sumergida a la cámara desde unos studs por encima del mar, porque sus
-- cuadros de agua no siguen la curva del planeta. Si pasa tan bajo, se la levanta un poco.
local function sobreElMar(camara: Camera, dt: number)
	local punto = camara.CFrame.Position
	local arriba = Esfera.Arriba(punto)
	local alto = Esfera.Altura(punto)
	local roce = 5.5 - 4 * math.max(arriba.Y, 0) ^ 2 -- en el norte lo dibuja mejor
	local falta = roce + SUAVE - alto
	local cerca = falta > 0 and alto > -SUAVE and Esfera.HayMar(punto)
	mar += ((if cerca then 1 else 0) - mar) * (1 - math.exp(-dt * 10))
	if alto <= 0 or falta <= 0 or mar < 0.01 then
		return
	end
	local sube = if falta < 2 * SUAVE then falta * falta / (4 * SUAVE) else roce - alto
	punto += arriba * sube * mar
	local foco = camara.Focus.Position - punto
	camara.CFrame = CFrame.lookAlong(punto, if foco.Magnitude > 6 then foco else camara.CFrame.LookVector, arriba)
end

function CamaraEsfera.Empezar()
	local propia = Clasica.Update
	Clasica.Update = function(self: any, dt: number): (CFrame, CFrame)
		local camara = workspace.CurrentCamera
		local centro = self:GetSubjectPosition()
		if not centro then
			return propia(self, dt)
		end
		local arriba = Esfera.Arriba(centro)
		-- La vista acompaña al suelo: gira lo mismo que giró el "arriba".
		CamaraEsfera.Volver()
		local vista = camara.CFrame
		if antes then
			local eje = antes:Cross(arriba)
			if eje.Magnitude > 1e-7 then
				local vuelta = CFrame.fromAxisAngle(eje.Unit, math.atan2(eje.Magnitude, antes:Dot(arriba)))
				vista = vuelta * vista.Rotation + vista.Position
			end
		end
		antes = arriba
		CamaraEsfera.Arriba = arriba

		-- Se le da a Roblox una escena derecha, girada alrededor del personaje...
		local giro = Esfera.Enderezar(CFrame.identity, arriba)
		local function derecha(cf: CFrame): CFrame
			return giro:Inverse() * (cf - centro) + centro
		end
		if self.resetCameraAngle then
			self.resetCameraAngle = false
			local humanoide = self:GetHumanoid()
			local raiz = humanoide and humanoide.RootPart
			if raiz then
				local frente = Esfera.Plano(raiz.CFrame.LookVector, arriba)
				vista = CFrame.lookAlong(vista.Position, frente.Unit - arriba * 0.27, arriba)
			end
		end
		camara.CFrame = derecha(vista)
		if self.lastCameraTransform then
			-- La del celular gira sola detrás del personaje según dónde estaba: guiada, no debe.
			self.lastCameraTransform = if CamaraEsfera.Guiada then nil else derecha(vista)
		end
		local nueva, foco = propia(self, dt)
		-- ...y lo que contesta se devuelve inclinado.
		nueva = giro * (nueva - centro) + centro
		foco = giro * (foco - centro) + centro
		ultima = nueva
		return nueva, CFrame.new(foco.Position)
	end
	-- Al esquivar paredes pierde la inclinación: se la devolvemos.
	RunService:BindToRenderStep("CamaraEsfera", Enum.RenderPriority.Camera.Value + 1, function(dt)
		local camara = workspace.CurrentCamera
		if camara.CameraType == Enum.CameraType.Custom then
			camara.CFrame = CFrame.lookAlong(camara.CFrame.Position, camara.CFrame.LookVector, CamaraEsfera.Arriba)
			sobreElMar(camara, dt)
		end
		puesta = camara.CFrame
		-- Roblox giraría él mismo el cuerpo, pero con el "arriba" del mundo: se anota y se le quita.
		CamaraEsfera.DeFrente = CamaraEsfera.Guiada or opciones.RotationType == Enum.RotationType.CameraRelative
		opciones.RotationType = Enum.RotationType.MovementRelative
	end)
end

return CamaraEsfera
