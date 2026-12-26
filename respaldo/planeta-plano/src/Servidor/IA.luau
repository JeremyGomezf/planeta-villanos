-- Hace pelear solo a un personaje: busca al enemigo más cercano, se acerca y
-- lanza combos. La usan el rival de práctica y los aliados invocados.
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Estado = require(Compartido:WaitForChild("Estado"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Combatiente = require(script.Parent.Combatiente)
local Golpes = require(script.Parent.Golpes)

type Combatiente = Combatiente.Combatiente

export type Comportamiento = {
	Radio: number, -- hasta dónde ve enemigos
	Centro: (() -> Vector3)?, -- el lugar que cuida; al quedarse sin enemigos vuelve ahí
	Descanso: number, -- pausa después de cada combo
	Bloquea: number, -- probabilidad de bloquear durante la pausa, de 0 a 1
}

local DISTANCIA_GOLPE = 5.5
local BUSCAR_RUTA = 0.4 -- cada cuántos segundos busca cómo rodear un obstáculo
local PLANO = Vector3.new(1, 0, 1)

local IA = {}

local function masCercano(c: Combatiente, desde: Vector3, radio: number): BasePart?
	local mejor, menor = nil, radio
	for _, enemigo in Estado.Enemigos(c.Modelo) do
		local distancia = (enemigo.Position - desde).Magnitude
		if distancia < menor then
			mejor, menor = enemigo, distancia
		end
	end
	return mejor
end

-- El siguiente punto de una ruta que rodea lo que estorba.
local function rodear(desde: Vector3, destino: Vector3): Vector3
	local ruta = PathfindingService:CreatePath({ AgentRadius = 2, AgentCanJump = false })
	local ok = pcall(ruta.ComputeAsync, ruta, desde, destino)
	for _, punto in if ok then ruta:GetWaypoints() else {} do
		if ((punto.Position - desde) * PLANO).Magnitude > 3 then
			return punto.Position
		end
	end
	return destino
end

function IA.Pelear(c: Combatiente, forma: Comportamiento)
	local buscaDesde = 0
	local function ir(destino: Vector3)
		if not Zonas.HayPared(c.Raiz.Position, destino) then
			c.Humanoide:MoveTo(destino)
		elseif os.clock() >= buscaDesde then
			buscaDesde = os.clock() + BUSCAR_RUTA
			c.Humanoide:MoveTo(rodear(c.Raiz.Position, destino))
		end
	end

	task.spawn(function()
		local descansaHasta = 0
		while Combatiente.Vivo(c) do
			local centro = if forma.Centro then forma.Centro() else c.Raiz.Position
			local enemigo = masCercano(c, centro, forma.Radio)
			local ahora = Estado.Ahora()

			if ahora >= descansaHasta and c.Modelo:GetAttribute("Bloqueando") then
				Golpes.Bloquear(c, false)
			end
			if not enemigo then
				if (centro - c.Raiz.Position).Magnitude > 6 then
					ir(centro)
				end
			elseif Estado.Libre(c.Modelo) then
				local separacion = (enemigo.Position - c.Raiz.Position) * PLANO
				if separacion.Magnitude > DISTANCIA_GOLPE then
					ir(enemigo.Position)
				elseif separacion.Magnitude > 0.1 then
					local direccion = separacion.Unit
					c.Humanoide:MoveTo(c.Raiz.Position)
					c.Raiz.CFrame = CFrame.lookAlong(c.Raiz.Position, direccion)
					local golpeo = ahora >= descansaHasta
						and Golpes.Golpear(c, direccion, "Normal", ahora, c.Raiz.Position)
					if golpeo and c.Combo == 4 then
						descansaHasta = ahora + forma.Descanso
						if math.random() < forma.Bloquea then
							task.delay(0.4, Golpes.Bloquear, c, true)
						end
					end
				end
			end
			task.wait(0.08)
		end
	end)
end

return IA
