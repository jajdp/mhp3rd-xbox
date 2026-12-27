# tools/

*(Español: [README.es.md](README.es.md))*

Run them in this order, as [`../docs/INSTALL.md`](../docs/INSTALL.md) says:

| | |
|---|---|
| `preparar.ps1` | Downloads Yakumo, what goes in the package and what it is built with, and applies the patch |
| `compilar.ps1 -Disco <your disc image>` | Takes the game's code from your image and builds it, and leaves the image in parts. The first time it is long; after that, it only builds what has changed |
| `empaquetar.ps1 -Version 1.0.0.0` | Packages it and signs it with your certificate |

These are the ones they use, and they are not run on their own:

| | |
|---|---|
| `comun.ps1` | What the other three share |
| `codigo.py` | Translates the game's code to C++, with Yakumo's tools |
| `disco.py` | Splits your disc image. Yakumo has checked it by then |
| `ffmpeg.sh` | Builds FFmpeg for the console, with the bash that comes with Git |
| `mosaicos.py` | Draws the images that are missing from the package |

There is no path to edit: everything goes in the folder that contains this repository. Each step leaves everything it says in
`registros\`, next to it. Their messages are in Spanish, and [INSTALL.md](../docs/INSTALL.md#when-it-goes-wrong) explains the ones
that ask you for something.

`-Version` has to go up with every package. The console will not replace an installed package with another one carrying the same
version, and the failure looks like the new build is broken.
