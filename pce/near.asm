    ; Exclusive: true iff |a-b| < radius (CMP+ROL below); callers pass
    ; radius = intended inclusive tolerance + 1. NES near.asm is inclusive.
    ; Unsigned absolute distance without wrapped coordinates on screen edges.
    LDA @{param.a}
    SEC
    SBC @{param.b}
    BCS near_distance
    EOR #$FF
    INC A
near_distance:
    CMP @{param.radius}
    CLA
    ROL A
    EOR #1
    STA @{ret.yes}
    RTS
