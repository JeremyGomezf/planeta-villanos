"""Fotos de una tierra desde el aire, con el norte arriba y una cuadrícula cada 100 studs desde su centro.
aire.py "Tierra"… [alto=560] [este=0 norte=0]     las junta en redondo/fotos/aire.jpg. No cambia nada."""
import sys; sys.path[:0]=["redondo","planeta","ensayo","."]
from ayuda import *
from PIL import Image,ImageDraw
if __name__=="__main__":
    a=[x for x in sys.argv[1:] if "=" not in x]; k=dict(x.split("=") for x in sys.argv[1:] if "=" in x); al=float(k.get("alto",560)); e0,n0=float(k.get("este",0)),float(k.get("norte",0)); r,g=abre(); L=[]
    antes=lua(g,'local C=workspace.CurrentCamera _G.antes={C.CFrame,C.CameraType,C.FieldOfView} return "ok"')
    for i,t in enumerate(a):
        p=lua(g,f'''local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local C=workspace.CurrentCamera local q=P.Punto("{t}",{e0},{n0}) local u=q.Unit local norte=(Vector3.yAxis-u*u.Y).Unit C.CameraType=Enum.CameraType.Scriptable C.FieldOfView=50 C.CFrame=CFrame.lookAt(u*(1561+{al}),u*1561,norte) task.wait(.2)
local o={{}} for e=-200,200,100 do for n=-200,200,100 do local w=P.Punto("{t}",e,n) w=w.Unit*1571 local v,s=C:WorldToViewportPoint(w) if s then o[#o+1]=string.format("%d,%d,%.4f,%.4f",e,n,v.X/C.ViewportSize.X,v.Y/C.ViewportSize.Y) end end end return table.concat(o," ")''')
        time.sleep(1.6); foto(g,f"_a{i}","Edit"); im=Image.open(f"{FOTOS}_a{i}.jpg").convert("RGB"); d=ImageDraw.Draw(im)
        for s in p.split():
            e,n,x,y=s.split(","); x,y=float(x)*im.width,float(y)*im.height; d.line([x-6,y,x+6,y],fill="yellow"); d.line([x,y-6,x,y+6],fill="yellow"); d.text((x+4,y+2),f"{e},{n}",fill="yellow")
        im.save(f"{FOTOS}_a{i}.jpg",quality=92); L.append((f"_a{i}",t))
    lua(g,'local C=workspace.CurrentCamera C.CameraType,C.FieldOfView=_G.antes[2],_G.antes[3] C.CFrame=_G.antes[1] return "ok"'); mosaico("aire",2,L); r.cerrar()
