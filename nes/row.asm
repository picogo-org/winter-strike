    LDA @{global.nametable}
    ASL A
    ASL A
    STA $E0
    LDA @{global.pendingRow}
    LSR A
    LSR A
    LSR A
    ORA $E0
    ORA #$20
    STA @{global.raw.PPUADDR}
    LDA @{global.pendingRow}
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    STA @{global.raw.PPUADDR}
    LDX #0
upload_ground:
    LDA @{global.tileRow},X
    STA @{global.raw.PPUDATA}
    INX
    CPX #32
    BNE upload_ground
    ; Eight adjacent attribute bytes describe this 32-tile row.
    LDA $E0
    ORA #$23
    STA @{global.raw.PPUADDR}
    LDX @{global.pendingAttribute}
    TXA
    AND #$3F
    ORA #$C0
    STA @{global.raw.PPUADDR}
    LDY #8
upload_attributes:
    LDA @{global.attributeShadow},X
    STA @{global.raw.PPUDATA}
    INX
    DEY
    BNE upload_attributes
    RTS
