"""Vista a la altura del jugador: vista.py salida columnas "nombre:x,z:mx,my,mz" …"""
import sys,base64; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]; L=[]; sal,col=sys.argv[1:3]
if "Mode: Edit" in g.call("get_studio_state"): g.iniciar(); time.sleep(4)
for k,a in enumerate(sys.argv[3:]):
    n,p,m=a.split(":"); x,z=p.split(",")
    print(n,g.lua(f'''local J=game.Players:GetPlayers()[1] local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={{workspace.Terrain}} local h=workspace:Raycast(Vector3.new({x},420,{z}),Vector3.new(0,-600,0),rp) local p=h.Position+Vector3.new(0,4,0) pcall(J.RequestStreamAroundAsync,J,p,6) J.Character:PivotTo(CFrame.new(p)) task.wait(2.6) return string.format("suelo %.1f %s",h.Position.Y,h.Material.Name)''',"Server").strip(),
      g.lua(f'''local R=game.Players.LocalPlayer.Character.HumanoidRootPart local m=Vector3.new({m}) local d=(m-R.Position).Unit workspace.CurrentCamera.CFrame=CFrame.lookAlong(R.Position-Vector3.new(d.X,0,d.Z).Unit*12+Vector3.new(0,4,0),d) task.wait(1) return "ok"''',"Client").strip(),flush=True)
    x=r.rpc("tools/call",{"name":"screen_capture","arguments":{"capture_id":f"w{k}{int(time.time()*10)}","datamodel_type":"Client","studio_id":g.id}},30)
    for d in x.get("result",{}).get("content",[]):
        if d.get("type")=="image": f=f"ensayo/w_{sal}_{k}.jpg"; open(f,"wb").write(base64.b64decode(d["data"])); L.append(f"{f} {n}")
open(f"ensayo/l_{sal}.txt","w").write("\n".join(L)); r.cerrar(); os.system(f"py -3.14 mosaico.py ensayo/{sal}.jpg {col} ensayo/l_{sal}.txt")
