"""Cuadros por segundo en cada tierra que se le diga: rinde.py "Ciudad Doble" "Dos Pisos"…"""
import sys; sys.path.insert(0,"redondo"); from ayuda import *
M='''local S=game:GetService("Stats") local R=game:GetService("RunService") local n,t,c,gp,h,mx=0,0,0,0,0,0 local t0=os.clock() while os.clock()-t0<2.5 do local dt=R.RenderStepped:Wait() n+=1 t+=dt mx=math.max(mx,dt) c+=S.RenderCPUFrameTime gp+=S.RenderGPUFrameTime h+=S.HeartbeatTimeMs end return string.format("%.1f fps (peor cuadro %.0f ms), CPU %.1f GPU %.1f ms, latido %.2f, dibujos %d, triangulos %dk, memoria %d MB",n/t,mx*1000,c/n*1000,gp/n*1000,h/n,S.SceneDrawcallCount,S.SceneTriangleCount//1000,S:GetTotalMemoryUsageMb())'''
if __name__=="__main__":
    r,g=juega()
    for n in sys.argv[1:] or ["Ciudad Doble"]: print(ir(g,n,espera=9),"|",g.cl(M))
    r.cerrar()
