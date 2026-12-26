"""Copia src/ a Studio (modo Edit). Luego compara letra por letra."""
import os, sys
from studio import Studio
BASE="../src"
LUGAR={"Servidor":'game:GetService("ServerScriptService").Servidor',"Compartido":'game:GetService("ReplicatedStorage").Compartido',"Cliente":'game:GetService("StarterPlayer").StarterPlayerScripts.Cliente',"Personaje":'game:GetService("StarterPlayer").StarterCharacterScripts'}
def subir(s, solo=None):
    nombres={}
    for carpeta,ruta in LUGAR.items():
        for f in sorted(os.listdir(f"{BASE}/{carpeta}")):
            if not f.endswith(".luau"): continue
            partes=f[:-5].split(".")
            nombre=partes[0]; tipo=partes[1] if len(partes)>1 else ""
            clase={"":"ModuleScript","server":"Script","local":"LocalScript"}[tipo]
            nombres.setdefault(carpeta,[]).append(nombre)
            if solo and nombre not in solo: continue
            src=open(f"{BASE}/{carpeta}/{f}",encoding="utf-8").read()
            assert "]====]" not in src
            r=s.lua(f'''local c={ruta}
local v=c:FindFirstChild("{nombre}")
if v and v.ClassName~="{clase}" then v:Destroy() v=nil end
local o=v or Instance.new("{clase}")
o.Name="{nombre}"
if o.ClassName=="Script" then o.RunContext=Enum.RunContext.Server end
local texto=[====[
{src}]====]
if o.Source~=texto then o.Source=texto end
o.Parent=c
return tostring(o.Source==texto and o.Parent==c)''')
            ok="true" in r
            print(("ok  " if ok else "MAL ")+carpeta+"/"+nombre, "" if ok else r[:300])
    # Avisa de los que están en Studio y ya no existen en disco.
    for carpeta,ruta in LUGAR.items():
        if carpeta=="Personaje": continue   # ahí puede haber otros que no son nuestros
        lista="{"+",".join(f'["{n}"]=true' for n in nombres[carpeta])+"}"
        print(s.lua(f'''local si={lista} local q={{}}
for _,o in {ruta}:GetChildren() do if not si[o.Name] then table.insert(q,o.Name) end end
return "{carpeta}: sobran "..#q.." "..table.concat(q,",")''').strip()[:200])
if __name__=="__main__":
    s=Studio(); subir(s,set(sys.argv[1:]) or None); s.close()
