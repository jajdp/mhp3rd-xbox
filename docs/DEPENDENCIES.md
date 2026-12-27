# Dependencies

*(Español: [DEPENDENCIES.es.md](DEPENDENCIES.es.md))*

## What the scripts bring, and in which version

`preparar.ps1` fetches each repository at that exact commit, and checks each file by its SHA-256. They are the versions the game was
played with on the console.

| | Version |
|---|---|
| [TeamGDB/Yakumo](https://github.com/TeamGDB/Yakumo) | `v0.6.0-alpha.4`, commit `692e9b2`. MIT. It carries PSPRecomp (MIT), Dear ImGui 1.92.9b (MIT), tiny-AES-c (public domain), stb_truetype 1.26, stb_image 2.30 and stb_image_write 1.16 (public domain or MIT), and xxHash 0.8.3 (BSD 2-Clause) |
| [SDL](https://github.com/libsdl-org/SDL), already built for the console | 3.4.8, from [XboxEmulationHub/uwp-dep](https://github.com/XboxEmulationHub/uwp-dep), commit `ae39aa0`. zlib |
| Dozen, which is `vulkan_dzn.dll`, from [Mesa](https://mesa3d.org) | 26.2.2, from [XboxEmulationHub/mesa-uwp](https://github.com/XboxEmulationHub/mesa-uwp/releases/tag/26.2.2). MIT |
| `dxil.dll`, from Microsoft's [DirectX Shader Compiler](https://github.com/microsoft/DirectXShaderCompiler) | 101.7.2308, from [worleydl/uwp-dep](https://github.com/worleydl/uwp-dep), commit `0ec87d2`. Under Microsoft's terms, which are [there too](https://github.com/worleydl/uwp-dep/blob/0ec87d2406b47743772e2787654275a6f6c0e284/lic/DXIL-LICENSE.txt) |
| [FFmpeg](https://ffmpeg.org) | 7.1.5, from its source, with three decoders: ATRAC3, ATRAC3plus and H.264. Built this way, its license is the LGPL 2.1 or later |
| [Noto Sans CJK JP](https://github.com/notofonts/noto-cjk) | `Sans2.004`. SIL Open Font License 1.1 |

These only build it, and do not go in the package:

| | Version |
|---|---|
| [Vulkan-Headers](https://github.com/KhronosGroup/Vulkan-Headers) | `vulkan-sdk-1.4.357.0`, commit `e3b1eec`. Apache 2.0 or MIT |
| [glslang](https://github.com/KhronosGroup/glslang), which compiles the shaders | 16.4.0, commit `168d452`. Several free licenses, listed in its `LICENSE.txt` |
| [GNU make](https://ftp.gnu.org/gnu/make/) | 4.4.1, from its source. GPL 3 or later |

⚠ **Yakumo has moved on**: it is already at 0.7.5. This recipe stays at 0.6.0-alpha.4 because the patch is made for that one, and
because that is the one that was on a console.

## What you put

| | |
|---|---|
| Visual Studio 2022 | With **Desktop development with C++** and **Universal Windows Platform tools**. From it come the compiler, CMake, Ninja, the console's libraries, and `makeappx` and `signtool` |
| Git | Any recent version. Its bash builds FFmpeg |
| Python | 3.8 or newer. Nothing is installed in it |
| PowerShell | The **5.1** that Windows ships. The commands carry `-ExecutionPolicy Bypass` because a Windows as it comes does not run scripts |
| Your own copy of the game | *Monster Hunter Portable 3rd HD Ver.*, `NPJB-40001`, as a PSP disc image. Yakumo checks it by its main program, `EBOOT.BIN`, which has to have this SHA-256: `79e25f3512d56e0f7bf5c48351d7d0d255269675ffc8811ac5599322bb66945e` |
| An Xbox | In **Developer Mode**, with a user signed in |
