"""Dibuja el planeta por sus seis lados en redondo/globo.jpg, para revisar el acomodo antes de hacer celdas."""
from globo import *; from materiales import COLOR; from PIL import Image, ImageDraw, ImageFont
d=np.load(AQUI+"/../planeta/celdas.npz"); W=prepara(); H=d["H"].astype(np.float32); Mt=d["M"]; T=np.zeros((256,3)); 
for k,c in COLOR.items(): T[k]=c
def altura(v):
    h=np.full(v.shape[:-1],-29.,np.float32); m=np.full(v.shape[:-1],6,np.int32); mejor=np.zeros(v.shape[:-1],np.float32)
    for b in cerca(v):
        x,z=plano(v,b); i=np.clip(np.round((z+L)/4).astype(int),0,N-1); j=np.clip(np.round((x+L)/4).astype(int),0,N-1); mio=(W["due"][i,j]==b)&(np.abs(x)<L)&(np.abs(z)<L); t=mio*paso(150,95,W["k1"][i,j])*paso(0,30,W["mar"][i,j]); hb=mezcla(-29.,toma(H,x,z),t); mm=t>mejor; h=np.maximum(h,hb); m=np.where(mm,Mt[np.minimum(i,Mt.shape[0]-1),np.minimum(j,Mt.shape[1]-1)],m); mejor=np.maximum(mejor,t)
    return h,m
def rotula(dr,x,y,texto,f):
    """El nombre centrado, partido en renglones cortos y con borde oscuro."""
    L_=[""]
    for w in texto.split(" "):
        if L_[-1] and len(L_[-1])+1+len(w)>13: L_.append(w)
        else: L_[-1]=(L_[-1]+" "+w).strip()
    dr.multiline_text((x,y),"\n".join(L_),font=f,fill="white",anchor="mm",align="center",spacing=1,stroke_width=2,stroke_fill=(10,14,18))
if __name__=="__main__":
    import lugares; S=720; F=ImageFont.truetype("arialbd.ttf",15); G=ImageFont.truetype("arialbd.ttf",20); e=(np.arange(S)+.5)/S*2-1; x,y=np.meshgrid(e*1.04,-e*1.04); r2=x*x+y*y; zc=np.sqrt(np.maximum(1-r2,0)); V=[]
    for n,(der,arr,fre) in {"Polo norte":((1,0,0),(0,0,-1),(0,1,0)),"Lado 1":((-1,0,0),(0,1,0),(0,0,-1)),"Lado 2":((0,0,-1),(0,1,0),(1,0,0)),"Lado 3":((1,0,0),(0,1,0),(0,0,1)),"Lado 4":((0,0,1),(0,1,0),(-1,0,0)),"Polo sur":((1,0,0),(0,0,1),(0,-1,0))}.items():
        der,arr,fre=(np.array(q,float) for q in (der,arr,fre)); v=x[...,None]*der+y[...,None]*arr+zc[...,None]*fre; h,m=altura(v); gy,gx=np.gradient(h,2*1.04*R/S); luz=np.clip(1-.55*(gx*.7+gy*.7),.55,1.45); c=np.where(h[...,None]>0,T[m]*luz[...,None],np.array([34,84,104])+np.clip(h+29,0,29)[...,None]*2.2); c=c*(.45+.55*zc)[...,None]; c=np.where((r2<1)[...,None],c,(14,16,22)); im=Image.fromarray(np.clip(c,0,255).astype(np.uint8)); dr=ImageDraw.Draw(im); dr.text((14,12),n,font=G,fill="white")
        for k,g in enumerate(A["G"]):
            if g@fre>.5: rotula(dr,((g@der)/1.04+1)/2*S,(1-(g@arr)/1.04)/2*S,lugares.T[k][1],F)   # a esta distancia del centro, cada tierra sale al menos en una vista
        V.append(im)
    P=Image.new("RGB",(S*3,S*2)); [P.paste(im,(i%3*S,i//3*S)) for i,im in enumerate(V)]; P.save(AQUI+"/globo.jpg",quality=90); print("listo")
