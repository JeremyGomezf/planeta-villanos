-- Las piezas con que se arman los poderes. Cada una recibe quién lo lanza, los
-- números del poder, el punto al que apuntó y lo que vio al lanzarlo (ver Ataque).
-- Las que no están aquí son las mismas de los enemigos (ver Formas).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Poderes = require(Compartido:WaitForChild("Poderes"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Ataque = require(script.Parent.Ataque)
local Avisos = require(script.Parent.Avisos)
local Combatiente = require(script.Parent.Combatiente)
local Dano = require(script.Parent.Dano)
local Enemigos = require(script.Parent.Enemigos)
local Formas = require(script.Parent.Formas)
local IA = require(script.Parent.IA)
local Perfiles = require(script.Parent.Perfiles)
local Personajes = require(script.Parent.Personajes)
local Rompible = require(script.Parent.Rompible)

type Combatiente = Combatiente.Combatiente

local Pieza = {}

-- Una línea que alcanza a todos hasta la primera pared.
function Pieza.Rayo(c: Combatiente, poder: Poderes.Poder, objetivo: Vector3, vista: Ataque.Vista)
	local origen, final = Zonas.Rayo(vista.Desde, objetivo, poder.Alcance)
	local direccion = (final - origen).Unit

	Avisos.Efecto("Rayo", {
		Personaje = c.Modelo,
		Desde = origen,
		Hasta = final,
		Color = poder.Color,
	})
	Rompible.Golpear(final, 5, origen)
	for _, enemigo in Dano.EnLinea(c, vista, { origen, final }, poder.Radio) do
		local arriba = Esfera.Arriba(enemigo.Raiz.Position)
		Dano.Golpear(c, enemigo, {
			Dano = poder.Dano,
			Origen = origen,
			Derribo = poder.Derribo,
			Empuje = Esfera.Plano(direccion, arriba) * poder.Lejos + arriba * poder.Arriba,
			RompeGuardia = poder.RompeGuardia,
			Fuerte = true,
		})
	end
end

local function atraer(c: Combatiente, centro: Vector3, velocidad: number): Attachment
	local ancla = Instance.new("Attachment")
	ancla.Name = "Atraccion"
	local iman = Instance.new("AlignPosition")
	iman.Mode = Enum.PositionAlignmentMode.OneAttachment
	iman.Attachment0 = ancla
	iman.Position = centro
	iman.MaxVelocity = velocidad
	iman.Responsiveness = 40
	iman.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	-- Sin fuerza hacia arriba de su cuerpo: arrastra por el suelo, no levanta.
	iman.ForceRelativeTo = Enum.ActuatorRelativeTo.Attachment0
	iman.MaxAxesForce = Vector3.new(c.Masa * 2500, 0, c.Masa * 2500)
	iman.Parent = ancla
	ancla.Parent = c.Raiz
	return ancla
end

-- Una zona que dura un tiempo, atrae a los enemigos y los daña por pulsos.
function Pieza.Area(c: Combatiente, poder: Poderes.Poder, objetivo: Vector3, vista: Ataque.Vista)
	local origen = vista.Desde
	local separacion = objetivo - origen
	if separacion.Magnitude > poder.Alcance then
		separacion = separacion.Unit * poder.Alcance
	end
	local centro = origen + separacion
	-- No se puede lanzar a través de una pared.
	local pared = workspace:Raycast(origen, separacion, Estado.SoloMapa())
	if pared then
		centro = pared.Position + pared.Normal
	end
	local suelo = Zonas.Suelo(centro, 60)
	if suelo then
		centro = suelo + Esfera.Arriba(suelo) * 3
	end

	Avisos.Efecto("Area", { Centro = centro, Radio = poder.Radio, Duracion = poder.Duracion })
	local propia = Ataque.VistaPropia(c)
	local atraidos: { [Combatiente]: Attachment } = {}
	local fin = os.clock() + poder.Duracion
	while os.clock() < fin do
		local dentro: { [Combatiente]: boolean } = {}
		for _, enemigo in Dano.EnLinea(c, propia, { centro }, poder.Radio) do
			local resultado = Dano.Golpear(c, enemigo, {
				Dano = poder.Dano,
				Origen = centro,
				Aturdir = poder.Aturdir,
				PegaEnSuelo = true,
			})
			if resultado ~= "Nada" and not enemigo.Modelo:GetAttribute("Firme") then
				dentro[enemigo] = true
				atraidos[enemigo] = atraidos[enemigo] or atraer(enemigo, centro, poder.Atraccion)
			end
		end
		for enemigo, ancla in atraidos do
			if not dentro[enemigo] then
				ancla:Destroy()
				atraidos[enemigo] = nil
			end
		end
		task.wait(poder.Intervalo)
	end
	for _, ancla in atraidos do
		ancla:Destroy()
	end
end

-- Un avance que atraviesa enemigos. Cada jugador mueve a su propio personaje
-- (ver Cliente/Movimiento); aquí se comprueba a quién cruzó en el camino.
function Pieza.Impulso(c: Combatiente, poder: Poderes.Poder, objetivo: Vector3, vista: Ataque.Vista)
	local origen = vista.Desde
	local camino = Zonas.Avance(origen, objetivo, poder.Alcance)
	local final = camino[#camino]
	if poder.Vuelve and c.Jugador and not c.Vuelta then
		local hasta = Estado.Ahora() + poder.Vuelve
		c.Vuelta = { Poder = poder, Lugar = origen, Hasta = hasta }
		c.Modelo:SetAttribute("VuelveHasta", hasta)
	else
		c.Vuelta = nil
		c.Modelo:SetAttribute("VuelveHasta", 0)
	end
	Avisos.Efecto("Impulso", { Personaje = c.Modelo, Desde = origen, Hasta = final })
	if not c.Jugador and (final - origen).Magnitude > 0.1 then
		c.Raiz.CFrame = Esfera.Marco(final, origen - final)
	end
	for _, enemigo in Dano.EnLinea(c, vista, camino, poder.Radio) do
		Dano.Golpear(c, enemigo, {
			Dano = poder.Dano,
			Origen = final, -- llega por la espalda, así que pasa la guardia
			Aturdir = poder.Aturdir,
			Fuerte = true,
		})
	end
end

-- Aliados que pelean un rato a su lado. "Quienes" son enemigos de alguna tierra, con sus propios
-- ataques; sin eso, son muñecos del color del poder.
function Pieza.Invocacion(c: Combatiente, poder: Poderes.Poder)
	local quienes: { string } = poder.Quienes or {}
	for i = 1, if poder.Quienes then #quienes else poder.Cantidad do
		local miembro = if poder.Quienes then Enemigos[quienes[i]] else nil
		local diseno: Personajes.Diseno = if miembro
			then miembro.Diseno
			else {
				Nombre = poder.Nombre,
				Color = poder.Color,
				Vida = poder.Vida,
				Velocidad = 22,
				Equipo = c.Equipo,
			}
		local lado = if i == 3 then 0 elseif i % 2 == 1 then -1 else 1
		local lugar = c.Raiz.CFrame * CFrame.new(lado * 5, 0.5, if i == 3 then 5 else 1)
		local suelo = Zonas.Suelo(lugar.Position, 10)
		if suelo then
			local alto = Personajes.Altura(diseno) + 0.5
			lugar = Esfera.Marco(suelo + Esfera.Arriba(suelo) * alto, lugar.LookVector)
		end
		local aliado = Personajes.Crear(diseno, lugar)
		if aliado then
			aliado.Dueno, aliado.Fuerza = c, poder.Fuerza
			aliado.Humanoide.MaxHealth, aliado.Humanoide.Health = poder.Vida, poder.Vida
			Combatiente.CambiarEquipo(aliado, c.Equipo)
			Avisos.Efecto("Aparicion", { Posicion = lugar.Position })
			local forma: IA.Comportamiento = if miembro
				then table.clone(miembro.Forma :: IA.Comportamiento)
				else { Descanso = 0.8, Bloquea = 0 }
			forma.Radio, forma.Correa = 45, nil
			forma.Centro = function()
				return c.Raiz.Position
			end
			IA.Pelear(aliado, forma)
			task.spawn(function()
				local fin = os.clock() + poder.Duracion
				while os.clock() < fin and Combatiente.Vivo(aliado) and Combatiente.Vivo(c) do
					task.wait(0.2)
				end
				Avisos.Efecto("Aparicion", { Posicion = aliado.Raiz.Position })
				aliado.Modelo:Destroy()
			end)
		end
	end
end

-- Armar el primer muñeco tarda: que ya esté cuando alguien lo invoque.
task.spawn(Personajes.Altura, { Color = Poderes.GuardiaDeHueso.Color } :: any)

-- Aguanta golpes sin que lo muevan, hasta que se le acabe o se la rompan.
function Pieza.Coraza(c: Combatiente, poder: Poderes.Poder)
	c.Aguante, c.Resiste = poder.Aguante, poder.Aguante
	c.Modelo:SetAttribute("Firme", true)
	Avisos.Efecto("Coraza", { Personaje = c.Modelo, Color = poder.Color, Segundos = poder.Duracion })
	task.delay(poder.Duracion, c.Modelo.SetAttribute, c.Modelo, "Firme", false)
end

-- Las de los enemigos, desde donde el jugador vio que estaba.
local function comoEllos(c: Combatiente, poder: Poderes.Poder, objetivo: Vector3, vista: Ataque.Vista)
	local desde, hasta = vista.Desde, objetivo
	local lejos = hasta - desde
	if poder.Alcance > 0 and lejos.Magnitude > poder.Alcance then
		hasta = desde + lejos.Unit * poder.Alcance
	end
	local arriba = Esfera.Arriba(desde)
	local hacia = Esfera.Plano(lejos, arriba)
	Formas[poder.Pieza](c, poder, {
		Desde = desde,
		Hacia = if hacia.Magnitude > 0.5 then hacia.Unit else Esfera.Frente(c.Raiz.CFrame, arriba),
		Hasta = hasta,
	})
end

local Piezas = {}

function Piezas.Lanzar(c: Combatiente, id: string, objetivo: Vector3, momento: number)
	local poder = Poderes[id]
	local vuelta = c.Vuelta
	local regresa = vuelta ~= nil and vuelta.Poder == poder and momento < vuelta.Hasta
	if
		not poder
		or (c.Jugador and Perfiles.De(c.Jugador).Barra[poder.Orden] ~= id)
		or not Estado.Libre(c.Modelo)
		or c.Modelo:GetAttribute("Bloqueando")
		or Estado.Activo(c.Modelo, "OcupadoHasta")
		or (Estado.Activo(c.Modelo, "Listo_" .. id) and not regresa)
	then
		return
	end
	if vuelta and regresa then
		objetivo = vuelta.Lugar
	else
		c.Vuelta = nil
		local desatado = Estado.Activo(c.Modelo, "DesatadoHasta")
		local espera = poder.Enfriamiento * (if desatado then Ajustes.Furia.Enfriamiento else 1)
		c.Modelo:SetAttribute("Listo_" .. id, momento + espera)
	end
	c.Modelo:SetAttribute("OcupadoHasta", momento + poder.Preparacion + poder.Recuperacion)
	Combatiente.Exponer(c)
	Avisos.Efecto("Carga", { Personaje = c.Modelo, Poder = id })

	Ataque.Preparar(c, momento + poder.Preparacion, function(vista)
		(Pieza[poder.Pieza] or comoEllos)(c, poder, objetivo, vista)
	end)
end

function Piezas.Desatar(c: Combatiente, centro: Vector3)
	local furia = Ajustes.Furia
	if (c.Modelo:GetAttribute("Furia") or 0) < 100 or not Estado.Libre(c.Modelo) then
		return
	end
	c.Modelo:SetAttribute("Furia", 0)
	c.Modelo:SetAttribute("Bloqueando", false)
	Combatiente.Poner(c, "DesatadoHasta", furia.Duracion)
	Combatiente.Poner(c, "IntocableHasta", 1)
	c.Humanoide.Health = math.min(c.Humanoide.Health + furia.Cura, c.Humanoide.MaxHealth)
	Avisos.Efecto("Furia", { Personaje = c.Modelo, Duracion = furia.Duracion })
	Rompible.Golpear(centro, furia.Radio * 0.7, centro)
	for _, enemigo in Dano.EnLinea(c, Ataque.VistaPropia(c), { centro }, furia.Radio) do
		local afuera = Esfera.Hacia(centro, enemigo.Raiz.Position)
		local direccion = if afuera.Magnitude > 0.1 then afuera.Unit else c.Raiz.CFrame.LookVector
		Dano.Golpear(c, enemigo, {
			Dano = furia.Dano,
			Origen = centro,
			Derribo = furia.Derribo,
			Empuje = direccion * 45 + Esfera.Arriba(enemigo.Raiz.Position) * 26,
			RompeGuardia = true,
			PegaEnSuelo = true,
			Fuerte = true,
		})
	end
end

return Piezas
