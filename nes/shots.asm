    ; X = projectile index, Y = enemy index. Compare unsigned windows
    ; centered on the projectile. Use explicit bounds at the screen edges.
    LDX #0
shot_next:
    LDA @{global.shotY},X
    BEQ shot_advance
    CMP #7
    BCC shot_remove
    SEC
    SBC #6
    STA @{global.shotY},X
    STA $E0
    LDA @{global.shotX},X
    STA $E1

    ; Boss active when travel >= routeEnd-bossApproach in main.go
    ; (routeEnd=$1540 at main.go:19, bossApproach=176 at main.go:23,
    ; threshold $1490): $14 is the high byte and $90 the low byte.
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
    ; Boss hitbox (y 39..57, x 102..154) is intentionally smaller than
    ; the sprite footprint drawn in sprites.asm (three 16px-wide strips
    ; centered at x=112/128/144, i.e. x 104..159 after the 8px inset, at
    ; y=48): shots grazing the art edges miss, giving a forgiving target.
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
    ; CMP #9 + BCS: hit iff |dy| <= 8 (17x17 box). Intentionally one tighter
    ; than near()'s inclusive-radius convention — do not "align" blindly.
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
    CPY #10 ; enemyCount (main.go:16 / enemyKind[10] main.go:30)
    BCC shot_scan
shot_advance:
    INX
    CPX #6 ; shotCount (main.go:17 / shotX,shotY[6] main.go:31)
    BEQ shots_done
    JMP shot_next
shots_done:
    RTS
