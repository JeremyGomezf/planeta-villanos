"""De un punto de la bola al mapa plano: qué continente es, dónde cae y qué hay ahí."""
import sys,os,numpy as np
AQUI=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[AQUI+"/../planeta"]
from scipy.ndimage import map_coordinates
from base import L,N,paso,mezcla,_tab
A=np.load(AQUI+"/acomodo.npz",allow_pickle=True); R=float(A["R"]); M=A["M"]; CEN=A["cen"]; RAD=A["rad"]; U=[str(u) for u in A["U"]]; B=A["B"]; NB=len(U)
MARGEN=170.   # hasta dónde llega el mar propio de un continente
def ruido3(p,seed):
    """Ruido suave en el espacio, para lo que va por toda la bola."""
    t,_,_=_tab(seed); g=np.random.default_rng(seed+77).normal(size=(256,3)).astype(np.float32); g/=np.linalg.norm(g,axis=1)[:,None]; i=np.floor(p).astype(np.int32); f=(p-i).astype(np.float32); w=f*f*f*(f*(6*f-15)+10); s=0
    for a in (0,1):
        for b in (0,1):
            for c in (0,1): h=t[(t[(t[(i[...,0]+a)&255]+i[...,1]+b)&255]+i[...,2]+c)&255]; d=f-np.array([a,b,c],np.float32); s=s+(g[h]*d).sum(-1)*(w[...,0] if a else 1-w[...,0])*(w[...,1] if b else 1-w[...,1])*(w[...,2] if c else 1-w[...,2])
    return s*1.5
def plano(v,b):
    """Coordenadas planas de las direcciones v vistas desde el continente b."""
    q=v@M[b]; c=np.clip(q[...,1],-1,1); s=np.sqrt(np.maximum(1-c*c,1e-12)); k=np.arccos(c)/s*R; return CEN[b][0]+q[...,0]*k, CEN[b][1]+q[...,2]*k
def toma(m,x,z,orden=1): return map_coordinates(m,[(z+L)/4,(x+L)/4],order=orden,mode="nearest")
def cerca(v,extra=0.):
    """Continentes que pueden tocar un conjunto de direcciones."""
    c=v.reshape(-1,3).mean(0); c/=np.linalg.norm(c); r=np.arccos(np.clip(v.reshape(-1,3)@c,-1,1)).max(); a=np.arccos(np.clip(M[:,:,1]@c,-1,1)); return [b for b in range(NB) if a[b]<r+(RAD[b]+MARGEN+extra)/R]
def prepara():
    """Del reparto plano: de qué continente es cada punto y cuánto le falta para el mar de otro."""
    f=AQUI+"/duenos.npz"
    if os.path.exists(f): return np.load(f)
    g=np.load(AQUI+"/../planeta/geo.npz"); P=A["P"]; Rk=A["Rk"]; wx,wz=g["wx"],g["wz"]; D=np.full((NB,)+wx.shape,1e9,np.float32)
    for k in range(len(P)): D[B[k]]=np.minimum(D[B[k]],np.hypot(wx-P[k,0],wz-P[k,1])-Rk[k])
    o=np.sort(D,0)[:2]; q=D.argmin(0).astype(np.uint8); np.savez(f,due=q,k1=o[0].astype(np.float32),mar=((o[1]-o[0])/2).astype(np.float32)); return np.load(f)
