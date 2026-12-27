    ; 0: initial blank, 1: visible period seen, 2: next blank seen.
    ; Called between tasks and sprites so a busy frame can use both video
    ; periods without passing over the intermediate VBlank.
    LDA @{global.framePhase}
    BEQ watch_initial
    CMP #1
    BNE watch_done
    BIT @{global.verticalBlank}
    BMI watch_done
    INC @{global.framePhase}
    JMP tickMusic          ; Tick the intermediate video frame.
watch_initial:
    BIT @{global.verticalBlank}
    BPL watch_done
    INC @{global.framePhase}
watch_done:
    RTS
