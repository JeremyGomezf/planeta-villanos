"""Como clima.py pero jugando en el lugar real: clima_j.py salida columnas "Tierra|gx,gz|Luz|campo=valor;…" … (gx,gz = hacia dónde mira). '-' repite la tierra."""
import sys,base64; sys.path[:0]=[".","ensayo"]; from uno import *; from PIL import Image
SRC=open("../src/Cliente/Ambiente.local.luau",encoding="utf-8").read()
TAB=SRC[SRC.index("local rgb"):SRC.index("local ENTRA")]; PON=SRC[SRC.index("local atmosfera"):SRC.index("local function mezclar")]+SRC[SRC.index("local function poner"):SRC.index("local function lugar")]
r,w=abrir(1); g=w["E"]; sal,col=sys.argv[1:3]; L=[]
if "Mode: Edit" in g.call("get_studio_state"): g.iniciar(); time.sleep(4)
def lua(c,donde,seg=25):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":donde,"studio_id":g.id}},seg); return x["result"]["content"][0]["text"].strip() if "result" in x else "ERROR "+str(x)[:300]
print(lua("game.Players.LocalPlayer.PlayerScripts.Cliente.Ambiente.Enabled=false return 'quieto'","Client"))
for k,a in enumerate(sys.argv[3:]):
    n,mira,luz,cam=(a.split("|")+["","",""])[:4]
    if n!="-":
        s=lua('''local J=game.Players:GetPlayers()[1] local P=require(game.ReplicatedStorage.Compartido.Planeta) local t for _,x in P.Tierras do if x.Nombre=="%s" then t=x end end local m,d for _,o in workspace:GetDescendants() do if o:IsA("SpawnLocation") and P.En(o.Position)==t then local q=(o.Position-Vector3.new(t.X,o.Position.Y,t.Z)).Magnitude if not d or q<d then m,d=o,q end end end
 local c=J.Character pcall(J.RequestStreamAroundAsync,J,m.Position,6) c:PivotTo(CFrame.new(m.Position+Vector3.new(0,3.5,0))) task.wait(1.4) return "ok"'''%n,"Server")
        if s!="ok": print(s)
    if mira: lua('local R=game.Players.LocalPlayer.Character.HumanoidRootPart local d=Vector3.new(%s).Unit workspace.CurrentCamera.CFrame=CFrame.lookAlong(R.Position-d*12+Vector3.new(0,4,0),d+Vector3.new(0,-.08,0))'%mira.replace(",",",0,"),"Client")
    s=lua('local Lighting=game:GetService("Lighting") '+TAB+PON+'local l=table.clone(LUCES["%s"]) %s poner(l) task.wait(1.6) return "ok"'%(luz," ".join(f"l.{q.split('=')[0]}={q.split('=')[1]}" for q in cam.split(";") if q)),"Client")
    if s!="ok": print(s)
    x=r.rpc("tools/call",{"name":"screen_capture","arguments":{"capture_id":f"q{k}{int(time.time()*10)}","datamodel_type":"Client","studio_id":g.id}},30)
    for d in x.get("result",{}).get("content",[]):
        if d.get("type")=="image":
            f=f"ensayo/q_{sal}_{k}.jpg"; open(f,"wb").write(base64.b64decode(d["data"])); L.append(f"{f} {(n+'_'+luz+'_'+cam).replace(' ','_')}")
            I=Image.open(f).convert("RGB"); W,H=I.size; print(k,luz,cam,W,H,[I.getpixel((int(W*.06),int(H*v))) for v in (.1,.25,.34,.37,.4,.43,.46,.5)],flush=True)
open(f"ensayo/l_{sal}.txt","w").write("\n".join(L)); r.cerrar(); os.system(f"py -3.14 mosaico.py ensayo/{sal}.jpg {col} ensayo/l_{sal}.txt")
