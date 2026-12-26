"""Un aparato táctil simulado: palanca, saltar, girar la cámara, golpear, bloquear, esquivar, fijar, los poderes, la furia, y sacar un arma y un frasco.
celular.py [samsung_galaxy_a06 | iphone_16 | samsung_galaxy_tab_a9]"""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
t=time.time(); APARATO=sys.argv[1] if len(sys.argv)>1 else "samsung_galaxy_a06"; r,g,T=T.juega(APARATO); FO=[]
W,H=[int(float(x)) for x in T.C('local v=workspace.CurrentCamera.ViewportSize return v.X..","..v.Y').split(",")]; PX,PY=int(W*.184),int(H*.74); CX,CY=int(W*.61),int(H*.355)
def f(n): foto(g,f"cr_{len(FO)}"); FO.append((f"cr_{len(FO)}",n))
GIRO='local E=require(game.ReplicatedStorage.Compartido.Esfera) local c=workspace.CurrentCamera local x,y,z=(E.Marco(c.Focus.Position):ToObjectSpace(c.CFrame)):ToEulerAnglesYXZ() return string.format("inclina %.1f gira %.1f ladea %.2f zoom %.1f",math.deg(x),math.deg(y),math.deg(z),(c.Focus.Position-c.CFrame.Position).Magnitude)'
ANG='''local m=workspace.Vecino.HumanoidRootPart local c=workspace.CurrentCamera local d=m.Position-c.CFrame.Position local P=game.Players.LocalPlayer.Character.HumanoidRootPart local q=m.Position-P.Position local u=P.Position.Unit q=(q-u*q:Dot(u)) return string.format("fijado %s cámara-rival %.1f°, cuerpo-rival %.1f°, dist %.1f, ladeo %.2f°, vida rival %.0f",tostring(game.Players.LocalPlayer.PlayerGui.Fijado.Enabled),math.deg(c.CFrame.LookVector:Angle(d)),math.deg(P.CFrame.LookVector:Angle(q)),q.Magnitude,math.deg(math.asin(math.clamp(c.CFrame.RightVector:Dot(u),-1,1))),workspace.Vecino.Humanoid.Health)'''
try:
    print(a_tierra(g,"Isla de Llegada")); print("quieto",quieto(g,"Vecino")); print(f"pantalla {W}x{H},",T.C('return game:GetService("UserInputService").PreferredInput.Name'),"| barra:",T.barra())
    f("celular"); pista(g,"yo",2.4,.2); T.arrastrar(PX,PY,0,-70,1600); time.sleep(.5); print("palanca adelante",lee_pista(g)); print("   ",estado(g))
    pista(g,"yo",1.4,.07); time.sleep(.1); T.tocar("JumpButton",80); time.sleep(1.3); print("saltar",lee_pista(g))
    a=T.C(GIRO); T.arrastrar(CX,CY,90,0,200); time.sleep(.3); b=T.C(GIRO); T.arrastrar(CX,CY,0,40,200); time.sleep(.3); print("cámara",a,"-> derecha",b,"-> abajo",T.C(GIRO))
    junto(g,"Vecino",5); time.sleep(.5)
    T.C('_G.pr={} if _G.prc then for _,c in _G.prc do c:Disconnect() end end _G.prc={} local J=game.Players.LocalPlayer.Character for _,a in game.ReplicatedStorage.Combate:GetChildren() do table.insert(_G.prc,a.Pressed:Connect(function() table.insert(_G.pr,"+"..a.Name) task.wait(.3) table.insert(_G.pr,"a 0.3 s bloquea "..tostring(J:GetAttribute("Bloqueando"))) end)) table.insert(_G.prc,a.Released:Connect(function() table.insert(_G.pr,"-"..a.Name) end)) end return ""')
    for n,ms in (("Golpe",900),("Bloquear",600),("Esquivar",60)):
        a=T.C(ANG)[-8:]; T.tocar(n,ms); time.sleep(.8); print(n,T.C('local x=table.concat(_G.pr,", ") table.clear(_G.pr) return x.." | ahora "..tostring(game.Players.LocalPlayer.Character:GetAttribute("Bloqueando"))'),"| rival",a,"->",T.C(ANG)[-8:])
    junto(g,"Vecino",11); time.sleep(.5); T.tocar("Fijar"); time.sleep(.7); print("fijado  ",T.C(ANG)); f("fijado")
    T.arrastrar(PX,PY,70,0,900); print("de lado ",T.C(ANG)); T.arrastrar(PX,PY,0,-70,500); print("hacia él",T.C(ANG)); T.tocar("Fijar"); time.sleep(.4); print("soltado ",T.C(ANG))
    junto(g,"Vecino",6); time.sleep(.6); DICE='local o={} for _,n in {"Poder4","Furia"} do o[#o+1]=n.." «"..game.Players.LocalPlayer.PlayerGui.Tactil[n].Texto.Text.."»" end return table.concat(o,", ")'
    LISTOS=YO+'local o={} for k,v in c:GetAttributes() do if k:sub(1,6)=="Listo_" and v>workspace:GetServerTimeNow() then o[#o+1]=string.format("%s %.0f s",k:sub(7),v-workspace:GetServerTimeNow()) end end table.sort(o) return "en recarga: "..table.concat(o,", ")..string.format("; desatado %.0f s más",math.max(0,(c:GetAttribute("DesatadoHasta") or 0)-workspace:GetServerTimeNow()))'
    print("dicen",T.C(DICE)); f("poderes")
    for n in ("1","Poder4"): T.tocar(n); time.sleep(1.6); print("toca",n,"->",g.sv(LISTOS),"|",T.C(DICE))
    T.tocar("Furia"); time.sleep(.6); print("furia vacía ->",g.sv(LISTOS)); g.sv(YO+'c:SetAttribute("Furia",100) return ""'); time.sleep(.5); print("llena, dice",T.C(DICE)); f("furia llena"); T.tocar("Furia"); time.sleep(.8); print("toca Furia ->",g.sv(LISTOS),"|",T.C(DICE)); f("desatada")
    COSA='local b=game.Players.LocalPlayer.PlayerGui.Tactil.Cosa local x=game.Players.LocalPlayer.Character:FindFirstChildOfClass("Tool") return string.format("botón %s «%s», en la mano %s",b.Visible and "se ve" or "escondido",b.Texto.Text,x and x.Name or "nada")'
    print("sin cosas:",T.C(COSA)); en_servidor(g,'local S=game.ServerScriptService.Servidor local J=game.Players:GetPlayers()[1] require(S.Herramientas).DarArma(J,"Hacha") require(S.Frascos).Dar(J,"Fuerza")'); time.sleep(1.2); print("con arma y frasco:",T.C(COSA)); f("con cosas")
    for _ in range(3): T.tocar("Cosa"); time.sleep(.35); print("  seguido:",T.C(COSA))
    time.sleep(1.6); T.tocar("Cosa"); time.sleep(.5); print("  tras una pausa:",T.C(COSA)); time.sleep(1.6); T.tocar("Cosa"); time.sleep(.5); print("  otra pausa:",T.C(COSA))
    for _ in range(3):
        if "Fuerza" in T.C(COSA).split("en la mano")[1]: break
        T.tocar("Cosa"); time.sleep(.35)
    T.tocar("Golpe"); time.sleep(2); print("bebe:",g.sv(YO+'return "suero "..tostring(c:GetAttribute("Suero"))'),"|",T.C(COSA))
    en_servidor(g,'local S=game.ServerScriptService.Servidor local J=game.Players:GetPlayers()[1] require(S.Herramientas).DarPoder(J,"Derrumbe",J.Character:GetPivot().Position+Vector3.new(0,20,0))'); time.sleep(3); print("le dan un poder:",T.C(COSA)); f("llega un poder")
    T.tocar("Cosa"); time.sleep(.5); print("  lo saca:",T.C(COSA)); T.tocar("Golpe"); time.sleep(2); print("  lo usa:",T.C(COSA),"| barra:",T.barra()); time.sleep(.5); T.tocar("Cosa"); time.sleep(.5); print("  lo guarda:",T.C(COSA))
    for _ in range(3):
        if "Hacha" in T.C(COSA).split("en la mano")[1]: break
        T.tocar("Cosa"); time.sleep(.35)
    print("arma:",T.C(COSA)); T.tocar("Golpe",700); time.sleep(.3); f("con el arma"); T.tocar("Poder4"); time.sleep(1.2); print("tras un poder:",T.C(COSA))
finally: print("al terminar:",T.normal())
print(avisos(g)); r.cerrar(); print(round(time.time()-t,1)); mosaico("celular" if len(sys.argv)<2 else "celular_"+APARATO,2,FO)
