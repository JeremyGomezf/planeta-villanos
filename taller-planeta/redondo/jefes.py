"""Una foto de cada jefe en su tierra, tal como espera a quien llega. Uso: jefes.py [salida=jefes] [giro=28] [solo=Thor,Casero]"""
import sys; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
P={a.split("=",1)[0]:a.split("=",1)[1] for a in sys.argv[1:] if "=" in a}; giro=int(P.get("giro","28")); solo=P.get("solo","").split(",") if P.get("solo") else []; r,g=juega(); t=time.time(); L=[]
CERCA={"Musgo":.8} # más lejos lo tapan las plantas
en_servidor(g,'''local S=game.ServerScriptService.Servidor local K=game.ReplicatedStorage.Compartido local E=require(K.Esfera) local Z=require(K.Zonas) local PL=require(K.Planeta) local C=require(S.Combatiente) local Pe=require(S.Personajes) local En=require(S.Enemigos) local T=require(S.Territorios) local J=game.Players:GetPlayers()[1]
local yo repeat task.wait(.1) yo=C.Obtener(J.Character) until yo C.CambiarEquipo(yo,"Enemigos") J.Character.Humanoid.MaxHealth=1e6 J.Character.Humanoid.Health=1e6
local o={} for n,x in T do for _,d in x.Regentes or {} do o[#o+1]=n..":"..d[3] end end table.sort(o) workspace:SetAttribute("Jefes",table.concat(o,"|"))
workspace:GetAttributeChangedSignal("Ve"):Connect(function() local n,quien=workspace:GetAttribute("Ve"):match("(.-):(.+)") local x=T[n] local d for _,k in x.Regentes do if k[3]==quien then d=k end end local alto=x.Alto or 60 local q=PL.Punto(n,d[1],d[2]) pcall(J.RequestStreamAroundAsync,J,q,8) local s=Z.Suelo(q+E.Arriba(q)*alto,alto+110) local m=En[quien]
J.Character:PivotTo(E.Marco(s+E.Arriba(s)*4)*CFrame.new(0,0,34)) if m.Final then local dis=table.clone(m.Diseno) dis.Equipo="Enemigos" Pe.Crear(dis,E.Marco(s+E.Arriba(s)*(Pe.Altura(dis)+.4))) end workspace:SetAttribute("Va",m.Diseno.Nombre..":"..workspace:GetAttribute("Ve")) end)''')
for _ in range(40):
    J=g.sv('return tostring(workspace:GetAttribute("Jefes"))')
    if J!="nil": break
    time.sleep(.3)
for i,x in enumerate(J.split("|")):
    if solo and x.split(":")[1] not in solo: continue
    g.sv(f'workspace:SetAttribute("Ve","{x}") return ""')
    for _ in range(40):
        v=g.sv('return tostring(workspace:GetAttribute("Va"))')
        if v.endswith(x): break
        time.sleep(.3)
    n=v.split(":")[0]; time.sleep(3.2)
    alto=float(g.cl(f'local m=workspace:WaitForChild("{n}",6) if not m then return "0" end local _,t=m:GetBoundingBox() return tostring(math.max(t.Y,t.X*.75,t.Z*.75))') or 0)
    if not alto: print("no se ve a",n); continue
    cerca(g,n,alto*CERCA.get(x.split(":")[1],1.25),giro,alto*.1,0); time.sleep(.6); k=f"je{i}"; foto(g,k); recorta(k,.62); L.append((k,n)); print(n,"en",x.split(":")[0],round(alto,1),flush=True)
sin_cine(g); print(avisos(g)); print(round(time.time()-t,1)); r.cerrar(); mosaico(P.get("salida","jefes"),5,L,2400)
