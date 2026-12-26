"""Planta el planeta tierra por tierra. planta.py [clave…]  (sin claves: todas)"""
import json,re; import tabla as t
def tierras(): return json.load(open("planeta/plantar.json"))
def trozos(D,k,paso=260):
    v=D["tierras"][k]; todo=v["casas"]+v["cosas"]; pal="{"+",".join('[%s]={"%s",%d,%d,%d}'%(c,*q) for c,q in D["pal"].items())+"}"
    ti="{"+",".join("%s={%s,%s,%s}"%(a,*b) for a,b in t.TINTE.items())+"}"; pi="{"+",".join('%s={"%s",%d,%d,%d}'%(a,b[0],*b[1]) for a,b in t.PIEL.items())+"}"; lu=open("ensayo/planta.luau",encoding="utf-8").read()
    f=lambda a:"{"+",".join('"%s"'%q if isinstance(q,str) else ("%g"%q) for q in a)+"}"
    nombre=next(a["nombre"] for a in json.load(open("planeta/reparto.json"))["lugares"] if a["clave"]==k)
    for a in range(0,len(todo),paso): yield lu.replace("@@",f'"{nombre}",{{{",".join(f(q) for q in todo[a:a+paso])}}},{pal},{ti},{pi},{"true" if a==0 else "false"}')
def corre(manda,claves=None,dice=print):
    D=tierras(); tot=[0,0,0]; import time
    for k in D["tierras"]:
        if claves and k not in claves: continue
        a=time.time(); s=[]
        for c in trozos(D,k): s.append(manda(c))
        q=[re.match(r"(\d+) cosas (\d+) partes (\d+) sin",x) for x in s]
        if not all(q): dice(k,"FALLO",[x for x,b in zip(s,q) if not b][0][:400]); return False
        for b in q:
            for n in range(3): tot[n]+=int(b[n+1])
        dice(k,sum(int(b[1]) for b in q),"cosas",sum(int(b[2]) for b in q),"partes",sum(int(b[3]) for b in q),"sin suelo",round(time.time()-a,1),"s",flush=True)
    dice("total",tot); return True
if __name__=="__main__":
    from e import *
    corre(lambda c:lua(c,60),set(sys.argv[1:])); r.cerrar()
