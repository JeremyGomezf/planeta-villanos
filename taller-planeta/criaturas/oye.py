"""Mide sonidos de la biblioteca de Roblox antes de usarlos: cuánto duran, dónde suenan más fuerte y a qué volumen. Uso: oye.py número …"""
import sys,os; os.environ["SIGUE"]="1"; sys.path[:0]=["redondo","ensayo","planeta","."]
from ayuda import *
r,g=juega(); ids=sys.argv[1:]
print(g.cl('''local ids={'''+",".join(ids)+'''} local S={} for _,i in ids do local s=Instance.new("Sound") s.SoundId="rbxassetid://"..i s.Volume=.5 s.Parent=game:GetService("SoundService") S[#S+1]=s end
game:GetService("ContentProvider"):PreloadAsync(S)
local o={} local n=0 for k,s in S do task.spawn(function() local t0=os.clock() while not s.IsLoaded and os.clock()-t0<8 do task.wait() end local m={} local pico,cuando=0,0 s:Play() repeat task.wait() until s.IsPlaying or os.clock()-t0>9 local a=os.clock() while os.clock()-a<math.min(s.TimeLength+.1,3) do local l=s.PlaybackLoudness m[#m+1]={s.TimePosition,l} if l>pico then pico,cuando=l,s.TimePosition end task.wait() end local ini for _,x in m do if x[2]>pico*.25 then ini=x[1] break end end local fin=0 for _,x in m do if x[2]>pico*.15 then fin=x[1] end end o[k]=string.format("%d largo %.2f empieza %.2f pico %d en %.2f acaba %.2f",ids[k],s.TimeLength,ini or -1,pico,cuando,fin) n+=1 s:Destroy() end) end
local t=os.clock() while n<#ids and os.clock()-t<16 do task.wait(.1) end local L={} for k=1,#ids do L[#L+1]=o[k] or (ids[k].." sin respuesta") end return table.concat(L,"\\n")''',30)); r.cerrar()
