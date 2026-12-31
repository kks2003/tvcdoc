# tvcdoc

A Videoton TV-Computer (TVC) dokumentációi, forráskódjai és programozási segédletei.

## Hol kezdd?

| Mit keresel? | Hol van? |
|---|---|
| AI-val dolgozol? Ezt adjad neki először | [AGENTS.md](AGENTS.md) (a `CLAUDE.md` ugyanerre mutat) |
| Játékok, demók, zenelejátszók forrása, téma szerint kereshetően | [sources/README.md](sources/README.md) |
| Külső TVC forráskód-gyűjtemény (Fast&Force) leírása és linkje | [sources/Kulso_forrasok.md](sources/Kulso_forrasok.md) |
| Assembly programozás összefoglalva | [ai_tananyag/TVC_Assembly_Programozas_AI_tananyag.md](ai_tananyag/TVC_Assembly_Programozas_AI_tananyag.md) |
| BASIC programozás összefoglalva | [ai_tananyag/TVC_BASIC_Programozas_AI_tananyag.md](ai_tananyag/TVC_BASIC_Programozas_AI_tananyag.md) |
| TRSE (Turbo Rascal) programozás | [ai_tananyag/TVC_TRSE_Pascal_AI_tananyag.md](ai_tananyag/TVC_TRSE_Pascal_AI_tananyag.md), [TRSE/](TRSE/) |
| TVC256k++ kártya: miért kell megvárni a függvényhívások végét, és hogyan | [TVC256k_fuggvenyhivas_varakozas.md](TVC256k_fuggvenyhivas_varakozas.md) |
| Egér kezelése: USB-egér a TVC256k++-on, Amiga-egér a GameCardon, pendrive és egér cseréje | [TVC_eger_kezeles.md](TVC_eger_kezeles.md) |

## Mappák

| Mappa | Tartalom |
|---|---|
| [sources/](sources/) | TVC programok forráskódja |
| [ai_tananyag/](ai_tananyag/) | assembly, BASIC és TRSE tananyag MI-nek és programozónak; angolul az `en/` almappában |
| [TRSE/](TRSE/) | a legfrissebb unitok (`GE.tru`, `TVC.tru`, `TVC256K.tru`, `music.tru`), tudástár, ismert fordítási hibák |
| [hbf/](hbf/) | a floppyillesztő ROM-jának visszafejtett, fordítható forrása, a `COMMAND.COM` és a VT-DOS 1.1, 1.2 |
| [vtdos/](vtdos/) | a VT-DOS 1.2 kommentezett forrása; a `programok/` almappában a lemezes segédprogramok visszafejtése és leírása |

## Dokumentumok téma szerint

A `.md` fájlok nagy része könyvek és kézikönyvek szövege. Ami beolvasásból készült, abban
felismerési hibák lehetnek.

### Gyors segédletek

- [TVC-Memóriacímek.pdf](TVC-Memóriacímek.pdf): memóriacímek táblázata
- [TVC_portok.pdf](TVC_portok.pdf): ki- és bemeneti portok
- [TVC_RST$30_kódok.pdf](TVC_RST$30_kódok.pdf): rendszerhívások kódjai
- [tvc_karakterkeszlet_ekezetes.md](tvc_karakterkeszlet_ekezetes.md): az ékezetes betűk kódjai
- [tvc_billentyuzet.md](tvc_billentyuzet.md): a billentyűzet kiosztása fényképpel, és melyik billentyű a mátrix melyik sora és bitje

### Grafika, hang és hardver

- [TVC_palettacsere_megszakitasban.md](TVC_palettacsere_megszakitasban.md): 16 szín a képen 4 színű módban, palettacsere megszakításból (a Monty on the Run módszere), három futtatható példával
- [TVC_harom_szolam_kartya_nelkul.md](TVC_harom_szolam_kartya_nelkul.md): három valódi szólam és zajos dobok a beépített hangon, kártya nélkül; a mintaóra a képet is két grafikus módra osztja; futtatható példával
- [TVC_Grafika_Gepi_kodban_2023.februar_23.md](TVC_Grafika_Gepi_kodban_2023.februar_23.md): grafika és hang gépi kódban (Bertók Zsolt); van [2019-es változata](TVC_Grafika_Gepi_kodban_2019.marc.11.md) is
- [TV-Computer Programming Guide](<TV-Computer Programming Guide - Feb 9 2023.md>): angol nyelvű programozási útmutató
- [tvchardver.md](tvchardver.md): TVC hardver (Benedek Antal)
- [TVC műszaki ismertető.md](<TVC műszaki ismertető.md>), [tvc_javitasi_utasitas.md](tvc_javitasi_utasitas.md): műszaki ismertető és javítási utasítás

### Gépi kód, ROM, operációs rendszer

- [Gepi kodu programozas kezdoknek.md](<Gepi kodu programozas kezdoknek.md>): gépi kód kezdőknek
- [operaciosrendszer.md](operaciosrendszer.md): az operációs rendszer leírása
- [tvcrom.md](tvcrom.md) és [TVC_ROM_20190617.md](TVC_ROM_20190617.md): Ludányi László, A TV-Computer ROM programja (két külön feldolgozás)
- [Kaszanyiczki László ROM listája](<Kaszanyiczki Laszlo - A Videoton TV-Computer ROM listaja.md>)
- Z80: [felhasználói kézikönyv](<Z80 CPU User Manual.md>), [régebbi kiadása](UM008003-1202_Z80_CPU_Users_Manual_2002.md), [Leventhal: Z80 Assembly Language Programming](z80-assembly-language-programming-1979-by-lance-leventhal.md), [Z80 Assembly Language Subroutines](Z80_Assembly_Language_Subroutines_1983.md) (mind angol)

### BASIC

- [tvc_basic_konyv.md](tvc_basic_konyv.md), [tvc_basic.md](tvc_basic.md), [basicprogramozasisegedlet.md](basicprogramozasisegedlet.md), [tvcbiblia.md](tvcbiblia.md): BASIC könyvek és segédletek
- [tvc64k_plus.md](tvc64k_plus.md), [tv_computer_basic_200_en.md](tv_computer_basic_200_en.md) (angol), [tvc64kplus_bw.md](tvc64kplus_bw.md): a 64K+ gép és a BASIC 2.0
- [csupajatektvc.md](csupajatektvc.md): BASIC játékok listái

### Lemezkezelés

- VT-DOS: [VT DOS operacios rendszer.md](<VT DOS operacios rendszer.md>), [tvcvt-doskompfdiszk.md](tvcvt-doskompfdiszk.md)
- UPM (CP/M rokon): [tvc_upm_oprendszer.md](tvc_upm_oprendszer.md), [upm.md](upm.md), [CP/M assembly programozás](CPM_Assembly_Language_Programming_1983.md) (angol)
- [floppy.md](floppy.md): floppy segédprogramok BASIC alatt

### TVC256k++ kártya

- [TVC256k-kártya-20261101.pdf](TVC256k-kártya-20261101.pdf): a kártya használata és programozása
- [TVC256K_Help.html](TVC256K_Help.html): a TRSE unit kézikönyve
- [TVC256k_fuggvenyhivas_varakozas.md](TVC256k_fuggvenyhivas_varakozas.md): függvényhívások helyes megvárása
- [TVC_eger_kezeles.md](TVC_eger_kezeles.md): egér (USB és GameCard), kipróbált assembly példával

### Használat, ismeretterjesztés

- [kezelesiutmutato.md](kezelesiutmutato.md), [Kiss András: üzembe helyezés és alapvető parancsok](Kiss_Andras_A_Videoton_TVC_uzembehelyezese_es_alapveto_parancsai_elso_resz.md), [tvc_prospektus.md](tvc_prospektus.md)
- [Varga József: Személyi számítógépek kezelése, programozása és alkalmazása](<Varga Jozsef - Szemelyi szamitogepek kezelese programozasa es alkalmazasa.md>)
- [Dr. Deák László: Mikroszámítógépes oktatóprogramok készítése](Dr.Deak_Laszlo_Mikroszamitogepes_oktatoprogramok_keszitese.md)

Az `ep128emu_roms-2.0.11.bin` az ep128emu emulátor ROM-csomagja.
