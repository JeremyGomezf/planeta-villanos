"""Pone en su sitio a todos los de todos los campamentos (src/Servidor/Territorios), por tandas, y los hace pasear deprisa.
Dice quién se cae, se hunde, acaba en el agua, se atasca o se aleja. Uso: puestos.py [Tierra] [tanda=150] [segundos=9]"""
import sys; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
P={a.split("=",1)[0]:a.split("=",1)[1] for a in sys.argv[1:] if "=" in a}; tierra=next((a for a in sys.argv[1:] if "=" not in a),""); r,g=juega(); t=time.time()
en_servidor(g,'''local S=game.ServerScriptService.Servidor local K=game.ReplicatedStorage.Compartido local E=require(K.Esfera) local P=require(K.Planeta) local Z=require(K.Zonas) local C=require(S.Combatiente) local Pe=require(S.Personajes) local En=require(S.Enemigos) local IA=require(S.IA) local T=require(S.Territorios)
local SOLO="'''+tierra+'''" local todos={} local mal,cuantos={},0 local rp=RaycastParams.new() rp.IgnoreWater=false
local function lugarCerca(centro,giro,lejos) local p=(E.Marco(centro)*CFrame.Angles(0,giro,0)*CFrame.new(0,0,lejos)).Position local s=Z.Suelo(p+E.Arriba(p)*4,10) local q=s and s+E.Arriba(s)*3 return if q and not Z.HayPared(centro,q) then q else centro end
for ti,te in T do if SOLO=="" or SOLO==ti then for _,d in te.Campamentos do local q=P.Punto(ti,d[1],d[2]) local alto=te.Alto or 60 local s=Z.Suelo(q+E.Arriba(q)*alto,alto+110) local centro=s+E.Arriba(s)*3 for i=3,#d do todos[#todos+1]={ti=ti,d=d,quien=d[i],centro=centro,lugar=lugarCerca(centro,2*math.pi*i/(#d-2),5+#d*.7)} end end end end
local tanda='''+P.get("tanda","150")+''' for desde=1,#todos,tanda do local L={} for i=desde,math.min(desde+tanda-1,#todos) do local x=todos[i] local ds=En[x.quien].Diseno local w=x.lugar+E.Arriba(x.lugar)*(Pe.Altura(ds)-2) local c=Pe.Crear(ds,E.Marco(w,x.centro-w)) if c then x.c=c L[#L+1]=x cuantos+=1 local paseo,cambia=x.lugar,os.clock()+2 local forma=table.clone(En[x.quien].Forma) forma.Centro=function() if os.clock()>cambia then cambia=os.clock()+2.2 paseo=lugarCerca(x.centro,math.random()*6.28,math.random(4,13)) end return paseo end IA.Pelear(c,forma) else mal[#mal+1]=x.ti.." no se pudo crear "..x.quien end end
 task.wait('''+P.get("segundos","9")+''') for _,x in L do local c=x.c local n=string.format("%s (%d, %d) %s",x.ti,x.d[1],x.d[2],x.quien) if not C.Vivo(c) or not c.Modelo.Parent then mal[#mal+1]=n.." murió o desapareció" continue end local p=c.Raiz.Position local a=E.Arriba(p) local pies=Z.Parado(c.Modelo) local s=Z.Suelo(p,40) local sobre=s and (pies-s):Dot(a)-3 or 99 local lejos=(E.Plano(p-x.centro,a)).Magnitude local rec=math.deg(math.acos(math.clamp(c.Raiz.CFrame.UpVector:Dot(a),-1,1)))
  local agua=workspace:Raycast(p+a*8,a*-20,rp) agua=agua and agua.Material==Enum.Material.Water if sobre>2.5 or sobre<-1.5 or lejos>34 or rec>25 or agua then mal[#mal+1]=string.format("%s: pies a %.1f del suelo, a %.0f del centro, ladeado %.0f°%s",n,sobre,lejos,rec,agua and ", EN EL AGUA" or "") end end
 for _,x in L do x.c.Modelo:Destroy() end workspace:SetAttribute("Puestos",string.format("%d de %d\\n%s",cuantos,#todos,table.concat(mal,"\\n"))) task.wait(.5) end workspace:SetAttribute("Puestos","FIN "..workspace:GetAttribute("Puestos")) task.wait(300)''')
x=""
while time.time()-t<220:
    time.sleep(2); x=g.sv('return tostring(workspace:GetAttribute("Puestos"))',40)
    if x.startswith("FIN"): break
print(x); print(avisos(g)); print(round(time.time()-t,1)); r.cerrar()
