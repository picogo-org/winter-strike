    ; Fill the 32x32 BAT with the blank glyph in the menu palette.
    ; Word $1180 = tile $180 (glyphs at VRAM $1800 in main.go initVideo), palette 1;
    ; ties to main.go message() glyph base $1180 -- keep in sync.
    STZ @{global.raw.VDC_SELECT}
    STZ @{global.raw.VDC_DATA_LO}
    STZ @{global.raw.VDC_DATA_HI}
    LDA #2
    STA @{global.raw.VDC_SELECT}
    LDX #0
    LDY #4
clear_bat:
    LDA #$80
    STA @{global.raw.VDC_DATA_LO}
    LDA #$11
    STA @{global.raw.VDC_DATA_HI}
    INX
    BNE clear_bat
    DEY
    BNE clear_bat
    RTS
