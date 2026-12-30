    LDA #0
    STA $E3
    LDX #29
reset_band_counts:
    STA $0600,X
    DEX
    BPL reset_band_counts
    LDA @{global.immunity}
    AND #4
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
    CMP #5 ; hull pips: max hull 5 set in startMission (main.go:93)
    BCC draw_pip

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
    CMP #10 ; enemyCount (main.go:16 / enemyKind[10] main.go:30)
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
    CMP #6 ; shotCount/bulletCount (main.go:17-18, arrays main.go:31-32)
    BCC draw_projectiles

    LDY @{global.missileY}
    BEQ draw_target
    LDX @{global.missileX}
    LDA #7
    JSR draw_object

draw_target:
    ; Boss drawn when travel >= routeEnd-bossApproach in main.go
    ; (routeEnd=$1540 at main.go:19, bossApproach=176 at main.go:23,
    ; threshold $1490): $14 is the high byte and $90 the low byte.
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
    ; Remaining slots are offscreen. X wraps only after the final entry.
    LDX $E3
    LDA #$F8
clear_oam:
    STA $0700,X
    INX
    INX
    INX
    INX
    BNE clear_oam
    RTS

; A=art ID, X/Y=logical center. Full sprites use two hardware strips.
; NES 8x16 tile indices are even and point into CHR table 0.
draw_object:
    CPY #9
    BCS draw_visible
    RTS
draw_visible:
    ; Per-scanline sprite budget (mirrors SNES sprites.asm): NES allows
    ; 8 sprites/scanline; each 8x16 strip counts 1 in every 8-scanline
    ; band it covers (16px tall => 2-3 bands). Drop the object if any
    ; band would exceed 8. Bands counted in $0600..$061C (30 bands).
    STY $E4
    STA $E1
    STX $E2                 ; Save caller X; budget loops below clobber X.
    LDA $E4
    SEC
    SBC #9
    CMP #240
    BCS nes_budget_reject
    STA $EA                 ; Top scanline (OAM Y).
    LDA $EA
    LSR A
    LSR A
    LSR A
    STA $EB                 ; First band.
    LDA $EA
    CLC
    ADC #15
    CMP #240
    BCC nes_budget_last
    LDA #239
nes_budget_last:
    LSR A
    LSR A
    LSR A
    CLC
    ADC #1
    STA $EC                 ; Last band + 1 (exclusive).
    LDY $E1
    LDA sprite_width,Y
    CLC
    ADC #1
    STA $ED                 ; Hardware strips (sprites) for this object.
    LDX $EB
nes_budget_check:
    LDA $0600,X
    CLC
    ADC $ED
    CMP #9                  ; Reject if band would exceed 8 sprites.
    BCS nes_budget_reject
    INX
    CPX $EC
    BCC nes_budget_check
    LDX $EB
nes_budget_reserve:
    LDA $0600,X
    CLC
    ADC $ED
    STA $0600,X
    INX
    CPX $EC
    BCC nes_budget_reserve
    JMP nes_budget_pass
nes_budget_reject:
    RTS
nes_budget_pass:
    LDA $E2                 ; Caller X (saved at draw_visible entry)
    SEC
    SBC #8
    LDY $E1
    ; Horizontal inset by art ID (see sprite_width table below; ids are
    ; A values 0..11: 0=jet, 1..4=enemies, 5=shot, 6=bullet, 7=missile,
    ; 8/9=boss strips, 10/11=hull-pip glyphs):
    ; - ids 0..4 (<5): full sprites centered on X, plain 8px inset above.
    ; - ids 5..7 (<8): single-strip projectiles, +4px (draw_center_small)
    ;   so the 8px-wide sprite centers on X (they use four pixels of
    ;   horizontal inset rather than the full 8px).
    ; - ids 8,9 (<10): boss strips skip the inset correction and fall to
    ;   draw_store_x via BCC below, because their caller passes the
    ;   strip's left-center (112/128/144) for the plain 8px inset.
    ; - ids 10,11: fall through past the <10 test into draw_center_small,
    ;   single-strip pip glyphs centered like the projectiles.
    CPY #5
    BCC draw_store_x
    CPY #8
    BCC draw_center_small
    CPY #10
    BCC draw_store_x
draw_center_small:
    CLC
    ADC #4
draw_store_x:
    STA $E2
    LDA $E4
    SEC
    SBC #9
    LDX $E3
    STA $0700,X
    LDY $E1
    TYA
    ASL A
    ASL A
    STA $0701,X
    LDA sprite_palette,Y
    STA $0702,X
    LDA $E2
    STA $0703,X
    LDA sprite_width,Y
    BEQ draw_single
    LDA $0700,X
    STA $0704,X
    LDA $0701,X
    CLC
    ADC #2
    STA $0705,X
    LDA $0702,X
    STA $0706,X
    LDA $E2
    CLC
    ADC #8
    STA $0707,X
    INX
    INX
    INX
    INX
draw_single:
    INX
    INX
    INX
    INX
    STX $E3
    RTS

sprite_palette:
    ; Per art ID 0..11 (0=jet, 1..4=enemies, 5=shot, 6=bullet, 7=missile,
    ; 8/9=boss strips, 10/11=pips). Palettes match winter.yaml sprite
    ; resources (range [0,47] at winter.yaml:6); ids 8/9 skip the +4
    ; inset in draw_object (see there) as they are two-strip boss art.
    DB 0,1,1,1,1,2,2,2,1,1,3,3
sprite_width:
    ; 1 = two 8x16 hardware strips (16px wide), 0 = single strip.
    DB 1,1,1,1,1,0,0,0,1,1,0,0
pip_x:
    DB 10,20,30,40,50
