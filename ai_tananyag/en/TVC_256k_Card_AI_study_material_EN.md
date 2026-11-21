# TVC256k++ expansion card – use and programming (assembly + TRSE)
## AI study material: sprites, overlay graphics, 256 kB + 8 MB memory, USB/flash/PSRAM/DSK file handling, vSID sound, card registers and native functions

> **Purpose.** This document is meant to let an AI (or a programmer) **use and program the TVC256k++ card correctly** on the Videoton TV-Computer (TVC). The emphasis is on **machine-code (Z80 assembly)** use; where the sources show it, the **TRSE Pascal** (`TVC256K.tru`) equivalent is given as well.
> **Principle.** Every statement comes from the sources listed below. **Nothing is invented.** Where something is uncertain, ambiguous or the sources contradict each other, a `⚠` marker is shown; contradictions are not resolved by guessing but collected in chapter 15. Where something is not documented, this is stated explicitly.
> **Language.** This is an English translation of the Hungarian study material `TVC_256k_kartya_AI_tananyag.md` (same structure, same numbering). Register names (`REG_*`), function names and codes keep their original form. Hexadecimal numbers: `$80` (the source's notation).
> **Style.** For the base TVC (Z80, paged memory, ports, RST 30H system calls) see the sibling study material: `TVC_Assembly_Programozas_AI_tananyag.md` (English: `en/TVC_Assembly_Programming_AI_study_material_EN.md`); for the TRSE side: `TVC_TRSE_Pascal_AI_tananyag.md` (chapter 6.6: `TVC256K.tru`).


**Contents**

- 0. Source key and notation
- 1. Overview
- 2. Terminology ([PDF] "Fogalmak")
- 3. Introduction – what the MCU does ([PDF] "Bevezető")
- 4. Memory ([PDF] "Memória")
- 5. Graphics ([PDF] "Grafika")
- 6. File handling ([PDF] "File kezelés")
- 7. Programming – IO ports ([PDF] "Programozás", "IO PORTOK", "Portok szerepe")
- 8. Registers ([PDF] "REGISZTEREK II.")
- 9. TVC OS system function calls – RST $30 extensions ([PDF] "TVC OS rendszer fgv hívások")
- 10. The `REG_FUNCTION_EXECUTE` function calls ([PDF])
- 11. IO operations for emulator makers – the `REG_USB_MSC_CMD` ($D6) ([PDF] "IO Műveletek emulátor készítőknek")
- 12. TRSE: the API of the `TVC256K.tru` unit ([HTML]; compact summary)
- 13. Collection of example code
- 14. Quick reference card
- 15. What the source does not document / contradictions

---

## 0. Source key and notation

| Tag | Source (file in the repo) | Note |
|---|---|---|
| **[PDF]** | `TVC256k-kártya-20261101.pdf` – Sándor Vass: "A TVC256k++ kártya használata, programozása" (Use and programming of the TVC256k++ card), 73 pages, dated 2026.10.17 on the cover; 2026.11.01 according to the file name; the text describes the **v0.25 (or later) firmware** | **main source**, Hungarian; the chapters follow its order |
| **[HTML]** | `TVC256K_Help.html` – generated API reference of the TRSE unit `TVC256K.tru` (171 procedures/functions). Title: "TVC256K TRSE Unit Dokumentáció & Kézikönyv (v0.24)", header: "Hivatalos Firmware v0.25 (2026.11.01)" | source of chapter 12 |
| **[TRU]** | `TRSE/TVC256K.tru` – the unit source (header: "Version: 2026.09.03 (Firmware v0.22 support)") | used **only** for cross-checking / pointing out contradictions, and quoted where the [HTML] has no description; such passages are tagged `[TRU]` |
| **[ASM]** | `ai_tananyag/TVC_Assembly_Programozas_AI_tananyag.md` | the base-TVC assembly study material (style, system calls) |
| **[TRSE]** | `ai_tananyag/TVC_TRSE_Pascal_AI_tananyag.md` | chapter 6.6: short description of `TVC256K.tru` |
| **[RST]** | `TVC_RST$30_kódok.pdf` | base-TVC RST 30H code list – used only for the collision observation in chapter 15 |

**Notation in the text**
- `⚠` = uncertain, ambiguous or contradictory (details: chapter 15).
- "fn" = function (the [PDF] abbreviates it "fgv"). "Fast RAM" = fastRAM = the MCU's internal 256 kB RAM; "slow RAM" = slowRAM = PSRAM (8 MB).
- In the [PDF] the number in parentheses after a parameter is its **length in bytes**, e.g. `destination (3)`; numbers are **little-endian** (the first byte is the least significant).
- `IRGB` / `irgb` is the TVC colour coding (bit3 = Intensity, bit2 = Red, bit1 = Green, bit0 = Blue): 0 black, 1 dark blue, 2 dark green, etc. In places the [PDF] writes `IRBG` (⚠ typo, see chapter 15).

---

## 1. Overview

### 1.1 What is the TVC256k++ card?

The card is meant to significantly extend the capabilities of the Videoton TV Computer 8-bit personal computer ([PDF] "Áttekintés" – Overview):

- **16 sprites**
- **256×240 pixel text and graphics screen** (an overlay above the TVC picture)
- **256 kB + 8 MB memory expansion**
  - the 32 kB RAM expansion is not needed, and should not even be used alongside it!
- **USB pendrive and mouse handling**
- **DSK image file handling**
- **15 MB flash area used as a ROM drive**
- **Limited SID sound chip emulation** (vSID)

The [PDF] describes the use of a card with **firmware version v0.25 (or later)**.

### 1.2 Getting started (use without programming)

- If you only want to use the card: **plug it into the TVC's upper, rightmost expansion port**, then switch the machine on. A pendrive is not even needed, because then the card uses the **built-in flash drive**.
- You type `LOAD`, use the loaded `LAUNCHER.CAS` program to select the `.CAS` file to start, press RETURN and – if the selected program is not auto-start – run it with `RUN`.
- If you like typing: use the `EXT` command extension to select the right directory on the flash drive and load the chosen game from there. From the BASIC prompt, start the `EXT` CLI:

```
EXT 0
CD GAMES
X
LOAD “fuss!”
```

- With the `EXT 0` command extension you can also list the selected drive, or even change drive. The `HELP` command prints the options; it is worth using the `EXT` command extension in `graphics 2` mode, because only then does the `HELP` text fit on the screen (the traditional `CTRL-P` works).
- The `EXT` command must **always be parameterised with the number of the expansion slot used**: which slot you are in counting from right to left, **starting from 0**.

### 1.3 Important notes ([PDF] "Fontos tudnivalók")

a) The card may be plugged into / removed from the TVC **only when the TVC is switched off**. The pendrive can be pulled out while running, but carefully, because the edge connector is sensitive.
b) The card **does not handle** the situation when another IO card also wants to use the **EXTC** and **EC0-3** lines in the upper expansion. That is: do **not put another TVC256k++ or a 2dfx card** next to the TVC256k++ card, because the TVC256k++ card will be destroyed.
c) The card is **also a memory expander**. It cannot be used together with another RAM expansion module, because they may be destroyed.
d) The `EXT n` command opens a CLI. The `n` parameter is always the number of the slot into which the card was inserted (right to left, 0-3). The `HELP` command gives a textual description of the card's use – **in English**.
e) The card needs the **/HSYNC, /VSYNC, BORDER and 6M25** signals brought out on the upper expansion connector. If the BORDER or the 6M25 signal is missing, the TVC most probably does not work either. On the author's 64k+ machine the /HSYNC and /VSYNC signals were faulty (he cured it by replacing the ICs C11 and J22). He uses his machine on a composite cable, no problems. The author's opinion: if a TVC gives no picture on an RGB monitor (where the /VSYNC and /HSYNC signals are needed), the TVC256k++ card will probably not be operational either.

### 1.4 Firmware update ([PDF])

1. Take the card out of the TVC.
2. Connect it to your PC through the **USB-C** (small, rounded) socket on the card. The cable has to go into some USB socket of the PC.
3. Press the **BOOT** and **RST** buttons on the card at the same time (if the cable is at the top, the buttons are at the bottom: the leftmost and the middle button).
4. Release the **RST (middle)** button – but only that one!
5. Then release the **BOOT (outer)** button too.

A new portable drive then appears on the PC. Copy the firmware file with the **`.uf2`** extension onto it with your favourite file manager. The drive disappears from the PC shortly, the firmware update is done. The new firmware version can be checked from the TVC, in the EXT CLI, with the **`ver`** command (from a program: `REG_FW_VERSION_MAJOR` $C3 / `REG_FW_VERSION_MINOR` $C4).

---

## 2. Terminology ([PDF] "Fogalmak")

| Term | Meaning |
|---|---|
| **RAM and ROM** | Both mean memory; RAM can be changed, ROM cannot (and keeps its contents after power-off). |
| **Pages P0..P3** | The Z80 addresses 64 kB at a time. The TVC engineers divided the 64 kB into 4 ranges of 16 kB, **pages**; in order **P0, P1, P2, P3**. In 32k machines only the first two pages are available. |
| **U0..U3** | In the TVC literature the 64 kB RAM is also divided into 4 parts: **U0, U1, U2, U3**. |
| **/P2 and /P3 signal** | The /P2 and /P3 signals (active low) are brought out to the TVC's upper expansion. According to the [PDF] the TVC engineers made "a tiny semantic error" here: these should have been named **/U2 and /U3**, because they tell the inserted IO card that **the TVC's RAM area is being addressed** on that page. E.g. /P2 is not active if the TVC has paged the videoRAM into the $8000 area and the CPU addresses the byte at $8000. |
| **Sprite** | A graphic object shown on the screen whose position and appearance are independent of the background, the characters and the other sprites. In its factory state the TVC cannot display sprites. |
| **MCU** | Micro Controller Unit. The heart of the card is an **RP2350B** microcontroller (2 ARM cores, RAM, peripherals: DMA, PIO, timer, GPIO, flash). The program running on it is the **firmware**. |
| **Internal RAM / system RAM** | The TVC's own RAM. |
| **Fast RAM** (fastRAM) | The internal RAM of the card's MCU. The area paged in from here can be swapped quickly; when paged in, the Z80 reaches it directly. |
| **Slow RAM / PSRAM / slowRAM** | Pseudo Static RAM outside the MCU: much slower to access, in return much bigger. |

---

## 3. Introduction – what the MCU does ([PDF] "Bevezető")

The brain of the card is the RP2350B. Its tasks:

### 3.1 Bus handling of the Z80 CPU

a) **Memory access.** When the Z80 starts a memory access, the TVC – depending on the current settings – can signal to the IO card whether a RAM access is currently taking place on the P2 or P3 pages. The card senses this and – again depending on its settings – offers memory area from its own internal RAM to the TVC.

b) **Card ROM.** When the TVC reads the card's ROM (at system start-up or when handling system functions), the card offers its dedicated memory area; the TVC can read it and execute instructions from it – as if there were a ROM chip on the card. **The last 2 kB of the IO ROM area is actually RAM**, which the card uses for its own system variables; **user programs should not use this area**.

c) **IN/OUT.** When the Z80 executes an IN/OUT instruction in the port range belonging to the card's slot, the card "intercepts" and interprets these: this is how the card's internal registers can be changed. Interesting fact: the card senses **writes to port $00 (border colour)** and sets the colour of its own **8-pixel-wide (extended, for scrolling) border** to this colour.

d) **RESET.** The TVC has two kinds of reset:
- **warm reset**: pressing the reset button on the bottom of the machine once; the machine does not restart completely, only the key system variables are reinitialised and we get an empty screen with the OK prompt;
- **cold reset**: at power-on, or if the reset button is pressed twice in quick succession.

In both cases the button pulls down the Z80's reset pin – and thereby the wire in the connector port as well. The card watches this line but has to decide on its own whether a cold or a warm reset is taking place. In certain cases a warm reset cannot be performed, so the TVC OS automatically performs a cold reset on a single button press – **the card does not sense this at all**. A double reset press it does sense, but it only looks at a timer of its own ("not scientific", sometimes it errs – then the double button press has to be repeated): if the reset button is pressed **twice within 1 second**, the MCU performs a **full reset cycle**.

If the button is pressed only once within 1 second, the card performs a **warm reset** and only:
- **resets the active videoMode to 0** (no graphic elements on the screen);
- **hides the sprites**;
- **resets the screen height to 240**;
- **resets the screen offset (scroll) to its default and switches the extended borders off**;
- **silences the sound** (**writes 0 into vSID register #24**).

> **Attention!** It does not close files, does not change paging, does not clear the contents of fast and slow RAM. **But beware! The TVC uses U2 at every reset, so the memory contents there may change because of the TVC ROM!**

### 3.2 Drawing the graphics overlay

**In every case (regardless of the TVC's resolution) the card draws a 256×240 image above the TVC's screen.** Sprites, characters and bitmap graphics appear on this overlay image. The MCU synchronises using the brought-out **6.25 MHz clock, the BORDER and the /HSYNC** signals.

a) If we have **reduced the screen height** in the CRTC registers, the card's height of 240 must also be reduced with the **`REG_SCREEN_MAXY`** ($A9) register.
b) If we reduce the screen **width** with the CRTC registers, **the card will not work correctly**: the card expects at least 256 displayable dots on the screen (in its own resolution).

### 3.3 Handling USB devices

The card is a limited **USB Host** controller. It can handle **a single USB device** (**no USB hub support**), which can be a **pendrive** (FAT16/32, exFAT file systems, long file names) or a **USB mouse**. It can handle low- and high-speed USB devices (USB 1.1). **USB gamepads are not supported natively** (the ones the author tried declared themselves joysticks, and 3 gamepads reported their buttons/DPAD in 3 different ways; he did not go in that direction). Avoid devices with high current consumption (e.g. charging a phone): it may load the TVC power supply and motherboard.

### 3.4 Flash file system

Of the module's **16 MB flash**, **~1 MB** is reserved for the card's own data (firmware). On the remaining **15 MB** there is a **Flash file system**. The TVC can read files from it and load programs. **Writing / changing files is not possible from the TVC** (from an external PC it is).

### 3.5 Sound generation (vSID)

The card **emulates a SID sound chip in a limited way**: 3 voices, per-voice ADSR envelope, 4 waveforms, ring modulation, sync and the test bits are implemented as well. The emulation is called **vSID** (virtual SID). The vSID runs at **985337 Hz** (compared with the 985248 Hz of the PAL C64 that is about 0.01 % difference, so the frequency values used on the C64 can safely be used). The sound is produced by a **1.3125 MHz PWM signal** at **16-bit resolution (2 × 8-bit PWM outputs)**. The MCU computes the individual SID samples at **41 kHz**. Since it is not an analogue signal, sound deviations compared with the real SID may occur because of quantisation. **The vSID does not aim at perfect SID emulation; SID filtering is not implemented.**

---

## 4. Memory ([PDF] "Memória")

The TVC256k++ is also a memory expansion module for the TVC: it can share **4 main memory areas** with the TVC.

| # | Area | Size | Paging | Note |
|---|---|---|---|---|
| 1 | **Fast RAM** (fastRAM) | **256 kB** | in 16 kB units, **16 pages** (0..15); paging takes effect **immediately** when the command is issued | the MCU's internal RAM |
| 2 | **IO ROM** (the card's ROM) | **12 kB** | only **6 kB** of the 12 kB is paged in at a time (+2 kB RAM that is not paged: 6+2 = **8 kB IO ROM area**) | not really interesting for user programs; see `REG_MEMORY_ROM_PAGE` $B7 |
| 3 | **Slow RAM** (PSRAM) | **8 MB** | in 16 kB units, **512 pages**; the paging register is stored in **two bytes**; paging happens **delayed**, depending on the card's load | external PSRAM IC; volatile; not accessible in parallel, much slower than the Z80 would need → the designated 16 kB must be copied into the MCU's internal memory before use |
| 4 | **Flash ROM** | **15 MB** | – | the "remainder" ROM besides the microcontroller firmware; a file system that is read-only for the TVC: this is the **flash drive** |

PSRAM has a special use: the contents of a directory (files) can be copied here from a pendrive, and from then on the TVC's file operations see these files; the USB port gets freed (e.g. for mouse handling). See 6.3.

The TVC sees the above memory areas **only if port $02 is set up properly too**: for RAM accesses **U2 and/or U3 on the appropriate page**, and for the IO ROM **EXT on page 3**, and the appropriate card must be coupled in on **port $03**.

### 4.1 U2 and U3 areas

- External **fast** and **slow** RAM can be paged into the place of the **U2 ($8000-$BFFF)** and **U3 ($C000-$FFFF)** RAM areas.
- **After power-on**, fast RAM pages **4 and 5** are available in the U2 and U3 areas (`REG_MEMORY_P2` = 4, `REG_MEMORY_P3` = 5 – the TVC already initialises it, puts the stack there, etc.). It follows that **32 kB machines look like 64k machines right after power-on**.
- Memory expansion can be **switched off**: write **255 ($FF)** into the appropriate register (`REG_MEMORY_P2` / `REG_MEMORY_P3`), and then the **TVC's own RAM** is seen (if it has any).
- **With BASIC the page change is not trivial**, because the BASIC stack is at the end of the available memory; if it is paged out, the BASIC program may be corrupted. What to do: move the BASIC area back to the end at $7FFF (**`POKE 2842, 128`**) and issue a **`NEW`** command. Then BASIC does not use the P2 page, and from then on we can page it in and out as we like.
- The role of the **first 4 pages of fast memory (the first 4 pages of the MCU)** is **special**: for displaying graphic objects the card **takes its data from there** (bitmap, font, sprite images, screen characters, colours). At power-on the "Santa Claus hat" (mikulássapka), the snowy landscape picture and the C16/plus4 font set extended with Hungarian accented characters are copied there. (See also: the source of graphic elements is the first 128 kB of fast RAM, 5.1.)

### 4.2 Paging in PSRAM (slow RAM)

- **Selecting** a PSRAM (slow RAM) page **starts the paging-in process**. If another slow-RAM page was paged in before, it **must first be copied back into the PSRAM**, and only then is the selected one copied into the MCU's internal RAM.
- For this purpose one page each of the MCU's internal RAM is reserved: **pages 16 and 17** (for U2 and U3, respectively). These **cannot be selected by hand**, but if PSRAM is copied in, reading the current U2 or U3 page register (`REG_MEMORY_P2` / `REG_MEMORY_P3`) gives **16 or 17 (i.e. $10 / $11)**, depending on which area the PSRAM was paged into.
- If PSRAM is paged into U2 and then we want to page memory in there from **fast RAM**, **no copying takes place**, the paging is immediate.
- If we want to page the **same PSRAM page** back into the same place, there is no copying either, but **it takes time until the appropriate register values settle: even then the paging is NOT immediate**. (That is why the author calls it "slow".)
- The completion of paging can be watched by reading back `REG_MEMORY_MAP_8M_Px_LOW` (see 8.4).

---

## 5. Graphics ([PDF] "Grafika")

The TVC256k++ card was created for displaying **sprites** (fixed graphic blocks independent of the background graphics), but it can also display other graphic elements above the picture generated by the TVC: **the TVC256k++ graphics are in every case visible above the TVC picture.**

### 5.1 The screen

- The generated image is **256×240** in size. The **height can be changed**: if we make it smaller, the card computes and draws only the number of lines corresponding to the setting. This matters when a narrower screen height is set in the CRTC (e.g. the playfield is narrower); the card must follow this CRTC setting too (`REG_SCREEN_MAXY` $A9).
- The **width of the overlay screen cannot be changed, it is a fixed 256 pixels**. If the CRTC setting differs from this, the screen drawn by the card will fall apart.
- The card takes the graphic elements from the **first 128 kB of fast RAM ($00000 – $1FFFF)** (mostly, but there are exceptions: see 5.6).

### 5.2 Video modes (4 graphics modes) – `REG_SCREEN_VIDEOMODE` $A0

| Mode | Name | Description |
|---|---|---|
| **0** | no graphics | The card then displays only the sprites – if they are enabled. |
| **1** | **2-colour character screen** (1 colour + 1 transparent) | The card takes character images from a two-colour font set, the codes of the characters to draw from the **screen RAM** area, and the colours of the characters from the **screenColorRAM** area. |
| **2** | **16-colour character screen** (15 colours + 1 transparent) | A character screen is displayed in the same way (screen RAM), but the font definition allows more complex character images. |
| **3** | **16-colour bitmap screen** (256×240, 4 bits/pixel) | A 256×240 pixel image from the designated memory area. |

**2-colour character mode (mode 1)**
- A character is **8×8 pixels**, its image is defined by **8 bytes**. The **MSBit is displayed on the left side** of the character image, the LSBit on its right side (as on the C= machines).
- After power-on the font definition starts at address **$001000**.
- The displayed character is selected from the **screen RAM**: a **32×30 byte** area (32 bytes per row), starting at address **$00400** after power-on.
- The colour of the character comes from the **screencolor RAM**: its size and layout are the same as those of the screen RAM; the **lower 4 bits of each byte** designate a colour in **IRGB** order (0 black, 1 dark blue, 2 dark green, etc.).
- **256 different characters** can be displayed, so the font definition is 256×8 = **2 kB**; the screen RAM and the screencolor RAM each need 32×30 = **960 bytes**.

**16-colour character mode (mode 2)**
- A character is again 8×8 pixels, but **the colour of all 64 pixels is contained in the font definition**. One row (8 pixels) of its image is defined by **4 adjacent bytes**: `IRGBIRGB IRGBIRGB IRGBIRGB IRGBIRGB`. **The transparent pixel is given by the 0b1000 IRGB colour (i.e. colour 8).**
- 4 bytes/row × 8 rows × 256 characters = the size of the 16-colour font is **4×8×256 = 8 kB**.

**16-colour bitmap mode (mode 3)**
- One pixel is defined by an **IRGB bit-quad** (the [PDF] writes "IRBG" here, ⚠), so a row is **128 bytes**; the bitmap occupies **32 kB** in memory.
- The bitmap area after power-on is set to address **$08000**, the snowy landscape is copied there. **The transparent pixel is the 0b1000 (8) colour.**
- Row/pixel structure according to the [PDF]: one byte holds two neighbouring pixels (Clear_bitmap_screen fills with $88: "sets two adjacent pixels to transparent"). Whether the **upper or lower nibble** is the left-hand pixel is **not stated** explicitly in the [PDF] ⚠.

**Default memory layout (at start-up, fast RAM)**

| Element | Default address | Register (default) |
|---|---|---|
| font (2-colour: 2 kB) | $001000 | `REG_SCREEN_FONT_BASE_ADDR` $A3 = 2 |
| screen RAM (32×30) | $000400 | `REG_SCREEN_SCREEN_BASE_ADDR` $A1 = 1 |
| screen color RAM | $000800 | `REG_SCREEN_SCREEN_COLOR_BASE_ADDR` $A2 = 2 |
| bitmap (32 kB) | $008000 | `REG_SCREEN_BITMAP_BASE_ADDR` $A4 = 1 |
| start of sprite phases | $000000 | `REG_SPRITE_BASE_ADDR` $9E = 0 |

At start-up in memory: the winter demo picture in the bitmap area (according to the author, he had it generated by AI), the sprites of the Santa hat and of the "VIDEOTON" letters, and the Hungarianised C=/plus4 character set.

### 5.3 Scroll

- The screen graphics can be shifted by **0–7 pixels horizontally and/or vertically** (`REG_SCREEN_SCROLL_X` $A5, `REG_SCREEN_SCROLL_Y` $A6).
- Since scrolling means bringing in new characters, the upper-lower or side edges of the screen can be covered with an **extended border 8–8 pixels wide** (bit 7).
- The colour of the extended border is by default the **border colour written to port $00**, but it can be changed by writing `REG_SCREEN_BORDER_COLOR` ($A7).
- The position of the sprites is not changed by scrolling.

### 5.4 Sprites

- The card allows displaying **16 sprites in a row**. A sprite is always **24×21 pixels** in size. **Pixel doubling is not possible.**
- A sprite can be **2-colour** (the colour is determined by the sprite's colour register: `REG_SPRITE_COLOR`) or **16-colour** (the pixel colours are determined by the sprite definition, IRGB nibbles). **The transparent pixel is again the "colour" 0b1000 (8).**
- **Position.** Sprite positions start at the **(0;0)** point: this is in the top left corner, under the border. If a sprite is positioned here, nothing of it is visible. The point **(24;21)** is the top left corner of the visible (non-border) screen; a sprite positioned there is fully visible – provided the extended border for scrolling is not switched on. The bottom right corner of the screen – at default settings – is **(279;260)**: at this position just the top left pixel of the sprite is still visible. At position **(280;261)** the sprite is entirely under the screen border. The X and Y coordinates of sprites do not fit into 8 bits, so they are stored in **16 bits** (a large value can be set, but is pointless).
- **Foreground/background.** A sprite is drawn either in front of the graphic elements or behind them. If it is behind the graphics, the sprite can be visible only **"under" the transparent pixels** of the graphics. If it is in front, the non-transparent pixels of the sprite hide the graphics behind it.
- **Sprites among themselves.** The **sprite with the higher number appears in front**, it hides the pixels of the lower-numbered sprite – but only if their placement relative to the graphics is the same (foreground/background). A sprite displayed in front of the graphics will hide every sprite displayed behind the graphics.
- **Drawing order within a row** (the MCU computes the pixels in this order):
  1. it fills the row to draw with empty (transparent) pixels;
  2. it draws on it the pixels of those sprites that are visible in this row and have **foreground flag 0**;
  3. it copies on it the points of the **graphic elements** visible on the screen in that row (if any);
  4. finally the pixels of those sprites that are visible and have **foreground flag 1**.
- **Shape (phase).** The shape of the displayed sprite is determined by the sprite's **phase register**. In 2-colour mode the 24×21 pixels are defined by an area of **3×21 bytes (63 bytes)**, in 16-colour mode by an area of **12×21 bytes (252 bytes)**; the phases follow each other in memory **every 64 bytes in 2-colour mode and every 256 bytes in 16-colour mode** (as the video render engine expects), starting from the sprite address designated by `REG_SPRITE_BASE_ADDR`. At power-on the start of the sprite area is **$00000**.
  - Example from the [PDF]: **phase 2** of a **two-colour** sprite is defined by the **63 bytes** starting at memory area **$00080**; **phase 2** of a **16-colour** sprite starts at memory area **$00200**.
- **All 16 sprites individually** can be enabled/disabled (enable), set in front/behind (foreground), 2- or 16-colour (colormode), can show a different shape (phase), and have their own X and Y coordinates (16-bit registers).
- Sprite–sprite and sprite–background collision detection and IRQ: see 8.2 (`$96`–`$9D`).

### 5.5 Drawing and timing ([PDF] "A kirajzolás")

The [PDF] describes the timings according to the **drawing raster beam**: when it writes that something must happen before the start of the screen, the computation has to take place while the raster beam is still drawing the **border**, before the screen is drawn.

- The MCU uses the so-called **PIO** module to draw on the screen: one ARM core of the MCU produces the overlay screen rows, and then through an internal DMA channel the PIO sets the **5 control signals** suitable for displaying the overlay graphics on the upper connector – in sync with the 6.25 MHz clock, the BORDER and the HSYNC signals: **/EXTC, EC0, EC1, EC2, EC3**.
- Every pixel is **1 byte** (in the form `---eirgb`, where `e` is the /ENABLE bit – whether a pixel is to be drawn – and `irgb` is the colour). By the time the raster beam starts to draw the screen pixels, the pixel data must be ready.
- In general: the ARM core starts computing **screen row N at the start of row N-1** (when the left border ends and the screen begins). **The attributes of the objects to be displayed in row N must be set before the end of the left border of row N-1.** If sprite data or characters are set only in row N-1 (after the left border), their effect will not be visible in row N (or only partially).
- The PIO program needs a full screen row, so the ARM core computes screen rows, not separate pixels.
- The card **does not compute screen rows 0–20**. It computes the **first visible row, screen row 21**, directly **after the end of the HSYNC signal** (i.e. at the start of the upper border). If we want to display something in the first visible screen row, it must be set before the HSYNC signal (say at the start of the lower border).
- **From row 22** the N-1 reasoning applies: in row 22 (the 2nd visible raster line of the screen) the attributes of the elements to be displayed must already be set when the first visible screen row starts to be drawn.
- For the same reason, if we set the border colour by **writing to port $00**, the colour of the extended border **will not change in the row in which we wrote to port $00**, since the screen data of that row are already ready and the hardware is just displaying them from an internal buffer.
- `REG_SCREEN_Y` ($A8) gives the internal row number (for debug purposes only); see 8.3.

### 5.6 "Strange exceptions" – font and sprite addressing ([PDF])

- The start addresses of the **font set and the sprite shapes** can be selected within the memory such that, in the 2-colour mode, they fit an integer number of times into the 128 kB, in the first 8 pages, without overlaps.
- The **start address of the font set** can be selected in **2 kB** steps (also for 16-colour fonts), so **64 different values** can be set (`REG_SCREEN_FONT_BASE_ADDR`). **If, however, the font start address is set to $3F** (this means the font start address **$1F800** in memory) **and we switch to a 16-colour font video mode, the font set will be used from the area $1F800–$21800** (so it reaches above the 128 kB limit; ⚠ elsewhere the [PDF] says the card takes graphic elements "mostly" from the first 128 kB).
- **Different 16-colour font sets may overlap each other.**
- The address of sprites: $00000, $04000, etc. (`REG_SPRITE_BASE_ADDR` 0..7). The card can display **256 different phases**; calculating with 64 bytes this is exactly one page, an area of size $4000.
- If we set the card to read the sprite image data from **page 7** and we show **16-colour sprites**, the phase register has to be **multiplied by 256**, so the sprites are drawn from the **$01C000–$02C000** (fastRAM) range (⚠ this also extends beyond 128 kB).

---

## 6. File handling ([PDF] "File kezelés")

The card uses four drives: **USB drive**, **slowRAM (PSRAM) drive**, **flash drive** and a **.dsk (or .img) disk image as DSK Drive**.

- The TVC OS handles file names of **at most 15 characters**; if we create files ourselves on USB or on the flash drive, it is worth paying attention to this. There is a way to load files with long names, too, but then **the first 15 characters must not match the name of another file**: the **`*`** character must be used when loading. The LAUNCHER also uses this trick when the name of the file to load is too long.
- **On every disk the sum of the path length and the file name length can be at most 255 characters.**

Drive identifiers (`REG_DRIVE_SELECT` $C5): **0 = USB**, **1 = PSRAM**, **2 = Flash**, **3 = DSK**.

| Drive | Code | Writable? | Other |
|---|---|---|---|
| USB pendrive | 0 | yes (R/W) | FAT16/32/exFAT; long file names; subdirectories |
| PSRAM (slowRAM) drive | 1 | yes (R/W) | **lower-case file names**; loses its contents only on hard reset (or power-off) |
| Flash drive | 2 | **read-only** | **lower-case file names**; 15 MB |
| DSK drive | 3 | yes – but see below | only after mounting a `.dsk`; needs a FAT file system |

### 6.1 USB drive

- With a USB pendrive connected to the card, it can read files from it, or create files on it, load or save programs. It is a **writable drive**: we can save files to it and create directories on it.
- If **a pendrive is plugged in and we switch the TVC on that way, the selected drive will be the USB drive**: all file operations are directed to the USB drive.
- The drive currently selected is reported by the **`DS`** command of the EXT command interpreter, and with the correct parameterisation of the same command the drive can be changed at any time. E.g.: `DS U`.
- Avoid USB devices with high current consumption (the USB port was made for using a USB mouse and a pendrive).

### 6.2 SlowRAM, a.k.a. PSRAM drive

- The contents of **a whole directory** can be loaded from the pendrive and stored in the card's PSRAM. The 8 MB PSRAM keeps this data until power-off. The PSRAM drive is also readable/writable like the USB drive (it loses the file system stored on it only on a **hard reset**).
- Its contents can be listed using the EXT CLI, and `.cas` files can be loaded from it. This function makes it possible for **reload-type games to use a mouse as well** (an excellent example: Lemmings) – because the USB port is freed.
- Caching can be done **in three ways**:
  1. If the card and the TVC start up with a pendrive connected, and **in the root of the pendrive's file system there is a file named `auto256k.tvc`**, whose content is the (name of a) **directory** on the pendrive, then its contents are loaded automatically when the machine starts.
  2. In the EXT CLI, the **`LCDSR`** command loads the contents of the current directory. If another directory had been cached before, it is lost, overwritten.
  3. From a program: there is a dedicated native function call for this (`Copy_dir_to_psram` $0F, see 10.2).
- With the `DS` command **we cannot switch to slowRAM until we have loaded a directory there** (or created a file system on it since the hard reset – or power-on).
- The `auto256k.tvc` file can also be created by the card in the EXT CLI with the **`MKAUTO`** command: the file is created in the root directory of the connected pendrive with the path of the current directory. **Attention: if the file already existed, it is overwritten.**

### 6.3 Flash drive

- On the black module soldered to the card there is a **16 MB flash IC**, which functions practically as a ROM. Of this, **1 MB is used by the MCU** (the card's firmware), and on the remaining **15 MB** there is a **read-only file system** with games, demos and user programs. It is selected with **`DS F`**.
- If we switch the TVC on with **no pendrive** in the card, this will be the selected drive at start-up.

**Home upload of the flash drive** ([PDF]). Writing flash is slow, and during operation the card has too much to do to stop for the duration of writing a block; the TVC cannot write the flash contents, but under home conditions the drive can be rewritten. The contents have to be assembled starting from a directory (**use only lower-case file and directory names!**) together with subdirectories, and written onto the module's flash chip starting at the right address:

1. Get from github (at the time of the [PDF]: `https://github.com/raspberrypi/pico-sdk-tools/releases/tag/v2.2.0-3`) the free **picotool**, the version for the PC's operating system (for Windows `picotool-xxxx-win.zip`).
2. Get the **little-fs python** package from github (install python, make a virtual environment, `pip install littlefs-python`). Detailing these steps is not the job of the [PDF].
3. Make the image file with the little-fs tool:
   ```
   littlefs-python create -v --block-size 4096 --fs-size 15MB flash-root my-flash.bin
   ```
   The files under the `flash-root` directory go into the flash drive; the `block-size` and `fs-size` parameters are **mandatory values**. Every file name must be lower-case (either rename the files one by one or "patch" the python program). The source listing uploaded to github also contains the **modified littlefs-python package**.
4. Connect the PC to the card (taken out of the TVC) through the module's USB-C connector, and put it into **boot mode** (press BOOT and RST at the bottom, release the **RST button first**, then BOOT).
5. Upload the image file with picotool:
   ```
   picotool load my-flash.bin -t bin -o 0x10100000
   ```
   About **3–5 minutes**.

### 6.4 DSK Drive

- The DSK Drive is available **always only after mounting an existing `.dsk` image file**. It is **readable and writable**: files and directories can be created, renamed and deleted on it. (⚠ In the file-operations chapter the [PDF] restricts this in a footnote: the DSK drive is writable only if the **source file is on the USB or on the PSRAM drive**; the [HTML] description of `MountDSK` says "read-only DSK drive" – see chapter 15.)
- The `.dsk` image – like the pendrive – must have a **FAT file system**.
- The mounted DSK drive can be **unmounted**; this must be done if we want to mount another `.dsk` file.
- Mounting/unmounting in three ways: from the **EXT CLI** command line; by **TVC OS call** (`MOUNT DSK` $5F / `UNMOUNT DSK` $DF, see 9); by **TVC256k++ native function call** (`Mount DSK` $92 / `Unmount DSK` $93, see 10.7).

### 6.5 LOAD

- A program is loaded with the `LOAD` command. The `.cas` extension need not be given – moreover, because of a peculiarity of TVC BASIC, the string does not have to be closed either. This is a perfectly valid command:

```
LOAD “bobkiraly
```

  As a result the card looks for the file named `bobkiraly.cas` on the **active drive in the current active directory**, and if there is one, it is loaded.
- A whole file name can be given as well, with a **full path**:

```
LOAD “/games/bobkiraly.cas”
```

  Since the card **does not switch to the specified directory**, this is e.g. **not good practice for reload-type games**, they will not work this way.
- The **`*`** sign can be used at the end of the file name; then we do not have to write `bobkiraly.cas`, it is enough to write:

```
LOAD “bob*
```

  Beware: if there is another file in the directory that starts with `bob` but does not have the `.cas` extension, loading may fail (if it is earlier in the catalogue than `bobkiraly.cas`). If there is another `.cas` file that also starts with `bob`, it may happen that LOAD finds that file first.
- This format works **only without directories**, within the active directory. The

```
LOAD “games/bob*”
```

  command **does not work from a pendrive (and from a mounted .DSK); with PSRAM and Flash drives it does.**
- If we write **nothing** after `LOAD`, the card reads the **first `.cas` file** it can find from the current directory of the current drive (if it finds one).
- At power-on, **without a pendrive** the card tries to initialise the flash drive; if it succeeds, the flash drive becomes the active one. A `LOAD` issued then simply loads the first program found in the root of the flash drive, which is currently **`launcher.cas`**. If a pendrive is plugged into the card, the **USB drive** becomes active after power-on.

### 6.6 SAVE

- Programs are saved with the `SAVE` command, but **the flash drive is not writable**. No extension needs to be written after the file name, the card automatically appends the **`.cas`** extension.
- To overwrite an already existing file, the file name must start with the **`@`** character. E.g.:

```
SAVE”@bobkiraly”
```

### 6.7 Directories

- All four drives support subdirectories. Traversing them and changing the active directory is possible in the **EXT extended command interpreter**: with the **`CD`**, **`PWD`**, **`MKDIR`**, **`DELETE`** commands one can select the active directory, query it, and create and delete directories.
- **From BASIC there is no possibility** to carry out these operations; however, there is a **TVC OS function** for them (chapter 9) and the card's **native functions** (10.7) also make it possible.

### 6.8 EXT CLI commands that appear in the [PDF]

`CD`, `PWD`, `MKDIR`, `DELETE`, `DS` (drive selection: `DS U` = USB, `DS F` = flash; the letters for PSRAM/DSK are not given in the [PDF] ⚠), `LCDSR` (copies the current directory into the PSRAM), `MKAUTO` (creates `auto256k.tvc`), `HELP` (English text), `ver` (firmware version), `X` (leaving the EXT CLI – it appears in the [PDF] example, without explanation ⚠), "mount/unmount" commands (their names are not given ⚠), `EXT 0` (opening the CLI for the card in slot 0). A complete command list is **not** in the [PDF]; the `HELP` command provides it.

### 6.9 System functions (replacing the CAS IO) ([PDF] "RENDSZER FUNKCIÓK")

- At power-on the card **hooks itself into the place of the CAS IO system functions**. The `LOAD` and `SAVE` BASIC statements work; reload-type games work, provided we are in the right directory.
- The following system functions (file operations, **RST $30**) have been implemented: **char IO** (read byte, write byte); **block IO** (read block to TVC RAM, write block from TVC RAM); **open** for read, for write; **close** for read, for write; **verify**. Beyond the standard file operations there are further system calls (see chapter 9).
- `LOAD` with an empty string (just `LOAD`): the card tries to load the first file with the `.cas` extension from the active directory.
- The trailing **`*`** of the file name in `LOAD` is **specific to the OPEN function**: if the card finds a non-`.cas` file first in the catalogue, the TVC OS will not be able to load it (with START.BIN and START.CAS files it is a toss-up whether the program starts).
- In the **`SAVE` command (pendrive only!)** neither the empty string nor the `*` sign can be used. If we do not give a `.cas` extension, the card appends it automatically, and when writing – as with every `.cas` file creation – a **128-byte header** is placed at the start of the file. The card generously **skips** this header when reading.
- Fixing/overwriting a file: with `SAVE` the file name should start with **`@`**. If the file does not exist, the card creates it; if it exists, it overwrites it. If the file name does **not** start with **`@`** during saving and the file already exists, **the save will fail**.

---

## 7. Programming – IO ports ([PDF] "Programozás", "IO PORTOK", "Portok szerepe")

The card can be programmed through its **internal registers**. For this **2×3 IO ports** are available.

### 7.1 Determining the SLOT and the BASE PORT

First it has to be determined which **SLOT** the card has been plugged into (which slot it is counting from the right, **counting from 0**: 0–3). By looking at it, or from a program:

- One has to search at which of the addresses **$0040, $0070, $00A0, $00D0** the **beginning** holds the `db 6, "256k++"` – i.e. the **7-byte sequence `06 32 35 36 6B 2B 2B`** (the length byte 6 + the ASCII "256k++"). This designates the SLOT number (0–3).
- The SLOT number designates the **BASE PORT** address: **$10, $20, $30, $40** (slot 0 → $10, 1 → $20, 2 → $30, 3 → $40).
- There is one more way of determining the BASE PORT: **there is a system function** (`GET_IOBASE` $5D/$DD, see 9) which returns the base port in the **C register** (**before the system call, B, AF and DE must be saved**).
- The card's RAM Base address: `$0040, $0070, …` (the slots follow each other at intervals of 48 = $30 bytes) – `GET_MEMBASE` ($5E/$DE) returns the low byte (`$40, $70, …`). An extra error code can be read from RAM Base + 9 bytes (see 9).

> The [TRU] `DetectCard` routine does exactly this (4 slots, 7-byte comparison, DE += 48 per slot, base port += $10); quoted in 13.1. The [TRU] `SetBasePort(Slot)`: `BasePort := (Slot + 1) shl 4`.

### 7.2 Role of the ports (BASE PORT + offset)

| Port | Role |
|---|---|
| **+0** | **Register selection.** Writing here selects a register of the card that we want to write/read later. The selection **may change** when the register is written/read (see +2: auto-increment). On **reading** the card returns which register is currently selected for the next register access. |
| **+1** | **Register access.** Writing here writes into the selected register; reading from here gives the value of the selected register. In most cases the value written into the register can be read back. **Attention:** there are registers whose value does **not** change immediately on writing, and also ones that are **read-only** (the card ignores the value written to them). |
| **+2** | **Register increment.** Writing here specifies **by how much the address of the selected register changes** after a register access (not its value!). **Its value at power-on is 1**, i.e. after every register write the selected register jumps up by one, so with one register selection several register values can be written / read back. |
| **+3** | not used |
| **+4, +5, +6** | **Ports with the same functions as +0, +1, +2**, but with **their own selected register and their own register increment**. If we want to write/read the card **in an interrupt**, it is worth using this **second port set**, so that the main program's basic register selections are not damaged. |
| **+7 … +15** | not used by the card |

- The card has **256 addressable registers**, many of which are unused.
- The use of the ports is very similar to accessing the registers of the **CRTC**; there are two important differences: (1) the ports are **doubled** (from an interrupt / subroutine a 2nd register set can be addressed without spoiling the already selected register); (2) register access can be **incremented automatically** – e.g. if we want to modify only the low byte of the sprites' X coordinates, we have to write the registers in steps of two (since the X coordinate is reachable as `spr0.xLow, spr0.xHi, …`).
- **Important:** when the second register pair is written, the same **function execution cycle** runs in the background (see `REG_FUNCTION_EXECUTE`), i.e. e.g. in a Z80 IRQ handler a function call **cannot run "in parallel"** with the function call set up by the main program.

**Assembly protocol (based on the [TRU] code, 13.1):** register write: `OUT (BASE+0),reg` then `OUT (BASE+1),val`; read: `OUT (BASE+0),reg` then `IN A,(BASE+1)`; secondary set: the same with ports `BASE+4`/`BASE+5`.

### 7.3 The three kinds of registers ([PDF] "REGISZTEREK I.")

1. **Read-only** registers: writing has no effect. Examples: the sprites' collision state (although it gets zeroed when read, and a possible interrupt gets ACKed), the mouse state (DX, DY are also zeroed), the firmware version registers.
2. **Writable, taking effect immediately**: e.g. memory page selection, designating the sprite phases. **The registers below $90 are all of this kind.**
3. **Writable, but not taking effect immediately**: the programmer decides whether to wait for the processing of the data written into the register. How to tell that it has been processed differs from register to register, but generally **we read the register back and compare it with the value written**; until that is what appears there, the written value has not taken effect. When using the card from BASIC, generally (!) there is no need to wait, because of the speed of BASIC programs. A nice exception is the **function call register ($C0)**: its value changes to **$FF** when the designated function has been executed; until then the function code can be read back.

Note: with many "immediate" registers, the **upper (unused) bits are zeroed a short time after the write**, and a "non-1" value "changes to 1 after a short time" – chapter 8 indicates this register by register.

---

## 8. Registers ([PDF] "REGISZTEREK II.")

### 8.1 Summary map

| Address | Name | Access | Default | Effect |
|---|---|---|---|---|
| $00–$1F | `REG_SPRITE_X` | R/W | 0 | X of 16 sprites (16 bit, lo/hi) |
| $20–$3F | `REG_SPRITE_Y` | R/W | 0 | Y of 16 sprites (16 bit, lo/hi) |
| $40–$4F | `REG_SPRITE_COLOR` | R/W | 0 | colour of 2-colour sprites |
| $50–$5F | `REG_SPRITE_PHASE` | R/W | 0 | sprite phase |
| $60–$6F | `REG_SPRITE_FOREGROUND` | R/W | 1 | foreground/background |
| $70–$7F | `REG_SPRITE_ENABLE` | R/W | 0 | sprite enable |
| $80–$8F | `REG_SPRITE_COLORMODE` | R/W | 1 | 2/16 colour |
| $90 / $91 | `REG_SPRITE_ENABLE_LOW/HIGH` | R/W | 0 | enable mask |
| $92 / $93 | `REG_SPRITE_FOREGROUND_LOW/HIGH` | R/W | 255 | foreground mask |
| $94 / $95 | `REG_SPRITE_COLORMODE_LOW/HIGH` | R/W | 255 | colormode mask |
| $96 / $97 | `REG_SPRITE_SP_COLLISION_LOW/HIGH` | RO | – | sprite–sprite collision |
| $98 / $99 | `REG_SPRITE_BG_COLLISION_LOW/HIGH` | RO | – | background–sprite collision |
| $9A / $9B | `REG_SPRITE_SP_IRQMASK_LOW/HIGH` | R/W | – | sp–sp IRQ mask |
| $9C / $9D | `REG_SPRITE_BG_IRQMASK_LOW/HIGH` | R/W | – | bg–sp IRQ mask |
| $9E | `REG_SPRITE_BASE_ADDR` | R/W | 0 | start of sprite phases |
| $A0 | `REG_SCREEN_VIDEOMODE` | R/W | 0 | overlay video mode |
| $A1 | `REG_SCREEN_SCREEN_BASE_ADDR` | R/W | 1 | start of screen RAM |
| $A2 | `REG_SCREEN_SCREEN_COLOR_BASE_ADDR` | R/W | 2 | start of screen color RAM |
| $A3 | `REG_SCREEN_FONT_BASE_ADDR` | R/W | 2 | start of font |
| $A4 | `REG_SCREEN_BITMAP_BASE_ADDR` | R/W | 1 | start of bitmap |
| $A5 | `REG_SCREEN_SCROLL_X` | R/W | 0 | X scroll + wide side border |
| $A6 | `REG_SCREEN_SCROLL_Y` | R/W | 0 | Y scroll + wide top/bottom border |
| $A7 | `REG_SCREEN_BORDER_COLOR` | R/W | last written border colour | extended border colour |
| $A8 | `REG_SCREEN_Y` | RO | – | row currently being computed |
| $A9 | `REG_SCREEN_MAXY` | R/W | 240 | screen height |
| $B0 | `REG_MEMORY_P2` | R/W | 4 | U2 fast page |
| $B1 | `REG_MEMORY_P3` | R/W | 5 | U3 fast page |
| $B2 / $B3 | `REG_MEMORY_MAP_8M_P2_LOW/HIGH` | R/W | 0 | U2 PSRAM page |
| $B4 / $B5 | `REG_MEMORY_MAP_8M_P3_LOW/HIGH` | R/W | 0 | U3 PSRAM page |
| $B6 | `REG_MEMORY_PSRAM_SIZE_IN_MB` | RO | 8 | PSRAM size (MB) |
| $B7 | `REG_MEMORY_ROM_PAGE` | R/W | – | IO ROM page (0/1) |
| $C0 | `REG_FUNCTION_EXECUTE` | R/W | – | start function |
| $C1 | `REG_FUNCTION_PARAM_START` | R/W | – | parameter area |
| $C2 | `REG_FUNCTION_RESULT` | RO | – | function return value |
| $C3 / $C4 | `REG_FW_VERSION_MAJOR/MINOR` | RO | – | firmware version |
| $C5 | `REG_DRIVE_SELECT` | R/W | – | active drive (also memory-mapped: $D810) |
| $C6 | `REG_FUNCTION_MULTI_EXECUTE` | R/W | – | several functions in a row |
| $C7 | `REG_FUNCTION_BITMAP_BASE` | R/W | – | target buffer of the drawing routines |
| $C8 / $C9 / $CA | `REG_DRIVE_PSRAM/FLASH/DSK_VALID` | RO | – | is the drive valid |
| $D0 | `REG_USB_INIT` | RO | – | USB device type |
| $D1 | `REG_USB_MOUSE_BUTTONS` | RO | – | mouse buttons |
| $D2 / $D3 | `REG_USB_MOUSE_DX/DY` | RO | – | mouse movement |
| $D4 | `REG_USB_MOUSE_DW` | – | – | not implemented |
| $D5 | `REG_USB_MOUSE_SPEED` | R/W | $10 | mouse speed (stored in flash) |
| $D6 | `REG_USB_MSC_CMD` | W | – | IO ROM file operations |
| $E0 | `REG_SID_BASE` | R/W | – | vSID registers |

"–" in the Default column means that the [PDF] gives no default value.

### 8.2 Sprite registers

**`REG_SPRITE_X` = $00** – the **16-bit (2-byte) X coordinates** of the 16 sprites in registers **$00–$1F**, in **low byte – high byte** form, from the X coordinate of sprite 0 to that of sprite 15 (X of sprite *n*: $00+2n = lo, $01+2n = hi). Takes effect immediately on writing. Default: 0.

**`REG_SPRITE_Y` = $20 (32)** – the 16-bit Y coordinates of the 16 sprites in registers **$20–$3F**, low byte – high byte. Takes effect immediately on writing. Default: 0.

**`REG_SPRITE_COLOR` = $40 (64)** – 16 sprite colour registers, **if the sprite is in 2-colour mode**; in 16-colour mode the card does not use the register's value. Takes effect immediately. Default: 0.

**`REG_SPRITE_PHASE` = $50 (80)** – 16 sprite phase registers. In 2-colour mode the phase data follow each other in memory **every 64 bytes**, in 16-colour mode **every 256 bytes**, starting from the designated sprite address (`REG_SPRITE_BASE_ADDR`). Takes effect immediately. Default: 0. (Note: the sprites of the Santa hat and the VIDEOTON letters are in memory at start-up.)

**`REG_SPRITE_FOREGROUND` = $60 (96)** – 16 sprite foreground/background modes: **0 = behind the graphic elements** (background), **1 (non-0) = in front** (foreground). Takes effect immediately; if a value other than 1 is written, it changes to 1 after a short time. Default: **1 (foreground)**. Note: every graphic element drawn by the TVC256k++ is visible above the TVC's base screen.

**`REG_SPRITE_ENABLE` = $70 (112)** – 16 sprite enable registers: **0 = not shown**, non-zero (1) = shown, provided its coordinates and the data of the designated phase allow it. Takes effect immediately; if a value other than 1 is written, it changes to 1 after a short time. Default: 0.

**`REG_SPRITE_COLORMODE` = $80 (128)** – 16 sprite colormode registers: **0 = 2-colour**, **1 (non-0) = 16-colour**. Takes effect immediately; if a value other than 1 is written, it changes to 1 after a short time. Default: **1 (16-colour)**.

**Mask registers (not immediate; 16 bits = LOW + HIGH):** bit 0 = sprite 0 (LOW) or sprite 8 (HIGH), bit 1 = sprite 1 / 9, etc.

| Address | Name | Meaning | Default |
|---|---|---|---|
| $90 (144) | `REG_SPRITE_ENABLE_LOW` | enable of the lower 8 sprites; 0 = disabled, 1 = enabled; only an enabled sprite can be visible | 0 |
| $91 | `REG_SPRITE_ENABLE_HIGH` | enable of the upper 8 sprites | 0 |
| $92 | `REG_SPRITE_FOREGROUND_LOW` | foreground of the lower 8 sprites; 0 = background, 1 = foreground | 255 |
| $93 | `REG_SPRITE_FOREGROUND_HIGH` | foreground of the upper 8 sprites | 255 |
| $94 | `REG_SPRITE_COLORMODE_LOW` | 16-colour enable of the lower 8 sprites; 0 = 2c, 1 = 16c | 255 |
| $95 | `REG_SPRITE_COLORMODE_HIGH` | colormode of the upper 8 sprites | 255 |

- **A write does not take effect immediately; it has taken effect when reading back gives the same value as the developer wrote into the register.**
- Writes to the individual registers **do not appear immediately** in the mask registers, but the values written there take effect immediately: $90 ↔ $70–$77; $91 ↔ $78–$7F; $92 ↔ $60–$67; $93 ↔ $68–$6F; $94 ↔ $80–$87; $95 ↔ $88–$8F.

**Collision registers (read-only)**

| Address | Name | Description |
|---|---|---|
| $96 | `REG_SPRITE_SP_COLLISION_LOW` | Lower 8 bits of **sprite–sprite collision**. The bits are set to 1 where the given sprite overlaps another sprite (its **non-transparent** pixels). **The value of the entire 16-bit collision register is zeroed when this register (the lower 8 bits) is read, so if we want to read out the collision state of all 16 sprites, we have to start reading with its _HIGH ($97) pair.** The register contents are **refreshed in every raster line**, but bits do not flip back to 0 (that happens only when read). **Reading clears the register contents, and the collision interrupt is cleared as well (acknowledge).** |
| $97 | `REG_SPRITE_SP_COLLISION_HIGH` | upper 8 bits; reading it has no side effects. |
| $98 | `REG_SPRITE_BG_COLLISION_LOW` | Lower 8 bits of **background–sprite collision**: the given sprite overlaps the background (its non-transparent pixels). Likewise: the entire 16-bit register is zeroed when the low byte is read → read the _HIGH ($99) first. Refreshed in every raster line. **The sprites' background/foreground settings play no role.** Reading clears the entire 16-bit register, and the collision interrupt is cleared too (ACK). |
| $99 | `REG_SPRITE_BG_COLLISION_HIGH` | upper 8 bits; no side effect. |

**IRQ mask registers**

| Address | Name | Description |
|---|---|---|
| $9A | `REG_SPRITE_SP_IRQMASK_LOW` | Bit mask of the sprite–sprite interrupt request for sprites 0–7. If a sprite corresponding to the set bits collides with another sprite, **an interrupt is generated in the Z80 after the screen has been drawn, at the start of the lower border**. Clearing (ACK) the interrupt: by reading the low byte of the sprite collision register (**$96**). |
| $9B | `REG_SPRITE_SP_IRQMASK_HIGH` | the same for sprites 8–15. |
| $9C | `REG_SPRITE_BG_IRQMASK_LOW` | Bit mask of the background–sprite interrupt request for sprites 0–7: if the sprite collides with the background, an interrupt is generated at the start of the lower border. ACK: by reading the low byte of the background collision register (**$98**). |
| $9D | `REG_SPRITE_BG_IRQMASK_HIGH` | the same for sprites 8–15. |

**`REG_SPRITE_BASE_ADDR` = $9E** – designates the start of the bitmap images of the sprite phases in the **lower 128 kB** of fast RAM. **Only the lower 3 bits count** (0…7). As a result the phases start at address `0x000000, 0x004000, …, 0x01C000`. Takes effect immediately on writing; the **upper 5 bits are zeroed a short time after the write**. Default: 0.

### 8.3 Screen registers

**`REG_SCREEN_VIDEOMODE` = $A0 (160)** – the video mode of the overlay screen's graphic elements (**no effect on sprites**): **0** = no graphic elements; **1** = 2-colour character screen (1 colour + 1 transparent); **2** = 16c character screen (15 colours + 1 transparent); **3** = bitmap mode. Takes effect immediately on writing, the **upper 6 bits** are cleared only after a short time. Default: 0.

**`REG_SCREEN_SCREEN_BASE_ADDR` = $A1** – the start of the screenRAM (32×30 byte array, each character row is 32 bytes) in the first 128 kB of fast RAM. **The lower 7 bits count**; address = **value × $400**: `00 → 0x000000`, `01 → 0x000400`, `02 → 0x000800`, …, `7F → 0x01FC00`. Takes effect immediately, the topmost bit is cleared after a short time. Default: **1 (0x000400)**.

**`REG_SCREEN_SCREEN_COLOR_BASE_ADDR` = $A2** – the location of the block determining the character colours of the **2-colour** character screen (the lower 4 bits of each byte, in **irgb** order). Lower 7 bits count; address = value × $400 (00 → 0x000000 … 7F → 0x01FC00). Takes effect immediately, the topmost bit is cleared after a short time. Default: **2 (0x000800)**.

**`REG_SCREEN_FONT_BASE_ADDR` = $A3** – the start of the character images (both 2- and 16-colour fonts) in the first 128 kB of fast RAM. **The lower 6 bits count**; address = value × $800: `00 → 0x000000`, `01 → 0x000800`, `02 → 0x001000`, …, `3F → 0x01F800`. Takes effect immediately, the upper 2 bits are cleared after a short time. Default: **2 (0x001000)**. (Note: the card starts with the Hungarianised C=/plus4 character set.) See the special case `$3F` + 16-colour font: 5.6.

**`REG_SCREEN_BITMAP_BASE_ADDR` = $A4** – the start of the bitmap area in the first 128 kB of fast RAM. **The lower 2 bits count**: `00 → 0x000000`, `01 → 0x008000`, `02 → 0x010000`, `03 → 0x018000`. Takes effect immediately, the upper 6 bits are cleared after a short time. Default: **1 (0x8000)**. (The card starts with the winter demo picture.)

**`REG_SCREEN_SCROLL_X` = $A5** – **leftward shift** of the screen in the **X direction** (the position of sprites does not change). **Lower 3 bits** = shift (0–7), **bit 7** = switches on the **wide side border** (a column 1 character wide appears next to the border, covering the sprites and the graphic elements too). Takes effect immediately on writing; the **contents of bits 3–6 are cleared after a short time**. Default: 0.

**`REG_SCREEN_SCROLL_Y` = $A6** – **downward shift** of the screen in the **Y direction**. **Lower 3 bits** = shift, **bit 7** = **wide bottom-top border** (a row 1 character, i.e. 8 pixels high, appears under and above the border, covering the sprites and the graphic elements too). Takes effect immediately; bits 3–6 are cleared after a short time. **If the border is not switched on, transparent (empty) pixel rows are put on the screen in all three modes.** Default: 0.

**`REG_SCREEN_BORDER_COLOR` = $A7** – the colour of the widened border by default takes the colour **written to port $00 (TVC border colour)**; by writing this register it can be changed. **The lower 4 bits count, in irgb order (i.e. not as for the TVC border-colour port $00).** Takes effect immediately. Default: the last written border colour.

**`REG_SCREEN_Y` = $A8** – the internal row number of the row the MCU is currently computing. It can only be a value between **21 and 255** (according to the [PDF]: "there is no 10 or 280"). After the vertical retrace it holds 21 until the first row of the border, from then on it grows up to 255; so on the screen we read **255 in row 233**, after which it starts to grow from 0 up to **6**. **Read-only**; the rows of the whole screen cannot be read out of it, it can be used only for debug purposes.

**`REG_SCREEN_MAXY` = $A9** – how high the displayed screen is to be, in picture rows. If the screen is squeezed in the CRTC register, this register also has to be set to the same screen height, otherwise the picture falls apart; the MCU knows from it how many rows to compute. **A write does not take effect immediately.** Default: **240**. **Minimum 2, maximum 240.**

### 8.4 Memory registers

**`REG_MEMORY_P2` = $B0 (176)** – the **paging register of the U2 page (fast)**: the upper 4 bits of the start of the designated fastRAM. Its value is **00–0F**, the card ignores the upper bits. The fast RAM paged in by it is seen by the TVC between **$8000–$BFFF** – provided RAM, i.e. U2 access, is set. Values: `0 → 0x000000`, `1 → 0x004000`, `2 → 0x008000`, `3 → 0x00C000`, `4 → 0x010000`, …, `F → 0x03C000` (address = value × $4000; 256 kB = 0x040000). **`$FF` = no memory page in effect: the TVC sees its own internal RAM in the U2 range (if it has any).** Takes effect immediately on writing; the upper 4 bits are cleared after a short time – if the setting is not $FF. Default: **4**. *Reading with PSRAM paged in: $10.*

**`REG_MEMORY_P3` = $B1** – the same for the **U3 (fast)** page, between **$C000–$FFFF**. When `$FF` is written, the TVC sees its own internal RAM in the U3 range. Default: **5**. *Reading with PSRAM paged in: $11.*

**`REG_MEMORY_MAP_8M_P2_LOW` = $B2** – the **lower 8 bits** of the U2 page's paging register **from slow RAM (PSRAM)**. Pages can be designated in 16 kB units, 8 MB gives a total of **512 pages**. When the register is written, together with the contents of `…_P2_HIGH` ($B3) a 16 kB page is designated in the 8 MB external RAM, and at the end of the process it becomes available to the TVC at **$8000–$BFFF** – provided U2 was set there. When paging in, before use, the 16 kB of data has to be copied from slow RAM into fast RAM; if 16 kB had already been paged in from slow RAM, the card first copies it back to the slow RAM and only then can it copy the bytes of the new page in. **After paging, the value of the `REG_MEMORY_P2` ($B0) register will be $10.** **A write takes effect delayed, provided the area is ready for use; on reading, the register returns the value written into it** (this is the "ready" signal). Default: 0.

**`REG_MEMORY_MAP_8M_P2_HIGH` = $B3** – the **most significant bit** (bit 9) of the U2 paging register. **Writing it does not start the paging-in process** (writing LOW starts it). The **upper 7 bits** of the register are cleared a short time after the write.

**`REG_MEMORY_MAP_8M_P3_LOW` = $B4** – the same for the **U3** page ($C000–$FFFF); after paging, the value of `REG_MEMORY_P3` ($B1) will be **$11**. Default: 0.

**`REG_MEMORY_MAP_8M_P3_HIGH` = $B5** – the most significant bit of the U3 paging register; writing does not start paging-in; its upper 7 bits are cleared.

> Order for paging slow RAM: the [PDF] states that writing `_HIGH` does not start the process, writing `_LOW` does, and that reading back `_LOW` signals readiness (⚠ it does not fix the write order of the two registers separately, but from this it is advisable to write HIGH first). The [HTML] description of `SetP2SlowPage` says the same: "A HIGH regiszter írása még nem indít folyamatot, a LOW regiszter írása elindítja a transzfert" (writing the HIGH register does not yet start a process, writing the LOW register starts the transfer) ([HTML]; the [TRU] code also writes `HIGH` then `LOW`).

**`REG_MEMORY_PSRAM_SIZE_IN_MB` = $B6** – the size of the external slow RAM (PSRAM) **in MB**; normally **8**. **Read-only.**

**`REG_MEMORY_ROM_PAGE` = $B7** – the **paging register of the IO ROM**: it determines which 6 kB block is copied into the **first 6 kB** of the ROM area visible to the TVC (out of the card's 12 kB ROM). Possible values: **0 or 1**. **A slow operation** (similarly to paging in PSRAM); the completion of copying is indicated by the register returning the written value on reading. **Writing a value greater than 1 is ignored by the card** (the value stays unchanged).

### 8.5 Function-call registers

**`REG_FUNCTION_EXECUTE` = $C0 (192)** – execution of a built-in function. The **function code** has to be written into the register; once the function has been executed (either successfully or with an error code), the register returns **255 ($FF)** on reading. Execution is **not immediate**; the results of the function call (if any) can be read from memory only after the function has been executed. One must distinguish the function's **return value** (0 = OK, or an error code specific to the function) from its **output parameters** (e.g. the current pen colour, the current cursor position, a data block read from a file). The functions read their parameters from the memory area designated by `REG_FUNCTION_PARAM_START`, and place their output parameters there too. The return value can be read from `REG_FUNCTION_RESULT`.
- **Attention:** when the second register pair is written, the same function execution cycle runs in the background, i.e. e.g. in a Z80 IRQ handler a function call cannot run "in parallel" with the function call set up by the main program!
- **Danger:** a carelessly parameterised function call can easily cause a **system crash (Hardware Fault)**. Use this register with care in our programs!

**`REG_FUNCTION_PARAM_START` = $C1** – function parameters can be passed **only in paged-in (fast or slow) RAM**. This register designates where the parameter area starts; **in 128-byte steps**, in the currently paged-in U2 or U3 area:
- **0–127**: takes the parameters from the paged-in **U2** area; start address in the TVC: **$8000 + PS × 128** (PS = the value of the param start register);
- **128–255**: from the paged-in **U3** area; start address: **$C000 + (PS − 128) × 128**.

**`REG_FUNCTION_RESULT` = $C2** – after function execution the function's return value can be read from here. **An error is in every case indicated by the card with a non-zero error code.** Read-only.

**`REG_FW_VERSION_MAJOR` = $C3** – the major number of the firmware version. Read-only.
**`REG_FW_VERSION_MINOR` = $C4** – the minor number of the firmware version. Read-only.

**`REG_DRIVE_SELECT` = $C5** – designates where the TVC's file operations read the files from: **0 = USB** (readable/writable); **1 = PSRAM** (readable/writable, lower-case file names); **2 = Flash** (read-only, lower-case file names); **3 = DSK** (if mounted from a readable file system, it is also writable ⚠ – verbatim: "abban az esetben, ha olvasható filerendszerről mountoltuk be, akkor írható is"). PSRAM and DSK drives may be selected only if they have been created/mounted beforehand. **Setting the register does not signal an error, but every operation does.** This is the **only so-called memory-mapped register**: for historical reasons it is also accessible at **address $D810 in the IO ROM range** (where emulated RAM is actually located).

**`REG_FUNCTION_MULTI_EXECUTE` = $C6** – **calling several functions in a row.** Each function is executed only if the one before it in the list was successful (returned 0). Danger: the same as with `$C0` (Hardware Fault).
- **INPUT (register):** the number of function calls chained together (`num_of_function_calls`) must be written into the register. The card reads the parameters from the area designated by `REG_FUNCTION_PARAM_START`. When the card has finished, the register contents will be **$FF** (this value comes back on reading).
- **INPUT (parameter area)**, repeated `num_of_function_calls` times:
  - `function_code` (1): the code of the next function to call;
  - `Params` (n): the function's parameters, n bytes (n can also be 0; n need not be given, the card computes it).
- **OUTPUT:** if a function call failed, the **error code of that function goes into byte 0 of the area designated by `REG_FUNCTION_PARAM_START`**, and `REG_FUNCTION_RESULT` contains the sequence number of the failed function. The output parameters of the function calls may overwrite the parameter list, but a function writes only from its own area.
- **retVal (`REG_FUNCTION_RESULT`):** **0** = all designated functions executed successfully; **k** = the return value of the k-th function (numbering from 1) was non-zero (the ones after it were no longer executed; the error code goes into the output area only in this case); **$80+k** = the code of the k-th function is unknown.

**`REG_FUNCTION_BITMAP_BASE` = $C7** – it can be selected at which address (target address) the **bitmap handling routines** (`clear_bitmap_screen`, `set_dot_color`, `get_dot_color`, `draw_line`, `draw_rectangle`, `fill_rectangle`, `draw_multi_line`, `scanline_flood_fill`, `draw_ellipse`, `fill_ellipse`, `copy_image_block`, `copy_sub_image`) draw – this way pictures can be composed in a **background buffer**. The background buffer is a displayable **32 kB block in fastRAM**. Readable/writable. Values: **$00, $01, $02, $03** = the fast RAM addresses `$000000, $008000, … $018000`; **$FF** = the target address is the currently displayed bitmap area designated by `REG_SCREEN_BITMAP_BASE_ADDR`. (⚠ The [HTML] description of `SetFuncBitmapBase` says `$00..$1F` = 32 kB steps, default `$FF` – see chapter 15.)

**`REG_DRIVE_PSRAM_VALID` = $C8** – read-only: whether there is a **formatted, initialised PSRAM drive** (0 = none, other = there is). Writing does nothing.
**`REG_DRIVE_FLASH_VALID` = $C9** – the same for the **FLASH drive**.
**`REG_DRIVE_DSK_VALID` = $CA** – whether there is a mounted, valid **DSK drive**.

### 8.6 USB / mouse registers

**`REG_USB_INIT` = $D0 (208)** – the USB device sensed by the card: **$00** none; **$01** USB mouse; **$02** pendrive. Read-only. The card does not handle a USB HUB, only one device can be present at a time.

**`REG_USB_MOUSE_BUTTONS` = $D1** – pressed mouse buttons: **1 = left, 2 = middle, 4 = right**; with several buttons the logical **OR**. Read-only.

**`REG_USB_MOUSE_DX` = $D2**, **`REG_USB_MOUSE_DY` = $D3** – the mouse movement in the x or y direction **since the last read** (zeroed on reading – see 7.3). Read-only.

**`REG_USB_MOUSE_DW` = $D4** – **not implemented**. The author's experience: values 0 and 1 come back from the driver, never −1.

**`REG_USB_MOUSE_SPEED` = $D5** – the speed of mouse movement, a multiplier. **Upper 3 bits: integer part, lower 5 bits: fractional part.** Writing sets the mouse speed. **This is the only register whose contents are preserved across power-off and power-on: the value written is stored in the flash.** The value is written into the flash not in overwrite mode but into a **4 kB buffer**; the card can erase the buffer completely only at start-up, and only erases it when only 256 usable bytes are left in the buffer (i.e. **256 times it is always safe** to change the mouse speed, but **at most 4094 times** – at least between a power-on and power-off). Default: **$10 (0.5× multiplier)**.

**`REG_USB_MSC_CMD` = $D6** – file operations for the card's **IO ROM routines** (the card passes the parameters in the writable part of the IO ROM area). The same file operations as the functions greater than 128 of `REG_FUNCTION_EXECUTE`, but here parameter passing always takes place in the **upper 2 kB of the IO ROM area (IO RAM)**. Its usability is strongly limited by the fact that the **IO ROM must be paged in**, therefore the [PDF] does not document it here (at the end, in chapter 11, it nevertheless describes the codes for emulator makers).

### 8.7 vSID registers

**`REG_SID_BASE` = $E0 (224)** – the **vSID registers**: the card practically contains a SID chip emulation ("almost"). **Filter registers are not implemented/used.** For SID register descriptions the [PDF] refers to the internet. **Attention: every register of the vSID is writable and readable** (unlike the real SID's registers).
- The vSID registers are accessed in the card's register space starting from the `REG_SID_BASE` ($E0) address. ⚠ The [PDF] does **not state the offset formula** (that the *n*-th register of the SID would be card register $E0+*n*); the [TRU] supports it (`SID_FRELO1`=$00 … `SID_MODE_VOL`=$18, `REG_SID_BASE`=$E0; `WriteSID(SidReg, Val)`, SidReg $00–$18). The [PDF]'s description of reset says "**writes 0 into vSID register #24**" (= the volume/mode register, $18 = 24).
- Data about the vSID: 3 voices, per-voice ADSR, 4 waveforms, ring modulation, sync, test bit; **no filter**; clock 985337 Hz; PWM 1.3125 MHz / 16 bit; sampling 41 kHz.
- The [TRU] also defines the SID register names and control bits (this is **not** from the [PDF]): `SID_FRELO1/FREHI1/PWLO1/PWHI1/CR1/AD1/SR1` = $00–$06; voice 2 = $07–$0D; voice 3 = $0E–$14; `SID_MODE_VOL` = $18 (master volume, bits 0–3); `SID_CTRL_GATE`=bit0, `SYNC`=bit1, `RING`=bit2, `TEST`=bit3, `TRIANGLE`=bit4, `SAW`=bit5, `PULSE`=bit6, `NOISE`=bit7 ([TRU]).

---

## 9. TVC OS system function calls – RST $30 extensions ([PDF] "TVC OS rendszer fgv hívások")

In the card's IO ROM the **TVC CAS routines have been redefined**, and beyond them the IO ROM provides a few extra routines. These routines **work correctly only if the TVC256k++ card is hooked into the CAS routines** (that is: no other file-IO card is plugged into the machine to the right of the card).

**General rules**
- **Error codes always come back in the `A` register.** An extra error code can also be read from the card's **RAM Base ($0040, $0070, …) + 9 bytes**. These error codes are returned by the **fatfs** or the **little_fs** C library (the [PDF] does not discuss them).
- It is characteristic of the file systems handled by the fatfs lib (fat16, fat32, exFat) that **every file with a name longer than 12 characters is also reachable under a shortened (12-character) file name**. This is available **only on the USB drive**. On the PSRAM and flash drives one can list with short names, but cannot open files.
- The card allows several files to be open at once, but **the TVC OS file operations can handle only one open file at a time**. If several files must be open simultaneously (**max 4 files**), the file operations under `REG_FUNCTION_EXECUTE` must be used (10.7).
- The TVC OS functions can be used from machine code with the **`RST $30`** instruction: **the code of the function to call is the byte following the instruction in memory**, the parameters may be held in the **B, C, D and E** registers.
- Beyond the usual **CHRIN, CHROUT, OPEN (CREATE, OPEN), CLOSE, BLKIN, BLKOUT and VERIFY** routines – which are file operations relating to the current directory of the current drive – the following functions have been implemented.
- The code notation "**$57/$D7**", "**$59/$D9**" etc. in the [PDF] lists two codes together; what exactly the two variants differ in, the [PDF] **does not state** ⚠. The [TRU] uses the variants `$56, $57, $58, $59, $5A, $5B, $5C, $5D, $5E, $5F` in its `OS_*` procedures, except `OS_GetPwd` = `$D6`, `OS_ReadDir` = `$D8`, `OS_UnmountDSK` = `$DF`.

**Example from the [PDF] (code unchanged):**

```asm
LD DE, $3000
RST $30
DB $D6 ; get_pwd
OR A
JR nz, HIBA
...
```

### 9.1 Functions

| Code | Name | INPUT | OUTPUT (`A`, unless otherwise stated) |
|---|---|---|---|
| **$D6** | `GET_PWD` | `DE` = pointer to a buffer **at least 256 bytes** long | `A` = **0** OK: the area pointed to by DE contains the full directory name (**with a `/` at the end**), a **TVC string**: the first byte is the length, then at most 255 characters; **$FE** no pendrive although the USB drive has been selected; **$EE** IO error |
| **$56** | `CH_DIR` | `DE` = pointer to a TVC string (relative or absolute path) | **0** OK; **$ED** the directory change failed; **$FE** no pendrive (with the USB drive). **On PSRAM this function returns an error.** |
| **$57/$D7** | `OPEN_DIR` | no input parameter; **always lists the current directory (.)** | **$00** OK, the directory is ready for reading; **$F0** IO error; **$EF** no pendrive (with the USB drive) |
| **$D8** | `READ_DIR` | `DE` = pointer to a buffer **at least 274 bytes** long | **$00** OK (the structure is filled with real data); **$F1** the entry could not be read; **$FE** no pendrive |
| **$58** | `CLOSE_DIR` | – | **0** OK; other: closing failed |
| **$59/$D9** | `MK_DIR` | `DE` = pointer to a TVC string (relative or absolute path) | **0** OK; **$EF** failed; **$FE** no pendrive. Implemented only on **USB, PSRAM, DSK** drives (flash is read-only). |
| **$5A/$DA** | `DELETE` | `DE` = pointer to a TVC string (path, file name) | **0** OK; **$EF** the deletion failed; **$FE** no pendrive. Deletes a **file or an empty directory**; USB, PSRAM, DSK only. |
| **$5B/$DB** | `RENAME` | `DE` = pointer to **two consecutive TVC strings**: the first is the "from", the second the "to" name | **0** OK; **$EF** failed; **$FE** no pendrive. Renames a file or directory; USB, PSRAM, DSK only. |
| **$5C/$DC** | `SEEK_FILE` | `DE` = pointer to a **four-byte structure** to which the file pointer is to be set | **$00** OK; **$E0** no open file; **$E1** the seek failed; **$FE** no pendrive. Sets the current position within an open file. |
| **$5D/$DD** | `GET_IOBASE` | – | **`C` = the card's IO base address ($10, $20, …); `A` = $00** |
| **$5E/$DE** | `GET_MEMBASE` | – | **`C` = the low byte of the card's mem base address ($40, $70, …); `A` = $00** |
| **$5F** | `MOUNT DSK` | `DE` = pointer to a TVC string: the name of the `.dsk` file | **0** OK; **$EF** the mount failed. Mounts a `.dsk` file → the DSK drive is created. |
| **$DF** | `UNMOUNT DSK` | – | **0** OK; **$EF** failed. Unmounts the DSK drive; if the DSK Drive was active, sets the active drive to the one where the mounted `.dsk` file was. |

**The directory structure (274 bytes) returned by `READ_DIR` ($D8):**

| Offset | Size | Field | Note |
|---|---|---|---|
| 0 | **256** | **name** (TVC string) | the name of the file/directory; **a name of 0 length (the first byte of the structure is 0) = end of the listing** – after that the directory must be closed with the `CLOSE_DIR` call |
| 256 | **1** | **attribute** | complete only for **USB**; with the PSRAM drive always $00; with the flash drive $00 (file) or $10 (directory). USB: **$01** read only, **$02** hidden, **$04** system, **$10** directory, **$20** archive |
| 257 | **4** | **file size** | not filled for a directory; with the flash drive max 2^31−1 (⚠ see 15.); for files larger than 4 GB (exFat) on fatfs always $FFFFFFFF; stored **from the low to the high significance**: the size of a file of `09012345h` length is stored in memory as `45 23 01 09` |
| 261 | **13** | **short file name** (TVC string) | filled only if the file name is **longer than 12 characters** |

*The offsets (0/256/257/261) are computed from the field sizes (the [PDF] gives the order and sizes: 256 + 1 + 4 + 13 = 274; it does not state concrete offsets).*

**Directory listing procedure (TVC OS):** `OPEN_DIR` → repeated `READ_DIR` (until the first byte is 0) → `CLOSE_DIR` (**must always be called after OPEN_DIR**).

---

## 10. The `REG_FUNCTION_EXECUTE` function calls ([PDF])

The card is a very versatile expansion card; its registers have drastically extended the TVC's graphics and sound capabilities, and it has its **own function library** that speeds up and extends memory handling, graphics and file operations. **The functions can receive their parameters only from paged-in external (fast or slow) memory areas.**

Function processing is **always delayed**: the function code goes into a queue, and when the processing MCU core has time, it starts executing it. **Two functions must not be "started on top of each other"**, because their parameters and return values are not in the queue, they may get mixed up in memory.

### 10.1 The steps of a call

1. **Param start.** It has to be set from where the functions receive their parameters: `REG_FUNCTION_PARAM_START` ($C1). With values **0–127** the MCU gets the parameters from the RAM area paged into **$8000–$BFFF** (adjustable in 128-byte steps); with values **128–255** from one of the addresses **$C000–$FFFF** (also in 128-byte steps). Some functions need no parameters (e.g. `clr_text_screen`), but **one of the conditions of function calls is that the designated parameter area must be paged into the TVC RAM area**: if no external RAM is paged in, even `clr_text_screen` will **return with an error**.
2. The selected function is **parameterised** in the designated memory area.
3. **Write the function code into the `REG_FUNCTION_EXECUTE` ($C0)** register. As a result (a little later) execution starts.
4. While the function is running inside the MCU, the register's value (on reading) is **the function code written there**. As soon as the function is done, the register's value changes to **$FF**, and the return value can be read from the **`REG_FUNCTION_RESULT`** ($C2) register. **The upper bit ($80) of the return value shows whether an error occurred.** (⚠ see 15.: the error codes of several functions are < $80.)
5. The **retVal** (return value) must not be confused with the **output values (OUTPUT)**: the former gives only an error code (or OK status), the latter contains the real output values of the function (active colour, open file ID, etc.). The **OUTPUT appears at the beginning of the parameter area** (at the `PARAM_START` address).

**Notation:** the number in parentheses after the parameter name is the **length in bytes**; numbers are in **little-endian** order. 3-byte addresses: fast RAM `$000000–$03FFFF` (256 kB); for slow RAM, **bit 23 (0x800000) = 1** designates the PSRAM where the [PDF] states this.

**Assembly skeleton (based on the [TRU] `ExecFunction` routine, 13.1):** `OUT (BASE+0),$C0` → `OUT (BASE+1),function code` → short wait → repeated `IN A,(BASE+1)` until $FF comes → read `REG_FUNCTION_RESULT` ($C2).

### 10.2 General routines

| Code | Name | INPUT | OUTPUT | retVal |
|---|---|---|---|---|
| **$00** | `Clear_text_screen` | – | – | always 0 |
| **$01** | `Clear_bitmap_screen` | – | – | always 0 |
| **$02** | `Print_character_screen_code` | `screen_code` (1) | – | always 0 |
| **$03** | `Print_hex_byte` | `byte_value` (1) | – | always 0 |
| **$04** | `Print_hex_word` | `word_value` (2) | – | always 0 |
| **$05** | `Print_string_screen_code` | `string` (–): null-terminated, of screen codes | – | always 0 |
| **$06** | `Print_string_ascii` | `string` (–): null-terminated, of ASCII-like codes | – | always 0 |
| **$07** | `Get_text_color` | – | `color` (1) at the **first place** of the parameters | always 0 |
| **$08** | `Set_text_color` | `color` (1): `---irgb` format | – | always 0 |
| **$09** | `Get_XY` | – | `X` (1): column (0–31); `Y` (1): row (0–23 ⚠) | always 0 |
| **$0A** | `Set_XY` | `X` (1), `Y` (1) | – | always 0 |
| **$0B** | `Memory_move_short` | `memory_block` (1), `destination` (2), `source` (2), `length` (2) | – | 0 / $81 / $82 |
| **$0C** | `Memory_move_full` | `destination` (3), `source` (3), `length` (3) | – | 0 / $81 |
| **$0D** | `Memory_move_from_slow` | `destination` (3), `source` (3), `length` (3) | – | 0 / $81 |
| **$0E** | `Memory_move_to_slow` | `destination` (3), `source` (3), `length` (3) | – | 0 / $81 |
| **$0F** | `Copy_dir_to_psram` | `path` (n): TVC string, `show_progress` (1) | `progress` (1) | 0 / $80 / $81 / $8x–$9x |
| **$10** | `Replace_pixel_color` | `start_addr` (3), `length` (3), `color_from` (1), `color_to` (1) | – | (not given by the [PDF]) |
| **$11** | `Memory_move_chunks_from_block` | `destination` (3), `source` (3), `chunk_size` (2), `count` (2), `increment` (2) | – | 0 / $81 / $82 / $83 |
| **$12** | `Memory_move_chunks` | `destination` (3), `source` (3), `chunk_size` (2), `count` (2), `increment` (2) | – | 0 / $81 / $82 / $83 |
| **$13** | `Mirror_sprite_phase` | `phase_address` (3), `phase_count` (1), `color_mode` (1), `flip_mode` (1) | – | 0 / $81 |
| **$14** | `zx7Decompress` | `destination` (3), `source` (3) | `decompressed size` (4) | always 0 |

**Details:**

**`Clear_text_screen` ($00)** – clears (fills with **$20**) the **screen RAM** area of the character screen, fills the **screen ColorRAM** with the **current font colour**, and sets the cursor position to the top left corner (0,0). It performs the clearing depending on the value of `REG_SCREEN_MAXY`, clearing only the visible range. It expects no parameters and always returns 0.

**`Clear_bitmap_screen` ($01)** – clears (fills with **$88**) the bitmap screen RAM area (**fixed 32768 bytes**). It expects no parameters and always returns 0. (The $88 sets two adjacent pixels to transparent.) The target is determined by `REG_FUNCTION_BITMAP_BASE` ($C7) (see 8.5).

**`Print_character_screen_code` ($02)** – sets a **screen code** (not an ASCII character, but the character designated by the given screen code in the current font set) at the current cursor position, then **increments the X position**; if necessary it jumps the cursor to the next line, and if necessary scrolls up (scroll). E.g. in the card's default font **screen code 0 is the `@` sign, 1 is the letter `A`**, etc. INPUT: `screen_code` (1). Always 0.

**`Print_hex_byte` ($03)** – writes a byte in hexadecimal form to the screen from the current cursor position, with the **current character colour (in 2-colour character mode)**; it works according to the C/+4 font set. INPUT: `byte_value` (1). Always 0.

**`Print_hex_word` ($04)** – the same for a 2-byte value (4 hexadecimal digits). INPUT: `word_value` (2). Always 0.

**`Print_string_screen_code` ($05)** – writes a character string made of screen codes to the screen; it **must end with $00**; its length is practically arbitrary. Always 0.

**`Print_string_ascii` ($06)** – performs a "clumsy" conversion from ASCII to screen codes and tries to write a "proper", compiler-embedded character string to the screen with the default (C+4) font set. **Special characters:**

| Code | Effect |
|---|---|
| `$04, $13, $05, $18` | cursor movement according to the TVC editor commands (**right, left, up, down**); no scrolling at the screen edges |
| `$0C` | clear screen |
| `$0D` | line feed, scrolling, the cursor jumps to the start of the line (DOS like) |
| `$20–$3F`, `a–z`, `A–Z` | as ASCII |
| `$80–$87` | Á, É, Í, Ó, Ö, Ő, Ú, Ü, Ű (according to the TVC) ⚠ (9 letters for 8 codes) |
| `$90–$97` | á, é, í, ó, ö, ő, ú, ü, ű (according to the TVC) ⚠ |
| `$A0–$DF` | the special characters of the font set (mapped to the characters between `$40–$7F`) |
| `$F0–$FF` | **current character colour** (the lower 4 bits) |

INPUT: `string` (–): null-terminated. Always 0.

**`Get_text_color` ($07)** – sets the current character colour at the first place of the parameters. OUTPUT: `color` (1). Always 0.
**`Set_text_color` ($08)** – sets the received parameter byte as the current colour (`---irgb` format). Always 0.
**`Get_XY` ($09)** – returns the current character positions: `X` (0–31), `Y` (0–23 ⚠). Always 0.

**`Set_XY` ($0A)** – sets the cursor position; the first byte is X, the second is Y.
- `X` (1): **255 → the current x position does not change**; otherwise **0–31**; if **32 or more (but <255)**, it becomes **31**.
- `Y` (1): **255 → the y position does not change**; otherwise **0–29**; if **29 or more (but <255)**, it becomes **29**.
- retVal: always 0.

**`Memory_move_short` ($0B)** – copies **less than 16 kB** of memory within a designated block, taking the overlap of the areas into account.
- `memory_block` (1): the 16 kB block in which to copy (**0–17**). **For >15 the user must take care that slow RAM is really paged in.**
- `destination` (2): destination address within the block; `source` (2): source address within the block; `length` (2): length to copy.
- retVal: **0** successful copy (or if source and destination are the same, or the length is 0); **$81** memory_block is greater than 17 (pages 16 and 17 are the slow RAM area); **$82** with the given parameters the copy would run out of the block.

**`Memory_move_full` ($0C)** – copies a memory block **within the whole fast RAM**, handling the overlap. INPUT: `destination` (3), `source` (3), `length` (3). retVal: **0** success; **$81** with the parameters we run out of the 256 kB (strictly fast RAM only) area.

**`Memory_move_from_slow` ($0D)** – data copy **from slow RAM into fast RAM**; **nothing needs to be paged in anywhere.** INPUT: `destination` (3): destination within the 256 kB fast RAM (`$000000 – $100000` ⚠ as the [PDF] writes it); `source` (3): source within the 8 MB slow RAM (`$000000 – $800000`); `length` (3): size (`<$100000`). retVal: **0** OK; **$81** we run out of either the slow or the fast RAM.

**`Memory_move_to_slow` ($0E)** – data copy from fast RAM into slow RAM. **Attention: this operation can destroy the cache directory copied into the PSRAM.** INPUT: `destination` (3): destination within the 8 MB slow RAM; `source` (3): source within the 256k fast RAM; `length` (3). retVal: 0 / $81 (as above).

**`Copy_dir_to_psram` ($0F)** – **copies the contents of the current directory of the pendrive (USB drive) into the slow RAM (PSRAM)** and **immediately switches the active drive to 1 (PSRAM)**. After that the target drive of file operations is the slow RAM, the USB port can be used for mouse handling. If `show_progress` is not 0, before copying the screen switches to **2-colour text mode**, clears it, and during the copy the name and size of the file currently being copied is visible in the top row. After a successful copy `REG_DRIVE_PSRAM_VALID` returns non-zero.
- INPUT: `path` (n): TVC string, the name of a directory on the current drive; **with an empty string the contents of the current directory** are loaded (from the current drive); `show_progress` (1): 0 = the names of the files are not shown, other: they are.
- OUTPUT: `progress` (1): during copying this byte is updated with the number of files successfully copied onto the psram drive; when the routine starts, **0** is put into position 0 of the parameter list. ("This is the only routine about which the TVC can know when its execution started, and not only learn about its end.")
- retVal: **0** successful; **$80** PSRAM not detectable, there is no slow RAM in the system; **$81** no pendrive connected; **$8x–$9x** in case of any IO error, the fatfs lib's error code + $80.

**`Replace_pixel_color` ($10)** – **replaces a colour (upper and lower nibble separately)** in fast RAM for 16c bitmap images (bitmap gfx, 16c sprite or 16c font images). INPUT: `start_addr` (3): start address in fast RAM (`$000000 – $0FFFFF` ⚠); `length` (3): size of the block; `color_from` (1): the colour to replace (`$00–$0F`); `color_to` (1): the colour to replace it with (`$00–$0F`).

**`Memory_move_chunks_from_block` ($11)** – given a memory block in which the data to copy lies **continuously, without gaps**; the routine copies pieces (memory fragments) from this block starting at a designated address, but **the (destination) address grows by a given increment after copying each fragment**. Example: during scrolling the outermost 8 pixel columns of a bitmap image get copied to the right edge of the screen: copying 4 bytes (8 pixels) to the end of each row (every 128 bytes) from an area of size 240×4 bytes.
- INPUT: `destination` (3): in fast RAM where copying starts; `source` (3): fast or slow RAM, **if the most significant bit is 1, it copies from PSRAM**; `chunk_size` (2): size of the fragment (the source address grows by this between fragments as well); `count` (2): the number of fragments; `increment` (2): by how much the destination address grows after one fragment (when copying row by row into a bitmap, **128**).
- retVal: **0** OK; **$81** fragment size, count or increment is 0; **$82** the destination of the copy runs out of the fast RAM; **$83** during copying we run out of the source address range.

**`Memory_move_chunks` ($12)** – copies memory fragments, but **both the source and the destination address grow by the same amount (the given increment)** between the fragments. E.g. if a much larger image than the displayable one is stored in memory and we copy the appropriate pixel row/column out of it. If both source and destination are in fast RAM, the routine takes overlaps into account and performs the copying order of the fragments accordingly. INPUT: `destination` (3), `source` (3) (most significant bit 1 = PSRAM), `chunk_size` (2), `count` (2), `increment` (2). retVal: 0 / $81 / $82 / $83 (as for $11).

**`Mirror_sprite_phase` ($13)** – **mirrors, in place in memory**, the shape of one or more sprites. The sprite shapes do not follow each other directly, but **every 64 bytes in the 2c case, every 256 bytes in the 16c case**. INPUT: `phase_address` (3): the address of the sprite shape in fast RAM; `phase_count` (1): how many sprites to mirror (one after the other in memory, from the start address); `color_mode` (1): **2c (0)** or **16c (non-0)**; `flip_mode` (1): **horizontally (0)** or **vertically (non-0)**. retVal: **0** if phase_count is 0, or the flip is successful; **$81** if the extended phase (64 or 256 bytes) of the last sprite would run out of the 256 kB fast RAM.

**`zx7Decompress` ($14)** – unpacks a **zx7-compressed** block from a designated fast or slow RAM area directly into a fast or slow RAM area. **It does not check for overflows**, a potentially dangerous operation. INPUT: `destination` (3): most significant bit 1 → PSRAM (8 MB range), otherwise the 256 kB fastRAM; `source` (3): likewise (the most significant bit designates the PSRAM as the source). OUTPUT: `decompressed size` (4): the size of the unpacked data – it is located in memory **after the input parameters** (it does not overwrite them), 4 bytes long, so for the function call it is worth counting with **at least 10 bytes**. retVal: always 0.

### 10.3 Graphics functions

For the graphics functions the **(0,0) point of the visible screen is the top left corner, (255,239) is the bottom right corner**. If a coordinate is a **16-bit signed integer**, negative coordinates will be to the left of and/or above the point 0;0, on a virtual screen; points not falling on the screen are of course not displayed. **Colours must always be given in irgb format**, and the card returns them likewise. **The target buffer ("target image") of the graphics routines is always in fastRAM, at the address designated by `REG_FUNCTION_BITMAP_BASE`** (at a start address divisible by $8000).

| Code | Name | INPUT | OUTPUT | retVal |
|---|---|---|---|---|
| **$15** | `Get_pen_color` | – | `pen_color` (1) | always 0 |
| **$16** | `Set_pen_color` | `pen_color` (1) | – | always 0 |
| **$17** | `Get_dot_color` | `x` (1), `y` (1) | `color` (1) | 0 / 1 |
| **$18** | `Set_dot_color` | `x` (1), `y` (1) | – | 0 / 1 |
| **$19** | `Draw_line` | `x1` (2), `y1` (2), `x2` (2), `y2` (2) – 16-bit signed | – | always 0 |
| **$1A** | `Draw_rectangle` | `x` (2), `y` (2) signed; `w` (1), `h` (1) positive | – | (not given) |
| **$1B** | `Fill_rectangle` | `x` (2), `y` (2) signed; `w` (1), `h` (1) | – | (not given) |
| **$1C** | `Draw_multi_line` | `N` (1), then N×(`xn` (2), `yn` (2)) | – | always 0 |
| **$1D** | `Scanline_flood_fill` | `startX` (1), `startY` (1) | – | 0 / 1 / 2 |
| **$1E** | `Draw_ellipse` | `center_x` (2), `center_y` (2), `a` (1), `b` (1) | – | always 0 |
| **$1F** | `Fill_ellipse` | as $1E | – | (not given) |
| **$20** | `Copy_image_block` | `destX` (2), `destY` (2), `width` (1), `height` (1), `sourceAddr` (3) | – | always 0 |
| **$21** | `Copy_sub_image` | `destX` (2), `destY` (2), `dWidth` (1), `dHeight` (1), `srcX` (2), `srcY` (2), `sWidth` (2), `sHeight` (2), `sourceAddr` (3), `opts_defColor` (1) | – | (not given) |

**`Get_pen_color` ($15) / `Set_pen_color` ($16)** – query/set the colour of the **ink (pen)** used for drawing.

**`Get_dot_color` ($17)** – returns the colour of the point (x; y) in the bitmap designated by `reg_function_bitmap_base`. INPUT: `x` (1), `y` (1): **y must be smaller than maxY**. OUTPUT: `color` (1). retVal: **0** coordinate OK; **1** if y ≥ the value of the maxY register.

**`Set_dot_color` ($18)** – sets the colour of the point (x; y) (according to the [PDF] to the pen's colour, see [HTML] `SetDotColor`: "sets the pixel to the current pen colour"). INPUT: `x` (1), `y` (1) (y < maxY). retVal: **0** / **1** (y ≥ maxY).

**`Draw_line` ($19)** – draws a line between two points with the **set ink colour**; the points may also be off-screen. The routine draws horizontal lines (especially longer ones) a little faster than "slanted" ones.

**`Draw_rectangle` ($1A)** – draws a rectangle (outline) from the given top left vertex with the given width and height, with the current ink colour. `x` (2), `y` (2): 16-bit signed; `w` (1), `h` (1): 8-bit positive integer.
**`Fill_rectangle` ($1B)** – like `draw_rectangle`, but it also fills the inside of the rectangle with the current ink colour. The parameters are the same.

**`Draw_multi_line` ($1C)** – draws several consecutive lines (a **polyline**) with the given points, with the current ink colour. **If the first and last points coincide, we get a closed shape (polygon).** INPUT: `N` (1): the number of points, **at least 2**; then the following block is repeated **N times**: `xn` (2), `yn` (2) – the start point of the n-th line (also the end point of the (n−1)-th line if n>1), 16-bit signed. **The parameter list is `N*4 + 1` bytes long** (at least 9 bytes). Always 0.

**`Scanline_flood_fill` ($1D)** – paints ("pours") with the current ink colour the area, starting from the given point, where the point colour equals the colour of the given point. It serves to change the inner colour of closed shapes. (According to the author this implementation is more memory-saving than the simple, stack-based fill.) INPUT: `startX` (1): 8-bit positive; `startY` (1): 8-bit positive, **must not be larger than the screen height**. retVal: **0** OK; **1** the given y coordinate runs off the screen; **2** a memory overflow occurred (would have), the flood fill stopped halfway because of excessive memory demand.

**`Draw_ellipse` ($1E)** – an ellipse at the given centre with the parameters **a (width/2)** and **b (height/2)**; the ellipse may run off the screen. `center_x` (2), `center_y` (2): 16-bit signed; `a` (1), `b` (1): 8-bit positive. Always 0.
**`Fill_ellipse` ($1F)** – like `draw_ellipse`, but it also fills it with the current ink colour.

**`Copy_image_block` ($20)** – copies an image onto the bitmap designated by `reg_function_bitmap_base` such that **the transparent pixels of the source image do not modify the target image**. The rows of the source image lie one after the other, row-continuously; a row is **always padded to a whole byte** (with an odd pixel width there will be a "superfluous" pixel at the end of the row – but the routine does not copy it). **Cannot be used if the image is copied onto itself with overlap.** INPUT: `destX` (2), `destY` (2): 16-bit signed; `width` (1), `height` (1): 8-bit positive (max 255); `sourceAddr` (3): if the top bit is 1 it is PSRAM, otherwise fastRAM (with a fastRAM source the value must not be greater than 256 kB). Always 0.

**`Copy_sub_image` ($21)** – copies a smaller piece out of an image; the handling of transparent pixels is **optional**. It resembles `memory_move_chunks`, but: the target and the source image **can have different sizes**; the start pixel can also be given (it does not copy only from whole-byte boundaries); the exact start address of both the target and the source is computed by the function from the screen coordinates. **Cannot be used if the image is copied onto itself with overlap.**
- INPUT: `destX` (2), `destY` (2): 16-bit signed; `dWidth` (1), `dHeight` (1): the size of the image we copy into (8-bit, max 255); `srcX` (2), `srcY` (2): the top left corner of the piece to be copied in the source image (16-bit signed); `sWidth` (2), `sHeight` (2): the width/height of the source image (16-bit positive); `sourceAddr` (3): the start address of the source image (top bit 1 = PSRAM; with fastRAM ≤ 256 kB); `opts_defColor` (1): **lower 4 bits** = the colour that those pixels get which are not in the source image; **if the upper 4 bits are zero**, every pixel appears on the target image as it is in the source image; **if the upper 4 bits are non-zero**, the transparent pixels do not change the target image.

### 10.4 PSRAM drive operations

(For historical reasons `copy_dir_to_psram` ($0F) is not listed here, but logically it belongs here.)

| Code | Name | INPUT | OUTPUT | retVal |
|---|---|---|---|---|
| **$22** | `Create_psram_drive` | `size_in_blocks` | – | 0 / 255 / `err_code` |
| **$23** | `Get_first_usable_psram_pos` | – | `first_usable_psram_pos` (3) | always 0 |
| **$24** | `Delete_psram_drive` | – | – | always 0 |

**`Create_psram_drive` ($22)** – creates an **empty PSRAM drive** with the size given as parameter, **starting from the beginning of the slowRAM range**; it deletes an already existing PSRAM drive, if any. If the drive does not occupy the whole PSRAM area, the remaining memory area behind it stays usable for the user. After successful execution `REG_DRIVE_PSRAM_VALID` returns non-zero. INPUT: `size_in_blocks`: the size of the drive in **4 kB (4096-byte) blocks**; with 8 MB PSRAM **at most 2048 blocks**; with a larger size the function returns with an error. (The length of the parameter is not given by the [PDF] ⚠.) retVal: **0** the drive was created; **255** size too large (−1); `err_code`: some **LFS error code**.

**`Get_first_usable_psram_pos` ($23)** – returns the position in the slow RAM from which we can safely use it, without violating the previously created psram drive. OUTPUT: `first_usable_psram_pos` (3): **0** if no psram drive has been created; possibly **0x00FFFFFF** if there is no free space left beside (behind) the existing psram drive.

**`Delete_psram_drive` ($24)** – if a PSRAM drive existed, destroys its contents and frees it (**fills the allocated area with FF**, and the first free position becomes 0). Afterwards `REG_DRIVE_PSRAM_VALID` returns zero.

### 10.5 Evaluating simple mathematical expressions – `Evaluate_math_expression` ($25)

The internal implementation uses **32-bit FLOAT**, which is less accurate than the TVC's internal FLOAT number representation, but computes faster. The expression is to be given in **reverse Polish notation (RPN)**: the input parameter list is a sequence of **numbers, predefined constants and mathematical operations**, terminated by a **0**. The output is an integer or FLOAT value.

**Numbers** – the first byte is the type of the number, then the number itself:

| Type | Code | Size | Description |
|---|---|---|---|
| UINT8 | **64** | 1 | unsigned integer |
| INT16 | **65** | 2 | signed integer |
| INT32 | **66** | 4 | signed integer |
| TVC-FLOAT | **67** | 6 | the TVC's native floating-point number; its format is in the description under the symbol table on page 29 (16.) of the book `tvc64k_plus.pdf`; from a BASIC program the memory address of a variable can be determined with the `VARPTR()` function; it **can only be an input parameter** of a function evaluation |
| FLOAT | **68** | 4 | the MCU's 32-bit floating-point number |
| VARREF | **69** | 3 | a pointer in the fastram to a number (together with the number type; a constant cannot be referenced either): this way a number appearing several times in an expression or the result of another evaluation can be referenced |

⚠ Some examples in the [PDF] (ADD/SUB/MUL/DIV) use the type codes **16 = UINT8, 17 = INT16**, whereas the list and the further examples use 64/65; the [TRU]: `MATH_TYPE_UINT8`=16 … `MATH_TYPE_FLOAT`=20 (see chapter 15).

**Constants** (all 1 byte, FLOAT):

| Code | Value | Code | Value |
|---|---|---|---|
| 128 | 2π | 133 | 0.1 |
| 129 | π | 134 | 1.0 |
| 130 | π/2 | 135 | 10.0 |
| 131 | 0.001 | 136 | 100.0 |
| 132 | 0.01 | 137 | 1000.0 |

**Operations** (their code is 1 byte):

| Code | Name | Description |
|---|---|---|
| 0 | FINISH | terminates the expression |
| 1 | ADD | sum of two numbers. If any parameter is FLOAT or TVC-FLOAT, the result is FLOAT; otherwise the result is the integer made of more bytes among the parameters |
| 2 | SUB | difference of two numbers; the result type as for addition |
| 3 | MUL | product; type as for addition |
| 4 | DIV | quotient; type as for addition; **division by zero results in error code 11** (⚠ according to the error-code list it is 10, see 15.) |
| 5 / 6 | MAX / MIN | the greater / smaller of two numbers; type as for addition |
| 7 | ABS | absolute value, in the type of the input parameter |
| 8 | SQR | square; type = the type of the parameter |
| 9 | SQRT | square root; the output parameter is in every case FLOAT |
| 10 / 11 / 12 | SIN / COS / TAN | expect the parameter in radians; if the parameter is not FLOAT or TVC-FLOAT, they exit with an error; the type of the return value is FLOAT |
| 13 | TOINT | takes the integer part and converts to INT32 type; gives an error if the parameter is not FLOAT/TVC-FLOAT |
| 14 | TOFLOAT | converts the integer to FLOAT; gives an error if the parameter is not of integer type |
| 15 | ROUND | rounds a FLOAT / TVC-FLOAT number to the nearest integer; .5 is rounded to the integer farther from zero |

**Evaluation.** The routine goes through the input parameters: a number/constant is put onto the **stack**; at an operation it takes the operation's parameters from the top of the stack, performs the operation, and puts the result back. The result of the expression is the number on **top of the stack**; with a correct expression a single number remains at the end. **The maximum depth of the stack is 32**; if an expression exceeds it, evaluation ends with an error. **If it appears in a `multi_execute` call**, at least **5 bytes** must be left free for the next function call, because the evaluator does not know in advance the type of the return value – it assumes 5 bytes in any case (`<type> + <4 value bytes>`) (if the parameter list is longer than 5 bytes, no more room is needed).

**Examples from the [PDF]** (the text of the examples with their codes is in chapter 13.3; here in brief):
- `10 + 20` → RPN: `10 20 +` → parameter list: `64 10 64 20 1 0`.
- `(10 + 20) * (400 - 30)` → `64 20 64 40 1 65 144 1 64 30 2 3 0` (the [PDF] gives this sequence; ⚠ the textual explanation mentions "20 40 +" and "400 30 −", whereas the byte sequence contains 20, 40 and `65 144 1` = INT16 400; see 15.).
- `5 * 0.001 * 2π` → `64 5 131 3 128 3 0`; the result (0.031415…) is `68 253 173 0 61` (FLOAT).
- `ROUND(SIN(5 * 0.001 * 2π * i) * 100 + 100)` → `68 253 173 0 61 64 i 3 9 136 3 136 1 15 0` (i = 0–199 → the result is an integer between 0–200).

**INPUT:** `math_expression` (n): a zero-terminated expression. **OUTPUT:** `<type> <value>`: UINT8, INT16, INT32 or FLOAT type; `<value>` is 1 byte for UINT8, 2 bytes for INT16, 4 bytes for INT32 and FLOAT. The result is located **in place of the input parameters**.

**Return values (error codes):**

| Code | Meaning |
|---|---|
| 0 | the calculation took place, the type and value of the result are in place of the input parameters |
| 1 | operations ran out, the expression list is not terminated (probably a botched expression) |
| 2 | a one-parameter operation, but there is no number on the stack |
| 3 | integer-type parameter at the sin() function (it should be float) |
| 4 | integer-type parameter at the cos() function |
| 5 | integer-type parameter at the tan() function |
| 6 | integer-type parameter at the toInt() function (it should be float) |
| 7 | float-type parameter at the toFloat() function (it should be an integer) |
| 8 | unknown one-parameter function call |
| 9 | two-parameter function call, but there is only 1 value on the stack |
| 10 | division by zero |
| 11 | unknown two-parameter function call |

### 10.6 Graphics functions II – with two colours (checkerboard fill)

Graphics functions that fill their closed shape with **two colours, in a checkerboard arrangement**.

| Code | Name | INPUT | retVal |
|---|---|---|---|
| **$26** | `Fill_triangle_2c` | `x0, y0, x1, y1, x2, y2` (the [PDF]: "(6)"), `two_colors` (1) | (not given) |
| **$27** | `Fill_box_2c` | `x, y` (4), `w, h` (2), (`two_colors` – see text) | (not given) |
| **$28** | `Scanline_flood_fill_2c` | `x, y` (2), `two_colors` (1) | as for `Scanline_flood_fill` |
| **$29** | `Memory_move_chunks_2increments` | `destination` (3), `source` (3), `chunk_size` (2), `count` (2), `incrementDest` (2), `incrementSrc` (2) | 0 / $81 / $82 / $83 |

**`Fill_triangle_2c` ($26)** – draws a triangle and fills it in checkerboard with the two given colours. **It draws it only if the vertices are defined in COUNTER-clockwise order** (i.e. after a 3D rotation, if the triangle faces backwards, it is not drawn). INPUT: `x0, y0, x1, y1, x2, y2` (the [PDF] writes "(6)"; signed, 16-bit form ⚠ – the size/byte count is not clear: 6 coordinates × 2 bytes = 12 bytes); `two_colors` (1): **2 4-bit colours**, in the lower and upper 4 bits of the byte. **In every even row the colour of the points with even y coordinate is the upper 4 bits, for odd y the point with the lower 4 bits colour appears. In odd rows it is the other way round.** If `pen_color` is **not 8** (transparent), the sides of the triangle are also drawn around the shaded part with the pen_color colour (only if the vertices are in counter-clockwise order).

**`Fill_box_2c` ($27)** – works like the single-colour fill box, plus a `two_colors` parameter; **there is no constraint on the order of the vertices**. If `pen_color` is not 8, the sides of the rectangle are also drawn with the pen_color colour. INPUT: `x, y` (4): the top left vertex, 16-bit signed; `w, h` (2): width and height as **8-bit unsigned**. **The width and height denote a value larger by 1**: e.g. a width of 0 → a vertical segment 1 pixel wide; 1 → 2 pixels wide, etc. (The [PDF]'s list does not list the `two_colors` parameter separately here ⚠, but according to the text it exists.)

**`Scanline_flood_fill_2c` ($28)** – like its single-colour counterpart, but with two colours, in checkerboard. **The routine does not tolerate having to recolour an area whose colour equals one of the two given colours**; it can still colour a smaller area, but soon runs aground, because the internal stack can easily fill up. INPUT: `x, y` (2): the starting point, given as unsigned 8-bit numbers (**Y must not be larger than the height of the set area**); `two_colors` (1). retVal: as for the single-colour `scanline_flood_fill`.

**`Memory_move_chunks_2increments` ($29)** – the generalised form of `memory_move_chunks` ($12): the increments of source and destination can be given **separately**. INPUT: `destination` (3), `source` (3) (most significant bit 1 = PSRAM), `chunk_size` (2), `count` (2), `incrementDest` (2), `incrementSrc` (2). retVal: 0 OK; $81 fragment size/count/increment is 0; $82 the destination runs out of the fast RAM; $83 we run out of the source address range.

### 10.7 File operations (codes $81–$93)

File operations always apply to the **drive designated by `REG_DRIVE_SELECT`**. The **USB (0), PSRAM (1) and DSK (3)** drives are readable/writable, the **flash (2) is read-only**; functions aimed at modification return with an error. (Footnote in the [PDF]: **the DSK drive is writable only if the source file is on the USB or on the PSRAM drive.**)

**"Huge trick"** ([PDF]): the **4-byte file and dir handle** returned by `open_file` and `open_dir` is located **at the beginning of the output parameters**, where the next file or dir operation expects its input parameters (and they always expect the file/dir handle first). If we work with only 1 file, this 4-byte identifier **need not be moved or copied**. (The [PDF] mentions a register "REG_FUNCTION_SELECT" – a typo for `REG_FUNCTION_EXECUTE` ⚠.)

| Code | Name | INPUT | OUTPUT | retVal |
|---|---|---|---|---|
| **$81** | `Open_file` | `mode` (1), `type` (1), `filename` (n+1) | `file_handle` (4), `file_size` (4), `file_name` (max 256) | 0 / error code+$80 |
| **$82** | `Close_file` | `file_handle` (4) | – | 0 / error code+$80 |
| **$83** | `Read_file` | `file_handle` (4), `block_size` (2), `buffer` (n) | `file_handle` (4), `read_bytes` (2), `buffer` | 0 / error code+$80 |
| **$84** | `Write_file` | `file_handle` (4), `block_size` (2), `block` | `file_handle` (4), `written_bytes` (2) | 0 / $8A / fatFS+$80 |
| **$85** | `Open_dir` | `path` (n+1) | `dir_handle` (4) | 0 / error code+$80 |
| **$86** | `Close_dir` | `dir_handle` (4) | – | 0 / error code+$80 |
| **$87** | `Read_dir` | `dir_handle` (4) | `dir_handle` (4), `file_name` (256), `file_type` (1), `file_size` (4), `short_name` (13) | 0 / error code+$80 |
| **$88** | `Write_file_source` | `file_handle` (4), `block_len` (3), `source` (3) | `file_handle` (4), `written_bytes` (3) | 0 / $8A / FatFS+$80 |
| **$89** | `Read_file_dest` | `file_handle` (4), `block_len` (3), `destination` (3) | `file_handle` (4), `read_bytes` (3) | 0 / error code+$80 |
| **$8A** | `File_seek` | `file_handle` (4), `file_pos` (4) | `file_handle` (4) | 0 / error code+$80 |
| **$8B** | `Getcwd` | – | `current_working_dir` (1+n) | 0 / error code+$80 |
| **$8C** | `Chdir` | `new_path` (TVC string) | – | 0 / error code+$80 |
| **$8D** | `Mkdir` | `dir_name` (1+n) | – | 0 / error code+$80 |
| **$8E** | `Delete` | `file_name` (1+n) | – | 0 / error code+$80 |
| **$8F** | `Rename` | `name_from` (1+n), `name_to` (1+m) | – | 0 / error code+$80 |
| **$90** | `Getstat` | `file_name` (1+n) | `file_name` (1+n), `file_attrib` (1), `file_size` (4), `short_filename` (13) | 0 / error code+$80 |
| **$91** | `Sync` | – | – | 0 / error code+$80 |
| **$92** | `Mount DSK` | `file_name` (1+n) | – | 0 / error code+$80 |
| **$93** | `Unmount DSK` | – | – | 0 / error code+$80 |

**`Open_file` ($81)** – opens a file for reading or writing. **Files can be opened for writing / data saved only on the USB, PSRAM and DSK drives.**
- `mode` (1): the **binary OR sum** of the following values (source: fatFS library, ff.h, FA_nnn): **$00** OPEN_EXISTING (opens an existing file); **$01** READ; **$02** WRITE; **$04** CREATE_NEW (creates a new file); **$08** CREATE_ALWAYS (creation; if it existed, its contents are deleted); **$10** OPEN_ALWAYS (creation; if it existed, it starts overwriting the contents); **$30** OPEN_APPEND (opens the existing file, appends to the file – auto seek to the end).
  - Examples: an existing file to open for reading: **$01**; an existing file to overwrite: **$0A**; we want to create a new file, and if it already exists, it should be an error: **$06**.
- `type` (1): if a **.cas** file is to be created, the cas file's type: **$01 or $11** (buffered, un-buffered). **When opening for reading, the type parameter is ignored.**
- `filename` (n+1): the file name in TVC string form (length + characters).
- **When opening for reading:** the file name may end with `*` – then the card opens **the first file that matches the string before the `*`**; the file name need not contain an extension – then it opens the **first matching `.cas` file** (with the `filename*` case, however, it does not search only among the .cas files: it will also find e.g. the `filename.bin` file, which the LOAD command cannot load); if the file found is a `.cas`, **the card silently skips the first 128 bytes during opening**.
- OUTPUT: `file_handle` (4): the file identifier; on one drive **4 files** can be open at the same time; `file_size` (4): the size of the opened file (not filled in the write case; if larger than 2^32−1 (exFat USB), fixed 2^32−1; **with the flash drive the largest file size is 2^30−1**); `file_name`: the real name of the file found, TVC string (max 256 bytes).
- retVal: **0** file open successful; **error code + $80**: error.

**`Close_file` ($82)** – closes a previously opened file. INPUT: `file_handle` (4). retVal: 0 / error code+$80.

**`Read_file` ($83)** – reads a data block from a file opened for reading. **The block size is at most about 1.5 kB (6×256 − 2), i.e. `block_size` ≤ 1534 bytes**; the function copies the read block into the designated **parameter area**. INPUT: `file_handle` (4), `block_size` (2), `buffer` (n). OUTPUT: `file_handle` (4) (untouched), `read_bytes` (2), `buffer` (read_bytes: the data read).

**`Write_file` ($84)** – writes a data block into a file opened for writing. **The block size is at most about 1.7 kB (7×256 − 6), i.e. `block_size` ≤ 1786 bytes.** Files can be written only on USB, PSRAM and DSK drives. INPUT: `file_handle` (4), `block_size` (2), `block` (block_size). OUTPUT: `file_handle` (4), `written_bytes` (2) (in the good case the same as the `block_size`). retVal: 0; **$8A** read-only drive; fatFS error code + $80.

**`Open_dir` ($85)** – opens a directory for reading (before reading the entries one by one, the directory has to be opened, and when the work is done it has to be closed with `close_dir`). INPUT: `path` (n+1): TVC string; if it does not start with `/`, it is a relative path. The handling of relative paths is implemented by the card for slowRAM and flash drives, and by the fatFS library for the USB drive (there may be differences, but simple cases work identically). OUTPUT: `dir_handle` (4).

**`Close_dir` ($86)** – INPUT: `dir_handle` (4). retVal: 0 / error code+$80.

**`Read_dir` ($87)** – reads a directory entry from the opened directory. If we have reached the end of the directory, the `file_name` will be of **0 length** (first byte 0). OUTPUT: `dir_handle` (4) (untouched); `file_name` (256): TVC string (a name can be at most 255 long; fixed 256 bytes); `file_type` (1): the type of the entry; with the USB drive according to the FatFS ff.h (**01-RO, 02-HID, 04-SYS, 10-DIR, 20-ARC**); in slowRAM only **$01** (file, readonly); flash drive: **$01** (file, readonly) or **$10** (directory); `file_size` (4): if the entry is of file type, the size of the file (flash: max 2^30−1; USB and slowRAM: max 2^31−1); `short_name` (13): filled only if the `file_name` is longer than 12 characters (does not fit the 8.3 format); the **USB drive** allows file operations with this name, with slowRAM and flash it is only informational (the "fileOpen on short name" feature is not implemented). retVal: **0** if it was successful; **⚠ 0 comes back even if the catalogue has already ended!** (the end of the list is indicated by the name of 0 length).

**`Write_file_source` ($88)** – writes a data block into a previously opened file **from a fast or slowRAM** area. The upper limit of the block size in the fastRAM case is 256 kB. **Faster than the plain `write_file`**, because there the data to write has to be copied into a memory area that the MCU can also read (the upper 1.5 kB of the IO ROM). USB, PSRAM, DSK only. INPUT: `file_handle` (4); `block_len` (3); `source` (3): the start address of the block in fastRAM (`$000000–$0003FFFF`); **for slowRAM bit 23 must be set to 1** (e.g. `0x8A0000` = address `0x0A0000` of the PSRAM). OUTPUT: `file_handle` (4), `written_bytes` (3). retVal: 0; **$8A** read-only drive; FatFS error code + $80.

**`Read_file_dest` ($89)** – reads a data block from a file opened for reading into the given **fastRAM or slowRAM** area. In the fastRAM case the block must not run out of the fastRAM (max 256 kB). **Faster than `read_file`** (there the data read has to be copied into the parameter area), and it can also read larger blocks. **With a PSRAM destination address it is the programmer's job not to overwrite the data of a possibly existing PSRAM drive.** INPUT: `file_handle` (4); `block_len` (3) (max 256 kB); `destination` (3): fastRAM `0x000000–0x0003FFFF`; for slowRAM bit 23 = 1 (e.g. `0x8A0000`). OUTPUT: `file_handle` (4), `read_bytes` (3). retVal: **0** if reading was successful – **0 even if we reached the end of the file and did not read back as many bytes as the block_len**; error code+$80 otherwise.

**`File_seek` ($8A)** – sets the opened file to the given position; the next read (write) will take place from there. INPUT: `file_handle` (4), `file_pos` (4): the new file position (from the low significance to the high). OUTPUT: `file_handle` (4) – unchanged.

**`Getcwd` ($8B)** – the current working directory. OUTPUT: `current_working_dir` (1+n): TVC string, at most 255 bytes.

**`Chdir` ($8C)** – changing the current working directory. **The PSRAM drive does not implement it.** INPUT: `new_path`: TVC string; starting with `/` it is absolute; if we want to change to a new directory within the current directory, the `*` sign is allowed at the end of the directory name – then the card changes into the first matching directory on the given drive (**USB or Flash**).

**`Mkdir` ($8D)** – new directory; USB, PSRAM, DSK only. INPUT: `dir_name` (1+n): TVC string, absolute or relative.
**`Delete` ($8E)** – deleting a file or an (empty) directory; USB, PSRAM, DSK only. INPUT: `file_name` (1+n).
**`Rename` ($8F)** – renaming a file or directory; USB, PSRAM, DSK only. INPUT: `name_from` (1+n), `name_to` (1+m).

**`Getstat` ($90)** – the existence and attributes of a file can be queried. INPUT: `file_name` (1+n). OUTPUT: `file_name` (1+n): the full name of the file (**USB, flash: at most 255 long, PSRAM: at most 31 long**); `file_attrib` (1): see dir entry; `file_size` (4); `short_filename` (13): if the file_name is longer than 13; usable for an OPEN call only with the USB drive. retVal: **0** file/dir exists, OUTPUT filled; error code+$80: it does not exist, or another error.

**`Sync` ($91)** – really writes out data written to the file system from a possible memory cache to the USB drive. **The CLOSE call of a file opened for writing automatically writes out the data.** Implemented **only for the USB drive**.

**`Mount DSK` ($92)** – mounts a `.dsk` file and creates the DSK Drive from it; after success `REG_DRIVE_DSK_VALID` returns non-zero. INPUT: `file_name` (1+n): the name of the `.dsk` file. retVal: 0; error code+$80: the file is not a `.dsk` file, or another error.

**`Unmount DSK` ($93)** – unmounts the DSK Drive; if the DSK Drive was active, sets the active drive to the one from which the .dsk drive was mounted; `REG_DRIVE_DSK_VALID` returns 0 afterwards. retVal: 0; error code+$80: **no DSK Drive mounted**.

---

## 11. IO operations for emulator makers – the `REG_USB_MSC_CMD` ($D6) ([PDF] "IO Műveletek emulátor készítőknek")

There is a **third way** of low-level file operations, but ordinary users cannot use it. The individual implemented TVC OS I/O operations need a low-level card access that **does not use the TVC's own RAM**, i.e. has no effect on the currently running program / TVC ROM functions.

- For this there is a **special RAM area in the IO ROM area**, which the Z80 can reach only if the **TVC IO ROM is paged in** (e.g. when a TVC OS function call is in progress, say during LOAD). Parameter passing takes place in this special RAM area. Its size is **2 kB**, of which **256 bytes are used by the card for its own purposes**, to store variables.
- The call: the ROM routine fills in the **input** parameters from address **$D900** (essentially in the same way as for function calls), then writes the instruction code into the **`REG_USB_MSC_CMD`** register. The card always expects the input parameter at **IO ROM address $1900 (TVC address: $D900)**, and returns the output at **address $1A00 (TVC address: $DA00)** in the same form as described for function calls.
- Since there are no special routines here, the file operations **start from 1** (as opposed to the function calls, where they start from $81): the function code has to be given **$80 less**. E.g. `MSC_FOPENFILE` = **$01**, `MSC_FSEEK` = **$0A**.
- The codes accepted by `REG_USB_MSC_CMD` (the [PDF]'s enum, continuous from $01, the last = $13):

| Code | Name | Corresponding fn |
|---|---|---|
| $01 | `MSC_FOPENFILE` | $81 Open_file |
| $02 | `MSC_FCLOSEFILE` | $82 Close_file |
| $03 | `MSC_FREAD` | $83 Read_file |
| $04 | `MSC_FWRITE` | $84 Write_file |
| $05 | `MSC_FOPENDIR` | $85 Open_dir |
| $06 | `MSC_FCLOSEDIR` | $86 Close_dir |
| $07 | `MSC_FREADDIR` | $87 Read_dir |
| $08 | `MSC_FWRITE_SRC` | $88 Write_file_source |
| $09 | `MSC_FREAD_DEST` | $89 Read_file_dest |
| $0A | `MSC_FSEEK` | $8A File_seek |
| $0B | `MSC_FGETCWD` | $8B Getcwd |
| $0C | `MSC_FCHDIR` | $8C Chdir |
| $0D | `MSC_FMKDIR` | $8D Mkdir |
| $0E | `MSC_FDELETE` | $8E Delete |
| $0F | `MSC_FRENAME` | $8F Rename |
| $10 | `MSC_FSTAT` | $90 Getstat |
| $11 | `MSC_FSYNC` | $91 Sync |
| $12 | `MSC_MOUNT_DSK` | $92 Mount DSK |
| $13 | `MSC_UMOUNT_DSK` | $93 Unmount DSK |

(The codes follow from the order of the listing and from the [PDF]'s remarks — `MSC_FOPENFILE` = $01, `MSC_FSEEK` = $0A, `MSC_UMOUNT_DSK` = $13 —; the "corresponding fn" column follows from the "−$80" rule.)

- From this it can be seen **why reading a block of $1000 length with the TVC OS function is slower than with the `read_file_dest` call**: (1) the TVC OS block read function implemented by the card works only with a **1 kB block size**, i.e. it loads a block of size $1000 with 4 block reads; (2) after every read it has to copy into the appropriate area within the TVC's address space. If this area is the TVC's internal RAM, there is no choice; but if the target is the card's fastRAM area, it also has to copy 4 times from the $DA00 area to the target area – this can be avoided with the `read_file_dest` ($89) call, because then the data appears immediately at the given address, the Z80 does not have to copy anything.
- **The name of the register is misleading:** it executes the commands not only on the USB drive, but **always on the active drive** (it tries to execute them).
- Memory map in the IO ROM window: the IO ROM area in the TVC is **$D800–$DFFF** ([HTML] `SetRomPage`: "TVC window 8 kB (6 kB ROM + 2 kB work RAM at $D800–$DFFF)"); the mirror of `REG_DRIVE_SELECT` is address **$D810**; the input at $D900, the output at $DA00. The area of the card's own variables: 256 bytes of the IO RAM (the [PDF] does not give its exact address ⚠).

---

## 12. TRSE: the API of the `TVC256K.tru` unit ([HTML]; compact summary)

The [HTML] documents the **171 procedures/functions** of the `TVC256K.tru` unit (chapter 6.6 of the [TRSE] study material is a short description of it). The unit wraps the card over the registers and functions above; parameters go through the unit's **global variables** (`global`), and the call has the form `TVC256K::Name(...)`. **The table below is only a name index + one-line purpose**: where the "PDF fn" column is filled in, the details (parameters, error codes) are given by chapter 10, I do not repeat them.

Important notes for using the unit (according to the [HTML] / [TRU]):
- `DetectCard()` returns the base port ($10/$20/$30/$40, 0 = no card) and sets the internal `BasePort`; `SetBasePort(Slot)` sets it manually (`BasePort := (Slot + 1) shl 4` [TRU]). Default `BasePort` = $10, `ParamPtr` = $8000 [TRU].
- `GetCursorXY()` and `GetMouseDelta()` put their result into the `TVC256K::StartX` / `TVC256K::StartY` global variables.
- In the [HTML] `SetDriveSelect` / `SetDrive` mention only the values 0 = USB, 1 = PSRAM, 2 = Flash (no DSK = 3; ⚠ see 15.). Besides the $C5 register, `SetDrive` also sets the `$D810` mirror byte and the parameter page ($8000).
- Constants in the unit [TRU]: `REG_*` as in chapter 8 ($00 … $E0), `MATH_TYPE_*` (16–20 ⚠), `MATH_CONST_*` (128–137), `MATH_OP_*` (0–15), `SID_*` (see 8.7). Some register names in the unit are **aliases**: e.g. `REG_SPRITE_FG_LOW` = `REG_SPRITE_FOREGROUND_LOW` ($92), `REG_SPRITE_SP_COLL_LOW` = `..._COLLISION_LOW` ($96), `REG_SPRITE_SP_IRQ_LOW` = `..._IRQMASK_LOW` ($9A), `REG_SCREEN_LINE_Y` = `REG_SCREEN_Y` ($A8), `REG_MEMORY_PSRAM_P2_LOW` = `REG_MEMORY_MAP_8M_P2_LOW` ($B2), `REG_MEMORY_PSRAM_SIZE` = `..._SIZE_IN_MB` ($B6), `REG_FUNCTION_MULTI_EXEC` = `..._MULTI_EXECUTE` ($C6), `REG_SCREEN_SCREEN_BASE` = `..._BASE_ADDR` ($A1), `REG_SCREEN_COLOR_BASE` = `REG_SCREEN_SCREEN_COLOR_BASE_ADDR` ($A2), `REG_SCREEN_FONT_BASE` ($A3), `REG_SCREEN_BITMAP_BASE` ($A4) [TRU].
- Descriptions tagged `[TRU]` come from the comments in the unit's source (in the [HTML] these entries appear without a description). **23 entries appear in the [HTML] but are not present in the repo's `TVC256K.tru` (v0.22) file** (see 15.): `MapCardMemory`, `UnmapCardMemory`, `ReadCardByte`, `WriteCardByte`, `FillTriangle2C`, `FillBox2C`, `FillRect2C`, `ScanlineFloodFill2C`, `MirrorSpritePhaseEx`, `MemoryMoveChunks2Increments`, `GetOpenFileSize`, `GetDirEntryNamePtr`, `GetDirEntryAttrib`, `GetDirEntrySize`, `GetDirEntrySizeHigh`, `GetStatSizeHigh`, `SetRegisterIncrement`, `SetRegisterIncrementSec`, `GetUsbStatus`, `IsUsbMouseConnected`, `IsUsbDriveConnected`, `GetMouseWheel`, `CopyDirToPSRAMEx`. In the rows below "(no description in the sources)" means that neither the [HTML] nor the [TRU] gives text – **I do not invent behaviour from the name**.

#### 12.1 Detection and register access (not from the PDF function list)

| # | Signature | Purpose | PDF fn |
|---|---|---|---|
| 0 | `function DetectCard() : byte;` | Auto-detect TVC256k++ card in expansion slots. |  |
| 1 | `procedure SetBasePort(Slot : global byte);` | Manually set Base Port by expansion slot index (0..3 -> $10..$40). |  |
| 2 | `procedure WriteReg(Reg, Val : global byte);` | Write value to specified TVC256k++ hardware register. |  |
| 3 | `function ReadReg(Reg : global byte) : byte;` | Read value from specified TVC256k++ hardware register. |  |
| 8 | `procedure WriteRegSec(Reg, Val : global byte);` | Write register using secondary port set (BasePort+4, BasePort+5) for interrupt handlers. |  |
| 9 | `function ReadRegSec(Reg : global byte) : byte;` | Read register using secondary port set (BasePort+4, BasePort+5) for interrupt handlers. |  |
| 105 | `procedure SetAutoInc(Val : global byte);` | Set hardware I/O port auto-increment step (writes to BasePort + 2). |  |
| 164 | `procedure SetRegisterIncrement(RegIncVal : global byte);` | (no description in the sources) |  |
| 165 | `procedure SetRegisterIncrementSec(RegIncVal : global byte);` | (no description in the sources) |  |
| 4 | `procedure MapCardMemory();` | (no description in the sources) |  |
| 5 | `procedure UnmapCardMemory();` | (no description in the sources) |  |
| 6 | `function ReadCardByte(Addr : global integer) : byte;` | (no description in the sources) |  |
| 7 | `procedure WriteCardByte(Addr : global integer; Val : global byte);` | (no description in the sources) |  |
| 138 | `procedure GetFwVersion();` | Firmware version into the global FwMajor and FwMinor variables [TRU] |  |
| 136 | `function GetFwVersionMajor() : byte;` | Firmware major version ($C3 register) [TRU] |  |
| 137 | `function GetFwVersionMinor() : byte;` | Firmware minor version ($C4 register) [TRU] |  |

#### 12.2 Memory paging and IO ROM

| # | Signature | Purpose | PDF fn |
|---|---|---|---|
| 10 | `procedure SetP2FastPage(Page : global byte);` | Map Fast-RAM 16kB page (0..15) to U2 memory area ($8000-$BFFF). |  |
| 11 | `procedure SetP3FastPage(Page : global byte);` | Map Fast-RAM 16kB page (0..15) to U3 memory area ($C000-$FFFF). |  |
| 12 | `procedure SetP2SlowPage(PageLow, PageHigh : global byte);` | Map Slow-RAM (8MB PSRAM) 16kB page (0..511) to U2 memory area ($8000-$BFFF). |  |
| 13 | `procedure SetP3SlowPage(PageLow, PageHigh : global byte);` | Map Slow-RAM (8MB PSRAM) 16kB page (0..511) to U3 memory area ($C000-$FFFF). |  |
| 97 | `procedure SetRomPage(Page : global byte);` | Set IO ROM page (0 or 1). The card copies the selected 6kB block into the TVC ROM area. |  |
| 150 | `function GetPsramSizeMB() : byte;` | PSRAM size in MB ($B6); typically 8 [TRU] |  |

#### 12.3 Sprites

| # | Signature | Purpose | PDF fn |
|---|---|---|---|
| 14 | `procedure SetSpritePos(SpriteId : global byte; SpriteX, SpriteY : global integer);` | Set 16-bit X and Y coordinates for a sprite (0..15). Immediate effect. |  |
| 15 | `procedure EnableSprite(SpriteId, Enable : global byte);` | Enable (non-zero) or disable (0) a sprite (0..15). Immediate effect. |  |
| 16 | `procedure SetSpritePhase(SpriteId, Phase : global byte);` | Set image phase index (0..255) for a sprite. |  |
| 17 | `procedure SetSpriteColorMode(SpriteId, Mode16c : global byte);` | Set color mode for a sprite. Immediate effect. |  |
| 18 | `procedure SetSpriteForeground(SpriteId, Fg : global byte);` | Set sprite layer depth: 0 = behind graphics (background), 1 = in front (foreground). |  |
| 19 | `function GetSpriteSpCollisions() : integer;` | Get 16-bit Sprite-to-Sprite collision bitmask. |  |
| 20 | `function GetSpriteBgCollisions() : integer;` | Get 16-bit Background-to-Sprite collision bitmask. |  |
| 106 | `procedure SetSpriteEnableMask(LowMask, HighMask : global byte);` | Set sprite enable bitmasks (LowMask=$90 for sprites 0..7, HighMask=$91 for sprites 8..15). |  |
| 107 | `procedure SetSpriteColorModeMask(LowMask, HighMask : global byte);` | Set sprite color mode bitmasks (LowMask=$94 for sprites 0..7, HighMask=$95 for sprites 8..15). |  |
| 108 | `procedure SetSpriteColor(SpriteId, Color : global byte);` | Set drawing color for a 2-color sprite (0..15). |  |
| 109 | `procedure SetAllSpritePhases(Val : global byte);` | Set the phase of all 16 sprites in bulk using hardware auto-increment. |  |
| 140 | `procedure SetSpriteForegroundMask(LowMask, HighMask : global byte);` | Sprite foreground mask ($92, $93) [TRU] |  |
| 141 | `procedure SetSpriteSpIRQMask(LowMask, HighMask : global byte);` | Sprite-to-sprite collision IRQ mask ($9A, $9B) [TRU] |  |
| 142 | `procedure SetSpriteBgIRQMask(LowMask, HighMask : global byte);` | Sprite-to-background collision IRQ mask ($9C, $9D) [TRU] |  |
| 115 | `procedure UploadSprite(SrcAddr : global integer; DestPhase, PhaseCount, Is16Color : global byte);` | Upload sprite data from host RAM to FastRAM sprite bank. |  |
| 116 | `function LoadSpriteFile(PathPtr : global integer; DestPhase, PhaseCount, Is16Color : global byte) : byte;` | Load sprite data from a file into the FastRAM sprite area; 0 = success [TRU] |  |
| 120 | `function LoadSpriteFromBMP(PathPtr : global integer; DestPhase, PhaseCount : global byte) : byte;` | Load 16x16 16-colour sprites from a BMP file into sprite memory; 0 = success [TRU] |  |
| 54 | `procedure MirrorSpritePhase(SrcAddr : global integer; Count, Is16Color, FlipMode : global byte);` | In-place mirror sprite phases in FastRAM (FlipMode: 0 = Horizontal, 1 = Vertical). | $13 |
| 55 | `procedure MirrorSpritePhaseEx(Page : global byte; SrcAddr : global integer; Count, Is16Color, FlipMode : global byte);` | In-place mirror sprite phases across arbitrary FastRAM page (Function $13). | $13 |

#### 12.4 Screen, image loading, raster line

| # | Signature | Purpose | PDF fn |
|---|---|---|---|
| 21 | `procedure SetVideoMode(Mode : global byte);` | Set overlay video mode. Default = 0. |  |
| 22 | `procedure SetBorderColor(Color : global byte);` | Set expanded border color. Lower 4 bits = IRGB. |  |
| 23 | `procedure SetScroll(ScrollX, ScrollY : global byte);` | Set fine scroll offset for X and Y. |  |
| 110 | `procedure SetScrollX(Val : global byte);` | Set horizontal fine scroll register ($A5). |  |
| 147 | `procedure SetScrollY(Val : global byte);` | Y fine scroll + border widening ($A6) [TRU] |  |
| 24 | `procedure SetFuncBitmapBase(Val : global byte);` | Set destination bitmap base for HW drawing functions. Default = $FF. |  |
| 143 | `procedure SetScreenBaseAddr(BaseVal : global byte);` | ScreenRAM base address ($A1): address = BaseVal × $400 [TRU] |  |
| 144 | `procedure SetScreenColorBaseAddr(BaseVal : global byte);` | ColorRAM base address ($A2): address = BaseVal × $400 [TRU] |  |
| 145 | `procedure SetFontBaseAddr(BaseVal : global byte);` | Font base address ($A3): address = BaseVal × $800 [TRU] |  |
| 146 | `procedure SetBitmapBaseAddr(BaseVal : global byte);` | Bitmap base address ($A4): 0..3 [TRU] |  |
| 149 | `procedure SetScreenMaxY(MaxY : global byte);` | Screen height ($A9); 2..240, default 240 [TRU] |  |
| 111 | `procedure WaitRasterLine(Val : global byte);` | Wait until the video beam reaches scanline 'Line' ($A8). |  |
| 148 | `function GetRasterLine() : byte;` | Raster line currently processed by the MCU ($A8); values 21..255 and 0..6 [TRU] |  |
| 112 | `function LoadBMP(PathPtr : global integer) : byte;` | Load and display a 256x240 16-color BMP image directly into TVC VRAM ($8000..$F780). |  |
| 113 | `function LoadFlashBMP(DirPathPtr, FileNamePtr : global integer) : byte;` | Load 256x240 16-color BMP image directly from onboard Flash (Drive 2). |  |
| 117 | `procedure BackupBitmapScreen(BufferBlock : global byte);` | Save the Mode 3 screen into a FastRAM backup buffer ($0C DMA copy); `BufferBlock` 1 = 4th FastRAM page, $010000 [TRU] |  |
| 118 | `procedure RestoreBitmapScreen(BufferBlock : global byte);` | Restore the Mode 3 screen from the backup buffer [TRU] |  |
| 119 | `function LoadBMPCustom(PathPtr, DestAddr, Width, Height, LinePitch : global integer) : byte;` | Read an arbitrary-size 16-colour BMP into FastRAM with a `LinePitch` row pitch; 0 = success [TRU] |  |
| 121 | `procedure PackBitmapRows(DestAddr, SrcAddr, BlockLen, Height, LinePitch : global integer);` | Pack/rearrange image rows in FastRAM (via $0C DMA copy) [TRU] |  |

#### 12.5 Function-call control and drive selection

| # | Signature | Purpose | PDF fn |
|---|---|---|---|
| 25 | `procedure SetDriveSelect(Val : global byte);` | Select active file system drive. Memory-mapped at $D810. Default = 2. |  |
| 83 | `procedure SetDrive(Val : global byte);` | Switch active drive with full register and workspace memory sync. |  |
| 26 | `procedure SetParamStartPage(Page : global byte);` | Set parameter start page for MCU hardware function calls. Little-endian params. |  |
| 27 | `procedure ExecFunction(FuncCode : global byte);` | Execute HW function on card MCU and wait until completion. |  |
| 28 | `function GetFunctionResult() : byte;` | Get last HW function result status code. |  |
| 114 | `function WaitForFunction() : byte;` | Wait for card hardware function to complete. |  |
| 139 | `function ExecMultiFunction(Count : global byte) : byte;` | Chained execution of several functions ($C6 register); [FuncCode, Params…] blocks in the ParamPtr area; 0 = all succeeded, >0 = first failing [TRU] |  |

#### 12.6 Text screen

| # | Signature | Purpose | PDF fn |
|---|---|---|---|
| 29 | `procedure ClrScrText();` | Clear text screen RAM with $20 (space), fill ColorRAM with current font color, and reset cursor to (0,0). Bounded by REG_SCREEN_MAXY. | $00 |
| 30 | `procedure ClrScrBitmap();` | Clear 32KB bitmap screen RAM with $88 (transparent nibbles). Target set by REG_FUNCTION_BITMAP_BASE ($C7). | $01 |
| 31 | `procedure PrintCharScreenCode(ValByte : global byte);` | Print character screen code at current text cursor position. | $02 |
| 32 | `procedure PrintHexByte(ValByte : global byte);` | Print byte in hexadecimal format at text cursor position. | $03 |
| 33 | `procedure PrintHexWord(ValWord : global integer);` | Print 16-bit word in hexadecimal format at text cursor position. | $04 |
| 34 | `procedure PrintStringScreenCode(SrcAddr : global integer);` | Print null-terminated screen-code string. | $05 |
| 35 | `procedure PrintStringASCII(SrcAddr : global integer);` | Print null-terminated ASCII string with automatic screen code conversion. | $06 |
| 36 | `function GetTextColor() : byte;` | Get active text color (0..15). irgb format (lower 4 bits: Intensity,Red,Green,Blue). | $07 |
| 37 | `procedure SetTextColor(Color : global byte);` | Set active text color. irgb format (lower 4 bits: Intensity,Red,Green,Blue). | $08 |
| 38 | `procedure GetCursorXY();` | Get active text cursor X, Y positions into StartX and StartY variables. | $09 |
| 39 | `procedure SetCursorXY(StartX, StartY : global byte);` | Set text mode cursor X, Y position. | $0A |

#### 12.7 Drawing and image copying

| # | Signature | Purpose | PDF fn |
|---|---|---|---|
| 40 | `function GetPenColor() : byte;` | Get active drawing pen color. | $15 |
| 41 | `procedure SetPenColor(Color : global byte);` | Set active drawing pen color for HW graphic functions. | $16 |
| 42 | `function GetDotColor(StartX, StartY : global byte) : byte;` | Get pixel color at (X, Y). | $17 |
| 43 | `procedure SetDotColor(StartX, StartY : global byte);` | Set single dot/pixel color at X, Y. | $18 |
| 44 | `procedure DrawLine(X1, Y1, X2, Y2 : global integer);` | Draw HW line between (X1, Y1) and (X2, Y2) using active pen color. | $19 |
| 45 | `procedure DrawRect(X1, Y1, RectW, RectH : global integer);` | Draw HW rectangle outline. | $1A |
| 46 | `procedure FillRect(X1, Y1, RectW, RectH : global integer);` | Draw HW filled rectangle. | $1B |
| 49 | `procedure FillRect2C(X1, Y1, RectW, RectH : global integer; TwoColors : global byte);` | (no description in the sources) |  |
| 47 | `procedure FillTriangle2C(X0, Y0, X1, Y1, X2, Y2 : global integer; TwoColors : global byte);` | Fill triangle with 2 alternating/dithered colors ($26 function). | $26 |
| 48 | `procedure FillBox2C(X1, Y1, RectW, RectH : global integer; TwoColors : global byte);` | Fill rectangle with 2 alternating/dithered colors ($27 function). | $27 |
| 50 | `procedure ScanlineFloodFill(StartX, StartY : global byte);` | Scanline flood fill starting from (StartX, StartY). | $1D |
| 51 | `procedure ScanlineFloodFill2C(StartX, StartY : global byte; TwoColors : global byte);` | Scanline flood fill with 2 alternating/dithered colors ($28 function). | $28 |
| 52 | `procedure DrawEllipse(CX, CY : global integer; RadiusA, RadiusB : global byte);` | Draw HW ellipse outline. | $1E |
| 53 | `procedure FillEllipse(CX, CY : global integer; RadiusA, RadiusB : global byte);` | Draw HW filled ellipse. | $1F |
| 123 | `procedure DrawMultiLine(PointsPtr : global integer; PointCount : global byte);` | Polyline / polygon drawing ($1C function) [TRU]; a point = two 16-bit signed integers (X, Y); `PointCount` at least 2 | $1C |
| 56 | `procedure DecompressZX7(SrcAddr, DestAddr : global integer);` | Decompress ZX7 data using card MCU. | $14 |
| 57 | `procedure CopyImageBlock(X1, Y1, RectW, RectH : global integer; SrcAddr : global integer);` | Copy image block with transparency to destination bitmap. | $20 |
| 68 | `procedure CopySubImage(X1, Y1 : global integer; DW, DH : global byte; CX, CY, SW, SH : global integer; SrcAddr : global integer; OptsDefColor : global byte);` | Copy sub-image with pixel positioning and optional transparency ($21 HW function). | $21 |

#### 12.8 Memory copy

| # | Signature | Purpose | PDF fn |
|---|---|---|---|
| 69 | `procedure MemoryMoveShort(MemBlock : global byte; DestAddr, SrcAddr, BlockLen : global integer);` | Copy memory <16KB within single 16KB bank (0-17) handling overlapping areas ($0B HW function). | $0B |
| 70 | `procedure MemoryMoveFull(DestAddr, SrcAddr, BlockLen : global integer);` | Arbitrary size copy across 256KB FastRAM with 24-bit addresses ($0C HW function). | $0C |
| 71 | `procedure MemoryMoveFromSlow(DestAddr, SrcAddr, BlockLen : global integer);` | PSRAM to FastRAM direct DMA copy ($0D HW function). | $0D |
| 72 | `procedure MemoryMoveToSlow(DestAddr, SrcAddr, BlockLen : global integer);` | FastRAM to PSRAM direct copy ($0E HW function). | $0E |
| 73 | `procedure ReplacePixelColor(SrcAddr, BlockLen : global integer; ColorFrom, ColorTo : global byte);` | Replace pixel color (lower & upper nibble) in 16-color FastRAM data ($10 HW function). | $10 |
| 74 | `procedure MemoryMoveChunksFromBlock(DestAddr, SrcAddr, ChunkSize : global integer; Count : global byte; IncVal : global integer);` | Copy memory chunks from a contiguous source block to a destination with stride/increment ($11 HW function). | $11 |
| 75 | `procedure MemoryMoveChunks(DestAddr, SrcAddr, ChunkSize : global integer; Count : global byte; IncVal : global integer);` | Copy memory chunks where both source and destination increment by IncVal ($12 HW function). | $12 |
| 76 | `procedure MemoryMoveChunks2Increments(DestAddr, SrcAddr, ChunkSize, ChunkCount, IncDest, IncSrc : global integer; SrcFromPSRAM : global byte);` | Generalized chunked memory move with separate destination and source increments ($29 function). | $29 |

#### 12.9 PSRAM drive

| # | Signature | Purpose | PDF fn |
|---|---|---|---|
| 58 | `procedure CopyDirToPSRAM();` | Copy current USB directory to PSRAM drive cache and switch active drive to PSRAM. | $0F |
| 170 | `procedure CopyDirToPSRAMEx(PathPtr : global integer; DisplayProgress : global byte);` | (no description in the sources) |  |
| 59 | `procedure CreatePsramDrive(SizeInBlocks : global integer);` | Create empty PSRAM drive with specified size in 4kB blocks (max 2048). | $22 |
| 60 | `function GetFirstUsablePsramPos() : integer;` | Get first usable memory position in PSRAM beyond the active PSRAM drive. | $23 |
| 61 | `procedure DeletePsramDrive();` | Delete existing PSRAM drive. | $24 |
| 133 | `function IsPsramDriveValid() : byte;` | Is the PSRAM drive valid ($C8 register) [TRU] |  |
| 134 | `function IsFlashDriveValid() : byte;` | Is the Flash drive valid ($C9 register) [TRU] |  |
| 135 | `function IsDskDriveValid() : byte;` | Is the DSK drive valid ($CA register) [TRU] |  |

#### 12.10 File and directory operations

| # | Signature | Purpose | PDF fn |
|---|---|---|---|
| 77 | `procedure OpenFile(FileMode, FileType : global byte; PathPtr : global integer);` | Open file for reading or writing ($81 HW function). | $81 |
| 78 | `function GetOpenFileSize() : integer;` | Get file size (payload size without 128-byte CAS header) of last opened file ($81 function). | $81 |
| 79 | `procedure CloseFile(FileHandle : global integer);` | Close opened file handle ($82 HW function). | $82 |
| 81 | `function ReadFile(FileHandle, BlockLen, BufferPtr : global integer) : integer;` | Read block from file via parameter buffer area ($83 HW function). | $83 |
| 82 | `function WriteFile(FileHandle, BlockLen, BufferPtr : global integer) : integer;` | Write block to file via parameter buffer area ($84 HW function). | $84 |
| 62 | `function ReadFileDest(FileHandle, BlockLen, DestAddr : global integer) : integer;` | Read file block directly into card RAM (FastRAM/PSRAM) without Z80 CPU copy overhead. | $89 |
| 80 | `function WriteFileSource(FileHandle, BlockLen, SrcAddr : global integer) : integer;` | Write file block directly from FastRAM or PSRAM ($88 HW function). | $88 |
| 84 | `procedure FileSeek(FileHandle, FilePos : global integer);` | Seek file pointer position ($8A HW function). | $8A |
| 85 | `procedure OpenDir(PathPtr : global integer);` | Open directory for reading entries ($85 HW function). | $85 |
| 86 | `procedure CloseDir(DirHandle : global integer);` | Close opened directory handle ($86 HW function). | $86 |
| 87 | `procedure ReadDir(DirHandle : global integer);` | Read next directory entry ($87 HW function). | $87 |
| 88 | `function GetDirEntryNamePtr() : integer;` | (no description in the sources) |  |
| 89 | `function GetDirEntryAttrib() : byte;` | (no description in the sources) |  |
| 90 | `function GetDirEntrySize() : integer;` | (no description in the sources) |  |
| 91 | `function GetDirEntrySizeHigh() : integer;` | (no description in the sources) |  |
| 92 | `procedure GetCwd();` | Get current working directory ($8B HW function). | $8B |
| 93 | `procedure ChDir(PathPtr : global integer);` | Change current directory ($8C HW function). | $8C |
| 94 | `procedure MkDir(PathPtr : global integer);` | Create new directory on USB drive ($8D HW function). | $8D |
| 95 | `procedure DelFile(PathPtr : global integer);` | Delete file or empty directory on USB drive ($8E HW function). | $8E |
| 128 | `function RenameFile(OldPathPtr, NewPathPtr : global integer) : byte;` | Rename a file or directory ($8F function); USB, PSRAM, DSK [TRU] | $8F |
| 129 | `function GetStat(PathPtr : global integer) : byte;` | File/directory status and size ($90 function); 0 = exists [TRU] | $90 |
| 130 | `function GetStatAttrib() : byte;` | Attribute from the last GetStat ($01 RO, $02 HID, $04 SYS, $10 DIR, $20 ARC) [TRU] |  |
| 131 | `function GetStatSize() : integer;` | Low 16 bits of the file size from the last GetStat [TRU] |  |
| 132 | `function GetStatSizeHigh() : integer;` | (no description in the sources) |  |
| 96 | `procedure SyncFS();` | Sync file system cache to USB drive ($91 HW function). | $91 |
| 98 | `procedure MountDSK(PathPtr : global integer);` | Mount a .dsk floppy disk image file as a read-only drive ($92 HW function). | $92 |
| 99 | `procedure UnmountDSK();` | Unmount the currently mounted DSK drive ($93 HW function). | $93 |

#### 12.11 TVC OS (RST $30) wrapper functions

| # | Signature | Purpose | PDF fn |
|---|---|---|---|
| 151 | `function OS_GetPwd(BufferPtr : global integer) : byte;` | TVC OS GET_PWD (RST $30, $D6) [TRU] |  |
| 152 | `function OS_ChDir(PathPtr : global integer) : byte;` | TVC OS CH_DIR (RST $30, $56) [TRU] |  |
| 153 | `function OS_OpenDir() : byte;` | TVC OS OPEN_DIR (RST $30, $57) [TRU] |  |
| 154 | `function OS_ReadDir(BufferPtr : global integer) : byte;` | TVC OS READ_DIR (RST $30, $D8); buffer of ≥274 bytes [TRU] |  |
| 155 | `function OS_CloseDir() : byte;` | TVC OS CLOSE_DIR (RST $30, $58) [TRU] |  |
| 156 | `function OS_MkDir(PathPtr : global integer) : byte;` | TVC OS MK_DIR (RST $30, $59) [TRU] |  |
| 157 | `function OS_Delete(PathPtr : global integer) : byte;` | TVC OS DELETE (RST $30, $5A) [TRU] |  |
| 158 | `function OS_Rename(FromPathPtr, ToPathPtr : global integer) : byte;` | TVC OS RENAME (RST $30, $5B); DE points to two consecutive TVC strings [TRU] |  |
| 159 | `function OS_SeekFile(Pos4BytesPtr : global integer) : byte;` | TVC OS SEEK_FILE (RST $30, $5C); 4-byte position structure [TRU] |  |
| 160 | `function OS_GetIoBase() : byte;` | TVC OS GET_IOBASE (RST $30, $5D): C = $10/$20/$30/$40 [TRU] |  |
| 161 | `function OS_GetMemBase() : byte;` | TVC OS GET_MEMBASE (RST $30, $5E): C = $40/$70/… [TRU] |  |
| 162 | `function OS_MountDSK(PathPtr : global integer) : byte;` | TVC OS MOUNT DSK (RST $30, $5F) [TRU] |  |
| 163 | `function OS_UnmountDSK() : byte;` | TVC OS UNMOUNT DSK (RST $30, $DF) [TRU] |  |

#### 12.12 USB and mouse

| # | Signature | Purpose | PDF fn |
|---|---|---|---|
| 63 | `function GetMouseButtons() : byte;` | Get USB mouse button states (Bit 0 = Left, Bit 1 = Middle/wheel, Bit 2 = Right). 0 = no buttons. |  |
| 64 | `procedure GetMouseDelta();` | Get mouse relative 8-bit signed movement offsets (DX, DY) since last read into StartX and StartY variables. |  |
| 65 | `procedure SetMouseSpeed(Speed : global byte);` | Set USB mouse movement speed multiplier. |  |
| 166 | `function GetUsbStatus() : byte;` | (no description in the sources) |  |
| 167 | `function IsUsbMouseConnected() : byte;` | (no description in the sources) |  |
| 168 | `function IsUsbDriveConnected() : byte;` | (no description in the sources) |  |
| 169 | `function GetMouseWheel() : byte;` | (no description in the sources) |  |

#### 12.13 vSID sound

| # | Signature | Purpose | PDF fn |
|---|---|---|---|
| 66 | `procedure WriteSID(SidReg, Val : global byte);` | Write value to virtual SID (vSID) sound chip register ($00..$18). |  |
| 67 | `function ReadSID(SidReg : global byte) : byte;` | Read value from virtual SID (vSID) sound register. |  |
| 100 | `procedure SetSIDVolume(Val : global byte);` | Set vSID master volume (0..15). |  |
| 101 | `procedure SetSIDVoiceFreq(Voice : global byte; SidFreq : global integer);` | Set 16-bit frequency for specified vSID voice (1..3). |  |
| 102 | `procedure SetSIDVoicePW(Voice : global byte; SidPW : global integer);` | Set 12-bit pulse width for specified vSID voice (1..3). |  |
| 103 | `procedure SetSIDVoiceControl(Voice, SidCtrl : global byte);` | Set control register (waveform, Gate, Sync, Ring, Test) for specified vSID voice (1..3). |  |
| 104 | `procedure SetSIDVoiceEnvelope(Voice, SidAD, SidSR : global byte);` | Set ADSR envelope for specified vSID voice (1..3). |  |
| 122 | `procedure SilenceSID();` | Zero/mute all 25 SID registers [TRU] |  |

#### 12.14 Math evaluator

| # | Signature | Purpose | PDF fn |
|---|---|---|---|
| 124 | `function EvalMath(ExprPtr : global integer) : byte;` | Evaluate an RPN math expression ($25 function); expression terminated by 0 (MATH_OP_FINISH); 0 = success [TRU] | $25 |
| 125 | `function GetMathResultType() : byte;` | Result type of the $25 evaluator: 16 = UINT8, 17 = INT16, 18 = INT32, 20 = FLOAT [TRU] (⚠ the PDF uses 64/65/66/68) |  |
| 126 | `function GetMathResultInt() : integer;` | 16-bit integer result of the $25 evaluator [TRU] |  |
| 127 | `function EvalMathInt(ExprPtr : global integer) : integer;` | Evaluate an expression and return the 16-bit integer result directly [TRU] |  |

---

## 13. Collection of example code

### 13.1 Assembly

**(a) RST $30 call – the [PDF]'s example (code unchanged):**

```asm
LD DE, $3000
RST $30
DB $D6 ; get_pwd
OR A
JR nz, HIBA
...
```

*(The parameter is in DE, the function code is the byte after the RST; `A` = error code, 0 = OK.)*

**(b) Finding the card (DetectCard) – the assembly code of the [TRU]** (this is **not** from the [PDF] but from the unit's source; the [PDF] describes the byte sequence searched for and the addresses, 7.1):

```asm
		xor A                       ;// A = 0 (Not found)
		ld  (TVC256K_BasePort),A
		ld  DE,$0040                ;// Slot 0 RAM base address
		ld  IYL,4                   ;// 4 slots to check
		ld  IYH,$10                 ;// Slot 0 Base Port ($10)
tvc256k_detect_slot:
		ld  HL,TVC256K_CARD_ID_STR  ;// HL -> ID string (6, $32,$35,$36,$6B,'+','+')
		ld  B,7                     ;// length = 7 bytes
		push DE
tvc256k_find_id_iter:
		ld  A,(DE)                  ;// read byte from slot memory
		cp  (HL)                    ;// compare with card ID
		jp  nz,tvc256k_next_slot    ;// match failed -> check next slot
		inc DE
		inc HL
		djnz tvc256k_find_id_iter
		
		;// Match found!
		pop DE
		ld  A,IYH                   ;// A = Base Port ($10, $20, $30, $40)
		ld  (TVC256K_BasePort),A    ;// update global BasePort
		ret                         ;// Return with BasePort in register A
		
tvc256k_next_slot:
		pop DE
		dec IYL
		jr  z,tvc256k_not_found     ;// Checked all 4 slots, not found
		ld  A,IYH
		add A,$10                   ;// Next slot Base Port (+ $10)
		ld  IYH,A
		ex  DE,HL
		ld  BC,48                   ;// $30 (48) bytes per slot header area
		add HL,BC
		ex  DE,HL                   ;// DE -> Next slot base address
		jp  tvc256k_detect_slot
tvc256k_not_found:
		xor A                       ;// Return 0 (no card found)
		ret
```

**(c) Register write/read – the assembly code of the [TRU]:**

```asm
; WriteReg (Reg, Val)
		ld  A,(TVC256K_BasePort)
		ld  C,A
		ld  A,(TVC256K_Reg)
		out (C),A                   ;// Port + 0: Select register
		inc C
		ld  A,(TVC256K_Val)
		out (C),A                   ;// Port + 1: Write register value

; ReadReg (Reg) : byte
		ld  A,(TVC256K_BasePort)
		ld  C,A
		ld  A,(TVC256K_Reg)
		out (C),A                   ;// Port + 0: Select register
		inc C
		in  A,(C)                   ;// Port + 1: Read register value

; WriteRegSec / ReadRegSec: ugyanez, de a base port + 4 ("add A,4" a ld C,A előtt)
```

**(d) Starting a function and waiting for it – the [TRU] `ExecFunction` code:**

```asm
		ld   a, (TVC256K_BasePort)
		ld   c, a
		ld   a, $C0          ;// REG_FUNCTION_EXECUTE
		out  (c), a
		inc  c
		ld   a, (TVC256K_FuncCode)
		out  (c), a
		;// Kézfogás szinkronizáció: kis várakozás, hogy az MCU biztosan elindítsa a funkciót
		;// és a regiszter értéke elmozduljon az előző hívás $FF állapotáról
		ld   b, 20
_ef_start_delay:
		djnz _ef_start_delay
		;// Várakozás a befejezésre megnövelt időkerettel ($FF regiszter állapot)
		push bc
		ld   b, 100
_ef_chk:
		ld   hl, $A000
_ef_wait:
		in   a, (c)
		cp   $FF
		jr   z, _ef_done
		dec  hl
		ld   a, h
		or   l
		jr   nz, _ef_wait
		djnz _ef_chk
_ef_done:
		pop  bc
```

*(The result: read the `REG_FUNCTION_RESULT` = $C2 register, e.g. with the `ReadReg` of (c). The `A000` time limit and the wait of 20 are implementation decisions of the [TRU], not requirements of the [PDF]. The Hungarian comments in the code mean: "Handshake synchronisation: a small wait so that the MCU surely starts the function and the register value moves away from the $FF state of the previous call" and "Waiting for completion with an increased time frame ($FF register state)".)*

**(e) Filling the parameter area – from the [TRU] `ReadFileDest` ($89) code:**

```asm
		ld  HL,(TVC256K_ParamPtr)
		ld  DE,(TVC256K_FileHandle)
		ld  A,D
		or  E
		jr  z,_rfd_keep_hnd       ;// Ha FileHandle=0, megtartjuk a $8000-en levo letezo handle-t!
		ld  (HL),E
		inc HL
		ld  (HL),D
		inc HL
		ld  (HL),0
		inc HL
		ld  (HL),0
		jr  _rfd_set_len
_rfd_keep_hnd:
		inc HL
		inc HL
		inc HL
		inc HL
_rfd_set_len:
		ld  DE,(TVC256K_BlockLen)
		ld  (HL),E
		inc HL
		ld  (HL),D
		inc HL
		ld  (HL),0
		inc HL
		ld  DE,(TVC256K_DestAddr)
		ld  (HL),E
		inc HL
		ld  (HL),D
		inc HL
		ld  (HL),1                   ;// DestBlock = 1 (FastRAM 4. lap = $010000)
		ld  A,$89
		ld  (TVC256K_FuncCode),A
		call TVC256K_ExecFunction
```

*(⚠ Here the third address byte is **fixed at 1** – see 15.: the [PDF]/[HTML] speak of bit 23. The Hungarian comment means: "If FileHandle=0, we keep the existing handle at $8000!".)*

### 13.2 BASIC / EXT CLI / command line – the [PDF]'s examples

```
EXT 0
CD GAMES
X
LOAD “fuss!”
```

```
LOAD “bobkiraly
LOAD “/games/bobkiraly.cas”
LOAD “bob*
LOAD “games/bob*”
SAVE”@bobkiraly”
DS U
```

*(Their meaning: 6.5–6.7. `LOAD “games/bob*”` does not work from a pendrive and from DSK; `DS U` selects the USB drive.)*

Taking back the BASIC area so that the P2 page can be paged freely (4.1):

```
POKE 2842, 128
NEW
```

Home upload of the flash drive (6.3):

```
littlefs-python create -v --block-size 4096 --fs-size 15MB flash-root my-flash.bin
picotool load my-flash.bin -t bin -o 0x10100000
```

### 13.3 Math evaluator ($25) – the [PDF]'s examples

Type codes and constants: see 10.5. The [PDF]'s lines (⚠ contradiction of the type codes: chapter 15):

```
16 1 16 2 1 0                    (1+2     => UINT8: 1, UINT8: 2, +)
16 2 16 1 2 0                    (2-1     => UINT8 2, UINT8 1, - )
16 2 17 0 1 3 0                  (2*256   => UINT8 2, INT16 256, * )
17 0 1 16 2 3 0                  (256/2   => INT16 256, UINT8 2, / )
```

⚠ These four examples in the [PDF] use the type codes **16 = UINT8, 17 = INT16** (according to the type list these would be 64 and 65); the **byte sequence of the DIV example (`… 3 0`) ends with the code of MUL (3)**, not with the code of DIV (4). See chapter 15.

a) `10 + 20` → RPN: `10 20 +` → correct parameter list: `64 10 64 20 1 0` (64 = UINT8, value, 64 = UINT8, value, 1 = ADD, 0 = end).

b) `(10 + 20) * (400 - 30)` → according to the [PDF]: "20 40 + 400 30 - *"; the procedure: 20 and 40 go onto the stack, the `+` takes out the two, adds them, puts the 60 back; then 400 and 30 go onto the stack (in the stack: 30 400 60), the `-` takes out the two top elements (**attention, the order is important**) and puts back the result of 400−30 (370); on the stack there are the results of the two parenthesised expressions; the `*` takes out the two elements, multiplies them, puts the result back. **The correct parameter list:** `64 20 64 40 1 65 144 1 64 30 2 3 0`

c) `5 * 0.001 * 2π` → the predefined constants: 0.001 = 131, 2π = 128: `64 5 131 3 128 3 0`

If we copy the result obtained (0.031415… ⇒ `68 253 173 0 61`) into another expression, we can use it in the evaluation of a SIN, if we multiply it by a running value between 0–199:

`ROUND(SIN(5 * 0.001 * 2π * i) * 100 + 100)`

```
68 253 173 0 61 64 i 3 9 136 3 136 1 15 0
```

(The 136 constant: 100.) In the number sequence we write our number between 0–199 in place of `i`; the final result is an integer between 0 and 200 (inclusive). The first 5 numbers are the result of our product above; then the `i` variable (in UINT8 form), we multiply them (3), compute the sine of the product (9), multiply the result by 100.0 (136 3), then add one hundred (136 1), and finally round it to an integer (15).

⚠ In the example above the `9` stands in the place of the SIN **code**, whereas according to the [PDF]'s operation list the code of SIN is **10** (9 = SQRT); this is a contradiction (see 15.).

### 13.4 TRSE examples from the [HTML] (the examples of the unit's documentation, unchanged)

```pascal
// --- DetectCard
	cardPort := TVC256K::DetectCard();
	if (cardPort = $00) then ShowError("No TVC256k++ card found!");
// --- SetBasePort
	TVC256K::SetBasePort(0); // Slot 0 -> $10 port
// --- WriteReg
	TVC256K::WriteReg($A7, %00000100); // Set border color to red
// --- ReadReg
	fwMajor := TVC256K::ReadReg(TVC256K::REG_FW_VERSION_MAJOR);
// --- WriteRegSec
	TVC256K::WriteRegSec($40, %00001111); // Write sprite 0 color in IRQ handler
// --- ReadRegSec
	btn := TVC256K::ReadRegSec(TVC256K::REG_USB_MOUSE_BUTTONS);
// --- SetP2FastPage
	TVC256K::SetP2FastPage(4); // Map page 4 to U2
// --- SetP3FastPage
	TVC256K::SetP3FastPage(5); // Map page 5 to U3
// --- SetP2SlowPage
	TVC256K::SetP2SlowPage(0, 0); // Map PSRAM page 0 to U2
// --- SetP3SlowPage
	TVC256K::SetP3SlowPage(10, 0); // Map PSRAM page 10 to U3
// --- SetSpritePos
	TVC256K::SetSpritePos(0, 100, 120);
// --- EnableSprite
	TVC256K::EnableSprite(0, 1); // Enable sprite 0
// --- SetSpritePhase
	TVC256K::SetSpritePhase(0, 2); // Set phase 2 for sprite 0
// --- SetSpriteColorMode
	TVC256K::SetSpriteColorMode(0, 1); // 16-color mode
// --- SetSpriteForeground
	TVC256K::SetSpriteForeground(0, 1); // Put sprite to foreground
// --- GetSpriteSpCollisions
	spColl := TVC256K::GetSpriteSpCollisions();
	if ((spColl & %0000000000000001) <> 0) then PlayerHit();
// --- GetSpriteBgCollisions
	bgColl := TVC256K::GetSpriteBgCollisions();
	if ((bgColl & %0000000000000001) <> 0) then WallHit();
// --- SetVideoMode
	TVC256K::SetVideoMode(3); // 16-color bitmap mode
// --- SetBorderColor
	TVC256K::SetBorderColor(%00000001); // Dark blue border
// --- SetScroll
	TVC256K::SetScroll(4 | %10000000, 0); // 4px scroll + side border mask
// --- SetFuncBitmapBase
	TVC256K::SetFuncBitmapBase($FF); // Draw directly on screen
// --- SetDriveSelect
	TVC256K::SetDriveSelect(0); // Select USB drive
// --- SetParamStartPage
	TVC256K::SetParamStartPage(0); // Top of U2 page ($8000)
// --- ExecFunction
	TVC256K::ExecFunction($01); // Clear bitmap screen
// --- GetFunctionResult
	res := TVC256K::GetFunctionResult();
	if ((res & %10000000) <> 0) then HandleError(res);
// --- ClrScrText
	TVC256K::ClrScrText();
// --- ClrScrBitmap
	TVC256K::ClrScrBitmap();
// --- PrintCharScreenCode
	TVC256K::PrintCharScreenCode(1); // Print 'A'
// --- PrintHexByte
	TVC256K::PrintHexByte($FE); // Prints "FE"
// --- PrintHexWord
	TVC256K::PrintHexWord($8000); // Prints "8000"
// --- PrintStringScreenCode
	TVC256K::PrintStringScreenCode(#ScreenCodeStr);
// --- PrintStringASCII
	TVC256K::PrintStringASCII(#HelloStr);
// --- GetTextColor
	col := TVC256K::GetTextColor();
// --- SetTextColor
	TVC256K::SetTextColor(%00001111); // White text color
// --- GetCursorXY
	TVC256K::GetCursorXY();
	curX := TVC256K::StartX;
	curY := TVC256K::StartY;
// --- SetCursorXY
	TVC256K::SetCursorXY(10, 5);
// --- GetPenColor
	penCol := TVC256K::GetPenColor();
// --- SetPenColor
	TVC256K::SetPenColor(%00000100); // Red pen
// --- GetDotColor
	dotCol := TVC256K::GetDotColor(100, 100);
// --- SetDotColor
	TVC256K::SetDotColor(128, 120);
// --- DrawLine
	TVC256K::DrawLine(0, 0, 255, 239);
// --- DrawRect
	TVC256K::DrawRect(10, 10, 100, 50);
// --- FillRect
	TVC256K::FillRect(20, 20, 80, 40);
// --- FillTriangle2C
	TVC256K::FillTriangle2C(50, 20, 20, 80, 80, 80, $12);
// --- FillBox2C
	TVC256K::FillBox2C(10, 10, 100, 50, $24);
// --- ScanlineFloodFill
	TVC256K::ScanlineFloodFill(50, 50);
// --- ScanlineFloodFill2C
	TVC256K::ScanlineFloodFill2C(50, 50, $13);
// --- DrawEllipse
	TVC256K::DrawEllipse(128, 120, 40, 20);
// --- FillEllipse
	TVC256K::FillEllipse(128, 120, 40, 20);
// --- MirrorSpritePhase
	TVC256K::MirrorSpritePhase($0000, 4, 1, 0); // Horizontally flip 4 16c sprites
// --- MirrorSpritePhaseEx
	TVC256K::MirrorSpritePhaseEx(4, $8000, 4, 1, 0);
// --- DecompressZX7
	TVC256K::DecompressZX7(#CompressedPic, $8000);
// --- CopyImageBlock
	TVC256K::CopyImageBlock(10, 10, 32, 32, #TileData);
// --- CopyDirToPSRAM
	TVC256K::CopyDirToPSRAM();
// --- CreatePsramDrive
	TVC256K::CreatePsramDrive(512); // Create 2MB PSRAM drive
// --- GetFirstUsablePsramPos
	freePos := TVC256K::GetFirstUsablePsramPos();
// --- DeletePsramDrive
	TVC256K::DeletePsramDrive();
// --- ReadFileDest
	readBytes := TVC256K::ReadFileDest(handle, 16384, $8000);
// --- GetMouseButtons
	btn := TVC256K::GetMouseButtons();
	if ((btn & %00000001) <> 0) then LeftClick();
// --- GetMouseDelta
	TVC256K::GetMouseDelta();
	mouseX := mouseX + TVC256K::StartX;
	mouseY := mouseY + TVC256K::StartY;
// --- SetMouseSpeed
	TVC256K::SetMouseSpeed($10); // 0.5x speed default
// --- WriteSID
	TVC256K::WriteSID(24, %00001111); // Set master volume to 15
// --- ReadSID
	val := TVC256K::ReadSID(24);
// --- CopySubImage
	TVC256K::CopySubImage(10, 10, 16, 16, 0, 0, 64, 64, #AtlasPic, $F0);
// --- MemoryMoveShort
	TVC256K::MemoryMoveShort(4, $0100, $0000, 1024);
// --- MemoryMoveFull
	TVC256K::MemoryMoveFull($8000, $0000, 16384);
// --- MemoryMoveFromSlow
	TVC256K::MemoryMoveFromSlow($8000, $0000, 4096);
// --- MemoryMoveToSlow
	TVC256K::MemoryMoveToSlow($0000, $8000, 4096);
// --- ReplacePixelColor
	TVC256K::ReplacePixelColor($8000, 32768, %00000100, %00000001);
// --- MemoryMoveChunksFromBlock
	TVC256K::MemoryMoveChunksFromBlock($8000, #TileBlock, 4, 240, 128);
// --- MemoryMoveChunks
	TVC256K::MemoryMoveChunks($8000, $0000, 16, 10, 128);
// --- MemoryMoveChunks2Increments
	TVC256K::MemoryMoveChunks2Increments($8000, $0000, 32, 100, 128, 64, 0);
// --- OpenFile
	TVC256K::OpenFile($01, 0, #FileNameStr);
// --- GetOpenFileSize
	fsize := TVC256K::GetOpenFileSize();
// --- CloseFile
	TVC256K::CloseFile(fileHandle);
// --- WriteFileSource
	writtenBytes := TVC256K::WriteFileSource(handle, 16384, $8000);
// --- ReadFile
	readBytes := TVC256K::ReadFile(handle, 512, #Buffer);
// --- WriteFile
	writtenBytes := TVC256K::WriteFile(handle, 512, #Buffer);
// --- SetDrive
	TVC256K::SetDrive(0); // Select USB drive
// --- FileSeek
	TVC256K::FileSeek(handle, 128); // Seek to byte 128
// --- OpenDir
	TVC256K::OpenDir(#PathStr);
// --- CloseDir
	TVC256K::CloseDir(dirHandle);
// --- ReadDir
	TVC256K::ReadDir(dirHandle);
// --- GetCwd
	TVC256K::GetCwd();
// --- ChDir
	TVC256K::ChDir(#NewPathStr);
// --- MkDir
	TVC256K::MkDir(#DirNameStr);
// --- DelFile
	TVC256K::DelFile(#FileNameStr);
// --- SyncFS
	TVC256K::SyncFS();
// --- SetRomPage
	TVC256K::SetRomPage(1); // Switch to ROM page 1
// --- MountDSK
	TVC256K::MountDSK(#DskFileName);
// --- UnmountDSK
	TVC256K::UnmountDSK();
// --- SetSIDVolume
	TVC256K::SetSIDVolume(15);
// --- SetSIDVoiceFreq
	TVC256K::SetSIDVoiceFreq(1, $1163); // C-4 pitch
// --- SetSIDVoicePW
	TVC256K::SetSIDVoicePW(1, $0800); // 50% square wave
// --- SetSIDVoiceControl
	TVC256K::SetSIDVoiceControl(1, TVC256K::SID_CTRL_SAW | TVC256K::SID_CTRL_GATE);
// --- SetSIDVoiceEnvelope
	TVC256K::SetSIDVoiceEnvelope(1, $09, $F0);
// --- SetAutoInc
	TVC256K::SetAutoInc(1);
// --- SetSpriteEnableMask
	TVC256K::SetSpriteEnableMask($FF, $FF);
// --- SetSpriteColorModeMask
	TVC256K::SetSpriteColorModeMask($0F, $F0);
// --- SetSpriteColor
	TVC256K::SetSpriteColor(4, 15);
// --- SetAllSpritePhases
	TVC256K::SetAllSpritePhases(64);
// --- SetScrollX
	TVC256K::SetScrollX($88);
// --- WaitRasterLine
	TVC256K::WaitRasterLine(244);
// --- LoadBMP
	res := TVC256K::LoadBMP(#imageName);
// --- LoadFlashBMP
	TVC256K::LoadFlashBMP(#dirPath, #bmpFile);
// --- WaitForFunction
	res := TVC256K::WaitForFunction();
// --- UploadSprite
	TVC256K::UploadSprite(#sp_VIDEOTON, 2, 8, 0);
```

---

## 14. Quick reference card

### 14.1 Ports and access
- Slot (0–3, from right to left) → **BASE PORT** `$10 / $20 / $30 / $40`; the card's RAM Base: `$0040 / $0070 / $00A0 / $00D0` (identifier: `06 32 35 36 6B 2B 2B` = `6,"256k++"`).
- `BASE+0` register select (read: the selected register) · `BASE+1` register data · `BASE+2` auto-increment (starts at 1) · `BASE+4/5/6` = second set (for interrupts).
- Write: `OUT (BASE+0),reg` → `OUT (BASE+1),val`. Read: `OUT (BASE+0),reg` → `IN A,(BASE+1)`.
- Memory: port `$02` (U2/U3), port `$03` (EXT on page 3) – for reaching the IO ROM and the RAM.

### 14.2 Register summary (details: chapter 8)
`$00–$1F` sprite X (lo,hi) · `$20–$3F` sprite Y · `$40` colour · `$50` phase · `$60` fg · `$70` enable · `$80` colormode · `$90/91` enable mask · `$92/93` fg mask · `$94/95` colormode mask · `$96/97` sp–sp collision (RO; reading $96 clears + ACK) · `$98/99` bg–sp collision (RO; reading $98 clears + ACK) · `$9A/9B` sp–sp IRQ mask · `$9C/9D` bg–sp IRQ mask · `$9E` sprite base (3 bits)
`$A0` video mode (0–3) · `$A1` screen base (×$400) · `$A2` color base (×$400) · `$A3` font base (×$800) · `$A4` bitmap base (×$8000, 2 bits) · `$A5/$A6` scroll (bits0–2 shift, bit7 wide border) · `$A7` border colour · `$A8` raster line (RO) · `$A9` maxY (2–240)
`$B0/$B1` U2/U3 fast page (0–15, $FF = TVC's own RAM; PSRAM → reads $10/$11) · `$B2/$B3` U2 PSRAM page lo/hi · `$B4/$B5` U3 PSRAM page lo/hi · `$B6` PSRAM MB (RO) · `$B7` IO ROM page (0/1)
`$C0` function start (→ $FF when done) · `$C1` param start · `$C2` result (RO) · `$C3/$C4` FW version · `$C5` drive (0 USB, 1 PSRAM, 2 Flash, 3 DSK; memory-mapped: $D810) · `$C6` multi-execute · `$C7` bitmap target (0–3, $FF) · `$C8/$C9/$CA` PSRAM/FLASH/DSK valid
`$D0` USB type (0 none, 1 mouse, 2 pendrive) · `$D1` buttons (1 left, 2 middle, 4 right) · `$D2/$D3` DX/DY · `$D4` not impl. · `$D5` mouse speed (3.5 bits, default $10) · `$D6` MSC cmd · `$E0…` vSID

### 14.3 Memory and paging
- Fast RAM 256 kB = 16 pages × 16 kB; PSRAM 8 MB = 512 pages; at start-up U2 = fast page 4, U3 = fast page 5.
- Video data (font, screen, bitmap, sprite) in the first 128 kB of fast RAM (exceptions: 5.6); default addresses: screen $000400, color $000800, font $001000, bitmap $008000, sprite $000000.
- Sprite: 24×21, 16 of them, phase = 64 bytes (2c) / 256 bytes (16c); the visible top left = (24;21); transparent colour = 8.
- PSRAM paging: write _HIGH, _LOW → reading back _LOW = the written value when ready; after paging `$B0/$B1` = $10/$11.

### 14.4 REG_FUNCTION_EXECUTE codes
| Code | Name | Code | Name |
|---|---|---|---|
| $00 | Clear_text_screen | $15 | Get_pen_color |
| $01 | Clear_bitmap_screen | $16 | Set_pen_color |
| $02 | Print_character_screen_code | $17 | Get_dot_color |
| $03 | Print_hex_byte | $18 | Set_dot_color |
| $04 | Print_hex_word | $19 | Draw_line |
| $05 | Print_string_screen_code | $1A | Draw_rectangle |
| $06 | Print_string_ascii | $1B | Fill_rectangle |
| $07 | Get_text_color | $1C | Draw_multi_line |
| $08 | Set_text_color | $1D | Scanline_flood_fill |
| $09 | Get_XY | $1E | Draw_ellipse |
| $0A | Set_XY | $1F | Fill_ellipse |
| $0B | Memory_move_short | $20 | Copy_image_block |
| $0C | Memory_move_full | $21 | Copy_sub_image |
| $0D | Memory_move_from_slow | $22 | Create_psram_drive |
| $0E | Memory_move_to_slow | $23 | Get_first_usable_psram_pos |
| $0F | Copy_dir_to_psram | $24 | Delete_psram_drive |
| $10 | Replace_pixel_color | $25 | Evaluate_math_expression |
| $11 | Memory_move_chunks_from_block | $26 | Fill_triangle_2c |
| $12 | Memory_move_chunks | $27 | Fill_box_2c |
| $13 | Mirror_sprite_phase | $28 | Scanline_flood_fill_2c |
| $14 | zx7Decompress | $29 | Memory_move_chunks_2increments |

File operations: $81 Open_file · $82 Close_file · $83 Read_file · $84 Write_file · $85 Open_dir · $86 Close_dir · $87 Read_dir · $88 Write_file_source · $89 Read_file_dest · $8A File_seek · $8B Getcwd · $8C Chdir · $8D Mkdir · $8E Delete · $8F Rename · $90 Getstat · $91 Sync · $92 Mount DSK · $93 Unmount DSK.
Undocumented codes: $2A–$80 and above $94 (the [PDF] says nothing about them; with `Multi_execute` an unknown code → retVal = $80+k).

### 14.5 RST $30 codes (DE = pointer; A = error code)
`$D6` GET_PWD · `$56` CH_DIR · `$57/$D7` OPEN_DIR · `$D8` READ_DIR (≥274 B buffer) · `$58` CLOSE_DIR · `$59/$D9` MK_DIR · `$5A/$DA` DELETE · `$5B/$DB` RENAME (2 consecutive TVC strings) · `$5C/$DC` SEEK_FILE (4 B position) · `$5D/$DD` GET_IOBASE (C) · `$5E/$DE` GET_MEMBASE (C) · `$5F` MOUNT DSK · `$DF` UNMOUNT DSK. Error codes: $FE no pendrive; $EE IO error (GET_PWD); $ED CH_DIR error; $F0/$EF/$F1 dir errors; $EF mk/del/rename/mount error; $E0/$E1 seek.

### 14.6 Error codes in summary
- `Memory_move_*`: $81 invalid block/runs out · $82 runs out of the block (short) / destination runs out (chunks) · $83 source runs out.
- `Copy_dir_to_psram`: $80 no PSRAM · $81 no pendrive · $8x–$9x fatfs+$80.
- File fns: error code+$80; $8A read-only drive (Write_file, Write_file_source).
- Graphics: 1 = y ≥ maxY (dot) / y off the screen (flood fill); 2 = flood fill memory overflow.
- `Create_psram_drive`: 255 too large; otherwise an LFS error code.
- `Multi_execute`: 0 = all OK; k = the k-th failed; $80+k = the k-th code unknown.
- Math: 0–11 (10.5).

### 14.7 Typical pitfalls
1. **For a function call the parameter area (U2/U3) must be in paged-in external RAM** (even for the parameterless `Clear_text_screen`) – otherwise an error.
2. Do not start two functions on top of each other; from an interrupt, the second port set cannot run a parallel function either. Wrong parameterisation → **Hardware Fault**.
3. Sprite/character attributes must be set **before the end of the left border of the previous row** (5.5).
4. Start reading the collision registers **with the _HIGH**; reading the _LOW clears the whole 16 bits and the IRQ.
5. Writing `REG_USB_MOUSE_SPEED` writes **to flash** (256 writes are safe, max 4094 between power-ons/power-offs).
6. `LOAD “directory/name”` does not change directory → not good for reload-type games.
7. The flash drive is read-only (SAVE does not work); flash and PSRAM file names are lower-case.
8. The last 2 kB of the IO ROM belongs to the card's system variables – do not use it.
9. Do not use it together with another RAM expander / another TVC256k++ or 2dfx card (hardware damage).
10. Reset: the TVC uses U2 at every reset → the contents there may change.

---

## 15. What the source does not document / contradictions

> In this chapter I **do not resolve** the contradictions – I only list them. `[PDF]` = the description by Sándor Vass; `[HTML]` = `TVC256K_Help.html`; `[TRU]` = `TRSE/TVC256K.tru`.

### 15.1 Contradictions

| # | Topic | Finding |
|---|---|---|
| 1 | **Math type codes** | [PDF] type list: UINT8 = **64**, INT16 = **65**, INT32 = **66**, TVC-FLOAT = **67**, FLOAT = **68**, VARREF = **69**; the [PDF]'s ADD/SUB/MUL/DIV examples, however, use **16/17**, the further examples (a, b, c, the SIN example) 64/65/68; the [TRU]: `MATH_TYPE_UINT8`=**16**, `INT16`=17, `INT32`=18, `TVCFLOAT`=19, `FLOAT`=20 (no VARREF); `GetMathResultType`: "16 = UINT8, 17 = INT16, 18 = INT32, 20 = FLOAT". |
| 2 | **Math – division by zero** | [PDF] operation list (DIV): "division by zero results in error code **11**"; the error-code list: **10** = division by zero, **11** = unknown two-parameter function call. |
| 3 | **Math – examples** | The text of the `(10 + 20) * (400 - 30)` example uses "20 40 +", the byte sequence uses `64 20 64 40 1 …` (the expression would be 10+20). The DIV example (`17 0 1 16 2 3 0`) ends with the code of MUL (3), the MUL example (`16 2 17 0 1 3 0`) with 3; the "DIV (4)" code does not appear. In the SIN example "9" stands in the place of SIN, but according to the list SIN = 10, SQRT = 9. |
| 4 | **Range of the cursor Y** | [PDF] `Get_XY`: Y = **0–23**; `Set_XY`: Y = **0–29**; screen RAM = 32×**30**. [HTML]/[TRU] likewise (GetCursorXY 0–23, SetCursorXY 0–29). |
| 5 | **Mouse speed** | [PDF]: **upper 3 bits integer, lower 5 bits fraction**, default $10 = 0.5×. [HTML] `SetMouseSpeed`: **upper 2 bits integer, lower 6 bits fraction**, default $10 (0.5×) – with a 2/6-bit split $10 would arithmetically be 16/64 = 0.25. Write count: [PDF] "256 times safe, at most 4094"; [HTML] "256 writes per session are safe". |
| 6 | **Write_file block size / drive** | [PDF] `Write_file`: max **1786** bytes (7×256−6), USB/PSRAM/DSK. [HTML] `WriteFile`: max **1534** bytes, "works only with the USB drive". |
| 7 | **Read-only-drive error code** | [PDF] `Write_file`, `Write_file_source`: **$8A**. [HTML] `WriteFileSource`: "Error **$83**=read-only drive". |
| 8 | **Directory/Mkdir/Delete drive** | [PDF]: `Mkdir`, `Delete`, `Rename` USB, PSRAM, DSK; [HTML] `MkDir`/`DelFile`: "USB drive only", [TRU] `RenameFile`: USB, PSRAM, DSK. |
| 9 | **Flash file size** | [PDF] TVC OS `READ_DIR`: with the flash drive max **2^31−1**; `Open_file`/`Read_dir` ($81/$87): flash max **2^30−1**. |
| 10 | **Directory attribute** | [PDF] TVC OS `READ_DIR`: with the PSRAM drive always **$00**, flash: **$00** (file) / **$10** (directory). [PDF] `Read_dir` ($87): in slowRAM only **$01** (file, readonly); flash: **$01** / **$10**. |
| 11 | **DSK writability / drive numbers** | [PDF]: "The DSK drive is writable and readable"; yet in the description of $C5 "if mounted from a readable file system, it is also writable", and for the file operations a footnote: writable only if the source is on the USB or PSRAM drive. [HTML] `MountDSK`: "as a read-only DSK drive"; `SetDriveSelect`/`SetDrive` only 0–2 (no DSK = 3); `SetDriveSelect` default "2 (Flash)", whereas according to the [PDF] at start-up it is USB (if there is a pendrive), otherwise Flash. |
| 12 | **Bitmap target register ($C7)** | [PDF]: values $00–$03 and $FF; [HTML]/[TRU]: "$00..$1F = 32 kB steps in FastRAM, $FF = direct mode". |
| 13 | **Error bit in the function return value** | [PDF] 10.1: "the upper bit ($80) of the return value shows whether an error occurred"; yet several functions give an error code **below $80** (Get/Set_dot_color 1; flood fill 1, 2; math 1–11; Create_psram_drive 255; Multi_execute k). [TRU] `GetFunctionResult`: "non-zero with bit7 set = error code". |
| 14 | **Function code range** | [HTML] `ExecFunction`: "FuncCode: $00 – **$91**"; the highest code in the [PDF] is **$93** (Unmount DSK). |
| 15 | **Mirror_sprite_phase** | [PDF]: color_mode 0 = 2c, non-0 = 16c; flip_mode 0 = horizontal, non-0 = vertical. [HTML] `MirrorSpritePhase`: Is16Color "0 / **1**", FlipMode "0 / **1**" (the `…Ex` variant "non-0"). |
| 16 | **Bit 23 of the address (ReadFileDest)** | [PDF]/[HTML]: **bit 23** of the destination/source address selects the PSRAM; the code of the [TRU] `ReadFileDest` sets the 3rd address byte **fixed to 1** ("DestBlock = 1 (FastRAM 4. lap = $010000)"), with a 16-bit `DestAddr`. |
| 17 | **Address ranges** | [PDF]: `Memory_move_from_slow` destination "$000000 – $100000" and `Memory_move_to_slow` source "$000000 – $100000" **within the 256 kB fast RAM**; `Replace_pixel_color` "$000000 – $0FFFFF"; 256 kB = $040000, and elsewhere (`Memory_move_full`, `Write_file_source`) the limit is $0003FFFF. |
| 18 | **128 kB limit** | [PDF]: the graphic elements come from the **first 128 kB** of fast RAM ("mostly"); but with font base $3F the 16-colour font is $1F800–$21800, and page 7 + 16-colour sprites $01C000–$02C000 – these are above 128 kB. |
| 19 | **Versions** | [PDF] cover 2026.10.17; file name 20261101; content: v0.25 (or later). [HTML] title "v0.24", header "Firmware v0.25 (2026.11.01)". [TRU] header: "2026.09.03 (Firmware v0.22 support)". Of the [HTML]'s 171 entries **23** are not in the repo's [TRU] file (see 12.). |
| 20 | **Collision of RST $30 codes** | According to the [RST] table, in the base TVC **$D6, $D7, $D8** are the floppy file pointer setting, **$D9, $DA, $DB** are the CLI/FISH call (floppy). The [PDF] uses the same codes (`GET_PWD` $D6, `OPEN_DIR` $57/**$D7**, `READ_DIR` $D8, `MK_DIR` $59/**$D9**, `DELETE` $5A/**$DA**, `RENAME` $5B/**$DB**). The [PDF] does not discuss this (it only says that the card works correctly if there is no other file IO card to its right). |
| 21 | **Code pairs ($57/$D7 etc.)** | The [PDF] writes two kinds of codes (e.g. `OPEN_DIR - $57/$D7`), without explaining their meaning; the [TRU] uses the $5x variant in the `OS_*` calls (except $D6, $D8, $DF). |
| 22 | **Parameters of Fill_box_2c / Fill_triangle_2c** | The INPUT list of `Fill_box_2c` lists `x, y (4)`, `w, h (2)`, `two_colors` is not separately in the list (the text mentions it). `Fill_triangle_2c` `x0, y0, x1, y1, x2, y2 (6)` – the "(6)" does not match 3 × 2 × 16 bit = 12 bytes (the text: "signed, 16-bit"). |
| 23 | **Print_string_ascii codes** | `$80–$87` are 8 codes, but 9 letters are listed (Á…Ű); likewise `$90–$97`. |
| 24 | **DrawRect width/height** | [PDF] `Draw_rectangle`: `w`, `h` 8-bit; [HTML] `DrawRect(X1, Y1, RectW, RectH : integer)`: "in bytes/pixels" (the TRSE `RectW`/`RectH` are of integer type). |
| 25 | **GetOpenFileSize** | [HTML]: returns only the **16-bit** size from address $8004..$8005; the `file_size` field of the [PDF] `Open_file` is 4 bytes. |
| 26 | **Typos in the [PDF]** | "IRBG" (instead of IRGB, bitmap mode), "REG_FUNCTION_SELECT" (instead of EXECUTE, at the file operations), "PPREG_MEMORY_MAP_8M_P2_HIGH", "terVal" (retVal), "read_bytres", the colour parameter missing from the description of "Set_dot_color" (it uses the pen colour). |

### 15.2 Not documented in the sources

- The **layout and meaning of the vSID registers** (the [PDF] refers to the internet); the explicit formula for the offset counted from $E0 (the [TRU] confirms: SID reg *n* = $E0+*n*, ⚠ the [PDF] does not state it).
- The **nibble order** of bitmap mode (which nibble is the left pixel).
- Details of **interrupt delivery**: the sprite-collision "interrupt" is generated in the Z80 at the start of the lower border, but the IRQ mode/vector/enabling details are not described.
- The **exact timing** of bits cleared / values normalised "after a short time"; the time demand of paging in.
- The **complete command list** of the EXT CLI (the [PDF] mentions `HELP`), the drive letters of `DS` for PSRAM and DSK, the meaning of `X`, the names of the mount/unmount CLI commands.
- The **fatfs / little_fs error codes** (the [PDF] explicitly does not discuss them).
- The **parameter length** of the `size_in_blocks` parameter of `Create_psram_drive`; the retVal of the functions `Draw_rectangle`, `Fill_rectangle`, `Fill_ellipse`, `Copy_sub_image`, `Fill_triangle_2c`, `Fill_box_2c`, `Replace_pixel_color`.
- The **function codes $2A–$80**.
- The exact layout of the **IO RAM** (upper 2 kB of the IO ROM) for the card's own 256-byte variable area.
- The use of **REG_USB_MSC_CMD** is, according to the [PDF], "strongly limited", the input/output are designated by the addresses $D900/$DA00; there are no detailed parameter lists, they are identical to the parameterisation of the fns in 10.7.
- The **17 entries without description** in the HTML (see 12.): `MapCardMemory`, `UnmapCardMemory`, `ReadCardByte`, `WriteCardByte`, `FillRect2C`, `GetDirEntryNamePtr/Attrib/Size/SizeHigh`, `GetStatSizeHigh`, `SetRegisterIncrement(Sec)`, `GetUsbStatus`, `IsUsbMouseConnected`, `IsUsbDriveConnected`, `GetMouseWheel`, `CopyDirToPSRAMEx` – I do not invent behaviour from their names.
- The way of access **from BASIC** (the [PDF] only says that from BASIC there is generally no need to wait for register processing; there is no concrete BASIC example).
- The **TVC-FLOAT** format (the [PDF] refers to page 29 (16.) of `tvc64k_plus.pdf`).

### 15.3 Acknowledgements ([PDF])

At the end of the [PDF] the author (Sándor Vass, 2026) thanks Zoltán Kollár (sprite card, inspiration), his family, Lóránt Mikus (advice, help), the TVC community, and Róbert Kis (proofreading).
