# Videoton TV-Computer (TVC) – assembly (Z80) programozás
## AI-tananyag: hardver, memória, videó, hang, billentyűzet, rendszerhívások

> **Cél.** Ez a dokumentum arra készült, hogy egy MI (vagy egy programozó) ennek alapján tudjon **működő Z80 assembly programot írni a Videoton TV-Computerre (TVC)**.
> **Alapelv.** Minden állítás a `tvcdoc` repó dokumentumaiból származik (lásd a forráskódokat lent). Ahol a források **ellentmondanak egymásnak**, ott `⚠ ELLENTMONDÁS` jelölés van és megadom, melyiket tekintsük mérvadónak, és miért. Ahol valami **nincs dokumentálva**, ott ezt kimondom, nem találok ki semmit.
> **Nyelv.** A leírás magyar; az assembly mnemonikok, regiszternevek, a rendszerváltozók eredeti nevei változatlanok.
> **Hangsúly.** Azokra a tulajdonságokra, amelyek a TVC-ben **eltérnek más Z80-as gépektől** (pl. ZX Spectrum): lapozott memória, a RAM-ban lévő RST-vektorok, bitmap videómemória 3 üzemmóddal és palettával, CRTC 6845, portmásolatok, hang, billentyűzetmátrix, az RST 30H-s "funkcióhívások".

---

## 0. Forráskódok (a hivatkozásokhoz)

| Jelölés | Dokumentum (fájl a repóban) |
|---|---|
| **[MUSZ]** | `TVC műszaki ismertető.md` – rövid műszaki leírás |
| **[PG]** | `TV-Computer Programming Guide - Feb 9 2023.md` – angol nyelvű programozási útmutató (grafikus módok, portok, rendszerváltozók) |
| **[GRAF]** | `TVC_Grafika_Gepi_kodban_2023.februar_23.md` (és a 2019-es változat) – Bertók Zsolt: grafika és hang programozása gépi kódban |
| **[OS]** | `operaciosrendszer.md` – "Operációs rendszer" könyv (Videoton) |
| **[HW]** | `tvchardver.md` – "TVC hardver" könyv |
| **[ROM-K]** | `Kaszanyiczki Laszlo - A Videoton TV-Computer ROM listaja.md` |
| **[ROM-L]** | `tvcrom.md` / `TVC_ROM_20190617.md` – Ludányi László: A TV-Computer ROM programja |
| **[GK]** | `Gepi kodu programozas kezdoknek.md` – "Gépi kódú programozás kezdőknek" |
| **[PLUS]** | `tvc64k_plus.md` – a 64k+ gép és a BASIC 1.3/2.0 kiegészítései |
| **[BSEG]** | `basicprogramozasisegedlet.md` – BASIC programozási segédlet (memóriafelosztás, USR/EXT) |
| **[VTDOS]** | `VT DOS operacios rendszer.md` – VT-DOS felhasználói/programozói kézikönyv |
| **[FLOPPY]** | `tvcvt-doskompfdiszk.md` – VT-DOS kompatibilis floppy illesztő (FISH, DISKIO, MDD) |
| **[UPM]** | `tvc_upm_oprendszer.md`, `upm.md` – UPM (CP/M 2.2 kompatibilis) |
| **[GE]** | `TVC Game Engine v0.1.md` – TRSE Pascal játékmotor (sprite-formátum, memóriahasználat) |
| **[MEMC]**, **[PORT]**, **[RST]** | `TVC-Memóriacímek.pdf` (rendszerváltozók), `TVC_portok.pdf` (I/O portok), `TVC_RST$30_kódok.pdf` (RST 30H funkciókódok) – táblázatos összefoglalók; a tananyag megfelelő részeivel egyeznek |
| **[HBFSRC]** | `hbf/*.asm`, `hbf/RAM_terkep.txt`, `hbf/info.txt` – a floppy illesztő ROM-jának visszafejtett forrása |
| **[VTSRC]** | `vtdos/vtdos12.asm`, `vtdos/valtozok.txt` – a VT-DOS 1.2 cartridge visszafejtett forrása |
| **[CAS]**, **[MON]** | az [OS], [GK] kazettakezelési, ill. MONITOR fejezetei |

Jelölések: hexadecimális szám `0B13H` vagy `$0B13` alakban; ahol a forrás decimálisat ad, azt is megadom. Az `U0..U3`, `SYS`, `VID`, `EXT`, `IOMEM`, `CART` a fizikai memóriák nevei (lásd 2. fejezet).

---

## 1. A gép áttekintése

### 1.1 Típusok és alapadatok

| Tulajdonság | Érték | Forrás |
|---|---|---|
| Típusok | TV-Computer **32k** (49100), **64k** (49101), **64k+** (49108) | [PLUS] |
| CPU | Z80A, **3,125 MHz** (320 ns óraütem), 158 utasítás | [MUSZ] |
| Órajel eredete | 25 MHz kvarc; 12,5 / 6,25 / 3,125 MHz leosztással | [MUSZ][HW] |
| Felhasználói RAM | 32 kB (bővíthető 64-re) vagy 64 kB; **4 db 16 kB-os lap: U0..U3** | [MUSZ] |
| Videómemória | **16 kB** külön, kettős hozzáférésű RAM (32k/64k); **4×16 kB** a 64k+ típusban | [PG][OS] |
| Rendszer ROM | 16 kB (SYS) + 8 kB kiegészítés (EXT; ebből 4 kB kihasznált az eredeti leírás szerint), BASIC + operációs rendszer | [MUSZ] |
| Programmodul (cartridge) | max. 16 kB ROM (CART), bal oldali csatlakozó | [MUSZ] |
| Bővítőkártya-hely | 4 db; kártyánként max. 8 kB ROM/RAM (IOMEM) | [MUSZ] |
| Képernyővezérlő | **MC6845 CRTC** (grafikus célra "átértelmezve") | [PG][OS] |
| Képfrekvencia | 314 sor/kép, 15625 Hz soronként → **49,76 Hz** (20,096 ms) | [MUSZ][OS] |
| Hang | 1 csatorna, programozható négyszögjel + 4 bites amplitúdó (16 szint) | [PG][OS] |
| Sprite | **nincs hardveres sprite** (a TV játék modul – 4 sprite – csak terv volt) | [PG][MUSZ] |
| Karaktermód | **nincs** – a karaktereket szoftver rajzolja bitmapre | [PG] |
| Billentyűzet | 57 alfanumerikus + 9 szerkesztő/funkció gomb, beépített botkormány; 2 külső botkormány | [MUSZ] |
| Egyéb | 2 magnó csatlakozó (motorvezérléssel), Centronics nyomtató, PAL kompozit + RGB + UHF kimenet, fekete-fehér/szín kapcsoló (programból olvasható) | [MUSZ][OS] |
| Szoftver | ROM-ban: BASIC (1.2, 1.3, 2.0/2.1/2.2) + OS; lemezes rendszerek: VT-DOS, UPM | [PG][PLUS] |

### 1.2 Nagyon fontos tudnivalók (összefoglaló lista)

1. **A Z80 négy 16 kB-os lapra osztott címtartományába többféle fizikai memória lapozható** a 02H porton keresztül. Alapállapotban (BASIC indulás után): `U0, U1, U2, SYS` (02H port = `70H`). A **videómemória alapból NINCS belapozva** – a programnak kell belapoznia a 2. lapra (`$8000..$BFFF`), ha közvetlenül írni akar rá. (2. fejezet)
2. **A lapozási érték mindig két helyre megy:** először a `P_SAVE` rendszerváltozóba (cím: `0003H`), aztán a 02H portra (`LD A,x : LD (3),A : OUT (2),A`). Különben az OS rendszerhívása vagy a megszakítás visszaállítja a régi lapozást.
3. **Az U0 RAM a 0000H..3FFFH-n van, nem ROM.** A restart-vektorok (RST 8/10/18/30/38) RAM-ban vannak, az OS indításkor tölti fel őket. A `0000H..19EEH` az OS és a BASIC területe; **saját program csak `19EFH` (6639) fölött** (a BASIC program kezdőcíme) vagy a szabadon hagyott területeken él. (3. és 9. fejezet)
4. **Háromféle videó üzemmód ugyanazon a 15 360 bájtos (240 sor × 64 bájt) bitmapen:** Graphics 2 (512×240, 2 szín), Graphics 4 (256×240, 4 szín), Graphics 16 (128×240, 16 szín). **Minden sor mindig 64 bájt.** A pixelek bitkiosztása módonként más – a 4 színű módban a 2 színbit **nem szomszédos** (a byte felső és alsó félbájtjában van). (4. fejezet)
5. **A színek paletta-regiszterekből (60H..63H) jönnek** a 2 és 4 színű módban; a 16 színű módban a pixel 4 bitje maga az IGRB szín. A 16 színből **kettő fekete** (valójában 15 szín). (4. fejezet)
6. **A keretszín (border) 00H portra írása csak egy pillanatra hat**, mert a megszakításkezelő minden megszakításnál újraírja a `BORDER` rendszerváltozó (`0B4FH`) értékével. A keretszínt a `BORDER` változó átírásával kell állítani. (4.6)
7. **A vegyes célú portok (03H, 05H, 06H) írásához a memóriában lévő „tükörképet” kell használni** (`0B11H`, `0B12H`, `0B13H`), különben más funkciók bitjei is átíródnak. (8. fejezet)
8. **Megszakítás: IM 1**, a 0038H címre ugrik; a ROM-megszakítás képkockánként egyszer (20 ms) fut (CRTC „cursor” kimenet), ez olvassa a billentyűzetet (`PICTURE`), növeli az időzítőt (`INTINC`), írja a keretszínt. A `HALT` utasítással képszinkron érhető el. (7. fejezet)
9. **A billentyűzet egy 10×8-as mátrix**, a botkormányok is ennek részei. Közvetlen portolvasásnál (58H) a lenyomott = **0**; a `PICTURE` rendszerváltozóban (a ROM-megszakítás tölti) a lenyomott = **1**. (6. fejezet)
10. **Funkcióhívás: `RST 30H` + egy bájt funkciókód** (nem CALL cím). A rutinok lassúak; sebességkritikus részeknél a hardvert közvetlenül kell kezelni. (5. fejezet)
11. **A BASIC a felső (3.) lapot ROM-ként használja, ezért 64k-s gépen is csak 48 kB-ot tud kihasználni;** a gépi kódú programok az U3-at (`C000H..FFFFH`) is használhatják lapozással. (2.5)
12. **A megszakítás és a rendszerhívás az U0-n (0000H..) keresztül megy:** a 0038H vektor az U0 RAM-ban van, bejáratnál `70H`-t (U0,U1,U2,SYS) lapoz be, és a P_SAVE-ből állítja vissza a lapozást. Ha a **LAP0-ra nem U0-t** lapozol, tiltsd a megszakítást (`DI`), ne adj ki rendszerhívást, és állítsd át a veremmutatót. (2.3, 7. fejezet)

### 1.3 Összevetés más Z80-as gépekkel *(általános ismeret – nem a TVC dokumentumokból, kontextusként)*

> A felhasználó kérésére itt röviden összevetem a TVC-t a tipikus Z80-as otthoni gépekkel (pl. ZX Spectrum). **Ez a rész nem a repó dokumentumaiból származik**, csak az eltérések gyors áttekintésére való; a TVC-re vonatkozó állítások a többi fejezetben forráshoz kötöttek.

| Téma | Tipikus (pl. Spectrum) | TVC (a forrásokból) |
|---|---|---|
| 0000H.. | ROM | **RAM (U0)**; a vektorokat az OS tölti fel |
| Memóriakezelés | fix térkép | **4 lap, lapozás a 02H porttal**, P_SAVE-tükör |
| Videómemória | fix cím, elérhető | **külön 16 kB, be kell lapozni** a 2. lapra; a CPU-hozzáférés a CRTC-vel időosztott (órajel-nyújtás) |
| Képformátum | színattribútum-blokkok | **tiszta bitmap**, 3 üzemmód, minden pixel hordozza a színét (paletta/IGRB) |
| Videó cím | bonyolult (interleaved) | **lineáris**: `$8000 + sor*64 + oszlop` |
| Billentyűzet | portcímsorok | 10 soros mátrix: **03H port alsó 4 bit = sorválasztás, 58H = oszlopok** |
| Hang | 1 bites port | **programozható frekvenciaosztó (12 bit) + 4 bites amplitúdó** |
| Megszakítás | 50 Hz | IM 1, 20,096 ms, **forrás a CRTC-vel átprogramozható** (raszter-megszakítás) |
| Rendszerhívás | – | **RST 30H + funkciókód**, hozzárendelhető eszközök (I/O átirányítás) |

---

## 2. Memória és lapozás

### 2.1 A fizikai memóriák és a lapok

A Z80 64 kB-os címtartománya 4 db 16 kB-os **lapra (LAP0..LAP3)** van osztva:

| Lap | Címtartomány | Dec. |
|---|---|---|
| LAP0 | `0000H..3FFFH` | 0..16383 |
| LAP1 | `4000H..7FFFH` | 16384..32767 |
| LAP2 | `8000H..BFFFH` | 32768..49151 |
| LAP3 | `C000H..FFFFH` | 49152..65535 |

Fizikai memóriák [OS 2.2, 2.3]:

| Név | Tartalom |
|---|---|
| **U0, U1, U2, U3** | felhasználói RAM, 4×16 kB (a 32k típusnál U2, U3 csak külső bővítéssel) |
| **SYS** | 16 kB rendszer ROM (BASIC + OS) |
| **EXT** | 8 kB rendszer-ROM kiegészítés (`E000H..FFFFH` a 3. lapon) |
| **IOMEM** | a kiválasztott bővítőkártya 8 kB ROM/RAM-ja (`C000H..DFFFH` a 3. lapon) – EXT-tel együtt egy lapnak számít |
| **VID** | videomemória 16 kB (64k+ típusnál 4 db 16 kB-os bank egyike) |
| **CART** | programmodul ROM, max. 16 kB |

Melyik fizikai memória melyik lapon jelenhet meg:

| Fizikai memória | Megjelenhet |
|---|---|
| SYS | LAP0, LAP3 |
| U0 | LAP0 |
| U1 | LAP1 |
| U2 | LAP2 |
| U3 | LAP3 és LAP0 (**LAP0-ra csak** a bővített 32k típus és a **64k+** tudja; a sima 64k típus utólagos kapuáramkörrel) |
| VID | LAP2; **64k+: LAP1 is** |
| EXT, IOMEM | LAP3 |
| CART | LAP0, LAP3 |

### 2.2 A 02H port (lapozóregiszter) – bitkiosztás

```
PORT 02H (OUT, csak írható) – tükörkép: P_SAVE = 0003H
 b7 b6 | b5   | b4 b3 | b2   | b1 b0
 LAP3  | LAP2 | LAP0  | LAP1 | (nem használt)
```

| Bitek | Lap | Értékek (hexa = a port-értékhez adandó szám) |
|---|---|---|
| b7,b6 | **LAP3** | `00`: CART (`00H`) · `01`: SYS (`40H`) · `10`: U3 (`80H`) · `11`: EXT/IOMEM (`C0H`) |
| b5 | **LAP2** | `0`: VID (`00H`) · `1`: U2 (`20H`) |
| b4,b3 | **LAP0** | `00`: SYS (`00H`) · `01`: CART (`08H`) · `10`: U0 (`10H`) · `11`: U3 (`18H`) |
| b2 | **LAP1** | `0`: U1 (`00H`) · `1`: VID (`04H`, **csak 64k+**) |

A port értéke a kiválasztott memóriák zárójeles értékeinek **összege**. Példák [OS, PG, GRAF, VTSRC]:

| Érték | LAP0 | LAP1 | LAP2 | LAP3 | Megjegyzés |
|---|---|---|---|---|---|
| `00H` | SYS | U1 | VID | CART | **hardver-RESET után** |
| `70H` | U0 | U1 | U2 | SYS | **BASIC/OS alapállapot** |
| `50H` | U0 | U1 | VID | SYS | videomemória a `$8000`-ra (a tipikus eset) |
| `B0H` | U0 | U1 | U2 | U3 | teljes 64 kB RAM |
| `90H` | U0 | U1 | VID | U3 | (a Game Engine „MEM_48K_VID”-je) |
| `30H` | U0 | U1 | U2 | CART | programmodul a 3. lapra |
| `F0H` | U0 | U1 | U2 | EXT/IOMEM | rendszer-ROM kiegészítés / kártya-memória |
| `24H` | SYS | VID | U2 | CART | (HW példa; csak 64k+) |
| `38H` | U3 | U1 | U2 | CART | VT-DOS: U3 a 0. lapon (nem a sima 64k-n) |

### 2.3 A lapozás szabályai (kötelező!)

1. **Sorrend:** előbb az új értéket a **`P_SAVE` (0003H)** rekeszbe írni, utána `OUT (2),A`. A rendszerhívás és a megszakítás a lapozást átállítja (`U0,U1,U2,SYS` = 70H), és visszatérésnél a `P_SAVE` értékét állítja vissza a 02H portra. [OS 2.3]

   ```z80-asm
   SET_VID_ON:  LD   A,$50        ; U0, U1, VID, SYS
                LD   ($0003),A    ; P_SAVE
                OUT  ($02),A      ; lapozás
                RET
   SET_VID_OFF: LD   A,$70        ; U0, U1, U2, SYS
                LD   ($0003),A
                OUT  ($02),A
                RET
   ```
   (A [GRAF] szerint a P_SAVE csak akkor működik, ha az U0 be van lapozva, mert a 0003H cím az U0-n van.)

2. **A LAP0-án lehetőleg mindig U0 legyen** – itt vannak a rendszerváltozók, a verem (a rendszer 2 kB-os stackje: `0EACH..16ABH`), a RST-vektorok. Ha mégis mást lapozol a LAP0-ra: előtte tiltsd a megszakítást, ne adj ki rendszerhívást, és a verem mutatót állítsd át. [OS 2.3.1]
3. **Ne lapozd ki a futó programod alól a memóriát.** Pl. a `$8000..$BFFF`-en futó kód nem láthatja a saját területét, ha a VID van ott. [OS 2.3.1][GE 6.1]
4. **A rendszerverem nem lehet a 2. vagy 3. lapon:** „az operációs rendszer nem működőképes, ha a verem a 2-es vagy a 3-as lapra van helyezve” (rendszerhívásoknál/megszakításnál). [OS 2.5]
5. A megszakításkezelő a bejáratnál `U0,U1,U2,SYS`-t (70H) lapoz be, a visszatéréskor a `P_SAVE` szerint állítja vissza. Ezért **a megszakítás alatt nem baj, ha éppen VID van a 2. lapon** – feltéve, hogy a P_SAVE helyes. [OS 3.2]
6. **EXT/IOMEM választás:** a LAP3-ra az EXT-et (`F0H` a szokásos) lapozva, a 03H port **b7,b6** bitjei választják ki, melyik bővítőhely (CSTL0..3) 8 kB-os memóriája látszik (`C000H..DFFFH`); az `E000H..FFFFH` mindig a rendszer-ROM kiegészítés. A 03H port másik bitjei a billentyűzet-sorválasztást adják, ezért a **`0B11H` tükörképet** kell használni. [OS 2.3.3]

   ```z80-asm
   ; az 1-es bővítőhelyen lévő kártya memóriájának belapozása (OS példa)
        LD   A,$F0 : LD ($0003),A : OUT ($02),A  ; U0,U1,U2,EXT
        LD   A,($0B11)    ; PORT03 tükörképe
        AND  $3F          ; b7,b6 törlése
        OR   $40          ; b7,b6 = CSTL1
        LD   ($0B11),A
        OUT  ($03),A
        ; ... feldolgozás ...
        LD   A,$70 : LD ($0003),A : OUT ($02),A
   ```
7. **A U3 (C000H–FFFFH) mint RAM** gépi programok tárolására használható; bekapcsoláskor ezt is teszteli a rendszer; az eredményt a `P3RAM` (`0B1BH`) mutatja (0 = jó). A BASIC maga **nem** tudja használni az U3-at. [OS 2.3]
8. A gép működéséhez legalább 16 kB RAM (U0) és a 16 kB videómemória hibátlan kell. [OS 2.3]

### 2.4 A ROM-részek és az ugrás SYS ↔ EXT között

A rendszer egy része az EXT-ben van, ezért a ROM-kód lapozik. A két ROM végén ilyen „híd” van [OS 2.3.2]:

```z80-asm
; SYS ROM-ban                       ; EXT ROM-ban
 PUSH AF                             PUSH AF
 LD   A,0F0H   ; U0,U1,U2,EXT        LD   A,70H   ; U0,U1,U2,SYS
 LD   (3),A                          LD   (3),A
 OUT  (2),A                          OUT  (2),A
 POP  AF                             POP  AF
 JP   (HL)     ; HL = folytatási cím JP   (HL)
```

### 2.5 Használható memória (BASIC alatt futó gépi program)

- **HI_MEM** (`0B19H`, 2 bájt, decimális `2841`): a legmagasabb használható RAM-cím; hibátlan 64k-s gépen `0BFFFH` (49151), 32k-son `07FFFH`. Értékét a memóriateszt állítja be; csökkenthető helyfoglalásra (`HI_MEM_SET` funkció, 5.6). A BASIC a HI_MEM-et csak bizonyos parancsoknál (NEW, RUN) veszi figyelembe. [OS 2.3, 7.1]
- A **BASIC programterület kezdete `19EFH` (6639)**; felette szabad RAM a HI_MEM-ig. Induláskor a BASIC kiírja: `42155 bytes free` (v2.2; régebbi `42255`); 32k-s gépen kb. 25 kB, 64k-son kb. 41 kB szabad. [GRAF][MUSZ]
- A `0000H..19EEH` az OS/BASIC területe. Ezen belül **szabadon felhasználható** (a források szerint): `0100H..06FFH`-ból az ASCII-képernyő-másolat (ha nem használod az editort), a 25. ASCII sor (`0700H..073FH`, kivéve a 64k+/BASIC 2.0 kapcsolódási pontjait!), `0740H..0AFFH` (ha nem használod a 128–223 kódú karaktereket), a kazetta-munkaterület `0BF0H..0E47H` (ha nincs kazetta/fájlművelet), a BASIC munkaterület (ha nem használsz BASIC/ROM függvényt). Részletes táblázat: 8.3. fejezet.
- A **rendszer-verem 2048 bájt** (`0EACH..16ABH`); egy átlagos program 40 bájt veremmel is megvan. Saját veremmutatót érdemes a 0/1. lapra (vagy alacsony 2. lapra, ha nem hívsz OS-t) tenni. [GRAF 15]
- A monitor (MONITOR) program a [GK]-ban `19EFH..2D3FH`-t foglalja; a javasolt programterület ott `2D40H..0BFFFH`. [GK 4.1]

### 2.6 Az U3 átlapozása a 0. lapra és a VT-DOS

Az `U3 → LAP0` lapozást a VT-DOS használja; a 64k+ és a bővített 32k típus tudja, a sima 64k csak hardver-módosítással. [OS 2.3] A VT-DOS forrásában előforduló lapozási értékek: `18H` (U3,U1,VID,CART), `20H`, `30H`, `38H` (U3,U1,U2,CART), `90H`, `B0H`, `B8H`, `F0H`, `F8H` (U3,U1,U2,EXT). [VTSRC]

---

## 3. A 0. lap (U0 RAM) térképe – RST-vektorok, rendszerváltozók, szabad területek

A TVC-ben a memória **eleje RAM** (U0); a Z80 által használt fix címeken (RST 00..38H, IM 1 vektor) az OS indításkor tölti fel az utasításokat. Ezért ezek **átírhatók** (de csak óvatosan). [ROM-L 2.1–2.3]

### 3.1 Térkép

| Cím (hex) | Dec. | Hossz | Név | Tartalom / szerep | Forrás |
|---|---|---|---|---|---|
| `0000..0002` | 0 | 3 | | használatlan – az **RST 00 nincs használatban** | [ROM-L] |
| `0003` | 3 | 1 | **P_SAVE** | a 02H lapozóport tükörképe (lásd 2.3) | [PG][OS] |
| `0004..0007` | | 4 | | használatlan | [ROM-L] |
| `0008..` | 8 | 25 | | **RST 8**: BASIC hibakezelő belépés; a hibakód közvetlenül az RST 8 utáni bájton | [PLUS][ROM-L] |
| `0010` | 16 | | | **RST 10H**: hibaellenőrzés az A regiszterben lévő hibakódra (`RET Z` ha A=0, különben BASIC-hiba) – OS-hívás után használható | [PLUS][ROM-L] |
| `0018` | 24 | | | **RST 18H**: beépített BASIC rutinok hívása (`JP FB82` a ROM-ban); az RST 18H után rutinsorszámok, az utolsón a b7=1 | [PLUS][ROM-L] |
| `001B` | 27 | | | segédrutin: `LD (001FH),A / RST 30H / DB nn / RET` – az A-ban lévő funkciókóddal hívja az OS-t | [ROM-L] |
| `0021..002E` | 33 | 14 | **USRTAB** | az **EXT0..EXT6** BASIC utasítások gépi kódú rutincímei (2–2 bájt) | [BSEG][ROM-L] |
| `002F` | 47 | 1 | | szabad | [ROM-L] |
| `0030` | 48 | 8 | **OS_ENTRY** | **RST 30H** (funkcióhívás) belépés: `JP 0B23H` | [PG][ROM-L] |
| `0033..0037` | | 5 | | használatlan | [ROM-L] |
| `0038` | 56 | 8 | **IT_ENTRY** | **IM 1 megszakítás** belépés: `PUSH AF / LD A,70H / OUT (2),A / JP C412H` (a ROM IT-rutinja; a cím verziófüggő, „nem garantált”) | [OS][ROM-L] |
| `0040..00FF` | 64 | 192 | | bővítőkártya-azonosítók és I/O pufferek (kártyánként 30H bájt: `0040`, `0070`, `00A0`, `00D0`) | [OS] |
| `0100..073F` | 256 | 1600 | | **az editor ASCII képernyő-másolata** (25 sor × 64 karakter; a 25. sor nincs használva) | [OS][PG] |
| `0740..0AFF` | 1856 | 960 | **RAM_FONT** | a **128–223 (80H–DFH)** kódú karakterek 10 bájtos mátrixai | [OS] |
| `0B00..0B07` | 2816 | 8 | **IN_TABLE** | input hozzárendelési tábla (osztályonként 1 bájt) | [OS] |
| `0B08..0B0F` | 2824 | 8 | **OUT_TABLE** | output hozzárendelési tábla | [OS] |
| `0B10` | 2832 | 1 | **INT_DES** | a cursor/hang IT által kiszolgált eszközök (alapérték `FCH`) | [OS] |
| `0B11` | 2833 | 1 | **PORT03** | a 03H port tükrözése | [OS] |
| `0B12` | 2834 | 1 | **PORT05** | az 05H port tükrözése | [OS] |
| `0B13` | 2835 | 1 | **PORT06** | a 06H port tükrözése | [OS] |
| `0B14` | 2836 | 1 | **SND_ACTIVE** | `FFH`: hang folyamatban | [OS] |
| `0B15` | 2837 | 1 | **SND_IRQ** | `FFH`: az új TONE_SET megszakítja a folyamatban lévő hangot | [OS] |
| `0B16` | 2838 | 1 | **STOP_FLAG** | `FFH`: CTRL+ESC lett lenyomva | [OS] |
| `0B17` | 2839 | 2 | **ST_LIMIT** | a rendszerverem alsó határa FILL esetén (alapérték `0F10H`) | [OS 2.5] |
| `0B19` | 2841 | 2 | **HI_MEM** | legmagasabb használható RAM-cím | [OS] |
| `0B1B` | 2843 | 1 | **P3RAM** | `0`: U3 RAM jó, `FFH`: hibás | [OS] |
| `0B1C` | 2844 | 1 | **EX_DEF** | bővítőkártya alap-hozzárendelés | [OS] |
| `0B1D` | 2845 | 2 | **INTINC** | **16 bites számláló, a ROM-megszakítás 20,096 ms-onként növeli** | [OS] |
| `0B1F` | 2847 | 1 | **IRQ_STAT** | IT-engedélyezés az OS IT után (alapérték 1 = cursor) | [OS] |
| `0B20` | 2848 | 1 | **INT_FLAG** | `FFH`: megszakítás kiszolgálása alatt | [OS] |
| `0B21` | 2849 | 1 | **WARM_FLAG** | `FFH`: meleg RESET folyamatban | [OS] |
| `0B22` | 2850 | 1 | **COLD_FLAG** | `FFH`: a meleg RESET tiltott | [OS] |
| `0B23..0B36` | 2851 | 20 | **INFUNC** | az RST 30H hívások RAM-ban lévő kezdő része | [OS] |
| `0B37..0B40` | 2871 | 10 | **OUTFUNC** | a funkcióhívás befejező része | [OS] |
| `0B41..0B48` | 2881 | 8 | **INT_EXIT** | a megszakítás befejező része (P_SAVE visszaállítás, `POP AF`, `EI`, `RET`) | [OS] |
| `0B49` | 2889 | 2 | **STACKT** | veremmutató ideiglenes tárolása | [OS] |
| `0B4B` | 2891 | 1 | **L_MODE** | vonalkeresztezési (pontkiírási) mód: 0 felülír, 1 OR, 2 AND, 3 XOR | [OS][PG] |
| `0B4C` | 2892 | 1 | **L_STYLE** | vonaltípus | [OS] |
| `0B4D` | 2893 | 1 | **INK** | tintaszín (2/4 színű módban paletta-sorszám, 16 színűben a szín) | [OS] |
| `0B4E` | 2894 | 1 | **PAPER** | papírszín | [OS] |
| `0B4F` | 2895 | 1 | **BORDER** | **keretszín**, a megszakítás ebből írja a 00H portot | [OS] |
| `0B50` | 2896 | 1 | **V_FLAG** | karakter-felülírási flag (0..3) | [OS] |
| `0B51..0B5A` | 2897 | 10 | **PICTURE** | a billentyűzetmátrix 10 sora (a ROM-IT tölti, 1 = lenyomva) | [OS] |
| `0B5B..0B64` | 2907 | 10 | **OLDPICT** | az előző letapogatás | [OS] |
| `0B65` | 2917 | 1 | **DELAY_KEY** | auto-repeat késleltetés (20 ms egység; a VT-DOS/UPM szerinti alapérték 30) | [OS][VTDOS][UPM] |
| `0B66` | 2918 | 1 | **LOCK_KEY** | LOCK állapot: b0 = CAPS LOCK, b1 = SHIFT LOCK, b3 = ALT LOCK | [OS] |
| `0B67` | 2919 | 1 | **RATE_KEY** | auto-repeat sebesség (20 ms egység; a VT-DOS/UPM szerinti alapérték 3) | [OS][VTDOS][UPM] |
| `0B68` | 2920 | 1 | **HOLD_DIS** | `FFH`: CTRL+P hatástalan | [OS] |
| `0B69` | **2921** | 1 | **BAUD** | soros vonal sebesség (0 = 110 … 8 = 19200) | [OS] |
| `0B6A` | **2922** | 1 | **FORMAT** | USART üzemmód | [OS] |
| `0B6B..0B6F` | 2923 | 5 | | kazetta változók: BUFFER, REMRED, PROTECT, EOF, MUDDLE (2 bájt) | [OS] |
| `0B71` | 2929 | 1 | **SER_OK** | `0`: a hanggenerátor a soros vonalhoz van állítva, `FFH`: hangkeltés elrontotta a soros órajelet | [OS] |
| `0B72` | 2930 | 15 | | video munkaterület | [OS] |
| `0B81` | 2945 | 100 | | I/O munkaterület | [OS] |
| `0BE5` | 3045 | 10 | | billentyűzet munkaterület | [OS] |
| `0BEF` | 3055 | 1 | | hang munkaterület | [OS] |
| `0BF0` | 3056 | 600 | | **kazetta munkaterület** (szabad, ha nincs fájlművelet) | [OS][PG] |
| `0E48` | 3656 | 80 | | editor munkaterület (szabadon használható assembly programban) | [PG] |
| `0E98` | 3736 | 20 | **PROG_ID** | programazonosító (`"TV COMPUTER BASIC"`, 00H-val lezárva; ROM 1.3-tól) | [OS][PLUS] |
| `0EAC` | 3756 | 2048 | **STACK** | **rendszer verem** (`0EACH..16ABH`) | [OS][PG] |
| `16AC` | 5804 | 835 | | BASIC munkaterület (szabad, ha nem használsz BASIC/ROM funkciót) | [OS][PG] |
| `1703` | 5891 | 1 | NEW | `FFH`: parancs módban törli a BASIC programot | [OS 23] |
| `1707` | 5895 | 1 | **AUTO** | autoindítás jelző (`FFH` mentéskor → betöltés után RUN) | [BSEG][OS] |
| `1708` | 5896 | 1 | TYPE | a szimbólumtábla aktuális elemének típusa (VARPTR használja) | [BSEG] |
| `170C` | 5900 | 2 | START | az aktuális BASIC sor kezdőcíme | [BSEG] |
| `1720` | 5920 | 2 | **VLOMEM** | a BASIC terület kezdete | [BSEG] |
| `1722` | 5922 | 2 | **TEXT** | a BASIC program kezdőcíme | [BSEG] |
| `1724` | 5924 | 2 | CHAIN | a szimbólumtábla utolsó elemének címe | [BSEG] |
| `1726` | 5926 | 2 | TOP | a szimbólumtábla következő szabad bájtja | [BSEG] |
| `1732` | 5938 | 255 | COMMAND | az aktuális BASIC parancssor puffer | [BSEG] |
| `1831` | 6193 | 255 | BUFFER | INPUT puffer | [BSEG] |
| `19C0` | 6592 | 7 | X | lebegőpontos (BCD) aritmetikai regiszter | [BSEG] |
| `19C7` | 6599 | 7 | Y | lebegőpontos aritmetikai regiszter | [BSEG] |
| `19CE` | 6606 | 17 | FILENAME | névtelen LOAD/SAVE/OPEN fájlnév-puffere | [BSEG] |
| **`19EF`** | **6639** | | | **a BASIC programok kezdete (a „standard báziscím”)** | [OS][BSEG] |

BASIC 2.0 / 64k+ többlet (korábban használatlan helyeken; **ne használd őket, ha 2.0-s gépen akarsz futni**) [PLUS]:

| Cím | Név | Szerep |
|---|---|---|
| `0700..0724` (1792..1828) | | új BASIC változók (hibakezelés, RENUMBER, AUTO) |
| `0725` (1829) | **PRNDEF** | kapcsolódási pont a nyomtató-karakterátkódoláshoz (alapból `RET`; belépéskor C = karakter, B = 255) |
| `0728` (1832) | **SERDEF** | ugyanez a soros vonalra |
| `072B` (1835) | **RESET** | ide ugorva újraindítható a programmodul/BASIC (a CENBLE-től függően) |
| `072E` (1838) | **STRCMP** | BASIC string-összehasonlításnál karakterenként hívva (A és (HL) = a két karakter) |
| `0731` (1841) | **BASEXT** | ismeretlen BASIC-utasításnál hívott kapcsolódási pont (új utasítások beépítésére) |
| `0734..073F` | | belső használat |
| `0EAC..0EB1` | | belső |
| `0EB2` (3762) | **BLINK** | nem 0: villog a kurzor billentyű-inputnál |
| `0EB3` (3763) | **RESTART** | nem 0: szokásos meleg reset; 0: az OS meleg reset után az alkalmazás hideg resetet kap |
| `0EB4` (3764) | **MOPS_WARM** | az OS reset-fajtája |
| `0EB5` (3765) | **CENBLE** | 0: a programmodul indulhat a BASIC helyett; ≠0: meleg reset után mindig BASIC indul |
| `0EB6` (3766) | **BASFLG** | b0: ne írja ki a „VIDEOTON” V-képet; b1: ne írja ki a COPYRIGHT-ot és a szabad bájtokat; b2: ne hajtson végre NEW-t induláskor; b3: automatikus RUN (csak b2-vel együtt) |
| `0EB7` (3767) | **VERSION** | felső 4 bit főverzió, alsó alverzió (pl. 2.0 → `20H`; régi verzióknál 0) |
| `0EB8..0EBE` | | nem használt |
| `16AC..16FF` | | a BASIC részére lefoglalva |

> A `0100..06FF`/`0700..073F` területről [OS] 25×64 = 1600 bájtot (`0100..073F`) ír, [ROM-L] 24×64 = 1536 + szabad `0700..073F`. A használat mindkettőben ugyanaz: az editor ASCII-másolata, a 25. sor (`0700..073F`) nem használt.

### 3.1.1 A video-, billentyűzet- és magnóblokk változói (részletes) [MEMC]

A `TVC-Memóriacímek.pdf` (rendszerváltozó-lista) a fenti blokkokat bájtonként bontja; az alábbiak ebből valók. (A „valós” koordináta: (0;0) = bal felső sarok; a „logikai”: (0;0) = bal alsó sarok.)

| Cím (hex/dec) | Hossz | Jelentés |
|---|---|---|
| `0B49H` (2889) | 2 | nem használt |
| `0B4BH` (2891) | 1 | **MODE** – a grafikus pont felülírási módja |
| `0B4CH` (2892) | 1 | **STYLE** – vonaltípus |
| `0B4DH` (2893) | 1 | **INK** – tintaszín |
| `0B4EH` (2894) | 1 | **PAPER** – papírszín |
| `0B4FH` (2895) | 1 | **BORDER** – keretszín; az értéke **a palettaszín kétszerese** |
| `0B50H` (2896) | 1 | karakter-felülírási flag |
| `0B51H` (2897) | 10 | **PICTURE** – a billentyűzetmátrix utoljára leolvasott értéke |
| `0B5BH` (2907) | 10 | **OLDPICTURE** – a mátrix előző leolvasása |
| `0B65H` (2917) | 1 | **DELAY** – auto-repeat késleltetés (×20 ms) |
| `0B66H` (2918) | 1 | **LOCK** – `01` CAPS LOCK, `02` SHIFT LOCK, `08` ALT LOCK |
| `0B67H` (2919) | 1 | **RATE** – auto-repeat ismétlési idő (×20 ms) |
| `0B68H` (2920) | 1 | **HOLD DIS** – CTRL+P-vel felfüggeszthető-e a rendszer (`FFH` nem, `00` igen) |
| `0B69H` (2921) | 2 | **BAUD** |
| `0B6BH` (2923) | 1 | mutató kimentéshez: `FFH` pufferelt, `00` nem pufferelt (BUFFER) |
| `0B6CH` (2924) | 1 | konstans `80H` (REMRED alapérték) |
| `0B6DH` (2925) | 1 | a kazetta-OUT nullázza (PROTECT) |
| `0B6EH` (2926) | 1 | **EOF** – fájlvég-jelző (`00` nincs, `FFH` fájl vége) |
| `0B6FH` (2927) | 3 | **MUDDLE** – CRC kezdőérték (a lista 3 bájtot ad; a [OS] 2 bájtot – ⚠ lásd 14. fejezet) |
| `0B72H` (2930) | 1 | nem használt |

**Video-ellenőrző blokk (`0B73H`-tól):**

| Cím | Hossz | Jelentés |
|---|---|---|
| `0B73H` (2931) | 1 | a grafikus felbontás (0, 1 vagy 2) |
| `0B74H` (2932) | 1 | sugár-mutató: `FFH` = vonalhúzás, `00` = pontrajzolás |
| `0B75H` (2933) | 1 | a koordináták és a felbontás alapján képzett érték |
| `0B76H` (2934) | 2 | a koordináták alapján számolt képernyőcím |
| `0B78H` (2936) | 2 | valós X koordináta (0;0 = bal felső) |
| `0B7AH` (2938) | 2 | valós Y koordináta (0;0 = bal felső) |
| `0B7CH` (2940) | 2 | logikai X koordináta (0;0 = bal alsó) |
| `0B7EH` (2942) | 2 | logikai Y koordináta (0;0 = bal alsó) |
| `0B80H` (2944) | 2 | nem használt |
| `0B82H` (2946) | 1 | ??? (a forrás is kérdőjelezi) |
| `0B83H` (2947) | 1 | a STYLE alapján képzett érték |
| `0B84H` (2948) | 2 | vonalhúzásnál az X-et változtató rutin címe |
| `0B86H` (2950) | 2 | vonalhúzásnál az Y-t változtató rutin címe |
| `0B88H` (2952) | 2 | a PAINT az SP értékét tárolja itt |
| `0B8AH` (2954) | 1 | PAINT: a pillanatnyi képernyőbájt értéke |
| `0B8BH` (2955) | 8 | a PAINT változóinak területe |
| `0B93H` (2963) | 1 | a papírszín és a felbontás alapján képzett érték |
| `0B94H` (2964) | 1 | a tintaszín és a felbontás alapján képzett érték |
| `0B95H` (2965) | 80 | nem használt |

**Billentyűzet-ellenőrző blokk (`0BE5H`-tól):**

| Cím | Hossz | Jelentés |
|---|---|---|
| `0BE5H` (3045) | 1 | KEYBOARD STATUS: `00` nincs beolvasható karakter, `FFH` van |
| `0BE6H` (3046) | 1 | ha `FFH`, a KEYBOARD IRQ és a rendszer működése billentyűlenyomásig felfüggesztve |
| `0BE7H` (3047) | 1 | `FFH` = kurzorváltás tiltva (a KEYBOARD IRQ nullázza) |
| `0BE8H` (3048) | 1 | segédbillentyű-flag: `00` nincs, `02` CTRL, `04` SHIFT, `08` ALT |
| `0BE9H` (3049) | 1 | az utoljára lenyomott billentyű ASCII kódja |
| `0BEAH` (3050) | 1 | a KEYBOARD IRQ itt tárolja a DELAY értékét |
| `0BEBH` (3051) | 1 | a KEYBOARD IRQ itt tárolja a RATE értékét |
| `0BECH` (3052) | 2 | a mátrix melyik bájtja tartalmazza a lenyomott billentyűt |
| `0BEEH` (3054) | 1 | a `0BECH` által mutatott bájt melyik bitje 1 |
| `0BEFH` (3055) | 1 | hanghossz a SOUND IRQ-hoz |

**Magnókezelés (`0BF0H`-tól, 600 bájt):** `0BF0H` a képernyő színkódja LOAD/SAVE közben · `0BF1H` VERIFY jelzése · `0BF2H` a `PEEK(38H)` mentése (a magnókezelés tiltja a megszakításkezelést) · `0BF3H` `FFH` = LOAD tiltva (System error 230) · `0BF4H` a keresett fájlnév LOAD-hoz (17 bájt) · `0C05H` a beolvasott fejléc (névhossz + név + `00` + típusbájt + hossz (2 B) + auto-run mutató; 256 bájt) · `0D05H` a szalagról beolvasott bájtok száma (2 B) · `0D07H` a fejléc következő eleme (LOAD, 2 B) · `0D09H` pillanatnyi fájlhossz (2 B) · `0D0BH` hibakód · `0D0CH` `FFH` = SAVE tiltva (System error 230) · `0D0DH` a betöltött 256 bájtos blokkok száma · `0D0EH` EOF (lásd `0B6EH`).

**További, a listában szereplő pontosítások:** `0B22H` = ugyanaz, mint `0B21H` · `0B23H` (30 bájt) az RST 30 kezelés · `0B41H` (8 bájt) az RST 38 (megszakítás) visszatérési rutinja · `0B1FH` **IRQ-STAT**: az IT-források engedélyezése az OS IT kiszolgálása után (`b0` cursor, `b1` HANG, `b2..b5` CSTL0..3) · `0B10H` mutató a megszakításhoz (`[3210]`: amelyik bit **0**, azt a megszakítást hajtja végre: b0 képernyő, b1 billentyűzet, b2 editor, b3 hanggenerátor) · `0B14H` `FFH` = van futó hang · `0B15H` `FFH` = van hangkitartás SOUND-nál · `0000H..0002H` nem használt · `0008H` RST 08 hibagenerálás (a hibakód `(SP)`-ről) · `0010H` RST 10 hibagenerálás Z=0 esetén (hibakód `A`-ban) · `0018H` RST 18 aritmetikai rutinok · `001BH` OS-rutinhívás `LD (001FH),A / RST 30H / DEFB n` formában · `0020H` RST 20 nem használt (`RET`) · `0021H` **USRTAB**: az EXT-rutinok címeinek táblázata (7×2 bájt) · `002CH`/`002DH` a SOUND a VOLUME, ill. DURATION értékét tárolja · `0700H..073FH` (64 bájt) 32k/64k gépen nem használt; 64k+ gépen a BASIC és I/O rutinok használhatják · `0740H..0AFFH` az átdefiniálható karakterek tára (96×10 = 960 bájt) · `0B00H`/`0B08H` INPUT/OUTPUT TABLE (OS hozzárendelési táblázatok).

⚠ A lista a `0100H` ASCII-képernyőt „24×64 = 1600 bájt”-ként adja (24×64 valójában 1536); lásd a 14. fejezet 11. sorát. A `0038H` RST 38 szövege itt: `PUSH AF / LD A,70H / OUT (02H),A / JP C412H` (a `C412H` ROM-cím verziófüggő – használd a RAM-beli belépést).

### 3.2 Az RST-ek a gyakorlatban

| Utasítás | Hatás |
|---|---|
| `RST 08H` + hibakód-bájt | BASIC-hiba generálása (nem tér vissza) |
| `RST 10H` | A = hibakód ellenőrzése OS-hívás után: ha A=0 visszatér, különben BASIC-hiba |
| `RST 18H` + rutinsorszámok | beépített BASIC-rutinok sorozata (b7=1 az utolsón) – csak BASIC-bővítéshez |
| **`RST 30H` + funkciókód** | **OS funkcióhívás** (5. fejezet) |
| `RST 38H` / INT | ROM megszakításkezelő (7. fejezet) |
| `RST 28H` | a Videoton debugger programmodul használja töréspontokra (ilyenkor az EXT3, EXT4 nem használható) |

---

## 4. Videó

### 4.1 Az üzemmódok

| Üzemmód | Felbontás | Szín | Pixel/bájt | Bit/pixel | Szöveg | VRAM-méret |
|---|---|---|---|---|---|---|
| **Graphics 2** | 512 × 240 | 2 (paletta 0..1) | 8 | 1 | 64 × 24 | 15 360 B |
| **Graphics 4** | 256 × 240 | 4 (paletta 0..3) | 4 | 2 | 32 × 24 | 15 360 B |
| **Graphics 16** | 128 × 240 | 16 (közvetlen IGRB) | 2 | 4 | 16 × 24 | 15 360 B |

- **Minden sor 64 bájt**, minden módban 240 látható sor: `64 × 240 = 15 360` bájt. A 16 kB-ból az utolsó **16 sor = 1024 bájt** (`$BC00..$BFFF` a 2. lapon) alapból **nem látszik**; ez pl. függőleges hardveres scrollhoz kihasználható. [GRAF 1][OS 8.1]
- Hardver-RESET/BASIC indítás után az alapmód **Graphics 4**. [PG]
- Mivel a bájtonkénti pixelszám módonként más, **ugyanaz a videómemória-tartalom a három módban másképp néz ki**; egy Graphics 4-re készült sprite Graphics 2-ben vagy 16-ban „szétesve” jelenik meg. [GRAF 7]
- **A grafikus mód a 06H port b1,b0 bitje**: `00` = Graphics 2, `01` = Graphics 4, `1x` = Graphics 16 (a `02` és a `03` is 16 színű). [OS 8.1.2][GK]

### 4.2 A videómemória elérése és a címszámítás

A videómemória alapból **nincs belapozva**. Belapozás a 2. lapra (`$8000..$BFFF`):

```z80-asm
        LD   A,$50          ; U0, U1, VID, SYS
        LD   ($0003),A      ; P_SAVE
        OUT  ($02),A
```
Visszaállítás: `LD A,$70 : LD ($0003),A : OUT ($02),A`.

- A képernyő bal felső bájtja: **`$8000`**. A látható rész vége: `$BBFF` (a 239. sor utolsó bájtja).
- **Cím = `$8000 + sor*64 + oszlopbájt`** (`sor` = 0..239, `oszlopbájt` = 0..63) – a tárolás **lineáris, felülről lefelé**, nincs Spectrum-szerű interleave. [PG][GRAF]
- BASIC-ből (`POKE`/`PEEK`) a videomemória a **`49152`-től (`$C000`)** érhető el (pl. `POKE 56864,15` a képernyő közepére; az [OS] 25. soros példája is `49152`-t használ); **assemblyből a belapozás után a `32768` (`$8000`) a kezdőcím** – ezt a [GRAF] külön figyelmeztetésben is kiemeli. [GRAF 5][OS 8.2.1]
- Képernyőközép (Graphics 4 példa): `$8000 + 120*64 + 32 = $9E20` (a 120. sor közepe).
- **A 64k+ gépen a VID a 1. lapra (`$4000..$7FFF`) is belapozható** (02H b2 = 1); ilyenkor a cím `$4000 + sor*64 + oszlop`. [HW][OS]
- A CPU **a videómemóriát a CRTC-vel időosztásban éri el**, ezért a Z80 órajele minden videómemória-írásnál/olvasásnál **1–4 fél-órajelnyi (160 ns) nyújtást** kap („clock stretch”). Következmény: VRAM-ra írni lassabb, mint normál RAM-ra; a ROM-ból/RAM-ból futtatott kód nincs lassítva. [HW 2.2.4]

### 4.3 A pixelek bitkiosztása módonként

**Graphics 2 (8 pixel/bájt):** a b7 a balszélső, a b0 a jobbszélső pixel. Bit=0 → 0. paletta-szín, bit=1 → 1. paletta-szín.
```
 b7  b6  b5  b4  b3  b2  b1  b0
 p1  p2  p3  p4  p5  p6  p7  p8       (p1 = bal)
```

**Graphics 4 (4 pixel/bájt) – a legfontosabb eltérés:** egy pixel 2 színbitje **nem szomszédos**: az alacsonyabb helyiértékű színbit (C0) a **felső félbájtban**, a magasabb (C1) az **alsó félbájtban** van.
```
 b7   b6   b5   b4   b3   b2   b1   b0
 p1C0 p2C0 p3C0 p4C0 p1C1 p2C1 p3C1 p4C1
```
A pixel színe `C1:C0` (0..3) → a megfelelő paletta-regiszter. Példák (bal szélső pixel, `p1`): szín 1 = `$80`, szín 2 = `$08`, szín 3 = `$88`; mind a 4 pixel 3-as színnel = `$FF`; „1. pixel 1-es szín, 3. pixel 3-as szín” = `$A2` (162). [GRAF 4]

Általánosan (a bitkiosztásból levezetve, p = 0..3 a pixel sorszáma a bájton belül balról): a pixel **C0 bitje a b(7−p)**, **C1 bitje a b(3−p)**.

**Graphics 16 (2 pixel/bájt):** a 4 bit közvetlenül az **I G R B** szín (I = intenzitás/fényes). Az **1. (bal) pixel** bitjei a **b7, b5, b3, b1** (I, G, R, B), a **2. (jobb) pixelé** a **b6, b4, b2, b0**.
```
 b7  b6  b5  b4  b3  b2  b1  b0
 1I  2I  1G  2G  1R  2R  1B  2B
```
Ellenőrzés [GK 4.3, PR13]: a `01 0D 31 3D C1 CD F1 FD` bájtsor a 16 színt jeleníti meg balról jobbra 0..15 sorrendben.

Mivel egy bájt az 512/256/128 pixeles módokban 8/4/2 pixel, a **pixel szélessége módonként különböző** (G2 a legvékonyabb, G16-ban „rövid vonaldarabok”). [GK 2.2]

#### 4.3.1 Egy pixel módosítása (minták a dokumentált bitkiosztásból)

[GRAF 5] alapján Graphics 4-ben, ha csak 1 pixelt akarsz írni egy bájton belül (a többi pixel maradjon):
```z80-asm
; 1. pixel (b7/b3) -> 1-es szín (C0=1, C1=0)        [HL = VRAM-cím]
        LD   A,(HL)
        OR   128               ; b7 = 1
        AND  255-8             ; b3 = 0
        LD   (HL),A            ; 4*7 = 28 órajel  (SET 7,(HL) / RES 3,(HL) párral 2*15 = 30)
; 4. pixel -> 3-as szín (b4 és b0 = 1) – egy OR elég:
        LD   A,17              ; 16+1
        OR   (HL)
        LD   (HL),A
```
- A „0” színhez egyetlen `AND`, a „3” színhez egyetlen `OR` elég (mert mindkét színbit azonos). [GRAF 5]
- Az `SET n,(HL)` / `RES n,(HL)` utasítások 15 órajelesek; az `LD A,(HL) / OR / AND / LD (HL),A` sorozat 4×7. [GRAF]

> **Tipp a bájt-szintű írásra:** a `PUSH BC` (SP = VRAM-cím) egyszerre 2 bájtot ír; törlésre/kitöltésre kétszeres sebességet ad. Előtte az SP-t el kell menteni, közben **tiltani kell a megszakítást** (`DI`), és `PUSH/POP` normál használata nem lehetséges. [GRAF 2] (Elite-technika)

### 4.4 Paletta és színek

A **2 és 4 színű módban** a pixel értéke egy **paletta-regiszter sorszáma**; a regiszter tartalma adja a megjelenő színt a 16-ból. 16 színű módban a paletta nincs használatban.

```
PORT 60H, 61H, 62H, 63H (OUT): a 0., 1., 2., 3. paletta-regiszter
 b7 b6 b5 b4 b3 b2 b1 b0
 -  I  -  G  -  R  -  B       (a nem jelölt bitek nem számítanak)
```
(A 64H..6FH címek ugyanezt a 60H..63H-t tükrözik. [HW])

| IGRB | Szín | 16 színű mód (szín-sorszám = IGRB) | Paletta-kód (60H..63H) hex / dec | Border-kód (00H / `BORDER`) hex / dec |
|---|---|---|---|---|
| 0000 | fekete | 0 | `00` / 0 | `00` / 0 |
| 0001 | sötétkék | 1 | `01` / 1 | `02` / 2 |
| 0010 | sötétvörös | 2 | `04` / 4 | `08` / 8 |
| 0011 | sötétlila (magenta) | 3 | `05` / 5 | `0A` / 10 |
| 0100 | sötétzöld | 4 | `10` / 16 | `20` / 32 |
| 0101 | sötét kékeszöld (cián) | 5 | `11` / 17 | `22` / 34 |
| 0110 | sötétsárga | 6 | `14` / 20 | `28` / 40 |
| 0111 | szürke | 7 | `15` / 21 | `2A` / 42 |
| 1000 | **fekete** (a „világos fekete”) | 8 | `40` / 64 | `80` / 128 |
| 1001 | kék | 9 | `41` / 65 | `82` / 130 |
| 1010 | vörös | 10 | `44` / 68 | `88` / 136 |
| 1011 | lila | 11 | `45` / 69 | `8A` / 138 |
| 1100 | zöld | 12 | `50` / 80 | `A0` / 160 |
| 1101 | kékeszöld (cián) | 13 | `51` / 81 | `A2` / 162 |
| 1110 | sárga | 14 | `54` / 84 | `A8` / 168 |
| 1111 | fehér | 15 | `55` / 85 | `AA` / 170 |

- A **paletta-kódot** az `I G R B` bitek a **b6, b4, b2, b0**-ra, a **border-kódot** a **b7, b5, b3, b1**-re teszik. A két kód tehát egymás 1 bittel eltolt változata (border = paletta × 2). [OS]
- A színintenzitások: `zöld = G·(4/7 + I·3/7)`, ugyanígy a vörös és a kék; a világosságérték: `Y = (4/7 + I·3/7)·(0,59·G + 0,3·R + 0,11·B)`. A két „fekete” (0 és 8) megkülönböztethetetlen, ezért gyakorlatilag 15 szín van. [OS 8.1.2][MUSZ]
- A gép hátoldalán lévő **szín/fekete-fehér kapcsoló** állapota az **59H port b6** bitjén olvasható (`0` = fekete-fehér, `1` = színes); a PAL színsegédvivőt kapcsolja ki. Fekete-fehér állásban a rendszer más szürkeárnyalatokat állít be a 2/4 színű módokban. [OS][MUSZ]
- **Paletta beállítása** (példa [PG]): Graphics 4, sötétkék / cián / sötétvörös / sárga:
```z80-asm
        LD   A,$01 : OUT ($60),A      ; 0. szín: sötétkék
        LD   A,$51 : OUT ($61),A      ; 1. szín: cián
        LD   A,$04 : OUT ($62),A      ; 2. szín: sötétvörös
        LD   A,$54 : OUT ($63),A      ; 3. szín: sárga
```
(A [PG] mintakódjának utolsó kommentje „Palette Color #0”-t ír a 63H-hoz – elírás, a 63H a 3. regiszter.)

- A rendszer a paletta-regisztereket a `VMODE` hívásnál (és a BASIC `GRAPHICS`-nál) állítja be [OS 8.4.4]:
  - kétszínű, színes állás: fekete, zöld; fekete-fehér: fekete, fehér;
  - négyszínű, színes állás: fekete, zöld, vörös, kék; fekete-fehér: fekete, fehér, zöld, vörös;
  - 2 és 4 színű módban `PAPER`=0, `INK`=1; 16 színűben `PAPER`=0, `INK` = fehér (15, f-f állás) vagy zöld (12, színes állás).
- A **PAL** rendszerhívás (`0CH`, `DE` → 4 bájt) vagy a közvetlen `OUT` is beállítja a palettát.

### 4.5 Videó üzemmód beállítása

**Közvetlenül** (a 06H port alsó két bitje; a többi bitet – hangerő b5..b2, nyomtató-STROBE b7 – nem szabad elrontani, ezért a **`0B13H` tükörkép** kell):
```z80-asm
; Graphics 16
        LD   A,($0B13)
        AND  %11111100          ; b1,b0 törlés
        OR   2                  ; 0: G2, 1: G4, 2: G16
        LD   ($0B13),A
        OUT  ($06),A
```
Ez a módosítás **nem törli a képernyőt, és nem állítja a palettát, INK/PAPER-t, az editort** – csak a megjelenítést váltja. A teljes körű beállítás a **VMODE** rendszerhívás (`RST 30H : DB 04H`, `C` = 0/1/2): törli a képernyőt, alapállapotba hozza a video drivert és az editort, beállítja a palettát a színkapcsoló szerint. Hibakód `F7H`, ha a mód érvénytelen. [OS 8.4.4]

### 4.6 Keretszín (border)

- **00H port** (OUT): a keret színe, bitek: `b7 = I, b5 = G, b3 = R, b1 = B`.
- ⚠ **A ROM-megszakítás minden alkalommal a `BORDER` rendszerváltozó (`0B4FH`, 2895) értékét írja a 00H portra**, ezért a portra írt érték csak a következő megszakításig (képvisszafutásig) látszik. **A keretszínt a `BORDER` változó átírásával kell állítani** (azonnal érvényre jut, mert a következő IT újraírja). [OS 8.1.2, 8.3][UPM]
- Ha saját megszakításkezelőt írsz (vagy az IT-t tiltod), te írod a 00H-t. [Következtetés a fentiből.]
```z80-asm
        LD   A,$02              ; sötétkék keret (border-kód)
        LD   ($0B4F),A          ; BORDER – ezt a ROM-IT érvényesíti
```
- A [PG] példája az `OUT ($0),A`-t mutatja „set border color”-ként; ez – a fentiek szerint – csak rövid ideig hat, ha a ROM-IT fut.

### 4.7 A 6845 CRTC programozása

A képet a **6845 CRTC** (MC6845-szerű) állítja elő; a TVC a videómemóriát „karakterek”-nek látja: **1 CRTC-karakter = 1 bájt (640 ns, 3,125 MHz karakterütem)**, 1 CRTC-karaktersor = **4 TV-sor** (`R9 = 3`). [OS 8.1, 8.2]

```
Videomemória-cím:  A0..A5 = MA0..MA5 (oszlopbájt, 64)
                   A6..A7 = RA0..RA1 (TV-sor a „karaktersoron” belül, 0..3)
                   A8..A13 = MA6..MA11 (karaktersor, 60 látható / 64 összes)
```
- **PORT 70H** (OUT): regiszterválasztás (b4..b0 = 0..17). **PORT 71H** (IN/OUT): a kiválasztott regiszter adata. (A 72H..7FH mind a 70H/71H tükre. [HW])
```z80-asm
        LD   A,5 : OUT ($70),A     ; R5 kiválasztása
        LD   A,1 : OUT ($71),A     ; érték
```
- Az R12/R13 írható és olvasható; R14/R15 írható/olvasható; R16/R17 (fényceruza) csak olvasható; a többi csak írható. (Egyes 6845-típusokon R12/R13 csak írható.) [OS Függelék 10][PG]

**A CRTC regiszterei és a TVC alapértékei** [OS 8.2, Függelék 10][PG]:

| Reg. | Jelentés | Alapérték (hex/dec) |
|---|---|---|
| R0 | összes karakter/sor − 1 (soridő = 100 karakter = 64 µs → 15625 Hz) | `63` / 99 |
| R1 | megjelenített karakter/sor (64 bájt) | `40` / 64 |
| R2 | vízszintes szinkron pozíció − 1 | `4B` / 75 |
| R3 | b0..3: vízszintes szinkronszélesség (kar.), b4..7: függ. szinkron szélesség (TV-sor; a TVC-ben monostabil adja, így közömbös) | `32` / 50 |
| R4 | összes karaktersor/kép − 1 | `4D` / 77 |
| R5 | kiegészítő TV-sorok (78 · 4 + 2 = **314 TV-sor/kép**) | `02` / 2 |
| R6 | megjelenített karaktersorok (60 · 4 = **240 TV-sor**) | `3C` / 60 |
| R7 | függőleges szinkron pozíció − 1 | `42` / 66 |
| R8 | interlace / cursor- és DISPTMG-eltolás (a * jelűek típusfüggők) | `00` |
| R9 | TV-sor/karaktersor − 1 | `03` / 3 |
| R10 | b6,b5: cursor engedélyezés (`00` eng., `01` tilt.); b4..b0: **cursor kezdő TV-sora** a karaktersoron belül | `03` |
| R11 | cursor befejező TV-sor (R10-zel azonosra kell állítani, hogy képenként csak egy megszakítás legyen) | `03` |
| R12 | képkezdő memóriacím (H, b5..b0) | `00` |
| R13 | képkezdő memóriacím (L) | `00` |
| R14 | **cursor-pozíció (H)** – a megszakítás helye | `0E` / 14 |
| R15 | **cursor-pozíció (L)** | `FF` / 255 |
| R16/R17 | fényceruza-pozíció (H/L), csak olvasható | – |

A TVC-ben a CRTC „cursor” kimenete **nem kurzort rajzol, hanem megszakítást kér** (a látható kurzort szoftver rajzolja). Alapesetben a megszakítást a kép **utolsó pontjai** váltják ki: `R14·256 + R15 = 3839 = 59·64 + 63` (a 59. karaktersor utolsó oszlopa), és az R9 = R10 = 3, ezért az utolsó TV-sor utolsó „karaktere”.

#### 4.7.1 A (raszter-)megszakítás helyének átállítása

```
Ypos = megszakítási TV-sor (0..239), Xpos = oszlopbájt (0..63; SOHA ne legyen 0, a legjobb a 63)
 CharNo     = INT(Ypos / 4)
 TVLineNo   = Ypos − CharNo*4
 RasterPos  = CharNo*64 + Xpos
 R14 = RasterPos >> 8 ,  R15 = RasterPos & 255 ,  R10 = R11 = TVLineNo
```
**Soha ne programozd a cursort a karaktersor első pozíciójába** (R15 = 0, 64, 128, 192): ilyenkor a CRTC cursor-kimenetén „tüske” keletkezhet, ami **kétszeri megszakításkérést** jelent. [OS 8.2.1][PG]

```z80-asm
; [PG] mintája: a raszter-megszakítás az "HL" által adott (CRTC-sor*64)-1 bájtra
SET_RASTER_IT_POS:      ; HL = pozíció
        LD   A,14 : OUT ($70),A : LD A,H : OUT ($71),A    ; R14
        LD   A,15 : OUT ($70),A : LD A,L : OUT ($71),A    ; R15
        RET
; pl. 16 sorral a képernyő alja fölé:  LD HL,(50*64)-1 : CALL SET_RASTER_IT_POS
```
A [GRAF] sprite-mozgató programja ezt használja: `HL = ((Y+10) & ~3) * 16 + 1`, R14/R15-be, és R10 = R11 = a TV-sor (`(Y+10) & 3`) – így a sprite alatt kicsit lejjebb lesz a megszakítás, és **majdnem egy teljes képkockányi idő** marad a háttér visszaállítására, mentésére és az új sprite kirakására villogás nélkül (a képfrissítés fentről lefelé halad). Átállítás közben `DI … EI`.

A megszakítás hardveresen letiltható R10 b6,b5 = `01` beállításával. [OS 3.1]

Képfrissítési ütem: 20,096 ms (314 sor × 64 µs); az `R5 = 0` 312 sorra, R5 = 0 és R8 = 1 (interlace) szabványos 312,5 sorra állítja (50 Hz) – a képminőség romlásával. [OS 8.2.1]

#### 4.7.2 Függőleges hardveres scroll (képkezdő cím)

```z80-asm
; HL = eltolás 0..4095 (64 karaktersor × 64 bájt)
SET_SCREEN_START:
        LD   A,12 : OUT ($70),A : LD A,H : OUT ($71),A    ; R12
        LD   A,13 : OUT ($70),A : LD A,L : OUT ($71),A    ; R13
        RET
```
- `HL = 0`: a kép a VRAM 1. sorától indul; `HL = 256` → a 16. TV-sortól; `HL = 640` → a 40. TV-sortól [PG]. A példákból: **a képkezdő cím egysége a CRTC-karakter (=bájt) cím, a 64-gyel való léptetés 4 TV-sornyi (1 karaktersornyi) eltolást ad.**
- ⚠ A [PG] szövege szerint „a cím egyesével növelve folytonos függőleges scrollt kapunk, minden lépés 4 pixelsornyi”; ez ellentmond a saját példáinak (256 → 16. sor). A példák/CRTC-szervezés (MA6..MA11 = karaktersor) alapján a **+64 = 4 TV-sor**; a +1 értelmezése (bájtos eltolás) a forrásokban nincs kifejtve – a [GE] szerint a **vízszintes hardveres scroll még nincs megvalósítva**, csak a függőleges (ScrollUp/ScrollDown).

#### 4.7.3 Mind a 256 sor / a 25. sor megjelenítése

A 16 kB videómemóriából csak 240 sor látszik (a képkicsúszás elkerülésére); az utolsó 1 kB-hoz tartozó 16 sor a CRTC átprogramozásával megjeleníthető [OS 8.2.1]:
```
 OUT 112,6 : OUT 113,64    ; R6 = 64 karaktersor (256 TV-sor)
 OUT 112,7 : OUT 113,69    ; R7: függ. pozíció (a TV-től függően 68 vagy 69)
```
Az utolsó sorokba rajzolni a rendszer rutinjaival továbbra sem lehet (csak a videomemóriába való közvetlen írással/másolással). A 240–251. rasztersorba az OS könyve egy USR-rutinnal ír „25. sort”. A teljes (256 soros) képernyő mérete 16 384 bájt. [OS][PG]

> **Megjegyzés:** meleg RESET is újraprogramozza a CRTC-t (alapértékekre).

### 4.8 A 64k+ típus 4 képmemóriája

- A 64k+ típus **4×16 kB videómemóriát** tartalmaz (VID0..VID3): négy képernyő egyszerre tárolható. A bekapcsoláskor/RESET-kor csak az első bank tesztelődik/törlődik, a többi tartalma véletlen – használat előtt törölni kell. [PLUS]
- **Video lapozóregiszter: 0FH port (OUT)** (a 0CH..0FH címek ugyanezt tükrözik [HW]); csak a 64k+ típuson: [PLUS][OS Függelék 1][PG]

```
PORT 0FH:   b5 b4 | b3 b2 | b1 b0
            CRT   | LAP2  | LAP1
```
| Bitpár | Funkció | Értékek |
|---|---|---|
| b5,b4 | **melyik bank látszik a képernyőn** (azonnal hat) | `00` VID0 (`00H`), `01` VID1 (`10H`), `10` VID2 (`20H`), `11` VID3 (`30H`) |
| b3,b2 | melyik bank látszik a CPU-nak a **2. lapon** (ha 02H b5 = 0, azaz VID van ott) | `00` VID0, `01` VID1 (`04H`), `10` VID2 (`08H`), `11` VID3 (`0CH`) |
| b1,b0 | melyik bank látszik a CPU-nak az **1. lapon** (ha 02H b2 = 1) | `00` VID0, `01` VID1 (`01H`), `10` VID2 (`02H`), `11` VID3 (`03H`) |

A három választás független (pl. az 1. és a 2. lapon is lehet ugyanaz a bank). A BASIC mindig a 2. lapon keresztül éri el a videomemóriát. Példa: `OUT 15, 3*16 + 2*4` → a 4. képet látjuk, a 3.-ra írunk (a begépelés „vak”). [PLUS]
- A **VT-DOS** videókezelője munkaterületet tart a képernyő vége után a videomemóriában, ezért a 64k+ video-lapozás **VT-DOS alatt nem használható**. [VTDOS 4.5.1]
- A [PG] port-táblázata ezt „Bit 4-5: set VIDEORAM bank on 64k+; Value = (BANK − 1) × 16” alakban adja (a **megjelenített** bank, 1-től számozva); egyezik a fentivel.

### 4.9 Karakterek és szöveg a bitmapen

- A TVC-ben **nincs szövegmód**: minden karakter **8 × 10 pontos** mátrix, a rendszer rajzolja a bitmapre az aktuális színekkel (INK/PAPER). 1 karakter = 10 TV-sor; 24 karaktersor, soronként **64 / 32 / 16** karakter (G2 / G4 / G16). Egy karakter a videomemóriában **10, 20, ill. 40 bájt**. [OS 8.1][MUSZ]
- Karakterkészlet [MUSZ 4.4][OS 8.4]:
  - **96 fix** (ROM, 32..127 = `20H..7FH`), a ROM-ban a `C5B4..C973` területen (a 80H alatti karakterek 1.3 verziótól 9 bájtosak, a hiányzó legfelső bájt 0);
  - **32 újradefiniálható** (128..159 = `80H..9FH`): induláskor magyar ékezetes betűk (Á É Í Ó Ö Ő Ú Ü Ű á é í ó ö ő ú ü ű) és félgrafikus karakterek, + 3 „inverz” betű (`8FH` inverz A, `9EH` inverz C, `9FH` inverz S – a LOCK-kurzorok);
  - **64 szabad** (160..223 = `A0H..DFH`), induláskor üres (`00`) – saját karakterek.
  - A mátrixok a **`0740H..0AFFH`** RAM-ban vannak (10 bájt/karakter): a kód `c` (128..223) karakter címe = `0740H + (c−128)·10`. Egy bájt = egy pontsor, a **1 bit = tinta, 0 = papír**; a mátrix bitjei balról jobbra b7..b0. Meleg RESET újratölti őket. [OS 8.4.11][ROM-L]
  - **DEFC** rendszerhívás (0BH): `C` = karakterkód (80H..DFH), `DE` = 10 bájtos mátrix címe (hibakód `F8H`, ha nem definiálható); vagy közvetlenül írható a 0740H.. terület. [OS Függelék 12][PG]
  - [PG] „128-233” a definiálható kódok felső határánál **elírás**; az [OS]/[ROM-L] szerint `80H..DFH` (128..223).
- A VID_CHOUT a `20H`-nál kisebb és `0DFH`-nál nagyobb kódokat nem veszi figyelembe, kivéve CR (`0DH`) és LF (`0AH`) – a CR a képernyő bal szélére állítja a „tollat” ugyanabban a sorban, az LF 10 TV-sorral lejjebb viszi (nincs scroll). [OS 8.4.1]
- **V_FLAG** (`0B50H`): b0 = 1: a karakter „tinta” pontjai nem íródnak (színtelen tinta); b1 = 1: a „papír” pontjai nem íródnak (átlátszó papír); 3 → semmi sem íródik. [OS 8.3]
- **L_MODE** (`0B4BH`): a pont/vonal kiírásának logikai művelete a videomemória-tartalommal: 0 felülírás, 1 OR, 2 AND, 3 XOR (2/4 színű módban a paletta-sorszámra, 16 színűben magukra a színekre). ⚠ Az [UPM] a 1 = AND, 2 = OR sorrendet adja – az [OS]/[PG]/[BSEG] szerint 1 = OR, 2 = AND (a mérvadó az OS-könyv).
- **L_STYLE** (`0B4CH`): vonaltípus; a [PG]/[BSEG] 14 mintát (1..14) ábrázol, az [OS] 11. függeléke és az [UPM] többet ír (0..16 ill. 1..16). A pontos mintákat a gép nem dokumentálja egységesen – a BASIC `SET STYLE n` értékeit használd. Lásd 5.2.
- A videó rendszerhívások a koordinátákat **1024 × 960-as logikai pontrácsban** kapják (bal alsó sarok = 0,0; X 0..1023, Y 0..959), függetlenül a módtól. A fizikai pont ebből osztással adódik (a BASIC 1.3-tól kerekítéssel, az 1.2 csonkítással): G2 = 2 logikai pont/pixel vízszintesen, G4 = 4, G16 = 8; függőlegesen mindig 4 (960/240). [OS 8.4][PLUS][OS 8.5]
- A videó driver által kirajzolt karakterek **nem kerülnek be az editor ASCII-képmásába**, így az editor nem „látja” őket. [OS 8.4.1]

---

## 5. Az operációs rendszer hívásai (RST 30H "funkcióhívások")

### 5.1 Hívási konvenció

```z80-asm
        LD   C,'*'          ; paraméterek BC, DE (C) regiszterekben
        RST  30H
        DEFB 01H            ; funkciókód a RST után közvetlenül (VID_CHOUT)
        ; visszatérés: A = hibakód (0 = nincs hiba)
```
- **A funkciókód a RST 30H utasítást követő bájt** (nem regiszter). A `0001BH` segédrutin (`LD (001FH),A / RST 30H / DB nn / RET`) az A-ban lévő kóddal hív. [OS 4.2][ROM-L]
- **Funkciókód felépítése:** `b7` = irány (0 = output, 1 = input) · `b6..b4` = **funkcióosztály** · `b3..b0` = a funkció sorszáma az osztályon belül. [OS 4.2]

| Osztály | Név | Alap-eszköz |
|---|---|---|
| 0 | video | képernyő |
| 1 | billentyűzet | billentyűzet |
| 2 | editor | képernyőszerkesztő |
| 3 | hang | hanggenerátor |
| 4 | nyomtató | Centronics |
| 5 | kazetta | magnó (floppy-kártya esetén floppy) |
| 6 | csatolókártya | soros vonal / kártya |
| 7 | kernel | – (nem irányítható át) |

- Közös funkciók minden eszközön: **0** = megszakításkiszolgáló (ne hívd), **1** = karakter I/O (`C` = karakter), **2** = blokk I/O (`DE` = cím, `BC` = hossz), **3** = megnyitás/létrehozás, **4** = lezárás. [OS 4.2]
- **Paraméterek: `BC`, `DE`.** Eredmény: `A` = hibakód (0 = ok; a DE, BC csak A=0 esetén érvényes), `DE`/`BC` az eredmény. **`HL`, `IX`, `IY`, `AF'` és a másodlagos regiszterkészlet megmarad**; `A`, `BC`, `DE`, `AF` változhat. Nemlétező kód: A = `FFH`. [OS 4.2]
- A hívás alatt a lapozás `70H` (U0,U1,U2,SYS) lesz, kilépéskor a `P_SAVE` szerint áll vissza; a hívás előtt a stack nem lehet a 2./3. lapon. A rendszerhívások **lassúak** (értelmezés, ellenőrzések) – sebességkritikus helyen közvetlen hardverkezelés kell. [GK 4.4][OS 2.5]
- Hibás ROM-hívási kísérletre az **RST 10H** (A = hibakód) BASIC-hibát generál; assemblyben egyszerűen vizsgáld az A-t.

### 5.2 Video osztály (0)

| Kód | Név | Bemenet | Megjegyzés / hiba |
|---|---|---|---|
| `01H` | **VID_CHOUT** | `C` = karakter | az aktuális „toll”-pozícióba (a karakterdoboz bal felső pontja) rajzol az INK/PAPER/V_FLAG/L_MODE szerint; ha a jobb szélen nem fér ki (8 pont), 10 sorral lejjebb a bal szélre ír; ha az alján nem fér ki (10 sor), nem ír ki. Nincs scroll. CLS után előbb pozicionálni kell (`PLOT`/BTEXT/BABS). |
| `02H` | **VID_BKOUT** | `DE` = cím, `BC` = hossz | karakterblokk kiírása VID_CHOUT-tal |
| `03H` | **BTEXT** | `B` = oszlop (1..64/32/16), `C` = sor (1..24) | szöveg-pozicionálás (bal felső 1,1); 0 → az a koordináta nem változik; sosem húz vonalat; hiba `F9H` |
| `04H` | **VMODE** | `C` = 0 (G2), 1 (G4), 2 (G16) | törli a képernyőt, alaphelyzetbe állítja a drivert és az editort, palettát állít; hiba `F7H` |
| `05H` | **CLS** | – | papírszínnel kitölt; toll (0,0) = **bal alsó sarok**, sugár ki; az ASCII-képernyő törlődik; editor-kurzor 1,1 |
| `06H` | **BABS** | **`BC` = X, `DE` = Y** | abszolút pozíció; X 0..1023, Y 0..959, (0,0) = bal alsó; ha a sugár be van kapcsolva, **vonalat húz**; hiba `F9H` |
| `07H` | **BREL** | `BC` = ΔX, `DE` = ΔY (előjeles) | relatív pozíció (vonalhúzás ha a sugár be); `F9H` |
| `08H` | **BON** | – | sugár be + pont az aktuális helyre (INK, L_MODE) |
| `09H` | **BOFF** | – | sugár ki |
| `0AH` | **FILL** | – | árasztásos kitöltés az aktuális sugárpozícióból az INK színnel; rekurzív, a rendszerverem alsó határát (`ST_LIMIT`) ellenőrzi; lefelé haladva kevesebb vermet használ |
| `0BH` | **DEFC** | `C` = kód (80H..DFH), `DE` = 10 bájt | karakterdefiníció; hiba `F8H` |
| `0CH` | **PAL** | `DE` → 4 bájt (paletta-kódok) | 2/4 színű módban a 60H..63H beállítása |
| `0DH` | **@POLY** (BASIC 2.0/64k+) | `DE` → paramétertábla | sokszög: 1 bájt függ. nagyítás (`40H` = 1:1), oldalszám, rajzolandó oldalak száma (0..20), 2 bájt X- és 2 bájt Y-eltolás |
| `0EH` | **@ELLIP** (2.0/64k+) | `DE` → paramétertábla | ellipszisív (középpont = sugárpozíció) |

- ⚠ **A BABS/BREL paraméterkiosztása a forrásokban ellentmond:** az [OS] szöveg és a ROM-lista (`BC` = X, `DE` = Y), a [GK] is így adja; a [PG] táblázata `DE` = X, `BC` = Y; az [UPM] BREL-nél `DE` = Y, `IX` = X. **Mérvadó: `BC` = X, `DE` = Y** (a ROM-lista a BREL/BABS rutinban „BC-be X, DE-be Y”). A [OS] Függelék 12 egyik sora (`DE = Y, BC = X`) ezzel egyezik.
- ⚠ A DEFC szövege az [OS]-ben „D = karakterkód”, a függelékben és a [PG]-ben `C`. **Mérvadó: `C`.**
- A rendszer a „tollat” a (X,Y) logikai pontokban számítja; fizikai pozíció: lásd 4.9.
- A vonalhúzás az INK, PAPER (szaggatott vonalnál a „kihagyott” darabok színe), L_MODE, L_STYLE szerint történik; 2.0-tól egy vonal első képpontját nem rajzolja ki (sokszög XOR módhoz).
- Vonal rajzolása: sugár ki → BABS kezdőpont → BON → BABS végpont. Töröttvonal: BON után több BABS/BREL. [OS 8.4.6]

Példa (a [PG] alapján):
```z80-asm
        LD   C,2 : RST 30H : DB 04H          ; VMODE: Graphics 16
        LD   BC,$0107 : RST 30H : DB 03H     ; BTEXT: oszlop 1, sor 7
        LD   DE,TEXT : LD BC,27 : RST 30H : DB 02H   ; szöveg
```

### 5.3 Billentyűzet (1) és editor (2) osztály

| Kód | Név | Paraméter / eredmény |
|---|---|---|
| `91H` | **KBD_CHIN** | vár egy billentyűre; `C` = kód; hiba `F5H` (CTRL+ESC = STOP; közben `STOP_FLAG` = FFH). Nem villogtatja a kurzort. |
| `93H` | **KBD_STATUS** | `C` = `FFH` ha van beolvasható karakter, `00` ha nincs |
| `20H`/`A0H` | ED_INT | kurzor villogtatás (IT-rutin) |
| `A1H` | ED_CHIN | editor karakter-input |
| `21H` | ED_CHOUT | editor karakter-output (`C`) |
| `A2H` / `22H` | ED_BKIN / ED_BKOUT | blokk (`DE`, `BC`) |
| `23H`/`A3H` | CPOS | `B` = oszlop, `C` = sor; hiba `F6H` |
| `24H`/`A4H` | CFIX | kurzorpozíció megjegyzése |
| `14H` | **@FKEY** (2.0) | `C` = feladatbillentyű (0..9), `DE` → string (hossz + szöveg; összesen 100 bájt jut); kimenet `A` = hiba, `DE` → aktuális string |

STOP: az OS-funkciók `F5H`-t adnak vissza, amíg a **`STOP_FLAG` (`0B16H`)** nincs törölve; BASIC törli, **gépi kódú programnak kell törölnie**. [OS 9.2]

Az **editor** logikai eszköz: a képernyő szövegét (az `0100H`-tól lévő ASCII-másolatot) szerkeszti; közvetlenül írja a videomemóriát (nem veszi figyelembe a V_FLAG-et). Szerkesztőkódok: RIGHT/CTRL+D `04H`, LEFT/CTRL+S `13H`, UP/CTRL+E `05H`, DOWN/CTRL+X `18H`, TAB/CTRL+I `09H`, CTRL+K `0BH` (sormaradék törlése), CTRL+N `0EH` (sorbeszúrás), CTRL+Y `19H` (sorkiejtés), INS `16H`, DEL `08H`, SHIFT+DEL `07H`, ESC `1BH`, RETURN `0DH`, CTRL+J `0AH` (kurzor le, scroll). A VMODE/CLS az editort alaphelyzetbe állítja; editor 16/32/64 karakteres módban dolgozik.

### 5.4 Hang osztály (3)

| Kód | Név | Bemenet |
|---|---|---|
| `33H` | **TONE_SET** | `B` = időtartam (20 ms egység, ±20 ms bizonytalanság), `C` = amplitúdó (0..15), `DE` = PITCH (0..4095) |

Az `SND_IRQ` (`0B15H`) szerint az új hívás megszakítja az előzőt (`FFH`) vagy megvárja (`0`); az `SND_ACTIVE` (`0B14H`) = `FFH` amíg szól. Az időtartamot a ROM a hang-megszakítással méri. `DE = 4095`: nincs hang. (Hanghardver részletei a 10. fejezetben.) [OS 11]

### 5.5 Nyomtató (4), kazetta (5), soros (6) – lásd 12. fejezet

| Kód | Név |
|---|---|
| `41H` / `42H` | PAR_CHOUT (`C`) / PAR_BKOUT (`DE`, `BC`) |
| `D1H` `51H` `D2H` `52H` `D3H` `53H` `D4H`/`54H` `D5H` | CAS_CHIN, CAS_CHOUT, CAS_BKIN, CAS_BKOUT, CAS_OPEN, CAS_CRTE, CAS_CLOSE (olv./ír.), CAS_VERIFY |
| `E1H` `61H` `E2H` `62H` `E3H`/`63H` `E4H`/`64H` | SER_CHIN, SER_CHOUT, SER_BKIN, SER_BKOUT, RS232_SET, RS232_CLOSE |

### 5.6 Kernel (7. osztály, nem irányítható át; a B7 közömbös)

| Kód | Név | Bemenet / kimenet | Hiba |
|---|---|---|---|
| `71H`/`F1H` | **HI_MEM_SET** | `DE` = lefoglalandó méret → `DE` = a puffer kezdőcíme | `FBH` ha nem marad ≥2 kB a verem után (HI_MEM ≥ `1EACH` marad); `DE=0` nem változtat |
| `72H`/`F2H` | EXP_DIRECT | `B`=FFH input, egyéb output; `C` = egységszám; `DE` → kártyanév (hossz+név) | `FDH` |
| `73H`/`F3H` | **I/O_DIRECT** | `D`=FFH input, egyéb output; `B` = osztály; `C` = eszköz | `FEH` |
| `74H`/`F4H` | SLOT_NUM | `DE` → kártyanév, `C` = egységszám → `C` = csatlakozószám | `FDH` |

Memóriafoglalás gépi kódnak: `POKE 2841,255 : POKE 2842,124` (HI_MEM = `7CFFH`) és utána **RUN** (a BASIC a HI_MEM-et NEW/RUN-nál veszi figyelembe). [OS 7.1]

### 5.7 I/O hozzárendelés (átirányítás)

Az `IN_TABLE` (`0B00H`) és `OUT_TABLE` (`0B08H`) osztályonként 1 bájtot tartalmaz (relatív cím = osztály): az érték az eszköz. Alap: minden osztály önmagára mutat (billentyűzet-input = 1, editor = 2, kazetta = 5, csatolókártya = 6, video-output = 0, nyomtató-output = 4); nem értelmezett: `FFH`. A 7. elem (`0B07H` / `0B0FH`) = melyik csatlakozó a 6. osztályé (0..3, `FFH` = nincs). **Közvetlen hozzárendelés:** `80H..83H` = az adott csatlakozó (floppy-kártya esetén a kazettahívások mind a floppyra mennek). Pl. `POKE 2828,2` → az LPRINT a képernyőre; `POKE 2828,4` visszaállít; `POKE 2828,6` + `POKE 2831,x` soros vonal. Hibánál az alap-hozzárendelés visszaáll (közvetlen hozzárendelés kivételével). Láncolás nem működik. [OS 4.3]

### 5.8 Hibakódok (összefoglaló)

| Kód | Jelentés |
|---|---|
| `FFH` nem létező funkció · `FEH` I/O hozzárendelési hiba · `FDH` nincs ilyen kártya · `FCH` blokk I/O: LAP3 kijelölése · `FBH` nincs elég memória · `FAH` blokk I/O: HI_MEM átlépése (csak a 1.2 ellenőrzi) |
| `F9H` nem létező képpont/sugárpozíció · `F8H` nem definiálható karakter · `F7H` nem létező grafikus mód · `F6H` nem létező kurzorpozíció · `F5H` STOP (CTRL+ESC) |
| `F4H` paritás · `F3H` keret (STOP bit) · `F2H` túlfutás (soros) |
| `ECH` fájl vége · `EBH` újabb OPEN nyitott fájlnál · `EAH` CRC · `E9H` nincs nyitott fájl · `E8H` ellenőrzési hiba · `E7H` belső/hibás bájtszám · `E6H` védelem megsértése · `E5H` hibás blokksorszám (kazetta) |

---

## 6. Billentyűzet és botkormány

### 6.1 Hardver és közvetlen olvasás

- **10 sor × 8 oszlop mátrix.** A **03H port alsó 4 bitje** (0..9) választja a sort (aktív 0 sorvezeték), a **58H port** adja az oszlopokat: **lenyomott gomb = 0**. A 03H b7,b6 a bővítőkártya-memória (IOMEM) választása, ezért **mindig a `0B11H` tükörből** állítsd össze. [OS 9.1][GK]
- A gombok nincsenek diódával szétválasztva: 2-nél több egyidejű gomb téves kódot adhat (pl. A+D+E → „e” és „q”). Játékban úgy válassz irányító gombokat, hogy ne legyenek egy sorban/oszlopban. [OS 9.1]
- A SHIFT, CTRL, ALT, LOCK a mátrixban **nem** állít be bitet a PICTURE-ben; hatásuk a LOCK_KEY-n át jut a kódokba (ezek a mátrix 6./7. sorában olvashatók közvetlenül).

### 6.2 A mátrix kiosztása (b7 → b0)

| Sor | b7 | b6 | b5 | b4 | b3 | b2 | b1 | b0 |
|---|---|---|---|---|---|---|---|---|
| 0 | `!` 4 | `'` 1 | £(?)| `/` 6 | `&` 0 | `"` 2 | `+` 3 | `%` 5 |
| 1 | `=` 7 | Ö | Ó | `#` `*` | Ü | `)` 9 | `(` 8 | `^` |
| 2 | R | Q | `@` | Z | `$` `:` | W | E | T |
| 3 | U | P | Ú | `{` `[` | Ő | O | I | `}` `]` |
| 4 | F | A | `>` `<` | H | `\` | S | D | G |
| 5 | J | É | Ű | RETURN | Á | L | K | DEL |
| 6 | V | Y | LOCK | N | SHIFT | X | C | B |
| 7 | M | `=`(`-`) | SPACE | CTRL | ESC | `.` `:` | `,` `?` | ALT |
| 8 | – | LEFT | RIGHT | ACC | FIRE | DOWN | UP | INS |
| 9 | – | LEFT | RIGHT | ACC | FIRE | DOWN | UP | – |

(A forrásokban a nyomtatott 0. sor b5 és az 5. sor b3 jele OCR-hibás/ellentmondó: [GK]/[PG] eltérően ad. A **8. és 9. sor** – a botkormányok – egyértelmű.) Sor 8 = beépített botkormány **és** az elülső (jobb) külső csatlakozó; sor 9 = hátsó (bal) külső botkormány. ACC = gyorsító gyűrű („második tűz”). [OS 9.1, Függ. 13]

### 6.3 A PICTURE rendszerváltozó (a ROM-IT tölti)

- `PICTURE` = `0B51H..0B5AH` (dec. 2897..2906), 10 bájt = a 10 mátrixsor, **lenyomott gomb = 1** (a ROM megszakítás 20 ms-onként frissíti, tehát csak futó ROM-IT mellett érvényes!). Az előző letapogatás: `OLDPICT` `0B5BH`. [OS 9.2]
- Joystick 1 (sor 8) = `0B59H` (2905), joystick 2 (sor 9) = `0B5AH` (2906). **Bitek (PICTURE-ben, 1 = aktív):** `INS` = 01H, `UP` = 02H, `DOWN` = 04H, `FIRE` = 08H, `ACC` = 10H, `RIGHT` = 20H, `LEFT` = 40H. [PG][GRAF][OS 9.4]
```z80-asm
        LD   A,($0B59)     ; joystick #1 (PICTURE 8. sor)
        AND  64            ; LEFT
        CALL NZ,MOVE_LEFT
        LD   A,($0B59)
        AND  32            ; RIGHT
        CALL NZ,MOVE_RIGHT
        LD   A,($0B59)
        AND  8             ; FIRE
        CALL NZ,FIRE
```
- Ugyanezek a biteket a **58H portról** olvasva **fordítottak** (0 = lenyomva) – ezt a [GK] PR17 mintája használja: `DI : LD A,(0B11H) : AND F0H : OR sor : OUT (3),A : IN A,(58H) … EI`.
- ⚠ A [GRAF] példaprogramjaiban a joystick tesztek (`AND JOY_DOWN / JP Z,MOVE_DOWN`, `AND JOY_LEFT / JP Z,…`) logikája a PICTURE-féle „1 = aktív” szemantikához képest következetlen (egyes tesztek `JP Z`); gyakorlatban `AND maszk / JP NZ` a helyes PICTURE-nél.
- Játékhoz a PICTURE vizsgálata kedvezőbb, mint az INKEY$/KBD_CHIN: több gomb egyszerre, ferde mozgás. [OS 9.4]

### 6.4 Billentyűkódok, LOCK, auto-repeat

- `LOCK_KEY` (`0B66H`): b0 = CAPS LOCK (CTRL+LOCK, „C” kurzor), b1 = SHIFT LOCK (SHIFT+LOCK, „S”), b3 = ALT LOCK (ALT+LOCK, „A”). A lock-kurzor karakterek: normál `7FH`, CAPS `9EH`, SHIFT `9FH`, ALT `8FH`.
- `DELAY_KEY` (`0B65H`) = késleltetés az ismétlés előtt, `RATE_KEY` (`0B67H`) = ismétlési ütem, 20 ms egységben. Botkormánynál az irányok kódjai váltakozva ismétlődnek.
- **CTRL+ESC** = STOP: `STOP_FLAG` = `FFH`. **CTRL+P** = HOLD (a ROM-IT-be „beragad” egy gombnyomásig; `HOLD_DIS` = `FFH` tiltja). [OS 9.2]
- Ékezetes kódok: `90H`=á … `98H`=ű (kisbetűk `90H..98H`), nagybetűk (SHIFT) `80H..88H`; ALT+számjegyek `A0H..A9H`, ALT+betűk `B1H..CAH`, ALT+ékezetesek `D0H..D8H`, CTRL+ékezetesek `CFH..DFH` körül (a teljes táblázat a 15. fejezetben).
- Joystick-kódok KBD_CHIN-nél: elülső/beépített: UP `05H`, DOWN `18H`, RIGHT `04H`, LEFT `13H`, FIRE `06H`, ACC `01H`; hátsó: UP `E5H`, DOWN `F8H`, RIGHT `E4H`, LEFT `F3H`, FIRE `E6H`, ACC `E1H`.

---

## 7. Megszakítás

- A Z80 **IM 1**-ben fut; a TVC hardvere más módot nem enged. Az INT a **0038H** címre ugrik. [OS 2.1, 3.2]
- Az INT oka háromféle lehet: (1) a **hanggenerátor kimenetének 1→0 átmenete** (hang-IT, ha az 05H port b5 = 1), (2) a **CRTC cursor-kimenete** (alapból képenként egyszer, 20,096 ms), (3) **bővítőkártya** (CSTL0..3). A hang- és cursor-IT **logikai VAGY**, szoftveresen nem megkülönböztethető, ezért a kettő egyszerre nem használható: **tiltsd a hang-IT-t** (05H b5 = 0), ha `HALT`-tal vársz a képkockára. [OS 3.1][GRAF 12]
- **Nyugtázás:** írás a **07H portra** (bármilyen érték) törli a cursor/hang IT-t. Az **59H port olvasása**: b4 = 0 → cursor/hang IT függő; b3..b0 = 0 → CSTL3..0 függő. Kártya-IT engedélyezés/törlés: 58H..5BH port b7. A hang-frekvenciaosztó alaphelyzetbe állítása pontos időzítéshez: **5BH port olvasása**. [OS 3.1]
- **A ROM-megszakításkezelő** (`0038H` → ROM): lapoz `70H`-t, szolgálja ki az `INT_DES` (`0B10H`, alap `FCH`) szerinti eszközöket (video, billentyűzet, editor-kurzor, hang…), **növeli az `INTINC` (`0B1DH`) 16 bites számlálót**, frissíti a billentyűzetet (`PICTURE`), **írja a keretszínt a BORDER-ből**, a végén `INT_EXIT` (`0B41H`): lapozás visszaállítása a P_SAVE-ből, `POP AF`, **`EI`**, `RET`. [OS 3.2, Függ. 3][ROM-K]
- **Saját megszakításkezelő:** a `0038H` RAM-beli kód módosításával a saját rutint hívhatod az OS előtt (ügyelve a lapozásra, regiszterekre és a visszaugrásra az OS-rutinba); vagy az egész kezelőt lecserélheted (az [OS] szerint a `0038H`-n induló RAM-beli kód, ill. az abban lévő ROM-ugrás átírásával – „súlyos következményekkel”). Az [GRAF] szerinti 3. módszer: **a rendszermegszakítás végét saját rutinra irányítani** (a TVC Boing Ball Demo így játssza a zenét 20 ms-enként). [OS 3.1–3.2][GRAF 12]
- **Képszinkron**: `HALT` – a következő megszakításig vár (20 ms). Idő mérésére: INTINC (túlcsordulás 65536·20 ms ≈ 1311 s), vagy `HALT`-ok száma. [GRAF 12]
- A Z80 **NMI**-t a TVC alapegysége nem használja (csak bővítő egységek). [HW 2.2.1]
- Megszakítás tiltásáról: a VT-DOS/UPM saját órát (1/50 s) vezet; 1/50 s-nál hosszabb ideig ne tiltsd az IT-t. [VTDOS 4.2.5]

---

## 8. Portok, rendszerváltozók, szabad területek

### 8.1 A portok teljes listája

Csak az alsó 8 címbitet dekódolják; a TVC **128 portcímet** használ (a mirror-címek külön jelölve). [HW 2.2.3, 4.2.1][PG]

| Port (hex/dec) | R/W | Funkció |
|---|---|---|
| `00H` (0) | W | **Border-szín**: b7 I, b5 G, b3 R, b1 B (a ROM-IT a `BORDER`-ből írja!) |
| `01H` (1) | W | nyomtató párhuzamos adat |
| `02H` (2) | W | **memórialapozás** (b7,b6 LAP3; b5 LAP2; b4,b3 LAP0; b2 LAP1) – tükör: `P_SAVE` (`0003H`) |
| `03H` (3) | W | b3..b0: **billentyűzet-sor** (0..9); b7,b6: bővítőkártya IOMEM-választás (CSTL0..3 = 00..11) – tükör `0B11H` |
| `04H` (4) | W | hang **PITCH alsó 8 bit** |
| `05H` (5) | W | b3..b0: PITCH felső 4 bit; **b4: hangjel engedélyezés (1 = szól, 0 = néma, DAC-mód)**; **b5: hang-IT engedélyezés**; b7,b6: magnómotor (b6 bal, b7 jobb csatlakozó) – tükör `0B12H` |
| `06H` (6) | W | b1,b0: **grafikus mód** (00 = G2, 01 = G4, 1x = G16); b5..b2: **hang-amplitúdó** (0..15); b7: nyomtató-STROBE (0 az aktív) – tükör `0B13H` |
| `07H` (7) | W | cursor/hang-megszakítás törlése (érték közömbös) |
| `0CH..0FH` | W | **video lapozóregiszter (csak 64k+)**: b5,b4 megjelenített bank, b3,b2 bank a 2. lapon, b1,b0 bank az 1. lapon |
| `10H..1FH` | R/W | 0. bővítőhely (soros kártya: `10H` adat, `11H` USART parancs/állapot) |
| `20H..2FH` | R/W | 1. bővítőhely (`20H`, `21H`) |
| `30H..3FH` | R/W | 2. bővítőhely (`30H`, `31H`) |
| `40H..4FH` | R/W | 3. bővítőhely (`40H`, `41H`) |
| `50H` (80) | W | magnó kimenet: az írás egy flip-flopot billent (érték közömbös); `51H..57H` ugyanaz |
| `58H` (88) | R | **billentyűzet-oszlopok** (0 = lenyomva) – előtte sorválasztás a 03H-n; W b7: 0. kártya IT-engedélyezés/törlés |
| `59H` (89) | R | b4: cursor/hang IT függő (0 = aktív), b3..b0: CSTL3..0 IT függő; **b5: magnó adat; b6: fekete-fehér(0)/színes(1) kapcsoló; b7: nyomtató ACK**; W b7: 1. kártya IT |
| `5AH` (90) | R | kártyaazonosítók: b1,b0 = 0. hely, b3,b2 = 1., b5,b4 = 2., b7,b6 = 3.; `00` soros, `10` floppy, `01` nem használt (VGB), `11` üres; W b7: 2. kártya IT |
| `5BH` (91) | R | **hang-frekvenciaosztó törlése** (olvasni kell, pontos időzítéshez); W b7: 3. kártya IT |
| `5CH..5FH` | | tükör: `58H..5BH` |
| `60H..63H` (96..99) | W | **paletta-regiszterek** 0..3 (b6 I, b4 G, b2 R, b0 B); `64H..6FH` ugyanaz |
| `70H` (112) | W | CRTC regiszterválasztás (b4..b0) |
| `71H` (113) | R/W | CRTC regiszter adat; `72H..7FH` ugyanaz |
| `80H..9FH` | | a (meg nem valósult) TV játék modulnak fenntartva |
| `A0H..FFH` | | nem használt |

- A TVC nem használ 80H..FFH alatti portot a fentieken túl; **a portok vegyes bitjeit mindig a tükörrel együtt írd** (03H, 05H, 06H).
- Az **I/O memória (`EXT`)** a bővítő kártyák memóriája a 3. lapon, lásd 2.3.

### 8.2 Bővítőkártyák

- Csatlakozók balról jobbra: **CSTL3, CSTL2, CSTL1, CSTL0**; a CSTL0 a jobb oldali. Port-tartomány kártyánként 16 (`10H`, `20H`, `30H`, `40H`-től), a kártya ROM/RAM-ja 8 kB (`C000H..DFFFH`, ha EXT van a LAP3-on és a 03H b7,b6 kiválasztja). [OS 4.1][HW]
- Az inicializálás a kártyaazonosítót (5AH) vizsgálja; azonosított kártya táblázata a `0040H`, `0070H`, `00A0H`, `00D0H` címen: 0. bájt = azonosítónév hossza, 1..6 név, 7 = egységszám; majd 40 bájt puffer (hívásnál `IX` erre mutat). Ismert nevek: `RS232` (soros), `DISK` (floppy). A kártya ROM-jának formátuma (MOPS-fejléc): `C000H` `'MOPS'`, `C004H` névhossz, `C005H` név (6 bájt), `C00BH` inicializáló rutin címe, `C00DH` funkciók száma, `C00EH` megszakításrutin, `C010H` karakter-I/O, `C012H` blokk-I/O, `C014H..` további funkciók. **Azonosított kártya megfelelő ROM-tartalom nélkül a gépet működésképtelenné teszi.** [OS 4.1]
- A MOPS-azonosító a programmodulnál is: `'MOPS'` (`4DH 4FH 50H 53H`) a `C000H`-n → az OS a `C004H`-re ugrik; a modulnak kell lapoznia (U0-t a LAP0-ra) és engedélyeznie az IT-t, törölni a WARM_FLAG-et. A modul belépési pontja a ROM-ban: `0C30DH`: `LD A,20H / OUT (2),A` (SYS,RAM,RAM,CART) → `0C311H`. [OS 2.4][PLUS]

### 8.3 Szabadon használható területek (összefoglaló)

| Terület | Méret | Feltétel |
|---|---|---|
| `0100H..06FFH` (ASCII képernyő) és `0700H..073FH` | 1600 B | ha nem használsz editor/BASIC-képernyőszerkesztőt (a 2.0/64k+ kapcsolódási pontok miatt a `0700H..` részt kerüld) |
| `0740H..0AFFH` | 960 B | ha nem használod a 128..223 kódú karaktereket |
| `0BF0H..0E47H` | 600 B | ha nincs kazetta-/fájlművelet (MDD/CLI is ezt használja!) |
| `0E48H..0E97H` | 80 B | editor munkaterület – szabad |
| `0EACH..16ABH` | 2048 B | rendszer verem; egy része használható, ha kevés a veremhasználat (10 egymás utáni PUSH/CALL ≈ 40 B) |
| `16ACH..19EEH` | 835 B | BASIC munkaterület – szabad, ha nem használsz BASIC/ROM funkciót |
| `19EFH..HI_MEM` | ~42 kB | felhasználói program (BASIC program is itt kezdődik) |
| U3 `C000H..FFFFH` | 16 kB | lapozással (`B0H`), a BASIC nem használja |
| `0040H..00FFH` | | bővítőkártya-táblák – csak ha nincs kártya |

---

## 9. Gépi kódú program indítása, betöltése, visszatérés BASIC-be

### 9.1 A BASIC program tárolási formátuma (ezt használják a „beágyazott” gépi kódú programok)

A BASIC program a `TEXT`/`VLOMEM` címen (alap: `19EFH` = 6639) kezdődik; minden sor [BSEG Adatábrázolás]:

```
1 bájt   a sor hossza + 1, azaz a következő sorig való távolság (a hossz-bájtot is beleértve)
2 bájt   sorszám (kis bájt elöl)
n bájt   tömörített sor (kulcsszavak helyett 1 bájtos tokenek, b7 = 1; DATA, string, REM nem tömörített)
1 bájt   FFH sorvégjel
...
1 bájt   00H a program végén  (utána a szimbólumtábla kezdődik)
```
Tokenek (részlet [PLUS 1. függelék]): `0DDH` = PRINT, `96H` = `(`, `95H` = `)`, `0EFH` = GOTO, `0D8H` = RUN, `0F9H` = CLS, `0EEH` = GRAPHICS, `0E0H` = OUT, `0DEH` = POKE, `0D1H` = EXT, `0FCH` = REM, `0FDH` = `:`, `0FEH` = `!`, `0FFH` = sorvég. A 128–159 kódú karakterek a változónevekben 128-cal kisebb kódra tömörülnek.

### 9.2 Az „önindító” BASIC-fejléc + gépi kód (a [GRAF] módszere)

A `10 PRINT USR(7000)` sor tokenekkel és a gépi kód ugyanabban a fájlban, `ORG 6639`-cel. TVC Studióval (`.cas` fájl, beágyazás BASIC-betöltőbe) vagy más assemblerrel fordítható; a `.cas`-t emulátorba betöltve (`WinTVC`, `PCZ80TVC`) vagy WAV-ra konvertálva valódi gépbe töltve RUN-nal indul:

```z80-asm
        ORG     6639                    ; a BASIC program kezdőcíme
        ; --- BASIC fejléc: 10 PRINT USR(7000) ---
        DB      $0F,$0A,$00,$DD         ; sorhossz (15), sorszám 10, PRINT
        DB      ' USR'                  ; szóköz + "USR"
        DB      $96                     ; "("
        DB      '7000'
        DB      $95,$FF                 ; ")" és sorvég
        DS      346,$00                 ; kitöltés: 6639+15+346 = 7000
        ; --- gépi kód a 7000-es (1B58H) címen ---
INIT:   ...
        RET                              ; vissza a BASIC-be (kiírja a HL-t)
        END
```
- A **kitöltés** úgy számolandó, hogy a gépi kód éppen az `USR(...)`-ben megadott címre essen: `cím − (6639 + 15)` bájt nulla. (A [GRAF] `6659`-es változata szövegben 5 nullát ír, a 2023-as listában `DB 0,0,0,0` = 4 szerepel – 6659-hez 5 kell: 6639+15+5. Használd a 7000-es változatot vagy számolj.)
- A BASIC `USR` a visszatéréskor **a HL tartalmát jeleníti meg** (előjeles egész). [BSEG USR]
- A [GRAF] mintái `LD A,$50 … OUT (2),A` után a futás végén `LD A,$70 … OUT (2),A`-val állítják vissza a lapozást, és `RET`-tel mennek vissza a BASIC-be.

### 9.3 USR és EXT – a BASIC és a gépi kód kapcsolata

- **`USR(X[,Y])`**: `X` = a szubrutin címe; `Y` (ha van) a hívás előtt a `HL`-be kerül; a függvény értéke a rutin végén a `HL`. Szabadon használható: `HL, BC, DE, AF, DE', AF', C'`. **A BASIC állapotát hordozza:** `IX` = a BASIC változóterület kezdete, `IY` = a BASIC verem utolsó bájtja, `HL'` = a forrásprogram következő eleme, `B'` = az aktuális token – ezeket **vissza kell adni változatlanul**, ha `RET`-tel térsz vissza BASIC-be. A rutinnak `RET`-re kell végződnie. [BSEG][PLUS]
- **`EXT n,hl,de,bc`** (n = 0..6): az `USRTAB` (`0021H`, 2 bájt/elem) n-edik címét hívja; a paraméterek a HL, DE, BC regiszterekbe kerülnek; **érték nem adható vissza**; 0 cím = üres utasítás. `EXT3`/`EXT4` ütközik a Videoton debuggerrel (RST 28H); az `EXT5`/`EXT6` címeit a BASIC 1.2/1.3 `SOUND` utasítása elrontja (hiba, 2.0-tól javítva). [OS 5][PLUS]
- A gépi kód szokásos beültetése BASIC-ből: `DATA` + `READ`/`POKE` ciklus. A `LOMEM n` utasítással a BASIC programterület kezdete följebb tolható, hogy a gépi kód a régi kezdőcímen (6639..) a NEW/LOAD hatására se vesszen el; a `VLOMEM` (`1720H`) is átírható. Példa [OS 4.2.1]: `10 LOMEM 6674 : POKE 5920,18 : POKE 5921,26` (VLOMEM = `1A12H`). Az `EXT0`-t `POKE 33,lo : POKE 34,hi` állítja. [OS 4.2.1]
- **Fontos:** a nem szabványos kezdőcímre töltött/mentett programok csak akkor kerülnek a helyükre, ha a VLOMEM nincs átírva; **gépi kódú játékprogramok betöltése előtt ajánlott kettős RESET** (hideg reset: VLOMEM alaphelyzet). [OS 13.8]
- `FREE`: a szabad bájtok száma; a HI_MEM változtatása után RUN/NEW kell. [OS 7.1]

### 9.4 Önálló, „BASIC nélküli” indítás

- A RESET után a rendszer **0000H-ról (SYS ROM)** indul (`02H` port = `00H`: SYS,U1,VID,CART). Az inicializálás: CRTC beállítás → COLD/WARM_FLAG vizsgálat → U0, videomemória, U1/U2/U3 teszt (hiba: villogó keret / vörös keret néhány másodpercig) → EXT ROM-ból a RAM-vektorok, karakterkészlet, rendszerváltozók feltöltése → kártyák azonosítása/inicializálása (floppy kártya esetén a kazettahívások átirányítódnak) → **programmodul vizsgálata `C000H`-n a `'MOPS'` azonosítóra** (ha megvan: a `C004H`-re ugrik; különben BASIC). [OS 6]
- **Meleg RESET** (a RESET gomb egyszeri megnyomása): nem tesztel/töröl memóriát, a HI_MEM megmarad, a BASIC program megmarad; újrainicializálja a CRTC-t, a definiálható karaktereket (az átdefiniált karakterek elvesznek!), a vektorokat és az I/O hozzárendelést. A gomb **kétszeri** megnyomása (fél másodpercen belül) **hideg RESET**. [OS 6]
- BASIC 2.0-tól: `CENBLE`, `RESTART`, `MOPS_WARM`, `BASFLG` változók és a `RESET` (`072BH`) belépés vezérli, hogy programmodul vagy BASIC induljon, ill. hogy egy ROM-ban tárolt BASIC program (a `SAVE`-elt formában, **a 16 bájtos fej és a floppy `.CAS` 128 bájtos elő-blokkja nélkül**, **`19EFH`-ra** másolva) automatikusan fusson (`BASFLG` b2, b3). [PLUS]
- Programmodulból BASIC-be gyors visszatérés (ROM-verziófüggetlen): letiltott IT-vel a 0. lapra SYS ROM, majd a **`DE = 22`** címre kell ugrani (a `DE` a programmodulba lépéskor a 0. lapra mutató címet kapja; a [PLUS] szövege a számrendszert nem jelöli); csak a modul indulása elején ajánlott, mert a BASIC reset utáni állapotot feltételez. [PLUS]

### 9.5 Mentett programfájl fejléce (kazetta/floppy-`.CAS`)

A `SAVE` a program memóriaképét írja (`19EFH`-tól a záró 00H-ig) egy **16 bájtos fejjel**: `00`, típus (1 = program, 0 = ASCII), 2 bájt méret (a záró 0-t is beleértve), **autorun-bájt** (≠0 → töltés után azonnal fut), 10 bájt 0, változatszám (0). Floppyn a `.CAS` fájl elején ezen felül **128 bájtos** fejblokk van (UPM-kompatibilitás); az MDD ezt kezeli (a fájlmutató a megnyitás után 128-on áll). [BSEG][OS 13.4–13.8][FLOPPY 5.2]

### 9.6 Összefoglaló vázprogram

```z80-asm
; --- a [GRAF] és [OS] alapján összeállított váz ---
VRAM        EQU  $8000
P_SAVE      EQU  $0003
PORT2       EQU  $02
MODEPORT    EQU  $06
PORT06_MIR  EQU  $0B13
        ORG  6639
        DB   $0F,$0A,$00,$DD,' USR',$96,'7000',$95,$FF
        DS   346,0
START:  LD   A,(PORT06_MIR)    ; grafikus mód: G4 (01)
        AND  %11111100
        OR   1
        LD   (PORT06_MIR),A
        OUT  (MODEPORT),A
        RST  30H : DB 05H      ; CLS (törli a képernyőt, papírszínnel)
        LD   A,$50 : LD (P_SAVE),A : OUT (PORT2),A   ; VID a 2. lapra
        ; ... rajzolás a VRAM-ba ...
MAIN:   HALT                   ; képszinkron (hang-IT tiltva!)
        ; ... játéklogika, billentyűzet: LD A,($0B59) ...
        JP   MAIN
        ; kilépés:
EXIT:   LD   A,$70 : LD (P_SAVE),A : OUT (PORT2),A
        RET                    ; (IX, IY, HL', B' változatlan legyen!)
```

---

## 10. Hang

### 10.1 A hanggenerátor

- **12 bites programozható osztó**, órajele 3,125 MHz. Az osztás: `4096 − PITCH`. A kimeneti frekvencia a további osztások után: **`f = 195312,5 / (4096 − PITCH)` Hz**, `PITCH = 0..4094`; **`PITCH = 4095` → nincs hang** (szünet). A hangmagasság **nem lineáris** a PITCH-ben: `PITCH=0` → 47,68 Hz, 1 → 47,70 Hz, 2 → 47,71 Hz; `4000` → 2034,51 Hz, 4001 → 2055,92 Hz, 4002 → 2077,79 Hz (mély hangoknál finom, magasaknál durva a beállítás). Az algebrai inverz: `PITCH = 4096 − 195312,5 / f`. [OS 11.1][ROM-L 1.8][MUSZ]
- Ugyanez az osztó (további felezés után: `1562,5/(4096−PITCH)` kHz) adja a **soros vonal adás-vételi óráját** is; ezért hangkeltés elronthatja a soros vonal sebességét (`SER_OK` = `FFH`). [OS 11.1]
- A hangjel egy **4 bites amplitúdószabályozón** (16 szint) át jut a kimenetre és az UHF modulátorra. [MUSZ]

### 10.2 A hang portjai és bitjei

| Port | Bitek | Funkció |
|---|---|---|
| `04H` | b7..b0 | PITCH alsó 8 bit |
| `05H` | b3..b0 | PITCH felső 4 bit |
| `05H` | **b4** | **hangjel engedélyezés: 1 = szól, 0 = a generátor jele nem jut ki** (ilyenkor az amplitúdó szintje állandó egyenfeszültségként jelenik meg) |
| `05H` | **b5** | hang-megszakítás engedélyezés (1 = IT a hangjel periódusvégén) – **normál hangnál tiltsd (0)** |
| `05H` | b7,b6 | magnómotor-vezérlés (maradjanak változatlanok → használd a `0B12H` tükröt) |
| `06H` | **b5..b2** | **amplitúdó 0..15** (a 4 bitet 2-vel balra tolva kell beírni), b1,b0 = grafikus mód, b7 = nyomtató STROBE (változatlanul hagyandó → `0B13H` tükör) |
| `5BH` (IN) | – | a frekvenciaosztó alaphelyzetbe állítása (pontos időzítésű hang-IT-hez) |

⚠ A [PG] port-táblázata az 05H b4-et „sound disable (1)”-ként adja; az [OS], [HW], [GK] és a [GRAF] mind **b4 = 1 → szól**. A [PG] „Set Sound ON” mintája (`AND 128+64 / OR $F`) sem a b4-et állítja – **ne kövesd**. A [GK] 2.4 szövege tévesen „03-as port b4”-et ír, valójában az 05H b4. A [ROM-L] szerint az amplitúdó a 06H „b0..b2” bitjein áll, de az [OS], [GRAF], [GK] és a mintakódok mind **b5..b2**.

### 10.3 Hang megszólaltatása (a [GRAF] mintái)

```z80-asm
; hangerő beállítása (VOLUME 0..15) – a 06H tükör használatával
        LD   A,15
        SLA  A : SLA A            ; 2-vel balra: a b5..b2-re kerül
        LD   L,A
        LD   A,($0B13)            ; 06H tükör
        AND  128+64+2+1           ; a b5..b2 törlése
        OR   L
        LD   ($0B13),A
        OUT  (6),A
; hangmagasság (PITCH = HL) és hangjel engedélyezés
        LD   HL,2000
        LD   A,L : OUT (4),A
        LD   A,($0B12)            ; 05H tükör
        AND  128+64+32+16         ; alsó 4 bit törlése  (a b5 – hang-IT – is megmarad!)
        OR   16                   ; hangjel be
        OR   H                    ; PITCH felső 4 bit
        LD   ($0B12),A
        OUT  (5),A
; hang kikapcsolása
        LD   A,($0B12) : AND 128+64 : LD ($0B12),A : OUT (5),A
```
- ⚠ A fenti `AND 128+64+32+16` megtartja a **b5-öt (hang-IT)**, ha az be volt kapcsolva; a [GRAF] zenelejátszó mintája `AND 128+64+32`-t használ és a hang-IT-t külön tiltja. Hang-IT tiltása: `05H` b5 = 0 (a [GRAF] `STOP_SOUND` rutinja `AND 128+64`-gyel törli a b4-et és b5-öt is).
- A hang **addig szól, amíg ki nem kapcsolod** (vagy másik hangot nem állítasz be) – az időtartamot (DURATION) neked kell mérni. Módszerek [GRAF 12]: (1) az **`INTINC` (`0B1DH`) rendszeridő** (20 ms-onként nő; 16 bites, 1311 mp-enként túlcsordul); (2) **`HALT`** a főciklusban (20 ms); (3) saját megszakításrutin, ami 20 ms-enként lép a zene következő hangjára. Pl. `HALT ×5` = 100 ms.
- Az OS-hívás: `TONE_SET` (`RST 30H : DB 33H`, `B` = idő·20 ms, `C` = amplitúdó, `DE` = PITCH) – az `SND_ACTIVE`/`SND_IRQ` változókkal kezelve, a hang-IT-t használja.

### 10.4 Zene lejátszása (adatformátum a [GRAF] mintájából)

Zenei adat: **szavak (`DW`) párokban: `PITCH`, `DURATION` (20 ms egység)**, a **`4095` PITCH = szünet**, `DURATION = 0` = a zene vége. A főciklusban (egy `HALT`-tal 20 ms-os ütemben) minden körben: ha a hátralévő `DURATION` ≠ 0, csökkenteni; ha 0, a következő hang beolvasása, kiküldése (PITCH → port 4/5, hangjel be), `DURATION` betöltése. Példa adatok: `DW 3349,10,3503,10,3349,10,3503,10,3598,20,4095,1,3598,20 … DW 4095,40 : DW 0,0`. Kilépés ESC-re: `LD A,(2904)`/`CP 8` (a 7. billentyűmátrix-sor, ESC = 08H a PICTURE-ben). [GRAF 12.6]

### 10.5 Digitalizált hang (4 bites DAC mód)

- Ha az `05H` b4 = 0 (hangjel tiltva), a hangkimeneten az **amplitúdó értéknek megfelelő szint** áll: az amplitúdószabályozó **durva, 4 bites D/A-konverterként** használható. A mintákat a **06H port b5..b2** bitjeire kell kiírni a mintavételi sebességnek megfelelő ütemben (b7,b1,b0 megőrzendő). Hang-IT is tiltandó (05H b5 = 0). [GRAF 13][OS 11.1]
- Forrás-hang előkészítése: 8-bites, mono, **unsigned PCM WAV**, 8..44 kHz (ajánlott 11025, 22050, legfeljebb 44100 Hz); Audacity export (WAVEX, Unsigned 8-bit PCM); átalakítás a **TVCdigi** programmal: „2×4 bit/bájt” (egy bájtban két minta, kisebb méret; a lejátszó a felső félbájtot küldi előbb) vagy „4 bit/bájt + grafikus mód” (közvetlenül a 06H-ra küldhető bájtok). [GRAF 13]
- **Lejátszó** (egyszerű; a [GRAF] forrása, a nyilvánvaló fejléc-elírás javítva):
```z80-asm
INIT:   LD   A,($0B12) : AND 255-32-16 : LD ($0B12),A : OUT (5),A   ; hangjel és hang-IT tiltása
        LD   A,($0B13) : AND 128+64+2+1 : LD ($0B13),A : LD C,A      ; amplitúdó = 0, C = 06H alap
        LD   HL,DIGI_SOUND : LD DE,DIGI_SOUND_LENGTH
PLAY:   LD   A,(HL) : SRL A : SRL A : AND %00111100 : LD B,A         ; felső 4 bit -> b5..b2
        LD   A,C : OR B : OUT (6),A
        LD   B,DIGI_DELAY
D1:     DJNZ D1
        LD   A,(HL) : SLA A : SLA A : AND %00111100 : LD B,A         ; alsó 4 bit -> b5..b2
        LD   A,C : OR B : OUT (6),A
        LD   B,DIGI_DELAY
D2:     DJNZ D2
        INC  HL : DEC DE : LD A,D : OR E : JP NZ,PLAY
        LD   A,C : LD ($0B13),A : OUT (6),A : RET                    ; némítás
DIGI_DELAY EQU 5                       ; 22 050 Hz-hez (próbálgatással állítandó; 1..255)
DIGI_SOUND INCBIN "DigiSound.bin"
```
  Kisebb `DIGI_DELAY` = magasabb/gyorsabb lejátszás, nagyobb = mélyebb/lassabb; 44 kHz-nél a várakozás akár elhagyható. Játék közbeni (hang-megszakításos) lejátszás a [GRAF] szerint külön dokumentumban lesz (nincs kész). [GRAF 13.5]

---

## 11. Grafikai technikák assemblyben

### 11.1 Az alapfogás: bájt-pontos képdarab (sprite) kirakása

A TVC-n a legolcsóbb „sprite” egy téglalap alakú képdarab, amit **bájtonként másolsz** a VRAM-ba: pozíció = `$8000 + sor*64 + oszlopbájt`, a következő sor `+64`. Az X pozíció **bájtban** adott (0..63), így a vízszintes lépés = 8 (G2), 4 (G4), 2 (G16) pixel; a függőleges lépés tetszőleges pixelsor. A sprite szélessége bájtban egész kell legyen (G4: 4 px, G2: 8 px, G16: 2 px többszöröse); keskenyebb alak „üres” (háttérszínű) oszlopokkal vehető fel. [GRAF 7]

```z80-asm
; [GRAF 7] PUTSPRITE: HL = sprite adat, DE = VRAM-cím, A = magasság (sorok); szélesség: 4 bájt
PUTSPRITE: LD   BC,64             ; sorhossz
@LINE:     LDI : LDI : LDI : LDI  ; annyi LDI, ahány bájt széles (BC: 64 -> 60)
           EX   DE,HL
           ADD  HL,BC             ; DE += 60 (BC = 64 - szélesség a LDI-k után)
           EX   DE,HL
           DEC  A
           JP   NZ,@LINE
           RET
```
- A `LDIR` helyett ismételt `LDI`: a [GRAF] szerint `LDIR` 20(+1) órajel/bájt, az `LDI` 16 → ~20 %-kal gyorsabb. Szélességenként külön rutint érdemes írni. [GRAF 7]
- A TVC-n nincs `ADD DE,BC`; ezért a `EX DE,HL / ADD HL,BC / EX DE,HL` fogás.
- A **sprite adatok formátuma** a [GRAF] mozgó példájában: 1. bájt = szélesség (bájt), 2. bájt = magasság (pixelsor), utána a bájtok sorfolytonosan; a **[GE]** formátuma: 1 bájt típus (`1` nem maszkolt, `2` maszkolt), szélesség (bájt), magasság (pixel), majd az adat (maszkolt esetén **1 maszk-bájt + 1 kép-bájt váltakozva**).
- A kép bájtjai **módonként mást jelentenek**: a G4-re rajzolt sprite G2-ben/G16-ban torz lesz (4.3).

### 11.2 Mozgatás egyszínű háttér előtt (gyors)

A sprite széleit (a lépésnek megfelelően) háttérszínnel kitöltve a kirakás **önmagát törli**: nincs háttérmentés. Példa [GRAF 9]: 10 bájt széles (20 pixeles G16) űrhajó, X ±1 bájt; `HALT` a kirakás előtt (képszinkron).

### 11.3 Maszkolt (átlátszó) sprite

Maszk: az átlátszó pixelek **összes bitje 1**, a látható pontoknál **0**. Kirakás: `képernyő AND maszk` (törli a sprite helyét) → `OR sprite` (rárakja a képet) – bájtonként. Mozgatás: (0) a korábbi hátteret visszamásolni, (1) a sprite mögötti hátteret elmenteni, (2) AND maszk, (3) OR sprite. Villogás ellen a **raszter-megszakítás helyét a sprite alá állítjuk** (4.7.1), `HALT`-tal várunk, és így egy teljes képkocka idő jut a műveletre. [GRAF 10]

```z80-asm
DRAW_SPRITE:                       ; IX = sprite adat, DE = maszk, HL = VRAM-cím
        DI
        LD   (SAVE_SP),SP
        LD   SP,SCREEN_WIDTH-SPR_WIDTH    ; SP mint 16 bites állandó a sorugráshoz
        LD   C,SPR_HEIGHT
ROW:    LD   B,SPR_WIDTH
COL:    LD   A,(DE)              ; maszk
        AND  (HL)                ; háttér AND maszk
        OR   (IX+0)              ; OR sprite
        LD   (HL),A
        INC  DE : INC HL : INC IX
        DJNZ COL
        ADD  HL,SP               ; következő sor (64 - szélesség)
        DEC  C
        JP   NZ,ROW
        LD   SP,(SAVE_SP)
        EI
        RET
```
Az **SP használata állandóként** gyorsítás; közben **`DI`** kell (a megszakítás a veremre írna), és a ROM-IT csak a végén fut újra. [GRAF 10][GE FastDraw]

### 11.4 Tile map (csempés pálya)

Pályák kis helyen: a képernyőt csempékre osztod, a pálya egy **csempe-sorszám-tömb** (soronként balról jobbra). Pl. G4-ben 16×20 pixeles csempe = 4×20 = 80 bájt; 16×12 csempe = **192 bájt/pálya**, 5 csempe 400 bájt. A kirakás: VRAM belapozás → csempe-sorszám olvasása → a csempe sprite-jának címe → `PutSprite` → képcím + csempeszélesség → sor végén + (csempemagasság−1)·64. [GRAF 8]

### 11.5 Háttérképernyő (double buffer) és a Game Engine

- Az U3 (`C000H..FFFFH`) háttérképernyőnek használható (a [GE] „use back screen” módja: a rajzolás a felső 16 kB-ra megy, onnan csak a változások kerülnek a VRAM-ba; ehhez 64k kell, és a teljes RAM be van lapozva, a másoló rutinok időleges `VID` belapozással dolgoznak). Előnye: villogásmentes, több maszkolt sprite; hátránya: +16 kB, lassabb. „Direkt képernyős” mód: gyorsabb, kb. 4–6 közepes maszkolt sprite fér képkockánként villogás nélkül. [GE 3]
- A [GE] sprite-puffer: alapból a `$100..$73F` (ASCII képernyő) területet használja, majd a memória tetejétől lefelé foglal.
- **Memóriaelrendezési tanács (GE):** ha a program >25 kB, a kódja átlóg a 2. lapra (ahová a VID kerül): a képernyő-műveleteket a forrás elején, a 0./1. lapon lévő rutinokba tedd, és csak a rajzolás idejére lapozd be a VID-et. [GE 6.1]
- A Game Engine további funkciói: `SetGraphics/SetPalette/SetBorder`, `SetMemory` (`MEM_DEFAULT`=70H, `MEM_VID_ON`=50H, `MEM_FULL_64K`=B0H, `MEM_48K_VID`=90H), sprite-animáció, függőleges hardveres scroll (`ScrollUp/Down`), ZX7-tömörített adatok kicsomagolása (`ZX7Decompress`), `WaitForSync`, `SetRasterInterruptPos`, joystick/billentyű, hang, `FillMem/MemCopy`. Tervezett: vízszintes hardveres scroll, digitális hang. [GE]

### 11.6 Gyorsítási fogások a TVC-n (a dokumentumokból)

- Írás a VRAM-ba `PUSH`-sal (SP = cél): egyszerre 2 bájt (törlés, kitöltés) – `DI`!
- `LDI` sorozat `LDIR` helyett; előre kiszámolt `ToNextRow`.
- Bit-/pixelművelet: `OR/AND` (4×7 órajel) gyorsabb, mint `SET/RES` pár (2×15) – 0. és 3. színnél 1 utasítás is elég.
- `HALT`-os képszinkron + a megszakítás helyének áthelyezése (4.7.1).
- A VRAM-hozzáférés a CRTC miatt lassabb (órajel-nyújtás, 4.2); a számításokat érdemes RAM-ban végezni.
- Rendszerhívás helyett közvetlen port/memória hozzáférés (billentyűzet: `0B59H`, hang: portok, grafika: VRAM).
- Eszközök a forrásokban említve: **TVC Studio** (Oravecz István; assembler + `.cas`/`.wav` gyártás), **TVC Developer Tool v2.26**, **BMPToTVCSprite** (24 bites BMP → sprite bináris), **TVCdigi**, emulátorok **WinTVC**, **PCZ80TVC**, eredeti könyvek a `tvc.hu`-n. [GRAF 1,3]

---

## 12. Kazetta, nyomtató, soros vonal

### 12.1 Kazetta (magnó)

**Hardver:** `50H` írása (érték közömbös) egy flip-flopot billent → a kimeneti jel (amplitúdóosztás után a magnóra); a bejövő jel formálás után az **`59H` b5** bitjén olvasható (az átmeneteket a szoftver érzékeli); az **`05H` b6/b7** a két magnócsatlakozó motorvezérlője (b6 bal, b7 jobb; a ROM minden adatmozgatás előtt indítja, utána leállítja; a két csatlakozó be- és kimenete párhuzamos). [OS 13.1]

**Szalagformátum** (a jel periódusideje hordozza az információt):
- bevezető hang: fejtömb elején **10240**, adattömb elején **5120** periódus, periódusidő **470 µs** (2128 Hz; 4,8 / 2,4 s); egy szinkronperiódus **736 µs** (1359 Hz); bitek: **„0” = 552 µs** (1812 Hz), **„1” = 388 µs** (2577 Hz); a tömb 5 db 470 µs-os periódussal zárul; a motor kb. 1 s-mal a bevezető hang előtt indul. Sebesség: 226,5 (00H-ák) … 322,2 (FFH-k) bájt/s. [OS 13.1]
- Tömb = **6 bájtos fej** (üres bájt, szinkronbájt `6AH`, tömbtípus: `00` adat / `FFH` fej, fájltípus: `1` pufferelt / `17` nem pufferelt, írásvédelem, szektorszám) + szektorok (szektorsorszám 0-tól, bájtszám 0 = 256, adat 1..256 bájt, fájlvég-jelző (0, az utolsónál nem 0), **2 bájt CRC** – előbb a nagyobb helyiértékű). Egy tömb 1..256 szektor.
- **Pufferelt fájl** (BASIC OPEN OUTPUT): egy fejtömb (csak a fájlnév) + 0..n egyszektoros adattömb, a LAP0-án lévő pufferen át; **nem pufferelt** (programmentés): egy fejtömb (név + max. 16 adatbájt: `00`, típus (1 = program, 0 = ASCII), 2 bájt hossz, autorun, …, változatszám) + 0/1 adattömb (1..256 szektor).
- **Rendszerváltozók:** `BUFFER` (`0B6BH`: 0 = nem pufferelt, ≠0 pufferelt; írásra nyitás előtt állítandó), `REMRED` (`0B6CH`: motorvezérlés: `00H` olv. bal/ír. jobb, `40H` olv. jobb/ír. jobb, `80H` olv. bal/ír. bal (alap), `C0H` olv. jobb/ír. bal), `PROTECT` (`0B6DH`), `EOF` (`0B6EH`, ≠0: az utolsó bájtot is kiolvasták), `MUDDLE` (`0B6FH`, 2 bájt: CRC kezdőérték; nyitás előtt állítható, olvasáskor azonosra kell állítani).
- **Funkciók** (5. osztály): `D1H` CAS_CHIN (`C` = bájt), `51H` CAS_CHOUT, `D2H` CAS_BKIN (`DE` = cím, `BC` = hossz; hibánál `BC` = be nem olvasott bájtok), `52H` CAS_BKOUT, `D3H` CAS_OPEN (`DE` → hossz+név; hossz 0 = az első fájl; csonkolás 16 karakterre, nagybetűsítés; kiír: *Searching / Found: / Reading:*), `53H` CAS_CRTE, `D4H`/`54H` CAS_CLOSE (olvasás/írás), `D5H` CAS_VERIFY. Nem pufferelt fájlnál max. 16 karaktert lehet CHOUT/CHIN-nel a fejbe írni. Az írás csak lezárás/CLOSE után fejeződik be teljesen.
- **Gépi kód mentése BASIC-programként** [OS 13.8]: indító `10 X=USR(8192)` BASIC-sor (a gépi kód `2000H..2FFFH`) + a név (hossz+név) a memóriában + `BUFFER = 0` + CAS_CRTE + 16 bájt fejadat CAS_CHOUT-tal (`00H, 01H, hossz L, hossz H, 00 vagy FFH (autoindítás), 11×00H`) + `CAS_BKOUT` (`DE` = `19EFH`, `BC` = a hossz a 19EFH-tól a gépi kód végéig) + `CAS_CLOSE` (`54H`). A BASIC-sor és a gépi kód közt hagyj helyet, hogy a BASIC változói ne rontsák el.
- Floppy-kártya behelyezése a kazettahívásokat automatikusan a floppyra irányítja; kazettához vissza: a `0B05H` (olvasás) és `0B0DH` (írás) tábla-elem visszaírása `05H`-ra; a kazetta- és a CLI-funkciók ugyanazt a RAM-területet használják – váltáskor meleg RESET ajánlott. [FLOPPY 5.2.11]

### 12.2 Párhuzamos (Centronics) nyomtató

- `01H` port: a nyomtatandó bájt. **STROBE: a `06H` port b7-ét 0-ba, néhány µs múlva 1-be írni** (a `0B13H` tükör figyelembevételével). A nyomtató a /ACK-kal nyugtáz; az ACK flip-flop az **`59H` b7**-en olvasható (0 = aktív). A STROBE törli az ACK-flip-flopot. [OS 12.1]
- OS-hívás: `41H` PAR_CHOUT (`C` = kód; nyomtatóhibánál (off-line, papír) beragad, STOP-pal (CTRL+ESC) megszakítható, hiba `F5H`), `42H` PAR_BKOUT (`DE`, `BC`). BASIC 2.0-tól a `PRNDEF` (`0725H`) kapcsolódási ponttal karakterátkódolás kérhető. [OS 12][PLUS]
- (A [ROM-L] a STROBE-ot a `06H` b6 bitjére teszi – elírás; az [OS], [HW] szerint **b7**.)

### 12.3 Soros vonal (RS-232, 8251A USART)

- A soros vonal **külső kártya**, de a kezelő szoftver a rendszer-ROM kiegészítésben (EXT) van. A hardver: **8251A USART** + V.24 meghajtók; a kártya a csatlakozóhelyének portjain: **adat: `10H/20H/30H/40H`**, **parancs/állapot: `11H/21H/31H/41H`** (0..3. csatlakozó). A **hang-osztó** adja az adás-vételi órajelet: `1562,5/(4096−PITCH)` kHz; a baud-sebesség ennek 16-od vagy 64-ed része. [OS 14, Függ. 21–22]
- **USART üzemmód-bájt** (a belső reset parancs után az `x1H` portra): `b7,b6` stopbitek (01 = 1, 10 = 1,5, 11 = 2); `b5,b4` paritás (X0 nincs, 01 páratlan, 11 páros); `b3,b2` karakterhossz (00 = 5, 01 = 6, 10 = 7, 11 = 8 bit); `b1,b0` órafrekvencia (10 = 16×, 11 = 64×; 01 tilos). **Parancs-bájt:** b6 belső RESET, b5 RTS be, b4 hibatörlés, b3 BREAK, b2 vétel eng., b1 DTR be, b0 adás eng. **Állapot:** b7 DSR, b6 BREAK-vétel, b5 keretezési hiba, b4 túlfutás, b3 paritáshiba, b2 adópuffer üres, b1 karakter jött, b0 adásra kész.
- Rendszerváltozók: `BAUD` (`0B69H` = **2921**; 0 = 110, 1 = 150, 2 = 300, 3 = 600, 4 = 1200, 5 = 2400, 6 = 4800, 7 = 9600, 8 = 19200), `FORMAT` (`0B6AH`: `EEH` = 8 bit/2 stop/nincs paritás; `FEH` páros; `DEH` páratlan; `6EH/7EH/5EH` ugyanez 1 stopbittel; 7 bitesek: `EAH, FAH, DAH, 6AH, 7AH, 5AH`), `SER_OK` (`0B71H`).
- Funkciók: `E1H` SER_CHIN, `61H` SER_CHOUT, `E2H`/`62H` blokk, `E3H`/`63H` RS232_SET (sebesség és USART inicializálás), `E4H`/`64H` RS232_CLOSE; hibák `F4H` paritás, `F3H` keret, `F2H` túlfutás. BASIC 2.0-tól a `SERDEF` (`0728H`) kapcsolódási pont átkódoláshoz. [OS 22][PLUS]

---

## 13. Lemezes rendszerek (floppy/VT-DOS/UPM) – az assembly programozó szemszögéből

### 13.1 Áttekintés

- A **floppy csatolókártya (HBF)** ROM-ja 4 modult tartalmaz: **FISH** (fájlkezelő, MS-DOS/MSX-DOS kompatibilis FAT12 lemezszervezéssel), **DISKIO** (alacsony szintű, WD1793 vezérlő), **MDD** (MOPS Disk Device: a kazettakezelőt emuláló, a TVC eredeti OS-éből használható eszköz), **BASIC CLI** (parancsok BASIC-ből). A **VT-DOS** programmodul (cartridge) a **VT-BDOS**-t adja (CP/M 2.2 / MSX-DOS 1 kompatibilis `CALL 5` hívásokkal) és a `COMMAND.COM` parancsértelmezőt. A VT-DOS **MS-DOS-kompatibilis lemezformátumot** (512 bájtos szektor, 8/9 szektor/pálya, 40/80 pálya, 1/2 oldal, FM/MFM, FAT12, alkönyvtárak, 8.3 nevek) használ. [FLOPPY][VTDOS]
- Az **UPM** a CP/M 2.2-kompatibilis rendszer (128 bájtos rekordok, FCB, `CALL 5`); az UPM-lemezek a VT-16 gépek lemezeivel cserélhetők (512 bájtos szektorok, 9/pálya, offset = 2, blokk 2048 B, 351 blokk ≈ 702 kB, 128 könyvtárbejegyzés). [UPM 3.4.4]

### 13.2 A floppy kártya hardvere (HBF)

| Port (X = a kártyahely: 1..4 → `10H`,`20H`,`30H`,`40H` alap) | Írás | Olvasás |
|---|---|---|
| `X0H` | FDC parancsregiszter | FDC állapotregiszter |
| `X1H` | FDC pálya-regiszter | pálya-regiszter |
| `X2H` | szektor-regiszter | szektor-regiszter |
| `X3H` | adatregiszter | adatregiszter |
| `X4H` | **paraméterregiszter** | **hardver-állapotregiszter** (b7 = INTRQ, b0 = DRQ) |
| `X8H` | **ROM-lapozóregiszter**: `00H`, `10H`, `20H`, `30H` = ROM-lap 0..3 | – |

- Paraméterregiszter (`OUT X4`): `b7 SS` (oldalválasztás), `b6 MON` (motor be), `b5 DDEN` (**0 = dupla sűrűség**), `b4 HLD` (fej leengedése; a motor-jellel kapuzott), `b3..b0 DS3..DS0` (meghajtó-választás, 1 = aktív).
- **A kártya memóriája:** `C000H..CFFFH` = a 16 kB-os ROM egy **4 kB-os lapja** (a lap a `X8H` porton választható), `D000H..DFFFH` = **4 kB RAM** (a floppy-rendszer változói). Elérésükhöz a gépben `U0,U1,U2,EXT` (`F0H`) lapozás és a megfelelő IOMEM-választás kell (03H b7,b6). **Reset után a Page-regisztert mindig aktiválni kell**, különben az FDC inaktív marad. [FLOPPY 7]
- Az FDC egy **FD1793**; a kártya IBM System 34 formátumban rögzít; 5,25"/3,5"/3" meghajtók, READY-vel vagy anélkül, FM 125 kbit/s vagy MFM 250 kbit/s. A lemezcsere nem észlelhető hardveresen – a VT-DOS a kötetazonosítóval ellenőriz.

### 13.3 A tranziens program környezete (VT-DOS, [VTDOS 4])

- A programok **`0100H`-ra töltődnek** (TPA), a VT-BDOS `CALL`-lal indítja; induláskor az IT engedélyezett, a regiszterek definiálatlanok; a stack a VT-BDOS-ban kicsi (a FISH ≥200 bájtot igényel → saját stack kell). **Normál lapozás: `UUUU` (U0,U1,U2,U3 – `B0H`).** A VT-DOS saját IT-vel (Z80 **2-es megszakítási mód**) és saját konzol-I/O-val dolgozik; a MOPS-t megkerüli.
- **Befejezés:** visszatérés az eredeti SP-vel, `JP 0000H`, `C=0` hívás, vagy `80H` funkció (`B` = hibakód, 20H..FFH üzenetet vált ki). `82H`: ABORT-szubrutin (`DE`), `83H`: lemezhiba-szubrutin.
- **0. lap:** `0000H` JP a befejezéshez · `0003H` IOBYTE (nem használt) · `0004H` aktuális meghajtó (0 = A) · **`0005H` JP a VT-BDOS-ba (`CALL 5`)**, a lap felső bájtja a TPA határa · **`0008H` FISH belépés (`RST 8`)** · **`0010H` DISKIO belépés (`RST 10H`)** · `003BH` lapozási állapot · `003CH` PATH-pointer · `003EH` betöltési útvonal · `0040H` paraméterlista-pointer · `005CH`/`006CH` nem megnyitott FCB az 1./2. parancssori paraméterből (a 2. a megnyitáskor felülíródik az elsővel: át kell másolni) · `0080H` a teljes parancssor (hossz-bájt + szöveg + 0) / alapértelmezett DTA. A `0008H..003AH` a programé (kivéve a FISH/DISKIO belépéseket). [VTDOS 4.2][VTSRC valtozok.txt]
- **Korlátok:** más memórialap eléréséhez az IT-t tiltani kell (a VT-DOS óráját az IT lépteti: legfeljebb ~1/50 s-ig). A diszk-ROM/RAM belapozása: `UUUX` (`F0H`) lapozás, letiltott IT mellett; a kártya mindig kiválasztott. A 64k+ **video-lapozás nem használható** (a VT-DOS videó-kezelője a képernyő vége utáni videomemóriát használja). [VTDOS 4.2.5, 4.5.1]
- A VT-BDOS video-kezelője **64 oszlopos, 24 soros**, VT-52-kompatibilis (lásd Mellékletek, C).

### 13.4 VT-BDOS funkciók (`LD C,kód : CALL 5`)

Paraméter: `E`/`DE`; eredmény: `A = L`, `B = H` (UPM-kompatibilitás). Az IX, IY és a másodlagos regiszterek megmaradnak; a funkciók ~8 bájt veremet kérnek; a flagek `OR A`-val beállítva. Ismeretlen funkció: A,B,H,L = 0.

| Kód | Funkció | Bemenet / kimenet |
|---|---|---|
| `00H` | befejezés | = `JMP 0`, hibakód 0 |
| `01H` | konzol input (echo) | `A` = karakter |
| `02H` | konzol output | `E` = karakter |
| `03H`/`04H` | segéd (soros) input / output | |
| `05H` | lista (nyomtató) output | `E` |
| `06H` | közvetlen konzol I/O | `E=FFH` input (A=0: nincs), egyébként kiír |
| `07H`/`08H` | közvetlen input echo nélkül / input echo nélkül | MSX |
| `09H` | string output | `DE` → `$`-ral lezárt |
| `0AH` | pufferelt sor-input | `DE` → puffer (`[0]` = max, `[1]` = beolvasott) |
| `0BH` | konzol állapot | `A` = 0 / `FFH` |
| `0CH` | verziószám | `A` = `22H` |
| `0DH` | lemez reset | puffer-kiírás; DTA = `0080H` |
| `0EH` | meghajtó kiválasztás | `E` = 0 (A:), 1 (B:), … |
| `0FH` / `10H` | fájl megnyitás / lezárás | `DE` → FCB; `A` = 0 siker, `FFH` hiba |
| `11H` / `12H` | első / következő keresés | `DE` → FCB; a találat a DTA-ban |
| `13H` | törlés | |
| `14H` / `15H` | szekvenciális olvasás / írás (128 B rekord a DTA-ra/-ról) | `A` = 0 siker, 1 hiba/EOF/megtelt |
| `16H` | fájl létrehozása | `A` = 0 siker |
| `17H` | átnevezés | az új név `FCB+17`-en |
| `18H` | login-vektor | `HL` |
| `19H` | aktuális meghajtó | `A` |
| `1AH` | DTA beállítása | `DE` |
| `1BH` | foglaltsági info | `E` = meghajtó → `A` szekt./egység, `BC` = 512, `DE` össz., `HL` szabad egység |
| `21H`/`22H` | véletlen olvasás / írás | az FCB `+21H..+23H` véletlen rekordszám |
| `23H` | fájlméret | |
| `24H` | véletlen rekordszám beállítása | |
| `26H` / `27H` | **blokk írás / olvasás** (MSX) | `HL` = rekordok száma; rekordméret az FCB `+0EH/+0FH`-ban; `HL` = ténylegesen olvasott |
| `28H` | véletlen írás 0-töltéssel | |
| `2AH`/`2BH` | dátum olvasás/beállítás | `HL` év, `D` hó, `E` nap |
| `2CH`/`2DH` | idő olvasás/beállítás | `H` óra, `L` perc, `D` mp, `E` század |
| `2EH` | írás-ellenőrzés be/ki | `E` |
| `2FH` / `30H` | abszolút szektor olvasás / írás | `DE` = szektor, `L` = meghajtó (1 = A:), `H` = darab |
| `80H` | befejezés hibakóddal | `B` |
| `81H` | előző hibakód | `B` |
| `82H` / `83H` | ABORT / lemezhiba rutin definiálása | `DE` |
| `84H` | verziók | `A` = CP/M, `B` = ROM, `C` = VT-BDOS |
| `85H` | karakter-I/O átirányítás fájlba | `HL` = input FCB, `DE` = output FCB (0 = marad) |

**FCB (34/37 bájt):** `+0` meghajtó (0 = alap, 1 = A:), `+1..8` név, `+9..11` kiterjesztés, `+0CH` bővítési szám (alsó), `+0EH` bővítés felső / **rekordméret alsó**, `+0FH` rekordszám / **rekordméret felső** (blokk-funkciókhoz), `+10H..13H` fájlméret, `+14H..17H` kötetazonosító, `+18H..1FH` belső, `+20H` aktuális rekord, `+21H..24H` véletlen rekord (3 vagy 4 bájt). Az UPM/VT-BDOS-funkciók nem látnak alkönyvtárat – ahhoz FISH kell. [VTDOS 4.3]

### 13.5 FISH (`RST 8`; funkciókód az `A`-ban) és DISKIO (`RST 10H`; parancs az `A`-ban)

- **Konvenciók:** `A` = funkciókód; az `IX` gyakran a DTA, a `DE` az FCB; **eredmény `A` = hibakód (0 = ok), flagek OR A-val**; a lapozás és az `IY`, `AF'..HL'` megmarad. **Az FCB-k, útvonal-stringek, a verem (≥200 bájt) a 0..2. lapon legyenek**; az adatterület (olvasás/írás) lehet a 3. lapon is, de lassabban (pufferelés). A DISKIO-nál az adatnak is az alsó 3 lapon kell lennie; a FISH-t a DISKIO-val végzett lemezmódosítás előtt a pufferei törlésével kell felkészíteni (0EH). Mindkét FCB-típus **48 bájt**. A FISH nem újrahívható. [VTDOS 4.2.6][FLOPPY 5.3]
- **FISH funkciók:** `01H` útvonal-string elemzése (`DE` FCB, `HL` string, `C` fájlnév-flag → `B` jelzőbitek) · `02H` könyvtárváltás (`HL`) · `03H` aktuális könyvtár (`B` = meghajtó → `HL`) · `04H` első keresés (`BC` hely 48 B, `DE` használatlan FCB, `HL` útvonal) · `05H` következő keresés · `06H` fájl létrehozása · `07H` könyvtár létrehozása · `08H` törlés (`DE` meghat. FCB, `HL` keresési FCB) · `09H` átnevezés (`BC` új név FCB) · `0AH` áthelyezés (`BC` új útvonal) · `0BH` attribútumok · `0CH` fájl megnyitás · `0DH` lezárás · `0EH` pufferek törlése (`B` meghajtó/FFH, `C` 0 = csak kiír, FFH = érvényteleníti is) · **`0FH` olvasás** (`IX` cím, `DE` nyitott FCB, `BC` bájtszám → `BC` olvasott; hiba `EOF`, `OV64K`) · **`10H` írás** · `11H` írás 0-töltéssel · `12H`/`13H` abszolút szektor olvasás/írás (`IX`, `DE` szektor, `H` darab, `L` meghajtó) · `14H` login-vektor · `15H` foglaltsági info (`B` egység → `B`,`DE`,`HL`,`IX` = egységleíró) · `16H` logikai→fizikai meghajtó · `17H` formázás (`B` médiabájt, `C` egység, `DE` 6500 B puffer) · `18H` MAPDISK · `19H` ASSIGN · `1AH` rendszerváltozók olvasása/írása (`B` = 0 olvas, `D` új érték, `E` sorszám → `D`, `HL`) · `1BH`/`1CH` dátum olv./áll. · `1DH`/`1EH` idő olv./áll. · `1FH` ROM-verzió. A fájlmutató 32 bites; a megnyitott FCB `+28H..2BH`-ben van.
- **Médiabájt/formátum:** `F8H` 1 oldal/9 szekt./80 pálya · `F9H` 2/9/80 · `FAH` 1/8/80 · `FBH` 2/8/80 · `FCH` 1/9/40 · `FDH` 2/9/40 · `FEH` 1/8/40 · `FFH` 2/8/40.
- **Fájl-attribútum (könyvtárbejegyzés `+0BH`):** b0 csak olvasható, b1 rejtett, b2 rendszer, b3 kötetnév, b4 alkönyvtár, b5 archiválás. Könyvtárbejegyzés 32 bájt: név 8 + kit. 3, attr, dátum/idő, első alapegység (`+1AH`), méret (`+1CH`, 4 B).
- **DISKIO parancsok:** `0` reset · `1` szektorok olvasása · `2` írása · `3` ellenőrzése · `4` pálya formázása · `5` pálya olvasása · `6` cím olvasása · `8` meghajtó vizsgálata. Paraméterek: `IX` átviteli cím, `B` meghajtó-maszk (1,2,4,8), `C` oldal, `D` pálya (FFH = aktuális), `E` szektor, `H` b1..0 lépéssebesség (0 = 6 ms, 1 = 12, 2 = 20, 3 = 30), b2 előkompenzáció, b3 dupla-pálya, **b5 FM(1)/MFM(0)**, `L` szektorszám. Kimenet: `A` hibabitek (b0 nem üzemkész, b1 ellenőrzési hiba, b2 adatvesztés, b3 CRC, b4 rekord nem található, b6 írásvédett, b7 ismeretlen parancs/nincs meghajtó), `L` = átvitt szektorok; DISKIO **nem lapoz** és megőrzi az IT-állapotot, **nem ismétel** (újrapróbálás: 1× azonnal, 2–3× reset-tel; „nem üzemkész”/„írásvédett”: egyszeri ismétlés után jelenteni). A pályaolvasás szinte mindig „adatvesztést” jelez – figyelmen kívül hagyható; a pálya nominális mérete 6250 (MFM)/3125 (FM), javasolt puffer 6500/3250 bájt. Szektorfej (6 bájt): pálya, oldal, szektor, hossz-kód (0 = 128, 1 = 256, 2 = 512, 3 = 1024), CRC. [FLOPPY 5.4]
- **Hibakódok** (diszk: `BFH..B0H`; FISH: `AFH..96H`; CLI: `95H..87H`; MOPS: `FFH, FCH, F5H..F1H, ECH, E9H, E8H, E7H, E5H`): pl. `BCH` `.NRDY` nem üzemkész, `B9H` `.DATA`, `B8H` `.RNF` szektor nincs, `B7H` `.WPROT`, `B6H` `.UFORM`, `B5H` `.NDOS` (nem DOS-lemez), `A4H` `.DRFUL`, `A3H` `.DKFUL` lemez megtelt, `A1H` `.NOFIL`, `A0H` `.NODIR`, `9BH` `.FILEX`, `9AH` `.FILRO`, `A6H` `.OV64K`, `AAH` `.IPATH`, `A9H` `.IFNM`, `AEH` `.ICALL`, `ADH` `.ABORT`. Hibaszubrutin: (`ERV_ADDR`/`83H`): bemenet `B` = hibakód, `C` = egység, `A` = 0/FFH (IGNORE ajánlható), kimenet `A` = 0 beépített, 1 ABORT, 2 RETRY, 3 IGNORE. [VTDOS II][FLOPPY 5.3.6]

### 13.6 MDD (MOPS Disk Device) – lemez az eredeti OS (RST 30H) felől

Ugyanúgy hívható, mint a kazetta (`D1H, 51H, D2H, 52H, D3H, 53H, D4H/54H, D5H`; a funkciószám: 1 karakter, 2 blokk, 3 megnyitás/létrehozás, 4 lezárás, 5 verify, 6 fájlmutató a fájl elejétől, 7 az aktuálistól, 8 a végétől, 9 CLI-puffer definiálása, 10 CLI-parancs végrehajtása, 11 FISH-funkció). **RST 30H kódok** [RST]: `D6H` fájlmutató beállítása a fájl elejéhez képest (`BCDE` = eltolás → `BCDE` = aktuális mutató, `A` = hibakód; `BCDE=0` hívásnál az aktuális érték jön vissza), `D7H` az aktuális helyhez képest, `D8H` a fájl végéhez képest (`BCDE=0` → a fájl mérete), `D9H` CLI puffer definiálása (`DE` = puffer eleje, `BC` = mérete; a CLI parancsok előtt 1× kötelező), `DAH` CLI parancs végrehajtása (`DE` = parancssor: hossz-bájt + szöveg; `C` = I/O választás: 0 képernyő, 1 puffer, 2 nyomtató; kimenet `BC` = pufferben lévő karakterek száma, `A` = hibakód), `DBH` FISH-funkció (`DE` = FPB, `C` = FISH-kód; kimenet `A` = hibakód, `DE` nem változik, az FPB frissül). A `DE` meghajtó/útvonal/fájlnév-stringre mutat (hiányzó kiterjesztés → `.CAS`; olvasásnál a hiányzó név = `START`); egyszerre 1 olvasó + 1 író vagy 1 író/olvasó csatorna; fájlmutató: 32 bites `BCDE`; blokk-átvitel ~20 kB/s. A FISH-hívás: `DE` → FPB (IX, HL, DE, BC mentési blokk), `C` = FISH-kód. [FLOPPY 5.2]

### 13.7 A VT-DOS és a floppy-ROM RAM-térképe (a visszafejtett forrásból)

- **Floppy RAM `D000H..DFFFH`** (az IY = `D080H`): `D000H..D00AH` tranziens programoknak, `D015H..D02AH` a **rendszerváltozók** (FISH `1AH` funkcióval is: `SER_OK, FORM, BAUD, –, RATE_KEY, LOCK_KEY, DLY_KEY, DSK_ERR, ECHO, CD_PROMPT, DTFORM, BOOT_DRV, DEF_UNIT, STEP_RATE, DSK_CHK, –, VERIFY, ABB_ERR, RND_0..3`), `D02BH..D0A9H` DISKIO/egységkezelő változók, könyvtárkezelés (`D06FH..`), fájlkezelési flagek (`D087H..`), meghajtó-táblázatok (`D0EEH`, `D14EH`, `D1AEH`, `D20EH` – 96 B/meghajtó), belső átviteli terület `D26EH` (512 B), **3 szektorbuffer** (`D4FAH`, `D705H`, `D910H`; 512+11 B), óra-változók (`DB1FH..DB25H`), RAM-ba másolt lapozó- és IT-rutinok (`DB28H`, `DB2EH` lapozó rutin, `DB6FH` VT-DOS IT-rutin), MDD-terület (`DC12H..DE77H`), `DFF1H` DISK_RAM_OK, **`DFF2H` DOSCART** (BASIC-ből olvasva `FFH` = nincs VT-DOS cartridge), `DFF4H` STOP_FLAG-másolat, `DFF5H` IY-bázis, `DFF7H` FSH_PG (a 3. lap: 0 = user RAM, ≠0 = floppy RAM), `DFF8H` ERV_ADDR, `DFFAH..DFFFH` port/P_SAVE-másolatok. [HBFSRC RAM_terkep.txt]
- **VT-DOS (U3 RAM, `E200H`-tól)**: veremterület `E200H` (`COMMAND.COM` betöltése), rekordpuffer `E693H` (12×128 B), `E5E1H..` betöltési FCB-k, abort-szubrutin `EEBFH`; videó-konzol változók **a videomemória végén `BE80H..BEAEH`** (aktuális videócím `BE80H`, sor `BE82H`, oszlop `BE83H`, kurzortípus `BE84H`, konzol-output rutin `BE88H`, billentyűzet-változók `BE90H..BEADH`). [VTSRC valtozok.txt]
- **A floppy-ROM szerkezete:** 4 × 4 kB-os ROM-lap, mind a `C000H..CFFFH` ablakban: p0 = inicializálás, MDD, egységkezelő, FISH-funkciók; p1 = FISH segédfunkciók, hibakezelők, szövegek; p2 = FISH-funkciók, **DISKIO**, IT-főrutin; p3 = **BASIC CLI**. A lapok közötti hívás **a RAM-ban lévő lapozó rutinon** (`DB2EH`) át: `CALL 0DB2EH` után 2 bájt a hívott rutin „lineáris” címe (pl. `DW 0EEC0H` = a 2. ROM-lap `0CEC0H`-ja). A MOPS-fejléc: `C000H 'MOPS'`, nevek hossza (4), `'DISK'`, a VT-DOS IT-rutin címe (`0DB6FH`), inicializáló rutin, funkciószám (`0CH`), IT-, karakter-, blokk-I/O, megnyitás, lezárás, verify, fájlmutató ×3, CLI puffer, CLI parancs, FISH. A ROM-on belüli belépők: `C02EH` FISH, `C031H` DISKIO. A VT-DOS cartridge `'MOPS'`, majd `LD A,30H / OUT (2),A` (U0,U1,U2,CART), a `'VT-DOS  '` felirat ellenőrzése a kártya RAM-jában, az U3-ba másolja magát (`38H` lapozás, `LDIR`), és saját **IM 2** megszakítástáblát (`DE00H`, 256×`DDH`) használ. [HBFSRC hbf_p0.asm][VTSRC vtdos12.asm] (A forrásban `bug` és `(?)` jelölések a nem biztos részek.)

### 13.8 UPM (CP/M 2.2) – lényeg

- `0000H` JMP (újrabetöltés), `0003H` I/O byte, `0004H` USER (felső 4 bit) + meghajtó (alsó 4 bit), `0005H` JMP a beépített funkciókhoz (**`CALL 5`**, `C` = funkciószám, `DE`/`E` = paraméter, eredmény `A`/`HL`), `005CH` FCB1, `006CH` FCB2, `0080H` parancssor/DTA, TPA `0100H`-tól; a `0006H`-n az UDOS címe a TPA felső határa. Memória felülről: UIOS (`E800H`-tól), UDOS (`E000H`), CCP (`D800H`), TPA. [UPM 3]
- **UIOS ugrótábla** (CP/M BIOS-szerű): BOOT, WBOOT, CONST, CONIN, CONOUT, LIST, PUNCH, READER, HOME, SELDSK, SETTRK, SETSEC, SETDMA, READ, WRITE, LISTST, SECTRAN (+3-onként), `+45H` felhasználói MON-ugrás, `+48H` HVIDEO (bővített konzol funkciók). Hibaflagek: `WBFL` (`0EE56H`), `WBUNIT` (`0EE57H`), `ERFLAG` (`0EE59H`: 1 CRC, 2 write fault, 3 seek, 5 record not found, 6 lost data, 7 írásvédett, 8 not ready, 10 nincs kártya), `HPUF` (`0EE5AH`).
- **UPM konzol** (a TVC konzol módosítása; 24×64): vezérlőkódok: `04H` jobbra, `05H` fel, `07H` DC, `08H` DEL, `09H` TAB (1, 9, 17… oszlop), `0AH` LF, `0BH` CEL, `0CH` HOME, `0DH` CR, `0EH` IL, `10H` kurzorcímzés (+20H sor, +20H oszlop), `11H` villog, `12H` nem villog, `13H` balra, `16H` INS, `18H` le, `19H` DL, `1FH` CLEAR.
- **Bővített video-funkció** (`CALL 5` `C = 240`; a hívó stackje csak `4000H..7FFFH` vagy `0C000H..0D7FFH` közt lehet): alfunkciók 0 képjellemzők (SL_STYLE, SL_MODE, SINK, SV_FLAG, SBORDER, SPAPER, COLOUR), 1 karakter, 2 string, 3 BTEXT-szerű pozicionálás, 4 videómód, 5 CLS, 6 abszolút pozíció, 7 relatív (`DE` = Y, `IX` = X), 8 sugár be, 9 ki, 10 FILL, 11 bővítő karaktergenerátor címe (160..255 kódok), 12 paletta, 13 sugárjellemzők, 14 konzol-időzítések, 15 fix karaktergenerátor címe (32..159). (Az alfunkció-szám regisztere az OCR-olt szövegben „I”/„1” – valószínűleg `L`, nem egyértelmű.) [UPM 4]

---

## 14. Ellentmondások és hibák a forrásokban (összefoglaló)

| # | Téma | Eltérés | Mérvadó |
|---|---|---|---|
| 1 | **BABS/BREL paraméterek** | [PG]: `DE` = X, `BC` = Y; [OS], [GK], ROM: `BC` = X, `DE` = Y; [UPM] BREL: `DE` = Y, `IX` = X | **`BC` = X, `DE` = Y** (RST 30H) |
| 2 | DEFC karakterkód regisztere | [OS] szöveg: `D`; [OS] függelék, [PG]: `C` | **`C`** |
| 3 | 05H port b4 | [PG] port-tábla „sound disable (1)”; [GK] 2.4 „03-as port b4” | **05H b4 = 1: szól** |
| 4 | Amplitúdó bitjei | [ROM-L]: b0..b2; többi: **b5..b2** | **b5..b2** |
| 5 | STROBE bitje | [ROM-L]: 06H b6 | **06H b7** |
| 6 | `BAUD`/`FORMAT`/`SER_OK` decimális címe | [PG]: 2821/2822/2829 | `0B69H` = **2921**, `0B6AH` = **2922**, `0B71H` = **2929** |
| 7 | Hang frekvencia-osztás | [MUSZ]: „16-os fix osztás”; [OS]/[ROM-L]: „8-as osztás” | a képlet azonos: `195312,5/(4096−P)` |
| 8 | L_MODE kódok | [UPM]: 1 = AND, 2 = OR | **1 = OR, 2 = AND** (OS/PG/BSEG) |
| 9 | LOCK_KEY bitjei | [BSEG]: b1, b2, b8 | [OS]: **b0 CAPS, b1 SHIFT, b3 ALT** |
| 10 | Definiálható karakterek kódtartománya | [PG]: 128–233 | **128–223 (`80H..DFH`)** |
| 11 | ASCII-képernyő mérete | [OS]: 25×64 = 1600 (`0100..073F`); [ROM-L]: 24×64 = 1536 + szabad 0700..073F | a 25. sor nem használt |
| 12 | 64k-s gépen szabad RAM | [MUSZ]: kb. 41 kB; [GRAF]: 42 155 (v2.2) / 42 255 | induláskor kiírt érték |
| 13 | Képkezdő cím egysége | [PG]: „+1 → 4 pixelsor” vs. példák (256 → 16. sor) | **+64 = 4 TV-sor** (példák) |
| 14 | `6659`-es `USR` fejléc | [GRAF]: 5 nulla (szöveg) vs. `DB 0,0,0,0` | 6639+15+5 = 6659 |
| 15 | L_STYLE típusszám | 14 ([PG],[BSEG]) vs. 16 ([UPM]) / 0..16 ([OS] függ.) | a BASIC `SET STYLE` értékei |
| 16 | Billentyű-mátrix egyes jelei | OCR/kiadványonként eltérő (0. sor b5, 1. sor b5, 5. sor b3 stb.) | a 8., 9. sor (joystick) egyértelmű; a többi esetben használd a BASIC kulcskódokat |
| 17 | ROM-IT cím (`C412H`), RST-ek ROM-címei | „nem garantált cím” | használd a RAM-beli `0038H`/`0030H` belépést |
| 18 | Floppy-ROM és VT-DOS forrás | `info.txt`: eltérés esetén a kódban lévő állítások a valósak; néhány kommentnél `?`/`bug` | a kód |

---

## 15. Mellékletek

### A. Billentyűk kódjai (KBD_CHIN / editor; hexadecimális) [OS Függ. 14]

| Gomb | Alap | SHIFT | CTRL | ALT |
|---|---|---|---|---|
| A..Z | `61..7A` (kisbetű) | `41..5A` | `01..1A` | `B1..CA` |
| 0 / 1 / 2 / 3 / 4 | 30 / 31 / 32 / 33 / 34 | 26 / 27 / 22 / 2B / 21 | 89 / 99 / 8A / 9A / 8B | A0 / A1 / A2 / A3 / A4 |
| 5 / 6 / 7 / 8 / 9 | 35 / 36 / 37 / 38 / 39 | 25 / 2F / 3D / 28 / 29 | 9B / 8C / 9C / 8D / 9D | A5 / A6 / A7 / A8 / A9 |
| `@` | 40 | 60 | 00 | B0 |
| `*` | 2A | 23 | 8E | AA |
| `^` | 5E | 7E | 1E | CE |
| `;` | 3B | 24 | 3B | AB |
| `<` | 3C | 3E | 3C | AC |
| `>`/`\` | 5C | 7C | 1C | CC |
| `[` / `]` | 5B / 5D | 7B / 7D | 1B / 1D | CB / CD |
| `,` / `.` / `-` | 2C / 2E / 2D | 3F / 3A / 5F | 2C / 2E / 1F | AF / AE / AD |
| Á É Í Ó Ö Ő Ú Ü Ű | 90..98 (á é í ó ö ő ú ü ű) | 80..88 | CF D9 DA DB DC DD DE DF 98 | D0..D8 |
| ESC | 1B | 1B | 1B | 1B |
| RETURN | 0D | 0D | 0D | 0D |
| DEL | 08 | 07 | 08 | 08 |
| INS | 16 | 16 | 16 | 16 |
| SPACE | 20 | 20 | 20 | 20 |
| beépített botkormány | – | UP 05, DOWN 18, RIGHT 04, LEFT 13 | | |

Joystick-kódok: elülső (jobb) csatlakozó UP `05`, DOWN `18`, RIGHT `04`, LEFT `13`, FIRE `06`, ACC `01`; hátsó (bal) UP `E5`, DOWN `F8`, RIGHT `E4`, LEFT `F3`, FIRE `E6`, ACC `E1`. A kódok: `90H..98H` ékezetes kisbetűk (a nagybetűk `80H..88H`), `0A0H..0DFH` a szabadon definiálható karakterek; `0E0H..0FFH` kódú karakterek kiírhatók, de a billentyűzetről nem generálhatók (UPM).

### B. A VT-DOS konzol (VT-52 kompatibilis) vezérlőkódjai [VTDOS 4.5.1]

`CTRL-G` 07H hangjelzés; `08H` kurzor balra; `09H` TAB (8 oszlopos); `0AH` LF; `0BH` HOME; `0CH` CLS+HOME; `0DH` CR; `19H` törlés a sor végéig; `1EH` fel; `1FH` le; `7FH` karaktertörlés. ESC-szekvenciák: `ESC A/B/C/D` kurzormozgatás, `ESC E`/`ESC j` CLS+HOME, `ESC H` HOME, `ESC I` fordított scroll, `ESC J` törlés a kép végéig, `ESC K` a sor végéig, `ESC L` sorbeszúrás, `ESC M` sortörlés, **`ESC Y n m`** pozicionálás (`n` sor, `m` oszlop, mindkettő +20H, bal felső = 20H,20H), `ESC d n m`/`ESC u n m` sorok lefelé/felfelé léptetése, `ESC i n` inverz (n≠0), `ESC l` sor törlése, `ESC x 4`/`y 4` négyszög/aláhúzás kurzor, `ESC x 5`/`y 5` kurzor ki/be. A VT-DOS billentyűkezelője a botkormányra/INS-re `0E0H..0FFH` kódokat ad (pl. CTRL+jobb `E0H`, tűz `E8H`, gyors `E9H`, `INS` `ECH`).

### C. Gyorskártya (a legfontosabbak)

| Mit | Hogyan |
|---|---|
| VRAM be | `LD A,$50 : LD ($03),A : OUT ($02),A` |
| VRAM ki / alapállapot | `LD A,$70 : LD ($03),A : OUT ($02),A` |
| teljes 64k RAM | `$B0` (U0,U1,U2,U3) |
| videó cím | `$8000 + y*64 + x_bájt` (y 0..239) |
| mód G2/G4/G16 | `($0B13)` b1,b0 = 0 / 1 / 2, `OUT ($06)` (vagy `RST 30H:DB 04H`, C = 0/1/2) |
| paletta | `OUT ($60..$63)`; kód: `(I<<6)\|(G<<4)\|(R<<2)\|B` |
| keretszín | `($0B4F)` = `(I<<7)\|(G<<5)\|(R<<3)\|(B<<1)` |
| képszinkron | `HALT` (hang-IT tiltva: `05H` b5 = 0) |
| raszter-IT hely | CRTC R14/R15 (= `CharLine*64 + X`, X≠0), R10 = R11 = TV-sor |
| függőleges scroll | CRTC R12/R13 (+64 = 4 TV-sor) |
| joystick 1 | `($0B59)`: UP 02, DOWN 04, FIRE 08, ACC 10, RIGHT 20, LEFT 40, INS 01 (1 = aktív) |
| hang | `OUT ($04)` PITCH alsó; `($0B12)`: b4 = 1, b3..0 = PITCH felső; `($0B13)` b5..b2 = hangerő |
| idő | `($0B1D)` 16 bites 20 ms-es számláló |
| OS-hívás | `RST 30H : DB kód` (stack a 0/1. lapon!) |
| kilépés BASIC-be | lapozás `70H`, `RET` (IX, IY, HL', B' érintetlen) |

### D. Mit NEM dokumentálnak a források (és ezért ne feltételezz)

- Pontos ciklusidők a VRAM-hozzáféréshez (csak az, hogy 1–4 fél-órajelnyi nyújtás van).
- Hardveres vízszintes scroll működése (a [GE] szerint még nincs megvalósítva).
- Pixel-szintű (bájton belüli eltolású) sprite-kirakás: a források csak bájt-pontos pozícionálást tárgyalnak.
- A hang-IT-vel megvalósított digitális hang játék közbeni változata („majd egy másik dokumentumban”).
- Az L_STYLE vonalminták pontos bitmintái (a rajzok a forrásban elmosódottak).
- A ROM-rutinok címei (kifejezetten „nem garantált”); a Ludányi/Kaszanyiczki ROM-listák részletesen leírják, de a címek verziófüggők.

---
*A dokumentum a `tvcdoc` repó forrásai alapján készült; a BASIC programozás külön dokumentumban található.*
