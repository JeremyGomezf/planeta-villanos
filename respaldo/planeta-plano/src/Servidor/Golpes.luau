-- Golpear, bloquear, esquivar y escapar. Sirve para jugadores y para personajes
-- controlados por el juego. "momento" es la hora del servidor en que el jugador
-- pulsó el botón: así la conexión no cambia el ritmo de los golpes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Ataque = require(script.Parent.Ataque)
local Avisos = require(script.Parent.Avisos)
local Combatiente = require(script.Parent.Combatiente)
local Dano = require(script.Parent.Dano)
local Derribo = require(script.Parent.Derribo)

type Combatiente = Combatiente.Combatiente

local TOLERANCIA = 0.05 -- margen por variaciones de la conexión

local Golpes = {}

local function puedeAtacar(c: Combatiente): boolean
	return Estado.Libre(c.Modelo)
		and not c.Modelo:GetAttribute("Bloqueando")
		and not Estado.Activo(c.Modelo, "OcupadoHasta")
end

local function conectar(c: Combatiente, vista: Ataque.Vista, direccion: Vector3, combo: number, tipo: string)
	local golpe = Ajustes.Golpe
	local remate = if combo == 4 then Ajustes.Remate[tipo] else nil
	local bloqueado = false
	local caja, altura = golpe.Caja, 0
	if tipo == "Abajo" then
		caja, altura = golpe.CajaAbajo, golpe.AlturaAbajo
	end

	for _, objetivo in Dano.EnCaja(c, vista, direccion, caja, altura) do
		local resultado
		if remate then
			local arriba = remate.Arriba
			if remate.Rebote and not Zonas.EnElAire(objetivo.Raiz.Position) then
				arriba = remate.Rebote
			end
			resultado = Dano.Golpear(c, objetivo, {
				Dano = golpe.Dano[combo],
				Origen = vista.Desde,
				Derribo = remate.Derribo,
				Empuje = direccion * remate.Lejos + Vector3.yAxis * arriba,
				RompeGuardia = remate.RompeGuardia,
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
		bloqueado = bloqueado or resultado == "Bloqueado"
	end

	if bloqueado then
		c.SiguienteGolpe += golpe.PausaPorBloqueo
		c.Modelo:SetAttribute("Listo_Golpe", c.SiguienteGolpe)
	end
	if tipo == "Abajo" then
		local suelo = workspace:Raycast(vista.Desde + direccion * 3, Vector3.new(0, -14, 0), Estado.SoloMapa())
		if suelo then
			Avisos.Efecto("Crater", { Posicion = suelo.Position, Radio = 6 })
		end
	end
end

-- "desde" es dónde estaba al golpear, para saber si iba por el aire.
function Golpes.Golpear(c: Combatiente, direccion: Vector3, tipo: string, momento: number, desde: Vector3): boolean
	local golpe = Ajustes.Golpe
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
	Avisos.Efecto("Golpe", { Personaje = c.Modelo, Combo = c.Combo, Tipo = tipo, Direccion = direccion })

	local combo = c.Combo
	Ataque.Preparar(c, momento + golpe.Preparacion, function(vista)
		conectar(c, vista, direccion, combo, tipo)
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
	c.Modelo:SetAttribute(nombre, momento + esquive.Enfriamiento)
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
	if not c.Derribado or not Combatiente.Vivo(c) or Estado.Activo(c.Modelo, "Listo_Escape") then
		return
	end
	c.Modelo:SetAttribute("Listo_Escape", Estado.Ahora() + Ajustes.Escape.Enfriamiento)
	Derribo.Levantar(c, Ajustes.Escape.Intocable)
	Avisos.Efecto("Escape", { Personaje = c.Modelo, Direccion = direccion })
end

return Golpes
