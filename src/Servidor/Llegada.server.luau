-- Lo que hay en el prado de la Isla de Llegada: una fogata, la gente que da misiones a su
-- alrededor (ver Misiones) y las banderas de los dos bandos, donde uno se une a ellos o los deja.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Mallas = ReplicatedStorage:WaitForChild("Mallas")
local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Planeta = require(Compartido:WaitForChild("Planeta"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Avisos = require(script.Parent.Avisos)
local Banderas = require(script.Parent.Banderas)
local Bandos = require(script.Parent.Bandos)
local Misiones = require(script.Parent.Misiones)
local Personajes = require(script.Parent.Personajes)

-- Studs al este y al norte del centro de la isla.
local BANDERAS = {
	Conquistadores = { -26, -46 },
	Renegados = { 26, -46 },
}
local FOGATA = { 0, -42 }

-- Alrededor de la fogata: hacia dónde queda cada quien (0 es el norte, 90 el este) y qué tan alto es.
local GENTE = {
	{ Id = "Guardafaro", Criatura = "Guardafaro", Rumbo = 20, Escala = 1.02 },
	{ Id = "Cartografa", Criatura = "Cartografa", Rumbo = 82, Escala = 0.86 },
	{ Id = "Doctora", Criatura = "Doctora", Rumbo = 140, Escala = 0.86 },
	{ Id = "Rey", Criatura = "Heraldo", Rumbo = 212, Escala = 0.98 },
	{ Id = "Cazarrecompensas", Criatura = "Mercenario", Rumbo = 285, Escala = 0.92 },
}
local RUEDO = 10

local function sueloEn(este: number, norte: number): Vector3
	local punto = Planeta.Punto("Isla de Llegada", este, norte)
	return Zonas.Suelo(punto + Esfera.Arriba(punto) * 60, 90) or punto
end

local function boton(donde: Instance, quien: string, que: string): ProximityPrompt
	local aviso = Instance.new("ProximityPrompt")
	aviso.ObjectText = quien
	aviso.ActionText = que
	aviso.MaxActivationDistance = 7
	aviso.RequiresLineOfSight = false
	aviso.Parent = donde
	return aviso
end

for bando, lugar in BANDERAS do
	local suelo = sueloEn(lugar[1], lugar[2])
	local bandera = Banderas.Plantar(bando, suelo, Planeta.LLEGADA - suelo)
	bandera.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	Banderas.Subir(bandera, 1)
	local mano = Instance.new("Attachment")
	mano.Parent = bandera.PrimaryPart
	mano.WorldPosition = suelo + Esfera.Arriba(suelo) * 4
	local aviso = boton(mano, bando, "Unirse") -- a los suyos les dice "Dejar" (ver Cliente/Banderas)
	aviso.HoldDuration = 0.5
	aviso:AddTag("Bandera")
	aviso.Triggered:Connect(function(jugador)
		Bandos.Elegir(jugador, bando)
	end)
end

local centro = sueloEn(FOGATA[1], FOGATA[2])
local marco = Esfera.Marco(centro, Planeta.Punto("Isla de Llegada", 0, 100) - centro)

local fogata = Instance.new("Model")
fogata.Name = "Fogata"
local function poner(nombre: string, largo: number, lugar: CFrame)
	local cosa = Mallas[nombre]:Clone() :: MeshPart
	cosa.Size *= largo / math.max(cosa.Size.X, cosa.Size.Y, cosa.Size.Z)
	cosa.Anchored = true
	cosa.CFrame = marco * lugar
	cosa.Parent = fogata
end
for i = 1, 8 do
	local giro = CFrame.Angles(0, i * math.pi / 4, 0)
	poner("Roca", 1.3 + (i % 3) * 0.25, giro * CFrame.new(0, 0.15, 2.3) * CFrame.Angles(i, i * 2, 0))
end
for i = 1, 3 do
	local giro = CFrame.Angles(0, i * math.pi / 3, 0)
	poner("Tronco", 3.6, giro * CFrame.new(0, 0.5 + i * 0.12, 0) * CFrame.Angles(0, 0, math.rad(9)))
end
local brasa = Instance.new("Part")
brasa.Name = "Brasa"
brasa.Size = Vector3.one * 0.4
brasa.Transparency = 1
brasa.Anchored = true
brasa.CanCollide, brasa.CanQuery, brasa.CanTouch = false, false, false
brasa.CFrame = marco * CFrame.new(0, 0.8, 0)
brasa.Parent = fogata
local fuego = Instance.new("Fire")
fuego.Size = 6
fuego.Heat = 8
fuego.Parent = brasa
local humo = Instance.new("Smoke")
humo.Color = Color3.fromRGB(110, 106, 102)
humo.Opacity = 0.12
humo.RiseVelocity = 5
humo.Size = 0.5
humo.Parent = brasa
local alto = Instance.new("Attachment")
alto.CFrame = CFrame.new(0, 3.4, 0)
alto.Parent = brasa
local luz = Instance.new("PointLight")
luz.Color = Color3.fromRGB(255, 170, 90)
luz.Range = 24
luz.Brightness = 0.7
luz.Parent = alto
fogata.Parent = workspace

for _, datos in GENTE do
	local lugar = (marco * CFrame.Angles(0, -math.rad(datos.Rumbo), 0) * CFrame.new(0, 0, -RUEDO)).Position
	local suelo = Zonas.Suelo(lugar + Esfera.Arriba(lugar) * 5, 12) or lugar
	local persona = Personajes.Persona({
		Nombre = Misiones.Nombre(datos.Id),
		Criatura = datos.Criatura,
		Escala = datos.Escala,
		Vida = 100,
		Velocidad = 0,
		Equipo = "",
	}, Esfera.Marco(suelo, centro - suelo))
	boton(persona.PrimaryPart or persona.HumanoidRootPart, persona.Name, "Hablar").Triggered:Connect(function(jugador)
		local dice, tierra = Misiones.Hablar(jugador, datos.Id)
		Avisos.Solo(jugador, "Habla", {
			Personaje = persona,
			Dice = dice,
			Senala = if tierra then Planeta.Punto(tierra, 0, 0) else nil,
		})
	end)
end
