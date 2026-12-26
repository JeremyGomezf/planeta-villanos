"""Une fotos en una: mosaico.py salida columnas archivo etiqueta ..."""
import sys
from PIL import Image, ImageDraw
s,c=sys.argv[1],int(sys.argv[2]); F=[l.split(" ",1) for l in open(sys.argv[3]).read().split("\n") if l]
I=[Image.open(a).convert("RGB") for a,_ in F]; w=int(1500/c); h=int(I[0].height*w/I[0].width)
M=Image.new("RGB",(w*c,h*((len(I)+c-1)//c)))
for i,(im,(a,b)) in enumerate(zip(I,F)):
    im=im.resize((w,h)); ImageDraw.Draw(im).text((6,4),b,fill="yellow"); M.paste(im,(i%c*w,i//c*h))
M.save(s,quality=88)
