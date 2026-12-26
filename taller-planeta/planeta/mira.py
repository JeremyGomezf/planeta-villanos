"""Hoja de vistas: mira.py salida.jpg clave ... — de cada tierra, vista de arriba y dos en perspectiva."""
import sys,json,numpy as np; from base import *; import viste; from scipy.ndimage import map_coordinates; from PIL import Image,ImageDraw; import lugares
d=np.load("celdas.npz"); M=d["M"]; H=d["H"]; Hc=viste.c4(H); S1=d["S1"][:-1,:-1]; SM=d["SM"]; R=json.load(open("reparto.json")); lu={l["clave"]:l for l in R["lugares"]}
Ha=np.where(d['SE'],np.maximum(Hc,.1),Hc); c0,_=viste.color(Ha,M); c1,h1=viste.color(Ha,M,SM,S1); V=d["V1"][:-1,:-1]; W,HH=520,330
ALTO=dict(PinoG=43,PinoG1=38,Pino1=28,Pino2=23,Haya=40,HojaAncha=30,Secuoya=60,Arce=30,ArbolGrande=66)
def persp(cx,cz,cy,az,horiz,f=.75):
    D=np.geomspace(6,1500,520)[:,None]; t=(np.arange(W)/W-.5)*2*f; a=np.radians(az); px=cx+D*(np.sin(a)+np.cos(a)*t); pz=cz-D*(np.cos(a)-np.sin(a)*t); co=[(pz+L)/4-.5,(px+L)/4-.5]; h=map_coordinates(np.where(d['SE'],Hc,np.maximum(Hc,0)),co,order=1,mode="nearest"); i,j=[np.clip(np.round(q).astype(int),0,N-2) for q in co]; c=c0[i,j]; sy=(cy-h)/D*W*.5/f+horiz; cm=np.minimum.accumulate(sy,0); im=np.zeros((HH,W,3)); im[:]=(176,194,206); filas=np.arange(HH)
    for k in range(W): q=np.searchsorted(-cm[:,k],-filas,side="left"); ok=q<len(D); q=np.minimum(q,len(D)-1); n=(1-np.exp(-D[q,0]/1700))[:,None]; im[ok,k]=(c[q,k]*(1-n)+np.array([176,194,206])*n)[ok]
    dep=np.full((HH,W),1e9)
    for e in R["cosas"]+[dict(x=b["x"],y=b["y"],z=b["z"],e=b["e"]*2.6,t="Casa") for b in R["casas"]]:
        dx,dz=e["x"]-cx,e["z"]-cz; fw=dx*np.sin(a)-dz*np.cos(a); sd=dx*np.cos(a)+dz*np.sin(a)
        if fw<10 or fw>900 or abs(sd)>fw*f: continue
        al=ALTO.get(e["t"],14 if e["t"] not in("Casa",) else 40)*e["e"]; an=al*(.16 if e["t"]!="Casa" else .4); k=int((sd/fw/f+1)*W/2); y1=int((cy-e["y"])/fw*W*.5/f+horiz); y0=int((cy-e["y"]-al)/fw*W*.5/f+horiz); w=max(1,int(an/fw*W*.5/f)); 
        if y1<0 or y0>=HH: continue
        hx=map_coordinates(Hc,[[(cz-(fw*.9)*np.cos(a)+sd*.9*np.sin(a)+L)/4],[(cx+(fw*.9)*np.sin(a)+sd*.9*np.cos(a)+L)/4]],order=1)[0]; ys=(cy-hx)/(fw*.9)*W*.5/f+horiz
        if ys<y0: continue
        col=(150,146,140) if e["t"]=="Casa" else (58,74,46); im[max(y0,0):max(min(y1,HH),0),max(k-w,0):k+w+1]=im[max(y0,0):max(min(y1,HH),0),max(k-w,0):k+w+1]*.25+np.array(col)*.75
    return Image.fromarray(np.clip(im,0,255).astype(np.uint8))
def hoja(sal,claves,col=1):
    n=len(claves); I=Image.new("RGB",((W*2+HH)*col,HH*((n+col-1)//col)))
    for q,k in enumerate(claves):
        l=lu[k]; x,z,r=l["x"],l["z"],l["r"]; w=int((r+55)/4); i,j=int((z+L)/4),int((x+L)/4); A=np.zeros((2*w,2*w,3)); a0,b0=max(i-w,0),max(j-w,0); s=c1[a0:i+w,b0:j+w]; A[a0-i+w:a0-i+w+s.shape[0],b0-j+w:b0-j+w+s.shape[1]]=s; T=Image.fromarray(A.astype(np.uint8)).resize((HH,HH)); dr=ImageDraw.Draw(T); e=HH/(2*w*4)
        for o in R["cosas"]:
            if o["l"]==k: p=((o["x"]-x+w*4)*e,(o["z"]-z+w*4)*e); dr.ellipse((p[0]-1,p[1]-1,p[0]+1,p[1]+1),fill=(40,70,30) if not o["f"] else (240,60,40))
        for o in R["casas"]:
            if o["lugar"]==k: p=((o["x"]-x+w*4)*e,(o["z"]-z+w*4)*e); dr.rectangle((p[0]-4,p[1]-4,p[0]+4,p[1]+4),outline=(250,240,120))
        X0,Y0=(q%col)*(W*2+HH),(q//col)*HH; I.paste(T,(X0,Y0)); g=float(np.median(Hc[max(i-8,0):i+8,max(j-8,0):j+8]))
        I.paste(persp(x-r*.25,z+r*1.45,max(150,g+60),10,40),(X0+HH,Y0)); p=(x+r*.62,z+r*.5); gy=float(map_coordinates(Hc,[[(p[1]+L)/4],[(p[0]+L)/4]],order=1)[0]); I.paste(persp(p[0],p[1],max(gy,0)+9,-52,150),(X0+HH+W,Y0)); ImageDraw.Draw(I).text((X0+6,Y0+4),k,fill="yellow")
    I.save(sal,quality=86)
if __name__=="__main__": hoja(sys.argv[1],sys.argv[2:])
