# Videoton TV-Computer (TVC) – BASIC programming
## AI study material: the TVC BASIC language, graphics, sound, memory, machine-code links

> **Purpose.** This document is written so that an AI (or a programmer) can **write working TVC-BASIC programs** for the Videoton TV-Computer.
> **Principle.** Every statement comes from the documents of the `tvcdoc` repo (source key below). Where the sources **contradict** each other, `⚠ CONTRADICTION` is shown (and collected in chapter 14); where something is **not documented**, this is stated (chapter 16). My own derivations are marked `(derived)`.
> **Language.** English translation of the Hungarian original; the BASIC keywords and the names of the system variables are the originals.
> **Companion document.** For the assembly side (ports, paging, video memory, RST 30H calls) see `TVC_Assembly_Programozas_AI_tananyag.md` (English: `en/TVC_Assembly_Programming_AI_study_material_EN.md`). This document repeats from it only what is needed for access from BASIC (POKE/PEEK/OUT/IN/USR/EXT).

> **Example programs.** BASIC listings: `csupajatektvc.md`, `tvcbiblia.md`. Commented sources of larger, pure BASIC games (with hardware scrolling and music) are in the external Fast&Force repo: [sources/Kulso_forrasok.md](../../sources/Kulso_forrasok.md) (Hungarian). `tvcbiblia.md` and the other books are scans, so the listings may contain recognition errors.

---

## 0. Source key

| Tag | File in the repo | What I use it for |
|---|---|---|
| **[BSEG]** | `basicprogramozasisegedlet.md` | The official reference of the BASIC language (commands, statements, functions, memory, data representation, USR/EXT) – **the most important source** |
| **[KEZ]** | `kezelesiutmutato.md` | User manual (editing, colours, graphics, sound, BASIC rules, error messages, colour table, sound table) |
| **[PLUS]** | `tvc64k_plus.md` | The 64k+ machine and the BASIC 1.3 / 2.0 changes, token table, error codes, system variables (Hungarian) |
| **[B20]** | `tv_computer_basic_200_en.md` | English-language description of BASIC 2.0 (IS Systems Ltd., 1987), the internal RST 18H functions |
| **[TB]** | `tvc_basic.md` | "TVC BASIC" exercise collection (textbook) |
| **[BIBL]** | `tvcbiblia.md` | "TVC Bible" – collection of example programs (TAB, AT, slicing, logical values, RND etc.) |
| **[ROM-K]** | `Kaszanyiczki Laszlo - A Videoton TV-Computer ROM listaja.md` | The ROM listing (error message table) |
| **[OS]** | `operaciosrendszer.md` | Operating system book (LOMEM/VLOMEM, EXT examples) |
| **[KISS]** | `Kiss_Andras_…_elso_resz.md` | Commissioning and basic commands (error messages, LOAD/RUN) |
| **[ASM]** | `ai_tananyag/TVC_Assembly_Programozas_AI_tananyag.md` | The companion document |

---

## 1. How is TVC BASIC different from most 8-bit BASICs (e.g. ZX Spectrum, Commodore, MSX)?

This list is the most common source of mistakes – an AI must know these first. (The properties listed come from the sources; the comparative remarks about other machines are **my own knowledge**, not the documents' – these are marked "non-source".)

1. **Line numbers 1–9999**, a line is at most **250 characters**, several statements separated by `:`. [BSEG][KEZ]
2. **No `LEFT$`/`RIGHT$`/`MID$`**: strings are handled by **slicing**: `A$(5:7)`, `A$(:3)`, `A$(4:)`, `A$(6)`. The first element of a string has index **1**; array indices start at **0**. Concatenation: **`&`** (not `+`). [KEZ 6]
3. **A string variable is at most 18 characters by default!** For longer ones `DIM A$*46` is needed (string constants are at most 254 characters). If exceeded, an `Overflow` error occurs. [BSEG][KEZ]
4. **Keywords are turned into 1-byte tokens when the program is stored**; a variable name **may not begin with a keyword** (but may contain one). Upper and lower case are equivalent (lower case is converted to upper case). [KEZ 3, 6]
5. **After `PRINT AT row,column:` and `PRINT USING …:` a COLON** is required (not a comma!): `PRINT AT 2,3:"TERÜLET:";`. Also in the form `PRINT USING "##.#":A` with a colon. [KEZ 6/12]
6. **A colon must be put before `ELSE`**: `IF A<0 THEN PRINT "neg": ELSE PRINT "not neg"`. [KEZ 6/11][BSEG]
7. **Graphics: `PLOT` with logical coordinates (1024 × 960), origin BOTTOM LEFT** (0,0), independent of the GRAPHICS mode. The "pen" concept: `,` = pen up, `;` = pen down (line drawing). [BSEG][KEZ]
8. **Three graphics modes** `GRAPHICS 2 / 4 / 16` (2, 4 or 16 colours; 512/256/128 pixels per line, always 240 lines, 24 character rows); **default: `GRAPHICS 4`**. `GRAPHICS` clears the screen and resets the colours. [BSEG][KEZ]
9. **Colours: palette.** In 2/4-colour mode `SET PALETTE` selects the current 2/4 from the 16 colours; `SET INK`/`SET PAPER` give the **index** of these (in 16-colour mode the index of the 16 colours). `SET BORDER` always expects a **palette code**. The palette code is **not** the index (e.g. green = index 12, palette code 80). [BSEG][KEZ]
10. **No `INK`/`PAPER`/`BRIGHT` attribute blocks** (non-source: unlike the ZX Spectrum): the screen is a bitmap, characters are drawn into an 8×10 cell with the current INK/PAPER colour. [KEZ]
11. **Logical true = −1**, false = 0; `IF` treats any non-zero value as true. [BSEG][BIBL]
12. **Arithmetic: 12-digit BCD**, variables store numbers rounded to 10 digits (not binary floating point). [KEZ 6/10][BSEG]
13. **Peripherals with `#n`** (0 screen, 1 keyboard, 2 editor, 3 sound, 4 printer, 5 cassette, 6 expansion card) – `PRINT #5:…`, `INPUT #5:…`, `OPEN`/`CLOSE`. [BSEG]
14. **`SOUND PITCH/VOLUME/DURATION`**: the frequency of the sound is `195312.5/(4096−PITCH)`; 1 channel. [KEZ 5]
15. **In BASIC the video memory is reachable for `POKE`/`PEEK` at the real address + 16384** (start address 49152). [KEZ 4.1]
16. **Machine code:** `USR(address[,value])` and `EXT n,hl,de,bc` (from `USRTAB`), `LOMEM` to move the BASIC program upward. [BSEG]
17. **The keyword set is closed and small** (full list: 15.4): it does not contain e.g. `LEFT$/RIGHT$/MID$`, `WHILE`, `REPEAT` – the list does not include them, so do not use them. Circle/ellipse, rectangle, polygon exist only from 2.0 (`PLOT ELLIPSE/RECTANGLE/POLYGON`).

---

## 2. Basic elements of the language

### 2.1 Program structure

```
line number   statement[:statement…]   [REM comment]
```
- Line number: **1–9999** (mandatory). Numbering in steps of five or ten is recommended to allow insertion. [BSEG]
- In memory the lines are in ascending line-number order. [BSEG]
- Statements are separated by `:`. After `REM` no further statement can follow on the same line. [BSEG] The BASIC 2.0 document mentions `:`, a `!` comment and the end of line as statement terminators; in the known examples `!` is a line comment (e.g. `100 PRINT … ! fast scale`). [B20 C][BSEG SOUND] The exact syntax of `!` is not described separately.
- In direct (command) mode a line without a line number is executed immediately; a line starting with a number is stored as a program line. Most statements can be used both as commands and in programs. [KEZ 3][BSEG]
- Messages: `ok` – ready; `Searching`, `Found:`, `Reading:` – cassette handling. [KEZ][KISS]

### 2.2 Constants
- Numeric: largest `0.999999999E+63`, smallest `0.1E-63` (after E the exponent). [BSEG]
- String: in quotes, at most **254** characters. In `LET` the quotes are mandatory; in `DATA` and `INPUT` they can mostly be omitted. [BSEG]
- A string constant may contain letters, digits, punctuation, box-drawing and user characters. [BSEG]

### 2.3 Variables
- The name may be of any length; the first character is a letter; it may contain upper/lower case letters, digits, the punctuation `? [ \ ] _ .` [BSEG] ([KEZ 6/4]: the characters `?`, `[`, `\`, `]`, `_` and the **characters with codes 128…159** – the Hungarian accented letters and box-drawing characters; [BSEG] also lists the `.`). A variable name may not begin with a BASIC keyword; it must be separated by a space from a following number or keyword. [KEZ]
- **Type:** the name of a string variable ends with `$`; a numeric variable has no type sign. **Types cannot be defined.** [BSEG][KEZ]
- Before assignment the value of a numeric variable is 0. [KEZ]
- **Default string length: 18 characters.** Dimensioning: `DIM A$*46`, `DIM B$(2,3)*36` (element length 1…254). [BSEG][KEZ]
- Array: `DIM T(4,4)` – the array index starts at **0** in every dimension; with DIM numeric elements are set to 0 and strings to the empty string; dimensioning twice gives `*** Variable declared twice`. An array must be dimensioned before use. [BSEG]
- `RUN` clears the variables and function definitions in the symbol table (so it matters whether the program is started from the beginning or with `RUN line`). [BSEG]

### 2.4 Operators and precedence (from higher to lower)

| Level | Operator |
|---|---|
| 1 | `( )` |
| 2 | `^` (exponentiation) |
| 3 | `*  /` |
| 4 | `+  -` |
| 5 | `=  <>  <  <=  >  >=` |
| 6 | `NOT` (bitwise) |
| 7 | `AND` (bitwise) |
| 8 | `OR  XOR` (bitwise) |

At the same level left to right. Examples [BSEG]: `PRINT 2+3*5` → 17; `PRINT (2+3)*5` → 25; `PRINT 20-2*9+4/2*3` → 8; `PRINT 2<3` → −1; `PRINT 3<2` → 0; `PRINT 100 OR (1<2)` → −1.
- Multiple assignment (`LET A=B=C=2`) is **not allowed**. [BSEG] (But `C=A=B` is an assignment of a relation: `C` = the logical value of the relation, −1/0. [BIBL])
- In comparisons the length of the string does **not** count from **1.3** (the string "ABC" is less than "BC"); 2.0 decides the type of the expression only after parsing the relational terms, so `PRINT "ABC"<"BC"` is valid. [PLUS][B20]
- Replacement of missing mathematical functions: see 15.5.

### 2.5 Peripherals (device numbers)

| # | Device | # | Device |
|---|---|---|---|
| 0 | screen (video) | 4 | parallel printer |
| 1 | keyboard | 5 | cassette recorder (default) |
| 2 | editor | 6 | expansion card |
| 3 | sound generator | | |

Reference: `#number`. [BSEG][KEZ 6/14] `AT` and `TAB` are effective only for peripherals 0, 2, 6. [BSEG]

---

## 3. Editing, keyboard, screen editor [KEZ 2]

- The "Screen Editor" handles the screen: **any line visible on the screen can be reached with the cursor, modified, and then stored/executed again with `RETURN`**. `RETURN` always takes the **entire logical line** into account (logical line length 250), even if it consists of several physical lines. A modification takes effect only when `RETURN` is pressed.
- At power-on: 24 rows × 32 characters, green on black background; with the colour switch in the black-and-white position, white. (The colour/white base colour is kept after RESET too.)
- Cursor: a blinking rectangle; an inverse **S** (SHIFT LOCK), **C** (CAPS LOCK), **A** (ALT LOCK) cursor shows the LOCK state.

| Function | Key / code |
|---|---|
| Cursor movement | built-in joystick, or CTRL+D right, CTRL+S left, CTRL+E up, CTRL+X down |
| `DEL` (delete character to the left) | DEL or CTRL+H |
| `DC` (delete the character at the cursor) | SHIFT+DEL or CTRL+G |
| `INS` (insert) | INS or CTRL+V |
| `TAB` | CTRL+I (tab positions: 16 chars/row: 1, 9; 32: 1, 9, 17, 25; 64: 1, 9 … 57) |
| `IL` (insert line) | CTRL+N |
| `DL` (delete line) | CTRL+Y |
| `CEL` (clear to end of line) | CTRL+K |
| `RETURN` | RETURN or CTRL+M |
| Interrupt program (STOP) | CTRL+ESC |
| Suspend output | CTRL+P (any key continues) |

- **LOCK:** LOCK+SHIFT = SHIFT LOCK (capital instead of lower case, punctuation instead of digits); LOCK+CTRL = CAPS LOCK (only letters are capital); LOCK+ALT = ALT LOCK; LOCK alone cancels. The SHIFT/CTRL/ALT modifier must be pressed **before** the key to be modified.
- **CTRL**: line-drawing (box) characters, part of the user-definable characters; **ALT**: the majority of the definable characters. Full key→code table: [ASM] 15.A and [KEZ] Appendix.
- **Autorepeat:** `SET DELAY n` (delay before repeat starts = n/50 s), `SET RATE n` (repeat interval = n/50 s). Default: `SET DELAY 30`, `SET RATE 3` (0.6 s wait, 16.7 Hz). [KEZ 2.2.3]
- **BASIC 2.0 function keys:** LOCK + digit key → the string of `FKEY` (see 10.3).
- A faulty line after `RETURN`: an error message + the faulty line is written back for correction.

---

## 4. Commands and statements – full reference

Notation: `[ ]` optional, `…` repeatable; `peripheral` = `#n`. Source if not marked: [BSEG].

### 4.1 Program handling

| Statement | Form and effect |
|---|---|
| **NEW** | Deletes the program (and switches `TRACE` off). Can also be used in a program. |
| **RUN** | `RUN` / `RUN line` – starts at the lowest line number / at the first statement of the given line. Clears the variables and function definitions. |
| **LIST** | `LIST` / `LIST segments` / `LIST peripheral:` / `LIST peripheral: segments`. Segment: `50`, `100-200`, `-30` (from the beginning to 30), `600-` (from 600 to the end); several separated by commas: `LIST 50, 100-200`. CTRL+P suspends. [BSEG][TB] |
| **LLIST** | like LIST, but without a peripheral to the printer |
| **DELETE** | `DELETE 100`, `DELETE 100-200`, `DELETE 100-200,540,600-`. CTRL+ESC interrupts it. |
| **TRACE** | `TRACE ON` / `TRACE OFF` / `TRACE peripheral: ON`; prints the numbers of the executed lines (to the screen by default). For debugging `STOP`/`PRINT` are also recommended. |
| **CONTINUE** | Continues a program interrupted with `STOP` or CTRL+ESC. **Cannot be used** if the program stopped because of a syntax/semantic error; if it was modified after the interruption; if `END` or `DELETE` stopped it. (The 2.0 extension: 10.4.) |
| **STOP** | Interrupts the program (`*** STOP at line n`), returns to command mode; can be continued with `CONTINUE`. |
| **END** | The logical end of the program. If the logical end is the physical end, it is not needed. |
| **REM** | Comment (transparent to program execution). |
| **CLS** | Clears the screen (to the `SET PAPER` colour), moves the cursor to the top left. **Does not change mode** (`GRAPHICS` does). [BSEG][BIBL] |

### 4.2 Assignment, data

- **LET** `variable = expression` / `array element = expression` / `substring = string expression`. The word `LET` may be omitted. Rules for substring assignment: see chapter 5.
- **DATA** `constant[,constant…]`; **READ** `variable[,variable…]`; **RESTORE** / `RESTORE line` (sets the read pointer to the first datum / to the DATA of the given line; there must be a DATA there). The DATAs form a single logical chain. A string constant must be put in quotes if it contains a comma, an exclamation mark or a colon, or starts with a space. When the data run out: `*** No DATA`. **A number can be read into a string variable** (it behaves as a string); **a string cannot be read into a numeric variable** (error). [BSEG][BIBL]
- **DIM** – see 2.3.
- **DEF** `FNname(parameter) = expression` – user function (numeric or string). It must be defined before its first call; **it cannot be recursive**. The formal parameter may freely be used for other purposes elsewhere in the program. Example: `DEF FNC(Y)=SIN(2*Y+Y/3)`, call `PRINT FNC(A)`. [BSEG]

### 4.3 Flow control

- **GOTO** `line`; **GOSUB** `line` / **RETURN** – nesting depth is arbitrary, recursion is allowed (if there is a condition that stops it); `RETURN` without GOSUB: `*** No GOSUB`. According to the source GOTO is slow (because of the interpreter's structure), use a subroutine where possible.
- **IF** `condition THEN statement(s) or line` [`: ELSE statement(s) or line`] – true = −1, false = 0; **the statement after THEN should not be another IF-THEN-ELSE**, because when nested only the first ELSE is effective. A colon before `ELSE`! [BSEG]
- **ON** `expression GOTO line1[,line2…] [:ELSE statement or line]`, or `ON expression GOSUB …`. If the expression is 0 or greater than the number of list items, the ELSE branch (in its absence the statement after ON) follows. Example: `50 ON C GOTO 60,70,80:ELSE PRINT "Wrong number:":GOTO 40`.
- **FOR** `v=start TO end [STEP step]` / **NEXT** [`v[,v…]`]. The loop **runs at least once**, regardless of the given values. Default step +1, it may be negative. One `NEXT` can close several nested loops (`NEXT J,I`). A loop can be left with a transfer of control; the loop variable can be modified in the body. `NEXT` can also be used without a parameter. `NEXT` without FOR: `*** No FOR`. [BSEG][KEZ]

### 4.4 Input/output

**PRINT** `[parameters:] [expression [separator [expression]]…]`, where the parameters (separated by commas) can be: `peripheral`, `AT row,column`, `USING format string`; separator: `,` `;` `TAB(position)`. [BSEG]
- Output at the current cursor position. `;` – directly one after the other; `,` – to the next **8-character** tab field; `TAB(n)` – the n-th position in the row (an **absolute** position, works backwards too; not effective for the printer; the positions of `TAB` and `AT` **start at 1** [KEZ 6/13]). With a trailing `,` or `;` the next PRINT/INPUT continues at the same place, otherwise a new line. A parameterless `PRINT` moves to the start of the next line. A `PRINT` after `INPUT` always starts at the beginning of a new line. [BSEG]
- **Rows/columns:** 24 rows; columns: GRAPHICS 2: 64/row, GRAPHICS 4: 32/row, GRAPHICS 16: 16/row. [BSEG] Examples [BIBL]: `PRINT AT 20,5:"a"`, `PRINT AT 24,6:"…"`; in GRAPHICS 4 `AT 20,32` and `TAB(32)` mean the edge of the row (reaching the permitted maximum – 32 / 64 / 16 columns – with TAB also causes a line break).
- **PRINT USING** formats [BSEG] (the `_` in the original notation means a space – **interpretation** from the examples):

| Statement | Image |
|---|---|
| `PRINT USING "###.###":1` | `␣␣1.000` |
| `PRINT USING "###.###^^^^":1` | `100.000E-02` |
| `PRINT USING "$##":1` | `␣$1` |
| `PRINT USING "+## Ft":1` | `␣+1␣Ft` |
| `PRINT USING "-##":1` | `␣␣1` |
| `PRINT USING "*###.###":1` | `***1.000` |
| `PRINT USING "%###.###":1` | `0001.000` |
| `PRINT USING "N=## K=##":1,2` | `N=␣1␣K=␣2` |
| `PRINT USING "##,###,###":1E7` | `␣1,000,000` ⚠ (the image appears like this in the source) |
| `PRINT USING "<######":"BASIC"` | `BASIC␣␣` (left-aligned) |
| `PRINT USING ">######":"BASIC"` | `␣␣BASIC` (right-aligned) |
| `PRINT USING "#######":"BASIC"` | `␣BASIC␣` (centred) |

  From 2.0 `PRINT USING` **rounds**. [B20][PLUS] Display of numbers, e.g.: `PRINT LOG(3^0.28)` → `.3076114400` (10 significant digits). [KEZ 3.1]
- **Writing to a file:** `OPEN #5:OUTPUT "ADAT"` … `PRINT #5:A,B,C$` … `CLOSE #5:OUTPUT`. [BSEG]
- **LPRINT** – like PRINT, but without a peripheral to the printer. `PRINT #4:…` ≡ `LPRINT …`; `PRINT …` ≡ `LPRINT #2:…`.
- **INPUT** `INPUT` / `INPUT v[,v…]` / `INPUT PROMPT stringexpr: v[,v…]` / `INPUT peripheral: v[,v…]`. From the keyboard it is terminated by `RETURN`. For numeric input: digits, `+`, `−`, decimal point, `E`; for strings it accepts characters with codes **32–223**; quotes are needed only if a leading space, exclamation mark or comma occurs. **A wrong format does not cause an error**: a numeric variable gets 0, a string `""`; if there are fewer data than variables, the rest likewise. Without a variable it just waits for `RETURN`. The maximum string that can be entered is **254** characters (from 1.3; before that 251). CTRL+ESC interrupts it, `CONTINUE` continues. Example: `INPUT PROMPT "DATUM (EV, HONAP, NAP) :":E,H$,N` – **a colon follows the PROMPT text**. [BSEG][PLUS][KEZ 6/12]
- **INKEY$** (function): the character last typed on the keyboard and not yet read, or `""`. It does not wait, does not display, accepts every code. Waiting loop: `40 A$=INKEY$:IF A$="" THEN 40`.
- **GET** / `GET string variable` / `GET peripheral: string variable`: reads one character (keyboard: codes 0…255; the implicit peripheral is the keyboard; at the end of a file `""`). Without a variable (`GET`) it waits for a key press. [BSEG]
- **Blinking cursor** during INKEY$/GET in BASIC 2.0: `POKE BLINK,255` (BLINK = 3762 = 0EB2H) before, then `POKE BLINK,0`. [B20][PLUS] (⚠ address: see 14.)

### 4.5 Graphics, colour (in detail in chapter 7)

- **GRAPHICS** `2 | 4 | 16`
- **PLOT** `x,y pen-control …` [`,PAINT`] – from 2.0: relative coordinates, `RECTANGLE`, `POLYGON`, `ELLIPSE`
- **SET** `PALETTE | INK | PAPER | BORDER | STYLE | MODE | CHARACTER | RATE | DELAY …`

### 4.6 Sound

**SOUND** `[;] [PITCH expr] [,VOLUME expr] [,DURATION expr] […further sounds…]` – in detail in chapter 8.

### 4.7 Mass storage and machine code

- **OPEN** `OPEN filename` / `OPEN i-o direction filename` / `OPEN peripheral: i-o direction filename`, where the direction is `INPUT` or `OUTPUT` (default: reading); the peripheral is needed only if it is not 5 (cassette). Example: `OPEN OUTPUT "ADATOK"` … `PRINT#5:I` … `CLOSE OUTPUT`; `OPEN "ADATOK"` … `INPUT#5:A` … `CLOSE`.
- **CLOSE** `CLOSE` / `CLOSE i-o direction` / `CLOSE peripheral: i-o direction`. (`CLOSE` ≡ `CLOSE INPUT` on the cassette.)
- **LOAD** `LOAD` / `LOAD filename` / `LOAD peripheral:filename` – the program name is at most **16** characters; without a name it loads the first program found. Before loading the program and the symbol table are cleared. Implicit peripheral: cassette/disk. A non-existent peripheral gives an error and closes all open files.
- **SAVE** `SAVE filename` / `SAVE peripheral: filename` – saves the program in the internal format.
- **VERIFY** `VERIFY` / `VERIFY filename` / `VERIFY peripheral: filename` – compares the program in memory with the file; recommended after every save.
- **Autostart:** if before saving the `AUTO` system variable (5895, 1707H) is set to 255, the program starts by itself after loading. [BSEG] (Not to be confused with the 2.0 `AUTO` command!)
- **EXT** `EXT n[,hl[,de[,bc]]]` – see chapter 12. **LOMEM** `LOMEM expression` – see chapter 12.
- **OUT** `OUT port,value` (both 1 byte); **IN(port)** function; **POKE** `POKE address,value`; **PEEK(address)**. A wrong port/value can disturb the operation of the system (even program loss). Typical uses of POKE are placing machine code and modifying BASIC system variables.
- **FREE** – the number of free RAM bytes; **VARPTR(x)** / `VARPTR(x$)` – the memory address of the variable (the type is in the `TYPE` = 5896 system variable); after modifying the program the addresses of the variables may change; **VERNUM** – the identification number of BASIC (the most significant digit is the version number, followed by the sub-version). [BSEG]

---

## 5. Strings

### 5.1 Slicing (instead of `LEFT$/MID$/RIGHT$`) [KEZ 6/8][TB][BIBL]
| Form | Meaning |
|---|---|
| `A$(5:7)` | the 5th–7th characters |
| `A$(:3)` | from the beginning to the 3rd character |
| `A$(4:)` | from the 4th to the end |
| `A$(6)` | the 6th character, as a slice |
| `A$(K:K+H-1)` | a slice of length H from K |
| `A$(LEN(A$)-H+1:)` | the last H characters [BIBL] |

The first element of a string has index **1**. A slice can also be on the left side of an assignment: `A$(5:7)="CDE"` replaces the slice. The replacement string may have a different length – the string is then reshaped (see the table). [KEZ][BSEG]

**Substring assignment and slice formation – rules** (`LET A$="123456"`; `m`, `n` are the slice limits) [BSEG]:

| Slice | `PRINT A$(…)` | A$ after `LET A$(…)="78"` | A$ after `LET A$(…)=""` |
|---|---|---|---|
| (3:4) | 34 | 127856 | 1256 |
| (2:5) | 2345 | 1786 | 16 |
| (3:3) | 3 | 1278456 | 12456 |
| (3:2000) | 3456 | 1278 | 12 |
| (:3) | 123 | 78456 | 456 |
| (4:) | 456 | 12378 | 123 |
| (1) | 1 | 7823456 | 23456 |
| (6) | 6 | 1234578 | 12345 |
| (0), (−10), (10) | empty string | 78123456 / 12345678 (for 10 it appends) | unchanged |

(Some rows of the table in the source were distorted in extraction; only the unambiguous rows are given here. In the (0)/(−10) rows the insertion goes to the beginning of the string; the (10) row appends to the end of the string – according to the table of the sources.)

### 5.2 Concatenation: `&`
`B$=A$(4:5)&A$(2)&A$(18)`; `INPUT PROMPT "Start"&I$:K`. [TB][BIBL] `+` is not string concatenation.

### 5.3 String functions
`LEN(x$)` (max. 254); `ORD(x$)` – the code of the first character; `CHR$(n)` (0…255; for a non-integer the integer part); `STR$(x)`; `VAL(x$)`; `STRING$(n,x)` / `STRING$(n,x$)` – n (0…254) identical characters (a code or the first character of the string); `INKEY$`; `HEX$`, `DEC` (2.0). Details in chapter 6.

### 5.4 Important remarks
- The length of a string variable is 18 by default – for longer ones `DIM`. An assignment that is too long causes `Overflow`. [KEZ 7]
- `READ A$` also accepts a number (as text); `READ A` gives an error for text. [BIBL]
- Number → string → length: `PRINT LEN(STR$(2^16))`; `STR$` gives the print image. [TB][BSEG]
- String comparison: from 1.3 the length is not taken into account; in 2.0 the `STRCMP` RAM hook can override it (see 10.7).

---

## 6. Functions [BSEG]

`X` is a numeric, `X$` a string expression.

| Function | Description |
|---|---|
| `ABS(x)` | absolute value |
| `ATN(x)` | arctangent in radians (−π/2…π/2); in degrees: `*180/PI` |
| `CHR$(x)` | the character with code `x` (0…255); 32…126: ordinary ASCII; also suitable for displaying user graphics characters |
| `COS(x)` | cosine (radians, `−1E12<x<1E12`, otherwise 0); from degrees: `*PI/180` |
| `EXP(x)` | e^x |
| `FREE` | number of free RAM bytes |
| `IN(x)` | the value of physical port `x` |
| `INKEY$` | see 4.4 |
| `INT(x)` | the largest integer that is ≤ x (`INT(9.87)`=9, `INT(−14.5)`=−15) |
| `LEN(x$)` | number of characters (max. 254) |
| `LOG(x)` | **natural** logarithm (`0<x≤0.999999999E63`) ⚠ [KEZ]: see 14. |
| `ORD(x$)` | code of the first character (ASCII) |
| `PEEK(x)` | content of the memory cell (**an address in the BASIC ROM area → reads video RAM**, see 7.8) |
| `PI` | 3.141592654 |
| `RND` / `RND(x)` | without a parameter: a pseudo-random number between 0 and 1; `RND(x)`: between 0 and x−1 (≡ `INT(RND*x)`, but faster). Smallest non-zero value `1/65536*x`, largest `65535/65536*x`; only 65535 different values, repetition occurs after 524287 values. |
| `SGN(x)` | −1, 0, +1 |
| `SIN(x)` | sine (radians) |
| `SQR(x)` | square root (`x<0`: error) |
| `STR$(x)` | the print image of `x` as a string |
| `STRING$(n,x)` | n identical characters |
| `TAN(x)` | tangent (radians) |
| `USR(x[,y])` | call of a machine-code subroutine (chapter 12) |
| `VAL(x$)` | number from a string: skips leading spaces; goes up to the first non-numeric character (`VAL("12e3")` is asked in [TB], the result is not given); if the first character is not a digit: 0. Examples: `VAL("-13+256")`=−13; `VAL("1985 március 1")`=1985; `VAL("PI*2")`=0 |
| `VARPTR(x)` | address of the variable |
| `VERNUM` | BASIC version number |
| `ERRLIN`, `ERRNUM`, `HEX$(x)`, `DEC(x$)` | only from 2.0 (chapter 10) |

**RANDOMIZE:** makes the starting value of the random sequence random; without it every `RUN` gives the same sequence. E.g.: `RANDOMIZE:FOR K=1 TO 10:PRINT RND(10);:NEXT`. Dice: `PRINT RND(6)+1`. [BSEG][BIBL]

---

## 7. The screen, graphics and colours from BASIC

### 7.1 Modes [BSEG][KEZ 4]

| `GRAPHICS` | Colours | Pixels/row | Characters/row | Character rows | Pixels vertically |
|---|---|---|---|---|---|
| `2` | 2 | 512 | 64 | 24 | 240 |
| `4` (**default**) | 4 | 256 | 32 | 24 | 240 |
| `16` | 16 (actually 15, because there are 2 blacks) | 128 | 16 | 24 | 240 |

- A character is **8 × 10** pixels. In all three modes 24 rows, 240 pixel rows.
- `GRAPHICS`: sets the mode, **clears the screen**, sets the palette to the default corresponding to the position of the colour switch. `CLS` only clears, it keeps the mode. [KEZ][BIBL]
- At power-on and on RESET `GRAPHICS 4`.
- Colours are visible only on a colour TV/monitor; otherwise shades of grey. The black-and-white position of the "colour switch" (readable from a program) affects the base colour.

### 7.2 PLOT – logical coordinates [BSEG][KEZ 4.3.1]

- The screen is divided **in every mode** into **1024 (x) × 960 (y)** logical points: `x` = 0…1023, `y` = 0…959. The corners: bottom left (0,0), top left (0,959), bottom right (1023,0), top right (1023,959). The centre of the screen is (511,479).
- The physical coordinate is obtained by division: vertically always **4**, horizontally **8 / 4 / 2** (16 / 4 / 2 colour mode: 128 / 256 / 512 pixels). Therefore a coordinate pair marks the same place in every mode. `PLOT` is indifferent to the "paper" colour, it does not colour the surroundings.
- **From BASIC 1.3 the coordinate conversion rounds** (before it truncated): in four-colour mode `PLOT X,0`: X=0,1 → first pixel, 2…5 → second, 6…9 → third etc. [PLUS 1.3/6]
- **Pen:** `PLOT x,y` marks a point; between coordinate pairs `,` = pen up (only puts a point at the end point / moves), `;` = pen down (draws a line between the start and end point). The `,`/`;` can also stand **before** the first pair and **after** the last (`PLOT ;200,700` – pen down, a line to the given point; `PLOT 330,750;` – marks and puts the pen down; `PLOT,` – the pen lifts at the current place). Between x and y within a pair a comma is always required.
- The drawing colour: `SET INK`; line pattern: `SET STYLE`; crossing: `SET MODE`.
- Examples [BSEG][KEZ]:
```tvc-basic
PLOT,100,200;600,200;600,600;100,600;100,200,700,200;1000,200;700,500;700,200
10 GRAPHICS 4
20 SET PAPER 0 : SET BORDER 4 : SET INK 3
30 PLOT 0,120:255,120
```
(the sine-curve example of [BSEG] uses physical-looking coordinates – see 15.1; **⚠ the colon form `PLOT 0,120:255,120` appears in the source, but the normal pen syntax is `;`; I quote it literally, unchecked**).
- **PAINT:** filling a closed shape: the pen (raised) must be brought **inside** the shape, then `PLOT x,y,PAINT` – it fills with the current **INK** colour. Example: `SET INK 2:PLOT,710,210,PAINT`; `PLOT 200,300;700,300;200,600;200,300` then `PLOT 250,350,PAINT`. (What happens if the pen is outside the shape the sources do not say – [TB] only poses it as a question.)
- **Error:** a non-existent pixel (a coordinate off the screen) → system error 249. It is therefore worth checking: `IF X>=0 AND X<=1023 AND Y>=0 AND Y<=959 THEN PLOT X,Y :ELSE PRINT "Does not point to the screen!"`. [BIBL]
- **BASIC 2.0 PLOT extensions:** see 10.5.

### 7.3 Colours, palette [BSEG][KEZ 4.1]

**Colour indices and palette codes** (the `INK`/`PAPER` index of the 16-colour mode and the code of `PALETTE`/`BORDER`):

| Index | Palette code | Colour | | Index | Palette code | Colour |
|---|---|---|---|---|---|---|
| 0 | 0 | black | | 8 | 64 | black |
| 1 | 1 | dark blue | | 9 | 65 | blue |
| 2 | 4 | dark red | | 10 | 68 | red |
| 3 | 5 | dark purple | | 11 | 69 | purple |
| 4 | 16 | dark green | | 12 | 80 | green |
| 5 | 17 | dark cyan | | 13 | 81 | cyan |
| 6 | 20 | dark yellow | | 14 | 84 | yellow |
| 7 | 21 | grey | | 15 | 85 | white |

**Bits of the palette code:** bit 6 (64) = bright (1) / dark (0) intensity; bit 4 (16) = **green**; bit 2 (4) = **red**; bit 0 (1) = **blue**. (Bits 128/32/8/2 are not used.) So `code = 64·I + 16·G + 4·R + B` (derived from the table; agrees with the formula `(I<<6)|(G<<4)|(R<<2)|B` of [ASM]). Relative signal amplitudes: 0.57 for the dark colours, 1.0 for the bright ones [KEZ colour table].

- `SET PALETTE k0,k1,k2,k3` (4-colour mode), `SET PALETTE k0,k1` (2-colour): specifies which palette code belongs to the index 0,1,(2,3). **Ineffective in 16-colour mode.** Missing codes are 0 (black).
- `SET INK n`: the writing/drawing colour; `SET PAPER n`: the background. In 16-colour mode `n` = 0…15 (the index above). In 4/2-colour mode **any** n is allowed, but the actual colour is `n MOD 4` / `n MOD 2` (e.g. in 4-colour mode 0,4,8,12 are the same). After `PAPER` a `CLS` is needed for it to take effect on the whole screen. The 8×10 cell of the characters takes the PAPER colour.
- `SET BORDER code`: the colour of the border; **always a palette code**, in every mode from the 16 colours (e.g. `SET BORDER 0` black, `16` dark green, `68` red).
- **Default values:** 4-colour mode: `SET PALETTE 0,80,68,65` (black, green, red, blue; colour switch in the "colour" position) or `SET PALETTE 0,85,80,68` (black, white, green, red; in the black-and-white position). 2-colour: `SET PALETTE 0,80` / `0,85`. For long typing [KEZ] recommends: `SET PALETTE 0,20,4,17` (black, dark yellow, dark red, dark cyan).
- `GRAPHICS` resets the palette to the default according to the position of the colour switch.
- Example for 16 colours: `FOR I=0 TO 15 : SET INK I : PRINT "VIDEOTON" : NEXT`.
- Example for 4 colours [TB]: `GRAPHICS 4 : SET PALETTE 0,80,68,85 : SET PAPER 2 : SET INK 3 : PRINT AT 14,15,"BASIC" : PLOT 450,400;610,400` ([TB] writes `PRINT AT 14,15,` here with a comma – ⚠ see 14.).
- Example [BIBL]: `SET PALETTE 0,84,65,85` (black, yellow, blue, white); `SET PAPER 3`; `CLS`; after that `SET INK 3` erases (draws with the background colour).

### 7.4 STYLE – line types [BSEG][KEZ 4.3.3]
`SET STYLE n`, n = 1…14. `STYLE 1` is the continuous line; the other numbers give differently dashed/dotted lines (the figures of the two sources differ from each other and are blurred, so I do not give the exact patterns; find out by trying). Used by PLOT; the 2.0 RECTANGLE/POLYGON also use the current style.

### 7.5 MODE – crossing mode [BSEG][KEZ 4.3.4]
`SET MODE n`: the resulting colour of two points of different colours falling into the same pixel is given by a bitwise logical operation on the **colour indices**:

| `n` | Operation |
|---|---|
| 0 | overwrite (the new colour replaces the old) |
| 1 | OR |
| 2 | AND (on a black = 0 background one cannot draw in mode 2) |
| 3 | XOR |

4-colour mode (0 black, 1 green, 2 red, 3 blue; calculated on indices): OR: green+red=blue (1|2=3); AND: green∧blue=green; XOR: green⊕red=blue, green⊕blue=red, red⊕blue=green; every colour XOR itself = black. [KEZ tables]
XOR drawing twice at the same place erases the drawing (derived). In 2.0 line drawing was changed so that the first pixel of the line is not drawn again – therefore polygons are correct in XOR mode too. [B20]

### 7.6 Characters: set and definition [KEZ 4.4]
- 192 kinds of characters at a time: **32…127**: 96 defined, not changeable; **128…159**: 32 redefinable (Hungarian accented letters, `[ ] \` etc.; **the three LOCK cursors also belong here**); **160…223**: 64 user characters (a space without definition).
- **`SET CHARACTER code,r1,r2,…,r10`**: a character is 10 rows × 8 dots; each row is a decimal number (bit 7 = leftmost dot, 1 = visible). Example: `SET CHARACTER 160,0,16,32,64,255,64,32,16,0,0` (left-pointing arrow); `PRINT CHR$(160)` or ALT+0 displays it. It is **not advisable to start at code 128** (the accented letters and the LOCK cursors disappear). [KEZ]
- In 2.0 the ROM dot matrix of characters below 80H is 9 bytes (the topmost row is always zero), in RAM it is unchanged 10 bytes. [PLUS]
- System error: 248 – character not definable.
- Example [BSEG]: `SET CHARACTER 129,255,195,195,255,24,24,30,30,16` – `PRINT CHR$(129)`.
- A warm RESET loses the redefined characters ([ASM] 9.4).

### 7.7 Text on the screen
- `PRINT AT row,column: "text"` (counted from 1 [KEZ 6/13]; a wrong cursor position is system error 246).
- `PRINT TAB(n)`; comma = 8-wide tab field; printing `CHR$(25)` on the screen is the **code of CTRL+Y (DL, delete line)** – the [BIBL] examples delete lines in a loop with it: `PRINT AT 2,0:"":FOR I=1 TO 14:PRINT CHR$(25);:NEXT` (I interpret the code from CTRL+Y = 25 – derived).
- Clearing a row from the left edge to the middle: `PRINT AT 10,1,STRING$(16," ")` ([TB], with a comma – ⚠ see 14.).
- Recolouring the whole screen: `SET PAPER n : CLS`.

### 7.8 Direct access to pixels – POKE / PEEK to the video memory
- The real (CPU) address of the video memory is `8000H…BFFFH` (the top left corner is 8000H). **This address is not reachable from BASIC; for POKE/PEEK the "actual address + 16384" must be used**: start address **49152**, the last pixels **64511**, end address **65535**. [KEZ 4.1] [BSEG] says the same: *if the address points into the BASIC ROM area, POKE/PEEK selects the video RAM.*
- One TV line always occupies **64 bytes** (128/256/512 pixels → 2/4/8 pixels/byte). The start address of a row: `49152 + 64·row` (row = 0…239); 240 rows = 15360 bytes (of the 16384 bytes 1024 are unused). (derived from the above)
- **Bit layout** (pixels increase from left to right) [KEZ 4.1]:
  - **16-colour mode:** bit7 = 1st pixel intensity, bit6 = 2nd pixel intensity, bit5 = 1st pixel green, bit4 = 2nd pixel green, bit3 = 1st pixel red, bit2 = 2nd pixel red, bit1 = 1st pixel blue, bit0 = 2nd pixel blue.
  - **4-colour mode:** bit7…4 = the **low** bit (weight 1) of the palette number of pixels 1…4, bit3…0 = the **high** bit (weight 2) of the palette number of pixels 1…4.
  - **2-colour mode:** bit7 = 1st pixel … bit0 = 8th pixel; 0 = palette register 0, 1 = palette register 1.
- In 16-colour mode three bits give the G, R, B colour, the fourth the intensity; in 4/2-colour mode the pixel bits give **the number of the palette register** (the contents of the registers are set by `SET PALETTE`).
- At power-on the OS clears/tests only the first 16 kB of the video memory; the contents of the other video pages of the 64k+ machine are initially random. [PLUS]
- BASIC's `PRINT`/`PLOT` display through the operating system's video driver; POKEing directly into the video memory is fast, but it does not know the text cursor/palette handling.

---

## 8. Sound [KEZ 5][BSEG][TB 2.6]

```tvc-basic
SOUND [;] [PITCH p] [,VOLUME v] [,DURATION d] [; further sound parameters …]
```
- **Frequency:** `f = 195312.5 / (4096 − PITCH)` Hz; hence `PITCH = 4096 − 195312.5/f`. **PITCH 0…4094** gives a sound, **4095 = no sound** (a pause between two sounds). [KEZ][BSEG]
- **VOLUME 0…15:** 0 = silence, 15 = maximum; default 7. [KEZ]
- **DURATION 0…255**, in 20 ms (1/50 s) steps (255 ≈ 5 s). **Default: ⚠ 50 (1 s) [KEZ] or 100 (2 s) [BSEG][TB]** – see 14.; to be safe always give `DURATION`.
- **PITCH default 3349** (middle C, 261.43 Hz). [KEZ][BSEG]
- **`SOUND ;`** (a semicolon in the statement): the new sound starts after the previous one has finished; without a semicolon the new sound **interrupts** the old one. Several sounds can be given in one statement by repeating the parameters: `SOUND PITCH 3652; PITCH 3723` (normal A, then upper C); instead of a missing parameter it uses the corresponding parameter of the previous sound. [KEZ][BSEG] According to [TB] a **comma** only changes the parameter, a **semicolon** starts a new sound.
- Examples [KEZ][BSEG]:
```tvc-basic
SOUND                               ! default sound
SOUND PITCH 3652                    ! normal A
5 SOUND                             ! beep
10 FOR P=1 TO 4000 STEP 10
20 SOUND PITCH P
30 NEXT                             ! fast scale
100 FOR P=1 TO 4000 STEP 10
110 SOUND ; DURATION 10, PITCH P
120 NEXT                            ! slow scale
10 FOR P=4094 TO 2500 STEP -1
20 SOUND PITCH P
30 NEXT:SOUND VOLUME 0
40 END
10 RESTORE
20 FOR I=1 TO 8:READ P
30 SOUND; PITCH P, DURATION 25
40 NEXT:END
50 DATA 3349,3431,3503,3537,3598,3652,3701,3723   ! C major scale
```
- **PITCH values of musical notes** [KEZ Sound table] ("H" = German h = B): small "a" (220 Hz) 3208; **middle C (261.63 Hz) 3349**; C# 3391; D 3431; D# 3468; E 3503; F 3537; F# 3568; G 3598; G# (printed as "C#" in the table, 415.30 Hz) 3626; A (440 Hz) 3652; A# 3677; H 3701; upper C (523.25 Hz) 3723. For higher notes the deviation between the nominal and the actual frequency grows (0.1–0.9 %), so high notes are not recommended for musical purposes. A melody can be programmed from sheet music using the table.
- Volume control can also work as a 4-bit D/A converter (envelope, arbitrary sound), but according to [KEZ] this can be exploited **only with machine-code programs**. (Port-level description: [ASM] chapter 10.)
- The `SOUND` statement of BASIC 1.2/1.3 corrupts the EXT5/EXT6 addresses (fixed in 2.0). [PLUS][B20]

---

## 9. Mass storage and file handling

- **Cassette (peripheral 5):** `SAVE "name"` – recording; `LOAD` / `LOAD "name"` – loading ("Searching", "Found: …", "Reading: name", then "ok"); `VERIFY` – comparison. The program name is at most 16 characters. With a recorder with manual level control the saving can be interrupted with CTRL+ESC. [KEZ 3.3–3.4][BSEG]
- Data files must be opened with `OPEN` (INPUT/OUTPUT direction), `INPUT #5:` / `GET #5:` / `PRINT #5:` can be used, then `CLOSE`. [BSEG]
- **Disk (VT-DOS):** `LOAD "PROBA"`, `SAVE` etc. work the same way; according to [KISS] on the TVCNET network the `\` command loads the disk catalogue (`load"PROBA"` finds the program PROBA on the disk and loads it). [KISS] Details of disk use: [ASM] chapter 13.
- **Program save format:** 16-byte header + the memory image of the program (see 11.7).
- **Autostart:** `AUTO` variable (5895) = 255 before saving → runs immediately after loading.

---

## 10. BASIC 2.0 extensions [PLUS][B20]

2.0 contains all the 1.3 fixes and is compatible with the earlier versions (the address of every published/unpublished variable has been kept; new areas are in previously unused memory). **A source of incompatibility:** because of the new keywords some previously valid variable names can no longer be used (a variable name may not begin with a keyword).

New commands: `AUTO`, `RENUMBER`, `FKEY`, `ON EXCEPTION GOTO`, `EXCEPTION`; new functions: `ERRNUM`, `ERRLIN`, `HEX$`, `DEC`; extended: `CONTINUE`, `PLOT` (relative coordinates, `RECTANGLE`, `POLYGON`, `ELLIPSE`).

### 10.1 AUTO
`AUTO [STEP increment] [,AT start line]` – automatic line numbering (default: both 10). The line number appears, the cursor behind it; for an existing line the whole line. Exit: a line without a line number, the next line number >9999, CTRL+ESC, error. If the printed line number is modified, the next one is the new line number + STEP.

### 10.2 RENUMBER
`RENUMBER [line range] [,STEP increment] [,AT start line]` – renumbers (default: STEP 10; AT = the lowest line number of the range). Clears all variables; **it must be the last command of the line**. Errors: `No memory` (4 bytes of work area per line are needed; can be tried in several parts), `Cannot RENUMBER` (e.g. the last new line number >9999, overlap with the next line, a GOTO to a non-existent line, or a line would become longer than 251 characters). Cannot be renumbered: `AUTO`, `DELETE`, `LIST`, `LLIST`, `RENUMBER` (the line numbers in these statements are not updated in the program).

### 10.3 FKEY
`FKEY n,string expression` (n = 0…9) – LOCK + digit key writes the string to the screen. The common storage of the 10 strings is **100 bytes** (+1 length byte per string); if it does not fit, the assignment does not change (error E4H). An empty string = ineffective (the initial state). Terminating the command: `FKEY 1,"run"&CHR$(13)`. Example: `FKEY 0,"print"`. The storage is allocated from HIMEM at cold start.

### 10.4 Error handling: ON EXCEPTION GOTO, EXCEPTION, ERRLIN, ERRNUM, CONTINUE
- `ON EXCEPTION GOTO line`: on an error it jumps to the given line instead of the built-in error handler. While the routine runs, error handling is temporarily switched off (a further error is left to the OS; a new `ON EXCEPTION` can be given). `line` = 0: cancels it.
- `CONTINUE [line]` in a program ends the error routine: without a parameter it **executes the statement that caused the error again**, with a line number it continues at the given line; error handling is then restored. Before 2.0 it was ineffective in a program; as a command a program stopped by an error can also be continued, but if the program is modified (RENUMBER too), continuing becomes impossible.
- `EXCEPTION code[,line]`: a deliberate error (code 0…255); `ERRNUM` becomes the code, `ERRLIN` the given line number (or the line of the EXCEPTION). As a command it activates the built-in error handler. It can serve to specify the continuation place after the error routine.
- `ERRLIN`, `ERRNUM`: the line / code of the latest error.
- Codes: ≥128: operating-system error → `*** System error n`; <128: BASIC error (own message or `*** BASIC error n`); in 2.0 the message `*** BASIC corrupted` was dropped. (The table of error codes is in chapter 13.)
- Example [PLUS appendix 6]:
```tvc-basic
100 ON EXCEPTION GOTO 1000
…
1000 ! error routine
1010 IF ERRNUM=245 THEN CONTINUE     ! continue on CTRL+ESC (STOP)
1020 EXCEPTION ERRNUM,ERRLIN         ! otherwise the built-in error message
```
(The comments in the source: "continues on STOP", "stops with an error message".)

### 10.5 PLOT extensions
- **Relative coordinates:** a `+`/`−` sign before the number: `PLOT +80,+0; +0,+80; -80,+0; +0,-80` draws a small square from the current position.
- **`PLOT RECTANGLE (v,f[,d[,a[,r]]])`**: rectangle/square. `v,f` side lengths (`v` is horizontal if the angle is 0); `d` the number of sides to draw (default 4); `a` the angle of side `v` to the X axis, in radians (default 0); `r` vertical magnification, 0 ≤ r < 2 (default **6/5**, at which a square looks equal-sided). Drawing starts from the current pen position, the pen stays at the last drawn point (when everything is drawn it returns to the starting point); according to the current mode and line type; every side must fit on the screen; **the pen must be down** ("beam on"), otherwise it only positions. The English [B20] calls the parameters `(h,v,…)`.
- **`PLOT POLYGON (h,n[,d[,a[,r]]])`**: regular polygon. `h` side length, `n` number of sides 0…20 (>20: error E3H), `d` sides drawn (default n), `a` the angle of the first side in radians, `r` as above. Otherwise like RECTANGLE.
- **`PLOT ELLIPSE (v[,f[,s[,c[,a[,r]]]]])`**: ellipse/circle. `v,f` horizontal/vertical semi-axis (when the rotation is zero; without `f` = `v`, i.e. a circle); `s,c` start/end angle of the arc in radians from the positive X axis (default 0 → full ellipse); `a` the rotation; `r` as above. The **centre is the current pen position** (it does not change); the whole ellipse need not fit on the screen; **it is always drawn regardless of the pen state**. Limited internal precision: long, thin ellipses rotated near (but not exactly at) 0°, 45°, 90° … may be smaller than expected, in extreme cases not even elliptical.
- The new video calls of 2.0 (`@POLY` 0DH, `@ELLIP` 0EH) concern the machine-code side: [ASM] chapter 5.
- Example [PLUS]: `250 PLOT ;POLYGON(F,12,8,2*PI/3)`; `410 PLOT RECTANGLE(V,F,D) :RETURN`; the separators (`,` `;`) after `PLOT` can be combined before and after RECTANGLE/POLYGON (the source's example tries all 9 combinations).

### 10.6 HEX$ and DEC
`HEX$(x)` (0…65535): a four-character upper-case hexadecimal string (unsigned 16 bit). `DEC(a$)`: the decimal value of the hexadecimal string (both lower and upper case, unsigned 16 bit).

### 10.7 Connection points (RAM hooks) [PLUS][B20]
A `JP` placed at the 3-byte jump can always be chained: **first save the original 3 bytes, put in your own jump, and at the end of your routine execute the original one.**

| Name | Address | Role |
|---|---|---|
| `PRNDEF` | 0725H (1829) | printer character transcoding; on entry C = character, B = FFH; on return C is printed, B only if ≠ FFH |
| `SERDEF` | 0728H (1832) | the same for the serial line |
| `RESET` | 072BH (1835) | (re)starting BASIC or the program module according to `CENBLE` (not a hook) |
| `STRCMP` | 072EH (1838) | BASIC calls it after comparing each character pair; one character is in A, the other in (HL), `CP (HL)` sets the flags correctly |
| `BASEXT` | 0731H (1841) | BASIC calls it for an unknown command – incorporating new statements |
| 0700H–0724H | | new BASIC variables (error handling, RENUMBER, AUTO) |
| `BLINK` | 0EB2H (3762) ⚠ | ≠0: blinking cursor at keyboard input |
| `RESTART` | 0EB3H | ≠0: normal warm reset; 0: after the OS warm reset the application gets a cold reset |
| `MOPS_WARM` | 0EB4H | the type of OS reset (when the application is cold-started) |
| `CENBLE` | 0EB5H | 0: program module enabled; ≠0: disabled (BASIC starts) |
| `BASFLG` | 0EB6H | BASIC start: b0 = skip the blinking "VIDEOTON" screen, b1 = skip the copyright message and the free bytes, b2 = do not execute NEW, b3 = automatic RUN (useful only together with b2) – **the whole byte must be set** |
| `VERSION` | 0EB7H | version number (upper 4 bits major, lower 4 bits sub-version: 2.0 = 20H; 0 for older ones) |
| `PROGID` | 0E98H (3736) | 20 bytes, from 1.3; BASIC writes "TV COMPUTER BASIC" into it (00H terminator) |

- For **BASEXT**: the BASIC registers: `IX` = start of the BASIC variables, `IY` = last byte of the BASIC stack, `HL'` = the next element of the source program, `B'` = the current token; only the BASIC functions should modify these. If the routine has recognised the statement, the BASIC return address must be removed with `POP HL`, then `RET`; `HL'` must point to the `:`/`!`/end of line after the statement, otherwise `Not understood`. `RST 8` generates an error (the error code is the byte after `RST 8`), `RST 10H` checks a MOPS error, `RST 18H` + a byte list executes BASIC functions (expression evaluation, floating-point operations etc.). The full list is [B20] Appendix C. The new tokens of 2.0: `CFH` AUTO, `CEH` FKEY, `CDH` RENUMBER, `CCH` EXCEPTION, `ADH` ELLIPSE, `ACH` RECTANGLE, `ABH` POLYGON.
- **BASIC program in ROM** (in a program module or on an expansion card): a program in `SAVE` format **without the 16-byte header** can be copied to `19EFH` and with `BASFLG`=0CH (b2+b3) it starts automatically. (The further 128-byte header of the disk `.CAS` file must also be left out.) Full assembly example [PLUS example programs 4–5].
- Reset logic: `CENBLE`/`RESTART`/`MOPS_WARM`/`RESET`/`WARM_FLAG`: in detail [B20 2/10] – from a program module BASIC can be started, from BASIC the module, without the complete cold reset taking place.
- Other 2.0 fixes: `PRINT USING` rounds; `SOUND` does not corrupt EXT5/EXT6; the first pixel of a line is not drawn again (XOR); `BEAM ON` does not redraw the point if the beam is already on; block I/O does not check for exceeding HIMEM (page U3, the area above 48 kB still cannot be used as a transfer buffer – except with disks); serial line: CTRL+ESC during serial input makes the RTS signal inactive. [PLUS][B20]

---

## 11. Memory, system variables, data representation

### 11.1 Memory map under BASIC [BSEG]
- Page 0 is always RAM; on a 32k or larger machine page 1, on a 48k or larger machine page 2 is also RAM; **the BASIC and OS ROM is always in page 3**; therefore on a 64k machine BASIC cannot use the top 16 kB of RAM.
- **Layout (from the bottom):** system variables → BASIC variables (**`IX`** starts here) → `TEXT`/`VLOMEM` (start of the program, default `19EFH`) → program → symbol table (`CHAIN` points to the last element) → `TOP` → free area → BASIC work area (the stack for FOR/NEXT and GOSUB; **`IY`** points to its top) → `HIMEM` → (page 3 ROM, the BASIC interpreter).
- The BASIC stack grows downward from the highest RAM address. `IX` is always the start address of the BASIC variables, `IY` the top of the BASIC stack.

### 11.2 BASIC variables and work areas [BSEG]

| Name | Address (dec / hex) | Length | Function |
|---|---|---|---|
| `AUTO` | 5895 / 1707H | 1 | autostart after loading, if 255 when saved |
| `TYPE` | 5896 / 1708H | 1 | type of the current element of the symbol table (for VARPTR) |
| `START` | 5900 / 170CH | 2 | start address of the current BASIC line |
| `VLOMEM` | 5920 / 1720H | 2 | start of the BASIC area (program) |
| `TEXT` | 5922 / 1722H | 2 | start address of the BASIC program |
| `CHAIN` | 5924 / 1724H | 2 | address of the last element of the symbol table |
| `TOP` | 5926 / 1726H | 2 | next free byte of the symbol table |
| `COMMAND` | 5938 / 1732H | 255 | buffer of the current statement line |
| `BUFFER` | 6193 / 1831H | 255 | keyboard input buffer |
| `X`, `Y` | 6592 / 19C0H, 6599 / 19C7H | 7+7 | floating-point arithmetic registers |
| `FILENAME` | 6606 / 19CEH | 17 | file name buffer (1st byte the length) |
| `PROGRAM` | 6639 / 19EFH | – | predefined start of the BASIC program |
| `USRTAB` | 33 / 21H | 7×2 | addresses of the EXT 0…6 machine routines |
| `STOPFL` | 2838 / 0B16H | 1 | FFH = CTRL+ESC was pressed |
| `HIMEM` | 2841 / 0B19H | 2 | the highest RAM address |
| `P3RAM` | 2843 / 0B1BH | 1 | 0 = RAM page 3 is good; FFH = faulty |
| `INTINC` | 2845 / 0B1DH | 2 | counter: increases by one every 20 ms |
| `COLD FLAG` | 2850 / 0B22H | 1 | 0 = WARM RESET enabled, FFH = disabled |
| `MODE` | 2891 / 0B4BH | 1 | overwrite mode of a graphics point |
| `STYLE` | 2892 / 0B4CH | 1 | line type |
| `INK` | 2893 / 0B4DH | 1 | ink colour |
| `PAPER` | 2894 / 0B4EH | 1 | paper colour |
| `BORDER` | 2895 / 0B4FH | 1 | border colour |
| `VFLAG` | 2896 / 0B50H | 1 | character overwrite flag |
| `PICTURE` | 2897 / 0B51H | 10 | last state of the keyboard matrix |
| `DELAYKEY` | 2917 / 0B65H | 1 | autorepeat delay |
| `LOCK KEY` | 2918 / 0B66H | 1 | CTRL/SHIFT/ALT state (b1 CAPS LOCK, b2 SHIFT LOCK, b8 ALT LOCK – the source's notation) |
| `RATE KEY` | 2919 / 0B67H | 1 | autorepeat timing |
| `HOLD DIS` | 2920 / 0B68H | 1 | 0: HOLD (CTRL+P) enabled; FFH: disabled |
| `EOF` | 2926 / 0B6EH | 1 | ≠0: end of file |

(COLD FLAG is "0B22H" in the source; [ASM] gives WARM_FLAG at 0B21H, the 2.0 hook example uses 0B21H – ⚠ see 14.)

### 11.3 Storage of the program [BSEG]
Line structure (the program area starts at the `TEXT` address, in ascending line-number order):

```
1 byte  the distance to the next line (the length of the line + 1)
2 byte  the line number in binary
n byte  the line in compressed form, 0 < n ≤ 250
1 byte  FFH end of line
```
The end of the program is marked by 00H, after it the symbol table begins. Keywords are replaced by 1-byte signs (the top bit is 1). **`DATA` items, string constants and comments are not compressed** (normal ASCII). Characters with codes 128–159 in variable names are compressed to a code 128 smaller (0–31). Tokens with codes 143–147 do not occur in program lines (used by the internal error handler). [PLUS]

### 11.4 Token table [PLUS appendix 1]
The full table (code: keyword): 8FH Cannot, 90H No, 91H Bad, 92H rgument, 93H missing (143–147: internal), 95H `)`, 96H `(`, 97H `&`, 98H `+`, 99H `<`, 9AH `=`, 9BH `<=`, 9CH `>`, 9DH `<>`, 9EH `>`, 9FH `^`, A0H `;`, A1H `/`, A2H `-`, A3H `<`, A4H `'`, A5H `>`, A6H `>`, A7H `#`, A8H `*`, **ABH POLYGON, ACH RECTANGLE, ADH ELLIPSE** (2.0), AEH BORDER, AFH USING, B0H AT, B1H ATN, B2H XOR, B3H VOLUME, B4H TO, B5H THEN, B6H TAB, B7H STYLE, B8H STEP, B9H RATE, BAH PROMPT, BBH PITCH, BCH PAPER, BDH PALETTE, BEH PAINT, BFH OR, C0H ORD, C1H OFF, C2H NOT, C3H MODE, C4H INK, C5H INKEY$, C6H DURATION, C7H DELAY, C8H CHARACTER, C9H AND, **CCH EXCEPTION, CDH RENUMBER, CEH FKEY, CFH AUTO** (2.0), D0H LPRINT, D1H EXT, D2H VERIFY, D3H TRACE, D4H STOP, D5H SOUND, D6H SET, D7H SAVE, D8H RUN, D9H RETURN, DAH RESTORE, DBH READ, DCH RANDOMIZE, DDH PRINT, DEH POKE, DFH PLOT, E0H OUT, E1H OUTPUT, E2H OPEN, E3H ON, E4H OK, E5H NEXT, E6H NEW, E7H LOMEM, E8H LOAD, E9H LLIST, EAH LIST, EBH LET, ECH INPUT, EDH IF, EEH GRAPHICS, EFH GOTO, F0H GOSUB, F1H GET, F2H FOR, F3H END, F4H ELSE, F5H DIM, F6H DELETE, F7H DEF, F8H CONTINUE, F9H CLS, FAH CLOSE, FBH DATA, FCH REM, FDH `:`, FEH `!`, FFH end of line. (In the sources' layout the table contains structural noise in a few places – e.g. the repeated relational signs in rows 9AH–A6H – therefore the **codes that can safely be used** are: PRINT DDH, PLOT DFH, GRAPHICS EEH, GOTO EFH, GOSUB F0H, REM FCH, `:` FDH, `!` FEH, end of line FFH.) The function names (SIN, COS, LEN, …) are kept in the symbol table as built-in functions, not as tokens.

### 11.5 The symbol table [BSEG]
A linked list of identifiers; `CHAIN` points to the last entry; the search starts at CHAIN, therefore a user symbol **can override the built-in identifiers**. Entry: 2 bytes – the address of the previous entry; 1 byte – length of the name; n bytes – name; 1 byte – type byte; d bytes – data. Type byte: b0 = array; b1 = numeric (1) / string (0); b2 = DEF identifier; b3 = built-in function. **Numeric value:** 6 data bytes of packed BCD, the first byte is the two lowest-order digit pairs, the sixth is the exponent offset by 64, the top bit of the exponent is the sign; always normalised. **String:** 1st byte = max. length (default 18), 2nd byte = current length, then the characters. **Array:** 1st byte the number of dimensions, then 2 bytes of maximum index per dimension, then the elements. **DEF function:** the first two bytes point to the start of the DEF line, the next two to the first character after the function name. A function parameter is only a temporarily local entry (by saving CHAIN).

### 11.6 The BASIC stack [BSEG]
Expression evaluation, FOR/NEXT and GOSUB use a work area growing downward from HIMEM; before each element there is a type byte: 0 = end of work area; 1 = string (followed by length + characters); 6 = GOSUB address (2 bytes the statement after the GOSUB, 2 bytes the start of the line containing the GOSUB, 1 byte: whether there was an ELSE in ON GOSUB); 9 = number (8 bytes: 2 extra digits + 6 bytes + 2 overflow digits); 43 = FOR data (TO value 9 bytes, 2×9 bytes for NEXT, STEP 9 bytes, the address of the loop variable, the start of the FOR line, the address of the statement after FOR).

### 11.7 Saved file [BSEG]
`SAVE` writes the memory image of the program together with the final 0 byte, **with a 16-byte header:** 1 byte 0; 1 byte type (program file: 1; ASCII file: 0); 2 bytes size (including the final 0); 1 byte auto-run (≠0 → runs immediately after loading); 10 bytes 0; 1 byte version number (0).

---

## 12. BASIC and machine code

### 12.1 USR and EXT [BSEG][B20][PLUS]
- **`USR(address[,value])`**: the routine ends with `RET`; the `value` goes into **HL** on the call; the value of the function is **HL** at the end of the routine (as a signed integer). Freely usable: `HL, BC, DE, AF, DE', AF', C'`. The BASIC state: `IX` – start of the BASIC variables, `IY` – last byte of the BASIC stack, `HL'` – the next element of the source (and `B'` – the current token): these **must be returned unchanged**.
- **`EXT n,hl,de,bc`** (n = 0…6): calls the n-th address of `USRTAB` (33 = 21H, 2 bytes each); the further 3 expressions go into the **HL, DE, BC** registers; **no value can be returned**; if the table contains 0, `EXT` is an empty statement. The address of EXT0: `POKE 33,low : POKE 34,high`. [OS 4.2.1] EXT3/EXT4 may collide with the debugger (RST 28H); VT-DOS 1.0 uses EXT6, 1.1 uses EXT4 ([B20]). [ASM] 9.3.
- A machine-code routine is usually placed in memory with a `DATA` + `READ` + `POKE` loop; **the routine should be in the area freed with `LOMEM`**.
- The subroutine can also be implemented as a BASIC **built-in function**: into the area protected with `LOMEM` a symbol-table element of built-in-function type is POKEd (and `CHAIN` is modified), followed by the machine-code routine; the answer is returned on the BASIC stack by adjusting IY accordingly.
- `PEEK`/`POKE` in the BASIC ROM address range selects the video RAM (see 7.8).

### 12.2 LOMEM and VLOMEM [BSEG][OS]
- `LOMEM expression` moves the start address of the BASIC program to the given address; the area thus freed (between the old start address and the new one) can be used for machine-code routines. **All variables are cleared**, so use it only at the start of the program. It is an **error** if the address is below the standard start value (VLOMEM) or above 32767.
- **`NEW` and `LOAD` reset LOMEM to the standard value** – the routines are lost.
- The standard value is in the `VLOMEM` (5920 = 1720H) system variable; if this is POKEd, the BASIC program starts there even after NEW/LOAD, so the machine code stays protected, and several programs can use a routine already in memory. When it is no longer needed it **must be restored** to the original value.
- Example [OS 4.2.1]: `10 LOMEM 6674 : POKE 5920,18 : POKE 5921,26` (VLOMEM = 1A12H = 6674).
- **Self-starting BASIC+machine-code file** (the machine code is in one file with the BASIC program, `ORG 6639`, with the line `10 PRINT USR(7000)`): [ASM] 9.2. The line `10 PRINT USR(7000)` with tokens: `0F 0A 00 DD ' USR' 96 '7000' 95 FF`.
- **Before loading machine-code games a double RESET is recommended** (cold reset: VLOMEM returns to its default). [ASM 9.3]

### 12.3 OUT/IN, the video and sound ports
- `OUT port,value` and `IN(port)` reach the I/O ports directly (e.g. border, palette, sound); **the ROM interrupt handler rewrites the border-colour port (00H) from the `BORDER` variable (0B4FH) at every interrupt**, therefore the border should be set from BASIC with `SET BORDER` or by POKEing the `BORDER` variable (not with OUT). [ASM 4]
- The full description of the ports (02H paging, 03H/05H/06H mirrors, 60H–63H palette, 70H/71H CRTC, 04H–06H sound, 58H keyboard row): [ASM] chapters 2, 4, 6, 8, 10. If you set sound or mode with OUT, **the mirrors 0B11H–0B13H must also be updated** ([ASM] 4.4).
- Keyboard from BASIC: `INKEY$` / `GET`; the `PICTURE` variable (2897–2906) gives the matrix (see [ASM] 6).
- **Time:** `INTINC` (2845/2846) increases every 20 ms; `PEEK(2845)+256*PEEK(2846)`. (The source lists the counter, it gives no separate example for its use from BASIC – derived.)

---

## 13. Error messages and error codes

### 13.1 BASIC errors (code: message) [KEZ 7][PLUS appendix 2][ROM-K][B20 App. A]

| Code | Message | Meaning |
|---|---|---|
| 1 | `Not understood` | syntax error (missing parenthesis, non-existent statement, wrong separator…) |
| 2 | `Line missing` | reference to a non-existent line number (GOTO …) |
| 3 | `Argument missing` | missing parameter |
| 4 | `Bad argument` | wrong parameter (too large/small/negative value) |
| 5 | `Bad subscript` | the index is greater than the one given in DIM |
| 6 | `No memory` | not enough memory |
| 7 | `No DATA` | the DATA list has run out |
| 8 | `No FOR` | NEXT without FOR |
| 9 | `No GOSUB` | RETURN without GOSUB |
| 10 (0AH) | `Cannot CONTINUE` | CONTINUE cannot be executed |
| 11 (0BH) | `Cannot divide by 0` | division by zero or an illegal function argument |
| 12 (0CH) | `Cannot READ` | data of the wrong type |
| 13 (0DH) | `Overflow` | number range exceeded; string longer than permitted (default 18) |
| 14 (0EH) | `Type mismatch` | string/number mix-up |
| 15 (0FH) | `Variable declared twice` | variable declared twice (DEF/DIM) |
| 16 (10H) | `Bad file` | cassette/disk error, illegal file format |
| 17 (11H) | `Cannot RENUMBER` | (2.0) renumbering is not possible |
| 18…127 | `BASIC error n` | codes usable by the user for defined error routines |
| 128…191 (80H…BFH) | `System error n` | reserved for VT-DOS |
| 192…226 | – | currently not used |
| 227 (E3H) | `.POLY` | (2.0) too many sides for the polygon (max. 20) |
| 228 (E4H) | `.FKEY` | (2.0) invalid function key, or not enough room in the 100 bytes |

Other messages: `*** STOP at line n` (STOP / CTRL+ESC); `Device not present error`; `Drive not ready` (on a disk system) [KISS]; the misspelt message ("Owerflow") is used in [KISS].

### 13.2 Operating-system error codes (the value n of `*** System error n`) [KEZ 7]
| Code | Meaning |
|---|---|
| 255 | non-existent call code |
| 254 | I/O assignment error |
| 253 | wrong expansion card |
| 252, 250 | wrong parameter in block I/O |
| 251 | non-existent RAM |
| 249 | non-existent pixel position (PLOT) |
| 248 | character not definable (SET CHARACTER) |
| 247 | non-existent colour mode |
| 246 | wrong cursor position (PRINT AT) |
| 245 | CTRL+ESC (STOP) was pressed |
| 244 | serial line: parity error |
| 243 | serial line: framing (STOP) error |
| 242 | serial line: overrun |
| 241 | error during CREATE (blank cassette) |
| 240 | error during OPEN |
| 239 | wrong file name |
| 238 | the channel is not open |
| 237 | too much data |
| 236 | end of file (EOF) |
| 235 | too many channels at OPEN/CREATE |
| 234 | CRC error on reading |
| 233 | no open file |
| 232 | verification error |
| 231 | internal error |
| 230 | protection violation |
| 229 | wrong block number |

(From 2.0, in an `ON EXCEPTION GOTO` error routine `ERRNUM` gives these codes; e.g. the code of CTRL+ESC is 245.) After a faulty line BASIC prints the faulty line so that it can be corrected.

---

## 14. Source contradictions and inaccuracies

| # | Topic | Statements | What I recommend |
|---|---|---|---|
| 1 | **Default of `SOUND` DURATION** | [KEZ]: 50 = 1 s; [BSEG] and [TB]: 100 = 2 s (the [TB] example in its text calls the default C 1 s, then states a 2 s default). | Always give `DURATION`. |
| 2 | **`LOG`** | the text of [KEZ] says "base-10" logarithm; [BSEG] the natural logarithm; [KEZ]'s own example: `PRINT LOG(3^0.28)` → `.3076114400` – this (derived) = 0.28·ln 3, i.e. the natural logarithm. | `LOG` = **ln**; base 10: `LOG(x)/LOG(10)` (the `TIZLOG` of the [BSEG] appendix). |
| 3 | **Address of `BLINK` / `CENBLE` / `RESTART` / `BASFLG` / `VERSION`** | [PLUS] (Hungarian): 0EB2H…0EB7H; [B20] (English): "E3BH…E40H" (and "E35H–E3AH", "E41H–E47H") – presumably the leading 0 dropped (0E3BH), but the two number series do not agree. The sample programs of [PLUS] use `BASFLG EQU 0EB6H` and example 6 of [PLUS] has `BLINK=3762`. | **0EB2H…0EB7H** (the Hungarian description + the example code); the English addresses are unchecked. |
| 4 | **Start of `PRINT AT`/`TAB` positions** | [KEZ 6/13]: "start at 1"; the [BIBL] examples also use the forms `AT 1,1`, `AT 2,0`, `AT 9,0`; the [KEZ] example repeats `PRINT AT I,I:` 15 times for 1…15. | The start at 1 is the documented rule; the use of column 0 is unchecked. |
| 5 | **Separator after `PRINT AT`/`USING`** | [KEZ 6/12] and [BSEG]: **colon** (`PRINT AT 2,3:"…"`); [TB] and [BIBL] write a comma in some places (`PRINT AT 14,15,"BASIC"`, `PRINT AT 10,1,STRING$(…)`). | Use the colon (the official rule). |
| 6 | **`PLOT` pen syntax in the sine-curve example of [BSEG]** | `PLOT 0,120:255,120` (colon) in the source; by the grammar it should be `;`. | Use `;` for the line. |
| 7 | **Size of the video memory in the text of [KEZ]** | "The video memory is 16 bytes in size" (an obvious omission: 16 kB). | 16 kB (16384 bytes). |
| 8 | **Address of COLD FLAG / WARM_FLAG** | the table of [BSEG]: `COLD FLAG` 0B22H; [ASM] and the 2.0 example code: `WARM_FLAG` 0B21H. | Avoid using it directly; the code example has 0B21H. |
| 9 | **Line length** | [BSEG]: at most 250 characters; the RENUMBER description: "251 characters"; [B20]: "251 characters". | Keep it below 250. |

---

## 15. Appendices

### 15.1 Example programs from the sources (with the marked deviations)

**Sine curve** [BSEG PLOT]:
```tvc-basic
1 REM drawing a sine curve
10 GRAPHICS 4
20 SET PAPER 0 : SET BORDER 4 : SET INK 3
30 PLOT 0,120:255,120
40 PLOT 19,239:19,0
50 SET INK 1
60 FOR I=0 TO 2*PI STEP 0.02
70 PLOT 19+(30*I),120+(120*SIN(I));
80 NEXT I
90 LIST
```
(derived: the program works with coordinates of the order of 0…255 / 0…239, not with the 1024×960 logical system – before use the `:` separator in lines 30–40 must be changed to `;`, and the coordinates converted to the logical system; see 14/6.)

**Sorting numbers (bubble sort)** [BSEG]:
```tvc-basic
 10 CLS
 20 PRINT"Type in numbers,"
 30 PRINT"the program sorts them"
 40 PRINT"in ascending order"
 50 INPUT PROMPT"How many numbers to sort?";S
 60 DIM SZAM(S-1):CLS
 70 FOR N=0 TO S-1
 80 PRINT USING"##. ";N+1;
 90 INPUT A
100 SZAM(N)=A
110 NEXT N
120 FOR M=1 TO S-1
130 FOR N=0 TO S-2
140 IF SZAM(N)<=SZAM(N+1) THEN 170
150 B=SZAM(N):SZAM(N)=SZAM(N+1)
160 SZAM(N+1)=B
170 NEXT N,M
180 CLS:PRINT"The sorted numbers:"
190 FOR N=0 TO S-1
200 PRINT USING "##. ";N+1;
210 PRINT SZAM(N)
220 NEXT N
230 END
```
(In the source the line number after `THEN` was lost because of the wrapping of line 140; 170 is the obvious target – **derived**. In the source `INPUT PROMPT"…";S`: ⚠ a colon should follow PROMPT – see 14/5. The text strings of the original are Hungarian; here they are translated.)

**Decimal → hexadecimal** [BSEG] (excerpt; `DIM H(4)` and `H$(A)` with substring assignment):
```tvc-basic
 10 GRAPHICS 4:DIM H(4)
 20 SET PALETTE 81,68,64,1
 30 SET BORDER 1:SET PAPER 13
 40 SET INK 8:CLS
 50 PRINT"Decimal number :"
 60 INPUT D
 70 IF D>65535 THEN 50
 80 IF D=0 THEN END
100 H(1)=INT(D/4096)
110 D=D-H(1)*4096
120 H(2)=INT(D/256)
130 D=D-H(2)*256
140 H(3)=INT(D/16)
150 D=D-H(3)*16
160 H(4)=D
170 FOR A=1 TO 4
180 H$(A)=CHR$(H(A)+48+7*ABS((H(A)>9)))
190 NEXT A
200 PRINT"Hexadecimal number:"
210 SET INK 10
220 PRINT H$
230 SET INK 8:GOTO 50
```
(From 2.0 this task is solved by `HEX$(D)` in a single call.)

**Master-mind** [BSEG]: `SET CHARACTER 129,0,24,60,60,60,60,60,24,0` (a marker character; in the source only 9 row values are visible after the code, the 10th is missing – an extraction error or a typo), `GRAPHICS 16`, `SET BORDER 84`, `SET PAPER 4`, `SET INK 10`, `RANDOMIZE`, `READ` for the colour array (`DATA 0,9,10,11,12,13,14`), colour input with `INKEY$` in a subroutine (lines 1000–1130); the full listing is on pages 71–72 of [BSEG].

**Dice / RND** [BSEG][BIBL]: `100 PRINT RND(10)` (0…9), `120 PRINT RND(6)+1`.

**BASIC 2.0 error routine + PLOT RECTANGLE/POLYGON** [PLUS example 6]: see 10.4–10.5.

### 15.2 Key/control codes for BASIC
`CHR$(13)` = RETURN (in FKEY); `CHR$(25)` = CTRL+Y (delete line); key→code table: [ASM] 15.A. `INKEY$`/`GET` joystick codes: front (right) connector UP 05H, DOWN 18H, RIGHT 04H, LEFT 13H, FIRE 06H, ACC 01H ([ASM] 15.A).

### 15.3 Quick card (the most common commands)

| What | How |
|---|---|
| mode 2/4/16 colours | `GRAPHICS 2` / `4` / `16` (clears) |
| clear | `CLS` |
| background colour | `SET PAPER n : CLS` |
| drawing colour | `SET INK n` |
| palette | `SET PALETTE k0,k1[,k2,k3]` (palette code = 64·I+16·G+4·R+B) |
| border | `SET BORDER code` |
| point/line | `PLOT x,y` / `PLOT x1,y1;x2,y2` (x 0…1023, y 0…959, origin bottom left) |
| fill | `PLOT x,y,PAINT` |
| text at a position | `PRINT AT row,column:"…"` |
| character definition | `SET CHARACTER code,r1…r10` |
| sound | `SOUND PITCH p,VOLUME v,DURATION d`; `PITCH=4096−195312.5/f` |
| video memory | `POKE 49152+64*row+byte, value` (BASIC address = real address + 16384) |
| machine code | `USR(address,value)` / `EXT n,hl,de,bc` / `LOMEM` |
| error | `ON EXCEPTION GOTO line`; `ERRNUM`, `ERRLIN` (2.0) |

### 15.4 The complete list of BASIC keywords [KEZ 6/15–16]
Commands/statements: `CLOSE, CLS, CONTINUE, DATA, DEF, DELETE, DIM, ELSE, END, EXT, FOR, GET, GOSUB, GOTO, GRAPHICS, IF, INPUT (PROMPT), LET, LIST, LLIST, LOAD, LOMEM, LPRINT, NEW, NEXT, ON, OPEN, OUT, PLOT (PAINT), PRINT (AT, TAB, USING), RANDOMIZE, READ, REM, RESTORE, RETURN, RUN, SAVE, SET (CHARACTER, DELAY, INK, MODE, PAPER, PALETTE, RATE, STYLE, BORDER), SOUND (PITCH, DURATION, VOLUME), STOP, THEN, TRACE, VERIFY` (+ 2.0: `AUTO, RENUMBER, FKEY, ON EXCEPTION GOTO, EXCEPTION`, `PLOT RECTANGLE/POLYGON/ELLIPSE`).
Functions: `ABS, ATN, CHR$, COS, EXP, FREE, IN, INKEY$, INT, LEN, LOG, ORD, PEEK, PI, RND, SGN, SIN, SQR, STR$, STRING$, TAN, USR, VAL, VARPTR, VERNUM` (+ 2.0: `ERRNUM, ERRLIN, HEX$, DEC`).

### 15.5 Replacement of missing mathematical functions [BSEG appendix]
`SEC(X)=1/COS(X)`; `CSC(X)=1/SIN(X)`; `COT(X)=1/TAN(X)`; `ARCSIN(X)=ATN(X/SQR(-X*X+1))`; `ARCCOS(X)=ABS(ATN(X/SQR(-X*X+1))-1.5708)` (this is the form given by the source); `SINH(X)=(EXP(X)-EXP(-X))/2`; `COSH(X)=(EXP(X)+EXP(-X))/2`; `TANH(X)=(EXP(-X)/(EXP(X)-EXP(-X)))*(-2)+1`; `COTH(X)=EXP(-X)/(EXP(X)-EXP(-X))*2+1`; `ARSINH(X)=LOG(X+SQR(X*X+1))`; `ARCOSH(X)=LOG(X+SQR(X*X-1))`; `ARTANH(X)=LOG((1+X)/(1-X))/2`; `ARCOTH(X)=LOG((X+1)/(X-1))/2`; `TIZLOG(X)=LOG(X)/LOG(10)`. (These can be implemented with `DEF FN…`.)

### 15.6 Programming tips from the sources
- Number the lines in steps of 10; avoid `GOTO`, use subroutines [BSEG].
- A colon before `ELSE`; no further `IF-THEN-ELSE` in an `IF` branch [BSEG].
- Long string: `DIM`; string slice: `A$(m:n)`; concatenation: `&`.
- For debugging: `TRACE ON`, `STOP`, `PRINT`, `CONTINUE`.
- `VERIFY` after every `SAVE`.
- Make variable names long and unusual (collision with the new 2.0 keywords).
- For a machine-code routine: `LOMEM` + POKEd code; `VLOMEM` must be restored; a double RESET before games.

---

## 16. What the sources do NOT document (so do not assume)

- The exact bit patterns of the `STYLE 1…14` line patterns (the figures in the sources are blurred).
- The exact syntax of the `!` comment and the behaviour of `PAINT` when the pen is outside the shape.
- The concrete values returned by `VERNUM` for the individual BASIC versions (the BASIC-level differences of the "2.1/2.2" versions are not described in the BASIC sources).
- The execution speed of BASIC statements (the sources say only that `GOTO` is slow and `RND(x)` is faster than `INT(RND*x)`).
- The behaviour of `VAL` with an `E` exponent; the sources give all the formatters of `PRINT USING` with examples, not with a complete grammar.
- Moving sprites/images: there is **no** separate command in TVC BASIC; with machine code, or with `POKE` into the video memory ([ASM] chapter 11).
- Sound timing under BASIC beyond `SOUND` (sound interrupt, digital sound) – only with machine code ([ASM] 10).
- Reading games/controllers from BASIC: the sources have no separate `STICK`-like statement; the joystick is reachable through the keyboard character codes and the `PICTURE` matrix (and `INKEY$`/`GET`).
