"""En el lugar real: quita el neón y apaga los colores chillones de los edificios; hunde la base blanca de los cristales."""
import sys; sys.path[:0]=[".","ensayo"]; from uno import *
CALMA='''local function calma(p) if not p:IsA("BasePart") then return 0 end local rgb=Color3.fromRGB
 if p.Material==Enum.Material.Neon or p.Material==Enum.Material.ForceField then if p.Name:find("Street_Light") then p.Color=rgb(255,240,214) return 0 end
  p.Material=Enum.Material.SmoothPlastic p.Color=if p.Name:find("garage_roof") then rgb(196,200,200) elseif p.Name:find("VineLight") or p.Name:find("lamp") or p.Name:find("light") then rgb(232,220,196) else rgb(150,150,148) return 1 end
 local T={["3890a2"]=rgb(98,122,124),["e29b40"]=rgb(172,130,92),["ffaa00"]=rgb(150,118,70),["3737a5"]=rgb(92,94,98),["3b76b1"]=rgb(120,126,130)} local c=T[p.Color:ToHex()] if c then p.Color=c return 1 end return 0 end '''
if __name__=="__main__":
    r,w=abrir(1); g=w["E"]
    def lua(c,seg=50):
        x=r.rpc("tools/call",{"name":"execute_luau","arguments":{"code":c,"datamodel_type":"Edit","studio_id":g.id}},seg); return x["result"]["content"][0]["text"].strip() if "result" in x else "ERROR "+str(x)[:400]
    print(lua(CALMA+'''local n=0 for _,p in workspace.Planeta:GetDescendants() do n+=calma(p) end local k=0 for _,t in workspace.Planeta:GetChildren() do for _,m in t:GetChildren() do if m.Name=="Cristal" and not m:GetAttribute("Hondo") then local _,s=m:GetBoundingBox() m:PivotTo(m:GetPivot()*CFrame.new(0,-s.Y*.13,0)) m:SetAttribute("Hondo",true) k+=1 end end end return n.." piezas calmadas, "..k.." cristales hundidos"'''))
    r.cerrar()
