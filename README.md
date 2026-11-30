# KIM-1 VIC-I Video Board

This is an expansion board for a KIM-1 single board computer that allows you
to add an MOS6560 VIC chip from a Commodore VIC-20 computer to your KIM-1, giving
it color video output and sound. This board is designed around the MOS6560 (NTSC)
and will not work with the MOS6561 (PAL).

The board plugs into the KIM-1's expansion connector. As in the VIC-20,
the VIC chip runs the system clock, so a small adapter sits
in the KIM-1's 6502 socket and feeds the 6502 the VIC's clock instead of the
KIM's own. As such, it is implied that the 6502 in your KIM-1 must be socketed.

Videos:

This board was featured in two YouTube videos:

- Part 1, the breadboard build: https://www.youtube.com/watch?v=1DY3qe2QQiQ
- Part 2, the PCB: https://www.youtube.com/watch?v=-BbWtPnGja8

## Memory map (CPU)

| Address | Contents |
|---|---|
| $4000-$4FFF | VIC-20 character ROM |
| $5000-$500F | VIC registers |
| $5400-$57FF | Color RAM |
| $6000-$7DFF | Free RAM |
| $7E00-$7FFF | Screen RAM |

## What's here

| Folder | Contents |
|---|---|
| `hardware/` | KiCad 9 projects for the video board and the interposer |
| `docs/` | Schematic PDFs |
| `fab/` | Gerber and drill zips for both boards, ready to upload to a PCB maker |
| `bom/` | Bill of materials |
| `gal/` | ATF22V10C glue logic: source (`kimvic.pld`) and compiled fuse map (`kimvic.jed`) |
| `firmware/` | Screen driver, VMON and Breakout source, and the EEPROM image builder |
| `BUILD.md` | Assembly, programming, hookup and bring-up |


## License

Copyright 2026 Dave McMurtrie.

- Hardware (`hardware/`, `fab/`, `docs/`): CERN-OHL-P v2, see `LICENSE-HARDWARE`.
- Firmware and GAL code (`firmware/`, `gal/`): MIT, see `LICENSE`.
