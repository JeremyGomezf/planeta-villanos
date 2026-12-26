"""Sube a pie a la cima de El Núcleo desde sus dos puntos de aparición más altos, como lo haría alguien: caminando hacia ella y saltando cuando algo lo frena.
Uso: sube_cima.py [segundos=25]"""
import sys; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
seg=float(next((a[9:] for a in sys.argv[1:] if a.startswith("segundos=")),25)); r,g=juega(); t=time.time(); L=[]
en_servidor(g,'''local K=game.ReplicatedStorage.Compartido local E=require(K.Esfera) local Z=require(K.Zonas) local PL=require(K.Planeta) local J=game.Players:GetPlayers()[1]
workspace:GetAttributeChangedSignal("Haz"):Connect(function() local x=workspace:GetAttribute("Haz"):split(":") local q=PL.Punto("El Núcleo",tonumber(x[1]),tonumber(x[2])) pcall(J.RequestStreamAroundAsync,J,q,8) local s=Z.Suelo(q+E.Arriba(q)*tonumber(x[3]),200) J.Character:PivotTo(E.Marco(s+E.Arriba(s)*3.2)) end) task.wait(200)''')
g.cl('''local P=game.Players.LocalPlayer local PL=require(game.ReplicatedStorage.Compartido.Planeta) local c0=PL.Punto("El Núcleo",-8,-2) local s=game:GetService("RunService") pcall(s.UnbindFromRenderStep,s,"cine") s:BindToRenderStep("cine",Enum.RenderPriority.Last.Value,function() local r=P.Character and P.Character:FindFirstChild("HumanoidRootPart") if r then local a=r.Position.Unit local w=c0-r.Position w=w-a*w:Dot(a) if w.Magnitude>.5 then w=w.Unit workspace.CurrentCamera.CFrame=CFrame.lookAt(r.Position-w*14+a*7,r.Position+w*6,a) end end end)
_G.donde=function() local p=P.Character:GetPivot().Position local u=p.Unit local w=c0-p return p.X,-p.Z,p.Magnitude-1564,(w-u*w:Dot(u)).Magnitude end return ""''')
for n,(e,s,h) in enumerate(((61,0,150),(-75,-32,120))):
    g.sv(f'workspace:SetAttribute("Haz","{e}:{s}:{h}:{n}") return ""'); time.sleep(1.8); g.cl('''_G.cima=nil _G.ruta={} task.spawn(function() local t0=os.clock() while os.clock()-t0<60 do local x,y,z,f=_G.donde() table.insert(_G.ruta,string.format("%.0f,%.0f alt %.0f",x,y,z)) if f<9 then _G.cima=os.clock()-t0 break end task.wait(1) end end) return ""''')
    foto(g,f"su{n}a"); L.append((f"su{n}a",f"desde {e},{s}")); g.teclas(('d','W')); T0=time.time()
    while time.time()-T0<seg and g.cl('return tostring(_G.cima)')=="nil": g.teclas(('w',260),('d','Space'),('w',90),('u','Space'),('w',260),('d','Space'),('w',90),('u','Space'))
    g.teclas(('u','W')); foto(g,f"su{n}b"); c=g.cl('return _G.cima and string.format("llega a la cima en %.0f s",_G.cima) or "NO LLEGA"'); L.append((f"su{n}b",c)); print(f"desde {e},{s}:",c,"|",g.cl('return table.concat(_G.ruta," | ")')[:700])
sin_cine(g); print(avisos(g)); print(round(time.time()-t,1)); r.cerrar(); mosaico("subir",2,L)
