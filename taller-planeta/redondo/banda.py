"""Prueba jugando a la banda de El Casero, al jefe y los sueros: banda.py PASO…

sitios       que cada campamento tenga suelo y espacio, y no esté pegado a otro, al jefe ni a una aparición
pelea        cuánto tarda en pegar un campamento y cuánto daño hace a quien se queda quieto
combate      un robot que solo camina y pega contra un campamento
duelo        el mismo robot contra El Casero
esquivas     que cada ataque del jefe se evite esquivando o saltando a tiempo
fases        ayuda, furia, caída, frasco y regreso del jefe
frascos      recoger, beber, que un golpe corte el trago y conservarlos al morir
sueros       velocidad, daño y espera del esquive con cada uno
campamentos  que desaparezcan al alejarse y vuelvan a los 45 s
sonidos      que Roblox deje usar todos
rinde        cuadros por segundo en plena pelea
aspecto, jefe, ataques, retratos y vidrio solo hacen fotos

Con SIGUE=1 aprovecha la partida abierta. Con MUDO=1 la pantalla del jugador no contesta y decide el servidor."""
import sys; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
PASOS=sys.argv[1:]
BASE='''local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local J=game.Players:GetPlayers()[1] local CS=game:GetService("CollectionService")
local function piso(q) local a=E.Arriba(q) local p=RaycastParams.new() p.RespectCanCollide=true p.FilterDescendantsInstances=CS:GetTagged("Combatiente") local f=workspace:Raycast(q+a*60,a*-95,p) return f and f.Position or q end
local function poner(tierra,este,norte,m) local q=piso(P.Punto(tierra,este,norte)) pcall(J.RequestStreamAroundAsync,J,q,8) J.Character:PivotTo(E.Marco(q+E.Arriba(q)*4,m and (m-q) or nil)) return q end
local function banda() local L={} for _,m in CS:GetTagged("Combatiente") do if m:GetAttribute("Equipo")=="Banda" and m.Parent then L[#L+1]=m end end return L end
local function vida(n) J.Character.Humanoid.MaxHealth=n J.Character.Humanoid.Health=n end
'''
def sv(g,c,seg=40): return g.sv(BASE+c,seg)
def camara(g,atras=14,alto=6,mira=3):
    g.cl(YO+f'''local C=workspace.CurrentCamera C.CFrame=CFrame.lookAt(r.Position-r.CFrame.LookVector*{atras}+a*{alto},r.Position+r.CFrame.LookVector*8+a*{mira},a) return ""''')
def bebe(g,id):
    """Toma con su tecla el frasco de ese suero, esté en la casilla que esté, y golpea para beberlo."""
    n=g.cl(f'''local n for _,t in game.Players.LocalPlayer.Backpack:GetChildren() do if t:GetAttribute("Suero")=="{id}" then n=t.Name end end for i=1,9 do local b=game:GetService("CoreGui").RobloxGui.Backpack.Hotbar:FindFirstChild(tostring(i)) local l=b and b:FindFirstChild("ToolName",true) if n and l and l.Text==n then return tostring(i) end end return "0"''')
    if n=="0": print("   no lleva",id); return
    g.teclas(('p',"Zero One Two Three Four Five Six Seven Eight Nine".split()[int(n)]),('w',250)); g.raton(('m',300,150),('d',),('w',60),('u',))
def sonidos(g):
    """Que Roblox deje usar todos los sonidos de Efectos y que ninguno venga vacío."""
    import re
    L=re.findall(r"(\w+) = \{ Id = (\d+)",open("../src/Cliente/Efectos.luau",encoding="utf-8").read())
    print("  ",g.cl("local L={"+",".join('{"%s",%s}'%x for x in L)+'''} local S,mal={},{} for _,x in L do local s=Instance.new("Sound") s.Name=x[1] s.SoundId="rbxassetid://"..x[2] s.Parent=workspace S[#S+1]=s end game:GetService("ContentProvider"):PreloadAsync(S,function(id,e) if e~=Enum.AssetFetchStatus.Success then mal[#mal+1]=id.." "..e.Name end end) for _,s in S do if s.TimeLength<=0 then mal[#mal+1]=s.Name.." vacío" end s:Destroy() end return #L.." sonidos, fallan "..#mal.." "..table.concat(mal,", ")''',40))
if __name__=="__main__":
    if not PASOS: print(__doc__); sys.exit()
    t=time.time(); r,g=juega(); print("listo",round(time.time()-t,1))
    if "sitios" in PASOS:
        import re
        txt=open("../src/Servidor/Campamentos.server.luau",encoding="utf-8").read(); txt=txt[txt.index("local CAMPAMENTOS"):txt.index("type Puesto")]; L=[]
        for tierra,cuerpo in re.findall(r'\["([^"]+)"\] = \{(.*?)\n\t\}',txt,re.S):
            for e,n,q in re.findall(r"\{ (-?\d+), (-?\d+), ([^}]*) \}",cuerpo): L.append((tierra,int(e),int(n),q.count('"')//2))
        print(len(L),"campamentos,",sum(x[3] for x in L),"enemigos")
        print(sv(g,"local L={"+",".join('{"%s",%d,%d}'%x[:3] for x in L)+"""} local Z=require(game.ReplicatedStorage.Compartido.Zonas) local ap={} for _,o in workspace:GetDescendants() do if o:IsA("SpawnLocation") then ap[#ap+1]=o end end local o={}
for i,x in L do local q=P.Punto(x[1],x[2],x[3]) local a=E.Arriba(q) local s=Z.Suelo(q+a*60,90) if not s then o[#o+1]=x[1].." sin suelo" continue end local d=1e9 for _,p in ap do d=math.min(d,(p.Position-s).Magnitude) end local c=s+E.Arriba(s)*3 local libres,llano=0,0 for k=0,11 do local w=(E.Marco(c)*CFrame.Angles(0,k*math.pi/6,0)*CFrame.new(0,0,14)).Position if not Z.HayPared(c,w) then libres+=1 end local z=Z.Suelo(w+E.Arriba(w)*4,12) if z then llano+=math.abs(E.Altura(z)-E.Altura(s))/12 end end
local junto,jefe=1e9,(P.Punto("Ciudad Doble",174,-132)-q).Magnitude for j,y in L do if j~=i then junto=math.min(junto,(P.Punto(y[1],y[2],y[3])-q).Magnitude) end end
o[#o+1]=string.format("%s (%d, %d) alt %.1f aparición a %d libres %d/12 desnivel %.1f otro a %d%s%s",x[1],x[2],x[3],E.Altura(s),d,libres,llano,junto,jefe<250 and " jefe a "..math.floor(jefe) or "",(d<65 or libres<9 or llano>3 or junto<75 or jefe<160) and "   <<<" or "") end return table.concat(o,"\\n")"""))
    if "aspecto" in PASOS:
        sv(g,'poner("Ciudad Doble",140,4,P.Punto("Ciudad Doble",140,60)) vida(1e6) task.wait(1.5) return ""')
        camara(g); L=[]
        for i in range(8): foto(g,"b%d"%i); L.append(("b%d"%i,"%.1f s"%(i*1.2))); time.sleep(1.0)
        mosaico("banda",2,L)
    if os.environ.get("MUDO"): dentro(g,'require(game.Players.LocalPlayer.PlayerScripts.Cliente.Defensa).LeDio=function() return false end'); print("la pantalla no contesta: decide el servidor")
    if "pelea" in PASOS:
        # Quieto y casi inmortal: cuánto le pegan, cuántos a la vez y dónde esperan los demás.
        print(sv(g,"""poner("Ciudad Doble",140,8,P.Punto("Ciudad Doble",140,60)) vida(1e6) local H=J.Character.Humanoid local R=J.Character.HumanoidRootPart
local ini=os.clock() local v,golpes,dano,maxi=H.Health,0,0,0 local prim local ev={} local cerca={} local n=0 local prev={}
while os.clock()-ini<22 do local t=os.clock()-ini if H.Health<v-0.01 then golpes+=1 dano+=v-H.Health prim=prim or t ev[#ev+1]=string.format("%.1f:-%.1f",t,v-H.Health) end v=H.Health
 if prim then n+=1 local k=0 for _,m in banda() do local d=(m.HumanoidRootPart.Position-R.Position).Magnitude if d<120 then local q=m:GetFullName()..tostring(m:GetAttribute("Zancada")) cerca[m]=cerca[m] or {n=0,s=0,min=1e9,max=0} local c=cerca[m] c.n+=1 c.s+=d c.min=math.min(c.min,d) c.max=math.max(c.max,d) if d<7 then k+=1 end end end maxi=math.max(maxi,k) end task.wait(.1) end
local o={string.format("primer golpe a los %.1f s, %d golpes, %.1f de daño por segundo, hasta %d pegados a la vez",prim or -1,golpes,dano/(22-(prim or 0)),maxi)} for m,c in cerca do o[#o+1]=string.format("  %s de %.0f a %.0f, media %.0f",m.Name,c.min,c.max,c.s/c.n) end o[#o+1]=table.concat(ev," ") return table.concat(o,"\\n")""",45))
    if "ataques" in PASOS:
        # Cada ataque del jefe por separado, visto de lado. ATAQUES=1,3 hace solo esos.
        import threading
        LEJOS={1:9,2:14,3:38,4:44}; seg=int(os.environ.get("SEG","9")); dist=0
        for n in [int(x) for x in os.environ.get("ATAQUES","1,2,3,4").split(",")]:
            en_servidor(g,BASE+f"""workspace:SetAttribute("Prueba",{n}) local S=game.ServerScriptService.Servidor local C=require(S.Combatiente) local B=require(S.Banda) local Es=require(game.ReplicatedStorage.Compartido.Estado)
local m=workspace:WaitForChild("El Casero",10) local c=C.Obtener(m) local q=piso(P.Punto("Ciudad Doble",174,-132)) local o={{}} vida(1e6) local H=J.Character.Humanoid
task.spawn(function() while workspace:GetAttribute("Prueba")=={n} and m.Parent do for i,t in B.Casero.Tecnicas do c.Listas[t]=i=={n} and 0 or 1e13 end task.wait(.1) end end)
while workspace:GetAttribute("Prueba")=={n} and m.Parent do local p=piso((E.Marco(q)*CFrame.new(0,0,{LEJOS[n]})).Position) J.Character:PivotTo(E.Marco(p+E.Arriba(p)*3,q-p)) m:PivotTo(E.Marco(q+E.Arriba(q)*7.5,p-q)) local v=H.Health local r=J.Character.HumanoidRootPart local mx,alt=0,0 for i=1,42 do task.wait(.1) mx=math.max(mx,(r.Position-p).Magnitude) alt=math.max(alt,E.Altura(r.Position)-E.Altura(p)) end o[#o+1]=string.format("-%.1f lejos %.0f alto %.0f",v-H.Health,mx,alt) workspace:SetAttribute("Sale",table.concat(o," | ")) end""")
            time.sleep(.5); cine(g,"El Casero",22,8); L=[]; ini=time.time(); i=0
            while time.time()-ini<seg and i<40: foto(g,"k%d_%d"%(n,i)); L.append(("k%d_%d"%(n,i),"%.1f"%(time.time()-ini))); i+=1
            print(n,g.sv('return workspace:GetAttribute("Sale")')); mosaico("ataque%d"%n,4,L)
        g.sv('workspace:SetAttribute("Prueba",0) return ""'); sin_cine(g)
    if "jefe" in PASOS:
        # Un jugador casi inmortal a la distancia pedida: qué ataques usa, cada cuánto y qué daño hacen.
        lejos=int(os.environ.get("LEJOS","40")); seg=int(os.environ.get("SEG","24"))
        sv(g,f'poner("Ciudad Doble",174,-132+{lejos},P.Punto("Ciudad Doble",174,-132)) vida(1e6) return ""'); camara(g,16,7,5)
        g.cl(YO+"""_G.pr={} if _G.co then _G.co:Disconnect() end local t0=os.clock() local v=h.Health _G.co=game.ReplicatedStorage.Eventos.Efecto.OnClientEvent:Connect(function(t,d) if t~="Golpe" and t~="Impacto" and t~="Proyectil" then local m=d.Personaje local k=m and (m:GetPivot().Position-r.Position).Magnitude or (d.Posicion-r.Position).Magnitude table.insert(_G.pr,string.format("%.1f %s%s a %d",os.clock()-t0,t,d.Pose and " "..d.Pose or "",k)) end end) h.HealthChanged:Connect(function(n) if n<v-.05 then table.insert(_G.pr,string.format("%.1f -%.1f",os.clock()-t0,v-n)) end v=n end) return \"\"""")
        L=[]; ini=time.time(); i=0
        while time.time()-ini<seg:
            foto(g,"j%d"%i); L.append(("j%d"%i,"%.1f s"%(time.time()-ini))); i+=1; time.sleep(max(0,i*seg/30-(time.time()-ini)))
        print(g.cl('return table.concat(_G.pr," | ")')); mosaico("jefe",5,L)
    if "fases" in PASOS:
        # Le quita vida poco a poco: quiebre, ayuda, furia, muerte, reparto y vuelta.
        en_servidor(g,BASE+"""workspace:SetAttribute("Sale","") local S=game.ServerScriptService.Servidor local C=require(S.Combatiente) local B=require(S.Banda) local D=require(S.Dano) B.Casero.Reaparece=4
local m=workspace:WaitForChild("El Casero",10) local c=C.Obtener(m) local q=piso(P.Punto("Ciudad Doble",174,-132)) vida(1e6) local yo=C.Obtener(J.Character) local r=J.Character.HumanoidRootPart local t0=os.clock() local o={}
local function di(x) o[#o+1]=string.format("%.1f %s",os.clock()-t0,x) workspace:SetAttribute("Sale",table.concat(o," | ")) end
local p=piso((E.Marco(q)*CFrame.new(0,0,11)).Position) r.Parent:PivotTo(E.Marco(p+E.Arriba(p)*3,q-p)) m:PivotTo(E.Marco(q+E.Arriba(q)*7.5,p-q)) c.Humanoide.Health=c.Humanoide.MaxHealth
task.spawn(function() while m.Parent and c.Humanoide.Health>0 do for i,t in B.Casero.Tecnicas do c.Listas[t]=1e13 end task.wait(.1) end end)
local humo=m.UpperTorso:FindFirstChildOfClass("ParticleEmitter") local ant,ah,af=false,0,false
task.spawn(function() while m.Parent do local a=(m:GetAttribute("AturdidoHasta") or 0)>workspace:GetServerTimeNow() if a~=ant then ant=a di(a and "aturdido con "..math.floor(c.Humanoide.Health) or "se recupera") end local n=0 for _,x in banda() do if x.Name=="Cobrador" and (x.HumanoidRootPart.Position-q).Magnitude<60 then n+=1 end end if n~=ah then ah=n di(n.." cobradores cerca, jefe con "..math.floor(c.Humanoide.Health)) end if humo.Enabled~=af then af=humo.Enabled di("humo "..tostring(af).." con "..math.floor(c.Humanoide.Health)) end task.wait() end di("cuerpo retirado") end)
task.wait(1) while c.Humanoide.Health>0 do D.Golpear(yo,c,{Dano=9,Origen=r.Position,Fuerte=false}) task.wait(.33) end di("cae") local fr repeat task.wait() fr=workspace:FindFirstChild("Frasco") until fr di("frasco a "..math.floor((fr.Position-m:GetPivot().Position).Magnitude).." del cuerpo")
m.Destroying:Wait() local otro repeat task.wait(.1) otro=workspace:FindFirstChild("El Casero") until otro and otro~=m di("vuelve con "..otro.Humanoid.Health.." de "..otro.Humanoid.MaxHealth) """)
        time.sleep(.4); cine(g,"El Casero",16,6); L=[]; ini=time.time(); i=0
        while time.time()-ini<44:
            foto(g,"h%d"%i); L.append(("h%d"%i,"%.0f"%(time.time()-ini))); i+=1
            if "vuelve" in g.sv('return workspace:GetAttribute("Sale")'): break
        print(g.sv('return workspace:GetAttribute("Sale")')); mosaico("fases",6,L); sin_cine(g)
    if "frascos" in PASOS:
        # Recoger caminando, beber con el botón de golpe, que un golpe lo corte y conservarlo al morir.
        YOS="""local function yo() local c=J.Character local h=c.Humanoid local n={} for _,t in J.Backpack:GetChildren() do n[#n+1]=t.Name end for _,t in c:GetChildren() do if t:IsA("Tool") then n[#n+1]="["..t.Name.."]" end end return string.format("suero %s vida %.0f/%.0f vel %.1f ancho %.2f fondo %.2f raíz %.2f lleva: %s",tostring(c:GetAttribute("Suero")),h.Health,h.MaxHealth,h.WalkSpeed,h.BodyWidthScale.Value,h.BodyDepthScale.Value,c.HumanoidRootPart.Size.X,table.concat(n,", ")) end """
        def soltar(id,delante=9): en_servidor(g,BASE+f"""local F=require(game.ServerScriptService.Servidor.Frascos) local r=J.Character.HumanoidRootPart F.Soltar("{id}",r.Position+r.CFrame.LookVector*{delante})""")
        def yo(t=""): print("  ",t,sv(g,YOS+"return yo()"))
        a_tierra(g,"Ciudad Doble",False); time.sleep(3); L=[]
        def toma(n): foto(g,"s%d"%len(L)); L.append(("s%d"%len(L),n))
        yo("antes"); soltar("Fuerza"); time.sleep(.4); toma("en el suelo"); g.teclas(('d','W'),('w',700),('u','W')); time.sleep(.5); yo("al pasar por encima"); toma("recogido")
        g.teclas(('p','Five'),('w',300)); toma("en la mano"); yo("tecla 5")
        g.raton(('m',300,150),('d',),('w',60),('u',)); time.sleep(.15); toma("bebiendo"); time.sleep(1.3); yo("tras beber"); toma("con fuerza")
        soltar("Velocidad",0); time.sleep(.5); g.teclas(('p','Five'),('w',300)); g.raton(('m',300,150),('d',),('w',60),('u',)); time.sleep(.3)
        en_servidor(g,BASE+"""local S=game.ServerScriptService.Servidor local C=require(S.Combatiente) local D=require(S.Dano) local c=C.Obtener(J.Character) D.Golpear(c,c,{Dano=5,Origen=c.Raiz.Position+c.Raiz.CFrame.LookVector*3,Aturdir=.4})"""); time.sleep(1.3); yo("golpeado a medio trago")
        sv(g,'J.Character.Humanoid.Health=0 return ""'); time.sleep(1); sv(g,'local t=os.clock() repeat task.wait(.1) until J.Character and J.Character:FindFirstChild("Humanoid") and J.Character.Humanoid.Health>0 or os.clock()-t>12 return ""'); time.sleep(3); yo("al reaparecer"); toma("reaparecido")
        g.teclas(('p','Five'),('w',300)); g.raton(('m',300,150),('d',),('w',60),('u',)); time.sleep(1.5); yo("con velocidad"); toma("con velocidad")
        soltar("Regeneracion",0); time.sleep(.5); g.teclas(('p','Five'),('w',300)); g.raton(('m',300,150),('d',),('w',60),('u',)); time.sleep(1.5); yo("con regeneración"); toma("con regeneración")
        sv(g,'J.Character.Humanoid.Health=30 return ""'); print("   cura",sv(g,'local h=J.Character.Humanoid local o={} for i=1,6 do o[i]=string.format("%.1f",h.Health) task.wait(1) end return table.concat(o," ")'))
        mosaico("frascos",3,L)
    if "retratos" in PASOS or "vidrio" in PASOS:
        L=[]
        def toma(n,parte=.45): k="r%d"%len(L); foto(g,k); recorta(k,parte); L.append((k,n))
        if "retratos" in PASOS:
            sv(g,'poner("Ciudad Doble",204,168-50,P.Punto("Ciudad Doble",204,168)) vida(1e6) return ""'); time.sleep(3)
            for quien in ("Cobrador","Ladrillero","Portero"):
                for giro in (25,-60): cerca(g,quien,8 if quien!="Portero" else 10,giro,1.5,.3); time.sleep(.35); toma(f"{quien} {giro}")
            sv(g,'poner("Ciudad Doble",174,-132+70,P.Punto("Ciudad Doble",174,-132)) return ""'); time.sleep(3)
            for giro in (25,-60): cerca(g,"El Casero",17,giro,2,0); time.sleep(.35); toma(f"Casero {giro}")
        a_tierra(g,"Ciudad Doble",False)
        en_servidor(g,BASE+"""local F=require(game.ServerScriptService.Servidor.Frascos) F.Dar(J,"Fuerza") F.Dar(J,"Velocidad") F.Dar(J,"Regeneracion") local r=J.Character.HumanoidRootPart for i,id in {"Fuerza","Velocidad","Regeneracion"} do F.Soltar(id,(r.CFrame*CFrame.new((i-2)*2.4,0,-7)).Position) end"""); time.sleep(.8)
        g.cl(YO+'local s=game:GetService("RunService") pcall(s.UnbindFromRenderStep,s,"cine") local q=r.Position+r.CFrame.LookVector*7-a*2.2 s:BindToRenderStep("cine",Enum.RenderPriority.Last.Value,function() workspace.CurrentCamera.CFrame=CFrame.lookAt(q+r.CFrame.LookVector*5+a*2.2,q,a) end) return ""'); time.sleep(.3); toma("frascos")
        for n,tecla in (("fuerza","Five"),("velocidad","Six"),("regeneración","Seven")):
            cerca(g,"yo",4.5,{"Five":-25,"Six":70,"Seven":-90}[tecla],1,.7); g.teclas(('p',tecla),('w',500)); toma("en la mano"); g.raton(('m',300,150),('d',),('w',60),('u',)); toma("bebe "+n); toma("bebe "+n); time.sleep(1.2)
        mosaico("retratos",5,L); sin_cine(g)
    if "combate" in PASOS or "duelo" in PASOS:
        # Pelea de verdad con teclado y ratón: camina hacia el más cercano sin dejar de pegar. No esquiva ni bloquea.
        def pelea(quien,este,norte,desde,seg,vida=100):
            print(quien,sv(g,f'local q=poner("Ciudad Doble",{este},{norte}-{desde},P.Punto("Ciudad Doble",{este},{norte})) vida({vida}) return ""'))
            g.cl(YO+f"""_G.bot=true _G.log={{}} local t0=os.clock() local CS=game:GetService("CollectionService") local s=game:GetService("RunService") pcall(s.UnbindFromRenderStep,s,"bot") local muertos,vh={{}},h.Health
s:BindToRenderStep("bot",Enum.RenderPriority.Last.Value,function() local m,d=nil,130 for _,x in CS:GetTagged("Combatiente") do if x:GetAttribute("Equipo")=="Banda" and x.Parent and x:FindFirstChild("HumanoidRootPart") then if x.Humanoid.Health>0 then local k=(x.HumanoidRootPart.Position-r.Position).Magnitude if k<d and ("{quien}"=="" or x.Name=="{quien}") then m,d=x,k end elseif not muertos[x] then muertos[x]=true table.insert(_G.log,string.format("%.1f cae %s, yo con %d",os.clock()-t0,x.Name,h.Health)) end end end
if h.Health<=0 and vh>0 then vh=0 table.insert(_G.log,string.format("%.1f MUERO",os.clock()-t0)) end if h.Health>0 then vh=h.Health end
if m then local a=r.Position.Unit local w=m.HumanoidRootPart.Position-r.Position w=(w-a*w:Dot(a)) if w.Magnitude>.5 then w=w.Unit workspace.CurrentCamera.CFrame=CFrame.lookAt(r.Position-w*12+a*4,r.Position+w*6,a) end _G.meta=string.format("%s %d/%d a %d",m.Name,m.Humanoid.Health,m.Humanoid.MaxHealth,d) else _G.meta="nadie" end end) return \"\"""")
            g.teclas(('d','W')); g.raton(('m',300,150),('d',)); ini=time.time(); H=[]
            while time.time()-ini<seg:
                time.sleep(1.5); x=g.cl('local c=game.Players.LocalPlayer.Character return tostring(_G.meta).." | yo "..math.floor(c and c:FindFirstChild("Humanoid") and c.Humanoid.Health or 0)',8); H.append("%.0f: %s"%(time.time()-ini,x))
                if "nadie" in x or "yo 0" in x: break
            g.raton(('u',)); g.teclas(('u','W')); print("  "+"\n  ".join(H)); print("  ",g.cl('local s=game:GetService("RunService") pcall(s.UnbindFromRenderStep,s,"bot") return table.concat(_G.log," | ")'))
        if "combate" in PASOS: pelea("",140,60,40,40)
        if "duelo" in PASOS: pelea("El Casero",174,-132,30,45)
    if "esquivas" in PASOS:
        # Cada ataque del jefe se puede evitar: la onda saltando y los demás con un esquive a tiempo.
        # El esquive lo dispara un guion dentro del juego, a los segundos dichos de empezar la pose.
        LEJOS={1:9,2:14,3:38,4:44}; NOM={1:"Manojo",2:"Derrumbe",3:"Desahucio",4:"Escombro"}
        COMO={1:(.3,"Atras"),2:(1.02,"Salta"),3:(.85,"Lateral"),4:(1.3,"Lateral")}
        lista=[int(x) for x in os.environ.get("ATAQUES","1,2,3,4").split(",")]; mirando(g,"El Casero")
        x=g.cl('local s=Instance.new("LocalScript") s.Name="Prueba" s.Source=[==['+YO+"""local M=require(P.PlayerScripts.Cliente.Movimiento) local E=require(game.ReplicatedStorage.Compartido.Esfera) local COMO={"""+",".join('%s={%s,"%s"}'%(NOM[k],*v) for k,v in COMO.items())+"""}
game.ReplicatedStorage.Eventos.Efecto.OnClientEvent:Connect(function(t,d) local q=t=="Tecnica" and COMO[d.Pose] if not q or workspace:GetAttribute("Quieto") then return end task.wait(q[1]) local c=P.Character local r=c.HumanoidRootPart local w=E.Hacia(r.Position,d.Personaje:GetPivot().Position).Unit if q[2]=="Salta" then require(game.ReplicatedStorage.Compartido.Cuerpo).De(c):Brincar(math.sqrt(2*E.GRAVEDAD*c.Humanoid.JumpHeight)) else M.Esquivar(c,r,q[2],q[2]=="Atras" and -w or E.Arriba(r.Position):Cross(w)) end end) task.wait(90)]==] s.Parent=game.Players.LocalPlayer.PlayerScripts return "" """)
        if x: print(x)
        en_servidor(g,BASE+"""workspace:SetAttribute("Sale","") local S=game.ServerScriptService.Servidor local C=require(S.Combatiente) local B=require(S.Banda) local LEJOS={9,14,38,44}
local m=workspace:WaitForChild("El Casero",10) local c=C.Obtener(m) local q=piso(P.Punto("Ciudad Doble",174,-132)) local o={} vida(100) local H=J.Character.Humanoid local cual,ya=0,false
task.spawn(function() while m.Parent and cual>=0 do for i,t in B.Casero.Tecnicas do c.Listas[t]=i==cual and ya and 0 or 1e13 end task.wait(.05) end end)
for _,n in {"""+",".join(map(str,lista))+"""} do cual=n local x={} for i=1,3 do workspace:SetAttribute("Quieto",i==3) ya=false local p=piso((E.Marco(q)*CFrame.new(0,0,LEJOS[n])).Position) J.Character:PivotTo(E.Marco(p+E.Arriba(p)*3,q-p)) m:PivotTo(E.Marco(q+E.Arriba(q)*7.5,p-q)) task.wait(1.2) H.Health=60 ya=true task.wait(.35) ya=false local mn,mx=60,0 local r=J.Character.HumanoidRootPart local pi=r.Position for k=1,26 do task.wait(.1) mn=math.min(mn,H.Health) mx=math.max(mx,(r.Position-pi).Magnitude) end x[#x+1]=string.format("%s -%.0f (se movió %.0f)",i==3 and "quieto" or "esquivando",60-mn,mx) end o[#o+1]=B.Casero.Tecnicas[n].Pose..": "..table.concat(x,", ") workspace:SetAttribute("Sale",table.concat(o,"\\n")) end cual=-1 workspace:SetAttribute("Sale",table.concat(o,"\\n").."\\nfin")""")
        if os.environ.get("LINEA"):
            for f in (g.cl,g.sv): f("""local J=game.Players:GetPlayers()[1] local c=J.Character local r=c.HumanoidRootPart local m=workspace["El Casero"] local k=m.HumanoidRootPart _G.tl={} local h=c.Humanoid local t0=workspace:GetServerTimeNow() local n=0 task.spawn(function() while workspace:GetServerTimeNow()-t0<11 do n+=1 if n%4==0 then local a=r.Position.Unit local d=r.Position-k.Position d=d-a*d:Dot(a) table.insert(_G.tl,string.format("%.2f d%.0f h%.0f y%.1f%s",workspace:GetServerTimeNow()%100,d.Magnitude,h.Health,r.Position.Magnitude-k.Position.Magnitude,(m:GetAttribute("OcupadoHasta") or 0)>workspace:GetServerTimeNow() and "*" or "")) end task.wait() end end) return "" """)
        ini=time.time()
        while time.time()-ini<14*len(lista)+6 and "fin" not in g.sv('return workspace:GetAttribute("Sale")'): time.sleep(1)
        print(g.sv('return workspace:GetAttribute("Sale")')); sin_cine(g)
        if os.environ.get("LINEA"): print("jugador ",g.cl('return table.concat(_G.tl," | ")')); print("servidor",g.sv('return table.concat(_G.tl," | ")'))
    if "sueros" in PASOS:
        # Lo que cambia cada suero, medido: velocidad, daño del primer golpe de un combo y espera del esquive.
        a_tierra(g,"Colinas Tranquilas",True)
        en_servidor(g,BASE+"""local h=workspace.Vecino.Humanoid local a=h.Health h.HealthChanged:Connect(function(v) if v<a-.5 then workspace:SetAttribute("Baja",a-v) end a=v end)""")
        V='local r=game.Players.LocalPlayer.Character.HumanoidRootPart local m=0 for i=1,8 do task.wait(.05) m=math.max(m,r.AssemblyLinearVelocity.Magnitude) end return string.format("%.1f",m)'
        for id in ("","Fuerza","Velocidad","Regeneracion"):
            if id: en_servidor(g,BASE+f"""local F=require(game.ServerScriptService.Servidor.Frascos) F.Dar(J,"{id}") """); time.sleep(.5); bebe(g,id); time.sleep(1.5)
            junto(g,"Vecino",4); time.sleep(.3); g.raton(('m',300,150),('d',),('w',50),('u',)); time.sleep(.7); golpe=g.sv('local b=workspace:GetAttribute("Baja") workspace:SetAttribute("Baja",nil) return tostring(b)')
            g.teclas(('d','S'),('w',60),('p','Q'),('w',60),('u','S')); time.sleep(.5); espera=g.sv('local c=game.Players:GetPlayers()[1].Character return string.format("%.1f",(c:GetAttribute("Listo_Largo") or 0)-workspace:GetServerTimeNow()+.55)')
            g.teclas(('d','A')); time.sleep(.5); anda=g.cl(V); g.teclas(('u','A')); time.sleep(.3)
            print(f"   {id or 'sin suero'}: golpe {golpe}, anda a {anda}, el esquive largo vuelve en {espera} s |",g.sv('local c=game.Players:GetPlayers()[1].Character return "suero "..tostring(c:GetAttribute("Suero")).." vida "..math.floor(c.Humanoid.MaxHealth)'))
    if "campamentos" in PASOS:
        # Desaparecen al alejarse, vuelven a los 45 s de caer, y el que cae suelta su frasco.
        CUENTA="""local o={} for _,x in CS:GetTagged("Combatiente") do if x:GetAttribute("Equipo")=="Banda" and x.Humanoid.Health>0 then local d=(x:GetPivot().Position-P.Punto("Ciudad Doble",140,60)).Magnitude if d<40 then o[#o+1]=x.Name end end end table.sort(o) return #banda().." en total, "..#o.." aquí: "..table.concat(o,", ")"""
        a_tierra(g,"Colinas Tranquilas",False); time.sleep(1.5); print("   lejos de todos:",sv(g,"return #banda() .. ' enemigos'"))
        sv(g,'poner("Ciudad Doble",80,60,P.Punto("Ciudad Doble",140,60)) vida(1e6) return ""'); time.sleep(2.5); print("   a 60 studs:",sv(g,CUENTA))
        en_servidor(g,BASE+"""local V=game.ServerScriptService.Servidor local C=require(V.Combatiente) local D=require(V.Dano) for _,n in {"Cobrador","Ladrillero","Portero"} do require(V.Banda)[n].Suero=1 end local y=C.Obtener(J.Character) local o={} for _,x in banda() do local d=(x:GetPivot().Position-P.Punto("Ciudad Doble",140,60)).Magnitude if d<40 then local c=C.Obtener(x) c.Humanoide.Health=1 D.Golpear(y,c,{Dano=5,Origen=y.Raiz.Position}) end end workspace:SetAttribute("Caen",os.clock()) task.wait(1) local n=0 for _,x in workspace:GetChildren() do if x.Name=="Frasco" then n+=1 end end workspace:SetAttribute("Sueltan",n)"""); caen=time.time(); time.sleep(1.5)
        print("   caen todos:",sv(g,CUENTA),"| frascos en el suelo",g.sv('return tostring(workspace:GetAttribute("Sueltan"))'))
        if "sonidos" in PASOS: sonidos(g)
        for a in (38,49):
            time.sleep(max(0,caen+a-time.time())); print(f"   a los {time.time()-caen:.0f} s:",sv(g,CUENTA))
        a_tierra(g,"Colinas Tranquilas",False); time.sleep(1.5); print("   lejos otra vez:",sv(g,"return #banda() .. ' enemigos'"))
    elif "sonidos" in PASOS: sonidos(g)
    if "rinde" in PASOS:
        # Cuadros por segundo del jugador y latido del servidor con la banda encima.
        from rinde import M
        for lugar,e,n in (("Ciudad Doble",140,60),("Ciudad Doble",174,-132),("Bosque de Piedra",-198,-60),("Patio de Demolición",-162,24)):
            sv(g,f'local q=P.Punto("{lugar}",{e},{n}-8) poner("{lugar}",{e},{n}-8,P.Punto("{lugar}",{e},{n})) vida(1e6) return ""'); time.sleep(4)
            print(f"   {lugar} ({e}, {n}):",g.cl(M),"| servidor",sv(g,'local S=game:GetService("Stats") local h,mx=0,0 for i=1,60 do game:GetService("RunService").Heartbeat:Wait() h+=S.HeartbeatTimeMs mx=math.max(mx,S.HeartbeatTimeMs) end return string.format("latido %.2f ms de media y %.1f como mucho, %d de la banda, física a %.0f Hz",h/60,mx,#banda(),S.PhysicsStepTimeMs>0 and 1000/math.max(S.PhysicsStepTimeMs,4.16) or 0)'))
    print(avisos(g)); print(round(time.time()-t,1)); r.cerrar()
