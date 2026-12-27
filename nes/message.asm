    LDA @{param.row}
    LSR A
    LSR A
    LSR A
    ORA #$20
    STA @{global.raw.PPUADDR}
    LDA @{param.row}
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    STA @{global.raw.PPUADDR}
    LDA @{param.line}
    AND #7
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    TAX
    LDY #32
    LDA @{param.line}
    CMP #8
    BCS message_high
message_low:
    LDA @{global.messages},X
    STA @{global.raw.PPUDATA}
    INX
    DEY
    BNE message_low
    RTS
message_high:
    LDA @{global.messages+256},X
    STA @{global.raw.PPUDATA}
    INX
    DEY
    BNE message_high
    RTS
