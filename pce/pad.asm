    ; Toy controller scan, extended to retain Select and Run.
    LDA #1
    STA @{global.raw.JOYPAD}
    LDA #3
    STA @{global.raw.JOYPAD}
    LDA #1
    STA @{global.raw.JOYPAD}
    NOP
    NOP
    NOP
    NOP
    NOP
    LDA @{global.raw.JOYPAD}
    EOR #$FF
    AND #$0F
    STA @{ret.buttons}
    STZ @{global.raw.JOYPAD}
    NOP
    NOP
    NOP
    NOP
    NOP
    LDA @{global.raw.JOYPAD}
    EOR #$FF
    AND #$0F
    ASL A
    ASL A
    ASL A
    ASL A
    ORA @{ret.buttons}
    STA @{ret.buttons}
    RTS
