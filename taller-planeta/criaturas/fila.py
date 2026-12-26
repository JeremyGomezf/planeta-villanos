"""Varias criaturas en fila, en una sola foto por vista. Uso: fila.py salida ángulo[,ángulo] "Nombre[:animación@segundos]" …   (se ven de izquierda a derecha)"""
import sys, time, base64, math, json
from ayuda import *
from huesos import _lua
r, g = abre(); sal, ANG = sys.argv[1], [float(a) for a in sys.argv[2].split(",")]
D = []
for a in sys.argv[3:]:
    n, _, q = a.partition(":"); i, _, t = q.partition("@"); D.append({"n": n, "a": i or "0", "t": float(t or 0)})
x = _lua(g, f'''local L=game:GetService("HttpService"):JSONDecode([==[{json.dumps(D)}]==]) local SS=game:GetService("ServerStorage") local f=workspace:FindFirstChild("Fila") if f then f:Destroy() end f=Instance.new("Folder") f.Name="Fila" f.Parent=workspace
local q=Instance.new("Part") q.Shape=Enum.PartType.Ball q.Size=Vector3.one*900 q.Color=Color3.fromRGB(120,124,130) q.Material=Enum.Material.SmoothPlastic q.Anchored=true q.CFrame=CFrame.new(0,3200,0) q.Parent=f q.Transparency=1
local x,alto=0,0 local M={{}} for i,d in L do local m=SS.Criaturas[d.n]:Clone() m.HumanoidRootPart.Anchored=true local s=m.Cuerpo.Size local esc=6/s.Y m:ScaleTo(esc) s=m.Cuerpo.Size m.Parent=f M[i]={{m,s,d}} end
local total=0 for _,k in M do total+=math.max(k[2].X,3)+1 end x=total/2 for _,k in M do local an=math.max(k[2].X,3)+1 x-=an/2 local m=k[1] local h=m.Humanoid.HipHeight+m.HumanoidRootPart.Size.Y/2 m:PivotTo(CFrame.new(x,4000+h,0)) x-=an/2 end
for _,k in M do local d=k[3] if d.a~="0" then local an=k[1].Humanoid.Animator local A=Instance.new("Animation") A.AnimationId="rbxassetid://"..d.a local t=an:LoadAnimation(A) local n=0 while t.Length==0 and n<60 do task.wait(.05) n+=1 end t.Looped=true t:Play(0) an:StepAnimations(d.t) an:StepAnimations(0) end end
local I=table.create(9) for _,k in M do I[#I+1]=k[1].Cuerpo end game:GetService("ContentProvider"):PreloadAsync(I) task.wait(.6) return tostring(total)''')
an = float(x); L = []
for a in ANG:
    t = math.radians(a); R = max(an * .56, 7)
    x = g.red.rpc("tools/call", {"name": "screen_capture", "arguments": {"capture_id": "f%d" % int(time.time() * 1000), "datamodel_type": "Edit", "camera_position": [R * math.sin(t), 4004, -R * math.cos(t)], "look_at_position": [0, 4002.8, 0], "studio_id": g.id}}, 40)
    for e in x.get("result", {}).get("content", []):
        if e.get("type") == "image": n = f"_f{len(L)}"; open(FOTOS + n + ".jpg", "wb").write(base64.b64decode(e["data"])); L.append((n, " ".join(d["n"] for d in D) + f" {a:.0f}"))
_lua(g, 'workspace.Fila:Destroy() return "ok"')
mosaico(sal, 1, L); r.cerrar()
