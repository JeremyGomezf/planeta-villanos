"""Lo que se rompe del mapa: pone al jugador frente a cada cosa, la golpea y saca fotos seguidas. Luego la hace volver y mira que quede igual en la pantalla del jugador.
rompe.py Modelo[@Tierra] …    fotos en redondo/fotos/rompe.jpg"""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
t=time.time(); r,g=juega(); FO=[]
MIRA='''local m=_G.cosa local o={} if not m or not m:IsDescendantOf(workspace) then return "no está" end local n,mal=0,0 for _,p in m:GetDescendants() do if p:IsA("BasePart") then n+=1 if p.LocalTransparencyModifier>0 or p.CanQuery~=_G.eran[p] then mal+=1 end end end return n.." partes, "..mal.." mal"'''
for i,a in enumerate(sys.argv[1:]):
    que,_,tierra=a.partition("@")
    x=g.sv(f'''local E=require(game.ReplicatedStorage.Compartido.Esfera) local J=game.Players:GetPlayers()[1] local m
for _,T in workspace.Planeta:GetChildren() do if {'T.Name=="'+tierra+'"' if tierra else 'true'} then for _,x in T:GetChildren() do if x.Name=="{que}" and x:IsA("Model") then local p=x:GetPivot().Position local libre=true for _,o in workspace:GetPartBoundsInRadius(p,16) do if o:IsA("BasePart") and o.CanCollide and not o:IsDescendantOf(x) and not o:IsA("Terrain") then libre=false break end end if libre then m=x break end end end end if m then break end end
if not m then return "no hay" end _G.cosa=m local cf,t=m:GetBoundingBox() local p=m:GetPivot().Position pcall(J.RequestStreamAroundAsync,J,p,8) local a=E.Arriba(p) local lejos=math.min(math.max(t.X,t.Z)/2,6)+4 if m:FindFirstChild("Choque") then lejos=5.5 end
local q=E.Marco(p)*CFrame.new(0,0,lejos) local f=workspace:Raycast(q.Position+a*12,a*-40) local s=f and f.Position or q.Position J.Character:PivotTo(E.Marco(s+a*3.4,p-s)) return string.format("%s en %s, mide %.0f x %.0f x %.0f|%.2f %.2f %.2f",m.Name,m.Parent.Name,t.X,t.Y,t.Z,p.X,p.Y,p.Z)''',40)
    if "|" not in x: print(a,x[:200]); continue
    print(x.split("|")[0],end=": "); px,py,pz=x.split("|")[1].split(); time.sleep(.9)
    print(g.cl(f'''local p=Vector3.new({px},{py},{pz}) _G.cosa=nil for _,m in workspace.Planeta["{tierra or x.split(' en ')[1].split(',')[0]}"]:GetChildren() do if m.Name=="{que}" and (m:GetPivot().Position-p).Magnitude<1 then _G.cosa=m end end '''+YO+f'''local s=game:GetService("RunService") pcall(s.UnbindFromRenderStep,s,"cine") local w=(p-r.Position) w=(w-a*w:Dot(a)).Unit local l=a:Cross(w) local cf,t=_G.cosa:GetBoundingBox() local d=math.clamp(t.Magnitude*1.1,17,46) s:BindToRenderStep("cine",Enum.RenderPriority.Last.Value,function() workspace.CurrentCamera.CFrame=CFrame.lookAt(p+l*d+a*(3+d*.28)-w*d*.25,p+a*math.min(t.Y*.4,9)+w*d*.1,a) end) _G.eran={{}} for _,k in _G.cosa:GetDescendants() do if k:IsA("BasePart") then _G.eran[k]=k.CanQuery end end return "listo"'''),end=" ")
    g.sv('local R=nil local p=_G.cosa:GetPivot().Position workspace:SetAttribute("Rompe",p) workspace:SetAttribute("Desde",game.Players:GetPlayers()[1].Character:GetPivot().Position) return ""')
    en_servidor(g,'local R=require(game.ServerScriptService.Servidor.Rompible) R.Golpear(workspace:GetAttribute("Rompe"),5,workspace:GetAttribute("Desde"))'); T0=time.time()
    for k,cuando in enumerate((.25,.8,1.6)):
        time.sleep(max(0,cuando-(time.time()-T0))); foto(g,f"ro_{i}_{k}"); FO.append((f"ro_{i}_{k}",f"{que} {time.time()-T0:.1f} s"))
    print("| servidor:",g.sv('return tostring(_G.cosa.Parent)'),"| jugador:",g.cl(MIRA),end=" ")
    g.sv('local T=_G.cosa T.Parent=workspace.Planeta:FindFirstChild("'+(tierra or x.split(" en ")[1].split(",")[0])+'") return ""'); time.sleep(.8)
    print("| de vuelta:",g.cl(f'''local p=Vector3.new({px},{py},{pz}) local v=_G.cosa _G.cosa=nil for _,m in workspace.Planeta["{tierra or x.split(' en ')[1].split(',')[0]}"]:GetChildren() do if m.Name=="{que}" and (m:GetPivot().Position-p).Magnitude<1 then _G.cosa=m end end return (_G.cosa==v and "el mismo, " or "otro, ") .. (function() '''+MIRA+''' end)()'''))
print(avisos(g)); print(round(time.time()-t,1)); r.cerrar(); mosaico("rompe",3,FO)
