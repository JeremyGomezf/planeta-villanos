-- A qué distancia queda el suelo bajo cada modelo (en orden). Sirve en plano y en redondo.
local REDONDO=@R local p=RaycastParams.new() p.IgnoreWater=true p.FilterType=Enum.RaycastFilterType.Include p.FilterDescendantsInstances={workspace.Terrain}
local function mide(x) local cf=if x:IsA("Model") then x:GetPivot() else x.CFrame local c,s if x:IsA("Model") then c,s=x:GetBoundingBox() else c,s=x.CFrame,x.Size end
	local up=if REDONDO then cf.Position.Unit else Vector3.yAxis local alto=math.abs(c.RightVector:Dot(up))*s.X/2+math.abs(c.UpVector:Dot(up))*s.Y/2+math.abs(c.LookVector:Dot(up))*s.Z/2
	local cima=(c.Position-cf.Position):Dot(up)+alto local base=cima-alto*2 local f=workspace:Raycast(cf.Position+up*(cima+2),-up*(cima-base+30),p)
	return if f then string.format("%.2f",cima+2-f.Distance) else "x" end
local o={} for _,l in workspace.Planeta:GetChildren() do local q={} for _,c in l:GetChildren() do if c.Name=="Edificios" then for _,e in c:GetChildren() do table.insert(q,mide(e)) end else table.insert(q,mide(c)) end end table.insert(o,l.Name..":"..table.concat(q,",")) end
local q={} for _,c in workspace.Mapa:GetChildren() do if c:IsA("Folder") then for _,e in c:GetChildren() do table.insert(q,mide(e)) end end end table.insert(o,"Mapa:"..table.concat(q,",")) return table.concat(o,"\n")
