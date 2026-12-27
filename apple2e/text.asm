    LDA #0
    STA @{global.raw.RAMReadMain}
    STA @{global.raw.RAMWriteMain}
    STA @{global.raw.Columns40}
    STA @{global.raw.AltCharsetOff}
    BIT @{global.raw.Page1}
    BIT @{global.raw.TextOn}
    LDX #0
    LDA #$A0
clear_text:
    STA $0400,X
    STA $0500,X
    STA $0600,X
    STA $0700,X
    INX
    BNE clear_text
    RTS
