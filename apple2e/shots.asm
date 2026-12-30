    ; X = projectile index, Y = enemy index. Compare unsigned windows
    ; centered on the projectile. Use explicit bounds at the screen edges.
    LDX #0
shot_next:
    LDA @{global.shotY},X
    BEQ shot_advance
    CMP #11
    BCC shot_remove
    SEC
    SBC #10
    STA @{global.shotY},X
    STA $E0
    LDA @{global.shotX},X
    STA $E1

    ; Command post begins at routeEnd - bossApproach = $1540-176 = $1490
    ; (travel high $14, low $90 below). Literal kept in sync with
    ; bossApproach in main.go and the same check in draw.asm; change all
    ; three together (grep for 1490 / bossApproach).
    LDA @{global.bossHP}
    BEQ shot_enemies
    LDA @{global.travel+1}
    CMP #$14
    BCC shot_enemies
    BNE shot_target_bounds
    LDA @{global.travel}
    CMP #$90
    BCC shot_enemies
shot_target_bounds:
    LDA $E0
    CMP #39
    BCC shot_enemies
    CMP #58
    BCS shot_enemies
    ; Boss hitbox (y 39..57, x 102..154) is intentionally forgiving vs the
    ; drawn art (strips centered x=112/128/144 at y=48 in sprites.asm/draw.asm):
    ; grazes on the art edges miss. Bounds literals are kept in sync by
    ; prodemo/tools/check-level.sh (39/58/102/155 in shot_target_bounds).
    LDA $E1
    CMP #102
    BCC shot_enemies
    CMP #155
    BCS shot_enemies
    DEC @{global.bossHP}
    JMP shot_remove

shot_enemies:
    LDY #0
shot_scan:
    LDA @{global.enemyKind},Y
    BEQ shot_next_enemy
    LDA @{global.enemyY},Y
    SEC
    SBC $E0
    BCS shot_y_distance
    EOR #$FF
    ADC #1
shot_y_distance:
    CMP #9
    BCS shot_next_enemy
    LDA @{global.enemyX},Y
    SEC
    SBC $E1
    BCS shot_x_distance
    EOR #$FF
    ADC #1
shot_x_distance:
    CMP #9
    BCS shot_next_enemy
    LDA #0
    STA @{global.enemyKind},Y
shot_remove:
    LDA #0
    STA @{global.shotY},X
    JMP shot_advance
shot_next_enemy:
    INY
    CPY #10
    BCC shot_scan
shot_advance:
    INX
    CPX #6
    BEQ shots_done
    JMP shot_next
shots_done:
    RTS
