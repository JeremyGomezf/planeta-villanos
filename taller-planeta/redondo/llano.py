"""Busca sitios para campamentos y jefes: mide el suelo de una tierra cada 8 studs, mira a dónde se llega caminando
desde sus apariciones y dibuja el mapa. No cambia nada.
llano.py "Tierra"… [techo=230] [fondo=40]     deja redondo/fotos/llano_N.jpg y dice los mejores sitios de cada tamaño"""
import sys; sys.path[:0]=["redondo","planeta","ensayo","."]
from ayuda import *
import numpy as np; from PIL import Image,ImageDraw; from scipy.ndimage import maximum_filter,minimum_filter,label,uniform_filter
P=8
MIDE='''local E=require(game.ReplicatedStorage.Compartido.Esfera) local P=require(game.ReplicatedStorage.Compartido.Planeta) local T for _,t in P.Tierras do if t.Nombre=="%s" then T=t end end
local n=math.floor(T.Radio/8) local f=RaycastParams.new() f.IgnoreWater=false f.RespectCanCollide=false f.FilterType=Enum.RaycastFilterType.Exclude local X={workspace:FindFirstChild("Galeria"),workspace:FindFirstChild("Rex")} for _,o in workspace:GetChildren() do if o:IsA("Model") and #o.Name>20 then X[#X+1]=o end end f.FilterDescendantsInstances=X
local norte=E.Plano(Vector3.yAxis,T.Direccion).Unit local este=norte:Cross(T.Direccion) local o={}
for j=-n,n do for i=-n,n do local e,s=i*8,j*8 if e*e+s*s>T.Radio^2 then o[#o+1]="x" continue end
local r=este*e+norte*s local L=r.Magnitude local u=(L>0 and CFrame.fromAxisAngle(T.Direccion:Cross(r).Unit,L/E.RADIO) or CFrame.identity)*T.Direccion
local h=workspace:Raycast(u*(E.RADIO+%d),u*-%d,f) o[#o+1]=if not h then "x" elseif h.Instance==workspace.Terrain then (if h.Material==Enum.Material.Water then "a" else tostring(math.round((h.Position.Magnitude-E.RADIO)*2))) else "p"..math.round((h.Position.Magnitude-E.RADIO)*2) end end
local A={} for _,s in workspace:GetDescendants() do if s:IsA("SpawnLocation") and P.Falta(T,s.Position)<30 then local d=s.Position.Unit local g=math.acos(math.clamp(d:Dot(T.Direccion),-1,1))*E.RADIO local w=E.Plano(d,T.Direccion) w=w.Magnitude>1e-6 and w.Unit*g or Vector3.zero A[#A+1]=string.format("%%.0f,%%.0f,%%.1f",w:Dot(este),w:Dot(norte),E.Altura(s.Position)) end end
return n.."|"..table.concat(o," ").."|"..table.concat(A,";")'''
def mide(g,tierra,techo,fondo=40):
    x=lua(g,MIDE%(tierra,techo,techo+fondo),"Edit",60); n,c,a=x.split("|"); n=int(n); m=2*n+1; H=np.full(m*m,np.nan); K=np.zeros(m*m,int)   # K: 0 suelo, 1 agua, 2 nada, 3 pieza
    for i,v in enumerate(c.split()):
        if v=="x": K[i]=2
        elif v=="a": K[i]=1
        elif v[0]=="p": K[i]=3; H[i]=float(v[1:])/2
        else: H[i]=float(v)/2
    return n,H.reshape(m,m),K.reshape(m,m),[tuple(map(float,s.split(","))) for s in a.split(";") if s]
def llega(H,K,A,n):
    """Celdas a las que se llega caminando desde las apariciones (o desde el agua)."""
    m=2*n+1; ok=(K==0); vis=np.zeros((m,m),bool); cola=[]
    for e,s,_ in A:
        i,j=int(round(s/P))+n,int(round(e/P))+n
        for a in range(-1,2):
            for b in range(-1,2):
                if 0<=i+a<m and 0<=j+b<m and ok[i+a,j+b]: vis[i+a,j+b]=True; cola.append((i+a,j+b))
    while cola:
        i,j=cola.pop()
        for a,b in ((1,0),(-1,0),(0,1),(0,-1)):
            q,w=i+a,j+b
            if 0<=q<m and 0<=w<m and ok[q,w] and not vis[q,w] and abs(H[q,w]-H[i,j])<=6.5: vis[q,w]=True; cola.append((q,w))
    return vis
def nota(H,K,r):
    """Desnivel medio y porcentaje de estorbos en un círculo de radio r."""
    m=H.shape[0]; k=int(np.ceil(r/P)); y,x=np.mgrid[-k:k+1,-k:k+1]; D=np.argwhere((x*x+y*y)*P*P<=r*r)-k; S=np.full((m,m),np.inf); M=np.zeros((m,m))
    for i in range(m):
        for j in range(m):
            if K[i,j]!=0: continue
            q,w=i+D[:,0],j+D[:,1]; b=(q>=0)&(q<m)&(w>=0)&(w<m); h=np.where(K[q[b],w[b]]==0,H[q[b],w[b]],np.nan); d=np.abs(h-H[i,j]); malo=(~b).sum()+(~(d<=np.maximum(3.,.0)+r*.09)).sum(); M[i,j]=malo/len(D); S[i,j]=np.nanmean(np.minimum(d,12))+M[i,j]*14
    return S,M
def elige(S,V,n,cuantos,sep):
    S=np.where(V,S,np.inf).copy(); m=S.shape[0]; y,x=np.mgrid[0:m,0:m]; L=[]
    for _ in range(cuantos):
        i,j=np.unravel_index(np.argmin(S),S.shape)
        if not np.isfinite(S[i,j]): break
        L.append((int((j-n)*P),int((i-n)*P),float(S[i,j]))); S[((y-i)**2+(x-j)**2)*P*P<sep*sep]=np.inf
    return L
if __name__=="__main__":
    a=[x for x in sys.argv[1:] if "=" not in x]; te=int(next((x.split("=")[1] for x in sys.argv[1:] if x.startswith("techo=")),230)); fo=int(next((x.split("=")[1] for x in sys.argv[1:] if x.startswith("fondo=")),40)); r,g=abre()
    for q,t in enumerate(a):
        n,H,K,A=mide(g,t,te,fo); V=llega(H,K,A,n); m=2*n+1; print(f"\n{t}: alto {np.nanmin(H):.0f} a {np.nanmax(H):.0f}, suelo {(K==0).mean()*100:.0f}% agua {(K==1).mean()*100:.0f}% piezas {(K==3).mean()*100:.0f}%, se llega al {V.sum()/max((K==0).sum(),1)*100:.0f}% del suelo; apariciones {[tuple(int(v) for v in s) for s in A]}")
        z=9; C=np.zeros((m,m,3),np.uint8); lo,hi=np.nanpercentile(H,3),np.nanpercentile(H,97); f=np.clip((np.nan_to_num(H,nan=lo)-lo)/max(hi-lo,1),0,1); C[...,0]=60+170*f; C[...,1]=110+90*f; C[...,2]=60+120*f; gy,gx=np.gradient(np.nan_to_num(H,nan=0)); emp=np.hypot(gx,gy)>5; C[emp]=C[emp]*.55; C[~V&(K==0)]=C[~V&(K==0)]*.6+np.array([90,0,0]); C[K==1]=(40,80,150); C[K==2]=(15,15,15); C[K==3]=(210,60,60)
        im=Image.fromarray(C[::-1]).resize((m*z,m*z),0); d=ImageDraw.Draw(im); pos=lambda e,s:((e/P+n+.5)*z,(n-s/P+.5)*z)
        for v in range(-(P*n)//100*100,P*n+1,100):
            x_,_=pos(v,0); _,y_=pos(0,v); d.line([(x_,0),(x_,m*z)],fill=(0,0,0)); d.line([(0,y_),(m*z,y_)],fill=(0,0,0)); d.text((x_+2,2),str(v),fill="white"); d.text((2,y_+2),str(v),fill="white")
        for e,s,_ in A: x_,y_=pos(e,s); d.ellipse([x_-6,y_-6,x_+6,y_+6],outline="yellow",width=3)
        for rad,cu,sep,col in ((90,4,110,"magenta"),(50,6,90,"orange"),(16,22,60,"white")):
            L=elige(nota(H,K,rad)[0],V,n,cu,sep); print("  radio",rad,"  ".join(f"({e},{s}) {v:.1f}" for e,s,v in L))
            for e,s,v in L: x_,y_=pos(e,s); w=rad/P*z; d.ellipse([x_-w,y_-w,x_+w,y_+w],outline=col,width=2); d.text((x_-14,y_-5),f"{e},{s}",fill=col)
        im.save(f"redondo/fotos/llano_{q}.jpg",quality=88)
    r.cerrar()
