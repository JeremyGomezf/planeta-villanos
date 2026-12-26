# Planeta de villanos (nombre provisional)

Juego de Roblox de Godia Studios. Todas las herramientas son gratuitas.

- Diseño: https://claude.ai/artifact/19WyXQLySoJnt5Hg99Fh8t (hay que tener acceso)
- Grupo: https://www.roblox.com/communities/4794509

## Qué vive en cada lugar

| Qué | Dónde |
| --- | --- |
| Mapa, modelos, interfaz | El juego en Roblox, editado con Team Create |
| Código | `src/`, sincronizado con Script Sync |
| Archivos de Blender | `arte/blender/` |

## Instalar

1. Roblox Studio, con la cuenta que está en el grupo.
2. Para programar: Git y VS Code. Al abrir esta carpeta, acepta las extensiones recomendadas.
3. Para modelar: Blender (`winget install --id BlenderFoundation.Blender -e`).

## Probar juntos

Cada uno en su computadora, con Roblox Studio actualizado:

1. En Studio, abran Experiencias > Experiencias de grupo > Godia Studios > Godia Prueba.
2. Uno abre el menú que está a la izquierda de Play, elige `Nueva prueba en equipo` y le da a Play.
3. Los demás buscan esa prueba en el mismo menú, en `Pruebas en equipo`, y le dan a Play.

La prueba corre lo que estaba guardado al empezar. Si cambian algo, ciérrenla y abran otra.

Roblox pide que todos tengan la edad verificada, empezando por el dueño del grupo, y edades
compatibles. Quienes no las tengan deben agregarse como amigos de confianza:
https://create.roblox.com/docs/en-us/projects/collaboration

Para probar con varios jugadores en una sola computadora, elijan `Servidor y clientes` en ese menú,
pongan cuántos y denle a Play.

Nada de esto necesita publicar. Guardar tampoco cambia lo que ve quien entra desde Roblox: eso solo pasa
con `Archivo > Publicar en Roblox`. El juego está en privado, y abrirlo al público es un paso aparte.

## Conectar el código

En Studio, clic derecho en cada carpeta > Script Sync > Sync with Directory:

| Carpeta en Studio | Carpeta en disco |
| --- | --- |
| `ServerScriptService/Servidor` | `src/Servidor` |
| `ReplicatedStorage/Compartido` | `src/Compartido` |
| `StarterPlayer/StarterPlayerScripts/Cliente` | `src/Cliente` |

`src/Personaje/Animate.local.luau` va suelto en `StarterPlayer/StarterCharacterScripts`: es el guion de
animaciones de Roblox con un cambio pequeño para que sirva en un planeta redondo.

Nombres de archivo:

- `Nombre.luau`: ModuleScript
- `Nombre.server.luau`: Script del servidor
- `Nombre.local.luau`: LocalScript del jugador. En `Cliente` usen este y no `.client.luau`,
  que dentro de StarterPlayerScripts se ejecuta dos veces.

## Cambiar el combate

- Daño, tiempos, esquives, saltos de pared y velocidad: `src/Compartido/Ajustes.luau`.
- Poderes: `src/Compartido/Poderes.luau`. Para crear uno, agreguen una entrada. La `Pieza` elige cómo
  funciona (`Rayo`, `Area`, `Impulso`, `Invocacion` o `Coraza`, en `src/Servidor/Piezas.luau`, o cualquiera de las
  que usan los enemigos) y el resto son sus números. Se llevan cuatro: `Orden` es su casilla, del 1 al 4. Con `De`,
  lo deja ese jefe.
- La furia va siempre en la casilla 5 y dice cuánto lleva.
- Teclas y botones del mando: al inicio de `src/Cliente/Combate.local.luau`.
- Botones de celular: `src/Cliente/Tactil.luau`. En pantallas táctiles la barra de Roblox solo enseña tres casillas,
  así que también son botones el cuarto poder, la furia y lo que se lleva: frascos, armas y piedras de poder
  (`src/Cliente/Cosas.luau`).
- Barra de poderes: `src/Servidor/Herramientas.luau`, y los segundos que faltan en
  `src/Cliente/Recargas.local.luau`.
- Fijar enemigo: `src/Cliente/Fijar.luau`, y el movimiento de la cámara en `src/Cliente/Camara.luau`.
- Qué se rompe del mapa con los golpes fuertes: `src/Servidor/Rompible.luau`.
- Animaciones: `src/Cliente/Poses.luau`. Efectos y sonidos: `src/Cliente/Efectos.luau`. Los pasos, saltos
  y chapuzones de los demás: `src/Cliente/Sonidos.local.luau`.
- Muñecos de práctica: `src/Servidor/Munecos.server.luau`.

## Enemigos y jefes

Hay 249 campamentos en 64 tierras y diez jefes. Cinco tierras quedan en paz: Colinas Tranquilas, El Refugio, la
Isla de Llegada, la Colina del Abuelo y Los Tres Pretendientes.

| Tierra | Jefe | Su gente, en `src/Servidor/` |
| --- | --- | --- |
| Ciudad Doble | El Casero | `Banda.luau` |
| Tierra de los Que Vuelven | El Primero | `Muertos.luau` |
| Arena de los Colosos | El Domador, sobre el Rey Tirano | `Colosos.luau` |
| El Orden | El Corrector | `Maquinas.luau` |
| Cumbres del Trueno | Thor | `Nordicos.luau` |
| Provincia en Cuarentena | El Huésped | `Brea.luau` |
| El Hueco | Lomo de Musgo y Cuarzo | `Titanes.luau` |
| Bosque de los Osos | Pie Grande | `Monstruos.luau` |
| El Núcleo | El Remendón, el último | `Nucleo.luau` |

- Para crear un enemigo, copien una entrada de su archivo y cambien sus números: vida, velocidad, ataques. Los de la
  banda llevan caras y ropa del catálogo hechas por Roblox; los demás son mallas con huesos que están en
  `ServerStorage.Criaturas`.
- Dónde está cada campamento, quiénes lo forman y dónde vive cada jefe: `src/Servidor/Territorios.luau`, en studs al
  este y al norte del centro de su tierra. Cada enemigo vuelve 45 segundos después de caer.
- Cómo pelea un jefe: `src/Servidor/Regente.luau`. Pide ayuda, se enfurece y gana vida por cada jugador que lo
  enfrenta. Vuelve a los tres o cuatro minutos.
- Ataques: la `Pieza` elige cómo funciona (`Barrido`, `Onda`, `Embestida`, `Lanzamiento`, `Salto`, `Brotes` o `Haz`,
  en `src/Servidor/Formas.luau`) y su `Pose` está en `src/Cliente/PosesDeEnemigos.luau`. Todos se pueden evitar. Con
  menos `Aviso`, cuesta más.
- El Remendón no sale solo: hay que arrancar la aguja clavada en la cima de El Núcleo, y solo cede para quien ya
  venció a los otros nueve. Los demás pueden acompañarlo. Está en `src/Servidor/Aguja.luau`.

Quién recibe un golpe lo dice la pantalla de cada jugador, porque el servidor lo ve moverse con 0.3 segundos de
retraso. El servidor lo comprueba en `src/Servidor/Ataque.luau`.

## Lo que se gana

- **Poderes.** Cada jefe deja el suyo a quien lo venció. Llega como una piedra al final de la barra; usarla cambia el
  poder de esa casilla.
- **Armas** (`src/Compartido/Armas.luau`): hacha, lanza, escudo, martillo y aguja. Cambian los golpes mientras están
  en la mano. Las sueltan a veces los enemigos y los jefes, o las dan las misiones; la aguja, solo El Remendón.
- **Sueros** (`src/Compartido/Sueros.luau`): fuerza, velocidad y regeneración, cada uno con algo a favor y algo en
  contra. Se llevan en frascos y se bebe uno a la vez. El jefe deja uno por persona.
- **Misiones** (`src/Servidor/Misiones.luau`): las dan cinco personas junto a la fogata de la Isla de Llegada. La
  Doctora y el Cazarrecompensas quieren lo contrario: ayudar a uno cierra al otro.

Todo eso se guarda de una visita a otra en `src/Servidor/Perfiles.luau`. En Studio no se guarda nada, porque el lugar
no tiene activado el acceso de Studio a los almacenes: el aviso `StudioAccessToApisNotAllowed` es normal.

## Bandos y conquista

- En la Isla de Llegada hay dos banderas: Conquistadores (pegan un 5 % más) y Renegados (corren un 5 % más). Los del
  mismo bando no se hacen daño.
- Escribiendo `/escuadron` y un nombre en el chat se juntan hasta cuatro. Sin nombre, uno se sale.
- Quien va por su cuenta encuentra más cosas.
- El bando que vence a un jefe planta su bandera y tiene que defenderla dos minutos. Si sube entera, la tierra es
  suya: sus campamentos pelean para él y cada tres minutos deja un frasco. Vale dentro de cada servidor y está en
  `src/Servidor/Conquista.luau`.
- En Colinas Tranquilas los jugadores no se hacen daño.

## El planeta es una esfera

Su centro está en el punto 0, 0, 0 y el mar queda a 1561 studs de ahí. El Núcleo es el polo norte. Si
avanzas siempre derecho, le das la vuelta entera y llegas a donde empezaste, en unos 7 minutos entre correr
y nadar.

Roblox solo sabe tirar las cosas hacia abajo, así que la gravedad del lugar está apagada
(`Workspace.Gravity` en 0) y la pone el código. Al programar o construir, tengan en cuenta:

- **«Arriba» cambia según el lugar.** No usen el eje Y, ni la altura `Position.Y`. `src/Compartido/Esfera.luau`
  dice hacia dónde es arriba (`Esfera.Arriba`), a qué altura está algo (`Esfera.Altura`) y cómo pararlo
  derecho (`Esfera.Marco`).
- **Lo que no esté anclado se queda flotando.** Anclen todo lo que pongan en el mapa.
- **Los personajes se mueven con `src/Compartido/Cuerpo.luau`**: caminar, saltar, caer, nadar y levantarse. Lo que
  pase de la cadera no se sube caminando: hay que saltar.
  `Humanoid:MoveTo`, `PathfindingService` y los asientos de Roblox no sirven aquí.
- La cámara y los controles son los de Roblox: `src/Cliente/CamaraEsfera.luau` inclina la cámara y
  `src/Cliente/Controles.luau` lee el teclado, el mando o el dedo. Si una actualización de Roblox rompe
  alguno, se arregla ahí.

## Cambiar el planeta

El suelo, el mar y las cuevas son terreno de Roblox: se cambian en Studio con el Editor de terreno. Lo
demás son modelos normales, que se mueven, copian o borran como cualquier otro. Al arrastrarlos, Studio los
inclina solo según el suelo que tocan:

| Carpeta en Studio | Qué tiene |
| --- | --- |
| `Workspace/Planeta` | Una carpeta por tierra con sus árboles, rocas y objetos. Las ciudades llevan dentro `Edificios` |
| `Workspace/Planeta/Apariciones` | Los 110 puntos donde se reaparece. Cada uno vale para la tierra en la que está |
| `Workspace/Mapa` | La Isla de Llegada, donde se entra al juego |

La cima de El Núcleo, con sus retazos y sus puntadas, la hace `taller-planeta/redondo/cumbre.py`.

Dentro de `Workspace/Mapa`:

- `Apariciones`: un `SpawnLocation` invisible en cada lugar, separados al menos 45 studs.
- `PuntosMuneco`: una parte invisible por muñeco. Su atributo `Tipo` elige qué hace: `Quieto`,
  `Bloquea`, `Camina` o `Pelea`.

En código:

- Nombre, latitud, longitud, tamaño y luz de cada tierra: `src/Compartido/Planeta.luau`.
- Hora, clima y niebla de cada luz: `src/Cliente/Ambiente.local.luau`. Para darle otra a una tierra,
  cambien su `Luz` en `Planeta.luau`. El sol, la bruma y las nubes que siguen la curva del planeta están en
  `src/Cliente/Cielo.luau`.
- Quien se cuele por debajo del suelo vuelve a aparecer: `src/Servidor/Fondo.server.luau`.

Árboles, rocas y edificios salen de paquetes gratis de Roblox; `taller-planeta/ensayo/tabla.py` dice cuáles.
Las hojas y las plantas no chocan. Cada tronco choca con su parte invisible `Choque`: si mueven un árbol,
muevan el modelo completo. Para que no pese en celulares, repitan los mismos modelos en vez de traer
muchos distintos.

Los programas que crearon el planeta están en `taller-planeta/`. No hacen falta para editarlo en Studio, y
subirlo de nuevo borra lo que hayan cambiado a mano: lean antes `taller-planeta/LEEME.md`. La versión plana
anterior está guardada en `respaldo/planeta-plano/`.

## Reglas

- La pantalla usa lo que trae Roblox: vida, nombres, barra de herramientas y lista de jugadores. Sin
  ayudas, iconos, colores ni cuadros propios.
- No editen dos personas el mismo script a la vez: Script Sync puede pisar cambios.
- Revisar los scripts de cualquier modelo gratis antes de usarlo.
- Personajes, trajes, nombres, música y ataques propios.
