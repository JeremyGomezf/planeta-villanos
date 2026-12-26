import sys,time,json; sys.path.insert(0,"."); sys.path.insert(0,"planeta"); from uno import *; import materiales as m
r=Red(); L=[]
for _ in range(12):
    time.sleep(.5); L=[x for x in r.lista() if x.get("file")=="planeta2.rbxlx"]
    if L: break
i=L[0]["id"]
def lua(c,seg=25):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":"Edit","studio_id":i}},seg); return x["result"]["content"][0]["text"].strip()[:300] if "result" in x else str(x)[:300]
