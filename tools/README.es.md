# tools/

*(English: [README.md](README.md))*

Se ejecutan en este orden, como dice [`../docs/INSTALL.es.md`](../docs/INSTALL.es.md):

| | |
|---|---|
| `preparar.ps1` | Baja Yakumo, lo que va en el paquete y aquello con lo que se compila, y aplica el parche |
| `compilar.ps1 -Disco <tu imagen de disco>` | Saca de tu imagen el código del juego y lo compila, y deja la imagen en partes. La primera vez es largo; después solo compila lo que haya cambiado |
| `empaquetar.ps1 -Version 1.0.0.0` | Lo empaqueta y lo firma con tu certificado |

Estos son los que usan ellos, y no se ejecutan solos:

| | |
|---|---|
| `comun.ps1` | Lo que comparten los otros tres |
| `codigo.py` | Traduce a C++ el código del juego, con las herramientas de Yakumo |
| `disco.py` | Parte tu imagen de disco. Para entonces Yakumo ya la ha comprobado |
| `ffmpeg.sh` | Compila FFmpeg para la consola, con el bash que viene con Git |
| `mosaicos.py` | Dibuja las imágenes que falten en el paquete |

No hay ninguna ruta que editar: todo va en la carpeta que contiene a este repositorio. Cada paso deja todo lo que dice en
`registros\`, al lado. Lo que significan los mensajes que te piden algo está en
[INSTALL.es.md](../docs/INSTALL.es.md#cuando-algo-sale-mal).

`-Version` tiene que subir en cada paquete. La consola no cambia un paquete instalado por otro que lleve la misma versión, y el
fallo parece que la compilación nueva está rota.
