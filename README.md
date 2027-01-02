# Monster Hunter Portable 3rd HD on Xbox — the UWP port

How to take [Yakumo](https://github.com/TeamGDB/Yakumo), the static recompilation of *Monster Hunter Portable 3rd HD Ver.*, and run
it **on an Xbox Series X in Developer Mode**, from your own copy of the game.

*(Español: [README.es.md](README.es.md))* · **[Something fails?](#something-fails)**

It is not an emulator. Yakumo translates the game's PSP code to C++, and here that C++ is compiled for the console, with the music
and the films.

**To build it and install it: [docs/INSTALL.md](docs/INSTALL.md)**, from an empty folder to the game on the console.

## How far it has been played

- **With a controller**, on 2026-09-28: the picture, the character's movement and the sound effects were right. That same day a
  script went through the start of the game on the console: the title, making the character, saving, the village and its hot springs.
- **The version of that day had no music or films. The next one has them**, and it is the one made here. Both have been seen and
  heard on the console.
- **One quest has been played too**, on the console and with a controller, and it went well. Nobody has confirmed what comes after.

If you get further, [say so here](https://github.com/jajdp/mhp3rd-xbox/issues/1).

In the hot springs, the busiest place that was measured, the console keeps the PSP's 30 frames per second, at full speed. It draws at
twice the resolution of the PSP, 960×544, and the menu goes higher, which has not been tried there.

## Which console this was tested on

**An Xbox Series X**, in Developer Mode. That is the only hardware anything claimed here covers.

**A Series S has never been tried — not once.** It is a different machine: less memory available to a game and a weaker GPU. This
may work on one, it may run slower, or it may not start at all; nothing here has been measured on it. If you run it on a Series S,
what you get is not what this README reports, and none of the numbers here are a promise about that console.

## What is here

| | |
|---|---|
| `tools/` | Three scripts that go from an empty folder to a signed package, with everything in the exact version this was tested with. And the ones they lean on, which translate the game's code, build FFmpeg, split your disc image and draw the plain images |
| `patches/` | What changes in Yakumo, in a single patch |
| `src/` | The way in for the console, and a small library that stands in for the Vulkan the console does not have |
| `package/` | The manifest, and the settings the game starts with |
| `docs/` | [The step-by-step](docs/INSTALL.md), [how it works](docs/HOW-IT-WORKS.md), [the exact versions](docs/DEPENDENCIES.md) and [the package's images](docs/ASSETS.md), in English and Spanish |

## What is **not** here

No disc image, no game code, neither as it is on the disc nor translated, no built program, no package, no artwork, no signing
certificate, and none of the libraries that go in the package: the scripts bring them from where their authors publish them. See
[`NOTICE.md`](NOTICE.md).

## What you need first

| | |
|---|---|
| A PC | With Windows 10 or 11, Git, Python 3 and Visual Studio 2022. [INSTALL.md](docs/INSTALL.md) says which parts of it |
| Your own copy of the game | *Monster Hunter Portable 3rd HD Ver.*, the Japanese one for PlayStation 3. What is used is the PSP disc image that it carries inside, `NPJB-40001`, as an `.iso` file |
| An Xbox | In Developer Mode |

## What it had to solve

These are the things that cost time. The scripts already deal with all of them:

| | Symptom | Fix |
|---|---|---|
| 1 | The console has no Vulkan, and Yakumo draws with nothing else | Dozen, the part of Mesa that makes Vulkan on top of Direct3D 12 |
| 2 | On a PC, a library of the system takes the program to its Vulkan driver, and the console does not have that one either | A `vulkan-1.dll` of our own goes in the package, and hands each call over to Dozen |
| 3 | Dozen does not start: `VK_ERROR_INITIALIZATION_FAILED` | It needs Microsoft's `dxil.dll`, which goes in the package too |
| 4 | **A black screen, with the game running behind it** | The depth format. The console says that `D32_SFLOAT` will do, and then gives it 0 bytes. Now each format is tried before it is chosen |
| 5 | None of the 355 pieces of code that the game loads in turns can be loaded: `error 87` | An app loads its libraries by their path inside the package, and working that path out went through a call that the console refuses |
| 6 | There is no font to write with | The PSP carries its own, which is not on the disc, and on a PC a Windows one does the job. Here Noto Sans CJK goes in the package |
| 7 | No music and no films | They need FFmpeg, and nobody publishes it built for the console. It is built here, with what Git and Visual Studio already bring |
| 8 | The console's portal rejects the disc image, 1.3 GB, with an error 500 | It goes in parts of 150 MB, and the game joins them the first time |

[HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md) has the detail, and [how it was checked](docs/HOW-IT-WORKS.md#how-this-was-verified).

## Something fails?

**[Tell us here](https://github.com/jajdp/mhp3rd-xbox/issues/new/choose)**, whether it is the game or a step of the guide. The form asks for
your version, where you play, how to repeat it and **one proof: the log, a picture or a video**. Without it we can only guess.

- **The log**: `yakumo.log` and the one from the time before, `yakumo-previous.log`. In the console's portal, with the game closed, they are
  in **File explorer** → **LocalAppData** → the folder that starts with `MonsterHunterPortable3rd` → `LocalState`, and the icon under
  **Save** downloads them.
- **A picture or a video**: one from your phone is fine. The portal takes pictures too, in **Media capture** → **Capture Screenshot**.
- **Your save**, if you can, inside a `.zip`: the files in `LocalState\ms0\PSP\SAVEDATA\ULJM05800`. It spares us playing up to that point.

If it works well for you, there is a form to say so too: it is what we know least about.

## Credits and license

**Almost none of what makes this work is ours.** This repository is a recipe that glues together other people's work; without any
one of these pieces there would be no port at all.

| What it does | Who made it | License |
|---|---|---|
| **[Yakumo](https://github.com/TeamGDB/Yakumo)** — the recompilation of *Monster Hunter Portable 3rd HD Ver.*, and all that does the work of the PSP underneath | **TeamGDB**: **MHunterG**, **mojitosunrise** and the Yakumo contributors | MIT |
| **[PSPRecomp](https://github.com/jessicanataliagta/PSPRecomp)** — what Yakumo is built on: it translates the PSP's code | the **PSPRecomp** contributors | MIT |
| **[Dear ImGui](https://github.com/ocornut/imgui)** — Yakumo's menus | **Omar Cornut** | MIT |
| **[tiny-AES-c](https://github.com/kokke/tiny-AES-c)**, **[stb](https://github.com/nothings/stb)** and **[xxHash](https://github.com/Cyan4973/xxHash)** — inside Yakumo: the encryption of the saves, the letters and images, and the texture packs | **kokke**; **Sean Barrett**; **Yann Collet** | public domain; public domain or MIT; BSD 2-Clause |
| **[SDL](https://github.com/libsdl-org/SDL)** — window, controller and sound on the console | **Sam Lantinga** and the SDL contributors; built for the console by **[SternXD](https://github.com/SternXD)**, in [uwp-dep](https://github.com/XboxEmulationHub/uwp-dep) | zlib |
| **[Mesa](https://mesa3d.org)** — Dozen, the Vulkan of the console | the **Mesa** contributors; for UWP, **[aerisarn](https://github.com/aerisarn/mesa-uwp)**, and built by **SternXD**, in [mesa-uwp](https://github.com/XboxEmulationHub/mesa-uwp) | MIT |
| **`dxil.dll`**, from the [DirectX Shader Compiler](https://github.com/microsoft/DirectXShaderCompiler) — Dozen needs it to start | **Microsoft**; it comes from [Daniel Worley's uwp-dep](https://github.com/worleydl/uwp-dep) | Microsoft's own terms |
| **[FFmpeg](https://ffmpeg.org)** — reads the music and the films | the **FFmpeg** contributors | LGPL 2.1 or later, built as it is here |
| **[Noto Sans CJK JP](https://github.com/notofonts/noto-cjk)** — the game's letters | **Adobe** and **Google** | SIL Open Font License 1.1 |

**The way in for the console, the library that stands in for Vulkan, the scripts and this documentation** are by
**Recompilaciones**, under the [MIT License](LICENSE).

TeamGDB has nothing to do with this port, and does not support it. If something fails here, tell it
[here](#something-fails), and not to them.

*Monster Hunter Portable 3rd HD Ver.* is © Capcom. This project is not affiliated with Capcom, with Sony, with Microsoft or with the
authors of the projects above, and it distributes nothing that belongs to them — see [`NOTICE.md`](NOTICE.md). Rights holders can
write to **jajdpmail@gmail.com**.
