# TRSE és Videoton TVC Fejlesztési Tudástár és Referencia

Ez a dokumentum a **Turbo Rascal Syntax Error (TRSE)** nyelv és a **Videoton TV-Computer (TVC)** sajátosságait, szabályait, buktatóit és bevált gyakorlatait foglalja össze.

---

## 1. RÉSZ: TRSE Nyelvi Sajátosságok és Szabályok

### 1.1. Függvények és Eljárások (`function` / `procedure`)
* **NINCS `return` és `exit` kulcsszó!**
  * A TRSE-ben sem a `return`, sem az `exit;` nem kulcsszó (fordítási hibát vagy ismeretlen változó hibát adnak).
  * Strukturált `if / else` ágakkal kell a logikát felépíteni, és a függvény végén a függvény nevéhez rendelt értékkel visszatérni:
    ```pascal
    function Szorzat(a, b : byte) : byte;
    begin
        Szorzat := a * b;
    end;
    ```
* **Korai kilépés helyett a `res` minta használata ajánlott:**
  * Hozzunk létre egy helyi `res` változót, az elágazásokban azt módosítsuk, és a függvény legvégén rendeljük hozzá a függvény nevéhez:
    ```pascal
    function IsValid(x : byte) : boolean;
    var
        res : boolean;
    begin
        res := false;
        if (x < 10) then
        begin
            res := true;
        end;
        IsValid := res;
    end;
    ```
* **Támogatott visszatérési típusok:** `byte`, `integer`, `boolean`.
* **Eljárások (`procedure`):** Nem adnak vissza értéket.
* **NINCS `var` paraméter (cím szerinti paraméterátadás a fejlécekben)!**
  * A TRSE nem támogatja a szabványos Pascal-féle `var param : type` paraméterdeklarációt az eljárásfejlécekben.
  * ❌ **Hibás:** `procedure GetCoords(r : byte; var px, py : integer);`
  * ✅ **Helyes megoldás:** Globális segédváltozók használata vagy függvénnyel visszatérés / mutatók (`pointer`) használata.

---

### 1.2. Matematikai és Bitenkénti Operátorok
* **Modulo (Maradékképzés):**
  * **NINCS `%` operátor!** A `%` karakter parser hibát ad.
  * Helyette a beépített `mod(a, b)` függvény használandó:
    ```pascal
    maradek := mod(ertek, 10);
    ```
  * Vagy 8-bites gyors módszer:
    ```pascal
    tizesek := ertek / 10;
    egyesek := ertek - tizesek * 10;
    ```
* **Osztás:** `/` vagy `div` (egész osztás).
* **Bitenkénti operátorok:**
  * `&` : Bitenkénti ÉS (AND)
  * `|` : Bitenkénti VAGY (OR)
  * `^` : Bitenkénti KIZÁRÓ VAGY (XOR)
  * `shr` : Bitenkénti jobbra tolás (Shift Right, pl. `x shr 2`)
  * `shl` : Bitenkénti balra tolás (Shift Left, pl. `x shl 2`)
* **Logikai operátorok:** `and`, `or`, `not`.

---

### 1.3. Feltételes Kifejezések (`if`) és Ciklusok (`while`) Zárójelezése
* **A TRSE szigorú szabályai az `if` és `while` feltételekre:**
  1. **A teljes kifejezést mindig külső zárójelbe kell tenni:**
     * `while (feltétel) do`
     * `if (feltétel) then`
  2. **Összetett feltételeknél (`and`, `or`) minden relációs tagot KÖTELEZŐ külön zárójelbe tenni:**
     * ❌ **Hibás:** `while (bfsHead < bfsTail) and (foundTarget = false) do`
     * ✅ **Helyes:** `while ((bfsHead < bfsTail) and (foundTarget = false)) do`
     * ❌ **Hibás:** `if (dr = 1 or dr = -1) and dc = 0 then`
     * ✅ **Helyes:** `if ((((dr = 1) or (dr = -1)) and (dc = 0))) then`
  3. **A `not` operátor és a logikai változók:**
     * A TRSE-ben a `not booleanVar` helyett mindig a kifejezett egyenlőségvizsgálat a legstabilabb: `(isGameOver = false)` vagy `(turnDone = false)`.
     * ❌ **Kerülendő:** `while (not isGameOver) do`
     * ✅ **Helyes:** `while (isGameOver = false) do`
  4. **Billentyűleütésre várakozás ciklusban:**
     * ❌ **Kerülendő:** `while (not GE::Pressed(KEY_SPACE) and not GE::Pressed(KEY_RET)) do`
     * ✅ **Helyes:**
       ```pascal
       while (true) do
       begin
           GE::GetKeyboard();
           if ((GE::Pressed(GE::KEY_SPACE) = true) or (GE::Pressed(GE::KEY_RET) = true)) then
           begin
               break;
           end;
       end;
       ```

---

## 1.4. Adattípusok és Változók
* **NINCSENEK NEGATÍV ÉS TÖRT SZÁMOK a TRSE-ben (Kritikus alapszabály!):**
  * A TRSE **nem ismeri a negatív számokat** és **nem ismeri a lebegőpontos/tört számokat** (`float`, `real`)!
  * Minden típus tiszta előjel nélküli egész szám:
    * `byte`: 0 .. 255
    * `integer`: 0 .. 65535 (16-bites előjel nélküli szó)
  * **Kivonási alulcsordulás:** Ha $a < b$ (pl. $7 - 8$), az eredmény nem $-1$, hanem **`255`** (`byte` esetén) vagy **`65535`** (`integer` esetén)!
  * **Tört számok pótlása:** Fixpontos aritmetikával (pl. érték * 256 vagy * 100) vagy közvetlen beágyazott Z80 Assembly kód (`Asm("...");`) segítségével kell megvalósítani.
  * **Távolság és különbség számítása:** Mindig feltételes abszolút különbséget kell alkalmazni:
    ```pascal
    if (a > b) then diff := a - b else diff := b - a;
    ```
* **Összetett / Ékezetes karaktereket tartalmazó sztringek kezelése:**
  * Ha egy szöveg bájtkódokat (pl. ékezeteket) tartalmaz vesszőkkel elválasztva: `("szöveg", 128, "folytatás")`, azt **NEM szabad közvetlen paraméterként beírni az eljáráshívásba** (pl. `DrawText(x, y, col, "a", 128, "b")`), mert a parser a vesszőket további eljárásparamétereknek tekinti!
  * ❌ **Hibás:** `DrawTextPix(40, 95, 3, "1. EMBER vs EMBER (2 J", 128, "t", 129, "kos)");` $\rightarrow$ *Requires 4 parameters, not 8.*
  * ✅ **Helyes megoldás:** A szöveget a `var` szekcióban kell deklarálni és `#strNev` mutatóként átadni:
    ```pascal
    var
        strMenu1 : string = ("1. EMBER vs EMBER (2 J", 128, "t", 129, "kos)");
    begin
        DrawTextPix(40, 95, 3, #strMenu1);
    end;
    ```
* `array[méret] of típus`: 0-tól indexelt fix méretű tömb.
  ```pascal
  var
      palya : array[81] of byte;
      nevek : array[10] of integer;
  ```

---

### 1.5. Ciklusok és Vezérlés (`for` vs `fori` KRITIKUS BUKTATÓ!)
* **A TRSE-ben a `for` és `fori` ciklusok működése alapvetően eltér a standard Pascaltól:**
  * **`for` ciklus = NEM INKLUZÍV (kizáró felső határ!):**
    * `for i := 0 to 8 do` $\rightarrow$ **Csak 0-tól 7-ig fut le (a 8 kimarad!)**
    * `for i := 0 to 10 do` $\rightarrow$ Csak 0-tól 9-ig fut le.
  * **`fori` ciklus = INKLUZÍV (felső határt is beleértő!):**
    * `fori i := 0 to 8 do` $\rightarrow$ **0-tól 8-ig fut le (mind a 9 elem lefut!)**
    * `fori loopI := 0 to 80 do` $\rightarrow$ Mind a 81 elem (0..80) lefut!
  * **Miért fontos ez?**
    * Ha egy 9x9-es táblát `for r := 0 to 8 do` ciklussal rajzolunk, a 8. sor és a 8. oszlop sosem fog kirajzolódni!
    * Ezért tömbök bejárására és fix indexekre **mindig a `fori` kulcsszót kell használni**, vagy a felső korlátot eggyel meg kell növelni (`to 9`).
* `while (feltétel) do begin ... end;`
* `repeat ... until (feltétel);`
* `break;` : Azonnali kilépés az aktuális ciklusból.
* Opcionális kulcsszavak: `step` (pl. `fori i := 0 to 10 step 2 do`), `unroll` (ciklus kifejtése a sebességért).

---

### 1.6. Gépi kód (Inline Asm) és Változónevek
* Gépi kód beillesztése: `Asm(" ... ");`
* **Lokális paraméterek elérése gépi kódból:**
  * TRSE formátum: `localVariable_<EljárásNév>_<ParaméterNév>`
  * Példa: `ld a, (localVariable_DrawTextPix_text_color)`
* **Unit globális változóinak elérése:**
  * TRSE formátum: `<UnitNév>_<VáltozóNév>`
  * Példa: `ld a, (TVCGraph4_Y)`
* **KRITIKUS BUKTATÓ – Z80 Regiszternevek tilalma változóként:**
  * Soha **ne nevezzünk el változót vagy eljárásparamétert Z80 regiszternévről** (pl. `bc`, `de`, `hl`, `af`, `sp`, `ix`, `iy`, `a`, `b`, `c`, `d`, `e`, `h`, `l`)!
  * Ha mégis megtesszük, a TRSE ütközés-elkerülés miatt automatikusan átnevezi őket az assembly kimenetben: pl. `bc` $\rightarrow$ `localVariable_Eljárás_varPrefixed_bc`.
  * Emiatt a kézi inline assemblyben a `localVariable_Eljárás_bc` hivatkozás `Symbol undefined` hibával elszáll!
  * **Megoldás:** Mindig beszélő neveket használjunk: pl. `blockRow`, `blockCol`, `sourcePtr`, `targetPtr`.

---

## 2. RÉSZ: Videoton TV-Computer (TVC) Hardver Adottságok

### 2.1. Memóriatérkép és Lapozás (Z80 $0000..$FFFF)
* **Alapállapot (Memória alapértelmezett, $70 port):**
  * `0. lap ($0000..$3FFF)` : TVC ROM (Operációs rendszer, BASIC)
  * `1. lap ($4000..$7FFF)` : Rendszermemória (RAM)
  * `2. lap ($8000..$BFFF)` : Felhasználói RAM / VRAM helye
  * `3. lap ($C000..$FFFF)` : Felhasználói RAM / Háttérképernyő
* **VRAM bekapcsolása (Graphics eléréshez):**
  * Port $02 érték: `$50` $\rightarrow$ VRAM megjelenik a `$8000..$BBFF` címtartományban (15360 bájt).
* **VRAM kikapcsolása (Normál RAM visszaállítása):**
  * Port $02 érték: `$70` $\rightarrow$ Normál rendszermemória visszaállítva.

---

* **TVCGraph4 Vonalrajzoló Függvények és Folyamatos Vonalak:**
  * `HLineDirect(X1, Y, X2, Color)` $\rightarrow$ **Vigyázat:** Az $Y$ a 2. paraméter, az $X2$ a 3. paraméter!
  * `VLineDirect(X, Y1, Y2, Color)` $\rightarrow$ Az $X$ az 1. paraméter, az $Y1$ a 2. és $Y2$ a 3. paraméter!
  * **HLineDirect belső regisztertöltése:** A középső bájtok ciklikus kiírása előtt az `A` regiszterben lévő maszkot be kell tölteni `E`-be (`ld E, A`), különben szaggatott vonal és lyukas körkitöltés keletkezik!
* **Villogásmentes Kurzor- és Falmozgatási Minta:**
  * Mozgatáskor kerülni kell a teljes képernyő újrarajzolását (`DrawBoard()`).
  * Helyette az előző pozíciót helyileg töröljük (`EraseWallCursor` / `RedrawCell`), majd az új pozícióba rajzoljuk a kurzort.

---

### 2.3. Graphics 4 (4-színű) Képpont Bit-elrendezés és Képernyőszélesség
* **Képernyőfelbontás és Méretek:**
  * Szélesség: 256 képpont = 64 bájt / rasztersor.
  * Magasság: 240 képpont.
  * Karakterkészlet: 8×10 képpont $\rightarrow$ **1 karakter = 2 bájt széles a VRAM-ban**.
  * Egy teljes sorban **maximum 32 karakter** fér el (32 × 8 = 256 pixel).
* **Szövegtúlcsordulás és Raszter-átfordulás Buktató:**
  * Ha egy szöveg pixel szélessége meghaladja a sor végét (`X + hossz * 8 > 256`), a képpontok átcsordulnak a következő rasztersor bal szélére (visszahajlanak a bal oldalra).
  * **Aranyszabály:** Minden kiírt szöveg maximális hossza: $\text{Karakterek száma} \le \frac{256 - X}{8}$.
  * Például jobb oldali HUD sávnál ($X = 174$): $256 - 174 = 82\text{ px} \rightarrow$ **maximum 10 karakter**!

A TVC speciális bitkiosztást használ a 4 képpont 2-bites színének tárolására egy bájton belül:
* **0. pixel (bal szél):** bit 7 (felső bit) és bit 3 (alsó bit)
* **1. pixel:** bit 6 és bit 2
* **2. pixel:** bit 5 és bit 1
* **3. pixel (jobb szél):** bit 4 és bit 0

**Színmaszk táblázat 4 pixel / bájthoz:**
```pascal
col_tab : array[16] of byte = (
    0, 0, 0, 0,          // Szín 0
    128, 64, 32, 16,     // Szín 1
    8, 4, 2, 1,          // Szín 2
    136, 68, 34, 17      // Szín 3
);
```

---

### 2.4. Paletta és Keretszínek
A TVC 16 színű hardveres palettával rendelkezik. A 4-színű módban ebből 4 színt választhatunk ki (0..3 index):
* `$00` : Fekete (PALETTE_BLACK)
* `$01` : Sötétkék (PALETTE_DARK_BLUE)
* `$04` : Sötétpiros (PALETTE_DARK_RED)
* `$05` : Sötétmagenta (PALETTE_DARK_MAGENTA)
* `$10` : Sötétzöld (PALETTE_DARK_GREEN)
* `$11` : Sötétcián (PALETTE_DARK_CYAN)
* `$14` : Sötétsárga (PALETTE_DARK_YELLOW)
* `$15` : Szürke (PALETTE_GRAY)
* `$41` : Világoskék (PALETTE_BLUE)
* `$44` : Piros (PALETTE_RED)
* `$45` : Magenta (PALETTE_MAGENTA)
* `$50` : Zöld (PALETTE_GREEN)
* `$51` : Ciánkék (PALETTE_CYAN)
* `$54` : Sárga (PALETTE_YELLOW)
* `$55` : Fehér (PALETTE_WHITE)

### 2.4. Hanggenerálás és TVC Zenei Hangmagasság Értékek
* **A TVC hanggenerátora (12-bites frekvenciaszámláló):**
  * Port $04 (alsó 8 bit) és Port $05 (felső 4 bit).
  * A `GE::Sound(Pitch)` eljárás közvetlenül a 12 bites regiszterértéket várja:
* **Gyakori Zenei Hangmagasság Értékek:**
  * **Mély oktávok (effektekhez, hibahanghoz):**
    * `C1`: 1110, `G1`: 2103, `C2`: 2603, `G2`: 3099
  * **Közép oktávok (játékbeli dallamokhoz, visszajelzésekhez):**
    * `C3`: 3349, `E3`: 3503, `G3`: 3598
    * `C4`: 3723, `E4`: 3800, `G4`: 3847, `A4`: 3874
  * **Magas oktávok (lépéshanghoz, fanfárokhoz):**
    * `C5`: 3909, `E5`: 3948, `G5`: 3971, `A5`: 3985
    * `C6`: 4003, `E6`: 4022, `G6`: 4034
* **Használati minta (Chiptune / Frekvenciaszintézis):**
  ```pascal
  GE::Volume(8);
  GE::Sound(3909); // C5 tiszta zenei hang
  TVC::Delay(1);
  GE::SoundOff();
  ```

### 2.5. Digitális Hangeffektek Lejátszása (`GE::PlayDigiSound`)
* **Beállítás és Inicializálás:**
  * Mintavételezés: 4 kHz, 1x4 bit / bájt (`GE::DIGI_FREQ_4_KHZ`, `GE::DIGI_TYPE_1x4BIT`).
  * A program indulásakor be kell kapcsolni a hangmegszakítást:
    ```pascal
    GE::DigiSoundOn(GE::DIGI_FREQ_4_KHZ, GE::DIGI_TYPE_1x4BIT);
    ```
* **Hangminták beágyazása és lejátszása:**
  ```pascal
  var
      sfx_lepes : incbin("lepes.bin");
      sfx_fal   : incbin("fal.bin");
      sfx_hiba  : incbin("hiba.bin");

  procedure PlaySfxStep();
  begin
      GE::PlayDigiSound(#sfx_lepes);
  end;
  ```
* **Megszakítás-alapú háttérlejátszás és 4 kHz-es időzítés kezelése:**
  * A `GE::DigiSoundOn(GE::DIGI_FREQ_4_KHZ)` bekapcsolásakor a TVC hardveres megszakítása 50 Hz-ről (20 ms) 4000 Hz-re (0.25 ms) áll át!
  * Emiatt a standard `TVC::Delay` 80-szor gyorsabb lesz. A korrekt 50 Hz-es képkocka késleltetéshez a **`GE::WaitForDigiSoundSync()`** függvényt kell használni:
    ```pascal
    procedure FrameDelay(frames : byte);
    var fdI : byte;
    begin
        for fdI := 0 to frames do GE::WaitForDigiSoundSync();
    end;
    ```
* **Nagyobb Hangminták Tárolása a VRAM alatti U2 RAM-ban ($8000):**
  * Ha a hangminta nagy (pl. 8 KB-os `win.bin`), azt a programkód megkímélése érdekében az U2 RAM bankba ($8000) ágyazzuk be:
    ```pascal
    var sfx_win : incbin("win.bin", $8000);
    ```
  * Lejátszás előtt belapozzuk az U2 RAM-ot a VRAM helyére: `GE::SetMemory(GE::MEM_DEFAULT);` ($70)
  * Elindítjuk: `GE::PlayDigiSound(#sfx_win);`
  * Megvárjuk a lejátszás végét: `while (GE::IsDigiSoundPlaying() = true) do GE::WaitForDigiSoundSync();`
  * **KRITIKUS BUKTATÓ – U2-ből lejátszott hang utáni VideoRAM visszalapozás:**
    * Amikor a hang lejár, a Z80 `HL'` árnyékregisztere a `$8000..$BFFF` tartomány végére mutat.
    * Ha ekkor visszalapozzuk a VideoRAM-ot a `$8000` címre, a 4 kHz-es megszakítás tovább olvassa a `(HL')` memóriát. Mivel a VideoRAM képpontjai között nem biztos, hogy bit 6 = 1, a megszakítás **képpont-bájtokat kezd el kiküldeni a $06-os I/O portra (hang+videómód)**!
    * Emiatt a képernyő azonnal átugrik Gr2 (512x240) monokróm módba!
    * **Megoldás:** A VideoRAM visszalapozása előtt a `HL'` mutatót vissza KELL állítani az alsó fix RAM-ban lévő `GE_NoDigiSoundIsPlaying` címre, majd beállítani a Gr4 módot a $06-os porton:
      ```pascal
      // 1. Hangmutató visszaállítása alsó RAM-ba
      Asm("
          di
          exx
          ld hl, GE_NoDigiSoundIsPlaying
          exx
          ei
      ");
      // 2. VideoRAM visszalapozása
      GE::SetMemory(GE::MEM_48K_VID);
      // 3. Gr4 mód megerősítése
      Asm("
          ld a, 1
          out ($06), a
      ");
      ```

* **Teljes Képernyős Képek Tárolása az U3 RAM-ban ($C000) és Átmásolásuk VRAM-ba ($8000):**
  * Egy teljes 256x240 Gr4 kép mérete 15 360 bájt. Ezt az U3 RAM bankba ($C000) tölthetjük be:
    ```pascal
    var img_focim : incbin("focim.bin", $C000);
    ```
  * A 2. lapra a VRAM-ot ($8000), a 3. lapra az U3 RAM-ot ($C000) belapozva (`GE::SetMemory(GE::MEM_48K_VID);` = $90):
  * **2-hullámos Átlós Sakktábla Mozaik Megjelenítés és Letörlés:**
    * A képernyőt $16 \times 15 = 240$ darab $16\times 16$-os blokkra osztjuk.
    * **Megjelenítés (Bal-felsőtől Jobb-alsóig):**
      * 1. hullám: beugranak a páros sakktábla mezők (50%-os rács).
      * 2. hullám: beugranak a páratlan mezők, kitöltve a teljes (100%) képet.
    * **Letörlés (Jobb-alsótól Bal-felsőig):**
      * `ClearBlock16(blockRow, blockCol)` gyors Z80 assembly rutinnal ír 0-kat a VRAM blokkba.
      * 1. törlési hullámban a páratlan mezők feketednek el, 2. hullámban a páros mezők, elegánsan átúsztatva a játékot a főmenübe.

---

### 2.5. Magyar Ékezetes Karakterkódok (`font1280.bin`)
A Shikaku és Quoridor játékokban használt `font1280.bin` (8×10-es pixel font) pontos ékezetes kódjai:
* **Nagybetűk:**
  * `Á` = 128
  * `É` = 129
  * `Í` = 130
  * `Ó` = 131
  * `Ö` = 132
  * `Ő` = 133
  * `Ú` = 134
  * `Ü` = 135
  * `Ű` = 136
* **Kisbetűk:**
  * `á` = 144
  * `é` = 145
  * `í` = 146
  * `ó` = 147
  * `ö` = 148
  * `ő` = 149
  * `ú` = 150
  * `ü` = 151
  * `ű` = 152

---

### 2.6. Billentyűzet és Hardveres Időzítő
* **TVC Játék Beviteli Konvenció (SPACE és TŰZGOMB):**
  * TVC játékokban a fő akció- és jóváhagyó gomb **kizárólag a `SPACE` (`KEY_SPACE`) és a Joystick tűzgombja (`JOY1_FIRE`)**!
  * Az `ENTER` (`KEY_RET`) használata TVC játékvezérlésnél kerülendő.
  * Menüválasztás: Számgombok (`KEY_1`, `KEY_2`, `KEY_3`).
  * In-game módváltás: `KEY_L` (Lépés), `KEY_F` (Fal), `KEY_R` (Forgatás).
  * Mozgás: `KEY_W`, `KEY_S`, `KEY_A`, `KEY_D` vagy `JOY1_UP`, `JOY1_DOWN`, `JOY1_LEFT`, `JOY1_RIGHT`.
* **Billentyűzet Pergésmentesítés és Felengedésre Várakozás (Kritikus!):**
  * Gombnyomás érzékelésekor (akció, módváltás, választás) a hurokban mindig kötelező megvárni a gomb felengedését, különben egyetlen másodperc alatt több százszor is lefutna az akció:
    ```pascal
    if (GE::Pressed(GE::KEY_F)) then
    begin
        // Akció végrehajtása
        while (GE::Pressed(GE::KEY_F)) do
        begin
            GE::GetKeyboard();
        end;
    end;
    ```
* **Beépített és külső Joystickok lekérdezése (`GE.tru`):**
  * A legstabilabb a közvetlen billentyűzet-mátrix kódok használata:
    * Irányok: `GE::Pressed(GE::JOY1_UP)`, `GE::JOY1_DOWN`, `GE::JOY1_LEFT`, `GE::JOY1_RIGHT`
    * Tűzgomb: `GE::Pressed(GE::JOY1_FIRE)`
  * Nem csatlakoztatott joystickok (pl. Joystick #2) lekérdezése lebegő vonalak miatt fals pozitív jelzést adhat!
* **Gyakori billentyűkódok (`GE::Pressed`):**
  * Betűk: `KEY_W`, `KEY_S`, `KEY_A`, `KEY_D`, `KEY_L`, `KEY_F`, `KEY_R`, `KEY_C`, `KEY_M`
  * Számok: `KEY_1`, `KEY_2`, `KEY_3`, `KEY_4`, `KEY_5`, `KEY_6`, `KEY_7`, `KEY_8`, `KEY_9`, `KEY_0`
  * Funkciógombok: `KEY_SPACE`, `KEY_RET` (Enter), `KEY_ESC`, `KEY_CTRL`, `KEY_SHIFT`, `KEY_LOCK`, `KEY_ALT`
* **Hardveres 50 Hz-es időzítő:** `$0B1D` (16 bites számláló, ~20.096 ms-onként növekszik).
