from rc1 import *
for _m in ("rc2","rc2b","rc3","rc4","rc5"):
    try: exec("from "+_m+" import *")
    except ModuleNotFoundError: pass
