# 2. Görgetés – kamera, új sorok és oszlopok, sugárverseny

Forrás: `src/alap/05_kepkocka.asm` (`pbFrameB`, a `pbFCam` címkétől) és
`src/alap/01_kamera_crtc.asm` (`pbCamTgt`, `pbSetCrtc`).

## Kamera

`pbCamTgt` a játékos helyéből számolja a kamera célját. Középen-módban a játékos mindig a
kép közepén van (`camX = PX - 28`, `camY = PY/4 - 26`), és a pályán kívül is lehet a kamera
(ott fal látszik). A másik mód a pálya szélén megállítja a kamerát. Egy képkocka alatt a
kamera legfeljebb 2 byte-ot, illetve 2 karaktersort mozdul. A játékos lépésköze 50 kép/mp-nél
1 byte vízszintesen és 4 sor függőlegesen, 25 kép/mp-nél 2 byte és 8 sor. A görgetés így
mindig egész byte, illetve egész karaktersor.

## Függőleges: rejtett sorok

A 64 memóriasorból 60 látszik. A kép fölötti 2 (`camY-2`, `camY-1`) és alatti 2
(`camY+60`, `camY+61`) karaktersor mindig készen van (a teljes gyűrű ki van rajzolva). Ha a
kamera 1-2 karaktersort mozdul, a CRTC-váltás után csak **rejtett** sort kell rajzolni. Ez
nem látszik, tehát nem kell versenyezni a sugárral: `pbFRows` → `pbDrawRow`.

## Vízszintes: nincs rejtett oszlop – sugárverseny

Vízszintesen az új oszlop (1 byte széles; a 2-2 rejtett sorral együtt 64 karaktersor) a
látható kép része. Minden sorát abban az időablakban kell megírni, amikor a sugár a **régi** képen már túlment
rajta, de az **új** képen még nem ért oda. Ha túl korán írja, a régi képen hibás oszlop
villan. Ha túl későn, az új képen egy sorra a régi tartalom marad.

A forrás megoldása (a `pbFCam` utáni komment):

- A megszakítás nem a kép végén jön, hanem korábban (50 kép/mp: a 47. sornál, 25 kép/mp: a 16.
  sornál), lásd `pbSetCrtc`.
- 25 kép/mp-nél a két oszlop rajzolása (~640 T / karaktersor) lassabban halad, mint a sugár
  (800 T / karaktersor). A régi képen így mindig a sugár mögött ír, az újon előtte.
- Sorrend: **az oszlopok a sprite aljáig → sprite → az oszlopok maradéka → rejtett sorok**.
  A sprite előtt a sugár a régi képen már a sprite alatt jár, ezért nem látszik félig
  megrajzolt sprite.
- Csak függőleges görgetésnél 25 kép/mp-nél a rejtett sorok jönnek előbb, hogy közben a
  sugár a régi képen a sprite alá érjen.
- Átlós mozgásnál mindkét irány ugyanabban a képkockában, egyetlen CRTC-váltással.

A kurzor (megszakítás) a kezdőcímmel együtt mozog. 25 kép/mp-nél a képkockán belül a
sprite utánra halasztódik, lásd `01_kepmemoria_crtc.md`.

## Teljes újrarajzolás

`pbRecamA` (`src/alap/10_ujrarajzolas.asm`): kamera a célra, CRTC, majd `pbDrawAll`. Ez
mind a 64 karaktersort kirajzolja (a 2-2 rejtettel együtt), utána jön a sprite. Pályakezdéskor,
halál után és a térkép után fut.

## Költség

A forrás egy oszlopot vagy sort ~13 ezer T-nek számol (`pbCost`), egy félkép ~62 ezer T.
Egyenesen 50 kép/mp-nél 1 oszlop vagy 1 sor, 25 kép/mp-nél 2 oszlop vagy 2 sor kell
képkockánként. Átlósan mindkét módban 1 oszlop + 1 sor (25 kép/mp-nél tengelyenként fél
lépéssel, így átlósan ugyanolyan gyors). Mellette fér még bele a sprite és az őrök. A `pbCost` / `pbBudEff` keret mondja meg, hány ellenfél rajzolható még
ugyanabban a képkockában (lásd `05_tobb_sprite_idozites.md`).
