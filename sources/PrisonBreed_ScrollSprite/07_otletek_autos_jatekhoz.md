# 7. Ötletek egy gyors, felülnézetes autós játékhoz

Ezek nem kipróbált megoldások, hanem a PRISON BREED motorjából levont szempontok.

## A sebességet az oszlop ára szabja meg

- Egy új oszlop ~13 ezer T, egy félkép ~62 ezer T. A PRISON BREED legfeljebb 1 byte-ot
  (2 képpontot) görget vízszintesen félképenként, 25 kép/mp-nél 2 byte-ot képkockánként. Ez
  mindkét módban ~100 képpont/mp. Függőlegesen 4 sor félképenként, ~200 sor/mp.
- Az oszlop ára a magassággal arányos (64 karaktersor x 4 byte). Alacsonyabb játéktér
  (kevesebb látható sor, pl. HUD-dal) olcsóbb oszlopot ad. A sor ára a szélességtől függ, az
  viszont itt mindig 64 byte, mert a címzés R1 = 64-re épül.
- Gyorsabb autónál érdemes lehet, hogy a kamera ne kövesse szorosan az autót. A kamera
  sebessége legyen korlátos, az autó a képen belül előre-hátra mozoghat, és a kamera
  utoléri, amikor lassít.
- A függőleges görgetés 4 soros (karaktersoros) lépésű. Finomabb lépéshez CRTC-trükk kellene,
  ez a motorban nincs.

## Autók mint sprite-ok

- A rajzoló byte-onként ~56 T (háttérrel összemásolva). Egy 8 byte x 24 soros autó ~11 ezer T.
  Néhány autó + görgetés már 25 kép/mp-et kíván, és kell a költségkeret (mint az őröknél:
  ami nem fér bele, a következő képkockára marad).
- A forgás előre megrajzolt képekkel megy (8 vagy 16 irány), ugyanúgy, mint a főhős 8 iránya.
  A 2 képpontos X-lépés miatt nincs szükség eltolt változatokra.
- **Átfedés**: a PRISON BREED sprite-jai csak a csempe-háttérrel keverednek, egymással nem.
  Az őrök ezért nem léphetnek a játékos dobozába (foglaltsági bitkép, `pbGCellFree`). Ha két
  autó egymásra kerülhet, külön meg kell oldani: például az átfedő párt együtt kell
  rajzolni, vagy rajzolási sorrend + az átfedő rész újrarajzolása.
- A háttér a csempékből jön vissza. Ami nem a pályatérkép része (fékcsík, olajfolt), az
  csak akkor marad meg, ha beírod a térképbe (új csempekód), vagy külön kezeled.

## Pálya

- A 64 x 64-es csempe-tömb és a csempekód → típus tábla (`pbKind`: padló, fal, felvehető...)
  egy autós pályán is jól használható: út, fű, homok, víz, fal, kanyarjelző.
- A csempe 16 x 32 képpont. Autós pályához kisebb csempe is jó lehet. A rajzolók a 8 byte-os
  csempeszélességre és a 32 soros magasságra vannak hangolva (`& 7`, `>> 5`, a 8-as lépésű
  IX). Másik mérethez ezeket kell átírni.

## Osztott képernyő (két játékos)

A 6. fejezet CRTC-lánca félképenként több keretet és több kezdőcímet ad. Elvben két
független nézet is megoldható így: például felső és alsó fél, mindkettő saját gyűrűvel a
16 KB felén. A PRISON BREED ezt nem használja, kipróbálva nincs. A sor- és oszlopköltség
nézetenként külön számít.
