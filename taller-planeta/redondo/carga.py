"""Que nadie atraviese el planeta si el suelo tarda en cargar: lo borra en su pantalla y mira si se queda esperando."""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
r,g=juega(); print(ir(g,"Isla de Llegada"))
ALT=YO+'return string.format("altura %.1f, velocidad %.1f, %s",r.Position.Magnitude-1561,r.AssemblyLinearVelocity.Magnitude,c.Humanoid:GetState().Name)'
print("con suelo:",g.cl(ALT)); print("salta:",end=" "); g.teclas(('p','Space')); time.sleep(.25); print(g.cl(ALT),end=" -> "); time.sleep(1.2); print(g.cl(ALT))
print("camina:",end=" "); g.teclas(('d','W'),('w',900)); print(g.cl(ALT)); g.teclas(('u','W')); time.sleep(.5)
g.cl('workspace.Terrain:Clear() return ""')
for s in (.5,1,2): time.sleep(s); print("sin suelo:",g.cl(ALT))
print("vida en el servidor:",g.sv(YO+'return string.format("%.0f, altura %.1f",h.Health,r.Position.Magnitude-1561)'))
