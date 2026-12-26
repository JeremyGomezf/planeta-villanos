"""Escribe src/Compartido/Planeta.luau con el lugar, el tamaño y la luz de cada tierra sobre la esfera."""
import sys,numpy as np,re; sys.path[:0]=["redondo","planeta","ensayo"]; import lugares
from luces import LUZ,GRUPO,NOM
A=np.load("redondo/acomodo.npz",allow_pickle=True); K=[str(k) for k in A["K"]]; P,G,M,CEN,B,Rk=A["P"],A["G"],A["M"],A["cen"],A["B"],A["Rk"]; R=float(A["R"])
def bola(p,b):
    d=np.asarray(p,float)-CEN[b]; r=np.hypot(*d); a=r/R; t=d/r if r>1e-6 else np.array([1.,0]); return M[b]@np.array([t[0]*np.sin(a),np.cos(a),t[1]*np.sin(a)])
def rumbo(k):
    v=bola(P[k],B[k]); assert np.allclose(v,G[k],atol=2e-3),(K[k],v,G[k]); n=np.array([0,1.,0])-v*v[1]; n/=max(np.linalg.norm(n),1e-9); e=np.cross(n,v); q=bola(P[k]+np.array([0,-10.]),B[k])-v; return np.degrees(np.arctan2(q@e,q@n))%360
[rumbo(k) for k in range(len(K))]
porc={}; import json
lug={l["clave"]:l for l in json.load(open("planeta/reparto.json"))["lugares"]}
for k,c in enumerate(K): g=GRUPO.get(lug[c]["cont"],lug[c]["cont"]); porc.setdefault(g if g in NOM else "isla",[]).append(k)
o=['''-- Las tierras del planeta: dónde está el centro de cada una, qué tan grande es y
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

local CONTINENTES = {''']
for c in ["nuc","met","est","are","mal","sur","esp","sin","dis","sel","gue","isla"]:
    o.append(f'\t{{\n\t\tNombre = "{NOM[c]}",\n\t\tTierras = {{')
    for k in porc[c]:
        v=G[k]; lat=round(np.degrees(np.arcsin(v[1])),1)+0.; lon=round(np.degrees(np.arctan2(-v[2],v[0])),1)+0.
        if K[k]=="nucleo": lon=0.
        luz='{ "Dia", "Anochecer", "Noche", "Manana" }' if K[k]=="horas" else f'"{LUZ[K[k]]}"'; q=f'{{ Nombre = "{lugares.T[k][1]}", Latitud = {lat:g}, Longitud = {lon:g}, Radio = {round(float(Rk[k]))}, Luz = {luz}'
        if K[k]=="horas": q=q.replace("{ Nombre","{\n\t\t\t\tNombre").replace(", Latitud",",\n\t\t\t\tLatitud").replace(", Longitud",",\n\t\t\t\tLongitud").replace(", Radio",",\n\t\t\t\tRadio").replace(", Luz",",\n\t\t\t\tLuz")+f',\n\t\t\t\tRumbo = {rumbo(k):.0f},\n\t\t\t}},'
        else: q+=" },"
        o.append("\t\t\t"+q)
    o.append("\t\t},\n\t},")
o.append('''}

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

-- Donde se aparece al entrar al juego.
Planeta.LLEGADA = Vector3.zero
for _, tierra in Planeta.Tierras do
	if tierra.Nombre == "Isla de Llegada" then
		Planeta.LLEGADA = Esfera.CENTRO + tierra.Direccion * Esfera.RADIO
	end
end

return Planeta
''')
open(sys.argv[1] if len(sys.argv)>1 else "../src/Compartido/Planeta.luau","w",encoding="utf-8",newline="\n").write("\n".join(o)); print(len(K),"tierras",sum(len(v) for v in porc.values()))
