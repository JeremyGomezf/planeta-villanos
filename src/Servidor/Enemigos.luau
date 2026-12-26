-- Toda la gente contra la que se pelea, por su nombre. Cada grupo tiene su archivo, con cómo se
-- ve cada quien y cómo pelea. Las criaturas son mallas con huesos y están en
-- ServerStorage.Criaturas (cómo se rehacen, en el taller).
--
-- Las técnicas son sus ataques propios (ver Tecnicas). "Aviso" es lo que dura la pose antes
-- de pegar: con menos, cuesta más esquivarlas. Dónde aparece cada uno está en Territorios.
local IA = require(script.Parent.IA)
local Personajes = require(script.Parent.Personajes)

export type Miembro = {
	Diseno: Personajes.Diseno,
	Forma: IA.Comportamiento?, -- los jefes pelean a su manera (ver Regente)
	Suero: number?, -- probabilidad de que suelte uno al caer, de 0 a 1
	Arma: string?, -- la que a veces deja a quien no la tenga (ver Compartido/Armas)
	[string]: any,
}

local GRUPOS = { "Banda", "Muertos", "Colosos", "Maquinas", "Nordicos", "Brea", "Titanes", "Monstruos", "Nucleo" }
local EQUIPO = "Enemigos" -- entre ellos no se hacen daño

local Enemigos: { [string]: Miembro } = {}
for _, grupo in GRUPOS do
	for quien, miembro in require(script.Parent[grupo]) :: any do
		miembro.Diseno.Equipo = EQUIPO
		Enemigos[quien] = miembro
	end
end

return Enemigos
