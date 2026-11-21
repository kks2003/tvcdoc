# TVC256k++ bővítőkártya – használat és programozás (assembly + TRSE)
## AI-tananyag: sprite-ok, overlay grafika, 256 kB + 8 MB memória, USB/flash/PSRAM/DSK file-kezelés, vSID hang, kártya-regiszterek és natív függvények

> **Cél.** Ez a dokumentum arra készült, hogy egy MI (vagy egy programozó) ennek alapján tudja **helyesen használni és programozni a TVC256k++ kártyát** a Videoton TV-Computeren (TVC). A hangsúly a **gépi kódú (Z80 assembly)** használaton van; ahol a források mutatják, a **TRSE Pascal** (`TVC256K.tru`) megfelelőjét is megadom.
> **Alapelv.** Minden állítás a lent felsorolt forrásokból származik. **Semmi nincs kitalálva.** Ahol valami bizonytalan, félreérthető vagy a források ellentmondanak egymásnak, ott `⚠` jelölés áll; az ellentmondásokat nem oldom fel találgatással, hanem a 15. fejezetben összegyűjtöm. Ahol valami nincs dokumentálva, azt kimondom.
> **Nyelv.** A leírás magyar; a regiszternevek (`REG_*`), függvénynevek és a kódok eredeti formájukban maradnak. Hexadecimális szám: `$80` (a forrás jelölése).
> **Stílus.** Az alap TVC-ről (Z80, lapozott memória, portok, RST 30H rendszerhívások) lásd a testvér-tananyagot: `TVC_Assembly_Programozas_AI_tananyag.md`; a TRSE-oldalról: `TVC_TRSE_Pascal_AI_tananyag.md` (6.6 fejezet: `TVC256K.tru`).


**Tartalom**

- 0. Forráskulcs és jelölések
- 1. Áttekintés
- 2. Fogalmak ([PDF] „Fogalmak”)
- 3. Bevezető – mit csinál az MCU ([PDF] „Bevezető”)
- 4. Memória ([PDF] „Memória”)
- 5. Grafika ([PDF] „Grafika”)
- 6. File kezelés ([PDF] „File kezelés”)
- 7. Programozás – IO portok ([PDF] „Programozás”, „IO PORTOK”, „Portok szerepe”)
- 8. Regiszterek ([PDF] „REGISZTEREK II.”)
- 9. TVC OS rendszer függvény hívások – RST $30 kiterjesztések ([PDF] „TVC OS rendszer fgv hívások”)
- 10. A `REG_FUNCTION_EXECUTE` függvény hívások ([PDF])
- 11. IO műveletek emulátor készítőknek – a `REG_USB_MSC_CMD` ($D6) ([PDF] „IO Műveletek emulátor készítőknek”)
- 12. TRSE: a `TVC256K.tru` unit API-ja ([HTML]; kompakt összefoglaló)
- 13. Példakódok gyűjteménye
- 14. Gyorsreferencia-kártya
- 15. Amit a forrás nem dokumentál / ellentmondások

---

## 0. Forráskulcs és jelölések

| Jelölés | Forrás (fájl a repóban) | Megjegyzés |
|---|---|---|
| **[PDF]** | `TVC256k-kártya-20261101.pdf` – Vass Sándor: „A TVC256k++ kártya használata, programozása”, 73 oldal, dátuma a címlapon 2026.10.17.; fájlnév szerint 2026.11.01.; a leírás a **v0.25 (vagy újabb) firmware**-re vonatkozik | **fő forrás**, magyar; a fejezetek ennek sorrendjét követik |
| **[HTML]** | `TVC256K_Help.html` – a `TVC256K.tru` TRSE unit generált API-referenciája (171 eljárás/függvény). Címe: „TVC256K TRSE Unit Dokumentáció & Kézikönyv (v0.24)”, fejléce: „Hivatalos Firmware v0.25 (2026.11.01)” | a 12. fejezet forrása |
| **[TRU]** | `TRSE/TVC256K.tru` – a unit forrása (fejléc: „Version: 2026.09.03 (Firmware v0.22 support)”) | **csak** ellenőrzésre / ellentmondások jelzésére, és ott idézem, ahol a [HTML]-ben nincs leírás; az idézett részeket `[TRU]`-val jelölöm |
| **[ASM]** | `ai_tananyag/TVC_Assembly_Programozas_AI_tananyag.md` | az alap-TVC assembly tananyag (stílus, rendszerhívások) |
| **[TRSE]** | `ai_tananyag/TVC_TRSE_Pascal_AI_tananyag.md` | 6.6 fejezet: `TVC256K.tru` rövid ismertetése |
| **[RST]** | `TVC_RST$30_kódok.pdf` | alap-TVC RST 30H kódlista – csak a 15. fejezet ütközés-észrevételéhez |

**Jelölések a szövegben**
- `⚠` = bizonytalan, félreérthető, vagy ellentmondás (részletek: 15. fejezet).
- „fgv” = függvény (a [PDF] rövidítése). „Gyors RAM” = fastRAM = az MCU belső 256 kB RAM-ja; „lassú RAM” = slowRAM = PSRAM (8 MB).
- A [PDF]-ben a paraméterek mellett zárójelben a **hossz byte-ban** áll, pl. `destination (3)`; a számok **little-endian** sorrendűek (az első byte a legkisebb helyiértékű).
- Az `IRGB` / `irgb` a TVC színkódolása (bit3 = Intenzitás, bit2 = Red, bit1 = Green, bit0 = Blue): 0 fekete, 1 sötétkék, 2 sötétzöld, stb. A [PDF] néhol `IRBG`-t ír (⚠ elírás, ld. 15. fejezet).

---

## 1. Áttekintés

### 1.1 Mi a TVC256k++ kártya?

A kártya a Videoton TV Computer 8 bites személyi számítógép képességeit hivatott jelentősen kibővíteni ([PDF] „Áttekintés”):

- **16 db sprite**
- **256×240 pixel felbontású karakteres és grafikus képernyő** (overlay a TVC képe fölött)
- **256 kB + 8 MB memória bővítő**
  - 32 kB-os RAM bővítőre nincs szükség, ne is használjunk mellette!
- **USB pendrive és egér kezelés**
- **DSK image file kezelés**
- **15 MB flash terület ROM drive-ként használva**
- **Korlátozott SID hangchip emuláció** (vSID)

A [PDF] a **v0.25 firmware verziójú (vagy az utáni)** kártya használatát ismerteti.

### 1.2 Kezdetek (használat programozás nélkül)

- Ha csak használni szeretnéd a kártyát: **bedugni a TVC felső, jobb szélső bővítő portjába**, majd bekapcsolni a gépet. Pendrive nem is kell, mert ilyenkor a **beépített flash drive**-ot használja a kártya.
- Beírod, hogy `LOAD`, a betöltődött `LAUNCHER.CAS` program segítségével kiválasztod az elindítandó `.CAS` file-t, RETURN-t nyomsz rá és – amennyiben nem autostartos a kiválasztott program – a `RUN` paranccsal futtatod.
- Ha szeretsz gépelni: az `EXT` parancsbővítővel kijelölni a megfelelő könyvtárat a flash drive-ról és onnan betölteni a kiválasztott játékot. BASIC promptból el kell indítani az `EXT` CLI-t:

```
EXT 0
CD GAMES
X
LOAD “fuss!”
```

- Az `EXT 0` parancsbővítő segítségével listázni is lehet a kiválasztott drive-ot, de akár drive-ot is váltani. A `HELP` parancs kiírja a lehetőségeket; ilyenkor érdemes `graphics 2` módban használni az `EXT` parancsbővítőt, mert a `HELP` szövege csak így fér el a képernyőn (a hagyományos `CTRL-P` működik).
- Az `EXT` parancsot **mindig azzal a sorszámmal kell paraméterezni, ami a felhasznált bővítő foglalat sorszáma**: jobbról balra hanyadik foglalatban vagyunk, **0-val kezdve** a számolást.

### 1.3 Fontos tudnivalók ([PDF] „Fontos tudnivalók”)

a) A kártyát **csak kikapcsolt TVC-be** szabad bedugni, onnan kihúzni. A pendrive-ot ki lehet húzni menet közben is, de óvatosan, mert az élcsatlakozó érzékeny.
b) A kártya **nem kezeli** azt a szituációt, amikor más IO kártya is szeretné használni az **EXTC** és az **EC0-3** vonalakat a felső bővítőben. Értsd: a TVC256k++ kártya mellé **ne rakj másik TVC256k++ vagy 2dfx kártyát**, mert a TVC256k++ kártya tönkremegy.
c) A kártya **memória bővítő is**. Más RAM bővítő modullal nem használható egyszerre, mert tönkremehetnek.
d) Az `EXT n` parancs hatására egy CLI nyílik meg. Az `n` paraméter mindig annak a foglalatnak a sorszáma, ahova a kártya be lett helyezve (jobbról balra, 0-3). A `HELP` parancs szöveges leírást ad a kártya használatáról – **angolul**.
e) A kártyának szüksége van a felső bővítő csatlakozókra kivezetett **/HSYNC, /VSYNC, BORDER és 6M25** jelekre. Ha a BORDER vagy a 6M25 jel nincs meg, akkor nagy valószínűséggel a TVC sem működik. A szerző 64k+ gépén a /HSYNC és a /VSYNC jel volt hibás (a C11 és a J22-es IC-k cseréjével orvosolta). Kompozit kábelen használja a gépét, semmi gond nem volt. A szerző véleménye: ha egy TVC egy RGB monitoron (ahol kell a /VSYNC és a /HSYNC jel) nem ad képet, valószínűleg a TVC256k++ kártya sem lesz üzemképes.

### 1.4 Firmware frissítés ([PDF])

1. Vedd ki a TVC-ből a kártyát.
2. Csatlakoztasd a PC-dhez a kártyán található **USB-C** (pici, kerekített) foglalaton keresztül. A PC-n valamilyen USB foglalatba kell dugni a kábelt.
3. Nyomd meg a kártyán a **BOOT** és a **RST** gombokat egyszerre (ha a kábel felül van, akkor a gombok alul: bal szélső és középső gomb).
4. Engedd fel a **RST (középső)** gombot – de csak azt!
5. Majd engedd fel a **BOOT (szélső)** gombot is.

Ekkor megjelenik egy új, hordozható drive a PC-n. Ide kell bemásolni a kedvenc file kezelővel a **`.uf2`** kiterjesztésű firmware állományt. A drive kisvártatva eltűnik a PC-ről, a firmware frissítés elkészült. Az új firmware verzióját TVC alól, EXT CLI-ben a **`ver`** paranccsal ellenőrizheted (programból: `REG_FW_VERSION_MAJOR` $C3 / `REG_FW_VERSION_MINOR` $C4).

---

## 2. Fogalmak ([PDF] „Fogalmak”)

| Fogalom | Jelentés |
|---|---|
| **RAM és ROM** | Mindkettő memóriát jelent; a RAM változtatható, a ROM nem változtatható (és kikapcsolás után is megőrzi tartalmát). |
| **P0..P3 lapok** | A Z80 64 kB-ot címez egyszerre. A TVC mérnökei a 64 kB-ot 4 db 16 kB-os tartományra, **lapra (page)** osztották; sorrendben **P0, P1, P2, P3**. A 32k gépekben csak az első két lap érhető el. |
| **U0..U3** | A TVC szakirodalomban a 64 kB RAM is 4 részre van osztva: **U0, U1, U2, U3**. |
| **/P2 és /P3 jel** | A TVC felső bővítőjére ki van vezetve a /P2 és /P3 jel (alacsony-aktív). A [PDF] szerint a TVC mérnökei itt „egy apró szemantikai hibát” követtek el: ezeknek **/U2 és /U3** nevet kellett volna kapniuk, mert azt jelzik az IO kártya felé, hogy az adott lapon a **TVC RAM területe van címezve**. Pl. a /P2 nem aktív, ha a TVC a $8000-as területre a videoRAM-ot lapozta be és a CPU a $8000-es címen lévő byte-ot címzi. |
| **Sprite** | A képernyőn megjelenített grafikai objektum, aminek pozíciója, kinézete független a háttértől, karakterektől és a többi sprite-tól. Gyári állapotában a TVC nem tud sprite-okat megjeleníteni. |
| **MCU** | Micro Controller Unit. A kártya központja egy **RP2350B** mikrokontroller (2 ARM mag, RAM, perifériák: DMA, PIO, timer, GPIO, flash). Az ezen futó program a **firmware**. |
| **Belső RAM / rendszer RAM** | A TVC saját RAM-ja. |
| **Gyors RAM** (fastRAM) | A kártya MCU-jának belső RAM-ja. Az innen belapozott terület gyorsan cserélhető, belapozva a Z80 közvetlenül eléri. |
| **Lassú RAM / PSRAM / slowRAM** | Az MCU-n kívüli Pseudo Static RAM: sokkal lassabban elérhető, cserébe jóval nagyobb. |

---

## 3. Bevezető – mit csinál az MCU ([PDF] „Bevezető”)

A kártya agya az RP2350B. Feladatai:

### 3.1 A Z80 CPU buszkezelése

a) **Memória-hozzáférés.** Amikor a Z80 memória hozzáférést kezdeményez, a TVC – az aktuális beállításoktól függően – jelezni tudja az IO kártyának, hogy RAM hozzáférés történik-e éppen a P2 vagy a P3 lapokon. A kártya ezt érzékeli és – szintén beállítástól függően – a saját belső RAM-jából ajánl fel memória területet a TVC számára.

b) **Kártya ROM.** Amikor a TVC a kártya ROM-ját olvassa (rendszer induláskor vagy rendszer függvények kezelésekor), a kártya az erre dedikált memória területét nyújtja; a TVC azt tudja olvasni, onnan utasításokat végrehajtani – mintha egy ROM chip lenne a kártyán. **Az IO ROM terület utolsó 2 kB-ja valójában RAM**, amit a kártya a saját rendszerváltozóinak használ; **ezt a területet felhasználói programoknak nem illik használnia**.

c) **IN/OUT.** Amikor a Z80 IN/OUT utasítást hajt végre a kártya slot-jának megfelelő port tartományban, a kártya ezeket „elfogja” és értelmezi: így lehet a kártya belső regisztereit változtatni. Érdekesség: a kártya érzékeli a **$00 portra írást (border szín)**, és a saját, **8 pixel széles (scroll miatti bővített) keretének** színét erre a színre állítja.

d) **RESET.** A TVC-n kétféle reset van:
- **warm (meleg) reset**: a gép alján lévő reset gomb egyszeri megnyomása; nem indul teljesen újra a gép, csak a kulcsfontosságú rendszerváltozók inicializálódnak újra, és üres képernyőt kapunk az OK prompttal;
- **cold (hideg) reset**: bekapcsoláskor, vagy ha gyors egymásutánban kétszer nyomjuk meg a reset gombot.

Mindkét esetben a Z80 reset lábát – és így a csatlakozó portban lévő vezetéket is – lehúzza a gomb. A kártya figyeli ezt a vonalat, de saját magának kell eldöntenie, hogy hideg vagy meleg reset történik. Bizonyos esetekben a meleg resetet nem lehet végrehajtani, ezért a TVC OS automatikusan hideg resetet hajt végre egyetlen gombnyomásra – **ezt a kártya egyáltalán nem érzékeli**. A dupla reset-lenyomást igen, de csak egy saját időzítőt néz („nem tudományos”, néha hibázik – ilyenkor meg kell ismételni a dupla gombnyomást): ha a reset gombot **1 másodpercen belül kétszer** megnyomjuk, az MCU **teljes reset ciklust** hajt végre.

Ha 1 másodpercen belül csak egyszer nyomunk gombot, a kártya **meleg resetet** hajt végre és csak:
- az aktív **videoMode-t visszaállítja 0-ra** (nincsenek a képernyőn grafikai elemek);
- **elrejti a sprite-okat**;
- a **képernyő magasságát visszaállítja 240-re**;
- a **képernyő eltolást alaphelyzetbe állítja, a bővített kereteket kikapcsolja**;
- **elcsendesíti a hangot** (a **#24-es vSID regiszterbe 0-t ír**).

> **Figyelem!** File-okat nem zárja be, lapozást nem változtat, gyors és lassú RAM tartalmát nem törli. **De vigyázat! A TVC minden resetkor használja az U2-t, azaz a memória tartalma ott változhat a TVC ROM miatt!**

### 3.2 A grafikai overlay kirajzolása

A kártya **minden esetben (a TVC felbontásától függetlenül) egy 256×240 felbontású képet rajzol a TVC képernyője fölé**. Ezen az overlay képen sprite-ok, karakterek és bitmap grafika jelenik meg. Az MCU a kivezetett **6.25 MHz-es órajel, a BORDER és a /HSYNC** jelek segítségével szinkronizál.

a) Ha a képernyő **magasságát csökkentettük** a CRTC regiszterekben, akkor a kártya 240-es magasságát is csökkenteni kell a **`REG_SCREEN_MAXY`** ($A9) regiszterrel.
b) Ha a képernyő **szélességét** csökkentjük a CRTC regiszterekkel, **a kártya nem fog helyesen működni**: a kártya elvárja, hogy legalább 256 megjeleníthető pont legyen a képernyőn (az ő felbontásában).

### 3.3 USB eszközök kezelése

A kártya limitált **USB Host** vezérlő. **Egyetlen USB eszközt** tud kezelni (**USB Hub-ot nem támogat**), ami lehet **pendrive** (FAT16/32, exFAT filerendszerrel, hosszú filenevekkel) vagy **USB egér**. Low- és high-speed USB eszközöket tud kezelni (USB 1.1). **USB-s gamepad-okat natívan nem támogat** (a szerző által kipróbáltak joystick-nak vallották magukat és 3 gamepad 3 féle képpen jelentette a gombokat/DPAD-et; ebbe az irányba nem indult el). Kerüljük a nagy áramfelvételű eszközöket (pl. telefon töltése): megterhelheti a TVC tápot és alaplapot.

### 3.4 Flash filerendszer

A modul **16 MB flash**-ából **~1 MB** van lefoglalva a kártya adatai (firmware) számára. A maradék **15 MB**-on egy **Flash file rendszer** van. A TVC innen tud file-okat olvasni, programokat betölteni. **Írásra, file-ok változtatására TVC-ből nincs lehetőség** (külső PC-ről igen).

### 3.5 Hanggenerálás (vSID)

A kártya egy **SID hangchipet emulál, limitált módon**: 3 hangcsatorna, csatornánként ADSR envelope, 4 féle hullámalak, ring moduláció, sync és a test bitek is implementálva vannak. Az emuláció neve **vSID** (virtual SID). A vSID **985337 Hz**-en fut (a PAL C64 985248 Hz-éhez képest kb. 0,01 % eltérés, így a C64-en használt frekvencia értékek nyugodtan használhatók). A hangot egy **1,3125 MHz-es PWM jel** állítja elő **16 bit felbontásban (2 db 8 bites PWM kimenet)**. Az egyes SID hangmintákat az MCU **41 kHz-cel** számítja ki. Mivel nem analóg jelről van szó, a kvantálásból adódóan előfordulhatnak hangbéli eltérések a valódi SID-hez képest. **A vSID nem törekszik a SID tökéletes emulációjára; a SID filterezés nincs megvalósítva.**

---

## 4. Memória ([PDF] „Memória”)

A TVC256k++ memória bővítő modul is: **4 fő memória területet** tud megosztani a TVC-vel.

| # | Terület | Méret | Lapozás | Megjegyzés |
|---|---|---|---|---|
| 1 | **Gyors RAM** (fastRAM) | **256 kB** | 16 kB-onként, **16 db lap** (0..15); a belapozás a parancs kiadásakor **azonnal** megtörténik | az MCU belső RAM-ja |
| 2 | **IO ROM** (a kártya ROM-ja) | **12 kB** | egyszerre csak **6 kB** van belapozva a 12 kB-ból (+2 kB RAM, ami nem lapozódik: 6+2 = **8 kB IO ROM terület**) | felhasználói programoknak nem igazán érdekes; ld. `REG_MEMORY_ROM_PAGE` $B7 |
| 3 | **Lassú RAM** (PSRAM) | **8 MB** | 16 kB-onként, **512 lap**; a lapozási regiszter **két byte-on** tárolódik; a belapozás **késleltetve** történik a kártya leterheltségétől függően | külső PSRAM IC; felejtő; nem párhuzamosan elérhető, sokkal lassabb, mint a Z80-nak elég lenne → a kijelölt 16 kB-ot használat előtt be kell másolni az MCU belső memóriájába |
| 4 | **Flash ROM** | **15 MB** | – | a mikrokontroller firmware melletti „maradék”; a TVC számára csak olvasható filerendszer: ez a **flash drive** |

A PSRAM-nak van egy különleges felhasználási módja: egy könyvtár tartalmát (file-okat) be lehet másolni ide egy pendrive-ról, és onnantól a TVC file műveletei ezeket a file-okat látják; az USB port pedig felszabadul (pl. egér kezeléshez). Ld. 6.3.

A fenti memóriaterületeket a TVC **csak akkor látja, ha a $02-es port is megfelelően be van állítva**: a RAM elérésekhez **U2 és/vagy U3 a megfelelő lapon**, az IO ROM eléréséhez pedig **EXT a 3. lapon** és a megfelelő kártya be kell legyen csatolva a **$03-as porton**.

### 4.1 U2 és U3 területek

- Az **U2 ($8000-$BFFF)** és az **U3 ($C000-$FFFF)** RAM területek helyére külső **gyors** és **lassú** RAM lapozható be.
- **Bekapcsolás után** az U2 és az U3 területeken a **4. és az 5. gyors RAM lap** érhető el (`REG_MEMORY_P2` = 4, `REG_MEMORY_P3` = 5 – a TVC már azt inicializálja, oda tölti a stack-et, stb.). Ebből következik, hogy **a 32 kB-os gépek bekapcsolás után rögtön 64k gépeknek látszanak**.
- A memóriabővítés **kikapcsolható**: ilyenkor **255 ($FF)** értéket kell írni a megfelelő regiszterbe (`REG_MEMORY_P2` / `REG_MEMORY_P3`), és így a **TVC saját RAM-ja** látszik (ha van).
- **BASIC esetén a lapváltás nem triviális**, mivel a BASIC stack az elérhető memória végén van; ha azt kilapozzuk, a BASIC program megromolhat. Teendő: a BASIC területet visszavenni a $7FFF végére (**`POKE 2842, 128`**) és kiadni egy **`NEW`** parancsot. Ilyenkor a BASIC nem használja a P2 lapot, és innentől azt kedvünkre lapozgathatjuk ki-be.
- A gyors memória **első 4 lapjának (az MCU első 4 lapjának) szerepe speciális**: a grafikai objektumok megjelenítéséhez a kártya **innen veszi az adatokat** (bitmap, font, sprite-ok képei, képernyő karakterei, színei). Bekapcsoláskor ide másolódik be a „mikulássapi”, a havas táj képe és a magyar ékezetes karakterekkel kibővített C16/plus4 font készlet. (Ld. még: a grafikus elemek forrása a gyors RAM első 128 kB-ja, 5.1.)

### 4.2 PSRAM (lassú RAM) belapozása

- A PSRAM (slow RAM) lap **kijelölésével elindul a belapozási folyamat**. Ha előtte másik lassú RAM lap volt belapozva, azt **először vissza kell másolni a PSRAM-ba**, majd utána a kijelöltet bemásolni az MCU belső RAM-jába.
- Erre a célra egy-egy külön lap van szánva az MCU belső RAM-jából: a **16. és a 17. lapok** (U2, ill. U3 esetén). Ezeket **nem lehet kézzel kijelölni**, de ha PSRAM van bemásolva, akkor az aktuális U2 vagy U3 lap regiszter (`REG_MEMORY_P2` / `REG_MEMORY_P3`) olvasásakor **16, illetve 17 (azaz $10 / $11)** értéket kapunk, attól függően, melyik területre lapoztuk be a PSRAM-ot.
- Ha U2-re PSRAM-ot lapoztunk, majd oda a **gyors RAM-ból** akarunk memóriát belapozni, **nem történik másolás**, a belapozás azonnal megtörténik.
- Ha ugyanide **ugyanazt a PSRAM lapot** akarjuk visszalapozni, akkor sem történik másolás, viszont **időbe telik, mire a megfelelő regiszter-értékek beállnak: ilyenkor sem azonnali a lapozás**. (Ezért hívja a szerző „slow”-nak.)
- A lapozás befejezését a `REG_MEMORY_MAP_8M_Px_LOW` visszaolvasásával lehet figyelni (ld. 8.4).

---

## 5. Grafika ([PDF] „Grafika”)

A TVC256k++ kártya a **sprite-ok** (fix, a háttérgrafikától független grafikai blokkok) megjelenítése miatt készült, de képes egyéb grafikai elemeket is megjeleníteni a TVC által generált kép fölött: **a TVC256k++ grafikája minden esetben a TVC képe fölött lesz látható.**

### 5.1 A képernyő

- A generált kép **256×240** méretű. A **magasság módosítható**: ha kisebbre vesszük, a kártya csak a beállításnak megfelelő számú sort számol és rajzol ki. Ennek akkor van jelentősége, amikor a CRTC-ben szűkebb képernyő magasság van beállítva (pl. a játéktér keskenyebb); ezt a CRTC beállítást a kártyának is követnie kell (`REG_SCREEN_MAXY` $A9).
- Az overlay képernyő **szélessége nem változtatható, fix 256 pixel**. Ha ettől eltér a CRTC beállítás, a kártya által rajzolt képernyő szét fog esni.
- A grafikus elemeket a kártya a **gyors RAM első 128 kB-jából ($00000 – $1FFFF)** veszi (többnyire, de van kivétel: ld. 5.6).

### 5.2 Videó módok (4 grafikus mód) – `REG_SCREEN_VIDEOMODE` $A0

| Mód | Név | Leírás |
|---|---|---|
| **0** | nincs grafika | A kártya ilyenkor csak a sprite-okat jeleníti meg – amennyiben azok engedélyezve vannak. |
| **1** | **2 színű karakteres képernyő** (1 szín + 1 átlátszó) | A kártya kétszínű fontkészletből veszi a karakterek képeit, a **screen RAM** területről a kirajzolandó karakterek kódjait, a **screenColorRAM** területről a karakterek színeit. |
| **2** | **16 színű karakteres képernyő** (15 szín + 1 átlátszó) | Ugyanúgy karakteres képernyő (screen RAM), de a font definíció komplexebb karakterképeket enged. |
| **3** | **16 színű bitmap képernyő** (256×240, 4 bit/pixel) | 256×240 pixeles kép a kijelölt memóriaterületről. |

**2 színű karakteres mód (mód 1)**
- Egy karakter **8×8 pixel**, képét **8 byte** határozza meg. Az **MSBit a karakterkép bal oldalán**, az LSBit a jobb oldalán jelenik meg (ahogyan a C= gépeken).
- Bekapcsolás után a font definíció a **$001000** címen kezdődik.
- A megjelenített karakter kiválasztása a **screen RAM**-ból történik: **32×30 byte** nagyságú terület (soronként 32 byte), bekapcsolás után a **$00400** címen kezdődik.
- A karakter színe a **screencolor RAM**-ból: mérete és felosztása megegyezik a screen RAM-éval; **minden byte alsó 4 bitje** jelöl ki egy színt **IRGB** sorrendben (0 fekete, 1 sötétkék, 2 sötétzöld, stb.).
- **256 különböző karakter** jeleníthető meg, a font definíció ezért 256×8 = **2 kB**; a screen RAM és a screencolor RAM is 32×30 = **960 byte** területet igényel.

**16 színű karakteres mód (mód 2)**
- Egy karakter ugyanúgy 8×8 pixel, de **mind a 64 pixel színét a fontdefiníció tartalmazza**. Egy sornyi (8 pixel) képét **4 egymás melletti byte** határozza meg: `IRGBIRGB IRGBIRGB IRGBIRGB IRGBIRGB`. **Az átlátszó pixelt a 0b1000 IRGB szín (azaz a 8-as szín) adja.**
- 4 byte/sor × 8 sor × 256 karakter = a 16 színű font mérete **4×8×256 = 8 kB**.

**16 színű bitmap mód (mód 3)**
- Egy pixelt egy **IRGB bitnégyes** (a [PDF] itt „IRBG”-t ír, ⚠) határoz meg, egy sor ezért **128 byte**; a bitmap a memóriában **32 kB**-ot foglal.
- A bekapcsolás utáni bitmap terület a **$08000** címre van állítva, ide másolódik be a havas táj. **Az átlátszó pixel a 0b1000 (8-as) szín.**
- Sor-/pixel-szerkezet a [PDF] alapján: egy byte két szomszédos pixelt tartalmaz (a Clear_bitmap_screen $88-cal tölt: „két egymás melletti pixelt állít átlátszóra”). Hogy a **felső vagy az alsó nibble** a bal oldali pixel-e, a [PDF] kifejezetten **nem mondja ki** ⚠.

**Alapértelmezett memória-elrendezés (induláskor, gyors RAM)**

| Elem | Alapcím | Regiszter (default) |
|---|---|---|
| font (2 színű: 2 kB) | $001000 | `REG_SCREEN_FONT_BASE_ADDR` $A3 = 2 |
| screen RAM (32×30) | $000400 | `REG_SCREEN_SCREEN_BASE_ADDR` $A1 = 1 |
| screen color RAM | $000800 | `REG_SCREEN_SCREEN_COLOR_BASE_ADDR` $A2 = 2 |
| bitmap (32 kB) | $008000 | `REG_SCREEN_BITMAP_BASE_ADDR` $A4 = 1 |
| sprite fázisok kezdete | $000000 | `REG_SPRITE_BASE_ADDR` $9E = 0 |

Induláskor a memóriában: a téli demókép a bitmap-területen (a szerző szerint AI-val generáltatta), a mikulássapka és a „VIDEOTON” betűk sprite-jai, valamint a C=/plus4 magyarított karakterkészlet.

### 5.3 Scroll

- A képernyő grafikájának eltolása **0–7 pixellel vízszintes és/vagy függőleges irányban** lehetséges (`REG_SCREEN_SCROLL_X` $A5, `REG_SCREEN_SCROLL_Y` $A6).
- Mivel a scrollozás új karakterek behozatalát jelenti, lehetőség van **8–8 pixel széles, bővített kerettel** eltakarni a képernyő alsó-felső, illetve oldalsó széleit (bit 7).
- A bővített keret színe alapból a **$00 portra írt keretszín**, de ez megváltoztatható a `REG_SCREEN_BORDER_COLOR` ($A7) írásával.
- A sprite-ok pozíciója a scroll által nem változik.

### 5.4 Sprite-ok

- A kártya **egy sorban 16 db sprite** megjelenítését teszi lehetővé. Egy sprite mindig **24×21 pixel** méretű. **Pixel duplázásra nincs lehetőség.**
- Egy sprite lehet **2 színű** (a színt az adott sprite szín-regisztere határozza meg: `REG_SPRITE_COLOR`) vagy **16 színű** (a pixelek színeit a sprite definíció határozza meg, IRGB nibble-ök). **Az átlátszó pixelt itt is a 0b1000 (8) „szín” jelenti.**
- **Pozíció.** A sprite-ok pozíciója a **(0;0)** ponton kezdődik: ez a bal felső sarokban van, a keret alatt. Ha egy sprite-ot ide pozicionálunk, abból semmi sem látszik. A **(24;21)** pont a látható (nem keret) képernyő bal felső sarka; az ide pozicionált sprite teljes képe látszik – amennyiben nincs bekapcsolva scroll miatti bővített keret. A képernyő jobb alsó sarka – alap beállításoknál – a **(279;260)**: ezen a pozíción a sprite-ból még éppen látszik a bal felső pixel. A **(280;261)** pozícióban a sprite a képernyő kerete alatt van teljes terjedelmében. A sprite-ok X és Y koordinátái nem férnek el 8 biten, ezért **16 biten** tárolódnak (nagy érték beállítható, de felesleges).
- **Előtér/háttér (foreground).** Egy sprite vagy a grafikai elemek előtt, vagy mögöttük rajzolódik ki. Ha a grafika mögött van, a sprite csak a grafika **transzparens pixelei „alatt”** látszhat. Ha előtte, a sprite nem transzparens pixelei kitakarják a mögötte lévő grafikát.
- **Sprite-ok egymás között.** A **nagyobb sorszámú sprite látszik előrébb**, az takarja ki a kisebb sorszámú sprite pixeleit – de csak akkor, ha a grafikához képest ugyanaz az elhelyezkedésük (előtér/háttér). Egy sprite, ami a grafika előtt jelenik meg, minden olyan sprite-ot takarni fog, ami a grafika mögött jelenik meg.
- **Kirajzolási sorrend egy sorban** (az MCU ebben a sorrendben számolja ki a pixeleket):
  1. a kirajzolandó sort üres (átlátszó) pixelekkel tölti fel;
  2. ráteszi azon sprite-ok pixeleit, melyek ebben a sorban láthatók és a **foreground flag 0**;
  3. ráteszi az adott sor képernyőn látható **grafikai elemeinek** pontjait (ha van ilyen);
  4. legvégül azon sprite-ok pixeleit, melyek láthatók és a **foreground flag 1**.
- **Alak (phase).** A megjelenített sprite alakját a sprite **phase regisztere** határozza meg. 2 színű üzemmódban a 24×21 pixelt **3×21 byte (63 byte)**, 16 színű üzemmódban **12×21 byte (252 byte)** méretű terület határozza meg; a fázisok **2 színű módban 64 byte-onként, 16 színű módban 256 byte-onként** követik egymást a memóriában (ahogy a video render engine elvárja), a `REG_SPRITE_BASE_ADDR` által kijelölt sprite címtől kezdődően. Bekapcsoláskor a sprite terület kezdete **$00000**.
  - Példa a [PDF]-ből: egy **kétszínű** sprite **2-es fázisát** a memória **$00080** területétől kezdődő **63 byte** határozza meg; egy **16 színű** sprite **2-es fázisa** a memória **$00200** területétől kezdődik.
- **Mind a 16 sprite külön-külön** ki-/bekapcsolható (enable), előtérbe/háttérbe állítható (foreground), 2 vagy 16 színű (colormode), más alakot mutathat (phase), és külön X és Y koordinátája van (16 bites regiszterek).
- Sprite-sprite és sprite-háttér ütközés-érzékelés és IRQ: ld. 8.2 (`$96`–`$9D`).

### 5.5 Kirajzolás és időzítés ([PDF] „A kirajzolás”)

A [PDF] az időzítéseket a **kirajzoló raszter sugárnak** megfelelően írja le: amikor azt írja, hogy valaminek a képernyő kezdete előtt kell megtörténnie, akkor a számolásnak akkor kell megtörténnie, amikor a rasztersugár még a **keretet** rajzolja, a képernyő kirajzolása előtt.

- Az MCU az ún. **PIO** modult használja a képernyőre rajzoláshoz: az egyik ARM mag az overlay képernyősorokat állítja elő, majd egy belső DMA csatorna segítségével a PIO a 6,25 MHz-es órajel, a BORDER és a HSYNC jelekkel szinkronban beállítja az overlay grafika megjelenítésére alkalmas **5 vezérlőjelet** a felső csatlakozóban: **/EXTC, EC0, EC1, EC2, EC3**.
- Minden pixel **1 byte** (`---eirgb` alakban, ahol `e` az /ENABLE bit – kell-e rajzolni pixelt –, `irgb` a szín). Mire a rasztersugár elkezdi kirajzolni a képernyő pixeleit, a pixeladatoknak készen kell lenniük.
- Általánosságban: az **N. képernyősort az N-1. sor kezdetén** (amikor a bal oldali keret véget ér és kezdődik a képernyő) kezdi kiszámolni az ARM mag. **Az N. sorban megjelenítendő objektumok attribútumainak az N-1. sor bal oldali keret vége előtt be kell lenniük állítva.** Ha a sprite-ok adatait vagy a karaktereket csak az N-1. sorban állítjuk be (a bal oldali keret után), azok hatása az N. sorban nem fog látszani (vagy csak töredékesen).
- A PIO programjának teljes képernyősorra van szüksége, ezért az ARM mag képernyősorokat számol, nem különálló pixeleket.
- A kártya a **0–20. képernyősorokat nem számolja**. Az **első látható sort, a 21. képernyősort** közvetlenül a **HSYNC jel vége után** számolja ki (azaz a felső keret kezdetekor). Ha valamit az első látható képernyősorban szeretnénk megjeleníteni, azt még a HSYNC jel előtt be kell állítani (mondjuk az alsó keret kezdetekor).
- A **22. sortól** igaz az N-1-es gondolatmenet: a 22. sorban (a képernyő 2. látható rasztersorában) a megjelenítendő elemek attribútumai már be kell legyenek állítva, amikor az első látható képernyősor elkezdődik kirajzolódni.
- Ugyanezért, ha a keretszínt a **$00 portra írással** állítjuk, a bővített keret színe **nem abban a sorban fog megváltozni**, ahol a $00 portra írtunk, hiszen az adott sor képernyő-adatai már készen vannak, és a hardver egy belső bufferből éppen jeleníti meg azokat.
- `REG_SCREEN_Y` ($A8) a belső sorszámot adja (csak debug célokra); ld. 8.3.

### 5.6 „Furcsa kivételek” – font és sprite címzés ([PDF])

- A **fontkészlet és a sprite alakok kezdőcíme** a memórián belül úgy választható ki, hogy a 2 színű üzemmódban egész számúan elférjen a 128 kB-ban, az első 8 lapon, átfedések nélkül.
- A **fontkészlet kezdőcíme 2 kB-onként** választható ki (a 16 színű fontok esetén is), így **64 különböző érték** állítható be (`REG_SCREEN_FONT_BASE_ADDR`). **Ha viszont a font kezdőcíme $3F-re van állítva** (ez a **$1F800** font kezdőcímet jelenti a memóriában) **és 16 színű font video üzemmódra kapcsolunk, akkor a fontkészlet az $1F800–$21800 területről lesz felhasználva** (tehát a 128 kB-os határ fölé is átnyúlik; ⚠ a [PDF] máshol azt írja, hogy a grafikus elemeket „többnyire” az első 128 kB-ból veszi).
- A **különböző 16 színű fontkészletek egymással átlapolódhatnak.**
- A sprite-ok címe: $00000, $04000, stb. (`REG_SPRITE_BASE_ADDR` 0..7). A kártya **256 különböző fázist** tud megjeleníteni; 64 byte-tal számolva ez pont egy lapnyi, $4000 nagyságú terület.
- Ha úgy állítjuk be a kártyát, hogy a sprite képadatait a **7. lapról** olvassa be, és **16 színű sprite-okat** mutatunk, akkor a fázis regisztert **256-tal kell szorozni**, így a sprite-ok a **$01C000–$02C000** (gyorsRAM) tartományból kerülnek kirajzolásra (⚠ ez is túlnyúlik a 128 kB-on).

---

## 6. File kezelés ([PDF] „File kezelés”)

A kártya négy meghajtót (drive-ot) használ: **USB drive**, **slowRAM (PSRAM) drive**, **flash drive** és **.dsk (vagy .img) disk image-et DSK Drive-ként**.

- A TVC OS csak **legfeljebb 15 karakter hosszú filenevet** kezel; ha mi magunk hozunk létre file-okat USB-n vagy flash drive-on, érdemes erre odafigyelni. Van mód hosszú nevű file-ok betöltésére is, de akkor **az első 15 karakter nem egyezhet más file nevével**: betöltéskor használni kell a **`*`** karaktert. Ezt a trükköt használja a LAUNCHER is, ha a betöltendő file neve túl hosszú.
- **Minden diszken az elérési út és a file név hosszának összege maximum 255 karakter** lehet.

Drive azonosítók (`REG_DRIVE_SELECT` $C5): **0 = USB**, **1 = PSRAM**, **2 = Flash**, **3 = DSK**.

| Drive | Kód | Írható? | Egyéb |
|---|---|---|---|
| USB pendrive | 0 | igen (R/W) | FAT16/32/exFAT; hosszú filenevek; alkönyvtárak |
| PSRAM (slowRAM) drive | 1 | igen (R/W) | **kisbetűs filenevek**; csak hard resetre (vagy kikapcsolásra) veszti el a tartalmát |
| Flash drive | 2 | **csak olvasható** | **kisbetűs filenevek**; 15 MB |
| DSK drive | 3 | igen – de lásd lent | csak felmountolt `.dsk` után; FAT filerendszer kell |

### 6.1 USB drive

- USB pendrive-ot csatlakoztatva a kártyához, az képes arról file-okat beolvasni, vagy azon file-okat létrehozni, programokat betölteni vagy kimenteni. **Írható drive**: file-okat menthetünk rá, könyvtárakat hozhatunk létre rajta.
- Ha **pendrive be van dugva és úgy kapcsoljuk be a TVC-t, a kijelölt drive az USB drive lesz**: minden file művelet az USB drive-ra irányul.
- Az aktuálisan kiválasztott drive-ot az EXT parancsértelmező **`DS`** parancsa mondja meg, és ugyanezen parancs helyes paraméterezésével lehet bármikor drive-ot váltani. Pl.: `DS U`.
- Kerüljük a nagy áramfelvételű USB eszközöket (az USB port USB egér és pendrive használatára készült).

### 6.2 SlowRAM avagy PSRAM drive

- A pendrive-ról **egy teljes könyvtár tartalmát** be lehet tölteni és elraktározni a kártya PSRAM-jában. A 8 MB-os PSRAM kikapcsolásig megőrzi az adatot. A PSRAM drive szintén írható/olvasható, mint az USB drive (csak **hard resetre** veszti el a rajta tárolt filerendszert).
- Tartalma kilistázható az EXT CLI segítségével, onnan `.cas` file-t be lehet tölteni. Ez a funkció lehetőséget biztosít arra, hogy az **utántöltős játékok is tudjanak egeret használni** (kiváló példa: Lemmings) – mert az USB port felszabadul.
- A gyorsítótárazás **háromféleképpen** történhet:
  1. Ha a kártya és a TVC pendrive-val csatlakoztatva indul, és a pendrive filerendszerének **gyökerében található egy `auto256k.tvc` nevű file**, aminek a tartalma egy, a pendrive-on lévő **könyvtár** (neve), akkor annak tartalma a gép induláskor automatikusan betöltődik.
  2. Az EXT CLI-ben az **`LCDSR`** parancs hatására az aktuális könyvtár tartalma betöltődik. Ha korábban más könyvtár volt gyorsítótárazva, az elvész, felülíródik.
  3. Programból: van erre dedikált natív függvényhívás (`Copy_dir_to_psram` $0F, ld. 10.2).
- A `DS` paranccsal **nem válthatunk slowRAM-ra, amíg nem töltöttünk be oda egy könyvtárat** (vagy nem hoztunk rajta létre filerendszert a hardreset – vagy bekapcsolás – óta).
- Az `auto256k.tvc` file-t a kártya el is tudja készíteni az EXT CLI-ben az **`MKAUTO`** paranccsal: az aktuális könyvtár elérésével jön létre a file a csatlakoztatott pendrive gyökérkönyvtárában. **Figyelem: ha a file már létezett, felülíródik.**

### 6.3 Flash drive

- A kártyára forrasztott fekete modulon található **16 MB-os flash IC**, ami gyakorlatilag ROM-ként funkcionál. Ebből **1 MB-ot az MCU használ** (a kártya firmware-e), a maradék **15 MB**-on egy **csak olvasható fájlrendszer** van, játékokkal, demokkal, felhasználói programokkal. Kiválasztása: **`DS F`**.
- Ha a TVC-t úgy kapcsoljuk be, hogy a kártyában **nincs pendrive**, akkor ez lesz a kiválasztott drive induláskor.

**A flash drive otthoni feltöltése** ([PDF]). A flash írása lassú, működés közben a kártyának túl sok dolga van ahhoz, hogy egy-egy blokk írásának idejére leálljon; a TVC nem tudja írni a flash tartalmat, de otthoni körülmények között újraírható a meghajtó. A tartalmat egy könyvtárból kiindulva kell összeállítani (**csak kisbetűs file- és könyvtárneveket használjunk!**) alkönyvtárakkal együtt, és kiírni a modul flash chipjére a megfelelő címtől kezdve:

1. github-ról (a [PDF] idején: `https://github.com/raspberrypi/pico-sdk-tools/releases/tag/v2.2.0-3`) beszerezni az ingyenes **picotool** PC-s (OS-nek megfelelő) változatát (windows alá a `picotool-xxxx-win.zip`).
2. github-ról beszerezni a **little-fs python** csomagot (python telepítése, virtual environment, `pip install littlefs-python`). Ezen lépések részletezése nem feladata a [PDF]-nek.
3. A little-fs tool-lal elkészíteni az image file-t:
   ```
   littlefs-python create -v --block-size 4096 --fs-size 15MB flash-root my-flash.bin
   ```
   A `flash-root` directory alatti file-ok kerülnek a flash drive-ba; a `block-size` és az `fs-size` paraméterek **kötelező értékek**. Minden file neve kisbetűs legyen (vagy egyenként átnevezzük őket, vagy „megpatkoljuk” a python programot). A github-ra feltöltött forráslistában megtalálható a **módosított littlefs-python csomag** is.
4. A PC-t összekötni a kártyával (amit kiveszünk a TVC-ből) a modul USB-C csatlakozóján, és **boot módba** helyezni (alul a BOOT és a RST gombokat lenyomjuk, a **RST gombot engedjük fel először**, majd a BOOT-ot).
5. A picotool-lal feltölteni az image file-t:
   ```
   picotool load my-flash.bin -t bin -o 0x10100000
   ```
   Kb. **3–5 perc**.

### 6.4 DSK Drive

- A DSK Drive **mindig egy létező `.dsk` image file felmountolása után** érhető el. **Írható és olvasható**: file-okat, könyvtárakat lehet rajta létrehozni, átnevezni, törölni. (⚠ A [PDF] file műveleteknél lábjegyzetben megszorítja: a DSK drive csak akkor írható, ha a **forrás file vagy USB, vagy PSRAM drive-on van**; a [HTML]-ben a `MountDSK` leírása „csak olvasható DSK meghajtó”-t mond – ld. 15. fejezet.)
- A `.dsk` image-nek – hasonlóan a pendrive-hoz – **FAT filerendszerrel** kell rendelkeznie.
- A felcsatolt DSK drive **lecsatolható** (unmount); ezt mindenképp meg kell tenni, ha másik `.dsk` file-t akarunk felmountolni.
- Fel-/lecsatolás háromféleképpen: az **EXT CLI** parancssorból; **TVC OS hívással** (`MOUNT DSK` $5F / `UNMOUNT DSK` $DF, ld. 9); **TVC256k++ natív függvényhívással** (`Mount DSK` $92 / `Unmount DSK` $93, ld. 10.7).

### 6.5 LOAD

- Programot a `LOAD` paranccsal lehet betölteni. A `.cas` kiterjesztést nem muszáj megadni – sőt, a TVC BASIC sajátossága miatt a stringet sem kell lezárni. Ez egy teljesen valid parancs:

```
LOAD “bobkiraly
```

  Hatására a kártya megkeresi az **aktív drive-on a `bobkiraly.cas` nevű file-t a jelenlegi aktív könyvtárban**, és ha van ilyen, betöltődik.
- Egész filenevet is megadhatunk, **teljes útvonallal**:

```
LOAD “/games/bobkiraly.cas”
```

  Mivel a kártya **nem vált be a megadott könyvtárba**, ez pl. **utántöltős játékoknál nem jó gyakorlat**, azok így nem fognak működni.
- A file név végén használható a **`*`** jel, ekkor nem kell kiírni, hogy `bobkiraly.cas`, elég:

```
LOAD “bob*
```

  Vigyázat: ha az adott könyvtárban van másik file is, ami úgy kezdődik, hogy `bob`, de nem `.cas` kiterjesztésű, a betöltés elhasalhat (ha a katalógusban előrébb van, mint a `bobkiraly.cas`). Ha van másik `.cas` file, ami szintén `bob`-bal kezdődik, előfordulhat, hogy a LOAD azt a file-t találja meg először.
- Ez a formátum **csak könyvtárak nélkül** működik, az aktív könyvtáron belül. A

```
LOAD “games/bob*”
```

  parancs **nem működik pendrive-ról (és felmountolt .DSK-ről); PSRAM és Flash drive esetében viszont igen.**
- Ha a `LOAD` után **nem írunk semmit**, a kártya az aktuális drive aktuális könyvtárából beolvassa az **első `.cas` file-t**, amit csak talál (ha talál).
- Bekapcsoláskor, **pendrive nélkül** a kártya megpróbálja inicializálni a flash drive-ot; ha sikerül, a flash drive lesz az aktív. Egy ilyenkor kiadott `LOAD` betölti a flash drive gyökerében található első programot, ami jelenleg **`launcher.cas`**. Ha van pendrive a kártyába dugva, az **USB drive** lesz aktív bekapcsolás után.

### 6.6 SAVE

- Programokat a `SAVE` paranccsal lehet kimenteni, de **a flash drive nem írható**. A filenévhez nem kell kiterjesztést írni, a kártya automatikusan hozzáilleszti a **`.cas`** kiterjesztést.
- Már létező file felülírásához a filenevet a **`@`** karakterrel kell kezdeni. Pl.:

```
SAVE”@bobkiraly”
```

### 6.7 Könyvtárak

- Mind a négy drive támogat alkönyvtárakat. Bejárásukra, az aktív könyvtár megváltoztatására az **EXT kiterjesztett parancsértelmezőben** van lehetőség: **`CD`**, **`PWD`**, **`MKDIR`**, **`DELETE`** parancsokkal lehet aktív könyvtárat választani, lekérdezni az aktív könyvtárat, létrehozni és törölni könyvtárat.
- **BASIC-ből nincs lehetőség** ezen műveletek végrehajtására; viszont van rá **TVC OS függvény** (9. fejezet) és a kártya **natív függvényei** (10.7) is lehetőséget biztosítanak erre.

### 6.8 Az EXT CLI parancsai – amik a [PDF]-ben szerepelnek

`CD`, `PWD`, `MKDIR`, `DELETE`, `DS` (drive kiválasztás: `DS U` = USB, `DS F` = flash; a PSRAM/DSK betűjele a [PDF]-ben nincs megadva ⚠), `LCDSR` (az aktuális könyvtár bemásolása a PSRAM-ba), `MKAUTO` (`auto256k.tvc` létrehozása), `HELP` (angol szöveg), `ver` (firmware verzió), `X` (kilépés az EXT CLI-ből – a [PDF] példájában szerepel, magyarázat nélkül ⚠), „felmountolás/lecsatolás” parancsok (nevük nincs megadva ⚠), `EXT 0` (a CLI megnyitása a 0. foglalatban lévő kártyára). Teljes parancslista a [PDF]-ben **nincs**; a `HELP` parancs adja.

### 6.9 Rendszer funkciók (CAS IO helyettesítés) ([PDF] „RENDSZER FUNKCIÓK”)

- Bekapcsoláskor a kártya a **CAS IO rendszer függvények helyére fűzi be magát**. A `LOAD` és a `SAVE` BASIC utasítások működnek; utántöltős játékok működnek, amennyiben a megfelelő könyvtárban vagyunk.
- A következő rendszer funkciók (file műveletek, **RST $30**) lettek implementálva: **char IO** (read byte, write byte); **blokk IO** (read block to TVC RAM, write block from TVC RAM); **open** for read, for write; **close** for read, for write; **verify**. A standard file műveleteken túl további rendszerhívások is vannak (ld. 9. fejezet).
- A `LOAD` üres stringgel (simán `LOAD`): a kártya az aktív könyvtárból az első `.cas` kiterjesztésű file-t próbálja betölteni.
- A `LOAD` file névvégi **`*`**-a az **OPEN függvény sajátja**: ha nem `.cas` file-t talál először a katalógusban a kártya, azt a TVC OS nem tudja betölteni (START.BIN és START.CAS file-ok esetén kétesélyes, hogy elindul-e a program).
- A **`SAVE` parancsban (csak pendrive esetén!)** nem használható sem az üres string, sem a `*` jel. Ha nem adunk `.cas` kiterjesztést, a kártya automatikusan hozzáilleszti, és íráskor – mint minden `.cas` file létrehozásakor – egy **128 byte-os header** kerül a file elejére. Ezt a header-t olvasáskor a kártya nagyvonalúan **átugorja**.
- File javítása/felülírása: a `SAVE` esetén a filenév **`@`**-cal kezdődjön. Ha a file nem létezik, a kártya létrehozza; ha létezik, felülírja. Ha **nem `@`**-cal kezdődik a filenév és a file már létezik, **a mentés sikertelen lesz**.

---

## 7. Programozás – IO portok ([PDF] „Programozás”, „IO PORTOK”, „Portok szerepe”)

A kártyát a **belső regisztereken** keresztül lehet programozni. Ehhez **2×3 db IO port** áll rendelkezésre.

### 7.1 Slot és BASE PORT meghatározása

Először meg kell határozni, hogy a kártya melyik **SLOT**-ba lett bedugva (jobbról hányadik a slot, **0-tól számolva**: 0–3). Ránézésre, vagy programból:

- Meg kell keresni, hogy a **$0040, $0070, $00A0, $00D0** címek közül melyik **elején** van letárolva a `db 6, "256k++"` – azaz a **7 byte-os sorozat `06 32 35 36 6B 2B 2B`** (a hossz-byte 6 + az ASCII „256k++”). Ez jelöli ki a SLOT számot (0–3).
- A SLOT szám jelöli ki a **BASE PORT** címet: **$10, $20, $30, $40** (slot 0 → $10, 1 → $20, 2 → $30, 3 → $40).
- A BASE PORT meghatározásának van még egy módja: **létezik rendszerfüggvény** (`GET_IOBASE` $5D/$DD, ld. 9), ami a **C regiszterben** adja vissza a base portot (**rendszerhívás előtt a B, AF és DE regiszter elmentendő**).
- A kártya RAM Base címe: `$0040, $0070, …` (a slot-ok 48 = $30 byte-onként követik egymást) – a `GET_MEMBASE` ($5E/$DE) az alsó byte-ot adja vissza (`$40, $70, …`). Extra hibakód a RAM Base + 9 byte-ról olvasható ki (ld. 9).

> A [TRU] `DetectCard` rutinja pontosan ezt csinálja (4 slot, 7 byte összehasonlítás, DE += 48 slotonként, base port += $10); idézve a 13.1 fejezetben. A [TRU] `SetBasePort(Slot)`: `BasePort := (Slot + 1) shl 4`.

### 7.2 A portok szerepe (BASE PORT + eltolás)

| Port | Szerep |
|---|---|
| **+0** | **Regiszter kijelölése.** Ide írva kijelöljük a kártya egy regiszterét, amit később írni/olvasni szeretnénk. A kijelölés a regiszter írásakor/olvasásakor **változhat** (ld. +2: auto-inkremens). **Olvasásra** a kártya visszaadja, hogy éppen melyik regiszter van kijelölve a következő regiszter hozzáféréshez. |
| **+1** | **Regiszter elérése.** Ide írva a kijelölt regiszterbe írunk; innen olvasva a kijelölt regiszter értékét kapjuk. A legtöbb esetben a beírt érték visszaolvasható. **Figyelem:** vannak olyan regiszterek, amelyek értéke írásra **nem azonnal** változik meg, és olyanok is, amelyek **csak olvashatók** (a ráírt értéket a kártya figyelmen kívül hagyja). |
| **+2** | **Regiszter inkremens.** Ide írva megadhatjuk, hogy egy regiszter hozzáférés után **mennyivel változzon a kijelölt regiszter címe** (nem az értéke!). **Bekapcsoláskori értéke 1**, azaz minden regiszter írás után a kijelölt regiszter eggyel feljebb ugrik, így egy regiszter kijelöléssel több regiszter értéket is ki lehet írni / vissza lehet olvasni. |
| **+3** | nem használt |
| **+4, +5, +6** | **Ugyanolyan funkciójú portok, mint a +0, +1, +2**, csak **saját kijelölt regiszterrel és saját regiszter inkremenssel**. Ha **megszakításban** akarunk a kártyára írni/olvasni, érdemes ezt a **második portkészletet** használni, hogy a főprogram alap regiszter-kijelölései ne sérüljenek. |
| **+7 … +15** | a kártya nem használja |

- A kártyának **256 címezhető regisztere** van, ezekből sok nem használt.
- A portok használata nagyon hasonló a **CRTC** regisztereinek eléréséhez; két fontos különbség: (1) a portok **duplázva** vannak (megszakításból / alprogramból egy 2. regiszterkészlet címezhető a már kijelölt regiszter elrontása nélkül); (2) a regiszterelérés **automatikusan inkrementálható** – pl. ha a sprite-ok X koordinátáinak csak az alsó byte-ját akarjuk módosítani, kettesével kell írni a regiszterekbe (hiszen `spr0.xLow, spr0.xHi, …` módon érhető el az X koordináta).
- **Fontos:** a második regiszterpár írásakor ugyanaz a **függvény végrehajtási ciklus** fut a háttérben (ld. `REG_FUNCTION_EXECUTE`), azaz pl. egy Z80 IRQ handlerben egy fgv hívás **nem tud „párhuzamosan” futni** a főprogram által kijelölt fgv hívással.

**Assembly-protokoll (a [TRU] kódja alapján, 13.1):** regiszter írás: `OUT (BASE+0),reg` majd `OUT (BASE+1),val`; olvasás: `OUT (BASE+0),reg` majd `IN A,(BASE+1)`; másodlagos készlet: ugyanez `BASE+4`/`BASE+5` portokkal.

### 7.3 A regiszterek három fajtája ([PDF] „REGISZTEREK I.”)

1. **Csak olvasható** regiszterek: az írásnak nincs hatása. Ilyenek pl. a sprite-ok ütközés állapota (habár annak beolvasásakor az nullázódik, és az esetleges interrupt ACK-olódik), az egér állapota (DX, DY szintén nullázódik), a firmware verzió regiszterek.
2. **Írható, azonnal érvényre jutó** regiszterek: pl. a memória lap kiválasztása, a sprite-ok fázisainak kijelölése. **A $90 alatti regiszterek mind ilyenek.**
3. **Írható, de nem azonnal érvényre jutó** regiszterek: a programozó dönti el, megvárja-e a regiszterbe írt adat feldolgozását. Hogy hogyan lehet tudni, hogy feldolgozódott, regiszterenként más, de általában **visszaolvassuk a regiszter értékét és összevetjük a beleírttal**; amíg nem az szerepel ott, addig nem jutott érvényre. BASIC-ből általában (!) nem kell várakozni. Szép kivétel a **függvényhívás regiszter ($C0)**: értéke akkor változik **$FF**-re, ha a kijelölt fgv végrehajtódott; addig a fgv kódja olvasható vissza.

Megjegyzés: sok „azonnali” regiszternél a **felső (nem használt) bitek az írás után kis idő múlva nullázódnak**, illetve a „nem 1” érték „kis idő múlva 1-re változik” – ezt a 8. fejezet regiszterenként jelzi.

---

## 8. Regiszterek ([PDF] „REGISZTEREK II.”)

### 8.1 Összefoglaló térkép

| Cím | Név | Hozzáférés | Default | Hatás |
|---|---|---|---|---|
| $00–$1F | `REG_SPRITE_X` | R/W | 0 | 16 sprite X (16 bit, lo/hi) |
| $20–$3F | `REG_SPRITE_Y` | R/W | 0 | 16 sprite Y (16 bit, lo/hi) |
| $40–$4F | `REG_SPRITE_COLOR` | R/W | 0 | 2 színű sprite színe |
| $50–$5F | `REG_SPRITE_PHASE` | R/W | 0 | sprite fázis |
| $60–$6F | `REG_SPRITE_FOREGROUND` | R/W | 1 | előtér/háttér |
| $70–$7F | `REG_SPRITE_ENABLE` | R/W | 0 | sprite engedélyezés |
| $80–$8F | `REG_SPRITE_COLORMODE` | R/W | 1 | 2/16 színű |
| $90 / $91 | `REG_SPRITE_ENABLE_LOW/HIGH` | R/W | 0 | enable maszk |
| $92 / $93 | `REG_SPRITE_FOREGROUND_LOW/HIGH` | R/W | 255 | foreground maszk |
| $94 / $95 | `REG_SPRITE_COLORMODE_LOW/HIGH` | R/W | 255 | colormode maszk |
| $96 / $97 | `REG_SPRITE_SP_COLLISION_LOW/HIGH` | RO | – | sprite–sprite ütközés |
| $98 / $99 | `REG_SPRITE_BG_COLLISION_LOW/HIGH` | RO | – | háttér–sprite ütközés |
| $9A / $9B | `REG_SPRITE_SP_IRQMASK_LOW/HIGH` | R/W | – | sp–sp IRQ maszk |
| $9C / $9D | `REG_SPRITE_BG_IRQMASK_LOW/HIGH` | R/W | – | bg–sp IRQ maszk |
| $9E | `REG_SPRITE_BASE_ADDR` | R/W | 0 | sprite fázisok kezdete |
| $A0 | `REG_SCREEN_VIDEOMODE` | R/W | 0 | overlay videómód |
| $A1 | `REG_SCREEN_SCREEN_BASE_ADDR` | R/W | 1 | screen RAM kezdete |
| $A2 | `REG_SCREEN_SCREEN_COLOR_BASE_ADDR` | R/W | 2 | screen color RAM kezdete |
| $A3 | `REG_SCREEN_FONT_BASE_ADDR` | R/W | 2 | font kezdete |
| $A4 | `REG_SCREEN_BITMAP_BASE_ADDR` | R/W | 1 | bitmap kezdete |
| $A5 | `REG_SCREEN_SCROLL_X` | R/W | 0 | X scroll + széles oldalkeret |
| $A6 | `REG_SCREEN_SCROLL_Y` | R/W | 0 | Y scroll + széles alsó/felső keret |
| $A7 | `REG_SCREEN_BORDER_COLOR` | R/W | utoljára írt keretszín | bővített keret színe |
| $A8 | `REG_SCREEN_Y` | RO | – | éppen számolt sor |
| $A9 | `REG_SCREEN_MAXY` | R/W | 240 | képernyő magasság |
| $B0 | `REG_MEMORY_P2` | R/W | 4 | U2 gyors lap |
| $B1 | `REG_MEMORY_P3` | R/W | 5 | U3 gyors lap |
| $B2 / $B3 | `REG_MEMORY_MAP_8M_P2_LOW/HIGH` | R/W | 0 | U2 PSRAM lap |
| $B4 / $B5 | `REG_MEMORY_MAP_8M_P3_LOW/HIGH` | R/W | 0 | U3 PSRAM lap |
| $B6 | `REG_MEMORY_PSRAM_SIZE_IN_MB` | RO | 8 | PSRAM mérete (MB) |
| $B7 | `REG_MEMORY_ROM_PAGE` | R/W | – | IO ROM lap (0/1) |
| $C0 | `REG_FUNCTION_EXECUTE` | R/W | – | függvény indítása |
| $C1 | `REG_FUNCTION_PARAM_START` | R/W | – | paraméter terület |
| $C2 | `REG_FUNCTION_RESULT` | RO | – | fgv visszatérési érték |
| $C3 / $C4 | `REG_FW_VERSION_MAJOR/MINOR` | RO | – | firmware verzió |
| $C5 | `REG_DRIVE_SELECT` | R/W | – | aktív drive (mem-mapped is: $D810) |
| $C6 | `REG_FUNCTION_MULTI_EXECUTE` | R/W | – | több fgv egymás után |
| $C7 | `REG_FUNCTION_BITMAP_BASE` | R/W | – | rajzoló rutinok célbufferje |
| $C8 / $C9 / $CA | `REG_DRIVE_PSRAM/FLASH/DSK_VALID` | RO | – | drive érvényes-e |
| $D0 | `REG_USB_INIT` | RO | – | USB eszköz típusa |
| $D1 | `REG_USB_MOUSE_BUTTONS` | RO | – | egérgombok |
| $D2 / $D3 | `REG_USB_MOUSE_DX/DY` | RO | – | egér elmozdulás |
| $D4 | `REG_USB_MOUSE_DW` | – | – | nem implementált |
| $D5 | `REG_USB_MOUSE_SPEED` | R/W | $10 | egér sebesség (flash-ben tárolt) |
| $D6 | `REG_USB_MSC_CMD` | W | – | IO ROM file műveletek |
| $E0 | `REG_SID_BASE` | R/W | – | vSID regiszterek |

A „–” a Default oszlopban azt jelenti, hogy a [PDF] nem ad meg alapértéket.

### 8.2 Sprite regiszterek

**`REG_SPRITE_X` = $00** – 16 db sprite **16 bites (2 byte-os) X koordinátája** a **$00–$1F** regisztereken, **alsó byte – felső byte** formában, a 0. sprite X koordinátájától a 15.-ig (sprite *n* X: $00+2n = lo, $01+2n = hi). Írásra azonnal érvényre jut. Default: 0.

**`REG_SPRITE_Y` = $20 (32)** – 16 db sprite 16 bites Y koordinátája a **$20–$3F** regisztereken, alsó byte – felső byte formában. Írásra azonnal érvényre jut. Default: 0.

**`REG_SPRITE_COLOR` = $40 (64)** – 16 db sprite szín regiszter, **ha a sprite 2 színű üzemmódban van**; 16 színű üzemmódban a regiszter értékét a kártya nem használja. Azonnal érvényre jut. Default: 0.

**`REG_SPRITE_PHASE` = $50 (80)** – 16 db sprite fázis regiszter. 2 színű üzemmódban a fázisok adatai **64 byte-onként**, 16 színű módban **256 byte-onként** követik egymást a memóriában, a kijelölt sprite címtől (`REG_SPRITE_BASE_ADDR`) kezdődően. Azonnal érvényre jut. Default: 0. (Megjegyzés: a mikulássapka és a VIDEOTON betűk sprite-jai a memóriában megtalálhatók induláskor.)

**`REG_SPRITE_FOREGROUND` = $60 (96)** – 16 db sprite előtér/háttér mód: **0 = a grafikai elemek mögött** (background), **1 (nem 0) = előtérben** (foreground). Azonnal érvényre jut; ha nem 1-et írunk, az kis idő múltán 1-re változik. Default: **1 (előtér)**. Megjegyzés: minden TVC256k++ által kirajzolt grafikai elem a TVC alap képernyője fölött látszik.

**`REG_SPRITE_ENABLE` = $70 (112)** – 16 db sprite enable regiszter: **0 = nem jelenik meg**, nem nulla (1) = megjelenik, amennyiben a koordinátái és a kijelölt fázis adatai ezt lehetővé teszik. Azonnal érvényre jut; ha nem 1-et írunk, kis idő múlva 1-re változik. Default: 0.

**`REG_SPRITE_COLORMODE` = $80 (128)** – 16 db sprite colormode regiszter: **0 = 2 színű**, **1 (nem 0) = 16 színű**. Azonnal érvényre jut; ha nem 1-et írunk, kis idő múlva 1-re változik. Default: **1 (16 színű)**.

**Maszk-regiszterek (nem azonnali; 16 bit = LOW + HIGH):** bit 0 = sprite 0 (LOW) ill. sprite 8 (HIGH), bit 1 = sprite 1 / 9, stb.

| Cím | Név | Jelentés | Default |
|---|---|---|---|
| $90 (144) | `REG_SPRITE_ENABLE_LOW` | alsó 8 sprite enable; 0 = kikapcsolt, 1 = bekapcsolt; csak bekapcsolt sprite látszhat | 0 |
| $91 | `REG_SPRITE_ENABLE_HIGH` | felső 8 sprite enable | 0 |
| $92 | `REG_SPRITE_FOREGROUND_LOW` | alsó 8 sprite foreground; 0 = background, 1 = foreground | 255 |
| $93 | `REG_SPRITE_FOREGROUND_HIGH` | felső 8 sprite foreground | 255 |
| $94 | `REG_SPRITE_COLORMODE_LOW` | alsó 8 sprite 16-szín engedélyező; 0 = 2c, 1 = 16c | 255 |
| $95 | `REG_SPRITE_COLORMODE_HIGH` | felső 8 sprite colormode | 255 |

- **Írásra nem jut azonnal érvényre; akkor teljesült, amikor visszaolvasva ugyanaz az érték, mint amit a fejlesztő beleírt.**
- Az egyedi regiszterekbe írások **nem jelennek meg azonnal** a maszk-regiszterekben, de az oda írt értékek azonnal érvényre jutnak: $90 ↔ $70–$77; $91 ↔ $78–$7F; $92 ↔ $60–$67; $93 ↔ $68–$6F; $94 ↔ $80–$87; $95 ↔ $88–$8F.

**Ütközés regiszterek (csak olvashatók)**

| Cím | Név | Leírás |
|---|---|---|
| $96 | `REG_SPRITE_SP_COLLISION_LOW` | **Sprite–sprite ütközés** alsó 8 bitje. Azok a bitek 1-re vannak állítva, ahol az adott sprite egy másik sprite-tal átfedésben van (a **nem-átlátszó** pixelei). **A teljes, 16 bites ütközésregiszter értéke nullázódik, amikor ezt a regisztert (az alsó 8 bitet) olvassuk, ezért ha mind a 16 sprite ütközésállapotát ki akarjuk olvasni, a _HIGH ($97) párjával kell kezdeni az olvasást.** A regiszter tartalma **minden rasztersorban frissül**, de a bitek nem billennek vissza 0-ra (az csak olvasáskor történik). **Olvasásra törlődik a regiszter tartalma, és az ütközés interrupt is törlődik (acknowledge).** |
| $97 | `REG_SPRITE_SP_COLLISION_HIGH` | felső 8 bit; olvasásakor nincsenek mellékhatások. |
| $98 | `REG_SPRITE_BG_COLLISION_LOW` | **Háttér–sprite ütközés** alsó 8 bitje: az adott sprite a háttérrel átfedésben van (a nem-átlátszó pixelei). Ugyanúgy: a teljes 16 bites regiszter nullázódik az alsó byte olvasásakor → előbb a _HIGH ($99). Minden rasztersorban frissül. **A sprite-ok background/foreground beállításai nem játszanak szerepet.** Olvasásra törlődik a teljes 16 bites regiszter, és az ütközés interrupt is törlődik (ACK). |
| $99 | `REG_SPRITE_BG_COLLISION_HIGH` | felső 8 bit; nincs mellékhatás. |

**IRQ maszk regiszterek**

| Cím | Név | Leírás |
|---|---|---|
| $9A | `REG_SPRITE_SP_IRQMASK_LOW` | Sprite–sprite interrupt kérés bitmaszkja a 0–7 sprite-okra. Ha a beállított biteknek megfelelő sprite egy másik sprite-tal ütközik, **interrupt generálódik a Z80-ban a képernyő kirajzolása után, az alsó keret megkezdésekor**. Az interrupt törlése (ACK): a sprite ütközésregiszter (**$96**) alsó byte-jának olvasásával. |
| $9B | `REG_SPRITE_SP_IRQMASK_HIGH` | ugyanez a 8–15 sprite-okra. |
| $9C | `REG_SPRITE_BG_IRQMASK_LOW` | Háttér–sprite interrupt kérés bitmaszkja a 0–7 sprite-okra: ha a sprite a háttérrel ütközik, interrupt generálódik az alsó keret megkezdésekor. ACK: a background ütközésregiszter (**$98**) alsó byte-jának olvasásával. |
| $9D | `REG_SPRITE_BG_IRQMASK_HIGH` | ugyanez a 8–15 sprite-okra. |

**`REG_SPRITE_BASE_ADDR` = $9E** – a sprite fázisok bitmap képének kezdetét jelöli ki a gyors RAM **alsó 128 kB**-ján. **Csak az alsó 3 bit számít** (0…7). Hatására a fázisok `0x000000, 0x004000, …, 0x01C000` címtől kezdődnek. Írásra azonnal érvényre jut; a **felső 5 bit az írás után kis késéssel nullázódik**. Default: 0.

### 8.3 Képernyő regiszterek

**`REG_SCREEN_VIDEOMODE` = $A0 (160)** – az overlay képernyő grafikai elemeinek video módja (**a sprite-okra nincs hatással**): **0** = nincsenek grafikai elemek; **1** = 2 színű karakteres képernyő (1 szín + 1 átlátszó); **2** = 16c karakteres képernyő (15 szín + 1 átlátszó); **3** = bitmap üzemmód. Írásra azonnal érvényre jut, a **felső 6 bit** csak kis idő múlva törlődik. Default: 0.

**`REG_SCREEN_SCREEN_BASE_ADDR` = $A1** – a screenRAM (32×30 byte-os tömb, minden karaktersor 32 byte) kezdete a gyors RAM első 128 kB-ján. **Az alsó 7 bit számít**; cím = **érték × $400**: `00 → 0x000000`, `01 → 0x000400`, `02 → 0x000800`, …, `7F → 0x01FC00`. Azonnal érvényre jut, a legfelső bit kis idő elteltével törlődik. Default: **1 (0x000400)**.

**`REG_SCREEN_SCREEN_COLOR_BASE_ADDR` = $A2** – a **2 színű** karakteres képernyő karakterszíneit meghatározó blokk helye (minden byte alsó 4 bitje, **irgb** sorrendben). Alsó 7 bit számít; cím = érték × $400 (00 → 0x000000 … 7F → 0x01FC00). Azonnal érvényre jut, a legfelső bit kis idő elteltével törlődik. Default: **2 (0x000800)**.

**`REG_SCREEN_FONT_BASE_ADDR` = $A3** – a karakterképek (2 és 16 színű fontok egyaránt) kezdete a gyors RAM első 128 kB-ján. **Alsó 6 bit számít**; cím = érték × $800: `00 → 0x000000`, `01 → 0x000800`, `02 → 0x001000`, …, `3F → 0x01F800`. Azonnal érvényre jut, a felső 2 bit kis idő elteltével törlődik. Default: **2 (0x001000)**. (Megjegyzés: a kártya a C=/plus4 magyarított karakterkészlettel indul.) Ld. a `$3F` + 16 színű font különleges esetet: 5.6.

**`REG_SCREEN_BITMAP_BASE_ADDR` = $A4** – a bitmap terület kezdete a gyors RAM első 128 kB-ján. **Alsó 2 bit számít**: `00 → 0x000000`, `01 → 0x008000`, `02 → 0x010000`, `03 → 0x018000`. Azonnal érvényre jut, a felső 6 bit kis idő elteltével törlődik. Default: **1 (0x8000)**. (A kártya a téli demóképpel indul.)

**`REG_SCREEN_SCROLL_X` = $A5** – a képernyő **X irányú, balra eltolása** (a sprite-ok pozíciója nem változik). **Alsó 3 bit** = eltolás (0–7), **bit 7** = bekapcsolja a **széles oldalsó keretet** (1–1 karakter széles oszlop jelenik meg a keret mellett, eltakarva a sprite-okat és a grafikai elemeket is). Írásra azonnal érvényre jut; a **bit3–6 tartalma kis idő elteltével törlődik**. Default: 0.

**`REG_SCREEN_SCROLL_Y` = $A6** – a képernyő **Y irányú, lefelé eltolása**. **Alsó 3 bit** = eltolás, **bit 7** = **széles alsó-felső keret** (1–1 karakter, azaz 8–8 pixel magas sor jelenik meg a keret alatt és fölött, eltakarva a sprite-okat és a grafikai elemeket is). Azonnal érvényre jut; bit3–6 kis idő elteltével törlődik. **Ha a keret nincs bekapcsolva, akkor átlátszó (üres) pixelsorok kerülnek a képernyőre mindhárom üzemmódban.** Default: 0.

**`REG_SCREEN_BORDER_COLOR` = $A7** – a szélesített keret színe alapból a **$00 portra (TVC keretszín) írt szín**; ennek a regiszternek az írásával megváltoztatható. **Az alsó 4 bit számít, irgb sorrendben (azaz nem a TVC keret-szín $00 portjának megfelelően).** Azonnal érvényre jut. Default: az utoljára írt keretszín.

**`REG_SCREEN_Y` = $A8** – annak a sornak a belső sorszáma, amit éppen számol az MCU. Csak **21 és 255** közötti érték lehet (a [PDF] szerint: „nincs 10 vagy 280”). Függőleges képvisszafutás után a keret első soráig 21-et tartalmaz, onnantól növekszik 255-ig; így a képernyőn a **233. sorban 255-öt** olvasunk, utána 0-tól növekszik **6**-ig. **Csak olvasható**; nem lehet a teljes képernyő sorait kiolvasni belőle, csak debug célokra használható.

**`REG_SCREEN_MAXY` = $A9** – a megjelenítendő képernyő magassága képsorokban. Ha a CRTC regiszterben a képernyőt összébb húzzuk, ezt a regisztert is ugyanarra a magasságra kell állítani, különben szétesik a kép; az MCU ebből tudja, hány sort kell kiszámolnia. **Írásra nem jut azonnal érvényre.** Default: **240**. **Minimum 2, maximum 240.**

### 8.4 Memória regiszterek

**`REG_MEMORY_P2` = $B0 (176)** – az **U2-es lap (gyors) lapozó regisztere**: a kijelölt gyorsRAM kezdetének a felső 4 bitje. Értéke **00–0F**, a felső biteket a kártya figyelmen kívül hagyja. A belapozott gyors RAM a TVC-ben a **$8000–$BFFF** között látszik – amennyiben RAM, azaz U2 elérés van beállítva. Értékek: `0 → 0x000000`, `1 → 0x004000`, `2 → 0x008000`, `3 → 0x00C000`, `4 → 0x010000`, …, `F → 0x03C000` (cím = érték × $4000; a 256 kB = 0x040000). **`$FF` = nincs érvényben memória lap: a TVC a saját belső RAM-ját látja az U2 tartományban (ha van neki).** Írásra azonnal érvényre jut; a felső 4 bit kis idő elteltével törlődik – amennyiben nem $FF a beállítás. Default: **4**. *Olvasáskor PSRAM belapozva: $10.*

**`REG_MEMORY_P3` = $B1** – ugyanez az **U3 (gyors)** lapra, **$C000–$FFFF** között. `$FF` írásakor a TVC a saját belső RAM-ját látja az U3 tartományban. Default: **5**. *Olvasáskor PSRAM belapozva: $11.*

**`REG_MEMORY_MAP_8M_P2_LOW` = $B2** – az U2 lap lapozó regiszterének **alsó 8 bitje a lassú RAM-ból (PSRAM)**. 16 kB-onként lehet lapokat kijelölni, 8 MB-on összesen **512 lap**. A regiszter írásakor a `…_P2_HIGH` ($B3) tartalmával együtt kijelölődik egy 16 kB-os lap a 8 MB-os külső RAM-ban, és a folyamat végén elérhetővé válik a TVC számára a **$8000–$BFFF** címen – amennyiben U2 volt oda beállítva. Belapozáskor, használat előtt a lassú RAM-ból a gyors RAM-ba kell másolni a 16 kB-nyi adatot; ha korábban már lassú RAM-ból volt belapozva 16 kB, azt először a kártya visszamásolja a lassú RAM-ba, és csak utána tudja bemásolni az új lap byte-jait. **Lapozás után a `REG_MEMORY_P2` ($B0) regiszter értéke $10 lesz.** **Írásra késleltetve jut érvényre, amennyiben a terület használatra kész, a regiszter olvasásra a beleírt értéket adja vissza** (ez a „kész” jelzés). Default: 0.

**`REG_MEMORY_MAP_8M_P2_HIGH` = $B3** – az U2 lapozó regiszter **legmagasabb helyiértékű bitje** (9. bit). **Írásra nem indul meg a belapozási folyamat** (a LOW írása indítja). A regiszter **felső 7 bitje** írás után kis idővel törlődik.

**`REG_MEMORY_MAP_8M_P3_LOW` = $B4** – ugyanez az **U3** lapra ($C000–$FFFF); lapozás után a `REG_MEMORY_P3` ($B1) értéke **$11** lesz. Default: 0.

**`REG_MEMORY_MAP_8M_P3_HIGH` = $B5** – az U3 lapozó regiszter legmagasabb bitje; írásra nem indul belapozás; felső 7 bitje törlődik.

> Sorrend a lassú RAM lapozásához: a [PDF] kimondja, hogy a `_HIGH` írása nem indít folyamatot, a `_LOW` írása igen, és hogy a `_LOW` visszaolvasása jelzi a készültséget (⚠ a két regiszter írási sorrendjét külön nem rögzíti, de ebből a HIGH-t célszerű előbb írni). A [HTML] `SetP2SlowPage` leírása is ezt mondja: „A HIGH regiszter írása még nem indít folyamatot, a LOW regiszter írása elindítja a transzfert” ([HTML]; a [TRU] kódja is `HIGH` majd `LOW` sorrendben ír).

**`REG_MEMORY_PSRAM_SIZE_IN_MB` = $B6** – a külső lassú RAM (PSRAM) mérete **MB-ban**; normál esetben **8**. **Csak olvasható.**

**`REG_MEMORY_ROM_PAGE` = $B7** – az **IO ROM lapozó regisztere**: meghatározza, hogy a TVC számára látható ROM terület **első 6 kB-jára** melyik 6 kB-os blokk legyen bemásolva (a kártya 12 kB ROM-jából). Lehetséges értékek: **0 vagy 1**. **Lassú művelet** (hasonlóan a PSRAM belapozásához); a másolás befejeztét az jelzi, hogy a regiszter olvasásra a beírt értéket adja vissza. **1-nél nagyobb érték beírását a kártya figyelmen kívül hagyja** (az érték változatlan marad).

### 8.5 Függvényhívás regiszterek

**`REG_FUNCTION_EXECUTE` = $C0 (192)** – egy beépített függvény végrehajtása. A regiszterbe kell írni a **fgv kódját**; amennyiben a fgv végrehajtódott (akár jól, akár hibakóddal), a regiszter olvasásra **255 ($FF)**-öt ad vissza. A végrehajtás **nem azonnali**; a fgv hívás eredményei (ha van) csak a végrehajtás után olvashatók ki a memóriából. Különböztessük meg a fgv **visszatérési értékét** (0 = rendben, vagy a fgv-re jellemző hibakód) a **kimenő paramétereitől** (pl. az aktuális toll színe, kurzorpozíció, a fileból kiolvasott adatblokk). A fgv-ek a paramétereiket a `REG_FUNCTION_PARAM_START` által kijelölt memóriaterületről olvassák, és a kimenő paramétereiket is itt helyezik el. A visszatérési értéket a `REG_FUNCTION_RESULT`-ból lehet kiolvasni.
- **Figyelem:** a második regiszterpár írásakor is ugyanaz a fgv végrehajtási ciklus fut a háttérben, azaz pl. Z80 IRQ handlerben egy fgv hívás nem tud „párhuzamosan” futni a főprogram által kijelölt fgv hívással!
- **Veszély:** figyelmetlenül felparaméterezett fgv hívás könnyen tud **rendszerösszeomlást (Hardware Fault)** okozni. Ezt a regisztert programjainkban körültekintően használjuk!

**`REG_FUNCTION_PARAM_START` = $C1** – a függvény paramétereit **mindenképpen belapozott (gyors vagy lassú) RAM-ban** lehet csak átadni. Ezzel a regiszterrel jelölhetjük ki, hol kezdődjön a paraméter terület; **128 byte-os lépésekben**, az aktuálisan belapozott U2 vagy U3 területről:
- **0–127**: a belapozott **U2** területről veszi a paramétereket; kezdőcím a TVC-ben: **$8000 + PS × 128** (PS = a param start regiszter értéke);
- **128–255**: a belapozott **U3** területről; kezdőcím: **$C000 + (PS − 128) × 128**.

**`REG_FUNCTION_RESULT` = $C2** – a fgv végrehajtás után innen olvasható ki a fgv visszatérési értéke. **A hibát minden esetben nem nulla hibakóddal jelzi a kártya.** Csak olvasható.

**`REG_FW_VERSION_MAJOR` = $C3** – a firmware verzió fő száma. Csak olvasható.
**`REG_FW_VERSION_MINOR` = $C4** – a firmware verzió minor száma. Csak olvasható.

**`REG_DRIVE_SELECT` = $C5** – kijelöli, honnan olvassák a TVC file műveletei a file-okat: **0 = USB** (írható/olvasható); **1 = PSRAM** (írható/olvasható, kisbetűs filenevek); **2 = Flash** (csak olvasható, kisbetűs filenevek); **3 = DSK** (ha olvasható filerendszerről mountoltuk be, akkor írható is ⚠ – szó szerint: „abban az esetben, ha olvasható filerendszerről mountoltuk be, akkor írható is”). PSRAM és DSK drive-ot csak akkor szabad kijelölni, ha előtte létrehoztuk/felmountoltuk azokat. **A regiszter beállítása hibát nem jelez, minden művelet viszont igen.** Ez az **egyetlen ún. memory mapped regiszter**: történeti okokból az **IO ROM tartomány $D810 címén** is elérhető (ahol valójában emulált RAM található).

**`REG_FUNCTION_MULTI_EXECUTE` = $C6** – **több függvény hívása egymás után.** Az egyes fgv-ek csak akkor hajtódnak végre, ha a listában az előtte álló sikeres volt (0-val tért vissza). Veszély: ugyanaz, mint a `$C0`-nál (Hardware Fault).
- **INPUT (regiszter):** a regiszterbe kell írni, hány fgv hívást fűztünk össze (`num_of_function_calls`). A paramétereket a `REG_FUNCTION_PARAM_START` által kijelölt területről olvassa a kártya. Amikor a kártya végzett, a regiszter tartalma **$FF** lesz (olvasásra ez jön vissza).
- **INPUT (paraméter terület)**, `num_of_function_calls`-szor ismétlődve:
  - `function_code` (1): a soron következő fgv kódja;
  - `Params` (n): a fgv paraméterei, n byte (n lehet 0 is; n-et nem kell megadni, a kártya kiszámolja).
- **OUTPUT:** ha volt hibás fgv hívás, az adott fgv **hibakódja a `REG_FUNCTION_PARAM_START` által kijelölt terület 0. bájtjára kerül**, a `REG_FUNCTION_RESULT` pedig az elhasalt fgv sorszámát tartalmazza. A fgv hívások kimenő paraméterei felülírhatják a paraméterlistát, de csak a fgv a saját területétől ír(hat).
- **retVal (`REG_FUNCTION_RESULT`):** **0** = minden kijelölt fgv sikeresen végrehajtva; **k** = a k. (1-től számozva) fgv visszatérési értéke nem nulla volt (az utána következőket már nem hajtotta végre; a hibakód csak ebben az esetben kerül a kimeneti területre); **$80+k** = a k. fgv kódja ismeretlen.

**`REG_FUNCTION_BITMAP_BASE` = $C7** – kiválasztható, hogy a **bitmap kezelő rutinok** (`clear_bitmap_screen`, `set_dot_color`, `get_dot_color`, `draw_line`, `draw_rectangle`, `fill_rectangle`, `draw_multi_line`, `scanline_flood_fill`, `draw_ellipse`, `fill_ellipse`, `copy_image_block`, `copy_sub_image`) milyen címen (célcímmel) rajzoljanak – így lehet képeket **háttérbufferben** megalkotni. A háttérbuffer egy megjeleníthető **32 kB-os blokk a gyorsRAM-ban**. Írható/olvasható. Értékek: **$00, $01, $02, $03** = a gyors RAM `$000000, $008000, … $018000` címei; **$FF** = a célcím az éppen megjelenített, `REG_SCREEN_BITMAP_BASE_ADDR` által kijelölt bitmap terület. (⚠ A [HTML] `SetFuncBitmapBase` leírása szerint `$00..$1F` = 32 kB-os lépések, alapértelmezett `$FF` – ld. 15.)

**`REG_DRIVE_PSRAM_VALID` = $C8** – csak olvasható: van-e **formázott, inicializált PSRAM drive** (0 = nincs, egyéb = van). Írásra nem történik semmi.
**`REG_DRIVE_FLASH_VALID` = $C9** – ugyanez a **FLASH drive**-ra.
**`REG_DRIVE_DSK_VALID` = $CA** – van-e felmountolt, valid **DSK drive**.

### 8.6 USB / egér regiszterek

**`REG_USB_INIT` = $D0 (208)** – a kártya által érzékelt USB eszköz: **$00** nincs; **$01** USB egér; **$02** pendrive. Csak olvasható. A kártya nem kezel USB HUB-ot, egyszerre egy eszköz lehet.

**`REG_USB_MOUSE_BUTTONS` = $D1** – lenyomott egérgombok: **1 = bal, 2 = középső, 4 = jobb**; több gomb esetén a logikai **VAGY** eredménye. Csak olvasható.

**`REG_USB_MOUSE_DX` = $D2**, **`REG_USB_MOUSE_DY` = $D3** – az **utolsó olvasás óta** történt x, ill. y irányú egér elmozdulás (olvasásra nullázódik – ld. 7.3). Csak olvasható.

**`REG_USB_MOUSE_DW` = $D4** – **nem implementált**. A szerző tapasztalata: 0 és 1 értékek jönnek vissza a driverből, −1 sosem.

**`REG_USB_MOUSE_SPEED` = $D5** – az egér mozgás sebessége, szorzó. **Felső 3 bit: egész rész, alsó 5 bit: tört rész.** Írásra az egér sebessége állítódik. **Ez az egyetlen regiszter, melynek tartalma ki- és bekapcsolások között is megőrződik: a beírt érték a flash-ben tárolódik.** Az érték nem overwrite módban kerül a flash-be, hanem egy **4 kB-os bufferbe**; a kártya a buffert csak induláskor tudja teljesen törölni, és csak akkor törli, ha már csak 256 használható byte van a bufferből (azaz **256-szor minden esetben biztonságosan** megváltoztathatjuk az egér sebességét, de **legfeljebb 4094-szer** – legalábbis egy be- és kikapcsolás között). Default: **$10 (0.5× szorzó)**.

**`REG_USB_MSC_CMD` = $D6** – file műveletek a kártya **IO ROM rutinjai** részére (a paramétereket az IO ROM terület írható részén adja át a kártya). Ugyanazok a file műveletek, mint a `REG_FUNCTION_EXECUTE` 128-nál nagyobb függvényei, de a paraméterátadás mindig az **IO ROM terület felső 2 kB-ján (IO RAM)** zajlik. Használhatóságát erősen korlátozza, hogy az **IO ROM-nak belapozva kell lennie**, ezért a [PDF] itt nem részletezi (a végén, a 11. fejezetben mégis ismerteti a kódokat az emulátor-készítőknek).

### 8.7 vSID regiszterek

**`REG_SID_BASE` = $E0 (224)** – a **vSID regiszterek**: a kártya gyakorlatilag tartalmaz egy SID chip emulációt („majdnem”). **Filter regiszterek nincsenek implementálva/használva.** A SID regiszter leírásokért a [PDF] az internethez irányít. **Figyelem: minden regiszter írható és olvasható a vSID-en** (nem úgy, mint a valódi SID regisztereknél).
- A vSID regiszterek elérése a kártya regiszter-terében a `REG_SID_BASE` ($E0) címtől történik. ⚠ A [PDF] az **offset-képletet nem mondja ki** (hogy a SID *n*-edik regisztere az $E0+*n* kártya-regiszter lenne); ezt a [TRU] támasztja alá (`SID_FRELO1`=$00 … `SID_MODE_VOL`=$18, `REG_SID_BASE`=$E0; `WriteSID(SidReg, Val)`, SidReg $00–$18). A [PDF] reset-leírása „a **#24-es vSID regiszterbe 0-t ír**”-t mond (= a hangerő/mód regiszter, $18 = 24).
- vSID-re vonatkozó adatok: 3 hangcsatorna, csatornánként ADSR, 4 féle hullámalak, ring moduláció, sync, test bit; **nincs filter**; órajel 985337 Hz; PWM 1,3125 MHz / 16 bit; mintavétel 41 kHz.
- A [TRU] a SID regiszter-neveket és vezérlő bitjeit is definiálja (ez **nem** a [PDF]-ből van): `SID_FRELO1/FREHI1/PWLO1/PWHI1/CR1/AD1/SR1` = $00–$06; voice 2 = $07–$0D; voice 3 = $0E–$14; `SID_MODE_VOL` = $18 (master volume, bit 0–3); `SID_CTRL_GATE`=bit0, `SYNC`=bit1, `RING`=bit2, `TEST`=bit3, `TRIANGLE`=bit4, `SAW`=bit5, `PULSE`=bit6, `NOISE`=bit7 ([TRU]).

---

## 9. TVC OS rendszer függvény hívások – RST $30 kiterjesztések ([PDF] „TVC OS rendszer fgv hívások”)

A kártya IO ROM-jában a **TVC CAS rutinok lettek felüldefiniálva**, és azokon túl még pár extra rutint szolgáltat az IO ROM. Ezek a rutinok **csak akkor működnek helyesen, ha a TVC256k++ kártya van befűzve a CAS rutinokhoz** (értsd: nincs kártyától jobbra egyéb file IO kártya bedugva a gépbe).

**Általános szabályok**
- A **hibakódok mindig az `A` regiszterben** érkeznek vissza. Extra hibakód olvasható ki még a kártyához tartozó **RAM Base ($0040, $0070, …) + 9 byte**-ról. Ezeket a hibakódokat a **fatfs** vagy a **little_fs** C library adja vissza (a [PDF] nem taglalja).
- A fatfs lib által kezelt filerendszerekre (fat16, fat32, exFat) jellemző, hogy **minden 12 karakternél hosszabb nevű file elérhető egy rövidített (12 karakteres) filenévvel** is. Ez **csak az USB drive-on** elérhető funkció. A PSRAM és a flash drive-okon listázni lehet rövid nevekkel, de file-okat megnyitni nem.
- A kártya egyszerre több file-t enged megnyitni, viszont **a TVC OS file műveletek egyszerre csak egy nyitott file-t tudnak kezelni**. Ha több file egyidejű megnyitására van szükség (**max 4 file**), mindenképpen a `REG_FUNCTION_EXECUTE` alatti file műveleteket kell használni (10.7).
- A TVC OS függvényei gépi kódból az **`RST $30`** utasítással használhatók: **a meghívandó fgv kódja az utasítás utáni byte a memóriában**, a paramétereket a **B, C, D és E** regiszterek tartalmazhatják.
- A szokásos **CHRIN, CHROUT, OPEN (CREATE, OPEN), CLOSE, BLKIN, BLKOUT és VERIFY** rutinokon túl – melyek az aktuális drive aktuális könyvtárára vonatkozó file műveletek – az alábbi fgv-ek lettek implementálva.
- A „**$57/$D7**”, „**$59/$D9**” stb. alakú kódjelölés a [PDF]-ben a két kód együttes feltüntetése; hogy a két változat pontosan miben különbözik, a [PDF] **nem mondja ki** ⚠. A [TRU] a `$56, $57, $58, $59, $5A, $5B, $5C, $5D, $5E, $5F` változatokat használja az `OS_*` eljárásokban, kivéve `OS_GetPwd` = `$D6`, `OS_ReadDir` = `$D8`, `OS_UnmountDSK` = `$DF`.

**Példa a [PDF]-ből (kód változatlanul):**

```asm
LD DE, $3000
RST $30
DB $D6 ; get_pwd
OR A
JR nz, HIBA
...
```

### 9.1 Függvények

| Kód | Név | INPUT | OUTPUT (`A`, ha más nincs jelezve) |
|---|---|---|---|
| **$D6** | `GET_PWD` | `DE` = pointer egy **legalább 256 byte** hosszú bufferre | `A` = **0** OK: a DE által mutatott terület a full directory nevét tartalmazza (**`/` jellel a végén**), **TVC string**: első byte a hossz, utána max 255 karakter; **$FE** nincs pendrive, pedig USB drive lett kiválasztva; **$EE** IO hiba |
| **$56** | `CH_DIR` | `DE` = pointer egy TVC stringre (relatív vagy abszolút útvonal) | **0** OK; **$ED** a könyvtárváltás nem sikerült; **$FE** nincs pendrive (USB drive-nál). **PSRAM-on ez a fgv hibával tér vissza.** |
| **$57/$D7** | `OPEN_DIR` | nincs input paraméter; **mindig az aktuális könyvtárat (.) listázza** | **$00** OK, a könyvtár olvasásra kész; **$F0** IO hiba; **$EF** nincs pendrive (USB drive-nál) |
| **$D8** | `READ_DIR` | `DE` = pointer egy **legalább 274 byte** hosszú bufferre | **$00** OK (a struktúra valódi adatokkal van feltöltve); **$F1** a bejegyzést nem sikerült olvasni; **$FE** nincs pendrive |
| **$58** | `CLOSE_DIR` | – | **0** OK; egyéb: a lezárás sikertelen |
| **$59/$D9** | `MK_DIR` | `DE` = pointer TVC stringre (relatív vagy abszolút útvonal) | **0** OK; **$EF** nem sikerült; **$FE** nincs pendrive. Csak **USB, PSRAM, DSK** drive-on implementált (flash csak olvasható). |
| **$5A/$DA** | `DELETE` | `DE` = pointer TVC stringre (útvonal, filenév) | **0** OK; **$EF** a törlés nem sikerült; **$FE** nincs pendrive. **File vagy üres könyvtár** törlése; csak USB, PSRAM, DSK. |
| **$5B/$DB** | `RENAME` | `DE` = pointer **két egymást követő TVC stringre**: az első a „miről”, a második a „mire” név | **0** OK; **$EF** nem sikerült; **$FE** nincs pendrive. File vagy könyvtár átnevezése; csak USB, PSRAM, DSK. |
| **$5C/$DC** | `SEEK_FILE` | `DE` = pointer egy **négy byte-os struktúrára**, ahova a filepointert állítani kell | **$00** OK; **$E0** nincs megnyitott file; **$E1** a seek nem sikerült; **$FE** nincs pendrive. Megnyitott file-on belüli aktuális pozíció beállítása. |
| **$5D/$DD** | `GET_IOBASE` | – | **`C` = a kártya IO base címe ($10, $20, …); `A` = $00** |
| **$5E/$DE** | `GET_MEMBASE` | – | **`C` = a kártya mem base címének alsó byte-ja ($40, $70, …); `A` = $00** |
| **$5F** | `MOUNT DSK` | `DE` = pointer TVC stringre: a `.dsk` file neve | **0** OK; **$EF** a felcsatolás nem sikerült. Felcsatol egy `.dsk` fájlt → létrejön a DSK drive. |
| **$DF** | `UNMOUNT DSK` | – | **0** OK; **$EF** nem sikerült. Lecsatolja a DSK drive-ot; ha DSK Drive volt aktív, az aktív drive-ot arra állítja, ahol a felcsatolt `.dsk` file volt. |

**A `READ_DIR` ($D8) által visszaadott könyvtár-struktúra (274 byte):**

| Eltolás | Méret | Mező | Megjegyzés |
|---|---|---|---|
| 0 | **256** | **név** (TVC string) | a file/könyvtár neve; **0 hosszúságú név (a struktúra első byte-ja 0) = a listázás vége** – ezután le kell zárni a könyvtárat a `CLOSE_DIR` hívással |
| 256 | **1** | **attribútum** | teljes csak **USB** esetén; PSRAM drive esetén mindig $00; flash drive esetén $00 (file) vagy $10 (könyvtár). USB: **$01** read only, **$02** hidden, **$04** system, **$10** directory, **$20** archive |
| 257 | **4** | **file méret** | könyvtár esetén nincs feltöltve; flash drive esetén max 2^31−1 (⚠ ld. 15.); fatfs-en 4 GB-nál (exFat) nagyobb file-ok esetén mindig $FFFFFFFF; **alacsonytól a magas helyiértékig** tárolódik: egy `09012345h` hosszú file mérete a memóriában `45 23 01 09` |
| 261 | **13** | **rövid filenév** (TVC string) | csak akkor töltődik ki, ha a file neve **hosszabb, mint 12 karakter** |

*Az eltolások (0/256/257/261) a mezőméretekből számítottak (a [PDF] a sorrendet és méreteket adja: 256 + 1 + 4 + 13 = 274; konkrét eltolásokat nem ír).*

**Könyvtár listázás menete (TVC OS):** `OPEN_DIR` → ismételt `READ_DIR` (amíg az első byte 0 nem lesz) → `CLOSE_DIR` (**OPEN_DIR után mindig meg kell hívni**).

---

## 10. A `REG_FUNCTION_EXECUTE` függvény hívások ([PDF])

A kártya egy nagyon sokoldalú bővítő kártya; regiszterei segítségével a TVC grafikai és hang képességei drasztikusan bővültek, és van egy **saját függvénykönyvtára**, ami a memória kezelést, a grafikai- és fájlműveleteket gyorsítja, bővíti. **A fgv-ek csak belapozott külső (gyors vagy lassú) memória területekről tudják fogadni a paramétereiket.**

A függvény feldolgozása **mindig késleltetett**: a fgv kódja egy queue-ba kerül, és amikor a feldolgozó MCU mag ráér, elkezdi végrehajtani. **Két fgv-t nem szabad egymásra „ráindítani”**, hiszen a paramétereik, visszatérési értékeik nincsenek queue-ban, azok a memóriában összekeveredhetnek.

### 10.1 A hívás lépései

1. **Param start.** Be kell állítani, honnan fogadják a fgv-ek a paramétereket: `REG_FUNCTION_PARAM_START` ($C1). **0–127** értéknél a paramétereket az MCU a **$8000–$BFFF** címre belapozott RAM területről kapja (128 byte-os lépésekben); **128–255** értéknél a **$C000–$FFFF** címek valamelyikéről (szintén 128 byte-os lépésekben). Vannak fgv-ek, amiknek nincs szükségük paraméterre (pl. `clr_text_screen`), de **a fgv hívások egyik feltétele, hogy a kijelölt paraméter terület be legyen lapozva a TVC RAM területére**: ha nincs külső RAM belapozva, akkor még a `clr_text_screen` is **hibával fog visszatérni**.
2. A kiválasztott fgv-t **felparaméterezzük** a kijelölt memóriaterületen.
3. A **fgv kódját beírjuk a `REG_FUNCTION_EXECUTE` ($C0)** regiszterbe. Ennek hatására (kicsivel később) elindul a végrehajtás.
4. Amíg a fgv fut az MCU-n belül, a regiszter értéke (olvasásra) **a beírt fgv kód**. Amint a fgv elkészült, a regiszter értéke **$FF**-re változik, és a visszatérési érték kiolvasható a **`REG_FUNCTION_RESULT`** ($C2) regiszterből. **A visszatérési érték felső bitje ($80) jelzi, hogy történt-e hiba.** (⚠ ld. 15.: több fgv hibakódja < $80.)
5. A **retVal** (visszatérési érték) nem összekeverendő a **kimenő értékekkel (OUTPUT)**: az előbbi csak hibakódot (vagy OK státuszt) ad, az utóbbi a fgv valódi kimenő értékeit tartalmazza (active color, open file ID, stb.). Az **OUTPUT a paraméter terület elején** (a `PARAM_START` címen) jelenik meg.

**Jelölések:** a paraméter neve mögötti zárójeles szám a **hossz byte-ban**; a számok **little-endian** sorrendűek. A 3 byte-os címek: gyors RAM `$000000–$03FFFF` (256 kB); lassú RAM esetén a **23. bit (0x800000) = 1** jelöli a PSRAM-ot ahol a [PDF] ezt kimondja.

**Assembly-váz (a [TRU] `ExecFunction` rutinja alapján, 13.1):** `OUT (BASE+0),$C0` → `OUT (BASE+1),funkciókód` → rövid várakozás → `IN A,(BASE+1)` ismételten, amíg $FF nem jön → `REG_FUNCTION_RESULT` ($C2) olvasása.

### 10.2 Általános rutinok

| Kód | Név | INPUT | OUTPUT | retVal |
|---|---|---|---|---|
| **$00** | `Clear_text_screen` | – | – | mindig 0 |
| **$01** | `Clear_bitmap_screen` | – | – | mindig 0 |
| **$02** | `Print_character_screen_code` | `screen_code` (1) | – | mindig 0 |
| **$03** | `Print_hex_byte` | `byte_value` (1) | – | mindig 0 |
| **$04** | `Print_hex_word` | `word_value` (2) | – | mindig 0 |
| **$05** | `Print_string_screen_code` | `string` (–): null-terminált, képernyő kódokból | – | mindig 0 |
| **$06** | `Print_string_ascii` | `string` (–): null-terminált, ascii jellegű kódokból | – | mindig 0 |
| **$07** | `Get_text_color` | – | `color` (1) a paraméterek **első helyén** | mindig 0 |
| **$08** | `Set_text_color` | `color` (1): `---irgb` formátum | – | mindig 0 |
| **$09** | `Get_XY` | – | `X` (1): oszlop (0–31); `Y` (1): sor (0–23 ⚠) | mindig 0 |
| **$0A** | `Set_XY` | `X` (1), `Y` (1) | – | mindig 0 |
| **$0B** | `Memory_move_short` | `memory_block` (1), `destination` (2), `source` (2), `length` (2) | – | 0 / $81 / $82 |
| **$0C** | `Memory_move_full` | `destination` (3), `source` (3), `length` (3) | – | 0 / $81 |
| **$0D** | `Memory_move_from_slow` | `destination` (3), `source` (3), `length` (3) | – | 0 / $81 |
| **$0E** | `Memory_move_to_slow` | `destination` (3), `source` (3), `length` (3) | – | 0 / $81 |
| **$0F** | `Copy_dir_to_psram` | `path` (n): TVC string, `show_progress` (1) | `progress` (1) | 0 / $80 / $81 / $8x–$9x |
| **$10** | `Replace_pixel_color` | `start_addr` (3), `length` (3), `color_from` (1), `color_to` (1) | – | (a [PDF] nem ad meg) |
| **$11** | `Memory_move_chunks_from_block` | `destination` (3), `source` (3), `chunk_size` (2), `count` (2), `increment` (2) | – | 0 / $81 / $82 / $83 |
| **$12** | `Memory_move_chunks` | `destination` (3), `source` (3), `chunk_size` (2), `count` (2), `increment` (2) | – | 0 / $81 / $82 / $83 |
| **$13** | `Mirror_sprite_phase` | `phase_address` (3), `phase_count` (1), `color_mode` (1), `flip_mode` (1) | – | 0 / $81 |
| **$14** | `zx7Decompress` | `destination` (3), `source` (3) | `decompressed size` (4) | mindig 0 |

**Részletek:**

**`Clear_text_screen` ($00)** – letörli (**$20**-szal tölti fel) a karakter képernyő **screen RAM** területét, kitölti a **screen ColorRAM**-ot az **aktuális font színnel**, és a kurzorpozíciót a bal felső sarokba (0,0) állítja. A törlést a `REG_SCREEN_MAXY` értékétől függően végzi, csak a látható tartományt törli. Nem vár paramétert, mindig 0-val tér vissza.

**`Clear_bitmap_screen` ($01)** – letörli (**$88**-cal tölti fel) a bitmap képernyő RAM területét (**fixen 32768 byte**-ot). Nem vár paramétert, mindig 0. (A $88 két egymás melletti pixelt állít átlátszóra.) A célt a `REG_FUNCTION_BITMAP_BASE` ($C7) határozza meg (ld. 8.5).

**`Print_character_screen_code` ($02)** – beállít egy **képernyő kódot** (nem ASCII karaktert, hanem az aktuális fontkészletben az adott képernyő kód által kijelölt karaktert) az aktuális kurzorpozícióba, majd **növeli az X pozíciót**; ha kell, a következő sorba ugratja a kurzort, ha kell, sort emel (scroll). Pl. a kártya default fontjában a **0-ás képernyő kód az `@` jel, az 1-es az `A` betű**, stb. INPUT: `screen_code` (1). Mindig 0.

**`Print_hex_byte` ($03)** – kiír egy byte-ot hexadecimális formában az aktuális kurzor pozíciótól, az **aktuális karakter színnel (2 színű karakter módban)**; a C/+4-es fontkészlet szerint működik. INPUT: `byte_value` (1). Mindig 0.

**`Print_hex_word` ($04)** – ugyanez 2 byte-os értékre (4 hexa számjegy). INPUT: `word_value` (2). Mindig 0.

**`Print_string_screen_code` ($05)** – képernyő kódokból álló karakterláncot ír a képernyőre; **$00-val kell végződnie**; hossza gyakorlatilag tetszőleges. Mindig 0.

**`Print_string_ascii` ($06)** – „esetlen” konverziót végez ASCII-ról a képernyőkódokra, és egy „rendes”, fordító által befordított karakter stringet próbál a képernyőre kiírni a default (C+4) fontkészlettel. **Speciális karakterek:**

| Kód | Hatás |
|---|---|
| `$04, $13, $05, $18` | kurzor mozgatása a TVC editor parancsok szerint (**jobbra, balra, föl, le**); a képernyő szélein nincs scrollozás |
| `$0C` | képernyőtörlés |
| `$0D` | soremelés, scrollozás, a kurzor a sor elejére ugrik (DOS like) |
| `$20–$3F`, `a–z`, `A–Z` | mint ASCII |
| `$80–$87` | Á, É, Í, Ó, Ö, Ő, Ú, Ü, Ű (TVC szerint) ⚠ (9 betű 8 kódra) |
| `$90–$97` | á, é, í, ó, ö, ő, ú, ü, ű (TVC szerint) ⚠ |
| `$A0–$DF` | a fontkészlet speciális karakterei (leképezve a `$40–$7F` közötti karakterekre) |
| `$F0–$FF` | **aktuális karakterszín** (az alsó 4 bit) |

INPUT: `string` (–): null-terminált. Mindig 0.

**`Get_text_color` ($07)** – a paraméterek első helyére beállítja az aktuális karakterszínt. OUTPUT: `color` (1). Mindig 0.
**`Set_text_color` ($08)** – a paraméterül kapott byte-ot beállítja az aktuális színnek (`---irgb` formátum). Mindig 0.
**`Get_XY` ($09)** – visszaadja az aktuális karakter pozíciókat: `X` (0–31), `Y` (0–23 ⚠). Mindig 0.

**`Set_XY` ($0A)** – beállítja a kurzor pozíciót; az első byte az X, a második az Y.
- `X` (1): **255 → nem változik** az aktuális x pozíció; egyébként **0–31**; ha **32 vagy annál nagyobb (de <255)**, akkor **31** lesz.
- `Y` (1): **255 → nem változik** az y pozíció; egyébként **0–29**; ha **29 vagy annál nagyobb (de <255)**, akkor **29** lesz.
- retVal: mindig 0.

**`Memory_move_short` ($0B)** – **kevesebb, mint 16 kB**-nyi memóriát másol egy kijelölt blokkon belül, figyelembe véve a területek átlapolódását.
- `memory_block` (1): a 16 kB-os blokk, ahol másolni kell (**0–17**). **>15 esetben a felhasználónak kell figyelnie, hogy valóban legyen belapozott lassú RAM.**
- `destination` (2): a blokkon belüli célcím; `source` (2): a blokkon belüli forrás cím; `length` (2): a másolandó hossz.
- retVal: **0** sikeres másolás (vagy ha source és destination ugyanaz, esetleg a length 0); **$81** a memory_block nagyobb mint 17 (a 16. és 17. lapok a lassú RAM területe); **$82** a megadott paraméterekkel a másolás kilógna a blokkból.

**`Memory_move_full` ($0C)** – a **teljes gyors RAM-on belül** másol egy memória blokkot, kezelve az átlapolódást. INPUT: `destination` (3), `source` (3), `length` (3). retVal: **0** siker; **$81** a paraméterekkel kilógunk a 256 kB-os (szigorúan csak gyors RAM) területből.

**`Memory_move_from_slow` ($0D)** – adatmásolás a **lassú RAM-ból a gyors RAM-ba**; **nem kell belapozni sehova semmit.** INPUT: `destination` (3): cél a 256 kB-os gyors RAM-on belül (`$000000 – $100000` ⚠ a [PDF] így írja); `source` (3): forrás a 8 MB-os lassú RAM-on belül (`$000000 – $800000`); `length` (3): méret (`<$100000`). retVal: **0** rendben; **$81** vagy a lassú, vagy a gyors RAM-ból kilógunk.

**`Memory_move_to_slow` ($0E)** – adatmásolás a gyors RAM-ból a lassú RAM-ba. **Figyelem: ez a művelet tönkreteheti a PSRAM-ba bemásolt gyorsító könyvtárat.** INPUT: `destination` (3): cél a 8 MB-os lassú RAM-on belül; `source` (3): forrás a 256k gyors RAM-on belül; `length` (3). retVal: 0 / $81 (mint fent).

**`Copy_dir_to_psram` ($0F)** – a **pendrive (USB drive) aktuális könyvtárának tartalmát bemásolja a lassú RAM-ba (PSRAM-ba)** és **azonnal át is állítja az aktív drive-ot 1-re (PSRAM)**. Ezután a file műveletek cél drive-ja a lassú RAM, az USB port használható egérkezelésre. Ha a `show_progress` nem 0, másolás előtt a képernyő **2 színű text üzemmódba** kapcsol, letörli azt, és a másolás alatt a felső sorban látható az éppen másolt file neve és mérete. Sikeres másolás után a `REG_DRIVE_PSRAM_VALID` nem nullát ad.
- INPUT: `path` (n): TVC string, az aktuális drive-on egy könyvtár neve; **üres stringnél az aktuális könyvtár** tartalmát tölti be (az aktuális drive-ról); `show_progress` (1): 0 = nem jelenik meg a file-ok neve, egyéb: igen.
- OUTPUT: `progress` (1): másolás közben ez a byte frissül azzal a számmal, ahány file-t sikerült felmásolni a psram drive-ra; indulásakor **0** kerül a paraméter lista 0. pozíciójára. („Ez az egyetlen rutin, amiről a TVC tudhat, hogy mikor kezdődött el a végrehajtása, s nem csak a végéről értesülhet.”)
- retVal: **0** sikeres; **$80** PSRAM nem érzékelhető, nincs lassú RAM a rendszerben; **$81** nincs pendrive csatlakoztatva; **$8x–$9x** bármilyen IO hiba esetén a fatfs lib hibakódja + $80.

**`Replace_pixel_color` ($10)** – a gyors RAM-ban **színt cserél (felső- és alsó nibble-t külön-külön)** 16c bitmap képek esetén (bitmap gfx, 16c sprite vagy 16c font képek). INPUT: `start_addr` (3): kezdőcím a gyors RAM-ban (`$000000 – $0FFFFF` ⚠); `length` (3): a blokk mérete; `color_from` (1): a lecserélendő szín (`$00–$0F`); `color_to` (1): amire cserélni kell (`$00–$0F`).

**`Memory_move_chunks_from_block` ($11)** – adott egy memória blokk, melyben a másolandó adat **folyamatosan, hézagok nélkül** helyezkedik el; a rutin ebből a blokkból darabokat (töredékeket) másol egy kijelölt címtől kezdődően, de **a (cél)cím minden töredék másolása után egy adott növekménnyel nő**. Példa: scrollozás során egy bitmap image szélső 8 pixel-oszlopa bemásolódik a képernyő jobb szélére: 4 byte-ot (8 pixelt) bemásolva minden sor végére (128 byte-onként) egy 240×4 byte nagyságú területről.
- INPUT: `destination` (3): a gyors RAM-ban ahová a másolás elkezdődik; `source` (3): gyors vagy lassú RAM, **ha a legmagasabb helyiértékű bit 1, akkor a PSRAM-ból másol**; `chunk_size` (2): a töredék mérete (ennyivel nő a forráscím is a töredékek között); `count` (2): a töredékek száma; `increment` (2): a célcím növekménye egy töredék után (bitmap-be soronként másolva **128**).
- retVal: **0** rendben; **$81** töredék méret, szám vagy a növekmény 0; **$82** a másolás célja kilóg a gyors RAM-ból; **$83** a másolás közben kilógunk a forrás címtartományból.

**`Memory_move_chunks` ($12)** – memória töredékeket másol, de **a forrás- és a célcím is ugyanannyival (a megadott növekménnyel) nő** a töredékek között. Pl. ha a memóriában egy, a képernyőn megjeleníthető képből jóval nagyobb van letárolva, és abból másoljuk ki a megfelelő pixelsort/oszlopot. Ha a forrás és a cél is a gyors RAM-ban van, az átlapolódásokat a rutin figyelembe veszi, és a töredékek másolásának sorrendjét aszerint hajtja végre. INPUT: `destination` (3), `source` (3) (a legmagasabb bit 1 = PSRAM), `chunk_size` (2), `count` (2), `increment` (2). retVal: 0 / $81 / $82 / $83 (mint $11).

**`Mirror_sprite_phase` ($13)** – egy vagy több sprite alakját **tükrözi a memóriában, helyben**. A sprite alakok nem közvetlenül követik egymást, hanem **2c esetben 64 byte-onként, 16c esetben 256 byte-onként**. INPUT: `phase_address` (3): a sprite alak címe a gyors RAM-ban; `phase_count` (1): hány sprite-ot kell tükrözni (egymás után a memóriában, a kezdőcímtől); `color_mode` (1): **2c (0)** vagy **16c (nem 0)**; `flip_mode` (1): **vízszintesen (0)** vagy **függőlegesen (nem 0)**. retVal: **0** ha a phase_count 0, vagy a flip sikeres; **$81** ha az utolsó sprite kibővített fázisa (64 ill. 256 byte) kilógna a 256 kB gyors RAM-ból.

**`zx7Decompress` ($14)** – egy **zx7-tömörített** blokkot csomagol ki egy gyors vagy lassú RAM területről egy gyors vagy lassú RAM területre, közvetlenül. **Túlcsordulásokat nem vizsgál**, potenciálisan veszélyes művelet. INPUT: `destination` (3): a legmagasabb bit 1 → PSRAM (8 MB tartomány), egyébként a 256 kB fastRAM; `source` (3): ugyanígy (a legmagasabb helyiértékű bit a PSRAM-ot jelöli forrásként). OUTPUT: `decompressed size` (4): a kicsomagolt adat mérete – a **bemenő paraméterek után** található a memóriában (nem írja felül őket), 4 byte hosszú, ezért a fgv híváshoz **legalább 10 byte-tal** érdemes számolni. retVal: mindig 0.

### 10.3 Grafikai függvények

A grafikai függvények számára a **látható képernyő (0,0) pontja a bal felső sarok, a (255,239) a jobb alsó sarok**. Ha egy koordináta **16 bites előjeles egész**, a negatív koordináták a 0;0 ponttól balra és/vagy följebb lesznek, egy virtuális képernyőn; a nem a képernyőre eső pontok természetesen nem jelennek meg. **A színeket mindig irgb formátumban kell megadni** és ugyanígy adja vissza a kártya is. **A grafikai rutinok célbuffere („célképe”) mindig a fastRAM-ban található a `REG_FUNCTION_BITMAP_BASE` által kijelölt címen** ($8000-rel osztható kezdőcímen).

| Kód | Név | INPUT | OUTPUT | retVal |
|---|---|---|---|---|
| **$15** | `Get_pen_color` | – | `pen_color` (1) | mindig 0 |
| **$16** | `Set_pen_color` | `pen_color` (1) | – | mindig 0 |
| **$17** | `Get_dot_color` | `x` (1), `y` (1) | `color` (1) | 0 / 1 |
| **$18** | `Set_dot_color` | `x` (1), `y` (1) | – | 0 / 1 |
| **$19** | `Draw_line` | `x1` (2), `y1` (2), `x2` (2), `y2` (2) – 16 bites előjeles | – | mindig 0 |
| **$1A** | `Draw_rectangle` | `x` (2), `y` (2) előjeles; `w` (1), `h` (1) pozitív | – | (nincs megadva) |
| **$1B** | `Fill_rectangle` | `x` (2), `y` (2) előjeles; `w` (1), `h` (1) | – | (nincs megadva) |
| **$1C** | `Draw_multi_line` | `N` (1), majd N×(`xn` (2), `yn` (2)) | – | mindig 0 |
| **$1D** | `Scanline_flood_fill` | `startX` (1), `startY` (1) | – | 0 / 1 / 2 |
| **$1E** | `Draw_ellipse` | `center_x` (2), `center_y` (2), `a` (1), `b` (1) | – | mindig 0 |
| **$1F** | `Fill_ellipse` | mint $1E | – | (nincs megadva) |
| **$20** | `Copy_image_block` | `destX` (2), `destY` (2), `width` (1), `height` (1), `sourceAddr` (3) | – | mindig 0 |
| **$21** | `Copy_sub_image` | `destX` (2), `destY` (2), `dWidth` (1), `dHeight` (1), `srcX` (2), `srcY` (2), `sWidth` (2), `sHeight` (2), `sourceAddr` (3), `opts_defColor` (1) | – | (nincs megadva) |

**`Get_pen_color` ($15) / `Set_pen_color` ($16)** – a rajzolásokhoz használt **tinta (pen)** színének lekérdezése/beállítása.

**`Get_dot_color` ($17)** – a `reg_function_bitmap_base` által kijelölt bitmapban visszaadja az (x; y) pont színét. INPUT: `x` (1), `y` (1): **y kisebb kell legyen, mint maxY**. OUTPUT: `color` (1). retVal: **0** koordináta rendben; **1** ha y ≥ a maxY regiszter értéke.

**`Set_dot_color` ($18)** – beállítja az (x; y) pont színét (a [PDF] szerint a pen színére, ld. [HTML] `SetDotColor`: „Beállítja a pixelt az aktuális toll színére”). INPUT: `x` (1), `y` (1) (y < maxY). retVal: **0** / **1** (y ≥ maxY).

**`Draw_line` ($19)** – vonalat húz két pont között a **beállított tinta színnel**; a pontok a képernyőn kívül is lehetnek. A vízszintes vonalakat (különösen a hosszabbakat) a rutin kicsivel gyorsabban rajzolja, mint a „ferdéket”.

**`Draw_rectangle` ($1A)** – téglalapot rajzol (körvonal) a megadott bal fölső csúcstól a megadott szélességgel és magassággal, az aktuális tinta színnel. `x` (2), `y` (2): 16 bites előjeles; `w` (1), `h` (1): 8 bites pozitív egész.
**`Fill_rectangle` ($1B)** – mint a `draw_rectangle`, de az aktuális tinta színnel a téglalap belsejét is kitölti. Paraméterek ugyanazok.

**`Draw_multi_line` ($1C)** – több egymás utáni vonalat (**törtvonal**) rajzol a megadott pontokkal, az aktuális tinta színnel. **Ha az első és az utolsó pont megegyezik, zárt alakzatot (poligont)** kapunk. INPUT: `N` (1): a pontok száma, **legalább 2**; ezután az alábbi blokk **N-szer** ismétlődik: `xn` (2), `yn` (2) – az n. vonal kezdőpontja (egyben az (n−1). vonal végpontja, ha n>1), 16 bites előjeles. **A paraméter lista `N*4 + 1` byte hosszú** (legalább 9 byte). Mindig 0.

**`Scanline_flood_fill` ($1D)** – kifesti („kiönti”) az aktuális tintaszínnel azt a területet a megadott ponttal kezdődően, ahol a pontszín megegyezik a megadott pont színével. Zárt alakzatok belső színének módosítására. (A szerző szerint ez az implementáció memóriatakarékosabb, mint az egyszerű, stack-es kitöltés.) INPUT: `startX` (1): 8 bites pozitív; `startY` (1): 8 bites pozitív, **nem lehet nagyobb, mint a képernyő magassága**. retVal: **0** rendben; **1** a megadott y koordináta kilóg a képernyőről; **2** memória túlcsordulás történt (volna), a flood fill félúton abbamaradt, túl nagy memória igény miatt.

**`Draw_ellipse` ($1E)** – ellipszis a megadott középpontban a **a (szélesség/2)** és **b (magasság/2)** paraméterekkel; az ellipszis kilóghat a képernyőről. `center_x` (2), `center_y` (2): 16 bites előjeles; `a` (1), `b` (1): 8 bites pozitív. Mindig 0.
**`Fill_ellipse` ($1F)** – mint a `draw_ellipse`, de az aktuális tinta színnel ki is tölti.

**`Copy_image_block` ($20)** – a `reg_function_bitmap_base` által kijelölt bitmapre képet másol úgy, hogy **a forráskép transzparens pixelei nem módosítják a célképet**. A forráskép sorai egymás után, sorfolytonosan helyezkednek el; egy sor **mindig egész byte-ra van kiegészítve** (páratlan pixel szélességnél a sor végén lesz egy „felesleges” pixel – de azt a rutin nem másolja be). **Nem használható, ha a képet átfedéssel önmagára másoljuk.** INPUT: `destX` (2), `destY` (2): 16 bites előjeles; `width` (1), `height` (1): 8 bites pozitív (max 255); `sourceAddr` (3): ha a legfelső bit 1, akkor PSRAM, egyébként fastRAM (fastRAM esetén az érték nem lehet nagyobb 256 kB-nál). Mindig 0.

**`Copy_sub_image` ($21)** – egy képből másol ki egy kisebb darabot; a transzparens pixelek kezelése **opcionális**. Hasonlít a `memory_move_chunks`-hoz, de: a cél és a forrás képnek **lehet más a mérete**; a kezdő pixelt is megadhatjuk (nem csak teljes byte-határról másol); a cél és a forrás pontos kezdőcímét a fgv számolja ki a képernyőkoordináták alapján. **Nem használható, ha a képet átfedéssel önmagára másoljuk.**
- INPUT: `destX` (2), `destY` (2): 16 bites előjeles; `dWidth` (1), `dHeight` (1): a kép mérete, amibe másolunk (8 bites, max 255); `srcX` (2), `srcY` (2): a forrásképből a másolandó darab bal felső sarka (16 bites előjeles); `sWidth` (2), `sHeight` (2): a forráskép szélessége/magassága (16 bites pozitív); `sourceAddr` (3): a forráskép kezdőcíme (a legfelső bit 1 = PSRAM; fastRAM esetén ≤ 256 kB); `opts_defColor` (1): **alsó 4 bit** = azt a színt kapják, azok a pixelek, amelyek nincsenek a forrásképben; **ha a felső 4 bit nulla**, minden pixel megjelenik a célképen úgy, ahogy a forrásképben van; **ha a felső 4 bit nem nulla**, a transzparens pixelek nem változtatnak a célképen.

### 10.4 PSRAM drive műveletek

(Történeti okokból a `copy_dir_to_psram` ($0F) nem itt szerepel, de logikailag ide tartozik.)

| Kód | Név | INPUT | OUTPUT | retVal |
|---|---|---|---|---|
| **$22** | `Create_psram_drive` | `size_in_blocks` | – | 0 / 255 / `err_code` |
| **$23** | `Get_first_usable_psram_pos` | – | `first_usable_psram_pos` (3) | mindig 0 |
| **$24** | `Delete_psram_drive` | – | – | mindig 0 |

**`Create_psram_drive` ($22)** – létrehoz egy **üres PSRAM drive-ot** a paraméterül megadott mérettel **a slowRAM tartomány elejétől kezdve**; egy esetlegesen már létező PSRAM drive-ot letörli. Ha a drive nem foglalja el a teljes PSRAM területet, a mögötte lévő fennmaradó memória a felhasználó számára használható marad. Sikeres végrehajtás után a `REG_DRIVE_PSRAM_VALID` nem nullát ad. INPUT: `size_in_blocks`: a drive mérete **4 kB-os (4096 byte-os) blokkokban**; 8 MB PSRAM esetén **legfeljebb 2048 block**; ennél nagyobb méretnél a fgv hibával tér vissza. (A paraméter hosszát a [PDF] nem adja meg ⚠.) retVal: **0** a drive létrejött; **255** túl nagy méret (−1); `err_code`: valamilyen **LFS hibakód**.

**`Get_first_usable_psram_pos` ($23)** – visszaadja azt a pozíciót a slow RAM-ban, ahonnan kezdve biztonságosan használhatjuk, nem megsértve a korábban létrehozott psram drive-ot. OUTPUT: `first_usable_psram_pos` (3): **0**, ha nincs psram drive létrehozva; esetleg **0x00FFFFFF**, ha már nincs szabad hely a létező psram drive mellett (mögött).

**`Delete_psram_drive` ($24)** – ha létezett PSRAM drive, annak tartalmát megsemmisíti és felszabadítja (**FF-fel tölti fel** a lefoglalt területet, és az első szabad pozíció 0 lesz). Utána a `REG_DRIVE_PSRAM_VALID` nullát ad.

### 10.5 Egyszerű matematikai kifejezés kiértékelése – `Evaluate_math_expression` ($25)

A belső implementáció **32 bites FLOAT-ot** használ, ami kevésbé pontos, mint a TVC belső FLOAT számábrázolása, viszont gyorsabban számol. A kifejezés **fordított lengyel jelöléssel (RPN)** adandó be: a bemenő paraméter lista **számokból, előre kijelölt konstansokból és matematikai műveletekből** álló sorozat, amit egy **0** zár. A kimenet valamilyen egész vagy FLOAT típusú érték.

**Számok** – az első byte a szám típusa, majd maga a szám:

| Típus | Kód | Méret | Leírás |
|---|---|---|---|
| UINT8 | **64** | 1 | előjel nélküli egész |
| INT16 | **65** | 2 | előjeles egész |
| INT32 | **66** | 4 | előjeles egész |
| TVC-FLOAT | **67** | 6 | TVC natív lebegőpontos szám; formátuma a `tvc64k_plus.pdf` könyv 29-es (16.) oldalán, a szimbólumtábla alatti leírásban; BASIC programból egy változó memóriabeli címe a `VARPTR()` fgv-vel határozható meg; **csak bemenő paramétere lehet** egy fgv kiértékelésnek |
| FLOAT | **68** | 4 | az MCU 32 bites lebegőpontos szám |
| VARREF | **69** | 3 | pointer a fastram-ban egy számra (számtípussal együtt, konstansra sem hivatkozhatunk): így egy kifejezésben többször szereplő szám vagy másik kiértékelés eredménye hivatkozható |

⚠ A [PDF] néhány példája (ADD/SUB/MUL/DIV) **16 = UINT8, 17 = INT16** típuskódokat használ, míg a lista és a további példák 64/65-öt; a [TRU] `MATH_TYPE_UINT8`=16 … `MATH_TYPE_FLOAT`=20 (ld. 15. fejezet).

**Konstansok** (mind 1 byte-osak, FLOAT):

| Kód | Érték | Kód | Érték |
|---|---|---|---|
| 128 | 2π | 133 | 0.1 |
| 129 | π | 134 | 1.0 |
| 130 | π/2 | 135 | 10.0 |
| 131 | 0.001 | 136 | 100.0 |
| 132 | 0.01 | 137 | 1000.0 |

**Műveletek** (kódjuk 1 byte):

| Kód | Név | Leírás |
|---|---|---|
| 0 | FINISH | a kifejezés lezárása |
| 1 | ADD | két szám összege. Ha bármelyik paraméter FLOAT vagy TVC-FLOAT, az eredmény FLOAT; különben az eredmény a paraméterek közül a több byte-ból álló egész |
| 2 | SUB | két szám különbsége; eredmény típusa mint az összeadásnál |
| 3 | MUL | szorzat; típus mint az összeadásnál |
| 4 | DIV | hányados; típus mint az összeadásnál; **nullával osztás 11-es hibakódot** eredményez (⚠ a hibakód-lista szerint 10, ld. 15.) |
| 5 / 6 | MAX / MIN | két szám közül a nagyobb / kisebb; típus mint az összeadásnál |
| 7 | ABS | abszolút érték, a bemenő paraméter típusában |
| 8 | SQR | négyzet; típus = a paraméter típusa |
| 9 | SQRT | négyzetgyök; a kimenő paraméter minden esetben FLOAT |
| 10 / 11 / 12 | SIN / COS / TAN | radiánban várja a paramétert; ha a paraméter nem FLOAT vagy TVC-FLOAT, hibával kilép; a visszatérési érték típusa FLOAT |
| 13 | TOINT | az egész részt veszi és INT32 típusra konvertál; hibát ad, ha nem FLOAT/TVC-FLOAT a paraméter |
| 14 | TOFLOAT | az egész számot FLOAT-ra konvertálja; hibát ad, ha nem egész típusú a paraméter |
| 15 | ROUND | FLOAT / TVC-FLOAT számot a legközelebbi egészre kerekíti; a .5-et a nullától messzebb eső egészre |

**Kiértékelés.** A rutin végigmegy az input paramétereken: számot/konstanst a **verembe** (stack) tesz; műveletnél a verem tetejéről kiveszi a művelet paramétereit, elvégzi a műveletet, az eredményt visszateszi. A kifejezés eredménye a **verem tetején** lévő szám; helyes kifejezésnél a végén egyetlen szám marad. **A verem maximális mélysége 32**; ha egy kifejezés ezt meghaladja, hibával ér véget. **Ha `multi_execute` hívásban szerepel**, legalább **5 byte**-ot kell kihagyni a következő fgv híváshoz, mert a kiértékelő előre nem tudja a visszatérési érték típusát – 5 byte-ot (`<típus> + <4 db érték byte>`) feltételez mindenképp (ha a paraméterlista 5 byte-nál nagyobb, nem kell több hely).

**Példák a [PDF]-ből** (a példák szövegét kódjaikkal együtt a 13.3 fejezet tartalmazza; itt röviden):
- `10 + 20` → RPN: `10 20 +` → paraméterlista: `64 10 64 20 1 0`.
- `(10 + 20) * (400 - 30)` → `64 20 64 40 1 65 144 1 64 30 2 3 0` (a [PDF] ezt a sort adja; ⚠ a szöveges magyarázat „20 40 +” és „400 30 −”-et említ, a bájtsor viszont 20-at, 40-et és `65 144 1` = INT16 400-at tartalmaz; ld. 15.).
- `5 * 0.001 * 2π` → `64 5 131 3 128 3 0`; az eredmény (0.031415…) `68 253 173 0 61` (FLOAT).
- `ROUND(SIN(5 * 0.001 * 2π * i) * 100 + 100)` → `68 253 173 0 61 64 i 3 9 136 3 136 1 15 0` (i = 0–199 → eredmény 0–200 közötti egész).

**INPUT:** `math_expression` (n): nullával zárt kifejezés. **OUTPUT:** `<type> <value>`: UINT8, INT16, INT32 vagy FLOAT típus; a `<value>` UINT8 esetén 1 byte, INT16 esetén 2 byte, INT32 és FLOAT esetén 4 byte. Az eredmény **a bemeneti paraméterek helyén** található.

**Visszatérési értékek (hibakódok):**

| Kód | Jelentés |
|---|---|
| 0 | a számolás megtörtént, az eredmény típusa és értéke a bemeneti paraméterek helyén |
| 1 | elfogytak a műveletek, nincs lezárva a kifejezés lista (valószínűleg elrontott kifejezés) |
| 2 | egy paraméteres művelet, de nincs szám a stackben |
| 3 | egész típusú paraméter a sin() fgv-nél (float-nak kellene lennie) |
| 4 | egész típusú paraméter a cos() fgv-nél |
| 5 | egész típusú paraméter a tan() fgv-nél |
| 6 | egész típusú paraméter a toInt() fgv-nél (float-nak kellene lennie) |
| 7 | float típusú paraméter a toFloat() fgv-nél (egésznek kellene lennie) |
| 8 | ismeretlen egy paraméteres fgv hívás |
| 9 | két paraméteres fgv hívás, de csak 1 érték van a stack-ben |
| 10 | osztás nullával |
| 11 | ismeretlen két paraméteres fgv hívás |

### 10.6 Grafikai függvények II – két színnel (pepita kitöltés)

Olyan grafikai függvények, amik a zárt alakzatukat **két színnel, pepita elrendezésben** töltik ki.

| Kód | Név | INPUT | retVal |
|---|---|---|---|
| **$26** | `Fill_triangle_2c` | `x0, y0, x1, y1, x2, y2` (a [PDF]: „(6)”), `two_colors` (1) | (nincs megadva) |
| **$27** | `Fill_box_2c` | `x, y` (4), `w, h` (2), (`two_colors` – ld. szöveg) | (nincs megadva) |
| **$28** | `Scanline_flood_fill_2c` | `x, y` (2), `two_colors` (1) | mint a `Scanline_flood_fill` |
| **$29** | `Memory_move_chunks_2increments` | `destination` (3), `source` (3), `chunk_size` (2), `count` (2), `incrementDest` (2), `incrementSrc` (2) | 0 / $81 / $82 / $83 |

**`Fill_triangle_2c` ($26)** – háromszöget rajzol és tölti ki pepitában a két megadott színnel. **Csak akkor rajzolja meg, ha a csúcsok az óramutató járásával ELLENTÉTES irányban vannak definiálva** (azaz 3D forgatás után, ha a háromszög hátrafelé néz, nem rajzolódik ki). INPUT: `x0, y0, x1, y1, x2, y2` (a [PDF] „(6)”-ot ír; előjeles, 16 bites formában ⚠ – a méret/byte-szám nem egyértelmű: 6 koordináta × 2 byte = 12 byte); `two_colors` (1): **2 db 4 bites szín**, a byte alsó és felső 4 bitjén. **Minden páros sorban a páros y koordinátájú pontok színe a felső 4 bit, a páratlan y-ra az alsó 4 bit színű pont jelenik meg. Páratlan sorokban ez fordítva van.** Ha a `pen_color` **nem 8** (transzparens), a háromszög oldalai is kirajzolódnak a besatírozott rész körül a pen_color színével (csak ha a csúcspontok CCW irányban vannak).

**`Fill_box_2c` ($27)** – mint az egyszínű fill box, plusz `two_colors` paraméter; **a csúcspontok sorrendjére nincs megkötés**. Ha a `pen_color` nem 8, a téglalap oldalai is kirajzolódnak a pen_color színével. INPUT: `x, y` (4): bal felső csúcs, 16 bites előjeles; `w, h` (2): szélesség és magasság **8 bites előjel nélküli**. **A szélesség és a magasság 1-gyel nagyobb értéket jelöl**: pl. 0 szélesség → 1 pixel széles függőleges szakasz; 1 → 2 pixel széles, stb. (A [PDF] felsorolása a `two_colors` paramétert itt nem tünteti fel külön ⚠, de a szöveg szerint van.)

**`Scanline_flood_fill_2c` ($28)** – mint az egyszínű párja, de két színnel, pepitában. **A rutin nem tolerálja, ha olyan színű tartományt kell átszínezni, amelynek színe megegyezik a megadott 2 szín egyikével**; kisebb területet még ki tud színezni, de hamar zátonyra fut, mert könnyen megtelhet a belső stack. INPUT: `x, y` (2): kiindulópont, előjel nélküli 8 bites számokkal (**Y nem lehet nagyobb a beállított terület magasságától**); `two_colors` (1). retVal: mint az egyszínű `scanline_flood_fill`.

**`Memory_move_chunks_2increments` ($29)** – a `memory_move_chunks` ($12) általánosított formája: a source és a destination növekménye **külön-külön** megadható. INPUT: `destination` (3), `source` (3) (a legmagasabb bit 1 = PSRAM), `chunk_size` (2), `count` (2), `incrementDest` (2), `incrementSrc` (2). retVal: 0 rendben; $81 töredék méret/szám/növekmény 0; $82 a cél kilóg a gyors RAM-ból; $83 a forrás címtartományból kilógunk.

### 10.7 File műveletek (kódok $81–$93)

A file műveletek mindig a **`REG_DRIVE_SELECT` által kijelölt drive-ra** értendők. Az **USB (0), a PSRAM (1) és a DSK (3)** drive írható/olvasható, a **flash (2) csak olvasható**; a módosításra irányuló fgv-ek hibával térnek vissza. (Lábjegyzet a [PDF]-ben: **a DSK drive csak akkor írható, ha a forrás file vagy USB, vagy PSRAM drive-on van.**)

**„Óriási trükk”** ([PDF]): az `open_file` és `open_dir` által visszaadott **4 byte-os file és dir handle a kimeneti paraméterek elején** helyezkedik el, ott, ahol a következő file- vagy dir-művelet a bemenő paramétereit várja (és mindig elsőként a file/dir handle-t várják). Ha csak 1 file-lal dolgozunk, ezt a 4 byte-os azonosítót **nem kell mozgatni, másolgatni**. (A [PDF] „REG_FUNCTION_SELECT” regisztert említ – elírás a `REG_FUNCTION_EXECUTE` helyett ⚠.)

| Kód | Név | INPUT | OUTPUT | retVal |
|---|---|---|---|---|
| **$81** | `Open_file` | `mode` (1), `type` (1), `filename` (n+1) | `file_handle` (4), `file_size` (4), `file_name` (max 256) | 0 / hibakód+$80 |
| **$82** | `Close_file` | `file_handle` (4) | – | 0 / hibakód+$80 |
| **$83** | `Read_file` | `file_handle` (4), `block_size` (2), `buffer` (n) | `file_handle` (4), `read_bytes` (2), `buffer` | 0 / hibakód+$80 |
| **$84** | `Write_file` | `file_handle` (4), `block_size` (2), `block` | `file_handle` (4), `written_bytes` (2) | 0 / $8A / fatFS+$80 |
| **$85** | `Open_dir` | `path` (n+1) | `dir_handle` (4) | 0 / hibakód+$80 |
| **$86** | `Close_dir` | `dir_handle` (4) | – | 0 / hibakód+$80 |
| **$87** | `Read_dir` | `dir_handle` (4) | `dir_handle` (4), `file_name` (256), `file_type` (1), `file_size` (4), `short_name` (13) | 0 / hibakód+$80 |
| **$88** | `Write_file_source` | `file_handle` (4), `block_len` (3), `source` (3) | `file_handle` (4), `written_bytes` (3) | 0 / $8A / FatFS+$80 |
| **$89** | `Read_file_dest` | `file_handle` (4), `block_len` (3), `destination` (3) | `file_handle` (4), `read_bytes` (3) | 0 / hibakód+$80 |
| **$8A** | `File_seek` | `file_handle` (4), `file_pos` (4) | `file_handle` (4) | 0 / hibakód+$80 |
| **$8B** | `Getcwd` | – | `current_working_dir` (1+n) | 0 / hibakód+$80 |
| **$8C** | `Chdir` | `new_path` (TVC string) | – | 0 / hibakód+$80 |
| **$8D** | `Mkdir` | `dir_name` (1+n) | – | 0 / hibakód+$80 |
| **$8E** | `Delete` | `file_name` (1+n) | – | 0 / hibakód+$80 |
| **$8F** | `Rename` | `name_from` (1+n), `name_to` (1+m) | – | 0 / hibakód+$80 |
| **$90** | `Getstat` | `file_name` (1+n) | `file_name` (1+n), `file_attrib` (1), `file_size` (4), `short_filename` (13) | 0 / hibakód+$80 |
| **$91** | `Sync` | – | – | 0 / hibakód+$80 |
| **$92** | `Mount DSK` | `file_name` (1+n) | – | 0 / hibakód+$80 |
| **$93** | `Unmount DSK` | – | – | 0 / hibakód+$80 |

**`Open_file` ($81)** – file megnyitása olvasásra vagy írásra. **Írásra csak az USB, PSRAM és DSK drive-on** lehet file-t megnyitni / adatot menteni.
- `mode` (1): az alábbi értékek **binárisan VAGY-olt összege** (forrás: fatFS library, ff.h, FA_nnn): **$00** OPEN_EXISTING (létező file megnyitása); **$01** READ; **$02** WRITE; **$04** CREATE_NEW (új file létrehozása); **$08** CREATE_ALWAYS (létrehozás, ha létezett, tartalmát törli); **$10** OPEN_ALWAYS (létrehozás, ha létezett, elkezdi felülírni a tartalmát); **$30** OPEN_APPEND (létező file megnyitása, a file-hoz hozzáír – auto seek a végére).
  - Példák: létező, olvasásra nyitandó file: **$01**; létező, felülírandó file: **$0A**; új file-t szeretnénk létrehozni, ha már létezik, legyen hiba: **$06**.
- `type` (1): ha **.cas** file-t kell létrehozni, a cas file típusa: **$01 vagy $11** (buffered, un-buffered). **Olvasásra nyitáskor a type paramétert figyelmen kívül hagyja.**
- `filename` (n+1): a file neve TVC string formában (hossz + karakterek).
- **Olvasásra nyitás esetén:** a file neve végződhet `*`-gal – ekkor az **első olyan file-t nyitja meg a kártya, ami a `*` előtti stringgel egyezik**; a file név nem feltétlenül tartalmaz kiterjesztést – ekkor az **első illeszkedő `.cas` file**-t nyitja meg (a `filenév*` esetben viszont nem csak a .cas file-ok között keres: megtalálja pl. a `filenév.bin` file-t is, amit a LOAD parancs nem tud betölteni); ha a megtalált file `.cas`, **az első 128 byte-ot a kártya a megnyitás során csendben átugorja**.
- OUTPUT: `file_handle` (4): a file azonosító; egy drive-on egyszerre **4 file** lehet nyitva; `file_size` (4): a megnyitott file mérete (írás esetén nincs kitöltve; ha nagyobb, mint 2^32−1 (exFat USB), fixen 2^32−1; **flash drive esetén a legnagyobb file méret 2^30−1**); `file_name`: a megtalált file valódi neve, TVC string (max 256 byte).
- retVal: **0** file open sikeres; **hibakód + $80**: hiba.

**`Close_file` ($82)** – egy korábban megnyitott file lezárása. INPUT: `file_handle` (4). retVal: 0 / hibakód+$80.

**`Read_file` ($83)** – egy olvasásra megnyitott file-ból olvas egy adatblokkot. **A blokkméret maximum kb. 1,5 kB (6×256 − 2), azaz `block_size` ≤ 1534 byte**; a fgv a beolvasott blokkot a kijelölt **paraméter területre** másolja. INPUT: `file_handle` (4), `block_size` (2), `buffer` (n). OUTPUT: `file_handle` (4) (érintetlen), `read_bytes` (2), `buffer` (read_bytes: a beolvasott adat).

**`Write_file` ($84)** – egy írásra megnyitott file-ba ír adatblokkot. **A blokkméret maximum kb. 1,7 kB (7×256 − 6), azaz `block_size` ≤ 1786 byte.** Csak USB, PSRAM és DSK drive-on lehet file-t írni. INPUT: `file_handle` (4), `block_size` (2), `block` (block_size). OUTPUT: `file_handle` (4), `written_bytes` (2) (jó esetben ugyanannyi, mint a `block_size`). retVal: 0; **$8A** csak olvasható drive; fatFS hibakód + $80.

**`Open_dir` ($85)** – könyvtár megnyitása olvasásra (mielőtt egyesével olvasnánk a bejegyzéseket, meg kell nyitni, majd munka végeztével a `close_dir`-rel le kell zárni). INPUT: `path` (n+1): TVC string; ha nem `/` jellel kezdődik, relatív útvonal. A relatív útvonalak kezelését a slowRAM és flash drive esetén a kártya implementálja, USB drive esetén a fatFS library (különbségek lehetnek, de az egyszerű esetek azonosan működnek). OUTPUT: `dir_handle` (4).

**`Close_dir` ($86)** – INPUT: `dir_handle` (4). retVal: 0 / hibakód+$80.

**`Read_dir` ($87)** – egy könyvtárbejegyzés olvasása a megnyitott könyvtárból. Ha elértük a könyvtár végét, a `file_name` **0 hosszúságú** lesz (első byte 0). OUTPUT: `dir_handle` (4) (érintetlen); `file_name` (256): TVC string (max 255 hosszú név; fix 256 byte); `file_type` (1): a bejegyzés típusa; USB drive esetén a FatFS ff.h szerint (**01-RO, 02-HID, 04-SYS, 10-DIR, 20-ARC**); slowRAM-ban csak **$01** (file, readonly); flash drive: **$01** (file, readonly) vagy **$10** (directory); `file_size` (4): ha file típusú a bejegyzés, a file mérete (flash: max 2^30−1; USB és slowRAM: max 2^31−1); `short_name` (13): csak akkor van kitöltve, ha a `file_name` hosszabb, mint 12 karakter (nem fér a 8.3 formátumba); ezzel a névvel az **USB drive** engedi a file műveleteket, slowRAM és flash esetén csak jelzés értékű (nincs implementálva a „fileOpen on short name”). retVal: **0** ha sikerült; **⚠ 0 jön vissza akkor is, ha már vége a katalógusnak!** (a lista végét a 0 hosszúságú név jelzi).

**`Write_file_source` ($88)** – adatblokk írása korábban megnyitott file-ba **fast- vagy slowRAM** területről. A blokk méretének felső korlátja fastRAM esetén 256 kB. **Gyorsabb, mint a sima `write_file`**, mert abban a kiírandó adatot át kell másolni egy, az MCU által is olvasható memória területre (az IO ROM felső 1,5 kB-ja). Csak USB, PSRAM, DSK. INPUT: `file_handle` (4); `block_len` (3); `source` (3): a blokk kezdőcíme a fastRAM-ban (`$000000–$0003FFFF`); **slowRAM-hoz a 23. bitet 1-re kell állítani** (pl. `0x8A0000` = a PSRAM `0x0A0000` címe). OUTPUT: `file_handle` (4), `written_bytes` (3). retVal: 0; **$8A** csak olvasható drive; FatFS hibakód + $80.

**`Read_file_dest` ($89)** – adatblokk beolvasása olvasásra megnyitott file-ból a megadott **fastRAM vagy slowRAM** területre. FastRAM esetén a blokk nem lóghat ki a fastRAM-ból (max 256 kB). **Gyorsabb, mint a `read_file`** (abban a beolvasott adatot be kell másolni a paraméter területre), és nagyobb blokkokat is be tud olvasni. **PSRAM célcímnél a programozó feladata, hogy ne írja felül egy esetleg létező PSRAM drive adatait.** INPUT: `file_handle` (4); `block_len` (3) (max 256 kB); `destination` (3): fastRAM `0x000000–0x0003FFFF`; slowRAM-hoz a 23. bit = 1 (pl. `0x8A0000`). OUTPUT: `file_handle` (4), `read_bytes` (3). retVal: **0** ha az olvasás sikeres volt – **még akkor is 0, ha elértük a file végét és nem olvastunk vissza annyi byte-ot, mint a block_len**; hibakód+$80 egyébként.

**`File_seek` ($8A)** – a megnyitott file-t a megadott pozícióba állítja; a következő olvasás (írás) onnan történik. INPUT: `file_handle` (4), `file_pos` (4): az új file pozíció (alacsony helyiértéktől a magas felé). OUTPUT: `file_handle` (4) – változatlan.

**`Getcwd` ($8B)** – az aktuális munkakönyvtár. OUTPUT: `current_working_dir` (1+n): TVC string, max 255 byte.

**`Chdir` ($8C)** – az aktuális munkakönyvtár váltása. **PSRAM drive nem implementálja.** INPUT: `new_path`: TVC string; `/` jellel kezdve abszolút; ha a jelenlegi könyvtáron belül akarunk újba váltani, engedélyezett a `*` jel a könyvtárnév végén – ekkor az első illeszkedő könyvtárba vált be a kártya az adott drive-on (**USB vagy Flash**).

**`Mkdir` ($8D)** – új könyvtár; csak USB, PSRAM, DSK. INPUT: `dir_name` (1+n): TVC string, abszolút vagy relatív.
**`Delete` ($8E)** – file vagy (üres) könyvtár törlése; csak USB, PSRAM, DSK. INPUT: `file_name` (1+n).
**`Rename` ($8F)** – file vagy könyvtár átnevezése; csak USB, PSRAM, DSK. INPUT: `name_from` (1+n), `name_to` (1+m).

**`Getstat` ($90)** – egy file létezését, attribútumait lehet lekérdezni. INPUT: `file_name` (1+n). OUTPUT: `file_name` (1+n): a file teljes neve (**USB, flash: max 255 hosszú, PSRAM: max 31 hosszú**); `file_attrib` (1): ld. dir entry; `file_size` (4); `short_filename` (13): ha a file_name hosszabb, mint 13; csak USB drive esetén használható fel OPEN hívásra. retVal: **0** file/dir létezik, OUTPUT kitöltve; hibakód+$80: nem létezik, vagy más hiba.

**`Sync` ($91)** – a filerendszerre írt adatot az esetleges memória cache-ből valóban kiírja az USB drive-ra. **Az írásra megnyitott file CLOSE hívása automatikusan kiírja az adatokat.** **Csak USB drive** esetén implementált.

**`Mount DSK` ($92)** – egy `.dsk` file-t csatol fel és abból létrehozza a DSK Drive-ot; siker után a `REG_DRIVE_DSK_VALID` nem nullát ad. INPUT: `file_name` (1+n): a `.dsk` file neve. retVal: 0; hibakód+$80: a file nem `.dsk` file, vagy más hiba.

**`Unmount DSK` ($93)** – lecsatolja a DSK Drive-ot; ha DSK Drive volt aktív, az aktív drive-ot arra állítja, ahonnan a .dsk drive fel volt csatolva; a `REG_DRIVE_DSK_VALID` ezután 0-t ad. retVal: 0; hibakód+$80: **nincs felcsatolt DSK Drive**.

---

## 11. IO műveletek emulátor készítőknek – a `REG_USB_MSC_CMD` ($D6) ([PDF] „IO Műveletek emulátor készítőknek”)

Van egy **harmadik módja** az alacsony szintű file műveleteknek, de azt a mezei felhasználók nem tudják használni. Az egyes implementált TVC OS I/O műveleteknek olyan alacsony szintű kártya elérés kell, ami **nem használja a TVC saját RAM-ját**, azaz nincs hatással az éppen futó programra / TVC ROM függvényekre.

- Ehhez van egy **speciális RAM terület az IO ROM területen**, amit a Z80 csak akkor ér el, ha a **TVC IO ROM be van lapozva** (pl. amikor épp egy TVC OS fgv hívás történik, mondjuk a LOAD során). A paraméterátadás ezen a speciális RAM területen történik. Mérete **2 kB**, amiből **256 byte-ot a kártya saját célra** használ, változók tárolására.
- A hívás: a ROM rutin a **$D900** címtől kitölti az **input** paramétereket (lényegében ugyanúgy, mint a fgv hívásoknál), majd a **`REG_USB_MSC_CMD`** regiszterbe beírja az utasítás kódját. Az input paramétert a kártya mindig a **$1900 IO ROM címtől (TVC cím: $D900)** várja, az outputot a **$1A00 címtől (TVC cím: $DA00)** adja vissza ugyanabban a formában, mint a fgv hívásoknál.
- Mivel itt nincsenek speciális rutinok, a file műveletek **1-től kezdődnek** (szemben a fgv hívásokkal, ahol $81-gyel): a fgv kódnak **$80-nal kevesebbet** kell megadni. Pl. `MSC_FOPENFILE` = **$01**, `MSC_FSEEK` = **$0A**.
- A `REG_USB_MSC_CMD` által elfogadott kódok (a [PDF] enum-ja, $01-től folyamatosan, az utolsó = $13):

| Kód | Név | Megfelelő fgv |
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

(A kódok a felsorolás sorrendjéből és a [PDF] megjegyzéséből — `MSC_FOPENFILE` = $01, `MSC_FSEEK` = $0A, `MSC_UMOUNT_DSK` = $13 — következnek; a „megfelelő fgv” oszlop a „−$80” szabályból.)

- Ebből látszik, **miért lassabb egy $1000 hosszú blokk beolvasása a TVC OS fgv-vel, mint a `read_file_dest` hívással**: (1) a kártya által implementált TVC OS block read fgv csak **1 kB-os blokkmérettel** dolgozik, azaz a $1000 méretű blokkot 4 blokk-olvasással tölti be; (2) minden olvasás után be kell másolnia a megfelelő területre a TVC címterén belül. Ha ez a terület a TVC belső RAM-ja, nincs választás; ha viszont a kártya fastRAM területe a cél, akkor is 4-szer kell másolnia a $DA00 területről a célterületre – ez elkerülhető a `read_file_dest` ($89) hívással, mert ekkor az adat azonnal a megadott címen jelenik meg, a Z80-nak nem kell másolgatnia.
- **A regiszter neve félrevezető:** nem csak az USB drive-on hajtja végre a parancsokat, hanem **mindig az aktív drive-on** (próbálja meg végrehajtani).
- Memória-térkép az IO ROM ablakban: az IO ROM terület a TVC-ben **$D800–$DFFF** ([HTML] `SetRomPage`: „TVC ablak 8 kB (6 kB ROM + 2 kB work RAM a $D800–$DFFF címen)”); a `REG_DRIVE_SELECT` tükre a **$D810** cím; az input a $D900-tól, az output a $DA00-tól. A kártya saját változóinak területe: az IO RAM 256 byte-ja (a [PDF] pontos címét nem adja meg ⚠).

---

## 12. TRSE: a `TVC256K.tru` unit API-ja ([HTML]; kompakt összefoglaló)

A [HTML] a `TVC256K.tru` unit **171 eljárását/függvényét** dokumentálja (a [TRSE] tananyag 6.6 fejezete ennek rövid ismertetése). A unit a kártyát a fenti regiszterek és fgv-ek fölött burkolja; a paraméterek a unit **globális változóin** keresztül mennek (`global`), a hívás `TVC256K::Név(...)` alakú. **Az alábbi táblázat csak névjegyzék + egysoros cél**: ahol a „PDF fgv” oszlop kitöltött, a részleteket (paraméterek, hibakódok) a 10. fejezet adja, nem ismétlem.

Fontos tudnivalók a unit használatához (a [HTML] / [TRU] szerint):
- `DetectCard()` a base portot adja vissza ($10/$20/$30/$40, 0 = nincs kártya) és beállítja a belső `BasePort`-ot; `SetBasePort(Slot)` kézzel állítja (`BasePort := (Slot + 1) shl 4` [TRU]). Alapértelmezett `BasePort` = $10, `ParamPtr` = $8000 [TRU].
- `GetCursorXY()` és `GetMouseDelta()` az eredményt a `TVC256K::StartX` / `TVC256K::StartY` globális változókba teszi.
- A [HTML]-ben a `SetDriveSelect` / `SetDrive` csak 0 = USB, 1 = PSRAM, 2 = Flash értékeket említ (DSK = 3 nincs; ⚠ ld. 15.). `SetDrive` a $C5 regiszteren kívül a `$D810` tükörbájtot és a paraméterlapot ($8000) is beállítja.
- Konstansok a unitban [TRU]: `REG_*` a 8. fejezet szerint ($00 … $E0), `MATH_TYPE_*` (16–20 ⚠), `MATH_CONST_*` (128–137), `MATH_OP_*` (0–15), `SID_*` (ld. 8.7). Néhány regiszternév a unitban **alias**: pl. `REG_SPRITE_FG_LOW` = `REG_SPRITE_FOREGROUND_LOW` ($92), `REG_SPRITE_SP_COLL_LOW` = `..._COLLISION_LOW` ($96), `REG_SPRITE_SP_IRQ_LOW` = `..._IRQMASK_LOW` ($9A), `REG_SCREEN_LINE_Y` = `REG_SCREEN_Y` ($A8), `REG_MEMORY_PSRAM_P2_LOW` = `REG_MEMORY_MAP_8M_P2_LOW` ($B2), `REG_MEMORY_PSRAM_SIZE` = `..._SIZE_IN_MB` ($B6), `REG_FUNCTION_MULTI_EXEC` = `..._MULTI_EXECUTE` ($C6), `REG_SCREEN_SCREEN_BASE` = `..._BASE_ADDR` ($A1), `REG_SCREEN_COLOR_BASE` = `REG_SCREEN_SCREEN_COLOR_BASE_ADDR` ($A2), `REG_SCREEN_FONT_BASE` ($A3), `REG_SCREEN_BITMAP_BASE` ($A4) [TRU].
- A `[TRU]`-val jelölt leírások a unit forrásának kommentjéből valók (a [HTML]-ben ezek a bejegyzések leírás nélkül szerepelnek). **23 bejegyzés a [HTML]-ben szerepel, de a repó `TVC256K.tru` (v0.22) fájljában nincs meg** (ld. 15.): `MapCardMemory`, `UnmapCardMemory`, `ReadCardByte`, `WriteCardByte`, `FillTriangle2C`, `FillBox2C`, `FillRect2C`, `ScanlineFloodFill2C`, `MirrorSpritePhaseEx`, `MemoryMoveChunks2Increments`, `GetOpenFileSize`, `GetDirEntryNamePtr`, `GetDirEntryAttrib`, `GetDirEntrySize`, `GetDirEntrySizeHigh`, `GetStatSizeHigh`, `SetRegisterIncrement`, `SetRegisterIncrementSec`, `GetUsbStatus`, `IsUsbMouseConnected`, `IsUsbDriveConnected`, `GetMouseWheel`, `CopyDirToPSRAMEx`. Az alábbi sorokban a „(nincs leírás a forrásokban)” azt jelenti, hogy sem a [HTML], sem a [TRU] nem ad szöveget – **a név alapján nem találok ki viselkedést**.

#### 12.1 Detektálás és regiszter-hozzáférés (nem a PDF függvénylistájából)

| # | Szignatúra | Cél | PDF fgv |
|---|---|---|---|
| 0 | `function DetectCard() : byte;` | TVC256k++ kártya automatikus detektálása a slotokban. |  |
| 1 | `procedure SetBasePort(Slot : global byte);` | I/O Alap-port manuális beállítása slot számozás alapján. |  |
| 2 | `procedure WriteReg(Reg, Val : global byte);` | Belső regiszter írása a kártyán. |  |
| 3 | `function ReadReg(Reg : global byte) : byte;` | Belső regiszter olvasása a kártyáról. |  |
| 8 | `procedure WriteRegSec(Reg, Val : global byte);` | Másodlagos I/O regiszter-készlet írása (Megszakításokhoz ajánlott). |  |
| 9 | `function ReadRegSec(Reg : global byte) : byte;` | Másodlagos I/O regiszter-készlet olvasása (Megszakításokhoz ajánlott). |  |
| 105 | `procedure SetAutoInc(Val : global byte);` | Hardveres automatikus címnövelési (léptetési) lépésköz beállítása. |  |
| 164 | `procedure SetRegisterIncrement(RegIncVal : global byte);` | (nincs leírás a forrásokban) |  |
| 165 | `procedure SetRegisterIncrementSec(RegIncVal : global byte);` | (nincs leírás a forrásokban) |  |
| 4 | `procedure MapCardMemory();` | (nincs leírás a forrásokban) |  |
| 5 | `procedure UnmapCardMemory();` | (nincs leírás a forrásokban) |  |
| 6 | `function ReadCardByte(Addr : global integer) : byte;` | (nincs leírás a forrásokban) |  |
| 7 | `procedure WriteCardByte(Addr : global integer; Val : global byte);` | (nincs leírás a forrásokban) |  |
| 138 | `procedure GetFwVersion();` | Firmware verzió a globális FwMajor és FwMinor változókba [TRU] |  |
| 136 | `function GetFwVersionMajor() : byte;` | Firmware főverzió ($C3 regiszter) [TRU] |  |
| 137 | `function GetFwVersionMinor() : byte;` | Firmware alverzió ($C4 regiszter) [TRU] |  |

#### 12.2 Memória-lapozás és IO ROM

| # | Szignatúra | Cél | PDF fgv |
|---|---|---|---|
| 10 | `procedure SetP2FastPage(Page : global byte);` | Gyors-RAM (256kB MCU RAM) lapozása az U2 tartományba ($8000-$BFFF). |  |
| 11 | `procedure SetP3FastPage(Page : global byte);` | Gyors-RAM (256kB MCU RAM) lapozása az U3 tartományba ($C000-$FFFF). |  |
| 12 | `procedure SetP2SlowPage(PageLow, PageHigh : global byte);` | Lassú-RAM (8MB PSRAM) lapozása az U2 tartományba ($8000-$BFFF). |  |
| 13 | `procedure SetP3SlowPage(PageLow, PageHigh : global byte);` | Lassú-RAM (8MB PSRAM) lapozása az U3 tartományba ($C000-$FFFF). |  |
| 97 | `procedure SetRomPage(Page : global byte);` | IO ROM lap beállítása ($B7 regiszter). |  |
| 150 | `function GetPsramSizeMB() : byte;` | PSRAM mérete MB-ban ($B6); jellemzően 8 [TRU] |  |

#### 12.3 Sprite-ok

| # | Szignatúra | Cél | PDF fgv |
|---|---|---|---|
| 14 | `procedure SetSpritePos(SpriteId : global byte; SpriteX, SpriteY : global integer);` | Sprite X és Y koordinátáinak beállítása. |  |
| 15 | `procedure EnableSprite(SpriteId, Enable : global byte);` | Sprite ki- és bekapcsolása. Azonnali hatású. |  |
| 16 | `procedure SetSpritePhase(SpriteId, Phase : global byte);` | Sprite fázisának (alakzatának) kiválasztása. |  |
| 17 | `procedure SetSpriteColorMode(SpriteId, Mode16c : global byte);` | Sprite színmódjának beállítása. Azonnali hatású. |  |
| 18 | `procedure SetSpriteForeground(SpriteId, Fg : global byte);` | Sprite előtér/háttér pozicionálása a grafikához képest. |  |
| 19 | `function GetSpriteSpCollisions() : integer;` | Sprite-Sprite ütközési regiszter lekérdezése. |  |
| 20 | `function GetSpriteBgCollisions() : integer;` | Háttér-Sprite ütközési regiszter lekérdezése. |  |
| 106 | `procedure SetSpriteEnableMask(LowMask, HighMask : global byte);` | Sprite-ok engedélyezési bitmaszkjának beállítása. |  |
| 107 | `procedure SetSpriteColorModeMask(LowMask, HighMask : global byte);` | Sprite-ok színmód bitmaszkjának beállítása (16 színű vs 2 színű). |  |
| 108 | `procedure SetSpriteColor(SpriteId, Color : global byte);` | Egyedi 2-színű sprite rajzolási színének beállítása ($40..$4F regiszterek). |  |
| 109 | `procedure SetAllSpritePhases(Val : global byte);` | Mind a 16 sprite fázisának egyidejű beállítása hardveres auto-incrementtel ($50 regiszter). |  |
| 140 | `procedure SetSpriteForegroundMask(LowMask, HighMask : global byte);` | Sprite foreground maszk ($92, $93) [TRU] |  |
| 141 | `procedure SetSpriteSpIRQMask(LowMask, HighMask : global byte);` | Sprite–sprite ütközési IRQ maszk ($9A, $9B) [TRU] |  |
| 142 | `procedure SetSpriteBgIRQMask(LowMask, HighMask : global byte);` | Sprite–háttér ütközési IRQ maszk ($9C, $9D) [TRU] |  |
| 115 | `procedure UploadSprite(SrcAddr : global integer; DestPhase, PhaseCount, Is16Color : global byte);` | Sprite adatok feltöltése memóriából a FastRAM sprite területére. |  |
| 116 | `function LoadSpriteFile(PathPtr : global integer; DestPhase, PhaseCount, Is16Color : global byte) : byte;` | Sprite adatok betöltése fájlból a FastRAM sprite területére; 0 = siker [TRU] |  |
| 120 | `function LoadSpriteFromBMP(PathPtr : global integer; DestPhase, PhaseCount : global byte) : byte;` | 16x16-os 16 színű sprite-ok betöltése BMP fájlból a sprite memóriába; 0 = siker [TRU] |  |
| 54 | `procedure MirrorSpritePhase(SrcAddr : global integer; Count, Is16Color, FlipMode : global byte);` | Sprite fázis(ok) tükrözése a memóriában helyben ($13 funkció). | $13 |
| 55 | `procedure MirrorSpritePhaseEx(Page : global byte; SrcAddr : global integer; Count, Is16Color, FlipMode : global byte);` | Sprite fázis(ok) tükrözése tetszőleges FastRAM lapon helyben ($13 funkció). | $13 |

#### 12.4 Képernyő, képbetöltés, rasztersor

| # | Szignatúra | Cél | PDF fgv |
|---|---|---|---|
| 21 | `procedure SetVideoMode(Mode : global byte);` | TVC256k++ overlay videó üzemmód beállítása. |  |
| 22 | `procedure SetBorderColor(Color : global byte);` | Bővített keret színének beállítása (IRGB formátumban). |  |
| 23 | `procedure SetScroll(ScrollX, ScrollY : global byte);` | Képernyő finom eltolása (Scroll). |  |
| 110 | `procedure SetScrollX(Val : global byte);` | Horizontális finom scroll (görgetés) regiszter beállítása ($A5). |  |
| 147 | `procedure SetScrollY(Val : global byte);` | Y finomgörgetés + keretszélesítés ($A6) [TRU] |  |
| 24 | `procedure SetFuncBitmapBase(Val : global byte);` | Hardveres rajzoló rutinok célterületének (pufferének) beállítása. |  |
| 143 | `procedure SetScreenBaseAddr(BaseVal : global byte);` | ScreenRAM báziscím ($A1): cím = BaseVal × $400 [TRU] |  |
| 144 | `procedure SetScreenColorBaseAddr(BaseVal : global byte);` | ColorRAM báziscím ($A2): cím = BaseVal × $400 [TRU] |  |
| 145 | `procedure SetFontBaseAddr(BaseVal : global byte);` | Font báziscím ($A3): cím = BaseVal × $800 [TRU] |  |
| 146 | `procedure SetBitmapBaseAddr(BaseVal : global byte);` | Bitmap báziscím ($A4): 0..3 [TRU] |  |
| 149 | `procedure SetScreenMaxY(MaxY : global byte);` | Képernyőmagasság ($A9); 2..240, alapérték 240 [TRU] |  |
| 111 | `procedure WaitRasterLine(Val : global byte);` | Várakozás a megadott rasztersor (képpontsor) eléréséig ($A8 regiszter). |  |
| 148 | `function GetRasterLine() : byte;` | Az MCU által éppen feldolgozott rasztersor ($A8); értéke 21..255 és 0..6 [TRU] |  |
| 112 | `function LoadBMP(PathPtr : global integer) : byte;` | 256x240 felbontású, 16 színű BMP kép közvetlen betöltése a VRAM memóriába ($8000..$F780). |  |
| 113 | `function LoadFlashBMP(DirPathPtr, FileNamePtr : global integer) : byte;` | 256x240 16 színű BMP kép betöltése közvetlenül a beépített Flash (Drive 2) tárolóról. |  |
| 117 | `procedure BackupBitmapScreen(BufferBlock : global byte);` | A Mode 3 képernyő mentése a FastRAM egy háttérpufferébe ($0C DMA másolás); `BufferBlock` 1 = 4. FastRAM lap, $010000 [TRU] |  |
| 118 | `procedure RestoreBitmapScreen(BufferBlock : global byte);` | A Mode 3 képernyő visszaállítása a háttérpufferből [TRU] |  |
| 119 | `function LoadBMPCustom(PathPtr, DestAddr, Width, Height, LinePitch : global integer) : byte;` | Tetszőleges méretű 16 színű BMP beolvasása a FastRAM-ba, `LinePitch` sortávolsággal; 0 = siker [TRU] |  |
| 121 | `procedure PackBitmapRows(DestAddr, SrcAddr, BlockLen, Height, LinePitch : global integer);` | Képsorok átrendezése/tömörítése a FastRAM-ban ($0C DMA másolással) [TRU] |  |

#### 12.5 Függvényhívás-vezérlés és drive-kiválasztás

| # | Szignatúra | Cél | PDF fgv |
|---|---|---|---|
| 25 | `procedure SetDriveSelect(Val : global byte);` | Aktív fájlkezelő meghajtó kiválasztása. Memóriába ágyazva a $D810 címen. |  |
| 83 | `procedure SetDrive(Val : global byte);` | Aktív meghajtó váltása teljes regiszter és memória szinkronizációval. |  |
| 26 | `procedure SetParamStartPage(Page : global byte);` | MCU funkciók paraméter-kezdőcímének beállítása (Little-endian paraméterek). |  |
| 27 | `procedure ExecFunction(FuncCode : global byte);` | Hardveres MCU funkció indítása és megvárása. |  |
| 28 | `function GetFunctionResult() : byte;` | Az utoljára lefutott MCU funkció visszatérési értékének / hibakódjának lekérdezése. |  |
| 114 | `function WaitForFunction() : byte;` | Várakozás a kártyán futó hardveres funkció befejeződésére. |  |
| 139 | `function ExecMultiFunction(Count : global byte) : byte;` | Több függvény láncolt végrehajtása ($C6 regiszter); a [FuncCode, Params…] blokkok a ParamPtr területen; 0 = mind sikeres, >0 = az első hibás [TRU] |  |

#### 12.6 Szöveges képernyő

| # | Szignatúra | Cél | PDF fgv |
|---|---|---|---|
| 29 | `procedure ClrScrText();` | Karakteres képernyő törlése ($00 funkció). | $00 |
| 30 | `procedure ClrScrBitmap();` | Bitmap képernyő törlése ($01 funkció). | $01 |
| 31 | `procedure PrintCharScreenCode(ValByte : global byte);` | Képernyőkód karakter kiírása az aktuális kurzorpozícióba ($02 funkció). | $02 |
| 32 | `procedure PrintHexByte(ValByte : global byte);` | Bájt kiírása hexadecimális formában az aktuális kurzorpozíciótól ($03 funkció). | $03 |
| 33 | `procedure PrintHexWord(ValWord : global integer);` | 16-bites szó (word) kiírása hexadecimálisan ($04 funkció). | $04 |
| 34 | `procedure PrintStringScreenCode(SrcAddr : global integer);` | Képernyőkódokból álló null-terminált karakterlánc kiírása ($05 funkció). | $05 |
| 35 | `procedure PrintStringASCII(SrcAddr : global integer);` | ASCII karakterlánc kiírása konverzióval ($06 funkció). | $06 |
| 36 | `function GetTextColor() : byte;` | Aktuális karakterszín lekérdezése ($07 funkció). | $07 |
| 37 | `procedure SetTextColor(Color : global byte);` | Karakteres szövegszín beállítása ($08 funkció). | $08 |
| 38 | `procedure GetCursorXY();` | Aktuális karakteres kurzorpozíció lekérdezése ($09 funkció). | $09 |
| 39 | `procedure SetCursorXY(StartX, StartY : global byte);` | Karakteres kurzorpozíció beállítása ($0A funkció). | $0A |

#### 12.7 Rajzolás és képmásolás

| # | Szignatúra | Cél | PDF fgv |
|---|---|---|---|
| 40 | `function GetPenColor() : byte;` | Hardveres rajzoló toll színének lekérdezése ($15 funkció). | $15 |
| 41 | `procedure SetPenColor(Color : global byte);` | Hardveres rajzoló toll színének beállítása ($16 funkció). | $16 |
| 42 | `function GetDotColor(StartX, StartY : global byte) : byte;` | Adott pixel színének lekérdezése ($17 funkció). | $17 |
| 43 | `procedure SetDotColor(StartX, StartY : global byte);` | Egyetlen pixel színének beállítása ($18 funkció). | $18 |
| 44 | `procedure DrawLine(X1, Y1, X2, Y2 : global integer);` | Hardveres vonalrajzolás két pont között ($19 funkció). | $19 |
| 45 | `procedure DrawRect(X1, Y1, RectW, RectH : global integer);` | Hardveres téglalap kontúr rajzolása ($1A funkció). | $1A |
| 46 | `procedure FillRect(X1, Y1, RectW, RectH : global integer);` | Hardveres kitöltött téglalap rajzolása ($1B funkció). | $1B |
| 49 | `procedure FillRect2C(X1, Y1, RectW, RectH : global integer; TwoColors : global byte);` | (nincs leírás a forrásokban) |  |
| 47 | `procedure FillTriangle2C(X0, Y0, X1, Y1, X2, Y2 : global integer; TwoColors : global byte);` | Kétszínű (pepita / ditherelt) háromszög kitöltése ($26 funkció). | $26 |
| 48 | `procedure FillBox2C(X1, Y1, RectW, RectH : global integer; TwoColors : global byte);` | Kétszínű (pepita / ditherelt) téglalap kitöltése ($27 funkció). | $27 |
| 50 | `procedure ScanlineFloodFill(StartX, StartY : global byte);` | Hardveres zárt alakzat kitöltés / Flood Fill ($1D funkció). | $1D |
| 51 | `procedure ScanlineFloodFill2C(StartX, StartY : global byte; TwoColors : global byte);` | Kétszínű (pepita / ditherelt) területkitöltés ($28 funkció). | $28 |
| 52 | `procedure DrawEllipse(CX, CY : global integer; RadiusA, RadiusB : global byte);` | Hardveres ellipszis kontúr rajzolása ($1E funkció). | $1E |
| 53 | `procedure FillEllipse(CX, CY : global integer; RadiusA, RadiusB : global byte);` | Hardveres kitöltött ellipszis rajzolása ($1F funkció). | $1F |
| 123 | `procedure DrawMultiLine(PointsPtr : global integer; PointCount : global byte);` | Törtvonal / poligon rajzolása ($1C funkció) [TRU]; pont = 2 db 16 bites előjeles egész (X, Y); `PointCount` legalább 2 | $1C |
| 56 | `procedure DecompressZX7(SrcAddr, DestAddr : global integer);` | Hardveres ZX7 kicsomagolás MCU-val ($14 funkció). | $14 |
| 57 | `procedure CopyImageBlock(X1, Y1, RectW, RectH : global integer; SrcAddr : global integer);` | Képtömb másolása átlátszó pixelek megtartásával ($20 funkció). | $20 |
| 68 | `procedure CopySubImage(X1, Y1 : global integer; DW, DH : global byte; CX, CY, SW, SH : global integer; SrcAddr : global integer; OptsDefColor : global byte);` | Egy képről kisebb részlet kimásolása átlátszósági opciókkal ($21 funkció). | $21 |

#### 12.8 Memóriamásolás

| # | Szignatúra | Cél | PDF fgv |
|---|---|---|---|
| 69 | `procedure MemoryMoveShort(MemBlock : global byte; DestAddr, SrcAddr, BlockLen : global integer);` | Gyors memóriamásolás 16kB-os blokkon belül ($0B funkció). | $0B |
| 70 | `procedure MemoryMoveFull(DestAddr, SrcAddr, BlockLen : global integer);` | Teljes 256kB FastRAM-on belüli blokkmásolás ($0C funkció). | $0C |
| 71 | `procedure MemoryMoveFromSlow(DestAddr, SrcAddr, BlockLen : global integer);` | Adatmásolás PSRAM-ból FastRAM-ba ($0D funkció). | $0D |
| 72 | `procedure MemoryMoveToSlow(DestAddr, SrcAddr, BlockLen : global integer);` | Adatmásolás FastRAM-ból PSRAM-ba ($0E funkció). | $0E |
| 73 | `procedure ReplacePixelColor(SrcAddr, BlockLen : global integer; ColorFrom, ColorTo : global byte);` | Szín cseréje 16 színű képen/sprite-on a FastRAM-ban ($10 funkció). | $10 |
| 74 | `procedure MemoryMoveChunksFromBlock(DestAddr, SrcAddr, ChunkSize : global integer; Count : global byte; IncVal : global integer);` | Folytonos memóriablokkból töredékek (chunkok) másolása cél-léptetéssel ($11 funkció). | $11 |
| 75 | `procedure MemoryMoveChunks(DestAddr, SrcAddr, ChunkSize : global integer; Count : global byte; IncVal : global integer);` | Memóriatöredékek (chunkok) másolása forrás- és céloldali léptetéssel ($12 funkció). | $12 |
| 76 | `procedure MemoryMoveChunks2Increments(DestAddr, SrcAddr, ChunkSize, ChunkCount, IncDest, IncSrc : global integer; SrcFromPSRAM : global byte);` | Memóriatöredékek másolása független forrás- és céloldali lépésközzel ($29 funkció). | $29 |

#### 12.9 PSRAM drive

| # | Szignatúra | Cél | PDF fgv |
|---|---|---|---|
| 58 | `procedure CopyDirToPSRAM();` | Aktuális USB könyvtár másolása a PSRAM-ba gyorsítótárazás céljából ($0F funkció). | $0F |
| 170 | `procedure CopyDirToPSRAMEx(PathPtr : global integer; DisplayProgress : global byte);` | (nincs leírás a forrásokban) |  |
| 59 | `procedure CreatePsramDrive(SizeInBlocks : global integer);` | Üres PSRAM meghajtó létrehozása a PSRAM elejétől ($22 funkció). | $22 |
| 60 | `function GetFirstUsablePsramPos() : integer;` | Első szabadon használható PSRAM cím lekérdezése ($23 funkció). | $23 |
| 61 | `procedure DeletePsramDrive();` | A létező PSRAM meghajtó törlése és felszabadítása ($24 funkció). | $24 |
| 133 | `function IsPsramDriveValid() : byte;` | PSRAM drive érvényes-e ($C8 regiszter) [TRU] |  |
| 134 | `function IsFlashDriveValid() : byte;` | Flash drive érvényes-e ($C9 regiszter) [TRU] |  |
| 135 | `function IsDskDriveValid() : byte;` | DSK drive érvényes-e ($CA regiszter) [TRU] |  |

#### 12.10 Fájl- és könyvtárműveletek

| # | Szignatúra | Cél | PDF fgv |
|---|---|---|---|
| 77 | `procedure OpenFile(FileMode, FileType : global byte; PathPtr : global integer);` | Fájl megnyitása olvasásra vagy írásra ($81 funkció). | $81 |
| 78 | `function GetOpenFileSize() : integer;` | Az utoljára megnyitott fájl méretének (CAS fejléc nélküli adatméret) lekérdezése. | $81 |
| 79 | `procedure CloseFile(FileHandle : global integer);` | Megnyitott fájl lezárása ($82 funkció). | $82 |
| 81 | `function ReadFile(FileHandle, BlockLen, BufferPtr : global integer) : integer;` | Adatblokk beolvasása megnyitott fájlból a paraméterterületen keresztül ($83 funkció). | $83 |
| 82 | `function WriteFile(FileHandle, BlockLen, BufferPtr : global integer) : integer;` | Adatblokk kiírása megnyitott fájlba a paraméterterületen keresztül ($84 funkció). | $84 |
| 62 | `function ReadFileDest(FileHandle, BlockLen, DestAddr : global integer) : integer;` | Fájl beolvasása közvetlenül a kártya RAM-jába (FastRAM/PSRAM) ($89 funkció). | $89 |
| 80 | `function WriteFileSource(FileHandle, BlockLen, SrcAddr : global integer) : integer;` | Adatblokk írása fájlba közvetlenül FastRAM-ból vagy PSRAM-ból ($88 funkció). | $88 |
| 84 | `procedure FileSeek(FileHandle, FilePos : global integer);` | Fájl mutató pozicionálása ($8A funkció). | $8A |
| 85 | `procedure OpenDir(PathPtr : global integer);` | Könyvtár megnyitása olvasásra ($85 funkció). | $85 |
| 86 | `procedure CloseDir(DirHandle : global integer);` | Megnyitott könyvtár lezárása ($86 funkció). | $86 |
| 87 | `procedure ReadDir(DirHandle : global integer);` | Könyvtárbejegyzés olvasása ($87 funkció). | $87 |
| 88 | `function GetDirEntryNamePtr() : integer;` | (nincs leírás a forrásokban) |  |
| 89 | `function GetDirEntryAttrib() : byte;` | (nincs leírás a forrásokban) |  |
| 90 | `function GetDirEntrySize() : integer;` | (nincs leírás a forrásokban) |  |
| 91 | `function GetDirEntrySizeHigh() : integer;` | (nincs leírás a forrásokban) |  |
| 92 | `procedure GetCwd();` | Aktuális munkakönyvtár lekérdezése ($8B funkció). | $8B |
| 93 | `procedure ChDir(PathPtr : global integer);` | Munkakönyvtár váltása ($8C funkció). | $8C |
| 94 | `procedure MkDir(PathPtr : global integer);` | Új könyvtár létrehozása USB meghajtón ($8D funkció). | $8D |
| 95 | `procedure DelFile(PathPtr : global integer);` | Fájl vagy üres könyvtár törlése USB meghajtóról ($8E funkció). | $8E |
| 128 | `function RenameFile(OldPathPtr, NewPathPtr : global integer) : byte;` | Fájl vagy könyvtár átnevezése ($8F funkció); USB, PSRAM, DSK [TRU] | $8F |
| 129 | `function GetStat(PathPtr : global integer) : byte;` | Fájl/könyvtár státusza, mérete ($90 funkció); 0 = létezik [TRU] | $90 |
| 130 | `function GetStatAttrib() : byte;` | Az utolsó GetStat attribútuma ($01 RO, $02 HID, $04 SYS, $10 DIR, $20 ARC) [TRU] |  |
| 131 | `function GetStatSize() : integer;` | Az utolsó GetStat fájlméretének alsó 16 bitje [TRU] |  |
| 132 | `function GetStatSizeHigh() : integer;` | (nincs leírás a forrásokban) |  |
| 96 | `procedure SyncFS();` | Fájlrendszer szinkronizálása / gyorsítótár kiírása USB drive-ra ($91 funkció). | $91 |
| 98 | `procedure MountDSK(PathPtr : global integer);` | DSK floppy lemezkép fájl csatolása meghajtóként ($92 funkció). | $92 |
| 99 | `procedure UnmountDSK();` | Csatolt DSK floppy lemezkép leválasztása ($93 funkció). | $93 |

#### 12.11 TVC OS (RST $30) burkoló függvények

| # | Szignatúra | Cél | PDF fgv |
|---|---|---|---|
| 151 | `function OS_GetPwd(BufferPtr : global integer) : byte;` | TVC OS GET_PWD (RST $30, $D6) [TRU] |  |
| 152 | `function OS_ChDir(PathPtr : global integer) : byte;` | TVC OS CH_DIR (RST $30, $56) [TRU] |  |
| 153 | `function OS_OpenDir() : byte;` | TVC OS OPEN_DIR (RST $30, $57) [TRU] |  |
| 154 | `function OS_ReadDir(BufferPtr : global integer) : byte;` | TVC OS READ_DIR (RST $30, $D8); ≥274 bájtos puffer [TRU] |  |
| 155 | `function OS_CloseDir() : byte;` | TVC OS CLOSE_DIR (RST $30, $58) [TRU] |  |
| 156 | `function OS_MkDir(PathPtr : global integer) : byte;` | TVC OS MK_DIR (RST $30, $59) [TRU] |  |
| 157 | `function OS_Delete(PathPtr : global integer) : byte;` | TVC OS DELETE (RST $30, $5A) [TRU] |  |
| 158 | `function OS_Rename(FromPathPtr, ToPathPtr : global integer) : byte;` | TVC OS RENAME (RST $30, $5B); DE két egymás utáni TVC stringre mutat [TRU] |  |
| 159 | `function OS_SeekFile(Pos4BytesPtr : global integer) : byte;` | TVC OS SEEK_FILE (RST $30, $5C); 4 bájtos pozíció struktúra [TRU] |  |
| 160 | `function OS_GetIoBase() : byte;` | TVC OS GET_IOBASE (RST $30, $5D): C = $10/$20/$30/$40 [TRU] |  |
| 161 | `function OS_GetMemBase() : byte;` | TVC OS GET_MEMBASE (RST $30, $5E): C = $40/$70/… [TRU] |  |
| 162 | `function OS_MountDSK(PathPtr : global integer) : byte;` | TVC OS MOUNT DSK (RST $30, $5F) [TRU] |  |
| 163 | `function OS_UnmountDSK() : byte;` | TVC OS UNMOUNT DSK (RST $30, $DF) [TRU] |  |

#### 12.12 USB és egér

| # | Szignatúra | Cél | PDF fgv |
|---|---|---|---|
| 63 | `function GetMouseButtons() : byte;` | USB Egér gombjainak lekérdezése. |  |
| 64 | `procedure GetMouseDelta();` | USB Egér utolsó olvasás óta történt előjeles 8 bites elmozdulásának (Delta X, Delta Y) lekérdezése. |  |
| 65 | `procedure SetMouseSpeed(Speed : global byte);` | USB Egér mozgási sebességének (szorzójának) beállítása. |  |
| 166 | `function GetUsbStatus() : byte;` | (nincs leírás a forrásokban) |  |
| 167 | `function IsUsbMouseConnected() : byte;` | (nincs leírás a forrásokban) |  |
| 168 | `function IsUsbDriveConnected() : byte;` | (nincs leírás a forrásokban) |  |
| 169 | `function GetMouseWheel() : byte;` | (nincs leírás a forrásokban) |  |

#### 12.13 vSID hang

| # | Szignatúra | Cél | PDF fgv |
|---|---|---|---|
| 66 | `procedure WriteSID(SidReg, Val : global byte);` | Virtuális SID (vSID) hangchip regiszterének írása. |  |
| 67 | `function ReadSID(SidReg : global byte) : byte;` | Virtuális SID (vSID) regiszter olvasása. |  |
| 100 | `procedure SetSIDVolume(Val : global byte);` | Fő hangerő beállítása a vSID-en. |  |
| 101 | `procedure SetSIDVoiceFreq(Voice : global byte; SidFreq : global integer);` | vSID Csatorna frekvenciájának beállítása (16 bites érték). |  |
| 102 | `procedure SetSIDVoicePW(Voice : global byte; SidPW : global integer);` | vSID Csatorna négyszöghullám kitöltési tényezőjének (Pulse Width) beállítása. |  |
| 103 | `procedure SetSIDVoiceControl(Voice, SidCtrl : global byte);` | vSID Csatorna vezérlő regiszterének (hullámalak, Gate, Sync, Ring) beállítása. |  |
| 104 | `procedure SetSIDVoiceEnvelope(Voice, SidAD, SidSR : global byte);` | vSID Csatorna ADSR burkológörbéjének beállítása. |  |
| 122 | `procedure SilenceSID();` | Mind a 25 SID regiszter lenullázása / némítása [TRU] |  |

#### 12.14 Matematikai kiértékelő

| # | Szignatúra | Cél | PDF fgv |
|---|---|---|---|
| 124 | `function EvalMath(ExprPtr : global integer) : byte;` | RPN matematikai kifejezés kiértékelése ($25 funkció); a kifejezés 0-val (MATH_OP_FINISH) lezárt; 0 = siker [TRU] | $25 |
| 125 | `function GetMathResultType() : byte;` | A $25 kiértékelő eredményének típusa: 16 = UINT8, 17 = INT16, 18 = INT32, 20 = FLOAT [TRU] (⚠ a PDF 64/65/66/68-at használ) |  |
| 126 | `function GetMathResultInt() : integer;` | A $25 kiértékelő 16 bites egész végeredménye [TRU] |  |
| 127 | `function EvalMathInt(ExprPtr : global integer) : integer;` | Kifejezés kiértékelése és 16 bites egész eredmény közvetlen visszaadása [TRU] |  |

---

## 13. Példakódok gyűjteménye

### 13.1 Assembly

**(a) RST $30 hívás – a [PDF] példája (változatlanul):**

```asm
LD DE, $3000
RST $30
DB $D6 ; get_pwd
OR A
JR nz, HIBA
...
```

*(A paraméter a DE-ben, a fgv kód az RST utáni byte; `A` = hibakód, 0 = OK.)*

**(b) A kártya megkeresése (DetectCard) – a [TRU] assembly kódja** (ez a **nem** a [PDF]-ből van, hanem a unit forrásából; a [PDF] a keresett bájtsorozatot és a címeket írja le, 7.1):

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

**(c) Regiszter írás/olvasás – a [TRU] assembly kódja:**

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

**(d) Függvény indítása és megvárása – a [TRU] `ExecFunction` kódja:**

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

*(Az eredmény: `REG_FUNCTION_RESULT` = $C2 regiszter olvasása, pl. a (c) szerinti `ReadReg`-gel. Az `A000`-es időkorlát és a 20-as várakozás a [TRU] implementációs döntése, nem a [PDF] előírása.)*

**(e) Paraméterterület feltöltése – a [TRU] `ReadFileDest` ($89) kódjából:**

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

*(⚠ A harmadik cím-byte itt **fixen 1** – ld. 15.: a [PDF]/[HTML] a 23. bitről beszél.)*

### 13.2 BASIC / EXT CLI / parancssor – a [PDF] példái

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

*(Jelentésük: 6.5–6.7. A `LOAD “games/bob*”` pendrive-ról és DSK-ról nem működik; a `DS U` az USB drive-ot választja.)*

BASIC-terület visszavétele a P2 lap szabad lapozgatásához (4.1):

```
POKE 2842, 128
NEW
```

A flash drive otthoni feltöltése (6.3):

```
littlefs-python create -v --block-size 4096 --fs-size 15MB flash-root my-flash.bin
picotool load my-flash.bin -t bin -o 0x10100000
```

### 13.3 Matematikai kiértékelő ($25) – a [PDF] példái

Típuskódok és konstansok: ld. 10.5. A [PDF] sorai (⚠ a típuskódok ellentmondása: 15. fejezet):

```
16 1 16 2 1 0                    (1+2     => UINT8: 1, UINT8: 2, +)
16 2 16 1 2 0                    (2-1     => UINT8 2, UINT8 1, - )
16 2 17 0 1 3 0                  (2*256   => UINT8 2, INT16 256, * )
17 0 1 16 2 3 0                  (256/2   => INT16 256, UINT8 2, / )
```

⚠ Ez a négy példa a [PDF]-ben **16 = UINT8, 17 = INT16** típuskódokat használja (a típuslista szerint ezek 64 és 65 volnának); a **DIV példa bájtsora (`… 3 0`) a MUL kódjával (3) végződik**, nem a DIV kódjával (4). Ld. 15. fejezet.

a) `10 + 20` → RPN: `10 20 +` → helyes paraméterlista: `64 10 64 20 1 0` (64 = UINT8, érték, 64 = UINT8, érték, 1 = ADD, 0 = vége).

b) `(10 + 20) * (400 - 30)` → a [PDF] szerint: „20 40 + 400 30 - *”; menete: 20 és 40 a stack-re kerül, a `+` kiveszi a kettőt, összeadja, visszarakja a 60-at; aztán a 400 és a 30 kerül a stack-re (a stack-ben: 30 400 60), a `-` kiveszi a két felső elemet (**figyelem, fontos a sorrend**), és visszarakja a 400−30 eredményét (370); a stack-en a két zárójeles kifejezés eredménye van; a `*` kiveszi a két elemet, összeszorozza, visszarakja. **A helyes paraméterlista:** `64 20 64 40 1 65 144 1 64 30 2 3 0`

c) `5 * 0.001 * 2π` → az előre definiált konstansok: 0.001 = 131, 2π = 128: `64 5 131 3 128 3 0`

Ha a kapott eredményt (0.031415… ⇒ `68 253 173 0 61`) bemásoljuk egy másik kifejezésbe, felhasználhatjuk egy SIN kiértékelésénél, ha megszorozzuk egy 0–199 közötti futó értékkel:

`ROUND(SIN(5 * 0.001 * 2π * i) * 100 + 100)`

```
68 253 173 0 61 64 i 3 9 136 3 136 1 15 0
```

(A 136 konstans: 100.) A számsorba `i` helyére a 0–199 közötti számunkat írjuk; a végeredmény 0 és 200 közötti (inklúzív) egész szám. Az első 5 szám a fenti szorzatunk eredménye; utána az `i` változó (UINT8 formában), összeszorozzuk őket (3), kiszámoljuk a szorzat szinuszát (9), az eredményt megszorozzuk 100.0-val (136 3), majd hozzáadunk százat (136 1), végül kerekítjük egészre (15).

⚠ A fenti példában a `9` a SIN **kód**-sorszáma helyén áll, miközben a [PDF] műveletlistája szerint a SIN kódja **10** (9 = SQRT); ez ellentmondás (ld. 15.).

### 13.4 TRSE példák a [HTML]-ből (a unit dokumentációjának példái, változatlanul)

```pascal
// --- DetectCard
	cardPort := TVC256K::DetectCard();
	if (cardPort = $00) then ShowError("Nincs TVC256k++ kartya!");
// --- SetBasePort
	TVC256K::SetBasePort(0); // 0. slot -> $10 port
// --- WriteReg
	TVC256K::WriteReg($A7, %00000100); // Keretszín pirosra állítása
// --- ReadReg
	fwMajor := TVC256K::ReadReg(TVC256K::REG_FW_VERSION_MAJOR);
// --- WriteRegSec
	TVC256K::WriteRegSec($40, %00001111); // Megszakításból írja a 0. sprite színét
// --- ReadRegSec
	btn := TVC256K::ReadRegSec(TVC256K::REG_USB_MOUSE_BUTTONS);
// --- SetP2FastPage
	TVC256K::SetP2FastPage(4); // 4. lap belapozása U2-re
// --- SetP3FastPage
	TVC256K::SetP3FastPage(5); // 5. lap belapozása U3-ra
// --- SetP2SlowPage
	TVC256K::SetP2SlowPage(0, 0); // 0. PSRAM lap belapozása U2-re
// --- SetP3SlowPage
	TVC256K::SetP3SlowPage(10, 0); // 10. PSRAM lap belapozása U3-ra
// --- SetSpritePos
	TVC256K::SetSpritePos(0, 100, 120);
// --- EnableSprite
	TVC256K::EnableSprite(0, 1); // 0. sprite bekapcsolása
// --- SetSpritePhase
	TVC256K::SetSpritePhase(0, 2); // 0. sprite 2. fázisának beállítása
// --- SetSpriteColorMode
	TVC256K::SetSpriteColorMode(0, 1); // 16 színű üzemmód
// --- SetSpriteForeground
	TVC256K::SetSpriteForeground(0, 1); // Előtérbe helyezés
// --- GetSpriteSpCollisions
	spColl := TVC256K::GetSpriteSpCollisions();
	if ((spColl & %0000000000000001) <> 0) then PlayerHit();
// --- GetSpriteBgCollisions
	bgColl := TVC256K::GetSpriteBgCollisions();
	if ((bgColl & %0000000000000001) <> 0) then WallHit();
// --- SetVideoMode
	TVC256K::SetVideoMode(3); // 16 színű bitmap üzemmód
// --- SetBorderColor
	TVC256K::SetBorderColor(%00000001); // Sötétkék keret
// --- SetScroll
	TVC256K::SetScroll(4 | %10000000, 0); // 4px eltolás + széles keret maszkolás
// --- SetFuncBitmapBase
	TVC256K::SetFuncBitmapBase($FF); // Közvetlenül a képernyőre rajzoljon
// --- SetDriveSelect
	TVC256K::SetDriveSelect(0); // USB Pendrive kijelölése
// --- SetParamStartPage
	TVC256K::SetParamStartPage(0); // U2 lap legeleje ($8000)
// --- ExecFunction
	TVC256K::ExecFunction($01); // Bitmap képernyő törlése
// --- GetFunctionResult
	res := TVC256K::GetFunctionResult();
	if ((res & %10000000) <> 0) then HandleError(res);
// --- ClrScrText
	TVC256K::ClrScrText();
// --- ClrScrBitmap
	TVC256K::ClrScrBitmap();
// --- PrintCharScreenCode
	TVC256K::PrintCharScreenCode(1); // 'A' betű kiírása
// --- PrintHexByte
	TVC256K::PrintHexByte($FE); // "FE" kiírása
// --- PrintHexWord
	TVC256K::PrintHexWord($8000); // "8000" kiírása
// --- PrintStringScreenCode
	TVC256K::PrintStringScreenCode(#ScreenCodeStr);
// --- PrintStringASCII
	TVC256K::PrintStringASCII(#HelloStr);
// --- GetTextColor
	col := TVC256K::GetTextColor();
// --- SetTextColor
	TVC256K::SetTextColor(%00001111); // Fehér szövegszín
// --- GetCursorXY
	TVC256K::GetCursorXY();
	curX := TVC256K::StartX;
	curY := TVC256K::StartY;
// --- SetCursorXY
	TVC256K::SetCursorXY(10, 5);
// --- GetPenColor
	penCol := TVC256K::GetPenColor();
// --- SetPenColor
	TVC256K::SetPenColor(%00000100); // Piros rajzolószín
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
	TVC256K::FillTriangle2C(50, 20, 20, 80, 80, 80, $12); // Kék és piros pepita háromszög
// --- FillBox2C
	TVC256K::FillBox2C(10, 10, 100, 50, $24); // Kétszínű pepita doboz
// --- ScanlineFloodFill
	TVC256K::ScanlineFloodFill(50, 50);
// --- ScanlineFloodFill2C
	TVC256K::ScanlineFloodFill2C(50, 50, $13); // Pepita kitöltés
// --- DrawEllipse
	TVC256K::DrawEllipse(128, 120, 40, 20);
// --- FillEllipse
	TVC256K::FillEllipse(128, 120, 40, 20);
// --- MirrorSpritePhase
	TVC256K::MirrorSpritePhase($0000, 4, 1, 0); // 4 db 16c sprite tükrözése vízszintesen
// --- MirrorSpritePhaseEx
	TVC256K::MirrorSpritePhaseEx(4, $8000, 4, 1, 0); // 4 db 16c sprite tükrözése a 4. lapon vízszintesen
// --- DecompressZX7
	TVC256K::DecompressZX7(#CompressedPic, $8000);
// --- CopyImageBlock
	TVC256K::CopyImageBlock(10, 10, 32, 32, #TileData);
// --- CopyDirToPSRAM
	TVC256K::CopyDirToPSRAM();
// --- CreatePsramDrive
	TVC256K::CreatePsramDrive(512); // 2MB méretű PSRAM drive létrehozása
// --- GetFirstUsablePsramPos
	freePos := TVC256K::GetFirstUsablePsramPos();
// --- DeletePsramDrive
	TVC256K::DeletePsramDrive();
	/**
	Meglévő PSRAM meghajtó törlése.
	A fejlécet $FF-fel tölti fel, az első használható pozíciót $000000-ra állítja vissza.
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
	TVC256K::SetMouseSpeed($10); // 0.5x sebesség (alapértelmezett)
// --- WriteSID
	TVC256K::WriteSID(24, %00001111); // Fő hangerő maximumra állítása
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
	TVC256K::SetDrive(0); // USB kiválasztása
	TVC256K::SetDrive(2); // Flash kiválasztása
// --- FileSeek
	TVC256K::FileSeek(handle, 128); // Ugrás a 128. bájtra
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
	TVC256K::SetRomPage(1); // 1. IO ROM lap belapozása
// --- MountDSK
	TVC256K::MountDSK(#DskFileName);
// --- UnmountDSK
	TVC256K::UnmountDSK();
// --- SetSIDVolume
	TVC256K::SetSIDVolume(15); // Max hangerő
// --- SetSIDVoiceFreq
	TVC256K::SetSIDVoiceFreq(1, $1163); // Voice 1 -> C-4 hang ($1163)
// --- SetSIDVoicePW
	TVC256K::SetSIDVoicePW(1, $0800); // 50%-os szimmetrikus négyszöghullám
// --- SetSIDVoiceControl
	// Voice 1 indítása fűrészfog hullámmal és Gate bittel:
	TVC256K::SetSIDVoiceControl(1, TVC256K::SID_CTRL_SAW | TVC256K::SID_CTRL_GATE);
// --- SetSIDVoiceEnvelope
	// Attack: 0, Decay: 9, Sustain: 15, Release: 0
	TVC256K::SetSIDVoiceEnvelope(1, $09, $F0);
// --- SetAutoInc
	TVC256K::SetAutoInc(1);
// --- SetSpriteEnableMask
	TVC256K::SetSpriteEnableMask($FF, $FF); // Mind a 16 sprite bekapcsolása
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
	if (res <> 0) then ShowError(res);
// --- LoadFlashBMP
	TVC256K::LoadFlashBMP(#dirPath, #bmpFile);
// --- WaitForFunction
	res := TVC256K::WaitForFunction();
// --- UploadSprite
	TVC256K::UploadSprite(#sp_VIDEOTON, 2, 8, 0); // 8 db 2-színű fázis a 2. fázistól
	TVC256K::UploadSprite(#sp_SANTAS_HAT, 64, 1, 1); // 1 db 16-színű fázis a 64. fázisra
```

---

## 14. Gyorsreferencia-kártya

### 14.1 Portok és hozzáférés
- Slot (0–3, jobbról balra) → **BASE PORT** `$10 / $20 / $30 / $40`; a kártya RAM Base: `$0040 / $0070 / $00A0 / $00D0` (azonosító: `06 32 35 36 6B 2B 2B` = `6,"256k++"`).
- `BASE+0` regiszter kijelölés (olvasva: a kijelölt regiszter) · `BASE+1` regiszter adat · `BASE+2` auto-inkremens (indul: 1) · `BASE+4/5/6` = második készlet (megszakításhoz).
- Írás: `OUT (BASE+0),reg` → `OUT (BASE+1),val`. Olvasás: `OUT (BASE+0),reg` → `IN A,(BASE+1)`.
- Memória: `$02` port (U2/U3), `$03` port (EXT a 3. lapon) – az IO ROM és a RAM eléréséhez.

### 14.2 Regiszter-összefoglaló (részletek: 8. fejezet)
`$00–$1F` sprite X (lo,hi) · `$20–$3F` sprite Y · `$40` szín · `$50` fázis · `$60` fg · `$70` enable · `$80` colormode · `$90/91` enable maszk · `$92/93` fg maszk · `$94/95` colormode maszk · `$96/97` sp–sp ütközés (RO; $96 olvasása töröl + ACK) · `$98/99` bg–sp ütközés (RO; $98 olvasása töröl + ACK) · `$9A/9B` sp–sp IRQ maszk · `$9C/9D` bg–sp IRQ maszk · `$9E` sprite base (3 bit)
`$A0` videomód (0–3) · `$A1` screen base (×$400) · `$A2` color base (×$400) · `$A3` font base (×$800) · `$A4` bitmap base (×$8000, 2 bit) · `$A5/$A6` scroll (bit0–2 eltolás, bit7 széles keret) · `$A7` keretszín · `$A8` raszter sor (RO) · `$A9` maxY (2–240)
`$B0/$B1` U2/U3 gyors lap (0–15, $FF = TVC saját RAM; PSRAM → olvasva $10/$11) · `$B2/$B3` U2 PSRAM lap lo/hi · `$B4/$B5` U3 PSRAM lap lo/hi · `$B6` PSRAM MB (RO) · `$B7` IO ROM lap (0/1)
`$C0` fgv indítás (→ $FF ha kész) · `$C1` param start · `$C2` eredmény (RO) · `$C3/$C4` FW verzió · `$C5` drive (0 USB, 1 PSRAM, 2 Flash, 3 DSK; mem-mapped: $D810) · `$C6` multi-execute · `$C7` bitmap cél (0–3, $FF) · `$C8/$C9/$CA` PSRAM/FLASH/DSK valid
`$D0` USB típus (0 nincs, 1 egér, 2 pendrive) · `$D1` gombok (1 bal, 2 közép, 4 jobb) · `$D2/$D3` DX/DY · `$D4` nem impl. · `$D5` egér sebesség (3.5 bit, default $10) · `$D6` MSC cmd · `$E0…` vSID

### 14.3 Memória és lapozás
- Gyors RAM 256 kB = 16 lap × 16 kB; PSRAM 8 MB = 512 lap; induláskor U2 = gyors lap 4, U3 = gyors lap 5.
- Videó-adatok (font, screen, bitmap, sprite) a gyors RAM első 128 kB-ján (kivételek: 5.6); alapcímek: screen $000400, color $000800, font $001000, bitmap $008000, sprite $000000.
- Sprite: 24×21, 16 db, fázis = 64 byte (2c) / 256 byte (16c); látható bal felső = (24;21); transzparens szín = 8.
- PSRAM lapozás: _HIGH, _LOW írása → _LOW visszaolvasása = a beírt érték, ha kész; lapozás után `$B0/$B1` = $10/$11.

### 14.4 REG_FUNCTION_EXECUTE kódok
| Kód | Név | Kód | Név |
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

File műveletek: $81 Open_file · $82 Close_file · $83 Read_file · $84 Write_file · $85 Open_dir · $86 Close_dir · $87 Read_dir · $88 Write_file_source · $89 Read_file_dest · $8A File_seek · $8B Getcwd · $8C Chdir · $8D Mkdir · $8E Delete · $8F Rename · $90 Getstat · $91 Sync · $92 Mount DSK · $93 Unmount DSK.
Nem dokumentált kódok: $2A–$80 és $94 felett (a [PDF] nem ír róluk; `Multi_execute` esetén ismeretlen kód → retVal = $80+k).

### 14.5 RST $30 kódok (DE = pointer; A = hibakód)
`$D6` GET_PWD · `$56` CH_DIR · `$57/$D7` OPEN_DIR · `$D8` READ_DIR (≥274 B puffer) · `$58` CLOSE_DIR · `$59/$D9` MK_DIR · `$5A/$DA` DELETE · `$5B/$DB` RENAME (2 egymás utáni TVC string) · `$5C/$DC` SEEK_FILE (4 B pozíció) · `$5D/$DD` GET_IOBASE (C) · `$5E/$DE` GET_MEMBASE (C) · `$5F` MOUNT DSK · `$DF` UNMOUNT DSK. Hibakódok: $FE nincs pendrive; $EE IO hiba (GET_PWD); $ED CH_DIR hiba; $F0/$EF/$F1 dir hibák; $EF mk/del/rename/mount hiba; $E0/$E1 seek.

### 14.6 Hibakódok összefoglalva
- `Memory_move_*`: $81 érvénytelen blokk/kilóg · $82 blokkból kilóg (short) / cél kilóg (chunks) · $83 forrás kilóg.
- `Copy_dir_to_psram`: $80 nincs PSRAM · $81 nincs pendrive · $8x–$9x fatfs+$80.
- Fájl fgv-ek: hibakód+$80; $8A csak olvasható drive (Write_file, Write_file_source).
- Grafika: 1 = y ≥ maxY (dot) / y a képernyőn kívül (flood fill); 2 = flood fill memória túlcsordulás.
- `Create_psram_drive`: 255 túl nagy; egyéb LFS hibakód.
- `Multi_execute`: 0 = mind OK; k = a k. hibás; $80+k = a k. kód ismeretlen.
- Math: 0–11 (10.5).

### 14.7 Tipikus buktatók
1. **A függvényhíváshoz a paraméterterületnek (U2/U3) belapozott külső RAM-on kell lennie** (még a paraméter nélküli `Clear_text_screen`-hez is) – különben hiba.
2. Két fgv-t nem szabad egymásra indítani; megszakításból a második port-készlet sem futtathat párhuzamos fgv-t. Rossz paraméterezés → **Hardware Fault**.
3. A sprite/karakter attribútumokat **az előző sor bal keretének vége előtt** kell beállítani (5.5).
4. Az ütközésregiszterek olvasását **a _HIGH-tal kezdd**; a _LOW olvasása törli a teljes 16 bitet és az IRQ-t.
5. A `REG_USB_MOUSE_SPEED` írása **flash-be** ír (256 biztonságos, max 4094 írás be/kikapcsolások között).
6. `LOAD “könyvtár/név”` nem vált könyvtárat → utántöltős játékoknál nem jó.
7. A flash drive csak olvasható (SAVE nem megy); a flash és PSRAM filenevei kisbetűsek.
8. Az IO ROM utolsó 2 kB-ja a kártya rendszerváltozóié – ne használd.
9. Más RAM-bővítővel / másik TVC256k++ vagy 2dfx kártyával együtt ne használd (hardveres károsodás).
10. Reset: a TVC minden resetkor használja az U2-t → ott a tartalom változhat.

---

## 15. Amit a forrás nem dokumentál / ellentmondások

> Ebben a fejezetben **nem oldom fel** az ellentmondásokat – csak felsorolom őket. `[PDF]` = a Vass Sándor-féle leírás; `[HTML]` = `TVC256K_Help.html`; `[TRU]` = `TRSE/TVC256K.tru`.

### 15.1 Ellentmondások

| # | Téma | Megállapítás |
|---|---|---|
| 1 | **Matematikai típuskódok** | [PDF] típuslista: UINT8 = **64**, INT16 = **65**, INT32 = **66**, TVC-FLOAT = **67**, FLOAT = **68**, VARREF = **69**; a [PDF] ADD/SUB/MUL/DIV példái viszont **16/17**-et használnak, a további példák (a, b, c, SIN-példa) 64/65/68-at; a [TRU]: `MATH_TYPE_UINT8`=**16**, `INT16`=17, `INT32`=18, `TVCFLOAT`=19, `FLOAT`=20 (VARREF nincs); `GetMathResultType`: „16 = UINT8, 17 = INT16, 18 = INT32, 20 = FLOAT”. |
| 2 | **Matematika – nullával osztás** | [PDF] műveletlista (DIV): „nullával osztás **11**-es hibakódot eredményez”; a hibakód-lista: **10** = osztás nullával, **11** = ismeretlen két paraméteres fgv hívás. |
| 3 | **Matematika – példák** | A `(10 + 20) * (400 - 30)` példa szövege „20 40 +”-ot, a bájtsor `64 20 64 40 1 …`-t használ (a kifejezés 10+20 lenne). A DIV példa (`17 0 1 16 2 3 0`) a MUL kódjával (3) végződik, a MUL példa (`16 2 17 0 1 3 0`) 3-mal; a „DIV (4)”-es kód nem szerepel. A SIN példában a „9” áll a SIN helyén, de a lista szerint SIN = 10, SQRT = 9. |
| 4 | **Kurzor Y tartománya** | [PDF] `Get_XY`: Y = **0–23**; `Set_XY`: Y = **0–29**; screen RAM = 32×**30**. [HTML]/[TRU] ugyanígy (GetCursorXY 0–23, SetCursorXY 0–29). |
| 5 | **Egér sebesség** | [PDF]: **felső 3 bit egész, alsó 5 bit tört**, default $10 = 0.5×. [HTML] `SetMouseSpeed`: **felső 2 bit egész, alsó 6 bit tört**, alapérték $10 (0.5×) – 2/6 bit-felosztással a $10 számtanilag 16/64 = 0,25 lenne. Írásszám: [PDF] „256-szor biztonságos, legfeljebb 4094”; [HTML] „munkamenetenként 256 írás biztonságos”. |
| 6 | **Write_file blokkméret / drive** | [PDF] `Write_file`: max **1786** byte (7×256−6), USB/PSRAM/DSK. [HTML] `WriteFile`: max **1534** bájt, „Csak USB meghajtó esetén működik”. |
| 7 | **Csak olvasható drive hibakód** | [PDF] `Write_file`, `Write_file_source`: **$8A**. [HTML] `WriteFileSource`: „Hiba **$83**=csak olvasható meghajtó”. |
| 8 | **Directory/Mkdir/Delete drive** | [PDF]: `Mkdir`, `Delete`, `Rename` USB, PSRAM, DSK; [HTML] `MkDir`/`DelFile`: „Csak USB meghajtón”, [TRU] `RenameFile`: USB, PSRAM, DSK. |
| 9 | **Flash file méret** | [PDF] TVC OS `READ_DIR`: flash drive esetén max **2^31−1**; `Open_file`/`Read_dir` ($81/$87): flash max **2^30−1**. |
| 10 | **Könyvtár attribútum** | [PDF] TVC OS `READ_DIR`: PSRAM drive esetén mindig **$00**, flash: **$00** (file) / **$10** (könyvtár). [PDF] `Read_dir` ($87): slowRAM-ban csak **$01** (file, readonly); flash: **$01** / **$10**. |
| 11 | **DSK írhatóság / drive-számok** | [PDF]: „A DSK drive írható és olvasható”; ugyanakkor a $C5 leírásában „ha olvasható filerendszerről mountoltuk be, akkor írható is”, a file műveleteknél lábjegyzet: csak akkor írható, ha a forrás USB vagy PSRAM drive-on van. [HTML] `MountDSK`: „csak olvasható DSK meghajtóként”; `SetDriveSelect`/`SetDrive` csak 0–2 (DSK = 3 nincs); `SetDriveSelect` alapérték „2 (Flash)”, a [PDF] szerint induláskor USB (ha van pendrive), különben Flash. |
| 12 | **Bitmap cél regiszter ($C7)** | [PDF]: értékek $00–$03 és $FF; [HTML]/[TRU]: „$00..$1F = 32 kB lépések a FastRAM-ban, $FF = közvetlen mód”. |
| 13 | **Hiba bit a fgv visszatérési értékben** | [PDF] 10.1: „a visszatérési érték felső bitje ($80) jelzi, hogy történt-e hiba”; ugyanakkor több fgv **$80 alatti** hibakódot ad (Get/Set_dot_color 1; flood fill 1, 2; matematika 1–11; Create_psram_drive 255; Multi_execute k). [TRU] `GetFunctionResult`: „nem nulla és bit7 beállítva = hibakód”. |
| 14 | **Függvénykód-tartomány** | [HTML] `ExecFunction`: „FuncCode: $00 – **$91**”; a [PDF] legmagasabb kódja **$93** (Unmount DSK). |
| 15 | **Mirror_sprite_phase** | [PDF]: color_mode 0 = 2c, nem 0 = 16c; flip_mode 0 = vízszintes, nem 0 = függőleges. [HTML] `MirrorSpritePhase`: Is16Color „0 / **1**”, FlipMode „0 / **1**” (a `…Ex` változat „nem 0”). |
| 16 | **Cím 23. bitje (ReadFileDest)** | [PDF]/[HTML]: a cél/forrás címének **23. bitje** választja a PSRAM-ot; a [TRU] `ReadFileDest` kódja a 3. cím-byte-ot **fixen 1**-re állítja („DestBlock = 1 (FastRAM 4. lap = $010000)”), a 16 bites `DestAddr`-ral. |
| 17 | **Címtartományok** | [PDF]: `Memory_move_from_slow` cél „$000000 – $100000” és `Memory_move_to_slow` forrás „$000000 – $100000” **a 256 kB-os gyors RAM-on belül**; `Replace_pixel_color` „$000000 – $0FFFFF”; a 256 kB = $040000, és máshol (`Memory_move_full`, `Write_file_source`) $0003FFFF a határ. |
| 18 | **128 kB határ** | [PDF]: a grafikus elemek a gyors RAM **első 128 kB**-jából jönnek („többnyire”); de $3F font-bázissal a 16 színű font $1F800–$21800, és a 7. lap + 16 színű sprite-ok $01C000–$02C000 – ezek 128 kB felett vannak. |
| 19 | **Verziók** | [PDF] címlapja 2026.10.17.; fájlnév 20261101; tartalom: v0.25 (vagy újabb). [HTML] címe „v0.24”, fejlécében „Firmware v0.25 (2026.11.01)”. [TRU] fejléce: „2026.09.03 (Firmware v0.22 support)”. A [HTML] 171 bejegyzéséből **23** nincs a repó [TRU] fájljában (ld. 12.). |
| 20 | **RST $30 kódok ütközése** | A [RST] táblázat szerint az alap-TVC-ben a **$D6, $D7, $D8** a floppy fájlmutató-beállítás, **$D9, $DA, $DB** a CLI/FISH hívás (floppy). A [PDF] ugyanezeket a kódokat használja (`GET_PWD` $D6, `OPEN_DIR` $57/**$D7**, `READ_DIR` $D8, `MK_DIR` $59/**$D9**, `DELETE` $5A/**$DA**, `RENAME` $5B/**$DB**). A [PDF] ezt nem tárgyalja (csak annyit mond, hogy a kártya akkor működik helyesen, ha nincs tőle jobbra másik file IO kártya). |
| 21 | **Kódpárok ($57/$D7 stb.)** | A [PDF] kétféle kódot ír (pl. `OPEN_DIR - $57/$D7`), jelentésüket nem magyarázza; a [TRU] az `OS_*` hívásokban a $5x változatot használja (kivéve $D6, $D8, $DF). |
| 22 | **Fill_box_2c / Fill_triangle_2c paraméterei** | A `Fill_box_2c` INPUT-listája `x, y (4)`, `w, h (2)`-t sorol fel, a `two_colors` külön nincs a listában (a szöveg említi). A `Fill_triangle_2c` `x0, y0, x1, y1, x2, y2 (6)` – a „(6)” nem egyezik a 3 × 2 × 16 bit = 12 byte-tal (a szöveg: „előjeles, 16 bites”). |
| 23 | **Print_string_ascii kódok** | `$80–$87` 8 kód, de 9 betűt sorol (Á…Ű); `$90–$97` ugyanígy. |
| 24 | **DrawRect szélesség/magasság** | [PDF] `Draw_rectangle`: `w`, `h` 8 bites; [HTML] `DrawRect(X1, Y1, RectW, RectH : integer)`: „bájtokban/pixelekben” (a TRSE `RectW`/`RectH` integer típusú). |
| 25 | **GetOpenFileSize** | [HTML]: csak a **16 bites** méretet adja vissza a $8004..$8005 címről; a [PDF] `Open_file` `file_size` mezője 4 byte. |
| 26 | **Elírások a [PDF]-ben** | „IRBG” (IRGB helyett, bitmap mód), „REG_FUNCTION_SELECT” (EXECUTE helyett, file műveleteknél), „PPREG_MEMORY_MAP_8M_P2_HIGH”, „terVal” (retVal), „read_bytres”, „Set_dot_color” leírásából hiányzó szín-paraméter (a pen színét használja). |

### 15.2 Nincs dokumentálva a forrásokban

- A **vSID regiszterek** kiosztása és jelentése (a [PDF] az internethez irányít); a $E0-tól számított offset explicit képlete (a [TRU] igazolja: SID reg *n* = $E0+*n*, ⚠ ezt a [PDF] nem mondja ki).
- A bitmap-mód **nibble-sorrendje** (melyik nibble a bal pixel).
- A **megszakítás-átadás** részletei: a sprite-ütközés „interrupt” a Z80-ban az alsó keret megkezdésekor generálódik, de az IRQ mód/vektor/engedélyezés részletei nincsenek leírva.
- A „**kis idő múlva**” törlődő bitek / normalizálódó értékek **pontos időzítése**; a belapozás időigénye.
- Az EXT CLI **teljes parancslistája** (a [PDF] a `HELP`-et említi), a `DS` drive-betűi a PSRAM-ra és DSK-ra, az `X` jelentése, a mount/unmount CLI-parancsok neve.
- A **fatfs / little_fs hibakódok** (a [PDF] kifejezetten nem taglalja).
- A **paraméter-hossz** a `Create_psram_drive` `size_in_blocks` paraméterénél; a retVal a `Draw_rectangle`, `Fill_rectangle`, `Fill_ellipse`, `Copy_sub_image`, `Fill_triangle_2c`, `Fill_box_2c`, `Replace_pixel_color` függvényeknél.
- A **$2A–$80** függvénykódok.
- A **IO RAM** (IO ROM felső 2 kB) pontos kiosztása a kártya saját 256 byte-os változó-területére.
- A **REG_USB_MSC_CMD** használata a [PDF] szerint „erősen korlátozott”, az input/output-ot a $D900/$DA00 címek jelölik; részletes paraméterlisták nincsenek, a 10.7 fgv-ek paraméterezésével azonosak.
- A HTML-beli **leírás nélküli 17 bejegyzés** (ld. 12.): `MapCardMemory`, `UnmapCardMemory`, `ReadCardByte`, `WriteCardByte`, `FillRect2C`, `GetDirEntryNamePtr/Attrib/Size/SizeHigh`, `GetStatSizeHigh`, `SetRegisterIncrement(Sec)`, `GetUsbStatus`, `IsUsbMouseConnected`, `IsUsbDriveConnected`, `GetMouseWheel`, `CopyDirToPSRAMEx` – a nevük alapján nem találok ki viselkedést.
- A **BASIC-ből** való hozzáférés módja (a [PDF] csak azt mondja, hogy BASIC-ből általában nem kell várakozni a regiszter-feldolgozásra; konkrét BASIC-példa nincs).
- A **TVC-FLOAT** formátum (a [PDF] a `tvc64k_plus.pdf` 29. (16.) oldalára hivatkozik).

### 15.3 Köszönetnyilvánítás ([PDF])

A [PDF] végén a szerző (Vass Sándor, 2026) köszönetet mond Kollár Zoltánnak (sprite kártya, inspiráció), a családjának, Mikus Lórántnak (tanácsok, segítség), a TVC közösségnek, Kis Róbertnek (lektorálás).
