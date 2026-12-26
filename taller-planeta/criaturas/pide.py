"""Pide a Studio los modelos de una lista que falten o hayan fallado. Uso: pide.py pedidos3.json [cuántos como mucho] [Nombre …]"""
import json, os, sys
from uno import *
import mallas
ruta = os.path.join(mallas.AQUI, sys.argv[1]); L = json.load(open(ruta, encoding="utf-8")); tope = int(sys.argv[2]) if len(sys.argv) > 2 else 99; solo = sys.argv[3:]
r, w = abrir(1); g = w["E"]; n = 0
for d in L:
    if d.get("mesh") or (d.get("jobId") and not d.get("falla") and not d.get("listo")) or (solo and d["n"] not in solo) or n >= tope: continue
    for k in ("falla", "jobId", "listo"): d.pop(k, None)
    a = dict(d["args"]); a["async"] = True; a["studio_id"] = g.id
    x = r.rpc("tools/call", {"name": d["tool"], "arguments": a}, 40); t = x["result"]["content"][0]["text"] if "result" in x else str(x)
    try: d["jobId"] = json.loads(t)["jobId"]; n += 1; print("pedido", d["n"])
    except Exception: d["falla"] = t[:200]; print("no", d["n"], t[:200])
json.dump(L, open(ruta, "w", encoding="utf-8"), ensure_ascii=False, indent=1); r.cerrar()
