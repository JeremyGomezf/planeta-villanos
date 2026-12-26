"""En el lugar real: quita objetos de ciudad que quedaron en paredes empinadas."""
import sys; sys.path[:0]=[".","ensayo"]; from uno import *; import tabla as t
N=[k for k,v in t.M.items() if v[2]=="V" or k in ("Farol","FarolA","Cartel","Antena")]
r,w=abrir(1); g=w["E"]; quita=len(sys.argv)>1
def lua(c,seg=50):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":"Edit","studio_id":g.id}},seg); return x["result"]["content"][0]["text"].strip() if "result" in x else "ERROR "+str(x)[:400]
print(N)
print(lua("local S={"+",".join(f'["{n}"]=true' for n in N)+'''} local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} rp.IgnoreWater=true local o,n={},0
for _,t in workspace.Planeta:GetChildren() do for _,m in t:GetChildren() do if S[m.Name] then n+=1 local p=m:GetPivot().Position local h=workspace:Raycast(p+Vector3.new(0,7,0),Vector3.new(0,-30,0),rp) if h and h.Normal.Y<.78 then table.insert(o,string.format("%s/%s %.0f°",t.Name,m.Name,math.deg(math.acos(h.Normal.Y)))) '''+("m:Destroy()" if quita else "")+''' end end end end table.sort(o) return n.." objetos de ciudad, "..#o.." en paredes: "..table.concat(o," | ")'''))
r.cerrar()
