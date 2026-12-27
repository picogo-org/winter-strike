    ; Zeroing SAT Y ($sat+0/1) hides the slot: Y=0 is above the visible area
    ; (object.asm adds the +56 bias, so only a staged object() gets on-screen Y).
    LDA @{param.slot}
    ASL A
    ASL A
    ASL A
    TAX
    STZ @{global.sat},X
    STZ @{global.sat+1},X
    RTS
