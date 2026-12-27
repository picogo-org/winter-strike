    PHP
    SEP #$30
    JSR waitBlank
    LDA @{param.row}
    LSR A
    LSR A
    LSR A
    ORA #$08
    STA @{global.raw.VMADDH}
    LDA @{param.row}
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    STA @{global.raw.VMADDL}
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
    STA @{global.raw.VMDATAL}
    LDA #4
    STA @{global.raw.VMDATAH}
    INX
    DEY
    BNE message_low
    BRA message_done
message_high:
    LDA @{global.messages+256},X
    STA @{global.raw.VMDATAL}
    LDA #4
    STA @{global.raw.VMDATAH}
    INX
    DEY
    BNE message_high
message_done:
    PLP
    RTS
