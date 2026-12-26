"""Inventario completo de cada paquete oficial: nombre, ruta, partes y tamaño."""
from e import *
P={"bosque":6432306802,"naturaleza":6933438443,"huesos":6934081776,"castillo":6934021345,"duendes":6933905899,"armas":6933790012,"ciudad_s":6933556508,"edificios":6418277837,"moderna":13168370735,"calles":6432233485,"utileria":6370681139,"estacion":10980780693,"estacion_int":10981024261}
def ver(n,a):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":'''local ok,m=pcall(function() return game:GetService("InsertService"):LoadAsset(%d) end) if not ok then return "ERROR "..tostring(m) end
local o={} local function n(x) local c,s=0,0 for _,d in x:GetDescendants() do if d:IsA("BasePart") then c+=1 elseif d:IsA("LuaSourceContainer") then s+=1 end end if x:IsA("BasePart") then c+=1 end return c,s end
local function baja(x,ruta,nivel) for _,y in x:GetChildren() do if y:IsA("Folder") or (y:IsA("Model") and nivel<4 and y:FindFirstChildWhichIsA("Model") and #y:GetChildren()>6) then table.insert(o,"/"..ruta..y.Name.." ("..y.ClassName..")") baja(y,ruta..y.Name.."/",nivel+1) elseif y:IsA("Model") or y:IsA("BasePart") then local s=if y:IsA("Model") then y:GetExtentsSize() else y.Size local c,sc=n(y) table.insert(o,string.format("%%s%%s | %%s %%d p %%d s | %%.1f x %%.1f x %%.1f",ruta,y.Name,y.ClassName,c,sc,s.X,s.Y,s.Z)) end end end
baja(m,"",0) m:Destroy() return table.concat(o,"\\n")'''%a,"datamodel_type":"Edit","studio_id":i}},50)
    return x["result"]["content"][0]["text"] if "result" in x else str(x)
for n in (sys.argv[1:] or P):
    t=ver(n,P[n]); open(f"ensayo/inv_{n}.txt","w",encoding="utf-8").write(t); print(n,len(t.split("\n")),t[:90].replace("\n"," ; "),flush=True)
r.cerrar()
