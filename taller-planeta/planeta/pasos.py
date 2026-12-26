"""Abre un paso natural entre cada par de tierras vecinas."""
from base import *; from scipy.ndimage import map_coordinates,gaussian_filter1d
SOLO={"refugio":{"rota"}}   # el valle escondido solo tiene una entrada
def _mira(A,x,z): return map_coordinates(A,[(np.asarray(z)+L)/4,(np.asarray(x)+L)/4],order=1,mode="nearest")
def abre(H,s,K,P,R,C,X,Z):
    H=H.copy(); cam=np.full(H.shape,99.,np.float32); n=0
    for a in range(len(K)):
        for b in range(a+1,len(K)):
            d=P[b]-P[a]; D=np.hypot(*d)
            if C[a]!=C[b] or D>R[a]+R[b]+16: continue
            if any((K[x] in SOLO and K[y] not in SOLO[K[x]]) for x,y in ((a,b),(b,a))): continue
            e=d/D; t=np.array([-e[1],e[0]]); m=P[a]+e*(D*R[a]/(R[a]+R[b])); q=np.linspace(-150,150,40); best=None
            for lado in range(-120,121,20):
                f=lado+22*np.sin(q/52+a+b*1.7)+9*np.sin(q/21+b); x=m[0]+e[0]*q+t[0]*f; z=m[1]+e[1]*q+t[1]*f; y=_mira(H,x,z); ss=_mira(s,x,z)
                c=np.abs(np.diff(gaussian_filter1d(y,1.5))).sum()+4*np.clip(26-ss,0,None).sum()+3*np.clip(5-y,0,None).sum()+.12*abs(lado)
                if best is None or c<best[0]: best=(c,x,z,y,ss)
            c,x,z,y,ss=best
            if ss.min()<8: continue
            y=np.maximum(y,4.5); lin=np.linspace(y[0],y[-1],40)
            for k in range(60):
                w=gaussian_filter1d(np.r_[np.full(8,y[0]),y,np.full(8,y[-1])],1.2+k*.12)[8:-8]
                if np.abs(np.diff(w)).max()<7.7*.42: break
            else: w=lin
            i0,i1=[int(np.clip((v+L)/4,0,N-1)) for v in (z.min()-50,z.max()+50)]; j0,j1=[int(np.clip((v+L)/4,0,N-1)) for v in (x.min()-50,x.max()+50)]; w_=np.s_[i0:i1,j0:j1]
            dd,(yy,),_,_=linea(X[w_]+4*fbm(X[w_],Z[w_],36,2,900),Z[w_]+4*fbm(X[w_],Z[w_],36,2,901),np.c_[x,z,w]); H[w_]=mezcla(H[w_],yy,paso(26,8,dd)); cam[w_]=np.minimum(cam[w_],dd); n+=1
    print("pasos",n); return H,cam
