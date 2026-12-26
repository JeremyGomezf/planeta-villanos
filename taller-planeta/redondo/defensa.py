"""Los ataques de los enemigos contra el jugador de verdad, con su pantalla decidiendo: a cada uno le aguanta quieto (tiene que darle) y luego lo
esquiva a tiempo, o salta si es una onda (no tiene que darle). Uso: defensa.py Nombre:técnica[:distancia] …   [tierra=…] [en=este,norte]"""
import sys; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
A=sys.argv[1:]; P={a.split("=",1)[0]:a.split("=",1)[1] for a in A if "=" in a}; D=[(a.split(":")+["0"])[:3] for a in A if "=" not in a]
tierra=P.get("tierra","Tierra de los Que Vuelven"); este,norte=[float(x) for x in P.get("en","-112,-72").split(",")]
r,g=juega(); t=time.time()
x=g.cl('local s=Instance.new("LocalScript") s.Name="Prueba" s.Source=[==['+YO+'''local M=require(P.PlayerScripts.Cliente.Movimiento) local K=game.ReplicatedStorage.Compartido local E=require(K.Esfera) local Cu=require(K.Cuerpo)
local function ya(espera,salta,de) if not workspace:GetAttribute("Esquiva") then return end task.delay(math.max(espera,0),function() local c=P.Character local r=c.HumanoidRootPart local w=E.Hacia(r.Position,de) w=w.Magnitude>.1 and w.Unit or r.CFrame.LookVector if salta then Cu.De(c):Brincar(math.sqrt(2*E.GRAVEDAD*c.Humanoid.JumpHeight)) else M.Esquivar(c,r,"Lateral",E.Arriba(r.Position):Cross(w)) end end) end
game.ReplicatedStorage.Eventos.Efecto.OnClientEvent:Connect(function(tipo,d) local de=d.Personaje and d.Personaje.Parent and d.Personaje:GetPivot().Position if not de then return end local r=P.Character.HumanoidRootPart local lejos=E.Hacia(de,r.Position).Magnitude local pieza=workspace:GetAttribute("Pieza")
if tipo=="Tecnica" and (pieza=="Barrido" or pieza=="Haz") then ya(d.Aviso-.2,false,de) elseif tipo=="Embestida" then ya((lejos-d.Radio)/d.Velocidad-.25,false,de) elseif tipo=="Proyectil" then ya(d.Segundos-.32,false,de) elseif tipo=="Onda" then ya(E.Hacia(d.Centro,r.Position).Magnitude/d.Velocidad-.17,true,de) elseif tipo=="Salto" then ya(workspace:GetAttribute("Vuela")-.32,false,de)
elseif tipo=="Brotes" then local i,mejor=1,1e9 for k,l in d.Lugares do local q=(l-r.Position).Magnitude if q<mejor then i,mejor=k,q end end ya(d.Retraso+(i-1)*d.Cada-.32,false,de) end end) task.wait(200)]==] s.Parent=game.Players.LocalPlayer.PlayerScripts return ""''')
if x: print(x)
en_servidor(g,f'''local S=game.ServerScriptService.Servidor local K=game.ReplicatedStorage.Compartido local E=require(K.Esfera) local Z=require(K.Zonas) local PL=require(K.Planeta) local Pe=require(S.Personajes) local En=require(S.Enemigos) local Te=require(S.Tecnicas) local CS=game:GetService("CollectionService") local C=require(S.Combatiente)
local J=game.Players:GetPlayers()[1] local q=PL.Punto("{tierra}",{este},{norte}) pcall(J.RequestStreamAroundAsync,J,q,8) local s=Z.Suelo(q+E.Arriba(q)*230,340) local m0=E.Marco(s) local actor
task.spawn(function() while task.wait(.2) do for _,m in CS:GetTagged("Combatiente") do if m:GetAttribute("Equipo")=="Enemigos" and m~=actor and (m:GetPivot().Position-s).Magnitude<170 then m:Destroy() end end end end)
local function piso(p) local a=E.Arriba(p) return Z.Suelo(p+a*12,60) or p end
local H=J.Character.Humanoid H.MaxHealth=1e4 local R=J.Character.HumanoidRootPart local yo=C.Obtener(J.Character) local o={{}} task.wait(1)
for _,x in {{{",".join('{"%s",%s,%s}'%tuple(d) for d in D)}}} do local mi=En[x[1]] local T=(mi.Tecnicas or mi.Forma.Tecnicas)[x[2]] local d=mi.Diseno
 local dist=x[3]>0 and x[3] or T.Pieza=="Barrido" and math.max((T.Desde or 0)+3,T.Hasta*.6) or T.Pieza=="Onda" and T.Hasta*.7 or math.min((T.Desde or 0)+8,T.Hasta-2)
 local linea=string.format("%-10s %s %-12s %-15s a %d:",x[1],x[2],T.Pieza,T.Pose,dist)
 for vez=1,2 do workspace:SetAttribute("Esquiva",vez==2) workspace:SetAttribute("Pieza",T.Pieza) workspace:SetAttribute("Vuela",T.Segundos or 0)
  local p1=piso((m0*CFrame.new(-dist/2,0,0)).Position) local p2=piso((m0*CFrame.new(dist/2,0,0)).Position) if actor then actor:Destroy() end
  local c=Pe.Crear(d,E.Marco(p1+E.Arriba(p1)*(Pe.Altura(d)+.3),p2-p1)) actor=c.Modelo J.Character:PivotTo(E.Marco(p2+E.Arriba(p2)*3.2,p1-p2)) for _,a in {{"DerribadoHasta","AturdidoHasta","IntocableHasta","OcupadoHasta"}} do J.Character:SetAttribute(a,0) end H.Health=1e4 task.wait(.55) H.Health=1e4
  local golpes,ult=0,H.Health local suma=0 local pi=R.Position local ini=os.clock() local hecho=false task.spawn(function() Te.Usar(c,T,R) hecho=true end) local tope=T.Aviso+.7+(T.Retraso and T.Retraso+T.Cuantos*T.Cada or T.Pieza=='Lanzamiento' and .9 or T.Pieza=='Onda' and T.Radio/T.Velocidad or T.Pieza=='Embestida' and dist/T.Velocidad or T.Segundos or 0)
  while os.clock()-ini<tope do if H.Health<ult-.05 then golpes+=1 suma+=ult-H.Health end ult=H.Health task.wait() end
  linea..=string.format("  %s %d golpes -%.0f, movido %.0f%s",vez==1 and "quieto" or "esquiva",golpes,suma,(R.Position-pi).Magnitude,(vez==1 and golpes==0 or vez==2 and golpes>0) and " <<<<" or "") end o[#o+1]=linea workspace:SetAttribute("Sale",table.concat(o,"\\n")) end workspace:SetAttribute("Sale",table.concat(o,"\\n").."\\nFIN")''')
x=""
while time.time()-t<100:
    time.sleep(1); x=g.sv('return tostring(workspace:GetAttribute("Sale"))')
    if x.endswith("FIN"): break
print(x.replace("\nFIN","")); print(avisos(g)); print(round(time.time()-t,1)); r.cerrar()
