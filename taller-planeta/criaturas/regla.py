"""Dibuja mallas en grande con una cuadrícula, para poner marcas a mano. Uso: regla.py salida vistas Nombre …
vistas: letras de f (frente), l (lado derecho), a (desde arriba). Los números son las coordenadas de la malla."""
import sys, numpy as np
from PIL import Image, ImageDraw
import mallas
def dib(V, F, eje, tam=560):
    # eje: f mira hacia +Z (se ve la cara, que mira a -Z); l mira desde +X; a desde arriba
    (ux, sx), (uy, sy), (uz, sz) = {"f": ((0, -1), (1, 1), (2, -1)), "l": ((2, 1), (1, 1), (0, 1)), "a": ((2, 1), (0, -1), (1, 1))}[eje]
    im = Image.new("RGB", (tam, tam), (26, 28, 32)); d = ImageDraw.Draw(im); lo, hi = V.min(0), V.max(0)
    e = (tam - 44) / max((hi - lo)[ux], (hi - lo)[uy]); mx, my = (lo + hi)[ux] / 2, (lo + hi)[uy] / 2
    X = tam / 2 + sx * (V[:, ux] - mx) * e; Y = tam / 2 - sy * (V[:, uy] - my) * e
    C = V[F]; n = np.cross(C[:, 1] - C[:, 0], C[:, 2] - C[:, 0]); n /= np.linalg.norm(n, axis=1)[:, None] + 1e-9
    luz = np.clip(n[:, uz] * sz, 0, 1)
    for f in np.argsort((C[:, :, uz] * sz).mean(1)):
        if luz[f] > 0: q = int(70 + 160 * luz[f]); d.polygon([(X[i], Y[i]) for i in F[f]], fill=(q, q, int(q * .94)))
    paso = 1 if (hi - lo).max() < 14 else 2
    for u, s, m, vert in ((ux, sx, mx, True), (uy, sy, my, False)):
        for t in np.arange(np.floor(lo[u]), np.ceil(hi[u]) + .1, paso):
            p = tam / 2 + s * (t - m) * e if vert else tam / 2 - s * (t - m) * e
            if 0 < p < tam:
                d.line([(p, 0), (p, tam)] if vert else [(0, p), (tam, p)], fill=(210, 90, 60) if abs(t) < 1e-6 else (90, 130, 170), width=1)
                d.text((p + 2, tam - 12) if vert else (2, p + 1), f"{t:g}", fill=(255, 230, 90))
    return im
if __name__ == "__main__":
    vs, N = sys.argv[2], sys.argv[3:]; L = []
    for n in N:
        V, F, _, _ = mallas.lee(n)
        for v in vs:
            i = dib(V, F, v); ImageDraw.Draw(i).text((30, 2), f"{n} {v}", fill=(140, 255, 140)); L.append(i)
    c = len(vs) if len(N) == 1 else max(len(vs), (4 if len(vs) < 3 else 3)); f = (len(L) + c - 1) // c
    M = Image.new("RGB", (c * 560, f * 560))
    for k, i in enumerate(L): M.paste(i, (k % c * 560, k // c * 560))
    M.save(f"redondo/fotos/{sys.argv[1]}.jpg", quality=88)
