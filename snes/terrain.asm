    PHP
    REP #$10
    SEP #$20
    LDA @{param.row}
    STA @{global.pendingRow}
    LDA #1
    STA @{global.rowPending}
    ; Convert logical half-row into a packed ROM offset.
    REP #$20
    LDA @{param.half}
    AND #1
    EOR #1
    ASL A
    STA $E2
    LDA @{param.half}
    AND #$FFFE
    ASL A
    ASL A
    TAX
    SEP #$20
    LDY #0
    LDA #8
    STA $E7
terrain_pair:
    LDA @{global.route},X
    STA $E4
    AND #15
    JSR terrain_cell
    LDA $E4
    LSR A
    LSR A
    LSR A
    LSR A
    JSR terrain_cell
    INX
    DEC $E7
    BNE terrain_pair
    BRA terrain_complete
; Skip the private helpers when returning from the public entry.

terrain_cell:
    CMP #4
    BCC terrain_letter
    LDA #0
terrain_letter:
    ASL A
    ASL A
    ORA $E2
    STA @{global.tileRow},Y
    INY
    CLC
    ADC #1
    STA @{global.tileRow},Y
    INY
    RTS

terrain_complete:
    PLP
    RTS
