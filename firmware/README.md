# Firmware

Strictly speaking, the EEPROM is only supposed to contain the VIC-20's
character ROM. However, in the YouTube video I showed that you can
technically store code in the extra space of the EEPROM, and I used
a KIM-1 video monitor and Breakout as the example programs. If you'd
like to include those demo programs in your EEPROM, this folder
contains everything you should need.

| File | Contents |
|---|---|
| `victerm_rom.asm` | Screen driver and VMON, at $4800 |
| `breakout.asm` | Breakout, at $4C00. Uses the driver's routines. |
| `build.asm` | Assembles both into `code.bin` |
| `image.asm` | Builds the 8K EEPROM image |

## Building the EEPROM image

Needs [64tass](https://sourceforge.net/projects/tass64/) and a VIC-20
character ROM dump saved here as `chargen-901460-03.bin`. 
The character ROM is available from
www.zimmers.net/anonftp/pub/cbm/firmware/computers/vic30/characters.901460-03.bin

    64tass --nostart -q -o code.bin -L code.lst build.asm
    64tass --nostart -q -o kimvic_eeprom.bin image.asm

I used minipro to burn the EEPROM, so I'll include this in case you may
find it helpful.
    
    minipro -p AT28C64B -w kimvic_eeprom.bin

The image is the first 2K of the character ROM (uppercase/graphics), then the
code padded to 2K, with that 4K written twice. The board only sees one 4K
half of the 8K chip, so the copy makes the chip's A12 line irrelevant.

## Entry points

| Address | Name | Does |
|---|---|---|
| $4800 | VINIT | Set up the VIC, clear the screen, home the cursor |
| $4803 | VPUTC | Print the ASCII character in A (A, X, Y preserved). $0D new line, $0C clear screen, $08 backspace |
| $4806 | VDEMO | Banner and 40 numbered lines, then back to the KIM monitor |
| $4809 | VMON | Video monitor driven by the KIM keypad |
| $4C00 | Breakout | Start it from VMON |

## VMON

Start with `AD 4809 GO` from the KIM monitor. The KIM LEDs keep showing
address and data. The behavior is intended to be the same as interacting
with the KIM-1's native monitor program.


## Breakout

| Key | Action |
|---|---|
| 4 / 6 | Move the paddle left / right (hold) |
| 5 | Serve; after GAME OVER, start a new game |
| AD | Quit back to VMON |

The KIM LEDs show the score and the balls left. One game step per video
frame, timed from the VIC raster register ($5004).
