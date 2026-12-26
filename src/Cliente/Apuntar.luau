-- Hacia dónde va cada ataque: al enemigo fijado o, si no hay, a donde apunte el
-- ratón. En celular y mando, al enemigo que esté más al frente.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Fijar = require(script.Parent:WaitForChild("Fijar"))
local Movimiento = require(script.Parent:WaitForChild("Movimiento"))

local LEJOS = 500

local Apuntar = {}

-- Hacia dónde mira la cámara, sin inclinación.
function Apuntar.Vista(): Vector3
	local camara = workspace.CurrentCamera
	return Esfera.Frente(camara.CFrame, Esfera.Arriba(camara.Focus.Position))
end

-- El enemigo más cercano que quede al frente, dentro de un ángulo en grados.
function Apuntar.Enemigo(personaje: Model, raiz: BasePart, frente: Vector3, alcance: number, angulo: number): BasePart?
	local mejor, menor = nil, alcance
	for _, enemigo in Estado.Enemigos(personaje) do
		local separacion = Esfera.Hacia(raiz.Position, enemigo.Position)
		local distancia = separacion.Magnitude
		if distancia < menor and distancia > 0.1 and separacion.Unit:Dot(frente) > math.cos(math.rad(angulo)) then
			mejor, menor = enemigo, distancia
		end
	end
	return mejor
end

-- Hacia el enemigo fijado o el que esté al frente; si no hay, hacia el frente.
function Apuntar.Hacia(personaje: Model, raiz: BasePart, frente: Vector3, alcance: number, angulo: number): Vector3
	local enemigo = Fijar.Objetivo() or Apuntar.Enemigo(personaje, raiz, frente, alcance, angulo)
	local hacia = if enemigo then Esfera.Hacia(raiz.Position, enemigo.Position) else Vector3.zero
	return if hacia.Magnitude > 0.1 then hacia.Unit else frente
end

-- El frente del personaje: hacia donde camina o, con la cámara fija, hacia donde mira.
function Apuntar.Frente(raiz: BasePart): Vector3
	local camina = Movimiento.Direccion()
	if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
		return Apuntar.Vista()
	elseif camina.Magnitude > 0.1 then
		return camina.Unit
	end
	return Esfera.Frente(raiz.CFrame, Esfera.Arriba(raiz.Position))
end

local function conRaton(personaje: Model, raiz: BasePart, alcance: number): Vector3
	local raton = UserInputService:GetMouseLocation()
	local rayo = workspace.CurrentCamera:ViewportPointToRay(raton.X, raton.Y)
	local mejor, menor = nil, 5
	for _, enemigo in Estado.Enemigos(personaje) do
		local hacia = enemigo.Position - rayo.Origin
		local avance = hacia:Dot(rayo.Direction)
		local desvio = (hacia - rayo.Direction * avance).Magnitude
		if avance > 0 and desvio < menor and (enemigo.Position - raiz.Position).Magnitude < alcance then
			mejor, menor = enemigo, desvio
		end
	end
	if mejor then
		return mejor.Position
	end
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Exclude
	filtro.FilterDescendantsInstances = { personaje }
	local choque = workspace:Raycast(rayo.Origin, rayo.Direction * LEJOS, filtro)
	return if choque then choque.Position else rayo.Origin + rayo.Direction * LEJOS
end

-- El punto al que va un poder. Al tocar su casilla en la barra se apunta solo.
function Apuntar.Punto(personaje: Model, raiz: BasePart, alcance: number, desdeCasilla: boolean): Vector3
	local fijado = Fijar.Objetivo()
	if fijado then
		return fijado.Position
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and not desdeCasilla then
		return conRaton(personaje, raiz, alcance)
	end
	local enemigo = Apuntar.Enemigo(personaje, raiz, Apuntar.Vista(), alcance, 45)
	return if enemigo then enemigo.Position else raiz.Position + Apuntar.Frente(raiz) * alcance
end

return Apuntar
