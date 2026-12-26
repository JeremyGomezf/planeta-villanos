"""En la partida en curso: aparece en cada punto de las tierras dadas y mira que quede de pie. pisa.py tierra|tierra"""
import sys; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]
print(g.lua('''local P=require(game.ReplicatedStorage.Compartido.Planeta) local J=game.Players:GetPlayers()[1] local o={} local n={'''+",".join(f'["{t}"]=true' for t in sys.argv[1].split("|"))+'''}
for _,s in workspace.Planeta.Apariciones:GetChildren() do local t=P.En(s.Position) if n[t.Nombre] then pcall(J.RequestStreamAroundAsync,J,s.Position,5) local c=J.Character c:PivotTo(CFrame.new(s.Position+Vector3.new(0,4,0))) task.wait(1.6) local R=c.HumanoidRootPart
 local q=RaycastParams.new() q.FilterDescendantsInstances={c} local cerca=#workspace:GetPartBoundsInBox(CFrame.new(R.Position),Vector3.new(6,5,6),(function() local v=OverlapParams.new() v.FilterDescendantsInstances={c,s} return v end)())
 table.insert(o,string.format("%s: de pie=%s, cae %.1f, vida %d, cosas pegadas %d",t.Nombre,tostring(c.Humanoid.FloorMaterial~=Enum.Material.Air),s.Position.Y+3-R.Position.Y,c.Humanoid.Health,cerca)) end end return table.concat(o,"\\n")''',"Server"))
r.cerrar()
