"""Vuelve a crear las mallas que no son criaturas, a partir de sus números en pedidos*.json: lo que usan los efectos, en
ReplicatedStorage.Mallas, y lo que se lleva en la mano, en ServerStorage.Objetos."""
import glob, json, os
from uno import *
from huesos import _lua
AQUI = os.path.dirname(os.path.abspath(__file__))
MALLAS = {"Roca": 6, "Tronco": 12, "Cristales": 6, "Mano": 4}                  # nombre: lo que mide de largo, en studs
OBJETOS = {"Hacha": 3.6, "Martillo": 5.2, "EscudoLuna": 3.2, "Lanza": 7.6, "Conquistadores": 10, "Renegados": 9, "Asta": 6, "Aguja": 4.5}
if __name__ == "__main__":
    D = {d["n"]: d for f in glob.glob(AQUI + "/pedidos*.json") for d in json.load(open(f, encoding="utf-8")) if d.get("mesh")}
    r, w = abrir(1); g = w["E"]
    for lugar, carpeta, L in (("ReplicatedStorage", "Mallas", MALLAS), ("ServerStorage", "Objetos", OBJETOS)):
        P = ",".join('{"%s",%s,"%s",%g}' % (n, D[n]["mesh"].split("//")[1], D[n]["textura"], l) for n, l in L.items())
        print(carpeta, _lua(g, f'''local A=game:GetService("AssetService") local S=game:GetService("{lugar}") local f=S:FindFirstChild("{carpeta}") or Instance.new("Folder") f.Name="{carpeta}" f.Parent=S f:ClearAllChildren() local o={{}}
for _,d in {{{P}}} do local p=A:CreateMeshPartAsync(Content.fromAssetId(d[2]),{{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Automatic}})
p.Name=d[1] p.TextureID=d[3] p.Size*=d[4]/math.max(p.Size.X,p.Size.Y,p.Size.Z) p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Massless=true p.Anchored={"true" if carpeta=="Mallas" else "false"} p.Parent=f o[#o+1]=d[1].." "..tostring(p.Size) end return table.concat(o," | ")'''))
    r.cerrar()
