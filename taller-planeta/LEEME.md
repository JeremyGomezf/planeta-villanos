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
$env:PYTHONPATH = "ensayo;planeta;."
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
py -3.14 guarda.py
```

Para volver a plantar una sola tierra, después de `modelos`: `real.py planta doble`. Las claves están en
`planeta/lugares.py`.

## Probar

Cada uno juega solo en Studio y dice qué encontró. Prueban el código que haya en Studio, no el de `src/`: si lo
cambiaron en la carpeta, súbanlo antes con `py -3.14 sube.py no` (el `no` es para que no arranque el juego).
Las fotos quedan en `redondo/fotos`.

| Programa | Qué comprueba |
| --- | --- |
| `redondo/vuelta.py 9` | Da la vuelta al planeta sin soltar la W. El número es el rumbo: 9 pasa junto a los dos polos |
| `redondo/puntos.py` | Que se quede de pie en los 116 puntos de aparición. Solo muestra los malos |
| `redondo/pelea.py "El Refugio"` | Combo, poderes, furia, esquives, guardia, fijar, muerte y vuelta |
| `redondo/teclado.py`, `celular.py`, `mando.py` | Caminar, cámara y botones con cada uno |
| `redondo/banda.py esquivas` | Que cada ataque de El Casero se pueda evitar. Sin nada más, dice qué otras pruebas de enemigos, jefe y sueros hay |
| `redondo/dos.py` | Dos jugadores en el norte y en el sur, y contra El Casero: que las dos pantallas muestren lo mismo. Usa mucha memoria |
| `redondo/rinde.py "Ciudad Doble"` | Cuadros por segundo |
| `final.py` | Que el código en disco y en Studio sea el mismo |

Las pruebas de cuando era plano están en `../respaldo/planeta-plano/pruebas`.

## Criaturas (a medias desde el 26 de diciembre de 2026)

En `criaturas/` se hacen los enemigos de las otras siete tierras. Todavía no hay ninguno dentro del juego, y `src/` no
se ha tocado. Los modelos salen del generador gratis de Studio y quedan en la cuenta Jeremy6789Go, porque el rol
Admins del grupo no deja subir. Van con `PYTHONPATH="ensayo;planeta;redondo;criaturas;."` y Studio abierto.

| Programa | Qué hace |
| --- | --- |
| `pide.py pedidos3.json 4` | Pide a Studio los modelos que falten, cuatro como mucho. Más de diez seguidos los rechaza |
| `recoge.py pedidos3.json 30` | Recoge los que ya salieron, baja su malla a `mallas/` y anota sus números en la lista |
| `galeria.py salida 6 0,35,90 Lobo` | Fotos de cada modelo |
| `revisa.py salida Lobo Thor` | Dibuja los huesos, el reposo y una zancada. No necesita Studio |
| `humano.py Lobo` | Le pone 15 huesos, lo sube y lo arma en `ServerStorage.Criaturas` |
| `mira.py salida Zombi 913376220@0.15` | Fotos con una animación de Roblox puesta |

Las marcas que se corrigen a mano están en `marcas.json`. Solo el Zombi tiene ya sus huesos subidos (malla
126970353536286) y corre con la animación normal de Roblox.

Tierras: zombis en la de los Que Vuelven, colosos y dinosaurios en la Arena de los Colosos, máquinas en El Orden,
nórdicos en las Cumbres del Trueno, simbiontes en la Provincia en Cuarentena, titanes en El Hueco, y Pie Grande y los
demás monstruos en el Bosque de los Osos.

Falta: los modelos sin `mesh` en `pedidos1.json` y `pedidos3.json`, a Thor quitarle la capa roja, los huesos de todos
menos el Zombi (alas de la Valquiria, cuatro patas y dinosaurios aparte), y el código: `Personajes`, `Poses`, la lista
de enemigos, los campamentos y los ataques nuevos.

## Qué falta

- Enemigos y jefes en los demás continentes. Solo Metrópolis Rota tiene; hay siete tierras a medias, ver «Criaturas».
- Misiones y botín. De momento solo hay tres sueros.
- Prueba con cuatro personas por internet, y en un celular y un mando reales.
- Repetir «Rehacerlo entero» con estos programas: se hizo una sola vez, el 24 de diciembre de 2026, y después se
  ordenaron en esta carpeta.
