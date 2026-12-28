# Külső forráskód-gyűjtemények

TVC-s forráskódok, amelyek külön, élő repóban vannak. Ezeket nem másoljuk be ide,
hogy ne avuljanak el; a linkre kattintva mindig a legfrissebb változat érhető el.
Az itt lévő források leírása: [README.md](README.md).

## Fast&Force – Szalontai Béla

- **Repó:** <https://github.com/belaszalontai/fast-and-force>
- **Licenc:** The Unlicense (a kód közkincs; a zenék és a más által készített grafikák joga a szerzőiké)
- **Tartalom:** játékok, demók és zenelejátszók forrása három gépre: `TVC/`, `HT1080Z/`, `PRIMO/`,
  évek szerint. A legtöbbhöz kész, betölthető fájl is van.
- **A leírás állapota:** a repó 2026. december 27-i változata (`8844c9b`). A programokat nem
  fordítottuk és nem futtattuk; a méret- és sebességadatok a szerzőtől származnak.

### Melyiket nézd meg?

| Téma | Projekt |
|---|---|
| Raycast 3D labirintus | `TVC/2026/plasmoid3d` (`plasm2`, `plasm3`) |
| Soronkénti képtrükk (linebank), zoom | `TVC/2026/zoomscroll` |
| Plazma, rotozoom, alagút | `TVC/2026/arok-demo-2026`; plazma TRSE-ben: `TVC/2024/trse-jarreplasma` |
| Osztott kép két CRTC-kerettel | `TVC/2026/buek-demo` |
| Gyors vonalhúzás | `TVC/2025/toad2025` (`LINE_DRAW_V1`, `FAST_LINE_DRAW_STEP`) |
| Program betöltése programból, több részes lemezes játék | `TVC/2026/plasmoid3d`, `TVC/2026/idokastely` |
| TVC256k++ kártya felismerése, hardveres vSID | `TVC/2026/idokastely` (`CARD_DETECT`) |
| SAA1099 hangchip (Multichip Soundcard) | `TVC/2026/stmf-player` |
| Fordítás parancssorból, lemezkép készítése | `toolchain/build.py` a `plasmoid3d` és az `idokastely` mappában |
| Mit lehet kihozni a BASIC-ből | `TVC/2025/xbasic-basicinvaders`, `TVC/2025/xbasic-dimensionloop` |
| Zene saját programba | `TVC/2024/sid-player`, `TVC/2023/3ch_player`, `TVC/2024/3ch-for-basic` |

### TVC – zenelejátszók

| Projekt | Mi ez, mit lehet benne találni |
|---|---|
| `2023/3ch_player` | Megszakításból futó háromcsatornás lejátszó, ~13 950 Hz, a processzor ~82%-át viszi. Az orgona motorja; főcímzenéhez való. |
| `2023/orgona3` | Billentyűzetről játszható orgona, PDF leírással és kész `.cas` fájllal. |
| `2024/sid-player` | Négy lejátszó egymás mellett: `3ch-crtc`, `3ch_adsr`, `3ch_wavetable`, `2ch-fx-crtc`. Az utolsó a legtakarékosabb (~29%), játék alá való, effektekkel. |
| `2024/3ch-for-basic` | **BASIC program mellett szóló** zene megszakításból, `$6B00` címre fordítva. A neve ellenére ez a változat két csatornát kever. |
| `2024/jukebox` | Tíz ZX7-tel tömörített dal, billentyűzetről vezérelve, lecsengéses (ADSR) lejátszóval. |
| `2024/1tracker-player` | Az 1tracker „Squat” motorjának négycsatornás zenéi, 1 bit helyett 4 biten keverve. Az `olvassel.txt` hét lépésben leírja a saját zene beillesztését. |
| `2026/stmf-player` | SAA1099-es, hatcsatornás zenék lejátszója a Multichip Soundcardhoz. A kártyának az 1-es bővítőhelyen kell lennie, mert a program nem keresi meg. Van egy kisebb tudású SAM Coupé változat is. |

### TVC – demók

| Projekt | Mi ez, mit lehet benne találni |
|---|---|
| `2024/trse-jarreplasma` | Plazma-effekt zenével, TRSE-ben. Jó példa Pascal és assembly keverésére. |
| `2025/lovebyte` | ROBODATE 2025: 1 KB-os intro (pontosan 1024 byte), ZX7-es képpel. Méretre írt kód. |
| `2025/toad2025` | „Lines and More” a 40 éves TVC-re: vonalak, kaleidoszkóp, plazma, zaj, három zene. |
| `2026/arok-demo-2026` | 15 jelenetes zenés demó: plazma, rotozoom, alagút, vízszintes CRTC-hullám. A jelenetváltót (`SCENE_DISPATCH`) érdemes megnézni; a zenét SAA1099 lejátszó adja. |
| `2026/buek-demo` | Újévi demó: a képet két CRTC-keretre osztja (32 + 168 sor), és az egyik részt görgeti, közben zene szól. |
| `2026/zoomscroll` | Függőleges zoom és hullámzás soronkénti pontossággal, 50 kép/mp-cel, **sima 64K gépen**. A README részletesen elmagyarázza a linebank technikát (minden képsorhoz külön kezdőcím). |

### TVC – játékok

| Projekt | Mi ez, mit lehet benne találni |
|---|---|
| `2025/xbasic-basicinvaders` | Űrinváziós játék **tisztán BASIC-ben**, gépi kód nélkül, hardveres görgetéssel és kétcsatornás zenével. Az `.xbas` a kommentezett forrás, a `.bas` a belőle készült BASIC program. |
| `2025/xbasic-dimensionloop` | Második BASIC játék ugyanezzel a módszerrel, vízszintes görgetéssel. |
| `2026/plasmoid-arcade` | PLASMOID: űrcsata egyetlen forrásfájlban, a `plasmoid3d` elődje. Célkereszt, lövedékek, plazma háttér, digitális beszéd. |
| `2026/plasmoid3d` | A teljes játék lemezen: betöltő, három játékrész, zenegép, finálé. A `plasm2` raycast labirintus ellenfelekkel, térképpel és lifttel, a `plasm3` autós menekülés 3D-ben. Közös, helyben maradó kód a betöltőben; fordítóprogram és kész `.DSK` mellékelve. |
| `2026/idokastely` | Szöveges-grafikus kalandjáték 16 jelenettel és 13 SID zenével. Minden képet és zenét menet közben tölt be. TVC256k++ kártyával a hardveres vSID szól, nélküle szoftveres. |

### HT-1080Z és PRIMO

Nem TVC-s programok, de szintén Z80-asok, ezért ötletnek hasznosak.

| Projekt | Mi ez |
|---|---|
| `HT1080Z/2024/ht-1080zaj-demo`, `plasma-demo` | demók PT3 zenével |
| `HT1080Z/2024/jukebox`, `pt3-player` | zenegép (49, illetve 31 dalos változat) és PT2/PT3 lejátszó |
| `HT1080Z/2024/sid-player-hw`, `sid-player-sw` | SID zene AY hangchipen, illetve háromcsatornás szoftveres lejátszóval |
| `HT1080Z/2026/commando` | a C64-es Commando átirata |
| `HT1080Z/2026/xmas-demo` | havazós karácsonyi demó |
| `PRIMO/primo-demo` | PRIMO 40: jubileumi demó, dupla képpufferrel és szoftveres sprite-okkal |
| `PRIMO/sid-player`, `primo-music`, `1tracker-player` | zenelejátszók 1 bites hangra |

### Mivel fordíthatók?

- `.dt80asm`, `.tvcasm`: TVC Developer Tool.
- `plasmoid3d`, `idokastely`: `toolchain\build.cmd` (Windows, Python 3.13, a mellékelt sjasmplus).
- `.xbas`: X-BASIC fordító; `trse-jarreplasma`: TRSE.
- Az `idokastely` képei és zenéi csak kész, átalakított formában vannak meg, az őket készítő program nincs a repóban.

### Kapcsolat az itteni mappákkal

- [`orgona3_forrás/`](orgona3_forrás/): ugyanaz a program, mint a `TVC/2023/orgona3`.
- [`3 csatornás asm lejátszó/`](<3 csatornás asm lejátszó/>): a `TVC/2024/sid-player` lejátszói. A `3ch-crtc` és a
  `2ch-fx-crtc` azonos, a másik kettő a mellékelt zenében és néhány konstansban tér el. A részletes PDF leírás és a
  SID-átalakító csak itt, a tvcdocban van meg.
