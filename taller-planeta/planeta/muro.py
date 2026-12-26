"""El Muro que separa el sur, el Reino de Abajo que corre por debajo, y los farallones de las costas bravas."""
from base import *; from materiales import *; import lugares
def levanta(H,s,Vs,X,Z,g):
    P,R,C=lugares.acomoda(); K=[t[0] for t in lugares.T]; ex=dict(muro=None)
    SUR=[k for k in range(len(K)) if C[k]=='sur']
    ang=np.radians(np.arange(-172,-7,4.)); cx,cz=0.,1800.; pts=[]; q=np.arange(120,760,4.)
    for a in ang:
        x=cx+q*np.cos(a); z=cz+q*np.sin(a); i=np.clip(((z+L)/4).astype(int),0,N-1); j=np.clip(((x+L)/4).astype(int),0,N-1); v=(s[i,j]>34)&np.isin(g['i1'][i,j],SUR); near=np.hypot(x-P[K.index("rota"),0],z-P[K.index("rota"),1])<9e9; k=np.nonzero(v&near&(z>1190))[0]; pts.append(q[k[-1]] if len(k) else np.nan)
    p=np.array(pts); ok=~np.isnan(p); p=np.interp(ang,ang[ok],p[ok]); p=np.convolve(np.r_[p[:1],p[:1],p,p[-1:],p[-1:]],np.ones(5)/5,"valid"); XY=np.c_[cx+p*np.cos(ang),cz+p*np.sin(ang)]
    w=np.s_[int((1080+L)/4):int((2100+L)/4),int((-820+L)/4):int((820+L)/4)]; x,z=X[w],Z[w]; n=lambda l,o,k:fbm(x,z,l,o,700+k)
    d,_,lado,av=linea(x+9*n(60,3,1),z+9*n(60,3,2),XY); T=av.max(); brecha=T*.565; b=np.abs(av-brecha+10*n(40,3,3)); tor=np.abs((av+37)%152-76); ancho=18+9*paso(26,14,tor)+3*n(30,3,4); alto=92+7*n(90,2,5)+15*paso(20,15,tor); ent=paso(6,30,av)*paso(T-6,T-30,av)
    m=alto*paso(ancho+9,ancho,d+2.2*n(12,2,6))*ent*paso(20,40,b); cas=H[w]; esc=16*np.exp(-(b/34)**2)*paso(46,10,d)*(.6+.8*n(16,3,7)); h=np.maximum(cas,np.where((m>cas+1)&(m>2),m,cas))+np.where(b<44,np.maximum(esc,0),0)
    # subida por el lado sur, a los dos lados de la brecha
    for sg in (-1,1):
        t0,t1=brecha+sg*60,brecha+sg*330; t=np.clip((av-t0)/(t1-t0),0,1); y=mezcla(14.,91.,t); c=np.abs(d-31)*(1); so=(lado<0) if np.nanmean(z[(lado<0)&(d<60)])>np.nanmean(z[(lado>0)&(d<60)]) else (lado>0); on=so&(av*sg>t0*sg-14)&(av*sg<t1*sg+10); h=np.where(on,np.maximum(h,y*paso(22,9,c)),h)
    H[w]=h; ex["muro"]=(w,(d<ancho+10)&(m>20),(d<ancho-2)&(m>70)); ex["linea"]=XY.tolist()
    # Reino de Abajo
    i=np.linspace(6,len(XY)-7,9).astype(int); Q=XY[i]+np.array([0,46]); y=[0,-26,-46,-56,-60,-56,-46,-26,0]; pr=[]
    for k,(a,b_) in enumerate(Q): pr.append((a,b_+(60 if k in(0,8) else 0),(H[int((b_+60+L)/4),int((a+L)/4)]+1) if k in (0,8) else y[k],(9,12,20,30,38,30,20,12,9)[k],(15,18,28,38,46,38,28,18,15)[k]))
    d,(yy,ra,al),_,_=linea(x+8*n(50,3,8),z+8*n(50,3,9),pr); t=np.clip(1-(d/ra)**2,0,1); on=d<ra; ye=yy+n(18,2,10); te=ye+al*np.sqrt(t)-14*np.clip(cresta(x,z,17,2,711)-.6,0,1)*3*paso(24,30,ra); pi=ye+9*np.clip(cresta(x,z,19,2,712)-.66,0,1)*3*paso(24,30,ra); on&=te>pi+2
    Vs["V0"][w]=np.where(on,np.minimum(Vs["V0"][w],pi),Vs["V0"][w]); Vs["V1"][w]=np.where(on,np.maximum(Vs["V1"][w],te),Vs["V1"][w])
    # farallones
    rng=np.random.default_rng(8); ij=np.argwhere((s<-16)&(s>-44)&(g["cala"]<.1)); far=[]
    for k in rng.permutation(len(ij)):
        a,b_=ij[k]; px,pz=EJE[b_],EJE[a]
        if len(far)>=95: break
        if all((px-u)**2+(pz-v)**2>90**2 for u,v,_,_ in far) and np.hypot(px,pz-790)>345: far.append((px,pz,rng.uniform(5,13),6+38*rng.random()**2))
    for px,pz,r_,al in far:
        a,b_=int((pz+L)/4),int((px+L)/4); w=np.s_[max(a-12,0):a+13,max(b_-12,0):b_+13]; x,z=X[w],Z[w]; d=np.hypot(x-px+6*fbm(x,z,18,3,720),z-pz+6*fbm(x,z,18,3,721)); H[w]=np.maximum(H[w],mezcla(-30.,al+3*fbm(x,z,9,2,722),paso(r_*1.9,r_*.6,d)))
    # témpanos en la esquina fría del noroeste
    for _ in range(26):
        px,pz=rng.uniform(-2460,-1500),rng.uniform(-2460,-2000); a,b_=int((pz+L)/4),int((px+L)/4)
        if s[a,b_]>-50: continue
        r_=rng.uniform(14,46); w=np.s_[max(a-20,0):a+21,max(b_-20,0):b_+21]; x,z=X[w],Z[w]; d=np.hypot(x-px+12*fbm(x,z,34,3,730),z-pz+12*fbm(x,z,34,3,731)); q=mezcla(-30.,rng.uniform(3,20)+5*fbm(x,z,30,3,732)+(x-px)*rng.uniform(-.25,.25),paso(r_*1.12,r_*.86,d)); on=q>-6; Vs["S0"][w]=np.where(on,-16,Vs["S0"][w]); Vs["S1"][w]=np.where(on,np.maximum(q,-15),Vs["S1"][w]); ex.setdefault("hielos",[]).append((w,on))
    ex["farallones"]=len(far); return ex
