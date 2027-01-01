"""Carga el terreno en el lugar abierto en Studio. Lo usa aplica.py."""
import sys; sys.path[:0]=["redondo","planeta"]
import suelo
def carga(g,lua,desde=0,hasta=None,limpia=True):
    import glob,time; t=time.time(); F=sorted(glob.glob("redondo/paq/*.txt")); M=open("redondo/lee.luau",encoding="utf-8").read()
    if not F: raise SystemExit("No hay terreno que subir en redondo/paq: primero, py -3.14 redondo/celdas.py. No se cambió nada.")
    if limpia: print(lua(g,"workspace.Terrain:Clear() "+suelo.codigo(),"Edit",60))
    for f in F[desde:hasta]: print(f[-6:-4],lua(g,M.replace("@@",open(f).read()),"Edit",110)[:140],"| %.0f s"%(time.time()-t),flush=True)
    print(lua(g,'return "celdas "..workspace.Terrain:CountCells()',"Edit",60))
