    JSR waitBlank
    LDA #0
    STA @{global.raw.PPUMASK}
    STA @{global.raw.PPUCTRL}
    LDX #0
clear_attribute_shadow:
    STA @{global.attributeShadow},X
    INX
    BPL clear_attribute_shadow
    LDA #$20
    JSR blank_table
    LDA #$24
    JSR blank_table
    LDA #$28
    JSR blank_table
    LDA #$2C
blank_table:                ; A = nametable page high byte ($20/$24/$28/$2C)
    STA @{global.raw.PPUADDR}
    LDA #0
    STA @{global.raw.PPUADDR}
    LDA #$20
    LDX #3
    LDY #0
blank_page:
    STA @{global.raw.PPUDATA}
    INY
    BNE blank_page
    DEX
    BNE blank_page
blank_tail:
    STA @{global.raw.PPUDATA}
    INY
    CPY #192
    BNE blank_tail
    LDA #0
blank_attributes:
    STA @{global.raw.PPUDATA}
    INY
    BNE blank_attributes
    RTS
