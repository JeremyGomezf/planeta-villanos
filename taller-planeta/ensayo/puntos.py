"""En el lugar real: fondo para el mar del borde y puntos de aparición de cada tierra."""
import sys,json; sys.path[:0]=[".","ensayo"]; from uno import *
r,w=abrir(1); g=w["E"]; A=json.load(open("planeta/arenas.json"))
def lua(c,seg=40):
    x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":"Edit","studio_id":g.id}},seg); return x["result"]["content"][0]["text"].strip() if "result" in x else "ERROR "+str(x)[:400]
print(lua('''assert(game.PlaceId==83090612554204) local T=workspace.Terrain local S=Enum.Material.Sand local ya=workspace:Raycast(Vector3.new(2800,60,0),Vector3.new(0,-200,0),(function() local p=RaycastParams.new() p.IgnoreWater=true return p end)()) if ya then return "ya tenía fondo" end
for q=-2560,2559,1280 do for _,s in {-1,1} do T:FillBlock(CFrame.new(q+640,-32,s*2816),Vector3.new(1280,8,512),S) T:FillBlock(CFrame.new(s*2816,-32,q+640),Vector3.new(512,8,1280),S) task.wait() end end
for _,a in {-1,1} do for _,b in {-1,1} do T:FillBlock(CFrame.new(a*2816,-32,b*2816),Vector3.new(512,8,512),S) end end return "fondo puesto"'''))
datos="{"+",".join('{"%s",%s,%s,%s}'%(c,x,z,y) for c,x,z,y,_ in A)+"}"
print(lua('''local P=workspace.Planeta local molde=workspace.Mapa.Apariciones:GetChildren()[1] local F=P:FindFirstChild("Apariciones") if F then F:Destroy() end F=Instance.new("Folder") F.Name="Apariciones"
local rp=RaycastParams.new() rp.RespectCanCollide=true local n,malos=0,{}
local function prueba(x,z,y) local h=workspace:Raycast(Vector3.new(x,y+25,z),Vector3.new(0,-60,0),rp) if not h or h.Instance~=workspace.Terrain or h.Material==Enum.Material.Water or h.Normal.Y<.86 then return end
 if #workspace:GetPartBoundsInBox(CFrame.new(h.Position+Vector3.new(0,6.5,0)),Vector3.new(12,11,12))>0 then return end if workspace:Raycast(h.Position+Vector3.new(0,1,0),Vector3.new(0,16,0),rp) then return end return h.Position end
for _,d in '''+datos+''' do local s for r=0,60,6 do for k=0,(r==0 and 0 or 11) do local a=k*math.pi/6 s=prueba(d[2]+math.cos(a)*r,d[3]+math.sin(a)*r,d[4]) if s then break end end if s then break end end
 if s then local c=molde:Clone() c.Name="Aparicion" c.CFrame=CFrame.new(s+Vector3.new(0,.5,0)) c.Parent=F n+=1 else table.insert(malos,d[1]) end end
F.Parent=P return n.." puntos; sin lugar: "..table.concat(malos,", ")'''))
r.cerrar()
