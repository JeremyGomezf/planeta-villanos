"""Junta todas las tierras: compone.py [clave ...] rehace solo esas y vuelve a unir."""
import sys,time,os,pickle,json; from motor import *; from concurrent.futures import ProcessPoolExecutor; from scipy.ndimage import gaussian_filter,map_coordinates,distance_transform_edt
P,R,C=lugares.acomoda(); K=[t[0] for t in lugares.T]; COSTA=[float(t[6]) for t in lugares.T]; AQUI=os.path.dirname(os.path.abspath(__file__))
def una(k):
    import importlib,recetas; q=Q(k,K[k],P[k,0],P[k,1],R[k],COSTA[k]); f=getattr(recetas,K[k],None)
    q.viste(); h=np.asarray(f(q) if f else 16+10*q.n(110,4,1),np.float32)
    if q.erosiona>0: ms=q.erosiona*(1-q.quieto)*paso(4,24,h)*(q.r<q.R+60); n0,n1_=h.shape; n_=max(n0,n1_); hh=np.pad(h,((0,n_-n0),(0,n_-n1_)),mode="edge"); mm=np.pad(ms,((0,n_-n0),(0,n_-n1_))); e=erosion(hh/4,mm+1e-9,int(14000*q.erosiona)//500*500,26,lote=500)*4; h=(h+gaussian_filter(np.clip(e-hh,-7,4),.5)[:n0,:n1_]*np.clip(ms*1.5,0,1)).astype(np.float32)
    pickle.dump((q.i0,q.i1,q.j0,q.j1,np.asarray(h,np.float32),{a:getattr(q,a) for a in ("V0","V1","S0","S1","SM","SB","seco","quieto","flora","cosas","edif","arenas","pal","capas","erosiona","cx","cz","R","clave")}),open(f"{AQUI}/t/{K[k]}.pkl","wb"),protocol=5); return K[k]
def geografia():
    f=AQUI+"/geo.npz"; s_=np.c_[P,R]
    if os.path.exists(f):
        g=np.load(f)
        if g["s_"].shape==s_.shape and np.allclose(g["s_"],s_): return g
    X,Z=np.meshgrid(EJE,EJE); wx=X+60*fbm(X,Z,420,2,1)+26*fbm(X,Z,140,2,2)+9*fbm(X,Z,46,2,3)+3*fbm(X,Z,17,2,8); wz=Z+60*fbm(X,Z,420,2,4)+26*fbm(X,Z,140,2,5)+9*fbm(X,Z,46,2,6)+3*fbm(X,Z,17,2,9)
    d1=np.full(X.shape,1e9,np.float32); d2=d1.copy(); i1=np.zeros(X.shape,np.int16); U=sorted(set(C)); K1=d1.copy(); K2=d1.copy()
    for u in U:
        m_=np.full(X.shape,1e9,np.float32)
        for k in np.nonzero(C==u)[0]:
            d=(np.hypot(wx-P[k,0],wz-P[k,1])-R[k]).astype(np.float32); a=d<d1; d2=np.where(a,d1,np.minimum(d2,d)); i1=np.where(a,k,i1); d1=np.minimum(d1,d); m_=np.minimum(m_,d)
        K2=np.where(m_<K1,K1,np.minimum(K2,m_)); K1=np.minimum(K1,m_)
    s=np.minimum((K2-K1)/2-(56+26*fbm(X,Z,300,2,7)),34-K1); np.savez(f,s_=s_,wx=wx.astype(np.float32),wz=wz.astype(np.float32),d1=d1,d2=d2,i1=i1.astype(np.uint8),s=s.astype(np.float32),b=(13+40*paso(-.3,.35,fbm(X,Z,380,2,11))).astype(np.float32),n1=fbm(X,Z,58,4,12).astype(np.float32),n2=fbm(X,Z,17,3,13).astype(np.float32),n3=fbm(X,Z,110,3,14).astype(np.float32),cala=fbm(X,Z,270,3,15).astype(np.float32),fondo=fbm(X,Z,90,3,16).astype(np.float32)); return np.load(f)
def main(solo):
    t0=time.time(); os.makedirs(AQUI+"/t",exist_ok=True); falta=[k for k in range(len(K)) if K[k]!="llegada" and (K[k] in solo or not os.path.exists(f"{AQUI}/t/{K[k]}.pkl") or "todo" in solo)]
    if len(falta)>3:
        with ProcessPoolExecutor(7) as e: list(e.map(una,falta))
    else: [una(k) for k in falta]
    print("recetas",len(falta),round(time.time()-t0,1),"s",flush=True); g=geografia(); wx,wz,d1,d2,i1,s,b=(g[a] for a in ("wx","wz","d1","d2","i1","s","b")); print("geografía",round(time.time()-t0,1),"s",flush=True)
    H=np.zeros((N,N),np.float32); W=H.copy(); CO=H.copy(); PR=H.copy(); QU=H.copy(); ER=H.copy(); Vs={a:np.full((N,N),v,np.float32) for a,v in (("V0",999),("V1",-999),("S0",999),("S1",-999))}; SM=np.zeros((N,N),np.uint8); SB=SM.copy(); SE=np.zeros((N,N),bool); T={}
    for k,c in enumerate(K):
        if c=="llegada": continue
        i0,i1_,j0,j1,h,o=pickle.load(open(f"{AQUI}/t/{c}.pkl","rb")); T[k]=(i0,i1_,j0,j1,h,o); w_=np.s_[i0:i1_,j0:j1]; d=(np.hypot(wx[w_]-P[k,0],wz[w_]-P[k,1])-R[k]); m_=np.where(i1[w_]==k,d2[w_]-d,d1[w_]-d); bb=b[w_]; p=paso(-bb,bb,m_)*(d<140)
        H[w_]+=p*h; W[w_]+=p; CO[w_]+=p*COSTA[k]; PR[w_]+=p*(c in lugares.PROPIAS); QU[w_]=np.maximum(QU[w_],o["quieto"]*(p>.5)); ER[w_]+=p*o["erosiona"]
        mio=i1[w_]==k
        for a in ("V0","S0"): v=o[a]; Vs[a][w_]=np.where(v<900,np.minimum(Vs[a][w_],v),Vs[a][w_])
        for a in ("V1","S1"): v=o[a]; Vs[a][w_]=np.where(v>-900,np.maximum(Vs[a][w_],v),Vs[a][w_])
        x=o["S1"]>-900; SM[w_]=np.where(x,o["SM"],SM[w_]); SB[w_]=np.where(x,o["SB"],SB[w_]); SE[w_]|=o["seco"]&mio
    W=np.maximum(W,1e-6); H/=W; CO/=W; PR/=W; ER/=W
    # costa: playa o acantilado, con calas
    ce=np.clip(CO*1.35-1.7*paso(.12,.42,g["cala"])+.25*g["n3"],0,1); X,Z=np.meshgrid(EJE,EJE); fuera=np.maximum(-s,0); fondo=-np.minimum(mezcla(.2*fuera+1.2,6+.4*fuera,ce),27+5*g["fondo"]); fondo=np.where((W>.5)&(H<0),np.minimum(fondo,H*paso(-60,-8,s)),fondo); sp=np.maximum(s,0)
    playa=np.minimum(H,.085*sp+.0011*sp*sp+1.4*g["n1"]*paso(0,30,sp)); roca=mezcla(-7.,H,paso(-2,13+5*g["n2"],s)); tierra=np.where(H>0,mezcla(playa,roca,paso(.2,.62,ce)),H); normal=np.where(s>0,tierra,fondo)
    prop=mezcla(-27-5*g["fondo"],np.maximum(H,-30),paso(-14,34,s)); H=mezcla(normal,prop,paso(.4,.6,PR))
    # pasos: por dónde se cruza de una tierra a la vecina
    import pasos; H,cam=pasos.abre(H,s,K,P,R,C,X,Z); print("unión y pasos",round(time.time()-t0,1),"s",flush=True)
    import muro; ex=muro.levanta(H,s,Vs,X,Z,g)
    np.savez(AQUI+"/mundo.npz",H=H,SM=SM,SB=SB,SE=SE,cam=cam,**Vs); import viste; viste.main(T,ex); print("listo",round(time.time()-t0,1),"s")
if __name__=="__main__": main(sys.argv[1:])
