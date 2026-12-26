-- Los botones de pelea en celular y tableta. Usan los círculos que trae Roblox y rodean su
-- botón de saltar. Ahí la barra solo enseña tres casillas: el cuarto poder, la furia y lo que
-- lleva en la mochila también son botones, y dicen lo mismo que dirían en ella (ver Recargas).
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local CIRCULO = "rbxasset://textures/ui/Input/Disk_padded.png"
local BORDE = "rbxasset://textures/ui/Input/Ring_padded.png"

-- Tamaño y distancia del centro a la esquina de abajo a la derecha: primero en
-- celular y luego en tableta, donde Roblox agranda el botón de saltar.
local BOTONES = {
	Golpe = { Texto = "Golpe", Celular = { 70, 142, 101 }, Tableta = { 112, 254, 154 } },
	Esquivar = { Texto = "Esquive", Celular = { 56, 110, 164 }, Tableta = { 88, 224, 268 } },
	Bloquear = { Texto = "Bloqueo", Celular = { 56, 60, 128 }, Tableta = { 88, 108, 272 } },
	Fijar = { Texto = "Fijar", Celular = { 56, 176, 164 }, Tableta = { 88, 330, 268 } },
	Furia = { Celular = { 56, 209, 115 }, Tableta = { 88, 361, 176 } },
	Poder4 = { Celular = { 56, 204, 55 }, Tableta = { 88, 353, 80 } },
	Cosa = { Celular = { 56, 240, 170 }, Tableta = { 88, 422, 268 } },
}
local LETRA = 0.24 -- lo más alta que es, según el tamaño del botón

local botones: { [string]: ImageButton } = {}

local Tactil = {}

-- Devuelve un botón por acción.
function Tactil.Crear(): { [string]: GuiButton }
	local pantalla = Instance.new("ScreenGui")
	pantalla.Name = "Tactil"
	pantalla.ResetOnSpawn = false

	for nombre, datos in BOTONES do
		local boton = Instance.new("ImageButton")
		boton.Name = nombre
		boton.AnchorPoint = Vector2.new(0.5, 0.5)
		boton.BackgroundTransparency = 1
		boton.Image = CIRCULO
		boton.ImageColor3 = Color3.new()
		boton.ImageTransparency = 0.5
		boton.Visible = datos.Texto ~= nil

		local borde = Instance.new("ImageLabel")
		borde.Name = "Borde"
		borde.Size = UDim2.fromScale(1, 1)
		borde.BackgroundTransparency = 1
		borde.Image = BORDE
		borde.ImageTransparency = 0.6
		borde.Parent = boton

		local texto = Instance.new("TextLabel")
		texto.Name = "Texto"
		texto.AnchorPoint = Vector2.new(0.5, 0.5)
		texto.Position = UDim2.fromScale(0.5, 0.5)
		texto.Size = UDim2.fromScale(0.74, if datos.Texto then LETRA else LETRA * 2)
		texto.BackgroundTransparency = 1
		texto.FontFace = Font.fromEnum(Enum.Font.BuilderSansMedium)
		texto.Text = datos.Texto or ""
		texto.TextColor3 = Color3.new(1, 1, 1)
		texto.TextScaled = true
		texto.Parent = boton

		local tope = Instance.new("UITextSizeConstraint")
		tope.Name = "Tope"
		tope.Parent = texto

		boton.Parent = pantalla
		botones[nombre] = boton
	end

	local function acomodar()
		pantalla.Enabled = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		local vista = workspace.CurrentCamera.ViewportSize
		local esCelular = math.min(vista.X, vista.Y) <= 500 -- el límite que usa Roblox
		for nombre, boton in botones do
			local lugar = if esCelular then BOTONES[nombre].Celular else BOTONES[nombre].Tableta
			boton.Size = UDim2.fromOffset(lugar[1], lugar[1])
			boton.Position = UDim2.new(1, -lugar[2], 1, -lugar[3]);
			(boton :: any).Texto.Tope.MaxTextSize = math.floor(lugar[1] * LETRA)
		end
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(acomodar)
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(acomodar)
	acomodar()

	pantalla.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return botones
end

-- Cambia lo que dice un botón, si lo hay. Sin nada que decir, se esconde. Encendido, su borde
-- se nota más.
function Tactil.Rotular(nombre: string, dice: string?, encendido: boolean?)
	local boton = botones[nombre] :: any
	if boton then
		boton.Visible = dice ~= nil
		boton.Texto.Text = dice or ""
		boton.Borde.ImageTransparency = if encendido then 0.1 else 0.6
	end
end

return Tactil
