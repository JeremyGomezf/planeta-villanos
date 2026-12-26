-- Los frascos de suero: los que quedan en el suelo, los que cada jugador lleva en su barra
-- y lo que pasa al beberlos. Lo que hace cada suero está en Compartido/Sueros.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Sueros = require(Compartido:WaitForChild("Sueros"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Botin = require(script.Parent.Botin)
local Combatiente = require(script.Parent.Combatiente)
local Objetos = require(script.Parent.Objetos)
local Perfiles = require(script.Parent.Perfiles)

type Combatiente = Combatiente.Combatiente

local VIDA = 100 -- la de un jugador sin sueros
local RUEDO = 8 -- lo menos que se alejan del jefe los que deja
local GRANDE = 1.6 -- en el suelo se ven más grandes que en la mano, para que no pasen de largo

local ids = {}
for id in Sueros do
	table.insert(ids, id)
end
table.sort(ids)

local Frascos = {}

local function crear(jugador: Player, id: string)
	local suero = Sueros[id]
	local frasco = Instance.new("Tool")
	frasco.Name = suero.Nombre
	frasco.ToolTip = suero.Resumen
	frasco.CanBeDropped = false
	frasco.Grip = CFrame.new(0, 0, -0.1) * Objetos.PARADO:Inverse()
	frasco:SetAttribute("Suero", id)
	local vidrio = Objetos.Frasco(suero.Color)
	vidrio.Name = "Handle"
	vidrio.Parent = frasco
	frasco.Parent = jugador:WaitForChild("Backpack")
end

-- Lleva uno de cada tipo como mucho y no los pierde al morir. Dice si se lo quedó.
function Frascos.Dar(jugador: Player, id: string): boolean
	local suyos = Perfiles.De(jugador).Frascos
	if suyos[id] then
		return false
	end
	suyos[id] = true
	crear(jugador, id)
	return true
end

-- Se lo entrega a alguien. Dice si lo tenía.
function Frascos.Quitar(jugador: Player, id: string): boolean
	local suyos = Perfiles.De(jugador).Frascos
	if not suyos[id] then
		return false
	end
	suyos[id] = nil
	for _, lugar in { jugador:FindFirstChildOfClass("Backpack"), jugador.Character } do
		for _, cosa in lugar:GetChildren() do
			if cosa:GetAttribute("Suero") == id then
				cosa:Destroy()
			end
		end
	end
	return true
end

local function dejar(id: string, cerca: Vector3, tomar: (Player) -> boolean)
	local suelo = Zonas.Suelo(cerca, 20)
	if not suelo then
		return
	end
	local frasco = Objetos.Frasco(Sueros[id].Color, GRANDE)
	frasco.Name = "Frasco"
	frasco:PivotTo(Esfera.Marco(suelo + Esfera.Arriba(suelo) * frasco.Size.X / 2) * Objetos.PARADO)
	Botin.Dejar(frasco, suelo, Sueros[id].Color, tomar)
end

-- Deja un frasco en el suelo, para cualquiera o solo para quienes se diga.
function Frascos.Soltar(id: string, cerca: Vector3, para: ((Player) -> boolean)?)
	dejar(id, cerca, function(jugador)
		return (not para or para(jugador)) and Frascos.Dar(jugador, id)
	end)
end

function Frascos.AlAzar(): string
	return ids[math.random(#ids)]
end

-- Uno por persona en ruedo, para que no los tape el cuerpo del jefe, y sin repetir tipo
-- hasta que salgan todos. Cada jugador toma uno solo.
function Frascos.Repartir(centro: Vector3, cuantos: number, ruedo: number)
	local yaTomaron = {}
	local salteado, giro = math.random(#ids), math.random() * 2 * math.pi
	for i = 1, cuantos do
		local marco = Esfera.Marco(centro) * CFrame.Angles(0, giro + 2 * math.pi * i / cuantos, 0)
		local lugar = (marco * CFrame.new(0, 0, math.max(ruedo, RUEDO))).Position
		if Zonas.HayPared(centro, lugar) then
			lugar = centro
		end
		local id = ids[(salteado + i) % #ids + 1]
		dejar(id, lugar, function(jugador)
			if yaTomaron[jugador] or not Frascos.Dar(jugador, id) then
				return false
			end
			yaTomaron[jugador] = true
			return true
		end)
	end
end

local function ensanchar(humanoide: Humanoid, medida: string, cuanto: number)
	local valor = humanoide:FindFirstChild(medida)
	if valor and valor:IsA("NumberValue") then
		local normal = valor:GetAttribute("Normal") or valor.Value
		valor:SetAttribute("Normal", normal)
		valor.Value = normal * cuanto
	end
end

local function aplicar(c: Combatiente, id: string)
	local suero, humanoide = Sueros[id], c.Humanoide
	c.Modelo:SetAttribute("Suero", id)
	local parte = humanoide.Health / humanoide.MaxHealth
	humanoide.MaxHealth = VIDA * (suero.Vida or 1)
	humanoide.Health = parte * humanoide.MaxHealth
	ensanchar(humanoide, "BodyWidthScale", suero.Ancho or 1)
	ensanchar(humanoide, "BodyDepthScale", suero.Fondo or 1)
end

function Frascos.Beber(c: Combatiente, frasco: Tool)
	local jugador, id = c.Jugador, frasco:GetAttribute("Suero")
	if jugador and id then
		local perfil = Perfiles.De(jugador)
		perfil.Frascos[id] = nil
		perfil.Suero = id
		frasco:Destroy()
		aplicar(c, id)
	end
end

-- Al reaparecer conserva el suero que bebió y los frascos que llevaba.
function Frascos.AlAparecer(jugador: Player, c: Combatiente)
	local perfil = Perfiles.De(jugador)
	for _, id in ids do
		if perfil.Frascos[id] then
			crear(jugador, id)
		end
	end
	if perfil.Suero then
		aplicar(c, perfil.Suero)
	end
end

-- La cura de los sueros que la tienen.
task.spawn(function()
	while true do
		local segundos = task.wait(0.5)
		for _, jugador in Players:GetPlayers() do
			local c = Combatiente.Obtener(jugador.Character)
			local suero = c and Sueros[c.Modelo:GetAttribute("Suero") or ""]
			if c and suero and suero.Cura and Combatiente.Vivo(c) then
				local enCalma = Estado.Ahora() - c.MomentoAtacado > Ajustes.Suero.Calma
				local cura = if enCalma then suero.CuraEnCalma or suero.Cura else suero.Cura
				c.Humanoide.Health = math.min(c.Humanoide.Health + cura * segundos, c.Humanoide.MaxHealth)
			end
		end
	end
end)

return Frascos
