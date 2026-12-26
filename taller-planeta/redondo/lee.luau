local E=game:GetService("EncodingService") local T=workspace.Terrain
local b=E:DecompressBuffer(E:Base64Decode(buffer.fromstring("@@")),Enum.CompressionAlgorithm.Zstd)
local r8=buffer.readu8 local OC,FM,FO={},{},{} for i=0,64 do OC[i]=i/64 FM[i]=table.create(32,i) FO[i]=table.create(32,i/64) end
local p,n,len,t0=0,0,buffer.len(b),os.clock()
while p<len do
	local a=Vector3.new(buffer.readi16(b,p),buffer.readi16(b,p+2),buffer.readi16(b,p+4))*128 p+=6
	local c,q=p,p+3072 local C={}
	for k=0,2 do local A=table.create(32) local F=if k==0 then FM else FO
		for x=1,32 do local X=table.create(32)
			for y=1,32 do local u=r8(b,c) c+=1
				if u~=255 then X[y]=F[u]
				else local Z=table.create(32)
					if k==0 then for z=0,31 do Z[z+1]=r8(b,q+z) end else for z=0,31 do Z[z+1]=OC[r8(b,q+z)] end end
					q+=32 X[y]=Z end end
			A[x]=X end C[k]=A end
	T:WriteVoxelChannels(Region3.new(a,a+Vector3.one*128),4,{SolidMaterialIndex=C[0],SolidOccupancy=C[1],LiquidOccupancy=C[2]})
	p=q n+=1 if n%8==0 then task.wait() end end
return string.format("%d cubos en %.1f s, memoria %d MB",n,os.clock()-t0,game:GetService("Stats"):GetTotalMemoryUsageMb())
