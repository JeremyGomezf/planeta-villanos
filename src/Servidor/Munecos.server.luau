-- Muñecos de práctica: uno en cada parte de Workspace.Mapa.PuntosMuneco.
-- El atributo "Tipo" de la parte elige qué hace: Quieto, Bloquea, Camina o Pelea.
local Combatiente = require(script.Parent.Combatiente)
local Compartido = game:GetService("ReplicatedStorage"):WaitForChild("Compartido")
local Cuerpo = require(Compartido:WaitForChild("Cuerpo"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Golpes = require(script.Parent.Golpes)
local IA = require(script.Parent.IA)
local Personajes = require(script.Parent.Personajes)

type Combatiente = Combatiente.Combatiente

local REAPARECER = 3
local CURARSE = 5 -- segundos sin recibir daño para volver a la vida completa

local COLOR = Color3.fromRGB(126, 116, 102)

local TIPOS = {
	Quieto = { Nombre = "Muñeco", Velocidad = 16 },
	Bloquea = { Nombre = "Muñeco", Velocidad = 16 },
	Camina = { Nombre = "Muñeco", Velocidad = 10 },
	Pelea = { Nombre = "Rival", Velocidad = 18 },
}

local hacer = {}

-- Vuelve a su lugar cuando lo dejan en paz.
function hacer.Quieto(c: Combatiente, punto: BasePart)
	while Combatiente.Vivo(c) do
		local lejos = Esfera.Hacia(c.Raiz.Position, punto.Position)
		if lejos.Magnitude > 3 and Estado.Ahora() - c.MomentoAtacado > CURARSE then
			Cuerpo.De(c.Modelo).Destino = punto.Position
		end
		task.wait(0.5)
	end
end

function hacer.Bloquea(c: Combatiente, punto: BasePart)
	task.spawn(hacer.Quieto, c, punto)
	while Combatiente.Vivo(c) do
		if not c.Modelo:GetAttribute("Bloqueando") then
			Golpes.Bloquear(c, true)
		end
		task.wait(0.2)
	end
end

function hacer.Camina(c: Combatiente, punto: BasePart)
	local cuerpo = Cuerpo.De(c.Modelo)
	local lado = 1
	while Combatiente.Vivo(c) do
		cuerpo.Destino = (punto.CFrame * CFrame.new(12 * lado, 0, 0)).Position
		local limite = os.clock() + 8 -- por si algo le estorba
		while cuerpo.Destino and os.clock() < limite do
			task.wait(0.1)
		end
		lado = -lado
	end
end

function hacer.Pelea(c: Combatiente, punto: BasePart)
	IA.Pelear(c, {
		Radio = 30,
		Descanso = 2,
		Bloquea = 0.4,
		Centro = function()
			return punto.Position
		end,
	})
end

local function curar(c: Combatiente)
	while Combatiente.Vivo(c) do
		if Estado.Ahora() - c.MomentoAtacado > CURARSE then
			c.Humanoide.Health = c.Humanoide.MaxHealth
		end
		task.wait(1)
	end
end

local function mantener(punto: BasePart)
	local tipo = punto:GetAttribute("Tipo")
	local diseno = TIPOS[tipo]
	while punto.Parent do
		local c = Personajes.Crear({
			Nombre = diseno.Nombre,
			Color = COLOR,
			Velocidad = diseno.Velocidad,
			Vida = 100,
			Equipo = "Munecos",
		}, punto.CFrame * CFrame.new(0, 3, 0))
		if not c then
			return
		end
		task.spawn(hacer[tipo], c, punto)
		task.spawn(curar, c)
		c.Humanoide.Died:Wait()
		task.wait(REAPARECER)
		c.Modelo:Destroy()
	end
end

for _, punto in workspace:WaitForChild("Mapa"):WaitForChild("PuntosMuneco"):GetChildren() do
	task.spawn(mantener, punto)
end
