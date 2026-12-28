# PRISON BREED (TVC) – 8 irányú hardveres scroll és sprite-rutinok

Kivonat a PRISON BREED forrásából (Videoton TV Computer, 64k, 16 színű mód). A játék
felülnézetes, csempékből álló pályán 8 irányba görget. A görgetés a CRTC kezdőcímével
történik, ezért képenként csak az újonnan beúszó csíkot kell kirajzolni. A sprite-ok
villogás nélkül, a háttérrel egy menetben összemásolva kerülnek ki.

A csomag **olvasnivaló**: a rutinok eredeti formájukban, kommentekkel (a forrás kommentjei
ékezet nélküliek), és mellettük ez a néhány leírás. **Önmagában nem fordítható**: a játék
többi része (őrök logikája, hang, fájlkezelés, HUD-rajzok) nincs benne. Ha egy hivatkozott
rutin hiányzik, az a játék része, nem a motoré.

## Tartalom

| Fájl | Miről szól |
|---|---|
| `01_kepmemoria_crtc.md` | A trükk alapja: hogyan címzi a CRTC a 16 KB-ot, és miért elég a kezdőcímet állítani |
| `02_gorgetes.md` | Kamera, új sorok és oszlopok, rejtett sorok, sugárverseny (beam racing) |
| `03_csempek.md` | Pálya és csempe formátum, a sor- és az oszloprajzoló belseje |
| `04_sprite.md` | A 8x32-es sprite: gyors út, háttérrel összemásolt út, maszk-tábla, csíkok visszaállítása |
| `05_tobb_sprite_idozites.md` | Több sprite (ellenfelek), költségkeret, megszakítás, 50 / 25 kép/mp |
| `06_hud_osztott_kep.md` | Haladó: a kiadott játék alsó HUD-sávja (59 soros gyűrű, CRTC-lánc) |
| `07_otletek_autos_jatekhoz.md` | Mire figyelnék egy gyors, felülnézetes autós játéknál |
| `src/alap/*.asm` | A rutinok a HUD nélküli (teljes képernyős) építésből – **ezzel érdemes kezdeni** |
| `src/hud/*.asm` | A HUD-os változat saját részei (indítás, CRTC-lánc, 59 soros gyűrű) |

Minden `.asm` blokk előtt ott van, hogy a `PrisonBreak3.c` hányadik soraiból jött (v106).
A forrásban `#ifdef PB_HUD` választja a két változatot; a kivonatban ezek már ki vannak
értékelve, így mindkét mappa egyetlen változatot mutat. Az alap-kódban maradt `phV..` és
`phSA` címkék a HUD-mód önmódosítási pontjai (a `phToggle` írja át őket). Az alap
építésben nincs szerepük.

## Olvasási sorrend

1. `01_kepmemoria_crtc.md`, közben `src/alap/01_kamera_crtc.asm` (`pbScrAddr`, `pbSetCrtc`)
2. `02_gorgetes.md` + `src/alap/05_kepkocka.asm` (a `pbFCam` utáni rész: mit és milyen sorrendben rajzol)
3. `03_csempek.md` + `src/alap/03_sor_rajzolas.asm`, `04_oszlop_rajzolas.asm`
4. `04_sprite.md` + `src/alap/06_sprite_rajzolas.asm`, `07_hatter_frissites.asm`
5. a többi igény szerint

## Fogalmak

- **byte-oszlop**: 16 színű módban 1 byte = 2 képpont; a vízszintes koordináták byte-ban vannak.
- **raszter-sor**: egy képsor (64 byte).
- **karaktersor**: a CRTC egy sora = 4 raszter-sor (R9 = 3).
- **memóriasor**: 256 byte = egy karaktersor 4 raszter-sora egymás után (64 byte-onként).
  A 16 KB képmemória 64 memóriasor.
- **világ-koordináta**: a pályán mért hely. X byte-ban (`wx`), Y raszter-sorban (`wl`)
  vagy karaktersorban (`wy`).
- **csempe**: 8 byte x 32 raszter-sor (16 x 32 képpont), 256 byte.
- **T**: Z80 órajel-ciklus. A TVC 3,125 MHz-en jár, egy félkép (1/50 s) ~62 500 T, egy
  raszter-sor 200 T, egy karaktersor 800 T.

A költség-számok (ezer T-ben) a forrás kommentjeiből valók. Emulátorban (és részben valódi
gépen) mérték őket, a pontos érték a pályától és a helyzettől függ.
