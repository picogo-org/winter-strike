    PHP
    SEP #$30
    LDA #0
    STA $E3
    LDX #31
reset_size_table:
    STZ $1200,X
    STZ $1220,X
    DEX
    BPL reset_size_table
    LDA @{global.immunity}
    AND #4
    BNE start_enemies
    LDX @{global.jetX}
    LDY @{global.jetY}
    LDA #0
    JSR draw_object

start_enemies:
    LDA #0
    STA $E9
draw_enemy:
    LDX $E9
    LDA @{global.enemyKind},X
    BEQ draw_next_enemy
    SEC
    SBC #3
    LDY @{global.enemyY},X
    PHA
    LDA @{global.enemyX},X
    TAX
    PLA
    JSR draw_object
draw_next_enemy:
    INC $E9
    LDA $E9
    CMP #10
    BCC draw_enemy

    LDY @{global.missileY}
    BEQ draw_target
    LDX @{global.missileX}
    LDA #7
    JSR draw_object

draw_target:
    ; Command post begins at routeEnd - bossApproach (176) = $1490 (levelHeight/levelOpeningRows in main.go). Bounds #10 = enemyCount, #6 = shotCount/bulletCount.
    LDA @{global.bossHP}
    BEQ start_projectiles
    LDA @{global.travel+1}
    CMP #$14
    BCC start_projectiles
    BNE draw_target_art
    LDA @{global.travel}
    CMP #$90
    BCC start_projectiles
draw_target_art:
    LDX #128
    LDY #48
    LDA #8
    JSR draw_object
    LDX #112
    LDY #48
    LDA #9
    JSR draw_object
    LDX #144
    LDY #48
    LDA #9
    JSR draw_object
start_projectiles:
    LDA #0
    STA $E9
draw_projectiles:
    LDX $E9
    LDY @{global.shotY},X
    BEQ draw_hostile
    LDA @{global.shotX},X
    TAX
    LDA #5
    JSR draw_object
draw_hostile:
    LDX $E9
    LDY @{global.bulletY},X
    BEQ draw_next_projectile
    LDA @{global.bulletX},X
    TAX
    LDA #6
    JSR draw_object
draw_next_projectile:
    INC $E9
    LDA $E9
    CMP #6
    BCC draw_projectiles

draw_pips:
    LDA #0
    STA $E9
draw_pip:
    LDX $E9
    CPX @{global.hull}
    LDA #10
    BCC pip_glyph
    CLC
    ADC #1
pip_glyph:
    PHA
    LDA pip_x,X
    TAX
    PLA
    LDY #10
    JSR draw_object
    INC $E9
    LDA $E9
    CMP #5
    BCC draw_pip

draw_complete:
    LDX $E3
    LDA #240
hide_objects:
    STA $1001,X
    INX
    INX
    INX
    INX
    BNE hide_objects
    JMP sprites_done

; A=art index, X/Y=center. Narrow shots and pips use 8x8 hardware objects.
; Conservatively count each whole sprite in its covered eight-line bands.
; A full strip is dropped before the PPU can cut off one of its tiles.
draw_object:
    STA $E5                     ; Art ID.
    STX $E4                     ; World X.
    STY $EC                     ; World Y (center), needed for top-clip test.
    TYA
    LDY $E5
    SEC
    SBC obj_y_offset,Y
    STA $E1                     ; OAM Y, which can wrap at the upper edge.
    LDA obj_half_width,Y
    LSR A
    LSR A
    STA $E6                     ; Number of 8-pixel slivers per scanline.
    LDA obj_height_minus_one,Y
    STA $EA                     ; Height-1, kept for the clipped-top case below.
    CLC
    ADC $E1
    STA $E8                     ; Wrapped bottom scanline (pre-clamp).
    LDA $E1
    CMP #224
    BCC budget_visible_top
    ; $E1>=224 means the top is at/below the screen bottom, OR it wrapped
    ; from a slightly negative top < 0. Distinguish via Y < y_offset:
    ; if center Y >= offset there was no borrow, so the sprite is below
    ; the screen -> reject. Otherwise it clips at the top: first band 0,
    ; visible bottom = height-1 - (offset-Y); reject if that is negative.
    LDY $E5
    LDA $EC
    CMP obj_y_offset,Y
    BCS reject_tramp
    LDA obj_y_offset,Y
    SEC
    SBC $EC
    STA $EB                     ; Pixels above the screen.
    LDA $EA
    CMP $EB
    BCC reject_tramp
    LDA #0
    STA $E7                     ; First band: clamped to 0, always initialized.
    LDA $EA
    SEC
    SBC $EB
    STA $E8                     ; Visible bottom scanline (no 8-bit wrap).
    LDA $E8
    BRA budget_last_band
budget_visible_top:
    LSR A
    LSR A
    LSR A
    STA $E7                     ; First band (0..27 since $E1<224).
    LDA $E8
    CMP #224
    BCC budget_last_band
    LDA #223
budget_last_band:
    LSR A
    LSR A
    LSR A
    INC A
    STA $E8                     ; Last band + 1 (exclusive), clamped <= 28.
    LDA $E7
    CMP $E8
    BCS reject_tramp
check_sprite_budget:
    LDX $E7                     ; Band index always initialized before budget loops.
check_sprite_budget_body:
    LDA $1220,X
    CLC
    ADC $E6
    CMP #33 ; Reject only when >32 tiles (CMP #33/BCS allows exactly 32, the HW limit).
    BCS object_rejected
    INX
    CPX $E8
    BCC check_sprite_budget_body
    LDX $E7
reserve_sprite_budget:
    LDA $1220,X
    CLC
    ADC $E6
    STA $1220,X
    INX
    CPX $E8
    BCC reserve_sprite_budget
    BRA draw_sprite_body
reject_tramp:
    JMP object_rejected
draw_sprite_body:
    LDY $E5
    LDA $E4
    SEC
    SBC obj_half_width,Y
    LDX $E3
    STA $1000,X
    LDA $E1
    STA $1001,X
    LDA obj_tile,Y
    STA $1002,X
    LDA #$30
    STA $1003,X
    LDA $E6
    CMP #2
    BNE draw_next_slot
    TXA
    LSR A
    LSR A
    AND #3
    TAY
    TXA
    LSR A
    LSR A
    LSR A
    LSR A
    TAX
    LDA size_bit,Y
    ORA $1200,X
    STA $1200,X
draw_next_slot:
    LDA $E3
    CLC
    ADC #4
    STA $E3
object_rejected:
    RTS

sprites_done:
    PLP
    RTS

obj_tile:
    DB 0,2,4,6,8,10,12,14,32,34,36,38
pip_x:
    DB 10,20,30,40,50
obj_half_width:
    DB 8,8,8,8,8,4,4,8,8,8,4,4
obj_y_offset:
    DB 8,8,8,8,8,8,4,8,8,8,8,8
size_bit:
    DB 2,8,32,128
obj_height_minus_one:
    DB 15,15,15,15,15,7,7,15,15,15,7,7
