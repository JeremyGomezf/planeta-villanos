"""Lo que se rompe del mapa, a golpes de ratón: pone al jugador frente a cada cosa, da los cuatro golpes y mira si se rompió.
Uso: quiebra.py [Modelo …]    sin nombres, uno de cada clase"""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
QUE=sys.argv[1:] or ["Barril","AutoG","Farol","Banca","Tumba","PilarG","Pino1","Cristal","Buzon","Estatua"]; r,g=juega(); t=time.time(); mal=0
# en el equipo de los enemigos, para que ninguno le corte el combo
en_servidor(g,'local C=require(game.ServerScriptService.Servidor.Combatiente) local J=game.Players:GetPlayers()[1] local yo repeat task.wait(.1) yo=C.Obtener(J.Character) until yo C.CambiarEquipo(yo,"Enemigos")'); time.sleep(.5)
g.cl('_G.golpes={} game.ReplicatedStorage.Eventos.Efecto.OnClientEvent:Connect(function(t,d) if t=="Golpe" and d.Personaje==game.Players.LocalPlayer.Character then table.insert(_G.golpes,d.Combo) end end) return ""')
for que in QUE:
    x=g.sv(f'''local E=require(game.ReplicatedStorage.Compartido.Esfera) local J=game.Players:GetPlayers()[1] local m
for _,T in workspace.Planeta:GetChildren() do for _,x in T:GetChildren() do if x.Name=="{que}" and x:IsA("Model") then local p=x:GetPivot().Position local a=E.Arriba(p) local n=0 for _,o in workspace:GetPartBoundsInRadius(p+a*3,14) do if o:IsA("BasePart") and o.CanCollide and not o:IsDescendantOf(x) and o.Name~="Terrain" then n+=1 end end if n==0 then m=x break end end end if m then break end end
if not m then return "no hay ninguno con sitio libre" end _G.cosa=m local cf,t=m:GetBoundingBox() local p=m:GetPivot().Position pcall(J.RequestStreamAroundAsync,J,p,8) local a=E.Arriba(p) local q=E.Marco(p)*CFrame.new(0,0,14)
-- de lejos hacia la cosa, hasta tocarla: ahí es donde se para el jugador
local f=workspace:Raycast(q.Position+a*12,a*-40) local s=f and f.Position or q.Position local solo=RaycastParams.new() solo.FilterType=Enum.RaycastFilterType.Include solo.FilterDescendantsInstances={{m}} local hacia=(E.Plano(p-s,a)).Unit local d=workspace:Spherecast(s+a*3.4,1.2,hacia*20,solo) local lejos=(d and math.max(d.Distance-1.5,0) or 5.5)
local z=s+hacia*lejos local f2=workspace:Raycast(z+a*12,a*-40) J.Character:PivotTo(E.Marco((f2 and f2.Position or z)+a*3.4,hacia)) return string.format("%s en %s, mide %.0fx%.0fx%.0f",m.Name,m.Parent.Name,t.X,t.Y,t.Z)''',40)
    if " en " not in x: print(que+":",x[:150]); continue
    time.sleep(2.5 if que==QUE[0] else 1.2); g.cl(YO+'local C=workspace.CurrentCamera local f=r.CFrame.LookVector C.CFrame=CFrame.lookAlong(r.Position-f*10+a*4,(f-a*.25).Unit,a) return ""'); time.sleep(.15)
    g.raton(('m',300,150),('d',),('w',1650),('u',)); time.sleep(1.2); s=g.sv('return _G.cosa.Parent==nil and "roto" or "ENTERO"'); mal+=s!="roto"; k=g.cl('local t=table.concat(_G.golpes," ") table.clear(_G.golpes) return t'); print(x+":",s,"" if s=="roto" else f"(golpes que aceptó el servidor: {k})")
print("sin romper:",mal); print(avisos(g)); print(round(time.time()-t,1)); r.cerrar()
