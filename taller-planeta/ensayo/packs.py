import sys; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]
def lua(c,seg=30):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":"Edit","studio_id":g.id}},seg); return x["result"]["content"][0]["text"].strip() if "result" in x else "ERROR "+str(x)[:400]
print(lua('''local n,con,claves,sin=0,0,{},{} for _,d in workspace:GetDescendants() do if d:IsA("SurfaceAppearance") then n+=1 local ok,p=pcall(function() return (d::any).TexturePack end) local k=(d.ColorMap or "").."|"..d.Color:ToHex().."|"..d.AlphaMode.Name claves[k]=(claves[k] or 0)+1 if ok and p and p~="" then con+=1 else sin[k]=(ok and "vacío" or tostring(p):sub(1,60)) end end end
local a,b=0,0 local o={} for k,v in claves do a+=1 end for k,v in sin do b+=1 if b<8 then table.insert(o,k.." x"..claves[k].." "..v) end end return n.." apariencias, con paquete "..con..", combinaciones "..a..", sin paquete "..b.."\\n"..table.concat(o,"\\n")'''))
r.cerrar()
