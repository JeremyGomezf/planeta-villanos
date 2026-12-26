"""Unirse a un bando con su bandera, armar un escuadrón por el chat, la ciudad segura y conquistar una tierra.
Uso: bandos.py [banderas] [conquista] ["tierra=Cumbres del Trueno"]"""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
A=sys.argv[1:]; tierra=next((a[7:] for a in A if a.startswith("tierra=")),"Cumbres del Trueno"); todo=not any(a in("banderas","conquista") for a in A); r,g=juega(); t=time.time(); L=[]
SOY=lambda: g.sv('local J=game.Players:GetPlayers()[1] local c=J.Character return string.format("equipo %s, bando en la lista %s, en paz %s, velocidad %.1f",tostring(c:GetAttribute("Equipo")),J.Team and J.Team.Name or "ninguno",tostring(c:GetAttribute("EnPaz")),c.Humanoid.WalkSpeed)')
IR='local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local Z=require(game.ReplicatedStorage.Compartido.Zonas) local J=game.Players:GetPlayers()[1] local function ir(tierra,e,n,m) local q=P.Punto(tierra,e,n) pcall(J.RequestStreamAroundAsync,J,q,8) local s=Z.Suelo(q+E.Arriba(q)*200,300) J.Character:PivotTo(E.Marco(s+E.Arriba(s)*4,m and P.Punto(tierra,m[1],m[2])-s or nil)) end '
CHAT='local L={} for _,m in _G.chat or {} do L[#L+1]=m end return table.concat(L," | ")'
g.cl('_G.chat={} game:GetService("TextChatService").MessageReceived:Connect(function(m) table.insert(_G.chat,m.Text) end) return ""')
if todo or "banderas" in A:
    g.sv(IR+'ir("Isla de Llegada",-26,-34,{-26,-44}) return ""',30); time.sleep(1.5)
    g.cl('game:GetService("RunService"):BindToRenderStep("cine",Enum.RenderPriority.Last.Value,function() local R=game.Players.LocalPlayer.Character.HumanoidRootPart local a=R.Position.Unit workspace.CurrentCamera.CFrame=CFrame.lookAt(R.Position-R.CFrame.LookVector*30+R.CFrame.RightVector*-14+a*9,R.Position+a*7+R.CFrame.RightVector*-14,a) end) return ""')
    print("antes:",SOY()); time.sleep(.6); foto(g,"bd0"); L.append(("bd0","las banderas"))
    g.teclas(('d','E'),('w',800),('u','E')); time.sleep(.8); print("tras la E:",SOY()); foto(g,"bd1"); L.append(("bd1","ya unido")); print("  el botón dice:",g.cl('local o={} for _,p in game:GetService("CollectionService"):GetTagged("Bandera") do o[#o+1]=p.ObjectText.." "..p.ActionText end return table.concat(o,", ")'))
    g.teclas(('d','E'),('w',800),('u','E')); time.sleep(.8); print("otra vez:",SOY()); sin_cine(g)
    for x in ("/escuadron Los Cuatro","/escuadron"): g.cl(f'game:GetService("TextChatService").TextChannels.RBXGeneral:SendAsync("{x}") return ""'); time.sleep(1.2); print(x,"->",SOY(),"| chat:",g.cl(CHAT))
    g.sv(IR+'ir("Colinas Tranquilas",0,0) return ""',30); time.sleep(1.5); print("en Colinas Tranquilas:",SOY())
if todo or "conquista" in A:
    en_servidor(g,'''local S=game.ServerScriptService.Servidor local B=require(S.Bandos) local Co=require(S.Conquista) local C=require(S.Combatiente) local D=require(S.Dano) local T=require(S.Territorios) local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local En=require(S.Enemigos) local J=game.Players:GetPlayers()[1]
if B.De(J)~="Renegados" then B.Elegir(J,"Renegados") end local d=T["'''+tierra+'''"].Regentes[1] local q=P.Punto("'''+tierra+'''",d[1],d[2]) pcall(J.RequestStreamAroundAsync,J,q,8) local jefe local t0=os.clock() repeat task.wait(.2) for _,m in workspace:GetChildren() do local c=C.Obtener(m) if c and c.Gigante and m.Name==En[d[3]].Diseno.Nombre and C.Vivo(c) then jefe=c end end until jefe or os.clock()-t0>8
workspace:GetAttributeChangedSignal("Haz"):Connect(function() local x=workspace:GetAttribute("Haz"):split(":") if x[1]=="vida" then J.Character.Humanoid.MaxHealth=1e5 J.Character.Humanoid.Health=1e5 elseif x[1]=="dueno" then local n={} for tierra in T do local d=Co.Dueno(tierra) if d then n[#n+1]=tierra.."="..d.." jefe al "..Co.Debilidad(tierra) end end local eq={} for _,m in workspace:GetChildren() do local c=C.Obtener(m) if c and not c.Jugador and (c.Raiz.Position-J.Character.HumanoidRootPart.Position).Magnitude<420 then local k=m.Name.." de "..c.Equipo eq[k]=(eq[k] or 0)+1 end end for k,v in eq do n[#n+1]=v.." "..k end workspace:SetAttribute("Dio",table.concat(n,", ")) elseif x[1]=="defiende" then J.Character.Humanoid.MaxHealth=1e5 J.Character.Humanoid.Health=1e5 local R=J.Character.HumanoidRootPart local b for _,m in workspace:GetChildren() do if m.Name=="Bandera" and (m:GetPivot().Position-R.Position).Magnitude<300 then b=m end end if b then local p=b.Pie.Position J.Character:PivotTo(E.Marco(p+p.Unit*2,R.CFrame.LookVector)*CFrame.new(0,0,-6)) end local n=0 for _,m in workspace:GetChildren() do local c=C.Obtener(m) if c and not c.Jugador and C.Vivo(c) and not c.Gigante and (c.Raiz.Position-R.Position).Magnitude<40 then n+=1 D.Golpear(C.Obtener(J.Character),c,{Dano=60,Origen=R.Position,PegaEnSuelo=true,Derribo=1}) end end workspace:SetAttribute("Dio","contra "..n)
elseif x[1]=="lejos" then local a=J.Character.HumanoidRootPart J.Character:PivotTo(a.CFrame*CFrame.new(0,3,120)) end end)
J.Character.Humanoid.MaxHealth=1e5 J.Character.Humanoid.Health=1e5 J.Character:PivotTo(E.Marco(jefe.Raiz.Position+E.Arriba(q)*2,jefe.Raiz.CFrame.LookVector)*CFrame.new(0,0,-14)) task.wait(1.5) local yo=C.Obtener(J.Character) for i=1,8 do if C.Vivo(jefe) then D.Golpear(yo,jefe,{Dano=jefe.Humanoide.MaxHealth/4,Origen=yo.Raiz.Position,PegaEnSuelo=true}) task.wait(.15) end end workspace:SetAttribute("Dio","cayó") task.wait(150)''')
    k=[0]
    def haz(x,e=.3): k[0]+=1; g.sv(f'workspace:SetAttribute("Haz","{x}:{k[0]}") return ""'); time.sleep(e); return g.sv('return tostring(workspace:GetAttribute("Dio"))')
    for i in range(20):
        time.sleep(.7); b=g.sv('local b for _,x in workspace:GetChildren() do if x.Name=="Bandera" and (x:GetPivot().Position-game.Players:GetPlayers()[1].Character:GetPivot().Position).Magnitude<300 then b=x end end return b and "sí" or ""')
        if b: break
    print("bandera:",b,"tras",round(time.time()-t,1))
    VER='local b for _,x in workspace:GetChildren() do if x.Name=="Bandera" and (x:GetPivot().Position-game.Players.LocalPlayer.Character:GetPivot().Position).Magnitude<300 then b=x end end '
    g.cl(VER+'if not b then return "" end local p=b.Pie.Position local a=p.Unit local w=(b.Tela.CFrame.LookVector-a*b.Tela.CFrame.LookVector:Dot(a)).Unit game:GetService("RunService"):BindToRenderStep("cine",Enum.RenderPriority.Last.Value,function() workspace.CurrentCamera.CFrame=CFrame.lookAt(p+w*36+a*13+a:Cross(w)*12,p+a*9,a) end) return ""')
    ALT='local b for _,x in workspace:GetChildren() do if x.Name=="Bandera" and (x:GetPivot().Position-game.Players:GetPlayers()[1].Character:GetPivot().Position).Magnitude<300 then b=x end end return b and string.format("%.1f",(b.Tela.Position-b.Pie.Position):Dot(b.Pie.Position.Unit)) or "no hay"'
    for i in range(3): foto(g,f"cq{i}"); L.append((f"cq{i}",f"a {i*9} s")); print("  altura de la tela:",g.sv(ALT),"|",haz("defiende")); time.sleep(4); haz("defiende"); time.sleep(4)
    print("quién es quién:",haz("dueno"))
    t1=time.time(); ult=""
    while time.time()-t1<115:
        time.sleep(4); x=g.sv(ALT); y=haz("defiende",.1); print(x,y,end="; ")
        if "es suya" in g.cl(CHAT) or x=="no hay": break
    foto(g,"cq3"); L.append(("cq3","arriba")); print("altura al final:",x,"| chat:",g.cl(CHAT)); time.sleep(1.5); print("de quién es:",haz("dueno")); sin_cine(g)
print(avisos(g)); print(round(time.time()-t,1)); r.cerrar(); mosaico("bandos",3,L)
