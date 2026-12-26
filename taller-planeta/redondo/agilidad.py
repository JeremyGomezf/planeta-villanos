"""Esquives alrededor de un rival, guardia, saltos de pared según la vida y bordes a los que se trepa. agilidad.py [tierra]"""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
t=time.time(); r,g=juega(); TIERRA=sys.argv[1] if len(sys.argv)>1 else "Isla de Llegada"
print(a_tierra(g,TIERRA),"quieto",quieto(g,"Vecino"))
g.sv('local m=workspace.Vecino m.Humanoid.MaxHealth=5000 m.Humanoid.Health=5000 return ""')
ENTRE=YO+'''local k=workspace.Vecino.HumanoidRootPart local q=r.Position-k.Position q-=a*q:Dot(a) '''
listo=lambda vida=100: g.sv(f'local m=game.Players:GetPlayers()[1].Character m.Humanoid.Health={vida} for n in m:GetAttributes() do if n:sub(1,6)=="Listo_" then m:SetAttribute(n,0) end end return ""')
for nom,k,d in (("derecha","D",9),("izquierda","A",9),("derecha de cerca","D",5)):
    listo(); junto(g,"Vecino",d); time.sleep(.3); g.teclas(('p','T')); time.sleep(.5); g.cl(ENTRE+'_G.q0=q return ""'); g.teclas(('d',k),('w',60),('p','Q'),('w',420),('u',k)); time.sleep(.1)
    print("esquive a la",nom,"fijado:",g.cl(ENTRE+'local s=math.deg(math.acos(math.clamp(q.Unit:Dot(_G.q0.Unit),-1,1))) return string.format("rodea %.0f°, de %.1f a %.1f studs",s,_G.q0.Magnitude,q.Magnitude)')); g.teclas(('p','T')); time.sleep(.3)
for nom,k in (("atrás","S"),("adelante","W")):
    listo(); junto(g,"Vecino",24); time.sleep(.3); g.cl(YO+'_G.p0=r.Position return ""'); g.teclas(('d',k),('w',60),('p','Q'),('w',560),('u',k)); print("esquive",nom,g.cl(YO+'local d=r.Position-_G.p0 d-=a*d:Dot(a) return string.format("%.1f studs",d.Magnitude)'))
listo(); junto(g,"Vecino",24); time.sleep(.6); g.teclas(('d','F'),('w',500)); print("guardia",g.sv(YO+'return tostring(c:GetAttribute("Bloqueando"))'),end="; "); g.teclas(('u','F')); time.sleep(.3); print("suelta",g.sv(YO+'return tostring(c:GetAttribute("Bloqueando"))'))
# una pared o un escalón de prueba delante del jugador, solo en su pantalla; anota lo más alto que llega y dónde acaba
g.cl('''_G.apoyos={} if _G.oye then _G.oye:Disconnect() end local s=game:GetService("RunService") _G.oye=s.Heartbeat:Connect(function() local c=game.Players.LocalPlayer.Character local r=c and c:FindFirstChild("HumanoidRootPart") if r and _G.base then _G.alto=math.max(_G.alto,r.Position.Magnitude-_G.base) end end) return ""''')
def prueba(nombre,alto,vida,pulsos,cada):
    listo(vida); junto(g,"Vecino",24); time.sleep(.4)
    g.cl(YO+f'''local E=require(game.ReplicatedStorage.Compartido.Esfera) local v=workspace:FindFirstChild("ParedP") if v then v:Destroy() end local f=r.CFrame.LookVector local p=Instance.new("Part") p.Name="ParedP" p.Anchored=true p.Size=Vector3.new(16,{alto}+20,10) p.CFrame=E.Marco(r.Position+f*8.5,f)*CFrame.new(0,{alto}/2-13,0) p.Parent=workspace _G.base=r.Position.Magnitude _G.alto=0 return ""''')
    acc=[('d','W'),('w',160)]
    for i in range(pulsos): acc+= [('d','Space'),('w',70),('u','Space'),('w',cada-70)]
    g.teclas(*acc,('w',300),('u','W')); time.sleep(.9)
    print(f"{nombre}: sube {g.cl('return string.format([[%.1f]],_G.alto)')} studs y acaba a",g.cl(YO+'return string.format("%.1f %s",r.Position.Magnitude-_G.base,h:GetState().Name)'))
prueba("pared de 60, vida 100, un salto",60,100,1,300)
prueba("pared de 60, vida 100, cinco saltos",60,100,5,330)
prueba("pared de 60, vida 60, cinco saltos",60,60,5,330)
prueba("pared de 60, vida 20, cinco saltos",60,20,5,330)
for alto in (5,8,10,12): prueba(f"escalón de {alto}, un salto",alto,100,1,300)
prueba("escalón de 18, dos saltos",18,100,2,330)
g.cl('workspace.ParedP:Destroy() _G.oye:Disconnect() return ""')
print(avisos(g)); print(round(time.time()-t,1)); r.cerrar()
