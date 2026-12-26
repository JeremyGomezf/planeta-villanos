-- Junto a la bandera del bando en el que ya estás, el botón dice que lo dejas.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local jugador = Players.LocalPlayer

local function poner(aviso: ProximityPrompt)
	local suya = jugador.Team ~= nil and jugador.Team.Name == aviso.ObjectText
	aviso.ActionText = if suya then "Dejar" else "Unirse"
end

CollectionService:GetInstanceAddedSignal("Bandera"):Connect(poner)
jugador:GetPropertyChangedSignal("Team"):Connect(function()
	for _, aviso in CollectionService:GetTagged("Bandera") do
		poner(aviso)
	end
end)
for _, aviso in CollectionService:GetTagged("Bandera") do
	poner(aviso)
end
