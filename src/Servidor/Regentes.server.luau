-- Los jefes: aparecen en su lugar (ver Territorios), dejan frascos y su poder al caer, y vuelven
-- después. Quien los vence puede quedarse con su tierra (ver Conquista). El último es distinto: no
-- sale hasta que le arrancan su aguja (ver Aguja).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Planeta = require(Compartido:WaitForChild("Planeta"))
local Poderes = require(Compartido:WaitForChild("Poderes"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Aguja = require(script.Parent.Aguja)
local Avisos = require(script.Parent.Avisos)
local Bandos = require(script.Parent.Bandos)
local Combatiente = require(script.Parent.Combatiente)
local Conquista = require(script.Parent.Conquista)
local Enemigos = require(script.Parent.Enemigos)
local Frascos = require(script.Parent.Frascos)
local Herramientas = require(script.Parent.Herramientas)
local Perfiles = require(script.Parent.Perfiles)
local Personajes = require(script.Parent.Personajes)
local Regente = require(script.Parent.Regente)
local Territorios = require(script.Parent.Territorios)

local CAIDO = 6 -- segundos que se queda el cuerpo en el suelo
local ARMA = 0.35 -- probabilidad de que deje la suya, el que tenga una
local ALTO = 60 -- desde qué altura se busca el suelo; más arriba, en Ciudad Doble, cuelga la otra ciudad
local HONDO = 110 -- y hasta qué profundidad: El Hueco es un pozo

-- Al que iba montado lo bajan de un salto junto a su bestia caída.
local function desmontar(c: Combatiente.Combatiente, alto: number): CFrame
	local jinete = c.Modelo:FindFirstChild("Jinete")
	if jinete then
		jinete:Destroy()
	end
	local aqui = Esfera.Marco(Zonas.Parado(c.Modelo), c.Raiz.CFrame.LookVector)
	local lado = (aqui * CFrame.new(c.Raiz.Size.X * 1.4, 0, 0)).Position
	local suelo = Zonas.Suelo(lado, 12) or Zonas.Suelo(aqui.Position, 12) or aqui.Position
	return Esfera.Marco(suelo + Esfera.Arriba(suelo) * (alto + 1), aqui.LookVector)
end

-- Lo que se lleva cada uno de los que pelearon, además del frasco: el poder del jefe y, si es el
-- último, también su arma.
local function premiar(jugador: Player, vencidos: { string }, desde: Vector3)
	local perfil = Perfiles.De(jugador)
	for _, quien in vencidos do
		perfil.Vencidos[quien] = true
		if Enemigos[quien].Final then
			Herramientas.DarArma(jugador, Enemigos[quien].Arma :: string)
		end
		for id, poder in Poderes do
			if poder.De == quien then
				Herramientas.DarPoder(jugador, id, desde)
			end
		end
	end
	Perfiles.Guardar(jugador)
end

-- Una pelea entera, con quien venga después si el jefe tiene más de una parte. Devuelve cuánto
-- tarda en volver, o nada si lo dejaron solo a la mitad y hay que empezar de nuevo.
local function pelea(quien: string, suelo: Vector3, tierra: string): number?
	local arriba = Esfera.Arriba(suelo)
	local centro = suelo + arriba * 3
	local participaron: { [Player]: boolean } = {}
	local vencidos = {}
	local lugar: CFrame? = nil
	while true do
		local miembro = Enemigos[quien]
		local alto = Personajes.Altura(miembro.Diseno)
		local c = Personajes.Crear(miembro.Diseno, lugar or Esfera.Marco(suelo + arriba * (alto + 0.5)))
		if not c then
			return CAIDO
		end
		c.Humanoide.MaxHealth *= Conquista.Debilidad(tierra)
		c.Humanoide.Health = c.Humanoide.MaxHealth
		Avisos.Efecto("Llegada", { Posicion = if lugar then lugar.Position else centro })
		local participantes = Regente.Pelear(c, miembro, centro, lugar ~= nil or miembro.Final)
		if not participantes then
			Avisos.Efecto("Llegada", { Posicion = c.Raiz.Position })
			c.Modelo:Destroy()
			return nil
		end
		for _, jugador in participantes do
			participaron[jugador] = true
		end
		Avisos.Efecto("Derrumbado", { Personaje = c.Modelo })
		table.insert(vencidos, quien)
		local sigue = miembro.Despues
		if sigue then
			lugar = desmontar(c, Personajes.Altura(Enemigos[sigue].Diseno))
			quien = sigue
		else
			task.wait(1.2)
			local lista, suerte = {}, 1
			for jugador in participaron do
				if jugador.Parent then
					table.insert(lista, jugador)
					suerte = math.max(suerte, Bandos.Suerte(jugador))
					task.spawn(premiar, jugador, vencidos, c.Raiz.Position)
				end
			end
			local aqui, ruedo = c.Raiz.Position, c.Raiz.Size.Y * 1.3
			Frascos.Repartir(aqui, #lista, ruedo)
			if miembro.Final then
				Avisos.Decir("El Remendón cayó. Las tierras siguen cosidas, pero ya nadie tira del hilo.")
			else
				local ganador, dueno = Conquista.Vencedor(lista), Conquista.Dueno(tierra)
				if dueno and dueno ~= ganador then
					Frascos.Repartir(aqui, #lista, ruedo * 1.5) -- quitársela a un bando vale el doble
				end
				if miembro.Arma and math.random() < ARMA * suerte then
					Herramientas.SoltarArma(miembro.Arma, aqui)
				end
				Conquista.Disputar(tierra, suelo, ganador)
			end
		end
		task.delay(CAIDO, function()
			Avisos.Efecto("Llegada", { Posicion = c.Raiz.Position })
			c.Modelo:Destroy()
		end)
		if not sigue then
			return CAIDO + miembro.Reaparece
		end
	end
end

local function mantener(quien: string, tierra: string, punto: Vector3, alto: number)
	local suelo = Zonas.Suelo(punto + Esfera.Arriba(punto) * alto, alto + HONDO)
	if not suelo then
		warn("No hay dónde poner a " .. Enemigos[quien].Diseno.Nombre)
		return
	end
	while true do
		if Enemigos[quien].Final then
			Aguja.Esperar(suelo)
		end
		task.wait(pelea(quien, suelo, tierra) or 1)
	end
end

for tierra, territorio in Territorios do
	for _, datos in territorio.Regentes or {} do
		local punto = Planeta.Punto(tierra, datos[1], datos[2])
		task.spawn(mantener, datos[3], tierra, punto, territorio.Alto or ALTO)
	end
end
