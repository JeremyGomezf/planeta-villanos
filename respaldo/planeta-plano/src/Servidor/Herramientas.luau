-- Los poderes de cada jugador van en la barra de herramientas de Roblox. La
-- furia aparece al final, solo cuando está lista.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Poderes = require(ReplicatedStorage:WaitForChild("Compartido"):WaitForChild("Poderes"))

local ids = {}
for id in Poderes do
	table.insert(ids, id)
end
table.sort(ids, function(a, b)
	return Poderes[a].Orden < Poderes[b].Orden
end)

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

local Herramientas = {}

function Herramientas.Dar(jugador: Player, personaje: Model)
	local mochila = jugador:WaitForChild("Backpack")
	for _, id in ids do
		crear(Poderes[id].Nombre, id, mochila)
	end

	local furia: Tool? = nil
	personaje:GetAttributeChangedSignal("Furia"):Connect(function()
		local lista = personaje:GetAttribute("Furia") >= 100
		if lista and not furia then
			furia = crear("Furia", "Furia", mochila)
		elseif not lista and furia then
			furia:Destroy()
			furia = nil
		end
	end)
end

return Herramientas
