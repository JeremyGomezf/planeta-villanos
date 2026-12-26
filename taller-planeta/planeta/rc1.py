from motor import *
ARBOL_MUERTO=[("SecoA",3),("SecoB",3),("SecoG",1.2),("SecoAb",1.5)]
PINAR=[("PinoG",3),("PinoG1",3),("Pino1",2),("Pino2",1.5),("PinoS",1)]
ROCAS=[("RocaAlta",1),("RocaMedia",2.4),("RocaMusgo",1.5),("Pila1",1),("Pila3",1),("Pila5",.7)]
SUELTAS=[("Piedras",3),("RocaMusgo",1),("Pila2",.6)]
def espiral(r0,r1,y0,y1,vueltas,a0=0.,n=None,cx=0,cz=0):
    n=n or int(vueltas*14)+2; t=np.linspace(0,1,n); a=a0+t*vueltas*2*np.pi; r=r0+(r1-r0)*t; return [(cx+r_*np.cos(b),cz+r_*np.sin(b),y0+(y1-y0)*q) for r_,b,q in zip(r,a,t)]

def nucleo(q):   # anillo de paredes rotas, foso, montaña negra con camino en espiral y cima plana; debajo, el Corazón Hueco
    r=q.r+18*q.n(90,3,1)+5*q.n(30,3,2); rug=q.c(80,5,3); h=11+5*q.n(70,3,4)+paso(300,240,r)*4
    h=h+(66+74*rug)*np.exp(-np.abs((r-234)/36)**2.3)*(.75+.5*q.n(120,2,5))
    h=np.where(r<215,mezcla(-11+2*q.n(30,2,6),h,paso(186,212,r)),h); isla=paso(136,112,r); m=208*np.clip(1-r/124,0,1)**.82*(.66+.55*rug)+9
    h=mezcla(h,np.minimum(m,176+.0*m),isla); h=mezcla(h,176+1.3*q.n(30,3,7),paso(46,34,q.r+7*q.n(26,3,8)))
    for a in (-1.45,.22,1.72,3.3): c,s=np.cos(a),np.sin(a); h=q.senda(h,[(300*c,300*s,14),(235*c-9*s,235*s+9*c,13),(172*c+8*s,172*s-8*c,5.5),(112*c,112*s,7)],11,13,9,None,lam=50)
    h=q.senda(h,[(x+9*np.sin(i*.83),z+9*np.cos(i*1.27),y) for i,(x,z,y) in enumerate(espiral(112,40,6,176,2.35,.35))],8,8,7,CENIZA,lam=46); q.arenas.append((q.cx,q.cz,34)); h=q.llano(h,150,-190,44,15); h=q.llano(h,-190,120,40,16)
    q.cueva([(4,121,6,8,13),(-64,92,-14,9,16),(-88,26,-34,12,22),(-58,-14,-54,24,34)],4); q.cueva([(-46,-20,-58,60,46),(0,0,-60,84,54),(44,24,-58,58,44)],10,8)
    q.viste(llano=(CENIZA,TIERRA,ROCA_NEGRA),ladera=PIZARRA_OSCURA,roca=ROCA_NEGRA,base=ROCA_NEGRA,playa=CENIZA); q.erosiona=.5
    q.pinta((q.rr>205)&(q.n(60,3,9)>.12),PASTO_GRIS)
    for a in (-1.45,.22,1.72,3.3):
        for d_ in (250,196,140):
            for g in(-1,1): q.pon("Estatua",d_*np.cos(a)-g*17*np.sin(a),d_*np.sin(a)+g*17*np.cos(a),1.9,-np.degrees(a)+90*g+90,.6)
    q.flor(ARBOL_MUERTO,1.3,(.9,1.7),(0,.6),grupo=90,sep=20); q.flor(["RocaMedia","Pila1","Pila3","AgujaR"],1.6,(.8,2.2),(0,1.2),sep=18,c=ROCA_NEGRA); q.flor("Cristal",2.2,(2,6),(0,9),en="cueva",sep=16); return h

def trueno(q):   # fiordos y cumbres nevadas; arriba, un yunque de roca
    c=q.c(150,6,1); d=np.clip(1.12-q.rr/q.R,0,1); h=13+7*q.n(70,3,2)+168*c**1.7*paso(.05,.6,d)
    for P,k in (([(-290,70,-15,30),(-150,20,-13,24),(-60,66,-8,17)],3),([(280,-170,-15,30),(150,-96,-13,24),(66,-34,-7,16)],4)):
        D,(y,w),_,_=q.linea(P,20,90,70+k); h=mezcla(h,y,paso(w+15,w,D+3*q.n(22,3,5)))
    h=q.senda(h,[(-70,182,15),(-150,120,42),(-126,-40,70),(-20,-104,96),(52,-20,120),(66,36,133)],8,13,8,None)
    x=q.u-72; z=q.v-84; d=np.hypot(x*.8,z*1.15)+7*q.n(44,3,6); h=np.maximum(h,mezcla(h,118.,paso(40,20,d))); q.losa(d<66,113-20*np.clip(1-d/66,0,1)**.8+3*q.n(16,2,7),134+1.1*q.n(26,3,8),ROCA_AZUL); q.arenas.append((q.cx+72,q.cz+84,46))
    h=q.llano(h,-150,150,44,15); h=q.llano(h,170,40,34,17)
    q.cueva([(-64,62,2,12,19),(-20,20,3,15,24),(22,-14,4,34,40),(66,-36,1,13,20)],7,7)
    q.viste(llano=(PASTO_FRIO,ROCA_AZUL,MUSGO),ladera=ROCA_AZUL,roca=ROCA_AZUL,base=ROCA_AZUL,playa=REGOLITO,nieve=(NIEVE,82)); q.erosiona=1
    q.flor(PINAR,7,(.8,1.5),(0,.62),(6,92),grupo=80,sep=11); q.flor(ROCAS,2.4,(.8,2),(0,1),grupo=70,sep=14,c=ROCA_AZUL); q.flor(["Pilar","PilarR","Runa"],.35,(1.6,2.8),(0,.4),(8,60),sep=30); q.flor("RocaMedia",1,(1,2),(0,.5),en="cueva",sep=16,c=ROCA_AZUL); return h

def partida(q):   # dos bandos partidos por una grieta con mar; un puente natural y trincheras
    D,_,lado,_=q.linea([(26,-340),(-14,-150),(26,0),(-20,150),(14,340)],26,120); D=D+6*q.n(26,3,1); O=paso(-60,60,q.u); h=mezcla(30.,47.,O)+8*q.n(90,4,2)+2*q.n(26,3,3); h=h+13*np.exp(-((D-58)/26)**2)
    d1,d2,a,b,c,_,_=celdas(q.X+16*q.n(50,3,4),q.Z+16*q.n(50,3,5),92,q.S+3); g=(d2-d1)/2; cerca=paso(150,70,D); h=h-(9+20*cerca)*paso(7,2.5,g)*cerca*(q.n(80,2,6)>-.15)
    h=mezcla(-13+3*q.n(20,2,7),h,paso(24,40,D))
    top=mezcla(41.,52.,O)+q.n(30,2,8); an=np.abs(q.v-6+10*q.n(70,2,9)); q.losa((an<13+3*q.n(20,2,10))&(D<62),top-10-26*np.clip(D/58,0,1)**2.2,top,ROCA); h=np.where((an<17)&(D>40)&(D<80),mezcla(h,top,paso(17,11,an)*paso(80,62,D)),h)
    for P in ([(-250,-90),(-205,-120),(-170,-84),(-128,-110),(-96,-70)],[(-235,90),(-196,60),(-150,98),(-110,66)],[(105,-120),(146,-84),(190,-116),(236,-80)],[(100,96),(138,128),(186,92),(230,130)]): h=trinchera(q,h,P,7,4.5)
    h=q.llano(h,-160,-10,48); h=q.llano(h,165,10,50); h,_=q.crateres(h,40,7,24,265,.24,.1,donde=lambda u,v:abs(u)>78 and np.hypot(u+160,v+10)>66 and np.hypot(u-165,v-10)>68)
    q.viste(llano=(PASTO_GRIS,TIERRA,BARRO),ladera=TIERRA,roca=ROCA,base=PASTEL,playa=CENIZA); q.pinta((q.u<-40)&(q.n(70,3,11)>-.02),PASTO_SECO)
    q.flor(ARBOL_MUERTO+[("Tocon2",2)],2.2,(.7,1.3),(0,.5),grupo=80,sep=14); q.flor("Pua",.5,(.8,1.2),(0,.35),(20,80),sep=26); q.flor(ROCAS,1.3,(.6,1.7),(0,.9),sep=15); q.flor(["CajaM","Barril"],.35,(1,1.3),(0,.25),(20,80),grupo=70,sep=9)
    for u,v in((-222,-60),(-120,120),(212,-60),(130,110)): q.pon("TorreD",u,v,1.5,q.rng.uniform(0,360),.8)
    return h

def halcones(q):   # meseta de viento con una pista vieja, y torres de roca donde se posan las aves
    d=q.rr+10*q.n(46,3,1)-150; h=17+9*q.n(80,4,2); esc=84*(.32*paso(26,8,d)+.68*paso(6,-9,d)); h=np.maximum(h,mezcla(h,85+2.6*q.n(90,3,3),paso(26,-9,d)*0+esc/84))
    c_,s_=np.cos(.45),np.sin(.45); a=q.u*c_+q.v*s_; b=-q.u*s_+q.v*c_; p=paso(150,128,np.abs(a))*paso(38,26,np.abs(b)); h=mezcla(h,85.5,p); q.quieto=np.maximum(q.quieto,p); q.arenas.append((q.cx,q.cz,30))
    h=q.senda(h,[(30,238,15),(-120,196,30),(-200,80,50),(-186,-60,70),(-112,-112,86)],9,12,7,TIERRA)
    t=9.; 
    for i,(ang,R_,al,ra) in enumerate(((-.5,196,112,17),(-1.25,206,134,20),(.55,200,96,15),(1.2,190,118,16),(2.35,214,88,18),(-2.4,205,124,17))):
        x,z=R_*np.cos(ang),R_*np.sin(ang); d_=np.hypot(q.u-x,q.v-z)+4*q.n(18,3,10+i); h=smax(h,al*paso(ra*1.5,ra*.7,d_)*(1+.06*q.n(12,2,20)),3)
    for u in(-70,-20,40): q.cueva([(u,176,60,12,20),(u+4,140,60,17,20),(u+2,112,60,13,17)],3)
    q.viste(llano=(PASTO_FRIO,PASTO_SECO,TIERRA),ladera=ROCA_CLARA,roca=ROCA_CLARA,base=PASTEL,playa=ARENA); q.pinta((np.abs(a)<140)&(np.abs(b)<21)&(q.n(24,3,31)<.22),CONCRETO_SUCIO); q.pinta((np.abs(b)<1.8)&(np.abs(a)<126)&(np.sin(a/9)>0)&(q.n(24,3,31)<.1),PIEDRA_PULIDA); q.erosiona=.5
    q.flor([("Laurel",2),("Helecho",1),("HayaJoven",1)],3,(.7,1.2),(0,.5),grupo=60,sep=7,chico=1); q.flor(ROCAS,1.7,(.7,1.9),(0,.9),grupo=70,sep=15,c=ROCA_CLARA); q.flor([("PinoS",2),("SecoA",1)],1,(.8,1.3),(0,.5),(8,60),sep=16)
    q.flor(["CajaM","Barril","CajaC"],.5,(1,1.4),(0,.2),(80,92),grupo=60,sep=9); return h

def hierro(q):   # lomas oscuras cruzadas de trincheras, búnkeres y una fortaleza escalonada
    h=20+13*q.n(110,4,1)+3*q.n(34,3,2); d=np.hypot(q.U-20,q.V+30); f=escalones(74*np.clip(1-d/118,0,1)**.8+3*q.n(40,2,3),18,.3); h=np.maximum(h,mezcla(h,18+f,paso(120,96,d))); h=mezcla(h,79,paso(34,26,d)); q.arenas.append((q.cx+20,q.cz-30,26))
    h=q.senda(h,[(-120,120,22),(-70,70,24),(-6,44,42),(60,10,60),(40,-34,79)],8,10,5,CONCRETO_SUCIO)
    for P in ([(-230,-60),(-190,-20),(-200,30),(-160,70),(-170,120)],[(-90,190),(-40,160),(10,186),(60,158),(120,178)],[(150,-150),(180,-100),(160,-50),(196,0),(176,60)],[(-120,-170),(-70,-190),(-20,-168),(40,-194)]): h=trinchera(q,h,P,8,4.5)
    for u,v,a in((-140,0,3.1),(40,132,1.5),(140,-40,0.),(-60,-150,-1.6),(150,110,.8)):
        y=q.alt(h,u,v)+1; d=np.hypot(q.u-u,q.v-v)+2*q.n(20,2,30); h=mezcla(h,y+15,paso(27,17,d)); c_,s_=np.cos(a),np.sin(a); q.cueva([(u-2*c_,v-2*s_,y+.5,10,10),(u+14*c_,v+14*s_,y+.5,5.5,8),(u+36*c_,v+36*s_,y+1.5,6,14)],0); q.pinta(d<17,CONCRETO_SUCIO)
    h=q.llano(h,-60,60,44); h=q.llano(h,110,-120,34); h,_=q.crateres(h,22,7,18,230,.24,.1,donde=lambda u,v:np.hypot(u-20,v+30)>135)
    q.viste(llano=(PASTO_GRIS,BARRO,TIERRA),ladera=OXIDO,roca=PIZARRA_OSCURA,base=PIZARRA_OSCURA,playa=CENIZA); q.pinta((f>16)&(d<1e9)&(np.hypot(q.U-20,q.V+30)<100)&(q.n(30,3,5)<.25),CONCRETO_SUCIO)
    q.flor(PINAR,3,(.8,1.35),(0,.5),(6,60),grupo=100,sep=12); q.flor(ARBOL_MUERTO+[("Tocon2",3)],1.6,(.7,1.2),(0,.5),grupo=70,sep=12); q.flor("Pua",1,(.8,1.1),(0,.3),grupo=80,sep=22); q.flor(ROCAS,1,(.6,1.6),(0,.9),sep=16,c=PIZARRA_OSCURA); q.flor(["Barrera","CajaM","Barril"],.6,(1.2,1.6),(0,.25),grupo=60,sep=8); return h

def fraguas(q):   # conos de escoria, hornos y un río de lava
    h=14+6*q.n(80,4,1); lav=q.r*0+99
    for i,(u,v,al,ra) in enumerate(((-20,-90,92,98),(-150,-20,52,70),(120,-60,64,76),(90,110,46,64),(-110,130,58,74),(170,40,34,46),(0,190,40,56))):
        d=np.hypot(q.u-u+15*q.n(60,3,10+i),q.v-v+15*q.n(60,3,20+i)); co=al*np.clip(1-d/ra,0,1)**.92*(1+.12*q.c(26,3,30)); co=np.where(d<ra*.2,np.minimum(co,al*.72),co); h=h+co
        if i<4: lav=np.minimum(lav,np.where(d<ra*.17,0,99))
    for i,(u,v,al,ra) in enumerate(((-70,30,78,10),(40,40,96,11),(60,-150,88,10),(-180,-110,70,9),(150,150,74,10),(-40,140,84,10))): d=np.hypot(q.u-u,q.v-v)+2.4*q.n(14,3,40+i); h=smax(h,14+al*paso(ra*1.6,ra*.75,d),3)
    D,(y,w),_,_=q.linea([(-6,-46,34,5),(20,0,14,7),(-20,64,11,8),(40,120,9,9),(30,280,5,12)],14,60,70); h=mezcla(h,np.minimum(h,y),paso(w+12,w,D)); q.pinta(D<w+1.5*q.n(12,2,50),BRASA); q.pinta(lav<1,BRASA); q.quieto=np.maximum(q.quieto,paso(w+12,w,D))
    h=q.llano(h,-90,70,42,15); h=q.llano(h,130,30,34,14); q.viste(llano=(CENIZA,OXIDO,TIERRA),ladera=OXIDO,roca=ROCA_NEGRA,base=ROCA_NEGRA,playa=CENIZA); q.erosiona=.35
    q.flor(ARBOL_MUERTO,1,(.7,1.2),(0,.5),sep=18); q.flor(["RocaMedia","Pila1","Pila3"],2,(.6,1.8),(0,.8),grupo=60,sep=14,c=ROCA_NEGRA); q.flor(["CajaM","Barril","Rueda","Cinta"],.9,(1.2,2.4),(0,.25),grupo=60,sep=9); q.pon("TorreD",-120,60,1.6,40,.6); q.pon("TorreD",96,24,1.6,200,.6); return h

def colmillos(q):   # valle de selva cercado por colmillos de roca, con brea, río y un volcán chico
    r=q.rr; h=11+5*q.n(70,4,1)+52*np.exp(-((r-168)/38)**2)*(.55+.8*q.c(80,4,2)); n=22
    for i in range(n):
        a=2*np.pi*i/n+.12*_r(q,i,1); R_=150+26*_r(q,i,2); al=(44+44*abs(_r(q,i,3))); ra=15+5*_r(q,i,4); x,z=R_*np.cos(a),R_*np.sin(a)
        if abs(a-1.45)<.3 or abs(a-3.6)<.25: continue
        d=np.hypot(q.u-x,q.v-z)+3*q.n(16,3,30); h=np.maximum(h,16+al*np.clip(1.15-d/ra,0,1)**.75)
    d=np.hypot(q.U+10,q.V+178); vo=112*np.clip(1-d/104,0,1)**1.15; h=np.maximum(h,8+np.where(d<17,np.minimum(vo,80),vo)*(1+.12*q.c(34,3,5))); q.pinta(d<15,BRASA)
    D,(y,w),_,_=q.linea([(-6,-110,16,3),(-40,-30,7,6),(10,50,2,8),(24,140,-4,11),(40,290,-9,16)],18,70); h=mezcla(h,np.minimum(h,y),paso(w+16,w,D)); h=q.llano(h,60,0,46,10); h=q.llano(h,-80,60,36,11)
    br=np.zeros(h.shape)
    for u,v,ra in((-60,-60,17),(110,60,20),(-120,10,13),(10,96,15)): d=np.hypot(q.u-u,q.v-v)+5*q.n(24,3,40); br=np.maximum(br,paso(ra+2,ra-1,d)); h=mezcla(h,q.alt(h,u,v)-1.6,paso(ra+7,ra,d))
    q.viste(llano=(PASTO_VIVO,MUSGO,BARRO),ladera=MUSGO,roca=ROCA_MUSGO,base=ROCA_MUSGO,playa=BARRO_VERDE); q.pinta(br>.5,ASFALTO); q.pinta(D<w+3,BARRO); q.erosiona=.5
    q.flor([("HojaAncha",3),("Haya",1.2),("Cornejo",1.5),("PalmaG",3),("ArbolAlto",2)],8,(.8,1.45),(0,.6),grupo=70,sep=11); q.flor([("Helecho",4),("Laurel",1),("Palma",2),("Planta4",1)],13,(1,2),(0,.6),grupo=40,sep=5,chico=1); q.flor(["RocaMusgo","RocaMedia","TroncoMusgo"],1.6,(.8,1.7),(0,.7),sep=14)
    q.pon("ArbolGrande",-132,-60,1.5,30,3); q.pon("Calavera",96,-52,4.6,130,3,z=14); q.pon("Espinazo",120,-26,3.6,60,4); 
    for i in range(6): q.pon("Costilla",122+i*11,-44+i*7,3.4,55+i*3,2.5)
    return h
def _r(q,*a):
    from motor import _h; return _h(q.S,*a)*2-1

def gigantes(q):   # un jardín visto desde el tamaño de un insecto
    d1,d2,a,b,c,_,_=celdas(q.X+12*q.n(60,3,1),q.Z+12*q.n(60,3,2),74,q.S,.9); t=np.clip(1-d1/52,0,1); h=8+(6+13*a)*np.sqrt(t)+4*q.n(120,3,3)+1.6*q.n(22,3,4)
    for i in range(7):
        an=i*.9+.5*_r(q,i); P=[(24*np.cos(an),24*np.sin(an),44,15),(80*np.cos(an+.25),80*np.sin(an+.25),24,11),(165*np.cos(an+.1),165*np.sin(an+.1),6,7),(215*np.cos(an-.1),215*np.sin(an-.1),0,4)]; D,(y,w),_,_=q.linea(P,14,60,70+i); h=smax(h,8+y*np.sqrt(np.clip(1-(D/(w*1.25))**2,0,1)),4)
    h=q.llano(h,120,40,50,12); h=q.llano(h,-110,-90,44,12); q.viste(llano=(TIERRA,MUSGO,HOJAS),ladera=TIERRA,roca=TIERRA,base=TIERRA,playa=TIERRA); q.pon("ArbolGrande",0,0,5.4,20,16)
    q.flor([("HongoG",3),("HongoG2",3),("HongoG3",2)],1.7,(4,10),(0,.6),grupo=80,sep=26,hunde=.4); q.flor([("Helecho",3),("Planta3",2),("FlorMorada",2),("Planta4",1.5),("Maleza",2)],2.6,(6,13),(0,.6),grupo=70,sep=18,hunde=.2); q.flor(["Pila1","Pila3","RocaMedia","RocaAlta"],1.2,(1.2,3.4),(0,.7),sep=24); q.flor([("Rama5",1),("Rama1",1)],.5,(8,14),(0,.4),sep=40,hunde=-.6); q.flor([("Helecho",3),("Hongos",2)],5,(1,2.2),(0,.5),grupo=40,sep=6,chico=1); return h

def osos(q):   # bosque frío de coníferas con arroyo, claros y madrigueras
    h=26+22*q.n(130,5,1)+3*q.n(26,3,2); D,(y,w),_,_=q.linea([(-240,-90,30,3),(-120,-50,24,4),(-30,10,15,5),(50,30,8,6),(130,110,0,8),(200,240,-7,12)],20,80); h=mezcla(h,np.minimum(h,y),paso(w+30,w,D)*.9); h=np.maximum(h,np.where(D<w+40,-9,7)); h=q.llano(h,-60,-130,42); h=q.llano(h,90,-60,40)
    for u,v,a in((-150,60,.6),(20,120,-1.),(150,-140,2.4),(-90,170,-.8),(30,-190,1.4)):
        y=q.alt(h,u,v); d=np.hypot(q.u-u,q.v-v)+4*q.n(24,3,30); h=np.maximum(h,mezcla(h,y+21+5*q.n(20,3,31),paso(34,20,d))); c_,s_=np.cos(a),np.sin(a); q.cueva([(u-6*c_,v-6*s_,y+1,11,12),(u+14*c_,v+14*s_,y+1,7,10),(u+40*c_,v+40*s_,y+2.5,8,16)],2)
    q.viste(llano=(HOJAS,MUSGO,TIERRA),ladera=TIERRA,roca=ROCA,base=ROCA,playa=TIERRA); q.pinta(D<w+3+3*q.n(14,2,33),BARRO); q.erosiona=.6
    q.flor(PINAR+[("Secuoya",.8)],15,(.75,1.5),(0,.6),grupo=100,sep=9.5); q.flor([("Helecho",3),("Rododendro",1),("Hongos",1)],9,(.9,1.6),(0,.5),grupo=50,sep=5,chico=1); q.flor([("Tronco",1),("TroncoMusgo",1),("Tocon",1),("RocaMusgo",2),("RocaMedia",1.5)],2.4,(.8,1.5),(0,.6),sep=14); return h

def charca(q):   # humedal con islotes, tablones y una aldea sobre lo seco
    n=q.n(78,4,1); h=-3.4+9.5*paso(-.08,.42,n)+1.2*q.n(20,3,2); h=np.where(q.r>q.R-30,np.minimum(h,mezcla(4.,h,.4)),h); pueblo=np.hypot(q.U+10,q.V+6); h=mezcla(h,5.4+.5*q.n(30,2,3),paso(84,62,pueblo)); q.arenas.append((q.cx-10,q.cz-6,30))
    for P in ([(-200,-60,3.6),(-120,-40,3.4),(-60,-20,4.6)],[(40,20,4.6),(110,60,3.4),(190,50,3.6)],[(-10,60,4.6),(-30,130,3.4),(20,200,3.6)]): h=q.senda(h,P,5,5,8,TIERRA)
    q.viste(llano=(PASTO_VIVO,BARRO_VERDE,MUSGO),ladera=BARRO,roca=BARRO,base=BARRO,playa=BARRO_VERDE,orilla=1.6); q.flor([("SauceM",2),("SauceS",2),("Pantano1",2),("Pantano3",2),("Pantano4",1)],5,(.8,1.25),(0,.4),(1.2,9),grupo=70,sep=13); q.flor([("Maleza",2),("Planta3",1),("Helecho",2)],9,(1,1.8),(0,.5),(.6,9),grupo=40,sep=5,chico=1); q.flor([("Nenufar",3),("Lama",2)],9,(1,2.2),(0,.5),(-6,-1),grupo=50,sep=6,flota=1)
    for i,(t,a,d) in enumerate((("s1",.3,44),("s2",1.5,48),("s4",2.6,46),("s5",3.7,44),("s3",5.0,50))): q.edif.append(dict(t=t,e=1.,x=q.cx-10+d*np.cos(a),z=q.cz-6+d*np.sin(a),g=float(-np.degrees(a)-90),en="suelo"))
    for u,v,g in((-92,-32,20),(74,40,-30),(-20,98,80)): q.pon("Puente",u,v,1.1,g,.6)
    return h
