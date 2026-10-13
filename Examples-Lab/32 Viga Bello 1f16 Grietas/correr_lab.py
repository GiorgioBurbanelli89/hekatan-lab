# -*- coding: utf-8 -*-
"""Corre viga_bello_1f16.m en Hekatan Lab (la ventana, por el canal --ctl) y saca fotogramas de la animación.

Abre una instancia NUEVA de Lab (no toca la que esté abierta), pega la hoja con `settext`, y mientras el
cálculo avanza toma capturas de la ventana cada `cada` segundos (PIL.ImageGrab sobre el rectángulo de la
ventana). Al terminar guarda el texto del reporte (lab_reporte.txt) y la captura final (lab_final.png).

Uso:  python correr_lab.py ["C:/Program Files/Hekatan Lab/HekatanLab.exe"] [cada_s]
"""
import json, os, subprocess, sys, tempfile, threading, time, shutil, ctypes
from ctypes import wintypes
from PIL import ImageGrab

AQUI = os.path.dirname(os.path.abspath(__file__))
EXE = sys.argv[1] if len(sys.argv) > 1 else r"C:\Program Files\Hekatan Lab\HekatanLab.exe"
CADA = float(sys.argv[2]) if len(sys.argv) > 2 else 6.0
HOJA = sys.argv[3] if len(sys.argv) > 3 else os.path.join(AQUI, "viga_bello_1f16.m")
FOTOS = os.path.join(AQUI, "fotogramas_lab"); os.makedirs(FOTOS, exist_ok=True)

user32 = ctypes.windll.user32
def rect_de_pid(pid):
    """Rectángulo de la ventana visible más grande del proceso pid."""
    res = []
    @ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)
    def cb(hwnd, _):
        p = wintypes.DWORD(); user32.GetWindowThreadProcessId(hwnd, ctypes.byref(p))
        if p.value == pid and user32.IsWindowVisible(hwnd):
            r = wintypes.RECT(); user32.GetWindowRect(hwnd, ctypes.byref(r))
            res.append(((r.right-r.left)*(r.bottom-r.top), (r.left, r.top, r.right, r.bottom), hwnd))
        return True
    user32.EnumWindows(cb, 0)
    return max(res)[1:] if res else (None, None)

d = tempfile.mkdtemp(prefix="hklab-ctl-viga-")
proc = subprocess.Popen([EXE, "--theme", "dark", "--ctl", d])
for _ in range(400):
    if os.path.exists(os.path.join(d, "ready.txt")): break
    time.sleep(0.1)
else:
    raise SystemExit("Lab no llegó a estar listo")
time.sleep(1.5)
n = [0]
def cmd(timeout=3600, **kw):
    n[0] += 1; cid = "%04d" % n[0]
    tmp = os.path.join(d, "tmp-" + cid)
    with open(tmp, "w", encoding="utf-8") as f: json.dump(kw, f)
    os.rename(tmp, os.path.join(d, "cmd-%s.json" % cid))
    rp = os.path.join(d, "resp-%s.json" % cid); t0 = time.time()
    while time.time() - t0 < timeout:
        if os.path.exists(rp):
            time.sleep(0.05)
            with open(rp, encoding="utf-8") as f: return json.load(f)
        time.sleep(0.1)
    raise RuntimeError("sin respuesta a %s" % kw.get("op"))

rect, hwnd = rect_de_pid(proc.pid)
if hwnd: user32.ShowWindow(hwnd, 3); user32.SetForegroundWindow(hwnd); time.sleep(1.0)   # maximizada y delante
texto = open(HOJA, encoding="utf-8").read()
listo = threading.Event(); t_ini = time.time()
def fotografiar():
    k = 0
    while not listo.is_set():
        r, _ = rect_de_pid(proc.pid)
        if r:
            try: ImageGrab.grab(bbox=r, all_screens=True).save(os.path.join(FOTOS, "f%03d_%04ds.png" % (k, int(time.time()-t_ini))))
            except Exception: pass
        k += 1; listo.wait(CADA)
hilo = threading.Thread(target=fotografiar, daemon=True); hilo.start()
r = cmd(op="settext", text=texto)
# settext espera como mucho 120 s: si el cálculo sigue, esperar con «temaestado» hasta que deje de calcular
while True:
    s = cmd(op="temaestado")
    if not s.get("parsing"): break
    time.sleep(2)
t_tot = time.time() - t_ini
time.sleep(1.5); listo.set(); hilo.join()
out = cmd(op="getoutput").get("output", "")
open(os.path.join(AQUI, "lab_reporte.txt"), "w", encoding="utf-8").write(out)
rr, _ = rect_de_pid(proc.pid)
if rr: ImageGrab.grab(bbox=rr, all_screens=True).save(os.path.join(AQUI, "lab_final.png"))
print("Lab terminó en %.1f s (reloj de pared). Fotogramas: %d" % (t_tot, len(os.listdir(FOTOS))))
sys.stdout.reconfigure(encoding="utf-8"); print(out[-1500:])
try: cmd(timeout=20, op="quit")
except Exception: proc.kill()
shutil.rmtree(d, ignore_errors=True)
