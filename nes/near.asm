    ; Inclusive: true when |a-b| <= radius (distance == radius counts).
    ; Callers (main.go near sites: radarOnline, updateHostileFire, home)
    ; pass radii that are now inclusive bounds.
    LDA @{param.a}
    SEC
    SBC @{param.b}
    BCS apple_near_distance
    EOR #$FF
    CLC
    ADC #1
apple_near_distance:
    CMP @{param.radius}
    BEQ apple_near_yes
    BCC apple_near_yes
    LDA #0
    STA @{ret.yes}
    RTS
apple_near_yes:
    LDA #1
    STA @{ret.yes}
    RTS
