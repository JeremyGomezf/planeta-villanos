-- La banda de El Casero: tras el choque de mundos se quedó con todos los edificios de
-- Metrópolis Rota y manda a su gente a cobrar el alquiler. Aquí está cómo se ve cada uno y
-- cómo pelea. Las caras y la ropa las hizo Roblox: cualquier juego puede usarlas.
--
-- Las técnicas son sus ataques propios (ver Tecnicas). "Aviso" es lo que dura la pose antes
-- de pegar: con menos, cuesta más esquivarlas.
local IA = require(script.Parent.IA)
local Personajes = require(script.Parent.Personajes)

local Ropa = Enum.AccessoryType

export type Miembro = {
	Diseno: Personajes.Diseno,
	Forma: IA.Comportamiento?, -- los jefes pelean a su manera (ver Regente)
	Suero: number?, -- probabilidad de que suelte uno al caer, de 0 a 1
	[string]: any,
}

local EQUIPO = "Banda"

local Banda: { [string]: Miembro } = {
	-- Pega de cerca. Solo es poca cosa, cae con dos combos; el peligro es que vengan varios.
	Cobrador = {
		Diseno = {
			Nombre = "Cobrador",
			Equipo = EQUIPO,
			Vida = 26,
			Velocidad = 21,
			Fuerza = 0.8,
			Aspecto = {
				Piel = Color3.fromRGB(205, 160, 125),
				Cabeza = 13692956122,
				Pantalon = 129459077,
				Sombrero = 113329705,
				Ropa = { { 8516638468, Ropa.Jacket } },
				EnLaMano = { Objeto = "Maletin", Mano = "LeftHand", Agarre = CFrame.new(0, -0.8, 0) },
			},
		},
		Forma = {
			Radio = 45,
			Correa = 120,
			Descanso = 2,
			Bloquea = 0.25,
			Ronda = 12,
		},
		Suero = 0.08,
	},

	-- Se queda lejos y tira ladrillos.
	Ladrillero = {
		Diseno = {
			Nombre = "Ladrillero",
			Equipo = EQUIPO,
			Vida = 26,
			Velocidad = 20,
			Fuerza = 0.8,
			Aspecto = {
				Piel = Color3.fromRGB(226, 180, 140),
				Cabeza = 13822758815,
				Pantalon = 129458426,
				Sombrero = 11844853,
				Ropa = { { 7178744611, Ropa.Shirt } },
				EnLaMano = { Objeto = "Ladrillo", Mano = "RightHand", Agarre = CFrame.new(0, -0.35, 0) },
			},
		},
		Forma = {
			Radio = 60,
			Correa = 120,
			Descanso = 1.2,
			Bloquea = 0,
			Ronda = 30,
			Distante = true,
			Tecnicas = {
				{
					Pieza = "Lanzamiento",
					Pose = "TirarLadrillo",
					Que = "Ladrillo",
					Aviso = 0.5,
					Recuperacion = 0.5,
					Enfriamiento = 3,
					Desde = 9,
					Hasta = 55,
					Velocidad = 60,
					Radio = 4,
					Dano = 9,
					Aturdir = 0.35,
					Lejos = 14,
				},
			},
		},
		Suero = 0.08,
	},

	-- Grande y lento. Aguanta los golpes sin inmutarse y su mazazo no se puede bloquear.
	Portero = {
		Diseno = {
			Nombre = "Portero",
			Equipo = EQUIPO,
			Vida = 90,
			Velocidad = 15,
			Aguante = 26,
			Quiebre = 1.6,
			Aspecto = {
				Piel = Color3.fromRGB(150, 105, 75),
				Cabeza = 74295716469720,
				Pantalon = 129459077,
				Lentes = 51245241,
				Ropa = { { 7192549218, Ropa.Jacket } },
				Alto = 1.3,
				Ancho = 1.35,
			},
		},
		Forma = {
			Radio = 45,
			Correa = 120,
			Descanso = 1.6,
			Bloquea = 0,
			Ronda = 13,
			Tecnicas = {
				{
					Pieza = "Barrido",
					Pose = "Mazazo",
					Aviso = 0.7,
					Recuperacion = 0.7,
					Enfriamiento = 5,
					Hasta = 8,
					Radio = 9,
					Angulo = 110,
					Grieta = 5,
					Dano = 11,
					Derribo = 1.6,
					Lejos = 34,
					Arriba = 22,
					RompeGuardia = true,
				},
			},
		},
		Suero = 0.2,
	},

	-- El Regente de Metrópolis Rota.
	Casero = {
		Diseno = {
			Nombre = "El Casero",
			Equipo = EQUIPO,
			Vida = 650,
			Velocidad = 15,
			Aguante = 110,
			Quiebre = 3.2,
			Gigante = true,
			Giro = 5,
			SeLeeDe = 100,
			Zancada = 7.5,
			Aspecto = {
				Piel = Color3.fromRGB(214, 170, 138),
				Cabeza = 85263717490387,
				Pantalon = 129459077,
				Sombrero = 80275296,
				Ropa = { { 9112474888, Ropa.TShirt }, { 8516648620, Ropa.Jacket } },
				Alto = 2.1,
				Ancho = 1.75,
				TamanoCabeza = 1.5,
				Esbelto = 0.5,
				EnLaMano = { Objeto = "Manojo", Mano = "RightHand", Agarre = CFrame.new(0, -1.7, 0) },
			},
		},
		VidaPorJugador = 350, -- la que gana por cada jugador de más que lo enfrenta
		Descanso = 1.1, -- entre un ataque y el siguiente
		Ayuda = { 0.66, 0.33 }, -- con qué parte de su vida llama a sus cobradores
		Refuerzos = { "Cobrador", "Cobrador" },
		Furioso = 0.5, -- desde qué parte de su vida ataca más seguido y embiste dos veces
		Reaparece = 180,
		Tecnicas = {
			{ -- barre a su alrededor con el manojo de llaves
				Pieza = "Barrido",
				Pose = "Manojo",
				Sonido = "Llaves",
				Aviso = 0.6,
				Recuperacion = 0.8,
				Enfriamiento = 1.5,
				Hasta = 13,
				Radio = 14,
				Angulo = 210,
				Dano = 9,
				Derribo = 1.2,
				Lejos = 28,
				Arriba = 16,
			},
			{ -- golpea el suelo: la onda se salta
				Pieza = "Onda",
				Pose = "Derrumbe",
				Aviso = 0.95,
				Recuperacion = 1,
				Enfriamiento = 9,
				Hasta = 26,
				Radio = 32,
				Velocidad = 52,
				Dano = 12,
				Derribo = 1.6,
				Lejos = 20,
				Arriba = 34,
				RompeGuardia = true,
			},
			{ -- echa a quien encuentre por delante; si se estrella, queda aturdido
				Pieza = "Embestida",
				Pose = "Desahucio",
				Aviso = 0.8,
				Recuperacion = 0.7,
				Enfriamiento = 8,
				Desde = 16,
				Hasta = 70,
				Largo = 62,
				Velocidad = 68,
				Radio = 7,
				Angulo = 200,
				Dano = 14,
				Derribo = 1.8,
				Lejos = 45,
				Arriba = 30,
				RompeGuardia = true,
				Choque = 2.4,
				Repite = true,
			},
			{ -- arranca un pedazo de edificio y se lo tira al que esté más lejos
				Pieza = "Lanzamiento",
				Pose = "Escombro",
				Que = "Escombro",
				AlMasLejano = true,
				Aviso = 1.1,
				Recuperacion = 0.7,
				Enfriamiento = 7,
				Desde = 24,
				Hasta = 120,
				Velocidad = 62,
				Radio = 9,
				Dano = 14,
				Derribo = 1.6,
				Lejos = 30,
				Arriba = 34,
				RompeGuardia = true,
			},
		},
	},
}

return Banda
