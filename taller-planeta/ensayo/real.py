"""Pasa el planeta al lugar real, un paso pequeño a la vez y comprobando que Studio siga vivo.
real.py estado | colores número… | limpia | paquetes a b | mar | mapa | modelos paquete… | planta clave… | fin"""
import sys,time; sys.path[:0]=[".","planeta","ensayo"]; from uno import *; import sube_t,materiales as m,tabla as t
r,w=abrir(1); g=w["E"]
def lua(c,seg=40):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":"Edit","studio_id":g.id}},seg); return x["result"]["content"][0]["text"].strip() if "result" in x else "ERROR "+str(x)[:400]
def vivo():
    v=lua('assert(game.PlaceId==83090612554204,"otro lugar") return "vivo "..math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()).." MB"',15)
    if not v.startswith("vivo"): print("SE DETUVO",v); r.cerrar(); sys.exit(1)
    return v
print(vivo(),flush=True); A=sys.argv[1:]; T0=time.time()
if A[0]=="estado": print(lua('''local M=workspace:FindFirstChild("Mapa") local o={"versión "..game.PlaceVersion,"celdas "..workspace.Terrain:CountCells(),"mapa "..tostring(M~=nil)} for _,c in M:GetChildren() do table.insert(o,c.Name.." "..#c:GetChildren()) end table.insert(o,"aparicion1 "..tostring(M.Apariciones:GetChildren()[1].Position)) for _,c in workspace:GetChildren() do table.insert(o,"["..c.Name.."]") end table.insert(o,"gente "..#game:GetService("Players"):GetPlayers()) return table.concat(o," | ")'''))
elif A[0]=="colores":
    for k in map(int,A[1:]):
        c="Color3.fromRGB(%d,%d,%d)"%m.COLOR[k]; print(k,lua(f'workspace.Terrain:SetMaterialColor(Enum.Material.{m.BASE[k]},{c}) return "color"' if k<23 else f'workspace.Terrain:SetMaterialSlot({k},Enum.Material.{m.BASE[k]},"",{c}) return "ranura"'),vivo(),flush=True); time.sleep(.6)
elif A[0]=="limpia": print(sube_t.limpia(r,g)[:200]); time.sleep(3); print(vivo(),lua('return "celdas "..workspace.Terrain:CountCells()'))
elif A[0]=="paquetes":
    for k in range(int(A[1]),int(A[2])+1): a=time.time(); s=sube_t.paquete(r,g,k)[:120]; print(k,s,round(time.time()-a,1),"s",flush=True); time.sleep(1.6); print("  ",vivo(),flush=True)
elif A[0]=="mar": print(sube_t.mar(r,g)[:120]); time.sleep(2); print(vivo(),lua('return "celdas "..workspace.Terrain:CountCells()'))
elif A[0]=="mapa": print(lua('''local M=workspace.Mapa if M:GetAttribute("Planeta") then return "ya movido" end local n=0 for _,d in M:GetDescendants() do if d:IsA("Model") and not d.Parent:IsA("Model") then d:PivotTo(d:GetPivot()+Vector3.new(0,0,772)) n+=1 elseif d:IsA("BasePart") and d.Parent:IsA("Folder") then d.CFrame+=Vector3.new(0,0,772) n+=1 end end M:SetAttribute("Planeta",true) return n.." movidos"'''),vivo())
elif A[0]=="modelos":
    import arma; arma.corre(r,g.id,set(A[1:]) or None); print(vivo())
elif A[0]=="planta":
    import planta; planta.corre(lambda c:(lua(c,60),time.sleep(.25))[0],set(A[1:]) or None); print(vivo())
elif A[0]=="fin": print(lua('''local c=game.ServerStorage:FindFirstChild("Modelos") if c then c:Destroy() end local v=workspace:FindFirstChild("Vitrina") if v then v:Destroy() end local H=game:GetService("ChangeHistoryService") H:SetEnabled(true) H:ResetWaypoints() return "historial encendido"'''),vivo())
print(round(time.time()-T0,1),"s"); r.cerrar()
