# 6. Haladó: HUD-sáv a kép alján (59 soros gyűrű, CRTC-lánc)

Forrás: `src/hud/*.asm`. Ez a kiadott játék változata. A görgetés és a sprite ugyanaz,
mint az alapban. Ami más: a kép alján egy **álló** HUD-sáv van, és ehhez a CRTC-t egy
félképen belül többször átprogramozza. Ha nem kell álló sáv, ez a rész kihagyható.

## Memória

- A 64 memóriasorból a **61–63.** (0BD00h–0BFFFh) a HUD: 64 byte x 12 raszter-sor.
- A játéktér gyűrűje **59 memóriasor** (0–58., 8000h–0BAFFh). A címzés itt mod 59
  (`phSAh`, a `pbScrAddr` vége HUD-módban). A rajzolók gyűrűvég-vizsgálata (`phW02..phW11`
  önmódosított `cp 0C0h` / `cp 0BBh`) is ehhez igazodik.
- A **59–60.** memóriasor tükör: ami a 0. és 1. memóriasorba kerül, az ide is kimásolódik
  (`tukor-utomasolas`, `phColSeg`). Így egy CRTC-keret a gyűrű végén legfeljebb két
  memóriasorral túlfuthat, és ott is jó tartalmat mutat. Ha a kezdősor 0–5., az egész
  játéktér egy keretbe fér. Ha 58., az első keret 2 sorra nyúlik (`phBuild`, `PL_P1`).
  Vízszintes eltolásnál a képsor vége is átlóghat a következő memóriasorba.
- Látható játéktér: 55 karaktersor (HUD nélkül 60).

## Egy félkép = több CRTC-keret

A CRTC csak a keret elején veszi át a kezdőcímet (R12/R13). Ezért a félkép több rövid
„keretből” áll. Mindegyiket a kurzor-megszakítás indítja a keret 0. sorában, és a kezelő
beállítja a következőt (`src/hud/04_lanc_lepesek.asm`):

| Lépés | Mit csinál |
|---|---|
| **P1** | A játéktér első része a kamera kezdőcímétől a gyűrű végéig. R4 = a hossza - 1, R5 = 0, **R6 = R7 = 127** (a keret közben nincs kép-vége és nincs VSYNC). Beírja a következő keret kezdőcímét. |
| **P2** | A gyűrű elejétől folytatja (a 0. memóriasortól). Utána a HUD kezdőcíme jön (0F40h). |
| **H** | A HUD-keret: R4 = 22, R5 = 2, R6 = 3, R7 = 11. A VSYNC a 66. sorba esik, mint a teljes képnél. |
| **T** | Ütem: itt indul a játék képkockájának munkája (a régi megszakítás szerepe). |
| **V** | A teljes kép utolsó látszó sora (59.). |
| **F0** | Teljes kép kerete (R4 77, R5 2, R6 60, R7 66): indításkor és a HUD utáni első félképen. |

Hogy egy félképben mely lépések, hányadik sorban jönnek, az a kamerától függ. Ezt a
`phBuild` állítja össze egy **tervbe**: lépésenként a kurzor helye (a sor 63. karaktere),
a kezelő címe, és hány hang-IT jön a következő lépésig.

## Tervek kiadása

- Három tervpuffer van: a futó, a kiadott és egy szabad (`phPlans`).
- A játék képkockája a szabadba építi a következő félkép tervét (`pbSetCrtc` HUD-ban
  → `phBuild` → `phPublish`). A félkép végi megszakítás veszi át (`phLatch`).
- `PB_PUBWAIT`: ha a kiadás azután jön, hogy a félkép vége már átvette a régit, az új csak
  a következő félképen érvényes. Azonnali átvételnél a P1 keret már indulhatott, és a P1-IT
  elveszett volna (valódi gépen képugrást okozott).
- `phWdog`: ha ~3 félképig nincs ütem, a lánc újraindul (`phBoot`).

## Digi hang a lánc mellett

Lövéskor digi hang szól a TVC hanggenerátorának megszakításával (2441 Hz). A lánc
lépései között ezek is jönnek. A terv lépésenként tárolja, hány hang-IT esik a következő
lépésig (`phDigK`, `phSnd`), így a CRTC-lépés nem csúszik el. A `PB_SNDMARG` ehhez tart
~3% tartalékot, mert a valódi gép hangszámlálója lassabb lehet.

## Indítás GameLib nélkül

`src/hud/01_inditas.asm` (`pbMainI`): CRTC-regiszterek (`pbMiC`), 16 színű mód, lapozás
(90h), a képmemória törlése, saját megszakítás-vektor. Ezt csinálta korábban a GameLib.
