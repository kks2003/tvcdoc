# TVC forráskódok – miben mit lehet találni

Ez a mappa TVC-s játékok, demók, zenelejátszók és minta-programok forrását tartalmazza.
Az első rész témák szerint mutatja, hol érdemes keresni, a második mappánként írja le a
tartalmat. A külön repóban élő gyűjtemények leírása: [Kulso_forrasok.md](Kulso_forrasok.md).

A leírás a fájlok átnézésével készült (2026. december), a programokat ehhez nem fordítottuk
újra. A nagybetűs vagy `kód` betűs nevek a forrásban kereshető címkék, eljárások.

## Gyors választó

| Ha ezt szeretnéd | Itt kezdd |
|---|---|
| első assembly program, alaprutinok | [TVCAsmStarterKit](#tvcasmstarterkit) |
| első TRSE (Pascal) program | [OsztottKep](#osztottkep), [AIpics](#aipics), majd [Jimmy](#jimmy-source) |
| kész sprite-motor assemblyben | [Game alap v1](#game-alap-v1) |
| teljes, jól tagolt játék assemblyben | [Fuss!](#fuss-source-2020-jan-29), [Puckman és IK+](#doberdo_brothers_devtool220) |
| játék C nyelven | [Ecliptic](#ecliptic) |
| zene a játék alá | [3 csatornás asm lejátszó](#3-csatornás-asm-lejátszó), [DTMusicPlayer2](#doberdo_brothers_devtool220) |

## Téma szerinti kereső

### Kép és mozgás

| Téma | Hol található |
|---|---|
| Sprite kirakás, háttérmentés | `TVCAsmStarterKit` (`PUT_SPRITE`, `SAVE_SPRITE_BACKGROUND`, `DRAW_SPRITE`); `Game alap v1` (vágással, tükrözéssel) |
| Csak a megváltozott téglalapok másolása (dirty rectangle) | `Game alap v1` (`GenerateRenderRects`, `CheckRectIntersect`, `MergeRects`, `CopySpritesToScreen`); ugyanez az IK+-ban és a Puckmanben |
| Sprite villogás nélkül, a háttérrel összemásolva | `PrisonBreed_ScrollSprite/04_sprite.md` |
| Dupla képpuffer 16 KB videomemóriában | `TVC-DoubleBuffer` |
| Vízszintes hardveres görgetés | `Fuss!` (`SCROLL`, `SET_CRTC_SCROLL`); `Ecliptic` (`ScGameLibTVC.alnk`, `SCROLL_ENGINE`) |
| Függőleges hardveres görgetés | `TVCAsmStarterKit` (`SCROLL_UP`, `SCROLL_DOWN`, `SET_CRTC_SCREEN_START`); `GameEngineDemo` (`HardwareScroll`) |
| Görgetés 8 irányba | `PrisonBreed_ScrollSprite` |
| Osztott kép (két grafikus mód, álló HUD) | `OsztottKep` (a legegyszerűbb); `Ecliptic` (`ScOpenSplitScreen`); `PrisonBreed_ScrollSprite/06_hud_osztott_kep.md` |
| Csempés pálya | `Jimmy-source`, `Axis-source-TVC`, `Fuss!`, `SOTET_KASTELY_2_FORRAS`, `PrisonBreed_ScrollSprite/03_csempek.md` |
| Pszeudo-3D út | `Hypercars` |
| Vonalas 3D test forgatása, gyors vonalhúzó | `tvcsmall` (`calc`, `draw`) |
| Részecske-effekt | `Doberdo_Brothers_DevTool220/Puckman` („A Particle System”) |
| Mind a 256 képsor megjelenítése | `TVCAsmStarterKit` (`SET_CRTC_256_LINES`) |

### Hang és zene

| Téma | Hol található |
|---|---|
| Egyszerű egycsatornás zene, két váltogatott szólammal | `TVCAsmStarterKit`, `Fuss!` (`PLAY_MUSIC`) |
| Három szólam és zajos dobok, a mintaóra osztja a képet is | `HaromSzolamHang` |
| Trackeres lejátszó megszakításból (track, pattern, burkológörbe) | `Doberdo_Brothers_DevTool220/DTMusicPlayer2` |
| Valódi 2 csatornás hang | `two_channel_release` (leköti a gépet), `two_channel_irq_release` (megszakításból) |
| Valódi 3 csatornás hang | `3 csatornás asm lejátszó`, `orgona3_forrás`; TRSE-ben a `santa/music.tru` |
| 1 bites, 3 szólamú zene (ZX Spectrum port) | `tritonefx_release` |
| SID zene | `SIDBasicTVC_Source`, `TVC_PIC_SID` (szoftveres SID); `3 csatornás asm lejátszó/SIDDumpTVC` (átalakítás saját formátumra) |
| Digitalizált hang | `TVC-digi-hang`; TRSE-ben a Game Engine `PlayDigiSound` eljárása |
| SN hangkártya kezelése | `Ecliptic/DbGameLibTVC.alnk` (`SNDCARD_TYPE`, `SET_PITCH_SN`, `SET_VOLUME_SN`) |
| Hangeffekt zene közben | `3 csatornás asm lejátszó/2ch-fx-crtc.dt80asm`; IK+ (`SoundEffect_IT`) |

### Rendszer és játéklogika

| Téma | Hol található |
|---|---|
| Saját megszakításkezelő | `TVCAsmStarterKit` (`SELF_INTERRUPT`, `SET_SELF_INTERRUPT`); `Hypercars` (`IT_CODE`) |
| Nagy frekvenciás hang-megszakítás és képszinkron együtt | `two_channel_irq_release` (a PDF le is vezeti) |
| Memórialapozás, teljes 64K használata | `TVCAsmStarterKit` (`SET_64K_RAM`); `Axis-source-TVC/Axis-info.txt` (mit hova lehet eldugni) |
| ZX7 kitömörítés | `ZX7_DECOMPRESS` a `TVCAsmStarterKit`, a `Fuss!` és az `orgona3_forrás` programjában |
| Billentyűzet és botkormány | `TVCAsmStarterKit`, `Game alap v1` |
| Fájlkezelés | `SpaceWar/TVC.tru` (`CreateFile`, `OpenFile`, `BlockRead`…); `SIDBasicTVC_Source` (`tapeload`, `diskload`) |
| Ellenfelek viselkedése | Puckman (`SetGhostAiMode`, `GetDirectionToTarget`); IK+ (`ProcessAI`, `CheckAttackTable`); Axis (`AlienRandomTurn`, `AlienAttack`) |
| Dicsőséglista névbeírással | IK+ (`EditName`, `DrawHighScoreTable`), Puckman, Ecliptic |
| Véletlenszám | IK+ és Puckman (`Randomize`, `Rnd8`) |

## Ajánlott minta feladatonként

Egy-egy javasolt kiindulópont, azzal együtt, amire átvételkor figyelni kell. Ha ez nem illik a feladathoz,
a fenti kereső ad további mintákat.

| Feladat | Ebből indulj ki | Feltételek, amiket ellenőrizz |
|---|---|---|
| Önindító program váza | `TVCAsmStarterKit/TVC-asm-rutinok.tvcasm` eleje | `ORG 6639`, 20 byte-os BASIC fejléc, a kód a 6659-es (`$1A03`) címen kezdődik |
| Egyszerű képdarab kirakása | ugyanott `PUT_SPRITE` | HL = adat, DE = képcím, BC = szélesség byte-ban, A = magasság. Nincs maszk, és nem kezeli a képmemória végén az átfordulást |
| Maszkolt sprite háttérmentéssel | ugyanott `DRAW_SPRITE` | rögzített méretre írva: a sorokban annyi `LDI` van, ahány byte széles a sprite; más mérethez át kell írni |
| Sok sprite villogás nélkül | `Game alap v1/Game Alap.dt80asm` (`Render`) | 16 színű mód; 64K kell: a `$C000`-tól lévő 16 KB a háttérpuffer, oda más nem kerülhet |
| Függőleges görgetés | `TVCAsmStarterKit` (`SCROLL_UP`, `SET_CRTC_SCREEN_START`) | lépés: 4 képsor; a sprite-címeket és a kurzor-megszakítás helyét is léptetni kell; képcím után `RES 6,H` |
| Vízszintes görgetés | `Fuss!-source-2020-jan-29/Fuss.tvcasm` (`SCROLL`) | lépés: 1 byte (16 színű módban 2 képpont); minden lépésnél új oszlopot kell rajzolni; a sorvégi átlógást kezelni kell |
| Görgetés 8 irányba | `PrisonBreed_ScrollSprite` (`src/alap/`) | 16 színű mód; önálló programként nem fordul, a rutinok közti sorrend és időzítés is lényeges |
| Osztott kép | TRSE: `OsztottKep/osztottkep.ras` | a kurzor-megszakítás ne kerüljön a kép látható részén kívülre, mert akkor a várakozás nem ér véget |
| Palettacsere soronként (4 színű mód) | `PalettaMegszakitasban/1_ket_szin.asm`, 3 színhez `2_harom_szin_outi.asm` | hang-megszakítás tiltva; a `HALT` képenként többször ébred; hosszú `DI` elcsúsztatja a sávokat |
| Dupla képpuffer 64K+ nélkül | `TVC-DoubleBuffer/dbuffer.tvcasm` | csak 128 képsor magas képpel; bármelyik grafikus módban |
| Zene játék közben, effektekkel | `3 csatornás asm lejátszó/2ch-fx-crtc.dt80asm` | legfeljebb 29% gépidő; foglalt: AF', BC', DE', HL'; a zenét a főciklus lépteti (`MUSIC_PROCESSOR`) |
| Zene menühöz, főcímhez osztott képpel | `HaromSzolamHang/harom_szolam.asm` | kb. 69% gépidő; foglalt: IY; 8 KB hullámtábla; a `HALT` nem képszinkron; 280 órajelnél hosszabb `DI` elcsúsztatja a képet |
| Zene főcímhez | `3 csatornás asm lejátszó/3ch_adsr.dt80asm` | ~77% gépidő; foglalt: IX, IY, AF', BC', DE', HL'; a frekvenciatábla 256-tal osztható címen legyen |
| Digitális hang, közben áll a program | `TVC-digi-hang/DigiHang.dt80asm` | a sebesség várakozó ciklustól függ (`DIGI_DELAY`) |
| Digitális hang játék közben | TRSE: `../TRSE/GE.tru` (`DigiSoundOn`, `PlayDigiSound`) | 4 kHz-en a unit szerint a gépidő 12,6–20%-a; letiltja a raszter-megszakítást, várakozni a `WaitForDigiSoundSync`-kel kell |
| Kitömörítés | `TVCAsmStarterKit` (`ZX7_DECOMPRESS`) | HL = tömörített adat, DE = cél; ZX7-hez való, ZX0-hoz nem |
| Saját megszakításkezelő | `TVCAsmStarterKit` (`SELF_INTERRUPT`, `SET_SELF_INTERRUPT`) | a ROM kezelője helyett fut: a billentyűzetet beolvassa, de a rendszeridőt és a keretet nem frissíti; a lapozáshoz nem nyúl, ezért a rutin maradjon mindig belapozott memóriában |
| Teljes TRSE játék | `Jimmy-source/Jimmy.ras`, nagyobb: `Axis-source-TVC/Axis.ras` | a Jimmy mellett nincs GE unit; az általa hívott eljárások megvannak a `../TRSE/GE.tru`-ban, de a fordítást nem próbáltuk |

**A három csatornás zenelejátszók mellett tilos** a megszakítás tartós letiltása, a veremmutatóval végzett gyors másolás
és a `RST $38`; ROM-rutin csak nagyon óvatosan hívható. A hang és a grafikus mód közös porton (`$06`) van, ezért a lejátszóban a
módnak megfelelő értéket kell beállítani: 2 színhez `or 0`, 4 színhez `or 1`, 16 színhez `or 2`.

## Fejlesztőeszközök kiterjesztés szerint

| Kiterjesztés | Eszköz |
|---|---|
| `.dt80asm`, `.dt80inc` | TVC Developer Tool (assembly); a `.dt80work` a hozzá tartozó grafikai munkaasztal |
| `.tvcasm` | TVC Studio (assembly) |
| `.ras`, `.tru` | TRSE – Turbo Rascal: program, illetve unit |
| `.src`, `.asm` | sjasm és rokonai |
| `.c`, `.alnk` | C forrás és a hozzá szerkeszthető assembly könyvtár |

---

## Assembly alapok

### TVCAsmStarterKit

Bertók Zsolt (BerySoft), 2020 – TVC Studio. **Kezdőknek ez a legjobb belépő.**

- `TVC-asm-rutinok.tvcasm`: futó mintaprogram és rutingyűjtemény. Tömörített háttérkép,
  sprite mozgatás, függőleges görgetés, zene, saját megszakítás, téglalap- és vonalrajzolás,
  szám szöveggé alakítása (`NUM_TO_STR`).
- `Leiras.txt`: a csomag és az eszközök használata; három kép mutatja a TVC Studio beállításait.
- Eszközök: `zx7.exe` (tömörítő), `BmpToTVCSprite.exe` (BMP → TVC kép vagy sprite, maszkkal is).

### Game alap v1

Doberdo Brothers – TVC Developer Tool. Kis demó két robottal és egy emberrel, valójában
**újrahasznosítható játékmotor**.

- `Game Alap.dt80asm`: videó- és megszakítás-kezelés, sprite-ok vágása, tükrözése,
  háttérmentése, dirty rectangle kirajzolás, szöveg és szám kiírása. Részletesen kommentezett.
- Az IK+ és a Puckman ugyanezt az elvet használja nagyban.

### TVC-DoubleBuffer

Bertók Zsolt, 2020 – TVC Studio. Két 128 soros virtuális képernyő a 16 KB-os videomemóriában.
Az egyik látszik, közben a másik rajzolható. Lényeges rutinok: `SET_SCREEN_1`, `SET_SCREEN_2`,
`SET_128_LINES`. A leírás kitér arra is, miért kell a kurzor-megszakítást együtt mozgatni a képpel.

### PrisonBreed_ScrollSprite

Kivonat a PRISON BREED játékból: 8 irányú hardveres görgetés, csempék, 8×32-es sprite-ok,
költségkeret, álló HUD-sáv. Hét magyar nyelvű leírás és a hozzájuk tartozó rutinok.
**Olvasnivaló, önmagában nem fordítható.** Tartalom és olvasási sorrend:
[PrisonBreed_ScrollSprite/README.md](PrisonBreed_ScrollSprite/README.md).

### tvcsmall

EP128-ról átírt 3D demó, 2021 – sjasm. Forgó vonalas test, saját gyors vonalhúzóval, gyors
képtörléssel (a veremmutatóval ír) és szorzótáblával.

- `tvcsmall1.asm`: a program. Önmódosító kód, rövid címkékkel, kevés megjegyzéssel; a szerző
  maga is figyelmeztet erre. A fájl sorvégei régi (CR) típusúak, egyes szerkesztők egyetlen
  sornak látják.
- `tvcconst.asm`: jól átvehető makrók (`SYSCALL`, `SET_BORDER`, `SET_PALETTE`) és lapozási konstansok.

---

### PalettaMegszakitasban

Három rövid példa (sjasmplus, `python3 build.py`, kész `.CAS`-szal): palettacsere láncolt kurzor-megszakításból,
4 színű módban. Leírás: [../TVC_palettacsere_megszakitasban.md](../TVC_palettacsere_megszakitasban.md).
Emulátorban kipróbálva, valódi gépen még nem.

## Játékok assemblyben

### Fuss!-source-2020-jan-29

Bertók Zsolt, 2020 – TVC Studio. Oldalra görgetett, ugrálós játék.

- `Fuss.tvcasm`: byte-onkénti hardveres görgetés, a beúszó csempeoszlop kirajzolása, kétszólamú zene.
  A `PLAYER_SHIFTED_DRAW` azt oldja meg, hogy a görgetés miatt a játékos sprite-ja átlóghat a képmemória sorának végén.
- `olvass ell.txt`: mi hogyan működik, és mi maradt a kódban kihasználatlanul
  (a saját megszakítást végül nem kötötte be).
- `Gfx/`: az összes eredeti rajz, `Music/`: a két zene szerkeszthető formában.

### Doberdo_Brothers_DevTool220

Major Tamás (program) és Sáránszki Mihály (grafika) – **csak a TVC Developer Tool 2.20 vagy
újabb változatával fordul**. A mappa tartalma: [OLVASSEL.md](Doberdo_Brothers_DevTool220/OLVASSEL.md).

- `IKPlus/`: International Karate+ (2019). Animációk fázisonként (`ProcessAnimPhase`), futás közben átszínezett
  karatékák (`SetKimonoColor`), ütközésvizsgálat táblából, gépi ellenfél, vízcsillogás, zene és effektek.
- `Puckman/`: Pac-Man (2020). Szellem-AI, útvonalpontok, hat pálya tömörítve, részecske-effekt,
  gyorsulás szintenként táblázatból (`LevelControlTable1`…).
- `DTMusicPlayer2/`: a DevTool zeneszerkesztőjéhez való önálló lejátszó, megszakításból
  (`InitMusic`, `StartMusic`, `MusicPlayerIT`). A zene adatai a `MusicData` címke alá kerülnek.

A fejlécük szerint a kód bármely része szabadon felhasználható TVC-re készült programokban.

### IK Plus source és puckman_source

Ugyanez a két játék a **régebbi Developer Toolhoz**. A `.dt80work` fájlokban a grafikai
munkaasztal van, az `IKSONG.CAS` az IK+ külön betölthető zenéje. A két változat főleg a
változók leírásában tér el (`struct`, `mblock`).

### SOTET_KASTELY_2_FORRAS

Orosz Olivér, 2022 – TVC Developer Tool. Csempés logikai kalandjáték, a szerző első assembly
programja. **Átalakításra kifejezetten alkalmas**: az `olvass_el.txt` leírja a fordítást, a
grafika bitjeit (minta-számítással) és a pálya összes kódját.

- `Sotet_Kastely_2.dt80asm`: a játék; `motor1_MAP`: pályák; `motor1_grafika1`: a 16×16-os elemek;
  `motor1_drawimage1`: kirajzolás; `motor1_sound`: hang; `motor1_alap_veg`: videó mód, paletta.
- `motor1_megszakitas.dt80asm` mellékelve van, de a főprogram nem szerkeszti be.

### Hypercars

Bery és Claude, 2026 – pszeudo-3D autóverseny, egyetlen forrásfájlban. 64K-n fut, versenyben kb. 50 kép/mp-cel.

- `hypercar.asm`: az elején **a gyors rajzolás elve és a teljes memóriatérkép**. Érdekes részek:
  csak a változó képsorok átírása (`SCAN`, `DRAWROAD`), rajzolás a sugár előtt második
  képpuffer nélkül, előre kicsinyített ellenfelek, bajnokság, kétcsatornás zene.
- `HyperCars-kezikonyv.pdf` és `hypercars.txt`: kézikönyv, `hogyanrajzol.txt`: link a pályarajzolás leírására.

---

## Játék C nyelven

### Ecliptic

Doberdo Brothers, 2025 (a könyvtárakban Persa Noel közreműködésével). Oldalra görgetett
űrhajós lövöldözős játék, osztott képernyővel.

- `Ecliptic.c`: a játék. Ellenfelek, lövések, robbanások, dicsőséglista; az `Irq()`
  a címkép színsávjait is kezeli.
- `ScGameLibTVC.alnk`: vízszintesen görgető motor (`ScOpenSplitScreen`, `ScInitScene`, `ScRender`).
- `DbGameLibCommon.alnk`, `DbGameLibTVC.alnk`, `DbGameLibEP.alnk`: általános játékkönyvtár (2.0.0)
  TVC-re és Enterprise-ra: sprite-ok sok formátumban, csempetérkép, betűk, zene, effektek.
- A könyvtárak `;hun:` és `;eng:` soraiban magyar és angol dokumentáció van. A C fordító
  nincs a mappában.
- `split-demo_disasm.asm`: egy görgetős, osztott képű demó (`split-demo.cas`) kommentezett
  visszafejtése. Maga a `.cas` nincs mellékelve.

---

## TRSE (Turbo Rascal) programok

A legtöbb a **Game Engine (GE) unitot** használja. A változatok eltérnek, ezért érdemes a
program mellé adott unittal fordítani:

| Unit | Változat |
|---|---|
| `GameEngineDemo/units/TVC/GE.tru` | 2024. május 2. |
| `Mikulas/GE/GE.tru` | 2024. november 28. |
| `Axis-source-TVC/unit/GE.tru` | 2026. január 31. |
| `../TRSE/GE.tru` | 2026. augusztus 18. (a legújabb itt) |

Nyelvi tudnivalók és ismert fordítóhibák: [../TRSE/](../TRSE/).

### OsztottKep

Bertók Zsolt, 2024. 48 soros példa: a kép felső fele 16, az alsó 4 színű. A két kurzor-megszakítás
váltja a módot (`SetRasterInterruptPos`, `WaitForSync`).

### AIpics

Bertók Zsolt, 2024. Képnézegető öt ZX7-es képpel. Azt mutatja meg, hogyan fér el sok kép:
a 4. és 5. képet a felső lapra (U3) másolja. A GE unit nincs mellékelve.

### GameEngineDemo

Bertók Zsolt, 2024. **A Game Engine képességeinek bemutatója** menüvel: sprite-ok, gyors
kirajzolás, ütközés, képrészlet kirakása, csempetérkép, hardveres görgetés, digitális hang.
Az `Olvass_el.txt` leírja a méretkorlátot (26 129 byte).

### Jimmy-source

Bertók Zsolt, 2024. Kis csempés játék a videós oktatósorozathoz: játékos- és ellenfélvezérlés
(`JimmyWalkControl`, `JimmyFallControl`, `EnemiesControl`), pontszám, digitális effektek.

### Axis-source-TVC

Bertók Zsolt, 2024–2025. Lopakodós játék tíz pályával, a verseny-kiadás bővített forrása.

- `Axis.ras`: ellenfelek, amelyek rálátáskor üldözni kezdenek, nyitható ajtók, kulcskártyák, digi effektek.
- `Axis-info.txt`: **nagyon hasznos a memória-trükkök miatt**: mely rendszerterületek
  használhatók fel, mit mikor érdemes kitömöríteni, mi mennyi helyet foglal.
- Fordításhoz az `axis/` mappa és a unit kell; a `Gfx/`, `Sprites/`, `Tiles/`, `Wav/` az eredeti anyag.

### Mikulas

Bertók Zsolt, 2024. Karácsonyi demó: grafika, képpontonként görgetett szöveg, zene a képfrissítés ütemére.

### SpaceWar

Bertók Zsolt, 2023. Egyszerű űrhajós játék a **TVC unit** bemutatására (nem a Game Engine-re épül).

- `TVC.tru`: a ROM-rutinok Pascalból: szöveg, vonal, paletta, hang, billentyűzet, fájlkezelés
  (2023. március; újabb: `../TRSE/TVC.tru`, 2025. december).
- `0–2. *.txt`: leírás és TRSE telepítés lépésenként. ESC-re a keret színe mutatja a kirajzolás idejét.

### Arena2024_FORRAS

Orosz Olivér, 2024. Arénás ügyességi játék legfeljebb 50 mozgó elemmel, négy pályával.

- `arena2024.ras`: a játék; `tvc_alap2B.tru`: saját, **a Game Engine-től független** kis unit
  (szövegkiírás, 8×8-as képek, hang, megszakításos zene).
- `info.txt`: a `.BIN` adatfájlok formátuma, így könnyű saját pályát készíteni.

### santa

Fast&Force, 2024. Karácsonyi demó zenével és havazással a kép felett.

- `music.tru`: háromcsatornás zenelejátszó unit (újabb: `../TRSE/music.tru`).
- A `crtc` unit, amelyet a program használ, **nincs meg a repóban**, ezért a forrás így nem fordítható.

---

## Zene és hang

### HaromSzolamHang

Példa (sjasmplus, `python3 build.py`, kész `.CAS`-szal és `.mp3`-mal): három valódi szólam zajos dobokkal a beépített hangon,
7812,5 Hz-en. A mintaóra pontosan két képsor, ezért a kép felül 16, alul 4 színű. Az 1, 2, 3, 4 billentyű a szólamokat kapcsolja.
Leírás: [../TVC_harom_szolam_kartya_nelkul.md](../TVC_harom_szolam_kartya_nelkul.md). Emulátorban kipróbálva, valódi gépen még nem.

### 3 csatornás asm lejátszó

Szalontai Béla (Fast&Force), 2023–2024 – TVC Developer Tool, MIT licenc. **A legteljesebb
zenei csomag.** Az `olvassel.pdf` írja le a formátumot, az illesztést és a korlátokat.

| Fájl | Csatorna | Megszakítás | Processzor | Tudása |
|---|---|---|---|---|
| `2ch-fx-crtc.dt80asm` | 2 | ~4340 Hz | legfeljebb 29% | négy hullámforma, effektek, képszinkron – **játék alá** |
| `3ch-crtc.dt80asm` | 3 | ~5008 Hz | ~43% | négyszögjel, képszinkron |
| `3ch_wavetable.dt80asm` | 3 | ~8491 Hz | ~71% | négyszög, háromszög, fűrész, zaj |
| `3ch_adsr.dt80asm` | 3 | ~8491 Hz | ~77% | négyszögjel, lecsengés, hangcsúsztatás |

- A zene hangnevekkel, kézzel is írható (`DB C2,DISZ3,C3`). Kész minták: `Konvertált zenék/`.
- `SIDDumpTVC/`: C64-es SID fájlból készít ilyen zenét, parancssorból vagy grafikus felületről; a C forrás is itt van.

### orgona3_forrás

Szalontai Béla, 2023 – TVC Studio. Billentyűzeten játszható háromszólamú orgona, 13 950 Hz-es
megszakítással. Az `orgona3_működése.pdf` **érthetően elmagyarázza a több csatornás
hangkeltést**; a számítások az `.xlsx` táblában vannak.

### two_channel_release és two_channel_irq_release

Szalontai Béla, 2020 és 2021 – TVC Studio. A fenti csomag elődjei, tanulni egyszerűbbek.

- `two_channel_release`: 123 byte-os kétcsatornás lejátszó. Leköti a processzort, ezért főcímhez, introhoz való.
- `two_channel_irq_release`: 4882 Hz-es megszakításból szól, a gépidő kb. 47%-a marad a programnak.
  A PDF levezeti a képszinkron megoldását.
- Mindkettőhöz van hangtáblázat, `.cas` és meghallgatható `.wav`.

### tritonefx_release

Szalontai Béla, 2020 – TVC Studio. Három szólamú, 1 bites ZX Spectrum lejátszó portja
(eredeti: Shiru és utz). A zenei adatokat a veremmutatóval olvassa, a sorok ugrási címeket is tartalmaznak.

### SIDBasicTVC_Source

Szoftveres SID-lejátszó, amely `.M64` zenéket tölt be – sjasm-szerű szintaxis.

- `sidbintTVC.src`: kitömörítő, hullámtáblák, SID-szintézis (`sidSynth`), betöltés szalagról vagy
  lemezről, lemezen botkormánnyal választható fájllal. A lejátszás megszakításból megy.
- `sidbintTVC10279.src` és `sidbintTVC11488.src`: ugyanaz két mintavételi frekvenciával
  (100 Hz feletti, illetve 50 Hz-es zenékhez). Kisbetűs fájlnévvel hivatkoznak a főfájlra,
  ez Linuxon hibát ad.
- A jobb hangzás ára: nagyobb memória és sokkal több processzoridő, mint a 3 csatornás lejátszóé.

### TVC_PIC_SID

Ugyanennek a lejátszónak a „kép + zene” változata: egy 16 színű BMP-ből és egy azonos nevű
`.m64` zenéből egyetlen `.cas` fájlt készít. Használat: `_SIDTVC.bat rambo`. A képátalakító, az
sjasm és a szalagkép-készítő is mellékelve van (Windows).

### TVC-digi-hang

Bertók Zsolt, 2022 – TVC Developer Tool. Digitalizált hang lejátszása 4 bites felbontással.

- `DigiHang.dt80asm`: rövid, könnyen átvehető lejátszó. A lejátszás alatt a gép mást nem csinál.
- `TVC digi hang lejatszasa.pdf`: a hangminta elkészítése Audacityvel és az elv magyarázata.
- `TVCdigi.exe`: WAV átalakító; `DigiSound3TVC.html`: böngészőben futó eszköz (KKS2003).

---

## Kész `.cas` nélküli mappák

Ezekből csak a forrás van meg, a futtatható programot le kell fordítani: `3 csatornás asm lejátszó`,
`Doberdo_Brothers_DevTool220`, `Ecliptic`, `Game alap v1`, `orgona3_forrás`, `puckman_source`,
`SIDBasicTVC_Source`, `SOTET_KASTELY_2_FORRAS`, `TVC_PIC_SID`. Az `IK Plus source` mappában csak a zene van `.cas`-ként.
Az orgona3 lefordítva megvan a [Fast&Force repóban](Kulso_forrasok.md).

## Technikai buktatók

- Windows-1250 kódolású (nem UTF-8): `SOTET_KASTELY_2_FORRAS/olvass_el.txt`, `Arena2024_FORRAS/info.txt`,
  `SIDBasicTVC_Source/sidbintTVC.src`, `TVC_PIC_SID/sidtvc.src`.
- Csak CR sorvégek: `tvcsmall/tvcsmall1.asm`.
- A `.dt80asm` és a `.tvcasm` fájl nem cserélhető fel, a két eszköz szintaxisa eltér.

## Felhasználás

Csak ott áll itt licenc, ahol a forrás maga megadja. A többinél kérdezd meg a szerzőt, mielőtt
nagyobb részt átveszel; a zenék és a védett játékok grafikája külön jogvédett lehet.
