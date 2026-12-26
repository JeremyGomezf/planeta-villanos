-- Los frascos, las armas y las piedras de poder que lleva el jugador. En pantallas táctiles no
-- caben en la barra de Roblox, así que un botón los saca a la mano y los guarda. Tocándolo
-- seguido se pasa de uno a otro.
local Players = game:GetService("Players")

local TIPOS = { "Suero", "Arma", "Piedra" } -- salen en este orden
local SEGUIDO = 1.5 -- segundos: si tarda más en volver a tocarlo, es para guardar lo que sacó
local REPARTO = 3 -- lo que tarda en recibir todo lo suyo al aparecer

local jugador = Players.LocalPlayer
local conocidas: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local elegida: string? = nil -- la que saldría ahora: la última que sacó o la que acaba de ganar
local tocado = 0
local completo = os.clock() + REPARTO

local Cosas = {}

local function todas(): { Tool }
	local lleva: { Tool } = {}
	local orden: { [Tool]: string } = {}
	for _, lugar in { jugador.Character, jugador:FindFirstChildOfClass("Backpack") } :: { Instance } do
		for _, cosa in lugar:GetChildren() do
			for puesto, tipo in TIPOS do
				if cosa:GetAttribute(tipo) then
					orden[cosa :: Tool] = puesto .. cosa.Name
					table.insert(lleva, cosa :: Tool)
				end
			end
		end
	end
	table.sort(lleva, function(a, b)
		return orden[a] < orden[b]
	end)
	return lleva
end

-- La que tiene en la mano y la que sigue; o, si no tiene ninguna, la que sacaría.
function Cosas.Mirar(): (Tool?, Tool?)
	local lleva = todas()
	for _, cosa in lleva do
		if not conocidas[cosa] then
			conocidas[cosa] = true
			elegida = if os.clock() > completo then cosa.Name else elegida
		end
	end
	local sacaria = lleva[1]
	for puesto, cosa in lleva do
		if cosa.Parent == jugador.Character then
			return cosa, lleva[puesto + 1]
		elseif cosa.Name == elegida then
			sacaria = cosa
		end
	end
	return nil, sacaria
end

function Cosas.Sacar()
	local humanoide = jugador.Character and jugador.Character:FindFirstChildOfClass("Humanoid")
	if not humanoide then
		return
	end
	local mano, siguiente = Cosas.Mirar()
	local seguido = os.clock() - tocado < SEGUIDO
	tocado = os.clock()
	if siguiente and (seguido or not mano) then
		elegida = siguiente.Name
		humanoide:EquipTool(siguiente)
	else
		elegida = if seguido then nil else elegida -- dio la vuelta: la próxima es la primera
		humanoide:UnequipTools()
	end
end

jugador.CharacterAdded:Connect(function()
	completo = os.clock() + REPARTO
end)

return Cosas
