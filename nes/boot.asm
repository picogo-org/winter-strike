    SEI
    LDA #0
    STA @{global.raw.PPUCTRL}
    STA @{global.raw.PPUMASK}
    BIT @{global.raw.PPUSTATUS}
    JSR waitBlank
    JSR waitBlank

    LDA #$3F
    STA @{global.raw.PPUADDR}
    LDA #0
    STA @{global.raw.PPUADDR}
    LDX #0
load_palette:
    LDA @{global.palette},X
    STA @{global.raw.PPUDATA}
    INX
    CPX #32
    BNE load_palette
    RTS
