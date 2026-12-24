;===========================================================================
; CHKDSK.COM 1.2 - lemezellenőrző a VT-DOS-hoz (Copyright 1987 IS Systems Ltd.)
; Kommentelt disassembly. Eredeti: UTILS\CHKDSK.COM, 5888 bájt, MD5 a812210049ae1cec12a354f96a295397
;
; Formátum: CHKDSK [d:] [/F]      /F nélkül csak jelenti a hibákat, a lemezre nem ír
; Fordítás: sjasmplus --raw=CHKDSK.NEW CHKDSK.asm  (az eredetivel bájtra azonos fájlt ad)
;
; FAT-munkatábla (FATLAST): alapegységenként 16 bit. Alsó 12 bit: következő alapegység. Jelzőbitek:
; bit 15: fájlhoz, könyvtárhoz tartozik, hibás vagy fenntartott   bit 14: keresztbe láncolt
; bit 13: elveszett lánc másik eleme mutat rá                     bit 12: feldolgozott elveszett lánc
;
; Memória: 17C4h-tól a FAT-tábla, fölötte a könyvtárbejárás verme (14 bájtos elemek, felfelé nő),
; a memória tetejétől lefelé az útvonal-rekordok (16 bájt: attribútum, alapegység, szülő mutatója, név).
; Az üzenetek párban állnak: páros szám = megtörtént (/F), a rákövetkező = "would be ..." (/F nélkül).
;===========================================================================

BDOS         EQU 0005h              ; VT-BDOS belépési pont, C = funkció
MEMTOP       EQU 0006h              ; a szabad memória teteje
FISH         EQU 0008h              ; VT-DOS fájlkezelő, A = funkció
V0F2E        EQU 0F2Eh              ; utasítás belsejébe mutat
V0F3F        EQU 0F3Fh              ; utasítás belsejébe mutat
L14FC        EQU 14FCh              ; utasítás belsejébe mutat

        ORG 0100h

        JP START                    ; 0100  C33C01

; Azonosító szöveg a TYPE parancsnak (1Ah = szövegvég)
IDENT:
        DB 1Bh,"l",0Dh,"VT-DOS CHKDSK"; 0103
        DB " 1.2",0Dh,0Ah,"Copyright "; 0113
        DB "(1987) IS System"       ; 0123
        DB "s Ltd.",0Dh,0Ah,1Ah     ; 0133

;---------------------------------------------------------------------------
; FŐPROGRAM
;---------------------------------------------------------------------------
START:
        LD SP,UNITDESC              ; 013C  319117
        CALL SETERR                 ; 013F  CD6A01      lemezhiba-kezelő
        CALL PARSE                  ; 0142  CD7901      parancssor
        CALL GETUNIT                ; 0145  CDD101      lemezparaméterek
        CALL READFATS               ; 0148  CDFF01      FAT beolvasása
        CALL WALK                   ; 014B  CD5F02      a könyvtárfa bejárása
        CALL FINDLOST               ; 014E  CD4C04      hibás, fenntartott és elveszett alapegységek
        CALL LOSTREP                ; 0151  CD3405      elveszett láncok felszabadítása vagy fájllá alakítása
        CALL WRITEFAT               ; 0154  CD0107      FAT visszaírása
        CALL CROSSREP               ; 0157  CD5007      keresztbe láncolt fájlok listája
        CALL REPORT                 ; 015A  CDA307      összesítés
        CALL CRLF                   ; 015D  CD3114
        XOR A                       ; 0160  AF
        JR EXIT                     ; 0161  1800

;---------------------------------------------------------------------------
; KILÉPÉS, A = hibakód
;---------------------------------------------------------------------------
EXIT:
        LD B,A                      ; 0163  47
        LD C,80h                    ; 0164  0E80        BDOS 80h: kilépés hibakóddal
        CALL BDOS                   ; 0166  CD0500
        RST 0                       ; 0169  C7

;---------------------------------------------------------------------------
; Lemezhiba-szubrutin beállítása, a memória tetejének eltárolása
;---------------------------------------------------------------------------
SETERR:
        LD DE,145Dh                 ; 016A  115D14
        LD C,83h                    ; 016D  0E83        BDOS 83h: lemezhiba-szubrutin
        CALL BDOS                   ; 016F  CD0500
        LD HL,(0006h)               ; 0172  2A0600
        LD (MEMEND),HL              ; 0175  226816
        RET                         ; 0178  C9

;---------------------------------------------------------------------------
; PARANCSSOR: [d:] [/F]
;---------------------------------------------------------------------------
PARSE:
        CALL NOP_RET                ; 0179  CDC317
        LD C,19h                    ; 017C  0E19        BDOS 19h: aktuális meghajtó; alapértelmezés: az aktuális meghajtó
        CALL BDOS                   ; 017E  CD0500
        INC A                       ; 0181  3C
        LD D,A                      ; 0182  57
        LD E,0                      ; 0183  1E00
        LD HL,0081h                 ; 0185  218100
        CALL SKIPBL                 ; 0188  CDC501      kisbetűsítés, 'a' levonása
        OR 20h                      ; 018B  F620
        SUB 61h                     ; 018D  D661
        JR C,PA_OPT                 ; 018F  380D
        CP 1Ah                      ; 0191  FE1A
        JR NC,PA_OPT                ; 0193  3009
        INC A                       ; 0195  3C
        LD D,A                      ; 0196  57
        INC HL                      ; 0197  23
        LD A,(HL)                   ; 0198  7E
        CP 3Ah                      ; 0199  FE3A
        JR NZ,PA_BAD                ; 019B  2023
        INC HL                      ; 019D  23
PA_OPT:
        CALL SKIPBL                 ; 019E  CDC501
        CP 2Fh                      ; 01A1  FE2F
        JR NZ,PA_END                ; 01A3  200D
        INC HL                      ; 01A5  23
        LD A,(HL)                   ; 01A6  7E
        INC HL                      ; 01A7  23
        OR 20h                      ; 01A8  F620        'f'
        CP 66h                      ; 01AA  FE66
        JR NZ,PA_BAD                ; 01AC  2012
        SET 0,E                     ; 01AE  CBC3        /F: javítson is
        JR PA_OPT                   ; 01B0  18EC
PA_END:
        OR A                        ; 01B2  B7
        JR NZ,PA_BAD                ; 01B3  200B
        LD A,D                      ; 01B5  7A
        LD (DRIVE),A                ; 01B6  325F16
        LD A,E                      ; 01B9  7B
        LD (OPTF),A                 ; 01BA  325C16
        JP NOP_RET                  ; 01BD  C3C317
PA_BAD:
        LD A,8Eh                    ; 01C0  3E8E        .IPARM
        JP EXIT                     ; 01C2  C36301

;---------------------------------------------------------------------------
; Szóközök átlépése
;---------------------------------------------------------------------------
SKIPBL:
        LD A,(HL)                   ; 01C5  7E
        INC HL                      ; 01C6  23
        CP 20h                      ; 01C7  FE20
        JR Z,SKIPBL                 ; 01C9  28FA
        CP 9                        ; 01CB  FE09
        JR Z,SKIPBL                 ; 01CD  28F6
        DEC HL                      ; 01CF  2B
        RET                         ; 01D0  C9

;---------------------------------------------------------------------------
; A lemez elérése és a FISH egységleíró másolása a diszk-RAM-ból
;---------------------------------------------------------------------------
GETUNIT:
        LD A,(DRIVE)                ; 01D1  3A5F16
        LD B,A                      ; 01D4  47
        LD A,3                      ; 01D5  3E03        FISH 03h: aktuális könyvtár
        CALL DOFISH                 ; 01D7  CD210F
        JP NZ,EXIT                  ; 01DA  C26301
        LD A,(DRIVE)                ; 01DD  3A5F16
        LD B,A                      ; 01E0  47
        LD A,16h                    ; 01E1  3E16        FISH 16h: logikai meghajtó -> aktuális egység
        CALL DOFISH                 ; 01E3  CD210F
        OR A                        ; 01E6  B7
        JP NZ,EXIT                  ; 01E7  C26301
        DI                          ; 01EA  F3
        LD A,0F0h                   ; 01EB  3EF0        diszk-RAM a 3. lapra
        OUT (02h),A                 ; 01ED  D302
        LD DE,UNITDESC              ; 01EF  119117
        LD BC,0016h                 ; 01F2  011600
        LDIR                        ; 01F5  EDB0
        LD A,0B0h                   ; 01F7  3EB0
        OUT (02h),A                 ; 01F9  D302
        EI                          ; 01FB  FB
        JP NOP_RET                  ; 01FC  C3C317

;---------------------------------------------------------------------------
; FAT BEOLVASÁSA ÉS KIBONTÁSA 16 bites szavakra
;---------------------------------------------------------------------------
READFATS:
        LD HL,(MAXCL)               ; 01FF  2A9F17
        ADD HL,HL                   ; 0202  29
        EX DE,HL                    ; 0203  EB
        LD HL,TABLES                ; 0204  21C417
        LD (FAT1TAB),HL             ; 0207  226016
        ADD HL,DE                   ; 020A  19
        JR C,NOMEM                  ; 020B  3836
        LD (FATEND),HL              ; 020D  226216
        LD DE,(MEMEND)              ; 0210  ED5B6816
        SBC HL,DE                   ; 0214  ED52
        JP NC,NOMEM                 ; 0216  D24302
        LD DE,(FATSTART)            ; 0219  ED5B9517
        LD BC,0                     ; 021D  010000
        EXX                         ; 0220  D9
        LD BC,(MAXCL)               ; 0221  ED4B9F17
        LD HL,(FAT1TAB)             ; 0225  2A6016
L0228:
        CALL GETNIB                 ; 0228  CD4802
        LD D,A                      ; 022B  57
        CALL GETNIB                 ; 022C  CD4802
        ADD A,A                     ; 022F  87
        ADD A,A                     ; 0230  87
        ADD A,A                     ; 0231  87
        ADD A,A                     ; 0232  87
        ADD A,D                     ; 0233  82
        LD (HL),A                   ; 0234  77
        INC HL                      ; 0235  23
        CALL GETNIB                 ; 0236  CD4802
        LD (HL),A                   ; 0239  77
        INC HL                      ; 023A  23
        DEC BC                      ; 023B  0B
        LD A,B                      ; 023C  78
        OR C                        ; 023D  B1
        JR NZ,L0228                 ; 023E  20E8
        JP NOP_RET                  ; 0240  C3C317
NOMEM:
        LD A,8Ch                    ; 0243  3E8C        .NORAM
        JP EXIT                     ; 0245  C36301

;---------------------------------------------------------------------------
; Következő 4 bit a FAT-ból
;---------------------------------------------------------------------------
GETNIB:
        EXX                         ; 0248  D9
        LD A,B                      ; 0249  78
        OR C                        ; 024A  B1
        JR NZ,GN_HAVE               ; 024B  2007
        CALL READFAT                ; 024D  CD580F
        INC DE                      ; 0250  13          egy szektorban 400h félbájt van
        LD BC,0400h                 ; 0251  010004
GN_HAVE:
        XOR A                       ; 0254  AF
        RRD                         ; 0255  ED67
        BIT 0,C                     ; 0257  CB41
        JR Z,GN_RET                 ; 0259  2801
        INC HL                      ; 025B  23
GN_RET:
        DEC BC                      ; 025C  0B
        EXX                         ; 025D  D9
        RET                         ; 025E  C9

;---------------------------------------------------------------------------
; A KÖNYVTÁRFA BEJÁRÁSA
; Saját veremmel, rekurzió nélkül. IX = az éppen vizsgált könyvtárbejegyzés.
;---------------------------------------------------------------------------
WALK:
        LD HL,(FATEND)              ; 025F  2A6216
        LD (DIRSTK),HL              ; 0262  226416
        LD HL,(MEMEND)              ; 0265  2A6816
        LD (RECBOT),HL              ; 0268  226616
        LD (CURREC),HL              ; 026B  226A16
        LD HL,0FFFFh                ; 026E  21FFFF      FFFFh = főkönyvtár
        LD (DIRPOS),HL              ; 0271  22A717
        CALL DIRFIRST               ; 0274  CD7414
        JR WK_CHK                   ; 0277  1803
WK_NEXT:
        CALL DIRNEXT                ; 0279  CD9014
WK_CHK:
        JR NZ,WK_UP                 ; 027C  2004
        LD A,(HL)                   ; 027E  7E
        OR A                        ; 027F  B7
        JR NZ,WK_ENT                ; 0280  2008
WK_UP:
        CALL POPDIR                 ; 0282  CD8615      könyvtár vége: vissza a szülőhöz
        JR Z,WK_NEXT                ; 0285  28F2
        JP NOP_RET                  ; 0287  C3C317
WK_ENT:
        PUSH HL                     ; 028A  E5
        POP IX                      ; 028B  DDE1
        CP 0E5h                     ; 028D  FEE5
        JR NZ,WK_LIVE               ; 028F  200C
        XOR A                       ; 0291  AF          törölt bejegyzés: az eltett első betű törlése, UNDEL-lel már nem hozható vissza
        CP (IX+0Ch)                 ; 0292  DDBE0C
        LD (IX+0Ch),A               ; 0295  DD770C
        CALL NZ,SETDIRTY            ; 0298  C4E00F
        JR WK_NEXT                  ; 029B  18DC
WK_LIVE:
        CALL NEWNAMEREC             ; 029D  CDC915      név felírása az útvonal-rekordba
        CALL NOP_RET                ; 02A0  CDC317
        LD A,(IX+0Bh)               ; 02A3  DD7E0B      kötetnév?
        BIT 3,A                     ; 02A6  CB5F
        JR Z,WK_FILE                ; 02A8  2820
        LD A,(V17A8)                ; 02AA  3AA817
        BIT 7,A                     ; 02AD  CB7F        0Eh üzenet: alkönyvtárban nem lehet kötetnév
        LD A,0Eh                    ; 02AF  3E0E
        JR Z,WK_DELV                ; 02B1  280B
        LD HL,VOLSEEN               ; 02B3  215E16      a főkönyvtárban az első kötetnév rendben van
        BIT 0,(HL)                  ; 02B6  CB46
        SET 0,(HL)                  ; 02B8  CBC6
        JR Z,WK_NEXT                ; 02BA  28BD
        LD A,10h                    ; 02BC  3E10        10h üzenet: második kötetnév
WK_DELV:
        CALL ERRMSG                 ; 02BE  CDA212      a hibás kötetnév-bejegyzés törlése
        LD (IX),0E5h                ; 02C1  DD3600E5
        CALL SETDIRTY               ; 02C5  CDE00F
        JR WK_NEXT                  ; 02C8  18AF
WK_FILE:
        CALL CHAIN                  ; 02CA  CDFA02      a lánc végigkövetése
        EX AF,AF'                   ; 02CD  08
        BIT 4,(IX+0Bh)              ; 02CE  DDCB0B66
        JR Z,WK_SIZE                ; 02D2  281F
        CALL PUSHDIR                ; 02D4  CD3F15      alkönyvtár: belépés és a "." és ".." ellenőrzése
        CALL CHKDIR                 ; 02D7  CDEC03
        JR Z,WK_NEXT                ; 02DA  289D
        CALL POPDIR                 ; 02DC  CD8615      nem igazi könyvtár: vissza, és fájllá alakítás
        CALL DIRREREAD              ; 02DF  CD8C14
        LD A,0Ah                    ; 02E2  3E0A        0Ah üzenet
        CALL ERRMSG                 ; 02E4  CDA212
        LD (IX+0Bh),20h             ; 02E7  DD360B20    attribútum: archiválandó fájl
        CALL SETDIRTY               ; 02EB  CDE00F
        LD HL,(CURREC)              ; 02EE  2A6A16
        LD (HL),20h                 ; 02F1  3620
WK_SIZE:
        EX AF,AF'                   ; 02F3  08          fájl: a méret ellenőrzése (keresztbe láncoltnál elmarad)
        CALL Z,CHKSIZE              ; 02F4  CC9303
        JP WK_NEXT                  ; 02F7  C37902

;---------------------------------------------------------------------------
; EGY FÁJL LÁNCÁNAK KÖVETÉSE
; Minden elemet foglaltnak jelöl és megszámol (BC'). Ki: ZF=0, ha más fájl elemébe ütközött.
;---------------------------------------------------------------------------
CHAIN:
        LD BC,0                     ; 02FA  010000
        EXX                         ; 02FD  D9
        LD E,(IX+1Ah)               ; 02FE  DD5E1A
        LD D,(IX+1Bh)               ; 0301  DD561B
        LD A,D                      ; 0304  7A
        OR E                        ; 0305  B3
        JR Z,CH_OK                  ; 0306  285A
CH_1:
        CALL CLADDR                 ; 0308  CD2515
        JR NZ,CH_BAD                ; 030B  2021
        INC HL                      ; 030D  23
        BIT 7,(HL)                  ; 030E  CB7E        már egy másik fájlhoz tartozik?
        JR NZ,CH_CROSS              ; 0310  2013
        EXX                         ; 0312  D9
        INC BC                      ; 0313  03
        EXX                         ; 0314  D9
        SET 7,(HL)                  ; 0315  CBFE
        LD (LASTCL),DE              ; 0317  ED536C16
        CALL NEXTCL                 ; 031B  CD0815
        EX DE,HL                    ; 031E  EB
        BIT 7,D                     ; 031F  CB7A
        JR Z,CH_1                   ; 0321  28E5
        JR CH_OK                    ; 0323  183D
CH_CROSS:
        SET 6,(HL)                  ; 0325  CBF6        keresztbe láncolt
        LD HL,STATE                 ; 0327  215D16
        SET 3,(HL)                  ; 032A  CBDE
        JR CH_END                   ; 032C  1835
CH_BAD:
        EXX                         ; 032E  D9          érvénytelen alapegységszám
        LD A,B                      ; 032F  78
        OR C                        ; 0330  B1
        EXX                         ; 0331  D9
        JR NZ,CH_CUT                ; 0332  201B
        LD HL,(CURREC)              ; 0334  2A6A16      már az első is hibás: a fájl kiürül
        INC HL                      ; 0337  23
        LD (HL),0                   ; 0338  3600
        INC HL                      ; 033A  23
        LD (HL),0                   ; 033B  3600
        LD (IX+1Ah),0               ; 033D  DD361A00
        LD (IX+1Bh),0               ; 0341  DD361B00
        CALL SETDIRTY               ; 0345  CDE00F
        LD A,12h                    ; 0348  3E12        12h üzenet: "First cluster number is invalid"
        CALL ERRMSG                 ; 034A  CDA212
        JR CH_OK                    ; 034D  1813
CH_CUT:
        LD DE,(LASTCL)              ; 034F  ED5B6C16    a lánc lezárása az utolsó jó elemnél
        CALL CLADDR                 ; 0353  CD2515
        LD (HL),0FFh                ; 0356  36FF
        INC HL                      ; 0358  23
        LD A,(HL)                   ; 0359  7E
        OR 0Fh                      ; 035A  F60F
        LD (HL),A                   ; 035C  77
        LD A,14h                    ; 035D  3E14        14h üzenet: "Contains invalid cluster"
        CALL ERRMSG                 ; 035F  CDA212
CH_OK:
        XOR A                       ; 0362  AF
CH_END:
        PUSH AF                     ; 0363  F5
        EXX                         ; 0364  D9
        LD A,(IX+0Bh)               ; 0365  DD7E0B
        LD HL,N_DIR                 ; 0368  217116      statisztika: könyvtár, rendszer-, rejtett vagy közönséges fájl
        BIT 4,A                     ; 036B  CB67
        JR NZ,CH_CNT                ; 036D  2011
        LD HL,N_SYS                 ; 036F  217516
        BIT 2,A                     ; 0372  CB57
        JR NZ,CH_CNT                ; 0374  200A
        LD HL,N_HID                 ; 0376  217916
        BIT 1,A                     ; 0379  CB4F
        JR NZ,CH_CNT                ; 037B  2003
        LD HL,N_USER                ; 037D  217D16
CH_CNT:
        INC (HL)                    ; 0380  34          darabszám + 1
        INC HL                      ; 0381  23
        JR NZ,CH_CNT2               ; 0382  2001
        INC (HL)                    ; 0384  34
CH_CNT2:
        INC HL                      ; 0385  23          az alapegységek összege
        LD A,(HL)                   ; 0386  7E
        ADD A,C                     ; 0387  81
        LD (HL),A                   ; 0388  77
        INC HL                      ; 0389  23
        LD A,(HL)                   ; 038A  7E
        ADC A,B                     ; 038B  88
        LD (HL),A                   ; 038C  77
        LD (CHAINLEN),BC            ; 038D  ED436E16
        POP AF                      ; 0391  F1
        RET                         ; 0392  C9

;---------------------------------------------------------------------------
; FÁJLMÉRET ELLENŐRZÉSE: a méretből számolt alapegységszám egyezzen a lánc hosszával
;---------------------------------------------------------------------------
CHKSIZE:
        LD L,(IX+1Ch)               ; 0393  DD6E1C
        LD H,(IX+1Dh)               ; 0396  DD661D
        LD E,(IX+1Eh)               ; 0399  DD5E1E
        LD D,(IX+1Fh)               ; 039C  DD561F
        LD A,D                      ; 039F  7A
        OR E                        ; 03A0  B3
        OR H                        ; 03A1  B4
        OR L                        ; 03A2  B5
        JR Z,CS_0                   ; 03A3  2820
        LD A,L                      ; 03A5  7D
        OR H                        ; 03A6  B4
        DEC HL                      ; 03A7  2B
        JR NZ,CS_1                  ; 03A8  2001
        DEC DE                      ; 03AA  1B
CS_1:
        LD A,(CLSHIFT)              ; 03AB  3A9417
        ADD A,9                     ; 03AE  C609
CS_2:
        SRL D                       ; 03B0  CB3A
        RR E                        ; 03B2  CB1B
        RR H                        ; 03B4  CB1C
        RR L                        ; 03B6  CB1D
        DEC A                       ; 03B8  3D
        JR NZ,CS_2                  ; 03B9  20F5
        INC HL                      ; 03BB  23
        LD A,H                      ; 03BC  7C
        OR L                        ; 03BD  B5
        JR NZ,CS_3                  ; 03BE  2001
        INC DE                      ; 03C0  13
CS_3:
        LD A,D                      ; 03C1  7A
        OR E                        ; 03C2  B3
        JR NZ,CS_FIX                ; 03C3  2007
CS_0:
        LD DE,(CHAINLEN)            ; 03C5  ED5B6E16
        SBC HL,DE                   ; 03C9  ED52
        RET Z                       ; 03CB  C8
CS_FIX:
        LD A,(CLSHIFT)              ; 03CC  3A9417      a méret a lánc teljes hossza lesz
        INC A                       ; 03CF  3C
        LD B,A                      ; 03D0  47
        XOR A                       ; 03D1  AF
        EX DE,HL                    ; 03D2  EB
CS_MUL:
        ADD HL,HL                   ; 03D3  29
        ADC A,A                     ; 03D4  8F
        DJNZ CS_MUL                 ; 03D5  10FC
        LD (IX+1Ch),0               ; 03D7  DD361C00
        LD (IX+1Dh),L               ; 03DB  DD751D
        LD (IX+1Eh),H               ; 03DE  DD741E
        LD (IX+1Fh),A               ; 03E1  DD771F
        CALL SETDIRTY               ; 03E4  CDE00F
        LD A,16h                    ; 03E7  3E16        16h üzenet: "Allocation error"
        JP ERRMSG                   ; 03E9  C3A212

;---------------------------------------------------------------------------
; AZ ALKÖNYVTÁR ELSŐ KÉT BEJEGYZÉSE: "." önmagára, ".." a szülőre mutasson
;---------------------------------------------------------------------------
CHKDIR:
        CALL DIRFIRST               ; 03EC  CD7414
        RET NZ                      ; 03EF  C0
        LD DE,DOTNAME               ; 03F0  114104
        LD BC,(DIRPOS)              ; 03F3  ED4BA717
        CALL CMPDOT                 ; 03F7  CD0604
        RET NZ                      ; 03FA  C0
        CALL DIRNEXT                ; 03FB  CD9014
        RET NZ                      ; 03FE  C0
        LD DE,DOTDOT                ; 03FF  113604
        LD BC,(PARENT)              ; 0402  ED4BB117

;---------------------------------------------------------------------------
; Név = DE, könyvtár-e, alapegysége BC-e? Eltérő alapegységet kijavít
;---------------------------------------------------------------------------
CMPDOT:
        PUSH BC                     ; 0406  C5
        LD B,0Bh                    ; 0407  060B
CP_1:
        LD A,(DE)                   ; 0409  1A
        CP (HL)                     ; 040A  BE
        JR NZ,CP_2                  ; 040B  2009
        INC HL                      ; 040D  23
        INC DE                      ; 040E  13
        DJNZ CP_1                   ; 040F  10F8
        LD A,(HL)                   ; 0411  7E
        AND 10h                     ; 0412  E610
        CP 10h                      ; 0414  FE10
CP_2:
        POP BC                      ; 0416  C1
        RET NZ                      ; 0417  C0
        BIT 7,B                     ; 0418  CB78
        JR Z,CP_3                   ; 041A  2803
        LD BC,0                     ; 041C  010000
CP_3:
        LD DE,0Fh                   ; 041F  110F00
        ADD HL,DE                   ; 0422  19
        LD E,(HL)                   ; 0423  5E
        INC HL                      ; 0424  23
        LD D,(HL)                   ; 0425  56
        EX DE,HL                    ; 0426  EB
        SBC HL,BC                   ; 0427  ED42
        RET Z                       ; 0429  C8
        EX DE,HL                    ; 042A  EB          a helyes szám beírása
        LD (HL),B                   ; 042B  70
        DEC HL                      ; 042C  2B
        LD (HL),C                   ; 042D  71
        CALL SETDIRTY               ; 042E  CDE00F
        LD A,0Ch                    ; 0431  3E0C        0Ch üzenet: "Invalid sub-directory corrected"
        JP ERRMSG                   ; 0433  C3A212

; A ".." és a "." bejegyzés neve
DOTDOT:
        DB "..         "            ; 0436
DOTNAME:
        DB ".          "            ; 0441

;---------------------------------------------------------------------------
; NEM FÁJLHOZ TARTOZÓ ALAPEGYSÉGEK
; Az elveszett láncok kezdetének megkeresése, a hurkok és elágazások felbontása.
;---------------------------------------------------------------------------
FINDLOST:
        LD DE,(MAXCL)               ; 044C  ED5B9F17
FL_A:
        DEC DE                      ; 0450  1B          1. menet: hibás (FF7h) és fenntartott (FF0h-FF6h) alapegységek
        CALL NEXTCL                 ; 0451  CD0815
        JR NZ,FL_B0                 ; 0454  2029
        BIT 7,A                     ; 0456  CB7F
        JR NZ,FL_A                  ; 0458  20F6
        LD BC,0FF7h                 ; 045A  01F70F
        OR A                        ; 045D  B7
        SBC HL,BC                   ; 045E  ED42
        JR Z,FL_BAD                 ; 0460  280D
        LD BC,0FFF9h                ; 0462  01F9FF
        OR A                        ; 0465  B7
        SBC HL,BC                   ; 0466  ED42
        JR C,FL_A                   ; 0468  38E6
        LD HL,C_RES                 ; 046A  218316
        JR FL_CNT                   ; 046D  1803
FL_BAD:
        LD HL,C_BAD                 ; 046F  218116
FL_CNT:
        INC (HL)                    ; 0472  34
        JR NZ,FL_USED               ; 0473  2002
        INC HL                      ; 0475  23
        INC (HL)                    ; 0476  34
FL_USED:
        CALL CLADDR                 ; 0477  CD2515
        INC HL                      ; 047A  23
        SET 7,(HL)                  ; 047B  CBFE
        JR FL_A                     ; 047D  18D1
FL_B0:
        LD DE,(MAXCL)               ; 047F  ED5B9F17    2. menet: melyik elveszett elemre mutat másik
FL_B:
        DEC DE                      ; 0483  1B
        CALL NEXTCL                 ; 0484  CD0815
        JR NZ,FL_C0                 ; 0487  2023
        BIT 7,A                     ; 0489  CB7F
        JR NZ,FL_B                  ; 048B  20F6
        PUSH DE                     ; 048D  D5
        EX DE,HL                    ; 048E  EB
        CALL CLADDR                 ; 048F  CD2515
        POP DE                      ; 0492  D1
        JR NZ,FL_B                  ; 0493  20EE
        INC HL                      ; 0495  23
        BIT 7,(HL)                  ; 0496  CB7E
        JR NZ,FL_CUT                ; 0498  2006
        BIT 5,(HL)                  ; 049A  CB6E
        SET 5,(HL)                  ; 049C  CBEE
        JR Z,FL_B                   ; 049E  28E3
FL_CUT:
        CALL CLADDR                 ; 04A0  CD2515      foglaltra vagy már hivatkozottra mutat: itt lezárjuk
        LD (HL),0FFh                ; 04A3  36FF
        INC HL                      ; 04A5  23
        LD A,(HL)                   ; 04A6  7E
        OR 0Fh                      ; 04A7  F60F
        LD (HL),A                   ; 04A9  77
        JR FL_B                     ; 04AA  18D7
FL_C0:
        LD DE,(MAXCL)               ; 04AC  ED5B9F17    3. menet: szabad és elveszett alapegységek számlálása
FL_C:
        DEC DE                      ; 04B0  1B
        CALL NEXTCL                 ; 04B1  CD0815
        JR NZ,FL_D0                 ; 04B4  201E
        BIT 7,A                     ; 04B6  CB7F
        JR NZ,FL_C                  ; 04B8  20F6
        BIT 5,A                     ; 04BA  CB6F
        JR NZ,FL_LOST               ; 04BC  2007
        LD A,H                      ; 04BE  7C
        OR L                        ; 04BF  B5
        JR Z,FL_FREE                ; 04C0  2808
        CALL MARKLOST               ; 04C2  CD0205      nincs előzménye: lánc eleje
FL_LOST:
        LD HL,C_LOST                ; 04C5  218716
        JR FL_INC                   ; 04C8  1803
FL_FREE:
        LD HL,C_FREE                ; 04CA  218916
FL_INC:
        INC (HL)                    ; 04CD  34
        JR NZ,FL_C1                 ; 04CE  2002
        INC HL                      ; 04D0  23
        INC (HL)                    ; 04D1  34
FL_C1:
        JR FL_C                     ; 04D2  18DC
FL_D0:
        LD DE,(MAXCL)               ; 04D4  ED5B9F17    4. menet: önmagukba záruló láncok felvágása
FL_D:
        DEC DE                      ; 04D8  1B
        CALL NEXTCL                 ; 04D9  CD0815
        JR NZ,FL_RET                ; 04DC  2021
        BIT 5,A                     ; 04DE  CB6F
        JR Z,FL_D                   ; 04E0  28F6
        BIT 4,A                     ; 04E2  CB67
        JR NZ,FL_D                  ; 04E4  20F2
        PUSH DE                     ; 04E6  D5
        PUSH HL                     ; 04E7  E5
        CALL CLADDR                 ; 04E8  CD2515
        LD (HL),0FFh                ; 04EB  36FF
        INC HL                      ; 04ED  23
        LD A,(HL)                   ; 04EE  7E
        OR 0Fh                      ; 04EF  F60F
        LD (HL),A                   ; 04F1  77
        POP DE                      ; 04F2  D1
        CALL CLADDR                 ; 04F3  CD2515
        INC HL                      ; 04F6  23
        RES 5,(HL)                  ; 04F7  CBAE
        CALL MARKLOST               ; 04F9  CD0205
        POP DE                      ; 04FC  D1
        JR FL_D                     ; 04FD  18D9
FL_RET:
        JP NOP_RET                  ; 04FF  C3C317

;---------------------------------------------------------------------------
; Elveszett lánc megjelölése, lezárása és számlálása (DE = első elem)
;---------------------------------------------------------------------------
MARKLOST:
        PUSH DE                     ; 0502  D5
ML_1:
        CALL CLADDR                 ; 0503  CD2515
        JR NZ,ML_END                ; 0506  200E
        LD (LASTCL),DE              ; 0508  ED536C16
        LD E,(HL)                   ; 050C  5E
        INC HL                      ; 050D  23
        LD A,(HL)                   ; 050E  7E
        AND 0Fh                     ; 050F  E60F
        LD D,A                      ; 0511  57
        SET 4,(HL)                  ; 0512  CBE6
        JR ML_1                     ; 0514  18ED
ML_END:
        LD DE,(LASTCL)              ; 0516  ED5B6C16
        CALL NEXTCL                 ; 051A  CD0815
        BIT 7,H                     ; 051D  CB7C
        JR NZ,ML_RET                ; 051F  200A
        CALL CLADDR                 ; 0521  CD2515
        LD (HL),0FFh                ; 0524  36FF
        INC HL                      ; 0526  23
        LD A,(HL)                   ; 0527  7E
        OR 0Fh                      ; 0528  F60F
        LD (HL),A                   ; 052A  77
ML_RET:
        POP DE                      ; 052B  D1
        LD HL,(N_LOST)              ; 052C  2A8516
        INC HL                      ; 052F  23
        LD (N_LOST),HL              ; 0530  228516
        RET                         ; 0533  C9

;---------------------------------------------------------------------------
; ELVESZETT LÁNCOK: kérdés, majd felszabadítás vagy fájllá alakítás
;---------------------------------------------------------------------------
LOSTREP:
        LD HL,(C_LOST)              ; 0534  2A8716
        LD A,H                      ; 0537  7C
        OR L                        ; 0538  B5
        RET Z                       ; 0539  C8
        PUSH HL                     ; 053A  E5
        XOR A                       ; 053B  AF
        CALL HEADMSG                ; 053C  CD9B12
        CALL CRLF                   ; 053F  CD3114
        POP HL                      ; 0542  E1
        XOR A                       ; 0543  AF
        CALL PRTNUM                 ; 0544  CD8713
        LD A,18h                    ; 0547  3E18
        CALL PRTPLUR                ; 0549  CD1D14      "n lost cluster(s) found in m chain(s)."
        LD HL,(N_LOST)              ; 054C  2A8516
        XOR A                       ; 054F  AF
        CALL PRTNUM                 ; 0550  CD8713
        LD A,1Ah                    ; 0553  3E1A
        PUSH HL                     ; 0555  E5
        CALL PRTPLUR                ; 0556  CD1D14
        POP HL                      ; 0559  E1
LR_ASK:
        LD A,1Ch                    ; 055A  3E1C        "Convert lost chain(s) to file(s) (Y/N)?"
        PUSH HL                     ; 055C  E5
        CALL PRTPLUR                ; 055D  CD1D14
        CALL ASKYN                  ; 0560  CD6B12
        POP HL                      ; 0563  E1
        JR C,LR_ASK                 ; 0564  38F4        más billentyű: újra kérdez
        JR Z,LR_YES                 ; 0566  2834        igen
        LD BC,(C_LOST)              ; 0568  ED4B8716    nem: az elveszett hely felszabadítása
        LD A,(OPTF)                 ; 056C  3A5C16
        BIT 0,A                     ; 056F  CB47
        JR Z,LR_NO                  ; 0571  2807
        LD HL,(C_FREE)              ; 0573  2A8916
        ADD HL,BC                   ; 0576  09
        LD (C_FREE),HL              ; 0577  228916
LR_NO:
        LD (C_FREED),BC             ; 057A  ED438B16
        LD HL,0                     ; 057E  210000
        LD (C_LOST),HL              ; 0581  228716
        LD DE,(MAXCL)               ; 0584  ED5B9F17
LR_FREE:
        DEC DE                      ; 0588  1B
        CALL CLADDR                 ; 0589  CD2515
        JR NZ,LR_RET                ; 058C  2052
        INC HL                      ; 058E  23
        BIT 7,(HL)                  ; 058F  CB7E
        JR NZ,LR_FREE               ; 0591  20F5
        LD A,(HL)                   ; 0593  7E
        AND 0F0h                    ; 0594  E6F0
        LD (HL),A                   ; 0596  77
        DEC HL                      ; 0597  2B
        LD (HL),0                   ; 0598  3600
        JR LR_FREE                  ; 059A  18EC
LR_YES:
        CALL CRLF                   ; 059C  CD3114
        LD HL,OPTF                  ; 059F  215C16
        SET 1,(HL)                  ; 05A2  CBCE
        LD DE,(MAXCL)               ; 05A4  ED5B9F17
LR_Y1:
        DEC DE                      ; 05A8  1B          a láncok elejének keresése
        CALL NEXTCL                 ; 05A9  CD0815
        JR NZ,LR_RET                ; 05AC  2032
        BIT 4,A                     ; 05AE  CB67
        JR Z,LR_Y1                  ; 05B0  28F6
        BIT 5,A                     ; 05B2  CB6F
        JR NZ,LR_Y1                 ; 05B4  20F2
        LD A,H                      ; 05B6  7C
        OR L                        ; 05B7  B5
        JR Z,LR_Y1                  ; 05B8  28EE
        PUSH DE                     ; 05BA  D5
        CALL MAKEFILE               ; 05BB  CDE305
        POP DE                      ; 05BE  D1
        JR Z,LR_Y1                  ; 05BF  28E7
        LD A,20h                    ; 05C1  3E20        "Root directory full, cannot recover remaining n file(s)."
        CALL PRTMSG                 ; 05C3  CD2514
        LD HL,(N_LOST)              ; 05C6  2A8516
        LD DE,(N_REC)               ; 05C9  ED5B8D16
        SCF                         ; 05CD  37
        SBC HL,DE                   ; 05CE  ED52
        INC HL                      ; 05D0  23
        JR Z,LR_FULL                ; 05D1  2808
        CALL PRTNUM                 ; 05D3  CD8713
        LD A,20h                    ; 05D6  3E20
        CALL PUTC                   ; 05D8  CD3814
LR_FULL:
        LD A,21h                    ; 05DB  3E21
        CALL PRTPLUR                ; 05DD  CD1D14
LR_RET:
        JP NOP_RET                  ; 05E0  C3C317

;---------------------------------------------------------------------------
; ELVESZETT LÁNCBÓL FÁJL A FŐKÖNYVTÁRBAN: FILE0001.CHK, FILE0002.CHK ...
; Be: DE = a lánc eleje. Ki: ZF=1, ha nincs szabad bejegyzés.
;---------------------------------------------------------------------------
MAKEFILE:
        PUSH DE                     ; 05E3  D5
        XOR A                       ; 05E4  AF
        LD (GOTFREE),A              ; 05E5  327016
MF_NEW:
        LD HL,NEWDIGIT              ; 05E8  21DA06
MF_INC:
        INC (HL)                    ; 05EB  34          a sorszám növelése átvitellel
        LD A,(HL)                   ; 05EC  7E
        CP 3Ah                      ; 05ED  FE3A
        JR NZ,MF_SCAN               ; 05EF  2005
        LD (HL),30h                 ; 05F1  3630
        DEC HL                      ; 05F3  2B
        JR MF_INC                   ; 05F4  18F5
MF_SCAN:
        LD HL,0FFFFh                ; 05F6  21FFFF      a név foglalt-e? Közben az első szabad bejegyzés megjegyzése
        LD (DIRPOS),HL              ; 05F9  22A717
        CALL DIRFIRST               ; 05FC  CD7414
        JR MF_S2                    ; 05FF  1803
MF_S1:
        CALL DIRNEXT                ; 0601  CD9014
MF_S2:
        JR NZ,MF_FREE               ; 0604  2012
        CALL KEEPFREE               ; 0606  CDDE06
        LD A,(HL)                   ; 0609  7E
        OR A                        ; 060A  B7
        JR Z,MF_FREE                ; 060B  280B
        EX DE,HL                    ; 060D  EB
        LD HL,NEWNAME               ; 060E  21D306
        CALL MATCH                  ; 0611  CD1516
        JR NZ,MF_S1                 ; 0614  20EB
        JR MF_NEW                   ; 0616  18D0
MF_FREE:
        LD A,(GOTFREE)              ; 0618  3A7016
        INC A                       ; 061B  3C
        POP DE                      ; 061C  D1
        RET NZ                      ; 061D  C0
        PUSH DE                     ; 061E  D5
        LD HL,FREEPOS               ; 061F  21B517
        LD DE,DIRPOS                ; 0622  11A717
        LD BC,0Eh                   ; 0625  010E00
        LDIR                        ; 0628  EDB0
        CALL DIRREREAD              ; 062A  CD8C14      a szabad bejegyzés kitöltése
        EX DE,HL                    ; 062D  EB
        LD HL,NEWNAME               ; 062E  21D306
        LD BC,0Bh                   ; 0631  010B00
        LDIR                        ; 0634  EDB0
        EX DE,HL                    ; 0636  EB
        LD A,20h                    ; 0637  3E20        archiválandó
        LD (HL),A                   ; 0639  77
        INC HL                      ; 063A  23
        LD B,0Ah                    ; 063B  060A
MF_ZERO:
        LD (HL),0                   ; 063D  3600
        INC HL                      ; 063F  23
        DJNZ MF_ZERO                ; 0640  10FB
        PUSH HL                     ; 0642  E5
        LD C,2Ch                    ; 0643  0E2C        BDOS 2Ch: idő olvasása; BDOS 2Ch: idő, a könyvtár formátumára alakítva
        CALL BDOS                   ; 0645  CD0500
        SLA L                       ; 0648  CB25
        SLA L                       ; 064A  CB25
        ADD HL,HL                   ; 064C  29
        ADD HL,HL                   ; 064D  29
        ADD HL,HL                   ; 064E  29
        SRL D                       ; 064F  CB3A
        LD A,L                      ; 0651  7D
        ADD A,D                     ; 0652  82
        LD B,H                      ; 0653  44
        POP HL                      ; 0654  E1
        LD (HL),A                   ; 0655  77
        INC HL                      ; 0656  23
        LD (HL),B                   ; 0657  70
        INC HL                      ; 0658  23
        PUSH HL                     ; 0659  E5
        LD C,2Ah                    ; 065A  0E2A        BDOS 2Ah: dátum olvasása
        CALL BDOS                   ; 065C  CD0500      BDOS 2Ah: dátum
        LD BC,07BCh                 ; 065F  01BC07      1980 levonása
        OR A                        ; 0662  B7
        SBC HL,BC                   ; 0663  ED42
        LD A,D                      ; 0665  7A
        RRA                         ; 0666  1F
        RRA                         ; 0667  1F
        RRA                         ; 0668  1F
        RRA                         ; 0669  1F
        RL L                        ; 066A  CB15
        ADD A,E                     ; 066C  83
        LD B,L                      ; 066D  45
        POP HL                      ; 066E  E1
        LD (HL),A                   ; 066F  77
        INC HL                      ; 0670  23
        LD (HL),B                   ; 0671  70
        INC HL                      ; 0672  23
        POP DE                      ; 0673  D1
        LD (HL),E                   ; 0674  73
        INC HL                      ; 0675  23
        LD (HL),D                   ; 0676  72
        INC HL                      ; 0677  23
        PUSH HL                     ; 0678  E5
        LD BC,0FFFFh                ; 0679  01FFFF
MF_LEN:
        CALL NEXTCL                 ; 067C  CD0815      a lánc hossza
        INC BC                      ; 067F  03
        EX DE,HL                    ; 0680  EB
        JR Z,MF_LEN                 ; 0681  28F9
        LD (CHAINLEN),BC            ; 0683  ED436E16
        LD HL,(C_LOST)              ; 0687  2A8716
        OR A                        ; 068A  B7
        SBC HL,BC                   ; 068B  ED42
        LD (C_LOST),HL              ; 068D  228716
        LD HL,(C_REC)               ; 0690  2A8F16
        ADD HL,BC                   ; 0693  09
        LD (C_REC),HL               ; 0694  228F16
        LD HL,(N_REC)               ; 0697  2A8D16
        INC HL                      ; 069A  23
        LD (N_REC),HL               ; 069B  228D16
        LD H,B                      ; 069E  60
        LD L,C                      ; 069F  69
        LD A,(CLSHIFT)              ; 06A0  3A9417
        INC A                       ; 06A3  3C
        LD B,A                      ; 06A4  47
        XOR A                       ; 06A5  AF
MF_MUL:
        ADD HL,HL                   ; 06A6  29          a méret = lánchossz x alapegységméret
        ADC A,A                     ; 06A7  8F
        DJNZ MF_MUL                 ; 06A8  10FC
        EX DE,HL                    ; 06AA  EB
        POP HL                      ; 06AB  E1
        LD (HL),0                   ; 06AC  3600
        INC HL                      ; 06AE  23
        LD (HL),E                   ; 06AF  73
        INC HL                      ; 06B0  23
        LD (HL),D                   ; 06B1  72
        INC HL                      ; 06B2  23
        LD (HL),A                   ; 06B3  77
        CALL SETDIRTY               ; 06B4  CDE00F
        LD HL,NEWREC                ; 06B7  21CE06
        CALL PRTREC                 ; 06BA  CDE112
        LD A,1Eh                    ; 06BD  3E1E        1Eh üzenet: "recovered, size"
        CALL PRTDONE                ; 06BF  CD1414
        LD HL,(CHAINLEN)            ; 06C2  2A6E16
        XOR A                       ; 06C5  AF
        CALL PRTK                   ; 06C6  CD3813
        CALL CRLF                   ; 06C9  CD3114
        XOR A                       ; 06CC  AF
        RET                         ; 06CD  C9

; Útvonal-rekord az új fájl kiírásához
NEWREC:
        DS 5,0                      ; 06CE
NEWNAME:
        DB "FILE000"                ; 06D3
NEWDIGIT:
        DB "0CHK"                   ; 06DA

;---------------------------------------------------------------------------
; Az első szabad (00h vagy E5h) bejegyzés helyének megjegyzése
;---------------------------------------------------------------------------
KEEPFREE:
        LD A,(GOTFREE)              ; 06DE  3A7016
        OR A                        ; 06E1  B7
        RET NZ                      ; 06E2  C0
        LD A,(HL)                   ; 06E3  7E
        OR A                        ; 06E4  B7
        JR Z,KF_1                   ; 06E5  2803
        CP 0E5h                     ; 06E7  FEE5
        RET NZ                      ; 06E9  C0
KF_1:
        LD A,0FFh                   ; 06EA  3EFF
        LD (GOTFREE),A              ; 06EC  327016
        PUSH HL                     ; 06EF  E5
        PUSH DE                     ; 06F0  D5
        PUSH BC                     ; 06F1  C5
        LD HL,DIRPOS                ; 06F2  21A717
        LD DE,FREEPOS               ; 06F5  11B517
        LD BC,0Eh                   ; 06F8  010E00
        LDIR                        ; 06FB  EDB0
        POP BC                      ; 06FD  C1
        POP DE                      ; 06FE  D1
        POP HL                      ; 06FF  E1
        RET                         ; 0700  C9

;---------------------------------------------------------------------------
; A FAT VISSZACSOMAGOLÁSA ÉS KIÍRÁSA minden példányba (a kiírást a FLUSH csak /F-fel végzi el)
;---------------------------------------------------------------------------
WRITEFAT:
        LD DE,(FATSTART)            ; 0701  ED5B9517
        LD BC,0                     ; 0705  010000
        EXX                         ; 0708  D9
        LD HL,(FAT1TAB)             ; 0709  2A6016
        LD BC,(MAXCL)               ; 070C  ED4B9F17
WF_1:
        LD A,(HL)                   ; 0710  7E
        CALL PUTNIB                 ; 0711  CD3507
        LD A,(HL)                   ; 0714  7E
        RLCA                        ; 0715  07
        RLCA                        ; 0716  07
        RLCA                        ; 0717  07
        RLCA                        ; 0718  07
        CALL PUTNIB                 ; 0719  CD3507
        INC HL                      ; 071C  23
        LD A,(HL)                   ; 071D  7E
        CALL PUTNIB                 ; 071E  CD3507
        INC HL                      ; 0721  23
        DEC BC                      ; 0722  0B
        LD A,B                      ; 0723  78
        OR C                        ; 0724  B1
        JR NZ,WF_1                  ; 0725  20E9
WF_PAD:
        EXX                         ; 0727  D9          az utolsó szektor kitöltése
        LD A,B                      ; 0728  78
        OR C                        ; 0729  B1
        JP Z,NOP_RET                ; 072A  CAC317
        EXX                         ; 072D  D9
        LD A,0Fh                    ; 072E  3E0F
        CALL PUTNIB                 ; 0730  CD3507
        JR WF_PAD                   ; 0733  18F2

;---------------------------------------------------------------------------
; Következő 4 bit a FAT-ba
;---------------------------------------------------------------------------
PUTNIB:
        PUSH AF                     ; 0735  F5
        EXX                         ; 0736  D9
        LD A,B                      ; 0737  78
        OR C                        ; 0738  B1
        JR NZ,PNB_1                 ; 0739  200A
        CALL GETFATBUF              ; 073B  CD4C0F
        CALL SETDIRTY               ; 073E  CDE00F
        INC DE                      ; 0741  13
        LD BC,0400h                 ; 0742  010004
PNB_1:
        POP AF                      ; 0745  F1
        RRD                         ; 0746  ED67
        BIT 0,C                     ; 0748  CB41
        JR Z,PNB_2                  ; 074A  2801
        INC HL                      ; 074C  23
PNB_2:
        DEC BC                      ; 074D  0B
        EXX                         ; 074E  D9
        RET                         ; 074F  C9

;---------------------------------------------------------------------------
; KERESZTBE LÁNCOLT FÁJLOK LISTÁJA
;---------------------------------------------------------------------------
CROSSREP:
        LD HL,STATE                 ; 0750  215D16
        BIT 3,(HL)                  ; 0753  CB5E
        RET Z                       ; 0755  C8
        RES 4,(HL)                  ; 0756  CBA6        kevés memóriánál nincsenek meg a nevek
        SET 5,(HL)                  ; 0758  CBEE        23h üzenet: "Cross linked files exist."
        BIT 2,(HL)                  ; 075A  CB56
        LD A,23h                    ; 075C  3E23
        JP NZ,PRTMSG                ; 075E  C22514
CR_1:
        LD HL,(CURREC)              ; 0761  2A6A16      minden útvonal-rekordra
        LD DE,(MEMEND)              ; 0764  ED5B6816
        OR A                        ; 0768  B7
        SBC HL,DE                   ; 0769  ED52
        RET Z                       ; 076B  C8
        LD HL,(CURREC)              ; 076C  2A6A16
        BIT 3,(HL)                  ; 076F  CB5E
        JR NZ,CR_NEXT               ; 0771  2024
        INC HL                      ; 0773  23
        LD E,(HL)                   ; 0774  5E
        INC HL                      ; 0775  23
        LD D,(HL)                   ; 0776  56
CR_2:
        CALL NEXTCL                 ; 0777  CD0815
        JR NZ,CR_NEXT               ; 077A  201B
        BIT 6,A                     ; 077C  CB77
        EX DE,HL                    ; 077E  EB
        JR Z,CR_2                   ; 077F  28F6
        PUSH HL                     ; 0781  E5
        CALL PRTPATH                ; 0782  CDD412
        CALL CRLF                   ; 0785  CD3114      24h üzenet: "Is cross linked at cluster"
        LD A,24h                    ; 0788  3E24
        CALL PRTMSG                 ; 078A  CD2514
        POP HL                      ; 078D  E1
        XOR A                       ; 078E  AF
        CALL PRTNUM                 ; 078F  CD8713
        LD A,25h                    ; 0792  3E25
        CALL PRTMSG                 ; 0794  CD2514
CR_NEXT:
        LD HL,(CURREC)              ; 0797  2A6A16
        LD DE,0010h                 ; 079A  111000
        ADD HL,DE                   ; 079D  19
        LD (CURREC),HL              ; 079E  226A16
        JR CR_1                     ; 07A1  18BE

;---------------------------------------------------------------------------
; ÖSSZESÍTÉS a REPTAB táblázat alapján
;---------------------------------------------------------------------------
REPORT:
        CALL FLUSH                  ; 07A3  CDE90F
        CALL CRLF                   ; 07A6  CD3114
        LD HL,(MAXCL)               ; 07A9  2A9F17      az alapegységek valódi száma
        DEC HL                      ; 07AC  2B
        DEC HL                      ; 07AD  2B
        LD (MAXCL),HL               ; 07AE  229F17
        LD IX,REPTAB                ; 07B1  DD212108
RP_1:
        BIT 7,(IX)                  ; 07B5  DDCB007E
        RET NZ                      ; 07B9  C0
        LD L,(IX+01h)               ; 07BA  DD6E01
        LD H,(IX+02h)               ; 07BD  DD6602
        LD E,(IX+04h)               ; 07C0  DD5E04
        LD D,(IX+05h)               ; 07C3  DD5605
        LD A,D                      ; 07C6  7A
        OR E                        ; 07C7  B3
        JR Z,RP_NOCNT               ; 07C8  280A
        EX DE,HL                    ; 07CA  EB
        LD A,(HL)                   ; 07CB  7E
        INC HL                      ; 07CC  23
        OR (HL)                     ; 07CD  B6
        DEC HL                      ; 07CE  2B
        EX DE,HL                    ; 07CF  EB
        JR Z,RP_NEXT                ; 07D0  2848
        JR RP_PRT                   ; 07D2  180C
RP_NOCNT:
        BIT 0,(IX)                  ; 07D4  DDCB0046    nincs darabszám: 0 értéket csak bit 0 = 1 esetén írunk ki
        JR NZ,RP_PRT                ; 07D8  2006
        LD A,(HL)                   ; 07DA  7E
        INC HL                      ; 07DB  23
        OR (HL)                     ; 07DC  B6
        DEC HL                      ; 07DD  2B
        JR Z,RP_NEXT                ; 07DE  283A
RP_PRT:
        LD A,(HL)                   ; 07E0  7E
        INC HL                      ; 07E1  23
        LD H,(HL)                   ; 07E2  66
        LD L,A                      ; 07E3  6F
        LD A,20h                    ; 07E4  3E20
        CALL PRTK                   ; 07E6  CD3813      méret K-ban
        LD A,(IX+03h)               ; 07E9  DD7E03
        BIT 1,(IX)                  ; 07EC  DDCB004E
        JR Z,RP_MSG                 ; 07F0  2808
        LD HL,OPTF                  ; 07F2  215C16
        BIT 0,(HL)                  ; 07F5  CB46
        JR NZ,RP_MSG                ; 07F7  2001
        INC A                       ; 07F9  3C
RP_MSG:
        OR A                        ; 07FA  B7
        CALL NZ,PRTMSG              ; 07FB  C42514
        EX DE,HL                    ; 07FE  EB
        LD A,H                      ; 07FF  7C
        OR L                        ; 0800  B5
        LD A,(HL)                   ; 0801  7E
        INC HL                      ; 0802  23
        LD H,(HL)                   ; 0803  66
        LD L,A                      ; 0804  6F
        PUSH HL                     ; 0805  E5
        LD A,0                      ; 0806  3E00        darabszám
        CALL NZ,PRTNUM              ; 0808  C48713
        LD A,(IX+06h)               ; 080B  DD7E06
        OR A                        ; 080E  B7
        CALL NZ,PRTMSG              ; 080F  C42514
        LD A,(IX+07h)               ; 0812  DD7E07
        OR A                        ; 0815  B7
        POP HL                      ; 0816  E1
        CALL NZ,PRTPLUR             ; 0817  C41D14      egyes vagy többes számú szöveg
RP_NEXT:
        LD DE,8                     ; 081A  110800
        ADD IX,DE                   ; 081D  DD19
        JR RP_1                     ; 081F  1894

;---------------------------------------------------------------------------
; ÖSSZESÍTŐ TÁBLÁZAT, 8 bájtos elemek
; +0 jelzők (bit 7 vége, bit 0 nullát is kiír, bit 1 "would be" változat /F nélkül), +1 alapegységszám címe,
; +3 üzenet, +4 darabszám címe, +6 üzenet, +7 egyes/többes számú üzenet
;---------------------------------------------------------------------------
REPTAB:
        DB 00h,9Fh,17h,00h,00h,00h,"&"; 0821              összes hely
        DB 00h                      ; 0828
        DB 00h,81h,16h,00h,00h,00h,"."; 0829              hibás alapegységek
        DB 00h                      ; 0830
        DB 00h,83h,16h,00h,00h,00h,"/"; 0831              fenntartott alapegységek
        DB 00h                      ; 0838
        DB 02h,8Bh,16h,"("          ; 0839              felszabadított hely
        DS 4,0                      ; 083D
        DB 06h,8Fh,16h,"*",8Dh,16h,00h,"0"; 0841              helyreállított fájlok
        DB 02h,87h,16h,","          ; 0849              még mindig elveszett
        DS 4,0                      ; 084D
        DB 00h,7Fh,16h,"*}",16h,00h,"2"; 0851              felhasználói fájlok
        DB 00h,"w",16h,"*u",16h,00h,"4"; 0859              rendszerfájlok
        DB 00h,"{",16h,"*y",16h,00h,"6"; 0861              rejtett fájlok
        DB 00h,"s",16h,"*q",16h,00h,"8"; 0869              könyvtárak
        DB 01h,89h,16h,00h,00h,00h,"'"; 0871              szabad hely
        DB 00h                      ; 0878
REPEND:
        DB 80h                      ; 0879              a táblázat vége

; ÜZENETTÁBLA: hossz, azonosító, szöveg, 0. Lezárás: FFh
MSGTAB:
        DB 2,01h                    ; 087A
        DB "Yy",0                   ; 087C
        DB 2,02h                    ; 087F
        DB "Nn",0                   ; 0881
        DB 18,03h                   ; 0884
        DB "Error reading FAT ",0   ; 0886
        DB 18,04h                   ; 0899
        DB "Error writing FAT ",0   ; 089B
        DB 3,05h                    ; 08AE
        DB ".",0Dh,0Ah,0            ; 08B0
        DB 43,06h                   ; 08B4
        DB "Memory shortage, cannot store path names.",0Dh,0Ah,0; 08B6
        DB 41,07h                   ; 08E2
        DB 0Dh,0Ah,"Errors found but /F option not given.",0Dh,0Ah,0; 08E4
        DB 29,08h                   ; 090E
        DB "Disk will not be corrected.",0Dh,0Ah,0; 0910
        DB 15,09h                   ; 092E
        DB " (unknown path)",0      ; 0930
        DB 45,0Ah                   ; 0940
        DB "   Invalid sub-directory converted to file.",0Dh,0Ah,0; 0942
        DB 54,0Bh                   ; 0970
        DB "   Invalid sub-directory would be converted to file.",0Dh,0Ah,0; 0972
        DB 37,0Ch                   ; 09A9
        DB "   Invalid sub-directory corrected.",0Dh,0Ah,0; 09AB
        DB 46,0Dh                   ; 09D1
        DB "   Invalid sub-directory would be corrected.",0Dh,0Ah,0; 09D3
        DB 42,0Eh                   ; 0A02
        DB "   Volume name in sub-directory deleted.",0Dh,0Ah,0; 0A04
        DB 51,0Fh                   ; 0A2F
        DB "   Volume name in sub-directory would be deleted.",0Dh,0Ah,0; 0A31
        DB 35,10h                   ; 0A65
        DB "   Duplicate volume name deleted.",0Dh,0Ah,0; 0A67
        DB 44,11h                   ; 0A8B
        DB "   Duplicate volume name would be deleted.",0Dh,0Ah,0; 0A8D
        DB 54,12h                   ; 0ABA
        DB "   First cluster number is invalid, entry truncated.",0Dh,0Ah,0; 0ABC
        DB 63,13h                   ; 0AF3
        DB "   First cluster number is invalid, entry would be truncated.",0Dh,0Ah,0; 0AF5
        DB 47,14h                   ; 0B35
        DB "   Contains invalid cluster, entry truncated.",0Dh,0Ah,0; 0B37
        DB 56,15h                   ; 0B67
        DB "   Contains invalid cluster, entry would be truncated.",0Dh,0Ah,0; 0B69
        DB 42,16h                   ; 0BA2
        DB "   Allocation error, file size adjusted.",0Dh,0Ah,0; 0BA4
        DB 51,17h                   ; 0BCF
        DB "   Allocation error, file size would be adjusted.",0Dh,0Ah,0; 0BD1
        DB 23,18h                   ; 0C05
        DB " lost cluster found in ",0; 0C07
        DB 24,19h                   ; 0C1F
        DB " lost clusters found in ",0; 0C21
        DB 9,1Ah                    ; 0C3A
        DB " chain.",0Dh,0Ah,0      ; 0C3C
        DB 10,1Bh                   ; 0C46
        DB " chains.",0Dh,0Ah,0     ; 0C48
        DB 36,1Ch                   ; 0C53
        DB "Convert lost chain to a file (Y/N)? ",0; 0C55
        DB 36,1Dh                   ; 0C7A
        DB "Convert lost chains to files (Y/N)? ",0; 0C7C
        DB 17,1Eh                   ; 0CA1
        DB " recovered, size ",0    ; 0CA3
        DB 26,1Fh                   ; 0CB5
        DB " would be recovered, size ",0; 0CB7
        DB 46,20h                   ; 0CD2
        DB "Root directory full, cannot recover remaining ",0; 0CD4
        DB 7,21h                    ; 0D03
        DB "file.",0Dh,0Ah,0        ; 0D05
        DB 8,22h                    ; 0D0D
        DB "files.",0Dh,0Ah,0       ; 0D0F
        DB 29,23h                   ; 0D18
        DB 0Dh,0Ah,"Cross linked files exist.",0Dh,0Ah,0; 0D1A
        DB 30,24h                   ; 0D38
        DB "   Is cross linked at cluster ",0; 0D3A
        DB 3,25h                    ; 0D59
        DB ".",0Dh,0Ah,0            ; 0D5B
        DB 19,26h                   ; 0D5F
        DB " total disk space",0Dh,0Ah,0; 0D61
        DB 23,27h                   ; 0D75
        DB " available disk space",0Dh,0Ah,0; 0D77
        DB 19,28h                   ; 0D8F
        DB " disk space freed",0Dh,0Ah,0; 0D91
        DB 28,29h                   ; 0DA5
        DB " disk space would be freed",0Dh,0Ah,0; 0DA7
        DB 4,2Ah                    ; 0DC4
        DB " in ",0                 ; 0DC6
        DB 13,2Bh                   ; 0DCB
        DB " would be in ",0        ; 0DCD
        DB 25,2Ch                   ; 0DDB
        DB " still in lost clusters",0Dh,0Ah,0; 0DDD
        DB 34,2Dh                   ; 0DF7
        DB " would still be in lost clusters",0Dh,0Ah,0; 0DF9
        DB 18,2Eh                   ; 0E1C
        DB " in bad clusters",0Dh,0Ah,0; 0E1E
        DB 23,2Fh                   ; 0E31
        DB " in reserved clusters",0Dh,0Ah,0; 0E33
        DB 17,30h                   ; 0E4B
        DB " recovered file",0Dh,0Ah,0; 0E4D
        DB 18,31h                   ; 0E5F
        DB " recovered files",0Dh,0Ah,0; 0E61
        DB 12,32h                   ; 0E74
        DB " user file",0Dh,0Ah,0   ; 0E76
        DB 13,33h                   ; 0E83
        DB " user files",0Dh,0Ah,0  ; 0E85
        DB 14,34h                   ; 0E93
        DB " system file",0Dh,0Ah,0 ; 0E95
        DB 15,35h                   ; 0EA4
        DB " system files",0Dh,0Ah,0; 0EA6
        DB 14,36h                   ; 0EB6
        DB " hidden file",0Dh,0Ah,0 ; 0EB8
        DB 15,37h                   ; 0EC7
        DB " hidden files",0Dh,0Ah,0; 0EC9
        DB 12,38h                   ; 0ED9
        DB " directory",0Dh,0Ah,0   ; 0EDB
        DB 14,39h                   ; 0EE8
        DB " directories",0Dh,0Ah,0 ; 0EEA
        DB 0FFh                     ; 0EF9              lezárás

;---------------------------------------------------------------------------
; Az A sorszámú üzenet címe HL-be
;---------------------------------------------------------------------------
FINDMSG:
        PUSH BC                     ; 0EFA  C5
        LD HL,MSGTAB                ; 0EFB  217A08
        LD BC,0                     ; 0EFE  010000
FM_1:
        ADD HL,BC                   ; 0F01  09
        LD C,(HL)                   ; 0F02  4E
        INC C                       ; 0F03  0C
        SCF                         ; 0F04  37
        JR Z,FM_2                   ; 0F05  2805
        INC HL                      ; 0F07  23
        CP (HL)                     ; 0F08  BE
        INC HL                      ; 0F09  23
        JR NZ,FM_1                  ; 0F0A  20F5
FM_2:
        POP BC                      ; 0F0C  C1
        RET                         ; 0F0D  C9

;---------------------------------------------------------------------------
; Nagybetűsítés az ékezetes betűkkel (90h-98h) együtt
;---------------------------------------------------------------------------
UPCASE:
        CP 61h                      ; 0F0E  FE61
        RET C                       ; 0F10  D8
        CP 7Bh                      ; 0F11  FE7B
        JR C,L0F1E                  ; 0F13  3809
        CP 90h                      ; 0F15  FE90
        RET C                       ; 0F17  D8
        CP 99h                      ; 0F18  FE99
        RET NC                      ; 0F1A  D0
        SUB 10h                     ; 0F1B  D610
        RET                         ; 0F1D  C9
L0F1E:
        SUB 20h                     ; 0F1E  D620
        RET                         ; 0F20  C9

;---------------------------------------------------------------------------
; FISH-HÍVÁS, A = funkció. A funkciószám és a hibakód az utasításokba íródik be.
; .ABORT és .STOP hibánál kilép.
;---------------------------------------------------------------------------
DOFISH:
        PUSH IY                     ; 0F21  FDE5
        PUSH IX                     ; 0F23  DDE5
        LD (V0F2E),A                ; 0F25  322E0F
        LD A,80h                    ; 0F28  3E80
        CALL SETFLAG                ; 0F2A  CD4514
FISHOP:
        LD A,0                      ; 0F2D  3E00        a funkciószám helye a 095Bh címen
        CALL FISH                   ; 0F2F  CD0800
        LD (V0F3F),A                ; 0F32  323F0F
        POP IX                      ; 0F35  DDE1
        POP IY                      ; 0F37  FDE1
        LD A,80h                    ; 0F39  3E80
        CALL CLRFLAG                ; 0F3B  CD4D14
FISHRES:
        LD A,0                      ; 0F3E  3E00        a hibakód helye a 096Ch címen
        CP 0ADh                     ; 0F40  FEAD
        JP Z,EXIT                   ; 0F42  CA6301
        CP 0F5h                     ; 0F45  FEF5
        JP Z,EXIT                   ; 0F47  CA6301
        OR A                        ; 0F4A  B7
        RET                         ; 0F4B  C9

;---------------------------------------------------------------------------
; Puffer a FAT írásához; minden példányba ki kell írni
;---------------------------------------------------------------------------
GETFATBUF:
        CALL NEWBUF                 ; 0F4C  CDCD0F
        LD A,(BUFFLAG)              ; 0F4F  3A6A10
        SET 1,A                     ; 0F52  CBCF
        LD (BUFFLAG),A              ; 0F54  326A10
        RET                         ; 0F57  C9

;---------------------------------------------------------------------------
; FAT-SZEKTOR OLVASÁSA; hiba esetén a következő példányból
;---------------------------------------------------------------------------
READFAT:
        PUSH DE                     ; 0F58  D5
        LD C,0                      ; 0F59  0E00
RFT_1:
        LD HL,ERRMODE               ; 0F5B  215B16
        SET 0,(HL)                  ; 0F5E  CBC6
        RES 1,(HL)                  ; 0F60  CB8E
        PUSH BC                     ; 0F62  C5
        CALL READSEC                ; 0F63  CDA20F
        POP BC                      ; 0F66  C1
        LD A,(ERRMODE)              ; 0F67  3A5B16
        BIT 1,A                     ; 0F6A  CB4F
        JR Z,RFT_OK                 ; 0F6C  282E
        BIT 4,A                     ; 0F6E  CB67
        SET 4,A                     ; 0F70  CBE7
        CALL Z,CRLF                 ; 0F72  CC3114
        LD A,3                      ; 0F75  3E03
        CALL PRTMSG                 ; 0F77  CD2514
        INC C                       ; 0F7A  0C
        LD A,C                      ; 0F7B  79
        CALL PRTBYTE                ; 0F7C  CD7813
        LD A,5                      ; 0F7F  3E05
        CALL PRTMSG                 ; 0F81  CD2514
        LD A,(NFATS)                ; 0F84  3A9717
        CP C                        ; 0F87  B9
        JR Z,RFT_ALL                ; 0F88  280A
        LD A,(FATSECS)              ; 0F8A  3A9A17
        LD L,A                      ; 0F8D  6F
        LD H,0                      ; 0F8E  2600
        ADD HL,DE                   ; 0F90  19
        EX DE,HL                    ; 0F91  EB
        JR RFT_1                    ; 0F92  18C7
RFT_ALL:
        POP DE                      ; 0F94  D1          egyik példány sem olvasható: a hibakezelő kérdezzen
        LD HL,ERRMODE               ; 0F95  215B16
        SET 2,(HL)                  ; 0F98  CBD6
        JR READFAT                  ; 0F9A  18BC
RFT_OK:
        POP DE                      ; 0F9C  D1
        XOR A                       ; 0F9D  AF
        LD (ERRMODE),A              ; 0F9E  325B16
        RET                         ; 0FA1  C9

;---------------------------------------------------------------------------
; SZEKTOR OLVASÁSA (DE), ha még nincs a pufferben
;---------------------------------------------------------------------------
READSEC:
        LD HL,(BUFSECT)             ; 0FA2  2A6810
        XOR A                       ; 0FA5  AF
        SBC HL,DE                   ; 0FA6  ED52
        JR Z,RS_RET                 ; 0FA8  281F
        CALL FLUSH                  ; 0FAA  CDE90F
        PUSH IX                     ; 0FAD  DDE5
        PUSH DE                     ; 0FAF  D5
        LD (BUFSECT),DE             ; 0FB0  ED536810
        LD IX,SECBUF                ; 0FB4  DD216B10
        LD A,(DRIVE)                ; 0FB8  3A5F16
        LD L,A                      ; 0FBB  6F
        LD H,1                      ; 0FBC  2601
        LD A,12h                    ; 0FBE  3E12        FISH 12h: abszolút szektorolvasás
        CALL DOFISH                 ; 0FC0  CD210F
        JP NZ,EXIT                  ; 0FC3  C26301
        POP DE                      ; 0FC6  D1
        POP IX                      ; 0FC7  DDE1
RS_RET:
        LD HL,SECBUF                ; 0FC9  216B10
        RET                         ; 0FCC  C9
NEWBUF:
        LD HL,(BUFSECT)             ; 0FCD  2A6810
        XOR A                       ; 0FD0  AF
        SBC HL,DE                   ; 0FD1  ED52
        JR Z,L0FDC                  ; 0FD3  2807
        CALL FLUSH                  ; 0FD5  CDE90F
        LD (BUFSECT),DE             ; 0FD8  ED536810
L0FDC:
        LD HL,SECBUF                ; 0FDC  216B10
        RET                         ; 0FDF  C9

;---------------------------------------------------------------------------
; A szektorpuffer megváltozott
;---------------------------------------------------------------------------
SETDIRTY:
        LD A,(BUFFLAG)              ; 0FE0  3A6A10
        SET 0,A                     ; 0FE3  CBC7
        LD (BUFFLAG),A              ; 0FE5  326A10
        RET                         ; 0FE8  C9

;---------------------------------------------------------------------------
; A SZEKTORPUFFER KIÍRÁSA; FAT-szektornál minden példányba
;---------------------------------------------------------------------------
FLUSH:
        LD A,(BUFFLAG)              ; 0FE9  3A6A10
        BIT 0,A                     ; 0FEC  CB47
        RET Z                       ; 0FEE  C8
        RES 0,A                     ; 0FEF  CB87
        LD (BUFFLAG),A              ; 0FF1  326A10      /F nélkül semmit nem írunk a lemezre
        LD HL,OPTF                  ; 0FF4  215C16
        BIT 0,(HL)                  ; 0FF7  CB46
        RET Z                       ; 0FF9  C8
        PUSH IX                     ; 0FFA  DDE5
        PUSH DE                     ; 0FFC  D5
        LD B,0                      ; 0FFD  0600
        BIT 1,A                     ; 0FFF  CB4F
        JR Z,FL_1                   ; 1001  2802
        SET 0,B                     ; 1003  CBC0
FL_1:
        LD C,0                      ; 1005  0E00
        LD DE,(BUFSECT)             ; 1007  ED5B6810
FL_2:
        LD A,B                      ; 100B  78
        LD (ERRMODE),A              ; 100C  325B16
        LD IX,SECBUF                ; 100F  DD216B10
        LD A,(DRIVE)                ; 1013  3A5F16
        LD L,A                      ; 1016  6F
        LD H,1                      ; 1017  2601
        LD A,13h                    ; 1019  3E13        FISH 13h: abszolút szektorírás
        PUSH DE                     ; 101B  D5
        PUSH BC                     ; 101C  C5
        CALL DOFISH                 ; 101D  CD210F
        JP NZ,EXIT                  ; 1020  C26301
        POP BC                      ; 1023  C1
        POP DE                      ; 1024  D1
        LD A,(ERRMODE)              ; 1025  3A5B16
        BIT 0,A                     ; 1028  CB47
        JR Z,L1060                  ; 102A  2834
        INC C                       ; 102C  0C
        BIT 1,A                     ; 102D  CB4F
        JR Z,FL_OK                  ; 102F  2817
        BIT 4,B                     ; 1031  CB60
        SET 4,B                     ; 1033  CBE0
        CALL Z,CRLF                 ; 1035  CC3114
        LD A,4                      ; 1038  3E04
        CALL PRTMSG                 ; 103A  CD2514
        LD A,C                      ; 103D  79
        CALL PRTBYTE                ; 103E  CD7813
        LD A,5                      ; 1041  3E05
        CALL PRTMSG                 ; 1043  CD2514
        JR FL_NEXT                  ; 1046  1802
FL_OK:
        SET 3,B                     ; 1048  CBD8
FL_NEXT:
        RES 2,B                     ; 104A  CB90
        LD A,(FATSECS)              ; 104C  3A9A17
        LD L,A                      ; 104F  6F
        LD H,0                      ; 1050  2600
        ADD HL,DE                   ; 1052  19
        EX DE,HL                    ; 1053  EB
        LD A,(NFATS)                ; 1054  3A9717
        CP C                        ; 1057  B9
        JR NZ,FL_2                  ; 1058  20B1
        BIT 3,B                     ; 105A  CB58
        SET 2,B                     ; 105C  CBD0
        JR Z,FL_1                   ; 105E  28A5
L1060:
        POP DE                      ; 1060  D1
        POP IX                      ; 1061  DDE1
        XOR A                       ; 1063  AF
        LD (ERRMODE),A              ; 1064  325B16
        RET                         ; 1067  C9
BUFSECT:
        DB 00h                      ; 1068              a pufferben lévő szektor száma
        DB 00h                      ; 1069
BUFFLAG:
        DB 00h                      ; 106A              bit 0: megváltozott, bit 1: FAT-szektor

; Szektorpuffer, 512 bájt
SECBUF:
        DS 512,0                    ; 106B

;---------------------------------------------------------------------------
; IGEN/NEM KÉRDÉS. ZF=1 igen, ZF=0 nem, CF=1 más billentyű
;---------------------------------------------------------------------------
ASKYN:
        CALL GETKEY                 ; 126B  CD8312
        LD A,2                      ; 126E  3E02
        CALL INMSG                  ; 1270  CD7712
        DEC A                       ; 1273  3D
        RET NC                      ; 1274  D0
        LD A,1                      ; 1275  3E01

;---------------------------------------------------------------------------
; Benne van-e a B karakter az A számú üzenetben?
;---------------------------------------------------------------------------
INMSG:
        CALL FINDMSG                ; 1277  CDFA0E
IM_1:
        LD A,(HL)                   ; 127A  7E
        INC HL                      ; 127B  23
        OR A                        ; 127C  B7
        SCF                         ; 127D  37
        RET Z                       ; 127E  C8
        SUB B                       ; 127F  90
        JR NZ,IM_1                  ; 1280  20F8
        RET                         ; 1282  C9

;---------------------------------------------------------------------------
; A billentyűpuffer kiürítése, majd egy gomb beolvasása és kiírása
;---------------------------------------------------------------------------
GETKEY:
        LD C,0Bh                    ; 1283  0E0B        BDOS 0Bh: konzolállapot
        CALL BDOS                   ; 1285  CD0500
        PUSH AF                     ; 1288  F5
        LD C,8                      ; 1289  0E08        BDOS 08h: gomb visszhang nélkül
        CALL BDOS                   ; 128B  CD0500
        LD B,A                      ; 128E  47
        POP AF                      ; 128F  F1
        JR NZ,GETKEY                ; 1290  20F1
        LD A,B                      ; 1292  78
        CP 20h                      ; 1293  FE20
        CALL NC,PUTC                ; 1295  D43814
        JP CRLF                     ; 1298  C33114

;---------------------------------------------------------------------------
; Fejléc, üzenet (A) és szükség esetén figyelmeztetés
;---------------------------------------------------------------------------
HEADMSG:
        CALL WARNONCE               ; 129B  CDA912
        JP NZ,PRTMSG                ; 129E  C22514
        RET                         ; 12A1  C9

;---------------------------------------------------------------------------
; HIBA KIÍRÁSA: a fájl útvonala, majd az üzenet (A)
;---------------------------------------------------------------------------
ERRMSG:
        CALL WARNONCE               ; 12A2  CDA912
        JP NZ,PRTDONE               ; 12A5  C21414
        RET                         ; 12A8  C9

;---------------------------------------------------------------------------
; Az első hibánál /F nélkül: "Errors found but /F option not given..."
;---------------------------------------------------------------------------
WARNONCE:
        PUSH AF                     ; 12A9  F5
        LD HL,STATE                 ; 12AA  215D16
        BIT 1,(HL)                  ; 12AD  CB4E
        SET 1,(HL)                  ; 12AF  CBCE
        JR NZ,WO_1                  ; 12B1  2015
        BIT 5,(HL)                  ; 12B3  CB6E
        JR NZ,WO_1                  ; 12B5  2011
        LD HL,OPTF                  ; 12B7  215C16
        BIT 0,(HL)                  ; 12BA  CB46
        JR NZ,WO_1                  ; 12BC  200A
        LD A,7                      ; 12BE  3E07
        CALL PRTMSG                 ; 12C0  CD2514
        LD A,8                      ; 12C3  3E08
        CALL PRTMSG                 ; 12C5  CD2514
WO_1:
        POP AF                      ; 12C8  F1
        OR A                        ; 12C9  B7
        RET Z                       ; 12CA  C8
        PUSH AF                     ; 12CB  F5
        CALL PRTPATH                ; 12CC  CDD412
        CALL CRLF                   ; 12CF  CD3114
        POP AF                      ; 12D2  F1
        RET                         ; 12D3  C9

;---------------------------------------------------------------------------
; Az aktuális fájl teljes útvonalának kiírása
;---------------------------------------------------------------------------
PRTPATH:
        LD HL,STATE                 ; 12D4  215D16
        BIT 4,(HL)                  ; 12D7  CB66
        SET 4,(HL)                  ; 12D9  CBE6
        CALL Z,CRLF                 ; 12DB  CC3114
        LD HL,(CURREC)              ; 12DE  2A6A16

;---------------------------------------------------------------------------
; Egy útvonal-rekord kiírása; a szülőkre önmagát hívja
;---------------------------------------------------------------------------
PRTREC:
        PUSH DE                     ; 12E1  D5
        PUSH BC                     ; 12E2  C5
        LD C,(HL)                   ; 12E3  4E
        INC HL                      ; 12E4  23
        INC HL                      ; 12E5  23
        INC HL                      ; 12E6  23
        LD E,(HL)                   ; 12E7  5E
        INC HL                      ; 12E8  23
        LD D,(HL)                   ; 12E9  56
        INC HL                      ; 12EA  23
        EX DE,HL                    ; 12EB  EB
        LD A,H                      ; 12EC  7C
        OR L                        ; 12ED  B5
        JR Z,PR_SEP                 ; 12EE  280A
        LD A,(STATE)                ; 12F0  3A5D16
        BIT 2,A                     ; 12F3  CB57
        JR NZ,PR_NAME               ; 12F5  2009
        CALL PRTREC                 ; 12F7  CDE112
PR_SEP:
        LD A,5Ch                    ; 12FA  3E5C        '\\'
        CALL PUTC                   ; 12FC  CD3814
        XOR A                       ; 12FF  AF
PR_NAME:
        PUSH AF                     ; 1300  F5
        LD B,0Bh                    ; 1301  060B
        LD A,(DE)                   ; 1303  1A
        CP 5                        ; 1304  FE05
        JR NZ,PR_1                  ; 1306  2002
        LD A,0E5h                   ; 1308  3EE5
PR_1:
        BIT 3,C                     ; 130A  CB59
        JR NZ,PR_VOL                ; 130C  201A
PR_2:
        CP 20h                      ; 130E  FE20
        CALL NZ,PUTC                ; 1310  C43814
        INC DE                      ; 1313  13
        LD A,B                      ; 1314  78
        CP 4                        ; 1315  FE04
        JR NZ,PR_3                  ; 1317  200A
        LD A,(DE)                   ; 1319  1A
        CP 20h                      ; 131A  FE20
        JR Z,PR_END                 ; 131C  2811
        LD A,2Eh                    ; 131E  3E2E
        CALL PUTC                   ; 1320  CD3814
PR_3:
        LD A,(DE)                   ; 1323  1A
        DJNZ PR_2                   ; 1324  10E8
        JR PR_END                   ; 1326  1807
PR_VOL:
        CALL PUTC                   ; 1328  CD3814      kötetnév: mind a 11 karakter
        INC DE                      ; 132B  13
        LD A,(DE)                   ; 132C  1A
        DJNZ PR_VOL                 ; 132D  10F9
PR_END:
        POP AF                      ; 132F  F1
        LD A,9                      ; 1330  3E09        9. üzenet: "(unknown path)"
        CALL NZ,PRTMSG              ; 1332  C42514
        POP BC                      ; 1335  C1
        POP DE                      ; 1336  D1
        RET                         ; 1337  C9

;---------------------------------------------------------------------------
; HL alapegység kiírása K-ban
;---------------------------------------------------------------------------
PRTK:
        PUSH BC                     ; 1338  C5
        PUSH DE                     ; 1339  D5
        LD C,A                      ; 133A  4F
        LD A,(CLSHIFT)              ; 133B  3A9417
        OR A                        ; 133E  B7
        JR Z,PK_2                   ; 133F  2807
        LD B,A                      ; 1341  47
        XOR A                       ; 1342  AF
PK_1:
        ADD HL,HL                   ; 1343  29
        ADC A,A                     ; 1344  8F
        DJNZ PK_1                   ; 1345  10FC
        INC B                       ; 1347  04
PK_2:
        PUSH AF                     ; 1348  F5
        SRL A                       ; 1349  CB3F
        RR H                        ; 134B  CB1C
        RR L                        ; 134D  CB1D
        PUSH AF                     ; 134F  F5
        LD E,A                      ; 1350  5F
        LD D,0                      ; 1351  1600
        LD A,C                      ; 1353  79
        CALL PRTNUM32               ; 1354  CD8A13
        POP AF                      ; 1357  F1
        LD HL,KTEXTS                ; 1358  216E13
        JR C,PK_4                   ; 135B  380A
        POP AF                      ; 135D  F1
        LD HL,1376h                 ; 135E  217613
        JR NZ,PK_3                  ; 1361  2003
        LD HL,1372h                 ; 1363  217213
PK_3:
        PUSH AF                     ; 1366  F5
PK_4:
        POP AF                      ; 1367  F1
        CALL PRTSTR                 ; 1368  CD2814
        POP DE                      ; 136B  D1
        POP BC                      ; 136C  C1
        RET                         ; 136D  C9

; ".5K", "K  " és "K"
KTEXTS:
        DB ".5K",00h,"K  ",00h,"K"  ; 136E
        DB 00h                      ; 1377

;---------------------------------------------------------------------------
; Az A szám kiírása tízes számrendszerben
;---------------------------------------------------------------------------
PRTBYTE:
        PUSH DE                     ; 1378  D5
        PUSH HL                     ; 1379  E5
        LD DE,0                     ; 137A  110000
        LD H,0                      ; 137D  2600
        LD L,A                      ; 137F  6F
        XOR A                       ; 1380  AF
        CALL PRTNUM32               ; 1381  CD8A13
        POP HL                      ; 1384  E1
        POP DE                      ; 1385  D1
        RET                         ; 1386  C9

;---------------------------------------------------------------------------
; HL kiírása tízes számrendszerben; A = a vezető nullák helyett írt karakter
;---------------------------------------------------------------------------
PRTNUM:
        LD DE,0                     ; 1387  110000

;---------------------------------------------------------------------------
; DE:HL (32 bit) kiírása tízes számrendszerben
;---------------------------------------------------------------------------
PRTNUM32:
        LD (NUMBUF),HL              ; 138A  22ED13
        LD (V13EF),DE               ; 138D  ED53EF13
        LD (LEADCH),A               ; 1391  32F113
        PUSH HL                     ; 1394  E5
        PUSH DE                     ; 1395  D5
        PUSH BC                     ; 1396  C5
        LD HL,POWERS                ; 1397  21CD13
        LD DE,NUMBUF                ; 139A  11ED13
P3_1:
        LD A,(HL)                   ; 139D  7E
        DEC A                       ; 139E  3D
        JR NZ,P3_2                  ; 139F  2005
        LD A,30h                    ; 13A1  3E30
        LD (LEADCH),A               ; 13A3  32F113
P3_2:
        LD C,0                      ; 13A6  0E00
P3_3:
        CALL SUB32                  ; 13A8  CD0314
        INC C                       ; 13AB  0C
        JR NC,P3_3                  ; 13AC  30FA
        CALL ADD32                  ; 13AE  CDF213
        DEC C                       ; 13B1  0D
        LD A,(LEADCH)               ; 13B2  3AF113
        JR Z,P3_4                   ; 13B5  2806
        LD A,30h                    ; 13B7  3E30
        LD (LEADCH),A               ; 13B9  32F113
        ADD A,C                     ; 13BC  81
P3_4:
        OR A                        ; 13BD  B7
        CALL NZ,PUTC                ; 13BE  C43814
        LD A,(HL)                   ; 13C1  7E
        DEC A                       ; 13C2  3D
        INC HL                      ; 13C3  23
        INC HL                      ; 13C4  23
        INC HL                      ; 13C5  23
        INC HL                      ; 13C6  23
        JR NZ,P3_1                  ; 13C7  20D4
        POP BC                      ; 13C9  C1
        POP DE                      ; 13CA  D1
        POP HL                      ; 13CB  E1
        RET                         ; 13CC  C9

; 32 bites 10-hatványok: 10 000 000 ... 1
POWERS:
        DB 80h,96h,98h,00h,"@B",0Fh,00h,0A0h,86h,01h,00h,10h,"'",00h,00h; 13CD
        DB 0E8h,03h,00h,00h,"d",00h,00h,00h,0Ah,00h,00h,00h,01h; 13DD
        DB 00h                      ; 13EA
        DB 00h                      ; 13EB
        DB 00h                      ; 13EC
NUMBUF:
        DB 00h                      ; 13ED
        DB 00h                      ; 13EE
V13EF:
        DB 00h                      ; 13EF
        DB 00h                      ; 13F0
LEADCH:
        DB 00h                      ; 13F1

;---------------------------------------------------------------------------
; (DE) = (DE) + (HL), 32 bit
;---------------------------------------------------------------------------
ADD32:
        PUSH HL                     ; 13F2  E5
        PUSH DE                     ; 13F3  D5
        PUSH BC                     ; 13F4  C5
        LD B,4                      ; 13F5  0604
        OR A                        ; 13F7  B7
AD_1:
        LD A,(DE)                   ; 13F8  1A
        ADC A,(HL)                  ; 13F9  8E
        LD (DE),A                   ; 13FA  12
        INC HL                      ; 13FB  23
        INC DE                      ; 13FC  13
        DJNZ AD_1                   ; 13FD  10F9
        POP BC                      ; 13FF  C1
        POP DE                      ; 1400  D1
        POP HL                      ; 1401  E1
        RET                         ; 1402  C9

;---------------------------------------------------------------------------
; (DE) = (DE) - (HL), 32 bit
;---------------------------------------------------------------------------
SUB32:
        PUSH HL                     ; 1403  E5
        PUSH DE                     ; 1404  D5
        PUSH BC                     ; 1405  C5
        LD B,4                      ; 1406  0604
        OR A                        ; 1408  B7
SB_1:
        LD A,(DE)                   ; 1409  1A
        SBC A,(HL)                  ; 140A  9E
        LD (DE),A                   ; 140B  12
        INC HL                      ; 140C  23
        INC DE                      ; 140D  13
        DJNZ SB_1                   ; 140E  10F9
        POP BC                      ; 1410  C1
        POP DE                      ; 1411  D1
        POP HL                      ; 1412  E1
        RET                         ; 1413  C9

;---------------------------------------------------------------------------
; "Megtörtént" vagy "would be" üzenet a /F kapcsoló szerint (A vagy A+1)
;---------------------------------------------------------------------------
PRTDONE:
        LD HL,OPTF                  ; 1414  215C16
        BIT 0,(HL)                  ; 1417  CB46
        JR NZ,PRTMSG                ; 1419  200A
        JR PP_1                     ; 141B  1807

;---------------------------------------------------------------------------
; Egyes vagy többes számú üzenet: HL=1 esetén A, különben A+1
;---------------------------------------------------------------------------
PRTPLUR:
        DEC L                       ; 141D  2D
        JR NZ,PP_1                  ; 141E  2004
        INC H                       ; 1420  24
        DEC H                       ; 1421  25
        JR Z,PRTMSG                 ; 1422  2801
PP_1:
        INC A                       ; 1424  3C

;---------------------------------------------------------------------------
; Az A sorszámú üzenet kiírása
;---------------------------------------------------------------------------
PRTMSG:
        CALL FINDMSG                ; 1425  CDFA0E
PRTSTR:
        LD A,(HL)                   ; 1428  7E
        OR A                        ; 1429  B7
        RET Z                       ; 142A  C8
        INC HL                      ; 142B  23
        CALL PUTC                   ; 142C  CD3814
        JR PRTSTR                   ; 142F  18F7

;---------------------------------------------------------------------------
; Új sor
;---------------------------------------------------------------------------
CRLF:
        LD A,0Dh                    ; 1431  3E0D
        CALL PUTC                   ; 1433  CD3814
        LD A,0Ah                    ; 1436  3E0A

;---------------------------------------------------------------------------
; Egy karakter kiírása (A)
;---------------------------------------------------------------------------
PUTC:
        PUSH HL                     ; 1438  E5
        PUSH DE                     ; 1439  D5
        PUSH BC                     ; 143A  C5
        LD E,A                      ; 143B  5F
        LD C,2                      ; 143C  0E02        BDOS 02h: karakter kiírása
        CALL BDOS                   ; 143E  CD0500
        POP BC                      ; 1441  C1
        POP DE                      ; 1442  D1
        POP HL                      ; 1443  E1
        RET                         ; 1444  C9

;---------------------------------------------------------------------------
; Bit beállítása a FISHFLAG-ben
;---------------------------------------------------------------------------
SETFLAG:
        PUSH HL                     ; 1445  E5
        LD HL,FISHFLAG              ; 1446  215A16
        OR (HL)                     ; 1449  B6
        LD (HL),A                   ; 144A  77
        POP HL                      ; 144B  E1
        RET                         ; 144C  C9

;---------------------------------------------------------------------------
; Bit törlése; ha közben CTRL-ESC érkezett, kilépés
;---------------------------------------------------------------------------
CLRFLAG:
        PUSH HL                     ; 144D  E5
        LD HL,FISHFLAG              ; 144E  215A16
        CPL                         ; 1451  2F
        AND (HL)                    ; 1452  A6
        LD (HL),A                   ; 1453  77
        CP 1                        ; 1454  FE01
        LD A,0F5h                   ; 1456  3EF5
        JP Z,EXIT                   ; 1458  CA6301
        POP HL                      ; 145B  E1
        RET                         ; 145C  C9
        OR A                        ; 145D  B7
        JR NZ,L1472                 ; 145E  2012
        LD HL,ERRMODE               ; 1460  215B16
        BIT 0,(HL)                  ; 1463  CB46
        JR Z,L1472                  ; 1465  280B
        BIT 2,(HL)                  ; 1467  CB56
        RES 2,(HL)                  ; 1469  CB96
        JR NZ,L1472                 ; 146B  2005
        SET 1,(HL)                  ; 146D  CBCE
        LD A,3                      ; 146F  3E03
        RET                         ; 1471  C9
L1472:
        XOR A                       ; 1472  AF
        RET                         ; 1473  C9

;---------------------------------------------------------------------------
; KÖNYVTÁRBEJÁRÁS: ELSŐ BEJEGYZÉS (DIRPOS = kezdő alapegység). Ki: HL = bejegyzés
;---------------------------------------------------------------------------
DIRFIRST:
        LD DE,(DIRPOS)              ; 1474  ED5BA717
        BIT 7,D                     ; 1478  CB7A
        JR Z,DN_CLUS                ; 147A  2832
        LD BC,(ROOTSTART)           ; 147C  ED4B9B17
        LD HL,0FFFFh                ; 1480  21FFFF
        LD A,(ROOTSECS)             ; 1483  3A9917
        PUSH AF                     ; 1486  F5
        LD A,(ROOTREST)             ; 1487  3A9817
        JR DN_SET                   ; 148A  182E
DIRREREAD:
        LD HL,DP_ENT                ; 148C  21AE17      a DIRPOS helyén álló bejegyzés újraolvasása
        INC (HL)                    ; 148F  34

;---------------------------------------------------------------------------
; KÖVETKEZŐ BEJEGYZÉS. ZF=0: A=1 vége, A=2 hibás lánc
;---------------------------------------------------------------------------
DIRNEXT:
        LD DE,(DP_SECT)             ; 1490  ED5BAB17
        LD A,(DP_ENT)               ; 1494  3AAE17
        DEC A                       ; 1497  3D
        JR NZ,DN_READ               ; 1498  2042
        INC DE                      ; 149A  13
        LD A,(DP_LEFT)              ; 149B  3AAD17
        DEC A                       ; 149E  3D
        JR NZ,DN_SECT               ; 149F  2022
        LD A,(DP_REST)              ; 14A1  3AB017
        OR A                        ; 14A4  B7
        JR NZ,DN_LAST               ; 14A5  2021
        LD DE,(DP_NEXT)             ; 14A7  ED5BA917
        BIT 7,D                     ; 14AB  CB7A
        RET NZ                      ; 14AD  C0
DN_CLUS:
        CALL NEXTCL                 ; 14AE  CD0815
        CALL CLUS2SEC               ; 14B1  CDF314
        LD A,(CLMASK)               ; 14B4  3A9317
        INC A                       ; 14B7  3C
        PUSH AF                     ; 14B8  F5
        XOR A                       ; 14B9  AF
DN_SET:
        LD (DP_REST),A              ; 14BA  32B017
        LD (DP_NEXT),HL             ; 14BD  22A917
        LD D,B                      ; 14C0  50
        LD E,C                      ; 14C1  59
        POP AF                      ; 14C2  F1
DN_SECT:
        LD B,10h                    ; 14C3  0610
        OR A                        ; 14C5  B7
        JR NZ,DN_CNT                ; 14C6  2009
DN_LAST:
        LD A,(DP_REST)              ; 14C8  3AB017
        LD B,A                      ; 14CB  47
        XOR A                       ; 14CC  AF
        LD (DP_REST),A              ; 14CD  32B017
        INC A                       ; 14D0  3C
DN_CNT:
        LD (DP_LEFT),A              ; 14D1  32AD17      egy szektorban 16 bejegyzés van
        LD A,B                      ; 14D4  78
        LD (DP_TOTAL),A             ; 14D5  32AF17
        LD (DP_SECT),DE             ; 14D8  ED53AB17
DN_READ:
        LD (DP_ENT),A               ; 14DC  32AE17
        PUSH AF                     ; 14DF  F5
        CALL READSEC                ; 14E0  CDA20F
        POP BC                      ; 14E3  C1
        LD A,(DP_TOTAL)             ; 14E4  3AAF17
        SUB B                       ; 14E7  90
        JR DN_ADD1                  ; 14E8  1805
DN_ADD:
        LD DE,0020h                 ; 14EA  112000
        ADD HL,DE                   ; 14ED  19
        DEC A                       ; 14EE  3D
DN_ADD1:
        JR NZ,DN_ADD                ; 14EF  20F9
        XOR A                       ; 14F1  AF
        RET                         ; 14F2  C9

;---------------------------------------------------------------------------
; Alapegység -> első szektor. Be: DE, ki: BC
;---------------------------------------------------------------------------
CLUS2SEC:
        PUSH DE                     ; 14F3  D5
        EX (SP),HL                  ; 14F4  E3
        DEC HL                      ; 14F5  2B
        DEC HL                      ; 14F6  2B
        LD A,(CLSHIFT)              ; 14F7  3A9417
        INC A                       ; 14FA  3C          a léptetések számát maga az ugrás címzi: ADD HL,HL ciklus
        LD C,29h                    ; 14FB  0E29
        DEC A                       ; 14FD  3D
        JR NZ,L14FC                 ; 14FE  20FC
        LD BC,(DATASTART)           ; 1500  ED4B9D17
        ADD HL,BC                   ; 1504  09
        EX (SP),HL                  ; 1505  E3
        POP BC                      ; 1506  C1
        RET                         ; 1507  C9

;---------------------------------------------------------------------------
; KÖVETKEZŐ ALAPEGYSÉG. Be: DE. Ki: HL = következő (FFFFh = vége), A = jelzőbitek, ZF=0 hibás szám
;---------------------------------------------------------------------------
NEXTCL:
        CALL CLADDR                 ; 1508  CD2515
        RET NZ                      ; 150B  C0
        PUSH DE                     ; 150C  D5
        LD E,(HL)                   ; 150D  5E
        INC HL                      ; 150E  23
        LD A,(HL)                   ; 150F  7E
        PUSH AF                     ; 1510  F5
        AND 0Fh                     ; 1511  E60F
        LD D,A                      ; 1513  57
        LD HL,0FF7h                 ; 1514  21F70F
        SBC HL,DE                   ; 1517  ED52
        EX DE,HL                    ; 1519  EB
        JR NC,NC_1                  ; 151A  3003
        LD HL,0FFFFh                ; 151C  21FFFF
NC_1:
        POP AF                      ; 151F  F1
        AND 0F0h                    ; 1520  E6F0
        POP DE                      ; 1522  D1
        CP A                        ; 1523  BF
        RET                         ; 1524  C9

;---------------------------------------------------------------------------
; Alapegység helye a FATLAST táblában. ZF=0: érvénytelen szám
;---------------------------------------------------------------------------
CLADDR:
        LD A,E                      ; 1525  7B
        RES 0,A                     ; 1526  CB87
        OR D                        ; 1528  B2
        JR NZ,CA_1                  ; 1529  2002
        DEC A                       ; 152B  3D
        RET                         ; 152C  C9
CA_1:
        SCF                         ; 152D  37
        LD HL,(MAXCL)               ; 152E  2A9F17
        SBC HL,DE                   ; 1531  ED52
        JR NC,CA_2                  ; 1533  3003
        XOR A                       ; 1535  AF
        DEC A                       ; 1536  3D
        RET                         ; 1537  C9
CA_2:
        LD HL,(FAT1TAB)             ; 1538  2A6016
        ADD HL,DE                   ; 153B  19
        ADD HL,DE                   ; 153C  19
        XOR A                       ; 153D  AF
        RET                         ; 153E  C9

;---------------------------------------------------------------------------
; BELÉPÉS ALKÖNYVTÁRBA: a jelenlegi hely elmentése
;---------------------------------------------------------------------------
PUSHDIR:
        LD HL,(DIRSTK)              ; 153F  2A6416
        LD DE,0Eh                   ; 1542  110E00
        ADD HL,DE                   ; 1545  19
        JR C,PD_NOMEM               ; 1546  383B
        EX DE,HL                    ; 1548  EB
        LD HL,(RECBOT)              ; 1549  2A6616
        SBC HL,DE                   ; 154C  ED52
        JR NC,PD_1                  ; 154E  300B
        LD HL,(MEMEND)              ; 1550  2A6816
        OR A                        ; 1553  B7
        SBC HL,DE                   ; 1554  ED52
        JR C,PD_NOMEM               ; 1556  382B
        CALL DROPNAMES              ; 1558  CDA015      elfogyott a hely: az útvonalneveket eldobja
PD_1:
        LD HL,(DIRPOS)              ; 155B  2AA717
        PUSH HL                     ; 155E  E5
        LD DE,(DIRSTK)              ; 155F  ED5B6416
        LD HL,DIRPOS                ; 1563  21A717
        LD BC,0Eh                   ; 1566  010E00
        LDIR                        ; 1569  EDB0
        LD (DIRSTK),DE              ; 156B  ED536416
        POP HL                      ; 156F  E1
        LD (PARENT),HL              ; 1570  22B117
        LD L,(IX+1Ah)               ; 1573  DD6E1A
        LD H,(IX+1Bh)               ; 1576  DD661B
        LD (DIRPOS),HL              ; 1579  22A717
        LD HL,(CURREC)              ; 157C  2A6A16
        LD (PARREC),HL              ; 157F  22B317
        RET                         ; 1582  C9
PD_NOMEM:
        JP NOMEM                    ; 1583  C34302

;---------------------------------------------------------------------------
; VISSZA A SZÜLŐKÖNYVTÁRBA. ZF=0: a főkönyvtárban voltunk, kész
;---------------------------------------------------------------------------
POPDIR:
        LD A,(V17A8)                ; 1586  3AA817
        BIT 7,A                     ; 1589  CB7F
        RET NZ                      ; 158B  C0
        LD HL,(DIRSTK)              ; 158C  2A6416
        LD BC,0FFF2h                ; 158F  01F2FF
        ADD HL,BC                   ; 1592  09
        LD (DIRSTK),HL              ; 1593  226416
        LD DE,DIRPOS                ; 1596  11A717
        LD BC,0Eh                   ; 1599  010E00
        LDIR                        ; 159C  EDB0
        XOR A                       ; 159E  AF
        RET                         ; 159F  C9

;---------------------------------------------------------------------------
; KEVÉS A MEMÓRIA: az útvonal-rekordok eldobása, 6. üzenet
;---------------------------------------------------------------------------
DROPNAMES:
        LD HL,STATE                 ; 15A0  215D16
        BIT 2,(HL)                  ; 15A3  CB56
        SET 2,(HL)                  ; 15A5  CBD6
        LD A,6                      ; 15A7  3E06
        CALL Z,PRTMSG               ; 15A9  CC2514
        LD HL,(MEMEND)              ; 15AC  2A6816
        LD (RECBOT),HL              ; 15AF  226616
        LD HL,ONEREC                ; 15B2  21B915
        LD (CURREC),HL              ; 15B5  226A16
        RET                         ; 15B8  C9
ONEREC:
        DS 16,0                     ; 15B9              egyetlen közös rekord, ha nincs hely

;---------------------------------------------------------------------------
; ÚTVONAL-REKORD KÉSZÍTÉSE az IX bejegyzéshez
;---------------------------------------------------------------------------
NEWNAMEREC:
        PUSH DE                     ; 15C9  D5
        PUSH BC                     ; 15CA  C5
NR_1:
        LD HL,STATE                 ; 15CB  215D16
        BIT 2,(HL)                  ; 15CE  CB56
        LD HL,(CURREC)              ; 15D0  2A6A16
        JR NZ,NR_FILL               ; 15D3  2015
        LD BC,0FFF0h                ; 15D5  01F0FF
        ADD HL,BC                   ; 15D8  09
        PUSH HL                     ; 15D9  E5
        LD BC,(DIRSTK)              ; 15DA  ED4B6416
        OR A                        ; 15DE  B7
        SBC HL,BC                   ; 15DF  ED42
        POP HL                      ; 15E1  E1
        JR C,NR_FULL                ; 15E2  382C
        LD (RECBOT),HL              ; 15E4  226616
        LD (CURREC),HL              ; 15E7  226A16
NR_FILL:
        LD A,(IX+0Bh)               ; 15EA  DD7E0B
        LD (HL),A                   ; 15ED  77
        INC HL                      ; 15EE  23
        LD A,(IX+1Ah)               ; 15EF  DD7E1A
        LD (HL),A                   ; 15F2  77
        INC HL                      ; 15F3  23
        LD A,(IX+1Bh)               ; 15F4  DD7E1B
        LD (HL),A                   ; 15F7  77
        INC HL                      ; 15F8  23
        LD BC,(PARREC)              ; 15F9  ED4BB317
        LD (HL),C                   ; 15FD  71
        INC HL                      ; 15FE  23
        LD (HL),B                   ; 15FF  70
        INC HL                      ; 1600  23
        PUSH IX                     ; 1601  DDE5
        EX (SP),HL                  ; 1603  E3
        POP DE                      ; 1604  D1
        LD BC,0Bh                   ; 1605  010B00
        LDIR                        ; 1608  EDB0
        LD HL,(CURREC)              ; 160A  2A6A16
        POP BC                      ; 160D  C1
        POP DE                      ; 160E  D1
        RET                         ; 160F  C9
NR_FULL:
        CALL DROPNAMES              ; 1610  CDA015
        JR NR_1                     ; 1613  18B6

;---------------------------------------------------------------------------
; NÉV ÉS MINTA ÖSSZEVETÉSE (DE = név, HL = minta "?" jelekkel). ZF=1: egyezik
;---------------------------------------------------------------------------
MATCH:
        LD A,(DE)                   ; 1615  1A
        CP 5                        ; 1616  FE05
        JR NZ,MT_0                  ; 1618  2002
        LD A,0E5h                   ; 161A  3EE5
MT_0:
        LD B,0Bh                    ; 161C  060B
MT_1:
        CALL UPCASE                 ; 161E  CD0E0F
        CALL VALIDCH                ; 1621  CD3316
        RET NZ                      ; 1624  C0
        CP (HL)                     ; 1625  BE
        JR Z,MT_NEXT                ; 1626  2804
        LD A,(HL)                   ; 1628  7E
        CP 3Fh                      ; 1629  FE3F
        RET NZ                      ; 162B  C0
MT_NEXT:
        INC HL                      ; 162C  23
        INC DE                      ; 162D  13
        LD A,(DE)                   ; 162E  1A
        DJNZ MT_1                   ; 162F  10ED
        XOR A                       ; 1631  AF
        RET                         ; 1632  C9

;---------------------------------------------------------------------------
; Érvényes fájlnévkarakter-e? ZF=0 ha nem
;---------------------------------------------------------------------------
VALIDCH:
        CP 20h                      ; 1633  FE20
        RET C                       ; 1635  D8
        PUSH HL                     ; 1636  E5
        PUSH BC                     ; 1637  C5
        LD HL,BADCHARS              ; 1638  214816
        LD BC,0012h                 ; 163B  011200
        LD (BADLAST),A              ; 163E  325916
        CPIR                        ; 1641  EDB1
        POP BC                      ; 1643  C1
        POP HL                      ; 1644  E1
        RET PO                      ; 1645  E0
        OR A                        ; 1646  B7
        RET                         ; 1647  C9
BADCHARS:
        DB ":;.,=+#",5Ch,"!<>|/",22h,"[_"; 1648
        DB "]"                      ; 1658
BADLAST:
        DB 00h                      ; 1659              ide kerül a keresett karakter, így a CPIR mindig megáll

; MUNKATERÜLET
FISHFLAG:
        DB 00h                      ; 165A              FISH-hívás folyik
ERRMODE:
        DB 00h                      ; 165B              a hibakezelő módja: bit 0 = csendes, 1 = hiba volt, 2 = most kérdezzen
OPTF:
        DB 00h                      ; 165C              bit 0: /F, bit 1: láncok fájllá alakítva
STATE:
        DB 00h                      ; 165D              bit 1: volt hiba, 2: elfogyott a hely a neveknek, 3: van keresztbe láncolt fájl
VOLSEEN:
        DB 00h                      ; 165E
DRIVE:
        DB 00h                      ; 165F
FAT1TAB:
        DB 00h                      ; 1660              az első FAT kibontott táblája
        DB 00h                      ; 1661
FATEND:
        DB 00h                      ; 1662              a FAT-tábla vége
        DB 00h                      ; 1663
DIRSTK:
        DB 00h                      ; 1664              a könyvtárverem teteje
        DB 00h                      ; 1665
RECBOT:
        DB 00h                      ; 1666              az útvonal-rekordok alja
        DB 00h                      ; 1667
MEMEND:
        DB 00h                      ; 1668
        DB 00h                      ; 1669
CURREC:
        DB 00h                      ; 166A              az aktuális útvonal-rekord
        DB 00h                      ; 166B
LASTCL:
        DB 00h                      ; 166C              a lánc utolsó jó eleme
        DB 00h                      ; 166D
CHAINLEN:
        DB 00h                      ; 166E
        DB 00h                      ; 166F
GOTFREE:
        DB 00h                      ; 1670

; SZÁMLÁLÓK: darabszám, alapegységszám
N_DIR:
        DB 00h                      ; 1671
        DB 00h                      ; 1672
C_DIR:
        DB 00h                      ; 1673
        DB 00h                      ; 1674
N_SYS:
        DB 00h                      ; 1675
        DB 00h                      ; 1676
C_SYS:
        DB 00h                      ; 1677
        DB 00h                      ; 1678
N_HID:
        DB 00h                      ; 1679
        DB 00h                      ; 167A
C_HID:
        DB 00h                      ; 167B
        DB 00h                      ; 167C
N_USER:
        DB 00h                      ; 167D
        DB 00h                      ; 167E
C_USER:
        DB 00h                      ; 167F
        DB 00h                      ; 1680
C_BAD:
        DB 00h                      ; 1681
        DB 00h                      ; 1682
C_RES:
        DB 00h                      ; 1683
        DB 00h                      ; 1684
N_LOST:
        DB 00h                      ; 1685              elveszett láncok
        DB 00h                      ; 1686
C_LOST:
        DB 00h                      ; 1687
        DB 00h                      ; 1688
C_FREE:
        DB 00h                      ; 1689
        DB 00h                      ; 168A
C_FREED:
        DB 00h                      ; 168B
        DB 00h                      ; 168C
N_REC:
        DB 00h                      ; 168D              helyreállított fájlok
        DB 00h                      ; 168E
C_REC:
        DS 258,0                    ; 168F

; FISH egységleíró másolata (a verem is innen indul lefelé)
UNITDESC:
        DB 00h                      ; 1791
        DB 00h                      ; 1792
CLMASK:
        DB 00h                      ; 1793              szektorok száma alapegységenként - 1
CLSHIFT:
        DB 00h                      ; 1794              ennek 2-es alapú logaritmusa
FATSTART:
        DB 00h                      ; 1795
        DB 00h                      ; 1796
NFATS:
        DB 00h                      ; 1797
ROOTREST:
        DB 00h                      ; 1798
ROOTSECS:
        DB 00h                      ; 1799
FATSECS:
        DB 00h                      ; 179A
ROOTSTART:
        DB 00h                      ; 179B
        DB 00h                      ; 179C
DATASTART:
        DB 00h                      ; 179D
        DB 00h                      ; 179E
MAXCL:
        DS 8,0                      ; 179F              alapegységek száma + 2

; A könyvtárbejárás aktuális helye (10 bájt)
DIRPOS:
        DB 00h                      ; 17A7
V17A8:
        DB 00h                      ; 17A8
DP_NEXT:
        DB 00h                      ; 17A9              a következő alapegység
        DB 00h                      ; 17AA
DP_SECT:
        DB 00h                      ; 17AB              szektor
        DB 00h                      ; 17AC
DP_LEFT:
        DB 00h                      ; 17AD              hátralévő szektorok
DP_ENT:
        DB 00h                      ; 17AE              hátralévő bejegyzések
DP_TOTAL:
        DB 00h                      ; 17AF
DP_REST:
        DB 00h                      ; 17B0
PARENT:
        DB 00h                      ; 17B1              a szülőkönyvtár alapegysége
        DB 00h                      ; 17B2
PARREC:
        DB 00h                      ; 17B3              a szülő útvonal-rekordja
        DB 00h                      ; 17B4
FREEPOS:
        DS 14,0                     ; 17B5              az első szabad főkönyvtári bejegyzés helye

;---------------------------------------------------------------------------
; Üres szubrutin (a fejlesztésből maradt horog)
;---------------------------------------------------------------------------
NOP_RET:
        RET                         ; 17C3  C9

; A FAT-tábla innen kezdődik
TABLES:
        DS 60,0                     ; 17C4

        END
