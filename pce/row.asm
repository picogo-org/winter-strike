    ; BAT is 32 tiles wide at VRAM word zero. The HI=1 byte below selects
    ; tile block 256 (bit 8 of the tile number); palette is zero (bits 12-15).
    ; VRAM map (main.go initVideo): BAT $0000, SAT $0800, tiles $1000, sprites $1200, glyphs $1800.
    STZ @{global.raw.VDC_SELECT}
    LDA @{param.row}
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    STA @{global.raw.VDC_DATA_LO}
    LDA @{param.row}
    LSR A
    LSR A
    LSR A
    STA @{global.raw.VDC_DATA_HI}
    LDA #2
    STA @{global.raw.VDC_SELECT}
    LDX #0
write_ground:
    LDA @{global.tileRow},X
    STA @{global.raw.VDC_DATA_LO}
    LDA #1
    STA @{global.raw.VDC_DATA_HI}
    INX
    CPX #32
    BNE write_ground
    RTS
