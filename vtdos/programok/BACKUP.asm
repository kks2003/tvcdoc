;===========================================================================
; BACKUP.COM 1.2 - fájlok és könyvtárak mentése a VT-DOS-hoz (Copyright 1987 IS Systems Ltd.)
; Kommentelt disassembly. Eredeti: UTILS\BACKUP.COM, 14336 bájt, MD5 23664d743e3ebcde3fbeff2b451cf138
;
; Formátum: BACKUP [forrás [cél]] [/D] [/F] [/M] [/T] [/V] [/X]
; Fordítás: sjasmplus --raw=BACKUP.NEW BACKUP.asm  (az eredetivel bájtra azonos fájlt ad)
;
; A programot C nyelven írták, 8080-as kódot adó fordítóval; néhány segédrutin kézzel írt Z80 kód.
; Hívási mód: a paraméterek a veremben vannak (az első legfelül), az eredmény HL-ben, a hívó takarít.
; A LD HL,n / ADD HL,SP / CALL LDW sorozat a verem egy paraméterét vagy helyi változóját veszi elő.
;===========================================================================

BDOS         EQU 0005h              ; VT-BDOS belépési pont, C = funkció
MEMTOP       EQU 0006h              ; a szabad memória teteje
FISH         EQU 0008h              ; VT-DOS fájlkezelő, A = funkció
DISKIO       EQU 0010h              ; alacsony szintű lemezkezelő, A = parancs

        ORG 0100h

        JP START                    ; 0100  C34930

; Azonosító szöveg a TYPE parancsnak (1Ah = szövegvég)
IDENT:
        DB 1Bh,"l",0Dh,"VT-DOS BACKUP"; 0103
        DB " 1.2",0Dh,0Ah,"Copyright "; 0113
        DB "(1987) IS System"       ; 0123
        DB "s Ltd.",0Dh,0Ah,1Ah     ; 0133

; A FISH-HÍVÁSOKBÓL VISSZAKAPOTT REGISZTEREK
R_BC:
        DB 00h                      ; 013C
        DB 00h                      ; 013D
R_DE:
        DB 00h                      ; 013E
        DB 00h                      ; 013F
R_HL:
        DB 00h                      ; 0140
        DB 00h                      ; 0141
R_IX:
        DB 00h                      ; 0142
        DB 00h                      ; 0143

; VÁLTOZÓK
SRCDRV:
        DB 00h                      ; 0144              forrásmeghajtó
        DB 00h                      ; 0145
DSTDRV:
        DB 00h                      ; 0146              célmeghajtó
        DB 00h                      ; 0147
SRCUNIT:
        DB 00h                      ; 0148              logikai egység
        DB 00h                      ; 0149
DSTUNIT:
        DB 00h                      ; 014A
        DB 00h                      ; 014B
TGTOPEN:
        DB 00h                      ; 014C              FFFFh: félkész célfájl van nyitva
        DB 00h                      ; 014D
OPT_X:
        DB 00h                      ; 014E              0: /X, nincs kérdés
        DB 00h                      ; 014F
OPT_D:
        DB 00h                      ; 0150              0: /D, alkönyvtárak nélkül
        DB 00h                      ; 0151
OPT_F:
        DB 00h                      ; 0152              0: /F, a cél teljes törlése
        DB 00h                      ; 0153
OPT_M:
        DB 00h                      ; 0154              FFFFh: /M, csak az archiválandók
        DB 00h                      ; 0155
OPT_T:
        DB 00h                      ; 0156              FFFFh: /T, új dátum
        DB 00h                      ; 0157
OPT_V:
        DB 00h                      ; 0158              FFFFh: /V, ellenőrzés
        DB 00h                      ; 0159
PATHBUF:
        DS 129,0                    ; 015A
DSTPATH:
        DS 129,0                    ; 01DB
V025C:
        DB 00h                      ; 025C
CURPATH1:
        DS 128,0                    ; 025D
ARGFCB:
        DS 7,0                      ; 02DD
V02E4:
        DS 41,0                     ; 02E4

; Munka-FCB-k: a FISH ezekkel dolgozik, a tartalmat hívás előtt és után másolja a program
WFCB1:
        DS 7,0                      ; 030D
V0314:
        DS 41,0                     ; 0314
WFCB2:
        DS 48,0                     ; 033D
WFCB3:
        DS 19,0                     ; 036D
V0380:
        DS 29,0                     ; 0380
SRCFCB:
        DS 48,0                     ; 039D              a forrásfájl FCB-je
WFCB4:
        DS 48,0                     ; 03CD
NFILES:
        DB 00h                      ; 03FD
        DB 00h                      ; 03FE
IO_HL:
        DB 00h                      ; 03FF              a DISKIO HL kimenete
        DB 00h                      ; 0400
FMTBUF:
        DB 00h                      ; 0401              a formázósablon (1964h bájt)
        DB 00h                      ; 0402
SECBUF:
        DB "~"                      ; 0403              szektorpuffer / a cél kötetneve
V0404:
        DB 0B7h                     ; 0404
V0405:
        DB 0C2h,0E2h,"-!1>~",0B7h,0C2h,0E2h; 0405
V040F:
        DB "-"                      ; 040F
V0410:
        DB "!"                      ; 0410
V0411:
        DB 0D5h,"@"                 ; 0411
V0413:
        DB "#"                      ; 0413
V0414:
        DB 01h,06h                  ; 0414
V0416:
        DB 00h                      ; 0416
V0417:
        DB 11h                      ; 0417
V0418:
        DB "]"                      ; 0418
V0419:
        DB "?~"                     ; 0419
V041B:
        DB "#",0FEh                 ; 041B
V041D:
        DB " ",0CAh,04h,"."         ; 041D
V0421:
        DB 0FEh,09h,0CAh,04h,".",0B7h,0CAh,04h,".",0FEh,0Dh,0CAh,04h,".",12h,13h; 0421
        DB 04h,0Dh,0C2h,0E8h,"-!V?p#",22h,"?=",0Eh,02h,0CDh; 0431
        DB 0A9h,1Bh,0CDh,"2'!5O",22h,1Bh,"@",0CDh,0C4h,0Ch,0DAh,"A"; 0441
        DB ".",22h,"?=~",0E6h,7Fh,"w#~",0E6h,"@",0C2h,"k/~"; 0451
        DB 0E6h,04h,0CAh,1Ah,".#^#V",01h,05h,00h,0CDh,0A9h,1Bh,0C3h; 0461
        DB 1Ah,".*",0D8h,"=",0EBh,01h,0Ah,00h,0CDh,0A9h,1Bh,01h,0Dh,01h,"*"; 0471
        DB 0D6h,"=",0EBh,"{",0B2h,0C4h,0A9h,1Bh,0C3h,"n",01h,"*F=",0F5h,0D4h; 0481
        DB 83h," ",0D5h,0C5h,0CDh,"+",19h,"!",0FFh,0FFh,22h,"4=",22h,"6"; 0491

; Szemét: a pufferek helyén egy másik program (makróassembler) memóriamaradványa van a fájlban
JUNK:
        DB "=}2/=",0CDh,"p",1Ah,"!",0F4h,"/",0CDh,0D5h,1Ah,"!3"; 04A0
        DB "=44!r?>",05h,0CDh,97h,";",0CDh,"Z",1Ah,":3"; 04B0
        DB "=",0FEh,"8",0D4h,"p",1Ah,"!3=44!",0E9h,"/",0CDh,0D5h; 04C0
        DB 1Ah,"!",0B4h,"?>",03h,0CDh,97h,";",0CDh,"Z",1Ah,0CDh,0B4h,"/*"; 04D0
        DB 0EDh,"<|",0B5h,0CAh,0CBh,".",0E5h,0CDh,0DFh,1Ah,0E1h,":",0B4h,"@<"; 04E0
        DB "2[?",0C4h,0DFh,1Ah,0AFh,"2[?",0C3h,0D1h,".!L/"; 04F0
        DB 0CDh,0D0h,"/!O/",0CDh,0D0h,"/*",0EFh,"<|",0B5h,0CAh,06h; 0500
        DB "/>,",0CDh,"vL:",0B4h,"@<>,",0C4h,0EEh,"J",0E5h; 0510
        DB 0CDh,0DFh,1Ah,0E1h,":",0B4h,"@<2[?",0C4h,0DFh,1Ah,0AFh,"2"; 0520
        DB "[?!_/",0CDh,0D0h,"/",0CDh,0B4h,"/",0C1h,0D1h,0F1h,0D2h,14h; 0530
        DB "/",06h,00h,11h,00h,00h,0CDh,83h,1Bh,0Eh,0Eh,0CDh,0A9h,1Bh,"*",0C3h; 0540
        DB ">|",0FEh,0F8h,0CAh,",/",0AFh,0CDh,"F",1Ch,0C3h,1Ch,"/",01h,0Fh; 0550
        DB 00h,0CDh,0A9h,1Bh,06h,00h,0CDh,"+",1Ch,":",8Ch,"@",0B7h,0CAh,"C/"; 0560
        DB ">",80h,0CDh,"vL",0CDh,0DBh,"K",0CDh,1Bh,"L",0C3h,00h,01h,"No"; 0570
        DB 00h," Fatal error(s)"    ; 0580
        DB 00h," Warning(s)",00h,0Eh,00h,":"; 0590
        DB 0D1h,"=G",0CDh,0A9h,1Bh,0C3h,1Ah,".",0CDh,0CDh,"/!",86h,"/",0CDh; 05A0
        DB 0D0h,"/",0CDh,")",1Bh,0C3h,0B4h,"/REPT/IRP"; 05B0
        DB "/IRPC/MACRO",00h,"Unte" ; 05C0
        DB "rminated ",00h,0CDh,0CDh,"/!",0DDh,"/"; 05D0
        DB 0CDh,0D0h,"/",0CDh,")",1Bh,">",0Dh,0CDh,"Z",1Ah,">",0Ah,0CDh,"Z",1Ah; 05E0
        DB ":",0B4h,"@<",0C8h,">",0Dh,0CDh,0EEh,"J>",0Ah,0C3h,0EEh,"J!"; 05F0
        DB 9Ah,"/",0E5h             ; 0600
T_TRACKS:
        DB 00h                      ; 0603              a céllemez formátuma
        DB 00h                      ; 0604
T_SECTORS:
        DB 00h                      ; 0605
        DB 00h                      ; 0606
T_SIDES:
        DB 00h                      ; 0607
        DB 00h                      ; 0608
T_FATID:
        DB 00h                      ; 0609
        DB 00h                      ; 060A
T_NFATS:
        DB 00h                      ; 060B
        DB 00h                      ; 060C
T_FATSEC:
        DB 00h                      ; 060D              szektor / FAT
        DB 00h                      ; 060E
T_RESERV:
        DB 00h                      ; 060F
        DB 00h                      ; 0610
T_DIRSEC:
        DB 00h                      ; 0611              a gyökérkönyvtár szektorai
        DB 00h                      ; 0612
T_OLDDIR:
        DB 00h                      ; 0613              FFFFh: E5h töltésű könyvtár kell
        DB 00h                      ; 0614
DISKERRNO:
        DB 00h                      ; 0615              az utolsó lemezhiba kódja
        DB 00h                      ; 0616
CMDBUF:
        DS 129,0                    ; 0617
V0698:
        DB 00h                      ; 0698
        DB 00h                      ; 0699
V069A:
        DB 00h                      ; 069A
        DB 00h                      ; 069B
V069C:
        DB 00h                      ; 069C
        DB 00h                      ; 069D
V069E:
        DB 00h                      ; 069E
        DB 00h                      ; 069F
V06A0:
        DB 00h                      ; 06A0
        DB 00h                      ; 06A1
V06A2:
        DB 00h                      ; 06A2
        DB 00h                      ; 06A3
V06A4:
        DB 00h                      ; 06A4
        DB 00h                      ; 06A5
V06A6:
        DB 00h                      ; 06A6
        DB 00h                      ; 06A7
V06A8:
        DB 00h                      ; 06A8
        DB 00h                      ; 06A9
V06AA:
        DB 00h                      ; 06AA
        DB 00h                      ; 06AB
V06AC:
        DB 00h                      ; 06AC
        DB 00h                      ; 06AD
V06AE:
        DB 00h                      ; 06AE
        DB 00h                      ; 06AF
V06B0:
        DB 00h                      ; 06B0
        DB 00h                      ; 06B1
V06B2:
        DB 00h                      ; 06B2
        DB 00h                      ; 06B3
V06B4:
        DB 00h                      ; 06B4
        DB 00h                      ; 06B5
V06B6:
        DB 00h                      ; 06B6
        DB 00h                      ; 06B7
V06B8:
        DB 00h                      ; 06B8
        DB 00h                      ; 06B9
V06BA:
        DB 00h                      ; 06BA
        DB 00h                      ; 06BB
V06BC:
        DB 00h                      ; 06BC
        DB 00h                      ; 06BD
RES1:
        DB 00h                      ; 06BE
        DB 00h                      ; 06BF
RES2:
        DB 00h                      ; 06C0
        DB 00h                      ; 06C1
FN_I:
        DB 00h                      ; 06C2
        DB 00h                      ; 06C3
V06C4:
        DB 00h                      ; 06C4
        DB 00h                      ; 06C5
PA_P:
        DB 00h                      ; 06C6
        DB 00h                      ; 06C7
T_ERR:
        DB 00h                      ; 06C8
        DB 00h                      ; 06C9
T_WARN:
        DB 00h                      ; 06CA              0 vagy a "már létezik" üzenet
        DB 00h                      ; 06CB
T_ATTR:
        DB 00h                      ; 06CC
        DB 00h                      ; 06CD
T_EOF:
        DB 00h                      ; 06CE
        DB 00h                      ; 06CF
T_I:
        DB 00h                      ; 06D0
        DB 00h                      ; 06D1
T_NAME:
        DS 20,0                     ; 06D2
V06E6:
        DB 00h                      ; 06E6
        DB 00h                      ; 06E7
V06E8:
        DB 00h                      ; 06E8
        DB 00h                      ; 06E9
V06EA:
        DB 00h                      ; 06EA
        DB 00h                      ; 06EB
V06EC:
        DB 00h                      ; 06EC
        DB 00h                      ; 06ED
V06EE:
        DB 00h                      ; 06EE
        DB 00h                      ; 06EF
V06F0:
        DB 00h                      ; 06F0
        DB 00h                      ; 06F1
V06F2:
        DB 00h                      ; 06F2
        DB 00h                      ; 06F3
V06F4:
        DB 00h                      ; 06F4
        DB 00h                      ; 06F5
V06F6:
        DB 00h                      ; 06F6
        DB 00h                      ; 06F7
V06F8:
        DB 00h                      ; 06F8
        DB 00h                      ; 06F9
V06FA:
        DB 00h                      ; 06FA
        DB 00h                      ; 06FB
V06FC:
        DB 00h                      ; 06FC
        DB 00h                      ; 06FD
V06FE:
        DB 00h                      ; 06FE
        DB 00h                      ; 06FF
V0700:
        DB 00h                      ; 0700
        DB 00h                      ; 0701
V0702:
        DB 00h                      ; 0702
        DB 00h                      ; 0703
V0704:
        DB 00h                      ; 0704
        DB 00h                      ; 0705
V0706:
        DB 00h                      ; 0706
        DB 00h                      ; 0707
UNITMASK:
        DB 01h,00h,02h,00h,04h,00h,08h; 0708              egységszám -> DISKIO bitmaszk
        DB 00h                      ; 070F

;---------------------------------------------------------------------------
; FŐFÜGGVÉNY: kapcsolók alapértéke, paraméterek, (/F) a cél előkészítése, másolás, összesítés
;---------------------------------------------------------------------------
MAIN:
        LD HL,0FFFFh                ; 0710  21FFFF
        LD (OPT_X),HL               ; 0713  224E01
        LD HL,0FFFFh                ; 0716  21FFFF
        LD (OPT_D),HL               ; 0719  225001
        LD HL,0FFFFh                ; 071C  21FFFF
        LD (OPT_F),HL               ; 071F  225201
        LD HL,0                     ; 0722  210000
        LD (OPT_M),HL               ; 0725  225401
        LD HL,0                     ; 0728  210000
        LD (OPT_T),HL               ; 072B  225601
        LD HL,0                     ; 072E  210000
        LD (OPT_V),HL               ; 0731  225801
        LD HL,0                     ; 0734  210000
        LD (TGTOPEN),HL             ; 0737  224C01
        LD HL,0                     ; 073A  210000
        LD (NFILES),HL              ; 073D  22FD03
        CALL PARSEARGS              ; 0740  CDB508      paraméterek
        LD HL,(OPT_V)               ; 0743  2A5801
        LD A,H                      ; 0746  7C
        OR L                        ; 0747  B5
        JP Z,MA_1                   ; 0748  CA4E07
        CALL VERIFYON               ; 074B  CD7C22
MA_1:
        CALL FLUSHALL               ; 074E  CD6A22
        LD HL,(OPT_F)               ; 0751  2A5201
        CALL C_NOT                  ; 0754  CD1F2F
        JP Z,MA_2                   ; 0757  CA6207
        LD HL,(DSTDRV)              ; 075A  2A4601
        PUSH HL                     ; 075D  E5
        CALL PREPDST                ; 075E  CD7A11
        POP BC                      ; 0761  C1
MA_2:
        CALL NEWLINE                ; 0762  CD862A
        LD HL,0                     ; 0765  210000
        PUSH HL                     ; 0768  E5
        LD HL,PATHBUF               ; 0769  215A01      a másolás a legfelső szintről
        PUSH HL                     ; 076C  E5
        LD HL,ARGFCB                ; 076D  21DD02
        PUSH HL                     ; 0770  E5
        LD HL,DSTPATH               ; 0771  21DB01
        PUSH HL                     ; 0774  E5
        CALL TREE                   ; 0775  CD5719
        POP BC                      ; 0778  C1
        POP BC                      ; 0779  C1
        POP BC                      ; 077A  C1
        POP BC                      ; 077B  C1
        LD HL,0020h                 ; 077C  212000
        PUSH HL                     ; 077F  E5
        CALL PUTCH                  ; 0780  CD792A
        POP BC                      ; 0783  C1
        LD HL,(NFILES)              ; 0784  2AFD03
        PUSH HL                     ; 0787  E5
        CALL PRTNUM                 ; 0788  CDFB2A
        POP BC                      ; 078B  C1
        LD HL,(NFILES)              ; 078C  2AFD03
        DEC HL                      ; 078F  2B
        LD A,H                      ; 0790  7C
        OR L                        ; 0791  B5
        JP Z,MA_3                   ; 0792  CAA007
        LD HL,(V2EAF)               ; 0795  2AAF2E      04h: "files"
        PUSH HL                     ; 0798  E5
        CALL PRTMSG                 ; 0799  CDDA2A
        POP BC                      ; 079C  C1
        JP MA_4                     ; 079D  C3A807
MA_3:
        LD HL,(MSGNO)               ; 07A0  2AAD2E      03h: "file"
        PUSH HL                     ; 07A3  E5
        CALL PRTMSG                 ; 07A4  CDDA2A
        POP BC                      ; 07A7  C1
MA_4:
        LD HL,(V2EB1)               ; 07A8  2AB12E      05h: "copied"
        PUSH HL                     ; 07AB  E5
        CALL PRTMSG                 ; 07AC  CDDA2A
        POP BC                      ; 07AF  C1
        CALL NEWLINE                ; 07B0  CD862A
        RET                         ; 07B3  C9

;---------------------------------------------------------------------------
; KAPCSOLÓK FELDOLGOZÁSA
;---------------------------------------------------------------------------
OPTIONS:
        LD HL,2                     ; 07B4  210200
        ADD HL,SP                   ; 07B7  39
        CALL LDW                    ; 07B8  CDBC2F
        LD A,(HL)                   ; 07BB  7E
        OR A                        ; 07BC  B7
        JP Z,OP_RET                 ; 07BD  CA7E08
        LD HL,2                     ; 07C0  210200
        ADD HL,SP                   ; 07C3  39
        CALL LDW                    ; 07C4  CDBC2F
        CALL LDB                    ; 07C7  CDB62F
        LD DE,0FFD1h                ; 07CA  11D1FF
        ADD HL,DE                   ; 07CD  19
        LD A,H                      ; 07CE  7C
        OR L                        ; 07CF  B5
        JP Z,OP_1                   ; 07D0  CADB07
        LD HL,1                     ; 07D3  210100
        PUSH HL                     ; 07D6  E5
        CALL ERROR                  ; 07D7  CDCD25
        POP BC                      ; 07DA  C1
OP_1:
        LD HL,2                     ; 07DB  210200
        ADD HL,SP                   ; 07DE  39
        PUSH HL                     ; 07DF  E5
        CALL LDW                    ; 07E0  CDBC2F
        INC HL                      ; 07E3  23
        CALL STW                    ; 07E4  CDC12F
        CALL LDB                    ; 07E7  CDB62F
        PUSH HL                     ; 07EA  E5
        CALL TOUPPER                ; 07EB  CDB527
        POP BC                      ; 07EE  C1
        JP OP_SW                    ; 07EF  C33B08
OP_X:
        LD HL,0                     ; 07F2  210000
        LD (OPT_X),HL               ; 07F5  224E01
        JP OP_SPC                   ; 07F8  C35F08
OP_D:
        LD HL,0                     ; 07FB  210000
        LD (OPT_D),HL               ; 07FE  225001
        JP OP_SPC                   ; 0801  C35F08
OP_F:
        LD HL,0                     ; 0804  210000
        LD (OPT_F),HL               ; 0807  225201
        JP OP_SPC                   ; 080A  C35F08
OP_M:
        LD HL,0FFFFh                ; 080D  21FFFF
        LD (OPT_M),HL               ; 0810  225401
        JP OP_SPC                   ; 0813  C35F08
OP_T:
        LD HL,0FFFFh                ; 0816  21FFFF
        LD (OPT_T),HL               ; 0819  225601
        JP OP_SPC                   ; 081C  C35F08
OP_V:
        LD HL,0FFFFh                ; 081F  21FFFF
        LD (OPT_V),HL               ; 0822  225801
        JP OP_SPC                   ; 0825  C35F08
OP_END0:
        LD HL,1                     ; 0828  210100
        PUSH HL                     ; 082B  E5
        CALL ERROR                  ; 082C  CDCD25
        POP BC                      ; 082F  C1
OP_BAD:
        LD HL,2                     ; 0830  210200
        PUSH HL                     ; 0833  E5
        CALL ERROR                  ; 0834  CDCD25
        POP BC                      ; 0837  C1
        JP OP_SPC                   ; 0838  C35F08
OP_SW:
        CALL C_SWITCH               ; 083B  CDC92F
        DW OP_X                     ; 083E
        DW 0058h                    ; 0840
        DW OP_D                     ; 0842
        DW 0044h                    ; 0844
        DW OP_F                     ; 0846
        DW 0046h                    ; 0848
        DW OP_M                     ; 084A
        DW 004Dh                    ; 084C
        DW OP_T                     ; 084E
        DW 0054h                    ; 0850
        DW OP_V                     ; 0852
        DW 0056h                    ; 0854
        DW OP_END0                  ; 0856
        DW 0000h                    ; 0858
        DW 0000h                    ; 085A
OP_DEF:
        JP OP_BAD                   ; 085C  C33008
OP_SPC:
        LD HL,2                     ; 085F  210200
        ADD HL,SP                   ; 0862  39
        PUSH HL                     ; 0863  E5
        CALL LDW                    ; 0864  CDBC2F
        INC HL                      ; 0867  23
        CALL STW                    ; 0868  CDC12F
        CALL LDB                    ; 086B  CDB62F
        LD DE,0FFE0h                ; 086E  11E0FF
        ADD HL,DE                   ; 0871  19
        CALL C_NOT                  ; 0872  CD1F2F
        JP Z,OP_NEXT                ; 0875  CA7B08
        JP OP_SPC                   ; 0878  C35F08
OP_NEXT:
        JP OPTIONS                  ; 087B  C3B407
OP_RET:
        RET                         ; 087E  C9

;---------------------------------------------------------------------------
; SZÖVEG BEKÉRÉSE. ASKLINE(cél, üzenet), BDOS 0Ah
;---------------------------------------------------------------------------
ASKLINE:
        LD HL,4                     ; 087F  210400
        ADD HL,SP                   ; 0882  39
        CALL LDW                    ; 0883  CDBC2F
        PUSH HL                     ; 0886  E5
        CALL PRTMSG                 ; 0887  CDDA2A
        POP BC                      ; 088A  C1
        LD HL,2                     ; 088B  210200
        ADD HL,SP                   ; 088E  39
        CALL LDW                    ; 088F  CDBC2F
        LD (HL),7Eh                 ; 0892  367E
        EX DE,HL                    ; 0894  EB
        LD C,0Ah                    ; 0895  0E0A        BDOS 0Ah: sorbevitel
        PUSH DE                     ; 0897  D5
        CALL BDOS                   ; 0898  CD0500
        POP DE                      ; 089B  D1
        LD L,E                      ; 089C  6B
        LD H,D                      ; 089D  62
        INC HL                      ; 089E  23
        LD C,(HL)                   ; 089F  4E
        XOR A                       ; 08A0  AF
        LD B,A                      ; 08A1  47
        OR C                        ; 08A2  B1
        JR Z,AL_1                   ; 08A3  2803
        INC HL                      ; 08A5  23
        LDIR                        ; 08A6  EDB0
AL_1:
        XOR A                       ; 08A8  AF
        LD (DE),A                   ; 08A9  12
        CALL NEWLINE                ; 08AA  CD862A
        LD HL,2                     ; 08AD  210200
        ADD HL,SP                   ; 08B0  39
        CALL LDW                    ; 08B1  CDBC2F
        RET                         ; 08B4  C9

;---------------------------------------------------------------------------
; PARANCSSOR ELEMZÉSE. A BDOS-puffert (80h) másolja, hiányzó paraméterekre rákérdez
;---------------------------------------------------------------------------
PARSEARGS:
        PUSH BC                     ; 08B5  C5
        PUSH BC                     ; 08B6  C5
        LD HL,(V06A0)               ; 08B7  2AA006
        PUSH HL                     ; 08BA  E5
        LD HL,(V069E)               ; 08BB  2A9E06
        PUSH HL                     ; 08BE  E5
        LD HL,(V069C)               ; 08BF  2A9C06
        PUSH HL                     ; 08C2  E5
        LD HL,(V069A)               ; 08C3  2A9A06
        PUSH HL                     ; 08C6  E5
        LD HL,(V0698)               ; 08C7  2A9806
        PUSH HL                     ; 08CA  E5
        LD HL,0080h                 ; 08CB  218000
        LD (V0698),HL               ; 08CE  229806
        LD HL,CMDBUF                ; 08D1  211706
        LD (V069A),HL               ; 08D4  229A06
        LD HL,(V0698)               ; 08D7  2A9806
        INC HL                      ; 08DA  23
        LD (V0698),HL               ; 08DB  229806
        DEC HL                      ; 08DE  2B
        CALL LDB                    ; 08DF  CDB62F
        LD H,0                      ; 08E2  2600
        LD (V069E),HL               ; 08E4  229E06
        LD HL,0                     ; 08E7  210000
        LD (V06A0),HL               ; 08EA  22A006
PA_L1:
        LD HL,(V069E)               ; 08ED  2A9E06
        EX DE,HL                    ; 08F0  EB
        LD HL,(V06A0)               ; 08F1  2AA006
        CALL C_LT                   ; 08F4  CD472F
        JP Z,PA_L6                  ; 08F7  CA3809
        JP PA_L3                    ; 08FA  C31809
PA_L2:
        LD HL,(V06A0)               ; 08FD  2AA006
        INC HL                      ; 0900  23
        LD (V06A0),HL               ; 0901  22A006
        DEC HL                      ; 0904  2B
        LD HL,(V0698)               ; 0905  2A9806
        INC HL                      ; 0908  23
        LD (V0698),HL               ; 0909  229806
        DEC HL                      ; 090C  2B
        LD HL,(V069A)               ; 090D  2A9A06
        INC HL                      ; 0910  23
        LD (V069A),HL               ; 0911  229A06
        DEC HL                      ; 0914  2B
        JP PA_L1                    ; 0915  C3ED08
PA_L3:
        LD HL,(V0698)               ; 0918  2A9806
        LD A,(HL)                   ; 091B  7E
        OR A                        ; 091C  B7
        JP Z,PA_L4                  ; 091D  CA3009
        LD HL,(V069A)               ; 0920  2A9A06
        PUSH HL                     ; 0923  E5
        LD HL,(V0698)               ; 0924  2A9806
        CALL LDB                    ; 0927  CDB62F
        POP DE                      ; 092A  D1
        LD A,L                      ; 092B  7D
        LD (DE),A                   ; 092C  12
        JP PA_L5                    ; 092D  C33509
PA_L4:
        LD HL,(V069A)               ; 0930  2A9A06
        LD (HL),20h                 ; 0933  3620
PA_L5:
        JP PA_L2                    ; 0935  C3FD08
PA_L6:
        LD HL,(V069A)               ; 0938  2A9A06
        LD (HL),0                   ; 093B  3600
        LD HL,0                     ; 093D  210000
        LD A,L                      ; 0940  7D
        LD (PATHBUF),A              ; 0941  325A01
        LD HL,0                     ; 0944  210000
        LD A,L                      ; 0947  7D
        LD (DSTPATH),A              ; 0948  32DB01
        LD HL,0Ch                   ; 094B  210C00
        ADD HL,SP                   ; 094E  39
        LD (HL),0                   ; 094F  3600
        INC HL                      ; 0951  23
        LD (HL),0                   ; 0952  3600
        LD HL,0Ah                   ; 0954  210A00
        ADD HL,SP                   ; 0957  39
        LD (HL),0                   ; 0958  3600
        INC HL                      ; 095A  23
        LD (HL),0                   ; 095B  3600
        LD HL,CMDBUF                ; 095D  211706
        LD (V069A),HL               ; 0960  229A06
PA_SP1:
        LD HL,(V069A)               ; 0963  2A9A06
        CALL LDB                    ; 0966  CDB62F
        LD DE,0FFE0h                ; 0969  11E0FF
        ADD HL,DE                   ; 096C  19
        LD A,H                      ; 096D  7C
        OR L                        ; 096E  B5
        JP NZ,PA_OPT1               ; 096F  C27D09
        LD HL,(V069A)               ; 0972  2A9A06
        INC HL                      ; 0975  23
        LD (V069A),HL               ; 0976  229A06
        DEC HL                      ; 0979  2B
        JP PA_SP1                   ; 097A  C36309
PA_OPT1:
        LD HL,(V069A)               ; 097D  2A9A06
        CALL LDB                    ; 0980  CDB62F
        LD DE,0FFD1h                ; 0983  11D1FF
        ADD HL,DE                   ; 0986  19
        CALL C_NOT                  ; 0987  CD1F2F
        JP NZ,L0996                 ; 098A  C29609
        LD HL,(V069A)               ; 098D  2A9A06
        CALL LDB                    ; 0990  CDB62F
        CALL C_NOT                  ; 0993  CD1F2F
L0996:
        CALL C_BOOL                 ; 0996  CD032F
        JP Z,PA_PATH                ; 0999  CA800B      nincs útvonal: kérdés
        LD HL,(V069A)               ; 099C  2A9A06
        PUSH HL                     ; 099F  E5
        CALL OPTIONS                ; 09A0  CDB407
        POP BC                      ; 09A3  C1
        CALL NEWLINE                ; 09A4  CD862A
        LD HL,(V2EB3)               ; 09A7  2AB32E      06h: "Enter source drive or path:"
        PUSH HL                     ; 09AA  E5
        LD HL,PATHBUF               ; 09AB  215A01
        PUSH HL                     ; 09AE  E5
        CALL ASKLINE                ; 09AF  CD7F08
        POP BC                      ; 09B2  C1
        POP BC                      ; 09B3  C1
        LD HL,PATHBUF               ; 09B4  215A01
        LD (V0698),HL               ; 09B7  229806
        LD (V069C),HL               ; 09BA  229C06
L09BD:
        LD HL,(V0698)               ; 09BD  2A9806
        CALL LDB                    ; 09C0  CDB62F
        LD DE,0FFE0h                ; 09C3  11E0FF
        ADD HL,DE                   ; 09C6  19
        LD A,H                      ; 09C7  7C
        OR L                        ; 09C8  B5
        JP NZ,L09D7                 ; 09C9  C2D709
        LD HL,(V0698)               ; 09CC  2A9806
        INC HL                      ; 09CF  23
        LD (V0698),HL               ; 09D0  229806
        DEC HL                      ; 09D3  2B
        JP L09BD                    ; 09D4  C3BD09
L09D7:
        LD HL,(V0698)               ; 09D7  2A9806
        CALL LDB                    ; 09DA  CDB62F
        LD A,H                      ; 09DD  7C
        OR L                        ; 09DE  B5
        JP Z,L09EF                  ; 09DF  CAEF09
        LD HL,(V0698)               ; 09E2  2A9806
        CALL LDB                    ; 09E5  CDB62F
        LD DE,0FFE0h                ; 09E8  11E0FF
        ADD HL,DE                   ; 09EB  19
        CALL C_BOOL                 ; 09EC  CD032F
L09EF:
        CALL C_BOOL                 ; 09EF  CD032F
        JP Z,L0A0F                  ; 09F2  CA0F0A
        LD HL,(V069C)               ; 09F5  2A9C06
        INC HL                      ; 09F8  23
        LD (V069C),HL               ; 09F9  229C06
        DEC HL                      ; 09FC  2B
        PUSH HL                     ; 09FD  E5
        LD HL,(V0698)               ; 09FE  2A9806
        INC HL                      ; 0A01  23
        LD (V0698),HL               ; 0A02  229806
        DEC HL                      ; 0A05  2B
        CALL LDB                    ; 0A06  CDB62F
        POP DE                      ; 0A09  D1
        LD A,L                      ; 0A0A  7D
        LD (DE),A                   ; 0A0B  12
        JP L09D7                    ; 0A0C  C3D709
L0A0F:
        LD HL,(V069C)               ; 0A0F  2A9C06
        LD (HL),0                   ; 0A12  3600
L0A14:
        LD HL,(V0698)               ; 0A14  2A9806
        CALL LDB                    ; 0A17  CDB62F
        LD DE,0FFE0h                ; 0A1A  11E0FF
        ADD HL,DE                   ; 0A1D  19
        LD A,H                      ; 0A1E  7C
        OR L                        ; 0A1F  B5
        JP NZ,L0A2E                 ; 0A20  C22E0A
        LD HL,(V0698)               ; 0A23  2A9806
        INC HL                      ; 0A26  23
        LD (V0698),HL               ; 0A27  229806
        DEC HL                      ; 0A2A  2B
        JP L0A14                    ; 0A2B  C3140A
L0A2E:
        LD HL,(V0698)               ; 0A2E  2A9806
        LD A,(HL)                   ; 0A31  7E
        OR A                        ; 0A32  B7
        JP Z,L0A3E                  ; 0A33  CA3E0A
        LD HL,0Eh                   ; 0A36  210E00
        PUSH HL                     ; 0A39  E5
        CALL ERROR                  ; 0A3A  CDCD25
        POP BC                      ; 0A3D  C1
L0A3E:
        LD HL,ARGFCB                ; 0A3E  21DD02      a forrás útvonalának elemzése
        PUSH HL                     ; 0A41  E5
        CALL PRTFILE                ; 0A42  CD7720
        POP BC                      ; 0A45  C1
        LD HL,1                     ; 0A46  210100
        PUSH HL                     ; 0A49  E5
        LD HL,0                     ; 0A4A  210000
        PUSH HL                     ; 0A4D  E5
        LD HL,ARGFCB                ; 0A4E  21DD02
        PUSH HL                     ; 0A51  E5
        LD HL,PATHBUF               ; 0A52  215A01
        PUSH HL                     ; 0A55  E5
        LD HL,0                     ; 0A56  210000
        PUSH HL                     ; 0A59  E5
        CALL FISHC                  ; 0A5A  CD6428      FISH 01h: útvonalnév elemzése
        POP BC                      ; 0A5D  C1
        POP BC                      ; 0A5E  C1
        POP BC                      ; 0A5F  C1
        POP BC                      ; 0A60  C1
        POP BC                      ; 0A61  C1
        LD HL,0Ah                   ; 0A62  210A00
        ADD HL,SP                   ; 0A65  39
        PUSH HL                     ; 0A66  E5
        LD HL,(R_BC)                ; 0A67  2A3C01
        EX DE,HL                    ; 0A6A  EB
        LD HL,0100h                 ; 0A6B  210001
        CALL C_UDIV                 ; 0A6E  CDFF2F
        CALL STW                    ; 0A71  CDC12F
        LD HL,(R_BC)                ; 0A74  2A3C01
        LD H,0                      ; 0A77  2600
        LD A,H                      ; 0A79  7C
        OR L                        ; 0A7A  B5
        JP Z,PA_ASKD                ; 0A7B  CA860A
        LD HL,0Eh                   ; 0A7E  210E00
        PUSH HL                     ; 0A81  E5
        CALL ERROR                  ; 0A82  CDCD25
        POP BC                      ; 0A85  C1
PA_ASKD:
        LD HL,(OPT_F)               ; 0A86  2A5201      /F mellett csak a meghajtót kéri
        LD A,H                      ; 0A89  7C
        OR L                        ; 0A8A  B5
        JP Z,PA_ASKD2               ; 0A8B  CA9E0A
        LD HL,(V2EB5)               ; 0A8E  2AB52E      07h: "Enter target drive or path:"
        PUSH HL                     ; 0A91  E5
        LD HL,DSTPATH               ; 0A92  21DB01
        PUSH HL                     ; 0A95  E5
        CALL ASKLINE                ; 0A96  CD7F08
        POP BC                      ; 0A99  C1
        POP BC                      ; 0A9A  C1
        JP PA_ASKD3                 ; 0A9B  C3AB0A
PA_ASKD2:
        LD HL,(V2EB7)               ; 0A9E  2AB72E      08h: "Enter target drive:"
        PUSH HL                     ; 0AA1  E5
        LD HL,DSTPATH               ; 0AA2  21DB01
        PUSH HL                     ; 0AA5  E5
        CALL ASKLINE                ; 0AA6  CD7F08
        POP BC                      ; 0AA9  C1
        POP BC                      ; 0AAA  C1
PA_ASKD3:
        LD HL,DSTPATH               ; 0AAB  21DB01
        LD (V0698),HL               ; 0AAE  229806
        LD (V069C),HL               ; 0AB1  229C06
L0AB4:
        LD HL,(V0698)               ; 0AB4  2A9806
        CALL LDB                    ; 0AB7  CDB62F
        LD DE,0FFE0h                ; 0ABA  11E0FF
        ADD HL,DE                   ; 0ABD  19
        LD A,H                      ; 0ABE  7C
        OR L                        ; 0ABF  B5
        JP NZ,L0ACE                 ; 0AC0  C2CE0A
        LD HL,(V0698)               ; 0AC3  2A9806
        INC HL                      ; 0AC6  23
        LD (V0698),HL               ; 0AC7  229806
        DEC HL                      ; 0ACA  2B
        JP L0AB4                    ; 0ACB  C3B40A
L0ACE:
        LD HL,(V0698)               ; 0ACE  2A9806
        CALL LDB                    ; 0AD1  CDB62F
        LD A,H                      ; 0AD4  7C
        OR L                        ; 0AD5  B5
        JP Z,L0AE6                  ; 0AD6  CAE60A
        LD HL,(V0698)               ; 0AD9  2A9806
        CALL LDB                    ; 0ADC  CDB62F
        LD DE,0FFE0h                ; 0ADF  11E0FF
        ADD HL,DE                   ; 0AE2  19
        CALL C_BOOL                 ; 0AE3  CD032F
L0AE6:
        CALL C_BOOL                 ; 0AE6  CD032F
        JP Z,L0B06                  ; 0AE9  CA060B
        LD HL,(V069C)               ; 0AEC  2A9C06
        INC HL                      ; 0AEF  23
        LD (V069C),HL               ; 0AF0  229C06
        DEC HL                      ; 0AF3  2B
        PUSH HL                     ; 0AF4  E5
        LD HL,(V0698)               ; 0AF5  2A9806
        INC HL                      ; 0AF8  23
        LD (V0698),HL               ; 0AF9  229806
        DEC HL                      ; 0AFC  2B
        CALL LDB                    ; 0AFD  CDB62F
        POP DE                      ; 0B00  D1
        LD A,L                      ; 0B01  7D
        LD (DE),A                   ; 0B02  12
        JP L0ACE                    ; 0B03  C3CE0A
L0B06:
        LD HL,(V069C)               ; 0B06  2A9C06
        LD (HL),0                   ; 0B09  3600
L0B0B:
        LD HL,(V0698)               ; 0B0B  2A9806
        CALL LDB                    ; 0B0E  CDB62F
        LD DE,0FFE0h                ; 0B11  11E0FF
        ADD HL,DE                   ; 0B14  19
        LD A,H                      ; 0B15  7C
        OR L                        ; 0B16  B5
        JP NZ,L0B25                 ; 0B17  C2250B
        LD HL,(V0698)               ; 0B1A  2A9806
        INC HL                      ; 0B1D  23
        LD (V0698),HL               ; 0B1E  229806
        DEC HL                      ; 0B21  2B
        JP L0B0B                    ; 0B22  C30B0B
L0B25:
        LD HL,(V0698)               ; 0B25  2A9806
        LD A,(HL)                   ; 0B28  7E
        OR A                        ; 0B29  B7
        JP Z,L0B35                  ; 0B2A  CA350B
        LD HL,0Fh                   ; 0B2D  210F00
        PUSH HL                     ; 0B30  E5
        CALL ERROR                  ; 0B31  CDCD25
        POP BC                      ; 0B34  C1
L0B35:
        LD HL,WFCB1                 ; 0B35  210D03      a cél útvonalának elemzése
        PUSH HL                     ; 0B38  E5
        CALL PRTFILE                ; 0B39  CD7720
        POP BC                      ; 0B3C  C1
        LD HL,1                     ; 0B3D  210100
        PUSH HL                     ; 0B40  E5
        LD HL,1                     ; 0B41  210100
        PUSH HL                     ; 0B44  E5
        LD HL,WFCB1                 ; 0B45  210D03
        PUSH HL                     ; 0B48  E5
        LD HL,DSTPATH               ; 0B49  21DB01
        PUSH HL                     ; 0B4C  E5
        LD HL,0                     ; 0B4D  210000
        PUSH HL                     ; 0B50  E5
        CALL FISHC                  ; 0B51  CD6428      FISH 01h: útvonalnév elemzése
        POP BC                      ; 0B54  C1
        POP BC                      ; 0B55  C1
        POP BC                      ; 0B56  C1
        POP BC                      ; 0B57  C1
        POP BC                      ; 0B58  C1
        LD HL,0Ch                   ; 0B59  210C00
        ADD HL,SP                   ; 0B5C  39
        PUSH HL                     ; 0B5D  E5
        LD HL,(R_BC)                ; 0B5E  2A3C01
        EX DE,HL                    ; 0B61  EB
        LD HL,0100h                 ; 0B62  210001
        CALL C_UDIV                 ; 0B65  CDFF2F
        CALL STW                    ; 0B68  CDC12F
        LD HL,(R_BC)                ; 0B6B  2A3C01
        LD H,0                      ; 0B6E  2600
        LD A,H                      ; 0B70  7C
        OR L                        ; 0B71  B5
        JP Z,L0B7D                  ; 0B72  CA7D0B
        LD HL,0Fh                   ; 0B75  210F00
        PUSH HL                     ; 0B78  E5
        CALL ERROR                  ; 0B79  CDCD25
        POP BC                      ; 0B7C  C1
L0B7D:
        JP PA_DRV                   ; 0B7D  C3CC0C
PA_PATH:
        LD HL,(V069A)               ; 0B80  2A9A06
        LD (V0698),HL               ; 0B83  229806
        LD HL,PATHBUF               ; 0B86  215A01
        LD (V069C),HL               ; 0B89  229C06
PA_CPY:
        LD HL,(V069C)               ; 0B8C  2A9C06
        INC HL                      ; 0B8F  23
        LD (V069C),HL               ; 0B90  229C06
        DEC HL                      ; 0B93  2B
        PUSH HL                     ; 0B94  E5
        LD HL,(V0698)               ; 0B95  2A9806
        CALL LDB                    ; 0B98  CDB62F
        POP DE                      ; 0B9B  D1
        LD A,L                      ; 0B9C  7D
        LD (DE),A                   ; 0B9D  12
        LD HL,(V0698)               ; 0B9E  2A9806
        INC HL                      ; 0BA1  23
        LD (V0698),HL               ; 0BA2  229806
        DEC HL                      ; 0BA5  2B
        LD A,(HL)                   ; 0BA6  7E
        OR A                        ; 0BA7  B7
        JP NZ,PA_CPY                ; 0BA8  C28C0B
        LD HL,ARGFCB                ; 0BAB  21DD02
        PUSH HL                     ; 0BAE  E5
        CALL PRTFILE                ; 0BAF  CD7720
        POP BC                      ; 0BB2  C1
        LD HL,1                     ; 0BB3  210100
        PUSH HL                     ; 0BB6  E5
        LD HL,0                     ; 0BB7  210000
        PUSH HL                     ; 0BBA  E5
        LD HL,ARGFCB                ; 0BBB  21DD02
        PUSH HL                     ; 0BBE  E5
        LD HL,PATHBUF               ; 0BBF  215A01
        PUSH HL                     ; 0BC2  E5
        LD HL,0                     ; 0BC3  210000
        PUSH HL                     ; 0BC6  E5
        CALL FISHC                  ; 0BC7  CD6428      FISH 01h: útvonalnév elemzése
        POP BC                      ; 0BCA  C1
        POP BC                      ; 0BCB  C1
        POP BC                      ; 0BCC  C1
        POP BC                      ; 0BCD  C1
        POP BC                      ; 0BCE  C1
        LD HL,0Ah                   ; 0BCF  210A00
        ADD HL,SP                   ; 0BD2  39
        PUSH HL                     ; 0BD3  E5
        LD HL,(R_BC)                ; 0BD4  2A3C01
        EX DE,HL                    ; 0BD7  EB
        LD HL,0100h                 ; 0BD8  210001
        CALL C_UDIV                 ; 0BDB  CDFF2F
        CALL STW                    ; 0BDE  CDC12F
        LD HL,(R_DE)                ; 0BE1  2A3E01
        PUSH HL                     ; 0BE4  E5
        LD HL,(R_HL)                ; 0BE5  2A4001
        CALL C_SUB                  ; 0BE8  CDA42F
        EX DE,HL                    ; 0BEB  EB
        LD HL,(V069A)               ; 0BEC  2A9A06
        ADD HL,DE                   ; 0BEF  19
        LD (V069A),HL               ; 0BF0  229A06
PA_SP2:
        LD HL,(V069A)               ; 0BF3  2A9A06
        CALL LDB                    ; 0BF6  CDB62F
        LD DE,0FFE0h                ; 0BF9  11E0FF
        ADD HL,DE                   ; 0BFC  19
        LD A,H                      ; 0BFD  7C
        OR L                        ; 0BFE  B5
        JP NZ,PA_OPT2               ; 0BFF  C20D0C
        LD HL,(V069A)               ; 0C02  2A9A06
        INC HL                      ; 0C05  23
        LD (V069A),HL               ; 0C06  229A06
        DEC HL                      ; 0C09  2B
        JP PA_SP2                   ; 0C0A  C3F30B
PA_OPT2:
        LD HL,(V069A)               ; 0C0D  2A9A06
        LD (V0698),HL               ; 0C10  229806
        LD HL,DSTPATH               ; 0C13  21DB01
        LD (V069C),HL               ; 0C16  229C06
PA_CPY2:
        LD HL,(V069C)               ; 0C19  2A9C06
        INC HL                      ; 0C1C  23
        LD (V069C),HL               ; 0C1D  229C06
        DEC HL                      ; 0C20  2B
        PUSH HL                     ; 0C21  E5
        LD HL,(V0698)               ; 0C22  2A9806
        CALL LDB                    ; 0C25  CDB62F
        POP DE                      ; 0C28  D1
        LD A,L                      ; 0C29  7D
        LD (DE),A                   ; 0C2A  12
        LD HL,(V0698)               ; 0C2B  2A9806
        INC HL                      ; 0C2E  23
        LD (V0698),HL               ; 0C2F  229806
        DEC HL                      ; 0C32  2B
        LD A,(HL)                   ; 0C33  7E
        OR A                        ; 0C34  B7
        JP NZ,PA_CPY2               ; 0C35  C2190C
        LD HL,WFCB1                 ; 0C38  210D03
        PUSH HL                     ; 0C3B  E5
        CALL PRTFILE                ; 0C3C  CD7720
        POP BC                      ; 0C3F  C1
        LD HL,1                     ; 0C40  210100
        PUSH HL                     ; 0C43  E5
        LD HL,1                     ; 0C44  210100
        PUSH HL                     ; 0C47  E5
        LD HL,WFCB1                 ; 0C48  210D03
        PUSH HL                     ; 0C4B  E5
        LD HL,DSTPATH               ; 0C4C  21DB01
        PUSH HL                     ; 0C4F  E5
        LD HL,0                     ; 0C50  210000
        PUSH HL                     ; 0C53  E5
        CALL FISHC                  ; 0C54  CD6428      FISH 01h: útvonalnév elemzése
        POP BC                      ; 0C57  C1
        POP BC                      ; 0C58  C1
        POP BC                      ; 0C59  C1
        POP BC                      ; 0C5A  C1
        POP BC                      ; 0C5B  C1
        LD HL,0Ch                   ; 0C5C  210C00
        ADD HL,SP                   ; 0C5F  39
        PUSH HL                     ; 0C60  E5
        LD HL,(R_BC)                ; 0C61  2A3C01
        EX DE,HL                    ; 0C64  EB
        LD HL,0100h                 ; 0C65  210001
        CALL C_UDIV                 ; 0C68  CDFF2F
        CALL STW                    ; 0C6B  CDC12F
        LD HL,(V069A)               ; 0C6E  2A9A06
        LD A,(HL)                   ; 0C71  7E
        OR A                        ; 0C72  B7
        JP Z,PA_DRV                 ; 0C73  CACC0C
        LD HL,(R_DE)                ; 0C76  2A3E01
        PUSH HL                     ; 0C79  E5
        LD HL,(R_HL)                ; 0C7A  2A4001
        CALL C_SUB                  ; 0C7D  CDA42F
        EX DE,HL                    ; 0C80  EB
        LD HL,(V069A)               ; 0C81  2A9A06
        ADD HL,DE                   ; 0C84  19
        LD (V069A),HL               ; 0C85  229A06
PA_SP3:
        LD HL,(V069A)               ; 0C88  2A9A06
        CALL LDB                    ; 0C8B  CDB62F
        LD DE,0FFE0h                ; 0C8E  11E0FF
        ADD HL,DE                   ; 0C91  19
        LD A,H                      ; 0C92  7C
        OR L                        ; 0C93  B5
        JP NZ,PA_OPT3               ; 0C94  C2A20C
        LD HL,(V069A)               ; 0C97  2A9A06
        INC HL                      ; 0C9A  23
        LD (V069A),HL               ; 0C9B  229A06
        DEC HL                      ; 0C9E  2B
        JP PA_SP3                   ; 0C9F  C3880C
PA_OPT3:
        LD HL,(V069A)               ; 0CA2  2A9A06
        CALL LDB                    ; 0CA5  CDB62F
        LD DE,0FFD1h                ; 0CA8  11D1FF
        ADD HL,DE                   ; 0CAB  19
        LD A,H                      ; 0CAC  7C
        OR L                        ; 0CAD  B5
        JP NZ,PA_EXTRA              ; 0CAE  C2BC0C
        LD HL,(V069A)               ; 0CB1  2A9A06
        PUSH HL                     ; 0CB4  E5
        CALL OPTIONS                ; 0CB5  CDB407
        POP BC                      ; 0CB8  C1
        JP PA_DRV                   ; 0CB9  C3CC0C
PA_EXTRA:
        LD HL,(V069A)               ; 0CBC  2A9A06
        LD A,(HL)                   ; 0CBF  7E
        OR A                        ; 0CC0  B7
        JP Z,PA_DRV                 ; 0CC1  CACC0C
        LD HL,1                     ; 0CC4  210100
        PUSH HL                     ; 0CC7  E5
        CALL ERROR                  ; 0CC8  CDCD25
        POP BC                      ; 0CCB  C1
PA_DRV:
        LD A,(V02E4)                ; 0CCC  3AE402
        CALL C_SXT                  ; 0CCF  CDB72F
        LD (SRCDRV),HL              ; 0CD2  224401
        LD A,(V0314)                ; 0CD5  3A1403
        CALL C_SXT                  ; 0CD8  CDB72F
        LD (DSTDRV),HL              ; 0CDB  224601
        LD HL,00FFh                 ; 0CDE  21FF00
        LD A,L                      ; 0CE1  7D
        LD (ARGFCB),A               ; 0CE2  32DD02      nincs fájlnév: "???????????"
        LD HL,0Ah                   ; 0CE5  210A00
        ADD HL,SP                   ; 0CE8  39
        CALL LDW                    ; 0CE9  CDBC2F
        LD H,0                      ; 0CEC  2600
        LD A,L                      ; 0CEE  7D
        AND 18h                     ; 0CEF  E618
        LD L,A                      ; 0CF1  6F
        CALL C_NOT                  ; 0CF2  CD1F2F
        JP Z,PA_QEND                ; 0CF5  CA2B0D
        LD HL,02E5h                 ; 0CF8  21E502
        LD (V0698),HL               ; 0CFB  229806
        LD HL,0                     ; 0CFE  210000
        LD (V06A0),HL               ; 0D01  22A006
PA_Q1:
        LD HL,(V06A0)               ; 0D04  2AA006
        LD DE,7FF5h                 ; 0D07  11F57F
        CALL C_CMPK                 ; 0D0A  CD642F
        JP C,PA_QEND                ; 0D0D  DA2B0D
        JP PA_Q3                    ; 0D10  C31E0D
PA_Q2:
        LD HL,(V06A0)               ; 0D13  2AA006
        INC HL                      ; 0D16  23
        LD (V06A0),HL               ; 0D17  22A006
        DEC HL                      ; 0D1A  2B
        JP PA_Q1                    ; 0D1B  C3040D
PA_Q3:
        LD HL,(V0698)               ; 0D1E  2A9806
        INC HL                      ; 0D21  23
        LD (V0698),HL               ; 0D22  229806
        DEC HL                      ; 0D25  2B
        LD (HL),3Fh                 ; 0D26  363F
        JP PA_Q2                    ; 0D28  C3130D
PA_QEND:
        LD HL,(OPT_F)               ; 0D2B  2A5201      /F mellett a célnál nem lehet útvonal
        CALL C_NOT                  ; 0D2E  CD1F2F
        JP Z,PA_F1                  ; 0D31  CA410D
        LD HL,0Ch                   ; 0D34  210C00
        ADD HL,SP                   ; 0D37  39
        CALL LDW                    ; 0D38  CDBC2F
        LD H,0                      ; 0D3B  2600
        LD A,L                      ; 0D3D  7D
        AND 1                       ; 0D3E  E601
        LD L,A                      ; 0D40  6F
PA_F1:
        CALL C_BOOL                 ; 0D41  CD032F
        JP Z,PA_UNIT                ; 0D44  CA4F0D
        LD HL,7                     ; 0D47  210700
        PUSH HL                     ; 0D4A  E5
        CALL ERROR                  ; 0D4B  CDCD25
        POP BC                      ; 0D4E  C1
PA_UNIT:
        LD HL,(SRCDRV)              ; 0D4F  2A4401      ugyanaz a fizikai meghajtó?
        PUSH HL                     ; 0D52  E5
        CALL TOUNIT                 ; 0D53  CD2E22
        POP BC                      ; 0D56  C1
        LD (SRCUNIT),HL             ; 0D57  224801
        LD HL,(DSTDRV)              ; 0D5A  2A4601
        PUSH HL                     ; 0D5D  E5
        CALL TOUNIT                 ; 0D5E  CD2E22
        POP BC                      ; 0D61  C1
        LD (DSTUNIT),HL             ; 0D62  224A01
        LD HL,(SRCDRV)              ; 0D65  2A4401
        PUSH HL                     ; 0D68  E5
        CALL TOPHYS                 ; 0D69  CD4322
        POP BC                      ; 0D6C  C1
        PUSH HL                     ; 0D6D  E5
        LD HL,(DSTDRV)              ; 0D6E  2A4601
        PUSH HL                     ; 0D71  E5
        CALL TOPHYS                 ; 0D72  CD4322
        POP BC                      ; 0D75  C1
        CALL C_EQ                   ; 0D76  CD0B2F
        JP Z,PA_RET                 ; 0D79  CA840D
        LD HL,3                     ; 0D7C  210300
        PUSH HL                     ; 0D7F  E5
        CALL ERROR                  ; 0D80  CDCD25
        POP BC                      ; 0D83  C1
PA_RET:
        POP HL                      ; 0D84  E1
        LD (V0698),HL               ; 0D85  229806
        POP HL                      ; 0D88  E1
        LD (V069A),HL               ; 0D89  229A06
        POP HL                      ; 0D8C  E1
        LD (V069C),HL               ; 0D8D  229C06
        POP HL                      ; 0D90  E1
        LD (V069E),HL               ; 0D91  229E06
        POP HL                      ; 0D94  E1
        LD (V06A0),HL               ; 0D95  22A006
        POP BC                      ; 0D98  C1
        POP BC                      ; 0D99  C1
        RET                         ; 0D9A  C9

;---------------------------------------------------------------------------
; A CÉLMEGHAJTÓ SÁVJAI: 80 vagy 40 (DISKIO 8)
;---------------------------------------------------------------------------
GETTRK:
        LD HL,8                     ; 0D9B  210800
        PUSH HL                     ; 0D9E  E5
        LD HL,4                     ; 0D9F  210400
        ADD HL,SP                   ; 0DA2  39
        CALL LDW                    ; 0DA3  CDBC2F
        PUSH HL                     ; 0DA6  E5
        LD HL,0                     ; 0DA7  210000
        PUSH HL                     ; 0DAA  E5
        LD HL,0                     ; 0DAB  210000
        PUSH HL                     ; 0DAE  E5
        LD HL,0                     ; 0DAF  210000
        PUSH HL                     ; 0DB2  E5
        LD HL,0                     ; 0DB3  210000
        PUSH HL                     ; 0DB6  E5
        LD HL,0                     ; 0DB7  210000
        PUSH HL                     ; 0DBA  E5
        LD HL,0                     ; 0DBB  210000
        PUSH HL                     ; 0DBE  E5
        CALL DISKC                  ; 0DBF  CDF429      DISKIO 8: meghajtó vizsgálata
        EX DE,HL                    ; 0DC2  EB
        LD HL,0010h                 ; 0DC3  211000
        ADD HL,SP                   ; 0DC6  39
        LD SP,HL                    ; 0DC7  F9
        EX DE,HL                    ; 0DC8  EB
        LD HL,(IO_HL)               ; 0DC9  2AFF03
        LD A,H                      ; 0DCC  7C
        OR L                        ; 0DCD  B5
        JP Z,GT_40                  ; 0DCE  CADA0D
        LD HL,0050h                 ; 0DD1  215000
        LD (T_TRACKS),HL            ; 0DD4  220306
        JP GT_RET                   ; 0DD7  C3E00D
GT_40:
        LD HL,0028h                 ; 0DDA  212800
        LD (T_TRACKS),HL            ; 0DDD  220306
GT_RET:
        RET                         ; 0DE0  C9

;---------------------------------------------------------------------------
; IGEN/NEM KÉRDÉS. ASKYN(üzenet)
;---------------------------------------------------------------------------
ASKYN:
        DEC SP                      ; 0DE1  3B
AY_1:
        LD HL,3                     ; 0DE2  210300
        ADD HL,SP                   ; 0DE5  39
        CALL LDW                    ; 0DE6  CDBC2F
        PUSH HL                     ; 0DE9  E5
        CALL PRTMSG                 ; 0DEA  CDDA2A
        POP BC                      ; 0DED  C1
        LD HL,0                     ; 0DEE  210000
        ADD HL,SP                   ; 0DF1  39
        PUSH HL                     ; 0DF2  E5
        CALL GETCH                  ; 0DF3  CD432A
        POP DE                      ; 0DF6  D1
        LD A,L                      ; 0DF7  7D
        LD (DE),A                   ; 0DF8  12
        PUSH HL                     ; 0DF9  E5
        CALL ISYN                   ; 0DFA  CDE826
        POP BC                      ; 0DFD  C1
        CALL C_NOT                  ; 0DFE  CD1F2F
        JP NZ,AY_1                  ; 0E01  C2E20D
        LD HL,0                     ; 0E04  210000
        ADD HL,SP                   ; 0E07  39
        CALL LDB                    ; 0E08  CDB62F
        PUSH HL                     ; 0E0B  E5
        CALL ISYES                  ; 0E0C  CD1727
        POP BC                      ; 0E0F  C1
        INC SP                      ; 0E10  33
        RET                         ; 0E11  C9

;---------------------------------------------------------------------------
; Bájt előjel nélkül
;---------------------------------------------------------------------------
UBYTE:
        LD HL,2                     ; 0E12  210200
        ADD HL,SP                   ; 0E15  39
        CALL LDB                    ; 0E16  CDB62F
        LD H,0                      ; 0E19  2600
        RET                         ; 0E1B  C9

;---------------------------------------------------------------------------
; A FORMÁZOTT LEMEZ OLDALAI: az 1. oldalról olvasott szektorfejben 1 áll-e?
;---------------------------------------------------------------------------
CHKSIDE:
        LD HL,6                     ; 0E1C  210600
        PUSH HL                     ; 0E1F  E5
        LD HL,4                     ; 0E20  210400
        ADD HL,SP                   ; 0E23  39
        CALL LDW                    ; 0E24  CDBC2F
        PUSH HL                     ; 0E27  E5
        LD HL,1                     ; 0E28  210100
        PUSH HL                     ; 0E2B  E5
        LD HL,0                     ; 0E2C  210000
        PUSH HL                     ; 0E2F  E5
        LD HL,0                     ; 0E30  210000
        PUSH HL                     ; 0E33  E5
        LD HL,0                     ; 0E34  210000
        PUSH HL                     ; 0E37  E5
        LD HL,1                     ; 0E38  210100
        PUSH HL                     ; 0E3B  E5
        LD HL,SECBUF                ; 0E3C  210304
        PUSH HL                     ; 0E3F  E5
        CALL DISKRETRY              ; 0E40  CD1D21      DISKIO 6: szektorfej olvasása
        EX DE,HL                    ; 0E43  EB
        LD HL,0010h                 ; 0E44  211000
        ADD HL,SP                   ; 0E47  39
        LD SP,HL                    ; 0E48  F9
        EX DE,HL                    ; 0E49  EB
        LD A,H                      ; 0E4A  7C
        OR L                        ; 0E4B  B5
        JP Z,CS_1                   ; 0E4C  CA580E
        LD HL,1                     ; 0E4F  210100
        LD (T_SIDES),HL             ; 0E52  220706
        JP CS_RET                   ; 0E55  C3780E
CS_1:
        LD A,(V0404)                ; 0E58  3A0404
        CALL C_SXT                  ; 0E5B  CDB72F
        PUSH HL                     ; 0E5E  E5
        CALL UBYTE                  ; 0E5F  CD120E
        POP BC                      ; 0E62  C1
        DEC HL                      ; 0E63  2B
        LD A,H                      ; 0E64  7C
        OR L                        ; 0E65  B5
        JP Z,CS_2                   ; 0E66  CA720E
        LD HL,1                     ; 0E69  210100
        LD (T_SIDES),HL             ; 0E6C  220706
        JP CS_RET                   ; 0E6F  C3780E
CS_2:
        LD HL,2                     ; 0E72  210200
        LD (T_SIDES),HL             ; 0E75  220706
CS_RET:
        RET                         ; 0E78  C9

;---------------------------------------------------------------------------
; Új véletlen kötetazonosító (RND_0-RND_3) a bootszektor 47h-4Ah bájtjára
;---------------------------------------------------------------------------
NEWVOLID:
        LD HL,2                     ; 0E79  210200
        ADD HL,SP                   ; 0E7C  39
        CALL LDW                    ; 0E7D  CDBC2F
        LD DE,0047h                 ; 0E80  114700
        ADD HL,DE                   ; 0E83  19
        PUSH HL                     ; 0E84  E5
        LD L,4                      ; 0E85  2E04
        LD H,27h                    ; 0E87  2627
NV_1:
        LD E,H                      ; 0E89  5C
        LD B,0                      ; 0E8A  0600
        LD A,1Ah                    ; 0E8C  3E1A        FISH 1Ah: rendszerváltozó
        PUSH HL                     ; 0E8E  E5
        CALL DOFISH                 ; 0E8F  CD8D28
        POP HL                      ; 0E92  E1
        JP NZ,DIE                   ; 0E93  C2A529
        LD A,D                      ; 0E96  7A
        POP DE                      ; 0E97  D1
        LD (DE),A                   ; 0E98  12
        INC DE                      ; 0E99  13
        PUSH DE                     ; 0E9A  D5
        INC H                       ; 0E9B  24
        DEC L                       ; 0E9C  2D
        JR NZ,NV_1                  ; 0E9D  20EA
        POP DE                      ; 0E9F  D1
        LD HL,0                     ; 0EA0  210000
        RET                         ; 0EA3  C9
        DB 0C9h                     ; 0EA4

;---------------------------------------------------------------------------
; Logikai szektor olvasása. RDSEC(puffer, szektor, meghajtó), FISH 12h
;---------------------------------------------------------------------------
RDSEC:
        LD HL,0012h                 ; 0EA5  211200
        PUSH HL                     ; 0EA8  E5
        LD HL,0                     ; 0EA9  210000
        PUSH HL                     ; 0EAC  E5
        LD HL,8                     ; 0EAD  210800
        ADD HL,SP                   ; 0EB0  39
        CALL LDW                    ; 0EB1  CDBC2F
        PUSH HL                     ; 0EB4  E5
        LD HL,0Ch                   ; 0EB5  210C00
        ADD HL,SP                   ; 0EB8  39
        CALL LDW                    ; 0EB9  CDBC2F
        LD DE,0100h                 ; 0EBC  110001
        ADD HL,DE                   ; 0EBF  19
        PUSH HL                     ; 0EC0  E5
        LD HL,0Ah                   ; 0EC1  210A00
        ADD HL,SP                   ; 0EC4  39
        CALL LDW                    ; 0EC5  CDBC2F
        PUSH HL                     ; 0EC8  E5
        CALL FISHC                  ; 0EC9  CD6428      FISH 12h: abszolút szektorolvasás
        POP BC                      ; 0ECC  C1
        POP BC                      ; 0ECD  C1
        POP BC                      ; 0ECE  C1
        POP BC                      ; 0ECF  C1
        POP BC                      ; 0ED0  C1
        RET                         ; 0ED1  C9

;---------------------------------------------------------------------------
; Logikai szektor írása, FISH 13h
;---------------------------------------------------------------------------
WRSEC:
        LD HL,0013h                 ; 0ED2  211300
        PUSH HL                     ; 0ED5  E5
        LD HL,0                     ; 0ED6  210000
        PUSH HL                     ; 0ED9  E5
        LD HL,8                     ; 0EDA  210800
        ADD HL,SP                   ; 0EDD  39
        CALL LDW                    ; 0EDE  CDBC2F
        PUSH HL                     ; 0EE1  E5
        LD HL,0Ch                   ; 0EE2  210C00
        ADD HL,SP                   ; 0EE5  39
        CALL LDW                    ; 0EE6  CDBC2F
        LD DE,0100h                 ; 0EE9  110001
        ADD HL,DE                   ; 0EEC  19
        PUSH HL                     ; 0EED  E5
        LD HL,0Ah                   ; 0EEE  210A00
        ADD HL,SP                   ; 0EF1  39
        CALL LDW                    ; 0EF2  CDBC2F
        PUSH HL                     ; 0EF5  E5
        CALL FISHC                  ; 0EF6  CD6428      FISH 13h: abszolút szektorírás
        POP BC                      ; 0EF9  C1
        POP BC                      ; 0EFA  C1
        POP BC                      ; 0EFB  C1
        POP BC                      ; 0EFC  C1
        POP BC                      ; 0EFD  C1
        RET                         ; 0EFE  C9

;---------------------------------------------------------------------------
; A CÉL LEMEZPARAMÉTEREI az egység UPB-jéből (a diszk-RAM-ot a 3. lapra lapozva)
; FAh, FBh, FEh és FFh FATID esetén a könyvtárat E5h-val kell feltölteni.
;---------------------------------------------------------------------------
GETUPB:
        LD HL,2                     ; 0EFF  210200
        ADD HL,SP                   ; 0F02  39
        CALL LDW                    ; 0F03  CDBC2F
        LD B,L                      ; 0F06  45
        LD A,16h                    ; 0F07  3E16        FISH 16h: logikai meghajtó -> aktuális egység
        CALL DOFISH                 ; 0F09  CD8D28
        JP NZ,DIE                   ; 0F0C  C2A529
        DI                          ; 0F0F  F3
        LD A,0F0h                   ; 0F10  3EF0
        OUT (02h),A                 ; 0F12  D302
        LD DE,4                     ; 0F14  110400
        ADD HL,DE                   ; 0F17  19
        LD C,(HL)                   ; 0F18  4E
        INC HL                      ; 0F19  23
        LD B,(HL)                   ; 0F1A  46
        INC HL                      ; 0F1B  23
        LD (T_RESERV),BC            ; 0F1C  ED430F06
        LD E,(HL)                   ; 0F20  5E
        INC HL                      ; 0F21  23
        LD (T_NFATS),DE             ; 0F22  ED530B06
        INC HL                      ; 0F26  23
        INC HL                      ; 0F27  23
        LD E,(HL)                   ; 0F28  5E
        INC HL                      ; 0F29  23
        LD (T_FATSEC),DE            ; 0F2A  ED530D06
        LD C,(HL)                   ; 0F2E  4E
        INC HL                      ; 0F2F  23
        LD B,(HL)                   ; 0F30  46
        INC HL                      ; 0F31  23
        LD E,(HL)                   ; 0F32  5E
        INC HL                      ; 0F33  23
        LD D,(HL)                   ; 0F34  56
        INC HL                      ; 0F35  23
        EX DE,HL                    ; 0F36  EB
        OR A                        ; 0F37  B7
        SBC HL,BC                   ; 0F38  ED42
        LD (T_DIRSEC),HL            ; 0F3A  221106
        LD HL,7                     ; 0F3D  210700
        ADD HL,DE                   ; 0F40  19
        LD A,(HL)                   ; 0F41  7E
        CP 0FAh                     ; 0F42  FEFA
        JR Z,GU_OLD                 ; 0F44  280C
        CP 0FBh                     ; 0F46  FEFB
        JR Z,GU_OLD                 ; 0F48  2808
        CP 0FEh                     ; 0F4A  FEFE
        JR Z,GU_OLD                 ; 0F4C  2804
        CP 0FFh                     ; 0F4E  FEFF
        JR NZ,GU_1                  ; 0F50  2006
GU_OLD:
        LD HL,0FFFFh                ; 0F52  21FFFF
        LD (T_OLDDIR),HL            ; 0F55  221306
GU_1:
        LD A,0B0h                   ; 0F58  3EB0
        OUT (02h),A                 ; 0F5A  D302
        EI                          ; 0F5C  FB
        RET                         ; 0F5D  C9
        DB 0C9h                     ; 0F5E

;---------------------------------------------------------------------------
; A BOOTSZEKTOR ÖSSZEÁLLÍTÁSA ÉS KIÍRÁSA. MKBOOT(egységmaszk)
;---------------------------------------------------------------------------
MKBOOT:
        LD HL,(V06AC)               ; 0F5F  2AAC06
        PUSH HL                     ; 0F62  E5
        LD HL,(V06AA)               ; 0F63  2AAA06
        PUSH HL                     ; 0F66  E5
        LD HL,1                     ; 0F67  210100
        LD (T_RESERV),HL            ; 0F6A  220F06
        LD HL,2                     ; 0F6D  210200
        LD (T_NFATS),HL             ; 0F70  220B06
        LD HL,9                     ; 0F73  210900
        LD (T_SECTORS),HL           ; 0F76  220506
        LD HL,(T_TRACKS)            ; 0F79  2A0306
        LD DE,0FFB0h                ; 0F7C  11B0FF
        ADD HL,DE                   ; 0F7F  19
        LD A,H                      ; 0F80  7C
        OR L                        ; 0F81  B5
        JP NZ,MB_40                 ; 0F82  C28E0F
        LD HL,00F8h                 ; 0F85  21F800
        LD (T_FATID),HL             ; 0F88  220906
        JP MB_1                     ; 0F8B  C3940F
MB_40:
        LD HL,00FCh                 ; 0F8E  21FC00      40 sáv: FCh / FDh
        LD (T_FATID),HL             ; 0F91  220906
MB_1:
        LD HL,(T_SIDES)             ; 0F94  2A0706      80 sáv: F8h / F9h
        DEC HL                      ; 0F97  2B
        DEC HL                      ; 0F98  2B
        LD A,H                      ; 0F99  7C
        OR L                        ; 0F9A  B5
        JP NZ,MB_2                  ; 0F9B  C2A60F
        LD HL,(T_FATID)             ; 0F9E  2A0906
        INC HL                      ; 0FA1  23
        LD (T_FATID),HL             ; 0FA2  220906
        DEC HL                      ; 0FA5  2B
MB_2:
        LD HL,(T_TRACKS)            ; 0FA6  2A0306
        LD DE,0FFD8h                ; 0FA9  11D8FF
        ADD HL,DE                   ; 0FAC  19
        CALL C_NOT                  ; 0FAD  CD1F2F
        JP Z,MB_3                   ; 0FB0  CABA0F
        LD HL,(T_SIDES)             ; 0FB3  2A0706
        DEC HL                      ; 0FB6  2B
        CALL C_NOT                  ; 0FB7  CD1F2F
MB_3:
        CALL C_BOOL                 ; 0FBA  CD032F      egyoldalas, 40 sávos: 1 szektor/alapegység, 64 bejegyzés
        JP Z,MB_4                   ; 0FBD  CACF0F
        LD HL,1                     ; 0FC0  210100
        LD (V06A6),HL               ; 0FC3  22A606
        LD HL,0040h                 ; 0FC6  214000
        LD (V06A4),HL               ; 0FC9  22A406
        JP MB_5                     ; 0FCC  C3DB0F
MB_4:
        LD HL,2                     ; 0FCF  210200      minden más: 2 szektor/alapegység, 112 bejegyzés
        LD (V06A6),HL               ; 0FD2  22A606
        LD HL,0070h                 ; 0FD5  217000
        LD (V06A4),HL               ; 0FD8  22A406
MB_5:
        LD HL,(V06A4)               ; 0FDB  2AA406
        EX DE,HL                    ; 0FDE  EB
        LD HL,0010h                 ; 0FDF  211000
        CALL C_DIV                  ; 0FE2  CD0430
        LD (T_DIRSEC),HL            ; 0FE5  221106
        LD HL,(T_SIDES)             ; 0FE8  2A0706
        LD DE,0168h                 ; 0FEB  116801
        CALL C_MUL                  ; 0FEE  CDE32F
        PUSH HL                     ; 0FF1  E5
        LD HL,(T_TRACKS)            ; 0FF2  2A0306
        EX DE,HL                    ; 0FF5  EB
        LD HL,0028h                 ; 0FF6  212800
        CALL C_DIV                  ; 0FF9  CD0430
        POP DE                      ; 0FFC  D1
        CALL C_MUL                  ; 0FFD  CDE32F
        LD (V06A8),HL               ; 1000  22A806
        LD HL,(T_TRACKS)            ; 1003  2A0306
        LD DE,0FFB0h                ; 1006  11B0FF
        ADD HL,DE                   ; 1009  19
        CALL C_NOT                  ; 100A  CD1F2F
        JP Z,MB_6                   ; 100D  CA1810
        LD HL,(T_SIDES)             ; 1010  2A0706
        DEC HL                      ; 1013  2B
        DEC HL                      ; 1014  2B
        CALL C_NOT                  ; 1015  CD1F2F
MB_6:
        CALL C_BOOL                 ; 1018  CD032F
        JP Z,MB_7                   ; 101B  CA2710
        LD HL,3                     ; 101E  210300
        LD (T_FATSEC),HL            ; 1021  220D06
        JP MB_8                     ; 1024  C32D10
MB_7:
        LD HL,2                     ; 1027  210200
        LD (T_FATSEC),HL            ; 102A  220D06
MB_8:
        LD HL,SECBUF                ; 102D  210304      a puffer nullázása
        LD (V06AA),HL               ; 1030  22AA06
        LD HL,0                     ; 1033  210000
        LD (V06A2),HL               ; 1036  22A206
MB_L1:
        LD HL,(V06A2)               ; 1039  2AA206
        LD DE,7E00h                 ; 103C  11007E
        CALL C_CMPK                 ; 103F  CD642F
        JP C,MB_9                   ; 1042  DA6010
        JP MB_L3                    ; 1045  C35310
MB_L2:
        LD HL,(V06A2)               ; 1048  2AA206
        INC HL                      ; 104B  23
        LD (V06A2),HL               ; 104C  22A206
        DEC HL                      ; 104F  2B
        JP MB_L1                    ; 1050  C33910
MB_L3:
        LD HL,(V06AA)               ; 1053  2AAA06
        INC HL                      ; 1056  23
        LD (V06AA),HL               ; 1057  22AA06
        DEC HL                      ; 105A  2B
        LD (HL),0                   ; 105B  3600
        JP MB_L2                    ; 105D  C34810
MB_9:
        LD HL,00EBh                 ; 1060  21EB00      EBh FEh 90h, "VTDOS1.0"
        LD A,L                      ; 1063  7D
        LD (SECBUF),A               ; 1064  320304
        LD HL,00FEh                 ; 1067  21FE00
        LD A,L                      ; 106A  7D
        LD (V0404),A                ; 106B  320404
        LD HL,0090h                 ; 106E  219000
        LD A,L                      ; 1071  7D
        LD (V0405),A                ; 1072  320504
        LD HL,S_VTDOS               ; 1075  21CC26
        LD (V06AC),HL               ; 1078  22AC06
        LD HL,0406h                 ; 107B  210604
        LD (V06AA),HL               ; 107E  22AA06
MB_10:
        LD HL,(V06AC)               ; 1081  2AAC06
        LD A,(HL)                   ; 1084  7E
        OR A                        ; 1085  B7
        JP Z,MB_11                  ; 1086  CAA310
        LD HL,(V06AA)               ; 1089  2AAA06
        INC HL                      ; 108C  23
        LD (V06AA),HL               ; 108D  22AA06
        DEC HL                      ; 1090  2B
        PUSH HL                     ; 1091  E5
        LD HL,(V06AC)               ; 1092  2AAC06
        INC HL                      ; 1095  23
        LD (V06AC),HL               ; 1096  22AC06
        DEC HL                      ; 1099  2B
        CALL LDB                    ; 109A  CDB62F
        POP DE                      ; 109D  D1
        LD A,L                      ; 109E  7D
        LD (DE),A                   ; 109F  12
        JP MB_10                    ; 10A0  C38110
MB_11:
        LD HL,2                     ; 10A3  210200      az UPB mezői
        LD A,L                      ; 10A6  7D
        LD (V040F),A                ; 10A7  320F04
        LD HL,(V06A6)               ; 10AA  2AA606
        LD A,L                      ; 10AD  7D
        LD (V0410),A                ; 10AE  321004
        LD HL,1                     ; 10B1  210100
        LD A,L                      ; 10B4  7D
        LD (V0411),A                ; 10B5  321104
        LD HL,(T_NFATS)             ; 10B8  2A0B06
        LD A,L                      ; 10BB  7D
        LD (V0413),A                ; 10BC  321304
        LD HL,(V06A4)               ; 10BF  2AA406
        LD A,L                      ; 10C2  7D
        LD (V0414),A                ; 10C3  321404
        LD HL,(V06A8)               ; 10C6  2AA806
        LD H,0                      ; 10C9  2600
        LD A,L                      ; 10CB  7D
        LD (V0416),A                ; 10CC  321604
        LD HL,(V06A8)               ; 10CF  2AA806
        EX DE,HL                    ; 10D2  EB
        LD HL,0100h                 ; 10D3  210001
        CALL C_DIV                  ; 10D6  CD0430
        LD A,L                      ; 10D9  7D
        LD (V0417),A                ; 10DA  321704
        LD HL,(T_FATID)             ; 10DD  2A0906
        LD A,L                      ; 10E0  7D
        LD (V0418),A                ; 10E1  321804
        LD HL,(T_FATSEC)            ; 10E4  2A0D06
        LD A,L                      ; 10E7  7D
        LD (V0419),A                ; 10E8  321904
        LD HL,(T_SECTORS)           ; 10EB  2A0506
        LD A,L                      ; 10EE  7D
        LD (V041B),A                ; 10EF  321B04
        LD HL,(T_SIDES)             ; 10F2  2A0706
        LD A,L                      ; 10F5  7D
        LD (V041D),A                ; 10F6  321D04
        LD HL,00C9h                 ; 10F9  21C900
        LD A,L                      ; 10FC  7D
        LD (V0421),A                ; 10FD  322104
        LD HL,S_VOLID               ; 1100  21D526      "VOL_ID"
        LD (V06AC),HL               ; 1103  22AC06
        LD HL,0443h                 ; 1106  214304
        LD (V06AA),HL               ; 1109  22AA06
MB_12:
        LD HL,(V06AC)               ; 110C  2AAC06
        LD A,(HL)                   ; 110F  7E
        OR A                        ; 1110  B7
        JP Z,MB_13                  ; 1111  CA2E11
        LD HL,(V06AA)               ; 1114  2AAA06
        INC HL                      ; 1117  23
        LD (V06AA),HL               ; 1118  22AA06
        DEC HL                      ; 111B  2B
        PUSH HL                     ; 111C  E5
        LD HL,(V06AC)               ; 111D  2AAC06
        INC HL                      ; 1120  23
        LD (V06AC),HL               ; 1121  22AC06
        DEC HL                      ; 1124  2B
        CALL LDB                    ; 1125  CDB62F
        POP DE                      ; 1128  D1
        LD A,L                      ; 1129  7D
        LD (DE),A                   ; 112A  12
        JP MB_12                    ; 112B  C30C11
MB_13:
        LD HL,SECBUF                ; 112E  210304
        PUSH HL                     ; 1131  E5
        CALL NEWVOLID               ; 1132  CD790E
        POP BC                      ; 1135  C1
        LD HL,2                     ; 1136  210200
        PUSH HL                     ; 1139  E5
        LD HL,8                     ; 113A  210800
        ADD HL,SP                   ; 113D  39
        CALL LDW                    ; 113E  CDBC2F
        PUSH HL                     ; 1141  E5
        LD HL,0                     ; 1142  210000
        PUSH HL                     ; 1145  E5
        LD HL,0                     ; 1146  210000
        PUSH HL                     ; 1149  E5
        LD HL,1                     ; 114A  210100
        PUSH HL                     ; 114D  E5
        LD HL,0                     ; 114E  210000
        PUSH HL                     ; 1151  E5
        LD HL,1                     ; 1152  210100
        PUSH HL                     ; 1155  E5
        LD HL,SECBUF                ; 1156  210304
        PUSH HL                     ; 1159  E5
        CALL DISKRETRY              ; 115A  CD1D21      DISKIO 2: szektorírás
        EX DE,HL                    ; 115D  EB
        LD HL,0010h                 ; 115E  211000
        ADD HL,SP                   ; 1161  39
        LD SP,HL                    ; 1162  F9
        EX DE,HL                    ; 1163  EB
        LD A,H                      ; 1164  7C
        OR L                        ; 1165  B5
        JP Z,MB_RET                 ; 1166  CA7111
        LD HL,4                     ; 1169  210400
        PUSH HL                     ; 116C  E5
        CALL ERROR                  ; 116D  CDCD25
        POP BC                      ; 1170  C1
MB_RET:
        POP HL                      ; 1171  E1
        LD (V06AA),HL               ; 1172  22AA06
        POP HL                      ; 1175  E1
        LD (V06AC),HL               ; 1176  22AC06
        RET                         ; 1179  C9

;---------------------------------------------------------------------------
; A CÉLLEMEZ ELŐKÉSZÍTÉSE /F ESETÉN. PREPDST(meghajtó)
; DOS-lemeznél (kérdés után) csak a FAT-okat és a gyökérkönyvtárat törli; más vagy formázatlan lemezt teljesen megformáz.
;---------------------------------------------------------------------------
PREPDST:
        LD HL,(V06BC)               ; 117A  2ABC06
        PUSH HL                     ; 117D  E5
        LD HL,(V06BA)               ; 117E  2ABA06
        PUSH HL                     ; 1181  E5
        LD HL,(V06B8)               ; 1182  2AB806
        PUSH HL                     ; 1185  E5
        LD HL,(V06B6)               ; 1186  2AB606
        PUSH HL                     ; 1189  E5
        LD HL,(V06B4)               ; 118A  2AB406
        PUSH HL                     ; 118D  E5
        LD HL,(V06B2)               ; 118E  2AB206
        PUSH HL                     ; 1191  E5
        LD HL,(V06B0)               ; 1192  2AB006
        PUSH HL                     ; 1195  E5
        LD HL,(V06AE)               ; 1196  2AAE06
        PUSH HL                     ; 1199  E5
        LD HL,0                     ; 119A  210000
        LD (T_OLDDIR),HL            ; 119D  221306
        LD HL,SECBUF                ; 11A0  210304
        PUSH HL                     ; 11A3  E5
        LD HL,0014h                 ; 11A4  211400
        ADD HL,SP                   ; 11A7  39
        CALL LDW                    ; 11A8  CDBC2F
        PUSH HL                     ; 11AB  E5
        CALL GETVOL                 ; 11AC  CDAF22
        POP BC                      ; 11AF  C1
        POP BC                      ; 11B0  C1
        LD (V06B0),HL               ; 11B1  22B006
        LD HL,(V06B0)               ; 11B4  2AB006
        LD A,H                      ; 11B7  7C
        OR L                        ; 11B8  B5
        JP NZ,PR_1                  ; 11B9  C2C511
        LD HL,0FFFFh                ; 11BC  21FFFF
        LD (V06B2),HL               ; 11BF  22B206
        JP PR_2                     ; 11C2  C3CB11
PR_1:
        LD HL,0                     ; 11C5  210000
        LD (V06B2),HL               ; 11C8  22B206
PR_2:
        LD HL,(V06B0)               ; 11CB  2AB006      .NRDY: nincs lemez
        LD DE,0FF53h                ; 11CE  1153FF
        ADD HL,DE                   ; 11D1  19
        CALL C_NOT                  ; 11D2  CD1F2F
        JP Z,PR_3                   ; 11D5  CAE211
        LD HL,(DISKERRNO)           ; 11D8  2A1506
        LD DE,0FF44h                ; 11DB  1144FF
        ADD HL,DE                   ; 11DE  19
        CALL C_NOT                  ; 11DF  CD1F2F
PR_3:
        CALL C_BOOL                 ; 11E2  CD032F
        JP Z,PR_4                   ; 11E5  CAF311
        LD HL,0Dh                   ; 11E8  210D00
        PUSH HL                     ; 11EB  E5
        CALL ERROR                  ; 11EC  CDCD25
        POP BC                      ; 11EF  C1
        JP PR_QUICK                 ; 11F0  C37D12
PR_4:
        LD HL,(V06B0)               ; 11F3  2AB006      .NDOS: idegen formátumú lemez
        LD DE,0FF53h                ; 11F6  1153FF
        ADD HL,DE                   ; 11F9  19
        CALL C_NOT                  ; 11FA  CD1F2F
        JP Z,PR_5                   ; 11FD  CA0A12
        LD HL,(DISKERRNO)           ; 1200  2A1506
        LD DE,0FF4Bh                ; 1203  114BFF
        ADD HL,DE                   ; 1206  19
        CALL C_NOT                  ; 1207  CD1F2F
PR_5:
        CALL C_BOOL                 ; 120A  CD032F
        JP Z,PR_6                   ; 120D  CA1312
        LD HL,(OPT_X)               ; 1210  2A4E01
PR_6:
        CALL C_BOOL                 ; 1213  CD032F
        JP Z,PR_8                   ; 1216  CA3812
        LD HL,(V2EB9)               ; 1219  2AB92E      0Bh: "Target disk is a formatted non-DOS disk"
        PUSH HL                     ; 121C  E5
        CALL PRTMSG                 ; 121D  CDDA2A
        POP BC                      ; 1220  C1
        CALL NEWLINE                ; 1221  CD862A
        LD HL,(V2EBF)               ; 1224  2ABF2E      0Ch: "Are you sure you wish to overwrite it (Y/N)?"
        PUSH HL                     ; 1227  E5
        CALL ASKYN                  ; 1228  CDE10D
        POP BC                      ; 122B  C1
        CALL C_NOT                  ; 122C  CD1F2F
        JP Z,PR_7                   ; 122F  CA3512
        CALL QUIT                   ; 1232  CD5830
PR_7:
        JP PR_QUICK                 ; 1235  C37D12
PR_8:
        LD HL,(V06B0)               ; 1238  2AB006
        CALL C_NOT                  ; 123B  CD1F2F
        JP Z,PR_9                   ; 123E  CA4412
        LD HL,(OPT_X)               ; 1241  2A4E01
PR_9:
        CALL C_BOOL                 ; 1244  CD032F
        JP Z,PR_QUICK               ; 1247  CA7D12
        LD HL,(V2EBB)               ; 124A  2ABB2E      09h: "Target disk is a formatted DOS disk"
        PUSH HL                     ; 124D  E5
        CALL PRTMSG                 ; 124E  CDDA2A
        POP BC                      ; 1251  C1
        LD A,(SECBUF)               ; 1252  3A0304
        OR A                        ; 1255  B7
        JP Z,PR_10                  ; 1256  CA6912
        LD HL,(V2EBD)               ; 1259  2ABD2E      0Ah: ": Volume name is"
        PUSH HL                     ; 125C  E5
        CALL PRTMSG                 ; 125D  CDDA2A
        POP BC                      ; 1260  C1
        LD HL,SECBUF                ; 1261  210304
        PUSH HL                     ; 1264  E5
        CALL PUTS                   ; 1265  CD972A
        POP BC                      ; 1268  C1
PR_10:
        CALL NEWLINE                ; 1269  CD862A
        LD HL,(V2EBF)               ; 126C  2ABF2E      0Ch: "Are you sure you wish to overwrite it (Y/N)?"
        PUSH HL                     ; 126F  E5
        CALL ASKYN                  ; 1270  CDE10D
        POP BC                      ; 1273  C1
        CALL C_NOT                  ; 1274  CD1F2F
        JP Z,PR_QUICK               ; 1277  CA7D12
        CALL QUIT                   ; 127A  CD5830
PR_QUICK:
        LD HL,(V06B2)               ; 127D  2AB206      gyors törlés, ha DOS-lemez
        LD A,H                      ; 1280  7C
        OR L                        ; 1281  B5
        JP Z,PR_FMT                 ; 1282  CACB12
        LD HL,0012h                 ; 1285  211200
        ADD HL,SP                   ; 1288  39
        CALL LDW                    ; 1289  CDBC2F
        PUSH HL                     ; 128C  E5
        CALL GETUPB                 ; 128D  CDFF0E
        POP BC                      ; 1290  C1
        LD HL,0                     ; 1291  210000
        LD (T_FATID),HL             ; 1294  220906
        LD HL,0012h                 ; 1297  211200
        ADD HL,SP                   ; 129A  39
        CALL LDW                    ; 129B  CDBC2F
        PUSH HL                     ; 129E  E5
        LD HL,(T_RESERV)            ; 129F  2A0F06
        PUSH HL                     ; 12A2  E5
        LD HL,SECBUF                ; 12A3  210304
        PUSH HL                     ; 12A6  E5
        CALL RDSEC                  ; 12A7  CDA50E
        POP BC                      ; 12AA  C1
        POP BC                      ; 12AB  C1
        POP BC                      ; 12AC  C1
        LD A,H                      ; 12AD  7C
        OR L                        ; 12AE  B5
        JP Z,PR_11                  ; 12AF  CABA12
        LD HL,5                     ; 12B2  210500
        PUSH HL                     ; 12B5  E5
        CALL ERROR                  ; 12B6  CDCD25
        POP BC                      ; 12B9  C1
PR_11:
        LD A,(SECBUF)               ; 12BA  3A0304
        CALL C_SXT                  ; 12BD  CDB72F
        PUSH HL                     ; 12C0  E5
        CALL UBYTE                  ; 12C1  CD120E
        POP BC                      ; 12C4  C1
        LD (T_FATID),HL             ; 12C5  220906
        JP PR_FAT                   ; 12C8  C3A613
PR_FMT:
        LD HL,(DSTUNIT)             ; 12CB  2A4A01      teljes formázás
        PUSH HL                     ; 12CE  E5
        CALL VALIDDRV               ; 12CF  CD7327
        POP BC                      ; 12D2  C1
        CALL C_NOT                  ; 12D3  CD1F2F
        JP Z,PR_12                  ; 12D6  CAE112
        LD HL,6                     ; 12D9  210600
        PUSH HL                     ; 12DC  E5
        CALL ERROR                  ; 12DD  CDCD25
        POP BC                      ; 12E0  C1
PR_12:
        LD HL,1964h                 ; 12E1  216419
        PUSH HL                     ; 12E4  E5
        CALL SBRK                   ; 12E5  CD6A30
        POP BC                      ; 12E8  C1
        LD (FMTBUF),HL              ; 12E9  220104
        INC HL                      ; 12EC  23
        CALL C_NOT                  ; 12ED  CD1F2F
        JP Z,PR_13                  ; 12F0  CAFB12
        LD HL,0Ch                   ; 12F3  210C00
        PUSH HL                     ; 12F6  E5
        CALL ERROR                  ; 12F7  CDCD25
        POP BC                      ; 12FA  C1
PR_13:
        CALL MKTRACK                ; 12FB  CD5023
        LD HL,(DSTUNIT)             ; 12FE  2A4A01
        DEC HL                      ; 1301  2B
        ADD HL,HL                   ; 1302  29
        LD DE,UNITMASK              ; 1303  110807
        ADD HL,DE                   ; 1306  19
        CALL LDW                    ; 1307  CDBC2F
        LD (V06AE),HL               ; 130A  22AE06
        LD HL,(V06AE)               ; 130D  2AAE06
        PUSH HL                     ; 1310  E5
        CALL GETTRK                 ; 1311  CD9B0D
        POP BC                      ; 1314  C1
        LD HL,(V06AE)               ; 1315  2AAE06
        PUSH HL                     ; 1318  E5
        LD HL,0                     ; 1319  210000
        PUSH HL                     ; 131C  E5
        LD HL,1                     ; 131D  210100
        PUSH HL                     ; 1320  E5
        CALL FMTTRK                 ; 1321  CD1A25
        POP BC                      ; 1324  C1
        POP BC                      ; 1325  C1
        POP BC                      ; 1326  C1
        LD HL,(V06AE)               ; 1327  2AAE06
        PUSH HL                     ; 132A  E5
        LD HL,0                     ; 132B  210000
        PUSH HL                     ; 132E  E5
        LD HL,0                     ; 132F  210000
        PUSH HL                     ; 1332  E5
        CALL FMTTRK                 ; 1333  CD1A25
        POP BC                      ; 1336  C1
        POP BC                      ; 1337  C1
        POP BC                      ; 1338  C1
        LD HL,(V06AE)               ; 1339  2AAE06
        PUSH HL                     ; 133C  E5
        CALL CHKSIDE                ; 133D  CD1C0E
        POP BC                      ; 1340  C1
        LD HL,0                     ; 1341  210000
        LD (V06B4),HL               ; 1344  22B406
PR_L1:
        LD HL,(T_TRACKS)            ; 1347  2A0306
        EX DE,HL                    ; 134A  EB
        LD HL,(V06B4)               ; 134B  2AB406
        CALL C_LT                   ; 134E  CD472F
        JP Z,PR_15                  ; 1351  CA9613
        JP PR_L3                    ; 1354  C36213
PR_L2:
        LD HL,(V06B4)               ; 1357  2AB406
        INC HL                      ; 135A  23
        LD (V06B4),HL               ; 135B  22B406
        DEC HL                      ; 135E  2B
        JP PR_L1                    ; 135F  C34713
PR_L3:
        CALL CHKBRK                 ; 1362  CD3D2A
        LD HL,(V06AE)               ; 1365  2AAE06
        PUSH HL                     ; 1368  E5
        LD HL,(V06B4)               ; 1369  2AB406
        PUSH HL                     ; 136C  E5
        LD HL,0                     ; 136D  210000
        PUSH HL                     ; 1370  E5
        CALL FMTTRK                 ; 1371  CD1A25
        POP BC                      ; 1374  C1
        POP BC                      ; 1375  C1
        POP BC                      ; 1376  C1
        LD HL,(T_SIDES)             ; 1377  2A0706
        DEC HL                      ; 137A  2B
        DEC HL                      ; 137B  2B
        LD A,H                      ; 137C  7C
        OR L                        ; 137D  B5
        JP NZ,PR_14                 ; 137E  C29313
        LD HL,(V06AE)               ; 1381  2AAE06
        PUSH HL                     ; 1384  E5
        LD HL,(V06B4)               ; 1385  2AB406
        PUSH HL                     ; 1388  E5
        LD HL,1                     ; 1389  210100
        PUSH HL                     ; 138C  E5
        CALL FMTTRK                 ; 138D  CD1A25
        POP BC                      ; 1390  C1
        POP BC                      ; 1391  C1
        POP BC                      ; 1392  C1
PR_14:
        JP PR_L2                    ; 1393  C35713
PR_15:
        LD HL,(FMTBUF)              ; 1396  2A0104
        PUSH HL                     ; 1399  E5
        CALL BRK                    ; 139A  CD9430
        POP BC                      ; 139D  C1
        LD HL,(V06AE)               ; 139E  2AAE06
        PUSH HL                     ; 13A1  E5
        CALL MKBOOT                 ; 13A2  CD5F0F
        POP BC                      ; 13A5  C1
PR_FAT:
        LD HL,(T_RESERV)            ; 13A6  2A0F06      üres FAT-ok: FATID, FFh, FFh
        LD (V06BA),HL               ; 13A9  22BA06
        LD HL,SECBUF                ; 13AC  210304
        LD (V06BC),HL               ; 13AF  22BC06
        LD HL,0                     ; 13B2  210000
        LD (V06B6),HL               ; 13B5  22B606
PR_L4:
        LD HL,(V06B6)               ; 13B8  2AB606
        LD DE,7E00h                 ; 13BB  11007E
        CALL C_CMPK                 ; 13BE  CD642F
        JP C,PR_16                  ; 13C1  DADF13
        JP PR_L6                    ; 13C4  C3D213
PR_L5:
        LD HL,(V06B6)               ; 13C7  2AB606
        INC HL                      ; 13CA  23
        LD (V06B6),HL               ; 13CB  22B606
        DEC HL                      ; 13CE  2B
        JP PR_L4                    ; 13CF  C3B813
PR_L6:
        LD HL,(V06BC)               ; 13D2  2ABC06
        INC HL                      ; 13D5  23
        LD (V06BC),HL               ; 13D6  22BC06
        DEC HL                      ; 13D9  2B
        LD (HL),0                   ; 13DA  3600
        JP PR_L5                    ; 13DC  C3C713
PR_16:
        LD HL,0                     ; 13DF  210000
        LD (V06B6),HL               ; 13E2  22B606
PR_L7:
        LD HL,(T_NFATS)             ; 13E5  2A0B06
        EX DE,HL                    ; 13E8  EB
        LD HL,(V06B6)               ; 13E9  2AB606
        CALL C_LT                   ; 13EC  CD472F
        JP Z,PR_DIR                 ; 13EF  CAA814
        JP PR_L9                    ; 13F2  C30014
PR_L8:
        LD HL,(V06B6)               ; 13F5  2AB606
        INC HL                      ; 13F8  23
        LD (V06B6),HL               ; 13F9  22B606
        DEC HL                      ; 13FC  2B
        JP PR_L7                    ; 13FD  C3E513
PR_L9:
        LD HL,(T_FATID)             ; 1400  2A0906
        LD A,L                      ; 1403  7D
        LD (SECBUF),A               ; 1404  320304
        LD HL,00FFh                 ; 1407  21FF00
        LD A,L                      ; 140A  7D
        LD (V0404),A                ; 140B  320404
        LD HL,00FFh                 ; 140E  21FF00
        LD A,L                      ; 1411  7D
        LD (V0405),A                ; 1412  320504
        LD HL,0012h                 ; 1415  211200
        ADD HL,SP                   ; 1418  39
        CALL LDW                    ; 1419  CDBC2F
        PUSH HL                     ; 141C  E5
        LD HL,(V06BA)               ; 141D  2ABA06
        PUSH HL                     ; 1420  E5
        LD HL,SECBUF                ; 1421  210304
        PUSH HL                     ; 1424  E5
        CALL WRSEC                  ; 1425  CDD20E
        POP BC                      ; 1428  C1
        POP BC                      ; 1429  C1
        POP BC                      ; 142A  C1
        LD A,H                      ; 142B  7C
        OR L                        ; 142C  B5
        JP Z,PR_17                  ; 142D  CA3814
        LD HL,4                     ; 1430  210400
        PUSH HL                     ; 1433  E5
        CALL ERROR                  ; 1434  CDCD25
        POP BC                      ; 1437  C1
PR_17:
        LD HL,(V06BA)               ; 1438  2ABA06
        INC HL                      ; 143B  23
        LD (V06BA),HL               ; 143C  22BA06
        DEC HL                      ; 143F  2B
        LD HL,0                     ; 1440  210000
        LD A,L                      ; 1443  7D
        LD (SECBUF),A               ; 1444  320304
        LD HL,0                     ; 1447  210000
        LD A,L                      ; 144A  7D
        LD (V0404),A                ; 144B  320404
        LD HL,0                     ; 144E  210000
        LD A,L                      ; 1451  7D
        LD (V0405),A                ; 1452  320504
        LD HL,0                     ; 1455  210000
        LD (V06B8),HL               ; 1458  22B806
PR_L10:
        LD HL,(T_FATSEC)            ; 145B  2A0D06
        DEC HL                      ; 145E  2B
        EX DE,HL                    ; 145F  EB
        LD HL,(V06B8)               ; 1460  2AB806
        CALL C_LT                   ; 1463  CD472F
        JP Z,PR_19                  ; 1466  CAA514
        JP PR_L12                   ; 1469  C37714
PR_L11:
        LD HL,(V06B8)               ; 146C  2AB806
        INC HL                      ; 146F  23
        LD (V06B8),HL               ; 1470  22B806
        DEC HL                      ; 1473  2B
        JP PR_L10                   ; 1474  C35B14
PR_L12:
        LD HL,0012h                 ; 1477  211200
        ADD HL,SP                   ; 147A  39
        CALL LDW                    ; 147B  CDBC2F
        PUSH HL                     ; 147E  E5
        LD HL,(V06BA)               ; 147F  2ABA06
        PUSH HL                     ; 1482  E5
        LD HL,SECBUF                ; 1483  210304
        PUSH HL                     ; 1486  E5
        CALL WRSEC                  ; 1487  CDD20E
        POP BC                      ; 148A  C1
        POP BC                      ; 148B  C1
        POP BC                      ; 148C  C1
        LD A,H                      ; 148D  7C
        OR L                        ; 148E  B5
        JP Z,PR_18                  ; 148F  CA9A14
        LD HL,4                     ; 1492  210400
        PUSH HL                     ; 1495  E5
        CALL ERROR                  ; 1496  CDCD25
        POP BC                      ; 1499  C1
PR_18:
        LD HL,(V06BA)               ; 149A  2ABA06
        INC HL                      ; 149D  23
        LD (V06BA),HL               ; 149E  22BA06
        DEC HL                      ; 14A1  2B
        JP PR_L11                   ; 14A2  C36C14
PR_19:
        JP PR_L8                    ; 14A5  C3F513
PR_DIR:
        LD HL,(T_OLDDIR)            ; 14A8  2A1306      üres gyökérkönyvtár
        LD A,H                      ; 14AB  7C
        OR L                        ; 14AC  B5
        JP Z,PR_20                  ; 14AD  CAE314
        LD HL,SECBUF                ; 14B0  210304
        LD (V06BC),HL               ; 14B3  22BC06
        LD HL,0                     ; 14B6  210000
        LD (V06B6),HL               ; 14B9  22B606
PR_L13:
        LD HL,(V06B6)               ; 14BC  2AB606
        LD DE,7E00h                 ; 14BF  11007E
        CALL C_CMPK                 ; 14C2  CD642F
        JP C,PR_20                  ; 14C5  DAE314
        JP PR_L15                   ; 14C8  C3D614
PR_L14:
        LD HL,(V06B6)               ; 14CB  2AB606
        INC HL                      ; 14CE  23
        LD (V06B6),HL               ; 14CF  22B606
        DEC HL                      ; 14D2  2B
        JP PR_L13                   ; 14D3  C3BC14
PR_L15:
        LD HL,(V06BC)               ; 14D6  2ABC06
        INC HL                      ; 14D9  23
        LD (V06BC),HL               ; 14DA  22BC06
        DEC HL                      ; 14DD  2B
        LD (HL),0E5h                ; 14DE  36E5
        JP PR_L14                   ; 14E0  C3CB14
PR_20:
        LD HL,0                     ; 14E3  210000
        LD (V06B6),HL               ; 14E6  22B606
PR_L16:
        LD HL,(T_DIRSEC)            ; 14E9  2A1106
        EX DE,HL                    ; 14EC  EB
        LD HL,(V06B6)               ; 14ED  2AB606
        CALL C_LT                   ; 14F0  CD472F
        JP Z,PR_END                 ; 14F3  CA3215
        JP PR_L18                   ; 14F6  C30415
PR_L17:
        LD HL,(V06B6)               ; 14F9  2AB606
        INC HL                      ; 14FC  23
        LD (V06B6),HL               ; 14FD  22B606
        DEC HL                      ; 1500  2B
        JP PR_L16                   ; 1501  C3E914
PR_L18:
        LD HL,0012h                 ; 1504  211200
        ADD HL,SP                   ; 1507  39
        CALL LDW                    ; 1508  CDBC2F
        PUSH HL                     ; 150B  E5
        LD HL,(V06BA)               ; 150C  2ABA06
        PUSH HL                     ; 150F  E5
        LD HL,SECBUF                ; 1510  210304
        PUSH HL                     ; 1513  E5
        CALL WRSEC                  ; 1514  CDD20E
        POP BC                      ; 1517  C1
        POP BC                      ; 1518  C1
        POP BC                      ; 1519  C1
        LD A,H                      ; 151A  7C
        OR L                        ; 151B  B5
        JP Z,PR_21                  ; 151C  CA2715
        LD HL,4                     ; 151F  210400
        PUSH HL                     ; 1522  E5
        CALL ERROR                  ; 1523  CDCD25
        POP BC                      ; 1526  C1
PR_21:
        LD HL,(V06BA)               ; 1527  2ABA06
        INC HL                      ; 152A  23
        LD (V06BA),HL               ; 152B  22BA06
        DEC HL                      ; 152E  2B
        JP PR_L17                   ; 152F  C3F914
PR_END:
        POP HL                      ; 1532  E1
        LD (V06AE),HL               ; 1533  22AE06
        POP HL                      ; 1536  E1
        LD (V06B0),HL               ; 1537  22B006
        POP HL                      ; 153A  E1
        LD (V06B2),HL               ; 153B  22B206
        POP HL                      ; 153E  E1
        LD (V06B4),HL               ; 153F  22B406
        POP HL                      ; 1542  E1
        LD (V06B6),HL               ; 1543  22B606
        POP HL                      ; 1546  E1
        LD (V06B8),HL               ; 1547  22B806
        POP HL                      ; 154A  E1
        LD (V06BA),HL               ; 154B  22BA06
        POP HL                      ; 154E  E1
        LD (V06BC),HL               ; 154F  22BC06
        RET                         ; 1552  C9

;---------------------------------------------------------------------------
; FÁJL OLVASÁSA a teljes szabad memóriába (512 bájtra kerekítve, legfeljebb C000h-ig). Ki: 0ECh, ha vége
;---------------------------------------------------------------------------
READF:
        POP HL                      ; 1553  E1
        POP DE                      ; 1554  D1
        PUSH DE                     ; 1555  D5
        PUSH HL                     ; 1556  E5
        LD BC,(HEAP)                ; 1557  ED4B9130
        LD HL,(0006h)               ; 155B  2A0600
        DEC HL                      ; 155E  2B
        LD A,0C0h                   ; 155F  3EC0
        CP H                        ; 1561  BC
        JR NC,RF_1                  ; 1562  3003
        LD HL,0C000h                ; 1564  2100C0
RF_1:
        SBC HL,BC                   ; 1567  ED42
        LD A,8Ch                    ; 1569  3E8C
        JP C,DIE                    ; 156B  DAA529
        LD L,0                      ; 156E  2E00
        LD A,H                      ; 1570  7C
        AND 0FEh                    ; 1571  E6FE
        LD H,A                      ; 1573  67
        LD A,8Ch                    ; 1574  3E8C
        JP Z,DIE                    ; 1576  CAA529
        PUSH BC                     ; 1579  C5
        POP IX                      ; 157A  DDE1
        LD C,L                      ; 157C  4D
        LD B,H                      ; 157D  44
        LD A,0Fh                    ; 157E  3E0F        FISH 0Fh: olvasás fájlból
        CALL DOFISH                 ; 1580  CD8D28
        CP 0ECh                     ; 1583  FEEC
        JR Z,RF_2                   ; 1585  2804
        OR A                        ; 1587  B7
        JP NZ,DIE                   ; 1588  C2A529
RF_2:
        LD L,A                      ; 158B  6F
        LD H,0                      ; 158C  2600
        LD (IOLEN),BC               ; 158E  ED43A915
        RET                         ; 1592  C9
        DB 0C9h                     ; 1593

;---------------------------------------------------------------------------
; A beolvasott adat kiírása
;---------------------------------------------------------------------------
WRITEF:
        POP HL                      ; 1594  E1
        POP DE                      ; 1595  D1
        PUSH DE                     ; 1596  D5
        PUSH HL                     ; 1597  E5
        LD IX,(HEAP)                ; 1598  DD2A9130
        LD BC,(IOLEN)               ; 159C  ED4BA915
        LD A,10h                    ; 15A0  3E10        FISH 10h: írás fájlba
        CALL DOFISH                 ; 15A2  CD8D28
        RET Z                       ; 15A5  C8
        JP DIE                      ; 15A6  C3A529
IOLEN:
        DB 00h,00h,0C9h             ; 15A9

;---------------------------------------------------------------------------
; ELSŐ BEJEGYZÉS KERESÉSE. FINDFIRST(szint, találat, minta, útvonal)
; szint = 0: útvonalból keres, különben az útvonal helyén álló könyvtár-FCB-ből
;---------------------------------------------------------------------------
FINDFIRST:
        LD HL,(RES1)                ; 15AC  2ABE06
        PUSH HL                     ; 15AF  E5
        LD HL,4                     ; 15B0  210400
        ADD HL,SP                   ; 15B3  39
        CALL LDW                    ; 15B4  CDBC2F
        LD A,H                      ; 15B7  7C
        OR L                        ; 15B8  B5
        JP Z,FF_1                   ; 15B9  CACD15
        LD HL,0Ah                   ; 15BC  210A00
        ADD HL,SP                   ; 15BF  39
        CALL LDW                    ; 15C0  CDBC2F
        PUSH HL                     ; 15C3  E5
        LD HL,WFCB1                 ; 15C4  210D03
        PUSH HL                     ; 15C7  E5
        CALL COPY48                 ; 15C8  CDAA20
        POP BC                      ; 15CB  C1
        POP BC                      ; 15CC  C1
FF_1:
        LD HL,8                     ; 15CD  210800
        ADD HL,SP                   ; 15D0  39
        CALL LDW                    ; 15D1  CDBC2F
        PUSH HL                     ; 15D4  E5
        LD HL,WFCB2                 ; 15D5  213D03
        PUSH HL                     ; 15D8  E5
        CALL COPY48                 ; 15D9  CDAA20
        POP BC                      ; 15DC  C1
        POP BC                      ; 15DD  C1
        LD HL,WFCB3                 ; 15DE  216D03
        PUSH HL                     ; 15E1  E5
        CALL PRTFILE                ; 15E2  CD7720
        POP BC                      ; 15E5  C1
        LD HL,4                     ; 15E6  210400
        ADD HL,SP                   ; 15E9  39
        CALL LDW                    ; 15EA  CDBC2F
        LD A,H                      ; 15ED  7C
        OR L                        ; 15EE  B5
        JP Z,FF_2                   ; 15EF  CA1416
        LD HL,4                     ; 15F2  210400
        PUSH HL                     ; 15F5  E5
        LD HL,WFCB3                 ; 15F6  216D03
        PUSH HL                     ; 15F9  E5
        LD HL,WFCB2                 ; 15FA  213D03
        PUSH HL                     ; 15FD  E5
        LD HL,WFCB1                 ; 15FE  210D03
        PUSH HL                     ; 1601  E5
        LD HL,0                     ; 1602  210000
        PUSH HL                     ; 1605  E5
        CALL FISHC                  ; 1606  CD6428      FISH 04h: első keresése
        POP BC                      ; 1609  C1
        POP BC                      ; 160A  C1
        POP BC                      ; 160B  C1
        POP BC                      ; 160C  C1
        POP BC                      ; 160D  C1
        LD (RES1),HL                ; 160E  22BE06
        JP FF_3                     ; 1611  C33716
FF_2:
        LD HL,4                     ; 1614  210400
        PUSH HL                     ; 1617  E5
        LD HL,WFCB3                 ; 1618  216D03
        PUSH HL                     ; 161B  E5
        LD HL,WFCB2                 ; 161C  213D03
        PUSH HL                     ; 161F  E5
        LD HL,0010h                 ; 1620  211000
        ADD HL,SP                   ; 1623  39
        CALL LDW                    ; 1624  CDBC2F
        PUSH HL                     ; 1627  E5
        LD HL,0                     ; 1628  210000
        PUSH HL                     ; 162B  E5
        CALL FISHC                  ; 162C  CD6428      FISH 04h: első keresése
        POP BC                      ; 162F  C1
        POP BC                      ; 1630  C1
        POP BC                      ; 1631  C1
        POP BC                      ; 1632  C1
        POP BC                      ; 1633  C1
        LD (RES1),HL                ; 1634  22BE06
FF_3:
        LD HL,WFCB3                 ; 1637  216D03
        PUSH HL                     ; 163A  E5
        LD HL,8                     ; 163B  210800
        ADD HL,SP                   ; 163E  39
        CALL LDW                    ; 163F  CDBC2F
        PUSH HL                     ; 1642  E5
        CALL COPY48                 ; 1643  CDAA20
        POP BC                      ; 1646  C1
        POP BC                      ; 1647  C1
        LD HL,WFCB2                 ; 1648  213D03
        PUSH HL                     ; 164B  E5
        LD HL,0Ah                   ; 164C  210A00
        ADD HL,SP                   ; 164F  39
        CALL LDW                    ; 1650  CDBC2F
        PUSH HL                     ; 1653  E5
        CALL COPY48                 ; 1654  CDAA20
        POP BC                      ; 1657  C1
        POP BC                      ; 1658  C1
        LD HL,(RES1)                ; 1659  2ABE06
        EX DE,HL                    ; 165C  EB
        POP HL                      ; 165D  E1
        LD (RES1),HL                ; 165E  22BE06
        EX DE,HL                    ; 1661  EB
        RET                         ; 1662  C9

;---------------------------------------------------------------------------
; KÖVETKEZŐ BEJEGYZÉS. FINDNEXT(találat, minta)
;---------------------------------------------------------------------------
FINDNEXT:
        LD HL,(RES2)                ; 1663  2AC006
        PUSH HL                     ; 1666  E5
        LD HL,6                     ; 1667  210600
        ADD HL,SP                   ; 166A  39
        CALL LDW                    ; 166B  CDBC2F
        PUSH HL                     ; 166E  E5
        LD HL,WFCB1                 ; 166F  210D03
        PUSH HL                     ; 1672  E5
        CALL COPY48                 ; 1673  CDAA20
        POP BC                      ; 1676  C1
        POP BC                      ; 1677  C1
        LD HL,WFCB2                 ; 1678  213D03
        PUSH HL                     ; 167B  E5
        CALL PRTFILE                ; 167C  CD7720
        POP BC                      ; 167F  C1
        LD HL,5                     ; 1680  210500
        PUSH HL                     ; 1683  E5
        LD HL,WFCB2                 ; 1684  213D03
        PUSH HL                     ; 1687  E5
        LD HL,WFCB1                 ; 1688  210D03
        PUSH HL                     ; 168B  E5
        LD HL,0                     ; 168C  210000
        PUSH HL                     ; 168F  E5
        LD HL,0                     ; 1690  210000
        PUSH HL                     ; 1693  E5
        CALL FISHC                  ; 1694  CD6428      FISH 05h: következő keresése
        POP BC                      ; 1697  C1
        POP BC                      ; 1698  C1
        POP BC                      ; 1699  C1
        POP BC                      ; 169A  C1
        POP BC                      ; 169B  C1
        LD (RES2),HL                ; 169C  22C006
        LD HL,WFCB1                 ; 169F  210D03
        PUSH HL                     ; 16A2  E5
        LD HL,8                     ; 16A3  210800
        ADD HL,SP                   ; 16A6  39
        CALL LDW                    ; 16A7  CDBC2F
        PUSH HL                     ; 16AA  E5
        CALL COPY48                 ; 16AB  CDAA20
        POP BC                      ; 16AE  C1
        POP BC                      ; 16AF  C1
        LD HL,WFCB2                 ; 16B0  213D03
        PUSH HL                     ; 16B3  E5
        LD HL,6                     ; 16B4  210600
        ADD HL,SP                   ; 16B7  39
        CALL LDW                    ; 16B8  CDBC2F
        PUSH HL                     ; 16BB  E5
        CALL COPY48                 ; 16BC  CDAA20
        POP BC                      ; 16BF  C1
        POP BC                      ; 16C0  C1
        LD HL,(RES2)                ; 16C1  2AC006
        EX DE,HL                    ; 16C4  EB
        POP HL                      ; 16C5  E1
        LD (RES2),HL                ; 16C6  22C006
        EX DE,HL                    ; 16C9  EB
        RET                         ; 16CA  C9

;---------------------------------------------------------------------------
; NÉV ÁTALAKÍTÁSA "NÉV.KIT" ALAKRA. FMTNAME(cél, FCB-név)
;---------------------------------------------------------------------------
FMTNAME:
        LD HL,(FN_I)                ; 16CB  2AC206
        PUSH HL                     ; 16CE  E5
        LD HL,0                     ; 16CF  210000
        LD (FN_I),HL                ; 16D2  22C206
FN_1:
        LD HL,(FN_I)                ; 16D5  2AC206
        LD DE,7FF5h                 ; 16D8  11F57F
        CALL C_CMPK                 ; 16DB  CD642F
        JP C,FN_7                   ; 16DE  DA6017
        JP FN_3                     ; 16E1  C3EF16
FN_2:
        LD HL,(FN_I)                ; 16E4  2AC206
        INC HL                      ; 16E7  23
        LD (FN_I),HL                ; 16E8  22C206
        DEC HL                      ; 16EB  2B
        JP FN_1                     ; 16EC  C3D516
FN_3:
        LD HL,(FN_I)                ; 16EF  2AC206
        LD DE,0FFF8h                ; 16F2  11F8FF
        ADD HL,DE                   ; 16F5  19
        CALL C_NOT                  ; 16F6  CD1F2F
        JP Z,FN_4                   ; 16F9  CA0D17
        LD HL,6                     ; 16FC  210600
        ADD HL,SP                   ; 16FF  39
        CALL LDW                    ; 1700  CDBC2F
        CALL LDB                    ; 1703  CDB62F
        LD DE,0FFE0h                ; 1706  11E0FF
        ADD HL,DE                   ; 1709  19
        CALL C_BOOL                 ; 170A  CD032F
FN_4:
        CALL C_BOOL                 ; 170D  CD032F
        JP Z,FN_5                   ; 1710  CA2217
        LD HL,4                     ; 1713  210400
        ADD HL,SP                   ; 1716  39
        PUSH HL                     ; 1717  E5
        CALL LDW                    ; 1718  CDBC2F
        INC HL                      ; 171B  23
        CALL STW                    ; 171C  CDC12F
        DEC HL                      ; 171F  2B
        LD (HL),2Eh                 ; 1720  362E
FN_5:
        LD HL,6                     ; 1722  210600
        ADD HL,SP                   ; 1725  39
        CALL LDW                    ; 1726  CDBC2F
        CALL LDB                    ; 1729  CDB62F
        LD DE,0FFE0h                ; 172C  11E0FF
        ADD HL,DE                   ; 172F  19
        LD A,H                      ; 1730  7C
        OR L                        ; 1731  B5
        JP Z,FN_6                   ; 1732  CA5017
        LD HL,4                     ; 1735  210400
        ADD HL,SP                   ; 1738  39
        PUSH HL                     ; 1739  E5
        CALL LDW                    ; 173A  CDBC2F
        INC HL                      ; 173D  23
        CALL STW                    ; 173E  CDC12F
        DEC HL                      ; 1741  2B
        PUSH HL                     ; 1742  E5
        LD HL,8                     ; 1743  210800
        ADD HL,SP                   ; 1746  39
        CALL LDW                    ; 1747  CDBC2F
        CALL LDB                    ; 174A  CDB62F
        POP DE                      ; 174D  D1
        LD A,L                      ; 174E  7D
        LD (DE),A                   ; 174F  12
FN_6:
        LD HL,6                     ; 1750  210600
        ADD HL,SP                   ; 1753  39
        PUSH HL                     ; 1754  E5
        CALL LDW                    ; 1755  CDBC2F
        INC HL                      ; 1758  23
        CALL STW                    ; 1759  CDC12F
        DEC HL                      ; 175C  2B
        JP FN_2                     ; 175D  C3E416
FN_7:
        LD HL,4                     ; 1760  210400
        ADD HL,SP                   ; 1763  39
        CALL LDW                    ; 1764  CDBC2F
        LD (HL),0                   ; 1767  3600
        POP HL                      ; 1769  E1
        LD (FN_I),HL                ; 176A  22C206
        RET                         ; 176D  C9

;---------------------------------------------------------------------------
; " (system,hidden,read only)" kiírása
;---------------------------------------------------------------------------
PRTATTR:
        LD HL,0                     ; 176E  210000
        LD (V06C4),HL               ; 1771  22C406
        LD HL,2                     ; 1774  210200
        ADD HL,SP                   ; 1777  39
        CALL LDW                    ; 1778  CDBC2F
        LD H,0                      ; 177B  2600
        LD A,L                      ; 177D  7D
        AND 4                       ; 177E  E604
        LD L,A                      ; 1780  6F
        LD A,H                      ; 1781  7C
        OR L                        ; 1782  B5
        JP Z,PT_1                   ; 1783  CA9E17
        LD HL,S_LPAR                ; 1786  21DC26
        PUSH HL                     ; 1789  E5
        CALL PUTS                   ; 178A  CD972A
        POP BC                      ; 178D  C1
        LD HL,(V2EC1)               ; 178E  2AC12E      0Dh: "system"
        PUSH HL                     ; 1791  E5
        CALL PRTMSG                 ; 1792  CDDA2A
        POP BC                      ; 1795  C1
        LD HL,(V06C4)               ; 1796  2AC406
        INC HL                      ; 1799  23
        LD (V06C4),HL               ; 179A  22C406
        DEC HL                      ; 179D  2B
PT_1:
        LD HL,2                     ; 179E  210200
        ADD HL,SP                   ; 17A1  39
        CALL LDW                    ; 17A2  CDBC2F
        LD H,0                      ; 17A5  2600
        LD A,L                      ; 17A7  7D
        AND 2                       ; 17A8  E602
        LD L,A                      ; 17AA  6F
        LD A,H                      ; 17AB  7C
        OR L                        ; 17AC  B5
        JP Z,PT_4                   ; 17AD  CADB17
        LD HL,(V06C4)               ; 17B0  2AC406
        LD A,H                      ; 17B3  7C
        OR L                        ; 17B4  B5
        JP Z,PT_2                   ; 17B5  CAC317
        LD HL,S_COMMA               ; 17B8  21DF26
        PUSH HL                     ; 17BB  E5
        CALL PUTS                   ; 17BC  CD972A
        POP BC                      ; 17BF  C1
        JP PT_3                     ; 17C0  C3CB17
PT_2:
        LD HL,S_LPAR                ; 17C3  21DC26
        PUSH HL                     ; 17C6  E5
        CALL PUTS                   ; 17C7  CD972A
        POP BC                      ; 17CA  C1
PT_3:
        LD HL,(V06C4)               ; 17CB  2AC406
        INC HL                      ; 17CE  23
        LD (V06C4),HL               ; 17CF  22C406
        DEC HL                      ; 17D2  2B
        LD HL,(V2EC3)               ; 17D3  2AC32E      0Eh: "hidden"
        PUSH HL                     ; 17D6  E5
        CALL PRTMSG                 ; 17D7  CDDA2A
        POP BC                      ; 17DA  C1
PT_4:
        LD HL,2                     ; 17DB  210200
        ADD HL,SP                   ; 17DE  39
        CALL LDW                    ; 17DF  CDBC2F
        LD H,0                      ; 17E2  2600
        LD A,L                      ; 17E4  7D
        AND 1                       ; 17E5  E601
        LD L,A                      ; 17E7  6F
        LD A,H                      ; 17E8  7C
        OR L                        ; 17E9  B5
        JP Z,PT_7                   ; 17EA  CA1818
        LD HL,(V06C4)               ; 17ED  2AC406
        LD A,H                      ; 17F0  7C
        OR L                        ; 17F1  B5
        JP Z,PT_5                   ; 17F2  CA0018
        LD HL,S_COMMA               ; 17F5  21DF26
        PUSH HL                     ; 17F8  E5
        CALL PUTS                   ; 17F9  CD972A
        POP BC                      ; 17FC  C1
        JP PT_6                     ; 17FD  C30818
PT_5:
        LD HL,S_LPAR                ; 1800  21DC26
        PUSH HL                     ; 1803  E5
        CALL PUTS                   ; 1804  CD972A
        POP BC                      ; 1807  C1
PT_6:
        LD HL,(V06C4)               ; 1808  2AC406
        INC HL                      ; 180B  23
        LD (V06C4),HL               ; 180C  22C406
        DEC HL                      ; 180F  2B
        LD HL,(V2EC5)               ; 1810  2AC52E      0Fh: "read only"
        PUSH HL                     ; 1813  E5
        CALL PRTMSG                 ; 1814  CDDA2A
        POP BC                      ; 1817  C1
PT_7:
        LD HL,(V06C4)               ; 1818  2AC406
        LD A,H                      ; 181B  7C
        OR L                        ; 181C  B5
        JP Z,PT_RET                 ; 181D  CA2818
        LD HL,0029h                 ; 1820  212900
        PUSH HL                     ; 1823  E5
        CALL PUTCH                  ; 1824  CD792A
        POP BC                      ; 1827  C1
PT_RET:
        RET                         ; 1828  C9

;---------------------------------------------------------------------------
; Behúzás, név, attribútumok, figyelmeztetés. PRTLINE(üzenet, attribútum, név, szint)
;---------------------------------------------------------------------------
PRTLINE:
        LD HL,8                     ; 1829  210800
        ADD HL,SP                   ; 182C  39
        CALL LDW                    ; 182D  CDBC2F
        ADD HL,HL                   ; 1830  29
        PUSH HL                     ; 1831  E5
        CALL SPACES                 ; 1832  CDBC2A
        POP BC                      ; 1835  C1
        LD HL,6                     ; 1836  210600
        ADD HL,SP                   ; 1839  39
        CALL LDW                    ; 183A  CDBC2F
        PUSH HL                     ; 183D  E5
        CALL PUTS                   ; 183E  CD972A
        POP BC                      ; 1841  C1
        LD HL,4                     ; 1842  210400
        ADD HL,SP                   ; 1845  39
        CALL LDW                    ; 1846  CDBC2F
        PUSH HL                     ; 1849  E5
        CALL PRTATTR                ; 184A  CD6E17
        POP BC                      ; 184D  C1
        LD HL,2                     ; 184E  210200
        ADD HL,SP                   ; 1851  39
        CALL LDW                    ; 1852  CDBC2F
        LD A,H                      ; 1855  7C
        OR L                        ; 1856  B5
        JP Z,PL_1                   ; 1857  CA6618
        LD HL,2                     ; 185A  210200
        ADD HL,SP                   ; 185D  39
        CALL LDW                    ; 185E  CDBC2F
        PUSH HL                     ; 1861  E5
        CALL PRTMSG                 ; 1862  CDDA2A
        POP BC                      ; 1865  C1
PL_1:
        CALL NEWLINE                ; 1866  CD862A
        RET                         ; 1869  C9

;---------------------------------------------------------------------------
; KÖNYVTÁRNÉV HOZZÁADÁSA A KIÍRT ÚTVONALHOZ; ".." esetén az utolsó elemet levágja
;---------------------------------------------------------------------------
PATHADD:
        LD HL,4                     ; 186A  210400
        ADD HL,SP                   ; 186D  39
        CALL LDW                    ; 186E  CDBC2F
        LD (PA_P),HL                ; 1871  22C606
PD_1:
        LD HL,(PA_P)                ; 1874  2AC606
        LD A,(HL)                   ; 1877  7E
        OR A                        ; 1878  B7
        JP Z,PD_2                   ; 1879  CA8718
        LD HL,(PA_P)                ; 187C  2AC606
        INC HL                      ; 187F  23
        LD (PA_P),HL                ; 1880  22C606
        DEC HL                      ; 1883  2B
        JP PD_1                     ; 1884  C37418
PD_2:
        LD HL,2                     ; 1887  210200
        ADD HL,SP                   ; 188A  39
        CALL LDW                    ; 188B  CDBC2F
        PUSH HL                     ; 188E  E5
        LD HL,S_DOTDOT              ; 188F  21E126
        PUSH HL                     ; 1892  E5
        CALL STREQ                  ; 1893  CDD81F
        POP BC                      ; 1896  C1
        POP BC                      ; 1897  C1
        LD A,H                      ; 1898  7C
        OR L                        ; 1899  B5
        JP Z,PD_7                   ; 189A  CA1319
        LD HL,4                     ; 189D  210400
        ADD HL,SP                   ; 18A0  39
        CALL LDW                    ; 18A1  CDBC2F
        CALL LDB                    ; 18A4  CDB62F
        LD DE,0FFA4h                ; 18A7  11A4FF
        ADD HL,DE                   ; 18AA  19
        CALL C_NOT                  ; 18AB  CD1F2F
        JP Z,PD_3                   ; 18AE  CABF18
        LD HL,4                     ; 18B1  210400
        ADD HL,SP                   ; 18B4  39
        CALL LDW                    ; 18B5  CDBC2F
        INC HL                      ; 18B8  23
        CALL LDB                    ; 18B9  CDB62F
        CALL C_NOT                  ; 18BC  CD1F2F
PD_3:
        CALL C_BOOL                 ; 18BF  CD032F
        CALL C_NOT                  ; 18C2  CD1F2F
        JP Z,PD_6                   ; 18C5  CA1019
        LD HL,(PA_P)                ; 18C8  2AC606
        DEC HL                      ; 18CB  2B
        LD (PA_P),HL                ; 18CC  22C606
PD_4:
        LD HL,(PA_P)                ; 18CF  2AC606
        CALL LDB                    ; 18D2  CDB62F
        LD DE,0FFA4h                ; 18D5  11A4FF
        ADD HL,DE                   ; 18D8  19
        LD A,H                      ; 18D9  7C
        OR L                        ; 18DA  B5
        JP Z,PD_5                   ; 18DB  CAE918
        LD HL,(PA_P)                ; 18DE  2AC606
        DEC HL                      ; 18E1  2B
        LD (PA_P),HL                ; 18E2  22C606
        INC HL                      ; 18E5  23
        JP PD_4                     ; 18E6  C3CF18
PD_5:
        LD HL,(PA_P)                ; 18E9  2AC606
        LD (HL),0                   ; 18EC  3600
        LD HL,4                     ; 18EE  210400
        ADD HL,SP                   ; 18F1  39
        CALL LDW                    ; 18F2  CDBC2F
        CALL LDB                    ; 18F5  CDB62F
        LD A,H                      ; 18F8  7C
        OR L                        ; 18F9  B5
        JP NZ,PD_6                  ; 18FA  C21019
        LD HL,4                     ; 18FD  210400
        ADD HL,SP                   ; 1900  39
        CALL LDW                    ; 1901  CDBC2F
        LD (HL),5Ch                 ; 1904  365C
        LD HL,4                     ; 1906  210400
        ADD HL,SP                   ; 1909  39
        CALL LDW                    ; 190A  CDBC2F
        INC HL                      ; 190D  23
        LD (HL),0                   ; 190E  3600
PD_6:
        JP PD_RET                   ; 1910  C35619
PD_7:
        LD HL,2                     ; 1913  210200
        ADD HL,SP                   ; 1916  39
        CALL LDW                    ; 1917  CDBC2F
        PUSH HL                     ; 191A  E5
        LD HL,S_DOT                 ; 191B  21E226
        PUSH HL                     ; 191E  E5
        CALL STREQ                  ; 191F  CDD81F
        POP BC                      ; 1922  C1
        POP BC                      ; 1923  C1
        CALL C_NOT                  ; 1924  CD1F2F
        JP Z,PD_RET                 ; 1927  CA5619
        LD HL,(PA_P)                ; 192A  2AC606
        DEC HL                      ; 192D  2B
        CALL LDB                    ; 192E  CDB62F
        LD DE,0FFA4h                ; 1931  11A4FF
        ADD HL,DE                   ; 1934  19
        CALL C_BOOL                 ; 1935  CD032F
        JP Z,PD_8                   ; 1938  CA4519
        LD HL,(PA_P)                ; 193B  2AC606
        INC HL                      ; 193E  23
        LD (PA_P),HL                ; 193F  22C606
        DEC HL                      ; 1942  2B
        LD (HL),5Ch                 ; 1943  365C
PD_8:
        LD HL,2                     ; 1945  210200
        ADD HL,SP                   ; 1948  39
        CALL LDW                    ; 1949  CDBC2F
        PUSH HL                     ; 194C  E5
        LD HL,(PA_P)                ; 194D  2AC606
        PUSH HL                     ; 1950  E5
        CALL STRCPY                 ; 1951  CD2B20
        POP BC                      ; 1954  C1
        POP BC                      ; 1955  C1
PD_RET:
        RET                         ; 1956  C9

;---------------------------------------------------------------------------
; A FA MÁSOLÁSA, ÖNMAGÁT HÍVJA. TREE(cél, forrás-FCB, minta vagy útvonal, szint)
; Könyvtáranként kétszer 48 bájtot foglal; az alkönyvtárba akkor lép be, amikor a bejegyzéséhez ér.
;---------------------------------------------------------------------------
TREE:
        PUSH BC                     ; 1957  C5
        PUSH BC                     ; 1958  C5
        LD HL,2                     ; 1959  210200
        ADD HL,SP                   ; 195C  39
        PUSH HL                     ; 195D  E5
        LD HL,0030h                 ; 195E  213000
        PUSH HL                     ; 1961  E5
        CALL SBRK                   ; 1962  CD6A30
        POP BC                      ; 1965  C1
        CALL STW                    ; 1966  CDC12F
        INC HL                      ; 1969  23
        CALL C_NOT                  ; 196A  CD1F2F
        JP Z,TR_1                   ; 196D  CA7819
        LD HL,0Ch                   ; 1970  210C00
        PUSH HL                     ; 1973  E5
        CALL ERROR                  ; 1974  CDCD25
        POP BC                      ; 1977  C1
TR_1:
        LD HL,0                     ; 1978  210000
        ADD HL,SP                   ; 197B  39
        PUSH HL                     ; 197C  E5
        LD HL,0030h                 ; 197D  213000
        PUSH HL                     ; 1980  E5
        CALL SBRK                   ; 1981  CD6A30
        POP BC                      ; 1984  C1
        CALL STW                    ; 1985  CDC12F
        INC HL                      ; 1988  23
        CALL C_NOT                  ; 1989  CD1F2F
        JP Z,TR_2                   ; 198C  CA9719
        LD HL,0Ch                   ; 198F  210C00
        PUSH HL                     ; 1992  E5
        CALL ERROR                  ; 1993  CDCD25
        POP BC                      ; 1996  C1
TR_2:
        LD HL,0Ch                   ; 1997  210C00
        ADD HL,SP                   ; 199A  39
        CALL LDW                    ; 199B  CDBC2F
        LD A,H                      ; 199E  7C
        OR L                        ; 199F  B5
        JP NZ,TR_3                  ; 19A0  C2B519
        LD HL,0                     ; 19A3  210000
        ADD HL,SP                   ; 19A6  39
        PUSH HL                     ; 19A7  E5
        LD HL,8                     ; 19A8  210800
        ADD HL,SP                   ; 19AB  39
        CALL LDW                    ; 19AC  CDBC2F
        CALL STW                    ; 19AF  CDC12F
        JP TR_4                     ; 19B2  C3CA19
TR_3:
        LD HL,6                     ; 19B5  210600
        ADD HL,SP                   ; 19B8  39
        CALL LDW                    ; 19B9  CDBC2F
        PUSH HL                     ; 19BC  E5
        LD HL,2                     ; 19BD  210200
        ADD HL,SP                   ; 19C0  39
        CALL LDW                    ; 19C1  CDBC2F
        PUSH HL                     ; 19C4  E5
        CALL COPY48                 ; 19C5  CDAA20
        POP BC                      ; 19C8  C1
        POP BC                      ; 19C9  C1
TR_4:
        LD HL,0Ah                   ; 19CA  210A00
        ADD HL,SP                   ; 19CD  39
        CALL LDW                    ; 19CE  CDBC2F
        PUSH HL                     ; 19D1  E5
        LD HL,0Ah                   ; 19D2  210A00
        ADD HL,SP                   ; 19D5  39
        CALL LDW                    ; 19D6  CDBC2F
        PUSH HL                     ; 19D9  E5
        LD HL,6                     ; 19DA  210600
        ADD HL,SP                   ; 19DD  39
        CALL LDW                    ; 19DE  CDBC2F
        PUSH HL                     ; 19E1  E5
        LD HL,0012h                 ; 19E2  211200
        ADD HL,SP                   ; 19E5  39
        CALL LDW                    ; 19E6  CDBC2F
        PUSH HL                     ; 19E9  E5
        CALL FINDFIRST              ; 19EA  CDAC15
        POP BC                      ; 19ED  C1
        POP BC                      ; 19EE  C1
        POP BC                      ; 19EF  C1
        POP BC                      ; 19F0  C1
        LD (T_ERR),HL               ; 19F1  22C806
        LD HL,0Ch                   ; 19F4  210C00
        ADD HL,SP                   ; 19F7  39
        CALL LDW                    ; 19F8  CDBC2F
        LD A,H                      ; 19FB  7C
        OR L                        ; 19FC  B5
        JP NZ,TR_NEXT               ; 19FD  C2141A
        LD HL,005Ch                 ; 1A00  215C00
        LD A,L                      ; 1A03  7D
        LD (V025C),A                ; 1A04  325C02
        LD HL,(R_HL)                ; 1A07  2A4001
        PUSH HL                     ; 1A0A  E5
        LD HL,CURPATH1              ; 1A0B  215D02
        PUSH HL                     ; 1A0E  E5
        CALL CPYDRAM                ; 1A0F  CD5920
        POP BC                      ; 1A12  C1
        POP BC                      ; 1A13  C1
TR_NEXT:
        LD HL,(T_ERR)               ; 1A14  2AC806
        LD A,H                      ; 1A17  7C
        OR L                        ; 1A18  B5
        JP NZ,TR_DONE               ; 1A19  C2B51F
        LD HL,2                     ; 1A1C  210200
        ADD HL,SP                   ; 1A1F  39
        CALL LDW                    ; 1A20  CDBC2F
        LD DE,0013h                 ; 1A23  111300
        ADD HL,DE                   ; 1A26  19
        CALL LDB                    ; 1A27  CDB62F
        LD (T_ATTR),HL              ; 1A2A  22CC06
        LD HL,(T_ATTR)              ; 1A2D  2ACC06
        LD H,0                      ; 1A30  2600
        LD A,L                      ; 1A32  7D
        AND 10h                     ; 1A33  E610
        LD L,A                      ; 1A35  6F
        LD A,H                      ; 1A36  7C
        OR L                        ; 1A37  B5
        JP Z,TR_FILE                ; 1A38  CA201C
        LD HL,(OPT_D)               ; 1A3B  2A5001
        LD A,H                      ; 1A3E  7C
        OR L                        ; 1A3F  B5
        JP Z,TR_5                   ; 1A40  CA581A
        LD HL,2                     ; 1A43  210200
        ADD HL,SP                   ; 1A46  39
        CALL LDW                    ; 1A47  CDBC2F
        LD DE,8                     ; 1A4A  110800
        ADD HL,DE                   ; 1A4D  19
        CALL LDB                    ; 1A4E  CDB62F
        LD DE,0FFD2h                ; 1A51  11D2FF
        ADD HL,DE                   ; 1A54  19
        CALL C_BOOL                 ; 1A55  CD032F
TR_5:
        CALL C_BOOL                 ; 1A58  CD032F
        JP Z,TR_21                  ; 1A5B  CA1D1C      "." és ".." kimarad
        LD HL,2                     ; 1A5E  210200
        ADD HL,SP                   ; 1A61  39
        CALL LDW                    ; 1A62  CDBC2F
        LD DE,8                     ; 1A65  110800
        ADD HL,DE                   ; 1A68  19
        PUSH HL                     ; 1A69  E5
        LD HL,T_NAME                ; 1A6A  21D206
        PUSH HL                     ; 1A6D  E5
        CALL FMTNAME                ; 1A6E  CDCB16
        POP BC                      ; 1A71  C1
        POP BC                      ; 1A72  C1
        LD HL,V025C                 ; 1A73  215C02
        PUSH HL                     ; 1A76  E5
        LD HL,T_NAME                ; 1A77  21D206
        PUSH HL                     ; 1A7A  E5
        CALL PATHADD                ; 1A7B  CD6A18
        POP BC                      ; 1A7E  C1
        POP BC                      ; 1A7F  C1
        LD HL,2                     ; 1A80  210200
        ADD HL,SP                   ; 1A83  39
        CALL LDW                    ; 1A84  CDBC2F
        PUSH HL                     ; 1A87  E5
        LD HL,WFCB1                 ; 1A88  210D03
        PUSH HL                     ; 1A8B  E5
        CALL COPY48                 ; 1A8C  CDAA20
        POP BC                      ; 1A8F  C1
        POP BC                      ; 1A90  C1
        LD HL,0Ch                   ; 1A91  210C00
        ADD HL,SP                   ; 1A94  39
        CALL LDW                    ; 1A95  CDBC2F
        LD A,H                      ; 1A98  7C
        OR L                        ; 1A99  B5
        JP Z,TR_6                   ; 1A9A  CAA31A
        LD HL,00FEh                 ; 1A9D  21FE00
        JP TR_7                     ; 1AA0  C3A61A
TR_6:
        LD HL,00FFh                 ; 1AA3  21FF00
TR_7:
        LD A,L                      ; 1AA6  7D
        LD (WFCB1),A                ; 1AA7  320D03
        LD HL,(DSTDRV)              ; 1AAA  2A4601
        LD A,L                      ; 1AAD  7D
        LD (V0314),A                ; 1AAE  321403
        LD HL,0                     ; 1AB1  210000
        ADD HL,SP                   ; 1AB4  39
        CALL LDW                    ; 1AB5  CDBC2F
        PUSH HL                     ; 1AB8  E5
        LD HL,SRCFCB                ; 1AB9  219D03
        PUSH HL                     ; 1ABC  E5
        CALL COPY48                 ; 1ABD  CDAA20
        POP BC                      ; 1AC0  C1
        POP BC                      ; 1AC1  C1
        LD HL,7                     ; 1AC2  210700      a célkönyvtár létrehozása
        PUSH HL                     ; 1AC5  E5
        LD HL,WFCB3                 ; 1AC6  216D03
        PUSH HL                     ; 1AC9  E5
        LD HL,WFCB1                 ; 1ACA  210D03
        PUSH HL                     ; 1ACD  E5
        LD HL,SRCFCB                ; 1ACE  219D03
        PUSH HL                     ; 1AD1  E5
        LD HL,0                     ; 1AD2  210000
        PUSH HL                     ; 1AD5  E5
        CALL FISHC                  ; 1AD6  CD6428      FISH 07h: könyvtár létrehozása
        POP BC                      ; 1AD9  C1
        POP BC                      ; 1ADA  C1
        POP BC                      ; 1ADB  C1
        POP BC                      ; 1ADC  C1
        POP BC                      ; 1ADD  C1
        LD (T_ERR),HL               ; 1ADE  22C806
        LD HL,(T_ERR)               ; 1AE1  2AC806
        LD DE,0FF65h                ; 1AE4  1165FF
        ADD HL,DE                   ; 1AE7  19
        LD A,H                      ; 1AE8  7C
        OR L                        ; 1AE9  B5
        JP NZ,TR_8                  ; 1AEA  C2FC1A
        LD HL,(V2EC7)               ; 1AED  2AC72E      10h: "- File exists on target"
        LD (T_WARN),HL              ; 1AF0  22CA06
        LD HL,0                     ; 1AF3  210000
        LD (T_ERR),HL               ; 1AF6  22C806
        JP TR_9                     ; 1AF9  C3021B
TR_8:
        LD HL,0                     ; 1AFC  210000
        LD (T_WARN),HL              ; 1AFF  22CA06
TR_9:
        LD HL,0Ch                   ; 1B02  210C00
        ADD HL,SP                   ; 1B05  39
        CALL LDW                    ; 1B06  CDBC2F
        PUSH HL                     ; 1B09  E5
        LD HL,V025C                 ; 1B0A  215C02
        PUSH HL                     ; 1B0D  E5
        LD HL,(T_ATTR)              ; 1B0E  2ACC06
        PUSH HL                     ; 1B11  E5
        LD HL,(T_WARN)              ; 1B12  2ACA06
        PUSH HL                     ; 1B15  E5
        CALL PRTLINE                ; 1B16  CD2918
        POP BC                      ; 1B19  C1
        POP BC                      ; 1B1A  C1
        POP BC                      ; 1B1B  C1
        POP BC                      ; 1B1C  C1
        LD HL,(T_ERR)               ; 1B1D  2AC806
        LD A,H                      ; 1B20  7C
        OR L                        ; 1B21  B5
        JP Z,TR_10                  ; 1B22  CA2F1B
        LD HL,(T_ERR)               ; 1B25  2AC806
        LD DE,0FF64h                ; 1B28  1164FF
        ADD HL,DE                   ; 1B2B  19
        CALL C_BOOL                 ; 1B2C  CD032F
TR_10:
        CALL C_BOOL                 ; 1B2F  CD032F      a már létező könyvtár (.DIRX) nem hiba
        JP Z,TR_11                  ; 1B32  CA3D1B
        LD HL,(T_ERR)               ; 1B35  2AC806
        PUSH HL                     ; 1B38  E5
        CALL EXIT                   ; 1B39  CDB525
        POP BC                      ; 1B3C  C1
TR_11:
        LD HL,(T_WARN)              ; 1B3D  2ACA06
        CALL C_NOT                  ; 1B40  CD1F2F
        JP Z,TR_20                  ; 1B43  CA101C
        LD HL,(OPT_T)               ; 1B46  2A5601      /T nélkül a könyvtár dátuma is a régi
        CALL C_NOT                  ; 1B49  CD1F2F
        JP Z,TR_15                  ; 1B4C  CA941B
        LD HL,0                     ; 1B4F  210000
        LD (T_I),HL                 ; 1B52  22D006
TR_12:
        LD HL,(T_I)                 ; 1B55  2AD006
        LD DE,7FFCh                 ; 1B58  11FC7F
        CALL C_CMPK                 ; 1B5B  CD642F
        JP C,TR_15                  ; 1B5E  DA941B
        JP TR_14                    ; 1B61  C36F1B
TR_13:
        LD HL,(T_I)                 ; 1B64  2AD006
        INC HL                      ; 1B67  23
        LD (T_I),HL                 ; 1B68  22D006
        DEC HL                      ; 1B6B  2B
        JP TR_12                    ; 1B6C  C3551B
TR_14:
        LD HL,(T_I)                 ; 1B6F  2AD006
        LD DE,001Eh                 ; 1B72  111E00
        ADD HL,DE                   ; 1B75  19
        LD DE,WFCB3                 ; 1B76  116D03
        ADD HL,DE                   ; 1B79  19
        PUSH HL                     ; 1B7A  E5
        LD HL,(T_I)                 ; 1B7B  2AD006
        LD DE,001Eh                 ; 1B7E  111E00
        ADD HL,DE                   ; 1B81  19
        EX DE,HL                    ; 1B82  EB
        LD HL,4                     ; 1B83  210400
        ADD HL,SP                   ; 1B86  39
        CALL LDW                    ; 1B87  CDBC2F
        ADD HL,DE                   ; 1B8A  19
        CALL LDB                    ; 1B8B  CDB62F
        POP DE                      ; 1B8E  D1
        LD A,L                      ; 1B8F  7D
        LD (DE),A                   ; 1B90  12
        JP TR_13                    ; 1B91  C3641B
TR_15:
        LD HL,(T_ATTR)              ; 1B94  2ACC06
        LD A,L                      ; 1B97  7D
        LD (V0380),A                ; 1B98  328003
        LD HL,0Bh                   ; 1B9B  210B00
        PUSH HL                     ; 1B9E  E5
        LD HL,0                     ; 1B9F  210000
        PUSH HL                     ; 1BA2  E5
        LD HL,WFCB3                 ; 1BA3  216D03
        PUSH HL                     ; 1BA6  E5
        LD HL,WFCB1                 ; 1BA7  210D03
        PUSH HL                     ; 1BAA  E5
        LD HL,0                     ; 1BAB  210000
        PUSH HL                     ; 1BAE  E5
        CALL FISHX                  ; 1BAF  CD0D28      FISH 0Bh: attribútumok és dátum beírása
        POP BC                      ; 1BB2  C1
        POP BC                      ; 1BB3  C1
        POP BC                      ; 1BB4  C1
        POP BC                      ; 1BB5  C1
        POP BC                      ; 1BB6  C1
        LD HL,0                     ; 1BB7  210000
        LD (T_I),HL                 ; 1BBA  22D006
TR_16:
        LD HL,(T_I)                 ; 1BBD  2AD006      "???????????" minta
        LD DE,7FF5h                 ; 1BC0  11F57F
        CALL C_CMPK                 ; 1BC3  CD642F
        JP C,TR_19                  ; 1BC6  DAEC1B
        JP TR_18                    ; 1BC9  C3D71B
TR_17:
        LD HL,(T_I)                 ; 1BCC  2AD006
        INC HL                      ; 1BCF  23
        LD (T_I),HL                 ; 1BD0  22D006
        DEC HL                      ; 1BD3  2B
        JP TR_16                    ; 1BD4  C3BD1B
TR_18:
        LD HL,(T_I)                 ; 1BD7  2AD006
        LD DE,8                     ; 1BDA  110800
        ADD HL,DE                   ; 1BDD  19
        EX DE,HL                    ; 1BDE  EB
        LD HL,2                     ; 1BDF  210200
        ADD HL,SP                   ; 1BE2  39
        CALL LDW                    ; 1BE3  CDBC2F
        ADD HL,DE                   ; 1BE6  19
        LD (HL),3Fh                 ; 1BE7  363F
        JP TR_17                    ; 1BE9  C3CC1B
TR_19:
        LD HL,0Ch                   ; 1BEC  210C00
        ADD HL,SP                   ; 1BEF  39
        CALL LDW                    ; 1BF0  CDBC2F
        INC HL                      ; 1BF3  23
        PUSH HL                     ; 1BF4  E5
        LD HL,0Ah                   ; 1BF5  210A00
        ADD HL,SP                   ; 1BF8  39
        CALL LDW                    ; 1BF9  CDBC2F
        PUSH HL                     ; 1BFC  E5
        LD HL,6                     ; 1BFD  210600
        ADD HL,SP                   ; 1C00  39
        CALL LDW                    ; 1C01  CDBC2F
        PUSH HL                     ; 1C04  E5
        LD HL,WFCB1                 ; 1C05  210D03
        PUSH HL                     ; 1C08  E5
        CALL TREE                   ; 1C09  CD5719
        POP BC                      ; 1C0C  C1
        POP BC                      ; 1C0D  C1
        POP BC                      ; 1C0E  C1
        POP BC                      ; 1C0F  C1
TR_20:
        LD HL,V025C                 ; 1C10  215C02
        PUSH HL                     ; 1C13  E5
        LD HL,S_DOTDOT              ; 1C14  21E126
        PUSH HL                     ; 1C17  E5
        CALL PATHADD                ; 1C18  CD6A18
        POP BC                      ; 1C1B  C1
        POP BC                      ; 1C1C  C1
TR_21:
        JP TR_ADV                   ; 1C1D  C3401F
TR_FILE:
        LD HL,(OPT_M)               ; 1C20  2A5401      /M: csak ha az archív bit 1
        CALL C_NOT                  ; 1C23  CD1F2F
        JP NZ,TR_22                 ; 1C26  C2321C
        LD HL,(T_ATTR)              ; 1C29  2ACC06
        LD H,0                      ; 1C2C  2600
        LD A,L                      ; 1C2E  7D
        AND 20h                     ; 1C2F  E620
        LD L,A                      ; 1C31  6F
TR_22:
        CALL C_BOOL                 ; 1C32  CD032F
        JP Z,TR_ADV                 ; 1C35  CA401F
        LD HL,2                     ; 1C38  210200
        ADD HL,SP                   ; 1C3B  39
        CALL LDW                    ; 1C3C  CDBC2F
        LD DE,8                     ; 1C3F  110800
        ADD HL,DE                   ; 1C42  19
        PUSH HL                     ; 1C43  E5
        LD HL,T_NAME                ; 1C44  21D206
        PUSH HL                     ; 1C47  E5
        CALL FMTNAME                ; 1C48  CDCB16
        POP BC                      ; 1C4B  C1
        POP BC                      ; 1C4C  C1
        LD HL,2                     ; 1C4D  210200
        ADD HL,SP                   ; 1C50  39
        CALL LDW                    ; 1C51  CDBC2F
        PUSH HL                     ; 1C54  E5
        LD HL,WFCB1                 ; 1C55  210D03
        PUSH HL                     ; 1C58  E5
        CALL COPY48                 ; 1C59  CDAA20
        POP BC                      ; 1C5C  C1
        POP BC                      ; 1C5D  C1
        LD HL,0Ch                   ; 1C5E  210C00
        ADD HL,SP                   ; 1C61  39
        CALL LDW                    ; 1C62  CDBC2F
        LD A,H                      ; 1C65  7C
        OR L                        ; 1C66  B5
        JP Z,TR_23                  ; 1C67  CA701C
        LD HL,00FEh                 ; 1C6A  21FE00
        JP TR_24                    ; 1C6D  C3731C
TR_23:
        LD HL,00FFh                 ; 1C70  21FF00
TR_24:
        LD A,L                      ; 1C73  7D
        LD (WFCB1),A                ; 1C74  320D03
        LD HL,(DSTDRV)              ; 1C77  2A4601
        LD A,L                      ; 1C7A  7D
        LD (V0314),A                ; 1C7B  321403
        LD HL,2                     ; 1C7E  210200
        ADD HL,SP                   ; 1C81  39
        CALL LDW                    ; 1C82  CDBC2F
        PUSH HL                     ; 1C85  E5
        LD HL,SRCFCB                ; 1C86  219D03
        PUSH HL                     ; 1C89  E5
        CALL COPY48                 ; 1C8A  CDAA20
        POP BC                      ; 1C8D  C1
        POP BC                      ; 1C8E  C1
        LD HL,8                     ; 1C8F  210800
        ADD HL,SP                   ; 1C92  39          a forrásfájl megnyitása és az első olvasás
        CALL LDW                    ; 1C93  CDBC2F
        PUSH HL                     ; 1C96  E5
        LD HL,WFCB4                 ; 1C97  21CD03
        PUSH HL                     ; 1C9A  E5
        CALL COPY48                 ; 1C9B  CDAA20
        POP BC                      ; 1C9E  C1
        POP BC                      ; 1C9F  C1
        LD HL,0Ch                   ; 1CA0  210C00
        PUSH HL                     ; 1CA3  E5
        LD HL,0                     ; 1CA4  210000
        PUSH HL                     ; 1CA7  E5
        LD HL,SRCFCB                ; 1CA8  219D03
        PUSH HL                     ; 1CAB  E5
        LD HL,WFCB4                 ; 1CAC  21CD03
        PUSH HL                     ; 1CAF  E5
        LD HL,0                     ; 1CB0  210000
        PUSH HL                     ; 1CB3  E5
        CALL FISHX                  ; 1CB4  CD0D28      FISH 0Ch: megnyitás
        POP BC                      ; 1CB7  C1
        POP BC                      ; 1CB8  C1
        POP BC                      ; 1CB9  C1
        POP BC                      ; 1CBA  C1
        POP BC                      ; 1CBB  C1
        LD HL,SRCFCB                ; 1CBC  219D03
        PUSH HL                     ; 1CBF  E5
        CALL READF                  ; 1CC0  CD5315
        POP BC                      ; 1CC3  C1
        LD (T_EOF),HL               ; 1CC4  22CE06
        LD HL,0                     ; 1CC7  210000
        ADD HL,SP                   ; 1CCA  39
        CALL LDW                    ; 1CCB  CDBC2F
        PUSH HL                     ; 1CCE  E5
        LD HL,WFCB4                 ; 1CCF  21CD03
        PUSH HL                     ; 1CD2  E5
        CALL COPY48                 ; 1CD3  CDAA20
        POP BC                      ; 1CD6  C1
        POP BC                      ; 1CD7  C1
        LD HL,6                     ; 1CD8  210600      a célfájl létrehozása (a régit felülírja)
        PUSH HL                     ; 1CDB  E5
        LD HL,WFCB3                 ; 1CDC  216D03
        PUSH HL                     ; 1CDF  E5
        LD HL,WFCB1                 ; 1CE0  210D03
        PUSH HL                     ; 1CE3  E5
        LD HL,WFCB4                 ; 1CE4  21CD03
        PUSH HL                     ; 1CE7  E5
        LD HL,0                     ; 1CE8  210000
        PUSH HL                     ; 1CEB  E5
        CALL FISHC                  ; 1CEC  CD6428      FISH 06h: fájl létrehozása
        POP BC                      ; 1CEF  C1
        POP BC                      ; 1CF0  C1
        POP BC                      ; 1CF1  C1
        POP BC                      ; 1CF2  C1
        POP BC                      ; 1CF3  C1
        LD (T_ERR),HL               ; 1CF4  22C806
        LD HL,(T_ERR)               ; 1CF7  2AC806
        JP TR_SW                    ; 1CFA  C3361D
TR_RO:
        LD HL,(V2ECD)               ; 1CFD  2ACD2E      13h: "- Read only file exists on target"
        LD (T_WARN),HL              ; 1D00  22CA06
        LD HL,0                     ; 1D03  210000
        LD (T_ERR),HL               ; 1D06  22C806
        JP TR_25                    ; 1D09  C34A1D
TR_DIRX:
        LD HL,(V2EC9)               ; 1D0C  2AC92E      11h: "- Directory exists on target"
        LD (T_WARN),HL              ; 1D0F  22CA06
        LD HL,0                     ; 1D12  210000
        LD (T_ERR),HL               ; 1D15  22C806
        JP TR_25                    ; 1D18  C34A1D
TR_SYSX:
        LD HL,(V2ECB)               ; 1D1B  2ACB2E      12h: "- System file exists on target"
        LD (T_WARN),HL              ; 1D1E  22CA06
        LD HL,0                     ; 1D21  210000
        LD (T_ERR),HL               ; 1D24  22C806
        JP TR_25                    ; 1D27  C34A1D
TR_NOWARN:
        LD HL,0                     ; 1D2A  210000
        LD (T_WARN),HL              ; 1D2D  22CA06
        JP TR_25                    ; 1D30  C34A1D
        DB 0C3h,"J",1Dh             ; 1D33
TR_SW:
        CALL C_SWITCH               ; 1D36  CDC92F
        DW TR_RO                    ; 1D39
        DW 009Ah                    ; 1D3B
        DW TR_DIRX                  ; 1D3D
        DW 009Ch                    ; 1D3F
        DW TR_SYSX                  ; 1D41
        DW 009Dh                    ; 1D43
        DW 0000h                    ; 1D45
TR_DEF:
        JP TR_NOWARN                ; 1D47  C32A1D
TR_25:
        LD HL,0Ch                   ; 1D4A  210C00
        ADD HL,SP                   ; 1D4D  39
        CALL LDW                    ; 1D4E  CDBC2F
        PUSH HL                     ; 1D51  E5
        LD HL,T_NAME                ; 1D52  21D206
        PUSH HL                     ; 1D55  E5
        LD HL,(T_ATTR)              ; 1D56  2ACC06
        PUSH HL                     ; 1D59  E5
        LD HL,(T_WARN)              ; 1D5A  2ACA06
        PUSH HL                     ; 1D5D  E5
        CALL PRTLINE                ; 1D5E  CD2918
        POP BC                      ; 1D61  C1
        POP BC                      ; 1D62  C1
        POP BC                      ; 1D63  C1
        POP BC                      ; 1D64  C1
        LD HL,(T_ERR)               ; 1D65  2AC806
        LD A,H                      ; 1D68  7C
        OR L                        ; 1D69  B5
        JP Z,TR_26                  ; 1D6A  CA751D
        LD HL,(T_ERR)               ; 1D6D  2AC806
        PUSH HL                     ; 1D70  E5
        CALL EXIT                   ; 1D71  CDB525
        POP BC                      ; 1D74  C1
TR_26:
        LD HL,(T_WARN)              ; 1D75  2ACA06      figyelmeztetésnél a fájl kimarad
        CALL C_NOT                  ; 1D78  CD1F2F
        JP Z,TR_ADV                 ; 1D7B  CA401F
        LD HL,0FFFFh                ; 1D7E  21FFFF
        LD (TGTOPEN),HL             ; 1D81  224C01
        LD HL,0Ch                   ; 1D84  210C00
        PUSH HL                     ; 1D87  E5
        LD HL,0                     ; 1D88  210000
        PUSH HL                     ; 1D8B  E5
        LD HL,WFCB3                 ; 1D8C  216D03
        PUSH HL                     ; 1D8F  E5
        LD HL,WFCB1                 ; 1D90  210D03
        PUSH HL                     ; 1D93  E5
        LD HL,0                     ; 1D94  210000
        PUSH HL                     ; 1D97  E5
        CALL FISHX                  ; 1D98  CD0D28      FISH 0Ch: megnyitás
        POP BC                      ; 1D9B  C1
        POP BC                      ; 1D9C  C1
        POP BC                      ; 1D9D  C1
        POP BC                      ; 1D9E  C1
        POP BC                      ; 1D9F  C1
        CALL FLUSH                  ; 1DA0  CD5822
TR_COPY:
        LD HL,WFCB3                 ; 1DA3  216D03
        PUSH HL                     ; 1DA6  E5
        CALL WRITEF                 ; 1DA7  CD9415
        POP BC                      ; 1DAA  C1
        LD HL,(T_EOF)               ; 1DAB  2ACE06
        LD A,H                      ; 1DAE  7C
        OR L                        ; 1DAF  B5
        JP Z,TR_27                  ; 1DB0  CAB61D
        JP TR_CLOSE                 ; 1DB3  C3C41D
TR_27:
        LD HL,SRCFCB                ; 1DB6  219D03
        PUSH HL                     ; 1DB9  E5
        CALL READF                  ; 1DBA  CD5315
        POP BC                      ; 1DBD  C1
        LD (T_EOF),HL               ; 1DBE  22CE06
        JP TR_COPY                  ; 1DC1  C3A31D
TR_CLOSE:
        LD HL,0Dh                   ; 1DC4  210D00
        PUSH HL                     ; 1DC7  E5
        LD HL,0                     ; 1DC8  210000
        PUSH HL                     ; 1DCB  E5
        LD HL,WFCB3                 ; 1DCC  216D03
        PUSH HL                     ; 1DCF  E5
        LD HL,0                     ; 1DD0  210000
        PUSH HL                     ; 1DD3  E5
        LD HL,0                     ; 1DD4  210000
        PUSH HL                     ; 1DD7  E5
        CALL FISHX                  ; 1DD8  CD0D28      FISH 0Dh: lezárás
        POP BC                      ; 1DDB  C1
        POP BC                      ; 1DDC  C1
        POP BC                      ; 1DDD  C1
        POP BC                      ; 1DDE  C1
        POP BC                      ; 1DDF  C1
        LD HL,0                     ; 1DE0  210000
        LD (TGTOPEN),HL             ; 1DE3  224C01
        LD HL,(OPT_T)               ; 1DE6  2A5601
        LD A,H                      ; 1DE9  7C
        OR L                        ; 1DEA  B5
        JP Z,TR_32                  ; 1DEB  CA2E1E
        LD HL,0                     ; 1DEE  210000
        LD (T_I),HL                 ; 1DF1  22D006
TR_28:
        LD HL,(T_I)                 ; 1DF4  2AD006
        LD DE,7FFCh                 ; 1DF7  11FC7F
        CALL C_CMPK                 ; 1DFA  CD642F
        JP C,TR_31                  ; 1DFD  DA2B1E
        JP TR_30                    ; 1E00  C30E1E
TR_29:
        LD HL,(T_I)                 ; 1E03  2AD006
        INC HL                      ; 1E06  23
        LD (T_I),HL                 ; 1E07  22D006
        DEC HL                      ; 1E0A  2B
        JP TR_28                    ; 1E0B  C3F41D
TR_30:
        LD HL,(T_I)                 ; 1E0E  2AD006
        ADD HL,HL                   ; 1E11  29
        LD DE,V06E6                 ; 1E12  11E606
        ADD HL,DE                   ; 1E15  19
        PUSH HL                     ; 1E16  E5
        LD HL,(T_I)                 ; 1E17  2AD006
        LD DE,001Bh                 ; 1E1A  111B00
        ADD HL,DE                   ; 1E1D  19
        LD DE,WFCB3                 ; 1E1E  116D03
        ADD HL,DE                   ; 1E21  19
        CALL LDB                    ; 1E22  CDB62F
        CALL STW                    ; 1E25  CDC12F
        JP TR_29                    ; 1E28  C3031E
TR_31:
        JP TR_36                    ; 1E2B  C36B1E
TR_32:
        LD HL,0                     ; 1E2E  210000
        LD (T_I),HL                 ; 1E31  22D006
TR_33:
        LD HL,(T_I)                 ; 1E34  2AD006
        LD DE,7FFCh                 ; 1E37  11FC7F
        CALL C_CMPK                 ; 1E3A  CD642F
        JP C,TR_36                  ; 1E3D  DA6B1E
        JP TR_35                    ; 1E40  C34E1E
TR_34:
        LD HL,(T_I)                 ; 1E43  2AD006
        INC HL                      ; 1E46  23
        LD (T_I),HL                 ; 1E47  22D006
        DEC HL                      ; 1E4A  2B
        JP TR_33                    ; 1E4B  C3341E
TR_35:
        LD HL,(T_I)                 ; 1E4E  2AD006
        ADD HL,HL                   ; 1E51  29
        LD DE,V06E6                 ; 1E52  11E606
        ADD HL,DE                   ; 1E55  19
        PUSH HL                     ; 1E56  E5
        LD HL,(T_I)                 ; 1E57  2AD006
        LD DE,001Bh                 ; 1E5A  111B00
        ADD HL,DE                   ; 1E5D  19
        LD DE,SRCFCB                ; 1E5E  119D03
        ADD HL,DE                   ; 1E61  19
        CALL LDB                    ; 1E62  CDB62F
        CALL STW                    ; 1E65  CDC12F
        JP TR_34                    ; 1E68  C3431E
TR_36:
        LD HL,038Bh                 ; 1E6B  218B03      dátum, idő és attribútumok a célra
        LD (V06EE),HL               ; 1E6E  22EE06
        LD HL,(V06EE)               ; 1E71  2AEE06
        INC HL                      ; 1E74  23
        LD (V06EE),HL               ; 1E75  22EE06
        DEC HL                      ; 1E78  2B
        PUSH HL                     ; 1E79  E5
        LD HL,(V06EA)               ; 1E7A  2AEA06
        POP DE                      ; 1E7D  D1
        LD A,L                      ; 1E7E  7D
        LD (DE),A                   ; 1E7F  12
        LD HL,(V06EE)               ; 1E80  2AEE06
        INC HL                      ; 1E83  23
        LD (V06EE),HL               ; 1E84  22EE06
        DEC HL                      ; 1E87  2B
        PUSH HL                     ; 1E88  E5
        LD HL,(V06EC)               ; 1E89  2AEC06
        POP DE                      ; 1E8C  D1
        LD A,L                      ; 1E8D  7D
        LD (DE),A                   ; 1E8E  12
        LD HL,(V06EE)               ; 1E8F  2AEE06
        INC HL                      ; 1E92  23
        LD (V06EE),HL               ; 1E93  22EE06
        DEC HL                      ; 1E96  2B
        PUSH HL                     ; 1E97  E5
        LD HL,(V06E6)               ; 1E98  2AE606
        POP DE                      ; 1E9B  D1
        LD A,L                      ; 1E9C  7D
        LD (DE),A                   ; 1E9D  12
        LD HL,(V06EE)               ; 1E9E  2AEE06
        INC HL                      ; 1EA1  23
        LD (V06EE),HL               ; 1EA2  22EE06
        DEC HL                      ; 1EA5  2B
        PUSH HL                     ; 1EA6  E5
        LD HL,(V06E8)               ; 1EA7  2AE806
        POP DE                      ; 1EAA  D1
        LD A,L                      ; 1EAB  7D
        LD (DE),A                   ; 1EAC  12
        LD HL,(T_ATTR)              ; 1EAD  2ACC06
        LD A,L                      ; 1EB0  7D
        OR 20h                      ; 1EB1  F620        az archív bit a célon mindig 1
        LD L,A                      ; 1EB3  6F
        LD A,L                      ; 1EB4  7D
        LD (V0380),A                ; 1EB5  328003
        LD HL,0Bh                   ; 1EB8  210B00
        PUSH HL                     ; 1EBB  E5
        LD HL,0                     ; 1EBC  210000
        PUSH HL                     ; 1EBF  E5
        LD HL,WFCB3                 ; 1EC0  216D03
        PUSH HL                     ; 1EC3  E5
        LD HL,WFCB1                 ; 1EC4  210D03
        PUSH HL                     ; 1EC7  E5
        LD HL,0                     ; 1EC8  210000
        PUSH HL                     ; 1ECB  E5
        CALL FISHX                  ; 1ECC  CD0D28      FISH 0Bh: attribútumok és dátum beírása
        POP BC                      ; 1ECF  C1
        POP BC                      ; 1ED0  C1
        POP BC                      ; 1ED1  C1
        POP BC                      ; 1ED2  C1
        POP BC                      ; 1ED3  C1
        LD HL,(NFILES)              ; 1ED4  2AFD03
        INC HL                      ; 1ED7  23
        LD (NFILES),HL              ; 1ED8  22FD03
        DEC HL                      ; 1EDB  2B
        CALL FLUSH                  ; 1EDC  CD5822
        LD HL,(OPT_M)               ; 1EDF  2A5401      /M: a forráson az archív bit törlése
        LD A,H                      ; 1EE2  7C
        OR L                        ; 1EE3  B5
        JP Z,TR_ADV                 ; 1EE4  CA401F
        LD HL,2                     ; 1EE7  210200
        ADD HL,SP                   ; 1EEA  39
        CALL LDW                    ; 1EEB  CDBC2F
        LD DE,0013h                 ; 1EEE  111300
        ADD HL,DE                   ; 1EF1  19
        PUSH HL                     ; 1EF2  E5
        CALL LDB                    ; 1EF3  CDB62F
        LD H,0                      ; 1EF6  2600
        LD A,L                      ; 1EF8  7D
        AND 0DFh                    ; 1EF9  E6DF
        LD L,A                      ; 1EFB  6F
        POP DE                      ; 1EFC  D1
        LD A,L                      ; 1EFD  7D
        LD (DE),A                   ; 1EFE  12
        LD HL,2                     ; 1EFF  210200
        ADD HL,SP                   ; 1F02  39
        CALL LDW                    ; 1F03  CDBC2F
        PUSH HL                     ; 1F06  E5
        LD HL,SRCFCB                ; 1F07  219D03
        PUSH HL                     ; 1F0A  E5
        CALL COPY48                 ; 1F0B  CDAA20
        POP BC                      ; 1F0E  C1
        POP BC                      ; 1F0F  C1
        LD HL,8                     ; 1F10  210800
        ADD HL,SP                   ; 1F13  39
        CALL LDW                    ; 1F14  CDBC2F
        PUSH HL                     ; 1F17  E5
        LD HL,WFCB4                 ; 1F18  21CD03
        PUSH HL                     ; 1F1B  E5
        CALL COPY48                 ; 1F1C  CDAA20
        POP BC                      ; 1F1F  C1
        POP BC                      ; 1F20  C1
        LD HL,0Bh                   ; 1F21  210B00
        PUSH HL                     ; 1F24  E5
        LD HL,0                     ; 1F25  210000
        PUSH HL                     ; 1F28  E5
        LD HL,SRCFCB                ; 1F29  219D03
        PUSH HL                     ; 1F2C  E5
        LD HL,WFCB4                 ; 1F2D  21CD03
        PUSH HL                     ; 1F30  E5
        LD HL,0                     ; 1F31  210000
        PUSH HL                     ; 1F34  E5
        CALL FISHX                  ; 1F35  CD0D28      FISH 0Bh: attribútumok és dátum beírása
        POP BC                      ; 1F38  C1
        POP BC                      ; 1F39  C1
        POP BC                      ; 1F3A  C1
        POP BC                      ; 1F3B  C1
        POP BC                      ; 1F3C  C1
        CALL FLUSH                  ; 1F3D  CD5822
TR_ADV:
        LD HL,8                     ; 1F40  210800      van-e "?" a mintában?
        ADD HL,SP                   ; 1F43  39
        CALL LDW                    ; 1F44  CDBC2F
        LD DE,8                     ; 1F47  110800
        ADD HL,DE                   ; 1F4A  19
        LD (V06EE),HL               ; 1F4B  22EE06
        LD HL,00A1h                 ; 1F4E  21A100
        LD (T_ERR),HL               ; 1F51  22C806
        LD HL,0                     ; 1F54  210000
        LD (T_I),HL                 ; 1F57  22D006
TR_37:
        LD HL,(T_I)                 ; 1F5A  2AD006
        LD DE,7FF5h                 ; 1F5D  11F57F
        CALL C_CMPK                 ; 1F60  CD642F
        JP C,TR_41                  ; 1F63  DA911F
        JP TR_39                    ; 1F66  C3741F
TR_38:
        LD HL,(T_I)                 ; 1F69  2AD006
        INC HL                      ; 1F6C  23
        LD (T_I),HL                 ; 1F6D  22D006
        DEC HL                      ; 1F70  2B
        JP TR_37                    ; 1F71  C35A1F
TR_39:
        LD HL,(V06EE)               ; 1F74  2AEE06
        INC HL                      ; 1F77  23
        LD (V06EE),HL               ; 1F78  22EE06
        DEC HL                      ; 1F7B  2B
        CALL LDB                    ; 1F7C  CDB62F
        LD DE,0FFC1h                ; 1F7F  11C1FF
        ADD HL,DE                   ; 1F82  19
        LD A,H                      ; 1F83  7C
        OR L                        ; 1F84  B5
        JP NZ,TR_40                 ; 1F85  C28E1F
        LD HL,0                     ; 1F88  210000
        LD (T_ERR),HL               ; 1F8B  22C806
TR_40:
        JP TR_38                    ; 1F8E  C3691F
TR_41:
        LD HL,(T_ERR)               ; 1F91  2AC806
        CALL C_NOT                  ; 1F94  CD1F2F
        JP Z,TR_42                  ; 1F97  CAB21F
        LD HL,8                     ; 1F9A  210800
        ADD HL,SP                   ; 1F9D  39
        CALL LDW                    ; 1F9E  CDBC2F
        PUSH HL                     ; 1FA1  E5
        LD HL,4                     ; 1FA2  210400
        ADD HL,SP                   ; 1FA5  39
        CALL LDW                    ; 1FA6  CDBC2F
        PUSH HL                     ; 1FA9  E5
        CALL FINDNEXT               ; 1FAA  CD6316
        POP BC                      ; 1FAD  C1
        POP BC                      ; 1FAE  C1
        LD (T_ERR),HL               ; 1FAF  22C806
TR_42:
        JP TR_NEXT                  ; 1FB2  C3141A
TR_DONE:
        LD HL,(T_ERR)               ; 1FB5  2AC806
        LD DE,0FF5Fh                ; 1FB8  115FFF
        ADD HL,DE                   ; 1FBB  19
        LD A,H                      ; 1FBC  7C
        OR L                        ; 1FBD  B5
        JP Z,TR_43                  ; 1FBE  CAC91F
        LD HL,(T_ERR)               ; 1FC1  2AC806
        PUSH HL                     ; 1FC4  E5
        CALL EXIT                   ; 1FC5  CDB525
        POP BC                      ; 1FC8  C1
TR_43:
        LD HL,2                     ; 1FC9  210200
        ADD HL,SP                   ; 1FCC  39
        CALL LDW                    ; 1FCD  CDBC2F
        PUSH HL                     ; 1FD0  E5
        CALL BRK                    ; 1FD1  CD9430
        POP BC                      ; 1FD4  C1
        POP BC                      ; 1FD5  C1
        POP BC                      ; 1FD6  C1
        RET                         ; 1FD7  C9

;---------------------------------------------------------------------------
; SZÖVEGEK EGYEZÉSE. Ki: FFFFh = azonos, 0 = eltér
;---------------------------------------------------------------------------
STREQ:
        LD HL,4                     ; 1FD8  210400
        ADD HL,SP                   ; 1FDB  39
        CALL LDW                    ; 1FDC  CDBC2F
        LD A,(HL)                   ; 1FDF  7E
        OR A                        ; 1FE0  B7
        JP Z,SE_2                   ; 1FE1  CA1220
        LD HL,4                     ; 1FE4  210400
        ADD HL,SP                   ; 1FE7  39
        PUSH HL                     ; 1FE8  E5
        CALL LDW                    ; 1FE9  CDBC2F
        INC HL                      ; 1FEC  23
        CALL STW                    ; 1FED  CDC12F
        DEC HL                      ; 1FF0  2B
        CALL LDB                    ; 1FF1  CDB62F
        PUSH HL                     ; 1FF4  E5
        LD HL,4                     ; 1FF5  210400
        ADD HL,SP                   ; 1FF8  39
        PUSH HL                     ; 1FF9  E5
        CALL LDW                    ; 1FFA  CDBC2F
        INC HL                      ; 1FFD  23
        CALL STW                    ; 1FFE  CDC12F
        DEC HL                      ; 2001  2B
        CALL LDB                    ; 2002  CDB62F
        CALL C_NE                   ; 2005  CD292F
        JP Z,SE_1                   ; 2008  CA0F20
        LD HL,0                     ; 200B  210000
        RET                         ; 200E  C9
SE_1:
        JP STREQ                    ; 200F  C3D81F
SE_2:
        LD HL,2                     ; 2012  210200
        ADD HL,SP                   ; 2015  39
        CALL LDW                    ; 2016  CDBC2F
        CALL LDB                    ; 2019  CDB62F
        LD A,H                      ; 201C  7C
        OR L                        ; 201D  B5
        JP Z,SE_3                   ; 201E  CA2720
        LD HL,0                     ; 2021  210000
        JP SE_RET                   ; 2024  C32A20
SE_3:
        LD HL,0FFFFh                ; 2027  21FFFF
SE_RET:
        RET                         ; 202A  C9

;---------------------------------------------------------------------------
; Szöveg másolása. STRCPY(cél, forrás)
;---------------------------------------------------------------------------
STRCPY:
        LD HL,2                     ; 202B  210200
        ADD HL,SP                   ; 202E  39
        PUSH HL                     ; 202F  E5
        CALL LDW                    ; 2030  CDBC2F
        INC HL                      ; 2033  23
        CALL STW                    ; 2034  CDC12F
        DEC HL                      ; 2037  2B
        PUSH HL                     ; 2038  E5
        LD HL,6                     ; 2039  210600
        ADD HL,SP                   ; 203C  39
        CALL LDW                    ; 203D  CDBC2F
        CALL LDB                    ; 2040  CDB62F
        POP DE                      ; 2043  D1
        LD A,L                      ; 2044  7D
        LD (DE),A                   ; 2045  12
        LD HL,4                     ; 2046  210400
        ADD HL,SP                   ; 2049  39
        PUSH HL                     ; 204A  E5
        CALL LDW                    ; 204B  CDBC2F
        INC HL                      ; 204E  23
        CALL STW                    ; 204F  CDC12F
        DEC HL                      ; 2052  2B
        LD A,(HL)                   ; 2053  7E
        OR A                        ; 2054  B7
        JP NZ,STRCPY                ; 2055  C22B20
        RET                         ; 2058  C9

;---------------------------------------------------------------------------
; Szöveg másolása a diszk-RAM-ból (a 3. lapra lapozva). CPYDRAM(cél, forrás)
;---------------------------------------------------------------------------
CPYDRAM:
        POP IX                      ; 2059  DDE1
        POP HL                      ; 205B  E1
        POP DE                      ; 205C  D1
        PUSH DE                     ; 205D  D5
        PUSH HL                     ; 205E  E5
        PUSH IX                     ; 205F  DDE5
        DI                          ; 2061  F3
        LD A,0F0h                   ; 2062  3EF0
        OUT (02h),A                 ; 2064  D302
CD_1:
        LD A,(DE)                   ; 2066  1A
        LD (HL),A                   ; 2067  77
        INC DE                      ; 2068  13
        INC HL                      ; 2069  23
        OR A                        ; 206A  B7
        JR NZ,CD_1                  ; 206B  20F9
        LD A,0B0h                   ; 206D  3EB0
        OUT (02h),A                 ; 206F  D302
        EI                          ; 2071  FB
        LD HL,0                     ; 2072  210000
        RET                         ; 2075  C9
        DB 0C9h                     ; 2076

;---------------------------------------------------------------------------
; EGY FÁJL SORA: név, "r" és "h" jel, méret; a méret hozzáadása az összeghez. PRTFILE(FCB)
;---------------------------------------------------------------------------
PRTFILE:
        LD HL,0                     ; 2077  210000
        LD (V06F0),HL               ; 207A  22F006
PF_1:
        LD HL,(V06F0)               ; 207D  2AF006
        LD DE,7FD0h                 ; 2080  11D07F
        CALL C_CMPK                 ; 2083  CD642F
        JP C,PF_4                   ; 2086  DAA920
        JP PF_3                     ; 2089  C39720
PF_2:
        LD HL,(V06F0)               ; 208C  2AF006
        INC HL                      ; 208F  23
        LD (V06F0),HL               ; 2090  22F006
        DEC HL                      ; 2093  2B
        JP PF_1                     ; 2094  C37D20
PF_3:
        LD HL,2                     ; 2097  210200
        ADD HL,SP                   ; 209A  39
        PUSH HL                     ; 209B  E5
        CALL LDW                    ; 209C  CDBC2F
        INC HL                      ; 209F  23
        CALL STW                    ; 20A0  CDC12F
        DEC HL                      ; 20A3  2B
        LD (HL),0                   ; 20A4  3600
        JP PF_2                     ; 20A6  C38C20
PF_4:
        RET                         ; 20A9  C9

;---------------------------------------------------------------------------
; FCB másolása. COPY48(cél, forrás)
;---------------------------------------------------------------------------
COPY48:
        LD HL,0                     ; 20AA  210000
        LD (V06F2),HL               ; 20AD  22F206
CO_1:
        LD HL,(V06F2)               ; 20B0  2AF206
        LD DE,7FD0h                 ; 20B3  11D07F
        CALL C_CMPK                 ; 20B6  CD642F
        JP C,CO_RET                 ; 20B9  DAEE20
        JP CO_3                     ; 20BC  C3CA20
CO_2:
        LD HL,(V06F2)               ; 20BF  2AF206
        INC HL                      ; 20C2  23
        LD (V06F2),HL               ; 20C3  22F206
        DEC HL                      ; 20C6  2B
        JP CO_1                     ; 20C7  C3B020
CO_3:
        LD HL,2                     ; 20CA  210200
        ADD HL,SP                   ; 20CD  39
        PUSH HL                     ; 20CE  E5
        CALL LDW                    ; 20CF  CDBC2F
        INC HL                      ; 20D2  23
        CALL STW                    ; 20D3  CDC12F
        DEC HL                      ; 20D6  2B
        PUSH HL                     ; 20D7  E5
        LD HL,6                     ; 20D8  210600
        ADD HL,SP                   ; 20DB  39
        PUSH HL                     ; 20DC  E5
        CALL LDW                    ; 20DD  CDBC2F
        INC HL                      ; 20E0  23
        CALL STW                    ; 20E1  CDC12F
        DEC HL                      ; 20E4  2B
        CALL LDB                    ; 20E5  CDB62F
        POP DE                      ; 20E8  D1
        LD A,L                      ; 20E9  7D
        LD (DE),A                   ; 20EA  12
        JP CO_2                     ; 20EB  C3BF20
CO_RET:
        RET                         ; 20EE  C9

;---------------------------------------------------------------------------
; Előkompenzálás (4) a belső sávokon
;---------------------------------------------------------------------------
PRECOMP:
        LD HL,(T_TRACKS)            ; 20EF  2A0306
        EX DE,HL                    ; 20F2  EB
        LD HL,2                     ; 20F3  210200
        CALL C_DIV                  ; 20F6  CD0430
        PUSH HL                     ; 20F9  E5
        LD HL,4                     ; 20FA  210400
        ADD HL,SP                   ; 20FD  39
        CALL LDW                    ; 20FE  CDBC2F
        POP DE                      ; 2101  D1
        CALL C_LT2                  ; 2102  CD482F
        JP Z,PC_1                   ; 2105  CA0E21
        LD HL,4                     ; 2108  210400
        JP PC_2                     ; 210B  C31121
PC_1:
        LD HL,0                     ; 210E  210000
PC_2:
        RET                         ; 2111  C9
        DB 0Eh,19h,0CDh,05h,00h,"<o&",00h,0C9h,0C9h; 2112

;---------------------------------------------------------------------------
; LEMEZMŰVELET ISMÉTLÉSSEL, legfeljebb három próbálkozás
;---------------------------------------------------------------------------
DISKRETRY:
        LD HL,(V06F6)               ; 211D  2AF606
        PUSH HL                     ; 2120  E5
        LD HL,(V06F4)               ; 2121  2AF406
        PUSH HL                     ; 2124  E5
        LD HL,3                     ; 2125  210300
        LD (V06F6),HL               ; 2128  22F606
DR_1:
        LD HL,(V06F6)               ; 212B  2AF606
        DEC HL                      ; 212E  2B
        DEC HL                      ; 212F  2B
        DEC HL                      ; 2130  2B
        LD A,H                      ; 2131  7C
        OR L                        ; 2132  B5
        JP Z,DR_2                   ; 2133  CA6421
        LD HL,0                     ; 2136  210000
        PUSH HL                     ; 2139  E5
        LD HL,0014h                 ; 213A  211400
        ADD HL,SP                   ; 213D  39
        CALL LDW                    ; 213E  CDBC2F
        PUSH HL                     ; 2141  E5
        LD HL,0                     ; 2142  210000
        PUSH HL                     ; 2145  E5
        LD HL,0                     ; 2146  210000
        PUSH HL                     ; 2149  E5
        LD HL,0                     ; 214A  210000
        PUSH HL                     ; 214D  E5
        LD HL,0                     ; 214E  210000
        PUSH HL                     ; 2151  E5
        LD HL,0                     ; 2152  210000
        PUSH HL                     ; 2155  E5
        LD HL,0                     ; 2156  210000
        PUSH HL                     ; 2159  E5
        CALL DISKC                  ; 215A  CDF429      DISKIO 0: reset
        EX DE,HL                    ; 215D  EB
        LD HL,0010h                 ; 215E  211000
        ADD HL,SP                   ; 2161  39
        LD SP,HL                    ; 2162  F9
        EX DE,HL                    ; 2163  EB
DR_2:
        LD HL,0014h                 ; 2164  211400
        ADD HL,SP                   ; 2167  39
        CALL LDW                    ; 2168  CDBC2F
        PUSH HL                     ; 216B  E5
        LD HL,0014h                 ; 216C  211400
        ADD HL,SP                   ; 216F  39
        CALL LDW                    ; 2170  CDBC2F
        PUSH HL                     ; 2173  E5
        LD HL,0014h                 ; 2174  211400
        ADD HL,SP                   ; 2177  39
        CALL LDW                    ; 2178  CDBC2F
        PUSH HL                     ; 217B  E5
        LD HL,0014h                 ; 217C  211400
        ADD HL,SP                   ; 217F  39
        CALL LDW                    ; 2180  CDBC2F
        PUSH HL                     ; 2183  E5
        LD HL,0014h                 ; 2184  211400
        ADD HL,SP                   ; 2187  39
        CALL LDW                    ; 2188  CDBC2F
        PUSH HL                     ; 218B  E5
        LD HL,0014h                 ; 218C  211400
        ADD HL,SP                   ; 218F  39
        CALL LDW                    ; 2190  CDBC2F
        PUSH HL                     ; 2193  E5
        LD HL,0014h                 ; 2194  211400
        ADD HL,SP                   ; 2197  39
        CALL LDW                    ; 2198  CDBC2F
        PUSH HL                     ; 219B  E5
        LD HL,0014h                 ; 219C  211400
        ADD HL,SP                   ; 219F  39
        CALL LDW                    ; 21A0  CDBC2F
        PUSH HL                     ; 21A3  E5
        CALL DISKC                  ; 21A4  CDF429
        EX DE,HL                    ; 21A7  EB
        LD HL,0010h                 ; 21A8  211000
        ADD HL,SP                   ; 21AB  39
        LD SP,HL                    ; 21AC  F9
        EX DE,HL                    ; 21AD  EB
        LD (V06F4),HL               ; 21AE  22F406
        LD HL,(V06F6)               ; 21B1  2AF606
        DEC HL                      ; 21B4  2B
        LD (V06F6),HL               ; 21B5  22F606
        INC HL                      ; 21B8  23
        LD HL,(V06F4)               ; 21B9  2AF406
        PUSH HL                     ; 21BC  E5
        CALL RETRYABLE              ; 21BD  CDE321
        POP BC                      ; 21C0  C1
        LD A,H                      ; 21C1  7C
        OR L                        ; 21C2  B5
        JP Z,DR_3                   ; 21C3  CACF21
        LD HL,(V06F6)               ; 21C6  2AF606
        LD DE,0                     ; 21C9  110000
        CALL C_LT2                  ; 21CC  CD482F
DR_3:
        CALL C_BOOL                 ; 21CF  CD032F
        JP NZ,DR_1                  ; 21D2  C22B21
        LD HL,(V06F4)               ; 21D5  2AF406
        EX DE,HL                    ; 21D8  EB
        POP HL                      ; 21D9  E1
        LD (V06F4),HL               ; 21DA  22F406
        POP HL                      ; 21DD  E1
        LD (V06F6),HL               ; 21DE  22F606
        EX DE,HL                    ; 21E1  EB
        RET                         ; 21E2  C9

;---------------------------------------------------------------------------
; Ismételhető hiba-e? (CRC = 8, nem található = 10h, 20h)
;---------------------------------------------------------------------------
RETRYABLE:
        LD HL,2                     ; 21E3  210200
        ADD HL,SP                   ; 21E6  39
        CALL LDW                    ; 21E7  CDBC2F
        LD DE,0FFF8h                ; 21EA  11F8FF
        ADD HL,DE                   ; 21ED  19
        CALL C_NOT                  ; 21EE  CD1F2F
        JP NZ,RE_1                  ; 21F1  C20222
        LD HL,2                     ; 21F4  210200
        ADD HL,SP                   ; 21F7  39
        CALL LDW                    ; 21F8  CDBC2F
        LD DE,0FFFCh                ; 21FB  11FCFF
        ADD HL,DE                   ; 21FE  19
        CALL C_NOT                  ; 21FF  CD1F2F
RE_1:
        CALL C_BOOL                 ; 2202  CD032F
        JP NZ,RE_2                  ; 2205  C21622
        LD HL,2                     ; 2208  210200
        ADD HL,SP                   ; 220B  39
        CALL LDW                    ; 220C  CDBC2F
        LD DE,0FFF0h                ; 220F  11F0FF
        ADD HL,DE                   ; 2212  19
        CALL C_NOT                  ; 2213  CD1F2F
RE_2:
        CALL C_BOOL                 ; 2216  CD032F
        JP NZ,RE_3                  ; 2219  C22A22
        LD HL,2                     ; 221C  210200
        ADD HL,SP                   ; 221F  39
        CALL LDW                    ; 2220  CDBC2F
        LD DE,0FFE0h                ; 2223  11E0FF
        ADD HL,DE                   ; 2226  19
        CALL C_NOT                  ; 2227  CD1F2F
RE_3:
        CALL C_BOOL                 ; 222A  CD032F
        RET                         ; 222D  C9

;---------------------------------------------------------------------------
; FISH 16h: meghajtó -> aktuális egység (C)
;---------------------------------------------------------------------------
TOUNIT:
        LD HL,2                     ; 222E  210200
        ADD HL,SP                   ; 2231  39
        CALL LDW                    ; 2232  CDBC2F
        LD B,L                      ; 2235  45
        LD A,16h                    ; 2236  3E16        FISH 16h: logikai meghajtó -> aktuális egység
        CALL DOFISH                 ; 2238  CD8D28
        JP NZ,DIE                   ; 223B  C2A529
        LD L,C                      ; 223E  69
        LD H,0                      ; 223F  2600
        RET                         ; 2241  C9
        DB 0C9h                     ; 2242

;---------------------------------------------------------------------------
; FISH 16h: meghajtó -> fizikai egység (B)
;---------------------------------------------------------------------------
TOPHYS:
        LD HL,2                     ; 2243  210200
        ADD HL,SP                   ; 2246  39
        CALL LDW                    ; 2247  CDBC2F
        LD B,L                      ; 224A  45
        LD A,16h                    ; 224B  3E16        FISH 16h: logikai meghajtó -> aktuális egység
        CALL DOFISH                 ; 224D  CD8D28
        JP NZ,DIE                   ; 2250  C2A529
        LD L,B                      ; 2253  68
        LD H,0                      ; 2254  2600
        RET                         ; 2256  C9
        DB 0C9h                     ; 2257

;---------------------------------------------------------------------------
; Pufferek kiírása
;---------------------------------------------------------------------------
FLUSH:
        LD A,0Eh                    ; 2258  3E0E        FISH 0Eh: pufferek kiírása
        LD BC,0FF00h                ; 225A  0100FF
        CALL DOFISH                 ; 225D  CD8D28
        CP 0ADh                     ; 2260  FEAD
        JP Z,DIE                    ; 2262  CAA529
        LD L,A                      ; 2265  6F
        LD H,0                      ; 2266  2600
        RET                         ; 2268  C9
        DB 0C9h                     ; 2269

;---------------------------------------------------------------------------
; Pufferek kiírása és érvénytelenítése
;---------------------------------------------------------------------------
FLUSHALL:
        LD A,0Eh                    ; 226A  3E0E        FISH 0Eh: pufferek kiírása
        LD BC,0FFFFh                ; 226C  01FFFF
        CALL DOFISH                 ; 226F  CD8D28
        CP 0ADh                     ; 2272  FEAD
        JP Z,DIE                    ; 2274  CAA529
        LD L,A                      ; 2277  6F
        LD H,0                      ; 2278  2600
        RET                         ; 227A  C9
        DB 0C9h                     ; 227B

;---------------------------------------------------------------------------
; /V: ELLENŐRZÉS BEKAPCSOLÁSA. A régi értéket az ABORT-szubrutin állítaná vissza,
; de azt a normál befejezés (QUIT) előbb törli: sikeres futás után az ellenőrzés bekapcsolva marad.
;---------------------------------------------------------------------------
VERIFYON:
        LD B,0                      ; 227C  0600
        LD E,25h                    ; 227E  1E25
        LD A,1Ah                    ; 2280  3E1A        FISH 1Ah: rendszerváltozó
        CALL DOFISH                 ; 2282  CD8D28
        JP NZ,DIE                   ; 2285  C2A529
        LD A,D                      ; 2288  7A
        LD (OLDVERIFY),A            ; 2289  32AD22
        LD DE,VERIFYOFF             ; 228C  119E22
        LD C,82h                    ; 228F  0E82        BDOS 82h: ABORT szubrutin
        CALL BDOS                   ; 2291  CD0500
        JP NZ,DIE                   ; 2294  C2A529
        LD E,0FFh                   ; 2297  1EFF
        LD C,2Eh                    ; 2299  0E2E
        JP BDOS                     ; 229B  C30500

;---------------------------------------------------------------------------
; ABORT-szubrutin: a VERIFY régi értékének visszaállítása
;---------------------------------------------------------------------------
VERIFYOFF:
        PUSH AF                     ; 229E  F5
        LD A,(OLDVERIFY)            ; 229F  3AAD22
        SUB 1                       ; 22A2  D601
        SBC A,A                     ; 22A4  9F
        LD E,A                      ; 22A5  5F
        LD C,2Eh                    ; 22A6  0E2E
        CALL BDOS                   ; 22A8  CD0500
        POP AF                      ; 22AB  F1
        RET                         ; 22AC  C9
OLDVERIFY:
        DB 00h,0C9h                 ; 22AD

;---------------------------------------------------------------------------
; KÖTETNÉV BEOLVASÁSA saját lemezhiba-kezelővel. GETVOL(meghajtó, cél)
;---------------------------------------------------------------------------
GETVOL:
        LD DE,DISKERR               ; 22AF  110423
        LD C,83h                    ; 22B2  0E83        BDOS 83h: lemezhiba-szubrutin
        CALL BDOS                   ; 22B4  CD0500
        POP IX                      ; 22B7  DDE1
        POP BC                      ; 22B9  C1
        POP HL                      ; 22BA  E1
        PUSH HL                     ; 22BB  E5
        PUSH BC                     ; 22BC  C5
        PUSH IX                     ; 22BD  DDE5
        PUSH HL                     ; 22BF  E5
        PUSH HL                     ; 22C0  E5
        LD DE,0030h                 ; 22C1  113000
        ADD HL,DE                   ; 22C4  19
        LD D,H                      ; 22C5  54          keresési FCB a veremterület helyén
        LD E,L                      ; 22C6  5D
        LD (HL),0FFh                ; 22C7  36FF
        LD B,5                      ; 22C9  0605
GV_1:
        INC HL                      ; 22CB  23
        LD (HL),0                   ; 22CC  3600
        DJNZ GV_1                   ; 22CE  10FB
        INC HL                      ; 22D0  23          keresési attribútum: kötetnév
        LD (HL),8                   ; 22D1  3608
        INC HL                      ; 22D3  23
        LD (HL),C                   ; 22D4  71
        LD HL,0030h                 ; 22D5  213000
        ADD HL,DE                   ; 22D8  19
        LD (HL),0                   ; 22D9  3600
        POP BC                      ; 22DB  C1
        LD A,4                      ; 22DC  3E04        FISH 04h: első keresése
        CALL DOFISH                 ; 22DE  CD8D28
        POP HL                      ; 22E1  E1
        JR Z,GV_FOUND               ; 22E2  2810
        CP 0A1h                     ; 22E4  FEA1        A1h (.NOFIL): nincs kötetnév
        JR Z,GV_NONE                ; 22E6  2805
        LD L,A                      ; 22E8  6F
        LD H,0                      ; 22E9  2600
        JR GV_RET                   ; 22EB  1816
GV_NONE:
        LD (HL),0                   ; 22ED  3600
        LD HL,0                     ; 22EF  210000
        JR GV_RET                   ; 22F2  180F
GV_FOUND:
        EX DE,HL                    ; 22F4  EB
        LD HL,8                     ; 22F5  210800
        ADD HL,BC                   ; 22F8  09
        LD BC,0Bh                   ; 22F9  010B00
        LDIR                        ; 22FC  EDB0
        XOR A                       ; 22FE  AF
        LD (DE),A                   ; 22FF  12
        LD HL,0                     ; 2300  210000
GV_RET:
        RET                         ; 2303  C9

;---------------------------------------------------------------------------
; LEMEZHIBA-SZUBRUTIN (BDOS 83h): 0B2h-nál (.WDRV, MAPDISK-lemezcsere) szokásos kezelés, más hibánál megszakítás; a kód a DISKERRNO-ba kerül
;---------------------------------------------------------------------------
DISKERR:
        LD A,B                      ; 2304  78
        CP 0B2h                     ; 2305  FEB2
        JR NZ,DE_1                  ; 2307  2002
        XOR A                       ; 2309  AF
        RET                         ; 230A  C9
DE_1:
        LD A,1                      ; 230B  3E01
        LD L,B                      ; 230D  68
        LD H,0                      ; 230E  2600
        LD (DISKERRNO),HL           ; 2310  221506
        RET                         ; 2313  C9
        DB 0C9h                     ; 2314

;---------------------------------------------------------------------------
; n darab azonos bájt a formázósablonba. PUTN(bájt, n)
;---------------------------------------------------------------------------
PUTN:
        LD HL,1                     ; 2315  210100
        LD (V06FA),HL               ; 2318  22FA06
PU_1:
        LD HL,4                     ; 231B  210400
        ADD HL,SP                   ; 231E  39
        CALL LDW                    ; 231F  CDBC2F
        EX DE,HL                    ; 2322  EB
        LD HL,(V06FA)               ; 2323  2AFA06
        CALL C_LE                   ; 2326  CD372F
        JP Z,PU_RET                 ; 2329  CA4F23
        JP PU_3                     ; 232C  C33923
PU_2:
        LD HL,(V06FA)               ; 232F  2AFA06
        INC HL                      ; 2332  23
        LD (V06FA),HL               ; 2333  22FA06
        JP PU_1                     ; 2336  C31B23
PU_3:
        LD HL,(V06F8)               ; 2339  2AF806
        INC HL                      ; 233C  23
        LD (V06F8),HL               ; 233D  22F806
        DEC HL                      ; 2340  2B
        PUSH HL                     ; 2341  E5
        LD HL,4                     ; 2342  210400
        ADD HL,SP                   ; 2345  39
        CALL LDW                    ; 2346  CDBC2F
        POP DE                      ; 2349  D1
        LD A,L                      ; 234A  7D
        LD (DE),A                   ; 234B  12
        JP PU_2                     ; 234C  C32F23
PU_RET:
        RET                         ; 234F  C9

;---------------------------------------------------------------------------
; A FORMÁZÓSABLON (MFM, 9 x 512 bájt, E5h töltés)
;---------------------------------------------------------------------------
MKTRACK:
        LD HL,(FMTBUF)              ; 2350  2A0104
        LD (V06F8),HL               ; 2353  22F806
        LD HL,003Ch                 ; 2356  213C00
        PUSH HL                     ; 2359  E5
        LD HL,004Eh                 ; 235A  214E00
        PUSH HL                     ; 235D  E5
        CALL PUTN                   ; 235E  CD1523
        POP BC                      ; 2361  C1
        POP BC                      ; 2362  C1
        LD HL,0Ch                   ; 2363  210C00
        PUSH HL                     ; 2366  E5
        LD HL,0                     ; 2367  210000
        PUSH HL                     ; 236A  E5
        CALL PUTN                   ; 236B  CD1523
        POP BC                      ; 236E  C1
        POP BC                      ; 236F  C1
        LD HL,3                     ; 2370  210300
        PUSH HL                     ; 2373  E5
        LD HL,00F6h                 ; 2374  21F600
        PUSH HL                     ; 2377  E5
        CALL PUTN                   ; 2378  CD1523
        POP BC                      ; 237B  C1
        POP BC                      ; 237C  C1
        LD HL,1                     ; 237D  210100
        PUSH HL                     ; 2380  E5
        LD HL,00FCh                 ; 2381  21FC00
        PUSH HL                     ; 2384  E5
        CALL PUTN                   ; 2385  CD1523
        POP BC                      ; 2388  C1
        POP BC                      ; 2389  C1
        LD HL,003Ch                 ; 238A  213C00
        PUSH HL                     ; 238D  E5
        LD HL,004Eh                 ; 238E  214E00
        PUSH HL                     ; 2391  E5
        CALL PUTN                   ; 2392  CD1523
        POP BC                      ; 2395  C1
        POP BC                      ; 2396  C1
        LD HL,1                     ; 2397  210100
        LD (V06FC),HL               ; 239A  22FC06
MK_1:
        LD HL,(V06FC)               ; 239D  2AFC06
        LD DE,7FF6h                 ; 23A0  11F67F
        CALL C_CMPK                 ; 23A3  CD642F
        JP C,MK_8                   ; 23A6  DA8824
        JP MK_3                     ; 23A9  C3B623
MK_2:
        LD HL,(V06FC)               ; 23AC  2AFC06
        INC HL                      ; 23AF  23
        LD (V06FC),HL               ; 23B0  22FC06
        JP MK_1                     ; 23B3  C39D23
MK_3:
        LD HL,0Ch                   ; 23B6  210C00
        PUSH HL                     ; 23B9  E5
        LD HL,0                     ; 23BA  210000
        PUSH HL                     ; 23BD  E5
        CALL PUTN                   ; 23BE  CD1523
        POP BC                      ; 23C1  C1
        POP BC                      ; 23C2  C1
        LD HL,3                     ; 23C3  210300
        PUSH HL                     ; 23C6  E5
        LD HL,00F5h                 ; 23C7  21F500
        PUSH HL                     ; 23CA  E5
        CALL PUTN                   ; 23CB  CD1523
        POP BC                      ; 23CE  C1
        POP BC                      ; 23CF  C1
        LD HL,(V06F8)               ; 23D0  2AF806
        INC HL                      ; 23D3  23
        LD (V06F8),HL               ; 23D4  22F806
        DEC HL                      ; 23D7  2B
        LD (HL),0FEh                ; 23D8  36FE
        LD HL,(V06F8)               ; 23DA  2AF806
        INC HL                      ; 23DD  23
        LD (V06F8),HL               ; 23DE  22F806
        DEC HL                      ; 23E1  2B
        LD (HL),0                   ; 23E2  3600
        LD HL,(V06F8)               ; 23E4  2AF806
        INC HL                      ; 23E7  23
        LD (V06F8),HL               ; 23E8  22F806
        DEC HL                      ; 23EB  2B
        LD (HL),0                   ; 23EC  3600
        LD HL,(V06F8)               ; 23EE  2AF806
        INC HL                      ; 23F1  23
        LD (V06F8),HL               ; 23F2  22F806
        DEC HL                      ; 23F5  2B
        PUSH HL                     ; 23F6  E5
        LD HL,(V06FC)               ; 23F7  2AFC06
        POP DE                      ; 23FA  D1
        LD A,L                      ; 23FB  7D
        LD (DE),A                   ; 23FC  12
        LD HL,(V06F8)               ; 23FD  2AF806
        INC HL                      ; 2400  23
        LD (V06F8),HL               ; 2401  22F806
        DEC HL                      ; 2404  2B
        LD (HL),2                   ; 2405  3602
        LD HL,(V06F8)               ; 2407  2AF806
        INC HL                      ; 240A  23
        LD (V06F8),HL               ; 240B  22F806
        DEC HL                      ; 240E  2B
        LD (HL),0F7h                ; 240F  36F7
        LD HL,0016h                 ; 2411  211600
        PUSH HL                     ; 2414  E5
        LD HL,004Eh                 ; 2415  214E00
        PUSH HL                     ; 2418  E5
        CALL PUTN                   ; 2419  CD1523
        POP BC                      ; 241C  C1
        POP BC                      ; 241D  C1
        LD HL,0Ch                   ; 241E  210C00
        PUSH HL                     ; 2421  E5
        LD HL,0                     ; 2422  210000
        PUSH HL                     ; 2425  E5
        CALL PUTN                   ; 2426  CD1523
        POP BC                      ; 2429  C1
        POP BC                      ; 242A  C1
        LD HL,3                     ; 242B  210300
        PUSH HL                     ; 242E  E5
        LD HL,00F5h                 ; 242F  21F500
        PUSH HL                     ; 2432  E5
        CALL PUTN                   ; 2433  CD1523
        POP BC                      ; 2436  C1
        POP BC                      ; 2437  C1
        LD HL,(V06F8)               ; 2438  2AF806
        INC HL                      ; 243B  23
        LD (V06F8),HL               ; 243C  22F806
        DEC HL                      ; 243F  2B
        LD (HL),0FBh                ; 2440  36FB
        LD HL,1                     ; 2442  210100
        LD (V06FE),HL               ; 2445  22FE06
MK_4:
        LD HL,(V06FE)               ; 2448  2AFE06
        LD DE,7DFFh                 ; 244B  11FF7D
        CALL C_CMPK                 ; 244E  CD642F
        JP C,MK_7                   ; 2451  DA6E24
        JP MK_6                     ; 2454  C36124
MK_5:
        LD HL,(V06FE)               ; 2457  2AFE06
        INC HL                      ; 245A  23
        LD (V06FE),HL               ; 245B  22FE06
        JP MK_4                     ; 245E  C34824
MK_6:
        LD HL,(V06F8)               ; 2461  2AF806
        INC HL                      ; 2464  23
        LD (V06F8),HL               ; 2465  22F806
        DEC HL                      ; 2468  2B
        LD (HL),0E5h                ; 2469  36E5
        JP MK_5                     ; 246B  C35724
MK_7:
        LD HL,(V06F8)               ; 246E  2AF806
        INC HL                      ; 2471  23
        LD (V06F8),HL               ; 2472  22F806
        DEC HL                      ; 2475  2B
        LD (HL),0F7h                ; 2476  36F7
        LD HL,0054h                 ; 2478  215400
        PUSH HL                     ; 247B  E5
        LD HL,004Eh                 ; 247C  214E00
        PUSH HL                     ; 247F  E5
        CALL PUTN                   ; 2480  CD1523
        POP BC                      ; 2483  C1
        POP BC                      ; 2484  C1
        JP MK_2                     ; 2485  C3AC23
MK_8:
        LD HL,(FMTBUF)              ; 2488  2A0104
        LD DE,1964h                 ; 248B  116419
        ADD HL,DE                   ; 248E  19
        LD (V0700),HL               ; 248F  220007
MK_9:
        LD HL,(V0700)               ; 2492  2A0007
        EX DE,HL                    ; 2495  EB
        LD HL,(V06F8)               ; 2496  2AF806
        CALL C_ULT                  ; 2499  CD7C2F
        JP Z,MK_RET                 ; 249C  CAAC24
        LD HL,(V06F8)               ; 249F  2AF806
        INC HL                      ; 24A2  23
        LD (V06F8),HL               ; 24A3  22F806
        DEC HL                      ; 24A6  2B
        LD (HL),4Eh                 ; 24A7  364E
        JP MK_9                     ; 24A9  C39224
MK_RET:
        RET                         ; 24AC  C9

;---------------------------------------------------------------------------
; Sáv- és oldalszám a szektorfejekbe
;---------------------------------------------------------------------------
SETTRK:
        LD HL,(FMTBUF)              ; 24AD  2A0104
        LD (V0702),HL               ; 24B0  220207
        LD HL,(V0702)               ; 24B3  2A0207
        LD DE,0088h                 ; 24B6  118800
        ADD HL,DE                   ; 24B9  19
        LD (V0702),HL               ; 24BA  220207
        LD HL,1                     ; 24BD  210100
        LD (V0704),HL               ; 24C0  220407
ST_1:
        LD HL,(V0704)               ; 24C3  2A0407
        LD DE,7FF6h                 ; 24C6  11F67F
        CALL C_CMPK                 ; 24C9  CD642F
        JP C,ST_RET                 ; 24CC  DA1925
        JP ST_3                     ; 24CF  C3DC24
ST_2:
        LD HL,(V0704)               ; 24D2  2A0407
        INC HL                      ; 24D5  23
        LD (V0704),HL               ; 24D6  220407
        JP ST_1                     ; 24D9  C3C324
ST_3:
        LD HL,(V0702)               ; 24DC  2A0207
        LD DE,0010h                 ; 24DF  111000
        ADD HL,DE                   ; 24E2  19
        LD (V0702),HL               ; 24E3  220207
        LD HL,(V0702)               ; 24E6  2A0207
        INC HL                      ; 24E9  23
        LD (V0702),HL               ; 24EA  220207
        DEC HL                      ; 24ED  2B
        PUSH HL                     ; 24EE  E5
        LD HL,6                     ; 24EF  210600
        ADD HL,SP                   ; 24F2  39
        CALL LDW                    ; 24F3  CDBC2F
        POP DE                      ; 24F6  D1
        LD A,L                      ; 24F7  7D
        LD (DE),A                   ; 24F8  12
        LD HL,(V0702)               ; 24F9  2A0207
        INC HL                      ; 24FC  23
        LD (V0702),HL               ; 24FD  220207
        DEC HL                      ; 2500  2B
        PUSH HL                     ; 2501  E5
        LD HL,4                     ; 2502  210400
        ADD HL,SP                   ; 2505  39
        CALL LDW                    ; 2506  CDBC2F
        POP DE                      ; 2509  D1
        LD A,L                      ; 250A  7D
        LD (DE),A                   ; 250B  12
        LD HL,(V0702)               ; 250C  2A0207
        LD DE,027Eh                 ; 250F  117E02
        ADD HL,DE                   ; 2512  19
        LD (V0702),HL               ; 2513  220207
        JP ST_2                     ; 2516  C3D224
ST_RET:
        RET                         ; 2519  C9

;---------------------------------------------------------------------------
; EGY SÁV FORMÁZÁSA. FMTTRK(oldal, sáv, egységmaszk), DISKIO 4
;---------------------------------------------------------------------------
FMTTRK:
        LD HL,(V0706)               ; 251A  2A0607
        PUSH HL                     ; 251D  E5
        LD HL,6                     ; 251E  210600
        ADD HL,SP                   ; 2521  39
        CALL LDW                    ; 2522  CDBC2F
        PUSH HL                     ; 2525  E5
        LD HL,6                     ; 2526  210600
        ADD HL,SP                   ; 2529  39
        CALL LDW                    ; 252A  CDBC2F
        PUSH HL                     ; 252D  E5
        CALL SETTRK                 ; 252E  CDAD24
        POP BC                      ; 2531  C1
        POP BC                      ; 2532  C1
        LD HL,4                     ; 2533  210400
        PUSH HL                     ; 2536  E5
        LD HL,0Ah                   ; 2537  210A00
        ADD HL,SP                   ; 253A  39
        CALL LDW                    ; 253B  CDBC2F
        PUSH HL                     ; 253E  E5
        LD HL,8                     ; 253F  210800
        ADD HL,SP                   ; 2542  39
        CALL LDW                    ; 2543  CDBC2F
        PUSH HL                     ; 2546  E5
        LD HL,0Ch                   ; 2547  210C00
        ADD HL,SP                   ; 254A  39
        CALL LDW                    ; 254B  CDBC2F
        PUSH HL                     ; 254E  E5
        LD HL,0                     ; 254F  210000
        PUSH HL                     ; 2552  E5
        LD HL,0010h                 ; 2553  211000
        ADD HL,SP                   ; 2556  39
        CALL LDW                    ; 2557  CDBC2F
        PUSH HL                     ; 255A  E5
        CALL PRECOMP                ; 255B  CDEF20
        POP BC                      ; 255E  C1
        PUSH HL                     ; 255F  E5
        LD HL,0                     ; 2560  210000
        PUSH HL                     ; 2563  E5
        LD HL,(FMTBUF)              ; 2564  2A0104
        PUSH HL                     ; 2567  E5
        CALL DISKC                  ; 2568  CDF429
        EX DE,HL                    ; 256B  EB
        LD HL,0010h                 ; 256C  211000
        ADD HL,SP                   ; 256F  39
        LD SP,HL                    ; 2570  F9
        EX DE,HL                    ; 2571  EB
        LD (V0706),HL               ; 2572  220607
        LD HL,(V0706)               ; 2575  2A0607
        DEC HL                      ; 2578  2B
        LD A,H                      ; 2579  7C
        OR L                        ; 257A  B5
        JP NZ,FT_1                  ; 257B  C28925
        LD HL,9                     ; 257E  210900
        PUSH HL                     ; 2581  E5
        CALL ERROR                  ; 2582  CDCD25
        POP BC                      ; 2585  C1
        JP FT_RET                   ; 2586  C3B025
FT_1:
        LD HL,(V0706)               ; 2589  2A0607
        LD DE,0FFC0h                ; 258C  11C0FF
        ADD HL,DE                   ; 258F  19
        LD A,H                      ; 2590  7C
        OR L                        ; 2591  B5
        JP NZ,FT_2                  ; 2592  C2A025
        LD HL,0Bh                   ; 2595  210B00
        PUSH HL                     ; 2598  E5
        CALL ERROR                  ; 2599  CDCD25
        POP BC                      ; 259C  C1
        JP FT_RET                   ; 259D  C3B025
FT_2:
        LD HL,(V0706)               ; 25A0  2A0607
        LD A,H                      ; 25A3  7C
        OR L                        ; 25A4  B5
        JP Z,FT_RET                 ; 25A5  CAB025
        LD HL,0Ah                   ; 25A8  210A00
        PUSH HL                     ; 25AB  E5
        CALL ERROR                  ; 25AC  CDCD25
        POP BC                      ; 25AF  C1
FT_RET:
        POP HL                      ; 25B0  E1
        LD (V0706),HL               ; 25B1  220607
        RET                         ; 25B4  C9

;---------------------------------------------------------------------------
; KILÉPÉS a megadott hibakóddal
;---------------------------------------------------------------------------
EXIT:
        POP IX                      ; 25B5  DDE1
        POP HL                      ; 25B7  E1
        LD A,L                      ; 25B8  7D
        JP DIE                      ; 25B9  C3A529
        DB 0C9h                     ; 25BC

;---------------------------------------------------------------------------
; Új sor és hibaüzenet
;---------------------------------------------------------------------------
ERRLINE:
        CALL NEWLINE                ; 25BD  CD862A
        LD HL,2                     ; 25C0  210200
        ADD HL,SP                   ; 25C3  39
        CALL LDW                    ; 25C4  CDBC2F
        PUSH HL                     ; 25C7  E5
        CALL PRTMSG                 ; 25C8  CDDA2A
        POP BC                      ; 25CB  C1
        RET                         ; 25CC  C9

;---------------------------------------------------------------------------
; HIBÁS KILÉPÉS. ERROR(belső hibaszám): üzenet vagy VT-DOS hibakód
;---------------------------------------------------------------------------
ERROR:
        LD HL,2                     ; 25CD  210200
        ADD HL,SP                   ; 25D0  39
        CALL LDW                    ; 25D1  CDBC2F
        JP ER_SW                    ; 25D4  C37C26
ER_1:
        LD HL,008Eh                 ; 25D7  218E00
        PUSH HL                     ; 25DA  E5
        CALL EXIT                   ; 25DB  CDB525
        POP BC                      ; 25DE  C1
        JP ER_END                   ; 25DF  C3BD26
ER_2:
        LD HL,008Eh                 ; 25E2  218E00
        PUSH HL                     ; 25E5  E5
        CALL EXIT                   ; 25E6  CDB525
        POP BC                      ; 25E9  C1
        JP ER_END                   ; 25EA  C3BD26
ER_3:
        LD HL,(V2ECF)               ; 25ED  2ACF2E      14h: "*** Source and target are the same drive"
        PUSH HL                     ; 25F0  E5
        CALL ERRLINE                ; 25F1  CDBD25
        POP BC                      ; 25F4  C1
        JP ER_END                   ; 25F5  C3BD26
ER_4:
        LD HL,(V2ED1)               ; 25F8  2AD12E      15h: "*** Unrecoverable write error on target disk"
        PUSH HL                     ; 25FB  E5
        CALL ERRLINE                ; 25FC  CDBD25
        POP BC                      ; 25FF  C1
        JP ER_END                   ; 2600  C3BD26
ER_5:
        LD HL,(V2ED3)               ; 2603  2AD32E      16h: "*** Unrecoverable read error on target disk"
        PUSH HL                     ; 2606  E5
        CALL ERRLINE                ; 2607  CDBD25
        POP BC                      ; 260A  C1
        JP ER_END                   ; 260B  C3BD26
ER_6:
        LD HL,(V2ED5)               ; 260E  2AD52E      17h: "*** Cannot format target"
        PUSH HL                     ; 2611  E5
        CALL ERRLINE                ; 2612  CDBD25
        POP BC                      ; 2615  C1
        JP ER_END                   ; 2616  C3BD26
ER_7:
        LD HL,(V2ED7)               ; 2619  2AD72E      18h: "*** No path should be specified for target drive"
        PUSH HL                     ; 261C  E5
        CALL PRTMSG                 ; 261D  CDDA2A
        POP BC                      ; 2620  C1
        JP ER_END                   ; 2621  C3BD26
ER_8:
        LD HL,00F5h                 ; 2624  21F500
        PUSH HL                     ; 2627  E5
        CALL EXIT                   ; 2628  CDB525
        POP BC                      ; 262B  C1
ER_9:
        LD HL,(V2ED9)               ; 262C  2AD92E      19h: "*** Target disk has been removed"
        PUSH HL                     ; 262F  E5
        CALL ERRLINE                ; 2630  CDBD25
        POP BC                      ; 2633  C1
        JP ER_END                   ; 2634  C3BD26
ER_10:
        LD HL,(V2EDB)               ; 2637  2ADB2E      1Ah: "*** Error whilst formatting target disk"
        PUSH HL                     ; 263A  E5
        CALL ERRLINE                ; 263B  CDBD25
        POP BC                      ; 263E  C1
        JP ER_END                   ; 263F  C3BD26
ER_11:
        LD HL,(V2EDD)               ; 2642  2ADD2E      1Bh: "*** Target disk is write protected"
        PUSH HL                     ; 2645  E5
        CALL ERRLINE                ; 2646  CDBD25
        POP BC                      ; 2649  C1
        JP ER_END                   ; 264A  C3BD26
ER_12:
        LD HL,008Ch                 ; 264D  218C00
        PUSH HL                     ; 2650  E5
        CALL EXIT                   ; 2651  CDB525
        POP BC                      ; 2654  C1
        JP ER_END                   ; 2655  C3BD26
ER_13:
        LD HL,(V2EDF)               ; 2658  2ADF2E      1Ch: "*** No disk in target drive"
        PUSH HL                     ; 265B  E5
        CALL ERRLINE                ; 265C  CDBD25
        POP BC                      ; 265F  C1
        JP ER_END                   ; 2660  C3BD26
ER_14:
        LD HL,(V2EE1)               ; 2663  2AE12E      1Dh: "*** Invalid source pathname"
        PUSH HL                     ; 2666  E5
        CALL ERRLINE                ; 2667  CDBD25
        POP BC                      ; 266A  C1
        JP ER_END                   ; 266B  C3BD26
ER_15:
        LD HL,(V2EE3)               ; 266E  2AE32E      1Eh: "*** Invalid target pathname"
        PUSH HL                     ; 2671  E5
        CALL ERRLINE                ; 2672  CDBD25
        POP BC                      ; 2675  C1
        JP ER_END                   ; 2676  C3BD26
        DB 0C3h,0BDh,"&"            ; 2679
ER_SW:
        CALL C_SWITCH               ; 267C  CDC92F
        DW ER_1                     ; 267F
        DW 0001h                    ; 2681
        DW ER_2                     ; 2683
        DW 0002h                    ; 2685
        DW ER_3                     ; 2687
        DW 0003h                    ; 2689
        DW ER_4                     ; 268B
        DW 0004h                    ; 268D
        DW ER_5                     ; 268F
        DW BDOS                     ; 2691
        DW ER_6                     ; 2693
        DW MEMTOP                   ; 2695
        DW ER_7                     ; 2697
        DW 0007h                    ; 2699
        DW ER_8                     ; 269B
        DW FISH                     ; 269D
        DW ER_9                     ; 269F
        DW 0009h                    ; 26A1
        DW ER_10                    ; 26A3
        DW 000Ah                    ; 26A5
        DW ER_11                    ; 26A7
        DW 000Bh                    ; 26A9
        DW ER_12                    ; 26AB
        DW 000Ch                    ; 26AD
        DW ER_13                    ; 26AF
        DW 000Dh                    ; 26B1
        DW ER_14                    ; 26B3
        DW 000Eh                    ; 26B5
        DW ER_15                    ; 26B7
        DW 000Fh                    ; 26B9
        DW 0000h                    ; 26BB
ER_END:
        CALL NEWLINE                ; 26BD  CD862A
        LD HL,001Fh                 ; 26C0  211F00
        PUSH HL                     ; 26C3  E5
        CALL EXIT                   ; 26C4  CDB525
        POP BC                      ; 26C7  C1
        CALL QUIT                   ; 26C8  CD5830
        RET                         ; 26CB  C9
S_VTDOS:
        DB "VTDOS1.0"               ; 26CC
        DB 00h                      ; 26D4
S_VOLID:
        DB "VOL_ID"                 ; 26D5
        DB 00h                      ; 26DB
S_LPAR:
        DB " ("                     ; 26DC
        DB 00h                      ; 26DE
S_COMMA:
        DB ","                      ; 26DF
        DB 00h                      ; 26E0
S_DOTDOT:
        DB "."                      ; 26E1              a ".." és (158Ah-tól) a "." szöveg
S_DOT:
        DB "."                      ; 26E2
        DB 00h                      ; 26E3
FE_ERR:
        DB 00h                      ; 26E4
        DB 00h                      ; 26E5
V26E6:
        DB 00h                      ; 26E6
        DB 00h                      ; 26E7

;---------------------------------------------------------------------------
; Az 1. vagy a 2. üzenet (Yy, Nn) betűi közé tartozik-e?
;---------------------------------------------------------------------------
ISYN:
        LD HL,2                     ; 26E8  210200
        ADD HL,SP                   ; 26EB  39
        CALL LDB                    ; 26EC  CDB62F
        PUSH HL                     ; 26EF  E5
        CALL ISYES                  ; 26F0  CD1727
        POP BC                      ; 26F3  C1
        LD A,H                      ; 26F4  7C
        OR L                        ; 26F5  B5
        JP Z,YN_1                   ; 26F6  CAFD26
        LD HL,0FFFFh                ; 26F9  21FFFF
        RET                         ; 26FC  C9
YN_1:
        LD A,2                      ; 26FD  3E02
        CALL FINDMSG                ; 26FF  CD992E
        POP BC                      ; 2702  C1
        POP DE                      ; 2703  D1
        PUSH DE                     ; 2704  D5
        PUSH BC                     ; 2705  C5
YN_2:
        LD A,(HL)                   ; 2706  7E
        OR A                        ; 2707  B7
        JR Z,YN_3                   ; 2708  2808
        CP E                        ; 270A  BB
        INC HL                      ; 270B  23
        JR NZ,YN_2                  ; 270C  20F8
        LD HL,0FFFFh                ; 270E  21FFFF
        RET                         ; 2711  C9
YN_3:
        LD HL,0                     ; 2712  210000
        RET                         ; 2715  C9
        DB 0C9h                     ; 2716

;---------------------------------------------------------------------------
; Yy?
;---------------------------------------------------------------------------
ISYES:
        LD A,1                      ; 2717  3E01
        CALL FINDMSG                ; 2719  CD992E
        POP BC                      ; 271C  C1
        POP DE                      ; 271D  D1
        PUSH DE                     ; 271E  D5
        PUSH BC                     ; 271F  C5
YE_1:
        LD A,(HL)                   ; 2720  7E
        OR A                        ; 2721  B7
        JR Z,YE_2                   ; 2722  2808
        CP E                        ; 2724  BB
        INC HL                      ; 2725  23
        JR NZ,YE_1                  ; 2726  20F8
        LD HL,0FFFFh                ; 2728  21FFFF
        RET                         ; 272B  C9
YE_2:
        LD HL,0                     ; 272C  210000
        RET                         ; 272F  C9
        DB 0C9h                     ; 2730

;---------------------------------------------------------------------------
; 'a' <= c <= 'z'
;---------------------------------------------------------------------------
ISLOWER:
        LD HL,2                     ; 2731  210200
        ADD HL,SP                   ; 2734  39
        CALL LDB                    ; 2735  CDB62F
        LD DE,0061h                 ; 2738  116100
        CALL C_GE                   ; 273B  CD382F
        JP Z,IL_1                   ; 273E  CA4E27
        LD HL,2                     ; 2741  210200
        ADD HL,SP                   ; 2744  39
        CALL LDB                    ; 2745  CDB62F
        LD DE,007Ah                 ; 2748  117A00
        CALL C_LE                   ; 274B  CD372F
IL_1:
        CALL C_BOOL                 ; 274E  CD032F
        RET                         ; 2751  C9
        DB "!",02h,00h,"9",0CDh,0B6h,"/",11h,"A",00h,0CDh,"8/",0CAh,"o'"; 2752
        DB "!",02h,00h,"9",0CDh,0B6h,"/",11h,"Z",00h,0CDh,"7/",0CDh,03h,"/"; 2762
        DB 0C9h                     ; 2772

;---------------------------------------------------------------------------
; 1-4 közötti egységszám-e?
;---------------------------------------------------------------------------
VALIDDRV:
        LD HL,2                     ; 2773  210200
        ADD HL,SP                   ; 2776  39
        CALL LDW                    ; 2777  CDBC2F
        LD DE,1                     ; 277A  110100
        CALL C_GE                   ; 277D  CD382F
        JP Z,VD_1                   ; 2780  CA9027
        LD HL,2                     ; 2783  210200
        ADD HL,SP                   ; 2786  39
        CALL LDW                    ; 2787  CDBC2F
        LD DE,4                     ; 278A  110400
        CALL C_LE                   ; 278D  CD372F
VD_1:
        CALL C_BOOL                 ; 2790  CD032F
        RET                         ; 2793  C9
        DB "!",02h,00h,"9",0CDh,0BCh,"/",0CDh,0AEh,"/",0E5h,"!",04h,00h,"9",0CDh; 2794
        DB 0BCh,"/",0CDh,0F9h,".",0E5h,"!",04h,00h,"9",0CDh,0BCh,"/",0CDh,0Bh,"/"; 27A4
        DB 0C9h                     ; 27B4

;---------------------------------------------------------------------------
; Nagybetűsítés
;---------------------------------------------------------------------------
TOUPPER:
        LD HL,2                     ; 27B5  210200
        ADD HL,SP                   ; 27B8  39
        CALL LDB                    ; 27B9  CDB62F
        PUSH HL                     ; 27BC  E5
        CALL ISLOWER                ; 27BD  CD3127
        POP BC                      ; 27C0  C1
        LD A,H                      ; 27C1  7C
        OR L                        ; 27C2  B5
        JP Z,TU_1                   ; 27C3  CAD827
        LD HL,2                     ; 27C6  210200
        ADD HL,SP                   ; 27C9  39
        CALL LDB                    ; 27CA  CDB62F
        LD DE,0FF9Fh                ; 27CD  119FFF
        ADD HL,DE                   ; 27D0  19
        LD DE,0041h                 ; 27D1  114100
        ADD HL,DE                   ; 27D4  19
        JP TU_RET                   ; 27D5  C3DF27
TU_1:
        LD HL,2                     ; 27D8  210200
        ADD HL,SP                   ; 27DB  39
        CALL LDB                    ; 27DC  CDB62F
TU_RET:
        RET                         ; 27DF  C9
        DB "!",04h,00h,"9",0CDh,0BCh,"/",0E5h,"!",08h,00h,"9",0CDh,0BCh,"/",0D1h; 27E0
        DB 0CDh,"8/",0CAh,09h,"(!",06h,00h,"9",0CDh,0BCh,"/",0E5h,"!",04h; 27F0
        DB 00h,"9",0CDh,0BCh,"/",0D1h,0CDh,"8/",0CDh,03h,"/",0C9h; 2800

;---------------------------------------------------------------------------
; FISHC, amely hibánál kilép
;---------------------------------------------------------------------------
FISHX:
        LD HL,(FE_ERR)              ; 280D  2AE426
        PUSH HL                     ; 2810  E5
        LD HL,0Ch                   ; 2811  210C00
        ADD HL,SP                   ; 2814  39
        CALL LDW                    ; 2815  CDBC2F
        PUSH HL                     ; 2818  E5
        LD HL,0Ch                   ; 2819  210C00
        ADD HL,SP                   ; 281C  39
        CALL LDW                    ; 281D  CDBC2F
        PUSH HL                     ; 2820  E5
        LD HL,0Ch                   ; 2821  210C00
        ADD HL,SP                   ; 2824  39
        CALL LDW                    ; 2825  CDBC2F
        PUSH HL                     ; 2828  E5
        LD HL,0Ch                   ; 2829  210C00
        ADD HL,SP                   ; 282C  39
        CALL LDW                    ; 282D  CDBC2F
        PUSH HL                     ; 2830  E5
        LD HL,0Ch                   ; 2831  210C00
        ADD HL,SP                   ; 2834  39
        CALL LDW                    ; 2835  CDBC2F
        PUSH HL                     ; 2838  E5
        CALL FISHC                  ; 2839  CD6428
        POP BC                      ; 283C  C1
        POP BC                      ; 283D  C1
        POP BC                      ; 283E  C1
        POP BC                      ; 283F  C1
        POP BC                      ; 2840  C1
        LD (FE_ERR),HL              ; 2841  22E426
        LD HL,(FE_ERR)              ; 2844  2AE426
        LD A,H                      ; 2847  7C
        OR L                        ; 2848  B5
        JP Z,FX_1                   ; 2849  CA5728
        LD HL,(FE_ERR)              ; 284C  2AE426
        PUSH HL                     ; 284F  E5
        CALL EXIT                   ; 2850  CDB525
        POP BC                      ; 2853  C1
        JP FX_3                     ; 2854  C36128
FX_1:
        LD HL,0                     ; 2857  210000
FX_2:
        EX DE,HL                    ; 285A  EB
        POP HL                      ; 285B  E1
        LD (FE_ERR),HL              ; 285C  22E426
        EX DE,HL                    ; 285F  EB
        RET                         ; 2860  C9
FX_3:
        JP FX_2                     ; 2861  C35A28

;---------------------------------------------------------------------------
; FISH-HÍVÁS C-BŐL. FISHC(IX, HL, DE, BC, A). Ki: hibakód, a regiszterek az R_xx változókban
;---------------------------------------------------------------------------
FISHC:
        POP IY                      ; 2864  FDE1
        POP IX                      ; 2866  DDE1
        POP HL                      ; 2868  E1
        POP DE                      ; 2869  D1
        POP BC                      ; 286A  C1
        EX (SP),HL                  ; 286B  E3
        LD A,L                      ; 286C  7D
        POP HL                      ; 286D  E1
        PUSH AF                     ; 286E  F5
        PUSH BC                     ; 286F  C5
        PUSH DE                     ; 2870  D5
        PUSH HL                     ; 2871  E5
        PUSH IX                     ; 2872  DDE5
        PUSH IY                     ; 2874  FDE5
        CALL DOFISH                 ; 2876  CD8D28
        LD (R_IX),IX                ; 2879  DD224201
        LD (R_HL),HL                ; 287D  224001
        LD (R_DE),DE                ; 2880  ED533E01
        LD (R_BC),BC                ; 2884  ED433C01
        LD L,A                      ; 2888  6F
        LD H,0                      ; 2889  2600
        RET                         ; 288B  C9
        DB 0C9h                     ; 288C

;---------------------------------------------------------------------------
; FISH-hívás saját veremmel; .STOP esetén kilép
;---------------------------------------------------------------------------
DOFISH:
        LD (SAVESP),SP              ; 288D  ED73A228
        LD SP,29A4h                 ; 2891  31A429
        CALL FISH                   ; 2894  CD0800
        LD SP,(SAVESP)              ; 2897  ED7BA228
        CP 0F5h                     ; 289B  FEF5
        JP Z,DIE                    ; 289D  CAA529
        OR A                        ; 28A0  B7
        RET                         ; 28A1  C9
SAVESP:
        DB 00h                      ; 28A2
        DB 00h                      ; 28A3

; Verem a FISH-hívásokhoz; a fájlban egy szimbólumtábla maradványa van itt
FSTACK:
        DB "a",1Eh,00h,00h,00h,"M_SF_EXISTS"; 28A4
        DB 0AFh,"R",00h,00h,0Bh,"@",81h,1Eh,00h,00h,00h,"__SF_"; 28B4
        DB "EXISTS"                 ; 28C4
        DS 4,0                      ; 28CA
        DB 0Ch,0C0h,"a ",00h,00h,00h,"M_ROF_EXI"; 28CE
        DB "STS"                    ; 28DE
        DS 4,0                      ; 28E1
        DB 0Ch,"@",81h," ",00h,00h,00h,"__ROF_EXI"; 28E5
        DB "STS>S",00h,00h,0Bh,0C0h,"a",22h,00h,00h,00h,"M_"; 28F5
        DB "E_ST_SAMESS",00h,00h,0Bh,"@",81h; 2905
        DB 22h,00h,00h,00h,"__E_ST_SAME",18h; 2915
        DB "S",00h,00h,08h,0C0h,"a$",00h,00h,00h,"M_E_UW"; 2925
        DB "ER+S",00h,00h,08h,"@",81h,"$",00h,00h,00h,"__E"; 2935
        DB "_UWERhS",00h,00h,08h,0C0h,"a&",00h,00h,00h; 2945
        DB "M_E_URERyS",00h,00h,08h,"@",81h,"&"; 2955
        DB 00h,00h,00h,"__E_URER",0AEh,"S",00h,00h,0Ah; 2965
        DB 0C0h,"a(",00h,00h,00h,"M_E_N_FLOP"; 2975
        DB 0C0h,"S",00h,00h,0Ah,"@",81h,"(",00h,00h,00h,"__E_N"; 2985
        DB "_FLOP",8Ah,"S",00h,00h,06h,0C0h,"a*"; 2995
        DB 00h                      ; 29A2
        DB 00h                      ; 29A3
        DB 00h                      ; 29A4

;---------------------------------------------------------------------------
; KILÉPÉS A HIBAKÓDDAL; a félkész célfájlt előbb törli
;---------------------------------------------------------------------------
DIE:
        PUSH AF                     ; 29A5  F5
        LD HL,(TGTOPEN)             ; 29A6  2A4C01
        LD A,L                      ; 29A9  7D
        OR H                        ; 29AA  B4
        CALL NZ,DELTGT              ; 29AB  C4B629
        POP AF                      ; 29AE  F1
        LD B,A                      ; 29AF  47
        LD C,80h                    ; 29B0  0E80        BDOS 80h: kilépés hibakóddal
        JP BDOS                     ; 29B2  C30500
        DB 0C9h                     ; 29B5

;---------------------------------------------------------------------------
; A félkész célfájl lezárása és törlése
;---------------------------------------------------------------------------
DELTGT:
        LD HL,0Dh                   ; 29B6  210D00
        PUSH HL                     ; 29B9  E5
        LD HL,0                     ; 29BA  210000
        PUSH HL                     ; 29BD  E5
        LD HL,WFCB3                 ; 29BE  216D03
        PUSH HL                     ; 29C1  E5
        LD HL,0                     ; 29C2  210000
        PUSH HL                     ; 29C5  E5
        LD HL,0                     ; 29C6  210000
        PUSH HL                     ; 29C9  E5
        CALL FISHC                  ; 29CA  CD6428      FISH 0Dh: lezárás
        POP BC                      ; 29CD  C1
        POP BC                      ; 29CE  C1
        POP BC                      ; 29CF  C1
        POP BC                      ; 29D0  C1
        POP BC                      ; 29D1  C1
        LD A,H                      ; 29D2  7C
        OR L                        ; 29D3  B5
        JP NZ,DL_RET                ; 29D4  C2F329
        LD HL,8                     ; 29D7  210800
        PUSH HL                     ; 29DA  E5
        LD HL,0                     ; 29DB  210000
        PUSH HL                     ; 29DE  E5
        LD HL,WFCB3                 ; 29DF  216D03
        PUSH HL                     ; 29E2  E5
        LD HL,WFCB1                 ; 29E3  210D03
        PUSH HL                     ; 29E6  E5
        LD HL,0                     ; 29E7  210000
        PUSH HL                     ; 29EA  E5
        CALL FISHC                  ; 29EB  CD6428      FISH 08h: törlés
        POP BC                      ; 29EE  C1
        POP BC                      ; 29EF  C1
        POP BC                      ; 29F0  C1
        POP BC                      ; 29F1  C1
        POP BC                      ; 29F2  C1
DL_RET:
        RET                         ; 29F3  C9

;---------------------------------------------------------------------------
; DISKIO-HÍVÁS C-BŐL
; DISKC(puffer, szektorszám, kapcsolók, első szektor, sáv, oldal, egység, parancs); a STEP_RATE-et hozzáteszi
;---------------------------------------------------------------------------
DISKC:
        POP IY                      ; 29F4  FDE1
        POP IX                      ; 29F6  DDE1
        POP HL                      ; 29F8  E1
        POP DE                      ; 29F9  D1
        LD H,E                      ; 29FA  63
        POP DE                      ; 29FB  D1
        POP BC                      ; 29FC  C1
        LD D,C                      ; 29FD  51
        POP BC                      ; 29FE  C1
        EX (SP),HL                  ; 29FF  E3
        LD B,L                      ; 2A00  45
        POP HL                      ; 2A01  E1
        EX (SP),HL                  ; 2A02  E3
        LD A,L                      ; 2A03  7D
        POP HL                      ; 2A04  E1
        PUSH HL                     ; 2A05  E5
        PUSH HL                     ; 2A06  E5
        PUSH HL                     ; 2A07  E5
        PUSH HL                     ; 2A08  E5
        PUSH HL                     ; 2A09  E5
        PUSH HL                     ; 2A0A  E5
        PUSH HL                     ; 2A0B  E5
        PUSH HL                     ; 2A0C  E5
        PUSH IY                     ; 2A0D  FDE5
        EX AF,AF'                   ; 2A0F  08
        LD A,H                      ; 2A10  7C
        AND 0Ch                     ; 2A11  E60C
        LD H,A                      ; 2A13  67
        PUSH BC                     ; 2A14  C5
        PUSH DE                     ; 2A15  D5
        PUSH HL                     ; 2A16  E5
        LD B,0                      ; 2A17  0600
        LD E,22h                    ; 2A19  1E22
        LD A,1Ah                    ; 2A1B  3E1A        FISH 1Ah: rendszerváltozó
        CALL DOFISH                 ; 2A1D  CD8D28
        POP HL                      ; 2A20  E1
        JP NZ,DIE                   ; 2A21  C2A529
        LD A,D                      ; 2A24  7A
        POP DE                      ; 2A25  D1
        POP BC                      ; 2A26  C1
        AND 3                       ; 2A27  E603
        OR H                        ; 2A29  B4
        LD H,A                      ; 2A2A  67
        EX AF,AF'                   ; 2A2B  08
        CALL DISKIO                 ; 2A2C  CD1000
        LD H,0                      ; 2A2F  2600
        LD (IO_HL),HL               ; 2A31  22FF03
        LD L,A                      ; 2A34  6F
        RET                         ; 2A35  C9
        DB 0C9h,"*",06h,00h,"+",0C9h,0C9h; 2A36

;---------------------------------------------------------------------------
; Konzolállapot, hogy a CTRL-C megszakíthassa a formázást
;---------------------------------------------------------------------------
CHKBRK:
        LD C,0Bh                    ; 2A3D  0E0B        BDOS 0Bh: konzolállapot
        JP BDOS                     ; 2A3F  C30500
        DB 0C9h                     ; 2A42

;---------------------------------------------------------------------------
; Billentyűpuffer ürítése, gomb olvasása és kiírása
;---------------------------------------------------------------------------
GETCH:
        LD C,0Bh                    ; 2A43  0E0B        BDOS 0Bh: konzolállapot
        CALL BDOS                   ; 2A45  CD0500
        PUSH AF                     ; 2A48  F5
        LD C,8                      ; 2A49  0E08        BDOS 08h: gomb visszhang nélkül
        CALL BDOS                   ; 2A4B  CD0500
        LD L,A                      ; 2A4E  6F
        POP AF                      ; 2A4F  F1
        JR NZ,GETCH                 ; 2A50  20F1
        PUSH HL                     ; 2A52  E5
        LD A,L                      ; 2A53  7D
        CP 20h                      ; 2A54  FE20
        LD C,2                      ; 2A56  0E02        BDOS 02h: karakter kiírása
        LD E,A                      ; 2A58  5F
        CALL NZ,BDOS                ; 2A59  C40500
        LD E,0Dh                    ; 2A5C  1E0D
        LD C,2                      ; 2A5E  0E02        BDOS 02h: karakter kiírása
        CALL BDOS                   ; 2A60  CD0500
        LD E,0Ah                    ; 2A63  1E0A
        LD C,2                      ; 2A65  0E02        BDOS 02h: karakter kiírása
        CALL BDOS                   ; 2A67  CD0500
        POP HL                      ; 2A6A  E1
        LD H,0                      ; 2A6B  2600
        RET                         ; 2A6D  C9
        DB 0C9h                     ; 2A6E

;---------------------------------------------------------------------------
; BDOS 02h: karakter kiírása
;---------------------------------------------------------------------------
CONOUT:
        POP HL                      ; 2A6F  E1
        POP DE                      ; 2A70  D1
        PUSH DE                     ; 2A71  D5
        PUSH HL                     ; 2A72  E5
        LD C,2                      ; 2A73  0E02        BDOS 02h: karakter kiírása
        JP BDOS                     ; 2A75  C30500
        DB 0C9h                     ; 2A78

;---------------------------------------------------------------------------
; Egy karakter kiírása
;---------------------------------------------------------------------------
PUTCH:
        LD HL,2                     ; 2A79  210200
        ADD HL,SP                   ; 2A7C  39
        CALL LDW                    ; 2A7D  CDBC2F
        PUSH HL                     ; 2A80  E5
        CALL CONOUT                 ; 2A81  CD6F2A
        POP BC                      ; 2A84  C1
        RET                         ; 2A85  C9

;---------------------------------------------------------------------------
; Új sor
;---------------------------------------------------------------------------
NEWLINE:
        LD HL,0Ah                   ; 2A86  210A00
        PUSH HL                     ; 2A89  E5
        CALL PUTCH                  ; 2A8A  CD792A
        POP BC                      ; 2A8D  C1
        LD HL,0Dh                   ; 2A8E  210D00
        PUSH HL                     ; 2A91  E5
        CALL PUTCH                  ; 2A92  CD792A
        POP BC                      ; 2A95  C1
        RET                         ; 2A96  C9

;---------------------------------------------------------------------------
; 0-val lezárt szöveg kiírása
;---------------------------------------------------------------------------
PUTS:
        LD HL,2                     ; 2A97  210200
        ADD HL,SP                   ; 2A9A  39
        CALL LDW                    ; 2A9B  CDBC2F
        LD A,(HL)                   ; 2A9E  7E
        OR A                        ; 2A9F  B7
        JP Z,PS_RET                 ; 2AA0  CABB2A
        LD HL,2                     ; 2AA3  210200
        ADD HL,SP                   ; 2AA6  39
        PUSH HL                     ; 2AA7  E5
        CALL LDW                    ; 2AA8  CDBC2F
        INC HL                      ; 2AAB  23
        CALL STW                    ; 2AAC  CDC12F
        DEC HL                      ; 2AAF  2B
        CALL LDB                    ; 2AB0  CDB62F
        PUSH HL                     ; 2AB3  E5
        CALL PUTCH                  ; 2AB4  CD792A
        POP BC                      ; 2AB7  C1
        JP PUTS                     ; 2AB8  C3972A
PS_RET:
        RET                         ; 2ABB  C9

;---------------------------------------------------------------------------
; n darab szóköz
;---------------------------------------------------------------------------
SPACES:
        LD HL,2                     ; 2ABC  210200
        ADD HL,SP                   ; 2ABF  39
        PUSH HL                     ; 2AC0  E5
        CALL LDW                    ; 2AC1  CDBC2F
        DEC HL                      ; 2AC4  2B
        CALL STW                    ; 2AC5  CDC12F
        INC HL                      ; 2AC8  23
        LD A,H                      ; 2AC9  7C
        OR L                        ; 2ACA  B5
        JP Z,SP_RET                 ; 2ACB  CAD92A
        LD HL,0020h                 ; 2ACE  212000
        PUSH HL                     ; 2AD1  E5
        CALL PUTCH                  ; 2AD2  CD792A
        POP BC                      ; 2AD5  C1
        JP SPACES                   ; 2AD6  C3BC2A
SP_RET:
        RET                         ; 2AD9  C9

;---------------------------------------------------------------------------
; Üzenet kiírása sorszám szerint
;---------------------------------------------------------------------------
PRTMSG:
        LD HL,2                     ; 2ADA  210200
        ADD HL,SP                   ; 2ADD  39
        CALL LDW                    ; 2ADE  CDBC2F
        PUSH HL                     ; 2AE1  E5
        CALL GETMSG                 ; 2AE2  CDF22A
        POP BC                      ; 2AE5  C1
        LD (V26E6),HL               ; 2AE6  22E626
        LD HL,(V26E6)               ; 2AE9  2AE626
        PUSH HL                     ; 2AEC  E5
        CALL PUTS                   ; 2AED  CD972A
        POP BC                      ; 2AF0  C1
        RET                         ; 2AF1  C9

;---------------------------------------------------------------------------
; Üzenet címe sorszám szerint
;---------------------------------------------------------------------------
GETMSG:
        POP HL                      ; 2AF2  E1
        POP DE                      ; 2AF3  D1
        PUSH DE                     ; 2AF4  D5
        PUSH HL                     ; 2AF5  E5
        LD A,E                      ; 2AF6  7B
        JP FINDMSG                  ; 2AF7  C3992E
        DB 0C9h                     ; 2AFA

;---------------------------------------------------------------------------
; Szám kiírása tízes számrendszerben (önmagát hívja)
;---------------------------------------------------------------------------
PRTNUM:
        LD HL,2                     ; 2AFB  210200
        ADD HL,SP                   ; 2AFE  39
        CALL LDW                    ; 2AFF  CDBC2F
        LD DE,0FFF6h                ; 2B02  11F6FF
        ADD HL,DE                   ; 2B05  19
        JP C,PN_1                   ; 2B06  DA1C2B
        LD HL,2                     ; 2B09  210200
        ADD HL,SP                   ; 2B0C  39
        CALL LDW                    ; 2B0D  CDBC2F
        LD DE,0030h                 ; 2B10  113000
        ADD HL,DE                   ; 2B13  19
        PUSH HL                     ; 2B14  E5
        CALL PUTCH                  ; 2B15  CD792A
        POP BC                      ; 2B18  C1
        JP PN_RET                   ; 2B19  C3472B
PN_1:
        LD HL,2                     ; 2B1C  210200
        ADD HL,SP                   ; 2B1F  39
        CALL LDW                    ; 2B20  CDBC2F
        EX DE,HL                    ; 2B23  EB
        LD HL,0Ah                   ; 2B24  210A00
        CALL C_UDIV                 ; 2B27  CDFF2F
        PUSH HL                     ; 2B2A  E5
        CALL PRTNUM                 ; 2B2B  CDFB2A
        POP BC                      ; 2B2E  C1
        LD HL,2                     ; 2B2F  210200
        ADD HL,SP                   ; 2B32  39
        CALL LDW                    ; 2B33  CDBC2F
        EX DE,HL                    ; 2B36  EB
        LD HL,0Ah                   ; 2B37  210A00
        CALL C_UDIV                 ; 2B3A  CDFF2F
        EX DE,HL                    ; 2B3D  EB
        LD DE,0030h                 ; 2B3E  113000
        ADD HL,DE                   ; 2B41  19
        PUSH HL                     ; 2B42  E5
        CALL PUTCH                  ; 2B43  CD792A
        POP BC                      ; 2B46  C1
PN_RET:
        RET                         ; 2B47  C9

; ÜZENETTÁBLA: hossz, azonosító, szöveg, 0. Lezárás: FFh
MSGTAB:
        DB 2,01h                    ; 2B48
        DB "Yy",0                   ; 2B4A
        DB 2,02h                    ; 2B4D
        DB "Nn",0                   ; 2B4F
        DB 5,03h                    ; 2B52
        DB " file",0                ; 2B54
        DB 6,04h                    ; 2B5A
        DB " files",0               ; 2B5C
        DB 7,05h                    ; 2B63
        DB " copied",0              ; 2B65
        DB 28,06h                   ; 2B6D
        DB "Enter source drive or path: ",0; 2B6F
        DB 28,07h                   ; 2B8C
        DB "Enter target drive or path: ",0; 2B8E
        DB 20,08h                   ; 2BAB
        DB "Enter target drive: ",0 ; 2BAD
        DB 35,09h                   ; 2BC2
        DB "Target disk is a formatted DOS disk",0; 2BC4
        DB 17,0Ah                   ; 2BE8
        DB ": Volume name is ",0    ; 2BEA
        DB 39,0Bh                   ; 2BFC
        DB "Target disk is a formatted non-DOS disk",0; 2BFE
        DB 45,0Ch                   ; 2C26
        DB "Are you sure you wish to overwrite it (Y/N)? ",0; 2C28
        DB 6,0Dh                    ; 2C56
        DB "system",0               ; 2C58
        DB 6,0Eh                    ; 2C5F
        DB "hidden",0               ; 2C61
        DB 9,0Fh                    ; 2C68
        DB "read only",0            ; 2C6A
        DB 24,10h                   ; 2C74
        DB " - File exists on target",0; 2C76
        DB 29,11h                   ; 2C8F
        DB " - Directory exists on target",0; 2C91
        DB 31,12h                   ; 2CAF
        DB " - System file exists on target",0; 2CB1
        DB 34,13h                   ; 2CD1
        DB " - Read only file exists on target",0; 2CD3
        DB 40,14h                   ; 2CF6
        DB "*** Source and target are the same drive",0; 2CF8
        DB 44,15h                   ; 2D21
        DB "*** Unrecoverable write error on target disk",0; 2D23
        DB 43,16h                   ; 2D50
        DB "*** Unrecoverable read error on target disk",0; 2D52
        DB 24,17h                   ; 2D7E
        DB "*** Cannot format target",0; 2D80
        DB 48,18h                   ; 2D99
        DB "*** No path should be specified for target drive",0; 2D9B
        DB 32,19h                   ; 2DCC
        DB "*** Target disk has been removed",0; 2DCE
        DB 39,1Ah                   ; 2DEF
        DB "*** Error whilst formatting target disk",0; 2DF1
        DB 34,1Bh                   ; 2E19
        DB "*** Target disk is write protected",0; 2E1B
        DB 27,1Ch                   ; 2E3E
        DB "*** No disk in target drive",0; 2E40
        DB 27,1Dh                   ; 2E5C
        DB "*** Invalid source pathname",0; 2E5E
        DB 27,1Eh                   ; 2E7A
        DB "*** Invalid target pathname",0; 2E7C
        DB 0FFh                     ; 2E98              lezárás

;---------------------------------------------------------------------------
; Az A sorszámú üzenet címe HL-be
;---------------------------------------------------------------------------
FINDMSG:
        PUSH BC                     ; 2E99  C5
        LD HL,MSGTAB                ; 2E9A  21482B
        LD BC,0                     ; 2E9D  010000
FM_1:
        ADD HL,BC                   ; 2EA0  09
        LD C,(HL)                   ; 2EA1  4E
        INC C                       ; 2EA2  0C
        SCF                         ; 2EA3  37
        JR Z,FM_2                   ; 2EA4  2805
        INC HL                      ; 2EA6  23
        CP (HL)                     ; 2EA7  BE
        INC HL                      ; 2EA8  23
        JR NZ,FM_1                  ; 2EA9  20F5
FM_2:
        POP BC                      ; 2EAB  C1
        RET                         ; 2EAC  C9

; Üzenetsorszám-konstansok
MSGNO:
        DW 0003h                    ; 2EAD
V2EAF:
        DW 0004h                    ; 2EAF
V2EB1:
        DW BDOS                     ; 2EB1
V2EB3:
        DW MEMTOP                   ; 2EB3
V2EB5:
        DW 0007h                    ; 2EB5
V2EB7:
        DW FISH                     ; 2EB7
V2EB9:
        DW 000Bh                    ; 2EB9
V2EBB:
        DW 0009h                    ; 2EBB
V2EBD:
        DW 000Ah                    ; 2EBD
V2EBF:
        DW 000Ch                    ; 2EBF
V2EC1:
        DW 000Dh                    ; 2EC1
V2EC3:
        DW 000Eh                    ; 2EC3
V2EC5:
        DW 000Fh                    ; 2EC5
V2EC7:
        DW DISKIO                   ; 2EC7
V2EC9:
        DW 0011h                    ; 2EC9
V2ECB:
        DW 0012h                    ; 2ECB
V2ECD:
        DW 0013h                    ; 2ECD
V2ECF:
        DW 0014h                    ; 2ECF
V2ED1:
        DW 0015h                    ; 2ED1
V2ED3:
        DW 0016h                    ; 2ED3
V2ED5:
        DW 0017h                    ; 2ED5
V2ED7:
        DW 0018h                    ; 2ED7
V2ED9:
        DW 0019h                    ; 2ED9
V2EDB:
        DW 001Ah                    ; 2EDB
V2EDD:
        DW 001Bh                    ; 2EDD
V2EDF:
        DW 001Ch                    ; 2EDF
V2EE1:
        DW 001Dh                    ; 2EE1
V2EE3:
        DW 001Eh                    ; 2EE3
        DB 0C1h,0D1h,0C5h,"}",0B3h,"o|",0B2h,"g",0C9h,0C1h,0D1h,0C5h,"}",0ABh,"o"; 2EE5
        DB "|",0AAh,"g",0C9h,0C1h,0D1h,0C5h,"}",0A3h,"o|",0A2h,"g",0C9h; 2EF5

;---------------------------------------------------------------------------
; HL = (HL != 0)
;---------------------------------------------------------------------------
C_BOOL:
        LD A,H                      ; 2F03  7C
        OR L                        ; 2F04  B5
        RET Z                       ; 2F05  C8
        LD HL,0                     ; 2F06  210000
C_ONE:
        INC L                       ; 2F09  2C
        RET                         ; 2F0A  C9

;---------------------------------------------------------------------------
; Összehasonlítások: HL = 1, ha igaz, ZF = 1, ha hamis
;---------------------------------------------------------------------------
C_EQ:
        POP BC                      ; 2F0B  C1
        POP DE                      ; 2F0C  D1
        PUSH BC                     ; 2F0D  C5
        LD A,H                      ; 2F0E  7C
        CP D                        ; 2F0F  BA
        LD A,L                      ; 2F10  7D
        LD HL,0                     ; 2F11  210000
        JP NZ,L2F1D                 ; 2F14  C21D2F
        CP E                        ; 2F17  BB
        JP NZ,L2F1D                 ; 2F18  C21D2F
        INC L                       ; 2F1B  2C
        RET                         ; 2F1C  C9
L2F1D:
        XOR A                       ; 2F1D  AF
        RET                         ; 2F1E  C9

;---------------------------------------------------------------------------
; HL = !HL
;---------------------------------------------------------------------------
C_NOT:
        LD A,H                      ; 2F1F  7C
        OR L                        ; 2F20  B5
        JP Z,C_ONE                  ; 2F21  CA092F
        LD HL,0                     ; 2F24  210000
        XOR A                       ; 2F27  AF
        RET                         ; 2F28  C9
C_NE:
        POP BC                      ; 2F29  C1
        POP DE                      ; 2F2A  D1
        PUSH BC                     ; 2F2B  C5
        LD A,H                      ; 2F2C  7C
        CP D                        ; 2F2D  BA
        LD A,L                      ; 2F2E  7D
        LD HL,1                     ; 2F2F  210100
        RET NZ                      ; 2F32  C0
        CP E                        ; 2F33  BB
        RET NZ                      ; 2F34  C0
        DEC L                       ; 2F35  2D
        RET                         ; 2F36  C9
C_LE:
        EX DE,HL                    ; 2F37  EB          előjeles
C_GE:
        LD A,D                      ; 2F38  7A
        CP H                        ; 2F39  BC
        JP NZ,C_GT                  ; 2F3A  C2492F
        LD A,E                      ; 2F3D  7B
        CP L                        ; 2F3E  BD
        JP NZ,C_CMP1                ; 2F3F  C2542F
        LD HL,0                     ; 2F42  210000
        INC L                       ; 2F45  2C
        RET                         ; 2F46  C9
C_LT:
        EX DE,HL                    ; 2F47  EB
C_LT2:
        LD A,D                      ; 2F48  7A
C_GT:
        XOR H                       ; 2F49  AC
        JP M,C_CMP3                 ; 2F4A  FA5A2F
        LD A,D                      ; 2F4D  7A
        CP H                        ; 2F4E  BC
        JP NZ,C_CMP1                ; 2F4F  C2542F
        LD A,E                      ; 2F52  7B
        CP L                        ; 2F53  BD
C_CMP1:
        LD HL,1                     ; 2F54  210100
        RET C                       ; 2F57  D8
C_CMP2:
        DEC L                       ; 2F58  2D
        RET                         ; 2F59  C9
C_CMP3:
        LD A,H                      ; 2F5A  7C
        AND A                       ; 2F5B  A7
        LD HL,1                     ; 2F5C  210100
        JP M,C_CMP2                 ; 2F5F  FA582F
        OR L                        ; 2F62  B5
        RET                         ; 2F63  C9

;---------------------------------------------------------------------------
; Előjeles összehasonlítás állandóval: CF=1, ha HL >= 8000h - DE
;---------------------------------------------------------------------------
C_CMPK:
        LD A,H                      ; 2F64  7C
        XOR 80h                     ; 2F65  EE80
        LD H,A                      ; 2F67  67
        ADD HL,DE                   ; 2F68  19
        RET                         ; 2F69  C9
C_UGE:
        EX DE,HL                    ; 2F6A  EB          előjel nélküli
        LD A,H                      ; 2F6B  7C
        CP D                        ; 2F6C  BA
        JP NZ,C_UG1                 ; 2F6D  C2722F
        LD A,L                      ; 2F70  7D
        CP E                        ; 2F71  BB
C_UG1:
        LD HL,1                     ; 2F72  210100
        JP NC,C_UG2                 ; 2F75  D27A2F
        DEC L                       ; 2F78  2D
        RET                         ; 2F79  C9
C_UG2:
        OR L                        ; 2F7A  B5
        RET                         ; 2F7B  C9
C_ULT:
        EX DE,HL                    ; 2F7C  EB
        LD A,D                      ; 2F7D  7A
        CP H                        ; 2F7E  BC
        JP NZ,C_UL1                 ; 2F7F  C2842F
        LD A,E                      ; 2F82  7B
        CP L                        ; 2F83  BD
C_UL1:
        LD HL,1                     ; 2F84  210100
        RET C                       ; 2F87  D8
        DEC L                       ; 2F88  2D
        RET                         ; 2F89  C9
        DB 0EBh,"|",17h,1Dh,0F8h,"|",1Fh,"g}",1Fh,"o",0C3h,8Bh,"/",0EBh,0AFh; 2F8A
        DB 0C3h,8Dh,"/",0EBh,1Dh,0F8h,")",0C3h,9Eh,"/"; 2F9A

;---------------------------------------------------------------------------
; HL = verem - HL
;---------------------------------------------------------------------------
C_SUB:
        POP BC                      ; 2FA4  C1
        POP DE                      ; 2FA5  D1
        PUSH BC                     ; 2FA6  C5
        LD A,E                      ; 2FA7  7B
        SUB L                       ; 2FA8  95
        LD L,A                      ; 2FA9  6F
        LD A,D                      ; 2FAA  7A
        SBC A,H                     ; 2FAB  9C
        LD H,A                      ; 2FAC  67
        RET                         ; 2FAD  C9

;---------------------------------------------------------------------------
; HL = -HL
;---------------------------------------------------------------------------
C_NEG:
        DEC HL                      ; 2FAE  2B
        LD A,H                      ; 2FAF  7C
        CPL                         ; 2FB0  2F
        LD H,A                      ; 2FB1  67
        LD A,L                      ; 2FB2  7D
        CPL                         ; 2FB3  2F
        LD L,A                      ; 2FB4  6F
        RET                         ; 2FB5  C9

;---------------------------------------------------------------------------
; HL = előjeles bájt a (HL) címről
;---------------------------------------------------------------------------
LDB:
        LD A,(HL)                   ; 2FB6  7E
C_SXT:
        LD L,A                      ; 2FB7  6F
        RLCA                        ; 2FB8  07
        SBC A,A                     ; 2FB9  9F
        LD H,A                      ; 2FBA  67
        RET                         ; 2FBB  C9

;---------------------------------------------------------------------------
; HL = szó a (HL) címről
;---------------------------------------------------------------------------
LDW:
        LD A,(HL)                   ; 2FBC  7E
        INC HL                      ; 2FBD  23
        LD H,(HL)                   ; 2FBE  66
        LD L,A                      ; 2FBF  6F
        RET                         ; 2FC0  C9

;---------------------------------------------------------------------------
; HL tárolása a veremben lévő címre
;---------------------------------------------------------------------------
STW:
        EX DE,HL                    ; 2FC1  EB
        POP HL                      ; 2FC2  E1
        EX (SP),HL                  ; 2FC3  E3
        LD (HL),E                   ; 2FC4  73
        INC HL                      ; 2FC5  23
        LD (HL),D                   ; 2FC6  72
        EX DE,HL                    ; 2FC7  EB
        RET                         ; 2FC8  C9

;---------------------------------------------------------------------------
; ELÁGAZÁSI TÁBLA: a hívás után (cél, érték) párok, 0, majd az alapértelmezett ág
;---------------------------------------------------------------------------
C_SWITCH:
        EX DE,HL                    ; 2FC9  EB
        POP HL                      ; 2FCA  E1
SW_1:
        LD C,(HL)                   ; 2FCB  4E
        INC HL                      ; 2FCC  23
        LD B,(HL)                   ; 2FCD  46
        INC HL                      ; 2FCE  23
        LD A,B                      ; 2FCF  78
        OR C                        ; 2FD0  B1
        JP Z,SW_2                   ; 2FD1  CAE22F
        LD A,(HL)                   ; 2FD4  7E
        INC HL                      ; 2FD5  23
        CP E                        ; 2FD6  BB
        LD A,(HL)                   ; 2FD7  7E
        INC HL                      ; 2FD8  23
        JP NZ,SW_1                  ; 2FD9  C2CB2F
        CP D                        ; 2FDC  BA
        JP NZ,SW_1                  ; 2FDD  C2CB2F
        LD H,B                      ; 2FE0  60
        LD L,C                      ; 2FE1  69
SW_2:
        JP (HL)                     ; 2FE2  E9

;---------------------------------------------------------------------------
; Szorzás (nem használt)
;---------------------------------------------------------------------------
C_MUL:
        LD B,H                      ; 2FE3  44
        LD C,L                      ; 2FE4  4D
        LD HL,0                     ; 2FE5  210000
        LD A,D                      ; 2FE8  7A
        OR A                        ; 2FE9  B7
        LD A,10h                    ; 2FEA  3E10
        JP NZ,L2FF2                 ; 2FEC  C2F22F
        LD D,E                      ; 2FEF  53
        LD E,H                      ; 2FF0  5C
        RRCA                        ; 2FF1  0F
L2FF2:
        ADD HL,HL                   ; 2FF2  29
        EX DE,HL                    ; 2FF3  EB
        ADD HL,HL                   ; 2FF4  29
        EX DE,HL                    ; 2FF5  EB
        JP NC,L2FFA                 ; 2FF6  D2FA2F
        ADD HL,BC                   ; 2FF9  09
L2FFA:
        DEC A                       ; 2FFA  3D
        JP NZ,L2FF2                 ; 2FFB  C2F22F
        RET                         ; 2FFE  C9

;---------------------------------------------------------------------------
; OSZTÁS: HL = DE / HL, DE = maradék
;---------------------------------------------------------------------------
C_UDIV:
        XOR A                       ; 2FFF  AF
        PUSH AF                     ; 3000  F5
        JP DV_1                     ; 3001  C30F30
C_DIV:
        LD A,D                      ; 3004  7A          előjeles osztás
        XOR H                       ; 3005  AC
        PUSH AF                     ; 3006  F5
        XOR H                       ; 3007  AC
        EX DE,HL                    ; 3008  EB
        CALL M,C_NEG                ; 3009  FCAE2F
        EX DE,HL                    ; 300C  EB
        LD A,H                      ; 300D  7C
        OR A                        ; 300E  B7
DV_1:
        CALL P,C_NEG                ; 300F  F4AE2F
        LD C,L                      ; 3012  4D
        LD B,H                      ; 3013  44
        LD HL,0                     ; 3014  210000
        LD A,B                      ; 3017  78
        INC A                       ; 3018  3C
        JP NZ,DV_2                  ; 3019  C22330
        LD A,D                      ; 301C  7A
        ADD A,C                     ; 301D  81
        LD A,10h                    ; 301E  3E10
        JP C,DV_3                   ; 3020  DA2830
DV_2:
        LD L,D                      ; 3023  6A
        LD D,E                      ; 3024  53
        LD E,H                      ; 3025  5C
        LD A,8                      ; 3026  3E08
DV_3:
        ADD HL,HL                   ; 3028  29
        EX DE,HL                    ; 3029  EB
        ADD HL,HL                   ; 302A  29
        EX DE,HL                    ; 302B  EB
        JP NC,DV_4                  ; 302C  D23030
        INC HL                      ; 302F  23
DV_4:
        PUSH HL                     ; 3030  E5
        ADD HL,BC                   ; 3031  09
        POP HL                      ; 3032  E1
        JP NC,DV_5                  ; 3033  D23830
        ADD HL,BC                   ; 3036  09
        INC DE                      ; 3037  13
DV_5:
        DEC A                       ; 3038  3D
        JP NZ,DV_3                  ; 3039  C22830
        EX DE,HL                    ; 303C  EB
        POP AF                      ; 303D  F1
        RET P                       ; 303E  F0
        EX DE,HL                    ; 303F  EB
        CALL C_NEG                  ; 3040  CDAE2F
        EX DE,HL                    ; 3043  EB
        JP C_NEG                    ; 3044  C3AE2F
        DB 0C9h                     ; 3047
        DB 00h                      ; 3048

;---------------------------------------------------------------------------
; BELÉPÉSI PONT: verem és kupac beállítása, főfüggvény, kilépés
;---------------------------------------------------------------------------
START:
        LD SP,389Dh                 ; 3049  319D38
        LD HL,389Eh                 ; 304C  219E38
        LD (HEAP),HL                ; 304F  229130
        CALL MAIN                   ; 3052  CD1007
        LD HL,0                     ; 3055  210000

;---------------------------------------------------------------------------
; BEFEJEZÉS: az ABORT-szubrutin törlése, majd BDOS 80h
;---------------------------------------------------------------------------
QUIT:
        PUSH HL                     ; 3058  E5
        LD DE,0                     ; 3059  110000
        LD C,82h                    ; 305C  0E82        BDOS 82h: ABORT szubrutin
        CALL BDOS                   ; 305E  CD0500
        POP HL                      ; 3061  E1
        LD B,L                      ; 3062  45
        LD C,80h                    ; 3063  0E80        BDOS 80h: kilépés hibakóddal
        CALL BDOS                   ; 3065  CD0500
        RST 0                       ; 3068  C7
        RET                         ; 3069  C9

;---------------------------------------------------------------------------
; MEMÓRIAFOGLALÁS A KUPACON. SBRK(méret); FFFFh = nincs elég
;---------------------------------------------------------------------------
SBRK:
        POP DE                      ; 306A  D1
        POP BC                      ; 306B  C1
        PUSH BC                     ; 306C  C5
        PUSH DE                     ; 306D  D5
        LD HL,(HEAP)                ; 306E  2A9130
        PUSH HL                     ; 3071  E5
        LD D,H                      ; 3072  54
        LD E,L                      ; 3073  5D
        ADD HL,BC                   ; 3074  09
        PUSH HL                     ; 3075  E5
        PUSH HL                     ; 3076  E5
        CALL C_ULT                  ; 3077  CD7C2F
        POP DE                      ; 307A  D1
        JR NZ,SK_1                  ; 307B  2007
        LD HL,(0006h)               ; 307D  2A0600
        DEC HL                      ; 3080  2B
        CALL C_UGE                  ; 3081  CD6A2F
SK_1:
        POP DE                      ; 3084  D1
        POP BC                      ; 3085  C1
        LD HL,0FFFFh                ; 3086  21FFFF
        RET NZ                      ; 3089  C0
        EX DE,HL                    ; 308A  EB
        LD (HEAP),HL                ; 308B  229130
        PUSH BC                     ; 308E  C5
        POP HL                      ; 308F  E1
        RET                         ; 3090  C9
HEAP:
        DB 00h,00h,0C9h             ; 3091

;---------------------------------------------------------------------------
; A kupac visszaállítása. BRK(cím)
;---------------------------------------------------------------------------
BRK:
        POP DE                      ; 3094  D1
        POP HL                      ; 3095  E1
        PUSH HL                     ; 3096  E5
        PUSH DE                     ; 3097  D5
        LD (HEAP),HL                ; 3098  229130
        RET                         ; 309B  C9
        DB 0C9h                     ; 309C
        DS 2048,0                   ; 309D
        DB 0C9h,0C9h                ; 389D
        DS 97,0                     ; 389F

        END
