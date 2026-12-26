-- Las tierras del planeta: dónde está el centro de cada una, qué tan grande es y
-- qué luz tiene. El Núcleo es el polo norte. Las luces se definen en Cliente/Ambiente.

local Esfera = require(script.Parent.Esfera)

export type Tierra = {
	Nombre: string,
	Continente: string,
	Latitud: number, -- 90 en el polo norte, 0 en el ecuador y -90 en el polo sur
	Longitud: number, -- crece hacia el este
	Radio: number, -- en studs, medido por el suelo
	Luz: string | { string },
	Rumbo: number?, -- si tiene varias luces, hacia dónde empieza la primera
	Direccion: Vector3, -- desde el centro del planeta
}

local CONTINENTES = {
	{
		Nombre = "El Núcleo",
		Tierras = {
			{ Nombre = "El Núcleo", Latitud = 90, Longitud = 0, Radio = 290, Luz = "Encapotado" },
			{ Nombre = "Cumbres del Trueno", Latitud = 56.8, Longitud = 44.8, Radio = 235, Luz = "Tormenta" },
		},
	},
	{
		Nombre = "Metrópolis Rota",
		Tierras = {
			{ Nombre = "Ciudad Doble", Latitud = 37.1, Longitud = 95.8, Radio = 300, Luz = "Dia" },
			{ Nombre = "Ciudad Vigilada", Latitud = 21.1, Longitud = 104.8, Radio = 235, Luz = "Encapotado" },
			{ Nombre = "La Cúspide", Latitud = 20.4, Longitud = 87.1, Radio = 240, Luz = "Manana" },
			{ Nombre = "Bosque de Piedra", Latitud = 32.1, Longitud = 74.7, Radio = 235, Luz = "Dia" },
			{ Nombre = "Colina de los Telones", Latitud = 6.8, Longitud = 110.7, Radio = 225, Luz = "Dorada" },
			{ Nombre = "Colinas Tranquilas", Latitud = 7, Longitud = 95.6, Radio = 225, Luz = "Manana" },
			{ Nombre = "Ciudad Jardín", Latitud = 6, Longitud = 79.9, Radio = 235, Luz = "Dia" },
			{ Nombre = "Ciudad Ley", Latitud = 17.3, Longitud = 68.7, Radio = 235, Luz = "Encapotado" },
			{ Nombre = "Villa Miniatura", Latitud = -4.7, Longitud = 103.5, Radio = 190, Luz = "Manana" },
			{ Nombre = "Patio de Demolición", Latitud = 2.6, Longitud = 66.2, Radio = 185, Luz = "Polvo" },
		},
	},
	{
		Nombre = "Zona Estelar",
		Tierras = {
			{ Nombre = "Ciudad Coraza", Latitud = 23.4, Longitud = 34.5, Radio = 235, Luz = "Dia" },
			{ Nombre = "Dos Pisos", Latitud = 20.6, Longitud = 17.3, Radio = 250, Luz = "Anochecer" },
			{ Nombre = "Llanura Roja", Latitud = 11.1, Longitud = 45.7, Radio = 250, Luz = "Polvo" },
			{ Nombre = "Cementerio de Lunas", Latitud = 8, Longitud = 29, Radio = 245, Luz = "Noche" },
			{ Nombre = "La Mordida", Latitud = -4.6, Longitud = 18.2, Radio = 245, Luz = "Dorada" },
			{ Nombre = "Tierra Sin Terminar", Latitud = -3.5, Longitud = 39.5, Radio = 205, Luz = "Bruma" },
		},
	},
	{
		Nombre = "Mar de Arena",
		Tierras = {
			{ Nombre = "Valle del Plomo", Latitud = 22.1, Longitud = -9.7, Radio = 245, Luz = "Dorada" },
			{ Nombre = "Arena de los Colosos", Latitud = 24, Longitud = -27.7, Radio = 250, Luz = "Mediodia" },
			{ Nombre = "Dunas de la Luna Doble", Latitud = 6.3, Longitud = -2.9, Radio = 260, Luz = "Anochecer" },
			{ Nombre = "Páramo del Tirano", Latitud = 8.7, Longitud = -20, Radio = 250, Luz = "Polvo" },
			{ Nombre = "Tierras Baldías", Latitud = 10, Longitud = -36.8, Radio = 245, Luz = "Dorada" },
			{ Nombre = "Mar Seco", Latitud = -6.2, Longitud = -14.9, Radio = 215, Luz = "Mediodia" },
			{ Nombre = "Valle de los Ecos", Latitud = -3.5, Longitud = -29.9, Radio = 215, Luz = "Mediodia" },
		},
	},
	{
		Nombre = "Reino Maldito",
		Tierras = {
			{ Nombre = "Condado de la Hoguera", Latitud = -25.8, Longitud = -30.1, Radio = 245, Luz = "Niebla" },
			{ Nombre = "Lago de la Espada Rota", Latitud = -32.4, Longitud = -47.2, Radio = 240, Luz = "Manana" },
			{ Nombre = "Reinos del Fin", Latitud = -35.9, Longitud = -13.2, Radio = 285, Luz = "Penumbra" },
			{ Nombre = "La Brasa", Latitud = -45.1, Longitud = -33.6, Radio = 245, Luz = "Penumbra" },
			{ Nombre = "Tierra del Revés", Latitud = -59.2, Longitud = -47.8, Radio = 240, Luz = "Manana" },
		},
	},
	{
		Nombre = "Sur Prohibido",
		Tierras = {
			{ Nombre = "Tierra Rota", Latitud = -66, Longitud = -146.9, Radio = 225, Luz = "Encapotado" },
			{ Nombre = "Tierra de los Que Vuelven", Latitud = -72.2, Longitud = -104.4, Radio = 250, Luz = "Anochecer" },
			{ Nombre = "El Refugio", Latitud = -78.2, Longitud = -155.8, Radio = 150, Luz = "Manana" },
			{ Nombre = "El Orden", Latitud = -68.9, Longitud = 168.1, Radio = 250, Luz = "Bruma" },
			{ Nombre = "El Enjambre", Latitud = -82.4, Longitud = 119.6, Radio = 250, Luz = "Penumbra" },
		},
	},
	{
		Nombre = "Islas del Espíritu",
		Tierras = {
			{ Nombre = "Montaña de los Nueve Maestros", Latitud = 29.6, Longitud = -70.7, Radio = 260, Luz = "Manana" },
			{ Nombre = "Costa de las Mil Islas", Latitud = 26.5, Longitud = -165.1, Radio = 255, Luz = "Dia" },
			{ Nombre = "Isla de las Valientes", Latitud = 3.3, Longitud = -93.8, Radio = 260, Luz = "Dia" },
			{ Nombre = "Archipiélago Tortuga", Latitud = 24.8, Longitud = -124.1, Radio = 250, Luz = "Mediodia" },
			{ Nombre = "El Dormido", Latitud = -5.4, Longitud = -150.4, Radio = 290, Luz = "Dorada" },
			{
				Nombre = "Las Cuatro Horas",
				Latitud = -11,
				Longitud = -118.3,
				Radio = 190,
				Luz = { "Dia", "Anochecer", "Noche", "Manana" },
				Rumbo = 318,
			},
			{ Nombre = "Isla de las Telas", Latitud = -37.6, Longitud = -129.2, Radio = 190, Luz = "Encapotado" },
		},
	},
	{
		Nombre = "Ciudad Sin Sol",
		Tierras = {
			{ Nombre = "Barrio Viejo", Latitud = -29.7, Longitud = 148.7, Radio = 255, Luz = "Noche" },
			{ Nombre = "Ciudad Amurallada", Latitud = -35.9, Longitud = 130.8, Radio = 245, Luz = "Encapotado" },
			{ Nombre = "Cañadas del Asesino", Latitud = -46.4, Longitud = 151.9, Radio = 245, Luz = "Anochecer" },
			{ Nombre = "El Plató", Latitud = -51.6, Longitud = 128.9, Radio = 230, Luz = "Anochecer" },
		},
	},
	{
		Nombre = "Tierra de los Distintos",
		Tierras = {
			{ Nombre = "Corona de los Distintos", Latitud = 17.7, Longitud = 131.2, Radio = 250, Luz = "Dorada" },
			{ Nombre = "Llanura de los Vigías", Latitud = 25.6, Longitud = 147, Radio = 250, Luz = "Dorada" },
			{ Nombre = "Barrio Nuevo", Latitud = 16.3, Longitud = 161.6, Radio = 235, Luz = "Dia" },
			{ Nombre = "Valle de la Academia", Latitud = 9.2, Longitud = 146.8, Radio = 240, Luz = "Dorada" },
			{ Nombre = "El Hueco", Latitud = 1.3, Longitud = 132.4, Radio = 240, Luz = "Encapotado" },
			{ Nombre = "Volcán de Hielo", Latitud = -6.6, Longitud = 146, Radio = 230, Luz = "Polar" },
		},
	},
	{
		Nombre = "Selva Antigua",
		Tierras = {
			{ Nombre = "Valle de los Colmillos", Latitud = 45.4, Longitud = -6.7, Radio = 245, Luz = "Dia" },
			{ Nombre = "Jardín de Gigantes", Latitud = 48.9, Longitud = -29.5, Radio = 240, Luz = "Manana" },
			{ Nombre = "Bosque de los Osos", Latitud = 63.2, Longitud = -42, Radio = 245, Luz = "Encapotado" },
		},
	},
	{
		Nombre = "Frente de Guerra",
		Tierras = {
			{ Nombre = "Tierra Partida", Latitud = 53.6, Longitud = 149.4, Radio = 290, Luz = "Encapotado" },
			{ Nombre = "Campo de Halcones", Latitud = 43.2, Longitud = 127.8, Radio = 235, Luz = "Dia" },
			{ Nombre = "Estado de Hierro", Latitud = 65.1, Longitud = 176.9, Radio = 240, Luz = "Encapotado" },
			{ Nombre = "Las Fraguas", Latitud = 58.7, Longitud = -152.2, Radio = 235, Luz = "Penumbra" },
		},
	},
	{
		Nombre = "Islas sueltas",
		Tierras = {
			{ Nombre = "Isla de Llegada", Latitud = 61.3, Longitud = -102, Radio = 290, Luz = "Dia" },
			{ Nombre = "Mundo Revuelto", Latitud = -6.8, Longitud = -65.2, Radio = 200, Luz = "Dorada" },
			{ Nombre = "Isla Velada", Latitud = -34.5, Longitud = 30, Radio = 165, Luz = "Niebla" },
			{ Nombre = "Isla Repetida", Latitud = -34.6, Longitud = -168.2, Radio = 205, Luz = "Encapotado" },
			{ Nombre = "Provincia en Cuarentena", Latitud = -52.8, Longitud = 74.7, Radio = 205, Luz = "Niebla" },
			{ Nombre = "Los Tres Pretendientes", Latitud = -9.4, Longitud = 177, Radio = 95, Luz = "Manana" },
			{ Nombre = "Colina del Abuelo", Latitud = -29.8, Longitud = 96.1, Radio = 85, Luz = "Dorada" },
			{ Nombre = "Ciudad Charca", Latitud = -26.1, Longitud = 63.9, Radio = 205, Luz = "Dia" },
			{ Nombre = "Archivo de Piedra", Latitud = -34.2, Longitud = -89.1, Radio = 215, Luz = "Encapotado" },
			{ Nombre = "La Luna Habitada", Latitud = -61.4, Longitud = 21, Radio = 185, Luz = "Noche" },
		},
	},
}

local Planeta = {}

Planeta.Tierras = {} :: { Tierra }
for _, continente in CONTINENTES do
	for _, tierra: any in continente.Tierras do
		local latitud, longitud = math.rad(tierra.Latitud), math.rad(tierra.Longitud)
		tierra.Continente = continente.Nombre
		tierra.Direccion = Vector3.new(
			math.cos(latitud) * math.cos(longitud),
			math.sin(latitud),
			-math.cos(latitud) * math.sin(longitud)
		)
		table.insert(Planeta.Tierras, tierra)
	end
end

-- Cuánto falta por el suelo para llegar a una tierra. Es negativo si ya estás en ella.
function Planeta.Falta(tierra: Tierra, punto: Vector3): number
	local coseno = tierra.Direccion:Dot(Esfera.Arriba(punto))
	return math.acos(math.clamp(coseno, -1, 1)) * Esfera.RADIO - tierra.Radio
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

-- Hacia dónde queda un punto desde el centro de una tierra: 0 al norte, 0.25 al este.
function Planeta.Vuelta(tierra: Tierra, punto: Vector3): number
	local norte = Esfera.Plano(Vector3.yAxis, tierra.Direccion).Unit
	local este = norte:Cross(tierra.Direccion)
	return math.atan2(punto:Dot(este), punto:Dot(norte)) / (2 * math.pi) % 1
end

-- El punto al nivel del mar que queda a tantos studs al este y al norte del centro de una tierra.
function Planeta.Punto(nombre: string, este: number, norte: number): Vector3
	for _, tierra in Planeta.Tierras do
		if tierra.Nombre == nombre then
			local alNorte = Esfera.Plano(Vector3.yAxis, tierra.Direccion).Unit
			local rumbo = alNorte:Cross(tierra.Direccion) * este + alNorte * norte
			local lejos = rumbo.Magnitude
			local fuera = CFrame.fromAxisAngle(
				if lejos > 0 then tierra.Direccion:Cross(rumbo).Unit else alNorte,
				lejos / Esfera.RADIO
			) * tierra.Direccion
			return Esfera.CENTRO + fuera * Esfera.RADIO
		end
	end
	error("No hay ninguna tierra que se llame " .. nombre)
end

-- Donde se aparece al entrar al juego.
Planeta.LLEGADA = Vector3.zero
for _, tierra in Planeta.Tierras do
	if tierra.Nombre == "Isla de Llegada" then
		Planeta.LLEGADA = Esfera.CENTRO + tierra.Direccion * Esfera.RADIO
	end
end

return Planeta
