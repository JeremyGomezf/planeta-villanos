"""Vence de verdad a los jefes con golpes del jugador y mira qué le dejan: su poder, los frascos y a quién anota.
Uso: botin.py [Thor:"Cumbres del Trueno" …]   (sin nada, los nueve)"""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
r,g=juega(); t=time.time(); solo=",".join(sys.argv[1:])
en_servidor(g,'''local S=game.ServerScriptService.Servidor local T=require(S.Territorios) local En=require(S.Enemigos) local C=require(S.Combatiente) local D=require(S.Dano) local Pe=require(S.Perfiles) local E=require(game.ReplicatedStorage.Compartido.Esfera) local PL=require(game.ReplicatedStorage.Compartido.Planeta) local J=game.Players:GetPlayers()[1] local SOLO="'''+solo+'''" local o={}
local function di(x) o[#o+1]=x workspace:SetAttribute("Dio",table.concat(o,"\\n")) end
local nombres={} for tierra,te in T do for _,d in te.Regentes or {} do nombres[#nombres+1]={tierra,d[1],d[2],d[3]} end end table.sort(nombres,function(a,b) return a[4]<b[4] end)
for _,d in nombres do if SOLO~="" and not table.find(SOLO:split(","),d[4]) then continue end local q=PL.Punto(d[1],d[2],d[3]) pcall(J.RequestStreamAroundAsync,J,q,6) local quien=d[4] local t0=os.clock()
 local function busca(n) local mejor,dist for _,m in workspace:GetChildren() do local c=C.Obtener(m) if c and m.Name==En[n].Diseno.Nombre and C.Vivo(c) and c.Gigante then local k=(c.Raiz.Position-q).Magnitude if k<230 and (not dist or k<dist) then mejor,dist=c,k end end end return mejor end
 local jefe repeat task.wait(.2) jefe=busca(quien) until jefe or os.clock()-t0>6 if not jefe then di(quien.." no está") continue end
 local cadena=quien repeat local a=E.Arriba(jefe.Raiz.Position) local yo=C.Obtener(J.Character) if not yo or not C.Vivo(yo) then repeat task.wait(.3) yo=C.Obtener(J.Character) until yo and C.Vivo(yo) end J.Character.Humanoid.MaxHealth=1e5 J.Character.Humanoid.Health=1e5
  J.Character:PivotTo(E.Marco(jefe.Raiz.Position+a*2,jefe.Raiz.CFrame.LookVector)*CFrame.new(0,0,-jefe.Raiz.Size.X-9)) task.wait(1.2) for i=1,6 do if C.Vivo(jefe) then D.Golpear(yo,jefe,{Dano=jefe.Humanoide.MaxHealth/4,Origen=yo.Raiz.Position,PegaEnSuelo=true}) task.wait(.15) end end
  local sigue=En[quien].Despues if sigue then quien=sigue cadena..=">"..sigue t0=os.clock() repeat task.wait(.2) jefe=busca(sigue) until jefe or os.clock()-t0>6 end until not sigue or not jefe
 task.wait(3.2) local p=Pe.De(J) local v,f={},0 for n in p.Vencidos do v[#v+1]=n end table.sort(v) for _,x in workspace:GetChildren() do if x.Name=="Frasco" then f+=1 end end local b={} for _,x in J.Backpack:GetChildren() do if x:GetAttribute("Piedra") then b[#b+1]=x.Name end end
 di(string.format("%s (%s): vencidos %d [%s], frascos en el suelo %d, piedras: %s, armas: %s",cadena,d[1],#v,table.concat(v,","),f,table.concat(b,", "),(function() local L={} for n in p.Armas do L[#L+1]=n end return table.concat(L,",") end)())) end di("FIN")''')
v=""
for _ in range(60):
    time.sleep(2); x=g.sv('return tostring(workspace:GetAttribute("Dio"))')
    if x!=v and x!="nil": print(x[len(v):].strip()); v=x
    if x.endswith("FIN"): break
print(avisos(g)); print(round(time.time()-t,1)); r.cerrar()
