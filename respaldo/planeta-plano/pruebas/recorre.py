"""Aparece en cada punto del planeta y comprueba que quede de pie: recorre.py desde hasta"""
import sys; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]; a,b=int(sys.argv[1]),int(sys.argv[2])
if "Mode: Edit" in g.call("get_studio_state"): g.iniciar(); time.sleep(3)
def lua(c,donde,seg=58):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":donde,"studio_id":g.id}},seg); return x["result"]["content"][0]["text"].strip() if "result" in x else "ERROR "+str(x)[:300]
for _ in range(20):
    if "true" in lua('local p=game.Players.LocalPlayer return tostring(p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")~=nil)',"Client",6): break
    time.sleep(.5)
for d in range(a,b,12):
    print(lua('''local P=require(game.ReplicatedStorage.Compartido.Planeta) local J=game.Players:GetPlayers()[1] local L={} for _,o in workspace:GetDescendants() do if o:IsA("SpawnLocation") then table.insert(L,o) end end table.sort(L,function(x,y) local a,b=x.Position,y.Position return a.X+a.Z*.001<b.X+b.Z*.001 end)
 local o={} for k=%d,math.min(%d,#L) do local m=L[k] local c=J.Character local R=c and c:FindFirstChild("HumanoidRootPart") if not R or c.Humanoid.Health<=0 then table.insert(o,k.." sin personaje") c=J.CharacterAdded:Wait() R=c:WaitForChild("HumanoidRootPart") task.wait(.5) end
 pcall(J.RequestStreamAroundAsync,J,m.Position,3) c:PivotTo(CFrame.new(m.Position+Vector3.new(0,4,0))) task.wait(.75) local h=R.Position.Y-m.Position.Y local s=c.Humanoid:GetState().Name local bien=math.abs(h-3.2)<2.5 and s=="Running"
 if not bien then table.insert(o,string.format("%%d %%s h %%.1f %%s %%s d%%.0f",k,P.En(m.Position).Nombre,h,s,c.Humanoid.FloorMaterial.Name,((R.Position-m.Position)*Vector3.new(1,0,1)).Magnitude)) end end return "de %%d puntos, dudosos en este tramo: "..#o.." "..table.concat(o," | ")'''.replace("%%","%")%(d+1,min(d+12,b)) if False else '''local P=require(game.ReplicatedStorage.Compartido.Planeta) local J=game.Players:GetPlayers()[1] local L={} for _,o in workspace:GetDescendants() do if o:IsA("SpawnLocation") then table.insert(L,o) end end table.sort(L,function(x,y) local a,b=x.Position,y.Position return a.X+a.Z*.001<b.X+b.Z*.001 end)
 local o={} for k=DESDE,math.min(HASTA,#L) do local m=L[k] local c=J.Character local R=c and c:FindFirstChild("HumanoidRootPart") if not R or c.Humanoid.Health<=0 then table.insert(o,k.." sin personaje") c=J.CharacterAdded:Wait() R=c:WaitForChild("HumanoidRootPart") task.wait(.5) end
 pcall(J.RequestStreamAroundAsync,J,m.Position,3) c:PivotTo(CFrame.new(m.Position+Vector3.new(0,4,0))) task.wait(.75) local h=R.Position.Y-m.Position.Y local s=c.Humanoid:GetState().Name local bien=math.abs(h-3.2)<2.5 and s=="Running"
 if not bien then table.insert(o,string.format("%d %s h %.1f %s %s d%.0f",k,P.En(m.Position).Nombre,h,s,c.Humanoid.FloorMaterial.Name,((R.Position-m.Position)*Vector3.new(1,0,1)).Magnitude)) end end return "DESDE-HASTA de "..#L..": dudosos "..#o.." "..table.concat(o," | ")'''.replace("DESDE",str(d+1)).replace("HASTA",str(min(d+12,b))),"Server"),flush=True)
r.cerrar()
