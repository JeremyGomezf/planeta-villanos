"""Pone src/ en Studio, con los ajustes del lugar que el planeta redondo necesita. Lo usa aplica.py."""
import os,json
BASE="../src"
def instala(g,lua):
    def q(t):
        n=8
        while "]"+"="*n+"]" in t: n+=1
        return "["+"="*n+"["+json.dumps(t,ensure_ascii=False)+"]"+"="*n+"]"
    c='''local H=game:GetService("HttpService") local malos,n={},0 local van={}
local function carp(p,k) local f=p:FindFirstChild(k) or Instance.new("Folder") f.Name=k f.Parent=p return f end
local D={Servidor=carp(game.ServerScriptService,"Servidor"),Compartido=carp(game.ReplicatedStorage,"Compartido"),Cliente=carp(game.StarterPlayer.StarterPlayerScripts,"Cliente"),Personaje=game.StarterPlayer.StarterCharacterScripts}
local function pon(d,clase,nombre,j) local p=D[d] van[d]=van[d] or {} van[d][nombre]=true local v=p:FindFirstChild(nombre) if v and v.ClassName~=clase then v:Destroy() v=nil end local s=v or Instance.new(clase) s.Name=nombre if clase=="Script" then s.RunContext=Enum.RunContext.Server end local t=H:JSONDecode(j) if s.Source~=t then s.Source=t end s.Parent=p if s.Source~=t then table.insert(malos,nombre) end n+=1 end
'''
    for d in ("Compartido","Servidor","Cliente","Personaje"):
        for f in sorted(os.listdir(f"{BASE}/{d}")):
            if not f.endswith(".luau"): continue
            p=f[:-5].split("."); clase={"":"ModuleScript","server":"Script","local":"LocalScript"}[p[1] if len(p)>1 else ""]
            c+=f'pon("{d}","{clase}","{p[0]}",{q(open(f"{BASE}/{d}/{f}",encoding="utf-8").read())})\n'
    c+='''local A=D.Personaje.Animate if not A:FindFirstChild("PlayEmote") then Instance.new("BindableFunction",A).Name="PlayEmote" end if not A:FindFirstChild("ScaleDampeningPercent") then local v=Instance.new("NumberValue",A) v.Name="ScaleDampeningPercent" v.Value=1 end
local sobra={} for d,p in D do if d~="Personaje" then for _,o in p:GetChildren() do if not van[d][o.Name] then table.insert(sobra,o.Name) o:Destroy() end end end end
workspace.Gravity=0 workspace.FallenPartsDestroyHeight=-50000
for _,x in game.Lighting:GetChildren() do if x:IsA("Atmosphere") then x:Destroy() end end for _,x in workspace.Terrain:GetChildren() do if x:IsA("Clouds") then x:Destroy() end end
local J=game.StarterPlayer J.DevComputerMovementMode=Enum.DevComputerMovementMode.UserChoice J.DevTouchMovementMode=Enum.DevTouchMovementMode.DynamicThumbstick
return n.." guiones, mal: "..table.concat(malos,",").." quitados: "..table.concat(sobra,",")'''
    return lua(g,c,"Edit",60)
