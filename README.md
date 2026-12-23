# Prince of Persia: Warrior Within for Nintendo Switch

**The original Xbox version of Warrior Within, running natively on the Nintendo Switch.**

This is an **unofficial** Switch port, based on [reWW / reSOT](https://github.com/FulGerNet/rePOP) by
FulGerNet: a static recompilation of the original Xbox game to native code. It is not made by or
affiliated with the reSOT authors; please report Switch problems here, not to them. The game's own code
runs as a native Switch program, with the Xbox hardware replaced by software and the graphics drawn with
the Switch's own GPU.

> **The game is not included.** You need your own copy of the original **Xbox** game. This repository and
> the web installer contain no game files.

It is the second port in the series, after
[The Sands of Time](https://github.com/barelyagamer/rePOP-Switch).

---

## What you need

- A Nintendo Switch running custom firmware (Atmosphère) with the Homebrew Menu.
- Your own **Prince of Persia: Warrior Within** disc for the original Xbox, as a disc image (`.iso`).
- About **8 GB free** on the SD card: about 2.7 GB for the game files, plus about 5 GB that the game uses
  for its Xbox hard-disk images and saves.
- About 6 GB free on your computer while you install (the zip, and the folder you unzip from it).

## Installing

1. Open the **[web installer](https://barelyagamer.github.io/reWW-Switch/)** in your browser (Chrome or
   Edge work best).
2. Pick your own disc image and press **Create zip**. Everything happens on your own computer: nothing is
   uploaded.
3. Unzip `WarriorWithin-switch.zip` and copy its `switch` folder to the root of your SD card. If your
   computer asks, choose **Merge**, not Replace: Replace would delete your other homebrew.
4. **Start it in title mode (full memory).** Hold **R** while you start any installed game, so the Homebrew
   Menu opens with full memory, then choose **Warrior Within**. Started from the album (applet mode), it
   stops with a message: applet mode does not have enough memory.

   Optional: make a **39-bit forwarder** for `WarriorWithin.nro` with **Sphaira**. Then you start the game from
   its own icon on the HOME screen, without holding R. Don't rename or move the file afterwards, or the icon
   stops working.

The **first start prepares the game's shaders once**, with a progress bar. It takes about 7 minutes, and
later starts skip it. This is what keeps the game from pausing to build shaders while you play.

The SD card should then look like this:

```
SD:/switch/reWW/
├── WarriorWithin.nro
├── shadercache/
└── game/
    ├── default.xbe
    ├── prince.bf
    ├── shaders.bin
    ├── MEDIA/
    ├── MENU/
    ├── SOUND/
    └── VIDEO/
```

Only one retail version of the game is supported so far. The installer checks it for you: the SHA-256 of
`default.xbe` must be
`8747A4104EB359DC76C410770FA2F3F64B547077A26E8EA308B2BCCFC964599C`.

Keep the folder name `reWW` and the file name `WarriorWithin.nro` as they are.

## Controls

The buttons follow their **position** on an Xbox controller:

| Switch | Xbox |
| --- | --- |
| B (bottom) | A |
| A (right) | B |
| Y (left) | X |
| X (top) | Y |
| ZL / ZR | Left / right trigger |
| L / R | White / Black |
| + | Start (pause) |
| − | Back |
| − and + together | **Settings menu** |

To match the buttons by letter instead (Switch X = Xbox X), put a text file named `env.txt` in
`SD:/switch/reWW/` with the line `RESOT_BUTTONS=letter`.

## Settings menu (− and + together)

| Setting | Choices |
| --- | --- |
| FPS counter | On / Off (off by default) |
| Frame cap | 30 / 59 / 60 FPS |
| Resolution | 480p / 540p / 720p (default) |
| Infinite health | On / Off |
| Infinite sand | On / Off |

Up/Down picks a row, A changes it, and B closes the menu. Settings are saved in
`SD:/switch/reWW/resot-options.ini`.

## Saves

Saves are kept in `SD:/switch/reWW/saves/`. Back up that folder before replacing the SD card or deleting
the game.

## Known issues

- The game runs at 60 FPS most of the time at 720p, at the Switch's normal speeds. It can dip to the low
  50s for a few seconds in heavy places, such as the big ship fight at the beginning.
- Not every part of the game has been tested yet, especially the later levels. If something goes wrong,
  please open an issue and say where in the game it happened. The log in `SD:/switch/reWW/logs/` helps.
- Docked mode has had little testing.

## Source code and building

The source of the Switch port is in this repository, on top of reWW's source: `port/switch/` is the Switch
host (deko3d renderer, input, audio, settings menu, boot splash, shader preparation),
`source/xbox-retail/native_math.c` holds the hand-written ARM versions of the game's busiest matrix
routines, and the Switch changes to the shared runtime are marked `RE-SoT` or `reWW` in
`port/third_party/xboxrecomp/`. [README-reWW.md](README-reWW.md) is reWW's own README. The web installer is
on the [`gh-pages`](../../tree/gh-pages) branch.

Not in this repository: the game, and the C code reWW lifts from the game's executable
(`source/xbox-retail/gen/`). Regenerate that folder from your own `default.xbe` with reWW's tools
(see [README-reWW.md](README-reWW.md)).

To build the NRO (macOS or Linux):

1. Install [devkitPro](https://devkitpro.org/wiki/Getting_Started) with `switch-dev` and `switch-zlib`,
   plus CMake, Ninja and ccache.
2. Clone [street2-nx](https://github.com/xsaja/street2-nx) **beside** this repository as `switch-reference`
   (the build uses its `third_party/`: SDL3 headers, SPIRV-Cross, glslang, uam).
3. Put `source/xbox-retail/gen/` in place (above).
4. Run `port/switch/build.sh`. The result is `build-switch/reWW.nro`; the installer ships it as
   `WarriorWithin.nro`.

The release build also uses profile data from play sessions (PGO), which is not published; without it the
build is the same code, a little slower.

## Credits and licences

See [NOTICE.md](NOTICE.md) for the full list.

- **reWW / reSOT** by FulGerNet: the recompilation, Xbox runtime, Windows and Android ports. MIT licence for
  reSOT's own code.
- [**xboxrecomp**](https://github.com/sp00nznet/xboxrecomp) by sp00nz (MIT), with parts derived from
  **xemu** (LGPL-2.1-or-later).
- The Switch host borrows its approach and small pieces from
  [**street2-nx**](https://github.com/xsaja/street2-nx) by xsaja (GPL-3.0).
- Performance ideas from [**brextreme-nx**](https://github.com/xsaja/brextreme-nx) by xsaja (studied as a
  reference; no code used).
- The profile-guided optimisation, link-time optimisation and memory look-ahead follow
  [**renut_nx_ultimate_base**](https://github.com/ChanseyIsTheBest/renut_nx_ultimate_base) by
  ChanseyIsTheBest (GPL-3.0). The method comes from [nfsmw-nx](https://github.com/StevensND/nfsmw-nx) by
  StevensND, whose [nfsmw-nx-installer](https://github.com/StevensND/nfsmw-nx-installer) is also the model
  for the web installer.
- **libnx** and **deko3d** (devkitPro), **uam**, **SPIRV-Cross**, **glslang**, **SDL3** headers, **zlib**.
- **extract-xiso**, used as the reference for reading Xbox disc images.
- Prince of Persia: Warrior Within is © Ubisoft. This project is not affiliated with or endorsed by Ubisoft
  or Nintendo.

The Switch port's code is licensed under the GNU General Public License version 3 ([LICENSE](LICENSE)), as
street2-nx's is. reSOT's own code stays under its MIT licence ([LICENSE-reSOT.txt](LICENSE-reSOT.txt)).
Every licence is in [LICENSES.txt](LICENSES.txt).
