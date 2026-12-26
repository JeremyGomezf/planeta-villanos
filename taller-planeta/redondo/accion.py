"""Fotos de los ataques, de lado, contra un muñeco: cuatro momentos de cada uno, con los segundos desde que empezó.
Uso: accion.py salida Nombre:técnica[:distancia[:segundos]] … [tierra=…] [en=este,norte] [lado=1|-1] [zoom=1]
La técnica es su número en la lista de quien la hace; 0 son cuatro golpes seguidos. Cada foto tarda .7 s: por eso repite el ataque."""
import sys; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
A=sys.argv[2:]; P={a.split("=",1)[0]:a.split("=",1)[1] for a in A if "=" in a}; sal=sys.argv[1]
D=[(a.split(":")+["",""])[:4] for a in A if "=" not in a]; D=[(d[0],int(d[1]),float(d[2] or 0),float(d[3] or 0)) for d in D]
tierra=P.get("tierra","Tierra de los Que Vuelven"); este,norte=[float(x) for x in P.get("en","-112,-72").split(",")]
r,g=juega(); t=time.time()
en_servidor(g,f'''local S=game.ServerScriptService.Servidor local K=game.ReplicatedStorage.Compartido local E=require(K.Esfera) local Z=require(K.Zonas) local PL=require(K.Planeta) local C=require(S.Combatiente) local Pe=require(S.Personajes) local En=require(S.Enemigos) local Te=require(S.Tecnicas) local Go=require(S.Golpes)
local J=game.Players:GetPlayers()[1] local q=PL.Punto("{tierra}",{este},{norte}) pcall(J.RequestStreamAroundAsync,J,q,8) local s=Z.Suelo(q+E.Arriba(q)*230,340)
task.spawn(function() while task.wait(.5) do for _,m in workspace:GetChildren() do if m:GetAttribute("Equipo")=="Enemigos" and m.Name~="Actor" and (m:GetPivot().Position-s).Magnitude<150 then m:Destroy() end end end end)
local m0=E.Marco(s) local lejos=E.Marco(Z.Suelo((m0*CFrame.new(0,0,{70*int(P.get("lado","1"))})).Position+E.Arriba(s)*20,60) or s) J.Character:PivotTo(lejos+lejos.UpVector*4) J.Character.Humanoid.MaxHealth=1e6 J.Character.Humanoid.Health=1e6 J.Character.HumanoidRootPart.Anchored=true
local function piso(p) local a=E.Arriba(p) return Z.Suelo(p+a*12,60) or p end
local c,v local function pon(n,dist) if c then c.Modelo:Destroy() v.Modelo:Destroy() end local d=table.clone(En[n].Diseno) d.Equipo="Enemigos" local p1=piso((m0*CFrame.new(-dist/2,0,0)).Position) local p2=piso((m0*CFrame.new(dist/2,0,0)).Position)
 c=Pe.Crear(d,E.Marco(p1+E.Arriba(p1)*(Pe.Altura(d)+.4),p2-p1)) c.Modelo.Name="Actor" v=Pe.Crear({{Nombre="Victima",Color=Color3.new(.75,.72,.68),Vida=1e6,Velocidad=16,Equipo="Victimas"}},E.Marco(p2+E.Arriba(p2)*4,p1-p2)) v.Modelo.Name="Blanco" workspace:SetAttribute("Medio",m0.Position) workspace:SetAttribute("Lado",m0.LookVector*{P.get("lado","1")}) workspace:SetAttribute("Listo",true) end
workspace:GetAttributeChangedSignal("Pide"):Connect(function() local x=workspace:GetAttribute("Pide"):split(":") pon(x[1],tonumber(x[2])) end)
workspace:GetAttributeChangedSignal("Ya"):Connect(function() local x=workspace:GetAttribute("Ya"):split(":") local t=tonumber(x[2]) local L=En[x[1]].Tecnicas or En[x[1]].Forma.Tecnicas workspace:SetAttribute("Inicio",workspace:GetServerTimeNow()) if t==0 then for i=1,4 do Go.Golpear(c,E.Hacia(c.Raiz.Position,v.Raiz.Position).Unit,"Normal",workspace:GetServerTimeNow(),c.Raiz.Position) task.wait(.4) end else Te.Usar(c,L[t],v.Raiz) end end)
workspace:SetAttribute("Datos",(function() local o={{}} for n,m in En do if type(m)=="table" and m.Diseno then local L=m.Tecnicas or m.Forma and m.Forma.Tecnicas or {{}} for i,t in L do o[#o+1]=n..":"..i..":"..t.Aviso..":"..(t.Hasta or 0)..":"..(t.Desde or 0)..":"..t.Pieza.."/"..t.Pose..":"..(t.Que or "") end end end return table.concat(o,";") end)())''')
info={}
for _ in range(30):
    x=g.sv('return tostring(workspace:GetAttribute("Datos"))')
    if x!="nil":
        for q in x.split(";"): z=q.split(":"); info[(z[0],int(z[1]))]=(float(z[2]),float(z[3]),float(z[4]),z[5]+" "+z[6])
        break
    time.sleep(.3)
g.cl('''local G=Instance.new("ScreenGui") G.Name="Reloj" G.IgnoreGuiInset=true local l=Instance.new("TextLabel") l.Size=UDim2.fromOffset(120,46) l.Position=UDim2.new(.5,-60,0,6) l.TextSize=40 l.BackgroundTransparency=1 l.TextColor3=Color3.new(1,.95,.3) l.TextStrokeTransparency=0 l.Parent=G G.Parent=game.Players.LocalPlayer.PlayerGui game:GetService("RunService").RenderStepped:Connect(function() l.Text=string.format("%.2f",math.min(workspace:GetServerTimeNow()-(workspace:GetAttribute("Inicio") or 0),9.99)) end) game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All,false) return ""''')
L=[]; k=0
for n,te,dist,seg in D:
    av,ha,de,que=info.get((n,te),(.2,5,0,"golpes")); dist=dist or max(min(ha*.55,24),de+2,5); fin=seg or 1
    for vez,momentos in enumerate(((av*.55,av+.5),(av+.17,av+fin)) if te else ((.12,.95),(.5,1.4))):
        g.sv(f'workspace:SetAttribute("Listo",false) workspace:SetAttribute("Pide","{n}:{dist}:{k}{vez}") return ""'); time.sleep(.6)
        g.cl(f'''local s=game:GetService("RunService") pcall(s.UnbindFromRenderStep,s,"cine") local m=workspace:WaitForChild("Actor",4) local cu=m:FindFirstChild("Cuerpo") local gr=cu and math.max(cu.Size.X,cu.Size.Y,cu.Size.Z) or 6 local c0,l0=workspace:GetAttribute("Medio"),workspace:GetAttribute("Lado") local a=c0.Unit local L=math.max({dist}*.5+gr*.75,9)*{P.get("zoom","1")} local ojo=c0+l0*L+a*(L*.22+1)
s:BindToRenderStep("cine",Enum.RenderPriority.Last.Value,function() workspace.CurrentCamera.CFrame=CFrame.lookAt(ojo,c0+a*math.min(gr*.4,8),a) end) return ""'''); time.sleep(.12)
        g.sv(f'workspace:SetAttribute("Ya","{n}:{te}:{k}{vez}") return ""'); ini=time.time()
        for f,mo in enumerate(momentos):
            time.sleep(max(0,ini+mo-.12-time.time())); nom=f"a{k}_{vez}{f}"; foto(g,nom); recorta(nom,.62); L.append((nom,f"{n} {que}" if vez+f==0 else " "))
    L[-4:]=[L[-4],L[-2],L[-3],L[-1]]; k+=1
sin_cine(g); print(avisos(g)); print(round(time.time()-t,1)); r.cerrar(); mosaico(sal,4,L)
