from uno import *
r,w=abrir(1); g=w["E"]
print(g.call("save_place"))
print(g.lua('return "lugar "..game.PlaceId.." versión "..tostring(game.PlaceVersion).." colaborativo="..tostring(game:GetService("RunService"):IsEdit())',"Edit").strip())
r.cerrar()
