-- Lee el estado de un personaje. El servidor lo guarda en atributos del modelo,
-- así que estas funciones sirven igual en el servidor y en el cliente.
-- Los que terminan en "Hasta" guardan la hora del servidor en que se acaban.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Ajustes = require(script.Parent.Ajustes)
local Sueros = require(script.Parent.Sueros)

local Estado = {}

Estado.ETIQUETA = "Combatiente"

local PRONTO = 0.4 -- si le queda menos que esto de protección, ya no cuenta

function Estado.Ahora(): number
	return workspace:GetServerTimeNow()
end

function Estado.Activo(modelo: Model, nombre: string): boolean
	return (modelo:GetAttribute(nombre) or 0) > workspace:GetServerTimeNow()
end

function Estado.Vivo(modelo: Model): (Humanoid?, BasePart?)
	local humanoide = modelo:FindFirstChildOfClass("Humanoid")
	local raiz = modelo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if humanoide and raiz and humanoide.Health > 0 and modelo:IsDescendantOf(workspace) then
		return humanoide, raiz
	end
	return nil, nil
end

-- Puede golpear, bloquear, esquivar o lanzar poderes.
function Estado.Libre(modelo: Model): boolean
	return Estado.Vivo(modelo) ~= nil
		and not Estado.Activo(modelo, "AturdidoHasta")
		and not Estado.Activo(modelo, "DerribadoHasta")
end

-- Si a alguien se le puede hacer algo ya: ni está en el suelo ni acaba de aparecer. Los
-- personajes del juego esperan a que sí, en vez de malgastar un ataque.
function Estado.Expuesto(modelo: Model): boolean
	return not Estado.Activo(modelo, "DerribadoHasta")
		and (modelo:GetAttribute("IntocableHasta") or 0) - Estado.Ahora() < PRONTO
end

-- Cuánto le cambian algo el suero que lleva y su bando: "Dano", "Velocidad", "Esquive" o "Vida".
function Estado.Ventaja(modelo: Model, que: string): number
	local suero = Sueros[modelo:GetAttribute("Suero") or ""] :: any
	local bando = Ajustes.Bandos[modelo:GetAttribute("Equipo") or ""]
	return (suero and suero[que] or 1) * (bando and bando[que] or 1)
end

-- Quienes comparten equipo no se hacen daño, y en la ciudad segura no se lo hacen los
-- jugadores. Cada uno empieza en su propio equipo (ver Servidor/Bandos).
function Estado.SonEnemigos(a: Model, b: Model): boolean
	return a ~= b
		and a:GetAttribute("Equipo") ~= b:GetAttribute("Equipo")
		and not (a:GetAttribute("EnPaz") and b:GetAttribute("EnPaz"))
end

-- El centro del cuerpo de cada enemigo vivo.
function Estado.Enemigos(modelo: Model): { BasePart }
	local lista = {}
	for _, otro in CollectionService:GetTagged(Estado.ETIQUETA) do
		if otro:IsA("Model") and Estado.SonEnemigos(modelo, otro) then
			local _, raiz = Estado.Vivo(otro)
			if raiz then
				table.insert(lista, raiz)
			end
		end
	end
	return lista
end

-- Para que un rayo choque solo con el mapa y no con los personajes. El agua no
-- cuenta, salvo al buscar dónde apoyar algo. Con muchos personajes cuesta armarlo,
-- así que se arma una vez por cuadro.
local filtros: { [boolean]: RaycastParams } = {}
RunService.Heartbeat:Connect(function()
	table.clear(filtros)
end)

function Estado.SoloMapa(conAgua: boolean?): RaycastParams
	local clave = conAgua == true
	if filtros[clave] then
		return filtros[clave]
	end
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Exclude
	filtro.FilterDescendantsInstances = CollectionService:GetTagged(Estado.ETIQUETA)
	filtro.RespectCanCollide = true
	filtro.IgnoreWater = not conAgua
	filtros[clave] = filtro
	return filtro
end

-- Velocidad al caminar y altura del salto. Golpeando no se salta: así la tecla
-- de saltar puede elegir el cuarto golpe.
function Estado.Movimiento(modelo: Model, corriendo: boolean, golpeando: boolean): (number, number)
	local v = Ajustes.Velocidad
	if Estado.Activo(modelo, "AturdidoHasta") then
		return 0, 0
	elseif modelo:GetAttribute("Bloqueando") then
		return v.Bloqueando, 0
	elseif golpeando or Estado.Activo(modelo, "OcupadoHasta") then
		return v.Golpeando, 0
	end
	return (if corriendo then v.Correr else v.Caminar) * Estado.Ventaja(modelo, "Velocidad"), Ajustes.Salto
end

return Estado
