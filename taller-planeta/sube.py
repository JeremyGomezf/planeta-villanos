"""Detiene la partida, sube el código y vuelve a jugar. Uso: sube.py [no] para no jugar."""
from uno import *
import subir
r,w=abrir(1); g=w["E"]; g.parar()
for _ in range(20):
    if "Mode: Edit" in g.call("get_studio_state"): break
    time.sleep(.4)
import io,contextlib
b=io.StringIO()
with contextlib.redirect_stdout(b): subir.subir(g)
print("\n".join(l for l in b.getvalue().splitlines() if not l.startswith("ok")))
if "no" not in sys.argv: g.iniciar()
r.cerrar()
