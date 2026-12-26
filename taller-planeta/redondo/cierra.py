"""Termina la prueba de dos.py desde su servidor, y así se cierran las tres ventanas que abrió.
Suelta, sirve por si dos.py se cortó a medias y las dejó abiertas."""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
def cierra():
    r=Red(); d=json.load(open("redondo/duo.json")); vistas=set(); t=time.time()
    while time.time()-t<30:
        time.sleep(1)
        for i in [x["id"] for x in r.lista() if x["id"] not in d["antes"] and x["id"] not in vistas]:
            vistas.add(i)
            if lua(V(r,i),'return "servidor"',"Server",15)=="servidor":
                print(str(lua(V(r,i),'game:GetService("StudioTestService"):EndTest("listo") return "fin"',"Server",15))[:200]); time.sleep(6)
                print("quedan",len([x for x in r.lista() if x["id"] not in d["antes"]])); r.cerrar(); return
    print("no encuentro el servidor de la prueba entre",len(vistas),"ventanas"); r.cerrar()
if __name__=="__main__": cierra()
