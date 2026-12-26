import sys; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]
def lua(c,seg=50):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":"Edit","studio_id":g.id}},seg); return x["result"]["content"][0]["text"].strip() if "result" in x else "ERROR "+str(x)[:400]
print(lua('''local q={} local n=0 for _,p in workspace.Planeta:GetDescendants() do if p:IsA("BasePart") and (p.Material==Enum.Material.Neon or p.Material==Enum.Material.ForceField) then n+=1 local k=p.Parent.Name.." "..p.Name.." "..p.Color:ToHex().." "..p.Material.Name..(p:IsA("MeshPart") and " malla" or "") q[k]=(q[k] or 0)+1 end end local o={} for k,v in q do table.insert(o,k.." x"..v) end table.sort(o) return n.." piezas\\n"..table.concat(o,"\\n")'''))
print(lua('''local q={} local n=0 for _,p in workspace.Planeta:GetDescendants() do if p:IsA("BasePart") then local h,s,v=p.Color:ToHSV() if s>.62 and v>.55 and p.Transparency<.9 and not (p:IsA("MeshPart") and p.TextureID~="") then n+=1 local k=p.Parent.Name.." "..p.Name.." "..p.Color:ToHex().." "..p.Material.Name q[k]=(q[k] or 0)+1 end end end local o={} for k,v in q do table.insert(o,k.." x"..v) end table.sort(o) return "chillones "..n.."\\n"..table.concat(o,"\\n",1,math.min(#o,40))'''))
r.cerrar()
