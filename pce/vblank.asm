    ; Same VDC status polling as toy; CR keeps VBlank enabled.
    LDA #$20
wait_blank:
    BIT @{global.raw.VDC_SELECT}
    BEQ wait_blank
    RTS
