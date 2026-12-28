# 3. Csempék – pálya, sorrajzoló, oszloprajzoló

Forrás: `src/alap/02_palya_csempe.asm`, `03_sor_rajzolas.asm`, `04_oszlop_rajzolas.asm`.

## Adatok

- **Pálya**: 64 x 64 byte-os tömb a 0EC00h-n (egy byte = csempekód). Ebből 30 x 30 a
  használt rész. `pbMapCell` (D = tx, E = ty) adja a kódot. A pályán kívül `pbOutCell`
  (fekete, nem járható).
- **Csempe-grafika**: 8 byte x 32 raszter-sor, sorfolytonosan (8 byte / sor), 256 byte.
- **Csempe-tábla**: 0C000h, kódonként egy szó: a grafika címe. A `pbTileAt` kódból
  grafikacímet ad (a tábla lapra igazított, `ld h,0C0h`).
- Csempekoordináta: `tx = wx >> 3`, `ty = wl >> 5`. A csempén belül: oszlop `wx & 7`,
  raszter-sor `wl & 31`.

A memóriatérkép a `src/alap/valtozok.asm` végén van (táblák az U3 RAM-ban: 0C000h csempe-tábla,
0CF00h maszk-tábla, 0D000h a főhős 24 képe, 0EC00h pálya).

## Sorrajzoló (`pbDrawRow` / `pbRowSeg` / `pbRFull`)

Egy karaktersor = 4 raszter-sor x 64 byte, a kamera X-től. Csempe-szegmensenként halad:
`n = min(8 - (x & 7), maradék)` byte.

- Teljes szegmens (8 byte): `pbRFull` – 4 x 8 `ldi`, a cél soronként +64.
- Részleges (az első és az utolsó): 4 `ldir` önmódosított hosszal (`pbRB0..3`).
- A 64 byte-os memóriasor végén a cél a következő memóriasor 0. oszlopára ugrik
  (`inc h` / `res 6,h`, hogy 8000h–BFFFh-n belül maradjon). Ez a lineáris címzés
  következménye (lásd `01_kepmemoria_crtc.md`).

Egy sor kb. 13 ezer T.

## Oszloprajzoló (`pbColPart` + `pbCU`)

Egy 1 byte széles oszlop karaktersoronként 4 byte, egymástól 64 byte-ra, **ugyanabban a
256 byte-os memóriasorban**. A `pbCU` ezt használja ki:

- A 4 raszter-sor alsó címbyte-ja előre ki van számolva: `C` = x, `B` = x|40h, `D` = x|80h,
  `E` = x|0C0h. `H` a memóriasor, karaktersoronként `inc h` / `res 6,h`.
- `IX` = csempe + oszlop + 128. A csempe 32 sora `IX-128 .. IX+120`, 8-as lépéssel, így
  egy csempe-szegmens (8 karaktersor) egyetlen IX-szel elérhető.
- A `pbCU` teljesen kigörgetett: karaktersoronként 23 byte kód
  (`ld a,(ix+d)` / `ld l,c` / `ld (hl),a` x 4, `inc h`, `res 6,h`).
- Részleges szegmensnél (a csempesor közepén kezdődik vagy végződik) a belépés
  `pbCU + r0*23`. A kilépési pontra (`pbCU + (r0+n)*23`) ideiglenesen egy `RET` (C9h)
  kerül, a végén az eredeti byte visszaíródik (`pbCUP`, `pbMul23`).
- **Pár-mód** (`pbCPair`): ha két új oszlop ugyanabba a csempébe esik, egy menetben megy le
  mindkettő (`IX+1`, a 4 L-érték +1). Így a csempekeresés és a belépés csak egyszer fut.

A forrás egy oszlopot is ~13 ezer T-nek számol.

## Teljes kép

`pbDrawAll`: `camY-2`-től 64 karaktersor `pbDrawRow`-val (a teljes gyűrű).

## Ötlet a csempék tárolásához

A sorrajzoló sorfolytonos csempét szeret (`ldi`), az oszloprajzoló a 8-as lépésű
`(ix+d)`-t. A sorfolytonos tárolás mindkettőnek jó, ezért nincs külön oszlopos másolat.
