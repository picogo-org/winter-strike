    PHP
    REP #$10
    SEP #$20
    STZ @{global.raw.NMITIMEN}
    STZ @{global.raw.MDMAEN}
    STZ @{global.raw.HDMAEN}
    LDA #$80
    STA @{global.raw.INIDISP}
    LDA #1
    STA @{global.raw.BGMODE}
    LDA #8
    STA @{global.raw.BG1SC}
    LDA #1
    STA @{global.raw.BG12NBA}
    STZ @{global.raw.OBSEL}
    STZ @{global.raw.MOSAIC}
    STZ @{global.raw.TS}
    STZ @{global.raw.TMW}
    STZ @{global.raw.TSW}
    STZ @{global.raw.CGWSEL}
    STZ @{global.raw.CGADSUB}
    STZ @{global.raw.SETINI}
    LDA #$E0
    STA @{global.raw.COLDATA}
    ; Sprite staging uses the first 64 slots. Park all 128 offscreen at
    ; startup so the unused upper half never participates in PPU evaluation.
    LDX #0
    LDA #240
park_oam:
    STA $1001,X
    INX
    INX
    INX
    INX
    CPX #$0200
    BNE park_oam
    PLP
    RTS
