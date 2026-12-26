-- Tumbar a un personaje: sus articulaciones se sueltan y cae con física.
-- Los personajes de Roblox ya traen los límites de cada articulación.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Combatiente = require(script.Parent.Combatiente)

local Derribo = {}

function Derribo.Soltar(modelo: Model, suelto: boolean)
	for _, articulacion in modelo:GetDescendants() do
		if articulacion:IsA("AnimationConstraint") and articulacion.Name ~= "Root" then
			articulacion.Enabled = not suelto
		end
	end
end

function Derribo.Tumbar(c: Combatiente.Combatiente, segundos: number)
	Combatiente.Interrumpir(c)
	Combatiente.Poner(c, "DerribadoHasta", segundos)
	if c.Derribado then
		return
	end
	c.Derribado = true
	c.Humanoide.PlatformStand = true
	Derribo.Soltar(c.Modelo, true)

	task.spawn(function()
		while c.Derribado do
			local falta = c.Modelo:GetAttribute("DerribadoHasta") - Estado.Ahora()
			if falta <= 0 then
				Derribo.Levantar(c, Ajustes.Proteccion.Levantarse)
				return
			end
			task.wait(falta)
		end
	end)
end

function Derribo.Levantar(c: Combatiente.Combatiente, intocable: number)
	if not c.Derribado then
		return
	end
	c.Derribado = false
	c.Modelo:SetAttribute("DerribadoHasta", 0)
	c.Modelo:SetAttribute("AturdidoHasta", 0)
	if not Combatiente.Vivo(c) then
		return
	end
	Combatiente.Poner(c, "IntocableHasta", intocable)
	Derribo.Soltar(c.Modelo, false)
	c.Humanoide.PlatformStand = false
	-- Los jugadores mueven a su propio personaje, así que ellos se levantan solos.
	if not c.Jugador then
		c.Humanoide:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
end

return Derribo
