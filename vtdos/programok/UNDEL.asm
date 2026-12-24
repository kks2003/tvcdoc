;===========================================================================
; UNDEL.COM 1.2 - törölt fájlok visszaállítása VT-DOS lemezen (Copyright 1987 IS Systems Ltd.)
; Kommentelt disassembly. Eredeti: UTILS\UNDEL.COM, 3712 bájt, MD5 ab4918a97a639b836e2177ec2470cbbd
;
; Formátum: UNDEL fájlnév [/H]
; Fordítás: sjasmplus --raw=UNDEL.NEW UNDEL.asm  (az eredetivel bájtra azonos fájlt ad)
;
; Elv: a VT-DOS törléskor csak az utolsó FAT-példányban hagyja meg a fájl láncát, a könyvtárbejegyzés
; 0Ch bájtjába pedig elteszi a név első betűjét (tvcvt-doskompfdiszk.md, 5.3.3.5.).
; A program mindkét FAT-ot 16 bites szavakra bontja, megkeresi a visszahozható láncokat, majd
; a könyvtárbejegyzést és az összes FAT-példányt visszaírja.
;
; FAT-munkatábla (FATLAST), egy elem = 16 bit. Alsó 12 bit: következő alapegység. Jelzőbitek:
; bit 12: szabad, de az utolsó FAT még őrzi (visszahozható)
; bit 13: visszahozható elem mutat rá (tehát nem lánc eleje)
; bit 14: élő lánc eleme mutat rá
;
; Találati rekord (43 bájt, RECS-től): +00h jelzők, +01h 32 bájtos könyvtárbejegyzés, +21h 10 bájt könyvtári hely
; bit 0: megvizsgálva, 1: kiejtve, 2: visszaállítva, 3: alkönyvtár, 4: hibás alkönyvtár,
; bit 5: a méretet módosítani kellett, 6: ilyen nevű élő bejegyzés már van, 7: érvényes rekord
;===========================================================================

BDOS         EQU 0005h              ; VT-BDOS belépési pont, C = funkció
MEMTOP       EQU 0006h              ; a szabad memória teteje
FISH         EQU 0008h              ; VT-DOS fájlkezelő, A = funkció
CD_GOOD      EQU 05B7h              ; LD A,08h, a hiba-ág átugorja
V095B        EQU 095Bh              ; utasítás belsejébe mutat
V096C        EQU 096Ch              ; utasítás belsejébe mutat
L0E05        EQU 0E05h              ; utasítás belsejébe mutat

        ORG 0100h

        JP START                    ; 0100  C33B01

; Azonosító szöveg a TYPE parancsnak (1Ah = szövegvég)
IDENT:
        DB 1Bh,"l",0Dh,"VT-DOS UNDEL "; 0103
        DB "1.2",0Dh,0Ah,"Copyright ("; 0113
        DB "1987) IS Systems"       ; 0123
        DB " Ltd.",0Dh,0Ah,1Ah      ; 0133

;---------------------------------------------------------------------------
; FŐPROGRAM
;---------------------------------------------------------------------------
START:
        LD SP,UNITDESC              ; 013B  31A308
        CALL SETERR                 ; 013E  CD7301      lemezhiba-kezelő
        CALL PARSE                  ; 0141  CD7B01      fájlnév elemzése
        CALL GETUNIT                ; 0144  CD0702      lemezparaméterek, alkalmas-e a lemez
        CALL READFATS               ; 0147  CD3F02      mindkét FAT beolvasása és kibontása
        CALL MARK                   ; 014A  CDD602      visszahozható láncok megjelölése
        CALL SCANDEL                ; 014D  CD5203      törölt bejegyzések keresése
        CALL SCANLIVE               ; 0150  CD0E04      névütközések az élő bejegyzésekkel
        CALL SELECT                 ; 0153  CD5804      több azonos kezdetű jelölt közül a legjobb kiválasztása
        CALL RESTORE                ; 0156  CDF705      visszaállítás és kiírás
        CALL WRITEFAT               ; 0159  CD4007      FAT visszaírása
        XOR A                       ; 015C  AF
        JR EXIT                     ; 015D  180D
CANNOT:
        CALL CRLF                   ; 015F  CDF00C      1. üzenet: "Cannot undelete on this disk"
        LD A,1                      ; 0162  3E01
        CALL PRTMSG                 ; 0164  CDE40C
        CALL CRLF                   ; 0167  CDF00C      1Fh: az üzenetet már kiírtuk
        LD A,1Fh                    ; 016A  3E1F

;---------------------------------------------------------------------------
; KILÉPÉS, A = hibakód
;---------------------------------------------------------------------------
EXIT:
        LD B,A                      ; 016C  47
        LD C,80h                    ; 016D  0E80        BDOS 80h: kilépés hibakóddal
        CALL BDOS                   ; 016F  CD0500
        RST 0                       ; 0172  C7

;---------------------------------------------------------------------------
; Lemezhiba-szubrutin beállítása
;---------------------------------------------------------------------------
SETERR:
        LD C,83h                    ; 0173  0E83        BDOS 83h: lemezhiba-szubrutin
        LD DE,DISKERR               ; 0175  111C0D
        JP BDOS                     ; 0178  C30500

;---------------------------------------------------------------------------
; PARANCSSOR ELEMZÉSE
; Csak egy fájlnevet fogad el. Ha a név egy létező könyvtár, annak minden törölt bejegyzését keresi.
;---------------------------------------------------------------------------
PARSE:
        CALL NOP_RET                ; 017B  CD480E
        LD HL,0081h                 ; 017E  218100      a parancssor a 0081h címen
        CALL SKIPBL                 ; 0181  CDFB01
        LD DE,SRCHFCB               ; 0184  11B908
        LD C,0                      ; 0187  0E00
        LD A,1                      ; 0189  3E01        FISH 01h: útvonalnév elemzése
        CALL DOFISH                 ; 018B  CD4E09
        JP NZ,EXIT                  ; 018E  C26C01
        EX DE,HL                    ; 0191  EB
        LD A,C                      ; 0192  79
        CALL SKIPBL1                ; 0193  CDFC01      maradt még paraméter: 8Eh (.IPARM)
        EX DE,HL                    ; 0196  EB
        OR A                        ; 0197  B7
        LD A,8Eh                    ; 0198  3E8E
        JP NZ,EXIT                  ; 019A  C26C01
        LD A,0FFh                   ; 019D  3EFF        használatlan FCB
        LD (SRCHFCB),A              ; 019F  32B908
        LD A,B                      ; 01A2  78          volt-e fájlnév?
        AND 18h                     ; 01A3  E618
        JR NZ,PA_FIND               ; 01A5  200F
PA_ALL:
        SET 5,B                     ; 01A7  CBE8        név nélkül: "???????????"
        EXX                         ; 01A9  D9
        LD HL,ALLNAMES              ; 01AA  21F001
        LD DE,PATTERN               ; 01AD  11C108
        LD BC,0Bh                   ; 01B0  010B00
        LDIR                        ; 01B3  EDB0
        EXX                         ; 01B5  D9
PA_FIND:
        PUSH BC                     ; 01B6  C5          az útvonal végigkövetése kereséssel
        LD DE,SRCHFCB               ; 01B7  11B908
        LD BC,FOUNDFCB              ; 01BA  01F408
        LD A,4                      ; 01BD  3E04        FISH 04h: első keresése
        CALL DOFISH                 ; 01BF  CD4E09
        POP BC                      ; 01C2  C1
        JR NZ,PA_ERR                ; 01C3  2023
        BIT 5,B                     ; 01C5  CB68
        JR NZ,PA_RET                ; 01C7  2024
        LD A,(FOUNDATTR)            ; 01C9  3A0709
        BIT 4,A                     ; 01CC  CB67        könyvtárat talált?
        JR Z,PA_RET                 ; 01CE  281D
        PUSH BC                     ; 01D0  C5
        LD HL,SRCHFCB               ; 01D1  21B908
        LD DE,FOUNDFCB              ; 01D4  11F408
        LD B,30h                    ; 01D7  0630
PA_SWAP:
        LD A,(DE)                   ; 01D9  1A          a talált FCB lesz a keresési FCB
        LD C,(HL)                   ; 01DA  4E
        LD (HL),A                   ; 01DB  77
        LD A,C                      ; 01DC  79
        LD (DE),A                   ; 01DD  12
        INC HL                      ; 01DE  23
        INC DE                      ; 01DF  13
        DJNZ PA_SWAP                ; 01E0  10F7
        POP BC                      ; 01E2  C1
        LD HL,FOUNDFCB              ; 01E3  21F408
        JR PA_ALL                   ; 01E6  18BF
PA_ERR:
        CP 0A1h                     ; 01E8  FEA1        A1h (.NOFIL) itt nem hiba
        JP NZ,EXIT                  ; 01EA  C26C01
PA_RET:
        JP NOP_RET                  ; 01ED  C3480E
ALLNAMES:
        DB "???????????"            ; 01F0

;---------------------------------------------------------------------------
; Szóközök átlépése
;---------------------------------------------------------------------------
SKIPBL:
        LD A,(HL)                   ; 01FB  7E
SKIPBL1:
        INC HL                      ; 01FC  23
        CP 20h                      ; 01FD  FE20
        JR Z,SKIPBL                 ; 01FF  28FA
        CP 9                        ; 0201  FE09
        JR Z,SKIPBL                 ; 0203  28F6
        DEC HL                      ; 0205  2B
        RET                         ; 0206  C9

;---------------------------------------------------------------------------
; LEMEZPARAMÉTEREK
; A FISH egységleíró 22 bájtjának másolása a diszk-RAM-ból (UNITDESC).
;---------------------------------------------------------------------------
GETUNIT:
        LD A,(DRIVE)                ; 0207  3AC008
        LD B,A                      ; 020A  47
        LD A,16h                    ; 020B  3E16        FISH 16h: logikai meghajtó -> aktuális egység
        CALL DOFISH                 ; 020D  CD4E09
        JP NZ,EXIT                  ; 0210  C26C01
        DI                          ; 0213  F3          diszk-RAM a 3. lapra
        LD A,0F0h                   ; 0214  3EF0
        OUT (02h),A                 ; 0216  D302
        LD DE,UNITDESC              ; 0218  11A308
        LD BC,0016h                 ; 021B  011600
        LDIR                        ; 021E  EDB0
        LD A,0B0h                   ; 0220  3EB0
        OUT (02h),A                 ; 0222  D302
        EI                          ; 0224  FB
        LD A,(VOLID)                ; 0225  3AB408
        ADD A,A                     ; 0228  87          bit 7 = nincs kötetazonosító (MS-DOS vagy MSX-DOS lemez)
        JP C,CANNOT                 ; 0229  DA5F01
        LD A,(NFATS)                ; 022C  3AA908
        DEC A                       ; 022F  3D          csak egy FAT van: nincs miből visszaállítani
        JP Z,CANNOT                 ; 0230  CA5F01
        LD A,(DIRTY)                ; 0233  3AB308      "piszkos lemez" jelző: 0 = nincs törölt fájl, A1h (.NOFIL)
        OR A                        ; 0236  B7
        LD A,0A1h                   ; 0237  3EA1
        JP Z,EXIT                   ; 0239  CA6C01
        JP NOP_RET                  ; 023C  C3480E

;---------------------------------------------------------------------------
; MINDKÉT FAT BEOLVASÁSA
; Memória: FAT1 tábla, FATLAST tábla, RECS (2-2 bájt alapegységenként).
;---------------------------------------------------------------------------
READFATS:
        LD HL,(MAXCL)               ; 023F  2AB108
        ADD HL,HL                   ; 0242  29
        EX DE,HL                    ; 0243  EB
        LD HL,TABLES                ; 0244  215A0F      a program végétől kezdődnek a táblák
        LD (FAT1TAB),HL             ; 0247  229D07
        ADD HL,DE                   ; 024A  19
        JR C,NOMEM                  ; 024B  3811
        LD (FATLAST),HL             ; 024D  229F07
        ADD HL,DE                   ; 0250  19
        JR C,NOMEM                  ; 0251  380B
        LD (RECS),HL                ; 0253  22A107
        LD DE,(0006h)               ; 0256  ED5B0600
        SBC HL,DE                   ; 025A  ED52
        JR C,RF_OK                  ; 025C  3805
NOMEM:
        LD A,8Ch                    ; 025E  3E8C        .NORAM
        JP EXIT                     ; 0260  C36C01
RF_OK:
        LD DE,(FATSTART)            ; 0263  ED5BA708
        LD HL,(FAT1TAB)             ; 0267  2A9D07
        CALL UNPACK                 ; 026A  CD8D02
        LD HL,LASTFAT               ; 026D  219507      mostantól az utolsó példányból olvasunk, tartalék nélkül
        SET 0,(HL)                  ; 0270  CBC6
        LD HL,(FATSTART)            ; 0272  2AA708      az utolsó FAT-példány kezdőszektora
        LD A,(FATSECS)              ; 0275  3AAC08
        LD E,A                      ; 0278  5F
        LD D,0                      ; 0279  1600
        LD A,(NFATS)                ; 027B  3AA908
        DEC A                       ; 027E  3D
RF_ADD:
        ADD HL,DE                   ; 027F  19
        DEC A                       ; 0280  3D
        JR NZ,RF_ADD                ; 0281  20FC
        EX DE,HL                    ; 0283  EB
        LD HL,(FATLAST)             ; 0284  2A9F07
        CALL UNPACK                 ; 0287  CD8D02
        JP NOP_RET                  ; 028A  C3480E

;---------------------------------------------------------------------------
; 12 bites FAT kibontása 16 bites szavakra (HL = cél, DE = szektor)
;---------------------------------------------------------------------------
UNPACK:
        PUSH HL                     ; 028D  E5
        LD BC,0                     ; 028E  010000
        EXX                         ; 0291  D9
        LD BC,(MAXCL)               ; 0292  ED4BB108
        POP HL                      ; 0296  E1
UNP_1:
        CALL GETNIB                 ; 0297  CDB002
        LD D,A                      ; 029A  57
        CALL GETNIB                 ; 029B  CDB002
        ADD A,A                     ; 029E  87
        ADD A,A                     ; 029F  87
        ADD A,A                     ; 02A0  87
        ADD A,A                     ; 02A1  87
        ADD A,D                     ; 02A2  82
        LD (HL),A                   ; 02A3  77
        INC HL                      ; 02A4  23
        CALL GETNIB                 ; 02A5  CDB002
        LD (HL),A                   ; 02A8  77
        INC HL                      ; 02A9  23
        DEC BC                      ; 02AA  0B
        LD A,B                      ; 02AB  78
        OR C                        ; 02AC  B1
        JR NZ,UNP_1                 ; 02AD  20E8
        RET                         ; 02AF  C9

;---------------------------------------------------------------------------
; Következő 4 bit a FAT-ból
;---------------------------------------------------------------------------
GETNIB:
        EXX                         ; 02B0  D9
        LD A,B                      ; 02B1  78
        OR C                        ; 02B2  B1
        JR NZ,GN_HAVE               ; 02B3  2016
        LD HL,LASTFAT               ; 02B5  219507
        BIT 0,(HL)                  ; 02B8  CB46
        JR NZ,GN_LAST               ; 02BA  2005
        CALL READFAT                ; 02BC  CD9809      hibatűrő olvasás
        JR GN_CHK                   ; 02BF  1803
GN_LAST:
        CALL READSEC                ; 02C1  CDE609
GN_CHK:
        JP NZ,EXIT                  ; 02C4  C26C01
        INC DE                      ; 02C7  13          egy szektorban 400h félbájt van
        LD BC,0400h                 ; 02C8  010004
GN_HAVE:
        XOR A                       ; 02CB  AF
        RRD                         ; 02CC  ED67
        BIT 0,C                     ; 02CE  CB41
        JR Z,GN_RET                 ; 02D0  2801
        INC HL                      ; 02D2  23
GN_RET:
        DEC BC                      ; 02D3  0B
        EXX                         ; 02D4  D9
        RET                         ; 02D5  C9

;---------------------------------------------------------------------------
; VISSZAHOZHATÓ ALAPEGYSÉGEK MEGJELÖLÉSE
;---------------------------------------------------------------------------
MARK:
        LD HL,(FAT1TAB)             ; 02D6  2A9D07
        LD DE,(FATLAST)             ; 02D9  ED5B9F07
        LD BC,(MAXCL)               ; 02DD  ED4BB108
MK_1:
        PUSH BC                     ; 02E1  C5
        LD C,(HL)                   ; 02E2  4E
        INC HL                      ; 02E3  23
        LD B,(HL)                   ; 02E4  46
        INC HL                      ; 02E5  23
        EX DE,HL                    ; 02E6  EB
        LD A,B                      ; 02E7  78
        OR C                        ; 02E8  B1
        JR Z,MK_FREE                ; 02E9  2805
        LD (HL),C                   ; 02EB  71          foglalt: az első FAT értéke az érvényes
        INC HL                      ; 02EC  23
        LD (HL),B                   ; 02ED  70
        JR MK_NEXT                  ; 02EE  1807
MK_FREE:
        LD A,(HL)                   ; 02F0  7E          szabad: őrzi még az utolsó FAT?
        INC HL                      ; 02F1  23
        OR (HL)                     ; 02F2  B6
        JR Z,MK_NEXT                ; 02F3  2802
        SET 4,(HL)                  ; 02F5  CBE6        visszahozható
MK_NEXT:
        INC HL                      ; 02F7  23
        EX DE,HL                    ; 02F8  EB
        POP BC                      ; 02F9  C1
        DEC BC                      ; 02FA  0B
        LD A,B                      ; 02FB  78
        OR C                        ; 02FC  B1
        JR NZ,MK_1                  ; 02FD  20E2
        LD DE,(MAXCL)               ; 02FF  ED5BB108
MK_LIVE:
        DEC DE                      ; 0303  1B          2. menet: mire mutatnak az élő láncok
        CALL NEXTCL                 ; 0304  CD110E
        JR NZ,MK_DEAD               ; 0307  2011
        BIT 4,A                     ; 0309  CB67
        JR NZ,MK_LIVE               ; 030B  20F6
        PUSH DE                     ; 030D  D5
        EX DE,HL                    ; 030E  EB
        CALL CLADDR                 ; 030F  CD2E0E
        POP DE                      ; 0312  D1
        JR NZ,MK_LIVE               ; 0313  20EE
        INC HL                      ; 0315  23
        SET 6,(HL)                  ; 0316  CBF6        élő lánc eleme mutat rá
        JR MK_LIVE                  ; 0318  18E9
MK_DEAD:
        LD DE,(MAXCL)               ; 031A  ED5BB108    3. menet: a törölt láncok ellenőrzése
MK_D1:
        DEC DE                      ; 031E  1B
        CALL NEXTCL                 ; 031F  CD110E
        JR NZ,MK_RET                ; 0322  202B
        BIT 4,A                     ; 0324  CB67
        JR Z,MK_D1                  ; 0326  28F6
        BIT 7,H                     ; 0328  CB7C        lánc vége: rendben
        JR NZ,MK_D1                 ; 032A  20F2
        PUSH DE                     ; 032C  D5
        EX DE,HL                    ; 032D  EB
        CALL CLADDR                 ; 032E  CD2E0E
        POP DE                      ; 0331  D1
        JR NZ,MK_BAD                ; 0332  200F
        INC HL                      ; 0334  23
        BIT 4,(HL)                  ; 0335  CB66
        JR Z,MK_BAD                 ; 0337  280A
        BIT 6,(HL)                  ; 0339  CB76        élő fájl már felhasználta a folytatást
        JR NZ,MK_BAD                ; 033B  2006
        BIT 5,(HL)                  ; 033D  CB6E        van előzménye; ha már volt, a lánc elágazik: hibás
        SET 5,(HL)                  ; 033F  CBEE
        JR Z,MK_D1                  ; 0341  28DB
MK_BAD:
        CALL CLADDR                 ; 0343  CD2E0E      a hibás elemet kivesszük a visszahozhatók közül
        LD (HL),0                   ; 0346  3600
        INC HL                      ; 0348  23
        LD A,(HL)                   ; 0349  7E
        AND 0F0h                    ; 034A  E6F0
        LD (HL),A                   ; 034C  77
        JR MK_D1                    ; 034D  18CF
MK_RET:
        JP NOP_RET                  ; 034F  C3480E

;---------------------------------------------------------------------------
; TÖRÖLT BEJEGYZÉSEK KERESÉSE a kiválasztott könyvtárban
;---------------------------------------------------------------------------
SCANDEL:
        LD HL,(RECS)                ; 0352  2AA107
        LD (HL),0                   ; 0355  3600
        LD HL,(DIRCLUS)             ; 0357  2AD008
        LD (DIRPOS),HL              ; 035A  222409
        CALL DIRFIRST               ; 035D  CD780D
        JR SD_2                     ; 0360  1803
SD_1:
        CALL DIRNEXT                ; 0362  CD940D
SD_2:
        JR NZ,SD_END                ; 0365  2009
        LD A,(HL)                   ; 0367  7E
        OR A                        ; 0368  B7
        JR Z,SD_MEM                 ; 0369  2810
        CALL TESTDEL                ; 036B  CD9603
        JR SD_1                     ; 036E  18F2
SD_END:
        DEC A                       ; 0370  3D
        JR Z,SD_MEM                 ; 0371  2808
        LD A,5                      ; 0373  3E05        5. üzenet: "directory is corrupt"
        CALL PRTMSG                 ; 0375  CDE40C
        CALL CRLF                   ; 0378  CDF00C
SD_MEM:
        LD A,(MEMSHORT)             ; 037B  3A9707
        OR A                        ; 037E  B7
        JR Z,SD_CHK                 ; 037F  2808
        LD A,6                      ; 0381  3E06        6. üzenet: "Memory shortage, search abbreviated"
        CALL PRTMSG                 ; 0383  CDE40C
        CALL CRLF                   ; 0386  CDF00C
SD_CHK:
        LD HL,(RECS)                ; 0389  2AA107      egyetlen találat sincs: .NOFIL
        LD A,(HL)                   ; 038C  7E
        OR A                        ; 038D  B7
        LD A,0A1h                   ; 038E  3EA1
        JP Z,EXIT                   ; 0390  CA6C01
        JP NOP_RET                  ; 0393  C3480E

;---------------------------------------------------------------------------
; EGY BEJEGYZÉS VIZSGÁLATA, HL = bejegyzés
;---------------------------------------------------------------------------
TESTDEL:
        LD A,(HL)                   ; 0396  7E          csak az E5h kezdetű (törölt) érdekes
        CP 0E5h                     ; 0397  FEE5
        RET NZ                      ; 0399  C0
        LD DE,ENTRY                 ; 039A  112E09
        LD BC,0020h                 ; 039D  012000
        LDIR                        ; 03A0  EDB0
        LD A,(ENTATTR)              ; 03A2  3A3909      kötetnevet nem állít vissza
        BIT 3,A                     ; 03A5  CB5F
        RET NZ                      ; 03A7  C0
        LD A,(ENTFIRST)             ; 03A8  3A3A09      a név eredeti első betűje a 0Ch bájtból
        LD (ENTRY),A                ; 03AB  322E09
        XOR A                       ; 03AE  AF
        LD (ENTFIRST),A             ; 03AF  323A09
        LD HL,ENTRY                 ; 03B2  212E09
        LD B,0Bh                    ; 03B5  060B
TD_UP:
        LD A,(HL)                   ; 03B7  7E
        CALL UPCASE                 ; 03B8  CD470F
        LD (HL),A                   ; 03BB  77
        INC HL                      ; 03BC  23
        DJNZ TD_UP                  ; 03BD  10F8
        LD DE,ENTRY                 ; 03BF  112E09      illik-e a megadott névmintára
        LD HL,PATTERN               ; 03C2  21C108
        CALL MATCH                  ; 03C5  CD330D
        RET NZ                      ; 03C8  C0
        LD DE,(ENTCLUS)             ; 03C9  ED5B4809    a fájl első alapegysége (0 vagy érvénytelen: nem visszahozható)
        CALL NEXTCL                 ; 03CD  CD110E
        RET NZ                      ; 03D0  C0
        BIT 4,A                     ; 03D1  CB67        visszahozható és valóban lánc eleje?
        RET Z                       ; 03D3  C8
        BIT 5,A                     ; 03D4  CB6F
        RET NZ                      ; 03D6  C0
        BIT 6,A                     ; 03D7  CB77
        RET NZ                      ; 03D9  C0
        LD HL,(RECS)                ; 03DA  2AA107
        LD BC,002Bh                 ; 03DD  012B00
TD_FREE:
        LD A,(HL)                   ; 03E0  7E          az első szabad rekord keresése
        ADD HL,BC                   ; 03E1  09
        OR A                        ; 03E2  B7
        JR NZ,TD_FREE               ; 03E3  20FB
        LD DE,(0006h)               ; 03E5  ED5B0600
        SBC HL,DE                   ; 03E9  ED52
        JR C,TD_STORE               ; 03EB  3806
        LD A,0FFh                   ; 03ED  3EFF        elfogyott a memória
        LD (MEMSHORT),A             ; 03EF  329707
        RET                         ; 03F2  C9
TD_STORE:
        ADD HL,DE                   ; 03F3  19          hátulról előre másol: könyvtári hely, bejegyzés, jelző
        LD (HL),0                   ; 03F4  3600
        DEC HL                      ; 03F6  2B
        EX DE,HL                    ; 03F7  EB
        LD HL,DP_REST               ; 03F8  212D09
        LD BC,0Ah                   ; 03FB  010A00
        LDDR                        ; 03FE  EDB8
        LD HL,094Dh                 ; 0400  214D09
        LD BC,0020h                 ; 0403  012000
        LDDR                        ; 0406  EDB8
        LD A,80h                    ; 0408  3E80
        LD (DE),A                   ; 040A  12
        JP NOP_RET                  ; 040B  C3480E

;---------------------------------------------------------------------------
; ÉLŐ BEJEGYZÉSEK KERESÉSE névütközés miatt
;---------------------------------------------------------------------------
SCANLIVE:
        LD HL,(DIRCLUS)             ; 040E  2AD008
        LD (DIRPOS),HL              ; 0411  222409
        CALL DIRFIRST               ; 0414  CD780D
        JR SL_2                     ; 0417  1803
SL_1:
        CALL DIRNEXT                ; 0419  CD940D
SL_2:
        JR NZ,SL_RET                ; 041C  2009
        LD A,(HL)                   ; 041E  7E
        OR A                        ; 041F  B7
        JR Z,SL_RET                 ; 0420  2805
        CALL TESTLIVE               ; 0422  CD2A04
        JR SL_1                     ; 0425  18F2
SL_RET:
        JP NOP_RET                  ; 0427  C3480E
TESTLIVE:
        LD A,(HL)                   ; 042A  7E
        CP 0E5h                     ; 042B  FEE5
        RET Z                       ; 042D  C8
        LD DE,ENTRY                 ; 042E  112E09
        LD BC,0020h                 ; 0431  012000
        LDIR                        ; 0434  EDB0
        LD A,(ENTATTR)              ; 0436  3A3909
        BIT 3,A                     ; 0439  CB5F
        RET NZ                      ; 043B  C0
        LD HL,(RECS)                ; 043C  2AA107
TL_1:
        LD A,(HL)                   ; 043F  7E
        OR A                        ; 0440  B7
        RET Z                       ; 0441  C8
        PUSH HL                     ; 0442  E5
        INC HL                      ; 0443  23
        LD DE,ENTRY                 ; 0444  112E09
        CALL MATCH                  ; 0447  CD330D
        POP HL                      ; 044A  E1
        JR NZ,TL_NEXT               ; 044B  2005
        CALL NOP_RET                ; 044D  CD480E      ilyen nevű bejegyzés már van: át kell majd nevezni
        SET 6,(HL)                  ; 0450  CBF6
TL_NEXT:
        LD BC,002Bh                 ; 0452  012B00
        ADD HL,BC                   ; 0455  09
        JR TL_1                     ; 0456  18E7

;---------------------------------------------------------------------------
; JELÖLTEK KIÉRTÉKELÉSE
; Ha több törölt bejegyzés ugyanarra a láncra mutat, csak egy marad: a formailag helyes, méretben egyező, névütközés nélküli, illetve a legfrissebb.
;---------------------------------------------------------------------------
SELECT:
        LD HL,(RECS)                ; 0458  2AA107
SE_NEXT:
        LD A,(HL)                   ; 045B  7E
        OR A                        ; 045C  B7
        JP Z,NOP_RET                ; 045D  CA480E
        BIT 0,(HL)                  ; 0460  CB46
        JP NZ,SE_ADV                ; 0462  C20C05
        PUSH HL                     ; 0465  E5
        LD DE,001Bh                 ; 0466  111B00
        ADD HL,DE                   ; 0469  19
        LD E,(HL)                   ; 046A  5E
        INC HL                      ; 046B  23
        LD D,(HL)                   ; 046C  56
        LD (CLUSTER),DE             ; 046D  ED539807    az első alapegység
        LD BC,0FFFFh                ; 0471  01FFFF
SE_LEN:
        INC BC                      ; 0474  03          a lánc hossza
        CALL NEXTCL                 ; 0475  CD110E
        EX DE,HL                    ; 0478  EB
        JR Z,SE_LEN                 ; 0479  28F9
        LD (CHAINLEN),BC            ; 047B  ED439A07
        POP HL                      ; 047F  E1
        XOR A                       ; 0480  AF
        LD (DIRSTAT),A              ; 0481  329C07
        CALL CHECKREC               ; 0484  CD1305
        PUSH HL                     ; 0487  E5
        CALL NOP_RET                ; 0488  CD480E
        LD D,H                      ; 048B  54
        LD E,L                      ; 048C  5D
SE_CMP:
        LD BC,002Bh                 ; 048D  012B00      másik rekord ugyanezzel a kezdettel?
        ADD HL,BC                   ; 0490  09
        LD A,(HL)                   ; 0491  7E
        OR A                        ; 0492  B7
        JR Z,SE_POP                 ; 0493  2876
        PUSH HL                     ; 0495  E5
        LD BC,001Bh                 ; 0496  011B00
        ADD HL,BC                   ; 0499  09
        LD C,(HL)                   ; 049A  4E
        INC HL                      ; 049B  23
        LD B,(HL)                   ; 049C  46
        LD HL,(CLUSTER)             ; 049D  2A9807
        SBC HL,BC                   ; 04A0  ED42
        POP HL                      ; 04A2  E1
        JR NZ,SE_CMP                ; 04A3  20E8
        PUSH DE                     ; 04A5  D5
        CALL CHECKREC               ; 04A6  CD1305
        POP DE                      ; 04A9  D1
        CALL NOP_RET                ; 04AA  CD480E
        LD A,(DIRSTAT)              ; 04AD  3A9C07
        LD B,A                      ; 04B0  47
        LD A,(DE)                   ; 04B1  1A
        BIT 3,A                     ; 04B2  CB5F
        JR Z,SE_NODIR               ; 04B4  280A
        BIT 3,(HL)                  ; 04B6  CB5E
        JR NZ,SE_NAME               ; 04B8  201C
        BIT 4,B                     ; 04BA  CB60
        JR Z,SE_DROPHL              ; 04BC  283C
        JR SE_DROPDE                ; 04BE  1841
SE_NODIR:
        BIT 3,(HL)                  ; 04C0  CB5E
        JR Z,SE_SIZE                ; 04C2  2806
        BIT 4,B                     ; 04C4  CB60
        JR Z,SE_DROPDE              ; 04C6  2839
        JR SE_DROPHL                ; 04C8  1830
SE_SIZE:
        LD A,(DE)                   ; 04CA  1A          egyező méretű előnyben
        XOR (HL)                    ; 04CB  AE
        BIT 5,A                     ; 04CC  CB6F
        JR Z,SE_NAME                ; 04CE  2806
        BIT 5,(HL)                  ; 04D0  CB6E
        JR NZ,SE_DROPHL             ; 04D2  2026
        JR SE_DROPDE                ; 04D4  182B
SE_NAME:
        LD A,(DE)                   ; 04D6  1A          ütközésmentes nevű előnyben
        XOR (HL)                    ; 04D7  AE
        BIT 6,A                     ; 04D8  CB77
        JR Z,SE_DATE                ; 04DA  2806
        BIT 6,(HL)                  ; 04DC  CB76
        JR NZ,SE_DROPHL             ; 04DE  201A
        JR SE_DROPDE                ; 04E0  181F
SE_DATE:
        PUSH HL                     ; 04E2  E5          dátum és idő: a későbbi marad
        PUSH DE                     ; 04E3  D5
        LD BC,001Ah                 ; 04E4  011A00
        ADD HL,BC                   ; 04E7  09
        EX DE,HL                    ; 04E8  EB
        ADD HL,BC                   ; 04E9  09
        EX DE,HL                    ; 04EA  EB
        LD B,4                      ; 04EB  0604
        XOR A                       ; 04ED  AF
SE_DT1:
        LD A,(DE)                   ; 04EE  1A
        CP (HL)                     ; 04EF  BE
        JR NZ,SE_DT2                ; 04F0  2004
        DEC HL                      ; 04F2  2B
        DEC DE                      ; 04F3  1B
        DJNZ SE_DT1                 ; 04F4  10F8
SE_DT2:
        POP DE                      ; 04F6  D1
        POP HL                      ; 04F7  E1
        JR C,SE_DROPDE              ; 04F8  3807
SE_DROPHL:
        CALL NOP_RET                ; 04FA  CD480E      a másikat ejtjük ki
        SET 1,(HL)                  ; 04FD  CBCE
        JR SE_CMP                   ; 04FF  188C
SE_DROPDE:
        EX DE,HL                    ; 0501  EB          az eddigit ejtjük ki
        SET 1,(HL)                  ; 0502  CBCE
        LD H,D                      ; 0504  62
        LD L,E                      ; 0505  6B
        CALL NOP_RET                ; 0506  CD480E
        JR SE_CMP                   ; 0509  1882
SE_POP:
        POP HL                      ; 050B  E1
SE_ADV:
        LD DE,002Bh                 ; 050C  112B00
        ADD HL,DE                   ; 050F  19
        JP SE_NEXT                  ; 0510  C35B04

;---------------------------------------------------------------------------
; EGY REKORD ELLENŐRZÉSE: alkönyvtárnál a tartalom, fájlnál a méret
;---------------------------------------------------------------------------
CHECKREC:
        SET 0,(HL)                  ; 0513  CBC6
        PUSH HL                     ; 0515  E5
        LD DE,0Ch                   ; 0516  110C00      alkönyvtár-attribútum
        ADD HL,DE                   ; 0519  19
        BIT 4,(HL)                  ; 051A  CB66
        JR Z,CK_FILE                ; 051C  2809
        LD (HL),10h                 ; 051E  3610
        CALL CHECKDIR               ; 0520  CD7A05
        POP HL                      ; 0523  E1
        OR (HL)                     ; 0524  B6
        LD (HL),A                   ; 0525  77
        RET                         ; 0526  C9
CK_FILE:
        LD (HL),20h                 ; 0527  3620        fájl: az attribútum csak "archiválási" lesz (20h)
        LD DE,0011h                 ; 0529  111100
        ADD HL,DE                   ; 052C  19
        PUSH HL                     ; 052D  E5
        LD E,(HL)                   ; 052E  5E
        INC HL                      ; 052F  23
        LD D,(HL)                   ; 0530  56
        INC HL                      ; 0531  23
        LD C,(HL)                   ; 0532  4E
        INC HL                      ; 0533  23
        LD B,(HL)                   ; 0534  46          a méretből számolt alapegységszám összevetése a lánccal
        LD A,D                      ; 0535  7A
        OR E                        ; 0536  B3
        DEC DE                      ; 0537  1B
        JR NZ,CK_SH                 ; 0538  2001
        DEC BC                      ; 053A  0B
CK_SH:
        LD A,(CLSHIFT)              ; 053B  3AA608
        ADD A,9                     ; 053E  C609
CK_SH1:
        SRL B                       ; 0540  CB38
        RR C                        ; 0542  CB19
        RR D                        ; 0544  CB1A
        RR E                        ; 0546  CB1B
        DEC A                       ; 0548  3D
        JR NZ,CK_SH1                ; 0549  20F5
        INC DE                      ; 054B  13
        LD A,D                      ; 054C  7A
        OR E                        ; 054D  B3
        JR NZ,CK_CMP                ; 054E  2001
        INC BC                      ; 0550  03
CK_CMP:
        LD A,C                      ; 0551  79
        OR B                        ; 0552  B0
        JR NZ,CK_FIX                ; 0553  2007
        LD HL,(CHAINLEN)            ; 0555  2A9A07
        SBC HL,DE                   ; 0558  ED52
        JR Z,CK_OK                  ; 055A  281B
CK_FIX:
        LD A,(CLSHIFT)              ; 055C  3AA608      eltér: a méret = lánchossz x alapegységméret
        INC A                       ; 055F  3C
        LD B,A                      ; 0560  47
        LD HL,(CHAINLEN)            ; 0561  2A9A07
        XOR A                       ; 0564  AF
CK_MUL:
        ADD HL,HL                   ; 0565  29
        ADC A,A                     ; 0566  8F
        DJNZ CK_MUL                 ; 0567  10FC
        EX DE,HL                    ; 0569  EB
        POP HL                      ; 056A  E1
        LD (HL),0                   ; 056B  3600
        INC HL                      ; 056D  23
        LD (HL),E                   ; 056E  73
        INC HL                      ; 056F  23
        LD (HL),D                   ; 0570  72
        INC HL                      ; 0571  23
        LD (HL),A                   ; 0572  77
        POP HL                      ; 0573  E1
        SET 5,(HL)                  ; 0574  CBEE        a méret módosult
        RET                         ; 0576  C9
CK_OK:
        POP HL                      ; 0577  E1
        POP HL                      ; 0578  E1
        RET                         ; 0579  C9

;---------------------------------------------------------------------------
; ALKÖNYVTÁR ELLENŐRZÉSE
; Az első két bejegyzés legyen "." (önmagára) és ".." (a szülőre), a többi törölt.
; Ki: A = 08h jó, 18h hibás alkönyvtár (ezt a DIRSTAT is megőrzi).
;---------------------------------------------------------------------------
CHECKDIR:
        LD A,(DIRSTAT)              ; 057A  3A9C07
        OR A                        ; 057D  B7
        RET NZ                      ; 057E  C0
        LD HL,(CLUSTER)             ; 057F  2A9807
        LD (DIRPOS),HL              ; 0582  222409
        CALL DIRFIRST               ; 0585  CD780D
        JR NZ,CD_BAD                ; 0588  202A
        LD DE,DOTNAME               ; 058A  11C805
        LD BC,(CLUSTER)             ; 058D  ED4B9807
        CALL CMPDOT                 ; 0591  CDD305
        JR NZ,CD_BAD                ; 0594  201E
        CALL DIRNEXT                ; 0596  CD940D
        JR NZ,CD_BAD                ; 0599  2019
        LD DE,DOTDOT                ; 059B  11BD05
        LD BC,(DIRCLUS)             ; 059E  ED4BD008
        CALL CMPDOT                 ; 05A2  CDD305
        JR NZ,CD_BAD                ; 05A5  200D
CD_1:
        CALL DIRNEXT                ; 05A7  CD940D
        JR NZ,CD_GOOD               ; 05AA  200B
        LD A,(HL)                   ; 05AC  7E
        OR A                        ; 05AD  B7
        JR Z,CD_1                   ; 05AE  28F7
        CP 0E5h                     ; 05B0  FEE5
        JR Z,CD_1                   ; 05B2  28F3
CD_BAD:
        LD A,18h                    ; 05B4  3E18        a következő LD HL utasításba rejtve ott a "LD A,08h"
        LD HL,083Eh                 ; 05B6  213E08
        LD (DIRSTAT),A              ; 05B9  329C07
        RET                         ; 05BC  C9

; A ".." és a "." bejegyzés neve
DOTDOT:
        DB "..         "            ; 05BD
DOTNAME:
        DB ".          "            ; 05C8

;---------------------------------------------------------------------------
; Bejegyzés neve = DE, könyvtár, és az alapegysége BC?
;---------------------------------------------------------------------------
CMPDOT:
        PUSH BC                     ; 05D3  C5
        LD B,0Bh                    ; 05D4  060B
CP_1:
        LD A,(DE)                   ; 05D6  1A
        CP (HL)                     ; 05D7  BE
        JR NZ,CP_2                  ; 05D8  2009
        INC HL                      ; 05DA  23
        INC DE                      ; 05DB  13
        DJNZ CP_1                   ; 05DC  10F8
        LD A,(HL)                   ; 05DE  7E
        AND 10h                     ; 05DF  E610
        CP 10h                      ; 05E1  FE10
CP_2:
        POP BC                      ; 05E3  C1
        RET NZ                      ; 05E4  C0
        BIT 7,B                     ; 05E5  CB78
        JR Z,CP_3                   ; 05E7  2803
        LD BC,0                     ; 05E9  010000
CP_3:
        LD DE,0Fh                   ; 05EC  110F00
        ADD HL,DE                   ; 05EF  19
        LD E,(HL)                   ; 05F0  5E
        INC HL                      ; 05F1  23
        LD D,(HL)                   ; 05F2  56
        EX DE,HL                    ; 05F3  EB
        SBC HL,BC                   ; 05F4  ED42
        RET                         ; 05F6  C9

;---------------------------------------------------------------------------
; VISSZAÁLLÍTÁS: név kiírása, bejegyzés és FAT-lánc visszaírása
;---------------------------------------------------------------------------
RESTORE:
        LD HL,(RECS)                ; 05F7  2AA107
RS_1:
        LD A,(HL)                   ; 05FA  7E
        OR A                        ; 05FB  B7
        JP Z,RS_END                 ; 05FC  CAAD06
        BIT 1,(HL)                  ; 05FF  CB4E
        JP NZ,RS_NEXT               ; 0601  C2A606
        PUSH HL                     ; 0604  E5
        CALL PRTNAME                ; 0605  CD0407
        POP HL                      ; 0608  E1
        BIT 4,(HL)                  ; 0609  CB66
        JR Z,RS_NAME                ; 060B  280F
        SET 1,(HL)                  ; 060D  CBCE        9. üzenet: "invalid sub-directory"
        PUSH HL                     ; 060F  E5
        LD A,9                      ; 0610  3E09
        CALL PRTMSG                 ; 0612  CDE40C
        CALL CRLF                   ; 0615  CDF00C
        POP HL                      ; 0618  E1
        JP RS_NEXT                  ; 0619  C3A606
RS_NAME:
        BIT 6,(HL)                  ; 061C  CB76
        EX DE,HL                    ; 061E  EB
        JR NZ,RS_REN                ; 061F  201C
        LD HL,(RECS)                ; 0621  2AA107      az ebben a futásban visszaállítottakkal is ütközhet
RS_DUP:
        BIT 1,(HL)                  ; 0624  CB4E
        JR NZ,RS_DUPN               ; 0626  200F
        BIT 2,(HL)                  ; 0628  CB56
        JR Z,RS_DO                  ; 062A  2816
        PUSH HL                     ; 062C  E5
        PUSH DE                     ; 062D  D5
        INC HL                      ; 062E  23
        INC DE                      ; 062F  13
        CALL MATCH                  ; 0630  CD330D
        POP DE                      ; 0633  D1
        POP HL                      ; 0634  E1
        JR Z,RS_REN                 ; 0635  2806
RS_DUPN:
        LD BC,002Bh                 ; 0637  012B00
        ADD HL,BC                   ; 063A  09
        JR RS_DUP                   ; 063B  18E7
RS_REN:
        PUSH DE                     ; 063D  D5
        CALL RENAME                 ; 063E  CDB306
        POP DE                      ; 0641  D1
RS_DO:
        EX DE,HL                    ; 0642  EB
        SET 2,(HL)                  ; 0643  CBD6
        PUSH HL                     ; 0645  E5
        BIT 5,(HL)                  ; 0646  CB6E
        LD A,7                      ; 0648  3E07
        CALL NZ,PRTMSG              ; 064A  C4E40C      7. üzenet: "file size adjusted"
        POP HL                      ; 064D  E1
        PUSH HL                     ; 064E  E5
        BIT 3,(HL)                  ; 064F  CB5E
        LD A,0Ah                    ; 0651  3E0A
        CALL NZ,PRTMSG              ; 0653  C4E40C      0Ah üzenet: "(sub-directory)"
        CALL CRLF                   ; 0656  CDF00C
        POP HL                      ; 0659  E1
        PUSH HL                     ; 065A  E5
        LD BC,0021h                 ; 065B  012100
        ADD HL,BC                   ; 065E  09          a bejegyzés helyének visszatöltése
        LD DE,DIRPOS                ; 065F  112409
        LD BC,0Ah                   ; 0662  010A00
        LDIR                        ; 0665  EDB0
        CALL DIRREREAD              ; 0667  CD900D      a könyvtárszektor beolvasása
        EX DE,HL                    ; 066A  EB
        POP HL                      ; 066B  E1
        PUSH HL                     ; 066C  E5
        INC HL                      ; 066D  23
        LD BC,0020h                 ; 066E  012000
        LDIR                        ; 0671  EDB0
        CALL SETDIRTY               ; 0673  CD110A      megváltozott a puffer
        POP HL                      ; 0676  E1
        PUSH HL                     ; 0677  E5
        LD BC,001Bh                 ; 0678  011B00
        ADD HL,BC                   ; 067B  09
        LD E,(HL)                   ; 067C  5E          a lánc átmásolása a FAT1 táblába
        INC HL                      ; 067D  23
        LD D,(HL)                   ; 067E  56
        LD HL,(FAT1TAB)             ; 067F  2A9D07
        LD BC,(FATLAST)             ; 0682  ED4B9F07
        SBC HL,BC                   ; 0686  ED42
        LD B,H                      ; 0688  44
        LD C,L                      ; 0689  4D
RS_CHAIN:
        CALL CLADDR                 ; 068A  CD2E0E
        LD E,(HL)                   ; 068D  5E
        INC HL                      ; 068E  23
        LD A,(HL)                   ; 068F  7E
        AND 0Fh                     ; 0690  E60F
        LD D,A                      ; 0692  57
        OR E                        ; 0693  B3
        JR NZ,RS_PUT                ; 0694  2003
        LD DE,0FFFh                 ; 0696  11FF0F      láncvég
RS_PUT:
        ADD HL,BC                   ; 0699  09
        LD (HL),D                   ; 069A  72
        DEC HL                      ; 069B  2B
        LD (HL),E                   ; 069C  73
        LD HL,0FF7h                 ; 069D  21F70F
        OR A                        ; 06A0  B7
        SBC HL,DE                   ; 06A1  ED52
        JR NC,RS_CHAIN              ; 06A3  30E5
        POP HL                      ; 06A5  E1
RS_NEXT:
        LD BC,002Bh                 ; 06A6  012B00
        ADD HL,BC                   ; 06A9  09
        JP RS_1                     ; 06AA  C3FA05
RS_END:
        CALL FLUSH                  ; 06AD  CD1A0A
        JP NOP_RET                  ; 06B0  C3480E

;---------------------------------------------------------------------------
; ÁTNEVEZÉS FILE0001.UDL, FILE0002.UDL ... névre
; Az első olyan név, amely a könyvtárban még nincs meg.
;---------------------------------------------------------------------------
RENAME:
        PUSH DE                     ; 06B3  D5
RN_NEW:
        LD HL,0700h                 ; 06B4  210007
RN_INC:
        INC (HL)                    ; 06B7  34          a sorszám növelése átvitellel
        LD A,(HL)                   ; 06B8  7E
        CP 3Ah                      ; 06B9  FE3A
        JR NZ,RN_SCAN               ; 06BB  2005
        LD (HL),30h                 ; 06BD  3630
        DEC HL                      ; 06BF  2B
        JR RN_INC                   ; 06C0  18F5
RN_SCAN:
        LD HL,(DIRCLUS)             ; 06C2  2AD008
        LD (DIRPOS),HL              ; 06C5  222409
        CALL DIRFIRST               ; 06C8  CD780D
        JR RN_S2                    ; 06CB  1803
RN_S1:
        CALL DIRNEXT                ; 06CD  CD940D
RN_S2:
        JR NZ,RN_FREE               ; 06D0  2013
        LD A,(HL)                   ; 06D2  7E
        OR A                        ; 06D3  B7
        JR Z,RN_FREE                ; 06D4  280F
        CP 0E5h                     ; 06D6  FEE5
        JR Z,RN_S1                  ; 06D8  28F3
        EX DE,HL                    ; 06DA  EB
        LD HL,NEWNAME               ; 06DB  21F906
        CALL MATCH                  ; 06DE  CD330D
        JR NZ,RN_S1                 ; 06E1  20EA
        JR RN_NEW                   ; 06E3  18CF
RN_FREE:
        POP DE                      ; 06E5  D1
        PUSH DE                     ; 06E6  D5
        INC DE                      ; 06E7  13
        LD HL,NEWNAME               ; 06E8  21F906
        LD BC,0Bh                   ; 06EB  010B00
        LDIR                        ; 06EE  EDB0
        LD A,8                      ; 06F0  3E08        8. üzenet: "renamed as"
        CALL PRTMSG                 ; 06F2  CDE40C
        POP HL                      ; 06F5  E1
        JP PRTNAME                  ; 06F6  C30407
NEWNAME:
        DB "FILE0000UDL"            ; 06F9

;---------------------------------------------------------------------------
; Fájlnév kiírása 13 karakterre kiegészítve (HL = rekord)
;---------------------------------------------------------------------------
PRTNAME:
        LD C,0Dh                    ; 0704  0E0D
        INC HL                      ; 0706  23
        LD A,(HL)                   ; 0707  7E
        CP 5                        ; 0708  FE05        05h a lemezen E5h karaktert jelent
        JR NZ,PN_0                  ; 070A  2002
        LD A,0E5h                   ; 070C  3EE5
PN_0:
        LD B,8                      ; 070E  0608
PN_1:
        INC HL                      ; 0710  23
        CP 20h                      ; 0711  FE20
        JR Z,PN_2                   ; 0713  2804
        CALL PUTC                   ; 0715  CDF70C
        DEC C                       ; 0718  0D
PN_2:
        LD A,(HL)                   ; 0719  7E
        DJNZ PN_1                   ; 071A  10F4
        CP 20h                      ; 071C  FE20
        JR Z,PN_PAD                 ; 071E  2815
        LD A,2Eh                    ; 0720  3E2E
        CALL PUTC                   ; 0722  CDF70C
        DEC C                       ; 0725  0D
        LD A,(HL)                   ; 0726  7E
        LD B,3                      ; 0727  0603
PN_3:
        INC HL                      ; 0729  23
        CP 20h                      ; 072A  FE20
        JR Z,PN_4                   ; 072C  2804
        CALL PUTC                   ; 072E  CDF70C
        DEC C                       ; 0731  0D
PN_4:
        LD A,(HL)                   ; 0732  7E
        DJNZ PN_3                   ; 0733  10F4
PN_PAD:
        LD B,C                      ; 0735  41
        JR PN_DJ                    ; 0736  1805
PN_SP:
        LD A,20h                    ; 0738  3E20
        CALL PUTC                   ; 073A  CDF70C
PN_DJ:
        DJNZ PN_SP                  ; 073D  10F9
        RET                         ; 073F  C9

;---------------------------------------------------------------------------
; A FAT1 TÁBLA VISSZACSOMAGOLÁSA 12 bitre, kiírás minden FAT-példányba
; A bootszektor "piszkos lemez" jelzőjéhez a program nem nyúl.
;---------------------------------------------------------------------------
WRITEFAT:
        LD DE,(FATSTART)            ; 0740  ED5BA708
        LD BC,0                     ; 0744  010000
        EXX                         ; 0747  D9
        LD HL,(FAT1TAB)             ; 0748  2A9D07
        LD BC,(MAXCL)               ; 074B  ED4BB108
WF_1:
        LD A,(HL)                   ; 074F  7E
        CALL PUTNIB                 ; 0750  CD7907
        LD A,(HL)                   ; 0753  7E
        RLCA                        ; 0754  07
        RLCA                        ; 0755  07
        RLCA                        ; 0756  07
        RLCA                        ; 0757  07
        CALL PUTNIB                 ; 0758  CD7907
        INC HL                      ; 075B  23
        LD A,(HL)                   ; 075C  7E
        CALL PUTNIB                 ; 075D  CD7907
        INC HL                      ; 0760  23
        DEC BC                      ; 0761  0B
        LD A,B                      ; 0762  78
        OR C                        ; 0763  B1
        JR NZ,WF_1                  ; 0764  20E9
WF_PAD:
        EXX                         ; 0766  D9          az utolsó szektor kitöltése
        LD A,B                      ; 0767  78
        OR C                        ; 0768  B1
        JR Z,WF_END                 ; 0769  2808
        EXX                         ; 076B  D9
        LD A,0Fh                    ; 076C  3E0F
        CALL PUTNIB                 ; 076E  CD7907
        JR WF_PAD                   ; 0771  18F3
WF_END:
        CALL FLUSH                  ; 0773  CD1A0A
        JP NOP_RET                  ; 0776  C3480E

;---------------------------------------------------------------------------
; Következő 4 bit a FAT-ba
;---------------------------------------------------------------------------
PUTNIB:
        PUSH AF                     ; 0779  F5
        EXX                         ; 077A  D9
        LD A,B                      ; 077B  78
        OR C                        ; 077C  B1
        JR NZ,PNB_1                 ; 077D  200A
        CALL GETFATBUF              ; 077F  CD7909
        CALL SETDIRTY               ; 0782  CD110A
        INC DE                      ; 0785  13
        LD BC,0400h                 ; 0786  010004
PNB_1:
        POP AF                      ; 0789  F1
        RRD                         ; 078A  ED67
        BIT 0,C                     ; 078C  CB41
        JR Z,PNB_2                  ; 078E  2801
        INC HL                      ; 0790  23
PNB_2:
        DEC BC                      ; 0791  0B
        EXX                         ; 0792  D9
        RET                         ; 0793  C9

; MUNKATERÜLET
FISHFLAG:
        DB 00h                      ; 0794              FISH-hívás folyik
LASTFAT:
        DB 00h                      ; 0795              bit 0: az utolsó FAT-példányt olvassuk
ERRMODE:
        DB 00h                      ; 0796              a hibakezelő módja: bit 0 = csendes, 1 = hiba volt, 2 = most kérdezzen
MEMSHORT:
        DB 00h                      ; 0797
CLUSTER:
        DB 00h                      ; 0798              a vizsgált lánc kezdete
        DB 00h                      ; 0799
CHAINLEN:
        DB 00h                      ; 079A              a lánc hossza
        DB 00h                      ; 079B
DIRSTAT:
        DB 00h                      ; 079C
FAT1TAB:
        DB 00h                      ; 079D              az első FAT kibontott táblája
        DB 00h                      ; 079E
FATLAST:
        DB 00h                      ; 079F              az utolsó FAT munkatáblája
        DB 00h                      ; 07A0
RECS:
        DS 258,0                    ; 07A1              a találati rekordok kezdete

; FISH egységleíró másolata (a verem is innen indul lefelé)
UNITDESC:
        DB 00h                      ; 08A3
        DB 00h                      ; 08A4
CLMASK:
        DB 00h                      ; 08A5              szektorok száma alapegységenként - 1
CLSHIFT:
        DB 00h                      ; 08A6              ennek 2-es alapú logaritmusa
FATSTART:
        DB 00h                      ; 08A7
        DB 00h                      ; 08A8
NFATS:
        DB 00h                      ; 08A9
ROOTREST:
        DB 00h                      ; 08AA
ROOTSECS:
        DB 00h                      ; 08AB
FATSECS:
        DB 00h                      ; 08AC
ROOTSTART:
        DB 00h                      ; 08AD
        DB 00h                      ; 08AE
DATASTART:
        DB 00h                      ; 08AF
        DB 00h                      ; 08B0
MAXCL:
        DB 00h                      ; 08B1              alapegységek száma + 2
        DB 00h                      ; 08B2
DIRTY:
        DB 00h                      ; 08B3              "piszkos lemez" jelző
VOLID:
        DS 5,0                      ; 08B4              kötetazonosító

; Keresési FCB; utána a talált könyvtár FCB-je
SRCHFCB:
        DS 7,0                      ; 08B9
DRIVE:
        DB 00h                      ; 08C0
PATTERN:
        DS 15,0                     ; 08C1
DIRCLUS:
        DS 36,0                     ; 08D0              a vizsgált könyvtár kezdő alapegysége (FFFFh = főkönyvtár)
FOUNDFCB:
        DS 19,0                     ; 08F4
FOUNDATTR:
        DS 29,0                     ; 0907

; A könyvtárbejárás aktuális helye (10 bájt)
DIRPOS:
        DB 00h                      ; 0924
        DB 00h                      ; 0925
DP_NEXT:
        DB 00h                      ; 0926              a következő alapegység
        DB 00h                      ; 0927
DP_SECT:
        DB 00h                      ; 0928              szektor
        DB 00h                      ; 0929
DP_LEFT:
        DB 00h                      ; 092A              hátralévő szektorok
DP_ENT:
        DB 00h                      ; 092B              hátralévő bejegyzések
DP_TOTAL:
        DB 00h                      ; 092C
DP_REST:
        DB 00h                      ; 092D

; A vizsgált könyvtárbejegyzés másolata
ENTRY:
        DS 11,0                     ; 092E
ENTATTR:
        DB 00h                      ; 0939
ENTFIRST:
        DS 14,0                     ; 093A              a törléskor eltett első betű
ENTCLUS:
        DS 6,0                      ; 0948

;---------------------------------------------------------------------------
; FISH-HÍVÁS, A = funkció. A funkciószám és a hibakód az utasításokba íródik be.
; .ABORT és .STOP hibánál kilép.
;---------------------------------------------------------------------------
DOFISH:
        PUSH IY                     ; 094E  FDE5
        PUSH IX                     ; 0950  DDE5
        LD (V095B),A                ; 0952  325B09
        LD A,80h                    ; 0955  3E80
        CALL SETFLAG                ; 0957  CD040D
FISHOP:
        LD A,0                      ; 095A  3E00        a funkciószám helye a 095Bh címen
        CALL FISH                   ; 095C  CD0800
        LD (V096C),A                ; 095F  326C09
        POP IX                      ; 0962  DDE1
        POP IY                      ; 0964  FDE1
        LD A,80h                    ; 0966  3E80
        CALL CLRFLAG                ; 0968  CD0C0D
FISHRES:
        LD A,0                      ; 096B  3E00        a hibakód helye a 096Ch címen
        CP 0ADh                     ; 096D  FEAD
        JP Z,EXIT                   ; 096F  CA6C01
        CP 0F5h                     ; 0972  FEF5
        JP Z,EXIT                   ; 0974  CA6C01
        OR A                        ; 0977  B7
        RET                         ; 0978  C9

;---------------------------------------------------------------------------
; Puffer a FAT írásához; minden példányba ki kell írni
;---------------------------------------------------------------------------
GETFATBUF:
        CALL NEWBUF                 ; 0979  CD8509
        LD A,(BUFFLAG)              ; 097C  3A960A
        SET 1,A                     ; 097F  CBCF
        LD (BUFFLAG),A              ; 0981  32960A
        RET                         ; 0984  C9
NEWBUF:
        LD HL,(BUFSECT)             ; 0985  2A940A
        XOR A                       ; 0988  AF
        SBC HL,DE                   ; 0989  ED52
        JR Z,NB_RET                 ; 098B  2807
        CALL FLUSH                  ; 098D  CD1A0A
        LD (BUFSECT),DE             ; 0990  ED53940A
NB_RET:
        LD HL,SECBUF                ; 0994  21970A
        RET                         ; 0997  C9

;---------------------------------------------------------------------------
; FAT-SZEKTOR OLVASÁSA; hiba esetén a következő példányból
;---------------------------------------------------------------------------
READFAT:
        PUSH DE                     ; 0998  D5
        LD C,0                      ; 0999  0E00
RFT_1:
        LD HL,ERRMODE               ; 099B  219607
        SET 0,(HL)                  ; 099E  CBC6
        RES 1,(HL)                  ; 09A0  CB8E
        PUSH BC                     ; 09A2  C5
        CALL READSEC                ; 09A3  CDE609
        POP BC                      ; 09A6  C1
        LD A,(ERRMODE)              ; 09A7  3A9607
        BIT 1,A                     ; 09AA  CB4F
        JR Z,RFT_OK                 ; 09AC  2832
        BIT 4,A                     ; 09AE  CB67
        SET 4,A                     ; 09B0  CBE7
        CALL Z,CRLF                 ; 09B2  CCF00C
        LD A,2                      ; 09B5  3E02        2. és 4. üzenet: "Error reading FAT n."
        CALL PRTMSG                 ; 09B7  CDE40C
        INC C                       ; 09BA  0C
        LD A,C                      ; 09BB  79
        CALL PRTBYTE                ; 09BC  CD970C
        LD A,4                      ; 09BF  3E04
        CALL PRTMSG                 ; 09C1  CDE40C
        CALL CRLF                   ; 09C4  CDF00C
        LD A,(NFATS)                ; 09C7  3AA908
        DEC A                       ; 09CA  3D
        CP C                        ; 09CB  B9
        JR Z,RFT_ALL                ; 09CC  280A
        LD A,(FATSECS)              ; 09CE  3AAC08
        LD L,A                      ; 09D1  6F
        LD H,0                      ; 09D2  2600
        ADD HL,DE                   ; 09D4  19
        EX DE,HL                    ; 09D5  EB
        JR RFT_1                    ; 09D6  18C3
RFT_ALL:
        POP DE                      ; 09D8  D1          egyik példány sem olvasható: a hibakezelő kérdezzen
        LD HL,ERRMODE               ; 09D9  219607
        SET 2,(HL)                  ; 09DC  CBD6
        JR READFAT                  ; 09DE  18B8
RFT_OK:
        POP DE                      ; 09E0  D1
        XOR A                       ; 09E1  AF
        LD (ERRMODE),A              ; 09E2  329607
        RET                         ; 09E5  C9

;---------------------------------------------------------------------------
; SZEKTOR OLVASÁSA (DE), ha még nincs a pufferben
;---------------------------------------------------------------------------
READSEC:
        LD HL,(BUFSECT)             ; 09E6  2A940A
        XOR A                       ; 09E9  AF
        SBC HL,DE                   ; 09EA  ED52
        JR Z,RS_RET                 ; 09EC  281F
        CALL FLUSH                  ; 09EE  CD1A0A
        PUSH IX                     ; 09F1  DDE5
        PUSH DE                     ; 09F3  D5
        LD (BUFSECT),DE             ; 09F4  ED53940A
        LD IX,SECBUF                ; 09F8  DD21970A
        LD A,(DRIVE)                ; 09FC  3AC008
        LD L,A                      ; 09FF  6F
        LD H,1                      ; 0A00  2601
        LD A,12h                    ; 0A02  3E12        FISH 12h: abszolút szektorolvasás
        CALL DOFISH                 ; 0A04  CD4E09
        JP NZ,EXIT                  ; 0A07  C26C01
        POP DE                      ; 0A0A  D1
        POP IX                      ; 0A0B  DDE1
RS_RET:
        LD HL,SECBUF                ; 0A0D  21970A
        RET                         ; 0A10  C9

;---------------------------------------------------------------------------
; A szektorpuffer megváltozott
;---------------------------------------------------------------------------
SETDIRTY:
        LD A,(BUFFLAG)              ; 0A11  3A960A
        SET 0,A                     ; 0A14  CBC7
        LD (BUFFLAG),A              ; 0A16  32960A
        RET                         ; 0A19  C9

;---------------------------------------------------------------------------
; A SZEKTORPUFFER KIÍRÁSA; FAT-szektornál minden példányba
;---------------------------------------------------------------------------
FLUSH:
        LD A,(BUFFLAG)              ; 0A1A  3A960A
        BIT 0,A                     ; 0A1D  CB47
        RET Z                       ; 0A1F  C8
        RES 0,A                     ; 0A20  CB87
        LD (BUFFLAG),A              ; 0A22  32960A
        PUSH IX                     ; 0A25  DDE5
        PUSH DE                     ; 0A27  D5
        LD B,0                      ; 0A28  0600
        BIT 1,A                     ; 0A2A  CB4F
        JR Z,FL_1                   ; 0A2C  2802
        SET 0,B                     ; 0A2E  CBC0
FL_1:
        LD C,0                      ; 0A30  0E00
        LD DE,(BUFSECT)             ; 0A32  ED5B940A
FL_2:
        LD A,B                      ; 0A36  78
        LD (ERRMODE),A              ; 0A37  329607
        LD IX,SECBUF                ; 0A3A  DD21970A
        LD A,(DRIVE)                ; 0A3E  3AC008
        LD L,A                      ; 0A41  6F
        LD H,1                      ; 0A42  2601
        LD A,13h                    ; 0A44  3E13        FISH 13h: abszolút szektorírás
        PUSH DE                     ; 0A46  D5
        PUSH BC                     ; 0A47  C5
        CALL DOFISH                 ; 0A48  CD4E09
        JP NZ,EXIT                  ; 0A4B  C26C01
        POP BC                      ; 0A4E  C1
        POP DE                      ; 0A4F  D1
        LD A,(ERRMODE)              ; 0A50  3A9607
        BIT 0,A                     ; 0A53  CB47
        JR Z,FL_RET                 ; 0A55  2835
        INC C                       ; 0A57  0C
        BIT 1,A                     ; 0A58  CB4F
        JR Z,FL_OK                  ; 0A5A  2817
        BIT 4,B                     ; 0A5C  CB60
        SET 4,B                     ; 0A5E  CBE0
        CALL Z,CRLF                 ; 0A60  CCF00C
        LD A,3                      ; 0A63  3E03        3. és 4. üzenet: "Error writing FAT n."
        CALL PRTMSG                 ; 0A65  CDE40C
        LD A,C                      ; 0A68  79
        CALL PRTBYTE                ; 0A69  CD970C
        LD A,4                      ; 0A6C  3E04
        CALL PRTMSG                 ; 0A6E  CDE40C
        JR FL_NEXT                  ; 0A71  1802
FL_OK:
        SET 3,B                     ; 0A73  CBD8
FL_NEXT:
        RES 2,B                     ; 0A75  CB90
        LD A,(FATSECS)              ; 0A77  3AAC08
        LD L,A                      ; 0A7A  6F
        LD H,0                      ; 0A7B  2600
        ADD HL,DE                   ; 0A7D  19
        EX DE,HL                    ; 0A7E  EB
        LD A,(NFATS)                ; 0A7F  3AA908
        DEC A                       ; 0A82  3D
        CP C                        ; 0A83  B9
        JR NZ,FL_2                  ; 0A84  20B0
        BIT 3,B                     ; 0A86  CB58
        SET 2,B                     ; 0A88  CBD0
        JR Z,FL_1                   ; 0A8A  28A4
FL_RET:
        POP DE                      ; 0A8C  D1
        POP IX                      ; 0A8D  DDE1
        XOR A                       ; 0A8F  AF
        LD (ERRMODE),A              ; 0A90  329607
        RET                         ; 0A93  C9
BUFSECT:
        DB 00h                      ; 0A94              a pufferben lévő szektor száma
        DB 00h                      ; 0A95
BUFFLAG:
        DB 00h                      ; 0A96              bit 0: megváltozott, bit 1: FAT-szektor

; Szektorpuffer, 512 bájt
SECBUF:
        DS 512,0                    ; 0A97

;---------------------------------------------------------------------------
; Az A szám kiírása tízes számrendszerben
;---------------------------------------------------------------------------
PRTBYTE:
        PUSH HL                     ; 0C97  E5
        LD L,A                      ; 0C98  6F
        LD H,0                      ; 0C99  2600
        XOR A                       ; 0C9B  AF
        CALL PRTNUM                 ; 0C9C  CDA10C
        POP HL                      ; 0C9F  E1
        RET                         ; 0CA0  C9

;---------------------------------------------------------------------------
; HL kiírása tízes számrendszerben; A = a vezető nullák helyett írt karakter (0 = semmi)
;---------------------------------------------------------------------------
PRTNUM:
        PUSH BC                     ; 0CA1  C5
        PUSH DE                     ; 0CA2  D5
        LD (LEADCH),A               ; 0CA3  32E30C
        LD DE,POWERS                ; 0CA6  11D90C
PD_1:
        LD A,(DE)                   ; 0CA9  1A
        LD C,A                      ; 0CAA  4F
        INC DE                      ; 0CAB  13
        LD A,(DE)                   ; 0CAC  1A
        LD B,A                      ; 0CAD  47
        INC DE                      ; 0CAE  13
        BIT 0,C                     ; 0CAF  CB41
        JR Z,PD_2                   ; 0CB1  2805
        LD A,30h                    ; 0CB3  3E30
        LD (LEADCH),A               ; 0CB5  32E30C
PD_2:
        PUSH DE                     ; 0CB8  D5
        XOR A                       ; 0CB9  AF
        LD D,A                      ; 0CBA  57
PD_3:
        SBC HL,BC                   ; 0CBB  ED42
        INC D                       ; 0CBD  14
        JR NC,PD_3                  ; 0CBE  30FB
        ADD HL,BC                   ; 0CC0  09
        DEC D                       ; 0CC1  15
        LD A,(LEADCH)               ; 0CC2  3AE30C
        JR Z,PD_4                   ; 0CC5  2806
        LD A,30h                    ; 0CC7  3E30
        LD (LEADCH),A               ; 0CC9  32E30C
        ADD A,D                     ; 0CCC  82
PD_4:
        OR A                        ; 0CCD  B7
        CALL NZ,PUTC                ; 0CCE  C4F70C
        POP DE                      ; 0CD1  D1
        BIT 0,C                     ; 0CD2  CB41
        JR Z,PD_1                   ; 0CD4  28D3
        POP DE                      ; 0CD6  D1
        POP BC                      ; 0CD7  C1
        RET                         ; 0CD8  C9
POWERS:
        DB 10h,"'",0E8h,03h,"d",00h,0Ah,00h,01h; 0CD9              10-hatványok; az utolsónál bit 0 = 1
        DB 00h                      ; 0CE2
LEADCH:
        DB 00h                      ; 0CE3

;---------------------------------------------------------------------------
; Az A sorszámú üzenet kiírása
;---------------------------------------------------------------------------
PRTMSG:
        CALL FINDMSG                ; 0CE4  CD330F
PRTSTR:
        LD A,(HL)                   ; 0CE7  7E
        OR A                        ; 0CE8  B7
        RET Z                       ; 0CE9  C8
        INC HL                      ; 0CEA  23
        CALL PUTC                   ; 0CEB  CDF70C
        JR PRTSTR                   ; 0CEE  18F7

;---------------------------------------------------------------------------
; Új sor
;---------------------------------------------------------------------------
CRLF:
        LD A,0Dh                    ; 0CF0  3E0D
        CALL PUTC                   ; 0CF2  CDF70C
        LD A,0Ah                    ; 0CF5  3E0A

;---------------------------------------------------------------------------
; Egy karakter kiírása (A)
;---------------------------------------------------------------------------
PUTC:
        PUSH HL                     ; 0CF7  E5
        PUSH DE                     ; 0CF8  D5
        PUSH BC                     ; 0CF9  C5
        LD E,A                      ; 0CFA  5F
        LD C,2                      ; 0CFB  0E02        BDOS 02h: karakter kiírása
        CALL BDOS                   ; 0CFD  CD0500
        POP BC                      ; 0D00  C1
        POP DE                      ; 0D01  D1
        POP HL                      ; 0D02  E1
        RET                         ; 0D03  C9

;---------------------------------------------------------------------------
; Bit beállítása a FISHFLAG-ben
;---------------------------------------------------------------------------
SETFLAG:
        PUSH HL                     ; 0D04  E5
        LD HL,FISHFLAG              ; 0D05  219407
        OR (HL)                     ; 0D08  B6
        LD (HL),A                   ; 0D09  77
        POP HL                      ; 0D0A  E1
        RET                         ; 0D0B  C9

;---------------------------------------------------------------------------
; Bit törlése; ha közben CTRL-ESC érkezett, kilépés
;---------------------------------------------------------------------------
CLRFLAG:
        PUSH HL                     ; 0D0C  E5
        LD HL,FISHFLAG              ; 0D0D  219407
        CPL                         ; 0D10  2F
        AND (HL)                    ; 0D11  A6
        LD (HL),A                   ; 0D12  77
        CP 1                        ; 0D13  FE01
        LD A,0F5h                   ; 0D15  3EF5
        JP Z,EXIT                   ; 0D17  CA6C01
        POP HL                      ; 0D1A  E1
        RET                         ; 0D1B  C9

;---------------------------------------------------------------------------
; LEMEZHIBA-SZUBRUTIN (BDOS 83h)
; A csendes FAT-olvasásnál és -írásnál 3-at (Ignore) ad vissza, máskor 0-t (szokásos kérdés).
;---------------------------------------------------------------------------
DISKERR:
        OR A                        ; 0D1C  B7
        JR NZ,DE_ASK                ; 0D1D  2012
        LD HL,ERRMODE               ; 0D1F  219607
        BIT 0,(HL)                  ; 0D22  CB46
        JR Z,DE_ASK                 ; 0D24  280B
        BIT 2,(HL)                  ; 0D26  CB56
        RES 2,(HL)                  ; 0D28  CB96
        JR NZ,DE_ASK                ; 0D2A  2005
        SET 1,(HL)                  ; 0D2C  CBCE
        LD A,3                      ; 0D2E  3E03
        RET                         ; 0D30  C9
DE_ASK:
        XOR A                       ; 0D31  AF
        RET                         ; 0D32  C9

;---------------------------------------------------------------------------
; NÉV ÉS MINTA ÖSSZEVETÉSE (DE = név, HL = minta "?" jelekkel). ZF=1: egyezik
;---------------------------------------------------------------------------
MATCH:
        LD A,(DE)                   ; 0D33  1A
        CP 5                        ; 0D34  FE05
        JR NZ,MT_0                  ; 0D36  2002
        LD A,0E5h                   ; 0D38  3EE5
MT_0:
        LD B,0Bh                    ; 0D3A  060B
MT_1:
        CALL UPCASE                 ; 0D3C  CD470F
        CALL VALIDCH                ; 0D3F  CD510D
        RET NZ                      ; 0D42  C0
        CP (HL)                     ; 0D43  BE
        JR Z,MT_NEXT                ; 0D44  2804
        LD A,(HL)                   ; 0D46  7E
        CP 3Fh                      ; 0D47  FE3F
        RET NZ                      ; 0D49  C0
MT_NEXT:
        INC HL                      ; 0D4A  23
        INC DE                      ; 0D4B  13
        LD A,(DE)                   ; 0D4C  1A
        DJNZ MT_1                   ; 0D4D  10ED
        XOR A                       ; 0D4F  AF
        RET                         ; 0D50  C9

;---------------------------------------------------------------------------
; Érvényes fájlnévkarakter-e? ZF=0 ha nem
;---------------------------------------------------------------------------
VALIDCH:
        CP 20h                      ; 0D51  FE20
        RET C                       ; 0D53  D8
        PUSH HL                     ; 0D54  E5
        PUSH BC                     ; 0D55  C5
        LD HL,BADCHARS              ; 0D56  21660D
        LD BC,0012h                 ; 0D59  011200
        LD (BADLAST),A              ; 0D5C  32770D
        CPIR                        ; 0D5F  EDB1
        POP BC                      ; 0D61  C1
        POP HL                      ; 0D62  E1
        RET PO                      ; 0D63  E0
        OR A                        ; 0D64  B7
        RET                         ; 0D65  C9
BADCHARS:
        DB ":;.,=+#",5Ch,"!<>|/",22h,"[_"; 0D66
        DB "]"                      ; 0D76
BADLAST:
        DB 00h                      ; 0D77              ide kerül a keresett karakter, így a CPIR mindig megáll

;---------------------------------------------------------------------------
; KÖNYVTÁRBEJÁRÁS: ELSŐ BEJEGYZÉS (DIRPOS = kezdő alapegység). Ki: HL = bejegyzés
;---------------------------------------------------------------------------
DIRFIRST:
        LD DE,(DIRPOS)              ; 0D78  ED5B2409
        BIT 7,D                     ; 0D7C  CB7A
        JR Z,DN_CLUS                ; 0D7E  2834
        LD BC,(ROOTSTART)           ; 0D80  ED4BAD08
        LD HL,0FFFFh                ; 0D84  21FFFF
        LD A,(ROOTSECS)             ; 0D87  3AAB08
        PUSH AF                     ; 0D8A  F5
        LD A,(ROOTREST)             ; 0D8B  3AAA08
        JR DN_SET                   ; 0D8E  1833
DIRREREAD:
        LD HL,DP_ENT                ; 0D90  212B09      a DIRPOS helyén álló bejegyzés újraolvasása
        INC (HL)                    ; 0D93  34

;---------------------------------------------------------------------------
; KÖVETKEZŐ BEJEGYZÉS. ZF=0: A=1 vége, A=2 hibás lánc
;---------------------------------------------------------------------------
DIRNEXT:
        LD DE,(DP_SECT)             ; 0D94  ED5B2809
        LD A,(DP_ENT)               ; 0D98  3A2B09
        DEC A                       ; 0D9B  3D
        JR NZ,DN_READ               ; 0D9C  2047
        INC DE                      ; 0D9E  13
        LD A,(DP_LEFT)              ; 0D9F  3A2A09
        DEC A                       ; 0DA2  3D
        JR NZ,DN_SECT               ; 0DA3  2027
        LD A,(DP_REST)              ; 0DA5  3A2D09
        OR A                        ; 0DA8  B7
        JR NZ,DN_LAST               ; 0DA9  2026
        LD DE,(DP_NEXT)             ; 0DAB  ED5B2609
        BIT 7,D                     ; 0DAF  CB7A
        LD A,1                      ; 0DB1  3E01
        RET NZ                      ; 0DB3  C0
DN_CLUS:
        CALL NEXTCL                 ; 0DB4  CD110E
        LD A,2                      ; 0DB7  3E02
        RET NZ                      ; 0DB9  C0
        CALL CLUS2SEC               ; 0DBA  CDFC0D
        LD A,(CLMASK)               ; 0DBD  3AA508
        INC A                       ; 0DC0  3C
        PUSH AF                     ; 0DC1  F5
        XOR A                       ; 0DC2  AF
DN_SET:
        LD (DP_REST),A              ; 0DC3  322D09
        LD (DP_NEXT),HL             ; 0DC6  222609
        LD D,B                      ; 0DC9  50
        LD E,C                      ; 0DCA  59
        POP AF                      ; 0DCB  F1
DN_SECT:
        LD B,10h                    ; 0DCC  0610
        OR A                        ; 0DCE  B7
        JR NZ,DN_CNT                ; 0DCF  2009
DN_LAST:
        LD A,(DP_REST)              ; 0DD1  3A2D09
        LD B,A                      ; 0DD4  47
        XOR A                       ; 0DD5  AF
        LD (DP_REST),A              ; 0DD6  322D09
        INC A                       ; 0DD9  3C
DN_CNT:
        LD (DP_LEFT),A              ; 0DDA  322A09      egy szektorban 16 bejegyzés van
        LD A,B                      ; 0DDD  78
        LD (DP_TOTAL),A             ; 0DDE  322C09
        LD (DP_SECT),DE             ; 0DE1  ED532809
DN_READ:
        LD (DP_ENT),A               ; 0DE5  322B09
        PUSH AF                     ; 0DE8  F5
        CALL READSEC                ; 0DE9  CDE609
        POP BC                      ; 0DEC  C1
        LD A,(DP_TOTAL)             ; 0DED  3A2C09
        SUB B                       ; 0DF0  90
        JR DN_ADD1                  ; 0DF1  1805
DN_ADD:
        LD DE,0020h                 ; 0DF3  112000
        ADD HL,DE                   ; 0DF6  19
        DEC A                       ; 0DF7  3D
DN_ADD1:
        JR NZ,DN_ADD                ; 0DF8  20F9
        XOR A                       ; 0DFA  AF
        RET                         ; 0DFB  C9

;---------------------------------------------------------------------------
; Alapegység -> első szektor. Be: DE, ki: BC
;---------------------------------------------------------------------------
CLUS2SEC:
        PUSH DE                     ; 0DFC  D5
        EX (SP),HL                  ; 0DFD  E3
        DEC HL                      ; 0DFE  2B
        DEC HL                      ; 0DFF  2B
        LD A,(CLSHIFT)              ; 0E00  3AA608
        INC A                       ; 0E03  3C          a léptetések számát maga az ugrás címzi: ADD HL,HL ciklus
        LD C,29h                    ; 0E04  0E29
        DEC A                       ; 0E06  3D
        JR NZ,L0E05                 ; 0E07  20FC
        LD BC,(DATASTART)           ; 0E09  ED4BAF08
        ADD HL,BC                   ; 0E0D  09
        EX (SP),HL                  ; 0E0E  E3
        POP BC                      ; 0E0F  C1
        RET                         ; 0E10  C9

;---------------------------------------------------------------------------
; KÖVETKEZŐ ALAPEGYSÉG. Be: DE. Ki: HL = következő (FFFFh = vége), A = jelzőbitek, ZF=0 hibás szám
;---------------------------------------------------------------------------
NEXTCL:
        CALL CLADDR                 ; 0E11  CD2E0E
        RET NZ                      ; 0E14  C0
        PUSH DE                     ; 0E15  D5
        LD E,(HL)                   ; 0E16  5E
        INC HL                      ; 0E17  23
        LD A,(HL)                   ; 0E18  7E
        PUSH AF                     ; 0E19  F5
        AND 0Fh                     ; 0E1A  E60F
        LD D,A                      ; 0E1C  57
        LD HL,0FF7h                 ; 0E1D  21F70F
        SBC HL,DE                   ; 0E20  ED52
        EX DE,HL                    ; 0E22  EB
        JR NC,NC_1                  ; 0E23  3003
        LD HL,0FFFFh                ; 0E25  21FFFF
NC_1:
        POP AF                      ; 0E28  F1
        AND 0F0h                    ; 0E29  E6F0
        POP DE                      ; 0E2B  D1
        CP A                        ; 0E2C  BF
        RET                         ; 0E2D  C9

;---------------------------------------------------------------------------
; Alapegység helye a FATLAST táblában. ZF=0: érvénytelen szám
;---------------------------------------------------------------------------
CLADDR:
        LD A,E                      ; 0E2E  7B
        RES 0,A                     ; 0E2F  CB87
        OR D                        ; 0E31  B2
        JR NZ,CA_1                  ; 0E32  2002
        DEC A                       ; 0E34  3D
        RET                         ; 0E35  C9
CA_1:
        SCF                         ; 0E36  37
        LD HL,(MAXCL)               ; 0E37  2AB108
        SBC HL,DE                   ; 0E3A  ED52
        JR NC,CA_2                  ; 0E3C  3003
        XOR A                       ; 0E3E  AF
        DEC A                       ; 0E3F  3D
        RET                         ; 0E40  C9
CA_2:
        LD HL,(FATLAST)             ; 0E41  2A9F07
        ADD HL,DE                   ; 0E44  19
        ADD HL,DE                   ; 0E45  19
        XOR A                       ; 0E46  AF
        RET                         ; 0E47  C9

;---------------------------------------------------------------------------
; Üres szubrutin (a fejlesztésből maradt horog)
;---------------------------------------------------------------------------
NOP_RET:
        RET                         ; 0E48  C9

; ÜZENETTÁBLA: hossz, azonosító, szöveg, 0. Lezárás: FFh
MSGTAB:
        DB 32,01h                   ; 0E49
        DB "*** Cannot undelete on this disk",0; 0E4B
        DB 18,02h                   ; 0E6C
        DB "Error reading FAT ",0   ; 0E6E
        DB 18,03h                   ; 0E81
        DB "Error writing FAT ",0   ; 0E83
        DB 1,04h                    ; 0E96
        DB ".",0                    ; 0E98
        DB 30,05h                   ; 0E9A
        DB "Warning - directory is corrupt",0; 0E9C
        DB 35,06h                   ; 0EBB
        DB "Memory shortage, search abbreviated",0; 0EBD
        DB 19,07h                   ; 0EE1
        DB " file size adjusted",0  ; 0EE3
        DB 12,08h                   ; 0EF7
        DB " renamed as ",0         ; 0EF9
        DB 22,09h                   ; 0F06
        DB " invalid sub-directory",0; 0F08
        DB 16,0Ah                   ; 0F1F
        DB " (sub-directory)",0     ; 0F21
        DB 0FFh                     ; 0F32              lezárás

;---------------------------------------------------------------------------
; Az A sorszámú üzenet címe HL-be
;---------------------------------------------------------------------------
FINDMSG:
        PUSH BC                     ; 0F33  C5
        LD HL,MSGTAB                ; 0F34  21490E
        LD BC,0                     ; 0F37  010000
L0F3A:
        ADD HL,BC                   ; 0F3A  09
        LD C,(HL)                   ; 0F3B  4E
        INC C                       ; 0F3C  0C
        SCF                         ; 0F3D  37
        JR Z,L0F45                  ; 0F3E  2805
        INC HL                      ; 0F40  23
        CP (HL)                     ; 0F41  BE
        INC HL                      ; 0F42  23
        JR NZ,L0F3A                 ; 0F43  20F5
L0F45:
        POP BC                      ; 0F45  C1
        RET                         ; 0F46  C9

;---------------------------------------------------------------------------
; Nagybetűsítés az ékezetes betűkkel (90h-98h) együtt
;---------------------------------------------------------------------------
UPCASE:
        CP 61h                      ; 0F47  FE61
        RET C                       ; 0F49  D8
        CP 7Bh                      ; 0F4A  FE7B
        JR C,L0F57                  ; 0F4C  3809
        CP 90h                      ; 0F4E  FE90
        RET C                       ; 0F50  D8
        CP 99h                      ; 0F51  FE99
        RET NC                      ; 0F53  D0
        SUB 10h                     ; 0F54  D610
        RET                         ; 0F56  C9
L0F57:
        SUB 20h                     ; 0F57  D620
        RET                         ; 0F59  C9

; A FAT-táblák innen kezdődnek. A fájlban itt szemét áll: az üzenettábla egy korábbi töredéke
TABLES:
        DB "viated",00h,13h,07h," file s"; 0F5A
        DB "ize adjusted",00h,0Ch,08h," "; 0F6A
        DB "rename"                 ; 0F7A

        END
