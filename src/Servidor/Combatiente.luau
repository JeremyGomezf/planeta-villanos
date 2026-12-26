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
	Equipo: string,
	EnPaz: boolean, -- un jugador en la ciudad segura (ver Bandos)
	Fuerza: number, -- multiplica su daño
	Masa: number,
	Aguante: number, -- daño que recibe sin inmutarse; cero si cualquier golpe lo corta
	Resiste: number, -- el aguante que le queda
	Quiebre: number, -- segundos que queda aturdido al acabársele
	Gigante: boolean, -- nada lo tumba ni lo empuja
	Combo: number,
	UltimoGolpe: number,
	SiguienteGolpe: number,
	SiguienteBloqueo: number,
	ImpulsoHasta: number, -- puede conectar el golpe del esquive frontal
	Interrupciones: number, -- sube cuando le cortan un ataque
	Pendiente: { Hora: number, Intentar: (any) -> () }?, -- ver Ataque
	Vuelta: { Poder: any, Lugar: Vector3, Hasta: number }?, -- a dónde regresa si repite un poder
	Derribado: boolean,
	UltimoAtacante: Combatiente?,
	MomentoAtacado: number,
	Atacantes: { [Player]: number }, -- cuándo le pegó por última vez cada jugador
	Listas: { [any]: number }, -- cuándo puede repetir cada una de sus técnicas
}

export type Opciones = {
	Equipo: string,
	Jugador: Player?,
	Dueno: Combatiente?,
	Fuerza: number?,
	Aguante: number?,
	Quiebre: number?,
	Gigante: boolean?,
}

local ATRIBUTOS = {
	AturdidoHasta = 0,
	DerribadoHasta = 0,
	IntocableHasta = 0,
	OcupadoHasta = 0,
	DesatadoHasta = 0,
	Bloqueando = false,
	Furia = 0,
	Escape = 100,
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
		Equipo = opciones.Equipo,
		EnPaz = false,
		Fuerza = opciones.Fuerza or 1,
		Masa = raiz.AssemblyMass,
		Aguante = opciones.Aguante or 0,
		Resiste = opciones.Aguante or 0,
		Quiebre = opciones.Quiebre or 0,
		Gigante = opciones.Gigante == true,
		Combo = 0,
		UltimoGolpe = 0,
		SiguienteGolpe = 0,
		SiguienteBloqueo = 0,
		ImpulsoHasta = 0,
		Interrupciones = 0,
		Pendiente = nil,
		Vuelta = nil,
		Derribado = false,
		UltimoAtacante = nil,
		MomentoAtacado = 0,
		Atacantes = {},
		Listas = {},
	}
	for nombre, valor in ATRIBUTOS do
		modelo:SetAttribute(nombre, valor)
	end
	modelo:SetAttribute("Firme", c.Aguante > 0) -- mientras lo esté, los golpes no lo mueven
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

-- Sirve también cuando ya se está yendo del juego y su personaje no está en el mundo.
function Combatiente.DeJugador(jugador: Player): Combatiente?
	for _, c in todos do
		if c.Jugador == jugador then
			return c
		end
	end
	return nil
end

-- Con él cambian los que invocó.
function Combatiente.CambiarEquipo(c: Combatiente, equipo: string)
	for _, otro in todos do
		if otro == c or otro.Dueno == c then
			otro.Equipo = equipo
			otro.Modelo:SetAttribute("Equipo", equipo)
		end
	end
end

-- Si se pueden hacer daño. En la ciudad segura no se lo hacen los jugadores ni los que invocaron.
function Combatiente.SonRivales(a: Combatiente, b: Combatiente): boolean
	return a.Equipo ~= b.Equipo and not ((a.Dueno or a).EnPaz and (b.Dueno or b).EnPaz)
end

-- Los rivales vivos, todos o solo los que estén a cierta distancia. Lo usa quien los busca a
-- cada rato: descarta a los suyos sin mirarlos.
function Combatiente.Rivales(c: Combatiente, radio: number?): { Combatiente }
	local lista = {}
	for _, otro in todos do
		if
			Combatiente.SonRivales(c, otro)
			and Combatiente.Vivo(otro)
			and (not radio or (otro.Raiz.Position - c.Raiz.Position).Magnitude < radio)
		then
			table.insert(lista, otro)
		end
	end
	return lista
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

function Combatiente.SumarEscape(c: Combatiente, cantidad: number)
	if c.Jugador then
		c.Modelo:SetAttribute("Escape", math.min((c.Modelo:GetAttribute("Escape") or 0) + cantidad, 100))
	end
end

-- Quien ataca pierde la protección de recién aparecido o recién levantado.
function Combatiente.Exponer(c: Combatiente)
	c.Modelo:SetAttribute("IntocableHasta", 0)
end

function Combatiente.Fuerza(c: Combatiente): number
	local furia = if Estado.Activo(c.Modelo, "DesatadoHasta") then Ajustes.Furia.Fuerza else 1
	return c.Fuerza * furia * Estado.Ventaja(c.Modelo, "Dano")
end

return Combatiente
