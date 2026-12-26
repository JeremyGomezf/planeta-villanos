-- Los ataques propios de los enemigos y los jefes. Todos avisan con una pose antes de pegar.
-- Los números de cada uno están con su gente (ver Enemigos); lo que hace cada pieza, en Formas.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Cuerpo = require(Compartido:WaitForChild("Cuerpo"))
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Estado = require(Compartido:WaitForChild("Estado"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Avisos = require(script.Parent.Avisos)
local Combatiente = require(script.Parent.Combatiente)
local Formas = require(script.Parent.Formas)

type Combatiente = Combatiente.Combatiente

export type Tecnica = {
	Pieza: string,
	Pose: string, -- ver Cliente/Poses
	Aviso: number, -- lo que dura la pose antes de pegar
	Recuperacion: number, -- lo que tarda en poder hacer otra cosa
	Enfriamiento: number,
	Desde: number?, -- a qué distancia del rival la usa
	Hasta: number,
	Dano: number,
	[string]: any,
}

local FIJO = 0.22 -- en lo último del aviso ya no gira: ahí se le puede esquivar

local Tecnicas = {}

-- Una que ya esté lista y sirva a esa distancia, al azar.
function Tecnicas.Elegir(c: Combatiente, lista: { Tecnica }, distancia: number): Tecnica?
	local ahora = Estado.Ahora()
	local posibles = {}
	for _, t in lista do
		if distancia >= (t.Desde or 0) and distancia <= t.Hasta and ahora >= (c.Listas[t] or 0) then
			table.insert(posibles, t)
		end
	end
	return if #posibles > 0 then posibles[math.random(#posibles)] else nil
end

-- Se planta, hace la pose y sigue al rival con la vista. Dice si llegó al final sin que lo
-- interrumpieran.
function Tecnicas.Avisar(c: Combatiente, t: { [string]: any }, objetivo: BasePart?): boolean
	local cuerpo = Cuerpo.De(c.Modelo)
	local marca = c.Interrupciones
	cuerpo.Destino, cuerpo.Direccion = nil, Vector3.zero
	Combatiente.Exponer(c)
	Combatiente.Poner(c, "OcupadoHasta", t.Aviso + t.Recuperacion)
	Avisos.Efecto("Tecnica", {
		Personaje = c.Modelo,
		Pose = t.Pose,
		Aviso = t.Aviso,
		Sonido = t.Sonido,
		Lanza = if t.Pieza == "Lanzamiento" then t.Que else nil,
		Color = if t.Pieza == "Haz" then t.Color else nil,
		Radio = t.Radio,
	})
	local pega = os.clock() + t.Aviso
	while os.clock() < pega do
		if c.Interrupciones ~= marca or not Combatiente.Vivo(c) then
			cuerpo.Mirar = nil
			return false
		end
		if objetivo and pega - os.clock() > FIJO then
			local hacia = Esfera.Hacia(c.Raiz.Position, objetivo.Position)
			cuerpo.Mirar = if hacia.Magnitude > 1 then hacia.Unit else cuerpo.Mirar
		end
		RunService.Heartbeat:Wait()
	end
	return true
end

-- Hace la técnica de principio a fin.
function Tecnicas.Usar(c: Combatiente, t: Tecnica, objetivo: BasePart)
	local cuerpo = Cuerpo.De(c.Modelo)
	c.Listas[t] = Estado.Ahora() + t.Enfriamiento
	if Tecnicas.Avisar(c, t, objetivo) then
		local marca = c.Interrupciones
		Formas[t.Pieza](c, t, {
			Desde = Zonas.Parado(c.Modelo),
			Hacia = Esfera.Frente(c.Raiz.CFrame, Esfera.Arriba(c.Raiz.Position)),
			Hasta = objetivo.Position,
			Rival = objetivo,
		})
		local fin = os.clock() + t.Recuperacion
		while os.clock() < fin and c.Interrupciones == marca and Combatiente.Vivo(c) do
			RunService.Heartbeat:Wait()
		end
	end
	cuerpo.Mirar = nil
end

return Tecnicas
