-- Los controles de pelea. Cada acción se ve al instante en tu pantalla, pero el
-- servidor es quien decide si pega.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Armas = require(Compartido:WaitForChild("Armas"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Poderes = require(Compartido:WaitForChild("Poderes"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Apuntar = require(script.Parent:WaitForChild("Apuntar"))
local Cosas = require(script.Parent:WaitForChild("Cosas"))
local Defensa = require(script.Parent:WaitForChild("Defensa"))
local Efectos = require(script.Parent:WaitForChild("Efectos"))
local Fijar = require(script.Parent:WaitForChild("Fijar"))
local Movimiento = require(script.Parent:WaitForChild("Movimiento"))
local Tactil = require(script.Parent:WaitForChild("Tactil"))

local eventos = ReplicatedStorage:WaitForChild("Eventos")
local accion = eventos:WaitForChild("Accion") :: RemoteEvent
local efecto = eventos:WaitForChild("Efecto") :: RemoteEvent

local TECLAS: { [string]: { Enum.KeyCode } } = {
	Golpe = { Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonX },
	Bloquear = { Enum.KeyCode.F, Enum.KeyCode.ButtonL2 },
	Esquivar = { Enum.KeyCode.Q, Enum.KeyCode.ButtonB },
	Furia = { Enum.KeyCode.G, Enum.KeyCode.ButtonY },
	Fijar = { Enum.KeyCode.T, Enum.KeyCode.MouseMiddleButton },
}
-- Con teclado, ratón o dedo, los poderes se eligen en la barra de Roblox; con el dedo, el cuarto
-- tiene su botón. Con mando, uno por casilla.
local CRUCETA = { Enum.KeyCode.DPadUp, Enum.KeyCode.DPadRight, Enum.KeyCode.DPadDown, Enum.KeyCode.DPadLeft }
local ADELANTO = 0.2 -- un clic un poco antes de tiempo también cuenta

local jugador = Players.LocalPlayer

local pulsado = { Golpe = false, Bloquear = false }
local clicHasta = 0
local combo = 0
local ultimoGolpe = 0
local siguienteGolpe = 0
local ocupadoHasta = 0
local cubierto = false
local avisarGuardia = 0
-- Recargas que este jugador ya gastó y el servidor todavía no confirma.
local gastado: { [string]: number } = {}
-- El punto al que regresa si repite el poder que lo sacó de ahí.
local vuelta: { Id: string, Lugar: Vector3 }? = nil

local function propio(): (Model?, Humanoid?, BasePart?)
	local personaje = jugador.Character
	if personaje and personaje:GetAttribute("Equipo") then
		local humanoide, raiz = Estado.Vivo(personaje)
		if humanoide then
			return personaje, humanoide, raiz
		end
	end
	return nil, nil, nil
end

local function pedir(nombre: string, raiz: BasePart, datos: { [string]: any })
	datos.Momento = Estado.Ahora()
	datos.Posicion = raiz.Position
	accion:FireServer(nombre, datos)
end

-- Al llegar el impacto le dice al servidor a quién alcanzó en esta pantalla, y
-- muestra el choque sin esperar la respuesta.
local function conectar(
	personaje: Model,
	raiz: BasePart,
	segundos: number,
	fuerte: boolean,
	buscar: (Vector3) -> { Model }
)
	task.delay(segundos, function()
		if not Estado.Libre(personaje) then
			return
		end
		local desde = raiz.Position
		local alcanzados = buscar(desde)
		pedir("Conectar", raiz, { Objetivos = alcanzados })
		for _, objetivo in alcanzados do
			Efectos.Adelantar(personaje, objetivo, fuerte)
		end
	end)
end

local function listo(personaje: Model, nombre: string): boolean
	return Estado.Ahora() >= math.max(gastado[nombre] or 0, personaje:GetAttribute("Listo_" .. nombre) or 0)
end

local function puedeActuar(personaje: Model): boolean
	return Estado.Libre(personaje)
		and not cubierto
		and Estado.Ahora() >= ocupadoHasta
		and not Estado.Activo(personaje, "OcupadoHasta")
end

-- Lo que se gasta al usarlo: un frasco de suero o la piedra de un poder.
local function enLaMano(personaje: Model): Tool?
	local cosa = personaje:FindFirstChildOfClass("Tool")
	return if cosa and (cosa:GetAttribute("Suero") or cosa:GetAttribute("Piedra")) then cosa else nil
end

-- Con uno en la mano, golpear es usarlo.
local function usar(personaje: Model, raiz: BasePart, cosa: Tool)
	clicHasta = 0
	if puedeActuar(personaje) then
		ocupadoHasta = Estado.Ahora() + Ajustes.Suero.Trago
		Movimiento.MarcarGolpe(Ajustes.Suero.Trago)
		Efectos.Dibujar(if cosa:GetAttribute("Suero") then "Beber" else "Aprender", { Personaje = personaje })
		pedir("Usar", raiz, {})
	end
end

local function golpear(personaje: Model, humanoide: Humanoid, raiz: BasePart)
	local golpe = Armas.Golpe(personaje)
	local ahora = Estado.Ahora()
	if ahora < siguienteGolpe or not puedeActuar(personaje) or not listo(personaje, "Golpe") then
		return
	end
	combo = if ahora - ultimoGolpe > golpe.TiempoCombo then 1 else combo % 4 + 1
	ultimoGolpe = ahora
	siguienteGolpe = ahora + (if combo == 4 then golpe.Pausa else golpe.Intervalo)
	clicHasta = 0

	local tipo = "Normal"
	if combo == 4 then
		if humanoide:GetState() ~= Enum.HumanoidStateType.Swimming and Zonas.EnElAire(raiz.Position) then
			tipo = "Abajo"
		elseif Movimiento.SaltoPulsado() then
			tipo = "Arriba"
		end
	end
	local direccion = Apuntar.Hacia(personaje, raiz, Apuntar.Frente(raiz), 11, 75)
	Movimiento.MarcarGolpe(golpe.Intervalo)
	Movimiento.Mirar(raiz, direccion)
	Movimiento.Paso(raiz, direccion)
	Efectos.Dibujar("Golpe", { Personaje = personaje, Combo = combo, Tipo = tipo })
	pedir("Golpe", raiz, { Direccion = direccion, Tipo = tipo })
	local caja, altura = Armas.Caja(personaje, combo, tipo)
	conectar(personaje, raiz, golpe.Preparacion, combo == 4, function(desde)
		return Zonas.Caja(personaje, desde, direccion, caja, altura, 0)
	end)
end

-- Si el servidor no aceptó la guardia o no la bajó, lo vuelve a pedir.
local function actualizarGuardia(personaje: Model, raiz: BasePart)
	local ahora = Estado.Ahora()
	local quiere = pulsado.Bloquear
		and Estado.Libre(personaje)
		and ahora >= ocupadoHasta
		and ahora >= ultimoGolpe + Ajustes.Bloqueo.Espera
	if quiere ~= cubierto then
		cubierto = quiere
		avisarGuardia = 0
		Efectos.Guardia(personaje, quiere)
	end
	if personaje:GetAttribute("Bloqueando") ~= quiere and os.clock() > avisarGuardia then
		avisarGuardia = os.clock() + 0.1
		pedir("Bloquear", raiz, { Activo = quiere })
	end
end

local function esquivar()
	local personaje, _, raiz = propio()
	if not personaje or not raiz then
		return
	end
	if Estado.Activo(personaje, "DerribadoHasta") then
		if (personaje:GetAttribute("Escape") or 0) >= 100 and Estado.Ahora() >= (gastado.Escape or 0) then
			gastado.Escape = Estado.Ahora() + 0.5
			pedir("Escapar", raiz, { Direccion = Movimiento.Direccion() })
		end
		return
	end
	if not puedeActuar(personaje) then
		return
	end

	local vista = Apuntar.Vista()
	local direccion = Apuntar.Frente(raiz)
	local camina = Movimiento.Direccion()
	local tipo = "Frente"
	if camina.Magnitude > 0.1 then
		direccion = camina.Unit
		local haciaVista = direccion:Dot(vista)
		tipo = if haciaVista > 0.6 then "Frente" elseif haciaVista < -0.6 then "Atras" else "Lateral"
	end
	local esquive = Ajustes.Esquive[tipo]
	if not listo(personaje, esquive.Grupo) then
		return
	end
	gastado[esquive.Grupo] = Estado.Ahora() + esquive.Enfriamiento * Estado.Ventaja(personaje, "Esquive")

	if tipo == "Frente" then
		direccion = Apuntar.Hacia(personaje, raiz, direccion, 34, 25)
		Movimiento.Mirar(raiz, direccion)
	else
		Movimiento.Mirar(raiz, Apuntar.Hacia(personaje, raiz, vista, 34, 60))
	end
	Movimiento.MarcarGolpe(esquive.Duracion)
	Efectos.Dibujar("Esquive", { Personaje = personaje, Tipo = tipo, Direccion = direccion })
	pedir("Esquivar", raiz, { Tipo = tipo, Direccion = direccion })
	Movimiento.Esquivar(personaje, raiz, tipo, direccion, Fijar.Objetivo(), function(haciaEnemigo)
		siguienteGolpe = Estado.Ahora() + Ajustes.Golpe.Intervalo
		Movimiento.MarcarGolpe(Ajustes.Golpe.Intervalo)
		Movimiento.Mirar(raiz, haciaEnemigo)
		Efectos.Dibujar("Golpe", { Personaje = personaje, Combo = 1, Tipo = "Normal" })
		local desde = raiz.Position
		local alcanzados = Zonas.Caja(personaje, desde, haciaEnemigo, Ajustes.Golpe.Caja, 0, 0)
		pedir("Embestir", raiz, { Direccion = haciaEnemigo, Objetivos = alcanzados })
		for _, objetivo in alcanzados do
			Efectos.Adelantar(personaje, objetivo, false)
		end
	end)
end

local function lanzar(id: string, desdeCasilla: boolean)
	local poder = Poderes[id]
	local personaje, _, raiz = propio()
	if not personaje or not raiz or not puedeActuar(personaje) then
		return
	end
	local regreso = if vuelta and vuelta.Id == id and Estado.Activo(personaje, "VuelveHasta") then vuelta.Lugar else nil
	if not regreso and not listo(personaje, id) then
		return
	end
	local ahora = Estado.Ahora()
	gastado[id] = ahora + 0.5
	ocupadoHasta = ahora + poder.Preparacion + poder.Recuperacion

	local objetivo = regreso or Apuntar.Punto(personaje, raiz, poder.Alcance, desdeCasilla)
	local mirar = Esfera.Hacia(raiz.Position, objetivo)
	if mirar.Magnitude > 1 then
		Movimiento.Mirar(raiz, mirar.Unit)
		if poder.Pieza == "Impulso" and not regreso then
			objetivo += mirar.Unit * 6 -- pasa de largo, para quedar a su espalda
		end
	end
	Movimiento.MarcarGolpe(poder.Preparacion + poder.Recuperacion)
	Efectos.Dibujar("Carga", { Personaje = personaje, Poder = id })
	pedir("Poder", raiz, { Id = id, Objetivo = objetivo })

	conectar(personaje, raiz, poder.Preparacion, true, function(desde)
		if poder.Pieza == "Rayo" then
			local origen, final = Zonas.Rayo(desde, objetivo, poder.Alcance)
			Efectos.Dibujar("Rayo", { Desde = origen, Hasta = final, Color = poder.Color })
			return Zonas.Linea(personaje, { origen, final }, poder.Radio, 0)
		elseif poder.Pieza == "Impulso" then
			vuelta = if poder.Vuelve and not regreso then { Id = id, Lugar = desde } else nil
			local camino = Zonas.Avance(desde, objetivo, poder.Alcance)
			Efectos.Dibujar("Impulso", { Personaje = personaje, Desde = desde, Hasta = camino[#camino] })
			task.spawn(Movimiento.Cruzar, raiz, camino, -raiz.CFrame.LookVector, poder.Viaje)
			return Zonas.Linea(personaje, camino, poder.Radio, 0)
		elseif poder.Pieza == "Embestida" then
			local rumbo = if mirar.Magnitude > 1 then mirar.Unit else Apuntar.Frente(raiz)
			Movimiento.Embestir(personaje, raiz, rumbo, poder.Velocidad, poder.Largo / poder.Velocidad)
		end
		return {} -- los demás los resuelve el servidor
	end)
end

local function desatarFuria()
	local personaje, _, raiz = propio()
	if personaje and raiz and Estado.Libre(personaje) and (personaje:GetAttribute("Furia") or 0) >= 100 then
		pedir("Furia", raiz, {})
	end
end

-- Las acciones propias ya se dibujaron al pulsar la tecla.
local YA_DIBUJADO = {
	Golpe = true,
	Esquive = true,
	Carga = true,
	Rayo = true,
	Impulso = true,
	Beber = true,
	Aprender = true,
}

efecto.OnClientEvent:Connect(function(tipo: string, datos: any)
	local personaje, _, raiz = propio()
	if datos.Numero and personaje and raiz then
		task.spawn(function()
			if Defensa.LeDio(tipo, datos, personaje) then
				pedir("Recibir", raiz, { Numero = datos.Numero })
			end
		end)
	end
	if datos.Personaje and datos.Personaje == personaje then
		if YA_DIBUJADO[tipo] then
			return
		elseif tipo == "Escape" and raiz then
			Movimiento.Esquivar(personaje, raiz, "Lateral", datos.Direccion)
		end
	elseif datos.Objetivo and datos.Objetivo == personaje and tipo == "Impacto" then
		combo = 0
	end
	Efectos.Dibujar(tipo, datos)
end)

-- Tomar un poder de la barra de Roblox lo usa, y a la mano vuelve el arma que tuviera. Lo demás
-- se queda en la mano hasta que se golpea o, con el dedo, hasta que se toca la pantalla. Con
-- mando, L1 y R1 solo recorren la barra: los poderes van en la cruceta.
local conocidos: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local function vigilarBarra(personaje: Model)
	local arma: Instance?, guardada = nil, 0
	personaje.ChildRemoved:Connect(function(objeto)
		if objeto:GetAttribute("Arma") then
			arma, guardada = objeto, os.clock()
		end
	end)
	personaje.ChildAdded:Connect(function(objeto)
		if not objeto:IsA("Tool") then
			return
		end
		local nombre = objeto:GetAttribute("Accion")
		if not nombre then
			if not conocidos[objeto] then
				conocidos[objeto] = true
				objeto.Activated:Connect(function()
					clicHasta = os.clock() + ADELANTO
				end)
			end
			return
		end
		local entrada = UserInputService:GetLastInputType()
		if entrada.Name:find("Gamepad") then
			return
		end
		local tenia = if os.clock() - guardada < 0.1 then arma else nil
		if nombre == "Furia" then
			desatarFuria()
		else
			lanzar(nombre, entrada ~= Enum.UserInputType.Keyboard)
		end
		task.defer(function()
			local humanoide = personaje:FindFirstChildOfClass("Humanoid")
			if humanoide then
				humanoide:UnequipTools()
				if tenia and tenia.Parent then
					humanoide:EquipTool(tenia :: Tool)
				end
			end
		end)
	end)
end

jugador.CharacterAdded:Connect(function(personaje)
	combo, ultimoGolpe, siguienteGolpe, ocupadoHasta, cubierto, vuelta = 0, 0, 0, 0, false, nil
	table.clear(gastado)
	vigilarBarra(personaje)
end)
if jugador.Character then
	vigilarBarra(jugador.Character)
end

RunService.Heartbeat:Connect(function()
	local personaje, humanoide, raiz = propio()
	if personaje and humanoide and raiz then
		actualizarGuardia(personaje, raiz)
		local cosa = enLaMano(personaje)
		if cosa and os.clock() < clicHasta then
			usar(personaje, raiz, cosa)
		elseif not cosa and (pulsado.Golpe or os.clock() < clicHasta) then
			golpear(personaje, humanoide, raiz)
		end
	end
end)

Movimiento.AlApoyarse = function(pose, lugar)
	Efectos.Dibujar("Apoyo", { Personaje = jugador.Character, Pose = pose, Lugar = lugar })
end

local botones = Tactil.Crear()
local contexto = Instance.new("InputContext")
contexto.Name = "Combate"
contexto.Sink = true -- estos botones ya no hacen lo que Roblox les da de fábrica

local function enlazar(
	nombre: string,
	teclas: { Enum.KeyCode },
	boton: GuiButton?,
	alPulsar: () -> (),
	alSoltar: (() -> ())?
)
	local entrada = Instance.new("InputAction")
	entrada.Name = nombre
	entrada.Type = Enum.InputActionType.Bool
	for _, tecla in teclas do
		local enlace = Instance.new("InputBinding")
		enlace.KeyCode = tecla
		enlace.Parent = entrada
	end
	if boton then
		local enlace = Instance.new("InputBinding")
		enlace.UIButton = boton
		enlace.Parent = entrada
	end
	entrada.Pressed:Connect(alPulsar)
	if alSoltar then
		entrada.Released:Connect(alSoltar)
	end
	entrada.Parent = contexto
end

enlazar("Golpe", TECLAS.Golpe, botones.Golpe, function()
	pulsado.Golpe = true
	clicHasta = os.clock() + ADELANTO
end, function()
	pulsado.Golpe = false
end)
enlazar("Bloquear", TECLAS.Bloquear, botones.Bloquear, function()
	pulsado.Bloquear = true
end, function()
	pulsado.Bloquear = false
end)
enlazar("Esquivar", TECLAS.Esquivar, botones.Esquivar, esquivar)
enlazar("Fijar", TECLAS.Fijar, botones.Fijar, Fijar.Alternar)
-- Con mando es R3. La cámara de Roblox lo usa para acercarse y lo lee antes que el contexto
-- de arriba, así que hay que pedirlo con más prioridad que ella.
ContextActionService:BindActionAtPriority("FijarConMando", function(_, estado)
	if estado == Enum.UserInputState.Begin then
		Fijar.Alternar()
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.ButtonR3)
enlazar("Furia", TECLAS.Furia, botones.Furia, desatarFuria)
for casilla, tecla in CRUCETA do
	local nombre = "Poder" .. casilla
	enlazar(nombre, { tecla }, botones[nombre], function()
		for _, lugar in { jugador:FindFirstChildOfClass("Backpack"), jugador.Character } :: { Instance } do
			for _, objeto in lugar:GetChildren() do
				if objeto:GetAttribute("Casilla") == casilla then
					lanzar(objeto:GetAttribute("Accion"), false)
					return
				end
			end
		end
	end)
end
enlazar("Cosa", {}, botones.Cosa, Cosas.Sacar)
contexto.Parent = ReplicatedStorage
