"""Los poderes de un jugador contra el muñeco quieto: cuatro fotos de cada uno, el daño y si lo tumbó.
Uso: poderes.py salida Id[:distancia[:segundos]] … [tierra=…]   (los Id están en Compartido/Poderes; "todos" son los de los jefes)
Los pone en la barra directamente. Cómo se aprenden con las piedras se prueba en premios.py."""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
A=sys.argv[2:]; tierra=next((a[7:] for a in A if a.startswith("tierra=")),"Isla de Llegada"); D=[(a.split(":")+["",""])[:3] for a in A if "=" not in a]
r,g=juega(); t=time.time(); TECLA=["One","Two","Three","Four"]
print(a_tierra(g,tierra),quieto(g,"Vecino"))
en_servidor(g,'''local S=game.ServerScriptService.Servidor local Pe=require(S.Perfiles) local Po=require(game.ReplicatedStorage.Compartido.Poderes) local C=require(S.Combatiente) local J=game.Players:GetPlayers()[1]
local o={} for id,p in Po do o[#o+1]=id..":"..p.Orden..":"..p.Preparacion..":"..(p.De or "")..":"..p.Pieza end workspace:SetAttribute("Poderes",table.concat(o,";"))
workspace:GetAttributeChangedSignal("Dale"):Connect(function() local id=workspace:GetAttribute("Dale"):split(":")[1] local p=Pe.De(J) local n=Po[id].Orden p.Poderes[id]=true p.Barra[n]=id for _,k in {J.Backpack,J.Character} do for _,x in k:GetChildren() do if x:GetAttribute("Casilla")==n then x:SetAttribute("Accion",id) x.Name=Po[id].Nombre end end end
 local m=J.Character for a in m:GetAttributes() do if a:sub(1,6)=="Listo_" then m:SetAttribute(a,0) end end m:SetAttribute("Furia",0) m.Humanoid.Health=60 local v=workspace:FindFirstChild("Vecino") if v then v.Humanoid.MaxHealth=1000 v.Humanoid.Health=1000 end end)''')
P={}
for _ in range(20):
    x=g.sv('return tostring(workspace:GetAttribute("Poderes"))')
    if x!="nil": P={q.split(":")[0]:q.split(":")[1:] for q in x.split(";")}; break
    time.sleep(.3)
if D and D[0][0]=="todos": D=[[i,D[0][1],D[0][2]] for i in sorted(P,key=lambda i:(P[i][0],i)) if P[i][2]]
g.cl('game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) return ""')
L=[]
for k,(i,dist,seg) in enumerate(D):
    n,prep,_,pieza=P[i]; prep=float(prep); dist=float(dist or 12); seg=float(seg or 1.3)
    for vez,mom in enumerate(((prep*.6,prep+.55),(prep+.2,prep+seg))):
        g.sv(f'workspace:SetAttribute("Dale","{i}:{k}{vez}") return ""'); quieto(g,"Vecino"); junto(g,"Vecino",dist); time.sleep(.3)
        g.cl(f'''local s=game:GetService("RunService") pcall(s.UnbindFromRenderStep,s,"cine") local P=game.Players.LocalPlayer local a0,b0=P.Character.HumanoidRootPart.Position,workspace.Vecino.HumanoidRootPart.Position local a=a0.Unit local w=a:Cross((b0-a0).Unit).Unit local c0=a0:Lerp(b0,.55) local ojo=c0+w*{max(dist*.95,12)}+a*{max(dist*.3,4)}-(b0-a0).Unit*3
s:BindToRenderStep("cine",Enum.RenderPriority.Last.Value,function() workspace.CurrentCamera.CFrame=CFrame.lookAt(ojo,c0+a*1.5,a) end) return ""'''); time.sleep(.25)
        x=g.cl('local v=workspace.CurrentCamera:WorldToViewportPoint(workspace.Vecino.HumanoidRootPart.Position) return string.format("%d %d",v.X,v.Y)').split(); g.raton(('m',int(x[0]),int(x[1])-58)); time.sleep(.15)
        g.sv(YO.replace("P.Character","P.Character")+'_G.v0=workspace.Vecino.Humanoid.Health _G.y0=h.Health _G.tu=false local v=workspace.Vecino task.spawn(function() local t0=os.clock() while os.clock()-t0<3.2 do if (v:GetAttribute("DerribadoHasta") or 0)>workspace:GetServerTimeNow() then _G.tu=true end task.wait() end end) return ""')
        g.teclas(('p',TECLA[int(n)-1])); ini=time.time()
        for f,mo in enumerate(mom):
            time.sleep(max(0,ini+mo-.18-time.time())); nom=f"p{k}_{vez}{f}"; foto(g,nom); recorta(nom,.62); L.append((nom,i if vez+f==0 else " "))
        time.sleep(max(0,ini+prep+1.7-time.time()))
        if vez: print(f"{i:16} {pieza:11} daño",g.sv('local v=workspace:FindFirstChild("Vecino") local J=game.Players:GetPlayers()[1] return v and string.format("%.1f",_G.v0-v.Humanoid.Health)..(_G.tu and ", lo tumba" or "")..string.format("; él pasó de %.0f a %.0f",_G.y0,J.Character.Humanoid.Health) or "sin vecino"'))
    L[-4:]=[L[-4],L[-2],L[-3],L[-1]]
sin_cine(g); print(avisos(g)); print(round(time.time()-t,1)); r.cerrar(); mosaico(sys.argv[1],4,L)
