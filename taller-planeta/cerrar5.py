"""Termina la partida del editor y la sesión de cuatro que quedó abierta."""
from cuatro import *
r=Red(); L=[]
for _ in range(24):
    time.sleep(.5); L=r.lista()
    if len(L)>=6: break
print("al empezar:",len(L))
E=[x["id"] for x in L if x.get("placeId")==studio.PLACE][0]
def uno(x):
    v=V(r,x["id"]); a=v.lua('local s=game:GetService("StudioTestService") local ok,e=pcall(function() s:EndTest("fin") end) return "servidor "..tostring(ok).." "..tostring(e)',"Server").strip(); return x["id"][:8],a[:140]
for y in par(*[(lambda x=x: uno(x)) for x in L if x["id"]!=E]): print(y)
for _ in range(20):
    time.sleep(1)
    if len(r.lista())==1: break
print("quedan",len(r.lista())); print(V(r,E).call("get_studio_state").replace("\n"," | ")[:160]); r.cerrar()
