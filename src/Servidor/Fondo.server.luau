-- Quien se cuele por debajo del suelo vuelve a aparecer, como cuando en un mapa plano
-- se cae al vacío.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))

local FONDO = -150 -- la cueva más honda llega a -100

-- Se mira dos veces seguidas: al aparecer, Roblox los deja ahí abajo un instante.
local hundidos: { [Model]: boolean? } = {}
while true do
	local antes = hundidos
	hundidos = {}
	for _, modelo in CollectionService:GetTagged(Estado.ETIQUETA) do
		local humanoide, raiz = Estado.Vivo(modelo)
		if humanoide and raiz and Esfera.Altura(raiz.Position) < FONDO then
			hundidos[modelo] = true
			if antes[modelo] then
				humanoide.Health = 0
			end
		end
	end
	task.wait(1)
end
