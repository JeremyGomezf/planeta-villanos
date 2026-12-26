"""Elige dónde van los campamentos de las tierras que aún no tienen: mide el suelo (ver llano.py), se queda con lo más plano a donde
se llega caminando, lejos de las apariciones y unos de otros, y escribe las líneas para src/Servidor/Territorios. No cambia nada.
Uso: puebla.py salida.txt ["Tierra"…]      quién va en cada una está en TEMAS"""
import sys; sys.path[:0]=["redondo","planeta","ensayo","."]
from llano import *
TEMAS={
 "El Núcleo":["Draugr Escuadra Raptor","Vampiro Tomado Mono","Cartabon Coloso","Valquiria Lobo Abanderado","Jotun Mole"],
 "Ciudad Coraza":["Escuadra Escuadra Plomada","Escuadra Cartabon","Escuadra Escuadra Escuadra","Plomada Plomada Cartabon"],
 "Dos Pisos":["Escuadra Escuadra Plomada","Tomado Tomado Latigo","Charco Charco Charco","Escuadra Cartabon"],
 "Llanura Roja":["Escarabajo Escarabajo","Coloso Coloso","Escarabajo Escarabajo Escarabajo","Raptor Raptor Coloso"],
 "Cementerio de Lunas":["Tomado Tomado Latigo","Charco Charco Charco","Tomado Latigo Latigo","Tomado Tomado Charco Charco"],
 "La Mordida":["Latigo Charco Charco","Escarabajo Escarabajo","Tomado Tomado Tomado","Mole Caido Caido"],
 "Tierra Sin Terminar":["Escuadra Cartabon","Plomada Plomada","Escuadra Escuadra Plomada"],
 "Valle del Plomo":["Cobrador Cobrador Cobrador","Cobrador Portero Portero","Cobrador Cobrador Ladrillero","Caido Caido Caido Caido"],
 "Dunas de la Luna Doble":["Momia Momia Momia","Lobo Lobo Lobo","Momia Momia Escarabajo","Momia Lobo Lobo"],
 "Páramo del Tirano":["Raptor Raptor Raptor","Triceratops Triceratops","Coloso Coloso","Raptor Raptor Coloso"],
 "Tierras Baldías":["Raptor Raptor Raptor","Escarabajo Escarabajo","Coloso Raptor Raptor","Mole Mole"],
 "Mar Seco":["Momia Momia Momia","Escarabajo Escarabajo","Momia Momia Draugr"],
 "Valle de los Ecos":["Trepador Trepador Trepador","Coloso Coloso","Lobo Lobo Lobo"],
 "Condado de la Hoguera":["Vampiro Vampiro Vampiro","Lobo Lobo Lobo","Vampiro Vampiro Criatura","Caido Caido Caido Trepador"],
 "Lago de la Espada Rota":["Draugr Draugr Abanderado","Abanderado Abanderado","Draugr Draugr Draugr","Valquiria Draugr Draugr"],
 "Reinos del Fin":["Jotun Draugr Draugr","Draugr Draugr Valquiria","Caido Caido Caido Mole","Jotun Jotun","Vampiro Vampiro Draugr"],
 "La Brasa":["Vampiro Vampiro Momia","Criatura Criatura","Mole Caido Caido","Vampiro Lobo Lobo"],
 "Tierra del Revés":["Trepador Trepador Trepador","Vampiro Vampiro Trepador","Caido Caido Caido Caido","Mono Mono"],
 "Tierra Rota":["Coloso Coloso","Mole Mole","Coloso Raptor Raptor","Caido Caido Mole"],
 "El Enjambre":["Escarabajo Escarabajo Escarabajo","Trepador Trepador Trepador Trepador","Escarabajo Escarabajo Trepador","Latigo Trepador Trepador"],
 "Montaña de los Nueve Maestros":["Mono Mono Mono","Mono Mono","Lobo Lobo Mono","Abanderado Abanderado"],
 "Costa de las Mil Islas":["Cobrador Cobrador Portero","Cobrador Ladrillero Ladrillero","Draugr Draugr Draugr","Cobrador Cobrador Cobrador"],
 "Isla de las Valientes":["Valquiria Valquiria Valquiria","Valquiria Valquiria","Valquiria Valquiria Abanderado","Criatura Criatura"],
 "Archipiélago Tortuga":["Draugr Draugr Draugr","Draugr Draugr Mole","Cobrador Cobrador Portero","Charco Charco Charco"],
 "El Dormido":["Mono Mono Mono","Escarabajo Escarabajo","Coloso Coloso","Mono Mono Escarabajo","Raptor Raptor Raptor"],
 "Isla de las Telas":["Trepador Trepador Trepador","Latigo Trepador Trepador","Escarabajo Escarabajo"],
 "Barrio Viejo":["Vampiro Vampiro Vampiro","Cobrador Cobrador Portero","Lobo Lobo Lobo","Cobrador Ladrillero Ladrillero"],
 "Ciudad Amurallada":["Portero Portero Cobrador","Cobrador Cobrador Ladrillero","Escuadra Escuadra Plomada","Cobrador Cobrador Cobrador Portero"],
 "Cañadas del Asesino":["Vampiro Vampiro Vampiro","Caido Caido Caido Trepador","Lobo Lobo Lobo","Portero Portero"],
 "El Plató":["Momia Criatura Vampiro Lobo","Raptor Raptor Triceratops","Vampiro Vampiro Momia","Criatura Criatura"],
 "Corona de los Distintos":["Escuadra Escuadra Cartabon","Plomada Plomada","Escuadra Escuadra Plomada","Escuadra Escuadra Escuadra"],
 "Llanura de los Vigías":["Cartabon Cartabon","Plomada Plomada Plomada","Escuadra Escuadra Cartabon","Escuadra Escuadra Plomada"],
 "Barrio Nuevo":["Cobrador Cobrador Ladrillero","Cobrador Cobrador Cobrador","Portero Ladrillero Ladrillero"],
 "Valle de la Academia":["Escuadra Escuadra Plomada","Plomada Plomada","Escuadra Cartabon"],
 "Volcán de Hielo":["Jotun Draugr Draugr","Draugr Draugr Draugr","Jotun Jotun","Valquiria Valquiria Draugr"],
 "Valle de los Colmillos":["Raptor Raptor Raptor Raptor","Triceratops Triceratops","Raptor Raptor Coloso","Triceratops Raptor Raptor"],
 "Jardín de Gigantes":["Escarabajo Escarabajo","Mono Mono Mono","Triceratops Triceratops","Escarabajo Mono Mono"],
 "Tierra Partida":["Abanderado Abanderado Caido Caido","Escuadra Escuadra Escuadra","Coloso Coloso","Escuadra Escuadra Plomada","Mole Caido Caido"],
 "Campo de Halcones":["Plomada Plomada Plomada","Valquiria Valquiria","Escuadra Escuadra Plomada"],
 "Estado de Hierro":["Escuadra Escuadra Cartabon","Escuadra Escuadra Escuadra","Cartabon Cartabon","Abanderado Escuadra Escuadra"],
 "Las Fraguas":["Cartabon Escuadra Escuadra","Jotun Jotun","Plomada Plomada Escuadra","Cartabon Cartabon"],
 "Mundo Revuelto":["Lobo Raptor Escuadra","Cobrador Draugr Momia","Mono Tomado Caido"],
 "Isla Velada":["Vampiro Vampiro","Momia Momia Momia","Caido Caido Trepador"],
 "Isla Repetida":["Abanderado Abanderado Abanderado","Abanderado Abanderado","Abanderado Abanderado Abanderado"],
 "Los Tres Pretendientes":["Vampiro Vampiro Vampiro"],
 "Ciudad Charca":["Charco Charco Charco","Latigo Charco Charco","Draugr Draugr Draugr"],
 "Archivo de Piedra":["Momia Momia Momia","Criatura Momia Momia","Escuadra Plomada"],
 "La Luna Habitada":["Lobo Lobo Lobo Lobo","Lobo Lobo Vampiro","Tomado Tomado Latigo"],
}
RADIO,LEJOS,ENTRE=16,78,105   # sitio que ocupa, lo que se aparta de una aparición y lo que hay de un campamento a otro
def sitios(n,H,K,A,cuantos):
    V=llega(H,K,A,n); m=2*n+1; y,x=np.mgrid[-n:n+1,-n:n+1]*P; S=nota(H,K,RADIO)[0]
    for e,s,_ in A: V=V&(((x-e)**2+(y-s)**2)>LEJOS**2)
    V=V&((x*x+y*y)<=((n*P)-24)**2); sep=ENTRE
    while True:
        L=elige(S,V,n,cuantos,sep)
        if (len(L)>=cuantos and max(v for *_,v in L)<4.5) or sep<76: return L,V.sum()/max((K==0).sum(),1)
        sep-=10
if __name__=="__main__":
    sal=sys.argv[1]; T=sys.argv[2:] or list(TEMAS); r,g=abre(); t0=time.time(); f=open(sal,"w",encoding="utf-8",newline="\n")
    for t in T:
        mejor=None
        for te in (230,60):
            n,H,K,A=mide(g,t,te,110 if te==60 else 40); L,q=sitios(n,H,K,A,len(TEMAS[t])); c=len(L)*10-sum(v for *_,v in L)
            if mejor is None or c>mejor[0]+3: mejor=(c,te,L,q,len(A))
            if len(L)==len(TEMAS[t]) and max(v for *_,v in L)<3 and q>.35: break
        c,te,L,q,na=mejor; o=[f'\t["{t}"] = {{']+(["\t\tAlto = 230,"] if te==230 else [])+["\t\tCampamentos = {"]+["\t\t\t{ %d, %d, %s },"%(e,s,", ".join(f'"{z}"' for z in w.split())) for (e,s,v),w in zip(L,TEMAS[t])]+["\t\t},","\t},"]
        f.write("\n".join(o)+"\n"); f.flush(); print(f"{t}: {len(L)}/{len(TEMAS[t])} sitios, techo {te}, sirve el {q*100:.0f}% del suelo, {na} apariciones, notas "+" ".join(f"{v:.1f}" for *_,v in L),flush=True)
    print(round(time.time()-t0,1)); r.cerrar()
