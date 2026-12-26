"""El planeta en un celular simulado (Galaxy A06)."""
import sys,base64; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]; SVC='local s=game:GetService("StudioDeviceSimulatorService") '; L=[]
g.iniciar(); time.sleep(4)
def C(c): return g.lua(c,"Client").strip()
print(C(SVC+'s:SetDeviceAsync("samsung_galaxy_a06") return "ok"')); time.sleep(1.5)
for k,n in enumerate(("Isla de Llegada","Barrio Viejo","Cumbres del Trueno","Ciudad Charca")):
    g.lua('''local J=game.Players:GetPlayers()[1] local P=require(game.ReplicatedStorage.Compartido.Planeta) local m for _,o in workspace:GetDescendants() do if o:IsA("SpawnLocation") and P.En(o.Position).Nombre=="%s" then m=o break end end pcall(J.RequestStreamAroundAsync,J,m.Position,6) J.Character:PivotTo(CFrame.new(m.Position+Vector3.new(0,3.5,0))) task.wait(2.5) return "ok"'''%n,"Server")
    print(n,C('local n,t=0,os.clock() while os.clock()-t<1 do game:GetService("RunService").RenderStepped:Wait() n+=1 end local v=workspace.CurrentCamera.ViewportSize return "fps "..n.." pantalla "..v.X.."x"..v.Y.." tactil "..tostring(game:GetService("UserInputService").TouchEnabled)'),flush=True)
    x=r.rpc("tools/call",{"name":"screen_capture","arguments":{"capture_id":f"m{k}{int(time.time()*10)}","datamodel_type":"Client","studio_id":g.id}},30)
    for d in x.get("result",{}).get("content",[]):
        if d.get("type")=="image": f=f"ensayo/m_{k}.jpg"; open(f,"wb").write(base64.b64decode(d["data"])); L.append(f"{f} {n.replace(' ','_')}")
print("al terminar:",C(SVC+'s:StopSimulationAsync() return s:GetDeviceAsync()')); g.parar()
open("ensayo/l_m.txt","w").write("\n".join(L)); r.cerrar(); os.system("py -3.14 mosaico.py ensayo/m.jpg 2 ensayo/l_m.txt")
