"""Fotos de una criatura moviéndose, sin jugar. Uso: mira.py salida Nombre "id@segundos[@ángulo]" …  (id 0 = quieta)"""
import sys, time, base64, math
from ayuda import *
from huesos import _lua
r, g = abre(); sal, nom = sys.argv[1], sys.argv[2]; L = []
print(_lua(g, f'''local SS=game:GetService("ServerStorage") local v=workspace:FindFirstChild("Prueba") if v then v:Destroy() end
local m=SS.Criaturas["{nom}"]:Clone() m.Name="Prueba" m.HumanoidRootPart.Anchored=true m:PivotTo(CFrame.new(0,4000,0)) m.Parent=workspace
local q=workspace.Galeria:FindFirstChild("Fondo") local cf,s=m:GetBoundingBox() local o={{}}
for _,b in m.Cuerpo:GetDescendants() do if b:IsA("Bone") then o[#o+1]=b.Name end end
return string.format("caja %.1f %.1f %.1f huesos %d fondo %s",s.X,s.Y,s.Z,#o,tostring(q~=nil))'''))
s = [float(x) for x in _lua(g, 'local s=workspace.Prueba:GetExtentsSize() return s.X.." "..s.Y.." "..s.Z').split()]; R = max(s) * 1.25
for a in sys.argv[3:]:
    p = a.split("@"); ang = float(p[2]) if len(p) > 2 else 35
    x = _lua(g, f'''local m=workspace.Prueba local an=m.Humanoid.Animator for _,t in an:GetPlayingAnimationTracks() do t:Stop(0) end
if "{p[0]}"~="0" then local A=Instance.new("Animation") A.AnimationId="rbxassetid://{p[0]}" local t=an:LoadAnimation(A) local n=0 while t.Length==0 and n<60 do task.wait(0.05) n+=1 end t.Looped=true t:Play(0) an:StepAnimations({p[1]}) an:StepAnimations(0) end
local o={{}} for _,h in {{"LowerTorso","UpperTorso","RightUpperArm","RightUpperLeg","RightLowerLeg"}} do local b=m.Cuerpo:FindFirstChild(h,true) if b then local x,y,z=b.Transform:ToEulerAnglesXYZ() o[#o+1]=string.format("%s %.0f %.0f %.0f",h,math.deg(x),math.deg(y),math.deg(z)) end end return table.concat(o," | ")''')
    print(a, x)
    t = math.radians(ang); c = [R * math.sin(t), 4000 + s[1] * .15, -R * math.cos(t)]
    x = g.red.rpc("tools/call", {"name": "screen_capture", "arguments": {"capture_id": "c%d" % int(time.time() * 1000), "datamodel_type": "Edit", "camera_position": c, "look_at_position": [0, 4000, 0], "studio_id": g.id}}, 40)
    for e in x.get("result", {}).get("content", []):
        if e.get("type") == "image": n = f"_c{len(L)}"; open(FOTOS + n + ".jpg", "wb").write(base64.b64decode(e["data"])); L.append((n, a))
_lua(g, 'workspace.Prueba:Destroy() return "ok"')
mosaico(sal, min(4, len(L)), L); r.cerrar()
