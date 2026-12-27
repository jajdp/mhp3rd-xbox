# Notice

*(Español: [NOTICE.es.md](NOTICE.es.md))*

## Not affiliated

Unofficial, noncommercial fan project. **Not affiliated with, endorsed by or connected to** Capcom, Sony, Microsoft, or the authors of
the projects it builds on. *Monster Hunter Portable 3rd*, *PSP*, *PlayStation*, *Xbox* and all related names and marks belong to their
respective owners. Nothing here is for sale.

## What this repository does not distribute

No disc image. No game code, neither as it is on the disc nor translated. No built binary or package. No save data. None of the
libraries that go in the package. No package images: the ones used on the console were made from the game's own artwork. No signing
certificate, and no thumbprint of one. The `.gitignore` blocks all of it.

The scripts download the other projects from where their authors publish them, on your PC, when you run them. The disc image is yours,
and never travels through here.

## What it does contain of other people's work

| | Lines | What it is | License |
|---|---|---|---|
| From Yakumo | 120 | In `patches/01-yakumo-uwp.patch`: the 5 lines it replaces and the 115 around them, which the patch needs to find its place | [MIT](LICENSE), © 2026 PSPRecomp contributors, © 2026 Yakumo contributors |
| Ours | the rest | What the patch adds, the way in for the console, the library that stands in for Vulkan, the scripts, the manifest and the documentation | MIT |

`src/vulkan/functions.txt` is a list of names: the Vulkan functions that Yakumo calls.

## Takedown

Write to **jajdpmail@gmail.com** and it comes down. No argument, no delay.
