"""Los que no son personas: su esqueleto se pone a mano, mirando los dibujos de regla.py.
Uso: animal.py ver salida Nombre …   (dibuja reposo y paso)   |   animal.py sube Nombre …   (lo arma en Studio)"""
import sys, json, os, numpy as np
import mallas, esqueleto as E, huesos
# hueso: (padre, de, a, [más segmentos]). Los que acaban en R llevan su espejo L. Frente es -Z, derecha +X.
DOS = lambda **k: k
A = {
 "Raptor": {"raiz": [2.2, 2.6, 2.2], "centro": [0, -.1, -.2], "h": {
  "Cadera": (None, [0, -.15, .3], [0, -.2, -.3]), "Pecho": ("Cadera", [0, -.2, -.4], [0, -.1, -1.05]), "Cuello": ("Pecho", [0, .1, -1.15], [0, .75, -1.35]),
  "Cabeza": ("Cuello", [0, .85, -1.4], [0, .7, -2.6], [[[0, 1.2, -1.5], [0, 2.1, -1.3]], [[.5, 1.4, -1.4], [1.2, 1.5, -1]], [[-.5, 1.4, -1.4], [-1.2, 1.5, -1]]]),
  "Cola1": ("Cadera", [0, 0, .95], [0, .05, 1.7]), "Cola2": ("Cola1", [0, .08, 1.75], [0, .15, 2.65]),
  "MusloR": ("Cadera", [.75, -.2, .3], [.95, -1.05, -.1]), "PiernaR": ("MusloR", [.95, -1.15, -.1], [.95, -1.7, .2]), "PieR": ("PiernaR", [.95, -1.85, .15], [1, -2.3, -.4]),
  "BrazoR": ("Pecho", [.6, -.45, -1], [.5, -.9, -1.3])}},
 "Montura": {"raiz": [6, 6.5, 6], "centro": [0, .4, -.2], "h": {
  "Cadera": (None, [0, 1.2, 1.4], [0, 1, -.4]), "Pecho": ("Cadera", [0, 1, -.8], [0, 1.2, -2.6], [[[0, 2.8, .8], [0, 2.8, -.6]]]), "Cuello": ("Pecho", [0, 2, -2.7], [0, 3.6, -3.2]),
  "Cabeza": ("Cuello", [0, 4, -3.3], [0, 4.8, -7.3]),
  "Cola1": ("Cadera", [0, 1.4, 2.9], [0, .5, 5.2]), "Cola2": ("Cola1", [0, .4, 5.3], [0, -.7, 7.7]),
  "MusloR": ("Cadera", [2.9, 1.2, 1.8], [3.3, -1.6, 1]), "PiernaR": ("MusloR", [3.3, -1.9, 1], [2.9, -3.4, 2.4]), "PieR": ("PiernaR", [2.9, -3.7, 2.4], [2.9, -5.5, 2], [[[3, -6, 1.8], [3.6, -6, .4]]]),
  "BrazoR": ("Pecho", [1.9, .3, -2.2], [1.7, -.9, -2.7])}},
 "Triceratops": {"raiz": [4.4, 4.4, 4.4], "centro": [0, -.4, .4], "h": {
  "Cadera": (None, [0, .4, 2.6], [0, .4, .9], [[[1.2, 1, 2.2], [1.2, 1, 1]], [[-1.2, 1, 2.2], [-1.2, 1, 1]]]), "Pecho": ("Cadera", [0, .3, .6], [0, .2, -1], [[[1.2, .8, .4], [1.2, .6, -.6]], [[-1.2, .8, .4], [-1.2, .6, -.6]]]),
  "Cabeza": ("Pecho", [0, .5, -1.4], [0, -.2, -4.2], [[[0, 1.4, -1.8], [0, 3.6, -.7]], [[1, 1.2, -1.6], [2.1, 1.6, -.9]], [[-1, 1.2, -1.6], [-2.1, 1.6, -.9]], [[1, 1.4, -1.6], [1.4, 3, -.8]], [[-1, 1.4, -1.6], [-1.4, 3, -.8]], [[1.6, .4, -1.7], [1.9, .2, -1.6]], [[-1.6, .4, -1.7], [-1.9, .2, -1.6]]]),
  "Cola1": ("Cadera", [0, .3, 3.6], [0, -1.8, 4.1]),
  "BrazoR": ("Pecho", [1.8, -.5, -.6], [1.8, -2, -.5]), "ManoR": ("BrazoR", [1.75, -2.3, -.5], [1.6, -3.8, -.9]),
  "MusloR": ("Cadera", [1.9, 0, 2], [1.9, -1.8, 2.1]), "PiernaR": ("MusloR", [1.85, -2.1, 2.2], [1.7, -3, 2.8]), "PieR": ("PiernaR", [1.7, -3.1, 2.8], [1.6, -3.8, 2.3])}},
 "Cuarzo": {"raiz": [6, 6, 7], "centro": [0, -1, .6], "h": {
  "Cadera": (None, [0, 0, 3.4], [0, 0, -1.6], [[[0, 2.6, -1.5], [0, 2.6, 3.4]], [[2.5, 1, -1.5], [2.5, .6, 3.4]], [[-2.5, 1, -1.5], [-2.5, .6, 3.4]], [[0, 3.4, .7], [0, 5.8, .7]], [[1.5, 3.4, -1.3], [1.8, 5, -1.3]], [[-1.5, 3.4, -1.3], [-1.8, 5, -1.3]],
   [[1.4, 3.4, 2.2], [1.6, 4.8, 2.2]], [[-1.4, 3.4, 2.2], [-1.6, 4.8, 2.2]], [[0, 3.2, 3], [0, 4, 3.3]], [[3.6, 0, -1], [3.6, -.2, 2.5]], [[-3.6, 0, -1], [-3.6, -.2, 2.5]], [[0, -2, -1.2], [0, -2, 3]]]),
  "Cuello": ("Cadera", [0, -.3, -2.8], [0, 1.5, -4]), "Cabeza": ("Cuello", [0, 2.1, -4.4], [0, 2.9, -6.8]),
  "Cola1R": ("Cadera", [.8, -1.7, 4.1], [2, -3, 5.3]), "Cola2R": ("Cola1R", [2.2, -3.1, 5.6], [3.5, -2.2, 7]),
  "BrazoR": ("Cadera", [2.9, -.9, -2.3], [3.2, -2.9, -2.6]), "ManoR": ("BrazoR", [3.2, -3.2, -2.6], [3.3, -5.5, -3]),
  "MusloR": ("Cadera", [2.8, -.9, 2.4], [3, -2.7, 2.2]), "PiernaR": ("MusloR", [3, -3, 2.2], [3, -5.5, 2.1])}},
 "Escarabajo": {"raiz": [4, 3.4, 5], "centro": [0, 0, .3], "h": {
  "Cadera": (None, [0, .3, 3], [0, .3, -.6], [[[1.4, .3, 2.4], [1.4, .3, -.4]], [[-1.4, .3, 2.4], [-1.4, .3, -.4]], [[0, 1.6, 2], [0, 1.6, -.4]], [[0, -1, 2.4], [0, -1, -.2]]]),
  "Cabeza": ("Cadera", [0, .3, -1.2], [0, .2, -2.8], [[[0, .8, -2.9], [0, 2.9, -3.4]], [[.8, .3, -1.4], [.8, .2, -2.3]], [[-.8, .3, -1.4], [-.8, .2, -2.3]]]),
  "BrazoR": ("Cadera", [1, -1, -1.2], [1.9, -.9, -1.8]), "ManoR": ("BrazoR", [2, -1, -1.9], [2.8, -2.7, -2.7]),
  "MusloR": ("Cadera", [1.2, -1.2, .4], [1.9, -.95, .8]), "PiernaR": ("MusloR", [2, -1.05, .85], [2.9, -2.6, 2])}},
 "Charco": {"raiz": [2, 2.4, 3.4], "centro": [0, 0, -.1], "h": {
  "Cadera": (None, [0, .2, 1.2], [0, .2, .1]), "Pecho": ("Cadera", [0, .1, -.1], [0, 0, -1.1]), "Cuello": ("Pecho", [0, .6, -1.3], [0, 1.1, -1.6]),
  "Cabeza": ("Cuello", [0, 1.4, -1.6], [0, 1.5, -2.7], [[[.9, 2, -1.7], [.95, 1.1, -1.5]], [[-.9, 2, -1.7], [-.95, 1.1, -1.5]], [[0, 2.1, -1.7], [0, 2.1, -1.9]]]),
  "Cola1": ("Cadera", [0, .6, 1.6], [0, .9, 2.4]), "Cola2": ("Cola1", [0, 1, 2.5], [0, 2.3, 2.6]),
  "BrazoR": ("Pecho", [.7, -.3, -1], [.75, -1.1, -1]), "ManoR": ("BrazoR", [.75, -1.3, -.95], [.75, -2.3, -1.2]),
  "MusloR": ("Cadera", [.7, -.1, 1.2], [.75, -1, 1.45]), "PiernaR": ("MusloR", [.75, -1.2, 1.55], [.75, -2.3, 1.4])}},
 "Plomada": {"raiz": [2.2, 4.5, 2.2], "centro": [0, 0, 0], "h": {"Cadera": (None, [0, 2, 0], [0, -2, 0])}},
}
def prepara(n):
    V, F, mesh, tex = mallas.lee(n); c = E.Cubos(V, F); d = A[n]; P, pad, fin, ex = {}, {}, {}, {}
    def pon(h, q, s):
        o = lambda x: (x[:-1] + "L" if x and s < 0 and x.endswith("R") else x); m = np.array([s, 1, 1.])
        k = o(h); pad[k] = o(q[0]); P[k] = np.array(q[1], float) * m; P["_" + k] = np.array(q[2], float) * m; fin[k] = "_" + k
        if len(q) > 3: ex[k] = [(np.array(a, float) * m, np.array(b, float) * m) for a, b in q[3]]
    for h, q in d["h"].items():
        pon(h, q, 1)
        if h.endswith("R") or h.endswith("R2"): pon(h, q, -1)
    N, k, w = E.pesar(c, P, fin, ex); ata = {h: (P[h], np.eye(3)) for h in pad}; rep = {h: P[h] - (P[p] if p else 0) for h, p in pad.items()}
    return dict(V=V, F=F, mesh=mesh, tex=tex, c=c, A=P, N=N, k=k, w=w, ata=ata, rep=rep, padre=pad, fin=fin, d=d)
def ejes(x, y, z):
    x, y, z = np.radians([x, y, z]); X = np.array([[1, 0, 0], [0, np.cos(x), -np.sin(x)], [0, np.sin(x), np.cos(x)]]); Y = np.array([[np.cos(y), 0, np.sin(y)], [0, 1, 0], [-np.sin(y), 0, np.cos(y)]]); Z = np.array([[np.cos(z), -np.sin(z), 0], [np.sin(z), np.cos(z), 0], [0, 0, 1]]); return X @ Y @ Z
PASO = {"MusloR": (32, 0, 0), "PiernaR": (-40, 0, 0), "PieR": (14, 0, 0), "MusloL": (-28, 0, 0), "PieL": (20, 0, 0), "BrazoR": (-20, 0, 0), "BrazoL": (22, 0, 0), "ManoL": (-30, 0, 0), "Cola1": (0, 16, 0), "Cola2": (0, 18, 0), "Cola1R": (0, 14, 0), "Cola1L": (0, 14, 0), "Cuello": (-14, 0, 0), "Cabeza": (22, 14, 0)}
def pose(d, g):
    M = {}
    for h, p in d["padre"].items():
        R = ejes(*g.get(h, (0, 0, 0))); M[h] = (d["A"][h], R) if p is None else (M[p][0] + M[p][1] @ d["rep"][h], M[p][1] @ R)
    return M
def ve(n):
    d = prepara(n); M = pose(d, PASO); ru = f"redondo/fotos/hue_{n}.jpg"
    E.dibuja(ru, [(d["V"], d["A"], d["fin"], E.tinte(d["N"], d["k"], d["w"]), n), (E.deformar(d["c"], d["N"], d["k"], d["w"], d["ata"], M), {h: q[0] for h, q in M.items()}, d["fin"], None, "paso")], d["F"], 520); return ru
def medidas(d):
    V = d["V"]; ce = np.array(d["d"]["centro"], float); s = d["d"]["raiz"]; H = V[:, 1].max() - V[:, 1].min()
    ca = d["A"].get("Cabeza", d["A"]["Cadera"]); return dict(raiz=s, cadera=float(ce[1] - V[:, 1].min() - s[1] / 2), malla=[float(x) for x in -ce], cabeza=[0, float(V[:, 1].max() - ce[1] - .08 * H), float(ca[2] - ce[2]) * .6])
if __name__ == "__main__":
    if sys.argv[1] == "ver":
        from PIL import Image
        I = [Image.open(ve(n)) for n in sys.argv[3:]]; M = Image.new("RGB", (max(i.width for i in I), sum(i.height for i in I))); y = 0
        for i in I: M.paste(i, (0, y)); y += i.height
        M.save(f"redondo/fotos/{sys.argv[2]}.jpg", quality=88)
    else:
        from uno import *
        r, w = abrir(1); g = w["E"]
        for n in sys.argv[2:]:
            try: d = prepara(n)
            except Exception as e: print("FALLA", n, repr(e)[:300], flush=True); continue
            O = list(d["padre"]); k = np.array([O.index(h) for h in d["N"]])[d["k"]]
            try: i = huesos.sube(g, n, d["mesh"], O, d["padre"], d["ata"], k, d["w"]); print(n, "malla", i, huesos.arma(g, n, i, d["tex"], O, d["padre"], d["rep"], medidas(d)), flush=True)
            except Exception as e: print("FALLA", n, repr(e)[:400], flush=True)
        r.cerrar()
