"""Reparte los continentes sobre la esfera. Cada continente se queda como estaba en el mapa plano y se pega entero;
aquí se decide dónde va cada uno: sin encimarse, cerca de sus vecinos de siempre y con las tierras oscuras al sur."""
import sys,os,json,numpy as np
AQUI=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[AQUI+"/../planeta"]
import lugares
R=1560.0
LUZ_SUR=dict(sur=172,sin=132,mal=136,luna=150,vela=140,cuar=146,repe=126,arch=128,esp7=118)   # colatitud preferida, en grados
def rot(eje,a):
    e=eje/(np.linalg.norm(eje)+1e-12); K=np.array([[0,-e[2],e[1]],[e[2],0,-e[0]],[-e[1],e[0],0]]); return np.eye(3)+np.sin(a)*K+(1-np.cos(a))*K@K
def circulo(P,Rk):
    """El menor círculo que encierra las tierras de un continente (por aproximación)."""
    c=P.mean(0)
    for i in range(4000):
        d=np.hypot(*(P-c).T)+Rk; k=d.argmax(); v=P[k]-c; n=np.hypot(*v)
        if n<1e-6: break
        c=c+v/n*min(n,d[k])*.5/(i+2)
    return c,(np.hypot(*(P-c).T)+Rk).max()
def local(P,c):
    """Del mapa plano a la bola, con el continente en el polo de arriba: x este, z sur."""
    d=P-c; r=np.hypot(d[...,0],d[...,1]); a=r/R; s=np.where(r>1e-9,np.sin(a)/np.maximum(r,1e-9),1/R); return np.stack([d[...,0]*s,np.cos(a),d[...,1]*s],-1)
def base(th,az):
    """Orientación de un continente en colatitud th y rumbo az (0 = -Z). El mapa plano es el globo visto desde el
    Núcleo: lo que allá miraba al centro, aquí mira al polo de arriba."""
    return rot(np.array([-np.cos(az),0,-np.sin(az)]),th)
def reparte(vueltas=6000,semilla=3,ver=True):
    P,Rk,C=lugares.acomoda(); K=[t[0] for t in lugares.T]; U=sorted(set(C)); B=np.array([U.index(c) for c in C]); cen={}; rad={}
    for b,u in enumerate(U): cen[b],rad[b]=circulo(P[B==b],Rk[B==b])
    V=np.zeros((len(K),3)); M=np.zeros((len(U),3,3)); quiere=np.zeros(len(U))
    for b,u in enumerate(U):
        V[B==b]=local(P[B==b],cen[b]); c=cen[b]; d=np.hypot(*c); az=np.arctan2(c[0],-c[1]); th=np.radians(LUZ_SUR.get(u,min(d/2385*112,116))); quiere[b]=th; M[b]=base(th,az if u!="nuc" else 0.)
    r=np.random.default_rng(semilla); hueco=np.where(B[:,None]==B[None],-1e9,0.); lej=Rk[:,None]+Rk[None]+150.; mejor=None
    solo=np.array([(B==B[k]).sum()==1 and K[k] not in ("nucleo","llegada") for k in range(len(K))]); suelta=(solo[:,None]|solo[None]).astype(float)   # las islas sueltas buscan el mar abierto
    m=np.array([(np.pi*Rk[B==b]**2).sum() for b in range(len(U))]); m=m/m.mean()
    for v in range(vueltas):
        G=np.einsum("kij,kj->ki",M[B],V); D=np.arccos(np.clip(G@G.T,-1,1))*R+np.eye(len(K))*1e9; f=np.clip(lej-D,0,None)+np.clip(lej+420-D,0,None)*.05*suelta; f[B[:,None]==B[None]]=0
        q=v/vueltas; F=np.zeros_like(G); d=G[:,None]-G[None]; n=np.linalg.norm(d,axis=-1)+1e-9; F=(d/n[...,None]*f[...,None]).sum(1)
        torque=np.zeros((len(U),3)); np.add.at(torque,B,np.cross(G,F))
        for b in range(len(U)):
            if U[b]=="nuc": continue
            u=M[b][:,1]; th=np.arccos(np.clip(u[1],-1,1)); hacia=np.cross(np.cross(u,[0,1.,0]),u); hacia/=np.linalg.norm(hacia)+1e-9   # hacia el polo de arriba
            tira=(th-quiere[b])*(110 if (B==b).sum()==1 and U[b]!="lleg" else 260)*(1-q)**.5*np.sqrt(m[b]); torque[b]+=np.cross(u,hacia*tira)
            # lo que miraba al Núcleo lo sigue mirando, sin insistir mucho
            c=cen[b]; nor=M[b]@np.array([-c[0],0,-c[1]])/(np.hypot(*c)+1e-9); torque[b]+=u*np.dot(np.cross(nor,hacia),u)*30*(1-q)
        w=torque/R*.32/np.sqrt(m)[:,None]; a=np.linalg.norm(w,axis=1)
        for b in range(len(U)):
            if U[b]!="nuc" and a[b]>1e-9: M[b]=rot(w[b],min(a[b],.03))@M[b]
        if v%1000==0 or v==vueltas-1:
            peor=(np.where(B[:,None]==B[None],1e9,D-Rk[:,None]-Rk[None])).min(1); 
            if ver: print(v,"estrecho menor %.0f"%peor.min(),"media %.0f"%np.mean(peor),flush=True)
    for b in range(len(U)): q_,_=np.linalg.qr(M[b]); q_*=np.sign((q_*M[b]).sum(0)); M[b]=q_
    G=np.einsum("kij,kj->ki",M[B],V); return dict(K=K,C=list(C),U=U,B=B,P=P,Rk=Rk,cen=np.array([cen[b] for b in range(len(U))]),rad=np.array([rad[b] for b in range(len(U))]),M=M,G=G)
if __name__=="__main__":
    a=reparte(); K=a["K"]; G=a["G"]; B=a["B"]; print("tierra %.0f%% de la bola"%(100*(np.pi*a["Rk"]**2).sum()/(4*np.pi*R*R)))
    np.savez(AQUI+"/acomodo.npz",**{k:v for k,v in a.items()},R=R)
    for b,u in enumerate(a["U"]): k=np.nonzero(B==b)[0]; print("%-5s radio %4.0f colat %4.0f rumbo %5.0f  tierras: %s"%(u,a["rad"][b],np.degrees(np.arccos(a["M"][b][1,1])),np.degrees(np.arctan2(a["M"][b][0,1],-a["M"][b][2,1])),", ".join("%s %.0f"%(K[i],np.degrees(np.arccos(G[i,1]))) for i in k)))
