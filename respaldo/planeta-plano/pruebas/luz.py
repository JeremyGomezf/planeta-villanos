"""Luz, cielo, agua y colores del terreno. Uso: luz.py [hora] [latitud]"""
from uno import *
hora=float(sys.argv[1]) if len(sys.argv)>1 else 15.2; lat=float(sys.argv[2]) if len(sys.argv)>2 else 50
r,w=abrir(1); g=w["E"]
print(g.lua('''local L=game.Lighting local T=workspace.Terrain local C=Color3.fromRGB
L.LightingStyle=Enum.LightingStyle.Realistic L.PrioritizeLightingQuality=false
L.ClockTime=%s L.GeographicLatitude=%s L.Brightness=2.4 L.ExposureCompensation=0.1 L.ShadowSoftness=0.2
L.OutdoorAmbient=C(168,166,158) L.Ambient=C(190,188,180)
local A=L:FindFirstChildOfClass("Atmosphere") A.Density=0.3 A.Offset=0.1 A.Color=C(208,212,214) A.Decay=C(176,190,204) A.Glare=0 A.Haze=0
local B=L:FindFirstChildOfClass("BloomEffect") B.Intensity=0.4 B.Size=24 B.Threshold=2
local N=T:FindFirstChildOfClass("Clouds") or Instance.new("Clouds") N.Cover=0.58 N.Density=0.22 N.Color=C(235,238,242) N.Parent=T
workspace.GlobalWind=Vector3.new(9,0,4)
for m,c in {Grass=C(92,102,58),LeafyGrass=C(94,102,60),Ground=C(122,99,66),Mud=C(98,80,56),Sand=C(186,166,126),Rock=C(120,113,101),Slate=C(106,100,90)} do T:SetMaterialColor(Enum.Material[m],c) end
T.GrassLength=0.2 T.WaterColor=C(22,74,86) T.WaterReflectance=0.7 T.WaterTransparency=0.45 T.WaterWaveSize=0.12 T.WaterWaveSpeed=8
local s=L:GetSunDirection() return string.format("sol %%.2f %%.2f %%.2f",s.X,s.Y,s.Z)'''%(hora,lat),"Edit").strip())
r.cerrar()
