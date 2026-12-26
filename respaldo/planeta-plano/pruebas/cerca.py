"""Fotos en modo de edición del lugar real, alrededor de un punto: cerca.py salida columnas "nombre:x,z:rumbo:lejos:alto" …"""
import sys,base64; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]; L=[]; sal,col=sys.argv[1:3]
for k,a in enumerate(sys.argv[3:]):
    n,p,ru,le,al=a.split(":"); x,z=p.split(",")
    g.lua(f'''local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={{workspace.Terrain}} local h=workspace:Raycast(Vector3.new({x},420,{z}),Vector3.new(0,-600,0),rp) local y=h and math.max(h.Position.Y,0) or 0 local a=math.rad({ru}) local c=Vector3.new({x},y+6,{z}) workspace.CurrentCamera.CFrame=CFrame.lookAt(c+Vector3.new(math.sin(a)*{le},{al},-math.cos(a)*{le}),c) task.wait(.9) return "ok"''',"Edit")
    x=r.rpc("tools/call",{"name":"screen_capture","arguments":{"capture_id":f"c{k}{int(time.time()*10)}","datamodel_type":"Edit","studio_id":g.id}},30)
    for d in x.get("result",{}).get("content",[]):
        if d.get("type")=="image": f=f"ensayo/x_{sal}_{k}.jpg"; open(f,"wb").write(base64.b64decode(d["data"])); L.append(f"{f} {n}")
open(f"ensayo/l_{sal}.txt","w").write("\n".join(L)); r.cerrar(); os.system(f"py -3.14 mosaico.py ensayo/{sal}.jpg {col} ensayo/l_{sal}.txt")
