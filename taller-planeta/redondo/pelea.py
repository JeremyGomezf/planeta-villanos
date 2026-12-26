"""La pelea contra el muñeco quieto: combo, los cuatro poderes, furia, esquives, guardia, fijar, muerte y vuelta. pelea.py tierra tierra…
Si el muñeco queda subido a una roca o a un techo, los golpes no le llegan: eso no es un fallo."""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
t=time.time(); r,g=juega(); FO=[]
RE=lambda n=9: " | ".join(l[:60] for l in g.registro().splitlines()[:n])
listo=lambda: g.sv('for _,p in game.Players:GetPlayers() do local m=p.Character m.Humanoid.Health=100 for n in m:GetAttributes() do if n:sub(1,6)=="Listo_" then m:SetAttribute(n,0) end end end return ""')
V=lambda: g.sv('local m=workspace:FindFirstChild("Vecino") return m and string.format("%.0f",m.Humanoid.Health) or "nadie"')
print("barra:",g.cl('local o={} for _,x in game.Players.LocalPlayer.Backpack:GetChildren() do o[#o+1]=x.Name end return table.concat(o,", ")'))
for tierra in sys.argv[1:] or ["Isla de Llegada"]:
    print("==",a_tierra(g,tierra),"quieto",quieto(g,"Vecino")); junto(g,"Vecino",4); time.sleep(.4); g.limpiar(); pista(g,"Vecino",4,.25); g.raton(('m',300,150),('d',),('w',1650),('u',)); time.sleep(2.4); R=g.registro().splitlines(); print("combo: golpes",sum(' Golpe ' in l for l in R),"impactos",sum(' Impacto' in l for l in R),"vida",V(),"\n  ",lee_pista(g))
    for k in ("One","Two","Three","Four"):
        a_tierra(g,tierra) if V() in("nadie","0") else None; listo(); quieto(g,"Vecino"); junto(g,"Vecino",9); time.sleep(.5); a=V(); x=g.cl('local m=workspace["Vecino"] local v,d=workspace.CurrentCamera:WorldToViewportPoint(m.HumanoidRootPart.Position) return string.format("%d %d",v.X,v.Y)').split(); g.raton(('m',int(x[0]),int(x[1])-58)); g.limpiar(); g.teclas(('p',k)); time.sleep(1.9); print(k,"vida",a,"->",V(),"|",RE())
    listo(); quieto(g,"Vecino"); junto(g,"Vecino",7); time.sleep(.4); g.sv(YO+'c:SetAttribute("Furia",100) return ""'); g.limpiar(); a=V(); g.teclas(('p','G')); time.sleep(.5); foto(g,f"pr_{len(FO)}"); FO.append((f"pr_{len(FO)}","furia "+tierra)); time.sleep(1.6); print("furia vida",a,"->",V(),"|",RE())
    for nom,dirs in (("quieto",[]),("adelante",["W"]),("derecha",["D"]),("atrás",["S"])):
        junto(g,"Vecino",14); time.sleep(.3); g.cl(YO+'_G.p0=r.Position return ""'); g.teclas(*([('d',k) for k in dirs]+[('w',120),('p','Q'),('w',250)]+[('u',k) for k in dirs])); time.sleep(.5); print("esquive",nom,g.cl(YO+'local d=r.Position-_G.p0 d-=a*d:Dot(a) return string.format("%.1f studs",d.Magnitude)'),end="; "); time.sleep(1.2)
    print(); g.teclas(('d','F'),('w',500)); print("guardia",g.sv(YO+'return tostring(c:GetAttribute("Bloqueando"))'),end="; "); g.teclas(('u','F')); time.sleep(.3); print("suelta",g.sv(YO+'return tostring(c:GetAttribute("Bloqueando"))'))
    junto(g,"Vecino",11); time.sleep(.4); g.teclas(('p','T')); time.sleep(.6); g.teclas(('d','D'),('w',700)); print("fijado y de lado:",g.cl('''local m=workspace.Vecino.HumanoidRootPart local c=workspace.CurrentCamera local P=game.Players.LocalPlayer.Character.HumanoidRootPart local u=P.Position.Unit local q=m.Position-P.Position q-=u*q:Dot(u) return string.format("cámara %.1f°, cuerpo %.1f°, ladeo del cuerpo %.1f°",math.deg(c.CFrame.LookVector:Angle(m.Position-c.CFrame.Position)),math.deg(P.CFrame.LookVector:Angle(q)),math.deg(math.acos(math.clamp(P.CFrame.UpVector:Dot(u),-1,1))))''')); foto(g,f"pr_{len(FO)}"); FO.append((f"pr_{len(FO)}","fijado "+tierra)); g.teclas(('u','D'),('p','T'))
    g.sv(YO+'h.Health=0 return ""'); time.sleep(1.2); print("muerto:",g.cl(YO+'return h:GetState().Name.." vida "..h.Health'),end=" "); foto(g,f"pr_{len(FO)}"); FO.append((f"pr_{len(FO)}","muerto "+tierra))
    for _ in range(24):
        time.sleep(.5); x=g.cl('local c=game.Players.LocalPlayer.Character local h=c and c:FindFirstChildOfClass("Humanoid") return h and h.Health>0 and c:FindFirstChild("HumanoidRootPart") and "vivo" or "no"')
        if "vivo" in x: break
    time.sleep(1); print("-> vuelve:",estado(g))
print(avisos(g)); print(round(time.time()-t,1)); r.cerrar(); mosaico("pelea",3,FO)
