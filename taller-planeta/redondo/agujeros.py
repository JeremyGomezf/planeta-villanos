"""Tira rayos hacia el centro por toda la bola: donde no choca con nada hay un agujero."""
HUECOS='''local n,mal,agua,peor=%d,{},0,0 local g=math.pi*(3-math.sqrt(5)) local p=RaycastParams.new() p.IgnoreWater=true local fila=0
for i=%d,n-1,%d do local y=1-2*(i+.5)/n local r=math.sqrt(1-y*y) local a=g*i local u=Vector3.new(math.cos(a)*r,y,math.sin(a)*r) local f=workspace:Raycast(u*1890,u*-460,p) if not f then fila+=1 if #mal<40 then table.insert(mal,string.format("%%.4f,%%.4f,%%.4f",u.X,u.Y,u.Z)) end end end
return fila.." huecos: "..table.concat(mal," ")'''
