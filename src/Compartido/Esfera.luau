-- La forma del planeta: una esfera. "Arriba" es alejarse del centro, así que cambia
-- según dónde estés. Todo lo que en un mapa plano usaría el eje Y pasa por aquí.
local Esfera = {}

Esfera.CENTRO = Vector3.zero
Esfera.RADIO = 1561 -- del centro al nivel del mar
Esfera.GRAVEDAD = 196.2 -- la de siempre en Roblox

function Esfera.Arriba(punto: Vector3): Vector3
	local fuera = punto - Esfera.CENTRO
	return if fuera.Magnitude > 0.01 then fuera.Unit else Vector3.yAxis
end

-- Altura sobre el mar.
function Esfera.Altura(punto: Vector3): number
	return (punto - Esfera.CENTRO).Magnitude - Esfera.RADIO
end

-- Si a esa altura del mundo hay mar. Junto a la superficie se mira más abajo: según el
-- lado del planeta, los últimos cuadros casi no tienen agua.
function Esfera.HayMar(punto: Vector3): boolean
	punto -= Esfera.Arriba(punto) * math.max(Esfera.Altura(punto) + 6, 0)
	local terreno = workspace.Terrain
	local esquina = terreno:WorldToCell(punto) * 4
	local canales = terreno:ReadVoxelChannels(Region3.new(esquina, esquina + Vector3.one * 4), 4, { "LiquidOccupancy" })
	return canales.LiquidOccupancy[1][1][1] > 0.1
end

-- Quita lo que un vector tiene de subida o bajada.
function Esfera.Plano(v: Vector3, arriba: Vector3): Vector3
	return v - arriba * v:Dot(arriba)
end

-- Hacia dónde queda un punto visto desde otro, al ras del suelo.
function Esfera.Hacia(desde: Vector3, hasta: Vector3): Vector3
	return Esfera.Plano(hasta - desde, Esfera.Arriba(desde))
end

-- Un marco parado en un punto: su Y es "arriba" y mira hacia "frente", si se le da.
function Esfera.Marco(punto: Vector3, frente: Vector3?): CFrame
	local arriba = Esfera.Arriba(punto)
	local plano = if frente then Esfera.Plano(frente, arriba) else Vector3.zero
	if plano.Magnitude < 0.01 then
		plano = arriba:Cross(if math.abs(arriba.X) < 0.9 then Vector3.xAxis else Vector3.zAxis)
	end
	return CFrame.lookAlong(punto, plano, arriba)
end

-- Hacia dónde mira algo, sin contar si mira más arriba o más abajo.
function Esfera.Frente(cf: CFrame, arriba: Vector3): Vector3
	local frente = Esfera.Plano(cf.LookVector, arriba)
	if frente.Magnitude < 0.05 then
		frente = Esfera.Plano(-cf.UpVector * math.sign(cf.LookVector:Dot(arriba)), arriba)
	end
	return frente.Unit
end

-- El mismo giro, enderezado hacia otro "arriba" por el camino más corto.
function Esfera.Enderezar(giro: CFrame, arriba: Vector3): CFrame
	local antes = giro.UpVector
	local eje = antes:Cross(arriba)
	if eje.Magnitude > 1e-6 then
		giro = CFrame.fromAxisAngle(eje.Unit, math.atan2(eje.Magnitude, antes:Dot(arriba))) * giro
	elseif antes:Dot(arriba) < 0 then
		giro = CFrame.fromAxisAngle(giro.RightVector, math.pi) * giro
	end
	return CFrame.lookAlong(Vector3.zero, giro.LookVector, arriba)
end

return Esfera
