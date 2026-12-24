# A VT-DOS 1.2 lemez programjai

Ez a leírás a `16.DSK` lemezkép `UTILS` könyvtárában lévő programokról szól. A lemez felépítése a [LEMEZ.md](LEMEZ.md)-ben van. A CONVERT.COM leírása külön készült el: [CONVERT.md](../convert/CONVERT.md).

Minden program Videoton TVC-re, VT-DOS alá készült, „Copyright (1987) IS Systems Ltd.” felirattal, 1.2-es verziószámmal. A betöltési cím 0100h.

| Program | Méret | MD5 | Feladata | Visszafejtés |
|---|---|---|---|---|
| BACKUP.COM | 14336 | `23664d743e3ebcde3fbeff2b451cf138` | fájlok és könyvtárak mentése | [BACKUP.asm](BACKUP.asm) |
| CHKDSK.COM | 5888 | `a812210049ae1cec12a354f96a295397` | lemezellenőrzés és javítás | [CHKDSK.asm](CHKDSK.asm) |
| CONVERT.COM | 10368 | `21a0d20dcb63f69fa0af7e2f243f6859` | másolás CP/M és VT-DOS között | [CONVERT.asm](../convert/CONVERT.asm) |
| DISKCOPY.COM | 13184 | `f6347cf0d1e0706c001fcaae6675ac18` | teljes lemez másolása | [DISKCOPY.asm](DISKCOPY.asm) |
| EDFORM.COM | 5760 | `c04b2c306045e626f460556cfb870fad` | a CONVERT formátumfájljának szerkesztése | [EDFORM.asm](EDFORM.asm) |
| TRANS.COM | 3328 | `fdc87b1be835dd204ee47f183f0e3425` | másolás karakterek cseréjével | [TRANS.asm](TRANS.asm) |
| UNDEL.COM | 3712 | `ab4918a97a639b836e2177ec2470cbbd` | törölt fájlok visszaállítása | [UNDEL.asm](UNDEL.asm) |
| XDIR.COM | 7936 | `c75b82ea6c49bd500f636c303f7f9ac8` | a teljes könyvtárfa listázása | [XDIR.asm](XDIR.asm) |

A COMMAND.COM kommentelt forrása már megvolt a repóban (`hbf/command/command.asm`). A lemezen lévő példány első 9831 bájtja azonos az ottani COMMAND.COM-mal, utána 25 bájt maradék van a fájl végén.

Az `.asm` fájlok sjasmplusszal lefordítva **bájtra azonosak** az eredeti programokkal. A leírásban szereplő címkék ott kereshetők. A visszaellenőrzés:

```
sjasmplus --raw=TRANS.NEW TRANS.asm
```

## Amire használat közben érdemes figyelni

Ezek a kódból derültek ki, és a súgóból vagy a kézikönyvből nem látszanak:

- **BACKUP /F**: ha a célon nem olvasható lemez van (például formázatlan vagy sérült), a program **kérdés nélkül** formázni kezd. Csak a felismert DOS-lemeznél és az idegen formátumú, de formázott lemeznél kérdez.
- **BACKUP és TRANS**: a célon lévő azonos nevű fájlt kérdés nélkül felülírja. A csak olvasható fájlt nem.
- **BACKUP /V**: sikeres mentés után az ellenőrző olvasás bekapcsolva marad.
- **BACKUP**: a súgó szerint a kötetnevet is átmásolja, a kódban viszont nincs ilyen művelet.
- **CHKDSK /F** után az UNDEL már nem tudja visszahozni a korábban törölt fájlokat.
- **DISKCOPY /X**: súgóban nem szereplő kapcsoló. Elhagyja a felülírás megerősítését.
- **EDFORM**: új formátum felvételekor a CTRL-C nem vet el, a formátum mégis bekerül a listába.

---

## 1. TRANS.COM – másolás karakterek cseréjével

### Használat

```
TRANS forrás [/A] [/H] [cél [/A] [/C] [/T átalakítás]]
```

- Forrás `/A`: szövegfájl, az első 1Ah (szövegvég) jelnél befejezi. Cél `/A`: a végére 1Ah-t ír.
- `/H`: a rejtett fájlokat is másolja.
- `/C`: a kis- és nagybetűt megkülönbözteti. Nélküle a csere a betűpár mindkét tagjára érvényes.
- `/T`: a cserék. Vagy a parancssorban sorolhatók fel (`betű=egy vagy két karakter`, vesszővel elválasztva), vagy fájlból jönnek. Név nélkül a `TRANS.DAT` a fájl.

### Fő lépések

1. Kinullázza az 512 bájtos átalakítási táblát (`TRTAB`), majd feltölti a parancssorból (`INLINE`) vagy fájlból (`FROMFILE`). A fájlt előbb a megadott vagy az aktuális könyvtárban keresi, aztán ott, ahonnan a program betöltődött.
2. Elemzi a forrást, a célt és a kapcsolókat (`DOCOPY`), majd sorra veszi az egyező fájlokat (`NEXTFILE`).
3. A szabad memória negyede a bemeneti puffer, a többi a kimeneti. A `COPYFILE` pufferenként olvas, cserél és ír.
4. A célfájl megkapja a forrás dátumát, idejét és attribútumait.
5. Hibánál vagy megszakításnál törli a félkész célfájlt (`COPYEND`).

### Adatok

`TRTAB`: 256 bájt az első új karakternek, 256 bájt a másodiknak, a régi karakter kódjával címezve. Ha az első helyen 0 áll, nincs csere. Emiatt 0 kódú karakterre cserélni nem lehet.

### Megjegyzések

- Az ékezetes betűk párjait is ismeri (80h–88h és 90h–98h).
- A forrás `/A` kapcsolójánál a már átalakított szövegben keresi az 1Ah jelet. Ha tehát egy csere 1Ah-t eredményez, a másolás ott véget ér.
- A másoló rész a COMMAND.COM beépített COPY parancsának rokona.

---

## 2. UNDEL.COM – törölt fájlok visszaállítása

### Használat

```
UNDEL fájlnév
```

A névben lehet `*` és `?`. Ha könyvtár nevét kapja, annak minden törölt bejegyzését megnézi.

### Az elv

A VT-DOS törléskor két dolgot hagy a lemezen:

- a könyvtárbejegyzés 0Ch bájtjába elteszi a név első betűjét,
- az utolsó FAT-példányban meghagyja a fájl láncát, és csak az elsőben szabadítja fel.

### Fő lépések

1. Ellenőrzi, hogy a lemez alkalmas-e: van-e `VOL_ID` jelzés, legalább két FAT, és volt-e rajta törlés (a bootszektor 46h bájtja nem 0). Ha nem alkalmas, „Cannot undelete on this disk” üzenettel vagy „nincs ilyen fájl” hibával kilép.
2. Mindkét FAT-ot 16 bites szavakra bontja (`READFATS`), és megjelöli a visszahozható alapegységeket (`MARK`).
3. Összegyűjti a mintának megfelelő törölt bejegyzéseket (`SCANDEL`).
4. Ha több bejegyzés ugyanarra a láncra mutat, a legjobbat választja (`SELECT`). Előnyben van az, amelynek a mérete egyezik a lánc hosszával.
5. Visszaírja a nevet, a méretet és a FAT-láncot (`RESTORE`, `WRITEFAT`), minden FAT-példányba.

### Megjegyzések

- Ha már van ilyen nevű fájl, a visszaállított a `FILE0001.UDL`, `FILE0002.UDL` … nevek közül kapja az első szabadot.
- Alkönyvtárat is vissza tud állítani, ha annak első két bejegyzése ép.
- A 0 hosszú fájl nem hozható vissza, mert nincs FAT-lánca.
- A súgó említi a `/H` kapcsolót, de a kód a fájlnéven kívül semmit nem fogad el, `/H`-ra érvénytelen paraméter hibát ad.

---

## 3. CHKDSK.COM – lemezellenőrzés

### Használat

```
CHKDSK [d:] [/F]
```

`/F` nélkül csak jelent, a lemezre nem ír. Ilyenkor az üzenetek feltételes módban vannak („would be …”).

### Fő lépések

1. Beolvassa a FAT-ot, és 16 bites munkatáblává bontja (`READFATS`). A sérült FAT-szektort a következő példányból próbálja olvasni.
2. Bejárja a teljes könyvtárfát saját veremmel, rekurzió nélkül (`WALK`). Minden fájlnál végigköveti a láncot (`CHAIN`), és ellenőrzi a méretet (`CHKSIZE`), alkönyvtárnál a `.` és `..` bejegyzést (`CHKDIR`).
3. Megkeresi az elveszett láncokat (`FINDLOST`). Ezeket kérdés után felszabadítja, vagy `FILE0001.CHK` … nevű fájlokká alakítja (`LOSTREP`, `MAKEFILE`).
4. `/F` esetén visszaírja a FAT-ot minden példányba (`WRITEFAT`).
5. Kiírja a keresztbe láncolt fájlokat (`CROSSREP`) és az összesítést (`REPORT`).

### Adatok

A FAT-munkatábla alapegységenként egy 16 bites szó. Az alsó 12 bit a következő elem. A felső négy jelző:

| Bit | Jelentése |
|---|---|
| 15 | fájlhoz vagy könyvtárhoz tartozik, hibás vagy fenntartott |
| 14 | keresztbe láncolt |
| 13 | elveszett lánc másik eleme mutat rá |
| 12 | feldolgozott elveszett lánc |

### Megjegyzések

- A keresztbe láncolt fájlokat csak felsorolja, nem választja szét.
- `/F` esetén a törölt bejegyzésekben elmentett kezdőbetűt is törli, és a FAT-példányokat azonossá teszi. Ezért az UNDEL-t **előtte** kell használni.
- Kevés memóriánál eldobja a könyvtárak nevét, ekkor a hibáknál nem írja ki az útvonalat.

---

## 4. EDFORM.COM – a FORMDATA.DAT szerkesztője

### Használat

```
EDFORM
```

Az aktuális könyvtárból tölti be a `FORMDATA.DAT`-ot, amelyből a CONVERT a CP/M lemezformátumokat veszi. A fájl szerkezete a [CONVERT.md](../convert/CONVERT.md)-ben van leírva. A menü: `1` új formátum, `2` szerkesztés, `3` törlés, `4` mentés és kilépés, `5` kilépés mentés nélkül. (A kézikönyv és a súgó még betűs menüt ír le.)

### Fő lépések

1. Beolvassa a teljes fájlt a memóriába (`FILEBUF`).
2. Szerkesztéshez vagy törléshez lapozható listából választat, laponként 7 formátummal (`SELECT`).
3. Az adatlapon (`EDITFORM`) a `FIELDS` tábla írja le a mezőket: kezelőrutin, sor, oszlop. Az ESC elfogadja a módosításokat, a CTRL-C elveti.
4. A beírt fizikai adatokból kiszámolja a CP/M paramétereket (`EF_DONE`).
5. Mentéskor a régi fájlt `FORMDATA.BAK`-ra nevezi át, és újat ír (`SAVE`).

### Megjegyzések

- Minden módosítás a memóriában marad, amíg a mentést nem választjuk. Az `5` nem figyelmeztet a mentetlen módosításokra.
- Az átnevezés eredményét nem ellenőrzi. Ha már van `FORMDATA.BAK`, az marad meg, és a mentés előtti változat elvész.
- Törléskor nem kér megerősítést.
- Szektorfordító táblát sávonként legfeljebb 64 CP/M szektorig (128 bájtos egységek) kezel.

---

## 5. XDIR.COM – könyvtárfa listázása

### Használat

```
XDIR [d:] [útvonal] [fájlnév] [/H]
```

Behúzással jelzi a könyvtárak mélységét. A csak olvasható fájlt `r`, a rejtettet `h` jelöli. A rejtettek csak `/H`-val látszanak.

### Fő lépések

1. Elemzi a parancssort, kiírja a kötet nevét (`GETVOL`).
2. A `TREE` rutin könyvtáranként két menetben dolgozik: előbb a fájlokat írja ki, aztán belép az alkönyvtárakba. Az alkönyvtárnál önmagát hívja, szintenként 48 bájt foglalásával.
3. A végén kiírja a fájlok számát, összméretét és a szabad helyet.

### Megjegyzések

- C nyelven írták, ezért a visszafejtés sok veremművelettel dolgozik. Ugyanez igaz a DISKCOPY-ra és a BACKUP-ra: a három program könyvtári rutinjai közösek.
- Apró hiba: egyetlen fájlnál is „files” feliratot ír. Az egyes számú üzenet benne van a programban, de sehol sem használja.

---

## 6. DISKCOPY.COM – teljes lemez másolása

### Használat

```
DISKCOPY d: [d:] [/X]
```

Ha csak a forrást adjuk meg, a cél az aktuális meghajtó. Paraméter nélkül mindkettőt bekéri. Egy meghajtóval is működik, ekkor lemezcserét kér.

A `/X` kapcsoló nincs a súgóban. Elhagyja a céllemez felülírására vonatkozó kérdést, és azt a figyelmeztetést is, amely 10-nél több lemezcsere előtt jelenne meg.

### Fő lépések

1. Előállítja egy formázott sáv képét a memóriában (`MKTRACK`): 9 darab, 512 bájtos szektor.
2. Felismeri a forráslemezt (`DETECT`). Előbb a bootszektor paramétereit nézi, aztán az Apricot formátumot, végül a FAT első bájtját (F8h–FFh).
3. Megnézi, hogy 40 sávos lemez van-e 80 sávos meghajtóban (`CHKDBL`). Ha igen, dupla léptetést használ.
4. Ellenőrzi a célmeghajtót (`CHKDST`): van-e elég sávja és második oldala.
5. Ha a cél már formázott, kiírja a kötetnevét, és rákérdez a felülírásra. Utána a 0. sávot újraformázza (`PREPDST`).
6. Lefoglal legfeljebb 10 sávpuffert (`ALLOCBUF`), majd felváltva olvas és ír (`COPYDISK`). Minden kiírt sávot vissza is ellenőriz.
7. Az első írási hiba után átvált arra, hogy másolás közben minden sávot megformáz.

### Megjegyzések

- A sáv beolvasását annál a szektornál kezdi, amelyik éppen a fej alá ér, így nem kell megvárnia az első szektort.
- A 0. sáv 0. oldalának hibája végzetes. Más sávok hibáját kiírja, megszámolja, és folytatja a másolást.
- A másolat **új kötetazonosítót** kap a bootszektor 47h–4Ah bájtján (`NEWVOLID`), mert a VT-DOS ezzel ismeri fel a lemezcserét. A másolat ezért nem bájtra azonos az eredetivel.
- Ha a bootszektorban nincs `VOL_ID` szöveg, a program a 46h–4Ah bájtokat akkor is átírja. Más rendszerű lemeznél ez a bootprogramot is érintheti.
- Csak lemezműveletet használ (DISKIO), a fájlokat nem értelmezi.

---

## 7. BACKUP.COM – fájlok és könyvtárak mentése

### Használat

```
BACKUP [forrás [cél]] [/D] [/F] [/M] [/T] [/V] [/X]
```

| Kapcsoló | Hatása |
|---|---|
| `/D` | csak a megadott könyvtár, az alkönyvtárak nélkül |
| `/F` | előtte a céllemez teljes törlése vagy formázása |
| `/M` | csak az utolsó mentés óta módosult fájlok (archív bit), majd a bit törlése a forráson |
| `/T` | a másolat az aktuális dátumot kapja, nem az eredetit |
| `/V` | ellenőrzés íráskor |
| `/X` | nincs kérdés |

Paraméter nélkül bekéri a forrást és a célt. Ha a két meghajtó fizikailag ugyanaz, hibával kilép. A MAPDISK-kel megosztott egyetlen meghajtót a súgó szerint kezeli.

### Fő lépések

1. Elemzi a paramétereket (`PARSEARGS`, `OPTIONS`).
2. `/F` esetén előkészíti a céllemezt (`PREPDST`):
   - DOS-lemeznél a kérdés után csak a FAT-okat és a gyökérkönyvtárat törli.
   - Egyébként megformázza az egész lemezt, és új bootszektort ír (`MKBOOT`), „VTDOS1.0” jelzéssel.
3. A `TREE` bejárja a forrást, és önmagát hívja minden alkönyvtárra. A célon létrehozza a hiányzó könyvtárakat.
4. A fájlokat akkora részletekben másolja, amekkora a szabad memória (`READF`, `WRITEF`).
5. A végén kiírja a másolt fájlok számát.

### A `/F` által készített formátum

| Lemez | FAT-azonosító | Szektor/alapegység | Gyökérbejegyzés | Szektor/FAT |
|---|---|---|---|---|
| 40 sáv, egy oldal | FCh | 1 | 64 | 2 |
| 40 sáv, két oldal | FDh | 2 | 112 | 2 |
| 80 sáv, egy oldal | F8h | 2 | 112 | 2 |
| 80 sáv, két oldal | F9h | 2 | 112 | 3 |

### Megjegyzések

- Ha a célon már van ilyen nevű csak olvasható fájl, rendszerfájl vagy könyvtár, a fájlt kihagyja, ezt kiírja, és folytatja.
- Ha megszakad, a félkész célfájlt törli (`DELTGT`).
- A másolat archív bitje mindig 1 lesz.
- A `/V` a rendszer ellenőrző módját kapcsolja be, és egy megszakításkezelőre bízza a visszaállítást. Rendes befejezéskor azonban a program ezt a kezelőt előbb törli (`QUIT`), így a visszaállítás csak hibánál fut le. A mód a `VAR` paranccsal állítható vissza.
- A fájlban a pufferek helyén egy másik program, valószínűleg az M80 makróassembler darabjai láthatók (04A0h-tól). Ezek nem részei a működésnek.

---

## 8. Használt rendszerhívások

A FISH a VT-DOS fájlkezelője (0008h), a DISKIO az alacsony szintű lemezkezelő (0010h), a BDOS a CP/M-szerű belépési pont (0005h).

| Program | FISH | BDOS | DISKIO |
|---|---|---|---|
| TRANS | 01, 04, 05, 06, 08, 0B–10h | 02, 80h, 82h | – |
| UNDEL | 01, 04, 12h, 13h, 16h | 02, 80h, 83h | – |
| CHKDSK | 03, 12h, 13h, 16h | 02, 08, 0B, 19h, 2Ah, 2Ch, 80h, 83h | – |
| EDFORM | – | 06, 08, 0B, 0F, 10h, 13h, 16h, 17h, 1Ah, 26h, 27h, 80h, 82h | – |
| XDIR | 01, 04, 05, 0E | 02, 1Bh, 80h, 82h | – |
| DISKCOPY | 04, 0E, 16h, 1Ah | 02, 08, 0B, 19h, 80h, 82h, 83h | 0–4, 6, 8 |
| BACKUP | 01, 04–08, 0B–10h, 12h, 13h, 16h, 1Ah | 02, 08, 0A, 0B, 2Eh, 80h, 82h, 83h | 0, 2, 4, 6, 8 |

A hívások jelentése az `.asm` fájlokban a hívás mellett van. Részletes leírásuk: `tvcvt-doskompfdiszk.md` 5.3.4. és 5.4. fejezet, `VT DOS operacios rendszer.md` 4. fejezet.

## 9. Mire épül a leírás?

**A programok kódjából igazolt:** a lépések, a kapcsolók, az adatszerkezetek és a megjegyzésekben felsorolt eltérések. Az `.asm` fájlok mindegyikét lefordítottam, és összehasonlítottam az eredetivel.

**Dokumentációval egyeztetve:** a rendszerhívások, a hibakódok és az FCB-k jelentése.

**Nem próbáltam ki:** ezt a hét programot sem emulátorban, sem valódi TVC-n nem futtattam. A viselkedésükről szóló állítások a kód olvasásán alapulnak. A CONVERT kivétel, annak másolását szimulációban ellenőriztem.

**Feltételezés:** az eredeti forrásnyelv a DISKCOPY-nál, a BACKUP-nál és az XDIR-nél (C, 8080-as kódot adó fordítóval) a hívási módból és a könyvtári rutinokból következik, közvetlen bizonyíték nincs rá. A címkék nevei tőlem származnak.
