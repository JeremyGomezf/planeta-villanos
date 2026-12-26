-- Lo del mapa que se rompe con los golpes fuertes: los árboles caen, lo que está suelto sale
-- volando y la piedra se hace pedazos. Vuelve a su sitio cuando ya no queda nadie cerca.
local Players = game:GetService("Players")

local Avisos = require(script.Parent.Avisos)

local VUELVE = 50 -- segundos que falta
local LEJOS = 90 -- no vuelve con un jugador más cerca que esto
local TOPE = 5 -- lo más que rompe un solo golpe
local COPIA = 0.5 -- lo que tarda en quitarse, para que cada pantalla alcance a dibujar cómo se rompe

-- Por el nombre de su modelo. Quien no esté aquí, aguanta todo.
local GRUPOS = {
	{
		Como = "Cae",
		Suena = "Madera",
		Nombres = [[Abedul1 Abedul3 AbedulV Alto ArbolAlto Arce Cipres Cornejo Haya HayaJoven HojaAncha HongoG
			HongoG2 HongoRaro Pantano1 Pantano2 Pantano3 Pantano4 Pino1 Pino2 PinoG PinoG1 PinoS PinoSeco Redondo1
			Redondo3 Redondo5 RedondoV Sauce SauceM SauceS SecoA SecoAb SecoB SecoG]],
	},
	{ Como = "Cae", Suena = "Escudo", Nombres = "Farol FarolA" },
	{
		Como = "Vuela",
		Suena = "Escudo",
		Nombres = "AutoG AutoM AutoP AutoV Barril Basurero Buzon Contenedor Hidrante Sedan Taxi",
	},
	{
		Como = "Vuela",
		Suena = "Madera",
		Nombres = "Banca Barrera CajaC CajaM CercaM CercaP2 Cono Jardinera Tocon2",
	},
	{
		Como = "Parte",
		Suena = "Escombro",
		Nombres = [[Arco ArcoR Estatua Losa MuroP MuroR MuroV Pila2 Pilar PilarG PilarR Pua RocaMusgo Runa TorreP
			Tumba Tumba2 Tumba3 Vena]],
	},
	{ Como = "Parte", Suena = "Vidrio", Nombres = "Cristal" },
}

type Forma = { Como: string, Suena: string }
local FORMAS: { [string]: Forma } = {}
for _, grupo in GRUPOS do
	for nombre in grupo.Nombres:gmatch("%S+") do
		FORMAS[nombre] = grupo
	end
end

type Roto = { Padre: Instance, Lugar: Vector3, Vuelve: number }
local rotos: { [Model]: Roto } = {}

local filtro = OverlapParams.new()
filtro.FilterType = Enum.RaycastFilterType.Include
filtro.FilterDescendantsInstances = { workspace.Planeta, workspace.Mapa }
filtro.MaxParts = 60

-- El modelo entero al que pertenece una parte. Las carpetas solo agrupan.
local function entero(parte: Instance): Instance?
	local modelo: Instance? = parte
	while modelo and modelo.Parent and not modelo.Parent:IsA("Folder") do
		modelo = modelo.Parent
	end
	return modelo
end

local Rompible = {}

-- Rompe lo que haya alrededor de un punto. "desde" es de dónde viene el golpe: todo sale hacia
-- el lado contrario.
function Rompible.Golpear(centro: Vector3, radio: number, desde: Vector3)
	local cuantos = 0
	for _, parte in workspace:GetPartBoundsInRadius(centro, radio, filtro) do
		local modelo = entero(parte)
		local forma = modelo and FORMAS[modelo.Name]
		if forma and modelo:IsA("Model") and not rotos[modelo] then
			local lugar = modelo:GetPivot().Position
			rotos[modelo] = { Padre = modelo.Parent :: Instance, Lugar = lugar, Vuelve = os.clock() + VUELVE }
			Avisos.Efecto("Rotura", {
				Que = modelo,
				Como = forma.Como,
				Suena = forma.Suena,
				Desde = desde,
				Posicion = lugar,
			})
			task.delay(COPIA, function()
				modelo.Parent = nil
			end)
			cuantos += 1
			if cuantos == TOPE then
				return
			end
		end
	end
end

local function hayAlguien(lugar: Vector3): boolean
	for _, jugador in Players:GetPlayers() do
		if jugador.Character and (jugador.Character:GetPivot().Position - lugar).Magnitude < LEJOS then
			return true
		end
	end
	return false
end

task.spawn(function()
	while true do
		task.wait(3)
		for modelo, roto in rotos do
			if os.clock() > roto.Vuelve and not hayAlguien(roto.Lugar) then
				rotos[modelo] = nil
				modelo.Parent = roto.Padre
			end
		end
	end
end)

return Rompible
