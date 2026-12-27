"""Traduce a C++ el código del juego, con las herramientas de Yakumo. Solo hace falta Python.

    codigo.py <yakumo> <carpeta de psp_recomp> <EBOOT.ELF> <disco.iso> <carpeta de trabajo>

El código está en dos sitios: el programa principal, que es EBOOT.ELF, y 355 piezas que el juego carga por turnos y que van dentro
de su DATA.BIN. En la carpeta de trabajo deja overlays.txt, con la lista de piezas que hay que compilar después. Se puede
repetir: lo que no cambia se queda con su fecha, y no se vuelve a compilar."""
import glob
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor


def orden(*partes):
    r = subprocess.run(partes, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, encoding="utf-8", errors="replace")
    if r.returncode:
        raise SystemExit(f"error: ha fallado {' '.join(partes)}\n{r.stdout}")
    return r.stdout


def main():
    yakumo, traductor, principal, disco, trabajo = sys.argv[1:6]
    perfil = os.path.join(yakumo, "profiles", "mhp3rd")
    print(orden(os.path.join(traductor, "psp_recomp"), principal, "--auto", os.path.join(perfil, "generated")), flush=True)

    imagenes = os.path.join(trabajo, "overlays")
    orden(sys.executable, os.path.join(perfil, "tools", "databin.py"), disco, "extract-overlays", imagenes)

    def una(imagen):                                  # se llama overlay_<dirección>_<nombre>.bin
        direccion = "0x" + os.path.basename(imagen).split("_")[1]
        dicho = orden(sys.executable, os.path.join(perfil, "tools", "add_overlay.py"), "--no-build", traductor, imagen, direccion)
        return next(x.split()[1] for x in dicho.splitlines() if x.startswith("target: "))

    with ThreadPoolExecutor(os.cpu_count()) as varios:
        piezas = list(varios.map(una, sorted(glob.glob(os.path.join(imagenes, "overlay_*.bin")))))
    if not piezas:
        raise SystemExit("error: en ese disco no hay ninguna pieza de código.")
    with open(os.path.join(trabajo, "overlays.txt"), "w", encoding="ascii", newline="\n") as f:
        f.write("".join(pieza + "\n" for pieza in piezas))
    print(f"{len(piezas)} piezas de código")


main()
