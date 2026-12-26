import sys; sys.path[:0]=["."]; from uno import *
r,w=abrir(1); g=w["E"]
def lua(c,seg=25):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":"Edit","studio_id":g.id}},seg); return x["result"]["content"][0]["text"].strip() if "result" in x else "ERROR "+str(x)[:400]
print(lua('''local L=game:GetService("Lighting") local o={} for _,p in {"ClockTime","Brightness","Ambient","OutdoorAmbient","EnvironmentDiffuseScale","EnvironmentSpecularScale","ExposureCompensation","FogEnd","GeographicLatitude","GlobalShadows","ShadowSoftness","ColorShift_Top","ColorShift_Bottom","LightingStyle","Technology","PrioritizeLightingQuality"} do local ok,v=pcall(function() return (L::any)[p] end) table.insert(o,p.."="..tostring(ok and v)) end
for _,c in L:GetChildren() do table.insert(o,"\\n["..c.ClassName.." "..c.Name.."]") for _,p in {"Density","Offset","Color","Decay","Glare","Haze","Intensity","Size","Threshold","Brightness","Contrast","Saturation","TintColor","Spread","CelestialBodiesShown","StarCount","MoonAngularSize","SunAngularSize","SkyboxBk","Enabled","FarIntensity","InFocusRadius"} do local ok,v=pcall(function() return (c::any)[p] end) if ok then table.insert(o,p.."="..tostring(v)) end end end
local C=workspace.Terrain:FindFirstChildOfClass("Clouds") if C then table.insert(o,"\\n[Clouds] Cover="..C.Cover.." Density="..C.Density.." Color="..tostring(C.Color)) end
local T=workspace.Terrain table.insert(o,"\\nagua "..tostring(T.WaterColor).." transp "..T.WaterTransparency.." refl "..T.WaterReflectance.." ola "..T.WaterWaveSize)
return table.concat(o," ")'''))
r.cerrar()
