# 1. Képmemória és CRTC – miért elég a kezdőcímet állítani

## Beállítás

A játék 16 színű módban fut, 64 byte (128 képpont) széles, 60 karaktersor (240 raszter-sor)
magas képpel (lásd `src/hud/01_inditas.asm`, `pbMiC`):

| CRTC regiszter | Érték | Jelentés |
|---|---|---|
| R1 | 64 | látható karakter (byte) egy sorban |
| R2 | 75 | HSYNC helye |
| R6 | 60 | látható karaktersor |
| R7 | 66 | VSYNC helye |
| R9 | 3 (alap) | 4 raszter-sor / karaktersor |
| R12/R13 | kezdőcím | **ezzel görget** |
| R14/R15 | kurzor | **ide jön a megszakítás** |

Indexregiszter: 70h, adat: 71h (a forrásban `out (112),a` / `out (113),a`).
Lapozás: a 2-es portra 90h, így 8000h–BFFFh a képmemória, C000h-tól RAM (a tábláknak).
Mód: a 6-os portra `(0B13h) & 0C0h | 2`.

## Címzés

A CRTC memóriacíme (MA) 12 bites, karakter-egységben. A TVC így képezi belőle a byte-címet:

```
video = 8000h + (MA >> 6) * 256 + RA * 64 + (MA & 63)      ; RA = raszter a karaktersoron belül (0..3)
```

Egy memóriasor (256 byte) tehát egy karaktersor 4 raszter-sora: +0, +64, +128, +192.
Az MA 0FFFh után 0-ra fordul, így a 16 KB egy 64 memóriasoros gyűrű.

## A kulcs: minden világ-byte-nak rögzített helye van

A kezdőcím `S = (camY * 64 + camX) & 0FFFh`, ahol `camX` byte-ban, `camY` karaktersorban van.
Egy képpozíció (`sx` byte, `sy` karaktersor) MA-ja `S + sy*64 + sx`. Ha `wx = camX + sx`
és `wy = camY + sy`, akkor:

```
MA = wy*64 + wx                     (mod 4096)
video = 8000h + (((wl>>2) + (wx>>6)) & 63) * 256 + (wl & 3) * 64 + (wx & 63)
```

Ez a `pbScrAddr` (`src/alap/01_kamera_crtc.asm`). A lényeg: a cím **nem függ a kamerától**.
Ha a kamera elmozdul, a már kirajzolt világ-byte-ok a helyükön maradnak, a CRTC egyszerűen
máshonnan kezdi a kiolvasást. Képenként csak azt kell megrajzolni, ami eddig nem volt kint:

| Irány | Új rész (a kamera új értékével) |
|---|---|
| jobbra | oszlop `wx = camX + 63` |
| balra | oszlop `wx = camX` |
| le | karaktersor `wy = camY + 61` (rejtett sor, lásd 2.) |
| fel | karaktersor `wy = camY - 2` (rejtett sor) |

Vízszintesen ez „lineáris” görgetés. A 64 byte-os sor nincs körbezárva: ha a kezdőcím 1-gyel
nő, minden karaktersor eleje a következő sor végére csúszik. A bal szélen kilépő oszlop
memóriája egy sorral lejjebb a jobb szélen jelenik meg, és pont ide kerül az új oszlop.
Ezért a `pbScrAddr`-ben a `wx >> 6` hozzáadódik a sorhoz.

A pálya mérete nincs a képmemóriához kötve. A cím a 64 memóriasoros gyűrűben körbefordul,
egyszerre csak a látható és a rejtett rész (64 karaktersor) kell, hogy elférjen. A PRISON
BREED pályája 30 x 30 csempe = 240 byte x 960 raszter-sor.

## A megszakítás a kurzorból jön

A TVC megszakítását a CRTC kurzorjele adja (R14/R15). Ha a kezdőcím elmegy, a kurzort
**vele együtt kell tolni**, különben a kurzor kikerülhet a látható részből. Akkor nincs
megszakítás, és a `halt` örökre vár.

A `pbSetCrtc` a kurzort a kezdőcímhez képest +0BFFh-ra teszi (a 47. karaktersor vége,
50 kép/mp), 25 kép/mp-nél +043Fh-ra (16. sor). Így a képkocka munkája a kép vége előtt
indul, és több idő marad a következő kép elejéig. Ennek a sorrendre gyakorolt hatása a
`02_gorgetes.md`-ben van.

A kurzor-írás időzítése is számít. Ha felfelé vagy balra görgetve az új kurzor a régi képen
a sugár előtt lenne, ugyanabban a képben még egy megszakítást adna. Ezért 25 kép/mp-nél a
kurzor csak a sprite után kerül ki (`pbCurDefer`, `pbCurPend`).
