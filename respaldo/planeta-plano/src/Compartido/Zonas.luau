-- A quién alcanza un ataque según su forma. La pantalla de quien ataca la usa
-- para saber a quién le dio; el servidor, para comprobarlo con un margen.

local Estado = require(script.Parent.Estado)

local PLANO = Vector3.new(1, 0, 1)
local PECHO = Vector3.new(0, 1.5, 0)
local ALTO = 3 -- del suelo al centro de un personaje de pie
local PASO = 2 -- cada cuántos studs un avance busca el suelo
local EMPINADO = 0.64 -- una cuesta de más de 50 grados cuenta como pared

local Zonas = {}

-- A la altura del pecho, para que una lomita entre los dos no cuente.
function Zonas.HayPared(desde: Vector3, hasta: Vector3): boolean
	return workspace:Raycast(desde + PECHO, hasta - desde, Estado.SoloMapa()) ~= nil
end

-- El suelo o el agua bajo un punto, aunque el punto haya quedado algo enterrado.
function Zonas.Suelo(punto: Vector3, hasta: number, filtro: RaycastParams?): Vector3?
	local arriba = Vector3.new(0, ALTO, 0)
	local suelo = workspace:Raycast(punto + arriba, Vector3.new(0, -ALTO - hasta, 0), filtro or Estado.SoloMapa(true))
	return suelo and suelo.Position
end

function Zonas.EnElAire(posicion: Vector3): boolean
	return workspace:Raycast(posicion, Vector3.new(0, -ALTO * 1.5, 0), Estado.SoloMapa()) == nil
end

-- Una caja justo delante del atacante.
function Zonas.Caja(
	atacante: Model,
	desde: Vector3,
	direccion: Vector3,
	caja: Vector3,
	altura: number,
	margen: number
): { Model }
	local marco = CFrame.lookAlong(desde, direccion)
	local lista = {}
	for _, raiz in Estado.Enemigos(atacante) do
		local p = marco:PointToObjectSpace(raiz.Position)
		local dentro = math.abs(p.X) <= caja.X / 2 + 1 + margen
			and math.abs(p.Y - altura) <= caja.Y / 2 + 1 + margen
			and p.Z <= 1.5 + margen
			and p.Z >= -caja.Z - margen
		if dentro and not Zonas.HayPared(desde, raiz.Position) then
			table.insert(lista, raiz.Parent :: Model)
		end
	end
	return lista
end

-- El punto del tramo que queda más cerca de otro.
local function masCerca(desde: Vector3, hasta: Vector3, otro: Vector3): Vector3
	local tramo = hasta - desde
	if tramo.Magnitude < 0.01 then
		return desde
	end
	return desde + tramo.Unit * math.clamp((otro - desde):Dot(tramo.Unit), 0, tramo.Magnitude)
end

-- Un camino con grosor que pasa por varios puntos. Con uno solo es una esfera.
function Zonas.Linea(atacante: Model, puntos: { Vector3 }, radio: number, margen: number): { Model }
	local lista = {}
	for _, raiz in Estado.Enemigos(atacante) do
		for i, desde in puntos do
			local cercano = masCerca(desde, puntos[i + 1] or desde, raiz.Position)
			if (raiz.Position - cercano).Magnitude <= radio + margen and not Zonas.HayPared(cercano, raiz.Position) then
				table.insert(lista, raiz.Parent :: Model)
				break
			end
		end
	end
	return lista
end

-- Por dónde pasa un rayo: desde el pecho hasta la primera pared.
function Zonas.Rayo(desde: Vector3, objetivo: Vector3, alcance: number): (Vector3, Vector3)
	local origen = desde + Vector3.new(0, 0.5, 0)
	local separacion = objetivo - origen
	local direccion = if separacion.Magnitude > 0.1 then separacion.Unit else Vector3.zAxis
	local pared = workspace:Raycast(origen, direccion * alcance, Estado.SoloMapa())
	return origen, origen + direccion * (if pared then pared.Distance else alcance)
end

-- Los puntos por donde pasa un avance: sube y baja con el suelo y no cruza
-- paredes. Si empieza en el aire, sigue a esa altura hasta tocar una cuesta.
function Zonas.Avance(desde: Vector3, objetivo: Vector3, alcance: number): { Vector3 }
	local puntos = { desde }
	local tramo = (objetivo - desde) * PLANO
	if tramo.Magnitude < 0.1 then
		return puntos
	end
	local direccion = tramo.Unit
	local falta = math.min(tramo.Magnitude, alcance)
	local paredes, pisos = Estado.SoloMapa(), Estado.SoloMapa(true)
	local actual = desde
	local pisando = not Zonas.EnElAire(desde)
	local base = Zonas.Suelo(desde, ALTO * 2, pisos)
	local alto = if pisando and base then desde.Y - base.Y else ALTO -- cada avatar mide distinto
	while falta > 0.01 do
		local paso = math.min(PASO, falta)
		local pared = workspace:Raycast(actual, direccion * (paso + 2), paredes)
		if pared and pared.Normal.Y < EMPINADO then
			paso, falta = math.clamp(pared.Distance - 2, 0, paso), 0
		else
			falta -= paso
		end
		actual += direccion * paso
		local suelo = Zonas.Suelo(actual, ALTO * 2, pisos)
		if suelo and (pisando or suelo.Y + alto > actual.Y) then
			actual = Vector3.new(actual.X, suelo.Y + alto, actual.Z)
			pisando = true
		elseif not suelo then
			pisando = false
		end
		table.insert(puntos, actual)
	end
	return puntos
end

return Zonas
