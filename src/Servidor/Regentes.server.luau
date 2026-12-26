-- Los jefes de cada continente: dónde está cada uno y qué dejan al caer.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Compartido = ReplicatedStorage:WaitForChild("Compartido")
local Esfera = require(Compartido:WaitForChild("Esfera"))
local Planeta = require(Compartido:WaitForChild("Planeta"))
local Zonas = require(Compartido:WaitForChild("Zonas"))
local Avisos = require(script.Parent.Avisos)
local Banda = require(script.Parent.Banda)
local Frascos = require(script.Parent.Frascos)
local Personajes = require(script.Parent.Personajes)
local Regente = require(script.Parent.Regente)

local CAIDO = 6 -- segundos que se queda el cuerpo en el suelo
local TECHO = 60 -- desde qué altura se busca el suelo; más arriba cuelga la otra ciudad

-- En studs al este y al norte del centro de su tierra. Necesitan una plaza grande.
local REGENTES = {
	{ Quien = "Casero", Tierra = "Ciudad Doble", Este = 174, Norte = -132 },
}

local function mantener(datos: { [string]: any })
	local miembro = Banda[datos.Quien]
	local punto = Planeta.Punto(datos.Tierra, datos.Este, datos.Norte)
	local suelo = Zonas.Suelo(punto + Esfera.Arriba(punto) * TECHO, TECHO + 30)
	if not suelo then
		warn("No hay dónde poner a " .. miembro.Diseno.Nombre)
		return
	end
	local arriba = Esfera.Arriba(suelo)
	while true do
		local alto = miembro.Diseno.Aspecto.Alto * 4
		local c = Personajes.Crear(miembro.Diseno, Esfera.Marco(suelo + arriba * alto))
		if not c then
			return
		end
		Avisos.Efecto("Llegada", { Posicion = suelo + arriba * 3 })
		local participantes = Regente.Pelear(c, miembro, suelo + arriba * 3)
		Avisos.Efecto("Derrumbado", { Personaje = c.Modelo })
		task.wait(1.2)
		if #participantes > 0 then
			Frascos.Repartir(c.Raiz.Position, #participantes)
		end
		task.wait(CAIDO)
		Avisos.Efecto("Llegada", { Posicion = c.Raiz.Position })
		c.Modelo:Destroy()
		task.wait(miembro.Reaparece)
	end
end

for _, datos in REGENTES do
	task.spawn(mantener, datos)
end
