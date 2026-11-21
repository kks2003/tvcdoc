# TRSE (Turbo Rascal Syntax Error) – programming the Videoton TV-Computer
## AI study material: how TRSE works, how it differs from Pascal, and the TVC units (Game Engine)

> **Purpose.** This document is written so that an AI (or a programmer) can **write programs for the TVC in TRSE (Turbo Rascal)** and understand **how the language differs from ordinary Pascal**.
> **Principle.** Only documented facts are described. Where the sources **contradict** each other, `⚠ CONTRADICTION` is shown (collected in chapter 8); where something is **not documented**, this is stated (chapter 9). My own derivations are marked `(derived)`.
> **Important restriction.** The TRSE GitHub repository (`leuat/TRSE`) asks that AI agents do not read it, therefore **the repository contents were not used**. Sources: the author's own syntax page, the public documentation, a blog post, the TVC Game Engine description, and **the real units uploaded to the `tvcdoc/TRSE/` directory** (`TVC.tru`, `GE.tru`, `TVC256K.tru`, `music.tru`, `TRSE bitwise operations.txt`, the pitch table) – the **syntax was checked against real, working code** (see 2.13).
> **Number model (confirmed by the user): in TRSE there are only positive (unsigned) integers.** `byte` 0–255, `integer` 0–65535; **there are no negative numbers**, no signed type.
> **Language.** English translation of the Hungarian original; keywords and identifiers are the originals.
> **Companion documents.** TVC hardware (paging, video, ports): `TVC_Assembly_Programozas_AI_tananyag.md` [ASM] (English: `en/TVC_Assembly_Programming_AI_study_material_EN.md`); TVC BASIC: `TVC_BASIC_Programozas_AI_tananyag.md` (English: `en/TVC_BASIC_Programming_AI_study_material_EN.md`).

---

## 0. Source key

| Tag | Source | Note |
|---|---|---|
| **[LS]** | <https://lemonspawn.com/turbo-rascal-syntax-error-expected-but-begin/summary-of-trse-syntax/> – "TRSE Syntax" | **The author's page, the authoritative language summary.** Types, modifiers, conditions, loops, procedures, asm, preprocessor, macros, records, classes, units. |
| **[RGC]** | <https://docs.retrogamecoders.com/trse/language/> and `…/trse/reference/methods/…` – "The TRSE language", method reference | Third-party documentation; beginner-friendly, **many of its examples are C64**; for each method it lists the supported systems (`Systems:`). |
| **[RB]** | <https://retrobits.altervista.org/blog/?p=1866> | Blog post about a TRSE project; lists the differences from Pascal from experience. |
| **[WEB]** | extract of the search results for <https://8bitnews.io/article/turbo-rascal-syntax-error> and <https://docs.retrogamecoders.com/trse/> | Source only of the claim "ASM file → OrgAsm/DASM"; I did not read the pages in full. |
| **[GE]** | `TVC Game Engine v0.1.md` (Zsolt Bertók, 2023) | Description of the TVC Game Engine unit (in the repo). |
| **[ASM]** | `ai_tananyag/TVC_Assembly_Programozas_AI_tananyag.md` | TVC hardware, paging, video memory. |
| **[TVC.tru]** | `TRSE/TVC.tru` (Bery – Zsolt Bertók, 2023–2025, v. 2025-12-16) | Unit providing the TV-Computer ROM routines and helper procedures; **real Rascal+asm code**. |
| **[GE.tru]** | `TRSE/GE.tru` (BerySoft, 2023–2026, v. 2026-08-18) | The **current** version of the Game Engine unit (it does far more than the [GE] v0.1 description). |
| **[256K]** | `TRSE/TVC256K.tru` (2026.09.03, firmware v0.22) | Unit of the "TVC256k++" expansion card. |
| **[MUSIC]** | `TRSE/music.tru` (Fast&Force – Béla Szalontai, 2024) | 3-channel music player. |
| **[TUD]** | `TRSE/TRSE_TVC_Tudastar.md` | Experience knowledge base of the repository owner about TRSE and the TVC (chapter 6.9). |
| **[BUG]** | `TRSE/TRSE_Forditasi_Hibak_es_Buktatok.md` | Compiler bugs, wrongly generated assembly, parser limitations and workaround patterns (chapter 6.9). |
| **[BIT]** | `TRSE/TRSE bitwise operations.txt` | Description of the bitwise operations. |
| **[PITCH]** | `TRSE/TVC sound hangmagasság értékek.txt` | Note name → PITCH table. |

---

## 1. What TRSE is and how it works

### 1.1 The tool
- TRSE (**Turbo Rascal Syntax Error**) is "a development environment running on Windows / Mac / Linux and a **Pascal compiler** for 8-bit computers"; originally made for C64 demos, later extended to many other platforms; **in January 2023 the Videoton TV-Computer also became a supported machine.** The author is Nicolaas Groeneboom. [GE 1][RGC]
- An **IDE + cross-compiler**: the program is compiled on the development machine, the output is **native machine code** for the target (here: the Z80-based TVC). There is no interpreter, no virtual machine, no run-time library behind the Pascal syntax. [RGC][RB]
- **Compilation chain** (according to the sources): the Rascal source produces an **assembly (ASM) file**, which is assembled by the built-in **OrgAsm** assembler (or DASM). The output assembly can be inspected, so assembly can be learned from it. [WEB] (extract of search results, not a full page)
- The program start address can be set in the **project settings** (Project → Project Settings → Target Settings). [RB]
- **Inline assembly** can be placed anywhere among the Pascal code (`asm(" … ")`), the two can be mixed freely – put speed-critical parts in asm. [LS][RB]
- **Compile-time** facilities of the compiler: preprocessor directives (`@define`, `@if…`), **JavaScript-based macros** (`@macro`), and `BuildTable(…)` – tables generated at compile time with a JavaScript expression (e.g. a sine table). [LS]
- **File types:** `.ras` – main program (`program … begin … end.`); `.tru` – unit (reusable library). [RGC] A unit is **not precompiled**: `@use` builds it in during compilation. [LS]

### 1.2 How the compiled program behaves (what the sources allow to be stated)
- **Static memory allocation:** variables get their place at compile time (their names appear in the assembly, e.g. variable `screen` of unit `SomeUnit` is `SomeUnit_screen`). This is why the **`global`** modifier exists: a procedure parameter marked "global" **reuses the global variable of the same name** instead of allocating a separate copy – this saves RAM and stack, but **in nested calls, procedures that use the same global variable overwrite each other's value**. [LS][RGC]
- **Recursion:** the sources do not mention it. From the static variable naming (derived) **do not assume recursion**.
- **No bounds checking:** array indexing is not checked; indexing out of range silently overwrites neighbouring variables or code. [LS][RGC]
- **Z80-specific register usage:** a function's value is returned **in `A` for a byte, in `HL` for an integer** (from the description of `ReturnValue`). [RGC ReturnValue] The `pointer` type on the Z80 is **a plain integer** (16 bit), and arrays of pointers are also allowed (not on the 6502). [LS]
- **Variable names equal to register names** (Z80: `hl`, `a`, `bc` …) are always prefixed internally so that they do not collide with inline asm. [LS]
- **System-dependent, not part of the language:** screen, sound and keyboard handling lives in the **system units** (`.tru`); on the TVC this is provided by `tvc.tru` and `GE.tru` (see 6.). The C64 units (`Screen::…`), `moveto`, `printstring`, `screenmemory` etc. are **not available on the TVC**: according to the documentation these methods exist only on C64/PET/VIC20/X16/… systems.

---

## 2. Short summary of the language (based on the author's page) [LS]

### 2.1 Program structure
```
Program MyProgram;
var
    a,b,c : byte = 0;

Procedure Myprocedure(mp_i:byte);
var
  somProcedureVariable : byte;
begin
  // Do someting
end;

// This is the main block.
begin
   MyProcedure(2);
end.
```
- `Program`/`Unit` name; `@use "…"` before `var` (a compile directive, no semicolon); the main block ends with `end.` (with a full stop). Code blocks are `begin … end`. [LS][RGC]
- Variable declarations are allowed **anywhere** after `var`; initial value: `a : byte = 5;`. [LS]
- A procedure must be called **with parentheses** even when it has no parameters: `NoParameters();`. [LS]

### 2.2 Types [LS]
| Type | Meaning |
|---|---|
| `byte` | 0–255; on all systems |
| `integer` | 16 bit, **unsigned: 0–65535** [LS][RB], also confirmed by the user; **no negative numbers** |
| `long` | 32 bit on x86/m68k; 24 bit on the 6502; **[LS] does not mention it for the Z80** |
| `pointer` | holds an address; **on the Z80 a plain 16-bit integer** |
| `boolean` | syntactically **identical to `byte`** |
| `string` | **character array = byte array** (null-terminated by default) |
| `incbin` | include a binary file |
| `array[n] of T` | array |
| `record`, `class` | composite types (chapter 5) |
| `type X = …` | user-defined type name |

- **Number formats:** decimal `100`; hexadecimal `$100`; binary `%0111`; octal `!377`. [LS]
- **Character:** `'A'` = the code (65); `myByte := 'C';` ≡ `myByte := 67;`. There is no separate `char` type. [LS]
- **Arrays:** `myArray : array[128] of integer;` → 128 elements (indexed **from 0**, not Pascal's `array[1..n]`); a compile-time constant can be used in the element count (`array[4*someConstant]`); if fewer initial values are given the rest is 0; without an element count `array[] of integer = (…)`. [LS] **Arrays of arrays are not allowed** – flatten them (`array[6*32]`, with index arithmetic). [RB]
- **Array access:** `myArray[i] := someValue*5;` – **no bounds checking.**
- **User type:** `type mat4 = array[16] of integer; rotMat : mat4;`
- **Constant:** `const someConstant : byte = 25;` (compile-time, takes no RAM). [LS][RGC]

### 2.3 Type modifiers [LS]
Placed before or after the type, as keywords: `at` (absolute address), `volatile`, `compressed` (automatic LZ4 compression, also on the Z80), `no_term` (string without terminator), `global`/`pure`/`inline` (for procedures), and platform-dependent ones (`chipmem`, `sprram` – not TVC). `global` must be written **before** the type.
```
myVar : byte at $3030;                         // absolute address
somePort : volatile byte at $FE00;             // always a real read/write, no optimisation
image_data : incbin("myImage.bin") compressed; // compressed at build time; decompress with the compression unit
myString : string = ("HELLO");                 // null-terminated
myInfinite : string no_term = ("HI","THERE");  // without terminator
procedure MyProcedure( b : global pure byte ) inline;
```
Decompression on the TVC: see `GE::ZX7Decompress` (for ZX7-compressed data). [GE 2]

### 2.4 Pointers [LS]
- `p : pointer;` – default: byte pointer (≡ `^byte`, `pointer of byte`); `ip : pointer of integer;` ≡ `^integer`.
- **`#` = "address of"** (like C's `&`): `p := #myArray;` `p := #myArray + i*8;` `p := #someText + 3;` Indexing adapts to the type size (byte/integer/long).
- A pointer can also be assigned to an `integer`; a pointer can point to a **class**, **not to a record**.
- **String list:** `strlst : array[3] of string = ("HELLO", ("YOU",10,65), "WORLD");` – an array of addresses.

### 2.5 Conditions [LS]
```
if (a=1) then DoSomething();
if (a<>3) then
begin
   DoSomethingElse();
   IgnoreMe(4);
end;
if (a) then DoSomething() else DoSomethingElse();   // ≡ if (a<>false)
```
- **No semicolon may precede `else`.**
- **Nested conditions must be parenthesised** – even when they are all `and`: `if (a and (b<>c or (d > e))) then …`; `if (a and (b and (c and (d and (e>2))))) then …`. Multiple conditions must be nested hierarchically with parentheses: `if (a>0 and (c<10 or d<>5)) then …`.
- **Binary expression** (from 0.16.158): `j := (a>b);` (1/0); `someFunc((a>3) and (a<=6));` – but **a binary expression cannot appear in an ordinary condition**.
- `while (a>0) do begin … end;`
- `case i of 0: …; 1: begin … end; 2+i: …; else begin … end; end;` – a `case` branch label may be an **expression** (`2+i`), the `else` branch is optional.
- `break`, `continue` are allowed in loops.

### 2.6 The for loop – one of the biggest differences [LS][RB]
```
for i:=0 to 10 do begin … end;        // i = 0..9  (the end value is NOT included!)
fori i:=0 to 10 do begin … end;       // i = 0..10 (inclusive variant)
for i:=0 to 10 step 2 do …            // 0,2,4,6,8
for i:=0 to 5 unroll do doSomething(i+1);   // unrolled at compile time (faster, larger code)
```
`downto` is not in the documentation (see 9.).

### 2.7 Procedures and functions [LS]
```
procedure DoSomething(a,b:byte; zp: pointer);
var localVar : byte;
begin zp:=zp+a; localVar := a+b; end;

function Calc( p : byte ) : byte;
begin
   Calc := p*p + 2;       // assigning to the function name = return value
end;
```
- **The return type can only be `byte`, `integer` or `boolean`.**
- **A function's return value can be given only once**: a single assignment to the function name (`Calc := …;`), and the value may not be assigned in several places/branches of the body (`return;` carries no value). If the value depends on a condition, compute it in a local variable and hand it over once at the end. [user rule; the [LS] examples show a single assignment] (A plain `return;` – leaving a function/procedure – occurs only in procedures in the units.)
- `forward;` forward declaration: `function Calc( p : byte ) : byte; forward;`
- **`inline`:** the body is inserted directly at the call site (macro-like); parameters are substituted **textually, without evaluation**, so a compound expression may be evaluated several times (`Calc(i*3+j)` twice in `p*p`). In an inline procedure the parameters are not accessible from assembler. Protection: `p : pure byte` – only a plain variable or number is accepted, otherwise a compile error.
- **`ReturnValue(value)`** (semi-obsolete): loads a byte/integer value into the CPU register and returns; its drawback is that the compiler does not know the type – on the Z80 this can be **fatal** (byte in `A`, integer in `HL`). Using functions is recommended.
- **Parameters are local copies**, except those marked `global` (see 1.2). [RGC]

### 2.8 Inline assembly [LS]
```
asm("
   ld hl, [ SomeUnit_screen ]  ; unit variable: Unit_name
   ...
");
```
- `asm("…")` can appear anywhere; **unit variables are named `Unit_variable`** (with underscore), and in assembler this is **mandatory**.
- The built-in OrgAsm provides **repetition**: `repeat 50 … repend`, the loop index is `[i]`, for two-dimensional `repeat 8 8` it is `[i]` and `[j]`.
- `nop(n)` (n `nop`s), `call(address)`, `loop()` (infinite loop) are also available on the Z80 (see chapter 3).

### 2.9 Preprocessor [LS]
```
@define myConstant 4            // textual substitution, reference: @myConstant
a:=@myConstant * 5;
@ifdef L … @if N = 10 … @else … @endif … @endif
@ifdef CPU_Z80 … @endif        // for a CPU: CPU_MOS6502, CPU_Z80, CPU_PX86, CPU_M68K, CPU_GBZ80, CPU_M6809
@raiseerror "…"   @raisewarning "…"   @deletefile "x.bin"
@export "mysprites.flf" "mysprites.bin" 10     // asset/image conversion to the system's native format
@exportsubregion …   @spritecompiler …         // only on some systems
```
- `@define` is a **string replacement** before compilation (not a typed constant, unlike `const`).
- Your own global define can be given in the project settings. A define identifying the system (e.g. `C64`) exists; the sources do not give the name of the TVC's define.

### 2.10 Macros [LS]
Rascal code generated with JavaScript before the first parse: `@macro "name" parameter_count … @endmacro`; parameters `p0, p1…`; `write()`/`writeln()` produce the code; call `@name(…)`. Macros can also be used in variable blocks (data generation).

### 2.11 Comments [RGC]
`// single line`, `/* multi-line */`, `/** documentation comment **/` (goes into the IDE help). (The sources do not mention Pascal's `{ }` and `(* *)` comments.)

### 2.12 Operators [RGC][LS]
Assignment `:=`; compound `+=`, `-=`; arithmetic `+ - * /` (`/` is integer division: `currX / 4` [TVC.tru]); **bitwise: `&` (AND), `|` (OR), `xor` (XOR – as a word!)** [BIT][TVC.tru], shift **`shl`** (e.g. `(Slot + 1) shl 4`, `lByte | (hByte shl 8)`) [256K]; in conditions the words `and`, `or`, `not` [LS][TVC.tru]; `mod` **as a function**: `i := mod(i+1,10);` [RGC][TVC.tru]. Comparison: `= <> < > <= >=`; the value of a relation can also be used in an assignment: `this.UseBackground := BackgoundBuffer <> 0;` [GE.tru].
**There are no negative numbers**, hence no unary minus either; examples of the type `x := -1` (e.g. in [RGC]) are not compatible with TRSE's unsigned model – see 8.

### 2.13 Examples from the real TVC units (to illustrate the syntax) [TVC.tru][GE.tru][256K][MUSIC]

This section **does not narrow** the language: every statement in sections 2.1–2.12 (`for`/`fori`/`step`/`unroll`, `while`, `if`/`else`, `case`, `break`, `continue`, `return`, inline asm, preprocessor, macros, record, class, unit, type modifiers etc.) is valid. Working usages visible in the uploaded units:

```
for i := 0 to 5 do NumStr[i] := 0;                 // the end value is not included
while (Nr >= 100) do begin Nr := Nr - 100; Inc(X); end;
if (py1 < 0 or py1 > 239) then return;              // return; – leave the procedure
if (px1 > px2) then begin tmp := px1; px1 := px2; px2 := tmp; end;
case (Color) of
   0: pat := 0;
   1: pat := 240;
   2: begin cMask := 119; sMask := 8; end;
end;
addr[0] := (addr[0] & cMask) | sMask;               // bitwise: &  |  (and xor, shl)
addr := $8000 + py1 * 64 + (currX / 4);             // integer division: /
BasePort := (Slot + 1) shl 4;
IntNum -= IntNum2;   Inc(addr);   inc (len);
this.UseBackground := BackgoundBuffer <> 0;         // value of a relation in an assignment
call(GE_Sprite_Put);                                // calling an assembly label / class method
x : byte at $0E48;                                  // variable mapped to an absolute address
const SYS_BORDER_PORT : address = $0;               // there is also an `address` constant type
GAME_CARD_ID : string no_term = (6,"JOY+SN");
procedure Volume(SoundVolume : global byte); forward;
Player.Init(#PlayerBitmap, 0, 0, True);   Player.X := 30;     // class method, field
```
- Keywords and built-in names are **case-insensitive** (the units mix `Asm`/`asm`, `Inc`/`inc`, `Unit`/`unit` – derived).
- The units declare **every** procedure parameter as `global`; the argument must be placed into the unit's global variable before the call, and the asm reads it from there (`ld A,[TVC_Mode]`) – see 6.2.
- Some unit lines use a spelling that differs from the documented form (e.g. comma-separated parameter groups `SoundEx(Pitch : global integer, Duration, SoundVolume : global byte)`, a trailing `;` in the parameter list `Init(a : global byte; )`); the **documented** form uses semicolon separation.
- **Unsigned numbers:** since there are no negative numbers, a `< 0` test on integer parameters (e.g. `if (px1 < 0 …)` in [TVC.tru]) can never be true – only the upper-bound check matters (derived).

---

### 2.14 Bitwise operations [BIT] (`TRSE bitwise operations.txt`)

"Turbo Rascal supports bitwise operations" – the file's example, word for word:

```
var
  a : byte = %11001100;
  b : byte = %10101010;   // (in the file: $10101010 – a typo, the comments assume %10101010)
  c : byte;

begin
  c := a & b;    // bitwise AND  -> %10001000
  c := a | b;    // bitwise OR   -> %11101110
  c := a xor b;  // bitwise XOR (EOR) -> %01100110
end;
```
| Operation | Symbol | Note |
|---|---|---|
| AND | `&` | `x := x & $0F;` |
| OR | `\|` | `x := x \| $80;` |
| XOR | **`xor`** (as a word) | `c := a xor b;` |
| shift left | **`shl`** | `(Slot + 1) shl 4`; `lByte \| (hByte shl 8)` [256K] |
| shift right | `shr` | per [TUD] `x shr 2`; [BIT]/the units do not show it; the 6502 methods `RightBitShift`/`LeftBitShift` are not Z80 methods |
| bit test/toggle | – | `GetBit`, `ToggleBit` only on 6502/6809 |

- [RGC] writes XOR as `^` (`x := x ^ $FF;`), while [BIT] and the units use the word **`xor`** – in TRSE `^` is the sign of the pointer type (`^byte`); **use the word `xor` for the bit operation** (⚠ see 8.).
- Bitwise operations work on **unsigned** values (there are no negative numbers; the sources give no operation equivalent to NOT – `not` is for logical conditions).
- Binary expressions (`j := (a>b);`) give a 0/1 value [LS].

---

## 3. Built-in methods available on the Z80 [RGC method reference]

[RGC] lists the supported systems for each method. **On the TVC you can count on the Z80 (and Z180/GameBoy-Z80) methods; the others – e.g. `moveto`, `printstring`, `printdecimal`, `clearscreen`, `joystick`, `rasterirq`, `playsound`, `setsprite` – are specific to the C64 etc. and do not exist on the TVC.** The TVC equivalents are provided by `tvc.tru` / `GE.tru` (chapter 6). *Note:* the method examples often use C64 addresses (`^$D800`, `^$0400`) – the notation `^$xxxx` in the examples is an **address constant**; on the TVC, of course, TVC addresses are meant.

| Method | Z80 | Description [RGC] |
|---|---|---|
| `MemCpy(src, offset, dst, n)` | yes | copies 0–255 bytes (the slowest); parameter types: `a,a,i` |
| `MemCpyFast(src, offset, dst, n)` | yes | faster, **max. 127 bytes** |
| `Fill(address, value, n)` | yes | fills memory with `n` bytes (`a,b,i`) |
| `Peek(address, offset)` / `Poke(address, offset, value)` | yes | read/write a byte; `peek(arr,3)` ≡ `arr[3]` |
| `Inc(x)` / `Dec(x)` | yes | increment/decrement `x` by one (address, variable or array element) |
| `Lo(x)` / `Hi(x)` | yes | low/high byte of an address/pointer |
| `mod(a, b)` | yes | remainder (`i:=mod(i+1,10)`) |
| `Abs(x)` | yes | absolute value (byte, two's complement) |
| `Call(address)` | yes | calls the routine at the given address |
| `Nop(n)` | yes | inserts `n` `nop`s |
| `Loop()` | yes | infinite loop (`jmp *`) – "halts" the system |
| `Wait(n)` | yes (description is 6502) | "waits n·4+2 cycles" – the description and example are 6502; **no Z80 timing is given** |
| `ReturnValue(x)` | yes | see 2.7 |
| `Push()` / `Pop()` | yes | no help text for them in [RGC] |

The others (`Sqrt`, `Min`, `Max`, `Random`, `Rand`, `Swap`, `Atan2`, `LeftBitShift`, `GetBit`…) are, according to the pages, **not Z80** methods (6502/m68k/x86-specific).

---

## 4. The most important differences from (Turbo/Free) Pascal – quick table

| # | Topic | Usual Pascal | TRSE (Turbo Rascal) | Source |
|---|---|---|---|---|
| 1 | Target | runs anywhere | **native code for 8/16-bit retro machines**, via assembly, with a built-in assembler | [RGC][RB] |
| 2 | Types | signed `integer`, `real`, `char`, `set`, `file`, `record`… | only `byte`, `integer`, `long`*, `pointer`, `boolean`(=byte), `string`(=byte array), `incbin`, array, record, class. **No `real`/`char`/`set`/`file`** (not in the type list) | [LS] |
| 3 | `integer`, negative numbers | 16 bit **signed** (Turbo Pascal) | **16 bit unsigned (0–65535); there are no negative numbers in TRSE** (`byte` is also 0–255). Subtraction underflows (e.g. `0-1` = 255 / 65535) – **derived** | [LS][RB][user] |
| 4 | Assignment | `:=` | `:=`, also `+=`, `-=` | [RGC] |
| 5 | Array | `array[1..n] of T`, multi-dimensional | **`array[n] of T`, from 0**, **arrays of arrays forbidden** (flatten), no bounds checking, `array[]` + initial list, `BuildTable` | [LS][RB] |
| 6 | `for` | `for i:=a to b` – `b` **is included** | **the end value is NOT included**; `fori` is the inclusive one; `step`, `unroll` | [LS][RB] |
| 7 | Conditions | `if a and b > c` little parenthesising needed | **every nested condition must be parenthesised** (even when all are `and`); hierarchical parenthesising | [LS][RB] |
| 8 | `else` | `end else` / `;` restriction | **no `;` before `else`** | [LS] |
| 9 | Logical expression | value is `boolean` | `boolean` = `byte`; `j := (a>b)` allowed (from 0.16.158), but **not in an ordinary condition** | [LS] |
| 10 | Function | any return type | **only `byte`/`integer`/`boolean`**; the value is assigned to the function name | [LS] |
| 11 | Parameters, variables | on the stack, recursion | **static locations**; a `global` parameter uses the global of the same name; **the same name cannot be used for several variables even in different scopes** | [LS][RGC][RB] |
| 12 | Type checking | strict | **parameter type matching is important** (passing a byte where an integer is expected and vice versa can cause trouble) | [RB] |
| 13 | String | `string[n]`, length prefix | **byte array, null-terminated by default** (`no_term` switches it off); `cstring` is compile-time (RGC); string list = array of addresses | [LS][RGC] |
| 14 | Address / pointers | `@x`, `^T`, `New/Dispose` | **`#x` is the address**; `pointer`, `^byte`, `pointer of integer`; no dynamic memory allocation (not mentioned) | [LS] |
| 15 | Record | contiguous block | **its elements are stored in separate arrays** → **no pointer to a record**, **no array inside a record**; use **class** instead (sequential storage, methods, `this`; no inheritance/constructor) | [LS] |
| 16 | Array of objects | `m[i].x := 10` | **forbidden**; instead `pm := #monsters[i]; pm.x := 10;` | [LS] |
| 17 | Module | `unit … interface/implementation` | **`unit Name; var … procedure … end.`**; `@use "path/unit"`; access `Unit::name` (or `Unit_name`); built in at compile time; four levels (project/system/CPU/global) | [LS] |
| 18 | Preprocessor | `{$IFDEF}` | **`@define`, `@ifdef`, `@if`, `@else`, `@endif`, `@macro` (JavaScript)**, `@export`, `@raiseerror` | [LS] |
| 19 | Assembly | `asm … end` | **`asm("…")` as a string**, `repeat…repend` repetition | [LS] |
| 20 | Constant | `const x = 5;` | `const x : byte = 5;` (always with a type in the sources) and `@define` | [LS][RGC] |
| 21 | Number format | `$` hex | `$` hex, **`%` binary, `!` octal** | [LS] |
| 22 | Character | `char` | `'A'` is simply the byte code | [LS] |
| 23 | Memory control | – | `at` (absolute address), `volatile`, `incbin("file"[,address])`, `compressed` | [LS][RGC] |
| 24 | Procedure call | `P;` | **`P();`** always with parentheses | [LS] |
| 25 | Limits | run-time checking possible | **no** index or range checking | [LS][RGC] |
| 26 | Pascal elements the sources do not mention | `repeat…until`, `with`, `goto`, `downto`, sets, real numbers, recursion | **not described** – the full statement set of the described language is in chapter 2; there is no information about these (chapter 9) | – |

---

## 5. Records, classes, units – with examples [LS]

```
program SomeRecords;
var
    monster_type = record
        x,y : byte;
        color : byte;
        health : byte;
    end;
    player : monster_type;
    const noMonsters : byte = 10;
    monsters : array[ noMonsters ] of monster_type;
```
```
var
    Monster = class
        x,y : byte;
        color : byte;
        health : byte;
        procedure Draw();
        begin
             moveto(this.x, this.y,hi(screen_char_loc));   // the example is C64; there is no moveto on the TVC
             screenmemory[0] := 0;
        end;
    end;
    player : Monster;
    monsters : array[noMonsters] of Monster;
    pm : pointer of Monster;
...
pm := #monsters[3];     // points to the 3rd element
pm.x := 10;
pm.Draw();
monsters[3].Draw();     // ≡ pm.Draw();
```
- A **record** is like a "typedef"; its elements live in separate arrays (fast access on the 6502/Z80), hence there is no pointer to it and no array inside it.
- A **class** has sequential ("chunky") storage, has methods (`this`), can contain arrays and strings, and can be pointed to; an "early implementation": no inheritance, constructor, private/public.
- **Unit:**
```
Unit MyUnit;
var
   var1, var2 : byte;
   const ANumber : integer = 200;
procedure Proc1(var1 : global byte);
begin end;
end.
```
Usage: `@use "MyUnit"`, `MyUnit::Proc1(10);`, `array[ MyUnit::ANumber ] of MyUnit::Monster`. In assembler `MyUnit_var`.

---

## 6. TVC-specific part: the uploaded units (`TRSE/` directory)

### 6.1 Files, versions
| Unit / file | Author, version | Content |
|---|---|---|
| `TVC.tru` | Bery (Zsolt Bertók), 2023–2025, v. 2025-12-16 | Wraps the **TV-Computer ROM routines** (OS calls, `RST 30H`) and helper procedures: graphics mode, palette, border, text, line drawing, character definition, keyboard/joystick, sound, file handling, I/O |
| `GE.tru` | BerySoft (Zsolt Bertók), 2023–2026, v. 2026-08-18 | **Game Engine**: sprite/image/list classes, back screen, hardware scroll, raster IT, digital sound, keyboard/joystick/GameCard, text output with its own character set – **more extensive than the [GE] v0.1 description** |
| `TVC256K.tru` | v. 2026.09.03 (firmware v0.22) | Unit of the **"TVC256k++" expansion card** (card registers, sprites, SID, PSRAM/flash/DSK file system, mouse, BMP loading, math evaluator) |
| `music.tru` | Fast&Force – Béla Szalontai, 2024 (code parts from GE; the music data is produced by *SidDumpTVCGUI*, developed by kks) | **3-channel music player** using the sound interrupt |
| `TRSE bitwise operations.txt` | – | Bitwise operations (see 2.14) |
| `TVC sound hangmagasság értékek.txt` | – | Note name → PITCH table (see 6.8) |

The files do not contain the `@use` path of the units (units can be placed at one of the unit levels of TRSE, see chapter 5); calls use the unit name: `TVC::SetGraphicsMode(...)`, `GE::Init(...)`.

### 6.2 How a TRSE unit is written on the Z80 – the conventions (this shows how TRSE works)
1. **Parameter passing through global variables.** Every procedure parameter is `global`. The unit maps the parameters to **fixed RAM addresses** with the `at` modifier, in the TVC text editor work area (`$0E48–$0E97`, 80 bytes; [TVC.tru] uses `$0E48–$0E6C`, [GE.tru] uses `$0E70–$0EA7`):
```
Mode  : byte    at $0E48;     // $0E48 - $0E97: the TVC text editor work area
X1    : integer at $0E4E;
procedure SetGraphicsMode(Mode : global byte);
begin
   GraphMode := Mode;
   asm("
        ld  A,[TVC_Mode]       // reads the parameter from the unit's global variable
        ld  C,A
        rst $30                // TVC OS call
        db  $4                 // VMODE
   ");
end;
```
2. **Naming in assembly:** a unit variable is `Unit_Variable` (`TVC_Mode`, `GE_ImagePtr`, `TVC256K_BasePort`); a unit constant too (`TVC_SYS_BORDER_COLOR`); the pointer of a class instance is `GE_Sprite_this` (loaded into `IX`, fields accessed as `(IX+n)`); the label of a class method is `GE_Sprite_Put`.
3. **Addressing form:** in asm the value of a variable is `ld A,[TVC_X]`, storing is `ld (TVC_X),A`; **both the square-bracket and the round-bracket forms occur**, and comments inside the asm string can be `//` or `;//`.
4. **Return value on the Z80:** **byte/boolean in `A`**, **integer in `HL`** (e.g. `BlockRead`: `ld H,B / ld L,C`); a boolean is 0/1. A function's asm body ends with the `A`/`HL` value; some bodies end with an explicit `ret`, for others the compiler supplies the return.
5. **OS call:** `rst $30` + `db code` in the asm block (for the call codes see 6.3 and [ASM] chapter 5).
6. **Paging:** before `OUT ($02),A` the paging code must also be written into the variable `($0003)` (P_SAVE): `ld ($3),A` + `out ($2),A` – every unit does it this way ([ASM] chapter 2).
7. **Optimiser:** the compiler may omit procedures that are never referenced; that is why [GE.tru] calls `call(GE_Sprite_SetPosition);` at the end of `Init`, so that `SetPosition` is included.
8. **Self-modifying code:** `WriteText` writes the `InitCharSet` parameters into the operands of instructions (`ld (write_text_char_loop+1),BC`).
9. **Documentation comments:** the `/** … **/` blocks contain HTML-like markup (`<br/>`, `<ul><li>`), in Hungarian and English (`ENGLISH:`) – these go into the IDE help.
10. **System RAM usage (from the unit headers, decimal addresses):** `255–2815` sprite background buffers (the area of the text editor/ASCII screen and the definable characters), `3056–3655` tape work area (free when no file handling is used), `3696–3735` and `3736–3755` GE variables, `5300–5803` stack (5803→5300), `5888–6143` mirror table (sprite mirroring), `6144–6343` sprite list, `6344–6623` `List` objects, `5804–5887` and `6624–6638` BASIC work area (free). The TVC character images (`CreateCharImage`) start at `$100`.

### 6.3 `TVC.tru` – the TV-Computer ROM routines and helpers
**Constants:** `MEM_DEFAULT`=`$70`, `MEM_VID_ON`=`$50`, `MEM_FULL_64K`=`$B0`, `MEM_48K_VID`=`$90`; `GRAPHICS2`/`4`/`16` = 0/1/2; `PALETTE_*` (16 colours: `BLACK $00, DARK_BLUE $01, DARK_RED $04, DARK_MAGENTA $05, DARK_GREEN $10, DARK_CYAN $11, DARK_YELLOW $14, GRAY $15, BLACK2 $40, BLUE $41, RED $44, MAGENTA $45, GREEN $50, CYAN $51, YELLOW $54, WHITE $55`); `BORDER_*` (`BLACK 0, DARKBLUE 2, DARKRED 8, DARKMAGENTA 10, DARKGREEN 32, DARKCYAN 34, DARKYELLOW 40, GRAY 42, BLACK2 128, BLUE 130, RED 136, MAGENTA 138, GREEN 160, CYAN 162, YELLOW 168, WHITE 170`); `GR16_*` (colour index 0–15); `TEXT_STYLE_DEFAULT/NO_INK/TRANSPARENT/INVISIBLE` (0–3); `LINE_MODE_DEFAULT/OR/AND/XOR` (0–3); `JOY_UP`=2, `JOY_DOWN`=4, `JOY_FIRE`=8, `JOY_RIGHT`=32, `JOY_LEFT`=64; `SILENT_SOUND`=4095, `MAX_VOLUME`=15; system addresses: `SYS_TIMER`=`$0B1D`, `SYS_GRAPH_MODE`=`$0B13`, `SYS_BORDER_COLOR`=`$0B4F`, `SYS_INK_COLOR`=`$0B4D`, `SYS_PAPER_COLOR`=`$0B4E`, `SYS_TEXT_STYLE_FLAG`=`$0B50`, `SYS_LINE_MODE`=`$0B4B`, `SYS_LINE_STYLE`=`$0B4C`, port mirrors `$0B11`/`$0B12`/`$0B13`, `FILE_BUFFER_TYPE`=`$0B6B`.

**Screen / memory / raster:**
| Procedure | Effect (ROM call code, if any) |
|---|---|
| `SetGraphicsMode(Mode)` / `GetGraphicsMode() : byte` | OS `VMODE` (`$04`), clears the screen; the query returns the low bits of `$0B13` |
| `ClearScreen()` | fills the 16 kB VRAM with the `FillPattern` byte (VID paged in); the pattern is set by `TextBackground` |
| `Cls()` | OS `CLS` (`$05`) |
| `VRAMON()` / `VRAMOFF()` | paging `$50` / `$70` |
| `SetPalette(Nr, Color)` | `OUT ($60+Nr),Color` (Nr 0–3, Color ≤ 85) |
| `SetBorder(Color)` | writes the `$0B4F` variable and port `00H` |
| `WaitForSync()` | `HALT` (waits for the interrupt; `Delay` is built on it) |
| `SetRasterInterruptPos(LineNr)` | CRTC R14/R15 (ports `$70`/`$71`): `(LineNr div 4)·64+63` |
| `SetMemory(Mode)` / `GetMemoryMapping() : byte` | paging (`ld ($3),A`, `out ($2),A`) |
| `MemCopy(SourcePtr, DestPtr, Size)` | `LDIR` |
| `FillMem(DestPtr, Size, Pattern)` | fill with `LDIR` |
| `FastHLine(px1,py1,px2,Color)`, `FastVLine(px1,py1,py2,Color)`, `FastRect(px1,py1,px2,py2,Color)` | direct VRAM drawing **only in GRAPHICS 4** (256×240) |

**Text (OS):**
| Procedure | Effect |
|---|---|
| `GotoXY(X, Y)` | `BTEXT` (`$03`); X 1–64/32/16, Y 1–24 (top left = 1,1) |
| `Write(Text)` / `WriteAt(X, Y, Text)` | `VID_BKOUT` (`$02`); the text is a null-terminated `^byte`, 1–254 characters |
| `PlotTextAt(X1, Y1, Text)` | text at a logical graphics position (`BOFF`, `BABS`) |
| `SetColor(Color)`, `TextBackground(Color)`, `TextStyle(Style)` | set the `$0B4D`/`$0B4E`/`$0B50` system variables; `TextBackground` also sets `FillPattern` |
| `DefChar(CharCode, CharDataPtr)` | OS `DEFC` (`$0B`); 128–223, 10 bytes/character |
| `CreateCharImage(CharCode, Count, Background, Color)` / `PutCharImage(X,Y,CharCode,Count)` / `PutTransparentCharImage(...)` | builds a GRAPHICS 4 "character image" from defined characters (code 154–223, Count 1–80) and puts it on screen (the transparent version uses OR) |

**Graphics (OS, logical 1024×960 coordinates):** `PutPixel(X1,Y1)`, `Line(X1,Y1,X2,Y2)`, `LineRel(X1,Y1)`, `MoveTo(X1,Y1)`, `MoveRel(X1,Y1)`, `Rectangle(X1,Y1,X2,Y2)`, `Fill()` (`$0A`, fill from the current pen position), `SetLineStyle(Style)` (1–14), `SetLineMode(Mode)` (0–3), `FillRect(X,Y,Width,Height)` (byte coordinates: X 0–63, Y 0–239, with the `FillPattern` pattern), `VerticalBytes(X,Y,Count,Pattern)`. OS codes: `BABS` `$06`, `BREL` `$07`, `BON` `$08`, `BOFF` `$09`.

**Keyboard / joystick:** `ReadKey() : byte` (OS `KBD_CHIN` `$91`, waits), `IsPressed()`, `SpacePressed()`, `ReturnPressed()`, `EscPressed()`, `CtrlPressed()`, `AltPressed()`, `ShiftPressed()` (they read the `$0B51`… keyboard matrix variables), `Joystick(Nr, KeyCode) : boolean` (Nr 1 or 2: `$0B59` / `$0B5A`). **Caution:** the matrix variables are filled by the ROM interrupt handler; if you replace the interrupt handler (as `GE::Init` does!), they are not updated – use `GE::GetKeyboard`/`GetJoysticks`.

**Helpers:** `In(PortNr) : byte`, `Out(PortNr, Value)`, `Rnd() : byte` (`LD A,R`), `Delay(DelayTicks)` (× 20.096 ms, based on `WaitForSync`), `IntToStr(X1)` / `ByteToStr(Nr)` (the result is in the `TVC_NumStr` array, output: `TVC::Write(#TVC_NumStr)`), `Odd(Nr) : boolean`, `GetMemByte(MemAddr) : byte`.

**Sound:** `Volume(SoundVolume)` (0–15, through the `$0B13` port-6 mirror), `SoundOn()`, `SoundOff()`, `Sound(Pitch)` (0–4095; the sound plays until `NoSound()`), `SoundEx(Pitch, Duration, SoundVolume)` (OS `TONE_SET` `$33`; duration in 20 ms units, 1–255), `NoSound()`. Frequency: `195312.5 / (4096 − Pitch)` Hz.

**File handling (OS tape/disk calls):** `CreateFile(FileName)` (`CAS_CRTE` `$53`, max. 16 characters), `OpenFile(FileName) : boolean` (`CAS_OPEN` `$D3`), `CloseFile()` (`CAS_CLOSE` `$54`), `ByteRead() : byte` (`CAS_CHIN` `$D1`), `BlockRead(BlockData, BlockLength) : integer` (`CAS_BKIN` `$D2`; 0 = success, otherwise the number of bytes not read), `BlockWrite(BlockData, BlockLength) : integer` (`CAS_BKOUT` `$52`; **can be called only once per file**, saving in several parts is not possible).

### 6.4 `GE.tru` – the Game Engine (2026 version)
**Main concepts** (see also [GE] chapter 3): *direct-to-screen* (`DIRECT_TO_SCREEN`, also on 32K) and *back-screen* (`USE_BACK_SCREEN`, draws to the top 16 kB, 64K+ required) operation – comparison: 6.5. **`GE::Init(UseBackScreen)` rewrites the `$0038` interrupt entry** to a minimal handler (`out ($07),A / ei / ret`), so the system interrupt handler (keyboard matrix, clock) **does not run**; `EnableTVCITHandler` restores it (needed for file operations), `DisableTVCITHandler` switches it off again (saves the drawing time of 1–2 sprites per frame).

**Constants (selection):** `SCREEN_WIDTH`=64 (bytes), `SCREEN_HEIGHT`=240, `SCREEN_SIZE`=15360, `SCREEN_ADDR`=`$8000`, `BACK_SCREEN_ADDR`=`$C000`, `DIRECT_TO_SCREEN`=0, `USE_BACK_SCREEN`=1; `MEM_*` (as above); `GRAPHICS2/4/16`; `PALETTE_*` (in GE without underscore: `PALETTE_DARKBLUE`, `…DARKRED`, `…DARKMAGENTA`, `…DARKGREEN`, `…DARKCYAN`, `…DARKYELLOW`, `…GRAY`, `…BLACK2` …), `BORDER_*`; `GR4_COLOR0..3` (0, 240, 15, 255); `GR16_COLOR_*` (e.g. `…BLACK`=0, `…DARKBLUE`=3, `…RED`=204, `…GREEN`=240, `…WHITE`=255); `JOY_UP`=2, `JOY_DOWN`=4, `JOY_LEFT`=64, `JOY_RIGHT`=32, `JOY_FIRE`=8; `GAMECARD_JOY_UP/DOWN/LEFT/RIGHT/FIRE` = 1/2/4/8/16; `SCROLL_UP`=1 … `SCROLL_UP_LEFT`=8; animation types `LOOP_FORWARD`=0, `LOOP_PINGPONG`=1, `LOOP_BACKWARD`=2; digital sound: `DIGI_FREQ_8_KHZ`=232, `DIGI_FREQ_4_KHZ`=206, `DIGI_FREQ_2_KHZ`=158, `DIGI_TYPE_1x4BIT`=0, `DIGI_TYPE_2x4BIT`=1, `SOUND_IT_50HZ`=77; CRTC ports `CRTC_REG_PORT`=`$70`, `CRTC_DATA_PORT`=`$71`; keyboard matrix rows `KEYBOARD_0..7` = 2897–2904 (`$0B51`…), `JOY1_STATE`=2905, `JOY2_STATE`=2906.

**Key codes:** the `KEY_*` constants are 16-bit: the **high byte is the row's bit mask, the low byte is the matrix row number** (e.g. `KEY_4`=`$8000` (row 0, bit 7), `KEY_1`=`$4000`, `KEY_SPACE`=`$2007` (row 7), `KEY_RET`=`$1005`, `KEY_ESC`=`$0807`, `JOY1_FIRE`=`$0808`, `JOY2_LEFT`=`$4009`) (derived from the constants and the matrix comments). The rows of the matrix: 0: `4 1 Í 6 0 2 3 5`; 1: `7 Ö Ó É Ü 9 8 ^`; 2: `R Q @ Z ; W E T`; 3: `U P Ú [ Ő O I ]`; 4: `F A < H \ S D G`; 5: `J É Ü Ret Á L K Del`; 6: `V Y Lock N Shift X C B`; 7: `M = Space Ctrl Esc : . ? , Alt`; 8: `Left Right Acc Fire Down Up Ins`; 9 (joystick 2): `Left Right Acc Fire Down Up`.

**General procedures and functions (signatures from the unit):**
| Group | Signature – effect |
|---|---|
| Init | `Init(UseBackScreen : boolean)`; `EnableTVCITHandler`; `DisableTVCITHandler` |
| Memory | `SetMemory(Mode : byte)`; `GetMemoryMapping() : byte` |
| Screen | `SetGraphics(Mode)` (OS call, clears); `GetGraphics() : byte`; `SetGraphMode(Mode)` (mode change only); `SetPalette(Nr, Color)`; `SetBorder(Color)`; `WaitForSync()`; `SetRasterInterruptPos(LineNr)` (0–239); `SetRasterInterruptPosEx(LineNr, CharNr)` (CharNr 0–63); `SetScreenLines(ScreenLines)` (divisible by 4); `SetVerticalSyncPos(VertSyncPos)` (default 66) |
| Scroll (CRTC, **direct mode only**) | `ScrollUp(UpdateSpritePos)`, `ScrollDown(UpdateSpritePos)` (4 pixel lines per step), `Scroll(ScrollDirection, UpdateSpritePos)` (8 directions), `ResetScroll()` |
| Graphics | `ClearScreen(Pattern)`; `FillRect(X,Y,Width,Height,Pattern)`; `FillRectAtPos(Position,Width,Height,Pattern)`; `VBytesLine(Position,Count,Pattern)`; `HBytesLine(Position,Count,Pattern)`; `PutByte(Position,Pattern)`; `GetMemByte(MemAddr) : byte`; `GetMemInt(MemAddr) : integer` |
| Back screen | `CopyBackScreenToScreen`; `CopyBackScreenRectToScreen(X,Y,Width,Height)`; `CopyBackScreenRectFromPosToScreen(Position,Width,Height)` |
| Keyboard | `GetKeyboard` (reads the matrix – **before every `Pressed`/`KeyPressed`**); `Pressed(KeyCode : integer) : boolean`; `KeyPressed() : boolean` |
| Joystick | `GetJoysticks`; `Joystick(Nr, JoyCode) : boolean` (Nr: 1, 2 = built-in/2nd joystick; **3, 4 = the GameCard joysticks**); `InitGameCard()` (identifies the GameCard from the `"JOY+SN"` string in the slots' card-RAM area; joystick ports `$12/$13`, `$22/$23`, `$32/$33`, `$42/$43`) |
| Sound | `SoundOn`, `SoundOff`, `Sound(Pitch : integer)`, `NoSound`, `Volume(SoundVolume)` |
| Digital sound | `DigiSoundOn(Frequency, DigiSoundType)` (enables the **sound interrupt**, disables the raster interrupt; 4 kHz/1×4 bit ≈ 12.6 %, 2×4 bit ≈ 20 % CPU); `DigiSoundOff`; `PlayDigiSound(SoundEffect : pointer)` (4-bit sample; made with Audacity + the *TVC digi* utility from 8-bit WAV); `WaitForDigiSoundSync` (instead of `WaitForSync`); `IsDigiSoundPlaying : boolean` (1×4 bit); `Is2x4bitDigiSoundPlaying : boolean` |
| Text | `InitCharSet(CharSetPtr, CharSetImgWidth, CharWidth, CharHeight)` (mandatory before `WriteText`); `WriteText(X, Y, Text)` (X 0–63 bytes, Y 0–239 pixels; the character-set image covers ASCII 32–90 (space to Z), the Hungarian accented letters have codes 128–136 (capital: Á É Í Ó Ö Ő Ú Ü Ű) and 144–152 (small) – according to the unit's comment) |
| Helpers | `In(Nr)`, `Out(Nr,Value)`, `Rnd() : byte`, `Delay(DelayTicks)`, `MicroDelay(Count)`, `Odd(Nr)`, `IntToStr(IntNum : integer) : integer` (result in `GE_NumStr`, `#GE_NumStr`), `ByteToStr(Nr)`, `FillMem(MemAddr, Size, Pattern)`, `MemCopy(SourcePtr, DestPtr, Size)`, `CopyLines(SourcePtr, DestPtr, ScreenLines)`, `ZX7Decompress(SourcePtr, DestPtr)` |

**Sprite handling – group procedures:** `ResetSpriteList()` (clear the list, free the buffers), `InitSpriteMirroring()` (256-byte mirror table at `$1700`), `RenderAllSprites` (restores their backgrounds, draws them, saves the backgrounds), `RenderScrollSprites`, `CopyAllSpritesToScreen`, `SaveAllSpritesBackground`, `RestoreAllSpritesBackground`, `DrawAllSprites`, `PutAllSprites`, `PutScrollSprites`, `PutAllSpritesWithMirroring`. According to the unit's comment the sprite list capacity is 100 entries (`6144…6343`, 2 bytes/entry).

**`GE::Sprite` class** (39 bytes; fields, according to the unit's comments): `Visible` (0), `SpriteType` (1: 1 = unmasked, 2 = masked), `Data` (2–3), `Background` (4–5), `Position` (6–7), `LastPosition` (8–9), `VisibleState` (10, internal), `Width` (11, bytes), `Height` (12, pixel lines), `Size` (13–14), `X` (15, 0–63), `Y` (16, 0–239), `LastX`, `LastY`, `ToNextRow`, `AnimSet`, `AnimType`, `AnimPhaseCount`, `AnimPhaseNr`, `WasAnimated`, `AnimDirection`, `UseBackground`, `GroupNr`, `AnimDelay`, `AnimDelayCountdown`, `LastAnimSprite`, `Mirrored`, and the freely usable `State`, `Direction`, `Timer`, `Counter`, `Delay`.
| Method | Effect |
|---|---|
| `Init(ImagePtr, X, Y, GetBackgroundBuffer)` | initialisation |
| `Put` / `SmallPut` / `PutMirrored` / `ScrollPut` | overwrite put (fast-large / small-slow / mirrored / for scrolling) – unmasked sprite |
| `Draw` / `DrawMirror` / `ScrollDraw` | masked drawing with background saving; does **not** use `SP` |
| `FastDraw` / `FastDrawMirror` / `ScrollFastDraw` | fast masked drawing; **uses `SP`, disables interrupts** |
| `Render` / `ScrollRender` / `ScrollFastRender` | put according to type (background restore + save + `Draw`/`Put`) |
| `Show` / `Hide` | sets `Visible` for the next `RenderAllSprites` |
| `SetBackground(Buffer)`, `SaveBackground`, `RestoreBackground`, `ScrollSaveBackground`, `ScrollRestoreBackground` | background handling |
| `CopyToScreen` | from the back screen to the screen |
| `SetPosition()`, `UpdateLastPos` | position calculation from `X`,`Y`; update of the last position |
| `MoveLeft`, `MoveRight` (+`By2`), `MoveUp`, `MoveDown` (+`By2`, `By4`, `By8`) | position stepping (no `SetPosition` needed) |
| `Collided(Sprite2 : pointer) : boolean` | collision with one sprite |
| `CollidedWith(GroupNr / List) : integer` | collision with a member of a group/list; the result is the address of the sprite found, 0 if none |
| `InitAnimation(AnimPhaseCount, AnimDelay, AnimType)`, `Animation()`, `ResetAnimation(ImageSet)` | animation; the phases follow each other in the data; `ResetAnimation(#Anim+3)` – the +3 skips the sprite-data header (type, width, height) |

**`GE::Image` class** (11 bytes: `Bitmap`, `Position`, `Width`, `Height`, `Size`, `X`, `Y`, `ToNextRow`): `Init(ImagePtr, Width, Height)` (width 1–64 bytes, height 1–255), `Put`, `FastPut`, `PutToPos`, `PutRect(StartX, StartY, Width, Height)`, `ScrollPut`, `ScrollPutToPos`, `SetPosition()`, `MoveLeft/Right/Up/Down` (+`By2`, `By4`).

**`GE::List` class:** an address list of at most **20 elements** (sprites, the address of any variable/area): `Init()`, `Add(ItemAddr)`, `Count : byte`, `Get(Nr) : integer`, `Clear()`; the list's memory is allocated from `ListsPtr` (41 bytes/list). Example: `enemy := PlayerSprite.CollidedWith(EnemyList); if enemy > 0 then …`.

### 6.5 The two modes of the Game Engine (according to the [GE] v0.1 description)
| | Direct-to-screen | Back-screen |
|---|---|---|
| Where it draws | into the VIDEORAM | into the top 16 kB (page 3), from where only the changes are copied |
| Machine | works on 32K too | 64K or 64K+ |
| Advantage | faster; no +16 kB needed; smooth movement in sync with the refresh; **hardware scroll works only here** | more masked sprites; no flicker |
| Disadvantage | ~4–6 medium masked sprites per frame without flicker | +16 kB, slower |

**Memory paging rules for TRSE programs** ([GE] 6.1): the VIDEORAM can be paged **only into page 2**; in direct mode it must be paged in before every screen operation (`SetMemory(MEM_VID_ON)`); **if the program is ≤ 25 kB**, once at the start of the program is enough; if it is larger, the code also extends into page 2, so VID may be paged in only for the duration of the screen operation and then switched back to `MEM_DEFAULT`/`MEM_FULL_64K`; **the procedures that perform screen operations must be placed at the beginning of the source** (so that they compile into pages 0–1). The back-screen `Init` automatically pages `U0,U1,U2,U3`; for manual screen writes (level, score) paging VID in is the programmer's job.

### 6.6 `TVC256K.tru` – the "TVC256k++" expansion card
- The card's **I/O base port** depends on the slot: slot 0–3 → `$10`, `$20`, `$30`, `$40` (`SetBasePort(Slot)`: `(Slot + 1) shl 4`); `DetectCard() : byte` scans the start of the card memory of the 4 slots for the identifier **`"256k++"`** (slot RAM from `$0040`, in 48-byte steps) and returns the base port (0 = no card).
- Access: `WriteReg(Reg, Val)` / `ReadReg(Reg)` (+ `WriteRegSec`/`ReadRegSec`), `ExecFunction(FuncCode)`, `GetFunctionResult()`, `WaitForFunction()`, `ExecMultiFunction(Count)`; the register space: sprite registers (`$00…$9E`), screen (`$A0…$A9`), memory paging (`$B0…$B7`, PSRAM), function call and drive selection (`$C0…$CA`), USB/mouse (`$D0…$D6`), vSID (`$E0…`, SID registers `$00…$18`).
- Function groups (procedure names from the unit): **memory** `SetP2FastPage`, `SetP3FastPage`, `SetP2SlowPage`, `SetP3SlowPage`, `MemoryMoveShort/Full/FromSlow/ToSlow`, `MemoryMoveChunks…`; **sprite** `SetSpritePos`, `EnableSprite`, `SetSpritePhase`, `SetSpriteColorMode`, `SetSpriteForeground`, `GetSpriteSpCollisions`, `GetSpriteBgCollisions`, `UploadSprite`, `LoadSpriteFile`, `MirrorSpritePhase`; **screen/graphics** `SetVideoMode`, `SetBorderColor`, `SetScroll`, `ClrScrText`, `ClrScrBitmap`, `PrintStringASCII`, `SetPenColor`, `SetDotColor`, `DrawLine`, `DrawRect`, `FillRect`, `DrawEllipse`, `FillEllipse`, `ScanlineFloodFill`, `CopyImageBlock`, `CopySubImage`, `LoadBMP`, `DecompressZX7`, `WaitRasterLine`, `GetRasterLine`; **file system** `OpenFile`, `CloseFile`, `ReadFile`, `WriteFile`, `FileSeek`, `OpenDir`/`ReadDir`/`CloseDir`, `MkDir`, `ChDir`, `DelFile`, `RenameFile`, `GetStat`, `MountDSK`/`UnmountDSK`, `CreatePsramDrive`, `DeletePsramDrive`; **sound** (vSID, 3 voices): `WriteSID`, `ReadSID`, `SetSIDVolume`, `SetSIDVoiceFreq`, `SetSIDVoicePW`, `SetSIDVoiceControl`, `SetSIDVoiceEnvelope`, `SilenceSID`; **mouse** `GetMouseButtons`, `GetMouseDelta`, `SetMouseSpeed`; **math** `EvalMath`, `EvalMathInt`, `GetMathResultType/Int`; **version** `GetFwVersion…`. The functions' parameters go through the unit's global variables, like in the other units (6.2).
- The card's hardware description is not in the sources; work with it **only from the unit's own names and comments**.

### 6.7 `music.tru` – 3-channel music player
`Init(interrupt_freq : byte)` – the interrupt frequency can be **`INTERRUPT_FREQ_8491`** (`$E9`) or **`INTERRUPT_FREQ_5008`** (`$D9`) (it does not change any interrupt, it only prepares the frequency table); `Play(data_pointer : pointer; bpm : integer; graphics_mode : byte)` – the music is played by the sound interrupt (`bpm` 60–6000; `BPM_SID_8491`=500, `BPM_SID_5008`=884; `graphics_mode`: `GRAPHICS_MODE_2/4/16` = 0/1/2; BPM = `14153/(IT frequency/6/50)`, i.e. the frame playing frequency for 50 Hz); `Stop()` (stops and restores the TVC interrupt); `IsMusicFinished() : byte` (0 = playing, 255 = finished – then `Stop()` is needed).
**Restrictions while playing:** the **CRTC cursor interrupt is disabled**; `HALT` wakes at the sound-interrupt frequency (8491/5008 Hz), not at 50 Hz; the interrupt **uses the shadow registers (`BC'`, `DE'`, `HL'`, `AF'`) and `IX`, `IY`**, so the main program may not use them; `SP` must not be used as a register. Music command codes: `MUTE`=86, `FINISH`=253, `SKIP`=254, `LOOP`=255, `FRQINC00…0F`=87…102, `FRQDEC00…0F`=103…118, `ADSR00…0F`=119…134 (volume envelopes). The file does not describe the binary format of the music data (it is produced by *SidDumpTVCGUI*).

### 6.8 PITCH table [PITCH] (`Sound(Pitch)`, `SOUND PITCH`)
Note name ("H" is the German h/B; the table takes A3 as 440 Hz):

| Octave | C | C# | D | D# | E | F | F# | G | G# | A | A# | H |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | – | – | – | – | – | – | – | 110 | 334 | 545 | 744 | 932 |
| 1 | 1110 | 1277 | 1436 | 1585 | 1726 | 1859 | 1984 | 2103 | 2215 | 2320 | 2420 | 2514 |
| 2 | 2603 | 2687 | 2766 | 2840 | 2911 | 2977 | 3040 | 3099 | 3155 | 3208 | 3258 | 3305 |
| 3 | 3349 | 3391 | 3431 | 3468 | 3503 | 3537 | 3568 | 3598 | 3626 | 3652 | 3677 | 3701 |
| 4 | 3723 | 3744 | 3763 | 3782 | 3800 | 3816 | 3832 | 3847 | 3861 | 3874 | 3887 | 3898 |
| 5 | 3909 | 3920 | 3930 | 3939 | 3948 | 3956 | 3964 | 3971 | 3978 | 3985 | 3991 | 3997 |
| 6 | 4003 | 4008 | 4013 | 4018 | 4022 | 4026 | 4030 | 4034 | 4037 | 4041 | 4044 | 4047 |
Frequency: `f = 195312.5 / (4096 − PITCH)`; 4095 = silence. (In the [BASIC] sound table "middle C" = 3349 = C3 here.)

---

### 6.9 Experience knowledge base and known compiler bugs [TUD][BUG] (`TRSE/TRSE_TVC_Tudastar.md`, `TRSE/TRSE_Forditasi_Hibak_es_Buktatok.md`)

These two documents were written by the repository owner from the experience of their own TVC TRSE projects (Super Mario, TVC256k, 2dfx, Game Engine, Shikaku, Quoridor, music player, demos); **the statements about the compiler are based on inspecting the generated Z80 assembly**. What follows **supplements** (does not narrow) the language description of chapter 2; where it differs from the public sources, the table in chapter 8 marks it.

**A) Language rules according to experience**

- **Function/procedure:** `return` and `exit;` are **not keywords** (compile error or "unknown variable" error). The return value is the value assigned to the function name, **once**; instead of an early exit use a local `res` variable that gets assigned to the function name at the end: `res := false; if (x < 10) then begin res := true; end; IsValid := res;`. Return types: `byte`, `integer`, `boolean`. A procedure returns no value.
- **No `var` parameters** (`procedure P(var px : integer)` is wrong). Workaround: a global helper variable, function return or `pointer`.
- **Modulo:** there is no `%`; use the `mod(a, b)` function, or `t := value / 10; e := value - t * 10;`. Division: `/` or `div`.
- **Bitwise operations:** `&` (AND), `|` (OR), `^` (XOR), `shr` (right), `shl` (left); logical: `and`, `or`, `not`. ⚠ [BIT] and the units use the word `xor` for XOR (chapter 8, row 2) – of the two spellings, the [BIT]/unit form is the one proven in the units.
- **Conditions:** the whole expression in outer parentheses (`while (condition) do`, `if (condition) then`); in a compound condition every relational term in its own parentheses, and **`and`/`or` chains must be parenthesised in pairs**: `if (((A) and (B)) and (C)) then`; wrong: `if (A and B and C) then`. `not` produces a warning (*NOT used within conditionals will apply to the individual expressions*), so for a boolean variable use `(x = false)`, otherwise `<>`.
- **Waiting for a key:** `while (true) do begin GE::GetKeyboard(); if ((GE::Pressed(GE::KEY_SPACE) = true) or (GE::Pressed(GE::KEY_RET) = true)) then begin break; end; end;`. When handling a key press you **must wait for the release** (`while (GE::Pressed(GE::KEY_F)) do GE::GetKeyboard();`), otherwise the action runs hundreds of times a second.
- **Types:** only unsigned integers (`byte` 0..255, `integer` 0..65535), no negative/fractional numbers; subtraction underflows (`7 - 8 = 255` for byte, `65535` for integer). Difference/distance: `if (a > b) then d := a - b else d := b - a;`. Fractions: fixed-point arithmetic (value·256 or ·100) or inline asm.
- **Array:** `array[size] of type`, from 0; **with an initial-value list the size must be omitted**: `palya : array[] of byte = (1,2,3);` (`array[16] of byte = (…)` is wrong).
- **String constant in parentheses:** `TxtTitle : string = ("SUPER MARIO");` (without parentheses the parser crashes: *Fatal error during parsing*). Text containing byte codes (e.g. accented letters) **cannot be given directly as a parameter** (`DrawText(x,y,c,"a",128,"b")` – the commas are taken as parameter boundaries, "Requires 4 parameters, not 8"): declare it in the `var` part and pass it as `#str`: `strMenu1 : string = ("1. EMBER vs EMBER (2 J", 128, "t", 129, "kos)"); … DrawTextPix(40, 95, 3, #strMenu1);`.
- **`case`:** the `else` branch gives an error (*Expected LPAREN but found ELSE*) – it is advisable to use `if / else if / else`.
- **Array of structures:** `enemies[i].x := 10;` crashes the compiler – use parallel arrays: `enemy_x : array[10] of byte;`. Direct indexing of a `pointer` (`p[i]`) does not compile correctly according to [BUG]; pointer stepping or `ld a,(hl)` is recommended (the [TUD] however shows `p := $8000; val := p[0];` – ⚠ see chapter 8).
- **`for` / `fori`:** the end value of `for` is **not included** (`for i := 0 to 8` → 0..7, the generated code is `inc` then `cp 8 / jr nz`), `fori` is inclusive (`fori i := 0 to 8` → 0..8). Optional: `step`, `unroll`, `break`. Walking a 9×9 board with `for r := 0 to 8` skips the 8th row/column; with 64 columns `for col := 0 to 63` does not draw column 63.

**B) Inline assembly and how the compiler works**

- `Asm(" … ");`. Procedure parameter: `localVariable_<Procedure>_<Parameter>` (e.g. `ld a,(localVariable_DrawTextPix_text_color)`); unit variable: `<Unit>_<Variable>` (e.g. `ld a,(TVCGraph4_Y)`).
- **Do not give a variable/parameter a Z80 register name** (`a b c d e h l af bc de hl sp ix iy`): TRSE silently renames it (`localVariable_Procedure_varPrefixed_bc`), so a manual `localVariable_Procedure_bc` reference gives a *Symbol undefined* error. Use descriptive names (`blockCol`, `targetPtr`).
- **A parameter can be reached from asm only if it is a `global` parameter:** `procedure DrawTextRaw(global textPtr : pointer);` – without it the parameter goes onto the stack and the address referenced from asm becomes `$0000`.
- **`IX`/`IY`:** procedures with local variables use `IX` (sometimes `IY`) as a frame pointer; if inline asm or an interrupt routine modifies it, **save/restore it** (`push ix / push iy … pop iy / pop ix`), otherwise after returning from the procedure the program reads `$0000` instead of the local variables.
- **In an OrgAsm block an operand cannot be an expression:** `ld bc, 8 * 64`, `ld hl, $8000 + 128` ❌; precomputed literal: `ld bc, 512`, `ld hl, $8080` ✅.
- **The optimiser does not see calls inside `Asm`:** a Pascal procedure that you call only from inline asm (`call _CalcRowAddr`) counts as "dead code" and is left out of the binary. Solution: a dummy call at the start of the main program (`if (false) then _CalcRowAddr();`) or write the helper completely in asm. It deletes **empty wait loops** (`for i := 0 to 1000 do;`) – use a hardware timer (`$0B1D`) or a `djnz` loop.

**C) Known code-generation bugs (TRSE produces wrong machine code without an error message) [BUG]**

1. **Register stomping in a compound condition:** `if (mario_y < enemy0_y + enemy0_h - 2) then` – the left side goes into `B`, then the evaluation of the right side overwrites `B`; the condition is almost always true. Fix: precompute the right side into a helper variable (`enemy_bottom := enemy0_y + enemy0_h - 2; if (mario_y < enemy_bottom) …`) or write it in asm.
2. **The left side of a multiplication becomes zero in a compound address computation:** `bump_src := $C000 + ((chk_tid - 1) * 64) + (wcol & 3);` – the generated code is `ld hl,0 / call mul_16x8`, so the product is 0. Fix: manual shifting in asm (·64 = 6× `add hl,hl`).
3. **Addition instead of constant subtraction** (`add/adc` instead of `sub/sbc`) in counters, e.g. when testing the end of a file/music; the remaining size then never runs out. Fix: a direct hardware byte counter or a manual 16-bit subtraction (`or a / sbc hl,de`).
4. **`peek(address, page)` generates no memory read on Z80** (C64-specific); the target variable gets whatever value is left in the register. Fix: `pointer` (`p := $8000; val := p[0];`) or inline asm (`ld a,($0B59) / ld (joy_val),a`).
5. **`GE::Sprite.Init` – the `GE_Size` bug:** `Size := Width * Height` was lost; `GE.tru` contains a manual fix (`ld (GE_Size),HL`).

**D) TVC-specific notes from the knowledge base [TUD]**

- **Memory:** default state (`$70`): LAP0 ROM, LAP1 system memory, LAP2 user RAM/VRAM place, LAP3 user RAM/back screen. VRAM on: port `$02` = `$50` (VRAM in the range `$8000..$BBFF`, 15 360 bytes), off: `$70`. (Details: [ASM] chapters 2 and 4.)
- **G4 (256×240):** 64 bytes/raster line; the 8×10-pixel character is **2 bytes wide** in VRAM, at most 32 characters per row. **Overflow:** if `X + length*8 > 256`, the text wraps to the left edge of the next raster line; text length ≤ (256 − X) / 8 (e.g. X = 174 → at most 10 characters).
- **G4 pixel bits in a byte:** pixel 0 b7+b3, pixel 1 b6+b2, pixel 2 b5+b1, pixel 3 b4+b0. Colour-mask table (4 pixels × 4 colours): `col_tab : array[16] of byte = (0,0,0,0, 128,64,32,16, 8,4,2,1, 136,68,34,17);`.
- **TVCGraph4:** `HLineDirect(X1, Y, X2, Color)` (`Y` is the 2nd, `X2` the 3rd parameter), `VLineDirect(X, Y1, Y2, Color)`; before the loop writing the middle bytes the mask must be loaded with `ld E,A`, otherwise you get a dashed line / hollow circle fill. Flicker-free movement: instead of a full redraw, erase only the old position and draw the new one.
- **Palette (codes):** `$00` black, `$01` dark blue, `$04` dark red, `$05` dark magenta, `$10` dark green, `$11` dark cyan, `$14` dark yellow, `$15` grey, `$41` blue, `$44` red, `$45` magenta, `$50` green, `$51` cyan, `$54` yellow, `$55` white (names: `PALETTE_*`; for the per-unit spelling see row 5 of chapter 8).
- **Sound:** `GE::Volume(8); GE::Sound(3909); TVC::Delay(1); GE::SoundOff();`; PITCH examples: C1 1110, G1 2103, C2 2603, G2 3099, C3 3349, E3 3503, G3 3598, C4 3723, E4 3800, G4 3847, A4 3874, C5 3909, E5 3948, G5 3971, A5 3985, C6 4003, E6 4022, G6 4034.
- **Digital sound (`GE`):** `GE::DigiSoundOn(GE::DIGI_FREQ_4_KHZ, GE::DIGI_TYPE_1x4BIT);` at start-up; `sfx : incbin("lepes.bin");` then `GE::PlayDigiSound(#sfx);`. **The sound IT is 4000 Hz** (instead of 50 Hz), so `TVC::Delay` becomes 80 times faster – for frame waiting use `GE::WaitForDigiSoundSync()` (`for i := 0 to frames do GE::WaitForDigiSoundSync();`); the end of playback is shown by `GE::IsDigiSoundPlaying()`.
- **Large sound sample in U2:** `sfx_win : incbin("win.bin", $8000);`, before playing `GE::SetMemory(GE::MEM_DEFAULT)` (U2 at `$8000`). **Pitfall:** after the sound has finished, the shadow `HL'` points to the end of the `$8000..$BFFF` range; if you page the VRAM back, the 4 kHz IT starts sending pixel bytes to port `$06` and the picture jumps to G2 mode. **Solution before paging back:** `di / exx / ld hl, GE_NoDigiSoundIsPlaying / exx / ei`, then `GE::SetMemory(GE::MEM_48K_VID)`, finally G4 mode: `ld a,1 / out ($06),a`.
- **Full-screen picture in U3:** `img : incbin("focim.bin", $C000);` (256×240 G4 = 15 360 bytes); with `GE::SetMemory(GE::MEM_48K_VID)` (`$90`) VRAM is at `$8000` and U3 at `$C000`. Mosaic display: 16 × 15 = 240 blocks of 16×16, in two waves (even, then odd chessboard squares); erasing in the reverse order.
- **Hungarian accents in `font1280.bin` (8×10):** Á 128, É 129, Í 130, Ó 131, Ö 132, Ő 133, Ú 134, Ü 135, Ű 136; á 144, é 145, í 146, ó 147, ö 148, ő 149, ú 150, ü 151, ű 152.
- **Input:** in a TVC game the main button is `KEY_SPACE` and `JOY1_FIRE` (avoid `ENTER`); movement `KEY_W/S/A/D` or `JOY1_UP/DOWN/LEFT/RIGHT`; the floating lines of an unconnected joystick (e.g. the 2nd) can give a false signal. Key constants: `KEY_A..KEY_Z`, `KEY_0..KEY_9`, `KEY_SPACE`, `KEY_RET`, `KEY_ESC`, `KEY_CTRL`, `KEY_SHIFT`, `KEY_LOCK`, `KEY_ALT`. **Timer:** `$0B1D` (16-bit, increments every ~20.096 ms).

## 7. Sample program (assembled from the documented calls – **not run, derived**)

```
program TVCHello;
var
    PlayerBitmap : incbin("sprites/Player.bin");
    Player       : GE::Sprite;

begin
    GE::SetGraphics(GE::GRAPHICS4);
    GE::SetPalette(0, GE::PALETTE_BLACK);
    GE::SetPalette(1, GE::PALETTE_WHITE);
    GE::SetBorder(GE::BORDER_DARKBLUE);
    GE::SetMemory(GE::MEM_VID_ON);             // VIDEORAM into page 2 (small program)
    GE::Init(GE::DIRECT_TO_SCREEN);
    Player.Init(#PlayerBitmap, 0, 100, True);
    Player.SaveBackground;
    while (true) do
    begin
        GE::WaitForSync();
        GE::GetKeyboard();
        if (GE::Pressed(GE::KEY_SPACE)) then Player.MoveRight;
        GE::RenderAllSprites;
    end;
end.
```
The `@use` line depends on the actual path of the unit (the files do not give it).

---

## 8. Source contradictions and inaccuracies

| # | Topic | Statements | Recommendation |
|---|---|---|---|
| 1 | **Sign of `integer`** | [RGC]: "16-bit signed"; [LS], [RB]: unsigned | **Unsigned (0–65535); in TRSE there are only positive integers** (user confirmation). Examples like `x := -1` in [RGC] (and the `< 0` tests in the units) are therefore ineffective |
| 2 | **XOR symbol** | [RGC] and [TUD]: `^`; [BIT] and the units: the word **`xor`** | `xor` appears in the units and [BIT] (proven); `^` is also usable according to [TUD]/[RGC] – if one does not compile, try the other |
| 3 | **Initial value in the [BIT] example** | `b : byte = $10101010;` (hex), but the comments assume `%10101010` | binary `%10101010` is correct |
| 4 | **Assignment in the [GE] v0.1 examples** | `PlayerSprite.X = …` (`=`) | `:=` (the [GE.tru] examples also write `:=`) |
| 5 | **Name of the palette constants** | in TVC.tru `PALETTE_DARK_BLUE`, `PALETTE_DARK_CYAN` (with underscore); in GE.tru and in [GE] `PALETTE_DARKBLUE` | **differs per unit**: `TVC::PALETTE_DARK_CYAN`, `GE::PALETTE_DARKCYAN`; `BORDER_*` has no underscore in either |
| 6 | **`SpriteType`** | the [GE] variable table has the typo "-1: simple" | 1 = unmasked, 2 = masked |
| 7 | **Separator of parameter groups** | documented: `;` (`a,b:byte; c:pointer`); `SoundEx` in [TVC.tru] uses a comma | `;` |
| 8 | **Code examples on the [LS] page are faulty** | `if (a*2=b*3) then=return() …`, `integeger`, the `ReturnValue` example is a copy | take the textual rules |
| 9 | **Description of `Wait`** | marks Z80, the description is 6502 | no Z80 timing is given |
| 10 | **Name clashes between scopes** | [RB]: not allowed | unique names |
| 11 | **Octave numbering of note names** | the [PITCH] file has A3 = 440 Hz (3652); the comment in [TVC.tru] says "octave 4, #A (466.16 Hz) = 3677" (in [PITCH] this is A#3) | the table values agree, only the octave numbering differs |
| 12 | **`Joystick` in two units** | `TVC::Joystick(Nr, KeyCode)` reads the ROM matrix (the system IT is needed), `GE::Joystick(Nr, JoyCode)` works after `GetJoysticks`, 3–4 = GameCard | after `GE::Init` use the GE version |
| 13 | **Indexing a `pointer`** | [TUD]: `p := $8000; val := p[0];` works (instead of `peek`); [BUG] 5.4: direct indexing of a `pointer` does not compile correctly | array/pointer use as in 2.4; if `p[i]` gives wrong code, use pointer stepping or asm |
| 14 | **`return`/`exit`, `var` parameter, `case … else`, `%`** | per [TUD]/[BUG] there is no `return`/`exit`, `var` parameter, `%`, and `case … else` gives an error; the public sources do not discuss this | `mod()`, function-name assignment, `if/else if` |
| 15 | **Z80 code-generation bugs** | [BUG] documents five bugs (6.9/C) | avoid them as in chapter 6.9 |

---

## 9. What the sources do NOT document (so do not assume)

- The symbol for bitwise **NOT**; **`shr`** is mentioned only by [TUD] (neither [BIT] nor the units show it).
- **`downto`**, **`repeat…until`**, **`goto`**, **`with`**, sets, real numbers, recursion – the sources do not write about them (the statement set described in chapter 2, however, is fully valid).
- Details of **Z80 code generation** (how integer multiplication/division is done, speed), except for the `A`/`HL` return convention.
- The **placement of code/data in the memory pages**, the output file format and the way of loading/starting on the TVC, the name of the TVC **system define**.
- The `@use` path of the units; the hardware description of the `TVC256k++` card; the music data format of `music.tru`; the exact layout of the character-set image of `GE::WriteText` (there is nothing more than this description).
- The JavaScript object set of macros/`BuildTable` beyond the examples.

---

## 10. Tips for an AI writing TRSE code for the TVC

1. **`:=` is assignment**, `=` is equality; compound: `+=`, `-=`; bitwise: `&`, `|`, **`xor`**, `shl`.
2. **Only positive integers**: `byte` 0–255, `integer` 0–65535; no negative numbers, subtraction underflows.
3. **The end value of `for` is not included**; use `fori` for inclusive; `step`, `unroll`, `break`, `continue` can be used.
4. **Parenthesise every compound condition**; no `;` before `else`.
5. **A function's return value can be given only once** (a single assignment to the function name; for a conditional value, a local variable + one final assignment).
6. **`#` for addresses**: `p := #array;`; arrays from 0, no bounds checking; no arrays of arrays.
7. **Unique variable names** (including parameters); a procedure parameter `global` ⇒ the same name on the caller side too.
8. **Record vs class:** a pointer or array inside the type ⇒ class; write a field of an array element of objects through a pointer.
9. **Page VID in before a screen operation** (`SetMemory(MEM_VID_ON)`); put the screen procedures at the start of the source; for a large (>25 kB) program only for the duration of the operation.
10. **There is no `moveto/printstring` on the TVC**: `TVC::Write`/`WriteAt`, `GE::WriteText` etc. – the signatures in chapter 6 come from the units.
11. **`GE::Init` switches off the system interrupt handler**: keyboard/joystick via `GE::GetKeyboard`/`GetJoysticks`, for file operations `EnableTVCITHandler`.
12. **`FastDraw`** disables interrupts (it uses `SP`).
13. **Do not guess undocumented things.**
14. **Read chapter 6.9** (experience knowledge base and known compiler bugs): a `global` parameter for asm references, no variables named after registers, saving `IX`/`IY`, a precomputed right side in compound conditions, `pointer` instead of `peek`, string constants in parentheses, `array[]` with initial-value lists.
