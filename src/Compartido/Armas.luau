-- Las armas. Se sacan de la barra de Roblox y, mientras están en la mano, cambian los golpes.
-- Los números que no se digan aquí son los de pelear a puño limpio (ver Ajustes.Golpe).
local Ajustes = require(script.Parent.Ajustes)

export type Arma = {
	Nombre: string,
	Resumen: string, -- lo muestra Roblox al pasar el ratón por su casilla
	Objeto: string, -- su malla, en ServerStorage.Objetos
	Agarre: CFrame, -- dónde queda respecto a la mano, que mira hacia abajo con el brazo suelto
	Golpes: string, -- con qué poses pega (ver Cliente/Poses)
	CajaRemate: Vector3?, -- lo que alcanza el cuarto golpe, si no es lo mismo
	RompeGuardia: boolean?, -- el cuarto golpe
	Aguanta: boolean?, -- con ella se bloquea hasta lo que rompe la guardia
	[string]: any,
}

-- Las mallas están de pie, con el mango hacia abajo. Con el brazo suelto apuntan hacia delante.
local POR_EL_MANGO = CFrame.new(0, -0.3, 0) * CFrame.Angles(math.rad(-90), 0, 0)

local Todas: { [string]: Arma } = {
	Hacha = {
		Nombre = "Hacha de Escarcha",
		Resumen = "Pega fuerte y lento. El cuarto golpe rompe la guardia",
		Objeto = "Hacha",
		Agarre = POR_EL_MANGO * CFrame.new(0, 1, 0),
		Golpes = "Hachazo",
		Dano = { 4, 4, 5, 6 },
		Preparacion = 0.22,
		Intervalo = 0.44,
		Caja = Vector3.new(9, 8, 9),
		RompeGuardia = true,
	},
	Lanza = {
		Nombre = "Lanza de Valquiria",
		Resumen = "Alcanza lejos, pero solo al frente",
		Objeto = "Lanza",
		Agarre = POR_EL_MANGO * CFrame.new(0, 0.8, 0),
		Golpes = "Lanzazo",
		Dano = { 3, 3, 3, 5 },
		Caja = Vector3.new(4, 7, 14),
	},
	Martillo = {
		Nombre = "Martillo del Trueno",
		Resumen = "Muy lento. El cuarto golpe alcanza a todos los de alrededor",
		Objeto = "Martillo",
		Agarre = POR_EL_MANGO * CFrame.new(0, 1.1, 0),
		Golpes = "Hachazo",
		Dano = { 5, 5, 5, 7 },
		Preparacion = 0.26,
		Intervalo = 0.52,
		Pausa = 1.4,
		CajaRemate = Vector3.new(16, 10, 13),
	},
	EscudoLuna = {
		Nombre = "Escudo de Media Luna",
		Resumen = "Con él, la guardia aguanta lo que sea",
		Objeto = "EscudoLuna",
		Agarre = CFrame.new(0.5, 0, 0) * CFrame.Angles(0, math.rad(-90), 0),
		Golpes = "Cuchillada",
		Dano = { 3, 3, 3, 4 },
		Aguanta = true,
	},
	Aguja = {
		Nombre = "Aguja del Remendón",
		Resumen = "Larga y ligera. El cuarto golpe rompe la guardia",
		Objeto = "Aguja",
		Agarre = POR_EL_MANGO * CFrame.new(0, 1.3, 0) * CFrame.Angles(math.rad(137), 0, 0), -- viene inclinada
		Golpes = "Lanzazo",
		Dano = { 4, 4, 4, 6 },
		Caja = Vector3.new(5, 7, 13),
		RompeGuardia = true,
	},
}
for _, arma in Todas do
	setmetatable(arma, { __index = Ajustes.Golpe })
end

local Armas = { Todas = Todas }

-- La que tiene en la mano.
function Armas.De(modelo: Model): Arma?
	local herramienta = modelo:FindFirstChildOfClass("Tool")
	return if herramienta then Todas[herramienta:GetAttribute("Arma") or ""] else nil
end

-- Los números de sus golpes, con arma o sin ella.
function Armas.Golpe(modelo: Model): typeof(Ajustes.Golpe)
	return Armas.De(modelo) :: any or Ajustes.Golpe
end

-- Lo que alcanza un golpe y a qué altura. "Abajo" es el remate desde el aire.
function Armas.Caja(modelo: Model, combo: number, tipo: string): (Vector3, number)
	local golpe = Armas.Golpe(modelo) :: any
	if tipo == "Abajo" then
		return golpe.CajaAbajo, golpe.AlturaAbajo
	end
	return if combo == 4 then golpe.CajaRemate or golpe.Caja else golpe.Caja, 0
end

return Armas
