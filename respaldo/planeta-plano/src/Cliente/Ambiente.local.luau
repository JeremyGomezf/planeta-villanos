-- La hora y el clima de cada tierra. Cambian poco a poco al viajar y solo en tu
-- pantalla. Qué luz le toca a cada tierra está en Compartido/Planeta.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Planeta = require(ReplicatedStorage:WaitForChild("Compartido"):WaitForChild("Planeta"))

local rgb = Color3.fromRGB

-- Lo que una luz no dice queda como en Dia.
local DIA = {
	Hora = 15.2,
	Brillo = 2.4, -- del sol o de la luna
	Sombra = rgb(168, 166, 158), -- la luz que llega donde no da el sol
	Aire = 0.3, -- qué tan pronto se borra lo lejano
	Color = rgb(208, 212, 214), -- del aire
	Horizonte = rgb(176, 190, 204),
	Bruma = 0,
	Nubes = 0.58, -- cuánto cielo tapan
	Espesor = 0.22,
	Nube = rgb(235, 238, 242),
	Exposicion = 0.1,
	Viveza = 0, -- de todos los colores; negativo es más gris
}

-- El cielo pinta de azul lo lejano. Un Color cálido lo compensa y queda gris.
local LUCES: { [string]: { [string]: any } } = {
	Dia = {},
	Manana = { Hora = 8.4, Aire = 0.33, Color = rgb(232, 212, 196), Horizonte = rgb(214, 200, 190), Nubes = 0.5 },
	Mediodia = { Hora = 12.8, Brillo = 2.7, Aire = 0.32, Color = rgb(236, 208, 184), Nubes = 0.35, Espesor = 0.12 },
	Dorada = {
		Hora = 16.8,
		Brillo = 2.3,
		Aire = 0.33,
		Color = rgb(255, 196, 150),
		Horizonte = rgb(255, 180, 130),
		Bruma = 0.6,
		Nubes = 0.5,
	},
	Anochecer = {
		Hora = 17.7,
		Brillo = 2,
		Sombra = rgb(140, 136, 146),
		Aire = 0.35,
		Color = rgb(255, 186, 140),
		Horizonte = rgb(230, 156, 118),
		Bruma = 1.2,
		Nubes = 0.55,
		Exposicion = 0.2,
	},
	Noche = {
		Hora = 23.2,
		Brillo = 2.8,
		Sombra = rgb(136, 146, 174),
		Aire = 0.33,
		Color = rgb(120, 130, 150),
		Horizonte = rgb(80, 90, 112),
		Nubes = 0.42,
		Nube = rgb(120, 130, 150),
		Exposicion = 0.55,
		Viveza = -0.1,
	},
	Encapotado = {
		Brillo = 1.6,
		Aire = 0.36,
		Color = rgb(226, 203, 181),
		Horizonte = rgb(226, 203, 181),
		Bruma = 2.4,
		Nubes = 0.88,
		Espesor = 0.5,
		Nube = rgb(182, 186, 190),
		Viveza = -0.08,
	},
	Tormenta = {
		Hora = 14.4,
		Brillo = 1.2,
		Sombra = rgb(142, 148, 156),
		Aire = 0.4,
		Color = rgb(194, 178, 160),
		Horizonte = rgb(194, 178, 160),
		Bruma = 3,
		Nubes = 0.97,
		Espesor = 0.75,
		Nube = rgb(116, 122, 132),
		Viveza = -0.2,
	},
	Niebla = {
		Hora = 9.6,
		Brillo = 1.5,
		Aire = 0.5,
		Color = rgb(236, 217, 194),
		Horizonte = rgb(236, 217, 194),
		Bruma = 2.2,
		Nubes = 0.85,
		Espesor = 0.4,
		Viveza = -0.2,
	},
	Bruma = {
		Hora = 12,
		Aire = 0.44,
		Color = rgb(244, 222, 196),
		Horizonte = rgb(244, 222, 196),
		Bruma = 1.6,
		Nubes = 0.8,
		Viveza = -0.15,
	},
	Polvo = {
		Hora = 15.8,
		Brillo = 2.1,
		Aire = 0.38,
		Color = rgb(255, 166, 104),
		Horizonte = rgb(255, 166, 104),
		Bruma = 1.6,
		Nubes = 0.4,
	},
	Penumbra = {
		Hora = 16.3,
		Brillo = 1.6,
		Sombra = rgb(140, 130, 126),
		Aire = 0.4,
		Color = rgb(250, 164, 108),
		Horizonte = rgb(224, 140, 92),
		Bruma = 2.4,
		Nubes = 0.86,
		Espesor = 0.55,
		Nube = rgb(142, 132, 114),
		Exposicion = 0.2,
		Viveza = -0.15,
	},
	Polar = {
		Hora = 10.2,
		Brillo = 2.1,
		Aire = 0.35,
		Color = rgb(238, 220, 214),
		Horizonte = rgb(226, 214, 212),
		Bruma = 0.8,
		Nubes = 0.7,
		Viveza = -0.1,
	},
	-- Tapa la vista donde el mar da la vuelta.
	Altamar = {
		Hora = 13,
		Brillo = 1.6,
		Aire = 0.72,
		Color = rgb(236, 216, 194),
		Horizonte = rgb(236, 216, 194),
		Bruma = 3,
		Nubes = 0.92,
		Espesor = 0.45,
		Viveza = -0.2,
	},
}
for _, luz in LUCES do
	for nombre, valor in DIA do
		if luz[nombre] == nil then
			luz[nombre] = valor
		end
	end
end

local ENTRA, SALE = 110, -50 -- studs de la orilla donde una luz empieza y donde ya es toda
local NIEBLA_DE_ALTAMAR = 210 -- studs antes del borde donde empieza
local SUAVIDAD = 2.5 -- segundos que tarda en cambiar
local SALTO = 400 -- si te mueves más que esto de golpe, la luz cambia al instante

local atmosfera = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)
local colores = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect", Lighting)
local nubes = workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds", workspace.Terrain)

local function mezclar(a: any, b: any, parte: number): any
	return if typeof(a) == "Color3" then a:Lerp(b, parte) else a + (b - a) * parte
end

-- La luz de una tierra. Las que tienen varias la reparten en gajos, desde el norte.
local function luzDe(tierra: Planeta.Tierra, punto: Vector3): { [string]: any }
	local luz = tierra.Luz
	if type(luz) == "table" then
		local vuelta = math.atan2(punto.X - tierra.X, tierra.Z - punto.Z) / (2 * math.pi) % 1
		return LUCES[luz[math.floor(vuelta * #luz) + 1]]
	end
	return LUCES[luz]
end

local function luzEn(punto: Vector3): { [string]: any }
	local suma, cerca = 0, {}
	for _, tierra in Planeta.Tierras do
		local parte = math.clamp((ENTRA - Planeta.Falta(tierra, punto)) / (ENTRA - SALE), 0, 1)
		if parte > 0 then
			suma += parte
			cerca[luzDe(tierra, punto)] = (cerca[luzDe(tierra, punto)] or 0) + parte
		end
	end
	local mezcla = table.clone(DIA) :: any
	local puesto = math.max(1 - suma, 0)
	for luz, parte in cerca do
		puesto += parte
		for nombre, valor in mezcla do
			mezcla[nombre] = mezclar(valor, luz[nombre], parte / puesto)
		end
	end
	local lejos = math.max(math.abs(punto.X), math.abs(punto.Z)) - Planeta.BORDE
	local niebla = math.clamp(lejos / NIEBLA_DE_ALTAMAR + 1, 0, 1)
	for nombre, valor in mezcla do
		mezcla[nombre] = mezclar(valor, LUCES.Altamar[nombre], niebla)
	end
	return mezcla
end

local function poner(luz: { [string]: any })
	Lighting.ClockTime = luz.Hora
	Lighting.Brightness = luz.Brillo
	Lighting.OutdoorAmbient = luz.Sombra
	Lighting.ExposureCompensation = luz.Exposicion
	Lighting.Ambient = luz.Sombra:Lerp(rgb(255, 255, 255), 0.2)
	atmosfera.Density = luz.Aire
	atmosfera.Color = luz.Color
	atmosfera.Decay = luz.Horizonte
	atmosfera.Haze = luz.Bruma
	nubes.Cover = luz.Nubes
	nubes.Density = luz.Espesor
	nubes.Color = luz.Nube
	colores.Saturation = luz.Viveza
end

local function lugar(): Vector3
	local personaje = Players.LocalPlayer.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
	return if raiz then raiz.Position else workspace.CurrentCamera.CFrame.Position
end

local visto = lugar()
local meta = luzEn(visto)
local actual = meta
poner(actual)

local espera, falta = 0, 0
RunService.Heartbeat:Connect(function(dt)
	espera -= dt
	if espera <= 0 then
		espera = 0.25
		local punto = lugar()
		if (punto - visto).Magnitude > 2 then
			meta = luzEn(punto)
			falta = SUAVIDAD * 5
			if (punto - visto).Magnitude > SALTO then
				actual = meta
				poner(actual)
			end
			visto = punto
		end
	end
	if falta > 0 then
		falta -= dt
		local parte = if falta > 0 then 1 - math.exp(-dt / SUAVIDAD) else 1
		local nueva = {}
		for nombre, valor in actual do
			nueva[nombre] = mezclar(valor, meta[nombre], parte)
		end
		actual = nueva
		poner(actual)
	end
end)
