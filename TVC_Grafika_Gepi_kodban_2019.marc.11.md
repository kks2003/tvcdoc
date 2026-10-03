<!-- TVC PDF -> Markdown | Forras: TVC_Grafika_Gepi_kodban_2019.marc.11.pdf | Oldalak: 1-42 -->
<!-- Keszult: 2026-10-01 17:43:09 (Beagyazott OCR szovegbol kinyerve) -->

<!-- page:1 -->
# VIDEOTON TV-COMPUTER GRAFIKA ÉS HANG PROGRAMOZÁSA GÉPI KÓDBAN
_Valójában assembly-ben, amit majd az assembler fordító alakít át gépi kódra ;-)_ 

2019. március 11. – **befejezetlen változat** 

Bertók Zsolt, 2019

---

<!-- page:2 -->
### Tartalomjegyzék
1. Alapok...............................................................................................................................................3

2. A videomemória (VRAM) elérése....................................................................................................4
|3. Hogyan csináljuk a gyakorlatban?....................................................................................................8
|
|4. Írás a képernyőre..............................................................................................................................9|
|5. A VRAM pixelenkénti írása............................................................................................................11|
|6. Vonal rajzolása................................................................................................................................13|
|6. Sprite kirakása................................................................................................................................14|
|6. Tile map – a kicsi és gyors pályatérkép..........................................................................................20|
|7. Sprite mozgatás..............................................................................................................................24|
|8. „Igazi” sprite kirakó.......................................................................................................................28|
|Raszter-megszakítás átállítása...................................................................................................29|
|9. Tippek és trükkök sprite kirakáshoz...............................................................................................35|
|10. Hangoskodjunk.............................................................................................................................36|

---

<!-- page:3 -->
## 1. Alapok
Bár ennek a dokumentációnak a célja a _Videoton TV-Computer_ grafika gépi kódú programozásának ismertetése _(amiről az alcímből már tudhatjuk, hogy valójában nem gépi kód lesz, hanem assembly :))_ , ezzel együtt a _Z80 processzor_ felépítését, regisztereinek és utasításkészletének ismertetését nem tartalmazza, hiszen az számos más forrásból megismerhető, például a **_Gépi kódú programozás kezdőknek_** című eredeti _TV-Computeres_ könyvből. 

Eredeti _TV-Computeres_ könyvek elérhetők a **tvc.hu** weboldalon **pdf** formátumban. Ugyanitt megtalálhatóak a letölthető TVC emulátorok is  (A **WinTVC** és a **PCZ80TVC** emulátorok akár 64 bites _Windows 10_ alatt is működnek). 

De akkor vágjunk bele! 

A **Videoton TV-Computer** (továbbiakban **TVC** ) videomemóriájának mérete **16 KByte** , ami a háromféle grafikus módban, háromféle felbontást és a hozzájuk tartozó színmélységet tartalmaz. 

|**Grafikus mód**|**Felbontás**|**Színmélység**|**pixel / byte**|**VRAM mérete**|
|---|---|---|---|---|
|Graphics 2|512 x 240pixel|2 szín|8|(512x240)/8|
|Graphics 4|256 x 240pixel|4 szín|4|(256x240)/4|
|Graphics 16|128 x 240pixel|16 szín|2|(128x240)/2|

A videomemória (továbbiakban **VRAM** ) hasznos mérete minden felbontásban **15 360 byte** , ahogy a fenti táblázat utolsó oszlopában levő képlet mutatja. Azaz a 16 KByte-ból marad egy kicsi, amit nem jelenít meg a TVC az alapértelmezetten **240** soros felbontás miatt (az ismert oka, hogy legyen alul-felül elegendő méretű keret minden típusú CRT TV-n). 

Mennyi is ez a maradék? 

**16 384** – **15 360** = **1024** byte (1 KByte – 16 *64 byte) – _ezt például vertikális hardver scroll-nál lehet okosan kihasználni. Talán oda is eljutunk egy következő részben, hogy ezt megmutassam :)_ Egy képernyősor minden felbontásban **64 byte** . Ez egy nagyon fontos információ, aminek nagy hasznát vesszük majd. Ezt a felbontás első számából ( _képernyő szélessége pixelben_ ) és a táblázat _pixel / byte_ értékéből láthatjuk. Ez minden felbontásban ennek a kettőnek a hányadosa: 

(512 / 8) = (256 / 4) = (128 / 2) = **64** 

A **VRAM** látható méretét ebből is kiszámolhatjuk: ha tudjuk, hogy egy képernyősor **64 byte** és minden felbontás **240** sorból áll, hiszen akkor: 

#### **64 * 240 = 15 360** byte 

_Oké, már tudjuk, hogy mekkora a_ **_VRAM_** _, de hogy férünk hozzá? Lássuk a következő fejezetben!_

---

<!-- page:4 -->
## 2. A videomemória (VRAM) elérése
Ahhoz hogy a **VRAM** -hoz hozzáférjünk, be kell azt lapozni, mivel a rendszer felállásakor a videomemória nem érhető el. Ekkor a gép 4 x 16 Byte-ja a következő felállású: **U0, U1, U2, SYS.** E helyett mi az **U0, U1, VID, SYS** állapotot szeretnénk bekapcsolni, ahol a **VID** a **VRAM** -ot jelöli. 

|**U0-U3**|**U**SER(felhasználói)memória|
|---|---|
|**SYS**|**SYS**TEM – a TVC ROM a BASIC-el|
|**VID**|**VID**EORAM(**VRAM**)|

_Részleteket, további lehetőségeket, lapozási kódokat lásd az_ **_Operációs rendszer_** _c. könyvben._ 

A **VRAM** belapozást mindössze 3 sornyi assembly utasítással meg tudjuk tenni: 

**LD   A,$50** ; lapozási kód: U0, U1, **VID** , SYS ($50 = decimális 80) **LD   ($3),A** ; kód kiírása a **P_SAVE** rendszerváltozóba (00003-as cím) **OUT  ($2),A** ; lapozási kód kiküldés a 2-es portra 

Megjegyzés: **_P_SAVE_** _csak akkor működik, ha az_ **_U0_** _van belapozva (Vass Sándor tapasztalata). Gondolom ez azért van így, mivel a_ **_$3_** _-as memóriacím (_ **_P_SAVE_** _) az_ **_U0_** _-án helyezkedik el, így ha az nincs belapozva, akkor ott egyszerűen nem a_ **_P_SAVE_** _rendszerváltozó található._ 

A belapozást követően a decimális **32 768 – 49 151** (hexa: **$8000-$BFFF** ) memóriacímen lehet elérni a **VRAM** -ot. Ez azt jelenti, hogy ha bármit erre a területre írunk, akkor az valamit meg fog jeleníteni a képernyőn. Kivéve az utolsó 1 KByte-ot, ami ugye alapértelmezetten nem látszik a képernyőn. 

De elég a rizsából, lássunk már végre valami grafikát! :) Lapozz!

---

<!-- page:5 -->
A **VRAM** -ba írást akár BASIC-ben is kipróbálhatjuk és máris pixeleket varázsolunk a képernyőre. 

Először lapozzuk be a **VRAM** -ot: 

**POKE** 3,80: **OUT** 2,80 

Aztán rakjunk ki egy 4 pixeles vonalat a képernyő közepére: 

**POKE** 40480, 15 

32768 + 120*64 + 32 = **40480** → 120. sor közepe 

**_FIGYELEM!_** _Igazából ez csak emulátorban (WinTVC-n) működik, mert igazi TVC-n a BASIC parancssori értelmező lapozgatja a memóriát bőszen, így mi hiába lapozzuk be a_ **_VRAM_** _-ot, az átlapozza másképp :) De azért nincs nagy baj, így is elérjük a_ **_VRAM_** _-ot, csak_ **_16 KByte-tal_** _arrébb, mivel az ilyenkor nem a_ **_32768_** _-as címen kezdődik, hanem_ **_49152_** _-esen._ 

_Tehát a második poke után írandó érték a következőképpen alakul:_ 

**_49152_** _+ 12*64 + 32 =_ **_56864_** _→ ez lesz igazi vason a képernyő közepe_ 

_Éééééééééés ott egy piros vonal a képernyő közepén! :) Nyugi, a következő fejezetben assembly-ben is megcsináljuk!_

---

<!-- page:6 -->
A **VRAM** a képernyő bal felső sarkában kezdődik, képernyősoronként **64 byte** -ot foglal el **240** soron keresztül , folyamatosan, fentről le. Valójában **256** sor (256 * 64 byte = 16 384 byte = 16 KByte), de az utolsó **16** sor, azaz 1 KByte (16 * 64 byte), alapból nincs megjelenítve, ahogy erről már beszéltünk. A **$8000** cím a képernyő bal felső byte-jának a címe, a **$BBFF** pedig a jobb alsó, utolsó byte-é. **$BFFF** , a **VRAM** vége, a nem látható 255. sor utolsó byte-ja. 

_Melléklet az Operációs rendszer c. könyvből a_ **_VRAM_** _felépítéséről_

---

<!-- page:7 -->
Bár a **_Zilog Z80_** processzor, ami a **TVC** -ben van, egy _8 bites_ mikroprocesszor, szerencsére vannak _16 bites_ regiszterei is, amik segítségével meg tudjuk címezni a **VRAM** teljes területét. Általában a legoptimálisabb a **HL** vagy a **DE** regisztereket használni erre, de ez függ az adott feladattól és annak optimalizálhatóságától. 

_Érdekesség: nem csak címzésre, de adatmozgatásra is kihasználhatjuk a Z80 processzor 16 bites regisztereit. Csodálatos trükk például, hogy a stack pointert (_ **_SP_** _regisztert) a_ **_VRAM_** _megfelelő címére állítva mondjuk egy_ **_PUSH BC_** _utasítással egyszerre_ **_2 byte_** _-ot tudunk kiírni a képernyőre, míg minden más esetben egy utasítással maximum csak 1 byte-ot. Persze előtte az_ **_SP_** _regisztert el kell menteni, majd ha végeztünk, akkor visszaállítani és közben a_ **_PUSH / POP_** _hagyományos módon nem használható! De közben kétszeres sebességgel tudjuk írni a VRAM-ot (meg persze a hagyományos memóriát is, ha az_ **_SP_** _-t olyan memóriacímre állítottuk), hiszen egy 16 bites regiszterből tudunk adatot elhelyezni az adott címre, míg mondjuk egy „adatmozgató” utasítás, az_ **_LD_** _vagy az_ **_LDI_** _csak egy byte-ot, azaz 8 bitet mozgat. Persze ez csak akkor igaz, ha mindig ugyanazt az 2 byte-ot szeretnénk kiírni folyamatosan, például egy területet azonos színnel szeretnénk feltölteni vagy a képernyőt törölni. Egyéb esetekben a plusz adattöltő utasítások miatt, amikkel a 16 bites regisztert újra és újra feltöltjük a kirakandó adatokkal, már kétséges, hogy valóban gyorsabb lesz-e ez a módszer. Egy sprite kirakása esetén például már nem biztos, hogy fel tudjuk használni gyorsításra. De ha odaérünk a leírásban, kiderítjük! :) Mindenesetre köszi a tippet az Elite programozójának, akinek ez eszébe jutott és Major Tamásnak, aki ezt megtalálta az Elite kódjában a múlt században és tegnap megosztotta velem! :)_ 

De nézzük meg azt az esetet is, amikor éppen nincs szükségünk a **VRAM** -ra, viszont hozzá szeretnénk férni a 32K feletti _–_ **_32 768_** _-as (hexa_ **_$8000_** _) címtől kezdődő –_ 16 Kbyte-nyi, szabadon használható memóriaterülethez, ahová ugye a **VRAM** -ot lapoztuk be. Akkor ehhez az eredeti memória lapozást vissza kell állítanunk. Ezt a következő módon tudjuk megtenni: 

**LD   A,$70** ; lapozási kód: U0, U1, U2, SYS **LD   ($3),A** ; kiírás a P_SAVE memória területre **OUT  ($2),A** ; kiküldés a 2-es portra 

Hogy a gyakorlatban milyen módon tudunk assembly-ben programozni TVC-n, az kiderül a következő fejezetből.

---

<!-- page:8 -->
## 3. Hogyan csináljuk a gyakorlatban?
_Szuper, de hogy tudom én ezt kipróbálni, miben/mivel tudok assembly kódok írni, fordítani, futtatni? –_ kérdezheted jogosan. Én pedig megválaszolom :) 

Windows alól erre a legbarátságosabb eszköz 2019-ben a TVC **Studio** , amit _István Oravecz_ munkájának köszönhetően használhatunk. A keretrendszer tartalmaz egy jó szövegszerkesztőt, amiben én legjobban a _kódszekciókat_ ( _Visual Studio_ t ismerőknek _region-ok_ ) szeretem, amik segítségével átláthatóbbá tehető egy hosszabb forráskód is. De nem csak szerkesztésre alkalmas, hanem _assembly_ kódok lefordítására és BASIC betöltő részt tartalmazó **.CAS** állomány készítésére is, ami azonnal betölthető egy emulátorba és ott futtatható. Ezen felül **.wav** fájlt is képes készíteni a **.CAS** fájlból, ami közvetlenül a gépbe is betölthetővé teszi a programot. Szóval remek kis fejlesztőeszköz ez a _TVC Studio, köszönjük!_ 

_Itt jegyzem meg, hogy készíthető olyan assembly forrás, aminek a kezdőcímét (_ org _) decimális_ **_6639_** _-re – a BASIC terület kezdetére – állítva és a megfelelő BASIC tokeneket tartalmazó kódokat az elejére helyezve, majd lefordítva egy önmagában is működő.. ._ **_cas_** _fájlt eredményez, amit nem kell BASIC betöltővel „bepoke-olni”, így ez hosszabb kódoknál működőképesebb és kényelmesebb megoldás. Erről is szót ejtek majd később._ 

De akkor nézzük az előző fejezetben szereplő BASIC példát, a piros vonalat a képernyő közepén, a TVC Studioba beírható assembly szintaxissal: 

|**ORG**|**$3000**|**; a kódunk ide fog kerülni a memóriában betöltéskor**|
|---|---|---|
|**LD**|**A,$50**|**; A regiszterbe a memória lapozási kód: U0, U1,VID, SYS**|
|**LD**|**($3),A**|**; lapozási kód kiírása P_SAVE rendszerváltozóba (00003-as címre)**|
|**OUT**|**($2),A**|**; és kiküldése a 2-es port-ra – a VRAM belapozása kész**|
|**LD**|**HL,32768+120*64+32**|**; HL regiszterbe a cím: VRAM eleje + 120 sor + 32*4 pixel**|
|**LD**|**A,15**|**; A =15 → 2. szín beállítása az összes pixelre a byte-ban**|
|**LD**|**(HL),A**|**; A, azaz 15 kiírása a HL által mutatott VRAM címre**|
|**LD**|**A,$70**|**; A regiszterbe az eredeti memória lapozási kód: U0, U1, U2, SYS**|
|**LD**|**($3),A**|**; lapozási kód kiírása P_SAVE rendszerváltozóba**|
|**OUT**|**($2),A**|**; és kiküldése a 2-es port-ra – eredeti lapozás visszaállítva**|
|**RET**||**; RETURN - visszatérés a hívóhoz, ez esetben a BASIC-be**|
|**END**||**; a program vége – jelzés a TVC Studionak**|

Az alábbi kép szerint beállított **TVC Studio** -val elkészített BASIC betöltős **.cas** fájl betölthető mondjuk a **WinTVC** vagy a **PCZ80TVC** emulátorokba és azokban futtatható.

---

<!-- page:9 -->
## 4. Írás a képernyőre
_Azt ígértem, hogy ha_ **_VRAM_** _területre írunk, akkor az meg fog jelenni a TVC képernyőjén. Lássuk!_ 

Ha a **VRAM** már belapozásra került ( _lásd az előző fejezetben_ ), akkor az elejére írjunk ki egy byte-ot: 

**LD   HL** ,$8000  ; **HL** -be betöltjük a **VRAM** legelső byte-jának címét **LD   A** ,$FF ; betöltünk az **A** regiszterbe 255-öt 

**LD  (HL),A** ; kiírjuk a **VRAM** első byte-jára az **A** regisztert, azaz 255-öt 

A paletta 3. színe szerinti 4 pixel széles vonal fog megjelenni a bal felső sarokban. **_De miért?_** Alapértelmezetten **Graphics 4** -ben indul el a **TVC** . Ez a **256x240** pixel felbontású, **4 színű** grafikus mód. Ebben a módban **1 byte-on 4 pixel** kerül megjelenítésre, hiszen a 4 -féle szín 0-3 értékként kerül letárolásra, amihez 2 bit elegendő, 1 byte pedig 8 bit, ebből adódóan 8 / 2  = 4 (pixel). 

1-1 pixel színét nem egymást követő bitek mutatják, hanem egy bit a byte felső 4 bitjéből és egy bit az alsó 4 bitjéből. Így néz ki 4 pixel 1 byte-on bitenként ( _az azonos színek csak az azonos pixelhez tartozó biteket jelölik, nincs közük a pixelek tényleges színéhez!_ ): 

|Érték:|128|64|32|16|8|4|2|1|
|---|---|---|---|---|---|---|---|---|
|Bit sorsz.:|7. bit|6. bit|5. bit|4. bit|3. bit|2. bit|1. bit|0. bit|
|Pixel/szín:|**P1**Szin0|**P2**Szin0|**P3**Szin0|**P4**Szin0|**P1**Szin1|**P2**Szin1|**P3**Szin1|**P4**Szin1|

**P1-P4** az egy byte-on belüli pixeleket jelenti balról-jobbra, a **Szin0** az adott pixel színének alsó bitjét, a **Szin1** pedig a felső bitjét. Az alábbi táblázatokban a kék háttér **1,** a fehér **0** bit értéket jelöl. 

Az 1. pixel 1. színre állításakor így kell a biteket beállítani (Szin0: 1 Szin1: 0) – a byte értéke = **128** 

|7. bit|6. bit|5. bit|4. bit|3. bit|2. bit|1. bit|0. bit|
|---|---|---|---|---|---|---|---|
|P1 Szin0|P2 Szin0|P3 Szin0|P4 Szin0|P1 Szin1|P2 Szin1|P3 Szin1|P4 Szin1|
|Az 1. pixel 2
7. bit|. színre áll
6. bit|ításakor így n
5. bit|éz ki a byte (
4. bit|Szin0: 0 Sz
3. bit|in1: 1)–a by
2. bit|te értéke= **8**
1. bit|0. bit|
|P1 Szin0|P2 Szin0|P3 Szin0|P4 Szin0|P1 Szin1|P2 Szin1|P3 Szin1|P4 Szin1|
|Az 1. pixel 3|. színre áll|ításakor így n|éz ki a byte (|Szin0: 1 Sz|in1: 1)–a by|te értéke:**136**||
|7. bit|6. bit|5. bit|4. bit|3. bit|2. bit|1. bit|0. bit|
|P1 Szin0|P2 Szin0|P3 Szin0|P4 Szin0|P1 Szin1|P2 Szin1|P3 Szin1|P4 Szin1|
|Az 1. pixel 1
7. bit|. színe és a
6. bit|3. pixel 3. sz
5. bit|ínre állításak
4. bit|or így néz k
3. bit|i a byte–a
2. bit|byte értéke:**16**
1. bit|**2**
0. bit|
|P1 Szin0|P2 Szin0|P3 Szin0|P4 Szin0|P1 Szin1|P2 Szin1|P3 Szin1|P4 Szin1|
|Mind a 4 pix|el a 3. szín|re állításakor|így néz ki a|byte–a byt|e értéke:**255**|**(hexa: $FF)**||
|7. bit|6. bit|5. bit|4. bit|3. bit|2. bit|1. bit|0. bit|
|P1 Szin0|P2 Szin0|P3 Szin0|P4 Szin0|P1 Szin1|P2 Szin1|P3 Szin1|P4 Szin1|

---

<!-- page:10 -->
_Nyilvánvalóan egy byte az összes -féle kombinációban tartalmazhatja a bitek ki-be kapcsolt állapotát, attól függően, hogy melyik pixelek milyen színnel vannak éppen megjelenítve. Ezekből csak néhányat mutattak be a fenti példák._ 

Az utolsó példa alapján, ha a képernyő-memória valamelyik byte-jába **255** értéket (hexa **$FF** ) töltünk, akkor ez azt jelenti, hogy az1-4 pixelek összes bitjét 1-re állítjuk. Tehát az előző példaprogramunkban, ahol a **$8000** -es címre **$FF** értéket írtunk, nem tettünk mást, mint a képernyő első sorának első byte-jában mind a négy pixelt beállítottuk a paletta 3. színére, így rajzolva egy 4 pixel széles és 1 pixel magas vonalat a paletta 3. színével, ami a TVC bekapcsolása után a sötétkék szín. 

|Érték:|**128**|**64**|**32**|**16**|**8**|**4**|**2**|**1**|
|---|---|---|---|---|---|---|---|---|
|Bit sorsz.:|7. bit|6. bit|5. bit|4. bit|3. bit|2. bit|1. bit|0. bit|
|Pixel/szín:|**P1**Szin0|**P2**Szin0|**P3**Szin0|**P4**Szin0|**P1**Szin1|**P2**Szin1|**P3**Szin1|**P4**Szin1|

Látható a táblázatból, hogy ha csak az **1. pixelt** szeretnénk **1. színre** állítani ( **P1 Szin0 bit** ), akkor **255** helyett **128** -at kell a címre írni. Ha a **2. pixelt** szeretnénk **1. színre** állítani ( **P2 Szin0 bit** ), akkor pedig **64** -et. A **3. pixel** esetén ez az érték **32** , míg a **4. pixel** esetén **16** . Ezek nem mások, mint megfelelő bit által mutatott 2-es számrendszerbeli értékek. Nem is nehéz, nem igaz? :) A **2. színhez** a pixeleknek megfelelő alsó biteket kell ugyanígy beállítani ( **P1 Szin1, P2 Szin1, P3 Szin1, P4 Szin1 bitek** ), a **3. színhez** pedig a pixeleknek megfelelő felső és az alsó biteket egyszerre. 

Oké, de ha például **128** -at teszünk abba a byte-ba, akkor nem csak az **1. pixelt** állítjuk ezzel **1. színűre** , hanem a **2-3-4. pixeleket** is egyben **0. színűre** , hiszen a byte összes többi bitjében **0** van, ezért aztán felülírjuk a 2-3-4. pixeleket is. De mi van akkor, ha azokon a pixeleket már ki van valami rajzolva a képernyőre, amit nem szeretnénk felülírni, vagy nem 4 pixelt szeretnénk egyszerre kiírni, csak egyet? Erről szól a következő fejezet.

---

<!-- page:11 -->
## 5. A VRAM pixelenkénti írása
_Az előző fejezetben kiderült, hogy a videomemóriát, hogy tudjuk egyszerűen byte-onként írni, de_ **_Graphics 4_** _módban 1 byte-ban 4 pixel van, így ha byte-onként írjük a_ **_VRAM_** _-ot, akkor mindig_ **_4 pixel_** _t írunk felül, ami ritkán megfelelő megoldás._ 

###### Hogy tudunk egyszerre csak 1 pixelt írni a VRAM-ba?
_Úgy, hogy a byte-nak csak bizonyos bitjeit írjuk felül, nem az egészet. Tudom, te is erre gondoltál ;-)_ 

Erre nekem kapásból két módszer jut eszembe: 

###### I. Módszer – SET / RES
Van két bit manipuláló utasítás _Z80 assembly-_ ben, amivel egy-egy bitet tudunk beállítani 1-re ( **SET** ), vagy 0-ra ( **RES** ). _A zöld megjegyzések elején szögletes zárójelekben a végrehajtási ciklus szerepel._ 

**LD   HL** ,$8000     ; **[10]** megcímezzük a VRAM első byte-ját **SET  7** , **(HL)** ; **[15]** a $8000-es címen levő byte 7. bitjét 1-re állítjuk 

Egy bit beállításával azonban csak a szín felét tudjuk beállítani, de nekünk a másik bitet is be kell, hogy az adott pixel mindkét szín-bitjét módosítsuk. Így tehetjük ezt meg, ha az **1. pixelt 1. színre** akarjuk állítani: 

**LD   HL,$8000      ; [10]** megcímezzük a VRAM első byte-ját **SET  7,(HL)          ; [15]** a $8000-es címen levő byte 7. bitjét 1-re állítjuk **RES  3,(HL)          ; [15]** a $8000-es címen levő byte 3. bitjét 0-ra állítjuk 

Így pedig, ha a **3. pixelt** akarjuk a **2. színre** állítani: 

**LD   HL,$8000      ; [10]** megcímezzük a VRAM első byte-ját **RES   5,(HL)         ; [15]** a $8000-es címen levő byte 5. bitjét 0-ra állítjuk **SET  1,(HL)          ; [15]** a $8000-es címen levő byte 1. bitjét 1-re állítjuk

---

<!-- page:12 -->
###### II. Módszer – AND / OR
Logikai és /vagy műveletet hajtanak végre bitenként az **AND** / **OR** utasítások. Az **OR** -nak az lenne az előnye a **SET** -el szemben, hogy akár két bitet is be tudunk állítani egy utasítással (persze akár mind a 8-at is). Az **AND-** el viszont törölni tudunk, akár két bitet is egyszerre (természetesen ezzel is akár mind a 8 bitet tudjuk egy utasítással törölni). Szóval az **AND** / **OR** akkor lehet hasznos, ha egy byteon belül több pixelt is szeretnénk egyszerre állítani, vagy törölni, illetve ha a **0.** vagy a **3.** színt akarjuk beállítani, mivel ekkor egyetlen **AND** (0. színhez) vagy egyetlen **OR** (3. színhez) utasítás is elég az egy pixelhez tartozó 2 darab szín-bit beállításához. _Egy_ **_AND_** _/_ **_OR_** _párossal, azaz 2 utasítással, akár 3 pixelt is be tudunk egyszerre állítani tetszőleges színre egy byte-on belül (nyilván 4 pixelt is, de akkor már egyszerűbb 1 utasítással kiírni 1 egész byte-ot :)). A_ **_RES / SET_** _párosból ehhez 2 helyett 6 utasítása van szükség, de persze ez speciális eset._ 

Lássuk! Az **1. pixelt** beállítjuk az **1. színre** ( _tételezzük fel, hogy_ **_HL_** _regisztert beállítottuk egy előző utasítássorban a megfelelő_ **_VRAM_** _címre_ ) : 

**LD** A **,(HL)** ; **[ 7] A** regiszterbe beolvasunk 1 byte-ot a VRAM-ból **OR   128** ; **[ 7] A** 7. bitjét beállítjuk → 128 **AND   255-8** ; **[ 7] A** 3. bitet töröljük → mindenhol 1, kivéve a 3. bit (8) 

**LD   (HL),** A ; **[ 7]** visszaírjuk a módosított byte-ot a VRAM-ba 

_Érdekesség: a végrehajtása összesen 4*7 =_ **_28_** _ciklus, míg a_ **_SET / RES_** _páros 2*15 =_ **_30_** _ciklus._ 

_Ha a 4. pixelt állítjuk a 3. színre, akkor az_ **_AND_** _-et megspóroljuk, így már csak_ **_21_** _ciklus_ : 

**LD** A , **17** ; **[ 7] A** 4. és 0. bitjét beállítjuk → 16 + 1 = 17 **OR   (HL)** ; **[ 7] A OR VRAM** byte, amire HL regiszter mutat **LD   (HL),** A ; **[ 7]** visszaírjuk a módosított byte-ot a **VRAM** -ba 

_Ez persze csak egy pixel kirakása egy helyre, ennél izgalmasabb feladat, ha vonalat kell húzni, ahol az eltérő folyamat miatt másféle optimalizálást lehet elvégezni, szóba kerülhetnek újabb izgalmas utasítások, amikkel egyszerűsíthetjük az életünket. Erre nézünk példákat a következő fejezetben._

---

<!-- page:13 -->
## 6. Vonal rajzolása
Majd egyszer ez is jön!

---

<!-- page:14 -->
## 6. Sprite kirakása
_Na, végre valami izgalmas dolog! :)_ Azonban kicsit füllentős ez a cím, mert elsőre igazából nem sprite-ot fogunk kirakni, hanem mondjuk úgy, hogy egy képdarabot. Azaz inkább egy négyszögletes figurát, ami annyiban tér el a hagyományos sprite-tól, hogy ugyan úgy néz ki, mint egy sprite, de nem átlátszó. Ez mit jelent? Azokon a pontjain, ahol nincs kirajzolandó pixele (a mintában fekete), ott kirakás után nem a hátteret fogjuk látni, hanem szépen felülírja azt a saját háttér színű pixelével. 

_Akkor miért fárasztalak ezzel a kirakással?_ Mert sokkal gyorsabb, mint ha egy háttérszíneiben átlátszó sprite-ot szeretnénk kirakni, és bizonyos esetekben nincs szükséged „igazi” sprite kirakásra, mert ahol a sprite-od mozog, ott nincs „rajzolt” háttér, csak egyféle háttérszín, így a nem átlátszó sprite-od nem fogja azt „elrontani”. _De nyugi, készítünk „rendes” sprite-kirakót is majd! :)_ 

Itt egy példa az általam 1990-ben elkövetett _Volleyball_ c. játékból. A figurák fekete háttér előtt mozognak, így nincs szükség arra, hogy a háttérszínű (fekete) pixeleik átlátszóak legyenek, hiszen pont úgy néz ki a háttér is, így ha rárakjuk arra, azzal semmit nem takarunk le. Másik példának a _Kísértetkastély_ c. játékban szereplő ellenfeleket is írhatom, amik szintén ezzel a technikával kerülnek ki a képernyőre. De minden olyan helyen érdemes ezt alkalmazni, ahol egyszínű a háttér.

---

<!-- page:15 -->
De akkor lássuk a medvét*! Hogy néz ki egy ilyen négyzetes sprite-kirakó assembly-ben: 

ORG  $4000 ;erre a címre kerül a lefordított kód CALL VRAMON ;meghívjuk VRAM belapozást ; beállítjuk a PutSprite szubrutin paramétereit: LD   HL,SPRITE ; HL : a sprite kezdőcíme LD DE, 32768+106*64+30; DE : képernyő pozíció: 106. sor, 30. byte LD A,28 ; A : a sprite magassága pixelsorokban CALL PUTSPRITE ;meghívjuk a sprite-kirakót CALL VRAMOFF ;meghívjuk a VRAM kilapozást RET ;visszatérünk a BASIC-be ;sprite-kirakó szubrutin. Paraméterek HL, DE és A regiszterekben PUTSPRITE  LD BC,64 ;BC = 64 LDI ;HL címről 1 byte DE címre és DEC(BC) LDI LDI LDI ;ahány byte széles a sprite, annyi LDI kell EX DE,HL ;DE <=> HL csere ADD HL,BC ;HL = HL + (64 – szélesség) → új sor EX DE,HL ;DE <=> HL csere vissza DEC A ;csökkentjük a kiírandó sorok számát JP NZ,PUTSPRITE ;ha A nem 0, akkor folytatjuk a kiírást RET ;kész, visszatérés a hívóhoz ;VRAM belapozó szubrutin VRAMON LD   A,$50 ;lapozási kód: U0, U1, VID , SYS LD   ($3),A ;kód kiírása a P_SAVE rendszerváltozóba OUT  ($2),A ;lapozási kód kiküldés a 2-es portra RET ;visszatérés a hívóhoz ;VRAM kilapozó szubrutin VRAMOFF LD   A,$70 ;lapozási kód: U0, U1, VID , SYS LD   ($3),A ;kód kiírása a P_SAVE rendszerváltozóba OUT  ($2),A ;lapozási kód kiküldés a 2-es portra RET ;visszatérés a hívóhoz ;a sprite pixelei byte-okban (16x28 pixel → 4x28 byte) SPRITE DB 48,0,0,192 DB 112,176,208,224 DB 112,240,240,224 DB 112,240,240,224 DB 48,48,192,192 DB 96,240,240,96 DB 112,240,240,224 DB 112,48,192,224 DB 48,48,192,192 DB 48,240,240,192

---

<!-- page:16 -->
DB 112,192,48,224 DB 112,224,112,224 DB 48,176,208,192 DB 16,192,48,128 DB 2,112,224,4 DB 7,56,193,12 DB 7,12,3,14 DB 15,15,15,15 DB 9,14,7,9 DB 120,15,15,225 DB 112,14,7,224 DB 1,15,15,8 DB 32,0,0,64 DB 48,240,240,192 DB 16,240,240,128 DB 0,224,112,0 DB 0,14,7,0 DB 3,14,7,12 END ;a program vége – jelzés a TVC Studionak 

**A fenti forráskód egy az egyben beilleszthető a** **_TVC Studio_ -ba.** A BASIC betöltő és a **CAS** fájl elkészítése után _(Indítási cím:_ **_$4000_** _)_ már be is lehet tölteni emulátorba vagy igazi _TVC_ -be. Az eredménynek így kell kinéznie, Ő egy **16** pixel széles, **28** pixel magas *medve _-féleség_ :

---

<!-- page:17 -->
###### _Mit kell tudnunk erről a sprite-kirakóról?_
Ez a sprite-kirakó mindhárom grafikus módban módosítás nélkül használható a megfelelő sprite adatok ( SPRITE DB sorok) megadása mellett. Ez ki is próbálható: betöltés után váltsunk át **Graphics 2** -re, majd futtassuk a programot, majd **Graphics 16** -ra és ismét futtassuk. A sprite kicsit „szélütötten” :), de mindkét módban meg fog jelenni. A furcsaság oka, hogy a sprite pixeladatai a **Graphics 4** módhoz lettek elkészítve, ott felelnek meg az eredeti kinézet pixeleinek, de ugyanezek a byte-ok más pixeleket eredményeznek más grafikus módokban. A következő két táblázat mutatja, hogy mi az eltérés a grafikus módok között az egy byte-on levő pixeleket tekintve. 

|**Graphics 2**|**1 byte =8 pixel**|a byte minden bitje**1**pixelnek felel meg|
|---|---|---|
|**Graphics 4**|**1 byte =4 pixel**|a korábban ismertetett**2**bit /pixel felépítésű|
|**Graphics 16**|**1 byte =2 pixel**|**4**bit /pixel felépítésű(I-G-R-B bitek)|

_Még azt figyelembe kell venni, hogy a sprite byte-onként kerül kirakásra, emiatt Graphics 4 módban_ **_4-gyel_** _, Graphics 2-ben_ **_8-cal_** _, míg Graphics 16-ban_ **_2-vel_** _osztható szélességűnek kell lennie. Persze ettől még maga a látható sprite lehet keskenyebb, ilyenkor az első vagy az utolsó oszlopokban „üres” háttér színű pixeleket kell tenni. Az alábbi példa sprite_ **_8 pixel_** _széles, de az utolsó oszlopa üres, így a sprite már csak_ **_7 pixel_** _szélesnek fog látszani, pedig mi mind a 8x8 pixelt (8x_ **_2 byte_** _-ot) kirakjuk:_

---

<!-- page:18 -->
A **PUTSPRITE** egy szubrutin, amit a programunkból bárhonnan meghívhatunk, de a hívás előtt be kell állítanunk a **HL, DE** és **A** regiszterekbe a szubrutin paramétereit a következők szerint: 

- **HL** a sprite adatainak kezdőcíme (sima címkét töltünk bele) **DE** a sprite kívánt pozíciója a képernyőn ( **VRAM** -ban) **A** a sprite magassága pixelsorokban 

1. Az elején meghívjuk a **VRAMON** szubrutint, ami a korábban ismertetett módon belapozza a **VRAM** -ot, hiszen másképp nem tudnánk a képernyőre írni. 

2. Ezt követően beállítjuk a **PUTSPRITE** paramétereit a fenti táblázatnak megfelelő módon. 

3. Majd meghívjuk a **PUTSPRITE** szubrutint, ami kiteszi a sprite-ot a **DE** regiszternek megfelelő képernyő-pozícióba, majd visszatér. 

4. Ezt követően a **VRAMOFF** szubrutin segítségével visszaállítjuk a memória lapozást. 

5. Egy **RET** utasítással pedig visszatérünk a hívóhoz, ami most a BASIC-et jelenti. 

###### De mi történik a PUTSPRITE-on belül?
- Az elején **BC** regiszterbe **64** -et teszünk, később kiderül, hogy miért. 

- Majd következik egy **LDI** utasítás, ami azt csinálja, hogy kiolvas egy byte ot a **HL** által mutatott címről _(ez ugye a sprite byte-jaira mutat)_ , azt bemásolja a **DE** által mutatott címre _(ez pedig a megfelelő képernyőcímre mutat_ ), majd növeli mindkét regiszter értékét egyel, ami nekünk szuper, mert így **HL** már a következő sprite byte-ra mutat, **DE** pedig a következő képernyő byte-ra, ezért tudjuk is majd folytatni a kirakást. Mivel **16 pixel** széles a sprite-unk, az meg pont **4 byte** , így négyszer ismételjük ezt, **négy LDI** utasítást használva. 

- A **négy LDI** utasítással kitettünk egy sort a sprite-ból, most a **DE** regisztert át kellene terelni a következő képernyősorba. Azt tudjuk, hogy egy képernyősor **64 byte** , így a következő sor **64 byte-tal** van „arrébb” a **VRAM** -ban, tehát a **DE** -hez **64-** et kellene hozzáadni, hogy a következő sorra mutasson. Mi ravasz módon be is tettünk a **BC** regiszterbe **64** -et a az elején, csakhogy, mivel minden **LDI** egyel növelte a **DE** regisztert _(és a_ **_HL_** _-t is)_ , így az viszont már **4 byte-tal** előrébb jár, szóval igazából már csak **60** -at kell hozzáadnunk, hogy a következő sorra mutasson. Milyen szerencse, hogy minden **LDI** a **BC** - t meg csökkenti egyel, és mivel négy **LDI -** t hajtottunk végre, így most a **BC** -ben már csak **60** van. _Mekkora szerencsénk van! ;-)_ Na, akkor nincs is más dolgunk, mint **DE** -hez hozzáadni **BC** -t és máris a sprite következő sorának megfelelő képernyő-pozícióra fog mutatni. Igen ám, de a _Z80_ proci tervezői olyan furfangosan állították össze az utasításokat, hogy csak **HL, IX** és **IY** regiszterekhez lehet egy másik regisztert hozzáadni, **DE** -hez nem. De annyi menekülőutat azért adtak, hogy van olyan lehetőségünk, hogy **DE** -t és **HL** -t felcseréljük az **EX DE,HL** utasítással. Ekkor ugye **HL** -be kerül **DE** értéke (és fordítva), így már egy **ADD HL,BC** utasítással jók is vagyunk. Ezután ügyesen visszacsináljuk a cserét egy ismételt **EX DE,HL** -el és **DE** már a következő sorra is mutat, miközben **HL** igazából

---

<!-- page:19 -->
nem változott. _Hurrá!_ Tudjuk, hogy minden **LDI** növelte **HL** értékét is, így az a soron következő sprite byte-ra mutat, és mivel a sprite byte-ok egymás után vannak ömlesztve a memóriában, így ezzel semmi több dolgunk nincs. _Nagyon jól nyomjuk! :)_ 

- Kiraktunk egy sort, **DE** a következő képernyősor megfelelő pozíciójára mutat, **HL** is rendben van, tehát jöhet is a következő sor kirakása. Ehhez előbb csökkentjük **A** regiszter értékét, amibe az elején a sprite sorainak számát tettük. Ha ez nem nulla, akkor még van következő kirakandó sora a sprite-nak, így visszaugrunk a ciklus elejére ( **JP NZ,PUTSPRITE – J** um **P** if **N** on **Z** ero) és kezdjük elölről a folyamatot, amíg **A** regiszter nullára nem csökken, mert az azt jelenti, hogy kiraktuk az összes sort, azaz készen vagyunk. 

- A végén jön még egy kecses RET _(RETURN)_ , amivel visszatérünk a szubrutin hívásának helyére. 

_És akkor tisztázzuk, hogy miért jó ez, hogy fixen beraktunk ebbe a sprite-kirakóba annyi_ **LDI** _utasítást, ahány byte széles a sprite, amit kirakunk. Mert, hogy van egy olyan utasítás is, hogy_ **_LDIR_** _, ami azt csinálja, hogy_ **_BC_** _számú_ **_LDI_** _-t hajt végre tök automatikusan (_ **_LDI R_** _epeat –_ **_LDI_** _ismétlés). Betöltjük_ **_BC_** _-be, hogy hányszor szeretnénk ismételni és csak kiadjuk egyetlenegyszer, hogy_ **_LDIR_** _, és készen vagyunk. Így_ **_BC_** _regiszterbe, mint paraméterbe át tudnánk adni a sprite szélességét byte-okban és lenne egy teljesen általános sprite-kirakónk, ami tetszőleges szélességű sprite-ot ki tudna rakni a kód módosítása nélkül. Ez igaz, házi feladatnak tessék megcsinálni!_ 

###### _De akkor mi a manóért nem így csináltuk?_
_Azért, mert egy_ **_LDIR 20_** _CPU clock végrehajtású idejű minden ismétléskor és erre még rájön_ **_1_** _CPU clock zárásként, míg egy_ **_LDI_** _csak_ **_16_** _CPU clock, tehát_ **_20%-kal kevesebb idő alatt végez_** _, nekünk meg egy nem túl gyors TVC-nk van, így mindenhol érdemes gyorsítani, ahol csak lehet. Nem nagy dolog annyi sprite-kirakót írni, ahány fajta szélességű sprite-unk van. Elég rövidke kis szubrutin ez :)_ 

De nem csak sprite kirakásra jó ez a fajta képminta-kirakó, hanem akár pályák megjelenítésére is, úgynevezett **Tile Map** technikával, aminek a segítségével kis memóriafoglalás mellett tudunk sok pályát eltárolni, amik ráadásul relatív gyorsan kirakhatók / válthatók a képernyőn. Erről fog szólni a következő fejezet.

---

<!-- page:20 -->
## 6. Tile map – a kicsi és gyors pályatérkép
Tudjuk, hogy a videomemória képernyőn látható része **15 360 byte** , azaz egy teljes képernyős grafika **15 KByte** méretű _(lásd a legelső fejezetben)_ . Amikor bekapcsolunk egy 64 KByte-os _TVC_ -t, az induláskor kiírja, hogy **42 255 bytes** free _(2.2-es verzión 42 155)_ , azaz hogy nem egész **42 Kbyte** -nyi szabad helyünk van, amivel gazdálkodhatunk. Azaz nincs 3 egész képernyőt betöltő grafikára sem helyünk és akkor még hol van maga a kód?! 

_De akkor, hogy lehet, hogy egyes játékoknak, mint a Kísértetkastély, a Ladder Man, a Spherical vagy az Expedíció van egy csomó pályája? Azok hol tárolódnak, honnan másolódnak ki a képernyőre?_ 

Ez egy egyszerű technikával van megoldva, aminek **Tile map** a neve, ami lefordítva _Csempetérkép_ et jelent. Na ez jó bután hangzik magyarul, de mindjárt elmagyarázom és akkor értelmet nyer. 

Ezeknél a játékoknál a pályák fel vannak osztva négyzetekre, mint a **csempe** a falon, és a grafikai elemek ilyen **csempékből** állnak, amikből egy csomó általában ismétlődik, így akár egészen kevés csempéből, azaz grafikai elemből fel lehet építeni egy képernyőnyi pályát. 

_Mutatom egy ábrán:_ 

Ez az általam 1989-ben elkövetett _Ladder Man_ játék egy részlete, illetve pályáinak építőelemei _(csempéi)._ 

A bal oldali részlet jól szemlélteti, hogy épül fel egy pálya ebből a mindössze 5-féle _csempéből_ . Az ábrán van a csempék között _„fuga”_ , hogy a példa kedvéért jól elkülönüljenek egymástól, de valójában persze nincs közöttük semmilyen hézag, így összefüggő képet adnak.

---

<!-- page:21 -->
_Oké, már értjük a csempe részét, de hol a térkép?_ 

_Nézzük az előbbi példán, hogy néz ki a képernyő csempe-térképe:_ 

Az ábrán, a bal oldali képernyőrészlet csempéin fehér számmal szerepel, hogy az adott képernyő pozícióra hányas sorszámú csempét kell kitenni a jobb oldalon látható számozás szerint. 

Ez alapján térképnek azt a számsorozatot nevezzük, ami leírja, hogy a képernyőn melyik sorszámú csempe hová kerüljön. Tehát ez nem más, mint szimplán balról-jobbra, sorról-sorra haladva a csempéink sorszámai, szépen egymás után. 

Ha csak ekkora lenne a képernyőnk, mint ami az ábrán látszik, tehát 6x6 csempe, akkor így nézne ki a csempe-térképe: 

**4, 4, 4, 4, 4, 4, 1, 1, 2, 1, 1, 1, 5, 4, 3, 4, 5, 4, 1, 1, 1, 1, 1, 2, 4, 4, 4, 4, 4, 3, 1, 1, 1, 1, 1, 1** 

_De akkor matekozzunk, hogy miként is tud ennyi pálya elférni abban a kevés rendelkezésre álló memóriában. Gondolom már sejted :)_ 

Ha abból indulunk ki, hogy a pálya teljes képernyős, ami Graphics 4 módban **256x240** pixelt jelent, akkor a **16x20** pixel méretű csempékből vízszintesen **16** darabot tudunk kitenni és ilyen csempesorból függőlegesen **12** sor alkot egy teljes képernyőt. Azaz egy **16x12** = **192** számból álló _„térkép”_ le tud írni egy teljes képernyőt. Tehát **192** byte-ból megvan egy egész pályánk. Na, hát ebből elég sok elfér a rendelkezésünkre álló **42 155** byte-on. 

Ehhez persze még hozzájönnek a csempéink grafikai elemei. Egy ilyen elem **16x20** pixel méretű, azaz egy csempe **4x20** byte = **80** byte _(Graphics 4-ben 1 byte = 4 pixel)_ . Az 5 csempe tehát **5x80 = 400 byte** . Hát ez sem túl sok. Így már érthető, hogyan fér el 50 vagy akár 100 pálya is egy játékban. 

A példában szereplő 5-féle csempéből számos pályát meg lehet építeni. A _Ladder Man_ játékban egyébként **50 pálya** van, de csak mert úgy gondoltam, hogy az már elég sok, egyébként fért még volna akár több is.

---

<!-- page:22 -->
###### _Néhány a pályák közül (mindegyik az ismertetett 5-féle csempéből áll)_ 

És mivel ilyen kevés helyet foglal egy csempe-térkép, így marad helyünk akár 5-nél több csempefélét használni, hogy változatos legyen a játékunk megjelenése. A későbbi pályák így akár egészen eltérően nézhetnek ki, ahogy a _Kísértetkastély_ ban is változik bizonyos pályákon kövezet mintázata és a színe is. Az _Expedíció_ c. játékban pedig többféle háttérelem is megjelenik (oszlopok, szobrok, tárgyak). A csempeméret sincs kőbe vésve, használhatunk kisebb vagy nagyobb csempéket is, ahogy a játékunk grafikája kiadja, illetve megkívánja. 

Ráadásul az így tárolt pályák viszonylag gyorsan kirakhatók. Nézzük csak meg a _Kísértetkastély_ ban vagy az _Expedíció_ ban, amikor a főhős kimegy a képernyőről, akkor egészen gyorsan megjelenik a következő pálya. 

Bár nyilván sokan összerakták már fejben, de akiknek még nem teljesen tiszta, azok kedvéért nézzük meg, hogy kell egy ilyen pályát kirakni: 

1. Belapozzuk a VRAM-ot és megcímezzük az elejét. 

2. Egy másik mutatót az aktuális pályánk csempe-térképének elejére állítjuk. 

3. Kiolvassuk egy sorszámot a csempetérképről. 

4. A kiolvasott sorszám alapján megcímezzük a megfelelő csempénk sprite-ját. 

5. Kirakjuk a képernyőre a sorszámnak megfelelő csempét _(a_ **_PutSprite_** _rutin tökéletes erre)_ 

6. Tovább léptetjük a képernyőcímet egy csempe szélességgel. 

7. Tovább lépünk a következő sorszámra a csempe-térképünkben. 

8. Ha még nem raktunk ki egy teljes sort, akkor ismételünk a 3. ponttól, amíg nincs kész. 

9. Tovább lépünk a VRAM-ban az egy csempesorral lentebbi címre. 

10. Ha még nem értünk a képernyő vagy a pályánk aljára, akkor a 3 ponttól ismételve megkezdünk egy újabb sort kirakni. 

Ennyi.

---

<!-- page:23 -->
Ez volt az elmélet, de akkor lássuk, hogy néz ez ki assembly-ben. 

A példaprogram az alábbi linkről tölthető le: Tile Map Demo

---

<!-- page:24 -->
## 7. Sprite mozgatás
Már raktunk ki sprite-ot a képernyőre, de egy játékban alapvetően ezek a figurák - jó esetben - meg is mozdulnak, így aztán itt az ideje, hogy ennek is utána nézzünk. 

Első körben a dolgok könnyebbik végét fogjuk meg, egyrészt mert a programozók lusták ;-), másrészt mert bizonyos esetekben ez a módszer nagyon is működik és ráadásul gyorsabb is, mint a későbbiekben majd ismertetésre kerülő, minden esetben használható megoldás. 

_Mire gondoltam, amikor a dolgok könnyebbik végéről beszéltem?_ 

Eddig még csak olyan sprite kirakónk van, ami felülírja a hátteret. Láttuk, hogy ez Tile Map pályarajzolásnál teljesen jó, de olyan sprite-oknál is megfelelő, amik egyszínű háttér előtt mozognak. Ilyen lehetne például a _Kísértetkastély_ ban az ellenfelek kirakása, de a villogás alapján valószínűleg azoknak a sprite-oknak is átlátszó a hátterük. De viszont simán lehet ilyen egy fekete űrbe mozgó űrhajó, ami mögött csak a nagy, egybefüggő feketeség a háttér. 

###### _Például így_ 

_Na, de hogy tudunk ezzel trükközni?_ Úgy, hogy annyival nagyobbra vesszük az űrhajónk sprite-ját minden irányba, mint ahány pixelnyit egyszerre elmozdul. Azaz, ha mondjuk csak jobbra-balra lehet mozgatni és 2 pixelt mozdul el egyszerre, akkor mind a jobb, mint a bal szélén hagyunk 2-2 pixelnyi üres helyet a sprite-ban. Ha fel-le is mozog, akkor persze ott is annyi üres helyet hagyunk. 

_És miért jó ez?_ Mert amikor elmozdul, akkor saját magát írja felül és egyben törli a korábbi képernyő pozícióban, így nem kell a háttér elmentésével és visszaállításával foglalkoznunk, amivel sok időt nyerünk. 

_Ez az eredeti sprite                        Ez pedig a 2-2 pixellel szélesebb_

---

<!-- page:25 -->
_Akkor az elméleti résszel megvagyunk, nézzük meg, hogy fest ez a gyakorlatban._ 

A példaprogramban egy űrhajót tudunk jobbra-balra mozgatni a joystick-el, űrfekete háttér előtt, Graphics 16 módban. 

_Ha a_ PUT_SHIP_SPRITE _résznél kivesszük a_ HALT _utasítás, akkor felgyorsul a történet :-)_ 

A példába egy univerzális sprite-kirakó került PUT_SHIP_SPRITE néven, ami a sprite szélességét és magasságát magából a sprite-ból veszi olyan módon, hogy a sprite adatok első byte-ja a sprite szélessége byte-okban, a második pedig a magassága pixel-sorokban. Az ezeket követő byte-ok pedig a szokásos sprite pixelek byte-onként, egymás után ömlesztve. Az általam készített **BMPToTVCSprite** segédprogram tud ilyen módon sprite-okat kimenteni, de ha a sprite címkéje után egy assembly DB sorba simán beírjuk kézzel a szélesség és magasság értékeket vesszővel elválasztva, az is ugyanolyan jó. Ezzel így egy kompakt kis sprite kirakót lehet megvalósítani. 

_Ha a sprite sorok kirakását nem ciklusban végezzük, hanem egymás alá írt annyi_ **_LDI_** _utasítással, ahány byte széles a sprite, az továbbra is gyorsabb. De ez meg így elegánsabb :-)_ 

_A következő forráskód egy az egyben beilleszthető a_ **_TVC Studio_** _-ba és fordítható, futtatható, csak a_ **_CAS fájl létrehozása_** _opciót kell bepipálni._ 

; 3. példa - sprite mozgatás egyszínű háttér előtt ORG 6639 ; A program kezdőcíme ;{BASIC Header DB $0F,$0A,$0,$DD ; "10 PRINT" - basic token DB ' USR' ; " USR" DB $96 ; "(" DB '7000' ; "7000" DB $95,$FF ; ")" DS 346,$0 ; 346 db 0 ;} JP INIT                    ; <- ez lesz a 7000-es ($1B58) cím ;{Konstansok ; billentyűzet mátrix                             ;                   | JOY1_STATE EQU 2905 ; bill. mátrix 8.sor ; Joystick irány bitek a mátrixban JOY_LEFT EQU 64 JOY_RIGHT EQU 32 ; rendszerváltozók P_SAVE EQU 3 ; memória lapozás memória tükre MEM_PAGES_PORT EQU 2 ; memória lapozás beállítás portja GRAPH_MODE EQU $0B13 ; GRAPHICS rendszerváltozó GRAPHICS_MODE_PORT EQU 6 ; 0-1. bitek: graphics mode ; képernyővel kapcsolatos konstansok VRAM_START EQU $8000 ; a VRAM kezdőcíme ;} ;{Változók SHIP_X DB 0 ; űrhajó X byte-okban (0-63) SHIP_VRAM_POS DW 0 ; űrhajó VIDEORAM cím ;} ;{Init - kezdőképernyő és változók alapbeállítása INIT LD A ,(GRAPH_MODE)          ; grafikus mód kiolvasása a rendszerváltozóból AND 255-2-1 ; töröljük az alsó 2 bitet OR 2 ; beállítjuk a grafikus módot; 2: Graphics 16 LD (GRAPH_MODE), A ; kiírjuk OUT (GRAPHICS_MODE_PORT), A ; majd kiküldjük a 6-os portra is RST $30 ; $30-as rendszer rutin hívás DB $5 ; Képernyő törlése paraméterrel LD A ,$50 ; A video memória belapozása a $8000-$0BFFF LD (P_SAVE), A ; érték beírása a P_SAVE rendszerváltozóba OUT (MEM_PAGES_PORT), A ; és kiküldése a portra LD A ,32 ; A = 32 LD (SHIP_X), A ; SHIP_X = 32 - ez lesz az alapértéke LD DE ,VRAM_START+190*64+32 ; képernyő 190. sor, 32*2=64.pixel LD (SHIP_VRAM_POS), DE ; beállítjuk SHIP_VRAM_POS változóba JP PUT_SHIP_SPRITE         ; az űrhajó kirakása a képernyőre ;}

---

<!-- page:26 -->
;{MAIN_LOOP - a program főciklusa MAIN_LOOP LD A ,(JOY1_STATE)          ; A = joystick állapot-byte-ja CP JOY_RIGHT               ; jobbra irány lett nyomva? JP Z,MOVE_RIGHT            ; ha igen, ugrás a jobbra mozgatásra CP JOY_LEFT                ; balra irány lett nyomva? JP Z,MOVE_LEFT             ; ha igen, ugrás a balra mozgatásra JP MAIN_LOOP               ; vissza a főciklus elejére ;} ;{MOVE_RIGHT - az űrhajó mozgatása jobbra MOVE_RIGHT LD A ,(SHIP_X)              ; A = SHIP_X változó értéke CP 63-10 ; A = 63-10 -> a sprite 10 byte széles JP Z,MAIN_LOOP             ; ha igen, akkor nem tudunk tovább menni INC A ; A = A + 1 LD (SHIP_X), A ; az új értéket elmentjük a változóba LD HL ,(SHIP_VRAM_POS)      ; HL = SHIP_VRAM_POS INC HL ; HL = HL + 1 -> 1 byte-al elmozgatjuk LD (SHIP_VRAM_POS), HL ; az új értéket elmentjük a változóba JP PUT_SHIP_SPRITE ;} ;{MOVE_LEFT - az űrhajó mozgatása jobbra MOVE_LEFT LD A ,(SHIP_X)              ; A = SHIP_X változó értéke CP 0 ; A = 0 -> a képernyő bal szélén vagyunk? JP Z,MAIN_LOOP             ; ha igen, akkor nem tudunk tovább menni DEC A ; A = A - 1 LD (SHIP_X), A ; az új értéket elmentjük a változóba LD HL ,(SHIP_VRAM_POS)      ; HL = SHIP_VRAM_POS DEC HL ; HL = HL - 1 -> 1 byte-al elmozgatjuk LD (SHIP_VRAM_POS), HL ; az új értéket elmentjük a változóba ;} ;{PUT_SHIP_SPRITE - űrhajó sprite kirakása PUT_SHIP_SPRITE LD HL ,SHIP_SPRITE          ; HL = a sprite-unk memóriacíme INC HL ; lépés a következő byte-ra LD B ,( HL )                  ; B = a sprite magassága pixelsorokban LD IXL , B ; IXL = B -> azaz a sprite magassága INC HL ; lépés a következő byte-ra LD DE ,(SHIP_VRAM_POS)      ; DE = a sprite címe a VRAM-ban HALT ; megvárunk egy cursor-megszakítást PUT_SHIP_Y_ITER LD BC ,64 ; BC = 64 -> ennyi byte széles a képernyő LD A ,(SHIP_SPRITE)         ; A = a sprite szélessége byte-okban PUT_SHIP_X_ITER LDI ; egy byte sprite kirakása DEC A ; A = A - 1 JP NZ,PUT_SHIP_X_ITER      ; ha A nem nulla, akkor folytatjuk EX DE , HL ; DE <=> HL csere ADD HL , BC ; HL = HL + BC EX DE , HL ; DE <=> HL csere vissza DEC IXL ; IXL = IXL - 1 -> ennyi sort kell még kirakni JP NZ,PUT_SHIP_Y_ITER      ; ha IXL nem nulla, akkor még vannak sorok JP MAIN_LOOP               ; készen vagyunk, ugrás vissza a főciklusra ;} ;{SHIP_SPRITE 20x42 pixel (10x42 byte) SHIP_SPRITE DB 10,42 ;sprite width, height DB 0,0,0,0,1,2,0,0,0,0 DB 0,0,0,0,87,43,0,0,0,0 DB 0,0,0,0,87,43,0,0,0,0 DB 0,0,0,1,191,63,2,0,0,0 DB 0,0,0,1,191,63,2,0,0,0 DB 0,0,0,1,191,63,2,0,0,0 DB 0,0,0,1,191,63,2,0,0,0 DB 0,0,0,1,191,63,2,0,0,0 DB 0,0,0,1,191,63,2,0,0,0 DB 0,0,0,1,191,63,2,0,0,0 DB 0,0,0,1,42,0,2,0,0,0 DB 0,0,0,87,63,63,43,0,0,0 DB 0,0,0,87,63,63,43,0,0,0 DB 0,0,0,87,127,151,43,0,0,0 DB 0,0,0,85,127,151,2,0,0,0 DB 0,0,0,1,251,195,2,0,0,0 DB 0,0,0,1,251,195,2,0,0,0 DB 0,0,0,87,243,195,43,0,0,0 DB 0,0,1,191,243,195,63,2,0,0 DB 0,0,87,63,243,195,63,9,0,0 DB 0,1,238,63,63,63,63,12,2,0 DB 0,1,238,63,163,3,63,12,2,0 DB 0,87,204,63,63,63,63,12,3,0 DB 0,87,204,63,163,3,63,12,43,0 DB 0,87,204,63,63,63,63,12,43,0 DB 0,87,204,63,163,3,63,12,43,0 DB 0,3,3,3,2,1,3,3,3,0 DB 0,0,0,0,23,43,0,0,0,0 DB 0,0,0,1,63,63,2,0,0,0 DB 0,0,0,1,191,63,2,0,0,0 DB 0,0,0,1,183,63,2,0,0,0 DB 0,0,0,1,191,63,2,0,0,0

---

<!-- page:27 -->
DB 0,0,0,1,163,3,2,0,0,0 DB 0,0,0,87,63,63,43,0,0,0 DB 0,0,0,83,131,3,3,0,0,0 DB 0,0,0,1,191,63,2,0,0,0 DB 0,0,0,1,163,3,2,0,0,0 DB 0,0,0,0,23,43,0,0,0,0 DB 0,0,0,0,68,136,0,0,0,0 DB 0,0,0,0,204,204,0,0,0,0 DB 0,0,0,0,236,220,0,0,0,0 DB 0,0,0,0,84,168,0,0,0,0 ;} 

END ;A program vége

---

<!-- page:28 -->
## 8. „Igazi” sprite kirakó
A reklámszlogen úgy szól, hogy a _Coca-Cola_ az igazi, de nálunk most a **sprite** lesz az igazi :-) 

###### _De mitől igazi egy sprite?_
Attól, hogy azok a pixelei, amik nem alkotják a sprite rajzolatát, átlátszóak, így bármilyen háttérre kirakhatóak, a háttér nem kívánt kitakarása / letakarása nélkül. 

_A következő ábra 1. képén az átlátszó pixelek lilával vannak jelölve. A 2. képen az előző fejezetben bemutatott, nem átlátszó sprite kirakás látható, míg a 3. képen az „igazi”, átlátszó sprite kirakás:_ 

**_De hogyan tudjuk ezt az átlátszó kirakást megoldani?_** 

Legkézenfekvőbb megoldás, hogy azokat a pixeleket, amik átlátszóak, egyszerűen nem rakjuk ki a képernyőre és készen is vagyunk. Ezzel csak annyi a baj, hogy ehhez a TVC összes grafikus módjában bit szinten kellene megvizsgáljuk a sprite-unk minden egyes byte-ját, majd kirakni azokat a biteket, amik látszanak és kihagyni, amik nem. Ez egy járható út, csak éppen **_lassú_** . 

Ennél gyorsabb, ha készítünk egy maszkot a sprite-hoz, amiben a sprite átlátszó pixeleinek az összes bit-je **1** -es, viszont azok a pixelei, ahol a látható pontjai vannak, ott az összes bit **0** . _Ez miért jó?_ Mert ha ezt _logiai és_ sel ( **AND** ) rákeverjük a képernyőre, az letöröl minden pixelt, ahol a sprite látható részei vannak, hiszen ott a maszkban mindenhol **0** van, viszont érintetlenül hagy minden pixelt, ahol a sprite átlátszó, hiszen ott a maszkban mindenhol **1** van. Erre pedig _logikai vagy_ -gyal ( **OR** ) rá tudjuk keverni a sprite-ot, feltéve hogy az átlátszó helyeken **0** van a sprite-ban. **_Ezt bitenkénti művelet helyett byte-onként tudjuk elvégezni, ettől lesz gyorsabb._** 

_Íme a maszk és a maszkolt kirakás folyamata:_

---

<!-- page:29 -->
Ha mozgatni is szeretnénk a sprite-ot – márpedig többnyire ez így van –, akkor ennyi nem lesz elég még, mivel a sprite rajzolatát nem alkotó pixelek most nem jelennek meg, így azok nem is tudják törölni majd a sprite-unkat, ha elmozdítjuk, mint ahogy tették ezt az előző fejezetben, amikor egyszínű háttér előtt mozgattuk a sprite-ot. De hát az amúgy sem lenne jó most nekünk, hiszen nem egyszínű háttere szeretnénk a sprite-ot kitenni, ezért abba nem is szeretnénk beletörölni. 

###### _Akkor mi a megoldás a sprite mozgatásra?_
**1.** Kirakás előtt el kell menteni a sprite mögötti hátteret egy erre kijelölt memóriaterületre. 

**2. AND** művelettel letörölni a sprite helyét a maszkkal a képernyőn. 

**3. OR** művelettel „rákeverni” a sprite-ot a maszkkal előtörölt képernyőre. 

**0.** Ha elmozdítjuk a sprite-ot, akkor a korábbi pozícióba visszamásolni az elmentett hátterét az **1-3** lépések előtt. 

##### Raszter-megszakítás átállítása
A fenti módszer bár gyorsabb, mint az előtte felvetett elmélet, amikor is pixelenként vizsgáljuk, hogy átlátszó-e a sprite adott képpontja vagy sem, de azért a háttér visszarakással, új háttér elmentéssel, sprite maszkolt kirakással együtt mégsem annyira gyors, hogy akár egy átlagos sprite is ne villanhatna be attól, hogy a képernyő kirajzolás éppen akkor ér oda, amikor még csak visszatettük a sprite hátterét, de még nem rajzoltuk ki teljesen a sprite-ot az új pozícióba. Szóval a képernyő alsó pár sorától eltekintve, jó eséllyel mindenhol máshol villogni fog a sprite kirakás. Minél nagyobb a sprite, annál nagyobb az a terület a képernyőn, ahol villogni fog. A képernyő alján azért kisebb a villogás esélye, mivel alapértelmezetten felül, a képernyő tetején kezdődik a képernyő frissítése, így a képernyő aljára ér oda a legkésőbb, azaz ott áll rendelkezésre a legtöbb idő a sprite kirajzolására, mielőtt a raszter odaérne. 

_Így néz ki, amikor a raszter „belevág” a sprite kirakásba, mielőtt a teljes sprite-ot kiraktuk volna:_

---

<!-- page:30 -->
###### _Oké, és mit tudunk tenni a sprite kirakás villogása, a raszter „bevágása” ellen?_
Át tudjuk állítani a _raszter-megszakítás (cursor-megszakítás)_ kezdőcímét. Ha a kirakandó sprite alá, vagy még inkább a sprite kezdőpozíciójának címe _(VIDEORAM címe)_ alá állítjuk pár sorral a rasztermegszakítás kezdetét, akkor csaknem egy teljes képernyő-frissítésnyi idő áll majd rendelkezésünkre, hogy visszategyük a sprite hátterét, elmentsük az új pozícióból a hátteret és kirakjuk a sprite-ot az új képernyő pozícióba. Ez egészen nagy sprite-ok esetén is elegendő idő arra, hogy villogás mentesen meg tudjuk oldani a sprite kirakását. **_Ez az elmélet, de akkor lássuk a forráskódot!_** 

_A következő forráskód egy az egyben beilleszthető a_ **_TVC Studio_** _-ba és fordítható, futtatható, csak a_ **_CAS fájl létrehozása_** _opciót kell bepipálni._ 

; átlátszó sprite mozgatás háttér előtt ORG 6639 ; A program kezdőcíme ;{BASIC Header DB $0F,$0A,$0,$DD ; "10 PRINT" - basic token DB ' USR' ; " USR" DB $96 ; "(" DB '6659' ; "6659" DB $95,$FF ; ")" DS 0,0,0,0,0 ; 5 db 0, hogy 6659-nél kezdődjön a kód ;} JP INIT                ; <- ez lesz a 6659-es cím ;{Konstansok ; rendszerváltozók P_SAVE EQU 3 ; memória lapozás memória tükre MEM_PAGES_PORT EQU 2 ; memória lapozás beállítás portja GRAPH_MODE EQU $0B13 ; GRAPHICS rendszerváltozó GRAPHICS_MODE_PORT EQU 6 ; 0-1. bitek: graphics mode KEY_REPEAT_DELAY EQU 2917 ; Auto repeat késleltetés 20 ms-es egységekben JOY1_STATE EQU 2905 ; bill. mátrix 8.sor, ahol a joystick kérdezhető le ; Joystick irány bitek a mátrixban JOY_UP EQU 2 JOY_DOWN EQU 4 JOY_LEFT EQU 64 JOY_RIGHT EQU 32 ; CRTC 6845 CRTC_REG_PORT EQU $70 ; CRTC regiszter kiválasztó port CRTC_DATA_PORT EQU $71 ; CRTC regiszter adat port CRTC_CUR_START_CHAR EQU 10 ; CRTC cursor-megszakítás kezdő karakter a sorban CRTC_CUR_END_CHAR EQU 11 ; CRTC cursor-megszakítás befejező karakter CRTC_R_CUR_POS_H EQU 14 ; CRTC cursor-megszakítás poz. reg.felső byte CRTC_R_CUR_POS_L EQU 15 ; CRTC cursor-megszakítás poz. reg.alsó byte ; képernyővel kapcsolatos konstansok VRAM_START EQU $8000 ; a VIDEORAM kezdőcíme SCREEN_WIDTH EQU 64 ; ennyi byte széles a képernyősor SCREEN_HEIGHT EQU 240 ; ennyi sor magas a képernyő ; űrhajó sprite konstansok SHIP_SPR_WIDTH EQU 8 ; űrhajó sprite szélessége byte-okban SHIP_SPR_HEIGHT EQU 42 ; űrhajó sprite magassága pixelben ;} ;{Változók SHIP_X DB 0 ; űrhajó X (0-63) SHIP_Y DB 0 ; űrhajó Y (0-239) SHIP_VRAM_POS DW 0 ; űrhajó VRAM cím SHIP_BG_POS DW 0 ; az űrhajó háttere erről a címről lett elmentve SAVE_SP DW 0 ; StackPointer átmeneti mentésére ;} ;{Init - kezdőképernyő és változók alapbeállítása INIT LD A ,(GRAPH_MODE)      ; A = grafikus mód (ami egyben a VOLUME port) AND 255-2-1 ; töröljük az alsó 2 bitet OR 2 ; beállítjuk az alsó 2 biten a grafikus módot LD (GRAPH_MODE), A ; kiírjuk a grafikus módot tartalmazó byte-ok OUT (GRAPHICS_MODE_PORT), A ; majd kiküldjük a 6-os portra is LD A ,$50 ; A video memória belapozása a $8000-$0BFFF címre LD (P_SAVE), A ; érték beírása a P_SAVE rendszerváltozóba OUT (MEM_PAGES_PORT), A ; és kiküldése a portra LD A ,32 ; A = 32 LD (SHIP_X), A ; SHIP_X = 32 - ez lesz az alapértéke LD A ,100 ; A = 100

---

<!-- page:31 -->
|
 
 
 
 
|LD 
 LD 
 LD 
 LD 
 LD 
 CALL 
 CALL 
 CALL
 ;}|(SHIP_Y),A ;
 DE,VRAM_START+100*64+
(SHIP_VRAM_POS),DE ;
 HL,KEY_REPEAT_DELAY 
(HL),1 ;
FILL_BACKGROUND;
SAVE_SHIP_BG;
DRAW_SPRITE|SHIP_Y = 100 - ez lesz az alapértéke
32 ; képernyő 100. sor, 32*2=64. pixel
beállítjuk a változóba a kezdőértéknek
; keyboard delay címe
Auto repeat delay = 1 (azaz 20 ms)
kitesszük a háttér mintát
elmentjük az űrhajó hátterét
; az űrhajó kirakása a képernyőre|
|---|---|---|---|
|
MAIN_LOOP
 
 
 
 
 
 
|;{MA
 LD 
 CP 
 CALL 
 CP 
 CALL 
 CP 
 CALL 
 CP 
 CALL 
 JP 
 ;}|IN_LOOP - a program fő
 A,(JOY1_STATE);
JOY_UP;
Z,MOVE_UP;
JOY_DOWN 
Z,MOVE_DOWN;
JOY_RIGHT;
Z,MOVE_RIGHT;
JOY_LEFT 
Z,MOVE_LEFT;
MAIN_LOOP|ciklusa
A = a joystick állapot-byte-ja
fel irány lett nyomva?
ha igen, ugrás a felfelé mozgatásra
; lefelé irány lett nyomva?
ha igen, ugrás a lefelé mozgatásra
jobbra irány lett nyomva?
ha igen, ugrás a jobbra mozgatásra
; balra irány lett nyomva?
ha igen, ugrás a balra mozgatásra
; ugrás vissza a főciklus elejére|
|
MOVE_UP
 
 
|;{MO
 LD 
 CP 
 RET 
 DEC 
 DEC|VE_UP - az űrhajó mozg
 A,(SHIP_Y);
 0  
Z;
 A ;
 A ;|atása felelé
A = SHIP_Y változó értéke
; űrhajó a képernyő tetején van?
ha igen, akkor nem tudunk tovább menni jobbra

|
|
 
 
 
 
 
 
 
|DEC 
 DEC 
 LD 
 LD 
 LD 
 OR 
 SBC 
 LD 
 CALL 
 RET
 ;}|A ;
 A ;
(SHIP_Y),A ;
 HL,(SHIP_VRAM_POS);
 BC,4*SCREEN_WIDTH;
 A ;
 HL,BC ;
(SHIP_VRAM_POS),HL  
DRAW_SHIP;|A = A - 4
az új értéket elmentjük a változóba
HL = SHIP_VRAM_POS
BC = négy képernyő sornyi byte
Carry törlése a kivonáshoz
HL = egy sorral fentebbi pozíció
; az új értéket elmentjük a változóba
kitesszük az űrhajót háttérkezeléssel|
|
MOVE_DOWN
 
 
 
|;{MO
 LD 
 CP 
 RET 
 INC 
INC|VE_DOWN - az űrhajó mo
 A,(SHIP_Y);
SCREEN_HEIGHT-SHIP_SP
NC;
 A
A|zgatása lefelé
A = SHIP_Y változó értéke
R_HEIGHT; kint van a képernyőről?
ha igen, akkor nem tudunk tovább menni|
|
 
 
 
 
 
 
|
 INC 
 INC 
 LD 
 LD 
 LD 
 ADD 
 LD 
 CALL 
 RET
 ;}|
 A
 A ;
(SHIP_Y),A ;
 HL,(SHIP_VRAM_POS);
 BC,4*SCREEN_WIDTH;
 HL,BC  
(SHIP_VRAM_POS),HL  
DRAW_SHIP;|A = A + 4
az új értéket elmentjük a változóba
HL = SHIP_VRAM_POS
BC = négy képernyő sornyi byte
; HL = egy sorral lentebbi pozíció
; az új értéket elmentjük a változóba
kitesszük az űrhajót háttérkezeléssel|
|
MOVE_RIGHT
 
 
 
 
 
 
 
|;{MO
 LD 
 CP 
 RET 
 INC 
 LD 
 LD 
 INC 
 LD 
 CALL 
 RET
 ;}|VE_RIGHT - az űrhajó m
 A,(SHIP_X);
SCREEN_WIDTH-SHIP_SP
Z;
 A ;
(SHIP_X),A ;
 HL,(SHIP_VRAM_POS);
 HL ;
(SHIP_VRAM_POS),HL ;
DRAW_SHIP;|ozgatása jobbra
A = SHIP_X változó értéke
R_WIDTH; űrhajó a képernyő jobb szélén van?
ha igen, akkor nem tudunk tovább menni jobbra
A = A + 1
az új értéket elmentjük a változóba
HL = SHIP_VRAM_POS
HL = HL + 1->1 byte-al elmozgatjuk, ami 2 pixel
az új értéket elmentjük a változóba
kitesszük az űrhajót háttérkezeléssel|
|
MOVE_LEFT
 
 
 
 
 
 
 
 
 
DRAW_SHIP|;{MO
 LD 
 CP 
 RET 
 DEC 
 LD 
 LD 
 DEC 
 LD 
 CALL 
 RET
 ;}
 ;{DR
 CALL|VE_LEFT - az űrhajó mo
 A,(SHIP_X);
 0  
Z;
 A ;
(SHIP_X),A ;
 HL,(SHIP_VRAM_POS);
 HL ;
(SHIP_VRAM_POS),HL ;
DRAW_SHIP;
 
AW_SHIP - űrhajó kiraj
SET_CURSOR_IT;|zgatása balra
A = SHIP_X változó értéke
; A = 0 -> a képernyő bal szélén vagyunk?
ha igen, akkor nem tudunk tovább menni balra
A = A - 1
az új értéket elmentjük a változóba
HL = SHIP_VRAM_POS
HL = HL-1 -> 1 byte-al elmozgatjuk, ami 2 pixel
az új értéket elmentjük a változóba
kitesszük az űrhajót háttérkezeléssel
zolása háttér kezeléssel
raszter-megszakítás pozíció beállítása|

---

<!-- page:32 -->
|
 
 
 
 
|HALT 
 CALL 
 CALL 
 CALL 
 RET 
 ;}|;
RESTORE_SHIP_BG;
SAVE_SHIP_BG;
DRAW_SPRITE;
 ;|várunk egy raszter-megszakítást
visszarakjuk az űrhajó hátterét
elmentjük az új hátteret
kirakjuk az űrhajót
kész, vissza a hívóhoz|
|---|---|---|---|
|
DRAW_SPRITE
 
 
 
 
 
 
 DRAW_SPR_ITER
DRAW_SPR_LINE
 
 
 
 
 
 
 
 
 
 
 
 
 
|;{DR
 LD 
 LD 
 LD 
 DI 
 LD 
 LD 
 LD 
 LD 
 LD 
 AND 
 OR 
 LD 
 INC 
 INC 
 INC 
 DJNZ 
 ADD 
 DEC 
 JP 
 LD 
 EI 
 RET
;}|AW_SPRITE
 IX,SHIP_SPRITE
 DE,SHIP_MASK
 HL,(SHIP_VRAM_POS)
  
(SAVE_SP),SP  
 SP,SCREEN_WIDTH-SHIP
 C,SHIP_SPR_HEIGHT;
 B,SHIP_SPR_WIDTH 
 A,(DE) 
(HL) 
(IX+0) 
(HL),A  
 DE  
 HL  
 IX  
DRAW_SPR_LINE;
 HL,SP  
 C ;
NZ,DRAW_SPR_ITER 
 SP,(SAVE_SP) 
  
|; megszakítások tiltása, mivel SP-t használjuk
; SP regisztert elmentjük, mert használni fogjuk
_SPR_WIDTH; SP=SCREEN_WIDTH - a sprite szélesség
C  = sprite magassága pixelben
; B  = egy sornyi byte
; A  = sprite maszk aktuális byte-ja
; A  = "maszk byte" AND "képernyő byte"
; A  = A OR "sprite byte"
; kitesszük a képernyőre
; a következő sprite mask byte-ra léptetjük
; a következő képernyő byte-ra léptetjük
; a következő sprite byte-ra léptetjük
ha még nincs kész az egész sor, ugrás vissza
; HL = a következő sor címe a VIDEORAM-ban
sprite magasság ciklusszámláló csökkentése
; ha még kész az összes sor, ugrás
; SP regiszter visszaállítása az elmentett értékre
; megszakítások engedélyezése
|
|
 
 SAVE_SHIP_BG
 
 
 
SAVE_SHIP_BG_ITER
 
 
 
 
 
 
|
 ;{SA
 LD 
 LD 
 LD 
 LD 
 LD 
 LDI 
 LDI 
 LDI 
 LDI
 LDI
 LDI
LDI|
VE_SHIP_BG - sprite mö
 HL,(SHIP_VRAM_POS) 
(SHIP_BG_POS),HL  
 DE,SHIP_BG_PUFFER 
 A,SHIP_SPR_HEIGHT;
 BC,SCREEN_WIDTH 
 ;
 ;
 ;|
götti képernyőterület elmentése
; HL = innen kell menteni a sprite hátterét
; eltároljuk honnan lett a háttér lementve
; DE = sprite háttér puffer
A  = sprite magassága
; BC = SCREEN_WIDTH
annyi LDI kell, ahány byte széles a sprite
az LDIR 20 clocks az LDI vszint csak 16,
így sokat lehet nyerni az ismételt LDI-kel|
|
 
 
 
 
 
 
 
|
 LDI
 LDI
 LDI
 ADD 
 DEC 
 JP 
 RET 
 ;}|HL,BC  
 A ;
NZ,SAVE_SHIP_BG_ITER 
 ;|; HL = HL + (64 - "kirakott byte-ok")
csökkentjük a kiirandó sorok számát
; ha nincs kész az összes sort, vissza az elejére
vissza a hívóhoz|
|
RESTORE_SHIP_BG
 
 
RESTORE_BG_ITER
 
 
 
 
 
 
|;{RE
 LD 
 LD 
 LD 
 LD 
 LDI 
 LDI 
 LDI 
 LDI
 LDI
 LDI
LDI|STORE_SHIP_BG - sprite
 HL,SHIP_BG_PUFFER 
 DE,(SHIP_BG_POS) 
 A,SHIP_SPR_HEIGHT 
 BC,SCREEN_WIDTH 
 ;
 ;
 ;|elmentett hátterének visszarakás
; HL = elmentett háttér puffer címe
; DE = ahová vissza kell tenn a sprite hátterét
; A  = a sprite magassága pixelsorokban
; BC = SCREEN_WIDTH (64 byte egy képernyősor)
annyi LDI kell, ahány byte széles a sprite
az LDIR végrehajtása 20 clocks, az LDI csak 16,
így sokat lehet nyerni az ismételt LDI-kel|
|
 
 
 
 
 
 
 
 
 
|
 LDI
 LDI
 LDI
 EX 
 ADD 
 EX 
 DEC 
 JP 
 RET
}|DE,HL  
 HL,BC  
 DE,HL  
 A ;
NZ,RESTORE_BG_ITER|; HL <=> DE (csere)
; HL = HL + (64 - kirakott byte-ok)
; DE <=> HL
csökkentjük a kiirandó sorok számát
; ha még nincs kész, vissza az elejére|
|
 
SET_CURSOR_IT
 
 
 
 
 
 
|;
 ;{SE
 LD 
 ADD 
 LD 
 AND 
 LD 
 LD 
 SUB 
 LD|T_CURSOR_IT - képernyő
 A,(SHIP_Y);
 A,10  
 L,A  
 3 ;
 E,A ;
 A,L ;
 E ;
 L,A ;|cursor-megszakítás átállítása
A = SHIP_Y
; pár sort még hozzáadunk
; L = SHIP_Y + pár sor
1-2. bit kivételével mindet töröljük
E regiszterbe elmenjük
A = (SHIP_Y+pár sor)
A = (SHIP_Y+pár sor)-((SHIP_Y + pár sor) mod 4)
L = (SHIP_Y+pár sor)-((SHIP_Y + pár sor) mod 4)|

---

<!-- page:33 -->
|
|LD 
ADD|H,0  
HLHL|; H = 0
HL  HL * 2|
|---|---|---|---|
|
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
|
 ADD 
 ADD 
 ADD 
 INC 
 ; cu
 DI 
 LD 
 OUT 
 LD 
 OUT 
 LD 
 OUT 
 LD 
 OUT 
 ; ka
 LD 
 OUT 
 LD 
 OUT 
 LD 
 OUT 
 LD 
 OUT 
 EI 
 RET
 ;}|,  
 HL,HL ;
 HL,HL ;
 HL,HL ;
 HL ;
rsor-megszakítás pozíc
 ;
 A,CRTC_R_CUR_POS_H
(CRTC_REG_PORT),A ;
 A,H
(CRTC_DATA_PORT),A ;
 A,CRTC_R_CUR_POS_L
(CRTC_REG_PORT),A ;
 A,L
(CRTC_REG_PORT),A ;
raktersorban a kezdő-
 A,CRTC_CUR_START_CHAR
(CRTC_REG_PORT),A ;
 A,E ;
(CRTC_DATA_PORT),A  
 A,CRTC_CUR_END_CHAR
(CRTC_REG_PORT),A ;
 A,E ;
(CRTC_DATA_PORT),A ;
 ;
|=
HL = HL * 4
HL = HL * 8
HL = HL * 16 -> HL=16 * HL
1-el növeljük a HL-t
iójának beállítása
letiltjuk a megszakításokat
cursor-megszak.poz.felső byte reg.
kiszámolt felső byte kiküldése
cursor-megszak.poz.alsó byte reg.
kiszámolt alsó byte kiküldése
és befejező TV sor beállítása
 
kezdő TV sort beállító regiszerének kiválasztása
A = ((SHIP_Y+SPR_HEIGHT) / 4) művelet maradéka
; kiküldjük a portra
befejező TV sort beállító reg. kiválasztása
A = ((SHIP_Y+SPR_HEIGHT) / 4) művelet maradéka
ide is kiküldjük ugyanazt
engedélyezzük amegszakításokat
|
|
FILL_BACKGROUND
|;{FI
 LD 
LD|LL_BACKGROUND - négyze
 DE,VRAM_START
B30|trács háttér kirakása
B = ennyi sornyi hátteret rakunk ki|
|
FILL_BG_LINES
FILL_BG_ROW
|
 LD 
 PUSH
 PUSH|,  
 C,32 ;
 BC ;
 DE ;|
C = ennyi háttér sprite-ot rakunk ki egy sorba
BC-t eltesszük a stack-re
DE-t eltesszük a stack-re|
|
 
 
 PUT_BG_Y_ITER
|LD 
 LD 
 LD 
 LD 
 LD|
 HL,BG_TILE 
 B,8  
 IXL,B ;
 BC,64 ;
 A,2 ;|
; HL = a 32x64 pixeles űr textura
; B = a sprite magassága pixelsorokban
IXL = B -> azaz a sprite magassága
BC = 64 -> ennyi byte széles a képernyő
A = a sprite szélessége byte-okban|
|PUT_BG_X_ITER
|LDI 
|
 ;
|
1 byte kirakása
|
|
 
|DEC 
 JP 
 EX|A  
NZ,PUT_BG_X_ITER;
 DE,HL ;|A = A - 1
ha A nem nulla, akkor folytatjuk a ciklust
DE <=> HL csere|
|
|ADD 
|HL,BC ;
|HL = HL + BC
|
||EX|DE,HL|DE <=> HL csere vissza|
|
 
 
 
 
|DEC 
 JP 
 POP 
 INC 
 INC 
|
 IXL ;
NZ,PUT_BG_Y_ITER;
 DE  
 DE ;
 DE ;
|
IXL = IXL - 1 -> ennyi sort kell még kirakni
ha IXL még nem nulla, grás a ciklus elejére
; DE-t visszaállítjuk a stack-ről
2 byte széles egy háttér csempe, ezért
DE = DE + 2 -> a következő csempe címe
|
|
|POP 
|BC ;
|BC-t visszaállítjuk a stack-ről
|
|
 
 
|DEC 
 JP 
 LD 
EX|C ;
NZ,FILL_BG_ROW;
 A,B ;
DEHL|csökkentjük az egy sorba kirakandó háttércsempét
ha nem nulla, folytatjuk a kirakást
A = B -> elmentjük B regisztert
|
|
 
 
|
 LD 
 ADD 
|, 
 BC,7*SCREEN_WIDTH;
 HL,BC ;
|(csempemagasság - 1) * képernyőszélesség
ennyit adunk DE-hez, hogy a
|
||EX|DEHL|következő csempesor címére mutasson|
|
 
|
 LD 
DEC|,  
 B,A ;
B|
B értéke vissza A-ból
csökkentjük a kirakandó sorok számát|
|
 
 
|
 JP 
 RET 
 ;}|
NZ,FILL_BG_LINES;
 ;|
ha nem nulla, akkor folytatjuk a kirakást
vissza a hívóhoz|

;{SHIP_SPRITE és MASK - 16x42 pixel (8x42 byte) SHIP_SPRITE DB 0,0,0,1,2,0,0,0 DB 0,0,0,87,43,0,0,0 DB 0,0,0,87,43,0,0,0 DB 0,0,1,191,63,2,0,0 DB 0,0,1,191,63,2,0,0 DB 0,0,1,191,63,2,0,0 DB 0,0,1,191,63,2,0,0 DB 0,0,1,191,63,2,0,0 DB 0,0,1,191,63,2,0,0 DB 0,0,1,191,63,2,0,0 DB 0,0,1,42,0,2,0,0 DB 0,0,87,63,63,43,0,0 DB 0,0,87,63,63,43,0,0 DB 0,0,87,127,151,43,0,0 DB 0,0,85,127,151,2,0,0 DB 0,0,1,251,195,2,0,0 DB 0,0,1,251,195,2,0,0 DB 0,0,87,243,195,43,0,0 DB 0,1,191,243,195,63,2,0 DB 0,87,63,243,195,63,9,0 DB 1,238,63,63,63,63,12,2

---

<!-- page:34 -->
DB 1,238,63,163,3,63,12,2 DB 87,204,63,63,63,63,12,3 DB 87,204,63,163,3,63,12,43 DB 87,204,63,63,63,63,12,43 DB 87,204,63,163,3,63,12,43 DB 3,3,3,2,1,3,3,3 DB 0,0,0,23,43,0,0,0 DB 0,0,1,63,63,2,0,0 DB 0,0,1,191,63,2,0,0 DB 0,0,1,183,63,2,0,0 DB 0,0,1,191,63,2,0,0 DB 0,0,1,163,3,2,0,0 DB 0,0,87,63,63,43,0,0 DB 0,0,83,131,3,3,0,0 DB 0,0,1,191,63,2,0,0 DB 0,0,1,163,3,2,0,0 DB 0,0,0,23,43,0,0,0 DB 0,0,0,68,136,0,0,0 DB 0,0,0,204,204,0,0,0 DB 0,0,0,236,220,0,0,0 DB 0,0,0,84,168,0,0,0 SHIP_MASK DB 255,255,255,170,85,255,255,255 DB 255,255,255,0,0,255,255,255 DB 255,255,255,0,0,255,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,170,85,255,85,255,255 DB 255,255,0,0,0,0,255,255 DB 255,255,0,0,0,0,255,255 DB 255,255,0,0,0,0,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,0,0,0,0,255,255 DB 255,170,0,0,0,0,85,255 DB 255,0,0,0,0,0,0,255 DB 170,0,0,0,0,0,0,85 DB 170,0,0,0,0,0,0,85 DB 0,0,0,0,0,0,0,0 DB 0,0,0,0,0,0,0,0 DB 0,0,0,0,0,0,0,0 DB 0,0,0,0,0,0,0,0 DB 0,0,0,85,170,0,0,0 DB 255,255,255,0,0,255,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,0,0,0,0,255,255 DB 255,255,0,0,0,0,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,170,0,0,85,255,255 DB 255,255,255,0,0,255,255,255 DB 255,255,255,170,85,255,255,255 DB 255,255,255,0,0,255,255,255 DB 255,255,255,0,0,255,255,255 DB 255,255,255,170,85,255,255,255 ;} ;{BG_TILE - háttér csempe - 4x8 pixel (2x8 byte) BG_TILE DB 243,243 DB 243,243 DB 162,0 DB 162,0 DB 162,0 DB 162,0 DB 162,0 DB 162,0 ;} ;{SHIP_BG_PUFFER - űrhajó háttér elmentésének puffere SHIP_BG_PUFFER DS SHIP_SPR_WIDTH*SHIP_SPR_HEIGHT,0 ; puffer a sprite hátterének ;} 

END ;A program vége

---

<!-- page:35 -->
## 9. Tippek és trükkök sprite kirakáshoz
_Hamarosan jön ez is._

---

<!-- page:36 -->
## 10. Hangoskodjunk
A TVC hangképzési lehetőségei nagyon egyszerűek. Négy dolgot tudunk a hangkeltéssel kapcsolatosan vezérelni: 

1. szóljon-e hang vagy ne ( **SOUND** ) 

2. milyen hangmagasságú hang szólaljon meg ( **PITCH 0 - 4095** ) 

3. mekkora hangereje legyen a hangnak ( **VOLUME 0 - 15** ) 

4. mennyi ideig szóljon a hang (ez BASIC-ben a **DURATION 1 - nn** ) 

A 4. lehetőséget, a hangkitartás időtartamát, a BASIC-ben DURATION-ként ismert paramétert, gépi kódban magunknak kell vezérelni, a hangkeltés egyszerűsége miatt. 

Alapvetően minden hanggal kapcsolatos lehetőséget portokon keresztül érünk el. A **4** -es, **5** -ös és **6** - os port megfelelő bitjei végzik a hangkeltést. De nézzük sorban a felsorolt 4 lehetőséget, ami már tudjuk, hogy valójában csak három, mivel a negyediket magunknak kell megvalósítanunk. 

###### 1. Hangjel
Az **5-ös port 4. bitjén** ( _Hangjel_ ) keresztül tudjuk vezérelni, hogy szóljon-e hang, vagy sem. Ha szeretnénk egy hangot megszólaltatni, akkor fontos, hogy ez a bit **1-re** legyen állítva, azaz engedélyezve legyen a _hangjel_ . Viszont, ha el akarjuk hallgattatni az éppen szóló hangot, akár csak egy rövidebb szünet idejére, akkor ehhez elég ezt a bitet **0-ra** állítani. Egyszerű és gyors módszer. 

###### Hang IT
A 4. bit mellett ott van mindjárt az **5.** is, ami a _hang megszakítás_ ( _hang interrupt_ - _Hang IT_ ) engedélyezését és tiltását végzi. Ezt ajánlott tiltani. _Miért?_ Azért, mert ezt a BASIC használja a 4. funkcióra a hanggal kapcsolatban, azaz arra, hogy a megszólaltatott hang kitartásának idejét mérje a _hang megszakítás_ ( _Hang IT_ ) segítségével. A megszakítás minden 20 ezredmásodpercben _(20 ms)_ bekövetkezik - _pont ennyi 1 DURATION, nem véletlenül :)_ -, így nagyszerűen lehet vele időt mérni. De ez egyben azt is jelenti, hogy két megszakításunk lesz, egyik a cursor- vagy raszter-megszakítás, ami a képernyő frissítésének a kezdetét jelzi, a másik pedig a hang megszakítás. Na most, ha a sprite-kirakónkban HALT utasítással várunk egy megszakításra, akkor az egyszer a cursormegszakítás lesz, amire szükségünk is van, máskor meg a hang megszakítás, amire meg igazából semmi szükségünk nincs. **Így célszerű a Hang IT-t mindig letiltani, azaz az 5. bitre 0-át írni.**

---

<!-- page:37 -->
###### _Hogy néz ez ki a gyakorlatban?_
Mivel az **5-ös** port nem csak ezt a két bitet tartalmazza, ezt érdemes figyelembe vennünk, ha adatot küldünk ki rá. A 6. és 7. bitek a kazetta motorvezérlését végzik, az alsó négy bit pedig a hangmagasság (PITCH) felső 4 bitjét adják, amit nem mindig érdemes felülírnunk, mert később még jól jöhet, hogy az utoljára kiadott hang értéke van benne. Így, ha a _Hangjel_ vagy a _Hang IT_ biteket szeretnénk beállítani, akkor előbb érdemes az **5-ös** port aktuális értékét kiolvasni az azt tartalmazó rendszerváltozóból, ami a decimális **2834** -es memóriacímen található és gyakorlatilag az **_5-ös port tükörképe_** . Aztán ebből a kiolvasott byte-ból annyit bitet megváltoztatni, amennyire szükségünk van. 

LD A ,(2834) ; A regiszterbe betöltjük az 5-ös port tükrét AND 128+64 ; a felső 2. bit kivételével a többit töröljük OR 16 ; a 4. bitbe 1-et írva engedélyezzük a _Hangjel_ et LD (2834), A ; visszaírjuk a módosult értéket a rendszerváltozóba OUT (5), A ; és kiküldjük az értéket az 5-ös porta 

Persze ennyitől még semmi nem történik, ez csak a hang kiadásának előkészítése. Jöhet a második lépés, ahol a hangmagasságok állítjuk be. 

###### 2. Hangmagasság (PITCH)
A hangmagasságot a **4-es** és az **5-ös** porta kiküldött PITCH értékkel tudjuk beállítani. Ez ráadásul azonnal meg is szólal, ha a _Hangjel_ engedélyezve van. 

Tehát a **PITCH** értékét két porton keresztül tudjuk megadni, mivel egy portra, csak 1 byte, azaz 8 bit küldhető ki, ami 0 - 255 közötti szám ábrázolását teszi csak lehetővé, de a TVC **0 - 4095** közötti értékeket tud megszólaltatni. Ezt **12 biten** tudjuk ábrázolni, ezért van szükség a **4-es port 8 bitje** mellett az **5-ös port alsó 4 bitjére** is. 

Például a 4000-es PITCH értéket úgy tudjuk kiküldeni, hogy a 4-es portra kerül a 12 bit alsó 8 bitje, azaz 4000 - Int(4000 / 256) = **160** , míg az 5-ös portra a felső 4 bit, azaz Int(4000 / 256) = **15** 

_Íme a kód, ami megszólaltat egy hangot:_ 

LD HL ,2000 ; HL = PITCH értéke, ami most 2000 LD A , L ; A = PITCH alsó 8 bitje OUT (4), A ; kiküldjük a 4-es portra LD A ,(2834)     ; A = 5-ös port tükre AND 128+64+32+16 ; kinullázzuk az alsó 4 bitet **OR   16** ; Hangjel bit 1-esre állítása OR H ; majd "rákeverjük" a PITCH felső 4 bitjét LD (2834), A ; visszaírjuk a módosult értéket a rendszerváltozóba OUT (5), A ; és kiküldjük az 5-ös portra 

Persze ez csak akkor fog megszólalni, ha a **_Hangjel_** engedélyezve van az 1. pontban leírtak szerint. Ennek engedélyezését végzi el a pirossal írt sor, amire akkor nincs szükség, ha korábban a _Hangjel_ bit már bekapcsolásra került és menet közben nem kapcsoljuk ki, mondjuk két hang közötti szünet miatt.

---

<!-- page:38 -->
###### 3. Hangerő (VOLUME)
Még egy paramétert be tudunk állítani és ez a hangerő (VOLUME) avagy az _amplitúdó_ . Alapértelmezetten a hangerő a maximális értéken, **15** -ön áll, de sosem tudhatjuk, hogy mi történt a TVC-n mielőtt elindult a programunk, így azt célszerű mindig beállítani magunknak. 

A hangerőt a **6-os** porton keresztül tudjuk beállítani, a **2-5 biteken** . Mivel a hangerő **0 – 15** közötti értéket vehet fel, így 4 bit elegendő hozzá. 

Kicsit macerás a megfelelő bitmaszk összeállítása amiatt, hogy a 2-5 biteken kell megadnunk a hangerőt anélkül, hogy a többi bitet felülírnánk, de azért semmi extra. A 6-os port rendszerváltozóban levő tükörképét kiolvassuk a decimális **2835** memóriacímről és azt felhasználva készítjük el a megfelelő kiküldendő byte-ot. Íme a kód: 

LD A ,15 ; **A** regiszterbe betöltjük a kívánt **VOLUME** értéket, ez esetben **15** -öt SLA A ; mivel a porton a **2-5.** bitekre kell írni, ezért 1 bittel eltoljuk balra az értéket SLA A ; majd még 1 bittel, ezt követően a **2-5.** biteken lesz a **VOLUME** értéke LD L , A ; a két bittel balra eltolt hangerő értéket betöltjük az **L** regiszterbe LD A ,(2835)   ; kiolvassuk a **6** -os port tükrét a rendszerváltozóból AND 128+64+2+1 ; az alsó és felső két-két bithez nem nyúlunk, a **2-5.** biteket töröljük OR L ; **A** regiszterre **OR** -al "rákeverjük" a 2 bittel eltolt hangerőt az **L** regiszterből LD (2835), A ; visszaírjuk a módosult értéket a rendszerváltozóba OUT (6), A ; kiküldjük az eredményt a **6** -os portra és készen is vagyunk 

Ha a hanglejátszásunk egyenletes hangerőn történik, akkor elég egyszer beállítani a hangerőt. Azonban ha a hangeffekteknél a hangerő is számít, akkor azt a műveletet ennek megfelelő gyakorisággal kell elvégezni. 

###### 4. Hangkitartás (DURATION)
A fenti hangerő beállító kód után bemásolva a 2. pontban, a hangmagasságnál ismertetett kódot, ahol egy PITCH 2000 frekvenciájú hangot adunk ki, majd ebből a két kódocskából álló forrás lefordítva és lefuttatva a következő BASIC utasítást valósítjuk meg assemblyben: 

**SOUND PITCH 2000, VOLUME 15** 

Vagyis csak majdnem, ugyanis a mi assembly kódunk nemcsak, hogy kiadja a 2000-es frekvenciájú hangot 15-ös hangerőn, de az folyamatosan szólni is fog, amíg ki nem kapcsoljuk a TVC-t, vagy nem nyomunk egy _reset_ -et :) Bizony, mivel nekünk kell arról gondoskodnunk, hogy egy kiadott hang meddig szóljon és ha ezt nem tesszük meg, akkor az utoljára kiküldött hang folyamatosan szól a végtelenségig. Ez egyébként alapvetően egy jó dolog, mert ez azt jelenti, hogy amint kiküldtük a portra egy hangot, nincs vele több dolgunk se nekünk, se a TVC-nek mindaddig, amíg egy másik hangot nem szeretnénk

---

<!-- page:39 -->
kiadni, vagy kikapcsolni az éppen szóló hangot. Ez így elég CPU takarékos megoldás, szóval kezdjük el megkedvelni :) 

###### _De hogy tudjuk a hangot kikapcsolni?_
Ez nagyon egyszerű, a _Hangjel_ et kell letiltanunk. Ez pont ugyanaz a kód, amivel engedélyeztük, csak most 1-es helyett 0-ra állítjuk a megfelelő bitet. Így: 

LD A ,(2834) ; A regiszterbe betöltjük az 5-ös port tükrét AND 128+64 ; a felső 2. bit kivételével a többit töröljük, a **_Hangjelet is!_** LD (2834), A ;  visszaírjuk az értéket a rendszerváltozóba OUT (5), A ; és kiküldjük az értéket az 5-ös porta 

Na, akkor ezzel már nem fog örökre szólni a kiadott hang. Másoljuk be az előző két kódrészlet mögé közvetlenül és fordítsuk le. **_Majd próbáljuk is ki!_** Most meg annyi történik, hogy egy nagyon rövid időre megszólalt a hang, aztán semmi. **_Miért?_** Mert annyi ideig szólt a hang, amíg a TVC végrehajtotta az utasításokat és oda nem ért a hang kikapcsoláshoz. És ez gépi kódban elég gyorsan megtörténik. 

###### _Szóval valahogy időzítenünk kellene a hang kitartását._
Erre számos módszer van, de nekünk az lenne a szerencsés, hogy ha valami nagyon pontos időzítést tudnánk használni, ami lehetőleg a CPU-t se nagyon terheli le, szóval nem egy egy helyben toporgó ciklus, ami alatt semmi mást nem tudunk csinálni, így a játékunkat / programunkat se tudjuk futtatni. 

**I. megoldás** a **_rendszer timer_** lekérdezése. Ezt a decimális **2845** -ös memóriacímen találjuk és az a jó benne, hogy a **20 ms** -enként végrehajtott megszakítás automatikusan növeli eggyel, tehát óraként, vagy stopperként is lehet használni, ami a TVC bekapcsolásától számolja az eltelt 20 ms-ek számát. Ezzel csak az a baj, hogy mivel ez egy 16 bites cím, így **1311** másodpercenként (65536 * 20 / 1000) lenullázódik és újra kezdi a számolást, ami bekavarhat nekünk, ha nem figyelünk erre oda. 

**II. megoldás** , hogy megvárjuk a képernyőfrissítést, ami egy játék esetében amúgy is célszerű, és szintén **20 ms** -enként következik be. Ha elég gyors a kódunk _(márpedig illik annak lennie)_ , azaz egy főciklusa lefut egy képernyőfrissítés alatt, akkor a főciklusunkban valahol elhelyezett **HALT** megadja ezt a **20 ms** -es ütemet a hanglejátszás időzítéséhez. 

**III. megoldás** , hogy a rendszermegszítást végét átirányítjuk a saját megszakítás rutinunkra és az egész hang- és zenelejátszást ebben a megszakításrutinban futtatjuk, amit a TVC 20 ms-enként automatikusan meg fog hívni. A _TVC Boing Ball Demo_ ezt a megoldást alkalmazza, ha valakit érdekel, abban meg tudja nézni hogyan. 

De próbáljuk ki, hogy a kis programocskánkba tegyük be a hang kikapcsolás elé **5 darab HALT** utasítást, ami ugye azt jelenti, hogy 5*20 = **100 ms** -ig fog szólni a hangunk, ami még mindig csak **0,1** másodperc, de már egy jól hallható időtartam, mielőtt kikapcsolnánk. Ezzel az időzítés működik, mindenünk megvan, hogy hangot játszunk le TVC-n, akár egy zenét is.

---

<!-- page:40 -->
_Aki lusta volt a kódrészleteket a leírtak szerint összemásolni, annak itt van egyben az egyet prüttyenő kis programunk TVC Studio-ba bemásolható és fordítható változata:_ 

ORG 6639           ; A program kezdőcíme ;{BASIC Header DB $0F,$0A,$0,$DD ; "10 PRINT" - basic token DB ' USR'         ; " USR" DB $96            ; "(" DB '6659'         ; "6659" DB $95,$FF        ; ")" DS 0,0,0,0,0      ; 5 db 0, hogy 6659-nél kezdődjön a kód ;} ;{egy hang kiadása SOUND LD A ,15 ; A = VOLUME értéke SLA A ; 1 bittel eltoljuk balra az értéket SLA A ; majd még 1 bittel LD L , A ; L = a két bittel balra eltolt hangerő érték LD A ,(2835)       ; kiolvassuk a 6-os port tükrét AND 128+64+2+1 ; a 2-5. biteket töröljük OR L ; OR-al "rákeverjük" a 2 bittel eltolt hangerőt LD (2835), A ; visszaírjuk a rendszerváltozóba OUT (6), A ; kiküldjük az eredményt a 6-os portra ; PITCH 2000 LD HL ,2000 ; HL = PITCH értéke, ami most 2000 LD A , L ; A = PITCH alsó 8 bitje OUT (4), A ; kiküldjük a 4-es portra LD A ,(2834)       ; A = 5-ös port tükre AND 128+64+32+16 ; kinullázzuk az alsó 4 bitet OR 16 ; Hangjel bit 1-esre állítása OR H ; majd "rákeverjük" a PITCH felső 4 bitjét LD (2834), A ; visszaírjuk a rendszerváltozóba OUT (5), A ; és kiküldjük az 5-ös portra ; duration HALT ; várunk HALT ; 5 db HALT ; cursor-megszakítást HALT ; ezzel időzítve HALT ; a hangunkat 100 ms-el ; Hangjel ki LD A ,(2834)       ; A regiszterbe betöltjük az 5-ös port tükrét AND 128+64 ; a felső 2. bit kivételével a többit töröljük LD (2834), A ; visszaírjuk a rendszerváltozóba OUT (5), A ; és kiküldjük az értéket az 5-ös porta ;} RET ; visszatérünk BASIC-be END 

###### _Oké, prüttyenni már tudunk, de hogy lesz ebből zene?_
Úgy, hogy le kell szépen tárolni a „kottánkat”, majd azon végigmenve lejátszani azt. Ha egyenletes hangerőn játsszuk le a zenénket, akkor az adatokba a **PITCH** és **DURATION** értékeket elegendő felváltva megadni, majd mondjuk egy **0** értékkel jelezni, hogy a zene végére értünk. Ezt követően nincs más dolgunk, mint minden főciklusban – ami egy elhelyezett **HALT** utasítás esetén **20 ms** -enként lefut egyszer - egy hangot megszólaltatni vagy kitartani azt a hangot, amit utoljára megszólaltattunk és mellette vezérelhetjük a játékunkat is. Ha egy hang kitartási ideje lejárt, akkor kiolvassuk a „kottánkból” a következő hangot és megszólaltatjuk. Mindezt addig ismételjük, amíg a kotta végére nem értünk. A **4095** -ös PITCH érték szünet hangnak felel meg. 

_A következő forráskód egy az egyben beilleszthető a_ **_TVC Studio_** _-ba és fordítható, futtatható, csak a_ **_CAS fájl létrehozása_** _opciót kell bepipálni._ **_ESC_** _-re kilép a program BASIC-be._ 

; zenelejátszás példa ORG 6639 ; A program kezdőcíme ;{BASIC Header DB $0F,$0A,$0,$DD ; "10 PRINT" - basic token DB ' USR' ; " USR" DB $96 ; "(" DB '7000' ; "7000" DB $95,$FF ; ")" DS 346,$0 ; 346 db 0 ;}

---

<!-- page:41 -->
;{Konstansok SOUND_PORT_LO EQU 4 ; 0-7.bitek: sound PITCH alsó 8 bit SOUND_PORT_HI EQU 5 ; 0-3.bitek: sound PITCH felső 4 bit VOLUME_PORT EQU 6 ; 2-5.bitek: sound VOLUME portja PORT_5_MEM_MIRROR EQU 2834 ; a 5-ös port tükörképe a memóriában PORT_6_MEM_MIRROR EQU 2835 ; a 6-os port tükörképe a memóriában KEYBOARD_7 EQU 2904 ; bill. mátrix 7.sor KEY_ESC EQU 8 ; Esc gomb bitje a mátrixban ;} JP INIT ;{Változók MUSIC_POS DW 0 ; zene pozíció DURATION DB 0 ; hang kitartásából ennyi van hátra ;} ;{INIT INIT LD HL ,MUSIC LD (MUSIC_POS), HL ; MUSIC_POS-t a MUSIC elejére állítjuk CALL STOP_SOUND            ; hangjel kikapcsolása ; Hangerő beállítása LD A ,15 ; A = VOLUME értéke SLA A ; 1 bittel eltoljuk balra az értéket SLA A ; majd még 1 bittel LD L , A ; L = 2 bittel eltolt hangerő érték LD A ,(PORT_6_MEM_MIRROR) ; kiolvassuk a 6-os port tükrét AND 128+64+2+1 ; a 2-5. biteket töröljük OR L ; OR-al "hozzáadjuk" a hangerőt LD (PORT_6_MEM_MIRROR), A ; visszaírjuk a rendszerváltozóba OUT (VOLUME_PORT), A ; kiküldjük az eredményt a 6-os portra ;} ;{MAIN_LOOP - főciklus MAIN_LOOP HALT ; várakozás egy megszakításra ; Zene lejátszása LD A ,(DURATION)          ; A = hang kitartásból hátralevő idő OR A ; A = 0? JP NZ,SOUND_DURATION     ; még nem nulla, ugrás hangkitartásra ; következő hang a zenéből LD HL ,(MUSIC_POS)        ; HL = PITCH a kottából LD A ,( HL )                ; A = PITCH alsó byte a kottából LD E , A ; elrakjuk E regiszterbe INC HL LD A ,( HL )                ; A = PITCH felső byte a kottából LD D , A ; DE = PITCH INC HL LD A ,( HL )                ; A = DURATION a kottából LD (DURATION), A ; elmentjük a változóba INC HL ; átlépjük a DURATION adatokat INC HL ; HL a következő hangra mutat LD (MUSIC_POS), HL ; Music pozíció mentése ; Zene végére értünk vizsgálat OR A ; DURATION = 0? JP NZ,SOUND_OUT          ; ha nem, akkor kiadjuk a hangot CALL STOP_SOUND            ; ha igen, akkor vége a kottának ; ugrás vissza a Zene  elejére LD HL ,MUSIC LD (MUSIC_POS), HL ; MUSIC_POS = a zene eleje JP OTHER_CODE            ; ugrás a program további részére ; hang kiadása SOUND_OUT LD A , E ; A = PITCH alsó 8 bitje OUT (SOUND_PORT_LO), A ; kiküldjük a 4-es portra LD A ,(PORT_5_MEM_MIRROR) ; A = 5-ös port tükre AND 128+64+32 ; kinullázzuk az alsó 4 bitet OR 16 ; Hangjel bit 1-esre állítása OR D ; majd hozzáadjuk a PITCH felső 4 bitjét LD (PORT_5_MEM_MIRROR), A ; visszaírjuk a rendszerváltozóba OUT (SOUND_PORT_HI), A ; és kiküldjük az 5-ös portra JP OTHER_CODE            ; ugrás a program további részére ; hangkitartás időzítése SOUND_DURATION DEC A ; DURATION = DURATION - 1 LD (DURATION), A ; elmentjük a változóba ; ide írhatjuk a játékunk kódját OTHER_CODE NOP ; ESC gombra kilépés LD A ,(KEYBOARD_7)        ; A = keyboard mátrix 7 CP KEY_ESC               ; ESC-et nyomtak? JP Z,THE_END             ; ha igen, akkor ugrás a kilépésre JP MAIN_LOOP             ; vissza a főciklus elejére ;} ;{THE_END THE_END CALL STOP_SOUND            ; hangjel kikapcsolása RET ; visszatérünk BASIC-be ;}

---

<!-- page:42 -->
;{STOP_SOUND - HANGJEL tiltása STOP_SOUND LD A ,(PORT_5_MEM_MIRROR) ; A = 5-ös port tükre AND 128+64 ; töröljük a "HANGJEL" bitet LD (PORT_5_MEM_MIRROR), A ; visszaírjuk a rendszerváltozóba OUT (SOUND_PORT_HI), A ; majd kiküljük a portra RET ; vissza a hívóhoz ;} ;{MUSIC - a zenénk hangjai: PITCH, DURATION párok egymás után MUSIC DW 3349,10,3503,10,3349,10,3503,10,3598,20,4095,1,3598,20 DW 3349,10,3503,10,3349,10,3503,10,3598,20,4095,1,3598,20 DW 3723,10,3701,10,3652,10,3598,10,3537,20,3652,20 DW 3598,10,3537,10,3503,10,3431,10,3349,20,4095,1,3349,20 DW 4095,40 ; 4095 PITCH érték szünetet jelez DW 0,0 ; 0 DURATION érték jelzi a zene végét ;} END

---
