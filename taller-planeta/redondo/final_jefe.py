"""La pelea final de verdad: tira de la aguja sin haber vencido a todos, luego con todos vencidos, y pelea con El Remendón hasta que cae.
Dice qué avisa el chat, cuándo pide ayuda y a quién trae, cuándo se enfurece, qué deja y si la aguja vuelve. Uso: final_jefe.py [segundos=45] [solo=1]
solo=1: además se va de la cima para ver si espera y si se retira (tarda 70 s más). Si lo tiran de la cima, vuelve arriba."""
import sys; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
P={a.split("=",1)[0]:a.split("=",1)[1] for a in sys.argv[1:]}; seg=float(P.get("segundos","45")); r,g=juega(); t=time.time(); L=[]
g.cl('_G.chat={} game:GetService("TextChatService").MessageReceived:Connect(function(m) table.insert(_G.chat,m.Text) end) return ""')
def chat(): return g.cl('local t=table.concat(_G.chat," | ") table.clear(_G.chat) return t')
en_servidor(g,'''local S=game.ServerScriptService.Servidor local K=game.ReplicatedStorage.Compartido local E=require(K.Esfera) local Z=require(K.Zonas) local PL=require(K.Planeta) local C=require(S.Combatiente) local En=require(S.Enemigos) local D=require(S.Dano) local T=require(S.Territorios) local Pf=require(S.Perfiles) local J=game.Players:GetPlayers()[1] local d=T["El Núcleo"].Regentes[1]
local q=PL.Punto("El Núcleo",d[1],d[2]) pcall(J.RequestStreamAroundAsync,J,q,8) local s=Z.Suelo(q+E.Arriba(q)*230,340) local function ponme(x,z,y) local w=(E.Marco(s)*CFrame.new(x,0,z)).Position local p=Z.Suelo(w+E.Arriba(w)*20,60) or w J.Character:PivotTo(E.Marco(p+E.Arriba(p)*(y or 3.2),s-p)) end
workspace:GetAttributeChangedSignal("Haz"):Connect(function() local x=workspace:GetAttribute("Haz"):split(":") local r="hecho" local h=J.Character.Humanoid h.MaxHealth=1e6 h.Health=1e6
if x[1]=="ponme" then ponme(tonumber(x[2]),tonumber(x[3])) elseif x[1]=="lejos" then local w=PL.Punto("El Núcleo",190,-140) local p=Z.Suelo(w+E.Arriba(w)*100,200) J.Character:PivotTo(E.Marco(p+E.Arriba(p)*3.2))
elseif x[1]=="todos" then for _,te in T do for _,z in te.Regentes or {} do if z[3]~="Remendon" then Pf.De(J).Vencidos[z[3]]=true end end end
elseif x[1]=="sube" then if (J.Character:GetPivot().Position-s).Magnitude>58 then ponme(0,30) r="cayó" end elseif x[1]=="mira" then local o={} for _,m in workspace:GetChildren() do local c=C.Obtener(m) if c and not c.Jugador and (c.Raiz.Position-s).Magnitude<120 then o[#o+1]=string.format("%s %d/%d a %d",m.Name,c.Humanoide.Health,c.Humanoide.MaxHealth,(c.Raiz.Position-s).Magnitude) end end r=(workspace:FindFirstChild("Aguja") and "aguja clavada; " or "sin aguja; ")..table.concat(o,", ")
elseif x[1]=="pega" then local yo=C.Obtener(J.Character) for _,m in workspace:GetChildren() do local c=C.Obtener(m) if c and m.Name=="El Remendón" and C.Vivo(c) then D.Golpear(yo,c,{Dano=c.Humanoide.MaxHealth*tonumber(x[2]),Origen=c.Raiz.Position+c.Raiz.CFrame.LookVector*4,RompeGuardia=true}) end end
elseif x[1]=="perfil" then local p=Pf.De(J) local a,b,c2={},{},{} for k in p.Armas do a[#a+1]=k end for k in p.Poderes do b[#b+1]=k end for k in p.Vencidos do c2[#c2+1]=k end r="armas "..table.concat(a,",").." / poderes "..table.concat(b,",").." / vencidos "..#c2 end
workspace:SetAttribute("Dio",r..":"..x[#x]) end) task.wait(300)''')
k=[0]
def haz(x,e=20):
    k[0]+=1; g.sv(f'workspace:SetAttribute("Haz","{x}:{k[0]}") return ""'); t0=time.time()
    while time.time()-t0<e:
        d=g.sv('return tostring(workspace:GetAttribute("Dio"))')
        if d.endswith(f":{k[0]}"): return d[:-len(str(k[0]))-1]
        time.sleep(.12)
    return "SIN RESPUESTA"
def tira(): g.teclas(('d','E'),('w',1900),('u','E')); time.sleep(.7)
haz("ponme:0:9"); time.sleep(1.5); print("al llegar:",haz("mira")); foto(g,"fj0"); L.append(("fj0","la aguja")); tira(); print("tira sin haber vencido a nadie:",chat(),"|",haz("mira"))
haz("todos"); tira(); print("tira con todos vencidos:",chat()); time.sleep(1.4); foto(g,"fj1"); L.append(("fj1","llega")); print("  ",haz("mira"))
haz("ponme:0:30"); t1=time.time(); vistos=set(); n=0
while time.time()-t1<seg:
    if haz("sube")=="cayó": print(f"  {time.time()-t1:.0f} s: lo tiró de la cima")
    haz("pega:0.028"); x=haz("mira"); jef=[a for a in x.split("; ")[-1].split(", ") if "Remendón" in a and " 0/" not in a]; otros={a.split(" ")[0]+" "+a.split(" ")[1] if a[0].isupper() else a for a in x.split("; ")[-1].split(", ") if "Remendón" not in a and a}
    for o in {a.rsplit(" ",3)[0] for a in x.split("; ")[-1].split(", ") if a and "Remendón" not in a}-vistos: vistos.add(o); print(f"  {time.time()-t1:.0f} s, con {jef[0] if jef else '?'}: llega {o}")
    if n%7==3 and len(L)<11: foto(g,f"fj{len(L)}"); L.append((f"fj{len(L)}",f"{time.time()-t1:.0f} s"))
    n+=1
    if not jef: break
    time.sleep(.35)
while time.time()-t1<seg+30 and "Remendón" in x and " 0/1" not in x: haz("pega:0.08"); x=haz("mira"); time.sleep(.3)
print("cayó a los",round(time.time()-t1),"s:",x[:90],"|",chat()); time.sleep(4); foto(g,"fj_z"); L.append(("fj_z","al caer")); print("  ",haz("perfil")); t2=time.time()
while time.time()-t2<40:
    x=haz("mira")
    if "clavada" in x: break
    time.sleep(1)
print("la aguja vuelve tras",round(time.time()-t2+4),"s:",x[:60])
if "solo" in P:
    haz("ponme:0:9"); time.sleep(.6); tira(); time.sleep(3); print("otra vez:",haz("mira")[:80]); haz("lejos"); t3=time.time()
    while time.time()-t3<85:
        x=haz("mira")
        if "clavada" in x: break
        time.sleep(3)
    print("lo dejan solo: se retira a los",round(time.time()-t3),"s;",x[:80])
print(avisos(g)); print(round(time.time()-t,1)); r.cerrar(); mosaico("final_jefe",3,L)
