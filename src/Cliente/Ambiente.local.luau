-- La hora y el clima de cada tierra. Cambian poco a poco al viajar y solo en tu
-- pantalla. Qué luz le toca a cada tierra está en Compartido/Planeta.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Planeta = require(Compartido:WaitForChild("Planeta"))
local Cielo = require(script.Parent:WaitForChild("Cielo"))

local rgb = Color3.fromRGB

-- Lo que una luz no dice queda como en Dia.
local DIA = {
	Hora = 15.2, -- da el color de la luz
	Altura = 45, -- del sol o la luna sobre el horizonte, en grados
	Brillo = 2.4,
	Sombra = rgb(168, 166, 158), -- la luz que llega donde no da el sol
	Horizonte = rgb(196, 214, 230), -- el color en que se pierde lo lejano
	Vista = 2600, -- studs a los que ya no se distingue nada
	Bruma = 1.5, -- cuánto sube por el cielo el color del horizonte, en grados
	Nubes = 0, -- cuánto cielo tapan, de 0 a 1
	Nube = rgb(226, 232, 238),
	Exposicion = 0.1,
	Viveza = 0, -- de todos los colores; negativo es más gris
}

local LUCES: { [string]: { [string]: any } } = {
	Dia = {},
	Manana = { Hora = 8.4, Altura = 32, Horizonte = rgb(220, 214, 208), Vista = 2100, Bruma = 2 },
	Mediodia = { Hora = 12.8, Altura = 62, Brillo = 2.7, Horizonte = rgb(208, 216, 222), Bruma = 1.5 },
	Dorada = {
		Hora = 16.8,
		Altura = 22,
		Brillo = 2.3,
		Horizonte = rgb(228, 196, 168),
		Vista = 1900,
		Bruma = 2.5,
	},
	Anochecer = {
		Hora = 17.7,
		Altura = 9,
		Brillo = 2,
		Sombra = rgb(140, 136, 146),
		Horizonte = rgb(194, 148, 130),
		Vista = 1700,
		Bruma = 3.5,
		Exposicion = 0.2,
	},
	Noche = {
		Hora = 19.5,
		Brillo = 2.8,
		Sombra = rgb(136, 146, 174),
		Horizonte = rgb(42, 52, 78),
		Vista = 1500,
		Bruma = 2.5,
		Exposicion = 0.55,
		Viveza = -0.1,
	},
	Encapotado = {
		Brillo = 1.6,
		Horizonte = rgb(190, 194, 196),
		Vista = 1500,
		Bruma = 3,
		Nubes = 0.85,
		Nube = rgb(170, 176, 182),
		Viveza = -0.08,
	},
	Tormenta = {
		Hora = 14.4,
		Brillo = 1.2,
		Sombra = rgb(142, 148, 156),
		Horizonte = rgb(134, 142, 152),
		Vista = 1000,
		Bruma = 3,
		Nubes = 0.97,
		Nube = rgb(84, 92, 104),
		Viveza = -0.2,
	},
	Niebla = {
		Hora = 9.6,
		Altura = 36,
		Brillo = 1.5,
		Horizonte = rgb(204, 208, 206),
		Vista = 420,
		Bruma = 4,
		Nubes = 0.92,
		Nube = rgb(200, 204, 204),
		Viveza = -0.2,
	},
	Bruma = {
		Hora = 12,
		Horizonte = rgb(220, 218, 208),
		Vista = 800,
		Bruma = 4,
		Nubes = 0.6,
		Nube = rgb(214, 218, 218),
		Viveza = -0.15,
	},
	Polvo = {
		Hora = 15.8,
		Altura = 36,
		Brillo = 2.1,
		Horizonte = rgb(208, 168, 132),
		Vista = 900,
		Bruma = 4,
		Nubes = 0.35,
		Nube = rgb(196, 170, 146),
	},
	Penumbra = {
		Hora = 16.3,
		Altura = 28,
		Brillo = 1.6,
		Sombra = rgb(140, 130, 126),
		Horizonte = rgb(178, 118, 88),
		Vista = 850,
		Bruma = 3,
		Nubes = 0.85,
		Nube = rgb(104, 92, 86),
		Exposicion = 0.2,
		Viveza = -0.15,
	},
	Polar = {
		Hora = 10.2,
		Altura = 24,
		Brillo = 2.1,
		Horizonte = rgb(218, 226, 234),
		Vista = 1300,
		Bruma = 2.5,
		Nubes = 0.3,
		Nube = rgb(214, 222, 230),
		Viveza = -0.1,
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
local SUAVIDAD = 2.5 -- segundos que tarda en cambiar
local SALTO = 400 -- si te mueves más que esto de golpe, la luz cambia al instante

local colores = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect", Lighting)

local function mezclar(a: any, b: any, parte: number): any
	return if typeof(a) == "Color3" then a:Lerp(b, parte) else a + (b - a) * parte
end

-- La luz de una tierra. Las que tienen varias la reparten en gajos.
local function luzDe(tierra: Planeta.Tierra, punto: Vector3): { [string]: any }
	local luz = tierra.Luz
	if type(luz) == "table" then
		local vuelta = (Planeta.Vuelta(tierra, punto) - (tierra.Rumbo or 0) / 360) % 1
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
	return mezcla
end

local mar = workspace.Terrain
local REFLEJO, AGUA = mar.WaterReflectance, mar.WaterColor

local function poner(luz: { [string]: any })
	Lighting.Brightness = luz.Brillo
	Lighting.OutdoorAmbient = luz.Sombra
	Lighting.ExposureCompensation = luz.Exposicion
	Lighting.Ambient = luz.Sombra:Lerp(rgb(255, 255, 255), 0.2)
	-- La niebla clásica: la de Atmosphere solo entiende el "arriba" del mundo.
	Lighting.FogStart = 0
	Lighting.FogEnd = luz.Vista
	Lighting.FogColor = luz.Horizonte
	colores.Saturation = luz.Viveza
	-- Con el cielo tapado, el mar no tiene azul que reflejar.
	mar.WaterReflectance = REFLEJO * (1 - 0.7 * luz.Nubes)
	mar.WaterColor = AGUA:Lerp(luz.Horizonte, 0.35 * luz.Nubes)
	Cielo.Nublar(luz.Bruma, luz.Nube, luz.Nubes)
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

-- Después de mover la cámara, el cielo se acomoda a donde está.
RunService:BindToRenderStep("Cielo", Enum.RenderPriority.Camera.Value + 2, function()
	Cielo.Poner(workspace.CurrentCamera.CFrame.Position, actual.Hora, actual.Altura)
end)
