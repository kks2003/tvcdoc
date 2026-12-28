# 5. Több sprite, költségkeret, megszakítás

Forrás: `src/alap/08_ellenfel_sprite.asm`, `09_megszakitas.asm`, `05_kepkocka.asm`.

## Ellenfelek (őrök) – ugyanaz a rajzoló, szigorúbb szabályok

Az ellenfelek is 8x32-es sprite-ok, ugyanazzal a `pbSprDraw`-val és csík-visszaállítással
(`pbGDraw`). A különbségek:

- **Nincs vágás**: az ellenfél csak akkor van kint, ha **teljesen** látszik (`pbVisXY`). Ha
  részben kilóg, letörlődik (a háttere a csempékből jön vissza). A főhős mindig látszik, ezért
  neki nem kell ez a szabály. `pbGNeedDraw` / `pbGWillDraw`: kell-e rajzolni vagy törölni.
- **Költségkeret**: a képkocka elején `pbCost` = 15 (ezer T: alap logika). Minden oszlop vagy
  sor +13, a főhős +10 vagy +22. Egy ellenfél rajzolása előtt `pbGCostAt` megnézi, belefér-e:
  padlón 9, mintás háttéren 21, csak törlés 5 ezer T. A határ (`pbBudEff`) 61, 25 kép/mp-nél
  +40. Ha nem fér bele, az ellenfél **a következő képkockában
  lép**. Így a képkocka nem fut túl, a játék legfeljebb kicsit lassabb lesz sok ellenfélnél.
- **Piszkos-jelölés görgetéskor**: az új oszlop vagy sor felülírhatja egy kint lévő ellenfél
  képpontjait (a csempéből rajzol, nem tud róla). `pbGMarkRow` / `pbGMarkCol` megjelöli az
  érintett ellenfeleket (7. bit), és még ugyanabban a képkockában újrarajzolódnak.
- **Aktív lista**: csak a játékos környékén lévők mozognak és rajzolódnak. A listát
  folyamatosan, képkockánként 5 ellenfelet megvizsgálva építi (`pbGuardsA`).
- **Képek**: a típusok képei az U2 RAM lapjain vannak (játék közben
  ott a képmemória van belapozva). Szükség esetén egy 6 lapos gyorstárba másolódnak az U1-be (`pbGImgSel`, ~6 ezer T másolás).

## Megszakítás (kurzor-IT)

`pbHookIT`: a 0038h-n lévő `JP` célját átírja a saját kezelőre (`pbIT`), ami a végén az
eredetire ugrik. A kezelő csak számlál (`pbFrm`), és elindítja a megszakításhoz kötött
dolgokat (hang, zene). Fájlbetöltés idejére `pbUnhookIT` visszaállítja.

A megszakítás helyét a kurzor adja, és a kezdőcímmel együtt mozog (`01_kepmemoria_crtc.md`).

## Képkocka-várakozás (`pbWaitA`)

- 50 kép/mp: a következő megszakításig vár.
- 25 kép/mp: amíg a számláló < 2 (két félkép). Közben méri a tétlen időt, ebből jön a
  terhelés-szint (a forrás egy tesztkijelzéséhez).
- **Túlfutás után** (a várakozás előtt már letelt az idő) a következő megszakításig vár.
  Nem indul azonnal, mert egy félkép közepén induló képkocka a sugárhoz képest rossz időben
  írna (szemét a kép szélén, „remegő” főhős).

## A képkocka sorrendje (`pbFrameA`)

1. mozgás (falnál bekanyarodás-segítéssel), kamera cél, CRTC, oszlopok / sprite / sorok a
   sugárverseny szerint (`02_gorgetes.md`);
2. bejárt cellák jelölése (térkép), ajtó-animáció;
3. lövés-villanás előkészítése a következő képkockára;
4. ellenfelek (a sugárverseny szempontjából itt már mindegy);
5. hang.
