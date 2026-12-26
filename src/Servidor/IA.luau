-- Hace pelear solo a un personaje: busca un rival, se acerca y le pega. La usan el rival
-- de práctica, los aliados invocados y los enemigos de cada tierra.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Ajustes = require(Compartido:WaitForChild("Ajustes"))
local Cuerpo = require(Compartido:WaitForChild("Cuerpo"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Combatiente = require(script.Parent.Combatiente)
local Golpes = require(script.Parent.Golpes)
local Tecnicas = require(script.Parent.Tecnicas)

type Combatiente = Combatiente.Combatiente

export type Comportamiento = {
	Radio: number, -- hasta dónde ve rivales
	Centro: (() -> Vector3)?, -- el lugar que cuida; al quedarse sin rivales vuelve ahí
	Descanso: number, -- pausa después de cada combo
	Bloquea: number, -- probabilidad de bloquear durante la pausa, de 0 a 1
	-- Solo para los que pelean en banda:
	Correa: number?, -- lo más que se aleja de su lugar; al volver se cura
	Grupo: { [BasePart]: number }?, -- a quién vio alguno de los suyos y hasta cuándo se acuerdan
	Ronda: number?, -- a qué distancia espera su turno para atacar
	Distante: boolean?, -- se queda ahí; solo pega con las manos si lo arrinconan
	Tecnicas: { Tecnicas.Tecnica }?, -- sus ataques propios
}

local DISTANCIA_GOLPE = 5.5
local ARRINCONADO = 8
local BUSCAR_PASO = 0.3 -- cada cuántos segundos busca cómo rodear un obstáculo
local RODEO = 8 -- studs que mira hacia cada lado al rodearlo
local ATASCO = 0.8 -- segundos sin avanzar para rodear algo que no vio

local TURNOS = 2 -- cuántos de una banda atacan a la vez al mismo rival
local RESPIRO = 1.4 -- segundos que lo dejan en paz después de derribarlo
local AMAGO = 0.35 -- lo que dudan antes de su primer golpe
local RENCOR = 6 -- segundos que persiguen a quien les pegó de lejos
local CURARSE = 5 -- segundos en paz para volver a la vida completa
local ALERTA = 2 -- segundos que recuerdan a quien vio un compañero

local IA = {}

-- El rival más cercano al lugar que cuida. Los de una banda eligen al que tienen más cerca
-- sin salir de su zona, no olvidan a quien les acaba de pegar y avisan a los suyos.
local function elegir(c: Combatiente, centro: Vector3, forma: Comportamiento): BasePart?
	local desde = if forma.Correa then c.Raiz.Position else centro
	local ahora = Estado.Ahora()
	local grupo = forma.Grupo
	local mejor, menor = nil, math.huge
	for _, rival in Combatiente.Rivales(c) do
		local raiz = rival.Raiz
		if forma.Correa and (raiz.Position - centro).Magnitude > forma.Correa then
			continue
		end
		local distancia = (raiz.Position - desde).Magnitude
		local loVe = distancia < forma.Radio
			or (rival == c.UltimoAtacante and ahora - c.MomentoAtacado < RENCOR)
		if loVe and grupo then
			grupo[raiz] = ahora + ALERTA
		end
		local loSabe = loVe or (grupo ~= nil and (grupo[raiz] or 0) > ahora)
		if loSabe and distancia < menor then
			mejor, menor = raiz, distancia
		end
	end
	return mejor
end

-- Si puede dar esos pasos: sin pared y sin caerse por un barranco.
local function hayPaso(c: Combatiente, hacia: Vector3, lejos: number): boolean
	local desde = c.Raiz.Position
	return not Zonas.HayPared(desde, desde + hacia * lejos)
		and not Zonas.HayBarranco(Zonas.Parado(c.Modelo) + hacia * lejos)
end

-- Un punto cercano por donde se puede pasar, lo menos desviado posible. "lado" es por dónde lo
-- venía rodeando. Las rutas de Roblox no sirven aquí porque solo entienden el "arriba" del mundo.
local function rodear(c: Combatiente, recto: Vector3, lado: number, minimo: number): (Vector3, number)
	local desde = c.Raiz.Position
	local arriba, lejos = Esfera.Arriba(desde), RODEO + c.Raiz.Size.X / 2
	for desvio = minimo, 140, 35 do
		for _, signo in { lado, -lado } do
			local hacia = CFrame.fromAxisAngle(arriba, math.rad(desvio * signo)) * recto
			if hayPaso(c, hacia, lejos) then
				return desde + hacia * lejos, if desvio > 0 then signo else lado
			end
		end
	end
	return desde, lado
end

-- Devuelve cómo mandarlo a un sitio, rodeando lo que haya en medio.
function IA.Rumbo(c: Combatiente): (Vector3) -> ()
	local cuerpo = Cuerpo.De(c.Modelo)
	local lado = if math.random() < 0.5 then 1 else -1
	local buscaDesde, llamado = 0, 0
	local estaba, desdeCuando = c.Raiz.Position, 0
	return function(destino: Vector3)
		local ahora, aqui = os.clock(), c.Raiz.Position
		if ahora - llamado > 0.5 or (aqui - estaba).Magnitude > 1.5 or not Estado.Libre(c.Modelo) then
			estaba, desdeCuando = aqui, ahora
		end
		llamado = ahora
		local recto = Esfera.Hacia(aqui, destino)
		local lejos = recto.Magnitude
		local mira = math.min(lejos, RODEO + c.Raiz.Size.X / 2)
		if lejos > 1 and ahora - desdeCuando > ATASCO then
			-- Algo bajo lo frena: da un rodeo aunque parezca libre.
			desdeCuando, buscaDesde = ahora, ahora + ATASCO
			cuerpo.Destino, lado = rodear(c, recto.Unit, -lado, 70)
		elseif ahora < buscaDesde then
			return
		elseif lejos < 1 or (not Zonas.HayPared(aqui, destino) and hayPaso(c, recto.Unit, mira)) then
			cuerpo.Destino = destino
		else
			buscaDesde = ahora + BUSCAR_PASO
			cuerpo.Destino, lado = rodear(c, recto.Unit, lado, 0)
		end
	end
end

-- Los de una banda se turnan: a cada rival lo atacan pocos a la vez y los demás lo rodean.
type Cola = { Hasta: number, Quienes: { [Combatiente]: boolean } }
local colas: { [BasePart]: Cola } = setmetatable({}, { __mode = "k" }) :: any

local function pedirTurno(c: Combatiente, rival: BasePart): boolean
	local cola = colas[rival] or { Hasta = 0, Quienes = {} }
	colas[rival] = cola
	if cola.Quienes[c] then
		return true
	end
	local cuantos = 0
	for otro in cola.Quienes do
		if Combatiente.Vivo(otro) then
			cuantos += 1
		else
			cola.Quienes[otro] = nil
		end
	end
	if cuantos >= TURNOS or Estado.Ahora() < cola.Hasta then
		return false
	end
	cola.Quienes[c] = true
	return true
end

local function soltarTurno(c: Combatiente, rival: BasePart?)
	local cola = rival and colas[rival]
	if cola then
		cola.Quienes[c] = nil
	end
end

function IA.Pelear(c: Combatiente, forma: Comportamiento)
	local cuerpo = Cuerpo.De(c.Modelo)
	local ir = IA.Rumbo(c)
	local lado = if math.random() < 0.5 then 1 else -1
	local alcance = DISTANCIA_GOLPE + math.max(c.Raiz.Size.X / 2 - 1, 0) -- los grandes llegan más lejos
	local descansaHasta = 0
	local amagaHasta: number? = nil

	-- Da vueltas alrededor sin quitarle la vista, a la espera de su turno.
	local function rondar(rival: BasePart)
		local fuera = Esfera.Hacia(rival.Position, c.Raiz.Position)
		if fuera.Magnitude < 0.1 then
			return
		end
		if math.random() < 0.02 then
			lado = -lado
		end
		local costado = Esfera.Arriba(rival.Position):Cross(fuera.Unit) * lado
		local meta = rival.Position + (fuera.Unit + costado * 0.5).Unit * forma.Ronda
		cuerpo.Mirar = -fuera.Unit
		if math.abs(fuera.Magnitude - forma.Ronda) > 6 then
			ir(meta)
		else
			local hacia = Esfera.Hacia(c.Raiz.Position, meta).Unit
			if not hayPaso(c, hacia, 4) then
				lado = -lado
			end
			cuerpo.Destino, cuerpo.Direccion = nil, hacia * 0.4
		end
	end

	local function pegar(rival: BasePart, direccion: Vector3)
		cuerpo.Destino, cuerpo.Direccion = nil, Vector3.zero
		cuerpo:Girar(direccion)
		local ahora = Estado.Ahora()
		if forma.Ronda and not amagaHasta then
			amagaHasta = ahora + AMAGO * (0.6 + math.random() * 0.8)
		end
		local golpeo = ahora >= math.max(descansaHasta, amagaHasta or 0)
			and Golpes.Golpear(c, direccion, "Normal", ahora, c.Raiz.Position)
		if golpeo and c.Combo == 4 then
			descansaHasta = ahora + forma.Descanso
			amagaHasta = nil
			if forma.Ronda then
				colas[rival].Hasta = ahora + Ajustes.Remate.Normal.Derribo + RESPIRO
			end
			if math.random() < forma.Bloquea then
				task.delay(0.4, Golpes.Bloquear, c, true)
			end
		end
	end

	task.spawn(function()
		local anterior: BasePart? = nil
		while Combatiente.Vivo(c) do
			local centro = if forma.Centro then forma.Centro() else c.Raiz.Position
			local rival = elegir(c, centro, forma)
			local ahora = Estado.Ahora()
			cuerpo.Mirar = nil

			if rival ~= anterior or ahora < descansaHasta or not Estado.Libre(c.Modelo) then
				soltarTurno(c, anterior)
				anterior, amagaHasta = rival, nil
			end
			if ahora >= descansaHasta and c.Modelo:GetAttribute("Bloqueando") then
				Golpes.Bloquear(c, false)
			end
			if not rival then
				if (centro - c.Raiz.Position).Magnitude > 6 then
					ir(centro)
				end
				if forma.Correa and ahora - c.MomentoAtacado > CURARSE then
					c.Humanoide.Health = c.Humanoide.MaxHealth
				end
			elseif Estado.Libre(c.Modelo) then
				local separacion = Esfera.Hacia(c.Raiz.Position, rival.Position)
				local distancia = separacion.Magnitude
				local expuesto = Estado.Expuesto(rival.Parent :: Model)
				local espera = ahora < descansaHasta
					or not expuesto
					or (forma.Distante and distancia > ARRINCONADO)
				local tecnica = if forma.Tecnicas and expuesto and ahora >= descansaHasta
					then Tecnicas.Elegir(c, forma.Tecnicas, distancia)
					else nil
				local tapado = Zonas.HayPared(c.Raiz.Position, rival.Position)
				if tecnica and not tapado then
					Tecnicas.Usar(c, tecnica, rival)
					descansaHasta = Estado.Ahora() + forma.Descanso
				elseif forma.Ronda and (espera or not pedirTurno(c, rival)) then
					rondar(rival)
				elseif distancia > alcance or tapado then
					ir(rival.Position)
				elseif distancia > 0.1 then
					pegar(rival, separacion.Unit)
				end
			end
			task.wait(if rival then 0.08 else 0.3)
		end
		soltarTurno(c, anterior)
	end)
end

return IA
