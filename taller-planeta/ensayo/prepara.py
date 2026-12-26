"""reparto.json + celdas.npz -> plantar.json: qué poner, dónde, con qué color de roca y si va dentro de una cueva. (py -3.14)"""
import json,sys,numpy as np; from collections import Counter; sys.path[:0]=["planeta","ensayo"]
import materiales as m, tabla as t
R=json.load(open("planeta/reparto.json")); d=np.load("planeta/celdas.npz"); H,M,B,SM,SB,V0,V1,S0,S1=(d[a] for a in("H","M","B","SM","SB","V0","V1","S0","S1"))
DURO={"Rock","Slate","Limestone","Sandstone","Basalt","Glacier","CrackedLava","Salt","Ice"}; L=2560
capa=lambda b,y:m.CAPAS[b][int(np.floor(y/5.5))%len(m.CAPAS[b])] if b in m.CAPAS else int(b)
def roca(i,j,y):
    if S1[i,j]>-900 and abs(y-S1[i,j])<4: b=capa(int(SB[i,j]),y); return b if m.BASE[b] in DURO else 8
    b=capa(int(B[i,j]),y)
    if m.BASE[b] in DURO: return b
    for n in (6,14,26):
        q=np.s_[max(0,i-n):i+n,max(0,j-n):j+n]; c=Counter(np.r_[M[q].ravel(),B[q].ravel()].tolist())
        for k,v in c.most_common():
            k=capa(k,y)
            if m.BASE[k] in DURO and v>12: return k
    return 8
sal={}; usa=set(); cuenta=Counter()
for a in R["cosas"]:
    k=a["t"]; l=a["l"]
    if l not in t.OTONO_EN: k=t.VERDE.get(k,k)
    i=min(max(int((a["z"]+L)//4),0),1279); j=min(max(int((a["x"]+L)//4),0),1279); y=a["y"]
    cueva=int(V1[i,j]>-900 and abs(y-V0[i,j])<4 and V1[i,j]<H[i,j]-1); c=a.get("c") or (roca(i,j,y) if k in t.PIEDRA else 0)
    if c in m.CAPAS: c=capa(c,y)
    if k in t.AUTOS: c=900+int(abs(a["x"]*7+a["z"]*13))%len(t.TONOS)
    c=int(c); usa.add(c); e=a["e"]*t.ESCALA.get(k,1); cuenta[k]+=1
    sal.setdefault(l,dict(cosas=[],casas=[]))["cosas"].append([k,round(a["x"],1),round(y,1),round(a["z"],1),round(e,2),round(a["g"])%360,round(a["s"],1),round(a["rx"]),round(a["rz"]),c,cueva,a["f"]])
for a in R["casas"]:
    i=min(max(int((a["z"]+L)//4),0),1279); j=min(max(int((a["x"]+L)//4),0),1279)
    sal.setdefault(a["lugar"],dict(cosas=[],casas=[]))["casas"].append([a["t"],round(a["x"],1),round(a["y"],1),round(a["z"],1),round(a["e"],3),round(a["g"],1),round(a.get("s",0),1),round(a.get("rx",0),1),round(a.get("rz",0),1),0,int(a["en"]=="cueva"),2 if a["en"]=="losa" else 1])
json.dump(dict(tierras=sal,pal={c:[m.BASE[c],*m.COLOR[c]] for c in sorted(usa) if c and c<900}|{900+n:["Auto",*q] for n,q in enumerate(t.TONOS)}),open("planeta/plantar.json","w"))
print(len(sal),"tierras |",sum(len(v["cosas"]) for v in sal.values()),"cosas |",sum(len(v["casas"]) for v in sal.values()),"edificios | en cuevas",sum(a[10] for v in sal.values() for a in v["cosas"]),"| colores",sorted(usa))
