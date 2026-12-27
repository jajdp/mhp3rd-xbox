"""Deja tu disco en partes, para subirlo a la consola. Solo hace falta Python.

    disco.py <disco.iso> <carpeta>

En la carpeta deja disc.iso.001, disc.iso.002... y disc.iso.partes, que dice cuántas son y cuánto suman. El juego las junta la
primera vez que las encuentra. Van partidas porque el portal de la consola rechaza un archivo tan grande con un error 500. Tu
disco solo se lee."""
import os
import sys

PARTE = 150 * 1024 * 1024


def main():
    disco, carpeta = sys.argv[1:3]
    os.makedirs(carpeta, exist_ok=True)
    total = os.path.getsize(disco)
    partes = (total + PARTE - 1) // PARTE
    with open(disco, "rb") as f:
        for n in range(1, partes + 1):
            destino = os.path.join(carpeta, f"disc.iso.{n:03d}")
            with open(destino + ".tmp", "wb") as g:
                g.write(f.read(PARTE))
            os.replace(destino + ".tmp", destino)
            print(f"{destino}: {os.path.getsize(destino):,} bytes")
    n = partes + 1
    while os.path.isfile(os.path.join(carpeta, f"disc.iso.{n:03d}")):      # quedó de otro disco, más grande
        os.remove(os.path.join(carpeta, f"disc.iso.{n:03d}"))
        n += 1
    with open(os.path.join(carpeta, "disc.iso.partes"), "w", encoding="ascii", newline="\n") as g:
        g.write(f"{partes} {total}\n")
    print(f"{total:,} bytes en {partes} partes")


main()
