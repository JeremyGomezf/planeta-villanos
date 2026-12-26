"""Escribe src/Compartido/Planeta.luau con el lugar, el tamaño y la luz de cada tierra. (py -3.14)"""
import json,sys; sys.path.insert(0,"planeta"); import lugares
LUZ=dict(l.split(":") for l in """nucleo:Encapotado trueno:Tormenta llegada:Dia doble:Dia vigilada:Encapotado cuspide:Manana piedra:Dia telones:Dorada tranquilas:Manana jardin:Dia muralla:Encapotado miniatura:Manana demolicion:Polvo
coraza:Dia pisos:Anochecer roja:Polvo lunas:Noche mordida:Dorada sinterminar:Bruma plomo:Dorada colosos:Mediodia dunas:Anochecer tirano:Polvo baldias:Dorada marseco:Mediodia ecos:Mediodia hoguera:Niebla espada:Manana fin:Penumbra
brasa:Penumbra reves:Manana revuelto:Dorada velada:Niebla rota:Encapotado vuelven:Anochecer refugio:Manana orden:Bruma enjambre:Penumbra maestros:Manana milislas:Dia valientes:Dia tortuga:Mediodia dormido:Dorada telas:Encapotado
viejo:Noche amurallada:Encapotado canadas:Anochecer plato:Anochecer repetida:Encapotado cuarentena:Niebla corona:Dorada vigias:Dorada nuevo:Dia academia:Dorada hueco:Encapotado hielo:Polar pretendientes:Manana abuelo:Dorada
colmillos:Dia gigantes:Manana osos:Encapotado charca:Dia archivo:Encapotado luna:Noche partida:Encapotado halcones:Dia hierro:Encapotado fraguas:Penumbra""".split())
GRUPO={"nuc2":"nuc",**{f"esp{k}":"esp" for k in range(1,8)}}; NOM={**lugares.CONT,"isla":"Islas sueltas"}
L=json.load(open("planeta/reparto.json"))["lugares"]; porc={}
for l in L: c=GRUPO.get(l["cont"],l["cont"]); porc.setdefault(c if c in NOM else "isla",[]).append(l)
o=['''-- Las tierras del planeta: dónde está el centro de cada una, qué tan grande es y
-- qué luz tiene. El norte es -Z. Las luces se definen en Cliente/Ambiente.

export type Tierra = {
	Nombre: string,
	Continente: string,
	X: number,
	Z: number,
	Radio: number,
	Luz: string | { string },
}

local CONTINENTES = {''']
for c in ["nuc","met","est","are","mal","sur","esp","sin","dis","sel","gue","isla"]:
    o.append(f'\t{{\n\t\tNombre = "{NOM[c]}",\n\t\tTierras = {{')
    for l in porc[c]:
        luz='{ "Dia", "Anochecer", "Noche", "Manana" }' if l["clave"]=="horas" else f'"{LUZ[l["clave"]]}"'
        o.append(f'\t\t\t{{ Nombre = "{l["nombre"]}", X = {round(l["x"])}, Z = {round(l["z"])}, Radio = {round(l["r"])}, Luz = {luz} }},')
    o.append("\t\t},\n\t},")
o.append('''}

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
''')
assert sum(map(len,porc.values()))==69
open(r"../src/Compartido/Planeta.luau","w",encoding="utf-8",newline="\n").write("\n".join(o))
print({NOM[k]:len(v) for k,v in porc.items()})
