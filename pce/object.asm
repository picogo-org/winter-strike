    ; SAT entries are eight bytes. Coordinate bias includes the 8px center.
    ; Pattern base #$90<<1 + art*2 ties to sprite VRAM $1200 (tile $120) in main.go initVideo;
    ; SAT itself is at VRAM $0800 (sat.asm). Keep in sync.
    LDA @{param.slot}
    ASL A
    ASL A
    ASL A
    TAX
    LDA @{param.y}
    CLC
    ADC #56
    STA @{global.sat},X
    CLA
    ROL A
    STA @{global.sat+1},X
    LDA @{param.x}
    CLC
    ADC #24
    STA @{global.sat+2},X
    CLA
    ROL A
    STA @{global.sat+3},X
    LDA @{param.art}
    ASL A
    CLC
    ADC #$90
    STA @{global.sat+4},X
    ; SAT+5 contains the pattern high bits.
    LDA #0
    ADC #0
    STA @{global.sat+5},X
    LDA #$80                ; Foreground priority, object palette 0.
    STA @{global.sat+6},X
    RTS
