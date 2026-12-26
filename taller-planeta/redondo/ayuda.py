"""Ayudas para probar el planeta jugando en Studio. Juegan lo que haya en Studio: no suben código ni guardan.
En el entorno: LUGAR=archivo.rbxlx prueba en otro lugar abierto, SIGUE=1 aprovecha la partida en curso."""
import base64,json,os,sys,time; sys.path[:0]=["redondo","planeta","."]
from uno import *
LUGAR=os.environ.get("LUGAR",str(studio.PLACE)); FOTOS="redondo/fotos/"
def lua(g,c,dm="Edit",seg=60):
    x=g.red.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":dm,"studio_id":g.id}},seg)
    return x["result"]["content"][0]["text"].strip() if "result" in x else "ERROR "+str(x)[:600]
def abre():
    """La ventana de LUGAR; g.cl ejecuta en el jugador y g.sv en el servidor."""
    r=Red(); L=[]
    for _ in range(80):
        time.sleep(.5); L=[x for x in r.lista() if LUGAR in json.dumps(x)]
        if L: break
    if not L: r.cerrar(); raise SystemExit("no está abierto en Studio: "+LUGAR)
    g=V(r,L[0]["id"]); g.cl=lambda c,seg=25: lua(g,c,"Client",seg); g.sv=lambda c,seg=25: lua(g,c,"Server",seg); return r,g
def modo(g): return str(g.red.rpc("tools/call",{"name":"get_studio_state","arguments":{"studio_id":g.id}},20))
def para(g):
    if "Mode: Edit" in modo(g): return
    g.red.rpc("tools/call",{"name":"start_stop_play","arguments":{"is_start":False,"studio_id":g.id}},40)
    for _ in range(60):
        if "Mode: Edit" in modo(g): return
        time.sleep(.4)
def juega():
    """Empieza una partida nueva y espera al jugador."""
    r,g=abre()
    if os.environ.get("SIGUE"): return r,g
    para(g); g.red.rpc("tools/call",{"name":"start_stop_play","arguments":{"is_start":True,"studio_id":g.id}},60)
    for _ in range(40):
        if "Jugador" in g.cl('local c=game.Players.LocalPlayer.Character return tostring(c and c:GetAttribute("Equipo"))',8): break
        time.sleep(.7)
    time.sleep(.6); return r,g
def foto(g,nombre,dm="Client"):
    x=g.red.rpc("tools/call",{"name":"screen_capture","arguments":{"capture_id":"f%d"%int(time.time()*1000),"datamodel_type":dm,"studio_id":g.id}},40); os.makedirs(FOTOS,exist_ok=True)
    for d in x.get("result",{}).get("content",[]):
        if d.get("type")=="image": open(FOTOS+nombre+".jpg","wb").write(base64.b64decode(d["data"])); return
def mosaico(nombre,columnas,L,ancho=1500):
    """Junta fotos en redondo/fotos/nombre.jpg. L: (foto, rótulo)."""
    open(FOTOS+"_l.txt","w",encoding="utf-8").write("\n".join(f"{FOTOS}{a}.jpg {b}" for a,b in L)); os.system(f"py -3.14 mosaico.py {FOTOS}{nombre}.jpg {columnas} {FOTOS}_l.txt {ancho}"); [os.remove(f"{FOTOS}{a}.jpg") for a,_ in L if os.path.exists(f"{FOTOS}{a}.jpg")]; os.remove(FOTOS+"_l.txt"); print("fotos en",FOTOS+nombre+".jpg")
def avisos(g):
    """Errores y avisos de la partida, del jugador y del servidor, sin los del propio Studio."""
    x='local n,t={},{} for _,l in game:GetService("LogService"):GetLogHistory() do local m=l.message:sub(1,170) if (l.messageType==Enum.MessageType.MessageError or l.messageType==Enum.MessageType.MessageWarning) and not (m:find("content representation") or m:find("mcp") or m:find("execute_luau") or m:find("Assistant")) then if not n[m] then t[#t+1]=m end n[m]=(n[m] or 0)+1 end end local o={} for _,m in t do o[#o+1]=n[m].."× "..m end return #t.." avisos "..table.concat(o," | ")'
    return "jugador: "+g.cl(x)[:900]+"\nservidor: "+g.sv(x)[:900]
YO='''local P=game.Players.LocalPlayer or game.Players:GetPlayers()[1] local c=P.Character local h=c.Humanoid local r=c.HumanoidRootPart local a=r.Position.Unit '''
def estado(g,dm="Client"):
    return lua(g,YO+'''local f=workspace:Raycast(r.Position,a*-60,(function() local p=RaycastParams.new() p.FilterDescendantsInstances={c} p.IgnoreWater=true return p end)())
return string.format("alt %.2f suelo %s derecho %.2f° vel %.1f sube %.1f estado %s vida %d ws %.1f lat %.1f lon %.1f arr %s",r.Position.Magnitude-1560,f and string.format("%.2f %s",f.Distance,f.Material.Name) or "nada",math.deg(math.acos(math.clamp(r.CFrame.UpVector:Dot(a),-1,1))),(r.AssemblyLinearVelocity-a*r.AssemblyLinearVelocity:Dot(a)).Magnitude,r.AssemblyLinearVelocity:Dot(a),h:GetState().Name,h.Health,h.WalkSpeed,math.deg(math.asin(a.Y)),math.deg(math.atan2(-a.Z,a.X)),tostring(h.AutoRotate))''',dm,25)
def poner(g,p,mira,alto=3.4):
    """Al jugador sobre el punto p (vector), mirando hacia mira (vector)."""
    return g.cl(YO+f'''local E=require(game.ReplicatedStorage.Compartido.Esfera) local p=Vector3.new({p[0]},{p[1]},{p[2]}) local m=Vector3.new({mira[0]},{mira[1]},{mira[2]}) local a=p.Unit
local q=RaycastParams.new() q.RespectCanCollide=true q.FilterDescendantsInstances=game:GetService("CollectionService"):GetTagged("Combatiente") local f=workspace:Raycast(p+a*30,a*-90,q) local s=f and f.Position or p
r.CFrame=E.Marco(s+a*60,m-s) game:GetService("RunService").PreSimulation:Wait() game:GetService("RunService").PostSimulation:Wait() r.CFrame=E.Marco(s+a*{alto},m-s) r.AssemblyLinearVelocity=Vector3.zero game:GetService("RunService").PreSimulation:Wait() workspace.CurrentCamera.CFrame=CFrame.lookAt(r.Position-r.CFrame.LookVector*12+a*5,r.Position+a*1.5,a) return "ok"''')
def junto(g,nombre,dist=5,atras=False,lado=0):
    s=-1 if atras else 1
    x=g.cl(f'''local m=workspace:FindFirstChild("{nombre}") if not m then return "no" end local k=m.HumanoidRootPart local q=(k.CFrame*CFrame.new({lado},0,{-dist*s})).Position return string.format("%.3f %.3f %.3f %.3f %.3f %.3f",q.X,q.Y,q.Z,k.Position.X,k.Position.Y,k.Position.Z)''')
    if x.startswith("no") or "ERR" in x: print("junto",x[:200]); return False
    v=[float(k) for k in x.split()]; poner(g,v[:3],v[3:]); return True
ELLA='''local m=workspace["%s"] local r=m.HumanoidRootPart local a=r.Position.Unit return string.format("%%s vida %%.0f alt %%.1f derecho %%.1f ps %%s vel %%.1f est %%s",m.Name,m.Humanoid.Health,r.Position.Magnitude-1560,math.deg(math.acos(math.clamp(r.CFrame.UpVector:Dot(a),-1,1))),tostring(m.Humanoid.PlatformStand),r.AssemblyLinearVelocity.Magnitude,m.Humanoid:GetState().Name)'''
def el(g,n,dm="Server"): return lua(g,ELLA%n,dm,25)
def pista(g,n,seg=4,cada=.2,dm="Client"):
    """Registra altura (h) y distancia recorrida al ras (d) de un personaje; * = suelto, grados de inclinación."""
    lua(g,f'''_G.pi={{}} local m={"game.Players.LocalPlayer.Character" if n=="yo" else 'workspace["'+n+'"]'} local r=m.HumanoidRootPart local o=r.Position local a=o.Unit local t0=os.clock() task.spawn(function() while os.clock()-t0<{seg} do local d=r.Position-o table.insert(_G.pi,string.format("%.2f:h%.1f d%.1f i%.0f%s",os.clock()-t0,r.Position.Magnitude-o.Magnitude,(d-a*d:Dot(a)).Magnitude,math.deg(math.acos(math.clamp(r.CFrame.UpVector:Dot(r.Position.Unit),-1,1))),m.Humanoid.PlatformStand and "*" or "")) task.wait({cada}) end end) return ""''',dm,25)
def lee_pista(g,dm="Client"): return lua(g,'return table.concat(_G.pi," ")',dm,25)
def a_tierra(g,nombre,con_muneco=True,espera=4.6):
    """Lleva al jugador a un punto de aparición de esa tierra y pone cerca el muñeco quieto (lo llama Vecino)."""
    return g.sv(f'''local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local J=game.Players:GetPlayers()[1] local m for _,o in workspace:GetDescendants() do if o:IsA("SpawnLocation") and P.En(o.Position).Nombre=="{nombre}" then m=o break end end if not m then return "sin punto en {nombre}" end
 pcall(J.RequestStreamAroundAsync,J,m.Position,8) local a=E.Arriba(m.Position) local s=workspace:Raycast(m.Position+a*30,a*-60) J.Character:PivotTo(E.Marco((s and s.Position or m.Position)+a*4,m.CFrame.LookVector))
 if {"true" if con_muneco else "false"} then local q=E.Marco(m.Position)*CFrame.new(9,0,0) local b=E.Arriba(q.Position) local f=workspace:Raycast(q.Position+b*30,b*-70) workspace.Mapa.PuntosMuneco.Quieto.CFrame=E.Marco(f and f.Position or q.Position)
 for _,x in game:GetService("CollectionService"):GetTagged("Combatiente") do if x~=J.Character then x.Humanoid.Health=0 end end local z,d local t0=os.clock() repeat task.wait(.3) for _,x in game:GetService("CollectionService"):GetTagged("Combatiente") do if x~=J.Character and x.Humanoid.Health>0 then local k=(x.HumanoidRootPart.Position-J.Character.HumanoidRootPart.Position).Magnitude if not d or k<d then z,d=x,k end end end until (d and d<30) or os.clock()-t0>11 if z and d<30 then z.Name="Vecino" return "en {nombre}, vecino a "..math.floor(d) end return "sin vecino" end return "en {nombre}"''',40)
def ir(g,nombre,gira=0,espera=1.5):
    s=g.sv(f'''local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local J=game.Players:GetPlayers()[1] local m for _,o in workspace:GetDescendants() do if o:IsA("SpawnLocation") and P.En(o.Position).Nombre=="{nombre}" then m=o break end end
 local d if m then d=m.Position else for _,t in P.Tierras do if t.Nombre=="{nombre}" then d=t.Direccion*(E.RADIO+20) end end end if not d then return "no existe {nombre}" end local a=E.Arriba(d) pcall(J.RequestStreamAroundAsync,J,d,8)
 local s=workspace:Raycast(d+a*(m and 30 or 300),a*-600) J.Character:PivotTo(E.Marco((s and s.Position or d)+a*4,m and m.CFrame.LookVector or nil)*CFrame.Angles(0,math.rad({gira}),0)) return (m and "punto" or "centro").." en {nombre}"''',40)
    time.sleep(espera); return s
def quieto(g,n,seg=9):
    """Espera a que un personaje deje de moverse."""
    for _ in range(int(seg/.3)):
        x=g.cl(f'local k=workspace["{n}"].HumanoidRootPart return string.format("%.2f",k.AssemblyLinearVelocity.Magnitude)',8)
        try:
            if float(x)<.3: return True
        except ValueError: pass
        time.sleep(.3)
    return False
def dentro(g,codigo):
    """Ejecuta código como un guion del juego: comparte los módulos con él."""
    return g.cl('local s=Instance.new("LocalScript") s.Name="Prueba" s.Source=[==['+codigo+' script:Destroy()]==] s.Parent=game.Players.LocalPlayer.PlayerScripts return ""')
def en_servidor(g,codigo):
    """Lo mismo que dentro(), pero en el servidor. Lo que quiera devolver lo deja en un atributo de workspace.
    El guion se borra tarde: al borrarlo se corta también lo que haya dejado andando en los módulos del juego."""
    return g.sv('local s=Instance.new("Script") s.RunContext=Enum.RunContext.Server s.Name="Prueba" s.Source=[==['+codigo+' task.wait(100) script:Destroy()]==] s.Parent=game.ServerScriptService return ""')
def cine(g,quien,lejos=26,alto=7,lado=1):
    """Mira de lado al jugador y a otro personaje, y escribe en pantalla los segundos desde su último aviso."""
    g.cl(f'''local P=game.Players.LocalPlayer local s=game:GetService("RunService") pcall(s.UnbindFromRenderStep,s,"cine") local v=P.PlayerGui:FindFirstChild("cine") if v then v:Destroy() end local G=Instance.new("ScreenGui") G.Name="cine" local T=Instance.new("TextLabel") T.Size=UDim2.fromOffset(330,40) T.Position=UDim2.new(1,-340,0,50) T.TextSize=32 T.BackgroundTransparency=1 T.TextColor3=Color3.new(1,0,0) T.Parent=G G.Parent=P.PlayerGui
local t0,q=os.clock(),"-" if _G.cine then _G.cine:Disconnect() end _G.cine=game.ReplicatedStorage.Eventos.Efecto.OnClientEvent:Connect(function(t,d) if t=="Tecnica" or t=="Quebrado" or t=="Derrumbado" then t0,q=os.clock(),d.Pose or t end end)
local dir s:BindToRenderStep("cine",Enum.RenderPriority.Last.Value,function() local m=workspace:FindFirstChild("{quien}") local r=P.Character and P.Character:FindFirstChild("HumanoidRootPart") local k=m and m:FindFirstChild("HumanoidRootPart") if not r then return end local p=k and k.Position:Lerp(r.Position,.4) or r.Position local a=p.Unit local d=k and (r.Position-k.Position) or r.CFrame.LookVector d=d-a*d:Dot(a) if d.Magnitude>3 then dir=d.Unit end dir=dir or r.CFrame.LookVector local w=a:Cross(dir).Unit*{lado} local L={lejos}+(k and math.min((r.Position-k.Position).Magnitude,60)*.45 or 0) workspace.CurrentCamera.CFrame=CFrame.lookAt(p+w*L+a*{alto},p+a*1.5,a) T.Text=string.format("%s %.2f",q,os.clock()-t0) end) return ""''')
def cerca(g,quien,lejos=8,giro=30,alto=1,mira=0):
    """Primer plano de un personaje ("yo" es el jugador). giro: grados desde su frente."""
    m="P.Character" if quien=="yo" else f'(_G.cerca and _G.cerca.Parent and _G.cerca or workspace:FindFirstChild("{quien}"))'
    g.cl(f'''_G.cerca=nil local P=game.Players.LocalPlayer local d=1e9 for _,x in workspace:GetChildren() do if x.Name=="{quien}" and x:FindFirstChild("HumanoidRootPart") then local k=(x.HumanoidRootPart.Position-P.Character.HumanoidRootPart.Position).Magnitude if k<d then _G.cerca,d=x,k end end end local s=game:GetService("RunService") pcall(s.UnbindFromRenderStep,s,"cine") s:BindToRenderStep("cine",Enum.RenderPriority.Last.Value,function() local m={m} local r=m and m:FindFirstChild("HumanoidRootPart") if r then local a=r.Position.Unit local w=(r.CFrame*CFrame.Angles(0,math.rad({giro}),0)).LookVector workspace.CurrentCamera.CFrame=CFrame.lookAt(r.Position+w*{lejos}+a*{alto},r.Position+a*{mira},a) end end) return ""''')
def recorta(nombre,parte=.45):
    """Se queda con el centro de una foto."""
    from PIL import Image
    r=FOTOS+nombre+".jpg"; i=Image.open(r).convert("RGB"); w,h=i.size; b=min(w,h*1.25)*max(parte,.45)/.45*.5 if parte<1 else w/2; c=min(h/2,b*.8); i.crop((int(w/2-b),int(h/2-c),int(w/2+b),int(h/2+c))).save(r,quality=93)
def mirando(g,quien):
    """La cámara del jugador, detrás de él y siempre hacia ese personaje, como si lo siguiera con el ratón."""
    g.cl(f'''local P=game.Players.LocalPlayer local s=game:GetService("RunService") pcall(s.UnbindFromRenderStep,s,"cine") s:BindToRenderStep("cine",Enum.RenderPriority.Last.Value,function() local r=P.Character and P.Character:FindFirstChild("HumanoidRootPart") local m=workspace:FindFirstChild("{quien}") local k=m and m:FindFirstChild("HumanoidRootPart") if r and k then local a=r.Position.Unit local w=k.Position-r.Position w=w-a*w:Dot(a) if w.Magnitude>.5 then w=w.Unit workspace.CurrentCamera.CFrame=CFrame.lookAt(r.Position-w*12+a*5,r.Position+w*6,a) end end end) return ""''')
def sin_cine(g): g.cl('local s=game:GetService("RunService") pcall(s.UnbindFromRenderStep,s,"cine") local v=game.Players.LocalPlayer.PlayerGui:FindFirstChild("cine") if v then v:Destroy() end return ""')
SVC='local s=game:GetService("StudioDeviceSimulatorService") '
class T:
    """Un celular simulado: tocar botones y arrastrar el dedo. Cada toque va en una sola llamada; si no, se queda pulsado."""
    def __init__(s,g): s.g=g; s.DX=s.DY=0
    def C(s,c): return s.g.cl(c).strip()
    @staticmethod
    def juega(d):
        """Empieza la partida ya en ese aparato: cambiarlo a media partida deja la barra y la lista de jugadores como en la computadora."""
        r,g=abre(); para(g); x=lua(g,SVC+f'local ok,e=pcall(function() s:SetDeviceAsync("{d}") end) return ok and "ok" or tostring(e)',"Edit",25); r.cerrar()
        r,g=juega(); t=T(g); print(d,x,t.calibra()); return r,g,t
    def calibra(s):
        s.g.raton(('m',200,60),('w',60),('c',)); time.sleep(.25); a=s.C('local m=game:GetService("UserInputService"):GetMouseLocation() return string.format("%d %d",m.X,m.Y)').split(); s.DX=200-int(a[0]); s.DY=60-(int(a[1])-58); return "desfase %d %d"%(s.DX,s.DY)
    def normal(s): return s.C(SVC+'s:StopSimulationAsync() return s:GetDeviceAsync()')
    def barra(s):
        """Las casillas de la barra de Roblox que se ven, con lo que dice cada una."""
        return s.C('local o={} for _,x in game:GetService("CoreGui").RobloxGui.Backpack.Hotbar:GetChildren() do if x:IsA("GuiObject") and x.Visible then local t=x:FindFirstChild("ToolName",true) o[#o+1]=string.format("%s «%s» en %d,%d",x.Name,t and t.Text or "",x.AbsolutePosition.X,x.AbsolutePosition.Y) end end table.sort(o) return table.concat(o," | ")')
    def centro(s,n):
        x=s.C(f'local pg=game.Players.LocalPlayer.PlayerGui local b=("{n}"):match("^%d$") and game:GetService("CoreGui").RobloxGui.Backpack.Hotbar["{n}"] or pg:FindFirstChild("{n}",true) local p=b.AbsolutePosition+b.AbsoluteSize/2 return string.format("%d %d",p.X,p.Y)').split(); return int(x[-2]),int(x[-1])
    def tocar(s,n,ms=60): x,y=s.centro(n); s.g.raton(('m',x+s.DX,y+s.DY),('w',80),('d',),('w',ms),('u',))
    def arrastrar(s,x,y,dx,dy,ms): s.g.raton(('m',x+s.DX,y+s.DY),('w',80),('d',),('w',60),('m',x+dx//2+s.DX,y+dy//2+s.DY),('w',40),('m',x+dx+s.DX,y+dy+s.DY),('w',ms),('u',))
