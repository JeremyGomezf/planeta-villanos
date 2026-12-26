"""Corre en el editor el Luau que llega por la entrada y muestra lo que devuelve. Uso: py ed2.py [segundos] <<'EOF' … EOF"""
import sys
codigo = sys.stdin.read()
from uno import *
from huesos import _lua
r, w = abrir(1); g = w["E"]
try: print(_lua(g, codigo, float(sys.argv[1]) if len(sys.argv) > 1 else 30))
finally: r.cerrar()
