"""Una partida larga: un robot pelea de campamento en campamento, y en cada uno se anota la memoria, lo que hay en el mundo, el ritmo y los errores, para ver si algo se acumula.
Uso: aguante.py [minutos=9]"""
import random,sys; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
minutos=float(next((a[8:] for a in sys.argv[1:] if a.startswith("minutos=")),9)); r,g=juega(); t=time.time(); random.seed(7); L=[]
C=[x.split("|") for x in g.sv('local o={} for n,x in require(game.ServerScriptService.Servidor.Territorios) do for _,c in x.Campamentos do o[#o+1]=n.."|"..c[1].."|"..c[2].."|"..(x.Alto or 60) end end return table.concat(o,"\\n")',40).split("\n")]; random.shuffle(C); print(len(C),"campamentos",flush=True)
g.cl('''local P=game.Players.LocalPlayer local CS=game:GetService("CollectionService") _G.caen,_G.mueres=0,0 local muertos=setmetatable({},{__mode="k"}) local vivo=true
game:GetService("RunService"):BindToRenderStep("bot",Enum.RenderPriority.Last.Value,function() local c=P.Character local h,r=c and c:FindFirstChild("Humanoid"),c and c:FindFirstChild("HumanoidRootPart") if not h or not r then return end if h.Health<=0 and vivo then _G.mueres+=1 end vivo=h.Health>0 local m,d=nil,140
for _,x in CS:GetTagged("Combatiente") do local k,hu=x:FindFirstChild("HumanoidRootPart"),x:FindFirstChild("Humanoid") if x~=c and x.Name~="Guardia de Hueso" and k and hu then local q=(k.Position-r.Position).Magnitude if hu.Health>0 then if q<d then m,d=x,q end elseif not muertos[x] and q<140 then muertos[x]=true _G.caen+=1 end end end
if m then local a=r.Position.Unit local w=m.HumanoidRootPart.Position-r.Position w=w-a*w:Dot(a) if w.Magnitude>.5 then w=w.Unit workspace.CurrentCamera.CFrame=CFrame.lookAt(r.Position-w*12+a*4,r.Position+w*6,a) end end end) return ""''')
MIRA_SV='''local n=0 for _,x in game:GetService("CollectionService"):GetTagged("Combatiente") do n+=1 end local s=game:GetService("Stats") return string.format("servidor: %d hijos del mundo, %d piezas en total, %d combatientes, latido %.1f ms, memoria %.0f MB",#workspace:GetChildren(),#workspace:GetDescendants(),n,s.HeartbeatTimeMs,s:GetTotalMemoryUsageMb())'''
MIRA_CL='''local n,t0=0,os.clock() while os.clock()-t0<1 do game:GetService("RunService").RenderStepped:Wait() n+=1 end local e=0 for _,x in workspace.CurrentCamera:GetDescendants() do e+=1 end return string.format("pantalla: %d hijos, %d en la cámara, %d fps, caen %d, muere %d",#workspace:GetChildren(),e,n,_G.caen,_G.mueres)'''
def anota(que): x=f"{(time.time()-t)/60:.1f} min {que} | {g.sv(MIRA_SV,40)} | {g.cl(MIRA_CL)}"; L.append(x); print(x,flush=True)
anota("al empezar"); i=0
while time.time()-t<minutos*60:
    n,e,s,alto=C[i%len(C)]; i+=1
    x=g.sv(f'''local K=game.ReplicatedStorage.Compartido local E=require(K.Esfera) local P=require(K.Planeta) local Z=require(K.Zonas) local J=game.Players:GetPlayers()[1] if not J.Character then return "sin personaje" end local q=P.Punto("{n}",{e},{s}) q=Z.Suelo(q+E.Arriba(q)*{alto},{alto}+110) if not q then return "sin suelo" end pcall(J.RequestStreamAroundAsync,J,q,8) local p=(E.Marco(q)*CFrame.new(0,0,22)).Position p=Z.Suelo(p+E.Arriba(p)*20,60) or q J.Character:PivotTo(E.Marco(p+E.Arriba(p)*3.4,q-p)) return "ok"''',40)
    if x!="ok": print(n,x[:120],flush=True); time.sleep(3); continue
    time.sleep(1.2); g.teclas(('d','W')); g.raton(('m',300,150),('d',)); ini=time.time()
    for tecla in ("One","Two","Three","Four","Five"):
        if time.time()-ini>16: break
        time.sleep(2.2); g.teclas(('p',tecla))
    g.raton(('u',)); g.teclas(('u','W'))
    if i%4==0: anota(f"campamento {i}, {n}")
anota("al terminar"); time.sleep(20); anota("20 s después, quieto"); print(avisos(g)); r.cerrar()
