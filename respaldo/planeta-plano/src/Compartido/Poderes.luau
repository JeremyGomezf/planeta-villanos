-- Los poderes. Para crear uno nuevo, agreguen una entrada: "Pieza" elige cómo
-- funciona (ver Servidor/Piezas) y el resto son sus números.

export type Poder = {
	Nombre: string,
	Orden: number, -- lugar en la barra, del 1 al 4
	Pieza: "Rayo" | "Area" | "Impulso" | "Invocacion",
	Color: Color3?,
	Enfriamiento: number,
	Preparacion: number, -- desde que se pulsa hasta que sale
	Recuperacion: number, -- después de salir, sin poder atacar
	Alcance: number,
	Dano: number,
	[string]: any,
}

local Poderes: { [string]: Poder } = {
	LanzaSolar = {
		Nombre = "Lanza Solar",
		Orden = 1,
		Pieza = "Rayo",
		Color = Color3.fromRGB(255, 226, 176),
		Enfriamiento = 12,
		Preparacion = 0.35,
		Recuperacion = 0.25,
		Alcance = 110,
		Dano = 12,
		Radio = 3,
		Derribo = 1.3,
		Lejos = 42,
		Arriba = 16,
		RompeGuardia = true,
	},
	PozoNegro = {
		Nombre = "Pozo Negro",
		Orden = 2,
		Pieza = "Area",
		Enfriamiento = 16,
		Preparacion = 0.4,
		Recuperacion = 0.2,
		Alcance = 55,
		Dano = 1.5, -- en cada pulso
		Radio = 14,
		Duracion = 2,
		Intervalo = 0.25,
		Atraccion = 16, -- velocidad con que arrastra
		Aturdir = 0.4,
	},
	PasoEspectral = {
		Nombre = "Paso Espectral",
		Orden = 3,
		Pieza = "Impulso",
		Enfriamiento = 10,
		Preparacion = 0.12,
		Recuperacion = 0.2,
		Alcance = 36,
		Dano = 8,
		Radio = 5,
		Aturdir = 0.9,
		Viaje = 0.12, -- lo que tarda en cruzar
	},
	GuardiaDeHueso = {
		Nombre = "Guardia de Hueso",
		Orden = 4,
		Pieza = "Invocacion",
		Color = Color3.fromRGB(226, 218, 190),
		Enfriamiento = 28,
		Preparacion = 0.45,
		Recuperacion = 0.2,
		Alcance = 0,
		Dano = 0,
		Cantidad = 2,
		Vida = 25,
		Fuerza = 0.5,
		Duracion = 12,
	},
}

return Poderes
