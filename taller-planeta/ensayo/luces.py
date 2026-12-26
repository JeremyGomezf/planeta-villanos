"""Qué luz tiene cada tierra (tierra:luz) y cómo se agrupan en continentes. Las luces se definen en src/Cliente/Ambiente.local.luau.
Tras cambiarlo: py -3.14 redondo/modulo.py"""
import lugares
LUZ=dict(l.split(":") for l in """nucleo:Encapotado trueno:Tormenta llegada:Dia doble:Dia vigilada:Encapotado cuspide:Manana piedra:Dia telones:Dorada tranquilas:Manana jardin:Dia muralla:Encapotado miniatura:Manana demolicion:Polvo
coraza:Dia pisos:Anochecer roja:Polvo lunas:Noche mordida:Dorada sinterminar:Bruma plomo:Dorada colosos:Mediodia dunas:Anochecer tirano:Polvo baldias:Dorada marseco:Mediodia ecos:Mediodia hoguera:Niebla espada:Manana fin:Penumbra
brasa:Penumbra reves:Manana revuelto:Dorada velada:Niebla rota:Encapotado vuelven:Anochecer refugio:Manana orden:Bruma enjambre:Penumbra maestros:Manana milislas:Dia valientes:Dia tortuga:Mediodia dormido:Dorada telas:Encapotado
viejo:Noche amurallada:Encapotado canadas:Anochecer plato:Anochecer repetida:Encapotado cuarentena:Niebla corona:Dorada vigias:Dorada nuevo:Dia academia:Dorada hueco:Encapotado hielo:Polar pretendientes:Manana abuelo:Dorada
colmillos:Dia gigantes:Manana osos:Encapotado charca:Dia archivo:Encapotado luna:Noche partida:Encapotado halcones:Dia hierro:Encapotado fraguas:Penumbra""".split())
GRUPO={"nuc2":"nuc",**{f"esp{k}":"esp" for k in range(1,8)}}; NOM={**lugares.CONT,"isla":"Islas sueltas"}
