"""Dos jugadores a la vez, en el norte y en el sur: que en el servidor y en las dos pantallas pase lo mismo.
dos.py [llegan camina golpes bloqueo fija poderes muerte agua jefe bandos paz suelo seva viaje]. Abre tres ventanas más de Studio: cierren lo demás, usa mucha memoria."""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
def grupos(r):
    L=r.lista(); E=[x["id"] for x in L if LUGAR in json.dumps(x)]; G=[x["id"] for x in L if x.get("placeId")==studio.PLACE]; return L,E,G
def lanza(n=2):
    r=Red(); L=E=G=None
    for _ in range(60):
        time.sleep(.5); L,E,G=grupos(r)
        if E: break
    antes=[x["id"] for x in L]; json.dump(dict(E=E[0],antes=antes),open("redondo/duo.json","w")); g=V(r,E[0])
    print(lua(g,'''local s=game:GetService("StudioTestService") task.spawn(function() local ok,x=pcall(function() return s:ExecuteMultiplayerTestAsync(%d,"prueba") end) print("varios jugadores: fin",ok,x) end) return "lanzado"'''%n)); t=time.time()
    while time.time()-t<110:
        time.sleep(1.5); L=r.lista(); nuevos=[x for x in L if x["id"] not in antes]
        if len(nuevos)>=n+1: break
    print("ventanas nuevas",len(nuevos),round(time.time()-t,1),"s",[{k:v for k,v in x.items() if k!="id"} for x in nuevos]); r.cerrar()
def entra(n=2):
    d=json.load(open("redondo/duo.json")); r=Red(); w={"E":V(r,d["E"])}
    for _ in range(40):
        time.sleep(.5); nuevos=[x["id"] for x in r.lista() if x["id"] not in d["antes"]]
        if len(nuevos)>=n+1: break
    def ver(i):
        v=V(r,i); t=lua(v,'return "servidor"',"Server",20)
        if t=="servidor": w["S"]=v; return
        t=lua(v,'return game.Players.LocalPlayer.Name',"Client",20)
        if t.startswith("Player"): w[t[6:]]=v
        else: print("sin identificar",i[:8],t[:120])
    par(*[(lambda i=i: ver(i)) for i in nuevos])
    for k,v in w.items(): v.cl=lambda c,seg=25,v=v: lua(v,c,"Client",seg); v.sv=lambda c,seg=25,v=v: lua(v,c,"Server",seg)
    return r,w
from cierra import cierra as termina
lanza(); r,w=entra(); S,A,B=w["S"],w["1"],w["2"]; t=time.time(); SUR="El Refugio"
VE='''local function ve(n) local m=workspace:FindFirstChild(n) local R=m and m:FindFirstChild("HumanoidRootPart") if not R then return n.." no se ve" end local a=R.Position.Unit local h=m.Humanoid local an={} local A=h:FindFirstChildOfClass("Animator") for _,t in A and A:GetPlayingAnimationTracks() or {} do if t.WeightCurrent>.3 then an[#an+1]=(t.Animation and t.Animation.Name or t.Name)..string.format("%.1f",t.WeightCurrent) end end local v=R.AssemblyLinearVelocity
 return string.format("%s vida %d alt %.1f ladeo %.1f° vel %.0f sube %.0f %s%s [%s]",n,h.Health,R.Position.Magnitude-1561,math.deg(math.acos(math.clamp(R.CFrame.UpVector:Dot(a),-1,1))),(v-a*v:Dot(a)).Magnitude,v:Dot(a),h:GetState().Name,h.PlatformStand and " SUELTO" or "",table.concat(an," ")) end '''
def ven(n,txt=""):
    for k,v in (("servidor",S.sv),("ventana 1",A.cl),("ventana 2",B.cl)): print(f"  {txt} {k}: {v(VE+f'return ve({chr(34)}{n}{chr(34)})')}")
def coloca(zona,sep=5,lado=0):
    """Pone a los dos cara a cara, a 'sep' studs, junto a un punto de aparición de la zona."""
    n={"norte":"Isla de Llegada","sur":SUR}.get(zona,zona)
    x=S.sv(f'''local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local q=RaycastParams.new() q.IgnoreWater=true q.FilterDescendantsInstances=game:GetService("CollectionService"):GetTagged("Combatiente") local m,mejor
 for _,o in workspace:GetDescendants() do if o:IsA("SpawnLocation") and P.En(o.Position).Nombre=="{n}" then local a=E.Arriba(o.Position) local libre=0 for k=0,11 do local d=(E.Marco(o.Position).Rotation*CFrame.Angles(0,k*math.pi/6,0)).LookVector local f=workspace:Raycast(o.Position+a*3,d*40,q) libre+=f and f.Distance or 40 end if not mejor or libre>mejor then m,mejor=o,libre end end end
 if not m then return "sin punto" end local a=E.Arriba(m.Position) local M=E.Marco(m.Position,m.CFrame.LookVector)
 for k,j in {{game.Players.Player1,game.Players.Player2}} do pcall(j.RequestStreamAroundAsync,j,m.Position,8) local s=k==1 and 1 or -1 local p=(M*CFrame.new({lado},0,s*{sep}/2)).Position local b=E.Arriba(p) local f=workspace:Raycast(p+b*30,b*-70,q) p=(f and f.Position or p)+b*3.4 j.Character:PivotTo(E.Marco(p,M.LookVector*s)) j.Character.Humanoid.Health=100 end _G.M=M return string.format("en {n}, despeje medio %.0f",mejor/12)''',40)
    time.sleep(1.2); mira(A,"Player1"); mira(B,"Player2"); time.sleep(.3); return x
def mira(v,yo,inc=.2):
    v.cl('local c=game.Players.LocalPlayer.Character local R=c.HumanoidRootPart local a=R.Position.Unit local f=R.CFrame.LookVector workspace.CurrentCamera.CFrame=CFrame.lookAlong(R.Position-f*12+a*5,(f-a*%s).Unit,a) return ""'%inc); v.raton(('m',300,200),('w',50))
def graba(v,dm,n,seg,cada=.15):
    lua(v,f'''_G.T={{}} local m=workspace["{n}"] local R=m.HumanoidRootPart local o=R.Position local t0=os.clock() task.spawn(function() while os.clock()-t0<{seg} do if not R.Parent then break end local a=R.Position.Unit local d=R.Position-o table.insert(_G.T,string.format("%.1f:h%.1f d%.1f i%.0f%s",os.clock()-t0,d:Dot(o.Unit),(d-o.Unit*d:Dot(o.Unit)).Magnitude,math.deg(math.acos(math.clamp(R.CFrame.UpVector:Dot(a),-1,1))),m.Humanoid.PlatformStand and "*" or "")) task.wait({cada}) end end) return ""''',dm,20)
def cinta(v,dm): return lua(v,'return table.concat(_G.T or {}," ")',dm,20)
def suave(v,n,seg):
    """Cuadro a cuadro, en la pantalla de v: saltos de posición, ladeo y altura al suelo de otro."""
    v.cl(f'''_G.s={{n=0,mx=0,q=0,til=0,lo=99,hi=-99,rec=0}} local s=_G.s local R=workspace["{n}"].HumanoidRootPart local ant=R.Position local t0=os.clock() local q=RaycastParams.new() q.IgnoreWater=true q.FilterDescendantsInstances=game:GetService("CollectionService"):GetTagged("Combatiente") local vm=0 local k k=game:GetService("RunService").RenderStepped:Connect(function(dt) if os.clock()-t0>{seg} then k:Disconnect() return end local p=R.Position local d=(p-ant).Magnitude ant=p s.n+=1 s.rec+=d s.mx=math.max(s.mx,d) if d<.01 then s.q+=1 end local a=p.Unit s.til=math.max(s.til,math.deg(math.acos(math.clamp(R.CFrame.UpVector:Dot(a),-1,1)))) local f=workspace:Raycast(p,a*-20,q) if f then s.lo=math.min(s.lo,f.Distance) s.hi=math.max(s.hi,f.Distance) end end) return ""''')
def lee_suave(v): return v.cl('local s=_G.s return string.format("cuadros %d, recorrió %.0f, mayor paso %.2f studs, quietos %d, ladeo máx %.1f°, altura al suelo de %.2f a %.2f",s.n,s.rec,s.mx,s.q,s.til,s.lo,s.hi)')
def oye(v,n,seg,cada=.1):
    """Qué sonidos del cuerpo de n suenan en la pantalla de v, y en qué estado lo tiene."""
    v.cl(f'''_G.o={{}} local m=workspace["{n}"] local R,h=m.HumanoidRootPart,m.Humanoid local t0=os.clock() local ult="" task.spawn(function() while os.clock()-t0<{seg} do local q={{}} for _,x in R:GetChildren() do if x:IsA("Sound") and x.Playing and x.Volume>0 then q[#q+1]=x.Name..(x.Volume~=.65 and string.format("(%.2f)",x.Volume) or "") end end local k=h:GetState().Name.." ["..table.concat(q," ").."]" if k~=ult then ult=k table.insert(_G.o,string.format("%.1f %s",os.clock()-t0,k)) end task.wait() end end) return ""''')
def oido(v): return v.cl('return table.concat(_G.o or {}," | ")')
def errores():
    for k,v,dm in (("servidor",S,"Server"),("ventana 1",A,"Client"),("ventana 2",B,"Client")): print("  consola",k,lua(v,'local o={} for _,l in game:GetService("LogService"):GetLogHistory() do if l.messageType==Enum.MessageType.MessageError or (l.messageType==Enum.MessageType.MessageWarning and not l.message:find("roblox%-mcp")) then o[l.message:sub(1,170)]=(o[l.message:sub(1,170)] or 0)+1 end end local t={} for m,n in o do t[#t+1]=n.."× "..m end return #t.." distintos: "..table.concat(t," / ",1,math.min(#t,6))',dm,20))
def vidas(): return S.sv('local o={} for _,j in game.Players:GetPlayers() do local c=j.Character table.insert(o,j.Name.." "..math.floor(c.Humanoid.Health+.5)) end return table.concat(o,", ")')
P={}
def parte(f): P[f.__name__]=f; return f
@parte
def llegan():
    print(S.sv('local P=require(game.ReplicatedStorage.Compartido.Planeta) local E=require(game.ReplicatedStorage.Compartido.Esfera) local o={} for _,j in game.Players:GetPlayers() do local p=j.Character.HumanoidRootPart.Position o[#o+1]=string.format("%s en %s, a %.1f sobre el mar",j.Name,P.En(p).Nombre,E.Altura(p)) end return table.concat(o," | ")')); ven("Player1"); ven("Player2")
@parte
def camina():
    print(coloca(ZONA,8)); oye(B,"Player1",7); suave(B,"Player1",3.2); A.teclas(('d','W'),('w',1500)); ven("Player1","corriendo"); A.teclas(('w',400),('u','W')); time.sleep(1.2); print("  lo que ve la 2:",lee_suave(B)); graba(B,"Client","Player1",1.4,.1); A.teclas(('p','Space')); time.sleep(1.5); print("  salto visto por la 2:",cinta(B,"Client")[:420]); time.sleep(.5); print("  lo que oye la 2:",oido(B)[:900])
@parte
def golpes():
    print(coloca(ZONA,5)); time.sleep(2.3); print("  antes",vidas()); [graba(v,dm,"Player2",5,.25) for v,dm in ((S,"Server"),(A,"Client"),(B,"Client"))]
    A.raton(('m',300,150),('d',),('w',1500),('u',)); time.sleep(.1); print("  después",vidas()); time.sleep(3.6)
    for k,v,dm in (("servidor",S,"Server"),("ventana 1",A,"Client"),("ventana 2",B,"Client")): print("  Player2 en",k,cinta(v,dm)[:640])
    ven("Player2","ya de pie")
@parte
def bloqueo():
    # la tecla se suelta aparte: cada llamada ocupa la conexión hasta que termina
    print(coloca(ZONA,5)); time.sleep(2.3); print("  antes",vidas()); B.teclas(('d','F'),('w',100)); time.sleep(.5); A.raton(('m',300,150),('d',),('w',900),('u',)); time.sleep(.2); print("  después de pegarle a su guardia",vidas(),"| bloqueando:",S.sv('return tostring(workspace.Player2:GetAttribute("Bloqueando"))')); B.teclas(('u','F'),('w',50)); ven("Player2")
@parte
def fija():
    print(coloca(ZONA,12)); A.teclas(('p','T')); time.sleep(.5); A.cl('''_G.f={} local t0=os.clock() local k k=game:GetService("RunService").RenderStepped:Connect(function() if os.clock()-t0>3.5 then k:Disconnect() return end local c=game.Players.LocalPlayer.Character.HumanoidRootPart local e=workspace.Player2.HumanoidRootPart local C=workspace.CurrentCamera local a=c.Position.Unit local function pl(v) return (v-a*v:Dot(a)).Unit end table.insert(_G.f,{math.deg(pl(C.CFrame.LookVector):Angle(pl(e.Position-C.CFrame.Position))),math.deg(pl(c.CFrame.LookVector):Angle(pl(e.Position-c.Position))),math.abs(math.deg(math.asin(C.CFrame.RightVector:Dot(C.CFrame.Position.Unit))))}) end) return ""''')
    B.teclas(('d','D'),('w',1500),('u','D'),('d','A'),('w',1300),('u','A')); time.sleep(.8); print("  fijado:",A.cl('local m={0,0,0} for _,q in _G.f do for i=1,3 do m[i]=math.max(m[i],q[i]) end end return string.format("%d cuadros; cámara a %.0f° del rival como mucho, cuerpo a %.0f°, ladeo de cámara %.2f°, marca %s",#_G.f,m[1],m[2],m[3],tostring(game.Players.LocalPlayer.PlayerGui.Fijado.Enabled))')); ven("Player1","mirándolo"); A.teclas(('p','T'))
@parte
def poderes():
    for tecla,nom,sep in (("One","Lanza Solar",16),("Two","Pozo Negro",20),("Three","Paso Espectral",14)):
        coloca(ZONA,sep); time.sleep(3.2); A.teclas(('p','T')); time.sleep(.4); a=vidas(); d0=S.sv('return string.format("%.1f",(workspace.Player1.HumanoidRootPart.Position-workspace.Player2.HumanoidRootPart.Position).Magnitude)'); graba(B,"Client","Player2",3,.3); A.teclas(('p',tecla)); time.sleep(3.1); print(f"  {nom}: {a} -> {vidas()} | separación {d0} ->",S.sv('return string.format("%.1f",(workspace.Player1.HumanoidRootPart.Position-workspace.Player2.HumanoidRootPart.Position).Magnitude)'),"|",cinta(B,"Client")[:330]); A.teclas(('p','T'))
    ven("Player2"); ven("Player1")
@parte
def muerte():
    print(coloca(ZONA,5)); time.sleep(2.4); S.sv('workspace.Player2.Humanoid.Health=3 return ""'); oye(B,"Player2",2.5); A.raton(('m',300,150),('d',),('w',60),('u',)); t1=time.time()
    for k in (.5,1.5,2.4): time.sleep(max(0,k-(time.time()-t1))); ven("Player2",f"{k} s después")
    print("  lo que oye:",oido(B)[:300]); print(S.sv('local m=workspace:FindFirstChild("Player2") if m and m.Humanoid.Health<=0 then game.Players.Player2.CharacterAdded:Wait() end task.wait(1.5) return "volvió"',20)); ven("Player2","de vuelta")
@parte
def agua():
    print(S.sv(f'''local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local T for _,t in P.Tierras do if t.Nombre=="{"Isla de Llegada" if ZONA=="norte" else SUR}" then T=t end end local M=E.Marco(T.Direccion*E.RADIO) local pr=RaycastParams.new() pr.IgnoreWater=true local q for w=0,350,10 do local eje=(M*CFrame.Angles(0,math.rad(w),0)).RightVector local d=CFrame.fromAxisAngle(eje,-(T.Radio+40)/E.RADIO)*T.Direccion local f=workspace:Raycast(d*(E.RADIO+80),d*-160,pr) if f and E.Altura(f.Position)<-9 and E.HayMar(d*(E.RADIO-3)) then q=d*(E.RADIO+3) break end end if not q then return "sin mar cerca" end
 for k,j in {{game.Players.Player1,game.Players.Player2}} do pcall(j.RequestStreamAroundAsync,j,q,8) j.Character:PivotTo(E.Marco(q)*CFrame.new(0,0,k==1 and 4 or -4)*CFrame.Angles(0,k==1 and 0 or math.pi,0)) end task.wait(1.5) return "en el mar"''',30)); oye(B,"Player1",5); mira(A,"Player1",.02); ven("Player1","flotando"); suave(B,"Player1",2.4); A.teclas(('d','W'),('w',1300)); ven("Player1","nadando"); A.teclas(('u','W')); time.sleep(.9); print("  lo que ve la 2:",lee_suave(B)); print("  lo que oye la 2:",oido(B)[:500])
@parte
def jefe():
    """Los dos contra El Casero: su vida crece, cada uno se lleva un frasco y el suero se le nota en la otra pantalla."""
    if ZONA=="sur": return
    en_servidor(S,"""local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local Z=require(game.ReplicatedStorage.Compartido.Zonas) local V=game.ServerScriptService.Servidor local C=require(V.Combatiente) local D=require(V.Dano) local B=require(V.Banda) local T=require(V.Tecnicas)
local o={} local function di(x) o[#o+1]=x workspace:SetAttribute("Sale",table.concat(o," | ")) end local q=P.Punto("Ciudad Doble",174,-132) q=Z.Suelo(q+E.Arriba(q)*60,90) local J={game.Players.Player1,game.Players.Player2}
for i,j in J do pcall(j.RequestStreamAroundAsync,j,q,8) local p=(E.Marco(q)*CFrame.Angles(0,i*2,0)*CFrame.new(0,0,12)).Position p=Z.Suelo(p+E.Arriba(p)*8,20) j.Character:PivotTo(E.Marco(p+E.Arriba(p)*3.2,q-p)) j.Character.Humanoid.MaxHealth=1e5 j.Character.Humanoid.Health=1e5 end
local m=workspace:WaitForChild("El Casero",15) local c=C.Obtener(m) for _,t in B.Casero.Tecnicas do c.Listas[t]=1e13 end task.wait(1.5)
local function pega(i,n) local y=C.Obtener(J[i].Character) D.Golpear(y,c,{Dano=n,Origen=y.Raiz.Position,Fuerte=true}) end
pega(1,10) task.wait(.4) di(string.format("con uno %d/%d",c.Humanoide.Health,c.Humanoide.MaxHealth)) pega(2,10) task.wait(.4) di(string.format("con dos %d/%d",c.Humanoide.Health,c.Humanoide.MaxHealth)) workspace:SetAttribute("Fase","listo") task.wait(6)
c.Humanoide.Health=5 pega(1,10) local F repeat task.wait(.1) F={} for _,x in workspace:GetChildren() do if x.Name=="Frasco" then F[#F+1]=x end end until #F>1 di(#F.." frascos en el suelo") local lug={F[1].Position,F[2].Position} local function lleva(j) local n=0 for _,t in j.Backpack:GetChildren() do if t:GetAttribute("Suero") then n+=1 end end return n end
for _,l in lug do J[1].Character:PivotTo(E.Marco(l+E.Arriba(l)*2.4)) task.wait(.9) end di("Player1 pasó por los dos y lleva "..lleva(J[1])) for _,l in lug do J[2].Character:PivotTo(E.Marco(l+E.Arriba(l)*2.4)) task.wait(.9) end di("Player2 lleva "..lleva(J[2])) workspace:SetAttribute("Fase","frascos") task.wait(9) for _,j in J do j.Character.Humanoid.MaxHealth=100 j.Character.Humanoid.Health=100 end""")
    for _ in range(60):
        if S.sv('return tostring(workspace:GetAttribute("Fase"))')=="listo": break
        time.sleep(.4)
    for k,v in (("ventana 1",A),("ventana 2",B)): print("  jefe en",k,v.cl('local m=workspace:FindFirstChild("El Casero") return m and string.format("%d/%d, a %.0f",m.Humanoid.Health,m.Humanoid.MaxHealth,(m:GetPivot().Position-game.Players.LocalPlayer.Character:GetPivot().Position).Magnitude) or "no está"'))
    for _ in range(60):
        if S.sv('return tostring(workspace:GetAttribute("Fase"))')=="frascos": break
        time.sleep(.4)
    print(" ",S.sv('return workspace:GetAttribute("Sale")'))
    par(*[(lambda v=v:(v.teclas(('p','Five'),('w',400)),v.raton(('m',300,150),('d',),('w',60),('u',)))) for v in (A,B)]); time.sleep(1.8)
    for n in ("Player1","Player2"):
        for k,v in (("servidor",S.sv),("ventana 1",A.cl),("ventana 2",B.cl)): print(f"  {n} en {k}:",v(f'local c=workspace["{n}"] return string.format("frascos en la barra %d, suero %s, ancho %.2f, torso %.2f de ancho, vida máxima %d",#(function() local o={{}} for _,t in game.Players["{n}"].Backpack:GetChildren() do if t:GetAttribute("Suero") then o[#o+1]=t end end return o end)(),tostring(c:GetAttribute("Suero")),c.Humanoid.BodyWidthScale.Value,c.UpperTorso.Size.X,c.Humanoid.MaxHealth)'))
@parte
def bandos():
    """Solos se pegan, con el mismo bando o escuadrón no, con bandos distintos sí, y en la ciudad segura nadie se pega."""
    if ZONA=="sur": return
    en_servidor(S,"""local B=require(game.ServerScriptService.Servidor.Bandos) workspace:GetAttributeChangedSignal("Haz"):Connect(function() local x=workspace:GetAttribute("Haz"):split(":") if x[1]=="elige" then B.Elegir(game.Players["Player"..x[2]],x[3]) end end) task.wait(200)""")
    for v in (A,B): v.cl('_G.chat={} game:GetService("TextChatService").MessageReceived:Connect(function(m) table.insert(_G.chat,m.Text) end) return ""')
    k=[0]
    def elige(i,b): k[0]+=1; S.sv(f'workspace:SetAttribute("Haz","elige:{i}:{b}:{k[0]}") return ""'); time.sleep(.6)
    def dice(v,x): v.cl(f'game:GetService("TextChatService").TextChannels.RBXGeneral:SendAsync("{x}") return ""'); time.sleep(1.2)
    def chat(): return " / ".join(v.cl('local t=table.concat(_G.chat," | ") table.clear(_G.chat) return t') for v in (A,B))
    def pega(que,zona=None):
        coloca(zona or ZONA,5); time.sleep(2.2); S.sv('for _,j in game.Players:GetPlayers() do j.Character.Humanoid.Health=100 end return ""'); A.raton(('m',300,150),('d',),('w',1500),('u',)); time.sleep(.15)
        print(f"  {que}:",S.sv('local h=game.Players.Player2.Character.Humanoid local o={} for _,j in game.Players:GetPlayers() do o[#o+1]=j.Name.." en "..(j.Team and j.Team.Name or "ninguno").." a "..string.format("%.1f",j.Character.Humanoid.WalkSpeed).." studs/s" end return string.format("Player2 perdió %.2f | ",100-h.Health)..table.concat(o,", ")')); time.sleep(1.5)
    pega("cada uno por su cuenta"); elige(1,"Conquistadores"); elige(2,"Conquistadores"); pega("los dos Conquistadores"); print("    en la ventana 2 se ve:",B.cl('return game.Players.Player1.Team and game.Players.Player1.Team.Name or "sin equipo"'))
    elige(2,"Conquistadores"); elige(2,"Renegados"); pega("Conquistador contra Renegado")
    dice(A,"/escuadron Pumas"); dice(B,"/escuadrón pumas"); print("  chat:",chat()); pega("en el mismo escuadrón"); dice(B,"/escuadron"); print("  chat:",chat()); pega("la 2 se salió"); pega("en Colinas Tranquilas","Colinas Tranquilas")
@parte
def paz():
    """Los poderes, los de los jefes y los aliados que se invocan: en la ciudad segura no le hacen nada al otro jugador. PODERES=Derrumbe,Trazos para probar solo esos."""
    if ZONA=="norte": return
    solo=[x for x in os.environ.get("PODERES","").split(",") if x]
    en_servidor(S,"""local V=game.ServerScriptService.Servidor local H=require(V.Herramientas) local C=require(V.Combatiente) local Pf=require(V.Perfiles) local Po=require(game.ReplicatedStorage.Compartido.Poderes) local J=game.Players.Player1 workspace:GetAttributeChangedSignal("Aprende"):Connect(function() local id=workspace:GetAttribute("Aprende"):match("%a+") if Pf.De(J).Barra[Po[id].Orden]~=id then local function usa() for _,x in J.Backpack:GetChildren() do if x:GetAttribute("Piedra")==id then H.Aprender(C.Obtener(J.Character),x) return true end end end if not usa() then H.DarPoder(J,id,J.Character:GetPivot().Position) usa() end end workspace:SetAttribute("Sabe",Pf.De(J).Barra[Po[id].Orden].." "..workspace:GetAttribute("Aprende"):match("%d+")) end) task.wait(400)"""); n=0
    for tecla,ids in (("Four",("GuardiaDeHueso","Retazos","AbrazoDeBrea")),("One",("LanzaSolar","Relampago","Trazos")),("Two",("PozoNegro","Derrumbe","ManosDeTumba")),("Three",("PasoEspectral","Estampida"))):
        for id in ids:
            if solo and id not in solo: continue
            n+=1; S.sv(f'workspace:SetAttribute("Aprende","{id} {n}") return ""'); t0=time.time()
            while S.sv('return tostring(workspace:GetAttribute("Sabe"))')!=f"{id} {n}" and time.time()-t0<12: time.sleep(.3)
            L=[]; usado=[]
            for zona in (SUR,"Colinas Tranquilas"):
                coloca(zona,9); S.sv('local m=workspace.Player1 for k,v in m:GetAttributes() do if k:sub(1,6)=="Listo_" then m:SetAttribute(k,0) end end return ""'); time.sleep(2.4); S.sv('local m=game.Players.Player2.Character local h=m.Humanoid h.Health=100 m:SetAttribute("Menos",100) if not m:GetAttribute("Mide") then m:SetAttribute("Mide",true) h.HealthChanged:Connect(function(v) m:SetAttribute("Menos",math.min(m:GetAttribute("Menos"),v)) end) end return ""')
                x=A.cl('local v=workspace.CurrentCamera:WorldToViewportPoint(workspace.Player2.HumanoidRootPart.Position) return string.format("%d %d",v.X,v.Y)').split(); A.raton(('m',int(x[0]),int(x[1])-58),('w',120)); A.teclas(('p',tecla)); time.sleep(6 if id in ("GuardiaDeHueso","Retazos") else 2.8)
                L.append(float(S.sv('return tostring(100-game.Players.Player2.Character:GetAttribute("Menos"))'))); usado.append(S.sv(f'return (workspace.Player1:GetAttribute("Listo_{id}") or 0)>0 and "" or " (NO LO LANZÓ)"'))
                S.sv('for _,x in workspace:GetChildren() do if x:IsA("Model") and x:FindFirstChild("Humanoid") and not game.Players:GetPlayerFromCharacter(x) and x:GetAttribute("Equipo")==workspace.Player1:GetAttribute("Equipo") then x:Destroy() end end return ""')
            print(f"  {id}: le quita {L[0]:.1f} fuera{usado[0]} y {L[1]:.1f} en la ciudad segura{usado[1]}",flush=True)
@parte
def suelo():
    """Lo tumban con el combo y se levanta antes de tiempo con Q; sin el escape lleno, no puede."""
    for lleno in (100,40):
        coloca(ZONA,5); time.sleep(2.3); S.sv(f'workspace.Player2:SetAttribute("Escape",{lleno}) return ""'); A.raton(('m',300,150),('d',),('w',1500),('u',)); q=lambda: S.sv('local m=workspace.Player2 return string.format("derribado %.1f s más, escape %d, intocable %.1f, vida %.0f",math.max(0,(m:GetAttribute("DerribadoHasta") or 0)-workspace:GetServerTimeNow()),m:GetAttribute("Escape") or 0,math.max(0,(m:GetAttribute("IntocableHasta") or 0)-workspace:GetServerTimeNow()),m.Humanoid.Health)')
        a=q(); B.teclas(('p','Q')); time.sleep(.35); print(f"  con el escape a {lleno}: {a} -> con Q: {q()}"); time.sleep(2)
@parte
def seva():
    """Quien se va del juego a media pelea cuenta como vencido. Tiene que ser la última."""
    if ZONA=="norte": return
    coloca(ZONA,5); time.sleep(2.3); b=lambda: S.sv('return tostring(game.Players.Player1.leaderstats.Bajas.Value)'); antes=b(); A.raton(('m',300,150),('d',),('w',60),('u',)); time.sleep(1); print("  vida",vidas()); S.sv('game.Players.Player2:Kick("prueba") return ""'); time.sleep(1.5); print("  bajas de Player1:",antes,"->",b())
@parte
def viaje():
    """De un lado del planeta al otro de golpe, varias veces: nadie puede atravesar el suelo antes de que se cargue."""
    if ZONA=="sur": return
    for z in ("sur","norte","sur","Ciudad Doble","sur","norte"):
        S.sv('_G.V={} local t0=os.clock() task.spawn(function() while os.clock()-t0<7 do for _,j in game.Players:GetPlayers() do local c=j.Character local R=c and c:FindFirstChild("HumanoidRootPart") if R then local v=_G.V[j.Name] or {baja=1e9,vida=1e9,pausa=0} _G.V[j.Name]=v v.baja=math.min(v.baja,R.Position.Magnitude-1561) v.vida=math.min(v.vida,c.Humanoid.Health) v.pausa+=j.GameplayPaused and .1 or 0 end end task.wait(.1) end end) return ""')
        print(" ",coloca(z,5)); time.sleep(4.5); print("   ",S.sv('local o={} for n,v in _G.V do o[#o+1]=string.format("%s: lo más bajo %.1f, vida mínima %.0f, en pausa %.1f s",n,v.baja,v.vida,v.pausa) end table.sort(o) return table.concat(o," | ")'))
for ZONA in ("norte","sur"):
    for p in sys.argv[1:] or P: print("==",p,ZONA,round(time.time()-t)); P[p]()
errores(); print(round(time.time()-t,1),"s"); r.cerrar(); termina()
