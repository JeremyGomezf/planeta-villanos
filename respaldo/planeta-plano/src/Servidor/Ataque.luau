-- El momento en que un ataque conecta. El servidor ve a cada jugador con unos
-- 0.3 segundos de retraso, así que la pantalla de quien ataca dice desde dónde
-- pegó y a quién le dio, y aquí se comprueba con un margen.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Estado = require(ReplicatedStorage:WaitForChild("Compartido"):WaitForChild("Estado"))
local Combatiente = require(script.Parent.Combatiente)

type Combatiente = Combatiente.Combatiente

-- Lo que vio quien ataca. Los personajes del juego ven lo mismo que el servidor.
export type Vista = { Desde: Vector3, Margen: number, Vistos: { [Model]: boolean }? }

local MARGEN = 10 -- studs que un enemigo pudo moverse durante el retraso
local ESPERA = 0.6 -- si la pantalla no responde en este tiempo, el ataque se pierde

local Ataque = {}

function Ataque.VistaPropia(c: Combatiente): Vista
	return { Desde = c.Raiz.Position, Margen = 0 }
end

function Ataque.VistaDeJugador(desde: Vector3, vistos: { [Model]: boolean }): Vista
	return { Desde = desde, Margen = MARGEN, Vistos = vistos }
end

-- Deja un ataque listo para conectar a cierta hora. Se cancela si lo interrumpen.
function Ataque.Preparar(c: Combatiente, hora: number, resolver: (Vista) -> ())
	local marca = c.Interrupciones
	local function intentar(vista: Vista)
		if c.Interrupciones == marca and Combatiente.Vivo(c) then
			resolver(vista)
		end
	end
	if c.Jugador then
		c.Pendiente = { Hora = hora, Intentar = intentar }
	else
		task.delay(math.max(hora - Estado.Ahora(), 0), function()
			intentar(Ataque.VistaPropia(c))
		end)
	end
end

function Ataque.Conectar(c: Combatiente, vista: Vista)
	local pendiente = c.Pendiente
	c.Pendiente = nil
	local ahora = Estado.Ahora()
	if pendiente and ahora < pendiente.Hora + ESPERA then
		task.delay(math.max(pendiente.Hora - ahora, 0), pendiente.Intentar, vista)
	end
end

return Ataque
