-- A quién alcanza un ataque y qué le pasa. Todo el daño del juego pasa por aquí.
local Debris = game:GetService("Debris")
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
local Derribo = require(script.Parent.Derribo)

type Combatiente = Combatiente.Combatiente

local RECUPERARSE = 6 -- segundos sin recibir golpes para recobrar el aguante

export type Golpe = {
	Dano: number,
	Origen: Vector3, -- de dónde viene: la guardia solo cubre el frente
	Aturdir: number?,
	Derribo: number?,
	Empuje: Vector3?,
	Dura: number?, -- cuántos segundos lo empuja, si no es solo un golpe
	RompeGuardia: boolean?,
	PegaEnSuelo: boolean?, -- también alcanza a los derribados
	Fuerte: boolean?, -- con efecto grande
}

local Dano = {}

-- De los que están en la zona, los que también vio quien ataca.
local function confirmar(zona: { Model }, vista: Ataque.Vista): { Combatiente }
	local lista = {}
	for _, modelo in zona do
		local otro = Combatiente.Obtener(modelo)
		if otro and (not vista.Vistos or vista.Vistos[modelo]) then
			table.insert(lista, otro)
		end
	end
	return lista
end

function Dano.EnCaja(
	c: Combatiente,
	vista: Ataque.Vista,
	direccion: Vector3,
	caja: Vector3,
	altura: number
): { Combatiente }
	return confirmar(Zonas.Caja(c.Modelo, vista.Desde, direccion, caja, altura, vista.Margen), vista)
end

function Dano.EnLinea(c: Combatiente, vista: Ataque.Vista, puntos: { Vector3 }, radio: number): { Combatiente }
	return confirmar(Zonas.Linea(c.Modelo, puntos, radio, vista.Margen), vista)
end

-- Con una restricción y no cambiando la velocidad, porque cada jugador simula
-- su propio personaje y el servidor no puede moverlo directamente.
function Dano.Empujar(c: Combatiente, velocidad: Vector3, segundos: number)
	local ancla = Instance.new("Attachment")
	ancla.Name = "Empuje"
	local empuje = Instance.new("LinearVelocity")
	empuje.Attachment0 = ancla
	empuje.RelativeTo = Enum.ActuatorRelativeTo.World
	empuje.MaxForce = c.Masa * 2500
	empuje.VectorVelocity = velocidad
	empuje.Parent = ancla
	ancla.Parent = c.Raiz
	Debris:AddItem(ancla, segundos)
end

local function cubreLaGuardia(objetivo: Combatiente, origen: Vector3): boolean
	local hacia = Esfera.Hacia(objetivo.Raiz.Position, origen)
	return hacia.Magnitude < 0.1 or objetivo.Raiz.CFrame.LookVector:Dot(hacia.Unit) > 0
end

-- Se le acaba el aguante: se corta lo que hacía y queda aturdido.
function Dano.Quebrar(c: Combatiente, segundos: number)
	Combatiente.Interrumpir(c)
	Combatiente.Poner(c, "AturdidoHasta", segundos)
	c.Resiste = c.Aguante
	Avisos.Efecto("Quebrado", { Personaje = c.Modelo, Segundos = segundos })
	if c.Modelo:GetAttribute("Firme") and not c.Gigante then
		c.Modelo:SetAttribute("Firme", false)
		task.delay(segundos, c.Modelo.SetAttribute, c.Modelo, "Firme", true)
	end
end

-- Los grandes no se inmutan con cada golpe: van gastando aguante. Dice si este lo aguantó. A un
-- jugador con coraza solo se le cae.
local function aguanta(c: Combatiente, dano: number): boolean
	if not c.Modelo:GetAttribute("Firme") then
		return false
	end
	if not Estado.Activo(c.Modelo, "AturdidoHasta") then
		c.Resiste -= dano
		if c.Resiste <= 0 and c.Jugador then
			c.Modelo:SetAttribute("Firme", false)
		elseif c.Resiste <= 0 then
			Dano.Quebrar(c, c.Quiebre)
		end
	end
	return true
end

function Dano.Golpear(atacante: Combatiente, objetivo: Combatiente, ataque: Golpe): "Dado" | "Bloqueado" | "Nada"
	if
		not Combatiente.Vivo(objetivo)
		or not Combatiente.SonRivales(atacante, objetivo)
		or Estado.Activo(objetivo.Modelo, "IntocableHasta")
		or (objetivo.Derribado and not ataque.PegaEnSuelo)
	then
		return "Nada"
	end

	local bloqueando = objetivo.Modelo:GetAttribute("Bloqueando")
	if bloqueando and cubreLaGuardia(objetivo, ataque.Origen) then
		local arma = Armas.De(objetivo.Modelo)
		if not ataque.RompeGuardia or (arma and arma.Aguanta) then
			Avisos.Efecto("Bloqueado", { Objetivo = objetivo.Modelo, Origen = ataque.Origen })
			return "Bloqueado"
		end
		Avisos.Efecto("GuardiaRota", { Objetivo = objetivo.Modelo })
	end

	local vidaAntes = objetivo.Humanoide.Health
	local ahora = Estado.Ahora()
	local culpable = atacante.Dueno or atacante
	if ahora - objetivo.MomentoAtacado > RECUPERARSE then
		objetivo.Resiste = objetivo.Aguante
	end
	objetivo.UltimoAtacante = culpable
	objetivo.MomentoAtacado = ahora
	if culpable.Jugador then
		objetivo.Atacantes[culpable.Jugador] = ahora
	end
	objetivo.Humanoide:TakeDamage(ataque.Dano * Combatiente.Fuerza(atacante))
	local hecho = vidaAntes - objetivo.Humanoide.Health
	Combatiente.SumarFuria(culpable, hecho * Ajustes.Furia.PorDano)
	Combatiente.SumarFuria(objetivo, hecho * Ajustes.Furia.PorRecibir)
	Combatiente.SumarEscape(culpable, hecho * Ajustes.Escape.PorDano)
	Combatiente.SumarEscape(objetivo, hecho * Ajustes.Escape.PorRecibir)

	if not aguanta(objetivo, hecho) then
		if ataque.Derribo then
			Derribo.Tumbar(objetivo, ataque.Derribo)
		elseif ataque.Aturdir then
			Combatiente.Interrumpir(objetivo)
			Combatiente.Poner(objetivo, "AturdidoHasta", ataque.Aturdir)
		end
		if ataque.Empuje then
			Dano.Empujar(objetivo, ataque.Empuje, ataque.Dura or (if ataque.Derribo then 0.16 else 0.12))
		end
	end

	Avisos.Efecto("Impacto", {
		Atacante = atacante.Modelo,
		Objetivo = objetivo.Modelo,
		Fuerte = ataque.Fuerte == true,
	})
	return "Dado"
end

return Dano
