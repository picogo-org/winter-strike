    ; Main RAM, standard 40-column HGR, two graphics pages.
    LDA #0
    STA @{global.raw.Store80Off}
    STA @{global.raw.RAMReadMain}
    STA @{global.raw.RAMWriteMain}
    STA @{global.raw.Columns40}
    BIT $C05F                 ; Read $C05F (double-hires/graphics off) to disable double graphics if previously enabled.
    STA $E0
    LDA #$20
    STA $E1
    LDY #0
    LDA #0
clear_hgr_page:
    STA ($E0),Y
    INY
    BNE clear_hgr_page
    INC $E1
    LDX $E1
    CPX #$60
    BNE clear_hgr_page
    LDA #0
    STA @{global.oldCount}
    STA @{global.oldCount+1}
    LDA #1
    STA @{global.page}
    BIT @{global.raw.Page1}
    BIT @{global.raw.MixedOff}
    BIT @{global.raw.HiRes}
    BIT @{global.raw.TextOff}
    RTS
