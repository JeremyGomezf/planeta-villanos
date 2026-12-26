"""Entra a cada cueva jugando y toma una foto hacia lo más despejado. cuevas.py salida columnas nombre:x,z,piso …"""
import sys,base64; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]; L=[]; sal,col=sys.argv[1:3]
if "Mode: Edit" in g.call("get_studio_state"): g.iniciar(); time.sleep(4)
for k,a in enumerate(sys.argv[3:]):
    n,p=a.split(":"); x,z,y=p.split(",")
    print(n,g.lua(f'''local J=game.Players:GetPlayers()[1] local p=Vector3.new({x},{y}+4.5,{z}) pcall(J.RequestStreamAroundAsync,J,p,6) J.Character:PivotTo(CFrame.new(p)) task.wait(1.6) local R=J.Character.HumanoidRootPart return string.format("y %.1f (piso %s) %s vida %d",R.Position.Y,"{y}",J.Character.Humanoid.FloorMaterial.Name,J.Character.Humanoid.Health)''',"Server").strip(),
      g.lua('''local c=game.Players.LocalPlayer.Character local R=c.HumanoidRootPart local rp=RaycastParams.new() rp.FilterDescendantsInstances={c} local m,d=0,Vector3.zAxis for a=0,350,10 do local v=Vector3.new(math.sin(math.rad(a)),.02,math.cos(math.rad(a))) local h=workspace:Raycast(R.Position+Vector3.new(0,2,0),v*200,rp) local q=h and h.Distance or 200 if q>m then m,d=q,v end end workspace.CurrentCamera.CFrame=CFrame.lookAlong(R.Position-d*9+Vector3.new(0,3.4,0),d) task.wait(.9) return "despejado "..math.floor(m)''',"Client").strip(),flush=True)
    x=r.rpc("tools/call",{"name":"screen_capture","arguments":{"capture_id":f"u{k}{int(time.time()*10)}","datamodel_type":"Client","studio_id":g.id}},30)
    for d in x.get("result",{}).get("content",[]):
        if d.get("type")=="image": f=f"ensayo/u_{sal}_{k}.jpg"; open(f,"wb").write(base64.b64decode(d["data"])); L.append(f"{f} {n}")
open(f"ensayo/l_{sal}.txt","w").write("\n".join(L)); r.cerrar(); os.system(f"py -3.14 mosaico.py ensayo/{sal}.jpg {col} ensayo/l_{sal}.txt")
