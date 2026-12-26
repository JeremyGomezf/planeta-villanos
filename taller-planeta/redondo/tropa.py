"""Cada enemigo y cada jefe contra un muñeco en su propia tierra, todos a la vez. Mide si pisa bien el suelo, si usa todas
sus técnicas, si le dan a quien se queda quieto y cómo cae. Uso: tropa.py [enemigos] [jefes] [segundos=22] [solo=Raptor,Thor]
Con cada=1 pone a cada enemigo en todos los campamentos de su tierra (uno por tierra a la vez: elíjanlos con solo=)."""
import sys; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
A=sys.argv[1:]; seg=float(next((a[9:] for a in A if a.startswith("segundos=")),"22")); solo=next((a[5:] for a in A if a.startswith("solo=")),"")
cada="cada=1" in A
todo=not any(a in("enemigos","jefes") for a in A)
r,g=juega(); t=time.time()
en_servidor(g,'''local S=game.ServerScriptService.Servidor local K=game.ReplicatedStorage.Compartido local E=require(K.Esfera) local P=require(K.Planeta) local Z=require(K.Zonas) local Cu=require(K.Cuerpo) local Es=require(K.Estado)
local C=require(S.Combatiente) local Pe=require(S.Personajes) local En=require(S.Enemigos) local IA=require(S.IA) local D=require(S.Dano) local T=require(S.Territorios)
local SOLO="'''+solo+'''" local function va(n) return SOLO=="" or table.find(SOLO:split(","),n) end
local sale={} local faltan=0 local function di(n,x) sale[n]=(sale[n] and sale[n].." || " or "")..x end
local function victima(lugar) return Pe.Crear({Nombre="Victima",Color=Color3.new(.6,.6,.6),Vida=1e6,Velocidad=16,Equipo="Victimas"},lugar) end
local function alto(c) local s=Z.Suelo(Z.Parado(c.Modelo),40) return s and E.Altura(c.Raiz.Position)-E.Altura(s) or -99 end
local function recto(c) return math.deg(math.acos(math.clamp(c.Raiz.CFrame.UpVector:Dot(E.Arriba(c.Raiz.Position)),-1,1))) end
local cuenta={} local pega=D.Golpear D.Golpear=function(a,o,t) local x=pega(a,o,t) local k=cuenta[a] if k then local n=k[t.Dano] or {Dado=0,Bloqueado=0,Nada=0} k[t.Dano]=n n[x]+=1 if x=="Dado" then k.prim=k.prim or os.clock() end end return x end
local function vigila(n,c,v,tecnicas,fin)
 local usos,hace={},{} for i in tecnicas do usos[i],hace[i]=0,c.Listas[tecnicas[i]] or 0 end local k={} cuenta[c]=k local ini=os.clock() local lejos,vida=0,v.Humanoide.Health local sitio=v.Raiz.Position
 while os.clock()-ini<fin and C.Vivo(c) do for i,t in tecnicas do local l=c.Listas[t] or 0 if l>hace[i]+t.Enfriamiento*.5 then usos[i]+=1 end hace[i]=l end
  if v.Humanoide.Health<(k.v or vida)-.05 then k.v=v.Humanoide.Health k.t=os.clock() end if os.clock()-(k.t or ini)>7 and not k.dicho then k.dicho=true local w=E.Hacia(c.Raiz.Position,v.Raiz.Position) local pa=Z.Parado(c.Modelo) local u=w.Magnitude>.1 and w.Unit or Vector3.xAxis local b="" for i=0,11 do local z=CFrame.fromAxisAngle(E.Arriba(pa),i*math.pi/6):VectorToWorldSpace(u) local lj=8+c.Raiz.Size.X/2 b..=(Z.HayPared(c.Raiz.Position,c.Raiz.Position+z*lj) and "P" or Z.HayBarranco(pa+z*lj) and "B" or ".") end local cu=Cu.De(c.Modelo)
   di(n,string.format("ATASCADO a los %.0fs: rival a %.0f (sube %.0f), alrededor %s, %s, vel %.1f, destino a %.0f, tapa %s",os.clock()-ini,w.Magnitude,E.Altura(v.Raiz.Position)-E.Altura(c.Raiz.Position),b,cu.Estado,c.Raiz.AssemblyLinearVelocity.Magnitude,cu.Destino and (cu.Destino-c.Raiz.Position).Magnitude or -1,(function() local h=workspace:Raycast(c.Raiz.Position+E.Arriba(pa)*1.5,v.Raiz.Position-c.Raiz.Position,Es.SoloMapa()) return h and h.Instance:GetFullName().." a "..math.floor(h.Distance) or "nada" end)())) end lejos=math.max(lejos,(c.Raiz.Position-sitio).Magnitude) if (v.Raiz.Position-sitio).Magnitude>45 then v.Modelo:PivotTo(E.Marco(sitio)) end task.wait() end cuenta[c]=nil
 local o={} for i,t in tecnicas do local x=k[t.Dano] or {Dado=0,Bloqueado=0,Nada=0} k[t.Dano]=nil o[#o+1]=string.format("%s/%s %d usos, %d dan%s",t.Pieza,t.Pose,usos[i],x.Dado,x.Nada>0 and ", "..x.Nada.." en nada" or "") end local pu,na=0,0 for d,x in k do if type(d)=="number" then pu+=x.Dado na+=x.Nada end end
 di(n,string.format("1er golpe %.1fs, daño/s %.1f, puños %d (%d en nada), se alejó %d | %s",k.prim and k.prim-ini or -1,(vida-v.Humanoide.Health)/(os.clock()-ini),pu,na,lejos,table.concat(o,"; ")))
end
local function cae(n,c,v) c.Modelo:SetAttribute("Bloqueando",false) local a=Pe.Altura(En[n:split("#")[1]].Diseno) local donde=c.Raiz.Position local va,es=c.Raiz.AssemblyLinearVelocity.Magnitude,Cu.De(c.Modelo).Estado local av=Cu.De(c.Modelo).Avance~=nil local d=Cu.Desplome(c.Modelo) or 1 local yo=C.Obtener(game.Players:GetPlayers()[1].Character) D.Golpear(v,c,{Dano=1e6,Origen=v.Raiz.Position}) task.wait(d+1.2) if c.Raiz.Parent then di(n,string.format("cae en %.1fs: centro a %.1f del suelo (de pie %.1f), inclinado %.0f°, vel %.1f%s",d,alto(c),a,recto(c),c.Raiz.AssemblyLinearVelocity.Magnitude,(alto(c)<-.3 or c.Raiz.AssemblyLinearVelocity.Magnitude>8) and string.format("   <<<< murió a %.1f de altura en %s a %.0f%s y acabó a %.0f",E.Altura(donde),es,va,av and " embistiendo" or "",E.Altura(c.Raiz.Position)) or "")) end end
local puesto={}
for tierra,x in T do for _,d in x.Campamentos do for i=3,#d do if not puesto[d[i]] and va(d[i]) then puesto[d[i]]={tierra,d[1]+(i-3)*0,d[2],x.Alto or 60,d} end end end end
-- Si dos comparten campamento, el segundo se busca otro.
if '''+("true" if cada else "false")+''' then local mas={} for q,s in puesto do for i,d in T[s[1]].Campamentos do mas[q.."#"..i]={s[1],d[1],d[2],s[4],d} end end puesto=mas end
local ocupa={} for q,s in '''+("{}" if cada else "puesto")+''' do local k=s[1]..s[2]..","..s[3] if ocupa[k] then for _,d in T[s[1]].Campamentos do local k2=s[1]..d[1]..","..d[2] if not ocupa[k2] and table.find(d,q) then s[2],s[3]=d[1],d[2] k=k2 break end end end ocupa[k]=true end
if '''+("true" if todo or "enemigos" in A else "false")+''' then for q,s in puesto do faltan+=1 task.spawn(function() local bien,mal=pcall(function() local p=P.Punto(s[1],s[2],s[3]) local su=Z.Suelo(p+E.Arriba(p)*s[4],s[4]+110) local m=En[q:split("#")[1]] local a=Pe.Altura(m.Diseno) local arr=E.Arriba(su)
 local lado=(E.Marco(su)*CFrame.new(0,0,-20)).Position local su2=Z.Suelo(lado+E.Arriba(lado)*8,30) or su
 local v=victima(E.Marco(su2+E.Arriba(su2)*4)) local c=Pe.Crear(m.Diseno,E.Marco(su+arr*(a+.5),lado-su)) task.wait(1.3)
 di(q,string.format("%s: altura %.2f/%.2f recto %.1f° %s choca %s ancho %.1f",s[1],alto(c),a,recto(c),Cu.De(c.Modelo).Estado,tostring(c.Raiz.CanCollide),c.Raiz.Size.X))
 local f=table.clone(m.Forma) f.Centro=function() return su+arr*3 end f.Grupo=setmetatable({},{__mode="k"}) IA.Pelear(c,f) vigila(q,c,v,f.Tecnicas or {},'''+str(seg)+''') cae(q,c,v) c.Modelo:Destroy() v.Modelo:Destroy() end) if not bien then di(q,"FALLA "..tostring(mal)) end faltan-=1 end) end end
if '''+("true" if todo or "jefes" in A else "false")+''' then for tierra,x in T do for _,d in x.Regentes or {} do local q=d[3] if va(q) and not En[q].Final then faltan+=1 task.spawn(function() local bien,mal=pcall(function() local m=En[q] local p=P.Punto(tierra,d[1],d[2]) local su=Z.Suelo(p+E.Arriba(p)*(x.Alto or 60),(x.Alto or 60)+110) local c for _,k in workspace:GetChildren() do if k.Name==m.Diseno.Nombre and k:FindFirstChild("HumanoidRootPart") then c=C.Obtener(k) end end
 local a=Pe.Altura(m.Diseno) di(q,string.format("%s: altura %.2f/%.2f recto %.1f° %s ancho %.1f",tierra,alto(c),a,recto(c),Cu.De(c.Modelo).Estado,c.Raiz.Size.X))
 local lado=(E.Marco(su)*CFrame.new(0,0,-(18+c.Raiz.Size.X))).Position local su2=Z.Suelo(lado+E.Arriba(lado)*8,30) or su local v=victima(E.Marco(su2+E.Arriba(su2)*4)) vigila(q,c,v,m.Tecnicas,'''+str(seg)+'''*1.7) v.Modelo:Destroy() end) if not bien then di(q,"FALLA "..tostring(mal)) end faltan-=1 end) end end end end
repeat task.wait(.3) until faltan==0 local n={} for q in sale do n[#n+1]=q end table.sort(n) local o={} for _,q in n do o[#o+1]=q.." "..sale[q] end workspace:SetAttribute("Tropa",table.concat(o,"\\n"))''')
while time.time()-t<seg*1.7+30:
    x=g.sv('return tostring(workspace:GetAttribute("Tropa"))')
    if x!="nil": print(x.replace(" || ","\n      ")); break
    time.sleep(1.5)
print(avisos(g)); print(round(time.time()-t,1)); r.cerrar()
