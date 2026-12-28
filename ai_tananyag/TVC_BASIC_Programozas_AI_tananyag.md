# Videoton TV-Computer (TVC) – BASIC programozás
## AI-tananyag: a TVC BASIC nyelv, grafika, hang, memória, gépi kódú kapcsolatok

> **Cél.** Ez a dokumentum arra készült, hogy egy MI (vagy egy programozó) ennek alapján tudjon **működő TVC-BASIC programot írni** a Videoton TV-Computerre.
> **Alapelv.** Minden állítás a `tvcdoc` repó dokumentumaiból származik (forráskulcs lent). Ahol a források **ellentmondanak**, ott `⚠ ELLENTMONDÁS` jelölés van (és a 14. fejezetben összegyűjtve); ahol valami **nincs dokumentálva**, azt kimondom (16. fejezet). A saját levezetéseimet `(levezetés)`-sel jelölöm.
> **Nyelv.** Magyar; a BASIC kulcsszavak, a rendszerváltozók nevei az eredetiek.
> **Társdokumentum.** Az assembly-oldalról (portok, lapozás, videómemória, RST 30H hívások) lásd: `TVC_Assembly_Programozas_AI_tananyag.md`. Ez a dokumentum csak annyit ismétel meg belőle, amennyi a BASIC-ből (POKE/PEEK/OUT/IN/USR/EXT) való eléréshez kell.

> **Példaprogramok.** BASIC listák: `csupajatektvc.md`, `tvcbiblia.md`. Nagyobb, tisztán BASIC játékok kommentezett forrása (hardveres görgetéssel, zenével) a külső Fast&Force repóban van: [sources/Kulso_forrasok.md](../sources/Kulso_forrasok.md). A `tvcbiblia.md` és a többi könyv beolvasásból készült, a listákban felismerési hiba lehet.

---

## 0. Forráskulcs

| Jelölés | Fájl a repóban | Mire használom |
|---|---|---|
| **[BSEG]** | `basicprogramozasisegedlet.md` | A BASIC nyelv hivatalos referenciája (parancsok, utasítások, függvények, memória, adatábrázolás, USR/EXT) – **a legfontosabb forrás** |
| **[KEZ]** | `kezelesiutmutato.md` | Kezelési útmutató (szerkesztés, színek, grafika, hang, BASIC-szabályok, hibaüzenetek, színtábla, hangtáblázat) |
| **[PLUS]** | `tvc64k_plus.md` | A 64k+ gép és a BASIC 1.3 / 2.0 változásai, tokentáblázat, hibakódok, rendszerváltozók (magyar) |
| **[B20]** | `tv_computer_basic_200_en.md` | A BASIC 2.0 angol nyelvű leírása (IS Systems Ltd., 1987), a belső RST 18H függvények |
| **[TB]** | `tvc_basic.md` | „TVC BASIC” feladatgyűjtemény (tanulókönyv) |
| **[BIBL]** | `tvcbiblia.md` | „TVC Biblia” – példaprogram-gyűjtemény (TAB, AT, szeletelés, logikai értékek, RND stb.) |
| **[ROM-K]** | `Kaszanyiczki Laszlo - A Videoton TV-Computer ROM listaja.md` | A ROM-lista (hibaüzenet-táblázat) |
| **[OS]** | `operaciosrendszer.md` | Operációs rendszer könyv (LOMEM/VLOMEM, EXT példák) |
| **[KISS]** | `Kiss_Andras_…_elso_resz.md` | Üzembe helyezés és alapparancsok (hibaüzenetek, LOAD/RUN) |
| **[ASM]** | `ai_tananyag/TVC_Assembly_Programozas_AI_tananyag.md` | A társdokumentum |

---

## 1. Mi más a TVC BASIC, mint a legtöbb 8 bites BASIC (pl. ZX Spectrum, Commodore, MSX)?

Ez a lista a leggyakoribb hibaforrás – egy MI-nek ezeket kell először tudnia. (A felsorolt tulajdonságok a forrásokból valók; az összehasonlító megjegyzések a többi gépről a **saját ismeretem**, nem a dokumentumoké – ezeket „nem-forrás” jelöli.)

1. **Sorszámok 1–9999**, egy sor max. **250 karakter**, több utasítás `:`-tal elválasztva. [BSEG][KEZ]
2. **Nincs `LEFT$`/`RIGHT$`/`MID$`**: a stringeket **szeletelés** kezeli: `A$(5:7)`, `A$(:3)`, `A$(4:)`, `A$(6)`. A string első elemének indexe **1**; a tömbindex **0**-tól indul. Konkatenáció: **`&`** (nem `+`). [KEZ 6]
3. **Egy stringváltozó alapból max. 18 karakter!** Hosszabbhoz `DIM A$*46` kell (a string konstansok max. 254 karakteresek). Túlcsordulás esetén `Overflow` hiba. [BSEG][KEZ]
4. **A kulcsszavak a program tárolásakor 1 bájtos tokenekké alakulnak**; a változónév **nem kezdődhet kulcsszóval** (de tartalmazhat). Kis- és nagybetű egyenértékű (a kisbetűket nagybetűvé alakítja). [KEZ 3, 6]
5. **`PRINT AT sor,oszlop:` és `PRINT USING …:` után KETTŐSPONT** kell (nem vessző!): `PRINT AT 2,3:"TERÜLET:";`. A `PRINT USING "##.#":A` formában is kettősponttal. [KEZ 6/12]
6. **`ELSE` elé kettőspontot kell tenni**: `IF A<0 THEN PRINT "neg": ELSE PRINT "nem neg"`. [KEZ 6/11][BSEG]
7. **Grafika: `PLOT` logikai koordinátákkal (1024 × 960), origó BAL ALUL** (0,0), függetlenül a GRAPHICS módtól. A „toll” fogalom: `,` = toll fel, `;` = toll le (vonalhúzás). [BSEG][KEZ]
8. **Három grafikus mód** `GRAPHICS 2 / 4 / 16` (2, 4 vagy 16 szín; 512/256/128 képpont soronként, mindig 240 sor, 24 karaktersor); **alapérték: `GRAPHICS 4`**. A `GRAPHICS` törli a képernyőt és alaphelyzetbe állítja a színeket. [BSEG][KEZ]
9. **Színek: paletta.** 2/4 színű módban `SET PALETTE` választja ki a 16 színből az aktuális 2/4-et; `SET INK`/`SET PAPER` ezek **sorszámát** adja meg (16 színű módban a 16 szín sorszámát). A `SET BORDER` mindig **palettakódot** vár. A palettakód **nem** a sorszám (pl. zöld = sorszám 12, palettakód 80). [BSEG][KEZ]
10. **Nincs `INK`/`PAPER`/`BRIGHT` attribútum-blokk** (nem-forrás: a ZX Spectrum-mal ellentétben): a képernyő bitmap, a karakterek a mindenkori INK/PAPER színnel egy 8×10-es mezőbe rajzolódnak. [KEZ]
11. **Logikai igaz = −1**, hamis = 0; az `IF` a 0-tól különböző értéket igaznak veszi. [BSEG][BIBL]
12. **Aritmetika: 12 helyiértékű BCD**, a változók 10 helyiértékre kerekítve tárolják (nem bináris lebegőpont). [KEZ 6/10][BSEG]
13. **Perifériák `#n` számmal** (0 képernyő, 1 billentyűzet, 2 editor, 3 hang, 4 nyomtató, 5 kazetta, 6 bővítőkártya) – `PRINT #5:…`, `INPUT #5:…`, `OPEN`/`CLOSE`. [BSEG]
14. **`SOUND PITCH/VOLUME/DURATION`**: a hang frekvenciája `195312,5/(4096−PITCH)`; 1 csatornás. [KEZ 5]
15. **A BASIC-ben a videómemória a `POKE`/`PEEK` számára a valódi cím + 16384-en érhető el** (kezdőcím 49152). [KEZ 4.1]
16. **Gépi kód:** `USR(cím[,érték])` és `EXT n,hl,de,bc` (az `USRTAB`-ból), `LOMEM` a BASIC-program feljebb tolására. [BSEG]
17. **A kulcsszókészlet zárt és kicsi** (teljes lista: 15.4): nincs benne pl. `LEFT$/RIGHT$/MID$`, `WHILE`, `REPEAT` – ezeket a felsorolás nem tartalmazza, ezért ne használd őket. Kör/ellipszis, téglalap, sokszög csak a 2.0-tól van (`PLOT ELLIPSE/RECTANGLE/POLYGON`).

---

## 2. A nyelv alapelemei

### 2.1 A program felépítése

```
sorszám   utasítás[:utasítás…]   [REM megjegyzés]
```
- Sorszám: **1–9999** (kötelező). Ötös-tízes léptékű számozás ajánlott a beszúráshoz. [BSEG]
- A memóriában a sorok sorszám szerint növekvő sorrendben állnak. [BSEG]
- Az utasításokat `:` választja el. A `REM` után ugyanazon sorban nem lehet újabb utasítás. [BSEG] A BASIC 2.0 dokumentuma a utasításvég jelölőjeként említi a `:`-ot, a `!` megjegyzést és a sorvéget; a `!` az ismert példákban sormegjegyzés (pl. `100 PRINT … ! gyors skála`). [B20 C][BSEG SOUND] A `!` pontos szintaxisát külön nem írják le.
- Közvetlen (parancs-) módban a sorszám nélküli sort azonnal végrehajtja; a sorszámmal kezdődőt programsorként eltárolja. A legtöbb utasítás parancsként is, programban is használható. [KEZ 3][BSEG]
- Üzenetek: `ok` – kész; `Searching`, `Found:`, `Reading:` – kazettakezelés. [KEZ][KISS]

### 2.2 Konstansok
- Numerikus: legnagyobb `0.999999999E+63`, legkisebb `0.1E-63` (az E után az exponens). [BSEG]
- String: idézőjelben, max. **254** karakter. `LET`-nél kötelező az idézőjel; `DATA`-ban és `INPUT`-nál legtöbbször elhagyható. [BSEG]
- Stringkonstansban lehet betű, szám, írásjel, táblázatrajzoló és felhasználói karakter. [BSEG]

### 2.3 Változók
- A név tetszőleges hosszú; az első karakter betű; tartalmazhat kis/nagybetűt, számjegyet, a `? [ \ ] _ .` írásjeleket [BSEG] ([KEZ 6/4]: a `?`, `[`, `\`, `]`, `_` jelek és a **128…159 kódú karakterek** – a magyar ékezetes betűk és a táblázatrajzoló karakterek; a [BSEG] a `.`-ot is felsorolja). A változónév nem kezdődhet BASIC kulcsszóval; egy betűközzel kell elválasztani a követő számtól vagy kulcsszótól. [KEZ]
- **Típus:** string változó neve `$`-ra végződik; a numerikus változónak nincs típusjele. **Típus nem definiálható.** [BSEG][KEZ]
- Értékadás előtt a numerikus változó értéke 0. [KEZ]
- **Alap-stringhossz: 18 karakter.** Dimenzionálás: `DIM A$*46`, `DIM B$(2,3)*36` (elemhossz 1…254). [BSEG][KEZ]
- Tömb: `DIM T(4,4)` – a tömbindex minden dimenzióban **0**-tól indul; a DIM-mel a numerikus elemek 0-ra, a stringek üres stringre állnak; kétszer dimenzionálva `*** Variable declared twice`. Tömb használata előtt dimenzionálni kell. [BSEG]
- A `RUN` törli a szimbólumtáblában lévő változókat és függvénydefiníciókat (ezért nem mindegy, hogy a programot az elejéről indítjuk-e `RUN sorszám`-mal). [BSEG]

### 2.4 Operátorok és precedencia (magasabbtól az alacsonyabbig)

| Szint | Operátor |
|---|---|
| 1 | `( )` |
| 2 | `^` (hatványozás) |
| 3 | `*  /` |
| 4 | `+  -` |
| 5 | `=  <>  <  <=  >  >=` |
| 6 | `NOT` (bitenkénti) |
| 7 | `AND` (bitenkénti) |
| 8 | `OR  XOR` (bitenkénti) |

Azonos szinten balról jobbra. Példák [BSEG]: `PRINT 2+3*5` → 17; `PRINT (2+3)*5` → 25; `PRINT 20-2*9+4/2*3` → 8; `PRINT 2<3` → −1; `PRINT 3<2` → 0; `PRINT 100 OR (1<2)` → −1.
- Többszörös értékadás (`LET A=B=C=2`) **nem megengedett**. [BSEG] (Az `C=A=B` viszont értékadás a relációra: `C` = a reláció logikai értéke, −1/0. [BIBL] )
- Összehasonlításban a string hossza **1.3-tól** nem számít (az „ABC” kisebb a „BC”-nél); a 2.0 a kifejezés típusát csak a relációs tagok elemzése után dönti el, ezért `PRINT "ABC"<"BC"` érvényes. [PLUS][B20]
- Matematikai függvény-hiányok pótlása: lásd 15.5.

### 2.5 Perifériák (eszközszámok)

| # | Eszköz | # | Eszköz |
|---|---|---|---|
| 0 | képernyő (video) | 4 | párhuzamos nyomtató |
| 1 | billentyűzet | 5 | kazettás magnó (alap) |
| 2 | editor | 6 | bővítőkártya |
| 3 | hanggenerátor | | |

Hivatkozás: `#szám`. [BSEG][KEZ 6/14] Az `AT` és `TAB` csak a 0, 2, 6 perifériára hatásos. [BSEG]

---

## 3. Szerkesztés, billentyűzet, képernyő-szerkesztő [KEZ 2]

- A „Screen Editor” kezeli a képernyőt: **bármely képernyőn látható sort a kurzorral meg lehet közelíteni, módosítani, majd `RETURN`-nel újra eltárolni/végrehajtani**. A `RETURN` mindig a **teljes logikai sort** veszi figyelembe (logikai sorhossz 250), akkor is, ha az több fizikai sorból áll. A módosítás csak a `RETURN` leütésére válik érvényessé.
- Bekapcsoláskor: 24 sor × 32 karakter, fekete háttéren zöld; a színkapcsoló fekete-fehér állásában fehér. (Szín/fehér alapszín a RESET után is megmarad.)
- Kurzor: villogó téglalap; **S** (SHIFT LOCK), **C** (CAPS LOCK), **A** (ALT LOCK) betűs inverz kurzor jelzi a LOCK állapotot.

| Funkció | Billentyű / kód |
|---|---|
| Kurzor mozgatása | beépített botkormány, vagy CTRL+D jobb, CTRL+S bal, CTRL+E fel, CTRL+X le |
| `DEL` (karaktertörlés balra) | DEL vagy CTRL+H |
| `DC` (karakter kiejtése a kurzornál) | SHIFT+DEL vagy CTRL+G |
| `INS` (beszúrás) | INS vagy CTRL+V |
| `TAB` | CTRL+I (tabulációs pozíciók: 16 kar./sor: 1, 9; 32: 1, 9, 17, 25; 64: 1, 9 … 57) |
| `IL` (sorbeszúrás) | CTRL+N |
| `DL` (sor kiejtése) | CTRL+Y |
| `CEL` (törlés a sor végéig) | CTRL+K |
| `RETURN` | RETURN vagy CTRL+M |
| Program megszakítása (STOP) | CTRL+ESC |
| Kiírás felfüggesztése | CTRL+P (bármely gomb folytatja) |

- **LOCK:** LOCK+SHIFT = SHIFT LOCK (kisbetű helyett nagybetű, szám helyett írásjel); LOCK+CTRL = CAPS LOCK (csak betűk nagybetűsek); LOCK+ALT = ALT LOCK; a LOCK önmagában megszünteti. A SHIFT/CTRL/ALT módosítót **előbb** kell lenyomni, mint a módosítandó gombot.
- **CTRL**: vonalrajzoló (táblázat) karakterek, a felhasználó által definiálható karakterek egy része; **ALT**: a definiálható karakterek döntő része. Teljes billentyű→kód táblázat: [ASM] 15.A és [KEZ] Függelék.
- **Autorepeat:** `SET DELAY n` (az ismétlés indulása előtti késleltetés = n/50 s), `SET RATE n` (ismétlési időköz = n/50 s). Alapérték: `SET DELAY 30`, `SET RATE 3` (0,6 s várakozás, 16,7 Hz). [KEZ 2.2.3]
- **BASIC 2.0 feladatbillentyűk:** LOCK + számgomb → `FKEY` stringje (lásd 10.3).
- Hibás sor `RETURN` után: hibaüzenet + a hibás sor visszaírása a javításhoz.

---

## 4. Parancsok és utasítások – teljes referencia

Jelölés: `[ ]` elhagyható, `…` ismételhető; `periféria` = `#n`. Forrás, ha nem jelölt: [BSEG].

### 4.1 Programkezelés

| Utasítás | Alak és hatás |
|---|---|
| **NEW** | Törli a programot (és a `TRACE`-t kikapcsolja). Programból is használható. |
| **RUN** | `RUN` / `RUN sorszám` – a legalacsonyabb sorszámú / a megadott sor első utasításával indít. Törli a változókat és a függvénydefiníciókat. |
| **LIST** | `LIST` / `LIST szegmensek` / `LIST periféria:` / `LIST periféria: szegmensek`. Szegmens: `50`, `100-200`, `-30` (elejétől 30-ig), `600-` (600-tól a végéig); vesszővel elválasztva több is: `LIST 50, 100-200`. CTRL+P felfüggeszt. [BSEG][TB] |
| **LLIST** | mint a LIST, de periféria nélkül a nyomtatóra |
| **DELETE** | `DELETE 100`, `DELETE 100-200`, `DELETE 100-200,540,600-`. CTRL+ESC megszakítja. |
| **TRACE** | `TRACE ON` / `TRACE OFF` / `TRACE periféria: ON`; a végrehajtott sorok számát írja ki (alapból a képernyőre). A hibakereséshez `STOP`/`PRINT` is ajánlott. |
| **CONTINUE** | A `STOP`-pal vagy CTRL+ESC-vel megszakított program folytatása. **Nem használható**, ha a program szintaktikai/szemantikai hiba miatt állt meg; ha megszakítás után módosították; ha `END` vagy `DELETE` állította meg. (A 2.0 bővítése: 10.4.) |
| **STOP** | Megszakítja a programot (`*** STOP at line n`), parancs módba tér; `CONTINUE`-val folytatható. |
| **END** | A program logikai vége. Ha a logikai vég a fizikai, nem kell. |
| **REM** | Megjegyzés (a program futása számára átlátszó). |
| **CLS** | Törli a képernyőt (a `SET PAPER` színére), a kurzort bal felülre viszi. **Nem vált módot** (a `GRAPHICS` igen). [BSEG][BIBL] |

### 4.2 Értékadás, adat

- **LET** `változó = kifejezés` / `tömbelem = kifejezés` / `részstring = stringkifejezés`. A `LET` szó elhagyható. Részstring-értékadás szabályai: lásd 5. fejezet.
- **DATA** `konstans[,konstans…]`; **READ** `változó[,változó…]`; **RESTORE** / `RESTORE sorszám` (az olvasási mutatót az első adatra / a megadott sorszámú DATA-ra állítja; ott DATA-nak kell lennie). A DATA-k egyetlen logikai láncot alkotnak. A string konstanst idézőjelbe kell tenni, ha vessző, felkiáltójel vagy kettőspont van benne, vagy szóközzel kezdődik. Elfogyott adatnál `*** No DATA`. **Számot be lehet olvasni stringváltozóba** (stringként viselkedik); **stringet számváltozóba nem** (hiba). [BSEG][BIBL]
- **DIM** – lásd 2.3.
- **DEF** `FNnév(paraméter) = kifejezés` – felhasználói függvény (numerikus vagy string). Az első hívás előtt definiálni kell; **nem lehet rekurzív**. A formális paraméter más célra is szabadon használható a programban. Példa: `DEF FNC(Y)=SIN(2*Y+Y/3)`, hívás `PRINT FNC(A)`. [BSEG]

### 4.3 Vezérlésátadás

- **GOTO** `sorszám`; **GOSUB** `sorszám` / **RETURN** – a beágyazás mélysége tetszőleges, rekurzió megengedett (ha van feltétel, ami leállítja); `RETURN` GOSUB nélkül: `*** No GOSUB`. A forrás szerint a GOTO lassú (az interpreter felépítése miatt), ahol lehet, szubrutint érdemes használni.
- **IF** `feltétel THEN utasítás(ok) vagy sorszám` [`: ELSE utasítás(ok) vagy sorszám`] – igaz = −1, hamis = 0; **a THEN utáni utasítás ne legyen újabb IF-THEN-ELSE**, mert beágyazva csak az első ELSE hatásos. Az `ELSE` előtt kettőspont! [BSEG]
- **ON** `kifejezés GOTO sorszám1[,sorszám2…] [:ELSE utasítás vagy sorszám]`, ill. `ON kifejezés GOSUB …`. Ha a kifejezés 0 vagy nagyobb a listaelemek számánál, az ELSE ág (ennek hiányában az ON utáni utasítás) következik. Példa: `50 ON C GOTO 60,70,80:ELSE PRINT "Hibás sorszám:":GOTO 40`.
- **FOR** `v=kezdő TO vég [STEP lépés]` / **NEXT** [`v[,v…]`]. A ciklus **legalább egyszer lefut**, a megadott értékektől függetlenül. Alap lépés +1, lehet negatív. Egy `NEXT` több egymásba ágyazott ciklust is lezárhat (`NEXT J,I`). A ciklusból vezérlésátadással ki lehet lépni; a ciklusváltozó a magban módosítható. A `NEXT` paraméter nélkül is használható. `NEXT` FOR nélkül: `*** No FOR`. [BSEG][KEZ]

### 4.4 Bevitel/kiírás

**PRINT** `[paraméterek:] [kifejezés [elválasztó [kifejezés]]…]`, ahol a paraméterek (vesszővel elválasztva) lehetnek: `periféria`, `AT sor,oszlop`, `USING formátumstring`; elválasztó: `,` `;` `TAB(pozíció)`. [BSEG]
- Kiírás a kurzor aktuális helyén. `;` – közvetlenül egymás után; `,` – a következő **8 karakteres** tabulációs mezőre; `TAB(n)` – a sorban az n. pozíció (**abszolút** pozíció, visszafelé is működik; a nyomtatóra nem hatásos; a `TAB` és `AT` pozíciói **1-gyel kezdődnek** [KEZ 6/13]). Záró `,` vagy `;` esetén a következő PRINT/INPUT ugyanott folytatja, különben új sor. Paraméter nélküli `PRINT` a következő sor elejére lép. `INPUT` utáni `PRINT` mindig új sor elején kezd. [BSEG]
- **Sorok/oszlopok:** 24 sor; oszlopok: GRAPHICS 2: 64/sor, GRAPHICS 4: 32/sor, GRAPHICS 16: 16/sor. [BSEG] Példák [BIBL]: `PRINT AT 20,5:"a"`, `PRINT AT 24,6:"…"`; GRAPHICS 4-ben az `AT 20,32` és `TAB(32)` a sor szélét jelenti (a TAB a megengedett maximum – 32 / 64 / 16 oszlop – elérésekor sortörést is okoz).
- **PRINT USING** formátumok [BSEG] (a `_` az eredeti jelölésben szóközt jelent – **értelmezés** a példákból):

| Utasítás | Kép |
|---|---|
| `PRINT USING "###.###":1` | `␣␣1.000` |
| `PRINT USING "###.###^^^^":1` | `100.000E-02` |
| `PRINT USING "$##":1` | `␣$1` |
| `PRINT USING "+## Ft":1` | `␣+1␣Ft` |
| `PRINT USING "-##":1` | `␣␣1` |
| `PRINT USING "*###.###":1` | `***1.000` |
| `PRINT USING "%###.###":1` | `0001.000` |
| `PRINT USING "N=## K=##":1,2` | `N=␣1␣K=␣2` |
| `PRINT USING "##,###,###":1E7` | `␣1,000,000` ⚠ (a forrásban a kép így szerepel) |
| `PRINT USING "<######":"BASIC"` | `BASIC␣␣` (balra igazítva) |
| `PRINT USING ">######":"BASIC"` | `␣␣BASIC` (jobbra) |
| `PRINT USING "#######":"BASIC"` | `␣BASIC␣` (középre) |

  A 2.0-tól a `PRINT USING` **kerekít**. [B20][PLUS] Számok megjelenítése pl.: `PRINT LOG(3^0.28)` → `.3076114400` (10 értékes jegy). [KEZ 3.1]
- **Fájlba írás:** `OPEN #5:OUTPUT "ADAT"` … `PRINT #5:A,B,C$` … `CLOSE #5:OUTPUT`. [BSEG]
- **LPRINT** – mint a PRINT, de periféria nélkül a nyomtatóra. `PRINT #4:…` ≡ `LPRINT …`; `PRINT …` ≡ `LPRINT #2:…`.
- **INPUT** `INPUT` / `INPUT v[,v…]` / `INPUT PROMPT stringkif: v[,v…]` / `INPUT periféria: v[,v…]`. A billentyűzetről a `RETURN` zár. Numerikusnál számjegy, `+`, `−`, tizedespont, `E`; stringnél a **32–223 kódú** karaktereket fogadja el; idézőjel csak akkor kell, ha bevezető szóköz, felkiáltójel vagy vessző van benne. **Hibás formátum nem okoz hibát**: a numerikus változó 0-t, a string `""`-t kap; ha kevesebb adat van mint változó, a maradék ugyanígy. Változó nélkül csak `RETURN`-re vár. Max. beírható string **254** karakter (1.3-tól; előtte 251). CTRL+ESC megszakítja, `CONTINUE` folytatja. Példa: `INPUT PROMPT "DATUM (EV, HONAP, NAP) :":E,H$,N` – **a PROMPT szöveg után kettőspont** áll. [BSEG][PLUS][KEZ 6/12]
- **INKEY$** (függvény): a billentyűzetről utoljára leütött, még be nem olvasott karakter, vagy `""`. Nem vár, nem jelenít meg, minden kódot elfogad. Várakozó ciklus: `40 A$=INKEY$:IF A$="" THEN 40`.
- **GET** / `GET string-változó` / `GET periféria: string-változó`: egy karaktert olvas (billentyűzet: 0…255 kódok; implicit periféria a billentyűzet; fájl végén `""`). Változó nélkül (`GET`) egy gomb megnyomására vár. [BSEG]
- **Villogó kurzor** INKEY$/GET alatt BASIC 2.0-ban: `POKE BLINK,255` (BLINK = 3762 = 0EB2H) előtte, utána `POKE BLINK,0`. [B20][PLUS] (⚠ cím: lásd 14.)

### 4.5 Grafika, szín (részletesen a 7. fejezetben)

- **GRAPHICS** `2 | 4 | 16`
- **PLOT** `x,y tollvezérlő …` [`,PAINT`] – a 2.0-tól: relatív koordináták, `RECTANGLE`, `POLYGON`, `ELLIPSE`
- **SET** `PALETTE | INK | PAPER | BORDER | STYLE | MODE | CHARACTER | RATE | DELAY …`

### 4.6 Hang

**SOUND** `[;] [PITCH kif] [,VOLUME kif] [,DURATION kif] […további hangok…]` – részletesen a 8. fejezetben.

### 4.7 Háttértár és gépi kód

- **OPEN** `OPEN fájlnév` / `OPEN i-o irány fájlnév` / `OPEN periféria: i-o irány fájlnév`, ahol az irány `INPUT` vagy `OUTPUT` (alap: olvasás); periféria csak akkor kell, ha nem az 5-ös (kazetta). Példa: `OPEN OUTPUT "ADATOK"` … `PRINT#5:I` … `CLOSE OUTPUT`; `OPEN "ADATOK"` … `INPUT#5:A` … `CLOSE`.
- **CLOSE** `CLOSE` / `CLOSE i-o irány` / `CLOSE periféria: i-o irány`. (`CLOSE` ≡ `CLOSE INPUT` a kazettán.)
- **LOAD** `LOAD` / `LOAD fájlnév` / `LOAD periféria:fájlnév` – a programnév max. **16** karakter; név nélkül az elsőként talált programot tölti. Töltés előtt a program és a szimbólumtábla törlődik. Implicit periféria: kazetta/diszk. Nemlétező periféria hibát ad és minden nyitott fájlt lezár.
- **SAVE** `SAVE fájlnév` / `SAVE periféria: fájlnév` – belső formátumban menti a programot.
- **VERIFY** `VERIFY` / `VERIFY fájlnév` / `VERIFY periféria: fájlnév` – a memóriabeli programot hasonlítja a fájlhoz; minden mentés után ajánlott.
- **Autostart:** ha mentés előtt az `AUTO` rendszerváltozót (5895, 1707H) 255-re állítjuk, a program betöltés után magától elindul. [BSEG] (Nem összetévesztendő a 2.0 `AUTO` parancsával!)
- **EXT** `EXT n[,hl[,de[,bc]]]` – lásd 12. fejezet. **LOMEM** `LOMEM kifejezés` – lásd 12. fejezet.
- **OUT** `OUT port,érték` (mindkettő 1 bájtos); **IN(port)** függvény; **POKE** `POKE cím,érték`; **PEEK(cím)**. Hibás port/érték a rendszer működését megzavarhatja (programvesztés is). A POKE tipikus felhasználása a gépi kód elhelyezése és a BASIC rendszerváltozók módosítása.
- **FREE** – a szabad RAM bájtjainak száma; **VARPTR(x)** / `VARPTR(x$)` – a változó memóriabeli címe (a típus a `TYPE` = 5896 rendszerváltozóban); a program módosítása után a változók címe megváltozhat; **VERNUM** – a BASIC azonosítószáma (a legnagyobb helyiértékű számjegy a verziószám, utána az alváltozat). [BSEG]

---

## 5. Karakterláncok

### 5.1 Szeletelés (a `LEFT$/MID$/RIGHT$` helyett) [KEZ 6/8][TB][BIBL]
| Forma | Jelentés |
|---|---|
| `A$(5:7)` | az 5.–7. karakter |
| `A$(:3)` | az elejétől a 3. karakterig |
| `A$(4:)` | a 4.-től a végéig |
| `A$(6)` | a 6. karakter, mint szelet |
| `A$(K:K+H-1)` | H hosszú szelet a K-tól |
| `A$(LEN(A$)-H+1:)` | az utolsó H karakter [BIBL] |

A string első elemének indexe **1**. A szelet értékadás bal oldalán is állhat: `A$(5:7)="CDE"` lecseréli a szeletet. A cserestring hossza lehet más is – a string ilyenkor átalakul (lásd a táblázat). [KEZ][BSEG]

**Részstring-értékadás és szeletképzés – szabályok** (`LET A$="123456"`; `m`, `n` a szelet határai) [BSEG]:

| Szelet | `PRINT A$(…)` | `LET A$(…)="78"` után A$ | `LET A$(…)=""` után A$ |
|---|---|---|---|
| (3:4) | 34 | 127856 | 1256 |
| (2:5) | 2345 | 1786 | 16 |
| (3:3) | 3 | 1278456 | 12456 |
| (3:2000) | 3456 | 1278 | 12 |
| (:3) | 123 | 78456 | 456 |
| (4:) | 456 | 12378 | 123 |
| (1) | 1 | 7823456 | 23456 |
| (6) | 6 | 1234578 | 12345 |
| (0), (−10), (10) | üres string | 78123456 / 12345678 (a 10. esetén hozzáfűz) | változatlan |

(A forrásban a táblázat néhány sora a kinyerésnél torzult; itt csak az egyértelmű sorokat közlöm. A (0)/(−10) sorokban a beszúrás a string elejére kerül; a (10) sor a string végére fűz – a források táblázata szerint.)

### 5.2 Összefűzés: `&`
`B$=A$(4:5)&A$(2)&A$(18)`; `INPUT PROMPT "Kezdő"&I$:K`. [TB][BIBL] A `+` nem string-összefűzés.

### 5.3 Stringfüggvények
`LEN(x$)` (max. 254); `ORD(x$)` – az első karakter kódja; `CHR$(n)` (0…255; a nem egész érték egész része); `STR$(x)`; `VAL(x$)`; `STRING$(n,x)` / `STRING$(n,x$)` – n (0…254) darab azonos karakter (kód vagy a string első karaktere); `INKEY$`; `HEX$`, `DEC` (2.0). Részletek a 6. fejezetben.

### 5.4 Fontos megjegyzések
- A stringváltozó hossza alapból 18 – hosszabbhoz `DIM`. Túl hosszú értékadás `Overflow`-t okoz. [KEZ 7]
- `READ A$` számot is elfogad (szövegként); `READ A` szövegre hibát ad. [BIBL]
- Szám → string → hossz: `PRINT LEN(STR$(2^16))`; `STR$` a kiírási képet adja. [TB][BSEG]
- Karakterlánc-összehasonlítás: a hosszt 1.3-tól nem veszi figyelembe; a 2.0-ban a `STRCMP` RAM-horog felülbírálhatja (lásd 10.7).

---

## 6. Függvények [BSEG]

`X` numerikus, `X$` string kifejezés.

| Függvény | Leírás |
|---|---|
| `ABS(x)` | abszolút érték |
| `ATN(x)` | arkusz tangens radiánban (−π/2…π/2); fokban: `*180/PI` |
| `CHR$(x)` | az `x` kódú karakter (0…255); 32…126: szokásos ASCII; a felhasználói grafikus karakterek megjelenítésére is jó |
| `COS(x)` | koszinusz (radián, `−1E12<x<1E12`, különben 0); fokból: `*PI/180` |
| `EXP(x)` | e^x |
| `FREE` | szabad RAM bájtjainak száma |
| `IN(x)` | a fizikai `x` port értéke |
| `INKEY$` | lásd 4.4 |
| `INT(x)` | a legnagyobb egész, ami ≤ x (`INT(9.87)`=9, `INT(−14.5)`=−15) |
| `LEN(x$)` | karakterek száma (max. 254) |
| `LOG(x)` | **természetes** logaritmus (`0<x≤0.999999999E63`) ⚠ [KEZ]: lásd 14. |
| `ORD(x$)` | az első karakter kódja (ASCII) |
| `PEEK(x)` | a memóriacella tartalma (**BASIC ROM terület címe → videó-RAM olvasás**, lásd 7.8) |
| `PI` | 3,141592654 |
| `RND` / `RND(x)` | paraméter nélkül: 0 és 1 közötti álvéletlen szám; `RND(x)`: 0 és x−1 között (≡ `INT(RND*x)`, de gyorsabb). Legkisebb nemnulla érték `1/65536*x`, legnagyobb `65535/65536*x`; csak 65535 féle érték, az ismétlődés 524287 érték után következik. |
| `SGN(x)` | −1, 0, +1 |
| `SIN(x)` | szinusz (radián) |
| `SQR(x)` | négyzetgyök (`x<0`: hiba) |
| `STR$(x)` | az `x` nyomtatási képe stringként |
| `STRING$(n,x)` | n db azonos karakter |
| `TAN(x)` | tangens (radián) |
| `USR(x[,y])` | gépi kódú szubrutin hívása (12. fejezet) |
| `VAL(x$)` | stringből szám: a bevezető szóközöket átugorja; az első nem szám-karakterig tart (`VAL("12e3")`-t a [TB] kérdezi, az eredményt nem közli); ha az első karakter nem számjegy: 0. Példák: `VAL("-13+256")`=−13; `VAL("1985 március 1")`=1985; `VAL("PI*2")`=0 |
| `VARPTR(x)` | a változó címe |
| `VERNUM` | BASIC verziószám |
| `ERRLIN`, `ERRNUM`, `HEX$(x)`, `DEC(x$)` | csak 2.0-tól (10. fejezet) |

**RANDOMIZE:** a véletlensorozat kezdőértékét véletlenszerűvé teszi; nélküle minden `RUN` ugyanazt a sorozatot adja. Pl.: `RANDOMIZE:FOR K=1 TO 10:PRINT RND(10);:NEXT`. Dobókocka: `PRINT RND(6)+1`. [BSEG][BIBL]

---

## 7. A képernyő, a grafika és a színek BASIC-ből

### 7.1 Üzemmódok [BSEG][KEZ 4]

| `GRAPHICS` | Színek | Képpont/sor | Karakter/sor | Karaktersor | Képpont függőlegesen |
|---|---|---|---|---|---|
| `2` | 2 | 512 | 64 | 24 | 240 |
| `4` (**alap**) | 4 | 256 | 32 | 24 | 240 |
| `16` | 16 (valójában 15, mert 2 fekete van) | 128 | 16 | 24 | 240 |

- Egy karakter **8 × 10** képpont. Mindhárom módban 24 sor, 240 képpontsor.
- A `GRAPHICS`: beállítja a módot, **törli a képernyőt**, a palettát a színkapcsoló állásának megfelelő alaphelyzetbe állítja. A `CLS` csak töröl, a módot megtartja. [KEZ][BIBL]
- Bekapcsoláskor és RESET-nél `GRAPHICS 4`.
- A színek csak színes TV-n/monitoron látszanak; egyébként szürke árnyalatok. A „színkapcsoló” (programból olvasható) fekete-fehér állása az alapszínt befolyásolja.

### 7.2 PLOT – logikai koordináták [BSEG][KEZ 4.3.1]

- A képernyőt **minden módban 1024 (x) × 960 (y)** logikai pontra osztja: `x` = 0…1023, `y` = 0…959. A sarkok: bal alsó (0,0), bal felső (0,959), jobb alsó (1023,0), jobb felső (1023,959). A képernyő közepe (511,479).
- A fizikai koordinátát osztással kapja: függőlegesen mindig **4**, vízszintesen **8 / 4 / 2** (16 / 4 / 2 színű mód: 128 / 256 / 512 képpont). Ezért egy koordinátapár minden módban ugyanazt a helyet jelöli. A `PLOT` a „papír” színére közömbös, nem színezi ki a környezetet.
- **BASIC 1.3-tól a koordináta-átszámítás kerekít** (előtte csonkolt): négyszínű módban `PLOT X,0`: X=0,1 → első képpont, 2…5 → második, 6…9 → harmadik stb. [PLUS 1.3/6]
- **Toll:** `PLOT x,y` kijelöl egy pontot; a koordinátapárok között `,` = toll felemelve (csak a végpontba tesz pontot / mozog), `;` = toll letéve (vonalat húz a kezdő és végpont között). A `,`/`;` az első pár **előtt** és az **utolsó után** is állhat (`PLOT ;200,700` – letett toll, vonal a megadott pontig; `PLOT 330,750;` – kijelöl és letesz; `PLOT,` – a toll felemelkedik az aktuális helyen). A párokon belül x és y közé mindig vessző kell.
- A rajzolás színe: `SET INK`; vonalminta: `SET STYLE`; keresztezés: `SET MODE`.
- Példák [BSEG][KEZ]:
```tvc-basic
PLOT,100,200;600,200;600,600;100,600;100,200,700,200;1000,200;700,500;700,200
10 GRAPHICS 4
20 SET PAPER 0 : SET BORDER 4 : SET INK 3
30 PLOT 0,120:255,120
```
(a [BSEG] sinusgörbe-példája fizikai jellegű koordinátákat használ – lásd 15.1; **⚠ a `PLOT 0,120:255,120` kettőspontos alak a forrásban szerepel, de a normál toll-szintaxis `;`; ezt szó szerint idézem, ellenőrizetlenül**).
- **PAINT:** zárt alakzat kifestése: a tollat (felemelve) az alakzat **belsejébe** kell vinni, majd `PLOT x,y,PAINT` – az aktuális **INK**színnel tölt. Példa: `SET INK 2:PLOT,710,210,PAINT`; `PLOT 200,300;700,300;200,600;200,300` majd `PLOT 250,350,PAINT`. (Mi történik, ha a toll az alakzaton kívül van, a források nem mondják meg – a [TB] csak kérdésként teszi fel.)
- **Hiba:** nem létező képpont (képernyőn kívüli koordináta) → rendszerhiba 249. Ezért érdemes ellenőrizni: `IF X>=0 AND X<=1023 AND Y>=0 AND Y<=959 THEN PLOT X,Y :ELSE PRINT "Nem mutat a képernyőre!"`. [BIBL]
- **BASIC 2.0 PLOT-bővítések:** lásd 10.5.

### 7.3 Színek, paletta [BSEG][KEZ 4.1]

**Színsorszámok és palettakódok** (a 16 színes mód `INK`/`PAPER` sorszáma és a `PALETTE`/`BORDER` kódja):

| Sorszám | Palettakód | Szín | | Sorszám | Palettakód | Szín |
|---|---|---|---|---|---|---|
| 0 | 0 | fekete | | 8 | 64 | fekete |
| 1 | 1 | sötétkék | | 9 | 65 | kék |
| 2 | 4 | sötétvörös | | 10 | 68 | vörös |
| 3 | 5 | sötétlila | | 11 | 69 | lila |
| 4 | 16 | sötétzöld | | 12 | 80 | zöld |
| 5 | 17 | sötét kékeszöld (cián) | | 13 | 81 | kékeszöld (cián) |
| 6 | 20 | sötétsárga | | 14 | 84 | sárga |
| 7 | 21 | szürke | | 15 | 85 | fehér |

**Palettakód bitjei:** bit 6 (64) = világos (1) / sötét (0) fényesség; bit 4 (16) = **zöld**; bit 2 (4) = **vörös**; bit 0 (1) = **kék**. (A 128/32/8/2 bitek nem használtak.) Tehát `kód = 64·I + 16·G + 4·R + B` (levezetés a táblából; megegyezik az [ASM] `(I<<6)|(G<<4)|(R<<2)|B` képletével). Relatív jelamplitúdók: a sötét színeknél 0,57, a világosaknál 1,0 [KEZ színtábla].

- `SET PALETTE k0,k1,k2,k3` (4 színű mód), `SET PALETTE k0,k1` (2 színű): azt adja meg, hogy a 0,1,(2,3) sorszámhoz melyik palettakód tartozzon. **16 színű módban hatástalan.** Hiányzó kódok 0 (fekete).
- `SET INK n`: az írás/rajzolás színe; `SET PAPER n`: a háttér. 16 színű módban `n` = 0…15 (a fenti sorszám). 4/2 színű módban **bármely** n megengedett, de a tényleges szín `n MOD 4` / `n MOD 2` (pl. 4 színű módban 0,4,8,12 ugyanaz). A `PAPER` után `CLS` kell, hogy az egész képernyőn érvényesüljön. A karakterek 8×10-es mezeje a PAPER színét veszi fel.
- `SET BORDER kód`: a keret színe; **mindig palettakód**, minden módban a 16 színből (pl. `SET BORDER 0` fekete, `16` sötétzöld, `68` vörös).
- **Alapértékek:** 4 színű mód: `SET PALETTE 0,80,68,65` (fekete, zöld, vörös, kék; színkapcsoló „színes” állásban) ill. `SET PALETTE 0,85,80,68` (fekete, fehér, zöld, vörös; fekete-fehér állásban). 2 színű: `SET PALETTE 0,80` / `0,85`. Hosszú gépeléshez a [KEZ] ajánlja: `SET PALETTE 0,20,4,17` (fekete, sötétsárga, sötétvörös, sötétcián).
- A `GRAPHICS` a palettát a színkapcsoló állása szerint alapra állítja.
- Példa 16 színre: `FOR I=0 TO 15 : SET INK I : PRINT "VIDEOTON" : NEXT`.
- Példa 4 színre [TB]: `GRAPHICS 4 : SET PALETTE 0,80,68,85 : SET PAPER 2 : SET INK 3 : PRINT AT 14,15,"BASIC" : PLOT 450,400;610,400` (a [TB] itt `PRINT AT 14,15,` vesszővel írja – ⚠ lásd 14.).
- Példa [BIBL]: `SET PALETTE 0,84,65,85` (fekete, sárga, kék, fehér); `SET PAPER 3`; `CLS`; ezután `SET INK 3` radíroz (a háttérszínnel rajzol).

### 7.4 STYLE – vonaltípusok [BSEG][KEZ 4.3.3]
`SET STYLE n`, n = 1…14. `STYLE 1` a folytonos vonal; a többi szám különbözőképpen szaggatott/pontozott vonalat ad (a két forrás ábrája egymástól eltér és elmosódott, ezért a pontos mintákat nem közlöm; kipróbálással derítsd ki). A PLOT-nál használatos; a 2.0 RECTANGLE/POLYGON is az aktuális stílust használja.

### 7.5 MODE – keresztezési mód [BSEG][KEZ 4.3.4]
`SET MODE n`: két különböző színű, azonos képpontba kerülő pont eredő színét a **színsorszámokkal** végzett bitenkénti logikai művelet adja:

| `n` | Művelet |
|---|---|
| 0 | felülírás (az új szín lép a régi helyére) |
| 1 | OR |
| 2 | AND (fekete=0-s háttérre 2-es módban nem lehet rajzolni) |
| 3 | XOR |

4 színű mód (0 fekete, 1 zöld, 2 vörös, 3 kék; sorszámokra számolva): OR: zöld+vörös=kék (1|2=3); AND: zöld∧kék=zöld; XOR: zöld⊕vörös=kék, zöld⊕kék=vörös, vörös⊕kék=zöld; minden szín XOR önmagával = fekete. [KEZ táblák]
XOR-rajzolás kétszer ugyanarra a helyre törli a rajzot (levezetés). A 2.0-ban a vonalrajzolás úgy változott, hogy a vonal első képpontját nem rajzolja újra – ezért a sokszögek XOR módban is helyesek. [B20]

### 7.6 Karakterek: készlet és definiálás [KEZ 4.4]
- Egyszerre 192 féle karakter: **32…127**: 96 definiált, nem változtatható; **128…159**: 32 újradefiniálható (magyar ékezetes betűk, `[ ] \` stb.; **a háromféle LOCK kurzor is ide tartozik**); **160…223**: 64 felhasználói (definiálás nélkül szóköz).
- **`SET CHARACTER kód,s1,s2,…,s10`**: egy karakter 10 sor × 8 pont; minden sor egy decimális szám (a bit 7 = bal szélső pont, 1 = látható). Példa: `SET CHARACTER 160,0,16,32,64,255,64,32,16,0,0` (balra mutató nyíl); `PRINT CHR$(160)` vagy ALT+0 jeleníti meg. A **128-as kóddal kezdeni nem célszerű** (megszűnnek az ékezetes betűk, és a LOCK kurzorok). [KEZ]
- A 2.0-ban a 80H alatti karakterek ROM-pontmátrixa 9 bájtos (a legfelső sor mindig nulla), a RAM-ban változatlanul 10 bájtos. [PLUS]
- A rendszerhibák: 248 – nem definiálható karakter.
- Példa [BSEG]: `SET CHARACTER 129,255,195,195,255,24,24,30,30,16` – `PRINT CHR$(129)`.
- A meleg RESET az átdefiniált karaktereket elveszti ([ASM] 9.4).

### 7.7 Szöveg a képernyőn
- `PRINT AT sor,oszlop: "szöveg"` (1-től számolva [KEZ 6/13]; a rossz kurzorpozíció rendszerhiba 246).
- `PRINT TAB(n)`; vessző = 8-as tabulátormező; `CHR$(25)` kiírása a képernyőn a **CTRL+Y (DL, sor kiejtése) kódja** – a [BIBL] példák ciklusban ezzel törlik a sorokat: `PRINT AT 2,0:"":FOR I=1 TO 14:PRINT CHR$(25);:NEXT` (a kódot CTRL+Y = 25 alapján értelmezem – levezetés).
- Sor törlése a bal széltől a közepéig: `PRINT AT 10,1,STRING$(16," ")` ([TB], vesszővel – ⚠ lásd 14.).
- A képernyő teljes átszínezése: `SET PAPER n : CLS`.

### 7.8 Képpontok közvetlen elérése – POKE / PEEK a videómemóriára
- A videómemória valós (CPU) címe `8000H…BFFFH` (a bal felső sarok a 8000H). **BASIC-ből ez a cím nem érhető el; a POKE/PEEK számára a „tényleges cím + 16384” használandó**: kezdőcím **49152**, az utolsó képpontok **64511**, végcím **65535**. [KEZ 4.1] A [BSEG] ugyanezt így mondja: *ha a cím a BASIC ROM területére mutat, a POKE/PEEK a videó-RAM-ot választja ki.*
- Egy TV sorhoz mindig **64 bájt** tartozik (128/256/512 képpont → 2/4/8 képpont/bájt). A sor kezdőcíme: `49152 + 64·sor` (sor = 0…239); 240 sor = 15360 bájt (a 16384 bájtból 1024 kihasználatlan). (levezetés a fentiekből)
- **Bitkiosztás** (a képpontok balról jobbra nőnek) [KEZ 4.1]:
  - **16 színű mód:** bit7 = 1. pont fényesség, bit6 = 2. pont fényesség, bit5 = 1. pont zöld, bit4 = 2. pont zöld, bit3 = 1. pont vörös, bit2 = 2. pont vörös, bit1 = 1. pont kék, bit0 = 2. pont kék.
  - **4 színű mód:** bit7…4 = az 1…4. pont palettaszámának **alsó** bitje (súly 1), bit3…0 = az 1…4. pont palettaszámának **felső** bitje (súly 2).
  - **2 színű mód:** bit7 = 1. pont … bit0 = 8. pont; 0 = 0. palettaregiszter, 1 = 1. palettaregiszter.
- A 16 színű módban három bit adja a G, R, B színt, a negyedik a fényességet; a 4/2 színű módban a pontbitek **a palettaregiszter sorszámát** adják meg (a regiszterek tartalmát a `SET PALETTE` állítja).
- Bekapcsoláskor csak a videómemória első 16 kB-ját törli/teszteli az OS; a 64k+ gép többi videólapjának tartalma kezdetben véletlen. [PLUS]
- A BASIC `PRINT`/`PLOT` a megjelenítést az operációs rendszer videó-meghajtóján keresztül végzi; közvetlen POKE-olás a videómemóriába gyors, de a szöveg-kurzor/palettakezelést nem ismeri.

---

## 8. Hang [KEZ 5][BSEG][TB 2.6]

```tvc-basic
SOUND [;] [PITCH p] [,VOLUME v] [,DURATION d] [; további hangparaméterek …]
```
- **Frekvencia:** `f = 195312,5 / (4096 − PITCH)` Hz; ebből `PITCH = 4096 − 195312,5/f`. **PITCH 0…4094** hangot ad, **4095 = nincs hang** (szünet két hang között). [KEZ][BSEG]
- **VOLUME 0…15:** 0 = csend, 15 = maximum; alap 7. [KEZ]
- **DURATION 0…255**, 20 ms-os (1/50 s) lépésekben (255 ≈ 5 s). **Alapérték: ⚠ 50 (1 s) [KEZ] vagy 100 (2 s) [BSEG][TB]** – lásd 14.; biztonságosan mindig adj meg `DURATION`-t.
- **PITCH alapérték 3349** (középső C, 261,43 Hz). [KEZ][BSEG]
- **`SOUND ;`** (pontosvessző az utasításban): az előző hang befejeződése után szólal meg az új; pontosvessző nélkül az új hang **megszakítja** a régit. Egy utasításban több hang is megadható a paraméterek ismétlésével: `SOUND PITCH 3652; PITCH 3723` (normál A, majd felső C); a hiányzó paraméter helyett az előző hang megfelelő paraméterét használja. [KEZ][BSEG] A [TB] szerint a **vessző** csak a paramétert változtatja, a **pontosvessző** új hangot kezd.
- Példák [KEZ][BSEG]:
```tvc-basic
SOUND                               ! alap hang
SOUND PITCH 3652                    ! normál A
5 SOUND                             ! hangjelzés
10 FOR P=1 TO 4000 STEP 10
20 SOUND PITCH P
30 NEXT                             ! gyors skála
100 FOR P=1 TO 4000 STEP 10
110 SOUND ; DURATION 10, PITCH P
120 NEXT                            ! lassú skála
10 FOR P=4094 TO 2500 STEP -1
20 SOUND PITCH P
30 NEXT:SOUND VOLUME 0
40 END
10 RESTORE
20 FOR I=1 TO 8:READ P
30 SOUND; PITCH P, DURATION 25
40 NEXT:END
50 DATA 3349,3431,3503,3537,3598,3652,3701,3723   ! C-dúr skála
```
- **Zenei hangok PITCH-értékei** [KEZ Hangtáblázat] (a „H” = német h = B): kis „a” (220 Hz) 3208; **középső C (261,63 Hz) 3349**; C# 3391; D 3431; D# 3468; E 3503; F 3537; F# 3568; G 3598; G# (a táblázatban „C#”-nek van nyomtatva, 415,30 Hz) 3626; A (440 Hz) 3652; A# 3677; H 3701; felső C (523,25 Hz) 3723. Magasabb hangoknál a névleges és tényleges frekvencia eltérése nő (0,1–0,9 %), ezért a magas hangok zenei célra nem ajánlottak. Dallam kottából a táblázat alapján programozható.
- A hangerő-szabályozás 4 bites D/A-konverterként is működhet (burkológörbe, tetszőleges hang), de ezt a [KEZ] szerint **csak gépi kódú programokkal** lehet kihasználni. (Port szintű leírás: [ASM] 10. fejezet.)
- A BASIC 1.2/1.3 `SOUND` utasítása elrontja az EXT5/EXT6 címeket (2.0-ban javítva). [PLUS][B20]

---

## 9. Háttértárak és fájlkezelés

- **Kazetta (5-ös periféria):** `SAVE "név"` – felvétel; `LOAD` / `LOAD "név"` – betöltés („Searching”, „Found: …”, „Reading: név”, majd „ok”); `VERIFY` – összehasonlítás. A programnév max. 16 karakter. Kézi szintállítású magnón a mentés megszakítható CTRL+ESC-pel. [KEZ 3.3–3.4][BSEG]
- Az adatfájlokat `OPEN`-nel meg kell nyitni (INPUT/OUTPUT irány), `INPUT #5:` / `GET #5:` / `PRINT #5:` használható, majd `CLOSE`. [BSEG]
- **Lemez (VT-DOS):** a `LOAD "PROBA"`, `SAVE` stb. ugyanúgy; a [KISS] szerint a TVCNET hálózaton a `\` parancs betölti a lemezkatalógust (`load"PROBA"` a lemezen megkeresi és betölti a PROBA programot). [KISS] Lemezes használat részletei: [ASM] 13. fejezet.
- **Program mentési formátum:** 16 bájtos fej + a program memóriaképe (lásd 11.7).
- **Autostart:** `AUTO` változó (5895) = 255 mentés előtt → betöltés után azonnal fut.

---

## 10. BASIC 2.0 bővítések [PLUS][B20]

A 2.0 minden 1.3-as javítást tartalmaz, kompatibilis az előzővel (minden publikált/nem publikált változó címe megmaradt; új területek a korábban nem használt memóriában). **Inkompatibilitás-forrás:** az új kulcsszavak miatt a korábban érvényes változónevek egy része nem használható (a változónév nem kezdődhet kulcsszóval).

Új parancsok: `AUTO`, `RENUMBER`, `FKEY`, `ON EXCEPTION GOTO`, `EXCEPTION`; új függvények: `ERRNUM`, `ERRLIN`, `HEX$`, `DEC`; bővített: `CONTINUE`, `PLOT` (relatív koordináták, `RECTANGLE`, `POLYGON`, `ELLIPSE`).

### 10.1 AUTO
`AUTO [STEP növekmény] [,AT kezdősorszám]` – automatikus sorszámozás (alap: mindkettő 10). A sorszám megjelenik, mögötte a kurzor; létező sornál az egész sor. Kilépés: sorszám nélküli sor, a következő sorszám >9999, CTRL+ESC, hiba. Ha a kiírt sorszámot módosítjuk, a következő az új sorszám + STEP.

### 10.2 RENUMBER
`RENUMBER [sortartomány] [,STEP növekmény] [,AT kezdősorszám]` – átszámoz (alap: STEP 10; AT = a tartomány legkisebb sorszáma). Minden változót töröl; **a sor utolsó parancsa kell legyen**. Hibák: `No memory` (soronként 4 bájt munkaterület kell; több részletben megpróbálható), `Cannot RENUMBER` (pl. az utolsó új sorszám >9999, átfedés a következő sorral, nem létező sorra ugró GOTO, vagy 251 karakternél hosszabb lenne egy sor). Nem számozható át: `AUTO`, `DELETE`, `LIST`, `LLIST`, `RENUMBER` (ezen utasítások sorszámai a programban nem frissülnek).

### 10.3 FKEY
`FKEY n,stringkifejezés` (n = 0…9) – a LOCK + számgomb a stringet a képernyőre írja. A 10 string közös tárolója **100 bájt** (stringenként +1 hosszbájt); ha nem fér el, a hozzárendelés nem változik (hiba E4H). Üres string = hatástalan (az alapállapot). Parancs lezárása: `FKEY 1,"run"&CHR$(13)`. Példa: `FKEY 0,"print"`. A tárolót a hidegindítás a HIMEM-ből foglalja le.

### 10.4 Hibakezelés: ON EXCEPTION GOTO, EXCEPTION, ERRLIN, ERRNUM, CONTINUE
- `ON EXCEPTION GOTO sorszám`: hiba esetén a megadott sorra ugrik a beépített hibakezelő helyett. A rutin futása közben a hibakezelés ideiglenesen ki van kapcsolva (újabb hiba az OS kezelésére marad; újabb `ON EXCEPTION` megadható). `sorszám` = 0: megszünteti.
- `CONTINUE [sorszám]` programban a hibarutint fejezi be: paraméter nélkül a **hibát okozó utasítást hajtja végre újra**, sorszámmal a megadott soron folytat; ekkor a hibakezelés visszaáll. A 2.0 előtt programban hatástalan volt; parancsként a hiba miatt leállt program is folytatható, de ha a programot módosítjuk (RENUMBER is), a folytatás lehetetlen.
- `EXCEPTION kód[,sorszám]`: szándékos hiba (kód 0…255); az `ERRNUM` a kód, az `ERRLIN` a megadott sorszám (vagy az EXCEPTION sora) lesz. Parancsként a beépített hibakezelőt aktiválja. Szolgálhat a hibarutin utáni folytatási hely megadására.
- `ERRLIN`, `ERRNUM`: a legutóbbi hiba sora / kódja.
- Kódok: ≥128: operációs rendszer hiba → `*** System error n`; <128: BASIC hiba (saját üzenet vagy `*** BASIC error n`); 2.0-ban a `*** BASIC corrupted` üzenet megszűnt. (A hibakódok táblázata a 13. fejezetben.)
- Példa [PLUS 6. melléklet]:
```tvc-basic
100 ON EXCEPTION GOTO 1000
…
1000 ! hibarutin
1010 IF ERRNUM=245 THEN CONTINUE     ! CTRL+ESC (STOP) esetén folytatás
1020 EXCEPTION ERRNUM,ERRLIN         ! egyébként a beépített hibaüzenet
```
(A forrásban a megjegyzések: „STOP-ra folytatja”, „hibaüzenettel leáll”.)

### 10.5 PLOT-bővítések
- **Relatív koordináták:** `+`/`−` jel a szám előtt: `PLOT +80,+0; +0,+80; -80,+0; +0,-80` kis négyzetet rajzol az aktuális pozíciótól.
- **`PLOT RECTANGLE (v,f[,d[,a[,r]]])`**: téglalap/négyzet. `v,f` oldalhosszak (a `v` vízszintes, ha a szög 0); `d` a megrajzolandó oldalak száma (alap 4); `a` a `v` oldal szöge az X tengelyhez, radiánban (alap 0); `r` függőleges nagyítás, 0 ≤ r < 2 (alap **6/5**, ennél látszik egyenlő oldalúnak a négyzet). A rajzolás az aktuális tollpozícióból indul, a toll az utolsó rajzolt ponton marad (teljes kirajzolásnál a kiindulópontba tér vissza); az aktuális mód és vonaltípus szerint; minden oldalnak rá kell férnie a képernyőre; **a toll legyen letéve** („beam on”), különben csak pozicionál. Az angol [B20] a paramétereket `(h,v,…)`-nek nevezi.
- **`PLOT POLYGON (h,n[,d[,a[,r]]])`**: szabályos sokszög. `h` oldalhossz, `n` oldalszám 0…20 (>20: hiba E3H), `d` rajzolt oldalak (alap n), `a` az első oldal szöge radiánban, `r` mint fent. Egyébként mint a RECTANGLE.
- **`PLOT ELLIPSE (v[,f[,s[,c[,a[,r]]]]])`**: ellipszis/kör. `v,f` vízszintes/függőleges féltengely (ha az elforgatás nulla; `f` nélkül = `v`, azaz kör); `s,c` az ív kezdő/végszöge radiánban a pozitív X tengelytől (alap 0 → teljes ellipszis); `a` az elforgatás; `r` mint fent. A **középpont a toll aktuális pozíciója** (nem változik); nem kell az egész ellipszisnek ráférnie a képernyőre; **a toll állapotától függetlenül mindig kirajzolódik**. Korlátozott belső pontosság: hosszú, vékony, a 0°, 45°, 90° … közelében (de nem pontosan azokon) elforgatott ellipszisek kisebbek lehetnek a vártnál, extrém esetben nem is elliptikusak.
- A 2.0 új videóhívásai (`@POLY` 0DH, `@ELLIP` 0EH) a gépi kódú oldalt érintik: [ASM] 5. fejezet.
- Példa [PLUS]: `250 PLOT ;POLYGON(F,12,8,2*PI/3)`; `410 PLOT RECTANGLE(V,F,D) :RETURN`; a `PLOT` utáni elválasztójelek (`,` `;`) kombinálhatók a RECTANGLE/POLYGON előtt és után (a források példája mind a 9 kombinációt kipróbálja).

### 10.6 HEX$ és DEC
`HEX$(x)` (0…65535): négykarakteres nagybetűs hexadecimális string (előjel nélküli 16 bit). `DEC(a$)`: a hexadecimális string decimális értéke (kis- és nagybetű egyaránt, előjel nélküli 16 bit).

### 10.7 Kapcsolódási pontok (RAM-horgok) [PLUS][B20]
A 3 bájtos ugrás helyére tett `JP` mind láncolható: **előbb mentsd el az eredeti 3 bájtot, tedd be a saját ugrásodat, és a rutinod végén az eredetit hajtsd végre.**

| Név | Cím | Szerep |
|---|---|---|
| `PRNDEF` | 0725H (1829) | nyomtató-karakterátkódolás; belépéskor C = karakter, B = FFH; visszatéréskor C kinyomtatódik, B csak ha ≠ FFH |
| `SERDEF` | 0728H (1832) | ugyanez a soros vonalra |
| `RESET` | 072BH (1835) | BASIC vagy programmodul (újra)indítása a `CENBLE` szerint (nem horog) |
| `STRCMP` | 072EH (1838) | minden karakterpár összehasonlítása után hívja a BASIC; az egyik karakter A-ban, a másik (HL)-ben, a `CP (HL)` jól állítja a jelzőket |
| `BASEXT` | 0731H (1841) | ismeretlen parancsnál hívja a BASIC – új utasítások beépítése |
| 0700H–0724H | | új BASIC-változók (hibakezelés, RENUMBER, AUTO) |
| `BLINK` | 0EB2H (3762) ⚠ | ≠0: villogó kurzor billentyűzet-bemenetnél |
| `RESTART` | 0EB3H | ≠0: normál meleg reset; 0: az OS meleg resetje után az alkalmazás hideg resetet kap |
| `MOPS_WARM` | 0EB4H | az OS reset típusa (alkalmazás hideg indításakor) |
| `CENBLE` | 0EB5H | 0: programmodul engedélyezve; ≠0: letiltva (BASIC indul) |
| `BASFLG` | 0EB6H | BASIC indítás: b0 = a „VIDEOTON” villogó képernyő kihagyása, b1 = a copyright-üzenet és a szabad bájtok kihagyása, b2 = nem hajt végre NEW-t, b3 = automatikus RUN (csak b2-vel együtt hasznos) – **az egész bájtot kell beállítani** |
| `VERSION` | 0EB7H | verziószám (felső 4 bit fő, alsó 4 bit alváltozat: 2.0 = 20H; régebbinél 0) |
| `PROGID` | 0E98H (3736) | 20 bájt, 1.3-tól; a BASIC „TV COMPUTER BASIC”-et írja bele (00H lezárás) |

- A **BASEXT**-hez: a BASIC regiszterei: `IX` = a BASIC változók kezdete, `IY` = a BASIC verem utolsó bájtja, `HL'` = a forrásprogram következő eleme, `B'` = az aktuális token; ezeket csak a BASIC-funkciók módosítsák. Ha a rutin felismerte az utasítást, `POP HL`-lel el kell távolítani a BASIC visszatérési címét, majd `RET`; `HL'`-nek az utasítás utáni `:`/`!`/sorvégre kell mutatnia, különben `Not understood`. Az `RST 8` hibát generál (a hibakód az `RST 8` utáni bájt), `RST 10H` MOPS-hibát ellenőriz, `RST 18H` + bájtlista BASIC-függvényeket hajt végre (kifejezés-kiértékelés, lebegőpontos műveletek stb.). A teljes lista [B20] Appendix C. A 2.0 új tokenjei: `CFH` AUTO, `CEH` FKEY, `CDH` RENUMBER, `CCH` EXCEPTION, `ADH` ELLIPSE, `ACH` RECTANGLE, `ABH` POLYGON.
- **BASIC program ROM-ban** (programmodulban vagy bővítőkártyán): a `SAVE` formátumú program a **16 bájtos fej nélkül** `19EFH`-ra másolható és `BASFLG`=0CH-val (b2+b3) automatikusan indul. (A lemezes `.CAS` fájl további 128 bájtos fejét is el kell hagyni.) Teljes assembly példa [PLUS 4–5. példaprogram].
- Reset-logika: `CENBLE`/`RESTART`/`MOPS_WARM`/`RESET`/`WARM_FLAG`: részletesen [B20 2/10] – programmodulból a BASIC elindítható, BASIC-ből a modul, anélkül hogy a teljes hideg reset megtörténne.
- 2.0 egyéb javítások: a `PRINT USING` kerekít; a `SOUND` nem rontja az EXT5/EXT6-ot; a vonal első képpontját nem rajzolja újra (XOR); a `BEAM ON` nem rajzolja újra a pontot, ha a sugár már be van kapcsolva; a blokkos I/O a HIMEM túllépését nem ellenőrzi (U3 lap, a 48 kB fölötti terület továbbra sem használható átviteli pufferre – lemezes kivétellel); soros vonal: a CTRL+ESC soros bemenet közben az RTS jelet inaktívvá teszi. [PLUS][B20]

---

## 11. Memória, rendszerváltozók, adatábrázolás

### 11.1 Memóriatérkép BASIC alatt [BSEG]
- A 0. lap mindig RAM; a 32k-s és nagyobb gépen az 1., a 48k-s és nagyobb gépen a 2. lap is RAM; **a BASIC és az OS ROM mindig a 3. lapon**; ezért a 64k-s gépen a BASIC a legfelső 16 kB RAM-ot nem tudja kihasználni.
- **Elrendezés (alulról):** rendszerváltozók → BASIC változók (**`IX`** itt kezdődik) → `TEXT`/`VLOMEM` (a program kezdete, alap `19EFH`) → program → szimbólumtábla (`CHAIN` az utolsó elemre mutat) → `TOP` → szabad terület → BASIC munkaterület (stack a FOR/NEXT és GOSUB számára; **`IY`** a tetejére mutat) → `HIMEM` → (3. lap ROM, a BASIC interpreter).
- A BASIC verem a RAM legnagyobb címétől lefelé nő. Az `IX` mindig a BASIC változók kezdőcíme, az `IY` a BASIC verem teteje.

### 11.2 BASIC változók és munkaterületek [BSEG]

| Név | Cím (dec / hex) | Hossz | Funkció |
|---|---|---|---|
| `AUTO` | 5895 / 1707H | 1 | autostart betöltés után, ha mentéskor 255 |
| `TYPE` | 5896 / 1708H | 1 | a szimbólumtábla aktuális elemének típusa (VARPTR-hez) |
| `START` | 5900 / 170CH | 2 | az aktuális BASIC sor kezdőcíme |
| `VLOMEM` | 5920 / 1720H | 2 | a BASIC terület (program) kezdete |
| `TEXT` | 5922 / 1722H | 2 | a BASIC program kezdőcíme |
| `CHAIN` | 5924 / 1724H | 2 | a szimbólumtábla utolsó elemének címe |
| `TOP` | 5926 / 1726H | 2 | a szimbólumtábla következő szabad bájtja |
| `COMMAND` | 5938 / 1732H | 255 | az aktuális utasítássor puffere |
| `BUFFER` | 6193 / 1831H | 255 | billentyűzet-input puffer |
| `X`, `Y` | 6592 / 19C0H, 6599 / 19C7H | 7+7 | lebegőpontos aritmetikai regiszterek |
| `FILENAME` | 6606 / 19CEH | 17 | fájlnév-puffer (1. bájt a hossz) |
| `PROGRAM` | 6639 / 19EFH | – | a BASIC program előre definiált kezdete |
| `USRTAB` | 33 / 21H | 7×2 | az EXT 0…6 gépi rutinok címei |
| `STOPFL` | 2838 / 0B16H | 1 | FFH = CTRL+ESC lett megnyomva |
| `HIMEM` | 2841 / 0B19H | 2 | a legmagasabb RAM-cím |
| `P3RAM` | 2843 / 0B1BH | 1 | 0 = a 3. RAM-lap jó; FFH = hibás |
| `INTINC` | 2845 / 0B1DH | 2 | számláló: 20 ms-onként nő eggyel |
| `COLD FLAG` | 2850 / 0B22H | 1 | 0 = WARM RESET engedélyezése, FFH = tiltása |
| `MODE` | 2891 / 0B4BH | 1 | grafikus pont felülírási módja |
| `STYLE` | 2892 / 0B4CH | 1 | vonaltípus |
| `INK` | 2893 / 0B4DH | 1 | tintaszín |
| `PAPER` | 2894 / 0B4EH | 1 | papírszín |
| `BORDER` | 2895 / 0B4FH | 1 | keretszín |
| `VFLAG` | 2896 / 0B50H | 1 | karakter-felülírási flag |
| `PICTURE` | 2897 / 0B51H | 10 | a billentyűzet-mátrix utolsó állapota |
| `DELAYKEY` | 2917 / 0B65H | 1 | autorepeat késleltetés |
| `LOCK KEY` | 2918 / 0B66H | 1 | CTRL/SHIFT/ALT állapot (b1 CAPS LOCK, b2 SHIFT LOCK, b8 ALT LOCK – a forrás jelölése) |
| `RATE KEY` | 2919 / 0B67H | 1 | autorepeat időzítés |
| `HOLD DIS` | 2920 / 0B68H | 1 | 0: HOLD (CTRL+P) engedélyezve; FFH: tiltva |
| `EOF` | 2926 / 0B6EH | 1 | ≠0: fájl vége |

(A COLD FLAG a forrásban „0B22H”; az [ASM] a WARM_FLAG-ot 0B21H-n adja, a 2.0 horgok példája 0B21H-t használ – ⚠ lásd 14.)

### 11.3 A program tárolása [BSEG]
Sorfelépítés (a programterület `TEXT` címén kezdődik, növekvő sorszám szerint):

```
1 bájt  a következő sor távolsága (a sor hossza + 1)
2 bájt  a sorszám binárisan
n bájt  a sor tömörített alakban, 0 < n ≤ 250
1 bájt  FFH sorvég
```
A program végét 00H jelzi, utána a szimbólumtábla kezdődik. A kulcsszavak helyett 1 bájtos jelek állnak (a felső bit 1). A **`DATA`-adatok, a stringkonstansok és a megjegyzések nincsenek tömörítve** (normál ASCII). A 128–159 kódú karakterek a változónevekben 128-cal kisebb (0–31) kóddá tömörülnek. A 143–147 kódú tokenek programsorban nem fordulnak elő (belső hibakezelő használja). [PLUS]

### 11.4 Token-táblázat [PLUS 1. függelék]
A teljes táblázat (kód: kulcsszó): 8FH Cannot, 90H No, 91H Bad, 92H rgument, 93H missing (143–147: belső), 95H `)`, 96H `(`, 97H `&`, 98H `+`, 99H `<`, 9AH `=`, 9BH `<=`, 9CH `>`, 9DH `<>`, 9EH `>`, 9FH `^`, A0H `;`, A1H `/`, A2H `-`, A3H `<`, A4H `'`, A5H `>`, A6H `>`, A7H `#`, A8H `*`, **ABH POLYGON, ACH RECTANGLE, ADH ELLIPSE** (2.0), AEH BORDER, AFH USING, B0H AT, B1H ATN, B2H XOR, B3H VOLUME, B4H TO, B5H THEN, B6H TAB, B7H STYLE, B8H STEP, B9H RATE, BAH PROMPT, BBH PITCH, BCH PAPER, BDH PALETTE, BEH PAINT, BFH OR, C0H ORD, C1H OFF, C2H NOT, C3H MODE, C4H INK, C5H INKEY$, C6H DURATION, C7H DELAY, C8H CHARACTER, C9H AND, **CCH EXCEPTION, CDH RENUMBER, CEH FKEY, CFH AUTO** (2.0), D0H LPRINT, D1H EXT, D2H VERIFY, D3H TRACE, D4H STOP, D5H SOUND, D6H SET, D7H SAVE, D8H RUN, D9H RETURN, DAH RESTORE, DBH READ, DCH RANDOMIZE, DDH PRINT, DEH POKE, DFH PLOT, E0H OUT, E1H OUTPUT, E2H OPEN, E3H ON, E4H OK, E5H NEXT, E6H NEW, E7H LOMEM, E8H LOAD, E9H LLIST, EAH LIST, EBH LET, ECH INPUT, EDH IF, EEH GRAPHICS, EFH GOTO, F0H GOSUB, F1H GET, F2H FOR, F3H END, F4H ELSE, F5H DIM, F6H DELETE, F7H DEF, F8H CONTINUE, F9H CLS, FAH CLOSE, FBH DATA, FCH REM, FDH `:`, FEH `!`, FFH sorvég. (A táblázat a források tördelésében néhány helyen szerkezeti zajt tartalmaz – pl. a 9AH–A6H sorok ismétlődő relációs jelei –, ezért a **biztosan használható** kódok: PRINT DDH, PLOT DFH, GRAPHICS EEH, GOTO EFH, GOSUB F0H, REM FCH, `:` FDH, `!` FEH, sorvég FFH.) A függvénynevek (SIN, COS, LEN, …) a szimbólumtáblában, mint beépített függvények vannak nyilvántartva, nem tokenként.

### 11.5 A szimbólumtábla [BSEG]
Azonosítók láncolt listája; a `CHAIN` az utolsó bejegyzésre mutat; a keresés a CHAIN-től indul, ezért a felhasználói szimbólum **felülírhatja a beépített azonosítókat**. Bejegyzés: 2 bájt – az előző bejegyzés címe; 1 bájt – a név hossza; n bájt – név; 1 bájt – típusbájt; d bájt – adat. Típusbájt: b0 = tömb; b1 = numerikus (1) / string (0); b2 = DEF-azonosító; b3 = beépített függvény. **Numerikus érték:** 6 adatbájt tömörített BCD, az első bájt a két legkisebb helyiértékű számjegypár, a hatodik a 64-gyel eltolt kitevő, a kitevő felső bitje az előjel; mindig normalizált. **String:** 1. bájt = max. hossz (alap 18), 2. bájt = aktuális hossz, majd a karakterek. **Tömb:** 1. bájt a dimenziószám, utána dimenziónként 2 bájt maximális index, majd az elemek. **DEF függvény:** az első két bájt a DEF sor kezdetére, a következő kettő a függvénynév utáni első karakterre mutat. A függvény-paraméter csak ideiglenesen lokális bejegyzés (a CHAIN elmentésével).

### 11.6 A BASIC verem [BSEG]
A kifejezés-kiértékelés, a FOR/NEXT és a GOSUB a HIMEM-től lefelé növekvő munkaterületet használja; minden elem előtt egy típusbájt: 0 = munkaterület vége; 1 = string (utána hossz + karakterek); 6 = GOSUB-cím (2 bájt a GOSUB utáni utasítás, 2 bájt a GOSUB-os sor kezdete, 1 bájt: ON GOSUB-nál volt-e ELSE); 9 = szám (8 bájt: 2 többletjegy + 6 bájt + 2 túlcsorduló jegy); 43 = FOR-adatok (TO érték 9 bájt, 2×9 bájt a NEXT-nek, STEP 9 bájt, a ciklusváltozó címe, a FOR sor kezdete, a FOR utáni utasítás címe).

### 11.7 Mentett fájl [BSEG]
`SAVE` a program memóriaképét a záró 0 bájttal együtt írja, **16 bájtos fejjel:** 1 bájt 0; 1 bájt típus (programfájl: 1; ASCII fájl: 0); 2 bájt méret (a záró 0-val együtt); 1 bájt auto-run (≠0 → betöltés után azonnal fut); 10 bájt 0; 1 bájt változatszám (0).

---

## 12. BASIC és gépi kód

### 12.1 USR és EXT [BSEG][B20][PLUS]
- **`USR(cím[,érték])`**: a rutin `RET`-tel végződik; az `érték` híváskor a **HL**-be kerül; a függvény értéke a rutin végén a **HL** (előjeles egészként). Szabadon használható: `HL, BC, DE, AF, DE', AF', C'`. A BASIC állapota: `IX` – a BASIC változók kezdete, `IY` – a BASIC verem utolsó bájtja, `HL'` – a forrás következő eleme (és `B'` – az aktuális token): ezeket **változatlanul kell visszaadni**.
- **`EXT n,hl,de,bc`** (n = 0…6): az `USRTAB` (33 = 21H, 2 bájtonként) n-edik címét hívja; a további 3 kifejezés a **HL, DE, BC** regiszterekbe kerül; **érték nem adható vissza**; ha a tábla 0-t tartalmaz, az `EXT` üres utasítás. Az EXT0 címe: `POKE 33,alsó : POKE 34,felső`. [OS 4.2.1] EXT3/EXT4 ütközhet a debuggerrel (RST 28H); a VT-DOS 1.0 az EXT6-ot, a 1.1 az EXT4-et használja ([B20]). [ASM] 9.3.
- A gépi kódú rutint szokásosan `DATA` + `READ` + `POKE` ciklussal helyezik a memóriába; **a rutin legyen a `LOMEM`-mel felszabadított területen**.
- A szubrutin BASIC **beépített függvényként** is megvalósítható: a `LOMEM`-mel védett területre egy beépített-függvény típusú szimbólumtábla-elemet POKE-olunk (és a `CHAIN`-t módosítjuk), utána a gépi kódú rutin; a választ a BASIC stackben adja vissza az IY megfelelő állításával.
- `PEEK`/`POKE` a BASIC ROM-címtartományban a videó-RAM-ot választja (lásd 7.8).

### 12.2 LOMEM és VLOMEM [BSEG][OS]
- `LOMEM kifejezés` a BASIC program kezdőcímét a megadott címre helyezi; az így felszabaduló terület (a régi kezdőcím és az új között) gépi kódú rutinokra használható. **Minden változó törlődik**, ezért csak a program elején használd. **Hiba**, ha a cím a standard kezdőértéknél (VLOMEM) kisebb, vagy 32767-nél nagyobb.
- **`NEW` és `LOAD` a LOMEM-et a standard értékre állítják vissza** – a rutinok elvesznek.
- A standard érték a `VLOMEM` (5920 = 1720H) rendszerváltozóban van; ha ezt POKE-oljuk, NEW/LOAD után is ott kezdődik a BASIC-program, így a gépi kód védett marad, és több program használhat egy már a memóriában lévő rutint. Ha már nincs rá szükség, **vissza kell állítani** az eredeti értékre.
- Példa [OS 4.2.1]: `10 LOMEM 6674 : POKE 5920,18 : POKE 5921,26` (VLOMEM = 1A12H = 6674).
- **Önindító BASIC+gépi kód fájl** (a gépi kód a BASIC programmal egy fájlban, `ORG 6639`, `10 PRINT USR(7000)` sorral): [ASM] 9.2. A `10 PRINT USR(7000)` sor tokenekkel: `0F 0A 00 DD ' USR' 96 '7000' 95 FF`.
- **Gépi kódú játékok betöltése előtt kettős RESET ajánlott** (hideg reset: a VLOMEM alaphelyzetbe áll). [ASM 9.3]

### 12.3 OUT/IN, a videó- és hangportok
- `OUT port,érték` és `IN(port)` közvetlenül az I/O portokat éri el (pl. a keret, paletta, hang); **a ROM megszakításkezelője a keretszín-portot (00H) minden megszakításnál a `BORDER` változóból (0B4FH) írja újra**, ezért a keretet BASIC-ből a `SET BORDER`-rel vagy a `BORDER`-változó POKE-olásával érdemes állítani (nem OUT-tal). [ASM 4]
- A portok teljes leírása (02H lapozás, 03H/05H/06H másolatok, 60H–63H paletta, 70H/71H CRTC, 04H–06H hang, 58H billentyűsor): [ASM] 2, 4, 6, 8, 10. fejezet. Ha OUT-tal hangot vagy módot állítasz, **a 0B11H–0B13H másolatokat is frissíteni kell** ([ASM] 4.4).
- Billentyűzet BASIC-ből: `INKEY$` / `GET`; a `PICTURE` változó (2897–2906) a mátrixot adja (lásd [ASM] 6).
- **Idő:** az `INTINC` (2845/2846) 20 ms-onként nő; `PEEK(2845)+256*PEEK(2846)`. (A forrás a számlálót felsorolja, a BASIC-es használatra külön példát nem ad – levezetés.)

---

## 13. Hibaüzenetek és hibakódok

### 13.1 BASIC hibák (kód: üzenet) [KEZ 7][PLUS 2. függelék][ROM-K][B20 App. A]

| Kód | Üzenet | Jelentés |
|---|---|---|
| 1 | `Not understood` | szintaktikai hiba (hiányzó zárójel, nemlétező utasítás, rossz elválasztó…) |
| 2 | `Line missing` | nemlétező sorszámra hivatkozás (GOTO …) |
| 3 | `Argument missing` | hiányzó paraméter |
| 4 | `Bad argument` | rossz paraméter (túl nagy/kicsi/negatív érték) |
| 5 | `Bad subscript` | az index nagyobb a DIM-nél megadottnál |
| 6 | `No memory` | nincs elég memória |
| 7 | `No DATA` | a DATA lista elfogyott |
| 8 | `No FOR` | NEXT FOR nélkül |
| 9 | `No GOSUB` | RETURN GOSUB nélkül |
| 10 (0AH) | `Cannot CONTINUE` | a CONTINUE nem hajtható végre |
| 11 (0BH) | `Cannot divide by 0` | nullával osztás vagy tiltott függvényargumentum |
| 12 (0CH) | `Cannot READ` | rossz típusú adat |
| 13 (0DH) | `Overflow` | számtartomány-túllépés; string hosszabb a megengedettnél (alap 18) |
| 14 (0EH) | `Type mismatch` | string/szám összecserélése |
| 15 (0FH) | `Variable declared twice` | kétszer deklarált változó (DEF/DIM) |
| 16 (10H) | `Bad file` | kazetta/diszk hiba, nem megengedett fájlformátum |
| 17 (11H) | `Cannot RENUMBER` | (2.0) az átszámozás nem lehetséges |
| 18…127 | `BASIC error n` | felhasználó által használható kódok a definiált hibarutinoknak |
| 128…191 (80H…BFH) | `System error n` | a VT-DOS számára fenntartott |
| 192…226 | – | jelenleg nem használt |
| 227 (E3H) | `.POLY` | (2.0) túl sok oldal a sokszögnél (max. 20) |
| 228 (E4H) | `.FKEY` | (2.0) érvénytelen funkciógomb, vagy nincs elég hely a 100 bájtban |

Egyéb üzenetek: `*** STOP at line n` (STOP / CTRL+ESC); `Device not present error`; `Drive not ready` (lemezes rendszeren) [KISS]; az elírt üzenetet („Owerflow”) a [KISS] használja.

### 13.2 Operációs rendszer hibakódok (a `*** System error n` n értéke) [KEZ 7]
| Kód | Jelentés |
|---|---|
| 255 | nemlétező hívási kód |
| 254 | I/O hozzárendelési hiba |
| 253 | rossz bővítőkártya |
| 252, 250 | hibás paraméter blokkosított I/O-nál |
| 251 | nemlétező RAM |
| 249 | nemlétező képpontpozíció (PLOT) |
| 248 | nem definiálható karakter (SET CHARACTER) |
| 247 | nemlétező színmód |
| 246 | rossz kurzorpozíció (PRINT AT) |
| 245 | CTRL+ESC (STOP) lett megnyomva |
| 244 | soros vonal: paritáshiba |
| 243 | soros vonal: keret (STOP) hiba |
| 242 | soros vonal: túlfutás |
| 241 | hiba a CREATE alatt (üres kazetta) |
| 240 | hiba az OPEN alatt |
| 239 | hibás fájlnév |
| 238 | a csatorna nincs megnyitva |
| 237 | túl sok adat |
| 236 | fájl vége (EOF) |
| 235 | túl sok csatorna OPEN/CREATE-nél |
| 234 | CRC-hiba olvasáskor |
| 233 | nincs nyitott fájl |
| 232 | ellenőrzési hiba |
| 231 | belső hiba |
| 230 | a védelem megsértése |
| 229 | hibás blokkszám |

(A 2.0-tól az `ON EXCEPTION GOTO` hibarutinban az `ERRNUM` értéke ezeket a kódokat adja; pl. a CTRL+ESC kódja 245.) Hibás sor után a BASIC kiírja a hibás sort, hogy javítani lehessen.

---

## 14. Forrásellentmondások és pontatlanságok

| # | Téma | Állítások | Mit javaslok |
|---|---|---|---|
| 1 | **`SOUND` DURATION alapértéke** | [KEZ]: 50 = 1 s; [BSEG] és [TB]: 100 = 2 s (a [TB] példája a szövegében 1 s-nak írja az alap-C-t, majd 2 s-os alaphelyzetet állapít meg). | Mindig add meg a `DURATION`-t. |
| 2 | **`LOG`** | [KEZ] szövege „10-es alapú” logaritmus; [BSEG] a természetes logaritmus; a [KEZ] saját példája: `PRINT LOG(3^0.28)` → `.3076114400` – ez (levezetés) = 0,28·ln 3, tehát természetes logaritmus. | `LOG` = **ln**; tízes alapú: `LOG(x)/LOG(10)` (a [BSEG] függelékének `TIZLOG`). |
| 3 | **`BLINK` / `CENBLE` / `RESTART` / `BASFLG` / `VERSION` címe** | [PLUS] (magyar): 0EB2H…0EB7H; [B20] (angol): „E3BH…E40H” (és „E35H–E3AH”, „E41H–E47H”) – feltehetően a kezdő 0 elhagyása (0E3BH), de a két számsor nem egyezik. A [PLUS] példaprogramjai `BASFLG EQU 0EB6H`-t használnak és a [PLUS] hat. példája `BLINK=3762`. | **0EB2H…0EB7H** (a magyar leírás + példakódok); az angol címek ellenőrizetlenek. |
| 4 | **`PRINT AT`/`TAB` pozíciók kezdete** | [KEZ 6/13]: „1-gyel kezdődnek”; a [BIBL] példái használnak `AT 1,1`, `AT 2,0`, `AT 9,0` alakot is; a [KEZ] példa a 15-ször ismételt `PRINT AT I,I:` 1…15-re. | Az 1-es kezdet a dokumentált szabály; a 0 oszlop használata ellenőrizetlen. |
| 5 | **`PRINT AT`/`USING` utáni elválasztó** | [KEZ 6/12] és a [BSEG]: **kettőspont** (`PRINT AT 2,3:"…"`); a [TB] és a [BIBL] néhány helyen vesszőt ír (`PRINT AT 14,15,"BASIC"`, `PRINT AT 10,1,STRING$(…)`). | A kettőspontot használd (a hivatalos szabály). |
| 6 | **`PLOT` toll-szintaxis a [BSEG] sinusgörbe példájában** | `PLOT 0,120:255,120` (kettőspont) a forrásban; a nyelvtan szerint `;` kellene. | Használj `;`-t a vonalhoz. |
| 7 | **A videómemória mérete a [KEZ] szövegében** | „A videomemória 16 bájt méretű” (nyilvánvaló kihagyás: 16 kB). | 16 kB (16384 bájt). |
| 8 | **COLD FLAG / WARM_FLAG címe** | [BSEG] táblázata: `COLD FLAG` 0B22H; az [ASM] és a 2.0 példakód: `WARM_FLAG` 0B21H. | Kerüld a közvetlen használatát; a kód példájában 0B21H szerepel. |
| 9 | **Sorhossz** | [BSEG]: legfeljebb 250 karakter; a RENUMBER-leírás: „251 karakter”; a [B20]: „251 characters”. | Tartsd 250 alatt. |

---

## 15. Mellékletek

### 15.1 Példaprogramok a forrásokból (a jelzett eltérésekkel)

**Szinusz-görbe** [BSEG PLOT]:
```tvc-basic
1 REM sinusgörbe rajzolása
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
(levezetés: a program 0…255 / 0…239 nagyságrendű koordinátákkal számol, nem a 1024×960-as logikai rendszerrel – használat előtt a 30–40. sor `:` elválasztóját `;`-ra, a koordinátákat pedig a logikai rendszerre kell átszámolni; lásd 14/6.)

**Számok rendezése (buborékos)** [BSEG]:
```tvc-basic
 10 CLS
 20 PRINT"Gépeljen be számokat,"
 30 PRINT"a program növekvő sorrendbe"
 40 PRINT"rendezi azokat"
 50 INPUT PROMPT"Hány számot kíván rendezni?";S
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
180 CLS:PRINT"A rendezett számok:"
190 FOR N=0 TO S-1
200 PRINT USING "##. ";N+1;
210 PRINT SZAM(N)
220 NEXT N
230 END
```
(A forrásban a 140. sor tördelése miatt a `THEN` utáni sorszám elveszett; a 170 az értelemszerű cél – **levezetés**. A forrásban `INPUT PROMPT"…";S`: ⚠ a PROMPT után kettőspontnak kellene állnia – lásd 14/5.)

**Decimális → hexadecimális** [BSEG] (kivonat; `DIM H(4)` és `H$(A)` részstring-értékadással):
```tvc-basic
 10 GRAPHICS 4:DIM H(4)
 20 SET PALETTE 81,68,64,1
 30 SET BORDER 1:SET PAPER 13
 40 SET INK 8:CLS
 50 PRINT"Decimális szám :"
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
200 PRINT"Hexadecimális szám:"
210 SET INK 10
220 PRINT H$
230 SET INK 8:GOTO 50
```
(2.0-tól ezt a feladatot a `HEX$(D)` egyetlen hívással megoldja.)

**Master-mind** [BSEG]: `SET CHARACTER 129,0,24,60,60,60,60,60,24,0` (jelölő karakter; a forrásban csak 9 sorérték látszik a kód után, a 10. hiányzik – kinyerési hiba vagy elírás), `GRAPHICS 16`, `SET BORDER 84`, `SET PAPER 4`, `SET INK 10`, `RANDOMIZE`, `READ` a színtömbhöz (`DATA 0,9,10,11,12,13,14`), `INKEY$`-es színbeolvasás szubrutinban (1000–1130. sor); a teljes lista a [BSEG] 71–72. oldalán.

**Dobókocka / RND** [BSEG][BIBL]: `100 PRINT RND(10)` (0…9), `120 PRINT RND(6)+1`.

**BASIC 2.0 hibarutin + PLOT RECTANGLE/POLYGON** [PLUS 6. példa]: lásd 10.4–10.5.

### 15.2 Billentyű-/vezérlőkódok BASIC-hez
`CHR$(13)` = RETURN (FKEY-ben); `CHR$(25)` = CTRL+Y (sor kiejtése); billentyű→kód táblázat: [ASM] 15.A. `INKEY$`/`GET` botkormánykódok: elülső (jobb) csatlakozó UP 05H, DOWN 18H, RIGHT 04H, LEFT 13H, FIRE 06H, ACC 01H ([ASM] 15.A).

### 15.3 Gyorskártya (a leggyakoribb parancsok)

| Mit | Hogyan |
|---|---|
| mód 2/4/16 szín | `GRAPHICS 2` / `4` / `16` (töröl) |
| törlés | `CLS` |
| háttérszín | `SET PAPER n : CLS` |
| rajzszín | `SET INK n` |
| paletta | `SET PALETTE k0,k1[,k2,k3]` (palettakód = 64·I+16·G+4·R+B) |
| keret | `SET BORDER kód` |
| pont/vonal | `PLOT x,y` / `PLOT x1,y1;x2,y2` (x 0…1023, y 0…959, origó bal alul) |
| kifestés | `PLOT x,y,PAINT` |
| szöveg pozícióra | `PRINT AT sor,oszlop:"…"` |
| karakter definiálás | `SET CHARACTER kód,s1…s10` |
| hang | `SOUND PITCH p,VOLUME v,DURATION d`; `PITCH=4096−195312,5/f` |
| videómemória | `POKE 49152+64*sor+bájt, érték` (BASIC cím = valós cím + 16384) |
| gépi kód | `USR(cím,érték)` / `EXT n,hl,de,bc` / `LOMEM` |
| hiba | `ON EXCEPTION GOTO sor`; `ERRNUM`, `ERRLIN` (2.0) |

### 15.4 A BASIC kulcsszavak teljes jegyzéke [KEZ 6/15–16]
Parancsok/utasítások: `CLOSE, CLS, CONTINUE, DATA, DEF, DELETE, DIM, ELSE, END, EXT, FOR, GET, GOSUB, GOTO, GRAPHICS, IF, INPUT (PROMPT), LET, LIST, LLIST, LOAD, LOMEM, LPRINT, NEW, NEXT, ON, OPEN, OUT, PLOT (PAINT), PRINT (AT, TAB, USING), RANDOMIZE, READ, REM, RESTORE, RETURN, RUN, SAVE, SET (CHARACTER, DELAY, INK, MODE, PAPER, PALETTE, RATE, STYLE, BORDER), SOUND (PITCH, DURATION, VOLUME), STOP, THEN, TRACE, VERIFY` (+ 2.0: `AUTO, RENUMBER, FKEY, ON EXCEPTION GOTO, EXCEPTION`, `PLOT RECTANGLE/POLYGON/ELLIPSE`).
Függvények: `ABS, ATN, CHR$, COS, EXP, FREE, IN, INKEY$, INT, LEN, LOG, ORD, PEEK, PI, RND, SGN, SIN, SQR, STR$, STRING$, TAN, USR, VAL, VARPTR, VERNUM` (+ 2.0: `ERRNUM, ERRLIN, HEX$, DEC`).

### 15.5 Hiányzó matematikai függvények pótlása [BSEG függelék]
`SEC(X)=1/COS(X)`; `CSC(X)=1/SIN(X)`; `COT(X)=1/TAN(X)`; `ARCSIN(X)=ATN(X/SQR(-X*X+1))`; `ARCCOS(X)=ABS(ATN(X/SQR(-X*X+1))-1.5708)` (ez a forrás szerinti alak); `SINH(X)=(EXP(X)-EXP(-X))/2`; `COSH(X)=(EXP(X)+EXP(-X))/2`; `TANH(X)=(EXP(-X)/(EXP(X)-EXP(-X)))*(-2)+1`; `COTH(X)=EXP(-X)/(EXP(X)-EXP(-X))*2+1`; `ARSINH(X)=LOG(X+SQR(X*X+1))`; `ARCOSH(X)=LOG(X+SQR(X*X-1))`; `ARTANH(X)=LOG((1+X)/(1-X))/2`; `ARCOTH(X)=LOG((X+1)/(X-1))/2`; `TIZLOG(X)=LOG(X)/LOG(10)`. (Ezeket `DEF FN…`-nel lehet megvalósítani.)

### 15.6 Programozási tanácsok a forrásokból
- A sorokat 10-esével számozd; a `GOTO`-t kerüld, szubrutint használj [BSEG].
- Az `ELSE` elé kettőspont; `IF` ágban ne legyen újabb `IF-THEN-ELSE` [BSEG].
- Hosszú string: `DIM`; stringszelet: `A$(m:n)`; fűzés: `&`.
- Hibakereséshez: `TRACE ON`, `STOP`, `PRINT`, `CONTINUE`.
- Minden `SAVE` után `VERIFY`.
- A változónevek legyenek hosszúak és ritkák (2.0-ás új kulcsszavak ütközése).
- Gépi kódú rutinhoz: `LOMEM` + `POKE`-olt kód; a `VLOMEM`-et vissza kell állítani; játékok előtt kettős RESET.

---

## 16. Mit NEM dokumentálnak a források (ezért ne feltételezz)

- A `STYLE 1…14` vonalminták pontos bitmintái (az ábrák a forrásokban elmosódottak).
- A `!` megjegyzés pontos szintaktikája és a `PAINT` viselkedése, ha a toll az alakzaton kívül van.
- A `VERNUM` konkrét visszaadott értékei az egyes BASIC-verziókra (a „2.1/2.2” változatok BASIC-szintű különbségei nincsenek leírva a BASIC-forrásokban).
- A BASIC utasítások végrehajtási sebessége (a források csak annyit mondanak, hogy a `GOTO` lassú, és az `RND(x)` gyorsabb az `INT(RND*x)`-nél).
- A `VAL` viselkedése `E` kitevővel; a `PRINT USING` összes formázóját a források példákkal, nem teljes nyelvtannal adják meg.
- Sprite/kép-mozgatás: a TVC BASIC-ben **nincs** külön parancs; gépi kóddal, vagy `POKE`-kal a videómemóriába ([ASM] 11. fejezet).
- A hang időzítése BASIC alatt a `SOUND`-on túl (hang-megszakítás, digitális hang) – csak gépi kóddal ([ASM] 10).
- Játék-/vezérlő-olvasás BASIC-ből: a forrásokban nincs külön `STICK`-szerű utasítás; a botkormány a billentyűzet-karakterkódokon és a `PICTURE` mátrixon (és `INKEY$`/`GET`-en) keresztül érhető el.
