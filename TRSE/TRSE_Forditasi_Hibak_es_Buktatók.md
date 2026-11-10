# TRSE (Turbo Rascal Syntax Error) Fordítási Hibák, Kódgenerálási Bugok és Nyelvi Sajátosságok

Ez a dokumentum az eddigi fejlesztési projektek (Super Mario, TVC256k, 2dfx, Game Engine, Shikaku, Quoridor, Zene streamelés, demók stb.) során feltárt és a generált Z80 assembly forráskódban beazonosított **TRSE fordítóhibákat**, **rosszul generált assembly mintákat**, valamint a **fordító összeomlását okozó parser korlátokat** foglalja össze a javítási mintákkal (workaround) együtt.

---

## 1. Kifejezés-kiértékelési és Kódgenerálási Hibák (Z80 Codegen Bugs)

Ezek a legveszélyesebb hibák: a TRSE hibaüzenet nélkül lefordítja a kódot, de a keletkező gépi kód hibás logikát hajt végre.

### 1.1. Regiszter-felülírás (*Register Stomping*) összetett feltételeknél
* **Probléma:** Ha egy `if` feltétel jobb oldala több műveletből álló kifejezés, a TRSE Z80 fordítója a bal oldal értékét betölti egy munkaregiszterbe (pl. `B`), majd a jobb oldal kiértékelése közben **felülírja ugyanezt a regisztert**, mielőtt az összehasonlítás megtörténne.
* **Példa:**
  ```pascal
  // HIBÁS KÓDGENERÁLÁS:
  if (mario_y < enemy0_y + enemy0_h - 2) then
  ```
* **Generált assembly hiba:**
  A fordító `mario_y`-t betölti a `B` regiszterbe, majd a jobb oldalhoz `B`-be tölti `enemy0_h`-t is, és végül konstans `2`-vel hasonlít össze. A feltétel szinte mindig `true`-ra értékelődik ki, függetlenül `mario_y` valódi értékétől!
* **Megoldás / Javítás:**
  1. A jobb oldalt külön előre ki kell számolni egy segédváltozóba:
     ```pascal
     enemy_bottom := enemy0_y + enemy0_h - 2;
     if (mario_y < enemy_bottom) then ...
     ```
  2. Vagy a kritikus összehasonlítást közvetlen inline Z80 assemblyvel kell megírni (`Asm("...")`).

---

### 1.2. Szorzás bal oldalának nullázása összetett címszámításban
* **Probléma:** Z80 platformon, ha egy kifejezésben konstans báziscímhez szorzást és bitműveletet adunk hozzá, a TRSE a szorzás bal oldalára fixen 0-t generál.
* **Példa:**
  ```pascal
  // HIBÁS KÓDGENERÁLÁS:
  bump_src := $C000 + ((chk_tid - 1) * 64) + (wcol & 3);
  ```
* **Generált assembly hiba:**
  ```asm
  ld hl, 0
  call mul_16x8
  ```
  A fordító eldobja a `(chk_tid - 1)` értékét, a szorzat eredménye mindig 0 lesz, így `bump_src` mindig fixen `$C000`-re mutat (pl. Marióban minden fejeléskor bármelyik doboz 4 képkockára zöld csővé változott).
* **Megoldás / Javítás:**
  Kézi shiftelés inline assemblyben (64-gyel való szorzás = 6 darab `add hl, hl` balra léptetés):
  ```pascal
  Asm("
      ld a, (chk_tid)
      dec a
      ld l, a
      ld h, 0
      add hl, hl  ; *2
      add hl, hl  ; *4
      add hl, hl  ; *8
      add hl, hl  ; *16
      add hl, hl  ; *32
      add hl, hl  ; *64
      ld de, $C000
      add hl, de
      ...
  ");
  ```

---

### 1.3. 32-bites / konstans kivonás helyett összeadás generálása Z80-on
* **Probléma:** Gyűrűpufferek, fájlolvasók vagy zenék végének vizsgálatakor (`bytesToReadHigh / bytesToReadLow`), ha egy számlálóból konstans értéket vonunk ki, a TRSE a Z80 fordítás során kivonás (`sub / sbc`) helyett **összeadást (`add / adc`) generált**.
* **Következmény:** A hátralévő méret sosem fogyott el, így a lejátszó soha nem érte el a fájl végét, és nem tekert vissza az elejére.
* **Megoldás:**
  Komplex számlálók helyett közvetlen hardveres beolvasási bájt-számlálóra kell támaszkodni (pl. `$8004`-es címen visszaadott blokkméret ellenőrzése), vagy kézi 16-bites kivonást kell végezni assemblyben:
  ```asm
  ld de, 2048
  or a            ; Carry törlése
  sbc hl, de
  ```

---

### 1.4. A `peek(cím, lap)` nem generál memória-beolvasást Z80-on
* **Probléma:** A TRSE Rascal nyelvben a `peek(cím, lap)` függvény C64-specifikus.
* **Generált assembly hiba:**
  Z80 célplatformra fordítva a TRSE **egyáltalán nem generál `ld a, (cím)` memória-beolvasó utasítást**! Emiatt a célváltozóba a CPU regiszterében éppen benne felejtett legutolsó érték kerül be (pl. a lapozó eljárás után ottmaradt `4` vagy `0`).
* **Megoldás / Javítás:**
  1. Helyette natív TRSE `pointer` használandó:
     ```pascal
     var p : pointer;
     begin
         p := $8000;
         val := p[0];
     end;
     ```
  2. Vagy inline assembly:
     ```asm
     ld a, ($0B59)
     ld (joy_val), a
     ```

---

### 1.5. Game Engine sprite méretszámítás bug (`GE_Size`)
* **Probléma:** A `GE::Sprite.Init` hívásakor a sprite szélességéből és magasságából számított terület (`Size := Width * Height`) a TRSE belső kifejezéskezelése miatt elveszett.
* **Megoldás:** A `GE.tru` unitban a sprite inicializálási blokkba kézi assembly javítást kellett beépíteni:
  ```asm
  ld (IX+13), L
  ld (IX+14), H            ;// this.Size = HL
  ld (GE_Size), HL         ;// Size := HL - for TRSE bug fix
  ```

---

## 2. Ciklusszervezési Eltérések és Buktatók (`for` vs `fori`)

### 2.1. A kizáró felső határú `for` ciklus bug
* **Probléma:** A standard Pascallal ellentétben a TRSE-ben a sima `for` ciklus **kizáró felső határú** (`exclusive`):
  ```pascal
  for col := 0 to 63 do
  ```
* **Generált assembly:**
  ```asm
  ld a, [col]
  add a, 1
  ld [col], a
  cp $3f        ; $3f = 63!
  jr nz, loop_start
  ```
  Mivel a ciklusmag lefutása és az inkrementálás után azonnal `cp 63` vizsgálat történik, a **63-as indexű elem sosem fut le** (a ciklus csak 0..62-ig hajtódik végre)!
* **Gyakorlati kár:**
  * Vízszintes képernyőgörgetésnél egy 1 bájtos (8 pixeles) fekete "szakadék" jelent meg az inicializált és a beúszó talaj között.
  * 9×9-es tábláknál a 8. sor és a 8. oszlop sosem rajzolódott ki.
* **Szabály és Megoldás:**
  Tömbök bejárására, képernyőrajzolásra és fix határokra **kizárólag a `fori` (inkluzív ciklus) használandó**:
  ```pascal
  fori col := 0 to 63 do   // Ez cp 64-et generál, így a 63 is lefut!
  ```

---

## 3. Optimalizáló (Dead-Code Elimination) Vakfoltok

### 3.1. Inline Assembly-ből hívott Pascal eljárások törlése
* **Probléma:** A TRSE optimalizálója nem vizsgálja át az `Asm(" ... ")` blokkok belsejében lévő szimbólumokat.
* **Következmény:** Ha egy Pascal eljárásra (pl. `procedure _CalcRowAddr`) nincs közvetlen hívás a magas szintű Pascal kódból, csak inline assemblyből hívjuk meg (`call _CalcRowAddr`), a compiler **halott kódnak tekinti és teljesen kihagyja a binárisból**. A híváskor a CPU üres memóriába ugrik és a program azonnal elszáll.
* **Megoldás:**
  * Vagy egy dummy hívást kell tenni a főprogram elejére: `if (false) then _CalcRowAddr();`
  * Vagy a segédeljárást is teljes egészében inline assemblyként kell megírni.

### 3.2. Üres várakozó ciklusok kiirtása
* **Probléma:** A szoftveres várakozásra szánt üres ciklusokat (`for i := 0 to 1000 do;`) az optimalizáló nyom nélkül kitörli.
* **Megoldás:** Hardveres időzítő olvasása (pl. TVC `$0B1D`), vagy inline assembly `djnz` ciklus.

---

## 4. Stack Frame és Z80 Regiszter Ütközések

### 4.1. Az `IX` és `IY` regiszterek belső frame pointerként való használata
* **Probléma:** A TRSE Pascal fordítója a helyi változókkal rendelkező eljárásokban a Z80 `IX` (és helyenként `IY`) regiszterét **stack frame mutatóként** használja.
* **Következmény:** Ha egy saját inline assembly blokk vagy megszakítási rutin átírja az `IX`/`IY` regisztert és nem állítja vissza pontosan, az eljárásból visszatérve a stack frame eltolódik, a helyi változók helyett a `$0000` címet kezdi olvasni a program, és azonnal lefagy.
* **Megoldás:**
  Minden inline assembly blokkban, ami `IX`-et használ, kötelező a mentés és visszaállítás:
  ```asm
  push ix
  push iy
  ; ... saját műveletek ...
  pop iy
  pop ix
  ```

### 4.2. Z80 regiszternevekkel egyező változónevek csendes átnevezése
* **Probléma:** Ha egy eljárás változójának vagy paraméterének a neve megegyezik egy Z80 regiszternévvel (`a, b, c, d, e, h, l, bc, de, hl, af, sp, ix, iy`):
* **TRSE viselkedés:** A fordító nem dob hibát, de az assembly kimenetben automatikusan átnevezi:
  `localVariable_Eljaras_varPrefixed_bc`.
* **Következmény:** Ha az inline assemblyben a szokásos `localVariable_Eljaras_bc` néven hivatkozunk rá, az assembler `Symbol undefined` hibával elszáll.
* **Szabály:** Soha ne használjunk regiszternevet változóként (pl. `bc` helyett `blockCol`, `hl` helyett `targetAddr`).

### 4.3. A `global` kulcsszó hiánya eljárásparamétereknél
* **Probléma:** Ha az eljárás deklarációjában a paraméterek előtt nincs ott a `global` kulcsszó:
  ```pascal
  procedure DrawTextRaw(textPtr : pointer);
  ```
  A TRSE nem generál közvetlenül elérhető globális változót (`localVariable_DrawTextRaw_textPtr`), hanem a stackre pakolja a paramétert.
* **Következmény:** Inline assemblyből a változóra hivatkozva `$0000`-s memóriacímet kapunk, a szövegkiírás elmarad és a program memóriafedési hibára fut.
* **Helyes deklaráció:**
  ```pascal
  procedure DrawTextRaw(global textPtr : pointer);
  ```

---

## 5. Parser és Szintaktikai Korlátok (Fordító Összeomlások)

### 5.1. String konstans deklaráció kötelező zárójelezése
* ❌ **Hibás (Compiler crash):**
  ```pascal
  TxtTitle : string = "SUPER MARIO";
  ```
  A TRSE parser memóriahibával elszáll (`Fatal error during parsing`).
* ✅ **Helyes (Kötelező a zárójel):**
  ```pascal
  TxtTitle : string = ("SUPER MARIO");
  ```

### 5.2. Tömb deklarációja kezdőérték-listával
* ❌ **Hibás:**
  ```pascal
  palya : array[16] of byte = (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16);
  ```
* ✅ **Helyes:** Kezdőérték-lista esetén tilos a szögletes zárójelbe méretet írni:
  ```pascal
  palya : array[] of byte = (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16);
  ```

### 5.3. Struktúrák tömbjeinek közvetlen mezőelérése
* ❌ **Compiler összeomlás:** A TRSE AST-generátora elszáll, ha tömbbe szervezett struktúrák/objektumok mezőit közvetlenül indexeljük:
  ```pascal
  enemies[i].x := 10;
  ```
* ✅ **Megoldás:** Segédváltozó vagy párhuzamos tömbök használata:
  ```pascal
  enemy_x : array[10] of byte;
  enemy_y : array[10] of byte;
  ```

### 5.4. Közvetlen pointer tömbindexelés
* ❌ **Hibás:** A TRSE nem támogatja a `pointer` típus közvetlen tömbindexelését:
  ```pascal
  var p : pointer;
  val := p[i]; // Nem fordul le helyesen
  ```
* ✅ **Megoldás:** Címnövelés vagy assembly `ld a, (hl)`.

### 5.5. Logikai kifejezések (`and`, `or`) szigorú kettes zárójelezése
* ❌ **Hibás:** A TRSE kifejezéselemzője nem fogad el 3 vagy több tagú láncokat:
  ```pascal
  if (A and B and C) then
  ```
* ✅ **Helyes:** Szigorúan párosával, többszörösen zárójelezve:
  ```pascal
  if (((A) and (B)) and (C)) then
  ```

### 5.6. A `not` operátor hibás precedenciája feltételekben
* A TRSE figyelmeztetést dob és félreértelmezi a feltételt:
  `Warning: Be careful, NOT used within conditionals will apply to the individual expressions, not the comparator <>`
* ❌ **Kerülendő:** `while (not isGameOver) do` vagy `if (not (a = b)) then`
* ✅ **Helyes:** Mindig explicit egyenlőségvizsgálat:
  ```pascal
  while (isGameOver = false) do
  if (a <> b) then
  ```

### 5.7. `case` blokkban az `else` ág hibája
* A TRSE a standard Pascal `case ... else` ágánál elveszíti a szintaxis-elemző blokkokat (`Expected LPAREN but found ELSE`).
* **Megoldás:** Helyette strukturált `if / else if / else` használata ajánlott.

### 5.8. Beépített OrgAsm assembler matematikai korlátai
* Az `Asm(" ... ")` blokkokban az utasítások paramétereiben **nem szerepelhet kifejezés vagy szorzás**:
  * ❌ `ld bc, 8 * 64`
  * ❌ `ld hl, $8000 + 128`
  * ✅ Csak előre kiszámolt fix literálok: `ld bc, 512`, `ld hl, $8080`.

### 5.9. Negatív (`signed`) és Tört (`float`) számok hiánya
* A TRSE **kizárólag előjel nélküli egész számokat ismer** (`byte`: 0..255, `integer`: 0..65535).
* Ha $a < b$, a kivonás alulcsordul: $7 - 8 = 255$ (`byte`) vagy $65535$ (`integer`)!
* **Szabály:** Távolságszámításnál mindig feltételes abszolút különbséget kell alkalmazni:
  ```pascal
  if (a > b) then diff := a - b else diff := b - a;
  ```
