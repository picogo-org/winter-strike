    LDA @{param.row}
    STA $E0
    LDA @{param.row+1}
    STA $E1
    JSR route_pointer
    LDY #0
    LDA #8
    STA $E2
spawn_pair:
    LDA ($E0),Y
    STA $E3
    AND #15
    JSR spawn_cell
    LDA $E3
    LSR A
    LSR A
    LSR A
    LSR A
    JSR spawn_cell
    INY
    CPY #8
    BNE spawn_pair
    RTS

spawn_cell:
    CMP #4
    BCC spawn_next_column
    LDX #0
spawn_slot:
    PHA
    LDA @{global.enemyKind},X
    BEQ spawn_here
    PLA
    INX
    CPX #10
    BNE spawn_slot
    JMP spawn_next_column
spawn_here:
    PLA
    STA @{global.enemyKind},X
    LDA $E2
    STA @{global.enemyX},X
    LDA #1
    STA @{global.enemyY},X
    LDA #0
    STA @{global.enemyClock},X
spawn_next_column:
    CLC
    LDA $E2
    ADC #16
    STA $E2
    RTS
