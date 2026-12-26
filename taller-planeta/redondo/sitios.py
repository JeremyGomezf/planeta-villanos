"""Los sitios de todos los campamentos y jefes (src/Servidor/Territorios): suelo, agua, sitio alrededor, pendiente y a cuánto les quedan las
apariciones, los demás campamentos y el jefe. Marca con <<<< lo que hay que mirar. Uso: sitios.py [Tierra]   (solo=1 enseña solo lo marcado)"""
import sys; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
solo="solo=1" in sys.argv; tierra=next((a for a in sys.argv[1:] if "=" not in a),"")
r,g=juega(); t=time.time()
x=g.sv('''local K=game.ReplicatedStorage.Compartido local E=require(K.Esfera) local Z=require(K.Zonas) local P=require(K.Planeta) local S=game.ServerScriptService.Servidor local T=require(S.Territorios) local En=require(S.Enemigos)
local ap={} for _,o in workspace:GetDescendants() do if o:IsA("SpawnLocation") then ap[#ap+1]=o.Position end end local L={}
for ti,te in T do local alto=te.Alto or 60 for tipo,lista in {jefe=te.Regentes or {},camp=te.Campamentos} do for _,d in lista do local q=P.Punto(ti,d[1],d[2]) local s=Z.Suelo(q+E.Arriba(q)*alto,alto+110) L[#L+1]={t=ti,tipo=tipo,d=d,s=s,q=q} end end end
local rp=RaycastParams.new() rp.IgnoreWater=false local o={}
for _,x in L do if "'''+tierra+'''"~="" and x.t~="'''+tierra+'''" then continue end local n=string.format("%-28s %s (%d, %d) %s",x.t,x.tipo,x.d[1],x.d[2],table.concat(x.d," ",3)) if not x.s then o[#o+1]=n.." SIN SUELO <<<<" continue end
 local a=E.Arriba(x.s) local c=x.s+a*3 local radio=x.tipo=="jefe" and 22 or 5+(#x.d)*.7 local libres,des,agua=0,0,0
 for i=0,11 do local w=(E.Marco(c)*CFrame.Angles(0,i*math.pi/6,0)*CFrame.new(0,0,-radio)).Position local h=Z.HayPared(c,w) if not h then libres+=1 end local s2=Z.Suelo(w+a*8,30) if s2 then des=math.max(des,math.abs(E.Altura(s2)-E.Altura(x.s))) else des=99 end end
 local r=workspace:Raycast(x.s+a*12,a*-20,rp) if r and r.Material==Enum.Material.Water then agua=1 end
 local dap,dc,dj=1e9,1e9,1e9 for _,p in ap do dap=math.min(dap,(p-x.s).Magnitude) end for _,y in L do if y~=x and y.s then local k=(y.s-x.s).Magnitude if y.tipo=="jefe" then dj=math.min(dj,k) else dc=math.min(dc,k) end end end
 local ar=x.tipo=="jefe" and (En[x.d[3]].Arena or 100) or 0
 local mal=dap<(x.tipo=="jefe" and 150 or 65) or libres<8 or des>(x.tipo=="jefe" and 9 or 5) or agua==1 or dc<70 or dj<(x.tipo=="jefe" and 180 or 130)
 o[#o+1]=string.format("%s alt %.0f, aparición %d, libres %d/12, desnivel %.1f, campamento %d, jefe %d%s%s",n,E.Altura(x.s),dap,libres,des,dc,math.min(dj,9999),agua==1 and ", AGUA" or "",mal and "   <<<<" or "") end table.sort(o) return table.concat(o,"\\n")''',60)
L=x.split("\n"); print("\n".join(l for l in L if "<<<<" in l or not solo)); print(len(L),"sitios"); print(round(time.time()-t,1)); r.cerrar()
