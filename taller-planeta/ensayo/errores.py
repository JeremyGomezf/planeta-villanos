"""Errores y avisos de la partida en curso."""
import sys; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]
for d in ("Client","Server"):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":'''local o={} for _,l in game:GetService("LogService"):GetLogHistory() do if l.messageType==Enum.MessageType.MessageError or l.messageType==Enum.MessageType.MessageWarning then table.insert(o,(l.messageType==Enum.MessageType.MessageError and "ERROR " or "aviso ")..l.message:sub(1,220)) end end return #o.." "..table.concat(o,"\\n",math.max(1,#o-11))''',"datamodel_type":d,"studio_id":g.id}},20); print("==",d,x["result"]["content"][0]["text"].strip()[:1500] if "result" in x else x)
r.cerrar()
