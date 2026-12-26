"""Las armas: cómo quedan en el suelo, recogerlas, cómo se ven en la mano, sus cuatro golpes con el daño y que vuelvan a la mano tras un poder.
Uso: armas.py [Hacha Lanza Martillo EscudoLuna] [tierra=…]"""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
tierra=next((a[7:] for a in sys.argv if a.startswith("tierra=")),"El Refugio"); Q=[a for a in sys.argv[1:] if "=" not in a] or ["Hacha","Lanza","Martillo","EscudoLuna"]; r,g=juega(); t=time.time(); L=[]; k=[0]
print(a_tierra(g,tierra),quieto(g,"Vecino"))
en_servidor(g,'''local S=game.ServerScriptService.Servidor local H=require(S.Herramientas) local Pe=require(S.Perfiles) local C=require(S.Combatiente) local D=require(S.Dano) local J=game.Players:GetPlayers()[1]
local reg={} for _,e in {"ChildAdded","ChildRemoved"} do workspace[e]:Connect(function(o) if game.ServerStorage.Objetos:FindFirstChild(o.Name) then reg[#reg+1]=string.format("%s %s %.1f",e=="ChildAdded" and "+" or "-",o.Name,os.clock()%1000) workspace:SetAttribute("Suelto",table.concat(reg," ")) end end) end
workspace:GetAttributeChangedSignal("Haz"):Connect(function() reg[#reg+1]="["..workspace:GetAttribute("Haz").."]" local x=workspace:GetAttribute("Haz"):split(":") local v=workspace:FindFirstChild("Vecino") local R=J.Character.HumanoidRootPart
 if x[1]=="suelta" then H.SoltarArma(x[2],(R.CFrame*CFrame.new(0,0,-7)).Position) elseif x[1]=="recoge" then local o=workspace:FindFirstChild(x[2]) if o then local p=o.Position J.Character:PivotTo(CFrame.new(p+p.Unit*.6)*R.CFrame.Rotation) end elseif x[1]=="sana" then v.Humanoid.MaxHealth=1000 v.Humanoid.Health=1000 J.Character.Humanoid.Health=100 for a in J.Character:GetAttributes() do if a:sub(1,6)=="Listo_" then J.Character:SetAttribute(a,0) end end
 elseif x[1]=="rompe" then local y=D.Golpear(C.Obtener(v),C.Obtener(J.Character),{Dano=20,Origen=v.HumanoidRootPart.Position,RompeGuardia=true,Aturdir=.3}) workspace:SetAttribute("Dio",y..":"..x[2]) end end)''')
def haz(x,e=.3): k[0]+=1; g.sv(f'workspace:SetAttribute("Haz","{x}:{k[0]}") return ""'); time.sleep(e)
CAM=lambda f,d,h=1.5: g.cl(f'local s=game:GetService("RunService") pcall(s.UnbindFromRenderStep,s,"cine") s:BindToRenderStep("cine",Enum.RenderPriority.Last.Value,function() local R=game.Players.LocalPlayer.Character.HumanoidRootPart local a=R.Position.Unit local w=R.CFrame.LookVector*{f}+R.CFrame.RightVector*{d} workspace.CurrentCamera.CFrame=CFrame.lookAt(R.Position+w+a*{h},R.Position+a*.4,a) end) return ""')
MANO=lambda: g.cl('local t=game.Players.LocalPlayer.Character:FindFirstChildOfClass("Tool") return t and t.Name or "nada"')
g.cl('game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) return ""')
for i,a in enumerate(Q):
    haz("sana"); junto(g,"Vecino",5.5,lado=0); time.sleep(.3); g.cl(YO+'r.CFrame=r.CFrame*CFrame.Angles(0,math.pi,0) return ""'); time.sleep(.2); CAM(-7,4,3); haz(f"suelta:{a}",.25); foto(g,f"s{i}"); L.append((f"s{i}",a+" en el suelo")); sin_cine(g)
    haz(f"recoge:{a}",1)
    print("==",a,"| barra:",g.cl('local o={} for i=5,10 do local b=game:GetService("CoreGui").RobloxGui.Backpack.Hotbar:FindFirstChild(tostring(i)) local n=b and b:FindFirstChild("ToolName") o[#o+1]=i.."="..(n and n.Text or "") end return table.concat(o," | ")'))
    junto(g,"Vecino",4.5 if a!="Lanza" else 9); g.teclas(('p',"Six Seven Eight Nine".split()[i])); time.sleep(.5); CAM(6,3.5); time.sleep(.15); foto(g,f"m{i}"); L.append((f"m{i}","en la mano: "+MANO()))
    CAM(1.5,9); haz("sana",.1); quieto(g,"Vecino",3)
    g.cl('_G.T={} local v=workspace.Vecino.Humanoid local t0=os.clock() local u=v.Health _G.k=v.HealthChanged:Connect(function(x) _G.T[#_G.T+1]=string.format("%.0f",u-x) u=x end) return ""')
    for f,(ms,mo) in enumerate(((60,.0),(500,.35),(1500,1.35))):
        junto(g,"Vecino",4.5 if a!="Lanza" else 9) if f else None; haz("sana",.05); g.raton(('m',300,150),('d',),('w',ms),('u',)); time.sleep(mo+.02); foto(g,f"g{i}{f}"); L.append((f"g{i}{f}",("golpe 1","golpe 2","golpe 4")[f])); time.sleep(1.7)
    print("   daños (el último es el combo entero):",g.cl('_G.k:Disconnect() local o={} for _,x in _G.T do if tonumber(x)>0 then o[#o+1]=x end end return table.concat(o," ")'))
    haz("sana",.1); quieto(g,"Vecino",4); junto(g,"Vecino",9); g.teclas(('p','One')); time.sleep(1.2); print("   tras un poder tiene en la mano:",MANO())
    g.teclas(('d','F')); time.sleep(.6); haz("rompe",.25); foto(g,f"b{i}"); L.append((f"b{i}","guardia")); print("   guardia contra un golpe que la rompe:",g.sv('return tostring(workspace:GetAttribute("Dio"))')); g.teclas(('u','F')); sin_cine(g); time.sleep(.3)
print("en el suelo:",g.sv('return tostring(workspace:GetAttribute("Suelto"))')); print(avisos(g)); print(round(time.time()-t,1)); r.cerrar(); mosaico("armas",6,L)
