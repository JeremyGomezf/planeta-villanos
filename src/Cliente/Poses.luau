-- Animaciones de pelea hechas con código: mueven las articulaciones encima de
-- la animación normal, sin subir nada a Roblox. Cuando el equipo tenga
-- animaciones propias, pueden reemplazar estas.
--
-- Las de los enemigos están en PosesDeEnemigos.
--
-- Cada cuadro tiene un tiempo T y los grados {X, Y, Z} de cada articulación.
--   Hombros y caderas: +X lleva el brazo o la pierna al frente, +Z a la derecha.
--   Codos: +X dobla. Rodillas: -X dobla.
--   Cintura y cuerpo (Root): -X inclina al frente, +Y gira a la izquierda.
--
-- Las criaturas que no son personas tienen otros huesos (ver Criaturas); una pose puede llevar
-- los de las dos, y a cada quien se le mueven los que tenga. En Root y Cadera un cuarto número
-- sube o baja el cuerpo: 3 es lo que mide la pierna.
--
-- "Pega" es el momento del golpe en los ataques que avisan antes: la pose se estira o se
-- encoge para que caiga justo cuando el servidor pega (ver Servidor/Tecnicas).

local RunService = game:GetService("RunService")

local Criaturas = require(script.Parent:WaitForChild("Criaturas"))
local PosesDeEnemigos = require(script.Parent:WaitForChild("PosesDeEnemigos"))

type Cuadro = { T: number, [string]: any }
type Animacion = {
	Duracion: number,
	Sostener: boolean?,
	Pega: number?,
	Gira: boolean?, -- el animal da la vuelta entero, con patas y todo
	Cuadros: { Cuadro },
}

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
	BloqueoConEscudo = { -- el antebrazo cruzado, con el escudo por fuera
		Duracion = 0.24,
		Sostener = true,
		Cuadros = {
			{ T = 0.08, Waist = { -12, 10, 0 }, Neck = { -4, -8, 0 }, RightShoulder = { 58, 90, 0 }, RightElbow = { 84, 0, 0 }, LeftShoulder = { 30, 0, -10 }, LeftElbow = { 70, 0, 0 } },
		},
	},
	Senalar = { -- quien da una misión, por dónde queda
		Duracion = 2.6,
		Cuadros = {
			{ T = 0.3, Waist = { 0, 14, 0 }, Neck = { 2, -12, 0 }, RightShoulder = { 88, 0, 10 }, RightElbow = { 4, 0, 0 } },
			{ T = 2.1, Waist = { 0, 14, 0 }, Neck = { 2, -12, 0 }, RightShoulder = { 88, 0, 10 }, RightElbow = { 4, 0, 0 } },
		},
	},
	Golpeado1 = {
		Duracion = 0.4,
		Cuadros = {
			{ T = 0.05, Root = { 8, 0, 0 }, Waist = { 16, 22, 0 }, Neck = { 14, 18, 0 }, RightShoulder = { -18, 0, 26 }, LeftShoulder = { -12, 0, -26 }, Cadera = { 4, 0, 4 }, Cuello = { 14, 20, 0 }, Cabeza = { 8, 12, 0 } },
			{ T = 0.14, Root = { 8, 0, 0 }, Waist = { 14, 20, 0 }, Neck = { 10, 14, 0 }, RightShoulder = { -14, 0, 22 }, LeftShoulder = { -10, 0, -22 } },
		},
	},
	Golpeado2 = {
		Duracion = 0.4,
		Cuadros = {
			{ T = 0.05, Root = { 8, 0, 0 }, Waist = { 16, -22, 0 }, Neck = { 14, -18, 0 }, RightShoulder = { -12, 0, 26 }, LeftShoulder = { -18, 0, -26 }, Cadera = { 4, 0, -4 }, Cuello = { 14, -20, 0 }, Cabeza = { 8, -12, 0 } },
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
	Apoyo = { -- se impulsa en una pared con la pierna
		Duracion = 0.42,
		Cuadros = {
			{ T = 0.05, Root = { -14, 0, 0 }, Waist = { -10, 0, 0 }, RightShoulder = { 60, 0, 30 }, RightElbow = { 50, 0, 0 }, LeftShoulder = { 60, 0, -30 }, LeftElbow = { 50, 0, 0 }, RightHip = { 86, 0, 0 }, RightKnee = { -96, 0, 0 }, LeftHip = { 20, 0, 0 }, LeftKnee = { -40, 0, 0 } },
			{ T = 0.2, Root = { 8, 0, 0 }, Waist = { 10, 0, 0 }, RightShoulder = { 150, 0, 24 }, RightElbow = { 14, 0, 0 }, LeftShoulder = { 150, 0, -24 }, LeftElbow = { 14, 0, 0 }, RightHip = { -14, 0, 0 }, RightKnee = { -10, 0, 0 }, LeftHip = { 34, 0, 0 }, LeftKnee = { -60, 0, 0 } },
		},
	},
	Trepar = { -- se cuelga del borde, empuja con los brazos y sube una rodilla
		Duracion = 0.55,
		Cuadros = {
			{ T = 0.05, Neck = { 18, 0, 0 }, RightShoulder = { 164, 0, 8 }, RightElbow = { 24, 0, 0 }, LeftShoulder = { 164, 0, -8 }, LeftElbow = { 24, 0, 0 }, RightHip = { 30, 0, 0 }, RightKnee = { -50, 0, 0 }, LeftHip = { 6, 0, 0 }, LeftKnee = { -30, 0, 0 } },
			{ T = 0.24, Waist = { -30, 0, 0 }, Neck = { 20, 0, 0 }, RightShoulder = { 26, 0, 16 }, RightElbow = { 34, 0, 0 }, LeftShoulder = { 26, 0, -16 }, LeftElbow = { 34, 0, 0 }, RightHip = { 96, 0, 0 }, RightKnee = { -108, 0, 0 }, LeftHip = { -6, 0, 0 }, LeftKnee = { -12, 0, 0 } },
		},
	},
	LanzaSolar = { -- la arroja como una jabalina
		Duracion = 0.9,
		Pega = 0.37,
		Cuadros = {
			{ T = 0.18, Root = { 0, -20, 0 }, Waist = { 10, -46, 0 }, RightShoulder = { 140, 0, 46 }, RightElbow = { 75, 0, 0 }, LeftShoulder = { 92, 0, 40 }, LeftElbow = { 4, 0, 0 } },
			{ T = 0.32, Root = { 0, -22, 0 }, Waist = { 14, -50, 0 }, RightShoulder = { 142, 0, 48 }, RightElbow = { 82, 0, 0 }, LeftShoulder = { 94, 0, 44 }, LeftElbow = { 4, 0, 0 } },
			{ T = 0.39, Root = { -14, 20, 0 }, Waist = { -18, 44, 0 }, RightShoulder = { 124, 0, 44 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -36, 0, -18 }, LeftElbow = { 40, 0, 0 } },
			{ T = 0.62, Root = { -14, 20, 0 }, Waist = { -18, 44, 0 }, RightShoulder = { 120, 0, 44 }, RightElbow = { 0, 0, 0 }, LeftShoulder = { -36, 0, -18 }, LeftElbow = { 40, 0, 0 } },
		},
	},
	PozoNegro = { -- levanta el puño y tira hacia abajo
		Duracion = 1,
		Pega = 0.42,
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
		Pega = 0.3,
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
	Aprender = { -- aprieta la piedra en el puño hasta deshacerla
		Duracion = 1.45,
		Cuadros = {
			{ T = 0.25, Waist = { 2, 0, 0 }, Neck = { -10, 0, 0 }, RightShoulder = { 76, 26, -8 }, RightElbow = { 76, 0, 0 } },
			{ T = 1, Waist = { -8, 0, 0 }, Neck = { -16, 0, 0 }, RightShoulder = { 70, 30, -12 }, RightElbow = { 92, 0, 0 } },
			{ T = 1.12, Waist = { 14, 0, 0 }, Neck = { 14, 0, 0 }, RightShoulder = { 88, 10, 26 }, RightElbow = { 34, 0, 0 } },
		},
	},
	Quebrado = { -- sin aire, con los brazos colgando
		Duracion = 0.7,
		Sostener = true,
		Cuadros = {
			{ T = 0.12, Root = { 10, 0, 0 }, Waist = { 20, 14, 0 }, Neck = { 18, 0, 0 }, RightShoulder = { -20, 0, 34 }, RightElbow = { 20, 0, 0 }, LeftShoulder = { -20, 0, -34 }, LeftElbow = { 20, 0, 0 }, Cadera = { 6, 0, 5 }, Cuello = { 20, 16, 0 }, Cabeza = { 14, 0, 0 } },
			{ T = 0.45, Root = { -6, 0, 0 }, Waist = { -44, 0, 0 }, Neck = { -18, 0, 0 }, RightShoulder = { 34, 0, 10 }, RightElbow = { 10, 0, 0 }, LeftShoulder = { 34, 0, -10 }, LeftElbow = { 10, 0, 0 }, Cadera = { -4, 0, -3, -0.35 }, Cuello = { -26, -8, 0 }, Cabeza = { -20, 0, 8 } },
		},
	},
}

for nombre, animacion in PosesDeEnemigos :: any do
	ANIMACIONES[nombre] = animacion
end

-- De grados a rotaciones. Si un cuadro no menciona una articulación, repite la del anterior.
for _, animacion in ANIMACIONES do
	local anterior: { [string]: CFrame } = {}
	for _, cuadro in animacion.Cuadros do
		local giros = table.clone(anterior)
		for nombre, grados in cuadro :: any do
			if nombre ~= "T" then
				giros[nombre] = CFrame.new(0, grados[4] or 0, 0)
					* CFrame.Angles(math.rad(grados[1]), math.rad(grados[2]), math.rad(grados[3]))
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
local altos: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any

-- Los huesos de las criaturas con forma de persona se llaman como las partes de Roblox.
local ARTICULACION: { [string]: string } = {
	LowerTorso = "Root",
	UpperTorso = "Waist",
	Head = "Neck",
	RightUpperArm = "RightShoulder",
	RightLowerArm = "RightElbow",
	RightHand = "RightWrist",
	RightUpperLeg = "RightHip",
	RightLowerLeg = "RightKnee",
	RightFoot = "RightAnkle",
	LeftUpperArm = "LeftShoulder",
	LeftLowerArm = "LeftElbow",
	LeftHand = "LeftWrist",
	LeftUpperLeg = "LeftHip",
	LeftLowerLeg = "LeftKnee",
	LeftFoot = "LeftAnkle",
}

local function buscarArticulaciones(modelo: Model): { [string]: any }
	local encontradas = articulaciones[modelo]
	if not encontradas then
		encontradas = {}
		for _, objeto in modelo:GetDescendants() do
			if objeto:FindFirstAncestorOfClass("Model") ~= modelo then
				continue -- es de quien lleva encima
			elseif objeto:IsA("AnimationConstraint") or objeto:IsA("Motor6D") then
				encontradas[objeto.Name] = objeto
			elseif objeto:IsA("Bone") then
				encontradas[ARTICULACION[objeto.Name] or objeto.Name] = objeto
			end
		end
		local humanoide = modelo:FindFirstChildOfClass("Humanoid")
		local raiz = modelo:FindFirstChild("HumanoidRootPart") :: BasePart?
		altos[modelo] = if humanoide and raiz then (humanoide.HipHeight + raiz.Size.Y / 2) / 3 else 1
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

-- Lo que sube o baja el cuerpo depende de lo alto que sea.
local function aSuAlto(giro: CFrame, alto: number): CFrame
	return if giro.Y ~= 0 then giro.Rotation + giro.Position * alto else giro
end

local function aplicar(modelo: Model, activa: Activa)
	local cuadros = activa.Animacion.Cuadros :: { any }
	local partes = buscarArticulaciones(modelo)
	local alto = altos[modelo] or 1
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
				parte.Transform = (activa.Desde[nombre] or parte.Transform):Lerp(aSuAlto(giro, alto), avance)
			end
		end
	elseif siguiente then
		local a, b = cuadros[siguiente - 1], cuadros[siguiente]
		local avance = suavizar((t - a.T) / (b.T - a.T))
		for nombre, giro in b.Giros do
			local parte = partes[nombre]
			if parte then
				local antes = a.Giros[nombre]
				parte.Transform = (if antes then aSuAlto(antes, alto) else parte.Transform):Lerp(aSuAlto(giro, alto), avance)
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
				parte.Transform = aSuAlto(giro, alto):Lerp(parte.Transform, suavizar(salida))
			end
		end
	end
	local puestos = (if siguiente then cuadros[siguiente] else cuadros[#cuadros]).Giros
	if puestos.Cadera and partes.Cadera and not activa.Animacion.Gira then
		Criaturas.Apoyar(modelo, puestos)
	end
end

function Poses.Paso(paso: number)
	Criaturas.Paso(paso)
	for modelo, activa in activas do
		if activa.Congelada > 0 then
			activa.Congelada -= paso
		else
			activa.Tiempo += paso * activa.Ritmo
		end
		aplicar(modelo, activa)
	end
end

-- Justo después de la animación normal y antes de la física.
RunService.PreSimulation:Connect(Poses.Paso)

return Poses
