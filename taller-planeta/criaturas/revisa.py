"""Dibuja los huesos de varios humanoides en una sola imagen. Uso: revisa.py salida Nombre …"""
import sys, json, os, time, numpy as np
from concurrent.futures import ProcessPoolExecutor
from PIL import Image
import mallas, esqueleto as E
rx = lambda g: np.array([[1, 0, 0], [0, np.cos(np.radians(g)), -np.sin(np.radians(g))], [0, np.sin(np.radians(g)), np.cos(np.radians(g))]])
PASO = {"RightUpperLeg": rx(55), "RightLowerLeg": rx(-60), "LeftUpperLeg": rx(-30), "LeftLowerLeg": rx(-25), "RightUpperArm": rx(-45), "RightLowerArm": rx(60), "LeftUpperArm": rx(80), "LeftLowerArm": rx(50), "UpperTorso": rx(-12)}
def pose(d, gi):
    M = {}
    for h, p in d["padre"].items():
        R = gi.get(h, np.eye(3)); M[h] = (d["A"][h], R) if p is None else (M[p][0] + M[p][1] @ d["rep"][h], M[p][1] @ R)
    return M
def uno(n):
    import humano
    man = json.load(open(os.path.join(mallas.AQUI, "marcas.json"), encoding="utf-8")).get(n, {})
    try: d = humano.prepara(n, **man)
    except Exception as e: return n, None, repr(e)
    c, k, w = d["c"], d["k"], d["w"]; M0, M1 = pose(d, {}), pose(d, PASO); B = lambda M: {h: q[0] for h, q in M.items()}; ru = f"redondo/fotos/hue_{n}.jpg"
    E.dibuja(ru, [(d["V"], d["A"], d["fin"], E.tinte(d["N"], k, w), n), (E.deformar(c, d["N"], k, w, d["ata"], M0), B(M0), d["fin"], None, "reposo"), (E.deformar(c, d["N"], k, w, d["ata"], M1), B(M1), d["fin"], None, "zancada")], d["F"])
    J = d["J"]; return n, ru, f'ingle {J["ingle"][1]:.2f} brazo {[J.get("punta"+s, np.zeros(3)).round(1).tolist() for s in "RL"]} trozos {sorted(c.trozos)[::-1][:3]}'
if __name__ == "__main__":
    I = []
    with ProcessPoolExecutor(5) as ex:
        for n, ru, t in ex.map(uno, sys.argv[2:]):
            print(n, t)
            if ru: im = Image.open(ru); I.append(im.resize((1500, int(im.height * 1500 / im.width))))
    M = Image.new("RGB", (1500, sum(i.height for i in I))); y = 0
    for i in I: M.paste(i, (0, y)); y += i.height
    M.save(f"redondo/fotos/{sys.argv[1]}.jpg", quality=88)
