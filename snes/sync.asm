    PHP
    SEP #$20
visible_phase:
    BIT @{global.raw.HVBJOY}
    BMI visible_phase
vblank_phase:
    BIT @{global.raw.HVBJOY}
    BPL vblank_phase
    PLP
    RTS
