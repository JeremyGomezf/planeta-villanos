"""Da la vuelta al planeta sin soltar la W, con el paso acelerado solo en esa partida. vuelta.py RUMBO, en grados: 9 pasa junto a los dos polos."""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
RUMBO=float(sys.argv[1]) if len(sys.argv)>1 else 9
r,g=juega(); t=time.time()
# el paso acelerado, solo en esta partida: un guion de verdad comparte los ajustes con el juego
print(g.cl('local s=Instance.new("LocalScript") s.Name="PruebaR" s.Source=[==[local A=require(game.ReplicatedStorage.Compartido.Ajustes) A.Velocidad.Correr=170 A.Velocidad.Caminar=170 A.Salto=60 script:Destroy()]==] s.Parent=game.Players.LocalPlayer.PlayerScripts task.wait(.5) return "paso "..game.Players.LocalPlayer.Character.Humanoid.WalkSpeed'))
print(g.cl(YO+f'''local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local d=E.Arriba(P.LLEGADA) local m=E.Marco(P.LLEGADA) local tg=(m*CFrame.Angles(0,math.rad({RUMBO}),0)).LookVector
local w=60/1560 local u=d*math.cos(w)+tg*math.sin(w) local f2=-d*math.sin(w)+tg*math.cos(w) local q=RaycastParams.new() q.FilterDescendantsInstances={{c}} local f=workspace:Raycast(u*1900,u*-360,q) r.CFrame=E.Marco(f.Position+u*30,f2) task.wait() r.CFrame=E.Marco(f.Position+u*4,f2) workspace.CurrentCamera.CFrame=CFrame.lookAlong(r.Position-f2*12+u*5,(f2-u*.03).Unit,u)
_G.ini=r.Position _G.pi={{}} _G.err=0 _G.malcam=0 _G.lejos=0 local t0=os.clock() local ant=workspace.CurrentCamera.CFrame local quieto=0 local freno=0 _G.alza=0 local vino=false
game:GetService("RunService"):BindToRenderStep("Vigia",Enum.RenderPriority.Last.Value+50,function(dt) local cf=workspace.CurrentCamera.CFrame local g=math.deg(math.acos(math.clamp(cf.LookVector:Dot(ant.LookVector),-1,1))) if g>6 then _G.malcam+=1 end ant=cf local a=r.Position.Unit local lad=math.abs(math.deg(math.asin(math.clamp(cf.RightVector:Dot(cf.Position.Unit),-1,1)))) _G.lad=math.max(_G.lad or 0,lad) end)
task.spawn(function() local k=0 local pa=r.Position local rec=0 while os.clock()-t0<150 do local a=r.Position.Unit rec+=(r.Position-pa).Magnitude pa=r.Position local v=r.AssemblyLinearVelocity local plano=(v-a*v:Dot(a)).Magnitude quieto=if plano<20 then quieto+.1 else 0 if quieto>.35 then h.Jump=true quieto=0 _G.err+=1 end freno=if plano<20 then freno+1 else 0 if freno>20 then freno=0 _G.alza+=1 r.CFrame+=a*130 end k+=1 if k%20==0 then local T=P.En(r.Position) table.insert(_G.pi,string.format("%.0fs lat %.0f lon %.0f h%.0f v%.0f %s cam %.1f° | %s",os.clock()-t0,math.deg(math.asin(a.Y)),math.deg(math.atan2(-a.Z,a.X)),r.Position.Magnitude-1560,plano,h:GetState().Name:sub(1,4),_G.lad,T.Nombre)) _G.lad=0 end
 local falta=(r.Position-_G.ini).Magnitude if falta>1500 then vino=true end if vino and falta<140 and not _G.fin then _G.fin=string.format("DE VUELTA a %.0f studs del inicio, %.1f s, recorrido %.0f, saltos %d, paredes que hubo que pasar por arriba %d, tirones de cámara %d",falta,os.clock()-t0,rec,_G.err,_G.alza,_G.malcam) end task.wait(.1) end end) return "listo"'''))
g.teclas(('d','W')); FO=[]
for k in range(66):
    time.sleep(2); f=g.cl('return tostring(_G.fin)',8)
    if k%4==1 and len(FO)<9: n=f"v{len(FO)}"; foto(g,n); FO.append((n,g.cl('return _G.pi[#_G.pi]',8)[:60]))
    if "DE VUELTA" in f: break
g.teclas(('u','W')); print(f); print(g.cl('return table.concat(_G.pi,"\\n")')); print(avisos(g)); print(round(time.time()-t,1)); r.cerrar(); mosaico("vuelta",3,FO)
