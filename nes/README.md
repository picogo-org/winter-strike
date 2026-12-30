# Winter Strike for NES

Fly a stealth fighter through enemy territory. Destroy the radar to prevent surface-to-air missile launches, dodge straight-line fire from anti-aircraft guns and enemy fighters, and take out the command post. The game preserves the single, roughly three-minute stage from the PC Engine version.

- Move with the **D-pad**.
- Hold **A** to fire.
- Press **A** or **Start** to begin or retry.
- The five pips in the upper-left corner show remaining hull strength.

## Running and building

Run the generated NTSC NROM cartridge image.

```sh
mame nes -cart winter-strike.nes
```
Or, you can use other emulators such as Mesen.

Install [picogo](https://picogo.org) and make sure it is on `PATH`. The build scripts generate assets under `assets/` before packing.

> **Fresh clone:** run `tools/build.sh` (or `tools\build.bat`) once first - it generates the gitignored assets under `assets/` (route/messages/CHR/palette/APU) and the ROM; there are no prebuilt binaries in a fresh clone.

The build scripts run `picogo tidy` to sync the [GitHub NES package](https://github.com/picogo-org/package/tree/979a650057299c8309f3146820e1c1393e78dde7/nes) pinned in `picogo.yaml`. Tidy needs Git and network access to fetch the package into the ignored `picogo_pkg/` directory. With the package and generated assets already installed, the packer can run directly from local files.

```sh
./tools/build.sh
```

In Windows Command Prompt, run the batch file.

```bat
tools\build.bat
```

Run `./tools/clean.sh` on Unix or `tools\clean.bat` in Windows Command Prompt to remove the build outputs.

## Edit assets

Rebuild after editing the local [level map](assets/level.txt), or the NES background, font, and sprites in [winter.yaml](assets/winter.yaml). One `picogo yaml2chr` invocation generates both 4 KiB pattern tables directly into `assets/winter.chr`. The scripts pack the map with `picogo yaml2level` and [level.yaml](assets/level.yaml). The scripts pack [messages.yaml](assets/messages.yaml) with `picogo packmsg`.
Edit the 32 RGB colors in [palette.yaml](assets/palette.yaml) to change the gameplay palette. Generation uses `picogo yaml2pal` to produce the embedded `assets/palette.bin`. The title and debrief use separate text colors.

The PPU uses horizontal mirroring to stack two nametables vertically. As the screen scrolls, it uploads the newly exposed tile row and its attribute bytes during VBlank. Each of the four 16x16 terrain types uses its own background palette. The player's fighter, enemy equipment, projectiles, and hull indicator each use a separate sprite palette. Assembly routines decode the map, set up sprites, update OAM via DMA, and handle projectile collisions.

## Soundtrack

The build scripts call `picogo midi2score --format nes-apu` to take the first 32 measures of the first movement of Vivaldi's *Winter* directly from the local `assets/winter.mid`. It selects tracks #1, #5, and #2 in that order and encodes them for two pulse channels and the triangle channel. The game handles frame timing and loop playback. The NES `pro` driver handles APU initialization and register writes.

The build writes the score to `assets/winter.apu`.

## Credits

The soundtrack uses the [Mutopia edition](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=351), available under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

The text glyphs come from Press Start 2P. [SIL Open Font License](assets/OFL.txt).
