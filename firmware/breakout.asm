; breakout.asm - full-color Breakout with sound for the KIM-1 VIC-I board
; Lives in the free space after the screen driver and VMON, at $4C00.
;
;   Start:  from VMON, AD 4C00 GO
;   Keys:   4 = left, 6 = right
;           5 = serve / start a new game, AD = quit back to VMON
;   The KIM LEDs show the score (four digits) and the balls left.
;
; Uses the driver's VINIT, setrow/rowlo/rowhi and the KIM's SCANDS and
; GETKEY. Zero page $CE-$DE. Timing comes from the VIC raster
; register ($5004): one game tick per video frame.

BRICK   = $a0           ; reverse space: bricks and paddle
BALL    = $51           ; filled circle
SPACE   = $20
PROW    = 21            ; paddle row
PWID    = 4
TOP     = 2             ; highest row the ball can reach
BRTOP   = 4             ; first brick row
BRROWS  = 6
RASTER  = VIC+4

bx      = $d0           ; ball column
by      = $d1           ; ball row
dx      = $d2           ; ball direction, $01 or $ff
dy      = $d3
px      = $d4           ; paddle left column
balls   = $d5
bricks  = $d6           ; bricks left
speed   = $d7           ; frames per ball step
btick   = $d8
ptick   = $d9
snd     = $da           ; frames until the sound stops
tx      = $db
ty      = $dc
live    = $dd           ; 0 = waiting to serve
key     = $de
savep   = $ce           ; 2 bytes: VMON's POINTL/POINTH

        * = $4c00

game    cld
        lda POINTL      ; VMON's address, restored on exit
        sta savep
        lda POINTH
        sta savep+1
newgame jsr vinit
        lda #$0e        ; black background, blue border
        sta VIC+15
        lda #$0f        ; full volume, aux color 0
        sta VIC+14
        lda #0
        sta POINTL      ; score, BCD, shown on the LEDs
        sta POINTH
        lda #3
        sta balls
        lda #6
        sta speed
        ldx #0          ; whole screen white, cursor removed
fillscr lda #1
        sta COLOR,x
        sta COLOR+$100,x
        lda #SPACE
        sta SCREEN,x
        inx
        bne fillscr
        ldx #0          ; score line
        jsr setrow
        ldy #s_len-1
toploop lda s_top,y
        sta (pos),y
        dey
        bpl toploop

level   ldx #BRTOP      ; draw the bricks, one color per row
brrow   jsr setrow
        lda pos         ; color RAM address = screen address - $2800
        sta tx
        lda pos+1
        sec
        sbc #>(SCREEN-COLOR)
        sta ty
        ldy #COLS-1
brcell  lda #BRICK
        sta (pos),y
        lda rowcol-BRTOP,x
        sta (tx),y
        dey
        bpl brcell
        inx
        cpx #BRTOP+BRROWS
        bne brrow
        lda #COLS*BRROWS
        sta bricks

serve   lda #0
        sta live
        lda #(COLS-PWID)/2
        sta px
        sta bx          ; so the first erase lands on an empty cell
        lda #PROW-1
        sta by
        jsr status
        ; fall into the main loop; the ball sits on the paddle

; ---------------------------------------------------------------
loop    jsr frame
        ldx by          ; erase the ball
        jsr setrow
        ldy bx
        lda #SPACE
        sta (pos),y
        jsr keys
        jsr paddle
        lda live
        beq parked
        dec btick
        bne draw
        lda speed
        sta btick
        jsr step
        jmp draw
parked  ldx px          ; ball rides on the paddle until served
        inx
        stx bx
        lda #PROW-1
        sta by
draw    ldx by
        jsr setrow
        ldy bx
        lda #BALL
        sta (pos),y
        jmp loop

; --- wait for the next frame, keep the LEDs lit, end sounds -----
frame
waitr0  lda RASTER      ; wait for line 0 ...
        bne waitr0
waitr1  lda RASTER      ; ... then for it to pass
        beq waitr1
        lda balls
        sta INH
        jsr SCANDS
        lda snd
        beq frdone
        dec snd
        bne frdone
        lda #0          ; all four voices off
        ldx #3
sndoff  sta VIC+10,x
        dex
        bpl sndoff
frdone  rts

; --- keypad ------------------------------------------------------
keys    jsr GETKEY
        sta key
        cmp #K_AD
        beq quit
        cmp #5
        beq k5
        dec ptick       ; 4 and 6 move the paddle every 3rd frame
        bne kdone
        lda #3
        sta ptick
        lda key
        cmp #4
        beq kleft
        cmp #6
        bne kdone
        lda px
        cmp #COLS-PWID
        bcs kdone
        inc px
        rts
kleft   lda px
        beq kdone
        dec px
kdone   rts

k5      lda balls       ; 5 after game over: new game
        beq restart
        lda live        ; 5 with the ball parked: serve
        bne kdone
        lda #$ff
        sta dy
        lda px          ; serve toward the open side
        cmp #(COLS-PWID)/2
        lda #1
        bcc servedx
        lda #$ff
servedx sta dx
        lda #1
        sta live
        sta btick
        rts
restart pla
        pla
        jmp newgame

quit    pla             ; drop our return address
        pla
        lda #0
        sta VIC+14      ; silence
        lda savep
        sta POINTL
        lda savep+1
        sta POINTH
        rts             ; back to VMON

; --- redraw the paddle row ---------------------------------------
paddle  ldx #PROW
        jsr setrow
        ldy #COLS-1
        lda #SPACE
padclr  sta (pos),y
        dey
        bpl padclr
        ldy px
        ldx #PWID
        lda #BRICK
paddraw sta (pos),y
        iny
        dex
        bne paddraw
        rts

; --- move the ball one cell ---------------------------------------
step    clc             ; side walls
        lda bx
        adc dx
        cmp #COLS       ; -1 wraps to $ff, so this catches both sides
        bcc sideok
        jsr flipx
        lda #$e8
        jsr beep
        clc
        lda bx
        adc dx
sideok  sta tx

        clc             ; top wall
        lda by
        adc dy
        cmp #TOP
        bcs topok
        lda #1
        sta dy
        lda #$e8
        jsr beep
        clc
        lda by
        adc dy
topok   sta ty

        cmp #PROW+1     ; past the paddle: ball lost
        bcs lost

        tax             ; what's in the target cell?
        jsr setrow
        ldy tx
        lda (pos),y
        cmp #BRICK
        bne move
        lda ty
        cmp #PROW
        beq bat

        lda #SPACE      ; brick
        sta (pos),y
        sed
        clc
        lda POINTL
        adc #1
        sta POINTL
        lda POINTH
        adc #0
        sta POINTH
        cld
        jsr status
        lda ty          ; pitch rises with the row
        asl a
        asl a
        eor #$ff
        jsr beep
        jsr flipy
        dec bricks
        bne brickok
        lda speed       ; cleared: faster, new wall
        cmp #4
        bcc nofast
        dec speed
nofast  pla
        pla
        jmp level
brickok rts

bat     lda tx          ; left half sends it left, right half right
        sec
        sbc px
        cmp #PWID/2
        lda #$ff
        bcc batdx
        lda #1
batdx   sta dx
        lda tx          ; slide one cell along the paddle. Diagonal moves
        sta bx          ; keep x+y even or odd forever, so without this
        jsr flipy       ; the ball could only reach half the bricks.
        lda #$d0
beep    sta VIC+12      ; soprano voice
        lda #4
        sta snd
        rts

move    lda tx
        sta bx
        lda ty
        sta by
        rts

lost    lda #$d0        ; noise
        sta VIC+13
        lda #30
        sta snd
        pla
        pla
        dec balls
        bne nextball
        jsr status      ; game over
        ldx #12
        jsr setrow
        ldy #g_len-1
overlp  lda s_over,y
        sta (pos),y
        dey
        bpl overlp
        lda #0
        sta live
overwait jsr frame       ; wait for 5 (new game) or AD (quit)
        jsr keys
        jmp overwait
nextball jmp serve

flipx   lda dx
        eor #$fe
        sta dx
        rts
flipy   lda dy
        eor #$fe
        sta dy
        rts

; --- score and balls on row 0 -------------------------------------
status  ldx #0
        stx hl
        jsr setrow
        ldy #6
        lda POINTH
        jsr phex
        lda POINTL
        jsr phex
        ldy #COLS-1
        lda balls
        ora #$30
        sta (pos),y
        rts

        .enc "screen"
s_top   .text "SCORE 0000     BALLS 3"
s_len   = * - s_top
s_over  .text "     GAME OVER  5=NEW"
g_len   = * - s_over
        .enc "none"
rowcol  .byte 2, 7, 5, 3, 4, 6  ; red, yellow, green, cyan, purple, blue

        .cerror * > $5000, "Breakout overflows the 2K block"
