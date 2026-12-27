    PHP
    SEP #$30
    ; No waitBlank here: callers guarantee safety — commitFrame enters in
    ; VBlank (its own waitBlank) and startMission runs with INIDISP off.
    ; Re-waiting in flushRow waited out the current VBlank and slipped the
    ; row upload a full frame behind the OAM DMA in commitFrame.
    LDA @{global.pendingRow}
    LSR A
    LSR A
    LSR A
    ORA #$08
    STA @{global.raw.VMADDH}
    LDA @{global.pendingRow}
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    STA @{global.raw.VMADDL}
    LDX #0
upload_ground:
    LDA @{global.tileRow},X
    STA @{global.raw.VMDATAL}
    STZ @{global.raw.VMDATAH}
    INX
    CPX #32
    BNE upload_ground
    PLP
    RTS
