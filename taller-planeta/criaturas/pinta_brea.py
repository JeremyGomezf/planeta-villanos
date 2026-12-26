"""Repinta en Studio la textura de los de brea: negro con grietas ámbar. La sube a la cuenta y rearma el personaje.
Uso: pinta_brea.py Nombre[=cubre] …   cubre: de 0 a 1, cuánta brea tiene encima; 1 es todo él
y arde lo que era rojo; 2, todo él y arde lo que era blanco."""
import sys
import huesos
from uno import *
LUZ = """local A=game:GetService("AssetService") local e=A:CreateEditableMeshAsync(Content.fromUri("%(mesh)s")) local im=A:CreateEditableImageAsync(Content.fromUri("%(tex)s"))
local W,H=im.Size.X,im.Size.Y local b=im:ReadPixelsBuffer(Vector2.zero,im.Size) local hecho=buffer.create(W*H) local cubre=%(cubre)s local n3=math.noise local n=0
local S=e:GetSize() local E=6/S.Y
for _,f in e:GetFaces() do local v,u=e:GetFaceVertices(f),e:GetFaceUVs(f) local p1,p2,p3=e:GetPosition(v[1])*E,e:GetPosition(v[2])*E,e:GetPosition(v[3])*E local a,c,d=e:GetUV(u[1]),e:GetUV(u[2]),e:GetUV(u[3])
 local x1,y1,x2,y2,x3,y3=a.X*W,a.Y*H,c.X*W,c.Y*H,d.X*W,d.Y*H local ar=(x2-x1)*(y3-y1)-(x3-x1)*(y2-y1)
 if math.abs(ar)>1e-6 then for y=math.max(math.floor(math.min(y1,y2,y3))-1,0),math.min(math.ceil(math.max(y1,y2,y3))+1,H-1) do for x=math.max(math.floor(math.min(x1,x2,x3))-1,0),math.min(math.ceil(math.max(x1,x2,x3))+1,W-1) do
  local px,py=x+.5,y+.5 local w2=((px-x1)*(y3-y1)-(x3-x1)*(py-y1))/ar local w3=((x2-x1)*(py-y1)-(px-x1)*(y2-y1))/ar local w1=1-w2-w3 local m=2/math.sqrt(math.abs(ar))
  if w1>-m and w2>-m and w3>-m then local k=y*W+x local dentro=w1>=0 and w2>=0 and w3>=0 if dentro or buffer.readu8(hecho,k)==0 then if not (not dentro and buffer.readu8(hecho,k)>0) then
   local P=p1*w1+p2*w2+p3*w3 local o=k*4 local listo=buffer.readu8(hecho,k)>0 if not listo then buffer.writeu8(hecho,k,1) n+=1
   local r,g,bl=buffer.readu8(b,o),buffer.readu8(b,o+1),buffer.readu8(b,o+2) local luz=(r*.3+g*.55+bl*.15)/255
   local mancha=n3(P.X*.55+7,P.Y*.45,P.Z*.55)+.5*n3(P.X*1.7,P.Y*1.2+3,P.Z*1.7)+(P.X<0 and .25 or -.25)
   local brea=cubre>=1 and 1 or math.clamp((mancha-(.62-cubre*1.1))*9,0,1)
   local v1=math.abs(n3(P.X*.95+20,P.Y*.8,P.Z*.95)) local v2=math.abs(n3(P.X*2.1,P.Y*1.9+9,P.Z*2.1)) local raya=math.min(v1*1.0,v2*1.5) local zona=math.clamp(n3(P.X*.5,P.Y*.5+31,P.Z*.5)*4+.35,0,1)
   local arde=math.clamp(1-raya/.045,0,1)*zona if cubre==1 and r>150 and r>g*1.35 and r>bl*1.5 then arde=math.max(arde,.85) elseif cubre>1 and luz>.62 and r>200 then arde=1 end
   local br=9+luz*30 local tr,tg,tb=br*1.02,br*.98,br*1.12 local halo=math.clamp(1-raya/.13,0,1)*zona*.35
   tr+=(255-tr)*arde+120*halo*(1-arde) tg+=(158-tg)*arde+48*halo*(1-arde) tb+=(38-tb)*arde
   local filo=cubre<1 and math.clamp(1-math.abs(brea-.5)*2.2,0,1) or 0
   buffer.writeu8(b,o,math.clamp((r+(tr-r)*brea)*(1-filo*.5),0,255)) buffer.writeu8(b,o+1,math.clamp((g+(tg-g)*brea)*(1-filo*.5),0,255)) buffer.writeu8(b,o+2,math.clamp((bl+(tb-bl)*brea)*(1-filo*.5),0,255)) end end end end end end end end
im:WritePixelsBuffer(Vector2.zero,im.Size,b)
local ok,res,id=pcall(function() return A:CreateAssetAsync(im,Enum.AssetType.Image,{Name="%(n)s textura",Description="Godia Prueba",CreatorId=%(dueno)d,CreatorType=Enum.AssetCreatorType.User}) end)
return W.."x"..H.." "..n.." "..tostring(ok).." "..tostring(res).." "..tostring(id)"""
if __name__ == "__main__":
    import mallas
    r, w = abrir(1); g = w["E"]
    for a in sys.argv[1:]:
        n, cu = (a.split("=") + ["1"])[:2]; _, _, mesh, tex = mallas.lee(n)
        t = time.time(); x = huesos._lua(g, LUZ % dict(mesh=mesh, tex=tex, cubre=cu, n=n, dueno=huesos.DUENO), 90); print(n, x, round(time.time() - t, 1), "s")
        if "Success" in x:
            d = huesos.lista()[n]; d["textura"] = "rbxassetid://" + x.split()[-1]; huesos.guarda(n, **d); print(huesos.coloca(g, n, d["malla"], d["textura"], d["huesos"], d["medidas"]))
    r.cerrar()
