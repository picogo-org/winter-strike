# Winter Strike for Apple IIe

Fly a stealth fighter through enemy territory. Take out the radar to prevent the surface-to-air missile launchers on the same map row from firing, dodge straight-line fire from anti-aircraft guns and enemy fighters, and destroy the command post. The game preserves the single, roughly three-minute stage. The Apple IIe's 280x192 HGR mode displays the fighter, enemies, projectiles, and hull indicator during play.

- Press **Enter** to start or retry.
- Move with **WASD** or the **arrow keys**.
- Press **Z** or **Space** to toggle autofire. It starts enabled on each run.
- The five pips in the upper-left corner show remaining hull strength.

## Running and building

Run the generated disk image from the repository root. MAME requires the Apple IIe and Disk II controller ROMs. Or, you can use another emulator, such as AppleWin.

```sh
mame apple2e -flop1 winter-strike/apple2e/winter-strike.po
```

Install [picogo](https://picogo.org) and make sure it is on `PATH`. The build also uses Go to generate Apple IIe graphics.

> **Fresh clone:** run `tools/build.sh` (or `tools\build.bat`) once first - it generates the gitignored assets under `assets/` (route/messages/AY) and the disk image; there are no prebuilt binaries in a fresh clone. The HGR sprite bitmaps under `assets/` are tracked in the repository, so `go run ./tools` is only needed after editing the sprite drawings.

The build scripts run `picogo tidy` to fetch the [GitHub Apple IIe package](https://github.com/picogo-org/package/tree/979a650057299c8309f3146820e1c1393e78dde7/apple2e) pinned in `picogo.yaml`. Package sync uses Git and network access. Git ignores the installed `picogo_pkg/` directory.

```sh
./tools/build.sh
```

In Windows Command Prompt, run the batch file.

```bat
tools\build.bat
```

Run `./tools/clean.sh` on Unix or `tools\clean.bat` in Windows Command Prompt to remove the build outputs.

## Regenerate the HGR assets

Regenerate after editing the [sprite drawings](assets/sprites.txt), or [fighter design](assets/ship.txt). Each drawing in `sprites.txt` is 14x12 pixels and uses `.` for transparent pixels and `1`-`F` for pen values. The generation script requires Go and produces the HGR sprites, sprite metadata, and coordinate tables.

```sh
go run ./tools
./tools/build.sh
```

```bat
go run ./tools && tools\build.bat
```

To apply edits to the [level map](assets/level.txt), [level configuration](assets/level.yaml), or [messages](assets/messages.yaml), run the build script directly.

The converter generates four sets of HGR sprite bitmaps at horizontal offsets of 0, 2, 4, and 6 pixels, with alignment precomputed for even and odd HGR byte columns. The fighter moves two pixels per horizontal update. The renderer alternates between two HGR pages and clears only the areas occupied by sprites from the last time it used the back page. Sprite drawing, enemy updates, and projectile collisions use local 6502 assembly via `//picogo:asm`. The title and results screens use the Apple IIe's 40-column text mode.

## Mockingboard soundtrack

The soundtrack uses the first 32 measures of the first movement of Vivaldi's *Winter* from the local `assets/winter.mid`. The build scripts call `picogo midi2score` to convert the MIDI directly into five-voice stereo events for two AY chips, assigning tracks in the order #1, #5, #2, #3, #4. The AY chips generate square waves. During playback, the Apple IIe `pro` driver writes to the 6522 VIA registers in slot 4. Music updates once per VBlank to preserve one-frame gaps between fast notes. The soundtrack loops on the title screen, during play, and on the results screen. The game is playable in silence without a sound card.

The build writes `assets/winter.ay` from the local MIDI.

## Credits

The soundtrack uses the [Mutopia edition](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=351), available under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).
