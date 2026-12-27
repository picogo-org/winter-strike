wait_ppu_blank:
    ; Reading PPUSTATUS clears the VBlank flag. Test the first read.
    BIT @{global.raw.PPUSTATUS}
    BPL wait_ppu_blank
    RTS
