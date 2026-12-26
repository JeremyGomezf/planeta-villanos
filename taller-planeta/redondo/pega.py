"""Lleva los modelos del mapa plano a la esfera y los deja a la misma distancia del suelo que tenían. Lo usa aplica.py."""
AJUSTA='''local A=%s local n,g=0,0
local function baja(x,d) local up=(if x:IsA("Model") then x:GetPivot().Position else x.Position).Unit if x:IsA("Model") then x:PivotTo(x:GetPivot()+up*d) else x.CFrame+=up*d end n+=1 end
for nombre,q in A do local l=if nombre=="Mapa" then workspace.Mapa else workspace.Planeta:FindFirstChild(nombre) local L={}
 if nombre=="Mapa" then for _,c in l:GetChildren() do if c:IsA("Folder") then for _,e in c:GetChildren() do table.insert(L,e) end end end else for _,c in l:GetChildren() do if c.Name=="Edificios" then for _,e in c:GetChildren() do table.insert(L,e) end else table.insert(L,c) end end end
 if nombre~="Mapa" and l:FindFirstChild("Edificios") and not l:GetAttribute("Hundidos") then for _,e in l.Edificios:GetChildren() do local _,s=e:GetBoundingBox() baja(e,-.5*(s.X^2+s.Z^2)/4/3120) end l:SetAttribute("Hundidos",true) end
 for i,d in q do if L[i] then baja(L[i],d) end end end return n.." asentados"'''
def lee(t): return {l.split(":")[0]:l.split(":")[1].split(",") for l in t.strip().split("\n")}
def mide(g,lua,redondo):
    """A qué distancia tiene el suelo cada modelo: por tierra, en orden. x si no hay suelo debajo."""
    return lee(lua(g,open("redondo/altura.luau",encoding="utf-8").read().replace("@R","true" if redondo else "false"),"Edit",60))
def pega(g,lua,a,mueve):
    """a: las distancias antes de cambiar el terreno. mueve: si aún están en el mapa plano."""
    if mueve: print(lua(g,open("redondo/mueve_listo.luau",encoding="utf-8").read(),"Edit",60))
    for vuelta in range(2):
        b=mide(g,lua,True); D={}; ds=[]; raro=[]
        for k in a:
            if len(a[k])!=len(b.get(k,[])): print("NO COINCIDE",k,len(a[k]),len(b.get(k,[]))); continue
            for i,(p,q) in enumerate(zip(a[k],b[k])):
                if "x" in (p,q):
                    if p!=q: raro.append((k,i,p,q)); D.setdefault(k,{})[i+1]="M"
                    continue
                d=float(q)-float(p); ds.append(abs(d))   # positivo: el suelo quedó más alto respecto al modelo
                if .04<abs(d)<8: D.setdefault(k,{})[i+1]=round(d,2)
                elif abs(d)>=8: raro.append((k,i,float(p),float(q))); D.setdefault(k,{})[i+1]="M"
        ds.sort(); print("vuelta",vuelta,"modelos",len(ds),"diferencia mediana %.2f p90 %.2f p99 %.2f"%(ds[len(ds)//2],ds[int(len(ds)*.9)],ds[int(len(ds)*.99)]),"| para mirar a mano (tierra, número, antes, ahora):",len(raro),raro[:12])
        if vuelta==0 and D:
            med=ds[len(ds)//2]; D={k:{i:(med if d=="M" else d) for i,d in v.items()} for k,v in D.items()}   # en los riscos, el ajuste de todos
            s="{"+",".join('["%s"]={%s}'%(k,",".join("[%d]=%g"%q for q in v.items())) for k,v in D.items())+"}"; print(lua(g,AJUSTA%s,"Edit",60))
