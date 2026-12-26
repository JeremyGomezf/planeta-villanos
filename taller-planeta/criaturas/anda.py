"""Ve caminar a las criaturas en el editor, sin jugar: las hace avanzar a esa velocidad con el código de src/Cliente y las fotografía de lado
en varios momentos, con un palito en el suelo cada 2 studs para ver si patinan.
Uso: anda.py salida velocidad cuadros Nombre[:escala[:pose@segundos]] …      pose: la de src/Cliente/Poses en ese momento"""
import sys, time, base64, json
from ayuda import *
from huesos import _lua
import subir
r, g = abre(); sal, vel, N = sys.argv[1], float(sys.argv[2]), int(sys.argv[3]); D = []
for a in sys.argv[4:]:
    q = a.split(":"); po = (q[2] if len(q) > 2 else "").partition("@"); D.append(dict(n=q[0], e=float(q[1]) if len(q) > 1 and q[1] else 1, p=po[0], t=float(po[2] or 0)))
import io, contextlib
b = io.StringIO()
with contextlib.redirect_stdout(b): subir.subir(g, {"Criaturas", "Poses", "PosesDeEnemigos"})
print("\n".join(l for l in b.getvalue().splitlines() if l.startswith("MAL")), end="")
x = _lua(g, f'''local L=game:GetService("HttpService"):JSONDecode([==[{json.dumps(D)}]==]) local SS=game:GetService("ServerStorage") local f=workspace:FindFirstChild("Fila") if f then f:Destroy() end f=Instance.new("Folder") f.Name="Fila" f.Parent=workspace
local v=SS:FindFirstChild("AndaModulos") if v then v:Destroy() end v=Instance.new("Folder") v.Name="AndaModulos" v.Parent=SS for _,n in {{"Criaturas","Poses","PosesDeEnemigos"}} do local m=game.StarterPlayer.StarterPlayerScripts.Cliente:FindFirstChild(n) if m then m:Clone().Parent=v end end
_G.anda=nil local C=require(v.Criaturas) local P=v:FindFirstChild("Poses") and require(v.Poses)
workspace.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(0,4005,-60),Vector3.new(0,4003,0))
local M={{}} local total,alto=0,0 for i,d in L do local m=SS.Criaturas[d.n]:Clone() m:SetAttribute("Criatura",d.n) m.HumanoidRootPart.Anchored=true local h=m.Humanoid.HipHeight m:ScaleTo(d.e) m.Humanoid.HipHeight=h*d.e m.Parent=f local z=m.Cuerpo.Size M[i]={{m=m,l=math.max(z.Z,z.X*.8,3)+1.2,d=d}} total+=M[i].l alto=math.max(alto,z.Y) end
local x=-total/2 for _,k in M do x+=k.l/2 k.x=x x+=k.l/2 C.Seguir(k.m) end
for i=-60,60 do local p=Instance.new("Part") p.Size=Vector3.new(.12,.7,.12) p.Anchored=true p.Color=i%5==0 and Color3.new(1,.2,.1) or Color3.new(.1,.1,.1) p.CFrame=CFrame.new(i*2,4000.35,-(1)) p.Parent=f p.Name="Palo" end
local q=Instance.new("Part") q.Anchored=true q.Size=Vector3.new(400,1,60) q.CFrame=CFrame.new(0,3999.5,25) q.Color=Color3.fromRGB(150,146,138) q.Material=Enum.Material.SmoothPlastic q.Parent=f
local rec=0 local function poner() for _,k in M do local h=k.m.Humanoid.HipHeight+k.m.HumanoidRootPart.Size.Y/2 k.m:PivotTo(CFrame.lookAlong(Vector3.new(k.x+rec,4000+h,0),Vector3.new(1,0,0))) end end poner()
_G.anda=function(seg) local n=math.max(math.floor(seg*60+.5),0) for i=1,n do rec+={vel}/60 poner() if P and P.Paso then P.Paso(1/60) else C.Paso(1/60) end end return rec end _G.poses=P _G.fila=M
local I=table.create(9) for _,k in M do I[#I+1]=k.m.Cuerpo end game:GetService("ContentProvider"):PreloadAsync(I) _G.anda(.8)
for _,k in M do if P and k.d.p~="" then P.Reproducir(k.m,k.d.p) end end
return total.." "..alto''', 40)
print(x); total, alto = map(float, x.split()); L = []
for i in range(N):
    rec = float(_lua(g, f'return tostring(_G.anda({.0001 if i == 0 else float(os.environ.get("CADA", .1))}))')); R = max(total * .5, alto * 1.0, 6)
    x = g.red.rpc("tools/call", {"name": "screen_capture", "arguments": {"capture_id": "f%d" % int(time.time() * 1000), "datamodel_type": "Edit", "camera_position": [rec, 4000 + alto * .5, -R], "look_at_position": [rec, 4000 + alto * .45, 0], "studio_id": g.id}}, 40)
    for e in x.get("result", {}).get("content", []):
        if e.get("type") == "image": n = f"_f{len(L)}"; open(FOTOS + n + ".jpg", "wb").write(base64.b64decode(e["data"])); L.append((n, f"{i}"))
_lua(g, 'workspace.Fila:Destroy() game.ServerStorage.AndaModulos:Destroy() _G.anda=nil _G.poses=nil _G.fila=nil return "ok"')
from PIL import Image
I = [Image.open(FOTOS + n + ".jpg").convert("RGB") for n, _ in L]; w, h = I[0].size; f = min(1, alto * 1.25 / total * w / h); c = int(h * f / 2) if f < 1 else h // 2
c = min(h // 2, max(60, c)); col = int(os.environ.get("COL", 1)); I = [i.crop((0, h // 2 - c, w, h // 2 + c)) for i in I]
if col > 1: I = [i.resize((w // col, 2 * c // col)) for i in I]
w, h = I[0].size; M = Image.new("RGB", (w * col, h * ((len(I) + col - 1) // col)))
for k, i in enumerate(I): M.paste(i, (w * (k % col), h * (k // col)))
M.save(FOTOS + sal + ".jpg", quality=88); [os.remove(FOTOS + n + ".jpg") for n, _ in L]; print("fotos en", FOTOS + sal + ".jpg", M.size); r.cerrar()
