# Videoton TV-Computer (TVC) – a feltöltött példaprogramok és játékforrások katalógusa
## AI-tananyag: mit tartalmaznak a `sources/` mappa projektjei, és milyen TVC-technikák vannak bennük

> **Cél.** Ez a dokumentum a `sources/` mappában feltöltött példa-/játékprojektekről készült **tanulmányi katalógus**: projektenként leírja, mi a program, hogyan építhető, milyen szerkezetű, milyen adat- és grafikaformátumokat használ, és **milyen TVC-specifikus fogásokat valósít meg ténylegesen** (lapozás, videómód és paletta, VRAM-címzés, sprite/maszk/csempe, dupla pufferelés, CRTC-s osztott képernyő és scroll, billentyű/botkormány, hang, betöltés/autostart). A kulcsfontosságú kódrészleteket **szó szerint** idézi (fájlnévvel).
> **Alapelv.** Semmi sincs kitalálva: minden állítás a feltöltött fájlokból (forráskód, readme/olvass_el szövegek) származik. Ahol a forrás **nem mondja ki**, hanem a kódból következtetek, ott *„(a kódból levezetve)”* áll; ahol a források egymásnak vagy a kódnak ellentmondanak, vagy valami hibának látszik, ott **⚠** jel van (a 4. fejezetben összegyűjtve) – **javítást nem találtam ki**, csak jelzem.
> **Futtatás.** Semmilyen végrehajtható fájlt (`.exe`) nem futtattam; a bináris/grafikus állományokat (bmp, bin, zx7, cas, wav, psd) csak felsorolom és a szerepüket írom le.
> **Társdokumentumok (terminológia és hivatkozások).** `TVC_Assembly_Programozas_AI_tananyag.md` = **[ASM n]** (n. fejezet), `TVC_TRSE_Pascal_AI_tananyag.md` = **[TRSE n]**. A hardverleírás (portok, lapozás, CRTC, billentyűzet) és a TRSE/Game Engine (GE) unit ismertetése ott található; itt csak azt részletezem, amit a példaprogramok **valójában csinálnak**.
> **Nyelv.** Magyar; az azonosítók, kulcsszavak és a forráskommentek eredeti nyelven, szó szerint maradnak.

---

## 0. Hogyan használd ezt a katalógust

- A **1. fejezet** egyetlen táblázatban mutatja az összes projektet.
- A **2. fejezet** projektenként részletez (2.1–2.17). Minden szakasz ugyanazt a sorrendet követi: *cél → építés/futtatás → szerkezet → adat- és grafikaformátumok → TVC-technikák kódrészletekkel → helyi megjegyzések*.
- A **3. fejezet** „mintakatalógus”: újrahasznosítható assembly/TRSE fogások, mindegyik mellett az a projekt és az a rutin, ahol megtalálható.
- A **4. fejezet** gyűjti, amit a források **nem dokumentálnak**, az eltéréseket és a hibának látszó helyeket (**⚠**).
- Az **5. fejezet** (függelék): a `.cas` fájlok közös felépítése (a példafájlokból), a közös BASIC-fejléc, a GE-unit verziói.

**Általános ismeretek, amelyek minden projektre igazak** (a forrásokból; részletek a társdokumentumokban):
- A TRSE-s projektek a `Game Engine` (`GE.tru`, [TRSE 6.4]) vagy a régebbi `TVC.tru` ([TRSE 6.3]) unitot használják; a TRSE-ben csak előjel nélküli egész számok vannak ([TRSE 0]), és a `for i:=0 to N` ciklus **N-et nem éri el** ([TRSE 2.6]; a `fori` az inkluzív).
- Az assembly projektek (TVC Studio `.tvcasm`, TVC Developer Tool `.dt80asm`, sjasm `.asm`) **mind BASIC-betöltővel kezdődnek**: `ORG 6639`, majd a `10 PRINT USR(…)` tokenes sor ([ASM 9.2]); a lefordított `.cas` fájl a TVC-n/emulátorban betöltve `RUN`-nal indul.
- A videómemória `$8000`-ra lapozása a 02H porton (`$50` = U0,U1,VID,SYS; `$90` = U0,U1,VID,U3; `$B0` = teljes 64K RAM; `$70` = alaphelyzet; [ASM 2.2]) és a `P_SAVE` (`$0003`) tükör vezetése szinte mindenhol megjelenik.

---

## 1. Áttekintő táblázat – az összes projekt

Rövidítések: **G2/G4/G16** = Graphics 2/4/16 mód ([ASM 4.1]); **U3** = a legfelső 16 kB RAM lap (`$C000–$FFFF`); **IT** = megszakítás; **GE** = Game Engine unit.

| # | Projekt (mappa) | Nyelv / eszköz | Mi ez | Fő fájlok | Fő technikák | Memória / lap / videó / hang / IT | Szemléltetett fejezet |
|---|---|---|---|---|---|---|---|
| 2.1 | **AIpics** | TRSE + GE (2024-05-03-i GE-t kér) | 5 db MI-vel generált kép diavetítése (SPACE: következő) | `AIpics.ras`, `AIpics.trse`, `resources/Pic1–5.zx7`, `Info.bin`, `AIpics.cas` | ZX7 képek a képernyőre, 256 soros kép (`SetScreenLines(255)`), a 4–5. kép áthelyezése az U3-ba, `incbin` fix címre | `MEM_FULL_64K` → `MEM_48K_VID`; G16; nincs saját hang/IT | [ASM 2.2, 4.5, 4.7.3], [TRSE 6.4, 6.5] |
| 2.2 | **OsztottKep** | TRSE + GE + TVC unit | Osztott képernyő: felül G16, alul G4 (demó) | `osztottkep.ras`, `resources/Bohoc.zx7`, `osztottkep.cas` | Videómód-váltás a raszter-IT-ben (`GE::Out(6,…)`), IT-hely átállítása, ROM-szövegkiírás G4-ben | `MEM_VID_ON`; raszter-IT 119. és 239. sor végén | [ASM 4.7.1, 7], [TRSE 6.4] |
| 2.3 | **Mikulas** | TRSE + GE (2024-11-28) | Mikulás-kép, pixelenkénti szövegscroll, 2 szólamú zene | `Mikulas.ras`, `mikulas/Mikulas.zx7`, `CharSet_GR16.bin`, `GE/GE.tru`, `Mikulas.cas` | Inline-asm pixel-scroll G16-ban, `GE::WriteText`, két szólam váltogatása 20 ms-onként | `MEM_VID_ON`, G16; raszter-IT a 10. soron; hang: portok a GE-n át | [ASM 10.4, 4.3], [TRSE 6.4] |
| 2.4 | **santa** (XMAS2024Demo) | TRSE + `Music` unit | Karácsonyi kép hóesés-effekttel és 3 csatornás zenével | `santa.ras`, `santa.trse`, `music.tru`, `resources/santa.zx7`, `xmas.zx7`, `santa.cas` | Képernyő „kikapcsolása” a CRTC-vel, lassú törlés `HALT`-okkal, véletlen címeken pergő hó a VRAM-ban | `MEM_48K_VID`; a zenét a hangmegszakítás játssza (5008 Hz) | [ASM 10, 4.7], [TRSE 6.7] |
| 2.5 | **SpaceWar** | TRSE + `TVC` unit (2023-03-04) | Egyszerű lövöldözős játék (X-Wing vs. TIE), a TVC unit bemutatója | `SpaceWar.ras`, `SpaceWar.flf`, `TVC.tru`, `tvc_tutorials.trse`, 3 `.txt`, `SpaceWar.cas` | Átdefiniált karakterekből sprite-ok (`DefChar`, `CreateCharImage`, `PutCharImage`), lézer `VerticalBytes`, kerettel mért terhelés | G4; VRAM `$50`; raszter-IT a 60. soron; hang: `Sound`/`Volume` | [ASM 5.2, 6.3], [TRSE 6.3] |
| 2.6 | **Jimmy** | TRSE + GE | Platformjáték-oktatóanyag: járás, esés, pókok, pontszám | `Jimmy.ras`, `resources/images/*`, `Jimmy.cas` | Csempetérkép, maszkolt sprite-ok, sprite-csoportok és ütközés, hátterképernyő (`USE_BACK_SCREEN`), digitalizált hang | G16; háttérképernyő az U3-on; digi hang 4 kHz; raszter-IT a 239. soron | [ASM 11.4, 11.5, 10.5], [TRSE 6.4, 6.5] |
| 2.7 | **GameEngineDemo** | TRSE + GE (2024-05-02) | A GE 7 demója (intro, sprite, FastDraw, image-trükk, Show/Hide, PutRect, HW-scroll) | `gedemo.ras`, `assets/*`, `units/TVC/GE.tru`, `gedemo.cas`, `Olvass_el.txt` | Maszkolt sprite-ok, vízszintes „scroll” `PutRect`-tel, **függőleges hardveres scroll** CRTC-vel, 2×4 bites digi hang | Direkt képernyő, `MEM_VID_ON`; 220 soros kép; a program mérete ≤ 26 129 B | [ASM 4.7.2, 11.3, 10.5], [TRSE 6.4, 6.5] |
| 2.8 | **Arena2024** | TRSE + saját unit (`tvc_alap2B.tru`) | Labirintus-/aréna-játék (Orosz Olivér), a 2021-es BASIC-os FOGO alapján | `arena2024.ras`, `tvc_alap2B.tru`, `CAR2.BIN`, `OGRA.BIN`, `OMAP1–4.BIN`, `info.txt`, `arena2024.cas` | Saját IT-kezelő (2 IT/képkocka), billentyűmátrix-olvasás az IT-ben, 8×8-as betűk G4-ben, BCD pontszám | `$90` lapozás, G4; **saját `$0038` IT**, 2 csatornás zene az IT-ben | [ASM 7, 6.3, 4.7.1] |
| 2.9 | **Axis** | TRSE + GE (2026-01-31) | Alien-hangulatú lopakodó játék, 10 pálya (BerySoft) | `Axis.ras`, `Axis-info.txt`, `axis/*`, `unit/GE.tru`, `Gfx/`, `Sprites/`, `Tiles/`, `Wav/`, `Axis.cas` | Csempetérkép, sprite-animáció, Alien-AI, 6 digi hangeffekt, **memóriaátfedések** (kicsomagolás ugyanarra a címre) | G4; U3-ra kicsomagolt címkép; sok „szabad” terület újrahasznosítva | [ASM 11.4, 10.5, 2.3], [TRSE 6.4] |
| 2.10 | **Fuss!** | assembly, TVC Studio (`.tvcasm`) | Futós-ugrálós játék oldalra scrollozó városban (BerySoft, 2020) | `Fuss.tvcasm`, `olvass ell.txt`, `*.zx7`, `CharSet.bin`, `Music/*.tvcz`, `Gfx/*`, `zx7/zx7.exe`, `Fuss!.cas` | **Vízszintes scroll a CRTC képkezdő címével**, maszkolt sprite SP-vel, ZX7 kitömörítő, 2 szólamú zene, ring-címzés (`RES 6,H`) | G16; `$B0`/`$90` lapozás; adatok az U3-ba másolva; saját IT megírva, de **nincs bekötve** | [ASM 4.7.2, 11.3, 11.6, 10.4] |
| 2.11 | **TVC-DoubleBuffer** | assembly, TVC Studio | Dupla pufferelés CRTC-vel (2×128 soros virtuális képernyő) | `dbuffer.tvcasm`, `dbuffer leiras.txt`, `dbuffer.cas` | Képkezdő cím (R12/R13), kép magasság (R6), függ. szinkron (R7), raszter-IT áthelyezése | `$50` lapozás, G16; `HALT` képszinkron | [ASM 4.7, 11.5] |
| 2.12 | **Game alap v1** | assembly, TVC Developer Tool (`.dt80asm`) | Játék-alapmotor (Render, GameObject, sprite-vágás) „Doberdo Brothers” demóval | `Game Alap.dt80asm`, `GameAlap.dt80work` | Háttérbuffer az U3-on, módosított területek másolása, tömörített 8-színű sprite-ok, SP-s kitöltés, önmódosító kód | `$B0` / `$90` lapozás; G16; **saját `$0038` IT** | [ASM 11.3, 11.5, 11.6, 7] |
| 2.13 | **IK Plus** | assembly, TVC Developer Tool | International Karate + TVC-változat (Doberdo Brothers, 2019) | `IKPlusPlus.dt80asm`, `IKGraph.dt80inc`, `IKSONG.CAS`, `ik_gfx_j.dt80work` | Render-téglalapok (RenderRect), „BUFFERS_UP” (kód az U3-ban), RLE-tömörítés, 2 csatornás zenelejátszó az IT-ben, AI | G16; `$B0`/`$70`/`$50` lapozás; **saját IT**; zene fájlból (`IKSONG`) | [ASM 11.5, 10.4, 7, 12.1] |
| 2.14 | **Sötét Kastély 2** | assembly, TVC Developer Tool (222a) | Csempés kalandjáték, 32 pálya (Orosz Olivér, 2022) | `Sotet_Kastely_2.dt80asm`, `motor1_*.dt80asm`, `olvass_el.txt` | 16×16-os csempék G4-ben (4 B/sor), 4 pixeles „csúsztatás”, ROM-hívások szöveghez, hangeffekt időzítéssel | G4; `$50`/`$70`; **az IT-fájl nincs beépítve** | [ASM 5.2, 6.3, 11.1, 11.4] |
| 2.15 | **tritonefx** | assembly, TVC Studio | 3 szólamú 1 bites PCM zenelejátszó (ZX Spectrum Tritone portja) | `tritonefx.tvcasm`, `tritonefx.txt`, `tritonefx.cas` | `SP` mint adatmutató, önmódosító kód, ugrótábla-alapú effektek | **`DI`**, `OUT (6),A` mintakiadás; `OUT (5),0` | [ASM 10.5] |
| 2.16 | **tvcsmall** | assembly, sjasm | Forgó 3D drótvázas demó gyors törléssel és vonalhúzással | `tvcsmall1.asm`, `tvcconst.asm`, `tvckeys.asm`, `tvcstart.asm`, `.bat/.sh`, `.lst`, `.bin`, `.CAS` | 7 bites előjeles szorzótábla (16 kB), `PUSH`-os törlés, 4 színű vonalhúzó, ROM-billentyűhívás | `OUT (2),A` közvetlen lapozás (`P0U0+P1U1+P2VID+P3SYS`); G4 | [ASM 2.2, 11.6, 5.3] |
| 2.17 | *Hangtananyag-projektek* | – | **`two_channel_release`, `two_channel_irq_release`, `3 csatornás asm lejátszó`, `TVC-digi-hang`, `orgona3_forrás`, `SIDBasicTVC_Source`, `TVC_PIC_SID`** | – | **lásd a hangos tananyagot (sound study material)** – itt nem tárgyaltam | – | – |

> **Megjegyzés a közös unitokról.** A `GE.tru` három különböző verziója van a mappákban (`GameEngineDemo/units/TVC/GE.tru`: 2024-05-02; `Mikulas/GE/GE.tru`: 2024-11-28; `Axis-source-TVC/unit/GE.tru`: 2026-01-31), a `TVC.tru` a `SpaceWar` mappában (2023-03-04), a `music.tru` a `santa` mappában (2024-04-04), az `tvc_alap2B.tru` az `Arena2024_FORRAS` mappában. Az `AIpics`, `OsztottKep` és `Jimmy` mappa **nem tartalmazza** a hozzájuk szükséges GE/TVC unitot (lásd 4. fejezet).

---

## 2. Projektek részletesen

### 2.1 AIpics – MI-képek diavetítése (TRSE + GE)

**Cél.** Slideshow 5 db, „MI által generált, TVC-re konvertált” képből. A fejléc-komment szerint: készítette Bery, verzió 2024.09.07.; a képeket **Lénárt Attila BMPtoTVC** programjával konvertálták (Sáránszki Misi színkonvertálási ötlete alapján), a képeket a Bing AI-val és a tenger.ai-val generáltatták. A programhoz „a GE unit 2024-05-03-i változata” kell (a komment URL-t ad; a unit **nincs** a mappában).

**Építés/futtatás.** TRSE-ben a `AIpics.ras` fordítandó (`AIpics.trse` a projektfájl: `system = TVC`, a megnyitott fájlok `AIpics.ras` és `[ext]units\TVC\GE.tru`). A kész `AIpics.cas` is mellékelve van. Vezérlés: SPACE = következő kép (a képernyő alján a „SPACE: következő” felirat látszik, ez az `Info.bin`).

**Szerkezet.** `program AIpics; @use "GE"` – egy főprogram, egy segédeljárás (`WaitForSpace`: megvárja a SPACE felengedését, majd a lenyomását, `GE::GetKeyboard` + `GE::Pressed(GE::KEY_SPACE)`), és egy végtelen ciklus, amely a `PicNr` szerinti képet `GE::ZX7Decompress(…, GE::SCREEN_ADDR)`-rel közvetlenül a képernyőre tömöríti ki, majd vár a SPACE-re.

**Adat- és grafikaformátumok.**
- `Pic1–Pic5.zx7`: a képek **ZX7-tömörített, közvetlenül a VRAM-ba kitömöríthető tartalma** (a kód `GE::ZX7Decompress(…, GE::SCREEN_ADDR)`-t hív rájuk; a tömörítés előtti formátumot a fejléc-komment szerint a BMPtoTVC állítja elő). Méretek: 9370, 5725, 7634, 10044, 5221 bájt.
- `Info.bin` (240 bájt): a „SPACE: következő” felirat bitmapje, 30 bájt széles × 8 pixel magas (a kód: `InfoImage.Init(#InfoImg, 30, 8)`); G16 módban (a felirat a 17. bájtoszlopra, az Y = 244. sorba kerül).
- A 4. és 5. kép **fix címre** van betöltve (`incbin` második paramétere), lásd lent.

**TVC-technikák (a kódból).**

1. **Az utolsó 16 kB (U3) mint tároló, mert a VRAM a 2. lapra kerül.** A program az 1–3. tömörített képpel együtt 24 181 bájt; a 4. és 5. képet a komment szerint „a programunk végére” fordítják (`incbin("resources/pic4.zx7", 6639+24200)`), vagyis olyan címre, amely a `$8000` fölé esik, és amit a belapozott VRAM kitakarna. Ezért induláskor a teljes 64K RAM-ot belapozva átmásolják az U3-ba (`$C000`, ami a VRAM belapozása mellett is látszik):

```pascal
    Pic4ZX7 : incbin("resources/pic4.zx7", 6639+24200); // a második paraméterben azt adjuk
    Pic5ZX7 : incbin("resources/pic5.zx7", 6639+24200+PIC4_ZX7_SIZE);
```

```pascal
  GE::SetMemory(GE::MEM_FULL_64K); // teljes 64k memória belapozása (U0,U1,U2,U3), így elérjük az U2 és U3 lapon levő 4. és 5. betömörített képet, és az U3 lapot is, ami a legfelső 16K a memóriában.
GE::MemCopy(#Pic4ZX7, PIC4_ZX7_MEM_ADDR, PIC4_ZX7_SIZE); // a betömörített 4. képet átmásoljuk a legfelső 16K-ba
GE::MemCopy(#Pic5ZX7, PIC5_ZX7_MEM_ADDR, PIC5_ZX7_SIZE); // a betömörített 5. képet átmásoljuk a legfelső 16K-ba, a 4. kép után
// Képernyő beállítása
GE::Init(GE::DIRECT_TO_SCREEN);  // Game Engine inicializálása - paraméterben azt adjuk meg, hogy direkt a képernyőre fogunk dolgozni, nem háttérképernyőre
GE::SetMemory(GE::MEM_48K_VID);     // MEM_48K_VID: U0,U1,VID,U3 belapozása: mindenhol RAM van, kivéve a 2. lap, ahol VIDEORAM lesz, ahová kicsomagoljuk majd a képeket
  GE::SetGraphics(GE::Graphics16); // grafikus mód beállítása
  GE::SetScreenLines(255);         // a képernyő beállítása 256 sorosra, az alapértelmezett 240 sor helyett - a plusz alsó sorokba fogjuk kitenni a kezelési infót
  GE::ClearScreen(0);                 // A teljes (256 soros, 16K) VIDEORAM törlése
```

   *Megjegyzés:* a `GE::SetMemory` értékei [TRSE 6.4]: `MEM_FULL_64K` = `$B0` (U0,U1,U2,U3), `MEM_48K_VID` = `$90` (U0,U1,VID,U3) – lásd [ASM 2.2]. A `GE::Init(GE::DIRECT_TO_SCREEN)` a képernyőre rajzol (nem háttérképernyőre) [TRSE 6.5].
2. **256 soros kép.** `GE::SetScreenLines(255)` – az alapértelmezett 240 sor helyett (a komment: az alsó sorokba kerül a kezelési infó, `InfoImage.Y := 244`). A CRTC R6 átállításáról lásd [ASM 4.7.3].
3. **Képek kirajzolása**: `case PicNr of 1: GE::ZX7Decompress(#Pic1ZX7, GE::SCREEN_ADDR); … 4: GE::ZX7Decompress(#PIC4_ZX7_MEM_ADDR, GE::SCREEN_ADDR);` – a 4. és 5. kép forrása az U3-ban lévő másolat (`PIC4_ZX7_MEM_ADDR = 49152`, `PIC5_ZX7_MEM_ADDR = 49152 + PIC4_ZX7_SIZE`).

**Helyi megjegyzések.** A hívások `GE::` unitból jönnek; hang, saját IT nincs. Az `incbin("resources/pic4.zx7", …)` kisbetűs fájlnevet használ, a mappában `Pic4.zx7` van (⚠ 4.1).

---

### 2.2 OsztottKep – felül G16, alul G4 (TRSE + GE + TVC)

**Cél.** Demó, amely az **egyik képernyőn két grafikus módot** mutat: a fejléc szerint „képernyő felső fele Graphics 16, az alsó Graphics 4” (Bery, 2024.03.15.). Szövegek: „Osztott képernyő demó / Felül Graphics 16 mód van / A szöveg viszont Graphics 4 mód / TRSE + Game Engine”.

**Építés.** TRSE; `@use "GE"` és `@use "TVC"` (a unitok nincsenek a mappában). Fájlok: `osztottkep.ras`, `resources/Bohoc.zx7` (4940 B, ZX7-tömörített kép), `osztottkep.cas`.

**A trükk (a kódból).** A raszter(cursor)-megszakítás helyét a képernyő közepére (119. sor vége) állítják, és a főciklusban **minden képfél elején átkapcsolják a videómódot a 06H porton**, majd áthelyezik az IT-t:

```pascal
  GE::SetGraphics(GE::GRAPHICS4);
  GE::SetPalette(3, GE::PALETTE_WHITE);
  GE::Init(GE::DIRECT_TO_SCREEN);
  GE::SetMemory(GE::MEM_VID_ON);
  // kép kitömörítése a képernyőre:
  GE::ZX7Decompress(#BohocZX7, GE::SCREEN_ADDR);
  // Szövegek kiírása ROM rutionokkal:
  TVC::SetColor(2);
  TVC::WriteAt(1, 14, "VIDEOTON TV-Computer");
  TVC::SetColor(3);
  TVC::WriteAt(1, 16, #Text1);
  TVC::WriteAt(1, 18, #Text2);
  TVC::WriteAt(1, 20, #Text3);
  TVC::SetColor(1);
  TVC::WriteAt(1, 22, #Text4);
GE::SetRasterInterruptPos(119);
```

```pascal
  // Főciklus
  while (true) do
  begin
      // 1. képernyőfél
      GE::WaitForSync();                            // várakozás a cursor-megszakításra
      GE::Out(6, GE::GRAPHICS16);         // átváltás Graphics 16 módra
      GE::SetRasterInterruptPos(119); // cursor-megszakítás pozíciójának beállítása a 119. sor végére
      // 2. képernyőfél
      GE::WaitForSync();              // várakozás a cursor-megszakításra
      GE::Out(6, GE::GRAPHICS4);            // átváltás Graphics 4 módra
      GE::SetRasterInterruptPos(239);    // cursor-megszakítás pozíciójának beállítása az utolsó sor végére
  end;
end.
```

- A `GE::Out(6, GE::GRAPHICS16)` a **06H portra közvetlenül** írja a mód kódját (0/1/2 = G2/G4/G16). A [ASM 4.5] szerint a 06H port többi bitje (hangerő b5..b2, STROBE b7) is ott van; a `GE::SetGraphMode` a `0B13H` tükörből számolná az új értéket, a `GE::Out(6, …)` viszont a teljes bájtot kiírja, tehát a hangerő-biteket 0-ra állítja és a tükröt nem frissíti (a kódból levezetve).
- A mód váltása **a képernyő-frissítéssel szinkronban** történik: `WaitForSync` = `HALT` a következő IT-ig; az IT a 239. soron (lap alja) → ekkor G16-ra váltanak és az IT-t a 119. sor végére teszik; a következő IT a 119. soron → G4-re váltanak, az IT vissza a 239. sorra. Így a felső 120 sor G16, az alsó 120 sor G4 (a kódból levezetve; [ASM 4.7.1]).
- A kép az `GE::ZX7Decompress(#BohocZX7, GE::SCREEN_ADDR)` hívással G4 módban kerül a VRAM-ba; a palettából a 3. szín fehér (`GE::SetPalette(3, GE::PALETTE_WHITE)`). A szövegeket a ROM-rutinok írják (`TVC::SetColor`, `TVC::WriteAt` – a `TVC.tru` [TRSE 6.3] `WriteAt(X, Y, Text)`; az ékezetes betűk TVC-kódjai a string-literálban vesszővel kiemelve: `"Osztott k",145,"perny",149," dem",147`; a kódok: á=144, é=145, í=146, ó=147, ö=148, ő=149, ú=150, ü=151, ű=152 – a megegyező lista az `Axis.ras` kommentjében van).
- ⚠ A kép adata (`Bohoc.zx7`) ugyanazokat a VRAM-bájtokat mindkét módban értelmezi; a forrás nem mondja meg, hogyan készült a kép úgy, hogy mindkét felén jól nézzen ki (4.2).

---

### 2.3 Mikulas – pixelenkénti szövegscroll, kép és 2 szólamú zene (TRSE + GE)

**Cél.** „Mikulás grafika, pixeles szöveg scrollozás, és zene lejátszás” (Bery, 2024. december 7.). A képernyő tetején egy 6 pixel magas sávban `BOLDOG MIKULAST MINDEN TV-COMPUTER CSOPORTTAGNAK! *** DEVELOPED WITH TRSE AND GAME ENGINE *** BERYSOFT 2024 ***` szöveg fut balról, miközben egy kétszólamú dallam szól.

**Építés.** TRSE; a `GE/GE.tru` (`olvass.el`: „A GE.tru a Game Engine unit. Másold be a trse\units\TVC\ mappába”) a **2024. nov. 28-i** GE. Fájlok: `Mikulas.ras`, `mikulas/Mikulas.zx7` (8585 B kép), `mikulas/CharSet_GR16.bin` (708 B), `Mikulas.cas`.

**Szerkezet.** Inicializálás → főciklus: `GE::WaitForSync()` → `LeftScroll()` → `PlayMusic()` → 4 képkockánként új betű.

**Adatformátumok.**
- `CharSet_GR16.bin`: 118 bájt széles × 6 sor – ASCII 32–90 (SPACE–Z), 1 karakter **2 bájt (4 pixel) széles, 6 pixel magas** (G16: 1 bájt = 2 pixel). `GE::InitCharSet(#CharSet, 118, 2, 6)` ([TRSE 6.4]: `InitCharSet(CharSetPtr, CharSetImgWidth, CharWidth, CharHeight)`).
- A dallam két `array[] of integer`: **PITCH-értékek** (4095 = szünet), a `9999` a vég-jelölő. Az egy hang hossza `MUSIC_DURATION = 4` ciklus (4 × 20 ms).

**TVC-technikák.**

1. **Pixelenkénti balra-scroll G16-ban inline assemblyvel.** Egy bájt két pixelt tartalmaz; a komment szerint a biteloszlás: `|1p I|2p I|1p G|2p G|1p R|2p R|1p B|2p B|` (b7…b0). A rutin minden sorban két szomszédos bájtból rakja össze az eltolt bájtot (`$55`/`$AA` maszkokkal és `RLCA`/`RRCA`-val):

```pascal
procedure LeftScroll();
begin
    Asm("
            ld  HL,GE_SCREEN_ADDR    // HL a képernyő első sorának első bájtjára mutat
            ld  IYL,6       // 6 sor lesz scrollozva
            ld  D,85        // érték a 2. pixel bitjeinek törléséhez
            ld  E,170       // érték a 1. pixel bitjeinek törléséhez
    scroll_lines:
        ld  B,63        // 63 bájt lesz scrollozva egy sorban
    scroll_line_loop:
        ld  A,(HL)      // egy byte (4 pixel) beolvasása a képernyőről
        and    D                     // az 1. pixel bitjeinek törlése
            rlca                        // a 2. pixel bitjeinek eltolása balra, az 1. pixel bitjeire
            ld    C,A                    // C = az új 1. pixel (a balra eltolt 2. pixel)
            inc    HL                    // HL a következő byte-ra mutat a képernyőn
            ld    A,(HL)            // a következő byte (2 pixel) a képernyőről
            and    E                     // a 2. pixel bitjeinek törlése
            rrca                        // az 1. pixel bitjeinek eltolása jobbra, az 2. pixel bitjeire -> A = az új 2. pixel
            or    C                        // az új 1. és 2. pixel összemixelése egy byte-ra
            dec HL          // HL az eredeti bájtra mutat a képernyőn
            ld (HL),A       // kitesszük a scrollozott bájtot a képernyőre
            inc HL          // HL a következő byte-ra mutat a képernyőn
        djnz scroll_line_loop
        inc HL          // HL a következő sor első bájtjára mutat a képernyőn
        dec IYL         // csökkentjük a hátralevő sorok számát
        jp nz,scroll_lines // ha nem nulla, ugrunk a folytatásra
            ");
end; /* Scroll */
```

   - 6 sort, soronként **63** bájtot dolgoz fel (a 64 bájtos sor utolsó bájtja nem módosul – a kódból levezetve).
   - ⚠ Az `ld A,(HL)` komment „egy byte (4 pixel)”: G16 módban 1 bájt = **2** pixel ([ASM 4.3]); a kód logikája (2 pixel/bájt, 1 pixel/képkocka, 4 képkocka = 4 pixel = 1 betűszélesség) ennek megfelelően helyes (4.4).
2. **Új betű kirakása 4 képkockánként** a sáv jobb szélére (`GE::WriteText(61, 0, #Letter)`; `Letter` egy 2 elemű tömb: karakter + lezáró 0), a `LetterPtr` mutató a szövegen halad (`TEXT_LENGTH = 112` – a tényleges szöveg hossza is 112).
3. **Képszinkron és zene**: a főciklus `GE::WaitForSync()` után fut, így a `PlayMusic` 50 Hz-en hívódik (a raszter-IT a 10. sor végén: `GE::SetRasterInterruptPos(10)`).
4. **Két szólam egy hangcsatornán**: a `PlayMusic` minden hívásnál váltja az 1. és 2. szólamot (`MusicPlayChannel1 := not MusicPlayChannel1`), és ha az aktuális szólamban szünet van (`GE::SILENT_SOUND`), a másik szólam hangját adja – tehát gyors **arpeggio-szerű váltogatás** 20 ms-onként (a kódból levezetve):

```pascal
procedure PlayMusic();
begin
    MusicPlayChannel1 := not MusicPlayChannel1; // ez mutatja, hogy az 1. vagy a 2. szólamot kell-e lejátszani éppen
    Dec(MusicDuration); // hang megszólalási hosszának csökkentése
    if (MusicDuration = 0) then // Ha nulla, akkor jön a következő hang lejátszása
    begin
        // a következő hang lejátszása
        MusicPitch := MusicChannel1[MusicPos]; // a zene következő hangja
        MusicDuration := MUSIC_DURATION; // az aktuális hang lejátszási hosszának beállítása
        GE::Sound(MusicPitch); // a hang megszólaltatása
        inc (MusicPos); // MusicPOs a következő hangra mutat
        if (MusicChannel1[MusicPos] = 9999) then // a zene vége
            MusicPos := 0; // kezdjük elölről
    end
    else // ha még nem nulla a MusicDuration, azaz tovább szól az aktuális hang
    begin
        if MusicPlayChannel1 then
        begin
            MusicPitch := MusicChannel1[MusicPos];         // az 1. csatorna aktuális hangja
            if (MusicPitch <> GE::SILENT_SOUND) then     // ha nem szünet van éppen az 1. csatornán
                GE::Sound(MusicPitch)                                        // az 1. csatorna aktuális hangjának megszólaltatása
            else
              GE::Sound(MusicChannel2[MusicPos])            // ha a 1. csatornán éppen nincs hang, akkor az 2. csatorna hangjának megszólaltatása
        end
        else
        begin
            MusicPitch := MusicChannel2[MusicPos];         // a 2. csatorna aktuális hangja
            if (MusicPitch <> GE::SILENT_SOUND) then     // ha nem szünet van éppen a 2. csatornán
                GE::Sound(MusicPitch)                                        // az 2. csatorna aktuális hangjának megszólaltatása
            else
              GE::Sound(MusicChannel1[MusicPos])            // ha a 2. csatornán éppen nincs hang, akkor az 1. csatorna hangjának megszólaltatása
        end;
    end;
end; /* PlayMusic */
```

5. **Kép a 10. sortól**: `GE::ZX7Decompress(#MikulasZX7, GE::SCREEN_ADDR+10*GE::SCREEN_WIDTH)` – a kép elejét a 10. pixelsortól kezdve írja a VRAM-ba (a felső sorokban a scroll-sáv van).

---

### 2.4 santa – XMAS2024Demo: hóesés és 3 csatornás zene (TRSE + `Music` unit)

**Cél.** Karácsonyi címkép (ZX7-tömörített) **hópelyhekkel**, a háttérben a `Music` unit (Fast&Force – Szalontai Béla, 2024) 3 csatornás zenéjével. A `santa.ras` programneve `XMAS2024Demo`.

**Építés.** TRSE; `@use "Music"` (a `music.tru` a mappában van), `@use "crtc"` és `@use "Random"` – **ezek az unitok nincsenek a mappában** (⚠ 4.1). `santa.trse`: a projekt neve `main.ras`-ra mutat (`open_files = ,main.ras, [ext]units\TVC\GE.tru`) – nem a `santa.ras`-ra (⚠ 4.1). Adatok: `resources/santa.zx7` (7214 B), `resources/xmas.zx7` (794 B, a zene), `santa.cas`.

**Szerkezet.** (1) a zene kitömörítése az U3-ba (`Music_MEM_ADDR = 49152`) és indítása; (2) `Clrscr()` – lassú, „atomizáló” képernyőtörlés; (3) `DisableCRTC()` – a kép kikapcsolása; (4) a kép kitömörítése a VID lapra (`Video_MEM_ADDR = 32768`); (5) paletta; (6) 119 véletlen cím kiválasztása; (7) `EnableCRTC(64)`; (8) végtelen ciklus: a hópelyhek egy sorral (64 bájttal) lejjebb léptetése, 100 `HALT`.

**TVC-technikák.**

- **Zene indítása** a `Music` unittal: `Music::SetMemory(MUSIC::MEM_48K_VID)`, `Music::ZX7Decompress(#music_zx7_data, Music_MEM_ADDR)`, `Music::Init(Music::INTERRUPT_FREQ_5008)`, `Music::Play(Music_MEM_ADDR, Music::BPM_SID_5008, Music::GRAPHICS_MODE_4)`. A lejátszót a **hangmegszakítás** hajtja (a cursor-IT ekkor tiltott, `HALT` a hang-IT frekvenciáján ébred) – [TRSE 6.7].
- **A kép „kikapcsolása” a CRTC-vel** (a megjelenített oszlopok számának 0-ra állítása), majd visszakapcsolása 64-re – hogy a kitömörítés közben ne látsszon a félkész kép. A forráskód így nevezi: `; CRTC disable screen` / `; CRTC enable screen` (a CRTC 1. regisztere, [ASM 4.7]):

```pascal
procedure DisableCRTC();
begin
    asm("
                ld    A,1            ; CRTC disable screen
                out    ($70),A
                ld    A,0
                out    ($71),A
                ret
    ");
end;

var SValue: byte;
procedure EnableCRTC(SValue : global byte);
begin
    asm("
                ld    A,1            ; CRTC enable screen
                out    ($70),A
                ld    A,[SValue]
                out    ($71),A
                ret
    ");
end;

procedure Wait20ms();
```

- **„Atomizáló” törlés** (a komment: *tricky clear screen (atomization)*): a `Clrscr` inline asm a `$7F00` címtől indulva (`ld HL,$7F00`), 3 bájtonként (`INC HL` ×3) nullát (`ld A,$00`, „color = BLACK”) ír 65 (`$41`) helyre soronként; a sor után `+$00C0`-t ugrik, és **4 `HALT`-ot** vár; ez 42 (`$2A`) sor, az egészet 6 (`$06`) külső körben ismétli – így a törlés látványos, fokozatos effekt. (A kezdőcím a VRAM `$8000` kezdete előtt 256 bájttal van; ⚠ 4.4.)
- **A hópelyhek**: `v_cim_array[1..119]` véletlen VRAM-eltolásokat tárol, `save_array` az alattuk lévő bájtot. Minden körben a régi bájt visszakerül, az eltolás nő 64-gyel (= 1 pixelsor lejjebb G4-ben), az új alatti bájtot elmentik és `0` kerül a helyére:

```pascal
while (true) do
begin
    for idx:=1 to 119 do
    begin
        cim := v_cim_array[idx];
        Video_Memory[cim] := save_array[idx];
        cim := cim + 64;
        if (cim > 15360) then cim:=15360 - cim;
        v_cim_array[idx] := cim;
        save_array[idx] := Video_Memory[cim];
        Video_Memory[cim] := 0;
    end;
    Wait20ms();
end;
```

- A hó-paletta: `Crtc::SetPalette(0, white) … (1, blue) … (2, dark_green) … (3, red)` (a `crtc` unit nincs a mappában).
- ⚠ Az `if (cim > 15360) then cim:=15360 - cim;` a TRSE előjel nélküli aritmetikájában (a `cim` `integer`, [TRSE 0]) 15360 fölött **nem** kis pozitív számot ad, hanem 16 bites túlcsordulást; a tömb `Video_Memory : array[15360] of byte at 32768`, és a TRSE nem ellenőriz indexhatárt ([TRSE 1.2]) – a viselkedés a forrásból nem dönthető el (4.4).
- A `Wait20ms` 100 `HALT`-ot vár. Mivel a zenelejátszás alatt a `HALT` a hangmegszakítás frekvenciáján (itt 5008 Hz) ébred ([TRSE 6.7]), 100 `HALT` ≈ 100/5008 s ≈ 20 ms – a név és a kód összhangban van (a kódból levezetve). A hópelyhek tehát kb. 50 Hz-en lépnek.


---

### 2.5 SpaceWar – a `TVC` unit bemutató játéka (TRSE + `TVC.tru`)

**Cél.** A `0. Olvass el.txt` szerint (Bertók Zsolt, 2023. március 5.): „egyszerű bemutató játék TRSE Pascalhoz, ami a TVC unit használatát demonstrálja. Ez még nem egy játék engine, de már ez is alkalmas egyszerűbb TVC játékok elkészítésére.” Játékmenet: az X-Wing (játékos) lő a TIE-vadászokra (7 ellenség pályánként), az ellenség visszalő és (a 3. szinttől) rátámad.

**Építés / telepítés** (a három `.txt` alapján):
1. a TRSE letöltése a lemonspawn.com oldalról, kicsomagolás, `trse.exe` indítása, majd kilépés, hogy létrejöjjön a `trse.ini` (`C:\Users\…\AppData\Roaming\TRSE\`); az `ini`-t felül kell írni *„azzal, amit ebben a csomagban találsz”* és a `C:/Develop/trse` útvonalat át kell írni (⚠ a `trse.ini` **nincs** a mappában, 4.1);
2. másolás: `SpaceWar.ras` → `trse\tutorials\TVC\tutorials\`; `SpaceWar.flf` → `trse\tutorials\TVC\tutorials\resources\images\`; `TVC.tru` → `trse\units\TVC\`; a `tvc_tutorials.trse` a `trse\tutorials\TVC\tutorials\` mappába;
3. TRSE: *Show all systems → TVC → (TVC) tvc_tutorials.trse*; *Tools → TRSE Settings → TVC Emulator* = `WinTVC.exe`; fordítás `Ctrl-B`, futtatás `Ctrl-R`.

**Szerkezet.** `TitleScreen` → `InitGame` → `GameInfo` → `InitNewLevel` → főciklus (`PutLasers`, `PutEnemies`, `PutPlayer`, találat-vizsgálatok, `PlayerControl`, `MoveEnemies`); `NewLevel`/`GameOver` a ciklus után. Az ellenségek és lézerek `record` típusú tömbökben vannak (`EnemyRec`, `LaserRec`); az ellenség állapotai: `DESTROYED/EXPLOSION/SIDE_MOVE/ATTACK/FLY_BACK`.

**Adat- és grafikaformátumok.**
- **Címkép**: `@export "resources/images/SpaceWar.flf" "resources/images/SpaceWar.bin" 256` – a TRSE a `.flf` képből `.bin`-t készít fordításkor, amit `incbin(…) compressed`-ként tömörítve tárol (`TitleSreenImage`); a readme szerint 2947 bájt, és a TRSE saját képszerkesztője „1024×960 pixeles képből tud megfelelő TVC-formátumú képet konvertálni, és kicsit világosabbra alakítja”. Kitömörítés: `Compression::Decompress(#TitleSreenImage, $8000)` (a `compression` unit a TRSE saját egysége, nincs a mappában). A `.flf` a TRSE képformátuma (31 001 B; a forrás nem írja le).
- **Sprite-ok átdefiniált karakterekből**: az X-Wing, a TIE és a 3 robbanásfázis egyaránt **2×2 karakter** (10 bájtos karaktermátrixok, `array[10] of byte`), a kód `XWingCharTop1/2`, `XWingCharBot1/2` stb. néven tartja; a karakterkódok `154…172` (`XWING_TOP_CHAR = 154`, `XWING_BOT_CHAR = 156`, `TIE_TOP_CHAR = 158`, `TIE_BOT_CHAR = 160`, `EXP1…3` 162–172).
- **Zene**: `MusicData : array[364] of integer` PITCH-értékek (4095 = szünet; a levezetett elemszám pontosan 364).

**TVC-technikák.**

1. **Átdefiniált karakterből gyors „sprite”.** A `DefChar` ROM-hívás (`RST 30H, DB 0BH`, [ASM 5.2]) 10 bájtos karakterképet vesz fel; a `CreateCharImage` a G4 módban ezt **kész pixelképpé** alakítja (Background/Color paletta-index párral), a képeket a `$0100` címtől (a rendszer ASCII-képernyőjének szabadon használható területe) tárolja karakterenként 20 bájtban (2 bájt × 10 sor); a `PutCharImage` ezt a VRAM-ba másolja `LDI`-kkel. A `TVC.tru` kódjából:

```pascal
procedure DefChar(CharCode : global byte; CharDataPtr : global pointer);
begin
  Asm("
            ld A,[TVC_CharCode]
            ld C,A                        // C = CharCode
            ld DE,[TVC_CharDataPtr]
            rst $30                  // system call
            db $B                    // DEFC function code
            ");
end;
```

```pascal
procedure PutCharImage(X, Y, CharCode, Count : global byte);
begin
    /*
    if (CharCode >= 154 and (CharCode <= 223 and (Count >= 1 and Count <= 80))) then
    */
        Asm("
                // save memory mapping
                ld A,($3)                    // A = current memory mapping from system variable
                ld [TVC_Mode],A        // save current memory mapping to Mode variable
                // mapping the VideoRAM to $8000-BFFF
        ld A,$50                    // Memory pages: U0, U1, VID, SYS
                ld ($3),A                    // set memory mapping to system variable
                out ($2),A                // send memory mapping to port #2
                // calc char-image memory address
                ld     HL,$100                // HL -> char-images start address. Originally, the memory address of the system's full-screen editor. Free to use.
                ld    A,[TVC_CharCode]
              sub 154                        // A = CharCode - 154
                or  A                            // A = 0?
              jp     z,calc_charimg_pos
                ld  BC,20                    // size of one char-image - 2 byte (8 pixel) x 10 lines
    calc_charimg_addr:
                add HL,BC
                dec A
                jp  nz,calc_charimg_addr
    calc_charimg_pos:
                ex  DE,HL                    // DE -> char-image start address
                ld  A,[TVC_Y]
                ld  L,A
                ld  H,0                        // HL = Y
                add HL,HL                    // HL = HL * 2
                add HL,HL                    // HL = HL * 4
                add HL,HL                    // HL = HL * 8
                add HL,HL                    // HL = HL * 16
                add HL,HL                    // HL = HL * 32
                add HL,HL                    // HL = Y * 64
                ld     BC,$8000            // BC -> screen start address
                add HL,BC                    // HL := screen start + (Y * 64)
                ld     A,[TVC_X]            // A  := X
                ld     B,0
                ld     C,A                        // BC := X
                add HL,BC                    // HL -> screen start address + (Y * 64) + X -> char-image left top position on the screen
                ex  DE,HL                    // DE -> screen position; HL -> char-image
                ld     A,[TVC_Count]    // A := Count
                ld     IYL,A                    // IYL := Count
    put_charimg_loop:
                push DE                        // save screen poition to Stack
                ld     A,10                    // A := char image height (10 lines)
    put_charimg_line:
                ld     BC,64                    // BC := 64 (one screen line is 64 bytes)
                ldi                                // put 1st byte from (HL) to (DE)
                ldi                                // put 2nd byte from (HL) to (DE)
                ex     DE,HL
                add HL,BC
                ex     DE,HL                    // DE -> next line
                dec A                            // decrement remaining lines
                jp     nz,put_charimg_line
                pop DE                        // restore last screen position from Stack
                inc DE
                inc DE                        // DE -> next character position on the screen
                dec IYL
                jp     nz,put_charimg_loop
                // restore memory mapping
                ld    A,[TVC_Mode]    // A = saved memory mapping
                ld    ($3),A                // restore memory mapping to system variable
                out ($2),A                // restore memory mapping on port #2
                ");
end; // end of PutCharImage
```

   A `SpaceWar.ras` inicializálása: `TVC::DefChar(XWING_TOP_CHAR, #XWingCharTop1); … TVC::CreateCharImage(XWING_TOP_CHAR, 4, COLOR_BLACK, COLOR_WHITE);` – 4 karakter = a 2×2 kép; kirakás: `TVC::PutCharImage(PlayerXPos, PLAYER_YPOS, XWING_TOP_CHAR, 2)` (felső két karakter) és `…+CHAR_HEIGHT, XWING_BOT_CHAR, 2` (alsó kettő). A `CreateCharImage` leírása szerint **csak G4 módban működik**, a kódok 154–223, 1–80 karakter.
2. **Lézer = függőleges bájtvonal** a `TVC::VerticalBytes(X, Y, Count, Pattern)`-nel: a játékos lézere `RED_LASER_BYTE = 136`, az ellenségé `GREEN_LASER_BYTE = 8` (a komment: „Palette #3 color to first pixel” / „Palette #2 color to first pixel”), 5 sort lép képkockánként (`LASER_LENGTH = 5`), a régi pozíciót nullákkal törli.
3. **Mozgatás háttér-mentés nélkül**: az új kép kirakása után az „elhagyott” 1 bájtos oszlopot `TVC::FillRect(…, 1, PLAYER_HEIGHT)`-tel törli (`PutPlayer`, `PutEnemies`); az ellenség támadásánál/visszatérésénél 4 soros sávot is.
4. **Képszinkron és terhelésmérés a kerettel.** `TVC::SetRasterInterruptPos(60)` (a 60. sor végén kér megszakítást), majd minden képkockában `TVC::WaitForSync()` (= `HALT`). `ESC`-re be-/kikapcsolható a mérés: a kód közvetlenül a **00H portra** írja a keretszínt (`TVC::Out(TVC::SYS_BORDER_PORT, TVC::BORDER_BLUE)` a sprite/lézer-rajzolás alatt, `…BORDER_GRAY` a vezérlés alatt, `…BORDER_RED` a várakozás alatt) – ezt a readme így magyarázza: kék = a sprite-ok és lézerek kirakása, szürke = játékvezérlés, **piros = a Z80 unatkozik**, a következő cursor-megszakításra vár:

```pascal
while (not IsGameEnd) do
begin
    TVC::WaitForSync(); // waiting for raster-interrupt for smooth movement
    if (IsBorderRasterOn) then
        TVC::Out(TVC::SYS_BORDER_PORT, TVC::BORDER_BLUE);
    PutLasers();
    PutEnemies();
    PutPlayer();
    if (IsBorderRasterOn) then
        TVC::Out(TVC::SYS_BORDER_PORT, TVC::BORDER_GRAY);
    CheckingIfALaserHitThePlayer();
    CheckingIfALaserHitAnEnemy();
    PlayerControl();
    MoveEnemies();
    if (IsBorderRasterOn) then
        TVC::Out(TVC::SYS_BORDER_PORT, TVC::BORDER_RED);
end; /* Game Main Loop */
```

5. **Billentyű/botkormány a rendszerváltozókból.** `TVC::SpacePressed` a `$0B58`-ból (billentyűmátrix 7. sora, `AND 32`), `TVC::Joystick(1, kód)` a `$0B59`-ből (8. sor) olvas – a ROM-IT által frissített PICTURE-tömbből ([ASM 6.3]):

```pascal
function SpacePressed() : boolean;
begin
    Asm("
            ld A,($0B58)     // Row #7 of keyboard matrix
            and 32                // bit #5 is set?
            jp nz,Space_is_pressed
            xor A                    // A = 0 -> Result is FALSE
            ret
    Space_is_pressed:
            ld  A,1                // result is TRUE
            ");
end;
```

   A szöveg-képernyők a ROM-rutinokat hívják (`TVC::WriteAt`, `TVC::SetColor`, `TVC::TextBackground`, `TVC::SetPalette`, `TVC::SetBorder` – a readme szerint „pont olyan lassúak, mint BASIC-ből, bár … a végeredmény gyorsabb”).
6. **Hang.** `TVC::Sound(pitch)`, `TVC::Volume(…)`, `TVC::SILENT_SOUND = 4095`; a lézerhang csúszó PITCH (`LaserSoundPitch := 3700`, −40 / képkocka), a robbanás 150/50/100 PITCH-lépések; a zene (cím- és infó-képernyőn) `PlayMusic`: egy szólam, hangerő-lecsengéssel (`MusicVolume − 1` minden közbenső képkockában).
7. **VRAM-lapozás hívásonként**: a `TVC::VerticalBytes`, `FillRect`, `PutCharImage` stb. mind elmenti a lapozást (`ld A,($3)`), belapozza a VRAM-ot (`ld A,$50 / ld ($3),A / out ($2),A`), majd visszaállítja – ezért a TRSE-program maga nem kezeli a lapozást ([ASM 2.3]).

**Helyi megjegyzések.** A TRSE-programok a `TVC::SetMemory(TVC::MEM_VID_ON)` stb. **0…3** értékeket használják (a unit `case`-szel fordítja le `$70/$50/$B0/$90`-re), a későbbi `GE` viszont közvetlenül a port-értékeket (`MEM_VID_ON = $50`) – ne keverd (⚠ 4.3).

---

### 2.6 Jimmy – platformjáték-oktatóprogram (TRSE + GE)

**Cél.** „Jimmy – VIDEOTON TV-Computer játék program, TRSE + Game Engine tutorial” (Bery, 2024.04.20.). Jimmy egy 8×13 csempés pályán jár, leesik, ha nincs alatta szilárd csempe, a pókok (pókfonalon fel-le mozgó ellenségek) megharapják. (A TRSE-oktatóvideó-sorozat YouTube-listáját az `AIpics.ras` fejléce és az `Axis-info.txt` hivatkozza.)

**Építés.** TRSE + GE; **a GE unit nincs a mappában**. Fájlok: `Jimmy.ras`, `resources/images/*` (lásd lent), `Jimmy.cas`.

**Szerkezet.** `Init` → `TitleScreen` (címkép + zene, billentyűre indul) → `DrawLevel` → főciklus: `PutSprites; PlayerControl; EnemiesControl`. Az állapotgép: `WALKING` / `FALLING`.

**Adat- és grafikaformátumok.**

| Fájl | Méret | Szerep (a forrás szerint) |
|---|---|---|
| `JimmyTitle.zx7` | 9132 B | tömörített címkép (a háttérképernyőre tömörítik ki) |
| `CharSet.bin` | 708 B | ASCII 32–90 (SPACE–Z), 118 B × 6 sor, 1 karakter 2 B × 6 pixel |
| `Tiles.bin` | 1408 B | 11 csempe × (8 B × 16 pixel = 128 B), egymás után |
| `JimmyStepsLeft.bin`, `JimmyStepsRight.bin` | 387 B | a **maszkolt** Jimmy sprite 4 lépésfázisa (az animációs halmaz címe +3 a fejléc) |
| `Spider.bin` | 73 B | a pók sprite (maszk nélkül) |
| `Jimmy.bin` | 812 B | „Jimmy” felirat, 29 B × 28 pixel |
| `Eletero.bin`, `Pont.bin`, `Numbers.bin` | 112 / 40 / 240 B | felirat-képek; a számok 0–9, egyenként 3 B × 8 pixel |
| `Fall.sfx`, `FallEnd.sfx`, `SpiderBite.sfx` | 998 / 562 / 884 B | **4 bites, digitalizált hangeffektek** (`GE::PlayDigiSound`) |

A `LevelMap : array[LEVEL_HEIGHT*LEVEL_WIDTH] of byte` a csempetérkép (0 = üres, 1–11 = csempe, `50` = pók-induló pozíció).

**TVC-technikák.**

1. **Háttérképernyő (double buffer) a GE-vel.** `GE::Init(GE::USE_BACK_SCREEN)`: minden rajzolás az U3-ra megy (`GE::BACK_SCREEN_ADDR = $C000`), `GE::CopyBackScreenToScreen()` másolja a VRAM-ba. A kép közvetlen írásához (pontszám) ideiglenesen átállítják a `GE::ScreenAddr`-t és a lapozást, majd vissza:

```pascal
procedure DrawScore();
var
    i         : byte;
    num   : byte;
begin
    GE::SetMemory(GE::MEM_48K_VID);         // belapozzuk a VIDEORAM-ot a 2. lapra, az összes többi lapon RAM lesz
    GE::ScreenAddr := GE::SCREEN_ADDR;     // a képernyőcímet átállítjuk a VIDEORAM-ra, hogy a kiíás direk a képernyőre történjen majd
    NumberImage.X := 60;                // NumberImage.X := az első számjegy vízszintes pozíciója
    // kirakjuk a pontszám 5 számjegyét egymás mellé, a legkisebb helyiértéktől a legnagyobbig
  for i := 0 to 5 do
    begin
        num := Score[i];                              // num = a pontszám i-dik helyiértékű számjegye (0-9)
        NumberImage.Bitmap := NumbersBitmapAddr[num]; // beállítjuk a num-nak megfelelő szám bitmapjét
        NumberImage.Put;                                                            // kirakjuk a i. helyiértékű számjegyet
        NumberImage.X := NumberImage.X - 3;                     // a következő, egyel nagyobb helyiérték vízsintes pozíciója
    end;
    GE::ScreenAddr := GE::BACK_SCREEN_ADDR; // a képernyőcímet visszaátállítjuk a háttérképernyőre
    GE::SetMemory(GE::MEM_FULL_64K);                 // belapozzuk a teljes 64k-t, mind a 4 memórialapon RAM van
end; /* DrawScore */
```

   (A `DrawLevel` megjegyzése: a `DrawScore` a `CopyBackScreenToScreen` **után** hívandó, mert közvetlenül a képernyőre ír.)
2. **Csempetérkép-rajzolás**: a `TileAddr[i]` tömb a csempék bitmap-címeit tartalmazza (`TileImages` + i·`TILE_SIZE`), a ciklus a `LevelMap` elemeit olvassa, `TileImage.Bitmap := TileAddr[tileNr-1]; TileImage.Put()`; az üres mezőt `GE::FillRect(…, GR16_COLOR_DARKBLUE)`, a pók-mezőt kék háttér + a pók-sprite beállítása (`Spiders[SpiderNr]`) pótolja:

```pascal
fori row := 1 to LEVEL_HEIGHT do
begin
    TileImage.X := 0;
    fori col := 1 to LEVEL_WIDTH do
    begin
        tileNr := LevelMap[i];
        case tileNr offpage of
            TILE_EMPTY    : GE::FillRect(TileImage.X, TileImage.Y, TILE_WIDTH, TILE_HEIGHT, GE::GR16_COLOR_DARKBLUE); // sötétkék színű csempe kirakása
            TILE_SPIDER    : begin
                      // sötétkék színű csempe kirakása
                                      GE::FillRect(TileImage.X, TileImage.Y, TILE_WIDTH, TILE_HEIGHT, GE::GR16_COLOR_DARKBLUE);
                                      // a pók ellenfél kezdő beállítása abba a pozícióba, ahol a pók cseme sorszáma (TILE_SPIDER) van a csempetérképen
                                            Spiders[SpiderNr].Visible := True;
                                              Spiders[SpiderNr].X := TileImage.X+2;
                                            Spiders[SpiderNr].Y := TileImage.Y;
                                            Spiders[SpiderNr].SetPosition();
                                            Spiders[SpiderNr].Direction := DOWN;
                                            Spiders[SpiderNr].Counter := 0;
                                            idx := i+LEVEL_WIDTH;
                                            tileNr := LevelMap[idx];
                                            while (tileNr = 0) do
                                            begin
                                                Spiders[SpiderNr].Counter += TILE_HEIGHT;
                                                idx += LEVEL_WIDTH;
                                                tileNr := LevelMap[idx];
                                            end;
                                            Spiders[SpiderNr].Timer := Spiders[SpiderNr].Counter; // ennyi pixelnyit fog mozogni le-fel a pók
                                            inc (SpiderNr);
                                          end;
              else
           begin
               // a tileNr-nek megfelelő sorszámú csempe kirakása a képernyőre
               TileImage.Bitmap := TileAddr[tileNr-1];
          TileImage.Put();
    end; // case
    TileImage.X := TileImage.X + TILE_WIDTH; // TileImage.X-et egy csempeszélességgel növeljük
    Inc (i);
    end; /* for col */
    TileImage.Y := TileImage.Y + TILE_HEIGHT; // TileImage.Y-t egy csempemagasággal növeljük
end; /* for row */
```

3. **Sprite-ok, csoportok, ütközés**: `Spiders[i].Init(#SpiderBitmap, 0, 0, True); Spiders[i].GroupNr := SPIDER_GROUP;` majd `JimmySprite.CollidedWith(SPIDER_GROUP)`; a játékos `Init(#JimmyRightAnim, 24, 48, True)` + `InitAnimation(4, 1)`. A pókok a `pointer of GE::Sprite` + `Spider += GE::SPRITE_CLASS_SIZE` mintával bejárt tömbben vannak.
4. **Esés-fizika**: a `JimmySprite.Timer` számolja az esés idejét; `MoveDownBy2` (1–2. lépés), `MoveDownBy4` (3–5.), majd 2×`MoveDownBy4` – az esés gyorsul; a `JimmyMapYStep` 16 pixelnél csempét lép:

```pascal
procedure JimmyFallControl;
begin
    // tileUnder-be kiolvassuk, hogy éppen milyen csempe van Jimmy alatt
    case JimmySprite.Direction of
        RIGHT:begin
                        if (JimmyMapXStep < 6) then
                            tileUnder := JimmyMapPos[LEVEL_WIDTH] // LEVEL_WIDTH: egy csempesorral lentebb
                        else
                          tileUnder := JimmyMapPos[LEVEL_WIDTH+1]; // LEVEL_WIDTH+1: egy csempesorral lentebb + 1 byte-tal jobbra
                    end;
        LEFT:    tileUnder  := JimmyMapPos[LEVEL_WIDTH]; // LEVEL_WIDTH: egy csempesorral lentebb
    end; /* case */

    if (tileUnder = TILE_EMPTY or tileUnder >= TILE_MUSHROOM) then
    begin
        // ha Jimmy alatt nem szilárd talaj csempe van, akkor esik lefelé
        // a Timer-el számoljuk, hogy mióta esik, és a szerint gyorsítjuk a zuhanását
        Inc(JimmySprite.Timer);
        if (JimmySprite.Timer >= 1 and JimmySprite.Timer <= 2) then
      begin
            JimmySprite.MoveDownBy2(); // 2 pixelenként zuhan
            JimmyMapYStep += 2;
        end
        else
        if (JimmySprite.Timer >= 3 and JimmySprite.Timer <= 5) then
        begin
            JimmySprite.MoveDownBy4(); // 4 pixelenként zuhan
            JimmyMapYStep += 4;
      end
      else
      begin
          JimmySprite.MoveDownBy4(); // 2*4 pixelenként zuhan
          JimmySprite.MoveDownBy4();
            JimmyMapYStep += 8;
      end;
      // ha 16 pixelnyit zuhant, akkor függölegesen az alatta levő csempére került
        if (JimmyMapYStep = 16) then
        begin
            JimmyMapYStep := 0;                     // JimmyMapYStep-t 0-ra állítjuk, hogy számolni tudjuk, mikor kerül ismét egy csmpével lentebb
            JimmyMapPos   += LEVEL_WIDTH; // JimmyMapPos-t egy csempesorral lentebb pozícionáljuk
        end;
    end
    else
    begin
        JimmySprite.State := WALKING; // ha Jimmy alatt szilárd talaj csempe van, akkor zuhanásból járásra váltjuk át az állapotát
        /* Digi hang lejátszás mellett a hagyomásnyos TVC hang nem műküdik jól!
        // A földet érés hangeffekt lejátszása:
        PlayFallDawn();
        */
        // A földet érés digi hang lejátszása
        GE::PlayDigiSound(#FallEndSFX);
    end;
end; /* JimmyFallControl */
```

5. **Digitalizált hang**: `GE::DigiSoundOn(GE::DIGI_FREQ_4_KHZ)` a főciklus előtt, `GE::PlayDigiSound(#FallSFX)`, `GE::IsDigiSoundPlaying()`. A kódban kommentelt `PlaySFX`/`SFXRecord`-os „klasszikus” hangeffektrendszer mellett ez áll: **„Digi hang lejátszás mellett a hagyományos TVC hang nem működik jól!”** (a komment szó szerint). A címképernyő zenéje (2 szólam, `MusicChannel1/2`, `MUSIC_DURATION = 6`) a normál hangot használja, a `DigiSoundOn` **előtt**.
6. **Botkormány**: `GE::GetJoysticks; GE::Joystick(1, GE::JOY_RIGHT)`; a kerettel jelzi az ütközést (`GE::SetBorder(GE::BORDER_RED)` / `BORDER_GRAY`).
7. **Pókfonal**: lefelé `GE::VBytesLine(Spider.Position-(8*GE::SCREEN_WIDTH)+2, 8, 43)` + `GE::CopyBackScreenRectFromPosToScreen(…)` (csak a változott téglalap másolódik a képernyőre).

**Helyi megjegyzések (⚠ 4.1–4.4).** A `SpiderMaskedBitmap : incbin("resources/images/Spider+Mask.bin")` fájl nincs a mappában; a `Fall.sfx` komment-mérete (1478 B) nem egyezik a tényleges 998 B-tal; a `tileNext = TILE_EMPTY or tileNext >= TILE_MUSHROOM` típusú zárójel nélküli feltételek értelmezése a TRSE operátor-precedenciáján múlik.

---

### 2.7 GameEngineDemo – a Game Engine 7 bemutatója (TRSE + GE 2024-05-02)

**Cél és építés.** `Olvass_el.txt`: „A TRSE Rascalhoz készült Game Engine demó programja … Hozz létre egy új projektet a TRSE alatt és másold bele a fájlokat. A **2024. május 2-i** Game Engine szükséges … A `units/TVC` mappa tartalmát a `trse/units/TVC` mappába másold.” A mappában: `gedemo.ras` (Bery, 2024. május 2.), `units/TVC/GE.tru`, `assets/*` (sprite-ok, hang), `gedemo.cas`.

**Memóriafigyelmeztetés (szó szerint a readme-ben és a `gedemo.ras` fejlécében).** A program mérete betöltés után „majdnem eléri a 2. memórialap kezdőcímét (32768 / `$8000`), ahova a VIDEORAM kerül belapozásra”; ha a program hosszabb lesz, a `$7FFF` fölé eső rész kilapozódik az `Init()` belapozásakor. A `GameEngine_8KHz.SFX` digi hang (2961 B) kivételével nyerhető hely; fordítás után az „Assembled file size” **nem haladhatja meg a 26 129 bájtot**. (Lásd [TRSE 6.5]: a VRAM csak a 2. lapra lapozható.)

**A menü (`Menu`)**: az `1`–`7` gombok indítják a demókat; mindegyik `SPACE`/`ESC`-re tér vissza a menübe (`DrawMenuScreen`: G4 mód, karakterkészlet kitömörítése `256`-ra, paletta, `ResetSpriteList`):

| Gomb | Eljárás | Mit mutat | GE-elemek |
|---|---|---|---|
| 1 | `GameEngineIntro` | „GAME ENGINE” betűk pattognak; **digi hang** (8 kHz, 2×4 bit/bájt) | `DigiSoundOn(DIGI_FREQ_8_KHZ, DIGI_TYPE_2x4BIT)`, `PlayDigiSound`, `Is2x4bitDigiSoundPlaying`, `PutAllSprites` |
| 2 | `SpriteDemo` | maszkolt sprite-ok egymást átfedve (golyók, R2D2, repülő) | `RenderAllSprites`, `Image.Put`, `SaveAllSpritesBackground` |
| 3 | `SpriteFastDraw` | `Draw` és `FastDraw` sebessége (kék/piros kerettel) | `Sprite.Draw`, `Sprite.FastDraw`, `RestoreBackground`, `UpdateLastPos` |
| 4 | `ImageTrick` | sprite/image „eltűnés–előtűnés” a `Height` változtatásával | `Image.Height`, `MoveUp/MoveDown`, `GE::Delay` |
| 5 | `SpriteShowHide` | 8 labda, a piros `Hide`/`Show` RETURN-re | `Sprite.Show/Hide`, `MoveRight/MoveDownBy4` |
| 6 | `ImagePutRect` | vízszintes „scroll” egy 128 B széles táj-képpel | `Image.PutRect`, `GE::SetGraphMode` felezett képernyővel |
| 7 | `HardwareScroll` | **függőleges hardveres scroll**, 6 képernyőnyi csempetérkép | `SetScreenLines(220)`, `SetVerticalSyncPos(63)`, `ScrollDown(True)`, `RenderScrollSprites` |

**Adatformátumok (az `assets/` méretekből és a kódból).**
- Sprite-ok: 3 bájtos fejléc (típus, szélesség, magasság) + adat ([TRSE 6.4]); a maszkolt sprite adata **maszk+kép** páros: `PrinceSprite.bin` = 253 B = 3 + 5 B × 25 × 2 (a kódkomment: „5 byte x 25 pixel (maszkolt)”).
- Betű-sprite-ok (`G/A/M/E/N/I.bin`, 36 B = 3 + 3 × 11) – `LETTER_WIDTH = 3`, `LETTER_HEIGHT = 11`.
- Image-ek (fejléc nélkül): `Table.bin` 300 B = 12 × 25; `Surface.bin` 1280 B = 128 × 10; `Tiles.bin` 2944 B = 23 csempe × (8 × 16 = 128 B).
- Karakterkészletek: `CharSet_GR16.bin` (118 B × 6 sor, G16), `CharSet_GR4_Hu.zx7` (G4, tömörítve; kitömörítve 206 B × 10 sor: SPACE–Z + a–z + ÁÉÍÓÖŐÚÜŰ + áéíóöőúüű, 1 karakter 2 B × 10 pixel; **mindig újra** ki kell tömöríteni a `256` címre, mert ott a sprite-háttérpuffer is van).
- `GameEngine_8KHz.SFX` (2961 B): 8 kHz, **2×4 bit / bájt** digi hang.

**TVC-technikák – kiemelve.**

1. **Függőleges hardveres scroll** (a 7. demó). A kódban: a képernyő 220 soros (hogy a sprite-ok a tetején se villogjanak), a függőleges szinkronpozíciót középre állítják; minden képkockában `WaitForSync` → `ScrollDown(True)` (a scroll **mindig a `WaitForSync` után és a sprite-ok kirakása előtt**) → `RenderScrollSprites` → a pálya következő 4 pixelsorának kirakása a VRAM „hátuljába”:

```pascal
GE::SetScreenLines(220);          // 220 sorosra állítjuk a képernyőt, hogy a képernyő tetején se villogjanak a sprite-ok
GE::SetVerticalSyncPos(63);       // középre állítjuk a 220 soros képernyőt, hogy alul és felül is hasonló méretű legyen a keret
GE::SetRasterInterruptPos(200);         // raszter-megszakítás pozíciójának beállítása
```

```pascal
while (not GE::Pressed(GE::KEY_SPACE) and not GE::Pressed(GE::KEY_ESC)) offpage do
begin
GE::WaitForSync(); // várakozás a képfrissítésre
GE::ScrollDown(True); // hardware scroll lefelé - a srcoll mindig a WaitForSync után és a sprite-ok kirakása előtt legyen!
GE::RenderScrollSprites(); // a repülő sprite-ok kirakása
PutTileMap4Lines(); // A pálya következő 4 pixelsorának kirakása a VIDEORAM utolsó 4 sorába - ezt fogja majd a következő scroll behozni felül a képernyőre
```

   A `GE::ScrollDown` a GE-nek az `Axis`-mappában lévő (2026-os) változatában a **CRTC képkezdő címét 64-gyel csökkenti** (= 4 pixelsor), kezeli a körbefordulást (`res 4,H`: 64 logikai sor × 64), átírja a cursor-megszakítás helyét is, és a sprite-pozíciókat is léptetheti ([ASM 4.7.2]; ez a `GE.tru`-ban olvasható):

```z80-asm
;// decrement the CRTC_ScreenOffset
  ld  HL,(GE_CRTC_ScreenOffset)
ld  BC,$ffc0                  ;// -> -64 (64 is the CRTC line width in bytes)
add HL,BC                     ;// CRTC_ScreenOffset -= 64
res 4,H                       ;// handle overflow (64 ligical lines * 64 chars = 4096)
ld (GE_CRTC_ScreenOffset),HL  ;// store the new value of CRTC_ScreenOffset
;// set screen start by CRTC
ld  A,12                      ;// 12: CRTC port to screen start high
out (GE_CRTC_REG_PORT),A            ;// selecting Register #12 of the CRTC
ld  A,H
out (GE_CRTC_DATA_PORT),A     ;// sending the screen start address high value to the CRTC data port
ld  A,13                      ;// 13: CRTC port to screen start high
out (GE_CRTC_REG_PORT),A      ;// selecting Register #13 of the CRTC
ld  A,L
out (GE_CRTC_DATA_PORT),A     ;// sending the screen start address low value to the CRTC data port
;// set the cursor-interrupt position
```

   A csempetérkép **hátulról előre** halad (`TileMapIndex` az utolsó elemtől); egy csempe 16 sor, a scroll 4 soros, ezért egy csempesor 4 scroll-lépésenként újul (`TileLine`, `NextTiles[8]` – a következő csempék 4 soros szeleteinek címei):

```pascal
procedure PutTileMap4Lines();
var
    col, tileNr : byte;
begin
    if (TileLine = 0) then
    begin
    // a következő csempesor beállítása a NextTiles tömbbe
        for col := 0 to TILE_COLS do
        begin
          tileNr := TileMap[TileMapIndex];
        bitmapMemAddr := TilesAddr[tileNr] + ((TILE_HEIGHT-4)*TILE_WIDTH); // csempén belül az utolsó 4 sor kezdőcíme
        NextTiles[col] := bitmapMemAddr;
      Dec (TileMapIndex);
    end;
        TileLine := TILE_HEIGHT; // ismét egy egész csepe kirakását kezdjük meg
    Dec(TileMapRow);
    if (TileMapRow = 0) then
    begin
        // A TileMap elejére értünk, kezdjük újra a végéről
            TileMapIndex := (TILE_ROW_COUNT*TILE_COLS)-1;
            TileMapRow   := TILE_ROW_COUNT; // az utolsó sortól kezdünk
    end;
    end;
    // A következő 4 pixelsor kirakása az aktuális csempesorból a VIDEORAM utolsó 4 sorába
    TileImage.X := 56;
  TileImage.Y -= 4; // a scroll miatt 4 pixelsorral fentebb kerül az Y pozíció
  for col := 0 to TILE_COLS do
  begin
      bitmapMemAddr := NextTiles[col];
    TileImage.Bitmap := bitmapMemAddr;
      TileImage.Put();
      TileImage.X := TileImage.X - TILE_WIDTH; // TileImage.X-et egy csempeszélességgel csökkentjük
      // a csempén belül 4 pixelsorral fentebbi memóriacím kiszámolása a következő kirakáshoz
    bitmapMemAddr -= (4*TILE_WIDTH);
    NextTiles[col] := bitmapMemAddr;
  end;
  TileLine -= 4; // újabb 4 pixelsort kiraktunk, így ennyivel csökkentjük, hogy még mennyi van hátra az aktuális csempesorból
end; /* PutTileMap4Lines */
```

2. **Vízszintes „scroll” hardver nélkül (6. demó)**: a 128 bájt széles táj-image-ből mindig 64 bájtot (1 képernyőszélességet) rak ki, de **minden ciklusban 1 bájttal arrébbról kezdve** (`Image.PutRect(XOfs, 0, Width, Height)`), a végén egy második image-példány kezdi az elejétől, 1 bájttal szélesebben – így körbe-scrollozódó táj lesz. (Komment: kb. 60 pixel magas image fér egy képernyőfrissítésbe.) A képernyő két feléhez **videómódot vált** a raszter-IT-vel (felül G16 a tájjal és a repülővel, alul G4 a szöveggel), mint az `OsztottKep`-ben: `SetRasterInterruptPos(105)` + `SetGraphMode(GRAPHICS4)`.
3. **`Sprite.Draw` és `FastDraw` összehasonlítása a kerettel** (3. demó): a `Draw`-t kék, a `FastDraw`-t piros keretszín jelzi (a kép szélén látszó sáv magassága a futási idő); a szöveg: „A piros sáv 4 szövegsornyi, a kék nagyobb. Digi hang lejátszása mellett a FastDraw nem használható!” – a `FastDraw` az `SP`-t használja és tiltja az IT-t ([TRSE 6.4]).
4. **Sprite- és Image-trükk (4. demó)**: a sprite `Height`-ját csökkentve és az Y-t növelve a sprite „elsüllyed”, az image `Height`-jának növelésével „kiemelkedik” – nincs külön vágó rutin, csak a magasság-mező módosítása.
5. **Menü-mód**: `GE::SetGraphMode(GE::Graphics4)` (csak módváltás, nem töröl), `GE::ClearScreen(0)`, `GE::SetPalette(n, GE::PALETTE_…)`.

**Helyi megjegyzések.** A `Table.bin` kommentje „12 byte x 20 pixel”, a tényleges méret 12 × 25 (300 B) – a kódban `TABLE_HEIGHT = 25` (⚠ 4.4). A `gedemo.ras` fejléc dátuma `2024. majus 2.`, az `AIpics` az „2024-05-03”-i GE-t hívja – eltérő verziócímkék (4.3).


---

### 2.8 Arena2024 – aréna-játék saját TRSE-unittal (Orosz Olivér)

**Cél.** Az `info.txt` szerint: „ARÉNA 2024. Készült a 2024 december végén. Alapja a 2021-es FOGO játék volt (még BASIC nyelven íródott). Nyelv: Pascal, némi assembly betéttel. Fejlesztő eszköz: TRSE (Turbo Rascal Syntax Error v 0.17.42).” Egy 32×30 mezős pályán a játékos (joystick) bónuszokat gyűjt, kerüli (vagy bombával semmisíti meg) az ellenfeleket; egy pálya akkor teljesül, ha az összes bónusz felvéve. Billentyűk (info.txt): `R` = az aktuális pálya újrakezdése, `Q` = kilépés a főképernyőre; „meg a kódban van még egy…” – a kód szerint az `L` gomb pályát ugrik (tesztfunkció, `jatekmod:=6`).

**Építés.** A TRSE-be az `ARENA2024.RAS` töltendő, majd *PROJECT → BUILD* (vagy *RUN*, ha be van állítva az emulátor). A `TVC_ALAP2B.TRU` a játék által használt unit (eljárásgyűjtemény). Itt nem a `GE`-t használja, hanem a saját `TVC_alapunit2B` egységét.

**Fájlok és formátumok (info.txt + kód).**

| Fájl | Méret | Tartalom |
|---|---|---|
| `CAR2.BIN` | 1024 B | karakterkészlet: **128 karakter × 8 bájt** (1 bit/pixel, 8×8) |
| `OGRA.BIN` | 512 B | **32 db 8×8 pixeles, 4 színű kép**, egy kép 16 bájt (2 bájt széles sor × 8 sor) |
| `OMAP1–4.BIN` | 960 B | egy pálya **32×30 mező, 1 bájt = 1 mező** |

A mezőértékek (a kód kommentje): `0` üres, `1` fal, `2` ellenfél, `3` főszereplő (4 lehetséges indulóhely közül 1 marad), `4` felvehető dolog, `5` bomba, `6` robbanás, `7` véletlenszerű fal, `8` piros kő (halál-effekt), `9` zöld kő (győzelem-effekt), `10/11/12` plusz ellenfél a 2./3./4. nehézségi szinten. Az `info.txt` megengedi, hogy a grafikát/pályát „bármivel” szerkesszék, vagy a tömböt a kódba írják számokkal – a címnek ekkor egyeznie kell a BIN-fájl címével.

**Memóriatérkép (a kódból).** A BIN-fájlokat a fordító **fix címekre** teszi (`incbin("fájl", cím)`), a futó pálya egy külön területen van:

```pascal
   @define GRAPOZ 21840   // 32x16 byte
   KEPDATA:incbin("OGRA.BIN",@GRAPOZ);

   // PÁLYA mérete 32x30=960 byte
   @define MAPPOZ1 18000   // 960 byte
   MAPDATA1:incbin("OMAP1.BIN",@MAPPOZ1);
   @define MAPPOZ2 18960   // 960 byte
   MAPDATA2:incbin("OMAP2.BIN",@MAPPOZ2);
   @define MAPPOZ3 19920   // 960 byte
   MAPDATA3:incbin("OMAP3.BIN",@MAPPOZ3);
   @define MAPPOZ4 20880   // 960 byte
   MAPDATA4:incbin("OMAP4.BIN",@MAPPOZ4);
//   28416-ig tartanak a pálya adatok
```

A **működő pálya másolata a `31000`-es címen** áll (`pom:=31000`; a mezőcím `31000 + y·32 + x`); a pályaváltáskor a négy alappálya egyike kerül ide (`CASE L of 0:pr:=#MAPDATA1 …`, `L := (palya-1)&3`), a `szint := (palya-1) SHR 2` a nehézségi szint (több ellenfél jelenik meg).

**Szerkezet.** Az `jatekmod` változó az állapotgép: `2` főképernyő (`programresz_FOKEPERNYO`), `3` új pálya indítása (`programresz_INITGAME`), `4` játék (`programresz_GAME`), `5` vesztés (`…GAME_OVER_1`), `6` nyerés (`…GAME_OVER_2`). A főprogram:

```pascal
begin

 TVC_alapunit2B::init_Graphics(1); // video mód beállítása
 TVC_alapunit2B::set_Vmemory32768;
 TVC_alapunit2B::init_4colors(64,80,68,84);

 TVC_alapunit2B::kepkocka:=0;
 // megszakítás játssza le a hangeffekteket
 TVC_alapunit2B::megszakitas_init;

 jatekmod:=2; // főképernyővel indul a játék

 // egy végtelen ciklusban fut a játék magja
   while (1=1) do
     begin

     // sebesség visszafogása
     while (TVC_alapunit2B::kepkocka<2) do  begin end;
     TVC_alapunit2B::kepkocka:=0;
/*
      // ez is egy változat a sebesség visszafogására
      asm("
       halt  // sebesség korlátozása
       ");
*/
     CASE jatekmod of
         2:programresz_FOKEPERNYO; // főképernyő
         3:programresz_INITGAME; // új játék kezdése
         4:programresz_GAME; // maga a játék
         5:programresz_GAME_OVER_1;// pálya vége : vesztés
         6:programresz_GAME_OVER_2;// pálya vége : nyerés
     end;

     end;
end.
```

- A `kepkocka` számlálót a saját IT növeli; a főciklus megvárja, hogy ≥ 2 legyen (lásd lent: egy képkockánként egyszer nő), vagyis **a játéklogika két képkockánként (≈ 25 Hz) fut** (a kódból levezetve). Alternatívaként egy kikommentezett `halt`-os változat is szerepel.
- Az ellenfelek (max. 50, `jx,jy,jm,ja : array[50]`) csak akkor lépnek, ha a játékos már lépett (`lep=1`), és csak minden második fázisban (`ja[sprite]:=1-ja[sprite]`); a mozgás iránya a játékoshoz képest: előbb függőlegesen (`cy>fy` fel / `cy<fy` le), majd vízszintesen; a mezőkön ütközést a `pom[…]` értékek döntik el. A bomba robbanása `BOMBADATA` (11×11-es „gyűrűs” minta: a számok a távolság-fázist adják) alapján 4+4 lépésben kerül kirajzolásra és törlésre (`robbantas(R1,R2,R3)`).
- A **pontszám 8 számjegy, 4 bájton BCD-ben** (`pont : array[] of byte`; a felső 4 bit az egyik, az alsó 4 bit a másik számjegy); az összeadás kézzel, számjegyenként történik (`PONT_pluszpont`), pl. a bónusz 10 pont (`pontx[3]:=16`, azaz BCD „10”):

```pascal
procedure PONT_pluszpont;
begin
 // egyes
 a:=pont[3]&15+pontx[3]&15;
 if a>9 then begin a:=a-10; b:=1; end else b:=0;
 pont[3]:=pont[3]&240+a&15;
 // tizes
```

**TVC-technikák – a `TVC_alapunit2B` unitból.**

1. **Videómód, lapozás, paletta**: `init_Graphics(1)` = `RST 30H / DB 4` (VMODE, G4); `set_Vmemory32768` = `LD A,$90 / LD ($3),A / OUT ($2),A` (U0,U1,VID,U3); `init_4colors(64,80,68,84)` a 60H–63H paletta-portokra ír: a 0. szín `64` (BLACK2), 1.: `80` (zöld), 2.: `68` (vörös), 3.: `84` (sárga) – a [ASM 4.4] táblázat szerint:

```pascal
procedure set_Vmemory32768; // U0, U1, VID, U3
begin
   asm("
   ld A,$90 // video kiosztás értéke
   ld ($3),A
   out ($2),A
    ");
end;
// csak a RAM látszik minden lapon
procedure set_RAM32768; // U0, U1, U2, U3
begin
   asm("
   ld A,$B0 //
   ld ($3),A
   out ($2),A
    ");
end;

// bekapcsoljuk a kívánt video módot
// (2)=128x240/16   (1)=256x240/4   (0)=512x240/2
procedure init_Graphics(param1:global byte);
begin
   asm("
    LD   A,[TVC_alapunit2B_param1] // video mód 0,1,2
    LD C,A
    RST  $30
    db $4
    ");
end;
// ---   4 szin beallitasa ------------------------------
// csak 4 színű módban van értelme
procedure init_4colors(param1,param2,param3,param4:global byte);
begin
  asm("
         ld    A,[TVC_alapunit2B_param1]        // 4 szin beallitasa
         out    ($60),A
         ld    A,[TVC_alapunit2B_param2]
         out    ($61),A
         ld    A,[TVC_alapunit2B_param3]
         out    ($62),A
         ld    A,[TVC_alapunit2B_param4]
         out    ($63),A
  ");
end;
// ---------------------------------------------
// SPACE lenyomására majd felengedésére vár
```

2. **VRAM-címzés**: `szamol_kepernyo_ertek(X bájt, Y pixel)` = `32768 + X + Y·64` (a `Y·64` hat `SLA/RL` lépéssel). Egy mező 2 bájt × 8 sor: `rak_hatter_2x8` ismétlődően másol (`kepernyo[0]:=forras[0]; kepernyo[1]:=forras[1]; kepernyo += 64`), a mező címe `#KEPDATA + kép·16`.
3. **8×8-as betűk G4-ben** (`putimage_a8x8_color3`): a `CAR2.BIN` 1 bit/pixeles sorát úgy bővíti 2 bájtra, hogy minden pixel a **3. színű** legyen (a felső/alsó 4 bitet duplázza: `SRL`×4, `SLA`×4, `OR`); a szöveg-konvertáló (`SZOVEG_konvertal`) PC-ékezetes kódokat és saját `|`, `¤`, `ß` előtagos jelöléseket fordít a 128 karakteres készlet kódjaira (a unit kommentjében leírt táblázat).
4. **Saját megszakításkezelő** – a legfontosabb rész. A `megszakitas_init` a `$0038` címre **`JP` utasítást ír** (`ld (HL),195` + cím), ezzel a ROM-IT helyett a saját rutin fut ([ASM 7]). A rutin **minden megszakításnál váltogat** (`GrMode := (GrMode+1) AND 1`): az egyik ág (`GrMode = 1`) a képkocka-számlálót (`kepkocka`) növeli, és a következő megszakítás helyét a képernyő közepe felé (`1919-46`) állítja át; a másik ág (`GrMode = 0`, címke `IT_SET_GRAPHICS2`) a hangot játssza, a billentyűmátrixot olvassa, és a megszakítás helyét a 239. sor végére (`3839`) állítja vissza. Így **képkockánként két megszakítás** van, mindkét ág egyszer fut (a kódból levezetve; a kikommentezett sorok a videómód-váltás maradványai):

```pascal
procedure megszakitas_eljaras;
begin
 asm("
//MEGSZAKITAS_START
    push    AF // használt regiszterek mentése
    push    BC
    push    DE
    push    HL
    out    ($7),A // megszakitas vegrehajtva jelzes
    //
    ld    A,(TVC_alapunit2B_GrMode) // GrMode:=(GrMode+1)AND 1
    inc    A
    and    1
    ld    (TVC_alapunit2B_GrMode),A
    jp    Z, IT_SET_GRAPHICS2

    //
    //    GrMode=1
    //
    // uj képkocka rajzolható jelzés, kepkocka:=kepkocka+1;
    ld A,(TVC_alapunit2B_kepkocka)
    inc A
//    ld C,1
//    add A,C
    ld (TVC_alapunit2B_kepkocka),A

    // keretszín beállítása
    ld A,0
    out ($0),A

//    ld    B,2 // 2=16 színű mód, 1=4 színű mód, 0=2 színű mód
//    ld    A,($0B13)
//    and    128+64+32+16+8+4
//    or    B
//    ld    ($0B13),A
//    out    ($6),A

    ld    HL,1919-46 //átállítása a 119. sor végére
    ld    A,14
    out    ($70),A
    ld    A,H
    out    ($71),A
    ld    A,15
    out    ($70),A
    ld    A,L
    out    ($71),A
    jp    CURSOR_IT_END  // megszakitas vege

   // 2 színű mód beállítása
IT_SET_GRAPHICS2
    //
    //    GrMode=0
    //
//    ld    B,0 // 0
//    ld    A,($0B13)
//    and    128+64+32+16+8+4
//    or    B
//    ld    ($0B13),A
//    out    ($6),A

    // --------------------------------------------
    // HANG eljátszás
    CALL TVC_alapunit2B_megszakitas_zene_lejatszas1

    // keretszín beállítása
    ld A,0 // 2
    out ($0),A
    // --------------------------------------------
    // billentyűzet kezelése
    ld A,($0B11)
    and $F0
    ld C,A

    ld HL,$0B51
    PUSH HL
    POP IY
    ld B,10
ugras_billentyu
    ld A,C
    out ($03),A
    in A,($58)
    cpl
    ld (HL),A
    inc C
    inc HL
    DJNZ ugras_billentyu
    // ----------------------------------------------

    ld    HL,3839 // 239. sor vége
    ld    A,14
    out    ($70),A
    ld    A,H
    out    ($71),A
    ld    A,15
    out    ($70),A
    ld    A,L
    out    ($71),A


CURSOR_IT_END    // megszakítás vége

    pop    HL // kilépéskor visszatöltés
    pop    DE
    pop    BC
    pop    AF
    ei
 ");
end;
```

```pascal
procedure megszakitas_init;
begin
 SOUND_ON();
 //
asm("
  di    // megszakítások tiltása
  ld  HL,$0038
  ld (HL),195        //; 195 -> JP mnemonic
  inc HL
  ld  BC,TVC_alapunit2B_megszakitas_eljaras //a megszakítás nevű eljárás címét betöltjük
  ld (HL),C
  inc HL
  ld (HL),B //    ; 0038H címen: JP CURSOR_IT_HANDLER
  ei        //    ; megszakítások engedélyezése
 ");
end;
```

   - A `$0B11` (port 3 tükre) felső 4 bitjét megtartva a 10 sort `OUT ($03),C` / `IN A,($58)` / `CPL` sorrendben beolvassa a `$0B51…$0B5A` (2897…2906) tömbbe – **ugyanúgy, mint a ROM-IT** ([ASM 6.1, 6.3]). A játék ezt a tömböt olvassa (`mj := 2897`; `mj[2]&128` = R, `mj[2]&64` = Q, `mj[8]&2/4/32/64` = joystick fel/le/jobb/bal; a bitkiosztás a [ASM 6.3] szerint).
   - A megszakítás-kérés nyugtázása a `OUT ($7),A`; a regiszterek közül az `AF,BC,DE,HL` mentődik, az **`IY` nem** (a billentyű-ciklus `IY`-t használ; ⚠ 4.4).
   - A megszakítás helyét a CRTC R14/R15 regiszterekbe írt érték adja (`ld HL,3839` = a 239. sor vége; a másik ágban `1919-46`, a komment szerint „a 119. sor végére” – ⚠ 4.4).
   - A **2 csatornás zene/hangeffekt** a `megszakitas_zene_lejatszas1`-ben: egy 8 bites „hangbájt”ból (`soundErtek`) a rutin 12 bites PITCH-et épít (`E = ((A&15)<<4)|15`, `D = (A&240)>>4`, a kódból levezetve: PITCH = bájt·16 + 15; a `255` → 4095 = szünet); a hangeffektek (`hangeffekt_1/2/3` a főprogramban) egy `soundtomb3` tömböt töltenek (0 = vége) és a `soundciim2`/`soundTempo2` változókkal a 2. csatornát indítják.
5. **Várakozás SPACE-re** a mátrix `2904` (= `$0B58`, 7. sor) bájtjával: `cp 32` (a teljes sor-bájtot hasonlítja, tehát más gomb egyidejű lenyomásakor nem egyezik) lenyomásra, majd felengedésre (`HALT`-tal).

**Helyi megjegyzések.** A `jatekmod:=3` után a pálya másolása „lassú módszer, lehetne sokkal gyorsabban is” (a komment). A mátrixot közvetlenül olvasó kód a `joystick`-állapotot **bitmaszkkal** teszi próbára (`(mj[8]&2)>0`), tehát a diagonális vagy egyszerre lenyomott irányok is feldolgozódnak.

---

### 2.9 Axis – lopakodó játék, 10 szektor (BerySoft, TRSE + GE 2026-01-31)

**Cél.** Az `Axis-info.txt` szerint: „AXIS – VIDEOTON TV-Computer (TVC) játék. Készült: 2024. november–december. Fejlesztő: BerySoft (Bery aka Bertók Zsolt). Kiadás: 2024.12.26. – a 2024-es TVC játékfejlesztő versenyre kiadott verzió. Verzió: 2025.02.15. – egy szimpla, befejezetlen zene került a címkép alá és néhány plusz komment a forráskódba.” Egy bányász-kolónia, Alien-univerzum: a játékos a teherdokkig jut, kerülve a xenomorphokat; az ajtók kulcskártyákkal nyithatók (SPACE vagy joystick TŰZ nyit/zár), a vezérlés joystick (a kódban `GE::JOY1_*`, `KEY_SPACE`, `KEY_RET`). 10 pálya (`LAST_LEVEL = 10`), 5 élet (`PLAYER_LIVES = 5`), max. 4 Alien pályánként.

**Építés** (Axis-info.txt): az `Axis.ras` mellé kell másolni az **`axis` mappát** a tartalmával (a tömörített `.zx7` mellett a tömörítetlen `.bin`/`.sfx` változatok csak akkor kellenek, ha nincs azonos nevű `.zx7`); a `unit/GE.tru` a `trse\units\TVC\` mappába. A `Gfx/`, `Sprites/`, `Tiles/`, `Wav/` mappák „csak érdekességképpen” vannak mellékelve (miből készültek a grafikák és a digi hangok). A TRSE-oktatósorozat 16–19. része az Axis készítéséről szól.

**Fájlok.** `Axis.ras` (1654 sor), `Axis-info.txt`, `Axis.cas` (41 498 B); `axis/` – a fordításhoz szükséges bináris adatok (lásd lent); `unit/GE.tru` (2026-01-31); `Gfx/AxisTitle.bmp`, `CharSet.bmp`, `Dokk.bmp`, `Teher urhajo dokk belso.jpg`; `Sprites/` (Alien{Up,Down,Left,Right}{1,2}, Player{Up,Down,Left,Right}{1–3}, PlayerDead, PlayerLives, GrayDoorV1–5, RedDoorH1–5, RedDoorV1–5, WhiteDoorH1–5, WhiteDoorV1–5, GrayKey, RedKey, WhiteKey – mind `.bmp`); `Tiles/Tile00–Tile40.bmp` (41 db); `Wav/` (AlienScream, AlienVoice, DeadCry, Open, OpenDoor4kHz, PickUp, PickUp4kHz, blip `.wav`, `AlienVoice-48kHz.ogg`, `DeadCry-48kHz.wav`).

**Adatformátumok.**
- **Csempe**: 4 bájt × 16 pixel (G4: 16×16 pixel), `TILE_SIZE = 64`; a `Tiles.bin` (2112 B) = **33** csempe (a 41 BMP-ből a 8. csempétől kezdődően vannak benne a rajzolt csempék: a 0–7. sorszámú „jelölő” csempék – padló, kulcsok, nyitott ajtók, Alien-induló – nem rajzolódnak; a kódból levezetve).
- **Pálya**: `15 × 13 = 195` bájt/szektor, `LevelMaps : array[] of byte` (10 szektor egymás után, ≈ 2 kB). Az értékek: `0` padló, `1/2` piros/fehér kulcs helye, `4/5` nyitott piros/fehér ajtó, `7` Alien-induló, `8` kijárat, `9` bejárat, `10…` fal-csempék, `30/33/36/39` zárt ajtók (függ. piros / függ. szürke-fehér / vízsz. piros / vízsz. szürke-fehér).
- **Sprite-ok**: 3 bájtos fejléc (típus, szélesség, magasság) + az animációs fázisok egymás után (pl. `PlayerUp.bin` 171 B = 3 + 3 fázis × 4 × 14); ennek megfelelően `ResetAnimation(#PlayerDownAnim+3)` – a `+3` a fejléc átlépése ([TRSE 6.4]). A `PlayerDead.bin` (56 B), `PlayerLives.bin` (22 B), a kulcsok (21 B = 3+2×9) a fejléc nélküli/fejléces változatok; a játékos „halott” sprite-ja fejléc nélkül, közvetlenül a `PlayerSprite.Data`-ba kerül.
- **Karakterkészlet**: `CharSetHu` – 206 B × 10 sor, SPACE–Z + a–z + ékezetes betűk (kitömörítve 2060 B, tömörítve 576 B); 1 karakter 2 bájt × 10 pixel. A magyar betűk TVC-kódjai (komment): á=144, é=145, í=146, ó=147, ö=148, ő=149, ú=150, ü=151, ű=152 (a stringekben `"Az AXIS b",144,"ny",144,"szkol",147,…`).
- **Digi hangok** (6 db): **4 bites, 4 kHz-es** minták, a `.SFX`/`.sfx` fájlok (tömörítve `…SFX.zx7`), kicsomagolt méretük: Blip 904, PickUp 616, OpenDoor 2760, AlienScream 4128, AlienVoice 3704, DeadCry 3492 bájt (összesen ≈ 15 kB).
- **Zene**: `MusicChannel1/2` = 157 elemű PITCH-tömbök (4095 = szünet, `9999` = vég), `MUSIC_DURATION = 12`; a címkép alatt szól (az Axis-info szerint „egy szimpla, befejezetlen zene”, 626 B).

**Méretek (Axis-info.txt):** 29 kB grafika, 15 kB digitális hangeffekt, 13 kB programkód, 2 kB pályatérkép, 626 B zene, pár száz bájt szöveg.

**TVC-technikák – a memória-zsonglőrködés (ez az Axis legtanulságosabb része).** A szerző szerint fejlesztés vége felé „elég szűkös kezdett lenni a memória”, ezért sok minden tömörítve van tárolva, és csak a szükséges pillanatban csomagolja ki:

1. **Fix címre fordított tömörített adatok az `$8000` fölött, kicsomagolás az U3-ba.** A `incbin` második paramétere a **memóriacímet** adja; a hangeffektek `ZX7` adatai `32768…`-tól vannak (azaz a VRAM-lap fölött), ezért csak `MEM_FULL_64K` alatt elérhetők; kitömörítési céljuk az U3 (`49152…`):

```pascal
BlipSfxZX7          : incbin("axis/BlipSfx.zx7");       // mérete: 479 byte; kitömörítve: 904 byte
BlipSFX             : integer = 4240; // erre a memóriacímre lesz kitömörítve, (4240: a Stack alsó memóriaterülete, a WhiteDoorHorizontalAnim után)
  PickUpSfxZX7           : incbin("axis/PickUpSFX.zx7", 32768);       // mérete:  263 byte; kitömörítve:  616 byte
  PickUpSFX              : integer = 49152; // erre a memóriacímre lesz kitömörítve
  OpenDoorSfxZX7         : incbin("axis/OpenDoorSFX.zx7", 33031);    // mérete: 1560 byte; kitömörítve: 2760 byte
  OpenDoorSFX                   : integer = 49768;
  AlienScreamSfxZX7      : incbin("axis/AlienScreamSFX.zx7", 34591);    // mérete: 2460 byte; kitömörítve: 4128 byte
  AlienScreamSFX             : integer = 52528;
  AlienVoiceSfxZX7       : incbin("axis/AlienVoiceSFX.zx7", 37051);    // mérete: 799 byte; kitömörítve: 3704 byte
  AlienVoiceSFX               : integer = 56656;
  DeadCrySfxZX7            : incbin("axis/DeadCrySFX.zx7", 37850);    // mérete: 1434 byte; kitömörítve: 3492 byte
  DeadCrySFX                 : integer = 60360; // kitömörítve 63852-ig tart
```

   Az összeadás ellenőrizhető: pl. `PickUp` 32768+263 = 33031 = az `OpenDoor` kezdete; `PickUpSFX = 49152`, +616 = 49768 = `OpenDoorSFX` stb.; a `DeadCrySFX` „kitömörítve 63852-ig tart”, utána az ajtó-animációk (`RedDoorVerticalAnim` 63852, `WhiteDoorVerticalAnim` 64295, `RedDoorHorizontalAnim` 64738).

2. **Ugyanarra a területre felváltva kitömörített adatok.** A `$0100…` (256–2815, 2560 B) az ASCII-képernyő + az átdefiniálható karakterek memóriája, amit a GE alapból a sprite-háttérpufferekhez használna; mivel az Axis nem használ háttérmentést, ide kerül **váltva** a karakterkészlet (2060 B) és a csempe-bitmapek (2112 B) – mert szöveget írni és pályát rajzolni nem kell egyszerre. Emiatt a `LevelInit` minden pályaváltáskor újra kitömöríti a karakterkészletet, rajzolás előtt pedig a csempéket:

```pascal
procedure DecompressData(pDoorAnimsOnly : boolean);
begin
  // Tömörített adatok kitömörítése
  GE::SetMemory(GE::MEM_FULL_64K);    // belapozzuk a teljes 64k RAM-ot
  if (not pDoorAnimsOnly) then // ha nem csak az ajtó animációkat kell újra kitömöríteni
  begin
      // csempék
      GE::ZX7Decompress(#TileBitmapsZX7, TileBitmapsAddr);
      // Hangeffektek
      GE::ZX7Decompress(#BlipSfxZX7, BlipSFX);
        GE::ZX7Decompress(#PickUpSfxZX7, PickUpSFX);
        GE::ZX7Decompress(#OpenDoorSfxZX7, OpenDoorSFX);
        GE::ZX7Decompress(#AlienScreamSfxZX7, AlienScreamSFX);
        GE::ZX7Decompress(#AlienVoiceSfxZX7, AlienVoiceSFX);
        GE::ZX7Decompress(#DeadCrySfxZX7, DeadCrySFX);
    end;
    // Ajtó animációk
    GE::ZX7Decompress(#RedDoorVerticalAnimZX7,   RedDoorVerticalAnim);
    GE::ZX7Decompress(#RedDoorHorizontalAnimZX7, RedDoorHorizontalAnim);
    GE::ZX7Decompress(#WhiteDoorVerticalAnimZX7, WhiteDoorVerticalAnim);
    GE::ZX7Decompress(#WhiteDoorHorizontalAnimZX7, WhiteDoorHorizontalAnim);
end; /* DecompressData */
```

3. **A magnó-munkaterület és a BASIC-területek újrahasznosítása** (a GE-unit memóriatérképe szerint szabadon használhatók [TRSE 6.4]): az Alien-sprite tömb (`Aliens : integer at 3056` – a magnó munkaterülete, 600 B; 4 × 39 B = 156 B kell), a `TileAddr : array[TILE_COUNT] of integer at 5804` (66 B, BASIC munkaterület), az aktuális szektor másolata `LevelMap … at 6344` (195 B; a forráskomment: „BASIC változó és munkaterület”, a GE-unit szerint itt a `List` osztály objektumainak területe, szabad, ha a `List` nincs használatban). Az utolsó fehér vízszintes ajtó-animáció a **veremterület alsó részére** (`3756`, a rendszerverem 2 kB-os, 3756-tól induló tartományának alja) kerül, a `BlipSFX` a `4240` címre. Az Axis-info szerint ezek mind a „biztosan nem használt” területek.
4. **A címkép: 225 soros, az U3-ba tömörítve, onnan a VRAM-ba másolva** (14 400 B kitömörítve, 8709 B tömörítve; „csak 225 soros, nem 240”):

```pascal
procedure PutTitleScreen();
begin
    // Címképernyő kitömörítése a legfelső 16 kbyte-ra
    GE::SetMemory(GE::MEM_FULL_64K);    // belapozzuk a teljes 64k RAM-ot
    GE::ZX7Decompress(#AxisTitleZX7, GE::BACK_SCREEN_ADDR); // a címkép kicsomagolása a 3. memórialapra, azaz a legfelső 16k-ra
  // Címképernyő kirakása
  GE::SetMemory(GE::MEM_48K_VID);     // belapozzuk a VIDEORAM-ot a 2. lapra, a másik 3x16k-s lapon RAM lesz
  GE::FillRect(0, 230, GE::SCREEN_WIDTH, 10, GE::GR4_COLOR0); // alsó 10 pixelsorban levő szöveg törlése
  GE::MemCopy(GE::BACK_SCREEN_ADDR, GE::SCREEN_ADDR, 225*64);  // kép kimásolása a 3. memórialapról a videoram-ba, azaz a képernyőpre
  GE::SetPalette(3, GE::PALETTE_RED); // a 3. palettaszínre a piros beállítása amiatt, ha a győzelmi képernyőről kerül ide a program futása, mert ott sötétpirosra van állítva
end; /* PutTitleScreen */
```

   A kép kimásolása után a helyére a digi hangeffekteket és az ajtó-animációkat tömörítik ki az U3-ra (a „címkép → digi hang” hiba története lent).
5. **Csempetérkép-rajzolás és Alien-inicializálás**: a `LevelInit` a szektor 195 bájtját átmásolja a `LevelMap`-be (`GE::MemCopy(LevelPtr, #LevelMap, LEVEL_SIZE)`), majd soronként kirajzolja: a fal/kijárat csempéket a `TileAddr[tileNr-TILE_EXIT]` címről (`TileImage.Put`), a többi mezőre padlószínt (`GR4_COLOR1`) tesz, és a jelölő csempék helyén (kulcs, Alien, bejárat) a sprite-okat állítja be. A játékos a bejárat (9) alatti mezőn indul:

```pascal
    if ((row = 1) and (tileNr = TILE_ENTRY)) then // ha LevelMap első sorában egy bejárat csempét raknánk éppen ki
    begin
        // a Játékos kezdőpozíciójának beállítása
          PlayerSprite.State             := STATE_LIVE;
          PlayerSprite.Direction     := DOWN;
          PlayerSprite.Timer             := PLAYER_STEP_DELAY;
          PlayerSprite.X                     := TileImage.X;
          PlayerSprite.Y                     := TileImage.Y + TILE_HEIGHT; // bejárat TILE alá egy sorral
          PlayerSprite.SetPosition();
          PlayerSprite.ResetAnimation(#PlayerDownAnim+3);
          PlayerTileXStep    := 0;
          PlayerTileYStep := 0;
          PlayerMapPos         := #LevelMap + i + LEVEL_WIDTH; // a bejárat TILE alá egy csempesorral (LEVEL_WIDTH)
    end;
    // a tileNr-nek megfelelő sorszámú csempe kirakása a képernyőre
    if (tileNr >= TILE_FIRST_WALL or tileNr = TILE_EXIT) then
    begin
        // egy pálya csempe kirakása
        TileImage.Bitmap := TileAddr[tileNr-TILE_EXIT]; // a TILE_FIRST_WALL csempétől vannak letárolva a bitmapek, azért 5-öt levonunk a tileNr értékéből
      TileImage.Put();
end
else
begin
  GE::FillRect(TileImage.X, TileImage.Y, TILE_WIDTH, TILE_HEIGHT, GE::GR4_COLOR1);
  KeyCardSprPtr := 0;
```

6. **Mozgás a csempetérképen**: a játékos 8 pixeles lépésekben halad (vízszintesen `MoveRightBy2` = 2 bájt = 8 pixel G4-ben, függőlegesen `MoveUpBy8`/`MoveDownBy8`), a `PlayerTileXStep`/`YStep` számolja, hol tart a 16 pixeles csempén belül; a következő csempét a `PlayerMapPos` pointerrel (`PlayerMapPos[1]`, `[LEVEL_WIDTH]`, …) olvassa:

```pascal
procedure PlayerStepRight();
begin
    if PlayerTileXStep = 0 then
        PlayerNextTile := PlayerMapPos[1]
    else
      PlayerNextTile := TILE_FLOOR;
    PlayerSprite.Animation();
    if (PlayerNextTile < TILE_FIRST_WALL) then
    begin
        if PlayerSprite.AnimPhaseNr = 1 then
      begin
        PlayerSprite.MoveRightBy2;
            PlayerTileXStep += 2;
            if (PlayerTileXStep = TILE_WIDTH) then
            begin
                PlayerTileXStep := 0;
                Inc(PlayerMapPos);
            end;
        end;
  end;
end; /* PlayerStepRight */
```

7. **Alienek** (a `GE::Sprite` tömbje a `Aliens` címen, `Alien += GE::SPRITE_CLASS_SIZE` bejárással): négy irányba 4 pixelsoronként/1 bájtonként lépnek; a csempe végén (`Counter > 4`) döntenek: `AlienAttack` (ha a játékossal **egy sorban/oszlopban** állnak és szabad az út, `STATE_ATTACK` – az Axis-info szerint „rálát a játékosra”, és üldözi, amíg a játékos el nem fordul), különben `AlienRandomTurn` (véletlen elfordulás folyosókon). A térképen az Alien a `TILE_ALIEN` értékkel jelöli magát; az alatta lévő csempe kódját az `Alien.Timer` őrzi:

```pascal
Inc(Alien.Counter); // csempén belül lépésszámlálót növeljük
if (Alien.Counter > 4) then // ha elért a csempe végéhez (4 pixelenként lép, így a 4. lépésre a 16 pixel méretű csempe végén van)
begin
    AlienAttack(); // az Alien elindul a játékos felé, ha egy vonalban van vele
    if (Alien.State <> STATE_ATTACK) then
        AlienRandomTurn();
    if (Alien.Direction = AlienLastDirection) then // ha nem fordul el másfelé
    begin
        // az Alien átlépett a követkető csempére
        Alien.Counter := 1;
        // Ha nincs előtte akadály, akkor az Alien pozícióját bejegyezzük a csempetérképen, és előtte letöröljük az előző pozícióból
        if (GetAlienNextTile() < TILE_ALIEN) then // ha nincs sem fal, sem másik Alien előtte
        begin
            mapPos := AlienMapPos[AlienNr];
            mapPos[0] := Alien.Timer; // Alien törlése a LevelMap-ről a korábbi pozíciójában (Alien.Timer-ben van eltárolva az alatta levő csempe kódja - ez a nyitott ajtók miatt kell, különben lehetne TILE_FLOOR-al törölni)
            // AlienMapPos[AlienNr] beállítása az irány szerinti új csempetérkép pozícióba
            case Alien.Direction of
                UP    :    AlienMapPos[AlienNr] -= LEVEL_WIDTH;
                RIGHT :    Inc(AlienMapPos[AlienNr]);
                DOWN  :    AlienMapPos[AlienNr] += LEVEL_WIDTH;
                LEFT  :    Dec(AlienMapPos[AlienNr]);
            end; // case Alien.Direction
            mapPos := AlienMapPos[AlienNr];
            Alien.Timer := mapPos[0]; // Az Alien alatt levő csempe eltárolása a később visszaállításhoz
            mapPos[0] := TILE_ALIEN; // Alien elhelyezése a LevelMap-re az új pozíciójában
        end;
    end
    else
        Alien.Counter := 4; // ha elfordult, akkor még a csempe végén áll
end; // if (Alien.Counter > 4)
```

   Az Axis-info a kapcsolódó hibát így írja le: az Alienek áthaladva a korábbi pozíciójukat a *padló* csempe sorszámával „törölték” – így letörölték a nyitott ajtót jelző csempét is, és emiatt nem lehetett becsukni egy korábban kinyitott ajtót; a javítás „2 utasítás”: az `Alien.Timer` tárolja az alatta lévő csempét. (A forrásban ma már a javított változat szerepel.)
8. **Ütközés és sprite-kirakás**: `PlayerSprite.CollidedWith(ALIEN_GROUP)`, a kulcskártyáknál `KEY_CARD_GROUP`; a ciklus `GE::WaitForDigiSoundSync()` (a digi hang miatt a `WaitForSync` helyett) → `GE::PutAllSprites()` → `ClearPrevPosOfAliens` → `CheckTheAlienChaughtThePlayer`. A sprite-ok **háttérmentés nélküliek** (`Init(…, False)`), a lemaradó sávot a kód explicit törli `GE::FillRectAtPos(…, GR4_COLOR1)`-gyel:

```pascal
procedure RenderSprites();
begin
    GE::WaitForDigiSoundSync();                // várakozás a függőleges szinkronra, amit a digihang lejátszás miatti hnagmegszakítás miatt egy speciális eljárás old meg
    GE::PutAllSprites();                       // az összes sprite kirakzolása
    ClearPrevPosOfAliens();                        // Alienek sprite-darabok letörlése az előző pozíciójukból
    CheckTheAlienChaughtThePlayer();    // ellenőrzés, hogy valamelyik pályán levő Alien elkapta-e a játékost
    // TESZT változó kiírás:
    // GE::ByteToStr(PlayerTileYStep);
    // GE::WriteText(0, 0, #GE_NumStr);
end; /* RenderSprites */


begin
    GameInit(); // a játék előkészítése
    while (true) do
    begin
        InitNewGame();     // új játék inicializálása
        ShowTitleScreen(); // címkép kirakása
        // Játék ciklus
        while (not GameOver and not WonGame) do // addig tart, amíg nem vesztette el vagy nem nyerte meg a játékos
        begin
            LevelInit(); // pálya előkészítése
            // A játék főciklusa egy pályán belül
            while (not LevelDone and PlayerSprite.State <> STATE_DEAD) do // amíg nincs a szint teljesítve és a játékos nem halott
            begin
                RenderSprites();
                PlayerControl();
                AlienControl();
                DoorControl();
            end;
            if LevelDone then
            begin
                if LevelNr = LAST_LEVEL then
                    WinningTheGame() // a játékos megnyerte a játékot
                else
                begin
          // Következő pálya
                    Inc(LevelNr);
                    LevelPtr += LEVEL_SIZE; // LevelPtr a kövekező szintre mutat
                end;
            end
            else
            begin
                if GameOver then
                  ShowGameOverScreen(); // az összes életét elvesztette a játékos -> játék vége
            end;
        end; // while (not GameOver and not WonGame)
    end; //while (true)
end.
```

9. **Digi hang**: `GE::DigiSoundOn(GE::DIGI_FREQ_4_KHZ, GE::DIGI_TYPE_1x4BIT)` + `GE::PlayDigiSound(cím)`, várakozás `GE::IsDigiSoundPlaying()`-gel; a digi hang alatt a cursor-IT helyett a hangmegszakítás fut ([TRSE 6.4]).
10. **Színek**: G4, paletta: fekete, szürke (padló), fehér, piros; a történet-képernyőn a 2. szín zöldre, a győzelmi képen a 3. sötétvörösre váltva (`GE::SetPalette`).

**A címkép → digi hang hiba története** (Axis-info, szó szerint összefoglalva): a címképet az U3-ba tömörítik ki; kimásolás után a helyére a digi hang-effekteket és ajtó-animációkat. Ha a játékos nyer, a digi hang-lejátszó a háttérben még fut, és arra a bájtra mutat, amely a „digi hang vége” jelzés; amikor a címképet újra kitömörítik ide, az **felülírja ezt a bájtot**, és a lejátszó „elkezdi lejátszani a címképet”. Erre figyelni kellett.

**Helyi megjegyzések (⚠ 4.4).** A `AlienDownAnim` stb. fejléces animációs halmazok; a kód néhány kommentje elavult (a csempe-index `tileNr-TILE_EXIT` = −8, a komment „5-öt levonunk”); a `WhiteDoorHorizontalAnimZX7` kommentje „NINCS tömörítve”, miközben `ZX7Decompress`-sel kerül kicsomagolásra; az Axis-info „34 féle képdarab”-ot említ, a kódban `TILE_COUNT = 33`.


---

### 2.10 Fuss! – oldalra scrollozó futójáték assemblyben (BerySoft, 2019–2020)

**Cél.** Fejléc: „FUSS! – Videoton TV-Computer game by Zsolt Bertók – (c) BerySoft, 2019-2020. Fejlesztési idő: november 29, 2019 – január 29., 2020 … Az idő kb. 60%-a a rajzolásra ment el, 20%-a zenekészítésre, a maradék volt a játék programozása. Verzió: 2020. január 29.” Cselekmény (a forrás szövegéből): egy halálos vírus miatt menekülők torlaszolta városból csak úgy lehet kijutni, ha a játékos a háztetőkre fut és **fut**: épületről épületre ugrik; ha két épület közé lép vagy falnak ütközik, lezuhan (GAME OVER); ha a város végére ér, győz. A megtett táv méterben, rekorddal.

**Építés (olvass ell.txt).** „A játék a **TVC Studio**val készült, így annak az assembly szintaxisával kompatibilis. A forrás áttekinthetőségére kihasználtam a TVC Studio region kezelését, amiket a `;{` jelek nyitnak és a `;}` jelek zárnak.” A `Fuss.tvcasm`-ban az `INCBIN` hivatkozások a mappa fájljaira mutatnak: `CHARSET.BIN`, `CITY_TILES.ZX7`, `PLAYERSPRITES.ZX7`, `CITYMAP.ZX7`, `MEGTETT_TAV_IMG.ZX7`, `JUMP_MAN1_IMG.ZX7`, `JUMP_MAN2_IMG.ZX7`, `COVER_CITY_IMG.ZX7` (a mappában ugyanezek kisbetűs/vegyes nevű változatai vannak; Windows alatt ez nem számít, más rendszeren ⚠ 4.1). A `zx7/zx7.exe` a tömörítő (nem futtattam). A kész játék: `Fuss!.cas`.

**Felépítés.** A fájl egy BASIC-fejléccel indul, majd `JP INIT`; a további régiók: konstansok, változók, `Init`, főképernyő (`MAIN_SCREEN`), történet (`STORY_SCREEN`), `START_GAME`/`GAME_LOOP`, játékos (mozgás/ugrás/futás/rajzolás/hátter-visszaállítás/zuhanás), `SCROLL`, `CHECK_GAME_OVER`, pause, győzelem, game over, számlálók, saját megszakításkezelő, grafikai segédrutinok, zene/hang, segédek (`NUM_TO_STR`, `ZX7_DECOMPRESS`), adatok. A kezdet:

```z80-asm
ORG 6639  ; TVC programok kezdőcíme
;{BASIC Header
DB $0F,$0A,$0,$DD  ; "10 PRINT" - basic token
DB ' USR'  ; " USR"
DB $96  ; "("
DB '6659'  ; "6659"
DB $95,$FF  ; ")"
DB 0,0,0,0,0  ; így 20 byte a BASIC header, a kód pedig 6659-nél ($1A03) kezdődik
;}

JP INIT  ; <- 6659 ($1A03) memóriacím (a BASIC header ezt hívja meg a "10 PRINT USR(6659)" utasítással)
     JUMP_TO_GAME_ITERRUPT JP GAME_INTERRUPT  ; SET_GAME_INTERRUPT ezt az utasítást másolja a rendszer megszakítás elejére, átirányítva ezzel a saját megszakításra azt
```

(A BASIC-sor: `10 PRINT USR(6659)`; 4+4+1+4+2 = 15 bájt a sor + 5 nulla = 20 bájt, a kód 6659-nél (`$1A03`) kezdődik – [ASM 9.2].)

**Adat- és grafikaformátumok.**
- **Csempék**: 16×20 pixel, **8 × 20 bájt** (G16), `TILE_SIZE = 160`; 104 csempe = 16 640 B, ZX7-tömörítve 3286 B (`City_Tiles.zx7`). A csempe-sorszámok `< 30` háttér (ég, felhő, óriásplakát, híd), **`≥ 30` épület** (`FIRST_BUILDING_TILE_NR = 30`) – a játékos ezekre léphet.
- **Városi térkép**: `480 × 12` bájt = 5760 B (`CityMap.zx7`, tömörítve 1919 B); egy „sor” a térképben egy 12 csempe magas **oszlop** a képernyőn, egy képernyő 8 ilyen oszlop ([a forráskomment]).
- **Játékos-sprite**: 4 B × 20 sor; 6 futásfázis × (kép + maszk) = 960 B (`PlayerSprites.zx7`, 277 B); a `PLAYER_BACKGROUND_ADDR` puffer menti a háttér-bájtokat.
- **Betűk**: `CharSet.bin` 630 B = 35 betű (A–Z + ékezetesek), egymás mellett, 70×9 bájt (a kód kommentje: „betűnként 8x10 pixel -> 280x9 pixel, 70x9 byte”). A számok (`NUMBERS_IMG`, 0–9, 2×10 bájt), a „Megtett táv” (`Megtett_tav_img.zx7`), a címkép-elemek (`Cover_*_img`, `COVER_BERYSOFT_IMG`, `CONTROL_START_IMG`, `REKORD_IMG`, `METER_IMG`) a `.tvcasm`-ben `DB` sorokként vagy `zx7` fájlként.
- **Zene**: `MUSIC_DATA` (Clubbed to death – Matrix), `MENU_MUSIC_DATA` (Iron Man 3 Theme) `DB` sorokban: **1. szólam PITCH (2 B, kis bájt elöl), 2. szólam PITCH (2 B), DURATION (1 B)** ismétlődően, a vég a `4095,4095,0` (a `DURATION = 0` jelzi a zene végét). A `Music/*.tvcz` (975 és 725 B) a zenék különálló fájlformátuma; a `.tvcasm` ezeket nem hivatkozza, a formátum nincs leírva (⚠ 4.1). A `Gfx/` mappában PSD és BMP forrásképek (sprite-ok, csempék, címlap, szín-referencia `TVC-szinek.bmp`).

**TVC-technikák.**

1. **Az adatok az U3-ba másolva, mert a VRAM-lap kitakarja őket.** Az `INIT` teljes 64K RAM-ot lapoz be (`CALL SET_64K_RAM`, `$B0`), majd a térképet, a címképet, a játékos-sprite-okat és a kis képeket **az utolsó 16 kB-ra** (`$C000…`) tömöríti ki/másolja (az `LDIR` és a `ZX7_DECOMPRESS`), mert a rendes helyük a `$8000–$BFFF` sávra esik, amit a VRAM belapozása kitakar. A cím-konstansok egymásra épülnek; a komment szerint az összesen 16 358 bájt → 26 bájt marad az utolsó 16K-ból:

```z80-asm
;{Image konstansok
     U3_PAGE_START_ADDR EQU 49152
     CITY_IMG_HI_ADDR EQU 49152
     CITY_IMG_SIZE EQU 64*111  ; 7104 bytes
     CITY_TWOTOWER_HI_ADDR EQU CITY_IMG_HI_ADDR+CITY_IMG_SIZE
     CITY_TWO_TOWER_IMG_SIZE EQU 6*17  ; 102 bytes
     JUMP_MAN_TOP_IMG_HI_ADDR EQU CITY_TWOTOWER_HI_ADDR+CITY_TWO_TOWER_IMG_SIZE
     JUMPING_MAN_TOP_SIZE EQU 11*35  ; 385 bytes
     JUMP_MAN_BOT_IMG_HI_ADDR EQU JUMP_MAN_TOP_IMG_HI_ADDR+JUMPING_MAN_TOP_SIZE
```

```z80-asm
     CITY_MAP_ADDR EQU REKORD_IMG_HI_ADDR+REKORD_IMG_SIZE
     CITY_MAP_SIZE EQU 480*12  ; 5760 bytes
                                             ; Összesen: 16 358 byte -> 26 byte maradt a legfelső 16K-ból
     CITY_TILES_ZX7_SIZE EQU 3286
```

   A csempéket a komment szerint „betömörített változatban felmásolják, hogy az eredeti címre lehessen majd kicsomagolni”; a readme szerint egyes adatok **saját magukra** tömörülnek ki, felülírva az utánuk következő, de már átmásolt tömörített adatokat:

```z80-asm
; City Tiles betömörített változat felmásolása, hogy az eredeti címre lehessen majd kicsomagolni
LD HL,CITY_TILE_IMAGES
LD DE,49151-CITY_TILES_ZX7_SIZE
LD BC,CITY_TILES_ZX7_SIZE
LDIR
; a felmásolt City Tiles tömörített adat kitömörítése az eredeti címre
LD HL,49151-CITY_TILES_ZX7_SIZE  ; forrás ZX7 tömörített adat címe
LD DE,CITY_TILE_IMAGES  ; kitömörítési hely címe
CALL ZX7_DECOMPRESS  ; kitömörítés
;}
```

2. **Vízszintes scroll a CRTC képkezdő címével** (readme: „a képernyő kezdőcímét egy byte-al eltolom minden képkockában”). A `CRTC_SCREEN_OFFSET` (0…4095) minden képkockában 1-gyel nő (a `RES 4,H` a 4096-os túlcsordulást nullázza: 64 logikai sor × 64 oszlop), a `HALT` a képszinkron, majd R12/R13 és a cursor-IT pozíciója (R14/R15) is eltolódik:

```z80-asm
;{ A képernyő scrollozása
     SCRL_DO_SCROLL LD HL,(CRTC_SCREEN_OFFSET)  ; Scroll előkészítése -> HL = CRTC_SCREEN_OFFSET változó értéke
INC HL  ; 1 byte-al eltoljuk a képernyő kezdetét
RES 4,H  ; ha HL elérné a 4096-os (64 logikai sor * 64 oszlop = 4096) értéket, akkor ezzel nullázzuk
LD (CRTC_SCREEN_OFFSET),HL
HALT  ; megvárjuk, hogy érkezzen egy cursor-megszakítás, hogy a képfrissítéssel szinkronban scrollozzunk, ettől lesz szép "úszós" a scroll
     SCRL_SET_CRTC CALL SET_CRTC_SCROLL  ; beállítjuk CRTC 6845-el a képernyő új kezdőpozícióját, amit HL regiszterben adunk át
CALL SET_CURSOR_IT_POS  ; cursor-megszakítás pozíciójának eltolása a képernyő eltolással megegyezően
;}
```

```z80-asm
;{SET_CRTC_SCROLL
; CRTC képernyő megjelenítés kezdőcímének beállítása.
; Paraméter: HL = screen_offset. 0-4095 közötti értéke lehet, mert a CRTC képernyő 64 logikai karaktersorból áll, a sorok pedig 64 karakterből, így 64*64 = 4096
     SET_CRTC_SCROLL LD A,CRTC_SCREEN_START_HI
OUT (CRTC_REG_PORT),A  ; CRTC 12. regiszter (képernyő kezdőcím felső byte) kiválasztása
LD A,H
OUT (CRTC_DATA_PORT),A  ; VRAM megjelenítés kezdőcím felső byte kiküldése a portra
LD A,CRTC_SCREEN_START_LO
OUT (CRTC_REG_PORT),A  ; CRTC 13. regiszter (képernyő kezdőcím alsó byte) kiválasztása
LD A,L
OUT (CRTC_DATA_PORT),A  ; VRAM megjelenítés kezdőcím alsó byte kiküldése a portra
RET
;}

;{SET_CURSOR_IT_POS
; cursor-megszakítás címének beállítása
     SET_CURSOR_IT_POS LD HL,(CRTC_SCREEN_OFFSET)  ; HL: 0 - 4095 (ha elérni a 4096-ot, akkor nullázzuk)
LD DE,2623  ; a cursor-interrupt pozíció eredeti értéke. Számolása: (Sor DIV 4) * 64 + 63 (original: 3262)
ADD HL,DE  ; a képernyő eltolással megnövelt érték, amit beállítunk az új cursor-interrupt pozícionak
LD A,CRTC_CURSOR_POS_HI
OUT (CRTC_REG_PORT),A  ; cursor pos felső byte regiszter kiválasztása
LD A,H
OUT (CRTC_DATA_PORT),A  ; H-ban levő cursor pos felső byte kiírása
LD A,CRTC_CURSOR_POS_LO
OUT (CRTC_REG_PORT),A  ; cursor pos alsó byte regiszter kiválasztása
LD A,L
OUT (CRTC_DATA_PORT),A  ; az L-ben levő cursor pos alsó byte kiírása
RET
;}

;} // GRAPH FUNCTIONS
```

   Mivel a kezdőcím 1 bájtonként csúszik, a sorok körbe-tolódnak (a `64` bájtos soron belül a kép „elcsúszik”); ezt **a pályakirakó és a sprite-kirakó is kompenzálja** (readme). A jobb szélre minden képkockában **1 bájt (2 pixel) széles csempe-oszlop-szeletet** rajzol (`SCRL_DRAW_PART_TILE_ROW` ciklus: 12 csempe, csempénként 20 bájt), a térképbeli oszlopot 8 lépésenként (`CITY_SUB_OFFSET = TILE_WIDTH`) lépteti (`CITY_OFFSET += SCREEN_V_TILES`); a pálya vége: `CITY_OFFSET` = `22·256 + 32 = 5664 = 472·12` → `GAME_WIN`.
3. **Címkörbefordulás: `RES 6,H`.** A VRAM `$8000–$BFFF`; ha egy címszámítás `$C000` fölé kerül, a 6. bit törlésével visszaesik (`$8000+…`), lefelé átbillenésnél `SET 7,H`. Ez minden helyen szerepel (játékos, scroll-cím, sprite).
4. **Maszkolt sprite kirakása és háttérmentés egy lépésben, `SP`-vel.** A rutin a háttér-bájtot elmenti, `AND maszk`, `OR sprite` – az `SP`-t konstansként (sor-ugrás: `64 − szélesség`) használja, ezért `DI`/`EI` közt fut (az `LD SP,…`-ra a komment: „emiatt a PUSH, POP utasítások használatáról le kell mondanunk, de megéri”) – [ASM 11.3, 11.6]:

```z80-asm
;{PLAYER_SAVE_BG_AND_DRAW
; játékos sprite hátterének elmentése és a sprite maszkolt kirakása egy lépésben
     PLAYER_SAVE_BG_AND_DRAW LD A,(PLAYER_SCROLL_COUNTER)  ; A = PLAYER_SCROLL_COUNTER
LD (PLAYER_BG_SCROLL_COUNTER),A  ; PLAYER_BG_SCROLL_COUNTER = PLAYER_SCROLL_COUNTER -> a háttér visszaállítás használja majd ezt az értéket
CP SCREEN_WIDTH-PLAYER_SPR_WIDTH+1  ; PLAYER_SCROLL_COUNTER >= 61? - a sprite egy része, vagy egésze már a következő sorban van, azért egy részét vagy az egészet eltolva kell kirakni?
JP NC,PLAYER_SHIFTED_DRAW  ; ha igen, akkor ugrás az eltolt kirakásra
DI  ; megszakítások tiltása, mivel SP-t használjuk, így nagy baj lenne, ha egy megszakítás közbeszólna
LD (SAVE_SP),SP  ; SP regisztert elmentjük, mert használni fogjuk, Persze emiatt a PUSH, POP utasítások használatáról le kell mondanunk, de megéri.
LD SP,SCREEN_WIDTH-PLAYER_SPR_WIDTH  ; SP = (SCREEN_WIDTH - a sprite szélessége byte-okban) - ennyivel kell majd növelnünk HL-t egy sor kirakása után, hogy a következő sor megfelelő pozíciójára mutasson a képernyőn
LD IX,(PLAYER_SPR_ADDR)  ; IX = az aktuális Player sprite címe a memóriában
LD HL,(PLAYER_MASK_ADDR)  ; DE = a sprite maszk címe a memóriában
LD DE,(PLAYER_SCREEN_POS)  ; HL = a sprite aktuális pozíciójának VRAM címe
LD (PLAYER_BG_POS),DE  ; PLAYER_BG_POS = PLAYER_SPR_POS -> a mostani sprite VRAM címre kell majd a hátteret visszarakni
LD BC,PLAYER_BACKGROUND_ADDR  ; BC = a hátterét tartalmazó buffer címe
LD IYH,PLAYER_SPR_HEIGHT  ; IYH = sprite magassága pixelben - ennyi sort kell kirakni, ez lesz a sprite kirakó külső ciklusának számlálója
     PLAYER_DRAW_LOOP LD IYL,PLAYER_SPR_WIDTH  ; IYL = ennyi byte-ot kell kirakni a sprite-ból egy sorba, ez a belső ciklus számlálója
     PLAYER_DRAW_LINE_LOOP LD A,(DE)  ; A = a képernyő aktuális bájtja
LD (BC),A  ; képernyő bájt elmentése a háttér bufferbe
INC BC  ; BC növelése, hogy a következő bájtra mutasson a háttér bufferben
AND (HL)  ; A  = "képernyő bájt" AND "maszk bájt" - kitöröljük a sprite helyét a képernyő bájtban a maszk segítéségével
OR (IX+0)  ; A  OR "sprite bájt" - a sprite bájtot OR művelettel "rákeverjük" az előtörölt képernyő bájtra
LD (DE),A  ; visszatesszük a képernyőpozícióra a "képernyő bájtra rákevert sprite bájtot"
INC DE  ; DE regisztert a következő képernyő bájtra léptetjük
RES 6,D  ; Ha a 6. bit 1, akkor 48K fölé ért a címzés, ezért azt töröljük, így mindig 32K-48K között lesz HL értéke
INC HL  ; HL regisztert következő sprite mask bájtra léptetjük
INC IX  ; IX regisztert a következő sprite bájtra léptetjük
DEC IYL  ; sprite szélesség ciklusszámláló csökkentése
JP NZ,PLAYER_DRAW_LINE_LOOP  ; ha még nem raktuk ki az egész sort, akkor folytassuk a sort a következő bájttal
EX DE,HL  ; DE - HL csere
ADD HL,SP  ; a csere miatt: DE = DE + (SCREEN_WIDTH - sprite szélessége bájtokban) - a következő sor címe a képernyőn
RES 6,H  ; Ha a 6. bit 1, akkor 48K fölé ért a címzés, ezért azt töröljük, így mindig 32K-48K között lesz HL értéke
EX DE,HL  ; DE - HL csere vissza
DEC IYH  ; sprite magasság ciklusszámláló csökkentése
JP NZ,PLAYER_DRAW_LOOP  ; ha még nem raktuk ki a sprite összes sorát, azaz IYH még nem nulla, akkor ugrás a kirakó ciklus elejére
LD SP,(SAVE_SP)  ; SP regiszter visszaállítása az elmentett értékre
EI  ; megszakítások engedélyezése
RET  ; visszatérés a hívóhoz
;}
```

   Ha a sprite a 64 bájtos logikai sor végén túlnyúlik (`PLAYER_SCROLL_COUNTER ≥ 61`), a kirakás **két részre** szakad (`PLAYER_SHIFT_1/2/3_DRAW`: az első 3+1, 2+2, 1+3 oszlop), mert a folytatás a *következő sor elején* van; ennek megfelelően a háttér-visszaállítás is három változatban létezik (`PLAYER_RESTORE_BG_SHIFT1/2/3`):

```z80-asm
;{PLAYER_SHIFTED_DRAW
; játékos sprite hátterének elmentése és a sprite maszkolt kirakása egy lépésben a scroll miatti képernyő eltolodás kezelve
; paraméter: A = PLAYER_SCROLL_COUNTER
     PLAYER_SHIFTED_DRAW LD B,A  ; B = PLAYER_SCROLL_COUNTER
LD A,SCREEN_WIDTH
SUB B  ; A = SCREEN_WIDTH - 1 - PLAYER_SCROLL_COUNTER -> ennyi bájt szélesen mehet a Player sprite normál kirakása
DI
LD (SAVE_SP),SP  ; SP regisztert elmentjük, mert használni fogjuk. Persze emiatt a PUSH, POP utasítások használatáról le kell mondanunk, de megéri
CP 1
JP Z,PLAYER_SHIFT_3_DRAW
CP 2
JP Z,PLAYER_SHIFT_2_DRAW
; itt már A == 3 lehet, akkor pedig a PLAYER_SHIFT_1_DRAW kell
```

5. **Ugrás és zuhanás.** Három fázis (`JUMP_UP`, `JUMP_ON_TOP`, `JUMP_FALL_DOWN`), fázisonként számláló (`JUMP_STEP_COUNT = 8`, csúcson 2); **hosszú ugrás**, ha a gomb a csúcsponton még le van nyomva (`JUMP_BUTTON_IS_UP` hamis → 8 további lépés). Egy lépés = 4 pixelsor (`±4*SCREEN_WIDTH` a képernyőpozíción), a „lábak alatti elem” a `PLAYER_CITY_POS` pointerrel olvasható a térképből, és `CHECK_GAME_OVER` ezt hasonlítja `FIRST_BUILDING_TILE_NR`-hez:

```z80-asm
     PLAYER_JUMP_MOVE_UP LD HL,(PLAYER_SCREEN_POS)
LD BC,-4*SCREEN_WIDTH
ADD HL,BC  ; PLAYER_SCREEN_POS csökkentése 4 sorral
RES 6,H  ; Ha a 6. bit 1, akkor 48K fölé ért a címzés, ezért azt töröljük, így mindig 32K-48K között lesz HL értéke
SET 7,H  ; előfordulhat, hogy a VIDEORAM kezede (32768) alá ugrunk, ezért beállítjuk a 7. bitet (128*256 = 32768), így a VIDEORAM végére felé mutat majd HL
     PLAYER_JUMP_SAVE_POS LD (PLAYER_SCREEN_POS),HL  ; elmentjük az új PLAYER_SCREEN_POS értéket
```

6. **Billentyű/botkormány** a rendszer PICTURE-tömbjéből (`KEYBOARD_0 = 2897 … JOY1_STATE = 2905`; konstansok: `JOY_LEFT = 64`, `JOY_RIGHT = 32`, `JOY_DOWN = 4`, `JOY_UP = 2`, `JOY_FIRE = 8`; billentyűk: SPACE (`KEYBOARD_7`, 32), `Í` (`KEYBOARD_0`, 32), TŰZ, `S` = szünet, `Z` = zene ki/be, joystick fel/le = hangerő, `1`/`2` = 1 vagy 2 csatornás lejátszás). A főképernyő a `AND mask` + `CP mask` mintát használja; a játék közbeni `KEY_CONTROL` néhány tesztje **teljes bájt-egyenlőséget** (`CP KEY_S`, `CP KEY_Z`, `CP JOY_UP`) hasonlít, vagyis csak akkor teljesül, ha az adott sor más gombja nincs lenyomva (a kódból levezetve):

```z80-asm
     KEY_CONTROL LD A,(KEYBOARD_7)  ; a keyboard mátrix 7. sorának lekérdezése a rendszerváltozóból
; ugrás SPACE gombra
AND KEY_SPACE
CP KEY_SPACE  ; SPACE le van nyomva?
JP Z,PLAYER_JUMP  ; SPACE nyomva van, a játékos ugrik
; ugrás Í gombra
LD A,(KEYBOARD_0)
AND KEY_LONG_I
CP KEY_LONG_I  ; a hosszú Í le van nyomva?
JP Z,PLAYER_JUMP  ; igen, a játékos ugrik
; ugrás joystick TŰZ gombra
LD A,(JOY1_STATE)
AND JOY_FIRE
CP JOY_FIRE  ; Joy1 tűzgomb nyomva van?
JP Z,PLAYER_JUMP  ; Joy1 tűzgomb nyomva van, a játékos ugrik
; az (összes) ugrás gomb fel van engedve
LD A,TRUE
LD (JUMP_BUTTON_IS_UP),A  ; JUMP_BUTTON_IS_UP = TRUE -> ugrás gomb fel van engedve
; Szünet gomb kezelése
LD A,(KEYBOARD_4)
CP KEY_S
JP Z,GAME_PAUSE
; zene ki-be gomb
LD A,(KEYBOARD_2)
CP KEY_Z  ; A Z gomb le van nyomva?
JP Z,MUSIC_ON_OFF  ; ha igen, akkor ugrás a zene ki-be kapcsolására
; zene hangerő növelése
LD A,(JOY1_STATE)
CP JOY_UP  ; Joy1 fel gomb nyomva van?
JP Z,MUSIC_VOLUME_UP  ; Joy1 fel nyomva van, növeljük a hangerőt
; zene hangerő csökkentése
LD A,(JOY1_STATE)
CP JOY_DOWN  ; Joy1 le gomb nyomva van?
JP Z,MUSIC_VOLUME_DOWN  ; Joy1 le nyomva van, csökkentjük a hangerőt
RET
;} // KEY_CONTROL
```

7. **Videómód, paletta, szöveg ROM-hívásokkal** (a főképernyőn): `LD C,GRAPHICS4 / RST $30 / DB $4` (VMODE), paletta `RST $30 / DB $C` (PAL, `DE` → 4 bájt: `MAIN_SCREEN_PALETTE DB 85,0,68,21` = fehér, fekete, piros, szürke); a játékhoz `GRAPHICS16`, keret a `BORDER` rendszerváltozón át (`LD (BORDER),A`). A képernyő törlése `RST $30 / DB $5` (CLS). A szövegeket **saját karakterkészlettel**, a `WRITE_TEXT` rutinnal írja ki (`DE` = VRAM-pozíció, `IX` = szöveg, `A` = hossz).
8. **ZX7 kitömörítő**: a forrásba beépített standard Z80 ZX7-rutin (`ZX7_DECOMPRESS` → `DZX7STANDARD`, `COPYBYTELOOPEV`, `MAINLOOPEV`, … – a címkék a szokásos ZX7 „standard” dekóderére utalnak; a forrás szerzőt nem nevez meg). Paraméterek: `HL` = tömörített adat, `DE` = cél:

```z80-asm
;{ZX7_DECOMPRESS
; ZX7 tömörítés kitömörítő rutinja
; paraméter: HL -> ZX7 tömörített adat; DE -> kitömörített adat címe
     ZX7_DECOMPRESS NOP
     DZX7STANDARD LD A,$80
     COPYBYTELOOPEV LDI  ; copy literal byte
     MAINLOOPEV ADD A,A  ; check next bit
JR Z,LOADBITS1  ; no more bits left?
JR C,LENSIZESTARTOD  ; next bit indicates either literal or sequence

     COPYBYTELOOPOD LDI  ; copy literal byte
     MAINLOOPOD ADD A,A  ; check next bit
```

9. **Zene a főciklusból, `HALT`-ra időzítve.** A `PLAY_MUSIC` a `MAIN_SCREEN` és a `GAME_LOOP` minden körében hívódik (a `SCROLL`-ban lévő `HALT` miatt 50 Hz). A hangot a `SOUND_ON`/`SET_SOUND_PITCH`/`SET_VOLUME` állítja a 04H/05H/06H portokon a tükrökkel (`PORT_5_MEM_MIRROR` = 2834, `PORT_6_MEM_MIRROR` = 2835). A két szólam egyetlen hangcsatornán **váltakozik**: a `SOUND_DURATION` páratlan képkockáin az 1., párosakon a 2. szólam hangja szól (`BIT 0,A`); ha a 2. szólamban szünet (`4095`) van, az 1. szólam hangja szól mindkét helyen; hang-lecsengés a 2. szólam képkockáin; a hangok közé opcionálisan 1 képkockányi szünet (`MUSIC_SILENT_AFTER_NOTE`). Az aktuális hang beolvasása:

```z80-asm
JP Z,PLAY_MUSIC_GET_NEXT_NOTE  ; ha nem kell, akkor ugrás a következő hang lejátszására
; 20 ms csönd "lejátszása"
LD A,(IS_SILENT_AFTER_NOTE)
OR A  ; IS_SILENT_AFTER_NOTE == FALSE
JP NZ,PLAY_MUSIC_GET_NEXT_NOTE  ; ha szünet lejátszása volt, akkor ugrunk a következő hang lejátszására
; előbb egy hang utáni szünet jön
LD HL,SILENT_PITCH
LD (SOUND_PITCH_1),HL
LD (SOUND_PITCH_2),HL
CALL SET_SOUND_PITCH  ; szünet "hang" kiadása
LD A,1
LD (SOUND_DURATION),A  ; DURATION = 1
LD (IS_SILENT_AFTER_NOTE),A  ; IS_SILENT_AFTER_NOTE = TRUE -> most egy szünet jön a hang után
RET
; következő hang lejátszása
     PLAY_MUSIC_GET_NEXT_NOTE LD BC,(MUSIC_POS)  ; BC = MUSIC_POS
; 1. csatorna
LD A,(BC)  ; A = 1. csatorna PICTH alsó byte
LD L,A
INC BC
LD A,(BC)  ; A = 1. csatorna PITCH felső byte
LD H,A  ; HL = 1. csatorna PITCH értéke
INC BC
LD (SOUND_PITCH_1),HL
CALL SET_SOUND_PITCH  ; hang kiadása
LD A,(MUSIC_VOLUME)
LD (MUSIC_CURR_VOLUME),A  ; alaphangerő beállítása
CALL SET_VOLUME  ; új hangerő beállítása
; 2. csatorna hangjának kiolvasása
LD A,(MUSIC_CHANNEL2_ON)
CP FALSE  ; Ki van kapcsolva a 2. csatorna? (MUSIC_CHANNEL2_ON == FALSE?)
JP Z,PM_SKIP_2ND_CHANNEL  ; ha igen, akkor a 2. csatorna hangját átugorjuk és oda is az elsőét tesszük
LD A,(BC)  ; A = 2. csatorna PICTH alsó byte
LD L,A
INC BC
LD A,(BC)  ; A = 2. csatorna PITCH felső byte
LD H,A  ; HL = 2. csatorna PITCH értéke
INC BC
; Szünet hang van a 2. csatornán?
CP 15
JP NZ,PLAY_MUSIC_SET_PITCH2
LD A,L
CP 255  ; HL = 4095? (szünet hang?)
JP NZ,PLAY_MUSIC_SET_PITCH2  ; ha nem, akkor letároljuk
LD HL,(SOUND_PITCH_1)  ; ha igen, akkor SOUND_PITCH_2 = SOUND_PITCH_1, hogy ugyanaz szóljon mindkét csatornán, így nem lesz arpeggio-s, tisztán szól majd
JP PLAY_MUSIC_SET_PITCH2
; 2. csatorna hangját átlépjük, mert ki van kapcsolva
     PM_SKIP_2ND_CHANNEL INC BC
INC BC
     PLAY_MUSIC_SET_PITCH2 LD (SOUND_PITCH_2),HL
XOR A
LD (IS_SILENT_AFTER_NOTE),A  ; IS_SILENT_AFTER_NOTE = FALSE -> nem szünet jön a hang után
; duration
LD A,(BC)  ; A = hanghossz értéke (DURATION)
INC BC  ; kiolvasott hanghossz adat átlépése
OR A  ; DURATION == 0?
JP Z,RESTART_MUSIC  ; ha igen, akkor ez a zene vége, ugrunk az újraindításra
LD (SOUND_DURATION),A  ; SOUND_DURATION = A
LD (MUSIC_POS),BC  ; új MUSIC_POS letárolása
```

10. **Zuhanás-hang**: `PLAY_DIVE_SOUND` a PITCH-et lépésenként csökkenti és a hangerőt is (`SOUND_VOLUME − 1`) – „zuhanás” effekt; a 3-2-1 számlálónál a `GAME_START_COUNT_DOWN` a 3208 (A) és 3723 (C) PITCH-et használja.
11. **Saját megszakításkezelő – megírva, de nincs bekötve** (olvass ell.txt: „Bár a forrásban van saját megszakítás-kezelés (`GAME_INTERRUPT`), azt elfelejtettem bekötni (`SET_GAME_INTERRUPT`), így végül nem használja a játék. Funkciója nem volt, csak amiatt tettem bele, mert csak a legszükségesebb dolgok vannak benne, így pár CPU ciklust nyerhettem volna frame-enként.”). A rutin a ROM billentyű-letapogatását másolja; a bekötés a `JP` 3 bájtjának átmásolása a `$0038` helyére lenne:

```z80-asm
;{GAME_INTERRUPT
; saját megszakításkezelő
     GAME_INTERRUPT DI
;{ Interrupt init
PUSH AF  ; save registers
PUSH BC
PUSH DE
PUSH HL
LD A,255
LD (SYS_IT_FLAG),A  ; set IT_FLAG (IT is running)
;}
;{ Reset cursor/sound IT
IN A,(SYS_IT_REQUEST_PORT)  ; get IT source
OUT (SYS_IT_PORT),A
;}
;{ fill keyboard matrix
LD A,(PORT_3_MEM_MIRROR)  ; 0-3 bits: keyboard row select
AND 128+64+32+16  ; clear 0-3 bits
LD C,A
LD HL,KEYBOARD_0  ; Keyboard matrix start address
LD B,10  ; Keyboard matrix length in bytes
     SET_KEYBOARD_MATRIX_LOOP LD A,C
OUT (KEYBOARD_ROW_SELECT_PORT),A  ; select keyboard matrix row
IN A,(KEY_READ_PORT)  ; read keyboard matrix row data
CPL
LD (HL),A  ; copy keyboard matrix row data
INC HL
INC C
DJNZ SET_KEYBOARD_MATRIX_LOOP
;}
;{ Game interrupt
; itt lehetne bármi, amit megszakításból szeretnénk csinálni
;}
;{ Interrupt finalizing
XOR A  ; A = 0
LD (SYS_IT_FLAG),A  ; clear IT_FLAG (IT is not running)
     IT_END POP HL  ; restore registers
POP DE
POP BC
POP AF
EI  ; enable interrupts
;}
RET  ; return
;} // GAME_INTERRUPT

;{SET_GAME_INTERRUPT
; megszakításkezelő átállítása a sajátra
     SET_GAME_INTERRUPT DI  ; disable interrupts
LD HL,JUMP_TO_GAME_ITERRUPT  ; HL -> JUMP_TO_GAME_ITERRUPT
LD DE,SYS_IT_START_ADDR  ; DE -> System Interrupt Handler starting address
LDI  ; copy
LDI  ; 3
LDI  ; bytes (what is the "JP SOUND_INTERRUPT" instruction)
EI  ; enable interrupts
RET
;} // SET_GAME_INTERRUPT
```

   A játék tehát a **ROM-megszakításra** támaszkodik (billentyű-mátrix a `KEYBOARD_*` címeken, keretszín a `BORDER`-ből) – [ASM 7].

**Helyi megjegyzések.** A `SET_CURSOR_IT_POS` (`LD DE,2623`) kommentje „original: 3262”; az alapérték a 4.7 szerint 3839 (lásd ⚠ 4.4). Néhány `LD BC,(kifejezés)` alak szintaktikailag memóriaolvasásnak látszik (⚠ 4.4). Néhány komment elavult (a `P_3NORMAL_DRAW_LOOP` „IYL = 2”, a kód `LD IYL,3`).

---

### 2.11 TVC-DoubleBuffer – dupla pufferelés a CRTC-vel (BerySoft, 2020)

**Cél (a `dbuffer leiras.txt` szerint).** „Ez a kis tesztprogram a dupla bufferes képernyőkezelést valósítja meg **16k VIDEORAM**-mal rendelkező gépeken (TVC 32k és TVC 64k).” Működés: a 256 sort megjeleníteni képes VRAM-ot két, egyenként **128 soros virtuális képernyőnek** kezeli (1. = a VRAM első 128 sora, 2. = a második 128 sor). A CRTC-vel a megjelenített képernyő magasságát 128 sorra állítja és függőlegesen középre igazítja; így egyszerre csak az egyik fél látszik, a másikra rajzolni lehet villogás nélkül; a két virtuális képernyő **a képernyő kezdőcímének átállításával** cserélhető. Építés: `dbuffer.tvcasm` (TVC Studio), kész: `dbuffer.cas` (382 B).

**Szubrutinok (a readme-ből, a kóddal egyezően).**

| Szubrutin | Feladat |
|---|---|
| `INIT` | beállítja a grafikus módot (bármelyikkel működik), megrajzolja a két tesztképernyőt (felül piros kitöltés + „1”, alul zöld + „2”), az 1. virtuális képernyőt aktívvá teszi, majd 128 sorosra állítja a látható képet |
| `EFFECT_LOOP` | főciklus: gombnyomásra váltja a két virtuális képernyőt |
| `SET_SCREEN_1` / `SET_SCREEN_2` | a kezdőcím (R12/R13) a VRAM elejére / a 128. sorra; **a cursor-(raszter-)megszakítás helyét** a 127. / 255. sor végére állítja, nehogy a látható képen kívülre kerüljön – mert akkor soha nem következne be, és a `HALT` végtelen ciklust eredményezne |
| `SET_128_LINES` | a látható képet 128 sorosra és függőlegesen középre állítja (R6, R7) |

A kód:

```z80-asm
;{EFFECT_LOOP
          EFFECT_LOOP HALT
     LD A,(SCREEN_NR)
     CP 1
     JP Z,SCREEN_2
     CALL SET_SCREEN_1
     JP WAIT_FOR_KEY
          SCREEN_2 CALL SET_SCREEN_2
          WAIT_FOR_KEY CALL WAIT_FOR_ANY_KEY
     JP EFFECT_LOOP
;}
```

```z80-asm
                    ;{SET_SCREEN_1
                    ; képernyő kezdőpozíció átállítása CRTC-vel. Látható képernyő: 0-127. sorok
SET_SCREEN_1 LD HL,0  ; VRAM legeleje, azaz a képernyő teteje
                         LD A,CRTC_SCREEN_START_HI
                         OUT (CRTC_REG_PORT),A  ; CRTC 12. regiszter (képernyő kezdőcím felső byte) kiválasztása
                         LD A,H
                         OUT (CRTC_DATA_PORT),A  ; VRAM megjelenítés kezdőcím felső byte kiküldése a portra
                         LD A,CRTC_SCREEN_START_LO
                         OUT (CRTC_REG_PORT),A  ; CRTC 13. regiszter (képernyő kezdőcím alsó byte) kiválasztása
                         LD A,L
                         OUT (CRTC_DATA_PORT),A  ; VRAM megjelenítés kezdőcím alsó byte kiküldése a portra
                    ; cursor-interrupt átállítása az új képernyőpozícióhoz HL alapján
                         LD HL,(31*CRTC_CHAR_LINE_LENGTH)+63  ; a cursor-interrupt pozíció a 127. sor végén. Számolása: (Sor DIV 4) * 64 + 63 (original: 3839 -> 239. sor vége)
                         LD A,CRTC_CURSOR_POS_HI
                         OUT (CRTC_REG_PORT),A  ; cursor pos felső byte regiszter kiválasztása
                         LD A,H
                         OUT (CRTC_DATA_PORT),A  ; H-ban levő cursor pos felső byte kiírása
                         LD A,CRTC_CURSOR_POS_LO
                         OUT (CRTC_REG_PORT),A  ; cursor pos alsó byte regiszter kiválasztása
                         LD A,L
                         OUT (CRTC_DATA_PORT),A  ; az L-ben levő cursor pos alsó byte kiírása
                    ; SCREEN_NR
                         LD A,1
                         LD (SCREEN_NR),A
                         RET
                    ;}
```

```z80-asm
                    ;{SET_128_LINES
SET_128_LINES LD A,CRTC_SCREEN_CHAR_LINES
                         OUT (CRTC_REG_PORT),A  ; CRTC #6 regiszter (karaktersor / kép) kiválasztása
                         LD A,32  ; 32 * 4 = 128 pixelsor képméret beállítása (egy karaktersor 4 pixelsor méretű)
                         OUT (CRTC_DATA_PORT),A  ; érték kiküldése az adat portra
                         LD A,CRTC_V_SYNC_POS
                         OUT (CRTC_REG_PORT),A  ; CRTC #7 regiszter (vízszintes szinkron) kiválasztása
                         LD A,54  ; képméretnek megfelelő vsync érték (240 sorhoz: 66)
                         OUT (CRTC_DATA_PORT),A  ; érték kiküldése az adat portra
                         RET
                    ;}
```

**Magyarázat a kódból.**
- `SET_SCREEN_1`: R12/R13 = 0 (a VRAM legeleje); cursor-IT: `(31·64)+63` (karaktersor 31 → a 124–127. TV-sor, a 127. sor vége); `SET_SCREEN_2`: R12/R13 = `32·64` (a VRAM 128. sora, mert 1 karaktersor = 4 TV-sor); cursor-IT: `(63·64)+63` (a 255. sor vége); a képlet: `(Sor DIV 4)·64 + 63`; a komment hivatkozik az eredeti `3839` értékre (239. sor vége). A CRTC-regiszterek: R12/R13 = képkezdő cím, R14/R15 = IT-pozíció ([ASM 4.7, 4.7.1, 4.7.2]).
- `SET_128_LINES`: **R6 = 32** (32 karaktersor × 4 = 128 TV-sor) és **R7 = 54** (függőleges szinkronpozíció; a komment szerint „240 sorhoz: 66”) – a kép így lesz függőlegesen középre igazítva.
- A főciklus `HALT`-tal vár a cursor-IT-re (képszinkron), a váltás után `WAIT_FOR_ANY_KEY` = `RST 30H / DB 91H` (KBD_CHIN, blokkoló billentyűvárás).
- A teszt-képernyők a `FILL_RECT` saját kitöltő rutinnal (G16-ban a kitöltő bájt `128+64+8+4`) és a ROM `BTEXT` (`RST 30H, DB 3`) + `VID_CHOUT` (`DB 1`) hívásokkal készülnek (a `$50` lapozás a `SET_VID_ON`-ban).

**Helyi megjegyzések (⚠ 4.4).** A `SET_VID_ON` kommentje `$90: U0,U1,VID,U3`, a kód `$50`-et tölt; a zöld mező kommentje „(Red)”; a „2” karakter kommentje „"1" karakter kódja” – másolási maradványok.
