# Winter Strike for SNES

Fly a stealth fighter through enemy territory. Destroy the radar to prevent surface-to-air missile launches, dodge straight-line fire from anti-aircraft guns and enemy fighters, and take out the command post. The game preserves the single, roughly three-minute stage from the PC Engine version.

- Move with the **D-pad**.
- Hold **A** or **B** to fire.
- Press **A**, **B**, or **Start** to begin or retry.
- The five pips in the upper-left corner show remaining hull strength.

## Running and building

Run the generated NTSC HiROM cartridge image.

```sh
mame snes -cart winter-strike.sfc
```
Or, you can use other emulators such as Mesen.


Install [picogo](https://picogo.org) and make sure it is on `PATH`. The build scripts generate assets under `assets/` before packing.

The build scripts run `picogo tidy` to fetch the [GitHub SNES package](https://github.com/picogo-org/package/tree/979a650057299c8309f3146820e1c1393e78dde7/snes) pinned in `picogo.yaml`. The build needs a current `picogo` binary, Git and network access for package sync. Git ignores the installed `picogo_pkg/` directory and generated assets.

> **Fresh clone:** run `tools/build.sh` (or `tools\build.bat`) once first - it generates the gitignored assets under `assets/` (route/messages/CHR/palette/SPC) and the ROM; there are no prebuilt binaries in a fresh clone.

```sh
./tools/build.sh
```

In Windows Command Prompt, run the batch file.

```bat
tools\build.bat
```

Run `./tools/clean.sh` on Unix or `tools\clean.bat` in Windows Command Prompt to remove the build outputs.

## Edit assets

Rebuild after editing the local [level map](assets/level.txt), the SNES [background and font](assets/background.yaml), or the SNES [sprites](assets/objects.yaml). The scripts call `picogo yaml2chr` for the CHR files. The scripts pack the map with `picogo yaml2level` and [level.yaml](assets/level.yaml). The scripts use `picogo yaml2pal` to convert [palette.yaml](assets/palette.yaml) into `assets/palette.bin`. The scripts pack [messages.yaml](assets/messages.yaml) with `picogo packmsg`.

The game uses a Mode 1 4bpp background. The player's fighter and enemies use 16x16 sprites, while standard projectiles and the hull indicator use 8x8 sprites. The renderer parks unused OAM entries offscreen and limits sprite tiles within each eight-scanline band to prevent partially drawn sprites in crowded scenes. Local 65816 assembly routines handle map decoding, sprite setup, collisions, and tile uploads and OAM DMA during VBlank.

## Soundtrack

The build scripts call `picogo midi2score --format snes-spc` to take the first 32 measures of the first movement of Vivaldi's *Winter* directly from the local `assets/winter.mid`. It assigns tracks in the order #1, #5, #2, #3, #4. The SPC700 independently loops the five-voice stereo arrangement. A softened sawtooth BRR waveform approximates bowed strings, and the DSP applies roughly 4 ms of fade-in and fade-out to each note.

The build generates `assets/winter-spc-data.bin` with the BRR sample and score. The `pro` package assembles the [SPC700 player](https://github.com/picogo-org/package/blob/979a650057299c8309f3146820e1c1393e78dde7/snes/pro/spc.asm) with `hetasm`, and the game embeds the data with `//picogo:embed`. At boot, `pro.PlayMidi(spcData)` uploads the two blocks in order and starts the SPC700.

## Credits

The soundtrack uses the [Mutopia edition](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=351), available under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

The text glyphs come from Press Start 2P. [SIL Open Font License](assets/OFL.txt).
