"""Fotos de tierras por su clave: tierra.py clave[:ángulo[:altura[:lejos]]] ... (cámara a altura sobre el suelo mirando al centro)"""
from e import *; import numpy as np
g=V(r,i); d=np.load("planeta/celdas.npz"); H=d["H"]; Rj={l["clave"]:l for l in json.load(open("planeta/reparto.json"))["lugares"]}
def alt(x,z): a=int(round((z+2560)/4)); b=int(round((x+2560)/4)); return float(H[max(0,min(a,1280)),max(0,min(b,1280))])
for q in sys.argv[1:]:
    p=q.split(":"); l=Rj[p[0]]; an=np.radians(float(p[1]) if len(p)>1 and p[1] else 180.); al=float(p[2]) if len(p)>2 and p[2] else 60.; le=float(p[3]) if len(p)>3 and p[3] else 1.; x=l["x"]+np.sin(an)*l["r"]*le; z=l["z"]-np.cos(an)*l["r"]*le; y=max(alt(x,z),0)+al; cy=max(alt(l["x"],l["z"]),0)
    n="t_"+p[0]+(p[1] if len(p)>1 else ""); (g.call("screen_capture",capture_id=n+"x"+str(int(time.time()*10)),datamodel_type="Edit",camera_position=[x,y,z],look_at_position=[l["x"],cy+4,l["z"]]),time.sleep(1.0)); g.call("screen_capture",img="ensayo/"+n,capture_id=n+str(int(time.time()*10)),datamodel_type="Edit",camera_position=[x,y,z],look_at_position=[l["x"],cy+4,l["z"]]); print("ensayo/"+n+".jpg")
r.cerrar()
