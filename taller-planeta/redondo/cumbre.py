"""La cima de El Núcleo, donde se pelea con El Remendón: rebaja la punta del cerro hasta dejar una explanada, la cubre con retazos del suelo
de otras tierras, los cose con hilo dorado y baja al camino los puntos de aparición. Se puede repetir. No guarda.
Uso: cumbre.py [solo=costuras]"""
import sys; sys.path[:0]=["redondo","planeta","ensayo","."]
from ayuda import *
ALTO=157   # a qué altura queda, en studs sobre el nivel del mar
# este, norte, material: cada retazo es lo que queda más cerca de su punto
RETAZOS=[(-34,28,"Sand"),(-4,36,"Snow"),(26,30,"LeafyGrass"),(34,4,"Pavement"),(16,-20,"Mud"),(-12,-24,"Grass"),(-38,-8,"Cobblestone"),(-16,8,"Ice"),(8,10,"CrackedLava")]
LUA='''local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local T=workspace.Terrain local R=E.RADIO local ALTO=%d
local S={} for _,d in {%s} do local q=P.Punto("El Núcleo",d[1],d[2]) S[#S+1]={x=q.X,z=q.Z,m=Enum.Material[d[3]]} end
local function cerca(x,z) local a,b,da,db=nil,nil,1e9,1e9 for _,s in S do local d=(s.x-x)^2+(s.z-z)^2 if d<da then a,b,da,db=s,a,d,da elseif d<db then b,db=s,d end end return a,b,(db-da)/(2*math.sqrt((a.x-b.x)^2+(a.z-b.z)^2)) end
local o={} local L=80 local y0,y1=math.floor((R+132)/4)*4,math.ceil((R+204)/4)*4
if %s then local reg=Region3.new(Vector3.new(-L,y0,-L),Vector3.new(L,y1,L)) local M,O=T:ReadVoxels(reg,4) local n=M.Size local corta,celdas=0,0
for i=1,n.X do for k=1,n.Z do local x,z=-L+(i-.5)*4,-L+(k-.5)*4 if x*x+z*z>76^2 then continue end
 local arriba=0 for j=n.Y,1,-1 do if O[i][j][k]>.05 and M[i][j][k]~=Enum.Material.Water then arriba=y0+(j-1)*4+O[i][j][k]*4 break end end
 local a,b,borde=cerca(x,z) local plano=math.sqrt((R+ALTO)^2-x*x-z*z) if arriba<plano-1.5 then continue end celdas+=1
 local tapa=plano+1.5*(1-math.exp(-borde/5))
 for j=1,n.Y do local y=y0+(j-.5)*4 local lleno=math.clamp((tapa-(y-2))/4,0,1) if O[i][j][k]>lleno then corta+=1 end if arriba>tapa then O[i][j][k]=if y-2>tapa then 0 elseif y+2>tapa then lleno else math.max(O[i][j][k],y>tapa-9 and 1 or 0) end
  if O[i][j][k]==0 then M[i][j][k]=Enum.Material.Air elseif y>tapa-8 then M[i][j][k]=a.m end end end end
T:WriteVoxels(reg,4,M,O) o[#o+1]=celdas.." columnas, "..corta.." trozos quitados"
-- fuera de la explanada no queda nada a su altura: ni agujas ni astillas sueltas
local A=100 local z0=math.floor((R+136)/4)*4 local reg2=Region3.new(Vector3.new(-A,z0,-A),Vector3.new(A,y1,A)) local M2,O2=T:ReadVoxels(reg2,4) local n2=M2.Size local limpia=0
for i=1,n2.X do for k=1,n2.Z do local x,z=-A+(i-.5)*4,-A+(k-.5)*4 if x*x+z*z>61^2 then for j=1,n2.Y do if O2[i][j][k]>0 then limpia+=1 O2[i][j][k]=0 M2[i][j][k]=Enum.Material.Air end end end end end T:WriteVoxels(reg2,4,M2,O2) o[#o+1]=limpia.." astillas" end
local C=workspace.Planeta["El Núcleo"] local v=C:FindFirstChild("Costuras") if v then v:Destroy() end local G=Instance.new("Model") G.Name="Costuras"
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={T} local function suelo(x,z) local h=workspace:Raycast(Vector3.new(x,R+230,z),Vector3.new(0,-220,0),rp) return h and h.Position end
local azar=Random.new(7) local cuantas=0
for i=1,#S do for j=i+1,#S do local a,b=S[i],S[j] local m=Vector3.new((a.x+b.x)/2,0,(a.z+b.z)/2) local w=Vector3.new(b.x-a.x,0,b.z-a.z).Unit local t=Vector3.new(-w.Z,0,w.X)
 for s=-60,60,5 do local p=m+t*(s+azar:NextNumber(-.6,.6)) local u,v2=cerca(p.X,p.Z) if (u==a and v2==b) or (u==b and v2==a) then local g=(w+t*azar:NextNumber(-.28,.28)).Unit local largo=azar:NextNumber(4.4,5.8) local q1,q2=suelo(p.X-g.X*largo/2,p.Z-g.Z*largo/2),suelo(p.X+g.X*largo/2,p.Z+g.Z*largo/2) local q=suelo(p.X,p.Z)
  if q and q1 and q2 and q.Y>R+ALTO-3 and q1.Y>R+ALTO-3 and q2.Y>R+ALTO-3 then local c=(q1+q2)/2 c=Vector3.new(c.X,math.max(c.Y,q.Y)+.12,c.Z) local h=Instance.new("Part") h.Name="Puntada" h.Shape=Enum.PartType.Cylinder h.Size=Vector3.new(largo,.75,.75) h.CFrame=CFrame.lookAt(c,c+(q2-q1)) *CFrame.Angles(0,math.rad(90),0) h.Color=Color3.fromRGB(226,176,74) h.Material=Enum.Material.Metal h.Anchored=true h.CanCollide=false h.CanTouch=false h.CanQuery=false h.Parent=G cuantas+=1 end end end end end
G.Parent=C o[#o+1]=cuantas.." puntadas"
local ex,ez,k=0,0,0 for x=-66,66,3 do for z=-66,66,3 do local q=suelo(x,z) if q and q.Y>R+ALTO-3 then ex+=x ez+=z k+=1 end end end local cen=Vector3.new(ex/k,R+ALTO,ez/k)
local este=P.Punto("El Núcleo",10,0)-P.Punto("El Núcleo",0,0) local norte=P.Punto("El Núcleo",0,10)-P.Punto("El Núcleo",0,0) o[#o+1]=string.format("centro este %%.0f norte %%.0f, área como un círculo de radio %%.0f",cen:Dot(este.Unit),cen:Dot(norte.Unit),math.sqrt(k*9/math.pi))
local ap={} for _,s in workspace.Planeta.Apariciones:GetDescendants() do if s:IsA("SpawnLocation") and P.En(s.Position).Nombre=="El Núcleo" and Vector2.new(s.Position.X,s.Position.Z).Magnitude<110 then ap[#ap+1]=s end end
if #ap==1 then local c=ap[1]:Clone() c.Parent=ap[1].Parent ap[2]=c end
for i,l in {{61,0},{-75,-32}} do local q=P.Punto("El Núcleo",l[1],l[2]) local s=suelo(q.X,q.Z) local a=E.Arriba(s) ap[i].CFrame=E.Marco(s+a*(%s),Vector3.new(0,R,0)-s) o[#o+1]="aparición "..i.." a "..math.floor(E.Altura(s)).." studs" end
return table.concat(o,"; ")'''
if __name__=="__main__":
    r,g=abre(); base=lua(g,'''local E=require(game.ReplicatedStorage.Compartido.Esfera) local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} local o={} for _,s in workspace.Planeta.Apariciones:GetDescendants() do if s:IsA("SpawnLocation") then local a=s.Position.Unit local h=workspace:Raycast(s.Position+a*12,a*-40,rp) if h then o[#o+1]=(s.Position-h.Position):Dot(a) end end end table.sort(o) return string.format("%.2f",o[math.ceil(#o/2)])''')
    print("las apariciones van a",base,"del suelo"); print(lua(g,LUA%(ALTO,",".join('{%d,%d,"%s"}'%x for x in RETAZOS),"false" if "solo=costuras" in sys.argv else "true",base),"Edit",90)); r.cerrar()
