"""Los continentes y sus territorios: clave, nombre, continente, ángulo desde el norte, distancia al centro, radio, costa (0 playa, 1 acantilado)."""
import numpy as np
CONT={"nuc":"El Núcleo","met":"Metrópolis Rota","est":"Zona Estelar","are":"Mar de Arena","mal":"Reino Maldito","sur":"Sur Prohibido","esp":"Islas del Espíritu","sin":"Ciudad Sin Sol","dis":"Tierra de los Distintos","sel":"Selva Antigua","gue":"Frente de Guerra"}
T=[l.split("|") for l in """nucleo|El Núcleo|nuc|0|0|290|1
trueno|Cumbres del Trueno|nuc2|38|830|235|1
llegada|Isla de Llegada|lleg|180|790|290|0
doble|Ciudad Doble|met|0|850|300|.6
vigilada|Ciudad Vigilada|met|-25|1250|235|.3
cuspide|La Cúspide|met|1|1420|240|.7
piedra|Bosque de Piedra|met|23|1290|235|.8
telones|Colina de los Telones|met|-22|1740|225|.4
tranquilas|Colinas Tranquilas|met|-7|1840|225|.1
jardin|Ciudad Jardín|met|8|1850|235|.5
muralla|Ciudad Ley|met|22|1750|235|.9
miniatura|Villa Miniatura|met|-13|2220|190|.1
demolicion|Patio de Demolición|met|13|2230|185|.7
coraza|Ciudad Coraza|est|44|1290|235|.7
pisos|Dos Pisos|est|60|1330|250|.8
roja|Llanura Roja|est|36|1750|250|.5
lunas|Cementerio de Lunas|est|50|1790|245|.5
mordida|La Mordida|est|63|1830|245|1
sinterminar|Tierra Sin Terminar|est|45|2210|205|.2
plomo|Valle del Plomo|are|80|1250|245|.6
colosos|Arena de los Colosos|are|102|1260|250|.3
dunas|Dunas de la Luna Doble|are|78|1750|260|0
tirano|Páramo del Tirano|are|93|1740|250|.5
baldias|Tierras Baldías|are|108|1740|245|.6
marseco|Mar Seco|are|86|2210|215|.1
ecos|Valle de los Ecos|are|101|2200|215|.5
hoguera|Condado de la Hoguera|mal|124|1330|245|.6
espada|Lago de la Espada Rota|mal|143|1390|240|.3
fin|Reinos del Fin|mal|121|1800|285|.8
brasa|La Brasa|mal|137|1850|245|.9
reves|Tierra del Revés|mal|150|1850|240|.9
revuelto|Mundo Revuelto|revu|130|2330|200|0
velada|Isla Velada|vela|112|2290|165|.2
rota|Tierra Rota|sur|180|1370|225|.9
vuelven|Tierra de los Que Vuelven|sur|163|1530|250|.2
refugio|El Refugio|sur|180|1720|150|1
orden|El Orden|sur|197|1530|250|.8
enjambre|El Enjambre|sur|180|2090|250|.5
maestros|Montaña de los Nueve Maestros|esp1|222|1330|260|.6
milislas|Costa de las Mil Islas|esp2|240|1370|255|0
valientes|Isla de las Valientes|esp3|214|1880|260|.5
tortuga|Archipiélago Tortuga|esp4|230|1890|250|0
dormido|El Dormido|esp5|246|1900|290|.2
horas|Las Cuatro Horas|esp6|222|2380|190|0
telas|Isla de las Telas|esp7|238|2370|190|.5
viejo|Barrio Viejo|sin|262|1300|255|.8
amurallada|Ciudad Amurallada|sin|281|1300|245|.8
canadas|Cañadas del Asesino|sin|262|1790|245|.8
plato|El Plató|sin|277|1770|230|.5
repetida|Isla Repetida|repe|264|2280|205|.2
cuarentena|Provincia en Cuarentena|cuar|280|2250|205|.3
corona|Corona de los Distintos|dis|322|1330|250|.9
vigias|Llanura de los Vigías|dis|303|1330|250|.2
nuevo|Barrio Nuevo|dis|295|1790|235|.2
academia|Valle de la Academia|dis|310|1800|240|.3
hueco|El Hueco|dis|325|1830|240|.9
hielo|Volcán de Hielo|dis|316|2250|230|.9
pretendientes|Los Tres Pretendientes|pret|298|2260|95|.8
abuelo|Colina del Abuelo|abue|333|2270|85|.1
colmillos|Valle de los Colmillos|sel|70|800|245|.6
gigantes|Jardín de Gigantes|sel|100|820|240|.2
osos|Bosque de los Osos|sel|128|890|245|.4
charca|Ciudad Charca|char|45|2913|205|0
archivo|Archivo de Piedra|arch|225|2913|215|.7
luna|La Luna Habitada|luna|135|2913|185|.3
partida|Tierra Partida|gue|285|830|290|.9
halcones|Campo de Halcones|gue|318|860|235|1
hierro|Estado de Hierro|gue|256|860|240|.8
fraguas|Las Fraguas|gue|231|880|235|.7""".split("\n")]
T=[t for t in T if float(t[5])>0]
FIJOS={"nucleo","llegada","charca","archivo","luna"}
PROPIAS={"charca","milislas","tortuga","dormido","horas","telas","repetida","revuelto","velada","pretendientes","abuelo","luna","archivo"}   # dibujan su propia costa
def acomoda(vueltas=1500):
    n=len(T); th=np.radians([float(t[3]) for t in T]); r=np.array([float(t[4]) for t in T]); P0=np.stack([r*np.sin(th),-r*np.cos(th)],1); P=P0.copy(); R=np.array([float(t[5]) for t in T]); C=np.array([t[2] for t in T]); fijo=np.array([t[0] in FIJOS for t in T])
    mismo=C[:,None]==C[None]; junta=R[:,None]+R[None]+np.where(mismo,-34,128)
    for v in range(vueltas):
        d=P[:,None]-P[None]; D=np.hypot(d[...,0],d[...,1])+np.eye(n)*1e9; f=np.clip(junta-D,0,None)*.25; F=(d/D[...,None]*f[...,None]).sum(1)
        tira=np.clip(D-junta,0,60)*mismo*(D<junta*1.22)*.012; F-=(d/D[...,None]*tira[...,None]).sum(1); F+=(P0-P)*.006
        P+=np.where(fijo[:,None],0,F); m=np.hypot(P[:,0],P[:,1]); tope=2385-R*.72; e=np.where(fijo,0,np.clip(m-tope,0,None)); P-=P/(m[:,None]+1e-9)*e[:,None]*.6
    return P,R,C
