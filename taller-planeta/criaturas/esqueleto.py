"""Le pone huesos a una malla: busca sus articulaciones, reparte los pesos y dibuja cómo quedó.

Los pesos salen de cuánto hay que andar por dentro del cuerpo desde cada hueso hasta cada punto, así
una mano pegada a la cadera no arrastra la cadera. Para eso la malla se llena de cubitos."""
import numpy as np
from scipy import ndimage, sparse
from scipy.sparse.csgraph import dijkstra
from scipy.spatial import cKDTree

class Cubos:
    """La malla llena de cubitos: cuáles son del cuerpo, qué tan adentro están y cómo se camina entre ellos."""
    def __init__(s, V, F, n=76):
        s.V, s.F = V, F
        lo, hi = V.min(0), V.max(0)
        s.paso = (hi - lo).max() / n
        s.o = lo - s.paso * 2.5
        s.forma = np.ceil((hi - s.o) / s.paso).astype(int) + 3
        A, B, C = V[F[:, 0]], V[F[:, 1]], V[F[:, 2]]
        lado = np.maximum(np.linalg.norm(B - A, axis=1), np.linalg.norm(C - A, axis=1))
        piel = np.zeros(s.forma, bool)
        for k in np.unique(np.maximum(np.ceil(lado / (s.paso * .5)).astype(int), 1)):
            i = np.where(np.maximum(np.ceil(lado / (s.paso * .5)).astype(int), 1) == k)[0]
            u, v = np.meshgrid(np.arange(k + 1) / k, np.arange(k + 1) / k); m = u + v <= 1.0001
            for a, b in zip(u[m], v[m]):
                q = A[i] + (B[i] - A[i]) * a + (C[i] - A[i]) * b
                piel[tuple(((q - s.o) / s.paso).astype(int).T)] = True
        fuera = ndimage.label(~piel)[0]; fuera = fuera == fuera[0, 0, 0]
        s.lleno = ~fuera
        et, cu = ndimage.label(s.lleno, np.ones((3, 3, 3)))
        s.trozos = np.bincount(et.ravel())[1:]
        s.hondo = ndimage.distance_transform_edt(s.lleno)
        s.idx = -np.ones(s.forma, int); s.C = np.argwhere(s.lleno); s.idx[s.lleno] = np.arange(len(s.C))
        s.P = s.o + (s.C + .5) * s.paso
        fi, co, la = [], [], []
        for d in np.argwhere(np.ones((3, 3, 3))) - 1:
            if tuple(d) <= (0, 0, 0): continue
            q = s.C + d; j = s.idx[tuple(q.T)]; k = j >= 0
            fi.append(np.where(k)[0]); co.append(j[k]); la.append(np.full(k.sum(), np.linalg.norm(d)))
        # Trozos sueltos (un arma, una placa que flota) se unen al cuerpo por donde estén más cerca.
        for t in np.argsort(-s.trozos)[1:]:
            if s.trozos[t] < 3: continue
            mio = et[s.lleno] == t + 1; otro = et[s.lleno] == np.argmax(s.trozos) + 1
            dd, j = cKDTree(s.C[otro]).query(s.C[mio]); m = np.argsort(dd)[:6]
            fi.append(np.where(mio)[0][m]); co.append(np.where(otro)[0][j[m]]); la.append(dd[m] * 1.5)
        s.fi, s.co, s.la = map(np.concatenate, (fi, co, la))
        s.arbol = cKDTree(s.P)
    def grafo(s, coste=None):
        w = s.la if coste is None else s.la * (coste[s.fi] + coste[s.co]) / 2
        n = len(s.C); return sparse.csr_matrix((np.r_[w, w], (np.r_[s.fi, s.co], np.r_[s.co, s.fi])), (n, n))
    def cerca(s, p): return s.arbol.query(np.atleast_2d(p))[1]
    def camino(s, desde, hasta):
        """Por el centro del cuerpo de un punto a otro."""
        h = s.hondo[s.lleno]; g = s.grafo(1 / (h ** 2))
        a, b = s.cerca(desde)[0], s.cerca(hasta)[0]
        _, pre = dijkstra(g, indices=a, return_predecessors=True)
        L = [b]
        while L[-1] != a and pre[L[-1]] >= 0: L.append(pre[L[-1]])
        q = s.P[L[::-1]]
        return ndimage.uniform_filter1d(q, 5, axis=0, mode="nearest") if len(q) > 5 else q

def en_camino(q, f):
    """El punto que queda a esa parte (0 a 1) del largo de un camino."""
    l = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]
    return np.array([np.interp(f * l[-1], l, q[:, k]) for k in range(3)])

def humano(c, **manual):
    """Las articulaciones de alguien de pie con los brazos algo abiertos, mirando a -Z. Derecha es +X.
    Lo que venga en "manual" manda: x, y, z del lado derecho; el izquierdo sale por espejo si no se da."""
    P, V = c.P, c.V; lo, hi = V.min(0), V.max(0); H = hi[1] - lo[1]
    capas = []
    for y in range(c.forma[1]):
        et, n = ndimage.label(c.lleno[:, y, :], np.ones((3, 3)))
        L = []
        for k in range(1, n + 1):
            q = np.argwhere(et == k)
            if len(q) > 3: L.append((c.o[0] + (q[:, 0].mean() + .5) * c.paso, c.o[2] + (q[:, 1].mean() + .5) * c.paso, len(q), c.o[0] + (q[:, 0].min()) * c.paso, c.o[0] + (q[:, 0].max() + 1) * c.paso))
        capas.append(sorted(L))
    Y = lambda k: c.o[1] + (k + .5) * c.paso
    # Los brazos: bajando desde donde se separan del tronco, el trozo de cada lado que sigue al de arriba.
    axila, brazos = {}, {}
    et3 = [ndimage.label(c.lleno[:, y, :], np.ones((3, 3)))[0] for y in range(c.forma[1])]
    for lado in (1, -1):
        for k in range(c.forma[1] - 1, 0, -1):
            L = capas[k]
            if Y(k) > lo[1] + .92 * H or len(L) < 3: continue
            b = L[-1] if lado > 0 else L[0]
            if b[0] * lado < .17 * H or not any(q[3] < .03 * H and q[4] > -.03 * H for q in L): continue
            # se sigue hacia abajo; un hombro o un adorno se acaba enseguida, un brazo no
            x = int((b[0] - c.o[0]) / c.paso); z = int((b[1] - c.o[2]) / c.paso)
            n = [i for i in np.unique(et3[k]) if i and abs((np.argwhere(et3[k] == i)[:, 0].mean() + .5) * c.paso + c.o[0] - b[0]) < 1e-6]
            m = np.isin(et3[k], n); T = [(k, m)]
            for j in range(k - 1, 0, -1):
                n = [i for i in np.unique(et3[j][m]) if i]
                n = [i for i in n if (np.argwhere(et3[j] == i)[:, 0].mean() * c.paso + c.o[0]) * lado > .07 * H]
                if not n: break
                m = np.isin(et3[j], n); T.append((j, m))
            if len(T) * c.paso > .07 * H: axila[lado] = (k, b); brazos[lado] = T; break
    # La entrepierna: subiendo, donde las dos piernas se vuelven una.
    ingle = None
    for k, L in enumerate(capas):
        if Y(k) > lo[1] + .62 * H: break
        cen = [q for q in L if q[3] < .02 * H and q[4] > -.02 * H and q[2] > 6]
        if cen and Y(k) > lo[1] + .12 * H: ingle = Y(k); break
    J = {}
    J["ingle"] = np.array([0, ingle if ingle else lo[1] + .47 * H, 0])
    for lado, s_ in ((1, "R"), (-1, "L")):
        m = P[:, 0] * lado > 0
        # el pie: el centro de lo más bajo de ese lado
        bajo = P[m & (P[:, 1] < lo[1] + .06 * H)]
        if len(bajo): J["planta" + s_] = np.array([np.median(bajo[:, 0]), lo[1], np.median(bajo[:, 2])])
        if lado in axila:
            k, b = axila[lado]; ya = Y(k)
            J["axila" + s_] = np.array([b[3] if lado > 0 else b[4], ya, b[1]])
            j, t = brazos[lado][-2 if len(brazos[lado]) > 1 else -1]; q = np.argwhere(t).mean(0)
            J["punta" + s_] = np.array([c.o[0] + (q[0] + .5) * c.paso, Y(j), c.o[2] + (q[1] + .5) * c.paso])
    # Si un brazo salió mucho más corto que el otro, se confundió: vale el espejo del bueno.
    largo = {s_: np.linalg.norm(J["punta" + s_] - J["axila" + s_]) if "punta" + s_ in J else 0 for s_ in "RL"}
    for s_, o_ in ("RL", "LR"):
        if largo[s_] < .75 * largo[o_]:
            for q in ("axila", "punta"): J[q + s_] = J[q + o_] * [-1, 1, 1]
    J["alto"], J["bajo"], J["H"] = hi[1], lo[1], H
    M = {k: np.array(v, float) for k, v in manual.items()}
    for k in list(M):
        if k.endswith("R") and k[:-1] + "L" not in M: M[k[:-1] + "L"] = M[k] * [-1, 1, 1]
    J.update(M)
    return J

def articular(c, J):
    """De las marcas a las 15 articulaciones, con los nombres de las partes de un personaje de Roblox."""
    H, lo = J["H"], J["bajo"]; ing = J["ingle"][1]; A = {}
    ejex = np.median([J[k][0] for k in ("plantaR", "plantaL") if k in J]) if "plantaR" in J else 0
    # La cadera va bajo lo más grueso del tronco y encima de los tobillos: una capa o una falda no cuentan.
    m = (np.abs(c.P[:, 0] - ejex) < .08 * H) & (c.P[:, 1] > ing + .1 * H) & (c.P[:, 1] < ing + .3 * H)
    h = c.hondo[c.lleno]; zt = c.P[m][np.argmax(h[m]), 2]
    tz = [np.median(c.P[(np.abs(c.P[:, 1] - (lo + .085 * H)) < .02 * H) & (np.abs(c.P[:, 0] - J["planta" + s][0]) < .05 * H), 2]) for s in "RL" if "planta" + s in J]
    zc = J["cadera"][2] if "cadera" in J else .6 * zt + .4 * np.nanmean(tz)
    for lado, s in ((1, "R"), (-1, "L")):
        w = "Right" if lado > 0 else "Left"
        if "hombro" + s in J: hom = J["hombro" + s]
        else:
            ax = J["axila" + s]; hom = np.array([ax[0] + lado * .012 * H, ax[1] + .062 * H, ax[2]])
        pu = J["punta" + s]; q = c.camino(hom, pu)
        A[w + "UpperArm"] = hom
        A[w + "LowerArm"] = J["codo" + s] if "codo" + s in J else en_camino(q, .43)
        A[w + "Hand"] = J["muneca" + s] if "muneca" + s in J else en_camino(q, .78)
        A[w + "_punta"] = pu
        pl = J["planta" + s]
        cad = J["cadera" + s] if "cadera" + s in J else np.array([pl[0] * .35 + lado * .045 * H, ing + .035 * H, zc])
        tob = J["tobillo" + s] if "tobillo" + s in J else np.array([pl[0], lo + .055 * H, 0])
        if "tobillo" + s not in J:
            z = c.P[(np.abs(c.P[:, 1] - (lo + .085 * H)) < .02 * H) & (np.abs(c.P[:, 0] - pl[0]) < .09 * H)]; tob[2] = np.median(z[:, 2]) if len(z) else zc
        A[w + "UpperLeg"] = cad
        if "rodilla" + s in J: A[w + "LowerLeg"] = J["rodilla" + s]
        else: A[w + "LowerLeg"] = en_camino(c.camino(cad, tob), .52)
        A[w + "Foot"] = tob
        A[w + "_dedos"] = np.array([pl[0], lo + .02 * H, pl[2] - .08 * H])
    hy = (A["RightUpperArm"][1] + A["LeftUpperArm"][1]) / 2; cx = (A["RightUpperLeg"][0] + A["LeftUpperLeg"][0]) / 2
    A["LowerTorso"] = np.array([cx, ing + .055 * H, zc])
    A["UpperTorso"] = J["cintura"] if "cintura" in J else np.array([cx, A["LowerTorso"][1] + (hy - A["LowerTorso"][1]) * .32, zc])
    A["Head"] = J["cuello"] if "cuello" in J else np.array([cx, hy + (J["alto"] - hy) * .22, zc])
    A["_coronilla"] = J["coronilla"] if "coronilla" in J else np.array([cx, J["alto"], A["Head"][2]])
    return A

PADRE = {"LowerTorso": None, "UpperTorso": "LowerTorso", "Head": "UpperTorso"}
FIN = {"LowerTorso": "UpperTorso", "UpperTorso": "Head", "Head": "_coronilla"}
for w in ("Right", "Left"):
    PADRE.update({w + "UpperArm": "UpperTorso", w + "LowerArm": w + "UpperArm", w + "Hand": w + "LowerArm",
                  w + "UpperLeg": "LowerTorso", w + "LowerLeg": w + "UpperLeg", w + "Foot": w + "LowerLeg"})
    FIN.update({w + "UpperArm": w + "LowerArm", w + "LowerArm": w + "Hand", w + "Hand": w + "_punta",
                w + "UpperLeg": w + "LowerLeg", w + "LowerLeg": w + "Foot", w + "Foot": w + "_dedos"})

def con_mas(A, mas):
    """Suma huesos propios al esqueleto humano. mas: {nombre: {"padre":…, "de":[…], "a":[…]}}"""
    padre, fin = dict(PADRE), dict(FIN)
    for h, q in (mas or {}).items():
        A[h] = np.array(q["de"], float); A["_" + h] = np.array(q["a"], float); padre[h] = q["padre"]; fin[h] = "_" + h
    return padre, fin

def pesar(c, A, fin, extra=None, dureza=4, suave=3):
    """Pesos de cada vértice para cada hueso (4 como mucho). "extra": hueso → más segmentos que son suyos."""
    N = list(fin); g = c.grafo(); D = []
    for h in N:
        S = [(A[h], A[fin[h]])] + [(np.array(a, float), np.array(b, float)) for a, b in (extra or {}).get(h, [])]
        q = np.concatenate([a + (b - a) * t for a, b in S for t in [np.linspace(.04, .96, 40)[:, None]]])
        d = dijkstra(g, indices=np.unique(c.cerca(q)), min_only=True); D.append(d)
    D = np.array(D).T * c.paso; D[~np.isfinite(D)] = 1e6
    i = c.arbol.query(c.V, k=4); w = 1 / (i[0] + c.paso * .3); w /= w.sum(1)[:, None]
    d = (D[i[1]] * w[:, :, None]).sum(1)
    W = 1 / (d + c.paso * .8) ** dureza; W /= W.sum(1)[:, None]
    # Los vértices repetidos en las costuras tienen que quedar iguales; luego se suaviza por la piel.
    _, inv = np.unique(np.round(c.V / (c.paso * .02)).astype(int), axis=0, return_inverse=True); inv = inv.ravel(); n = inv.max() + 1
    U = np.zeros((n, len(N))); np.add.at(U, inv, W); U /= np.bincount(inv)[:, None]
    e = np.concatenate([inv[c.F[:, [0, 1]]], inv[c.F[:, [1, 2]]], inv[c.F[:, [2, 0]]]]); e = np.r_[e, e[:, ::-1]]
    M = sparse.csr_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (n, n)); M.data[:] = 1; gr = np.maximum(np.asarray(M.sum(1)).ravel(), 1)
    for _ in range(suave): U = U * .4 + .6 * (M @ U) / gr[:, None]
    W = U[inv]
    k = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, k, 1); w[w < .02] = 0; w /= w.sum(1)[:, None]
    falta = 4 - k.shape[1]  # con menos de cuatro huesos se rellena con ceros
    return N, np.pad(k, ((0, 0), (0, max(falta, 0)))), np.pad(w, ((0, 0), (0, max(falta, 0))))

def giro(de, a):
    """La rotación más corta que lleva una dirección a otra."""
    de, a = de / np.linalg.norm(de), a / np.linalg.norm(a); v, co = np.cross(de, a), de @ a
    if co < -.9999: return np.diag([1., -1., -1.])
    K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); return np.eye(3) + K + K @ K / (1 + co)

def atar(A, padre=PADRE):
    """Cómo está cada hueso en la malla (posición y giro) y a qué distancia de su padre queda en reposo.
    En reposo brazos y piernas cuelgan rectos, como espera Roblox: por eso el giro va en la malla."""
    ata, reposo = {}, {}; abajo = np.array([0, -1., 0])
    for h in padre:
        R = np.eye(3)
        if h.endswith(("Arm", "Leg")): R = giro(abajo, A[FIN[h]] - A[h])
        if h.endswith("Hand"): R = ata[padre[h]][1]
        ata[h] = (A[h], R)
        p = padre[h]
        if p is None: reposo[h] = np.zeros(3)
        else: reposo[h] = ata[p][1].T @ (A[h] - A[p])
    return ata, reposo

def deformar(c, N, k, w, ata, mundo):
    """Cómo queda la malla si cada hueso está en mundo[h] = (posición, giro)."""
    Q = np.zeros_like(c.V)
    for j, h in enumerate(N):
        p, R = ata[h]; p2, R2 = mundo[h]; q = (c.V - p) @ R @ R2.T + p2
        Q += q * np.where(k == j, w, 0).sum(1)[:, None]
    return Q

def dibuja(ruta, vistas, F, tam=430):
    """Vistas de frente y de lado, con los huesos encima. vistas: [(V, {hueso: punto}, fin, pesos o None, título)]"""
    from PIL import Image, ImageDraw
    im = Image.new("RGB", (tam * 2 * len(vistas), tam + 16), (28, 30, 34)); d = ImageDraw.Draw(im)
    lo = np.min([v[0].min(0) for v in vistas], 0); hi = np.max([v[0].max(0) for v in vistas], 0); e = (tam - 30) / (hi - lo).max(); m = (lo + hi) / 2
    for n, (V, A, fin, W, tit) in enumerate(vistas):
        C = V[F]; nor = np.cross(C[:, 1] - C[:, 0], C[:, 2] - C[:, 0]); nor /= np.linalg.norm(nor, axis=1)[:, None] + 1e-9
        for vi, (ej, sg, pr, ps) in enumerate(((0, -1, 2, -1), (2, -1, 0, 1))):
            ox = tam * (2 * n + vi) + tam / 2
            X = ox + sg * (V[:, ej] - m[ej]) * e; Yp = 8 + tam / 2 - (V[:, 1] - m[1]) * e
            luz = np.clip(nor[:, pr] * ps, 0, 1); orden = np.argsort((C[:, :, pr] * ps).mean(1))
            for f in orden:
                if luz[f] <= 0: continue
                b = np.array([205, 200, 190]) if W is None else W[F[f]].mean(0)
                q = tuple((b * (.35 + .65 * luz[f])).astype(int)); d.polygon([(X[i], Yp[i]) for i in F[f]], fill=q)
            for h, z in fin.items():
                if h in A and z in A:
                    a, b = A[h], A[z]; d.line([(ox + sg * (a[ej] - m[ej]) * e, 8 + tam / 2 - (a[1] - m[1]) * e), (ox + sg * (b[ej] - m[ej]) * e, 8 + tam / 2 - (b[1] - m[1]) * e)], fill=(255, 60, 40), width=2)
            for h, a in A.items():
                x, y = ox + sg * (a[ej] - m[ej]) * e, 8 + tam / 2 - (a[1] - m[1]) * e; d.ellipse([x - 3, y - 3, x + 3, y + 3], fill=(255, 230, 60))
        d.text((tam * 2 * n + 6, 2), tit, fill=(240, 240, 120))
        # regla: cada marca es una décima del alto
        for t in np.arange(0, 1.01, .1):
            y = lo[1] + t * (hi[1] - lo[1]); py = 8 + tam / 2 - (y - m[1]) * e; d.line([(tam * 2 * n, py), (tam * 2 * n + 6, py)], fill=(120, 160, 200)); d.text((tam * 2 * n + 8, py - 5), f"{y:.1f}", fill=(120, 160, 200))
    im.save(ruta, quality=88)

COLORES = np.array([[230, 80, 70], [80, 170, 90], [90, 120, 230], [230, 200, 70], [190, 90, 210], [80, 200, 210], [240, 140, 60], [150, 150, 150],
                    [120, 80, 50], [200, 240, 120], [255, 170, 200], [60, 90, 140], [170, 60, 100], [120, 200, 160], [240, 240, 240], [90, 60, 160], [200, 130, 90], [60, 140, 60], [140, 190, 255], [255, 220, 160]])
def tinte(N, k, w):
    return (COLORES[k % len(COLORES)] * w[:, :, None]).sum(1)
