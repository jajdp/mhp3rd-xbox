# How it works

*(Español: [HOW-IT-WORKS.es.md](HOW-IT-WORKS.es.md))*

## The path, script by script

| Script | What it does |
|---|---|
| `preparar.ps1` | Fetches Yakumo at one commit, applies `patches/01-yakumo-uwp.patch` to it and puts `src/uwp_app.cpp` in its place. Brings what goes in the package — SDL3, Dozen, `dxil.dll`, the font and FFmpeg's source — and what builds it: the Vulkan headers, glslang and GNU make |
| `compilar.ps1` | Builds Yakumo for the PC, without a window: it is what reads your disc image and what translates the code. Splits the image (`disco.py`) and translates the game (`codigo.py`). Then, for the console, it builds FFmpeg (`ffmpeg.sh`), the library that stands in for Vulkan and, last, the game |
| `empaquetar.ps1` | Puts your certificate's name and the version in the manifest, draws the images that are missing (`mosaicos.py`), and packs and signs |

What they share is in `comun.ps1`: where each thing goes, how Visual Studio is found, and how each step leaves its log.

## A PSP game that is C++

Yakumo does not emulate the processor of the PSP. It reads the game's code and writes it again in C++: some 22 million lines. There
are two parts. The main program is always there, and it ends up inside `Yakumo.exe`. The other 355 pieces take turns in a few places
of the memory, and each one becomes a library, in `overlays`. When the game loads one, Yakumo puts in the library that matches, which
it knows by its code.

What has not been translated is not lost: Yakumo also has an interpreter, slower, that runs it. That is why the pieces have to come
from **the same image you play with**. A translation of the game that touches the code of a piece makes it another piece.

## Vulkan, where there is none

Yakumo draws with Vulkan and nothing else, and an app on an Xbox has Direct3D 12 and nothing else. **Dozen**, a part of Mesa, is a
Vulkan made on top of Direct3D 12, and the whole port hangs on it. It took four things to get it going there:

- **Somebody to take the calls to it.** On a PC, programs call `vulkan-1.dll`, which belongs to the system and looks for the driver.
  The console does not have it, and Dozen only answers the way a driver does. `src/vulkan/` makes a `vulkan-1.dll` with the 109
  functions that Yakumo calls by name: each one asks Dozen for the real one the first time, and keeps it. Yakumo does not notice.
- **`dxil.dll`**, Microsoft's. Dozen translates every shader for Direct3D 12, and has this library check it. Without it, it does not
  even start.
- **A window.** The SDL for the console knows nothing about Vulkan, so the patch asks Dozen for the surface directly. Dozen takes the
  window of the thread that calls it, and only one thread has it: the one the console gives the game.
- **The right order of the colours on the screen**, which is BGRA. With RGBA, the console's driver breaks as soon as something is
  drawn. Yakumo already takes BGRA when it is offered both, so there is nothing to change; it is written here for whoever ports
  something else.

## The black screen

With all that in place the game was running, at 30 frames per second, and the screen was black. The first idea was that an app is
given too little memory. It was wrong: registering it as a game did not change anything.

It was the depth buffer. Yakumo asks which formats will do, and takes the first one. The console says yes to `D32_SFLOAT`, and then an
image of that format asks for **0 bytes**: it cannot be given any memory, and nothing gets drawn. The patch now makes an image of
each format before choosing it, and takes the first one that does ask for memory, `D24_UNORM_S8_UINT`. And if what the game draws on
cannot be made, the log says so. Before, it said nothing.

## The libraries and the font, inside an app

An app loads its own libraries by their path inside the package. Working that path out with `std::filesystem::relative` goes through a
call that the console refuses, so the full path was being used, and none of the 355 pieces loaded: `error 87`. `lexically_relative`
only looks at the text, and does the job.

The font is opened with the calls that an app is allowed, `CreateFile2` and `CreateFileMappingFromApp`.

## FFmpeg, without MSYS2

The game's music is ATRAC3 and ATRAC3plus, and its films are H.264. Yakumo reads them with FFmpeg, and nobody publishes FFmpeg built
for the console. `tools/ffmpeg.sh` builds it, with those three decoders and nothing else, in some two minutes.

The usual way to do it needs MSYS2. Here the bash that comes with Git does, along with GNU make, which is built with Visual Studio. For
whoever needs an FFmpeg for something else, this is what has to be right:

- the `store` environment of Visual Studio, with `-DWINAPI_FAMILY=WINAPI_FAMILY_APP` when compiling, and `-APPCONTAINER WindowsApp.lib`
  when linking;
- `--host-cc=cl.exe`: otherwise, `configure` looks for a `gcc`;
- the source in a folder called `src`, and no other name. With it, `configure` writes relative paths; with any other, it writes the
  ones bash uses, `/c/…`, and a `make.exe` of Windows does not understand them;
- `make CCDEP= HOSTCCDEP=`. Those two note down what has to be built again when the source changes. Between that `make.exe` and bash a
  backslash is lost, and they fail.

It goes in the package as two separate libraries, with its license and the address of its source.

## What this repository adds

- **`src/uwp_app.cpp`**, the way in. On the console a program does not start as on the PC: the system creates the window and hands
  it over. SDL does that dance, and the game runs in the same thread. This file tells Yakumo that its folder is `LocalState`, the only
  place where an app may write; it joins the disc image, if it is in parts; and it leaves in `yakumo.log` everything that Yakumo says
  and, if something breaks, where. What on a PC would be an environment variable for Yakumo goes in `LocalState\entorno.txt`, one
  `NAME=value` per line.
- **`src/vulkan/`**, the library that stands in for Vulkan, and **`src/sdl3/`**, which tells CMake where SDL is.
- **`package/settings.ini`**, the settings the game starts with: **A** is ○, full screen, twice the resolution of the PSP, and no
  mouse.
- **`tools/`** and the rest of **`package/`**: the scripts and the manifest.

The changes in Yakumo are one patch, over six of its files, and nearly all of it is behind `MHP3RD_UWP`, so it still builds for the PC.

## The disc image in parts

The `.iso` takes 1.3 GB, and the console's portal answers with an error 500, without saying why. In parts of 150 MB it takes them.
`disco.py` makes them; the game joins them the first time it finds them, and deletes them only if the sizes add up.

## What it does not do

- **It does not survive going out to Home.** In Developer Mode the console closes the app, and coming back starts it over.
- **Playing with others.** Yakumo knows how to, but the package does not ask the console for the network.
- **What Yakumo's menu offers and nobody has tried on the console**: other resolutions, more frames per second and texture packs. Its
  mods have been: a translation made as a mod, in `LocalState\mods`, was played there.

Before the game, a small app that only tried Dozen went to the console. It is in version 1.0.3 of this repository, in `src/dozen/`.

## How this was verified

On 2026-12-27, steps 2, 3 and 5 of [INSTALL.md](INSTALL.md) were followed from an empty folder, with the commands on that page and in
a window that only knew Windows, Git, Python and Visual Studio:

- **Downloading, building, packaging and signing.** It took an hour and a quarter, on a PC with 24 threads and 64 GB of memory that
  was doing other work as well. Running the scripts again changes nothing: they go through what is already done, in a minute.
- **What goes in the package, against the one that was on the console.** SDL3, Dozen, `dxil.dll` and the font are, byte for byte, the same
  files. The game's C++ is the same too, all 3,028 files of it. Once compiled, FFmpeg and 353 of the 355 pieces the game loads in
  turns have identical code; in each of the other two a single function changes; and `Yakumo.exe` comes out the same size, with 95 % of
  its code identical. That is Visual Studio: a later patch of it (compiler 19.44.35230, and not 19.44.35228) compiles the same source a
  little differently.

**The package made that day has not been installed on a console.** The one it was compared with is the one with music and films that was
there on 2026-09-28, made from the same sources with the scripts of version 1.0.3.
