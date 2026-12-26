"""La fogata de la Isla de Llegada: habla con cada persona con la tecla E y cumple sus misiones de verdad (vence, camina, entrega).
Uso: misiones.py [gente] [cumplir] [caza] [contrarias]
caza: el camino del Cazarrecompensas y lo que el Rey dice al final. contrarias: acepta a la vez la suya y la de la Doctora, y cumple una."""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
A=sys.argv[1:]; todo=not any(a in("gente","cumplir","caza","contrarias") for a in A); r,g=juega(); t=time.time(); L=[]
IDS={"Guardafaro":"Guardafaro","Cartografa":"Cartógrafa","Doctora":"Doctora","Rey":"Rey sin tierra","Cazarrecompensas":"Cazarrecompensas"}
g.cl('''_G.chat={} _G.dice={} game:GetService("TextChatService").MessageReceived:Connect(function(m) table.insert(_G.chat,m.Text) end) game.ReplicatedStorage.Eventos.Efecto.OnClientEvent:Connect(function(t,d) if t=="Habla" then table.insert(_G.dice,d.Personaje.Name..": "..table.concat(d.Dice," / ")..(d.Senala and " [señala]" or "")) end end) return ""''')
def oye(que):
    x=g.cl(f'local t=table.concat(_G.{que}," | ") table.clear(_G.{que}) return t'); return x
en_servidor(g,'''local S=game.ServerScriptService.Servidor local M=require(S.Misiones) local Pf=require(S.Perfiles) local C=require(S.Combatiente) local D=require(S.Dano) local T=require(S.Territorios) local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local Z=require(game.ReplicatedStorage.Compartido.Zonas) local En=require(S.Enemigos) local Pe=require(S.Personajes) local F=require(S.Frascos) local H=game:GetService("HttpService") local J=game.Players:GetPlayers()[1]
local function ir(q,mira) pcall(J.RequestStreamAroundAsync,J,q,8) local s=Z.Suelo(q+E.Arriba(q)*60,300) or q J.Character:PivotTo(E.Marco(s+E.Arriba(s)*3.2,mira and mira-s or nil)) end
workspace:GetAttributeChangedSignal("Haz"):Connect(function() local x=workspace:GetAttribute("Haz"):split(":") local d="hecho" J.Character.Humanoid.Health=J.Character.Humanoid.MaxHealth
if x[1]=="perfil" then local p=Pf.De(J) local a={} for k in p.Armas do a[#a+1]=k end local f={} for k in p.Frascos do f[#f+1]=k end d=H:JSONEncode(p.Misiones).." armas "..table.concat(a,",").." frascos "..table.concat(f,",")
elseif x[1]=="junto" then for _,m in workspace:GetChildren() do if m.Name==x[2] and m:IsA("Model") then local k=m:GetPivot() local q=(k*CFrame.new(0,0,-5)).Position ir(q,k.Position) end end
elseif x[1]=="ruedo" then local q=P.Punto("Isla de Llegada",tonumber(x[2]),tonumber(x[3])) ir(q,P.Punto("Isla de Llegada",0,-42))
elseif x[1]=="mata" then local yo=C.Obtener(J.Character) for i=1,tonumber(x[3]) do local ds=En[x[2]].Diseno local c=Pe.Crear(ds,J.Character:GetPivot()*CFrame.new(0,3,-9)) task.wait(.05) D.Golpear(yo,c,{Dano=5000,Origen=yo.Raiz.Position,PegaEnSuelo=true}) task.wait(.05) task.delay(1,function() c.Modelo:Destroy() end) end
elseif x[1]=="pisa" then ir(P.Punto(x[2],0,0))
elseif x[1]=="frasco" then d=tostring(F.Dar(J,x[2]))
elseif x[1]=="quita" then d=tostring(F.Quitar(J,x[2]))
elseif x[1]=="vence" then for _,te in T do for _,r in te.Regentes or {} do if r[3]~="Remendon" and math.random()<tonumber(x[2]) then Pf.De(J).Vencidos[r[3]]=true end end end d="faltan "..M.Faltan(J)
elseif x[1]=="final" then Pf.De(J).Vencidos.Remendon=true
elseif x[1]=="olvida" then Pf.De(J).Misiones={} for k in Pf.De(J).Frascos do F.Quitar(J,k) end
elseif x[1]=="pasa" then Pf.De(J).Misiones[x[2]].Hora=0 end
workspace:SetAttribute("Dio",d..":"..x[#x]) end) task.wait(150)''')
k=[0]
def haz(x,e=25):
    k[0]+=1; g.sv(f'workspace:SetAttribute("Haz","{x}:{k[0]}") return ""'); t0=time.time()
    while time.time()-t0<e:
        d=g.sv('return tostring(workspace:GetAttribute("Dio"))')
        if d.endswith(f":{k[0]}"): return d[:-len(str(k[0]))-1]
        time.sleep(.15)
    return "SIN RESPUESTA"
def habla(id,foto_=None):
    haz("junto:"+IDS[id]); mirando(g,IDS[id]); time.sleep(.8); g.teclas(('d','E'),('w',120),('u','E')); time.sleep(.9)
    if foto_:
        time.sleep(foto_); sin_cine(g); g.cl(f'local m=workspace["{IDS[id]}"] local k=m:GetPivot() local a=k.Position.Unit local c=workspace.CurrentCamera c.CameraType=Enum.CameraType.Scriptable c.CFrame=CFrame.lookAt(game.Players.LocalPlayer.Character:GetPivot().Position+a*2.6+k.RightVector*3.4,k.Position+a*1.6,a) return ""'); time.sleep(.35); foto(g,"ms_"+id); L.append(("ms_"+id,IDS[id])); g.cl('workspace.CurrentCamera.CameraType=Enum.CameraType.Custom return ""')
    print("  ",oye("dice") or "NO DIJO NADA")
haz("ruedo:0:-22"); time.sleep(1.2)
if todo or "gente" in A:
    g.cl('local P=require(game.ReplicatedStorage.Compartido.Planeta) local q=P.Punto("Isla de Llegada",0,-42) local a=q.Unit local s=workspace:Raycast(q+a*60,a*-120).Position local n=(P.Punto("Isla de Llegada",0,60)-s) n=(n-a*n:Dot(a)).Unit local c=workspace.CurrentCamera c.CameraType=Enum.CameraType.Scriptable c.CFrame=CFrame.lookAt(s+n*25+a*10,s+a*2,a) return ""'); time.sleep(.6); foto(g,"ms_a"); L.append(("ms_a","la fogata")); g.cl('workspace.CurrentCamera.CameraType=Enum.CameraType.Custom return ""')
    for id in IDS: habla(id,1.0)
    print("segunda vez:")
    for id in IDS: habla(id)
    print(haz("perfil"))
if todo or "cumplir" in A:
    for id in IDS: habla(id)
    print("vence a 8 de la banda:",haz("mata:Cobrador:7")); print("  van:",haz("perfil")); print(haz("mata:Portero:1")); time.sleep(.5); print("  chat:",oye("chat")); print("  ",haz("perfil"))
    for x in ("Ciudad Doble","Ciudad Coraza","Colina del Abuelo","Valle del Plomo","Valle de los Colmillos","Isla de las Valientes","Barrio Viejo"): haz("pisa:"+x); time.sleep(2.6)
    print("tras siete tierras:",haz("perfil")); print("  chat:",oye("chat"))
    haz("ruedo:0:-22"); time.sleep(1); print("tiene el suero:",haz("frasco:Regeneracion")); habla("Doctora"); print("  chat:",oye("chat")); print("  ",haz("perfil")); habla("Doctora"); habla("Cazarrecompensas")
    print("vence a la mitad de los jefes:",haz("vence:0.5")); habla("Rey"); habla("Rey"); print("y a todos:",haz("vence:2")); habla("Rey")
if todo or "caza" in A:
    haz("olvida"); haz("ruedo:0:-22"); time.sleep(1); print("el otro camino:"); habla("Cazarrecompensas"); print("vence a 12 de la brea:",haz("mata:Tomado:11")); print("  van:",haz("perfil")); haz("mata:Charco:1"); time.sleep(.5); print("  chat:",oye("chat")); print("  ",haz("perfil"))
    haz("ruedo:0:-22"); time.sleep(.6); habla("Doctora"); habla("Cazarrecompensas"); print("  antes de tiempo:",haz("perfil")); haz("pasa:Cazarrecompensas"); habla("Cazarrecompensas"); print("  cinco minutos después:",haz("perfil"))
    print("vence a todos:",haz("vence:2")); habla("Rey"); haz("final"); habla("Rey"); sin_cine(g)
if todo or "contrarias" in A:
    for primero in ("Doctora","Cazarrecompensas"):
        haz("olvida"); haz("ruedo:0:-22"); time.sleep(1); print("acepta las dos y cumple la de",primero); habla("Doctora"); habla("Cazarrecompensas"); haz("mata:Tomado:3")
        if primero=="Doctora": haz("frasco:Regeneracion"); habla("Doctora"); print("  vence a 12:",haz("mata:Tomado:12",40))
        else: print("  vence a 9 más:",haz("mata:Tomado:9",40)); haz("frasco:Regeneracion")
        haz("ruedo:0:-22"); time.sleep(.6); print("  ",haz("perfil")); habla("Doctora"); habla("Cazarrecompensas")
print(avisos(g)); print(round(time.time()-t,1)); r.cerrar()
if L: mosaico("misiones",3,L)
