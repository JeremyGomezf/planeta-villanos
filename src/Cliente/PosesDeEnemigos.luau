-- Las poses de los enemigos y los jefes. Cómo se escriben está explicado en Poses.
--
-- Los huesos de los animales, además de lo que dice ahí:
--   Muslo y Brazo: +X lleva la pata al frente. Pierna y Mano: -X la dobla hacia atrás.
--   Cuello y Cabeza: -X los baja al frente, +X los levanta. Cola: +Y la lleva a la derecha.
--   Cadera: +X levanta de manos a los de cuatro patas. Si la pose no nombra las patas, se
--   quedan pisando donde estaban aunque el cuerpo se mueva.

local POSES: { [string]: any } = {
	TirarLadrillo = {
		Duracion = 1,
		Pega = 0.5,
		Cuadros = {
			{ T = 0.26, Root = { 0, -18, 0 }, Waist = { 8, -40, 0 }, RightShoulder = { 150, 0, 36 }, RightElbow = { 70, 0, 0 }, LeftShoulder = { 80, 0, 20 }, LeftElbow = { 16, 0, 0 } },
			{ T = 0.42, Root = { 0, -22, 0 }, Waist = { 14, -48, 0 }, RightShoulder = { 156, 0, 40 }, RightElbow = { 88, 0, 0 }, LeftShoulder = { 88, 0, 30 }, LeftElbow = { 8, 0, 0 } },
			{ T = 0.5, Root = { -10, 18, 0 }, Waist = { -16, 40, 0 }, RightShoulder = { 104, 0, 24 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { -30, 0, -18 }, LeftElbow = { 40, 0, 0 } },
			{ T = 0.7, Root = { -12, 20, 0 }, Waist = { -20, 44, 0 }, RightShoulder = { 70, 0, 8 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { -30, 0, -18 }, LeftElbow = { 40, 0, 0 } },
		},
	},
	Mazazo = { -- los dos puños desde arriba
		Duracion = 1.35,
		Pega = 0.7,
		Cuadros = {
			{ T = 0.4, Waist = { 14, 0, 0 }, Neck = { 8, 0, 0 }, RightShoulder = { 172, 0, -14 }, RightElbow = { 46, 0, 0 }, LeftShoulder = { 172, 0, 14 }, LeftElbow = { 46, 0, 0 } },
			{ T = 0.6, Waist = { 20, 0, 0 }, Neck = { 10, 0, 0 }, RightShoulder = { 178, 0, -14 }, RightElbow = { 56, 0, 0 }, LeftShoulder = { 178, 0, 14 }, LeftElbow = { 56, 0, 0 } },
			{ T = 0.7, Root = { -10, 0, 0 }, Waist = { -40, 0, 0 }, Neck = { 22, 0, 0 }, RightShoulder = { 56, 0, -14 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 56, 0, 14 }, LeftElbow = { 4, 0, 0 } },
			{ T = 1, Root = { -10, 0, 0 }, Waist = { -42, 0, 0 }, Neck = { 22, 0, 0 }, RightShoulder = { 52, 0, -14 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 52, 0, 14 }, LeftElbow = { 4, 0, 0 } },
		},
	},
	Manojo = { -- lleva el brazo atrás y barre de derecha a izquierda
		Duracion = 1.5,
		Pega = 0.6,
		Cuadros = {
			{ T = 0.34, Root = { 0, -24, 0 }, Waist = { 4, -46, 0 }, Neck = { 0, 40, 0 }, RightShoulder = { 70, 0, 96 }, RightElbow = { 24, 0, 0 }, LeftShoulder = { 46, 0, 6 }, LeftElbow = { 70, 0, 0 } },
			{ T = 0.5, Root = { 0, -30, 0 }, Waist = { 6, -54, 0 }, Neck = { 0, 46, 0 }, RightShoulder = { 72, 0, 104 }, RightElbow = { 30, 0, 0 }, LeftShoulder = { 50, 0, 12 }, LeftElbow = { 80, 0, 0 } },
			{ T = 0.62, Root = { -8, 14, 0 }, Waist = { -12, 26, 0 }, Neck = { 0, -10, 0 }, RightShoulder = { 82, 0, 30 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -30, 0, -34 }, LeftElbow = { 40, 0, 0 } },
			{ T = 0.72, Root = { -8, 34, 0 }, Waist = { -14, 54, 0 }, Neck = { 0, -30, 0 }, RightShoulder = { 78, 0, -30 }, RightElbow = { 14, 0, 0 }, LeftShoulder = { -36, 0, -40 }, LeftElbow = { 40, 0, 0 } },
			{ T = 1.05, Root = { -8, 36, 0 }, Waist = { -14, 56, 0 }, Neck = { 0, -30, 0 }, RightShoulder = { 72, 0, -34 }, RightElbow = { 18, 0, 0 }, LeftShoulder = { -36, 0, -40 }, LeftElbow = { 40, 0, 0 } },
		},
	},
	Derrumbe = { -- como el mazazo, pero se toma su tiempo y se echa entero
		Duracion = 1.95,
		Pega = 0.95,
		Cuadros = {
			{ T = 0.55, Root = { 6, 0, 0 }, Waist = { 16, 0, 0 }, Neck = { 12, 0, 0 }, RightShoulder = { 176, 0, -10 }, RightElbow = { 26, 0, 0 }, LeftShoulder = { 176, 0, 10 }, LeftElbow = { 26, 0, 0 } },
			{ T = 0.85, Root = { 8, 0, 0 }, Waist = { 22, 0, 0 }, Neck = { 14, 0, 0 }, RightShoulder = { 184, 0, -10 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 184, 0, 10 }, LeftElbow = { 40, 0, 0 } },
			{ T = 0.95, Root = { -14, 0, 0 }, Waist = { -56, 0, 0 }, Neck = { 28, 0, 0 }, RightShoulder = { 58, 0, -12 }, RightElbow = { 2, 0, 0 }, LeftShoulder = { 58, 0, 12 }, LeftElbow = { 2, 0, 0 } },
			{ T = 1.45, Root = { -14, 0, 0 }, Waist = { -58, 0, 0 }, Neck = { 28, 0, 0 }, RightShoulder = { 54, 0, -12 }, RightElbow = { 2, 0, 0 }, LeftShoulder = { 54, 0, 12 }, LeftElbow = { 2, 0, 0 } },
		},
	},
	Desahucio = { -- baja el hombro y arranca
		Duracion = 2.1,
		Pega = 0.8,
		Cuadros = {
			{ T = 0.35, Root = { 8, 0, 0 }, Waist = { 6, -30, 0 }, Neck = { 0, 20, 0 }, RightShoulder = { -40, 0, 26 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { 60, 0, 30 }, LeftElbow = { 100, 0, 0 } },
			{ T = 0.7, Root = { -10, 0, 0 }, Waist = { -18, -38, 0 }, Neck = { 14, 30, 0 }, RightShoulder = { -50, 0, 28 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { 70, 0, 36 }, LeftElbow = { 112, 0, 0 } },
			{ T = 0.8, Root = { -20, 0, 0 }, Waist = { -22, -40, 0 }, Neck = { 26, 34, 0 }, RightShoulder = { -60, 0, 24 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 74, 0, 40 }, LeftElbow = { 116, 0, 0 } },
			{ T = 1.7, Root = { -20, 0, 0 }, Waist = { -22, -40, 0 }, Neck = { 26, 34, 0 }, RightShoulder = { -60, 0, 24 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 74, 0, 40 }, LeftElbow = { 116, 0, 0 } },
		},
	},
	Escombro = { -- se agacha, lo arranca, lo levanta y lo tira
		Duracion = 1.8,
		Pega = 1.1,
		Cuadros = {
			{ T = 0.3, Root = { -10, 0, 0 }, Waist = { -56, 0, 0 }, Neck = { 24, 0, 0 }, RightShoulder = { 48, 0, 4 }, RightElbow = { 14, 0, 0 }, LeftShoulder = { 48, 0, -4 }, LeftElbow = { 14, 0, 0 } },
			{ T = 0.42, Root = { -10, 0, 0 }, Waist = { -58, 0, 0 }, Neck = { 24, 0, 0 }, RightShoulder = { 46, 0, 4 }, RightElbow = { 20, 0, 0 }, LeftShoulder = { 46, 0, -4 }, LeftElbow = { 20, 0, 0 } },
			{ T = 0.75, Root = { 4, 0, 0 }, Waist = { 14, 0, 0 }, Neck = { 6, 0, 0 }, RightShoulder = { 168, 0, 16 }, RightElbow = { 24, 0, 0 }, LeftShoulder = { 168, 0, -16 }, LeftElbow = { 24, 0, 0 } },
			{ T = 0.98, Root = { 8, 0, 0 }, Waist = { 22, 0, 0 }, Neck = { 6, 0, 0 }, RightShoulder = { 180, 0, 16 }, RightElbow = { 34, 0, 0 }, LeftShoulder = { 180, 0, -16 }, LeftElbow = { 34, 0, 0 } },
			{ T = 1.1, Root = { -10, 0, 0 }, Waist = { -30, 0, 0 }, Neck = { 20, 0, 0 }, RightShoulder = { 94, 0, 6 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 94, 0, -6 }, LeftElbow = { 0, 0, 0 } },
			{ T = 1.4, Root = { -10, 0, 0 }, Waist = { -34, 0, 0 }, Neck = { 20, 0, 0 }, RightShoulder = { 80, 0, 4 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 80, 0, -4 }, LeftElbow = { 0, 0, 0 } },
		},
	},
	Llamar = { -- agita las llaves en alto
		Duracion = 1.4,
		Pega = 0.9,
		Cuadros = {
			{ T = 0.22, Waist = { 8, 0, 0 }, Neck = { 14, 0, 0 }, RightShoulder = { 170, 0, 20 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { -16, 0, -30 }, LeftElbow = { 60, 0, 0 } },
			{ T = 0.36, RightShoulder = { 170, 0, -4 } },
			{ T = 0.5, RightShoulder = { 170, 0, 26 } },
			{ T = 0.64, RightShoulder = { 170, 0, -4 } },
			{ T = 0.78, RightShoulder = { 170, 0, 26 } },
			{ T = 0.92, RightShoulder = { 170, 0, 6 } },
		},
	},
	-- Golpes seguidos: el primero, el segundo (el mismo del otro lado) y con el que tumban.
	Zarpazo1 = {
		Duracion = 0.46,
		Cuadros = {
			{ T = 0.07, Root = { 0, -10, 0 }, Waist = { 6, -34, 0 }, RightShoulder = { 128, 0, 62 }, RightElbow = { 56, 0, 0 }, LeftShoulder = { 44, 0, -8 }, LeftElbow = { 60, 0, 0 } },
			{ T = 0.17, Root = { -8, 12, 0 }, Waist = { -18, 34, 0 }, RightShoulder = { 66, 0, -24 }, RightElbow = { 14, 0, 0 }, LeftShoulder = { -14, 0, -30 }, LeftElbow = { 44, 0, 0 } },
			{ T = 0.27, Root = { -8, 14, 0 }, Waist = { -20, 38, 0 }, RightShoulder = { 46, 0, -36 }, RightElbow = { 22, 0, 0 }, LeftShoulder = { -14, 0, -30 }, LeftElbow = { 44, 0, 0 } },
		},
	},
	Zarpazo3 = { -- con las dos manos
		Duracion = 0.7,
		Cuadros = {
			{ T = 0.1, Root = { 6, 0, 0 }, Waist = { 18, 0, 0 }, Neck = { 12, 0, 0 }, RightShoulder = { 152, 0, 44 }, RightElbow = { 52, 0, 0 }, LeftShoulder = { 152, 0, -44 }, LeftElbow = { 52, 0, 0 } },
			{ T = 0.18, Root = { -14, 0, 0 }, Waist = { -34, 0, 0 }, Neck = { 22, 0, 0 }, RightShoulder = { 62, 0, -16 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { 62, 0, 16 }, LeftElbow = { 10, 0, 0 } },
			{ T = 0.4, Root = { -14, 0, 0 }, Waist = { -38, 0, 0 }, Neck = { 22, 0, 0 }, RightShoulder = { 50, 0, -22 }, RightElbow = { 14, 0, 0 }, LeftShoulder = { 50, 0, 22 }, LeftElbow = { 14, 0, 0 } },
		},
	},
	Cuchillada1 = { -- con el brazo entero, de lado a lado
		Duracion = 0.46,
		Pega = 0.16,
		Cuadros = {
			{ T = 0.07, Root = { 0, -16, 0 }, Waist = { 4, -44, 0 }, Neck = { 0, 40, 0 }, RightShoulder = { 84, 0, 84 }, RightElbow = { 24, 0, 0 }, LeftShoulder = { 34, 0, -14 }, LeftElbow = { 54, 0, 0 } },
			{ T = 0.16, Root = { -8, 14, 0 }, Waist = { -12, 42, 0 }, Neck = { 0, -30, 0 }, RightShoulder = { 88, 0, -8 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -26, 0, -34 }, LeftElbow = { 24, 0, 0 } },
			{ T = 0.28, Root = { -8, 18, 0 }, Waist = { -12, 48, 0 }, Neck = { 0, -34, 0 }, RightShoulder = { 82, 0, -28 }, RightElbow = { 6, 0, 0 }, LeftShoulder = { -26, 0, -34 }, LeftElbow = { 24, 0, 0 } },
		},
	},
	Cuchillada3 = { -- las dos hojas cruzadas desde arriba
		Duracion = 0.7,
		Pega = 0.18,
		Cuadros = {
			{ T = 0.1, Waist = { 16, 0, 0 }, Neck = { 8, 0, 0 }, RightShoulder = { 168, 0, 34 }, RightElbow = { 34, 0, 0 }, LeftShoulder = { 168, 0, -34 }, LeftElbow = { 34, 0, 0 } },
			{ T = 0.18, Root = { -12, 0, 0 }, Waist = { -30, 0, 0 }, Neck = { 20, 0, 0 }, RightShoulder = { 64, 0, -30 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 64, 0, 30 }, LeftElbow = { 0, 0, 0 } },
			{ T = 0.4, Root = { -12, 0, 0 }, Waist = { -32, 0, 0 }, Neck = { 20, 0, 0 }, RightShoulder = { 54, 0, -36 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 54, 0, 36 }, LeftElbow = { 4, 0, 0 } },
		},
	},
	Hachazo1 = {
		Duracion = 0.48,
		Pega = 0.17,
		Cuadros = {
			{ T = 0.08, Root = { 0, -10, 0 }, Waist = { 12, -30, 0 }, RightShoulder = { 164, 0, 34 }, RightElbow = { 62, 0, 0 }, LeftShoulder = { 60, 0, 8 }, LeftElbow = { 50, 0, 0 } },
			{ T = 0.17, Root = { -10, 12, 0 }, Waist = { -28, 34, 0 }, RightShoulder = { 60, 0, -16 }, RightElbow = { 6, 0, 0 }, LeftShoulder = { -22, 0, -22 }, LeftElbow = { 46, 0, 0 } },
			{ T = 0.29, Root = { -10, 14, 0 }, Waist = { -32, 38, 0 }, RightShoulder = { 40, 0, -28 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { -22, 0, -22 }, LeftElbow = { 46, 0, 0 } },
		},
	},
	Hachazo2 = { -- de revés
		Duracion = 0.48,
		Pega = 0.17,
		Cuadros = {
			{ T = 0.08, Root = { 0, 12, 0 }, Waist = { -4, 44, 0 }, Neck = { 0, -34, 0 }, RightShoulder = { 74, 0, -52 }, RightElbow = { 66, 0, 0 }, LeftShoulder = { 20, 0, -30 }, LeftElbow = { 40, 0, 0 } },
			{ T = 0.17, Root = { -6, -12, 0 }, Waist = { -8, -34, 0 }, Neck = { 0, 30, 0 }, RightShoulder = { 84, 0, 66 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 34, 0, 6 }, LeftElbow = { 54, 0, 0 } },
			{ T = 0.29, Root = { -6, -14, 0 }, Waist = { -8, -40, 0 }, Neck = { 0, 34, 0 }, RightShoulder = { 78, 0, 82 }, RightElbow = { 8, 0, 0 }, LeftShoulder = { 34, 0, 6 }, LeftElbow = { 54, 0, 0 } },
		},
	},
	Hachazo3 = {
		Duracion = 0.74,
		Pega = 0.18,
		Cuadros = {
			{ T = 0.1, Root = { 6, 0, 0 }, Waist = { 22, -10, 0 }, Neck = { 12, 0, 0 }, RightShoulder = { 184, 0, 10 }, RightElbow = { 72, 0, 0 }, LeftShoulder = { 156, 0, 26 }, LeftElbow = { 66, 0, 0 } },
			{ T = 0.18, Root = { -14, 0, 0 }, Waist = { -42, 8, 0 }, Neck = { 24, 0, 0 }, RightShoulder = { 54, 0, -8 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 54, 0, 16 }, LeftElbow = { 14, 0, 0 } },
			{ T = 0.42, Root = { -14, 0, 0 }, Waist = { -44, 8, 0 }, Neck = { 24, 0, 0 }, RightShoulder = { 48, 0, -10 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 48, 0, 16 }, LeftElbow = { 14, 0, 0 } },
		},
	},
	Lanzazo1 = { -- con el asta pegada al brazo
		Duracion = 0.46,
		Pega = 0.17,
		Cuadros = {
			{ T = 0.08, Root = { 2, -14, 0 }, Waist = { 4, -36, 0 }, Neck = { 0, 34, 0 }, RightShoulder = { -26, 0, 20 }, RightElbow = { 104, 0, 0 }, RightWrist = { -74, 0, 0 }, LeftShoulder = { 66, 0, 10 }, LeftElbow = { 34, 0, 0 } },
			{ T = 0.17, Root = { -14, 12, 0 }, Waist = { -8, 34, 0 }, Neck = { 10, -26, 0 }, RightShoulder = { 100, 0, 22 }, RightElbow = { 2, 0, 0 }, RightWrist = { -86, 0, 0 }, LeftShoulder = { -36, 0, -20 }, LeftElbow = { 30, 0, 0 } },
			{ T = 0.28, Root = { -14, 12, 0 }, Waist = { -8, 36, 0 }, Neck = { 10, -28, 0 }, RightShoulder = { 100, 0, 22 }, RightElbow = { 2, 0, 0 }, RightWrist = { -86, 0, 0 }, LeftShoulder = { -36, 0, -20 }, LeftElbow = { 30, 0, 0 } },
		},
	},
	Lanzazo2 = { -- más bajo, dando un paso
		Duracion = 0.46,
		Pega = 0.17,
		Cuadros = {
			{ T = 0.08, Root = { 6, -20, 0 }, Waist = { 6, -40, 0 }, Neck = { 0, 44, 0 }, RightShoulder = { -40, 0, 14 }, RightElbow = { 96, 0, 0 }, RightWrist = { -62, 0, 0 }, LeftShoulder = { 50, 0, 20 }, LeftElbow = { 60, 0, 0 }, RightHip = { 34, 0, 0 }, RightKnee = { -50, 0, 0 } },
			{ T = 0.17, Root = { -20, 16, 0, -0.35 }, Waist = { -10, 32, 0 }, Neck = { 22, -34, 0 }, RightShoulder = { 84, 0, 18 }, RightElbow = { 2, 0, 0 }, RightWrist = { -84, 0, 0 }, LeftShoulder = { -50, 0, -26 }, LeftElbow = { 20, 0, 0 }, RightHip = { 66, 0, 0 }, RightKnee = { -56, 0, 0 }, LeftHip = { -20, 0, 0 }, LeftKnee = { -14, 0, 0 } },
			{ T = 0.28, Root = { -20, 16, 0, -0.35 }, Waist = { -10, 34, 0 }, Neck = { 22, -36, 0 }, RightShoulder = { 84, 0, 18 }, RightElbow = { 2, 0, 0 }, RightWrist = { -84, 0, 0 }, LeftShoulder = { -50, 0, -26 }, LeftElbow = { 20, 0, 0 }, RightHip = { 66, 0, 0 }, RightKnee = { -56, 0, 0 }, LeftHip = { -20, 0, 0 }, LeftKnee = { -14, 0, 0 } },
		},
	},
	Lanzazo3 = { -- a fondo, con todo el cuerpo detrás
		Duracion = 0.74,
		Pega = 0.18,
		Cuadros = {
			{ T = 0.1, Root = { 10, -26, 0 }, Waist = { 8, -46, 0 }, Neck = { 0, 56, 0 }, RightShoulder = { -52, 0, 26 }, RightElbow = { 112, 0, 0 }, RightWrist = { -60, 0, 0 }, LeftShoulder = { 78, 0, 26 }, LeftElbow = { 20, 0, 0 }, RightHip = { 50, 0, 0 }, RightKnee = { -70, 0, 0 } },
			{ T = 0.18, Root = { -30, 20, 0, -0.5 }, Waist = { -12, 40, 0 }, Neck = { 32, -46, 0 }, RightShoulder = { 116, 0, 26 }, RightElbow = { 0, 0, 0 }, RightWrist = { -86, 0, 0 }, LeftShoulder = { -62, 0, -24 }, LeftElbow = { 10, 0, 0 }, RightHip = { 78, 0, 0 }, RightKnee = { -56, 0, 0 }, LeftHip = { -30, 0, 0 }, LeftKnee = { -10, 0, 0 } },
			{ T = 0.44, Root = { -30, 20, 0, -0.5 }, Waist = { -12, 42, 0 }, Neck = { 32, -48, 0 }, RightShoulder = { 116, 0, 26 }, RightElbow = { 0, 0, 0 }, RightWrist = { -86, 0, 0 }, LeftShoulder = { -62, 0, -24 }, LeftElbow = { 10, 0, 0 }, RightHip = { 78, 0, 0 }, RightKnee = { -56, 0, 0 }, LeftHip = { -30, 0, 0 }, LeftKnee = { -10, 0, 0 } },
		},
	},
	Mordisco1 = {
		Duracion = 0.48,
		Cuadros = {
			{ T = 0.08, Cadera = { 5, 0, 0 }, Pecho = { 5, 0, 0 }, Cuello = { 26, 14, 0 }, Cabeza = { 14, 6, 0 } },
			{ T = 0.17, Cadera = { -9, 0, 0, -0.25 }, Pecho = { -8, -4, 0 }, Cuello = { -42, -12, 0 }, Cabeza = { 34, -6, 14 } },
			{ T = 0.27, Cadera = { -9, 0, 0, -0.25 }, Pecho = { -8, -4, 0 }, Cuello = { -44, -16, 0 }, Cabeza = { 28, -10, 22 } },
		},
	},
	Mordisco3 = { -- agarra y sacude
		Duracion = 0.8,
		Cuadros = {
			{ T = 0.1, Cadera = { 8, 0, 0 }, Pecho = { 8, 0, 0 }, Cuello = { 34, 0, 0 }, Cabeza = { 20, 0, 0 } },
			{ T = 0.18, Cadera = { -12, 0, 0, -0.35 }, Pecho = { -10, 0, 0 }, Cuello = { -48, 0, 0 }, Cabeza = { 34, 0, 0 } },
			{ T = 0.28, Cadera = { -10, 0, 0, -0.35 }, Pecho = { -8, 10, 0 }, Cuello = { -40, 24, 0 }, Cabeza = { 24, 20, 20 } },
			{ T = 0.4, Cadera = { -6, 0, 0, -0.2 }, Pecho = { -4, -10, 0 }, Cuello = { -20, -26, 0 }, Cabeza = { 20, -22, -20 } },
		},
	},
	Cornada1 = {
		Duracion = 0.5,
		Cuadros = {
			{ T = 0.08, Cadera = { -3, 0, 0, -0.1 }, Pecho = { -4, 6, 0 }, Cabeza = { -26, 16, 0 } },
			{ T = 0.17, Cadera = { 3, 0, 0 }, Pecho = { 5, -6, 0 }, Cabeza = { 20, -16, 12 } },
			{ T = 0.28, Cadera = { 3, 0, 0 }, Pecho = { 6, -8, 0 }, Cabeza = { 26, -20, 16 } },
		},
	},
	Cornada3 = { -- los levanta por el aire
		Duracion = 0.8,
		Cuadros = {
			{ T = 0.1, Cadera = { -5, 0, 0, -0.2 }, Pecho = { -6, 0, 0 }, Cabeza = { -32, 0, 0 } },
			{ T = 0.18, Cadera = { 9, 0, 0 }, Pecho = { 8, 0, 0 }, Cabeza = { 34, 0, 0 } },
			{ T = 0.42, Cadera = { 9, 0, 0 }, Pecho = { 8, 0, 0 }, Cabeza = { 36, 0, 0 } },
		},
	},

	-- Los ataques propios.
	Embate = { -- la cornada, pero avisando
		Duracion = 1.2,
		Pega = 0.55,
		Cuadros = {
			{ T = 0.3, Cadera = { -5, 0, 0, -0.2 }, Pecho = { -6, 6, 0 }, Cabeza = { -34, 24, 0 } },
			{ T = 0.47, Cadera = { -6, 0, 0, -0.25 }, Pecho = { -6, 8, 0 }, Cabeza = { -38, 28, 0 } },
			{ T = 0.57, Cadera = { 9, 0, 0 }, Pecho = { 8, -8, 0 }, Cabeza = { 30, -26, 16 } },
			{ T = 0.9, Cadera = { 9, 0, 0 }, Pecho = { 8, -8, 0 }, Cabeza = { 32, -30, 18 } },
		},
	},
	Dentellada = { -- barre con las fauces abiertas
		Duracion = 1.4,
		Pega = 0.6,
		Cuadros = {
			{ T = 0.36, Cadera = { 8, 8, 0 }, Pecho = { 8, 10, 0 }, Cuello = { 30, 26, 0 }, Cabeza = { 18, 16, 0 }, Cola1 = { 0, 16, 0 } },
			{ T = 0.5, Cadera = { 9, 9, 0 }, Pecho = { 8, 12, 0 }, Cuello = { 34, 30, 0 }, Cabeza = { 20, 18, 0 }, Cola1 = { 0, 18, 0 } },
			{ T = 0.61, Cadera = { -12, 0, 0, -0.35 }, Pecho = { -12, 0, 0 }, Cuello = { -46, 0, 0 }, Cabeza = { 36, 0, 10 }, Cola1 = { -10, 0, 0 } },
			{ T = 0.74, Cadera = { -10, -10, 0, -0.35 }, Pecho = { -10, -12, 0 }, Cuello = { -36, -34, 0 }, Cabeza = { 22, -20, 24 }, Cola1 = { -10, -16, 0 } },
			{ T = 1, Cadera = { -10, -10, 0, -0.35 }, Pecho = { -10, -12, 0 }, Cuello = { -34, -36, 0 }, Cabeza = { 20, -20, 24 }, Cola1 = { -10, -16, 0 } },
		},
	},
	Coletazo = { -- da una vuelta entera con la cola por delante
		Duracion = 1.35,
		Pega = 0.75,
		Gira = true,
		Cuadros = {
			{ T = 0.42, Cadera = { -4, -34, 0 }, Cuello = { 0, 30, 0 }, Cabeza = { 0, 22, 0 }, Cola1 = { 0, 24, 0 }, Cola2 = { 0, 24, 0 }, Cola1R = { 0, 20, 0 }, Cola1L = { 0, 20, 0 } },
			{ T = 0.62, Cadera = { -4, -40, 0 }, Cuello = { 0, 34, 0 }, Cabeza = { 0, 24, 0 }, Cola1 = { 0, 28, 0 }, Cola2 = { 0, 28, 0 }, Cola1R = { 0, 26, 0 }, Cola1L = { 0, 26, 0 } },
			{ T = 0.7, Cadera = { -4, 60, 0 }, Cuello = { 0, 10, 0 }, Cabeza = { 0, 10, 0 }, Cola1 = { 0, -24, 0 }, Cola2 = { 0, -24, 0 }, Cola1R = { 0, -22, 0 }, Cola1L = { 0, -22, 0 } },
			{ T = 0.78, Cadera = { -4, 160, 0 }, Cola1 = { 0, -26, 0 }, Cola2 = { 0, -26, 0 }, Cola1R = { 0, -26, 0 }, Cola1L = { 0, -26, 0 } },
			{ T = 0.87, Cadera = { -2, 260, 0 }, Cuello = { 0, 6, 0 }, Cabeza = { 0, 4, 0 } },
			{ T = 1, Cadera = { 0, 360, 0 }, Cuello = { 0, 0, 0 }, Cabeza = { 0, 0, 0 }, Cola1 = { 0, -16, 0 }, Cola2 = { 0, -20, 0 }, Cola1R = { 0, -14, 0 }, Cola1L = { 0, -14, 0 } },
		},
	},
	Pisoton = { -- levanta una pata y la deja caer
		Duracion = 1.75,
		Pega = 0.95,
		Cuadros = {
			{ T = 0.5, Cadera = { 8, 0, -8 }, Cuello = { 16, 0, 6 }, Cabeza = { 4, 0, 0 }, MusloR = { 58, 0, 6 }, PiernaR = { -34, 0, 0 }, PieR = { 20, 0, 0 } },
			{ T = 0.84, Cadera = { 10, 0, -9 }, Cuello = { 20, 0, 6 }, Cabeza = { 6, 0, 0 }, MusloR = { 66, 0, 6 }, PiernaR = { -40, 0, 0 }, PieR = { 24, 0, 0 } },
			{ T = 0.95, Cadera = { -10, 0, 2, -0.5 }, Cuello = { -22, 0, 0 }, Cabeza = { 14, 0, 0 }, MusloR = { 26, 0, 0 }, PiernaR = { -14, 0, 0 }, PieR = { -2, 0, 0 } },
			{ T = 1.35, Cadera = { -10, 0, 2, -0.5 }, Cuello = { -22, 0, 0 }, Cabeza = { 14, 0, 0 }, MusloR = { 26, 0, 0 }, PiernaR = { -14, 0, 0 }, PieR = { -2, 0, 0 } },
		},
	},
	Encabritarse = { -- se levanta de manos y cae con todo su peso
		Duracion = 1.8,
		Pega = 0.95,
		Cuadros = {
			{ T = 0.45, Cadera = { 22, 0, 0 }, Cuello = { 12, 0, 0 }, Cabeza = { 6, 0, 0 }, BrazoR = { 30, 0, 0 }, ManoR = { -70, 0, 0 }, BrazoL = { 44, 0, 0 }, ManoL = { -60, 0, 0 } },
			{ T = 0.84, Cadera = { 27, 0, 0 }, Cuello = { 18, 0, 0 }, Cabeza = { 8, 0, 0 }, BrazoR = { 40, 0, 0 }, ManoR = { -76, 0, 0 }, BrazoL = { 30, 0, 0 }, ManoL = { -66, 0, 0 } },
			{ T = 0.95, Cadera = { -4, 0, 0, -0.1 }, Cuello = { -22, 0, 0 }, Cabeza = { 4, 0, 0 }, BrazoR = { 8, 0, 0 }, ManoR = { -4, 0, 0 }, BrazoL = { 8, 0, 0 }, ManoL = { -4, 0, 0 } },
			{ T = 1.35, Cadera = { -4, 0, 0, -0.1 }, Cuello = { -24, 0, 0 }, Cabeza = { 4, 0, 0 }, BrazoR = { 8, 0, 0 }, ManoR = { -4, 0, 0 }, BrazoL = { 8, 0, 0 }, ManoL = { -4, 0, 0 } },
		},
	},
	Carga = { -- baja la cabeza y arranca; las patas corren por su cuenta
		Duracion = 2.3,
		Pega = 0.75,
		Cuadros = {
			{ T = 0.25, Cadera = { 4, 0, 0 }, Pecho = { 2, 0, 0 }, Cuello = { 10, 0, 0 }, Cabeza = { 8, 0, 0 } },
			{ T = 0.5, Cadera = { -4, 0, 0, -0.35 }, Pecho = { -4, 0, 0 }, Cuello = { -30, 0, 0 }, Cabeza = { -14, 0, 0 } },
			{ T = 0.75, Cadera = { -5, 0, 0, -0.3 }, Pecho = { -5, 0, 0 }, Cuello = { -34, 0, 0 }, Cabeza = { -20, 0, 0 }, Cola1 = { -12, 0, 0 } },
			{ T = 1.95, Cadera = { -5, 0, 0, -0.2 }, Pecho = { -5, 0, 0 }, Cuello = { -34, 0, 0 }, Cabeza = { -20, 0, 0 }, Cola1 = { -12, 0, 0 } },
		},
	},
	Apuntar = { -- la plomada: apunta con la punta y dispara
		Duracion = 1.4,
		Pega = 0.7,
		Cuadros = {
			{ T = 0.4, Cadera = { 74, 0, 0 } },
			{ T = 0.66, Cadera = { 84, 0, 0 } },
			{ T = 0.74, Cadera = { 66, 0, 0 } },
			{ T = 1, Cadera = { 82, 0, 0 } },
		},
	},
	Abalanzarse = { -- se encoge, salta y cae pegando
		Duracion = 1.6,
		Pega = 0.4,
		Cuadros = {
			{ T = 0.28, Root = { -12, 0, 0, -0.95 }, Waist = { -24, 0, 0 }, Neck = { 28, 0, 0 }, RightShoulder = { -48, 0, 24 }, RightElbow = { 26, 0, 0 }, LeftShoulder = { -48, 0, -24 }, LeftElbow = { 26, 0, 0 }, RightHip = { 74, 0, 6 }, RightKnee = { -88, 0, 0 }, LeftHip = { 58, 0, -6 }, LeftKnee = { -84, 0, 0 }, Cadera = { -6, 0, 0, -0.9 }, Cuello = { -14, 0, 0 }, Cabeza = { 18, 0, 0 }, MusloR = { 26, 0, 0 }, PiernaR = { -46, 0, 0 }, MusloL = { 26, 0, 0 }, PiernaL = { -46, 0, 0 }, PieR = { 26, 0, 0 }, PieL = { 26, 0, 0 }, BrazoR = { 18, 0, 0 }, ManoR = { -44, 0, 0 }, BrazoL = { 18, 0, 0 }, ManoL = { -44, 0, 0 } },
			{ T = 0.42, Root = { -26, 0, 0, 0 }, Waist = { 8, 0, 0 }, Neck = { 26, 0, 0 }, RightShoulder = { 146, 0, 28 }, RightElbow = { 36, 0, 0 }, LeftShoulder = { 146, 0, -28 }, LeftElbow = { 36, 0, 0 }, RightHip = { -14, 0, 0 }, RightKnee = { -18, 0, 0 }, LeftHip = { 24, 0, 0 }, LeftKnee = { -56, 0, 0 }, Cadera = { 16, 0, 0, 0 }, Cuello = { 4, 0, 0 }, Cabeza = { -6, 0, 0 }, MusloR = { -34, 0, 0 }, PiernaR = { 6, 0, 0 }, MusloL = { -34, 0, 0 }, PiernaL = { 6, 0, 0 }, PieR = { -34, 0, 0 }, PieL = { -34, 0, 0 }, BrazoR = { 52, 0, 0 }, ManoR = { -20, 0, 0 }, BrazoL = { 52, 0, 0 }, ManoL = { -20, 0, 0 } },
			{ T = 0.8, Root = { -8, 0, 0, 0 }, Waist = { 14, 0, 0 }, Neck = { 6, 0, 0 }, RightShoulder = { 164, 0, 24 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 164, 0, -24 }, LeftElbow = { 40, 0, 0 }, RightHip = { 48, 0, 0 }, RightKnee = { -70, 0, 0 }, LeftHip = { 34, 0, 0 }, LeftKnee = { -70, 0, 0 }, Cadera = { 6, 0, 0, 0 }, Cuello = { 16, 0, 0 }, Cabeza = { 6, 0, 0 }, MusloR = { 40, 0, 0 }, PiernaR = { -10, 0, 0 }, MusloL = { 40, 0, 0 }, PiernaL = { -10, 0, 0 }, PieR = { 16, 0, 0 }, PieL = { 16, 0, 0 }, BrazoR = { 44, 0, 0 }, ManoR = { -10, 0, 0 }, BrazoL = { 44, 0, 0 }, ManoL = { -10, 0, 0 } },
			{ T = 1, Root = { -14, 0, 0, -0.8 }, Waist = { -36, 0, 0 }, Neck = { 28, 0, 0 }, RightShoulder = { 58, 0, -8 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { 58, 0, 8 }, LeftElbow = { 10, 0, 0 }, RightHip = { 70, 0, 6 }, RightKnee = { -78, 0, 0 }, LeftHip = { 48, 0, -6 }, LeftKnee = { -72, 0, 0 }, Cadera = { -10, 0, 0, -0.6 }, Cuello = { -40, 0, 0 }, Cabeza = { 30, 0, 0 }, MusloR = { 20, 0, 0 }, PiernaR = { -30, 0, 0 }, MusloL = { 20, 0, 0 }, PiernaL = { -30, 0, 0 }, PieR = { 18, 0, 0 }, PieL = { 18, 0, 0 }, BrazoR = { 16, 0, 0 }, ManoR = { -28, 0, 0 }, BrazoL = { 16, 0, 0 }, ManoL = { -28, 0, 0 } },
			{ T = 1.22, Root = { -14, 0, 0, -0.8 }, Waist = { -36, 0, 0 }, Neck = { 28, 0, 0 }, RightShoulder = { 54, 0, -8 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { 54, 0, 8 }, LeftElbow = { 10, 0, 0 } },
		},
	},
	Estocada = { -- se lanza de frente con el brazo por delante
		Duracion = 1.2,
		Pega = 0.45,
		Cuadros = {
			{ T = 0.3, Root = { 8, -10, 0, -0.35 }, Waist = { 6, -34, 0 }, Neck = { 0, 34, 0 }, RightShoulder = { -36, 0, 22 }, RightElbow = { 92, 0, 0 }, LeftShoulder = { 66, 0, 12 }, LeftElbow = { 34, 0, 0 }, RightHip = { 40, 0, 0 }, RightKnee = { -54, 0, 0 }, LeftHip = { 24, 0, 0 }, LeftKnee = { -50, 0, 0 } },
			{ T = 0.46, Root = { -32, 8, 0, -0.2 }, Waist = { -8, 26, 0 }, Neck = { 34, -20, 0 }, RightShoulder = { 118, 0, 14 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -44, 0, -18 }, LeftElbow = { 16, 0, 0 }, RightHip = { 62, 0, 0 }, RightKnee = { -54, 0, 0 }, LeftHip = { -26, 0, 0 }, LeftKnee = { -12, 0, 0 } },
			{ T = 0.9, Root = { -32, 8, 0, -0.2 }, Waist = { -8, 26, 0 }, Neck = { 34, -20, 0 }, RightShoulder = { 118, 0, 14 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -44, 0, -18 }, LeftElbow = { 16, 0, 0 }, RightHip = { 62, 0, 0 }, RightKnee = { -54, 0, 0 }, LeftHip = { -26, 0, 0 }, LeftKnee = { -12, 0, 0 } },
		},
	},
	Latigazo = { -- los dos brazos de atrás adelante
		Duracion = 1.25,
		Pega = 0.6,
		Cuadros = {
			{ T = 0.36, Root = { 4, 0, 0 }, Waist = { 18, 0, 0 }, Neck = { 8, 0, 0 }, RightShoulder = { 196, 0, 28 }, RightElbow = { 54, 0, 0 }, LeftShoulder = { 196, 0, -28 }, LeftElbow = { 54, 0, 0 }, TiraR = { 40, 0, 0 }, TiraL = { 40, 0, 0 }, TiraR2 = { 40, 0, 0 }, TiraL2 = { 40, 0, 0 } },
			{ T = 0.52, Root = { 6, 0, 0 }, Waist = { 22, 0, 0 }, Neck = { 8, 0, 0 }, RightShoulder = { 204, 0, 28 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { 204, 0, -28 }, LeftElbow = { 60, 0, 0 }, TiraR = { 46, 0, 0 }, TiraL = { 46, 0, 0 }, TiraR2 = { 46, 0, 0 }, TiraL2 = { 46, 0, 0 } },
			{ T = 0.61, Root = { -10, 0, 0 }, Waist = { -26, 0, 0 }, Neck = { 20, 0, 0 }, RightShoulder = { 102, 0, 0 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 102, 0, 0 }, LeftElbow = { 0, 0, 0 }, TiraR = { 14, 0, 0 }, TiraL = { 14, 0, 0 }, TiraR2 = { 8, 0, 0 }, TiraL2 = { 8, 0, 0 } },
			{ T = 0.9, Root = { 0, 0, 0 }, Waist = { 8, 0, 0 }, Neck = { 0, 0, 0 }, RightShoulder = { 74, 0, 0 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { 74, 0, 0 }, LeftElbow = { 60, 0, 0 }, TiraR = { -20, 0, 0 }, TiraL = { -20, 0, 0 }, TiraR2 = { -20, 0, 0 }, TiraL2 = { -20, 0, 0 } },
		},
	},
	LanzarEscudo = { -- de revés, como un disco
		Duracion = 1.05,
		Pega = 0.5,
		Cuadros = {
			{ T = 0.32, Root = { 0, 18, 0 }, Waist = { -8, 48, 0 }, Neck = { 0, -44, 0 }, RightShoulder = { 72, 0, -58 }, RightElbow = { 78, 0, 0 }, LeftShoulder = { 10, 0, -34 }, LeftElbow = { 40, 0, 0 } },
			{ T = 0.42, Root = { 0, 22, 0 }, Waist = { -10, 54, 0 }, Neck = { 0, -48, 0 }, RightShoulder = { 74, 0, -64 }, RightElbow = { 84, 0, 0 }, LeftShoulder = { 10, 0, -38 }, LeftElbow = { 40, 0, 0 } },
			{ T = 0.51, Root = { -6, -14, 0 }, Waist = { -8, -28, 0 }, Neck = { 0, 24, 0 }, RightShoulder = { 90, 0, 44 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { 30, 0, 6 }, LeftElbow = { 60, 0, 0 } },
			{ T = 0.76, Root = { -6, -16, 0 }, Waist = { -8, -34, 0 }, Neck = { 0, 28, 0 }, RightShoulder = { 86, 0, 62 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 30, 0, 6 }, LeftElbow = { 60, 0, 0 } },
		},
	},
	Senalar = { -- estira el brazo y dispara
		Duracion = 1.7,
		Pega = 0.9,
		Cuadros = {
			{ T = 0.35, Waist = { 2, -14, 0 }, Neck = { 0, 12, 0 }, RightShoulder = { 96, 0, 16 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { -20, 0, -24 }, LeftElbow = { 30, 0, 0 } },
			{ T = 0.8, Waist = { 0, -8, 0 }, Neck = { 0, 8, 0 }, RightShoulder = { 91, 0, 9 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -24, 0, -28 }, LeftElbow = { 30, 0, 0 } },
			{ T = 0.9, Waist = { 8, -14, 0 }, Neck = { 0, 12, 0 }, RightShoulder = { 100, 0, 14 }, RightElbow = { 14, 0, 0 }, LeftShoulder = { -30, 0, -34 }, LeftElbow = { 40, 0, 0 } },
			{ T = 1.25, Waist = { 0, -8, 0 }, Neck = { 0, 8, 0 }, RightShoulder = { 92, 0, 9 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -24, 0, -28 }, LeftElbow = { 30, 0, 0 } },
		},
	},
	Rugido = {
		Duracion = 1.6,
		Pega = 0.5,
		Cuadros = {
			{ T = 0.22, Root = { -6, 0, 0 }, Waist = { -26, 0, 0 }, Neck = { -10, 0, 0 }, RightShoulder = { 30, 0, -20 }, RightElbow = { 70, 0, 0 }, LeftShoulder = { 30, 0, 20 }, LeftElbow = { 70, 0, 0 }, Cadera = { -6, 0, 0, -0.3 }, Pecho = { -6, 0, 0 }, Cuello = { -24, 0, 0 }, Cabeza = { -6, 0, 0 } },
			{ T = 0.5, Root = { 6, 0, 0 }, Waist = { 20, 0, 0 }, Neck = { 30, 0, 0 }, RightShoulder = { -8, 0, 72 }, RightElbow = { 44, 0, 0 }, LeftShoulder = { -8, 0, -72 }, LeftElbow = { 44, 0, 0 }, Cadera = { 7, 0, 0 }, Pecho = { 7, 0, 0 }, Cuello = { 20, 0, 0 }, Cabeza = { 20, 0, 0 } },
			{ T = 0.64, Neck = { 30, 12, 0 }, Cuello = { 20, 8, 0 }, Cabeza = { 22, 10, 6 } },
			{ T = 0.78, Neck = { 30, -12, 0 }, Cuello = { 20, -8, 0 }, Cabeza = { 22, -10, -6 } },
			{ T = 0.92, Neck = { 30, 12, 0 }, Cuello = { 20, 8, 0 }, Cabeza = { 22, 10, 6 } },
			{ T = 1.1, Neck = { 28, 0, 0 }, Cuello = { 18, 0, 0 }, Cabeza = { 18, 0, 0 } },
		},
	},

	Montado = { -- con las riendas en las manos
		Duracion = 0.5,
		Sostener = true,
		Cuadros = {
			{ T = 0.1, Root = { 4, 0, 0 }, Waist = { -6, 0, 0 }, Neck = { 0, 0, 0 }, RightShoulder = { 46, 0, 4 }, RightElbow = { 44, 0, 0 }, LeftShoulder = { 46, 0, -4 }, LeftElbow = { 44, 0, 0 }, RightHip = { 76, 0, 42 }, RightKnee = { -82, 0, 0 }, LeftHip = { 76, 0, -42 }, LeftKnee = { -82, 0, 0 } },
		},
	},

	-- En el suelo. A las personas las tira Compartido/Cuerpo de espaldas; a los animales, de lado.
	Tumbado = {
		Duracion = 0.5,
		Sostener = true,
		Cuadros = {
			{ T = 0.2, Root = { 0, 0, 0 }, Waist = { 6, 4, 0 }, Neck = { 8, 14, 0 }, RightShoulder = { -8, 0, 52 }, RightElbow = { 26, 0, 0 }, LeftShoulder = { 14, 0, -42 }, LeftElbow = { 34, 0, 0 }, RightHip = { 14, 0, 12 }, RightKnee = { -20, 0, 0 }, RightAnkle = { -24, 0, 0 }, LeftHip = { 4, 0, -14 }, LeftKnee = { -8, 0, 0 }, LeftAnkle = { -24, 0, 0 }, Cadera = { 0, 0, 0 }, Pecho = { -4, 0, 0 }, Cuello = { -18, 6, -8 }, Cabeza = { -8, 0, -10 }, MusloR = { 18, 0, 0 }, PiernaR = { -26, 0, 0 }, MusloL = { -14, 0, 0 }, PiernaL = { -30, 0, 0 }, BrazoR = { -18, 0, 0 }, ManoR = { -30, 0, 0 }, BrazoL = { 22, 0, 0 }, ManoL = { -40, 0, 0 }, Cola1 = { 6, 10, 0 }, Cola2 = { 0, 14, 0 } },
		},
	},
}

-- La misma pose del otro lado.
local function espejo(pose: any): any
	local otra = table.clone(pose)
	otra.Cuadros = {}
	for _, cuadro in pose.Cuadros do
		local nuevo: any = { T = cuadro.T }
		for hueso: string, g in cuadro do
			if hueso ~= "T" then
				local letra = string.match(hueso, "^%u%l+%d?([RL])%d?$")
				local suyo = if string.find(hueso, "^Right")
					then string.gsub(hueso, "^Right", "Left")
					elseif string.find(hueso, "^Left") then string.gsub(hueso, "^Left", "Right")
					elseif letra then string.gsub(hueso, letra .. "(%d?)$", (if letra == "R" then "L" else "R") .. "%1")
					else hueso
				nuevo[suyo] = { g[1], -g[2], -g[3], g[4] }
			end
		end
		table.insert(otra.Cuadros, nuevo)
	end
	return otra
end

POSES.Zarpazo2 = espejo(POSES.Zarpazo1)
POSES.Cuchillada2 = espejo(POSES.Cuchillada1)
POSES.Mordisco2 = espejo(POSES.Mordisco1)
POSES.Cornada2 = espejo(POSES.Cornada1)

return POSES
