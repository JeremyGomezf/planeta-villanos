"""El mando simulado de Studio: caminar, girar la cámara, fijar con R3, bloquear con L2 y recorrer la barra con L1. La primera pulsación solo cambia a modo mando.
Al mando simulado no se le puede pulsar la cruceta ni ABXY con el teclado: los poderes, la furia y el golpe se disparan desde su acción."""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
t=time.time(); r,g=juega(); F=[]
def mando(si): x=g.red.rpc("tools/call",{"name":"open_plugin","arguments":{"plugin_id":"ControlsEmulator","item_id":"Toggle","plugin_type":"Feature","data_model":"Standalone","open":si,"studio_id":g.id}},30); time.sleep(1); return str(x)[:60]
CAM='''local P=game.Players.LocalPlayer local c=workspace.CurrentCamera local R=P.Character.HumanoidRootPart local u=R.Position.Unit local d=c.CFrame.LookVector local rf=u:Cross(Vector3.yAxis).Unit local h=d-u*d:Dot(u) return string.format("cámara giro %.0f° incl %.0f° ladeo %.2f° zoom %.1f",math.deg(math.atan2(h:Dot(u:Cross(rf)),h:Dot(rf))),math.deg(math.asin(d:Dot(u))),math.deg(math.asin(math.clamp(c.CFrame.RightVector:Dot(u),-1,1))),(c.Focus.Position-c.CFrame.Position).Magnitude)'''
REG='''local v=workspace.Vecino local c=game.Players.LocalPlayer.Character local cc=workspace.CurrentCamera return string.format("vecino a %.1f, cámara-rival %.1f°; fijado %s; bloquea %s; entrada %s",(v:GetPivot().Position-c:GetPivot().Position).Magnitude,math.deg(cc.CFrame.LookVector:Angle(v:GetPivot().Position-cc.CFrame.Position)),tostring(game.Players.LocalPlayer.PlayerGui.Fijado.Enabled),tostring(c:GetAttribute("Bloqueando")),game:GetService("UserInputService").PreferredInput.Name)'''
VEL='''local r=game.Players.LocalPlayer.Character.HumanoidRootPart local a=r.Position.Unit local v=r.AssemblyLinearVelocity v-=a*v:Dot(a) local c=workspace.CurrentCamera.CFrame return string.format("al frente %.1f, a la derecha %.1f studs/s",v:Dot((c.LookVector-a*c.LookVector:Dot(a)).Unit),v:Dot(c.RightVector))'''
g.raton(('m',300,200),('w',60)); print(a_tierra(g,"Isla de Llegada")); quieto(g,"Vecino"); junto(g,"Vecino",14); time.sleep(.4); g.teclas(('d','W'),('w',400)); print("W teclado:",g.cl(VEL)); g.teclas(('u','W')); time.sleep(.3)
mando(True)
try:
    for k,n in (("W","palo adelante"),("D","palo derecha"),("S","palo atrás"),("A","palo izquierda")):
        g.teclas(('d',k),('w',600)); print(n,g.cl(VEL)); g.teclas(('u',k)); time.sleep(.25)
    print(g.cl(CAM))
    for k,n in (("L","cámara derecha"),("J","izquierda"),("I","arriba"),("K","abajo")):
        g.teclas(('d',k),('w',300),('u',k)); time.sleep(.15); print(n,g.cl(CAM))
    junto(g,"Vecino",11); time.sleep(.5); g.teclas(('p','H')); time.sleep(.6); print("R3:",g.cl(REG),g.cl(CAM)); g.teclas(('d','D'),('w',700)); print("de lado:",g.cl(VEL),g.cl(REG)); foto(g,"md_0"); F.append(("md_0","fijado con mando")); g.teclas(('u','D')); time.sleep(.2)
    g.teclas(('d','E'),('w',400)); print("L2:",g.cl(REG)); foto(g,"md_1"); F.append(("md_1","guardia con L2")); g.teclas(('u','E')); time.sleep(.3); print("suelta L2:",g.cl(REG)); g.teclas(('p','H')); time.sleep(.3); print("R3 otra vez:",g.cl(REG))
    TOCA=lambda n: g.cl(f'local a=game.ReplicatedStorage.Combate["{n}"] local o={{}} for _,b in a:GetChildren() do if b.KeyCode.Name:find("Button") or b.KeyCode.Name:find("DPad") then o[#o+1]=b.KeyCode.Name end end a:Fire(true) task.wait(.1) a:Fire(false) return table.concat(o,",")').strip()
    LISTOS=YO+'local o={} for k,v in c:GetAttributes() do if k:sub(1,6)=="Listo_" and v>workspace:GetServerTimeNow() then o[#o+1]=string.format("%s %.0f s",k:sub(7),v-workspace:GetServerTimeNow()) end end table.sort(o) local t=c:FindFirstChildOfClass("Tool") return table.concat(o,", ")..string.format("; desatado %.0f s; en la mano %s; vecino %.0f",math.max(0,(c:GetAttribute("DesatadoHasta") or 0)-workspace:GetServerTimeNow()),t and t.Name or "nada",workspace.Vecino.Humanoid.Health)'
    g.sv('local m=workspace.Vecino m.Humanoid.MaxHealth=5000 m.Humanoid.Health=5000 return ""')
    for n in ("Poder1","Poder2","Poder3","Poder4","Golpe"): junto(g,"Vecino",6); time.sleep(.5); print(n,TOCA(n),end=" -> "); time.sleep(1.6); print(g.sv(LISTOS))
    g.sv(YO+'c:SetAttribute("Furia",100) return ""'); time.sleep(.3); print("Furia",TOCA("Furia"),end=" -> "); time.sleep(.8); print(g.sv(LISTOS))
    en_servidor(g,'local S=game.ServerScriptService.Servidor local J=game.Players:GetPlayers()[1] require(S.Herramientas).DarArma(J,"Hacha") require(S.Frascos).Dar(J,"Fuerza")'); time.sleep(1.2)
    for _ in range(8): g.teclas(('p','R')); time.sleep(.45); print("  L1:",g.sv(YO+'local t=c:FindFirstChildOfClass("Tool") return t and t.Name or "nada"'),end="")
    print()
finally: mando(False)
time.sleep(.4); g.teclas(('d','W'),('w',400)); print("de vuelta al teclado:",g.cl(VEL)); g.teclas(('u','W')); print(avisos(g)); r.cerrar(); print(round(time.time()-t,1)); mosaico("mando",2,F)
