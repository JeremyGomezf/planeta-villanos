from motor import *; from motor import _h; from rc1 import ARBOL_MUERTO,PINAR,ROCAS,SUELTAS,espiral,_r; from rc2 import CALLE,FAROL,PARQUE,bordes

def coraza(q):   # placas industriales a distintas alturas, estanques turbios y torres
    d1,d2,a,b,c,_,_=celdas(q.X+10*q.n(70,3,1),q.Z+10*q.n(70,3,2),98,q.S,.75); g=(d2-d1)/2; base=13+4*q.n(120,2,3); h=base+paso(5,11,g)*(3+30*a**1.4)*bordes(q,20)
    po=np.zeros(h.shape)
    for u,v,ra in((-60,60,30),(110,-70,26),(30,150,24)): d=np.hypot(q.u-u+10*q.n(40,2,5),q.v-v+10*q.n(40,2,6)); h=mezcla(h,-3.5,paso(ra+7,ra-3,d)); po=np.maximum(po,paso(ra+12,ra+6,d))
    for t,u,v,g_,e in(("e7",-120,-70,12,.62),("mH",0,-120,-8,.9),("mK",60,-10,30,.85),("e8",130,60,5,.5),("mJ",-40,-20,60,.85),("e2",-130,60,20,.45),("mI",20,80,-12,.7),("e7",150,-150,40,.5)):
        w=max(MED[t][0],MED[t][2])*e*.5; y=max(8,q.alt(h,u,v)); d=np.hypot(q.u-u,q.v-v); h=mezcla(h,y,paso(w+12,w+1,d)); suelta(q,t,u,v,e,g_)
    for P in([(-230,0),(-100,6),(-20,30),(90,20),(230,-30)],[(20,-230),(-60,-90),(-20,30),(60,130),(80,226)]): h=q.senda(h,[(u,v,max(8,min(34,q.alt(h,u,v)))) for u,v in P],10,11,6,ASFALTO)
    q.arenas.append((q.cx-20,q.cz+30,26)); q.viste(llano=(CONCRETO_SUCIO,OXIDO,ASFALTO_VIEJO),ladera=OXIDO,roca=PIZARRA_OSCURA,base=PIZARRA_OSCURA,playa=CENIZA,senda=ASFALTO); q.pinta((po>.5)&(h>0),BARRO_VERDE)
    q.flor([("Tubo",3),("Tanque",2),("Aire",2),("Torre",.35),("CajaC",1.5),("Contenedor",1),("Barril",2)],4.5,(1.6,2.8),(0,.3),(5,60),grupo=70,sep=15); q.flor(["RocaMedia","Pila3"],1,(.6,1.5),(0,.8),sep=16,c=PIZARRA_OSCURA); q.flor(ARBOL_MUERTO,.7,(.6,1),(0,.4),sep=22); q.flor(FAROL,.9,(1,1.1),(0,.2),sep=40); return h

def pisos(q):   # una ciudad sobre una repisa colosal y otra debajo, en la sombra
    h=12+2.5*q.n(110,3,1); e=-(q.v+.28*q.u)+16+26*q.n(110,3,2)+7*q.n(30,3,3); bor=208-q.rr; e=np.minimum(e,bor); on=e>0; top=118+1.4*q.n(80,2,4)-6*paso(9,0,e)
    for u,v,ra in((-130,-70,17),(-70,-150,15),(-30,-40,18),(40,-120,16),(70,-10+-30,15),(130,-110,17),(-10,-190,15),(150,-60,14)): d=np.hypot(q.u-u+3*q.n(20,2,5),q.v-v+3*q.n(20,2,6)); f=ra*(1+.55*np.clip(np.abs(h*0+1),0,1)); yy=paso(ra*2.3,ra*.8,d); h=np.maximum(h,np.where(on&(d<ra),104.,12+24*np.clip(1-(d-ra)/(ra*.9),0,1)**2*(d>=ra)*(d<ra*1.9)+(d<ra)*92.))
    q.losa(on,top-9-20*paso(0,30,e)-3*q.n(34,3,7),top,PAVIMENTO,CONCRETO_SUCIO); z=paso(22,40,e); st=q.ciudad(q.S1.copy(),112,96,24,.32,z,lambda r,x,y,a,f: None if r.random()<.12 else mete(r,["e7","e5","sS","mF","mK","sT","e8"],a,f,(.42,1.)),10,k=2,en="losa"); q.S1=np.where(on,np.minimum(st,125),q.S1).astype(np.float32)
    h2=mezcla(h,h,1); z=bordes(q,34)*(h<30); h=np.where(h<30,q.ciudad(h,92,84,20,-.1,z,lambda r,x,y,a,f: None if r.random()<.2 else (mete(r,["mE","mC","sB","mG"],a,f,(.6,.8)) if r.random()<.5 else tiendas(r,["sA","s1","s3","s4"],a,f,4,1.1)),16,k=1,gasto=.55),h2)
    q.edif=[b for b in q.edif if b["en"]=="losa" or q.alt(h,b["x"]-q.cx,b["z"]-q.cz)<24]
    h=q.senda(h,[(-70,196,12),(-170,130,26),(-216,30,58),(-214,-50,92),(-176,-84,116)],10,15,8,ASFALTO_VIEJO); q.S0=np.where((h>104)&on&(q.u<-140),np.minimum(q.S0,h),q.S0); q.arenas.append((q.cx+60,q.cz+130,28))
    q.viste(llano=(PAVIMENTO,CONCRETO_SUCIO,BARRO_VERDE),ladera=CONCRETO_SUCIO,roca=CONCRETO_SUCIO,base=CONCRETO_SUCIO,playa=CENIZA,senda=ASFALTO_VIEJO); q.flor(CALLE,3,(1,1),(0,.2),(5,30),sep=13,chico=1); q.flor(FAROL,2,(.9,1),(0,.2),(5,30),sep=30); q.flor([("Farol",1),("Jardinera",1.5),("Banca",1),("Redondo3",1.4),("Alto",1)],3,(.7,.9),en="losa",sep=19); return h

def roja(q):   # llanura de polvo rojo con cráteres, un volcán ancho y una grieta
    h=15+7*q.n(130,4,1)+1.6*q.n(26,3,2); d=np.hypot(q.U+80,q.V+70); vo=86*np.clip(1-d/150,0,1)**.9; h=h+np.where(d<30,np.minimum(vo,60),vo)*(1+.06*q.c(40,3,3))
    D,(w,de),_,_=q.linea([(250,-150,20,16),(150,-90,24,26),(70,-60,16,20),(0,30,10,12)],22,80); h=mezcla(h-de*1.0,h,paso(w*.5,w+9,D)); h=np.maximum(h,3.)
    h,_=q.crateres(h,15,14,54,215,.27,.1,donde=lambda u,v:np.hypot(u+80,v+70)>120 and np.hypot(u-110,v-90)>90); h=q.llano(h,110,90,50,13); h=np.maximum(h,3.2)
    q.viste(llano=(ARENA_ROJA,SUELO_ROJO,ARENA_ROJA),ladera=SUELO_ROJO,roca=ROCA_ROJA,base=CANON,playa=ARENA_ROJA); q.erosiona=.45; q.flor(["RocaMedia","Pila1","Pila3","Pila5","RocaAlta"],3.6,(.5,2),(0,.9),grupo=80,sep=14,c=ROCA_ROJA); q.flor("Piedras",4,(1,2),(0,.5),grupo=50,sep=8,c=ROCA_ROJA,chico=1); q.flor([("Tanque",2),("Tubo",2),("CajaC",2),("Antena",.6)],.35,(1.4,2.2),(0,.2),grupo=60,sep=16); return h

def lunas(q):   # lunas caídas, medio enterradas; una se abrió y es hueca
    h=13+6*q.n(100,4,1)+1.4*q.n(22,3,2); LU=[(-86,-52,76,34),(104,46,60,20),(34,-168,40,26),(-120,122,46,2),(150,-88,34,34),(26,158,28,10),(-196,16,22,10)]
    h,_=q.crateres(h,24,8,26,225,.25,.1,donde=lambda u,v:all(np.hypot(u-a,v-b)>R_+22 for a,b,R_,_ in LU) and np.hypot(u+10,v-60)>62)
    for i,(u,v,R_,y) in enumerate(LU):
        d=np.hypot(q.u-u,q.v-v); h=h+15*R_/76*np.exp(-((d-R_*1.04)/(R_*.2))**2)*(.7+.5*q.n(40,2,9)); t=np.sqrt(np.clip(R_*R_-d*d,0,None)); x,z=q.u-u,q.v-v; to=y+t+2.2*q.n(26,3,10+i)
        for k in range(7): a=6.28*_h(q.S,i,k); r_=R_*.72*_h(q.S,i,k,2)**.5; rr=R_*(.1+.2*_h(q.S,i,k,3)); to=to+crater(np.hypot(x-r_*np.cos(a),z-r_*np.sin(a)),rr,rr*.42,rr*.12)*(d<R_*.93)
        q.losa(d<R_-.5,np.maximum(y-t,-6)+1.5*q.n(24,3,20+i),to,REGOLITO,ROCA_AZUL if i%2 else REGOLITO)
    u,v=104,46; d=np.hypot(q.u-u+4,q.v-v-6); t=np.sqrt(np.clip(43**2-d*d,0,None)); on=d<42; q.V0=np.where(on,20-t*.42+q.n(18,2,30),q.V0); q.V1=np.where(on,24+t*.86,q.V1); q.cueva([(u-14,v+18,12,18,34),(u-40,v+56,12,17,34),(u-56,v+82,14,15,30)],4); q.arenas.append((q.cx-10,q.cz+60,40)); h=mezcla(h,13.,paso(66,42,np.hypot(q.u+10,q.v-60)+8*q.n(40,2,31)))
    q.viste(llano=(CENIZA,REGOLITO,ROCA_AZUL),ladera=ROCA_AZUL,roca=ROCA_AZUL,base=ROCA_AZUL,playa=REGOLITO); q.flor(["RocaMedia","Pila1","Pila3","Pila2","RocaAlta"],3.2,(.5,1.9),(0,.9),grupo=70,sep=13,c=REGOLITO); q.flor("Cristal",.5,(2,5),(0,.6),grupo=50,sep=18); return h

def mordida(q):   # una costa a la que algo le arrancó pedazos
    h=48+7*q.n(100,4,1)+1.5*q.n(24,3,2); m=np.full(h.shape,1e9)
    for a,d,R_ in((-.9,212,66),(-.05,226,82),(.85,214,58),(1.75,226,76),(2.75,214,64),(3.65,222,80),(4.5,226,58)):
        u,v=d*np.cos(a),d*np.sin(a); x,z=q.u-u,q.v-v; e=np.hypot(x,z)+4*q.n(20,3,3)+R_*.05*np.cos(9*np.arctan2(z,x)); m=np.minimum(m,e-R_)
    h=np.where(m<30,mezcla(-9+1.5*q.n(20,2,4),h,paso(-3,9,m)),h); h=mezcla(h,np.maximum(h,2.2+3*q.n(26,2,5)),paso(-26,-6,m)*paso(4,-4,m)*(q.n(90,2,6)>0)); h=q.llano(h,0,0,50,47)
    h=q.senda(h,[(108,122,3),(92,70,18),(40,60,34),(10,20,46)],8,12,6,TIERRA); h=q.senda(h,[(-128,-100,3),(-90,-66,20),(-52,-34,40),(-10,-8,46)],8,12,6,TIERRA); q.cueva([(150,20,2,9,14),(90,26,6,12,18),(20,64,4,12,18),(-14,150,2,9,14)],10,4)
    q.viste(llano=(PASTO,PASTO_SECO,TIERRA),ladera=ROCA_ROJA,roca=VETAS,base=VETAS,playa=ARENA_ROJA); q.flor([("SecoG",1),("Cornejo",2),("HayaJoven",2),("Cipres",1)],2.6,(.7,1.2),(0,.5),grupo=70,sep=13); q.flor([("Laurel",2),("Maleza",2)],4,(.9,1.5),(0,.5),grupo=50,sep=6,chico=1); q.flor(["RocaMedia","Pila1","Pila3","Colmillo"],2,(.7,1.9),(0,.9),(1,80),sep=15,c=ROCA_ROJA); return h

def sinterminar(q):   # una tierra en blanco: relieve sin color, cortado como papel roto
    n=q.n(150,4,1); h=12+3*q.n(70,3,2); h=h+30*paso(-.02,.02,n+.07*q.n(24,3,3))+15*paso(.16,.19,n+.05*q.n(18,3,4))+9*np.clip(n,0,1)*q.n(50,3,5); h=h+26*np.exp(-((q.rr-150)/50)**2)*np.clip(q.c(90,4,6)-.4,0,1); h=q.llano(h,-10,30,46); t=paso(40,190,-q.u+50*q.n(80,3,7))
    q.viste(llano=(SAL,ARENA_BLANCA,SAL),ladera=ROCA_BLANCA,roca=ROCA_BLANCA,base=ROCA_BLANCA,playa=ARENA_BLANCA,senda=SAL); q.pinta((t>.5)&(q.n(30,3,8)>-.1),PASTO); q.pinta((t>.7)&(q.n(20,3,9)>.12),HOJAS); q.erosiona=.35
    q.flor([("SecoG",1),("SecoAb",1.4),("SecoA",1)],1.5,(.8,1.5),(0,.4),grupo=80,sep=20,c=ROCA_BLANCA); q.flor(["RocaMedia","Pila1","Pila3"],1.4,(.6,1.8),(0,.8),grupo=70,sep=16,c=ROCA_BLANCA); q.flor(PARQUE,5,(.6,1),(0,.4),mask=t>.75,sep=12); return h

def plomo(q):   # cerros rojos de cima plana, un cañón con río y un fuerte de madera
    h=17+5*q.n(110,4,1)+1.5*q.n(24,3,2)
    for i,(u,v,al,ra) in enumerate(((-96,-110,104,40),(-176,-20,74,28),(60,-168,86,30),(150,-90,120,36),(182,60,66,26),(-120,110,92,34),(40,176,58,26),(-20,-60,54,15),(100,-20,70,12))):
        d=np.hypot(q.u-u+15*q.n(44,3,10+i),(q.v-v)*1.15+15*q.n(44,3,30+i)); h=np.maximum(h,17+al*(.36*np.clip(1-(d-ra)/(ra*1.35),0,1)**1.7*(d>ra)+(d<=ra)*.36+.64*paso(ra*1.06,ra*.88,d+2.4*q.n(11,3,50+i))))
    D,_,_,_=q.linea([(-290,70),(-190,60),(-96,30),(-10,66),(70,40),(150,110),(290,130)],24,80); h=mezcla(-5+q.n(20,2,3),h,paso(13,34,D+4*q.n(20,3,4))); h=q.llano(h,30,-90,44,18); q.quieto=np.maximum(q.quieto,paso(40,14,D)*.4)
    q.viste(llano=(ARENA_ROJA,SUELO_ROJO,PASTO_SECO),ladera=ARENISCA_ROJA,roca=CANON,base=CANON,playa=ARENA_ROJA); q.erosiona=.5; q.flor([("SecoA",2),("SecoB",2),("SecoG",.7)],1.4,(.7,1.2),(0,.5),sep=20); q.flor([("Maleza",2),("Laurel",1.5),("Piedras",1)],5,(.8,1.4),(0,.5),grupo=60,sep=8,chico=1); q.flor(["RocaMedia","Pila1","Pila3","RocaAlta"],2.2,(.6,1.8),(0,.8),grupo=80,sep=15,c=ROCA_ROJA)
    for u,v,g in((0,-118,0),(62,-114,40),(66,-62,200)): q.pon("TorreD",u,v,1.4,g,.6)
    for i in range(9): a=i*.7; q.pon("Pua",30+46*np.cos(a),-90+46*np.sin(a),1.,-np.degrees(a)+90,.3)
    for u,v,g in((22,-70,30),(44,-104,170)): q.pon("Tienda1",u,v,1.1,g,.3)
    q.pon("Puente",-10,66,1.9,80,-5.5,y=8.); return h

def colosos(q):   # cráteres que sirven de arena y el esqueleto de un coloso
    h=29+7*q.n(120,4,1)+1.6*q.n(26,3,2)
    for i,(u,v,R_) in enumerate(((-66,44,74),(112,-74,54),(66,136,46),(-120,-130,40))): d=np.hypot(q.u-u,q.v-v)+8*q.n(60,3,10+i); h=np.where(d<R_*1.7,mezcla(8+.8*q.n(40,2,3),h,paso(R_*.8,R_*1.02,d))+13*np.exp(-((d-R_*1.12)/(R_*.17))**2)*(.7+.6*q.c(40,3,4)),h); q.arenas.append((q.cx+u,q.cz+v,R_*.7))
    for a,b in(((-66,44),(-190,60)),((112,-74),(210,-20)),((66,136),(130,196)),((-66,44),(66,136)),((112,-74),(20,-160))): D,_,_,_=q.linea([a,((a[0]+b[0])/2+10,(a[1]+b[1])/2),b],10); h=mezcla(np.minimum(h,11+.0*h),h,paso(8,22,D))
    q.pon("Calavera",-10,-104,8.,150,14,z=12); 
    for i in range(8): u=30+i*17; v=-116-i*4+3*np.sin(i); q.pon("Espinazo",u+4,v,3.1,75,3) if i%3==1 else None; q.pon("Costilla",u,v-22,(5.4-.35*abs(i-3)),-8+i*2,4); q.pon("Costilla",u,v+22,(5.4-.35*abs(i-3)),172+i*2,4)
    q.pon("Cola",190,-150,5,70,6); q.pon("Hueso",-60,-150,6.5,30,6,x=80); q.pon("Cuerno",40,30,6,30,5,z=16); q.viste(llano=(ARENA,PASTO_SECO,ARENISCA),ladera=ARENISCA,roca=ROCA_OCRE,base=ROCA_OCRE,playa=ARENA); q.erosiona=.55
    q.flor([("SecoA",1),("SecoB",1),("Cornejo",1),("Palma",2)],1.6,(1,1.7),(0,.5),grupo=80,sep=18); q.flor([("Maleza",2),("Piedras",2),("Laurel",1)],4,(.9,1.5),(0,.6),grupo=60,sep=8,chico=1); q.flor(["RocaMedia","Pila1","Pila5","RocaAlta"],2,(.6,1.9),(0,.8),sep=16,c=ROCA_OCRE); q.flor("Pua",.5,(1,1.3),(0,.3),grupo=70,sep=24); return h

def dunas(q):   # dunas altas, un oasis y un templo tragado por la arena
    h=11+oleaje(q.X,q.Z,128,30,.5,q.S)+oleaje(q.X,q.Z,46,5,.8,q.S+9)+24*np.exp(-(np.hypot(q.u-120,q.v+110)/80)**2); d=np.hypot(q.u-76,(q.v-74)*1.2)+9*q.n(40,3,1); h=mezcla(h,8,paso(90,52,d)); h=mezcla(h,-5,paso(38,22,d)); q.quieto=np.maximum(q.quieto,paso(80,50,d))
    x,z=q.u+84,q.v+58; c_,s_=np.cos(.5),np.sin(.5); a,b=np.abs(x*c_+z*s_)+2.5*q.n(16,3,2),np.abs(-x*s_+z*c_)+2.5*q.n(16,3,3); m=np.maximum(a,b); te=np.full(h.shape,-99.); 
    for i in range(6): te=np.where(m<68-i*10,14+i*10.,te)
    h=np.maximum(h,te+q.n(12,2,4)); q.pinta(h<te+3,ROCA_OCRE); ex=np.cos(.5),np.sin(.5); q.cueva([(-84+92*ex[0],-58+92*ex[1],16,7,13),(-84+40*ex[0],-58+40*ex[1],9,8,14),(-84,-58,6,20,22)],1); h=q.llano(h,-10,-10,34,12); q.arenas.append((q.cx-84,q.cz-58,14))
    for i in range(6): q.pon("Pilar" if i%2 else "PilarR",-84+104*ex[0]+(i//2)*14*ex[0]+(9 if i%2 else -9)*-ex[1],-58+104*ex[1]+(i//2)*14*ex[1]+(9 if i%2 else -9)*ex[0],2.6,30*i,.5,c=ROCA_OCRE)
    for g in(-1,1): q.pon("Estatua",-84+88*ex[0]-g*15*ex[1],-58+88*ex[1]+g*15*ex[0],2.6,-28+180,.5,c=ROCA_OCRE)
    q.viste(llano=(ARENA,ARENA,ARENA),ladera=ARENA,roca=ARENISCA,base=ARENISCA,playa=ARENA,empina=(.95,1.35),senda=ARENA); q.pinta((d<60)&(d>24)&(q.n(20,3,5)>-.25),PASTO_VIVO); q.flor([("Palma",3),("PalmaG",3)],16,(1,1.7),(0,.6),(.5,20),mask=(d>30)&(d<62),sep=9); q.flor([("Helecho",1),("Planta3",1),("Maleza",1)],20,(1,1.6),(0,.6),(.5,20),mask=(d>26)&(d<58),sep=5,chico=1); q.flor(["RocaMedia","Pila5"],.6,(.6,1.6),(0,.7),sep=22,c=ROCA_OCRE); q.flor([("SecoA",1),("Costillita",1),("PilarR",1)],.45,(1,2),(0,.5),sep=30,hunde=.4); return h

def tirano(q):   # páramo de barro partido con una mesa-fortaleza de una sola subida
    d1,d2,a,_,_,_,_=celdas(q.X+7*q.n(40,3,1),q.Z+7*q.n(40,3,2),44,q.S,.9); h=14+4*q.n(110,3,3)+1.2*a-2.6*paso(5,1.5,(d2-d1)/2)*(q.n(90,2,4)>-.1); r=np.hypot(q.u-14,q.v+24)+13*q.n(80,3,5)+4*q.n(24,3,6); h=np.maximum(h,mezcla(h,34,paso(132,100,r))); h=mezcla(h,106+1.2*q.n(40,2,7),paso(96,84,r)); q.arenas.append((q.cx+14,q.cz-24,34)); h=h+8*np.exp(-((r-80)/6)**2)*(q.n(40,2,8)>-.2)*(r<96)
    h=q.senda(h,[(150,170,15),(156,60,36),(120,-70,58),(40,-150,80),(-40,-116,98),(-26,-70,106)],9,12,7,TIERRA); h=q.llano(h,-130,110,46,14)
    for i in range(7): a=i*.9+.3; q.pon("TorreD" if i%2 else "Pua",14+76*np.cos(a),-24+76*np.sin(a),1.7 if i%2 else 1.3,-np.degrees(a)+90,.5)
    q.pon("Trono",14,-62,3.4,0,.4); q.pon("Tienda3",-24,-10,1.6,40,.3); q.pon("Tienda1",54,-6,1.6,200,.3); q.viste(llano=(TIERRA,SUELO_ROJO,CENIZA),ladera=OXIDO,roca=PIZARRA,base=OXIDO,playa=CENIZA); q.pinta(((d2-d1)/2<3.4)&(h<30)&(q.n(90,2,4)>-.1),BARRO); q.erosiona=.4
    q.flor(ARBOL_MUERTO,1.3,(.8,1.4),(0,.5),sep=20); q.flor([("Pua",2),("CajaM",2),("Barril",2),("AutoG",1.5),("AutoV",1),("Tanque",1)],1.6,(1,1.5),(0,.35),grupo=70,sep=14,ladea=6); q.flor(["RocaMedia","Pila1","Pila3","RocaAlta"],2,(.6,1.9),(0,.8),grupo=80,sep=15,c=OXIDO); return h

def baldias(q):   # cárcavas de colores, un salar y una carretera rota
    r=np.hypot((q.u-30)*.8,(q.v-40)*1.25)+44*q.n(110,4,1); c=q.c(74,6,2); h=12+3*q.n(90,3,3)+76*c**1.9*paso(70,150,r)*paso(1.08,.7,q.rr/q.R); h=mezcla(h,8.2+.2*q.n(30,2,4),paso(84,62,r)); q.arenas.append((q.cx+30,q.cz+40,56)); q.quieto=np.maximum(q.quieto,paso(90,70,r))
    P=[(-260,-120),(-150,-70),(-60,-30),(30,-34),(130,-80),(250,-90)]; h=q.senda(h,[(u,v,y) for (u,v),y in zip(P,(12,17,13,11,18,12))],10,18,8,None); D,_,_,av=q.linea(P,8,60); q.pinta((D<9)&(q.n(22,3,5)<.12)&(np.abs(av-270)>14),ASFALTO_VIEJO)
    q.viste(llano=(ARENISCA,ARENA_ROJA,PASTO_SECO),ladera=VETAS,roca=VETAS,base=VETAS,playa=ARENA,empina=(.5,.8)); q.pinta((r<70)&(q.n(24,3,6)<.36),SAL); q.erosiona=1
    for u,v,g,t in((-120,-58,30,"AutoG"),(-40,-24,200,"AutoV"),(60,-44,80,"Sedan"),(170,-88,10,"AutoG")): q.pon(t,u,v,1.,g,.8,x=6,z=4)
    q.flor([("SecoA",2),("SecoB",2)],.9,(.8,1.3),(0,.4),(5,40),sep=22); q.flor([("Maleza",2),("Piedras",2)],3,(.8,1.4),(0,.4),(5,40),grupo=60,sep=8,chico=1); q.flor(["RocaMedia","Pila5","Pila1"],1.6,(.6,1.7),(0,.6),(5,40),sep=16,c=ROCA_OCRE); return h

def marseco(q):   # el fondo de un mar sin agua, más bajo que el mar de afuera
    r=q.rr; bo=13+7*q.c(60,3,1); d=np.hypot(q.u,q.v)+12*q.n(80,3,2); fo=-13+6*q.n(80,4,3)+1.5*q.n(20,3,4); h=mezcla(fo,bo,paso(118,164,d)); q.seco|=d<186
    d1,d2,a,b,c,_,_=celdas(q.X+7*q.n(30,3,5),q.Z+7*q.n(30,3,6),46,q.S,.9); rad=11+9*a; co=(c>.42)&(d<150); h=np.where(co,np.maximum(h,fo+(9+20*b)*np.clip(1.12-(d1/rad)**2,0,1)**.5*(1+.2*q.n(8,2,7))),h); D,_,_,_=q.linea([(-90,-40),(-20,10),(50,-10),(100,40)],16); h=np.where(d<150,mezcla(np.minimum(h,-22+q.n(16,2,8)),h,paso(8,26,D)),h); h=q.llano(h,-10,74,36,-11); h=q.senda(h,[(20,190,13),(60,140,4),(30,100,-9)],8,10,5,ARENA_BLANCA); h=q.senda(h,[(-190,-40,13),(-140,-60,2),(-90,-50,-12)],8,10,5,ARENA_BLANCA)
    q.viste(llano=(ARENA_BLANCA,SAL,ARENA),ladera=ROCA_ROSA,roca=ROCA_ROSA,base=ROCA_ROSA,playa=ARENA_BLANCA,orilla=-99,senda=ARENA_BLANCA); q.pinta(co&(d1<rad*1.05),ROCA_ROSA); q.pinta(co&(d1<rad*.9)&(b>.55),ROCA_MORADA); q.pon("Espinazo",70,74,5,40,7); q.pon("Calavera",30,56,3,200,2); q.pon("Cola",-66,30,4,100,3)
    q.flor([("Vena",2),("HongoRaro",2),("SecoG",1),("SecoAb",1.4)],5,(.7,1.5),(0,.7),(-30,12),grupo=50,sep=12,c=ROCA_ROSA); q.flor([("Piedras",2),("Costillita",1)],3,(1,2),(0,.5),(-30,12),sep=10,chico=1); return h

def ecos(q):   # murallas de roca en ondas, como si un golpe hubiera quedado congelado
    r=q.r+11*q.n(90,3,1)+3*q.n(24,3,2); h=13+1.5*q.n(60,3,3)
    for i,(R_,al,w) in enumerate(((58,15,8),(94,24,10),(132,34,12),(172,27,12))):
        a=q.a+i*1.9; hue=np.minimum(np.abs(np.angle(np.exp(1j*(a-.4)))),np.abs(np.angle(np.exp(1j*(a-2.9)))))*R_; h=h+al*(.8+.4*q.c(36,3,5+i))*paso(w*1.5,w*.5,np.abs(r-R_))*paso(10,24,hue+5*q.n(18,2,20))
    h=np.maximum(h,13+66*paso(12,5.5,np.hypot(q.u-3,q.v+2)+2*q.n(10,2,30))); q.arenas.append((q.cx,q.cz,36)); q.viste(llano=(ARENA,ARENISCA,PASTO_SECO),ladera=ARENISCA,roca=ROCA_OCRE,base=VETAS,playa=ARENA,senda=ARENISCA); q.erosiona=.3
    q.flor([("SecoA",1),("SecoB",1),("Cornejo",1)],1.2,(.7,1.2),(0,.4),sep=22); q.flor([("Maleza",2),("Piedras",2)],4,(.8,1.4),(0,.4),grupo=60,sep=8,chico=1); q.flor(["RocaMedia","Pila5"],1.4,(.6,1.5),(0,.6),sep=17,c=ROCA_OCRE); return h
