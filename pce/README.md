# Winter Strike for PCE

Fly a stealth fighter through occupied territory and destroy the enemy command post. The single route scrolls for roughly three minutes. The D-pad moves the fighter, and holding button I fires. I or Run launches the mission and retries from the debrief. The five pips at the top show remaining hull.

Destroy the radar dish before its SAM launcher locks on. Once launched, the missile closes faster than the fighter can move and costs one hull point. Anti-aircraft guns and enemy fighters fire straight down the screen. The command post appears near the end of the route and needs sustained fire.

## Running and building

Run the built cartridge:
```sh
mame pce -cart winter-strike.pce
```
Or, you can use other emulators such as Mesen.


Install [picogo](https://picogo.org) and make sure it is on `PATH`. The build scripts generate assets under `assets/` before packing.

> **Fresh clone:** run `tools/build.sh` (or `tools\build.bat`) once first - it generates the gitignored assets under `assets/` (route/messages/CHR/PSG) and the ROM; there are no prebuilt binaries in a fresh clone.

The build scripts run `picogo tidy` to fetch the [GitHub PC Engine package](https://github.com/picogo-org/package/tree/979a650057299c8309f3146820e1c1393e78dde7/pce) pinned in `picogo.yaml`. The build needs a current `picogo` binary, Git and network access for package sync. Git ignores the installed `picogo_pkg/` directory and generated assets.

This game uses no memory banking (the whole ROM/code fits one bank); any banking/boot stub is provided by the packer and is not needed by the game code.

To build the cartridge image, run:

```sh
./tools/build.sh
```

In Windows Command Prompt, run the batch-file equivalent.

```bat
tools\build.bat
```

MAME's input menu lists the mappings for controller 1.

Run `./tools/clean.sh` on Unix or `tools\clean.bat` in Windows Command Prompt to remove the build outputs.

## Edit the route and assets

[Level map](assets/level.txt) contains 354 rows of 16 letters. Read it from top to bottom in flight order. Each cell uses four 8x8 background tiles arranged as a 16x16 block. The first 14 rows form the opening scenery. Place a radar on the same row as the SAM it controls. Enemy cells use terrain A underneath.

| Letter | Cell |
| --- | --- |
| A | Scrub |
| B | Water |
| C | Paved road |
| D | Rocky ground |
| M | Surface-to-air missile battery |
| R | Radar |
| P | Enemy fighter |
| G | Anti-aircraft gun |

Edit the 16x16 terrain drawings in [ground.yaml](assets/chr/ground.yaml), the sprite drawings in [sprites.yaml](assets/chr/sprites.yaml), and the font configuration in [font.yaml](assets/chr/font.yaml). The build scripts call `picogo yaml2chr` to produce `tile.chr`, `sprite.chr`, and `glyph.chr`.

The build uses `picogo yaml2level` with [level.yaml](assets/level.yaml) to pack the map and `picogo packmsg` to pack [messages.yaml](assets/messages.yaml). Run the build script after editing these sources.

The game uses picogo's existing PCE raw register mappings. The local controller, VBlank polling, and VRAM routines follow the PCE toy package. The HuC6280 assembly routines handle sprite staging, the SAT upload, tile upload, and collision-distance checks.

The build script uses `picogo midi2score --format pce-psg` to produce the score. The PCE `pro` package loads the default waveform in `InitSound()` and advances playback with `TickMidi(score)` once per VBlank.

## Credits

The soundtrack uses the [Mutopia edition](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=351), available under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

The text glyphs come from Press Start 2P. [SIL Open Font License](assets/OFL.txt).
