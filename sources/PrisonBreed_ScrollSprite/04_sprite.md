# 4. Sprite – kirajzolás a háttérrel összemásolva, villogás nélkül

Forrás: `src/alap/06_sprite_rajzolas.asm` (`pbSprDraw`, `pbBoxBlack`, maszk-tábla) és
`src/alap/07_hatter_frissites.asm` (`pbSprUpd`, `pbStrips`, `pbRestore`...).

## Formátum

- A sprite 8 byte x 32 sor (16 x 32 képpont), 256 byte, **lapra igazítva**. A forrásban így
  elég `inc l` a következő byte-hoz.
- A 0 színű képpont átlátszó.
- 16 színű módban egy byte két képpont: a páros bitek az egyik, a páratlanok a másik
  képponté.
- A főhős 24 képe (8 irány x 3 fázis) a 0D000h-n, `pbSrc` a kirajzolandó kép.
- A sprite X-e byte-ban (2 képpontos lépés), Y-a raszter-sorban.

## Nincs „törlés + rajzolás”, nincs háttérmentés

A sprite egyetlen menetben kerül ki a háttérrel összemásolva. Soha nem látszik törölt
állapot, ezért nem villog. A régi helyből kilógó részt utána **a csempékből** rajzolja
vissza (nincs háttér-puffer).

`pbSprUpd` (csak ha lépett, vagy más kép kell):
1. `pbStrips`: a régi 8x32-es téglalapnak az új téglalapon kívüli része. Vízszintes
   lépésnél egy függőleges csík (a régi bal vagy jobb széle), függőlegesnél egy vízszintes
   csík (a régi teteje vagy alja). Ezek háttere a csempékből jön: `pbRestClip` (a képre vágva)
   → `pbRestore`.
2. `pbSprDraw` az új helyre.

`pbRestore` a csík alakja szerint választ:
- karaktersorra igazított keskeny csík: oszloponként `pbColPart` (az oszloprajzoló);
- egyéb keskeny csík: `pbRCol`;
- 8 byte széles: `pbRst8`. Ez `pbBgStart` / `pbBgNext`-tel soronként állítja össze a 8 byte
  hátteret két csempéből.

## `pbSprDraw` – két út

**Gyors út** (`pbBoxBlack` → Z): ha a sprite alatt minden csempe padló (a padló csupa 0,
`pbFloorBlkV`), és nem lóg át a 64 byte-os memóriasor végén (`x & 63 <= 56`), akkor a kép
byte-jai egyszerűen kimásolódnak: 8 x `pbRFull`, ~5 ezer T. Ilyenkor a 0 képpont is fekete,
tehát nincs mit kimaszkolni.

**Összemásolt út** (`pbSprComp`): soronként

```
ki = (háttér AND maszk[sprite-byte]) OR sprite-byte
```

- **Maszk-tábla** (`pbMaskT`, 0CF00h, 256 byte, lapra igazítva): `maszk[s]` = 0FFh, ha `s`
  mindkét képpontja 0; 0AAh / 55h, ha csak az egyik; 0, ha egyik sem. A generálás a
  `06_sprite_rajzolas.asm` végén van (8 sor). A belső ciklus: `ld c,a` / `ld a,(bc)`
  (B = 0CFh), `and (ix+d)`, `or c`.
- A háttér **közvetlenül a csempéből** jön, nem a képernyőről: `IX` = az első csempe sora,
  `IY` = a következő csempe sora. A sprite 8 byte-ja általában két csempére esik.
- **8 kigörgetett sor-változat** (`pbSV0..pbSV7`), a `x & 7` szerint (hol kezdődik a sprite
  a csempén belül). A `pbSVk` az első `8-k` byte-ot `IX`-ből, a többit `IY`-ből maszkolja.
  Ugyanitt kezeli a memóriasor végén az átfordulást (`e & 3Fh == 0` → következő memóriasor).
  A változat címe önmódosítva kerül a `pbSVJ call`-ba.
- Függőlegesen a sprite legfeljebb két csempesorra esik: két blokk (`pbSVBlk`), mindegyik egy
  csempesoron belül.
- Byte-onként ~56 T, egy teljes sprite ~19 ezer T (a forrás költségszáma).
- Megszakítás-biztos: nincs DI, a veremhez nem nyúl (a hang-IT közben is futhat).

## Ha mintás a padló

Mintás padlón (nem csupa 0) mindig az összemásolt út fut. A forrásban van egy maszk nélküli
mód is (`qpbNoMask`, régi tesztkapcsoló): sima másolás, a 0 képpontok feketék maradnak.

## Effektek ugyanazzal a rutinnal

A lövés és a sérülés villanása nem külön rajzoló. A `pbLitStart` / `pbHurtStart` a mostani
képből egy színcserélt másolatot készít egy szabad lapra (byte → byte tábla), és a
`pbSrc` arra mutat (`pbSelSrc`). A rajzoló ugyanaz marad.
