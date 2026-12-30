# Marvel vs. Capcom 2 for RK3326 handhelds

The native port of *Marvel vs. Capcom 2* by [g-guthrie](https://github.com/g-guthrie/mvc2-port-and-decomp), built and
tuned for handheld consoles with the Rockchip RK3326 (4× Cortex-A35, Mali-G31). No emulator: the game's own code runs
directly on the console.

**You need your own PlayStation 2 disc of the game (USA, `SLUS-20486`).** It is not included, and please don't ask for it.

[![Starting the game from the console's menu, then a fight](media/launch-and-fight.gif)](media/launch-and-fight.mp4)

*Recorded from the console's own screen: started from the menu, then a fight. Waiting times are cut and there is no
sound. [Watch the video at 60 pictures per second](media/launch-and-fight.mp4).*

| ![Character select](media/select.png) | ![A fight with an assist attack](media/fight.png) |
|---|---|

[![Support me on Ko-fi](https://img.shields.io/badge/Ko--fi-Support%20my%20work-ff5e5b?logo=ko-fi&logoColor=white)](https://ko-fi.com/kisos)

## How it runs

Measured on an R36 Ultra (720×720), same scripted fight each time:

| | Earlier build | This version |
|---|---|---|
| Fight | 14–23 pictures per second | mostly 54–60 |
| Character select | about 15 at first | 58–60 |

The game itself runs at its normal speed; when a scene is too heavy, only pictures are skipped. The first one or two
seconds of a fight are the slowest part (35–50). One stage and one set of characters were measured, so others may differ.

## Install

1. Download **`mvc2-rk3326.zip`** from the [releases](https://github.com/cliobrando/Marvel-vs-Capcom-2-RK3326/releases).
2. Unpack it into the `ports` folder of your games card. It should look like this:

   ```
   ports/
   ├── Marvel vs. Capcom 2.sh
   └── mvc2/
       └── mvc2
   ```
3. Make an image of your disc and put it into `ports/mvc2/`. A `.bin` or an `.iso` file works, and **its name must
   contain `20486`**, for example `SLUS-20486.bin`. The folders `arcade` and `ps2` are searched too.
4. Restart the console or refresh the games list, then start the game from **Ports**.

### What the console needs

- An RK3326 with a system based on ArkOS or dArkOS that has PortMaster installed
- 32-bit libraries: SDL2 with KMSDRM, a Mali driver with OpenGL ES 3, and glibc 2.38 or newer (Debian 13 has it)

**So far it was tested on the R36 Ultra only.** If you try it on another console, please open an issue and say how it went.

## Controls

The buttons go by their position, not by the letter on them.

| Button | In the game |
|---|---|
| D-pad or left stick | move |
| Left / top face button | light punch / heavy punch |
| Bottom / right face button | light kick / heavy kick |
| L1 / R1 | assist 1 / assist 2 |
| L2 / R2 | free; choose in the game under Option > Button Config |
| **Press the left stick** | settings: picture, sound, buttons, **Show FPS** |
| **Hold Select, press Start** | quit |

Settings and the memory card are kept in `~/.local/share/mvc2-port/`.

## It doesn't start

Look into `~/.local/share/mvc2-port/log.txt`:

| Message | What to do |
|---|---|
| `no disc found` | Check that the file's name contains `20486` and that it is in one of the three folders |
| `EGL not initialized` | The console has no 32-bit graphics driver, or its menu points games to the 64-bit one |
| `GLIBC_2.38 not found` | The system is too old for this build |

## What was changed

- **Pictures are shown by a thread of their own**, so the game no longer waits for the graphics chip and the screen
- **Textures are filtered by the graphics chip** once their colours stay the same, instead of eight reads per pixel in a shader
- **Smaller shaders for the stage**, chosen per part, after Arm's advice for this kind of graphics chip
- **Run-ahead** (it calculates every step twice to save a frame of delay) switches itself off right away on slow devices
- **Sound:** three times faster mixing with NEON, a buffer that no longer runs dry, and a limiter instead of clipping
- **"Show FPS"** in the settings, short enough for small screens
- Build for 32-bit ARM, tuned for the Cortex-A35

Game rules and arithmetic were not touched: with the original filtering switched on, 79 of 79 test pictures are identical.

## Build it yourself

On a Linux PC with git and Docker:

```
source/build.sh
```

It fetches the original project, applies [`source/rk3326.patch`](source/rk3326.patch) and builds. You don't need the disc for that.

## Credits and licences

- The decompilation and the port are the work of **g-guthrie and contributors**:
  [mvc2-port-and-decomp](https://github.com/g-guthrie/mvc2-port-and-decomp). Some of its files have
  [licences of their own](https://github.com/g-guthrie/mvc2-port-and-decomp/tree/main/LICENSES).
- My own changes and scripts here are under the [GPL 3](LICENSE).
- *Marvel vs. Capcom 2* belongs to Capcom and Marvel. This is an unofficial fan project, connected with neither of them.
  The download holds the rebuilt program code only; graphics, music and sounds come from your own disc.

If this port gives you some good fights, you can [support my work on Ko-fi](https://ko-fi.com/kisos). It pays for the
work on these handhelds, not for the game: everything here is free.
