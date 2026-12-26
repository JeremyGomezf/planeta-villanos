-- Golpear, bloquear, esquivar y escapar. Sirve para jugadores y para personajes
-- controlados por el juego. "momento" es la hora del servidor en que el jugador
-- pulsó el botón: así la conexión no cambia el ritmo de los golpes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Armas = require(Compartido:WaitForChild("Armas"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Ataque = require(script.Parent.Ataque)
local Avisos = require(script.Parent.Avisos)
local Combatiente = require(script.Parent.Combatiente)
local Dano = require(script.Parent.Dano)
local Derribo = require(script.Parent.Derribo)
local Rompible = require(script.Parent.Rompible)

type Combatiente = Combatiente.Combatiente

local TOLERANCIA = 0.05 -- margen por variaciones de la conexión
local CERCA = 40 -- a los que estén más lejos ni se les mira si el golpe les dio

local Golpes = {}

local function puedeAtacar(c: Combatiente): boolean
	return Estado.Libre(c.Modelo)
		and not c.Modelo:GetAttribute("Bloqueando")
		and not Estado.Activo(c.Modelo, "OcupadoHasta")
end

-- "numero" solo lo tienen los de los personajes del juego (ver Ataque).
local function conectar(
	c: Combatiente,
	vista: Ataque.Vista,
	direccion: Vector3,
	combo: number,
	tipo: string,
	numero: number?
)
	local golpe, arma = Armas.Golpe(c.Modelo), Armas.De(c.Modelo)
	local remate = if combo == 4 then Ajustes.Remate[tipo] else nil
	local bloqueado = false
	local desde = if numero then Zonas.Puno(c.Modelo, direccion) else vista.Desde
	local caja, altura = Armas.Caja(c.Modelo, combo, tipo)

	local function golpear(objetivo: Combatiente)
		local resultado
		if remate then
			local sube = remate.Arriba
			if remate.Rebote and not Zonas.EnElAire(objetivo.Raiz.Position) then
				sube = remate.Rebote
			end
			resultado = Dano.Golpear(c, objetivo, {
				Dano = golpe.Dano[combo],
				Origen = vista.Desde,
				Derribo = remate.Derribo,
				Empuje = direccion * remate.Lejos + Esfera.Arriba(objetivo.Raiz.Position) * sube,
				RompeGuardia = remate.RompeGuardia or (arma ~= nil and arma.RompeGuardia),
				PegaEnSuelo = remate.PegaEnSuelo,
				Fuerte = true,
			})
		else
			resultado = Dano.Golpear(c, objetivo, {
				Dano = golpe.Dano[combo],
				Origen = vista.Desde,
				Aturdir = golpe.Aturdir,
				Empuje = direccion * golpe.Empuje,
			})
		end
		if resultado == "Bloqueado" and not bloqueado then
			bloqueado = true
			c.SiguienteGolpe += golpe.PausaPorBloqueo
			c.Modelo:SetAttribute("Listo_Golpe", c.SiguienteGolpe)
		end
	end

	if numero then
		Ataque.Abrir(numero, 0, golpear)
		for _, rival in Combatiente.Rivales(c, CERCA) do
			Ataque.Revisar(numero, rival, function(raiz, recorte)
				return Zonas.EnCaja(desde, direccion, caja, altura, -recorte, raiz)
			end)
		end
	else
		for _, objetivo in Dano.EnCaja(c, vista, direccion, caja, altura) do
			golpear(objetivo)
		end
	end
	if remate and c.Jugador then
		-- Lo que tenga delante y también lo que esté pisando.
		local delante = vista.Desde + direccion * 3.5
		Rompible.Golpear(delante - Esfera.Arriba(delante), 5, vista.Desde)
	end
	if tipo == "Abajo" then
		local lugar = vista.Desde + direccion * 3
		local suelo = workspace:Raycast(lugar, Esfera.Arriba(lugar) * -14, Estado.SoloMapa())
		if suelo then
			Avisos.Efecto("Crater", { Posicion = suelo.Position, Radio = 6 })
		end
	end
end

-- "desde" es dónde estaba al golpear, para saber si iba por el aire.
function Golpes.Golpear(c: Combatiente, direccion: Vector3, tipo: string, momento: number, desde: Vector3): boolean
	local golpe = Armas.Golpe(c.Modelo)
	if not puedeAtacar(c) or momento < c.SiguienteGolpe - TOLERANCIA then
		return false
	end

	c.Combo = if momento - c.UltimoGolpe > golpe.TiempoCombo then 1 else c.Combo % 4 + 1
	c.UltimoGolpe = momento
	c.SiguienteGolpe = momento + (if c.Combo == 4 then golpe.Pausa else golpe.Intervalo)
	c.SiguienteBloqueo = momento + Ajustes.Bloqueo.Espera
	if c.Combo ~= 4 or not Ajustes.Remate[tipo] or (tipo == "Abajo" and not Zonas.EnElAire(desde)) then
		tipo = "Normal"
	end
	Combatiente.Exponer(c)
	local combo = c.Combo
	local numero = if c.Jugador then nil else Ataque.Numerar()
	Avisos.Efecto("Golpe", {
		Personaje = c.Modelo,
		Combo = combo,
		Tipo = tipo,
		Direccion = direccion,
		Numero = numero,
	})
	Ataque.Preparar(c, momento + golpe.Preparacion, function(vista)
		conectar(c, vista, direccion, combo, tipo, numero)
	end)
	return true
end

function Golpes.Bloquear(c: Combatiente, activo: boolean)
	if activo and (not puedeAtacar(c) or Estado.Ahora() < c.SiguienteBloqueo) then
		return
	end
	c.Modelo:SetAttribute("Bloqueando", activo)
end

function Golpes.Esquivar(c: Combatiente, tipo: string, direccion: Vector3, momento: number)
	local esquive = Ajustes.Esquive[tipo]
	if not esquive or not puedeAtacar(c) then
		return
	end
	local nombre = "Listo_" .. esquive.Grupo
	if momento < (c.Modelo:GetAttribute(nombre) or 0) - TOLERANCIA then
		return
	end
	c.Modelo:SetAttribute(nombre, momento + esquive.Enfriamiento * Estado.Ventaja(c.Modelo, "Esquive"))
	if tipo == "Frente" then
		c.ImpulsoHasta = momento + esquive.Duracion + 0.2
	end
	Avisos.Efecto("Esquive", { Personaje = c.Modelo, Tipo = tipo, Direccion = direccion })
end

-- El golpe con que termina el esquive hacia el frente. Abre el combo.
function Golpes.Embestir(c: Combatiente, vista: Ataque.Vista, direccion: Vector3, momento: number)
	if momento > c.ImpulsoHasta or not puedeAtacar(c) then
		return
	end
	local esquive = Ajustes.Esquive.Frente
	c.ImpulsoHasta = 0
	c.SiguienteGolpe = momento + Ajustes.Golpe.Intervalo
	Combatiente.Exponer(c)
	Avisos.Efecto("Golpe", { Personaje = c.Modelo, Combo = 1, Tipo = "Normal", Direccion = direccion })
	for _, objetivo in Dano.EnCaja(c, vista, direccion, Ajustes.Golpe.Caja, 0) do
		Dano.Golpear(c, objetivo, {
			Dano = esquive.Dano,
			Origen = vista.Desde,
			Aturdir = esquive.Aturdir,
			Empuje = direccion * Ajustes.Golpe.Empuje,
		})
	end
end

function Golpes.Escapar(c: Combatiente, direccion: Vector3)
	if not c.Derribado or not Combatiente.Vivo(c) or (c.Modelo:GetAttribute("Escape") or 0) < 100 then
		return
	end
	c.Modelo:SetAttribute("Escape", 0)
	Derribo.Levantar(c, Ajustes.Escape.Intocable)
	Avisos.Efecto("Escape", { Personaje = c.Modelo, Direccion = direccion })
end

return Golpes
