    ; HuC6280 block transfer alternates the two VDC data ports.
    STZ @{global.raw.VDC_SELECT}
    STZ @{global.raw.VDC_DATA_LO}
    LDA #$08
    STA @{global.raw.VDC_DATA_HI}
    LDA #2
    STA @{global.raw.VDC_SELECT}
    TIA @{global.sat}, @{global.raw.VDC_DATA_LO}, #256
    RTS
