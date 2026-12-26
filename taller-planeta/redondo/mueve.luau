-- Pega a la bola lo que está puesto en el mapa plano. Cada tierra gira con su continente.
local R=1560
local T=@T
local M=@M
local cuerpos={} for i,q in M do cuerpos[i]={x=q[1],z=q[2],m=CFrame.new(0,0,0,q[3],q[4],q[5],q[6],q[7],q[8],q[9],q[10],q[11])} end
local function pasa(cf,b)
	local d=Vector3.new(cf.X-b.x,0,cf.Z-b.z) local ro=d.Magnitude local t=if ro>1e-3 then d/ro else Vector3.xAxis
	return b.m*CFrame.fromAxisAngle(Vector3.yAxis:Cross(t),ro/R)*CFrame.new(0,R+cf.Y,0)*cf.Rotation
end
local n=0
local function mueve(x,b)
	if x:IsA("Model") then x:PivotTo(pasa(x:GetPivot(),b)) n+=1 elseif x:IsA("BasePart") then x.CFrame=pasa(x.CFrame,b) n+=1 end
end
local o={}
for _,l in workspace.Planeta:GetChildren() do
	if l:GetAttribute("Redondo") then continue end
	if l.Name=="Apariciones" then
		-- cada punto va con el continente de la tierra que tiene más cerca
		for _,c in l:GetChildren() do local m,b=1e9,nil for _,q in T do local d=math.sqrt((c.Position.X-q[2])^2+(c.Position.Z-q[3])^2)-q[4] if d<m then m,b=d,q[5] end end mueve(c,cuerpos[b]) end
	else
		local b for _,q in T do if q[1]==l.Name then b=cuerpos[q[5]] end end
		if not b then table.insert(o,"sin tierra: "..l.Name) continue end
		for _,c in l:GetChildren() do if c.Name=="Edificios" then for _,e in c:GetChildren() do mueve(e,b) end else mueve(c,b) end end
	end
	l:SetAttribute("Redondo",true)
end
local Z=workspace:FindFirstChild("Mapa")
if Z and not Z:GetAttribute("Redondo") then local b for _,q in T do if q[6]=="llegada" then b=cuerpos[q[5]] end end
	for _,c in Z:GetChildren() do if c:IsA("Folder") then for _,e in c:GetChildren() do mueve(e,b) end else mueve(c,b) end end Z:SetAttribute("Redondo",true) end
return n.." movidos "..table.concat(o,", ")
