    LDX @{param.row}
    LDA menu_low,X
    STA $E0
    LDA menu_high,X
    STA $E1
    ; Tied to packmsg output (tools/build.sh/bat verify 416 bytes =
    ; 13 lines x 32 columns): lines 0-7 and 8-12 fit in separate 256-byte spans.
    LDA @{param.line}
    AND #7
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    TAX
    LDY #0
    LDA @{param.line}
    CMP #8
    BCS menu_upper
menu_lower:
    LDA @{global.messages},X
    STA ($E0),Y
    INX
    INY
    CPY #32
    BNE menu_lower
    RTS
menu_upper:
    LDA @{global.messages+256},X
    STA ($E0),Y
    INX
    INY
    CPY #32
    BNE menu_upper
    RTS
menu_low:
    DB $04,$84,$04,$84,$04,$84,$04,$84
    DB $2C,$AC,$2C,$AC,$2C,$AC,$2C,$AC
    DB $54,$D4,$54,$D4,$54,$D4,$54,$D4
menu_high:
    DB 4,4,5,5,6,6,7,7
    DB 4,4,5,5,6,6,7,7
    DB 4,4,5,5,6,6,7,7
