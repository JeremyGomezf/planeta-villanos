-- Lo que cada jugador lleva en la barra de herramientas de Roblox, además de los frascos (ver
-- Frascos): sus cuatro poderes, la furia, sus armas y las piedras de los poderes que aprendió de
-- los jefes y no lleva puestos.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Armas = require(Compartido:WaitForChild("Armas"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Poderes = require(Compartido:WaitForChild("Poderes"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Avisos = require(script.Parent.Avisos)
local Botin = require(script.Parent.Botin)
local Combatiente = require(script.Parent.Combatiente)
local Objetos = require(script.Parent.Objetos)
local Perfiles = require(script.Parent.Perfiles)

type Combatiente = Combatiente.Combatiente

-- El punto de la mano donde Roblox pone lo que se toma de la barra.
local PALMA = CFrame.new(0, -0.15, 0) * CFrame.Angles(math.rad(-90), 0, 0)
local VUELA = 1.2 -- segundos que tarda la piedra de un jefe en llegar a quien lo venció

-- "Accion" es lo que hace el jugador al tomarla (ver Cliente/Combate).
local function crear(nombre: string, accion: string, mochila: Instance): Tool
	local herramienta = Instance.new("Tool")
	herramienta.Name = nombre
	herramienta.RequiresHandle = false
	herramienta.CanBeDropped = false
	herramienta.ManualActivationOnly = true
	herramienta:SetAttribute("Accion", accion)
	herramienta.Parent = mochila
	return herramienta
end

local function sacarArma(id: string, mochila: Instance)
	local arma = Armas.Todas[id]
	local herramienta = Instance.new("Tool")
	herramienta.Name = arma.Nombre
	herramienta.ToolTip = arma.Resumen
	herramienta.CanBeDropped = false
	herramienta.Grip = arma.Agarre:Inverse() * PALMA
	herramienta:SetAttribute("Arma", id)
	local mango = Objetos.Suelto(arma.Objeto)
	mango.Name = "Handle"
	mango.Parent = herramienta
	herramienta.Parent = mochila
end

-- La piedra de un poder que no lleva puesto: usarla lo cambia por el de su casilla.
local function marcar(piedra: Tool, id: string, enSuLugar: string)
	local poder = Poderes[id]
	piedra.Name = poder.Nombre
	piedra.ToolTip = "Úsala para cambiar " .. Poderes[enSuLugar].Nombre .. " por este poder"
	piedra:SetAttribute("Piedra", id);
	(piedra :: any).Handle.Color = poder.Color
end

local function sacarPiedra(id: string, enSuLugar: string, mochila: Instance)
	local piedra = Instance.new("Tool")
	piedra.CanBeDropped = false
	piedra.Grip = CFrame.new(0, 0, 0.1)
	local mango = Objetos.Piedra()
	mango.Name = "Handle"
	mango.Parent = piedra
	marcar(piedra, id, enSuLugar)
	piedra.Parent = mochila
end

-- En un orden fijo, para que cada cosa salga siempre en la misma casilla.
local armas = {}
for id in Armas.Todas do
	table.insert(armas, id)
end
table.sort(armas)
local ordenados = {}
for id in Poderes do
	table.insert(ordenados, id)
end
table.sort(ordenados, function(a, b)
	local x, y = Poderes[a], Poderes[b]
	return if x.Orden ~= y.Orden then x.Orden < y.Orden else x.Nombre < y.Nombre
end)

local Herramientas = {}

function Herramientas.Dar(jugador: Player)
	local mochila = jugador:WaitForChild("Backpack")
	local perfil = Perfiles.De(jugador)
	for casilla, id in perfil.Barra do
		crear(Poderes[id].Nombre, id, mochila):SetAttribute("Casilla", casilla)
	end
	crear("Furia", "Furia", mochila)
	for _, id in armas do
		if perfil.Armas[id] then
			sacarArma(id, mochila)
		end
	end
end

-- Van al final de la barra, detrás de los frascos: no se usan peleando.
function Herramientas.DarPiedras(jugador: Player)
	local mochila = jugador:WaitForChild("Backpack")
	local perfil = Perfiles.De(jugador)
	for _, id in ordenados do
		local puesto = perfil.Barra[Poderes[id].Orden]
		if perfil.Poderes[id] and puesto ~= id then
			sacarPiedra(id, puesto, mochila)
		end
	end
end

-- Dice si se la quedó: de cada arma se lleva una.
function Herramientas.DarArma(jugador: Player, id: string): boolean
	local perfil = Perfiles.De(jugador)
	if perfil.Armas[id] then
		return false
	end
	perfil.Armas[id] = true
	sacarArma(id, jugador:WaitForChild("Backpack"))
	Perfiles.Guardar(jugador)
	return true
end

-- Deja un arma clavada en el suelo para quien no la tenga.
function Herramientas.SoltarArma(id: string, cerca: Vector3)
	local suelo = Zonas.Suelo(cerca, 20)
	if not suelo then
		return
	end
	local objeto = Objetos.Suelto(Armas.Todas[id].Objeto)
	local alto = objeto.Size.Y / 2 - 0.5
	objeto:PivotTo(Esfera.Marco(suelo + Esfera.Arriba(suelo) * alto) * CFrame.Angles(math.rad(168), 0, 0))
	Botin.Dejar(objeto, suelo, Color3.fromRGB(255, 236, 200), function(jugador)
		return Herramientas.DarArma(jugador, id)
	end)
end

-- El poder de un jefe, hecho piedra, vuela hasta quien lo venció. Si ya lo sabía, no pasa nada.
function Herramientas.DarPoder(jugador: Player, id: string, desde: Vector3)
	local perfil = Perfiles.De(jugador)
	if perfil.Poderes[id] then
		return
	end
	perfil.Poderes[id] = true
	local personaje = jugador.Character
	local c = Combatiente.Obtener(personaje)
	if not personaje or not c or not Combatiente.Vivo(c) then
		return -- la tendrá al volver
	end
	Avisos.Efecto("Alma", { Desde = desde, Objetivo = personaje, Color = Poderes[id].Color, Segundos = VUELA })
	task.wait(VUELA)
	if Combatiente.Vivo(c) and jugador.Parent then
		sacarPiedra(id, perfil.Barra[Poderes[id].Orden], jugador:WaitForChild("Backpack"))
	end
end

-- Usa la piedra que tiene en la mano: cambia de lugar con el poder de su casilla.
function Herramientas.Aprender(c: Combatiente, piedra: Tool)
	local jugador = c.Jugador
	local id = piedra:GetAttribute("Piedra")
	if not jugador or not id then
		return
	end
	local perfil, casilla = Perfiles.De(jugador), Poderes[id].Orden
	piedra:SetAttribute("Piedra", perfil.Barra[casilla])
	perfil.Barra[casilla] = id
	local suyas = jugador:WaitForChild("Backpack"):GetChildren()
	table.insert(suyas, piedra)
	for _, herramienta in suyas do
		local otro = herramienta:GetAttribute("Piedra")
		if herramienta:GetAttribute("Casilla") == casilla then
			herramienta:SetAttribute("Accion", id)
			herramienta.Name = Poderes[id].Nombre
		elseif otro and Poderes[otro].Orden == casilla then
			marcar(herramienta :: Tool, otro, id)
		end
	end
	Combatiente.Poner(c, "Listo_" .. id, Ajustes.CambiarPoder)
end

return Herramientas
