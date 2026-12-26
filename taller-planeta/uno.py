"""Una sola conexión al MCP para todas las ventanas, con peticiones a la vez."""
import json, os, subprocess, sys, threading, time
import studio
from prueba import P
class Red:
    def __init__(self):
        self.p=subprocess.Popen([studio.EXE],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.DEVNULL,text=True,encoding="utf-8")
        self.n=0; self.cerrojo=threading.Lock(); self.espera={}
        threading.Thread(target=self.leer,daemon=True).start()
        self.rpc("initialize",{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"claude-code","version":"1"}})
        self.manda({"jsonrpc":"2.0","method":"notifications/initialized"})
    def leer(self):
        for l in self.p.stdout:
            try: m=json.loads(l)
            except ValueError: continue
            e=self.espera.pop(m.get("id"),None)
            if e: e[1]=m; e[0].set()
    def manda(self,m):
        with self.cerrojo: self.p.stdin.write(json.dumps(m)+"\n"); self.p.stdin.flush()
    def rpc(self,method,params,t=20):
        with self.cerrojo: self.n+=1; i=self.n
        e=[threading.Event(),None]; self.espera[i]=e
        self.manda({"jsonrpc":"2.0","id":i,"method":method,"params":params})
        return e[1] if e[0].wait(t) else {"error":"sin respuesta en %ss: %s"%(t,params.get("name",method))}
    def lista(self):
        return json.loads(self.rpc("tools/call",{"name":"list_roblox_studios","arguments":{}})["result"]["content"][0]["text"])["studios"]
    def cerrar(self): self.p.kill()
class V(P):
    def __init__(self,red,i): self.red=red; self.id=i
    def rpc(self,method,params,t=20): return self.red.rpc(method,params,t)
    def close(self): pass
def par(*fs):
    R=[None]*len(fs)
    def f(i,g): R[i]=g()
    H=[threading.Thread(target=f,args=(i,g)) for i,g in enumerate(fs)]; [h.start() for h in H]; [h.join() for h in H]; return R
def abrir(cuantas=4):
    """Devuelve la conexión y las ventanas: E editor, S servidor, A y B jugadores."""
    r=Red(); L=[]
    for _ in range(16):
        time.sleep(.5); L=r.lista(); E=[x["id"] for x in L if x.get("placeId")==studio.PLACE]
        if E and len(L)>=cuantas: break
    w={"E":V(r,E[0])}; otros=[x["id"] for x in L if x["id"]!=E[0]]
    if os.path.exists("duo.json"):
        ids=json.load(open("duo.json"))
        if set(ids.values())<=set(otros):
            for k,i in ids.items(): w[k]=V(r,i)
            return r,w
    def ver(i):
        v=V(r,i); n=v.lua('return "servidor"',"Server").strip()
        if n=="servidor": w["S"]=v; return
        n=v.lua('return game.Players.LocalPlayer.Name',"Client").strip()
        if n.startswith("Player"): w["A" if n=="Player1" else "B"]=v
        else: print("sin identificar",i[:8],n[:160])
    par(*[(lambda i=i: ver(i)) for i in otros])
    if {"S","A","B"}<=set(w): json.dump({k:w[k].id for k in "SAB"},open("duo.json","w"))
    return r,w
