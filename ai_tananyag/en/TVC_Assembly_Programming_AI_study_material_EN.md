# Videoton TV-Computer (TVC) – assembly (Z80) programming
## AI study material: hardware, memory, video, sound, keyboard, system calls

> **Purpose.** This document is written so that an AI (or a programmer) can **write working Z80 assembly programs for the Videoton TV-Computer (TVC)**.
> **Principle.** Every statement comes from the documents of the `tvcdoc` repo (see the source codes below). Where the sources **contradict each other**, `⚠ CONTRADICTION` is shown and I state which one should be considered authoritative, and why. Where something is **not documented**, this is stated, I invent nothing.
> **Language.** English translation of the Hungarian original; assembly mnemonics, register names and the system variable names are unchanged originals.
> **Emphasis.** On the properties in which the TVC **differs from other Z80 machines** (e.g. the ZX Spectrum): paged memory, RST vectors in RAM, bitmap video memory with 3 modes and a palette, the CRTC 6845, port mirrors, sound, the keyboard matrix, the RST 30H "function calls".

---

## 0. Source codes (for the references)

| Tag | Document (file in the repo) |
|---|---|
| **[MUSZ]** | `TVC műszaki ismertető.md` – short technical description |
| **[PG]** | `TV-Computer Programming Guide - Feb 9 2023.md` – English programming guide (graphics modes, ports, system variables) |
| **[GRAF]** | `TVC_Grafika_Gepi_kodban_2023.februar_23.md` (and the 2019 version) – Zsolt Bertók: programming graphics and sound in machine code |
| **[OS]** | `operaciosrendszer.md` – the "Operating system" book (Videoton) |
| **[HW]** | `tvchardver.md` – the "TVC hardware" book |
| **[ROM-K]** | `Kaszanyiczki Laszlo - A Videoton TV-Computer ROM listaja.md` |
| **[ROM-L]** | `tvcrom.md` / `TVC_ROM_20190617.md` – László Ludányi: The ROM program of the TV-Computer |
| **[GK]** | `Gepi kodu programozas kezdoknek.md` – "Machine-code programming for beginners" |
| **[PLUS]** | `tvc64k_plus.md` – the 64k+ machine and the BASIC 1.3/2.0 supplements |
| **[BSEG]** | `basicprogramozasisegedlet.md` – BASIC programming aid (memory layout, USR/EXT) |
| **[VTDOS]** | `VT DOS operacios rendszer.md` – VT-DOS user/programmer manual |
| **[FLOPPY]** | `tvcvt-doskompfdiszk.md` – VT-DOS compatible floppy interface (FISH, DISKIO, MDD) |
| **[UPM]** | `tvc_upm_oprendszer.md`, `upm.md` – UPM (CP/M 2.2 compatible) |
| **[GE]** | `TVC Game Engine v0.1.md` – TRSE Pascal game engine (sprite format, memory use) |
| **[MEMC]**, **[PORT]**, **[RST]** | `TVC-Memóriacímek.pdf` (system variables), `TVC_portok.pdf` (I/O ports), `TVC_RST$30_kódok.pdf` (RST 30H function codes) – tabular summaries; they agree with the corresponding parts of this material |
| **[HBFSRC]** | `hbf/*.asm`, `hbf/RAM_terkep.txt`, `hbf/info.txt` – reverse-engineered source of the floppy interface ROM |
| **[VTSRC]** | `vtdos/vtdos12.asm`, `vtdos/valtozok.txt` – reverse-engineered source of the VT-DOS 1.2 cartridge |
| **[CAS]**, **[MON]** | the cassette handling and MONITOR chapters of [OS], [GK] |

Notation: hexadecimal numbers as `0B13H` or `$0B13`; where the source gives decimal, I give that too. `U0..U3`, `SYS`, `VID`, `EXT`, `IOMEM`, `CART` are the names of the physical memories (see chapter 2).

---

## 1. Overview of the machine

### 1.1 Types and basic data

| Property | Value | Source |
|---|---|---|
| Types | TV-Computer **32k** (49100), **64k** (49101), **64k+** (49108) | [PLUS] |
| CPU | Z80A, **3.125 MHz** (320 ns clock), 158 instructions | [MUSZ] |
| Clock origin | 25 MHz crystal; divided to 12.5 / 6.25 / 3.125 MHz | [MUSZ][HW] |
| User RAM | 32 kB (expandable to 64) or 64 kB; **4 pages of 16 kB: U0..U3** | [MUSZ] |
| Video memory | **16 kB** separate, dual-ported RAM (32k/64k); **4×16 kB** in the 64k+ type | [PG][OS] |
| System ROM | 16 kB (SYS) + 8 kB supplement (EXT; of which 4 kB is used according to the original description), BASIC + operating system | [MUSZ] |
| Program module (cartridge) | max. 16 kB ROM (CART), left-hand connector | [MUSZ] |
| Expansion card slots | 4; per card max. 8 kB ROM/RAM (IOMEM) | [MUSZ] |
| Display controller | **MC6845 CRTC** ("reinterpreted" for graphics) | [PG][OS] |
| Frame rate | 314 lines/frame, 15625 Hz per line → **49.76 Hz** (20.096 ms) | [MUSZ][OS] |
| Sound | 1 channel, programmable square wave + 4-bit amplitude (16 levels) | [PG][OS] |
| Sprites | **no hardware sprites** (the TV game module – 4 sprites – was only a plan) | [PG][MUSZ] |
| Character mode | **none** – characters are drawn onto the bitmap by software | [PG] |
| Keyboard | 57 alphanumeric + 9 editing/function keys, built-in joystick; 2 external joysticks | [MUSZ] |
| Other | 2 cassette connectors (with motor control), Centronics printer, PAL composite + RGB + UHF output, black-and-white/colour switch (readable from a program) | [MUSZ][OS] |
| Software | in ROM: BASIC (1.2, 1.3, 2.0/2.1/2.2) + OS; disk systems: VT-DOS, UPM | [PG][PLUS] |

### 1.2 Very important things to know (summary list)

1. **Several kinds of physical memory can be paged into the Z80's address space, divided into four 16 kB pages,** through port 02H. In the default state (after BASIC starts): `U0, U1, U2, SYS` (port 02H = `70H`). The **video memory is NOT paged in by default** – the program must page it into page 2 (`$8000..$BFFF`) if it wants to write to it directly. (chapter 2)
2. **The paging value always goes to two places:** first into the `P_SAVE` system variable (address `0003H`), then to port 02H (`LD A,x : LD (3),A : OUT (2),A`). Otherwise an OS system call or the interrupt restores the old paging.
3. **U0 RAM is at 0000H..3FFFH, it is not ROM.** The restart vectors (RST 8/10/18/30/38) are in RAM, the OS fills them in at start-up. `0000H..19EEH` is the area of the OS and BASIC; **your own program lives only above `19EFH` (6639)** (the start address of the BASIC program) or in the areas left free. (chapters 3 and 9)
4. **Three kinds of video mode on the same 15,360-byte (240 lines × 64 bytes) bitmap:** Graphics 2 (512×240, 2 colours), Graphics 4 (256×240, 4 colours), Graphics 16 (128×240, 16 colours). **Every line is always 64 bytes.** The pixel bit layout differs per mode – in the 4-colour mode the 2 colour bits are **not adjacent** (they are in the upper and lower nibble of the byte). (chapter 4)
5. **Colours come from palette registers (60H..63H)** in the 2- and 4-colour modes; in the 16-colour mode the 4 bits of the pixel are the IGRB colour itself. Of the 16 colours **two are black** (really 15 colours). (chapter 4)
6. **Writing the border colour to port 00H has an effect only for a moment,** because the interrupt handler rewrites it at every interrupt with the value of the `BORDER` system variable (`0B4FH`). The border colour must be set by changing the `BORDER` variable. (4.6)
7. **To write the mixed-purpose ports (03H, 05H, 06H) the "mirror image" in memory must be used** (`0B11H`, `0B12H`, `0B13H`), otherwise the bits of other functions are overwritten too. (chapter 8)
8. **Interrupt: IM 1**, it jumps to address 0038H; the ROM interrupt runs once per frame (20 ms) (CRTC "cursor" output), it reads the keyboard (`PICTURE`), increments the timer (`INTINC`), writes the border colour. Frame synchronisation is obtained with the `HALT` instruction. (chapter 7)
9. **The keyboard is a 10×8 matrix,** the joysticks are part of it too. With direct port reading (58H) pressed = **0**; in the `PICTURE` system variable (filled by the ROM interrupt) pressed = **1**. (chapter 6)
10. **Function call: `RST 30H` + one byte function code** (not CALL address). The routines are slow; for speed-critical parts the hardware must be handled directly. (chapter 5)
11. **BASIC uses the top (3rd) page as ROM, so even on a 64k machine it can use only 48 kB;** machine-code programs can also use U3 (`C000H..FFFFH`) with paging. (2.5)
12. **The interrupt and the system call go through U0 (0000H..):** the 0038H vector is in U0 RAM, on entry it pages in `70H` (U0,U1,U2,SYS), and restores the paging from P_SAVE. If you page **something other than U0 into LAP0,** disable interrupts (`DI`), do not issue system calls, and change the stack pointer. (2.3, chapter 7)

### 1.3 Comparison with other Z80 machines *(general knowledge – not from the TVC documents, as context)*

> At the user's request I briefly compare the TVC with typical Z80 home computers (e.g. the ZX Spectrum). **This section does not come from the repo documents**, it only serves a quick overview of the differences; the statements about the TVC in the other chapters are tied to sources.

| Topic | Typical (e.g. Spectrum) | TVC (from the sources) |
|---|---|---|
| 0000H.. | ROM | **RAM (U0)**; the vectors are filled in by the OS |
| Memory management | fixed map | **4 pages, paging with port 02H**, P_SAVE mirror |
| Video memory | fixed address, accessible | **separate 16 kB, must be paged into** page 2; CPU access is time-shared with the CRTC (clock stretching) |
| Image format | colour attribute blocks | **pure bitmap**, 3 modes, every pixel carries its colour (palette/IGRB) |
| Video address | complex (interleaved) | **linear**: `$8000 + row*64 + column` |
| Keyboard | port address lines | 10-row matrix: **port 03H low 4 bits = row select, 58H = columns** |
| Sound | 1-bit port | **programmable frequency divider (12 bit) + 4-bit amplitude** |
| Interrupt | 50 Hz | IM 1, 20.096 ms, **the source can be reprogrammed with the CRTC** (raster interrupt) |
| System call | – | **RST 30H + function code**, assignable devices (I/O redirection) |

---

## 2. Memory and paging

### 2.1 The physical memories and the pages

The Z80's 64 kB address space is divided into 4 **pages (LAP0..LAP3)** of 16 kB:

| Page | Address range | Dec. |
|---|---|---|
| LAP0 | `0000H..3FFFH` | 0..16383 |
| LAP1 | `4000H..7FFFH` | 16384..32767 |
| LAP2 | `8000H..BFFFH` | 32768..49151 |
| LAP3 | `C000H..FFFFH` | 49152..65535 |

Physical memories [OS 2.2, 2.3]:

| Name | Content |
|---|---|
| **U0, U1, U2, U3** | user RAM, 4×16 kB (in the 32k type U2, U3 only with external expansion) |
| **SYS** | 16 kB system ROM (BASIC + OS) |
| **EXT** | 8 kB system ROM supplement (`E000H..FFFFH` in page 3) |
| **IOMEM** | the 8 kB ROM/RAM of the selected expansion card (`C000H..DFFFH` in page 3) – together with EXT it counts as one page |
| **VID** | video memory 16 kB (in the 64k+ type one of 4 banks of 16 kB) |
| **CART** | program module ROM, max. 16 kB |

Which physical memory can appear in which page:

| Physical memory | Can appear in |
|---|---|
| SYS | LAP0, LAP3 |
| U0 | LAP0 |
| U1 | LAP1 |
| U2 | LAP2 |
| U3 | LAP3 and LAP0 (**into LAP0 only** the expanded 32k type and the **64k+** can do it; the plain 64k type with a gate circuit added later) |
| VID | LAP2; **64k+: LAP1 too** |
| EXT, IOMEM | LAP3 |
| CART | LAP0, LAP3 |

### 2.2 Port 02H (the paging register) – bit layout

```
PORT 02H (OUT, write only) – mirror: P_SAVE = 0003H
 b7 b6 | b5   | b4 b3 | b2   | b1 b0
 LAP3  | LAP2 | LAP0  | LAP1 | (unused)
```

| Bits | Page | Values (hex = the number to add to the port value) |
|---|---|---|
| b7,b6 | **LAP3** | `00`: CART (`00H`) · `01`: SYS (`40H`) · `10`: U3 (`80H`) · `11`: EXT/IOMEM (`C0H`) |
| b5 | **LAP2** | `0`: VID (`00H`) · `1`: U2 (`20H`) |
| b4,b3 | **LAP0** | `00`: SYS (`00H`) · `01`: CART (`08H`) · `10`: U0 (`10H`) · `11`: U3 (`18H`) |
| b2 | **LAP1** | `0`: U1 (`00H`) · `1`: VID (`04H`, **only 64k+**) |

The value of the port is the **sum** of the values in brackets of the selected memories. Examples [OS, PG, GRAF, VTSRC]:

| Value | LAP0 | LAP1 | LAP2 | LAP3 | Note |
|---|---|---|---|---|---|
| `00H` | SYS | U1 | VID | CART | **after a hardware RESET** |
| `70H` | U0 | U1 | U2 | SYS | **BASIC/OS default state** |
| `50H` | U0 | U1 | VID | SYS | video memory at `$8000` (the typical case) |
| `B0H` | U0 | U1 | U2 | U3 | full 64 kB RAM |
| `90H` | U0 | U1 | VID | U3 | (the "MEM_48K_VID" of the Game Engine) |
| `30H` | U0 | U1 | U2 | CART | program module into page 3 |
| `F0H` | U0 | U1 | U2 | EXT/IOMEM | system ROM supplement / card memory |
| `24H` | SYS | VID | U2 | CART | (HW example; only 64k+) |
| `38H` | U3 | U1 | U2 | CART | VT-DOS: U3 in page 0 (not on the plain 64k) |

### 2.3 The rules of paging (mandatory!)

1. **Order:** first write the new value into the **`P_SAVE` (0003H)** cell, then `OUT (2),A`. A system call and the interrupt change the paging (`U0,U1,U2,SYS` = 70H), and on return restore the value of `P_SAVE` to port 02H. [OS 2.3]

   ```z80-asm
   SET_VID_ON:  LD   A,$50        ; U0, U1, VID, SYS
                LD   ($0003),A    ; P_SAVE
                OUT  ($02),A      ; paging
                RET
   SET_VID_OFF: LD   A,$70        ; U0, U1, U2, SYS
                LD   ($0003),A
                OUT  ($02),A
                RET
   ```
   (According to [GRAF] P_SAVE works only if U0 is paged in, because address 0003H is in U0.)

2. **Preferably always have U0 in LAP0** – the system variables, the stack (the system's 2 kB stack: `0EACH..16ABH`), the RST vectors are here. If you do page something else into LAP0: disable interrupts first, do not issue system calls, and change the stack pointer. [OS 2.3.1]
3. **Do not page out the memory from under your running program.** E.g. code running at `$8000..$BFFF` cannot see its own area if VID is there. [OS 2.3.1][GE 6.1]
4. **The system stack must not be in page 2 or 3:** "the operating system does not work if the stack is placed in page 2 or 3" (for system calls/interrupts). [OS 2.5]
5. The interrupt handler pages in `U0,U1,U2,SYS` (70H) on entry and on return restores according to `P_SAVE`. Therefore **it does not matter during the interrupt if VID is in page 2** – provided P_SAVE is correct. [OS 3.2]
6. **EXT/IOMEM selection:** with EXT paged into LAP3 (`F0H` is the usual), bits **b7,b6** of port 03H select which slot's (CSTL0..3) 8 kB memory is visible (`C000H..DFFFH`); `E000H..FFFFH` is always the system ROM supplement. The other bits of port 03H give the keyboard row selection, therefore the **`0B11H` mirror** must be used. [OS 2.3.3]

   ```z80-asm
   ; paging in the memory of the card in expansion slot 1 (OS example)
        LD   A,$F0 : LD ($0003),A : OUT ($02),A  ; U0,U1,U2,EXT
        LD   A,($0B11)    ; mirror of PORT03
        AND  $3F          ; clear b7,b6
        OR   $40          ; b7,b6 = CSTL1
        LD   ($0B11),A
        OUT  ($03),A
        ; ... processing ...
        LD   A,$70 : LD ($0003),A : OUT ($02),A
   ```
7. **U3 (C000H–FFFFH) as RAM** can be used to store machine programs; at power-on the system tests it too; the result is shown by `P3RAM` (`0B1BH`) (0 = good). BASIC itself **cannot** use U3. [OS 2.3]
8. For the machine to work at least 16 kB RAM (U0) and the 16 kB video memory must be fault-free. [OS 2.3]

### 2.4 The ROM parts and the jump between SYS ↔ EXT

Part of the system is in EXT, therefore the ROM code does paging. At the end of the two ROMs there is such a "bridge" [OS 2.3.2]:

```z80-asm
; in the SYS ROM                    ; in the EXT ROM
 PUSH AF                             PUSH AF
 LD   A,0F0H   ; U0,U1,U2,EXT        LD   A,70H   ; U0,U1,U2,SYS
 LD   (3),A                          LD   (3),A
 OUT  (2),A                          OUT  (2),A
 POP  AF                             POP  AF
 JP   (HL)     ; HL = continuation   JP   (HL)
```

### 2.5 Usable memory (a machine program running under BASIC)

- **HI_MEM** (`0B19H`, 2 bytes, decimal `2841`): the highest usable RAM address; on a fault-free 64k machine `0BFFFH` (49151), on a 32k `07FFFH`. Its value is set by the memory test; it can be reduced to reserve space (the `HI_MEM_SET` function, 5.6). BASIC takes HI_MEM into account only for certain commands (NEW, RUN). [OS 2.3, 7.1]
- The **start of the BASIC program area is `19EFH` (6639)**; above it is free RAM up to HI_MEM. At start-up BASIC prints: `42155 bytes free` (v2.2; older `42255`); on a 32k machine about 25 kB, on a 64k about 41 kB is free. [GRAF][MUSZ]
- `0000H..19EEH` is the OS/BASIC area. Within it the following are **freely usable** (according to the sources): of `0100H..06FFH` the ASCII screen copy (if you do not use the editor), the 25th ASCII row (`0700H..073FH`, except the connection points of 64k+/BASIC 2.0!), `0740H..0AFFH` (if you do not use characters with codes 128–223), the cassette work area `0BF0H..0E47H` (if there is no cassette/file operation), the BASIC work area (if you do not use BASIC/ROM functions). Detailed table: chapter 8.3.
- The **system stack is 2048 bytes** (`0EACH..16ABH`); an average program manages with a 40-byte stack. It is worth putting your own stack pointer into page 0/1 (or low page 2, if you do not call the OS). [GRAF 15]
- The monitor (MONITOR) program in [GK] occupies `19EFH..2D3FH`; the recommended program area there is `2D40H..0BFFFH`. [GK 4.1]

### 2.6 Paging U3 into page 0, and VT-DOS

The `U3 → LAP0` paging is used by VT-DOS; the 64k+ and the expanded 32k type can do it, the plain 64k only with a hardware modification. [OS 2.3] The paging values occurring in the VT-DOS source: `18H` (U3,U1,VID,CART), `20H`, `30H`, `38H` (U3,U1,U2,CART), `90H`, `B0H`, `B8H`, `F0H`, `F8H` (U3,U1,U2,EXT). [VTSRC]

---

## 3. Map of page 0 (U0 RAM) – RST vectors, system variables, free areas

In the TVC the **start of memory is RAM** (U0); at the fixed addresses used by the Z80 (RST 00..38H, IM 1 vector) the OS fills in the instructions at start-up. Therefore they **can be overwritten** (but only with care). [ROM-L 2.1–2.3]

### 3.1 Map

| Address (hex) | Dec. | Length | Name | Content / role | Source |
|---|---|---|---|---|---|
| `0000..0002` | 0 | 3 | | unused – **RST 00 is not used** | [ROM-L] |
| `0003` | 3 | 1 | **P_SAVE** | mirror of the 02H paging port (see 2.3) | [PG][OS] |
| `0004..0007` | | 4 | | unused | [ROM-L] |
| `0008..` | 8 | 25 | | **RST 8**: BASIC error handler entry; the error code is directly in the byte after RST 8 | [PLUS][ROM-L] |
| `0010` | 16 | | | **RST 10H**: error check for the error code in register A (`RET Z` if A=0, otherwise BASIC error) – can be used after an OS call | [PLUS][ROM-L] |
| `0018` | 24 | | | **RST 18H**: calling built-in BASIC routines (`JP FB82` in the ROM); after RST 18H come routine numbers, with b7=1 on the last | [PLUS][ROM-L] |
| `001B` | 27 | | | helper routine: `LD (001FH),A / RST 30H / DB nn / RET` – calls the OS with the function code in A | [ROM-L] |
| `0021..002E` | 33 | 14 | **USRTAB** | the machine-code routine addresses (2 bytes each) of the **EXT0..EXT6** BASIC statements | [BSEG][ROM-L] |
| `002F` | 47 | 1 | | free | [ROM-L] |
| `0030` | 48 | 8 | **OS_ENTRY** | **RST 30H** (function call) entry: `JP 0B23H` | [PG][ROM-L] |
| `0033..0037` | | 5 | | unused | [ROM-L] |
| `0038` | 56 | 8 | **IT_ENTRY** | **IM 1 interrupt** entry: `PUSH AF / LD A,70H / OUT (2),A / JP C412H` (the ROM IT routine; the address is version-dependent, "not guaranteed") | [OS][ROM-L] |
| `0040..00FF` | 64 | 192 | | expansion-card identifiers and I/O buffers (30H bytes per card: `0040`, `0070`, `00A0`, `00D0`) | [OS] |
| `0100..073F` | 256 | 1600 | | **the ASCII screen copy of the editor** (25 rows × 64 characters; the 25th row is not used) | [OS][PG] |
| `0740..0AFF` | 1856 | 960 | **RAM_FONT** | the 10-byte matrices of the characters with codes **128–223 (80H–DFH)** | [OS] |
| `0B00..0B07` | 2816 | 8 | **IN_TABLE** | input assignment table (1 byte per class) | [OS] |
| `0B08..0B0F` | 2824 | 8 | **OUT_TABLE** | output assignment table | [OS] |
| `0B10` | 2832 | 1 | **INT_DES** | devices served by the cursor/sound IT (default `FCH`) | [OS] |
| `0B11` | 2833 | 1 | **PORT03** | mirror of port 03H | [OS] |
| `0B12` | 2834 | 1 | **PORT05** | mirror of port 05H | [OS] |
| `0B13` | 2835 | 1 | **PORT06** | mirror of port 06H | [OS] |
| `0B14` | 2836 | 1 | **SND_ACTIVE** | `FFH`: a sound is in progress | [OS] |
| `0B15` | 2837 | 1 | **SND_IRQ** | `FFH`: a new TONE_SET interrupts the sound in progress | [OS] |
| `0B16` | 2838 | 1 | **STOP_FLAG** | `FFH`: CTRL+ESC was pressed | [OS] |
| `0B17` | 2839 | 2 | **ST_LIMIT** | lower limit of the system stack for FILL (default `0F10H`) | [OS 2.5] |
| `0B19` | 2841 | 2 | **HI_MEM** | highest usable RAM address | [OS] |
| `0B1B` | 2843 | 1 | **P3RAM** | `0`: U3 RAM good, `FFH`: faulty | [OS] |
| `0B1C` | 2844 | 1 | **EX_DEF** | expansion card default assignment | [OS] |
| `0B1D` | 2845 | 2 | **INTINC** | **16-bit counter, incremented by the ROM interrupt every 20.096 ms** | [OS] |
| `0B1F` | 2847 | 1 | **IRQ_STAT** | IT enable after the OS IT (default 1 = cursor) | [OS] |
| `0B20` | 2848 | 1 | **INT_FLAG** | `FFH`: during interrupt servicing | [OS] |
| `0B21` | 2849 | 1 | **WARM_FLAG** | `FFH`: warm RESET in progress | [OS] |
| `0B22` | 2850 | 1 | **COLD_FLAG** | `FFH`: warm RESET is forbidden | [OS] |
| `0B23..0B36` | 2851 | 20 | **INFUNC** | the RAM-resident initial part of the RST 30H calls | [OS] |
| `0B37..0B40` | 2871 | 10 | **OUTFUNC** | the closing part of the function call | [OS] |
| `0B41..0B48` | 2881 | 8 | **INT_EXIT** | the closing part of the interrupt (P_SAVE restore, `POP AF`, `EI`, `RET`) | [OS] |
| `0B49` | 2889 | 2 | **STACKT** | temporary storage of the stack pointer | [OS] |
| `0B4B` | 2891 | 1 | **L_MODE** | line crossing (point drawing) mode: 0 overwrite, 1 OR, 2 AND, 3 XOR | [OS][PG] |
| `0B4C` | 2892 | 1 | **L_STYLE** | line type | [OS] |
| `0B4D` | 2893 | 1 | **INK** | ink colour (in 2/4-colour mode a palette index, in 16-colour the colour) | [OS] |
| `0B4E` | 2894 | 1 | **PAPER** | paper colour | [OS] |
| `0B4F` | 2895 | 1 | **BORDER** | **border colour**, the interrupt writes port 00H from this | [OS] |
| `0B50` | 2896 | 1 | **V_FLAG** | character overwrite flag (0..3) | [OS] |
| `0B51..0B5A` | 2897 | 10 | **PICTURE** | the 10 rows of the keyboard matrix (filled by the ROM IT, 1 = pressed) | [OS] |
| `0B5B..0B64` | 2907 | 10 | **OLDPICT** | the previous scan | [OS] |
| `0B65` | 2917 | 1 | **DELAY_KEY** | auto-repeat delay (20 ms unit; default 30 according to VT-DOS/UPM) | [OS][VTDOS][UPM] |
| `0B66` | 2918 | 1 | **LOCK_KEY** | LOCK state: b0 = CAPS LOCK, b1 = SHIFT LOCK, b3 = ALT LOCK | [OS] |
| `0B67` | 2919 | 1 | **RATE_KEY** | auto-repeat speed (20 ms unit; default 3 according to VT-DOS/UPM) | [OS][VTDOS][UPM] |
| `0B68` | 2920 | 1 | **HOLD_DIS** | `FFH`: CTRL+P has no effect | [OS] |
| `0B69` | **2921** | 1 | **BAUD** | serial line speed (0 = 110 … 8 = 19200) | [OS] |
| `0B6A` | **2922** | 1 | **FORMAT** | USART mode | [OS] |
| `0B6B..0B6F` | 2923 | 5 | | cassette variables: BUFFER, REMRED, PROTECT, EOF, MUDDLE (2 bytes) | [OS] |
| `0B71` | 2929 | 1 | **SER_OK** | `0`: the sound generator is set for the serial line, `FFH`: producing sound disturbed the serial clock | [OS] |
| `0B72` | 2930 | 15 | | video work area | [OS] |
| `0B81` | 2945 | 100 | | I/O work area | [OS] |
| `0BE5` | 3045 | 10 | | keyboard work area | [OS] |
| `0BEF` | 3055 | 1 | | sound work area | [OS] |
| `0BF0` | 3056 | 600 | | **cassette work area** (free if there is no file operation) | [OS][PG] |
| `0E48` | 3656 | 80 | | editor work area (freely usable in an assembly program) | [PG] |
| `0E98` | 3736 | 20 | **PROG_ID** | program identifier (`"TV COMPUTER BASIC"`, terminated by 00H; from ROM 1.3) | [OS][PLUS] |
| `0EAC` | 3756 | 2048 | **STACK** | **system stack** (`0EACH..16ABH`) | [OS][PG] |
| `16AC` | 5804 | 835 | | BASIC work area (free if you do not use BASIC/ROM functions) | [OS][PG] |
| `1703` | 5891 | 1 | NEW | `FFH`: in command mode deletes the BASIC program | [OS 23] |
| `1707` | 5895 | 1 | **AUTO** | autostart flag (`FFH` when saved → RUN after loading) | [BSEG][OS] |
| `1708` | 5896 | 1 | TYPE | type of the current symbol-table element (used by VARPTR) | [BSEG] |
| `170C` | 5900 | 2 | START | start address of the current BASIC line | [BSEG] |
| `1720` | 5920 | 2 | **VLOMEM** | start of the BASIC area | [BSEG] |
| `1722` | 5922 | 2 | **TEXT** | start address of the BASIC program | [BSEG] |
| `1724` | 5924 | 2 | CHAIN | address of the last element of the symbol table | [BSEG] |
| `1726` | 5926 | 2 | TOP | next free byte of the symbol table | [BSEG] |
| `1732` | 5938 | 255 | COMMAND | buffer of the current BASIC command line | [BSEG] |
| `1831` | 6193 | 255 | BUFFER | INPUT buffer | [BSEG] |
| `19C0` | 6592 | 7 | X | floating-point (BCD) arithmetic register | [BSEG] |
| `19C7` | 6599 | 7 | Y | floating-point arithmetic register | [BSEG] |
| `19CE` | 6606 | 17 | FILENAME | file-name buffer of the nameless LOAD/SAVE/OPEN | [BSEG] |
| **`19EF`** | **6639** | | | **the start of BASIC programs (the "standard base address")** | [OS][BSEG] |

BASIC 2.0 / 64k+ extras (in previously unused places; **do not use them if you want to run on a 2.0 machine**) [PLUS]:

| Address | Name | Role |
|---|---|---|
| `0700..0724` (1792..1828) | | new BASIC variables (error handling, RENUMBER, AUTO) |
| `0725` (1829) | **PRNDEF** | connection point for printer character transcoding (default `RET`; on entry C = character, B = 255) |
| `0728` (1832) | **SERDEF** | the same for the serial line |
| `072B` (1835) | **RESET** | jumping here restarts the program module/BASIC (depending on CENBLE) |
| `072E` (1838) | **STRCMP** | called character by character in a BASIC string comparison (A and (HL) = the two characters) |
| `0731` (1841) | **BASEXT** | connection point called for an unknown BASIC statement (for incorporating new statements) |
| `0734..073F` | | internal use |
| `0EAC..0EB1` | | internal |
| `0EB2` (3762) | **BLINK** | non-zero: the cursor blinks at keyboard input |
| `0EB3` (3763) | **RESTART** | non-zero: usual warm reset; 0: after the OS warm reset the application gets a cold reset |
| `0EB4` (3764) | **MOPS_WARM** | the kind of OS reset |
| `0EB5` (3765) | **CENBLE** | 0: the program module may start instead of BASIC; ≠0: after a warm reset BASIC always starts |
| `0EB6` (3766) | **BASFLG** | b0: do not print the "VIDEOTON" V picture; b1: do not print the COPYRIGHT and the free bytes; b2: do not execute NEW at start; b3: automatic RUN (only together with b2) |
| `0EB7` (3767) | **VERSION** | upper 4 bits major version, lower sub-version (e.g. 2.0 → `20H`; 0 for old versions) |
| `0EB8..0EBE` | | not used |
| `16AC..16FF` | | reserved for BASIC |

> For the area `0100..06FF`/`0700..073F` [OS] writes 25×64 = 1600 bytes (`0100..073F`), [ROM-L] 24×64 = 1536 + free `0700..073F`. The use is the same in both: the ASCII copy of the editor, the 25th row (`0700..073F`) is unused.

### 3.1.1 Variables of the video, keyboard and cassette blocks (detailed) [MEMC]

The `TVC-Memóriacímek.pdf` (system-variable list) breaks the blocks above down byte by byte; what follows is taken from it. (The "real" coordinate: (0;0) = top left; the "logical" one: (0;0) = bottom left.)

| Address (hex/dec) | Length | Meaning |
|---|---|---|
| `0B49H` (2889) | 2 | not used |
| `0B4BH` (2891) | 1 | **MODE** – overwrite mode of the graphics point |
| `0B4CH` (2892) | 1 | **STYLE** – line type |
| `0B4DH` (2893) | 1 | **INK** – ink colour |
| `0B4EH` (2894) | 1 | **PAPER** – paper colour |
| `0B4FH` (2895) | 1 | **BORDER** – border colour; its value is **twice the palette colour** |
| `0B50H` (2896) | 1 | character overwrite flag |
| `0B51H` (2897) | 10 | **PICTURE** – the last value read of the keyboard matrix |
| `0B5BH` (2907) | 10 | **OLDPICTURE** – the previous read of the matrix |
| `0B65H` (2917) | 1 | **DELAY** – auto-repeat delay (×20 ms) |
| `0B66H` (2918) | 1 | **LOCK** – `01` CAPS LOCK, `02` SHIFT LOCK, `08` ALT LOCK |
| `0B67H` (2919) | 1 | **RATE** – auto-repeat interval (×20 ms) |
| `0B68H` (2920) | 1 | **HOLD DIS** – whether the system can be suspended with CTRL+P (`FFH` no, `00` yes) |
| `0B69H` (2921) | 2 | **BAUD** |
| `0B6BH` (2923) | 1 | pointer for saving: `FFH` buffered, `00` unbuffered (BUFFER) |
| `0B6CH` (2924) | 1 | constant `80H` (REMRED default) |
| `0B6DH` (2925) | 1 | cleared by cassette OUT (PROTECT) |
| `0B6EH` (2926) | 1 | **EOF** – end-of-file flag (`00` no, `FFH` end of file) |
| `0B6FH` (2927) | 3 | **MUDDLE** – CRC initial value (the list gives 3 bytes; [OS] gives 2 – ⚠ see chapter 14) |
| `0B72H` (2930) | 1 | not used |

**Video control block (from `0B73H`):**

| Address | Length | Meaning |
|---|---|---|
| `0B73H` (2931) | 1 | the graphics resolution (0, 1 or 2) |
| `0B74H` (2932) | 1 | beam pointer: `FFH` = line drawing, `00` = point drawing |
| `0B75H` (2933) | 1 | value derived from the coordinates and the resolution |
| `0B76H` (2934) | 2 | screen address computed from the coordinates |
| `0B78H` (2936) | 2 | real X coordinate (0;0 = top left) |
| `0B7AH` (2938) | 2 | real Y coordinate (0;0 = top left) |
| `0B7CH` (2940) | 2 | logical X coordinate (0;0 = bottom left) |
| `0B7EH` (2942) | 2 | logical Y coordinate (0;0 = bottom left) |
| `0B80H` (2944) | 2 | not used |
| `0B82H` (2946) | 1 | ??? (the source itself marks it with question marks) |
| `0B83H` (2947) | 1 | value derived from STYLE |
| `0B84H` (2948) | 2 | address of the routine that changes X during line drawing |
| `0B86H` (2950) | 2 | address of the routine that changes Y during line drawing |
| `0B88H` (2952) | 2 | PAINT stores the value of SP here |
| `0B8AH` (2954) | 1 | PAINT: the current screen byte value |
| `0B8BH` (2955) | 8 | area for the PAINT variables |
| `0B93H` (2963) | 1 | value derived from the paper colour and the resolution |
| `0B94H` (2964) | 1 | value derived from the ink colour and the resolution |
| `0B95H` (2965) | 80 | not used |

**Keyboard control block (from `0BE5H`):**

| Address | Length | Meaning |
|---|---|---|
| `0BE5H` (3045) | 1 | KEYBOARD STATUS: `00` no character to read, `FFH` there is one |
| `0BE6H` (3046) | 1 | if `FFH`, the KEYBOARD IRQ and the operation of the system are suspended until a key is pressed |
| `0BE7H` (3047) | 1 | `FFH` = cursor change disabled (cleared by the KEYBOARD IRQ) |
| `0BE8H` (3048) | 1 | modifier-key flag: `00` none, `02` CTRL, `04` SHIFT, `08` ALT |
| `0BE9H` (3049) | 1 | ASCII code of the last key pressed |
| `0BEAH` (3050) | 1 | the KEYBOARD IRQ stores the DELAY value here |
| `0BEBH` (3051) | 1 | the KEYBOARD IRQ stores the RATE value here |
| `0BECH` (3052) | 2 | which byte of the matrix contains the pressed key |
| `0BEEH` (3054) | 1 | which bit of the byte pointed to by `0BECH` is 1 |
| `0BEFH` (3055) | 1 | note length for the SOUND IRQ |

**Cassette handling (from `0BF0H`, 600 bytes):** `0BF0H` screen colour code during LOAD/SAVE · `0BF1H` VERIFY indicator · `0BF2H` storage of `PEEK(38H)` (the cassette handling disables interrupt handling) · `0BF3H` `FFH` = LOAD disabled (System error 230) · `0BF4H` the file name searched for LOAD (17 bytes) · `0C05H` the header read (name length + name + `00` + type byte + length (2 B) + auto-run pointer; 256 bytes) · `0D05H` number of bytes read from the tape (2 B) · `0D07H` next element of the header (LOAD, 2 B) · `0D09H` current file length (2 B) · `0D0BH` error code · `0D0CH` `FFH` = SAVE disabled (System error 230) · `0D0DH` number of 256-byte blocks loaded · `0D0EH` EOF (see `0B6EH`).

**Further clarifications from the list:** `0B22H` = the same as `0B21H` · `0B23H` (30 bytes) the RST 30 handler · `0B41H` (8 bytes) the return routine of RST 38 (interrupt) · `0B1FH` **IRQ-STAT**: enabling of the IT sources after the OS IT service (`b0` cursor, `b1` SOUND, `b2..b5` CSTL0..3) · `0B10H` pointer for the interrupt (`[3210]`: the bit that is **0** executes that interrupt: b0 screen, b1 keyboard, b2 editor, b3 sound generator) · `0B14H` `FFH` = a sound is running · `0B15H` `FFH` = sound hold with SOUND · `0000H..0002H` not used · `0008H` RST 08 error generation (the error code from `(SP)`) · `0010H` RST 10 error generation if Z=0 (error code in `A`) · `0018H` RST 18 arithmetic routines · `001BH` OS-routine call in the form `LD (001FH),A / RST 30H / DEFB n` · `0020H` RST 20 not used (`RET`) · `0021H` **USRTAB**: table of the addresses of the EXT routines (7×2 bytes) · `002CH`/`002DH` SOUND stores VOLUME and DURATION here · `0700H..073FH` (64 bytes) unused on 32k/64k machines; on a 64k+ machine BASIC and I/O routines may use it · `0740H..0AFFH` store of the redefinable characters (96×10 = 960 bytes) · `0B00H`/`0B08H` INPUT/OUTPUT TABLE (OS assignment tables).

⚠ The list gives the `0100H` ASCII screen as "24×64 = 1600 bytes" (24×64 is really 1536); see row 11 of chapter 14. The text of RST 38 there: `PUSH AF / LD A,70H / OUT (02H),A / JP C412H` (the ROM address `C412H` is version-dependent – use the RAM entry).

### 3.2 The RSTs in practice

| Instruction | Effect |
|---|---|
| `RST 08H` + error code byte | generates a BASIC error (does not return) |
| `RST 10H` | checks A = error code after an OS call: if A=0 it returns, otherwise a BASIC error |
| `RST 18H` + routine numbers | a sequence of built-in BASIC routines (b7=1 on the last) – only for BASIC extension |
| **`RST 30H` + function code** | **OS function call** (chapter 5) |
| `RST 38H` / INT | ROM interrupt handler (chapter 7) |
| `RST 28H` | used by the Videoton debugger program module for breakpoints (then EXT3, EXT4 cannot be used) |

---

## 4. Video

### 4.1 The modes

| Mode | Resolution | Colours | Pixels/byte | Bits/pixel | Text | VRAM size |
|---|---|---|---|---|---|---|
| **Graphics 2** | 512 × 240 | 2 (palette 0..1) | 8 | 1 | 64 × 24 | 15,360 B |
| **Graphics 4** | 256 × 240 | 4 (palette 0..3) | 4 | 2 | 32 × 24 | 15,360 B |
| **Graphics 16** | 128 × 240 | 16 (direct IGRB) | 2 | 4 | 16 × 24 | 15,360 B |

- **Every line is 64 bytes**, in every mode 240 visible lines: `64 × 240 = 15,360` bytes. Of the 16 kB the last **16 lines = 1024 bytes** (`$BC00..$BFFF` in page 2) are **not visible** by default; this can be exploited e.g. for vertical hardware scrolling. [GRAF 1][OS 8.1]
- After a hardware RESET/BASIC start the default mode is **Graphics 4**. [PG]
- Since the number of pixels per byte differs per mode, **the same video-memory content looks different in the three modes**; a sprite made for Graphics 4 appears "falling apart" in Graphics 2 or 16. [GRAF 7]
- **The graphics mode is bits b1,b0 of port 06H**: `00` = Graphics 2, `01` = Graphics 4, `1x` = Graphics 16 (`02` and `03` are also 16-colour). [OS 8.1.2][GK]

### 4.2 Access to the video memory and address calculation

The video memory is **not paged in** by default. Paging into page 2 (`$8000..$BFFF`):

```z80-asm
        LD   A,$50          ; U0, U1, VID, SYS
        LD   ($0003),A      ; P_SAVE
        OUT  ($02),A
```
Restore: `LD A,$70 : LD ($0003),A : OUT ($02),A`.

- The top-left byte of the screen: **`$8000`**. The end of the visible part: `$BBFF` (the last byte of line 239).
- **Address = `$8000 + row*64 + column_byte`** (`row` = 0..239, `column_byte` = 0..63) – the storage is **linear, top to bottom**, there is no Spectrum-like interleave. [PG][GRAF]
- From BASIC (`POKE`/`PEEK`) the video memory is reachable from **`49152` (`$C000`)** (e.g. `POKE 56864,15` to the middle of the screen; the 25th-row example of [OS] also uses `49152`); **from assembly, after paging in, the start address is `32768` (`$8000`)** – [GRAF] stresses this in a separate warning. [GRAF 5][OS 8.2.1]
- Screen centre (Graphics 4 example): `$8000 + 120*64 + 32 = $9E20` (the middle of line 120).
- **On the 64k+ machine VID can also be paged into page 1 (`$4000..$7FFF`)** (02H b2 = 1); then the address is `$4000 + row*64 + column`. [HW][OS]
- The CPU **accesses the video memory time-shared with the CRTC**, therefore the Z80 clock gets a **stretch of 1–4 half-clocks (160 ns)** at every video-memory write/read ("clock stretch"). Consequence: writing to VRAM is slower than to normal RAM; code run from ROM/RAM is not slowed. [HW 2.2.4]

### 4.3 Bit layout of the pixels per mode

**Graphics 2 (8 pixels/byte):** b7 is the leftmost, b0 the rightmost pixel. Bit=0 → palette colour 0, bit=1 → palette colour 1.
```
 b7  b6  b5  b4  b3  b2  b1  b0
 p1  p2  p3  p4  p5  p6  p7  p8       (p1 = left)
```

**Graphics 4 (4 pixels/byte) – the most important difference:** the 2 colour bits of a pixel are **not adjacent**: the lower-order colour bit (C0) is in the **upper nibble**, the higher (C1) in the **lower nibble**.
```
 b7   b6   b5   b4   b3   b2   b1   b0
 p1C0 p2C0 p3C0 p4C0 p1C1 p2C1 p3C1 p4C1
```
The colour of the pixel is `C1:C0` (0..3) → the corresponding palette register. Examples (leftmost pixel, `p1`): colour 1 = `$80`, colour 2 = `$08`, colour 3 = `$88`; all 4 pixels in colour 3 = `$FF`; "pixel 1 colour 1, pixel 3 colour 3" = `$A2` (162). [GRAF 4]

In general (derived from the bit layout, p = 0..3 the number of the pixel within the byte from the left): the pixel's **C0 bit is b(7−p)**, **C1 bit is b(3−p)**.

**Graphics 16 (2 pixels/byte):** the 4 bits are directly the **I G R B** colour (I = intensity/bright). The bits of the **1st (left) pixel** are **b7, b5, b3, b1** (I, G, R, B), those of the **2nd (right) pixel** **b6, b4, b2, b0**.
```
 b7  b6  b5  b4  b3  b2  b1  b0
 1I  2I  1G  2G  1R  2R  1B  2B
```
Check [GK 4.3, PR13]: the byte sequence `01 0D 31 3D C1 CD F1 FD` displays the 16 colours from left to right in the order 0..15.

Since a byte is 8/4/2 pixels in the 512/256/128-pixel modes, the **width of a pixel differs per mode** (G2 is the thinnest, in G16 "short line segments"). [GK 2.2]

#### 4.3.1 Modifying one pixel (patterns from the documented bit layout)

According to [GRAF 5], in Graphics 4, if you want to write only 1 pixel within a byte (the other pixels must stay):
```z80-asm
; 1st pixel (b7/b3) -> colour 1 (C0=1, C1=0)        [HL = VRAM address]
        LD   A,(HL)
        OR   128               ; b7 = 1
        AND  255-8             ; b3 = 0
        LD   (HL),A            ; 4*7 = 28 clocks  (with the SET 7,(HL) / RES 3,(HL) pair 2*15 = 30)
; 4th pixel -> colour 3 (b4 and b0 = 1) – a single OR is enough:
        LD   A,17              ; 16+1
        OR   (HL)
        LD   (HL),A
```
- For colour "0" a single `AND`, for colour "3" a single `OR` is enough (because both colour bits are the same). [GRAF 5]
- The instructions `SET n,(HL)` / `RES n,(HL)` take 15 clocks; the sequence `LD A,(HL) / OR / AND / LD (HL),A` is 4×7. [GRAF]

> **Tip for byte-level writing:** `PUSH BC` (SP = VRAM address) writes 2 bytes at once; it gives double speed for clearing/filling. The SP must be saved beforehand, **interrupts must be disabled** (`DI`) meanwhile, and the normal use of `PUSH/POP` is not possible. [GRAF 2] (Elite technique)

### 4.4 Palette and colours

In the **2- and 4-colour modes** the value of the pixel is the **number of a palette register**; the content of the register gives the colour shown from the 16. In the 16-colour mode the palette is not used.

```
PORT 60H, 61H, 62H, 63H (OUT): palette register 0, 1, 2, 3
 b7 b6 b5 b4 b3 b2 b1 b0
 -  I  -  G  -  R  -  B       (the unmarked bits do not matter)
```
(The addresses 64H..6FH mirror the same 60H..63H. [HW])

| IGRB | Colour | 16-colour mode (colour index = IGRB) | Palette code (60H..63H) hex / dec | Border code (00H / `BORDER`) hex / dec |
|---|---|---|---|---|
| 0000 | black | 0 | `00` / 0 | `00` / 0 |
| 0001 | dark blue | 1 | `01` / 1 | `02` / 2 |
| 0010 | dark red | 2 | `04` / 4 | `08` / 8 |
| 0011 | dark purple (magenta) | 3 | `05` / 5 | `0A` / 10 |
| 0100 | dark green | 4 | `10` / 16 | `20` / 32 |
| 0101 | dark cyan | 5 | `11` / 17 | `22` / 34 |
| 0110 | dark yellow | 6 | `14` / 20 | `28` / 40 |
| 0111 | grey | 7 | `15` / 21 | `2A` / 42 |
| 1000 | **black** (the "bright black") | 8 | `40` / 64 | `80` / 128 |
| 1001 | blue | 9 | `41` / 65 | `82` / 130 |
| 1010 | red | 10 | `44` / 68 | `88` / 136 |
| 1011 | purple | 11 | `45` / 69 | `8A` / 138 |
| 1100 | green | 12 | `50` / 80 | `A0` / 160 |
| 1101 | cyan | 13 | `51` / 81 | `A2` / 162 |
| 1110 | yellow | 14 | `54` / 84 | `A8` / 168 |
| 1111 | white | 15 | `55` / 85 | `AA` / 170 |

- The `I G R B` bits form the **palette code** on **b6, b4, b2, b0**, the **border code** on **b7, b5, b3, b1**. The two codes are thus versions of each other shifted by 1 bit (border = palette × 2). [OS]
- The colour intensities: `green = G·(4/7 + I·3/7)`, likewise red and blue; the brightness value: `Y = (4/7 + I·3/7)·(0.59·G + 0.3·R + 0.11·B)`. The two "blacks" (0 and 8) are indistinguishable, so there are practically 15 colours. [OS 8.1.2][MUSZ]
- The state of the **colour/black-and-white switch** on the back of the machine can be read on **bit b6 of port 59H** (`0` = black-and-white, `1` = colour); it switches off the PAL colour subcarrier. In the black-and-white position the system sets different grey shades in the 2/4-colour modes. [OS][MUSZ]
- **Setting the palette** (example [PG]): Graphics 4, dark blue / cyan / dark red / yellow:
```z80-asm
        LD   A,$01 : OUT ($60),A      ; colour 0: dark blue
        LD   A,$51 : OUT ($61),A      ; colour 1: cyan
        LD   A,$04 : OUT ($62),A      ; colour 2: dark red
        LD   A,$54 : OUT ($63),A      ; colour 3: yellow
```
(The last comment of the [PG] sample code says "Palette Color #0" for 63H – a typo, 63H is register 3.)

- The system sets the palette registers at the `VMODE` call (and at BASIC `GRAPHICS`) [OS 8.4.4]:
  - two-colour, colour position: black, green; black-and-white: black, white;
  - four-colour, colour position: black, green, red, blue; black-and-white: black, white, green, red;
  - in 2- and 4-colour mode `PAPER`=0, `INK`=1; in 16-colour `PAPER`=0, `INK` = white (15, b/w position) or green (12, colour position).
- The **PAL** system call (`0CH`, `DE` → 4 bytes) or a direct `OUT` also sets the palette.

### 4.5 Setting the video mode

**Directly** (the lower two bits of port 06H; the other bits – volume b5..b2, printer STROBE b7 – must not be spoiled, therefore the **`0B13H` mirror** is needed):
```z80-asm
; Graphics 16
        LD   A,($0B13)
        AND  %11111100          ; clear b1,b0
        OR   2                  ; 0: G2, 1: G4, 2: G16
        LD   ($0B13),A
        OUT  ($06),A
```
This modification **does not clear the screen and does not set the palette, INK/PAPER, the editor** – it only switches the display. Full setting is the **VMODE** system call (`RST 30H : DB 04H`, `C` = 0/1/2): it clears the screen, resets the video driver and the editor, sets the palette according to the colour switch. Error code `F7H` if the mode is invalid. [OS 8.4.4]

### 4.6 Border colour

- **Port 00H** (OUT): the colour of the border, bits: `b7 = I, b5 = G, b3 = R, b1 = B`.
- ⚠ **The ROM interrupt writes the value of the `BORDER` system variable (`0B4FH`, 2895) to port 00H every time**, therefore the value written to the port is visible only until the next interrupt (frame flyback). **The border colour must be set by changing the `BORDER` variable** (it takes effect immediately, because the next IT rewrites it). [OS 8.1.2, 8.3][UPM]
- If you write your own interrupt handler (or disable the IT), you write 00H yourself. [Conclusion from the above.]
```z80-asm
        LD   A,$02              ; dark blue border (border code)
        LD   ($0B4F),A          ; BORDER – the ROM IT makes this effective
```
- The [PG] example shows `OUT ($0),A` as "set border color"; as above, this has an effect only for a short time if the ROM IT runs.

### 4.7 Programming the 6845 CRTC

The picture is produced by the **6845 CRTC** (MC6845-like); the TVC sees the video memory as "characters": **1 CRTC character = 1 byte (640 ns, 3.125 MHz character rate)**, 1 CRTC character row = **4 TV lines** (`R9 = 3`). [OS 8.1, 8.2]

```
Video memory address:  A0..A5 = MA0..MA5 (column byte, 64)
                       A6..A7 = RA0..RA1 (TV line within the "character row", 0..3)
                       A8..A13 = MA6..MA11 (character row, 60 visible / 64 total)
```
- **PORT 70H** (OUT): register select (b4..b0 = 0..17). **PORT 71H** (IN/OUT): the data of the selected register. (72H..7FH all mirror 70H/71H. [HW])
```z80-asm
        LD   A,5 : OUT ($70),A     ; select R5
        LD   A,1 : OUT ($71),A     ; value
```
- R12/R13 are writable and readable; R14/R15 writable/readable; R16/R17 (light pen) read only; the others write only. (On some 6845 types R12/R13 are write only.) [OS Appendix 10][PG]

**The CRTC registers and the TVC default values** [OS 8.2, Appendix 10][PG]:

| Reg. | Meaning | Default (hex/dec) |
|---|---|---|
| R0 | total characters/line − 1 (line time = 100 characters = 64 µs → 15625 Hz) | `63` / 99 |
| R1 | displayed characters/line (64 bytes) | `40` / 64 |
| R2 | horizontal sync position − 1 | `4B` / 75 |
| R3 | b0..3: horizontal sync width (chars), b4..7: vertical sync width (TV lines; in the TVC it is given by a monostable, so it is irrelevant) | `32` / 50 |
| R4 | total character rows/frame − 1 | `4D` / 77 |
| R5 | additional TV lines (78 · 4 + 2 = **314 TV lines/frame**) | `02` / 2 |
| R6 | displayed character rows (60 · 4 = **240 TV lines**) | `3C` / 60 |
| R7 | vertical sync position − 1 | `42` / 66 |
| R8 | interlace / cursor and DISPTMG delay (those marked * are type-dependent) | `00` |
| R9 | TV lines/character row − 1 | `03` / 3 |
| R10 | b6,b5: cursor enable (`00` enabled, `01` disabled); b4..b0: **start TV line of the cursor** within the character row | `03` |
| R11 | end TV line of the cursor (must be set equal to R10 so that there is only one interrupt per frame) | `03` |
| R12 | display start memory address (H, b5..b0) | `00` |
| R13 | display start memory address (L) | `00` |
| R14 | **cursor position (H)** – the place of the interrupt | `0E` / 14 |
| R15 | **cursor position (L)** | `FF` / 255 |
| R16/R17 | light-pen position (H/L), read only | – |

In the TVC the CRTC "cursor" output **does not draw a cursor but requests an interrupt** (the visible cursor is drawn by software). By default the interrupt is triggered by the **last points** of the picture: `R14·256 + R15 = 3839 = 59·64 + 63` (the last column of character row 59), and with R9 = R10 = 3, hence the last "character" of the last TV line.

#### 4.7.1 Changing the place of the (raster) interrupt

```
Ypos = TV line of the interrupt (0..239), Xpos = column byte (0..63; NEVER 0, best 63)
 CharNo     = INT(Ypos / 4)
 TVLineNo   = Ypos − CharNo*4
 RasterPos  = CharNo*64 + Xpos
 R14 = RasterPos >> 8 ,  R15 = RasterPos & 255 ,  R10 = R11 = TVLineNo
```
**Never program the cursor to the first position of a character row** (R15 = 0, 64, 128, 192): then a "spike" can arise on the CRTC cursor output, which means a **double interrupt request**. [OS 8.2.1][PG]

```z80-asm
; sample of [PG]: the raster interrupt at the byte (CRTC row*64)-1 given by "HL"
SET_RASTER_IT_POS:      ; HL = position
        LD   A,14 : OUT ($70),A : LD A,H : OUT ($71),A    ; R14
        LD   A,15 : OUT ($70),A : LD A,L : OUT ($71),A    ; R15
        RET
; e.g. 16 lines above the bottom of the screen:  LD HL,(50*64)-1 : CALL SET_RASTER_IT_POS
```
The sprite-moving program of [GRAF] uses this: `HL = ((Y+10) & ~3) * 16 + 1`, into R14/R15, and R10 = R11 = the TV line (`(Y+10) & 3`) – so the interrupt is a little below the sprite, and **almost a full frame time** remains to restore the background, save it, and draw the new sprite without flicker (the refresh proceeds from top to bottom). `DI … EI` during the change.

The interrupt can be disabled in hardware by setting R10 b6,b5 = `01`. [OS 3.1]

Refresh rate: 20.096 ms (314 lines × 64 µs); `R5 = 0` sets 312 lines, R5 = 0 and R8 = 1 (interlace) sets the standard 312.5 lines (50 Hz) – at the cost of picture quality. [OS 8.2.1]

#### 4.7.2 Vertical hardware scroll (display start address)

```z80-asm
; HL = offset 0..4095 (64 character rows × 64 bytes)
SET_SCREEN_START:
        LD   A,12 : OUT ($70),A : LD A,H : OUT ($71),A    ; R12
        LD   A,13 : OUT ($70),A : LD A,L : OUT ($71),A    ; R13
        RET
```
- `HL = 0`: the picture starts from the 1st line of the VRAM; `HL = 256` → from the 16th TV line; `HL = 640` → from the 40th TV line [PG]. From the examples: **the unit of the display start address is the CRTC character (=byte) address, stepping by 64 gives a shift of 4 TV lines (1 character row).**
- ⚠ According to the text of [PG] "by increasing the address one by one we get a continuous vertical scroll, each step is 4 pixel lines"; this contradicts its own examples (256 → line 16). Based on the examples/CRTC organisation (MA6..MA11 = character row) **+64 = 4 TV lines**; the meaning of +1 (a byte shift) is not explained in the sources – according to [GE] **horizontal hardware scroll is not yet implemented**, only the vertical one (ScrollUp/ScrollDown).

#### 4.7.3 Displaying all 256 lines / the 25th line

Of the 16 kB video memory only 240 lines are visible (to avoid picture roll-off); the 16 lines belonging to the last 1 kB can be displayed by reprogramming the CRTC [OS 8.2.1]:
```
 OUT 112,6 : OUT 113,64    ; R6 = 64 character rows (256 TV lines)
 OUT 112,7 : OUT 113,69    ; R7: vertical position (68 or 69 depending on the TV)
```
Drawing into the last lines with the system's routines is still not possible (only with direct writing/copying into the video memory). The OS book writes a "25th line" into raster lines 240–251 with a USR routine. The size of the full (256-line) screen is 16,384 bytes. [OS][PG]

> **Note:** a warm RESET also reprograms the CRTC (to the default values).

### 4.8 The 4 picture memories of the 64k+ type

- The 64k+ type contains **4×16 kB of video memory** (VID0..VID3): four screens can be stored at once. At power-on/RESET only the first bank is tested/cleared, the contents of the others are random – they must be cleared before use. [PLUS]
- **Video paging register: port 0FH (OUT)** (the addresses 0CH..0FH mirror the same [HW]); only on the 64k+ type: [PLUS][OS Appendix 1][PG]

```
PORT 0FH:   b5 b4 | b3 b2 | b1 b0
            CRT   | LAP2  | LAP1
```
| Bit pair | Function | Values |
|---|---|---|
| b5,b4 | **which bank is visible on the screen** (takes effect immediately) | `00` VID0 (`00H`), `01` VID1 (`10H`), `10` VID2 (`20H`), `11` VID3 (`30H`) |
| b3,b2 | which bank is visible to the CPU in **page 2** (if 02H b5 = 0, i.e. VID is there) | `00` VID0, `01` VID1 (`04H`), `10` VID2 (`08H`), `11` VID3 (`0CH`) |
| b1,b0 | which bank is visible to the CPU in **page 1** (if 02H b2 = 1) | `00` VID0, `01` VID1 (`01H`), `10` VID2 (`02H`), `11` VID3 (`03H`) |

The three choices are independent (e.g. the same bank can be in page 1 and page 2). BASIC always reaches the video memory through page 2. Example: `OUT 15, 3*16 + 2*4` → we see the 4th picture, we write to the 3rd (the typing is "blind"). [PLUS]
- The video handler of **VT-DOS** keeps a work area in the video memory after the end of the screen, therefore the 64k+ video paging **cannot be used under VT-DOS**. [VTDOS 4.5.1]
- The port table of [PG] gives this as "Bit 4-5: set VIDEORAM bank on 64k+; Value = (BANK − 1) × 16" (the **displayed** bank, numbered from 1); it agrees with the above.

### 4.9 Characters and text on the bitmap

- The TVC has **no text mode**: every character is an **8 × 10 dot** matrix, the system draws it onto the bitmap with the current colours (INK/PAPER). 1 character = 10 TV lines; 24 character rows, **64 / 32 / 16** characters per row (G2 / G4 / G16). A character in the video memory is **10, 20, or 40 bytes**. [OS 8.1][MUSZ]
- Character set [MUSZ 4.4][OS 8.4]:
  - **96 fixed** (ROM, 32..127 = `20H..7FH`), in the ROM in the area `C5B4..C973` (the characters below 80H are 9 bytes from version 1.3, the missing top byte is 0);
  - **32 redefinable** (128..159 = `80H..9FH`): at start-up the Hungarian accented letters (Á É Í Ó Ö Ő Ú Ü Ű á é í ó ö ő ú ü ű) and semi-graphic characters, + 3 "inverse" letters (`8FH` inverse A, `9EH` inverse C, `9FH` inverse S – the LOCK cursors);
  - **64 free** (160..223 = `A0H..DFH`), empty (`00`) at start-up – your own characters.
  - The matrices are in the RAM **`0740H..0AFFH`** (10 bytes/character): the address of character code `c` (128..223) = `0740H + (c−128)·10`. One byte = one dot row, **1 bit = ink, 0 = paper**; the bits of the matrix from left to right are b7..b0. A warm RESET reloads them. [OS 8.4.11][ROM-L]
  - **DEFC** system call (0BH): `C` = character code (80H..DFH), `DE` = address of the 10-byte matrix (error code `F8H` if not definable); or the area from 0740H can be written directly. [OS Appendix 12][PG]
  - [PG] "128-233" for the upper limit of the definable codes is a **typo**; according to [OS]/[ROM-L] it is `80H..DFH` (128..223).
- VID_CHOUT ignores codes below `20H` and above `0DFH`, except CR (`0DH`) and LF (`0AH`) – CR sets the "pen" to the left edge of the screen in the same line, LF moves it 10 TV lines down (no scrolling). [OS 8.4.1]
- **V_FLAG** (`0B50H`): b0 = 1: the "ink" dots of the character are not written (colourless ink); b1 = 1: the "paper" dots are not written (transparent paper); 3 → nothing is written. [OS 8.3]
- **L_MODE** (`0B4BH`): the logical operation of point/line drawing with the video-memory content: 0 overwrite, 1 OR, 2 AND, 3 XOR (in 2/4-colour mode on the palette index, in 16-colour on the colours themselves). ⚠ [UPM] gives the order 1 = AND, 2 = OR – according to [OS]/[PG]/[BSEG] 1 = OR, 2 = AND (the OS book is authoritative).
- **L_STYLE** (`0B4CH`): line type; [PG]/[BSEG] show 14 patterns (1..14), appendix 11 of [OS] and [UPM] give more (0..16 or 1..16). The exact patterns are not documented uniformly by the machine – use the values of BASIC `SET STYLE n`. See 5.2.
- The video system calls receive coordinates in a **1024 × 960 logical point grid** (bottom-left corner = 0,0; X 0..1023, Y 0..959), independent of the mode. The physical point results from this by division (from BASIC 1.3 with rounding, 1.2 with truncation): G2 = 2 logical points/pixel horizontally, G4 = 4, G16 = 8; vertically always 4 (960/240). [OS 8.4][PLUS][OS 8.5]
- Characters drawn by the video driver **do not get into the editor's ASCII image**, so the editor does not "see" them. [OS 8.4.1]

---

## 5. Operating-system calls (RST 30H "function calls")

### 5.1 Calling convention

```z80-asm
        LD   C,'*'          ; parameters in registers BC, DE (C)
        RST  30H
        DEFB 01H            ; function code directly after the RST (VID_CHOUT)
        ; return: A = error code (0 = no error)
```
- **The function code is the byte following the RST 30H instruction** (not a register). The helper routine `0001BH` (`LD (001FH),A / RST 30H / DB nn / RET`) calls with the code in A. [OS 4.2][ROM-L]
- **Structure of the function code:** `b7` = direction (0 = output, 1 = input) · `b6..b4` = **function class** · `b3..b0` = the number of the function within the class. [OS 4.2]

| Class | Name | Default device |
|---|---|---|
| 0 | video | screen |
| 1 | keyboard | keyboard |
| 2 | editor | screen editor |
| 3 | sound | sound generator |
| 4 | printer | Centronics |
| 5 | cassette | tape recorder (floppy in case of a floppy card) |
| 6 | interface card | serial line / card |
| 7 | kernel | – (cannot be redirected) |

- Functions common to all devices: **0** = interrupt service (do not call), **1** = character I/O (`C` = character), **2** = block I/O (`DE` = address, `BC` = length), **3** = open/create, **4** = close. [OS 4.2]
- **Parameters: `BC`, `DE`.** Result: `A` = error code (0 = ok; DE, BC valid only if A=0), `DE`/`BC` the result. **`HL`, `IX`, `IY`, `AF'` and the secondary register set are preserved**; `A`, `BC`, `DE`, `AF` may change. Non-existent code: A = `FFH`. [OS 4.2]
- During the call the paging is `70H` (U0,U1,U2,SYS), on exit it is restored according to `P_SAVE`; before the call the stack must not be in page 2/3. System calls are **slow** (interpretation, checks) – at speed-critical places direct hardware handling is needed. [GK 4.4][OS 2.5]
- For a faulty ROM call attempt **RST 10H** (A = error code) generates a BASIC error; in assembly simply test A.

### 5.2 Video class (0)

| Code | Name | Input | Note / error |
|---|---|---|---|
| `01H` | **VID_CHOUT** | `C` = character | draws at the current "pen" position (the top-left point of the character box) according to INK/PAPER/V_FLAG/L_MODE; if it does not fit at the right edge (8 dots), it writes 10 lines lower at the left edge; if it does not fit at the bottom (10 lines), it does not write. No scroll. After CLS it must be positioned first (`PLOT`/BTEXT/BABS). |
| `02H` | **VID_BKOUT** | `DE` = address, `BC` = length | writes a block of characters with VID_CHOUT |
| `03H` | **BTEXT** | `B` = column (1..64/32/16), `C` = row (1..24) | text positioning (top-left 1,1); 0 → that coordinate does not change; never draws a line; error `F9H` |
| `04H` | **VMODE** | `C` = 0 (G2), 1 (G4), 2 (G16) | clears the screen, resets the driver and the editor, sets the palette; error `F7H` |
| `05H` | **CLS** | – | fills with the paper colour; pen (0,0) = **bottom-left corner**, beam off; the ASCII screen is cleared; editor cursor 1,1 |
| `06H` | **BABS** | **`BC` = X, `DE` = Y** | absolute position; X 0..1023, Y 0..959, (0,0) = bottom left; if the beam is on, it **draws a line**; error `F9H` |
| `07H` | **BREL** | `BC` = ΔX, `DE` = ΔY (signed) | relative position (line drawing if the beam is on); `F9H` |
| `08H` | **BON** | – | beam on + a point at the current place (INK, L_MODE) |
| `09H` | **BOFF** | – | beam off |
| `0AH` | **FILL** | – | flood fill from the current beam position with the INK colour; recursive, it checks the lower limit of the system stack (`ST_LIMIT`); going downward it uses less stack |
| `0BH` | **DEFC** | `C` = code (80H..DFH), `DE` = 10 bytes | character definition; error `F8H` |
| `0CH` | **PAL** | `DE` → 4 bytes (palette codes) | sets 60H..63H in 2/4-colour mode |
| `0DH` | **@POLY** (BASIC 2.0/64k+) | `DE` → parameter table | polygon: 1 byte vertical magnification (`40H` = 1:1), number of sides, number of sides to draw (0..20), 2 bytes X and 2 bytes Y offset |
| `0EH` | **@ELLIP** (2.0/64k+) | `DE` → parameter table | ellipse arc (centre = beam position) |

- ⚠ **The parameter assignment of BABS/BREL contradicts in the sources:** the [OS] text and the ROM listing (`BC` = X, `DE` = Y), [GK] also gives it this way; the table of [PG] has `DE` = X, `BC` = Y; [UPM] for BREL has `DE` = Y, `IX` = X. **Authoritative: `BC` = X, `DE` = Y** (the ROM listing in the BREL/BABS routine says "X into BC, Y into DE"). One line of [OS] Appendix 12 (`DE = Y, BC = X`) agrees with this.
- ⚠ The text of DEFC in [OS] says "D = character code", in the appendix and in [PG] `C`. **Authoritative: `C`.**
- The system calculates the "pen" in (X,Y) logical points; physical position: see 4.9.
- Line drawing follows INK, PAPER (the colour of the "omitted" pieces for a dashed line), L_MODE, L_STYLE; from 2.0 the first pixel of a line is not drawn (for polygon XOR mode).
- Drawing a line: beam off → BABS start point → BON → BABS end point. Polyline: several BABS/BREL after BON. [OS 8.4.6]

Example (based on [PG]):
```z80-asm
        LD   C,2 : RST 30H : DB 04H          ; VMODE: Graphics 16
        LD   BC,$0107 : RST 30H : DB 03H     ; BTEXT: column 1, row 7
        LD   DE,TEXT : LD BC,27 : RST 30H : DB 02H   ; text
```

### 5.3 Keyboard (1) and editor (2) class

| Code | Name | Parameter / result |
|---|---|---|
| `91H` | **KBD_CHIN** | waits for a key; `C` = code; error `F5H` (CTRL+ESC = STOP; meanwhile `STOP_FLAG` = FFH). It does not blink the cursor. |
| `93H` | **KBD_STATUS** | `C` = `FFH` if there is a character to read, `00` if not |
| `20H`/`A0H` | ED_INT | cursor blinking (IT routine) |
| `A1H` | ED_CHIN | editor character input |
| `21H` | ED_CHOUT | editor character output (`C`) |
| `A2H` / `22H` | ED_BKIN / ED_BKOUT | block (`DE`, `BC`) |
| `23H`/`A3H` | CPOS | `B` = column, `C` = row; error `F6H` |
| `24H`/`A4H` | CFIX | remember the cursor position |
| `14H` | **@FKEY** (2.0) | `C` = function key (0..9), `DE` → string (length + text; 100 bytes in total are available); output `A` = error, `DE` → current string |

STOP: the OS functions return `F5H` as long as the **`STOP_FLAG` (`0B16H`)** is not cleared; BASIC clears it, **a machine-code program must clear it**. [OS 9.2]

The **editor** is a logical device: it edits the text of the screen (the ASCII copy from `0100H`); it writes the video memory directly (it does not take V_FLAG into account). Editing codes: RIGHT/CTRL+D `04H`, LEFT/CTRL+S `13H`, UP/CTRL+E `05H`, DOWN/CTRL+X `18H`, TAB/CTRL+I `09H`, CTRL+K `0BH` (delete to the end of line), CTRL+N `0EH` (insert line), CTRL+Y `19H` (delete line), INS `16H`, DEL `08H`, SHIFT+DEL `07H`, ESC `1BH`, RETURN `0DH`, CTRL+J `0AH` (cursor down, scroll). VMODE/CLS reset the editor; the editor works in 16/32/64-character mode.

### 5.4 Sound class (3)

| Code | Name | Input |
|---|---|---|
| `33H` | **TONE_SET** | `B` = duration (20 ms units, ±20 ms uncertainty), `C` = amplitude (0..15), `DE` = PITCH (0..4095) |

According to `SND_IRQ` (`0B15H`) the new call interrupts the previous one (`FFH`) or waits for it (`0`); `SND_ACTIVE` (`0B14H`) = `FFH` while it sounds. The ROM measures the duration with the sound interrupt. `DE = 4095`: no sound. (Details of the sound hardware in chapter 10.) [OS 11]

### 5.5 Printer (4), cassette (5), serial (6) – see chapter 12

| Code | Name |
|---|---|
| `41H` / `42H` | PAR_CHOUT (`C`) / PAR_BKOUT (`DE`, `BC`) |
| `D1H` `51H` `D2H` `52H` `D3H` `53H` `D4H`/`54H` `D5H` | CAS_CHIN, CAS_CHOUT, CAS_BKIN, CAS_BKOUT, CAS_OPEN, CAS_CRTE, CAS_CLOSE (read/write), CAS_VERIFY |
| `E1H` `61H` `E2H` `62H` `E3H`/`63H` `E4H`/`64H` | SER_CHIN, SER_CHOUT, SER_BKIN, SER_BKOUT, RS232_SET, RS232_CLOSE |

### 5.6 Kernel (class 7, cannot be redirected; B7 is irrelevant)

| Code | Name | Input / output | Error |
|---|---|---|---|
| `71H`/`F1H` | **HI_MEM_SET** | `DE` = size to reserve → `DE` = start address of the buffer | `FBH` if ≥2 kB does not remain after the stack (HI_MEM ≥ `1EACH` remains); `DE=0` changes nothing |
| `72H`/`F2H` | EXP_DIRECT | `B`=FFH input, otherwise output; `C` = unit number; `DE` → card name (length+name) | `FDH` |
| `73H`/`F3H` | **I/O_DIRECT** | `D`=FFH input, otherwise output; `B` = class; `C` = device | `FEH` |
| `74H`/`F4H` | SLOT_NUM | `DE` → card name, `C` = unit number → `C` = connector number | `FDH` |

Memory allocation for machine code: `POKE 2841,255 : POKE 2842,124` (HI_MEM = `7CFFH`) and then **RUN** (BASIC takes HI_MEM into account at NEW/RUN). [OS 7.1]

### 5.7 I/O assignment (redirection)

`IN_TABLE` (`0B00H`) and `OUT_TABLE` (`0B08H`) contain 1 byte per class (relative address = class): the value is the device. Default: every class points to itself (keyboard input = 1, editor = 2, cassette = 5, interface card = 6, video output = 0, printer output = 4); not interpreted: `FFH`. The 7th element (`0B07H` / `0B0FH`) = which connector belongs to class 6 (0..3, `FFH` = none). **Direct assignment:** `80H..83H` = the given connector (with a floppy card all cassette calls go to the floppy). E.g. `POKE 2828,2` → LPRINT to the screen; `POKE 2828,4` restores; `POKE 2828,6` + `POKE 2831,x` serial line. On an error the default assignment is restored (except a direct assignment). Chaining does not work. [OS 4.3]

### 5.8 Error codes (summary)

| Code | Meaning |
|---|---|
| `FFH` non-existent function · `FEH` I/O assignment error · `FDH` no such card · `FCH` block I/O: LAP3 selected · `FBH` not enough memory · `FAH` block I/O: HI_MEM exceeded (only 1.2 checks it) |
| `F9H` non-existent pixel/beam position · `F8H` character not definable · `F7H` non-existent graphics mode · `F6H` non-existent cursor position · `F5H` STOP (CTRL+ESC) |
| `F4H` parity · `F3H` framing (STOP bit) · `F2H` overrun (serial) |
| `ECH` end of file · `EBH` another OPEN on an open file · `EAH` CRC · `E9H` no open file · `E8H` verification error · `E7H` internal/wrong byte count · `E6H` protection violation · `E5H` wrong block number (cassette) |

---

## 6. Keyboard and joystick

### 6.1 Hardware and direct reading

- **10 row × 8 column matrix.** The **low 4 bits of port 03H** (0..9) select the row (active-0 row line), **port 58H** gives the columns: **pressed key = 0**. B7,b6 of 03H select the expansion-card memory (IOMEM), therefore **always compose it from the `0B11H` mirror**. [OS 9.1][GK]
- The keys are not separated by diodes: more than 2 simultaneous keys can give a wrong code (e.g. A+D+E → "e" and "q"). In a game choose control keys that are not in one row/column. [OS 9.1]
- SHIFT, CTRL, ALT, LOCK do **not** set a bit in PICTURE in the matrix; their effect gets into the codes through LOCK_KEY (they can be read directly in rows 6/7 of the matrix).

### 6.2 Layout of the matrix (b7 → b0)

| Row | b7 | b6 | b5 | b4 | b3 | b2 | b1 | b0 |
|---|---|---|---|---|---|---|---|---|
| 0 | `!` 4 | `'` 1 | £(?)| `/` 6 | `&` 0 | `"` 2 | `+` 3 | `%` 5 |
| 1 | `=` 7 | Ö | Ó | `#` `*` | Ü | `)` 9 | `(` 8 | `^` |
| 2 | R | Q | `@` | Z | `$` `:` | W | E | T |
| 3 | U | P | Ú | `{` `[` | Ő | O | I | `}` `]` |
| 4 | F | A | `>` `<` | H | `\` | S | D | G |
| 5 | J | É | Ű | RETURN | Á | L | K | DEL |
| 6 | V | Y | LOCK | N | SHIFT | X | C | B |
| 7 | M | `=`(`-`) | SPACE | CTRL | ESC | `.` `:` | `,` `?` | ALT |
| 8 | – | LEFT | RIGHT | ACC | FIRE | DOWN | UP | INS |
| 9 | – | LEFT | RIGHT | ACC | FIRE | DOWN | UP | – |

(In the sources the printed symbol of b5 of row 0 and b3 of row 5 is OCR-faulty/contradictory: [GK]/[PG] give them differently. **Rows 8 and 9** – the joysticks – are unambiguous.) Row 8 = the built-in joystick **and** the front (right) external connector; row 9 = the rear (left) external joystick. ACC = accelerator ring ("second fire"). [OS 9.1, Appendix 13]

### 6.3 The PICTURE system variable (filled by the ROM IT)

- `PICTURE` = `0B51H..0B5AH` (dec. 2897..2906), 10 bytes = the 10 matrix rows, **pressed key = 1** (the ROM interrupt refreshes it every 20 ms, so it is valid only while the ROM IT runs!). The previous scan: `OLDPICT` `0B5BH`. [OS 9.2]
- Joystick 1 (row 8) = `0B59H` (2905), joystick 2 (row 9) = `0B5AH` (2906). **Bits (in PICTURE, 1 = active):** `INS` = 01H, `UP` = 02H, `DOWN` = 04H, `FIRE` = 08H, `ACC` = 10H, `RIGHT` = 20H, `LEFT` = 40H. [PG][GRAF][OS 9.4]
```z80-asm
        LD   A,($0B59)     ; joystick #1 (PICTURE row 8)
        AND  64            ; LEFT
        CALL NZ,MOVE_LEFT
        LD   A,($0B59)
        AND  32            ; RIGHT
        CALL NZ,MOVE_RIGHT
        LD   A,($0B59)
        AND  8             ; FIRE
        CALL NZ,FIRE
```
- Reading the same bits from **port 58H** they are **inverted** (0 = pressed) – the sample PR17 of [GK] uses this: `DI : LD A,(0B11H) : AND F0H : OR row : OUT (3),A : IN A,(58H) … EI`.
- ⚠ In the sample programs of [GRAF] the logic of the joystick tests (`AND JOY_DOWN / JP Z,MOVE_DOWN`, `AND JOY_LEFT / JP Z,…`) is inconsistent with the PICTURE "1 = active" semantics (some tests use `JP Z`); in practice `AND mask / JP NZ` is correct for PICTURE.
- For games examining PICTURE is better than INKEY$/KBD_CHIN: several keys at once, diagonal movement. [OS 9.4]

### 6.4 Key codes, LOCK, auto-repeat

- `LOCK_KEY` (`0B66H`): b0 = CAPS LOCK (CTRL+LOCK, "C" cursor), b1 = SHIFT LOCK (SHIFT+LOCK, "S"), b3 = ALT LOCK (ALT+LOCK, "A"). The lock-cursor characters: normal `7FH`, CAPS `9EH`, SHIFT `9FH`, ALT `8FH`.
- `DELAY_KEY` (`0B65H`) = delay before the repeat, `RATE_KEY` (`0B67H`) = repeat rate, in 20 ms units. For the joystick the direction codes repeat alternately.
- **CTRL+ESC** = STOP: `STOP_FLAG` = `FFH`. **CTRL+P** = HOLD (it "sticks" in the ROM IT until a key press; `HOLD_DIS` = `FFH` forbids it). [OS 9.2]
- Accented codes: `90H`=á … `98H`=ű (lower case `90H..98H`), upper case (SHIFT) `80H..88H`; ALT+digits `A0H..A9H`, ALT+letters `B1H..CAH`, ALT+accented `D0H..D8H`, CTRL+accented around `CFH..DFH` (the full table is in chapter 15).
- Joystick codes at KBD_CHIN: front/built-in: UP `05H`, DOWN `18H`, RIGHT `04H`, LEFT `13H`, FIRE `06H`, ACC `01H`; rear: UP `E5H`, DOWN `F8H`, RIGHT `E4H`, LEFT `F3H`, FIRE `E6H`, ACC `E1H`.

---

## 7. Interrupts

- The Z80 runs in **IM 1**; the TVC hardware allows no other mode. INT jumps to address **0038H**. [OS 2.1, 3.2]
- The cause of INT can be of three kinds: (1) the **1→0 transition of the sound generator output** (sound IT, if bit b5 of port 05H = 1), (2) the **CRTC cursor output** (by default once per frame, 20.096 ms), (3) an **expansion card** (CSTL0..3). The sound and cursor ITs are a **logical OR**, indistinguishable by software, so the two cannot be used at the same time: **disable the sound IT** (05H b5 = 0) if you wait for the frame with `HALT`. [OS 3.1][GRAF 12]
- **Acknowledgement:** writing to **port 07H** (any value) clears the cursor/sound IT. **Reading port 59H**: b4 = 0 → cursor/sound IT pending; b3..b0 = 0 → CSTL3..0 pending. Card IT enable/clear: bit b7 of ports 58H..5BH. For resetting the sound frequency divider for exact timing: **read port 5BH**. [OS 3.1]
- **The ROM interrupt handler** (`0038H` → ROM): pages in `70H`, serves the devices according to `INT_DES` (`0B10H`, default `FCH`) (video, keyboard, editor cursor, sound…), **increments the 16-bit `INTINC` (`0B1DH`) counter**, refreshes the keyboard (`PICTURE`), **writes the border colour from BORDER**, at the end `INT_EXIT` (`0B41H`): restores the paging from P_SAVE, `POP AF`, **`EI`**, `RET`. [OS 3.2, Appendix 3][ROM-K]
- **Own interrupt handler:** by modifying the RAM code at `0038H` you can call your own routine before the OS (taking care of the paging, the registers and the return into the OS routine); or you can replace the whole handler (according to [OS] by rewriting the RAM code starting at `0038H`, or the ROM jump in it – "with serious consequences"). The 3rd method according to [GRAF]: **redirect the end of the system interrupt to your own routine** (the TVC Boing Ball Demo plays its music this way every 20 ms). [OS 3.1–3.2][GRAF 12]
- **Frame synchronisation**: `HALT` – waits for the next interrupt (20 ms). For measuring time: INTINC (overflow 65536·20 ms ≈ 1311 s), or the number of `HALT`s. [GRAF 12]
- The Z80 **NMI** is not used by the base unit of the TVC (only by expansion units). [HW 2.2.1]
- About disabling interrupts: VT-DOS/UPM keep their own clock (1/50 s); do not disable the IT for longer than 1/50 s. [VTDOS 4.2.5]

---

## 8. Ports, system variables, free areas

### 8.1 The full list of ports

Only the lower 8 address bits are decoded; the TVC uses **128 port addresses** (mirror addresses marked separately). [HW 2.2.3, 4.2.1][PG]

| Port (hex/dec) | R/W | Function |
|---|---|---|
| `00H` (0) | W | **Border colour**: b7 I, b5 G, b3 R, b1 B (the ROM IT writes it from `BORDER`!) |
| `01H` (1) | W | printer parallel data |
| `02H` (2) | W | **memory paging** (b7,b6 LAP3; b5 LAP2; b4,b3 LAP0; b2 LAP1) – mirror: `P_SAVE` (`0003H`) |
| `03H` (3) | W | b3..b0: **keyboard row** (0..9); b7,b6: expansion card IOMEM selection (CSTL0..3 = 00..11) – mirror `0B11H` |
| `04H` (4) | W | sound **PITCH low 8 bits** |
| `05H` (5) | W | b3..b0: PITCH high 4 bits; **b4: sound signal enable (1 = sounds, 0 = silent, DAC mode)**; **b5: sound IT enable**; b7,b6: tape motor (b6 left, b7 right connector) – mirror `0B12H` |
| `06H` (6) | W | b1,b0: **graphics mode** (00 = G2, 01 = G4, 1x = G16); b5..b2: **sound amplitude** (0..15); b7: printer STROBE (0 is active) – mirror `0B13H` |
| `07H` (7) | W | clear cursor/sound interrupt (value irrelevant) |
| `0CH..0FH` | W | **video paging register (64k+ only)**: b5,b4 displayed bank, b3,b2 bank in page 2, b1,b0 bank in page 1 |
| `10H..1FH` | R/W | expansion slot 0 (serial card: `10H` data, `11H` USART command/status) |
| `20H..2FH` | R/W | expansion slot 1 (`20H`, `21H`) |
| `30H..3FH` | R/W | expansion slot 2 (`30H`, `31H`) |
| `40H..4FH` | R/W | expansion slot 3 (`40H`, `41H`) |
| `50H` (80) | W | tape output: writing toggles a flip-flop (value irrelevant); `51H..57H` the same |
| `58H` (88) | R | **keyboard columns** (0 = pressed) – row selection on 03H beforehand; W b7: card 0 IT enable/clear |
| `59H` (89) | R | b4: cursor/sound IT pending (0 = active), b3..b0: CSTL3..0 IT pending; **b5: tape data; b6: black-and-white(0)/colour(1) switch; b7: printer ACK**; W b7: card 1 IT |
| `5AH` (90) | R | card identifiers: b1,b0 = slot 0, b3,b2 = 1st, b5,b4 = 2nd, b7,b6 = 3rd; `00` serial, `10` floppy, `01` not used (VGB), `11` empty; W b7: card 2 IT |
| `5BH` (91) | R | **clear the sound frequency divider** (must be read, for exact timing); W b7: card 3 IT |
| `5CH..5FH` | | mirror: `58H..5BH` |
| `60H..63H` (96..99) | W | **palette registers** 0..3 (b6 I, b4 G, b2 R, b0 B); `64H..6FH` the same |
| `70H` (112) | W | CRTC register select (b4..b0) |
| `71H` (113) | R/W | CRTC register data; `72H..7FH` the same |
| `80H..9FH` | | reserved for the (never realised) TV game module |
| `A0H..FFH` | | not used |

- The TVC uses no port above 80H..FFH beyond the above; **always write the mixed bits of the ports together with the mirror** (03H, 05H, 06H).
- The **I/O memory (`EXT`)** is the memory of the expansion cards in page 3, see 2.3.

### 8.2 Expansion cards

- Connectors from left to right: **CSTL3, CSTL2, CSTL1, CSTL0**; CSTL0 is on the right. Port range per card 16 (from `10H`, `20H`, `30H`, `40H`), the card's ROM/RAM is 8 kB (`C000H..DFFFH`, if EXT is in LAP3 and 03H b7,b6 selects it). [OS 4.1][HW]
- Initialisation examines the card identifier (5AH); the table of an identified card is at `0040H`, `0070H`, `00A0H`, `00D0H`: byte 0 = length of the identifier name, 1..6 name, 7 = unit number; then a 40-byte buffer (at a call `IX` points to it). Known names: `RS232` (serial), `DISK` (floppy). The format of the card's ROM (MOPS header): `C000H` `'MOPS'`, `C004H` name length, `C005H` name (6 bytes), `C00BH` address of the initialisation routine, `C00DH` number of functions, `C00EH` interrupt routine, `C010H` character I/O, `C012H` block I/O, `C014H..` further functions. **An identified card without proper ROM content makes the machine inoperable.** [OS 4.1]
- The MOPS identifier is also used for the program module: `'MOPS'` (`4DH 4FH 50H 53H`) at `C000H` → the OS jumps to `C004H`; the module must do the paging (U0 into LAP0) and enable the IT, clear WARM_FLAG. The entry point of the module in the ROM: `0C30DH`: `LD A,20H / OUT (2),A` (SYS,RAM,RAM,CART) → `0C311H`. [OS 2.4][PLUS]

### 8.3 Freely usable areas (summary)

| Area | Size | Condition |
|---|---|---|
| `0100H..06FFH` (ASCII screen) and `0700H..073FH` | 1600 B | if you do not use the editor/BASIC screen editor (because of the 2.0/64k+ connection points avoid the `0700H..` part) |
| `0740H..0AFFH` | 960 B | if you do not use the characters with codes 128..223 |
| `0BF0H..0E47H` | 600 B | if there is no cassette/file operation (MDD/CLI also uses this!) |
| `0E48H..0E97H` | 80 B | editor work area – free |
| `0EACH..16ABH` | 2048 B | system stack; a part of it can be used if stack use is small (10 consecutive PUSH/CALL ≈ 40 B) |
| `16ACH..19EEH` | 835 B | BASIC work area – free if you do not use BASIC/ROM functions |
| `19EFH..HI_MEM` | ~42 kB | user program (the BASIC program also starts here) |
| U3 `C000H..FFFFH` | 16 kB | with paging (`B0H`), BASIC does not use it |
| `0040H..00FFH` | | expansion card tables – only if there is no card |

---

## 9. Starting, loading a machine-code program, returning to BASIC

### 9.1 The storage format of the BASIC program (this is used by the "embedded" machine-code programs)

The BASIC program starts at the `TEXT`/`VLOMEM` address (default: `19EFH` = 6639); each line [BSEG Data representation]:

```
1 byte   the length of the line + 1, i.e. the distance to the next line (including the length byte)
2 byte   line number (low byte first)
n byte   compressed line (1-byte tokens instead of keywords, b7 = 1; DATA, string, REM not compressed)
1 byte   FFH end-of-line mark
...
1 byte   00H at the end of the program  (the symbol table begins after it)
```
Tokens (excerpt [PLUS appendix 1]): `0DDH` = PRINT, `96H` = `(`, `95H` = `)`, `0EFH` = GOTO, `0D8H` = RUN, `0F9H` = CLS, `0EEH` = GRAPHICS, `0E0H` = OUT, `0DEH` = POKE, `0D1H` = EXT, `0FCH` = REM, `0FDH` = `:`, `0FEH` = `!`, `0FFH` = end of line. Characters with codes 128–159 in variable names are compressed to a code 128 smaller.

### 9.2 The "self-starting" BASIC header + machine code (the method of [GRAF])

The line `10 PRINT USR(7000)` with tokens and the machine code in the same file, with `ORG 6639`. It can be assembled with TVC Studio (`.cas` file, embedding into a BASIC loader) or another assembler; loading the `.cas` into an emulator (`WinTVC`, `PCZ80TVC`) or converting it to WAV and loading it into a real machine it starts with RUN:

```z80-asm
        ORG     6639                    ; start address of the BASIC program
        ; --- BASIC header: 10 PRINT USR(7000) ---
        DB      $0F,$0A,$00,$DD         ; line length (15), line number 10, PRINT
        DB      ' USR'                  ; space + "USR"
        DB      $96                     ; "("
        DB      '7000'
        DB      $95,$FF                 ; ")" and end of line
        DS      346,$00                 ; padding: 6639+15+346 = 7000
        ; --- machine code at address 7000 (1B58H) ---
INIT:   ...
        RET                              ; back to BASIC (it prints HL)
        END
```
- The **padding** must be computed so that the machine code falls exactly at the address given in `USR(...)`: `address − (6639 + 15)` zero bytes. (The `6659` version of [GRAF] writes 5 zeros in the text, in the 2023 listing `DB 0,0,0,0` = 4 appears – for 6659, 5 are needed: 6639+15+5. Use the 7000 version or calculate.)
- On return BASIC `USR` **displays the content of HL** (signed integer). [BSEG USR]
- The samples of [GRAF] after `LD A,$50 … OUT (2),A` restore the paging at the end of the run with `LD A,$70 … OUT (2),A`, and return to BASIC with `RET`.

### 9.3 USR and EXT – the link between BASIC and machine code

- **`USR(X[,Y])`**: `X` = the address of the subroutine; `Y` (if present) goes into `HL` before the call; the value of the function is `HL` at the end of the routine. Freely usable: `HL, BC, DE, AF, DE', AF', C'`. **It carries the BASIC state:** `IX` = start of the BASIC variable area, `IY` = last byte of the BASIC stack, `HL'` = the next element of the source program, `B'` = the current token – these **must be returned unchanged** if you return to BASIC with `RET`. The routine must end with `RET`. [BSEG][PLUS]
- **`EXT n,hl,de,bc`** (n = 0..6): calls the n-th address of `USRTAB` (`0021H`, 2 bytes/entry); the parameters go into the HL, DE, BC registers; **no value can be returned**; a 0 address = empty statement. `EXT3`/`EXT4` collides with the Videoton debugger (RST 28H); the addresses of `EXT5`/`EXT6` are corrupted by the `SOUND` statement of BASIC 1.2/1.3 (a bug, fixed from 2.0). [OS 5][PLUS]
- The usual way to plant machine code from BASIC: a `DATA` + `READ`/`POKE` loop. With the `LOMEM n` statement the start of the BASIC program area can be moved up so that the machine code at the old start address (6639..) is not lost on NEW/LOAD; `VLOMEM` (`1720H`) can also be rewritten. Example [OS 4.2.1]: `10 LOMEM 6674 : POKE 5920,18 : POKE 5921,26` (VLOMEM = `1A12H`). `EXT0` is set by `POKE 33,lo : POKE 34,hi`. [OS 4.2.1]
- **Important:** programs loaded/saved to a non-standard start address get into place only if VLOMEM has not been rewritten; **before loading machine-code games a double RESET is recommended** (cold reset: VLOMEM to default). [OS 13.8]
- `FREE`: the number of free bytes; after changing HI_MEM a RUN/NEW is needed. [OS 7.1]

### 9.4 Standalone start, "without BASIC"

- After RESET the system starts from **0000H (SYS ROM)** (`02H` port = `00H`: SYS,U1,VID,CART). Initialisation: CRTC setting → COLD/WARM_FLAG check → U0, video memory, U1/U2/U3 test (error: blinking border / red border for a few seconds) → filling the RAM vectors, character set, system variables from the EXT ROM → identification/initialisation of the cards (with a floppy card the cassette calls are redirected) → **checking the program module at `C000H` for the `'MOPS'` identifier** (if present: jumps to `C004H`; otherwise BASIC). [OS 6]
- **Warm RESET** (pressing the RESET button once): does not test/clear memory, HI_MEM is kept, the BASIC program is kept; it reinitialises the CRTC, the definable characters (the redefined characters are lost!), the vectors and the I/O assignment. Pressing the button **twice** (within half a second) is a **cold RESET**. [OS 6]
- From BASIC 2.0: the variables `CENBLE`, `RESTART`, `MOPS_WARM`, `BASFLG` and the `RESET` (`072BH`) entry control whether the program module or BASIC starts, and whether a BASIC program stored in ROM (in `SAVE`d form, **without the 16-byte header and the 128-byte pre-block of the floppy `.CAS`**, copied to **`19EFH`**) runs automatically (`BASFLG` b2, b3). [PLUS]
- Quick return from a program module to BASIC (ROM-version independent): with the IT disabled, SYS ROM into page 0, then jump to the address **`DE = 22`** (on entering the program module `DE` receives the address pointing into page 0; the text of [PLUS] does not mark the number base); recommended only at the beginning of the module start, because BASIC assumes the state after reset. [PLUS]

### 9.5 Header of the saved program file (cassette/floppy `.CAS`)

`SAVE` writes the memory image of the program (from `19EFH` to the final 00H) with a **16-byte header**: `00`, type (1 = program, 0 = ASCII), 2 bytes size (including the final 0), **autorun byte** (≠0 → runs immediately after loading), 10 bytes 0, version number (0). On a floppy the `.CAS` file has in addition a **128-byte** header block at its start (UPM compatibility); the MDD handles this (the file pointer is at 128 after opening). [BSEG][OS 13.4–13.8][FLOPPY 5.2]

### 9.6 Summary skeleton program

```z80-asm
; --- skeleton assembled from [GRAF] and [OS] ---
VRAM        EQU  $8000
P_SAVE      EQU  $0003
PORT2       EQU  $02
MODEPORT    EQU  $06
PORT06_MIR  EQU  $0B13
        ORG  6639
        DB   $0F,$0A,$00,$DD,' USR',$96,'7000',$95,$FF
        DS   346,0
START:  LD   A,(PORT06_MIR)    ; graphics mode: G4 (01)
        AND  %11111100
        OR   1
        LD   (PORT06_MIR),A
        OUT  (MODEPORT),A
        RST  30H : DB 05H      ; CLS (clears the screen, with the paper colour)
        LD   A,$50 : LD (P_SAVE),A : OUT (PORT2),A   ; VID into page 2
        ; ... drawing into the VRAM ...
MAIN:   HALT                   ; frame sync (sound IT disabled!)
        ; ... game logic, keyboard: LD A,($0B59) ...
        JP   MAIN
        ; exit:
EXIT:   LD   A,$70 : LD (P_SAVE),A : OUT (PORT2),A
        RET                    ; (IX, IY, HL', B' must stay unchanged!)
```

---

## 10. Sound

### 10.1 The sound generator

- **12-bit programmable divider**, clock 3.125 MHz. The division: `4096 − PITCH`. The output frequency after the further divisions: **`f = 195312.5 / (4096 − PITCH)` Hz**, `PITCH = 0..4094`; **`PITCH = 4095` → no sound** (pause). The pitch is **not linear** in PITCH: `PITCH=0` → 47.68 Hz, 1 → 47.70 Hz, 2 → 47.71 Hz; `4000` → 2034.51 Hz, 4001 → 2055.92 Hz, 4002 → 2077.79 Hz (the setting is fine for low notes, coarse for high ones). The algebraic inverse: `PITCH = 4096 − 195312.5 / f`. [OS 11.1][ROM-L 1.8][MUSZ]
- The same divider (after further halving: `1562.5/(4096−PITCH)` kHz) also gives the **receive/transmit clock of the serial line**; therefore producing sound can disturb the speed of the serial line (`SER_OK` = `FFH`). [OS 11.1]
- The sound signal reaches the output and the UHF modulator through a **4-bit amplitude control** (16 levels). [MUSZ]

### 10.2 The ports and bits of sound

| Port | Bits | Function |
|---|---|---|
| `04H` | b7..b0 | PITCH low 8 bits |
| `05H` | b3..b0 | PITCH high 4 bits |
| `05H` | **b4** | **sound signal enable: 1 = sounds, 0 = the generator's signal does not get out** (the amplitude level then appears as a constant DC voltage) |
| `05H` | **b5** | sound interrupt enable (1 = IT at the end of the period of the sound signal) – **for normal sound disable (0)** |
| `05H` | b7,b6 | tape motor control (they must stay unchanged → use the `0B12H` mirror) |
| `06H` | **b5..b2** | **amplitude 0..15** (the 4 bits must be written shifted left by 2), b1,b0 = graphics mode, b7 = printer STROBE (to be left unchanged → `0B13H` mirror) |
| `5BH` (IN) | – | reset the frequency divider (for sound IT with exact timing) |

⚠ The port table of [PG] gives 05H b4 as "sound disable (1)"; [OS], [HW], [GK] and [GRAF] all say **b4 = 1 → sounds**. The "Set Sound ON" sample of [PG] (`AND 128+64 / OR $F`) does not set b4 either – **do not follow it**. The text of [GK] 2.4 wrongly writes "port 03 b4", in fact it is 05H b4. According to [ROM-L] the amplitude sits on bits "b0..b2" of 06H, but [OS], [GRAF], [GK] and the sample codes all say **b5..b2**.

### 10.3 Producing sound (the samples of [GRAF])

```z80-asm
; setting the volume (VOLUME 0..15) – using the 06H mirror
        LD   A,15
        SLA  A : SLA A            ; shift left by 2: it lands on b5..b2
        LD   L,A
        LD   A,($0B13)            ; 06H mirror
        AND  128+64+2+1           ; clear b5..b2
        OR   L
        LD   ($0B13),A
        OUT  (6),A
; pitch (PITCH = HL) and sound enable
        LD   HL,2000
        LD   A,L : OUT (4),A
        LD   A,($0B12)            ; 05H mirror
        AND  128+64+32+16         ; clear the low 4 bits  (b5 – sound IT – is kept too!)
        OR   16                   ; sound on
        OR   H                    ; upper 4 bits of PITCH
        LD   ($0B12),A
        OUT  (5),A
; switch the sound off
        LD   A,($0B12) : AND 128+64 : LD ($0B12),A : OUT (5),A
```
- ⚠ The `AND 128+64+32+16` above keeps **b5 (sound IT)** if it was switched on; the music-player sample of [GRAF] uses `AND 128+64+32` and disables the sound IT separately. Disabling the sound IT: `05H` b5 = 0 (the [GRAF] `STOP_SOUND` routine clears both b4 and b5 with `AND 128+64`).
- The sound **keeps playing until you switch it off** (or set another sound) – you must measure the duration (DURATION) yourself. Methods [GRAF 12]: (1) the **`INTINC` (`0B1DH`) system time** (increments every 20 ms; 16 bits, overflows every 1311 s); (2) **`HALT`** in the main loop (20 ms); (3) your own interrupt routine that steps to the next note of the music every 20 ms. E.g. `HALT ×5` = 100 ms.
- The OS call: `TONE_SET` (`RST 30H : DB 33H`, `B` = time·20 ms, `C` = amplitude, `DE` = PITCH) – handled with the `SND_ACTIVE`/`SND_IRQ` variables, it uses the sound IT.

### 10.4 Playing music (data format from the [GRAF] sample)

Music data: **words (`DW`) in pairs: `PITCH`, `DURATION` (20 ms units)**, **PITCH `4095` = rest**, `DURATION = 0` = end of the music. In the main loop (paced at 20 ms by one `HALT`), in every round: if the remaining `DURATION` ≠ 0, decrement it; if 0, read the next note, send it out (PITCH → port 4/5, sound on), load its `DURATION`. Example data: `DW 3349,10,3503,10,3349,10,3503,10,3598,20,4095,1,3598,20 … DW 4095,40 : DW 0,0`. Exit on ESC: `LD A,(2904)`/`CP 8` (the 7th keyboard-matrix row, ESC = 08H in PICTURE). [GRAF 12.6]

### 10.5 Digitised sound (4-bit DAC mode)

- If `05H` b4 = 0 (sound signal disabled), the sound output carries the **level corresponding to the amplitude value**: the amplitude control can be used as a **coarse 4-bit D/A converter**. The samples must be written to bits **b5..b2 of port 06H** at the rate of the sampling frequency (b7,b1,b0 must be preserved). The sound IT must also be disabled (05H b5 = 0). [GRAF 13][OS 11.1]
- Preparing the source sound: 8-bit, mono, **unsigned PCM WAV**, 8..44 kHz (recommended 11025, 22050, at most 44100 Hz); Audacity export (WAVEX, Unsigned 8-bit PCM); conversion with the **TVCdigi** program: "2×4 bit/byte" (two samples in a byte, smaller size; the player sends the upper nibble first) or "4 bit/byte + graphics mode" (bytes that can be sent directly to 06H). [GRAF 13]
- **Player** (simple; the [GRAF] source, with the obvious header typo corrected):
```z80-asm
INIT:   LD   A,($0B12) : AND 255-32-16 : LD ($0B12),A : OUT (5),A   ; disable sound signal and sound IT
        LD   A,($0B13) : AND 128+64+2+1 : LD ($0B13),A : LD C,A      ; amplitude = 0, C = 06H base
        LD   HL,DIGI_SOUND : LD DE,DIGI_SOUND_LENGTH
PLAY:   LD   A,(HL) : SRL A : SRL A : AND %00111100 : LD B,A         ; upper 4 bits -> b5..b2
        LD   A,C : OR B : OUT (6),A
        LD   B,DIGI_DELAY
D1:     DJNZ D1
        LD   A,(HL) : SLA A : SLA A : AND %00111100 : LD B,A         ; lower 4 bits -> b5..b2
        LD   A,C : OR B : OUT (6),A
        LD   B,DIGI_DELAY
D2:     DJNZ D2
        INC  HL : DEC DE : LD A,D : OR E : JP NZ,PLAY
        LD   A,C : LD ($0B13),A : OUT (6),A : RET                    ; mute
DIGI_DELAY EQU 5                       ; for 22 050 Hz (to be tuned by trial; 1..255)
DIGI_SOUND INCBIN "DigiSound.bin"
```
  A smaller `DIGI_DELAY` = higher/faster playback, a larger one = lower/slower; at 44 kHz the wait can even be omitted. According to [GRAF], playback during a game (with the sound interrupt) will be in a separate document (not yet finished). [GRAF 13.5]

---

## 11. Graphics techniques in assembly

### 11.1 The basic technique: blitting a byte-exact image piece (sprite)

On the TVC the cheapest "sprite" is a rectangular image piece that you **copy byte by byte** into VRAM: position = `$8000 + row*64 + column_byte`, the next row is `+64`. The X position is given **in bytes** (0..63), so the horizontal step = 8 (G2), 4 (G4), 2 (G16) pixels; the vertical step is any pixel row. The sprite width must be a whole number of bytes (a multiple of 4 px in G4, 8 px in G2, 2 px in G16); a narrower shape can be accommodated with "empty" (background-coloured) columns. [GRAF 7]

```z80-asm
; [GRAF 7] PUTSPRITE: HL = sprite data, DE = VRAM address, A = height (rows); width: 4 bytes
PUTSPRITE: LD   BC,64             ; row length
@LINE:     LDI : LDI : LDI : LDI  ; as many LDIs as the width in bytes (BC: 64 -> 60)
           EX   DE,HL
           ADD  HL,BC             ; DE += 60 (BC = 64 - width after the LDIs)
           EX   DE,HL
           DEC  A
           JP   NZ,@LINE
           RET
```
- Repeated `LDI` instead of `LDIR`: according to [GRAF] `LDIR` takes 20(+1) clocks/byte, `LDI` 16 → ~20 % faster. It is worth writing a separate routine for each width. [GRAF 7]
- The TVC has no `ADD DE,BC`; hence the `EX DE,HL / ADD HL,BC / EX DE,HL` trick.
- The **sprite data format** in the moving example of [GRAF]: 1st byte = width (bytes), 2nd byte = height (pixel rows), then the bytes row by row; the **[GE]** format: 1 byte type (`1` unmasked, `2` masked), width (bytes), height (pixels), then the data (for masked: **1 mask byte + 1 image byte alternating**).
- The bytes of the image **mean different things in each mode**: a sprite drawn for G4 will be distorted in G2/G16 (4.3).

### 11.2 Moving in front of a single-colour background (fast)

If the edges of the sprite are filled with the background colour (according to the step), the drawing **erases itself**: no background saving. Example [GRAF 9]: a 10-byte-wide (20-pixel G16) spaceship, X ±1 byte; `HALT` before drawing (frame sync).

### 11.3 Masked (transparent) sprite

Mask: **all bits 1** for the transparent pixels, **0** at the visible points. Drawing: `screen AND mask` (clears the sprite's place) → `OR sprite` (puts the image on) – byte by byte. Moving: (0) copy back the earlier background, (1) save the background behind the sprite, (2) AND mask, (3) OR sprite. Against flicker, **place the raster interrupt under the sprite** (4.7.1), wait with `HALT`, and so a whole frame time is available for the operation. [GRAF 10]

```z80-asm
DRAW_SPRITE:                       ; IX = sprite data, DE = mask, HL = VRAM address
        DI
        LD   (SAVE_SP),SP
        LD   SP,SCREEN_WIDTH-SPR_WIDTH    ; SP as a 16-bit constant for the row jump
        LD   C,SPR_HEIGHT
ROW:    LD   B,SPR_WIDTH
COL:    LD   A,(DE)              ; mask
        AND  (HL)                ; background AND mask
        OR   (IX+0)              ; OR sprite
        LD   (HL),A
        INC  DE : INC HL : INC IX
        DJNZ COL
        ADD  HL,SP               ; next row (64 - width)
        DEC  C
        JP   NZ,ROW
        LD   SP,(SAVE_SP)
        EI
        RET
```
**Using SP as a constant** is a speed-up; **`DI`** is needed meanwhile (an interrupt would write to the stack), and the ROM IT runs again only at the end. [GRAF 10][GE FastDraw]

### 11.4 Tile map

Levels in a small space: you divide the screen into tiles, and the level is a **tile-index array** (row by row, left to right). E.g. in G4 a 16×20-pixel tile = 4×20 = 80 bytes; 16×12 tiles = **192 bytes/level**, 5 tiles 400 bytes. Drawing: page in VRAM → read the tile index → the address of the tile's sprite → `PutSprite` → screen address + tile width → at the end of a row + (tile height−1)·64. [GRAF 8]

### 11.5 Back screen (double buffer) and the Game Engine

- U3 (`C000H..FFFFH`) can be used as a back screen (the [GE] "use back screen" mode: drawing goes to the upper 16 kB, and only the changes are copied from there into VRAM; this needs 64k, with the whole RAM paged in, and the copy routines work with a temporary `VID` page-in). Advantages: flicker-free, more masked sprites; disadvantages: +16 kB, slower. The "direct screen" mode: faster, roughly 4–6 medium masked sprites fit per frame without flicker. [GE 3]
- The [GE] sprite buffer: by default it uses the `$100..$73F` (ASCII screen) area, then allocates downwards from the top of memory.
- **Memory-layout advice (GE):** if the program is >25 kB, its code overlaps page 2 (where VID goes): put the screen operations into routines at the beginning of the source, on page 0/1, and page VID in only for the duration of drawing. [GE 6.1]
- Further functions of the Game Engine: `SetGraphics/SetPalette/SetBorder`, `SetMemory` (`MEM_DEFAULT`=70H, `MEM_VID_ON`=50H, `MEM_FULL_64K`=B0H, `MEM_48K_VID`=90H), sprite animation, vertical hardware scroll (`ScrollUp/Down`), unpacking ZX7-compressed data (`ZX7Decompress`), `WaitForSync`, `SetRasterInterruptPos`, joystick/keyboard, sound, `FillMem/MemCopy`. Planned: horizontal hardware scroll, digital sound. [GE]

### 11.6 Speed-up tricks on the TVC (from the documents)

- Writing to VRAM with `PUSH` (SP = target): 2 bytes at once (clearing, filling) – `DI`!
- A series of `LDI` instead of `LDIR`; a precomputed `ToNextRow`.
- Bit/pixel operation: `OR/AND` (4×7 clocks) is faster than a `SET/RES` pair (2×15) – for colours 0 and 3 a single instruction is enough.
- `HALT`-based frame sync + moving the position of the interrupt (4.7.1).
- VRAM access is slower because of the CRTC (clock stretching, 4.2); it is worth doing the calculations in RAM.
- Direct port/memory access instead of system calls (keyboard: `0B59H`, sound: ports, graphics: VRAM).
- Tools mentioned in the sources: **TVC Studio** (István Oravecz; assembler + `.cas`/`.wav` production), **TVC Developer Tool v2.26**, **BMPToTVCSprite** (24-bit BMP → sprite binary), **TVCdigi**, emulators **WinTVC**, **PCZ80TVC**, original books at `tvc.hu`. [GRAF 1,3]

---

## 12. Tape, printer, serial line

### 12.1 Cassette (tape recorder)

**Hardware:** writing `50H` (the value is irrelevant) toggles a flip-flop → the output signal (after amplitude division, to the tape recorder); the incoming signal, after shaping, can be read on bit **`59H` b5** (the transitions are detected by software); **`05H` b6/b7** are the motor controls of the two tape connectors (b6 left, b7 right; the ROM starts it before every data transfer and stops it afterwards; the inputs and outputs of the two connectors are in parallel). [OS 13.1]

**Tape format** (the information is carried by the period of the signal):
- leader tone: **10240** periods at the beginning of a header block, **5120** at the beginning of a data block, period **470 µs** (2128 Hz; 4.8 / 2.4 s); one sync period **736 µs** (1359 Hz); bits: **"0" = 552 µs** (1812 Hz), **"1" = 388 µs** (2577 Hz); the block ends with 5 periods of 470 µs; the motor starts about 1 s before the leader tone. Speed: 226.5 (00H's) … 322.2 (FFH's) bytes/s. [OS 13.1]
- Block = **6-byte head** (empty byte, sync byte `6AH`, block type: `00` data / `FFH` header, file type: `1` buffered / `17` unbuffered, write protection, sector count) + sectors (sector number from 0, byte count 0 = 256, data 1..256 bytes, end-of-file flag (0, non-0 for the last one), **2-byte CRC** – the more significant first). A block has 1..256 sectors.
- **Buffered file** (BASIC OPEN OUTPUT): one header block (only the file name) + 0..n single-sector data blocks, through the buffer on LAP0; **unbuffered** (program save): one header block (name + max. 16 data bytes: `00`, type (1 = program, 0 = ASCII), 2-byte length, autorun, …, version number) + 0/1 data block (1..256 sectors).
- **System variables:** `BUFFER` (`0B6BH`: 0 = unbuffered, ≠0 buffered; to be set before opening for writing), `REMRED` (`0B6CH`: motor control: `00H` read left/write right, `40H` read right/write right, `80H` read left/write left (default), `C0H` read right/write left), `PROTECT` (`0B6DH`), `EOF` (`0B6EH`, ≠0: the last byte has been read too), `MUDDLE` (`0B6FH`, 2 bytes: CRC initial value; can be set before opening, must be set identically when reading).
- **Functions** (class 5): `D1H` CAS_CHIN (`C` = byte), `51H` CAS_CHOUT, `D2H` CAS_BKIN (`DE` = address, `BC` = length; on error `BC` = bytes not read), `52H` CAS_BKOUT, `D3H` CAS_OPEN (`DE` → length+name; length 0 = the first file; truncation to 16 characters, upper-casing; prints: *Searching / Found: / Reading:*), `53H` CAS_CRTE, `D4H`/`54H` CAS_CLOSE (read/write), `D5H` CAS_VERIFY. For an unbuffered file at most 16 characters can be written into the header with CHOUT/CHIN. Writing is completely finished only after closing/CLOSE.
- **Saving machine code as a BASIC program** [OS 13.8]: a starter BASIC line `10 X=USR(8192)` (the machine code at `2000H..2FFFH`) + the name (length+name) in memory + `BUFFER = 0` + CAS_CRTE + 16 header bytes with CAS_CHOUT (`00H, 01H, length L, length H, 00 or FFH (autostart), 11×00H`) + `CAS_BKOUT` (`DE` = `19EFH`, `BC` = the length from 19EFH to the end of the machine code) + `CAS_CLOSE` (`54H`). Leave space between the BASIC line and the machine code so that BASIC variables do not corrupt it.
- Inserting a floppy card redirects the cassette calls to the floppy automatically; to return to the cassette: write back `05H` into the table elements `0B05H` (read) and `0B0DH` (write); the cassette and CLI functions use the same RAM area – a warm RESET is recommended when switching. [FLOPPY 5.2.11]

### 12.2 Parallel (Centronics) printer

- Port `01H`: the byte to print. **STROBE: write b7 of port `06H` as 0, and a few µs later as 1** (taking the `0B13H` mirror into account). The printer acknowledges with /ACK; the ACK flip-flop can be read on **`59H` b7** (0 = active). The STROBE clears the ACK flip-flop. [OS 12.1]
- OS call: `41H` PAR_CHOUT (`C` = code; on a printer error (off-line, paper) it hangs, can be interrupted with STOP (CTRL+ESC), error `F5H`), `42H` PAR_BKOUT (`DE`, `BC`). From BASIC 2.0, character transcoding can be requested through the `PRNDEF` (`0725H`) hook. [OS 12][PLUS]
- ([ROM-L] puts the STROBE on bit `06H` b6 – a typo; according to [OS], [HW] it is **b7**.)

### 12.3 Serial line (RS-232, 8251A USART)

- The serial line is an **external card**, but the handler software is in the system-ROM extension (EXT). The hardware: **8251A USART** + V.24 drivers; the card is reached on the ports of its slot: **data: `10H/20H/30H/40H`**, **command/status: `11H/21H/31H/41H`** (slots 0..3). The **sound divider** supplies the transmit/receive clock: `1562.5/(4096−PITCH)` kHz; the baud rate is 1/16 or 1/64 of this. [OS 14, Appx. 21–22]
- **USART mode byte** (to port `x1H` after the internal reset command): `b7,b6` stop bits (01 = 1, 10 = 1.5, 11 = 2); `b5,b4` parity (X0 none, 01 odd, 11 even); `b3,b2` character length (00 = 5, 01 = 6, 10 = 7, 11 = 8 bits); `b1,b0` clock frequency (10 = 16×, 11 = 64×; 01 forbidden). **Command byte:** b6 internal RESET, b5 RTS on, b4 error reset, b3 BREAK, b2 receive enable, b1 DTR on, b0 transmit enable. **Status:** b7 DSR, b6 BREAK received, b5 framing error, b4 overrun, b3 parity error, b2 transmit buffer empty, b1 character received, b0 ready to transmit.
- System variables: `BAUD` (`0B69H` = **2921**; 0 = 110, 1 = 150, 2 = 300, 3 = 600, 4 = 1200, 5 = 2400, 6 = 4800, 7 = 9600, 8 = 19200), `FORMAT` (`0B6AH`: `EEH` = 8 bit/2 stop/no parity; `FEH` even; `DEH` odd; `6EH/7EH/5EH` the same with 1 stop bit; 7-bit ones: `EAH, FAH, DAH, 6AH, 7AH, 5AH`), `SER_OK` (`0B71H`).
- Functions: `E1H` SER_CHIN, `61H` SER_CHOUT, `E2H`/`62H` block, `E3H`/`63H` RS232_SET (speed and USART initialisation), `E4H`/`64H` RS232_CLOSE; errors `F4H` parity, `F3H` framing, `F2H` overrun. From BASIC 2.0, the `SERDEF` (`0728H`) hook for transcoding. [OS 22][PLUS]

---

## 13. Disk systems (floppy/VT-DOS/UPM) – from the assembly programmer's point of view

### 13.1 Overview

- The ROM of the **floppy interface card (HBF)** contains 4 modules: **FISH** (file handler, MS-DOS/MSX-DOS compatible FAT12 disk organisation), **DISKIO** (low level, WD1793 controller), **MDD** (MOPS Disk Device: a device emulating the cassette handler, usable from the TVC's original OS), **BASIC CLI** (commands from BASIC). The **VT-DOS** program module (cartridge) provides **VT-BDOS** (with CP/M 2.2 / MSX-DOS 1 compatible `CALL 5` calls) and the `COMMAND.COM` command interpreter. VT-DOS uses an **MS-DOS-compatible disk format** (512-byte sectors, 8/9 sectors/track, 40/80 tracks, 1/2 sides, FM/MFM, FAT12, subdirectories, 8.3 names). [FLOPPY][VTDOS]
- **UPM** is the CP/M 2.2-compatible system (128-byte records, FCB, `CALL 5`); UPM disks are interchangeable with the disks of VT-16 machines (512-byte sectors, 9/track, offset = 2, block 2048 B, 351 blocks ≈ 702 kB, 128 directory entries). [UPM 3.4.4]

### 13.2 The hardware of the floppy card (HBF)

| Port (X = the slot: 1..4 → base `10H`,`20H`,`30H`,`40H`) | Write | Read |
|---|---|---|
| `X0H` | FDC command register | FDC status register |
| `X1H` | FDC track register | track register |
| `X2H` | sector register | sector register |
| `X3H` | data register | data register |
| `X4H` | **parameter register** | **hardware status register** (b7 = INTRQ, b0 = DRQ) |
| `X8H` | **ROM page register**: `00H`, `10H`, `20H`, `30H` = ROM page 0..3 | – |

- Parameter register (`OUT X4`): `b7 SS` (side select), `b6 MON` (motor on), `b5 DDEN` (**0 = double density**), `b4 HLD` (head load; gated with the motor signal), `b3..b0 DS3..DS0` (drive select, 1 = active).
- **The card's memory:** `C000H..CFFFH` = a **4 kB page** of the 16 kB ROM (the page can be selected on port `X8H`), `D000H..DFFFH` = **4 kB RAM** (the variables of the floppy system). To access them the machine needs the `U0,U1,U2,EXT` (`F0H`) paging and the appropriate IOMEM selection (03H b7,b6). **After a reset the Page register must always be activated**, otherwise the FDC stays inactive. [FLOPPY 7]
- The FDC is an **FD1793**; the card records in IBM System 34 format; 5.25"/3.5"/3" drives, with or without READY, FM 125 kbit/s or MFM 250 kbit/s. A disk change cannot be detected by hardware – VT-DOS checks it with the volume identifier.

### 13.3 The environment of a transient program (VT-DOS, [VTDOS 4])

- Programs are **loaded at `0100H`** (TPA) and started by VT-BDOS with a `CALL`; at start the IT is enabled, the registers are undefined; the stack in VT-BDOS is small (FISH needs ≥200 bytes → you need your own stack). **Normal paging: `UUUU` (U0,U1,U2,U3 – `B0H`).** VT-DOS works with its own IT (Z80 **interrupt mode 2**) and its own console I/O; it bypasses MOPS.
- **Termination:** return with the original SP, `JP 0000H`, a `C=0` call, or function `80H` (`B` = error code, 20H..FFH triggers a message). `82H`: ABORT subroutine (`DE`), `83H`: disk-error subroutine.
- **Page 0:** `0000H` JP for termination · `0003H` IOBYTE (unused) · `0004H` current drive (0 = A) · **`0005H` JP into VT-BDOS (`CALL 5`)**, the upper byte of the address is the TPA limit · **`0008H` FISH entry (`RST 8`)** · **`0010H` DISKIO entry (`RST 10H`)** · `003BH` paging state · `003CH` PATH pointer · `003EH` load path · `0040H` parameter-list pointer · `005CH`/`006CH` unopened FCB from the 1st/2nd command-line parameter (the 2nd is overwritten by the first on opening: copy it) · `0080H` the whole command line (length byte + text + 0) / default DTA. `0008H..003AH` belongs to the program (except the FISH/DISKIO entries). [VTDOS 4.2][VTSRC valtozok.txt]
- **Limits:** to access another memory page the IT must be disabled (the VT-DOS clock is advanced by the IT: for at most ~1/50 s). Paging in the disk ROM/RAM: `UUUX` (`F0H`) paging, with the IT disabled; the card is always selected. The 64k+ **video paging cannot be used** (the VT-DOS video handler uses the video memory after the end of the screen). [VTDOS 4.2.5, 4.5.1]
- The VT-BDOS video handler is **64 columns, 24 rows**, VT-52 compatible (see Appendices, B).

### 13.4 VT-BDOS functions (`LD C,code : CALL 5`)

Parameter: `E`/`DE`; result: `A = L`, `B = H` (UPM compatibility). IX, IY and the alternate registers are preserved; the functions need ~8 bytes of stack; the flags are set with `OR A`. Unknown function: A,B,H,L = 0.

| Code | Function | Input / output |
|---|---|---|
| `00H` | termination | = `JMP 0`, error code 0 |
| `01H` | console input (echo) | `A` = character |
| `02H` | console output | `E` = character |
| `03H`/`04H` | auxiliary (serial) input / output | |
| `05H` | list (printer) output | `E` |
| `06H` | direct console I/O | `E=FFH` input (A=0: none), otherwise prints |
| `07H`/`08H` | direct input without echo / input without echo | MSX |
| `09H` | string output | `DE` → `$`-terminated |
| `0AH` | buffered line input | `DE` → buffer (`[0]` = max, `[1]` = read) |
| `0BH` | console status | `A` = 0 / `FFH` |
| `0CH` | version number | `A` = `22H` |
| `0DH` | disk reset | flushes buffers; DTA = `0080H` |
| `0EH` | select drive | `E` = 0 (A:), 1 (B:), … |
| `0FH` / `10H` | open / close file | `DE` → FCB; `A` = 0 success, `FFH` error |
| `11H` / `12H` | search first / next | `DE` → FCB; the hit is in the DTA |
| `13H` | delete | |
| `14H` / `15H` | sequential read / write (128 B record to/from the DTA) | `A` = 0 success, 1 error/EOF/full |
| `16H` | create file | `A` = 0 success |
| `17H` | rename | the new name at `FCB+17` |
| `18H` | login vector | `HL` |
| `19H` | current drive | `A` |
| `1AH` | set DTA | `DE` |
| `1BH` | allocation info | `E` = drive → `A` sectors/unit, `BC` = 512, `DE` total, `HL` free units |
| `21H`/`22H` | random read / write | random record number at FCB `+21H..+23H` |
| `23H` | file size | |
| `24H` | set random record number | |
| `26H` / `27H` | **block write / read** (MSX) | `HL` = number of records; record size in FCB `+0EH/+0FH`; `HL` = actually read |
| `28H` | random write with zero fill | |
| `2AH`/`2BH` | read/set date | `HL` year, `D` month, `E` day |
| `2CH`/`2DH` | read/set time | `H` hour, `L` minute, `D` second, `E` hundredth |
| `2EH` | write verify on/off | `E` |
| `2FH` / `30H` | absolute sector read / write | `DE` = sector, `L` = drive (1 = A:), `H` = count |
| `80H` | termination with error code | `B` |
| `81H` | previous error code | `B` |
| `82H` / `83H` | define ABORT / disk-error routine | `DE` |
| `84H` | versions | `A` = CP/M, `B` = ROM, `C` = VT-BDOS |
| `85H` | redirect character I/O to a file | `HL` = input FCB, `DE` = output FCB (0 = unchanged) |

**FCB (34/37 bytes):** `+0` drive (0 = default, 1 = A:), `+1..8` name, `+9..11` extension, `+0CH` extent number (low), `+0EH` extent high / **record size low**, `+0FH` record count / **record size high** (for the block functions), `+10H..13H` file size, `+14H..17H` volume identifier, `+18H..1FH` internal, `+20H` current record, `+21H..24H` random record (3 or 4 bytes). The UPM/VT-BDOS functions do not see subdirectories – FISH is needed for that. [VTDOS 4.3]

### 13.5 FISH (`RST 8`; function code in `A`) and DISKIO (`RST 10H`; command in `A`)

- **Conventions:** `A` = function code; `IX` is often the DTA, `DE` the FCB; **result `A` = error code (0 = ok), flags set with OR A**; the paging and `IY`, `AF'..HL'` are preserved. **FCBs, path strings and the stack (≥200 bytes) must be on pages 0..2**; the data area (read/write) may also be on page 3, but slower (buffering). With DISKIO the data must also be on the lower 3 pages; before modifying a disk with DISKIO, FISH must be prepared by flushing its buffers (0EH). Both FCB types are **48 bytes**. FISH is not re-entrant. [VTDOS 4.2.6][FLOPPY 5.3]
- **FISH functions:** `01H` parse a path string (`DE` FCB, `HL` string, `C` file-name flag → `B` flag bits) · `02H` change directory (`HL`) · `03H` current directory (`B` = drive → `HL`) · `04H` search first (`BC` place 48 B, `DE` unused FCB, `HL` path) · `05H` search next · `06H` create file · `07H` create directory · `08H` delete (`DE` specific FCB, `HL` search FCB) · `09H` rename (`BC` new-name FCB) · `0AH` move (`BC` new path) · `0BH` attributes · `0CH` open file · `0DH` close · `0EH` flush buffers (`B` drive/FFH, `C` 0 = only write out, FFH = also invalidate) · **`0FH` read** (`IX` address, `DE` open FCB, `BC` byte count → `BC` read; errors `EOF`, `OV64K`) · **`10H` write** · `11H` write with zero fill · `12H`/`13H` absolute sector read/write (`IX`, `DE` sector, `H` count, `L` drive) · `14H` login vector · `15H` allocation info (`B` unit → `B`,`DE`,`HL`,`IX` = unit descriptor) · `16H` logical→physical drive · `17H` format (`B` media byte, `C` unit, `DE` 6500 B buffer) · `18H` MAPDISK · `19H` ASSIGN · `1AH` read/write system variables (`B` = 0 reads, `D` new value, `E` index → `D`, `HL`) · `1BH`/`1CH` read/set date · `1DH`/`1EH` read/set time · `1FH` ROM version. The file pointer is 32-bit; the open FCB is at `+28H..2BH`.
- **Media byte/format:** `F8H` 1 side/9 sect./80 tracks · `F9H` 2/9/80 · `FAH` 1/8/80 · `FBH` 2/8/80 · `FCH` 1/9/40 · `FDH` 2/9/40 · `FEH` 1/8/40 · `FFH` 2/8/40.
- **File attribute (directory entry `+0BH`):** b0 read-only, b1 hidden, b2 system, b3 volume name, b4 subdirectory, b5 archive. Directory entry 32 bytes: name 8 + ext. 3, attr, date/time, first cluster (`+1AH`), size (`+1CH`, 4 B).
- **DISKIO commands:** `0` reset · `1` read sectors · `2` write sectors · `3` verify · `4` format track · `5` read track · `6` read address · `8` examine drive. Parameters: `IX` transfer address, `B` drive mask (1,2,4,8), `C` side, `D` track (FFH = current), `E` sector, `H` b1..0 step rate (0 = 6 ms, 1 = 12, 2 = 20, 3 = 30), b2 precompensation, b3 double-track, **b5 FM(1)/MFM(0)**, `L` sector count. Output: `A` error bits (b0 not ready, b1 verify error, b2 data loss, b3 CRC, b4 record not found, b6 write-protected, b7 unknown command/no drive), `L` = sectors transferred; DISKIO **does not page** and preserves the IT state, **does not retry** (retry: 1× immediately, 2–3× with reset; "not ready"/"write-protected": report after a single retry). Track reading almost always reports "data loss" – it can be ignored; the nominal size of a track is 6250 (MFM)/3125 (FM), the recommended buffer 6500/3250 bytes. Sector header (6 bytes): track, side, sector, length code (0 = 128, 1 = 256, 2 = 512, 3 = 1024), CRC. [FLOPPY 5.4]
- **Error codes** (disk: `BFH..B0H`; FISH: `AFH..96H`; CLI: `95H..87H`; MOPS: `FFH, FCH, F5H..F1H, ECH, E9H, E8H, E7H, E5H`): e.g. `BCH` `.NRDY` not ready, `B9H` `.DATA`, `B8H` `.RNF` sector not found, `B7H` `.WPROT`, `B6H` `.UFORM`, `B5H` `.NDOS` (not a DOS disk), `A4H` `.DRFUL`, `A3H` `.DKFUL` disk full, `A1H` `.NOFIL`, `A0H` `.NODIR`, `9BH` `.FILEX`, `9AH` `.FILRO`, `A6H` `.OV64K`, `AAH` `.IPATH`, `A9H` `.IFNM`, `AEH` `.ICALL`, `ADH` `.ABORT`. Error subroutine (`ERV_ADDR`/`83H`): input `B` = error code, `C` = unit, `A` = 0/FFH (IGNORE can be recommended), output `A` = 0 built-in, 1 ABORT, 2 RETRY, 3 IGNORE. [VTDOS II][FLOPPY 5.3.6]

### 13.6 MDD (MOPS Disk Device) – disk from the original OS (RST 30H) side

It can be called exactly like the cassette (`D1H, 51H, D2H, 52H, D3H, 53H, D4H/54H, D5H`; the function number: 1 character, 2 block, 3 open/create, 4 close, 5 verify, 6 file pointer from the start of the file, 7 from the current position, 8 from the end, 9 define the CLI buffer, 10 execute a CLI command, 11 FISH function). **RST 30H codes** [RST]: `D6H` set the file pointer relative to the start of the file (`BCDE` = offset → `BCDE` = current pointer, `A` = error code; a call with `BCDE=0` returns the current value), `D7H` relative to the current position, `D8H` relative to the end of the file (`BCDE=0` → the file size), `D9H` define the CLI buffer (`DE` = start of the buffer, `BC` = its size; mandatory once before CLI commands), `DAH` execute a CLI command (`DE` = command line: length byte + text; `C` = I/O selection: 0 screen, 1 buffer, 2 printer; output `BC` = number of characters in the buffer, `A` = error code), `DBH` FISH function (`DE` = FPB, `C` = FISH code; output `A` = error code, `DE` unchanged, the FPB is updated). `DE` points to a drive/path/file-name string (missing extension → `.CAS`; when reading, a missing name = `START`); at a time 1 reader + 1 writer or 1 writer/reader channel; file pointer: 32-bit `BCDE`; block transfer ~20 kB/s. The FISH call: `DE` → FPB (IX, HL, DE, BC save block), `C` = FISH code. [FLOPPY 5.2]

### 13.7 The RAM map of VT-DOS and the floppy ROM (from the reverse-engineered source)

- **Floppy RAM `D000H..DFFFH`** (IY = `D080H`): `D000H..D00AH` for transient programs, `D015H..D02AH` the **system variables** (also via FISH function `1AH`: `SER_OK, FORM, BAUD, –, RATE_KEY, LOCK_KEY, DLY_KEY, DSK_ERR, ECHO, CD_PROMPT, DTFORM, BOOT_DRV, DEF_UNIT, STEP_RATE, DSK_CHK, –, VERIFY, ABB_ERR, RND_0..3`), `D02BH..D0A9H` DISKIO/unit-handler variables, directory handling (`D06FH..`), file-handling flags (`D087H..`), drive tables (`D0EEH`, `D14EH`, `D1AEH`, `D20EH` – 96 B/drive), internal transfer area `D26EH` (512 B), **3 sector buffers** (`D4FAH`, `D705H`, `D910H`; 512+11 B), clock variables (`DB1FH..DB25H`), paging and IT routines copied into RAM (`DB28H`, `DB2EH` paging routine, `DB6FH` VT-DOS IT routine), MDD area (`DC12H..DE77H`), `DFF1H` DISK_RAM_OK, **`DFF2H` DOSCART** (read from BASIC, `FFH` = no VT-DOS cartridge), `DFF4H` STOP_FLAG copy, `DFF5H` IY base, `DFF7H` FSH_PG (page 3: 0 = user RAM, ≠0 = floppy RAM), `DFF8H` ERV_ADDR, `DFFAH..DFFFH` port/P_SAVE copies. [HBFSRC RAM_terkep.txt]
- **VT-DOS (U3 RAM, from `E200H`)**: stack area `E200H` (loading of `COMMAND.COM`), record buffer `E693H` (12×128 B), `E5E1H..` load FCBs, abort subroutine `EEBFH`; video-console variables **at the end of the video memory `BE80H..BEAEH`** (current video address `BE80H`, row `BE82H`, column `BE83H`, cursor type `BE84H`, console output routine `BE88H`, keyboard variables `BE90H..BEADH`). [VTSRC valtozok.txt]
- **Structure of the floppy ROM:** 4 × 4 kB ROM pages, all in the `C000H..CFFFH` window: p0 = initialisation, MDD, unit handler, FISH functions; p1 = FISH helper functions, error handlers, texts; p2 = FISH functions, **DISKIO**, main IT routine; p3 = **BASIC CLI**. Calls between pages go **through the paging routine in RAM** (`DB2EH`): after `CALL 0DB2EH` come 2 bytes, the "linear" address of the called routine (e.g. `DW 0EEC0H` = `0CEC0H` of the 2nd ROM page). The MOPS header: `C000H 'MOPS'`, length of the names (4), `'DISK'`, address of the VT-DOS IT routine (`0DB6FH`), initialisation routine, number of functions (`0CH`), IT, character, block I/O, open, close, verify, file pointer ×3, CLI buffer, CLI command, FISH. Entry points inside the ROM: `C02EH` FISH, `C031H` DISKIO. The VT-DOS cartridge: `'MOPS'`, then `LD A,30H / OUT (2),A` (U0,U1,U2,CART), checks the `'VT-DOS  '` label in the card's RAM, copies itself into U3 (`38H` paging, `LDIR`), and uses its own **IM 2** interrupt table (`DE00H`, 256×`DDH`). [HBFSRC hbf_p0.asm][VTSRC vtdos12.asm] (The source has `bug` and `(?)` marks on the uncertain parts.)

### 13.8 UPM (CP/M 2.2) – essentials

- `0000H` JMP (reload), `0003H` I/O byte, `0004H` USER (upper 4 bits) + drive (lower 4 bits), `0005H` JMP to the built-in functions (**`CALL 5`**, `C` = function number, `DE`/`E` = parameter, result `A`/`HL`), `005CH` FCB1, `006CH` FCB2, `0080H` command line/DTA, TPA from `0100H`; at `0006H` the address of UDOS is the upper limit of the TPA. Memory from the top: UIOS (from `E800H`), UDOS (`E000H`), CCP (`D800H`), TPA. [UPM 3]
- **UIOS jump table** (CP/M BIOS-like): BOOT, WBOOT, CONST, CONIN, CONOUT, LIST, PUNCH, READER, HOME, SELDSK, SETTRK, SETSEC, SETDMA, READ, WRITE, LISTST, SECTRAN (every +3), `+45H` user MON jump, `+48H` HVIDEO (extended console functions). Error flags: `WBFL` (`0EE56H`), `WBUNIT` (`0EE57H`), `ERFLAG` (`0EE59H`: 1 CRC, 2 write fault, 3 seek, 5 record not found, 6 lost data, 7 write-protected, 8 not ready, 10 no card), `HPUF` (`0EE5AH`).
- **UPM console** (a modification of the TVC console; 24×64): control codes: `04H` right, `05H` up, `07H` DC, `08H` DEL, `09H` TAB (columns 1, 9, 17…), `0AH` LF, `0BH` CEL, `0CH` HOME, `0DH` CR, `0EH` IL, `10H` cursor addressing (+20H row, +20H column), `11H` blink, `12H` no blink, `13H` left, `16H` INS, `18H` down, `19H` DL, `1FH` CLEAR.
- **Extended video function** (`CALL 5` `C = 240`; the caller's stack may only be between `4000H..7FFFH` or `0C000H..0D7FFH`): sub-functions 0 screen attributes (SL_STYLE, SL_MODE, SINK, SV_FLAG, SBORDER, SPAPER, COLOUR), 1 character, 2 string, 3 BTEXT-like positioning, 4 video mode, 5 CLS, 6 absolute position, 7 relative (`DE` = Y, `IX` = X), 8 beam on, 9 off, 10 FILL, 11 address of the extension character generator (codes 160..255), 12 palette, 13 beam attributes, 14 console timings, 15 address of the fixed character generator (32..159). (The register of the sub-function number appears as "I"/"1" in the OCR text – probably `L`, not unambiguous.) [UPM 4]

---

## 14. Contradictions and errors in the sources (summary)

| # | Topic | Discrepancy | Authoritative |
|---|---|---|---|
| 1 | **BABS/BREL parameters** | [PG]: `DE` = X, `BC` = Y; [OS], [GK], ROM: `BC` = X, `DE` = Y; [UPM] BREL: `DE` = Y, `IX` = X | **`BC` = X, `DE` = Y** (RST 30H) |
| 2 | Register of the DEFC character code | [OS] text: `D`; [OS] appendix, [PG]: `C` | **`C`** |
| 3 | Port 05H b4 | [PG] port table "sound disable (1)"; [GK] 2.4 "port 03 b4" | **05H b4 = 1: sound on** |
| 4 | Bits of the amplitude | [ROM-L]: b0..b2; the others: **b5..b2** | **b5..b2** |
| 5 | Bit of the STROBE | [ROM-L]: 06H b6 | **06H b7** |
| 6 | Decimal address of `BAUD`/`FORMAT`/`SER_OK` | [PG]: 2821/2822/2829 | `0B69H` = **2921**, `0B6AH` = **2922**, `0B71H` = **2929** |
| 7 | Sound frequency division | [MUSZ]: "fixed divide by 16"; [OS]/[ROM-L]: "divide by 8" | the formula is the same: `195312.5/(4096−P)` |
| 8 | L_MODE codes | [UPM]: 1 = AND, 2 = OR | **1 = OR, 2 = AND** (OS/PG/BSEG) |
| 9 | Bits of LOCK_KEY | [BSEG]: b1, b2, b8 | [OS]: **b0 CAPS, b1 SHIFT, b3 ALT** |
| 10 | Code range of definable characters | [PG]: 128–233 | **128–223 (`80H..DFH`)** |
| 11 | Size of the ASCII screen | [OS]: 25×64 = 1600 (`0100..073F`); [ROM-L]: 24×64 = 1536 + free 0700..073F | the 25th row is not used |
| 12 | Free RAM on a 64k machine | [MUSZ]: about 41 kB; [GRAF]: 42 155 (v2.2) / 42 255 | the value printed at start-up |
| 13 | Unit of the screen start address | [PG]: "+1 → 4 pixel rows" vs. examples (256 → row 16) | **+64 = 4 TV lines** (examples) |
| 14 | The `6659` `USR` header | [GRAF]: 5 zeros (text) vs. `DB 0,0,0,0` | 6639+15+5 = 6659 |
| 15 | L_STYLE type count | 14 ([PG],[BSEG]) vs. 16 ([UPM]) / 0..16 ([OS] appx.) | the values of BASIC `SET STYLE` |
| 16 | Some signals of the keyboard matrix | differ by OCR/publication (row 0 b5, row 1 b5, row 5 b3, etc.) | rows 8 and 9 (joystick) are unambiguous; otherwise use the BASIC key codes |
| 17 | ROM IT address (`C412H`), ROM addresses of the RSTs | "not guaranteed address" | use the RAM entries `0038H`/`0030H` |
| 18 | Floppy-ROM and VT-DOS source | `info.txt`: in case of a discrepancy the statements in the code are the real ones; some comments carry `?`/`bug` | the code |

---

## 15. Appendices

### A. Key codes (KBD_CHIN / editor; hexadecimal) [OS Appx. 14]

| Key | Base | SHIFT | CTRL | ALT |
|---|---|---|---|---|
| A..Z | `61..7A` (lower case) | `41..5A` | `01..1A` | `B1..CA` |
| 0 / 1 / 2 / 3 / 4 | 30 / 31 / 32 / 33 / 34 | 26 / 27 / 22 / 2B / 21 | 89 / 99 / 8A / 9A / 8B | A0 / A1 / A2 / A3 / A4 |
| 5 / 6 / 7 / 8 / 9 | 35 / 36 / 37 / 38 / 39 | 25 / 2F / 3D / 28 / 29 | 9B / 8C / 9C / 8D / 9D | A5 / A6 / A7 / A8 / A9 |
| `@` | 40 | 60 | 00 | B0 |
| `*` | 2A | 23 | 8E | AA |
| `^` | 5E | 7E | 1E | CE |
| `;` | 3B | 24 | 3B | AB |
| `<` | 3C | 3E | 3C | AC |
| `>`/`\` | 5C | 7C | 1C | CC |
| `[` / `]` | 5B / 5D | 7B / 7D | 1B / 1D | CB / CD |
| `,` / `.` / `-` | 2C / 2E / 2D | 3F / 3A / 5F | 2C / 2E / 1F | AF / AE / AD |
| Á É Í Ó Ö Ő Ú Ü Ű | 90..98 (á é í ó ö ő ú ü ű) | 80..88 | CF D9 DA DB DC DD DE DF 98 | D0..D8 |
| ESC | 1B | 1B | 1B | 1B |
| RETURN | 0D | 0D | 0D | 0D |
| DEL | 08 | 07 | 08 | 08 |
| INS | 16 | 16 | 16 | 16 |
| SPACE | 20 | 20 | 20 | 20 |
| built-in joystick | – | UP 05, DOWN 18, RIGHT 04, LEFT 13 | | |

Joystick codes: front (right) connector UP `05`, DOWN `18`, RIGHT `04`, LEFT `13`, FIRE `06`, ACC `01`; rear (left) UP `E5`, DOWN `F8`, RIGHT `E4`, LEFT `F3`, FIRE `E6`, ACC `E1`. The codes: `90H..98H` accented lower-case letters (upper case `80H..88H`), `0A0H..0DFH` the freely definable characters; characters with codes `0E0H..0FFH` can be printed but cannot be generated from the keyboard (UPM).

### B. Control codes of the VT-DOS console (VT-52 compatible) [VTDOS 4.5.1]

`CTRL-G` 07H beep; `08H` cursor left; `09H` TAB (8 columns); `0AH` LF; `0BH` HOME; `0CH` CLS+HOME; `0DH` CR; `19H` erase to the end of the line; `1EH` up; `1FH` down; `7FH` delete character. ESC sequences: `ESC A/B/C/D` cursor movement, `ESC E`/`ESC j` CLS+HOME, `ESC H` HOME, `ESC I` reverse scroll, `ESC J` erase to the end of the screen, `ESC K` to the end of the line, `ESC L` insert line, `ESC M` delete line, **`ESC Y n m`** positioning (`n` row, `m` column, both +20H, top left = 20H,20H), `ESC d n m`/`ESC u n m` scroll rows down/up, `ESC i n` inverse (n≠0), `ESC l` delete line, `ESC x 4`/`y 4` rectangle/underline cursor, `ESC x 5`/`y 5` cursor off/on. The VT-DOS keyboard handler returns codes `0E0H..0FFH` for the joystick/INS (e.g. CTRL+right `E0H`, fire `E8H`, fast `E9H`, `INS` `ECH`).

### C. Quick card (the most important items)

| What | How |
|---|---|
| VRAM on | `LD A,$50 : LD ($03),A : OUT ($02),A` |
| VRAM off / default state | `LD A,$70 : LD ($03),A : OUT ($02),A` |
| full 64k RAM | `$B0` (U0,U1,U2,U3) |
| video address | `$8000 + y*64 + x_byte` (y 0..239) |
| mode G2/G4/G16 | `($0B13)` b1,b0 = 0 / 1 / 2, `OUT ($06)` (or `RST 30H:DB 04H`, C = 0/1/2) |
| palette | `OUT ($60..$63)`; code: `(I<<6)\|(G<<4)\|(R<<2)\|B` |
| border colour | `($0B4F)` = `(I<<7)\|(G<<5)\|(R<<3)\|(B<<1)` |
| frame sync | `HALT` (sound IT disabled: `05H` b5 = 0) |
| raster-IT position | CRTC R14/R15 (= `CharLine*64 + X`, X≠0), R10 = R11 = TV line |
| vertical scroll | CRTC R12/R13 (+64 = 4 TV lines) |
| joystick 1 | `($0B59)`: UP 02, DOWN 04, FIRE 08, ACC 10, RIGHT 20, LEFT 40, INS 01 (1 = active) |
| sound | `OUT ($04)` PITCH low; `($0B12)`: b4 = 1, b3..0 = PITCH high; `($0B13)` b5..b2 = volume |
| time | `($0B1D)` 16-bit 20 ms counter |
| OS call | `RST 30H : DB code` (stack on page 0/1!) |
| exit to BASIC | page `70H`, `RET` (IX, IY, HL', B' untouched) |

### D. What the sources do NOT document (so do not assume)

- Exact cycle times for VRAM access (only that there is a 1–4 half-clock stretch).
- The operation of hardware horizontal scroll (according to [GE] it is not implemented yet).
- Pixel-level (sub-byte offset) sprite drawing: the sources discuss only byte-exact positioning.
- The in-game version of digital sound realised with the sound IT ("in another document later").
- The exact bit patterns of the L_STYLE line patterns (the drawings are blurred in the source).
- The addresses of the ROM routines (explicitly "not guaranteed"); the Ludányi/Kaszanyiczki ROM listings describe them in detail, but the addresses are version-dependent.

---
*This document was prepared from the sources of the `tvcdoc` repository; BASIC programming is in a separate document.*
