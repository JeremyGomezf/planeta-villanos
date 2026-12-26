"""Un celular simulado: palanca, saltar, girar la cámara, golpear, bloquear, esquivar y fijar."""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
t=time.time(); r,g=juega(); T=T(g); FO=[]
def f(n): foto(g,f"cr_{len(FO)}"); FO.append((f"cr_{len(FO)}",n))
GIRO='local E=require(game.ReplicatedStorage.Compartido.Esfera) local c=workspace.CurrentCamera local x,y,z=(E.Marco(c.Focus.Position):ToObjectSpace(c.CFrame)):ToEulerAnglesYXZ() return string.format("inclina %.1f gira %.1f ladea %.2f zoom %.1f",math.deg(x),math.deg(y),math.deg(z),(c.Focus.Position-c.CFrame.Position).Magnitude)'
ANG='''local m=workspace.Vecino.HumanoidRootPart local c=workspace.CurrentCamera local d=m.Position-c.CFrame.Position local P=game.Players.LocalPlayer.Character.HumanoidRootPart local q=m.Position-P.Position local u=P.Position.Unit q=(q-u*q:Dot(u)) return string.format("fijado %s cámara-rival %.1f°, cuerpo-rival %.1f°, dist %.1f, ladeo %.2f°, vida rival %.0f",tostring(game.Players.LocalPlayer.PlayerGui.Fijado.Enabled),math.deg(c.CFrame.LookVector:Angle(d)),math.deg(P.CFrame.LookVector:Angle(q)),q.Magnitude,math.deg(math.asin(math.clamp(c.CFrame.RightVector:Dot(u),-1,1))),workspace.Vecino.Humanoid.Health)'''
try:
    print(a_tierra(g,"Isla de Llegada")); print("quieto",quieto(g,"Vecino")); print(T.dispositivo("samsung_galaxy_a06"),T.C('return game:GetService("UserInputService").PreferredInput.Name'))
    f("celular"); pista(g,"yo",2.4,.2); T.arrastrar(130,250,0,-70,1600); time.sleep(.5); print("palanca adelante",lee_pista(g)); print("   ",estado(g))
    pista(g,"yo",1.4,.07); time.sleep(.1); T.tocar("JumpButton",80); time.sleep(1.3); print("saltar",lee_pista(g))
    a=T.C(GIRO); T.arrastrar(430,120,90,0,200); time.sleep(.3); b=T.C(GIRO); T.arrastrar(430,120,0,40,200); time.sleep(.3); print("cámara",a,"-> derecha",b,"-> abajo",T.C(GIRO))
    junto(g,"Vecino",5); time.sleep(.5)
    T.C('_G.pr={} if _G.prc then for _,c in _G.prc do c:Disconnect() end end _G.prc={} local J=game.Players.LocalPlayer.Character for _,a in game.ReplicatedStorage.Combate:GetChildren() do table.insert(_G.prc,a.Pressed:Connect(function() table.insert(_G.pr,"+"..a.Name) task.wait(.3) table.insert(_G.pr,"a 0.3 s bloquea "..tostring(J:GetAttribute("Bloqueando"))) end)) table.insert(_G.prc,a.Released:Connect(function() table.insert(_G.pr,"-"..a.Name) end)) end return ""')
    for n,ms in (("Golpe",900),("Bloquear",600),("Esquivar",60)):
        a=T.C(ANG)[-8:]; T.tocar(n,ms); time.sleep(.8); print(n,T.C('local x=table.concat(_G.pr,", ") table.clear(_G.pr) return x.." | ahora "..tostring(game.Players.LocalPlayer.Character:GetAttribute("Bloqueando"))'),"| rival",a,"->",T.C(ANG)[-8:])
    junto(g,"Vecino",11); time.sleep(.5); T.tocar("Fijar"); time.sleep(.7); print("fijado  ",T.C(ANG)); f("fijado")
    T.arrastrar(130,250,70,0,900); print("de lado ",T.C(ANG)); T.arrastrar(130,250,0,-70,500); print("hacia él",T.C(ANG)); T.tocar("Fijar"); time.sleep(.4); print("soltado ",T.C(ANG))
finally: print("al terminar:",T.normal())
print(avisos(g)); r.cerrar(); print(round(time.time()-t,1)); mosaico("celular",2,FO)
