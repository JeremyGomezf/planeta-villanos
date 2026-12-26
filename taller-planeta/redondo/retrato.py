"""Retratos jugando, sin que peleen. Uso: retrato.py salida Nombre… [giros=25,-60] [tierra="Provincia en Cuarentena"] [columnas=6] [en=este,norte]
Con tecnica=N hacen su técnica N contra un muñeco a [lejos=14] studs y se fotografía en [cuando=0.3,0.6,0.9] segundos."""
import sys; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
A=sys.argv[2:]; P={a.split("=",1)[0]:a.split("=",1)[1] for a in A if "=" in a}; N=[a for a in A if "=" not in a]; sal=sys.argv[1]
tierra=P.get("tierra","Provincia en Cuarentena"); este,norte=[float(x) for x in P.get("en","20,-30").split(",")]; giros=[int(x) for x in P.get("giros","25,-60").split(",")]
r,g=juega(); t=time.time()
print(g.sv(f'''local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local Z=require(game.ReplicatedStorage.Compartido.Zonas) local J=game.Players:GetPlayers()[1] local q=P.Punto("{tierra}",{este},{norte}) pcall(J.RequestStreamAroundAsync,J,q,8) local s=Z.Suelo(q+E.Arriba(q)*230,340) J.Character:PivotTo(E.Marco(s+E.Arriba(s)*4)) J.Character.Humanoid.MaxHealth=1e6 J.Character.Humanoid.Health=1e6 return "en {tierra}"'''))
en_servidor(g,'''local S=game.ServerScriptService.Servidor local K=game.ReplicatedStorage.Compartido local E=require(K.Esfera) local Z=require(K.Zonas) local C=require(S.Combatiente) local Pe=require(S.Personajes) local En=require(S.Enemigos) local Te=require(S.Tecnicas)
local J=game.Players:GetPlayers()[1] local m0=E.Marco(Z.Suelo(J.Character:GetPivot().Position,20)) local L={'''+",".join('"%s"'%n for n in N)+'''} local x=0
local function piso(p) local a=E.Arriba(p) return Z.Suelo(p+a*12,60) or p end
for i,n in L do local d=table.clone(En[n].Diseno) d.Equipo="Adorno" local an=4+(Pe.Altura(d))*1.1 x+=an local s=piso((m0*CFrame.new(x-14,0,-16-an)).Position) x+=an local c=Pe.Crear(d,E.Marco(s+E.Arriba(s)*(Pe.Altura(d)+.4),-m0.LookVector)) c.Modelo.Name="R"..i
 workspace:SetAttribute("R"..i,s)
 local T='''+P.get("tecnica","0")+''' if T>0 then local v=Pe.Crear({Nombre="Victima",Color=Color3.new(.6,.6,.6),Vida=1e6,Velocidad=16,Equipo="Victimas"},E.Marco(s+E.Arriba(s)*4,m0.LookVector)*CFrame.new(0,0,'''+P.get("lejos","14")+''')) c.Modelo:SetAttribute("Lista",true) c.Modelo:GetAttributeChangedSignal("Ya"):Connect(function() Te.Usar(c,En[n].Tecnicas and En[n].Tecnicas[T] or En[n].Forma.Tecnicas[T],v.Raiz) end) end end workspace:SetAttribute("Listos",true)''')
for _ in range(40):
    if "true" in g.sv('return tostring(workspace:GetAttribute("Listos"))'): break
    time.sleep(.3)
time.sleep(1.2); L=[]
for i,n in enumerate(N,1):
    alto=float(g.cl(f'local m=workspace:WaitForChild("R{i}",5) local h=m.Humanoid local b=m:FindFirstChild("Cuerpo") return tostring(b and math.max(b.Size.Y,b.Size.Z*.8,b.Size.X*.8) or 6)'))
    if "tecnica" in P:
        cerca(g,f"R{i}",alto*1.5+float(P.get("lejos","14"))*.7,float(giros[0]),alto*.3,0); time.sleep(.25); ini=time.time(); g.sv(f'workspace.R{i}:SetAttribute("Ya",true) return ""'); ini=(ini+time.time())/2
        for c in [float(x) for x in P.get("cuando","0.3,0.6,0.9").split(",")]:
            time.sleep(max(0,ini+c-time.time())); k=f"q{i}_{c}"; foto(g,k); recorta(k,.7); L.append((k,f"{n} {time.time()-ini:.1f}"))
    else:
        for gi in giros: cerca(g,f"R{i}",alto*1.35,gi,alto*.18,0); time.sleep(.3); k=f"q{i}_{gi}"; foto(g,k); recorta(k,.5); L.append((k,f"{n} {gi}"))
sin_cine(g); print(avisos(g)); print(round(time.time()-t,1)); r.cerrar(); mosaico(sal,int(P.get("columnas","6")),L)
