-- Arma una plantilla por clave en ServerStorage.Modelos: sin scripts, anclada, con la base del tronco (o el centro de la huella) como pivote.
local PAQ,NOM,Q=@@ local function calma(p) if not p:IsA("BasePart") then return 0 end local rgb=Color3.fromRGB
 if p.Material==Enum.Material.Neon or p.Material==Enum.Material.ForceField then if p.Name:find("Street_Light") then p.Color=rgb(255,240,214) return 0 end
  p.Material=Enum.Material.SmoothPlastic p.Color=if p.Name:find("garage_roof") then rgb(196,200,200) elseif p.Name:find("VineLight") or p.Name:find("lamp") or p.Name:find("light") then rgb(232,220,196) else rgb(150,150,148) return 1 end
 local T={["3890a2"]=rgb(98,122,124),["e29b40"]=rgb(172,130,92),["ffaa00"]=rgb(150,118,70),["3737a5"]=rgb(92,94,98),["3b76b1"]=rgb(120,126,130)} local c=T[p.Color:ToHex()] if c then p.Color=c return 1 end return 0 end
local VUELTA=@V local PARED=@P
local SS=game:GetService("ServerStorage") local caja=SS:FindFirstChild("Modelos") or Instance.new("Folder") caja.Name="Modelos" caja.Parent=SS
local paquete=game:GetService("InsertService"):LoadAsset(PAQ) local todos=paquete:GetDescendants() local o={}
local function busca(n) local mejor,nota for _,d in todos do if (d:IsA("Model") or d:IsA("BasePart")) and (d.Name==n or d.Name:sub(-#n-1)=="_"..n or d.Name:sub(-#n-1)=="/"..n) then local q=(if d.Name==n then 0 else #d.Name)-#d:GetDescendants()/1e4 if not nota or q<nota then mejor,nota=d,q end end end return mejor end
local function caras(m) local cf,s=m:GetBoundingBox() return cf,s end
for k,v in Q do local clase,hun,tr,nombres,ex,ez=v[1],v[2],v[3],v[4],v[5],v[6] local giro=CFrame.identity local ext
 local viejo=caja:FindFirstChild(k) if viejo then viejo:Destroy() end
 local m=Instance.new("Model") m.Name=k local alto=0 local falta=false
 for n,nom in nombres do local d=busca(nom) if not d then falta=true table.insert(o,k.." FALTA "..nom) break end
  local c=d:Clone() if c:IsA("BasePart") then local e=Instance.new("Model") c.Parent=e c=e end
  if clase=="E" and #nombres==1 then ext=if d:IsA("Model") then d:GetExtentsSize() else nil local R=d:GetPivot().Rotation if R.UpVector.Y>.99 then giro=R end end c.PrimaryPart=nil c.WorldPivot=CFrame.identity
  for _,p in c:GetDescendants() do if p:IsA("LuaSourceContainer") or p:IsA("ParticleEmitter") or p:IsA("Sound") or p:IsA("Constraint") or p:IsA("JointInstance") or p:IsA("Script") or p:IsA("BillboardGui") or p:IsA("SurfaceGui") or p:IsA("Light") then p:Destroy() end end
  for _,p in c:GetDescendants() do calma(p) end
  if #nombres>1 then local cf,s=caras(c) c.WorldPivot=CFrame.new(cf.Position-Vector3.new(0,s.Y/2,0)) c:PivotTo(CFrame.new(0,alto,0)) alto+=s.Y-.05 end
  for _,p in c:GetChildren() do p.Parent=m end end
 if not falta then
  local n=0 for _,p in m:GetDescendants() do if p:IsA("BasePart") then n+=1 p.Anchored=true p.CanTouch=false if p:IsA("MeshPart") then pcall(function() p.RenderFidelity=Enum.RenderFidelity.Automatic end) end end end
  local cf,s=caras(m) local dx,dz=0,0 local radio=0
  if ex then dx,dz=ex,ez elseif clase=="A" then -- centro del tronco: rayos a lo ancho cerca del suelo
   local prueba=m:Clone() for _,p in prueba:GetDescendants() do if p:IsA("BasePart") then p.CanCollide=true p.CanQuery=true if p:IsA("MeshPart") then pcall(function() p.CollisionFidelity=Enum.CollisionFidelity.PreciseConvexDecomposition end) end end end
   prueba.WorldPivot=CFrame.new(cf.Position-Vector3.new(0,s.Y/2,0)) prueba:PivotTo(CFrame.new(0,900,0)) prueba.Parent=workspace task.wait(.05)
   local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={prueba}
   local sx,sz,sw=0,0,0 for _,f in {.03,.05,.07} do for i=0,60 do local z=-s.Z/2+s.Z*i/60 local y=900+s.Y*f local a=workspace:Raycast(Vector3.new(-s.X/2-2,y,z),Vector3.new(s.X+4,0,0),rp) local b=workspace:Raycast(Vector3.new(s.X/2+2,y,z),Vector3.new(-s.X-4,0,0),rp)
    if a and b then local w=math.max(b.Position.X-a.Position.X,.05) sx+=(a.Position.X+b.Position.X)/2*w sz+=z*w sw+=w end end end
   if sw>0 then dx,dz=sx/sw,sz/sw radio=math.sqrt(sw/3*(s.Z/60)/math.pi) end prueba:Destroy() end
  m.WorldPivot=CFrame.new(cf.Position+Vector3.new(dx,-s.Y/2,dz))*giro m:PivotTo(CFrame.identity) if giro~=CFrame.identity then m.WorldPivot=CFrame.identity local c2,s2=m:GetBoundingBox() s=s2 m.WorldPivot=CFrame.new(c2.Position-Vector3.new(0,s.Y/2,0)) m:PivotTo(CFrame.identity) end
  if ext and math.abs(s.X-ext.X)>1 and math.abs(s.X-ext.Z)<1 then m.WorldPivot=CFrame.Angles(0,math.pi/2,0) m:PivotTo(CFrame.identity) s=Vector3.new(s.Z,s.Y,s.X) end
  if VUELTA[k] then m.WorldPivot=CFrame.Angles(0,math.pi,0) m:PivotTo(CFrame.identity) end
  if PARED[k] then local q=m:Clone() for _,p in q:GetDescendants() do if p:IsA("BasePart") then p.CanCollide=true p.CanQuery=true if p:IsA("MeshPart") then pcall(function() p.CollisionFidelity=Enum.CollisionFidelity.PreciseConvexDecomposition end) end end end q:PivotTo(CFrame.new(0,900,0)) q.Parent=workspace task.wait(.1)
   local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={q}
   for _,d in PARED[k] do for _,dir in {Vector3.xAxis,-Vector3.xAxis,-Vector3.zAxis} do local ancho,largo=s.X,s.Z if dir.X~=0 then ancho,largo=s.Z,s.X end local lado=Vector3.new(-dir.Z,0,dir.X) local pl={}
    for a=0,48 do for b=0,20 do local u,y=-ancho/2+ancho*a/48,d[5]+(d[6]-d[5])*b/20 local h=workspace:Raycast(Vector3.new(0,900+y,0)+dir*(largo/2+3)+lado*u,-dir*(largo/2+3),rp) if h then local c=math.round(h.Distance*3)/3 local z=pl[c] or {0,1e9,-1e9,1e9,-1e9,0} pl[c]=z z[1]+=1 z[2]=math.min(z[2],u) z[3]=math.max(z[3],u) z[4]=math.min(z[4],y) z[5]=math.max(z[5],y) z[6]+=h.Distance end end end
    local mejor for _,z in pl do if not mejor or z[1]>mejor[1] then mejor=z end end
    if mejor and mejor[1]>150 then local z=mejor local p=Instance.new("Part") p.Name="Medianera" p.Anchored=true p.CanTouch=false p.Material=Enum.Material[d[1]] p.Color=Color3.fromRGB(d[2],d[3],d[4]) p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth local g=z[3]-z[2]+ancho/60 p.Size=if dir.X~=0 then Vector3.new(.3,z[5]-z[4]+.4,g) else Vector3.new(g,z[5]-z[4]+.4,.3) p.CFrame=CFrame.new(dir*(largo/2+3-z[6]/z[1]+.03)+lado*(z[2]+z[3])/2+Vector3.new(0,(z[4]+z[5])/2,0)) p.Parent=m n+=1 end end end q:Destroy() end
  m:SetAttribute("Clase",clase) m:SetAttribute("Hundido",hun) m:SetAttribute("Tronco",tr) m:SetAttribute("Tam",s) m:SetAttribute("Partes",n) m.Parent=caja
  table.insert(o,string.format("%s %dp %.0fx%.0fx%.0f%s",k,n,s.X,s.Y,s.Z,clase=="A" and string.format(" tronco %.1f,%.1f r%.1f (%.1f)",dx,dz,radio,tr) or "")) end end
paquete:Destroy() table.sort(o) return table.concat(o," ; ")
