    ; Exclusive: true iff |a-b| < radius (CMP+ROL below). Callers pass
    ; radius = intended inclusive tolerance + 1 (e.g. radarOnline). NES
    ; near.asm is inclusive <= instead — keep call-site radii in sync
    ; with this port's convention when porting near() call sites.
    PHP
    SEP #$30
    LDA @{param.a}
    SEC
    SBC @{param.b}
    BCS apple_near_distance
    EOR #$FF
    CLC
    ADC #1
apple_near_distance:
    CMP @{param.radius}
    LDA #0
    ROL A
    EOR #1
    STA @{ret.yes}
    PLP
    RTS
