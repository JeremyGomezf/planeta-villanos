from uno import *
import glob, hashlib
r,w=abrir(1); g=w["E"]
print(g.call("get_studio_state").replace("\n"," | ")[:150])
print(g.lua('''local n=settings().Network local s=game:GetService("StudioDeviceSimulatorService") return "red "..n.InboundNetworkMinDelayMs.."/"..n.InboundNetworkJitterMs.."/"..n.InboundNetworkLossPercent.."/"..n.OutboundNetworkMinDelayMs.."/"..n.OutboundNetworkJitterMs.."/"..n.OutboundNetworkLossPercent.."  dispositivo "..s:GetDeviceAsync()''',"Edit").strip())
SRC="../src"
RUTA={"Servidor":'game.ServerScriptService.Servidor',"Compartido":'game.ReplicatedStorage.Compartido',"Cliente":'game.StarterPlayer.StarterPlayerScripts.Cliente',"Personaje":'game.StarterPlayer.StarterCharacterScripts'}
def adler(b):
    a,c=1,0
    for x in b: a=(a+x)%65521; c=(c+a)%65521
    return f"{len(b)}:{c*65536+a}"
F='''local o={} for _,s in %s:GetChildren() do if s:IsA("LuaSourceContainer") then local t=s.Source local a,c=1,0 for i=1,#t do a=(a+t:byte(i))%%65521 c=(c+a)%%65521 end table.insert(o,s.Name.."="..#t..":"..string.format("%%d",c*65536+a).."="..s.ClassName..(s:IsA("Script") and not s:IsA("LocalScript") and "/"..s.RunContext.Name or "")) else table.insert(o,s.Name.."=?="..s.ClassName) end end return table.concat(o,"\\n")'''
tot=0
for c,ru in RUTA.items():
    st={l.split("=")[0]:l.split("=")[1:] for l in g.lua(F%ru,"Edit").strip().splitlines()}
    di={os.path.basename(f).split(".")[0]:adler(open(f,"rb").read()) for f in glob.glob(SRC+"/"+c+"/*.luau")}
    ig=[k for k in di if k in st and st[k][0]==di[k]]; tot+=len(ig)
    print(c,"iguales",len(ig),"de",len(di),"| distintos",[k for k in di if k not in ig],"| de más en Studio",[k for k in st if k not in di])
print("total",tot)
print(g.lua('local o={} for _,s in {"ServerScriptService","ReplicatedStorage","ReplicatedFirst","ServerStorage","StarterGui","StarterPack"} do for _,x in game[s]:GetChildren() do table.insert(o,s.."/"..x.Name) end end for _,x in workspace:GetChildren() do table.insert(o,"Workspace/"..x.Name) end return table.concat(o,", ")',"Edit").strip())
r.cerrar()
