-- La aguja con que se cosieron las tierras, clavada en la cima de El Núcleo. Cualquiera puede tirar
-- de ella, pero solo sale para quien ya venció a todos los que mandan; y su dueño viene a buscarla
-- (ver Nucleo).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Avisos = require(script.Parent.Avisos)
local Misiones = require(script.Parent.Misiones)
local Objetos = require(script.Parent.Objetos)

local TALLA = 5 -- veces más grande que la que se lleva en la mano
local MIDE = 6.2 -- lo que mide esa, en studs
local HUNDIDA = 0.18 -- la parte que está bajo tierra
local OJO = 0.43 -- a qué parte de su largo, desde el medio, está el ojo
local HILOS, TENSOS = 7, 34 -- cuántos salen de él y a cuánto del pie se clavan
local TARDA = 1.5 -- segundos entre que la arrancan y que llega su dueño

local Aguja = {}

local function clavar(suelo: Vector3): (Model, ProximityPrompt)
	local arriba, marco = Esfera.Arriba(suelo), Esfera.Marco(suelo)
	local largo = MIDE * TALLA
	local modelo = Instance.new("Model")
	modelo.Name = "Aguja"
	modelo.ModelStreamingMode = Enum.ModelStreamingMode.Atomic

	local aguja = Objetos.Suelto("Aguja")
	aguja.Size *= TALLA
	aguja.Anchored = true
	aguja.CFrame = marco * CFrame.new(0, largo * (0.5 - HUNDIDA), 0) * Objetos.PUNTA_ABAJO
	aguja.Parent = modelo
	modelo.PrimaryPart = aguja

	local ojo = Instance.new("Attachment")
	ojo.Parent = aguja
	ojo.WorldPosition = aguja.Position + arriba * largo * OJO
	for i = 1, HILOS do
		local lejos = (marco * CFrame.Angles(0, 2 * math.pi * i / HILOS, 0) * CFrame.new(0, 6, TENSOS)).Position
		local clavo = Instance.new("Attachment")
		clavo.Parent = aguja
		clavo.WorldPosition = Zonas.Suelo(lejos, 30) or lejos
		local hilo = Instance.new("Beam")
		hilo.Attachment0, hilo.Attachment1 = ojo, clavo
		hilo.Color = ColorSequence.new(Color3.fromRGB(236, 190, 84))
		hilo.Transparency = NumberSequence.new(0)
		hilo.LightEmission = 0.3
		hilo.Width0, hilo.Width1 = 0.22, 0.22
		hilo.FaceCamera = true
		hilo.Parent = aguja
	end

	local mano = Instance.new("Attachment")
	mano.Parent = aguja
	mano.WorldPosition = suelo + arriba * 4
	local boton = Instance.new("ProximityPrompt")
	boton.ObjectText = "Aguja"
	boton.ActionText = "Arrancar"
	boton.HoldDuration = 1.5
	boton.MaxActivationDistance = 12
	boton.RequiresLineOfSight = false
	boton.Parent = mano
	modelo.Parent = workspace
	return modelo, boton
end

-- La clava y espera a que la arranque alguien que pueda.
function Aguja.Esperar(suelo: Vector3)
	local aguja, boton = clavar(suelo)
	while true do
		local jugador = boton.Triggered:Wait()
		local faltan = Misiones.Faltan(jugador)
		if faltan == 0 then
			Avisos.Decir(`{jugador.DisplayName} arrancó la aguja de El Núcleo. El Remendón viene por ella.`)
			break
		end
		local cuantos = if faltan == 1 then "te falta uno" else `te faltan {faltan}`
		Avisos.Decir(`No se mueve. Solo sale para quien venció a todos los que mandan: {cuantos}.`, jugador)
	end
	aguja:Destroy()
	Avisos.Efecto("Crater", { Posicion = suelo, Radio = 12 })
	Avisos.Efecto("Bandera", { Posicion = suelo, Arriba = true })
	task.wait(TARDA)
end

return Aguja
