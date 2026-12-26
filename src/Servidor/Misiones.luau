-- Lo que piden quienes están junto a la fogata de la Isla de Llegada (ver Llegada) y lo que dan a
-- cambio. Se cumplen en cualquier momento y el premio llega solo; hablar con ellos sirve para
-- empezar una, saber cuánto falta y por dónde queda.
--
-- La Doctora y el Cazarrecompensas quieren lo contrario para la misma gente: cumplirle a uno le
-- cierra la puerta al otro, y el elegido sigue ayudando después.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Estado = require(Compartido:WaitForChild("Estado"))
local Planeta = require(Compartido:WaitForChild("Planeta"))
local Avisos = require(script.Parent.Avisos)
local Combatiente = require(script.Parent.Combatiente)
local Enemigos = require(script.Parent.Enemigos)
local Frascos = require(script.Parent.Frascos)
local Herramientas = require(script.Parent.Herramientas)
local Perfiles = require(script.Parent.Perfiles)
local Territorios = require(script.Parent.Territorios)

type Combatiente = Combatiente.Combatiente

export type Mision = {
	Nombre: string,
	Pide: { string },
	Falta: string, -- "%d" es lo que falta o, si cuenta lo que lleva, lo que lleva
	Gracias: string, -- lo dice en el chat al cumplirla
	Luego: string, -- a partir de entonces
	Senala: string?, -- la tierra de la que habla
	-- Lo que pide, una de estas cosas:
	Vence: { string }?, -- a cuántos de estos
	Continentes: boolean?, -- cuántos continentes hay que pisar
	Trae: string?, -- qué suero hay que llevarle
	Cuantos: number?,
	-- Lo que da:
	Suero: string?,
	Arma: boolean?, -- una que no tenga
	Siempre: string?, -- un suero que vuelve a dar cada tanto a quien le cumplió
	Cierra: string?, -- quién deja de hablarle
	Cerrada: string?, -- lo que dice este cuando fue el otro
}

local MEMORIA = 15 -- segundos desde el último golpe para que le cuente a quien ayudó
local OTRO = 300 -- cada cuánto vuelven a dar un suero
local ORDEN = { "Fuerza", "Velocidad", "Regeneracion" }
local ARMAS = { "EscudoLuna", "Hacha", "Lanza" } -- el martillo solo lo deja Thor

local MISIONES: { [string]: Mision } = {
	Guardafaro = {
		Nombre = "Guardafaro",
		Vence = { "Cobrador", "Ladrillero", "Portero" },
		Cuantos = 8,
		Senala = "Ciudad Doble",
		Pide = {
			"Desde mi faro se veía una ciudad entera. Ahora es de la banda de El Casero.",
			"Cobran hasta por respirar. Túmbame a ocho y te doy algo que guardo. Queda por allá.",
		},
		Falta = "Te faltan %d. Es por allá.",
		Gracias = "Ocho menos. Ahí te va lo que tenía guardado.",
		Luego = "Desde que los corriste duermo mejor.",
		Suero = "Velocidad",
	},
	Cartografa = {
		Nombre = "Cartógrafa",
		Continentes = true,
		Cuantos = 6,
		Pide = {
			"Este planeta está hecho de pedazos de otros. No hay mapa que le dure.",
			"Pisa seis continentes y dime que son de verdad. Tengo un arma que no sé usar.",
		},
		Falta = "Llevas %d de seis.",
		Gracias = "¡Seis! Entonces existen. El arma es tuya.",
		Luego = "Si caminas siempre derecho vuelves aquí. Eso sí lo tengo anotado.",
		Arma = true,
	},
	Doctora = {
		Nombre = "Doctora",
		Trae = "Regeneracion",
		Senala = "Provincia en Cuarentena",
		Pide = {
			"Los que se tragó la brea en la Provincia en Cuarentena siguen siendo gente.",
			"Tráeme un suero de regeneración y pruebo a curarlos.",
		},
		Falta = "Sin el suero de regeneración no puedo hacer nada por ellos.",
		Gracias = "Con esto empiezo. Pasa por aquí cuando estés mal: a ti te curo gratis.",
		Luego = "Ya abrió los ojos el primero. Preguntó por ti.",
		Arma = true,
		Siempre = "Regeneracion",
		Cierra = "Cazarrecompensas",
		Cerrada = "Sé lo que les hiciste por dinero. No tengo nada para ti.",
	},
	Cazarrecompensas = {
		Nombre = "Cazarrecompensas",
		Vence = { "Tomado", "Latigo", "Charco" },
		Cuantos = 12,
		Senala = "Provincia en Cuarentena",
		Pide = {
			"La doctora quiere curar a los de la brea. A mí me pagan por que dejen de moverse.",
			"Doce y repartimos. Están en la Provincia en Cuarentena, por allá.",
		},
		Falta = "Faltan %d. Por allá.",
		Gracias = "Trato hecho. Toma tu parte, y pasa cuando quieras más.",
		Luego = "Cuando haya otro trabajo sucio, te aviso.",
		Arma = true,
		Siempre = "Fuerza",
		Cierra = "Doctora",
		Cerrada = "Te ablandaste con la doctora. Yo no trabajo con santos.",
	},
}

-- El Rey sin tierra no pide: cuenta quién queda por vencer y dónde está.
local REY = "Rey"
local FINAL = "Remendon"
local PRIMERO = {
	"Yo fui rey de una de estas tierras, hasta que la arrancaron y la cosieron aquí.",
	"Quien cose se esconde en El Núcleo, en la punta del mundo. No sale por cualquiera.",
	"Vence a los nueve que mandan y querrá verte la cara.",
}
local PISTAS = {
	Casero = "Con El Casero, no te quedes debajo de lo que tira.",
	Huesped = "El Huésped jala a los que se alejan. Pégate a él.",
	PieGrande = "Pie Grande arranca los árboles. Pelea en el claro.",
	Primero = "El Primero saca manos de la tierra: no dejes de moverte.",
	Montura = "Al Domador hay que bajarlo antes de su bestia.",
	Corrector = "El Corrector siempre ataca en línea recta.",
	Thor = "Cuando Thor levante la mano, corre.",
	Musgo = "A Lomo de Musgo no lo tumba nadie. Cánsalo.",
	Cuarzo = "Cuidado con la cola de esa bestia de cristales.",
}
local LISTO = "Ya no queda ninguno. En la cima de El Núcleo está clavada su aguja: arráncala. No vayas solo."
local ACABADO = {
	"Descosiste al sastre. Mi casa sigue en un planeta ajeno, pero ya nadie tira del hilo.",
	"No te doy una corona porque la mía está rota. Te doy las gracias.",
}

-- Los nombres con que aparecen los de cada lista, y dónde vive cada jefe.
local buscados: { [string]: { [string]: boolean } } = {}
for id, mision in MISIONES do
	buscados[id] = {}
	for _, quien in mision.Vence or {} do
		buscados[id][Enemigos[quien].Diseno.Nombre] = true
	end
end
local jefes: { { Quien: string, Tierra: string } } = {}
for tierra, territorio in Territorios do
	for _, datos in territorio.Regentes or {} do
		if datos[3] ~= FINAL then
			table.insert(jefes, { Quien = datos[3], Tierra = tierra })
		end
	end
end
table.sort(jefes, function(a, b)
	return a.Quien < b.Quien
end)

local Misiones = {}

-- Cuántos jefes le faltan por vencer. Quien los cosió solo pelea con quien venció a todos.
function Misiones.Faltan(jugador: Player): number
	local vencidos, faltan = Perfiles.De(jugador).Vencidos, 0
	for _, jefe in jefes do
		faltan += if vencidos[jefe.Quien] then 0 else 1
	end
	return faltan
end

local function darSuero(jugador: Player, primero: string?): boolean
	if primero and Frascos.Dar(jugador, primero) then
		return true
	end
	for _, id in ORDEN do
		if Frascos.Dar(jugador, id) then
			return true
		end
	end
	return false
end

local function terminar(jugador: Player, id: string)
	local mision, perfil = MISIONES[id], Perfiles.De(jugador)
	perfil.Misiones[id] = { Lista = true, Hora = os.time() }
	local dio = false
	if mision.Arma then
		for _, arma in ARMAS do
			dio = dio or Herramientas.DarArma(jugador, arma)
		end
	end
	if not dio then
		darSuero(jugador, mision.Suero)
	end
	Avisos.Decir(`{mision.Nombre}: {mision.Gracias}`, jugador)
	Perfiles.Guardar(jugador)
end

local function contar(jugador: Player, id: string, lleva: number)
	Perfiles.De(jugador).Misiones[id].Lleva = lleva
	if lleva >= MISIONES[id].Cuantos then
		terminar(jugador, id)
	end
end

-- La que está a medias, si nadie se la cerró.
local function laTiene(jugador: Player, id: string): any
	local suyas = Perfiles.De(jugador).Misiones
	local va, otra = suyas[id], suyas[MISIONES[id].Cierra or ""]
	return if va and not va.Lista and not (otra and otra.Lista) then va else nil
end

-- Cayó un personaje del juego: les cuenta a todos los que le pegaron hace poco.
function Misiones.Cayo(c: Combatiente)
	for jugador, cuando in c.Atacantes do
		if jugador.Parent and Estado.Ahora() - cuando < MEMORIA then
			for id, nombres in buscados do
				local va = nombres[c.Modelo.Name] and laTiene(jugador, id)
				if va then
					contar(jugador, id, va.Lleva + 1)
				end
			end
		end
	end
end

local function hablaElRey(jugador: Player): ({ string }, string?)
	local perfil = Perfiles.De(jugador)
	if perfil.Vencidos[FINAL] then
		return ACABADO
	elseif Misiones.Faltan(jugador) == 0 then
		return { LISTO }, "El Núcleo"
	elseif not perfil.Misiones[REY] then
		perfil.Misiones[REY] = { Lleva = 0 }
		return PRIMERO
	end
	-- Cada vez que le preguntan habla de otro.
	local quedan = {}
	for _, jefe in jefes do
		if not perfil.Vencidos[jefe.Quien] then
			table.insert(quedan, jefe)
		end
	end
	local va = perfil.Misiones[REY]
	va.Lleva += 1
	local jefe = quedan[(va.Lleva - 1) % #quedan + 1]
	local cuantos = if #quedan == 1 then "Te queda uno." else `Te quedan {#quedan}.`
	return { `{cuantos} Uno está en {jefe.Tierra}, por allá.`, PISTAS[jefe.Quien] }, jefe.Tierra
end

-- Lo que le contesta a ese jugador y, si le dice por dónde queda algo, qué tierra señala.
function Misiones.Hablar(jugador: Player, id: string): ({ string }, string?)
	if id == REY then
		return hablaElRey(jugador)
	end
	local mision, perfil = MISIONES[id], Perfiles.De(jugador)
	local va, otra = perfil.Misiones[id], mision.Cierra and perfil.Misiones[mision.Cierra]
	if otra and otra.Lista then
		return { mision.Cerrada :: string }
	elseif not va then
		perfil.Misiones[id] = { Lleva = 0 }
		return mision.Pide, mision.Senala
	elseif va.Lista then
		if mision.Siempre and os.time() - (va.Hora or 0) > OTRO and darSuero(jugador, mision.Siempre) then
			va.Hora = os.time()
		end
		return { mision.Luego }
	elseif mision.Trae and Frascos.Quitar(jugador, mision.Trae) then
		terminar(jugador, id)
		return { mision.Gracias }
	end
	local cuenta = if mision.Continentes then va.Lleva else (mision.Cuantos or 0) - va.Lleva
	return { (string.gsub(mision.Falta, "%%d", tostring(cuenta))) }, mision.Senala
end

function Misiones.Nombre(id: string): string
	return if id == REY then "Rey sin tierra" else MISIONES[id].Nombre
end

-- Los continentes que va pisando quien se lo prometió a la Cartógrafa.
task.spawn(function()
	while true do
		task.wait(2)
		for _, jugador in Players:GetPlayers() do
			local c = Combatiente.Obtener(jugador.Character)
			local va = c and laTiene(jugador, "Cartografa")
			if c and va then
				local aqui = c.Raiz.Position
				local tierra = Planeta.En(aqui)
				va.Vistos = va.Vistos or {}
				if
					not va.Vistos[tierra.Continente]
					and tierra.Continente ~= "Islas sueltas"
					and Planeta.Falta(tierra, aqui) < 0
				then
					va.Vistos[tierra.Continente] = true
					contar(jugador, "Cartografa", va.Lleva + 1)
				end
			end
		end
	end
end)

return Misiones
