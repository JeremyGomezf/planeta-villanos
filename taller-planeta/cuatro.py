"""Sesión de cuatro jugadores: E editor, S servidor, 1 a 4 jugadores. Una sola conexión."""
from uno import *
def lanzar4(n=4):
    r,w=abrir(1); e=w["E"]; e.parar()
    for _ in range(20):
        if "Mode: Edit" in e.call("get_studio_state"): break
        time.sleep(.5)
    print(e.lua('''local s=game:GetService("StudioTestService") task.spawn(function() local ok,x=pcall(function() return s:ExecuteMultiplayerTestAsync(%d,"prueba") end) print("cuatro jugadores: fin",ok,x) end) return "lanzado"'''%n).strip())
    t=time.time()
    while time.time()-t<100:
        time.sleep(1.5)
        if len(r.lista())>=n+2: break
    print("ventanas",len(r.lista()),round(time.time()-t,1),"s",flush=True); r.cerrar()
def abrir4(n=4):
    r=Red(); L=[]
    for _ in range(20):
        time.sleep(.5); L=r.lista(); E=[x["id"] for x in L if x.get("placeId")==studio.PLACE]
        if E and len(L)>=n+2: break
    w={"E":V(r,E[0])}; otros=[x["id"] for x in L if x["id"]!=E[0]]
    def ver(i):
        v=V(r,i); t=v.lua('return "servidor"',"Server").strip()
        if t=="servidor": w["S"]=v; return
        t=v.lua('return game.Players.LocalPlayer.Name',"Client").strip()
        if t.startswith("Player"): w[t[6:]]=v
        else: print("sin identificar",i[:8],t[:120])
    par(*[(lambda i=i: ver(i)) for i in otros]); return r,w
if __name__=="__main__": lanzar4()
