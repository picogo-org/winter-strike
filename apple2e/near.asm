    ; Exclusive: true iff |a-b| < radius (like PCE near.asm; NES is inclusive <=).
    ; Callers in main.go pass radius = intended inclusive tolerance + 1.
    LDA @{param.a}
    SEC
    SBC @{param.b}
    BCS apple_near_distance
    EOR #$FF
    CLC
    ADC #1
apple_near_distance:
    ; Guard the 8-bit wrap: distances >=128 (e.g. true distance 250 wraps
    ; to 6 above) are never "near" for any sane radius (<128).
    CMP #128
    BCS apple_near_no
    CMP @{param.radius}
    BCC apple_near_yes
    LDA #0
    STA @{ret.yes}
    RTS
apple_near_no:
    LDA #0
    STA @{ret.yes}
    RTS
apple_near_yes:
    LDA #1
    STA @{ret.yes}
    RTS
