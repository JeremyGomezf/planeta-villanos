-- Lo que queda en el suelo hasta que alguien pasa a recogerlo: los frascos y las armas.
local Players = game:GetService("Players")

local Compartido = game:GetService("ReplicatedStorage"):WaitForChild("Compartido")
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Avisos = require(script.Parent.Avisos)
local Combatiente = require(script.Parent.Combatiente)

local DURA = 60 -- segundos que se queda ahí
local ALCANCE = 4.5 -- a qué distancia del cuerpo se recoge

local Botin = {}

-- "tomar" lo recibe quien pase por encima y dice si se lo quedó.
function Botin.Dejar(objeto: BasePart, suelo: Vector3, color: Color3, tomar: (Player) -> boolean)
	objeto.Anchored = true
	local brillo = Instance.new("PointLight")
	brillo.Color = color
	brillo.Range = 7
	brillo.Parent = objeto
	objeto.Parent = workspace
	Avisos.Efecto("Frasco", { Posicion = suelo })

	local centro = suelo + Esfera.Arriba(suelo) * 2.5
	local function alguienLoToma(): boolean
		for _, jugador in Players:GetPlayers() do
			local c = Combatiente.Obtener(jugador.Character)
			if c and (c.Raiz.Position - centro).Magnitude < ALCANCE and Combatiente.Vivo(c) and tomar(jugador) then
				return true
			end
		end
		return false
	end
	task.spawn(function()
		local fin = os.clock() + DURA
		repeat
			task.wait(0.15)
			if alguienLoToma() then
				Avisos.Efecto("Frasco", { Posicion = suelo })
				break
			end
		until os.clock() > fin
		objeto:Destroy()
	end)
end

return Botin
