    ; Serial order A, B, Select, Start, Up, Down, Left, Right.
    LDA #1
    STA @{global.raw.JOY1}
    LDA #0
    STA @{global.raw.JOY1}
    LDX #8
read_nes_pad:
    LDA @{global.raw.JOY1}
    LSR A
    ROL @{ret.buttons}
    DEX
    BNE read_nes_pad
    ; Remap to the game layout: U, R, D, L, A, B, Select, Start.
    ; Remap the two nibbles independently.
    LDA @{ret.buttons}
    AND #15
    TAX
    LDA pad_directions,X
    STA $E0
    LDA @{ret.buttons}
    LSR A
    LSR A
    LSR A
    LSR A
    TAX
    LDA pad_high,X
    ORA $E0
    STA @{ret.buttons}
    RTS
pad_directions:
    DB 0,2,8,10,4,6,12,14,1,3,9,11,5,7,13,15
pad_high:
    DB 0,128,64,192,32,160,96,224,16,144,80,208,48,176,112,240
