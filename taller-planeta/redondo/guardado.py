"""El guardado con un almacén de mentira, porque Studio no tiene permiso para usar los de verdad: entrar, salir, volver a entrar,
otro servidor que todavía lo tiene, errores de Roblox y datos viejos. No prueba los almacenes reales: eso solo se ve en el juego publicado."""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
f=open("../src/Servidor/Perfiles.luau",encoding="utf-8").read()
def pon(a,b):
    global f
    assert f.count(a)==1,(f.count(a),a); f=f.replace(a,b)
pon("DataStoreService:GetDataStore(ALMACEN)","_G.almacen"); pon("if RunService:IsStudio() then 1 else 5","5"); pon("task.wait(intento * 1.5)","task.wait(intento * .1)"); pon("task.wait(intento)","task.wait(.05)")
pon("Players.PlayerAdded:Connect(alEntrar)\nfor _, jugador in Players:GetPlayers() do\n\ttask.spawn(alEntrar, jugador)\nend\n",""); pon("Players.PlayerRemoving:Connect(alSalir)\n","")
i=f.index("game:BindToClose("); f=f[:i]+"Perfiles.entra=alEntrar Perfiles.sale=alSalir Perfiles.guardar=guardar\nreturn Perfiles\n"
r,g=juega(); t=time.time()
g.sv('for i=1,8 do local m=Instance.new("ModuleScript") m.Name="Perfiles"..i m.Source=[==['+f+']==] m.Parent=game.ServerScriptService end return ""')
en_servidor(g,'''local H=game:GetService("HttpService") local J=game.Players:GetPlayers()[1] local o={} local function di(x) o[#o+1]=x workspace:SetAttribute("Dio",table.concat(o,"\\n")) end
_G.disco={} _G.fallan=0 local function copia(v) return v and H:JSONDecode(H:JSONEncode(v)) end
_G.almacen={UpdateAsync=function(_,k,f) task.wait(.05) if _G.fallan>0 then _G.fallan-=1 error("502: fallo de mentira") end local v=f(copia(_G.disco[k])) if v~=nil then _G.disco[k]=copia(v) end return v end}
local n=0 local function servidor() n+=1 return require(game.ServerScriptService["Perfiles"..n]) end
local K="Jugador"..J.UserId local function lista(t) local L={} for k in t do L[#L+1]=k end table.sort(L) return table.concat(L,",") end local function como(p) return "barra "..table.concat(p.Barra,",").." sabe "..lista(p.Poderes).." armas ["..lista(p.Armas).."] frascos ["..lista(p.Frascos).."] suero "..tostring(p.Suero).." bajas "..p.Bajas.." vencidos ["..lista(p.Vencidos).."] bando "..tostring(p.Bando) end
local A=servidor() A.entra(J) local p=A.De(J) di("nuevo: "..como(p).." | sesión en disco "..tostring(_G.disco[K].Sesion~=nil))
p.Poderes.Derrumbe=true p.Barra[2]="Derrumbe" p.Armas.Hacha=true p.Frascos.Coloso=true p.Suero="Coloso" p.Bajas=7 p.Vencidos.Casero=true p.Bando="Renegados" p.Misiones.uno={Lleva=3} A.sale(J) di("salió: sesión en disco "..tostring(_G.disco[K].Sesion~=nil).." "..#H:JSONEncode(_G.disco[K]).." letras")
local B=servidor() B.entra(J) di("otro servidor lo lee: "..como(B.De(J)).." misión "..H:JSONEncode(B.De(J).Misiones))
_G.disco[K].Sesion={Servidor="otro",Hora=os.time()} local C=servidor() local t0=os.clock() task.delay(.35,function() _G.disco[K].Sesion=nil _G.disco[K].Bajas=8 end) C.entra(J) di(string.format("ocupado por otro que lo suelta: esperó %.2f s y leyó %d bajas",os.clock()-t0,C.De(J).Bajas))
_G.disco[K].Sesion={Servidor="otro",Hora=os.time()} C.De(J).Bajas=99 C.guardar(J,false) di("si otro servidor lo tomó, el viejo no escribe encima: bajas en disco ".._G.disco[K].Bajas)
local D=servidor() t0=os.clock() D.entra(J) di(string.format("si el otro nunca lo suelta: esperó %.2f s y entró con %d bajas",os.clock()-t0,D.De(J).Bajas)) D.sale(J)
_G.fallan=99 local E=servidor() E.entra(J) E.De(J).Bajas=0 _G.fallan=0 E.guardar(J,true) di("Roblox no contesta: perfil nuevo, avisa "..tostring(J:GetAttribute("SinGuardar")).." y no borra: bajas en disco ".._G.disco[K].Bajas)
_G.fallan=2 local F=servidor() F.entra(J) di("falla dos veces y a la tercera lee: bajas "..F.De(J).Bajas..", avisa "..tostring(J:GetAttribute("SinGuardar"))) F.De(J).Bajas=9 _G.fallan=2 F.guardar(J,false) di("falla dos veces al guardar: bajas en disco ".._G.disco[K].Bajas) F.sale(J)
_G.disco[K]={Barra={"NoExiste","Derrumbe",3,"LanzaSolar"},Poderes={NoExiste=true,Derrumbe=true},Armas={Espada=true},Frascos="mal",Bajas="12",Suero="Nada",Vencidos={Thor=true}} local G=servidor() G.entra(J) di("datos rotos o viejos: "..como(G.De(J))) di("FIN")''')
for _ in range(40):
    time.sleep(.5); x=g.sv('return tostring(workspace:GetAttribute("Dio"))')
    if x.endswith("FIN"): break
print(x); print(g.cl('local c=game:GetService("TextChatService").TextChannels.RBXGeneral return tostring(game.Players.LocalPlayer:GetAttribute("SinGuardar"))')); print(avisos(g)); print(round(time.time()-t,1)); r.cerrar()
