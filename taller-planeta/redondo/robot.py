"""Un robot que juega con teclado y ratón de verdad: camina hacia el enemigo más cercano sin dejar de pegar. No esquiva, no bloquea ni usa poderes.
Uso: robot.py "Tierra:este,norte[:Nombre]" … [segundos=14] [vida=100] [desde=30]    con Nombre solo va por ese (el que se lee en pantalla)"""
import sys; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
A=sys.argv[1:]; P={a.split("=",1)[0]:a.split("=",1)[1] for a in A if "=" in a}; D=[(a.split(":")+[""])[:3] for a in A if "=" not in a]; seg=float(P.get("segundos","14")); vida=P.get("vida","100"); desde=P.get("desde","30")
r,g=juega(); t=time.time()
g.cl(YO+'''local CS=game:GetService("CollectionService") local s=game:GetService("RunService") _G.log={} _G.solo="" _G.t0=os.clock() _G.pega,_G.rec=0,0 local muertos,vidas={},{} local vh=h.Health
s:BindToRenderStep("bot",Enum.RenderPriority.Last.Value,function() local c=P.Character local h,r=c and c:FindFirstChild("Humanoid"),c and c:FindFirstChild("HumanoidRootPart") if not h or not r then return end local m,d=nil,140
for _,x in CS:GetTagged("Combatiente") do local k=x:FindFirstChild("HumanoidRootPart") local hu=x:FindFirstChild("Humanoid") if x:GetAttribute("Equipo")=="Enemigos" and x.Parent and k and hu then local q=(k.Position-r.Position).Magnitude if q<200 then if vidas[x] and hu.Health<vidas[x] then _G.pega+=vidas[x]-hu.Health end vidas[x]=hu.Health end if hu.Health>0 then if q<d and (_G.solo=="" or x.Name==_G.solo) then m,d=x,q end elseif not muertos[x] and q<140 then muertos[x]=true table.insert(_G.log,string.format("%.1f cae %s",os.clock()-_G.t0,x.Name)) end end end
if h.Health<vh then _G.rec+=vh-h.Health if h.Health<=0 then table.insert(_G.log,string.format("%.1f MUERO",os.clock()-_G.t0)) end end vh=h.Health
if m then local a=r.Position.Unit local w=m.HumanoidRootPart.Position-r.Position w=(w-a*w:Dot(a)) if w.Magnitude>.5 then w=w.Unit workspace.CurrentCamera.CFrame=CFrame.lookAt(r.Position-w*12+a*4,r.Position+w*6,a) end _G.meta=string.format("%s %d/%d a %d",m.Name,m.Humanoid.Health,m.Humanoid.MaxHealth,d) else _G.meta="nadie" end end) return ""''')
for lugar in D:
    este,norte=lugar[1].split(","); quien=lugar[2]
    g.sv(f'''local K=game.ReplicatedStorage.Compartido local E=require(K.Esfera) local P=require(K.Planeta) local Z=require(K.Zonas) local J=game.Players:GetPlayers()[1] local T=require(game.ServerScriptService.Servidor.Territorios) local alto=T["{lugar[0]}"].Alto or 60 local q=P.Punto("{lugar[0]}",{este},{norte}) q=Z.Suelo(q+E.Arriba(q)*alto,alto+110) pcall(J.RequestStreamAroundAsync,J,q,8) local p=(E.Marco(q)*CFrame.new(0,0,{desde})).Position p=Z.Suelo(p+E.Arriba(p)*20,60) or p J.Character:PivotTo(E.Marco(p+E.Arriba(p)*3.4,q-p)) J.Character.Humanoid.MaxHealth={vida} J.Character.Humanoid.Health={vida} return ""''',40)
    for _ in range(12):
        if "nadie" not in g.cl(f'_G.solo="{quien}" task.wait(.1) return tostring(_G.meta)',8): break
        time.sleep(.3)
    g.cl('_G.log={} _G.t0=os.clock() _G.pega,_G.rec=0,0 return ""'); g.teclas(('d','W')); g.raton(('m',300,150),('d',)); ini=time.time(); H=[]
    while time.time()-ini<seg:
        time.sleep(1); x=g.cl('local c=game.Players.LocalPlayer.Character return tostring(_G.meta).."|"..math.floor(c and c:FindFirstChild("Humanoid") and c.Humanoid.Health or 0)',8); H.append(x)
        if "nadie" in x or x.endswith("|0"): break
    g.raton(('u',)); g.teclas(('u','W')); d=time.time()-ini
    print(f"{lugar[0]} {quien or 'campamento'} {lugar[1]}: {d:.0f} s |",g.cl(f'return string.format("hace %.0f (%.1f/s), recibe %.0f (%.1f/s)",_G.pega,_G.pega/{d:.1f},_G.rec,_G.rec/{d:.1f}).." | "..table.concat(_G.log,", ").." | queda "..tostring(_G.meta)'),flush=True)
    if H and H[-1].endswith("|0"): time.sleep(6)
print(avisos(g)); print(round(time.time()-t,1)); r.cerrar()
