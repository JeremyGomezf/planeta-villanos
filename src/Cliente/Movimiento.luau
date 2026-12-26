-- Mueve al personaje propio: caminar, velocidad, esquives y avances. Cada jugador
-- simula a su personaje, así que responde al instante aunque la conexión sea lenta.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Cuerpo = require(Compartido:WaitForChild("Cuerpo"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local CamaraEsfera = require(script.Parent:WaitForChild("CamaraEsfera"))
local Controles = require(script.Parent:WaitForChild("Controles"))

local ADELANTO = 0.2 -- un salto pulsado un poco antes de tiempo también cuenta
local jugador = Players.LocalPlayer

local Movimiento = {}

local cuerpo: any = nil
local ultimoSalto = 0
local golpeandoHasta = 0
local caminandoDesde: number? = nil
local turno = 0 -- cambia para cancelar el avance anterior

local function alAparecer(personaje: Model)
	cuerpo = Cuerpo.Nuevo(personaje)
end
jugador.CharacterAdded:Connect(alAparecer)
if jugador.Character then
	task.spawn(alAparecer, jugador.Character)
end

-- Hacia dónde camina, al ras del suelo. Vale cero si está quieto.
function Movimiento.Direccion(): Vector3
	return if cuerpo then Esfera.Plano(cuerpo.Direccion, cuerpo.Arriba) else Vector3.zero
end

function Movimiento.Mirar(_raiz: BasePart, direccion: Vector3)
	if cuerpo then
		cuerpo:Girar(direccion)
	end
end

-- Camina más lento y mantiene la vista al frente mientras golpea.
function Movimiento.MarcarGolpe(segundos: number)
	golpeandoHasta = os.clock() + segundos
end

local function avanzar(
	raiz: BasePart,
	direccion: Vector3,
	velocidad: number,
	segundos: number,
	revisar: (() -> boolean)?
)
	turno += 1
	local este = turno
	local propio = cuerpo
	if not propio then
		return
	end
	propio.Avance = direccion * velocidad
	task.spawn(function()
		local inicio = os.clock()
		while os.clock() - inicio < segundos and turno == este and raiz.Parent do
			local parte = (os.clock() - inicio) / segundos
			propio.Avance = direccion * velocidad * (1 - 0.5 * parte * parte)
			if revisar and revisar() then
				break
			end
			RunService.Heartbeat:Wait()
		end
		if turno == este then
			propio.Avance = nil
		end
	end)
end

function Movimiento.Paso(raiz: BasePart, direccion: Vector3)
	avanzar(raiz, direccion, 15, 0.12)
end

function Movimiento.Esquivar(
	personaje: Model,
	raiz: BasePart,
	tipo: string,
	direccion: Vector3,
	alChocar: ((Vector3) -> ())?
)
	local esquive = Ajustes.Esquive[tipo]
	avanzar(raiz, direccion, esquive.Velocidad, esquive.Duracion, function()
		if Estado.Activo(personaje, "AturdidoHasta") or Estado.Activo(personaje, "DerribadoHasta") then
			return true
		end
		if tipo == "Frente" and alChocar then
			local arriba = Esfera.Arriba(raiz.Position)
			for _, enemigo in Estado.Enemigos(personaje) do
				local separacion = enemigo.Position - raiz.Position
				local plana = Esfera.Plano(separacion, arriba)
				if
					plana.Magnitude < esquive.Contacto
					and math.abs(separacion:Dot(arriba)) < 5
					and plana:Dot(direccion) > 0
				then
					alChocar(if plana.Magnitude > 0.1 then plana.Unit else direccion)
					return true
				end
			end
		end
		return false
	end)
end

-- Recorre los puntos atravesando personajes. Al llegar mira hacia "mirar".
function Movimiento.Cruzar(raiz: BasePart, puntos: { Vector3 }, mirar: Vector3, segundos: number)
	turno += 1
	local este = turno
	local inicio = os.clock()
	local parte = 0
	if cuerpo then
		cuerpo.Avance = nil
		cuerpo:Girar(mirar)
	end
	while parte < 1 and turno == este and raiz.Parent do
		parte = math.min((os.clock() - inicio) / segundos, 1)
		local tramo, resto = math.modf(1 + parte * (#puntos - 1))
		raiz.CFrame = Esfera.Marco(puntos[tramo]:Lerp(puntos[tramo + 1] or puntos[tramo], resto), mirar)
		raiz.AssemblyLinearVelocity = Vector3.zero
		RunService.PreSimulation:Wait()
	end
end

function Movimiento.SaltoPulsado(): boolean
	return os.clock() - ultimoSalto < ADELANTO
end

-- Con el dedo, Roblox salta solo al toparse con algo que se puede subir de un brinco.
local function topaConEscalon(): boolean
	if UserInputService.PreferredInput ~= Enum.PreferredInput.Touch or not cuerpo.Humanoide.AutoJumpEnabled then
		return false
	end
	local hacia = Movimiento.Direccion()
	if cuerpo.Estado ~= "Suelo" or hacia.Magnitude < 0.5 then
		return false
	end
	local centro, arriba, mapa = cuerpo.Raiz.Position, cuerpo.Arriba, Estado.SoloMapa()
	hacia = hacia.Unit * 2.2
	local choque = workspace:Raycast(centro - arriba * 0.8, hacia, mapa)
	return choque ~= nil
		and choque.Normal:Dot(arriba) < 0.4
		and not workspace:Raycast(centro + arriba * (Ajustes.Salto - 3), hacia * 1.5, mapa) -- los pies van 3 más abajo
end

-- Justo después de que Roblox lee los controles: hacia dónde se camina según la cámara.
RunService:BindToRenderStep("Caminar", Enum.RenderPriority.Input.Value + 1, function()
	if not cuerpo or not cuerpo.Raiz.Parent then
		return
	end
	local mando = Controles.Mando()
	local camara = workspace.CurrentCamera.CFrame
	if cuerpo.Estado == "Agua" then
		cuerpo.Direccion = camara:VectorToWorldSpace(mando)
	else
		local derecha = Esfera.Plano(camara.RightVector, cuerpo.Arriba)
		derecha = if derecha.Magnitude > 0.01 then derecha.Unit else camara.RightVector
		cuerpo.Direccion = derecha * mando.X - cuerpo.Arriba:Cross(derecha) * mando.Z
	end
	cuerpo.Mirar = if CamaraEsfera.DeFrente then camara.LookVector else nil
	cuerpo.Saltar = cuerpo.Humanoide.Jump or topaConEscalon()
	if cuerpo.Humanoide.Jump then
		ultimoSalto = os.clock()
	end
end)

RunService.Heartbeat:Connect(function()
	local personaje = jugador.Character
	local humanoide = personaje and Estado.Vivo(personaje)
	if not personaje or not humanoide or not personaje:GetAttribute("Equipo") then
		return
	end
	local golpeando = os.clock() < golpeandoHasta
	if Movimiento.Direccion().Magnitude < 0.1 or golpeando or not Estado.Libre(personaje) then
		caminandoDesde = nil
	else
		caminandoDesde = caminandoDesde or os.clock()
	end
	local corriendo = caminandoDesde ~= nil and os.clock() - caminandoDesde > Ajustes.Velocidad.EmpezarACorrer
	local velocidad, salto = Estado.Movimiento(personaje, corriendo, golpeando)
	humanoide.WalkSpeed = velocidad
	humanoide.JumpHeight = salto
	humanoide.AutoRotate = not golpeando and not Estado.Activo(personaje, "AturdidoHasta")
end)

Cuerpo.Empezar()

return Movimiento
