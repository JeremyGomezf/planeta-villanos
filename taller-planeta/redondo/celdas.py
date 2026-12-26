"""Pasa el planeta redondo a celdas de 4 studs, por cubos de 32, y lo guarda comprimido en paquetes para Studio.
celdas.py            todo
celdas.py mide       cuenta cubos y tiempos sin guardar"""
import os; os.environ.update({k:"1" for k in ("OPENBLAS_NUM_THREADS","MKL_NUM_THREADS","OMP_NUM_THREADS")})   # un hilo por proceso: si no, se estorban
import sys,time,struct,base64,glob,numpy as np; from compression import zstd; from concurrent.futures import ProcessPoolExecutor
from globo import *; from materiales import CAPAS,ARENA,TIERRA,ROCA; from scipy.ndimage import distance_transform_edt,maximum_filter,minimum_filter
T=32; FONDO=-29.; PISO=-38.; D=None; W=None; SUELO=3.; MAR=1.   # lo que sube la superficie sobre lo pedido: así quedaba en el mapa plano
TAB=np.zeros((256,16),np.uint8); TAB[:]=np.arange(256)[:,None]
for k,v in CAPAS.items(): TAB[k]=v
def alista():
    """Mapas planos listos para tomar valores en cualquier punto."""
    f=AQUI+"/listo.npz"; d=np.load(AQUI+"/../planeta/voz.npz"); H=d["H"].astype(np.float32); o=dict(H=H,M=d["M"],B=d["B"],SM=d["SM"],SB=d["SB"],SE=d["SE"],capa=d["capa"].astype(np.float32))
    gz,gx=np.gradient(H,4.); o["G"]=np.sqrt(1+gx*gx+gz*gz).astype(np.float32)
    for a,on in(("V","onV"),("S","onS")):
        m=d[on]; lejos=(distance_transform_edt(~m)*4).astype(np.float32); o[a+"t"]=np.where(m,(d[a+"1"]-d[a+"0"])/2,-.7*np.minimum(lejos,60)).astype(np.float32); o[a+"m"]=((d[a+"1"]+d[a+"0"])/2).astype(np.float32); o[a+"on"]=(lejos<14)
    # lo más alto y lo más hondo que puede tocar un cubo, para saltarse los vacíos
    alto=np.maximum(H,np.where(d["onS"],d["S1"],-99)); hondo=np.minimum(np.where(d["onV"],d["V0"]-12,PISO),H-12); o["techo"]=maximum_filter(alto,61)[::8,::8].astype(np.float32); o["sotano"]=minimum_filter(hondo,61)[::8,::8].astype(np.float32)
    np.savez(f,**o)
def carga():
    global D,W
    if D is None: d=np.load(AQUI+"/listo.npz"); D={k:d[k] for k in d.files}; w=prepara(); W={k:w[k] for k in w.files}
_c=(np.arange(T)+.5)*4
CX,CY,CZ=np.meshgrid(_c,_c,_c,indexing="ij"); CUBO=np.stack([CX,CY,CZ],-1).reshape(-1,3).astype(np.float64)
_g=np.stack(np.meshgrid(*[np.arange(9)*16.]*3,indexing="ij"),-1); _w=np.zeros((T,9)); _k=(np.arange(T)+.5)/4
for i in range(T): _j=min(int(_k[i]),7); _w[i,_j]=1-(_k[i]-_j); _w[i,_j+1]=_k[i]-_j
def ruido(a,lam,seed):   # es suave: basta calcularlo cada 16 studs
    n=ruido3((_g+a)/lam,seed); n=np.tensordot(_w,n,(1,0)); n=np.tensordot(_w,n,(1,1)).transpose(1,0,2); return np.tensordot(n,_w,(2,1)).reshape(-1)
def lleno(s,q,v):
    """Cuánto llenar cada celda para que Roblox dibuje la superficie lisa: lo que falta hasta ella por el eje que más mira afuera."""
    F=np.full(T**3,np.nan,np.float32); F[q]=s; F=F.reshape(T,T,T); G=[]
    for e in range(3):
        d=np.diff(F,axis=e); z=np.full_like(np.take(F,[0],e),np.nan); a,b=np.concatenate([d,z],e),np.concatenate([z,d],e); a,b=np.where(np.isnan(a),b,a),np.where(np.isnan(b),a,b); G.append(((a+b)/8).reshape(-1)[q])
    G=np.stack(G,-1); n=np.sqrt((G*G).sum(-1)); mal=~(n>.25); G=np.where(mal[:,None],-v,G); n=np.where(mal,1,n); m=np.abs(G).max(-1)/n
    return (s/np.clip(n,.6,1.6)+SUELO)/(4*m)
def cubo(o):
    """Un cubo de 32 celdas: material, suelo y agua. Devuelve None si queda vacío."""
    carga(); a=np.array(o)*T*4.; c=a+T*2; c/=np.linalg.norm(c); te,so=4.,PISO
    for b in cerca(c[None],112): x,z=plano(c[None],b); x,z=np.clip(x,-L,L),np.clip(z,-L,L); te=max(te,float(map_coordinates(D["techo"],[(z+L)/32,(x+L)/32],order=0,mode="nearest")[0])); so=min(so,float(map_coordinates(D["sotano"],[(z+L)/32,(x+L)/32],order=0,mode="nearest")[0]))
    p=CUBO+a; r=np.sqrt((p*p).sum(1)); alt=r-R; q=np.nonzero((alt>so-8)&(alt<te+8))[0]
    if not len(q): return None
    p,r,alt=p[q],r[q],alt[q]; v=p/r[:,None]; f0=(FONDO+4.5*ruido(a,95,41)[q]).astype(np.float32); h=np.full(len(q),-999.,np.float32); g=np.ones(len(q),np.float32); m=np.where(ruido(a,60,43)[q]>.12,TIERRA,ARENA).astype(np.int32); b_=np.full(len(q),ROCA); mejor=np.zeros(len(q),np.float32)
    cv=np.full(len(q),-99.,np.float32); sl=cv.copy(); s1=cv.copy(); sm=np.zeros(len(q),np.int32); sb=sm.copy(); se=np.zeros(len(q),bool); capa=np.zeros(len(q),np.float32); base=PISO
    for b in cerca(v):
        x,z=plano(v,b); i=np.floor((z+L)/4).astype(int); j=np.floor((x+L)/4).astype(int); ok=(i>=0)&(j>=0)&(i<N-1)&(j<N-1); i=np.clip(i,0,N-2); j=np.clip(j,0,N-2); ok&=W["due"][i,j]==b
        if not ok.any(): continue
        t=ok*paso(150,95,toma(W["k1"],x,z))*paso(0,30,toma(W["mar"],x,z)); a=t>0
        if not a.any(): continue
        k=np.nonzero(a)[0]; xx,zz,tt=x[k],z[k],t[k].astype(np.float32); hb=mezcla(f0[k],toma(D["H"],xx,zz),tt); gb=mezcla(1.,toma(D["G"],xx,zz),tt); sube=hb>h[k]; h[k]=np.where(sube,hb,h[k]); g[k]=np.where(sube,gb,g[k]); w=tt>mejor[k]; kk=k[w]; mejor[kk]=tt[w]; ii,jj=i[kk],j[kk]
        m[kk]=D["M"][ii,jj]; b_[kk]=D["B"][ii,jj]; se[kk]=D["SE"][ii,jj]&(tt[w]>.6); capa[kk]=D["capa"][ii,jj]
        for n,sal in(("V",cv),("S",sl)):
            on=D[n+"on"][ii,jj]
            if on.any(): c=kk[on]; X,Z=x[c],z[c]; to=toma(D[n+"t"],X,Z); mi=toma(D[n+"m"],X,Z); sal[c]=to-np.abs(alt[c]-mi)
            if n=="S" and on.any(): s1[c]=mi+np.maximum(to,0); sm[c]=D["SM"][ii[on],jj[on]]; sb[c]=D["SB"][ii[on],jj[on]]
            if n=="V" and on.any(): base=min(base,float((mi-np.maximum(to,0)).min())-10)
    # donde no hay tierra queda el fondo del mar; un pozo sí puede ser más hondo que él
    h=np.where(h<-900,f0,h); base=min(base,float(h.min())-10); s=np.minimum((h-alt)/g,60); suelo=s.copy(); s=np.where(cv>-90,np.minimum(s,-cv),s); hondo=alt-base; s=np.minimum(s,hondo+4); s=np.maximum(s,np.where(alt>base,sl,-99))
    o_=np.clip(np.round(lleno(s.astype(np.float32),q,v)*64),0,64).astype(np.uint8); mat=np.where(alt>h-5,m,b_); losa=(sl>suelo)&(sl>-4)&(sm>0); mat=np.where(losa,np.where(alt>s1-5,sm,sb),mat); mat=TAB[mat,np.floor((alt+capa)/5.5).astype(int)%16]; mat=np.where(o_>0,mat,0).astype(np.uint8)
    moja=(alt<4)&~se&(alt>h-9)&(alt>base); ag=np.where(moja,np.clip(np.round((MAR+2*v[:,1]-alt)/(4*np.abs(v).max(-1))*64),0,64),0).astype(np.uint8)
    if not o_.any() and not ag.any(): return None
    V=np.zeros((3,T**3),np.uint8); V[0,q],V[1,q],V[2,q]=mat,o_,ag; f=V.reshape(3,T*T,T); uni=(f==f[...,:1]).all(-1); cab=np.where(uni,f[...,0],255).astype(np.uint8)
    return struct.pack("<hhh",*o)+cab.tobytes()+f[~uni].tobytes(),int(((o_>0)|(ag>0)).sum()),np.unique(mat).tolist(),float((h if not losa.any() else np.maximum(h,s1)).max())
def cubos():
    n=int(np.ceil((R+300)/(T*4))); L_=[]
    for x in range(-n,n):
        for y in range(-n,n):
            for z in range(-n,n):
                a=np.array([x,y,z])*T*4.; cer=np.linalg.norm(np.clip(0,a,a+T*4)); lej=np.linalg.norm(np.maximum(abs(a),abs(a+T*4)))
                if lej>R-118 and cer<R+260: L_.append((x,y,z))
    return L_
def main():
    t=time.time(); alista(); prepara(); L_=cubos(); print("cubos por mirar",len(L_),round(time.time()-t,1),"s",flush=True)
    with ProcessPoolExecutor(5) as e: S=[(o,s) for o,s in zip(L_,e.map(cubo,L_,chunksize=24)) if s]
    us=sorted(set(q for _,s in S for q in s[2])); print("cubos",len(S),"celdas %.1f M"%(sum(s[1] for _,s in S)/1e6),"datos %.0f MB"%(sum(len(s[0]) for _,s in S)/1e6),"alto %.0f"%max(s[3] for _,s in S),round(time.time()-t,1),"s ranuras",us,flush=True)
    if "mide" in sys.argv: return
    os.makedirs(AQUI+"/paq",exist_ok=True); [os.remove(f) for f in glob.glob(AQUI+"/paq/*.txt")]; g=[[]]; n=0
    for o,s in sorted(S,key=lambda q:q[0]):
        if n+len(s[0])>9e6: g.append([]); n=0
        g[-1].append(s[0]); n+=len(s[0])
    with ProcessPoolExecutor(5) as e: C=list(e.map(aprieta,[b"".join(a) for a in g]))
    for i,c in enumerate(C): open(f"{AQUI}/paq/{i:02d}.txt","w").write(c)
    print("paquetes",len(C),"total %.1f MB"%(sum(map(len,C))/1e6),"mayor %.2f MB"%(max(map(len,C))/1e6),round(time.time()-t,1),"s")
def aprieta(b): return base64.b64encode(zstd.compress(b,level=15)).decode()
if __name__=="__main__": main()
