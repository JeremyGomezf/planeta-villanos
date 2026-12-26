"""Pasa el planeta a vóxeles por bloques de 32x64 columnas y lo guarda comprimido en paquetes para Studio."""
import sys,os,time,base64,glob,struct,numpy as np; from compression import zstd; from concurrent.futures import ProcessPoolExecutor; from base import *; from materiales import *; from scipy.ndimage import distance_transform_edt
AQUI=os.path.dirname(os.path.abspath(__file__)); BX,BZ=32,64; NC=N-1; D=None
def prepara():
    d=np.load(AQUI+"/celdas.npz"); o={k:d[k] for k in d.files}
    # las cuevas y las losas se cierran en punta en su borde
    for a,b in(("V0","V1"),("S0","S1")):
        on=o[b]>-900; m=(o[a]+o[b])/2; i=distance_transform_edt(~on,return_distances=False,return_indices=True); m=np.where(on,m,m[i[0],i[1]]); o[a]=np.where(on,o[a],m).astype(np.float32); o[b]=np.where(on,o[b],m).astype(np.float32); o["on"+a[0]]=on
    X,Z=np.meshgrid(EJE[:-1]+2,EJE[:-1]+2); o["capa"]=(.02*X+.012*Z+6*fbm(X,Z,420,2,51)+.7*fbm(X,Z,40,2,52)).astype(np.float32)
    np.savez(AQUI+"/voz.npz",**o)
_f=(np.arange(4)+.5)/4; FZ,FX=[q.ravel() for q in np.meshgrid(_f,_f,indexing="ij")]
def sub(A):   # 16 alturas dentro de cada celda
    a,b,c,e=A[:-1,:-1,None],A[:-1,1:,None],A[1:,:-1,None],A[1:,1:,None]; return (a+(b-a)*FX)*(1-FZ)+(c+(e-c)*FX)*FZ
C4=lambda a:(a[:-1,:-1]+a[1:,:-1]+a[:-1,1:]+a[1:,1:])/4
TAB=np.zeros((256,16),np.uint8); TAB[:]=np.arange(256)[:,None]
for k,v in CAPAS.items(): TAB[k]=v
def bloque(ij):
    global D
    if D is None: d=np.load(AQUI+"/voz.npz"); D={k:d[k] for k in d.files}
    bz,bx=ij; w=np.s_[bz:bz+BZ+1,bx:bx+BX+1]; c=np.s_[bz:bz+BZ,bx:bx+BX]; Hh=D["H"][w]; h=sub(Hh); hm=C4(Hh); cu=D["onV"][w].any(); lo=D["onS"][w].any(); M,B,SE,cp=D["M"][c],D["B"][c],D["SE"][c],D["capa"][c]
    bajo=float(h.min()); alto=float(h.max())
    if cu: v0,v1=sub(D["V0"][w]),sub(D["V1"][w]); zc=C4(D["onV"][w].astype(np.float32))>0; bajo=min(bajo,float(np.where(zc,v0.min(-1),999).min()))
    if lo: s0,s1=sub(D["S0"][w]),sub(D["S1"][w]); zs=C4(D["onS"][w].astype(np.float32))>0; s1m=s1.mean(-1); SM,SB=D["SM"][c],D["SB"][c]; alto=max(alto,float(np.where(zs,s1.max(-1),-999).max())); q=np.argwhere(zs&(SM==0)); 
    y0=int(np.floor((min(bajo,-28)-10)/4)*4); ny=int(np.ceil(max(alto,0)/4)-y0//4)+1; sal=np.zeros((ny,BZ,BX,2),np.uint8)
    for k in range(ny):
        y=y0+4.*k; o=np.clip((h-y)/4,0,1).mean(-1); aire=y+2>hm
        if cu: o=o-np.where(zc,(np.clip(np.minimum(y+4,np.minimum(v1,h))-np.maximum(y,v0),0,4)/4).mean(-1),0)
        m=np.where(y+2>hm-5,M,B)
        if lo:
            p=np.where(zs,(np.clip(np.minimum(y+4,s1)-np.maximum(y,np.maximum(s0,h)),0,4)/4).mean(-1),0); o=o+p; m=np.where(p>.02,np.where(y+2>s1m-5,SM,SB),m)
        q=np.clip(np.round(o*64),0,64).astype(np.uint8); m=TAB[m,(np.floor((y+2+cp)/5.5).astype(int))%16]; m=np.where(q>0,m,0)
        agua=(y+4<=0)&(q<64)&~SE&((y+4>hm-4)|aire); sal[k,...,0]=m; sal[k,...,1]=q|(agua.astype(np.uint8)<<7)
    a=sal.transpose(2,0,1,3).reshape(BX*ny,BZ,2)   # x, y, luego z
    uni=(a==a[:,:1]).all((1,2)); cab=np.where(uni[:,None],a[:,0],np.array([255,0],np.uint8)).astype(np.uint8); r=a[~uni]
    return (bz,bx,y0,ny,struct.pack("<hhhH",bx,bz,y0,ny)+cab[:,0].tobytes()+cab[:,1].tobytes()+r[...,0].tobytes()+r[...,1].tobytes(),int((a[...,1]>0).sum()),sorted(set(np.unique(a[...,0]).tolist())))
def main():
    t=time.time(); prepara(); print("preparado",round(time.time()-t,1)); L_=[(z,x) for z in range(0,NC,BZ) for x in range(0,NC,BX)]
    with ProcessPoolExecutor(7) as e: R=list(e.map(bloque,L_,chunksize=8))
    print("bloques",len(R),"celdas %.1f M"%(sum(r[5] for r in R)/1e6),"datos %.1f MB"%(sum(len(r[4]) for r in R)/1e6),"alto",max(r[2]+r[3]*4 for r in R),"bajo",min(r[2] for r in R),round(time.time()-t,1),"s"); us=sorted(set(q for r in R for q in r[6])); print("ranuras",us)
    os.makedirs(AQUI+"/paq",exist_ok=True); [os.remove(f) for f in glob.glob(AQUI+"/paq/*.txt")]; g=[]; n=0; tam=[]
    def cierra():
        nonlocal g,n
        if g: b=base64.b64encode(zstd.compress(b"".join(g),level=19)).decode(); open(f"{AQUI}/paq/{len(tam):02d}.txt","w").write(b); tam.append((len(g),len(b))); g=[]; n=0
    for r in R:
        g.append(r[4]); n+=len(r[4])
        if n>3.0e6: cierra()
    cierra(); print("paquetes",len(tam),"total %.2f MB"%(sum(b for _,b in tam)/1e6),tam,round(time.time()-t,1),"s")
if __name__=="__main__": main()
