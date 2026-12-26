"""Ayudas para probar jugando."""
import time
from studio import Studio
class Juego(Studio):
    def iniciar(self):
        print(self.call("start_stop_play",is_start=True)[:200])
        for _ in range(30):
            time.sleep(1)
            if "Client" in self.call("get_studio_state"): break
        for _ in range(20):
            r=self.lua('local p=game:GetService("Players").LocalPlayer return tostring(p and p.Character and p.Character:GetAttribute("Equipo"))',"Client")
            if "Jugador" in r: break
            time.sleep(1)
        print("listo",r.strip()[:80])
    def parar(self):
        print(self.call("start_stop_play",is_start=False)[:120])
    def consola(self,n=3000):
        return self.call("get_console_output")[-n:]
    def teclas(self,*acc):
        """acc: ('d','W') baja, ('u','W') suelta, ('p','Q') pulsa, ('w',ms) espera"""
        L=[]
        for a in acc:
            if a[0]=='w': L.append({"action":"wait","wait_time_ms":a[1]})
            else: L.append({"action":{"d":"keyDown","u":"keyUp","p":"keyPress"}[a[0]],"key_code":a[1]})
        return self.call("user_keyboard_input",actions=L,datamodel_type="Client")
    def raton(self,*acc):
        L=[]
        for a in acc:
            if a[0]=='w': L.append({"action":"wait","wait_time_ms":a[1]})
            elif a[0]=='m': L.append({"action":"moveTo","x":a[1],"y":a[2]})
            else: L.append({"action":{"d":"mouseButtonDown","u":"mouseButtonUp","c":"mouseButtonClick"}[a[0]],"mouse_button":"left"})
        return self.call("user_mouse_input",actions=L,datamodel_type="Client")
