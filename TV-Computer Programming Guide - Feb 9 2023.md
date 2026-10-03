<!-- TVC PDF -> Markdown | Forras: TV-Computer Programming Guide - Feb 9 2023.pdf | Oldalak: 1-23 -->
<!-- Frissitve: 2026-09-30 18:36:36 -->

<!-- page:1 -->
# VIDEOTON TV-COMPUTER
# PROGRAMMING GUIDE

version: February 9, 2023.

VIDEOTON TV-Computer 64k

---

<!-- page:2 -->
# TABLE OF CONTENT

SHORT HISTORY OF TV-COMPUTER................................................................................................4
HARDVER SPECIFICATIONS..........................................................................................................5
GRAPHIC MODES.............................................................................................................................6
COLORS...........................................................................................................................................12
MEMORY MAPPING.........................................................................................................................13
SYSTEM VIDEO CALLS...................................................................................................................14
SCREEN / VIDEORAM....................................................................................................................15
PUT IMAGE EXAMPLE....................................................................................................................17
CRTC 6845......................................................................................................................................19
  SET RASTRER-INTERUPT POSITION BY CRTC........................................................................20
  SET SCREEN START POSITION BY CRTC...............................................................................21
PORTS.............................................................................................................................................22
SYSTEM VARIABLES......................................................................................................................24
  TAPE variables..............................................................................................................................24
  LINE, BORDER and TEXT variables.............................................................................................25
  BASIC variables............................................................................................................................25
  SERIAL LINE variables.................................................................................................................25
  KEYBOARD variables....................................................................................................................26
SYSTEM AREAS..............................................................................................................................27

---

<!-- page:3 -->
# SHORT STORY OF TV-COMPUTER

The **Videoton TV-Computer** (aka **TVC**) was released in **1985**, Hungary.

In **1980**, the development department at **VIDEOTON** proposed the design of a home computer, but the company's management rejected the idea.

Then in the spring of **1984**, at a chess computer exhibition in Budapest, VIDEOTON's commercial director met a representative of a British company, **Intelligent Software Ltd** (aka **ISL**), and they agreed to develop a microcomputer.

The ISL sold VIDEOTON the designs of an early prototype of their *Enterprise* computer, which VIDEOTON's engineers improved and modified to be manufactured from components available in Hungary. ISL developer *Bruce Tanner* laid the foundations of the computer's operating system with BASIC and the VT-DOS system, polished and completed by VIDEOTON engineers.

*Interestingly, Bruce developed the TV-Computer BASIC and the VT-DOS operating system on an IBM 5150 PC, using a Z80 card called "Baby Blue."*

The first units were produced at the end of **1985**, but not until **1986** that the TV-Computer was available in larger quantities in Hungarian shops for consumers. It was cheaper than a Commodore 64 or any other microcomputer available in Hungary, except the ZX 81.

At first months, there was very little software for the TV-Computer, so VIDEOTON signed a contract with *Novotrade*, a Hungarian company, to develop and distribute TV-Computer games and school education software. Novotrade was already developing games for several microcomputers, primarily the *Commodore 64* and *ZX Spectrum*. *Novotrade* sold its developed games mainly in England. Hungarian software developers created these games.

But they needed to make a lot of games quickly, which they didn't have enough staff to do, so they also released games made at home by the high school kids who went to the TV-Computer Club.

In **1987-1988** Novotrade imported cheap *Commodore Plus/4* and *Commodore 16* computers, which had failed in other markets. These computers were bought very cheaply then sold very cheaply in Hungary. VIDEOTON could not compete with this price, so they stopped production in **1989-1990**, and Novotrade stopped releasing new games and software for VIDEOTON TV-Computers in **1990**.

---

<!-- page:4 -->
# HARDVER SPECIFICATIONS

**Models:**
TV-Computer 32k, TV-Computer 64k, TV-Computer 64k+

**CPU:**
Z80 @ 3.125 MHz

**Memory:**
32 KB or 64 KB RAM

**Video RAM:**
separated 16 KB in the 32k and 64k models, and 4 x 16 KB in the 64k+ model

**ROM:**
20 KB with BASIC, OS I/O functions, and the charset

**Keyboard:**
66 keys (*QWERTZ Hungarian layout*) + internal joystick

**Graphic modes:**
- $512 \times 240$ pixels, 2 colors
- $256 \times 240$ pixels, 4 colors
- $128 \times 240$ pixels, 16 colors

**Screen controller:**
CRTC 6845

**Screen frequency:**
50 Hz

**Colors:**
fix **16-colors** palette with 2 black colors (*so actually 15 colors*)

**Screen memory:**
bitmap-like – every pixel contains color information too

**Screen size:**
with 240 lines (default): **15 360** bytes; with 256 lines (optional): **16 384** bytes

**Character mode:**
none (*chars are drawn graphically by BASIC*)

**Definable characters:**
yes, (*definable character codes: 128-233*)

**Sound:**
1 channel, squarewave sound with 6 octaves and 4-bit volume

**Sprites:**
no hardware sprites

**OS:**
- OS in **ROM** with **BASIC** and **I/O** (v1.2, v2.0, v2.1, v2.2)
- **VT-DOS** (*Disk Operating System*) which is MS-DOS compatible at the instruction level
- **UPM** - CP/M 2.2 compatible at the program level

**Floppy drive:**
external PC DOS compatible Floppy Disk File System with 360 KB and 720 KB disk sizes

**Ports:**
- 4 expansion slots
- 1 cartridge port
- 2 joystick ports
- 1 printer port

**Conectors:**
- 1 video connector
- 1 RGB connector
- 1 VHF/UHF antenna connector
- 2 tape connectors

**Switches:**
- black and white switch
- reset swith

**Expansion cards** (*original cards from 1985-1988*):
- 32 KB RAM extension for TV-Computer 32k model only
- Floppy Interface Card
- Serial Line Card
- Parallel Card

---

<!-- page:5 -->
# GRAPHIC MODES

The TV-Computer has three graphical modes:

| Graphic mode | Resolution | Colors | Text | Pixels / byte | Screen size |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Graphics 2** | 512 x 240 pixels | 2 colors | 64 x 24 chars | 8 | (512 x 240) / 8 |
| **Graphics 4** | 256 x 240 pixels | 4 colors | 32 x 24 chars | 4 | (256 x 240) / 4 |
| **Graphics 16** | 128 x 240 pixels | 16 colors | 16 x 24 chars | 2 | (128 x 240) / 2 |

The screen size is **15 360** bytes in all graphic modes.

## A game in Graphics 2 mode

Resolution **512 x 240** pixels. *The 2 colors of this graphics mode can be any 2 colors from the 16-color palette.*

**Reaktor** (Reactor), 1987

---

<!-- page:6 -->
A game in Graphics 4 mode

Resolution **256 x 240** pixels. The 4 colors of this graphics mode can be any 4 colors from the 16-color palette. A pixel on the screen can be any color from the 4 colors selected in the palette.

**roHAMM** (Attack), 1989

![Game screenshot](tvc_game_screen.png)

---

<!-- page:7 -->
A game in Graphics 16 mode

*Resolution 128 x 240 pixels. All colors from the 16-color palette can be used in this graphics mode. A pixel on the screen can be any color from the 16-color palette.*

Bomberman Megablast, 2021

![Bomberman Megablast](placeholder)

---

<!-- page:8 -->
# COLORS

| I | G | R | B | Color | GRAPHICS 16 Color codes in BASIC | GR. 2, 4 palette | Border |
|---|---|---|---|---|---|---|---|
| | | | | | | hex. | dec. | hex. | dec. |
| 0 | 0 | 0 | 0 | Black | 0 | 00 | 0 | 00 | 0 |
| 0 | 0 | 0 | 1 | Dark blue | 1 | 01 | 1 | 02 | 2 |
| 0 | 0 | 1 | 0 | Dark red | 2 | 04 | 4 | 08 | 8 |
| 0 | 0 | 1 | 1 | Dark magenta | 3 | 05 | 5 | OA | 10 |
| 0 | 1 | 0 | 0 | Dark green | 4 | 10 | 16 | 20 | 32 |
| 0 | 1 | 0 | 1 | Dark cyan | 5 | 11 | 17 | 22 | 34 |
| 0 | 1 | 1 | 0 | Dark yellow | 6 | 14 | 20 | 28 | 40 |
| 0 | 1 | 1 | 1 | Gray | 7 | 15 | 21 | 2A | 42 |
| 1 | 0 | 0 | 0 | Black | 8 | 40 | 64 | 80 | 128 |
| 1 | 0 | 0 | 1 | Blue | 9 | 41 | 65 | 82 | 130 |
| 1 | 0 | 1 | 0 | Red | 10 | 44 | 68 | 88 | 136 |
| 1 | 0 | 1 | 1 | Magenta | 11 | 45 | 69 | 8A | 138 |
| 1 | 1 | 0 | 0 | Green | 12 | 50 | 80 | AO | 160 |
| 1 | 1 | 0 | 1 | Cyan | 13 | 51 | 81 | A2 | 162 |
| 1 | 1 | 1 | 0 | Yellow | 14 | 54 | 84 | AB | 168 |
| 1 | 1 | 1 | 1 | White | 15 | 55 | 85 | AA | 170 |

The palette of the TV-Computer

---

<!-- page:9 -->
# MEMORY MAPPING

The default memory mapping when the TV-Computer started:

Page 0: **$0000-3FFF** -> user RAM (**U0** - but **$0000-$19EE *is used by the system***)
Page 1: **$4000-7FFF** -> user RAM (**U1** - user memory, free to use)
Page 2: **$8000-BFFF** -> user RAM (**U2** - user memory, free to use $\rightarrow$ 64 and 64+ models)
Page 3: **$C000-FFFF** -> system ROM (**SYS** - BASIC and system functions)

When the VIDEORAM is ON:

Page 0: **$0000-3FFF** -> user RAM (**U0** - but **$0000-$19EE *is used by the system***)
Page 1: **$4000-7FFF** -> user RAM (**U1** - user memory, free to use)
Page 2: **$8000-BFFF** -> **VIDEORAM**
Page 3: **$C000-FFFF** -> system ROM (**SYS** - BASIC and system functions)

Assembly example:
```z80-asm
SET_VID_ON      ld      A,$50           ; memory mapping: U0, U1, VID, SYS
                ld      ($3),A          ; save value to P_SAVE system variable
                out     ($2),A          ; send value to set memory mapping
```

When the entire 64k memory is paged:

Page 0: **$0000-3FFF** -> user RAM (**U0** - but **$0000-$19EE *is used by the system***)
Page 1: **$4000-7FFF** -> user RAM (**U1** - user memory, free to use)
Page 2: **$8000-BFFF** -> user RAM (**U2** - user memory, free to use $\rightarrow$ 64 and 64+ models)
Page 3: **$C000-FFFF** -> user RAM (**U3** - user memory, free to use $\rightarrow$ 64 and 64+ models)

Assembly example:
```z80-asm
SET_64K_RAM     ld      A,$B0           ; memory mapping: U0, U1, U2, U3
                ld      ($3),A          ; save value to P_SAVE system variable
                out     ($2),A          ; send value to set memory mapping
```

```text
+-----------------------------------------------------------------------------------------------+
|           0000           0    |                                                   | **    |
| Page 0      !          !      | SYS   (00)| U0    (10)| CART  (08)| U3    (18)|       |
|           3FFF       16383    |           |           |           |           |       |
+-------------------------------+-----------+-----------+-----------+-----------+-------+
|           4000       16384    |           |       #   |
| Page 1      !          !      | U1    (00)| VID   (04)|
|           7FFF       32767    |           |           |
+-------------------------------+-----------+-----------+
|           8000       32768    |           |           |
| Page 2      !          !      | VID   (00)| U2    (20)|
|           BFFF       49151    |           |           |
+-------------------------------+-----------+-----------+-----------------------+
|           C000       49152    |                                               | IOMEM |
|             !            !    |                                               |       |
|           DFFF       57343    |                                               |-------+-(C0)|
| Page 3      !            !    | CART  (00)| SYS   (40)| U3    (80)|           |       |
|           E000       57344    |           |           |           |           | EXT   |
|             !            !    |           |           |           |           |       |
|           FFFF       65535    |           |           |           |           |       |
+-----------------------------------------------------------------------------------------------+
```

---

<!-- page:10 -->
# SYSTEM VIDEO CALLS

These system calls are in ROM and are used by BASIC. They are not the fastest solutions, as they support all three graphical modes, but they are suitable for initialization or non-speed-critical tasks.

| Function | Code | Params in register(s) | Error | Assembly example |
| :--- | :--- | :--- | :--- | :--- |
| **VMODE**<br>set video /<br>graphic mode | **04h** | C: graphic mode<br>**0**: Graphics 2 (512x240)<br>**1**: Graphics 4 (256x240)<br>**2**: Graphics 16 (128x240) | **0F7H**<br>invalid<br>graphics<br>mode | ```z80-asm<br>ld C,2 ; param: graphics 16<br>rst $30 ; system call<br>db $4 ; function code<br>``` |
| **PAL**<br>set palette | **0Ch** | DE: point to palette data<br>*4 byte data with palette*<br>*color codes* | - | ```z80-asm<br>ld DE,palette ; palette address<br>rst $30 ; system call<br>db $C ; function code<br>``` |
| **CLS**<br>clear screen | **05h** | - | - | ```z80-asm<br>rst $30 ; system call<br>db $5 ; function code<br>``` |
| **BTEXT**<br>set character<br>position | **03h** | B: column (**1-16;1-32;1-64**)<br>C: line (**1-24**) | **0F9H**<br>invalid<br>position | ```z80-asm<br>ld BC,$0107 ; col.:1; line: 7<br>rst $30 ; system call<br>db $3 ; function code<br>``` |
| **VID_CHOUT**<br>write a char to<br>current pos. | **01h** | C: character code | - | ```z80-asm<br>ld C,$2A ; "*" char code<br>rst $30 ; system call<br>db $1 ; function code<br>``` |
| **VID_BKOUT**<br>write text to<br>current pos. | **02h** | DE: text memory address<br>BC: text length | - | ```z80-asm<br>ld DE,text ; text label<br>ld BC,$1B ; text length<br>rst $30 ; system call<br>db $2 ; function code<br>``` |
| **BABS**<br>set pixel pos.<br>for writing<br>char/text or<br>drawing line | **06h** | DE: X (*horizontal*) position<br>BC: Y (*vertical*) position<br>X: **0 - 1023** (*BASIC pos.*)<br>Y: **0 - 959** (*BASIC pos.*) | **0F9H**<br>invalid<br>position | ```z80-asm<br>ld DE,$CB ; X position<br>ld BC,$64 ; Y position<br>rst $30 ; system call<br>db $6 ; function code<br>``` |
| **BREL**<br>set relative<br>pixel position<br>for text or line | **07h** | DE: horizontal displacement<br>BC: vertical displacement | **0F9H**<br>invalid<br>position | ```z80-asm<br>d DE,$CB ; horiz. disp.<br>ld BC,$64 ; vert. sisp.<br>rst $30 ; system call<br>db $7 ; function code<br>``` |
| **BON**<br>pen **On** | **08h** | *and put a pixel to current*<br>*position* | - | ```z80-asm<br>rst $30 ; system call<br>db $8 ; function code<br>``` |
| **BOFF**<br>pen **Off** | **09h** | Then **BABS** and **BREL** do<br>not draw a line. | - | ```z80-asm<br>rst $30 ; system call<br>db $9 ; function code<br>``` |
| **FILL**<br>fill from<br>current pos. | **0Ah** | You can set the fill position<br>by **BABS** or **BREL** calls. | - | ```z80-asm<br>rst $30 ; system call<br>db $A ; function code<br>``` |
| **DEFC**<br>define<br>character | **0Bh** | C: char code (**128 - 223**)<br>DE: character matrix data –<br>10 bytes (1 byte = 1 line in<br>char matrix, 1 bit = 1 pixel) | **0F8H**<br>invalid<br>character | ```z80-asm<br>ld C,$80 ; char. code<br>ld DE,char_data<br>rst $30 ; system call<br>db $B ; function code<br>``` |

---

<!-- page:11 -->
# SCREEN / VIDEORAM

The screen starting address is **$8000** when the **VIDEORAM** is mapped to **page #2**.

By default, the screen contains **240 lines**; each line is **64 bytes** in all three resolutions.

The screen is sequential in the VIDEORAM.

## VIDEORAM

```text
LINE I                                                            I   CRTC
no.  I   0   I   1   I   2   I   3   I - - - I  61   I   62   I  63  I CHAR. LINE
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
   0 I  8000 I  8001 I  8002 I  8003 I - - - I  803D I  803E  I 803F I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
   1 I  8040 I  8041 I  8042 I  8043 I - - - I  807D I  807E  I 807F I
-----+-------+-------+-------+-------+-------+-------+--------+------+    0
   2 I  8080 I  8081 I  8082 I  8083 I - - - I  80BD I  80BE  I 80BF I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
   3 I  80C0 I  80C1 I  80C2 I  80C3 I - - - I  80FD I  80FE  I 80FF I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
   4 I  8100 I  8101 I  8102 I  8103 I - - - I  813D I  813E  I 813F I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
   5 I  8140 I  8141 I  8142 I  8143 I - - - I  817D I  817E  I 817F I
-----+-------+-------+-------+-------+-------+-------+--------+------+    1
   6 I  8180 I  8181 I  8182 I  8183 I - - - I  81BD I  81BE  I 81BF I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
   7 I  81C0 I  81C1 I  81C2 I  81C3 I - - - I  81FD I  81FE  I 81FF I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
   8 I  8200 I  8201 I  8202 I  8203 I - - - I  823D I  823E  I 823F I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
   9 I  8240 I  8241 I  8242 I  8243 I - - - I  827D I  827E  I 827F I
-----+-------+-------+-------+-------+-------+-------+--------+------+    2
  10 I  8280 I  8281 I  8282 I  8283 I - - - I  82BD I  82BE  I 82BF I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
  11 I  82C0 I  82C1 I  82C2 I  82C3 I - - - I  82FD I  82FE  I 82FF I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
   : I     : I     : I     : I     :   :   I     : I      :    : I     :
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
 232 I  BA00 I  BA01 I  BA02 I  BA03 I - - - I  BA3D I  BA3E  I BA3F I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
 233 I  BA40 I  BA41 I  BA42 I  BA43 I - - - I  BA7D I  BA7E  I BA7F I
-----+-------+-------+-------+-------+-------+-------+--------+------+   58
 234 I  BA80 I  BA81 I  BA82 I  BA83 I - - - I  BABD I  BABE  I BABF I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
 235 I  BACO I  BAC1 I  BAC2 I  BAC3 I - - - I  BAFD I  BAFE  I BAFF I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
 236 I  BB00 I  BB01 I  BB02 I  BB03 I - - - I  BB3D I  BB3E  I BB3F I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
 237 I  BB40 I  BB41 I  BB42 I  BB43 I - - - I  BB7D I  BB7E  I BB7F I
-----+-------+-------+-------+-------+-------+-------+--------+------+   59
 238 I  BB80 I  BB81 I  BB82 I  BB83 I - - - I  BBBD I  BBBE  I BBBB I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
 239 I  BBC0 I  BBC1 I  BBC2 I  BBC3 I - - - I  BBFD I  BBFE  I BBFF I
-----+-------+-------+-------+-------+-------+-------+--------+------+----------
```

---

<!-- page:12 -->
| Graphic mode | Resolution | Colors | Pixels / byte | Screen size |
| :--- | :--- | :--- | :---: | :---: |
| **Graphics 2** | 512 x 240 pixels | 2 colors | 8 | (512x240)/8 |
| **Graphics 4** | 256 x 240 pixels | 4 colors | 4 | (256x240)/4 |
| **Graphics 16** | 128 x 240 pixels | 16 colors | 2 | (128x240)/2 |

The screen size is **15 360** bytes in all graphic modes. *If you switch on all the 256 lines, the screen size is **16 384** bytes.*

The content of a byte depends on the graphics mode.

**1. Graphics 2** – 512 x 240 pixels with 2-color palette (any 2 colors from the 16-color palette)

Each bit is 1 pixel in the byte. If the bit is 0, it displays the color 0 of the palette; if the bit is 1, it shows the color 1.

**2. Graphics 4** – 256 x 240 pixels with 4-color palette (any 4 colors from the 16-color palette)

This is a bit more complicated. Here there are 2 bits per pixel, which can have a value of 0-3, indicating which color of the 4-color palette the pixel will be in. The table below shows you what this looks like.

| Bit #7 | Bit #6 | Bit #5 | Bit #4 | Bit #3 | Bit #2 | Bit #1 | Bit #0 |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Pixel #1<br>color bit #0 | Pixel #2<br>color bit #0 | Pixel #3<br>color bit #0 | Pixel #4<br>color bit #0 | Pixel #1 color<br>bit #1 | Pixel #2 color<br>bit #1 | Pixel #3 color<br>bit #1 | Pixel #4 color<br>bit #1 |

**3. Graphics 16** – 128 x 240 pixels with 16 colors *(plain 16 colors)*

```text
  GRAPHICS 16   2 pixel / byte; pixel order: 1, 2
+---------+---------+---------+---------+---------+---------+---------+---------+
|  Bit 7  |   B6    |   B5    |   B4    |   B3    |   B2    |   B1    |   B0    |
+---------+---------+---------+---------+---------+---------+---------+---------+
|1.p. I   |2.p. I   |1.p. G   |2.p. G   |1.p. R   |2.p. R   |1.p. B   |2.p. B   |
+---------+---------+---------+---------+---------+---------+---------+---------+
```

**I: intensity; G: green; R: red; B: blue**

If the intensity bit is 0, it is the darker version of the color; if it is 1, it is the lighter one. Since intensity is a multiplier on RGB values, there are two blacks in the 16-color palette.

---

<!-- page:13 -->
# PUT IMAGE EXAMPLE

Basic information for putting a picture or a sprite to screen:

Screen memory starting address: **$8000** *(if VIDEORAM is set)*

Width of a line: **64 bytes** *(in all graphic modes)*

Screen height: **240 lines** *(0 - 239)*

Screen position: **$8000** + **Ypos** * **64** + **Xpos**

In the screen position calculation, **Xpos** is the horizontal position in bytes *(0 - 63)*, and **Ypos** is the vertical position in lines *(0 - 239)*.

The bytes of the image are pixels according to the graphics mode you are using. Graphics 4 mode is used in the example code below, which is the default after turning on the TV-Computer.

```z80-asm
SET_VID_ON LD   A,$50                  ; memory mapping: U0, U1, VID, SYS
          LD   ($3),A                 ; put value to P_SAVE system variable
          OUT  ($2),A                 ; send value to port #2
          ; init PUT_IMAGE
          LD   HL,IMAGE_DATA          ; HL -> image data
          LD   DE,$8000+106*64+30     ; DE -> screen pos.; line: 106; col: 30
          LD   A,28                   ; A = image height in pixels
          CALL PUT_IMAGE              ; call put image subroutine
          RET                         ; return to BASIC (not necessary)
          ; PUT_IMAGE - params: HL:image, DE:address; A:image height
PUT_IMAGE LD   BC,64                  ; BC = 64 -> one line on the screen is 64 bytes
          ; image width is 4 bytes, using 4 x LDI to put one line
          LDI                         ; copy 1 byte from (HL) to (DEL) and Dec(BC)
          LDI                         ; copy 1 byte from (HL) to (DEL) and Dec(BC)
          LDI                         ; copy 1 byte from (HL) to (DEL) and Dec(BC)
          LDI                         ; copy 1 byte from (HL) to (DEL) and Dec(BC)
          EX   DE,HL                  ; switch DE <=> HL
          ADD  HL,BC                  ; HL = HL + (64 -Imagewidth) -> new line
          EX   DE,HL                  ; switch back DE <=> HL
          DEC  A                      ; decrement remaining lines
          JP   NZ,PUT_IMAGE           ; if A > 0, then loop
          RET                         ; done, return to caller
          ; the image pixels data in bytes (16x28 pixel -> 4x28 bytes)
IMAGE_DATA DB  48,0,0,192,112,176,208,224,112,240,240,224,112,240,240,224
          DB  48,48,192,192,96,240,240,96,112,240,240,224,112,48,192,224
          DB  48,48,192,192,48,240,240,192,112,192,48,224,112,224,112,224
          DB  48,176,208,192,16,192,48,128,2,112,224,4,7,56,193,12
          DB  7,12,3,14,15,15,15,15,9,14,7,9,120,15,15,225
          DB  112,14,7,224,1,15,15,8,32,0,0,64,48,240,240,192
          DB  16,240,240,128,0,224,112,0,0,14,7,0,3,14,7,12
          END
```

---

<!-- page:14 -->
After running the above assembly example program, you will see this on the screen.

```
 TV COMPUTER BASIC 2.2
 Copyright 1988 VIDEOTON

 42155 bytes free

 ok
 run
 ok
█
```

```
                          (macska figura)
```

---

<!-- page:15 -->
# CRTC 6845

**IMPORTANT!** The *CRTC* uses the concept of **special** *characters* and *lines*. This is not the same as the characters in the texts.

One screen line is **64** *CRTC characters*, and the default 240 lines height screen contains **60** *CRTC lines*.
The entire 256 lines height screen has **64** *CRTC lines*.

A *CRTC line* height is 4 pixels (256 / 64 = 4).

## The CRTC registers

| Reg. | R/W | Unit | Description | Default | |
|---|---|---|---|---|---|
| | | | | **Hex.** | **Dec.** |
| **R0** | **W** | char | (characters / line) - 1 | **63** | **99** |
| **R1** | **W** | char | Displayed chars / line | **40** | **64** |
| **R2** | **W** | char | Horizontal sync position - 1 | **4B** | **75** |
| **R3** | **W** | | Bit 0-3: horiz. sync. Chars; 4-7: vert. sync lines. | **32** | **50** |
| **R4** | **W** | char line | Bit 0-6: (all character lines / screen) - 1 | **40** | **77** |
| **R5** | **W** | TV line | Bit 0-4: additional TV lines | **2** | **2** |
| **R6** | **W** | char line | Bit 0-6: displayed character lines / screen | **3C** | **60** |
| **R7** | **W** | char line | Bit 0-6: vertical sync position - 1 | **42** | **66** |
| **R8** | **W** | | **Bit 0-1**: interlace (0/1); **4-5**: *DISPTMC*<br>**6-7**: char displacement. | **0** | **0** |
| **R9** | **W** | TV line | Bit 0-4: (TV lines / char. Lines) - 1 | **3** | **3** |
| **R10** | **W** | TV line | Bit 0-4: cursor starting line no. in char;<br>5-6: enabled (00) / disabled (01) | **3** | **3** |
| **R11** | **W** | TV line | Bit 0-4: cursor ending line no. | **3** | **3** |
| **R12** | **R/W** | | Bit 0-5: screen start address high byte | **0** | **0** |
| **R13** | **R/W** | | screen start address low byte | **0** | **0** |
| **R14** | **R/W** | | Bit 0-5: raster-interrupt position high byte | **0E** | **14** |
| **R15** | **R/W** | | raster-interrupt position low byte | **FF** | **255** |
| **R16** | **R** | | Bit 0-5: light pen position high byte | | |
| **R17** | **R** | | light pen position low byte | | |

You can **select** a *CRTC register* by the port **$70**.

You can **write or read** a *CRTC register* by the port **$71**.

Please check out the following assembly source code examples.

---

<!-- page:16 -->
# SET RASTRER-INTERUPT POSITION BY CRTC

By default, the Raster-interrupt position is line #239 (*CRTC line 60*) and column (byte) #63.

An example of how to set the raster-interrupt position to the last byte of the line that passed in the parameter.

```z80-asm
SET_RASTER_IT_POS       ; Param: HL - raster-IT position (CRTC line * 64) - 1
        ld      A,$E
        out     ($70),A         ; select CRTC Reg. #14
        ld      A,H
        out     ($71),A         ; set position HIGH byte
        ld      A,$F
        out     ($70),A         ; select CRTC Reg #15
        ld      A,L
        out     ($71),A         ; set position LOW byte
        ret
```

For example, set the raster-interrupt position 16 lines above the bottom of the screen.

```z80-asm
        ; Set the Raster-interrupt position to the last byte of line #240
        ; One line is 64 bytes, and one CRTC line height is 4 pixels.
        ld      HL,(50*64)-1
        call    SET_RASTER_IT_POS
```

## Accurate calculation of raster-interrupt

**Ypos** $\rightarrow$ raster-interrupt vertical position (0-239)
**Xpos** $\rightarrow$ raster-interrupt horizontal position (0-63)

**CharNo** = INT (**Ypos** /4)
**TVLineNo** = **Ypos** – (**CharNo**\*4)
**RasterPosAddr** = **CharNo** \* 64 + **Xpos**

<u>Set CRTC registers for raster-interrupt:</u>

**R14** = INT (**RasterPosAddr** / 256) ; the RasterPosAddr high byte
**R15** = **RasterPosAddr** - INT (**RasterPosAddr** / 256) ; the RasterPosAddr low byte
**R10** = **TVLineNo**
**R11** = **TVLineNo**

**IMPORTANT! Never set Xpos to 0, as this may cause an error!**

**The best practice is to set Xpos to 63. This is the last character of the CRTC line.**

---

<!-- page:17 -->
# SET SCREEN START POSITION BY CRTC

```z80-asm
; Param: HL - screen_offset (value: 0-4095)
; The screen contains 64 CRTC lines and 64 bytes / line
; 64*64 = 4096
; if param HL = 0, the screen starts from the VIDEORAM 1st line
; if param HL = 256, the screen starts from the VIDEORAM 16th line
; if param HL = 640, the screen starts from the VIDEORAM 40th line
SET_SCREEN_START
        ld      A,$C
        out     ($70),A         ; select CRTC Reg. #12
        ld      A,H
        out     ($71),A         ; set screen position HIGH byte
        ld      A,$D
        out     ($70),A         ; select CRTC Reg #13
        ld      A,L
        out     ($71),A         ; set position LOW byte
        ret
```

If you continuously increase the starting address of the screen by one using the CRTC, it will result in a continuous vertical scroll. For each increase, the screen will move by 4 rows of pixels.

---

<!-- page:18 -->
# PORTS

| Dec. | Hex. | R/W | Description |
|:---:|:---:|:---:|---|
| **0** | **0** | **W** | Border port to set border color; bit 1: Blue; 3: Red; 5: Green; 7: Intensity |
| **1** | **1** | **W** | Printer data out port (character to printer) |
| **2** | **2** | **W** | Bit 2-7: memory mapping (It must be set at memory address **02h** first!) |
| **3** | **3** | **W** | Bit 0-3: select keyboard line from matrix; 6-7: Slots 0-3 IOMEM mapping |
| **4** | **4** | **W** | Sound low byte |
| **5** | **5** | **W** | Bit 0-3: sound high byte; 4: sound disable(1); 5: sound IT enable(1); 6-7: tape control (6: left tape connector; 7 right tape connector) |
| **6** | **6** | **W** | 0-1: graphic mode; 1-5: sound volume; 7: printer / STROBE |
| **7** | **7** | **W** | Clear raster/sound-interrupt *(any value)* |
| **15** | **0** | **W** | Bit 4-5: set VIDEORAM bank on 64k+ model; Value = (BANK – 1) * 16 |
| **16** | **10** | **W** | Slot #0: serial line data |
| **17** | **11** | **W** | Slot #0: serial line USART mode select |
| **32** | **20** | **W** | Slot #1: serial line data |
| **33** | **21** | **W** | Slot #1: serial line USART mode select |
| **48** | **30** | **W** | Slot #2: serial line data |
| **49** | **31** | **W** | Slot #2: serial line USART mode select |
| **64** | **40** | **W** | Slot #3: serial line data |
| **65** | **41** | **W** | Slot #3: serial line USART mode select |
| **80** | **50** | **W** | Tape output signal |
| **88** | **58** | **R** | Read keyboard line from the keyboard matrix (first select on port #3) |
| **89** | **59** | **R** | 0-3: Slot 0-3 irq req.; 4: raster/sound irq req.; 5: tape data; 6: B/W(0) / Color (1) mode; 7: printer ACK |
| **90** | **0** | **R** | Bit 0-1: Slot 0 ID; 2-3: Slot 1 ID; 4-5: Slot 2 ID; 6-7: Slot 3 ID <br> ID 00: serial line; ID 10: floppy interface; ID 01: not used; ID 11: not spec. |
| **91** | **0** | **R** | Clearing the sound generator frequency divider for accurate timing |
| **96** | **60** | **W** | Palette color #0 |
| **97** | **61** | **W** | Palette color #1 |
| **98** | **62** | **W** | Palette color #2 |
| **99** | **63** | **W** | Palette color #3 |
| **112** | **70** | **W** | Bit 0-4: CRTC 6845 register selection (value: 0 - 17) |
| **113** | **71** | **R/W** | CRTC 6845 register data |

<br>

Set the **Dark Blue**, **Cyan**, **Dark Red**, and **Yellow** colors palette in **Graphics 4** mode:

```z80-asm
ld A,$1         ; A = Dark Blue color
out ($60),A     ; set Dark Blue color to Palette Color #0
ld A,$51        ; A = Cyan color
out ($61),A     ; set Cyan color to Palette Color #1
ld A,$4         ; A = Dark Red color
out ($62),A     ; set Dark Red color to Palette Color #2
ld A,$54        ; A = Yellow color
out ($63),A     ; set Yellow color to Palette Color #0
```

---

<!-- page:19 -->
Set Border color to Dark Blue

```z80-asm
ld   A,$1       ; A = Dark Blue color
out  ($0),A     ; set border color to Dark Blue
```

Set Graphics 16 mode

```z80-asm
ld   B,2        ; B = 2 → Graphics 16 mode code (0: Graphics 2; 1: Graphics 4)
ld   A,($0B13)  ; A = Port #6 mirror in the memory (system variable)
and  128+64+32+16+8+4 ; clear bit #0 and #1 → graphic mode bits
or   B          ; set graphic mode to bit #0 and #1
ld   ($0B13),A  ; save value to port #6 mirror system variable
out  ($6),A     ; send value to port
```

Set Sound ON

```z80-asm
ld   A,($0B12)  ; A = port #5 mirror from system variable
and  128+64     ; clear low 6 bits
or   $F         ; enable sound sign (bit #4)
ld   ($0B12),A  ; set new value to port #5 mirror system variable
out  ($5),A     ; send new value to port #5
```

Sound

```z80-asm
ld   HL,$E5D    ; HL = octave 4; note #A value (PITCH in BASIC)
ld   A,L        ; A = note low byte
out  ($4),A     ; send low byte to SOUND port
ld   A,($0B12)  ; A = port #5 mirror from system variable
and  128+64+32+16 ; clear low 4 bits for the note high 4 bits
or   H          ; A = port #5 value or note high 4 bits
out  ($5),A     ; send value to port #5
```

Set Sound Volume

```z80-asm
ld   A,$F       ; A = Volume value (0-15)
sla  A          ; shift bits to left
sla  A          ; shift bits to left → A = volume on #2 - #5 bits.
ld   E,A        ; E = A
ld   A,($0B13)  ; A = port #6 mirror system variable
and  128+64+2+1 ; clear #2 - #5 bits (volume bits)
or   E          ; A = port #6 value or Volume value on #2-#5 bits
ld   ($0B13),A  ; set new value to port #6 mirror
out  ($6),A     ; send Volume to port #6
```

---

<!-- page:20 -->
# SYSTEM VARIABLES

SYSTEM variables on U0 (Page 0) memory *(length in bytes)*

| hex addr. | dec.addr. | Length | Name | Decription |
| :--- | ---: | ---: | :--- | :--- |
| **0003** | **3** | **1** | **P_SAVE** | Memory mapping |
| **0030** | **48** | **8** | **OS_ENTRY** | Entry point of ROM functions (rst $30) |
| **0038** | **56** | **8** | **IT_ENTRY** | Entry point if Interrupt Handler |
| **0040** | **64** | **192** | | IDs of the expansion cards |
| **0B00** | **2816** | **8** | **IN_TABLE** | Input assignment table |
| **0B08** | **2824** | **8** | **OUT_TABLE** | Output assignment table |
| **0B10** | **2832** | **1** | **INT_DES** | Interrupt served device |
| **0B11** | **2833** | **1** | **PORT_03** | Memory mirror of Port #3 |
| **0B12** | **2834** | **1** | **PORT_05** | Memory mirror of Port #5 |
| **0B13** | **2835** | **1** | **PORT_06** | Memory mirror of Port #6 |
| **0B14** | **2836** | **1** | **SND_ACTIVE** | FF: sound is in progress |
| **0B15** | **2837** | **1** | **SND_IRQ** | FF: The new sound interrupts what is in progress |
| **0B16** | **2838** | **1** | **STOP_FLAG** | FF: CTRL+ESC pressed *(this stops the BASIC program)* |
| **0B17** | **2839** | **2** | **ST_LIMIT** | Lower limit of the STACK when FILL in progress |
| **0B19** | **2841** | **2** | **HI_MEM** | Highest memory address for BASIC |
| **0B1b** | **2843** | **1** | **P3RAM** | **0:** *Page 3* (U3) RAM test OK; **1:** *Page 3* RAM test fault |
| **0B1C** | **2844** | **1** | **EX_DEF** | Default assignment of expansion card |
| **0B1D** | **2845** | **2** | **INT_INC** | Timer in the Interrupt Handler *(inc by every 20 ms)* |
| **0B1F** | **2847** | **1** | **IRQ_STAT** | Enabling IRQ for the expansion cards |
| **0B20** | **2848** | **1** | **INT_FLAG** | Interrupt handling in progress |
| **0B21** | **2849** | **1** | **WARM_FLAG** | FF: "warm" reset in progress - stop program, screen reset |
| **0B22** | **2850** | **1** | **COLD_FLAG** | FF: "warm" reset is disabled |
| **0B23** | **2851** | **20** | **INFUNC** | The initial part of the system functions |
| **0B37** | **2871** | **10** | **OUTFUNC** | The ending part of the system functions |
| **0B41** | **2881** | **8** | **INT_EXIT** | The initial part of the Interrupt Handler |
| **0B49** | **2889** | **2** | **STACKT** | Temporary storage for Stack Pointer |

## TAPE variables

| hex addr. | dec.addr. | Length | Name | Decription |
| :--- | ---: | ---: | :--- | :--- |
| **0B6B** | **2923** | **1** | **BUFFER** | **0:** not buffered; **FF:** bufferes file |
| **0B6C** | **2924** | **1** | **REMRED** | Select tape motor control |
| **0B6D** | **2925** | **1** | **PROTECT** | **0:** not protected; **FF:** protected file |
| **0B6E** | **2926** | **1** | **EOF** | **FF:** end of file |
| **0B6F** | **2927** | **2** | **MUDDLE** | CRC base value |

---

<!-- page:21 -->
## LINE, BORDER and TEXT variables

| hex addr. | dec.addr. | Length | Name | Decription |
| :--- | :--- | :---: | :--- | :--- |
| **0B4B** | **2891** | **1** | **L_MODE** | Line overwriting mode<br>*(Values: **0**: overwrite; **1**: OR; **2**: AND; **3**: XOR)* |
| **0B4C** | **2892** | **1** | **L_STYLE** | Line drawing style |
| **0B4D** | **2893** | **1** | **INK** | Line / text color<br>*(Palette index or color in Graphics 16)* |
| **0B4E** | **2894** | **1** | **PAPER** | Text background color<br>*(Palette index or color in Graphics 16)* |
| **0B4F** | **2895** | **1** | **BORDER** | Border color (*Bit 7*: Intensity; *5*: Green; *3*: Red; *1*: Blue) |
| **0B50** | **2896** | **1** | **V_FLAG** | Char overwriting flag $\rightarrow$ **0**: overwrite; **1**: invisible ink;<br>**2**: transparent background; **3**: invisible + transparent |

### L_STYLE – line drawing styles

```text
STYLE  1 : ____________________________________________________________________
STYLE  2 : ....................................................................
STYLE  3 : - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
STYLE  4 : -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
STYLE  5 : . . . + . . . + . . . + . . . + . . . + . . . + . . . + . . . + . . . + .
STYLE  6 : --- - --- - --- - --- - --- - --- - --- - --- - --- - --- - --- - --- - -
STYLE  7 : - - - + - - - + - - - + - - - + - - - + - - - + - - - + - - - + - - - + -
STYLE  8 : -- - -- - -- - -- - -- - -- - -- - -- - -- - -- - -- - -- - -- - -- - -- -
STYLE  9 : — — • — — • — — • — — • — — • — — • — — • — — • — — • — — • — — • — — • — — • — — • — — •
STYLE 10 : --- ---- --- ---- --- ---- --- ---- --- ---- --- ---- --- ---- --- ---- --- ----
STYLE 11 : ---- - ---- - ---- - ---- - ---- - ---- - ---- - ---- - ---- - ---- - ---- - ----
STYLE 12 : --- - --- - --- - --- - --- - --- - --- - --- - --- - --- - --- - --- - --- - ---
STYLE 13 : — . — . — . — . — . — . — . — . — . — . — . — . — . — . — . — . — . — . — . — . — . — .
STYLE 14 : -- • -- • -- • -- • -- • -- • -- • -- • -- • -- • -- • -- • -- • -- • -- • -- • -- • -- • -- • -- •
```

## BASIC variables

| hex addr. | dec.addr. | Length | Name | Decription |
| :--- | :--- | :---: | :--- | :--- |
| **0008** | **8** | **25** | | BASIC error handling routines |
| **0021** | **33** | **14** | **USRTAB** | BASIC **EXT** instructions address table |

## SERIAL LINE variables

| hex addr. | dec.addr. | Length | Name | Decription |
| :--- | :--- | :---: | :--- | :--- |
| **0B69** | **2821** | **1** | **BAUD** | Serial line speed in BAUD |
| **0B6A** | **2822** | **1** | **FORMAT** | USART mode |
| **0B71** | **2829** | **1** | **SER_OK** | Clock frequency **0**: OK; **FF**: not OK |

---

<!-- page:22 -->
# KEYBOARD variables

| hex addr. | dec.addr. | Length | Name | Decription |
| :--- | :---: | :---: | :--- | :--- |
| **0B51** | **2897** | **10** | **PICTURE** | Keyboard matrix 10 lines *(filled by the Interrupt Handler)* |
| **0B5B** | **2907** | **10** | **OLD_PICT** | Previous keyboard matrix |
| **0B65** | **2917** | **1** | **DELAY_KEY** | Auto-repeat delay |
| **0B66** | **2918** | **1** | **LOCK_KEY** | CAPS / SHIFT / ALT states |
| **0B67** | **2919** | **1** | **RATE_KEY** | Auto-repeat speed in 20 ms |
| **0B68** | **2920** | **1** | **HOLD_DIS** | FF: CTLR+P has no effect |

## Keyboard Matrix

| LINE | PICTURE hex. | dec. | B7 | B6 | B5 | B4 | B3 | B2 | B1 | B0 |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **0** | **0B51** | **2897** | !<br>4 | ' | ± | /<br>6 | &<br>0 | "<br>2 | +<br>3 | %<br>5 |
| **1** | **0B52** | **2898** | =<br>7 | Ö | Ó | #<br>* | Ü | )<br>9 | (<br>8 | ^ |
| **2** | **0B53** | **2999** | R | Q | @ | Z | $<br>: | W | E | T |
| **3** | **0B54** | **2900** | U | P | Ú | {<br>[ | Ő | O | I | }<br>] |
| **4** | **0B55** | **2901** | F | A | >< | H | \<br>\ | S | D | G |
| **5** | **0B56** | **2902** | J | É | Ű | RET | Ä | L | K | DEL |
| **6** | **0B57** | **2903** | V | Y | LOCK | N | SHIFT | X | C | B |
| **7** | **0B58** | **2904** | M | = | SPACE | CTRL | ESC | . | ?<br>, | ALT |
| **8** | **0B59** | **2905** | | LEFT | RIGHT | ACC | FIRE | DOWN | UP | INS |
| **9** | **0B5A** | **2906** | | LEFT | RIGHT | ACC | FIRE | DOWN | UP | |

**Line 8: internal and Joystick #1; Line 9: Joystick #2**

<u>Get joystick example:</u>

```z80-asm
ld      A,($0B59)           ; register A = keyboard matrix line #8 - joystick #1
and     64                  ; clear all bits except joystick LEFT
call    nz,MOVE_LEFT        ; if not zero then call MOVE_LEFT subroutine
ld      A,($0B59)           ; A = keyboard matrix line #8 - joystick #1 (again)
and     32                  ; clear all bits except joystick RIGHT
call    nz,MOVE_RIGHT       ; if not zero then call MOVE_RIGHT subroutine
ld      A,($0B59)           ; A = keyboard matrix line #8 - joystick #1 (again)
and     8                   ; clear all bits except joystick FIRE
call    nz,FIRE             ; if not zero then call FIRE subroutine
```

---

<!-- page:23 -->
# SYSTEM AREAS

SYSTEM areas on U0 (Page 0) memory *(length in bytes)*

| hex addr. | dec.addr. | Length | Name | Decription |
| :--- | :--- | :--- | :--- | :--- |
| **0100** | **256** | **1600** | | ASCII screen (**64** column x **25** lines) \* |
| **0740** | **1856** | **960** | | Matrices of definable chars (chr: **128 - 223** x **10** bytes)\*\* |
| **0B72** | **2930** | **15** | | Video working area |
| **0B81** | **2945** | **100** | | I/O working area |
| **0BE5** | **3045** | **10** | | Keyboard working area |
| **0BEF** | **3055** | **1** | | Sound working area |
| **0BF0** | **3056** | **600** | | Tape working area \*\*\* |
| **0E48** | **3656** | **80** | | Editor working area \* |
| **0E98** | **3736** | **20** | **PROG_ID** | "TV COMPUTER BASIC" text *(from ROM v1.3)* |
| **0EAC** | **3756** | **2048** | **STACK** | System STACK |
| **16AC** | **5804** | **835** | | BASIC working area \*\*\*\* |

\* You are free to use these memory areas.

\*\* You can use this memory area freely if you are not using the #128 - #223 characters.

\*\*\* If you don't save / load files, you can use this memory area freely.

\*\*\*\* If you are not using BASIC / SYSTEM functions, you are free to use these memory areas.

---
