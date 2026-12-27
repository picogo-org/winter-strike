    ; Wait for the start of a fresh VBlank, even when already in one
    ; (hence callers such as finish.asm can wait twice in a row by design).
wait_visible:
    BIT @{global.verticalBlank}
    BPL wait_visible
wait_blank:
    BIT @{global.verticalBlank}
    BMI wait_blank
    RTS
