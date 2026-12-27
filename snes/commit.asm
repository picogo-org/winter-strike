    JSR waitBlank
    PHP
    SEP #$20
    STZ @{global.raw.OAMADDL}
    STZ @{global.raw.OAMADDH}
    STZ @{global.raw.DMAP0}
    LDA #$04
    STA @{global.raw.BBAD0}
    STZ @{global.raw.A1T0L}
    LDA #$10
    STA @{global.raw.A1T0H}
    STZ @{global.raw.A1B0}
    ; Copy both OAM tables in one transfer (512 + 32 bytes).
    LDA #$20
    STA @{global.raw.DAS0L}
    LDA #2
    STA @{global.raw.DAS0H}
    LDA #1
    STA @{global.raw.MDMAEN}
    LDA @{global.rowPending}
    BEQ apply_scroll
    JSR flushRow
apply_scroll:
    STZ @{global.raw.BG1HOFS}
    STZ @{global.raw.BG1HOFS}
    LDA @{global.scroll}
    STA @{global.raw.BG1VOFS}
    STZ @{global.raw.BG1VOFS}
    PLP
    RTS
