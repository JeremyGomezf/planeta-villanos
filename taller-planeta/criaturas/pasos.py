"""Mide las animaciones de Roblox en una criatura: cuánto duran y a qué velocidad caminan de verdad. Uso: pasos.py Nombre id …"""
import sys
from uno import *
from huesos import _lua
r, w = abrir(1); g = w["E"]; n = sys.argv[1]
print(_lua(g, '''local SS=game:GetService("ServerStorage") local v=workspace:FindFirstChild("Prueba") if v then v:Destroy() end
local m=SS.Criaturas["%s"]:Clone() m.Name="Prueba" m.HumanoidRootPart.Anchored=true m:PivotTo(CFrame.new(0,4000,0)) m.Parent=workspace local an=m.Humanoid.Animator local raiz=m.HumanoidRootPart
local pie,mano=m.Cuerpo:FindFirstChild("RightFoot",true),m.Cuerpo:FindFirstChild("RightHand",true) local L={}
for _,id in {%s} do local A=Instance.new("Animation") A.AnimationId="rbxassetid://"..id local ok,t=pcall(an.LoadAnimation,an,A) if ok then local n=0 while t.Length==0 and n<40 do task.wait(0.05) n+=1 end
 t.Looped=true t:Play(0) local N=48 local dt=t.Length/N local P={} an:StepAnimations(t.Length) for i=1,N do an:StepAnimations(dt) P[i]=raiz.CFrame:PointToObjectSpace(pie.TransformedWorldCFrame.Position) end
 local lo,hi=1e9,-1e9 for _,p in P do lo=math.min(lo,p.Y) hi=math.max(hi,p.Y) end local s,c=0,0 for i=1,N do local a,b=P[i],P[i%%N+1] if a.Y<lo+.25*(hi-lo+.02) and b.Z>a.Z then s+=(b.Z-a.Z)/dt c+=1 end end
 L[#L+1]=string.format("%%s dura %%.2f pie sube %%.2f avanza %%.1f studs/s (%%d) prioridad %%s",id,t.Length,hi-lo,c>0 and s/c or 0,c,t.Priority.Name) t:Stop(0) else L[#L+1]=id.." NO "..tostring(t) end end
m:Destroy() return table.concat(L,"\\n")''' % (n, ",".join(f'"{x}"' for x in sys.argv[2:]))))
r.cerrar()
