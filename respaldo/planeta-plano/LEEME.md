# El planeta plano, por si hay que volver

Copia del 23 de diciembre de 2026, justo antes de hacer el planeta redondo.

## Lo más fácil

Roblox guarda todas las versiones. En https://create.roblox.com, abran Godia Prueba > Historial de
versiones y restauren la 36, que es la última plana. No hace falta nada de esta carpeta.

## Si esa versión no está

| Carpeta | Qué tiene | Cómo se pone |
| --- | --- | --- |
| `modelos/` | Los árboles, rocas y edificios. Un archivo por tierra, en el orden de `tierras.json` | En Studio, clic derecho en `Workspace/Planeta` > Insertar desde archivo. `mapa.rbxm` va en `Workspace` y `luces.rbxm` en `Lighting` |
| `src/` | El código | Se copia encima de `src/` del proyecto y Script Sync lo sube |
| `pruebas/` | Los programas que probaban el mapa plano y el que escribía su `Planeta.luau`. Se ejecutaban desde `taller-planeta/ensayo` | No hacen falta para volver |
| `terreno/` | El suelo y el mar, en 15 paquetes | `lee.luau` lee uno: se pega el paquete donde dice `@@` y se ejecuta en la barra de comandos |

El planeta plano usa la gravedad normal de Roblox. El redondo la apaga, así que además hay que poner
en `Workspace`: `Gravity` 196.2 y `FallenPartsDestroyHeight` -500.
