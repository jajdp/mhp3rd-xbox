# Monster Hunter Portable 3rd HD en Xbox — el port UWP

Cómo coger [Yakumo](https://github.com/TeamGDB/Yakumo), la recompilación estática de *Monster Hunter Portable 3rd HD Ver.*, y hacerla
correr **en una Xbox Series X en modo desarrollador**, con tu propia copia del juego.

*(English: [README.md](README.md))* · **[¿Algo falla?](#algo-falla)**

No es un emulador. Yakumo traduce a C++ el código de PSP del juego, y aquí ese C++ se compila para la consola, con la música y las
películas.

**Para compilarlo e instalarlo: [docs/INSTALL.es.md](docs/INSTALL.es.md)**, de una carpeta vacía al juego en la consola.

## Hasta dónde se ha jugado

- **Con mando**, el 2026-09-28: la imagen, el movimiento del personaje y los efectos de sonido estaban bien. Ese mismo día un guion
  recorrió en la consola el principio del juego: el título, la creación del personaje, guardar, la aldea y sus termas.
- **La versión de ese día no tenía música ni películas. La siguiente sí**, y es la que se hace aquí. Las dos cosas se han visto y oído
  en la consola.
- **También se ha jugado una misión**, en la consola y con mando, y fue bien. Nadie ha confirmado lo que viene después.

Si llegas más lejos, [cuéntalo aquí](https://github.com/jajdp/mhp3rd-xbox/issues/1).

En las termas, que es lo más cargado que se ha medido, la consola mantiene los 30 fotogramas por segundo de la PSP, a toda velocidad.
Dibuja al doble de la resolución de la PSP, 960×544, y el menú deja subirla, cosa que allí no se ha probado.

## En qué consola se ha probado

**Una Xbox Series X**, en modo desarrollador. Es el único equipo del que habla lo que se afirma aquí.

**En una Series S no se ha probado nunca, ni una vez.** Es otra máquina: menos memoria para un juego y una GPU más floja. Puede que
funcione, que vaya más lento o que no arranque; aquí no se ha medido nada en ella. Si lo ejecutas en una Series S, lo que veas no es
lo que cuenta este README, y ninguna de sus cifras promete nada sobre esa consola.

## Lo que hay aquí

| | |
|---|---|
| `tools/` | Tres guiones que van de una carpeta vacía a un paquete firmado, con cada cosa en la versión exacta con la que se probó. Y los que usan por dentro, que traducen el código del juego, compilan FFmpeg, parten tu imagen de disco y dibujan las imágenes sencillas |
| `patches/` | Lo que cambia en Yakumo, en un solo parche |
| `src/` | La entrada para la consola, y una biblioteca pequeña que hace las veces del Vulkan que la consola no tiene |
| `package/` | El manifiesto, y los ajustes con los que empieza el juego |
| `docs/` | [El paso a paso](docs/INSTALL.es.md), [cómo funciona](docs/HOW-IT-WORKS.es.md), [las versiones exactas](docs/DEPENDENCIES.es.md) y [las imágenes del paquete](docs/ASSETS.es.md), en inglés y en español |

## Lo que **no** hay aquí

Ni imagen de disco, ni código del juego, ni como está en el disco ni traducido, ni programa compilado, ni paquete, ni imágenes, ni
certificado de firma, ni ninguna de las bibliotecas que van en el paquete: los guiones las traen de donde las publican sus autores.
Mira [`NOTICE.es.md`](NOTICE.es.md).

## Lo que necesitas antes

| | |
|---|---|
| Un PC | Con Windows 10 u 11, Git, Python 3 y Visual Studio 2022. [INSTALL.es.md](docs/INSTALL.es.md) dice qué partes |
| Tu propia copia del juego | *Monster Hunter Portable 3rd HD Ver.*, la japonesa de PlayStation 3. Lo que se usa es la imagen de disco de PSP que lleva dentro, `NPJB-40001`, como archivo `.iso` |
| Una Xbox | En modo desarrollador |

## Lo que hubo que resolver

Es lo que costó tiempo. Los guiones ya se ocupan de todo:

| | Síntoma | Arreglo |
|---|---|---|
| 1 | La consola no tiene Vulkan, y Yakumo no dibuja con otra cosa | Dozen, la parte de Mesa que hace Vulkan encima de Direct3D 12 |
| 2 | En un PC, una biblioteca del sistema lleva el programa hasta su controlador de Vulkan, y la consola tampoco tiene esa | En el paquete va un `vulkan-1.dll` propio, que le pasa a Dozen cada llamada |
| 3 | Dozen no arranca: `VK_ERROR_INITIALIZATION_FAILED` | Necesita `dxil.dll`, de Microsoft, que también va en el paquete |
| 4 | **La pantalla en negro, con el juego andando por detrás** | El formato de profundidad. La consola dice que `D32_SFLOAT` le vale, y luego le da 0 bytes. Ahora se prueba cada formato antes de elegirlo |
| 5 | No se puede cargar ninguna de las 355 piezas de código que el juego usa por turnos: `error 87` | Una app carga sus bibliotecas por su ruta dentro del paquete, y para averiguar esa ruta se usaba una llamada que la consola niega |
| 6 | No hay letra con la que escribir | La PSP lleva la suya, que no está en el disco, y en un PC se usa una de Windows. Aquí va en el paquete Noto Sans CJK |
| 7 | Ni música ni películas | Hace falta FFmpeg, y nadie lo publica compilado para la consola. Se compila aquí, con lo que ya traen Git y Visual Studio |
| 8 | El portal de la consola rechaza la imagen de disco, de 1,3 GB, con un error 500 | Va en partes de 150 MB, y el juego las junta la primera vez |

El detalle está en [HOW-IT-WORKS.es.md](docs/HOW-IT-WORKS.es.md), y [cómo se
comprobó](docs/HOW-IT-WORKS.es.md#cómo-se-ha-comprobado).

## ¿Algo falla?

**[Avísanos aquí](https://github.com/jajdp/mhp3rd-xbox/issues/new/choose)**, tanto si es el juego como si es un paso de la guía. El
formulario pide tu versión, dónde juegas, cómo se repite y **una prueba: el registro, una foto o un vídeo**. Sin ella solo podemos adivinar.

- **El registro**: `yakumo.log` y el de la vez anterior, `yakumo-previous.log`. En el portal de la consola, con el juego cerrado, están en
  **File explorer** → **LocalAppData** → la carpeta que empieza por `MonsterHunterPortable3rd` → `LocalState`, y se bajan con el icono de
  la columna **Save**.
- **Una foto o un vídeo**: con el móvil vale. El portal también hace fotos, en **Media capture** → **Capture Screenshot**.
- **Tu partida**, si puedes, dentro de un `.zip`: los archivos de `LocalState\ms0\PSP\SAVEDATA\ULJM05800`. Nos ahorra jugar hasta ahí.

Si te va bien, también hay un formulario para decirlo: es lo que menos sabemos.

## Créditos y licencia

**Casi nada de lo que hace que esto funcione es nuestro.** Este repositorio es una receta que junta el trabajo de otros; sin
cualquiera de estas piezas no habría port.

| Qué hace | Quién lo hizo | Licencia |
|---|---|---|
| **[Yakumo](https://github.com/TeamGDB/Yakumo)** — la recompilación de *Monster Hunter Portable 3rd HD Ver.*, y todo lo que hace por debajo el trabajo de la PSP | **TeamGDB**: **MHunterG**, **mojitosunrise** y los colaboradores de Yakumo | MIT |
| **[PSPRecomp](https://github.com/jessicanataliagta/PSPRecomp)** — sobre lo que está hecho Yakumo: traduce el código de la PSP | los colaboradores de **PSPRecomp** | MIT |
| **[Dear ImGui](https://github.com/ocornut/imgui)** — los menús de Yakumo | **Omar Cornut** | MIT |
| **[tiny-AES-c](https://github.com/kokke/tiny-AES-c)**, **[stb](https://github.com/nothings/stb)** y **[xxHash](https://github.com/Cyan4973/xxHash)** — dentro de Yakumo: el cifrado de las partidas, las letras y las imágenes, y los paquetes de texturas | **kokke**; **Sean Barrett**; **Yann Collet** | dominio público; dominio público o MIT; BSD de 2 cláusulas |
| **[SDL](https://github.com/libsdl-org/SDL)** — ventana, mando y sonido en la consola | **Sam Lantinga** y los colaboradores de SDL; compilada para la consola por **[SternXD](https://github.com/SternXD)**, en [uwp-dep](https://github.com/XboxEmulationHub/uwp-dep) | zlib |
| **[Mesa](https://mesa3d.org)** — Dozen, el Vulkan de la consola | los colaboradores de **Mesa**; para UWP, **[aerisarn](https://github.com/aerisarn/mesa-uwp)**, y compilada por **SternXD**, en [mesa-uwp](https://github.com/XboxEmulationHub/mesa-uwp) | MIT |
| **`dxil.dll`**, del [DirectX Shader Compiler](https://github.com/microsoft/DirectXShaderCompiler) — Dozen la necesita para arrancar | **Microsoft**; sale del [uwp-dep de Daniel Worley](https://github.com/worleydl/uwp-dep) | las condiciones de Microsoft |
| **[FFmpeg](https://ffmpeg.org)** — lee la música y las películas | los colaboradores de **FFmpeg** | LGPL 2.1 o posterior, tal como se compila aquí |
| **[Noto Sans CJK JP](https://github.com/notofonts/noto-cjk)** — la letra del juego | **Adobe** y **Google** | SIL Open Font License 1.1 |

**La entrada para la consola, la biblioteca que hace las veces de Vulkan, los guiones y esta documentación** son de
**Recompilaciones**, con [licencia MIT](LICENSE).

TeamGDB no tiene nada que ver con este port, y no le da soporte. Si algo falla aquí, cuéntalo
[aquí](#algo-falla), y no a ellos.

*Monster Hunter Portable 3rd HD Ver.* es © Capcom. Este proyecto no tiene relación con Capcom, con Sony, con Microsoft ni con los
autores de los proyectos de arriba, y no distribuye nada que les pertenezca: mira [`NOTICE.es.md`](NOTICE.es.md). Los titulares de
derechos pueden escribir a **jajdpmail@gmail.com**.
