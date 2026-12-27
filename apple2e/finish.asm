    ; The page stays on screen across two video frames. watchFrame
    ; ticks music when it sees the intermediate VBlank. If it missed
    ; that VBlank, wait for it here and tick before the final wait.
    JSR watchFrame
    LDA @{global.framePhase}
    CMP #2
    BEQ finish_flip
    JSR waitFrame
    JSR tickMusic
finish_flip:
    JMP waitFrame
