"""Arma las plantillas en ServerStorage.Modelos. Lo usa real.py; suelto, las arma en el archivo de ensayo."""
import sys; import tabla as t
Q={**{k:(v[0],v[2],v[3],v[4],[v[1]]) for k,v in t.M.items()},**{k:(v[0],"E",.4,0,list(v[1:])) for k,v in t.ED.items()}}
def corre(red,ident,claves=None):
    for paq in sorted({v[0] for v in Q.values()}):
        q="{"+",".join('["%s"]={"%s",%s,%s,{%s}%s}'%(k,v[1],v[2],v[3],",".join(f'"{n}"' for n in v[4]),",%s,%s"%t.EJE[k] if k in t.EJE else "") for k,v in Q.items() if v[0]==paq and (not claves or k in claves))+"}"
        if q=="{}": continue
        c=open("ensayo/arma.luau",encoding="utf-8").read().replace("@@",f'{t.PAQ[paq]},"{paq}",{q}').replace("@P","{"+",".join(k+"={"+",".join("{\"%s\",%s,%s,%s,%s,%s}"%d for d in v)+"}" for k,v in t.PARED.items())+"}").replace("@V","{"+",".join(k+"=true" for k in sorted(t.AL_REVES))+"}")
        x=red.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":"Edit","studio_id":ident}},80); print("==",paq,x["result"]["content"][0]["text"] if "result" in x else x,flush=True)
if __name__=="__main__":
    from e import *
    corre(r,i,set(sys.argv[1:])); r.cerrar()
