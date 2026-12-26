-- Los controles y la cámara que trae Roblox: teclado, mando o dedo. Según el lugar los guarda
-- en StarterPlayer (los nuevos) o con el jugador (los de antes), y aquí sirven los dos.
local Players = game:GetService("Players")
local StarterPlayer = game:GetService("StarterPlayer")

local delJugador = Players.LocalPlayer:WaitForChild("PlayerScripts")
local modulo: any = nil
while true do
	modulo = StarterPlayer:FindFirstChild("PlayerModule") or delJugador:FindFirstChild("PlayerModule")
	if modulo then
		break
	end
	task.wait()
end

local nuevos = modulo.Parent == StarterPlayer
local deCaminar = modulo:WaitForChild("ControlModule")
local mando = require(deCaminar)
local Teclado = require(deCaminar:WaitForChild(if nuevos then "ActionController" else "Keyboard"))
local ClicParaMoverse = require(deCaminar:WaitForChild("ClickToMoveController"))

-- «Clic para moverse» busca el camino como si el suelo fuera plano: quien lo tenga elegido
-- camina aquí con el teclado.
local elegir = mando.SelectComputerMovementModule
function mando:SelectComputerMovementModule(): (any, boolean)
	local elegido, sirve = elegir(self)
	return if elegido == ClicParaMoverse then Teclado else elegido, sirve
end
if not nuevos or mando.data then -- los nuevos, si aún no empiezan, eligen al empezar
	mando:UpdateMovementMode()
end

local Controles = {
	CamaraClasica = require(modulo:WaitForChild("CameraModule"):WaitForChild("ClassicCamera")),
}

-- Lo que se está pulsando: X a la derecha y Z hacia atrás, vista desde la cámara.
function Controles.Mando(): Vector3
	if not nuevos then
		return mando:GetMoveVector()
	end
	local ejes = if mando.data then mando.data.controlModule.moveVector else Vector2.zero
	return Vector3.new(ejes.X, 0, -ejes.Y)
end

return Controles
