"""Lista los puntos de aparición de unas tierras, o mueve uno: apariciones.py "Tierra" … | apariciones.py "Tierra" este norte nuevo_este nuevo_norte"""
import sys
from uno import *
from huesos import _lua
r, w = abrir(1); g = w["E"]; A = sys.argv[1:]
mueve = len(A) == 5 and A[1].lstrip("-").isdigit()
L = "{" + ",".join('"%s"' % t for t in (A[:1] if mueve else A)) + "}"
print(_lua(g, f'''local K=game.ReplicatedStorage.Compartido:Clone() K.Name="Copia" K.Parent=game.ServerStorage local E=require(K.Esfera) local P=require(K.Planeta) K:Destroy() local Q={L} local o={{}} local M={"{%s,%s,%s,%s}" % tuple(A[1:]) if mueve else "nil"}
local function ras(p,quita) local a=p.Unit local q=RaycastParams.new() q.FilterDescendantsInstances={{quita}} q.IgnoreWater=false q.RespectCanCollide=true local f=workspace:Raycast(a*(E.RADIO+230),a*-420,q) return f end
for _,s in workspace.Planeta.Apariciones:GetDescendants() do if s:IsA("SpawnLocation") then local t=P.En(s.Position).Nombre if table.find(Q,t) then
 local c=P.Punto(t,0,0) local e=(P.Punto(t,1,0)-c).Unit local n=(P.Punto(t,0,1)-c).Unit local d=s.Position local x,y=0,0
 local ang=math.acos(math.clamp(c.Unit:Dot(d.Unit),-1,1)) local v=d-c.Unit*d:Dot(c.Unit) if v.Magnitude>.01 then v=v.Unit x,y=v:Dot(e)*ang*E.RADIO,v:Dot(n)*ang*E.RADIO end
 local f=ras(d,s) o[#o+1]=string.format("%s (%.0f,%.0f) alt %.1f sobre el suelo %.2f %s tamaño %s transp %.1f",t,x,y,d.Magnitude-E.RADIO,f and d.Magnitude-f.Position.Magnitude or -99,f and f.Material.Name or "?",tostring(s.Size),s.Transparency)
 if M and math.abs(x-M[1])<14 and math.abs(y-M[2])<14 then local g0=f and d.Magnitude-f.Position.Magnitude or .5 local z=P.Punto(t,M[3],M[4]) local h=ras(z,s) if h and h.Material~=Enum.Material.Water then
  local u=E.Arriba(h.Position) s.CFrame=E.Marco(h.Position+u*math.clamp(g0,0,1.5),c-h.Position) o[#o+1]=string.format("   -> movida a (%s,%s) alt %.1f %s",M[3],M[4],h.Position.Magnitude-E.RADIO,h.Material.Name) else o[#o+1]="   -> ahí no hay suelo firme" end end end end end return table.concat(o,"\\n")''', 60))
r.cerrar()
