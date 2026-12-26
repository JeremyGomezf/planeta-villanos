from motor import *; from motor import _h; from rc1 import ARBOL_MUERTO,PINAR,ROCAS,SUELTAS,espiral,_r
PARQUE=[("Arce",2),("HojaAncha",2),("Cornejo",1.5),("Redondo1",1),("Redondo3",1),("HayaJoven",1)]
CALLE=[("AutoG",2),("AutoM",2),("AutoV",1),("Sedan",2),("Taxi",1),("Contenedor",1),("Basurero",1.5),("Buzon",1),("Hidrante",1.5),("Banca",1),("Barrera",1.5),("Cono",1.5)]
FAROL=[("Farol",1)]
def bordes(q,w=30): return paso(q.R+6,q.R-w,q.rr)

def doble(q):   # dos ciudades que chocaron: un canal en medio, otra ciudad colgada encima y otra enterrada
    D,_,lado,_=q.linea([(-16,-360),(16,-150),(-12,10),(10,150),(-14,360)],22,130); E=paso(-20,20,q.u); h=mezcla(12.,27.,E)+3*q.n(140,3,1); h=mezcla(-13+2*q.n(24,2,2),h,paso(27,34,D+2.5*q.n(18,3,3)))
    h=h+(q.u>0)*9*np.exp(-((D-44)/11)**2)*paso(-.1,.3,q.n(40,3,4)); z=bordes(q)*paso(48,60,D)
    h=q.ciudad(h,118,104,26,.1,z*(q.u<0),lambda r,x,y,a,f: None if r.random()<.14 else mete(r,["sO","sO","mB","mE","mC","e1","sB"],a,f,(.6,1.05)),22,k=1)
    h=q.ciudad(h,128,112,30,-.22,z*(q.u>0),lambda r,x,y,a,f: None if r.random()<.14 else mete(r,["e8","e7","e5","mF","mG","e2","mK"],a,f,(.5,1.)),14,k=2)
    x=q.u-10; y=q.v+36; d=np.hypot(x*.92,y*1.08)+13*q.n(66,3,5); t=np.clip(1-d/82,0,1); q.losa(d<78,164-46*t**.7+6*q.n(24,3,6),176+2.2*q.n(44,3,7)-3*paso(66,78,d),PASTO_VIVO,ROCA_CLARA)
    q.escalera([(118,120,30),(150,70,56),(158,0,88),(130,-80,116),(60,-138,142),(-20,-146,160),(-28,-118,172)],ROCA_CLARA); 
    for u,v,e in((-20,-60,.8),(44,-26,.9),(8,8,.7)): q.pon("ArbolRaro",u+10,v-10,e,q.rng.uniform(0,360),1,en="losa")
    suelta(q,"sT",14,-46,.8,20,"losa"); q.arenas.append((q.cx-90,q.cz+10,28))
    q.cueva([(-52,236,13,11,16),(-126,262,-8,11,17),(-206,206,-32,12,19),(-226,116,-54,15,24),(-176,50,-66,34,34)],4); q.cueva([(-176,50,-66,56,40),(-110,20,-67,74,54),(-60,-40,-66,52,42)],12,7); q.cueva([(-60,-40,-66,30,30),(0,-60,-66,24,26),(76,-40,-66,54,40)],8,6)
    for t,u,v,g,e in(("sB",-140,40,20,.9),("sA",-100,-16,-30,.9),("s3",-86,48,100,1),("sB",84,-40,200,.9)): suelta(q,t,u,v,e,g,"cueva")
    q.flor([("HongoG",2),("HongoG2",2)],2.5,(1.2,3.6),en="cueva",sep=13); q.flor("Farol",.5,(.8,.9),en="cueva",sep=36)
    q.viste(llano=(PAVIMENTO,CONCRETO_SUCIO,PASTO),ladera=CONCRETO_SUCIO,roca=ROCA,base=ROCA,playa=ARENA,senda=ASFALTO_VIEJO); q.flor(PARQUE,2.2,(.6,1),(0,.4),(5,60),grupo=70,sep=14); q.flor(CALLE,3.4,(1,1),(0,.25),(5,60),sep=13,chico=1); q.flor(FAROL,1.2,(.9,1),(0,.2),(5,60),sep=34); return h

def vigilada(q):   # todo mira hacia la torre de la loma
    h=14+5*q.n(130,3,1); r=q.r+9*q.n(80,3,2); y=np.select([r<50,r<118,r<182],[66.,42.,24.],14.); 
    for r0,a,b in((50,66,42),(118,42,24),(182,24,14)): y=np.where(np.abs(r-r0)<16,mezcla(a,b,paso(r0-9,r0+9,r)),y)
    h=mezcla(h,y+1.2*q.n(60,2,3),bordes(q,50)); suelta(q,"e8",0,0,.56,30); q.quieto=np.maximum(q.quieto,paso(200,185,r)); rng=q.rng
    for rad,n,al in((86,7,("mE","sO","mC")),(151,12,("sO","mC","mE","sB")),(206,13,("sB","s3","sA","s1"))):
        a0=rng.uniform(0,6)
        for i in range(n):
            a=a0+i*2*np.pi/n+rng.uniform(-.07,.07)
            if rng.random()<.16: continue
            t=str(rng.choice(al)); e=.82 if t[0] in"ms" and rad<200 else 1.; x,z=rad*np.cos(a),rad*np.sin(a); suelta(q,t,x,z,e,-np.degrees(a)+90)
            w=max(MED[t][0],MED[t][2])*e*.5; d=np.hypot(q.u-x,q.v-z); h=mezcla(h,q.alt(h,x,z),paso(w+12,w+2,d))
    for a in(.5,2.7,4.6): c,s=np.cos(a),np.sin(a); h=q.senda(h,[(38*c,38*s,66),(70*c-14*s,70*s+14*c,48),(118*c-8*s,118*s+8*c,34),(150*c+6*s,150*s-6*c,24),(215*c,215*s,14)],8,8,5,PIEDRA_PULIDA)
    an=np.minimum(np.abs(r-118),np.abs(r-182)); q.viste(llano=(PASTO_VIVO,PASTO,PASTO_VIVO),ladera=PAVIMENTO,roca=CONCRETO,base=CONCRETO,playa=ARENA,senda=PIEDRA_PULIDA); q.pinta((r<62)|(np.abs(r-118-15)<8)|(np.abs(r-182-14)<8)|(np.abs(r-66)<7),PAVIMENTO); q.arenas.append((q.cx+110,q.cz-40,22))
    q.flor([("Redondo1",2),("Redondo3",2),("Alto",2),("Arce",1)],4,(.6,.9),(0,.35),(6,60),sep=17); q.flor(FAROL,1.6,(.8,.9),(0,.2),sep=32); q.flor([("Banca",2),("Jardinera",2),("Buzon",1),("AutoM",1),("Sedan",1)],2,(1,1),(0,.2),sep=12,chico=1); return h

def cuspide(q):   # mesa blanca en tres gradas, plazas y jardines, con dos rampas anchas
    r=q.r+20*q.n(100,3,1)+6*q.n(30,3,2); h=15+6*q.n(90,3,3); h=mezcla(h,32+1.5*q.n(50,2,4),paso(206,194,r)); h=mezcla(h,64+1.5*q.n(50,2,5),paso(146,134,r)); h=mezcla(h,96+.8*q.n(50,2,6),paso(88,76,r)); q.arenas.append((q.cx+8,q.cz+30,30))
    for sg in(1,-1): h=q.senda(h,[(sg*40,sg*244,14),(sg*70,sg*186,32),(sg*20,sg*150,44),(-sg*30,sg*124,64),(-sg*50,sg*96,76),(-sg*10,sg*62,96)],13,10,6,PIEDRA_PULIDA)
    h=q.senda(h,[(230,-20,14),(196,10,24),(168,-30,33)],11,10,6,PIEDRA_PULIDA); suelta(q,"e6",0,-34,.46,8)
    for t,u,v,g,e in(("e2",-112,20,80,.5),("e3",108,-46,-60,.42),("sT",60,-108,30,.8),("sT",-70,-100,140,.8),("e2",150,100,40,.42),("e3",-170,-60,75,.42)): x=q.alt(h,u,v); w=MED[t][0]*e*.55; d=np.hypot(q.u-u,q.v-v); h=mezcla(h,x,paso(w+16,w,d)); suelta(q,t,u,v,e,g)
    for i in range(12): a=i*np.pi/6+.1; q.pon("Estatua" if i%3 else "Arco",66*np.cos(a),66*np.sin(a),1.7 if i%3 else 2.4,-np.degrees(a)+90,.4)
    q.viste(llano=(PASTO_VIVO,PASTO_VIVO,PIEDRA_PULIDA),ladera=ROCA_BLANCA,roca=ROCA_BLANCA,base=ROCA_BLANCA,playa=ARENA_BLANCA,senda=PIEDRA_PULIDA); q.pinta((r<74)&(q.n(40,3,7)<.25),PIEDRA_PULIDA); q.quieto=np.maximum(q.quieto,paso(215,200,r))
    q.flor([("Alto",3),("Sauce",1.5),("SauceM",1.5),("Abedul3",1),("Redondo3",1)],4,(.6,1),(0,.35),(8,120),grupo=60,sep=15); q.flor([("Rododendro",2),("Laurel",1),("FlorMorada",1.5),("Jardinera",.6)],5,(1,1.5),(0,.4),grupo=40,sep=7,chico=1); q.flor("PilarR",.5,(1.6,2.4),(0,.3),sep=30); return h

def piedra(q):   # torres naturales de caliza, juntas como un centro de ciudad, con puentes de roca
    h=11+4*q.n(80,4,1)+1.2*q.n(20,2,2); f=lambda x,z:np.clip(1.25-np.hypot(x,z)/270,.45,1.1); h,t=agujas(q,h,64,13,25,44,150,f,.3,k=1,filo=.8); libre=paso(58,40,np.hypot(q.u-6,q.v-12)+8*q.n(40,2,3)); h=mezcla(h,11+q.n(30,2,4),libre); q.arenas.append((q.cx+6,q.cz+12,38)); h=mezcla(h,11+q.n(30,2,4),paso(44,30,np.hypot(q.u+110,q.v+96)+8*q.n(40,2,5)))
    for a,b,y in(((-70,-20),(-20,60),52),((60,-70),(104,0),60),((-10,-110),(60,-120),46),((40,110),(110,90),44),((-120,60),(-70,120),40),((130,30),(150,-50),50)): D,_,_,av=q.linea([a,((a[0]+b[0])/2+8,(a[1]+b[1])/2-8),b],9,40); q.losa((D<7.5+2*q.n(18,2,8))&(h<y+8),y-9-1.5*q.n(16,2,9)-7*(1-np.sin(np.clip(av/av.max(),0,1)*np.pi)),y+q.n(20,2,10)+2.*D*0,LIBROS,LIBROS)
    q.viste(llano=(HOJAS,MUSGO,TIERRA),ladera=ROCA_CLARA,roca=ROCA_CLARA,base=ROCA_CLARA,playa=ARENA); q.pinta((h>40)&(q.n(20,2,12)>-.2),MUSGO); q.erosiona=.25
    q.flor([("HojaAncha",2),("Cornejo",2),("Laurel",2),("SecoG",1)],5,(.7,1.2),(0,.5),grupo=50,sep=11); q.flor([("Helecho",3),("Laurel",1),("Maleza",1)],9,(1,1.8),(0,.5),grupo=40,sep=5,chico=1); q.flor([("HayaJoven",2),("PinoS",1)],6,(.7,1.2),(0,.7),(40,170),sep=8); q.flor(["RocaMedia","Pila1","Pila3"],1.8,(.8,1.8),(0,.6),(5,30),sep=14,c=ROCA_CLARA); return h

def telones(q):   # lomas doradas alrededor de un pueblo de utilería
    r=np.hypot(q.u,q.v-30)+16*q.n(90,3,1); h=12+q.n(60,3,2)+72*paso(96,190,r)*paso(.9,-.3,np.sin(q.a))*(.7+.5*q.c(90,4,3)); h=h+7*q.n(70,3,4)*paso(90,130,r); h=mezcla(h,12+.8*q.n(50,2,5),paso(118,96,r)); q.arenas.append((q.cx,q.cz+36,30))
    h=q.senda(h,[(-60,110,12),(-150,60,22),(-176,-30,44),(-120,-110,62),(-30,-150,76)],8,10,7,TIERRA); h=q.senda(h,[(-126,40,12),(-60,30,12),(0,36,12),(64,28,12),(126,40,12)],13,8,4,ASFALTO_VIEJO)
    for i,(t,u,v,g,e) in enumerate((("sO",-96,-10,0,.7),("mB",-52,-14,0,.62),("s3",-12,-6,0,1),("mC",36,-18,0,.6),("sO",88,-12,0,.6),("s4",-104,76,180,1),("s3",-70,80,180,1),("sB",-20,84,180,1),("s1",24,74,180,1),("s2",50,76,180,1),("mM",88,84,180,.6))): suelta(q,t,u,v,e,g+q.rng.uniform(-4,4))
    for u,v,g,e in((-40,-140,10,1.5),(20,-160,-8,1.7),(84,-146,-24,1.5)): q.pon("Cartel",u,v,e,g,.5)
    q.viste(llano=(PASTO_SECO,TIERRA,PASTO_SECO),ladera=ARENISCA,roca=ROCA_OCRE,base=ROCA_OCRE,playa=ARENA,senda=TIERRA); q.erosiona=.5; q.flor([("Alto",2),("Cipres",3),("Cornejo",1),("HojaAncha",1)],2.6,(.6,1),(0,.6),grupo=80,sep=15); q.flor([("Laurel",2),("Maleza",1),("Piedras",1)],5,(.9,1.5),(0,.7),grupo=50,sep=6,chico=1); q.flor(["CajaC","CajaM","FarolT","Contenedor","AutoG","AutoV"],2,(1,1.2),(0,.15),(5,20),grupo=60,sep=12); return h

def tranquilas(q):   # colinas de barrio: jardines, arces y una calle curva
    h=22+17*q.n(140,4,1)+2.2*q.n(34,2,2); P=[(-240,60),(-150,20),(-70,56),(0,10),(80,-20),(150,30),(236,10)]; y=[max(8,q.alt(h,u,v)*.8+4) for u,v in P]; h=q.senda(h,[(u,v,b) for (u,v),b in zip(P,y)],9,20,8,ASFALTO_VIEJO,lam=90); h=q.senda(h,[(0,10,y[3]),(-20,-90,20),(30,-170,24)],7,16,8,ASFALTO_VIEJO)
    rng=q.rng
    for i,(u,v,g,t) in enumerate(((-190,8,20,"s3"),(-172,72,190,"s1"),(-104,-2,-20,"s3"),(-88,92,160,"s4"),(-30,64,190,"s3"),(26,-34,10,"s2"),(52,30,190,"s3"),(110,-60,0,"s3"),(122,50,170,"s5"),(178,-16,10,"s3"),(-60,-90,90,"s3"),(24,-110,-90,"s1"),(-10,-150,80,"s3"))): d=np.hypot(q.u-u,q.v-v); h=mezcla(h,q.alt(h,u,v)+1,paso(34,20,d)); suelta(q,t,u,v,1.05,g+rng.uniform(-8,8))
    h=q.llano(h,110,120,40); h=q.llano(h,-120,-130,36); q.viste(llano=(PASTO_VIVO,PASTO,HOJAS),ladera=PASTO,roca=TIERRA,base=TIERRA,playa=ARENA,senda=ASFALTO_VIEJO)
    q.flor([("Arce",4),("HojaAncha",2),("Haya",1),("Redondo1",1),("Cornejo",1.5)],5,(.6,1.05),(0,.5),grupo=110,sep=15); q.flor([("Rododendro",2),("Laurel",2),("Helecho",1)],5,(.9,1.3),(0,.5),grupo=50,sep=7,chico=1); q.flor([("CercaM",3),("Buzon",1),("AutoM",1),("Sedan",1),("Banca",1)],1.6,(1,1),(0,.25),grupo=60,sep=13,chico=1); return h

def jardin(q):   # terrazas con agua, sauces en flor y edificios bajos entre ellos
    b=26+30*q.n(150,3,1)+8*q.n(60,2,2)-10*paso(120,40,q.rr); h=escalones(b,11,.22)+.7*q.n(26,2,3); h=np.where(h<5,np.minimum(h,-3.2),h); q.quieto[:]=.6; h=q.llano(h,-10,70,38,14)
    for P in([(-210,-70),(-120,-30),(-30,10),(60,-10),(150,30),(230,20)],[(-40,-220),(-20,-120),(-30,10),(10,110),(-10,226)]): h=q.senda(h,[(u,v,max(6,q.alt(h,u,v))) for u,v in P],7,9,8,PIEDRA_PULIDA)
    rng=np.random.default_rng(q.S); pu=0
    for _ in range(400):
        a,r=rng.uniform(0,6.28),200*np.sqrt(rng.random()); u,v=r*np.cos(a),r*np.sin(a); y=q.alt(h,u,v)
        if pu>=11 or y<7 or any(np.hypot(u+q.cx-e["x"],v+q.cz-e["z"])<82 for e in q.edif) or np.hypot(u+10,v-70)<76: continue
        t=str(rng.choice(["sT","mC","sO","e2","mE"])); e=dict(sT=.8,mC=.75,sO=.72,e2=.42,mE=.75)[t]; w=max(MED[t][0],MED[t][2])*e*.55; d=np.hypot(q.u-u,q.v-v); h=mezcla(h,y,paso(w+13,w+2,d)); suelta(q,t,u,v,e,rng.uniform(0,360)); pu+=1
    q.viste(llano=(PASTO_VIVO,PIEDRA_PULIDA,MUSGO),ladera=ROCA_CLARA,roca=ROCA_CLARA,base=ROCA_CLARA,playa=PASTO_VIVO,orilla=1.,senda=PIEDRA_PULIDA); q.flor([("Sauce",3),("SauceM",3),("SauceS",2),("Cornejo",1),("Arce",1)],5.5,(.6,1),(0,.4),(5,90),grupo=70,sep=14); q.flor([("Rododendro",2),("FlorMorada",2),("Laurel",1),("Planta3",1.5),("Jardinera",.7)],8,(1,1.5),(0,.4),(5,90),grupo=40,sep=6,chico=1); q.flor([("Nenufar",1)],7,(.9,1.8),(0,.6),(-7,-1.5),grupo=40,sep=6,flota=1); return h

def muralla(q):   # edificios colosales: caminar por sus calles es como ir por el fondo de un cañón
    h=13+2*q.n(120,3,1); d=q.rr-(q.R-16); h=h+34*np.exp(-(d/15)**2)*paso(-.55,-.2,q.n(120,2,2)+.0); h=mezcla(h,13+.6*q.n(60,2,3),bordes(q,34)); q.quieto=np.maximum(q.quieto,bordes(q,34))
    for t,u,v,g,e in(("e11",-112,-104,3,.78),("e5",104,-128,-6,.9),("e6",120,34,86,.88),("e10",-84,116,-4,.62),("e8",62,146,12,.8)): suelta(q,t,u,v,e,g)
    q.arenas.append((q.cx+8,q.cz-30,24)); w=np.zeros(h.shape)
    for P in([(-8,-230),(6,-120),(4,0),(10,80),(-10,236)],[(-236,16),(-120,14),(4,0),(60,-52),(230,-54)]): D,_,_,_=q.linea(P,3,80); w=np.maximum(w,paso(19,16,D))
    q.viste(llano=(CONCRETO_SUCIO,PAVIMENTO,CONCRETO_SUCIO),ladera=CONCRETO_SUCIO,roca=CONCRETO,base=CONCRETO_SUCIO,playa=CENIZA,senda=ASFALTO_VIEJO); q.pinta((w>.5)&(q.n(26,3,6)<.4),ASFALTO); q.flor(CALLE+[("Barrera",3),("AutoP",2)],3,(1,1.1),(0,.2),grupo=60,sep=13,chico=1); q.flor(FAROL,1.2,(1.1,1.2),(0,.2),sep=38); q.flor(ARBOL_MUERTO,.7,(.6,.9),(0,.3),sep=24); return h

def miniatura(q):   # un pueblo entero a la altura de la rodilla
    h=7+3*q.n(70,3,1)+.6*q.n(20,2,2); D,(y,),_,_=q.linea([(-230,-60,-4),(-70,-20,-2.5),(20,30,-2.5),(90,10,-3),(230,70,-5)],14,70); z=paso(118,100,q.rr)*paso(10,16,D)
    h=q.ciudad(h,46,40,9,.2,z,lambda r,x,y,a,f: None if r.random()<.12 else (mete(r,["sO","sS","sT"],a,f,(.25,.52)) if r.random()<.42 else tiendas(r,["s1","s2","s3","s4","s5"],a,f,4,.62)),10,2.2,k=1,gasto=.1); h=mezcla(np.minimum(h,y),h,paso(4,9,D)); q.arenas.append((q.cx,q.cz+140,30))
    q.viste(llano=(PASTO_VIVO,PASTO,PASTO_VIVO),ladera=TIERRA,roca=ROCA,base=TIERRA,playa=ARENA,orilla=2.2); q.flor([("Arce",2),("HojaAncha",2),("Redondo1",1),("PinoG",1)],9,(.16,.27),(0,.4),(2.5,30),mask=paso(126,112,q.rr),sep=7,chico=1); q.flor([("AutoM",1),("Taxi",1),("Sedan",1),("Farol",2)],6,(.34,.42),(0,.2),(2.5,30),mask=z>.8,sep=7,chico=1)
    q.flor([("Haya",3),("Arce",1.5),("HojaAncha",1.5)],5,(1.3,1.9),(0,.5),(4,40),mask=q.rr>140,sep=24); q.flor([("Helecho",3),("Hongos",1),("Planta3",1)],6,(1.6,3),(0,.5),(4,40),mask=q.rr>128,sep=8,chico=1); return h

def demolicion(q):   # cantera de escombros con edificios a medio caer
    r=q.rr; h=15+4*q.n(70,4,1); h=mezcla(h,escalones(-6+20*paso(20,120,np.hypot(q.U+10,q.V-10)),7,.3)+1.5,paso(128,100,np.hypot(q.U+10,q.V-10))); rng=q.rng; q.arenas.append((q.cx-10,q.cz+10,34))
    for i in range(16): a=rng.uniform(0,6.28); R_=rng.uniform(80,165); u,v=R_*np.cos(a),R_*np.sin(a); al=rng.uniform(8,26); w=al*rng.uniform(1.5,2.2); d=np.hypot(q.u-u,q.v-v)+5*q.n(20,3,10+i); h=np.maximum(h,q.alt(h,u,v)*.9+al*np.clip(1-d/w,0,1)*(1+.25*q.n(9,2,40)))
    q.seco|=(np.hypot(q.u+10,q.v-10)<120)
    for t,u,v,g,e,x,z,s in(("mC",-104,-60,30,1,9,-16,20),("mE",84,-100,-20,1,-13,8,26),("sO",120,46,70,.95,7,17,22),("mB",-70,118,140,1,-16,-6,24),("e2",22,-138,8,.5,-5,-9,14),("mM",-150,30,60,1,70,4,-8)): suelta(q,t,u,v,e,g,rx=x,rz=z,s=s)
    q.viste(llano=(TIERRA,CONCRETO_SUCIO,CENIZA),ladera=TIERRA,roca=CONCRETO_SUCIO,base=OXIDO,playa=CENIZA); q.flor([("Barrera",3),("Cono",2),("Contenedor",2),("CajaM",1),("AutoG",1),("AutoV",1),("Basurero",1)],5,(1,1.3),(0,.45),grupo=60,sep=11,ladea=9,chico=1); q.flor(["Pila1","Pila3","Pila5","RocaMedia"],5,(.5,1.4),(0,.8),grupo=60,sep=10,c=CONCRETO_SUCIO); q.flor(ARBOL_MUERTO,.8,(.6,1),(0,.4),sep=18); return h
