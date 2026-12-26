"""Nada hasta pasar el borde este y el norte; registra el cruce y toma fotos antes y después."""
import sys,base64; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]; L=[]
def lua(c,donde,seg=30):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":donde,"studio_id":g.id}},seg); return x["result"]["content"][0]["text"].strip() if "result" in x else "ERROR "+str(x)[:300]
def foto(n):
    x=r.rpc("tools/call",{"name":"screen_capture","arguments":{"capture_id":n+str(int(time.time()*10)),"datamodel_type":"Client","studio_id":g.id}},30)
    for d in x.get("result",{}).get("content",[]):
        if d.get("type")=="image": open(f"ensayo/b_{n}.jpg","wb").write(base64.b64decode(d["data"])); L.append(f"ensayo/b_{n}.jpg {n}")
def cruza(n,x,z,dx,dz):
    print(lua(f'''local J=game.Players:GetPlayers()[1] local p=Vector3.new({x},2,{z}) pcall(J.RequestStreamAroundAsync,J,p,5) J.Character:PivotTo(CFrame.lookAlong(p,Vector3.new({dx},0,{dz}))) task.wait(1.2) return "listo"''',"Server"))
    lua(f'''local c=game.Players.LocalPlayer.Character local R=c.HumanoidRootPart workspace.CurrentCamera.CFrame=CFrame.lookAlong(R.Position-Vector3.new({dx},-.3,{dz})*14,Vector3.new({dx},-.2,{dz})) _G.p={{}}
 task.spawn(function() local t=os.clock() local u=R.Position while os.clock()-t<9 do local q=R.Position if (q-u).Magnitude>40 or os.clock()-t<.05 then table.insert(_G.p,string.format("%.1fs (%.0f %.1f %.0f)->(%.0f %.1f %.0f)",os.clock()-t,u.X,u.Y,u.Z,q.X,q.Y,q.Z)) end u=q task.wait() end end) return "nadando"''',"Client")
    h=threading.Thread(target=lambda: g.teclas(("d","W"),("w",4600),("u","W"))); h.start(); time.sleep(.5); foto(n+"_antes"); time.sleep(1.4); foto(n+"_justo"); time.sleep(1.6); foto(n+"_despues"); h.join(); time.sleep(.5)
    print(n,lua('''local R=game.Players.LocalPlayer.Character.HumanoidRootPart local h=R.Parent.Humanoid return table.concat(_G.p," ; ").." | ahora "..tostring(R.Position).." "..h:GetState().Name.." vida "..h.Health.." pausa "..tostring(game.Players.LocalPlayer.GameplayPaused).." aire "..string.format("%.2f",game.Lighting.Atmosphere.Density)''',"Client"),flush=True)
cruza("este",2590,300,1,0); cruza("norte",-200,-2590,0,-1)
open("ensayo/l_b.txt","w").write("\n".join(L)); r.cerrar(); os.system("py -3.14 mosaico.py ensayo/b.jpg 3 ensayo/l_b.txt")
