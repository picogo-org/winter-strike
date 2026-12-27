    ; Advance the ten enemy slots and emit at most one active SAM missile.
    ; Enemy-kind contract: kinds 4 radar, 5 SAM, 6 gun, 7 plane, matching
    ; entities RMGP order in assets/level.yaml and art IDs 1-4 (kind-3)
    ; in assets/sprites.txt / draw.asm. Keep all three in sync.
    LDX #0
enemy_next:
    LDA @{global.enemyKind},X
    BNE enemy_present
    JMP enemy_advance
enemy_present:
    INC @{global.enemyY},X
    CMP #7
    BNE enemy_check_edge
    INC @{global.enemyY},X
enemy_check_edge:
    LDY @{global.enemyY},X
    CPY #224
    BCC enemy_inside
    LDA #0
    STA @{global.enemyKind},X
    BEQ enemy_advance
enemy_inside:
    CMP #5
    BEQ enemy_sam
    BCC enemy_advance
    CMP #7
    BNE enemy_gun_clock
    LDA @{global.frame}
    LSR A
    BCS enemy_gun_clock
    LDA @{global.enemyX},X
    CMP #128
    BCS enemy_drift_left
    INC @{global.enemyX},X
    JMP enemy_gun_clock
enemy_drift_left:
    DEC @{global.enemyX},X
enemy_gun_clock:
    INC @{global.enemyClock},X
    LDA @{global.enemyClock},X
    CMP #51
    BNE enemy_try_fire
    LDA #0
    STA @{global.enemyClock},X
    BEQ enemy_advance
enemy_try_fire:
    CMP #20
    BNE enemy_advance
    LDY #0
enemy_bullet_slot:
    LDA @{global.bulletY},Y
    BEQ enemy_fire
    INY
    CPY #6
    BCC enemy_bullet_slot
    BCS enemy_advance
enemy_fire:
    LDA @{global.enemyX},X
    STA @{global.bulletX},Y
    LDA @{global.enemyY},X
    STA @{global.bulletY},Y
    JMP enemy_advance

enemy_sam:
    ; Launch once the SAM has reached the radar row or passed it (>=76),
    ; not only on the exact frame Y==76 — a one-frame gate permanently
    ; loses the launch if radar/missile state is not ready that frame.
    CPY #76
    BCC enemy_advance
    LDA @{global.missileY}
    BNE enemy_advance
    LDY #0
enemy_check_radar:
    LDA @{global.enemyKind},Y
    CMP #4
    BNE enemy_next_radar
    ; A radar may be one tick behind if it occupies a later slot. Once it
    ; has reached the launch row (>=75) it stays eligible until it leaves
    ; the screen (kind cleared at the Y>=224 edge check), so a SAM that
    ; arrives a frame late still fires instead of missing its only chance.
    LDA @{global.enemyY},Y
    CMP #75
    BCC enemy_next_radar
    LDA @{global.enemyX},X
    STA @{global.missileX}
    LDA #76
    STA @{global.missileY}
    JMP enemy_advance
enemy_next_radar:
    INY
    CPY #10
    BCC enemy_check_radar
enemy_advance:
    INX
    CPX #10
    BEQ enemy_done
    JMP enemy_next
enemy_done:
    RTS
