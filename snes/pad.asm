    PHP
    SEP #$30
    LDA #1
    STA @{global.raw.JOYWR}
    STZ @{global.raw.JOYWR}
    LDX #8
read_gamepad:
    LDA @{global.raw.JOYA}
    LSR A
    ROL @{ret.buttons}
    DEX
    BNE read_gamepad
    ; First byte (after 8 ROLs) bits 7..0 = B Y Select Start Up Down Left Right.
    LDA @{global.raw.JOYA}
    LSR A
    LDA #0
    BCC pad_no_a
    ORA #$80
pad_no_a:
    STA $E1                     ; A flag ($80), applied after pad_buttons decode.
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
    LDA pad_buttons,X
    ORA $E1
    ORA $E0
    STA @{ret.buttons}
    PLP
    RTS
pad_directions:
    DB 0,2,8,10,4,6,12,14,1,3,9,11,5,7,13,15
    ; Index = B,Y,Select,Start (bits 3..0). Start->$10, B->$20; A ($80) ORed above.
pad_buttons:
    DB 0,$10,0,$10,0,$10,0,$10,$20,$30,$20,$30,$20,$30,$20,$30
