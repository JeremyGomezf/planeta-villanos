"""Cómo cae el cuerpo de una criatura: altura del centro sobre el suelo, giro y si choca, cada poco. Uso: caida.py Nombre… [veces=4]
Con lejos=70 los pone al azar hasta a esos studs de su campamento y solo cuenta los que acaban mal: hundidos o cayendo."""
import sys; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
A=[a for a in sys.argv[1:] if "=" not in a]; veces=int(next((a[6:] for a in sys.argv if a.startswith("veces=")),"4")); lejos=int(next((a[6:] for a in sys.argv if a.startswith("lejos=")),"0"))
r,g=juega(); t=time.time()
en_servidor(g,'''workspace:SetAttribute("Cae",nil) local S=game.ServerScriptService.Servidor local K=game.ReplicatedStorage.Compartido local E=require(K.Esfera) local P=require(K.Planeta) local Z=require(K.Zonas) local Cu=require(K.Cuerpo) local Es=require(K.Estado)
local C=require(S.Combatiente) local Pe=require(S.Personajes) local En=require(S.Enemigos) local D=require(S.Dano) local T=require(S.Territorios)
local sale={} local TOTAL=0 local faltan=0
for _,q in {'''+",".join('"%s"'%a for a in A)+'''} do local sitios={} for tierra,x in T do for _,d in x.Campamentos do if table.find(d,q) then sitios[#sitios+1]={tierra,d[1],d[2],x.Alto or 60} end end end
 for v=1,'''+str(veces)+''' do faltan+=1 task.spawn(function() local bien,mal=pcall(function() local s=sitios[(v-1)%#sitios+1] local LE='''+str(lejos)+''' local p=P.Punto(s[1],s[2]+(LE>0 and math.random(-LE,LE) or (v%3-1)*14),s[3]+(LE>0 and math.random(-LE,LE) or (v%2)*14)) local su=Z.Suelo(p+E.Arriba(p)*s[4],s[4]+110) local arr=E.Arriba(su) local m=En[q] local a=Pe.Altura(m.Diseno)
 local c=Pe.Crear(m.Diseno,E.Marco(su+arr*(a+.5))*CFrame.Angles(0,v*1.7,0)) local yo=Pe.Crear({Nombre="Victima",Color=Color3.new(.6,.6,.6),Vida=1e6,Velocidad=16,Equipo="Victimas"},E.Marco(su+arr*4)*CFrame.new(6,0,0)) task.wait(1.4)
 local o={} local r=c.Raiz local function mide(t) local ar=E.Arriba(r.Position) local f=workspace:Raycast(r.Position+ar*8,ar*-60,Es.SoloMapa()) o[#o+1]=string.format("%.1f:%s%.0f°%s v%.0f",t,f and string.format("%.1f ",(r.Position-f.Position):Dot(ar)) or "sin suelo ",math.deg(math.acos(math.clamp(r.CFrame.UpVector:Dot(ar),-1,1))),r.CanCollide and "" or " NO CHOCA",r.AssemblyLinearVelocity.Magnitude) end mide(0)
 D.Golpear(yo,c,{Dano=1e6,Origen=yo.Raiz.Position,Empuje=v>2 and (r.Position-yo.Raiz.Position).Unit*30+arr*20 or nil}) for i=1,14 do task.wait(.2) mide(i*.2) end local ar=E.Arriba(r.Position) local h=workspace:Raycast(r.Position+ar*2.5,ar*-60,Es.SoloMapa()) local al=h and (r.Position-h.Position):Dot(ar) or -99 local mal=al<-.3 or r.AssemblyLinearVelocity.Magnitude>8 TOTAL+=1 if LE==0 or mal then sale[#sale+1]=q.." "..v.." "..s[1].." final "..string.format("%.1f",al).."  "..table.concat(o," | ") end c.Modelo:Destroy() yo.Modelo:Destroy() end) if not bien then sale[#sale+1]=q.." FALLA "..tostring(mal) end faltan-=1 end) end end
repeat task.wait(.2) until faltan==0 table.sort(sale) sale[#sale+1]=TOTAL.." caídas, "..#sale.." en la lista" workspace:SetAttribute("Cae",table.concat(sale,"\\n"))''')
while time.time()-t<40:
    x=g.sv('return tostring(workspace:GetAttribute("Cae"))')
    if x!="nil": print(x); break
    time.sleep(.6)
print(avisos(g)); print(round(time.time()-t,1)); r.cerrar()
