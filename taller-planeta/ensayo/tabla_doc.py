"""Tabla de las 69 tierras para el documento (py -3.14): continente, tierra, qué hay y de qué dominio viene."""
import json,sys; sys.path.insert(0,"planeta"); import lugares
D='''nucleo|Anillo de paredes rotas, un foso y una montaña negra con camino en espiral. Debajo está El Corazón Hueco|Doomstadt; El Corazón Hueco, de Negative Zone
trueno|Fiordos, cumbres nevadas y un yunque de roca. Las Raíces son sus cuevas|Doomgard; Las Raíces, de Norseheim
doble|Dos ciudades que chocaron, con un canal en medio. Encima cuelga la Ciudad Suspendida y debajo está la Ciudad de Abajo|Kingdom of Manhattan; New Attilan; Monster Metropolis
vigilada|Calles en anillos que miran hacia la torre de la loma|Regency
cuspide|Una mesa blanca de tres gradas, con plazas y jardines|Utopolis
piedra|Torres de caliza juntas como un centro de ciudad, con puentes de roca|Arachnia
telones|Lomas doradas alrededor de un pueblo de utilería|Holy Wood
tranquilas|Un barrio de jardines y arces con una calle curva|Forest Hills
jardin|Terrazas con agua, sauces y edificios bajos|Yinsen City
muralla|Edificios colosales: sus calles parecen el fondo de un cañón|Mondo City
miniatura|Un pueblo entero a la altura de la rodilla|Marville
demolicion|Una cantera de escombros con edificios a medio caer|Demolition House
coraza|Placas industriales a distintas alturas, estanques turbios y torres|Technopolis
pisos|Una ciudad sobre una repisa colosal y otra debajo, en la sombra|2099
roja|Polvo rojo con cráteres, un volcán ancho y una grieta|New Mars
lunas|Lunas caídas y medio enterradas; una se abrió y es hueca|*
mordida|Una costa a la que algo le arrancó pedazos|Hell's Kitchen's Kitchen
sinterminar|Una tierra en blanco, cortada como papel roto|Dominio 45, sin nombre
plomo|Cerros rojos de cima plana, un cañón con río y un fuerte de madera|Valley of Doom
colosos|Cráteres que sirven de arena y el esqueleto de un coloso|Greenland
dunas|Dunas altas, un oasis y un templo tragado por la arena|Egyptia
tirano|Barro partido y una mesa-fortaleza con una sola subida|Dystopia
baldias|Cárcavas de colores, un salar y una carretera rota|Wastelands
marseco|El fondo de un mar sin agua, más bajo que el mar de afuera|*
ecos|Murallas de roca en ondas, como un golpe que quedó congelado|*
hoguera|Páramos de brezo sobre acantilados blancos y un círculo de piedras|King James' England
espada|Un lago redondo, un castillo en ruinas y una espada de piedra clavada en el agua|Higher Avalon
fin|Cuatro reinos alrededor de un mismo trono: hambre, guerra, peste y muerte|Domain of Apocalypse
brasa|Basalto y ríos de lava que bajan de un volcán al mar|Limbo
reves|Montañas que cuelgan de punta y árboles que crecen hacia abajo|Rule 63
rota|Placas sueltas sobre un suelo que todavía arde|Breakland
vuelven|Un cementerio sin fin entre charcas y niebla|Deadlands
refugio|Un valle verde detrás de paredes altas, con una sola grieta para entrar|Salvation
orden|Columnas de basalto que suben como los tubos de un órgano|Perfection
enjambre|Torres de barro levantadas por algo que cava|New Xandar
maestros|Nueve cumbres con terrazas, cada una con una explanada distinta|K'un-L'un
milislas|Peñones verdes sobre agua baja, unidos por bancos de arena|Far East
valientes|Acantilados, olivares en terrazas y una explanada de columnas|Arcadia
tortuga|Islas que son caparazones y nadan todas hacia el mismo lado|*
dormido|Un gigante acostado, tan antiguo que ya es una isla|*
horas|Cuatro islotes; en cada uno el reloj quedó detenido a otra hora|*
telas|Una montaña con ocho crestas que entran al mar como patas|Spider-Island
viejo|Calles torcidas de ladrillo que nunca vieron el sol|Old Town
amurallada|Afuera el campo ya no es de nadie; adentro sigue la ciudad|Walled City of New York
canadas|Un laberinto de grietas donde siempre hay alguien esperando|Killville
plato|Un estadio hundido, con pantallas y focos alrededor del escenario|Mojo dot Mojo
corona|Un anillo de puntas de piedra alrededor de un jardín real|Monarchy of M
vigias|Una estepa con gigantes de piedra y huellas enormes|Sentinel Territories
nuevo|Un barrio en laderas que bajan a una bahía|Mutopia
academia|Bosque de otoño, un lago quieto y una casona|Westchester
hueco|Un pozo tan ancho que tiene su propia selva en el fondo|Dominio 49, sin nombre
hielo|Un volcán que echa hielo, con coladas congeladas|*
colmillos|Selva cercada por colmillos de roca, con brea, río y un volcán chico|Valley of Flame
gigantes|Un jardín visto desde el tamaño de un insecto|Bug World
osos|Bosque frío de coníferas con arroyo, claros y madrigueras|All-Bear
partida|Dos bandos partidos por una grieta con mar, y un puente natural|Warzone
halcones|Una meseta de viento con una pista vieja y torres de roca|Hala Field
hierro|Lomas con trincheras, búnkeres y una fortaleza escalonada|Hydra Empire
fraguas|Conos de escoria, hornos y un río de lava|Metropolitia
llegada|La isla donde se aparece al entrar, con los muñecos de práctica|*
revuelto|Retazos de otros mundos cosidos en una isla|Weirdworld
velada|Un atolón con laguna, neblina y un círculo de arcos|Isle of Agamotto
repetida|La misma colina, el mismo árbol y la misma piedra, una y otra vez|Bar Sinister
cuarentena|Campos abandonados dentro de una zanja que nadie cruza|X-Topia
pretendientes|Tres peñascos inclinados sobre un islote mínimo|XXX
abuelo|Una sola colina, un solo árbol y una banca|Uncle Ben-a-verse
charca|Un humedal con islotes, tablones y una aldea|New Quack City
archivo|Estantes de roca con pasillos entre ellos, como una biblioteca|*
luna|Una luna partida flota sobre un islote; se sube por piedras sueltas|Knowhere'''
G={"nuc2":"nuc",**{f"esp{k}":"esp" for k in range(1,8)}}; N={**lugares.CONT,"isla":"Islas sueltas"}
L={l["clave"]:l for l in json.load(open("planeta/reparto.json"))["lugares"]}; F=[q.split("|") for q in D.split("\n")]
assert {f[0] for f in F}==set(L) and len(F)==69,(set(L)-{f[0] for f in F})
dom=sum(len(f[2].split("; ")) for f in F if f[2]!="*"); mias=sum(f[2]=="*" for f in F)
o=[]; cuenta={}
for c in ["nuc","met","est","are","mal","sur","esp","sin","dis","sel","gue","isla"]:
    for f in F:
        g=G.get(L[f[0]]["cont"],L[f[0]]["cont"]); g=g if g in N else "isla"
        if g==c: cuenta[N[c]]=cuenta.get(N[c],0)+1; o.append(f'| {L[f[0]]["nombre"]} | {N[c]} | {f[1]} | {"Inventada" if f[2]=="*" else f[2]} |')
print("dominios en la tabla",dom,"+ El Muro y Reino de Abajo =",dom+2,"| inventadas",mias,"|",cuenta)
open("planeta/tabla_doc.md","w",encoding="utf-8").write("| Tierra | Continente | Qué hay | De dónde sale |\n| --- | --- | --- | --- |\n"+"\n".join(o)+"\n")
