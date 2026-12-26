"""Fotos en el ensayo con las luces del archivo Ambiente (o cambios sueltos). clima.py salida columnas clave:ángulo:altura:lejos:Luz[:campo=valor,…] …"""
import sys,json,re,base64,math; sys.path[:0]=[".","ensayo","planeta"]; from e import *
SRC=open("../src/Cliente/Ambiente.local.luau",encoding="utf-8").read()
TAB=SRC[SRC.index("local rgb"):SRC.index("local ENTRA")]; PON=SRC[SRC.index("local atmosfera"):SRC.index("local function mezclar")]+SRC[SRC.index("local function poner"):SRC.index("local function lugar")]
Lu={l["clave"]:l for l in json.load(open("planeta/reparto.json"))["lugares"]}
def pone(luz,cambios=""):
    c=" ".join(f"l.{k}={v}" for k,v in (q.split("=") for q in cambios.split(";") if q))
    return lua('local Lighting=game:GetService("Lighting") '+TAB+PON+f'local l=table.clone(LUCES["{luz}"]) {c} poner(l) return "{luz}"')
def foto(n,p,q,espera=1.0):
    for paso in range(2):
        x=r.rpc("tools/call",{"name":"screen_capture","arguments":{"capture_id":f"c{n}{int(time.time()*10)}","datamodel_type":"Edit","studio_id":i,"camera_position":p,"look_at_position":q}},40)
        if not paso: time.sleep(espera)
    for d in x["result"]["content"]:
        if d.get("type")=="image": open(f"ensayo/{n}.jpg","wb").write(base64.b64decode(d["data"]))
if __name__=="__main__":
    sal,col=sys.argv[1:3]; L=[]; import tierra_cam
    for k,a in enumerate(sys.argv[3:]):
        q=a.split(":"); p,m=tierra_cam.camara(lua,Lu[q[0]],float(q[1]),float(q[2]),float(q[3])); s=pone(q[4],q[5] if len(q)>5 else ""); foto(f"c_{sal}_{k}",p,m); L.append(f"ensayo/c_{sal}_{k}.jpg {q[0]}_{q[4]}_{(q[5] if len(q)>5 else '').replace(' ','')}")
        if s!=q[4]: print(s)
    open(f"ensayo/l_{sal}.txt","w").write("\n".join(L)); r.cerrar(); os.system(f"py -3.14 mosaico.py ensayo/{sal}.jpg {col} ensayo/l_{sal}.txt")
