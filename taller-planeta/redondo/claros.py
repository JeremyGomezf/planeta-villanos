"""Revisa los puntos de aparición de la bola y mueve los malos (en un risco, bajo el agua, enterrados o muy inclinados) al sitio llano más cercano."""
CLAROS='''local MUEVE=@M local R=1561
local L={} for _,o in workspace.Planeta.Apariciones:GetChildren() do if o:IsA("SpawnLocation") then table.insert(L,o) end end
local p=RaycastParams.new() p.IgnoreWater=false p.FilterType=Enum.RaycastFilterType.Exclude p.FilterDescendantsInstances=L
local T=workspace.Terrain
local function suelo(u,alt,arr,aba) return workspace:Raycast(u*(R+alt+arr),u*-(arr+aba),p) end
-- nota de un sitio: 0 es perfecto; nil si no sirve
local function nota(u,alt)
	local f=suelo(u,alt,6,14) if not f or f.Instance~=T or f.Material==Enum.Material.Water then return nil end
	local h=f.Position.Magnitude-R local n=f.Normal:Dot(u) if n<.93 then return nil end
	local techo=workspace:Raycast(u*(R+h+.5),u*14,p) if techo then return nil end
	local e=u:Cross(if math.abs(u.Y)>.9 then Vector3.xAxis else Vector3.yAxis).Unit local peor=0
	for i=0,7 do local w=CFrame.fromAxisAngle(u,i*math.pi/4):VectorToWorldSpace(e)
		for _,d in {3.5,8} do local q=(u*(R+h)+w*d).Unit local g=suelo(q,h,d+3,d*.6+3) if not g or g.Material==Enum.Material.Water then return nil end
			local dif=math.abs(g.Position.Magnitude-R-h) if dif>d*.36+.4 then return nil end peor=math.max(peor,dif/d)
			if workspace:Raycast(u*(R+h+3),(q*(R+h+3))-u*(R+h+3),p) then return nil end end end
	return peor,h,f.Position
end
local o={} local malos=0
for k,m in L do local u=m.Position.Unit local alt=m.Position.Magnitude-R local n,h=nota(u,alt)
	if n and math.abs(h+.5-alt)<.6 then continue end
	malos+=1 local cielo=not workspace:Raycast(u*(R+alt+7),u*150,p) local e=u:Cross(if math.abs(u.Y)>.9 then Vector3.xAxis else Vector3.yAxis).Unit local mejor
	for r=0,160,5 do if mejor and r>mejor.r+20 then break end for i=0,(if r==0 then 0 else 23) do local w=CFrame.fromAxisAngle(u,i*math.pi/12):VectorToWorldSpace(e) local q=(m.Position+w*r).Unit
		for _,da in {0,-12,12,-26,26,-45,45,-70} do local a,hh,pos=nota(q,alt+da) if a and cielo and workspace:Raycast(pos+q,q*150,p) then a=nil end if a then local c=r+math.abs(da)*.5+a*30 if not mejor or c<mejor.c then mejor={c=c,r=r,h=hh,pos=pos,a=a} end end end end end
	if mejor then local nu=mejor.pos.Unit local mira=m.CFrame.LookVector mira=(mira-nu*mira:Dot(nu)) if MUEVE then m.CFrame=CFrame.lookAt(nu*(R+mejor.h+.5),nu*(R+mejor.h+.5)+mira.Unit,nu) end
		table.insert(o,string.format("%d (alt %.1f, %s) -> a %.0f studs, alt %.1f, desnivel %.2f%s",k,alt,if n then string.format("suelo %.1f",h) else "malo",(nu*R-u*R).Magnitude,mejor.h+.5,mejor.a,if cielo then "" else ", bajo techo"))
	else table.insert(o,string.format("%d (alt %.1f) SIN SITIO CERCA",k,alt)) end end
return #L.." puntos, "..malos.." malos\\n"..table.concat(o,"\\n")'''
def claros(g,lua,mueve=True): return lua(g,CLAROS.replace("@M","true" if mueve else "false"),"Edit",60)
