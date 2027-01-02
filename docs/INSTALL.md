# Building and installing it

*(Español: [INSTALL.es.md](INSTALL.es.md))*

From an empty folder to the game on the console. Steps 2, 3 and 5 were followed that way, with the commands on this page, before
publishing it. On a PC with 24 threads and 64 GB of memory, which was doing other work as well, they took an hour and a quarter, nearly
all of it in step 3. The package made that day has not been installed on a console: [what was checked, and what was
not](HOW-IT-WORKS.md#how-this-was-verified).

## 1. What the PC needs

| | |
|---|---|
| **Windows** | 10 or 11, 64-bit, with 16 GB of memory or more, and some 7 GB free on the drive you build on |
| **[Git](https://git-scm.com/downloads/win)** | Any recent version |
| **[Python](https://www.python.org/downloads/windows/)** | 3.8 or newer |
| **[Visual Studio 2022](https://visualstudio.microsoft.com/vs/older-downloads/)** | Community is enough, and free. In its installer: the **Desktop development with C++** workload, and under **Individual components**, **Universal Windows Platform tools** (`Microsoft.VisualStudio.ComponentGroup.UWP.Support`), which its search box finds by name |
| **Your own copy of the game** | *Monster Hunter Portable 3rd HD Ver.*, the Japanese one for PlayStation 3: the PSP disc image that it carries inside, `NPJB-40001`, as an `.iso` file of some 1.3 GB. The one of the game for PSP will not do, nor will a compressed one (`.cso`). A translation that only changes the texts will: the game was played on the console with one |

If something is missing, the scripts stop at once and say what.

**Every command on this page goes in the same place:**

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From the folder made for this, `C:\mhp3rd`.

## 2. Download everything

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. These lines make the folder, `C:\mhp3rd`, and go into it.

```powershell
mkdir C:\mhp3rd
cd C:\mhp3rd
git clone https://github.com/jajdp/mhp3rd-xbox
powershell -ExecutionPolicy Bypass -File mhp3rd-xbox\tools\preparar.ps1
```

The folder can be another one, as long as its path is short and **has no spaces**.

`preparar.ps1` brings Yakumo, applies the patch to it, and brings the libraries for the console and what they are built with. Nothing
of the game itself: that part is yours. It downloads some 80 MB, and it takes a couple of minutes.

**It worked if** it ends with a green line, `todo listo en C:\mhp3rd`. If it is cut halfway, run it again: what is already there is
left alone.

## 3. Build the game, from your disc image

The game's own code is not in any of those projects: it is read from your disc image and translated here, on your PC. Put the path
of **your** image in the line:

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\mhp3rd` (type `cd C:\mhp3rd` first).

```powershell
powershell -ExecutionPolicy Bypass -File mhp3rd-xbox\tools\compilar.ps1 -Disco 'D:\discs\Monster Hunter Portable 3rd HD.iso'
```

**It is long**: over an hour on that same PC, nearly all of it in `compilar-8-juego`, because the game's code turns into some 22 million
lines of C++. It compiles one file at a time for every 4 GB of memory in the PC, so with 16 GB it can take several hours. It runs at low
priority, so the PC stays usable, and it can be cut: run it again and it goes on where it was. Your image is only read.

**It worked if** it ends with `listo: C:\mhp3rd\compilado\juego\bin\Yakumo.exe`, some 71 MB, and says where it has left what
goes to the console in step 7.

## 4. The certificate

A console only installs signed packages, and the signature is yours. **Once and never again**, create a certificate:

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From any folder.

```powershell
New-SelfSignedCertificate -Type Custom -Subject 'CN=My Xbox packages' -FriendlyName 'My Xbox packages' `
    -KeyUsage DigitalSignature -CertStoreLocation 'Cert:\CurrentUser\My' -NotAfter (Get-Date).AddYears(5) `
    -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
```

It stays in your Windows user, and the console does not need a copy.

## 5. The package

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\mhp3rd` (type `cd C:\mhp3rd` first).

```powershell
powershell -ExecutionPolicy Bypass -File mhp3rd-xbox\tools\empaquetar.ps1 -Version 1.0.0.0
```

**It worked if** it ends with `listo: C:\mhp3rd\paquetes\MonsterHunterPortable3rd_1.0.0.0_x64.msix`, some 200 MB. Next to it,
it leaves `Microsoft.VCLibs.x64.14.00.appx`, Microsoft's C++ libraries, which the console asks for. If you already had certificates
of your own it stops and lists them: pick one with `-Certificado 'CN=My Xbox packages'`.

The package comes out with plain images: an M on a dark background. To use your own, see [ASSETS.md](ASSETS.md).

## 6. Install it

The console has to be in **Developer Mode** ([how to turn it on](https://learn.microsoft.com/windows/uwp/xbox-apps/devkit-activation)),
**with a profile signed in**, and with its portal enabled: in **Dev Home**, on the **Home** tab, **Remote Access Settings**,
tick **Enable Xbox Device Portal** and set a user name and a password. Dev Home shows the address there.

1. On the PC, open that address in a browser: `https://`, the console's numbers and `:11443` at the end. The browser warns that
   the site is not trusted, because the certificate is the console's own: go on anyway, and type that user name and password.
2. On **Home**, under **My games & apps**, press **Add**.
3. Choose `C:\mhp3rd\paquetes\MonsterHunterPortable3rd_1.0.0.0_x64.msix` and press **Next**.
4. As a dependency, choose `C:\mhp3rd\paquetes\Microsoft.VCLibs.x64.14.00.appx`, and press **Start**.
5. On the console, in **Dev Home**, on **Monster Hunter Portable 3rd**, press the **View** button, choose **View details** and change
   its type from **App** to **Game**. A game is given more memory, and this is how it was played.

**It worked if** **Monster Hunter Portable 3rd** shows up in Dev Home, as a game.

## 7. Give it your copy of the game

1. On the console, open **Monster Hunter Portable 3rd** once. It has nothing to play yet, and Yakumo's setup screen comes up. There is
   nothing to do in it: that first run is what creates the game's folder. Leave it with the **Xbox** button, which closes it.
2. In the portal, **File explorer** → **LocalAppData** → the folder that starts with `MonsterHunterPortable3rd` → `LocalState`.
   Upload there the **twelve files** in `C:\mhp3rd\paquetes\datos`, one at a time: choose it, press **Upload** and wait for it to
   finish. ⚠ As they are, not inside a `.zip`: what the console unpacks by itself, the game cannot read.
3. Open it again. The first time the screen stays **black for some 15 seconds**, while it joins the parts. For that, the console
   needs 3 GB free; afterwards it uses half of it.

They are parts because the image takes 1.3 GB, and the portal rejects files that big. The other three are the count of the parts, the
game's main program, taken from your image, and the settings it starts with.

**It worked if** the logos come up, and then the opening film, which **Menu** skips. All of that stays there: updating the game does
not ask for it again.

## 8. Play

| PSP | Xbox controller |
|---|---|
| ○, which is confirm, attack and talk | **A** |
| ✕, which is go back and roll | **B** |
| □ and △ | **X** and **Y** |
| L and R | **LB** and **RB**, and also **LT** and **RT** |
| START and SELECT | **Menu** and **View** |
| The analog stick and the D-pad | The left stick and the D-pad |
| — | The right stick moves the camera |
| — | **Both sticks pressed in at once** open Yakumo's own menu |

The game shows the PSP's buttons on the screen, so ○ is always **A**. In Yakumo's menu, which is in English, are the volume, the
resolution, what each trigger does and, under **Video** → **Performance**, how many frames per second it runs at.

⚠ **Going out with the Xbox button closes the game**: that is what Developer Mode does. It does not save by itself, so save first, in
the game: what you had not saved is lost.

Playing with others does not work: the package does not ask the console for the network.

## 9. Update it, or remove it

**A new package**, with new images or because this recipe has changed: `git -C mhp3rd-xbox pull`, then steps 2 (only its last line), 3
and 5 again, with the version one higher each time — the console refuses a different package with the same number, and a lower one.
Step 3 only builds what has changed. Install it on top: the saves, the settings and the disc image stay. ⚠ For a while the portal
lists both versions: leave the old one alone, because it goes by itself, and removing it takes your saves with it.

**If you change to another disc image**, a translated one for instance, do step 3 with it, step 5 with a higher version, and upload the
ten files that start with `disc.iso`, as in step 7. The pieces of code that go in the package are the ones of the image it was built
with.

**Your saves** are the four files in `LocalState\ms0\PSP\SAVEDATA\ULJM05800`, in the format of the PSP. The portal's **File explorer**
lets you download them. To put them back it does not replace a file that is already there: delete that one first.

**Remove it from the console**: in Dev Home, on the game, the **View** button and **Uninstall**. ⚠ It takes **your saves** with it.

**From the PC**: delete `C:\mhp3rd`, and the certificate if you do not use it for anything else: in `certmgr.msc`, under **Personal**,
and the copy Windows leaves under **Intermediate Certification Authorities**.

## When it goes wrong

| What you see | What it is |
|---|---|
| `La carpeta … no sirve` | Its path is too long, or it has a space or an accent. Use `C:\mhp3rd` |
| `La ruta de tu disco lleva tildes…` | Yakumo cannot open a path with accents, or with letters from another alphabet. Move the image to another folder, `C:\mhp3rd` for instance |
| `A Visual Studio 2022 le falta: …` | That component is not installed: add it with the Visual Studio Installer |
| `Falta Python 3.8 o más nuevo` | There is no Python, or it is an old one. A new Windows has a `python` that only opens the Store: that is not it |
| A step that starts with `preparar-` fails | There is no connection, or it was cut. Run it again |
| `Quedó a medias …`, or `… no es el archivo que se esperaba` | It was cut right there the time before. Delete what it names, and run it again |
| `compilar-4-disco` fails with `Setup failed: …` | Yakumo does not take that image, and says why in English: it is another edition, it is compressed, it is the PlayStation 3 disc, or its main program has been changed |
| `compilar-8-juego` fails, and its log speaks of memory (`C1060`, `C1002`) | The PC has run out of it. Close what you are not using and run it again: it goes on where it was |
| The console rejects the package, or installs it and it is still the old one | The version did not go up: step 5 with a higher `-Version` |
| `There is not enough space on the disk` the first time, and there is space | An app that is new to the console goes first to a space of 5 GB that all of them share. Updates do not go through it. So make a small package, 21 MB with nothing but the program, with the command of step 5, `-Version 0.1.0.0` and `-Semilla`; install that one, and then the whole one on top |
| The game is installed, and opening it does nothing | Nobody is signed in on the console: it happens after every restart |
| It closes by itself, or it runs slowly | Look in Dev Home that it is still a **Game**, and not an **App** (step 6) |
| Uploading fails | The game has not been opened yet, and its folder does not exist until then (step 7). Or that file is already there: the portal does not replace it, so delete it first |
| Yakumo's setup screen comes up again | One of the twelve files is missing from `LocalState`, or they were uploaded inside a `.zip` (step 7) |

If what happens to you is not in the table, [tell us](../README.md#something-fails).

What the game says about itself is in `LocalState\yakumo.log`, which starts over every time it is opened; the one before is kept as
`yakumo-previous.log`. The first time it finds the parts, it says `[uwp] disc image joined from 9 parts`.
