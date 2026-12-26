"""Arma el código que pega los modelos a la bola."""
import json,numpy as np,sys; sys.path[:0]=["redondo","planeta"]; import lugares
A=np.load("redondo/acomodo.npz",allow_pickle=True); K=[str(k) for k in A["K"]]; f=lambda v:"%.9g"%float(v)
print("determinantes",np.round([np.linalg.det(m) for m in A["M"]],6).min(),np.round([np.linalg.det(m) for m in A["M"]],6).max())
T="{"+",".join('{"%s",%s,%s,%s,%d,"%s"}'%(lugares.T[k][1],f(A["P"][k][0]),f(A["P"][k][1]),f(A["Rk"][k]),int(A["B"][k])+1,K[k]) for k in range(len(K)))+"}"
M="{"+",".join("{"+",".join([f(c[0]),f(c[1])]+[f(q) for q in m.reshape(-1)])+"}" for c,m in zip(A["cen"],A["M"]))+"}"
open("redondo/mueve_listo.luau","w",encoding="utf-8").write(open("redondo/mueve.luau",encoding="utf-8").read().replace("@T",T).replace("@M",M)); print("listo",len(K))
