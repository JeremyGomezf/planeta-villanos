-- Los sueros. Cada uno da una ventaja y una desventaja. Se lleva uno a la vez: beber otro
-- lo reemplaza. Casi todos los números multiplican lo normal: 1.2 es un 20 % más.

export type Suero = {
	Nombre: string,
	Resumen: string, -- lo muestra Roblox al pasar el ratón por su casilla
	Color: Color3, -- del líquido
	Dano: number?,
	Velocidad: number?, -- al caminar y al correr
	Esquive: number?, -- lo que tardan en volver los esquives
	Vida: number?,
	Cura: number?, -- vida por segundo, además de la que ya da Roblox
	CuraEnCalma: number?, -- lo mismo, tras un rato sin recibir daño
	Ancho: number?, -- cómo le cambia el cuerpo
	Fondo: number?,
}

local Sueros: { [string]: Suero } = {
	Fuerza = {
		Nombre = "Suero de Fuerza",
		Resumen = "Pegas más fuerte y caminas más lento",
		Color = Color3.fromRGB(150, 44, 32),
		Dano = 1.2,
		Velocidad = 0.85,
		Ancho = 1.18,
		Fondo = 1.22,
	},
	Velocidad = {
		Nombre = "Suero de Velocidad",
		Resumen = "Corres y esquivas más, con menos vida",
		Color = Color3.fromRGB(206, 158, 62),
		Velocidad = 1.25,
		Esquive = 0.65,
		Vida = 0.8,
		Ancho = 0.94,
		Fondo = 0.92,
	},
	Regeneracion = {
		Nombre = "Suero de Regeneración",
		Resumen = "Recuperas vida solo y pegas más suave",
		Color = Color3.fromRGB(70, 122, 66),
		Dano = 0.85,
		Cura = 1,
		CuraEnCalma = 8,
	},
}

return Sueros
