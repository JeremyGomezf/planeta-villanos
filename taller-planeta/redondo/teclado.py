"""Teclado y cámara: zoom, flechas, Mayús, una pared detrás y primera persona. teclado.py [tierra]"""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
t=time.time(); r,g=juega(); FO=[]; TIERRA=sys.argv[1] if len(sys.argv)>1 else "El Refugio"
def f(n): foto(g,f"pc_{len(FO)}"); FO.append((f"pc_{len(FO)}",n))
Q='''local P=game.Players.LocalPlayer local c=workspace.CurrentCamera local R=P.Character.HumanoidRootPart local u=R.Position.Unit local d=c.CFrame.LookVector local rf=u:Cross(Vector3.yAxis).Unit local h=d-u*d:Dot(u) local v=R.AssemblyLinearVelocity v-=u*v:Dot(u) return string.format("giro %.0f° incl %.0f° ladeo %.2f° zoom %.1f | cuerpo-cámara %.0f° vel %.1f derecho %.1f° | %s %s %s",math.deg(math.atan2(h:Dot(u:Cross(rf)),h:Dot(rf))),math.deg(math.asin(d:Dot(u))),math.deg(math.asin(math.clamp(c.CFrame.RightVector:Dot(u),-1,1))),(c.Focus.Position-c.CFrame.Position).Magnitude,math.deg(R.CFrame.LookVector:Angle(h)),v.Magnitude,math.deg(math.acos(math.clamp(R.CFrame.UpVector:Dot(u),-1,1))),game:GetService("UserInputService").MouseBehavior.Name,UserSettings():GetService("UserGameSettings").RotationType.Name,R.LocalTransparencyModifier>.5 and "cuerpo oculto" or "cuerpo visible")'''
print(a_tierra(g,TIERRA,False)); time.sleep(1); g.raton(('m',400,200),('w',100)); print("inicio     ",g.cl(Q))
z=lambda k,ms: (g.teclas(('d',k),('w',ms),('u',k)),time.sleep(.5))
z('O',500); print("O (alejar) ",g.cl(Q)); z('I',300); print("I (acercar)",g.cl(Q))
g.teclas(('d','Left'),('w',300),('u','Left')); time.sleep(.2); print("flecha izq.",g.cl(Q))
# Mayús: la opción es de cada jugador, así que se enciende desde dentro del juego, en su misma cámara. Con los controles antiguos de Roblox no se puede
M='local m=game.StarterPlayer:FindFirstChild("PlayerModule") or game.Players.LocalPlayer.PlayerScripts.PlayerModule local c=require(m.CameraModule).activeCameraController if c then c:SetIsMouseLocked(%s) c:SetMouseLockOffset(Vector3.new(%s,0,0)) end'
dentro(g,M%("true","1.75")); time.sleep(.6); print("Mayús      ",g.cl(Q)); f("Mayús")
for k in ("W","S","A","D"): g.teclas(('d',k),('w',500)); print("  camina",k,g.cl(Q)); g.teclas(('u',k))
g.teclas(('d','Right'),('w',300),('u','Right')); time.sleep(.3); print("  gira     ",g.cl(Q)); dentro(g,M%("false","0")); time.sleep(.5); print("sin Mayús  ",g.cl(Q))
# una pared justo detrás de la cámara
g.cl(YO+'local E=require(game.ReplicatedStorage.Compartido.Esfera) local c=workspace.CurrentCamera local d=E.Plano(c.CFrame.Position-r.Position,a).Unit local p=Instance.new("Part") p.Name="ParedP" p.Anchored=true p.Size=Vector3.new(30,40,1) p.CFrame=E.Marco(r.Position+d*5,d) p.Color=Color3.fromRGB(120,120,120) p.Parent=workspace return ""'); time.sleep(.5); print("con pared  ",g.cl(Q)); f("pared detrás"); g.cl('workspace.ParedP:Destroy() return ""'); time.sleep(.6); print("sin pared  ",g.cl(Q))
z('I',1500); print("1ª persona ",g.cl(Q)); f("primera persona"); g.teclas(('d','W'),('w',500)); print("  camina   ",g.cl(Q)); g.teclas(('u','W')); z('O',500); print("de vuelta  ",g.cl(Q))
f("al final")
print(avisos(g)); r.cerrar(); print(round(time.time()-t,1)); mosaico("teclado",2,FO)
