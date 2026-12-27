    JSR waitBlank
    PHP
    REP #$10
    SEP #$20
    LDA #$80
    STA @{global.raw.INIDISP}
    STZ @{global.raw.VMADDL}
    LDA #8
    STA @{global.raw.VMADDH}
    LDX #1024
    LDA #$20
clear_map:
    STA @{global.raw.VMDATAL}
    STZ @{global.raw.VMDATAH}
    DEX
    BNE clear_map
    PLP
    RTS
