-- Las tierras del planeta: dónde está el centro de cada una, qué tan grande es y
-- qué luz tiene. El norte es -Z. Las luces se definen en Cliente/Ambiente.

export type Tierra = {
	Nombre: string,
	Continente: string,
	X: number,
	Z: number,
	Radio: number,
	Luz: string | { string },
}

local CONTINENTES = {
	{
		Nombre = "El Núcleo",
		Tierras = {
			{ Nombre = "El Núcleo", X = 0, Z = 0, Radio = 290, Luz = "Encapotado" },
			{ Nombre = "Cumbres del Trueno", X = 474, Z = -718, Radio = 235, Luz = "Tormenta" },
		},
	},
	{
		Nombre = "Metrópolis Rota",
		Tierras = {
			{ Nombre = "Ciudad Doble", X = -45, Z = -1100, Radio = 300, Luz = "Dia" },
			{ Nombre = "Ciudad Vigilada", X = -366, Z = -1474, Radio = 235, Luz = "Encapotado" },
			{ Nombre = "La Cúspide", X = 72, Z = -1585, Radio = 240, Luz = "Manana" },
			{ Nombre = "Bosque de Piedra", X = 410, Z = -1308, Radio = 235, Luz = "Dia" },
			{ Nombre = "Colina de los Telones", X = -616, Z = -1814, Radio = 225, Luz = "Dorada" },
			{ Nombre = "Colinas Tranquilas", X = -213, Z = -1903, Radio = 225, Luz = "Manana" },
			{ Nombre = "Ciudad Jardín", X = 201, Z = -2003, Radio = 235, Luz = "Dia" },
			{ Nombre = "Ciudad Ley", X = 534, Z = -1724, Radio = 235, Luz = "Encapotado" },
			{ Nombre = "Villa Miniatura", X = -488, Z = -2173, Radio = 190, Luz = "Manana" },
			{ Nombre = "Patio de Demolición", X = 560, Z = -2138, Radio = 185, Luz = "Polvo" },
		},
	},
	{
		Nombre = "Zona Estelar",
		Tierras = {
			{ Nombre = "Ciudad Coraza", X = 953, Z = -1070, Radio = 235, Luz = "Dia" },
			{ Nombre = "Dos Pisos", X = 1223, Z = -715, Radio = 250, Luz = "Anochecer" },
			{ Nombre = "Llanura Roja", X = 1099, Z = -1496, Radio = 250, Luz = "Polvo" },
			{ Nombre = "Cementerio de Lunas", X = 1391, Z = -1144, Radio = 245, Luz = "Noche" },
			{ Nombre = "La Mordida", X = 1831, Z = -1043, Radio = 245, Luz = "Dorada" },
			{ Nombre = "Tierra Sin Terminar", X = 1531, Z = -1544, Radio = 205, Luz = "Bruma" },
		},
	},
	{
		Nombre = "Mar de Arena",
		Tierras = {
			{ Nombre = "Valle del Plomo", X = 1416, Z = -127, Radio = 245, Luz = "Dorada" },
			{ Nombre = "Arena de los Colosos", X = 1471, Z = 328, Radio = 250, Luz = "Mediodia" },
			{ Nombre = "Dunas de la Luna Doble", X = 1786, Z = -418, Radio = 260, Luz = "Anochecer" },
			{ Nombre = "Páramo del Tirano", X = 1837, Z = 47, Radio = 250, Luz = "Polvo" },
			{ Nombre = "Tierras Baldías", X = 1891, Z = 497, Radio = 245, Luz = "Dorada" },
			{ Nombre = "Mar Seco", X = 2201, Z = -182, Radio = 215, Luz = "Mediodia" },
			{ Nombre = "Valle de los Ecos", X = 2219, Z = 236, Radio = 215, Luz = "Mediodia" },
		},
	},
	{
		Nombre = "Reino Maldito",
		Tierras = {
			{ Nombre = "Condado de la Hoguera", X = 1028, Z = 777, Radio = 245, Luz = "Niebla" },
			{ Nombre = "Lago de la Espada Rota", X = 701, Z = 1082, Radio = 240, Luz = "Manana" },
			{ Nombre = "Reinos del Fin", X = 1465, Z = 988, Radio = 285, Luz = "Penumbra" },
			{ Nombre = "La Brasa", X = 1092, Z = 1304, Radio = 245, Luz = "Penumbra" },
			{ Nombre = "Tierra del Revés", X = 1015, Z = 1745, Radio = 240, Luz = "Manana" },
		},
	},
	{
		Nombre = "Sur Prohibido",
		Tierras = {
			{ Nombre = "Tierra Rota", X = 21, Z = 1431, Radio = 225, Luz = "Encapotado" },
			{ Nombre = "Tierra de los Que Vuelven", X = 412, Z = 1625, Radio = 250, Luz = "Anochecer" },
			{ Nombre = "El Refugio", X = 62, Z = 1767, Radio = 150, Luz = "Manana" },
			{ Nombre = "El Orden", X = -303, Z = 1767, Radio = 250, Luz = "Bruma" },
			{ Nombre = "El Enjambre", X = -6, Z = 2126, Radio = 250, Luz = "Penumbra" },
		},
	},
	{
		Nombre = "Islas del Espíritu",
		Tierras = {
			{ Nombre = "Montaña de los Nueve Maestros", X = -533, Z = 1181, Radio = 260, Luz = "Manana" },
			{ Nombre = "Costa de las Mil Islas", X = -1402, Z = 749, Radio = 255, Luz = "Dia" },
			{ Nombre = "Isla de las Valientes", X = -940, Z = 1887, Radio = 260, Luz = "Dia" },
			{ Nombre = "Archipiélago Tortuga", X = -1136, Z = 1288, Radio = 250, Luz = "Mediodia" },
			{ Nombre = "El Dormido", X = -2055, Z = 722, Radio = 290, Luz = "Dorada" },
			{ Nombre = "Las Cuatro Horas", X = -1503, Z = 1680, Radio = 190, Luz = { "Dia", "Anochecer", "Noche", "Manana" } },
			{ Nombre = "Isla de las Telas", X = -1843, Z = 1289, Radio = 190, Luz = "Encapotado" },
		},
	},
	{
		Nombre = "Ciudad Sin Sol",
		Tierras = {
			{ Nombre = "Barrio Viejo", X = -1204, Z = 167, Radio = 255, Luz = "Noche" },
			{ Nombre = "Ciudad Amurallada", X = -1380, Z = -242, Radio = 245, Luz = "Encapotado" },
			{ Nombre = "Cañadas del Asesino", X = -1665, Z = 187, Radio = 245, Luz = "Anochecer" },
			{ Nombre = "El Plató", X = -1808, Z = -222, Radio = 230, Luz = "Anochecer" },
		},
	},
	{
		Nombre = "Tierra de los Distintos",
		Tierras = {
			{ Nombre = "Corona de los Distintos", X = -900, Z = -1188, Radio = 250, Luz = "Dorada" },
			{ Nombre = "Llanura de los Vigías", X = -1144, Z = -801, Radio = 250, Luz = "Dorada" },
			{ Nombre = "Barrio Nuevo", X = -1595, Z = -808, Radio = 235, Luz = "Dia" },
			{ Nombre = "Valle de la Academia", X = -1373, Z = -1186, Radio = 240, Luz = "Dorada" },
			{ Nombre = "El Hueco", X = -1147, Z = -1568, Radio = 240, Luz = "Encapotado" },
			{ Nombre = "Volcán de Hielo", X = -1579, Z = -1563, Radio = 230, Luz = "Polar" },
		},
	},
	{
		Nombre = "Selva Antigua",
		Tierras = {
			{ Nombre = "Valle de los Colmillos", X = 817, Z = -244, Radio = 245, Luz = "Dia" },
			{ Nombre = "Jardín de Gigantes", X = 887, Z = 183, Radio = 240, Luz = "Manana" },
			{ Nombre = "Bosque de los Osos", X = 528, Z = 422, Radio = 245, Luz = "Encapotado" },
		},
	},
	{
		Nombre = "Frente de Guerra",
		Tierras = {
			{ Nombre = "Tierra Partida", X = -670, Z = -227, Radio = 290, Luz = "Encapotado" },
			{ Nombre = "Campo de Halcones", X = -548, Z = -689, Radio = 235, Luz = "Dia" },
			{ Nombre = "Estado de Hierro", X = -595, Z = 256, Radio = 240, Luz = "Encapotado" },
			{ Nombre = "Las Fraguas", X = -801, Z = 632, Radio = 235, Luz = "Penumbra" },
		},
	},
	{
		Nombre = "Islas sueltas",
		Tierras = {
			{ Nombre = "Isla de Llegada", X = 0, Z = 790, Radio = 290, Luz = "Dia" },
			{ Nombre = "Mundo Revuelto", X = 1594, Z = 1578, Radio = 200, Luz = "Dorada" },
			{ Nombre = "Isla Velada", X = 2034, Z = 1004, Radio = 165, Luz = "Niebla" },
			{ Nombre = "Isla Repetida", X = -2236, Z = 133, Radio = 205, Luz = "Encapotado" },
			{ Nombre = "Provincia en Cuarentena", X = -2141, Z = -659, Radio = 205, Luz = "Niebla" },
			{ Nombre = "Los Tres Pretendientes", X = -1995, Z = -1062, Radio = 95, Luz = "Manana" },
			{ Nombre = "Colina del Abuelo", X = -1031, Z = -2023, Radio = 85, Luz = "Dorada" },
			{ Nombre = "Ciudad Charca", X = 2060, Z = -2060, Radio = 205, Luz = "Dia" },
			{ Nombre = "Archivo de Piedra", X = -2060, Z = 2060, Radio = 215, Luz = "Encapotado" },
			{ Nombre = "La Luna Habitada", X = 2060, Z = 2060, Radio = 185, Luz = "Noche" },
		},
	},
}

local Planeta = {}

-- Más allá de esta distancia del centro, el mar da la vuelta al otro lado.
Planeta.BORDE = 2620

-- Donde se aparece al entrar al juego.
Planeta.LLEGADA = Vector3.new(0, 0, 790)

Planeta.Tierras = {} :: { Tierra }
for _, continente in CONTINENTES do
	for _, tierra: any in continente.Tierras do
		tierra.Continente = continente.Nombre
		table.insert(Planeta.Tierras, tierra)
	end
end

-- Cuánto falta para llegar a una tierra. Es negativo si ya estás en ella.
function Planeta.Falta(tierra: Tierra, punto: Vector3): number
	return math.sqrt((punto.X - tierra.X) ^ 2 + (punto.Z - tierra.Z) ^ 2) - tierra.Radio
end

-- La tierra que pisas o, en el mar, la más cercana.
function Planeta.En(punto: Vector3): Tierra
	local mejor, menor = Planeta.Tierras[1], math.huge
	for _, tierra in Planeta.Tierras do
		local falta = Planeta.Falta(tierra, punto)
		if falta < menor then
			mejor, menor = tierra, falta
		end
	end
	return mejor
end

return Planeta
