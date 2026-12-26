"""Mapa visto desde arriba con el nombre de cada tierra, para enseñarlo."""
import json,numpy as np; from PIL import Image,ImageDraw,ImageFont; import lugares
R=json.load(open("reparto.json")); I=Image.open("planeta.png").convert("RGB"); E=2; I=I.resize((I.width*E,I.height*E),Image.LANCZOS); d=ImageDraw.Draw(I); L=2560
f=ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf",25); g=ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf",40)
def pone(x,z,t,fu):
    X,Y=(x+L)/4*E,(z+L)/4*E; l=t.split("\n"); h=fu.size*1.08; Y-=h*len(l)/2
    for q in l: w=d.textlength(q,font=fu); d.text((X-w/2,Y),q,font=fu,fill=(255,255,255),stroke_width=4,stroke_fill=(16,22,26)); Y+=h
def parte(t):
    p=t.split(" "); 
    if len(t)<=13 or len(p)==1: return t
    m=min(range(1,len(p)),key=lambda k:max(len(" ".join(p[:k])),len(" ".join(p[k:])))); a=[" ".join(p[:m])," ".join(p[m:])]
    return "\n".join(a)
for l in R["lugares"]: pone(l["x"],l["z"],parte(l["nombre"]),f)
I.save("mapa_rotulado.jpg",quality=88); print(I.size,len(R["lugares"]))
