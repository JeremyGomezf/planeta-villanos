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
local Avisos = require(script.Parent.Avisos)
local Combatiente = require(script.Parent.Combatiente)
local Objetos = require(script.Parent.Objetos)

type Combatiente = Combatiente.Combatiente

local VIDA = 100 -- la de un jugador sin sueros
local DURA = 60 -- segundos que un frasco se queda en el suelo
local ALCANCE = 4.5 -- a qué distancia del cuerpo se recoge
local RUEDO = 8 -- a qué distancia del jefe caen los que deja
local GRANDE = 1.6 -- en el suelo se ven más grandes que en la mano, para que no pasen de largo

local ids = {}
for id in Sueros do
	table.insert(ids, id)
end
table.sort(ids)

-- Los que lleva cada jugador sin beber. No se pierden al morir.
local llevan: { [Player]: { [string]: boolean } } = {}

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

-- Lleva uno de cada tipo como mucho. Dice si se lo quedó.
function Frascos.Dar(jugador: Player, id: string): boolean
	local suyos = llevan[jugador]
	if not suyos or suyos[id] then
		return false
	end
	suyos[id] = true
	crear(jugador, id)
	return true
end

local function recoger(lugar: Vector3, id: string, yaTomaron: { [Player]: boolean }): boolean
	for _, jugador in Players:GetPlayers() do
		local c = Combatiente.Obtener(jugador.Character)
		if
			c
			and not yaTomaron[jugador]
			and (c.Raiz.Position - lugar).Magnitude < ALCANCE
			and Combatiente.Vivo(c)
			and Frascos.Dar(jugador, id)
		then
			yaTomaron[jugador] = true
			return true
		end
	end
	return false
end

-- Deja un frasco en el suelo. De un mismo reparto, cada jugador toma uno solo.
function Frascos.Soltar(id: string, cerca: Vector3, yaTomaron: { [Player]: boolean }?)
	local suelo = Zonas.Suelo(cerca, 20)
	if not suelo then
		return
	end
	local arriba = Esfera.Arriba(suelo)
	local frasco = Objetos.Frasco(Sueros[id].Color, GRANDE)
	frasco.Name = "Frasco"
	frasco.Anchored = true
	frasco:PivotTo(Esfera.Marco(suelo + arriba * frasco.Size.X / 2) * Objetos.PARADO)
	local brillo = Instance.new("PointLight")
	brillo.Color = Sueros[id].Color
	brillo.Range = 7
	brillo.Parent = frasco
	frasco.Parent = workspace
	Avisos.Efecto("Frasco", { Posicion = suelo })
	task.spawn(function()
		local fin = os.clock() + DURA
		repeat
			task.wait(0.15)
		until recoger(suelo + arriba * 2.5, id, yaTomaron or {}) or os.clock() > fin
		if os.clock() <= fin then
			Avisos.Efecto("Frasco", { Posicion = suelo })
		end
		frasco:Destroy()
	end)
end

function Frascos.AlAzar(): string
	return ids[math.random(#ids)]
end

-- Uno por persona en ruedo, para que no los tape el cuerpo del jefe, y sin repetir tipo
-- hasta que salgan todos.
function Frascos.Repartir(centro: Vector3, cuantos: number)
	local yaTomaron = {}
	local salteado, giro = math.random(#ids), math.random() * 2 * math.pi
	for i = 1, cuantos do
		local marco = Esfera.Marco(centro) * CFrame.Angles(0, giro + 2 * math.pi * i / cuantos, 0)
		local lugar = (marco * CFrame.new(0, 0, RUEDO)).Position
		if Zonas.HayPared(centro, lugar) then
			lugar = centro
		end
		Frascos.Soltar(ids[(salteado + i) % #ids + 1], lugar, yaTomaron)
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

-- Bebe el que tiene en la mano.
function Frascos.Beber(c: Combatiente)
	local jugador = c.Jugador
	local frasco = c.Modelo:FindFirstChildOfClass("Tool")
	local id = frasco and frasco:GetAttribute("Suero")
	if
		not jugador
		or not frasco
		or not id
		or not Estado.Libre(c.Modelo)
		or c.Modelo:GetAttribute("Bloqueando")
		or Estado.Activo(c.Modelo, "OcupadoHasta")
	then
		return
	end
	Combatiente.Poner(c, "OcupadoHasta", Ajustes.Suero.Trago)
	Avisos.Efecto("Beber", { Personaje = c.Modelo })
	local marca = c.Interrupciones
	task.wait(Ajustes.Suero.Trago)
	if c.Interrupciones ~= marca or not Combatiente.Vivo(c) or frasco.Parent ~= c.Modelo then
		return
	end
	frasco:Destroy()
	if llevan[jugador] then
		llevan[jugador][id] = nil
	end
	jugador:SetAttribute("Suero", id)
	aplicar(c, id)
end

-- Al reaparecer conserva el suero que bebió y los frascos que llevaba.
function Frascos.AlAparecer(jugador: Player, c: Combatiente)
	llevan[jugador] = llevan[jugador] or {}
	for _, id in ids do
		if llevan[jugador][id] then
			crear(jugador, id)
		end
	end
	local bebido = jugador:GetAttribute("Suero")
	if bebido then
		aplicar(c, bebido)
	end
end

Players.PlayerRemoving:Connect(function(jugador)
	llevan[jugador] = nil
end)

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
