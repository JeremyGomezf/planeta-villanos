-- Los números de la pelea. Para cambiar cómo se siente el combate, empiecen aquí.
-- Tiempo en segundos, distancia en studs, velocidad en studs por segundo.

return {
	Golpe = {
		Dano = { 3, 3, 4, 4 },
		Preparacion = 0.18, -- del clic al impacto
		Intervalo = 0.36, -- entre golpes seguidos
		Pausa = 1.2, -- después del cuarto golpe
		TiempoCombo = 1.5, -- sin golpear más que esto, el combo empieza de nuevo
		Caja = Vector3.new(7, 8, 8), -- ancho, alto y largo de la zona que golpea
		CajaAbajo = Vector3.new(7, 12, 8), -- la zona al aplastar desde el aire
		AlturaAbajo = -5, -- baja hasta el suelo, también si el rival está cuesta abajo
		Aturdir = 0.75,
		Empuje = 10,
		PausaPorBloqueo = 0.36, -- lo que pierde quien golpea una guardia: tarda el doble en volver a pegar
	},

	-- El cuarto golpe derriba y cambia según el salto.
	Remate = {
		Normal = { Lejos = 32, Arriba = 20, Derribo = 1.6 },
		Arriba = { Lejos = 5, Arriba = 62, Derribo = 2 },
		-- Si el rival ya está en el suelo no baja: rebota un poco.
		Abajo = { Lejos = 3, Arriba = -60, Rebote = 10, Derribo = 1.7, RompeGuardia = true, PegaEnSuelo = true },
	},

	Bloqueo = {
		Espera = 0.2, -- después de golpear, antes de poder bloquear
	},

	-- Los esquives del mismo grupo comparten enfriamiento. El lateral gira con la cámara, así que
	-- sirve para ponerse a la espalda de alguien.
	Esquive = {
		Lateral = { Velocidad = 52, Duracion = 0.28, Enfriamiento = 2, Grupo = "Lateral" },
		Atras = { Velocidad = 58, Duracion = 0.4, Enfriamiento = 5, Grupo = "Largo" },
		-- Hacia el frente termina en un golpe si choca con alguien.
		Frente = {
			Velocidad = 66,
			Duracion = 0.45,
			Enfriamiento = 5,
			Grupo = "Largo",
			Contacto = 5,
			Dano = 4,
			Aturdir = 0.8,
		},
	},

	-- Levantarse antes de tiempo con un esquive mientras estás derribado. Hace falta tenerlo a
	-- 100: se recarga dando y recibiendo golpes, y se llena al vencer a otro jugador.
	Escape = { PorDano = 2, PorRecibir = 2, PorSegundo = 2, Intocable = 0.8 },

	Proteccion = {
		Aparecer = 3,
		Levantarse = 0.5,
	},

	-- Se llena peleando. Al desatarla, todo pega más fuerte por un tiempo.
	Furia = {
		PorDano = 1,
		PorRecibir = 0.5,
		Duracion = 20,
		Fuerza = 1.4,
		Enfriamiento = 0.6, -- los poderes se recargan en este porcentaje del tiempo
		Radio = 14,
		Dano = 5,
		Derribo = 1.5,
		Cura = 25, -- vida que devuelve al desatarla
	},

	-- Lo que hace cada suero está en Sueros.
	Suero = {
		Trago = 1.1, -- lo que tarda en beberse; si te pegan, no te lo tomas
		Calma = 6, -- segundos sin recibir golpes para curarse más rápido, con el que cura
	},

	-- En qué se nota pelear con cada bando.
	Bandos = {
		Conquistadores = { Dano = 1.05 },
		Renegados = { Velocidad = 1.05 },
	} :: { [string]: { [string]: number } },

	-- Seguir a un enemigo con la cámara.
	Fijar = {
		Alcance = 70, -- hasta dónde se puede fijar
		Perder = 95, -- si se aleja más que esto, se suelta
		Angulo = 45, -- grados desde el centro de la pantalla
		Inclinacion = 15, -- grados que mira hacia abajo
		Lado = 1.75, -- cuánto se corre a la derecha; es lo que usa Roblox con Mayús
		Rapidez = 12, -- qué tan rápido gira
	},

	Velocidad = {
		Caminar = 16,
		Correr = 26,
		EmpezarACorrer = 0.6, -- segundos caminando sin pelear
		Golpeando = 9,
		Bloqueando = 6,
	},
	Salto = 7.2,
	CambiarPoder = 3, -- segundos para estrenar un poder recién puesto en la barra

	-- Saltar otra vez apoyándose en una pared. Con poca vida quedan menos saltos.
	Pared = { Saltos = 3, Arriba = 50, Afuera = 24 },
	-- Subirse a un borde que quede a mano al saltar contra él.
	Trepar = { Alto = 3.6, Rapidez = 9 },
}
