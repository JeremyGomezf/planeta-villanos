"""Materiales para la bola: el suelo puede mirar a cualquier lado, así que los que cambian según la cara pasan a otra base."""
import materiales as m
BASE=dict(m.BASE); BASE.update({m.PASTO:"Mud",m.PASTO_SECO:"Mud",m.BREZO:"Mud",m.PASTO_VIVO:"Mud",m.PASTO_GRIS:"Mud",m.PASTO_FRIO:"Mud",m.HOJAS:"Ground",m.OTONO:"Ground",m.MUSGO:"Ground",m.ASFALTO:"Slate",m.ASFALTO_VIEJO:"Slate",m.PAVIMENTO:"Slate",m.PIEDRA_PULIDA:"Slate",m.GLACIAR:"Ice",m.LADRILLO:"Cobblestone",m.TABLAS:"Slate",m.CONCRETO:"Limestone",m.CONCRETO_SUCIO:"Limestone"})   # ladrillo, tablas y concreto hacen escalones si no miran derecho a un eje
COLOR=dict(m.COLOR)
def codigo():
    return "local T=workspace.Terrain "+" ".join('T:SetMaterialSlot(%d,Enum.Material.%s,"",Color3.fromRGB(%d,%d,%d))'%(k,BASE[k],*COLOR[k]) for k in range(2,55))+' T.WaterColor=Color3.fromRGB(22,74,86) T.WaterReflectance=.7 T.WaterTransparency=.45 T.WaterWaveSize=.12 T.WaterWaveSpeed=8 return "53 materiales"'
