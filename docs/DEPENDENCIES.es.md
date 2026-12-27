# Dependencias

*(English: [DEPENDENCIES.md](DEPENDENCIES.md))*

## Lo que traen los guiones, y en qué versión

`preparar.ps1` baja cada repositorio en ese commit exacto, y comprueba cada archivo por su SHA-256. Son las versiones con las que se
jugó en la consola.

| | Versión |
|---|---|
| [TeamGDB/Yakumo](https://github.com/TeamGDB/Yakumo) | `v0.6.0-alpha.4`, commit `692e9b2`. MIT. Lleva dentro PSPRecomp (MIT), Dear ImGui 1.92.9b (MIT), tiny-AES-c (dominio público), stb_truetype 1.26, stb_image 2.30 y stb_image_write 1.16 (dominio público o MIT), y xxHash 0.8.3 (BSD de 2 cláusulas) |
| [SDL](https://github.com/libsdl-org/SDL), ya compilada para la consola | 3.4.8, de [XboxEmulationHub/uwp-dep](https://github.com/XboxEmulationHub/uwp-dep), commit `ae39aa0`. zlib |
| Dozen, que es `vulkan_dzn.dll`, de [Mesa](https://mesa3d.org) | 26.2.2, de [XboxEmulationHub/mesa-uwp](https://github.com/XboxEmulationHub/mesa-uwp/releases/tag/26.2.2). MIT |
| `dxil.dll`, del [DirectX Shader Compiler](https://github.com/microsoft/DirectXShaderCompiler) de Microsoft | 101.7.2308, de [worleydl/uwp-dep](https://github.com/worleydl/uwp-dep), commit `0ec87d2`. Con las condiciones de Microsoft, que [también están allí](https://github.com/worleydl/uwp-dep/blob/0ec87d2406b47743772e2787654275a6f6c0e284/lic/DXIL-LICENSE.txt) |
| [FFmpeg](https://ffmpeg.org) | 7.1.5, de su código, con tres decodificadores: ATRAC3, ATRAC3plus y H.264. Compilado así, su licencia es la LGPL 2.1 o posterior |
| [Noto Sans CJK JP](https://github.com/notofonts/noto-cjk) | `Sans2.004`. SIL Open Font License 1.1 |

Estos solo sirven para compilar, y no van en el paquete:

| | Versión |
|---|---|
| [Vulkan-Headers](https://github.com/KhronosGroup/Vulkan-Headers) | `vulkan-sdk-1.4.357.0`, commit `e3b1eec`. Apache 2.0 o MIT |
| [glslang](https://github.com/KhronosGroup/glslang), que compila los sombreadores | 16.4.0, commit `168d452`. Varias licencias libres, enumeradas en su `LICENSE.txt` |
| [GNU make](https://ftp.gnu.org/gnu/make/) | 4.4.1, de su código. GPL 3 o posterior |

⚠ **Yakumo ha seguido adelante**: ya va por la 0.7.5. Esta receta se queda en la 0.6.0-alpha.4 porque el parche está hecho para esa, y
porque esa es la que estuvo en una consola.

## Lo que pones tú

| | |
|---|---|
| Visual Studio 2022 | Con **Desktop development with C++** y **Universal Windows Platform tools**. De ahí salen el compilador, CMake, Ninja, las bibliotecas de la consola, y `makeappx` y `signtool` |
| Git | Cualquier versión reciente. Su bash compila FFmpeg |
| Python | 3.8 o más nuevo. No se instala nada en él |
| PowerShell | La **5.1** que trae Windows. Las órdenes llevan `-ExecutionPolicy Bypass` porque un Windows recién puesto no ejecuta guiones |
| Tu propia copia del juego | *Monster Hunter Portable 3rd HD Ver.*, `NPJB-40001`, como imagen de disco de PSP. Yakumo la comprueba por su programa principal, `EBOOT.BIN`, que tiene que tener este SHA-256: `79e25f3512d56e0f7bf5c48351d7d0d255269675ffc8811ac5599322bb66945e` |
| Una Xbox | En **modo desarrollador**, con un perfil iniciado |
