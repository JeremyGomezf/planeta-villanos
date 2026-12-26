-- Animaciones de pelea hechas con código: mueven las articulaciones encima de
-- la animación normal, sin subir nada a Roblox. Cuando el equipo tenga
-- animaciones propias, pueden reemplazar estas.
--
-- Cada cuadro tiene un tiempo T y los grados {X, Y, Z} de cada articulación.
--   Hombros y caderas: +X lleva el brazo o la pierna al frente, +Z a la derecha.
--   Codos: +X dobla. Rodillas: -X dobla.
--   Cintura y cuerpo (Root): -X inclina al frente, +Y gira a la izquierda.
--
-- "Pega" es el momento del golpe en los ataques que avisan antes: la pose se estira o se
-- encoge para que caiga justo cuando el servidor pega (ver Servidor/Tecnicas).

local RunService = game:GetService("RunService")

type Cuadro = { T: number, [string]: any }
type Animacion = { Duracion: number, Sostener: boolean?, Pega: number?, Cuadros: { Cuadro } }

local ANIMACIONES: { [string]: Animacion } = {
	Golpe1 = {
		Duracion = 0.44,
		Cuadros = {
			{ T = 0.06, Waist = { 0, -22, 0 }, RightShoulder = { -30, 0, 14 }, RightElbow = { 105, 0, 0 }, LeftShoulder = { 55, 0, 18 }, LeftElbow = { 95, 0, 0 } },
			{ T = 0.16, Waist = { -8, 38, 0 }, RightShoulder = { 94, 0, 32 }, RightElbow = { 3, 0, 0 }, LeftShoulder = { 15, 0, -10 }, LeftElbow = { 110, 0, 0 } },
			{ T = 0.25, Waist = { -8, 40, 0 }, RightShoulder = { 94, 0, 34 }, RightElbow = { 3, 0, 0 }, LeftShoulder = { 15, 0, -10 }, LeftElbow = { 110, 0, 0 } },
		},
	},
	Golpe2 = {
		Duracion = 0.44,
		Cuadros = {
			{ T = 0.06, Waist = { 0, 22, 0 }, LeftShoulder = { -30, 0, -14 }, LeftElbow = { 105, 0, 0 }, RightShoulder = { 55, 0, -18 }, RightElbow = { 95, 0, 0 } },
			{ T = 0.16, Waist = { -8, -38, 0 }, LeftShoulder = { 94, 0, -32 }, LeftElbow = { 3, 0, 0 }, RightShoulder = { 15, 0, 10 }, RightElbow = { 110, 0, 0 } },
			{ T = 0.25, Waist = { -8, -40, 0 }, LeftShoulder = { 94, 0, -34 }, LeftElbow = { 3, 0, 0 }, RightShoulder = { 15, 0, 10 }, RightElbow = { 110, 0, 0 } },
		},
	},
	Golpe3 = { -- patada
		Duracion = 0.48,
		Cuadros = {
			{ T = 0.07, Root = { 4, -10, 0 }, Waist = { 0, -12, 0 }, RightHip = { 60, 0, 0 }, RightKnee = { -95, 0, 0 }, RightShoulder = { 20, 0, 18 }, RightElbow = { 80, 0, 0 }, LeftShoulder = { 45, 0, 12 }, LeftElbow = { 90, 0, 0 } },
			{ T = 0.17, Root = { 14, 12, 0 }, Waist = { 4, 10, 0 }, RightHip = { 92, 0, 6 }, RightKnee = { -4, 0, 0 }, RightShoulder = { -30, 0, 26 }, RightElbow = { 35, 0, 0 }, LeftShoulder = { 50, 0, -14 }, LeftElbow = { 70, 0, 0 } },
			{ T = 0.26, Root = { 14, 12, 0 }, Waist = { 4, 10, 0 }, RightHip = { 92, 0, 6 }, RightKnee = { -4, 0, 0 }, RightShoulder = { -30, 0, 26 }, RightElbow = { 35, 0, 0 }, LeftShoulder = { 50, 0, -14 }, LeftElbow = { 70, 0, 0 } },
		},
	},
	Golpe4 = { -- derechazo con todo el cuerpo
		Duracion = 0.7,
		Cuadros = {
			{ T = 0.09, Root = { 0, -18, 0 }, Waist = { 6, -48, 0 }, RightShoulder = { -55, 0, 34 }, RightElbow = { 85, 0, 0 }, LeftShoulder = { 75, 0, 20 }, LeftElbow = { 30, 0, 0 } },
			{ T = 0.18, Root = { -12, 24, 0 }, Waist = { -14, 48, 0 }, RightShoulder = { 118, 0, 52 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -45, 0, -22 }, LeftElbow = { 50, 0, 0 } },
			{ T = 0.38, Root = { -13, 26, 0 }, Waist = { -14, 50, 0 }, RightShoulder = { 116, 0, 54 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -45, 0, -22 }, LeftElbow = { 50, 0, 0 } },
		},
	},
	GolpeArriba = {
		Duracion = 0.65,
		Cuadros = {
			{ T = 0.08, Waist = { -24, -32, 0 }, RightShoulder = { -35, 0, 12 }, RightElbow = { 95, 0, 0 }, LeftShoulder = { 60, 0, 14 }, LeftElbow = { 80, 0, 0 } },
			{ T = 0.18, Waist = { 14, 34, 0 }, Neck = { 16, 0, 0 }, RightShoulder = { 168, 0, 20 }, RightElbow = { 18, 0, 0 }, LeftShoulder = { -10, 0, -18 }, LeftElbow = { 70, 0, 0 } },
			{ T = 0.36, Waist = { 15, 36, 0 }, Neck = { 16, 0, 0 }, RightShoulder = { 172, 0, 20 }, RightElbow = { 12, 0, 0 }, LeftShoulder = { -10, 0, -18 }, LeftElbow = { 70, 0, 0 } },
		},
	},
	GolpeAbajo = {
		Duracion = 0.65,
		Cuadros = {
			{ T = 0.09, Waist = { 18, 0, 0 }, RightShoulder = { 178, 0, -8 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 178, 0, 8 }, LeftElbow = { 40, 0, 0 } },
			{ T = 0.18, Waist = { -42, 0, 0 }, Neck = { 22, 0, 0 }, RightShoulder = { 48, 0, -12 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 48, 0, 12 }, LeftElbow = { 4, 0, 0 } },
			{ T = 0.36, Waist = { -44, 0, 0 }, Neck = { 22, 0, 0 }, RightShoulder = { 44, 0, -12 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { 44, 0, 12 }, LeftElbow = { 4, 0, 0 } },
		},
	},
	Bloqueo = {
		Duracion = 0.24,
		Sostener = true,
		Cuadros = {
			{ T = 0.08, Waist = { -10, 0, 0 }, Neck = { -8, 0, 0 }, RightShoulder = { 78, 0, -30 }, RightElbow = { 82, 0, 0 }, LeftShoulder = { 70, 0, 30 }, LeftElbow = { 82, 0, 0 } },
		},
	},
	Golpeado1 = {
		Duracion = 0.4,
		Cuadros = {
			{ T = 0.05, Root = { 8, 0, 0 }, Waist = { 16, 22, 0 }, Neck = { 14, 18, 0 }, RightShoulder = { -18, 0, 26 }, LeftShoulder = { -12, 0, -26 } },
			{ T = 0.14, Root = { 8, 0, 0 }, Waist = { 14, 20, 0 }, Neck = { 10, 14, 0 }, RightShoulder = { -14, 0, 22 }, LeftShoulder = { -10, 0, -22 } },
		},
	},
	Golpeado2 = {
		Duracion = 0.4,
		Cuadros = {
			{ T = 0.05, Root = { 8, 0, 0 }, Waist = { 16, -22, 0 }, Neck = { 14, -18, 0 }, RightShoulder = { -12, 0, 26 }, LeftShoulder = { -18, 0, -26 } },
			{ T = 0.14, Root = { 8, 0, 0 }, Waist = { 14, -20, 0 }, Neck = { 10, -14, 0 }, RightShoulder = { -10, 0, 22 }, LeftShoulder = { -14, 0, -22 } },
		},
	},
	EsquiveFrente = {
		Duracion = 0.55,
		Cuadros = {
			{ T = 0.07, Root = { -30, 0, 0 }, Neck = { 26, 0, 0 }, RightShoulder = { -60, 0, 14 }, RightElbow = { 18, 0, 0 }, LeftShoulder = { -60, 0, -14 }, LeftElbow = { 18, 0, 0 }, RightHip = { 48, 0, 0 }, RightKnee = { -50, 0, 0 }, LeftHip = { -30, 0, 0 }, LeftKnee = { -24, 0, 0 } },
			{ T = 0.4, Root = { -30, 0, 0 }, Neck = { 26, 0, 0 }, RightShoulder = { -60, 0, 14 }, RightElbow = { 18, 0, 0 }, LeftShoulder = { -60, 0, -14 }, LeftElbow = { 18, 0, 0 }, RightHip = { 48, 0, 0 }, RightKnee = { -50, 0, 0 }, LeftHip = { -30, 0, 0 }, LeftKnee = { -24, 0, 0 } },
		},
	},
	EsquiveAtras = {
		Duracion = 0.5,
		Cuadros = {
			{ T = 0.07, Root = { 20, 0, 0 }, Neck = { -14, 0, 0 }, RightShoulder = { 60, 0, 16 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 60, 0, -16 }, LeftElbow = { 40, 0, 0 }, RightHip = { 34, 0, 0 }, RightKnee = { -20, 0, 0 }, LeftHip = { 10, 0, 0 }, LeftKnee = { -40, 0, 0 } },
			{ T = 0.34, Root = { 20, 0, 0 }, Neck = { -14, 0, 0 }, RightShoulder = { 60, 0, 16 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 60, 0, -16 }, LeftElbow = { 40, 0, 0 }, RightHip = { 34, 0, 0 }, RightKnee = { -20, 0, 0 }, LeftHip = { 10, 0, 0 }, LeftKnee = { -40, 0, 0 } },
		},
	},
	EsquiveIzquierda = {
		Duracion = 0.42,
		Cuadros = {
			{ T = 0.06, Root = { -8, 0, 24 }, Waist = { 0, 0, -8 }, RightShoulder = { 10, 0, 50 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 40, 0, 10 }, LeftElbow = { 70, 0, 0 }, RightHip = { 0, 0, 18 }, LeftHip = { 24, 0, -8 }, LeftKnee = { -44, 0, 0 } },
			{ T = 0.24, Root = { -8, 0, 24 }, Waist = { 0, 0, -8 }, RightShoulder = { 10, 0, 50 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 40, 0, 10 }, LeftElbow = { 70, 0, 0 }, RightHip = { 0, 0, 18 }, LeftHip = { 24, 0, -8 }, LeftKnee = { -44, 0, 0 } },
		},
	},
	EsquiveDerecha = {
		Duracion = 0.42,
		Cuadros = {
			{ T = 0.06, Root = { -8, 0, -24 }, Waist = { 0, 0, 8 }, LeftShoulder = { 10, 0, -50 }, LeftElbow = { 40, 0, 0 }, RightShoulder = { 40, 0, -10 }, RightElbow = { 70, 0, 0 }, LeftHip = { 0, 0, -18 }, RightHip = { 24, 0, 8 }, RightKnee = { -44, 0, 0 } },
			{ T = 0.24, Root = { -8, 0, -24 }, Waist = { 0, 0, 8 }, LeftShoulder = { 10, 0, -50 }, LeftElbow = { 40, 0, 0 }, RightShoulder = { 40, 0, -10 }, RightElbow = { 70, 0, 0 }, LeftHip = { 0, 0, -18 }, RightHip = { 24, 0, 8 }, RightKnee = { -44, 0, 0 } },
		},
	},
	LanzaSolar = { -- la arroja como una jabalina
		Duracion = 0.9,
		Cuadros = {
			{ T = 0.18, Root = { 0, -20, 0 }, Waist = { 10, -46, 0 }, RightShoulder = { 140, 0, 46 }, RightElbow = { 75, 0, 0 }, LeftShoulder = { 92, 0, 40 }, LeftElbow = { 4, 0, 0 } },
			{ T = 0.32, Root = { 0, -22, 0 }, Waist = { 14, -50, 0 }, RightShoulder = { 142, 0, 48 }, RightElbow = { 82, 0, 0 }, LeftShoulder = { 94, 0, 44 }, LeftElbow = { 4, 0, 0 } },
			{ T = 0.39, Root = { -14, 20, 0 }, Waist = { -18, 44, 0 }, RightShoulder = { 124, 0, 44 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -36, 0, -18 }, LeftElbow = { 40, 0, 0 } },
			{ T = 0.62, Root = { -14, 20, 0 }, Waist = { -18, 44, 0 }, RightShoulder = { 120, 0, 44 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -36, 0, -18 }, LeftElbow = { 40, 0, 0 } },
		},
	},
	PozoNegro = { -- levanta el puño y tira hacia abajo
		Duracion = 1,
		Cuadros = {
			{ T = 0.2, Waist = { 10, -8, 0 }, Neck = { 14, 0, 0 }, RightShoulder = { 174, 0, 8 }, RightElbow = { 8, 0, 0 }, LeftShoulder = { -14, 0, -24 }, LeftElbow = { 20, 0, 0 } },
			{ T = 0.36, Waist = { 12, -8, 0 }, Neck = { 14, 0, 0 }, RightShoulder = { 178, 0, 8 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { -14, 0, -24 }, LeftElbow = { 20, 0, 0 } },
			{ T = 0.44, Waist = { -22, 14, 0 }, Neck = { 12, 0, 0 }, RightShoulder = { 62, 0, -4 }, RightElbow = { 58, 0, 0 }, LeftShoulder = { -30, 0, -26 }, LeftElbow = { 24, 0, 0 } },
			{ T = 0.72, Waist = { -22, 14, 0 }, Neck = { 12, 0, 0 }, RightShoulder = { 60, 0, -4 }, RightElbow = { 62, 0, 0 }, LeftShoulder = { -30, 0, -26 }, LeftElbow = { 24, 0, 0 } },
		},
	},
	PasoEspectral = { -- se agacha y corta al pasar
		Duracion = 0.65,
		Cuadros = {
			{ T = 0.1, Root = { -26, 0, 0 }, Waist = { -10, -34, 0 }, Neck = { 24, 0, 0 }, RightShoulder = { 30, 0, -50 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { -50, 0, -14 }, LeftElbow = { 20, 0, 0 } },
			{ T = 0.24, Root = { -20, 0, 0 }, Waist = { -6, 36, 0 }, Neck = { 18, 0, 0 }, RightShoulder = { 70, 0, 84 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { -50, 0, -24 }, LeftElbow = { 20, 0, 0 } },
			{ T = 0.4, Root = { -20, 0, 0 }, Waist = { -6, 38, 0 }, Neck = { 18, 0, 0 }, RightShoulder = { 66, 0, 88 }, RightElbow = { 4, 0, 0 }, LeftShoulder = { -50, 0, -24 }, LeftElbow = { 20, 0, 0 } },
		},
	},
	GuardiaDeHueso = { -- toca el suelo y los levanta
		Duracion = 1,
		Cuadros = {
			{ T = 0.2, Waist = { -38, 0, 0 }, Neck = { 16, 0, 0 }, RightShoulder = { 46, 0, 10 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { 46, 0, -10 }, LeftElbow = { 10, 0, 0 } },
			{ T = 0.45, Waist = { 12, 0, 0 }, Neck = { 8, 0, 0 }, RightShoulder = { 110, 0, 50 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 110, 0, -50 }, LeftElbow = { 40, 0, 0 } },
			{ T = 0.72, Waist = { 12, 0, 0 }, Neck = { 8, 0, 0 }, RightShoulder = { 114, 0, 52 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 114, 0, -52 }, LeftElbow = { 40, 0, 0 } },
		},
	},
	Desatar = {
		Duracion = 1.3,
		Cuadros = {
			{ T = 0.14, Waist = { -30, 0, 0 }, Neck = { -14, 0, 0 }, RightShoulder = { 60, 0, -34 }, RightElbow = { 100, 0, 0 }, LeftShoulder = { 60, 0, 34 }, LeftElbow = { 100, 0, 0 } },
			{ T = 0.3, Waist = { 20, 0, 0 }, Neck = { 24, 0, 0 }, RightShoulder = { -10, 0, 74 }, RightElbow = { 34, 0, 0 }, LeftShoulder = { -10, 0, -74 }, LeftElbow = { 34, 0, 0 } },
			{ T = 0.95, Waist = { 22, 0, 0 }, Neck = { 24, 0, 0 }, RightShoulder = { -12, 0, 78 }, RightElbow = { 34, 0, 0 }, LeftShoulder = { -12, 0, -78 }, LeftElbow = { 34, 0, 0 } },
		},
	},
	Beber = {
		Duracion = 1.4,
		Cuadros = {
			{ T = 0.25, Waist = { 2, 0, 0 }, RightShoulder = { 96, 36, -4 }, RightElbow = { 56, 0, 0 }, RightWrist = { 8, 18, 0 } },
			{ T = 0.45, Waist = { 8, 0, 0 }, Neck = { 22, 0, 0 }, RightShoulder = { 105, 39, -4 }, RightElbow = { 60, 0, 0 }, RightWrist = { 13, 33, 4 } },
			{ T = 1.1, Waist = { 10, 0, 0 }, Neck = { 28, 0, 0 }, RightShoulder = { 114, 31, -6 }, RightElbow = { 60, 0, 0 }, RightWrist = { 11, 34, -12 } },
		},
	},
	Quebrado = { -- sin aire, con los brazos colgando
		Duracion = 0.7,
		Sostener = true,
		Cuadros = {
			{ T = 0.12, Root = { 10, 0, 0 }, Waist = { 20, 14, 0 }, Neck = { 18, 0, 0 }, RightShoulder = { -20, 0, 34 }, RightElbow = { 20, 0, 0 }, LeftShoulder = { -20, 0, -34 }, LeftElbow = { 20, 0, 0 } },
			{ T = 0.45, Root = { -6, 0, 0 }, Waist = { -44, 0, 0 }, Neck = { -18, 0, 0 }, RightShoulder = { 34, 0, 10 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { 34, 0, -10 }, LeftElbow = { 10, 0, 0 } },
		},
	},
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
}

-- De grados a rotaciones. Si un cuadro no menciona una articulación, repite la del anterior.
for _, animacion in ANIMACIONES do
	local anterior: { [string]: CFrame } = {}
	for _, cuadro in animacion.Cuadros do
		local giros = table.clone(anterior)
		for nombre, grados in cuadro :: any do
			if nombre ~= "T" then
				giros[nombre] = CFrame.Angles(math.rad(grados[1]), math.rad(grados[2]), math.rad(grados[3]))
			end
		end
		cuadro.Giros = giros
		anterior = giros
	end
end

type Activa = {
	Nombre: string,
	Animacion: Animacion,
	Tiempo: number,
	Ritmo: number, -- lo rápido que va; 1 es lo normal
	Congelada: number,
	Desde: { [string]: CFrame }, -- cómo estaba el cuerpo al empezar
	Suelta: boolean,
}

local activas: { [Model]: Activa } = {}
local articulaciones: { [Model]: { [string]: any } } = {}

local function buscarArticulaciones(modelo: Model): { [string]: any }
	local encontradas = articulaciones[modelo]
	if not encontradas then
		encontradas = {}
		for _, objeto in modelo:GetDescendants() do
			if objeto:IsA("AnimationConstraint") or objeto:IsA("Motor6D") then
				encontradas[objeto.Name] = objeto
			end
		end
		articulaciones[modelo] = encontradas
		modelo.Destroying:Once(function()
			articulaciones[modelo] = nil
			activas[modelo] = nil
		end)
	end
	return encontradas
end

local Poses = {}

-- Con "aviso", el golpe de la pose cae justo a esos segundos.
function Poses.Reproducir(modelo: Model, nombre: string, aviso: number?)
	local animacion = ANIMACIONES[nombre]
	local previa = activas[modelo]
	if not animacion or (previa and previa.Nombre == nombre and not previa.Suelta) then
		return
	end
	local desde = {}
	if previa then
		local partes = buscarArticulaciones(modelo)
		for _, cuadro in previa.Animacion.Cuadros do
			for articulacion in (cuadro :: any).Giros do
				desde[articulacion] = partes[articulacion] and partes[articulacion].Transform
			end
		end
	end
	activas[modelo] = {
		Nombre = nombre,
		Animacion = animacion,
		Tiempo = 0,
		Ritmo = if aviso and animacion.Pega then animacion.Pega / aviso else 1,
		Congelada = 0,
		Desde = desde,
		Suelta = not animacion.Sostener,
	}
end

-- Termina una pose sostenida, como el bloqueo.
function Poses.Soltar(modelo: Model, nombre: string)
	local activa = activas[modelo]
	if activa and activa.Nombre == nombre and not activa.Suelta then
		local cuadros = activa.Animacion.Cuadros
		activa.Suelta = true
		activa.Tiempo = cuadros[#cuadros].T
	end
end

-- Congela la pose un instante: hace que el golpe se sienta pesado.
function Poses.Congelar(modelo: Model, segundos: number)
	local activa = activas[modelo]
	if activa then
		activa.Congelada = segundos
	end
end

local function suavizar(x: number): number
	return 1 - (1 - math.clamp(x, 0, 1)) ^ 2
end

local function aplicar(modelo: Model, activa: Activa)
	local cuadros = activa.Animacion.Cuadros :: { any }
	local partes = buscarArticulaciones(modelo)
	local t = activa.Tiempo
	local siguiente
	for i, cuadro in cuadros do
		if t < cuadro.T then
			siguiente = i
			break
		end
	end

	if siguiente == 1 then
		local avance = suavizar(t / cuadros[1].T)
		for nombre, giro in cuadros[1].Giros do
			local parte = partes[nombre]
			if parte then
				parte.Transform = (activa.Desde[nombre] or parte.Transform):Lerp(giro, avance)
			end
		end
	elseif siguiente then
		local a, b = cuadros[siguiente - 1], cuadros[siguiente]
		local avance = suavizar((t - a.T) / (b.T - a.T))
		for nombre, giro in b.Giros do
			local parte = partes[nombre]
			if parte then
				parte.Transform = (a.Giros[nombre] or parte.Transform):Lerp(giro, avance)
			end
		end
	else
		local ultimo = cuadros[#cuadros]
		local salida = if activa.Suelta then (t - ultimo.T) / (activa.Animacion.Duracion - ultimo.T) else 0
		if salida >= 1 then
			activas[modelo] = nil
			return
		end
		for nombre, giro in ultimo.Giros do
			local parte = partes[nombre]
			if parte then
				parte.Transform = giro:Lerp(parte.Transform, suavizar(salida))
			end
		end
	end
end

-- Justo después de la animación normal y antes de la física.
RunService.PreSimulation:Connect(function(paso)
	for modelo, activa in activas do
		if activa.Congelada > 0 then
			activa.Congelada -= paso
		else
			activa.Tiempo += paso * activa.Ritmo
		end
		aplicar(modelo, activa)
	end
end)

return Poses
