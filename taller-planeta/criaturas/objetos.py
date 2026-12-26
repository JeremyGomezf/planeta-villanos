"""Fotografía en el editor varias mallas de workspace.Galeria, sin nada más. Uso: objetos.py salida Nombre[:largo mayor] …"""
import sys, time, base64, math
from ayuda import *
from huesos import _lua
r, g = abre(); sal = sys.argv[1]; D = [(a.split(":")[0], float(a.split(":")[1]) if ":" in a else 5) for a in sys.argv[2:]]
lista = "{" + ",".join('{n="%s",l=%g}' % d for d in D) + "}"
print(_lua(g, f'''local f=workspace:FindFirstChild("Fila") if f then f:Destroy() end f=Instance.new("Folder") f.Name="Fila" f.Parent=workspace local I=table.create(9) local x=0
for i,d in {lista} do local p=workspace.Galeria[d.n]:FindFirstChildWhichIsA("MeshPart",true):Clone() p.Size*=d.l/math.max(p.Size.X,p.Size.Y,p.Size.Z) p.Anchored=true p.CFrame=CFrame.new(i*8,4000+p.Size.Y/2,0) p.Parent=f I[#I+1]=p end
local q=Instance.new("Part") q.Anchored=true q.Size=Vector3.new(400,1,60) q.CFrame=CFrame.new(0,3999.5,25) q.Color=Color3.fromRGB(150,146,138) q.Parent=f game:GetService("ContentProvider"):PreloadAsync(I) task.wait(.5) return #I'''))
L = []; n = len(D); med = (n + 1) * 4
for i, (a, b) in enumerate(((0, .35), (35, .5), (180, .35))):
    t = math.radians(a); R = max(n * 5.2, 9)
    x = g.red.rpc("tools/call", {"name": "screen_capture", "arguments": {"capture_id": "o%d" % int(time.time() * 1000), "datamodel_type": "Edit", "camera_position": [med + R * math.sin(t), 4000 + R * b, -R * math.cos(t)], "look_at_position": [med, 4002, 0], "studio_id": g.id}}, 40)
    for e in x.get("result", {}).get("content", []):
        if e.get("type") == "image": open(FOTOS + f"_o{i}.jpg", "wb").write(base64.b64decode(e["data"])); L.append((f"_o{i}", str(a)))
_lua(g, 'workspace.Fila:Destroy() return "ok"'); mosaico(sal, 1, L); r.cerrar()
