"""Relieve de la isla: alturas cada 2 studs y material cada 4. Mar en y=0. +X este, +Z sur."""
import numpy as np, os, time
from scipy.ndimage import gaussian_filter, zoom
N=512; e=np.arange(N)*2.-511; X,Z=np.meshgrid(e,e)
def perlin(x,y,seed):
    r=np.random.default_rng(seed); p=r.permutation(256); a=r.uniform(0,2*np.pi,256); gx,gy=np.cos(a),np.sin(a)
    xi=np.floor(x).astype(np.int32); yi=np.floor(y).astype(np.int32); fx=x-xi; fy=y-yi
    def g(ox,oy): h=p[(p[(xi+ox)&255]+yi+oy)&255]; return gx[h]*(fx-ox)+gy[h]*(fy-oy)
    u=fx*fx*fx*(fx*(6*fx-15)+10); v=fy*fy*fy*(fy*(6*fy-15)+10); a0=g(0,0); a1=g(0,1)
    return ((a0+(g(1,0)-a0)*u)*(1-v)+(a1+(g(1,1)-a1)*u)*v)*1.42
def capa(lam,seed):
    """Ruido de una sola escala (studs), calculado en una rejilla tan gruesa como se pueda."""
    f=f"capas/{lam:.3f}_{seed}.npy"
    if os.path.exists(f): return np.load(f)
    r=_capa(lam,seed); os.makedirs("capas",exist_ok=True); np.save(f,r.astype(np.float32)); return r
def _capa(lam,seed):
    p=8 if lam>=72 else 4 if lam>=30 else 2; c=np.arange(1024//p)*float(p)-512+p/2; x,z=np.meshgrid(c,c); r=perlin(x/lam,z/lam,seed)
    return r if p==2 else zoom(r,p//2,order=3,mode="nearest",grid_mode=True)
def fbm(lam,o,seed,g=.5):
    s=0;a=1;t=0
    for i in range(o): s=s+a*capa(lam/2.03**i,seed*100+i); t+=a; a*=g
    return s/t
def cresta(lam,o,seed):
    s=0;a=1;t=0;w=1
    for i in range(o): n=1-np.abs(capa(lam/2.07**i,seed*100+i)); n=n*n*w; w=np.clip(n*1.6,0,1); s=s+a*n; t+=a; a*=.5
    return s/t
def paso(a,b,v): t=np.clip((v-a)/(b-a),0,1); return t*t*(3-2*t)
def mezcla(a,b,t): return a+(b-a)*t
def linea(X,Z,P):
    P=np.array(P,float); D=np.full(X.shape,1e9); V=[np.zeros(X.shape) for _ in range(P.shape[1]-2)]; L=np.zeros(X.shape)
    for a,b in zip(P[:-1],P[1:]):
        dx,dz=b[0]-a[0],b[1]-a[1]; t=np.clip(((X-a[0])*dx+(Z-a[1])*dz)/(dx*dx+dz*dz),0,1)
        d=np.hypot(X-a[0]-t*dx,Z-a[1]-t*dz); m=d<D; D=np.where(m,d,D); L=np.where(m,dx*(Z-a[1])-dz*(X-a[0]),L)
        for k in range(len(V)): V[k]=np.where(m,a[k+2]+(b[k+2]-a[k+2])*t,V[k])
    return D,V,L
def erosion(h,mapa,gotas=27000,pasos=32,seed=5,lote=900):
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
CENTRO=(0,18)
SENDA=[(22,214,3),(16,160,10.5),(-6,96,15),(-40,40,16),(-88,8,17),(-126,-26,21),(-122,-58,28),(-98,-72,33.5),(-66,-90,36),(-36,-108,38)]
ARROYO=[(44,-132,30),(72,-92,18.5),(104,-52,14.4),(116,-4,11.2),(130,34,6),(158,58,-1.5),(186,70,-8)]
def alturas():
    wx=X+34*fbm(150,3,1)+7*fbm(34,2,51); wz=Z+34*fbm(150,3,2)+7*fbm(34,2,52); k=22.
    lob=[(-10,6,176,1,1.02),(-168,40,72,1.15,.8),(112,-108,112,1,1),(-96,-120,110,1.1,.9),(70,150,74,.9,1.1),(168,132,34,1.3,.8)]
    s=k*np.log(sum(np.exp((r-np.hypot((wx-x)/a,(wz-z)/b))/k) for x,z,r,a,b in lob))
    for x,z,r in ((196,66,62),(-92,226,58),(14,-268,46)): s=-k*np.log(np.exp(-s/k)+np.exp(-(np.hypot(wx-x,wz-z)-r)/k))   # entrantes de mar
    norte=paso(30,-120,Z+40*fbm(120,2,4)+.12*X)
    tierra=mezcla(15.2*paso(-6,104,s)+.05*np.clip(s,0,30),(22+8*fbm(70,3,6))*paso(-3,26,s),norte); hondo=-np.minimum(s,0)
    h=np.where(s>0,tierra,np.maximum(-mezcla(.1*hondo*np.clip(.5+hondo/130,0,1.7),5+.17*hondo,norte*paso(0,16,hondo)),-28-2*fbm(60,2,5)))
    dentro=paso(0,42,s); h=h+dentro*(6*fbm(90,4,7)+1.1*fbm(24,3,8))
    for x,z,a,r in ((150,-22,13,54),(-158,56,11,46),(66,150,7,40)): h=h+a*np.exp(-(np.hypot(wx-x,wz-z)/r)**2)*dentro    # lomas
    D,(alto,ancho),L=linea(wx,wz,[(-196,-14,20,30),(-158,-88,64,44),(-74,-158,102,54),(18,-176,64,44),(70,-172,22,30)])
    D2,(al2,an2),_=linea(wx,wz,[(120,-140,46,33),(166,-104,26,26)]); rug=cresta(92,5,9)
    h=h+(alto*np.exp(-(D/(ancho*np.where(L>0,.8,1.08)))**1.9)+al2*np.exp(-(D2/an2)**2))*(.55+.72*rug)*dentro
    e1=13+3*fbm(130,2,10); q=(h+3.4*fbm(40,3,11))/e1; h=mezcla(h,(np.floor(q)+paso(.2,.8,q%1))*e1,.6*paso(25,44,h)*dentro)   # estratos
    dc=np.hypot(X-CENTRO[0]+22*fbm(80,3,12),(Z-CENTRO[1])*1.05+22*fbm(80,3,13)); libre=paso(88,130,dc)*dentro
    m=erosion(h/2,libre*paso(15,38,h)+1e-9)*2; h=h+gaussian_filter(np.clip(m-h,-9,6),.6)*libre
    dm,(ym,rm),_=linea(X+10*fbm(30,3,14),Z+10*fbm(30,3,15),[(-108,-70,33,7),(-70,-92,36,17),(-34,-112,38.5,12),(-6,-124,41,5)]); h=mezcla(h,ym+1.1*fbm(20,2,16),paso(rm+7,rm,dm))   # repisa
    llano=15.4+1.6*fbm(64,3,17)+.35*fbm(15,2,18); h=mezcla(h,llano,paso(108,70,dc))
    da,(ya,),_=linea(X+30*fbm(74,3,25),Z+30*fbm(74,3,26),ARROYO); h=mezcla(h,np.minimum(h,ya+.022*da*da+.6*fbm(12,2,27)),paso(30,6,da)*paso(-14,10,s))
    ds,(yc,),_=linea(X+10*fbm(44,3,19),Z+10*fbm(44,3,20),SENDA); h=mezcla(h,yc,paso(16,4,ds)*paso(58,90,dc)*paso(4,26,s))
    h=h+1.7*fbm(9,3,21)*paso(.7,1.5,np.hypot(*np.gradient(gaussian_filter(h,1)))/2)   # roca quebrada
    for x,z,a,r in ((-268,-70,31,12),(-251,-38,14,8),(236,-150,25,11),(256,-128,10,7),(-196,172,8,9),(232,150,12,8)):   # farallones
        d=np.hypot(X-x+8*fbm(16,3,22),Z-z+8*fbm(16,3,23)); h=np.maximum(h,mezcla(-30,a+4*fbm(9,2,24),paso(r*1.8,r*.55,d)))
    return h,dc,ds,da,s
def materiales(h,dc,ds,da,s):
    c=lambda a:a.reshape(256,2,256,2).mean((1,3)); H=c(h); gy,gx=np.gradient(gaussian_filter(h,.8)); P=c(np.hypot(gx,gy))/2; x,z=c(X),c(Z)
    n1=c(fbm(58,4,40)); n2=c(fbm(17,3,41)); n3=c(fbm(110,3,42)); dcc,dss,daa,ss=c(dc),c(ds),c(da),c(s)
    zonas=sum(w*np.exp(-(((x-a)/r)**2+((z-b)/r)**2)) for a,b,r,w in ((150,-18,70,.75),(92,112,46,.6),(-150,48,56,.65),(-112,-6,40,.35),(22,-122,58,.5),(112,-84,52,.6),(-60,128,40,.4)))
    F=np.clip(zonas+.75*n3+.25*n1,0,1)*paso(84,102,dcc)*paso(26,46,ss)*paso(.66,.44,P)*paso(6,12,dss)*paso(7,14,daa)*paso(64,50,H)
    M=np.full(H.shape,1); M[(n1+.5*n2)>.1]=2
    M[(F+.35*n2)>.42]=2; M[(F+.55*n2+.2*n1)>.72]=3
    M[P>.5+.18*n2]=2; M[P>.64+.22*n2]=3; r=P>.82+.25*n2; M[r]=6; M[r&(n1-.4*n2>.14)]=7; M[(H>60+12*n2)&(M<6)&(n2>-.15)]=6
    o=2.4*n2+1.3*n1; M[(H<4+o)&(P<.75)]=5; M[(H>=4+o)&(H<5.4+o)&(P<.6)&(n1>.02)]=3; M[(H<-1)&(P>=.75)]=6
    M[(daa<4.2+3*n2)&(H>3.4)&(P<.8)]=3; M[(daa<2+3*n2)&(H>2.2)&(P<.8)]=4
    M[(dss<3.2+2.4*n2)&(H>3.6)&(P<.8)]=3
    return M,H,P,F
if __name__=="__main__":
    t=time.time(); h,dc,ds,da,s=alturas(); M,H,P,F=materiales(h,dc,ds,da,s)
    np.savez("isla.npz",h=h.astype(np.float32),M=M.astype(np.uint8),F=F,H=H,P=P,dc=dc[::2,::2],ds=ds[::2,::2],da=da[::2,::2],s=s[::2,::2])
    from PIL import Image
    COL=np.array([[0,0,0],[106,127,63],[115,132,74],[102,92,59],[58,46,36],[190,172,132],[118,120,118],[96,104,104]],float)
    gy,gx=np.gradient(h/2); n=np.dstack([-gx,np.ones_like(h),-gy]); n/=np.linalg.norm(n,axis=2,keepdims=True); L=np.array([-.55,.62,-.56]); luz=np.clip((n*L/np.linalg.norm(L)).sum(2),0,1)*.85+.28
    c=COL[np.kron(M,np.ones((2,2),int))]*luz[...,None]; w=h<0; f=np.clip(1+h[w]/14,.12,.8)[:,None]; c[w]=c[w]*f+np.array([38,78,92])*(1-f)
    Image.fromarray(np.clip(c,0,255).astype(np.uint8)[90:422,90:422]).resize((830,830)).save("arriba.png")
    pr=dc<70; gy,gx=np.gradient(h); g=np.hypot(gx,gy)/2
    print(round(time.time()-t,1),"s | alto",round(h.max(),1),"| pradera",np.round(np.percentile(h[pr],[0,50,100]),1),"pendiente media",round(g[pr].mean(),3),"p99",round(np.percentile(g[pr],99),3),"| tierra",round((h>0).sum()*4/1e3),"mil studs2")
