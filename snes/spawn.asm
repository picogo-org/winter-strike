    PHP
    REP #$30
    LDA @{param.row}
    ASL A
    ASL A
    ASL A
    TAX
    SEP #$20
    LDY #8
    LDA #8
    STA $E2
spawn_pair:
    LDA @{global.route},X
    STA $E4
    AND #15
    JSR spawn_cell
    LDA $E4
    LSR A
    LSR A
    LSR A
    LSR A
    JSR spawn_cell
    INX
    DEY
    BNE spawn_pair
    BRA spawn_complete
; Skip the private helpers when returning from the public entry.

spawn_cell:
    CMP #4
    BCC spawn_next_column
    PHX
    LDX #0
spawn_slot:
    PHA
    LDA @{global.enemyKind},X
    BEQ spawn_here
    PLA
    INX
    CPX #10
    BNE spawn_slot
    BRA spawn_restore
spawn_here:
    PLA
    STA @{global.enemyKind},X
    LDA $E2
    STA @{global.enemyX},X
    LDA #1
    STA @{global.enemyY},X
    STZ @{global.enemyClock},X
spawn_restore:
    PLX
spawn_next_column:
    CLC
    LDA $E2
    ADC #16
    STA $E2
    RTS

spawn_complete:
    PLP
    RTS
