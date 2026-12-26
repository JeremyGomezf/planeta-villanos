"""Arenas de cada tierra con su altura de suelo -> planeta/arenas.json (py -3.14)"""
import json,numpy as np
R=json.load(open("planeta/reparto.json")); H=np.load("planeta/celdas.npz")["H"]; print(H.shape,H.min(),H.max())
def y(x,z): n=H.shape[0]; p=5120/(n-1) if n%2 else 5120/n; return float(H[int(np.clip((z+2560)/p,0,n-1)),int(np.clip((x+2560)/p,0,n-1))])
o=[[c,round(x,1),round(z,1),round(y(x,z),1),r] for c,x,z,r in R["arenas"]]; K={l["clave"]:l for l in R["lugares"]}
o2=[]
for c,x,z,h,r in o:
    l=K[c]; lejos=np.hypot(x-l["x"],z-l["z"]); 
    if lejos>l["r"]*1.3: x,z=x+l["x"],z+l["z"]; h=round(y(x,z),1)
    o2.append([c,round(x,1),round(z,1),h,r])
print("sin arena",set(K)-{a[0] for a in o2}); print(o2[:4],[a for a in o2 if a[3]<2]); json.dump(o2,open("planeta/arenas.json","w"))
