    LDA @{param.row}
    STA @{global.pendingRow}
    LDA #1
    STA @{global.rowPending}
    ; half / 2 is the map row. An odd half is the upper tile row.
    LDA @{param.half+1}
    LSR A
    STA $E1
    LDA @{param.half}
    ROR A
    STA $E0
    LDA @{param.half}
    AND #1
    EOR #1
    ASL A
    STA $E2
    JSR route_pointer
    LDA @{global.nametable}
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    STA $E5
    LDA @{param.row}
    AND #$1C
    ASL A
    ORA $E5
    STA @{global.pendingAttribute}
    LDA @{param.row}
    AND #2
    STA $E6
    LDX #0
    LDY #0
terrain_pair:
    LDA ($E0),Y
    STA $E3
    AND #15
    JSR terrain_cell
    LDA $E3
    LSR A
    LSR A
    LSR A
    LSR A
    JSR terrain_cell
    JSR terrain_attribute
    INY
    CPY #8
    BNE terrain_pair
    RTS
terrain_cell:
    CMP #4
    BCC terrain_letter
    LDA #0
terrain_letter:
    ASL A
    ASL A
    ORA $E2
    STA @{global.tileRow},X
    INX
    CLC
    ADC #1
    STA @{global.tileRow},X
    INX
    RTS

; Pack two 16x16 cells into one horizontal nibble, leaving the
; neighboring vertical pair intact in the attribute shadow.
terrain_attribute:
    LDA $E3
    AND #15
    CMP #4
    BCC attr_left
    LDA #0
attr_left:
    STA $E4
    LDA $E3
    LSR A
    LSR A
    LSR A
    LSR A
    CMP #4
    BCC attr_right
    LDA #0
attr_right:
    ASL A
    ASL A
    ORA $E4
    STA $E4
    TXA
    PHA
    TYA
    CLC
    ADC @{global.pendingAttribute}
    TAX
    LDA $E6
    BNE attr_bottom
    LDA @{global.attributeShadow},X
    AND #$F0
    ORA $E4
    JMP attr_store
attr_bottom:
    LDA $E4
    ASL A
    ASL A
    ASL A
    ASL A
    STA $E4
    LDA @{global.attributeShadow},X
    AND #$0F
    ORA $E4
attr_store:
    STA @{global.attributeShadow},X
    PLA
    TAX
    RTS

; E0/E1 contains a map row. Return a pointer to its eight packed bytes.
route_pointer:
    ASL $E0
    ROL $E1
    ASL $E0
    ROL $E1
    ASL $E0
    ROL $E1
    CLC
    LDA $E0
    ADC route_lo
    STA $E0
    LDA $E1
    ADC route_hi
    STA $E1
    RTS
route_lo:
    DB <@{global.route}
route_hi:
    DB >@{global.route}
