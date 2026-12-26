"""Lo que pasa después de conquistar una tierra: el frasco que deja cada tanto, quién puede tomarlo, perderla y que se quede sin nadie.
Acorta los tiempos de Conquista solo para la prueba y los devuelve al final. Uso: tributo.py ["tierra=Cumbres del Trueno"]"""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
tierra=next((a[7:] for a in sys.argv[1:] if a.startswith("tierra=")),"Cumbres del Trueno"); t=time.time()
r,g=abre(); para(g)
CO='local s=game.ServerScriptService.Servidor.Conquista '
LARGO=g.red and lua(g,CO+'return s.Source:match("local SUBE = (%d+)").." "..s.Source:match("local TRIBUTO = (%d+)")').split()
def tiempos(sube,tributo): return lua(g,CO+f'local x=s.Source:gsub("local SUBE = %d+","local SUBE = {sube}"):gsub("local TRIBUTO = %d+","local TRIBUTO = {tributo}") s.Source=x return s.Source:match("local SUBE = %d+").." "..s.Source:match("local TRIBUTO = %d+")')
print(tiempos(12,12)); r.cerrar()
try:
    r,g=juega()
    en_servidor(g,'''local S=game.ServerScriptService.Servidor local B=require(S.Bandos) local Co=require(S.Conquista) local Z=require(game.ReplicatedStorage.Compartido.Zonas) local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local T=require(S.Territorios) local J=game.Players:GetPlayers()[1] local tierra="'''+tierra+'''"
local x=T[tierra] local d=x.Regentes[1] local q=P.Punto(tierra,d[1],d[2]) local alto=x.Alto or 60 pcall(J.RequestStreamAroundAsync,J,q,8) local suelo=Z.Suelo(q+E.Arriba(q)*alto,alto+110) for _,m in workspace:GetChildren() do local h=m:FindFirstChildOfClass("Humanoid") if h and m~=J.Character and h.MaxHealth<400 and (m:GetPivot().Position-suelo).Magnitude<200 then h.Health=0 end end
local t0=os.clock() local L={} local function di(s) L[#L+1]=string.format("%.0f s %s",os.clock()-t0,s) workspace:SetAttribute("Dio",table.concat(L,"\\n")) end
local function bandera() for _,m in workspace:GetChildren() do if m.Name=="Bandera" and (m:GetPivot().Position-suelo).Magnitude<60 then return m end end end
local function frascos() local n=0 for _,o in workspace:GetChildren() do if o.Name=="Frasco" and (o:GetPivot().Position-suelo).Magnitude<60 then n+=1 end end for _,l in {J.Backpack,J.Character} do for _,o in l:GetChildren() do if o:GetAttribute("Suero") then n+=1 end end end return n end
local function junto() local b=bandera() J.Character:PivotTo(E.Marco((b and b:GetPivot().Position or suelo)+E.Arriba(suelo)*4)*CFrame.new(5,0,0)) end
local function hasta(f,seg) local t1=os.clock() repeat task.wait(1) junto() until f() or os.clock()-t1>seg return f() end
J.Character.Humanoid.MaxHealth=1e5 J.Character.Humanoid.Health=1e5 if B.De(J)~="Renegados" then B.Elegir(J,"Renegados") end junto() task.wait(.5)
Co.Disputar(tierra,suelo,"Renegados") junto() di("la ganan los Renegados; bandera "..tostring(bandera()~=nil)) di("suya: "..tostring(hasta(function() return Co.Dueno(tierra)=="Renegados" end,30)))
di("frascos antes del tributo: "..frascos()) hasta(function() return frascos()>0 end,20) di("tributo: "..frascos().." frasco, en el suelo o ya en su barra")
B.Elegir(J,"Conquistadores") task.wait(.3) Co.Disputar(tierra,suelo,"Conquistadores") task.wait(.3) di("la ganan los Conquistadores; dueño ahora: "..tostring(Co.Dueno(tierra))) junto() di("suya: "..tostring(hasta(function() return Co.Dueno(tierra)=="Conquistadores" end,30)))
Co.Disputar(tierra,suelo,"Conquistadores") di("la vuelven a ganar los mismos; dueño: "..tostring(Co.Dueno(tierra)).." debilidad "..Co.Debilidad(tierra)) B.Elegir(J,"Conquistadores") di("se van todos de los Conquistadores") hasta(function() return Co.Dueno(tierra)==nil end,20) di("dueño: "..tostring(Co.Dueno(tierra)).." bandera "..tostring(bandera()~=nil)) di("FIN")''')
    while time.time()-t<150:
        x=g.sv('return tostring(workspace:GetAttribute("Dio"))')
        if "FIN" in x: break
        time.sleep(1)
    print(x); print("chat:",g.cl('local o={} for _,m in game:GetService("CoreGui"):GetDescendants() do if m:IsA("TextLabel") and (m.Text:find("suya") or m.Text:find("perdieron")) then o[#o+1]=m.Text end end return table.concat(o," | ")')[:400]); print(avisos(g)); para(g)
finally: print(tiempos(*LARGO)); print(round(time.time()-t,1)); r.cerrar()
