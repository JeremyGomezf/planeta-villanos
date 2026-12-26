"""Materiales por celda, reparto de plantas y rocas, y vista previa."""
import numpy as np,json,os,pickle; from base import *; from materiales import *; from scipy.ndimage import gaussian_filter,map_coordinates; from scipy.spatial import cKDTree; import lugares
AQUI=os.path.dirname(os.path.abspath(__file__)); c4=lambda a:(a[:-1,:-1]+a[1:,:-1]+a[:-1,1:]+a[1:,1:])/4
def main(T,ex):
    P,R,C=lugares.acomoda(); K=[t[0] for t in lugares.T]; g=np.load(AQUI+"/geo.npz"); w=np.load(AQUI+"/mundo.npz"); H=w["H"].copy(); cam=c4(w["cam"]); s=c4(g["s"]); i1=g["i1"][:-1,:-1]; n1,n2,n3=(c4(g[a]) for a in("n1","n2","n3")); Xc,Zc=np.meshgrid(EJE[:-1]+2,EJE[:-1]+2)
    Hc=c4(H); gy,gx=np.gradient(gaussian_filter(Hc,.7)); S=np.hypot(gx,gy)/4; M=np.full(Hc.shape,ARENA,np.uint8); B=np.full(Hc.shape,ROCA,np.uint8); SE=w["SE"][:-1,:-1]|w["SE"][1:,1:]
    hondo=Hc<-9+5*n1; M[hondo&(n2>.1)]=TIERRA; M[S>.8]=ROCA; plantas=[]; casas=[]; arenas=[]
    for k,(a0,a1,b0,b1,h,o) in T.items():
        a1=min(a1,N-1); b1=min(b1,N-1); q=np.s_[a0:a1,b0:b1]; mio=(i1[q]==k)&(s[q]>-46)
        if not mio.any(): continue
        p=o["pal"]; m1,m2,m3=n1[q],n2[q],n3[q]; h_,S_=Hc[q],S[q]; l=p["llano"]; m=np.full(h_.shape,l[0],np.uint8); m[(m1+.5*m2)>.1]=l[1]; m[(m3+.7*m1+.5*m2)>.42]=l[2]
        rec=lambda a:(a[:-1,:-1].astype(np.float32)+a[1:,:-1]+a[:-1,1:]+a[1:,1:])[:a1-a0,:b1-b0]/4 if a.shape[0]>a1-a0 else c4(np.pad(a.astype(np.float32),((0,1),(0,1)),mode="edge"))[:a1-a0,:b1-b0]
        e0,e1=p["empina"]; r=S_>e1+.25*m2; m[S_>e0+.2*m2]=p["ladera"]; m[r]=p["roca"]
        if p["nieve"]: m[(h_>p["nieve"][1]+14*m1+6*m2)&(S_<1.15+.3*m2)]=p["nieve"][0]
        lib=p["orilla"]+2.2*m2+1.2*m1; m[(h_<lib)&(S_<.75)]=p["playa"]; m[(h_<-10+6*m1)&(S_<.6)&(m2>.12)]=TIERRA if p["playa"] in (ARENA,ARENA_BLANCA) else p["playa"]
        for mk,mt in o["capas"]:
            z=rec(mk)>.5
            m=np.where(z,mt if np.isscalar(mt) else mt[:a1-a0,:b1-b0],m)
        z=mio&(cam[q]<4.6+2.2*m2)&(S_<.7)&(h_>3.5); m[z&(m2<.45)]=p.get("senda",TIERRA if BASE[l[0] if l[0]<64 else 8] in ("Grass","LeafyGrass") or l[0]==TIERRA else l[1]); M[q]=np.where(mio,m,M[q]); ba=p["base"]; B[q]=np.where(mio,ba if np.isscalar(ba) else ba[:a1-a0,:b1-b0],B[q]); arenas+=[(K[k],*map(float,a)) for a in o["arenas"]]
        for e in o["edif"]: casas.append(dict(e,lugar=K[k]))
        plantas.append((k,o))
    # la isla ya hecha
    d=np.load(AQUI+"/../isla/isla.npz"); hh=np.pad(d["h"],1,mode="edge"); qh=np.round((hh[:-1:2,:-1:2]+hh[1::2,:-1:2]+hh[:-1:2,1::2]+hh[1::2,1::2])/4*32)/32; i0=(772-512+L)//4; j0=(-512+L)//4; Xi,Zi=np.meshgrid(np.arange(257)*4.-512,np.arange(257)*4.-512); r=np.hypot(Xi,Zi-18); t=paso(352,306,r); w1=np.s_[i0:i0+257,j0:j0+257]; H[w1]=np.where(r<306,qh,mezcla(H[w1],qh,t)); mm=np.array([0,PASTO,HOJAS,TIERRA,BARRO,ARENA,ROCA,PIZARRA,BASALTO,CALIZA],np.uint8)[d["M"]]; w2=np.s_[i0:i0+256,j0:j0+256]; rc=r[:-1,:-1]<318; me=c4(qh); ba=np.where(d["M"]==5,ARENA,np.where((me>19)|(d["M"]>=6),ROCA,TIERRA)); M[w2]=np.where(rc,mm,M[w2]); B[w2]=np.where(rc,ba,B[w2])
    if ex.get("muro"):
        q,mu,top=ex["muro"]; q=(slice(q[0].start,q[0].stop),slice(q[1].start,q[1].stop)); u=n2[q]; M[q]=np.where(mu,np.where(u>.25,ROCA_CLARA,PIZARRA),M[q]); M[q]=np.where(top,np.where(u>.3,HOJAS,ADOQUIN_OSCURO),M[q]); B[q]=np.where(mu,PASTEL,B[q])
    SM=w["SM"].copy(); SB=w["SB"].copy()
    for q,on in ex.get("hielos",[]): SM[q]=np.where(on,NIEVE,SM[q]); SB[q]=np.where(on,GLACIAR,SB[q])
    Hc=c4(H); gy,gx=np.gradient(gaussian_filter(Hc,.7)); S=np.hypot(gx,gy)/4
    np.savez(AQUI+"/celdas.npz",H=H,M=M,B=B,SM=SM[:-1,:-1],SB=SB[:-1,:-1],SE=SE,V0=w["V0"],V1=w["V1"],S0=w["S0"],S1=w["S1"])
    # plantas, rocas y restos
    mira=lambda A,x,z,o=1:map_coordinates(A,[(z+L)/4-(.5 if A.shape[0]<N else 0),(x+L)/4-(.5 if A.shape[0]<N else 0)],order=o,mode="nearest"); S1=w["S1"]; V1=w["V1"]; V0=w["V0"]; sal=[]; tapa=cKDTree(np.array([(e["x"],e["z"]) for e in casas]) if casas else np.zeros((1,2))+9e9); ta=[1]
    for k,o in plantas:
        rng=np.random.default_rng(900+k); puestos=[]; W_=2*(R[k]+60)
        for e in o["cosas"]:
            en=e["en"]; x,z=np.array([e["x"]]),np.array([e["z"]]); y=e["y"] if e["y"] is not None else float(mira(S1 if en=="losa" else V0 if en=="cueva" else w["S0"] if en=="techo" else H,x,z)[0]); sal.append(dict(t=e["t"],x=e["x"],y=y,z=e["z"],e=e["e"],g=e["g"],s=e["s"],rx=e["rx"],rz=e["rz"],l=K[k],f=1,**{a:e[a] for a in ("c",) if a in e})); puestos.append((e["x"],e["z"],9.))
        for f in o["flora"]:
            en=f.get("en","suelo"); base={"suelo":H,"losa":S1,"cueva":V0,"techo":w["S0"]}[en]; n=int(f["n"]*W_*W_/1e4*3); x=P[k,0]+rng.uniform(-.5,.5,n)*W_; z=P[k,1]+rng.uniform(-.5,.5,n)*W_; ii=np.clip(((z+L)//4).astype(int),0,N-2); jj=np.clip(((x+L)//4).astype(int),0,N-2); y=mira(base,x,z); sl=S[ii,jj]; ok=(i1[ii,jj]==k)&(cam[ii,jj]>11)
            if en=="suelo": ok&=(sl>=f["p"][0])&(sl<=f["p"][1])&(y>=f["h"][0])&(y<=f["h"][1])&~((V1[ii,jj]>y-3)&(V0[ii,jj]<y+2))
            elif en in("losa","techo"): ok&=(S1[ii,jj]>-900)&(S1[np.clip(ii+3,0,N-1),jj]>-900)&(S1[np.clip(ii-3,0,N-1),jj]>-900)&(S1[ii,np.clip(jj+3,0,N-1)]>-900)&(S1[ii,np.clip(jj-3,0,N-1)]>-900)&(y>=f["h"][0])&(y<=f["h"][1])
            else: ok&=(V1[ii,jj]-V0[ii,jj]>10)&(V1[ii,jj]<H[ii,jj])
            if f["mask"] is not None:
                h0=T[k]; mk=f["mask"]; ok&=mk[np.clip(ii-h0[0],0,mk.shape[0]-1),np.clip(jj-h0[2],0,mk.shape[1]-1)]>.5
            pr=np.full(n,1/3.)
            if f["grupo"]: pr=np.clip(1/3.*(1+2.6*fbm(x,z,f["grupo"],2,k*7+len(f["t"])))*1.15,0,1)*(fbm(x,z,f["grupo"],2,k*7+len(f["t"]))>-.12)
            ok&=rng.random(n)<pr
            for a in o["arenas"]: ok&=np.hypot(x-a[0],z-a[1])>a[2]*(.94 if f.get("chico") else 1.02)
            x,z,y=x[ok],z[ok],y[ok]
            if en=="suelo" and len(x) and casas: dd,qq=tapa.query(np.c_[x,z]); ca=np.array([c.get("rad",30) for c in casas]); no=dd>ca[np.minimum(qq,len(casas)-1)]; x,z,y=x[no],z[no],y[no]
            ts=f["t"] if isinstance(f["t"],(list,tuple)) else [f["t"]]; ts=[q if isinstance(q,tuple) else (q,1) for q in ts]; pe=np.array([q[1] for q in ts],float); pe/=pe.sum(); cu={}
            for a in puestos: cu.setdefault((int(a[0]//40),int(a[1]//40)),[]).append(a)
            for xx,zz,yy in zip(x,z,y):
                ca=(int(xx//40),int(zz//40)); sp=f["sep"]
                if any((xx-a[0])**2+(zz-a[1])**2<max(sp,(sp+a[2])/2)**2 for q1 in(-1,0,1) for q2 in(-1,0,1) for a in cu.get((ca[0]+q1,ca[1]+q2),())): continue
                a=(xx,zz,sp); puestos.append(a); cu.setdefault(ca,[]).append(a); e=f["e"][0]*(f["e"][1]/f["e"][0])**rng.random(); sal.append(dict(t=ts[rng.choice(len(ts),p=pe)][0],x=float(xx),y=float(yy),z=float(zz),e=float(e),g=float(rng.uniform(0,360)),s=f.get("hunde",0),rx=180. if en=="techo" else f.get("ladea",0)*float(rng.uniform(-1,1)),rz=0. if en=="techo" else f.get("ladea",0)*float(rng.uniform(-1,1)),l=K[k],f=0,**{a:f[a] for a in("c",) if a in f}))
    for e in casas: x,z=np.array([e["x"]]),np.array([e["z"]]); e["y"]=e["y"] if e.get("y") is not None else float(mira(S1 if e["en"]=="losa" else V0 if e["en"]=="cueva" else H,x,z)[0])
    json.dump(dict(cosas=sal,casas=casas,arenas=arenas,lugares=[dict(clave=K[k],nombre=lugares.T[k][1],cont=C[k],x=float(P[k,0]),z=float(P[k,1]),r=float(R[k])) for k in range(len(K))]),open(AQUI+"/reparto.json","w"))
    from collections import Counter; print("modelos",len(sal),"| edificios",len(casas),"| arenas",len(arenas),"| alto",round(float(H.max())),"| tierra %.1f M"%((Hc>0).sum()*16/1e6),"|",Counter(a["t"] for a in sal).most_common(12))
    vista(np.where(SE,np.maximum(Hc,.1),Hc),M,SM[:-1,:-1],w["S1"][:-1,:-1])
def color(Hc,M,SM=None,S1=None,seco=None):
    T=np.zeros((256,3)); 
    for k,c in COLOR.items(): T[k]=c
    h=Hc.copy(); m=M.copy()
    if SM is not None: z=S1>-900; h=np.where(z,S1,h); m=np.where(z,SM,m)
    gy,gx=np.gradient(h/4); nn=np.sqrt(gx*gx+gy*gy+1); luz=np.clip((.55*gx+.62+.56*gy)/nn,0,1)*.95+.28; c=T[m]*luz[...,None]; a=h<0; f=np.clip(1+h[a]/16,.1,.8)[:,None]; c[a]=c[a]*f+np.array([36,76,92])*(1-f); return np.clip(c,0,255),h
def vista(Hc,M,SM,S1):
    from PIL import Image; c,h=color(Hc,M,SM,S1); Image.fromarray(c.astype(np.uint8)).save(AQUI+"/planeta.png")
if __name__=="__main__": pass
