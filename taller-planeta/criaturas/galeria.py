"""Fotos de los modelos de workspace.Galeria, uno por fila. Uso: galeria.py salida columnas ángulo[,ángulo] Nombre …"""
import sys, time, base64, math
from ayuda import *
from huesos import _lua
r, g = abre(); sal, col, ANG, N = sys.argv[1], int(sys.argv[2]), [float(a) for a in sys.argv[3].split(",")], sys.argv[4:]
_lua(g, '''local f=workspace.Galeria local q=f:FindFirstChild("Fondo") if not q then q=Instance.new("Part") q.Name="Fondo" q.Shape=Enum.PartType.Ball q.Size=Vector3.one*400 q.Color=Color3.fromRGB(120,124,130) q.Material=Enum.Material.SmoothPlastic q.Anchored=true q.Parent=f end q.Position=Vector3.new(0,3200,0)
for i,m in f:GetChildren() do if m:IsA("Model") then for _,p in m:GetDescendants() do if p:IsA("BasePart") then p.Anchored=true end end m:PivotTo(CFrame.new(i*80,-3000,0)) end end return "ok"''')
L = []
for n in N:
    d = _lua(g, f'''local m=workspace.Galeria:FindFirstChild("{n}") if not m then return "" end local cf,s=m:GetBoundingBox() m:PivotTo(CFrame.new(0,4000,0)*cf:Inverse()*m:GetPivot()) return string.format("%.2f %.2f %.2f",s.X,s.Y,s.Z)''')
    if not d: print("sin", n); continue
    s = [float(x) for x in d.split()]; R = max(s) * .98
    for a in ANG:
        t = math.radians(a)
        x = g.red.rpc("tools/call", {"name": "screen_capture", "arguments": {"capture_id": "g%d" % int(time.time() * 1000), "datamodel_type": "Edit", "camera_position": [R * math.sin(t), 4000 + s[1] * .12, -R * math.cos(t)], "look_at_position": [0, 4000, 0], "studio_id": g.id}}, 40)
        for e in x.get("result", {}).get("content", []):
            if e.get("type") == "image": q = f"_g{len(L)}"; open(FOTOS + q + ".jpg", "wb").write(base64.b64decode(e["data"])); L.append((q, f"{n} {a:.0f}"))
    _lua(g, f'workspace.Galeria["{n}"]:PivotTo(CFrame.new(0,-3000-{len(L)}*50,0)) return "ok"')
from PIL import Image
for q, _ in L:  # solo el centro, que es donde está el modelo
    im = Image.open(FOTOS + q + ".jpg"); w, h = im.size; im.crop((int(w * .28), 0, int(w * .72), h)).save(FOTOS + q + ".jpg", quality=90)
mosaico(sal, col, L); r.cerrar()
