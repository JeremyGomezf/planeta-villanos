-- Planta una tierra: cada cosa se apoya en el terreno que hay de verdad.
local LUGAR,COSAS,PAL,TINTE,PIEL,NUEVO=@@
local caja=game:GetService("ServerStorage").Modelos
local raiz=workspace:FindFirstChild("Planeta") or Instance.new("Folder") raiz.Name="Planeta"
local dentro=raiz:FindFirstChild(LUGAR) if NUEVO and dentro then dentro:Destroy() dentro=nil end
if not dentro then dentro=Instance.new("Folder") dentro.Name=LUGAR end
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} rp.IgnoreWater=true
local azar=Random.new(#COSAS) local Y=Vector3.yAxis local sin=0
local function suelo(x,z,y,alto) local h=workspace:Raycast(Vector3.new(x,y+alto,z),Vector3.new(0,-alto*2-14,0),rp) if h then return h.Position.Y,h.Normal,true end return y,Y,false end
local function gira(N) local eje=Y:Cross(N) return if eje.Magnitude>1e-3 then CFrame.fromAxisAngle(eje.Unit,math.acos(math.clamp(N.Y,-1,1))) else CFrame.identity end
local hechos={}
local function plantilla(k,c) local id=k..":"..c if hechos[id] then return hechos[id] end
 local m=caja[k]:Clone() local clase=m:GetAttribute("Clase") local col,tin,piel=PAL[c],TINTE[k],PIEL[k]
 for _,p in m:GetDescendants() do if p:IsA("BasePart") then local sa=p:FindFirstChildOfClass("SurfaceAppearance") local hoja=sa and sa.AlphaMode==Enum.AlphaMode.Transparency
  if col and col[1]=="Auto" then if p:IsA("MeshPart") and not sa then local a=Instance.new("SurfaceAppearance") a.ColorMap=p.TextureID a.Color=Color3.fromRGB(col[2],col[3],col[4]) a.Parent=p end
  elseif col then local C=Color3.fromRGB(col[2],col[3],col[4]) if hoja then local x=math.max(C.R,C.G,C.B) sa.Color=Color3.new(C.R/x,C.G/x,C.B/x) else if sa then sa:Destroy() end if p:IsA("MeshPart") then p.TextureID="" end p.Material=Enum.Material[col[1]] p.Color=C end
  elseif piel then if sa then sa:Destroy() end if p:IsA("MeshPart") then p.TextureID="" end p.Material=Enum.Material[piel[1]] p.Color=Color3.fromRGB(piel[2],piel[3],piel[4])
  elseif tin and sa then sa.Color=Color3.new(tin[1],tin[2],tin[3]) end
  local solido=clase=="R" or clase=="T" or clase=="Z" or clase=="C" or clase=="V" if clase=="E" then local s=p.Size solido=math.max(s.X,s.Y,s.Z)>5 and s.X*s.Y*s.Z>8 end
  p.CanCollide=solido p.CanQuery=solido p.CanTouch=false p.CastShadow=not(clase=="P" or clase=="F" or (clase=="E" and not solido)) end end
 hechos[id]=m return m end
local n,partes=0,0 local edificios
for _,o in COSAS do local k,x,y0,z,e,giro,s0,rx,rz,c,cueva,fijo=table.unpack(o) local base=plantilla(k,c) local m=base:Clone() if e~=1 then m:ScaleTo(e) end
 local clase,hun,tr=m:GetAttribute("Clase"),m:GetAttribute("Hundido")*e,m:GetAttribute("Tronco")*e local s=m:GetAttribute("Tam")*e local g=math.rad(giro) local G=CFrame.Angles(0,g,0) local ux,uz=G.RightVector,-G.LookVector
 for a in m:GetAttributes() do m:SetAttribute(a,nil) end
 local cimiento local r=math.min(math.max(s.X,s.Z)*.4,40) local alto=if cueva==1 then 6 else 10+r*1.1 local cf
 if rx==180 then -- cuelga de abajo de una losa
  local h=workspace:Raycast(Vector3.new(x,y0-14,z),Vector3.new(0,40,0),rp) local y=if h then h.Position.Y else y0 cf=CFrame.new(x,y+hun,z)*CFrame.Angles(math.pi,g,0)
 elseif clase=="F" then cf=CFrame.new(x,.04+azar:NextNumber(0,.05),z)*G
 else local y,N,hay=suelo(x,z,y0,alto) if not hay or math.abs(y-y0)>math.max(8,r) then sin+=1 if not hay then m:Destroy() continue end y,N=y0,Y end
  if clase=="A" then local bajo=y local q=math.max(tr,.5) for i=0,5 do bajo=math.min(bajo,math.max((suelo(x+math.cos(i)*q,z+math.sin(i)*q,y,alto)),y-q*1.6)) end
   if rx==0 and rz==0 then rx,rz=azar:NextNumber(-3,3),azar:NextNumber(-3,3) end cf=CFrame.new(x,bajo-hun-s0,z)*CFrame.Angles(math.rad(rx),g,math.rad(rz))
  elseif clase=="P" then cf=CFrame.new(x,y-hun-s0,z)*gira(N)*G
  elseif clase=="R" then local bajo=y for i=0,5 do bajo=math.min(bajo,math.max((suelo(x+math.cos(i)*s.X*.3,z+math.sin(i)*s.Z*.3,y,alto)),y-r)) end
   cf=CFrame.new(x,(bajo+y)/2-hun-s0,z)*gira(N:Lerp(Y,.45).Unit)*G*CFrame.Angles(math.rad(rx),0,math.rad(rz))
  elseif clase=="T" or clase=="Z" then local L=(if clase=="T" then s.X else s.Z)*.38 local u=if clase=="T" then ux else uz local a,b=(suelo(x-u.X*L,z-u.Z*L,y,alto)),(suelo(x+u.X*L,z+u.Z*L,y,alto)) a,b=math.clamp(a,y-L,y+L),math.clamp(b,y-L,y+L) local t=math.atan2(b-a,L*2)
   cf=CFrame.new(x,math.max((a+b)/2,y-1.5*e)-hun-s0,z)*G*(if clase=="T" then CFrame.Angles(0,0,t) else CFrame.Angles(-t,0,0))*CFrame.Angles(math.rad(rx),0,math.rad(rz))
  elseif clase=="V" then local lx,lz=s.X*.42,s.Z*.42 local h={} for i,q in {{1,0},{-1,0},{0,1},{0,-1}} do local v=(suelo(x+ux.X*lx*q[1]+uz.X*lz*q[2],z+ux.Z*lx*q[1]+uz.Z*lz*q[2],y,alto)) h[i]=math.clamp(v,y-math.max(lx,lz),y+math.max(lx,lz)) end
   cf=CFrame.new(x,(h[1]+h[2]+h[3]+h[4])/4-hun-s0,z)*G*CFrame.Angles(-math.atan2(h[3]-h[4],lz*2),0,math.atan2(h[1]-h[2],lx*2))*CFrame.Angles(math.rad(rx),0,math.rad(rz))
  elseif clase=="C" then local bajo=y for _,q in {{1,1},{-1,1},{1,-1},{-1,-1}} do bajo=math.min(bajo,(suelo(x+(ux.X*s.X*q[1]+uz.X*s.Z*q[2])*.4,z+(ux.Z*s.X*q[1]+uz.Z*s.Z*q[2])*.4,y,alto))) end
   cf=CFrame.new(x,math.max(bajo,y-math.max(3,s.Y*.22))-hun-s0,z)*G*CFrame.Angles(math.rad(rx),0,math.rad(rz))
  else -- edificio: la altura del medio del lote y un cimiento si el terreno baja
   local h={} for a=-2,2 do for b=-2,2 do table.insert(h,(suelo(x+(ux.X*s.X*a+uz.X*s.Z*b)*.23,z+(ux.Z*s.X*a+uz.Z*s.Z*b)*.23,y,if cueva==1 then 8 else 30))) end end table.sort(h) local piso=if fijo==2 then y0 else math.clamp(h[17],y0-10,y0+10)
   cf=CFrame.new(x,piso-.25-s0,z)*G*CFrame.Angles(math.rad(rx),0,math.rad(rz)) local baja=piso-math.max(h[1],piso-26)
   if baja>.7 and rx==0 and rz==0 then local p=Instance.new("Part") p.Name="Cimiento" p.Anchored=true p.Size=Vector3.new(s.X*.97,baja+1.5,s.Z*.97) p.CFrame=CFrame.new(x,piso-.3-(baja+1.5)/2,z)*G p.Material=Enum.Material.Concrete p.Color=Color3.fromRGB(118,112,102) p.CanTouch=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth cimiento=p partes+=1 end end end
 if not cf then m:Destroy() continue end
 m:PivotTo(cf) if cimiento then cimiento.Parent=m end
 if clase=="A" and tr>.15 and rx~=180 then local p=Instance.new("Part") p.Name="Choque" p.Shape=Enum.PartType.Cylinder local a=math.min(s.Y*.45,26*math.max(1,e)) p.Size=Vector3.new(a,tr*2,tr*2) p.CFrame=cf*CFrame.new(0,a/2,0)*CFrame.Angles(0,0,math.pi/2) p.Transparency=1 p.Anchored=true p.CanTouch=false p.CastShadow=false p.Material=Enum.Material.Wood p.Parent=m partes+=1 end
 if clase=="E" then if not edificios then edificios=dentro:FindFirstChild("Edificios") or Instance.new("Model") edificios.Name="Edificios" edificios.LevelOfDetail=Enum.ModelLevelOfDetail.SLIM edificios.Parent=dentro end m.Parent=edificios else m.Parent=dentro end
 for _,p in m:GetDescendants() do if p:IsA("BasePart") then partes+=1 end end n+=1 if n%30==0 then task.wait() end end
for _,m in hechos do m:Destroy() end dentro.Parent=raiz raiz.Parent=workspace
return string.format("%d cosas %d partes %d sin suelo",n,partes,sin)
