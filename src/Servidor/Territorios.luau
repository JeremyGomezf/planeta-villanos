-- Quién manda en cada tierra: dónde están sus campamentos y sus jefes, y quiénes son. Los dos
-- primeros números son los studs al este y al norte del centro de la tierra.
--
-- A menos de 160 studs de un jefe, los de un campamento se meterían en su pelea; y a menos de 65
-- de un punto de aparición, molestarían a quien acaba de volver. Cada jefe necesita un llano.
-- Quién es cada uno está en Enemigos. En las tierras que no están aquí no hay nadie a propósito.

export type Territorio = {
	Campamentos: { { any } },
	Regentes: { { any } }?,
	Alto: number?, -- desde qué altura se busca el suelo; hace falta si la tierra tiene montañas
}

local Territorios: { [string]: Territorio } = {
	-- El Núcleo. En la cima, un retazo de cada sitio; abajo, gente de todos ellos.
	["El Núcleo"] = {
		Alto = 230,
		Regentes = { { -8, -2, "Remendon" } },
		Campamentos = {
			{ -32, -176, "Draugr", "Escuadra", "Raptor" },
			{ 144, -216, "Valquiria", "Lobo", "Abanderado" },
			{ -56, 104, "Jotun", "Mole" },
			{ 80, -264, "Vampiro", "Tomado", "Mono" },
			{ -64, -272, "Cartabon", "Coloso" },
		},
	},
	["Cumbres del Trueno"] = {
		Alto = 230,
		Regentes = { { -112, 32, "Thor" } },
		Campamentos = {
			{ -80, 192, "Draugr", "Draugr", "Valquiria" },
			{ -144, -160, "Draugr", "Draugr", "Draugr" },
			{ 176, -104, "Draugr", "Draugr", "Jotun" },
			{ 192, 8, "Draugr", "Valquiria", "Valquiria" },
			{ 88, -200, "Jotun", "Draugr", "Valquiria" },
		},
	},

	-- Metrópolis Rota: la banda de El Casero. En las Colinas Tranquilas nadie molesta.
	["Ciudad Doble"] = {
		Regentes = { { 174, -132, "Casero" } },
		Campamentos = {
			{ 140, 60, "Cobrador", "Cobrador", "Ladrillero" },
			{ -228, 102, "Cobrador", "Cobrador", "Ladrillero", "Portero" },
			{ 24, -264, "Cobrador", "Cobrador", "Cobrador" },
			{ -72, 246, "Ladrillero", "Ladrillero", "Portero" },
			{ 204, 168, "Cobrador", "Cobrador", "Ladrillero", "Portero" },
		},
	},
	["Ciudad Vigilada"] = {
		Campamentos = {
			{ 150, 174, "Cobrador", "Cobrador", "Portero" },
			{ -30, -210, "Cobrador", "Cobrador", "Ladrillero" },
			{ 222, -24, "Cobrador", "Ladrillero", "Ladrillero" },
			{ -198, 102, "Cobrador", "Cobrador", "Cobrador", "Portero" },
		},
	},
	["La Cúspide"] = {
		Campamentos = {
			{ 84, 144, "Cobrador", "Cobrador", "Portero" },
			{ -216, 90, "Cobrador", "Cobrador", "Ladrillero" },
			{ -168, -168, "Portero", "Portero" },
		},
	},
	["Bosque de Piedra"] = {
		Campamentos = {
			{ -198, -60, "Cobrador", "Cobrador", "Ladrillero", "Portero" },
			{ 120, -102, "Cobrador", "Cobrador", "Cobrador" },
			{ -114, 156, "Ladrillero", "Ladrillero", "Cobrador" },
			{ 168, 48, "Cobrador", "Cobrador", "Portero" },
		},
	},
	["Colina de los Telones"] = {
		Campamentos = {
			{ 0, 156, "Cobrador", "Cobrador", "Ladrillero" },
			{ 114, 120, "Cobrador", "Cobrador", "Portero" },
			{ -72, 60, "Cobrador", "Ladrillero", "Ladrillero" },
		},
	},
	["Ciudad Jardín"] = {
		Campamentos = {
			{ 114, 72, "Cobrador", "Cobrador", "Ladrillero" },
			{ -18, -132, "Cobrador", "Cobrador", "Portero" },
			{ -168, 72, "Cobrador", "Cobrador", "Cobrador" },
		},
	},
	["Ciudad Ley"] = {
		Campamentos = {
			{ 66, 12, "Cobrador", "Cobrador", "Portero" },
			{ -12, -174, "Cobrador", "Cobrador", "Ladrillero" },
			{ 186, 30, "Cobrador", "Cobrador", "Cobrador" },
		},
	},
	["Villa Miniatura"] = {
		Campamentos = {
			{ -66, -120, "Cobrador", "Cobrador", "Ladrillero" },
			{ 72, -126, "Cobrador", "Portero" },
			{ 114, 60, "Cobrador", "Cobrador", "Cobrador" },
		},
	},
	["Patio de Demolición"] = {
		Campamentos = {
			{ -18, -60, "Ladrillero", "Ladrillero", "Portero" },
			{ -72, 126, "Ladrillero", "Cobrador", "Cobrador" },
			{ -162, 24, "Ladrillero", "Ladrillero", "Portero", "Portero" },
		},
	},

	-- Zona Estelar.
	["Ciudad Coraza"] = {
		Alto = 230,
		Campamentos = {
			{ -80, 104, "Escuadra", "Escuadra", "Plomada" },
			{ -16, -184, "Escuadra", "Cartabon" },
			{ 192, 0, "Escuadra", "Escuadra", "Escuadra" },
			{ 48, -96, "Plomada", "Plomada", "Cartabon" },
		},
	},
	["Dos Pisos"] = {
		Alto = 230,
		Campamentos = {
			{ -64, -176, "Escuadra", "Escuadra", "Plomada" },
			{ -176, -128, "Tomado", "Tomado", "Latigo" },
			{ -8, 160, "Charco", "Charco", "Charco" },
			{ -48, 56, "Escuadra", "Cartabon" },
		},
	},
	["Llanura Roja"] = {
		Alto = 230,
		Campamentos = {
			{ -128, -168, "Escarabajo", "Escarabajo" },
			{ -32, -120, "Coloso", "Coloso" },
			{ -96, 88, "Escarabajo", "Escarabajo", "Escarabajo" },
			{ 96, 40, "Raptor", "Raptor", "Coloso" },
		},
	},
	["Cementerio de Lunas"] = {
		Alto = 230,
		Campamentos = {
			{ 64, -128, "Tomado", "Tomado", "Latigo" },
			{ 208, 48, "Charco", "Charco", "Charco" },
			{ 184, -64, "Tomado", "Latigo", "Latigo" },
			{ -64, -176, "Tomado", "Tomado", "Charco", "Charco" },
		},
	},
	["La Mordida"] = {
		Alto = 230,
		Campamentos = {
			{ 56, 80, "Latigo", "Charco", "Charco" },
			{ -88, -96, "Escarabajo", "Escarabajo" },
			{ 56, -104, "Tomado", "Tomado", "Tomado" },
			{ -136, 40, "Mole", "Caido", "Caido" },
		},
	},
	["Tierra Sin Terminar"] = {
		Alto = 230,
		Campamentos = {
			{ 112, -112, "Escuadra", "Cartabon" },
			{ -8, 112, "Plomada", "Plomada" },
			{ -152, 8, "Escuadra", "Escuadra", "Plomada" },
		},
	},

	-- Mar de Arena.
	["Valle del Plomo"] = {
		Alto = 230,
		Campamentos = {
			{ -112, 16, "Cobrador", "Cobrador", "Cobrador" },
			{ -48, -192, "Cobrador", "Portero", "Portero" },
			{ 136, 160, "Cobrador", "Cobrador", "Ladrillero" },
			{ -192, -88, "Caido", "Caido", "Caido", "Caido" },
		},
	},
	["Arena de los Colosos"] = {
		Alto = 230,
		Regentes = { { -64, -112, "Montura" } },
		Campamentos = {
			{ -80, 176, "Raptor", "Raptor", "Raptor", "Raptor" },
			{ 184, -120, "Triceratops", "Triceratops" },
			{ 104, 32, "Raptor", "Raptor", "Coloso" },
			{ 216, 56, "Raptor", "Raptor", "Raptor" },
			{ 72, 128, "Raptor", "Raptor", "Triceratops" },
			{ -144, 128, "Coloso", "Coloso" },
		},
	},
	["Dunas de la Luna Doble"] = {
		Alto = 230,
		Campamentos = {
			{ -160, -104, "Momia", "Momia", "Momia" },
			{ -64, 64, "Lobo", "Lobo", "Lobo" },
			{ -168, 104, "Momia", "Momia", "Escarabajo" },
			{ 168, -32, "Momia", "Lobo", "Lobo" },
		},
	},
	["Páramo del Tirano"] = {
		Alto = 230,
		Campamentos = {
			{ 120, -128, "Raptor", "Raptor", "Raptor" },
			{ -168, 136, "Triceratops", "Triceratops" },
			{ 56, 160, "Coloso", "Coloso" },
			{ -128, -24, "Raptor", "Raptor", "Coloso" },
		},
	},
	["Tierras Baldías"] = {
		Alto = 230,
		Campamentos = {
			{ -72, -96, "Raptor", "Raptor", "Raptor" },
			{ -40, 56, "Escarabajo", "Escarabajo" },
			{ 48, -136, "Coloso", "Raptor", "Raptor" },
			{ 72, 64, "Mole", "Mole" },
		},
	},
	["Mar Seco"] = {
		Alto = 230,
		Campamentos = {
			{ 96, 32, "Momia", "Momia", "Momia" },
			{ -56, 152, "Escarabajo", "Escarabajo" },
			{ 48, -64, "Momia", "Momia", "Draugr" },
		},
	},
	["Valle de los Ecos"] = {
		Alto = 230,
		Campamentos = {
			{ -16, -32, "Trepador", "Trepador", "Trepador" },
			{ 0, 152, "Coloso", "Coloso" },
			{ 112, 144, "Lobo", "Lobo", "Lobo" },
		},
	},

	-- Reino Maldito.
	["Condado de la Hoguera"] = {
		Alto = 230,
		Campamentos = {
			{ -24, -120, "Vampiro", "Vampiro", "Vampiro" },
			{ 192, -88, "Lobo", "Lobo", "Lobo" },
			{ 144, 8, "Vampiro", "Vampiro", "Criatura" },
			{ 64, -200, "Caido", "Caido", "Caido", "Trepador" },
		},
	},
	["Lago de la Espada Rota"] = {
		Alto = 230,
		Campamentos = {
			{ -104, -120, "Draugr", "Draugr", "Abanderado" },
			{ -48, 184, "Abanderado", "Abanderado" },
			{ 144, -128, "Draugr", "Draugr", "Draugr" },
			{ -144, 96, "Valquiria", "Draugr", "Draugr" },
		},
	},
	["Reinos del Fin"] = {
		Alto = 230,
		Campamentos = {
			{ -120, 64, "Jotun", "Draugr", "Draugr" },
			{ -256, -16, "Draugr", "Draugr", "Valquiria" },
			{ 88, -128, "Caido", "Caido", "Caido", "Mole" },
			{ 192, -32, "Jotun", "Jotun" },
			{ 64, 88, "Vampiro", "Vampiro", "Draugr" },
		},
	},
	["La Brasa"] = {
		Alto = 230,
		Campamentos = {
			{ -96, -160, "Vampiro", "Vampiro", "Momia" },
			{ 144, -96, "Criatura", "Criatura" },
			{ -48, 184, "Mole", "Caido", "Caido" },
			{ -160, 80, "Vampiro", "Lobo", "Lobo" },
		},
	},
	["Tierra del Revés"] = {
		Alto = 230,
		Campamentos = {
			{ 128, 160, "Trepador", "Trepador", "Trepador" },
			{ -152, -144, "Vampiro", "Vampiro", "Trepador" },
			{ 16, 176, "Caido", "Caido", "Caido", "Caido" },
			{ 64, -40, "Mono", "Mono" },
		},
	},

	-- Sur Prohibido.
	["Tierra Rota"] = {
		Campamentos = {
			{ -88, 8, "Coloso", "Coloso" },
			{ 56, 48, "Mole", "Mole" },
			{ -184, -64, "Coloso", "Raptor", "Raptor" },
			{ 32, -96, "Caido", "Caido", "Mole" },
		},
	},
	["Tierra de los Que Vuelven"] = {
		Regentes = { { -112, -72, "Primero" } },
		Campamentos = {
			{ -80, 128, "Caido", "Caido", "Caido", "Caido", "Caido" },
			{ 72, 160, "Caido", "Caido", "Caido", "Mole" },
			{ 40, -190, "Caido", "Caido", "Caido", "Abanderado" },
			{ 80, 32, "Caido", "Caido", "Caido", "Trepador", "Trepador" },
			{ 152, -112, "Caido", "Caido", "Caido", "Caido", "Trepador" },
			{ -184, 84, "Caido", "Caido", "Mole", "Abanderado" },
		},
	},
	["El Orden"] = {
		Alto = 230,
		Regentes = { { -144, -136, "Corrector" } },
		Campamentos = {
			{ 168, -24, "Escuadra", "Escuadra", "Cartabon" },
			{ 112, 112, "Escuadra", "Escuadra", "Plomada" },
			{ -120, 128, "Escuadra", "Plomada", "Plomada" },
			{ 64, -64, "Escuadra", "Escuadra", "Plomada" },
			{ 48, -216, "Escuadra", "Escuadra", "Escuadra" },
			{ -168, 64, "Escuadra", "Plomada", "Cartabon" },
		},
	},
	["El Enjambre"] = {
		Alto = 230,
		Campamentos = {
			{ -32, -216, "Escarabajo", "Escarabajo", "Escarabajo" },
			{ 64, -128, "Trepador", "Trepador", "Trepador", "Trepador" },
			{ -112, -24, "Escarabajo", "Escarabajo", "Trepador" },
			{ 152, 16, "Latigo", "Trepador", "Trepador" },
		},
	},

	-- Islas del Espíritu.
	["Montaña de los Nueve Maestros"] = {
		Alto = 230,
		Campamentos = {
			{ 0, -232, "Mono", "Mono", "Mono" },
			{ 160, 168, "Mono", "Mono" },
			{ 216, -48, "Lobo", "Lobo", "Mono" },
			{ -208, 104, "Abanderado", "Abanderado" },
		},
	},
	["Costa de las Mil Islas"] = {
		Alto = 230,
		Campamentos = {
			{ 40, -168, "Cobrador", "Cobrador", "Portero" },
			{ -40, 104, "Cobrador", "Ladrillero", "Ladrillero" },
			{ 88, 112, "Draugr", "Draugr", "Draugr" },
			{ -64, -192, "Cobrador", "Cobrador", "Cobrador" },
		},
	},
	["Isla de las Valientes"] = {
		Alto = 230,
		Campamentos = {
			{ -208, 40, "Valquiria", "Valquiria", "Valquiria" },
			{ 200, -48, "Valquiria", "Valquiria" },
			{ 104, -96, "Valquiria", "Valquiria", "Abanderado" },
			{ 80, 72, "Criatura", "Criatura" },
		},
	},
	["Archipiélago Tortuga"] = {
		Alto = 230,
		Campamentos = {
			{ 16, 176, "Draugr", "Draugr", "Draugr" },
			{ -152, -48, "Draugr", "Draugr", "Mole" },
			{ 40, -184, "Cobrador", "Cobrador", "Portero" },
			{ 176, 32, "Charco", "Charco", "Charco" },
		},
	},
	["El Dormido"] = {
		Alto = 230,
		Campamentos = {
			{ -72, -112, "Mono", "Mono", "Mono" },
			{ 64, 40, "Escarabajo", "Escarabajo" },
			{ 8, -128, "Coloso", "Coloso" },
			{ 56, -32, "Mono", "Mono", "Escarabajo" },
			{ 104, 112, "Raptor", "Raptor", "Raptor" },
		},
	},
	["Las Cuatro Horas"] = {
		Alto = 230,
		Campamentos = {
			{ 0, -8, "Valquiria", "Momia", "Vampiro", "Lobo" },
		},
	},
	["Isla de las Telas"] = {
		Alto = 230,
		Campamentos = {
			{ 40, -104, "Trepador", "Trepador", "Trepador" },
			{ -96, 64, "Latigo", "Trepador", "Trepador" },
			{ 152, 8, "Escarabajo", "Escarabajo" },
		},
	},

	-- Ciudad Sin Sol.
	["Barrio Viejo"] = {
		Alto = 230,
		Campamentos = {
			{ 48, -72, "Vampiro", "Vampiro", "Vampiro" },
			{ -120, 16, "Cobrador", "Cobrador", "Portero" },
			{ -40, -136, "Lobo", "Lobo", "Lobo" },
			{ 40, 120, "Cobrador", "Ladrillero", "Ladrillero" },
		},
	},
	["Ciudad Amurallada"] = {
		Alto = 230,
		Campamentos = {
			{ 56, 128, "Portero", "Portero", "Cobrador" },
			{ 160, -144, "Cobrador", "Cobrador", "Ladrillero" },
			{ 120, -32, "Escuadra", "Escuadra", "Plomada" },
			{ -128, -16, "Cobrador", "Cobrador", "Cobrador", "Portero" },
		},
	},
	["Cañadas del Asesino"] = {
		Alto = 230,
		Campamentos = {
			{ 0, -216, "Vampiro", "Vampiro", "Vampiro" },
			{ -168, -104, "Caido", "Caido", "Caido", "Trepador" },
			{ 200, -80, "Lobo", "Lobo", "Lobo" },
			{ 0, 120, "Portero", "Portero" },
		},
	},
	["El Plató"] = {
		Alto = 230,
		Campamentos = {
			{ -192, 48, "Momia", "Criatura", "Vampiro", "Lobo" },
			{ -128, 152, "Raptor", "Raptor", "Triceratops" },
			{ 120, -160, "Vampiro", "Vampiro", "Momia" },
			{ 192, -48, "Criatura", "Criatura" },
		},
	},

	-- Tierra de los Distintos.
	["Corona de los Distintos"] = {
		Alto = 230,
		Campamentos = {
			{ -136, -176, "Escuadra", "Escuadra", "Cartabon" },
			{ 216, 16, "Plomada", "Plomada" },
			{ 88, -88, "Escuadra", "Escuadra", "Plomada" },
			{ -216, -48, "Escuadra", "Escuadra", "Escuadra" },
		},
	},
	["Llanura de los Vigías"] = {
		Alto = 230,
		Campamentos = {
			{ 128, -120, "Cartabon", "Cartabon" },
			{ -88, -96, "Plomada", "Plomada", "Plomada" },
			{ 24, -104, "Escuadra", "Escuadra", "Cartabon" },
			{ 16, 16, "Escuadra", "Escuadra", "Plomada" },
		},
	},
	["Barrio Nuevo"] = {
		Alto = 230,
		Campamentos = {
			{ 168, -8, "Cobrador", "Cobrador", "Ladrillero" },
			{ -8, -120, "Cobrador", "Cobrador", "Cobrador" },
			{ -128, 88, "Portero", "Ladrillero", "Ladrillero" },
		},
	},
	["Valle de la Academia"] = {
		Alto = 230,
		Campamentos = {
			{ -128, 120, "Escuadra", "Escuadra", "Plomada" },
			{ 72, -120, "Plomada", "Plomada" },
			{ 216, 0, "Escuadra", "Cartabon" },
		},
	},
	["El Hueco"] = {
		Alto = 230,
		Regentes = {
			{ 0, -8, "Musgo" },
			{ -176, -120, "Cuarzo" },
		},
		Campamentos = {
			{ 16, 184, "Mono", "Mono", "Mono" },
			{ 176, 48, "Escarabajo", "Escarabajo" },
			{ 152, -136, "Mono", "Mono", "Escarabajo" },
			{ -160, 128, "Mono", "Mono", "Escarabajo" },
		},
	},
	["Volcán de Hielo"] = {
		Alto = 230,
		Campamentos = {
			{ 192, 8, "Jotun", "Draugr", "Draugr" },
			{ 56, -192, "Draugr", "Draugr", "Draugr" },
			{ 160, -120, "Jotun", "Jotun" },
			{ 64, 184, "Valquiria", "Valquiria", "Draugr" },
		},
	},

	-- Selva Antigua.
	["Valle de los Colmillos"] = {
		Alto = 230,
		Campamentos = {
			{ 48, -40, "Raptor", "Raptor", "Raptor", "Raptor" },
			{ 64, 64, "Triceratops", "Triceratops" },
			{ -80, 152, "Raptor", "Raptor", "Coloso" },
			{ 176, 120, "Triceratops", "Raptor", "Raptor" },
		},
	},
	["Jardín de Gigantes"] = {
		Alto = 230,
		Campamentos = {
			{ 160, -48, "Escarabajo", "Escarabajo" },
			{ 64, 144, "Mono", "Mono", "Mono" },
			{ -160, -128, "Triceratops", "Triceratops" },
			{ -56, -192, "Escarabajo", "Mono", "Mono" },
		},
	},
	["Bosque de los Osos"] = {
		Alto = 230,
		Regentes = { { -192, 24, "PieGrande" } },
		Campamentos = {
			{ 32, 120, "Lobo", "Lobo", "Lobo", "Lobo" },
			{ 144, -64, "Momia", "Momia", "Momia", "Criatura" },
			{ -24, -216, "Vampiro", "Vampiro", "Vampiro" },
			{ -8, 32, "Criatura", "Lobo", "Lobo" },
			{ 136, -176, "Vampiro", "Vampiro", "Lobo" },
			{ 56, 208, "Momia", "Momia", "Vampiro" },
		},
	},

	-- Frente de Guerra.
	["Tierra Partida"] = {
		Alto = 230,
		Campamentos = {
			{ 248, -24, "Abanderado", "Abanderado", "Caido", "Caido" },
			{ 48, 184, "Escuadra", "Escuadra", "Escuadra" },
			{ -128, 208, "Coloso", "Coloso" },
			{ 192, -176, "Escuadra", "Escuadra", "Plomada" },
			{ -256, 0, "Mole", "Caido", "Caido" },
		},
	},
	["Campo de Halcones"] = {
		Alto = 230,
		Campamentos = {
			{ 48, -112, "Plomada", "Plomada", "Plomada" },
			{ -64, 48, "Valquiria", "Valquiria" },
			{ -64, -80, "Escuadra", "Escuadra", "Plomada" },
		},
	},
	["Estado de Hierro"] = {
		Alto = 230,
		Campamentos = {
			{ 176, 16, "Escuadra", "Escuadra", "Cartabon" },
			{ 24, 128, "Escuadra", "Escuadra", "Escuadra" },
			{ -24, -128, "Cartabon", "Cartabon" },
			{ -200, -64, "Abanderado", "Escuadra", "Escuadra" },
		},
	},
	["Las Fraguas"] = {
		Alto = 230,
		Campamentos = {
			{ 48, -200, "Cartabon", "Escuadra", "Escuadra" },
			{ -200, 40, "Jotun", "Jotun" },
			{ -144, 136, "Plomada", "Plomada", "Escuadra" },
			{ 144, 144, "Cartabon", "Cartabon" },
		},
	},

	-- Islas sueltas.
	["Mundo Revuelto"] = {
		Alto = 230,
		Campamentos = {
			{ -80, 48, "Lobo", "Raptor", "Escuadra" },
			{ 128, 88, "Cobrador", "Draugr", "Momia" },
			{ -48, -104, "Mono", "Tomado", "Caido" },
		},
	},
	["Isla Velada"] = {
		Alto = 230,
		Campamentos = {
			{ 104, -32, "Vampiro", "Vampiro" },
			{ -104, -48, "Momia", "Momia", "Momia" },
			{ -64, 88, "Caido", "Caido", "Trepador" },
		},
	},
	["Isla Repetida"] = {
		Alto = 230,
		Campamentos = {
			{ 0, -176, "Abanderado", "Abanderado", "Abanderado" },
			{ -24, 136, "Abanderado", "Abanderado" },
			{ 104, 136, "Abanderado", "Abanderado", "Abanderado" },
		},
	},
	["Provincia en Cuarentena"] = {
		Alto = 230,
		Regentes = { { 56, -8, "Huesped" } },
		Campamentos = {
			{ -104, -56, "Tomado", "Tomado", "Tomado", "Latigo" },
			{ -72, 96, "Tomado", "Tomado", "Charco", "Charco" },
			{ -168, 56, "Charco", "Charco", "Charco" },
			{ 88, 168, "Tomado", "Tomado", "Latigo" },
			{ 8, -184, "Latigo", "Charco", "Charco" },
		},
	},
	["Ciudad Charca"] = {
		Alto = 230,
		Campamentos = {
			{ -40, -56, "Charco", "Charco", "Charco" },
			{ 120, 16, "Latigo", "Charco", "Charco" },
			{ -16, -160, "Draugr", "Draugr", "Draugr" },
		},
	},
	["Archivo de Piedra"] = {
		Alto = 230,
		Campamentos = {
			{ 16, 104, "Momia", "Momia", "Momia" },
			{ 184, 0, "Criatura", "Momia", "Momia" },
			{ -88, 72, "Escuadra", "Plomada" },
		},
	},
	["La Luna Habitada"] = {
		Alto = 230,
		Campamentos = {
			{ 32, 24, "Lobo", "Lobo", "Lobo", "Lobo" },
			{ 24, -88, "Lobo", "Lobo", "Vampiro" },
			{ -112, -8, "Tomado", "Tomado", "Latigo" },
		},
	},
}

return Territorios
