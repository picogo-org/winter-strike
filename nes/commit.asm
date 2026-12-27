    ; OAM DMA and one tile row plus its eight attribute bytes fit within an NTSC VBlank.
    JSR waitBlank
    LDA #0
    STA @{global.raw.OAMADDR}
    LDA #7
    STA @{global.raw.OAMDMA}
    LDA @{global.rowPending}
    BEQ restore_scroll
    JSR flushRow
restore_scroll:
    LDA @{global.nametable}
    ORA #$30                    ; 8x16 sprites.
    STA @{global.raw.PPUCTRL}
    LDA #0
    STA @{global.raw.PPUSCROLL}
    LDA @{global.scroll}
    STA @{global.raw.PPUSCROLL}
    RTS
