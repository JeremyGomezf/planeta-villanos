"""Fluidez ya cargada la zona: gira la cámara una vuelta y mide cuadros. fluidez.py tierra|tierra|…"""
import sys; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]
if "Mode: Edit" in g.call("get_studio_state"): g.iniciar(); time.sleep(5)
def lua(c,donde,seg=30):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":donde,"studio_id":g.id}},seg); return x["result"]["content"][0]["text"].strip() if "result" in x else "ERROR "+str(x)[:300]
for n in sys.argv[1].split("|"):
    a=lua('''local J=game.Players:GetPlayers()[1] local P=require(game.ReplicatedStorage.Compartido.Planeta) local t for _,x in P.Tierras do if x.Nombre=="%s" then t=x end end local m,d for _,o in workspace:GetDescendants() do if o:IsA("SpawnLocation") and P.En(o.Position)==t then local q=(o.Position-Vector3.new(t.X,o.Position.Y,t.Z)).Magnitude if not d or q<d then m,d=o,q end end end
 pcall(J.RequestStreamAroundAsync,J,m.Position,6) J.Character:PivotTo(CFrame.new(m.Position+Vector3.new(0,3.5,0))) task.wait(4) return "ok"'''%n,"Server")
    print(n,a if a!="ok" else "",lua('''local R=game:GetService("RunService") local C=workspace.CurrentCamera local p=game.Players.LocalPlayer.Character.HumanoidRootPart.Position local t=os.clock() local peor,n=0,0 local T={} while os.clock()-t<3 do local dt=R.RenderStepped:Wait() local a=(os.clock()-t)/3*2*math.pi C.CFrame=CFrame.lookAlong(p+Vector3.new(0,4,0)-Vector3.new(math.sin(a),0,math.cos(a))*12,Vector3.new(math.sin(a),-.05,math.cos(a))) n+=1 table.insert(T,dt) end table.sort(T)
 local S=game:GetService("Stats") return string.format("fps %d | el 5%% más lento %d | piezas a la vista %s, triángulos %s, llamadas %s | mem %d MB",n/3,1/T[math.floor(#T*.95)],tostring(S.PrimitivesCount),tostring(S.SceneTriangleCount),tostring(S.SceneDrawcallCount),S:GetTotalMemoryUsageMb())''',"Client"),flush=True)
r.cerrar()
