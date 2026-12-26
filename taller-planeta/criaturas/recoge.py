"""Recoge los modelos que ya salieron, les pone su nombre, los guarda en workspace.Galeria y baja su malla.
Uso: recoge.py pedidos1.json [segundos de espera]"""
import json, sys, time, os
from uno import *
import mallas
from huesos import _lua
ruta = os.path.join(mallas.AQUI, sys.argv[1]); seg = float(sys.argv[2]) if len(sys.argv) > 2 else 0
L = json.load(open(ruta, encoding="utf-8")); r, w = abrir(1); g = w["E"]; fin = time.time() + seg
def estado(d):
    x = r.rpc("tools/call", {"name": "wait_job_finished", "arguments": {"jobId": d["jobId"], "timeout": 1, "studio_id": g.id}}, 30)
    return x["result"]["content"][0]["text"] if "result" in x else str(x)
while True:
    for d in L:
        if d.get("jobId") and not d.get("listo") and not d.get("falla"):
            t = estado(d)
            if '"Completed"' in t: d["listo"] = True
            elif '"Failed"' in t: d["falla"] = t[:260]
    if all(d.get("listo") or d.get("falla") or not d.get("jobId") for d in L) or time.time() > fin: break
    time.sleep(3)
for d in L:
    if d.get("listo") and not d.get("mesh"):
        t = d["args"]["textPrompt"]
        x = _lua(g, f'''local f=workspace:FindFirstChild("Galeria") or Instance.new("Folder",workspace) f.Name="Galeria" local t=[==[{t}]==] local m
for _,x in workspace:GetChildren() do if x:IsA("Model") and #x.Name>20 and (x.Name==t or t:sub(1,#x.Name)==x.Name) then m=x end end if not m then return "no" end
m.Name="{d["n"]}" m.Parent=f local L={{}} for _,p in m:GetDescendants() do if p:IsA("MeshPart") then L[#L+1]=p end end
return #L.." "..L[1].MeshId.." "..L[1].TextureID.." "..tostring(L[1].Size)''')
        if x == "no": print("no encuentro", d["n"]); continue
        p = x.split(" ", 3); d["piezas"], d["mesh"], d["textura"] = int(p[0]), p[1], p[2]
        V, F = mallas.baja(g, d["n"], d["mesh"], d["textura"]); print(d["n"], len(V), "v", len(F), "c", x)
json.dump(L, open(ruta, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("faltan", [d["n"] for d in L if not d.get("mesh") and not d.get("falla")], "fallaron", [(d["n"], d["falla"][-150:]) for d in L if d.get("falla")]); r.cerrar()
