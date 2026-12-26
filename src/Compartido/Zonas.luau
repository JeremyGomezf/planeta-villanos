-- A quién alcanza un ataque según su forma. La pantalla de quien ataca la usa
-- para saber a quién le dio; el servidor, para comprobarlo con un margen.

local Esfera = require(script.Parent.Esfera)
local Estado = require(script.Parent.Estado)

local PECHO = 1.5
local ALTO = 3 -- del suelo al centro de un personaje de pie
local PASO = 2 -- cada cuántos studs un avance busca el suelo
local EMPINADO = 0.64 -- una cuesta de más de 50 grados cuenta como pared
local DESNIVEL = 8 -- lo más arriba o abajo que alcanza un barrido
local BARRANCO = 14 -- una caída de más studs que esto

local Zonas = {}

-- A la altura del pecho, para que una lomita entre los dos no cuente.
function Zonas.HayPared(desde: Vector3, hasta: Vector3): boolean
	return workspace:Raycast(desde + Esfera.Arriba(desde) * PECHO, hasta - desde, Estado.SoloMapa()) ~= nil
end

-- El suelo o el agua bajo un punto, aunque el punto haya quedado algo enterrado.
function Zonas.Suelo(punto: Vector3, hasta: number, filtro: RaycastParams?): Vector3?
	local arriba = Esfera.Arriba(punto)
	local suelo = workspace:Raycast(punto + arriba * ALTO, arriba * (-ALTO - hasta), filtro or Estado.SoloMapa(true))
	return suelo and suelo.Position
end

-- Si por ahí se cae uno. Se mira desde más arriba por si el camino va subiendo.
function Zonas.HayBarranco(punto: Vector3): boolean
	return Zonas.Suelo(punto + Esfera.Arriba(punto) * 6, 6 + BARRANCO) == nil
end

function Zonas.EnElAire(posicion: Vector3): boolean
	return workspace:Raycast(posicion, Esfera.Arriba(posicion) * -ALTO * 1.5, Estado.SoloMapa()) == nil
end

-- Donde está parado alguien, a la altura del centro de un jugador aunque sea un gigante.
function Zonas.Parado(modelo: Model): Vector3
	local humanoide = modelo:FindFirstChildOfClass("Humanoid")
	local raiz = humanoide and humanoide.RootPart
	local centro = modelo:GetPivot().Position
	local alto = if humanoide and raiz then humanoide.HipHeight + raiz.Size.Y / 2 else ALTO
	return centro - Esfera.Arriba(centro) * (alto - ALTO)
end

-- Desde dónde pega con el cuerpo un personaje del juego: los grandes, desde su borde.
function Zonas.Puno(modelo: Model, direccion: Vector3): Vector3
	local raiz = modelo:FindFirstChild("HumanoidRootPart") :: BasePart?
	return Zonas.Parado(modelo) + direccion * (if raiz then math.max(raiz.Size.X / 2 - 1, 0) else 0)
end

-- Lo que le miden las piernas a uno grande, o lo que lo separa del suelo a uno que flota: también
-- ahí se le puede pegar.
local function piernas(raiz: BasePart): number
	local humanoide = (raiz.Parent :: Instance):FindFirstChildOfClass("Humanoid")
	return if humanoide then math.max(humanoide.HipHeight - 2, 0) else 0
end

-- Una caja justo delante del atacante. Al centro del rival se le suma su grosor, para que
-- a uno grande se le pueda pegar en el borde.
function Zonas.EnCaja(
	desde: Vector3,
	direccion: Vector3,
	caja: Vector3,
	altura: number,
	margen: number,
	raiz: BasePart
): boolean
	local p = Esfera.Marco(desde, direccion):PointToObjectSpace(raiz.Position)
	local grueso, extra = raiz.Size.X / 2, math.max(raiz.Size.X / 2 - 1, 0)
	local sube, medio, alto = p.Y - altura, raiz.Size.Y / 2, caja.Y / 2 + margen
	return math.abs(p.X) <= caja.X / 2 + grueso + margen
		and sube - medio - piernas(raiz) <= alto
		and sube + medio >= -alto
		and p.Z <= 1.5 + extra + margen
		and p.Z >= -caja.Z - extra - margen
		and not Zonas.HayPared(desde, raiz.Position)
end

function Zonas.Caja(
	atacante: Model,
	desde: Vector3,
	direccion: Vector3,
	caja: Vector3,
	altura: number,
	margen: number
): { Model }
	local lista = {}
	for _, raiz in Estado.Enemigos(atacante) do
		if Zonas.EnCaja(desde, direccion, caja, altura, margen, raiz) then
			table.insert(lista, raiz.Parent :: Model)
		end
	end
	return lista
end

-- "alza" es cuánto más arriba empieza: por encima de lo que no llegue ahí, pasa.
local function abanico(
	desde: Vector3,
	frente: Vector3,
	raiz: BasePart,
	radio: number,
	angulo: number,
	alza: number
): boolean
	local arriba = Esfera.Arriba(desde)
	local hacia = raiz.Position - desde
	local plano = Esfera.Plano(hacia, arriba)
	if plano.Magnitude > radio + raiz.Size.X / 2 - 1 or math.abs(hacia:Dot(arriba)) > DESNIVEL + alza then
		return false
	end
	-- A quien tiene pegado le da siempre.
	return (plano.Magnitude < 2 or math.deg(plano:Angle(frente)) <= angulo / 2)
		and not Zonas.HayPared(desde + arriba * alza, raiz.Position)
end

-- Si un barrido alcanza a alguien: hasta cierto radio y dentro de un ángulo, en grados. Los muy
-- amplios son de gigantes, que pegan por encima de una loma o de un muro bajo.
function Zonas.Barre(desde: Vector3, frente: Vector3, raiz: BasePart, radio: number, angulo: number): boolean
	return abanico(desde, frente, raiz, radio, angulo, math.max(radio - 15, 0) * 0.35)
end

-- Algo que cae en un punto del suelo y alcanza a los de alrededor.
function Zonas.Estalla(suelo: Vector3, raiz: BasePart, radio: number): boolean
	local arriba = Esfera.Arriba(suelo)
	return abanico(suelo + arriba * ALTO, arriba, raiz, radio, 360, 0)
end

-- Lo mismo con una onda que va por el suelo: a quien esté en el aire le pasa por debajo.
function Zonas.Moja(suelo: Vector3, raiz: BasePart, radio: number): boolean
	return not Zonas.EnElAire(raiz.Position) and Zonas.Estalla(suelo, raiz, radio)
end

-- El punto del tramo que queda más cerca de otro.
local function masCerca(desde: Vector3, hasta: Vector3, otro: Vector3): Vector3
	local tramo = hasta - desde
	if tramo.Magnitude < 0.01 then
		return desde
	end
	return desde + tramo.Unit * math.clamp((otro - desde):Dot(tramo.Unit), 0, tramo.Magnitude)
end

-- Lo que hay de un punto a un cuerpo. A uno grande se le toca desde los pies hasta los hombros,
-- no solo en el centro.
local function hastaElCuerpo(punto: Vector3, raiz: BasePart): Vector3
	local arriba = Esfera.Arriba(raiz.Position)
	local hacia = raiz.Position - punto
	local sube = hacia:Dot(arriba)
	local pecho = math.max(raiz.Size.Y / 2 - 1, 0)
	sube = if sube > 0 then math.max(sube - pecho - piernas(raiz), 0) else math.min(sube + pecho, 0)
	return Esfera.Plano(hacia, arriba) + arriba * sube
end

-- Un rayo recto con grosor.
function Zonas.Cruza(desde: Vector3, hasta: Vector3, raiz: BasePart, radio: number): boolean
	local cercano = masCerca(desde, hasta, raiz.Position)
	return hastaElCuerpo(cercano, raiz).Magnitude <= radio + math.max(raiz.Size.X / 2 - 1, 0)
end

-- Un camino con grosor que pasa por varios puntos. Con uno solo es una esfera.
function Zonas.Linea(atacante: Model, puntos: { Vector3 }, radio: number, margen: number): { Model }
	local lista = {}
	for _, raiz in Estado.Enemigos(atacante) do
		for i, desde in puntos do
			local cercano = masCerca(desde, puntos[i + 1] or desde, raiz.Position)
			local alcance = radio + math.max(raiz.Size.X / 2 - 1, 0) + margen
			if hastaElCuerpo(cercano, raiz).Magnitude <= alcance and not Zonas.HayPared(cercano, raiz.Position) then
				table.insert(lista, raiz.Parent :: Model)
				break
			end
		end
	end
	return lista
end

-- Por dónde pasa un rayo: desde el pecho hasta la primera pared.
function Zonas.Rayo(desde: Vector3, objetivo: Vector3, alcance: number): (Vector3, Vector3)
	local marco = Esfera.Marco(desde)
	local origen = desde + marco.UpVector * 0.5
	local separacion = objetivo - origen
	local direccion = if separacion.Magnitude > 0.1 then separacion.Unit else marco.LookVector
	local pared = workspace:Raycast(origen, direccion * alcance, Estado.SoloMapa())
	return origen, origen + direccion * (if pared then pared.Distance else alcance)
end

-- Los puntos por donde pasa un avance: sube y baja con el suelo y no cruza
-- paredes. Si empieza en el aire, sigue a esa altura hasta tocar una cuesta.
function Zonas.Avance(desde: Vector3, objetivo: Vector3, alcance: number): { Vector3 }
	local puntos = { desde }
	local tramo = Esfera.Hacia(desde, objetivo)
	if tramo.Magnitude < 0.1 then
		return puntos
	end
	local direccion = tramo.Unit
	local falta = math.min(tramo.Magnitude, alcance)
	local paredes, pisos = Estado.SoloMapa(), Estado.SoloMapa(true)
	local actual = desde
	local arriba = Esfera.Arriba(desde)
	local altura = Esfera.Altura(desde)
	local pisando = not Zonas.EnElAire(desde)
	local base = Zonas.Suelo(desde, ALTO * 2, pisos)
	local alto = if pisando and base then altura - Esfera.Altura(base) else ALTO -- cada avatar mide distinto
	while falta > 0.01 do
		local paso = math.min(PASO, falta)
		local pared = workspace:Raycast(actual, direccion * (paso + 2), paredes)
		if pared and pared.Normal:Dot(arriba) < EMPINADO then
			paso, falta = math.clamp(pared.Distance - 2, 0, paso), 0
		else
			falta -= paso
		end
		actual += direccion * paso
		local suelo = Zonas.Suelo(actual, ALTO * 2, pisos)
		local piso = if suelo then Esfera.Altura(suelo) + alto else nil
		if piso and (pisando or piso > altura) then
			altura = piso
			pisando = true
		elseif not piso then
			pisando = false
		end
		-- El camino se curva con el planeta.
		arriba = Esfera.Arriba(actual)
		direccion = Esfera.Plano(direccion, arriba).Unit
		actual = Esfera.CENTRO + arriba * (Esfera.RADIO + altura)
		table.insert(puntos, actual)
	end
	return puntos
end

return Zonas
