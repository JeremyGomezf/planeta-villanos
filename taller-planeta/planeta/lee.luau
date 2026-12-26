local E=game:GetService("EncodingService") local T=workspace.Terrain
local b=E:DecompressBuffer(E:Base64Decode(buffer.fromstring("@@")),Enum.CompressionAlgorithm.Zstd)
local r8=buffer.readu8 local OC,FM,FO={},{},{} for i=0,64 do OC[i]=i/64 FO[i]=table.create(64,i/64) FM[i]=table.create(64,i) end
local p,n,len,t0=0,0,buffer.len(b),os.clock()
while p<len do
	local bx,bz,y0,ny=buffer.readi16(b,p),buffer.readi16(b,p+2),buffer.readi16(b,p+4),buffer.readu16(b,p+6) p+=8
	local filas=32*ny local pm,po=p,p+filas local q=p+2*filas
	local nu=0 for i=0,filas-1 do if r8(b,pm+i)==255 then nu+=1 end end
	local qm,qo=q,q+nu*64 local M,S,L=table.create(32),table.create(32),table.create(32) local i=0
	for x=1,32 do local m,s,l=table.create(ny),table.create(ny),table.create(ny)
		for y=1,ny do local c=r8(b,pm+i)
			if c~=255 then local o=r8(b,po+i) m[y]=FM[c] s[y]=FO[o%128] l[y]=if o>=128 then FO[64] else FO[0]
			else local mm,ss,ll=table.create(64),table.create(64),table.create(64)
				for k=0,63 do mm[k+1]=r8(b,qm+k) local o=r8(b,qo+k) if o>=128 then ll[k+1]=1 ss[k+1]=OC[o-128] else ll[k+1]=0 ss[k+1]=OC[o] end end
				qm+=64 qo+=64 m[y],s[y],l[y]=mm,ss,ll end
			i+=1 end
		M[x],S[x],L[x]=m,s,l end
	local a=Vector3.new(-2560+bx*4,y0,-2560+bz*4)
	T:WriteVoxelChannels(Region3.new(a,a+Vector3.new(128,ny*4,256)),4,{SolidMaterialIndex=M,SolidOccupancy=S,LiquidOccupancy=L})
	p=q+nu*128 n+=1 if n%4==0 then task.wait() end end
return string.format("%d bloques en %.1f s, memoria %d MB",n,os.clock()-t0,game:GetService("Stats"):GetTotalMemoryUsageMb())
