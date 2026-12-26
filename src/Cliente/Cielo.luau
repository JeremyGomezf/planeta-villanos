-- El cielo acompaña a quien camina: arriba siempre hay cielo, el horizonte queda
-- nivelado y el sol guarda su altura, estés en el lado del planeta que estés.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Esfera = require(ReplicatedStorage:WaitForChild("Compartido"):WaitForChild("Esfera"))

local Cielo = {}

-- La bruma y las nubes de Roblox solo entienden el "arriba" del mundo. Aquí se arman
-- con planos enormes que van con la cámara. Llegan más allá de donde la niebla lo borra
-- todo, así que toman su color y el horizonte se funde con lo lejano.
local TECHO = 350 -- studs a los que van las nubes
local LEJOS = 3.5 -- hasta dónde llega la bruma, por cada stud de vista

local function plano(): (BasePart, BlockMesh)
	local parte = Instance.new("Part")
	parte.Name = "Cielo"
	parte.Anchored = true
	parte.CanCollide = false
	parte.CanQuery = false
	parte.CanTouch = false
	parte.CastShadow = false
	parte.Material = Enum.Material.SmoothPlastic
	parte.Size = Vector3.one
	local forma = Instance.new("BlockMesh")
	forma.Parent = parte
	parte.Parent = workspace
	return parte, forma
end

type Plano = { Parte: BasePart, Forma: BlockMesh }

-- Los de arriba son la bruma: espesa en el horizonte y más clara al subir.
-- Los de abajo tapan el cielo que asoma entre el horizonte y la curva del planeta.
local bajos: { Plano }, altos: { Plano }, franjas: { Decal } = {}, {}, {}
for i = 1, 4 do
	local parte, forma = plano()
	parte.Transparency = 1
	local franja = Instance.new("Decal")
	franja.Texture = "rbxasset://textures/gradient.png"
	franja.Face = Enum.NormalId.Bottom
	franja.Parent = parte
	altos[i], franjas[i] = { Parte = parte, Forma = forma }, franja

	parte, forma = plano()
	bajos[i] = { Parte = parte, Forma = forma }
end
local nubes, formaNubes = plano()
formaNubes.Scale = Vector3.new(TECHO * 120, 1, TECHO * 120)

local vista = 1000 -- más allá, todo es del color de la niebla
local bruma = 0 -- la tangente del ángulo al que empieza a aclararse

-- "grados" es lo que sube la bruma espesa y "tapan" cuánto cielo cubren las nubes, de 0 a 1.
-- La vista y el color del horizonte son los de la niebla.
function Cielo.Nublar(grados: number, nube: Color3, tapan: number)
	vista = Lighting.FogEnd * 1.03
	bruma = math.tan(math.rad(grados))
	for i = 1, 4 do
		altos[i].Forma.Scale = Vector3.new(4 * vista * LEJOS, 1, 2 * vista * LEJOS)
		franjas[i].Color3 = Lighting.FogColor
		bajos[i].Parte.Color = Lighting.FogColor
	end
	nubes.Color = nube
	nubes.Transparency = 1 - tapan
end

local function mover(marco: CFrame, alto: number)
	-- Desde lo alto, la curva del planeta queda más abajo. Medio grado de más, para que
	-- los planos asomen por detrás de ella ya lejos.
	local curva = math.acos(Esfera.RADIO / (Esfera.RADIO + math.max(alto, 0)))
	local baja = math.tan(math.min(curva + math.rad(0.6), 1))
	local sube = (4 * bruma * 1.03 + baja) / 3
	for i = 1, 4 do
		local lado = marco * CFrame.Angles(0, math.pi / 2 * i, 0)
		local lejos = vista * LEJOS
		altos[i].Parte.CFrame = lado * CFrame.new(0, lejos * bruma, -lejos)
		-- Pasan por debajo de la cámara; si no, Roblox los da por lejanos y no los dibuja.
		bajos[i].Parte.CFrame = lado * CFrame.new(0, -vista * (baja + sube), 0) * CFrame.Angles(math.atan(sube), 0, 0)
		bajos[i].Forma.Scale = Vector3.new(8 * vista, 1, 8 * vista * math.sqrt(1 + sube * sube))
	end
	nubes.CFrame = marco * CFrame.new(0, TECHO, 0)
end

-- Roblox no deja poner el sol donde uno quiera: la hora decide su color, y su luz
-- nunca sube desde debajo del mundo. Con la hora fija, la latitud lo pasea por una
-- vuelta del cielo; de esa vuelta elegimos el punto que da la altura pedida.
local CAMBIO = math.rad(0.04) -- lo que hay que avanzar para volver a girarlo; menos no se nota
local marco = CFrame.identity -- cómo está girado el cielo
local luz: Vector3? = nil -- de dónde viene la luz
local puesto = { Arriba = Vector3.zero, Hora = 0, Altura = 0 }

-- Dirección de la luz con el sol a "w" grados del mediodía e inclinado "a".
local function direccion(w: number, a: number): Vector3
	return Vector3.new(-math.cos(a) * math.sin(w), math.cos(a) * math.cos(w), math.sin(a))
end

-- La luz a la altura pedida (radianes) más parecida a la que ya había.
local function buscarLuz(arriba: Vector3, w: number, altura: number): (Vector3, number, number)
	local mejor, puntos, mw, ma = nil, -math.huge, 0, 0
	for _, lado in { w, -w } do
		local x = -math.sin(lado) * arriba.X + math.cos(lado) * arriba.Y
		local z = arriba.Z
		local largo = math.sqrt(x * x + z * z)
		local centro = math.atan2(z, x)
		local abre = math.acos(math.clamp(math.sin(altura) / math.max(largo, 1e-4), -1, 1))
		for _, a in { centro + abre, centro - abre } do
			a = math.atan2(math.sin(a), math.cos(a))
			a = math.clamp(a, -math.pi / 2, math.pi / 2)
			local d = direccion(lado, a)
			local falla = math.abs(math.asin(math.clamp(d:Dot(arriba), -1, 1)) - altura)
			local p = -falla * 4 + (if luz then d:Dot(luz) else 0)
			if p > puntos then
				mejor, puntos, mw, ma = d, p, lado, a
			end
		end
	end
	return mejor :: any, mw, ma
end

-- Acomoda todo para una cámara en ese punto. La altura del sol (de noche, la luna)
-- va en grados sobre el horizonte.
function Cielo.Poner(punto: Vector3, hora: number, altura: number)
	local arriba = Esfera.Arriba(punto)
	marco = Esfera.Enderezar(marco, arriba)
	mover(marco.Rotation + punto, Esfera.Altura(punto))

	if
		(arriba - puesto.Arriba).Magnitude < CAMBIO
		and math.abs(hora - puesto.Hora) < 0.003
		and math.abs(altura - puesto.Altura) < 0.04
	then
		return
	end
	puesto = { Arriba = arriba, Hora = hora, Altura = altura }

	local w = math.rad((hora - 12) * 15)
	local noche = math.cos(w) < 0
	local cielo = Lighting:FindFirstChildOfClass("Sky")
	if cielo then
		cielo.MoonAngularSize = if noche then 11 else 0 -- al mover el sol, saldría de día
		-- Roblox gira el cielo primero en Y, luego en X y luego en Z, al revés que un CFrame.
		local x, y, z = marco:Inverse():ToOrientation()
		cielo.SkyboxOrientation = -Vector3.new(math.deg(x), math.deg(y), math.deg(z))
	end

	if noche then
		w = math.pi - math.abs(w)
	end
	local d, lado, a = buscarLuz(arriba, math.abs(w), math.rad(altura))
	luz = d
	if noche then
		lado, a = lado + math.pi, -a
	end
	Lighting.ClockTime = (12 + math.deg(lado) / 15) % 24
	Lighting.GeographicLatitude = 23.5 + math.deg(a)
end

return Cielo
