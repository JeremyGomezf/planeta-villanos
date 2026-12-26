-- Mientras un poder se recarga, su casilla en la barra de Roblox muestra los
-- segundos que faltan en lugar del nombre.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Estado = require(Compartido:WaitForChild("Estado"))
local Poderes = require(Compartido:WaitForChild("Poderes"))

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
				herramienta.Name = if falta > 0 then tostring(falta) else poder.Nombre
			end
		end
	end
	task.wait(0.1)
end
