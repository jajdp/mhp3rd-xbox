# Changelog

All notable changes to this repository. Dates are `YYYY-MM-DD`.

The versions here are **the repository's**, not the package's. The package's is whatever you pass to
`tools\empaquetar.ps1 -Version`, and it has to go up with every package you install.

## [1.1.2] — 2027-01-02

Only the documentation changes. Coming from 1.1.1, there is nothing to do.

### Added

- **Where to tell us that something fails.** The README has a section for it, **Something fails?**, with the link to the form, which file
  the log is and where to get it. The form asks for what it takes to find a fault: the version, where it happens, how to repeat it and one
  proof.

## [1.1.1] — 2026-12-30

### Changed

- **One quest has been played on the console, with a controller, and it went well.** The README still said that nobody had confirmed
  one. The recipe is the same.

## [1.1.0] — 2026-12-27

### Fixed

- **The instructions could not be followed, and now they can.** The scripts asked for files that were not here, the way in for the
  console and the library that stands in for Vulkan among them, and for folders that only existed on the PC where this was written.
  [docs/INSTALL.md](docs/INSTALL.md) is new: from an empty folder to the game on the console. Everything that happens on the PC —
  downloading, building, packaging and signing — was done that way, with the commands on that page, before publishing it. The package
  that came out has not been installed on a console.
- **It did not say which version of the game it needs**, and the README spoke of the PSP game of 2010, which does not work. It is the
  *HD Ver.*, the Japanese one for PlayStation 3, with the PSP disc image it carries inside.
- **It said that it had been tried on two consoles.** It was one, an Xbox Series X.
- Mesa appeared in the credits as “the OpenGL implementation”. What this uses of it is Dozen, which is Vulkan on top of Direct3D 12.
- The credits left out most of what goes in the package: Microsoft's `dxil.dll`, the Noto Sans CJK JP font, PSPRecomp, Dear ImGui,
  tiny-AES-c, stb and xxHash. And they did not settle FFmpeg's license, which, built as it is here, is the LGPL 2.1 or later.
- It did not say where the saves are, what each button does, or that the game was played registered as a **Game** in Dev Home.

### Added

- `tools/preparar.ps1`, `tools/compilar.ps1` and `tools/empaquetar.ps1`. No path to edit: everything goes in the folder that contains
  the repository. They say which part of Visual Studio is missing, leave a log of each step and, if they are cut short, go on from
  there the next time.
- `src/uwp_app.cpp`, `src/vulkan/` and `src/sdl3/`: what the old scripts asked for and nobody else had.
- `patches/01-yakumo-uwp.patch`: every change to Yakumo in one patch, instead of a script that made them one by one.
- **FFmpeg is built without MSYS2**, with the bash that comes with Git and a GNU make that is built on the spot.
  [HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md#ffmpeg-without-msys2) says what has to be right, for whoever needs one for something else.
- Everything that is downloaded is fixed: the repositories by their commit, and the files by their SHA-256.
- `package/settings.ini`, the settings the game starts with. Among them, that **A** is ○.

### Changed

- It no longer asks for MSYS2, Mesa for the PC, SDL3 for Visual C++, the Vulkan SDK, or having Yakumo built beforehand.
- The disc image goes in 9 parts of 150 MB instead of 90 MB ones, so there are fewer files to upload.
- The package's name is the game's, and there is nothing to edit in the manifest. If you had one made with this recipe, the new one
  is a different app: download your saves from the old one and upload them to the new one.

### Removed

- `src/dozen/`, the small app that tried Dozen on a console before the game did. It answered its question; it is still in version
  1.0.3.
- The old scripts, `package/AppxManifest.xml` and `package/Assets/`, replaced by the above.

## [1.0.3] — 2026-11-03

### Changed

- **This repository no longer explains itself by pointing at other repositories of this
  catalogue.** Comments and documentation introduced a decision, a trap or a default as "the same
  as in such-and-such other port of ours" — which asked anyone who came here for this game to go
  and read about a different one first. Each of those comparisons carried a fact that reads better
  stated outright, so that is what is written now.

  What is still cited is everything that is **not** ours: the upstream project, the third-party
  forks the recipe is built on, and the files taken from them under their own license.

## [1.0.2] — 2026-10-20

### Changed

- **The README now says which console this was tested on, and which one it was not.** Everything here
  was built and measured on an **Xbox Series X** in Developer Mode; a **Series S has never been tried**,
  so nothing here says anything about one. The wording used to say "Xbox Series", which reads as if it
  covered both, and it does not.

## [1.0.1] — 2026-10-16

### Fixed

- **`LICENSE`: the explanatory block named the wrong project.** Everything after the MIT text had
  been copied from another repository in this catalogue and never adapted: it said this was a
  derivative of a different project altogether, denied granting rights in a game that is not this
  one, quoted "the 57 lines of the upstream project", and listed folders this repository does not
  have. The MIT grant itself was correct all along, and `NOTICE.md` always had the right figures.
  The block now names TeamGDB/Yakumo (MIT) and Monster Hunter Portable 3rd, and points at
  `NOTICE.md` for the measurements instead of repeating a number.

## [1.0.0] — 2026-10-13

First publication. The recipe for the UWP port, as it was applied to the build that plays on a real
Xbox Series X, with music and movies.

### Added

- **`tools/parchar_uwp.py`** — the port's changes to Yakumo's tree, each one checking its anchor
  before writing.
- **`tools/construir-uwp.ps1`** — the build: compile, lay out the package, sign.
- **`tools/ffmpeg_uwp.ps1` and `.sh`** — FFmpeg built for UWP, which is what gives the game its
  music and movies. The most reusable piece here.
- **`tools/compilar-pc.ps1`** — building Yakumo from source first, which is where the console build
  starts.
- **`tools/partir_iso.py`**, **`tools/datos_consola.py`** — the ISO in 90 MiB parts, and the game's
  data laid out for the console.
- **`src/dozen/`** — the minimal Vulkan app that answered the only question that mattered before
  anything else: does Mesa's Dozen layer come up inside an App Container at all? An Xbox has no
  Vulkan, and Yakumo draws with nothing else.
- **Documentation in both languages**, including the black screen that was **not** a memory cap —
  that hypothesis was wrong and cost an afternoon — but a depth format reporting 0 bytes per pixel.

### Not included, on purpose

- The ISO, the game data, the executable, the `.msix`, the saves and the package tiles.
- Mesa, Dozen, SDL3 and the built FFmpeg: other people's binaries. The recipes to get them are here.
