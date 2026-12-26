"""Pasa las mallas de las criaturas entre Studio y Python: posiciones, caras y, de vuelta, huesos y pesos."""
import base64, json, os, sys
import numpy as np
from compression import zstd
AQUI = os.path.dirname(os.path.abspath(__file__))
MALLAS = os.path.join(AQUI, "mallas")

def lee_buffer(t):
    d = json.loads(t)
    d = d["b"] if "b" in d else d
    return zstd.decompress(base64.b64decode(d["zbase64"])) if "zbase64" in d else base64.b64decode(d["base64"])

ABRE = '''local A=game:GetService("AssetService") local H=game:GetService("HttpService")
_G.Editables=_G.Editables or {} local id="%s" local e=_G.Editables[id]
if not e then e=A:CreateEditableMeshAsync(Content.fromUri(id)) _G.Editables[id]=e end
'''

def baja(g, nombre, mesh, textura):
    """Lee la malla y la guarda en mallas/<nombre>.npz. Los vértices quedan en el orden de GetVertices."""
    def lua(c): return g.lua(ABRE % mesh + c)
    n = lua('local V,F=e:GetVertices(),e:GetFaces() return #V.." "..#F').split()
    nv, nf = int(n[0]), int(n[1])
    P, F = b"", b""
    for a in range(0, nv, 5000):
        P += lee_buffer(lua(f'''local V=e:GetVertices() local k=math.min({a}+5000,#V)-{a} local b=buffer.create(k*12)
for i=1,k do local p=e:GetPosition(V[{a}+i]) buffer.writef32(b,(i-1)*12,p.X) buffer.writef32(b,(i-1)*12+4,p.Y) buffer.writef32(b,(i-1)*12+8,p.Z) end
return H:JSONEncode({{b=b}})'''))
    for a in range(0, nf, 5000):
        F += lee_buffer(lua(f'''local V,F=e:GetVertices(),e:GetFaces() local de={{}} for i,v in V do de[v]=i-1 end
local k=math.min({a}+5000,#F)-{a} local b=buffer.create(k*12)
for i=1,k do local t=e:GetFaceVertices(F[{a}+i]) for j=1,3 do buffer.writeu32(b,(i-1)*12+(j-1)*4,de[t[j]]) end end
return H:JSONEncode({{b=b}})'''))
    V = np.frombuffer(P, "<f4").reshape(-1, 3); C = np.frombuffer(F, "<u4").reshape(-1, 3)
    os.makedirs(MALLAS, exist_ok=True)
    np.savez_compressed(os.path.join(MALLAS, nombre + ".npz"), V=V, F=C, mesh=mesh, textura=textura)
    return V, C

def lee(nombre):
    d = np.load(os.path.join(MALLAS, nombre + ".npz"))
    return d["V"].astype(float), d["F"].astype(int), str(d["mesh"]), str(d["textura"])

if __name__ == "__main__":
    from uno import *
    r, w = abrir(1); g = w["E"]
    for n in sys.argv[1:]:
        x = g.lua(f'local m=workspace.Galeria["{n}"] local p=m:FindFirstChildWhichIsA("MeshPart",true) return p.MeshId.." "..p.TextureID').split()
        V, F = baja(g, n, x[0], x[1] if len(x) > 1 else "")
        print(n, len(V), "vértices", len(F), "caras", V.min(0).round(2), V.max(0).round(2))
    r.cerrar()
