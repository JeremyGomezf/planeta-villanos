"""Las fases de todos los jefes a la vez: les quita vida poco a poco en nombre del jugador, con un muñeco en cada arena para que peleen.
Dice cuándo piden ayuda, se enfurecen, caen, qué dejan y si vuelven. Uso: fases.py [solo=Musgo,Thor] [segundos=48]"""
import sys; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
P={a.split("=",1)[0]:a.split("=",1)[1] for a in sys.argv[1:]}; seg=float(P.get("segundos","48")); solo=P.get("solo","").split(",") if P.get("solo") else []
r,g=juega(); t=time.time()
en_servidor(g,'''local S=game.ServerScriptService.Servidor local K=game.ReplicatedStorage.Compartido local E=require(K.Esfera) local Z=require(K.Zonas) local PL=require(K.Planeta) local C=require(S.Combatiente) local Pe=require(S.Personajes) local En=require(S.Enemigos) local D=require(S.Dano) local T=require(S.Territorios) local CS=game:GetService("CollectionService")
local J=game.Players:GetPlayers()[1] local yo=C.Obtener(J.Character) local solo={'''+",".join('["%s"]=true'%s for s in solo)+'''} local ini=os.clock() local todo={} local listos,total=0,0
for tierra,te in T do for _,d in te.Regentes or {} do local quien=d[3] if (next(solo) and not solo[quien]) or En[quien].Final then continue end total+=1 local L={} todo[quien]=L local function di(x) L[#L+1]=string.format("%.0fs %s",os.clock()-ini,x) end
task.spawn(function() local ok,e=pcall(function()
 local m0=En[quien] local nombres={} local q=quien while q do nombres[En[q].Diseno.Nombre]=q En[q].Reaparece=5 q=En[q].Despues end
 local p=PL.Punto(tierra,d[1],d[2]) local alto=te.Alto or 60 local suelo=Z.Suelo(p+E.Arriba(p)*alto,alto+110) local arena=m0.Arena or 100
 local function jefe(no) for _,m in CS:GetTagged("Combatiente") do if m.Parent and m~=no and nombres[m.Name] and m.Humanoid.Health>0 and (m:GetPivot().Position-suelo).Magnitude<arena*1.4 then return m end end end
 local p2=(E.Marco(suelo)*CFrame.new(0,0,-arena*.3)).Position local s2=Z.Suelo(p2+E.Arriba(p2)*30,90) or suelo
 local v=Pe.Crear({Nombre="Victima",Color=Color3.new(.6,.6,.6),Vida=1e7,Velocidad=16,Equipo="Victimas"},E.Marco(s2+E.Arriba(s2)*4))
 local m repeat task.wait(.1) m=jefe() until m or os.clock()-ini>12 if not m then di("NO APARECE") return end
 local anterior
 while m do local c=C.Obtener(m) local yaH,yaE=false,{} local nace=os.clock() di(nombres[m.Name].." "..math.floor(c.Humanoide.MaxHealth))
  local cons c.Humanoide.HealthChanged:Connect(function() end)
  local max=c.Humanoide.MaxHealth local aturde=0 local ayu=0
  while m.Parent and c.Humanoide.Health>0 and os.clock()-nace<30 do
   D.Golpear(yo,c,{Dano=max/56,Origen=c.Raiz.Position+c.Raiz.CFrame.LookVector*4,Fuerte=false,RompeGuardia=true}) task.wait(.3)
   if (m:GetAttribute("AturdidoHasta") or 0)-workspace:GetServerTimeNow()>1 and os.clock()>aturde then aturde=os.clock()+3 di("quiebre") end
   local h=(m:FindFirstChild("UpperTorso") or c.Raiz):FindFirstChildOfClass("ParticleEmitter") if h and h.Enabled and not yaH then yaH=true di("furia con "..math.floor(100*c.Humanoide.Health/max).."%") end
   for _,x in CS:GetTagged("Combatiente") do if x.Parent and x~=m and x:GetAttribute("Equipo")=="Enemigos" and not yaE[x] and (x:GetPivot().Position-suelo).Magnitude<arena*.75 then yaE[x]=true local o=C.Obtener(x) if o and os.clock()-nace>1.5 then ayu+=1 di("ayuda "..x.Name.." a "..math.floor((x:GetPivot().Position-suelo).Magnitude)) end end end
  end
  if c.Humanoide.Health>0 then di("SIGUE VIVO con "..math.floor(c.Humanoide.Health)) return end
  local cae=c.Raiz.Position di("cae") local antes={} for _,f in workspace:GetChildren() do if f.Name=="Frasco" then antes[f]=true end end
  local sig local t0=os.clock() repeat task.wait(.1) sig=nil for _,f in workspace:GetChildren() do if f.Name=="Frasco" and not antes[f] then local w=f:GetPivot().Position if (w-cae).Magnitude<60 then antes[f]=true local a=E.Arriba(w) local s=Z.Suelo(w+a*2,12) di(string.format("frasco a %.0f, sobre el suelo %.1f",(w-cae).Magnitude,s and (w-s):Dot(a) or -99)) end end end local n=jefe(m) if n then sig=n end until sig or os.clock()-t0>22
  if not sig then di("NO VUELVE") return end
  if nombres[sig.Name]==quien then di(string.format("vuelve a %.0f de su sitio, vida %d/%d",(sig:GetPivot().Position-suelo).Magnitude,sig.Humanoid.Health,sig.Humanoid.MaxHealth)) return end
  di("sale "..sig.Name) m=sig end end) if not ok then di("ERROR "..tostring(e)) end listos+=1 local o={} for k,x in todo do o[#o+1]=k..": "..table.concat(x," | ") end workspace:SetAttribute("Fases",(listos==total and "FIN\\n" or "")..table.concat(o,"\\n")) end) end end''')
x=""
while time.time()-t<seg+15:
    time.sleep(1.5); x=g.sv('return tostring(workspace:GetAttribute("Fases"))')
    if x.startswith("FIN"): break
print(x.replace("FIN\n","")); print(avisos(g)); print(round(time.time()-t,1)); r.cerrar()
