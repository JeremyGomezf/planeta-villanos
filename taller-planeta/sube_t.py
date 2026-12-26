"""Sube el terreno del planeta: sube_t.py ranuras | limpia | mar | cuenta | 0 1 2 ... (paquetes) | todo"""
import sys,glob; sys.path.insert(0,"planeta"); from uno import *; import materiales as m
COD=open("planeta/lee.luau",encoding="utf-8").read()
def lua(r,g,c,seg=150):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":"Edit","studio_id":g.id}},seg); return x["result"]["content"][0]["text"].strip() if "result" in x else str(x)[:600]
def ranuras(r,g):
    fi="{"+",".join(f'{{{k},"{b}",{c[0]},{c[1]},{c[2]}}}' for k,(b,c) in m.FIJO.items())+"}"; pr="{"+",".join(f'{{{k},"{m.BASE[k]}",{m.COLOR[k][0]},{m.COLOR[k][1]},{m.COLOR[k][2]}}}' for k in sorted(m.NOMBRE))+"}"
    return lua(r,g,'''local T=workspace.Terrain local n=0 for _,q in '''+fi+''' do T:SetMaterialColor(Enum.Material[q[2]],Color3.fromRGB(q[3],q[4],q[5])) n+=1 end
for _,q in '''+pr+''' do T:SetMaterialSlot(q[1],Enum.Material[q[2]],"",Color3.fromRGB(q[3],q[4],q[5])) n+=1 end return n.." materiales"''')
def limpia(r,g): return lua(r,g,'''local H=game:GetService("ChangeHistoryService") local ok,e=pcall(function() H:SetEnabled(false) end) workspace.Terrain:Clear() return "limpio, historial apagado: "..tostring(ok).." "..tostring(e)''')
def mar(r,g): return lua(r,g,'''local T=workspace.Terrain local W=Enum.Material.Water for q=-2560,2559,1280 do for _,s in {-1,1} do T:FillBlock(CFrame.new(q+640,-14,s*2816),Vector3.new(1280,28,512),W) T:FillBlock(CFrame.new(s*2816,-14,q+640),Vector3.new(512,28,1280),W) task.wait() end end
for _,a in {-1,1} do for _,b in {-1,1} do T:FillBlock(CFrame.new(a*2816,-14,b*2816),Vector3.new(512,28,512),W) end end return "mar"''')
def paquete(r,g,k): return lua(r,g,COD.replace("@@",open(f"planeta/paq/{k:02d}.txt").read()))
if __name__=="__main__":
    r,w=abrir(1); g=w["E"]; A=sys.argv[1:]; n=len(glob.glob("planeta/paq/*.txt")); A=["ranuras","limpia"]+[str(k) for k in range(n)]+["mar","cuenta"] if A==["todo"] else A
    for a in A:
        t=time.time(); s={"ranuras":ranuras,"limpia":limpia,"mar":mar}[a](r,g) if a in("ranuras","limpia","mar") else lua(r,g,'return "celdas "..workspace.Terrain:CountCells().." memoria "..math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb())') if a=="cuenta" else paquete(r,g,int(a)); print(a,s[:300],round(time.time()-t,1),"s",flush=True)
        if "rror" in s: break
    r.cerrar()
