"""Juega en el lugar real y visita tierras: viaje.py salida columnas nombre|nombre|… [espera]. Mide suelo, luz y fluidez, y toma fotos."""
import sys,base64; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]; sal,col,noms=sys.argv[1],sys.argv[2],sys.argv[3].split("|"); esp=float(sys.argv[4]) if len(sys.argv)>4 else 1.6
if "Mode: Edit" in g.call("get_studio_state"): g.iniciar(); time.sleep(3)
def lua(c,donde,seg=25):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":donde,"studio_id":g.id}},seg); return x["result"]["content"][0]["text"].strip() if "result" in x else "ERROR "+str(x)[:300]
for _ in range(20):
    if "true" in lua('local p=game.Players.LocalPlayer return tostring(p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")~=nil)',"Client",6): break
    time.sleep(.5)
L=[]
for k,n in enumerate(noms):
    if n!="-": s=lua('''local J=game.Players:GetPlayers()[1] local P=require(game.ReplicatedStorage.Compartido.Planeta) local t for _,x in P.Tierras do if x.Nombre=="%s" then t=x end end local m,d for _,o in workspace:GetDescendants() do if o:IsA("SpawnLocation") and P.En(o.Position)==t then local q=(o.Position-Vector3.new(t.X,o.Position.Y,t.Z)).Magnitude if not d or q<d then m,d=o,q end end end
 local c=J.Character pcall(J.RequestStreamAroundAsync,J,m.Position,6) c:PivotTo(CFrame.new(m.Position+Vector3.new(0,3.5,0))*CFrame.Angles(0,math.atan2(m.Position.X-t.X,m.Position.Z-t.Z),0)) task.wait(%s) local R=c.HumanoidRootPart return string.format("%%s y %%.1f (punto %%.1f) %%s vida %%d",t.Nombre,R.Position.Y,m.Position.Y,c.Humanoid.FloorMaterial.Name,c.Humanoid.Health)'''%(n,esp),"Server")
    else: s="donde esté"
    c=lua('''local C=workspace.CurrentCamera local R=game.Players.LocalPlayer.Character.HumanoidRootPart local n,t=0,os.clock() while os.clock()-t<.7 do game:GetService("RunService").RenderStepped:Wait() n+=1 end local L=game.Lighting return string.format("fps %d hora %.1f brillo %.2f aire %.2f bruma %.1f nubes %.2f mem %d MB pausa %s",n/(os.clock()-t),L.ClockTime,L.Brightness,L.Atmosphere.Density,L.Atmosphere.Haze,workspace.Terrain.Clouds.Cover,game:GetService("Stats"):GetTotalMemoryUsageMb(),tostring(game.Players.LocalPlayer.GameplayPaused))''',"Client")
    print(s,"|",c,flush=True)
    x=r.rpc("tools/call",{"name":"screen_capture","arguments":{"capture_id":f"v{k}{int(time.time()*10)}","datamodel_type":"Client","studio_id":g.id}},30)
    for d in x.get("result",{}).get("content",[]):
        if d.get("type")=="image": f=f"ensayo/v_{sal}_{k}.jpg"; open(f,"wb").write(base64.b64decode(d["data"])); L.append(f"{f} {n.replace(' ','_')}")
        elif not L: print(d.get("text","")[:200])
open(f"ensayo/l_{sal}.txt","w").write("\n".join(L)); r.cerrar()
os.system(f"py -3.14 mosaico.py ensayo/{sal}.jpg {col} ensayo/l_{sal}.txt")
