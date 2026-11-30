# Bill of materials

One video board plus one interposer.

## ICs

| Ref | Qty | Part | Example P/N | Notes |
|---|---|---|---|---|
| U1 | 1 | MOS 6560 VIC (NTSC) | | From a VIC-20 |
| U2 | 1 | 74AC02 quad NOR | TI CD74AC02E | |
| U3 | 1 | 74HCT14 hex Schmitt inverter | TI SN74HCT14N | |
| U4-U6 | 3 | 74HCT245 octal transceiver | TI SN74HCT245N | |
| U7 | 1 | ATF22V10C GAL | Microchip ATF22V10C-15PU | Program with `gal/kimvic.jed` |
| U8 | 1 | 8K x 8 EEPROM | Microchip AT28C64B-15PU | Program with the image from `firmware/` |
| U9, U10 | 2 | 32K x 8 SRAM, 55 ns, 0.6" DIP | Alliance AS6C62256-55PCN | |
| U11 | 1 | 74HC4066 quad analog switch | TI CD74HC4066E | |
| X1 | 1 | 14.31818 MHz oscillator, 5 V, half-size 8-pin DIP can | | Pin 1 is unconnected on the board: use a part whose pin 1 is NC or an enable with internal pull-up |

## Discretes

| Ref | Qty | Value |
|---|---|---|
| Q1-Q3 | 3 | 2N3904 |
| D1 | 1 | 1N4148 |
| RV1 | 1 | 10K trimmer, Bourns 3386P footprint |
| R13 | 1 | 33 |
| R4, R8 | 2 | 47 |
| R1, R5, R9 | 3 | 75 |
| R12 | 1 | 100 |
| R11 | 1 | 470 |
| R10 | 1 | 1K |
| R2, R6 | 2 | 3.9K |
| R3, R7 | 2 | 6.2K |
| R14-R18 | 5 | 10K |
| C5 | 1 | 220 pF ceramic |
| C7 | 1 | 10 nF ceramic |
| C6, C9-C21 | 14 | 100 nF ceramic |
| C8 | 1 | 1 uF electrolytic |
| C22 | 1 | 10 uF electrolytic |
| C1 | 1 | 22 uF electrolytic |
| C23, C24 | 2 | 47 uF electrolytic |

Resistors are 1/4 W, 0.4" lead spacing. Ceramics are 5 mm lead spacing.

## Connectors and sockets

| Ref | Qty | Part | Notes |
|---|---|---|---|
| P1 | 1 | 44-position (2 x 22) 0.156" card-edge socket, Sullins EBM22DRAS | Mates with the KIM-1 expansion connector |
| J1 | 1 | 2-pin 0.1" male header | PHI0, GND to the interposer |
| J2 | 1 | 1-pin 0.1" male header | DECEN |
| J3-J5 | 3 | CUI RCJ-04x PCB RCA jack | one red, one yellow, one white |
| | 1 | 40-pin 0.6" machined socket | U1 |
| | 3 | 28-pin 0.6" machined socket | U8-U10 |
| | 1 | 24-pin 0.3" machined socket | U7 |
| | 3 | 20-pin 0.3" machined socket | U4-U6 |
| | 3 | 14-pin 0.3" machined socket | U2, U3, U11 |

## Interposer

| Qty | Part | Notes |
|---|---|---|
| 1 | 40-pin 0.6" machined socket | Top, holds the 6502 |
| 2 | 20-pin single-row machined male pin strip (e.g. Mill-Max 350-10-120-00-006000) | Bottom, plugs into the KIM's 6502 socket |
| 1 | 3-pin 0.1" header and shunt | JP1 clock select |
| 1 | 2-pin 0.1" header | J2, PHI0 and GND |
| 1 | Short twisted pair with 2-pin housings | Video board J1 to interposer J2 |
