-- Las criaturas que no caminan como una persona. Se elige dónde pisa cada pata y se doblan
-- sus huesos para que llegue ahí: así no patinan aunque cambien de velocidad. Aquí se mueven
-- también las colas, las alas y los látigos de todas.
--
-- En reposo los huesos no tienen giro: +X lleva hacia delante lo que cuelga y levanta lo que
-- sale al frente, +Y gira hacia la izquierda y +Z levanta lo que sale a la derecha.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))

type Andar = {
	Vueltas: number, -- lo más que repite el paso en un segundo; más rápido, da zancadas más largas
	Apoyo: number, -- qué parte del paso tiene cada pata en el suelo
	Orden: { number }, -- cuándo pisa cada una: las dos de atrás y las dos de delante, derecha e izquierda
	Echado: number?, -- cuánto se inclina al correr, en grados
}
local ANDARES: { [string]: Andar } = {
	Raptor = { Vueltas = 3.4, Apoyo = 0.5, Orden = { 0, 0.5 }, Echado = 12 },
	Montura = { Vueltas = 1.8, Apoyo = 0.6, Orden = { 0, 0.5 }, Echado = 8 },
	Triceratops = { Vueltas = 2.6, Apoyo = 0.6, Orden = { 0, 0.5, 0.25, 0.75 } },
	Charco = { Vueltas = 3.2, Apoyo = 0.5, Orden = { 0, 0.5, 0.5, 0 } },
	Cuarzo = { Vueltas = 1.3, Apoyo = 0.65, Orden = { 0, 0.5, 0.25, 0.75 } },
	Escarabajo = { Vueltas = 4.5, Apoyo = 0.5, Orden = { 0, 0.5, 0.5, 0 } },
}

local LEJOS = 260 -- a los que estén más lejos de la cámara no se les mueve
local BAJA = 0.07 -- cuánto se agacha al andar, en partes de lo que mide la pata
local LEVANTA = 0.26 -- cuánto levanta el pie
local SALTO = 12 -- si se mueve más que esto en un cuadro, es que lo pusieron en otro sitio

type Pata = {
	Muslo: Bone,
	Pierna: Bone,
	Pie: Bone?,
	Cadera: Vector3, -- dónde empieza y dónde pisa en reposo, desde el centro de la malla
	Pisa: Vector3,
	Meta: Vector3, -- dónde pisa ahora
	Punta: number, -- cuánto baja la punta del pie al levantarlo
	Orden: number,
	DeLado: boolean, -- como las de los insectos
	-- Vista de perfil: lo que miden las dos mitades, su giro en reposo y hacia dónde dobla.
	Largo: { number },
	Reposo: { number },
	Dobla: number,
}

type Criatura = {
	Modelo: Model,
	Raiz: BasePart,
	Huesos: { [string]: Bone },
	Andar: Andar?,
	Patas: { Pata },
	Alcance: number, -- lo más que un pie se adelanta o se atrasa
	Alta: number, -- lo que miden las patas
	Escala: number,
	Desfase: number, -- para que no vayan todas a la vez
	Antes: CFrame,
	Fase: number,
	Rapidez: number,
	Mueve: number, -- de 0, quieta, a 1, andando
}

local criaturas: { [Model]: Criatura } = {}

local Criaturas = {}

-- De perfil: hacia dónde apunta algo, contado desde abajo y hacia delante.
local function perfil(v: Vector3): number
	return math.atan2(-v.Z, -v.Y)
end

local function pata(huesos: { [string]: Bone }, lugares: { [string]: Vector3 }, suelo: number, i: number): Pata?
	local lado = if i % 2 == 1 then "R" else "L"
	local delante = i > 2
	local muslo = huesos[(if delante then "Brazo" else "Muslo") .. lado]
	local pierna = huesos[(if delante then "Mano" else "Pierna") .. lado]
	if not muslo or not pierna then
		return nil
	end
	local pie = if delante then nil else huesos["Pie" .. lado]
	local cadera, rodilla = lugares[muslo.Name], lugares[pierna.Name]
	local pisa = if pie then lugares[pie.Name] else Vector3.new(rodilla.X, suelo, rodilla.Z)
	local deLado = math.abs(rodilla.X - cadera.X) > (cadera.Y - rodilla.Y)
	if deLado then
		pisa += (rodilla - cadera) * Vector3.new(0.9, 0, 1.2)
	end
	local arriba, abajo = rodilla - cadera, pisa - rodilla
	arriba, abajo = Vector3.new(0, arriba.Y, arriba.Z), Vector3.new(0, abajo.Y, abajo.Z)
	return {
		Muslo = muslo,
		Pierna = pierna,
		Pie = pie,
		Cadera = cadera,
		Pisa = pisa,
		Meta = pisa,
		Punta = 0,
		Orden = 0,
		DeLado = deLado,
		Largo = { arriba.Magnitude, abajo.Magnitude },
		Reposo = { perfil(arriba), perfil(abajo) },
		-- Las de delante doblan como una rodilla; las de atrás, como ya vengan dobladas.
		Dobla = if delante or perfil(arriba) > perfil(abajo) then 1 else -1,
	}
end

local function preparar(modelo: Model): Criatura?
	local malla = modelo:FindFirstChild("Cuerpo") :: MeshPart?
	local raiz = modelo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not malla or not raiz then
		return nil
	end
	local huesos: { [string]: Bone }, lugares: { [string]: Vector3 } = {}, {}
	for _, hueso in malla:GetDescendants() do
		if hueso:IsA("Bone") then
			huesos[hueso.Name] = hueso
			lugares[hueso.Name] = hueso.Position + (lugares[(hueso.Parent :: Instance).Name] or Vector3.zero)
		end
	end
	local andar = ANDARES[modelo:GetAttribute("Criatura")]
	local patas: { Pata } = {}
	local alcance, alta = math.huge, 0
	for i, orden in if andar then andar.Orden else {} do
		local p = pata(huesos, lugares, -malla.Size.Y / 2, i)
		if p then
			p.Orden = orden
			table.insert(patas, p)
			local baja = p.Cadera.Y - p.Pisa.Y
			alta = math.max(alta, baja)
			local estira = ((p.Largo[1] + p.Largo[2]) * 0.985) ^ 2 - (baja * (1 - BAJA)) ^ 2
			local llega = math.sqrt(math.max(estira, 0)) - math.abs(p.Pisa.Z - p.Cadera.Z)
			alcance = math.min(alcance, if p.DeLado then baja * 0.35 else math.max(llega, baja * 0.22))
		end
	end
	return {
		Modelo = modelo,
		Raiz = raiz,
		Huesos = huesos,
		Andar = andar,
		Patas = patas,
		Alcance = alcance,
		Alta = alta,
		Escala = modelo:GetScale(),
		Desfase = math.random() * 100,
		Antes = raiz.CFrame,
		Fase = math.random(),
		Rapidez = 0,
		Mueve = 0,
	}
end

-- Dónde está ahora un hueso, visto desde el centro de la malla.
local function ahora(hueso: Instance): CFrame
	if hueso:IsA("Bone") then
		return ahora(hueso.Parent :: Instance) * hueso.CFrame * hueso.Transform
	end
	return CFrame.identity
end

-- Dobla una pata para que su pie quede en su meta, esté como esté el cuerpo.
local function doblar(p: Pata)
	local marco = ahora(p.Muslo.Parent :: Instance) * p.Muslo.CFrame
	local falta = marco:PointToObjectSpace(p.Meta)
	if p.DeLado then
		p.Muslo.Transform = CFrame.fromRotationBetweenVectors(p.Pisa - p.Cadera, falta)
		return
	end
	local reposo = p.Pisa - p.Cadera
	local ladeo = math.atan2(falta.X, -falta.Y) - math.atan2(reposo.X, -reposo.Y)
	local ladear = CFrame.Angles(0, 0, ladeo)
	falta = ladear:VectorToObjectSpace(falta)
	local a, b = p.Largo[1], p.Largo[2]
	local lejos = math.clamp(math.sqrt(falta.Y ^ 2 + falta.Z ^ 2), math.abs(a - b) + 0.01, (a + b) * 0.999)
	local rumbo = perfil(falta)
	local muslo = rumbo + p.Dobla * math.acos((a * a + lejos * lejos - b * b) / (2 * a * lejos)) - p.Reposo[1]
	local pierna = rumbo - p.Dobla * math.acos((b * b + lejos * lejos - a * a) / (2 * b * lejos)) - p.Reposo[2]
	p.Muslo.Transform = ladear * CFrame.Angles(muslo, 0, 0)
	p.Pierna.Transform = CFrame.Angles(pierna - muslo, 0, 0)
	if p.Pie then
		-- El pie se queda como estaba, plano sobre el suelo.
		p.Pie.Transform = (marco.Rotation * p.Muslo.Transform * p.Pierna.Transform):Inverse()
			* CFrame.Angles(-p.Punta, 0, 0)
	end
end

-- Dónde va un pie en cada momento del paso, de 1 a -1, y cuánto se levanta, de 0 a 1. En el
-- suelo se queda atrás tan rápido como avanza el cuerpo; luego vuelve por el aire.
local function pisada(momento: number, apoyo: number): (number, number)
	if momento < apoyo then
		return 1 - 2 * momento / apoyo, 0
	end
	local vuelve = (momento - apoyo) / (1 - apoyo) * math.pi
	return -math.cos(vuelve), math.sin(vuelve)
end

local function girar(c: Criatura, nombre: string, x: number, y: number, z: number)
	local hueso = c.Huesos[nombre]
	if hueso then
		hueso.Transform = CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end
end

-- Pone el cuerpo como toca según su paso y a qué velocidad va.
local function andar(c: Criatura, forma: Andar, apoyo: number, largo: number)
	local t = os.clock() + c.Desfase
	local vuelta = c.Fase * 2 * math.pi
	local mueve, quieta = c.Mueve, 1 - c.Mueve
	local corre = math.clamp(c.Rapidez / (c.Alcance * 10), 0, 1) * mueve
	local echado = (forma.Echado or 0) * corre
	local bote = math.sin(vuelta * 2) * c.Alta * 0.02 * mueve
	local cadera = c.Huesos.Cadera
	cadera.Transform = CFrame.new(0, bote - c.Alta * BAJA * mueve, 0)
		* CFrame.Angles(math.rad(-echado), 0, math.rad(math.sin(vuelta) * 1.5 * mueve))
	girar(c, "Pecho", math.sin(t * 1.7) * 1.2 * quieta, math.sin(vuelta) * 3 * mueve, 0)
	girar(
		c,
		"Cuello",
		echado * 0.7 + math.sin(t * 1.7) * 2 * quieta + math.sin(vuelta * 2) * 4 * mueve,
		math.sin(t * 0.6) * 12 * quieta,
		0
	)
	girar(c, "Cabeza", echado * 0.3 - math.sin(vuelta * 2) * 3 * mueve, math.sin(t * 0.6 - 0.4) * 8 * quieta, 0)
	local menea = math.sin(t * 1.3) * 7 + math.sin(vuelta) * 9 * mueve
	local sigue = math.sin(t * 1.3 - 0.8) * 9 + math.sin(vuelta - 0.8) * 12 * mueve
	for _, lado in { "", "R", "L" } do
		girar(c, "Cola1" .. lado, 0, menea, 0)
		girar(c, "Cola2" .. lado, 0, sigue, 0)
	end
	if #c.Patas == 2 then -- las manitas de los que corren en dos patas
		girar(c, "BrazoR", math.sin(vuelta * 2) * 10 * mueve, 0, 0)
		girar(c, "BrazoL", math.sin(vuelta * 2 + 1) * 10 * mueve, 0, 0)
	end
	for _, p in c.Patas do
		local adelante, sube = pisada((c.Fase + p.Orden) % 1, apoyo)
		p.Meta = p.Pisa + Vector3.new(0, sube * c.Alta * LEVANTA, -adelante * largo) * mueve
		p.Punta = math.rad(30) * sube * mueve
		doblar(p)
	end
end

local function flotar(c: Criatura, velocidad: Vector3)
	local t = os.clock() + c.Desfase
	local v = c.Raiz.CFrame:VectorToObjectSpace(velocidad)
	local cadera = c.Huesos.Cadera
	cadera.Transform = CFrame.new(0, math.sin(t * 2.1) * 0.3 * c.Escala, 0)
		* CFrame.Angles(
			math.clamp(v.Z * 0.018, -0.5, 0.5) + math.sin(t * 1.3) * 0.05,
			0,
			math.clamp(-v.X * 0.018, -0.5, 0.5) + math.cos(t * 1.1) * 0.05
		)
end

-- Lo que las animaciones de Roblox no saben mover.
local function adornar(c: Criatura)
	local t = os.clock() + c.Desfase
	local corre = math.clamp(c.Rapidez / 20, 0, 1)
	if c.Huesos.AlaR then
		local vuelta = t * (7 + 5 * corre)
		local bate, sigue = math.sin(vuelta) * 26, math.sin(vuelta - 0.9) * 20
		girar(c, "AlaR", 0, 0, bate)
		girar(c, "AlaL", 0, 0, -bate)
		girar(c, "AlaR2", 0, 0, sigue)
		girar(c, "AlaL2", 0, 0, -sigue)
	end
	girar(c, "Cola", 14 - 30 * corre, math.sin(t * (2 + 6 * corre)) * 14, 0)
	for i, lado in { "R", "L" } do
		local ola = math.sin(t * (2 + 5 * corre) + i * 2)
		girar(c, "Tira" .. lado, ola * 12 - 30 * corre, 0, math.cos(t * 1.7 + i) * 8)
		girar(c, "Tira" .. lado .. "2", math.sin(t * (2 + 5 * corre) + i * 2 - 1) * 18 - 14 * corre, 0, 0)
	end
end

local function mover(c: Criatura, dt: number)
	local cf = c.Raiz.CFrame
	local tramo = Esfera.Plano(cf.Position - c.Antes.Position, Esfera.Arriba(cf.Position))
	if tramo.Magnitude > SALTO then
		tramo = Vector3.zero
	end
	local giro = math.acos(math.clamp(cf.LookVector:Dot(c.Antes.LookVector), -1, 1))
	c.Antes = cf
	c.Rapidez += (tramo.Magnitude / dt - c.Rapidez) * math.min(dt * 10, 1)
	if not c.Andar then
		if c.Huesos.Cadera then
			flotar(c, tramo / dt)
		else
			adornar(c)
		end
		return
	end

	local activa = Estado.Vivo(c.Modelo) and not Estado.Activo(c.Modelo, "DerribadoHasta")
	local recorre = tramo.Magnitude + giro * c.Raiz.Size.X / 2 -- al girar en el sitio también da pasos
	local anda = activa and recorre / dt > 1
	c.Mueve += ((if anda then 1 else 0) - c.Mueve) * math.min(dt * 9, 1)
	-- Despacio da pasos cortos; muy rápido, zancadas en que casi no toca el suelo.
	local largo = c.Alcance * math.clamp(c.Rapidez / (c.Alcance * 4), 0.45, 1)
	local tranco = math.max(2 * largo / c.Andar.Apoyo, c.Rapidez / c.Andar.Vueltas)
	local sentido = if tramo:Dot(cf.LookVector) < -tramo.Magnitude * 0.4 then -1 else 1
	c.Fase = (c.Fase + sentido * recorre / tranco) % 1
	andar(c, c.Andar, 2 * largo / tranco, largo)
end

-- Vuelve a apoyar las patas después de que una pose movió el cuerpo, salvo las que la propia
-- pose ya haya puesto en algún sitio.
function Criaturas.Apoyar(modelo: Model, puestos: { [string]: any })
	local c = criaturas[modelo]
	if c then
		for _, p in c.Patas do
			if not puestos[p.Muslo.Name] then
				doblar(p)
			end
		end
	end
end

-- Lo llama Poses en cada cuadro, antes de poner las suyas encima.
function Criaturas.Paso(dt: number)
	local ojo = workspace.CurrentCamera.CFrame.Position
	for _, c in criaturas do
		if (c.Raiz.Position - ojo).Magnitude < LEJOS then
			mover(c, dt)
		end
	end
end

function Criaturas.Seguir(modelo: Instance)
	if not modelo:IsA("Model") or not modelo:GetAttribute("Criatura") or criaturas[modelo] then
		return
	end
	local c = preparar(modelo)
	if not c or not (c.Andar or c.Huesos.Cadera or c.Huesos.AlaR or c.Huesos.Cola or c.Huesos.TiraR) then
		return -- camina como una persona y no le cuelga nada
	end
	criaturas[modelo] = c
	modelo.Destroying:Once(function()
		criaturas[modelo] = nil
	end)
end

CollectionService:GetInstanceAddedSignal(Estado.ETIQUETA):Connect(Criaturas.Seguir)
for _, modelo in CollectionService:GetTagged(Estado.ETIQUETA) do
	Criaturas.Seguir(modelo)
end

return Criaturas
