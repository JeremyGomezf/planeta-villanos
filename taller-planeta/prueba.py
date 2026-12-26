from juego import Juego
import time
REG='''
if not _G.reg then
	_G.reg={} _G.t0=workspace:GetServerTimeNow()
	game.ReplicatedStorage.Eventos.Efecto.OnClientEvent:Connect(function(t,d)
		local s={string.format("%.2f",workspace:GetServerTimeNow()-_G.t0),t}
		for _,k in {"Personaje","Atacante","Objetivo","Combo","Tipo","Poder","Cantidad","Fuerte"} do
			local v=d[k]
			if v~=nil then table.insert(s,k.."="..(typeof(v)=="Instance" and v.Name or type(v)=="number" and string.format("%.1f",v) or tostring(v))) end
		end
		table.insert(_G.reg,table.concat(s," "))
	end)
end
table.clear(_G.reg) _G.t0=workspace:GetServerTimeNow() return "ok"'''
class P(Juego):
    def limpiar(self): return self.lua(REG,"Client").strip()
    def registro(self): return self.lua('return table.concat(_G.reg,"\\n")',"Client").strip()
    def poner(self,x,z,mx,mz,y=3.4):
        """Coloca al jugador en (x,z), a "y" del suelo, mirando a (mx,mz), con la cámara detrás."""
        return self.lua(f'''local c=game.Players.LocalPlayer.Character local r=c.HumanoidRootPart
local pr=RaycastParams.new() pr.RespectCanCollide=true pr.FilterDescendantsInstances=game:GetService("CollectionService"):GetTagged("Combatiente")
local h=workspace:Raycast(Vector3.new({x},190,{z}),Vector3.new(0,-260,0),pr) local suelo=h and h.Position.Y or 0
local d=(Vector3.new({mx},0,{mz})-Vector3.new({x},0,{z})).Unit
r.CFrame=CFrame.lookAlong(Vector3.new({x},suelo+{y},{z}),d) r.AssemblyLinearVelocity=Vector3.zero
workspace.CurrentCamera.CFrame=CFrame.lookAlong(r.Position-d*12+Vector3.new(0,5,0),(d*12+Vector3.new(0,-3,0)).Unit)
return "ok"''',"Client").strip()
    def estado(self,nombre):
        return self.lua(f'''local m=workspace:FindFirstChild("{nombre}") or game.Players:GetPlayers()[1].Character
local a=workspace:GetServerTimeNow() local f=function(n) return string.format("%s=%.2f",n,math.max((m:GetAttribute(n) or 0)-a,0)) end
return string.format("%s vida=%.1f pos=%.1f,%.1f,%.1f furia=%.1f ps=%s ",m.Name,m.Humanoid.Health,m.HumanoidRootPart.Position.X,m.HumanoidRootPart.Position.Y,m.HumanoidRootPart.Position.Z,m:GetAttribute("Furia") or -1,tostring(m.Humanoid.PlatformStand))..f("AturdidoHasta").." "..f("DerribadoHasta").." "..f("IntocableHasta").." bloq="..tostring(m:GetAttribute("Bloqueando"))''',"Server").strip()
def junto(g,nombre,dist=5,atras=False):
    """Pone al jugador frente al muñeco (o a su espalda), mirándolo."""
    s="-1" if atras else "1"
    r=g.lua(f'''local m=workspace:FindFirstChild("{nombre}") if not m then return "0 0 0 0" end local r=m.HumanoidRootPart
local f=(r.CFrame.LookVector*Vector3.new(1,0,1)).Unit*{s} local p=r.Position+f*{dist}
return string.format("%.2f %.2f %.2f %.2f",p.X,p.Z,r.Position.X,r.Position.Z)''',"Client").split()
    g.poner(*[float(v) for v in r[-4:]]); time.sleep(.25)
P.junto=junto
def seguir(g,nombre,seg=2.5,cada=0.1):
    """Registra en el servidor la altura y distancia de un personaje."""
    g.lua(f'''_G.pista={{}} task.spawn(function() local m=workspace:FindFirstChild("{nombre}") or game.Players:GetPlayers()[1].Character local r=m.HumanoidRootPart local o=r.Position local t=os.clock()
while os.clock()-t<{seg} do table.insert(_G.pista,string.format("%.1f:h%.1f d%.1f%s",os.clock()-t,r.Position.Y,((r.Position-o)*Vector3.new(1,0,1)).Magnitude,m.Humanoid.PlatformStand and "*" or "")) task.wait({cada}) end end) return "ok"''',"Server")
def pista(g): return g.lua('return table.concat(_G.pista," ")',"Server").strip()
P.seguir=seguir; P.pista=pista
def apuntar(g,nombre):
    r=g.lua(f'''local m=workspace:FindFirstChild("{nombre}") local v=workspace.CurrentCamera:WorldToViewportPoint(m.HumanoidRootPart.Position) return string.format("%d %d",v.X,v.Y)''',"Client").split()
    x,y=int(r[-2]),int(r[-1])-58; g.raton(('m',x,y)); return x,y
P.apuntar=apuntar
import threading
def con_fotos(g,c,accion,fotos):
    """accion() y, en paralelo, fotos=[(nombre,segundos)] por otra conexión."""
    def f():
        t=time.time()
        for n,s in fotos:
            time.sleep(max(0,s-(time.time()-t))); c.call("screen_capture",img=n,capture_id=n,datamodel_type="Client")
    h=threading.Thread(target=f); h.start(); accion(); h.join()
