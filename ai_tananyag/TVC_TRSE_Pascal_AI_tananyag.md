# TRSE (Turbo Rascal Syntax Error) – programozás Videoton TV-Computerre
## AI-tananyag: hogyan működik a TRSE, miben tér el a Pascaltól, és a TVC-s unitok (Game Engine)

> **Cél.** Ez a dokumentum arra készült, hogy egy MI (vagy programozó) ennek alapján tudjon **TRSE-ben (Turbo Rascal) programot írni a TVC-re**, és értse, hogy a nyelv **miben más, mint a szokásos Pascal**.
> **Alapelv.** Csak dokumentált dolgot írok le. Ahol a források **ellentmondanak**, ott `⚠ ELLENTMONDÁS` áll (a 8. fejezetben összegyűjtve); ahol valami **nincs dokumentálva**, azt kimondom (9. fejezet). A saját levezetéseimet `(levezetés)` jelöli.
> **Fontos korlát.** A TRSE GitHub-repója (`leuat/TRSE`) kéri, hogy MI-ügynökök ne olvassák, ezért **a repó tartalmát nem használtam fel**. A forrásaim: a szerző saját szintaxis-oldala, a nyilvános dokumentáció, egy blogbejegyzés és a TVC Game Engine leírás (lásd 0.). A **`tvc.tru` / `GE.tru` unitok tényleges forrása még nincs a tvcdoc repóban**, ezért azok pontos metódus-szignatúrái a 6.6 szakaszban `(függőben)` jelöléssel szerepelnek.
> **Nyelv.** Magyar; a kulcsszavak, azonosítók eredetiek.
> **Társdokumentumok.** A TVC hardver (lapozás, videó, portok): `TVC_Assembly_Programozas_AI_tananyag.md` [ASM]; a TVC BASIC: `TVC_BASIC_Programozas_AI_tananyag.md`.

---

## 0. Forráskulcs

| Jelölés | Forrás | Megjegyzés |
|---|---|---|
| **[LS]** | <https://lemonspawn.com/turbo-rascal-syntax-error-expected-but-begin/summary-of-trse-syntax/> – „TRSE Syntax” | **A szerző oldala, a mérvadó nyelvi összefoglaló.** Típusok, modifikátorok, feltételek, ciklusok, eljárások, asm, preprocesszor, makrók, rekordok, osztályok, unitok. |
| **[RGC]** | <https://docs.retrogamecoders.com/trse/language/> és `…/trse/reference/methods/…` – „The TRSE language”, metódus-referencia | Harmadik fél dokumentációja; kezdőbarát, **több példája C64-es**; a metódusoknál megadja a támogatott rendszereket (`Systems:`). |
| **[RB]** | <https://retrobits.altervista.org/blog/?p=1866> | Blogbejegyzés egy TRSE-s projektről; a Pascal-eltéréseket tapasztalatból sorolja. |
| **[WEB]** | <https://8bitnews.io/article/turbo-rascal-syntax-error> és <https://docs.retrogamecoders.com/trse/> keresési-találati kivonata | Csak az „ASM-fájl → OrgAsm/DASM” állítás forrása; az oldalakat nem olvastam végig. |
| **[GE]** | `TVC Game Engine v0.1.md` (Bertók Zsolt, 2023) | A TVC-s Game Engine unit leírása (a repóban). |
| **[ASM]** | `ai_tananyag/TVC_Assembly_Programozas_AI_tananyag.md` | TVC hardver, lapozás, videómemória. |
| **[TVC-UNITS]** | `tvc.tru`, `GE.tru` | **még nincs feltöltve** – lásd 6.6. |

---

## 1. Mi a TRSE, és hogyan működik

### 1.1 Az eszköz
- A TRSE (**Turbo Rascal Syntax Error**) „egy Windows / Mac / Linux környezetben futó fejlesztőkörnyezet és **Pascal fordító** 8 bites számítógépekhez”; eredetileg C64-es demókhoz készült, később sok más platformra kiterjesztették; **2023 januárjában a Videoton TV-Computer is támogatott gép lett.** A szerző Nicolaas Groeneboom. [GE 1][RGC]
- Egy **IDE + cross-compiler**: a program a fejlesztő gépen fordul, a kimenet **natív gépi kód** a célgépre (itt: Z80-as TVC). Nincs interpreter, nincs virtuális gép, nincs futásidejű könyvtár a Pascal-szintaxis mögött. [RGC][RB]
- **Fordítási lánc** (a források szerint): a Rascal forrásból **assembly (ASM) fájl** készül, amit a beépített **OrgAsm** assembler (vagy DASM) fordít le. A kimeneti assembly megtekinthető, így tanulható az assembly is. [WEB] (keresési találatok kivonata, nem teljes oldal)
- A program kezdőcíme a **projektbeállításokban** adható meg (Project → Project Settings → Target Settings). [RB]
- **Inline assembly** bárhol a Pascal kód között (`asm(" … ")`), a kettő szabadon keverhető – a sebességkritikus részeket asm-ben érdemes írni. [LS][RB]
- A fordító **fordítási idejű** eszközei: preprocesszor-direktívák (`@define`, `@if…`), **JavaScript-alapú makrók** (`@macro`), és `BuildTable(…)` – JavaScript-kifejezéssel generált táblázatok (pl. szinusztábla) fordításkor. [LS]
- **Fájltípusok:** `.ras` – főprogram (`program … begin … end.`); `.tru` – unit (újrahasznosítható könyvtár). [RGC] A unit **nem előfordított**: a `@use` hatására a fordítás során beépül. [LS]

### 1.2 Hogyan viselkedik a lefordított program (amit a források megengednek kijelenteni)
- **Statikus memóriakiosztás:** a változók a forrásból fordítási időben kapnak helyet (neveik az assemblyben megjelennek, pl. a `SomeUnit` unit `screen` változója `SomeUnit_screen`). Emiatt van az **`global`** módosító: egy eljárás-paraméter „global”-ként **újrahasználja az azonos nevű globális változót** ahelyett, hogy külön másolatot foglalna – ez RAM-ot és stack-et spórol, de **egymásba ágyazott hívásnál az azonos globális változót használó eljárások felülírják egymás értékét**. [LS][RGC]
- **Rekurzió:** a források nem írnak róla. A statikus változó-elnevezésből (levezetés) **ne feltételezz rekurziót**.
- **Nincs határellenőrzés:** a tömbindexelés nem ellenőrzi a határokat; a túlindexelés csendben felülírja a szomszédos változókat vagy a kódot. [LS][RGC]
- **Z80-specifikus regiszterhasználat:** a függvényérték **bájt esetén az `A`-ban, integer esetén a `HL`-ben** adódik vissza (a `ReturnValue` leírásából). [RGC ReturnValue] A `pointer` típus a Z80-on **egyszerű integer** (16 bit), és a pointerek tömbje is megengedett (6502-n nem). [LS]
- **Regiszterek nevével egyező változónevek** (Z80: `hl`, `a`, `bc` …) belül mindig előtaggal vannak ellátva, hogy ne ütközzenek az inline asm-mel. [LS]
- **Rendszerfüggő, nem a nyelv része:** a képernyő-, hang-, billentyűkezelés a **rendszer-unitokban** (`.tru`) van; a TVC-n ezt a `tvc.tru` és a `GE.tru` adja (lásd 6.). A C64-es unitok (`Screen::…`), a `moveto`, `printstring`, `screenmemory` stb. a **TVC-n nem érhetők el**: ezek a metódusok a dokumentáció szerint csak C64/PET/VIC20/X16/… rendszereken léteznek.

---

## 2. A nyelv rövid összefoglalása (a szerző oldala alapján) [LS]

### 2.1 Program felépítése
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
- `Program`/`Unit` név; `@use "…"` a `var` előtt (fordítási direktíva, nincs pontosvessző); a főblokk végén `end.` (ponttal). A kódblokkok `begin … end`. [LS][RGC]
- Változódeklaráció a `var` után **bárhol** megengedett; kezdőérték: `a : byte = 5;`. [LS]
- Eljárást **zárójellel** is hívni kell, ha nincs paramétere: `NoParameters();`. [LS]

### 2.2 Típusok [LS]
| Típus | Jelentés |
|---|---|
| `byte` | 0–255; minden rendszeren |
| `integer` | 16 bit; „0–65535” [LS] ⚠ előjel kérdése: lásd 8. |
| `long` | 32 bit x86/m68k-n; 6502-n 24 bit; **Z80-ra a [LS] nem említi** |
| `pointer` | címet tartalmaz; **Z80-n sima 16 bites egész** |
| `boolean` | szintaktikailag **azonos a `byte`-tal** |
| `string` | **karaktertömb = bájttömb** (alapból nullával lezárt) |
| `incbin` | bináris fájl beépítése |
| `array[n] of T` | tömb |
| `record`, `class` | összetett típusok (5. fejezet) |
| `type X = …` | saját típusnév |

- **Számformátumok:** decimális `100`; hexadecimális `$100`; bináris `%0111`; oktális `!377`. [LS]
- **Karakter:** `'A'` = a kód (65); `myByte := 'C';` ≡ `myByte := 67;`. Nincs külön `char` típus. [LS]
- **Tömbök:** `myArray : array[128] of integer;` → 128 elem (**0-tól** indexelve, nem a Pascal `array[1..n]`); az elemszám elé fordítási idejű konstans is írható (`array[4*someConstant]`); ha kevesebb kezdőérték van, a maradék 0; elemszám nélkül `array[] of integer = (…)`. [LS] **Tömbök tömbje nem megengedett** – lapítani kell (`array[6*32]`, indexszámítással). [RB]
- **Tömb elérése:** `myArray[i] := someValue*5;` – **nincs határellenőrzés.**
- **Saját típus:** `type mat4 = array[16] of integer; rotMat : mat4;`
- **Konstans:** `const someConstant : byte = 25;` (fordítási idejű, nem foglal RAM-ot). [LS][RGC]

### 2.3 Típusmódosítók [LS]
A típus előtt vagy után, kulcsszavakkal: `at` (abszolút cím), `volatile`, `compressed` (automatikus LZ4-tömörítés a Z80-on is), `no_term` (string lezárás nélkül), `global`/`pure`/`inline` (eljárásoknál), és platformfüggők (`chipmem`, `sprram` – nem TVC). A `global` a típus **elé** írandó.
```
myVar : byte at $3030;                         // abszolút cím
somePort : volatile byte at $FE00;             // mindig valódi olvasás/írás, nincs optimalizálás
image_data : incbin("myImage.bin") compressed; // fordításkor tömörít; kicsomagolás: compression unit
myString : string = ("HELLO");                 // nullával lezárt
myInfinite : string no_term = ("HI","THERE");  // lezárás nélkül
procedure MyProcedure( b : global pure byte ) inline;
```
Kicsomagolás a TVC-n: lásd `GE::ZX7Decompress` (ZX7-tömörítésű adathoz). [GE 2]

### 2.4 Mutatók [LS]
- `p : pointer;` – alap: bájt mutató (≡ `^byte`, `pointer of byte`); `ip : pointer of integer;` ≡ `^integer`.
- **`#` = „a címe”** (mint a C `&`-ja): `p := #myArray;` `p := #myArray + i*8;` `p := #someText + 3;` Az indexelés a típus méretéhez igazodik (byte/integer/long).
- Mutató az `integer`-nek is adható; mutató **osztályra** lehet, **rekordra nem**.
- **Stringlista:** `strlst : array[3] of string = ("HELLO", ("YOU",10,65), "WORLD");` – címtömb.

### 2.5 Feltételek [LS]
```
if (a=1) then DoSomething();
if (a<>3) then
begin
   DoSomethingElse();
   IgnoreMe(4);
end;
if (a) then DoSomething() else DoSomethingElse();   // ≡ if (a<>false)
```
- **`else` elé nem kerülhet pontosvessző.**
- **Egymásba ágyazott feltételeket zárójelezni kell** – akkor is, ha mind `and`: `if (a and (b<>c or (d > e))) then …`; `if (a and (b and (c and (d and (e>2))))) then …`. Több feltételt hierarchikusan kell egymásba zárójelezni: `if (a>0 and (c<10 or d<>5)) then …`.
- **Bináris kifejezés** (0.16.158-tól): `j := (a>b);` (1/0); `someFunc((a>3) and (a<=6));` – de **bináris kifejezés nem állhat a hagyományos feltételben**.
- `while (a>0) do begin … end;`
- `case i of 0: …; 1: begin … end; 2+i: …; else begin … end; end;` – a `case` ágában **kifejezés** is állhat (`2+i`), az `else` ág opcionális.
- `break`, `continue` ciklusokban megengedett.

### 2.6 For ciklus – az egyik legnagyobb eltérés [LS][RB]
```
for i:=0 to 10 do begin … end;        // i = 0..9  (a végérték NINCS benne!)
fori i:=0 to 10 do begin … end;       // i = 0..10 (inkluzív változat)
for i:=0 to 10 step 2 do …            // 0,2,4,6,8
for i:=0 to 5 unroll do doSomething(i+1);   // fordításkor kibontva (gyorsabb, nagyobb kód)
```
A `downto` nem szerepel a dokumentációban (lásd 9.).

### 2.7 Eljárások és függvények [LS]
```
procedure DoSomething(a,b:byte; zp: pointer);
var localVar : byte;
begin zp:=zp+a; localVar := a+b; end;

function Calc( p : byte ) : byte;
begin
   Calc := p*p + 2;       // a függvény nevének értékadása = visszatérési érték
end;
```
- **Visszatérési típus csak `byte`, `integer` vagy `boolean`.**
- `forward;` előre-deklaráció: `function Calc( p : byte ) : byte; forward;`
- **`inline`:** a törzs közvetlenül beszúródik a hívás helyére (makró-szerű); a paraméterek **kiértékelés nélkül, szövegesen** helyettesítődnek, ezért összetett kifejezéssel többször kiértékelődhetnek (`Calc(i*3+j)` a `p*p`-ben kétszer). Inline eljárásban a paraméterek assemblerből nem érhetők el. Védelem: `p : pure byte` – csak sima változó vagy szám adható, különben fordítási hiba.
- **`ReturnValue(érték)`** (félig elavult): bájt/integer értéket tölt a CPU regiszterébe és visszatér; hátránya, hogy a fordító nem tudja a típust – a Z80-on **végzetes** lehet (bájt az `A`-ban, integer a `HL`-ben). A függvények használata a javasolt.
- A **paraméterek helyi másolatok**, kivéve a `global` jelölésűeket (lásd 1.2). [RGC]

### 2.8 Inline assembly [LS]
```
asm("
   ld hl, [ SomeUnit_screen ]  ; unit változója: Unit_név
   ...
");
```
- Az `asm("…")` bárhol állhat; a **unit-változók neve `Unit_változó`** (aláhúzással), assemblerben **kötelezően** így.
- A belső OrgAsm **ismétlést** ad: `repeat 50 … repend`, a ciklusindex `[i]`, kétdimenziós `repeat 8 8` esetén `[i]` és `[j]`.
- `nop(n)` (n db `nop`), `call(cím)`, `loop()` (végtelen ciklus) is elérhető Z80-on (lásd 3. fejezet).

### 2.9 Preprocesszor [LS]
```
@define myConstant 4            // szöveges helyettesítés, hivatkozás: @myConstant
a:=@myConstant * 5;
@ifdef L … @if N = 10 … @else … @endif … @endif
@ifdef CPU_Z80 … @endif        // CPU-ra: CPU_MOS6502, CPU_Z80, CPU_PX86, CPU_M68K, CPU_GBZ80, CPU_M6809
@raiseerror "…"   @raisewarning "…"   @deletefile "x.bin"
@export "mysprites.flf" "mysprites.bin" 10     // eszköz-/képkonverzió a rendszer natív formátumára
@exportsubregion …   @spritecompiler …         // csak egyes rendszereken
```
- A `@define` **string-csere** fordítás előtt (nem típusos konstans, ellentétben a `const`-tal).
- Saját globális define a projektbeállításokban adható meg. A rendszert jelző define (pl. `C64`) létezik; a TVC define-jának nevét a források nem adják meg.

### 2.10 Makrók [LS]
JavaScript-tel generált Rascal kód az első elemzés előtt: `@macro "név" paraméterszám … @endmacro`; paraméterek `p0, p1…`; `write()`/`writeln()` állítja elő a kódot; hívás `@név(…)`. A makrók változóblokkban is használhatók (adatgenerálás).

### 2.11 Megjegyzések [RGC]
`// egy sor`, `/* több sor */`, `/** dokumentációs megjegyzés **/` (az IDE súgóba kerül). (A Pascal `{ }` és `(* *)` megjegyzésekről a források nem szólnak.)

### 2.12 Operátorok [RGC][LS]
Értékadás `:=`; összetett `+=`, `-=`; aritmetika `+ - * /`; **bitenkénti `&` `|` `^`** [RGC]; feltételben `and`, `or`, `not` szavakkal [LS] (a `not` szót a [LS] példái nem mutatják – lásd 9.); `mod` **függvényként**: `i := mod(i+1,10);` (Z80-on támogatott). Összehasonlítás: `= <> < > <= >=`.

---

## 3. A Z80-on elérhető beépített metódusok [RGC metódus-referencia]

A [RGC] minden metódushoz megadja a támogatott rendszereket. **A TVC-n a Z80-as (és Z180/GameBoy-Z80) metódusokra számíthatsz; a többi – pl. `moveto`, `printstring`, `printdecimal`, `clearscreen`, `joystick`, `rasterirq`, `playsound`, `setsprite` – C64 stb. specifikus, a TVC-n nem létezik.** A TVC-s megfelelőket a `tvc.tru` / `GE.tru` adja (6. fejezet). *Megjegyzés:* a metódusok példái gyakran C64-es címeket használnak (`^$D800`, `^$0400`) – a `^$xxxx` jelölés a példákban egy **cím-konstans**; a TVC-n természetesen a TVC címei értendők.

| Metódus | Z80 | Leírás [RGC] |
|---|---|---|
| `MemCpy(src, offset, dst, n)` | igen | 0–255 bájt másolása (a leglassabb); paraméter-típusok: `a,a,i` |
| `MemCpyFast(src, offset, dst, n)` | igen | gyorsabb, **max. 127 bájt** |
| `Fill(cím, érték, n)` | igen | memória kitöltése `n` bájton (`a,b,i`) |
| `Peek(cím, eltolás)` / `Poke(cím, eltolás, érték)` | igen | bájt olvasása/írása; `peek(arr,3)` ≡ `arr[3]` |
| `Inc(x)` / `Dec(x)` | igen | `x` növelése/csökkentése eggyel (cím, változó vagy tömbelem) |
| `Lo(x)` / `Hi(x)` | igen | cím/pointer alsó/felső bájtja |
| `mod(a, b)` | igen | maradék (`i:=mod(i+1,10)`) |
| `Abs(x)` | igen | abszolút érték (bájt, kettes komplemens) |
| `Call(cím)` | igen | az adott címen lévő rutin hívása |
| `Nop(n)` | igen | `n` db `nop` beszúrása |
| `Loop()` | igen | végtelen ciklus (`jmp *`) – a rendszert „megállítja” |
| `Wait(n)` | igen (leírása 6502-es) | „n·4+2 ciklust vár” – a leírás és példa 6502-es; **Z80-os időzítés nincs megadva** |
| `ReturnValue(x)` | igen | lásd 2.7 |
| `Push()` / `Pop()` | igen | a [RGC]-ben nincs súgószöveg hozzájuk |

A többi (`Sqrt`, `Min`, `Max`, `Random`, `Rand`, `Swap`, `Atan2`, `LeftBitShift`, `GetBit`…) a lapok szerint **nem Z80-as** metódus (6502/m68k/x86-specifikus).

---

## 4. A legfontosabb eltérések a (Turbo/Free) Pascaltól – gyorstáblázat

| # | Téma | Szokásos Pascal | TRSE (Turbo Rascal) | Forrás |
|---|---|---|---|---|
| 1 | Cél | tetszőleges futtatás | **natív kód 8/16 bites retro gépre**, assembly-n át, beépített assemblerrel | [RGC][RB] |
| 2 | Típusok | `integer` előjeles, `real`, `char`, `set`, `file`, `record`… | csak `byte`, `integer`, `long`*, `pointer`, `boolean`(=byte), `string`(=bájttömb), `incbin`, tömb, record, class. **Nincs `real`/`char`/`set`/`file`** (nem szerepel a típuslistában) | [LS] |
| 3 | `integer` | 16 bit előjeles (Turbo Pascal) | 16 bit; **előjelezettsége forrásonként ellentmond** (lásd 8.) | [LS][RB][RGC] |
| 4 | Értékadás | `:=` | `:=`, emellett `+=`, `-=` | [RGC] |
| 5 | Tömb | `array[1..n] of T`, többdimenziós | **`array[n] of T`, 0-tól**, **tömbök tömbje tilos** (lapítás), nincs határellenőrzés, `array[]` + kezdőlista, `BuildTable` | [LS][RB] |
| 6 | `for` | `for i:=a to b` – a `b` **benne van** | **a végérték NINCS benne**; `fori` az inkluzív; `step`, `unroll` | [LS][RB] |
| 7 | Feltételek | `if a and b > c` zárójelezés kevés | **minden egymásba ágyazott feltételt zárójelezni kell** (akkor is, ha mind `and`); hierarchikus zárójelezés | [LS][RB] |
| 8 | `else` | `end else` / `;` korlátozás | **`else` elé nem tehető `;`** | [LS] |
| 9 | Logikai kifejezés | értéke `boolean` | `boolean` = `byte`; `j := (a>b)` megengedett (0.16.158-tól), de **hagyományos feltételben nem** | [LS] |
| 10 | Függvény | bármilyen visszatérési típus | **csak `byte`/`integer`/`boolean`**; az érték a függvénynévnek adódik | [LS] |
| 11 | Paraméterek, változók | stack-en, rekurzió | **statikus helyek**; a `global` paraméter az azonos nevű globálist használja; **azonos név nem használható több változóra még különböző hatókörben sem** | [LS][RGC][RB] |
| 12 | Típusellenőrzés | szigorú | a **paramétertípus egyeztetése fontos** (integer helyett byte és fordítva gondot okozhat) | [RB] |
| 13 | String | `string[n]`, hossz-előtag | **bájttömb, alapból nullával lezárt** (`no_term` kikapcsolja); `cstring` fordítási idejű (RGC); stringlista = címtömb | [LS][RGC] |
| 14 | Címképzés / mutatók | `@x`, `^T`, `New/Dispose` | **`#x` a cím**; `pointer`, `^byte`, `pointer of integer`; nincs dinamikus memóriafoglalás (nem szerepel) | [LS] |
| 15 | Rekord | összefüggő blokk | **az elemei külön tömbökben** tárolódnak → **nincs mutató rekordra**, **nincs tömb a rekordban**; helyette **class** (soros tárolás, metódusok, `this`; nincs öröklés/konstruktor) | [LS] |
| 16 | Objektum-tömb | `m[i].x := 10` | **tiltott**; helyette `pm := #monsters[i]; pm.x := 10;` | [LS] |
| 17 | Modul | `unit … interface/implementation` | **`unit Név; var … procedure … end.`**; `@use "út/unit"`; elérés `Unit::név` (vagy `Unit_név`); fordításkor beépül; négy szint (projekt/rendszer/CPU/globális) | [LS] |
| 18 | Preprocesszor | `{$IFDEF}` | **`@define`, `@ifdef`, `@if`, `@else`, `@endif`, `@macro` (JavaScript)**, `@export`, `@raiseerror` | [LS] |
| 19 | Assembly | `asm … end` | **`asm("…")` szövegként**, `repeat…repend` ismétlés | [LS] |
| 20 | Konstans | `const x = 5;` | `const x : byte = 5;` (a forrásokban mindig típussal) és `@define` | [LS][RGC] |
| 21 | Számformátum | `$` hexa | `$` hexa, **`%` bináris, `!` oktális** | [LS] |
| 22 | Karakter | `char` | `'A'` egyszerűen a bájt kódja | [LS] |
| 23 | Memóriakezelés | – | `at` (abszolút cím), `volatile`, `incbin("fájl"[,cím])`, `compressed` | [LS][RGC] |
| 24 | Eljáráshívás | `P;` | **`P();`** zárójellel mindig | [LS] |
| 25 | Határok | futásidejű ellenőrzés lehet | **nincs** index- és tartomány-ellenőrzés | [LS][RGC] |
| 26 | Nyelvi hiányok (nem dokumentált) | `repeat…until`, `with`, `goto`, `downto`, halmazok, valós számok, rekurzió | a források nem említik – **ne használd** (9. fejezet) | – |

---

## 5. Rekordok, osztályok, unitok – példákkal [LS]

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
             moveto(this.x, this.y,hi(screen_char_loc));   // a példa C64-es; a TVC-n nincs moveto
             screenmemory[0] := 0;
        end;
    end;
    player : Monster;
    monsters : array[noMonsters] of Monster;
    pm : pointer of Monster;
...
pm := #monsters[3];     // a 3. elemre mutat
pm.x := 10;
pm.Draw();
monsters[3].Draw();     // ≡ pm.Draw();
```
- A **record** „typedef”-szerű; az elemei külön tömbökben vannak (gyors elérés 6502/Z80-on), ezért nincs rá mutató és nincs benne tömb.
- A **class** soros (chunky) tárolású, metódusai vannak (`this`), tömb és string lehet benne, mutatható; „korai implementáció”: nincs öröklés, konstruktor, private/public.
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
Használat: `@use "MyUnit"`, `MyUnit::Proc1(10);`, `array[ MyUnit::ANumber ] of MyUnit::Monster`. Assemblerben `MyUnit_var`.

---

## 6. TVC-specifikus rész: a Game Engine és a TVC unit [GE]

### 6.1 Az unitok
- **`GE.tru` – Game Engine (GE):** TVC-s játékfejlesztést támogató unit; elérés a unit nevével: `GE::Init();`. A [GE] szerint támogatja: grafikus beállítások (`SetGraphics`, `SetPalette`, `SetBorder`), memórialapozás (`SetMemory`), sprite-kezelés (inicializálás, mozgatás, megjelenítés, csoportosan is), kiegészítő grafikus utasítások (`ClearScreen`, `FillRect`, `HbytesLine`, `VbytesLine`), raszter-műveletek (`WaitForSync`, `SetRasterInterruptPos`), billentyűzet/botkormány (`GetJoysticks`, `Joystick`, `KeyPressed`, `SpacePressed` stb.), alapszintű hang (`SoundOn`, `SoundOff`, `Sound`, `NoSound`, `Volume`), szövegkiírás saját karakterkészlettel (`WriteText`), egyebek (`In`, `Out`, `Rnd`, `Delay`, `Odd`, `IntToStr`, `ByteToStr`, `FillMem`, `MemCopy`), **függőleges hardveres scroll** (`ScrollUp`, `ScrollDown`), **ZX7-tömörített adat kicsomagolása** (`ZX7Decompress`).
- **Tervben (v0.1-ben nincs):** vízszintes hardveres scroll (speciális sprite-kirakót igényel), digitalizált hangeffektek lejátszása.
- **`tvc.tru`:** a **TV-Computer ROM rutinjait** (OS) csomagolja: grafikus mód, paletta, keretszín, szöveg az eredeti karakterkészlettel, színek, vonalrajzolás, vonaltípus, alakzat-kitöltés, karakterek áttervezése, billentyűzet/botkormány, hangkeltés, fájlkezelés, `In`/`Out`; plusz kiegészítők: négyzet- és kitöltött négyzet-rajzolás, várakozás a cursor-megszakításra. [GE 2] (A ROM-hívásokról: [ASM] 5. fejezet.)
- **A TVC-n a Game Engine + `tvc.tru` pótolja a hiányzó rendszer-metódusokat** (nincs `moveto`/`printstring`).

### 6.2 Üzemmódok: direkt képernyő vs háttérképernyő [GE 3]
| | Direkt képernyős | Háttérképernyős |
|---|---|---|
| Hová rajzol | közvetlenül a VIDEORAM-ba | a legfelső 16 kB-ra (3. lap), onnan csak a változások másolódnak a képernyőre |
| Gép | **32K-n is megy** | **64K vagy 64K+** kell |
| Előny | gyorsabb; +16 kB nem kell; képfrissítéshez szinkronizálva szép mozgás | több maszkolt sprite; nincs villogás |
| Hátrány | képfrissítésenként max. ~4–6 közepes maszkolt sprite villogás nélkül | +16 kB; lassabb a másolás miatt |
Választás: ha nincs maszkolt sprite, csak felülíró, vagy kevés maszkolt mozog, vagy hardveres scroll van → **direkt**; ha 4–5-nél több maszkolt sprite vagy bárhol megjelenhetnek → **háttérképernyős**.

### 6.3 Alapok
```
GE::Init(GE::DIRECT_TO_SCREEN);      // vagy GE::USE_BACK_SCREEN (UseBackScreen : boolean)
GE::SetGraphics(GE::GRAPHICS2);      // GRAPHICS2 / GRAPHICS4 / GRAPHICS16
if ( GE::GetGraphics() = GE::GRAPHICS4 ) then begin end;     // GetGraphics() : byte
GE::SetPalette(Nr, Color : byte);    // G2: Nr 0..1; G4: Nr 0..3
GE::SetBorder(Color : global byte);
```
- **`Init`** meg kell előzze a sprite-kirakó/rajzoló utasításokat; a sprite-inicializálás, a grafikus mód/paletta/keret és a billentyű/hang hívások az `Init` előtt is megtörténhetnek. Háttérképernyős `Init` automatikusan a **teljes 64 kB RAM-ot** belapozza. [GE 5, 6]
- **Paletta-konstansok:** `PALETTE_BLACK, _DARKBLUE, _DARKRED, _DARKMAGENTA, _DARKGREEN, _DARKCYAN, _DARKYELLOW, _GRAY, _BLACK2, _BLUE, _RED, _MAGENTA, _GREEN, _CYAN, _YELLOW, _WHITE` (a TVC 16 színe; palettakódjai: [ASM] 4. fejezet, [BASIC] 7.3). **Keret-konstansok:** ugyanezek `BORDER_…` előtaggal (pl. `GE::SetBorder(GE::BORDER_DARKBLUE);`).
- Példa: `GE::SetPalette(0, GE::PALETTE_BLACK); GE::SetPalette(1, GE::PALETTE_WHITE); GE::SetPalette(2, GE::PALETTE_DARK_CYAN); GE::SetPalette(3, GE::PALETTE_RED);` (a példában a `PALETTE_DARK_CYAN` alakú név szerepel, a konstanslistában `PALETTE_DARKCYAN` – ⚠ lásd 8.)

### 6.4 Memórialapozás: `GE::SetMemory(Mode : byte)` [GE 6]
| Konstans | Lapok (0 / 1 / 2 / 3) | Port 02H érték [ASM] |
|---|---|---|
| `MEM_DEFAULT` | U0, U1, U2, SYS | 70H |
| `MEM_VID_ON` | U0, U1, **VID**, SYS | 50H |
| `MEM_FULL_64K` | U0, U1, U2, U3 | B0H |
| `MEM_48K_VID` | U0, U1, **VID**, U3 | 90H |
Más lapozás is megadható a számértékkel (a [GE] táblázata a forrásban nem olvasható; a port 02H bitjei: [ASM] 2. fejezet).

**Szabályok (a TRSE-programra különösen fontosak!):**
- A **VIDEORAM csak a 2. lapra** lapozható.
- **Direkt képernyőnél minden képernyőműveletet megelőzően be kell lapozni a VIDEORAM-ot.** Ha a **program mérete ≤ 25 kB**, elég a program elején egyszer `MEM_VID_ON`/`MEM_48K_VID`. **Ha nagyobb**, a program a 2. lapra is „ráfordul” – ekkor csak a képernyőműveletek idejére szabad belapozni a VID-et, utána vissza `MEM_DEFAULT`/`MEM_FULL_64K`-ra, különben a program másik fele kilapozódik és „csúnya hibák” lesznek.
- A **képernyőműveleteket tartalmazó eljárásokat a forráskód elejére kell tenni**, hogy a 0. vagy legfeljebb az 1. lapra fordulnak, és **semmiképp ne a 2. lapra**. (A TRSE a kódot a forrásbeli sorrendben helyezi el – levezetés a [GE] tanácsából.)
- Háttérképernyős módban a GE másoló rutinjai maguktól belapozzák a VID-et, majd visszaállítják a 64K RAM-ot; **kézi** képernyőírásnál (pálya, pontszám) a VID belapozást magadnak kell elvégezned.
- A lapozás rendszerfunkcióval gyors, játékciklusban is használható; a lapozás szabályairól (P_SAVE, stack elhelyezése): [ASM] 2. fejezet.

### 6.5 A `GE::Sprite` osztály [GE 7–8]
**Két sprite-fajta:** 1. **nem maszkolt** (négyzet alakú képdarab; `Put`); 2. **maszkolt** (a háttérszínnel rajzolt részek átlátszók; `Draw`/`FastDraw`).
**Sprite-adat:** a `BMPToTVCSprite` segédprogram 24 bites `.bmp`-ből GE-formátumú bináris fájlt készít (maszkkal vagy anélkül); beillesztés: `PlayerSpriteBin : incbin("sprites/PlayerSpr.bin");`.

| Bájt | Nem maszkolt (1) | Maszkolt (2) |
|---|---|---|
| 0 | típus = 1 | típus = 2 |
| 1 | szélesség **bájtban** | szélesség bájtban |
| 2 | magasság **pixelekben** | magasság pixelekben |
| további | a képernyőbájtok egymás után, TVC formátumban (szél·mag bájt) | **1 bájt maszk + 1 bájt kép** váltakozva (szél·mag·2 bájt) |
Ha más program készíti a sprite-ot (nincs fej a fájl elején), a sprite adata elé 3 elemű bájttömb kell: `PlayerSpriteData : array[3] of byte = (1, 4, 10);` (típus, szélesség, magasság).

**Deklaráció:** `PlayerSprite : GE::Sprite;`

**Változók:** `Visible` (boolean), `X` (0–63, bájtban), `Y` (0–239), `State`, `Direction`, `Timer`, `Counter` (szabadon használható), `LastX`, `LastY`, `Position`, `LastPosition`, `SpriteType`, `Width`, `Height`, `Size`, `Data`, `ToNextRow`, `AnimSet`, `AnimType`, `AnimPhaseCount`, `AnimPhaseNr`, `AnimDelayValue`, `AnimDelay` (**belső, ne módosítsd**), `Background` (pointer a háttérmentő pufferre). (Az X vízszintes egysége a videómemória **bájtja**; a képpontszám módonként 8/4/2 – [ASM] 4.)

**Metódusok:**
| Metódus | Hatás |
|---|---|
| `Init(ImagePtr : pointer; X, Y : byte; GetBackgroundBuffer : boolean)` | inicializálás az első megjelenítés előtt; `True` esetén a GE automatikusan foglal háttér-puffert (a BASIC által használt `$100–$73F` terület, majd a memória tetejétől lefelé: `$BFFF` háttérképernyős, `$FFFF` (64K) / `$7FFF` (32K) direkt módban); egyszínű háttér előtt `False` |
| `Put` | nem maszkolt sprite kirakása (direkt módban azonnal a képernyőre; háttérképernyős módban a háttérre, utána `CopyToScreen`) |
| `Draw` | maszkolt sprite kirakása |
| `FastDraw` | mint a `Draw`, gyorsabb, de **letiltja a megszakításokat** (az `SP`-t is használja) – csak ha ez nem gond (pl. nincs digitális hang; a kirakás nem vár a cursor-megszakításra, vagy egy képfrissítés alatt biztosan lefut) |
| `SetPosition` | az `X`,`Y` alapján kiszámolja a fizikai pozíciót – a kirakás előtt kell, ha az `X`/`Y` változón át mozgatsz |
| `UpdateLastPos` | az utolsó pozíció frissítése (a háttér visszaállításhoz); csak egyedi kirakásnál |
| `MoveLeft`, `MoveRight` | 1 bájttal balra/jobbra |
| `MoveUp`, `MoveDown` (+ `MoveUpBy2`, `MoveUpBy4`, `MoveDownBy2`, `MoveDownBy4`) | 1/2/4 pixellel fel/le; ezeknél nem kell `SetPosition` |
| `SaveBackground` | a háttér elmentése (a játék indítása előtt legalább egyszer) |
| `RestoreBackground` | a háttér visszaállítása a kirakás előtt (egyenkénti kirakásnál) |
| `CopyToScreen` | háttérképernyőről a képernyőre másolás |
| `InitAnimation(AnimPhaseCount, AnimDelay : byte)` | animáció (az adatban az összes fázis); `Animation` ciklikusan lép a következő fázisra minden `AnimDelay`-edik hívásra; csak a fázist állítja, nem rajzol |
**Csoportos kirakás (ajánlott):** `GE::RenderAllSprites;` (összes sprite: háttér mentése/visszaállítása, `Put`/`Draw`, az utolsó pozíciók frissítése; figyeli a `Visible`-t; az `Init` sorrendjében rajzol – a később inicializált van „fentebb”), háttérképernyős módban utána `GE::CopyAllSpritesToScreen;`. Mozgatás előtte `X`/`Y` + `SetPosition`, vagy `Move…`. A főciklus előtt egyszer `SaveBackground` kell.

### 6.6 A `tvc.tru` és `GE.tru` pontos felülete – **(függőben)**
A feltöltött unitforrások alapján ebbe a szakaszba kerül: minden eljárás/függvény pontos szignatúrája (paraméter-típusok, `global`/`pure` jelölések), a konstansok értékei, a `WriteText`/karakterkészlet-formátum, a `tvc.tru` ROM-hívó eljárásai (grafikus mód, vonal, `PAINT`, hang, fájlkezelés), a billentyű-/botkormány-függvények visszatérő értékei, a hang- és raszter-megszakítás kezelése. **Amíg ez nincs meg, ne találgass szignatúrákat** – a fenti, [GE]-ből idézett hívások a biztosak.

---

## 7. Minta (a dokumentált hívásokból összeállítva – **nem futtattam, levezetés**)

```
program TVCHello;
var
    PlayerSpriteBin : incbin("sprites/PlayerSpr.bin");
    PlayerSprite    : GE::Sprite;
    i : byte;

begin
    GE::SetGraphics(GE::GRAPHICS4);
    GE::SetPalette(0, GE::PALETTE_BLACK);
    GE::SetPalette(1, GE::PALETTE_WHITE);
    GE::SetBorder(GE::BORDER_DARKBLUE);
    GE::SetMemory(GE::MEM_VID_ON);                 // VIDEORAM a 2. lapra (kis program)
    GE::Init(GE::DIRECT_TO_SCREEN);
    PlayerSprite.Init(#PlayerSpriteBin, 0, 100, True);
    PlayerSprite.SaveBackground;
    while (true) do
    begin
        PlayerSprite.MoveRight;
        GE::RenderAllSprites;
    end;
end.
```
Megjegyzések: a `@use "GE"` (vagy a unit tényleges elérési útja) a TRSE projektbeállításától/unit-szintjétől függ – **a forrásokban nincs megadva**, a TVC unitok feltöltése után pontosítom. A `[GE]` példáiban az értékadások `=`-lel szerepelnek (`PlayerSprite.X = …`); a TRSE értékadása **`:=`** (lásd 8.).

---

## 8. Forrásellentmondások és pontatlanságok

| # | Téma | Állítások | Javaslat |
|---|---|---|---|
| 1 | **`integer` előjele** | [LS]: „values 0–65535” (előjel nélküli); [RB]: „Integer and Byte are unsigned types”; [RGC]: „16-bit signed”. | **Tekintsd előjel nélkülinek** (a szerző és a tapasztalati beszámoló szerint). Negatív számnál ne támaszkodj rá; ellenőrizd kis teszttel. |
| 2 | **Értékadás a [GE] példáiban** | A [GE] kódpéldái `=`-t használnak (`PlayerSprite.X = PlayerSprite.X + 1;`, `.Background = $100;`); a nyelv értékadása `:=`. | Használj **`:=`**-t; a [GE] szövege valószínűleg átírási pontatlanság (levezetés). |
| 3 | **Paletta-konstans neve** | [GE] példa: `PALETTE_DARK_CYAN`; konstanslista: `PALETTE_DARKCYAN`. | A listabeli alak (`…DARKCYAN`) a megbízhatóbb; a unit forrásával ellenőrizendő. |
| 4 | **`SpriteType`** | A [GE] változótáblában „-1: szimpla; 2: maszkolt”; a fej-leírásban 1 és 2. | **1 = nem maszkolt, 2 = maszkolt.** |
| 5 | **Bitenkénti operátorok** | [RGC]: `&`, `|`, `^`; a [LS] a feltételekben `and`/`or`-t használ, a bitműveleteket nem sorolja fel. | Bitműveletekhez `&`,`|`,`^`; feltételben `and`,`or`; a `not` jelölését ellenőrizd a fordítóval. |
| 6 | **Az [LS] oldal kódpéldái hibásak** | pl. `if (a*2=b*3) then=return() else …`; `integeger`; a `for … continue … end;` részlet értelmetlen szerkezetű; a `ReturnValue` szakaszban a példa a függvényes példa másolata. | A szöveges szabályokat vedd át, a törött példákat ne másold. |
| 7 | **Metódus-példák rendszere** | A [RGC] metódusoldalai (`MemCpy`, `Fill`, `Peek`…) Z80-at is jeleznek, de példáik C64-es címek (`^$D800`). | A paraméter-szerkezet érvényes, a címeket a TVC-ére cseréld. |
| 8 | **`Wait` leírása** | a lap Z80-at jelöl, a leírás és példa 6502 (`ldx #10`, `dex`, `bne`). | A Z80-os időzítés nincs megadva; ne használd pontos várakozásra. |
| 9 | **Változónév-ütközés hatókörök között** | [RB]: „nem engedi ugyanazt a nevet több változóra, még különböző hatókörben sem”; a [LS] eljárás-példái (`mp_i`, `somProcedureVariable`) egyedi előtagokat használnak. | Tekintsd szabálynak: **minden változónév egyedi legyen**, a paramétereké is (előtaggal). |
| 10 | **`global` paraméter és a `GE::SetBorder(Color : global byte)`** | A [GE] a `Color` paramétert `global`-ként jelöli – (levezetés a `global` szabályából) ez azt jelentené, hogy az azonos nevű **`Color` globális változót** használja a paraméter helyett. | A `global` jelentése: [LS] 2.3 / 1.2. |

---

## 9. Mit NEM dokumentálnak a források (ezért ne feltételezz)

- A `downto`, `repeat…until`, `goto`, `with`, halmazok, valós (`real`) számok, `char`, dinamikus memóriakezelés **létezése/hiánya** – a típus- és utasításlistákban nem szerepelnek (**feltételezhetően nincsenek**).
- **Rekurzió** viselkedése, a **verem** használata eljáráshívásnál.
- A `long` típus Z80-on.
- A `not` operátor, a `xor` szó és az operátorok közötti precedencia a feltételekben (a [LS] csak a zárójelezési kötelezettséget írja).
- A Z80-os **kódgenerálás részletei** (regiszterkiosztás, `integer` szorzás/osztás módja, sebesség); az `A`/`HL` visszatérési konvenció kivételével.
- A kód/adat **elhelyezése a memórialapokon** a TVC-n (a [GE] csak azt tanácsolja, hogy a képernyőműveleteket a forrás elejére tedd).
- A **TVC rendszer-define neve** (pl. `@ifdef TVC`), a TRSE **projekt-sablon** és a kimeneti fájl formátuma (.cas/.bin), betöltési/indítási módja a TVC-n.
- A `tvc.tru`/`GE.tru` pontos szignatúrái – **(függő)**.
- A `@use` elérési útja a TVC unitokra.
- A makrók, `BuildTable` pontos függvénykészlete (a JavaScript objektumok neve) a példákon túl.

---

## 10. Tanácsok MI-nek, aki TRSE-kódot ír a TVC-re

1. **Mindig `:=`**, soha `=` értékadásra; feltételben `=` az egyenlőség.
2. **Ciklusvégérték nincs benne**: `for i:=0 to 40` → 0..39; inkluzívhoz `fori`.
3. **Zárójelezz minden összetett feltételt** (`and`/`or` egymásba ágyazva), `else` előtt nincs `;`.
4. **Csak `byte`/`integer`/`pointer`** – kerüld az `integer`-t, ahol a `byte` elég (lassabb a 8 bites CPU-n); ne feltételezz előjelet az `integer`-hez.
5. **Címhez `#`**: `p := #array;` metódusoknak is címet adj.
6. **Tömb: 0-tól, tömbök tömbje nincs, nincs határellenőrzés.**
7. **Egyedi változónevek** (a paramétereké is).
8. **Rekord helyett class**, ha mutató vagy tömb kell; objektum-tömb elemének mezőjét mutatón át írd.
9. **Képernyőművelet előtt VID belapozás** (`GE::SetMemory(GE::MEM_VID_ON)`), a képernyő-rutinokat a forrás elejére; nagy (>25 kB) programnál csak a művelet idejére.
10. **A TVC-n nincs `moveto/printstring/screenmemory`** – a `GE::` és `tvc.tru` hívásokat használd.
11. **`FastDraw`** csak, ha a megszakítás-tiltás belefér.
12. **Nem dokumentált dolgot ne találgass** – inkább a `tvc.tru`/`GE.tru` forrását kérd (a 6.6 szakasz kitöltése után az is itt lesz).
