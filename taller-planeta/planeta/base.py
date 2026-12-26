"""Ruido y formas para el relieve. Todo en studs; el mar está en 0; +X este, +Z sur."""
import numpy as np
L=2560; N=1281; EJE=np.arange(N)*4.-L
_p={}
def _tab(seed):
    if seed not in _p:
        r=np.random.default_rng(seed); a=r.uniform(0,2*np.pi,256); _p[seed]=(r.permutation(256).astype(np.int32),np.cos(a).astype(np.float32),np.sin(a).astype(np.float32))
    return _p[seed]
def perlin(x,y,seed):
    p,gx,gy=_tab(seed); xi=np.floor(x).astype(np.int32); yi=np.floor(y).astype(np.int32); fx=(x-xi).astype(np.float32); fy=(y-yi).astype(np.float32)
    def g(ox,oy): h=p[(p[(xi+ox)&255]+yi+oy)&255]; return gx[h]*(fx-ox)+gy[h]*(fy-oy)
    u=fx*fx*fx*(fx*(6*fx-15)+10); v=fy*fy*fy*(fy*(6*fy-15)+10); a0=g(0,0); a1=g(0,1)
    return ((a0+(g(1,0)-a0)*u)*(1-v)+(a1+(g(1,1)-a1)*u)*v)*1.42
def fbm(X,Z,lam,o,seed,g=.5):
    s=0;a=1.;t=0
    for i in range(o): l=lam/2.03**i; s=s+a*perlin(X/l+.37*i,Z/l+.71*i,seed*97+i); t+=a; a*=g
    return s/t
def cresta(X,Z,lam,o,seed):
    s=0;a=1.;t=0;w=1
    for i in range(o): l=lam/2.07**i; n=1-np.abs(perlin(X/l+.37*i,Z/l+.71*i,seed*97+i)); n=n*n*w; w=np.clip(n*1.6,0,1); s=s+a*n; t+=a; a*=.5
    return s/t
def paso(a,b,v): t=np.clip((v-a)/(b-a),0,1); return t*t*(3-2*t)
def mezcla(a,b,t): return a+(b-a)*t
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b+(a-b)*h-k*h*(1-h)
def smax(a,b,k): return -smin(-a,-b,k)
def escalones(h,e,duro=.35): q=h/e; f=q-np.floor(q); return (np.floor(q)+paso(.5-duro/2,.5+duro/2,f))*e
def celdas(X,Z,lam,seed,jit=.85,hexa=False):
    """Celdas al azar: distancia al centro más cercano, al segundo, tres números propios de la celda y su centro."""
    x,z=X/lam,Z/lam; xi=np.floor(x).astype(np.int32); zi=np.floor(z).astype(np.int32); p,_,_=_tab(seed); q=np.random.default_rng(seed+5).random((256,5)).astype(np.float32)
    d1=np.full(X.shape,1e9,np.float32); d2=d1.copy(); I=np.zeros(X.shape,np.int32); CX=np.zeros(X.shape,np.float32); CZ=CX.copy()
    for dz in (-1,0,1):
        for dx in (-1,0,1):
            cx,cz=xi+dx,zi+dz; h=p[(p[cx&255]+cz)&255]; px=cx+.5+(q[h,0]-.5)*jit+(.5*(cz&1) if hexa else 0); pz=cz+.5+(q[h,1]-.5)*jit
            d=np.hypot(px-x,(pz-z)*(.866 if hexa else 1)); m=d<d1; d2=np.where(m,d1,np.minimum(d2,d)); I=np.where(m,h,I); CX=np.where(m,px,CX); CZ=np.where(m,pz,CZ); d1=np.where(m,d,d1)
    return d1*lam,d2*lam,q[I,2],q[I,3],q[I,4],CX*lam,CZ*lam
def linea(X,Z,P):
    """Distancia a un camino quebrado, sus valores extra interpolados, el lado y cuánto se ha avanzado."""
    P=np.array(P,float); D=np.full(X.shape,1e9); V=[np.zeros(X.shape) for _ in range(P.shape[1]-2)]; lado=np.zeros(X.shape); av=np.zeros(X.shape); ac=0
    for a,b in zip(P[:-1],P[1:]):
        dx,dz=b[0]-a[0],b[1]-a[1]; l=np.hypot(dx,dz)+1e-9; t=np.clip(((X-a[0])*dx+(Z-a[1])*dz)/(l*l),0,1); d=np.hypot(X-a[0]-t*dx,Z-a[1]-t*dz); m=d<D
        D=np.where(m,d,D); lado=np.where(m,dx*(Z-a[1])-dz*(X-a[0]),lado); av=np.where(m,ac+t*l,av); ac+=l
        for k in range(len(V)): V[k]=np.where(m,a[k+2]+(b[k+2]-a[k+2])*t,V[k])
    return D,V,np.sign(lado),av
def crater(d,R,prof,labio): t=d/R; return np.where(t<1,-prof*(1-t*t)+labio*t**6,0)+np.where(t>=1,labio*np.exp(-((t-1)/.22)**1.3),0)
def oleaje(X,Z,lam,amp,ang,seed):
    u=(X*np.cos(ang)+Z*np.sin(ang))/lam+.55*fbm(X,Z,lam*2.6,2,seed)+.12*fbm(X,Z,lam*.7,2,seed+1); t=u-np.floor(u)
    return amp*np.where(t<.7,paso(-.15,.72,t),1-paso(.69,1.0,t))*(.65+.5*fbm(X,Z,lam*3.1,2,seed+2))
def erosion(h,mapa,gotas,pasos=30,seed=5,lote=2500):
    """Gotas de lluvia que bajan arrastrando tierra. h en unidades de casilla."""
    r=np.random.default_rng(seed); n=h.shape[0]; H=h.astype(float).ravel(); pr=(mapa/mapa.sum()).ravel(); I=r.choice(n*n,gotas,p=pr)
    for l in range(gotas//lote):
        i=I[l*lote:(l+1)*lote]; y=np.clip(i//n+r.random(lote),1,n-3); x=np.clip(i%n+r.random(lote),1,n-3)
        vx=np.zeros(lote);vy=np.zeros(lote);carga=np.zeros(lote);vel=np.ones(lote);agua=1.
        for _ in range(pasos):
            xi=x.astype(int);yi=y.astype(int);fx=x-xi;fy=y-yi;k=yi*n+xi; a,b,c,d=H[k],H[k+1],H[k+n],H[k+n+1]
            gx=(b-a)*(1-fy)+(d-c)*fy; gy=(c-a)*(1-fx)+(d-b)*fx; w=((1-fx)*(1-fy),fx*(1-fy),(1-fx)*fy,fx*fy); h0=a*w[0]+b*w[1]+c*w[2]+d*w[3]
            vx=vx*.35-gx*.65; vy=vy*.35-gy*.65; m=np.hypot(vx,vy)+1e-6; vx/=m; vy/=m
            nx=np.clip(x+vx,1,n-3);ny=np.clip(y+vy,1,n-3);xj=nx.astype(int);yj=ny.astype(int);ex=nx-xj;ey=ny-yj;j=yj*n+xj
            dh=np.clip(H[j]*(1-ex)*(1-ey)+H[j+1]*ex*(1-ey)+H[j+n]*(1-ex)*ey+H[j+n+1]*ex*ey-h0,-3,3); cap=np.clip(-dh,.01,2)*vel*agua*2.2
            q=np.where(dh>0,np.minimum(dh,carga),np.where(carga>cap,(carga-cap)*.3,-np.minimum((cap-carga)*.25,np.maximum(-dh,0)*.5))); q=np.clip(q,-.12,.12); carga-=q
            H+=np.bincount(np.concatenate((k,k+1,k+n,k+n+1)),np.concatenate([q*v for v in w]),n*n)
            vel=np.sqrt(np.clip(vel*vel-dh*.6,.01,16)); agua*=.97; x,y=nx,ny
    return H.reshape(n,n)
