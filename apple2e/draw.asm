    ; Coord-table offsets below (204/408/664/920) and plane offsets
    ; (192/384/576 per artPlane=192) are tied to tools/main.go
    ; buildCoords/buildSprites - change both together. 32-object/frame
    ; budget (jet1+pips5+enemies10+shots6+bullets6+missile1+boss3)
    ; fits [64] dirty-rect lists in main.go.
    ; Renderer scratch: E0/E1 HGR address, E2 page high offset, E3 list
    ; cursor, E4/E5 HGR column/scanline, E6 rows remaining, E7/E8
    ; art index/end, E9 object loop index, EA variant/width, EB art ID.
    LDX @{global.page}
    TXA
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    STA $E2
    STA $E3
    LDA @{global.oldCount},X
    STA $E8

erase_next:
    JSR watchFrame
    LDX $E3
    CPX $E8
    BCS erase_done
    LDA @{global.oldX},X
    STA $EA
    AND #$7F
    TAY
    LDA @{global.oldY},X
    STA $E5
    LDA @{global.oldLen},X
    STA $E6
    LDX $E5
erase_row:
    LDA @{global.coords+204},X
    BEQ erase_advance
    CLC
    ADC $E2
    STA $E1
    LDA @{global.coords},X
    STA $E0
    LDA #0
    STA ($E0),Y
    INY
    STA ($E0),Y
    BIT $EA
    BPL erase_two_bytes
    INY
    STA ($E0),Y
    DEY
erase_two_bytes:
    DEY
erase_advance:
    INX
    DEC $E6
    BNE erase_row
    INC $E3
    JMP erase_next

erase_done:
    LDA $E2
    STA $E3
    LDA @{global.immunity}
    AND #2
    BNE draw_pips
    LDX @{global.jetX}
    LDY @{global.jetY}
    LDA #0
    JSR draw_object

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

    LDA #0
    STA $E9
draw_enemy:
    LDX $E9
    LDA @{global.enemyKind},X
    BEQ draw_next_enemy
    SEC
    SBC #3 ; Enemy kinds 4-7 (level.yaml entities RMGP) -> art IDs 1-4 (sprites.txt order).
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

    LDY @{global.missileY}
    BEQ draw_target
    LDX @{global.missileX}
    LDA #7
    JSR draw_object

draw_target:
    ; Command post begins at routeEnd - bossApproach = $1540-176 = $1490
    ; (travel high $14, low $90 below). Literal kept in sync with
    ; bossApproach in main.go and the same check in shots.asm; change all
    ; three together (grep for 1490 / bossApproach).
    LDA @{global.bossHP}
    BEQ draw_complete
    LDA @{global.travel+1}
    CMP #$14
    BCC draw_complete
    BNE draw_target_art
    LDA @{global.travel}
    CMP #$90
    BCC draw_complete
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
draw_complete:
    LDX @{global.page}
    LDA $E3
    STA @{global.oldCount},X
    RTS

; A = art ID, X/Y = original logical center. Record the exact dirty
; rectangle in the active back page list. Draw all objects with OR after
; erasing all previous rectangles so sprites can overlap safely.
draw_object:
    STA $EB
    LDA @{global.coords+408},X
    STA $E4
    LDA @{global.coords+664},Y
    STA $E5
    ; Patch just the three source addresses, once per sprite. Code is RAM
    ; based. Every scanline uses the same absolute indexed load sequence.
    LDA @{global.coords+920},X
    TAX
    LDA plane0_low,X
    STA draw_plane0_lo
    LDA plane0_high,X
    STA draw_plane0_hi
    LDA plane1_low,X
    STA draw_plane1_lo
    LDA plane1_high,X
    STA draw_plane1_hi
    LDA plane2_low,X
    STA draw_plane2_lo
    LDA plane2_high,X
    STA draw_plane2_hi
    LDA variant_width,X
    CLC
    ADC $EB
    TAX
    LDA @{global.spriteMeta},X
    STA $EA

    LDX $EB
    LDA @{global.spriteMeta+12},X
    SEC
    SBC @{global.spriteMeta},X
    STA $E6
    TXA
    ASL A
    ASL A
    ASL A
    ASL A
    CLC
    ADC @{global.spriteMeta},X
    STA $E7
    CLC
    ADC $E6
    STA $E8
    LDA $E5
    CLC
    ADC @{global.spriteMeta},X
    STA $E5
    LDX $E3
    STA @{global.oldY},X
    LDA $E4
    ORA $EA
    STA @{global.oldX},X
    LDA $E6
    STA @{global.oldLen},X
    INC $E3
    LDY $E4
draw_object_row:
    LDX $E5
    LDA @{global.coords+204},X
    BEQ draw_object_advance
    CLC
    ADC $E2
    STA $E1
    LDA @{global.coords},X
    STA $E0
    LDX $E7
    DB $BD ; LDA absolute,X; operand selected in draw_object.
draw_plane0_lo:
    DB 0
draw_plane0_hi:
    DB 0
    ORA ($E0),Y
    STA ($E0),Y
    INY
    DB $BD ; LDA absolute,X; operand selected in draw_object.
draw_plane1_lo:
    DB 0
draw_plane1_hi:
    DB 0
    ORA ($E0),Y
    STA ($E0),Y
    DB $BD ; LDA absolute,X; operand selected in draw_object.
draw_plane2_lo:
    DB 0
draw_plane2_hi:
    DB 0
    BEQ draw_two_bytes
    INY
    ORA ($E0),Y
    STA ($E0),Y
    DEY
draw_two_bytes:
    DEY
draw_object_advance:
    INC $E5
    INC $E7
    LDA $E7
    CMP $E8
    BCC draw_object_row
    JMP watchFrame

pip_x:
    DB 10,24,38,52,66

; X indexes 0, 2, 4, 6 shifts for even columns and then for odd columns.
; Width table generated by tools/main.go sprite-meta layout (meta size
; 10*spriteCount); keep parity/shift order in sync with the generator.
variant_width:
    DB 24,36,48,60,72,84,96,108
; Plane tables: per-sheet stride 576=3*artPlane(192); second row is the
; odd-column edition (+576). Tied to tools/main.go buildSprites.
plane0_low:
    DB <@{global.art0+0},<@{global.art2+0},<@{global.art4+0},<@{global.art6+0}
    DB <@{global.art0+576},<@{global.art2+576},<@{global.art4+576},<@{global.art6+576}
plane0_high:
    DB >@{global.art0+0},>@{global.art2+0},>@{global.art4+0},>@{global.art6+0}
    DB >@{global.art0+576},>@{global.art2+576},>@{global.art4+576},>@{global.art6+576}
plane1_low:
    DB <@{global.art0+192},<@{global.art2+192},<@{global.art4+192},<@{global.art6+192}
    DB <@{global.art0+768},<@{global.art2+768},<@{global.art4+768},<@{global.art6+768}
plane1_high:
    DB >@{global.art0+192},>@{global.art2+192},>@{global.art4+192},>@{global.art6+192}
    DB >@{global.art0+768},>@{global.art2+768},>@{global.art4+768},>@{global.art6+768}
plane2_low:
    DB <@{global.art0+384},<@{global.art2+384},<@{global.art4+384},<@{global.art6+384}
    DB <@{global.art0+960},<@{global.art2+960},<@{global.art4+960},<@{global.art6+960}
plane2_high:
    DB >@{global.art0+384},>@{global.art2+384},>@{global.art4+384},>@{global.art6+384}
    DB >@{global.art0+960},>@{global.art2+960},>@{global.art4+960},>@{global.art6+960}
