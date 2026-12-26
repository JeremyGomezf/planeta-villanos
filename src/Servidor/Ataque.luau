-- El momento en que un ataque conecta. El servidor ve a cada jugador con unos 0.3 segundos
-- de retraso, así que no decide solo:
--   Cuando ataca un jugador, su pantalla dice desde dónde pegó y a quién le dio, y aquí se
--   comprueba con un margen.
--   Cuando ataca un personaje del juego, cada jugador dice si le dio: así puede esquivar lo
--   que ve. A quien no conteste se le mira donde estaba en ese momento.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Estado = require(ReplicatedStorage:WaitForChild("Compartido"):WaitForChild("Estado"))
local Combatiente = require(script.Parent.Combatiente)

type Combatiente = Combatiente.Combatiente

-- Lo que vio quien ataca. Los personajes del juego ven lo mismo que el servidor.
export type Vista = { Desde: Vector3, Margen: number, Vistos: { [Model]: boolean }? }

local MARGEN = 10 -- studs que un enemigo pudo moverse durante el retraso
local ESPERA = 0.6 -- si la pantalla no responde en este tiempo, el ataque se pierde
local REVISAR = 0.45 -- segundos para contestar si le dio; para entonces ya se ve dónde estaba
local RECORTE = 2 -- studs que se le perdonan a quien no contestó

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

-- Los ataques de los personajes del juego, por número. El número viaja en el aviso que los
-- dibuja y vuelve en la respuesta de cada jugador (ver Cliente/Defensa).
type Abierto = { Golpear: (Combatiente) -> (), Tocados: { [Combatiente]: boolean } }
local abiertos: { [number]: Abierto } = {}
local cuenta = 0

function Ataque.Numerar(): number
	cuenta += 1
	return cuenta
end

-- Desde ahora y por esos segundos puede alcanzar a alguien, una vez a cada uno.
function Ataque.Abrir(numero: number, segundos: number, golpear: (Combatiente) -> ())
	abiertos[numero] = { Golpear = golpear, Tocados = {} }
	task.delay(segundos + ESPERA, function()
		abiertos[numero] = nil
	end)
end

function Ataque.Recibir(c: Combatiente, numero: number)
	local abierto = abiertos[numero]
	if abierto and not abierto.Tocados[c] then
		abierto.Tocados[c] = true
		abierto.Golpear(c)
	end
end

-- Mira si alcanzó a uno. A los jugadores, después de darles tiempo de contestar. "alcanza"
-- recibe el centro de su cuerpo y cuánto recortar el alcance.
function Ataque.Revisar(numero: number, rival: Combatiente, alcanza: (BasePart, number) -> boolean)
	task.delay(if rival.Jugador then REVISAR else 0, function()
		if Combatiente.Vivo(rival) and alcanza(rival.Raiz, if rival.Jugador then RECORTE else 0) then
			Ataque.Recibir(rival, numero)
		end
	end)
end

return Ataque
