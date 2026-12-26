"""Cliente del MCP de Studio: una sola conexión para varias llamadas."""
import base64, glob, json, os, queue, subprocess, sys, threading, time

sys.stdout.reconfigure(encoding="utf-8")
EXE = max(glob.glob(os.path.expandvars("%LOCALAPPDATA%/Roblox/Versions/version-*/StudioMCP.exe")), key=os.path.getmtime)
SCRATCH = os.path.dirname(os.path.abspath(__file__)).replace("\\", "/") + "/"
PLACE = 83090612554204


class Studio:
    def __init__(self):
        self.p = subprocess.Popen([EXE], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                  stderr=subprocess.DEVNULL, text=True, encoding="utf-8")
        self.q = queue.Queue()
        threading.Thread(target=lambda: [self.q.put(l) for l in self.p.stdout], daemon=True).start()
        self.n = 0
        self.rpc("initialize", {"protocolVersion": "2024-11-05", "capabilities": {},
                                "clientInfo": {"name": "claude-code", "version": "1"}})
        self.send({"jsonrpc": "2.0", "method": "notifications/initialized"})
        for _ in range(10):
            time.sleep(1)
            lista = json.loads(self.call("list_roblox_studios", raw=True))["studios"]
            ids = [s["id"] for s in lista if s.get("placeId") == PLACE]
            if ids:
                self.id = ids[0]
                return
        raise SystemExit("Godia Prueba no está abierta en Studio")

    def send(self, m):
        self.p.stdin.write(json.dumps(m) + "\n")
        self.p.stdin.flush()

    def rpc(self, method, params, t=50):
        self.n += 1
        i = self.n
        self.send({"jsonrpc": "2.0", "id": i, "method": method, "params": params})
        end = time.time() + t
        while time.time() < end:
            try:
                m = json.loads(self.q.get(timeout=1))
            except (queue.Empty, ValueError):
                continue
            if m.get("id") == i:
                return m
        return {"error": "sin respuesta: " + method}

    def call(self, name, raw=False, img=None, **args):
        if not raw:
            args["studio_id"] = self.id
        r = self.rpc("tools/call", {"name": name, "arguments": args})
        if "result" not in r:
            return "ERROR " + json.dumps(r, ensure_ascii=False)
        out = []
        for c in r["result"]["content"]:
            if c["type"] == "image":
                f = SCRATCH + (img or "captura") + (".png" if "png" in c.get("mimeType", "") else ".jpg")
                open(f, "wb").write(base64.b64decode(c["data"]))
                out.append("[imagen " + f + "]")
            else:
                out.append(c.get("text", ""))
        return "\n".join(out)

    def lua(self, code, dm="Edit"):
        return self.call("execute_luau", code=code, datamodel_type=dm)

    def close(self):
        self.p.kill()
