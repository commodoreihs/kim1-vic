; Builds the 8K AT28C64B image: character set + driver/VMON + Breakout, written twice
        * = $0000
        .binary "chargen-901460-03.bin", 0, $800
        .binary "code.bin"
        .fill $1000 - *, $ff
        .binary "chargen-901460-03.bin", 0, $800
        .binary "code.bin"
        .fill $2000 - *, $ff
