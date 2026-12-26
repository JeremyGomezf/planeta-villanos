"""Pelea en la isla y en otra tierra, y reaparición. combate.py isla|ciudad|muerte …"""
import sys; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]
if "Mode: Edit" in g.call("get_studio_state"): g.iniciar(); time.sleep(5)
def S(c): return g.lua(c,"Server").strip().splitlines()[-1]
def C(c): return g.lua(c,"Client").strip().splitlines()[-1]
def lista(): print("combatientes:",S('''local o={} for _,m in game:GetService("CollectionService"):GetTagged("Combatiente") do local p=m.HumanoidRootPart.Position local rp=RaycastParams.new() rp.RespectCanCollide=true rp.FilterDescendantsInstances=game:GetService("CollectionService"):GetTagged("Combatiente") local h=workspace:Raycast(p,Vector3.new(0,-40,0),rp) table.insert(o,string.format("%s (%.0f,%.0f) suelo a %.1f vida %d",m.Name,p.X,p.Z,h and p.Y-h.Position.Y or -1,m.Humanoid.Health)) end return table.concat(o," | ")'''))
def pelea(n,donde):
    g.junto(n,5); time.sleep(.5); g.limpiar()
    g.raton(('m',300,150),('d',),('w',1700),('u',)); time.sleep(.5); R=g.registro().splitlines()
    print(donde,"combo: golpes",sum(' Golpe ' in l for l in R),"impactos",sum(' Impacto' in l for l in R),"|",g.estado(n)[:70],flush=True); time.sleep(2.6)
    for k,t,d in (("One","Lanza",18),("Two","Paso",16),("Three","Pozo",18)):
        g.junto(n,d); time.sleep(.45); g.apuntar(n); g.limpiar(); g.teclas(('p',k)); time.sleep(1.5); R=g.registro().splitlines(); print(donde,t,"->"," | ".join(l[:90] for l in R)[:330],flush=True); time.sleep(.5)
    print(donde,g.estado(n)[:70])
A=sys.argv[1:]
if "isla" in A:
    print(S("local J=game.Players:GetPlayers()[1] local p=Vector3.new(-50,40,775) pcall(J.RequestStreamAroundAsync,J,p,6) J.Character:PivotTo(CFrame.new(p)) task.wait(2.5) return 'en la isla'")); lista(); pelea("Muñeco","isla")
if "ciudad" in A:
    print(S('''local P=require(game.ReplicatedStorage.Compartido.Planeta) local J=game.Players:GetPlayers()[1] local m,d for _,o in workspace.Planeta.Apariciones:GetChildren() do if P.En(o.Position).Nombre=="Ciudad Doble" then local q=(o.Position-Vector3.new(-45,0,-1100)).Magnitude if not d or q<d then m,d=o,q end end end
 pcall(J.RequestStreamAroundAsync,J,m.Position,6) J.Character:PivotTo(CFrame.new(m.Position+Vector3.new(0,3.5,0))) workspace.Mapa.PuntosMuneco.Quieto.CFrame=CFrame.new(m.Position+Vector3.new(8,.5,0)) for _,x in game:GetService("CollectionService"):GetTagged("Combatiente") do if x~=J.Character then x.Humanoid.Health=0 end end task.wait(4.5) return "en Ciudad Doble"'''))
    n=S('''local J=game.Players:GetPlayers()[1] local m,d for _,x in game:GetService("CollectionService"):GetTagged("Combatiente") do if x~=J.Character then local q=(x.HumanoidRootPart.Position-J.Character.HumanoidRootPart.Position).Magnitude if not d or q<d then m,d=x,q end end end m.Name="Vecino" return "Vecino a "..math.floor(d)'''); print(n); pelea("Vecino","ciudad")
if "muerte" in A:
    for t in ("Valle de los Colmillos","Mar Seco","El Hueco","Ciudad Vigilada"):
        print(S('''local P=require(game.ReplicatedStorage.Compartido.Planeta) local J=game.Players:GetPlayers()[1] local t for _,x in P.Tierras do if x.Nombre=="%s" then t=x end end local L={} for _,o in workspace.Planeta.Apariciones:GetChildren() do if P.En(o.Position)==t then table.insert(L,o) end end local m=L[1]
 pcall(J.RequestStreamAroundAsync,J,m.Position,5) J.Character:PivotTo(CFrame.new(m.Position+Vector3.new(4,3.5,0))) task.wait(1) J.Character.Humanoid.Health=0 local t0=os.clock() local c=J.CharacterAdded:Wait() local R=c:WaitForChild("HumanoidRootPart") task.wait(1.2) return string.format("caí en %%s y volví en %%s tras %%.1f s, vida %%d, %%s",t.Nombre,P.En(R.Position).Nombre,os.clock()-t0-1.2,c.Humanoid.Health,c.Humanoid.FloorMaterial.Name)'''%t),flush=True)
r.cerrar()
