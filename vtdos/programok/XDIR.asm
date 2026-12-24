;===========================================================================
; XDIR.COM 1.2 - könyvtárfa listázása a VT-DOS-hoz (Copyright 1987 IS Systems Ltd.)
; Kommentelt disassembly. Eredeti: UTILS\XDIR.COM, 7936 bájt, MD5 c75b82ea6c49bd500f636c303f7f9ac8
;
; Formátum: XDIR [d:] [útvonal] [fájlnév] [/H]
; Fordítás: sjasmplus --raw=XDIR.NEW XDIR.asm  (az eredetivel bájtra azonos fájlt ad)
;
; A programot C nyelven írták, 8080-as kódot adó fordítóval; néhány segédrutin kézzel írt Z80 kód.
; Hívási mód: a paraméterek a veremben vannak (az első legfelül), az eredmény HL-ben, a hívó takarít.
; A LD HL,n / ADD HL,SP / CALL LDW sorozat a verem egy paraméterét vagy helyi változóját veszi elő.
;===========================================================================

BDOS         EQU 0005h              ; VT-BDOS belépési pont, C = funkció
MEMTOP       EQU 0006h              ; a szabad memória teteje
FISH         EQU 0008h              ; VT-DOS fájlkezelő, A = funkció
C_USHR       EQU 16EAh              ; utasítás belsejébe mutat

        ORG 0100h

        JP START                    ; 0100  C39C17

; Azonosító szöveg a TYPE parancsnak (1Ah = szövegvég)
IDENT:
        DB 1Bh,"l",0Dh,"VT-DOS XDIR 1"; 0103
        DB ".2",0Dh,0Ah,"Copyright (1"; 0113
        DB "987) IS Systems "       ; 0123
        DB "Ltd.",0Dh,0Ah,1Ah       ; 0133

; A FISH-HÍVÁSOKBÓL VISSZAKAPOTT REGISZTEREK
R_BC:
        DB 00h                      ; 013A
        DB 00h                      ; 013B
R_DE:
        DB 00h                      ; 013C
        DB 00h                      ; 013D
R_HL:
        DB 00h                      ; 013E
        DB 00h                      ; 013F
R_IX:
        DB 00h                      ; 0140
        DB 00h                      ; 0141
DRIVE:
        DB 00h                      ; 0142
        DB 00h                      ; 0143
AMBIG:
        DB 00h                      ; 0144              a név többértelmű vagy hiányzik (a program csak írja)
        DB 00h                      ; 0145
OPT_H:
        DB 00h                      ; 0146              /H: rejtettek is
        DB 00h                      ; 0147
TOTAL:
        DB 00h                      ; 0148              összes fájlméret, 32 bit
        DB 00h                      ; 0149
V014A:
        DB 00h                      ; 014A
        DB 00h                      ; 014B
PATHBUF:
        DS 129,0                    ; 014C
CURPATH:
        DB 00h                      ; 01CD              a kiírandó útvonal
V01CE:
        DS 128,0                    ; 01CE
PATFCB:
        DS 48,0                     ; 024E              a keresett névminta FCB-je
ARGFCB:
        DS 7,0                      ; 027E
ARGDRV:
        DS 41,0                     ; 0285

; Munka-FCB-k: a FISH ezekkel dolgozik, a tartalmat hívás előtt és után másolja a program
WFCB1:
        DS 48,0                     ; 02AE
WFCB2:
        DS 48,0                     ; 02DE
WFCB3:
        DS 48,0                     ; 030E
NFILES:
        DB 00h                      ; 033E
        DB 00h                      ; 033F
SIZETXT:
        DS 9,0                      ; 0340
VOLNAME:
        DS 12,0                     ; 0349
CMDBUF:
        DS 129,0                    ; 0355
P_SRC:
        DB 00h                      ; 03D6
        DB 00h                      ; 03D7
P_CMD:
        DB 00h                      ; 03D8
        DB 00h                      ; 03D9
P_DST:
        DB 00h                      ; 03DA
        DB 00h                      ; 03DB
P_LEN:
        DB 00h                      ; 03DC
        DB 00h                      ; 03DD
P_I:
        DB 00h                      ; 03DE
        DB 00h                      ; 03DF

; A kiírt sor: név, attribútumok, méret
LINEBUF:
        DS 13,0                     ; 03E0
LINEATR:
        DB 00h                      ; 03ED
LINESIZ:
        DS 9,0                      ; 03EE
L_SRC:
        DB 00h                      ; 03F7
        DB 00h                      ; 03F8
L_DST:
        DB 00h                      ; 03F9
        DB 00h                      ; 03FA
L_I:
        DB 00h                      ; 03FB
        DB 00h                      ; 03FC
RES1:
        DB 00h                      ; 03FD
        DB 00h                      ; 03FE
RES2:
        DB 00h                      ; 03FF
        DB 00h                      ; 0400
FN_I:
        DB 00h                      ; 0401
        DB 00h                      ; 0402
PA_P:
        DB 00h                      ; 0403
        DB 00h                      ; 0404
T_ERR:
        DB 00h                      ; 0405
        DB 00h                      ; 0406
T_ATTR:
        DB 00h                      ; 0407
        DB 00h                      ; 0408
T_I:
        DB 00h                      ; 0409
        DB 00h                      ; 040A
T_NAME:
        DS 22,0                     ; 040B
V0421:
        DB 00h                      ; 0421
        DB 00h                      ; 0422
V0423:
        DB 00h                      ; 0423
        DB 00h                      ; 0424
V0425:
        DB 00h                      ; 0425
        DB 00h                      ; 0426
V0427:
        DB 00h                      ; 0427
        DB 00h                      ; 0428

;---------------------------------------------------------------------------
; FŐFÜGGVÉNY: paraméterek, könyvtárfa, összesítés
;---------------------------------------------------------------------------
MAIN:
        LD HL,0                     ; 0429  210000
        LD (OPT_H),HL               ; 042C  224601
        LD HL,0                     ; 042F  210000
        LD (NFILES),HL              ; 0432  223E03
        LD HL,0                     ; 0435  210000
        LD (TOTAL),HL               ; 0438  224801
        LD HL,0                     ; 043B  210000
        LD (V014A),HL               ; 043E  224A01
        CALL PARSEARGS              ; 0441  CDA605      paraméterek
        CALL FLUSHALL               ; 0444  CDF211      minden puffer kiírása és érvénytelenítése
        LD HL,0                     ; 0447  210000      TREE(ARGFCB, PATHBUF, 0)
        PUSH HL                     ; 044A  E5
        LD HL,PATHBUF               ; 044B  214C01
        PUSH HL                     ; 044E  E5
        LD HL,ARGFCB                ; 044F  217E02
        PUSH HL                     ; 0452  E5
        CALL TREE                   ; 0453  CDDE0B
        POP BC                      ; 0456  C1
        POP BC                      ; 0457  C1
        POP BC                      ; 0458  C1
        LD HL,0020h                 ; 0459  212000      szóköz
        PUSH HL                     ; 045C  E5
        CALL PUTCH                  ; 045D  CDB614
        POP BC                      ; 0460  C1
        LD HL,(TOTAL)               ; 0461  2A4801
        LD DE,0400h                 ; 0464  110004
        CALL C_ULT                  ; 0467  CDCF16
        JP Z,MA_1                   ; 046A  CA7304
        LD HL,(V014A)               ; 046D  2A4A01
        CALL C_NOT                  ; 0470  CD7216
MA_1:
        CALL C_BOOL                 ; 0473  CD5616
        JP Z,MA_K                   ; 0476  CAA804
        LD HL,(TOTAL)               ; 0479  2A4801      1 KB alatt bájtban
        PUSH HL                     ; 047C  E5
        CALL PRTNUM                 ; 047D  CD3815
        POP BC                      ; 0480  C1
        LD HL,(TOTAL)               ; 0481  2A4801
        DEC HL                      ; 0484  2B
        LD A,H                      ; 0485  7C
        OR L                        ; 0486  B5
        JP Z,MA_2                   ; 0487  CA9504
        LD HL,(MN_BYTES)            ; 048A  2A2416      "byte" vagy "bytes"
        PUSH HL                     ; 048D  E5
        CALL PRTMSG                 ; 048E  CD1715
        POP BC                      ; 0491  C1
        JP MA_3                     ; 0492  C39D04
MA_2:
        LD HL,(MSGNO)               ; 0495  2A2216
        PUSH HL                     ; 0498  E5
        CALL PRTMSG                 ; 0499  CD1715
        POP BC                      ; 049C  C1
MA_3:
        LD HL,(MN_IN)               ; 049D  2A2616
        PUSH HL                     ; 04A0  E5
        CALL PRTMSG                 ; 04A1  CD1715
        POP BC                      ; 04A4  C1
        JP MA_FILES                 ; 04A5  C3D704
MA_K:
        LD HL,TOTAL                 ; 04A8  214801      1 KB-tól K-ban: osztás 1024-gyel
        PUSH HL                     ; 04AB  E5
        LD HL,0Ah                   ; 04AC  210A00
        PUSH HL                     ; 04AF  E5
        CALL SHR32                  ; 04B0  CDF90F
        POP BC                      ; 04B3  C1
        POP BC                      ; 04B4  C1
        LD HL,0                     ; 04B5  210000
        PUSH HL                     ; 04B8  E5
        LD HL,TOTAL                 ; 04B9  214801
        PUSH HL                     ; 04BC  E5
        LD HL,SIZETXT               ; 04BD  214003
        PUSH HL                     ; 04C0  E5
        CALL FMT32                  ; 04C1  CD1610
        POP BC                      ; 04C4  C1
        POP BC                      ; 04C5  C1
        POP BC                      ; 04C6  C1
        LD HL,SIZETXT               ; 04C7  214003
        PUSH HL                     ; 04CA  E5
        CALL PUTS                   ; 04CB  CDD414
        POP BC                      ; 04CE  C1
        LD HL,(MN_KIN)              ; 04CF  2A2816
        PUSH HL                     ; 04D2  E5
        CALL PRTMSG                 ; 04D3  CD1715
        POP BC                      ; 04D6  C1
MA_FILES:
        LD HL,(NFILES)              ; 04D7  2A3E03      a fájlok száma
        PUSH HL                     ; 04DA  E5
        CALL PRTNUM                 ; 04DB  CD3815
        POP BC                      ; 04DE  C1
        LD HL,(NFILES)              ; 04DF  2A3E03
        DEC HL                      ; 04E2  2B
        LD A,H                      ; 04E3  7C
        OR L                        ; 04E4  B5
        JP Z,MA_4                   ; 04E5  CAF304
        LD HL,(MN_FILES)            ; 04E8  2A2C16      6. üzenet: " files". Programhiba: egy fájlnál is ezt írja, az 5. (" file") sosem jelenik meg
        PUSH HL                     ; 04EB  E5
        CALL PRTMSG                 ; 04EC  CD1715
        POP BC                      ; 04EF  C1
        JP MA_FREE                  ; 04F0  C3FB04
MA_4:
        LD HL,(MN_FILES)            ; 04F3  2A2C16
        PUSH HL                     ; 04F6  E5
        CALL PRTMSG                 ; 04F7  CD1715
        POP BC                      ; 04FA  C1
MA_FREE:
        LD HL,S_IND                 ; 04FB  218515      szabad hely K-ban
        PUSH HL                     ; 04FE  E5
        CALL PUTS                   ; 04FF  CDD414
        POP BC                      ; 0502  C1
        LD HL,(DRIVE)               ; 0503  2A4201
        PUSH HL                     ; 0506  E5
        CALL FREEK                  ; 0507  CD3F11
        POP BC                      ; 050A  C1
        PUSH HL                     ; 050B  E5
        CALL PRTNUM                 ; 050C  CD3815
        POP BC                      ; 050F  C1
        LD HL,(MN_FREE)             ; 0510  2A2E16
        PUSH HL                     ; 0513  E5
        CALL PRTMSG                 ; 0514  CD1715
        POP BC                      ; 0517  C1
        CALL NEWLINE                ; 0518  CDC314
        RET                         ; 051B  C9

;---------------------------------------------------------------------------
; KAPCSOLÓK: csak /H elfogadott. Más esetén 8Eh (.IPARM) hibával kilép
;---------------------------------------------------------------------------
OPTIONS:
        LD HL,2                     ; 051C  210200
        ADD HL,SP                   ; 051F  39
        CALL LDW                    ; 0520  CD0F17
        LD A,(HL)                   ; 0523  7E
        OR A                        ; 0524  B7
        JP Z,OP_RET                 ; 0525  CAA505
        LD HL,2                     ; 0528  210200
        ADD HL,SP                   ; 052B  39
        CALL LDW                    ; 052C  CD0F17
        CALL LDB                    ; 052F  CD0917      '/'
        LD DE,0FFD1h                ; 0532  11D1FF
        ADD HL,DE                   ; 0535  19
        LD A,H                      ; 0536  7C
        OR L                        ; 0537  B5
        JP Z,OP_1                   ; 0538  CA4305
        LD HL,008Eh                 ; 053B  218E00
        PUSH HL                     ; 053E  E5
        CALL EXIT                   ; 053F  CD4813
        POP BC                      ; 0542  C1
OP_1:
        LD HL,2                     ; 0543  210200
        ADD HL,SP                   ; 0546  39
        PUSH HL                     ; 0547  E5
        CALL LDW                    ; 0548  CD0F17
        INC HL                      ; 054B  23
        CALL STW                    ; 054C  CD1417
        CALL LDB                    ; 054F  CD0917
        PUSH HL                     ; 0552  E5
        CALL TOUPPER                ; 0553  CDAE13
        POP BC                      ; 0556  C1
        JP OP_SW                    ; 0557  C37605
OP_BAD0:
        LD HL,008Eh                 ; 055A  218E00
        PUSH HL                     ; 055D  E5
        CALL EXIT                   ; 055E  CD4813
        POP BC                      ; 0561  C1
OP_H:
        LD HL,0FFFFh                ; 0562  21FFFF      "H": rejtett fájlok és könyvtárak is
        LD (OPT_H),HL               ; 0565  224601
        JP OP_SPC                   ; 0568  C38605
OP_BAD:
        LD HL,008Eh                 ; 056B  218E00
        PUSH HL                     ; 056E  E5
        CALL EXIT                   ; 056F  CD4813
        POP BC                      ; 0572  C1
        JP OP_SPC                   ; 0573  C38605
OP_SW:
        CALL C_SWITCH               ; 0576  CD1C17      elágazási tábla: 0 -> OP_BAD0, 'H' -> OP_H
        DW OP_BAD0                  ; 0579
        DW 0000h                    ; 057B
        DW OP_H                     ; 057D
        DW 0048h                    ; 057F
        DW 0000h                    ; 0581
OP_DEF:
        JP OP_BAD                   ; 0583  C36B05
OP_SPC:
        LD HL,2                     ; 0586  210200      szóközök átlépése
        ADD HL,SP                   ; 0589  39
        PUSH HL                     ; 058A  E5
        CALL LDW                    ; 058B  CD0F17
        INC HL                      ; 058E  23
        CALL STW                    ; 058F  CD1417
        CALL LDB                    ; 0592  CD0917
        LD DE,0FFE0h                ; 0595  11E0FF
        ADD HL,DE                   ; 0598  19
        CALL C_NOT                  ; 0599  CD7216
        JP Z,OP_NEXT                ; 059C  CAA205
        JP OP_SPC                   ; 059F  C38605
OP_NEXT:
        JP OPTIONS                  ; 05A2  C31C05
OP_RET:
        RET                         ; 05A5  C9

;---------------------------------------------------------------------------
; PARANCSSOR ELEMZÉSE, KÖTETNÉV KIÍRÁSA
;---------------------------------------------------------------------------
PARSEARGS:
        PUSH BC                     ; 05A6  C5
        LD HL,(P_I)                 ; 05A7  2ADE03
        PUSH HL                     ; 05AA  E5
        LD HL,(P_LEN)               ; 05AB  2ADC03
        PUSH HL                     ; 05AE  E5
        LD HL,(P_DST)               ; 05AF  2ADA03
        PUSH HL                     ; 05B2  E5
        LD HL,(P_CMD)               ; 05B3  2AD803
        PUSH HL                     ; 05B6  E5
        LD HL,(P_SRC)               ; 05B7  2AD603
        PUSH HL                     ; 05BA  E5
        LD HL,0080h                 ; 05BB  218000      a 0080h címen lévő sor másolása, a 0 bájtok helyett szóközzel
        LD (P_SRC),HL               ; 05BE  22D603
        LD HL,CMDBUF                ; 05C1  215503
        LD (P_CMD),HL               ; 05C4  22D803
        LD HL,(P_SRC)               ; 05C7  2AD603
        INC HL                      ; 05CA  23
        LD (P_SRC),HL               ; 05CB  22D603
        DEC HL                      ; 05CE  2B
        CALL LDB                    ; 05CF  CD0917
        LD H,0                      ; 05D2  2600
        LD (P_LEN),HL               ; 05D4  22DC03
        LD HL,0                     ; 05D7  210000
        LD (P_I),HL                 ; 05DA  22DE03
PA_L1:
        LD HL,(P_LEN)               ; 05DD  2ADC03
        EX DE,HL                    ; 05E0  EB
        LD HL,(P_I)                 ; 05E1  2ADE03
        CALL C_LT                   ; 05E4  CD9A16
        JP Z,PA_L6                  ; 05E7  CA2806
        JP PA_L3                    ; 05EA  C30806
PA_L2:
        LD HL,(P_I)                 ; 05ED  2ADE03
        INC HL                      ; 05F0  23
        LD (P_I),HL                 ; 05F1  22DE03
        DEC HL                      ; 05F4  2B
        LD HL,(P_SRC)               ; 05F5  2AD603
        INC HL                      ; 05F8  23
        LD (P_SRC),HL               ; 05F9  22D603
        DEC HL                      ; 05FC  2B
        LD HL,(P_CMD)               ; 05FD  2AD803
        INC HL                      ; 0600  23
        LD (P_CMD),HL               ; 0601  22D803
        DEC HL                      ; 0604  2B
        JP PA_L1                    ; 0605  C3DD05
PA_L3:
        LD HL,(P_SRC)               ; 0608  2AD603
        LD A,(HL)                   ; 060B  7E
        OR A                        ; 060C  B7
        JP Z,PA_L4                  ; 060D  CA2006
        LD HL,(P_CMD)               ; 0610  2AD803
        PUSH HL                     ; 0613  E5
        LD HL,(P_SRC)               ; 0614  2AD603
        CALL LDB                    ; 0617  CD0917
        POP DE                      ; 061A  D1
        LD A,L                      ; 061B  7D
        LD (DE),A                   ; 061C  12
        JP PA_L5                    ; 061D  C32506
PA_L4:
        LD HL,(P_CMD)               ; 0620  2AD803
        LD (HL),20h                 ; 0623  3620
PA_L5:
        JP PA_L2                    ; 0625  C3ED05
PA_L6:
        LD HL,(P_CMD)               ; 0628  2AD803
        LD (HL),0                   ; 062B  3600
        LD HL,CMDBUF                ; 062D  215503
        LD (P_CMD),HL               ; 0630  22D803
PA_SP1:
        LD HL,(P_CMD)               ; 0633  2AD803
        CALL LDB                    ; 0636  CD0917
        LD DE,0FFE0h                ; 0639  11E0FF
        ADD HL,DE                   ; 063C  19
        LD A,H                      ; 063D  7C
        OR L                        ; 063E  B5
        JP NZ,PA_OPT1               ; 063F  C24D06
        LD HL,(P_CMD)               ; 0642  2AD803
        INC HL                      ; 0645  23
        LD (P_CMD),HL               ; 0646  22D803
        DEC HL                      ; 0649  2B
        JP PA_SP1                   ; 064A  C33306
PA_OPT1:
        LD HL,(P_CMD)               ; 064D  2AD803
        CALL LDB                    ; 0650  CD0917
        LD DE,0FFD1h                ; 0653  11D1FF
        ADD HL,DE                   ; 0656  19
        LD A,H                      ; 0657  7C
        OR L                        ; 0658  B5
        JP NZ,PA_PATH               ; 0659  C26906
        LD HL,(P_CMD)               ; 065C  2AD803
        PUSH HL                     ; 065F  E5
        CALL OPTIONS                ; 0660  CD1C05
        POP BC                      ; 0663  C1
        LD HL,(P_CMD)               ; 0664  2AD803
        LD (HL),0                   ; 0667  3600
PA_PATH:
        LD HL,(P_CMD)               ; 0669  2AD803
        LD (P_SRC),HL               ; 066C  22D603
        LD HL,PATHBUF               ; 066F  214C01
        LD (P_DST),HL               ; 0672  22DA03
PA_CPY:
        LD HL,(P_DST)               ; 0675  2ADA03
        INC HL                      ; 0678  23
        LD (P_DST),HL               ; 0679  22DA03
        DEC HL                      ; 067C  2B
        PUSH HL                     ; 067D  E5
        LD HL,(P_SRC)               ; 067E  2AD603
        CALL LDB                    ; 0681  CD0917
        POP DE                      ; 0684  D1
        LD A,L                      ; 0685  7D
        LD (DE),A                   ; 0686  12
        LD HL,(P_SRC)               ; 0687  2AD603
        INC HL                      ; 068A  23
        LD (P_SRC),HL               ; 068B  22D603
        DEC HL                      ; 068E  2B
        LD A,(HL)                   ; 068F  7E
        OR A                        ; 0690  B7
        JP NZ,PA_CPY                ; 0691  C27506
        LD HL,ARGFCB                ; 0694  217E02
        PUSH HL                     ; 0697  E5
        CALL ZERO48                 ; 0698  CD7A11
        POP BC                      ; 069B  C1
        LD HL,1                     ; 069C  210100
        PUSH HL                     ; 069F  E5          FISHC(0, PATHBUF, ARGFCB, 0, 1): útvonal elemzése
        LD HL,0                     ; 06A0  210000
        PUSH HL                     ; 06A3  E5
        LD HL,ARGFCB                ; 06A4  217E02
        PUSH HL                     ; 06A7  E5
        LD HL,PATHBUF               ; 06A8  214C01
        PUSH HL                     ; 06AB  E5
        LD HL,0                     ; 06AC  210000
        PUSH HL                     ; 06AF  E5
        CALL FISHC                  ; 06B0  CD5D14      FISH 01h: útvonalnév elemzése
        POP BC                      ; 06B3  C1
        POP BC                      ; 06B4  C1
        POP BC                      ; 06B5  C1
        POP BC                      ; 06B6  C1          B = az elemzés jelzőbitjei
        POP BC                      ; 06B7  C1
        LD HL,0Ah                   ; 06B8  210A00
        ADD HL,SP                   ; 06BB  39
        PUSH HL                     ; 06BC  E5
        LD HL,(R_BC)                ; 06BD  2A3A01
        EX DE,HL                    ; 06C0  EB
        LD HL,0100h                 ; 06C1  210001
        CALL C_UDIV                 ; 06C4  CD5217
        CALL STW                    ; 06C7  CD1417
        LD HL,(R_DE)                ; 06CA  2A3C01
        PUSH HL                     ; 06CD  E5
        LD HL,(R_HL)                ; 06CE  2A3E01
        CALL C_SUB                  ; 06D1  CDF716
        EX DE,HL                    ; 06D4  EB
        LD HL,(P_CMD)               ; 06D5  2AD803
        ADD HL,DE                   ; 06D8  19
        LD (P_CMD),HL               ; 06D9  22D803
PA_SP2:
        LD HL,(P_CMD)               ; 06DC  2AD803
        CALL LDB                    ; 06DF  CD0917
        LD DE,0FFE0h                ; 06E2  11E0FF
        ADD HL,DE                   ; 06E5  19
        LD A,H                      ; 06E6  7C
        OR L                        ; 06E7  B5
        JP NZ,PA_OPT2               ; 06E8  C2F606
        LD HL,(P_CMD)               ; 06EB  2AD803
        INC HL                      ; 06EE  23
        LD (P_CMD),HL               ; 06EF  22D803
        DEC HL                      ; 06F2  2B
        JP PA_SP2                   ; 06F3  C3DC06
PA_OPT2:
        LD HL,(P_CMD)               ; 06F6  2AD803
        CALL LDB                    ; 06F9  CD0917
        LD DE,0FFD1h                ; 06FC  11D1FF
        ADD HL,DE                   ; 06FF  19
        LD A,H                      ; 0700  7C
        OR L                        ; 0701  B5
        JP NZ,PA_EXTRA              ; 0702  C21007
        LD HL,(P_CMD)               ; 0705  2AD803
        PUSH HL                     ; 0708  E5
        CALL OPTIONS                ; 0709  CD1C05
        POP BC                      ; 070C  C1
        JP PA_DRV                   ; 070D  C32007
PA_EXTRA:
        LD HL,(P_CMD)               ; 0710  2AD803
        LD A,(HL)                   ; 0713  7E
        OR A                        ; 0714  B7
        JP Z,PA_DRV                 ; 0715  CA2007
        LD HL,008Eh                 ; 0718  218E00
        PUSH HL                     ; 071B  E5
        CALL EXIT                   ; 071C  CD4813
        POP BC                      ; 071F  C1
PA_DRV:
        LD A,(ARGDRV)               ; 0720  3A8502
        CALL C_SXT                  ; 0723  CD0A17
        LD (DRIVE),HL               ; 0726  224201
        LD HL,0Ah                   ; 0729  210A00
        ADD HL,SP                   ; 072C  39
        CALL LDW                    ; 072D  CD0F17
        LD H,0                      ; 0730  2600
        LD A,L                      ; 0732  7D
        AND 20h                     ; 0733  E620        bit 5: többértelmű név
        LD L,A                      ; 0735  6F
        LD A,H                      ; 0736  7C
        OR L                        ; 0737  B5
        JP Z,PA_UNIQ                ; 0738  CA4407
        LD HL,0FFFFh                ; 073B  21FFFF
        LD (AMBIG),HL               ; 073E  224401
        JP PA_TYPE                  ; 0741  C34A07
PA_UNIQ:
        LD HL,0                     ; 0744  210000
        LD (AMBIG),HL               ; 0747  224401
PA_TYPE:
        LD HL,00FFh                 ; 074A  21FF00
        LD A,L                      ; 074D  7D
        LD (ARGFCB),A               ; 074E  327E02
        LD HL,0Ah                   ; 0751  210A00
        ADD HL,SP                   ; 0754  39
        CALL LDW                    ; 0755  CD0F17      volt-e fájlnév vagy kiterjesztés?
        LD H,0                      ; 0758  2600
        LD A,L                      ; 075A  7D
        AND 18h                     ; 075B  E618
        LD L,A                      ; 075D  6F
        CALL C_NOT                  ; 075E  CD7216
        JP Z,PA_VOL                 ; 0761  CA9D07
        LD HL,0286h                 ; 0764  218602      nem: "???????????"
        LD (P_SRC),HL               ; 0767  22D603
        LD HL,0                     ; 076A  210000
        LD (P_I),HL                 ; 076D  22DE03
PA_Q1:
        LD HL,(P_I)                 ; 0770  2ADE03
        LD DE,7FF5h                 ; 0773  11F57F
        CALL C_CMPK                 ; 0776  CDB716
        JP C,PA_QEND                ; 0779  DA9707
        JP PA_Q3                    ; 077C  C38A07
PA_Q2:
        LD HL,(P_I)                 ; 077F  2ADE03
        INC HL                      ; 0782  23
        LD (P_I),HL                 ; 0783  22DE03
        DEC HL                      ; 0786  2B
        JP PA_Q1                    ; 0787  C37007
PA_Q3:
        LD HL,(P_SRC)               ; 078A  2AD603
        INC HL                      ; 078D  23
        LD (P_SRC),HL               ; 078E  22D603
        DEC HL                      ; 0791  2B
        LD (HL),3Fh                 ; 0792  363F
        JP PA_Q2                    ; 0794  C37F07
PA_QEND:
        LD HL,0FFFFh                ; 0797  21FFFF
        LD (AMBIG),HL               ; 079A  224401
PA_VOL:
        LD HL,ARGFCB                ; 079D  217E02      kötetnév
        PUSH HL                     ; 07A0  E5
        LD HL,PATFCB                ; 07A1  214E02
        PUSH HL                     ; 07A4  E5
        CALL COPY48                 ; 07A5  CDAD11
        POP BC                      ; 07A8  C1
        POP BC                      ; 07A9  C1
        LD HL,VOLNAME               ; 07AA  214903
        PUSH HL                     ; 07AD  E5
        LD HL,(DRIVE)               ; 07AE  2A4201
        PUSH HL                     ; 07B1  E5
        CALL GETVOL                 ; 07B2  CDFF12
        POP BC                      ; 07B5  C1
        POP BC                      ; 07B6  C1
        LD HL,(MN_VOL)              ; 07B7  2A3016
        PUSH HL                     ; 07BA  E5
        CALL PRTMSG                 ; 07BB  CD1715
        POP BC                      ; 07BE  C1
        LD HL,(DRIVE)               ; 07BF  2A4201
        DEC HL                      ; 07C2  2B
        LD DE,0041h                 ; 07C3  114100
        ADD HL,DE                   ; 07C6  19
        PUSH HL                     ; 07C7  E5
        CALL PUTCH                  ; 07C8  CDB614
        POP BC                      ; 07CB  C1
        LD A,(VOLNAME)              ; 07CC  3A4903
        OR A                        ; 07CF  B7
        JP Z,PA_NOVOL               ; 07D0  CAE607
        LD HL,(MN_IS)               ; 07D3  2A3216
        PUSH HL                     ; 07D6  E5
        CALL PRTMSG                 ; 07D7  CD1715
        POP BC                      ; 07DA  C1
        LD HL,VOLNAME               ; 07DB  214903
        PUSH HL                     ; 07DE  E5
        CALL PUTS                   ; 07DF  CDD414
        POP BC                      ; 07E2  C1
        JP PA_END                   ; 07E3  C3EE07
PA_NOVOL:
        LD HL,(MN_NONAME)           ; 07E6  2A3416
        PUSH HL                     ; 07E9  E5
        CALL PRTMSG                 ; 07EA  CD1715
        POP BC                      ; 07ED  C1
PA_END:
        CALL NEWLINE                ; 07EE  CDC314
        POP HL                      ; 07F1  E1
        LD (P_SRC),HL               ; 07F2  22D603
        POP HL                      ; 07F5  E1
        LD (P_CMD),HL               ; 07F6  22D803
        POP HL                      ; 07F9  E1
        LD (P_DST),HL               ; 07FA  22DA03
        POP HL                      ; 07FD  E1
        LD (P_LEN),HL               ; 07FE  22DC03
        POP HL                      ; 0801  E1
        LD (P_I),HL                 ; 0802  22DE03
        POP BC                      ; 0805  C1
        RET                         ; 0806  C9

;---------------------------------------------------------------------------
; EGY FÁJL SORA: név, "r" és "h" jel, méret; a méret hozzáadása az összeghez. PRTFILE(FCB)
;---------------------------------------------------------------------------
PRTFILE:
        LD HL,0                     ; 0807  210000
        LD (L_I),HL                 ; 080A  22FB03
PF_1:
        LD HL,(L_I)                 ; 080D  2AFB03
        LD DE,7FEAh                 ; 0810  11EA7F
        CALL C_CMPK                 ; 0813  CDB716
        JP C,PF_4                   ; 0816  DA3308
        JP PF_3                     ; 0819  C32708
PF_2:
        LD HL,(L_I)                 ; 081C  2AFB03
        INC HL                      ; 081F  23
        LD (L_I),HL                 ; 0820  22FB03
        DEC HL                      ; 0823  2B
        JP PF_1                     ; 0824  C30D08
PF_3:
        LD HL,(L_I)                 ; 0827  2AFB03
        LD DE,LINEBUF               ; 082A  11E003
        ADD HL,DE                   ; 082D  19
        LD (HL),20h                 ; 082E  3620
        JP PF_2                     ; 0830  C31C08
PF_4:
        LD HL,LINEBUF               ; 0833  21E003
        LD (L_DST),HL               ; 0836  22F903
        LD HL,2                     ; 0839  210200
        ADD HL,SP                   ; 083C  39
        CALL LDW                    ; 083D  CD0F17
        LD DE,8                     ; 0840  110800
        ADD HL,DE                   ; 0843  19
        LD (L_SRC),HL               ; 0844  22F703
        LD HL,0                     ; 0847  210000
        LD (L_I),HL                 ; 084A  22FB03
PF_5:
        LD HL,(L_I)                 ; 084D  2AFB03
        LD DE,7FF5h                 ; 0850  11F57F
        CALL C_CMPK                 ; 0853  CDB716
        JP C,PF_11                  ; 0856  DABD08
        JP PF_7                     ; 0859  C36708
PF_6:
        LD HL,(L_I)                 ; 085C  2AFB03
        INC HL                      ; 085F  23
        LD (L_I),HL                 ; 0860  22FB03
        DEC HL                      ; 0863  2B
        JP PF_5                     ; 0864  C34D08
PF_7:
        LD HL,(L_I)                 ; 0867  2AFB03
        LD DE,0FFF8h                ; 086A  11F8FF
        ADD HL,DE                   ; 086D  19
        CALL C_NOT                  ; 086E  CD7216
        JP Z,PF_8                   ; 0871  CA8108
        LD HL,(L_SRC)               ; 0874  2AF703
        CALL LDB                    ; 0877  CD0917
        LD DE,0FFE0h                ; 087A  11E0FF
        ADD HL,DE                   ; 087D  19
        CALL C_BOOL                 ; 087E  CD5616
PF_8:
        CALL C_BOOL                 ; 0881  CD5616      a 8. karakter után pont
        JP Z,PF_9                   ; 0884  CA9108
        LD HL,(L_DST)               ; 0887  2AF903
        INC HL                      ; 088A  23
        LD (L_DST),HL               ; 088B  22F903
        DEC HL                      ; 088E  2B
        LD (HL),2Eh                 ; 088F  362E
PF_9:
        LD HL,(L_SRC)               ; 0891  2AF703
        CALL LDB                    ; 0894  CD0917
        LD DE,0FFE0h                ; 0897  11E0FF
        ADD HL,DE                   ; 089A  19
        LD A,H                      ; 089B  7C
        OR L                        ; 089C  B5
        JP Z,PF_10                  ; 089D  CAB208
        LD HL,(L_DST)               ; 08A0  2AF903
        INC HL                      ; 08A3  23
        LD (L_DST),HL               ; 08A4  22F903
        DEC HL                      ; 08A7  2B
        PUSH HL                     ; 08A8  E5
        LD HL,(L_SRC)               ; 08A9  2AF703
        CALL LDB                    ; 08AC  CD0917
        POP DE                      ; 08AF  D1
        LD A,L                      ; 08B0  7D
        LD (DE),A                   ; 08B1  12
PF_10:
        LD HL,(L_SRC)               ; 08B2  2AF703
        INC HL                      ; 08B5  23
        LD (L_SRC),HL               ; 08B6  22F703
        DEC HL                      ; 08B9  2B
        JP PF_6                     ; 08BA  C35C08
PF_11:
        LD HL,LINEATR               ; 08BD  21ED03
        LD (L_DST),HL               ; 08C0  22F903
        LD HL,2                     ; 08C3  210200
        ADD HL,SP                   ; 08C6  39
        CALL LDW                    ; 08C7  CD0F17
        LD DE,0013h                 ; 08CA  111300
        ADD HL,DE                   ; 08CD  19
        CALL LDB                    ; 08CE  CD0917
        PUSH HL                     ; 08D1  E5
        CALL ISRO                   ; 08D2  CD7F13
        POP BC                      ; 08D5  C1
        LD A,H                      ; 08D6  7C
        OR L                        ; 08D7  B5
        JP Z,PF_12                  ; 08D8  CAE508      'r' = csak olvasható
        LD HL,(L_DST)               ; 08DB  2AF903
        DEC HL                      ; 08DE  2B
        LD (L_DST),HL               ; 08DF  22F903
        INC HL                      ; 08E2  23
        LD (HL),72h                 ; 08E3  3672
PF_12:
        LD HL,2                     ; 08E5  210200
        ADD HL,SP                   ; 08E8  39
        CALL LDW                    ; 08E9  CD0F17
        LD DE,0013h                 ; 08EC  111300
        ADD HL,DE                   ; 08EF  19
        CALL LDB                    ; 08F0  CD0917
        PUSH HL                     ; 08F3  E5
        CALL ISHID                  ; 08F4  CD7113
        POP BC                      ; 08F7  C1
        LD A,H                      ; 08F8  7C
        OR L                        ; 08F9  B5
        JP Z,PF_13                  ; 08FA  CA0209
        LD HL,(L_DST)               ; 08FD  2AF903      'h' = rejtett
        LD (HL),68h                 ; 0900  3668
PF_13:
        LD HL,0020h                 ; 0902  212000
        PUSH HL                     ; 0905  E5
        LD HL,4                     ; 0906  210400
        ADD HL,SP                   ; 0909  39
        CALL LDW                    ; 090A  CD0F17
        LD DE,8                     ; 090D  110800
        ADD HL,DE                   ; 0910  19
        LD DE,001Ch                 ; 0911  111C00
        ADD HL,DE                   ; 0914  19
        PUSH HL                     ; 0915  E5
        LD HL,LINESIZ               ; 0916  21EE03
        PUSH HL                     ; 0919  E5
        CALL FMT32                  ; 091A  CD1610
        POP BC                      ; 091D  C1
        POP BC                      ; 091E  C1
        POP BC                      ; 091F  C1
        LD HL,LINEBUF               ; 0920  21E003
        PUSH HL                     ; 0923  E5
        CALL PUTS                   ; 0924  CDD414
        POP BC                      ; 0927  C1
        CALL NEWLINE                ; 0928  CDC314
        LD HL,TOTAL                 ; 092B  214801
        PUSH HL                     ; 092E  E5
        LD HL,4                     ; 092F  210400
        ADD HL,SP                   ; 0932  39
        CALL LDW                    ; 0933  CD0F17
        LD DE,8                     ; 0936  110800
        ADD HL,DE                   ; 0939  19
        LD DE,001Ch                 ; 093A  111C00
        ADD HL,DE                   ; 093D  19
        PUSH HL                     ; 093E  E5
        CALL ADD32C                 ; 093F  CDAE10
        POP BC                      ; 0942  C1
        POP BC                      ; 0943  C1
        RET                         ; 0944  C9

;---------------------------------------------------------------------------
; ELSŐ BEJEGYZÉS KERESÉSE. FINDFIRST(szint, találat, minta, útvonal)
; szint = 0: útvonalból keres, különben az útvonal helyén álló könyvtár-FCB-ből
;---------------------------------------------------------------------------
FINDFIRST:
        LD HL,(RES1)                ; 0945  2AFD03
        PUSH HL                     ; 0948  E5
        LD HL,4                     ; 0949  210400
        ADD HL,SP                   ; 094C  39
        CALL LDW                    ; 094D  CD0F17
        LD A,H                      ; 0950  7C
        OR L                        ; 0951  B5
        JP Z,FF_1                   ; 0952  CA6609
        LD HL,0Ah                   ; 0955  210A00
        ADD HL,SP                   ; 0958  39
        CALL LDW                    ; 0959  CD0F17
        PUSH HL                     ; 095C  E5
        LD HL,WFCB1                 ; 095D  21AE02
        PUSH HL                     ; 0960  E5
        CALL COPY48                 ; 0961  CDAD11
        POP BC                      ; 0964  C1
        POP BC                      ; 0965  C1
FF_1:
        LD HL,8                     ; 0966  210800
        ADD HL,SP                   ; 0969  39
        CALL LDW                    ; 096A  CD0F17
        PUSH HL                     ; 096D  E5
        LD HL,WFCB2                 ; 096E  21DE02
        PUSH HL                     ; 0971  E5
        CALL COPY48                 ; 0972  CDAD11
        POP BC                      ; 0975  C1
        POP BC                      ; 0976  C1
        LD HL,WFCB3                 ; 0977  210E03
        PUSH HL                     ; 097A  E5
        CALL ZERO48                 ; 097B  CD7A11
        POP BC                      ; 097E  C1
        LD HL,4                     ; 097F  210400
        ADD HL,SP                   ; 0982  39
        CALL LDW                    ; 0983  CD0F17
        LD A,H                      ; 0986  7C
        OR L                        ; 0987  B5
        JP Z,FF_2                   ; 0988  CAAD09
        LD HL,4                     ; 098B  210400
        PUSH HL                     ; 098E  E5
        LD HL,WFCB3                 ; 098F  210E03
        PUSH HL                     ; 0992  E5
        LD HL,WFCB2                 ; 0993  21DE02
        PUSH HL                     ; 0996  E5
        LD HL,WFCB1                 ; 0997  21AE02
        PUSH HL                     ; 099A  E5
        LD HL,0                     ; 099B  210000
        PUSH HL                     ; 099E  E5
        CALL FISHC                  ; 099F  CD5D14      FISH 04h: első keresése
        POP BC                      ; 09A2  C1
        POP BC                      ; 09A3  C1
        POP BC                      ; 09A4  C1
        POP BC                      ; 09A5  C1
        POP BC                      ; 09A6  C1
        LD (RES1),HL                ; 09A7  22FD03
        JP FF_3                     ; 09AA  C3D009
FF_2:
        LD HL,4                     ; 09AD  210400
        PUSH HL                     ; 09B0  E5
        LD HL,WFCB3                 ; 09B1  210E03
        PUSH HL                     ; 09B4  E5
        LD HL,WFCB2                 ; 09B5  21DE02
        PUSH HL                     ; 09B8  E5
        LD HL,0010h                 ; 09B9  211000
        ADD HL,SP                   ; 09BC  39
        CALL LDW                    ; 09BD  CD0F17
        PUSH HL                     ; 09C0  E5
        LD HL,0                     ; 09C1  210000
        PUSH HL                     ; 09C4  E5
        CALL FISHC                  ; 09C5  CD5D14      FISH 04h: első keresése
        POP BC                      ; 09C8  C1
        POP BC                      ; 09C9  C1
        POP BC                      ; 09CA  C1
        POP BC                      ; 09CB  C1
        POP BC                      ; 09CC  C1
        LD (RES1),HL                ; 09CD  22FD03
FF_3:
        LD HL,WFCB3                 ; 09D0  210E03
        PUSH HL                     ; 09D3  E5
        LD HL,8                     ; 09D4  210800
        ADD HL,SP                   ; 09D7  39
        CALL LDW                    ; 09D8  CD0F17
        PUSH HL                     ; 09DB  E5
        CALL COPY48                 ; 09DC  CDAD11
        POP BC                      ; 09DF  C1
        POP BC                      ; 09E0  C1
        LD HL,WFCB2                 ; 09E1  21DE02
        PUSH HL                     ; 09E4  E5
        LD HL,0Ah                   ; 09E5  210A00
        ADD HL,SP                   ; 09E8  39
        CALL LDW                    ; 09E9  CD0F17
        PUSH HL                     ; 09EC  E5
        CALL COPY48                 ; 09ED  CDAD11
        POP BC                      ; 09F0  C1
        POP BC                      ; 09F1  C1
        LD HL,(RES1)                ; 09F2  2AFD03
        EX DE,HL                    ; 09F5  EB
        POP HL                      ; 09F6  E1
        LD (RES1),HL                ; 09F7  22FD03
        EX DE,HL                    ; 09FA  EB
        RET                         ; 09FB  C9

;---------------------------------------------------------------------------
; KÖVETKEZŐ BEJEGYZÉS. FINDNEXT(találat, minta)
;---------------------------------------------------------------------------
FINDNEXT:
        LD HL,(RES2)                ; 09FC  2AFF03
        PUSH HL                     ; 09FF  E5
        LD HL,6                     ; 0A00  210600
        ADD HL,SP                   ; 0A03  39
        CALL LDW                    ; 0A04  CD0F17
        PUSH HL                     ; 0A07  E5
        LD HL,WFCB1                 ; 0A08  21AE02
        PUSH HL                     ; 0A0B  E5
        CALL COPY48                 ; 0A0C  CDAD11
        POP BC                      ; 0A0F  C1
        POP BC                      ; 0A10  C1
        LD HL,WFCB2                 ; 0A11  21DE02
        PUSH HL                     ; 0A14  E5
        CALL ZERO48                 ; 0A15  CD7A11
        POP BC                      ; 0A18  C1
        LD HL,5                     ; 0A19  210500
        PUSH HL                     ; 0A1C  E5
        LD HL,WFCB2                 ; 0A1D  21DE02
        PUSH HL                     ; 0A20  E5
        LD HL,WFCB1                 ; 0A21  21AE02
        PUSH HL                     ; 0A24  E5
        LD HL,0                     ; 0A25  210000
        PUSH HL                     ; 0A28  E5
        LD HL,0                     ; 0A29  210000
        PUSH HL                     ; 0A2C  E5
        CALL FISHC                  ; 0A2D  CD5D14      FISH 05h: következő keresése
        POP BC                      ; 0A30  C1
        POP BC                      ; 0A31  C1
        POP BC                      ; 0A32  C1
        POP BC                      ; 0A33  C1
        POP BC                      ; 0A34  C1
        LD (RES2),HL                ; 0A35  22FF03
        LD HL,WFCB1                 ; 0A38  21AE02
        PUSH HL                     ; 0A3B  E5
        LD HL,8                     ; 0A3C  210800
        ADD HL,SP                   ; 0A3F  39
        CALL LDW                    ; 0A40  CD0F17
        PUSH HL                     ; 0A43  E5
        CALL COPY48                 ; 0A44  CDAD11
        POP BC                      ; 0A47  C1
        POP BC                      ; 0A48  C1
        LD HL,WFCB2                 ; 0A49  21DE02
        PUSH HL                     ; 0A4C  E5
        LD HL,6                     ; 0A4D  210600
        ADD HL,SP                   ; 0A50  39
        CALL LDW                    ; 0A51  CD0F17
        PUSH HL                     ; 0A54  E5
        CALL COPY48                 ; 0A55  CDAD11
        POP BC                      ; 0A58  C1
        POP BC                      ; 0A59  C1
        LD HL,(RES2)                ; 0A5A  2AFF03
        EX DE,HL                    ; 0A5D  EB
        POP HL                      ; 0A5E  E1
        LD (RES2),HL                ; 0A5F  22FF03
        EX DE,HL                    ; 0A62  EB
        RET                         ; 0A63  C9

;---------------------------------------------------------------------------
; NÉV ÁTALAKÍTÁSA "NÉV.KIT" ALAKRA. FMTNAME(cél, FCB-név)
;---------------------------------------------------------------------------
FMTNAME:
        LD HL,(FN_I)                ; 0A64  2A0104
        PUSH HL                     ; 0A67  E5
        LD HL,0                     ; 0A68  210000
        LD (FN_I),HL                ; 0A6B  220104
FN_1:
        LD HL,(FN_I)                ; 0A6E  2A0104
        LD DE,7FF5h                 ; 0A71  11F57F
        CALL C_CMPK                 ; 0A74  CDB716
        JP C,FN_7                   ; 0A77  DAF90A
        JP FN_3                     ; 0A7A  C3880A
FN_2:
        LD HL,(FN_I)                ; 0A7D  2A0104
        INC HL                      ; 0A80  23
        LD (FN_I),HL                ; 0A81  220104
        DEC HL                      ; 0A84  2B
        JP FN_1                     ; 0A85  C36E0A
FN_3:
        LD HL,(FN_I)                ; 0A88  2A0104
        LD DE,0FFF8h                ; 0A8B  11F8FF
        ADD HL,DE                   ; 0A8E  19
        CALL C_NOT                  ; 0A8F  CD7216
        JP Z,FN_4                   ; 0A92  CAA60A
        LD HL,6                     ; 0A95  210600
        ADD HL,SP                   ; 0A98  39
        CALL LDW                    ; 0A99  CD0F17
        CALL LDB                    ; 0A9C  CD0917
        LD DE,0FFE0h                ; 0A9F  11E0FF
        ADD HL,DE                   ; 0AA2  19
        CALL C_BOOL                 ; 0AA3  CD5616
FN_4:
        CALL C_BOOL                 ; 0AA6  CD5616
        JP Z,FN_5                   ; 0AA9  CABB0A
        LD HL,4                     ; 0AAC  210400
        ADD HL,SP                   ; 0AAF  39
        PUSH HL                     ; 0AB0  E5
        CALL LDW                    ; 0AB1  CD0F17
        INC HL                      ; 0AB4  23
        CALL STW                    ; 0AB5  CD1417
        DEC HL                      ; 0AB8  2B
        LD (HL),2Eh                 ; 0AB9  362E
FN_5:
        LD HL,6                     ; 0ABB  210600
        ADD HL,SP                   ; 0ABE  39
        CALL LDW                    ; 0ABF  CD0F17
        CALL LDB                    ; 0AC2  CD0917
        LD DE,0FFE0h                ; 0AC5  11E0FF
        ADD HL,DE                   ; 0AC8  19
        LD A,H                      ; 0AC9  7C
        OR L                        ; 0ACA  B5
        JP Z,FN_6                   ; 0ACB  CAE90A
        LD HL,4                     ; 0ACE  210400
        ADD HL,SP                   ; 0AD1  39
        PUSH HL                     ; 0AD2  E5
        CALL LDW                    ; 0AD3  CD0F17
        INC HL                      ; 0AD6  23
        CALL STW                    ; 0AD7  CD1417
        DEC HL                      ; 0ADA  2B
        PUSH HL                     ; 0ADB  E5
        LD HL,8                     ; 0ADC  210800
        ADD HL,SP                   ; 0ADF  39
        CALL LDW                    ; 0AE0  CD0F17
        CALL LDB                    ; 0AE3  CD0917
        POP DE                      ; 0AE6  D1
        LD A,L                      ; 0AE7  7D
        LD (DE),A                   ; 0AE8  12
FN_6:
        LD HL,6                     ; 0AE9  210600
        ADD HL,SP                   ; 0AEC  39
        PUSH HL                     ; 0AED  E5
        CALL LDW                    ; 0AEE  CD0F17
        INC HL                      ; 0AF1  23
        CALL STW                    ; 0AF2  CD1417
        DEC HL                      ; 0AF5  2B
        JP FN_2                     ; 0AF6  C37D0A
FN_7:
        LD HL,4                     ; 0AF9  210400
        ADD HL,SP                   ; 0AFC  39
        CALL LDW                    ; 0AFD  CD0F17
        LD (HL),0                   ; 0B00  3600
        POP HL                      ; 0B02  E1
        LD (FN_I),HL                ; 0B03  220104
        RET                         ; 0B06  C9

;---------------------------------------------------------------------------
; A KIÍRT ÚTVONAL MÓDOSÍTÁSA. PATHADD(név): ".." az utolsó tagot levágja, "." nem változtat, más név a végére kerül
;---------------------------------------------------------------------------
PATHADD:
        LD HL,CURPATH               ; 0B07  21CD01
        LD (PA_P),HL                ; 0B0A  220304
PD_1:
        LD HL,(PA_P)                ; 0B0D  2A0304
        LD A,(HL)                   ; 0B10  7E
        OR A                        ; 0B11  B7
        JP Z,PD_2                   ; 0B12  CA200B
        LD HL,(PA_P)                ; 0B15  2A0304
        INC HL                      ; 0B18  23
        LD (PA_P),HL                ; 0B19  220304
        DEC HL                      ; 0B1C  2B
        JP PD_1                     ; 0B1D  C30D0B
PD_2:
        LD HL,2                     ; 0B20  210200
        ADD HL,SP                   ; 0B23  39
        CALL LDW                    ; 0B24  CD0F17
        PUSH HL                     ; 0B27  E5
        LD HL,S_DOTDOT              ; 0B28  218915
        PUSH HL                     ; 0B2B  E5
        CALL STREQ                  ; 0B2C  CDBE10
        POP BC                      ; 0B2F  C1
        POP BC                      ; 0B30  C1
        LD A,H                      ; 0B31  7C
        OR L                        ; 0B32  B5
        JP Z,PD_7                   ; 0B33  CA9A0B
        LD A,(CURPATH)              ; 0B36  3ACD01
        CALL C_SXT                  ; 0B39  CD0A17
        LD DE,0FFA4h                ; 0B3C  11A4FF
        ADD HL,DE                   ; 0B3F  19
        CALL C_NOT                  ; 0B40  CD7216
        JP Z,PD_3                   ; 0B43  CA4F0B
        LD A,(V01CE)                ; 0B46  3ACE01
        CALL C_SXT                  ; 0B49  CD0A17
        CALL C_NOT                  ; 0B4C  CD7216
PD_3:
        CALL C_BOOL                 ; 0B4F  CD5616
        CALL C_NOT                  ; 0B52  CD7216
        JP Z,PD_6                   ; 0B55  CA970B
        LD HL,(PA_P)                ; 0B58  2A0304
        DEC HL                      ; 0B5B  2B
        LD (PA_P),HL                ; 0B5C  220304
PD_4:
        LD HL,(PA_P)                ; 0B5F  2A0304
        CALL LDB                    ; 0B62  CD0917
        LD DE,0FFA4h                ; 0B65  11A4FF
        ADD HL,DE                   ; 0B68  19
        LD A,H                      ; 0B69  7C
        OR L                        ; 0B6A  B5
        JP Z,PD_5                   ; 0B6B  CA790B
        LD HL,(PA_P)                ; 0B6E  2A0304
        DEC HL                      ; 0B71  2B
        LD (PA_P),HL                ; 0B72  220304
        INC HL                      ; 0B75  23
        JP PD_4                     ; 0B76  C35F0B
PD_5:
        LD HL,(PA_P)                ; 0B79  2A0304
        LD (HL),0                   ; 0B7C  3600
        LD A,(CURPATH)              ; 0B7E  3ACD01
        CALL C_SXT                  ; 0B81  CD0A17
        LD A,H                      ; 0B84  7C
        OR L                        ; 0B85  B5
        JP NZ,PD_6                  ; 0B86  C2970B
        LD HL,005Ch                 ; 0B89  215C00
        LD A,L                      ; 0B8C  7D
        LD (CURPATH),A              ; 0B8D  32CD01
        LD HL,0                     ; 0B90  210000
        LD A,L                      ; 0B93  7D
        LD (V01CE),A                ; 0B94  32CE01
PD_6:
        JP PD_RET                   ; 0B97  C3DD0B
PD_7:
        LD HL,2                     ; 0B9A  210200
        ADD HL,SP                   ; 0B9D  39
        CALL LDW                    ; 0B9E  CD0F17
        PUSH HL                     ; 0BA1  E5
        LD HL,S_DOT                 ; 0BA2  218A15
        PUSH HL                     ; 0BA5  E5
        CALL STREQ                  ; 0BA6  CDBE10
        POP BC                      ; 0BA9  C1
        POP BC                      ; 0BAA  C1
        CALL C_NOT                  ; 0BAB  CD7216
        JP Z,PD_RET                 ; 0BAE  CADD0B
        LD HL,(PA_P)                ; 0BB1  2A0304
        DEC HL                      ; 0BB4  2B
        CALL LDB                    ; 0BB5  CD0917
        LD DE,0FFA4h                ; 0BB8  11A4FF
        ADD HL,DE                   ; 0BBB  19
        CALL C_BOOL                 ; 0BBC  CD5616
        JP Z,PD_8                   ; 0BBF  CACC0B
        LD HL,(PA_P)                ; 0BC2  2A0304
        INC HL                      ; 0BC5  23
        LD (PA_P),HL                ; 0BC6  220304
        DEC HL                      ; 0BC9  2B
        LD (HL),5Ch                 ; 0BCA  365C
PD_8:
        LD HL,2                     ; 0BCC  210200
        ADD HL,SP                   ; 0BCF  39
        CALL LDW                    ; 0BD0  CD0F17
        PUSH HL                     ; 0BD3  E5
        LD HL,(PA_P)                ; 0BD4  2A0304
        PUSH HL                     ; 0BD7  E5
        CALL STRCPY                 ; 0BD8  CD1111
        POP BC                      ; 0BDB  C1
        POP BC                      ; 0BDC  C1
PD_RET:
        RET                         ; 0BDD  C9

;---------------------------------------------------------------------------
; A KÖNYVTÁRFA BEJÁRÁSA. TREE(minta-FCB, útvonal vagy könyvtár-FCB, szint)
; Előbb a mintára illő fájlokat írja ki, majd minden alkönyvtárra önmagát hívja.
; Minden szint 48 bájtot foglal a kupacon a talált FCB-nek.
;---------------------------------------------------------------------------
TREE:
        PUSH BC                     ; 0BDE  C5
        LD HL,0                     ; 0BDF  210000
        ADD HL,SP                   ; 0BE2  39
        PUSH HL                     ; 0BE3  E5
        LD HL,0030h                 ; 0BE4  213000
        PUSH HL                     ; 0BE7  E5
        CALL SBRK                   ; 0BE8  CDBD17
        POP BC                      ; 0BEB  C1
        CALL STW                    ; 0BEC  CD1417
        LD HL,0                     ; 0BEF  210000
        ADD HL,SP                   ; 0BF2  39
        CALL LDW                    ; 0BF3  CD0F17
        INC HL                      ; 0BF6  23
        LD A,H                      ; 0BF7  7C
        OR L                        ; 0BF8  B5
        JP NZ,TR_1                  ; 0BF9  C2040C
        LD HL,008Ch                 ; 0BFC  218C00
        PUSH HL                     ; 0BFF  E5
        CALL EXIT                   ; 0C00  CD4813      .NORAM
        POP BC                      ; 0C03  C1
TR_1:
        LD HL,0                     ; 0C04  210000
        LD (T_I),HL                 ; 0C07  220904
TR_2:
        LD HL,(T_I)                 ; 0C0A  2A0904
        LD DE,7FF5h                 ; 0C0D  11F57F
        CALL C_CMPK                 ; 0C10  CDB716
        JP C,TR_5                   ; 0C13  DA490C
        JP TR_4                     ; 0C16  C3240C
TR_3:
        LD HL,(T_I)                 ; 0C19  2A0904
        INC HL                      ; 0C1C  23
        LD (T_I),HL                 ; 0C1D  220904
        DEC HL                      ; 0C20  2B
        JP TR_2                     ; 0C21  C30A0C
TR_4:
        LD HL,(T_I)                 ; 0C24  2A0904      a névminta visszatöltése
        LD DE,8                     ; 0C27  110800
        ADD HL,DE                   ; 0C2A  19
        EX DE,HL                    ; 0C2B  EB
        LD HL,4                     ; 0C2C  210400
        ADD HL,SP                   ; 0C2F  39
        CALL LDW                    ; 0C30  CD0F17
        ADD HL,DE                   ; 0C33  19
        PUSH HL                     ; 0C34  E5
        LD HL,(T_I)                 ; 0C35  2A0904
        LD DE,8                     ; 0C38  110800
        ADD HL,DE                   ; 0C3B  19
        LD DE,PATFCB                ; 0C3C  114E02
        ADD HL,DE                   ; 0C3F  19
        CALL LDB                    ; 0C40  CD0917
        POP DE                      ; 0C43  D1
        LD A,L                      ; 0C44  7D
        LD (DE),A                   ; 0C45  12
        JP TR_3                     ; 0C46  C3190C
TR_5:
        LD HL,6                     ; 0C49  210600
        ADD HL,SP                   ; 0C4C  39
        CALL LDW                    ; 0C4D  CD0F17
        PUSH HL                     ; 0C50  E5
        LD HL,6                     ; 0C51  210600
        ADD HL,SP                   ; 0C54  39
        CALL LDW                    ; 0C55  CD0F17
        PUSH HL                     ; 0C58  E5
        LD HL,4                     ; 0C59  210400
        ADD HL,SP                   ; 0C5C  39
        CALL LDW                    ; 0C5D  CD0F17
        PUSH HL                     ; 0C60  E5
        LD HL,0Eh                   ; 0C61  210E00
        ADD HL,SP                   ; 0C64  39
        CALL LDW                    ; 0C65  CD0F17
        PUSH HL                     ; 0C68  E5
        CALL FINDFIRST              ; 0C69  CD4509
        POP BC                      ; 0C6C  C1
        POP BC                      ; 0C6D  C1
        POP BC                      ; 0C6E  C1          a legfelső szinten vagyunk?
        POP BC                      ; 0C6F  C1
        LD (T_ERR),HL               ; 0C70  220504
        LD HL,8                     ; 0C73  210800
        ADD HL,SP                   ; 0C76  39
        CALL LDW                    ; 0C77  CD0F17
        LD A,H                      ; 0C7A  7C
        OR L                        ; 0C7B  B5
        JP NZ,TR_FILES              ; 0C7C  C2D90D
        LD HL,(T_ERR)               ; 0C7F  2A0504
        LD A,H                      ; 0C82  7C
        OR L                        ; 0C83  B5
        JP Z,TR_6                   ; 0C84  CA910C
        LD HL,(T_ERR)               ; 0C87  2A0504
        LD DE,0FF5Fh                ; 0C8A  115FFF
        ADD HL,DE                   ; 0C8D  19
        CALL C_BOOL                 ; 0C8E  CD5616
TR_6:
        CALL C_BOOL                 ; 0C91  CD5616
        JP Z,TR_7                   ; 0C94  CA9F0C
        LD HL,(T_ERR)               ; 0C97  2A0504
        PUSH HL                     ; 0C9A  E5
        CALL EXIT                   ; 0C9B  CD4813
        POP BC                      ; 0C9E  C1
TR_7:
        LD HL,005Ch                 ; 0C9F  215C00      az aktuális útvonal a diszk-RAM-ból
        LD A,L                      ; 0CA2  7D
        LD (CURPATH),A              ; 0CA3  32CD01
        LD HL,(R_HL)                ; 0CA6  2A3E01
        PUSH HL                     ; 0CA9  E5
        LD HL,V01CE                 ; 0CAA  21CE01
        PUSH HL                     ; 0CAD  E5
        CALL CPYDRAM                ; 0CAE  CD5C11
        POP BC                      ; 0CB1  C1
        POP BC                      ; 0CB2  C1
        LD HL,0                     ; 0CB3  210000
        ADD HL,SP                   ; 0CB6  39
        CALL LDW                    ; 0CB7  CD0F17
        LD DE,0013h                 ; 0CBA  111300
        ADD HL,DE                   ; 0CBD  19
        CALL LDB                    ; 0CBE  CD0917
        LD (T_ATTR),HL              ; 0CC1  220704
        LD HL,(T_ATTR)              ; 0CC4  2A0704
        PUSH HL                     ; 0CC7  E5
        CALL ISDIR                  ; 0CC8  CD5213
        POP BC                      ; 0CCB  C1
        LD A,H                      ; 0CCC  7C
        OR L                        ; 0CCD  B5
        JP Z,TR_8                   ; 0CCE  CAD70C
        LD HL,(AMBIG)               ; 0CD1  2A4401
        CALL C_NOT                  ; 0CD4  CD7216
TR_8:
        CALL C_BOOL                 ; 0CD7  CD5616
        JP Z,TR_9                   ; 0CDA  CAE30C
        LD HL,(T_ERR)               ; 0CDD  2A0504
        CALL C_NOT                  ; 0CE0  CD7216
TR_9:
        CALL C_BOOL                 ; 0CE3  CD5616
        JP Z,TR_HEAD                ; 0CE6  CAAE0D      egyetlen könyvtárat adtunk meg: belépés
        LD HL,0                     ; 0CE9  210000
        ADD HL,SP                   ; 0CEC  39
        CALL LDW                    ; 0CED  CD0F17
        LD DE,8                     ; 0CF0  110800
        ADD HL,DE                   ; 0CF3  19
        PUSH HL                     ; 0CF4  E5
        LD HL,T_NAME                ; 0CF5  210B04
        PUSH HL                     ; 0CF8  E5
        CALL FMTNAME                ; 0CF9  CD640A
        POP BC                      ; 0CFC  C1
        POP BC                      ; 0CFD  C1
        LD HL,T_NAME                ; 0CFE  210B04
        PUSH HL                     ; 0D01  E5
        CALL PATHADD                ; 0D02  CD070B
        POP BC                      ; 0D05  C1
        LD HL,6                     ; 0D06  210600
        ADD HL,SP                   ; 0D09  39
        PUSH HL                     ; 0D0A  E5
        LD HL,0030h                 ; 0D0B  213000
        PUSH HL                     ; 0D0E  E5
        CALL SBRK                   ; 0D0F  CDBD17
        POP BC                      ; 0D12  C1
        CALL STW                    ; 0D13  CD1417
        LD HL,6                     ; 0D16  210600
        ADD HL,SP                   ; 0D19  39
        CALL LDW                    ; 0D1A  CD0F17
        INC HL                      ; 0D1D  23
        LD A,H                      ; 0D1E  7C
        OR L                        ; 0D1F  B5
        JP NZ,TR_10                 ; 0D20  C22B0D
        LD HL,008Ch                 ; 0D23  218C00
        PUSH HL                     ; 0D26  E5
        CALL EXIT                   ; 0D27  CD4813
        POP BC                      ; 0D2A  C1
TR_10:
        LD HL,4                     ; 0D2B  210400
        ADD HL,SP                   ; 0D2E  39
        CALL LDW                    ; 0D2F  CD0F17
        PUSH HL                     ; 0D32  E5
        LD HL,8                     ; 0D33  210800
        ADD HL,SP                   ; 0D36  39
        CALL LDW                    ; 0D37  CD0F17
        PUSH HL                     ; 0D3A  E5
        CALL COPY48                 ; 0D3B  CDAD11
        POP BC                      ; 0D3E  C1
        POP BC                      ; 0D3F  C1
        LD HL,00FEh                 ; 0D40  21FE00
        LD A,L                      ; 0D43  7D
        LD (PATFCB),A               ; 0D44  324E02
        LD HL,0                     ; 0D47  210000
        LD (T_I),HL                 ; 0D4A  220904
TR_11:
        LD HL,(T_I)                 ; 0D4D  2A0904
        LD DE,7FF5h                 ; 0D50  11F57F
        CALL C_CMPK                 ; 0D53  CDB716
        JP C,TR_14                  ; 0D56  DA770D
        JP TR_13                    ; 0D59  C3670D
TR_12:
        LD HL,(T_I)                 ; 0D5C  2A0904
        INC HL                      ; 0D5F  23
        LD (T_I),HL                 ; 0D60  220904
        DEC HL                      ; 0D63  2B
        JP TR_11                    ; 0D64  C34D0D
TR_13:
        LD HL,(T_I)                 ; 0D67  2A0904
        LD DE,8                     ; 0D6A  110800
        ADD HL,DE                   ; 0D6D  19
        LD DE,PATFCB                ; 0D6E  114E02
        ADD HL,DE                   ; 0D71  19
        LD (HL),3Fh                 ; 0D72  363F
        JP TR_12                    ; 0D74  C35C0D
TR_14:
        LD HL,PATFCB                ; 0D77  214E02
        PUSH HL                     ; 0D7A  E5
        LD HL,6                     ; 0D7B  210600
        ADD HL,SP                   ; 0D7E  39
        CALL LDW                    ; 0D7F  CD0F17
        PUSH HL                     ; 0D82  E5
        CALL COPY48                 ; 0D83  CDAD11
        POP BC                      ; 0D86  C1
        POP BC                      ; 0D87  C1
        LD HL,6                     ; 0D88  210600
        ADD HL,SP                   ; 0D8B  39
        CALL LDW                    ; 0D8C  CD0F17
        PUSH HL                     ; 0D8F  E5
        LD HL,6                     ; 0D90  210600
        ADD HL,SP                   ; 0D93  39
        CALL LDW                    ; 0D94  CD0F17
        PUSH HL                     ; 0D97  E5
        LD HL,4                     ; 0D98  210400
        ADD HL,SP                   ; 0D9B  39
        CALL LDW                    ; 0D9C  CD0F17
        PUSH HL                     ; 0D9F  E5
        LD HL,1                     ; 0DA0  210100
        PUSH HL                     ; 0DA3  E5
        CALL FINDFIRST              ; 0DA4  CD4509
        POP BC                      ; 0DA7  C1
        POP BC                      ; 0DA8  C1
        POP BC                      ; 0DA9  C1
        POP BC                      ; 0DAA  C1
        LD (T_ERR),HL               ; 0DAB  220504
TR_HEAD:
        LD HL,(C_OR)                ; 0DAE  2A3616      "X-Directory of d:\\útvonal"
        PUSH HL                     ; 0DB1  E5
        CALL PRTMSG                 ; 0DB2  CD1715
        POP BC                      ; 0DB5  C1
        LD HL,(DRIVE)               ; 0DB6  2A4201
        DEC HL                      ; 0DB9  2B
        LD DE,0041h                 ; 0DBA  114100
        ADD HL,DE                   ; 0DBD  19
        PUSH HL                     ; 0DBE  E5
        CALL PUTCH                  ; 0DBF  CDB614
        POP BC                      ; 0DC2  C1
        LD HL,003Ah                 ; 0DC3  213A00
        PUSH HL                     ; 0DC6  E5
        CALL PUTCH                  ; 0DC7  CDB614
        POP BC                      ; 0DCA  C1
        LD HL,CURPATH               ; 0DCB  21CD01
        PUSH HL                     ; 0DCE  E5
        CALL PUTS                   ; 0DCF  CDD414
        POP BC                      ; 0DD2  C1
        CALL NEWLINE                ; 0DD3  CDC314
        CALL NEWLINE                ; 0DD6  CDC314
TR_FILES:
        LD HL,(T_ERR)               ; 0DD9  2A0504      1. MENET: fájlok
        LD A,H                      ; 0DDC  7C
        OR L                        ; 0DDD  B5
        JP NZ,TR_18                 ; 0DDE  C2570E
        LD HL,0                     ; 0DE1  210000
        ADD HL,SP                   ; 0DE4  39
        CALL LDW                    ; 0DE5  CD0F17
        LD DE,0013h                 ; 0DE8  111300
        ADD HL,DE                   ; 0DEB  19
        CALL LDB                    ; 0DEC  CD0917
        LD (T_ATTR),HL              ; 0DEF  220704
        LD HL,(T_ATTR)              ; 0DF2  2A0704
        PUSH HL                     ; 0DF5  E5
        CALL ISFILE                 ; 0DF6  CD6013
        POP BC                      ; 0DF9  C1
        LD A,H                      ; 0DFA  7C
        OR L                        ; 0DFB  B5
        JP Z,TR_16                  ; 0DFC  CA150E
        LD HL,(OPT_H)               ; 0DFF  2A4601
        LD A,H                      ; 0E02  7C
        OR L                        ; 0E03  B5
        JP NZ,TR_15                 ; 0E04  C2120E
        LD HL,(T_ATTR)              ; 0E07  2A0704
        PUSH HL                     ; 0E0A  E5
        CALL ISHID                  ; 0E0B  CD7113
        POP BC                      ; 0E0E  C1
        CALL C_NOT                  ; 0E0F  CD7216
TR_15:
        CALL C_BOOL                 ; 0E12  CD5616
TR_16:
        CALL C_BOOL                 ; 0E15  CD5616
        JP Z,TR_17                  ; 0E18  CA3C0E      szintenként két szóköz behúzás
        LD HL,8                     ; 0E1B  210800
        ADD HL,SP                   ; 0E1E  39
        CALL LDW                    ; 0E1F  CD0F17
        ADD HL,HL                   ; 0E22  29
        PUSH HL                     ; 0E23  E5
        CALL SPACES                 ; 0E24  CDF914
        POP BC                      ; 0E27  C1
        LD HL,0                     ; 0E28  210000
        ADD HL,SP                   ; 0E2B  39
        CALL LDW                    ; 0E2C  CD0F17
        PUSH HL                     ; 0E2F  E5
        CALL PRTFILE                ; 0E30  CD0708
        POP BC                      ; 0E33  C1
        LD HL,(NFILES)              ; 0E34  2A3E03
        INC HL                      ; 0E37  23
        LD (NFILES),HL              ; 0E38  223E03
        DEC HL                      ; 0E3B  2B
TR_17:
        LD HL,4                     ; 0E3C  210400
        ADD HL,SP                   ; 0E3F  39
        CALL LDW                    ; 0E40  CD0F17
        PUSH HL                     ; 0E43  E5
        LD HL,2                     ; 0E44  210200
        ADD HL,SP                   ; 0E47  39
        CALL LDW                    ; 0E48  CD0F17
        PUSH HL                     ; 0E4B  E5
        CALL FINDNEXT               ; 0E4C  CDFC09
        POP BC                      ; 0E4F  C1
        POP BC                      ; 0E50  C1
        LD (T_ERR),HL               ; 0E51  220504
        JP TR_FILES                 ; 0E54  C3D90D
TR_18:
        LD HL,(T_ERR)               ; 0E57  2A0504      .NOFIL: nincs több
        LD DE,0FF5Fh                ; 0E5A  115FFF
        ADD HL,DE                   ; 0E5D  19
        LD A,H                      ; 0E5E  7C
        OR L                        ; 0E5F  B5
        JP Z,TR_DIRS                ; 0E60  CA6B0E
        LD HL,(T_ERR)               ; 0E63  2A0504
        PUSH HL                     ; 0E66  E5
        CALL EXIT                   ; 0E67  CD4813
        POP BC                      ; 0E6A  C1
TR_DIRS:
        LD HL,0                     ; 0E6B  210000      2. MENET: alkönyvtárak, "???????????" mintával
        LD (T_I),HL                 ; 0E6E  220904
TR_19:
        LD HL,(T_I)                 ; 0E71  2A0904
        LD DE,7FF5h                 ; 0E74  11F57F
        CALL C_CMPK                 ; 0E77  CDB716
        JP C,TR_22                  ; 0E7A  DAA00E
        JP TR_21                    ; 0E7D  C38B0E
TR_20:
        LD HL,(T_I)                 ; 0E80  2A0904
        INC HL                      ; 0E83  23
        LD (T_I),HL                 ; 0E84  220904
        DEC HL                      ; 0E87  2B
        JP TR_19                    ; 0E88  C3710E
TR_21:
        LD HL,(T_I)                 ; 0E8B  2A0904
        LD DE,8                     ; 0E8E  110800
        ADD HL,DE                   ; 0E91  19
        EX DE,HL                    ; 0E92  EB
        LD HL,4                     ; 0E93  210400
        ADD HL,SP                   ; 0E96  39
        CALL LDW                    ; 0E97  CD0F17
        ADD HL,DE                   ; 0E9A  19
        LD (HL),3Fh                 ; 0E9B  363F
        JP TR_20                    ; 0E9D  C3800E
TR_22:
        LD HL,4                     ; 0EA0  210400
        ADD HL,SP                   ; 0EA3  39
        CALL LDW                    ; 0EA4  CD0F17
        PUSH HL                     ; 0EA7  E5
        LD HL,0Ah                   ; 0EA8  210A00
        ADD HL,SP                   ; 0EAB  39
        CALL LDW                    ; 0EAC  CD0F17
        CALL C_NOT                  ; 0EAF  CD7216
        JP Z,TR_23                  ; 0EB2  CABE0E
        LD A,(PATFCB)               ; 0EB5  3A4E02
        CALL C_SXT                  ; 0EB8  CD0A17
        JP TR_24                    ; 0EBB  C3C10E
TR_23:
        LD HL,00FEh                 ; 0EBE  21FE00
TR_24:
        POP DE                      ; 0EC1  D1
        LD A,L                      ; 0EC2  7D
        LD (DE),A                   ; 0EC3  12
        LD HL,6                     ; 0EC4  210600
        ADD HL,SP                   ; 0EC7  39
        CALL LDW                    ; 0EC8  CD0F17
        PUSH HL                     ; 0ECB  E5
        LD HL,6                     ; 0ECC  210600
        ADD HL,SP                   ; 0ECF  39
        CALL LDW                    ; 0ED0  CD0F17
        PUSH HL                     ; 0ED3  E5
        LD HL,4                     ; 0ED4  210400
        ADD HL,SP                   ; 0ED7  39
        CALL LDW                    ; 0ED8  CD0F17
        PUSH HL                     ; 0EDB  E5
        LD HL,0Eh                   ; 0EDC  210E00
        ADD HL,SP                   ; 0EDF  39
        CALL LDW                    ; 0EE0  CD0F17
        PUSH HL                     ; 0EE3  E5
        CALL FINDFIRST              ; 0EE4  CD4509
        POP BC                      ; 0EE7  C1
        POP BC                      ; 0EE8  C1
        POP BC                      ; 0EE9  C1
        POP BC                      ; 0EEA  C1
        LD (T_ERR),HL               ; 0EEB  220504
TR_25:
        LD HL,(T_ERR)               ; 0EEE  2A0504
        LD A,H                      ; 0EF1  7C
        OR L                        ; 0EF2  B5
        JP NZ,TR_31                 ; 0EF3  C2D70F
        LD HL,0                     ; 0EF6  210000
        ADD HL,SP                   ; 0EF9  39
        CALL LDW                    ; 0EFA  CD0F17
        LD DE,0013h                 ; 0EFD  111300
        ADD HL,DE                   ; 0F00  19
        CALL LDB                    ; 0F01  CD0917
        LD (T_ATTR),HL              ; 0F04  220704
        LD HL,(T_ATTR)              ; 0F07  2A0704
        PUSH HL                     ; 0F0A  E5
        CALL ISDIR                  ; 0F0B  CD5213
        POP BC                      ; 0F0E  C1
        LD A,H                      ; 0F0F  7C
        OR L                        ; 0F10  B5
        JP Z,TR_26                  ; 0F11  CA290F
        LD HL,0                     ; 0F14  210000
        ADD HL,SP                   ; 0F17  39
        CALL LDW                    ; 0F18  CD0F17
        LD DE,8                     ; 0F1B  110800
        ADD HL,DE                   ; 0F1E  19
        CALL LDB                    ; 0F1F  CD0917
        LD DE,0FFD2h                ; 0F22  11D2FF
        ADD HL,DE                   ; 0F25  19
        CALL C_BOOL                 ; 0F26  CD5616
TR_26:
        CALL C_BOOL                 ; 0F29  CD5616
        JP Z,TR_28                  ; 0F2C  CA450F
        LD HL,(OPT_H)               ; 0F2F  2A4601
        LD A,H                      ; 0F32  7C
        OR L                        ; 0F33  B5
        JP NZ,TR_27                 ; 0F34  C2420F
        LD HL,(T_ATTR)              ; 0F37  2A0704
        PUSH HL                     ; 0F3A  E5
        CALL ISHID                  ; 0F3B  CD7113
        POP BC                      ; 0F3E  C1
        CALL C_NOT                  ; 0F3F  CD7216
TR_27:
        CALL C_BOOL                 ; 0F42  CD5616
TR_28:
        CALL C_BOOL                 ; 0F45  CD5616
        JP Z,TR_30                  ; 0F48  CABC0F
        LD HL,8                     ; 0F4B  210800
        ADD HL,SP                   ; 0F4E  39
        CALL LDW                    ; 0F4F  CD0F17
        ADD HL,HL                   ; 0F52  29
        PUSH HL                     ; 0F53  E5
        CALL SPACES                 ; 0F54  CDF914
        POP BC                      ; 0F57  C1
        LD HL,0                     ; 0F58  210000
        ADD HL,SP                   ; 0F5B  39
        CALL LDW                    ; 0F5C  CD0F17
        LD DE,8                     ; 0F5F  110800
        ADD HL,DE                   ; 0F62  19
        PUSH HL                     ; 0F63  E5
        LD HL,T_NAME                ; 0F64  210B04
        PUSH HL                     ; 0F67  E5
        CALL FMTNAME                ; 0F68  CD640A
        POP BC                      ; 0F6B  C1
        POP BC                      ; 0F6C  C1
        LD HL,T_NAME                ; 0F6D  210B04
        PUSH HL                     ; 0F70  E5
        CALL PATHADD                ; 0F71  CD070B
        POP BC                      ; 0F74  C1
        LD HL,CURPATH               ; 0F75  21CD01
        PUSH HL                     ; 0F78  E5
        CALL PUTS                   ; 0F79  CDD414
        POP BC                      ; 0F7C  C1
        LD HL,(T_ATTR)              ; 0F7D  2A0704
        PUSH HL                     ; 0F80  E5
        CALL ISHID                  ; 0F81  CD7113
        POP BC                      ; 0F84  C1
        LD A,H                      ; 0F85  7C
        OR L                        ; 0F86  B5
        JP Z,TR_29                  ; 0F87  CA920F
        LD HL,S_HID                 ; 0F8A  218C15
        PUSH HL                     ; 0F8D  E5
        CALL PUTS                   ; 0F8E  CDD414
        POP BC                      ; 0F91  C1
TR_29:
        CALL NEWLINE                ; 0F92  CDC314      önhívás eggyel mélyebb szinten
        LD HL,8                     ; 0F95  210800
        ADD HL,SP                   ; 0F98  39
        CALL LDW                    ; 0F99  CD0F17
        INC HL                      ; 0F9C  23
        PUSH HL                     ; 0F9D  E5
        LD HL,6                     ; 0F9E  210600
        ADD HL,SP                   ; 0FA1  39
        CALL LDW                    ; 0FA2  CD0F17
        PUSH HL                     ; 0FA5  E5
        LD HL,4                     ; 0FA6  210400
        ADD HL,SP                   ; 0FA9  39
        CALL LDW                    ; 0FAA  CD0F17
        PUSH HL                     ; 0FAD  E5
        CALL TREE                   ; 0FAE  CDDE0B
        POP BC                      ; 0FB1  C1
        POP BC                      ; 0FB2  C1
        POP BC                      ; 0FB3  C1
        LD HL,S_DOTDOT              ; 0FB4  218915
        PUSH HL                     ; 0FB7  E5
        CALL PATHADD                ; 0FB8  CD070B
        POP BC                      ; 0FBB  C1
TR_30:
        LD HL,4                     ; 0FBC  210400
        ADD HL,SP                   ; 0FBF  39
        CALL LDW                    ; 0FC0  CD0F17
        PUSH HL                     ; 0FC3  E5
        LD HL,2                     ; 0FC4  210200
        ADD HL,SP                   ; 0FC7  39
        CALL LDW                    ; 0FC8  CD0F17
        PUSH HL                     ; 0FCB  E5
        CALL FINDNEXT               ; 0FCC  CDFC09
        POP BC                      ; 0FCF  C1
        POP BC                      ; 0FD0  C1
        LD (T_ERR),HL               ; 0FD1  220504
        JP TR_25                    ; 0FD4  C3EE0E
TR_31:
        LD HL,(T_ERR)               ; 0FD7  2A0504
        LD DE,0FF5Fh                ; 0FDA  115FFF
        ADD HL,DE                   ; 0FDD  19
        LD A,H                      ; 0FDE  7C
        OR L                        ; 0FDF  B5
        JP Z,TR_32                  ; 0FE0  CAEB0F
        LD HL,(T_ERR)               ; 0FE3  2A0504
        PUSH HL                     ; 0FE6  E5
        CALL EXIT                   ; 0FE7  CD4813
        POP BC                      ; 0FEA  C1
TR_32:
        LD HL,0                     ; 0FEB  210000      a kupacterület visszaadása
        ADD HL,SP                   ; 0FEE  39
        CALL LDW                    ; 0FEF  CD0F17
        PUSH HL                     ; 0FF2  E5
        CALL BRK                    ; 0FF3  CDE717
        POP BC                      ; 0FF6  C1
        POP BC                      ; 0FF7  C1
        RET                         ; 0FF8  C9

;---------------------------------------------------------------------------
; 32 BITES SZÁM LÉPTETÉSE JOBBRA. SHR32(cím, bitszám)
;---------------------------------------------------------------------------
SHR32:
        POP IX                      ; 0FF9  DDE1
        POP BC                      ; 0FFB  C1
        POP HL                      ; 0FFC  E1
        PUSH HL                     ; 0FFD  E5
        PUSH BC                     ; 0FFE  C5
        PUSH IX                     ; 0FFF  DDE5
        LD DE,3                     ; 1001  110300
        ADD HL,DE                   ; 1004  19
SH_1:
        SRL (HL)                    ; 1005  CB3E
        LD B,E                      ; 1007  43
SH_2:
        DEC HL                      ; 1008  2B
        RR (HL)                     ; 1009  CB1E
        DJNZ SH_2                   ; 100B  10FB
        ADD HL,DE                   ; 100D  19
        DEC C                       ; 100E  0D
        JR NZ,SH_1                  ; 100F  20F4
        LD HL,0                     ; 1011  210000
        RET                         ; 1014  C9
        DB 0C9h                     ; 1015

;---------------------------------------------------------------------------
; 32 BITES SZÁM SZÖVEGGÉ. FMT32(cél, cím, vezető nullák helyére írt karakter)
;---------------------------------------------------------------------------
FMT32:
        POP IX                      ; 1016  DDE1
        POP BC                      ; 1018  C1
        POP HL                      ; 1019  E1
        POP DE                      ; 101A  D1
        PUSH DE                     ; 101B  D5
        PUSH HL                     ; 101C  E5
        PUSH BC                     ; 101D  C5
        PUSH IX                     ; 101E  DDE5
        LD A,E                      ; 1020  7B
        LD (LEADCH),A               ; 1021  328A10
        PUSH BC                     ; 1024  C5
        LD DE,NUM32                 ; 1025  118610
        LD BC,4                     ; 1028  010400
        LDIR                        ; 102B  EDB0
        LD HL,POWERS                ; 102D  216610
        LD DE,NUM32                 ; 1030  118610
F3_1:
        LD A,(HL)                   ; 1033  7E
        DEC A                       ; 1034  3D
        JR NZ,F3_2                  ; 1035  2005
        LD A,30h                    ; 1037  3E30
        LD (LEADCH),A               ; 1039  328A10
F3_2:
        LD C,0                      ; 103C  0E00
F3_3:
        CALL SUB32                  ; 103E  CD9C10
        INC C                       ; 1041  0C
        JR NC,F3_3                  ; 1042  30FA
        CALL ADD32                  ; 1044  CD8B10
        DEC C                       ; 1047  0D
        LD A,(LEADCH)               ; 1048  3A8A10
        JR Z,F3_4                   ; 104B  2806
        LD A,30h                    ; 104D  3E30
        LD (LEADCH),A               ; 104F  328A10
        ADD A,C                     ; 1052  81
F3_4:
        OR A                        ; 1053  B7
        JR Z,F3_5                   ; 1054  2804
        EX (SP),HL                  ; 1056  E3
        LD (HL),A                   ; 1057  77
        INC HL                      ; 1058  23
        EX (SP),HL                  ; 1059  E3
F3_5:
        LD A,(HL)                   ; 105A  7E
        DEC A                       ; 105B  3D
        INC HL                      ; 105C  23
        INC HL                      ; 105D  23
        INC HL                      ; 105E  23
        INC HL                      ; 105F  23
        JR NZ,F3_1                  ; 1060  20D1
        POP HL                      ; 1062  E1
        LD (HL),0                   ; 1063  3600
        RET                         ; 1065  C9

; 32 bites 10-hatványok: 10 000 000 ... 1
POWERS:
        DB 80h,96h,98h,00h,"@B",0Fh,00h,0A0h,86h,01h,00h,10h,"'",00h,00h; 1066
        DB 0E8h,03h,00h,00h,"d",00h,00h,00h,0Ah,00h,00h,00h,01h; 1076
        DB 00h                      ; 1083
        DB 00h                      ; 1084
        DB 00h                      ; 1085
NUM32:
        DS 4,0                      ; 1086
LEADCH:
        DB 00h                      ; 108A

;---------------------------------------------------------------------------
; (DE) = (DE) + (HL), 32 bit
;---------------------------------------------------------------------------
ADD32:
        PUSH HL                     ; 108B  E5
        PUSH DE                     ; 108C  D5
        PUSH BC                     ; 108D  C5
        LD B,4                      ; 108E  0604
        OR A                        ; 1090  B7
AD_1:
        LD A,(DE)                   ; 1091  1A
        ADC A,(HL)                  ; 1092  8E
        LD (DE),A                   ; 1093  12
        INC HL                      ; 1094  23
        INC DE                      ; 1095  13
        DJNZ AD_1                   ; 1096  10F9
        POP BC                      ; 1098  C1
        POP DE                      ; 1099  D1
        POP HL                      ; 109A  E1
        RET                         ; 109B  C9

;---------------------------------------------------------------------------
; (DE) = (DE) - (HL), 32 bit
;---------------------------------------------------------------------------
SUB32:
        PUSH HL                     ; 109C  E5
        PUSH DE                     ; 109D  D5
        PUSH BC                     ; 109E  C5
        LD B,4                      ; 109F  0604
        OR A                        ; 10A1  B7
SB_1:
        LD A,(DE)                   ; 10A2  1A
        SBC A,(HL)                  ; 10A3  9E
        LD (DE),A                   ; 10A4  12
        INC HL                      ; 10A5  23
        INC DE                      ; 10A6  13
        DJNZ SB_1                   ; 10A7  10F9
        POP BC                      ; 10A9  C1
        POP DE                      ; 10AA  D1
        POP HL                      ; 10AB  E1
        RET                         ; 10AC  C9
        DB 0C9h                     ; 10AD

;---------------------------------------------------------------------------
; ADD32 C-ből hívható változata: ADD32C(HL, DE)
;---------------------------------------------------------------------------
ADD32C:
        POP IX                      ; 10AE  DDE1
        POP HL                      ; 10B0  E1
        POP DE                      ; 10B1  D1
        PUSH DE                     ; 10B2  D5
        PUSH HL                     ; 10B3  E5
        PUSH IX                     ; 10B4  DDE5
        CALL ADD32                  ; 10B6  CD8B10
        LD HL,0                     ; 10B9  210000
        RET                         ; 10BC  C9
        DB 0C9h                     ; 10BD

;---------------------------------------------------------------------------
; SZÖVEGEK EGYEZÉSE. Ki: FFFFh = azonos, 0 = eltér
;---------------------------------------------------------------------------
STREQ:
        LD HL,4                     ; 10BE  210400
        ADD HL,SP                   ; 10C1  39
        CALL LDW                    ; 10C2  CD0F17
        LD A,(HL)                   ; 10C5  7E
        OR A                        ; 10C6  B7
        JP Z,SE_2                   ; 10C7  CAF810
        LD HL,4                     ; 10CA  210400
        ADD HL,SP                   ; 10CD  39
        PUSH HL                     ; 10CE  E5
        CALL LDW                    ; 10CF  CD0F17
        INC HL                      ; 10D2  23
        CALL STW                    ; 10D3  CD1417
        DEC HL                      ; 10D6  2B
        CALL LDB                    ; 10D7  CD0917
        PUSH HL                     ; 10DA  E5
        LD HL,4                     ; 10DB  210400
        ADD HL,SP                   ; 10DE  39
        PUSH HL                     ; 10DF  E5
        CALL LDW                    ; 10E0  CD0F17
        INC HL                      ; 10E3  23
        CALL STW                    ; 10E4  CD1417
        DEC HL                      ; 10E7  2B
        CALL LDB                    ; 10E8  CD0917
        CALL C_NE                   ; 10EB  CD7C16
        JP Z,SE_1                   ; 10EE  CAF510
        LD HL,0                     ; 10F1  210000
        RET                         ; 10F4  C9
SE_1:
        JP STREQ                    ; 10F5  C3BE10
SE_2:
        LD HL,2                     ; 10F8  210200
        ADD HL,SP                   ; 10FB  39
        CALL LDW                    ; 10FC  CD0F17
        CALL LDB                    ; 10FF  CD0917
        LD A,H                      ; 1102  7C
        OR L                        ; 1103  B5
        JP Z,SE_3                   ; 1104  CA0D11
        LD HL,0                     ; 1107  210000
        JP SE_RET                   ; 110A  C31011
SE_3:
        LD HL,0FFFFh                ; 110D  21FFFF
SE_RET:
        RET                         ; 1110  C9

;---------------------------------------------------------------------------
; Szöveg másolása. STRCPY(cél, forrás)
;---------------------------------------------------------------------------
STRCPY:
        LD HL,2                     ; 1111  210200
        ADD HL,SP                   ; 1114  39
        PUSH HL                     ; 1115  E5
        CALL LDW                    ; 1116  CD0F17
        INC HL                      ; 1119  23
        CALL STW                    ; 111A  CD1417
        DEC HL                      ; 111D  2B
        PUSH HL                     ; 111E  E5
        LD HL,6                     ; 111F  210600
        ADD HL,SP                   ; 1122  39
        CALL LDW                    ; 1123  CD0F17
        CALL LDB                    ; 1126  CD0917
        POP DE                      ; 1129  D1
        LD A,L                      ; 112A  7D
        LD (DE),A                   ; 112B  12
        LD HL,4                     ; 112C  210400
        ADD HL,SP                   ; 112F  39
        PUSH HL                     ; 1130  E5
        CALL LDW                    ; 1131  CD0F17
        INC HL                      ; 1134  23
        CALL STW                    ; 1135  CD1417
        DEC HL                      ; 1138  2B
        LD A,(HL)                   ; 1139  7E
        OR A                        ; 113A  B7
        JP NZ,STRCPY                ; 113B  C21111
        RET                         ; 113E  C9

;---------------------------------------------------------------------------
; SZABAD HELY K-BAN. FREEK(meghajtó), BDOS 1Bh
;---------------------------------------------------------------------------
FREEK:
        LD HL,2                     ; 113F  210200
        ADD HL,SP                   ; 1142  39
        CALL LDW                    ; 1143  CD0F17
        LD E,L                      ; 1146  5D
        LD C,1Bh                    ; 1147  0E1B        BDOS 1Bh: lemezfoglaltság
        CALL BDOS                   ; 1149  CD0500
FK_1:
        SRL A                       ; 114C  CB3F
        JR C,FK_2                   ; 114E  3806
        RL L                        ; 1150  CB15
        RL H                        ; 1152  CB14
        JR FK_1                     ; 1154  18F6
FK_2:
        SRL H                       ; 1156  CB3C
        RR L                        ; 1158  CB1D
        RET                         ; 115A  C9
        DB 0C9h                     ; 115B

;---------------------------------------------------------------------------
; Szöveg másolása a diszk-RAM-ból (a 3. lapra lapozva). CPYDRAM(cél, forrás)
;---------------------------------------------------------------------------
CPYDRAM:
        POP IX                      ; 115C  DDE1
        POP HL                      ; 115E  E1
        POP DE                      ; 115F  D1
        PUSH DE                     ; 1160  D5
        PUSH HL                     ; 1161  E5
        PUSH IX                     ; 1162  DDE5
        DI                          ; 1164  F3
        LD A,0F0h                   ; 1165  3EF0
        OUT (02h),A                 ; 1167  D302
CD_1:
        LD A,(DE)                   ; 1169  1A
        LD (HL),A                   ; 116A  77
        INC DE                      ; 116B  13
        INC HL                      ; 116C  23
        OR A                        ; 116D  B7
        JR NZ,CD_1                  ; 116E  20F9
        LD A,0B0h                   ; 1170  3EB0
        OUT (02h),A                 ; 1172  D302
        EI                          ; 1174  FB
        LD HL,0                     ; 1175  210000
        RET                         ; 1178  C9
        DB 0C9h                     ; 1179

;---------------------------------------------------------------------------
; FCB nullázása
;---------------------------------------------------------------------------
ZERO48:
        LD HL,0                     ; 117A  210000
        LD (V0421),HL               ; 117D  222104
ZE_1:
        LD HL,(V0421)               ; 1180  2A2104
        LD DE,7FD0h                 ; 1183  11D07F
        CALL C_CMPK                 ; 1186  CDB716
        JP C,ZE_RET                 ; 1189  DAAC11
        JP ZE_3                     ; 118C  C39A11
ZE_2:
        LD HL,(V0421)               ; 118F  2A2104
        INC HL                      ; 1192  23
        LD (V0421),HL               ; 1193  222104
        DEC HL                      ; 1196  2B
        JP ZE_1                     ; 1197  C38011
ZE_3:
        LD HL,2                     ; 119A  210200
        ADD HL,SP                   ; 119D  39
        PUSH HL                     ; 119E  E5
        CALL LDW                    ; 119F  CD0F17
        INC HL                      ; 11A2  23
        CALL STW                    ; 11A3  CD1417
        DEC HL                      ; 11A6  2B
        LD (HL),0                   ; 11A7  3600
        JP ZE_2                     ; 11A9  C38F11
ZE_RET:
        RET                         ; 11AC  C9

;---------------------------------------------------------------------------
; FCB másolása. COPY48(cél, forrás)
;---------------------------------------------------------------------------
COPY48:
        LD HL,0                     ; 11AD  210000
        LD (V0423),HL               ; 11B0  222304
CO_1:
        LD HL,(V0423)               ; 11B3  2A2304
        LD DE,7FD0h                 ; 11B6  11D07F
        CALL C_CMPK                 ; 11B9  CDB716
        JP C,CO_RET                 ; 11BC  DAF111
        JP CO_3                     ; 11BF  C3CD11
CO_2:
        LD HL,(V0423)               ; 11C2  2A2304
        INC HL                      ; 11C5  23
        LD (V0423),HL               ; 11C6  222304
        DEC HL                      ; 11C9  2B
        JP CO_1                     ; 11CA  C3B311
CO_3:
        LD HL,2                     ; 11CD  210200
        ADD HL,SP                   ; 11D0  39
        PUSH HL                     ; 11D1  E5
        CALL LDW                    ; 11D2  CD0F17
        INC HL                      ; 11D5  23
        CALL STW                    ; 11D6  CD1417
        DEC HL                      ; 11D9  2B
        PUSH HL                     ; 11DA  E5
        LD HL,6                     ; 11DB  210600
        ADD HL,SP                   ; 11DE  39
        PUSH HL                     ; 11DF  E5
        CALL LDW                    ; 11E0  CD0F17
        INC HL                      ; 11E3  23
        CALL STW                    ; 11E4  CD1417
        DEC HL                      ; 11E7  2B
        CALL LDB                    ; 11E8  CD0917
        POP DE                      ; 11EB  D1
        LD A,L                      ; 11EC  7D
        LD (DE),A                   ; 11ED  12
        JP CO_2                     ; 11EE  C3C211
CO_RET:
        RET                         ; 11F1  C9

;---------------------------------------------------------------------------
; MINDEN PUFFER KIÍRÁSA ÉS ÉRVÉNYTELENÍTÉSE (FISH 0Eh)
;---------------------------------------------------------------------------
FLUSHALL:
        LD A,0Eh                    ; 11F2  3E0E        FISH 0Eh: pufferek kiírása
        LD BC,0FFFFh                ; 11F4  01FFFF
        CALL DOFISH                 ; 11F7  CD8614
        LD L,A                      ; 11FA  6F
        LD H,0                      ; 11FB  2600
        RET                         ; 11FD  C9

; Verem a FISH-hívásokhoz (12FEh-tól lefelé). A fájlban szemét áll benne
FSTACK:
        DB 0B4h,0C8h,0CDh,0E6h,";++V+^{",0B2h,0CAh,0CAh,";",0AFh; 11FE
        DB "w#w+++",0E5h,0C3h,0C0h,";",01h,04h,00h,09h,"F#"; 120E
        DB 22h,"?=~",0E6h,"@",0C0h,"#~",0E6h,80h,0C4h,0D4h,"<~#"; 121E
        DB "^#V",0C5h,0E5h,"G",0E6h,08h,0C2h,"5<",0C5h,0CDh,0C0h,"<",0F1h; 122E
        DB "_",0E6h,80h,0C2h,7Fh,"<{",0E6h,04h,0C2h,85h,"<{",0E6h,"@",0C4h; 123E
        DB 90h,"<{",0E6h,0A0h,0CAh,88h,"<{",0E6h,03h,"_",16h,00h,"!f"; 124E
        DB 1Bh,19h,"~",0CDh,"vL",0CDh,"z<",0E1h,0C1h,"###",0C5h,"~"; 125E
        DB "#",0CDh,"vL",05h,0C2h,";<",0C1h,">",10h,90h,0C2h,"L<<"; 126E
        DB "G",0CDh,"u<",05h,0C2h,"M<!",0C1h,">5",0C2h,"m<:"; 127E
        DB 0C2h,">w",0CDh,"Z",1Ah,"!3=4:2=",0BEh,0CCh,"p"; 128E
        DB 1Ah,"*?=~",0F6h,"@w",0C9h,"> ",0C3h,"|<>",09h; 129E
        DB 0C3h,"vL>*",0CAh,">M",0CAh,">C",0CAh,">U",0CDh,"v"; 12AE
        DB "L",0C3h,"2<",0D5h,0C5h,"*?=",0E5h,"#{",0E6h,03h,"G",0Eh; 12BE
        DB 07h,"#^#V#",0D5h,"^#V",0EBh,22h,0DEh,"=",0D1h,0CDh; 12CE
        DB 83h,1Bh,0E1h,22h,"?=#~",0E6h," ",0C4h,0A9h,1Bh,0C1h,0D1h,">"; 12DE
        DB "I",0C3h,"vL!",11h,">",22h,0Fh,">",0CDh,0C9h,18h,"*",0Fh,">"; 12EE
        DB 0C9h                     ; 12FE

;---------------------------------------------------------------------------
; KÖTETNÉV BEOLVASÁSA. GETVOL(meghajtó, cél); üres szöveg, ha nincs
;---------------------------------------------------------------------------
GETVOL:
        POP IX                      ; 12FF  DDE1
        POP BC                      ; 1301  C1
        POP HL                      ; 1302  E1
        PUSH HL                     ; 1303  E5
        PUSH BC                     ; 1304  C5
        PUSH IX                     ; 1305  DDE5
        PUSH HL                     ; 1307  E5
        PUSH HL                     ; 1308  E5
        LD DE,0030h                 ; 1309  113000
        ADD HL,DE                   ; 130C  19
        LD D,H                      ; 130D  54          keresési FCB a veremterület helyén
        LD E,L                      ; 130E  5D
        LD (HL),0FFh                ; 130F  36FF
        LD B,5                      ; 1311  0605
GV_1:
        INC HL                      ; 1313  23
        LD (HL),0                   ; 1314  3600
        DJNZ GV_1                   ; 1316  10FB
        INC HL                      ; 1318  23          keresési attribútum: kötetnév
        LD (HL),8                   ; 1319  3608
        INC HL                      ; 131B  23
        LD (HL),C                   ; 131C  71
        LD HL,0030h                 ; 131D  213000
        ADD HL,DE                   ; 1320  19
        LD (HL),0                   ; 1321  3600
        POP BC                      ; 1323  C1
        LD A,4                      ; 1324  3E04        FISH 04h: első keresése
        CALL DOFISH                 ; 1326  CD8614
        POP HL                      ; 1329  E1
        JR Z,GV_FOUND               ; 132A  280B
        CP 0A1h                     ; 132C  FEA1        A1h (.NOFIL): nincs kötetnév
        JP NZ,DIE                   ; 132E  C2A114
        LD (HL),0                   ; 1331  3600
        LD HL,0                     ; 1333  210000
        RET                         ; 1336  C9
GV_FOUND:
        EX DE,HL                    ; 1337  EB
        LD HL,8                     ; 1338  210800
        ADD HL,BC                   ; 133B  09
        LD BC,0Bh                   ; 133C  010B00
        LDIR                        ; 133F  EDB0
        XOR A                       ; 1341  AF
        LD (DE),A                   ; 1342  12
        LD HL,0                     ; 1343  210000
        RET                         ; 1346  C9
        DB 0C9h                     ; 1347

;---------------------------------------------------------------------------
; KILÉPÉS. EXIT(hibakód), BDOS 80h
;---------------------------------------------------------------------------
EXIT:
        POP IX                      ; 1348  DDE1
        POP HL                      ; 134A  E1
        LD B,L                      ; 134B  45
        LD C,80h                    ; 134C  0E80        BDOS 80h: kilépés hibakóddal
        JP BDOS                     ; 134E  C30500
        DB 0C9h                     ; 1351

;---------------------------------------------------------------------------
; Attribútum bit 4: alkönyvtár
;---------------------------------------------------------------------------
ISDIR:
        LD HL,2                     ; 1352  210200
        ADD HL,SP                   ; 1355  39
        CALL LDW                    ; 1356  CD0F17
        LD H,0                      ; 1359  2600
        LD A,L                      ; 135B  7D
        AND 10h                     ; 135C  E610
        LD L,A                      ; 135E  6F
        RET                         ; 135F  C9

;---------------------------------------------------------------------------
; Nem alkönyvtár
;---------------------------------------------------------------------------
ISFILE:
        LD HL,2                     ; 1360  210200
        ADD HL,SP                   ; 1363  39
        CALL LDW                    ; 1364  CD0F17
        LD H,0                      ; 1367  2600
        LD A,L                      ; 1369  7D
        AND 10h                     ; 136A  E610
        LD L,A                      ; 136C  6F
        CALL C_NOT                  ; 136D  CD7216
        RET                         ; 1370  C9

;---------------------------------------------------------------------------
; Attribútum bit 1: rejtett
;---------------------------------------------------------------------------
ISHID:
        LD HL,2                     ; 1371  210200
        ADD HL,SP                   ; 1374  39
        CALL LDW                    ; 1375  CD0F17
        LD H,0                      ; 1378  2600
        LD A,L                      ; 137A  7D
        AND 2                       ; 137B  E602
        LD L,A                      ; 137D  6F
        RET                         ; 137E  C9

;---------------------------------------------------------------------------
; Attribútum bit 0: csak olvasható
;---------------------------------------------------------------------------
ISRO:
        LD HL,2                     ; 137F  210200
        ADD HL,SP                   ; 1382  39
        CALL LDW                    ; 1383  CD0F17
        LD H,0                      ; 1386  2600
        LD A,L                      ; 1388  7D
        AND 1                       ; 1389  E601
        LD L,A                      ; 138B  6F
        RET                         ; 138C  C9

;---------------------------------------------------------------------------
; 'a' <= c <= 'z'
;---------------------------------------------------------------------------
ISLOWER:
        LD HL,2                     ; 138D  210200
        ADD HL,SP                   ; 1390  39
        CALL LDB                    ; 1391  CD0917
        LD DE,0061h                 ; 1394  116100
        CALL C_GE                   ; 1397  CD8B16
        JP Z,IL_1                   ; 139A  CAAA13
        LD HL,2                     ; 139D  210200
        ADD HL,SP                   ; 13A0  39
        CALL LDB                    ; 13A1  CD0917
        LD DE,007Ah                 ; 13A4  117A00
        CALL C_LE                   ; 13A7  CD8A16
IL_1:
        CALL C_BOOL                 ; 13AA  CD5616
        RET                         ; 13AD  C9

;---------------------------------------------------------------------------
; Nagybetűsítés
;---------------------------------------------------------------------------
TOUPPER:
        LD HL,2                     ; 13AE  210200
        ADD HL,SP                   ; 13B1  39
        CALL LDB                    ; 13B2  CD0917
        PUSH HL                     ; 13B5  E5
        CALL ISLOWER                ; 13B6  CD8D13
        POP BC                      ; 13B9  C1
        LD A,H                      ; 13BA  7C
        OR L                        ; 13BB  B5
        JP Z,TU_1                   ; 13BC  CAD113
        LD HL,2                     ; 13BF  210200
        ADD HL,SP                   ; 13C2  39
        CALL LDB                    ; 13C3  CD0917
        LD DE,0FF9Fh                ; 13C6  119FFF
        ADD HL,DE                   ; 13C9  19
        LD DE,0041h                 ; 13CA  114100
        ADD HL,DE                   ; 13CD  19
        JP TU_RET                   ; 13CE  C3D813
TU_1:
        LD HL,2                     ; 13D1  210200
        ADD HL,SP                   ; 13D4  39
        CALL LDB                    ; 13D5  CD0917
TU_RET:
        RET                         ; 13D8  C9

;---------------------------------------------------------------------------
; Nem használt könyvtári függvények: tartományvizsgálat és hibára kilépő hívás
;---------------------------------------------------------------------------
DEAD1:
        LD HL,4                     ; 13D9  210400
        ADD HL,SP                   ; 13DC  39
        CALL LDW                    ; 13DD  CD0F17
        PUSH HL                     ; 13E0  E5
        LD HL,8                     ; 13E1  210800
        ADD HL,SP                   ; 13E4  39
        CALL LDW                    ; 13E5  CD0F17
        POP DE                      ; 13E8  D1
        CALL C_GE                   ; 13E9  CD8B16
        JP Z,L1402                  ; 13EC  CA0214
        LD HL,6                     ; 13EF  210600
        ADD HL,SP                   ; 13F2  39
        CALL LDW                    ; 13F3  CD0F17
        PUSH HL                     ; 13F6  E5
        LD HL,4                     ; 13F7  210400
        ADD HL,SP                   ; 13FA  39
        CALL LDW                    ; 13FB  CD0F17
        POP DE                      ; 13FE  D1
        CALL C_GE                   ; 13FF  CD8B16
L1402:
        CALL C_BOOL                 ; 1402  CD5616
        RET                         ; 1405  C9
DEAD2:
        LD HL,(V0425)               ; 1406  2A2504
        PUSH HL                     ; 1409  E5
        LD HL,0Ch                   ; 140A  210C00
        ADD HL,SP                   ; 140D  39
        CALL LDW                    ; 140E  CD0F17
        PUSH HL                     ; 1411  E5
        LD HL,0Ch                   ; 1412  210C00
        ADD HL,SP                   ; 1415  39
        CALL LDW                    ; 1416  CD0F17
        PUSH HL                     ; 1419  E5
        LD HL,0Ch                   ; 141A  210C00
        ADD HL,SP                   ; 141D  39
        CALL LDW                    ; 141E  CD0F17
        PUSH HL                     ; 1421  E5
        LD HL,0Ch                   ; 1422  210C00
        ADD HL,SP                   ; 1425  39
        CALL LDW                    ; 1426  CD0F17
        PUSH HL                     ; 1429  E5
        LD HL,0Ch                   ; 142A  210C00
        ADD HL,SP                   ; 142D  39
        CALL LDW                    ; 142E  CD0F17
        PUSH HL                     ; 1431  E5
        CALL FISHC                  ; 1432  CD5D14
        POP BC                      ; 1435  C1
        POP BC                      ; 1436  C1
        POP BC                      ; 1437  C1
        POP BC                      ; 1438  C1
        POP BC                      ; 1439  C1
        LD (V0425),HL               ; 143A  222504
        LD HL,(V0425)               ; 143D  2A2504
        LD A,H                      ; 1440  7C
        OR L                        ; 1441  B5
        JP Z,L1450                  ; 1442  CA5014
        LD HL,(V0425)               ; 1445  2A2504
        PUSH HL                     ; 1448  E5
        CALL EXIT                   ; 1449  CD4813
        POP BC                      ; 144C  C1
        JP L145A                    ; 144D  C35A14
L1450:
        LD HL,0                     ; 1450  210000
L1453:
        EX DE,HL                    ; 1453  EB
        POP HL                      ; 1454  E1
        LD (V0425),HL               ; 1455  222504
        EX DE,HL                    ; 1458  EB
        RET                         ; 1459  C9
L145A:
        JP L1453                    ; 145A  C35314

;---------------------------------------------------------------------------
; FISH-HÍVÁS C-BŐL. FISHC(IX, HL, DE, BC, A). Ki: hibakód, a regiszterek az R_xx változókban
;---------------------------------------------------------------------------
FISHC:
        POP IY                      ; 145D  FDE1
        POP IX                      ; 145F  DDE1
        POP HL                      ; 1461  E1
        POP DE                      ; 1462  D1
        POP BC                      ; 1463  C1
        EX (SP),HL                  ; 1464  E3
        LD A,L                      ; 1465  7D
        POP HL                      ; 1466  E1
        PUSH AF                     ; 1467  F5
        PUSH BC                     ; 1468  C5
        PUSH DE                     ; 1469  D5
        PUSH HL                     ; 146A  E5
        PUSH IX                     ; 146B  DDE5
        PUSH IY                     ; 146D  FDE5
        CALL DOFISH                 ; 146F  CD8614
        LD (R_IX),IX                ; 1472  DD224001
        LD (R_HL),HL                ; 1476  223E01
        LD (R_DE),DE                ; 1479  ED533C01
        LD (R_BC),BC                ; 147D  ED433A01
        LD L,A                      ; 1481  6F
        LD H,0                      ; 1482  2600
        RET                         ; 1484  C9
        DB 0C9h                     ; 1485

;---------------------------------------------------------------------------
; FISH-hívás saját veremmel; .STOP és .ABORT esetén kilép
;---------------------------------------------------------------------------
DOFISH:
        LD (SAVESP),SP              ; 1486  ED739F14
        LD SP,12FEh                 ; 148A  31FE12
        CALL FISH                   ; 148D  CD0800
        LD SP,(SAVESP)              ; 1490  ED7B9F14
        CP 0F5h                     ; 1494  FEF5
        JP Z,DIE                    ; 1496  CAA114
        CP 0ADh                     ; 1499  FEAD
        JR Z,DIE                    ; 149B  2804
        OR A                        ; 149D  B7
        RET                         ; 149E  C9
SAVESP:
        DB 00h                      ; 149F
        DB 00h                      ; 14A0

;---------------------------------------------------------------------------
; Kilépés az A hibakóddal
;---------------------------------------------------------------------------
DIE:
        LD B,A                      ; 14A1  47
        LD C,80h                    ; 14A2  0E80        BDOS 80h: kilépés hibakóddal
        JP BDOS                     ; 14A4  C30500
        DB 0C9h                     ; 14A7

;---------------------------------------------------------------------------
; BDOS 02h: karakter kiírása
;---------------------------------------------------------------------------
CONOUT:
        POP HL                      ; 14A8  E1
        POP DE                      ; 14A9  D1
        PUSH DE                     ; 14AA  D5
        PUSH HL                     ; 14AB  E5
        LD C,2                      ; 14AC  0E02        BDOS 02h: karakter kiírása
        CALL BDOS                   ; 14AE  CD0500
        LD L,A                      ; 14B1  6F
        LD H,0                      ; 14B2  2600
        RET                         ; 14B4  C9
        DB 0C9h                     ; 14B5

;---------------------------------------------------------------------------
; Egy karakter kiírása
;---------------------------------------------------------------------------
PUTCH:
        LD HL,2                     ; 14B6  210200
        ADD HL,SP                   ; 14B9  39
        CALL LDW                    ; 14BA  CD0F17
        PUSH HL                     ; 14BD  E5
        CALL CONOUT                 ; 14BE  CDA814
        POP BC                      ; 14C1  C1
        RET                         ; 14C2  C9

;---------------------------------------------------------------------------
; Új sor
;---------------------------------------------------------------------------
NEWLINE:
        LD HL,0Ah                   ; 14C3  210A00
        PUSH HL                     ; 14C6  E5
        CALL PUTCH                  ; 14C7  CDB614
        POP BC                      ; 14CA  C1
        LD HL,0Dh                   ; 14CB  210D00
        PUSH HL                     ; 14CE  E5
        CALL PUTCH                  ; 14CF  CDB614
        POP BC                      ; 14D2  C1
        RET                         ; 14D3  C9

;---------------------------------------------------------------------------
; 0-val lezárt szöveg kiírása
;---------------------------------------------------------------------------
PUTS:
        LD HL,2                     ; 14D4  210200
        ADD HL,SP                   ; 14D7  39
        CALL LDW                    ; 14D8  CD0F17
        LD A,(HL)                   ; 14DB  7E
        OR A                        ; 14DC  B7
        JP Z,PS_RET                 ; 14DD  CAF814
        LD HL,2                     ; 14E0  210200
        ADD HL,SP                   ; 14E3  39
        PUSH HL                     ; 14E4  E5
        CALL LDW                    ; 14E5  CD0F17
        INC HL                      ; 14E8  23
        CALL STW                    ; 14E9  CD1417
        DEC HL                      ; 14EC  2B
        CALL LDB                    ; 14ED  CD0917
        PUSH HL                     ; 14F0  E5
        CALL PUTCH                  ; 14F1  CDB614
        POP BC                      ; 14F4  C1
        JP PUTS                     ; 14F5  C3D414
PS_RET:
        RET                         ; 14F8  C9

;---------------------------------------------------------------------------
; n darab szóköz
;---------------------------------------------------------------------------
SPACES:
        LD HL,2                     ; 14F9  210200
        ADD HL,SP                   ; 14FC  39
        PUSH HL                     ; 14FD  E5
        CALL LDW                    ; 14FE  CD0F17
        DEC HL                      ; 1501  2B
        CALL STW                    ; 1502  CD1417
        INC HL                      ; 1505  23
        LD A,H                      ; 1506  7C
        OR L                        ; 1507  B5
        JP Z,SP_RET                 ; 1508  CA1615
        LD HL,0020h                 ; 150B  212000
        PUSH HL                     ; 150E  E5
        CALL PUTCH                  ; 150F  CDB614
        POP BC                      ; 1512  C1
        JP SPACES                   ; 1513  C3F914
SP_RET:
        RET                         ; 1516  C9

;---------------------------------------------------------------------------
; Üzenet kiírása sorszám szerint
;---------------------------------------------------------------------------
PRTMSG:
        LD HL,2                     ; 1517  210200
        ADD HL,SP                   ; 151A  39
        CALL LDW                    ; 151B  CD0F17
        PUSH HL                     ; 151E  E5
        CALL GETMSG                 ; 151F  CD2F15
        POP BC                      ; 1522  C1
        LD (V0427),HL               ; 1523  222704
        LD HL,(V0427)               ; 1526  2A2704
        PUSH HL                     ; 1529  E5
        CALL PUTS                   ; 152A  CDD414
        POP BC                      ; 152D  C1
        RET                         ; 152E  C9

;---------------------------------------------------------------------------
; Üzenet címe sorszám szerint
;---------------------------------------------------------------------------
GETMSG:
        POP HL                      ; 152F  E1
        POP DE                      ; 1530  D1
        PUSH DE                     ; 1531  D5
        PUSH HL                     ; 1532  E5
        LD A,E                      ; 1533  7B
        JP FINDMSG                  ; 1534  C30E16
        DB 0C9h                     ; 1537

;---------------------------------------------------------------------------
; Szám kiírása tízes számrendszerben (önmagát hívja)
;---------------------------------------------------------------------------
PRTNUM:
        LD HL,2                     ; 1538  210200
        ADD HL,SP                   ; 153B  39
        CALL LDW                    ; 153C  CD0F17
        LD DE,0FFF6h                ; 153F  11F6FF
        ADD HL,DE                   ; 1542  19
        JP C,PN_1                   ; 1543  DA5915
        LD HL,2                     ; 1546  210200
        ADD HL,SP                   ; 1549  39
        CALL LDW                    ; 154A  CD0F17
        LD DE,0030h                 ; 154D  113000
        ADD HL,DE                   ; 1550  19
        PUSH HL                     ; 1551  E5
        CALL PUTCH                  ; 1552  CDB614
        POP BC                      ; 1555  C1
        JP PN_RET                   ; 1556  C38415
PN_1:
        LD HL,2                     ; 1559  210200
        ADD HL,SP                   ; 155C  39
        CALL LDW                    ; 155D  CD0F17
        EX DE,HL                    ; 1560  EB
        LD HL,0Ah                   ; 1561  210A00
        CALL C_UDIV                 ; 1564  CD5217
        PUSH HL                     ; 1567  E5
        CALL PRTNUM                 ; 1568  CD3815
        POP BC                      ; 156B  C1
        LD HL,2                     ; 156C  210200
        ADD HL,SP                   ; 156F  39
        CALL LDW                    ; 1570  CD0F17
        EX DE,HL                    ; 1573  EB
        LD HL,0Ah                   ; 1574  210A00
        CALL C_UDIV                 ; 1577  CD5217
        EX DE,HL                    ; 157A  EB
        LD DE,0030h                 ; 157B  113000
        ADD HL,DE                   ; 157E  19
        PUSH HL                     ; 157F  E5
        CALL PUTCH                  ; 1580  CDB614
        POP BC                      ; 1583  C1
PN_RET:
        RET                         ; 1584  C9
S_IND:
        DB "   "                    ; 1585
        DB 00h                      ; 1588
S_DOTDOT:
        DB "."                      ; 1589              a ".." és (158Ah-tól) a "." szöveg
S_DOT:
        DB "."                      ; 158A
        DB 00h                      ; 158B
S_HID:
        DB "        h"              ; 158C
        DB 00h                      ; 1595

; ÜZENETTÁBLA: hossz, azonosító, szöveg, 0. Lezárás: FFh
MSGTAB:
        DB 5,01h                    ; 1596
        DB " byte",0                ; 1598
        DB 6,02h                    ; 159E
        DB " bytes",0               ; 15A0
        DB 5,03h                    ; 15A7
        DB "K in ",0                ; 15A9
        DB 4,04h                    ; 15AF
        DB " in ",0                 ; 15B1
        DB 5,05h                    ; 15B6
        DB " file",0                ; 15B8
        DB 6,06h                    ; 15BE
        DB " files",0               ; 15C0
        DB 6,07h                    ; 15C7
        DB "K free",0               ; 15C9
        DB 16,08h                   ; 15D0
        DB "Volume in drive ",0     ; 15D2
        DB 5,09h                    ; 15E3
        DB ": is ",0                ; 15E5
        DB 13,0Ah                   ; 15EB
        DB ": has no name",0        ; 15ED
        DB 15,0Bh                   ; 15FB
        DB "X-Directory of ",0      ; 15FD
        DB 0FFh                     ; 160D              lezárás

;---------------------------------------------------------------------------
; Az A sorszámú üzenet címe HL-be
;---------------------------------------------------------------------------
FINDMSG:
        PUSH BC                     ; 160E  C5
        LD HL,MSGTAB                ; 160F  219615
        LD BC,0                     ; 1612  010000
FM_1:
        ADD HL,BC                   ; 1615  09
        LD C,(HL)                   ; 1616  4E
        INC C                       ; 1617  0C
        SCF                         ; 1618  37
        JR Z,FM_2                   ; 1619  2805
        INC HL                      ; 161B  23
        CP (HL)                     ; 161C  BE
        INC HL                      ; 161D  23
        JR NZ,FM_1                  ; 161E  20F5
FM_2:
        POP BC                      ; 1620  C1
        RET                         ; 1621  C9

; Üzenetsorszám-konstansok
MSGNO:
        DB 01h                      ; 1622
        DB 00h                      ; 1623
MN_BYTES:
        DB 02h                      ; 1624
        DB 00h                      ; 1625
MN_IN:
        DB 04h                      ; 1626
        DB 00h                      ; 1627
MN_KIN:
        DB 03h,00h,05h              ; 1628
        DB 00h                      ; 162B
MN_FILES:
        DB 06h                      ; 162C
        DB 00h                      ; 162D
MN_FREE:
        DB 07h                      ; 162E
        DB 00h                      ; 162F
MN_VOL:
        DB 08h                      ; 1630
        DB 00h                      ; 1631
MN_IS:
        DB 09h                      ; 1632
        DB 00h                      ; 1633
MN_NONAME:
        DB 0Ah                      ; 1634
        DB 00h                      ; 1635

;---------------------------------------------------------------------------
; A C FORDÍTÓ KÖNYVTÁRA. Bitenkénti műveletek: verem és HL
;---------------------------------------------------------------------------
C_OR:
        DEC BC                      ; 1636  0B
        NOP                         ; 1637  00
        POP BC                      ; 1638  C1
        POP DE                      ; 1639  D1
        PUSH BC                     ; 163A  C5
        LD A,L                      ; 163B  7D
        OR E                        ; 163C  B3
        LD L,A                      ; 163D  6F
        LD A,H                      ; 163E  7C
        OR D                        ; 163F  B2
C_XOR:
        LD H,A                      ; 1640  67
        RET                         ; 1641  C9
        DB 0C1h,0D1h,0C5h,"}",0ABh,"o|",0AAh; 1642
C_AND:
        LD H,A                      ; 164A  67
        RET                         ; 164B  C9
        DB 0C1h,0D1h,0C5h,"}",0A3h,"o|",0A2h,"g",0C9h; 164C

;---------------------------------------------------------------------------
; HL = (HL != 0)
;---------------------------------------------------------------------------
C_BOOL:
        LD A,H                      ; 1656  7C
        OR L                        ; 1657  B5
        RET Z                       ; 1658  C8
        LD HL,0                     ; 1659  210000
C_ONE:
        INC L                       ; 165C  2C
        RET                         ; 165D  C9

;---------------------------------------------------------------------------
; Összehasonlítások: HL = 1, ha igaz, ZF = 1, ha hamis
;---------------------------------------------------------------------------
C_EQ:
        POP BC                      ; 165E  C1
        POP DE                      ; 165F  D1
        PUSH BC                     ; 1660  C5
        LD A,H                      ; 1661  7C
        CP D                        ; 1662  BA
        LD A,L                      ; 1663  7D
        LD HL,0                     ; 1664  210000
        JP NZ,L1670                 ; 1667  C27016
        CP E                        ; 166A  BB
        JP NZ,L1670                 ; 166B  C27016
        INC L                       ; 166E  2C
        RET                         ; 166F  C9
L1670:
        XOR A                       ; 1670  AF
        RET                         ; 1671  C9

;---------------------------------------------------------------------------
; HL = !HL
;---------------------------------------------------------------------------
C_NOT:
        LD A,H                      ; 1672  7C
        OR L                        ; 1673  B5
        JP Z,C_ONE                  ; 1674  CA5C16
        LD HL,0                     ; 1677  210000
        XOR A                       ; 167A  AF
        RET                         ; 167B  C9
C_NE:
        POP BC                      ; 167C  C1
        POP DE                      ; 167D  D1
        PUSH BC                     ; 167E  C5
        LD A,H                      ; 167F  7C
        CP D                        ; 1680  BA
        LD A,L                      ; 1681  7D
        LD HL,1                     ; 1682  210100
        RET NZ                      ; 1685  C0
        CP E                        ; 1686  BB
        RET NZ                      ; 1687  C0
        DEC L                       ; 1688  2D
        RET                         ; 1689  C9
C_LE:
        EX DE,HL                    ; 168A  EB          előjeles
C_GE:
        LD A,D                      ; 168B  7A
        CP H                        ; 168C  BC
        JP NZ,C_GT                  ; 168D  C29C16
        LD A,E                      ; 1690  7B
        CP L                        ; 1691  BD
        JP NZ,C_CMP1                ; 1692  C2A716
        LD HL,0                     ; 1695  210000
        INC L                       ; 1698  2C
        RET                         ; 1699  C9
C_LT:
        EX DE,HL                    ; 169A  EB
        LD A,D                      ; 169B  7A
C_GT:
        XOR H                       ; 169C  AC
        JP M,C_CMP3                 ; 169D  FAAD16
        LD A,D                      ; 16A0  7A
        CP H                        ; 16A1  BC
        JP NZ,C_CMP1                ; 16A2  C2A716
        LD A,E                      ; 16A5  7B
        CP L                        ; 16A6  BD
C_CMP1:
        LD HL,1                     ; 16A7  210100
        RET C                       ; 16AA  D8
C_CMP2:
        DEC L                       ; 16AB  2D
        RET                         ; 16AC  C9
C_CMP3:
        LD A,H                      ; 16AD  7C
        AND A                       ; 16AE  A7
        LD HL,1                     ; 16AF  210100
        JP M,C_CMP2                 ; 16B2  FAAB16
        OR L                        ; 16B5  B5
        RET                         ; 16B6  C9

;---------------------------------------------------------------------------
; Előjeles összehasonlítás állandóval: CF=1, ha HL >= 8000h - DE
;---------------------------------------------------------------------------
C_CMPK:
        LD A,H                      ; 16B7  7C
        XOR 80h                     ; 16B8  EE80
        LD H,A                      ; 16BA  67
        ADD HL,DE                   ; 16BB  19
        RET                         ; 16BC  C9
C_UGE:
        EX DE,HL                    ; 16BD  EB          előjel nélküli
        LD A,H                      ; 16BE  7C
        CP D                        ; 16BF  BA
        JP NZ,C_UG1                 ; 16C0  C2C516
        LD A,L                      ; 16C3  7D
        CP E                        ; 16C4  BB
C_UG1:
        LD HL,1                     ; 16C5  210100
        JP NC,C_UG2                 ; 16C8  D2CD16
        DEC L                       ; 16CB  2D
        RET                         ; 16CC  C9
C_UG2:
        OR L                        ; 16CD  B5
        RET                         ; 16CE  C9
C_ULT:
        EX DE,HL                    ; 16CF  EB
        LD A,D                      ; 16D0  7A
        CP H                        ; 16D1  BC
        JP NZ,C_UL1                 ; 16D2  C2D716
        LD A,E                      ; 16D5  7B
        CP L                        ; 16D6  BD
C_UL1:
        LD HL,1                     ; 16D7  210100
        RET C                       ; 16DA  D8
        DEC L                       ; 16DB  2D
        RET                         ; 16DC  C9

;---------------------------------------------------------------------------
; Léptetések (nem használt)
;---------------------------------------------------------------------------
C_SHR:
        EX DE,HL                    ; 16DD  EB
L16DE:
        LD A,H                      ; 16DE  7C
        RLA                         ; 16DF  17
L16E0:
        DEC E                       ; 16E0  1D
        RET M                       ; 16E1  F8
        LD A,H                      ; 16E2  7C
        RRA                         ; 16E3  1F
        LD H,A                      ; 16E4  67
        LD A,L                      ; 16E5  7D
        RRA                         ; 16E6  1F
        LD L,A                      ; 16E7  6F
        JP L16DE                    ; 16E8  C3DE16
        DB 0EBh                     ; 16EB
        XOR A                       ; 16EC  AF
        JP L16E0                    ; 16ED  C3E016
        DB 0EBh                     ; 16F0
C_SHL:
        DEC E                       ; 16F1  1D
        RET M                       ; 16F2  F8
        ADD HL,HL                   ; 16F3  29
        JP C_SHL                    ; 16F4  C3F116

;---------------------------------------------------------------------------
; HL = verem - HL
;---------------------------------------------------------------------------
C_SUB:
        POP BC                      ; 16F7  C1
        POP DE                      ; 16F8  D1
        PUSH BC                     ; 16F9  C5
        LD A,E                      ; 16FA  7B
        SUB L                       ; 16FB  95
        LD L,A                      ; 16FC  6F
        LD A,D                      ; 16FD  7A
        SBC A,H                     ; 16FE  9C
        LD H,A                      ; 16FF  67
        RET                         ; 1700  C9

;---------------------------------------------------------------------------
; HL = -HL
;---------------------------------------------------------------------------
C_NEG:
        DEC HL                      ; 1701  2B
        LD A,H                      ; 1702  7C
        CPL                         ; 1703  2F
        LD H,A                      ; 1704  67
        LD A,L                      ; 1705  7D
        CPL                         ; 1706  2F
        LD L,A                      ; 1707  6F
        RET                         ; 1708  C9

;---------------------------------------------------------------------------
; HL = előjeles bájt a (HL) címről
;---------------------------------------------------------------------------
LDB:
        LD A,(HL)                   ; 1709  7E
C_SXT:
        LD L,A                      ; 170A  6F
        RLCA                        ; 170B  07
        SBC A,A                     ; 170C  9F
        LD H,A                      ; 170D  67
        RET                         ; 170E  C9

;---------------------------------------------------------------------------
; HL = szó a (HL) címről
;---------------------------------------------------------------------------
LDW:
        LD A,(HL)                   ; 170F  7E
        INC HL                      ; 1710  23
        LD H,(HL)                   ; 1711  66
        LD L,A                      ; 1712  6F
        RET                         ; 1713  C9

;---------------------------------------------------------------------------
; HL tárolása a veremben lévő címre
;---------------------------------------------------------------------------
STW:
        EX DE,HL                    ; 1714  EB
        POP HL                      ; 1715  E1
        EX (SP),HL                  ; 1716  E3
        LD (HL),E                   ; 1717  73
        INC HL                      ; 1718  23
        LD (HL),D                   ; 1719  72
        EX DE,HL                    ; 171A  EB
        RET                         ; 171B  C9

;---------------------------------------------------------------------------
; ELÁGAZÁSI TÁBLA: a hívás után (cél, érték) párok, 0, majd az alapértelmezett ág
;---------------------------------------------------------------------------
C_SWITCH:
        EX DE,HL                    ; 171C  EB
        POP HL                      ; 171D  E1
SW_1:
        LD C,(HL)                   ; 171E  4E
        INC HL                      ; 171F  23
        LD B,(HL)                   ; 1720  46
        INC HL                      ; 1721  23
        LD A,B                      ; 1722  78
        OR C                        ; 1723  B1
        JP Z,SW_2                   ; 1724  CA3517
        LD A,(HL)                   ; 1727  7E
        INC HL                      ; 1728  23
        CP E                        ; 1729  BB
        LD A,(HL)                   ; 172A  7E
        INC HL                      ; 172B  23
        JP NZ,SW_1                  ; 172C  C21E17
        CP D                        ; 172F  BA
        JP NZ,SW_1                  ; 1730  C21E17
        LD H,B                      ; 1733  60
        LD L,C                      ; 1734  69
SW_2:
        JP (HL)                     ; 1735  E9

;---------------------------------------------------------------------------
; Szorzás (nem használt)
;---------------------------------------------------------------------------
C_MUL:
        LD B,H                      ; 1736  44
        LD C,L                      ; 1737  4D
        LD HL,0                     ; 1738  210000
        LD A,D                      ; 173B  7A
        OR A                        ; 173C  B7
        LD A,10h                    ; 173D  3E10
        JP NZ,L1745                 ; 173F  C24517
        LD D,E                      ; 1742  53
        LD E,H                      ; 1743  5C
        RRCA                        ; 1744  0F
L1745:
        ADD HL,HL                   ; 1745  29
        EX DE,HL                    ; 1746  EB
        ADD HL,HL                   ; 1747  29
        EX DE,HL                    ; 1748  EB
        JP NC,L174D                 ; 1749  D24D17
        ADD HL,BC                   ; 174C  09
L174D:
        DEC A                       ; 174D  3D
        JP NZ,L1745                 ; 174E  C24517
        RET                         ; 1751  C9

;---------------------------------------------------------------------------
; OSZTÁS: HL = DE / HL, DE = maradék
;---------------------------------------------------------------------------
C_UDIV:
        XOR A                       ; 1752  AF
        PUSH AF                     ; 1753  F5
        JP DV_1                     ; 1754  C36217
C_DIV:
        LD A,D                      ; 1757  7A          előjeles osztás
        XOR H                       ; 1758  AC
        PUSH AF                     ; 1759  F5
        XOR H                       ; 175A  AC
        EX DE,HL                    ; 175B  EB
        CALL M,C_NEG                ; 175C  FC0117
        EX DE,HL                    ; 175F  EB
        LD A,H                      ; 1760  7C
        OR A                        ; 1761  B7
DV_1:
        CALL P,C_NEG                ; 1762  F40117
        LD C,L                      ; 1765  4D
        LD B,H                      ; 1766  44
        LD HL,0                     ; 1767  210000
        LD A,B                      ; 176A  78
        INC A                       ; 176B  3C
        JP NZ,DV_2                  ; 176C  C27617
        LD A,D                      ; 176F  7A
        ADD A,C                     ; 1770  81
        LD A,10h                    ; 1771  3E10
        JP C,DV_3                   ; 1773  DA7B17
DV_2:
        LD L,D                      ; 1776  6A
        LD D,E                      ; 1777  53
        LD E,H                      ; 1778  5C
        LD A,8                      ; 1779  3E08
DV_3:
        ADD HL,HL                   ; 177B  29
        EX DE,HL                    ; 177C  EB
        ADD HL,HL                   ; 177D  29
        EX DE,HL                    ; 177E  EB
        JP NC,DV_4                  ; 177F  D28317
        INC HL                      ; 1782  23
DV_4:
        PUSH HL                     ; 1783  E5
        ADD HL,BC                   ; 1784  09
        POP HL                      ; 1785  E1
        JP NC,DV_5                  ; 1786  D28B17
        ADD HL,BC                   ; 1789  09
        INC DE                      ; 178A  13
DV_5:
        DEC A                       ; 178B  3D
        JP NZ,DV_3                  ; 178C  C27B17
        EX DE,HL                    ; 178F  EB
        POP AF                      ; 1790  F1
        RET P                       ; 1791  F0
        EX DE,HL                    ; 1792  EB
        CALL C_NEG                  ; 1793  CD0117
        EX DE,HL                    ; 1796  EB
        JP C_NEG                    ; 1797  C30117
        DB 0C9h                     ; 179A
        DB 00h                      ; 179B

;---------------------------------------------------------------------------
; BELÉPÉSI PONT: verem és kupac beállítása, főfüggvény, kilépés
;---------------------------------------------------------------------------
START:
        LD SP,1FF0h                 ; 179C  31F01F
        LD HL,1FF1h                 ; 179F  21F11F
        LD (HEAP),HL                ; 17A2  22E417
        CALL MAIN                   ; 17A5  CD2904
        LD HL,0                     ; 17A8  210000
        PUSH HL                     ; 17AB  E5
        LD DE,0                     ; 17AC  110000
        LD C,82h                    ; 17AF  0E82        BDOS 82h: ABORT szubrutin
        CALL BDOS                   ; 17B1  CD0500
        POP HL                      ; 17B4  E1
        LD B,L                      ; 17B5  45
        LD C,80h                    ; 17B6  0E80        BDOS 80h: kilépés hibakóddal
        CALL BDOS                   ; 17B8  CD0500
        RST 0                       ; 17BB  C7
        RET                         ; 17BC  C9

;---------------------------------------------------------------------------
; MEMÓRIAFOGLALÁS A KUPACON. SBRK(méret); FFFFh = nincs elég
;---------------------------------------------------------------------------
SBRK:
        POP DE                      ; 17BD  D1
        POP BC                      ; 17BE  C1
        PUSH BC                     ; 17BF  C5
        PUSH DE                     ; 17C0  D5
        LD HL,(HEAP)                ; 17C1  2AE417
        PUSH HL                     ; 17C4  E5
        LD D,H                      ; 17C5  54
        LD E,L                      ; 17C6  5D
        ADD HL,BC                   ; 17C7  09
        PUSH HL                     ; 17C8  E5
        PUSH HL                     ; 17C9  E5
        CALL C_ULT                  ; 17CA  CDCF16
        POP DE                      ; 17CD  D1
        JR NZ,SK_1                  ; 17CE  2007
        LD HL,(0006h)               ; 17D0  2A0600
        DEC HL                      ; 17D3  2B
        CALL C_UGE                  ; 17D4  CDBD16
SK_1:
        POP DE                      ; 17D7  D1
        POP BC                      ; 17D8  C1
        LD HL,0FFFFh                ; 17D9  21FFFF
        RET NZ                      ; 17DC  C0
        EX DE,HL                    ; 17DD  EB
        LD (HEAP),HL                ; 17DE  22E417
        PUSH BC                     ; 17E1  C5
        POP HL                      ; 17E2  E1
        RET                         ; 17E3  C9
HEAP:
        DB 00h,00h,0C9h             ; 17E4

;---------------------------------------------------------------------------
; A kupac visszaállítása. BRK(cím)
;---------------------------------------------------------------------------
BRK:
        POP DE                      ; 17E7  D1
        POP HL                      ; 17E8  E1
        PUSH HL                     ; 17E9  E5
        PUSH DE                     ; 17EA  D5
        LD (HEAP),HL                ; 17EB  22E417
        RET                         ; 17EE  C9
        DB 0C9h                     ; 17EF
        DS 2048,0                   ; 17F0
        DB 0C9h,0C9h                ; 1FF0
        DS 14,0                     ; 1FF2

        END
