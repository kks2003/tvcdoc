# A VT-DOS 1.2 lemez felépítése

A `16.DSK` egy teljes, 360 KB-os rendszerlemez képe: 368640 bájt, MD5 `a777a9bfda331c1af83bd23652b51a96`. A fájlban a szektorok egymás után következnek, fejléc nélkül. 2 oldal × 40 sáv × 9 szektor × 512 bájt, összesen 720 szektor.

A fájlrendszer FAT12, az MS-DOS 360 KB-os lemezével azonos elrendezéssel. A lemezen lévő programok leírása: [PROGRAMOK.md](PROGRAMOK.md).

## Szektortérkép

| Logikai szektor | Cím a fájlban | Tartalom |
|---|---|---|
| 0 | 00000h | bootszektor |
| 1–2 | 00200h | első FAT |
| 3–4 | 00600h | második FAT |
| 5–11 | 00A00h | gyökérkönyvtár, 112 bejegyzés helye |
| 12–355 | 01800h | fájlok és alkönyvtárak (172 KB, 2–173. alapegység) |
| 356–357 | 2C800h | szabad, egy korábbi szövegfájl maradványa |
| 358–359 | 2CC00h | szabad, az XDIR.HLP végének régi másolata |
| 360–719 | 2D000h | szabad, végig E5h (formázási töltelék) |

A logikai szektorszámból a fizikai hely: sáv = szám / 18, oldal = (szám mod 18) / 9, szektor = (szám mod 9) + 1. Egy alapegység 2 szektor (1 KB), az *n*. alapegység első szektora 12 + (*n* − 2) × 2.

## Bootszektor

Van bootszektor, de **nem indít rendszert**. A VT-DOS a floppycsatoló ROM-jában van, a lemezről csak a COMMAND.COM-ot tölti be. A bootszektor a lemez paramétereit és azonosítóját tárolja.

| Hely | Tartalom | Jelentés |
|---|---|---|
| 00h | EB FE 90 | ugrás önmagára (x86-os kód). PC-n indítva a gép itt megállna |
| 03h | „VTDOS1.2” | a formázó rendszer neve |
| 0Bh | 512 | szektorméret |
| 0Dh | 2 | szektor/alapegység |
| 0Eh | 1 | fenntartott szektorok |
| 10h | 2 | FAT-ok száma |
| 11h | 112 | gyökérkönyvtár bejegyzései |
| 13h | 720 | összes szektor |
| 15h | FDh | lemeztípus: 40 sáv, két oldal, 9 szektor |
| 16h | 2 | szektor/FAT |
| 18h | 9 | szektor/sáv |
| 1Ah | 2 | oldalak száma |
| 1Eh | C9h | egyetlen `RET`: itt az MSX-ek keresnének bootprogramot |
| 40h | „VOL_ID” | jelzi, hogy van kötetazonosító |
| 46h | 1 | volt már törlés a lemezen (az UNDEL ezt nézi) |
| 47h–4Ah | 05 1C 5C 1F | véletlen kötetazonosító, a lemezcsere felismeréséhez |
| 64h–1FFh | E5h | töltelék |

## Fájlok

A kötet neve „VT-DOS 1.2”, 1993. szeptember 11-i dátummal. A programok dátuma 1988. március 23., a súgófájloké 1987. március 16–17.

| Hely | Fájlok |
|---|---|
| gyökér | COMMAND.COM (9856 bájt), AUTOEXEC.BAT (100 bájt) |
| UTILS | BACKUP, CHKDSK, CONVERT, DISKCOPY, EDFORM, TRANS, UNDEL, XDIR (.COM) és FORMDATA.DAT |
| HELP | 44 súgófájl (.HLP), parancsonként egy, angolul |

Az AUTOEXEC.BAT kiírja a „TV COMPUTER DOS 1.2, Copyright 1988 VIDEOTON” feliratot, beállítja a keresési utat az UTILS könyvtárra, majd bekéri a dátumot és az időt.

A fájlok hézag nélkül követik egymást. Egyetlen kivétel a HELP könyvtár: második alapegysége (298–299. szektor) az RD.HLP és a REM.HLP között van, mert a könyvtár fájlmásolás közben betelt.

## Törölt adatok nyomai

- A gyökérkönyvtárban van egy törölt bejegyzés: `SZERKESZ.CAS`, 1993. szeptember 11. A név első betűjét a VT-DOS a 0Ch bájtban őrizte meg. A bejegyzés mérete 0, adat nem tartozik hozzá, ezért az UNDEL kódja szerint nem állítható vissza.
- A 356–357. szektorban egy TV-Computeres szövegfájl eleje maradt meg: „Ez egy minta szoveg, mely a VIDEOTON TV-Computer kazettas szovegszerkes…”. Az ehhez tartozó 174. alapegység az első FAT-ban szabad, a másodikban foglalt. Ez a két FAT közötti egyetlen eltérés, és így hagyja a VT-DOS a törölt fájlokat.

## Mire épül a leírás?

**A lemezképből közvetlenül kiolvasva:** a szektortérkép, a bootszektor bájtjai, a FAT-ok, a könyvtárak és a fájlok helye.

**Dokumentációval egyeztetve:** a bootszektor VT-DOS-os mezői és a törlés módja (`tvcvt-doskompfdiszk.md`, 5.3.3. fejezet).

**Feltételezés:** hogy a 174. alapegység a törölt SZERKESZ.CAS tartalma volt. A név és a szöveg témája (szövegszerkesztő) erre utal, de a bejegyzés már nem mutat rá.
