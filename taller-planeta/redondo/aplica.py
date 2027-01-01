"""Pone el planeta redondo en Studio: terreno, modelos, código y ajustes del lugar. No guarda.
aplica.py         solo mira: quién está editando, si está plano o redondo y qué código es distinto
aplica.py todo    lo pone. Borra el terreno que haya; los modelos los conserva y los asienta en el nuevo"""
import sys,time,os,zlib; sys.path[:0]=["redondo"]
from ayuda import *; from instala import instala; from carga import carga; from pega import pega,mide; from claros import claros; from agujeros import HUECOS
# la huella de cada guion: todos enteros no caben en una respuesta de Studio
HUELLA='''local o={} for _,s in %s:GetChildren() do if s:IsA("LuaSourceContainer") then local t=s.Source:gsub("\\r\\n","\\n") local a,c=1,0 for i=1,#t do a=(a+t:byte(i))%%65521 c=(c+a)%%65521 end o[s.Name]=#t..":"..a..":"..c end end return game:GetService("HttpService"):JSONEncode(o)'''
def huella(t): b=t.encode(); z=zlib.adler32(b); return f"{len(b)}:{z&65535}:{z>>16}"
def redondo(g): return lua(g,'return tostring(workspace.Planeta:GetChildren()[1]:GetAttribute("Redondo"))')=="true"
def mira(g):
    if "Mode: Edit" not in modo(g): print("OJO: hay una partida en curso, párenla antes"); return False
    n=lua(g,'local o={} for _,p in game.Players:GetPlayers() do table.insert(o,p.Name) end return table.concat(o,", ")'); solo="," not in n
    print("lugar",LUGAR,"| editando:",n,"" if solo else "| OJO: hay alguien más"); print("el planeta está","redondo" if redondo(g) else "plano","| terreno",lua(g,"return workspace.Terrain:CountCells()"),"celdas"); dif=[]
    for d,r in (("Servidor","game.ServerScriptService.Servidor"),("Compartido","game.ReplicatedStorage.Compartido"),("Cliente","game.StarterPlayer.StarterPlayerScripts.Cliente"),("Personaje","game.StarterPlayer.StarterCharacterScripts")):
        x=json.loads(lua(g,HUELLA%r)) or {}; F={f.split(".")[0]:huella(open(f"../src/{d}/{f}",encoding="utf-8").read()) for f in os.listdir(f"../src/{d}") if f.endswith(".luau")}
        dif+=[n+(" (falta en Studio)" if n not in x else "") for n in F if x.get(n)!=F[n]]+([n+" (solo está en Studio)" for n in x if n not in F] if d!="Personaje" else [])
    print("código:","igual al de src/" if not dif else "distinto en "+", ".join(dif)); return solo
def todo(g):
    t=time.time()
    if not mira(g): print("no se cambió nada"); return
    era=redondo(g); antes=mide(g,lua,era); carga(g,lua); pega(g,lua,antes,not era); print(claros(g,lua)); print(instala(g,lua)); print("huecos en el suelo:",lua(g,HUECOS%(400000,2,8))[:200]); print(round(time.time()-t),"s")
r,g=abre(); (todo if "todo" in sys.argv else mira)(g); r.cerrar()
