-- Mientras un poder se recarga, su casilla en la barra de Roblox muestra los segundos que faltan
-- en lugar del nombre. La de la furia, cuánto lleva. En pantallas táctiles lo dicen los botones.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Estado = require(Compartido:WaitForChild("Estado"))
local Poderes = require(Compartido:WaitForChild("Poderes"))
local Cosas = require(script.Parent:WaitForChild("Cosas"))
local Tactil = require(script.Parent:WaitForChild("Tactil"))

local jugador = Players.LocalPlayer

while true do
	local personaje = jugador.Character
	local mochila = jugador:FindFirstChildOfClass("Backpack")
	if personaje and mochila then
		for _, herramienta in mochila:GetChildren() do
			local id = herramienta:GetAttribute("Accion")
			local poder = Poderes[id]
			if poder then
				local falta = math.ceil((personaje:GetAttribute("Listo_" .. id) or 0) - Estado.Ahora())
				herramienta.Name = if poder.Vuelve and Estado.Activo(personaje, "VuelveHasta")
					then "Volver"
					elseif falta > 0 then tostring(falta)
					else poder.Nombre
				Tactil.Rotular("Poder" .. poder.Orden, herramienta.Name)
			elseif id == "Furia" then
				local lleva = math.floor(personaje:GetAttribute("Furia") or 0)
				herramienta.Name = if lleva < 100 then lleva .. " %" else "Furia"
				Tactil.Rotular("Furia", herramienta.Name, lleva >= 100)
			end
		end
		local mano, siguiente = Cosas.Mirar()
		local cosa = mano or siguiente
		Tactil.Rotular("Cosa", cosa and cosa.Name, mano ~= nil)
	end
	task.wait(0.1)
end
