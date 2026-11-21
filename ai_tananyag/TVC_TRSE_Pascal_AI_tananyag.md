# TRSE (Turbo Rascal Syntax Error) – programozás Videoton TV-Computerre
## AI-tananyag: hogyan működik a TRSE, miben tér el a Pascaltól, és a TVC-s unitok (Game Engine)

> **Cél.** Ez a dokumentum arra készült, hogy egy MI (vagy programozó) ennek alapján tudjon **TRSE-ben (Turbo Rascal) programot írni a TVC-re**, és értse, hogy a nyelv **miben más, mint a szokásos Pascal**.
> **Alapelv.** Csak dokumentált dolgot írok le. Ahol a források **ellentmondanak**, ott `⚠ ELLENTMONDÁS` áll (a 8. fejezetben összegyűjtve); ahol valami **nincs dokumentálva**, azt kimondom (9. fejezet). A saját levezetéseimet `(levezetés)` jelöli.
> **Fontos korlát.** A TRSE GitHub-repója (`leuat/TRSE`) kéri, hogy MI-ügynökök ne olvassák, ezért **a repó tartalmát nem használtam fel**. A forrásaim: a szerző saját szintaxis-oldala, a nyilvános dokumentáció, egy blogbejegyzés, a TVC Game Engine leírás, és **a `tvcdoc/TRSE/` könyvtárba feltöltött valódi unitok** (`TVC.tru`, `GE.tru`, `TVC256K.tru`, `music.tru`, `TRSE bitwise operations.txt`, hangmagasság-táblázat) – ezekből a **szintaxist valódi, működő kódon ellenőriztem** (lásd 2.13).
> **Szám-modell (a felhasználó megerősítése): a TRSE-ben csak pozitív (előjel nélküli) egész számok vannak.** `byte` 0–255, `integer` 0–65535; **nincs negatív szám**, nincs előjeles típus.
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
| **[TVC.tru]** | `TRSE/TVC.tru` (Bery – Bertók Zsolt, 2023–2025, v. 2025-12-16) | A TV-Computer ROM-rutinjait és segédeljárásokat adó unit; **valódi Rascal+asm kód**. |
| **[GE.tru]** | `TRSE/GE.tru` (BerySoft, 2023–2026, v. 2026-08-18) | A Game Engine unit **jelenlegi** változata (a [GE] leírás v0.1-nél jóval többet tud). |
| **[256K]** | `TRSE/TVC256K.tru` (2026.09.03, firmware v0.22) | A „TVC256k++” bővítőkártya unitja. |
| **[MUSIC]** | `TRSE/music.tru` (Fast&Force – Szalontai Béla, 2024) | 3 csatornás zenelejátszó. |
| **[TUD]** | `TRSE/TRSE_TVC_Tudastar.md` | A repó tulajdonosának tapasztalati tudástára TRSE-ről és a TVC-ről (6.9 fejezet). |
| **[BUG]** | `TRSE/TRSE_Forditasi_Hibak_es_Buktatok.md` | Fordítóhibák, rosszul generált assembly, parser-korlátok és javítási minták (6.9 fejezet). |
| **[BIT]** | `TRSE/TRSE bitwise operations.txt` | A bitműveletek leírása. |
| **[PITCH]** | `TRSE/TVC sound hangmagasság értékek.txt` | Hangnév → PITCH táblázat. |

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
| `integer` | 16 bit, **előjel nélküli: 0–65535** [LS][RB], a felhasználó is megerősítette; **negatív szám nincs** |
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
- **A függvény visszatérési értéke csak egyszer adható meg**: a függvénynévnek (`Calc := …;`) egyetlen értékadás felel meg, és a törzsben nem lehet több helyen/ágon értéket adni (a `return;` értéket nem visz). Ha az érték feltételtől függ, számold ki egy lokális változóban, és a végén add át egyszer. [felhasználói szabály; a [LS] példái egyetlen értékadást mutatnak] (A sima `return;` – a függvényből/eljárásból való kilépés – a unitokban csak eljárásokban fordul elő.)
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
Értékadás `:=`; összetett `+=`, `-=`; aritmetika `+ - * /` (a `/` egész osztás: `currX / 4` [TVC.tru]); **bitműveletek: `&` (AND), `|` (OR), `xor` (XOR – szóként!)** [BIT][TVC.tru], eltolás **`shl`** (pl. `(Slot + 1) shl 4`, `lByte | (hByte shl 8)`) [256K]; feltételben `and`, `or`, `not` szavakkal [LS][TVC.tru]; `mod` **függvényként**: `i := mod(i+1,10);` [RGC][TVC.tru]. Összehasonlítás: `= <> < > <= >=`; a reláció értéke értékadásban is használható: `this.UseBackground := BackgoundBuffer <> 0;` [GE.tru].
**Nincs negatív szám**, ezért nincs egyoperandusú mínusz sem; az `x := -1` típusú példák (pl. [RGC]) a TRSE előjel nélküli modelljével nem összeegyeztethetők – lásd 8.

### 2.13 Példák a valódi TVC-s unitokból (a szintaxis szemléltetésére) [TVC.tru][GE.tru][256K][MUSIC]

Ez a szakasz **nem szűkíti** a nyelvet: a 2.1–2.12 szakaszok minden utasítása (`for`/`fori`/`step`/`unroll`, `while`, `if`/`else`, `case`, `break`, `continue`, `return`, inline asm, preprocesszor, makrók, rekord, class, unit, típusmódosítók stb.) érvényes. A feltöltött unitokban látható, működő felhasználások:

```
for i := 0 to 5 do NumStr[i] := 0;                 // a végérték nincs benne
while (Nr >= 100) do begin Nr := Nr - 100; Inc(X); end;
if (py1 < 0 or py1 > 239) then return;              // return; – kilépés az eljárásból
if (px1 > px2) then begin tmp := px1; px1 := px2; px2 := tmp; end;
case (Color) of
   0: pat := 0;
   1: pat := 240;
   2: begin cMask := 119; sMask := 8; end;
end;
addr[0] := (addr[0] & cMask) | sMask;               // bitműveletek: &  |  (és xor, shl)
addr := $8000 + py1 * 64 + (currX / 4);             // egész osztás: /
BasePort := (Slot + 1) shl 4;
IntNum -= IntNum2;   Inc(addr);   inc (len);
this.UseBackground := BackgoundBuffer <> 0;         // reláció értéke értékadásban
call(GE_Sprite_Put);                                // assembly-címke / class-metódus hívása
x : byte at $0E48;                                  // abszolút címre rendelt változó
const SYS_BORDER_PORT : address = $0;               // `address` konstanstípus is van
GAME_CARD_ID : string no_term = (6,"JOY+SN");
procedure Volume(SoundVolume : global byte); forward;
Player.Init(#PlayerBitmap, 0, 0, True);   Player.X := 30;     // class-metódus, mező
```
- A kulcsszavak és beépített nevek **kis-nagybetűtől függetlenek** (a unitokban `Asm`/`asm`, `Inc`/`inc`, `Unit`/`unit` vegyesen szerepel – levezetés).
- A unitok **minden** eljárás-paraméterét `global`-ként deklarálják; az argumentumot a hívás előtt a unit globális változójába kell tenni, az asm onnan olvassa (`ld A,[TVC_Mode]`) – lásd 6.2.
- Egyes unit-sorok a dokumentált formától eltérő írásmódot használnak (pl. a paramétercsoportok vesszős elválasztása `SoundEx(Pitch : global integer, Duration, SoundVolume : global byte)`, záró `;` a paraméterlistában `Init(a : global byte; )`); a **dokumentált** forma a pontosvesszős elválasztás.
- **Előjel nélküli számok:** mivel nincs negatív szám, az integer paramétereken írt `< 0` vizsgálat (pl. `if (px1 < 0 …)` a [TVC.tru]-ban) soha nem teljesül – csak a felső határ számít (levezetés).

---

### 2.14 Bitműveletek [BIT] (`TRSE bitwise operations.txt`)

„Turbo Rascal supports bitwise operations” – a fájl példája szóról szóra:

```
var
  a : byte = %11001100;
  b : byte = %10101010;   // (a fájlban: $10101010 – elírás, a megjegyzések %10101010-et feltételeznek)
  c : byte;

begin
  c := a & b;    // bitenkénti ÉS  (AND)  -> %10001000
  c := a | b;    // bitenkénti VAGY (OR)  -> %11101110
  c := a xor b;  // bitenkénti KIZÁRÓ VAGY (XOR, EOR) -> %01100110
end;
```
| Művelet | Jel | Megjegyzés |
|---|---|---|
| ÉS | `&` | `x := x & $0F;` |
| VAGY | `\|` | `x := x \| $80;` |
| KIZÁRÓ VAGY | **`xor`** (szóként) | `c := a xor b;` |
| balra tolás | **`shl`** | `(Slot + 1) shl 4`; `lByte \| (hByte shl 8)` [256K] |
| jobbra tolás | `shr` | a [TUD] szerint `x shr 2`; a [BIT]/unitok nem mutatják; a 6502-es `RightBitShift`/`LeftBitShift` metódusok nem Z80-asak |
| bit lekérdezés/váltás | – | `GetBit`, `ToggleBit` csak 6502/6809 |

- A [RGC] a XOR-t `^`-ként írja (`x := x ^ $FF;`), a [BIT] és a unitok viszont **`xor`** szót használnak – a TRSE-ben a `^` a mutató-típus (`^byte`) jele; **bitmuvelethez a `xor` szót használd** (⚠ lásd 8.).
- A bitműveletek **előjel nélküli** értékeken dolgoznak (nincs negatív szám; a NOT-nak megfelelő műveletet a források nem adnak meg – a `not` a logikai feltételekben van).
- Bináris kifejezések (`j := (a>b);`) 0/1 értéket adnak [LS].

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
| 3 | `integer`, negatív számok | 16 bit **előjeles** (Turbo Pascal) | **16 bit előjel nélküli (0–65535); a TRSE-ben nincsenek negatív számok** (a `byte` is 0–255). Kivonás alulcsordul (pl. `0-1` = 255 / 65535) – **levezetés** | [LS][RB][user] |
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
| 26 | Pascal-elemek, amelyekről a források nem szólnak | `repeat…until`, `with`, `goto`, `downto`, halmazok, valós számok, rekurzió | **nincsenek leírva** – a leírt nyelv teljes utasításkészlete a 2. fejezetben van; ezekről nincs információ (9. fejezet) | – |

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

## 6. TVC-specifikus rész: a feltöltött unitok (`TRSE/` könyvtár)

### 6.1 Fájlok, verziók
| Unit / fájl | Szerző, verzió | Tartalom |
|---|---|---|
| `TVC.tru` | Bery (Bertók Zsolt), 2023–2025, v. 2025-12-16 | A **TV-Computer ROM-rutinjait** (OS-hívások, `RST 30H`) és segédeljárásokat csomagolja: grafikus mód, paletta, keret, szöveg, vonalrajzolás, karakterdefiniálás, billentyű/botkormány, hang, fájlkezelés, I/O |
| `GE.tru` | BerySoft (Bertók Zsolt), 2023–2026, v. 2026-08-18 | **Game Engine**: sprite/image/list osztályok, háttérképernyő, hardveres scroll, raszter-IT, digitális hang, billentyű/botkormány/GameCard, szövegkiírás saját karakterkészlettel – **bővebb, mint a [GE] v0.1 leírás** |
| `TVC256K.tru` | v. 2026.09.03 (firmware v0.22) | A **„TVC256k++” bővítőkártya** unitja (kártya-regiszterek, sprite, SID, PSRAM/flash/DSK fájlrendszer, egér, BMP-betöltés, matematikai kiértékelő) |
| `music.tru` | Fast&Force – Szalontai Béla, 2024 (kódrészletek a GE-ből; a zenei adatot a kks által fejlesztett *SidDumpTVCGUI* állítja elő) | **3 csatornás zenelejátszó** hang-megszakítással |
| `TRSE bitwise operations.txt` | – | Bitműveletek (lásd 2.14) |
| `TVC sound hangmagasság értékek.txt` | – | Hangnév → PITCH táblázat (lásd 6.8) |

A unitok `@use` elérési útját a fájlok nem tartalmazzák (a unitok a TRSE egy unit-szintjén helyezhetők el, lásd 5. fejezet); a hívás a unit nevével történik: `TVC::SetGraphicsMode(...)`, `GE::Init(...)`.

### 6.2 Hogyan van megírva egy TRSE-unit a Z80-on – a konvenciók (ebből látszik a TRSE működése)
1. **Paraméterátadás globális változókon keresztül.** Minden eljárás paramétere `global`. A unit a paramétereket **rögzített RAM-címekre** képezi le az `at` módosítóval, a TVC szövegszerkesztő munkaterületén (`$0E48–$0E97`, 80 bájt; a [TVC.tru] a `$0E48–$0E6C`-t, a [GE.tru] a `$0E70–$0EA7`-et használja):
```
Mode  : byte    at $0E48;     // $0E48 - $0E97: a TVC szövegszerkesztő munkaterülete
X1    : integer at $0E4E;
procedure SetGraphicsMode(Mode : global byte);
begin
   GraphMode := Mode;
   asm("
        ld  A,[TVC_Mode]       // a paramétert a unit globális változójából olvassa
        ld  C,A
        rst $30                // TVC OS-hívás
        db  $4                 // VMODE
   ");
end;
```
2. **Elnevezés az assemblyben:** a unit változója `Unit_Változó` (`TVC_Mode`, `GE_ImagePtr`, `TVC256K_BasePort`); a unit konstansa is így (`TVC_SYS_BORDER_COLOR`); osztály-példány mutatója `GE_Sprite_this` (az `IX` regiszterbe töltve, a mezők `(IX+n)`-nel érhetők el); osztály-metódus címkéje `GE_Sprite_Put`.
3. **Címzési forma:** az asmben a változó értéke `ld A,[TVC_X]`, tárolás `ld (TVC_X),A`; a **szögletes és a kerek zárójeles forma egyaránt előfordul**, és az asm-sztringben a megjegyzés `//` vagy `;//` is lehet.
4. **Visszatérési érték Z80-on:** **bájt/boolean az `A`-ban**, **integer a `HL`-ben** (pl. `BlockRead`: `ld H,B / ld L,C`); a boolean 0/1. A függvény asm-törzse az `A`/`HL` értékkel végződik; néhány törzs explicit `ret`-tel zár, másoknál a fordító adja a visszatérést.
5. **OS-hívás:** `rst $30` + `db kód` az asm-blokkban (a hívási kódokat lásd 6.3 és [ASM] 5. fejezet).
6. **Lapozás:** az `OUT ($02),A` előtt a `($0003)` változóba is be kell írni a lapozókódot (P_SAVE): `ld ($3),A` + `out ($2),A` – minden unit így csinálja ([ASM] 2. fejezet).
7. **Optimalizáló:** a fordító a nem hivatkozott eljárásokat kihagyhatja; ezért a [GE.tru] az `Init` végén `call(GE_Sprite_SetPosition);`-t hív, hogy a `SetPosition` bekerüljön.
8. **Önmódosító kód:** a `WriteText` az `InitCharSet` paramétereit az utasítások operandusaiba írja (`ld (write_text_char_loop+1),BC`).
9. **Dokumentációs megjegyzések:** a `/** … **/` blokkok HTML-szerű jelölést (`<br/>`, `<ul><li>`) tartalmaznak, magyarul és angolul (`ENGLISH:`) – ezek az IDE súgójába kerülnek.
10. **Rendszer-RAM-használat (a unitok fejlécéből, decimális címek):** `255–2815` sprite-háttér pufferek (a szövegszerkesztő/ASCII képernyő és a definiálható karakterek területe), `3056–3655` kazetta-munkaterület (fájlkezelés nélkül szabad), `3696–3735` és `3736–3755` GE-változók, `5300–5803` stack (5803→5300), `5888–6143` tükör-tábla (sprite-tükrözés), `6144–6343` sprite-lista, `6344–6623` `List` objektumok, `5804–5887` és `6624–6638` BASIC munkaterület (szabad). A TVC-s karakterképek (`CreateCharImage`) a `$100`-tól kezdődnek.

### 6.3 `TVC.tru` – a TV-Computer ROM-rutinjai és segédek
**Konstansok:** `MEM_DEFAULT`=`$70`, `MEM_VID_ON`=`$50`, `MEM_FULL_64K`=`$B0`, `MEM_48K_VID`=`$90`; `GRAPHICS2`/`4`/`16` = 0/1/2; `PALETTE_*` (16 szín: `BLACK $00, DARK_BLUE $01, DARK_RED $04, DARK_MAGENTA $05, DARK_GREEN $10, DARK_CYAN $11, DARK_YELLOW $14, GRAY $15, BLACK2 $40, BLUE $41, RED $44, MAGENTA $45, GREEN $50, CYAN $51, YELLOW $54, WHITE $55`); `BORDER_*` (`BLACK 0, DARKBLUE 2, DARKRED 8, DARKMAGENTA 10, DARKGREEN 32, DARKCYAN 34, DARKYELLOW 40, GRAY 42, BLACK2 128, BLUE 130, RED 136, MAGENTA 138, GREEN 160, CYAN 162, YELLOW 168, WHITE 170`); `GR16_*` (0–15 színsorszám); `TEXT_STYLE_DEFAULT/NO_INK/TRANSPARENT/INVISIBLE` (0–3); `LINE_MODE_DEFAULT/OR/AND/XOR` (0–3); `JOY_UP`=2, `JOY_DOWN`=4, `JOY_FIRE`=8, `JOY_RIGHT`=32, `JOY_LEFT`=64; `SILENT_SOUND`=4095, `MAX_VOLUME`=15; rendszercímek: `SYS_TIMER`=`$0B1D`, `SYS_GRAPH_MODE`=`$0B13`, `SYS_BORDER_COLOR`=`$0B4F`, `SYS_INK_COLOR`=`$0B4D`, `SYS_PAPER_COLOR`=`$0B4E`, `SYS_TEXT_STYLE_FLAG`=`$0B50`, `SYS_LINE_MODE`=`$0B4B`, `SYS_LINE_STYLE`=`$0B4C`, portmásolatok `$0B11`/`$0B12`/`$0B13`, `FILE_BUFFER_TYPE`=`$0B6B`.

**Képernyő / memória / raszter:**
| Eljárás | Hatás (ROM-hívás kódja, ha van) |
|---|---|
| `SetGraphicsMode(Mode)` / `GetGraphicsMode() : byte` | OS `VMODE` (`$04`), töröl; a lekérdezés a `$0B13` alsó biteit adja |
| `ClearScreen()` | a `FillPattern` bájttal tölti a 16 kB VRAM-ot (VID belapozva); a mintát a `TextBackground` állítja |
| `Cls()` | OS `CLS` (`$05`) |
| `VRAMON()` / `VRAMOFF()` | lapozás `$50` / `$70` |
| `SetPalette(Nr, Color)` | `OUT ($60+Nr),Color` (Nr 0–3, Color ≤ 85) |
| `SetBorder(Color)` | a `$0B4F` változóba és a `00H` portra írja |
| `WaitForSync()` | `HALT` (a megszakításra vár; a `Delay` erre épül) |
| `SetRasterInterruptPos(LineNr)` | CRTC R14/R15 (`$70`/`$71` portok): `(LineNr div 4)·64+63` |
| `SetMemory(Mode)` / `GetMemoryMapping() : byte` | lapozás (`ld ($3),A`, `out ($2),A`) |
| `MemCopy(SourcePtr, DestPtr, Size)` | `LDIR` |
| `FillMem(DestPtr, Size, Pattern)` | `LDIR`-es kitöltés |
| `FastHLine(px1,py1,px2,Color)`, `FastVLine(px1,py1,py2,Color)`, `FastRect(px1,py1,px2,py2,Color)` | közvetlen VRAM-rajzolás **csak GRAPHICS 4**-ben (256×240) |

**Szöveg (OS):**
| Eljárás | Hatás |
|---|---|
| `GotoXY(X, Y)` | `BTEXT` (`$03`); X 1–64/32/16, Y 1–24 (bal felső = 1,1) |
| `Write(Text)` / `WriteAt(X, Y, Text)` | `VID_BKOUT` (`$02`); a szöveg nullával lezárt `^byte`, 1–254 karakter |
| `PlotTextAt(X1, Y1, Text)` | szöveg a logikai grafikus pozícióra (`BOFF`, `BABS`) |
| `SetColor(Color)`, `TextBackground(Color)`, `TextStyle(Style)` | a `$0B4D`/`$0B4E`/`$0B50` rendszerváltozókat állítja; a `TextBackground` a `FillPattern`-t is beállítja |
| `DefChar(CharCode, CharDataPtr)` | OS `DEFC` (`$0B`); 128–223, 10 bájt/karakter |
| `CreateCharImage(CharCode, Count, Background, Color)` / `PutCharImage(X,Y,CharCode,Count)` / `PutTransparentCharImage(...)` | definiált karakterekből GRAPHICS 4-es „karakterkép” készítése (kód 154–223, Count 1–80) és kirakása (átlátszó változat OR-ral) |

**Grafika (OS, logikai 1024×960 koordináták):** `PutPixel(X1,Y1)`, `Line(X1,Y1,X2,Y2)`, `LineRel(X1,Y1)`, `MoveTo(X1,Y1)`, `MoveRel(X1,Y1)`, `Rectangle(X1,Y1,X2,Y2)`, `Fill()` (`$0A`, kitöltés az aktuális tollponttól), `SetLineStyle(Style)` (1–14), `SetLineMode(Mode)` (0–3), `FillRect(X,Y,Width,Height)` (bájt-koordináták: X 0–63, Y 0–239, a `FillPattern` mintával), `VerticalBytes(X,Y,Count,Pattern)`. OS-kódok: `BABS` `$06`, `BREL` `$07`, `BON` `$08`, `BOFF` `$09`.

**Billentyűzet / botkormány:** `ReadKey() : byte` (OS `KBD_CHIN` `$91`, várakozik), `IsPressed()`, `SpacePressed()`, `ReturnPressed()`, `EscPressed()`, `CtrlPressed()`, `AltPressed()`, `ShiftPressed()` (a `$0B51`… billentyűmátrix-változókat olvassák), `Joystick(Nr, KeyCode) : boolean` (Nr 1 vagy 2: `$0B59` / `$0B5A`). **Figyelem:** a mátrix-változókat a ROM megszakításkezelője tölti; ha a megszakításkezelőt lecseréled (pl. `GE::Init` megteszi!), ezek nem frissülnek – használd a `GE::GetKeyboard`/`GetJoysticks`-ot.

**Segédek:** `In(PortNr) : byte`, `Out(PortNr, Value)`, `Rnd() : byte` (`LD A,R`), `Delay(DelayTicks)` (× 20,096 ms, `WaitForSync` alapján), `IntToStr(X1)` / `ByteToStr(Nr)` (az eredmény a `TVC_NumStr` tömbben, kiírás: `TVC::Write(#TVC_NumStr)`), `Odd(Nr) : boolean`, `GetMemByte(MemAddr) : byte`.

**Hang:** `Volume(SoundVolume)` (0–15, a `$0B13` port-6 másolaton át), `SoundOn()`, `SoundOff()`, `Sound(Pitch)` (0–4095; a hang szól `NoSound()`-ig), `SoundEx(Pitch, Duration, SoundVolume)` (OS `TONE_SET` `$33`; időtartam 20 ms-ban, 1–255), `NoSound()`. Frekvencia: `195312,5 / (4096 − Pitch)` Hz.

**Fájlkezelés (OS kazetta/lemez hívások):** `CreateFile(FileName)` (`CAS_CRTE` `$53`, max. 16 karakter), `OpenFile(FileName) : boolean` (`CAS_OPEN` `$D3`), `CloseFile()` (`CAS_CLOSE` `$54`), `ByteRead() : byte` (`CAS_CHIN` `$D1`), `BlockRead(BlockData, BlockLength) : integer` (`CAS_BKIN` `$D2`; 0 = siker, különben a be nem olvasott bájtok száma), `BlockWrite(BlockData, BlockLength) : integer` (`CAS_BKOUT` `$52`; **fájlonként csak egyszer hívható**, nem lehet több részletben menteni).

### 6.4 `GE.tru` – a Game Engine (2026-os verzió)
**Fő fogalmak** ([GE] 3. fejezet is): *direkt képernyős* (`DIRECT_TO_SCREEN`, 32K-n is) és *háttérképernyős* (`USE_BACK_SCREEN`, a felső 16 kB-ra rajzol, 64K+ kell) működés – összehasonlítás: 6.5. **`GE::Init(UseBackScreen)` átírja a `$0038` megszakítási belépést** egy minimális kezelőre (`out ($07),A / ei / ret`), így a rendszer megszakításkezelője (billentyűmátrix, óra) **nem fut**; ezt `EnableTVCITHandler` állítja vissza (kell fájlműveletekhez), `DisableTVCITHandler` kapcsolja ki újra (1–2 sprite rajzolási idejét takarítja meg képkockánként).

**Konstansok (válogatás):** `SCREEN_WIDTH`=64 (bájt), `SCREEN_HEIGHT`=240, `SCREEN_SIZE`=15360, `SCREEN_ADDR`=`$8000`, `BACK_SCREEN_ADDR`=`$C000`, `DIRECT_TO_SCREEN`=0, `USE_BACK_SCREEN`=1; `MEM_*` (mint fent); `GRAPHICS2/4/16`; `PALETTE_*` (a GE-ben nincs aláhúzás: `PALETTE_DARKBLUE`, `…DARKRED`, `…DARKMAGENTA`, `…DARKGREEN`, `…DARKCYAN`, `…DARKYELLOW`, `…GRAY`, `…BLACK2` …), `BORDER_*`; `GR4_COLOR0..3` (0, 240, 15, 255); `GR16_COLOR_*` (pl. `…BLACK`=0, `…DARKBLUE`=3, `…RED`=204, `…GREEN`=240, `…WHITE`=255); `JOY_UP`=2, `JOY_DOWN`=4, `JOY_LEFT`=64, `JOY_RIGHT`=32, `JOY_FIRE`=8; `GAMECARD_JOY_UP/DOWN/LEFT/RIGHT/FIRE` = 1/2/4/8/16; `SCROLL_UP`=1 … `SCROLL_UP_LEFT`=8; animációtípusok `LOOP_FORWARD`=0, `LOOP_PINGPONG`=1, `LOOP_BACKWARD`=2; digitális hang: `DIGI_FREQ_8_KHZ`=232, `DIGI_FREQ_4_KHZ`=206, `DIGI_FREQ_2_KHZ`=158, `DIGI_TYPE_1x4BIT`=0, `DIGI_TYPE_2x4BIT`=1, `SOUND_IT_50HZ`=77; CRTC-portok `CRTC_REG_PORT`=`$70`, `CRTC_DATA_PORT`=`$71`; billentyűmátrix-sorok `KEYBOARD_0..7` = 2897–2904 (`$0B51`…), `JOY1_STATE`=2905, `JOY2_STATE`=2906.

**Billentyűkódok:** a `KEY_*` konstansok 16 bitesek: a **felső bájt a sor bitmaszkja, az alsó bájt a mátrixsor száma** (pl. `KEY_4`=`$8000` (0. sor, 7. bit), `KEY_1`=`$4000`, `KEY_SPACE`=`$2007` (7. sor), `KEY_RET`=`$1005`, `KEY_ESC`=`$0807`, `JOY1_FIRE`=`$0808`, `JOY2_LEFT`=`$4009`) (levezetés a konstansokból és a mátrix-megjegyzésekből). A mátrix sorai: 0: `4 1 Í 6 0 2 3 5`; 1: `7 Ö Ó É Ü 9 8 ^`; 2: `R Q @ Z ; W E T`; 3: `U P Ú [ Ő O I ]`; 4: `F A < H \ S D G`; 5: `J É Ü Ret Á L K Del`; 6: `V Y Lock N Shift X C B`; 7: `M = Space Ctrl Esc : . ? , Alt`; 8: `Left Right Acc Fire Down Up Ins`; 9 (2. botkormány): `Left Right Acc Fire Down Up`.

**Általános eljárások és függvények (aláírásuk a unitból):**
| Csoport | Szignatúra – hatás |
|---|---|
| Init | `Init(UseBackScreen : boolean)`; `EnableTVCITHandler`; `DisableTVCITHandler` |
| Memória | `SetMemory(Mode : byte)`; `GetMemoryMapping() : byte` |
| Képernyő | `SetGraphics(Mode)` (OS-hívás, töröl); `GetGraphics() : byte`; `SetGraphMode(Mode)` (csak módváltás); `SetPalette(Nr, Color)`; `SetBorder(Color)`; `WaitForSync()`; `SetRasterInterruptPos(LineNr)` (0–239); `SetRasterInterruptPosEx(LineNr, CharNr)` (CharNr 0–63); `SetScreenLines(ScreenLines)` (4-gyel osztható); `SetVerticalSyncPos(VertSyncPos)` (alap 66) |
| Scroll (CRTC, **csak direkt módban**) | `ScrollUp(UpdateSpritePos)`, `ScrollDown(UpdateSpritePos)` (egységenként 4 pixelsor), `Scroll(ScrollDirection, UpdateSpritePos)` (8 irány), `ResetScroll()` |
| Grafika | `ClearScreen(Pattern)`; `FillRect(X,Y,Width,Height,Pattern)`; `FillRectAtPos(Position,Width,Height,Pattern)`; `VBytesLine(Position,Count,Pattern)`; `HBytesLine(Position,Count,Pattern)`; `PutByte(Position,Pattern)`; `GetMemByte(MemAddr) : byte`; `GetMemInt(MemAddr) : integer` |
| Háttérképernyő | `CopyBackScreenToScreen`; `CopyBackScreenRectToScreen(X,Y,Width,Height)`; `CopyBackScreenRectFromPosToScreen(Position,Width,Height)` |
| Billentyűzet | `GetKeyboard` (a mátrix beolvasása – **minden `Pressed`/`KeyPressed` előtt**); `Pressed(KeyCode : integer) : boolean`; `KeyPressed() : boolean` |
| Botkormány | `GetJoysticks`; `Joystick(Nr, JoyCode) : boolean` (Nr: 1, 2 = alap/2. botkormány; **3, 4 = GameCard botkormányai**); `InitGameCard()` (a GameCard azonosítása a `"JOY+SN"` sztringről, a slotok kártya-RAM-területén; botkormány-portok `$12/$13`, `$22/$23`, `$32/$33`, `$42/$43`) |
| Hang | `SoundOn`, `SoundOff`, `Sound(Pitch : integer)`, `NoSound`, `Volume(SoundVolume)` |
| Digitális hang | `DigiSoundOn(Frequency, DigiSoundType)` (**hangmegszakítást** engedélyez, a raszter-megszakítást letiltja; 4 kHz/1×4 bit ≈ 12,6 %, 2×4 bit ≈ 20 % CPU); `DigiSoundOff`; `PlayDigiSound(SoundEffect : pointer)` (4 bites minta; előállítás: Audacity + a *TVC digi* segédprogram 8 bites WAV-ból); `WaitForDigiSoundSync` (a `WaitForSync` helyett); `IsDigiSoundPlaying : boolean` (1×4 bit); `Is2x4bitDigiSoundPlaying : boolean` |
| Szöveg | `InitCharSet(CharSetPtr, CharSetImgWidth, CharWidth, CharHeight)` (a `WriteText` előtt kötelező); `WriteText(X, Y, Text)` (X 0–63 bájt, Y 0–239 pixel; a karakterkészlet-kép ASCII 32–90 (szóköztől Z-ig), a magyar ékezetes betűk kódjai 128–136 (nagy: Á É Í Ó Ö Ő Ú Ü Ű) és 144–152 (kicsi) – a unit megjegyzése szerint) |
| Segédek | `In(Nr)`, `Out(Nr,Value)`, `Rnd() : byte`, `Delay(DelayTicks)`, `MicroDelay(Count)`, `Odd(Nr)`, `IntToStr(IntNum : integer) : integer` (eredmény a `GE_NumStr`-ben, `#GE_NumStr`), `ByteToStr(Nr)`, `FillMem(MemAddr, Size, Pattern)`, `MemCopy(SourcePtr, DestPtr, Size)`, `CopyLines(SourcePtr, DestPtr, ScreenLines)`, `ZX7Decompress(SourcePtr, DestPtr)` |

**Sprite-kezelés – csoportos eljárások:** `ResetSpriteList()` (a lista törlése, bufferek felszabadítása), `InitSpriteMirroring()` (256 bájtos tükörtábla a `$1700`-on), `RenderAllSprites` (visszaállítja a hátterüket, kirajzolja őket, menti a háttereket), `RenderScrollSprites`, `CopyAllSpritesToScreen`, `SaveAllSpritesBackground`, `RestoreAllSpritesBackground`, `DrawAllSprites`, `PutAllSprites`, `PutScrollSprites`, `PutAllSpritesWithMirroring`. A sprite-lista kapacitása a unit megjegyzése szerint 100 elem (`6144…6343`, 2 bájt/elem).

**`GE::Sprite` osztály** (39 bájt; mezők, a unit megjegyzései szerint): `Visible` (0), `SpriteType` (1: 1 = nem maszkolt, 2 = maszkolt), `Data` (2–3), `Background` (4–5), `Position` (6–7), `LastPosition` (8–9), `VisibleState` (10, belső), `Width` (11, bájt), `Height` (12, pixelsor), `Size` (13–14), `X` (15, 0–63), `Y` (16, 0–239), `LastX`, `LastY`, `ToNextRow`, `AnimSet`, `AnimType`, `AnimPhaseCount`, `AnimPhaseNr`, `WasAnimated`, `AnimDirection`, `UseBackground`, `GroupNr`, `AnimDelay`, `AnimDelayCountdown`, `LastAnimSprite`, `Mirrored`, és a szabadon használható `State`, `Direction`, `Timer`, `Counter`, `Delay`.
| Metódus | Hatás |
|---|---|
| `Init(ImagePtr, X, Y, GetBackgroundBuffer)` | inicializálás |
| `Put` / `SmallPut` / `PutMirrored` / `ScrollPut` | felülíró kirakás (gyors-nagy / kicsi-lassú / tükrözött / scrollhoz) – nem maszkolt sprite |
| `Draw` / `DrawMirror` / `ScrollDraw` | maszkolt rajzolás, háttérmentéssel; **nem** használja az `SP`-t |
| `FastDraw` / `FastDrawMirror` / `ScrollFastDraw` | gyors maszkolt rajzolás; **az `SP`-t használja, letiltja a megszakításokat** |
| `Render` / `ScrollRender` / `ScrollFastRender` | típus szerinti kirakás (háttér visszaállítás + mentés + `Draw`/`Put`) |
| `Show` / `Hide` | a `Visible` átállítása a következő `RenderAllSprites`-ra |
| `SetBackground(Buffer)`, `SaveBackground`, `RestoreBackground`, `ScrollSaveBackground`, `ScrollRestoreBackground` | háttérkezelés |
| `CopyToScreen` | háttérképernyőről a képernyőre |
| `SetPosition()`, `UpdateLastPos` | pozíció átszámítás `X`,`Y`-ból; utolsó pozíció frissítése |
| `MoveLeft`, `MoveRight` (+`By2`), `MoveUp`, `MoveDown` (+`By2`, `By4`, `By8`) | pozícióléptetés (nem kell `SetPosition`) |
| `Collided(Sprite2 : pointer) : boolean` | ütközés egy sprite-tal |
| `CollidedWith(GroupNr / List) : integer` | ütközés egy csoport/lista elemével; az eredmény a talált sprite címe, 0 ha nincs |
| `InitAnimation(AnimPhaseCount, AnimDelay, AnimType)`, `Animation()`, `ResetAnimation(ImageSet)` | animáció; az adatban a fázisok egymás után; `ResetAnimation(#Anim+3)` – a +3 a sprite-adat fejléce (típus, szélesség, magasság) |

**`GE::Image` osztály** (11 bájt: `Bitmap`, `Position`, `Width`, `Height`, `Size`, `X`, `Y`, `ToNextRow`): `Init(ImagePtr, Width, Height)` (szélesség 1–64 bájt, magasság 1–255), `Put`, `FastPut`, `PutToPos`, `PutRect(StartX, StartY, Width, Height)`, `ScrollPut`, `ScrollPutToPos`, `SetPosition()`, `MoveLeft/Right/Up/Down` (+`By2`, `By4`).

**`GE::List` osztály:** legfeljebb **20 elemű** címlista (sprite-ek, bármilyen változó/terület címe): `Init()`, `Add(ItemAddr)`, `Count : byte`, `Get(Nr) : integer`, `Clear()`; a lista memóriája a `ListsPtr`-től foglalódik (41 bájt/lista). Példa: `enemy := PlayerSprite.CollidedWith(EnemyList); if enemy > 0 then …`.

### 6.5 A Game Engine két üzemmódja (a [GE] v0.1 leírás szerint)
| | Direkt képernyős | Háttérképernyős |
|---|---|---|
| Hová rajzol | a VIDEORAM-ba | a felső 16 kB-ra (3. lap), onnan csak a változások másolódnak |
| Gép | 32K-n is megy | 64K vagy 64K+ |
| Előny | gyorsabb; +16 kB nem kell; szinkronban szép mozgás; **csak itt működik a hardveres scroll** | több maszkolt sprite; nincs villogás |
| Hátrány | képfrissítésenként ~4–6 közepes maszkolt sprite villogás nélkül | +16 kB, lassabb |

**Memórialapozási szabályok TRSE-programokra** ([GE] 6.1): a VIDEORAM **csak a 2. lapra** lapozható; direkt képernyős módban minden képernyőművelet előtt be kell lapozni (`SetMemory(MEM_VID_ON)`); **ha a program ≤ 25 kB**, elég egyszer a program elején; ha nagyobb, a kód a 2. lapra is ráfordul, ezért csak a képernyőművelet idejére szabad belapozni, utána vissza `MEM_DEFAULT`/`MEM_FULL_64K`-ra; a **képernyőműveletet végző eljárásokat a forrás elejére** kell tenni (hogy a 0.–1. lapra forduljanak). Háttérképernyős `Init` automatikusan `U0,U1,U2,U3`-ra lapoz; kézi képernyőírásnál (pálya, pontszám) a VID belapozás a programozó dolga.

### 6.6 `TVC256K.tru` – a „TVC256k++” bővítőkártya
- A kártya **I/O alapportja** a slottól függ: slot 0–3 → `$10`, `$20`, `$30`, `$40` (`SetBasePort(Slot)`: `(Slot + 1) shl 4`); `DetectCard() : byte` végignézi a 4 slot kártya-memóriájának elejét a **`"256k++"`** azonosítóra (a slot-RAM `$0040`-től, 48 bájtonként), és az alapportot adja vissza (0 = nincs kártya).
- Hozzáférés: `WriteReg(Reg, Val)` / `ReadReg(Reg)` (+ `WriteRegSec`/`ReadRegSec`), `ExecFunction(FuncCode)`, `GetFunctionResult()`, `WaitForFunction()`, `ExecMultiFunction(Count)`; a regisztertér: sprite-regiszterek (`$00…$9E`), képernyő (`$A0…$A9`), memórialapozás (`$B0…$B7`, PSRAM), funkcióhívás és meghajtó-választás (`$C0…$CA`), USB/egér (`$D0…$D6`), vSID (`$E0…`, a SID-regiszterek `$00…$18`).
- Funkciócsoportok (eljárásnevek a unitból): **memória** `SetP2FastPage`, `SetP3FastPage`, `SetP2SlowPage`, `SetP3SlowPage`, `MemoryMoveShort/Full/FromSlow/ToSlow`, `MemoryMoveChunks…`; **sprite** `SetSpritePos`, `EnableSprite`, `SetSpritePhase`, `SetSpriteColorMode`, `SetSpriteForeground`, `GetSpriteSpCollisions`, `GetSpriteBgCollisions`, `UploadSprite`, `LoadSpriteFile`, `MirrorSpritePhase`; **képernyő/grafika** `SetVideoMode`, `SetBorderColor`, `SetScroll`, `ClrScrText`, `ClrScrBitmap`, `PrintStringASCII`, `SetPenColor`, `SetDotColor`, `DrawLine`, `DrawRect`, `FillRect`, `DrawEllipse`, `FillEllipse`, `ScanlineFloodFill`, `CopyImageBlock`, `CopySubImage`, `LoadBMP`, `DecompressZX7`, `WaitRasterLine`, `GetRasterLine`; **fájlrendszer** `OpenFile`, `CloseFile`, `ReadFile`, `WriteFile`, `FileSeek`, `OpenDir`/`ReadDir`/`CloseDir`, `MkDir`, `ChDir`, `DelFile`, `RenameFile`, `GetStat`, `MountDSK`/`UnmountDSK`, `CreatePsramDrive`, `DeletePsramDrive`; **hang** (vSID, 3 hang): `WriteSID`, `ReadSID`, `SetSIDVolume`, `SetSIDVoiceFreq`, `SetSIDVoicePW`, `SetSIDVoiceControl`, `SetSIDVoiceEnvelope`, `SilenceSID`; **egér** `GetMouseButtons`, `GetMouseDelta`, `SetMouseSpeed`; **matematika** `EvalMath`, `EvalMathInt`, `GetMathResultType/Int`; **verzió** `GetFwVersion…`. A funkciók paraméterei a unit globális változóin keresztül mennek, mint a többi unit (6.2).
- A kártya hardveres leírása nincs a forrásokban; **csak a unit saját nevei és megjegyzései** alapján dolgozz vele.

### 6.7 `music.tru` – 3 csatornás zenelejátszó
`Init(interrupt_freq : byte)` – a megszakítási frekvencia **`INTERRUPT_FREQ_8491`** (`$E9`) vagy **`INTERRUPT_FREQ_5008`** (`$D9`) lehet (nem változtat megszakítást, csak a frekvenciatáblát készíti); `Play(data_pointer : pointer; bpm : integer; graphics_mode : byte)` – a zenét a hangmegszakítás játssza (`bpm` 60–6000; `BPM_SID_8491`=500, `BPM_SID_5008`=884; `graphics_mode`: `GRAPHICS_MODE_2/4/16` = 0/1/2; a BPM = `14153/(IT-frekvencia/6/50)`, azaz a képkocka-lejátszási frekvencia 50 Hz-hez); `Stop()` (leállít és visszaállítja a TVC megszakítását); `IsMusicFinished() : byte` (0 = játszik, 255 = vége – utána `Stop()` kell).
**Korlátok lejátszás közben:** a **CRTC cursor-megszakítás tiltva**; a `HALT` a hangmegszakítás frekvenciáján (8491/5008 Hz) ébred, nem 50 Hz-en; a megszakítás **használja az árnyékregisztereket (`BC'`, `DE'`, `HL'`, `AF'`) és az `IX`, `IY`-t**, ezeket a főprogram nem használhatja; az `SP`-t nem szabad regiszterként használni. Zenei parancskódok: `MUTE`=86, `FINISH`=253, `SKIP`=254, `LOOP`=255, `FRQINC00…0F`=87…102, `FRQDEC00…0F`=103…118, `ADSR00…0F`=119…134 (hangerő-burkológörbék). A zenei adat bináris formátumát a fájl nem írja le (a *SidDumpTVCGUI* állítja elő).

### 6.8 PITCH-táblázat [PITCH] (`Sound(Pitch)`, `SOUND PITCH`)
Hangnév (a „H” a német h/B; a táblázat az A3-at 440 Hz-nek veszi):

| Oktáv | C | C# | D | D# | E | F | F# | G | G# | A | A# | H |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | – | – | – | – | – | – | – | 110 | 334 | 545 | 744 | 932 |
| 1 | 1110 | 1277 | 1436 | 1585 | 1726 | 1859 | 1984 | 2103 | 2215 | 2320 | 2420 | 2514 |
| 2 | 2603 | 2687 | 2766 | 2840 | 2911 | 2977 | 3040 | 3099 | 3155 | 3208 | 3258 | 3305 |
| 3 | 3349 | 3391 | 3431 | 3468 | 3503 | 3537 | 3568 | 3598 | 3626 | 3652 | 3677 | 3701 |
| 4 | 3723 | 3744 | 3763 | 3782 | 3800 | 3816 | 3832 | 3847 | 3861 | 3874 | 3887 | 3898 |
| 5 | 3909 | 3920 | 3930 | 3939 | 3948 | 3956 | 3964 | 3971 | 3978 | 3985 | 3991 | 3997 |
| 6 | 4003 | 4008 | 4013 | 4018 | 4022 | 4026 | 4030 | 4034 | 4037 | 4041 | 4044 | 4047 |
Frekvencia: `f = 195312,5 / (4096 − PITCH)`; 4095 = csend. (A [BASIC] hangtáblázatában a „középső C” = 3349 = itt C3.)

---

### 6.9 Tapasztalati tudástár és ismert fordítóhibák [TUD][BUG] (`TRSE/TRSE_TVC_Tudastar.md`, `TRSE/TRSE_Forditasi_Hibak_es_Buktatok.md`)

Ezt a két dokumentumot a repó tulajdonosa a saját TVC-s TRSE-projektjei (Super Mario, TVC256k, 2dfx, Game Engine, Shikaku, Quoridor, zenelejátszó, demók) tapasztalataiból írta; **a fordítóra vonatkozó állítások a generált Z80 assembly vizsgálatán alapulnak**. Az alábbiak a 2. fejezet nyelvleírását **kiegészítik** (nem szűkítik); ahol eltérnek a nyilvános forrásoktól, a 8. fejezet táblázata jelzi.

**A) Nyelvi szabályok a tapasztalatok szerint**

- **Függvény/eljárás:** a `return` és az `exit;` **nem kulcsszó** (fordítási vagy „ismeretlen változó” hiba). A visszatérési érték a függvény nevéhez rendelt érték, **egyszer**; korai kilépés helyett helyi `res` változó, amit a végén kap meg a függvénynév: `res := false; if (x < 10) then begin res := true; end; IsValid := res;`. Visszatérési típus: `byte`, `integer`, `boolean`. Az eljárás nem ad vissza értéket.
- **Nincs `var` paraméter** (`procedure P(var px : integer)` hibás). Megoldás: globális segédváltozó, függvény-visszatérés vagy `pointer`.
- **Modulo:** nincs `%`; `mod(a, b)` függvény, vagy `t := ertek / 10; e := ertek - t * 10;`. Osztás: `/` vagy `div`.
- **Bitműveletek:** `&` (AND), `|` (OR), `^` (XOR), `shr` (jobbra), `shl` (balra); logikai: `and`, `or`, `not`. ⚠ A [BIT] és a unitok XOR-ra a `xor` szót használják (8. fejezet, 2. sor) – a két írásmód közül a [BIT]/unit-forma a unitokban igazolt.
- **Feltételek:** a teljes kifejezés külső zárójelben (`while (feltétel) do`, `if (feltétel) then`); összetett feltételnél minden relációs tag külön zárójelben, **az `and`/`or` láncot párosával kell zárójelezni**: `if (((A) and (B)) and (C)) then`; hibás: `if (A and B and C) then`. A `not` figyelmeztetést ad (*NOT used within conditionals will apply to the individual expressions*), ezért logikai változónál `(x = false)`, egyébként `<>` használandó.
- **Billentyűre várás:** `while (true) do begin GE::GetKeyboard(); if ((GE::Pressed(GE::KEY_SPACE) = true) or (GE::Pressed(GE::KEY_RET) = true)) then begin break; end; end;`. Gombnyomás kezelésekor a **felengedést meg kell várni** (`while (GE::Pressed(GE::KEY_F)) do GE::GetKeyboard();`), különben az akció percenként többszázszor lefut.
- **Típusok:** csak előjel nélküli egészek (`byte` 0..255, `integer` 0..65535), nincs negatív/tört szám; a kivonás alulcsordul (`7 - 8 = 255` byte-nál, `65535` integernél). Különbség/távolság: `if (a > b) then d := a - b else d := b - a;`. Törtek: fixpontos aritmetika (érték·256 vagy ·100) vagy inline asm.
- **Tömb:** `array[méret] of típus`, 0-tól; **kezdőérték-listánál a méretet el kell hagyni**: `palya : array[] of byte = (1,2,3);` (`array[16] of byte = (…)` hibás).
- **String-konstans zárójelben:** `TxtTitle : string = ("SUPER MARIO");` (zárójel nélkül a parser összeomlik: *Fatal error during parsing*). Bájtkódokat tartalmazó (pl. ékezetes) szöveg **nem adható közvetlen paraméterként** (`DrawText(x,y,c,"a",128,"b")` – a vesszőket paraméterhatárnak veszi, „Requires 4 parameters, not 8”): deklaráld a `var` részben, és `#str`-ként add át: `strMenu1 : string = ("1. EMBER vs EMBER (2 J", 128, "t", 129, "kos)"); … DrawTextPix(40, 95, 3, #strMenu1);`.
- **`case`:** az `else` ág hibát ad (*Expected LPAREN but found ELSE*) – `if / else if / else`-t érdemes használni.
- **Struktúratömb:** `enemies[i].x := 10;` a fordítót összeomlasztja – párhuzamos tömbök: `enemy_x : array[10] of byte;`. A `pointer` közvetlen indexelése (`p[i]`) a [BUG] szerint nem fordul helyesen; mutatóléptetés vagy `ld a,(hl)` ajánlott (a [TUD] viszont `p := $8000; val := p[0];`-t mutat – ⚠ lásd 8. fejezet).
- **`for` / `fori`:** a `for` végértéke **nincs benne** (`for i := 0 to 8` → 0..7, a generált kód `inc` után `cp 8 / jr nz`), a `fori` inkluzív (`fori i := 0 to 8` → 0..8). Opcionális: `step`, `unroll`, `break`. 9×9-es tábla bejárása `for r := 0 to 8`-cal kihagyja a 8. sort/oszlopot; a 64 oszlop `for col := 0 to 63` a 63. oszlopot nem rajzolja ki.

**B) Inline assembly és a fordító működése**

- `Asm(" … ");`. Eljárás-paraméter: `localVariable_<Eljárás>_<Paraméter>` (pl. `ld a,(localVariable_DrawTextPix_text_color)`); unit-változó: `<Unit>_<Változó>` (pl. `ld a,(TVCGraph4_Y)`).
- **Z80-regiszternevet ne adj változónak/paraméternek** (`a b c d e h l af bc de hl sp ix iy`): a TRSE csendben átnevezi (`localVariable_Eljárás_varPrefixed_bc`), így a kézi `localVariable_Eljárás_bc` hivatkozás *Symbol undefined* hibát ad. Használj beszélő neveket (`blockCol`, `targetPtr`).
- **Paraméter elérése asmből csak `global` paraméterrel megy:** `procedure DrawTextRaw(global textPtr : pointer);` – nélküle a paraméter a veremre kerül, és az asm-ből hivatkozott cím `$0000` lesz.
- **`IX`/`IY`:** a helyi változós eljárások az `IX`-et (néha `IY`-t) keretmutatóként használják; ha az inline asm vagy egy megszakításrutin módosítja, **mentsd/állítsd vissza** (`push ix / push iy … pop iy / pop ix`), különben az eljárásból visszatérve a helyi változók helyett `$0000`-t olvassa a program.
- **Az OrgAsm blokkban az operandus nem lehet kifejezés:** `ld bc, 8 * 64`, `ld hl, $8000 + 128` ❌; előre kiszámolt literál: `ld bc, 512`, `ld hl, $8080` ✅.
- **Az optimalizáló nem látja az `Asm`-ben lévő hívásokat:** az a Pascal-eljárás, amit csak inline asm-ből hívsz (`call _CalcRowAddr`), „halott kódnak” számít és kimarad a binárisból. Megoldás: dummy hívás a főprogram elején (`if (false) then _CalcRowAddr();`) vagy a segédeljárás teljes asm-ben. Az **üres várakozó ciklusokat** (`for i := 0 to 1000 do;`) kitörli – használj hardveres időzítőt (`$0B1D`) vagy `djnz` ciklust.

**C) Ismert kódgenerálási hibák (a TRSE hibaüzenet nélkül hibás gépi kódot készít) [BUG]**

1. **Regiszter-felülírás összetett feltételnél:** `if (mario_y < enemy0_y + enemy0_h - 2) then` – a bal oldal a `B`-be kerül, majd a jobb oldal kiértékelése felülírja a `B`-t; a feltétel szinte mindig igaz. Javítás: a jobb oldalt előre számold ki segédváltozóba (`enemy_bottom := enemy0_y + enemy0_h - 2; if (mario_y < enemy_bottom) …`) vagy írd asm-ben.
2. **Szorzás bal oldala nullázódik összetett címszámításnál:** `bump_src := $C000 + ((chk_tid - 1) * 64) + (wcol & 3);` – a generált kód `ld hl,0 / call mul_16x8`, így a szorzat 0. Javítás: kézi eltolás asm-ben (·64 = 6× `add hl,hl`).
3. **Konstans kivonás helyett összeadás** (`add/adc` `sub/sbc` helyett) számlálóknál, pl. fájl-/zenevég vizsgálatánál; ilyenkor a hátralévő méret sosem fogy el. Javítás: közvetlen hardveres bájtszámláló vagy kézi 16 bites kivonás (`or a / sbc hl,de`).
4. **`peek(cím, lap)` Z80-on nem generál memóriaolvasást** (C64-specifikus), a célváltozó a regiszterben maradt értéket kapja. Javítás: `pointer` (`p := $8000; val := p[0];`) vagy inline asm (`ld a,($0B59) / ld (joy_val),a`).
5. **`GE::Sprite.Init` – `GE_Size` hiba:** a `Size := Width * Height` elveszett; a `GE.tru` kézi javítást tartalmaz (`ld (GE_Size),HL`).

**D) TVC-specifikus megjegyzések a tudástárból [TUD]**

- **Memória:** alapállapot (`$70`): LAP0 ROM, LAP1 rendszermemória, LAP2 felhasználói RAM/VRAM-hely, LAP3 felhasználói RAM/háttérképernyő. VRAM be: port `$02` = `$50` (VRAM a `$8000..$BBFF` tartományban, 15 360 bájt), ki: `$70`. (Részletek: [ASM] 2. és 4. fejezet.)
- **G4 (256×240):** 64 bájt/rasztersor; a 8×10 pixeles karakter **2 bájt széles** a VRAM-ban, soronként max. 32 karakter. **Túlcsordulás:** ha `X + hossz*8 > 256`, a szöveg a következő rasztersor bal szélére tér vissza; a szöveg hossza ≤ (256 − X) / 8 (pl. X = 174 → max. 10 karakter).
- **G4 pixelbitek egy bájtban:** 0. pixel b7+b3, 1. pixel b6+b2, 2. pixel b5+b1, 3. pixel b4+b0. Színmaszk-tábla (4 pixel × 4 szín): `col_tab : array[16] of byte = (0,0,0,0, 128,64,32,16, 8,4,2,1, 136,68,34,17);`.
- **TVCGraph4:** `HLineDirect(X1, Y, X2, Color)` (az `Y` a 2., az `X2` a 3. paraméter), `VLineDirect(X, Y1, Y2, Color)`; a középső bájtok ciklikus kiírása előtt a maszkot `ld E,A`-val be kell tölteni, különben szaggatott vonal / lyukas körkitöltés lesz. Villogásmentes mozgatás: teljes újrarajzolás helyett csak a régi pozíciót töröld és az újat rajzold.
- **Paletta (kódok):** `$00` fekete, `$01` sötétkék, `$04` sötétpiros, `$05` sötétmagenta, `$10` sötétzöld, `$11` sötétcián, `$14` sötétsárga, `$15` szürke, `$41` kék, `$44` piros, `$45` magenta, `$50` zöld, `$51` cián, `$54` sárga, `$55` fehér (nevek: `PALETTE_*`, a unitonkénti írásmódhoz lásd a 8. fejezet 5. sorát).
- **Hang:** `GE::Volume(8); GE::Sound(3909); TVC::Delay(1); GE::SoundOff();`; PITCH-példák: C1 1110, G1 2103, C2 2603, G2 3099, C3 3349, E3 3503, G3 3598, C4 3723, E4 3800, G4 3847, A4 3874, C5 3909, E5 3948, G5 3971, A5 3985, C6 4003, E6 4022, G6 4034.
- **Digitális hang (`GE`):** `GE::DigiSoundOn(GE::DIGI_FREQ_4_KHZ, GE::DIGI_TYPE_1x4BIT);` indításkor; `sfx : incbin("lepes.bin");` majd `GE::PlayDigiSound(#sfx);`. **A hang-IT 4000 Hz** (50 Hz helyett), ezért a `TVC::Delay` 80-szor gyorsabb – képkockaváráshoz `GE::WaitForDigiSoundSync()` kell (`for i := 0 to frames do GE::WaitForDigiSoundSync();`); a lejátszás végét `GE::IsDigiSoundPlaying()` mutatja.
- **Nagy hangminta az U2-ben:** `sfx_win : incbin("win.bin", $8000);`, lejátszás előtt `GE::SetMemory(GE::MEM_DEFAULT)` (U2 a `$8000`-on). **Buktató:** a lejárt hang után az árnyék-`HL'` a `$8000..$BFFF` tartomány végére mutat; ha a VRAM-ot visszalapozod, a 4 kHz-es IT a képpontbájtokat kezdi kiküldeni a `$06` portra, és a kép G2 módra ugrik. **Megoldás a visszalapozás előtt:** `di / exx / ld hl, GE_NoDigiSoundIsPlaying / exx / ei`, majd `GE::SetMemory(GE::MEM_48K_VID)`, végül G4 mód: `ld a,1 / out ($06),a`.
- **Teljes képernyős kép az U3-ban:** `img : incbin("focim.bin", $C000);` (256×240 G4 = 15 360 bájt); `GE::SetMemory(GE::MEM_48K_VID)` (`$90`) mellett a VRAM a `$8000`-on, az U3 a `$C000`-en. Mozaikos megjelenítés: 16 × 15 = 240 darab 16×16-os blokk, két hullámban (páros, majd páratlan sakktábla-mezők); törlés fordított sorrendben.
- **Magyar ékezetek a `font1280.bin`-ben (8×10):** Á 128, É 129, Í 130, Ó 131, Ö 132, Ő 133, Ú 134, Ü 135, Ű 136; á 144, é 145, í 146, ó 147, ö 148, ő 149, ú 150, ü 151, ű 152.
- **Bevitel:** TVC-s játékban a fő gomb a `KEY_SPACE` és a `JOY1_FIRE` (az `ENTER` kerülendő); mozgás `KEY_W/S/A/D` vagy `JOY1_UP/DOWN/LEFT/RIGHT`; a nem csatlakoztatott botkormány (pl. 2.) lebegő vonalai hamis jelet adhatnak. Billentyűkonstansok: `KEY_A..KEY_Z`, `KEY_0..KEY_9`, `KEY_SPACE`, `KEY_RET`, `KEY_ESC`, `KEY_CTRL`, `KEY_SHIFT`, `KEY_LOCK`, `KEY_ALT`. **Időzítő:** `$0B1D` (16 bites, ~20,096 ms-onként nő).

## 7. Mintaprogram (a dokumentált hívásokból összeállítva – **nem futtattam, levezetés**)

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
    GE::SetMemory(GE::MEM_VID_ON);             // VIDEORAM a 2. lapra (kis program)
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
A `@use` sor a unit tényleges elérési útjától függ (a fájlok nem adják meg).

---

## 8. Forrásellentmondások és pontatlanságok

| # | Téma | Állítások | Javaslat |
|---|---|---|---|
| 1 | **`integer` előjele** | [RGC]: „16-bit signed”; [LS], [RB]: előjel nélküli | **Előjel nélküli (0–65535); a TRSE-ben csak pozitív egész számok vannak** (felhasználói megerősítés). Az `x := -1` jellegű [RGC] példák (és a unitok `< 0` vizsgálatai) emiatt hatástalanok |
| 2 | **XOR jele** | [RGC] és [TUD]: `^`; [BIT] és a unitok: **`xor`** szó | a unitokban és a [BIT]-ben `xor` szerepel (igazolt); a `^` a [TUD]/[RGC] szerint is használható – ha az egyik nem fordul, próbáld a másikat |
| 3 | **A [BIT] példa kezdőértéke** | `b : byte = $10101010;` (hex), a megjegyzések viszont `%10101010`-et feltételeznek | a bináris `%10101010` a helyes |
| 4 | **Értékadás a [GE] v0.1 példáiban** | `PlayerSprite.X = …` (`=`) | `:=` (a [GE.tru] példái is `:=`-t írnak) |
| 5 | **Paletta-konstansok neve** | a TVC.tru-ban `PALETTE_DARK_BLUE`, `PALETTE_DARK_CYAN` (aláhúzással); a GE.tru-ban és a [GE]-ben `PALETTE_DARKBLUE` | **unitonként más**: `TVC::PALETTE_DARK_CYAN`, `GE::PALETTE_DARKCYAN`; a `BORDER_*` mindkettőben aláhúzás nélkül |
| 6 | **`SpriteType`** | a [GE] változótáblában „-1: szimpla” elírás | 1 = nem maszkolt, 2 = maszkolt |
| 7 | **Paramétercsoportok elválasztója** | dokumentált: `;` (`a,b:byte; c:pointer`); a `SoundEx` a [TVC.tru]-ban vesszőt használ | `;` |
| 8 | **Az [LS] oldal kódpéldái hibásak** | `if (a*2=b*3) then=return() …`, `integeger`, a `ReturnValue` példa másolat | a szöveges szabályokat vedd át |
| 9 | **`Wait` leírása** | Z80-at jelöl, a leírás 6502-es | Z80-os időzítés nincs megadva |
| 10 | **Változónév-ütközés hatókörök között** | [RB]: nem engedett | egyedi nevek |
| 11 | **Hangnevek oktávjelölése** | a [PITCH] fájl A3 = 440 Hz (3652); a [TVC.tru] megjegyzése „octave 4, #A (466,16 Hz) = 3677” (a [PITCH]-ben ez A#3) | a táblázat értékei egyeznek, csak az oktáv-számozás tér el |
| 12 | **`Joystick` két unitban** | `TVC::Joystick(Nr, KeyCode)` a ROM-mátrixot olvassa (a rendszer-IT kell), `GE::Joystick(Nr, JoyCode)` a `GetJoysticks` után működik, 3–4 = GameCard | `GE::Init` után a GE-s változat |
| 13 | **`pointer` indexelése** | [TUD]: `p := $8000; val := p[0];` működik (a `peek` helyett); [BUG] 5.4: a `pointer` közvetlen indexelése nem fordul helyesen | a tömb/mutató-használat a 2.4 szerint; ha a `p[i]` hibás kódot ad, mutatóléptetés vagy asm |
| 14 | **`return`/`exit`, `var` paraméter, `case … else`, `%`** | a [TUD]/[BUG] szerint nincs `return`/`exit`, `var` paraméter, `%`, és a `case … else` hibát ad; a nyilvános források ezt nem tárgyalják | `mod()`, függvénynév-értékadás, `if/else if` |
| 15 | **Z80 kódgenerálási hibák** | a [BUG] öt hibát dokumentál (6.9/C) | a 6.9 fejezet szerint kerüld ki |

---

## 9. Mit NEM dokumentálnak a források (ezért ne feltételezz)

- A bitenkénti **NOT** jele; a **`shr`**-t csak a [TUD] említi (a [BIT] és a unitok nem mutatják).
- **`downto`**, **`repeat…until`**, **`goto`**, **`with`**, halmazok, valós számok, rekurzió – a források nem írnak róluk (a 2. fejezetben leírt utasításkészlet viszont teljes érvényű).
- A Z80-os **kódgenerálás** részletei (integer szorzás/osztás módja, sebesség) az `A`/`HL` visszatérési konvenció kivételével.
- A kód/adat **elhelyezése a memórialapokon**, a kimeneti fájlformátum és a TVC-s betöltés/indítás módja, a TVC **rendszer-define** neve.
- A unitok `@use` elérési útja; a `TVC256k++` kártya hardverleírása; a `music.tru` zenei adatformátuma; a `GE::WriteText` karakterkészlet-képének pontos felépítése (a jelen leírásnál több nincs).
- A makrók/`BuildTable` JavaScript objektumkészlete a példákon túl.

---

## 10. Tanácsok MI-nek, aki TRSE-kódot ír a TVC-re

1. **`:=` az értékadás**, `=` az egyenlőség; összetett: `+=`, `-=`; bitműveletek: `&`, `|`, **`xor`**, `shl`.
2. **Csak pozitív egész számok**: `byte` 0–255, `integer` 0–65535; nincs negatív szám, a kivonás alulcsordul.
3. **`for` végértéke nincs benne**; inkluzívhoz `fori`; `step`, `unroll`, `break`, `continue` használható.
4. **Zárójelezz minden összetett feltételt**; `else` elé nincs `;`.
5. **Függvény visszatérési értéke csak egyszer adható meg** (a függvénynév egy értékadása; feltételes értéknél lokális változó + egy végső értékadás).
6. **Címhez `#`**: `p := #array;`; tömb 0-tól, nincs határellenőrzés; tömbök tömbje nincs.
7. **Egyedi változónevek** (paraméterekkel együtt); eljárás-paraméter `global` ⇒ a hívó oldalon is ugyanaz a név.
8. **Record vs class:** mutató vagy tömb a típusban ⇒ class; objektum-tömb mezőjét mutatón át írd.
9. **Képernyőművelet előtt VID belapozás** (`SetMemory(MEM_VID_ON)`); a képernyő-eljárásokat a forrás elejére; nagy (>25 kB) programnál csak a művelet idejére.
10. **TVC-n nincs `moveto/printstring`**: `TVC::Write`/`WriteAt`, `GE::WriteText` stb. – a 6. fejezet szignatúrái a unitokból valók.
11. **`GE::Init` kikapcsolja a rendszer megszakításkezelőjét**: billentyű/botkormány `GE::GetKeyboard`/`GetJoysticks`-szal, fájlműveletekhez `EnableTVCITHandler`.
12. **`FastDraw`** letiltja a megszakításokat (használja az `SP`-t).
13. **Nem dokumentált dolgot ne találgass.**
14. **Olvasd el a 6.9 fejezetet** (tapasztalati tudástár és ismert fordítóhibák): `global` paraméter az asm-hivatkozáshoz, nincs regiszternevű változó, `IX`/`IY` mentése, összetett feltételnél előre kiszámolt jobb oldal, `peek` helyett `pointer`, string-konstans zárójelben, `array[]` kezdőérték-listánál.
