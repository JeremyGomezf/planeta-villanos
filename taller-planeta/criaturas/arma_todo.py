"""Vuelve a armar en ServerStorage.Criaturas los que ya tienen su malla en la cuenta. Uso: arma_todo.py [Nombre …]"""
import sys
import huesos
from uno import *
r, w = abrir(1); g = w["E"]; L = huesos.lista()
for n in sys.argv[1:] or L: d = L[n]; print(n, huesos.coloca(g, n, d["malla"], d["textura"], d["huesos"], d["medidas"]))
r.cerrar()
