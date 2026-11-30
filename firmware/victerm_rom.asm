; victerm.asm - screen driver for the KIM-1 VIC-I board
; 64tass: 64tass --nostart -o victerm.bin -L victerm.lst victerm.asm
;
; ROM build: runs from the upper 2K of the character EEPROM at $4800.
;   $4800  VINIT   set up the VIC, clear the screen, home the cursor
;   $4803  VPUTC   print the ASCII character in A (A, X, Y preserved)
;   $4806  VDEMO   VINIT, print a banner and 40 numbered lines, return
;                  to the KIM monitor
;   $4809  VMON    video monitor driven by the KIM keypad
; Control codes: $0D CR = new line, $0C FF = clear screen, $08 BS.
; Lowercase prints as uppercase. Other codes below $20 or above $7F
; are ignored.
;
; Zero page: driver $E0-$E6, VMON $E7-$EE. VMON also shares the KIM
; monitor's INH ($F9) and POINTL/POINTH ($FA/$FB), as the KIM does.

VIC     = $5000
COLOR   = $5600
SCREEN  = $7E00
COLS    = 22
ROWS    = 23
KIMMON  = $1c4f

ptr     = $e0           ; 2 bytes, start of the cursor's row
col     = $e2
row     = $e3
tcol    = $e4           ; text color
save    = $e5

        * = $4800

        jmp vinit
        jmp vputc
        jmp vdemo
        jmp vmon

; ---------------------------------------------------------------
vinit   cld
        ldx #15
regloop lda victab,x
        sta VIC,x
        dex
        bpl regloop
        lda #6          ; blue text
        sta tcol
vcls    jsr clear
        jmp curon

clear   ldx #0
clrloop lda #$20
        sta SCREEN,x
        sta SCREEN+$100,x
        lda tcol
        sta COLOR,x
        sta COLOR+$100,x
        inx
        bne clrloop
        lda #<SCREEN
        sta ptr
        lda #>SCREEN
        sta ptr+1
        lda #0
        sta col
        sta row
        rts

; ---------------------------------------------------------------
vputc   sta save
        txa
        pha
        tya
        pha
        jsr curoff
        lda save
        cmp #$0d
        beq docr
        cmp #$0c
        beq doff
        cmp #$08
        beq dobs
        cmp #$20
        bcc done
        cmp #$80
        bcs done
        cmp #$40        ; $20-$3F: screen code = ASCII
        bcc store
        cmp #$60        ; $40-$5F: subtract $40
        bcs lower
        sbc #$3f        ; carry clear here, so this subtracts $40
        jmp store
lower   sbc #$60        ; $60-$7F: fold lowercase onto uppercase
store   ldy col
        sta (ptr),y
        iny
        cpy #COLS
        bcc samerow
        jsr newline
        jmp done
samerow sty col
done    jsr curon
        pla
        tay
        pla
        tax
        lda save
        rts

docr    jsr newline
        jmp done
doff    jsr clear
        jmp done
dobs    ldy col
        beq done
        dey
        sty col
        jmp done

; ---------------------------------------------------------------
newline lda #0
        sta col
        lda row
        cmp #ROWS-1
        bcs scroll
        inc row
        clc
        lda ptr
        adc #COLS
        sta ptr
        bcc nlexit
        inc ptr+1
nlexit  rts

scroll  ldx #0          ; rows 1-11 up one row (first 256 bytes)
scroll1 lda SCREEN+COLS,x
        sta SCREEN,x
        inx
        bne scroll1
        ldx #0          ; the remaining 228 bytes
scroll2 lda SCREEN+256+COLS,x
        sta SCREEN+256,x
        inx
        cpx #(ROWS-1)*COLS-256
        bne scroll2
        ldx #COLS-1     ; blank the bottom row
        lda #$20
blankrow sta SCREEN+(ROWS-1)*COLS,x
        dex
        bpl blankrow
        rts

; The cursor is a reverse-video space. Text only ever sits to the
; left of and above the cursor, so the cell under it is always a
; space and the cursor never needs to read screen RAM.
curon   ldy col
        lda #$a0
        sta (ptr),y
        rts
curoff  ldy col
        lda #$20
        sta (ptr),y
        rts

; ---------------------------------------------------------------
vdemo   jsr vinit
        ldx #0
bannerlp lda banner,x
        beq bannerdn
        jsr vputc
        inx
        bne bannerlp
bannerdn lda #0          ; 40 lines: LINE 00 .. LINE 39
        sta save+1
line    ldx #0
ltextlp lda ltext,x
        beq ltextdn
        jsr vputc
        inx
        bne ltextlp
ltextdn lda save+1      ; two decimal digits
        ldx #$2f
        sec
tensloop inx
        sbc #10
        bcs tensloop
        adc #$3a
        pha
        txa
        jsr vputc
        pla
        jsr vputc
        lda #$0d
        jsr vputc
        inc save+1
        lda save+1
        cmp #40
        bne line
        jmp KIMMON

banner  .text "KIM-1 VIC-I VIDEO", $0d, $0d, 0
ltext   .text "LINE ", 0

; ===============================================================
; VMON - the KIM monitor on the screen
;   AD  address mode: hex keys shift into the address
;   DA  data mode: hex keys shift into the byte at the address
;   +   next address        PC  previous address
;   GO  JSR to the address (RTS comes back here)
;   RS  hardware reset back to the KIM monitor, as always
; The KIM LEDs keep showing address and data while VMON runs.

SCANDS  = $1f1f         ; KIM: light LEDs from POINTH/POINTL/INH
GETKEY  = $1f6a         ; KIM: A = key, $15 = no key
INH     = $f9
POINTL  = $fa
POINTH  = $fb
K_AD    = $10
K_DA    = $11
K_PLUS  = $12
K_GO    = $13
K_PC    = $14
K_NONE  = $15

mode    = $e7           ; K_AD or K_DA
pos     = $e8           ; 2 bytes, screen row pointer
bp      = $ea           ; 2 bytes, dump row address
tmp     = $ec
hl      = $ed           ; $80 = reverse video for phex
rowc    = $ee

vmon    jsr vinit
        ldx #0
        jsr setrow
        ldy #0
titlelp lda s_title,y
        beq titledn
        jsr a2s
        sta (pos),y
        iny
        bne titlelp
titledn ldx #2
        jsr setrow
        ldy #0
statlp  lda s_stat,y
        beq statdn
        jsr a2s
        sta (pos),y
        iny
        bne statlp
statdn  ldx #ROWS-1
        jsr setrow
        ldy #0
helplp  lda s_help,y
        beq helpdn
        jsr a2s
        sta (pos),y
        iny
        bne helplp
helpdn  lda #K_AD
        sta mode

mloop   jsr redraw
        jsr getk
        cmp #$10
        bcs cmd
        sta tmp                 ; hex digit
        lda mode
        cmp #K_DA
        beq dadig
        ldx #4                  ; address: shift in a nibble
shiftad asl POINTL
        rol POINTH
        dex
        bne shiftad
        lda POINTL
        ora tmp
        sta POINTL
        jmp mloop
dadig   ldy #0                  ; data: shift into the byte
        lda (POINTL),y
        asl a
        asl a
        asl a
        asl a
        ora tmp
        sta (POINTL),y
        jmp mloop

cmd     cmp #K_AD
        beq setmode
        cmp #K_DA
        beq setmode
        cmp #K_PLUS
        bne notplus
        inc POINTL
        bne mloop
        inc POINTH
        jmp mloop
notplus cmp #K_PC
        bne notpc
        lda POINTL
        bne pcdec
        dec POINTH
pcdec   dec POINTL
        jmp mloop
notpc   cmp #K_GO
        bne mloop
        jsr gocall
        jmp vmon                ; full redraw after the user's code
setmode sta mode
        jmp mloop
gocall  jmp (POINTL)

; --- keypad: wait for release, then a press seen twice ---------
getk
waitrel jsr show
        jsr GETKEY
        cmp #K_NONE
        bcc waitrel
gk1     jsr show
        jsr GETKEY
        cmp #K_NONE
        bcs gk1
        sta tmp
        jsr show
        jsr GETKEY
        cmp tmp
        bne gk1
        rts

show    ldy #0
        lda (POINTL),y
        sta INH
        jmp SCANDS

; --- screen --------------------------------------------------
redraw  ldx #2                  ; status line
        jsr setrow
        lda #0
        sta hl
        ldy #0
        lda (POINTL),y
        pha
        ldy #5
        lda POINTH
        jsr phex
        lda POINTL
        jsr phex
        ldy #16
        pla
        jsr phex
        ldy #19
        lda mode
        cmp #K_DA
        beq dafirst
        lda #$81                ; reverse A
        sta (pos),y
        iny
        lda #$84                ; reverse D
        bne putmode
dafirst lda #$84                ; reverse D
        sta (pos),y
        iny
        lda #$81                ; reverse A
putmode sta (pos),y

        lda POINTL              ; dump starts two rows above
        and #$fc
        sec
        sbc #8
        sta bp
        lda POINTH
        sbc #0
        sta bp+1
        lda #4
        sta rowc
drow    ldx rowc
        jsr setrow
        lda #0
        sta hl
        ldy #0
        lda bp+1
        jsr phex
        lda bp
        jsr phex
        lda #$20
        sta (pos),y
        ldx #0
dbyte   txa                     ; fetch byte x of this row
        tay
        lda (bp),y
        pha
        clc                     ; is bp+x the current address?
        txa
        adc bp
        sta tmp
        lda bp+1
        adc #0
        cmp POINTH
        bne nohl
        lda tmp
        cmp POINTL
        bne nohl
        lda #$80
        bne sethl
nohl    lda #0
sethl   sta hl
        txa                     ; column 5 + 3x
        sta tmp
        asl a
        adc tmp
        adc #5
        tay
        pla
        jsr phex
        lda #0
        sta hl
        lda #$20
        sta (pos),y
        inx
        cpx #4
        bne dbyte
        ldx #0                  ; the same four bytes as characters
dch     txa
        tay
        lda (bp),y
        pha
        txa
        clc
        adc #17
        tay
        pla
        sta (pos),y
        inx
        cpx #4
        bne dch
        clc
        lda bp
        adc #4
        sta bp
        bcc bpdone
        inc bp+1
bpdone  inc rowc
        lda rowc
        cmp #ROWS-1
        bne drow
        rts

; A = byte, Y = column; prints two hex digits, Y advances by 2
phex    pha
        lsr a
        lsr a
        lsr a
        lsr a
        jsr hexd
        pla
        and #$0f
hexd    cmp #10
        bcc decdig
        sbc #9                  ; 10-15 -> screen codes 1-6 (A-F)
        bne hexout
decdig  ora #$30
hexout  ora hl
        sta (pos),y
        iny
        rts

setrow  lda rowlo,x
        sta pos
        lda rowhi,x
        sta pos+1
        rts

a2s     cmp #$40                ; ASCII -> screen code
        bcc a2sdone
        sbc #$40
a2sdone rts

rowlo   .byte <(SCREEN + range(ROWS) * COLS)
rowhi   .byte >(SCREEN + range(ROWS) * COLS)
s_title .text "KIM-1 VIDEO MONITOR", 0
s_stat  .text "ADDR       DATA", 0
s_help  .text "AD DA + PC GO  RS=KIM", 0

victab  .byte $05,$19,$96,$2e,$00,$f0,$00,$00
        .byte $00,$00,$00,$00,$00,$00,$00,$1b
