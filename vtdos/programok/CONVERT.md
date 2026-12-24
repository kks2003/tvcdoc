# A CONVERT.COM működése

**VT-DOS CONVERT 1.2**, Copyright (1987) IS Systems Ltd. Videoton TVC, VT-DOS.
Fájlméret: 10368 bájt, MD5: `21a0d20dcb63f69fa0af7e2f243f6859`, betöltési cím: 0100h.

A kommentelt visszafejtés a mellékelt `CONVERT.asm`. sjasmplusszal lefordítva bájtra azonos az eredetivel. A leírásban szereplő címkék (például `COPY_FILE`) ott kereshetők.

## 1. Mire való?

Fájlokat másol CP/M-es és VT-DOS-os (FAT-os) lemezek között, mindkét irányban. Emellett kilistázza mindkét lemez könyvtárát, és törölni is tud rajtuk.

A VT-DOS nem ismeri a CP/M lemezszerkezetét, ezért a program egy **saját, kis CP/M fájlkezelőt** tartalmaz. Ez közvetlen szektorműveletekkel éri el a lemezt. A különféle CP/M lemezformátumok leírását külön fájlból, a `FORMDATA.DAT`-ból olvassa.

## 2. Használat

```
CONVERT [útvonal]
```

Az útvonal elhagyható. Lehet egy formátumfájl neve, vagy egy könyvtár, amelyben a `FORMDATA.DAT` van. Helyettesítő karakter nem lehet benne. A program így keresi a fájlt:

1. a megadott helyen, vagy ennek hiányában az aktuális könyvtárban,
2. ha nem adtunk meg sem útvonalat, sem nevet, és az aktuális könyvtárban nincs meg, akkor a 003Eh címen lévő mutató által jelölt útvonalon, vagyis ahonnan a program betöltődött.

`FORMDATA.DAT` nélkül a program kilép. Ha megvan, bekéri a CP/M meghajtó betűjelét (üres válasz: az aktuális meghajtó), majd megjelenik a menü:

| Gomb | Művelet |
|---|---|
| 1 | Másolás CP/M-ről VT-DOS-ra |
| 2 | Másolás VT-DOS-ról CP/M-re |
| 3 | CP/M könyvtár, szabad hellyel |
| 4 | VT-DOS könyvtár, szabad hellyel |
| 5 | CP/M fájlok törlése |
| 6 | VT-DOS fájlok törlése |
| 7 | CP/M meghajtó váltása |
| 8 | VT-DOS meghajtó és útvonal váltása |
| 9 | CP/M lemezformátum választása |
| 0 | Kilépés |

**Fájlnevek.** A `*` és a `?` használható, a kisbetűket nagybetűre váltja. Üres célnév vagy listázási minta `*.*`-ot jelent. Forrásnévnél és törlésnél kötelező nevet adni. Másoláskor át is lehet nevezni: a `*.DAT` forrás és `*.BAK` cél kicseréli a kiterjesztést.

**Egy meghajtóval** is működik. Ha a két oldal ugyanarra a fizikai egységre esik, a program lemezcserét kér.

### Amire érdemes figyelni

- A célon lévő azonos nevű fájlt **kérdés nélkül felülírja**.
- A törlés **nem kér megerősítést**. VT-DOS oldalon a rendszer a csak olvasható fájlokat nem törli.
- A másolt fájl mérete mindig 128 bájt többszöröse lesz. VT-DOS-ról másolva a rendszer 0-val tölti ki az utolsó rekordot. CP/M-ről másolva a program nem keresi a szövegvégjelet (1Ah), és nem vágja le a fájl végét.
- CP/M oldalon csak a **0. felhasználói terület** fájljait látja. Új fájlt is oda ír.
- A CP/M név attribútumbitjeit (például írásvédett) nem törli. Ilyen fájl pontos névvel nem található meg, csak ha az érintett karakter helyén `?` vagy `*` áll.
- Az extentszám 31 fölötti átvitelét nem kezeli, ezért 512 KB-nál nagyobb CP/M fájlt nem kezel helyesen.

## 3. Fő lépések

### Indulás (`START`, 013Dh)

1. Lekérdezi az aktuális meghajtót és a fejléptetés sebességét (a `STEP_RATE` rendszerváltozót, FISH 1Ah).
2. Megkeresi, beolvassa és ellenőrzi a `FORMDATA.DAT`-ot (`FIND_FORMDATA`, `LOAD_FORMAT`). A fájlban alapértelmezettnek jelölt formátumot választja, ennek hiányában az elsőt.
3. Beállítja a saját lemezhiba-kezelőjét, bekéri a CP/M meghajtót, majd belép a menübe.

### Formátum kiválasztása (`LOAD_FORMAT`, 08E6h)

A 9-es menüpont újraolvassa a fájlt, és laponként hét formátumot kínál (2–8: választás, 1 és 9: lapozás, 0: kilépés a rendszerbe). A választott rekord az aktív paraméterblokkba (`DPB`, 260Dh) kerül. Több mezőt a program maga számol ki: BLM, EXM, AL0, AL1 és a foglaltsági térkép hossza.

### CP/M lemez felismerése (`CPM_SELECT`, `DETECT_DISK`)

Minden CP/M művelet előtt lefut:

1. A 8. sávon kiolvas egy szektorazonosítót. A 0. oldalon a 0-s oldalszámot várja.
2. Ha a lemezen a sávszám 8, minden rendben. Ha 4, akkor 40 sávos lemez van 80 sávos meghajtóban, és kettős léptetésre vált. Más érték hiba.
3. Kétoldalas formátumnál a hátoldalon 1-es oldalszámot vár.
4. Végigolvassa a könyvtárat, felépíti a foglaltsági térképet, és megszámolja a szabad blokkokat.

### Másolás (`COPY`, 0D11h)

1. Előkészíti mindkét oldalt, és bekéri a forrás- és célnevet.
2. Legfeljebb tíz illeszkedő nevet gyűjt össze egy listába.
3. A lista minden fájljára (`COPY_FILE`, 0DE9h):
   - összeállítja a célnevet (a `?` helyére a forrás karaktere kerül), és megnyitja a forrást;
   - a szabad memóriát megtöltő darabban olvas, de legfeljebb C000h címig;
   - az első olvasás után törli a régi célfájlt, és létrehozza az újat;
   - kiírja a puffert, és ezt ismétli, amíg a puffer tele lett;
   - lezárja a célfájlt.
4. Ha a tízes lista tele volt, újrakezdi a keresést, és átlépi a már lemásolt darabszámot.

Hiba vagy megszakítás esetén a félkész célfájlt lezárja és törli.

### Szektorpufferelés (`READ128`, `WRITE128`, 204Fh–2163h)

A CP/M 128 bájtos rekordokban gondolkodik, a lemezen viszont nagyobb szektorok lehetnek. A program egyetlen, legfeljebb 1024 bájtos szektort tart a memóriában, és csak akkor írja vissza, ha másikra van szükség. Könyvtáríráskor azonnal kiír. Újonnan lefoglalt blokknál nem olvassa be előre a szektort. Ez a CP/M-ből ismert „blocking/deblocking” eljárás.

A rekord helye: `sáv = rekord / SPT + OFF`, a maradékot a szektorfordító tábla alakítja át. Kétoldalas lemeznél a sávszám legalsó bitje az oldal.

### Hibakezelés

A szektorműveleteket ismétli: ha a hibabájt 0. bitje áll, kétszer, egyébként ötször próbálkozik. Utána párbeszédet nyit: megszakítás, ismétlés vagy kihagyás (A/R/I). CTRL-C, CTRL-ESC és megszakított lemezművelet után a menübe tér vissza.

## 4. Rendszerhívások

### VT-DOS, CALL 0005h (C = funkció)

| C | Művelet | Hol használja |
|---|---|---|
| 06h | karakter kiírása | minden képernyőkimenet |
| 08h | gomb olvasása visszhang nélkül | menü, válaszok |
| 0Ah | sor beolvasása | nevek, útvonalak |
| 0Bh | konzolállapot | gombra várás, CTRL-C figyelése lemezműveletnél |
| 0Eh | meghajtó kiválasztása | 8. menüpont |
| 0Fh, 10h | megnyitás, lezárás | másolás |
| 11h, 12h | első és következő keresése | másolás, könyvtár |
| 13h, 16h | törlés, létrehozás | másolás, törlés |
| 19h | aktuális meghajtó | indulás, menü |
| 1Ah | átviteli cím | másolás, könyvtár |
| 1Bh | lemezfoglaltság | szabad hely |
| 26h, 27h | blokkos írás, olvasás (128 bájtos rekordok) | másolás |
| 80h | kilépés hibakóddal (B) | kilépés |
| 82h | megszakításkezelő beállítása (DE) | menü, másolás, formátumválasztó |
| 83h | lemezhiba-kezelő beállítása (DE) | indulás |

### FISH, CALL 0008h (A = funkció)

A FISH a VT-DOS fájlkezelője a lemez-ROM-ban. A részletes leírás: `tvcvt-doskompfdiszk.md`, 5.3.4. fejezet.

| A | Művelet | Hogyan használja a program |
|---|---|---|
| 01h | útvonalnév elemzése | HL = szöveg, DE = FCB, C = 0: a fájlnév az FCB-be kerül, 1: az útvonalban marad; vissza: B = jelzőbitek, C = záró karakter |
| 02h | könyvtárváltás | HL = elemzett útvonal |
| 03h | aktuális könyvtár | B = meghajtó; vissza: HL = szöveg a lemezcsatoló RAM-jában |
| 04h | első keresése | HL = útvonal vagy FCB, DE = keresett név, BC = hely a talált FCB-nek |
| 0Ch | fájl megnyitása | HL = keresési FCB, DE = talált FCB |
| 0Fh | olvasás fájlból | IX = puffer, BC = hossz; vissza: IX = adat vége, A = ECh (.EOF) fájlvégnél |
| 16h | logikai meghajtóból aktuális egység | B = meghajtó; vissza: C = egység (1–4 használható a DISKIO-val) |
| 1Ah | rendszerváltozó olvasása | B = 0, E = 22h (`STEP_RATE`); vissza: D = érték |

A FISH a saját, 48 bájtos FCB-jét használja. Ez nem azonos a CP/M-es FCB-vel: a név a 8., a meghajtószám a 7. bájton áll, az első bájt FFh vagy FEh.

### DISKIO, CALL 0010h (A = művelet)

| A | Művelet |
|---|---|
| 0 | alaphelyzet |
| 1 | szektor olvasása |
| 2 | szektor írása |
| 6 | szektorazonosító olvasása (6 bájt) |

Paraméterek: B = egység bitmaszkja (1, 2, 4, 8), C = oldal, D = sáv (FFh: az aktuális), E = szektor, H = kapcsolók, L = szektorok száma (itt mindig 1), IX = puffer.

A H kapcsolói: bit 0–1 léptetési sebesség, bit 3 dupla pálya (40 sávos lemez 80 sávos meghajtóban), bit 5 szimpla sűrűség (FM).

A = 0 jelenti a sikert, különben hibabitek: 0 nem üzemkész, 1 ellenőrzési hiba, 2 adatvesztés, 3 CRC-hiba, 4 a szektor nem található, 6 írásvédett, 7 hibás parancs vagy meghajtó. Részletesen: `tvcvt-doskompfdiszk.md`, 5.4. fejezet.

A TVC-t a program egyetlen helyen éri el közvetlenül: a 02h lapozóporton, amikor az aktuális könyvtár nevét átmásolja a bővítőmemóriából (`GET_PATH`, 0408h).

### A saját CP/M kezelő funkciói (`CPM_BDOS`, 1AF9h)

0Eh, 0Fh, 10h, 11h, 12h, 13h, 16h, 1Ah, 26h és 27h, a megszokott CP/M jelentéssel és FCB-vel. A 26h és a 27h itt blokkos írás és olvasás, HL-ben a rekordok számával. A többi funkció üres.

A közös rutinok (`BDOS_SRC`, `BDOS_DST`) a `SIDE` jelző (07B8h) alapján döntik el, hogy ez vagy a VT-DOS kapja-e a hívást. Ezért elég a két irányhoz egyetlen másolórutin.

## 5. Adatszerkezetek

### FORMDATA.DAT

```
1 bájt    formátumok száma
rekordok  egymás után
1 bájt    FFh zárójel
```

Egy rekord: a formátum neve 0-val vagy `$`-ral lezárva, utána 20 bájt paraméter, végül a szektorfordító tábla (SPT bájt). A név a zárójellel együtt férjen el 25 bájtban. A teljes fájl csak a program fölötti szabad memóriáig nőhet.

| Eltolás | Méret | Tartalom |
|---|---|---|
| +0 | 2 | SPT: 128 bájtos rekordok száma sávonként (legfeljebb 255) |
| +2 | 1 | BSH: blokkméret = 128 × 2^BSH |
| +3 | 1 | BLM (a program számolja, a fájlbeli érték közömbös) |
| +4 | 1 | EXM (számított) |
| +5 | 2 | DSM: legnagyobb blokkszám |
| +7 | 2 | DRM: legnagyobb könyvtári bejegyzés |
| +9 | 2 | AL0, AL1 (számított) |
| +11 | 2 | nem használt; a CP/M-ben itt a CKS áll |
| +13 | 2 | OFF: fenntartott sávok száma |
| +15 | 1 | bit 0: írássűrűség; 1 = dupla (MFM), 0 = szimpla (FM), ekkor a DISKIO kapcsolók 5. bitje 1 lesz |
| +16 | 1 | bit 0: kétoldalas lemez |
| +17 | 1 | nem 0: ez az alapértelmezett formátum |
| +18 | 1 | szektorméret: 128 × 2^n bájt (legfeljebb n = 3) |
| +19 | 1 | az első szektor száma |
| +20 | SPT | szektorfordító tábla, 1-től számozott rekordokkal |

### A vizsgált FORMDATA.DAT tartalma

2063 bájt, MD5: `863f4f683eceee836cd4b32ecc1aef00`. 31 formátumot tartalmaz, a szerkezete pontosan egyezik a fenti leírással. Minden név `$`-ral végződik, és a CKS helyén mindenhol 0 áll.

Az alapértelmezett a 31., a **TV Computer**: kétoldalas, sávonként 9 darab 512 bájtos szektor, 2 KB-os blokkok, 128 könyvtári bejegyzés. Ezért nem kell a TVC saját CP/M-es lemezeihez a 9. menüpont. (Ez feltehetően az UPM formátuma.)

A „fenntartott” oszlop kétoldalas lemeznél oldalanként külön számolja a sávokat. A kapacitás a könyvtárat is tartalmazza.

| # | Név | Oldal | Sűrűség | Szektor/sáv | Első szektor | Blokk | Könyvtár | Fenntartott | Kapacitás |
|---|---|---|---|---|---|---|---|---|---|
| 1 | EXDOS double sided | 2 | dupla | 9 × 512 | 1 | 4 KB | 128 | 2 | 708 KB |
| 2 | GEMDDDS | 2 | dupla | 10 × 512 | 0 | 2 KB | 128 | 2 | 340 KB |
| 3 | DECVT180 | 1 | dupla | 9 × 512 | 1 | 1 KB | 64 | 2 | 172 KB |
| 4 | BBC | 1 | szimpla | 10 × 256 | 0 | 1 KB | 64 | 0 | 87 KB |
| 5 | Cromemco SDSS | 1 | szimpla | 18 × 128 | 1 | 1 KB | 64 | 3 | 84 KB |
| 6 | Gemini Galaxy DS | 2 | dupla | 10 × 512 | 0 | 4 KB | 128 | 2 | 788 KB |
| 7 | Gemini Galaxy SS | 1 | dupla | 10 × 512 | 0 | 4 KB | 128 | 2 | 388 KB |
| 8 | Gemini DDDS | 2 | dupla | 10 × 512 | 0 | 2 KB | 128 | 1 | 344 KB |
| 9 | Gemini SDDS | 2 | szimpla | 18 × 128 | 1 | 1 KB | 64 | 3 | 150 KB |
| 10 | IBM-PC CP/M 86 | 1 | dupla | 8 × 512 | 1 | 1 KB | 64 | 1 | 156 KB |
| 11 | BT Merlin M3300 | 2 | dupla | 15 × 256 | 1 | 2 KB | 64 | 6 | 240 KB |
| 12 | BT Merlin M2200 | 2 | dupla | 10 × 512 | 1 | 2 KB | 128 | 36 | 620 KB |
| 13 | Nascom QDDS | 2 | dupla | 10 × 512 | 1 | 2 KB | 128 | 2 | 760 KB |
| 14 | Nascom QDSS | 1 | dupla | 10 × 512 | 1 | 2 KB | 128 | 2 | 374 KB |
| 15 | NCR Decision Mate 5 | 2 | dupla | 8 × 512 | 1 | 2 KB | 296 | 3 | 784 KB |
| 16 | Osborne DD | 1 | dupla | 5 × 1024 | 1 | 1 KB | 64 | 3 | 185 KB |
| 17 | Osborne SD | 1 | szimpla | 10 × 256 | 1 | 2 KB | 64 | 3 | 92 KB |
| 18 | Rair Black Box DDDS | 2 | dupla | 30 × 128 | 1 | 1 KB | 64 | 3 | 251 KB |
| 19 | RML SDSS | 1 | szimpla | 16 × 128 | 1 | 1 KB | 64 | 3 | 74 KB |
| 20 | SuperBrain 40 | 1 | dupla | 10 × 512 | 1 | 2 KB | 64 | 2 | 190 KB |
| 21 | SuperBrain DD | 1 | dupla | 10 × 512 | 1 | 2 KB | 64 | 2 | 164 KB |
| 22 | SuperBrain QD | 2 | dupla | 10 × 512 | 1 | 2 KB | 64 | 2 | 340 KB |
| 23 | S.D.Sales SSSD | 1 | szimpla | 18 × 128 | 1 | 1 KB | 64 | 3 | 72 KB |
| 24 | TeleVideo 802 | 2 | dupla | 18 × 256 | 1 | 2 KB | 64 | 2 | 350 KB |
| 25 | Wang PC | 2 | dupla | 9 × 512 | 1 | 2 KB | 64 | 2 | 306 KB |
| 26 | Lynx SS | 1 | dupla | 10 × 512 | 1 | 1 KB | 64 | 2 | 190 KB |
| 27 | Xerox 820 SDSS | 1 | szimpla | 18 × 128 | 1 | 1 KB | 32 | 3 | 83 KB |
| 28 | Amstrad 464 (data) | 1 | dupla | 9 × 512 | 193 | 1 KB | 64 | 0 | 180 KB |
| 29 | Amstrad 464 (sys) | 1 | dupla | 9 × 512 | 65 | 1 KB | 64 | 2 | 171 KB |
| 30 | Amstrad PCW8256 | 1 | dupla | 9 × 512 | 1 | 1 KB | 64 | 1 | 175 KB |
| 31 | TV Computer | 2 | dupla | 9 × 512 | 1 | 2 KB | 128 | 4 | 702 KB |

### Fontosabb memóriaterületek

| Cím | Tartalom |
|---|---|
| 0620h–06E7h | verem |
| 06E8h | sorpuffer |
| 07ACh–07B8h | állapotváltozók (meghajtók, egységek, jelzők) |
| 116Eh | könyvtárpuffer a kereséshez |
| 11EEh | tíz fájlnév listája (10 × 11 bájt) |
| 125Eh, 127Fh | forrás- és célminta |
| 12A0h, 12C4h | forrás- és cél-FCB |
| 1309h–1AD1h | üzenettábla: hossz, azonosító, szöveg, 0; FFh zárja |
| 1F31h | a CP/M kezelő könyvtárpuffere |
| 220Dh–260Ch | szektorpuffer (1024 bájt) |
| 260Dh | aktív lemezparaméter-blokk és szektortábla |
| 2725h | formátumfájl beolvasási helye, később a foglaltsági térkép és a másolópuffer |

### A két meghajtó közös használata

`CPM_UNIT` (07B1h) és `VT_UNIT` (07B3h) a fizikai egységek. Ha egyeznek, minden művelet után az `ASK_CPM_DISK` vagy az `ASK_VT_DISK` jelző kéri a másik lemezt, mielőtt a program ahhoz az oldalhoz nyúlna.

## 6. Furcsaságok a kódban

- **Hiba a kilépésnél (026Ch).** Ha a megszakítás oka nem CTRL-C, CTRL-ESC vagy Abort, a program meghajtót vált, de meghajtószám helyett a hibakódot adja át. A szándék feltehetően az induló meghajtó visszaállítása volt: azt a program induláskor elteszi (07ACh), de sehol sem olvassa vissza.
- **Az NCR Decision Mate 5 formátumra kockázatos írni.** A formátumfájl 296 könyvtári bejegyzést ad meg, ez 4,6 blokk. A program lefelé kerekít, és csak 4 blokkot foglal le, ezért egy új fájl felülírhatja a könyvtár utolsó 40 bejegyzését. A megadott kapacitás (784 KB) sem fér el 80 sávon, tehát valószínűleg maga a rekord hibás.
- **Eltérő könyvtárfoglalás.** A BT Merlin M3300 és a SuperBrain 40 rekordja 2 blokkot jelöl a könyvtárnak, a program viszont a bejegyzésszámból 1-et számol. A 64 bejegyzés elfér 1 blokkban, ezért ez nem okoz adatvesztést.
- **Elérhetetlen kód (08DAh).** A „Cannot open format data file” üzenet sosem jelenik meg. Megnyitási hibánál a program induláskor hibakóddal kilép, a 9. menüpontnál a „Format data file not found” üzenetet írja ki.
- **Eltérések a VT-DOS kézikönyvtől.** A kézikönyv szerint fájlnév nélkül minden művelet `*.*`-ot használ, ebben a változatban viszont a forrásnév és a törlendő név kötelező. A formátumok laponként nem nyolcasával, hanem hetesével jelennek meg.
- **A lemezhiba-kezelő „Ignore” jelzése.** A program akkor kínálja fel a kihagyást, ha A = 0. Ez egyezik a FISH leírásával és a ROM kódjával, a VT-DOS kézikönyv 4.4.46. pontja viszont fordítva írja.
- **Fordítási maradvány a fájl végén (260Dh–297Fh).** Itt a fordító szimbólumtáblájának darabja áll (`VTDOS`, `FISH`, `DISKIO`, `CP_OPEN`…). Futáskor munkaterület, a programnak nincs rá szüksége.

## 7. Mire épül a leírás?

**A program kódjából igazolt:** a menü, a program lépései, a saját CP/M kezelő, a `FORMDATA.DAT` szerkezete, a memóriatérkép, valamint a felsorolt korlátok és furcsaságok.

**Dokumentációval egyeztetve:** a VT-BDOS, FISH és DISKIO hívások, a hibakódok és a kapcsolóbitek jelentése. Források ebben a repóban: `VT DOS operacios rendszer.md`, `tvcvt-doskompfdiszk.md`, `hbf/*.asm`.

**Szimulációval kipróbált:** a programot Z80-emulátorban futtattam az eredeti `FORMDATA.DAT`-tal, mesterséges lemezekkel és utánzott rendszerhívásokkal. Mind a 31 formátumban átmásoltam egy 38 400 bájtos fájlt a CP/M lemezre, majd vissza. A tartalom minden esetben hibátlan volt, a CP/M lemezt a programtól független olvasóval is ellenőriztem.

**Nem próbáltam ki:** valódi TVC-n, valódi VT-DOS alatt és valódi CP/M lemezzel.

**Feltételezés maradt:** hogy a „TV Computer” formátum pontosan az UPM lemezformátuma, és hogy az NCR rekord a formátumfájlban hibás.
