import numpy as np
H=np.load("planeta/celdas.npz")["H"]
def alt(x,z): a=int(round((z+2560)/4)); b=int(round((x+2560)/4)); return float(H[max(0,min(a,1280)),max(0,min(b,1280))])
def camara(lua,l,an,al,le):
    an=np.radians(an); x=l["x"]+np.sin(an)*l["r"]*le; z=l["z"]-np.cos(an)*l["r"]*le; return [float(x),max(alt(x,z),0)+al,float(z)],[l["x"],max(alt(l["x"],l["z"]),0)+4,l["z"]]
