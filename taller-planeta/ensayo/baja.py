"""En el lugar real: baja al suelo lo que quedó flotando y quita lo que no tiene suelo debajo."""
import sys; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]
def lua(c,seg=50):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":"Edit","studio_id":g.id}},seg); return x["result"]["content"][0]["text"].strip() if "result" in x else "ERROR "+str(x)[:400]
print(lua('''assert(game.PlaceId==83090612554204) local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} rp.IgnoreWater=true
local o,n={},0 local NO={Nenufar=true,Lama=true,Puente=true,Apariciones=true}
for _,t in workspace.Planeta:GetChildren() do if t.Name~="Apariciones" then for _,m in t:GetChildren() do if m.Name~="Edificios" and not NO[m.Name] and (m:IsA("Model") or m:IsA("BasePart")) then n+=1 local _,s=m:GetBoundingBox() if false then end end end end end return n'''.replace("local _,s=m:GetBoundingBox() if false then end ","")))
print(lua('''local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} rp.IgnoreWater=true
local o={} local NO={Nenufar=true,Lama=true,Puente=true,Edificios=true}
for _,t in workspace.Planeta:GetChildren() do if t.Name~="Apariciones" then for _,m in t:GetChildren() do if m:IsA("Model") and not NO[m.Name] then local _,s=m:GetBoundingBox() local pv=m:GetPivot() local b=pv.Position if pv.UpVector.Y>-.5 then
 local h=workspace:Raycast(Vector3.new(b.X,b.Y+math.max(6,s.Y*.5),b.Z),Vector3.new(0,-400,0),rp) local d=if h then b.Y-h.Position.Y else 999
 if d>1.2 then table.insert(o,string.format("%s/%s %.1f %s",t.Name,m.Name,d,d>60 and "quitado" or "bajado")) if d>60 then m:Destroy() else m:PivotTo(pv-Vector3.new(0,d+.2,0)) end end end end end end end return #o.." corregidas\\n"..table.concat(o,"\\n")'''))
r.cerrar()
