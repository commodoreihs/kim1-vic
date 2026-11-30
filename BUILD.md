# Building the KIM-1 VIC expansion board

Parts are in `bom/BOM.md`.

## 1. Program the GAL and EEPROM

The `gal` folder contains both the source `kimvic.pld` and an already compiled
`kimvic.jed`.
This document assumes you aren't making any changes to the source and will use
the provided `kimvic.jed`.

The EEPROM only needs to contain the Commodore VIC-20 character ROM, available
from: 
http://www.zimmers.net/anonftp/pub/cbm/firmware/computers/vic20/characters.901460-03.bin
 
I used minipro, so these commands might be helpful. Otherwise, use whatever
tooling you prefer.

    minipro -p ATF22V10C -w gal/kimvic.jed
    minipro -p AT28C64B -s -w characters.901460-03.bin

**Optional:**
If you want to use the example demo programs I showed in the YouTube videos,
you'll need to build that ROM image first and use it instead of
characters.901460-03.bin. See `firmware/README.md` for details.

## 2. Video Board

Solder all the parts onto the board according to the BOM.

## 3. Interposer

1. **Male pin strips first.** Insert from the bottom, long pins down, and
solder on top. One strip sits under the socket body, so it can't go in
afterwards. Plugging the strips into a spare 40-pin socket while soldering
keeps them straight.
2. **40-pin socket** on top, notch to the silkscreen.
3. **J2** (PHI0, GND) and **JP1**.
JP1 1-2 = Use the KIM-1's own clock (stock KIM-1)
JP1 2-3 = Use the VIC's clock.

## 4. Test the interposer alone

Power off. Move the 6502 from the KIM into the interposer, and plug the
interposer into the KIM's 6502 socket, pin 1 matching each time. With JP1 on
1-2 and no video board connected, the KIM must boot and work normally.

## 5. Power check without chips

Plug the video board onto the KIM expansion connector and power up. Check
+5 V at U1 pin 40 / pin 20 and at a few other sockets. The board is powered
from the expansion connector (pin 21 +5 V, pin 22 GND).

## 6. Insert the chips

Power off. U1 6560, U2 74AC02, U3 74HCT14, U4-U6 74HCT245, U7 GAL,
U8 EEPROM, U9 and U10 SRAM, U11 74HC4066.

## 7. Hook up

1. **Clock**: video board J1 to interposer J2, PHI0 to PHI0 and GND to GND.
2. **Interposer JP1 to 2-3** (VIC).
3. **DECEN**: video board J2 to KIM-1 application connector pin K, with the 
 K-to-ground switch open. 
If you're using a Corsham I/O board, connect to J5 pin 10 and set JP1 to EXT.
4. **Video**: J3 and J4 to your monitor's separate luma and chroma inputs.
5. **Audio**: J5 to your monitor's audio input.

## 8. Bring-up

Power on. The KIM boots to its monitor as usual. The screen stays blank
until the VIC's registers are set.

### With the plain character ROM

In section 1, if you used the generic characters.901460-03.bin, you'll need
to manually set the VIC registers from the KIM-1's keyboard:

| Address | Value | Sets |
|---|---|---|
| $5000 | $05 | Left edge of the picture |
| $5001 | $19 | Top edge of the picture |
| $5002 | $96 | 22 columns; bit 7 puts the screen at $7E00 |
| $5003 | $2E | 23 rows, 8 x 8 characters |
| $5005 | $F0 | Screen at $7E00, characters at $4000 |
| $500E | $00 | Volume off |
| $500F | $1B | White background, cyan border |

The screen will appear with random characters in random colors: whatever the
RAM held at power-up. That's the sign everything works.

### With the firmware image

In section 1, if you programmed the EEPROM with the optional code, you won't
need to manually set the VIC registers.

`AD 4800 GO` sets the registers and clears the screen. `AD 4809 GO`
starts VMON, and from VMON, `AD 4C00 GO` starts Breakout.

### Either way

Adjust **RV1** for a clean, sharp picture with stable sync.
