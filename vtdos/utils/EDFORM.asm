;===========================================================================
; EDFORM.COM 1.2 - a CONVERT lemezformátum-fájljának (FORMDATA.DAT) szerkesztője (Copyright 1987 IS Systems Ltd.)
; Kommentelt disassembly. Eredeti: UTILS\EDFORM.COM, 5760 bájt, MD5 c04b2c306045e626f460556cfb870fad
;
; Formátum: EDFORM   (paraméter nélkül; más paraméterre 8Dh hibával kilép)
; Fordítás: sjasmplus --raw=EDFORM.NEW EDFORM.asm  (az eredetivel bájtra azonos fájlt ad)
;
; A teljes FORMDATA.DAT a memóriába kerül (FILEBUF). Egy rekord: név, "$", 20 bájt paraméter, szektorfordító
; tábla (SPT bájt). A paraméterblokk (REC, IY) mezőit lásd a CONVERT.md leírásában.
; A képernyőn mutatott, átszámolt mezők a HW blokkban vannak (IX).
;===========================================================================

BDOS         EQU 0005h              ; VT-BDOS belépési pont, C = funkció
MEMTOP       EQU 0006h              ; a szabad memória teteje
V0C01        EQU 0C01h              ; utasítás belsejébe mutat

        ORG 0100h

        JP START                    ; 0100  C38A08

; Azonosító szöveg a TYPE parancsnak (1Ah = szövegvég)
IDENT:
        DB 1Bh,"l",0Dh,"VT-DOS EDFORM"; 0103
        DB " 1.2",0Dh,0Ah,"Copyright "; 0113
        DB "(1987) IS System"       ; 0123
        DB "s Ltd.",0Dh,0Ah,1Ah     ; 0133

;---------------------------------------------------------------------------
; FORMÁTUM KIVÁLASZTÁSA LAPOZHATÓ LISTÁBÓL
; Be: SELMODE = 0 szerkesztés, egyébként törlés. Ki: DE = a rekord. 0-ra a hívót is átugorja (vissza a menübe).
;---------------------------------------------------------------------------
SELECT:
        LD A,0Ch                    ; 013C  3E0C        képernyőtörlés
        CALL PUTC                   ; 013E  CDCE02
        LD HL,FILEBUF               ; 0141  210E17      a rekordok száma
        LD A,(HL)                   ; 0144  7E
        LD (RECLEFT),A              ; 0145  321F03
        XOR A                       ; 0148  AF
        LD (PAGENO),A               ; 0149  321E03
        INC HL                      ; 014C  23
        EX DE,HL                    ; 014D  EB
        LD HL,PAGESTK               ; 014E  213303
        LD (PAGEPTR),HL             ; 0151  222103
SEL_PAGE:
        LD HL,(PAGEPTR)             ; 0154  2A2103      az oldal kezdetének eltárolása a visszalapozáshoz
        LD A,(RECLEFT)              ; 0157  3A1F03
        LD (HL),A                   ; 015A  77
        INC HL                      ; 015B  23
        LD (HL),E                   ; 015C  73
        INC HL                      ; 015D  23
        LD (HL),D                   ; 015E  72
        LD HL,ROWTAB                ; 015F  212503
        LD B,7                      ; 0162  0607        hét sor egy oldalon
SEL_FILL:
        LD A,(RECLEFT)              ; 0164  3A1F03
        OR A                        ; 0167  B7
        JR NZ,SEL_ADD               ; 0168  2006
        LD (HL),A                   ; 016A  77
        INC HL                      ; 016B  23
        LD (HL),A                   ; 016C  77
        INC HL                      ; 016D  23
        JR SEL_DJ                   ; 016E  180E
SEL_ADD:
        LD (HL),D                   ; 0170  72
        INC HL                      ; 0171  23
        LD (HL),E                   ; 0172  73
        INC HL                      ; 0173  23
        CALL NEXTREC                ; 0174  CD7302
        LD A,(RECLEFT)              ; 0177  3A1F03
        DEC A                       ; 017A  3D
        LD (RECLEFT),A              ; 017B  321F03
SEL_DJ:
        DJNZ SEL_FILL               ; 017E  10E4
        LD A,0Bh                    ; 0180  3E0B        hangjelzés helyett: kurzor haza
        CALL PUTC                   ; 0182  CDCE02
        LD A,(SELMODE)              ; 0185  3A2003
        OR A                        ; 0188  B7
        JR NZ,SEL_DEL               ; 0189  2004
        LD E,0Eh                    ; 018B  1E0E
        JR SEL_HEAD                 ; 018D  1802        0Eh üzenet: "Select format to edit"
SEL_DEL:
        LD E,0Fh                    ; 018F  1E0F        0Fh üzenet: "Select format to delete"
SEL_HEAD:
        CALL PRTMSG                 ; 0191  CD8B02
        LD DE,T_CLR3                ; 0194  110A03
        CALL PRTZ                   ; 0197  CD9202
        LD A,(PAGENO)               ; 019A  3A1E03
        OR A                        ; 019D  B7
        CALL Z,BLANKLN              ; 019E  CCC502
        JR Z,SEL_LIST               ; 01A1  2805
        LD E,10h                    ; 01A3  1E10        10h üzenet: "Previous formats page"
        CALL PRTMSG                 ; 01A5  CD8B02
SEL_LIST:
        LD HL,ROWTAB                ; 01A8  212503      a 2-8. sor kiírása
        LD B,7                      ; 01AB  0607
SEL_ROW:
        LD A,(HL)                   ; 01AD  7E
        OR A                        ; 01AE  B7
        JR Z,SEL_BLANK              ; 01AF  2831
        PUSH BC                     ; 01B1  C5
        PUSH HL                     ; 01B2  E5
        LD DE,T_INDENT              ; 01B3  110403
        CALL PRTZ                   ; 01B6  CD9202
        POP HL                      ; 01B9  E1
        POP BC                      ; 01BA  C1
        PUSH BC                     ; 01BB  C5
        PUSH HL                     ; 01BC  E5
        LD A,7                      ; 01BD  3E07
        SUB B                       ; 01BF  90
        ADD A,32h                   ; 01C0  C632        a sorszám: '2'...'8'
        CALL PUTC                   ; 01C2  CDCE02
        LD E,11h                    ; 01C5  1E11
        CALL PRTMSG                 ; 01C7  CD8B02
        POP HL                      ; 01CA  E1
        PUSH HL                     ; 01CB  E5
        LD D,(HL)                   ; 01CC  56
        INC HL                      ; 01CD  23
        LD E,(HL)                   ; 01CE  5E
        CALL PRTDOL                 ; 01CF  CDB102
        LD A,19h                    ; 01D2  3E19
        CALL PUTC                   ; 01D4  CDCE02
        POP HL                      ; 01D7  E1
        POP BC                      ; 01D8  C1
        INC HL                      ; 01D9  23
        INC HL                      ; 01DA  23
        CALL CRLF                   ; 01DB  CDBB02
        DJNZ SEL_ROW                ; 01DE  10CD
        JR SEL_FOOT                 ; 01E0  1805
SEL_BLANK:
        CALL BLANKLN                ; 01E2  CDC502
        DJNZ SEL_BLANK              ; 01E5  10FB
SEL_FOOT:
        LD A,(RECLEFT)              ; 01E7  3A1F03
        OR A                        ; 01EA  B7
        CALL Z,BLANKLN              ; 01EB  CCC502
        JR Z,SEL_EXITL              ; 01EE  2805
        LD E,12h                    ; 01F0  1E12        12h üzenet: "Next page"
        CALL PRTMSG                 ; 01F2  CD8B02
SEL_EXITL:
        LD E,13h                    ; 01F5  1E13
        CALL PRTMSG                 ; 01F7  CD8B02
        LD E,0Ch                    ; 01FA  1E0C
        CALL PRTMSG                 ; 01FC  CD8B02
SEL_KEY:
        CALL GETKEY                 ; 01FF  CD7211
        CP 30h                      ; 0202  FE30        '0': vissza a menübe
        JR NZ,SEL_K1                ; 0204  2002
        POP DE                      ; 0206  D1          a hívó visszatérési címét is eldobja
        RET                         ; 0207  C9
SEL_K1:
        CP 31h                      ; 0208  FE31        '1': előző oldal
        JR NZ,SEL_K9                ; 020A  201E
        LD A,(PAGENO)               ; 020C  3A1E03
        OR A                        ; 020F  B7
        JR Z,SEL_BAD                ; 0210  2859
        DEC A                       ; 0212  3D
        LD (PAGENO),A               ; 0213  321E03
        LD HL,(PAGEPTR)             ; 0216  2A2103
        DEC HL                      ; 0219  2B
        DEC HL                      ; 021A  2B
        DEC HL                      ; 021B  2B
        LD (PAGEPTR),HL             ; 021C  222103
        LD A,(HL)                   ; 021F  7E
        LD (RECLEFT),A              ; 0220  321F03
        INC HL                      ; 0223  23
        LD E,(HL)                   ; 0224  5E
        INC HL                      ; 0225  23
        LD D,(HL)                   ; 0226  56
        JP SEL_PAGE                 ; 0227  C35401
SEL_K9:
        CP 39h                      ; 022A  FE39        '9': következő oldal
        JR NZ,SEL_KN                ; 022C  2022
        LD A,(RECLEFT)              ; 022E  3A1F03
        OR A                        ; 0231  B7
        JR Z,SEL_BAD                ; 0232  2837
        LD A,(PAGENO)               ; 0234  3A1E03
        INC A                       ; 0237  3C
        LD (PAGENO),A               ; 0238  321E03
        LD HL,(PAGEPTR)             ; 023B  2A2103
        INC HL                      ; 023E  23
        INC HL                      ; 023F  23
        INC HL                      ; 0240  23
        LD (PAGEPTR),HL             ; 0241  222103
        LD HL,0331h                 ; 0244  213103
        LD D,(HL)                   ; 0247  56
        INC HL                      ; 0248  23
        LD E,(HL)                   ; 0249  5E
        CALL NEXTREC                ; 024A  CD7302
        JP SEL_PAGE                 ; 024D  C35401
SEL_KN:
        CP 32h                      ; 0250  FE32        '2'...'8': választás
        JP C,SEL_BAD                ; 0252  DA6B02
        CP 39h                      ; 0255  FE39
        JP NC,SEL_BAD               ; 0257  D26B02
        SUB 32h                     ; 025A  D632
        OR A                        ; 025C  B7
        RLA                         ; 025D  17
        LD B,0                      ; 025E  0600
        LD C,A                      ; 0260  4F
        LD HL,ROWTAB                ; 0261  212503
        ADD HL,BC                   ; 0264  09
        LD D,(HL)                   ; 0265  56
        INC HL                      ; 0266  23
        LD E,(HL)                   ; 0267  5E
        LD A,D                      ; 0268  7A
        OR A                        ; 0269  B7
        RET NZ                      ; 026A  C0
SEL_BAD:
        LD A,7                      ; 026B  3E07        hangjelzés
        CALL PUTC                   ; 026D  CDCE02
        JP SEL_KEY                  ; 0270  C3FF01

;---------------------------------------------------------------------------
; A következő rekord címe (DE); FFh-nál a tábla végén marad
;---------------------------------------------------------------------------
NEXTREC:
        PUSH HL                     ; 0273  E5
        PUSH BC                     ; 0274  C5
NR_1:
        LD A,(DE)                   ; 0275  1A
        CP 0FFh                     ; 0276  FEFF
        RET Z                       ; 0278  C8
        INC DE                      ; 0279  13
        CP 24h                      ; 027A  FE24
        JR NZ,NR_1                  ; 027C  20F7
        EX DE,HL                    ; 027E  EB
        LD C,(HL)                   ; 027F  4E
        INC HL                      ; 0280  23          hossz = SPT + 14h, a "$" utáni bájttól
        LD B,(HL)                   ; 0281  46
        ADD HL,BC                   ; 0282  09
        LD BC,0013h                 ; 0283  011300
        ADD HL,BC                   ; 0286  09
        EX DE,HL                    ; 0287  EB
        POP BC                      ; 0288  C1
        POP HL                      ; 0289  E1
        RET                         ; 028A  C9

;---------------------------------------------------------------------------
; Az E sorszámú üzenet kiírása
;---------------------------------------------------------------------------
PRTMSG:
        PUSH HL                     ; 028B  E5
        LD A,E                      ; 028C  7B
        CALL FINDMSG                ; 028D  CD7608
        EX DE,HL                    ; 0290  EB
        POP HL                      ; 0291  E1

;---------------------------------------------------------------------------
; 0-val lezárt szöveg kiírása (DE), a kiírt karakterek számlálásával
;---------------------------------------------------------------------------
PRTZ:
        LD A,(DE)                   ; 0292  1A
        OR A                        ; 0293  B7
        RET Z                       ; 0294  C8
        INC DE                      ; 0295  13
        CALL PUTC                   ; 0296  CDCE02
        PUSH HL                     ; 0299  E5
        LD HL,COLCNT                ; 029A  211D03
        INC (HL)                    ; 029D  34
        POP HL                      ; 029E  E1
        JR PRTZ                     ; 029F  18F1

;---------------------------------------------------------------------------
; Mezőnév kiírása; a mező oszlopát beírja a mezőtáblába
;---------------------------------------------------------------------------
PRTFIELD:
        XOR A                       ; 02A1  AF
        LD (COLCNT),A               ; 02A2  321D03
        CALL PRTMSG                 ; 02A5  CD8B02
        LD A,(COLCNT)               ; 02A8  3A1D03
        LD (HL),A                   ; 02AB  77
        INC HL                      ; 02AC  23
        INC HL                      ; 02AD  23
        INC HL                      ; 02AE  23
        INC HL                      ; 02AF  23
        RET                         ; 02B0  C9

;---------------------------------------------------------------------------
; "$" jellel lezárt szöveg kiírása (DE)
;---------------------------------------------------------------------------
PRTDOL:
        LD A,(DE)                   ; 02B1  1A
        CP 24h                      ; 02B2  FE24
        RET Z                       ; 02B4  C8
        INC DE                      ; 02B5  13
        CALL PUTC                   ; 02B6  CDCE02
        JR PRTDOL                   ; 02B9  18F6

;---------------------------------------------------------------------------
; Új sor
;---------------------------------------------------------------------------
CRLF:
        LD A,0Dh                    ; 02BB  3E0D
        CALL PUTC                   ; 02BD  CDCE02
        LD A,0Ah                    ; 02C0  3E0A
        JP PUTC                     ; 02C2  C3CE02

;---------------------------------------------------------------------------
; Üres sor (sor végének törlése, soremelés)
;---------------------------------------------------------------------------
BLANKLN:
        PUSH AF                     ; 02C5  F5
        LD DE,T_CLR1                ; 02C6  111003
        CALL PRTZ                   ; 02C9  CD9202
        POP AF                      ; 02CC  F1
        RET                         ; 02CD  C9

;---------------------------------------------------------------------------
; Egy karakter kiírása; előtte eltünteti a kurzort
;---------------------------------------------------------------------------
PUTC:
        PUSH HL                     ; 02CE  E5
        PUSH DE                     ; 02CF  D5
        PUSH BC                     ; 02D0  C5
        LD E,A                      ; 02D1  5F
        PUSH AF                     ; 02D2  F5
        CALL CUROFF                 ; 02D3  CDE002
        LD C,6                      ; 02D6  0E06        BDOS 06h: közvetlen konzol
        CALL BDOS                   ; 02D8  CD0500
        POP AF                      ; 02DB  F1
        POP BC                      ; 02DC  C1
        POP DE                      ; 02DD  D1
        POP HL                      ; 02DE  E1
        RET                         ; 02DF  C9

;---------------------------------------------------------------------------
; Kurzor kikapcsolása, ha látható
;---------------------------------------------------------------------------
CUROFF:
        LD A,(CURSTATE)             ; 02E0  3A1C03
        OR A                        ; 02E3  B7
        RET NZ                      ; 02E4  C0
CUROFF1:
        CPL                         ; 02E5  2F
        LD (CURSTATE),A             ; 02E6  321C03
        PUSH DE                     ; 02E9  D5
        LD DE,T_CUROFF              ; 02EA  111403
        CALL PRTDOL                 ; 02ED  CDB102
        POP DE                      ; 02F0  D1
        RET                         ; 02F1  C9

;---------------------------------------------------------------------------
; Kurzor bekapcsolása, ha nem látható
;---------------------------------------------------------------------------
CURON:
        LD A,(CURSTATE)             ; 02F2  3A1C03
        OR A                        ; 02F5  B7
        RET Z                       ; 02F6  C8
        PUSH DE                     ; 02F7  D5
        LD DE,T_CURON               ; 02F8  111803
        CALL PRTDOL                 ; 02FB  CDB102
        POP DE                      ; 02FE  D1
        XOR A                       ; 02FF  AF
        LD (CURSTATE),A             ; 0300  321C03
        RET                         ; 0303  C9
T_INDENT:
        DB "     "                  ; 0304              behúzás
        DB 00h                      ; 0309
T_CLR3:
        DB 19h,0Dh,0Ah,19h,0Dh,0Ah  ; 030A              három sor törlése
T_CLR1:
        DB 19h,0Dh,0Ah              ; 0310
        DB 00h                      ; 0313
T_CUROFF:
        DB 1Bh,"x5$"                ; 0314              ESC "x5"
T_CURON:
        DB 1Bh,"y5$"                ; 0318              ESC "y5"
CURSTATE:
        DB 00h                      ; 031C              FFh = a kurzor nem látszik
COLCNT:
        DB 00h                      ; 031D
PAGENO:
        DB 0D1h                     ; 031E
RECLEFT:
        DB "~"                      ; 031F
SELMODE:
        DB 00h                      ; 0320
PAGEPTR:
        DB "w#~",0E6h               ; 0321
ROWTAB:
        DB "d",0C2h,0Ch,"-~",0E6h,03h,0B3h,"w",0F1h,0FEh,",",0CAh,0E0h; 0325              a hét sor rekordcíme (felső bájt elöl)
PAGESTK:
        DB ",",0C9h,0CDh,9Dh,04h,0C3h,00h,"-",0F6h,10h,"w",0CDh,0B5h,04h,0C3h,0FFh; 0333              oldalkezdetek (3 bájt oldalanként). A fájlban itt a fordításból maradt szemét áll
        DB ",~",0E6h,7Fh,0FEh,"B",0D8h,0AFh,"w",0E5h,0AFh,"#w#w#"; 0343
        DB "w",0E1h,0C9h,0CDh,"U",0Bh,0CDh,15h,05h,"~",87h,0D4h,0C1h,04h,"#~"; 0353
        DB 0FEh,10h,0CAh,">-",0FEh,0Fh,0C4h,0C1h,04h,11h,80h,04h,0C3h,0E0h,","; 0363
        DB 22h,"C=",0CDh,"m-:",11h,">21=",0FEh,"U",0C8h,"x"; 0373
        DB 0E6h,80h,0C2h,0AFh,04h,"x",0F6h," 20=*C=",22h,"?"; 0383
        DB "=",0CDh,0DBh,0Dh,0EBh,"x",0C3h,"4",1Bh,0CDh,83h," :",0C2h,">",0B7h; 0393
        DB 0C8h,0C3h,0CDh,04h,22h,"C=~",0F6h,80h,"w|21=",0CDh; 03A3
        DB "m-x",0E6h,80h,0C2h,0AFh,04h,"*C=",0CDh,15h,"-#~"; 03B3
        DB 0E6h,94h,0C2h,0B5h,04h,"~",0E6h,"@",0B0h,0F6h," w#s#r"; 03C3
        DB "#",0D5h,0EBh,"*",0DEh,"=",0EBh,"s#r",0E1h,0C3h,"4",1Bh,0F5h,0CDh; 03D3
        DB 0B8h,"K:",0FAh,"?",0B7h,0C4h,"w/:",0F3h,"<",0B7h,0C4h,0A8h,"/"; 03E3
        DB 0F1h,"!",0ECh,"<4~=",0C2h,"Z.!]?~",0B7h,0C2h; 03F3
        DB 0E2h,"-"                 ; 0403

; ÜZENETTÁBLA: hossz, azonosító, szöveg, 0. Lezárás: FFh
MSGTAB:
        DB 2,01h                    ; 0405
        DB "Yy",0                   ; 0407
        DB 2,02h                    ; 040A
        DB "Nn",0                   ; 040C
        DB 2,03h                    ; 040F
        DB "Ss",0                   ; 0411
        DB 2,04h                    ; 0414
        DB "Dd",0                   ; 0416
        DB 8,05h                    ; 0419
        DB "NEW FILE",0             ; 041B
        DB 18,06h                   ; 0424
        DB 0Ch,1Bh,"Y!8Format Editor",0; 0426
        DB 20,07h                   ; 0439
        DB "     1) ADD a format",0 ; 043B
        DB 21,08h                   ; 0450
        DB "     2) EDIT a format",0; 0452
        DB 23,09h                   ; 0468
        DB "     3) DELETE a format",0; 046A
        DB 21,0Ah                   ; 0482
        DB "     4) EXIT and save",0; 0484
        DB 36,0Bh                   ; 049A
        DB "     5) QUIT and abandon all changes",0; 049C
        DB 24,0Ch                   ; 04C1
        DB 1Bh,"Y/      Select option: ",0; 04C3
        DB 5,0Dh                    ; 04DC
        DB 1Bh,"Y/ ",19h,0          ; 04DE
        DB 36,0Eh                   ; 04E4
        DB "               Select format to edit",0; 04E6
        DB 38,0Fh                   ; 050B
        DB "               Select format to delete",0; 050D
        DB 32,10h                   ; 0534
        DB "     1) Previous formats page",19h,0Dh,0Ah,0; 0536
        DB 2,11h                    ; 0557
        DB ") ",0                   ; 0559
        DB 31,12h                   ; 055C
        DB "     9) Next page of formats",19h,0Dh,0Ah,0; 055E
        DB 31,13h                   ; 057E
        DB "     0) EXIT to main menu",19h,0Dh,0Ah,19h,0Dh,0Ah,0; 0580
        DB 13,14h                   ; 05A0
        DB "Format name: ",0        ; 05A2
        DB 16,15h                   ; 05B0
        DB "Default format: ",0     ; 05B2
        DB 19,16h                   ; 05C3
        DB "HARDWARE PARAMETERS",0  ; 05C5
        DB 27,17h                   ; 05D9
        DB "   Single/Double density.. ",0; 05DB
        DB 27,18h                   ; 05F7
        DB "   Number of sides........ ",0; 05F9
        DB 27,19h                   ; 0615
        DB "   Tracks per side........ ",0; 0617
        DB 27,1Ah                   ; 0633
        DB "   Sectors per track...... ",0; 0635
        DB 27,1Bh                   ; 0651
        DB "   Sector size............ ",0; 0653
        DB 19,1Ch                   ; 066F
        DB "SOFTWARE PARAMETERS",0  ; 0671
        DB 27,1Dh                   ; 0685
        DB "   Block size (K)......... ",0; 0687
        DB 27,1Eh                   ; 06A3
        DB "   Reserved tracks........ ",0; 06A5
        DB 27,1Fh                   ; 06C1
        DB "   Directory entries...... ",0; 06C3
        DB 27,20h                   ; 06DF
        DB "   First physical sector.. ",0; 06E1
        DB 17,21h                   ; 06FD
        DB "Translate table: ",0    ; 06FF
        DB 26,22h                   ; 0711
        DB "too big (>64 CP/M sectors)",0; 0713
        DB 53,23h                   ; 072E
        DB "Press ESC to return to menu, CTRL-ESC to abandon edit",0; 0730
        DB 25,24h                   ; 0766
        DB "     *** CTRL-ESC pressed",0; 0768
        DB 22,25h                   ; 0782
        DB "     *** CTRL-C presed",0; 0784
        DB 31,26h                   ; 079B
        DB "     *** Disk operation aborted",0; 079D
        DB 41,27h                   ; 07BD
        DB "     *** Not enough memory for new format",0; 07BF
        DB 39,28h                   ; 07E9
        DB "     *** Cannot create format data file",0; 07EB
        DB 18,29h                   ; 0813
        DB "     *** Disk full",0   ; 0815
        DB 38,2Ah                   ; 0828
        DB "     *** Cannot close format data file",0; 082A
        DB 33,2Bh                   ; 0851
        DB "     Press RETURN to continue... ",0; 0853
        DB 0FFh                     ; 0875              lezárás

;---------------------------------------------------------------------------
; Az E (A) sorszámú üzenet címe HL-be
;---------------------------------------------------------------------------
FINDMSG:
        PUSH BC                     ; 0876  C5
        LD HL,MSGTAB                ; 0877  210504
        LD BC,0                     ; 087A  010000
FM_1:
        ADD HL,BC                   ; 087D  09
        LD C,(HL)                   ; 087E  4E
        INC C                       ; 087F  0C
        SCF                         ; 0880  37
        JR Z,FM_2                   ; 0881  2805
        INC HL                      ; 0883  23
        CP (HL)                     ; 0884  BE
        INC HL                      ; 0885  23
        JR NZ,FM_1                  ; 0886  20F5
FM_2:
        POP BC                      ; 0888  C1
        RET                         ; 0889  C9

;---------------------------------------------------------------------------
; FŐPROGRAM
;---------------------------------------------------------------------------
START:
        LD SP,NAMEBUF               ; 088A  31FA15      a verem a névpuffer alatt
        LD HL,0080h                 ; 088D  218000      a parancssornak üresnek kell lennie
        LD B,(HL)                   ; 0890  46
        INC HL                      ; 0891  23
        INC B                       ; 0892  04
ST_ARG:
        DEC B                       ; 0893  05
        JR Z,ST_OPEN                ; 0894  281B
        LD A,(HL)                   ; 0896  7E
        INC HL                      ; 0897  23
        CP 20h                      ; 0898  FE20
        JR Z,ST_ARG                 ; 089A  28F7
        CP 9                        ; 089C  FE09
        JR Z,ST_ARG                 ; 089E  28F3
        LD B,8Dh                    ; 08A0  068D        8Dh hiba: fölösleges paraméter
QUIT:
        LD C,80h                    ; 08A2  0E80        kilépés a B-ben lévő hibakóddal
        PUSH BC                     ; 08A4  C5
        LD DE,0                     ; 08A5  110000
        LD C,82h                    ; 08A8  0E82        BDOS 82h: ABORT szubrutin
        CALL BDOS                   ; 08AA  CD0500
        POP BC                      ; 08AD  C1
        JP BDOS                     ; 08AE  C30500
ST_OPEN:
        LD DE,FCB                   ; 08B1  117B13      FORMDATA.DAT megnyitása az aktuális könyvtárban
        LD C,0Fh                    ; 08B4  0E0F        BDOS 0Fh: megnyitás
        CALL BDOS                   ; 08B6  CD0500
        CP 0FFh                     ; 08B9  FEFF
        JP Z,ST_NEW                 ; 08BB  CAF208
        LD DE,FILEBUF               ; 08BE  110E17
        LD (DMAADR),DE              ; 08C1  ED537513
        LD C,1Ah                    ; 08C5  0E1A        BDOS 1Ah: átviteli cím
        PUSH DE                     ; 08C7  D5
        CALL BDOS                   ; 08C8  CD0500
        POP DE                      ; 08CB  D1
        LD HL,1                     ; 08CC  210100
        LD (V1389),HL               ; 08CF  228913      rekordméret = 1: bájtonkénti blokkolvasás
        DEC HL                      ; 08D2  2B
        LD (V139C),HL               ; 08D3  229C13
        LD (V139E),HL               ; 08D6  229E13
        LD HL,(0006h)               ; 08D9  2A0600
        DEC HL                      ; 08DC  2B
        OR A                        ; 08DD  B7
        SBC HL,DE                   ; 08DE  ED52
        LD DE,FCB                   ; 08E0  117B13
        LD C,27h                    ; 08E3  0E27        BDOS 27h: blokkos olvasás; beolvasás a memória végéig
        CALL BDOS                   ; 08E5  CD0500
        LD B,8Ch                    ; 08E8  068C        .NORAM, ha betelt a memória
        JR Z,QUIT                   ; 08EA  28B6
        LD A,H                      ; 08EC  7C
        OR L                        ; 08ED  B5
        JR NZ,MAINMENU              ; 08EE  201A
        JR ST_EMPTY                 ; 08F0  1813
ST_NEW:
        CALL CRLF                   ; 08F2  CDBB02      nincs ilyen fájl: "NEW FILE", kis várakozás
        LD E,5                      ; 08F5  1E05
        CALL PRTMSG                 ; 08F7  CD8B02
        CALL CRLF                   ; 08FA  CDBB02
        LD HL,0                     ; 08FD  210000
ST_WAIT:
        DEC HL                      ; 0900  2B
        LD A,H                      ; 0901  7C
        OR L                        ; 0902  B5
        JR NZ,ST_WAIT               ; 0903  20FB
ST_EMPTY:
        LD HL,FILEBUF               ; 0905  210E17
        XOR A                       ; 0908  AF
        LD (HL),A                   ; 0909  77

;---------------------------------------------------------------------------
; FŐMENÜ
;---------------------------------------------------------------------------
MAINMENU:
        LD DE,0C8Dh                 ; 090A  118D0C      megszakításkezelő
        LD C,82h                    ; 090D  0E82        BDOS 82h: ABORT szubrutin
        CALL BDOS                   ; 090F  CD0500
        CALL FINDEND                ; 0912  CDE909      a tábla végének megkeresése
        LD E,6                      ; 0915  1E06        6. üzenet: képernyőtörlés, "Format Editor"
        CALL PRTMSG                 ; 0917  CD8B02
        CALL CRLF                   ; 091A  CDBB02
        CALL CRLF                   ; 091D  CDBB02
        CALL CRLF                   ; 0920  CDBB02
        LD E,7                      ; 0923  1E07
        CALL MENULINE               ; 0925  CD7909
        LD E,8                      ; 0928  1E08
        CALL MENULINE               ; 092A  CD7909
        LD E,9                      ; 092D  1E09
        CALL MENULINE               ; 092F  CD7909
        LD E,0Ah                    ; 0932  1E0A
        CALL MENULINE               ; 0934  CD7909
        LD E,0Bh                    ; 0937  1E0B
        CALL MENULINE               ; 0939  CD7909
MM_KEY:
        LD E,0Ch                    ; 093C  1E0C
        CALL PRTMSG                 ; 093E  CD8B02
        CALL GETKEY                 ; 0941  CD7211
        PUSH AF                     ; 0944  F5
        LD E,0Dh                    ; 0945  1E0D
        CALL PRTMSG                 ; 0947  CD8B02
        POP AF                      ; 094A  F1          '5': kilépés mentés nélkül
        CP 35h                      ; 094B  FE35
        JP Z,QUIT0                  ; 094D  CAE109
        CP 34h                      ; 0950  FE34        '4': mentés
        JR NZ,MM_1                  ; 0952  2003
        JP SAVE                     ; 0954  C38209
MM_1:
        CP 31h                      ; 0957  FE31        '1': új formátum
        JR NZ,MM_3                  ; 0959  2005
        CALL ADDFORM                ; 095B  CD5C0E
        JR MAINMENU                 ; 095E  18AA
MM_3:
        CP 33h                      ; 0960  FE33        '3': törlés
        JR NZ,MM_2                  ; 0962  2005
        CALL DELETE                 ; 0964  CD420E
        JR MAINMENU                 ; 0967  18A1
MM_2:
        CP 32h                      ; 0969  FE32        '2': szerkesztés
        JR NZ,MM_BAD                ; 096B  2005
        CALL EDIT                   ; 096D  CD370D
        JR MAINMENU                 ; 0970  1898
MM_BAD:
        LD A,7                      ; 0972  3E07
        CALL PUTC                   ; 0974  CDCE02
        JR MM_KEY                   ; 0977  18C3
MENULINE:
        CALL PRTMSG                 ; 0979  CD8B02
        CALL CRLF                   ; 097C  CDBB02
        JP CRLF                     ; 097F  C3BB02

;---------------------------------------------------------------------------
; MENTÉS
; A régi fájlt FORMDATA.BAK névre nevezi át, majd újat ír. Az átnevezés eredményét nem nézi,
; így ha már van .BAK, az marad meg, és a régi .DAT felülíródik.
;---------------------------------------------------------------------------
SAVE:
        LD DE,RENFCB                ; 0982  119F13
        LD C,17h                    ; 0985  0E17        BDOS 17h: átnevezés
        CALL BDOS                   ; 0987  CD0500
        LD DE,NEWFCB                ; 098A  11BB13
        LD C,16h                    ; 098D  0E16        BDOS 16h: létrehozás
        CALL BDOS                   ; 098F  CD0500
        CP 0FFh                     ; 0992  FEFF
        LD E,28h                    ; 0994  1E28        28h üzenet: "Cannot create format data file"
        JP Z,FATAL                  ; 0996  CA9F0C
        LD A,0FFh                   ; 0999  3EFF        hiba esetén a félkész fájlt törölni kell
        LD (CREATED),A              ; 099B  327113
        LD DE,FILEBUF               ; 099E  110E17
        LD (DMAADR),DE              ; 09A1  ED537513
        LD C,1Ah                    ; 09A5  0E1A        BDOS 1Ah: átviteli cím
        PUSH DE                     ; 09A7  D5
        CALL BDOS                   ; 09A8  CD0500
        POP DE                      ; 09AB  D1
        LD HL,1                     ; 09AC  210100
        LD (V13C9),HL               ; 09AF  22C913
        DEC HL                      ; 09B2  2B
        LD (V13DC),HL               ; 09B3  22DC13
        LD (V13DE),HL               ; 09B6  22DE13
        LD HL,(FILEEND)             ; 09B9  2A7713      hossz = vége - kezdete + 1
        INC HL                      ; 09BC  23
        OR A                        ; 09BD  B7
        SBC HL,DE                   ; 09BE  ED52
        LD DE,NEWFCB                ; 09C0  11BB13
        LD C,26h                    ; 09C3  0E26        BDOS 26h: blokkos írás
        CALL BDOS                   ; 09C5  CD0500
        OR A                        ; 09C8  B7
        LD E,29h                    ; 09C9  1E29
        JP NZ,FATAL                 ; 09CB  C29F0C      29h üzenet: "Disk full"
        LD DE,NEWFCB                ; 09CE  11BB13
        LD C,10h                    ; 09D1  0E10        BDOS 10h: lezárás
        CALL BDOS                   ; 09D3  CD0500
        CP 0FFh                     ; 09D6  FEFF
        LD E,2Ah                    ; 09D8  1E2A        2Ah üzenet: "Cannot close format data file"
        JP Z,FATAL                  ; 09DA  CA9F0C
        XOR A                       ; 09DD  AF
        LD (CREATED),A              ; 09DE  327113
QUIT0:
        LD B,0                      ; 09E1  0600
        CALL CRLF                   ; 09E3  CDBB02
        JP QUIT                     ; 09E6  C3A208

;---------------------------------------------------------------------------
; A tábla végének (FFh) megkeresése, FILEEND beállítása
;---------------------------------------------------------------------------
FINDEND:
        LD HL,FILEBUF               ; 09E9  210E17
        LD A,(HL)                   ; 09EC  7E
        OR A                        ; 09ED  B7
        JR NZ,FE_1                  ; 09EE  2005
        INC HL                      ; 09F0  23
        LD (FILEEND),HL             ; 09F1  227713
        RET                         ; 09F4  C9
FE_1:
        INC HL                      ; 09F5  23
        LD A,(HL)                   ; 09F6  7E
        CP 0FFh                     ; 09F7  FEFF
        JR Z,FE_4                   ; 09F9  2814
FE_2:
        LD A,(HL)                   ; 09FB  7E
        CP 24h                      ; 09FC  FE24
        JR Z,FE_3                   ; 09FE  2803
        INC HL                      ; 0A00  23
        JR FE_2                     ; 0A01  18F8
FE_3:
        INC HL                      ; 0A03  23
        LD E,(HL)                   ; 0A04  5E
        INC HL                      ; 0A05  23
        LD D,(HL)                   ; 0A06  56
        DEC HL                      ; 0A07  2B
        ADD HL,DE                   ; 0A08  19
        LD BC,0013h                 ; 0A09  011300
        ADD HL,BC                   ; 0A0C  09
        JR FE_1                     ; 0A0D  18E6
FE_4:
        LD (FILEEND),HL             ; 0A0F  227713
        RET                         ; 0A12  C9

;---------------------------------------------------------------------------
; A FORMÁTUM ADATLAPJÁNAK KIRAJZOLÁSA
;---------------------------------------------------------------------------
SHOWFORM:
        LD A,0Ch                    ; 0A13  3E0C
        CALL PUTC                   ; 0A15  CDCE02
        LD IY,REC                   ; 0A18  FD210E16
        LD IX,HW                    ; 0A1C  DD21C114    a mezőtábla első oszlopbájtja
        LD HL,140Ch                 ; 0A20  210C14
        LD E,14h                    ; 0A23  1E14        név
        CALL PRTFIELD               ; 0A25  CDA102
        LD DE,NAMEBUF               ; 0A28  11FA15
        CALL PRTDOL                 ; 0A2B  CDB102
        CALL CRLF                   ; 0A2E  CDBB02
        LD E,15h                    ; 0A31  1E15        alapértelmezett formátum (Y/N)
        CALL PRTFIELD               ; 0A33  CDA102
        LD A,(IY+11h)               ; 0A36  FD7E11
        OR A                        ; 0A39  B7
        LD A,1                      ; 0A3A  3E01
        JR NZ,SF_DEF                ; 0A3C  2002
        LD A,2                      ; 0A3E  3E02
SF_DEF:
        PUSH HL                     ; 0A40  E5
        CALL FINDMSG                ; 0A41  CD7608
        LD A,(HL)                   ; 0A44  7E
        POP HL                      ; 0A45  E1
        CALL PUTC                   ; 0A46  CDCE02
        CALL CRLF                   ; 0A49  CDBB02
        CALL CRLF                   ; 0A4C  CDBB02
        LD E,16h                    ; 0A4F  1E16
        CALL PRTMSG                 ; 0A51  CD8B02
        CALL CRLF                   ; 0A54  CDBB02
        LD E,17h                    ; 0A57  1E17        sűrűség (D/S)
        CALL PRTFIELD               ; 0A59  CDA102
        LD A,(IY+0Fh)               ; 0A5C  FD7E0F
        OR A                        ; 0A5F  B7
        LD A,4                      ; 0A60  3E04
        JR NZ,SF_DENS               ; 0A62  2002
        LD A,3                      ; 0A64  3E03
SF_DENS:
        PUSH HL                     ; 0A66  E5
        CALL FINDMSG                ; 0A67  CD7608
        LD A,(HL)                   ; 0A6A  7E
        POP HL                      ; 0A6B  E1
        CALL PUTC                   ; 0A6C  CDCE02
        CALL CRLF                   ; 0A6F  CDBB02
        LD E,18h                    ; 0A72  1E18        oldalak száma
        CALL PRTFIELD               ; 0A74  CDA102
        LD A,(IY+10h)               ; 0A77  FD7E10
        OR A                        ; 0A7A  B7
        LD A,31h                    ; 0A7B  3E31
        CALL Z,PUTC                 ; 0A7D  CCCE02
        LD A,32h                    ; 0A80  3E32
        CALL NZ,PUTC                ; 0A82  C4CE02
        CALL CRLF                   ; 0A85  CDBB02
        LD E,19h                    ; 0A88  1E19        sáv oldalanként
        CALL PRTFIELD               ; 0A8A  CDA102
        LD E,(IX+04h)               ; 0A8D  DD5E04
        LD D,0                      ; 0A90  1600
        CALL PRTDEC                 ; 0A92  CDE40C
        CALL CRLF                   ; 0A95  CDBB02
        LD E,1Ah                    ; 0A98  1E1A        szektor sávonként
        CALL PRTFIELD               ; 0A9A  CDA102
        LD E,(IX)                   ; 0A9D  DD5E00
        LD D,0                      ; 0AA0  1600
        CALL PRTDEC                 ; 0AA2  CDE40C
        CALL CRLF                   ; 0AA5  CDBB02
        LD E,1Bh                    ; 0AA8  1E1B        szektorméret
        CALL PRTFIELD               ; 0AAA  CDA102
        CALL SECSIZE                ; 0AAD  CD150C
        CALL PRTDEC                 ; 0AB0  CDE40C
        CALL CRLF                   ; 0AB3  CDBB02
        CALL CRLF                   ; 0AB6  CDBB02
        LD E,1Ch                    ; 0AB9  1E1C
        CALL PRTMSG                 ; 0ABB  CD8B02
        CALL CRLF                   ; 0ABE  CDBB02
        LD E,1Dh                    ; 0AC1  1E1D        blokkméret
        CALL PRTFIELD               ; 0AC3  CDA102
        CALL BLKSIZE                ; 0AC6  CD240C
        CALL PRTDEC                 ; 0AC9  CDE40C
        CALL CRLF                   ; 0ACC  CDBB02
        LD E,1Eh                    ; 0ACF  1E1E        fenntartott sávok
        CALL PRTFIELD               ; 0AD1  CDA102
        LD E,(IY+0Dh)               ; 0AD4  FD5E0D
        LD D,(IY+0Eh)               ; 0AD7  FD560E
        CALL PRTDEC                 ; 0ADA  CDE40C
        CALL CRLF                   ; 0ADD  CDBB02      könyvtári bejegyzések (DRM + 1)
        LD E,1Fh                    ; 0AE0  1E1F
        CALL PRTFIELD               ; 0AE2  CDA102
        LD E,(IY+07h)               ; 0AE5  FD5E07
        LD D,(IY+08h)               ; 0AE8  FD5608
        INC DE                      ; 0AEB  13
        CALL PRTDEC                 ; 0AEC  CDE40C
        CALL CRLF                   ; 0AEF  CDBB02
        LD E,20h                    ; 0AF2  1E20        első fizikai szektor
        CALL PRTFIELD               ; 0AF4  CDA102
        LD E,(IY+13h)               ; 0AF7  FD5E13
        LD D,0                      ; 0AFA  1600
        CALL PRTDEC                 ; 0AFC  CDE40C
        CALL CRLF                   ; 0AFF  CDBB02
        CALL CRLF                   ; 0B02  CDBB02
        LD E,21h                    ; 0B05  1E21        fordítótábla
        CALL PRTFIELD               ; 0B07  CDA102
        CALL SHOWTRAN               ; 0B0A  CD180B
        LD DE,HOMELAST              ; 0B0D  110014      23h üzenet: "Press ESC to return..."
        CALL PRTZ                   ; 0B10  CD9202
        LD E,23h                    ; 0B13  1E23
        JP PRTMSG                   ; 0B15  C38B02

;---------------------------------------------------------------------------
; A SZEKTORFORDÍTÓ TÁBLA KIÍRÁSA (vagy "N", illetve "too big")
;---------------------------------------------------------------------------
SHOWTRAN:
        PUSH DE                     ; 0B18  D5
        LD A,(IX)                   ; 0B19  DD7E00
        OR A                        ; 0B1C  B7
        JR NZ,TR_CHK                ; 0B1D  2014
TR_NO:
        LD DE,1437h                 ; 0B1F  113714      "N"
        CALL GOTOXY                 ; 0B22  CD5A11
        LD A,2                      ; 0B25  3E02
        CALL FINDMSG                ; 0B27  CD7608
        LD A,(HL)                   ; 0B2A  7E
        CALL PUTC                   ; 0B2B  CDCE02
        CALL CLR6                   ; 0B2E  CDC80B
        POP DE                      ; 0B31  D1
        RET                         ; 0B32  C9
TR_CHK:
        CALL CPMSECS                ; 0B33  CD470C
        JR C,TR_YES                 ; 0B36  3810
        LD DE,1437h                 ; 0B38  113714      több mint 64 CP/M szektor sávonként
        CALL GOTOXY                 ; 0B3B  CD5A11
        LD E,22h                    ; 0B3E  1E22
        CALL PRTMSG                 ; 0B40  CD8B02
        CALL CLR6                   ; 0B43  CDC80B
        POP DE                      ; 0B46  D1
        RET                         ; 0B47  C9
TR_YES:
        LD A,(IX+05h)               ; 0B48  DD7E05
        OR A                        ; 0B4B  B7
        JR Z,TR_NO                  ; 0B4C  28D1
        LD A,C                      ; 0B4E  79
        LD (NSECS),A                ; 0B4F  327913
        PUSH BC                     ; 0B52  C5
        LD DE,1437h                 ; 0B53  113714
        CALL GOTOXY                 ; 0B56  CD5A11
        LD A,1                      ; 0B59  3E01
        CALL FINDMSG                ; 0B5B  CD7608
        LD A,(HL)                   ; 0B5E  7E
        CALL PUTC                   ; 0B5F  CDCE02
        CALL CLR6                   ; 0B62  CDC80B
        LD DE,TABPOS                ; 0B65  113F14
        CALL GOTOXY                 ; 0B68  CD5A11
        POP BC                      ; 0B6B  C1
        INC B                       ; 0B6C  04
        LD A,1                      ; 0B6D  3E01
TR_BIT:
        SLA A                       ; 0B6F  CB27
        DJNZ TR_BIT                 ; 0B71  10FC
        SRL A                       ; 0B73  CB3F        hányszor annyi CP/M szektor jut egy fizikai szektorra
        LD B,A                      ; 0B75  47
        CALL TABPTR                 ; 0B76  CDD50B
        EXX                         ; 0B79  D9
        LD HL,TABPOS                ; 0B7A  213F14
        LD B,(HL)                   ; 0B7D  46
        INC HL                      ; 0B7E  23
        LD C,(HL)                   ; 0B7F  4E
        LD HL,POSTAB                ; 0B80  214114
        EXX                         ; 0B83  D9
        LD C,(IX)                   ; 0B84  DD4E00      soronként 16 szám
TR_ROW:
        LD E,10h                    ; 0B87  1E10
TR_COL:
        PUSH BC                     ; 0B89  C5
TR_NUM:
        LD A,(HL)                   ; 0B8A  7E
        INC HL                      ; 0B8B  23
        CALL PRTDEC3                ; 0B8C  CD1B0D      a szám képernyőhelyét is felírja (POSTAB)
        EXX                         ; 0B8F  D9
        LD (HL),B                   ; 0B90  70
        INC HL                      ; 0B91  23
        LD (HL),C                   ; 0B92  71
        INC HL                      ; 0B93  23
        INC C                       ; 0B94  0C
        INC C                       ; 0B95  0C
        INC C                       ; 0B96  0C
        EXX                         ; 0B97  D9
        DEC E                       ; 0B98  1D
        DJNZ TR_NUM                 ; 0B99  10EF
        POP BC                      ; 0B9B  C1
        LD A,B                      ; 0B9C  78
        CP 1                        ; 0B9D  FE01
        JR Z,TR_NX                  ; 0B9F  2810
        LD A,E                      ; 0BA1  7B
        OR A                        ; 0BA2  B7
        JR Z,TR_NL                  ; 0BA3  2814
        LD A,20h                    ; 0BA5  3E20
        CALL PUTC                   ; 0BA7  CDCE02
        CALL PUTC                   ; 0BAA  CDCE02
        EXX                         ; 0BAD  D9
        INC C                       ; 0BAE  0C
        INC C                       ; 0BAF  0C
        EXX                         ; 0BB0  D9
TR_NX:
        DEC C                       ; 0BB1  0D
        JR NZ,TR_COL                ; 0BB2  20D5
        CALL BLANKLN                ; 0BB4  CDC502
        POP DE                      ; 0BB7  D1
        RET                         ; 0BB8  C9
TR_NL:
        CALL BLANKLN                ; 0BB9  CDC502
        EXX                         ; 0BBC  D9
        INC B                       ; 0BBD  04
        LD A,(V1440)                ; 0BBE  3A4014
        LD C,A                      ; 0BC1  4F
        EXX                         ; 0BC2  D9
        DEC C                       ; 0BC3  0D
        JR NZ,TR_ROW                ; 0BC4  20C1
        POP DE                      ; 0BC6  D1
        RET                         ; 0BC7  C9

;---------------------------------------------------------------------------
; Hat sor törlése
;---------------------------------------------------------------------------
CLR6:
        LD B,6                      ; 0BC8  0606
C6_1:
        LD A,19h                    ; 0BCA  3E19
        CALL PUTC                   ; 0BCC  CDCE02
        CALL CRLF                   ; 0BCF  CDBB02
        DJNZ C6_1                   ; 0BD2  10F6
        RET                         ; 0BD4  C9

;---------------------------------------------------------------------------
; HL = a fordítótábla címe a rekordban; ZF=1, ha nincs tábla
;---------------------------------------------------------------------------
TABPTR:
        PUSH BC                     ; 0BD5  C5
        PUSH IY                     ; 0BD6  FDE5
        POP HL                      ; 0BD8  E1
        LD BC,0014h                 ; 0BD9  011400
        ADD HL,BC                   ; 0BDC  09
        POP BC                      ; 0BDD  C1
        LD A,(IX)                   ; 0BDE  DD7E00
        OR A                        ; 0BE1  B7
        RET Z                       ; 0BE2  C8
        LD A,(IX+05h)               ; 0BE3  DD7E05
        OR A                        ; 0BE6  B7
        RET                         ; 0BE7  C9

;---------------------------------------------------------------------------
; A FORDÍTÓTÁBLA ÚJRATÖLTÉSE 1, 2, 3 ... sorrenddel, majd kiírása
;---------------------------------------------------------------------------
RESETTAB:
        PUSH DE                     ; 0BE8  D5
        CALL CPMSECS                ; 0BE9  CD470C
        JR C,RT_1                   ; 0BEC  3802
        LD C,40h                    ; 0BEE  0E40
RT_1:
        LD A,C                      ; 0BF0  79
        OR A                        ; 0BF1  B7
        JR NZ,RT_2                  ; 0BF2  2002
        LD C,40h                    ; 0BF4  0E40
RT_2:
        CALL TABPTR                 ; 0BF6  CDD50B
        XOR A                       ; 0BF9  AF
RT_3:
        INC A                       ; 0BFA  3C
        LD (HL),A                   ; 0BFB  77
        INC HL                      ; 0BFC  23
        DEC C                       ; 0BFD  0D
        JR NZ,RT_3                  ; 0BFE  20FA
RT_SHOW:
        CALL SHOWTRAN               ; 0C00  CD180B      ezt a hívást a NEWTAB ideiglenesen egy RET-re irányítja
        POP DE                      ; 0C03  D1
RT_RET:
        RET                         ; 0C04  C9

;---------------------------------------------------------------------------
; RESETTAB kiírás nélkül (önmódosító kód)
;---------------------------------------------------------------------------
NEWTAB:
        LD HL,RT_RET                ; 0C05  21040C
        LD (V0C01),HL               ; 0C08  22010C
        CALL RESETTAB               ; 0C0B  CDE80B
        LD HL,SHOWTRAN              ; 0C0E  21180B
        LD (V0C01),HL               ; 0C11  22010C
        RET                         ; 0C14  C9

;---------------------------------------------------------------------------
; DE = szektorméret (128 << PSH)
;---------------------------------------------------------------------------
SECSIZE:
        LD A,(IY+12h)               ; 0C15  FD7E12
        LD DE,0080h                 ; 0C18  118000
        OR A                        ; 0C1B  B7
SS_1:
        RET Z                       ; 0C1C  C8
        SLA E                       ; 0C1D  CB23
        RL D                        ; 0C1F  CB12
        DEC A                       ; 0C21  3D
        JR SS_1                     ; 0C22  18F8

;---------------------------------------------------------------------------
; DE = blokkméret K-ban (1 << (BSH-3))
;---------------------------------------------------------------------------
BLKSIZE:
        LD A,(IY+02h)               ; 0C24  FD7E02
        LD DE,1                     ; 0C27  110100
        DEC A                       ; 0C2A  3D
        DEC A                       ; 0C2B  3D
BS_1:
        DEC A                       ; 0C2C  3D
        RET Z                       ; 0C2D  C8
        SLA E                       ; 0C2E  CB23
        JR BS_1                     ; 0C30  18FA

;---------------------------------------------------------------------------
; Érvényes szektorméret-e (128, 256, 512, 1024)? ZF=1: igen, B = PSH
;---------------------------------------------------------------------------
CHKSEC:
        PUSH DE                     ; 0C32  D5
        LD DE,0080h                 ; 0C33  118000
        LD B,4                      ; 0C36  0604
CS_1:
        OR A                        ; 0C38  B7
        PUSH HL                     ; 0C39  E5
        SBC HL,DE                   ; 0C3A  ED52
        POP HL                      ; 0C3C  E1
        JR Z,CS_OK                  ; 0C3D  282D
        EX DE,HL                    ; 0C3F  EB
        ADD HL,HL                   ; 0C40  29
        EX DE,HL                    ; 0C41  EB
        DJNZ CS_1                   ; 0C42  10F4
        INC B                       ; 0C44  04
        POP DE                      ; 0C45  D1
        RET                         ; 0C46  C9

;---------------------------------------------------------------------------
; CP/M SZEKTOROK SÁVONKÉNT. HL, C = érték; CF=1, ha legfeljebb 64
;---------------------------------------------------------------------------
CPMSECS:
        LD L,(IX+01h)               ; 0C47  DD6E01
        LD H,(IX+02h)               ; 0C4A  DD6602
        CALL CHKSEC                 ; 0C4D  CD320C
        PUSH BC                     ; 0C50  C5
        LD A,B                      ; 0C51  78
        OR A                        ; 0C52  B7
        LD L,(IX)                   ; 0C53  DD6E00
        LD H,0                      ; 0C56  2600
        JR Z,CM_2                   ; 0C58  2806
CM_1:
        SLA L                       ; 0C5A  CB25
        RL H                        ; 0C5C  CB14
        DJNZ CM_1                   ; 0C5E  10FA
CM_2:
        POP BC                      ; 0C60  C1
        LD A,H                      ; 0C61  7C
        OR A                        ; 0C62  B7
        JR NZ,CM_BIG                ; 0C63  2005
        LD C,L                      ; 0C65  4D
        LD A,C                      ; 0C66  79
        CP 41h                      ; 0C67  FE41
        RET                         ; 0C69  C9
CM_BIG:
        OR A                        ; 0C6A  B7
        RET                         ; 0C6B  C9
CS_OK:
        POP DE                      ; 0C6C  D1
        LD A,4                      ; 0C6D  3E04
        SUB B                       ; 0C6F  90
        LD B,A                      ; 0C70  47
        XOR A                       ; 0C71  AF
        RET                         ; 0C72  C9

;---------------------------------------------------------------------------
; Érvényes blokkméret-e (2 hatványa)? ZF=1: igen, B = BSH
;---------------------------------------------------------------------------
CHKBLK:
        LD A,H                      ; 0C73  7C
        OR A                        ; 0C74  B7
        RET NZ                      ; 0C75  C0
        OR L                        ; 0C76  B5
        JR Z,CB_BAD                 ; 0C77  280A
        LD B,2                      ; 0C79  0602
CB_1:
        INC B                       ; 0C7B  04
        SRL L                       ; 0C7C  CB3D
        JR NC,CB_1                  ; 0C7E  30FB
        LD A,L                      ; 0C80  7D
        OR A                        ; 0C81  B7
        RET Z                       ; 0C82  C8
CB_BAD:
        XOR A                       ; 0C83  AF
        INC A                       ; 0C84  3C
        RET                         ; 0C85  C9

;---------------------------------------------------------------------------
; MEGSZAKÍTÁSKEZELŐ a főmenüben és szerkesztés közben. A = hibakód
;---------------------------------------------------------------------------
SAVEABORT:
        PUSH AF                     ; 0C86  F5          képernyőtörlés
        LD A,0Ch                    ; 0C87  3E0C
        CALL PUTC                   ; 0C89  CDCE02
        POP AF                      ; 0C8C  F1
        CP 0ADh                     ; 0C8D  FEAD
        LD E,26h                    ; 0C8F  1E26        .ABORT: 26h üzenet
        JR Z,FATAL                  ; 0C91  280C
        CP 0F5h                     ; 0C93  FEF5
        LD E,24h                    ; 0C95  1E24        .STOP: 24h üzenet
        JR Z,FATAL                  ; 0C97  2806
        CP 92h                      ; 0C99  FE92        .CTRLC: 25h üzenet
        JR NZ,FT_2                  ; 0C9B  202D
        LD E,25h                    ; 0C9D  1E25

;---------------------------------------------------------------------------
; HIBAÜZENET (E), majd vissza a főmenübe. A félkész fájlt lezárja és törli
;---------------------------------------------------------------------------
FATAL:
        PUSH DE                     ; 0C9F  D5
        LD HL,CREATED               ; 0CA0  217113
        LD A,(HL)                   ; 0CA3  7E
        LD (HL),0                   ; 0CA4  3600
        OR A                        ; 0CA6  B7
        JR Z,FT_1                   ; 0CA7  2810
        LD DE,NEWFCB                ; 0CA9  11BB13
        LD C,10h                    ; 0CAC  0E10        BDOS 10h: lezárás
        CALL BDOS                   ; 0CAE  CD0500
        LD DE,NEWFCB                ; 0CB1  11BB13
        LD C,13h                    ; 0CB4  0E13        BDOS 13h: törlés
        CALL BDOS                   ; 0CB6  CD0500
FT_1:
        LD E,0Dh                    ; 0CB9  1E0D
        CALL PRTMSG                 ; 0CBB  CD8B02
        CALL CLR6                   ; 0CBE  CDC80B
        LD E,0Dh                    ; 0CC1  1E0D
        CALL PRTMSG                 ; 0CC3  CD8B02
        POP DE                      ; 0CC6  D1
        CALL PRTMSG                 ; 0CC7  CD8B02
FT_2:
        LD SP,NAMEBUF               ; 0CCA  31FA15
        CALL CRLF                   ; 0CCD  CDBB02
        LD E,2Bh                    ; 0CD0  1E2B
        CALL PRTMSG                 ; 0CD2  CD8B02
FT_KEY:
        LD A,7                      ; 0CD5  3E07        RETURN-re vár
        CALL PUTC                   ; 0CD7  CDCE02
        CALL GETKEY                 ; 0CDA  CD7211
        CP 0Dh                      ; 0CDD  FE0D
        JR NZ,FT_KEY                ; 0CDF  20F4
        JP MAINMENU                 ; 0CE1  C30A09

;---------------------------------------------------------------------------
; DE kiírása tízes számrendszerben
;---------------------------------------------------------------------------
PRTDEC:
        PUSH HL                     ; 0CE4  E5
        PUSH DE                     ; 0CE5  D5
        PUSH BC                     ; 0CE6  C5
        CALL TODEC                  ; 0CE7  CDF10C
        CALL PRTZ                   ; 0CEA  CD9202
        POP BC                      ; 0CED  C1
        POP DE                      ; 0CEE  D1
        POP HL                      ; 0CEF  E1
        RET                         ; 0CF0  C9

;---------------------------------------------------------------------------
; DE átalakítása számjegyekké. Ki: DE = a szöveg eleje
;---------------------------------------------------------------------------
TODEC:
        LD B,6                      ; 0CF1  0606
        LD HL,13F4h                 ; 0CF3  21F413
TD_1:
        LD (HL),20h                 ; 0CF6  3620
        INC HL                      ; 0CF8  23
        DJNZ TD_1                   ; 0CF9  10FB
        LD (HL),0                   ; 0CFB  3600
        DEC HL                      ; 0CFD  2B
        EX DE,HL                    ; 0CFE  EB
TD_2:
        LD BC,0FFFFh                ; 0CFF  01FFFF
        PUSH DE                     ; 0D02  D5
        LD DE,0Ah                   ; 0D03  110A00
TD_3:
        OR A                        ; 0D06  B7
        SBC HL,DE                   ; 0D07  ED52
        INC BC                      ; 0D09  03
        JR NC,TD_3                  ; 0D0A  30FA
        ADD HL,DE                   ; 0D0C  19
        LD A,L                      ; 0D0D  7D
        ADD A,30h                   ; 0D0E  C630
        POP DE                      ; 0D10  D1
        LD (DE),A                   ; 0D11  12
        DEC DE                      ; 0D12  1B
        LD H,B                      ; 0D13  60
        LD L,C                      ; 0D14  69
        LD A,H                      ; 0D15  7C
        OR L                        ; 0D16  B5
        JR NZ,TD_2                  ; 0D17  20E6
        INC DE                      ; 0D19  13
        RET                         ; 0D1A  C9

;---------------------------------------------------------------------------
; Az A szám kiírása három karakteren
;---------------------------------------------------------------------------
PRTDEC3:
        PUSH AF                     ; 0D1B  F5
        PUSH HL                     ; 0D1C  E5
        PUSH DE                     ; 0D1D  D5
        PUSH BC                     ; 0D1E  C5
        LD E,A                      ; 0D1F  5F
        LD D,0                      ; 0D20  1600
        CALL TODEC                  ; 0D22  CDF10C
P3_1:
        LD A,(DE)                   ; 0D25  1A
        CP 0                        ; 0D26  FE00
        INC DE                      ; 0D28  13
        JR NZ,P3_1                  ; 0D29  20FA
        DEC DE                      ; 0D2B  1B
        DEC DE                      ; 0D2C  1B
        DEC DE                      ; 0D2D  1B
        DEC DE                      ; 0D2E  1B
        CALL PRTZ                   ; 0D2F  CD9202
        POP BC                      ; 0D32  C1
        POP DE                      ; 0D33  D1
        POP HL                      ; 0D34  E1
        POP AF                      ; 0D35  F1
        RET                         ; 0D36  C9

;---------------------------------------------------------------------------
; 2. MENÜPONT: FORMÁTUM SZERKESZTÉSE
;---------------------------------------------------------------------------
EDIT:
        LD A,(FILEBUF)              ; 0D37  3A0E17
        OR A                        ; 0D3A  B7
        RET Z                       ; 0D3B  C8
        XOR A                       ; 0D3C  AF          0 = szerkesztésre választunk
        LD (SELMODE),A              ; 0D3D  322003
        CALL SELECT                 ; 0D40  CD3C01
        PUSH DE                     ; 0D43  D5
        EX DE,HL                    ; 0D44  EB          a név és a paraméterek munkaterületre másolása
        LD DE,NAMEBUF               ; 0D45  11FA15
        CALL COPYNAME               ; 0D48  CDE50E
        LD C,(HL)                   ; 0D4B  4E
        INC HL                      ; 0D4C  23
        LD B,(HL)                   ; 0D4D  46
        DEC HL                      ; 0D4E  2B
        PUSH HL                     ; 0D4F  E5
        LD HL,0014h                 ; 0D50  211400
        ADD HL,BC                   ; 0D53  09
        LD B,H                      ; 0D54  44
        LD C,L                      ; 0D55  4D
        LD DE,REC                   ; 0D56  110E16
        POP HL                      ; 0D59  E1
        LDIR                        ; 0D5A  EDB0
        LD IX,HW                    ; 0D5C  DD21C114
        LD IY,REC                   ; 0D60  FD210E16    SPT visszaszámolása fizikai szektorokra
        LD L,(IY)                   ; 0D64  FD6E00
        LD H,(IY+01h)               ; 0D67  FD6601
        LD A,(IY+12h)               ; 0D6A  FD7E12
        OR A                        ; 0D6D  B7
        JR Z,ED_2                   ; 0D6E  2807
ED_1:
        SRL H                       ; 0D70  CB3C
        RR L                        ; 0D72  CB1D
        DEC A                       ; 0D74  3D
        JR NZ,ED_1                  ; 0D75  20F9
ED_2:
        LD (IX),L                   ; 0D77  DD7500
        CALL SECSIZE                ; 0D7A  CD150C
        LD (IX+01h),E               ; 0D7D  DD7301
        LD (IX+02h),D               ; 0D80  DD7202
        CALL BLKSIZE                ; 0D83  CD240C
        LD (IX+03h),E               ; 0D86  DD7303
        LD L,(IY+05h)               ; 0D89  FD6E05
        LD H,(IY+06h)               ; 0D8C  FD6606      sávok száma = (DSM+1) x blokkméret / SPT + fenntartott sávok
        INC HL                      ; 0D8F  23
        CALL MUL                    ; 0D90  CD4313
        LD DE,8                     ; 0D93  110800
        CALL MUL                    ; 0D96  CD4313
        LD E,(IY)                   ; 0D99  FD5E00
        LD D,(IY+01h)               ; 0D9C  FD5601
        CALL DIV                    ; 0D9F  CD5313
        JR Z,ED_3                   ; 0DA2  2801
        INC HL                      ; 0DA4  23
ED_3:
        LD E,(IY+0Dh)               ; 0DA5  FD5E0D
        LD D,(IY+0Eh)               ; 0DA8  FD560E
        ADD HL,DE                   ; 0DAB  19
        LD A,(IY+10h)               ; 0DAC  FD7E10
        OR A                        ; 0DAF  B7
        JR Z,ED_4                   ; 0DB0  2807
        SRL H                       ; 0DB2  CB3C        kétoldalas: felezés
        RR L                        ; 0DB4  CB1D
        JR NC,ED_4                  ; 0DB6  3001
        INC HL                      ; 0DB8  23
ED_4:
        LD (IX+04h),L               ; 0DB9  DD7504
        CALL TABPTR                 ; 0DBC  CDD50B
        LD A,(IY)                   ; 0DBF  FD7E00      valódi fordítótábla-e, vagy csak 1, 2, 3 ... ?
        OR A                        ; 0DC2  B7
        JR Z,ED_NOTAB               ; 0DC3  280B
        XOR A                       ; 0DC5  AF
ED_5:
        INC A                       ; 0DC6  3C
        CP (HL)                     ; 0DC7  BE
        JR NZ,ED_TAB                ; 0DC8  200C
        CP (IY)                     ; 0DCA  FDBE00
        INC HL                      ; 0DCD  23
        JR NZ,ED_5                  ; 0DCE  20F6
ED_NOTAB:
        LD (IX+05h),0               ; 0DD0  DD360500
        JR ED_GO                    ; 0DD4  1804
ED_TAB:
        LD (IX+05h),1               ; 0DD6  DD360501
ED_GO:
        CALL EDITFORM               ; 0DDA  CDEE0E
        POP DE                      ; 0DDD  D1          CTRL-C: nincs változtatás
        RET Z                       ; 0DDE  C8
        PUSH DE                     ; 0DDF  D5
        CALL NEXTREC                ; 0DE0  CD7302
        POP HL                      ; 0DE3  E1
        PUSH HL                     ; 0DE4  E5
        PUSH DE                     ; 0DE5  D5
        EX DE,HL                    ; 0DE6  EB
        OR A                        ; 0DE7  B7
        SBC HL,DE                   ; 0DE8  ED52
        PUSH HL                     ; 0DEA  E5
        CALL NEWLEN                 ; 0DEB  CDD30E      az új rekord hossza
        LD (TMP),HL                 ; 0DEE  227213
        POP DE                      ; 0DF1  D1
        OR A                        ; 0DF2  B7
        EX DE,HL                    ; 0DF3  EB
        SBC HL,DE                   ; 0DF4  ED52
        JR Z,ED_SAME                ; 0DF6  2829        azonos hossz
        JR C,ED_GROW                ; 0DF8  382A        hosszabb lett
        POP DE                      ; 0DFA  D1          rövidebb: a többi rekord előrébb húzása
        PUSH HL                     ; 0DFB  E5
        CALL TAILLEN                ; 0DFC  CDB70E
        POP DE                      ; 0DFF  D1
        PUSH HL                     ; 0E00  E5
        OR A                        ; 0E01  B7
        SBC HL,DE                   ; 0E02  ED52
        POP DE                      ; 0E04  D1
        EX DE,HL                    ; 0E05  EB
        LDIR                        ; 0E06  EDB0
ED_STORE:
        POP DE                      ; 0E08  D1          név és paraméterek visszaírása
        LD BC,(TMP)                 ; 0E09  ED4B7213
        LD HL,NAMEBUF               ; 0E0D  21FA15
ED_S1:
        LD A,(HL)                   ; 0E10  7E
        LD (DE),A                   ; 0E11  12
        INC HL                      ; 0E12  23
        INC DE                      ; 0E13  13
        DEC BC                      ; 0E14  0B
        CP 24h                      ; 0E15  FE24
        JR NZ,ED_S1                 ; 0E17  20F7
        LD HL,REC                   ; 0E19  210E16
        LDIR                        ; 0E1C  EDB0
        JP FINDEND                  ; 0E1E  C3E909
ED_SAME:
        POP DE                      ; 0E21  D1
        JR ED_STORE                 ; 0E22  18E4
ED_GROW:
        ADD HL,DE                   ; 0E24  19          hátrébb tolás, ha elfér
        EX DE,HL                    ; 0E25  EB
        OR A                        ; 0E26  B7
        SBC HL,DE                   ; 0E27  ED52
        POP DE                      ; 0E29  D1
        PUSH HL                     ; 0E2A  E5
        CALL TAILLEN                ; 0E2B  CDB70E
        LD HL,(FILEEND)             ; 0E2E  2A7713
        POP DE                      ; 0E31  D1
        PUSH HL                     ; 0E32  E5
        ADD HL,DE                   ; 0E33  19
        CALL CHKMEM                 ; 0E34  CDA80E
        JR NC,ED_NOMEM              ; 0E37  3006
        POP DE                      ; 0E39  D1
        EX DE,HL                    ; 0E3A  EB
        LDDR                        ; 0E3B  EDB8
        JR ED_STORE                 ; 0E3D  18C9
ED_NOMEM:
        POP DE                      ; 0E3F  D1
        POP DE                      ; 0E40  D1
        RET                         ; 0E41  C9

;---------------------------------------------------------------------------
; 3. MENÜPONT: FORMÁTUM TÖRLÉSE (megerősítés nélkül, de csak a memóriában)
;---------------------------------------------------------------------------
DELETE:
        LD A,(FILEBUF)              ; 0E42  3A0E17
        OR A                        ; 0E45  B7
        RET Z                       ; 0E46  C8
        LD (SELMODE),A              ; 0E47  322003
        CALL SELECT                 ; 0E4A  CD3C01
        PUSH DE                     ; 0E4D  D5
        CALL NEXTREC                ; 0E4E  CD7302
        CALL TAILLEN                ; 0E51  CDB70E
        POP DE                      ; 0E54  D1
        LDIR                        ; 0E55  EDB0
        LD HL,FILEBUF               ; 0E57  210E17      a rekordok száma eggyel kevesebb
        DEC (HL)                    ; 0E5A  35
        RET                         ; 0E5B  C9

;---------------------------------------------------------------------------
; 1. MENÜPONT: ÚJ FORMÁTUM az alapértékekkel
;---------------------------------------------------------------------------
ADDFORM:
        LD HL,(FILEEND)             ; 0E5C  2A7713
        LD BC,0068h                 ; 0E5F  016800
        ADD HL,BC                   ; 0E62  09
        CALL CHKMEM                 ; 0E63  CDA80E
        RET NC                      ; 0E66  D0
        LD HL,DEFREC                ; 0E67  21C714
        LD DE,REC                   ; 0E6A  110E16
        LD BC,0014h                 ; 0E6D  011400
        LDIR                        ; 0E70  EDB0
        LD HL,DEFHW                 ; 0E72  21DB14
        LD DE,HW                    ; 0E75  11C114
        LD BC,6                     ; 0E78  010600
        LDIR                        ; 0E7B  EDB0
        LD IY,REC                   ; 0E7D  FD210E16
        LD IX,HW                    ; 0E81  DD21C114
        CALL NEWTAB                 ; 0E85  CD050C      fordítótábla feltöltése
        LD HL,NAMEBUF               ; 0E88  21FA15
        LD A,24h                    ; 0E8B  3E24
        LD (HL),A                   ; 0E8D  77
        CALL EDITFORM               ; 0E8E  CDEE0E      szerkesztés; a CTRL-C eredményét itt nem vizsgálja, a formátum így is bekerül
        LD DE,(FILEEND)             ; 0E91  ED5B7713    hozzáírás a tábla végére
        LD HL,NAMEBUF               ; 0E95  21FA15
        CALL COPYNAME               ; 0E98  CDE50E
        CALL RECLEN                 ; 0E9B  CDC30E
        LDIR                        ; 0E9E  EDB0
        LD A,0FFh                   ; 0EA0  3EFF        új táblavég
        LD (DE),A                   ; 0EA2  12
        LD HL,FILEBUF               ; 0EA3  210E17
        INC (HL)                    ; 0EA6  34
        RET                         ; 0EA7  C9

;---------------------------------------------------------------------------
; Elfér-e a memóriában? Ha nem: 27h üzenet
;---------------------------------------------------------------------------
CHKMEM:
        PUSH HL                     ; 0EA8  E5
        LD DE,(0006h)               ; 0EA9  ED5B0600
        OR A                        ; 0EAD  B7
        SBC HL,DE                   ; 0EAE  ED52
        POP HL                      ; 0EB0  E1
        RET C                       ; 0EB1  D8
        LD E,27h                    ; 0EB2  1E27
        JP FATAL                    ; 0EB4  C39F0C

;---------------------------------------------------------------------------
; BC = a DE-től a tábla végéig tartó rész hossza
;---------------------------------------------------------------------------
TAILLEN:
        PUSH DE                     ; 0EB7  D5
        LD HL,(FILEEND)             ; 0EB8  2A7713
        OR A                        ; 0EBB  B7
        SBC HL,DE                   ; 0EBC  ED52
        LD B,H                      ; 0EBE  44
        LD C,L                      ; 0EBF  4D
        INC BC                      ; 0EC0  03
        POP HL                      ; 0EC1  E1
        RET                         ; 0EC2  C9

;---------------------------------------------------------------------------
; BC = SPT + 14h, HL = REC
;---------------------------------------------------------------------------
RECLEN:
        LD HL,REC                   ; 0EC3  210E16
        PUSH HL                     ; 0EC6  E5
        LD C,(HL)                   ; 0EC7  4E
        INC HL                      ; 0EC8  23
        LD H,(HL)                   ; 0EC9  66
        LD L,C                      ; 0ECA  69
        LD BC,0014h                 ; 0ECB  011400
        ADD HL,BC                   ; 0ECE  09
        LD B,H                      ; 0ECF  44
        LD C,L                      ; 0ED0  4D
        POP HL                      ; 0ED1  E1
        RET                         ; 0ED2  C9

;---------------------------------------------------------------------------
; HL = a szerkesztett rekord teljes hossza névvel együtt
;---------------------------------------------------------------------------
NEWLEN:
        CALL RECLEN                 ; 0ED3  CDC30E
        LD HL,0                     ; 0ED6  210000
        LD DE,NAMEBUF               ; 0ED9  11FA15
NL_1:
        LD A,(DE)                   ; 0EDC  1A
        INC HL                      ; 0EDD  23
        INC DE                      ; 0EDE  13
        CP 24h                      ; 0EDF  FE24
        JR NZ,NL_1                  ; 0EE1  20F9
        ADD HL,BC                   ; 0EE3  09
        RET                         ; 0EE4  C9

;---------------------------------------------------------------------------
; Név másolása a "$" jelig
;---------------------------------------------------------------------------
COPYNAME:
        LD A,(HL)                   ; 0EE5  7E
        LD (DE),A                   ; 0EE6  12
        INC HL                      ; 0EE7  23
        INC DE                      ; 0EE8  13
        CP 24h                      ; 0EE9  FE24
        JR NZ,COPYNAME              ; 0EEB  20F8
        RET                         ; 0EED  C9

;---------------------------------------------------------------------------
; AZ ADATLAP SZERKESZTÉSE
; A mezőtábla (FIELDS) kezelőit hívja sorban. ESC: elfogadás, CTRL-C: elvetés (ZF=1).
;---------------------------------------------------------------------------
EDITFORM:
        LD DE,SAVEABORT             ; 0EEE  11860C      megszakításkezelő
        LD C,82h                    ; 0EF1  0E82        BDOS 82h: ABORT szubrutin
        CALL BDOS                   ; 0EF3  CD0500
        CALL SHOWFORM               ; 0EF6  CD130A
        LD DE,FIELDS                ; 0EF9  110914
        EX DE,HL                    ; 0EFC  EB
EF_NEXT:
        LD E,(HL)                   ; 0EFD  5E          a kezelő címe
        INC HL                      ; 0EFE  23
        LD D,(HL)                   ; 0EFF  56
        INC HL                      ; 0F00  23
        EX DE,HL                    ; 0F01  EB
        PUSH HL                     ; 0F02  E5
        CALL GOTOXY                 ; 0F03  CD5A11
        POP HL                      ; 0F06  E1
        CALL JPHL                   ; 0F07  CD370F
        LD A,(LASTKEY)              ; 0F0A  3A7413      melyik gombbal lépett ki a mezőből?
        CP 1Bh                      ; 0F0D  FE1B        ESC
        JR Z,EF_DONE                ; 0F0F  2827
        CP 3                        ; 0F11  FE03        CTRL-C
        RET Z                       ; 0F13  C8
        LD BC,FIELDS                ; 0F14  010914      le, jobbra, RETURN: következő mező
        LD HL,2                     ; 0F17  210200
        CP 1Fh                      ; 0F1A  FE1F
        JR Z,EF_MOVE                ; 0F1C  280E
        CP 0Dh                      ; 0F1E  FE0D
        JR Z,EF_MOVE                ; 0F20  280A
        CP 1Ch                      ; 0F22  FE1C
        JR Z,EF_MOVE                ; 0F24  2806
        LD HL,0FFFAh                ; 0F26  21FAFF      fel, balra: előző mező
        LD BC,FLD_LAST              ; 0F29  013914
EF_MOVE:
        ADD HL,DE                   ; 0F2C  19          a tábla végén átfordul
        LD A,(HL)                   ; 0F2D  7E
        INC HL                      ; 0F2E  23
        OR (HL)                     ; 0F2F  B6
        DEC HL                      ; 0F30  2B
        JR NZ,EF_NEXT               ; 0F31  20CA
        LD H,B                      ; 0F33  60
        LD L,C                      ; 0F34  69
        JR EF_NEXT                  ; 0F35  18C6

;---------------------------------------------------------------------------
; Ugrás a mezőkezelőre
;---------------------------------------------------------------------------
JPHL:
        JP (HL)                     ; 0F37  E9

;---------------------------------------------------------------------------
; SZÁMÍTOTT MEZŐK VISSZAÍRÁSA a rekordba
;---------------------------------------------------------------------------
EF_DONE:
        CALL CPMSECS                ; 0F38  CD470C      SPT és PSH
        LD (IY+12h),B               ; 0F3B  FD7012
        LD (IY),L                   ; 0F3E  FD7500
        LD (IY+01h),H               ; 0F41  FD7401
        PUSH HL                     ; 0F44  E5
        LD L,(IX+03h)               ; 0F45  DD6E03
        LD H,0                      ; 0F48  2600
        CALL CHKBLK                 ; 0F4A  CD730C
        LD (IY+02h),B               ; 0F4D  FD7002      BSH
        LD L,(IX+04h)               ; 0F50  DD6E04      DSM = (összes sáv - fenntartott) x SPT / blokk - 1
        LD H,0                      ; 0F53  2600
        LD A,(IY+10h)               ; 0F55  FD7E10
        OR A                        ; 0F58  B7
        JR Z,EF_1                   ; 0F59  2801
        ADD HL,HL                   ; 0F5B  29
EF_1:
        LD E,(IY+0Dh)               ; 0F5C  FD5E0D
        LD D,(IY+0Eh)               ; 0F5F  FD560E
        OR A                        ; 0F62  B7
        SBC HL,DE                   ; 0F63  ED52
        POP DE                      ; 0F65  D1
        CALL MUL                    ; 0F66  CD4313
        LD B,(IY+02h)               ; 0F69  FD4602
EF_2:
        SRL H                       ; 0F6C  CB3C
        RR L                        ; 0F6E  CB1D
        DJNZ EF_2                   ; 0F70  10FA
        DEC HL                      ; 0F72  2B
        LD (IY+05h),L               ; 0F73  FD7505
        LD (IY+06h),H               ; 0F76  FD7406
        LD A,(IY+11h)               ; 0F79  FD7E11      ha ez lett az alapértelmezett, a többi rekordé törlődik
        OR A                        ; 0F7C  B7
        JR Z,EF_RET                 ; 0F7D  2819
        LD DE,FILEBUF               ; 0F7F  110E17
        LD A,(DE)                   ; 0F82  1A
        INC DE                      ; 0F83  13
        LD B,A                      ; 0F84  47
EF_3:
        PUSH DE                     ; 0F85  D5
EF_4:
        LD A,(DE)                   ; 0F86  1A
        CP 24h                      ; 0F87  FE24
        INC DE                      ; 0F89  13
        JR NZ,EF_4                  ; 0F8A  20FA
        LD HL,0011h                 ; 0F8C  211100
        ADD HL,DE                   ; 0F8F  19
        LD (HL),0                   ; 0F90  3600
        POP DE                      ; 0F92  D1
        CALL NEXTREC                ; 0F93  CD7302
        DJNZ EF_3                   ; 0F96  10ED
EF_RET:
        XOR A                       ; 0F98  AF
        INC A                       ; 0F99  3C
        RET                         ; 0F9A  C9

;---------------------------------------------------------------------------
; MEZŐ: a formátum neve (legfeljebb 20 karakter)
;---------------------------------------------------------------------------
F_NAME:
        CALL SHOWNAME               ; 0F9B  CDBF0F
        CALL GOTOXY                 ; 0F9E  CD5A11
        PUSH DE                     ; 0FA1  D5
        LD DE,INBUF                 ; 0FA2  11E314
        CALL INPUT                  ; 0FA5  CDA611
        CALL SKIPIN                 ; 0FA8  CD2813
        JR Z,FN_2                   ; 0FAB  280E
        LD DE,NAMEBUF               ; 0FAD  11FA15
FN_1:
        LD A,(HL)                   ; 0FB0  7E
        LD (DE),A                   ; 0FB1  12
        INC HL                      ; 0FB2  23
        INC DE                      ; 0FB3  13
        OR A                        ; 0FB4  B7
        JR NZ,FN_1                  ; 0FB5  20F9
        DEC DE                      ; 0FB7  1B
        LD A,24h                    ; 0FB8  3E24
        LD (DE),A                   ; 0FBA  12
FN_2:
        POP DE                      ; 0FBB  D1
        JP SHOWNAME                 ; 0FBC  C3BF0F
SHOWNAME:
        CALL GOTOXY                 ; 0FBF  CD5A11
        PUSH DE                     ; 0FC2  D5
        LD DE,NAMEBUF               ; 0FC3  11FA15
        CALL PRTDOL                 ; 0FC6  CDB102
        LD A,19h                    ; 0FC9  3E19
        CALL PUTC                   ; 0FCB  CDCE02
        POP DE                      ; 0FCE  D1
        RET                         ; 0FCF  C9

;---------------------------------------------------------------------------
; MEZŐ: sűrűség, S vagy D
;---------------------------------------------------------------------------
F_DENS:
        LD A,4                      ; 0FD0  3E04
        CALL FINDMSG                ; 0FD2  CD7608
        LD C,L                      ; 0FD5  4D
        LD B,H                      ; 0FD6  44
        LD A,3                      ; 0FD7  3E03
        CALL FINDMSG                ; 0FD9  CD7608
        LD A,(IY+0Fh)               ; 0FDC  FD7E0F
        CALL CHOICE                 ; 0FDF  CDF411
        RET C                       ; 0FE2  D8
        LD (IY+0Fh),A               ; 0FE3  FD770F
        RET                         ; 0FE6  C9

;---------------------------------------------------------------------------
; MEZŐ: oldalak száma, 1 vagy 2
;---------------------------------------------------------------------------
F_SIDES:
        LD BC,T_TWO                 ; 0FE7  01F80F
        LD HL,T_ONE                 ; 0FEA  21FA0F
        LD A,(IY+10h)               ; 0FED  FD7E10
        CALL CHOICE                 ; 0FF0  CDF411
        RET C                       ; 0FF3  D8
        LD (IY+10h),A               ; 0FF4  FD7710
        RET                         ; 0FF7  C9
T_TWO:
        DB "2"                      ; 0FF8
        DB 00h                      ; 0FF9
T_ONE:
        DB "1"                      ; 0FFA
        DB 00h                      ; 0FFB

;---------------------------------------------------------------------------
; MEZŐ: sávok száma oldalanként
;---------------------------------------------------------------------------
F_TRACKS:
        LD L,(IX+04h)               ; 0FFC  DD6E04
        LD H,0                      ; 0FFF  2600
        CALL INNUM                  ; 1001  CD5712
        LD A,H                      ; 1004  7C
        OR A                        ; 1005  B7
        JR NZ,FT_BAD                ; 1006  2004
        LD (IX+04h),L               ; 1008  DD7504
        RET                         ; 100B  C9
FT_BAD:
        LD A,7                      ; 100C  3E07
        CALL PUTC                   ; 100E  CDCE02
        JR F_TRACKS                 ; 1011  18E9

;---------------------------------------------------------------------------
; MEZŐ: szektorok száma sávonként; változáskor a fordítótábla újratöltődik
;---------------------------------------------------------------------------
F_SPT:
        LD L,(IX)                   ; 1013  DD6E00
        LD H,0                      ; 1016  2600
        PUSH HL                     ; 1018  E5
        CALL INNUM                  ; 1019  CD5712
        POP BC                      ; 101C  C1
        LD A,H                      ; 101D  7C
        OR A                        ; 101E  B7
        JR NZ,FP_BAD                ; 101F  200A
        LD (IX),L                   ; 1021  DD7500
        OR A                        ; 1024  B7
        SBC HL,BC                   ; 1025  ED42
        RET Z                       ; 1027  C8
        JP RESETTAB                 ; 1028  C3E80B
FP_BAD:
        CALL BEEP                   ; 102B  CD5511
        JR F_SPT                    ; 102E  18E3

;---------------------------------------------------------------------------
; MEZŐ: szektorméret
;---------------------------------------------------------------------------
F_SSIZE:
        LD L,(IX+01h)               ; 1030  DD6E01
        LD H,(IX+02h)               ; 1033  DD6602
        PUSH HL                     ; 1036  E5
        CALL INNUM                  ; 1037  CD5712
        CALL CHKSEC                 ; 103A  CD320C
        POP BC                      ; 103D  C1
        JR NZ,FZ_BAD                ; 103E  200D
        LD (IX+01h),L               ; 1040  DD7501
        LD (IX+02h),H               ; 1043  DD7402
        OR A                        ; 1046  B7
        SBC HL,BC                   ; 1047  ED42
        RET Z                       ; 1049  C8
        JP RESETTAB                 ; 104A  C3E80B
FZ_BAD:
        CALL BEEP                   ; 104D  CD5511
        JR F_SSIZE                  ; 1050  18DE

;---------------------------------------------------------------------------
; MEZŐ: blokkméret K-ban
;---------------------------------------------------------------------------
F_BLOCK:
        LD L,(IX+03h)               ; 1052  DD6E03
        LD H,0                      ; 1055  2600
        CALL INNUM                  ; 1057  CD5712
        PUSH HL                     ; 105A  E5
        CALL CHKBLK                 ; 105B  CD730C
        POP HL                      ; 105E  E1
        JR NZ,FB_BAD                ; 105F  2007
        LD (IX+03h),L               ; 1061  DD7503
        LD (IY+02h),B               ; 1064  FD7002
        RET                         ; 1067  C9
FB_BAD:
        CALL BEEP                   ; 1068  CD5511
        JR F_BLOCK                  ; 106B  18E5

;---------------------------------------------------------------------------
; MEZŐ: fenntartott sávok
;---------------------------------------------------------------------------
F_RES:
        LD L,(IY+0Dh)               ; 106D  FD6E0D
        LD H,(IY+0Eh)               ; 1070  FD660E
        CALL INNUM                  ; 1073  CD5712
        LD (IY+0Dh),L               ; 1076  FD750D
        LD (IY+0Eh),H               ; 1079  FD740E
        RET                         ; 107C  C9

;---------------------------------------------------------------------------
; MEZŐ: könyvtári bejegyzések száma
;---------------------------------------------------------------------------
F_DIR:
        LD L,(IY+07h)               ; 107D  FD6E07
        LD H,(IY+08h)               ; 1080  FD6608
        INC HL                      ; 1083  23
        CALL INNUM                  ; 1084  CD5712
        DEC HL                      ; 1087  2B
        LD (IY+07h),L               ; 1088  FD7507
        LD (IY+08h),H               ; 108B  FD7408
        RET                         ; 108E  C9

;---------------------------------------------------------------------------
; MEZŐ: az első fizikai szektor száma
;---------------------------------------------------------------------------
F_FIRST:
        LD L,(IY+13h)               ; 108F  FD6E13
        LD H,0                      ; 1092  2600
        CALL INNUM                  ; 1094  CD5712
        LD A,H                      ; 1097  7C
        OR A                        ; 1098  B7
        JR NZ,FF_BAD                ; 1099  2004
        LD (IY+13h),L               ; 109B  FD7513
        RET                         ; 109E  C9
FF_BAD:
        CALL BEEP                   ; 109F  CD5511
        JR F_FIRST                  ; 10A2  18EB

;---------------------------------------------------------------------------
; MEZŐ: alapértelmezett formátum, Y vagy N
;---------------------------------------------------------------------------
F_DEFAULT:
        LD A,1                      ; 10A4  3E01
        CALL FINDMSG                ; 10A6  CD7608
        LD C,L                      ; 10A9  4D
        LD B,H                      ; 10AA  44
        LD A,2                      ; 10AB  3E02
        CALL FINDMSG                ; 10AD  CD7608
        LD A,(IY+11h)               ; 10B0  FD7E11
        CALL CHOICE                 ; 10B3  CDF411
        RET C                       ; 10B6  D8
        LD (IY+11h),A               ; 10B7  FD7711
        RET                         ; 10BA  C9

;---------------------------------------------------------------------------
; MEZŐ: van-e fordítótábla, Y vagy N
;---------------------------------------------------------------------------
F_TRANS:
        CALL CPMSECS                ; 10BB  CD470C
        RET NC                      ; 10BE  D0
        LD A,1                      ; 10BF  3E01
        CALL FINDMSG                ; 10C1  CD7608
        LD C,L                      ; 10C4  4D
        LD B,H                      ; 10C5  44
        LD A,2                      ; 10C6  3E02
        CALL FINDMSG                ; 10C8  CD7608
        LD A,(IX+05h)               ; 10CB  DD7E05
        CALL CHOICE                 ; 10CE  CDF411
        RET C                       ; 10D1  D8
        LD (IX+05h),A               ; 10D2  DD7705
        JP SHOWTRAN                 ; 10D5  C3180B

;---------------------------------------------------------------------------
; MEZŐ: a fordítótábla elemei; a kurzorgombokkal lehet mozogni benne
;---------------------------------------------------------------------------
F_TABLE:
        CALL CPMSECS                ; 10D8  CD470C
        RET NC                      ; 10DB  D0
        CALL TABPTR                 ; 10DC  CDD50B
        RET Z                       ; 10DF  C8
        PUSH DE                     ; 10E0  D5
        LD A,(LASTKEY)              ; 10E1  3A7413
        CP 1Eh                      ; 10E4  FE1E        felfelé vagy balra érkezve az utolsó elemről indul
        JR Z,TB_LAST                ; 10E6  283D
        CP 1Dh                      ; 10E8  FE1D
        JR Z,TB_LAST                ; 10EA  2839
        LD BC,0                     ; 10EC  010000
TB_1:
        PUSH HL                     ; 10EF  E5
TB_2:
        LD HL,POSTAB                ; 10F0  214114
        ADD HL,BC                   ; 10F3  09
        ADD HL,BC                   ; 10F4  09
        EX DE,HL                    ; 10F5  EB
        POP HL                      ; 10F6  E1
        PUSH HL                     ; 10F7  E5
        ADD HL,BC                   ; 10F8  09
        LD A,(HL)                   ; 10F9  7E
        CALL INTAB                  ; 10FA  CDC412
        LD D,A                      ; 10FD  57
        LD A,(NSECS)                ; 10FE  3A7913
        CP D                        ; 1101  BA          nem lehet nagyobb, mint a szektorok száma
        JR C,TB_BAD                 ; 1102  384C
        LD (HL),D                   ; 1104  72
        LD A,(LASTKEY)              ; 1105  3A7413
        LD H,B                      ; 1108  60
        LD L,C                      ; 1109  69
        CP 1Eh                      ; 110A  FE1E
        JR Z,TB_UP                  ; 110C  2820
        CP 1Fh                      ; 110E  FE1F
        JR Z,TB_DOWN                ; 1110  2827
        CP 1Ch                      ; 1112  FE1C        jobbra
        JR Z,TB_RIGHT               ; 1114  2830
        CP 0Dh                      ; 1116  FE0D
        JR Z,TB_RIGHT               ; 1118  282C
        CP 1Dh                      ; 111A  FE1D        balra
        JR Z,TB_LEFT                ; 111C  282B
        POP HL                      ; 111E  E1
        POP DE                      ; 111F  D1
        RET                         ; 1120  C9
TB_3:
        LD B,H                      ; 1121  44
        LD C,L                      ; 1122  4D
        JR TB_2                     ; 1123  18CB
TB_LAST:
        LD BC,(NSECS)               ; 1125  ED4B7913
        LD B,0                      ; 1129  0600
        DEC BC                      ; 112B  0B
        JR TB_1                     ; 112C  18C1
TB_UP:
        LD DE,0010h                 ; 112E  111000      egy sor = 16 elem
        OR A                        ; 1131  B7
        SBC HL,DE                   ; 1132  ED52
        JR NC,TB_3                  ; 1134  30EB
TB_EXIT:
        POP HL                      ; 1136  E1
        POP DE                      ; 1137  D1
        RET                         ; 1138  C9
TB_DOWN:
        LD DE,0010h                 ; 1139  111000
        ADD HL,DE                   ; 113C  19
TB_CHK:
        LD A,(NSECS)                ; 113D  3A7913
        DEC A                       ; 1140  3D
        CP L                        ; 1141  BD
        JR NC,TB_3                  ; 1142  30DD
        JR TB_EXIT                  ; 1144  18F0
TB_RIGHT:
        INC HL                      ; 1146  23
        JR TB_CHK                   ; 1147  18F4
TB_LEFT:
        DEC HL                      ; 1149  2B
        BIT 7,H                     ; 114A  CB7C
        JR Z,TB_3                   ; 114C  28D3
        JR TB_EXIT                  ; 114E  18E6
TB_BAD:
        CALL BEEP                   ; 1150  CD5511
        JR TB_2                     ; 1153  189B

;---------------------------------------------------------------------------
; Hangjelzés
;---------------------------------------------------------------------------
BEEP:
        LD A,7                      ; 1155  3E07
        JP PUTC                     ; 1157  C3CE02

;---------------------------------------------------------------------------
; KURZORMOZGATÁS: DE = (sor, oszlop) bájtpár címe
;---------------------------------------------------------------------------
GOTOXY:
        PUSH AF                     ; 115A  F5
        PUSH DE                     ; 115B  D5
        LD A,(DE)                   ; 115C  1A
        ADD A,20h                   ; 115D  C620
        LD (V13FD),A                ; 115F  32FD13
        INC DE                      ; 1162  13
        LD A,(DE)                   ; 1163  1A
        ADD A,20h                   ; 1164  C620
        LD (V13FE),A                ; 1166  32FE13
        LD DE,CURSEQ                ; 1169  11FB13
        CALL PRTZ                   ; 116C  CD9202
        POP DE                      ; 116F  D1
        POP AF                      ; 1170  F1
        RET                         ; 1171  C9

;---------------------------------------------------------------------------
; GOMBOLVASÁS látható kurzorral. A 08h törlést 7Fh-ra váltja
;---------------------------------------------------------------------------
GETKEY:
        PUSH HL                     ; 1172  E5
        PUSH DE                     ; 1173  D5
        PUSH BC                     ; 1174  C5
        CALL CURON                  ; 1175  CDF202
GK_1:
        LD C,0Bh                    ; 1178  0E0B        BDOS 0Bh: konzolállapot
        CALL BDOS                   ; 117A  CD0500
        PUSH AF                     ; 117D  F5
        LD C,8                      ; 117E  0E08        BDOS 08h: gomb visszhang nélkül
        CALL BDOS                   ; 1180  CD0500
        LD C,A                      ; 1183  4F
        POP AF                      ; 1184  F1
        JR NZ,GK_1                  ; 1185  20F1
        LD A,C                      ; 1187  79
        POP BC                      ; 1188  C1
        POP DE                      ; 1189  D1
        POP HL                      ; 118A  E1
        CP 8                        ; 118B  FE08
        RET NZ                      ; 118D  C0
        LD A,7Fh                    ; 118E  3E7F
        RET                         ; 1190  C9

;---------------------------------------------------------------------------
; Gomb olvasása. ZF=1: RETURN, fel (1Eh), le (1Fh), jobbra (1Ch), balra (1Dh) vagy ESC
;---------------------------------------------------------------------------
GETCTL:
        CALL GETKEY                 ; 1191  CD7211
        CP 0Dh                      ; 1194  FE0D
        RET Z                       ; 1196  C8
        CP 1Eh                      ; 1197  FE1E
        RET Z                       ; 1199  C8
        CP 1Fh                      ; 119A  FE1F
        RET Z                       ; 119C  C8
        CP 1Ch                      ; 119D  FE1C
        RET Z                       ; 119F  C8
        CP 1Dh                      ; 11A0  FE1D
        RET Z                       ; 11A2  C8
        CP 1Bh                      ; 11A3  FE1B
        RET                         ; 11A5  C9

;---------------------------------------------------------------------------
; SZÖVEGBEVITEL: DE = puffer (hely, hossz, szöveg)
;---------------------------------------------------------------------------
INPUT:
        LD A,(DE)                   ; 11A6  1A
        PUSH DE                     ; 11A7  D5
        LD B,A                      ; 11A8  47
        INC DE                      ; 11A9  13
        INC DE                      ; 11AA  13
        CALL INPUT1                 ; 11AB  CDB011
        POP DE                      ; 11AE  D1
        RET                         ; 11AF  C9
INPUT1:
        LD C,0                      ; 11B0  0E00
        PUSH DE                     ; 11B2  D5
IN_1:
        CALL GETCTL                 ; 11B3  CD9111
        JR Z,IN_END                 ; 11B6  2823
        CP 7Fh                      ; 11B8  FE7F
        JR Z,IN_DEL                 ; 11BA  2827
        CP 20h                      ; 11BC  FE20
        JR C,IN_1                   ; 11BE  38F3
        LD (DE),A                   ; 11C0  12
        INC DE                      ; 11C1  13
        CALL PUTC                   ; 11C2  CDCE02
        LD A,19h                    ; 11C5  3E19
        CALL PUTC                   ; 11C7  CDCE02
        INC C                       ; 11CA  0C
        DJNZ IN_1                   ; 11CB  10E6
IN_FULL:
        CALL GETCTL                 ; 11CD  CD9111
        JR Z,IN_END                 ; 11D0  2809
        CP 7Fh                      ; 11D2  FE7F
        JR Z,IN_DEL                 ; 11D4  280D
        CALL BEEP                   ; 11D6  CD5511
        JR IN_FULL                  ; 11D9  18F2
IN_END:
        LD (LASTKEY),A              ; 11DB  327413
        POP DE                      ; 11DE  D1
        DEC DE                      ; 11DF  1B
        LD A,C                      ; 11E0  79
        LD (DE),A                   ; 11E1  12
        RET                         ; 11E2  C9
IN_DEL:
        DEC C                       ; 11E3  0D
        JP M,IN_BEEP                ; 11E4  FAEE11
        INC B                       ; 11E7  04
        CALL PUTC                   ; 11E8  CDCE02
        DEC DE                      ; 11EB  1B
        JR IN_1                     ; 11EC  18C5
IN_BEEP:
        CALL BEEP                   ; 11EE  CD5511
        INC C                       ; 11F1  0C
        JR IN_1                     ; 11F2  18BF

;---------------------------------------------------------------------------
; KÉTÁLLAPOTÚ MEZŐ: BC és HL = az elfogadott betűk két csoportja. CF=1: nem változott
;---------------------------------------------------------------------------
CHOICE:
        OR A                        ; 11F4  B7
        LD A,(HL)                   ; 11F5  7E
        JR Z,CO_1                   ; 11F6  2801
        LD A,(BC)                   ; 11F8  0A
CO_1:
        CALL GOTOXY                 ; 11F9  CD5A11
CO_2:
        CALL GETCTL                 ; 11FC  CD9111
        JR Z,CO_6                   ; 11FF  282A
CO_3:
        CALL INGROUPS               ; 1201  CD3012
        JR Z,CO_4                   ; 1204  2805
        CALL BEEP                   ; 1206  CD5511
        JR CO_2                     ; 1209  18F1
CO_4:
        CALL PUTC                   ; 120B  CDCE02
        PUSH BC                     ; 120E  C5
        LD B,A                      ; 120F  47
        LD A,8                      ; 1210  3E08
        CALL PUTC                   ; 1212  CDCE02
        CALL GETCTL                 ; 1215  CD9111
        JR Z,CO_5                   ; 1218  2806
        POP BC                      ; 121A  C1
        CALL GOTOXY                 ; 121B  CD5A11
        JR CO_3                     ; 121E  18E1
CO_5:
        LD (LASTKEY),A              ; 1220  327413
        LD A,B                      ; 1223  78
        POP BC                      ; 1224  C1
        SUB (HL)                    ; 1225  96
        RET Z                       ; 1226  C8
        LD A,1                      ; 1227  3E01
        OR A                        ; 1229  B7
        RET                         ; 122A  C9
CO_6:
        SCF                         ; 122B  37
        LD (LASTKEY),A              ; 122C  327413
        RET                         ; 122F  C9

;---------------------------------------------------------------------------
; Az A karakter helye a két csoportban; az első betűt adja vissza
;---------------------------------------------------------------------------
INGROUPS:
        PUSH DE                     ; 1230  D5
        PUSH HL                     ; 1231  E5
        PUSH BC                     ; 1232  C5
        LD E,(HL)                   ; 1233  5E
        LD D,A                      ; 1234  57
IG_1:
        LD A,(HL)                   ; 1235  7E
        OR A                        ; 1236  B7
        JR Z,IG_3                   ; 1237  2809
        CP D                        ; 1239  BA
        INC HL                      ; 123A  23
        JR NZ,IG_1                  ; 123B  20F8
IG_2:
        LD A,E                      ; 123D  7B
        POP BC                      ; 123E  C1
        POP HL                      ; 123F  E1
        POP DE                      ; 1240  D1
        RET                         ; 1241  C9
IG_3:
        POP HL                      ; 1242  E1
        PUSH HL                     ; 1243  E5
        LD E,(HL)                   ; 1244  5E
IG_4:
        LD A,(HL)                   ; 1245  7E
        OR A                        ; 1246  B7
        JR Z,IG_NO                  ; 1247  2806
        CP D                        ; 1249  BA
        INC HL                      ; 124A  23
        JR NZ,IG_4                  ; 124B  20F8
        JR IG_2                     ; 124D  18EE
IG_NO:
        LD A,1                      ; 124F  3E01
        OR A                        ; 1251  B7
        LD A,D                      ; 1252  7A
        POP BC                      ; 1253  C1
        POP HL                      ; 1254  E1
        POP DE                      ; 1255  D1
        RET                         ; 1256  C9

;---------------------------------------------------------------------------
; SZÁMBEVITEL. HL = régi érték, ki: HL = új. A "K" végződés x1024-et jelent
;---------------------------------------------------------------------------
INNUM:
        PUSH DE                     ; 1257  D5
        LD (TMP),HL                 ; 1258  227213
        CALL GOTOXY                 ; 125B  CD5A11
        EX DE,HL                    ; 125E  EB
        CALL PRTDEC                 ; 125F  CDE40C
        LD A,19h                    ; 1262  3E19
        CALL PUTC                   ; 1264  CDCE02
        POP DE                      ; 1267  D1
        PUSH DE                     ; 1268  D5
        CALL GOTOXY                 ; 1269  CD5A11
        LD DE,INTEXT                ; 126C  11E514
        LD B,6                      ; 126F  0606
        CALL INPUT1                 ; 1271  CDB011
        LD DE,INLEN                 ; 1274  11E414
        LD A,(DE)                   ; 1277  1A
        OR A                        ; 1278  B7
        JR Z,NU_OLD                 ; 1279  283B
        INC DE                      ; 127B  13
        LD B,A                      ; 127C  47
        LD HL,0                     ; 127D  210000
NU_1:
        PUSH DE                     ; 1280  D5
        LD DE,0Ah                   ; 1281  110A00
        CALL MUL                    ; 1284  CD4313
        POP DE                      ; 1287  D1
        LD A,(DE)                   ; 1288  1A
        CALL UPCASE                 ; 1289  CD6813
        CP 4Bh                      ; 128C  FE4B
        JR Z,NU_K                   ; 128E  2813
        SUB 30h                     ; 1290  D630
        JR C,NU_BAD                 ; 1292  3827
        CP 0Ah                      ; 1294  FE0A
        JR NC,NU_BAD                ; 1296  3023
        PUSH DE                     ; 1298  D5
        LD E,A                      ; 1299  5F
        LD D,0                      ; 129A  1600
        ADD HL,DE                   ; 129C  19
        POP DE                      ; 129D  D1
        INC DE                      ; 129E  13
        DJNZ NU_1                   ; 129F  10DF
        POP DE                      ; 12A1  D1
        RET                         ; 12A2  C9
NU_K:
        LD A,B                      ; 12A3  78
        CP 1                        ; 12A4  FE01
        JR NZ,NU_BAD                ; 12A6  2013
        LD DE,0Ah                   ; 12A8  110A00
        CALL DIV                    ; 12AB  CD5313
        LD DE,0400h                 ; 12AE  110004
        CALL MUL                    ; 12B1  CD4313
        POP DE                      ; 12B4  D1
        RET                         ; 12B5  C9
NU_OLD:
        LD HL,(TMP)                 ; 12B6  2A7213      üres válasz: a régi érték marad
        POP DE                      ; 12B9  D1
        RET                         ; 12BA  C9
NU_BAD:
        CALL BEEP                   ; 12BB  CD5511
        LD HL,(TMP)                 ; 12BE  2A7213
        POP DE                      ; 12C1  D1
        JR INNUM                    ; 12C2  1893

;---------------------------------------------------------------------------
; A FORDÍTÓTÁBLA EGY ELEMÉNEK BEVITELE (három karakteren)
;---------------------------------------------------------------------------
INTAB:
        PUSH HL                     ; 12C4  E5
        PUSH BC                     ; 12C5  C5
        PUSH DE                     ; 12C6  D5
        PUSH AF                     ; 12C7  F5
        CALL GOTOXY                 ; 12C8  CD5A11
        POP AF                      ; 12CB  F1
        LD (TMP),A                  ; 12CC  327213
        LD HL,0                     ; 12CF  210000
IT_1:
        CALL PRTDEC3                ; 12D2  CD1B0D
        LD A,8                      ; 12D5  3E08
        CALL PUTC                   ; 12D7  CDCE02
IT_2:
        CALL GETCTL                 ; 12DA  CD9111
        JR Z,IT_END                 ; 12DD  2824
        CP 7Fh                      ; 12DF  FE7F
        JR Z,IT_DEL                 ; 12E1  2832
        SUB 30h                     ; 12E3  D630
        JR C,IT_BAD                 ; 12E5  3836
        CP 0Ah                      ; 12E7  FE0A
        JR NC,IT_BAD                ; 12E9  3032
        LD C,A                      ; 12EB  4F
        LD DE,0Ah                   ; 12EC  110A00
        PUSH HL                     ; 12EF  E5
        CALL MUL                    ; 12F0  CD4313
        LD B,0                      ; 12F3  0600
        ADD HL,BC                   ; 12F5  09
        LD A,H                      ; 12F6  7C
        OR A                        ; 12F7  B7
        JR NZ,IT_BAD2               ; 12F8  2028
        POP DE                      ; 12FA  D1
IT_3:
        POP DE                      ; 12FB  D1
        PUSH DE                     ; 12FC  D5
        CALL GOTOXY                 ; 12FD  CD5A11
        LD A,L                      ; 1300  7D
        JR IT_1                     ; 1301  18CF
IT_END:
        LD (LASTKEY),A              ; 1303  327413
        LD A,L                      ; 1306  7D
        POP DE                      ; 1307  D1
        POP BC                      ; 1308  C1
        POP HL                      ; 1309  E1
        OR A                        ; 130A  B7
        RET NZ                      ; 130B  C0
        CALL GOTOXY                 ; 130C  CD5A11
        LD A,(TMP)                  ; 130F  3A7213
        JP PRTDEC3                  ; 1312  C31B0D
IT_DEL:
        LD DE,0Ah                   ; 1315  110A00
        CALL DIV                    ; 1318  CD5313
        JR IT_3                     ; 131B  18DE
IT_BAD:
        CALL BEEP                   ; 131D  CD5511
        JR IT_2                     ; 1320  18B8
IT_BAD2:
        CALL BEEP                   ; 1322  CD5511
        POP HL                      ; 1325  E1
        JR IT_2                     ; 1326  18B2

;---------------------------------------------------------------------------
; A beírt szöveg lezárása és a kezdő szóközök átlépése. ZF=1: üres
;---------------------------------------------------------------------------
SKIPIN:
        EX DE,HL                    ; 1328  EB
        INC HL                      ; 1329  23
        LD A,(HL)                   ; 132A  7E
        OR A                        ; 132B  B7
        RET Z                       ; 132C  C8
        LD C,A                      ; 132D  4F
        LD B,0                      ; 132E  0600
        INC BC                      ; 1330  03
        PUSH HL                     ; 1331  E5
        ADD HL,BC                   ; 1332  09
        LD (HL),B                   ; 1333  70
        POP HL                      ; 1334  E1
SK_1:
        INC HL                      ; 1335  23
        LD A,(HL)                   ; 1336  7E
        OR A                        ; 1337  B7
        RET Z                       ; 1338  C8
        CP 20h                      ; 1339  FE20
        JR Z,SK_1                   ; 133B  28F8
        CP 9                        ; 133D  FE09
        JR Z,SK_1                   ; 133F  28F4
        OR A                        ; 1341  B7
        RET                         ; 1342  C9

;---------------------------------------------------------------------------
; HL = HL x DE
;---------------------------------------------------------------------------
MUL:
        PUSH BC                     ; 1343  C5
        LD B,H                      ; 1344  44
        LD C,L                      ; 1345  4D
        LD HL,0                     ; 1346  210000
MU_1:
        LD A,D                      ; 1349  7A
        OR E                        ; 134A  B3
        JR Z,MU_2                   ; 134B  2804
        ADD HL,BC                   ; 134D  09
        DEC DE                      ; 134E  1B
        JR MU_1                     ; 134F  18F8
MU_2:
        POP BC                      ; 1351  C1
        RET                         ; 1352  C9

;---------------------------------------------------------------------------
; HL = HL / DE, ZF=1: maradék nélkül
;---------------------------------------------------------------------------
DIV:
        PUSH BC                     ; 1353  C5
        LD A,D                      ; 1354  7A
        OR E                        ; 1355  B3
        JR Z,DI_2                   ; 1356  280E
        LD BC,0FFFFh                ; 1358  01FFFF
DI_1:
        INC BC                      ; 135B  03
        OR A                        ; 135C  B7
        SBC HL,DE                   ; 135D  ED52
        JR NC,DI_1                  ; 135F  30FA
        ADD HL,DE                   ; 1361  19
        LD A,H                      ; 1362  7C
        OR L                        ; 1363  B5
        LD H,B                      ; 1364  60
        LD L,C                      ; 1365  69
DI_2:
        POP BC                      ; 1366  C1
        RET                         ; 1367  C9

;---------------------------------------------------------------------------
; Nagybetűsítés
;---------------------------------------------------------------------------
UPCASE:
        CP 61h                      ; 1368  FE61
        RET C                       ; 136A  D8
        CP 7Bh                      ; 136B  FE7B
        RET NC                      ; 136D  D0
        SUB 20h                     ; 136E  D620
        RET                         ; 1370  C9

; MUNKATERÜLET
CREATED:
        DB 00h                      ; 1371              FFh = a célfájl írás alatt
TMP:
        DB 00h                      ; 1372
        DB 00h                      ; 1373
LASTKEY:
        DB 0E5h                     ; 1374
DMAADR:
        DB "N="                     ; 1375
FILEEND:
        DB 09h,09h                  ; 1377              a táblát lezáró FFh címe
NSECS:
        DB 00h                      ; 1379
        DB 00h                      ; 137A

; A FORMDATA.DAT FCB-je az olvasáshoz
FCB:
        DB 00h,"FORMDATADAT"        ; 137B
        DB 00h                      ; 1387
        DB 00h                      ; 1388
V1389:
        DS 19,0                     ; 1389
V139C:
        DB 00h                      ; 139C
        DB 00h                      ; 139D
V139E:
        DB 00h                      ; 139E

; Átnevezés: FORMDATA.DAT -> FORMDATA.BAK
RENFCB:
        DB 00h,"FORMDATADAT"        ; 139F
        DS 5,0                      ; 13AB
        DB "FORMDATABAK"            ; 13B0

; Az új FORMDATA.DAT FCB-je
NEWFCB:
        DB 00h,"FORMDATADAT"        ; 13BB
        DB 00h                      ; 13C7
        DB 00h                      ; 13C8
V13C9:
        DS 19,0                     ; 13C9
V13DC:
        DB 00h                      ; 13DC
        DB 00h                      ; 13DD
V13DE:
        DB 00h,"               "    ; 13DE
        DB "     "                  ; 13EE
NUMBUF:
        DS 8,0                      ; 13F3
CURSEQ:
        DB 1Bh,"Y"                  ; 13FB              ESC "Y" sor oszlop
V13FD:
        DB 00h                      ; 13FD
V13FE:
        DB 00h                      ; 13FE
        DB 00h                      ; 13FF
HOMELAST:
        DB 1Bh,"Y7 "                ; 1400
        DB 00h                      ; 1404
        DB 00h                      ; 1405
        DB 00h                      ; 1406
FIELDTOP:
        DB 00h                      ; 1407              a tábla elejét lezáró 0
        DB 00h                      ; 1408

; MEZŐTÁBLA: kezelő címe, sor, oszlop (az oszlopot a kirajzolás tölti ki)
FIELDS:
        DW F_NAME                   ; 1409
        DB 00h,00h                  ; 140B
        DW F_DEFAULT                ; 140D
        DB 01h,00h                  ; 140F
        DW F_DENS                   ; 1411
        DB 04h,00h                  ; 1413
        DW F_SIDES                  ; 1415
        DB 05h,00h                  ; 1417
        DW F_TRACKS                 ; 1419
        DB 06h,00h                  ; 141B
        DW F_SPT                    ; 141D
        DB 07h,00h                  ; 141F
        DW F_SSIZE                  ; 1421
        DB 08h,00h                  ; 1423
        DW F_BLOCK                  ; 1425
        DB 0Bh,00h                  ; 1427
        DW F_RES                    ; 1429
        DB 0Ch,00h                  ; 142B
        DW F_DIR                    ; 142D
        DB 0Dh,00h                  ; 142F
        DW F_FIRST                  ; 1431
        DB 0Eh,00h                  ; 1433
        DW F_TRANS                  ; 1435
        DB 10h                      ; 1437
        DB 00h                      ; 1438
FLD_LAST:
        DW F_TABLE                  ; 1439
        DS 4,0                      ; 143B
TABPOS:
        DB 12h                      ; 143F              a fordítótábla kezdőhelye a képernyőn
V1440:
        DB 00h                      ; 1440
POSTAB:
        DB "005",00h,"5'          " ; 1441              a táblaelemek képernyőhelyei. A fájlban itt szemét áll
        DB "               E"       ; 1451
        DB "DFORM",09h,"Copyright " ; 1461
        DB "(1987) IS System"       ; 1471
        DB "s Ltd",09h,09h,09h      ; 1481
        DS 56,0                     ; 1489

;---------------------------------------------------------------------------
; A MUTATOTT FIZIKAI PARAMÉTEREK (IX)
; +0 szektor/sáv, +1 szektorméret (2 bájt), +3 blokkméret K-ban, +4 sáv/oldal, +5 van-e fordítótábla
;---------------------------------------------------------------------------
HW:
        DS 6,0                      ; 14C1

; AZ ÚJ FORMÁTUM ALAPÉRTÉKEI (20 bájt)
DEFREC:
        DB " ",00h,03h,00h,00h,9Bh,00h,"?"; 14C7
        DS 5,0                      ; 14CF
        DB 01h,00h,0FFh,00h,00h,02h,01h; 14D4
DEFHW:
        DB 08h,00h,02h,01h,"("      ; 14DB              8 szektor, 512 bájt, 1 K blokk, 40 sáv, nincs fordítótábla
        DB 00h                      ; 14E0
        DB 00h                      ; 14E1
        DB 00h                      ; 14E2
INBUF:
        DB 14h                      ; 14E3              beviteli puffer: hely, hossz, szöveg
INLEN:
        DB 00h                      ; 14E4
INTEXT:
        DS 8,0                      ; 14E5
        DB 80h,89h,"Y",01h,03h,00h,0FFh,02h,0Ah,00h,0FBh,0D7h,00h,00h,"A",01h; 14ED
        DB "_SELE",00h,00h,00h,80h,"F",00h,80h,03h,00h,09h,80h; 14FD
        DB "@",00h,08h              ; 150D
        DS 53,0                     ; 1510
        DB 03h,80h                  ; 1545
        DS 62,0                     ; 1547
        DB 06h," ",08h,0ABh,"!",00h,00h,"EDFORM"; 1585
        DS 13,0                     ; 1592
        DB 86h,"?"                  ; 159F
        DS 72,0                     ; 15A1
        DB "yW"                     ; 15E9
        DS 4,0                      ; 15EB
        DB "5OAOMOYOeOb"            ; 15EF

; A szerkesztett formátum neve "$" jellel lezárva. Innen lefelé nő a verem
NAMEBUF:
        DB "P",0E4h,"VqO",0B0h,"O"  ; 15FA
        DS 4,0                      ; 1601
        DB "}O",89h,"O",16h,"P",0D0h,"V",0A2h; 1605

;---------------------------------------------------------------------------
; A SZERKESZTETT REKORD (IY): 20 bájt paraméter, majd a fordítótábla
; Az itt álló és az előző területek nem nulla bájtjai a fordításból maradt szemét.
;---------------------------------------------------------------------------
REC:
        DS 256,0                    ; 160E

; A FORMDATA.DAT TARTALMA: rekordok száma, rekordok, FFh
FILEBUF:
        DS 114,0                    ; 170E

        END
