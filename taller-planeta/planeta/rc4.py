from motor import *; from motor import _h; from rc1 import ARBOL_MUERTO,PINAR,ROCAS,SUELTAS,espiral,_r; from rc2 import CALLE,FAROL,PARQUE,bordes
def mar(q,h,b=26):   # tierras que dibujan su propia costa: bajo cero todo cae al fondo
    return np.maximum(h,-28.)

def maestros(q):   # nueve cumbres con terrazas; cada una tiene una explanada distinta arriba
    h=13+6*q.n(90,4,1); pi=[(0,-10,186,86,20),(-128,-60,132,66,17),(96,-104,150,70,18),(-54,-170,104,58,15),(150,30,118,62,17),(60,118,138,66,18),(-86,96,122,64,18),(-190,50,82,50,14),(-6,204,70,46,14)]
    for i,(u,v,al,ra,ci) in enumerate(pi):
        d=np.hypot(q.u-u+14*q.n(60,3,10+i),q.v-v+14*q.n(60,3,30+i))+5*q.n(20,3,50); t=np.clip(1-(d-ci)/(ra*1.25),0,1); f=al*(.42*t+.58*t**3.2)*(1+.1*(q.c(40,4,60)-.5)*(t<.97)); te=escalones(f,7.5,.42); f=mezcla(te,f,paso(al*.46,al*.62,f)); h=smax(h,13+f,3); h=mezcla(h,13+al+.6*q.n(20,2,61),paso(ci+3,ci-3,d)); q.quieto=np.maximum(q.quieto,paso(ci+8,ci,d)); q.arenas.append((q.cx+u,q.cz+v,ci*.8))
    h=q.senda(h,[(60,234,13),(20,150,20),(-30,120,30),(-26,70,56),(44,64,84),(76,10,116),(40,-58,150),(-22,-54,176),(-12,-22,199)],7,9,7,TIERRA); h=q.senda(h,[(-150,150,13),(-120,120,40),(-60,130,72),(-46,96,104),(-74,86,134)],6,8,6,TIERRA); q.escalera([(-6,-24,199),(-46,-44,190),(-84,-60,170),(-112,-62,150)],ROCA_CLARA,rad=7.5,alto=7,paso_=17)
    q.viste(llano=(PASTO_VIVO,MUSGO,PASTO),ladera=MUSGO,roca=ROCA_CLARA,base=ROCA_CLARA,playa=ARENA); q.erosiona=.45
    for u,v,al,ra,ci in pi[:7]: a=_r(q,int(u))*3; q.pon("ArcoM",u+ci*.8*np.cos(a),v+ci*.8*np.sin(a),1.1,-np.degrees(a)+90,.4); q.pon("Runa",u-ci*.7*np.cos(a),v-ci*.7*np.sin(a),2,-np.degrees(a),.4)
    q.flor([("PinoG",2),("Pino1",2),("Pino2",2),("SauceS",1.5),("SauceM",1)],6.5,(.6,1.1),(0,.7),(5,170),grupo=70,sep=12); q.flor([("Helecho",2),("Laurel",2),("Rododendro",1)],7,(.9,1.5),(0,.6),grupo=50,sep=6,chico=1); q.flor(ROCAS,1.5,(.7,1.7),(0,1),sep=16,c=ROCA_CLARA); return h

def milislas(q):   # cientos de peñones verdes sobre agua baja, unidos por bancos de arena
    s=q.R-18-q.rr; h=-4.6+5.4*q.n(84,3,1)+1.*q.n(24,2,2); h,t=agujas(q,h,66,13,27,26,96,None,.26,k=1,base=2.,filo=.72); d1=t; h=np.where((t>1.0)&(t<1.75)&(q.n(60,2,3)>-.25),np.maximum(h,mezcla(3.4,-4.,paso(1.1,1.75,t))),h); h=np.where(s<0,np.maximum(np.minimum(h,-3+s*.4),-27),mezcla(np.minimum(h,-3.),h,paso(0,22,s)))
    d=np.hypot(q.u-10,q.v+6)+10*q.n(46,3,4); h=mezcla(h,5+.8*q.n(30,2,5),paso(58,42,d)); q.arenas.append((q.cx+10,q.cz-6,36)); d=np.hypot(q.u+120,q.v-110)+9*q.n(40,3,6); h=mezcla(h,4.6,paso(40,28,d))
    for a,b in(((-60,40),(-70,56)),((90,70),(110,60))): q.cueva([(a[0]-30,a[1]-16,1,9,16),(a[0],a[1],1,11,20),(a[0]+34,a[1]+14,1,9,16)],5)
    q.viste(llano=(PASTO_VIVO,MUSGO,PASTO_VIVO),ladera=ROCA_CLARA,roca=ROCA_CLARA,base=ROCA_CLARA,playa=ARENA_BLANCA,orilla=3.6); q.pinta((h>16)&(q.n(18,2,7)>-.12),MUSGO); q.flor([("PalmaG",3),("Palma",2)],5,(.9,1.5),(0,.5),(1.6,12),grupo=50,sep=10); q.flor([("HojaAncha",2),("Cornejo",2),("HayaJoven",1)],9,(.5,.9),(0,.8),(20,110),sep=9); q.flor([("Helecho",3),("Laurel",1)],7,(.9,1.6),(0,.6),(2,110),sep=6,chico=1); q.flor(["RocaMedia","Pila1"],1.4,(.7,1.6),(0,.8),(-2,8),sep=14,c=ROCA_CLARA); [q.pon(*c) for c in (("Tienda1",-31,-21,1.25,110,.3),("Tienda3",-8,-46,1.2,160,.3),("Tienda1",46,-31,1.1,235,.3),("Hoguera",-14,-24,1.2,30,.2),("CajaM",-20,-38,1.3,20,.1),("Barril",-16,-41,1.2,0,.1),("Barril",38,-42,1.2,50,.1),("CajaM",56,-22,1.4,70,.1))]; return h

def valientes(q):   # isla luminosa con acantilados, olivares en terrazas y una explanada de columnas
    h=16+34*np.clip(1-q.rr/235,0,1)**.8+12*q.n(110,4,1); h=mezcla(h,escalones(h,8,.4),.75); d=np.hypot(q.U,q.V+20); h=np.maximum(h,mezcla(h,82.,paso(84,66,d))); h=mezcla(h,82.+.5*q.n(40,2,2),paso(62,50,d)); q.arenas.append((q.cx,q.cz-20,34)); q.quieto=np.maximum(q.quieto,paso(80,60,d))
    h=q.senda(h,[(-40,236,8),(-90,150,26),(-20,100,44),(70,70,60),(84,10,72),(40,-10,82)],9,10,7,TIERRA); h=q.llano(h,-150,70,36); h=q.llano(h,150,-110,34)
    for i in range(14): a=i*2*np.pi/14+.1; q.pon(("PilarG","PilarG","PilarR")[i%3],44*np.cos(a),-20+44*np.sin(a),.95+.2*_h(q.S,i),i*31,.5,c=ROCA_BLANCA)
    q.pon("Estatua",0,-52,4.4,0,.5,c=ROCA_BLANCA); q.viste(llano=(PASTO_SECO,PASTO,TIERRA),ladera=ROCA_OCRE,roca=ROCA_BLANCA,base=ROCA_BLANCA,playa=ARENA_BLANCA); q.erosiona=.3
    q.flor([("Cipres",3),("Cornejo",3),("Alto",1),("HayaJoven",2)],7,(.6,1.05),(0,.6),grupo=70,sep=12); q.flor([("Laurel",3),("Maleza",1),("FlorMorada",1.5)],7,(.8,1.4),(0,.5),grupo=50,sep=6,chico=1); q.flor(["RocaMedia","Pila1","Pila5"],1.5,(.6,1.6),(0,.9),sep=16,c=ROCA_BLANCA); return h

def tortuga(q):   # islas que son caparazones y nadan todas hacia el mismo lado
    h=np.full(q.X.shape,-27.,np.float32); an=-.6; c_,s_=np.cos(an),np.sin(an); lo=np.zeros(h.shape)
    for i,(u,v,k) in enumerate(((-8,14,1.),(-150,-70,.52),(130,-120,.6),(150,96,.5),(-96,164,.46),(20,-176,.34),(-196,80,.3))):
        x=q.u-u; z=q.v-v; a=(x*c_+z*s_)/k+6*q.n(60,2,i); b=(-x*s_+z*c_)/k+6*q.n(60,2,20+i); e=np.hypot(a/104,b/84); d1,d2,p,_,_,_,_=celdas(a+500*i,b,42,q.S+i,.5,True); t=np.sqrt(np.clip(1-e*e,0,1)); ca=k*(62*t-3.6*paso(4,1.4,(d2-d1)/2)*(t>.3)+2.4*p)+2; bo=-3+(5+3*k)*paso(1.2,1.02,e); 
        ce=lambda A,B,ra,al,rb=1.:k*al*np.sqrt(np.clip(1-((a-A)/ra)**2-((b-B)/(ra*rb))**2,0,1))-2; m=np.maximum.reduce([np.where(e<1,ca,-27),np.where(e<1.24,bo,-27)]+[np.where(((a-A)/ra)**2+((b-B)/(ra*rb))**2<1,ce(A,B,ra,al,rb),-27) for A,B,ra,al,rb in((140,0,31,34,.8),(112,0,24,18,.8),(74,86,40,13,.5),(74,-86,40,13,.5),(-84,72,28,11,.6),(-84,-72,28,11,.6),(-116,0,18,9,.5))]); h=np.maximum(h,np.where(e<1.9,np.maximum(m,-27+22*paso(1.9,1.15,e)),-27)); lo=np.where((e<.98)&((d2-d1)/2<2.6),1,lo)
    d=np.hypot(q.u+8,q.v-14); h=mezcla(h,62.,paso(46,34,d)*(h>0)); q.arenas.append((q.cx-8,q.cz+14,32)); q.quieto[:]=1; q.viste(llano=(PASTO,MUSGO,HOJAS),ladera=ROCA_MUSGO,roca=ROCA_MUSGO,base=ROCA_MUSGO,playa=ARENA,orilla=3.4); q.pinta((lo>.5)&(h>3),ROCA_MUSGO); q.flor([("HojaAncha",2),("PalmaG",2),("Haya",1),("Cornejo",1.5)],6,(.6,1.1),(0,.55),(5,90),grupo=70,sep=12); q.flor([("Helecho",3),("Laurel",1.5),("Palma",1.5)],9,(.9,1.6),(0,.6),(3,90),grupo=40,sep=6,chico=1); q.flor(["RocaMusgo","Pila1"],1.4,(.7,1.6),(0,.8),(1,90),sep=15,c=ROCA_MUSGO); return h

def dormido(q):   # un gigante acostado tan antiguo que ya es una isla
    x=q.u*np.cos(.18)+q.v*np.sin(.18)+9*q.n(70,3,1); z=-q.u*np.sin(.18)+q.v*np.cos(.18)+9*q.n(70,3,2); h=np.full(x.shape,-27.,np.float32)
    def bola(h,a,b,ra,rb,al,y=0,ang=0.,k=9): c,s=np.cos(ang),np.sin(ang); p=((x-a)*c+(z-b)*s)/ra; w=(-(x-a)*s+(z-b)*c)/rb; e=1-p*p-w*w; return smax(h,np.where(e>0,y+al*np.sqrt(np.clip(e,0,1)),-27+0*e),k)
    for a,b,ra,rb,al,y,g in((-222,0,40,31,42,0,0),(-178,0,26,20,17,0,0),(-122,0,66,64,50,0,0),(-52,0,58,53,40,0,0),(8,0,46,55,39,0,0),(72,34,72,27,35,-1,.1),(66,-32,58,30,44,0,-.12),(112,-40,30,24,62,0,0),(158,40,64,20,26,-1,.02),(150,-52,54,19,34,-1,-.2),(226,44,15,17,33,-2,0),(204,-66,17,16,27,-2,.3),(-112,76,58,18,22,-1,.18),(-24,92,60,15,17,-2,.12),(38,98,20,13,11,-1,.1),(-104,-70,50,19,24,0,-.1)): h=bola(h,a,b,ra,rb,al,y,g,6)
    D,(y,w),_,_=linea(x,z,[(-66,-76,26,13),(-84,-46,46,13),(-100,-16,60,12),(-104,2,60,10)]); h=smax(h,np.where(D<w,y+5*np.sqrt(np.clip(1-(D/w)**2,0,1)),-27),3)
    ca=lambda a,b,ra,rb,al:al*np.exp(-((x-a)/ra)**2-((z-b)/rb)**2); h=h+ca(-216,0,9,5.5,15)+ca(-228,0,8,4,6)+ca(-240,0,5,17,6)+ca(-201,0,3.6,9,6)+ca(-194,0,3.4,8,5)-ca(-197.5,0,2.2,10,4)+ca(-184,0,7,8,8)-ca(-230,10,5,5,8)-ca(-230,-10,5,5,8)-ca(-206,0,3,8,3)+ca(-140,26,26,22,6)+ca(-140,-26,26,22,6)-ca(-60,0,46,4,4)
    h=np.where(h>-8,h+3*q.n(40,3,5)*paso(-6,10,h),h); pl=np.maximum(paso(-26,-4,h)*0,0); from scipy.ndimage import distance_transform_edt as edt; d=edt(h<=1.)*4.; h=np.where((h<=1.)&(d<46),np.maximum(h,mezcla(2.8,-7.,paso(0,40,d+7*q.n(40,2,6)))),h); h=mezcla(h,39.,paso(38,26,np.hypot(x+40,z))); q.arenas.append((q.cx-40,q.cz,27)); q.quieto=np.maximum(q.quieto,(x<-168)*1.)
    q.viste(llano=(PASTO,MUSGO,HOJAS),ladera=ROCA_MUSGO,roca=ROCA,base=ROCA,playa=ARENA,orilla=4); q.pinta((x<-186)&(x>-243)&(np.abs(z)<27)&(h>16)&(q.n(30,3,7)<.32),ROCA_CLARA); q.erosiona=.2
    q.flor([("Haya",2),("HojaAncha",3),("Arce",1),("Cornejo",1.5)],8,(.6,1.05),(0,.6),(5,80),mask=x>-168,grupo=80,sep=12); q.flor(PINAR,7,(.6,1),(0,.7),(20,80),mask=(x<-240),sep=9); q.flor([("Helecho",3),("Laurel",1.5),("FlorMorada",1)],9,(.9,1.5),(0,.5),(3,80),grupo=50,sep=6,chico=1); q.flor(ROCAS,1.2,(.7,1.6),(0,.9),(1,80),sep=16); return h

def horas(q):   # cuatro islotes; en cada uno el reloj se quedó detenido
    h=np.full(q.X.shape,-26.,np.float32); C=[(0,-96),(96,0),(0,96),(-96,0)]; k=np.argmin(np.stack([np.hypot(q.u-u,q.v-v) for u,v in C]),0)
    for i,(u,v) in enumerate(C): d=np.hypot((q.u-u)*(1.06,.9,.94,1.08)[i],(q.v-v)*(.9,1.1,1.06,.92)[i])+26*q.n(64,3,1+i)+6*q.n(20,3,9); al=(13,8,20,30)[i]; h=np.maximum(h,mezcla(-26.,5+al*np.clip(1-d/58,0,1)**(.8,1.2,.7,.55)[i]+1.5*q.n(24,3,20+i),paso(80,52,d)))
    r=np.abs(q.r-88+9*q.n(40,2,30)); h=np.maximum(h,mezcla(-26.,.9+1.6*q.n(30,2,31),paso(28,7,r))); d=np.hypot(q.u,q.v)+7*q.n(30,3,32); h=np.maximum(h,mezcla(-26,5.+0*h,paso(36,20,d))); 
    for i,(u,v) in enumerate(C): h=mezcla(h,q.alt(h,u,v),paso(32,20,np.hypot(q.u-u,q.v-v)+4*q.n(20,2,33))); q.arenas.append((q.cx+u,q.cz+v,20))
    q.viste(llano=(PASTO_VIVO,PASTO_VIVO,HOJAS),ladera=TIERRA,roca=ROCA,base=ROCA,playa=ARENA,orilla=3.6); q.pinta((k==1)&(h>3),ARENA_BLANCA); q.pinta((k==2)&(h>4),PASTO_SECO); q.pinta((k==3)&(h>4),PASTO_FRIO); q.pinta((k==3)&(h>22),NIEVE); q.pinta((k==2)&(h>4)&(q.n(30,3,34)>.05),OTONO); f=lambda i:(k==i)&(q.r>44)
    q.flor([("Abedul3",2),("Sauce",1),("SauceM",2)],16,(.5,.9),(0,.6),(4,60),mask=f(0),sep=11); q.flor([("PalmaG",3),("Palma",2)],14,(.9,1.5),(0,.6),(2,60),mask=f(1),sep=10); q.flor([("Arce",3),("Redondo1",2),("Redondo3",2)],16,(.5,.95),(0,.6),(4,60),mask=f(2),sep=11); q.flor(PINAR,20,(.5,.9),(0,.7),(4,60),mask=f(3),sep=9); q.flor([("FlorMorada",3),("Helecho",2),("Planta3",1)],16,(.9,1.5),(0,.6),(3,60),mask=k!=1,sep=6,chico=1); q.pon("Runa",0,0,3.2,0,.5); return h

def telas(q):   # una montaña con ocho crestas que entran al mar como patas
    h=np.full(q.X.shape,-26.,np.float32); r=np.hypot(q.u,q.v)+8*q.n(50,3,1); h=np.maximum(h,-26+142*np.clip(1-r/96,0,1)**.7*(.8+.4*q.c(50,5,2))+0*r); ab=np.hypot((q.u-64)*.8,q.v-14)+7*q.n(40,3,3); h=smax(h,-26+94*np.clip(1-ab/62,0,1)**.5,5)
    for i,a in enumerate((.55,.95,1.75,2.35,3.65,4.35,4.95,5.75)):
        P=[(40*np.cos(a),40*np.sin(a),58,13),(96*np.cos(a+.1),96*np.sin(a+.1),62,11),(140*np.cos(a+.02),140*np.sin(a+.02),34,10),(196*np.cos(a-.16),196*np.sin(a-.16),3,6)]; D,(y,w),_,_=q.linea(P,9,50,70+i); h=np.maximum(h,mezcla(-26.,y*(.86+.3*q.c(26,3,5)),paso(w*2.5,w*.6,D+2*q.n(14,3,6))))
    from scipy.ndimage import distance_transform_edt as edt; d=edt(h<=2.)*4.; h=np.where((h<=2.)&(q.r<206),np.maximum(h,mezcla(3.,-9.,paso(0,34,d+9*q.n(40,2,7)))),h); h=q.llano(h,-6,-4,24,78); q.arenas.append((q.cx+64,q.cz+14,16))
    for a in(.75,3.0,4.65): q.cueva([(120*np.cos(a),120*np.sin(a),4,9,15),(70*np.cos(a),70*np.sin(a),8,12,20),(10*np.cos(a),10*np.sin(a),12,24,34)],6,8)
    q.viste(llano=(MUSGO,HOJAS,ROCA_MUSGO),ladera=ROCA_MUSGO,roca=PIZARRA_OSCURA,base=PIZARRA_OSCURA,playa=CENIZA,orilla=4); q.erosiona=.5; q.flor([("SecoG",1),("Pantano2",1.5),("Pantano3",1.5),("HojaAncha",1)],5,(.7,1.3),(0,.7),(3,100),grupo=60,sep=13); q.flor([("Helecho",3),("Hongos",1),("Laurel",1)],8,(.9,1.5),(0,.6),(3,100),grupo=40,sep=6,chico=1); q.flor(["RocaMedia","Pila1","Colmillo"],2,(.7,1.8),(0,1),(0,100),sep=14,c=PIZARRA_OSCURA); return h

def viejo(q):   # calles torcidas de ladrillo que nunca vieron el sol
    h=11+3*q.n(120,3,1); z=bordes(q,26); h=q.ciudad(h,86,78,17,.42,z,lambda r,x,y,a,f: None if r.random()<.1 or np.hypot(x-6,y-10)<34 else mete(r,["sO","sO","sB","mB","mE","mG","sO"],a,f,(.5,1.15)),30,4,ADOQUIN_OSCURO,PAVIMENTO,CONCRETO_SUCIO,.4,.6,k=1); q.arenas.append((q.cx+6,q.cz+10,28)); q.pinta((np.hypot(q.u-6,q.v-10)<34)&(q.n(20,2,3)<.4),ADOQUIN)
    q.cueva([(-190,-90,9,9,13),(-120,-60,-8,9,13),(-40,-20,-16,10,15),(40,30,-16,10,15),(120,70,-8,9,13),(190,110,9,9,13)],8); q.viste(llano=(ADOQUIN_OSCURO,PAVIMENTO,PASTO_GRIS),ladera=LADRILLO,roca=PIZARRA_OSCURA,base=PIZARRA_OSCURA,playa=CENIZA,senda=ADOQUIN_OSCURO); q.flor(CALLE,3.4,(1,1),(0,.25),(5,40),sep=12,chico=1); q.flor(FAROL,3,(.8,.9),(0,.2),(5,40),sep=26); q.flor([("SecoG",1),("SecoA",2)],1.2,(.6,.9),(0,.3),(5,40),sep=22); return h

def amurallada(q):   # el campo de afuera ya no es de nadie; adentro sigue la ciudad
    r=q.r+13*q.n(110,3,1); h=12+4*q.n(80,4,2); z=paso(152,140,r); h=q.ciudad(h,96,88,19,-.35,z,lambda r_,x,y,a,f: None if r_.random()<.1 else mete(r_,["sO","sS","sT","mC","e2","e7","mF"],a,f,(.42,1.)),14,5,k=1,gasto=.2)
    a=q.a; pu=np.minimum(np.abs(np.angle(np.exp(1j*(a-.5)))),np.abs(np.angle(np.exp(1j*(a-3.3)))))*174; to=np.abs(((a/(2*np.pi)*11)%1)-.5)*99; w=12+6*paso(16,8,to); m=(50+9*paso(16,9,to)+2*q.n(40,2,3))*paso(w+6,w-1,np.abs(r-176))*paso(11,17,pu); h=np.where(m>6,np.maximum(h,m+11),h); q.quieto=np.maximum(q.quieto,paso(206,196,r))
    for s0,s1 in((.72,1.6),(3.5,4.4)): t=np.linspace(0,1,9); h=q.senda(h,[(157*np.cos(s0+(s1-s0)*x),157*np.sin(s0+(s1-s0)*x),12+49*x) for x in t]+[(170*np.cos(s1+.06),170*np.sin(s1+.06),62)],4.5,3,2,ADOQUIN)
    q.viste(llano=(PASTO_GRIS,TIERRA,PASTO_SECO),ladera=TIERRA,roca=PIZARRA,base=PASTEL,playa=CENIZA); q.pinta((np.abs(r-176)<w)&(h>40),ADOQUIN); q.arenas.append((q.cx,q.cz,20)); q.flor(PARQUE,2,(.5,.9),(0,.3),(5,30),mask=r<140,sep=15); q.flor(CALLE,3,(1,1),(0,.2),(5,30),mask=r<140,sep=13,chico=1); q.flor(FAROL,2,(.8,.9),(0,.2),(5,30),mask=r<140,sep=30); q.flor(ARBOL_MUERTO+[("Tocon2",2)],3,(.7,1.2),(0,.4),(5,40),mask=r>204,sep=14); q.flor(["Pua","CercaP2"],1,(1,1.1),(0,.3),(5,40),mask=r>206,sep=18); return h

def canadas(q):   # un laberinto de grietas donde siempre hay alguien esperando
    x=q.X+22*q.n(64,3,1)+6*q.n(22,2,2); z=q.Z+22*q.n(64,3,3)+6*q.n(22,2,4); d1,d2,a,b,_,_,_=celdas(x,z,92,q.S,.95); g=(d2-d1)/2; e1,e2,c,_,_,_,_=celdas(x,z,190,q.S+9,.9); g=np.minimum(g+7*(a>.76),(e2-e1)/2-4); to=52+14*q.n(120,3,5)+16*(a-.5); h=mezcla(9+1.2*q.n(26,2,6),to,.34*paso(5,8,g)+.66*paso(8,12,g+1.5*q.n(12,2,7)))
    for u,v,ra in((-10,20,34),(130,-90,26),(-130,-100,24)): h=mezcla(h,9.+.6*q.n(20,2,8),paso(ra+9,ra-4,np.hypot(q.u-u,q.v-v)+7*q.n(30,3,9))); q.arenas.append((q.cx+u,q.cz+v,ra*.85))
    for P in([(-10,20,9),(40,60,22),(86,64,40),(110,40,56)],[(-130,-100,9),(-100,-50,24),(-110,0,42),(-130,30,54)]): h=q.senda(h,P,6,5,5,TIERRA)
    q.viste(llano=(TIERRA,PASTO_SECO,ARENISCA),ladera=ROCA_OCRE,roca=LIBROS,base=LIBROS,playa=ARENA,empina=(.5,.8)); q.flor([("SecoA",2),("SecoB",2),("Cornejo",1)],2,(.6,1.1),(0,.5),(26,90),sep=16); q.flor([("Maleza",2),("Laurel",1)],4,(.8,1.4),(0,.5),(26,90),grupo=50,sep=7,chico=1); q.flor(["RocaMedia","Pila1","Pila3"],2.2,(.5,1.4),(0,.7),sep=13,c=ROCA_OCRE); q.flor(["CajaM","Barril","Pua","CercaP2"],.9,(1,1.2),(0,.3),(6,20),sep=14); return h

def plato(q):   # un estadio natural hundido, con pantallas y focos alrededor del escenario
    r=np.hypot(q.u,q.v*1.12)+9*q.n(90,3,1); h=20+8*q.n(90,4,2); gr=escalones(np.clip((r-62)*.42,0,60),7,.18); h=mezcla(h,-8+gr+1.*q.n(30,2,3),paso(196,178,r)); bo=paso(206,176,r)*paso(160,186,r); h=h+13*bo*(.6+.8*q.c(50,3,4)); h=mezcla(h,-8+.4*q.n(40,2,5),paso(66,58,r)); h=mezcla(h,-3.5,paso(33,27,q.r)); q.seco|=r<200; q.arenas.append((q.cx,q.cz,27)); q.arenas.append((q.cx+1,q.cz+46,14)); q.quieto=np.maximum(q.quieto,paso(200,180,r))
    for a in(.35,1.95,3.5,5.05): c,s=np.cos(a),np.sin(a); h=q.senda(h,[(222*c,222*s,24),(182*c,182*s,38),(120*c,120*s,16),(60*c,60*s,-8)],7,4,4,CONCRETO_SUCIO)
    for i in range(6): a=i*np.pi/3+.9; q.pon("Cartel",150*np.cos(a),138*np.sin(a),1.15,-np.degrees(a)-90,.5); q.pon("FarolA",96*np.cos(a+.45),90*np.sin(a+.45),1.5,-np.degrees(a+.45)+180,.4)
    q.viste(llano=(TIERRA,CONCRETO_SUCIO,PASTO_GRIS),ladera=CONCRETO_SUCIO,roca=ROCA,base=PIZARRA_OSCURA,playa=CENIZA,orilla=-99); q.pinta((r<172)&(r>64)&(q.n(24,3,6)<.3),CONCRETO_SUCIO); q.pinta((q.r<31),TABLAS); q.pinta((r<62)&(q.r>31),ARENA); q.pinta((r>205)&(h>7),PASTO_GRIS); q.flor([("CajaC",2),("CajaM",2),("Contenedor",1),("Banca",2)],2,(1,1.3),(0,.4),(-9,60),grupo=50,sep=12,chico=1); q.flor(ARBOL_MUERTO+PINAR,2.4,(.7,1.1),(0,.5),(10,70),mask=r>205,sep=15); return h

def repetida(q):   # la misma colina, el mismo árbol y la misma piedra, una y otra vez
    s=q.R-26-q.rr; h=np.where(s>0,2.2+4.6*paso(0,30,s),np.maximum(-26,s*.36)); C=[(0,0),(-98,-34),(-30,-112),(76,-86),(110,26),(44,110),(-62,92)]
    for i,(u,v) in enumerate(C):
        u,v=round((u+q.cx)/4)*4-q.cx,round((v+q.cz)/4)*4-q.cz; x,z=q.u-u,q.v-v; n=lambda l,k:fbm(x+900,z+700,l,3,5150+k); d=np.hypot((x+4)*.86,z*1.1)+15*n(52,1)+4*n(17,2); y=33*np.clip(1-d/49,0,1)**.8*(1+.22*n(26,3)); h=np.maximum(h,6.4+y); al=lambda a,b:None
        for t,a,b,e,g,hu in(("HojaAncha",-9,-7,.85,40,1.),("RocaAlta",20,21,.9,75,.4),("RocaMusgo",-22,13,1.,10,.2),("Tocon",2,27,1.,200,0),("Helecho",-14,4,1.5,0,0),("Helecho",-5,-17,1.3,90,0),("PinoG1",11,-24,.7,0,.6),("Laurel",30,-14,1.2,30,0)): q.pon(t,u+a,v+b,e,g,hu)
        q.cueva([(u+46,v+2,7,6,11),(u+24,v+2,7,7,12),(u+4,v+2,7,10,15)],0)
    q.quieto[:]=1; q.arenas.append((q.cx+22,q.cz+58,18)); q.viste(llano=(PASTO,PASTO,PASTO),ladera=TIERRA,roca=ROCA,base=ROCA,playa=ARENA,orilla=3.4); return h

def cuarentena(q):   # campos abandonados dentro de una zanja que nadie cruza
    h=13+4*q.n(110,3,1)+.8*q.n(22,2,2); r=q.rr; h=mezcla(h,mezcla(-4.,h,paso(5,14,np.abs(r-152))),1); h=h+5*np.exp(-((r-172)/7)**2)*(q.n(40,2,3)>-.3); d1,d2,a,b,_,_,_=celdas(q.X+5*q.n(50,2,4),q.Z+5*q.n(50,2,5),74,q.S,.6); g=(d2-d1)/2; h=h+1.8*np.exp(-(g/3)**2)*(r<138)+.7*np.sin((q.u*np.cos(a*3)+q.v*np.sin(a*3))*.42)*(b>.35)*(r<136)*(g>6)
    for a_ in(.7,3.6): c,s=np.cos(a_),np.sin(a_); h=q.senda(h,[(205*c,205*s,10),(152*c,152*s,11),(90*c,90*s,12),(0,0,13)],6,7,5,ASFALTO_VIEJO); [q.pon("Barrera",(152+w)*c-o*s,(152+w)*s+o*c,1.6,-np.degrees(a_)+90,.1) for w in(-8,8) for o in(-5,5)]
    q.arenas.append((q.cx,q.cz,30)); q.viste(llano=(PASTO_GRIS,PASTO_SECO,BARRO_VERDE),ladera=TIERRA,roca=TIERRA,base=TIERRA,playa=BARRO_VERDE,orilla=2); q.pinta((r<136)&(b>.35)&(g>6)&(a>.5),BARRO); suelta(q,"s3",-40,-30,1.1,20); suelta(q,"sB",46,-44,1.,-40); suelta(q,"s4",30,58,1.1,160)
    q.flor([("SecoG",2),("Cornejo",1),("SecoAb",2)],2,(.7,1.1),(0,.4),(5,40),sep=18); q.flor([("Maleza",4),("Planta3",2),("Helecho",1)],16,(1,1.9),(0,.5),(3,40),grupo=60,sep=5,chico=1); q.flor([("CercaM",2),("AutoG",1),("Contenedor",.6),("Cono",1)],1.4,(1,1),(0,.3),(5,40),sep=15); return h
