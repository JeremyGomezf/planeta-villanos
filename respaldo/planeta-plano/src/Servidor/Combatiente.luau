-- El registro de todos los que pelean: jugadores, muñecos, enemigos y aliados.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Estado = require(Compartido:WaitForChild("Estado"))

export type Combatiente = {
	Modelo: Model,
	Humanoide: Humanoid,
	Raiz: BasePart,
	Jugador: Player?,
	Dueno: Combatiente?, -- quien lo invocó
	Fuerza: number, -- multiplica su daño
	Masa: number,
	Combo: number,
	UltimoGolpe: number,
	SiguienteGolpe: number,
	SiguienteBloqueo: number,
	ImpulsoHasta: number, -- puede conectar el golpe del esquive frontal
	Interrupciones: number, -- sube cuando le cortan un ataque
	Pendiente: { Hora: number, Intentar: (any) -> () }?, -- ver Ataque
	Derribado: boolean,
	UltimoAtacante: Combatiente?,
	MomentoAtacado: number,
}

export type Opciones = { Equipo: string, Jugador: Player?, Dueno: Combatiente?, Fuerza: number? }

local ATRIBUTOS = {
	AturdidoHasta = 0,
	DerribadoHasta = 0,
	IntocableHasta = 0,
	OcupadoHasta = 0,
	DesatadoHasta = 0,
	Bloqueando = false,
	Furia = 0,
}

local todos: { [Model]: Combatiente } = {}

local Combatiente = {}

function Combatiente.Registrar(modelo: Model, opciones: Opciones): Combatiente?
	local humanoide = modelo:WaitForChild("Humanoid", 10) :: Humanoid?
	local raiz = modelo:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not humanoide or not raiz then
		return nil
	end
	local c: Combatiente = {
		Modelo = modelo,
		Humanoide = humanoide,
		Raiz = raiz,
		Jugador = opciones.Jugador,
		Dueno = opciones.Dueno,
		Fuerza = opciones.Fuerza or 1,
		Masa = raiz.AssemblyMass,
		Combo = 0,
		UltimoGolpe = 0,
		SiguienteGolpe = 0,
		SiguienteBloqueo = 0,
		ImpulsoHasta = 0,
		Interrupciones = 0,
		Pendiente = nil,
		Derribado = false,
		UltimoAtacante = nil,
		MomentoAtacado = 0,
	}
	for nombre, valor in ATRIBUTOS do
		modelo:SetAttribute(nombre, valor)
	end
	modelo:SetAttribute("Equipo", opciones.Equipo)
	todos[modelo] = c
	modelo.Destroying:Once(function()
		todos[modelo] = nil
	end)
	CollectionService:AddTag(modelo, Estado.ETIQUETA)
	return c
end

function Combatiente.Obtener(modelo: Model?): Combatiente?
	return if modelo then todos[modelo] else nil
end

function Combatiente.Vivo(c: Combatiente): boolean
	return Estado.Vivo(c.Modelo) ~= nil
end

-- Activa un estado por unos segundos, sin acortar el que ya tenía.
function Combatiente.Poner(c: Combatiente, nombre: string, segundos: number)
	local hasta = Estado.Ahora() + segundos
	if hasta > (c.Modelo:GetAttribute(nombre) or 0) then
		c.Modelo:SetAttribute(nombre, hasta)
	end
end

-- Corta su combo y el ataque que estaba preparando, y baja su guardia.
function Combatiente.Interrumpir(c: Combatiente)
	c.Interrupciones += 1
	c.Combo = 0
	c.ImpulsoHasta = 0
	c.Modelo:SetAttribute("Bloqueando", false)
	c.Modelo:SetAttribute("OcupadoHasta", 0)
end

function Combatiente.SumarFuria(c: Combatiente, cantidad: number)
	if Estado.Activo(c.Modelo, "DesatadoHasta") then
		return
	end
	c.Modelo:SetAttribute("Furia", math.min((c.Modelo:GetAttribute("Furia") or 0) + cantidad, 100))
end

-- Quien ataca pierde la protección de recién aparecido o recién levantado.
function Combatiente.Exponer(c: Combatiente)
	c.Modelo:SetAttribute("IntocableHasta", 0)
end

function Combatiente.Fuerza(c: Combatiente): number
	return if Estado.Activo(c.Modelo, "DesatadoHasta") then c.Fuerza * Ajustes.Furia.Fuerza else c.Fuerza
end

return Combatiente
