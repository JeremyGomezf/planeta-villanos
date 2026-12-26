-- Cómo pelea un jefe: elige a quién atacar, combina sus técnicas, pide ayuda, se enfurece
-- cuando le queda poca vida y tiene más vida cuantos más jugadores lo enfrentan.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Cuerpo = require(Compartido:WaitForChild("Cuerpo"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Avisos = require(script.Parent.Avisos)
local Banda = require(script.Parent.Banda)
local Combatiente = require(script.Parent.Combatiente)
local IA = require(script.Parent.IA)
local Personajes = require(script.Parent.Personajes)
local Tecnicas = require(script.Parent.Tecnicas)

type Combatiente = Combatiente.Combatiente

local DESPIERTA = 55 -- a esta distancia nota a quien se acerca
local ARENA = 100 -- lo más que se aleja de su lugar
local CERCA = 9 -- a esta distancia ya no camina hacia su rival
local OLVIDA = 25 -- segundos sin rivales para volver a su sitio y curarse: da tiempo a morir y regresar
local INSISTE = 7 -- segundos que persigue al mismo antes de elegir otra vez
local APURO = 0.7 -- furioso, descansa y recarga en este porcentaje del tiempo

local PEDIR_AYUDA = { Pose = "Llamar", Sonido = "Llaves", Aviso = 0.9, Recuperacion = 0.4 }
local ENFURECERSE = { Pose = "Desatar", Sonido = "Furia", Aviso = 0.9, Recuperacion = 0.3 }

local Regente = {}

local function humear(c: Combatiente): ParticleEmitter
	local humo = Instance.new("ParticleEmitter")
	humo.Enabled = false
	humo.Texture = "rbxasset://textures/particles/smoke_main.dds"
	humo.Color = ColorSequence.new(Color3.fromRGB(28, 28, 32))
	humo.Size = NumberSequence.new(2.4, 5)
	humo.Transparency = NumberSequence.new(0.5, 1)
	humo.Speed = NumberRange.new(3, 6)
	humo.Lifetime = NumberRange.new(0.6, 1.1)
	humo.Rate = 18
	humo.SpreadAngle = Vector2.new(40, 40)
	humo.Parent = c.Modelo:FindFirstChild("UpperTorso")
	return humo
end

-- Pelea hasta morir. Devuelve a los jugadores que participaron.
function Regente.Pelear(c: Combatiente, miembro: Banda.Miembro, centro: Vector3): { Player }
	local cuerpo, ir = Cuerpo.De(c.Modelo), IA.Rumbo(c)
	local vida = c.Humanoide.MaxHealth
	local humo = humear(c)
	local furioso, despierto = false, false
	local ayudas = 0
	local ayudantes: { Combatiente } = {}
	local vistoA = os.clock()
	local rival: Combatiente?, cambiaA = nil, 0
	local descansaHasta = 0

	-- Los que están en su arena, del más cercano al más lejano.
	local function rivales(): { Combatiente }
		local lista = {}
		for _, otro in Combatiente.Rivales(c) do
			if (otro.Raiz.Position - centro).Magnitude < ARENA then
				table.insert(lista, otro)
			end
		end
		table.sort(lista, function(a, b)
			return (a.Raiz.Position - c.Raiz.Position).Magnitude < (b.Raiz.Position - c.Raiz.Position).Magnitude
		end)
		return lista
	end

	local function despedir()
		for _, ayudante in ayudantes do
			if Combatiente.Vivo(ayudante) then
				ayudante.Humanoide.Health = 0
			end
		end
		table.clear(ayudantes)
	end

	local function calmarse()
		despedir()
		despierto, furioso, ayudas = false, false, 0
		humo.Enabled = false
		table.clear(c.Atacantes)
		c.Humanoide.MaxHealth = vida
		c.Humanoide.Health = vida
		c.Resiste = c.Aguante
	end

	-- Al entrar otro jugador a la pelea gana vida, sin cambiar la parte que le queda.
	local function crecer()
		local cuantos = 0
		for jugador in c.Atacantes do
			if jugador.Parent then
				cuantos += 1
			end
		end
		local maxima = vida + miembro.VidaPorJugador * math.max(cuantos - 1, 0)
		if maxima > c.Humanoide.MaxHealth then
			local parte = c.Humanoide.Health / c.Humanoide.MaxHealth
			c.Humanoide.MaxHealth = maxima
			c.Humanoide.Health = parte * maxima
		end
	end

	local function pedirAyuda()
		ayudas += 1
		if not Tecnicas.Avisar(c, PEDIR_AYUDA) then
			return
		end
		for i, quien in miembro.Refuerzos do
			local giro = 2 * math.pi * (i + math.random()) / #miembro.Refuerzos
			local punto = (Esfera.Marco(centro) * CFrame.Angles(0, giro, 0) * CFrame.new(0, 0, 38)).Position
			local suelo = Zonas.Suelo(punto + Esfera.Arriba(punto) * 6, 16)
			local lugar = if suelo then suelo + Esfera.Arriba(suelo) * 3.5 else centro
			local ayudante = Personajes.Crear(Banda[quien].Diseno, Esfera.Marco(lugar, centro - lugar))
			if ayudante then
				Avisos.Efecto("Llegada", { Posicion = lugar })
				table.insert(ayudantes, ayudante)
				local forma = table.clone(Banda[quien].Forma :: IA.Comportamiento)
				forma.Radio, forma.Correa = ARENA, ARENA * 1.3
				forma.Centro = function()
					return centro
				end
				IA.Pelear(ayudante, forma)
				ayudante.Humanoide.Died:Once(function()
					task.wait(4)
					ayudante.Modelo:Destroy()
				end)
			end
		end
	end

	local function atacar(lista: { Combatiente })
		local cerca = lista[1]
		if not rival or not table.find(lista, rival) or os.clock() > cambiaA then
			rival, cambiaA = cerca, os.clock() + INSISTE
		end
		local objetivo = (rival :: Combatiente).Raiz
		-- A quien se le pega al cuerpo no lo ignora por perseguir a otro.
		if Esfera.Hacia(c.Raiz.Position, cerca.Raiz.Position).Magnitude < CERCA then
			objetivo = cerca.Raiz
		end
		local distancia = Esfera.Hacia(c.Raiz.Position, objetivo.Position).Magnitude
		local tecnica = nil
		if os.clock() >= descansaHasta then
			local lejano = lista[#lista].Raiz
			local aLoLejos = Esfera.Hacia(c.Raiz.Position, lejano.Position).Magnitude
			tecnica = Tecnicas.Elegir(c, miembro.Tecnicas, distancia)
			local otra = Tecnicas.Elegir(c, miembro.Tecnicas, aLoLejos)
			if otra and otra.AlMasLejano and (not tecnica or math.random() < 0.35) then
				tecnica, objetivo = otra, lejano
			end
		end
		if tecnica then
			Tecnicas.Usar(c, tecnica, objetivo)
			if furioso and tecnica.Repite and Estado.Libre(c.Modelo) then
				Tecnicas.Usar(c, tecnica, objetivo)
			end
			local prisa = if furioso then APURO else 1
			c.Listas[tecnica] = Estado.Ahora() + tecnica.Enfriamiento * prisa
			descansaHasta = os.clock() + miembro.Descanso * prisa
		elseif distancia > CERCA then
			ir(objetivo.Position)
		else
			cuerpo.Destino, cuerpo.Direccion = nil, Vector3.zero
			cuerpo.Mirar = Esfera.Hacia(c.Raiz.Position, objetivo.Position)
		end
	end

	while Combatiente.Vivo(c) do
		cuerpo.Mirar = nil
		local lista = rivales()
		if not despierto then
			local cerca = lista[1]
			despierto = Estado.Ahora() - c.MomentoAtacado < 1
				or (cerca ~= nil and (cerca.Raiz.Position - c.Raiz.Position).Magnitude < DESPIERTA)
			vistoA = os.clock()
		end
		if not despierto or #lista == 0 then
			if despierto and os.clock() - vistoA > OLVIDA then
				calmarse()
			end
			if (not despierto or os.clock() - vistoA > 3) and (centro - c.Raiz.Position).Magnitude > 8 then
				ir(centro)
			end
		else
			vistoA = os.clock()
			crecer()
			if Estado.Libre(c.Modelo) then
				local parte = c.Humanoide.Health / c.Humanoide.MaxHealth
				if parte < miembro.Furioso and not furioso then
					furioso = true
					humo.Enabled = true
					Tecnicas.Avisar(c, ENFURECERSE)
				elseif miembro.Ayuda[ayudas + 1] and parte < miembro.Ayuda[ayudas + 1] then
					pedirAyuda()
				else
					atacar(lista)
				end
			end
		end
		task.wait(0.1)
	end

	humo.Enabled = false
	despedir()
	local participantes = {}
	for jugador in c.Atacantes do
		if jugador.Parent then
			table.insert(participantes, jugador)
		end
	end
	return participantes
end

return Regente
