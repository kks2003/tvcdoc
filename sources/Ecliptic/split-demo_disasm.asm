; ==========================================================================
; split-demo.cas -- TVC gepi kodu program, kommentezett disassembly
; Betoltesi cim: 1A00h (6656), AUTORUN=igen (a fejlec alapjan)
; Viszafejtette: Claude
; ==========================================================================

; --- 1) A KAZETTAS (.CAS) FEJLEC (nem resze a betoltott 34557 byte-nak) ---
;   128 byte-os UPM-fejlec:  filetype=11h (nem pufferelt), blokkszam=010Fh,
;                            utolso blokk hasznos byte-jai=0Dh
;   16  byte-os fejlec:      type=01h (program), meret=86FDh (34557),
;                            autorun=FFh (IGEN), verzio=00h
;   -> a program a 6656 (1A00h) cimre toltodik, es a betoltes utan
;      AUTOMATIKUSAN el is indul (mint egy 'CALL 6656')

; --- 2) A 'POLIGLOTT' BELEPESI PONT (1A00h-1A5Ah) ---
;   Ez a 23 byte EGYSZERRE ket dolog:
;     a) egy ervenyes egysoros TVC BASIC program szovegkent:
;          10 <token> USR 6656
;        (az autoloader/lista szempontjabol '... USR 6656'-nak latszik)
;     b) valodi Z80 gepi kod, ha a CPU kozvetlenul ide ugrik (CALL 6656):

1A00  0f           RRCA             ; hasznalaton kivuli mellekhatas (a BASIC-sorhossz bajtja is ez: 0Fh=15)
1A01  0a           LD A,(BC)        ; artalmatlan (ez a BASIC sorszam also bajtja is: 0Ah)
1A02  00           NOP              ; (a BASIC sorszam felso bajtja: 00h -> a sorszam maga: 10)
1A03  dd2055       JR NZ,0x1a5b     ; DD-prefix "elpazarolva" (JR-nek nincs IX/IY valtozata)
                                  ; a valodi futas soran ez a feltetel MINDIG teljesul
                                  ; (a BASIC-bol jovo 'USR()' hivas nullazza a Z jelzobitet),
                                  ; -> 1A5Bh-ra folytatodik, a lenti resz at lesz ugorva

; --- 1A06h-1A16h: UGYANEZEK A BAJTOK, MASODIK OLVASATBAN ---
;     (also, a fo programbol CALL 1A06h-val is hivva vannak - lasd 1C09h!)
;     BASIC-kent nezve folytatjak a szoveget: ' USR' + '6656' szam-literal +
;     sorveg (FFh) + BASIC-program-veg jelzes (00 00)
1A06  53           LD D,E
1A07  52           LD D,D
1A08  96           SUB (HL)
1A09  3636         LD (HL),0x36
1A0B  35           DEC (HL)
1A0C  3695         LD (HL),0x95
1A0E  ff           RST 0x38
1A0F  00           NOP
1A10  00           NOP
1A11  c3b31b       JP 0x1bb3
        ; -- CALL 1A06h eseten ez ERTELMESEN lefut: modosit egy (HL)-mutatott
        ;    bajtot, RST 38h-val 'kezzel' kivaltja a sajat megszakito rutinjat,
        ;    majd JP 1BB3h-ra folytatodik (l. a foprogramban)

; --- 3) A VALODI FOPROGRAM (1A5Bh-tol, ez fut le a gyakorlatban) ---

      ; Tolto byte (INC E) - csak azert kell, hogy a kodfolyam pontosan igazodjon,
      ; miutan a JR NZ ide ugrott (l. lentebb az 1A00-1A5A blokkot)
1A5B  1c             INC E
      ; === INICIALIZALAS: parameterek kiszamitasa ===
      ; A es DE a fejlecbe rejtett 'USR6656' szoveg bajtjaibol olvas ki nyers konstansokat
      ; (ld. 1A03-1A05 - ugyanazok a bajtok, amik BASIC-kent '" USR' szoveget adnak ki!)
1A5C  3a051a         LD A,(0x1a05)
1A5F  47             LD B,A
1A60  ed5b031a       LD DE,(0x1a03)
1A64  7a             LD A,D
1A65  32011d         LD (0x1d01),A
1A68  87             ADD A,A
1A69  c680           ADD A,0x80
1A6B  83             ADD A,E
1A6C  67             LD H,A
1A6D  c608           ADD A,8
1A6F  32e21c         LD (0x1ce2),A
1A72  2e00           LD L,0
1A74  228e1c         LD (0x1c8e),HL
1A77  2e3f           LD L,0x3f
1A79  22a01c         LD (0x1ca0),HL
1A7C  7d             LD A,L
1A7D  32861c         LD (0x1c86),A
1A80  78             LD A,B
1A81  92             SUB D
1A82  4f             LD C,A
1A83  c624           ADD A,0x24
1A85  92             SUB D
1A86  32041b         LD (0x1b04),A
1A89  79             LD A,C
1A8A  87             ADD A,A
1A8B  32f61a         LD (0x1af6),A
1A8E  32bf1c         LD (0x1cbf),A
1A91  87             ADD A,A
1A92  87             ADD A,A
1A93  32561d         LD (0x1d56),A
1A96  7a             LD A,D
1A97  87             ADD A,A
1A98  57             LD D,A
1A99  3d             DEC A
1A9A  32f71a         LD (0x1af7),A
1A9D  3e4e           LD A,0x4e
1A9F  92             SUB D
1AA0  3d             DEC A
1AA1  32fe1a         LD (0x1afe),A
      ; === RST 38h VEKTOR ELMENTESE ES IDEIGLENES ISR BEALLITASA ===
1AA4  f3             DI
1AA5  3a3800         LD A,(0x0038)
1AA8  32051b         LD (0x1b05),A
1AAB  2a3900         LD HL,(0x0039)
1AAE  22061b         LD (0x1b06),HL
      ; 0038h-ra 'JP 1B08h' kerul (C3h + cim) - klasszikus Z80 IM1 'vektor' trukk:
      ; mivel RST 38h mindig a 0038h-t hivja, oda irva egy JP utasitast,
      ; tetszoleges rutinra iranyithatjuk a megszakitast vektortabla nelkul
1AB1  3ec3           LD A,0xc3
1AB3  323800         LD (0x0038),A
1AB6  21081b         LD HL,0x1b08
1AB9  223900         LD (0x0039),HL
      ; engedelyezzuk a megszakitast, majd egy HALT-tal megvarjuk a kovetkezo
      ; kepfrissitest (idozites-szinkronizalas)
1ABC  fb             EI
1ABD  00             NOP
1ABE  76             HALT
      ; === A masodik megszakitaskezelo beallitasa: 1B0Ch ===
1ABF  f3             DI
1AC0  3ec3           LD A,0xc3
1AC2  323800         LD (0x0038),A
1AC5  210c1b         LD HL,0x1b0c
1AC8  223900         LD (0x0039),HL
      ; BC = 0071h (port 71h = CRTC 6845 adatregiszter -> OUTI-hoz)
1ACB  017100         LD BC,0x71
      ; CRTC regiszterek 15,14,13,12 (kurzor cim hi/lo, kepernyo-kezdocim hi/lo)
      ; nullazasa -> a raszter a VRAM elejerol induljon
1ACE  3e0f           LD A,15
1AD0  d370           OUT (0x0070),A
1AD2  ed41           OUT (C),B
1AD4  3d             DEC A
1AD5  d370           OUT (0x0070),A
1AD7  ed41           OUT (C),B
1AD9  3d             DEC A
1ADA  d370           OUT (0x0070),A
1ADC  ed41           OUT (C),B
1ADE  3d             DEC A
1ADF  d370           OUT (0x0070),A
1AE1  ed41           OUT (C),B
      ; 'volt megszakitas' jelzobajt torlese, majd EI+HALT: megvarjuk,
      ; amig a most beallitott ISR (1B0Ch) lefut egyszer, aztan visszaterunk
1AE3  af             XOR A
1AE4  329b1d         LD (0x1d9b),A
1AE7  fb             EI
1AE8  76             HALT
      ; RET - vege az init/beallito rutinnak
1AE9  c9             RET

1AEA  48656164732d557020446973706c617920283420737a926e206d936429 ; DEFM "Heads-Up Display (4 szinu mod)"
              ; TVC kodlap: 92h,93h = ekezetes i,o (i.e. "szinu"/"mod")
1B07  000000000000007f00020000000000000000 ; DEFB kitolto nullak a kov. cimzett blokkig

      ; === Rovid megszakitaskezelo teste (a fenti string UTAN, itt fut le a HALT
      ; alatt egyszer): par NOP-nyi kitoltes (idoziteshez), majd port 7
      ; (cursor/hang IT torles), EI, RET
1B19  d307           OUT (0x0007),A
1B1B  fb             EI
1B1C  c9             RET
      ; === Nagyobb megszakitaskezelo-valtozat: CRTC regiszterek atirasa
      ; az 1AF6h-tol kezdodo, korabban ONMODOSITO KODKENT kiszamitott
      ; konstansokbol (OUTI-val, regiszterek: 6,5,13,12,15,14,7) ===
      ; (a szimulacio szerint a normal scroll-ciklus NEM hivja ezt a valtozatot,
      ;  feltehetoen egy alternativ kepernyo-osszeallitashoz/kilepeskor hasznalt ut)
1B1D  f5             PUSH AF
1B1E  c5             PUSH BC
1B1F  e5             PUSH HL
1B20  21f61a         LD HL,0x1af6
1B23  0e71           LD C,0x71
1B25  3e06           LD A,6
1B27  d370           OUT (0x0070),A
1B29  eda3           OUTI
1B2B  3e04           LD A,4
1B2D  d370           OUT (0x0070),A
1B2F  eda3           OUTI
1B31  3c             INC A
1B32  d370           OUT (0x0070),A
1B34  eda3           OUTI
1B36  3e0d           LD A,13
1B38  d370           OUT (0x0070),A
1B3A  eda3           OUTI
1B3C  3d             DEC A
1B3D  d370           OUT (0x0070),A
1B3F  eda3           OUTI
1B41  3e0f           LD A,15
1B43  d370           OUT (0x0070),A
1B45  eda3           OUTI
1B47  3d             DEC A
1B48  d370           OUT (0x0070),A
1B4A  eda3           OUTI
1B4C  3e07           LD A,7
1B4E  d370           OUT (0x0070),A
1B50  eda3           OUTI
      ; epilogus: a kovetkezo megszakitasi vektor beallitasa (1B54h), majd
      ; regiszterek visszaallitasa, port 7 (IT torles), EI, RET
1B52  210000         LD HL,0
1B55  22001b         LD (0x1b00),HL
1B58  21541b         LD HL,0x1b54
1B5B  223900         LD (0x0039),HL
1B5E  e1             POP HL
1B5F  c1             POP BC
1B60  f1             POP AF
1B61  d307           OUT (0x0007),A
1B63  fb             EI
1B64  c9             RET
      ; === Meg egy hasonlo szerepu rutin: 16 szinu mod (OUT 6,2) bekapcsolasa,
      ; majd CRTC regiszterek atirasa az 1AFEh-tol tarolt konstansokbol ===
1B65  f5             PUSH AF
1B66  c5             PUSH BC
1B67  e5             PUSH HL
1B68  3e02           LD A,2
1B6A  d306           OUT (0x0006),A
1B6C  21fe1a         LD HL,0x1afe
1B6F  0e71           LD C,0x71
1B71  3e04           LD A,4
1B73  d370           OUT (0x0070),A
1B75  eda3           OUTI
1B77  3c             INC A
1B78  d370           OUT (0x0070),A
1B7A  eda3           OUTI
1B7C  3e0d           LD A,13
1B7E  d370           OUT (0x0070),A
1B80  eda3           OUTI
1B82  3d             DEC A
1B83  d370           OUT (0x0070),A
1B85  eda3           OUTI
1B87  3e0f           LD A,15
1B89  d370           OUT (0x0070),A
1B8B  eda3           OUTI
1B8D  3d             DEC A
1B8E  d370           OUT (0x0070),A
1B90  eda3           OUTI
1B92  3e07           LD A,7
1B94  d370           OUT (0x0070),A
1B96  eda3           OUTI
      ; kovetkezo ISR-vektor = 1B0Ch, majd visszater a megosztott epilogusba (1B5B)
1B98  218c1b         LD HL,0x1b8c
1B9B  18be           JR 0x1b5b
      ; === A scrollpozicio (HL) kiirasa a CRTC-be: port 71h-ra OUT (C),L es
      ; OUT (C),H = CRTC 12/13 regiszter (kepernyo-kezdocim) ===
1B9D  f5             PUSH AF
1B9E  c5             PUSH BC
1B9F  e5             PUSH HL
1BA0  219b1d         LD HL,0x1d9b
1BA3  34             INC (HL)
1BA4  2a001b         LD HL,(0x1b00)
1BA7  0e71           LD C,0x71
1BA9  3e0f           LD A,15
1BAB  d370           OUT (0x0070),A
1BAD  ed69           OUT (C),L
1BAF  3d             DEC A
1BB0  d370           OUT (0x0070),A
1BB2  ed61           OUT (C),H
1BB4  010000         LD BC,0
1BB7  09             ADD HL,BC
1BB8  22fb1a         LD (0x1afb),HL
      ; grafikus mod = 1 (4 szinu) bekapcsolasa (port 6h), majd a soron
      ; kovetkezo ISR-vektor beallitasa es ugras a megosztott epilogusba
1BBB  3e01           LD A,1
1BBD  d306           OUT (0x0006),A
1BBF  210c1b         LD HL,0x1b0c
1BC2  1897           JR 0x1b5b
      ; === 'CALL 1A06h' - a fentebb mar targyalt polyglott rutin hivasa ===
      ; RST 30h hivas C=1 (VID_CHOUT fuggveny) - a hivas a 'poliglott'
      ; bajtokon keresztul fut le, majd JP 1BB3h-ra folytatodik
1BC4  dde5           PUSH IX
1BC6  0e01           LD C,1
1BC8  f7             RST 0x30
1BC9  04             INC B
      ; === Grafikus lap valtas (port 2/3 arnyekbajt) + VRAM torles/feltoltes ===
      ; LD (0003h),A + OUT (02h),A: az irasvedett port 2 tartalmanak RAM-beli
      ; arnyekmasolata a 0003h cimen (szokasos konvencio iras-csak portoknal)
1BCA  f3             DI
1BCB  3e90           LD A,0x90
1BCD  320300         LD (0x0003),A
1BD0  d302           OUT (0x0002),A
      ; 8000h-tol 400h (1024) byte FFh-vel feltoltve (LDIR) - Grafika16 VRAM 2. lap eleje
1BD2  210080         LD HL,0x8000
1BD5  110180         LD DE,0x8001
1BD8  01ff03         LD BC,0x3ff
1BDB  36ff           LD (HL),0xff
1BDD  edb0           LDIR
      ; RST 30h hivas (BABS/BREL sugarpozicionalas vagy BKOUT - DE=03B0h,BC=28h)
1BDF  012800         LD BC,0x28
1BE2  11b003         LD DE,0x3b0
1BE5  f7             RST 0x30
1BE6  0611           LD B,0x11
1BE8  d9             EXX
1BE9  1a             LD A,(DE)
1BEA  011d00         LD BC,0x1d
1BED  f7             RST 0x30
1BEE  02             LD (BC),A
      ; 8600h-tol B80h (2944) byte 00h-val feltoltve (LDIR) - a lap tobbi resze torolve
1BEF  210086         LD HL,0x8600
1BF2  110186         LD DE,0x8601
1BF5  017f0b         LD BC,0xb7f
1BF8  3600           LD (HL),0
1BFA  edb0           LDIR
      ; CALL 1D8Bh - feltehetoen palettat/modot beallito segedrutin
1BFC  3e01           LD A,1
1BFE  cd8b1d         CALL 0x1d8b
      ; === FO SCROLL-CIKLUS KEZDETE ===
      ; A=2, BC=1902h, HL=2044h beallitas utan hivja az 1A06h 'poliglott' rutint
      ; (2044h mar az ADATBLOKKBAN van - ez a kep egy resze, amit a rutin
1C01  3e02           LD A,2
1C03  010219         LD BC,0x1902
1C06  214420         LD HL,0x2044
1C09  cd061a         CALL 0x1a06
      ; egy szamlalo/zaszlo nullazasa, majd segedrutin hivasa
1C0C  af             XOR A
1C0D  32071e         LD (0x1e07),A
1C10  cd561c         CALL 0x1c56
      ; === Scroll-eltolas szamitas: (1C4Eh) szamlalo +/-1Eh (30) lepesekkel,
      ; iranytol fuggoen (1D9Dh zaszlo 1..3 kozott ciklikusan) ===
      ; amikor a vegponthoz er, iranyt valt (klasszikus oda-vissza scroll-logika)
1C13  215f00         LD HL,0x5f
1C16  2b             DEC HL
1C17  22031c         LD (0x1c03),HL
1C1A  7c             LD A,H
1C1B  b5             OR L
1C1C  c2ff1b         JP nz,0x1bff
1C1F  3e00           LD A,0
1C21  b7             OR A
1C22  ca321c         JP z,0x1c32
1C25  2a4e1c         LD HL,(0x1c4e)
1C28  011e00         LD BC,0x1e
1C2B  09             ADD HL,BC
1C2C  224e1c         LD (0x1c4e),HL
1C2F  3a9d1d         LD A,(0x1d9d)
1C32  3d             DEC A
1C33  329d1d         LD (0x1d9d),A
1C36  fe01           CP 1
1C38  c24d1c         JP nz,0x1c4d
1C3B  3e00           LD A,0
1C3D  320f1c         LD (0x1c0f),A
1C40  c34d1c         JP 0x1c4d
1C43  2a4e1c         LD HL,(0x1c4e)
1C46  01e2ff         LD BC,0xffe2
1C49  09             ADD HL,BC
1C4A  224e1c         LD (0x1c4e),HL
1C4D  3a9d1d         LD A,(0x1d9d)
1C50  3c             INC A
1C51  329d1d         LD (0x1d9d),A
1C54  fe03           CP 3
1C56  c24d1c         JP nz,0x1c4d
1C59  3e01           LD A,1
1C5B  320f1c         LD (0x1c0f),A
1C5E  215f00         LD HL,0x5f
1C61  22031c         LD (0x1c03),HL
1C64  c3ff1b         JP 0x1bff
      ; === Segedrutinok hivasa: billentyu-ellenorzes (1DB2h), fazisszamlalo
      ; novelese (1D44h), interrupt-vektor visszaallitas (1D8Fh) ===
1C67  cdb21d         CALL 0x1db2
1C6A  cd441d         CALL 0x1d44
1C6D  cd8f1d         CALL 0x1d8f
      ; === A scroll aktualis 'ablakanak' szamitasa a nagy kepadatban: ===
      ; ha az eltolas tullepi a kep szelet (20F6h), visszaugrik 2044h-ra
      ; -> KORKOROS (hurkolt) SCROLL a nagy adatblokkban
1C70  01b300         LD BC,0xb3
1C73  114320         LD DE,0x2043
1C76  13             INC DE
1C77  21f620         LD HL,0x20f6
1C7A  b7             OR A
1C7B  ed52           SBC HL,DE
1C7D  eb             EX DE,HL
1C7E  3003           JR nc,0x1c83
1C80  214420         LD HL,0x2044
1C83  22631c         LD (0x1c63),HL
      ; === VRAM-cim elokeszites (3Fh-es maszkolas -> 64-byte-os sortavolsag!
      ; pontosan egyezik a Grafika16 mod ismert 64-byte-os VRAM sor-stride-javal) ===
1C86  2af91a         LD HL,(0x1af9)
1C89  23             INC HL
1C8A  cba4           RES 4,H
1C8C  22f91a         LD (0x1af9),HL
1C8F  010000         LD BC,0
1C92  09             ADD HL,BC
1C93  22021b         LD (0x1b02),HL
1C96  3e00           LD A,0
1C98  3d             DEC A
1C99  e63f           AND 0x3f
1C9B  32861c         LD (0x1c86),A
1C9E  210000         LD HL,0
1CA1  2c             INC L
1CA2  cb75           BIT 6,L
1CA4  2807           JR z,0x1cad
1CA6  2e00           LD L,0
1CA8  24             INC H
1CA9  cbb4           RES 6,H
1CAB  cbfc           SET 7,H
1CAD  228e1c         LD (0x1c8e),HL
1CB0  210000         LD HL,0
1CB3  2c             INC L
1CB4  cb75           BIT 6,L
1CB6  2807           JR z,0x1cbf
1CB8  2e00           LD L,0
1CBA  24             INC H
1CBB  cbb4           RES 6,H
      ; === 'Fill/blit' segedrutin: 4 db 64-byte-os sor felvaltva masolasa
      ; (BC = ugras a kov. sorra) - valoszinuleg egy kepresz/csempe kirajzolasa ===
1CBD  cbfc           SET 7,H
1CBF  22a01c         LD (0x1ca0),HL
1CC2  014000         LD BC,0x40
1CC5  11801f         LD DE,0x1f80
1CC8  cdbd1c         CALL 0x1cbd
1CCB  c3d91c         JP 0x1cd9
1CCE  dd2e00         LD IXL,0
1CD1  1a             LD A,(DE)
1CD2  13             INC DE
1CD3  77             LD (HL),A
1CD4  09             ADD HL,BC
1CD5  1a             LD A,(DE)
1CD6  13             INC DE
1CD7  77             LD (HL),A
1CD8  09             ADD HL,BC
      ; negyszeres LDI-lanc + laphatar-maszkolas (3Fh/80h) - azonos mintazat,
      ; csak kulon belepesi ponttal (meret-optimalizalt kod-megosztas)
1CD9  1a             LD A,(DE)
1CDA  13             INC DE
1CDB  77             LD (HL),A
1CDC  09             ADD HL,BC
1CDD  1a             LD A,(DE)
1CDE  13             INC DE
1CDF  77             LD (HL),A
1CE0  09             ADD HL,BC
1CE1  cbb4           RES 6,H
1CE3  cbfc           SET 7,H
1CE5  dd2d           DEC IXL
1CE7  20e8           JR nz,0x1cd1
1CE9  c9             RET
      ; === HL=(1CA0h) pozicio-ellenorzes: ha elerte a laphatart (003Fh),
      ; atszamolja a kov. VRAM-lap cimet (8000h alapu, 64-es leptekben) ===
1CEA  2aa01c         LD HL,(0x1ca0)
1CED  7d             LD A,L
1CEE  fe3f           CP 0x3f
1CF0  c0             RET nz
1CF1  7c             LD A,H
1CF2  fe00           CP 0
1CF4  c0             RET nz
1CF5  3ae21c         LD A,(0x1ce2)
1CF8  c608           ADD A,8
1CFA  e63f           AND 0x3f
1CFC  f680           OR 0x80
1CFE  32e21c         LD (0x1ce2),A
      ; 8000h-alapu lapcim-szamitas, majd 200h (512) byte-os LDI-lanc
      ; (16x LDI = egy 'nagy' blokk atmasolasa, feltehetoen egy scroll-sav)
1D01  210080         LD HL,0x8000
1D04  7c             LD A,H
1D05  c608           ADD A,8
1D07  e63f           AND 0x3f
1D09  f680           OR 0x80
1D0B  32f21c         LD (0x1cf2),A
1D0E  57             LD D,A
1D0F  5d             LD E,L
1D10  dd2e00         LD IXL,0
1D13  010002         LD BC,0x200
1D16  eda0           LDI
1D18  eda0           LDI
1D1A  eda0           LDI
1D1C  eda0           LDI
1D1E  eda0           LDI
1D20  eda0           LDI
1D22  eda0           LDI
1D24  eda0           LDI
1D26  eda0           LDI
1D28  eda0           LDI
1D2A  eda0           LDI
1D2C  eda0           LDI
1D2E  eda0           LDI
1D30  eda0           LDI
1D32  eda0           LDI
1D34  eda0           LDI
1D36  ea051d         JP pe,0x1d05
      ; laphatar-maszkolas mindket pointerre, majd a ciklus zarasa
1D39  7a             LD A,D
1D3A  e63f           AND 0x3f
1D3C  f680           OR 0x80
1D3E  57             LD D,A
1D3F  7c             LD A,H
1D40  e63f           AND 0x3f
1D42  f680           OR 0x80
1D44  67             LD H,A
1D45  dd2d           DEC IXL
1D47  c2021d         JP nz,0x1d02
      ; === Kis segedfuggveny: egy 0..15 kozotti fazisszamlalo (1B43h) novelese ===
1D4A  3a431b         LD A,(0x1b43)
1D4D  c602           ADD A,2
1D4F  e60f           AND 15
1D51  32431b         LD (0x1b43),A
1D54  c9             RET
      ; === Masik blit-valtozat: soronkenti (BC-lepeses) byte-masolas
      ; port 2/3 lapvaltassal a masolas elott/utan (VRAM be/kilapozas) ===
1D55  3eb0           LD A,0xb0
1D57  320300         LD (0x0003),A
1D5A  d302           OUT (0x0002),A
1D5C  2a631c         LD HL,(0x1c63)
1D5F  01b300         LD BC,0xb3
1D62  11801f         LD DE,0x1f80
1D65  dd2e00         LD IXL,0
1D68  7e             LD A,(HL)
1D69  12             LD (DE),A
1D6A  09             ADD HL,BC
1D6B  13             INC DE
1D6C  dd2d           DEC IXL
1D6E  c2571d         JP nz,0x1d57
1D71  3e90           LD A,0x90
1D73  320300         LD (0x0003),A
1D76  d302           OUT (0x0002),A
1D78  c9             RET
      ; === Az indulo (RST 38h) vektor VISSZAALLITASA es a 0070h regiszter
      ; visszairasa - ISR/mod lezarasa, majd EI, RET ===
1D79  f1             POP AF
1D7A  dde1           POP IX
1D7C  f3             DI
1D7D  213820         LD HL,0x2038
1D80  cda51d         CALL 0x1da5
1D83  3e01           LD A,1
1D85  d306           OUT (0x0006),A
1D87  3e70           LD A,0x70
1D89  320300         LD (0x0003),A
1D8C  d302           OUT (0x0002),A
1D8E  3a051b         LD A,(0x1b05)
1D91  323800         LD (0x0038),A
1D94  2a061b         LD HL,(0x1b06)
1D97  223900         LD (0x0039),HL
1D9A  fb             EI
1D9B  c9             RET
      ; kis segedrutin: zaszlo mentese es visszateres
1D9C  329d1d         LD (0x1d9d),A
1D9F  c9             RET
      ; === BILLENTYUZET-VIZSGALAT (kilepes-figyeles) ===
      ; port 03h = sor kivalasztas, port 58h (IN) = oszlop beolvasas,
      ; 3. bit vizsgalata -> ha lenyomtak billentyut, jelzot allit es kilep
1DA0  3e07           LD A,7
1DA2  d303           OUT (0x0003),A
1DA4  db58           IN A,(0x0058)
1DA6  cb5f           BIT 3,A
1DA8  ca681d         JP z,0x1d68
1DAB  3e00           LD A,0
1DAD  fe02           CP 2
1DAF  38ef           JR c,0x1da0
1DB1  af             XOR A
1DB2  329b1d         LD (0x1d9b),A
1DB5  c9             RET
      ; === Kis segedrutin: 4 CRTC regiszter (3,4,5,...) sorozatos irasa OUTI-val ===
1DB6  01710c         LD BC,0xc71
1DB9  3e03           LD A,3
1DBB  3c             INC A
1DBC  d370           OUT (0x0070),A
1DBE  eda3           OUTI
1DC0  20f9           JR nz,0x1dbb
1DC2  c9             RET
      ; === Pozicio/keret-szamitas segedfuggveny (cimzsonglorkodes maszkokkal) ===
1DC3  2a8e1c         LD HL,(0x1c8e)
1DC6  011e14         LD BC,0x141e
1DC9  09             ADD HL,BC
1DCA  cbb4           RES 6,H
1DCC  cbfc           SET 7,H
1DCE  3a861c         LD A,(0x1c86)
1DD1  d61d           SUB 0x1d
1DD3  2802           JR z,0x1dd7
1DD5  3005           JR nc,0x1ddc
1DD7  24             INC H
1DD8  cbb5           RES 6,L
1DDA  182c           JR 0x1e08
1DDC  d605           SUB 5
1DDE  3028           JR nc,0x1e08
1DE0  5f             LD E,A
1DE1  ed44           NEG
1DE3  32a51e         LD (0x1ea5),A
1DE6  4f             LD C,A
1DE7  7b             LD A,E
1DE8  c605           ADD A,5
1DEA  325b1e         LD (0x1e5b),A
1DED  47             LD B,A
1DEE  3e40           LD A,0x40
1DF0  91             SUB C
1DF1  32ad1e         LD (0x1ead),A
1DF4  3e40           LD A,0x40
1DF6  90             SUB B
1DF7  32661e         LD (0x1e66),A
1DFA  3e05           LD A,5
1DFC  91             SUB C
1DFD  32f31e         LD (0x1ef3),A
      ; (folytatas - hataresetek kezelese a keret ket szelen)
1E00  3e05           LD A,5
1E02  90             SUB B
1E03  32711e         LD (0x1e71),A
1E06  180f           JR 0x1e17
1E08  3e05           LD A,5
1E0A  325b1e         LD (0x1e5b),A
1E0D  3e3b           LD A,0x3b
1E0F  32661e         LD (0x1e66),A
1E12  3e00           LD A,0
1E14  32711e         LD (0x1e71),A
      ; === Nagyobb blokk: ket 64-byte-os VRAM-sav torlese/feltoltese
      ; (LDI-hurok + laphatar-maszkolas), majd hasonlo muvelet egy masik
      ; pufferre - valoszinuleg a kep aljanak/tetejenek elsimitasa ===
1E17  3e00           LD A,0
1E19  b7             OR A
1E1A  284c           JR z,0x1e68
1E1C  e5             PUSH HL
1E1D  af             XOR A
1E1E  32071e         LD (0x1e07),A
1E21  210000         LD HL,0
1E24  114e1f         LD DE,0x1f4e
1E27  e5             PUSH HL
1E28  eb             EX DE,HL
1E29  3e0a           LD A,10
1E2B  010000         LD BC,0
1E2E  eda0           LDI
1E30  ea1d1e         JP pe,0x1e1d
1E33  010000         LD BC,0
1E36  eb             EX DE,HL
1E37  09             ADD HL,BC
1E38  cbb4           RES 6,H
1E3A  cbfc           SET 7,H
1E3C  eb             EX DE,HL
1E3D  3d             DEC A
1E3E  c21a1e         JP nz,0x1e1a
1E41  eb             EX DE,HL
1E42  e1             POP HL
1E43  3a1b1e         LD A,(0x1e1b)
1E46  fe05           CP 5
1E48  281d           JR z,0x1e67
1E4A  4f             LD C,A
1E4B  09             ADD HL,BC
1E4C  24             INC H
1E4D  cbb5           RES 6,L
1E4F  eb             EX DE,HL
1E50  3e0a           LD A,10
1E52  010000         LD BC,0
1E55  eda0           LDI
1E57  ea441e         JP pe,0x1e44
1E5A  010000         LD BC,0
1E5D  eb             EX DE,HL
1E5E  09             ADD HL,BC
1E5F  cbb4           RES 6,H
1E61  cbfc           SET 7,H
1E63  eb             EX DE,HL
1E64  3d             DEC A
1E65  20eb           JR nz,0x1e52
1E67  e1             POP HL
1E68  22111e         LD (0x1e11),HL
1E6B  3e00           LD A,0
1E6D  321b1e         LD (0x1e1b),A
1E70  32841e         LD (0x1e84),A
1E73  32ff1e         LD (0x1eff),A
1E76  3e00           LD A,0
1E78  32231e         LD (0x1e23),A
1E7B  328c1e         LD (0x1e8c),A
1E7E  32111f         LD (0x1f11),A
1E81  3e00           LD A,0
1E83  32fb1e         LD (0x1efb),A
1E86  e5             PUSH HL
1E87  114e1f         LD DE,0x1f4e
1E8A  af             XOR A
1E8B  32071e         LD (0x1e07),A
1E8E  114e1f         LD DE,0x1f4e
1E91  e5             PUSH HL
1E92  3e0a           LD A,10
1E94  010000         LD BC,0
1E97  eda0           LDI
1E99  ea861e         JP pe,0x1e86
1E9C  010000         LD BC,0
1E9F  09             ADD HL,BC
1EA0  cbb4           RES 6,H
1EA2  cbfc           SET 7,H
1EA4  3d             DEC A
1EA5  c2831e         JP nz,0x1e83
1EA8  e1             POP HL
1EA9  3a841e         LD A,(0x1e84)
1EAC  fe05           CP 5
1EAE  282a           JR z,0x1eda
1EB0  4f             LD C,A
1EB1  09             ADD HL,BC
1EB2  24             INC H
1EB3  cbb5           RES 6,L
1EB5  3e00           LD A,0
1EB7  32421e         LD (0x1e42),A
1EBA  32b71e         LD (0x1eb7),A
1EBD  3e00           LD A,0
1EBF  324a1e         LD (0x1e4a),A
1EC2  32bf1e         LD (0x1ebf),A
1EC5  3e0a           LD A,10
1EC7  010000         LD BC,0
1ECA  eda0           LDI
1ECC  eab91e         JP pe,0x1eb9
1ECF  010000         LD BC,0
1ED2  09             ADD HL,BC
1ED3  cbb4           RES 6,H
1ED5  cbfc           SET 7,H
1ED7  3d             DEC A
1ED8  20ed           JR nz,0x1ec7
      ; a ketto kozotti 'kevero' (AND/OR maszkolas - ket kepresz osszefesulese
      ; ugyanazon a bajton, klasszikus 'maszk majd vagy' raszter-blend)
1EDA  3c             INC A
1EDB  32071e         LD (0x1e07),A
1EDE  e1             POP HL
1EDF  111c1f         LD DE,0x1f1c
1EE2  e5             PUSH HL
1EE3  d5             PUSH DE
1EE4  cdf71e         CALL 0x1ef7
1EE7  d1             POP DE
1EE8  e1             POP HL
1EE9  3a841e         LD A,(0x1e84)
1EEC  fe05           CP 5
1EEE  c8             RET z
1EEF  4f             LD C,A
1EF0  eb             EX DE,HL
1EF1  09             ADD HL,BC
1EF2  eb             EX DE,HL
1EF3  09             ADD HL,BC
1EF4  24             INC H
1EF5  cbb5           RES 6,L
1EF7  3ab71e         LD A,(0x1eb7)
1EFA  32ff1e         LD (0x1eff),A
1EFD  3abf1e         LD A,(0x1ebf)
1F00  32111f         LD (0x1f11),A
1F03  3e00           LD A,0
1F05  32fb1e         LD (0x1efb),A
      ; === Utolso blit-hurok: 5 sor x 10 byte-os terulet maszkolt (AND/OR)
      ; masolasa, laphatar-korrekcioval -> RET a kodresz vegen (1F2Ch) ===
1F08  dd260a         LD IXH,10
1F0B  010100         LD BC,1
1F0E  dd2e05         LD IXL,5
1F11  1a             LD A,(DE)
1F12  2f             CPL
1F13  a6             AND (HL)
1F14  1a             LD A,(DE)
1F15  b6             OR (HL)
1F16  77             LD (HL),A
1F17  13             INC DE
1F18  23             INC HL
1F19  dd2d           DEC IXL
1F1B  c2001f         JP nz,0x1f00
1F1E  eb             EX DE,HL
1F1F  09             ADD HL,BC
1F20  eb             EX DE,HL
1F21  0e3b           LD C,0x3b
1F23  09             ADD HL,BC
1F24  cbb4           RES 6,H
1F26  cbfc           SET 7,H
1F28  dd25           DEC IXH
1F2A  20df           JR nz,0x1f0b
1F2C  c9             RET

; --- 4) A NAGY KEPADAT-BLOKK (1F2Dh - A0FCh, 33232 byte) ---
;     Innentol NEM KOD, hanem a scrollozott kep nyers Grafika16 VRAM-adata
;     ($55/$AA maszkokkal interlace-elt I-G-R-B nibble-parok, 64 byte/sor).
      elso 32 byte:  0055ffaa0055ffffffaaffffffffffff00ff00ffff00ff00ffffffffffffffff
      utolso 32 byte:c0c0c0c0c0c0c0c0c0c0c042c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0
      meret: 33232 byte (1F2Dh - A0FCh)