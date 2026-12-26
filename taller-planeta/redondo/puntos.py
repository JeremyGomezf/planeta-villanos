"""Pone al jugador en cada punto de aparición y mira que quede de pie: puntos.py [desde hasta]. Solo muestra los malos. Unos 2 s por punto."""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
CUALES=range(int(sys.argv[1]),int(sys.argv[2])+1) if len(sys.argv)>2 else range(1,117)
r,g=juega(); t=time.time()
ORD='local L={} for _,o in workspace:GetDescendants() do if o:IsA("SpawnLocation") then table.insert(L,o) end end table.sort(L,function(x,y) local a,b=x.Position,y.Position return a.X+a.Z*.001<b.X+b.Z*.001 end) '
for k in CUALES:
    s=g.sv(ORD+f'''local P=require(game.ReplicatedStorage.Compartido.Planeta) local E=require(game.ReplicatedStorage.Compartido.Esfera) local J=game.Players:GetPlayers()[1] local m=L[{k}] local a=E.Arriba(m.Position) local ok,e=pcall(J.RequestStreamAroundAsync,J,m.Position,6) local q=RaycastParams.new() q.IgnoreWater=true q.FilterDescendantsInstances=game:GetService("CollectionService"):GetTagged("Combatiente") local f=workspace:Raycast(m.Position+a*3,a*-60,q) local u=workspace:Raycast(m.Position+a*1,a*200,q)
 J.Character:PivotTo(E.Marco(m.Position+a*4,m.CFrame.LookVector)) _G.pm=m return string.format("%d %s alt %.1f suelo a %s (%s) techo %s tam %s",{k},P.En(m.Position).Nombre,E.Altura(m.Position),f and string.format("%.1f",f.Distance-3) or "NADA",f and f.Instance.Name.."/"..f.Material.Name or "",u and string.format("%.0f %s",u.Distance,u.Instance.Name) or "libre",tostring(m.Size))''',25)
    L=[]
    for w in (.3,.6,.9):
        time.sleep(w if not L else .3); L.append(g.cl(YO+'local E=require(game.ReplicatedStorage.Compartido.Esfera) return string.format("%.1f %s%s v%.0f",E.Altura(r.Position),h:GetState().Name,game.Players.LocalPlayer.GameplayPaused and " EN PAUSA" or "",r.AssemblyLinearVelocity.Magnitude)',8))
    mal=not ("Running" in L[-1])
    try: d=float(L[-1].split()[0])-float(s.split(" alt ")[1].split()[0]); mal|=abs(d-3.3)>1
    except Exception: mal=True
    if mal: print(("OJO " if mal else "    ")+s,"|"," -> ".join(L),flush=True)
print("mirados",len(CUALES),round(time.time()-t,1),"s"); r.cerrar()
