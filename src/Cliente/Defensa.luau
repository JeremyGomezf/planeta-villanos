-- Si a este jugador le dio lo que hizo un personaje del juego: la banda, un jefe, el rival de
-- práctica o el aliado de otro. Lo decide su pantalla, porque esquiva lo que ve ahí y el
-- servidor lo ve un poco tarde. Allá se comprueba (ver Servidor/Ataque).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Zonas = require(Compartido:WaitForChild("Zonas"))

local TARDE = 0.35 -- segundos que un personaje puede verse aquí por detrás del servidor

-- Cada una espera a que el ataque llegue y dice si alcanzó a "raiz".
local Alcanza: { [string]: (any, BasePart) -> boolean } = {}

function Alcanza.Golpe(d, raiz)
	task.wait(Ajustes.Golpe.Preparacion)
	return Zonas.EnCaja(Zonas.Puno(d.Personaje, d.Direccion), d.Direccion, Ajustes.Golpe.Caja, 0, 0, raiz)
end

function Alcanza.Barrido(d, raiz)
	return Zonas.Barre(Zonas.Parado(d.Personaje), d.Hacia, raiz, d.Radio, d.Angulo)
end

function Alcanza.Onda(d, raiz)
	local inicio = os.clock()
	local radio = 0
	while radio < Esfera.Hacia(d.Centro, raiz.Position).Magnitude do
		RunService.Heartbeat:Wait()
		radio = (os.clock() - inicio) * d.Velocidad
		if radio > d.Radio then
			return false
		end
	end
	return Zonas.Moja(d.Centro, raiz, d.Radio)
end

-- Pega mientras se le vea correr: si se estrella o ya se detuvo, no.
function Alcanza.Embestida(d, raiz)
	local suya = d.Personaje:FindFirstChild("HumanoidRootPart") :: BasePart
	local fin = os.clock() + d.Segundos + TARDE
	while os.clock() < fin and suya.Parent and not Estado.Activo(d.Personaje, "AturdidoHasta") do
		local corre = suya.AssemblyLinearVelocity.Magnitude > d.Velocidad / 2
		if corre and Zonas.Barre(Zonas.Parado(d.Personaje), suya.CFrame.LookVector, raiz, d.Radio, d.Angulo) then
			return true
		end
		RunService.Heartbeat:Wait()
	end
	return false
end

function Alcanza.Proyectil(d, raiz)
	task.wait(d.Segundos)
	return Zonas.Estalla(d.Hasta, raiz, d.Radio)
end

function Alcanza.Estallido(d, raiz)
	return Zonas.Estalla(d.Posicion, raiz, d.Radio)
end

-- Salen uno detrás de otro.
function Alcanza.Brotes(d, raiz)
	local inicio = os.clock()
	for i, lugar in d.Lugares do
		task.wait(d.Retraso + (i - 1) * d.Cada - (os.clock() - inicio))
		if Zonas.Estalla(lugar, raiz, d.Radio) then
			return true
		end
	end
	return false
end

function Alcanza.Haz(d, raiz)
	return Zonas.Cruza(d.Desde, d.Hasta, raiz, d.Radio)
end

local Defensa = {}

function Defensa.LeDio(tipo: string, datos: any, personaje: Model): boolean
	local de = datos.Personaje
	if not de or not de:IsDescendantOf(workspace) or not Estado.SonEnemigos(de, personaje) then
		return false
	end
	local _, raiz = Estado.Vivo(personaje)
	return raiz ~= nil and Alcanza[tipo](datos, raiz) and Estado.Vivo(personaje) ~= nil
end

return Defensa
