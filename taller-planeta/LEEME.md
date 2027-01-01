# Taller del planeta

Programas que crearon el relieve, los modelos y la luz de las 69 tierras. Para cambiar cosas sueltas no
hacen falta: eso se edita directo en Studio. Sirven para rehacer el planeta o cambiarlo en grande.

El planeta se arma en dos tiempos: primero plano, como un mapa, y luego se pega a la esfera. El Núcleo va al
polo norte y cada continente se pega entero, sin estirarse.

**Cuidado:** subirlo de nuevo reemplaza el terreno y lo que hay en `Workspace/Planeta`, también lo que
hayan cambiado a mano. Antes, guarden una copia del lugar en un archivo.

## Qué hace falta

- Python 3.14 con `numpy`, `scipy` y `Pillow`.
- Para subir y probar: Roblox Studio abierto en Godia Prueba, en modo de edición y con su servidor MCP
  activado. Solo un programa a la vez puede usar esa conexión.

Todo se ejecuta en PowerShell desde esta carpeta, después de esto:

```powershell
$env:PYTHONUTF8 = "1"
$env:PYTHONPATH = "ensayo;planeta;redondo;criaturas;."
```

## Dónde se cambia cada cosa

| Qué | Archivo |
| --- | --- |
| Qué tierras hay, sus vecinas y su tamaño | `planeta/lugares.py` |
| La forma de cada tierra | `planeta/rc1.py` a `rc5.py`, una función por tierra |
| El Muro, el Reino de Abajo y los peñascos de la costa | `planeta/muro.py` |
| Colores y materiales del suelo, ranuras 23 a 54 | `planeta/materiales.py` |
| Qué modelo gratis usa cada árbol, roca o edificio | `ensayo/tabla.py` |
| La luz de cada tierra | `ensayo/luces.py`, y después `py -3.14 redondo/modulo.py` |
| Dónde va cada continente en la esfera | `redondo/acomodo.py` |

`planeta/mapa_rotulado.jpg` es el mapa plano con todos los nombres y `redondo/globo.jpg`, la esfera por sus
seis lados.

## Cambiar solo el suelo

Si cambia la forma o el color de una tierra, pero no dónde está cada una ni sus modelos:

```powershell
py -3.14 planeta/compone.py todo      # relieve y reparto de modelos
py -3.14 planeta/voxel.py             # terreno plano
py -3.14 redondo/celdas.py            # lo pasa a la esfera, en 16 paquetes, en redondo/paq
py -3.14 redondo/aplica.py todo       # lo sube, asienta los modelos y pone el código
py -3.14 redondo/cumbre.py            # la cima de El Núcleo, que se rehace cada vez que se sube el suelo
py -3.14 guarda.py                    # guarda, sin publicar
```

`aplica.py` sin nada más solo mira: quién está editando y si el código de Studio es distinto al de `src/`.
Con `todo`, al final dice qué modelos conviene mirar a mano y mueve los puntos de aparición que hayan
quedado en un mal sitio.

## Rehacerlo entero

Los modelos se plantan en plano, así que hay que volver un momento al mapa plano.

1. Restauren la versión 36 de Godia Prueba, la última plana, en su historial de versiones.
2. Calculen:

```powershell
py -3.14 planeta/compone.py todo
py -3.14 planeta/voxel.py
py -3.14 ensayo/prepara.py                              # lista de lo que se planta
py -3.14 ensayo/arenas.py                               # claros donde se puede aparecer
py -3.14 redondo/acomodo.py                             # reparte los continentes en la esfera
py -3.14 redondo/pinta.py                               # dibuja redondo/globo.jpg, para revisarla
py -3.14 redondo/celdas.py
py -3.14 redondo/mueve.py                               # cómo gira cada modelo
py -3.14 redondo/modulo.py                              # nombre, lugar y luz de cada tierra, en src/
```

3. Súbanlo en plano, de a uno y en este orden:

```powershell
py -3.14 ensayo/real.py colores 31 32   # solo si cambió el color de una ranura: su número
py -3.14 ensayo/real.py limpia          # borra el terreno
py -3.14 ensayo/real.py paquetes 0 14   # terreno nuevo
py -3.14 ensayo/real.py modelos         # trae los modelos gratis
py -3.14 ensayo/real.py planta          # los coloca
py -3.14 ensayo/real.py fin             # quita las plantillas
py -3.14 ensayo/puntos.py               # apariciones
py -3.14 ensayo/baja.py                 # baja lo que quedó flotando
py -3.14 ensayo/pendiente.py quita      # quita lo que quedó pegado a paredes
```

4. Pásenlo a la esfera:

```powershell
py -3.14 redondo/aplica.py todo         # ve que está plano, gira los modelos con su continente y los asienta
py -3.14 redondo/cumbre.py              # la cima de El Núcleo: la explanada de retazos y sus dos apariciones
py -3.14 guarda.py
```

Después de cambiar el suelo o las apariciones, `redondo/sitios.py solo=1` y `redondo/puestos.py` dicen qué campamentos
quedaron en un mal sitio. Los de `src/Servidor/Territorios.luau` se eligieron con `redondo/puebla.py`.

Para volver a plantar una sola tierra, después de `modelos`: `real.py planta doble`. Las claves están en
`planeta/lugares.py`.

## Probar

Cada uno juega solo en Studio y dice qué encontró. Prueban el código que haya en Studio, no el de `src/`: si lo
cambiaron en la carpeta, súbanlo antes con `py -3.14 sube.py no` (el `no` es para que no arranque el juego).
Las fotos quedan en `redondo/fotos`.

| Programa | Qué comprueba |
| --- | --- |
| `redondo/vuelta.py 9` | Da la vuelta al planeta sin soltar la W. El número es el rumbo: 9 pasa junto a los dos polos |
| `redondo/puntos.py` | Que se quede de pie en cada punto de aparición. Solo muestra los malos |
| `redondo/pelea.py "El Refugio"` | Combo, poderes, furia, esquives, guardia, fijar, muerte y vuelta |
| `redondo/agilidad.py` | Esquives que rodean, saltos de pared y trepar |
| `redondo/teclado.py`, `mando.py` | Caminar, cámara y botones con cada uno |
| `redondo/celular.py iphone_16` | Lo mismo en un aparato táctil simulado; sin nada más, un celular Samsung |
| `redondo/sube_cima.py` | Subir a pie a la cima de El Núcleo |
| `redondo/sin_suelo.py` | Que nadie atraviese el planeta si el suelo tarda en cargar |
| `redondo/aguante.py minutos=9` | Una partida larga: que la memoria, las piezas del mundo y los cuadros por segundo no se vayan |
| `redondo/rinde.py "Ciudad Doble"` | Cuadros por segundo |
| `redondo/quiebra.py`, `redondo/rompe.py Pino1` | Lo que se rompe del mapa, a golpes de verdad, y cómo se ve y vuelve |
| `redondo/dos.py golpes jefe` | Dos jugadores: que las dos pantallas muestren lo mismo. Usa mucha memoria. Sus partes están al inicio del archivo; con más de cinco a la vez tarda varios minutos |
| `redondo/dos.py paz` | Que ningún poder hiera a otro jugador en la ciudad segura, y fuera sí. Tarda unos minutos |
| `redondo/cierra.py` | Cierra las tres ventanas de `dos.py` si se quedaron abiertas |
| `final.py` | Que el código en disco y en Studio sea el mismo |

De los enemigos y los jefes:

| Programa | Qué comprueba |
| --- | --- |
| `redondo/tropa.py` | Cada uno contra un muñeco en su tierra: si pisa bien, si usa todos sus ataques y cuánto pega |
| `redondo/sitios.py`, `redondo/puestos.py` | El suelo de cada campamento, y que nadie se caiga ni se hunda al ponerlos a todos |
| `redondo/fases.py` | Que cada jefe pida ayuda, se enfurezca, caiga, deje lo suyo y vuelva |
| `redondo/final_jefe.py` | La pelea con El Remendón, desde arrancar la aguja |
| `redondo/defensa.py Thor:2` | Que un ataque se pueda esquivar, contra el jugador de verdad |
| `redondo/robot.py "El Orden:112,112"` | Un robot que pelea con teclado y ratón, para medir la dificultad |
| `redondo/accion.py salida Thor:2`, `redondo/retrato.py salida Thor` | Fotos de un ataque y de cada uno en su tierra |
| `redondo/jefes.py` | Una foto de cada jefe donde espera a la gente |
| `redondo/caida.py Raptor` | Cómo cae el cuerpo |
| `redondo/banda.py esquivas` | Lo mismo para la banda de El Casero. Sin nada más, dice qué otras pruebas hay |

De lo que se gana:

| Programa | Qué comprueba |
| --- | --- |
| `redondo/poderes.py salida Derrumbe` | Un poder contra el muñeco: fotos, daño y si lo tumba |
| `redondo/premios.py`, `redondo/botin.py` | Aprender un poder, cambiarlo en la barra y qué deja cada jefe |
| `redondo/armas.py Hacha` | Recoger un arma, cómo queda en la mano y sus golpes |
| `redondo/bandos.py` | Las banderas, el escuadrón y la conquista de una tierra |
| `redondo/tributo.py` | El frasco que deja una tierra conquistada, y perderla |
| `redondo/misiones.py` | Hablar con cada persona de la fogata y cumplir lo que pide. Con `contrarias`, aceptar las dos que se pelean |
| `redondo/guardado.py` | El guardado, con un almacén de mentira |

Las pruebas de cuando era plano están en `../respaldo/planeta-plano/pruebas`.

## Criaturas

Los enemigos que no son de la banda, la gente de la fogata, las armas y lo que se arranca o se lanza salieron del
generador gratis de Studio. Los modelos están en la cuenta Jeremy6789Go, porque el rol Admins del grupo no deja subir.
Studio tiene que estar abierto.

| Programa | Qué hace |
| --- | --- |
| `pide.py pedidos7.json 4` | Pide a Studio los modelos que falten, cuatro como mucho. Más de diez seguidos los rechaza |
| `recoge.py pedidos7.json 30` | Recoge los que ya salieron, baja su malla a `mallas/` y anota sus números en la lista |
| `galeria.py salida 6 0,35,90 Lobo` | Fotos de cada modelo |
| `revisa.py salida Lobo Thor` | Dibuja los huesos, el reposo y una zancada. No necesita Studio |
| `humano.py Lobo` | Le pone 15 huesos, lo sube y lo arma en `ServerStorage.Criaturas` |
| `animal.py sube Raptor` | Lo mismo para los que no caminan como una persona |
| `mira.py salida Lobo 913376220@0.15` | Fotos con una animación de Roblox puesta |
| `arma_todo.py`, `arma_objetos.py` | Vuelven a armar en Studio lo que ya está subido, sin subirlo otra vez |

Las marcas que se corrigen a mano están en `marcas.json`, y lo ya subido, en `armados.json`. Para borrar un modelo del
juego basta con quitarlo de `ServerStorage.Criaturas`; de la cuenta no se borra solo.

## Qué falta

- Probar el guardado con los servidores de Roblox. Con `guardado.py` funciona, pero contra un almacén de mentira.
- Prueba con cuatro personas por internet, y en un celular y un mando reales.
- Repetir «Rehacerlo entero» con estos programas: se hizo una sola vez, el 24 de diciembre de 2026, y después se
  ordenaron en esta carpeta.
