import sys, time, json, numpy as np
import mallas, esqueleto as E
MAN = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}
for n in sys.argv[1].split(","):
    t = time.time(); V, F, *_ = mallas.lee(n); c = E.Cubos(V, F); J = E.humano(c, **MAN.get(n, {})); A = E.articular(c, J)
    N, k, w = E.pesar(c, A, E.FIN); ata, rep = E.atar(A)
    # en reposo y con una zancada, para ver si dobla bien
    def pose(gi):
        M = {}
        for h, p in E.PADRE.items():
            R = gi.get(h, np.eye(3))
            if p is None: M[h] = (A[h], R)
            else: M[h] = (M[p][0] + M[p][1] @ rep[h], M[p][1] @ R)
        return M
    rx = lambda g: np.array([[1, 0, 0], [0, np.cos(np.radians(g)), -np.sin(np.radians(g))], [0, np.sin(np.radians(g)), np.cos(np.radians(g))]])
    M0 = pose({}); M1 = pose({"RightUpperLeg": rx(55), "RightLowerLeg": rx(-60), "LeftUpperLeg": rx(-30), "LeftLowerLeg": rx(-25), "RightUpperArm": rx(-45), "RightLowerArm": rx(60), "LeftUpperArm": rx(80), "LeftLowerArm": rx(50), "UpperTorso": rx(-12)})
    Q0, Q1 = E.deformar(c, N, k, w, ata, M0), E.deformar(c, N, k, w, ata, M1)
    B = lambda M: {h: q[0] for h, q in M.items()}
    E.dibuja(f"redondo/fotos/hue_{n}.jpg", [(V, A, E.FIN, E.tinte(N, k, w), n), (Q0, B(M0), E.FIN, None, "reposo"), (Q1, B(M1), E.FIN, None, "zancada")], F)
    print(n, "trozos", sorted(c.trozos)[::-1][:4], "ingle", J["ingle"][1].round(2), "axila", [J.get("axila" + s, np.zeros(3)).round(2).tolist() for s in "RL"], round(time.time() - t, 1), "s")
