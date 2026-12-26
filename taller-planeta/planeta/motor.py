"""Lo que usan todas las tierras: su ventana, ruido, caminos, cuevas, losas, ciudades y modelos."""
from base import *; from materiales import *; import materiales as m
import lugares
def _h(*a):   # número fijo entre 0 y 1 para unas coordenadas enteras
    x=0
    for k in a: x=(x*31+int(k)*7919+17)&0xffffffff; x^=x>>13; x=(x*0x5bd1e995)&0xffffffff; x^=x>>15
    return (x%100003)/100003
class Q:
    def __init__(s,k,clave,cx,cz,R,costa):
        s.k,s.clave,s.cx,s.cz,s.R,s.costa=k,clave,float(cx),float(cz),float(R),float(costa); s.S=(k+1)*41; m_=R+150
        s.i0=max(0,int((cz-m_+L)//4)); s.i1=min(N,int((cz+m_+L)//4)+2); s.j0=max(0,int((cx-m_+L)//4)); s.j1=min(N,int((cx+m_+L)//4)+2)
        s.X,s.Z=np.meshgrid(EJE[s.j0:s.j1],EJE[s.i0:s.i1]); s.u=s.X-s.cx; s.v=s.Z-s.cz; s.r=np.hypot(s.u,s.v); s.a=np.arctan2(s.v,s.u); s.rng=np.random.default_rng(s.S)
        w1,w2=s.n(120,3,90),s.n(120,3,91); s.w1,s.w2=w1,w2; s.U=s.u+26*w1; s.V=s.v+26*w2; s.rr=np.hypot(s.U,s.V)
        s.capas=[]; s.pal=dict(llano=(PASTO,HOJAS,TIERRA),ladera=TIERRA,roca=ROCA,base=ROCA,playa=ARENA,nieve=None,empina=(.55,.85),orilla=4.5); s.V0=np.full(s.X.shape,999.,np.float32); s.V1=np.full(s.X.shape,-999.,np.float32); s.S0=s.V0.copy(); s.S1=s.V1.copy(); s.SM=np.zeros(s.X.shape,np.uint8); s.SB=s.SM.copy()
        s.seco=np.zeros(s.X.shape,bool); s.quieto=np.zeros(s.X.shape,np.float32); s.flora=[]; s.cosas=[]; s.edif=[]; s.arenas=[]; s.duro=None; s.erosiona=0.; s.pmat=None
    def n(s,lam,o=3,k=0,g=.5): return fbm(s.X,s.Z,lam,o,s.S*13+k,g)
    def c(s,lam,o=4,k=0): return cresta(s.X,s.Z,lam,o,s.S*13+k)
    def viste(s,**k): s.pal.update(k)
    def pinta(s,mask,mat): s.capas.append((mask,mat))
    def flor(s,t,n,e=(.8,1.2),p=(0,.5),h=(4,400),mask=None,grupo=0,sep=8,**k): s.flora.append(dict(t=t,n=n,e=e,p=p,h=h,mask=mask,grupo=grupo,sep=sep,**k))
    def pon(s,t,u,v,e=1.,giro=0.,hunde=0.,x=0.,z=0.,y=None,en="suelo",**k): s.cosas.append(dict(t=t,x=s.cx+u,z=s.cz+v,e=e,g=giro,s=hunde,rx=x,rz=z,y=y,en=en,**k))
    def alt(s,h,u,v):
        i=int(round((s.cz+v+L)/4))-s.i0; j=int(round((s.cx+u+L)/4))-s.j0; return float(h[min(max(i,0),h.shape[0]-1),min(max(j,0),h.shape[1]-1)])
    def linea(s,P,tuerce=0,lam=60,k=70):
        x,z=s.u,s.v
        if tuerce: x=x+tuerce*s.n(lam,3,k); z=z+tuerce*s.n(lam,3,k+1)
        return linea(x,z,P)
    def senda(s,h,P,ancho=8,borde=9,tuerce=6,mat=None,fijo=True,lam=60):
        """Camino con su altura en cada punto (u,v,y): corta o rellena el terreno."""
        d,(y,),_,_=s.linea([p[:3] for p in P],tuerce,lam); t=paso(ancho+borde,ancho,d); h=mezcla(h,y+.4*s.n(16,2,60),t)
        if fijo: s.quieto=np.maximum(s.quieto,paso(ancho+borde,ancho,d))
        if mat is not None: s.pinta(d+3*s.n(14,2,61)<ancho*.8,mat)
        return h
    def llano(s,h,u,v,rad,y=None,borde=26,rug=1.2):
        d=np.hypot(s.u-u+14*s.n(60,3,62),s.v-v+14*s.n(60,3,63)); y=s.alt(h,u,v) if y is None else y; s.arenas.append((s.cx+u,s.cz+v,rad)); s.quieto=np.maximum(s.quieto,paso(rad+borde*.6,rad,d))
        return mezcla(h,y+rug*s.n(50,3,64),paso(rad+borde,rad*.92,d))
    def crateres(s,h,n,r0,r1,rm=None,hondo=.3,labio=.09,sep=1.1,k=0,donde=None):
        rng=np.random.default_rng(s.S+300+k); P=[]
        for _ in range(n*30):
            if len(P)>=n: break
            a=rng.uniform(0,2*np.pi); q=(rm or s.R*.92)*np.sqrt(rng.random()); u,v=q*np.cos(a),q*np.sin(a); R=r0*(r1/r0)**(rng.random()**1.8)
            if all(np.hypot(u-a_,v-b_)>(R+c_)*sep for a_,b_,c_ in P) and (donde is None or donde(u,v)): P.append((u,v,R))
        for u,v,R in P: d=np.hypot(s.u-u+R*.16*s.n(max(R*1.1,16),2,65),s.v-v+R*.16*s.n(max(R*1.1,16),2,66)); h=h+crater(d,R,R*hondo,R*labio)
        return h,P
    def cueva(s,P,tuerce=5,cuelga=0,mat=None):
        """Túnel por puntos (u,v,piso,radio,alto)."""
        d,(y,rad,al),_,_=s.linea(P,tuerce,46,72); t=np.clip(1-(d/rad)**2,0,1); on=d<rad; y=y+.8*s.n(18,2,73)
        techo=y+al*np.sqrt(t)*(1+.12*s.n(24,2,74))-(cuelga*np.clip(s.c(17,2,75)-.62,0,1)*3 if cuelga else 0); piso=y+(cuelga*.55*np.clip(s.c(19,2,76)-.7,0,1)*3 if cuelga else 0)+rad*.25*(1-np.sqrt(t))
        on=on&(techo>piso+2); s.V0=np.where(on,np.minimum(s.V0,piso),s.V0); s.V1=np.where(on,np.maximum(s.V1,techo),s.V1)
    def losa(s,on,abajo,arriba,mat,base=None):
        on=on&(arriba>abajo+3); s.S0=np.where(on,abajo,s.S0).astype(np.float32); s.S1=np.where(on,arriba,s.S1).astype(np.float32); s.SM[on]=mat; s.SB[on]=base or mat
    def escalera(s,P,mat,base=None,rad=8.5,alto=5.2,paso_=19.,gordo=10):
        """Piedras sueltas en el aire por una ruta (u,v,y), cada una un salto más arriba."""
        P=np.array(P,float); L_=np.r_[0,np.cumsum(np.hypot(*np.diff(P[:,:2],axis=0).T))]; n=int(max(np.ceil(abs(P[-1,2]-P[0,2])/alto),np.ceil(L_[-1]/paso_))); t=np.linspace(0,L_[-1],n+1)
        for i,q in enumerate(t):
            u,v,y=(np.interp(q,L_,P[:,k]) for k in range(3)); r_=rad*(.88+.3*_h(s.S,i,3)); d=np.hypot(s.u-u-1.5+3*_h(s.S,i,1)+2.5*s.n(15,2,77),s.v-v-1.5+3*_h(s.S,i,2)+2.5*s.n(15,2,78))
            s.losa(d<r_,y-gordo*(1.05-(np.clip(d/r_,0,1))**2)-1.5,np.full(d.shape,y)+.5*s.n(12,2,79),mat,base)
        return n
    def ciudad(s,h,lx,lz,ancho,ang,zona,elige,tuerce=16,vereda=5,calle=ASFALTO_VIEJO,acera=PAVIMENTO,patio=CONCRETO_SUCIO,gasto=.3,corre=.5,k=0,en="suelo",u0=0,v0=0,sube=0.):
        """Manzanas torcidas. elige(rng,x,z,ancho,fondo) -> lista de (modelo,escala,du,dv,giro) o None si queda baldía."""
        c_,s_=np.cos(ang),np.sin(ang); U=s.u-u0; V=s.v-v0; a=(U*c_+V*s_+tuerce*s.n(240,2,80+k))/lx; b=(-U*s_+V*c_+tuerce*s.n(240,2,82+k))/lz; j=np.floor(b).astype(int); cor=np.array([_h(s.S+k,q)*corre for q in range(-40,41)]); a=a+cor[np.clip(j+40,0,80)]; i=np.floor(a).astype(int); fa,fb=a-i,b-j
        d=np.minimum(np.minimum(fa,1-fa)*lx,np.minimum(fb,1-fb)*lz); ok=zona>.5; w=paso(.35,.65,zona); n2=s.n(26,3,84+k); suave=h
        id_=(i+500)*1000+(j+500); ids,inv=np.unique(np.where(ok,id_,-1),return_inverse=True); inv=inv.reshape(h.shape); cu=np.bincount(inv.ravel()); f=lambda q:np.bincount(inv.ravel(),q.ravel())/cu
        mu,mv,mh=f(s.u),f(s.v),f(h); der=fa>.5; cd=np.bincount(inv.ravel(),der.ravel())+1e-6; du=np.bincount(inv.ravel(),(s.u*der).ravel())/cd-mu; dv=np.bincount(inv.ravel(),(s.v*der).ravel())/cd-mv
        lleno=cu*16/(lx*lz); piso=np.where(lleno>.8,mh,np.nan)[inv]; hay=~np.isnan(piso)&ok; piso=np.where(hay,piso+sube,h); h=mezcla(h,piso,paso(ancho/2+1,ancho/2+vereda+1,d)*hay)
        if en!='suelo': pinta=lambda mk,mt:s.SM.__setitem__(mk&(s.S1>-900),mt)
        else: pinta=s.pinta
        pinta(ok&(d<ancho/2+vereda)&(n2<.62-gasto*.6),acera); pinta(hay&(d>=ancho/2+vereda)&(n2+.4*s.n(60,2,86)<.5-gasto*.8),patio); pinta(ok&(d<ancho/2)&(n2<.7-gasto*.55),calle); s.quieto=np.maximum(s.quieto,w)
        rng=np.random.default_rng(s.S+77+k)
        for q in range(len(ids)):
            if ids[q]<0 or lleno[q]<=.8: continue
            r_=np.hypot(du[q],dv[q]); cx_,sx_=du[q]/r_,dv[q]/r_; g=np.arctan2(-sx_,cx_)
            for e in elige(rng,mu[q],mv[q],lx-ancho-2*vereda,lz-ancho-2*vereda) or []:
                t,es,x,z,gi=e[:5]; s.edif.append(dict(t=t,e=es,x=s.cx+mu[q]+x*cx_-z*sx_,z=s.cz+mv[q]+x*sx_+z*cx_,g=float(np.degrees(g)+gi),en=en,**(e[5] if len(e)>5 else {})))
        return h
def agujas(q,h,lam,r0,r1,h0,h1,centro=None,vacio=.35,k=0,base=None,filo=.86):
    """Pilares de roca sueltos."""
    d1,d2,a,b,c,CX,CZ=celdas(q.X+8*q.n(40,3,40+k),q.Z+8*q.n(40,3,41+k),lam,q.S+7+k,.8); rad=r0+(r1-r0)*a; f=1. if centro is None else centro(CX-q.cx,CZ-q.cz); alto=(h0+(h1-h0)*b**1.5)*f; on=c>vacio
    t=d1/rad*(1+.16*q.n(14,3,42+k)); return np.where(on,smax(h,(h if base is None else base)+alto*paso(1.22,filo,t)*(1+.08*q.n(16,2,43+k)),3),h),np.where(on,t,9.)
def trinchera(q,h,P,hondo=7,ancho=4,tuerce=5):
    d,_,_,_=q.linea([p[:2] for p in P],tuerce,40,68); q.quieto=np.maximum(q.quieto,paso(16,8,d)); q.pinta(d<ancho+1,TIERRA); return h-hondo*paso(ancho+4,ancho,d)+2.2*np.exp(-((d-ancho-7)/3.2)**2)

MED=dict(e1=(140,117,140),e2=(138,79,138),e3=(184,79,109),e4=(212,136,134),e5=(212,290,134),e6=(234,215,162),e7=(119,179,162),e8=(135,279,162),e9=(262,105,142),e10=(290,124,270),e11=(244,167,263),e12=(242,104,131),mA=(34,94,49),mB=(34,94,57),mC=(55,69,70),mE=(64,86,64),mF=(50,94,58),mG=(39,104,44),mH=(88,209,61),mI=(109,164,84),mJ=(53,183,119),mK=(87,247,57),mM=(35,78,32),sO=(56,89,56),sS=(52,132,52),sT=(71,55,71),s1=(18,11,19),s2=(18,12,19),s3=(35,11,19),s4=(18,11,21),s5=(18,10,18),sA=(17,33,18),sB=(38,21,38))
def mete(rng,lista,an,fo,esc=(.5,.72),**k):
    """Elige un edificio que quepa en el lote y lo escala dentro de lo permitido."""
    for t in rng.permutation(lista):
        w,_,d=MED[t]; op=[(min(an/w,fo/d,esc[1]),0),(min(an/d,fo/w,esc[1]),90)]; e,g=max(op)
        if e>=esc[0]: g+=180*int(rng.integers(0,2)); return [(str(t),float(e),0.,0.,float(g),dict(rad=float(.5*max(w,d)*e+5),**k))]
    return None
def tiendas(rng,lista,an,fo,n=4,e=1.):
    """Casas bajas a los lados del lote, mirando a la calle."""
    r=[]; x=-an/2
    while x<an/2-16 and len(r)<n:
        t=str(rng.choice(lista)); w,_,d=MED[t]; w*=e; d*=e
        if x+w>an/2: break
        la=1 if len(r)%2 else -1; r.append((t,e,x+w/2,la*(fo/2-d/2),0. if la>0 else 180.,dict(rad=max(w,d)*.6+3))); x+=(w+rng.uniform(1,7))*(1 if len(r)%2==0 else .25)
    return r
def suelta(q,t,u,v,e=1.,g=0.,en="suelo",**k): w,_,d=MED[t]; q.edif.append(dict(t=t,e=e,x=q.cx+u,z=q.cz+v,g=float(g),en=en,rad=.5*max(w,d)*e+5,**k))
