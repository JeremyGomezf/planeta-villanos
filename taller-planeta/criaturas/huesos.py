"""Le pone los huesos a la malla en Studio, la guarda en la cuenta y arma el personaje en ServerStorage.Criaturas."""
import base64, json, numpy as np
from compression import zstd
import mallas

DUENO = 404620216  # la cuenta de Jeremy: en el grupo no puede subir mallas

def _lua(g, c, t=60):
    x = g.red.rpc("tools/call", {"name": "execute_luau", "arguments": {"code": c, "datamodel_type": "Edit", "studio_id": g.id}}, t)
    if "result" not in x: raise RuntimeError(str(x)[:600])
    v = x["result"]["content"][0]["text"]
    if x["result"].get("isError"): raise RuntimeError(v[:900])
    return v

def _b(a): return base64.b64encode(a.tobytes()).decode()

def sube(g, nombre, mesh, orden, padre, ata, k, w):
    """Devuelve el número de la malla nueva. "orden": huesos, los padres primero. "k": índices en "orden"."""
    def lua(c): return _lua(g, mallas.ABRE % mesh + c)
    H = [{"n": h, "p": orden.index(padre[h]) + 1 if padre[h] else 0, "c": [float(x) for x in np.r_[ata[h][0], ata[h][1].ravel()].round(6)]} for h in orden]
    r = lua(f'''local L=H:JSONDecode([==[{json.dumps(H)}]==]) for _,b in e:GetBones() do e:RemoveBone(b) end
local ids={{}} for i,h in L do ids[i]=e:AddBone({{Name=h.n,ParentId=ids[h.p],Virtual=false,CFrame=CFrame.new(table.unpack(h.c))}}) end _G.IdsHuesos=ids return #ids''')
    n = len(k); pas = 4000
    for a in range(0, n, pas):
        kk = (k[a:a + pas] + 1).astype("u1"); ww = w[a:a + pas].astype("<f4")
        lua(f'''local E=game:GetService("EncodingService") local K=E:Base64Decode(buffer.fromstring("{_b(kk)}")) local W=E:Base64Decode(buffer.fromstring("{_b(ww)}"))
local V,ids=e:GetVertices(),_G.IdsHuesos for i=1,{len(kk)} do local b,p={{}},{{}} for j=0,3 do local x=buffer.readf32(W,((i-1)*4+j)*4) if x>0 then b[#b+1]=ids[buffer.readu8(K,(i-1)*4+j)] p[#p+1]=x end end
local v=V[{a}+i] e:SetVertexBones(v,b) e:SetVertexBoneWeights(v,p) end return "ok"''')
    r = lua(f'''local ok,res,id=pcall(function() return A:CreateAssetAsync(e,Enum.AssetType.Mesh,{{Name="{nombre}",Description="Godia Prueba",CreatorId={DUENO},CreatorType=Enum.AssetCreatorType.User}}) end)
return tostring(ok).." "..tostring(res).." "..tostring(id)''')
    if "Success" not in r: raise RuntimeError(r)
    return int(r.split()[-1])

ARMADOS = __import__("os").path.join(mallas.AQUI, "armados.json")
def lista():
    try: return json.load(open(ARMADOS, encoding="utf-8"))
    except FileNotFoundError: return {}
def guarda(nombre, **d):
    """Lo necesario para volver a armarlo sin subir nada otra vez (ver arma_todo.py)."""
    L = lista(); L[nombre] = d; json.dump(L, open(ARMADOS, "w", encoding="utf-8"), ensure_ascii=False, indent=0)

def arma(g, nombre, malla, textura, orden, padre, reposo, medidas):
    """medidas: alto de la cadera al suelo, tamaño de HumanoidRootPart, dónde va la cabeza, y dónde queda la malla."""
    H = [{"n": h, "p": orden.index(padre[h]) + 1 if padre[h] else 0, "c": [float(x) for x in np.asarray(reposo[h], float).round(5)]} for h in orden]
    guarda(nombre, malla=int(malla), textura=textura, huesos=H, medidas=medidas)
    return coloca(g, nombre, malla, textura, H, medidas)

def coloca(g, nombre, malla, textura, H, medidas):
    return _lua(g, f'''local H=game:GetService("HttpService") local A=game:GetService("AssetService") local SS=game:GetService("ServerStorage")
local M=H:JSONDecode([==[{json.dumps(medidas)}]==]) local L=H:JSONDecode([==[{json.dumps(H)}]==])
local f=SS:FindFirstChild("Criaturas") or Instance.new("Folder") f.Name="Criaturas" f.Parent=SS
local v=f:FindFirstChild("{nombre}") if v then v:Destroy() end
local m=Instance.new("Model") m.Name="{nombre}"
local function parte(n,s,cf) local p=Instance.new("Part") p.Name=n p.Size=s p.CFrame=cf p.Transparency=1 p.CanCollide=false p.CanTouch=false p.TopSurface=0 p.BottomSurface=0 p.CastShadow=false p.Parent=m return p end
local raiz=parte("HumanoidRootPart",Vector3.new(table.unpack(M.raiz)),CFrame.new()) raiz.CanCollide=true
local cuerpo=A:CreateMeshPartAsync(Content.fromAssetId({malla}),{{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Automatic}})
cuerpo.Name="Cuerpo" cuerpo.TextureID="{textura}" cuerpo.CanCollide=false cuerpo.CanQuery=false cuerpo.CanTouch=false cuerpo.Massless=true cuerpo.CFrame=CFrame.new(table.unpack(M.malla)) cuerpo.Parent=m
local une=Instance.new("Weld") une.Name="Une" une.Part0=raiz une.Part1=cuerpo une.C0=cuerpo.CFrame une.Parent=cuerpo
local B={{}} for i,h in L do local b=Instance.new("Bone") b.Name=h.n b.CFrame=CFrame.new(table.unpack(h.c)) b.Parent=B[h.p] or cuerpo B[i]=b end
local c=parte("Head",Vector3.one,CFrame.new(table.unpack(M.cabeza))) c.Massless=true c.CanQuery=false local u=Instance.new("Weld") u.Part0=raiz u.Part1=c u.C0=c.CFrame u.Parent=c
m.PrimaryPart=raiz local h=Instance.new("Humanoid") h.RigType=Enum.HumanoidRigType.R15 h.RequiresNeck=false h.AutomaticScalingEnabled=false h.BreakJointsOnDeath=false h.HipHeight=M.cadera h.Parent=m Instance.new("Animator").Parent=h
m.Parent=f return "ok "..tostring(cuerpo.MeshSize)''')
