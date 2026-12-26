"""Un humanoide: de la malla en Studio al personaje armado. Uso: humano.py Nombre[=escala] …"""
import sys, json, numpy as np
import mallas, esqueleto as E, huesos
def prepara(n, mas=None, extra=None, **man):
    V, F, mesh, tex = mallas.lee(n); c = E.Cubos(V, F); J = E.humano(c, **man); A = E.articular(c, J); padre, fin = E.con_mas(A, mas)
    N, k, w = E.pesar(c, A, fin, extra); ata, rep = E.atar(A, padre); return dict(V=V, F=F, mesh=mesh, tex=tex, c=c, J=J, A=A, N=N, k=k, w=w, ata=ata, rep=rep, padre=padre, fin=fin)
def medidas(d):
    """HumanoidRootPart queda a la altura de la cadera; la malla, donde caiga respecto a ella."""
    A = d["A"]; V = d["V"]; r = d["rep"]
    largo = -(r["RightUpperLeg"][1] + r["RightLowerLeg"][1] + r["RightFoot"][1] + r["LeftUpperLeg"][1] + r["LeftLowerLeg"][1] + r["LeftFoot"][1]) / 2
    pie = (A["RightFoot"][1] + A["LeftFoot"][1]) / 2 - V[:, 1].min(); cad = A["LowerTorso"]; alto = largo + pie
    H = V[:, 1].max() - V[:, 1].min(); s = [max(H * .33, 1.6), H * .33, max(H * .18, 1)]
    return dict(raiz=[float(x) for x in s], cadera=float(alto - s[1] / 2), malla=[float(x) for x in -cad], cabeza=[0, float(V[:, 1].max() - cad[1] - .1 * H), 0]), alto
if __name__ == "__main__":
    from uno import *
    MAN = json.load(open("criaturas/marcas.json", encoding="utf-8")) if __import__("os").path.exists("criaturas/marcas.json") else {}
    r, w = abrir(1); g = w["E"]
    for a in sys.argv[1:]:
        try:
            n = a.split("=")[0]; d = prepara(n, **MAN.get(n, {})); ORDEN = list(d["padre"]); perm = [ORDEN.index(h) for h in d["N"]]
            k = np.array(perm)[d["k"]]
            # en la malla, el hueso raíz va donde está; en el personaje, respecto al centro de la malla
            rep = dict(d["rep"]); rep["LowerTorso"] = d["A"]["LowerTorso"]
            i = huesos.sube(g, n, d["mesh"], ORDEN, d["padre"], d["ata"], k, d["w"]); m, alto = medidas(d)
            print(n, "malla", i, huesos.arma(g, n, i, d["tex"], ORDEN, d["padre"], rep, m), "cadera a", round(alto, 2), flush=True)
        except Exception as e: print("FALLA", a, repr(e)[:400], flush=True)
    r.cerrar()
