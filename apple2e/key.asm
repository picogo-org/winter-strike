    LDA @{global.raw.KeyboardData}
    BMI key_pending
    LDA #0
    JMP key_done
key_pending:
    BIT @{global.raw.KeyboardStrobe}
    ; Apple IIe arrow keys set bit 7: $88 left, $8A down, $8B up, $95 right.
    ; Masking bit 7 yields Ctrl-H/J/K/U (8/10/11/21) that readControls expects.
    CMP #$80
    BCC key_letter
    AND #$7F
    JMP key_done
key_letter:
    AND #$7F
    CMP #$61
    BCC key_done
    CMP #$7B
    BCS key_done
    AND #$DF
key_done:
    STA @{ret.key}
    RTS
