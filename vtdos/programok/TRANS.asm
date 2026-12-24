;===========================================================================
; TRANS.COM 1.2 - karakterátalakító fájlmásoló a VT-DOS-hoz (Copyright 1987 IS Systems Ltd.)
; Kommentelt disassembly. Eredeti: UTILS\TRANS.COM, 3328 bájt, MD5 fdc87b1be835dd204ee47f183f0e3425
;
; Formátum: TRANS forrás [/A] [/H] [cél [/A] [/C] [/T átalakítás]]
; Fordítás: sjasmplus --raw=TRANS.NEW TRANS.asm  (az eredetivel bájtra azonos fájlt ad)
;
; Memória betöltés után: 0100h-0E00h a program (a végén a kinullázott munkaterülettel),
; 0DEDh-től a (0006h) címig a fájlpuffer. A másoló rész a COMMAND.COM COPY parancsának rokona.
; A 48 bájtos FISH FCB-k leírása: tvcvt-doskompfdiszk.md, 5.3.4.3. fejezet.
;===========================================================================

BDOS         EQU 0005h              ; VT-BDOS belépési pont, C = funkció
MEMTOP       EQU 0006h              ; a szabad memória teteje
FISH         EQU 0008h              ; VT-DOS fájlkezelő, A = funkció
LOADPATH     EQU 003Eh              ; mutató a program betöltési útvonalára
CMDTAIL      EQU 0040h              ; mutató a parancssor paramétereire
SELFCOPY_CHK EQU 0DFF3h             ; diszk-RAM: FFh = a létrehozás ne engedje a fájl önmagára másolását
OPTIONS      EQU 0797h              ; utasítás belsejébe mutat
OPT_NONE     EQU 07B9h              ; közbülső belépés: DEC DE / XOR A
LAF1B        EQU 0AF1Bh

        ORG 0100h

        JP START                    ; 0100  C34501

; Azonosító szöveg a TYPE parancsnak (1Ah = szövegvég)
IDENT:
        DB 1Bh,"l",0Dh,"VT-DOS TRANS "; 0103
        DB "1.2",0Dh,0Ah,"Copyright ("; 0113
        DB "1987) IS Systems"       ; 0123
        DB " Ltd.",0Dh,0Ah,1Ah      ; 0133

; Az átalakítási fájl alapértelmezett neve
DEFNAME:
        DB "TRANS.DAT"              ; 013B
        DB 00h                      ; 0144

;---------------------------------------------------------------------------
; FŐPROGRAM
;---------------------------------------------------------------------------
START:
        LD SP,0DECh                 ; 0145  31EC0D
        LD HL,(0040h)               ; 0148  2A4000      a paramétersor másolása (legfeljebb 128 bájt)
        LD DE,CMDLINE               ; 014B  116D0A
        LD B,80h                    ; 014E  0680
L0150:
        LD A,(HL)                   ; 0150  7E
        LD (DE),A                   ; 0151  12
        OR A                        ; 0152  B7
        JR Z,L0159                  ; 0153  2804
        INC HL                      ; 0155  23
        INC DE                      ; 0156  13
        DJNZ L0150                  ; 0157  10F7
L0159:
        LD HL,(003Eh)               ; 0159  2A3E00      a betöltési útvonal másolása (legfeljebb 64 bájt)
        LD DE,LOADPATHBUF           ; 015C  112D0A
        LD B,40h                    ; 015F  0640
L0161:
        LD A,(HL)                   ; 0161  7E
        LD (DE),A                   ; 0162  12
        OR A                        ; 0163  B7
        JR Z,L016A                  ; 0164  2804
        INC HL                      ; 0166  23
        INC DE                      ; 0167  13
        DJNZ L0161                  ; 0168  10F7
L016A:
        CALL INIT                   ; 016A  CD6C03
        LD HL,CMDLINE               ; 016D  216D0A      a parancssor nagybetűsítése közben a /C és a /T keresése
OPTSCAN:
        LD A,(HL)                   ; 0170  7E
        CALL UPCASE                 ; 0171  CDFA08
        LD (HL),A                   ; 0174  77
        OR A                        ; 0175  B7
        JP Z,NO_T                   ; 0176  CA8E03
        INC HL                      ; 0179  23
        CP 2Fh                      ; 017A  FE2F        '/'
        JR NZ,OPTSCAN               ; 017C  20F2
        LD A,(HL)                   ; 017E  7E
        CALL UPCASE                 ; 017F  CDFA08
        CP 43h                      ; 0182  FE43        'C'
        JR NZ,OPT_T                 ; 0184  200A
        PUSH HL                     ; 0186  E5
        LD HL,OPTS                  ; 0187  21140A      /C: kis- és nagybetű különbözik
        SET 5,(HL)                  ; 018A  CBEE
        POP HL                      ; 018C  E1
        INC HL                      ; 018D  23
        JR OPTSCAN                  ; 018E  18E0
OPT_T:
        CP 54h                      ; 0190  FE54        'T'
        INC HL                      ; 0192  23
        JR NZ,OPTSCAN               ; 0193  20DB
        LD A,(TFLAG)                ; 0195  3A120A
        OR 1                        ; 0198  F601
        LD (TFLAG),A                ; 019A  32120A
        DEC HL                      ; 019D  2B
        DEC HL                      ; 019E  2B
        XOR A                       ; 019F  AF          a parancssor itt véget ér a másoló rész számára
        LD (HL),A                   ; 01A0  77
        INC HL                      ; 01A1  23
        INC HL                      ; 01A2  23
        PUSH HL                     ; 01A3  E5
FINDEQ:
        LD A,(HL)                   ; 01A4  7E          van-e "=" a /T után?
        OR A                        ; 01A5  B7
        JP Z,FROMFILE               ; 01A6  CA4602      nincs: fájlnév (vagy semmi) áll itt
        CP 3Dh                      ; 01A9  FE3D
        INC HL                      ; 01AB  23
        JR NZ,FINDEQ                ; 01AC  20F6
        POP HL                      ; 01AE  E1

;---------------------------------------------------------------------------
; PARANCSSORBAN MEGADOTT ÁTALAKÍTÁSOK: betű = egy vagy két karakter, vesszővel elválasztva
;---------------------------------------------------------------------------
INLINE:
        CALL SKIPBL                 ; 01AF  CD2608
        JP Z,DOCOPY                 ; 01B2  CA9803      kész: mehet a másolás
        LD A,(HL)                   ; 01B5  7E
        LD E,A                      ; 01B6  5F          E = az átalakítandó karakter
        INC HL                      ; 01B7  23
        CALL SKIPBL                 ; 01B8  CD2608
        JR Z,BADTRANS               ; 01BB  2824
        LD A,(HL)                   ; 01BD  7E
        CP 3Dh                      ; 01BE  FE3D
        JR NZ,BADTRANS              ; 01C0  201F
        INC HL                      ; 01C2  23
        CALL SKIPBL                 ; 01C3  CD2608
        JR Z,BADTRANS               ; 01C6  2819
        LD A,(HL)                   ; 01C8  7E          B = első új karakter, C = második (0 = nincs)
        LD B,A                      ; 01C9  47
        XOR A                       ; 01CA  AF
        LD C,A                      ; 01CB  4F
        LD D,A                      ; 01CC  57
        CALL SETTRANS               ; 01CD  CDEB01      egyelőre egykarakteres csere
        INC HL                      ; 01D0  23
        CALL SEPAR                  ; 01D1  CD2702
        JR NC,INLINE                ; 01D4  30D9
        LD A,(HL)                   ; 01D6  7E
        LD C,A                      ; 01D7  4F
        CALL SETTRANS               ; 01D8  CDEB01
        INC HL                      ; 01DB  23
        CALL SEPAR                  ; 01DC  CD2702
        JR NC,INLINE                ; 01DF  30CE
BADTRANS:
        LD A,1                      ; 01E1  3E01        1. üzenet: "Invalid transformation"
        CALL PRTMSG                 ; 01E3  CD6808
        LD A,1Fh                    ; 01E6  3E1F        kilépés 1Fh kóddal (a parancsértelmező nem ír ki hozzá üzenetet)
        JP EXIT                     ; 01E8  C3E504

;---------------------------------------------------------------------------
; ÁTALAKÍTÁS BEÍRÁSA A TÁBLÁBA
; Be: E = karakter (D = 0), B és C = az új karakterek.
; /C nélkül a nagybetűs és a kisbetűs párt is beírja.
;---------------------------------------------------------------------------
SETTRANS:
        PUSH HL                     ; 01EB  E5
        LD HL,OPTS                  ; 01EC  21140A
        BIT 5,(HL)                  ; 01EF  CB6E
        JR Z,SETTR2                 ; 01F1  2805
SETTR1:
        CALL PUTTRANS               ; 01F3  CD1B02
        POP HL                      ; 01F6  E1
        RET                         ; 01F7  C9
SETTR2:
        LD A,B                      ; 01F8  78          nagybetűs változat
        CALL UPCASE                 ; 01F9  CDFA08
        LD B,A                      ; 01FC  47
        LD A,C                      ; 01FD  79
        CALL UPCASE                 ; 01FE  CDFA08
        LD C,A                      ; 0201  4F
        LD A,E                      ; 0202  7B
        CALL UPCASE                 ; 0203  CDFA08
        LD E,A                      ; 0206  5F
        CALL PUTTRANS               ; 0207  CD1B02
        LD A,B                      ; 020A  78          kisbetűs változat
        CALL LOCASE                 ; 020B  CD0D09
        LD B,A                      ; 020E  47
        LD A,C                      ; 020F  79
        CALL LOCASE                 ; 0210  CD0D09
        LD C,A                      ; 0213  4F
        LD A,E                      ; 0214  7B
        CALL LOCASE                 ; 0215  CD0D09
        LD E,A                      ; 0218  5F
        JR SETTR1                   ; 0219  18D8

;---------------------------------------------------------------------------
; Egy bejegyzés: TRTAB[E] = B, TRTAB[256+E] = C
;---------------------------------------------------------------------------
PUTTRANS:
        LD HL,TRTAB                 ; 021B  21ED0A
        ADD HL,DE                   ; 021E  19
        LD A,B                      ; 021F  78
        LD (HL),A                   ; 0220  77
        LD A,C                      ; 0221  79
        OR A                        ; 0222  B7
        RET Z                       ; 0223  C8
        INC H                       ; 0224  24
        LD (HL),A                   ; 0225  77
        RET                         ; 0226  C9

;---------------------------------------------------------------------------
; ELVÁLASZTÓ ÁTLÉPÉSE a parancssorban
; Ki: CF=0 elválasztó vagy sorvég volt, CF=1 más karakter következik (HL oda mutat).
;---------------------------------------------------------------------------
SEPAR:
        LD A,(HL)                   ; 0227  7E
        OR A                        ; 0228  B7
        RET Z                       ; 0229  C8
        INC HL                      ; 022A  23
        CP 20h                      ; 022B  FE20
        JR Z,SEPAR                  ; 022D  28F8
        CP 9                        ; 022F  FE09
        JR Z,SEPAR                  ; 0231  28F4
        CP 2Ch                      ; 0233  FE2C
        JR Z,SEPAR_OK               ; 0235  280A
        CP 0Dh                      ; 0237  FE0D
        JR NZ,SEPAR_NO              ; 0239  2008
        LD A,(HL)                   ; 023B  7E
        CP 0Ah                      ; 023C  FE0A
        JR NZ,SEPAR_NO              ; 023E  2003
        INC HL                      ; 0240  23
SEPAR_OK:
        OR A                        ; 0241  B7
        RET                         ; 0242  C9
SEPAR_NO:
        SCF                         ; 0243  37
        DEC HL                      ; 0244  2B
        RET                         ; 0245  C9

;---------------------------------------------------------------------------
; ÁTALAKÍTÁSOK FÁJLBÓL
; Név nélkül TRANS.DAT. Előbb a megadott (vagy aktuális) könyvtárban, majd a program betöltési könyvtárában keresi.
;---------------------------------------------------------------------------
FROMFILE:
        CALL FCB2                   ; 0246  CD7207
        POP HL                      ; 0249  E1
        CALL SKIPBL                 ; 024A  CD2608
        JR NZ,FF_NAME               ; 024D  2003
        LD HL,DEFNAME               ; 024F  213B01
FF_NAME:
        XOR A                       ; 0252  AF
        LD C,A                      ; 0253  4F
        CALL PARSE                  ; 0254  CDF604
        PUSH HL                     ; 0257  E5
        PUSH BC                     ; 0258  C5
        CALL NEEDNAME               ; 0259  CD8E06      volt-e megadva útvonal vagy fájlnév?
        JP NZ,FF_CHK                ; 025C  C26302
        XOR A                       ; 025F  AF
        CALL ENDCHK                 ; 0260  CD9906
FF_CHK:
        JP NZ,FF_POP                ; 0263  C20E03
        POP BC                      ; 0266  C1
        POP HL                      ; 0267  E1
        PUSH BC                     ; 0268  C5
        CALL FINDFIRST              ; 0269  CDB006
        POP BC                      ; 026C  C1
        JR Z,FF_OPEN                ; 026D  2820
        CP 0A1h                     ; 026F  FEA1        .NOFIL: nincs ilyen fájl
        JR NZ,FF_ERR2               ; 0271  2019
        LD HL,LOADPATHBUF           ; 0273  212D0A      próba a betöltési útvonallal
        XOR A                       ; 0276  AF
        LD (IX+06h),A               ; 0277  DD7706
        LD (IX+07h),A               ; 027A  DD7707
        CALL FINDFIRST              ; 027D  CDB006
        CP 0A1h                     ; 0280  FEA1
        JR NZ,FF_ERR                ; 0282  2007
        LD A,3                      ; 0284  3E03        3. üzenet: "Transformation file not found"
        CALL PRTMSG                 ; 0286  CD6808
        LD A,1Fh                    ; 0289  3E1F
FF_ERR:
        OR A                        ; 028B  B7
FF_ERR2:
        JP NZ,EXIT                  ; 028C  C2E504
FF_OPEN:
        CALL FCB2                   ; 028F  CD7207
        EX DE,HL                    ; 0292  EB
        LD E,C                      ; 0293  59
        LD D,B                      ; 0294  50
        LD A,0Ch                    ; 0295  3E0C        FISH 0Ch: fájl megnyitása
        CALL DOFISH                 ; 0297  CDEC06
        JR NZ,GOEXIT                ; 029A  2074
        EXX                         ; 029C  D9
        LD BC,0DEDh                 ; 029D  01ED0D
        LD HL,(0006h)               ; 02A0  2A0600
        DEC HL                      ; 02A3  2B
        OR A                        ; 02A4  B7
        SBC HL,BC                   ; 02A5  ED42
        LD A,8Ch                    ; 02A7  3E8C        .NORAM: kevés memória
        JP Z,EXIT                   ; 02A9  CAE504
        LD A,H                      ; 02AC  7C
        AND 0FEh                    ; 02AD  E6FE        puffer hossza egész számú szektorra kerekítve
        JR Z,FF_BUF                 ; 02AF  2803
        LD H,A                      ; 02B1  67
        LD L,0                      ; 02B2  2E00
FF_BUF:
        LD (INSIZE),HL              ; 02B4  221A0A
        LD (INBUF),BC               ; 02B7  ED43180A
        EXX                         ; 02BB  D9
        LD BC,0                     ; 02BC  010000
        LD (OUTBUF),BC              ; 02BF  ED431C0A

;---------------------------------------------------------------------------
; A fájl feldolgozása: betű = egy vagy két karakter
;---------------------------------------------------------------------------
FF_LOOP:
        CALL GETNB                  ; 02C3  CD5E03
        JR C,FF_DONE                ; 02C6  383E        fájlvég: kész
        LD E,A                      ; 02C8  5F
        CALL GETNB                  ; 02C9  CD5E03
        JR C,FF_BAD                 ; 02CC  3822
        CP 3Dh                      ; 02CE  FE3D        '='
        JR NZ,FF_BAD                ; 02D0  201E
        CALL GETNB                  ; 02D2  CD5E03
        JR C,FF_BAD                 ; 02D5  3819
        LD B,A                      ; 02D7  47
        XOR A                       ; 02D8  AF
        LD C,A                      ; 02D9  4F
        LD D,A                      ; 02DA  57
        CALL SETTRANS               ; 02DB  CDEB01
        CALL FSEPAR                 ; 02DE  CD3E03
        JR C,FF_DONE                ; 02E1  3823
        JR Z,FF_LOOP                ; 02E3  28DE
        LD C,A                      ; 02E5  4F
        CALL SETTRANS               ; 02E6  CDEB01
        CALL FSEPAR                 ; 02E9  CD3E03
        JR C,FF_DONE                ; 02EC  3818
        JR Z,FF_LOOP                ; 02EE  28D3
FF_BAD:
        CALL FF_CLOSE               ; 02F0  CDFD02      2. üzenet: "Invalid transformation file"
        LD A,2                      ; 02F3  3E02
        CALL PRTMSG                 ; 02F5  CD6808
        LD A,1Fh                    ; 02F8  3E1F
        JP EXIT                     ; 02FA  C3E504

;---------------------------------------------------------------------------
; Az átalakítási fájl lezárása
;---------------------------------------------------------------------------
FF_CLOSE:
        CALL FCB2                   ; 02FD  CD7207
        LD A,0Dh                    ; 0300  3E0D        FISH 0Dh: fájl lezárása
        CALL DOFISH                 ; 0302  CDEC06
        RET                         ; 0305  C9
FF_DONE:
        CALL FF_CLOSE               ; 0306  CDFD02
        JR NZ,GOEXIT                ; 0309  2005
        JP DOCOPY                   ; 030B  C39803
FF_POP:
        POP BC                      ; 030E  C1
        POP HL                      ; 030F  E1
GOEXIT:
        JP EXIT                     ; 0310  C3E504

;---------------------------------------------------------------------------
; EGY BÁJT OLVASÁSA a pufferelt átalakítási fájlból. Ki: A, CF=1 fájlvég
;---------------------------------------------------------------------------
GETC:
        PUSH BC                     ; 0313  C5
        LD BC,(OUTBUF)              ; 0314  ED4B1C0A
GETC1:
        LD A,B                      ; 0318  78
        OR C                        ; 0319  B1
        JR Z,GETC_FILL              ; 031A  280A
        LD A,(HL)                   ; 031C  7E
        INC HL                      ; 031D  23
        DEC BC                      ; 031E  0B
        OR A                        ; 031F  B7
L0320:
        LD (OUTBUF),BC              ; 0320  ED431C0A
        POP BC                      ; 0324  C1
        RET                         ; 0325  C9
GETC_FILL:
        EX AF,AF'                   ; 0326  08          A' = az előző olvasás állapota
        CP 0ECh                     ; 0327  FEEC        .EOF
        JR NZ,GETC_RD               ; 0329  2003
        SCF                         ; 032B  37
        JR L0320                    ; 032C  18F2
GETC_RD:
        EX AF,AF'                   ; 032E  08
        LD BC,(INSIZE)              ; 032F  ED4B1A0A
        LD A,0Fh                    ; 0333  3E0F
        CALL RDWR                   ; 0335  CD7506
        EXX                         ; 0338  D9
        PUSH BC                     ; 0339  C5
        EXX                         ; 033A  D9
        POP HL                      ; 033B  E1
        JR GETC1                    ; 033C  18DA

;---------------------------------------------------------------------------
; Elválasztó átlépése a fájlban: ZF=1 elválasztó volt, ZF=0 A = következő karakter, CF=1 fájlvég
;---------------------------------------------------------------------------
FSEPAR:
        CALL GETC                   ; 033E  CD1303
        RET C                       ; 0341  D8
        CP 20h                      ; 0342  FE20
        JR Z,FSEPAR                 ; 0344  28F8
        CP 9                        ; 0346  FE09
        JR Z,FSEPAR                 ; 0348  28F4
        CP 2Ch                      ; 034A  FE2C
        JR Z,FSEP_RET               ; 034C  280D
        CP 0Dh                      ; 034E  FE0D
        JR NZ,FSEP_CHR              ; 0350  200A
        CALL GETC                   ; 0352  CD1303
        RET C                       ; 0355  D8
        CP 0Ah                      ; 0356  FE0A
        JR NZ,FSEP_CHR              ; 0358  2002
        XOR A                       ; 035A  AF
FSEP_RET:
        RET                         ; 035B  C9
FSEP_CHR:
        OR A                        ; 035C  B7
        RET                         ; 035D  C9

;---------------------------------------------------------------------------
; Következő nem üres karakter a fájlból
;---------------------------------------------------------------------------
GETNB:
        CALL GETC                   ; 035E  CD1303
        RET C                       ; 0361  D8
        CP 20h                      ; 0362  FE20
        JR Z,GETNB                  ; 0364  28F8
        CP 9                        ; 0366  FE09
        JR Z,GETNB                  ; 0368  28F4
        OR A                        ; 036A  B7
        RET                         ; 036B  C9

;---------------------------------------------------------------------------
; JELZŐK ÉS A FORRÁS FCB-JÉNEK ALAPHELYZETE
;---------------------------------------------------------------------------
INIT:
        LD IX,SRCFCB                ; 036C  DD212009
        LD A,1                      ; 0370  3E01
        LD (OPTS2),A                ; 0372  32150A
        XOR A                       ; 0375  AF
        EX AF,AF'                   ; 0376  08
        XOR A                       ; 0377  AF
        LD (TFLAG),A                ; 0378  32120A
        LD (IX+06h),A               ; 037B  DD7706
        LD (IX+07h),A               ; 037E  DD7707
        LD (IX+13h),A               ; 0381  DD7713
        LD (IX),0FFh                ; 0384  DD3600FF    FFh = használatlan (keresési) FCB
        LD HL,STATE                 ; 0388  21130A
        RES 4,(HL)                  ; 038B  CBA6
        RET                         ; 038D  C9
NO_T:
        PUSH HL                     ; 038E  E5          nem volt /T: TRANS.DAT kell
        LD HL,TFLAG                 ; 038F  21120A
        BIT 0,(HL)                  ; 0392  CB46
        JP Z,FROMFILE               ; 0394  CA4602
        POP HL                      ; 0397  E1

;---------------------------------------------------------------------------
; A MÁSOLÁS ELŐKÉSZÍTÉSE: forrás, kapcsolók, cél, kapcsolók
;---------------------------------------------------------------------------
DOCOPY:
        CALL INIT                   ; 0398  CD6C03
        CALL FCB2                   ; 039B  CD7207
        LD HL,CMDLINE               ; 039E  216D0A
        CALL SKIPBL                 ; 03A1  CD2608
        XOR A                       ; 03A4  AF
        LD C,A                      ; 03A5  4F
        CALL PARSE                  ; 03A6  CDF604
        PUSH HL                     ; 03A9  E5
        PUSH BC                     ; 03AA  C5
        LD HL,OPT_SRC               ; 03AB  21EB04      a forrás kapcsolói: /H és /A
        CALL OPTIONS                ; 03AE  CD9707
        JR NZ,DC_SRC                ; 03B1  202B
        CALL NEEDNAME               ; 03B3  CD8E06
        JR NZ,DC_SRC                ; 03B6  2026
        EXX                         ; 03B8  D9
        LD B,C                      ; 03B9  41
        EXX                         ; 03BA  D9
        EX DE,HL                    ; 03BB  EB
        CALL SETDEST                ; 03BC  CD7E07      a forrás kapcsolói a B' regiszterbe
        CALL SKIPBL                 ; 03BF  CD2608
        XOR A                       ; 03C2  AF
        LD C,A                      ; 03C3  4F
        CALL PARSE                  ; 03C4  CDF604
        PUSH HL                     ; 03C7  E5
        EXX                         ; 03C8  D9
        POP DE                      ; 03C9  D1
        EXX                         ; 03CA  D9
        LD HL,OPT_DST               ; 03CB  21F004      a cél kapcsolói: /C és /A
        CALL OPTIONS                ; 03CE  CD9707
        JR NZ,DC_SRC                ; 03D1  200B
        XOR A                       ; 03D3  AF          maradt-e feldolgozatlan paraméter?
        CALL ENDCHK                 ; 03D4  CD9906
        JR Z,DC_SRC                 ; 03D7  2805
        POP BC                      ; 03D9  C1
        POP HL                      ; 03DA  E1
        JP EXIT                     ; 03DB  C3E504
DC_SRC:
        LD IX,SRCFCB                ; 03DE  DD212009
        POP BC                      ; 03E2  C1
        POP HL                      ; 03E3  E1
        JP NZ,EXIT                  ; 03E4  C2E504
        EXX                         ; 03E7  D9
        LD A,B                      ; 03E8  78
        OR C                        ; 03E9  B1
        LD (OPTS),A                 ; 03EA  32140A
        LD (OPTS2),A                ; 03ED  32150A
        EXX                         ; 03F0  D9          az első forrásfájl megkeresése
        CALL FINDFIRST              ; 03F1  CDB006
        JP NZ,EXIT                  ; 03F4  C2E504
        LD HL,OPTS                  ; 03F7  21140A
        RES 6,(HL)                  ; 03FA  CBB6

;---------------------------------------------------------------------------
; EGY FORRÁSFÁJL MÁSOLÁSA
;---------------------------------------------------------------------------
NEXTFILE:
        CALL FCB2                   ; 03FC  CD7207
        EX DE,HL                    ; 03FF  EB
        LD E,C                      ; 0400  59
        LD D,B                      ; 0401  50          forrásfájl megnyitása
        LD A,0Ch                    ; 0402  3E0C        FISH 0Ch: fájl megnyitása
        CALL DOFISH                 ; 0404  CDEC06
        JP NZ,EXIT                  ; 0407  C2E504
        EXX                         ; 040A  D9
        LD BC,0DEDh                 ; 040B  01ED0D
        LD HL,(0006h)               ; 040E  2A0600
        DEC HL                      ; 0411  2B
        OR A                        ; 0412  B7
        SBC HL,BC                   ; 0413  ED42
        LD A,8Ch                    ; 0415  3E8C
        JP Z,EXIT                   ; 0417  CAE504
        PUSH DE                     ; 041A  D5          a szabad memória negyede a bemeneti, a többi a kimeneti puffer
        PUSH BC                     ; 041B  C5
        PUSH BC                     ; 041C  C5
        OR A                        ; 041D  B7
        RR H                        ; 041E  CB1C
        RR L                        ; 0420  CB1D
        OR A                        ; 0422  B7
        RR H                        ; 0423  CB1C
        RR L                        ; 0425  CB1D
        LD A,H                      ; 0427  7C
        AND 0FEh                    ; 0428  E6FE
        JR Z,NF_BUF                 ; 042A  2803
        LD H,A                      ; 042C  67
        LD L,0                      ; 042D  2E00
NF_BUF:
        EX DE,HL                    ; 042F  EB
        LD (INSIZE),DE              ; 0430  ED531A0A
        LD (INBUF),BC               ; 0434  ED43180A
        POP HL                      ; 0438  E1
        ADD HL,DE                   ; 0439  19
        LD (OUTBUF),HL              ; 043A  221C0A
        POP BC                      ; 043D  C1
        EX DE,HL                    ; 043E  EB
        POP DE                      ; 043F  D1
        EXX                         ; 0440  D9
        LD (SAVESP),SP              ; 0441  ED73160A    a megszakításkezelő ugyanoda tér vissza, ahová a másolás
        LD DE,COPYEND               ; 0445  115004
        LD C,82h                    ; 0448  0E82        BDOS 82h: ABORT szubrutin
        CALL BDOS                   ; 044A  CD0500
        CALL COPYFILE               ; 044D  CD0805      a tényleges másolás

;---------------------------------------------------------------------------
; MÁSOLÁS VÉGE: rendes visszatérés és megszakítás is ide jut. A = hibakód
;---------------------------------------------------------------------------
COPYEND:
        LD SP,(SAVESP)              ; 0450  ED7B160A
        PUSH AF                     ; 0454  F5          megszakításkezelő törlése
        LD DE,0                     ; 0455  110000
        LD C,82h                    ; 0458  0E82        BDOS 82h: ABORT szubrutin
        CALL BDOS                   ; 045A  CD0500
        POP AF                      ; 045D  F1
        OR A                        ; 045E  B7
        PUSH AF                     ; 045F  F5
        LD DE,DSTFILE               ; 0460  11B009
        LD HL,DSTFCB                ; 0463  218009
        PUSH HL                     ; 0466  E5
        POP IX                      ; 0467  DDE1
        BIT 7,(IX+14h)              ; 0469  DDCB147E    a célfájl létre sem jött
        JR NZ,CE_NEXT               ; 046D  2063
        POP AF                      ; 046F  F1
        JR NZ,CE_CLOSE              ; 0470  2012        hiba volt: nem írunk szövegvégjelet
        PUSH DE                     ; 0472  D5
        EXX                         ; 0473  D9          egy 1Ah bájt (EOFCHR)
        LD BC,EOFCHR                ; 0474  01F504
        EXX                         ; 0477  D9
        LD BC,1                     ; 0478  010100
        LD A,(OPTS)                 ; 047B  3A140A
        AND 40h                     ; 047E  E640        a cél /A kapcsolója
        CALL NZ,WRITE               ; 0480  C47306
        POP DE                      ; 0483  D1
CE_CLOSE:
        PUSH AF                     ; 0484  F5          célfájl lezárása
        LD A,0Dh                    ; 0485  3E0D        FISH 0Dh: fájl lezárása
        CALL DOFISH                 ; 0487  CDEC06
        LD B,A                      ; 048A  47
        POP AF                      ; 048B  F1
        JR NZ,CE_CHK                ; 048C  2001
        OR B                        ; 048E  B0
CE_CHK:
        PUSH AF                     ; 048F  F5
        JR Z,CE_ATTR                ; 0490  280A
        PUSH IX                     ; 0492  DDE5        hiba esetén a félkész célfájl törlése
        POP HL                      ; 0494  E1
        LD A,8                      ; 0495  3E08        FISH 08h: törlés
        CALL DOFISH                 ; 0497  CDEC06
        JR CE_NEXT                  ; 049A  1836
CE_ATTR:
        LD A,(IX-1Dh)               ; 049C  DD7EE3      a forrás dátumának, idejének átvétele, archiválási bit be
        SET 5,A                     ; 049F  CBEF
        LD (IX+43h),A               ; 04A1  DD7743
        PUSH DE                     ; 04A4  D5
        LD HL,0021h                 ; 04A5  212100
        ADD HL,DE                   ; 04A8  19
        EX DE,HL                    ; 04A9  EB
        LD HL,0FF9Bh                ; 04AA  219BFF
        ADD HL,DE                   ; 04AD  19
        PUSH HL                     ; 04AE  E5
        LDD                         ; 04AF  EDA8
        LDD                         ; 04B1  EDA8
        POP HL                      ; 04B3  E1
        INC HL                      ; 04B4  23
        INC HL                      ; 04B5  23
        LDD                         ; 04B6  EDA8
        LDD                         ; 04B8  EDA8
        POP DE                      ; 04BA  D1
        PUSH IX                     ; 04BB  DDE5
        POP HL                      ; 04BD  E1
        LD A,0Bh                    ; 04BE  3E0B        FISH 0Bh: attribútumok változtatása; dátum, idő és attribútum beírása a könyvtárba
        CALL DOFISH                 ; 04C0  CDEC06
        LD B,A                      ; 04C3  47
        POP AF                      ; 04C4  F1
        JR NZ,CE_FLUSH              ; 04C5  2001
        OR B                        ; 04C7  B0
CE_FLUSH:
        PUSH AF                     ; 04C8  F5
        LD B,(IX+07h)               ; 04C9  DD4607
        LD C,A                      ; 04CC  4F
        LD A,0Eh                    ; 04CD  3E0E        FISH 0Eh: pufferek kiírása
        CALL Z,DOFISH               ; 04CF  CCEC06
CE_NEXT:
        POP AF                      ; 04D2  F1
        JR NZ,EXIT                  ; 04D3  2010
        LD IX,SRCFCB                ; 04D5  DD212009
        BIT 5,(IX+13h)              ; 04D9  DDCB136E    egyetlen név volt: kész
        JR Z,EXIT                   ; 04DD  2806
        CALL FINDNEXT               ; 04DF  CD4107      van-e még egyező forrásfájl?
        JP NC,NEXTFILE              ; 04E2  D2FC03

;---------------------------------------------------------------------------
; KILÉPÉS, A = hibakód
;---------------------------------------------------------------------------
EXIT:
        LD C,80h                    ; 04E5  0E80        BDOS 80h: kilépés hibakóddal
        LD B,A                      ; 04E7  47
        CALL BDOS                   ; 04E8  CD0500

; A forrás kapcsolói: betű, bitmaszk ... 0
OPT_SRC:
        DB "H",02h,"A",80h          ; 04EB              /H: rejtett fájlok is, /A: szöveg, csak az első 1Ah-ig
        DB 00h                      ; 04EF

; A cél kapcsolói
OPT_DST:
        DB "C A@"                   ; 04F0              /C: betűhelyes, /A: szövegvégjel a végére
        DB 00h                      ; 04F4
EOFCHR:
        DB 1Ah                      ; 04F5              szövegvégjel

;---------------------------------------------------------------------------
; FÁJLNÉV ELEMZÉSE. Be: HL = szöveg. Ki: B = jelzőbitek, HL = a szöveg folytatása
;---------------------------------------------------------------------------
PARSE:
        LD A,(HL)                   ; 04F6  7E
        EXX                         ; 04F7  D9
        LD L,A                      ; 04F8  6F
        EXX                         ; 04F9  D9
        OR A                        ; 04FA  B7
        CALL PARSENAME              ; 04FB  CD0007
        XOR A                       ; 04FE  AF
        SCF                         ; 04FF  37
        SET 7,(IX+14h)              ; 0500  DDCB14FE
        LD (IX+13h),B               ; 0504  DD7013
        RET                         ; 0507  C9

;---------------------------------------------------------------------------
; EGY FÁJL ÁTMÁSOLÁSA ÁTALAKÍTÁSSAL
;---------------------------------------------------------------------------
COPYFILE:
        CALL FCB2                   ; 0508  CD7207
        SET 7,(IX+74h)              ; 050B  DDCB74FE    a célfájl még nincs létrehozva
        BIT 5,(IX+13h)              ; 050F  DDCB136E
        JR Z,CF_START               ; 0513  2807        több fájlnál a fájlnév kiírása
        SCF                         ; 0515  37
        CALL PRTNAME                ; 0516  CD4108
        CALL CRLF                   ; 0519  CD2C08
CF_START:
        XOR A                       ; 051C  AF

;---------------------------------------------------------------------------
; Egy pufferrel beolvas, átalakít, kiír
;---------------------------------------------------------------------------
CF_LOOP:
        EX AF,AF'                   ; 051D  08
        LD IX,SRCFCB                ; 051E  DD212009
        EXX                         ; 0522  D9
        LD BC,(INBUF)               ; 0523  ED4B180A
        EXX                         ; 0527  D9
        LD BC,(INSIZE)              ; 0528  ED4B1A0A
        LD A,0Fh                    ; 052C  3E0F
        CALL RDWR                   ; 052E  CD7506
        RET NZ                      ; 0531  C0
        LD IX,DSTFCB                ; 0532  DD218009
        LD A,B                      ; 0536  78
        OR C                        ; 0537  B1
        JP Z,CF_CHK                 ; 0538  CA6806
        LD (OUTLEN),BC              ; 053B  ED431E0A    a kimenet hossza: indulásként a bemenet hossza
        LD IX,OUTLEN                ; 053F  DD211E0A
        LD HL,(INBUF)               ; 0543  2A180A
        LD DE,(OUTBUF)              ; 0546  ED5B1C0A
        PUSH HL                     ; 054A  E5
        PUSH DE                     ; 054B  D5

;---------------------------------------------------------------------------
; Átalakító ciklus: HL = bemenet, DE = kimenet, BC = hátralévő bájtok
;---------------------------------------------------------------------------
TR_LOOP:
        POP DE                      ; 054C  D1
        POP HL                      ; 054D  E1
        LD A,B                      ; 054E  78
        OR C                        ; 054F  B1
        JR Z,TR_DONE                ; 0550  282A
        DEC BC                      ; 0552  0B
        LD A,(HL)                   ; 0553  7E
        LD (DE),A                   ; 0554  12
        INC DE                      ; 0555  13
        INC HL                      ; 0556  23
        PUSH HL                     ; 0557  E5          tábla: 0 = nincs csere
        PUSH DE                     ; 0558  D5
        LD HL,TRTAB                 ; 0559  21ED0A
        LD E,A                      ; 055C  5F
        XOR A                       ; 055D  AF
        LD D,A                      ; 055E  57
        ADD HL,DE                   ; 055F  19
        LD A,(HL)                   ; 0560  7E
        OR A                        ; 0561  B7
        JR Z,TR_LOOP                ; 0562  28E8
        POP DE                      ; 0564  D1          az első új karakter felülírja az eredetit
        DEC DE                      ; 0565  1B
        LD (DE),A                   ; 0566  12
        INC DE                      ; 0567  13
        PUSH DE                     ; 0568  D5
        INC H                       ; 0569  24          második új karakter
        LD A,(HL)                   ; 056A  7E
        OR A                        ; 056B  B7
        JR Z,TR_LOOP                ; 056C  28DE
        POP DE                      ; 056E  D1
        LD (DE),A                   ; 056F  12
        INC DE                      ; 0570  13
        PUSH DE                     ; 0571  D5
        INC (IX)                    ; 0572  DD3400      a kimenet egy bájttal hosszabb
        JR NZ,TR_LOOP               ; 0575  20D5
        INC (IX+01h)                ; 0577  DD3401
        JR TR_LOOP                  ; 057A  18D0
TR_DONE:
        EXX                         ; 057C  D9
        LD BC,(OUTBUF)              ; 057D  ED4B1C0A
        EXX                         ; 0581  D9
        LD BC,(OUTLEN)              ; 0582  ED4B1E0A
        LD A,(OPTS)                 ; 0586  3A140A
        AND 80h                     ; 0589  E680        a forrás /A kapcsolója: vágás az első 1Ah-nál
        JR Z,CF_CREATE              ; 058B  281C
        PUSH HL                     ; 058D  E5
        PUSH DE                     ; 058E  D5
        EXX                         ; 058F  D9          a kimeneti puffer címe HL-be, hossza BC-ben
        PUSH BC                     ; 0590  C5
        PUSH BC                     ; 0591  C5
        EXX                         ; 0592  D9
        POP HL                      ; 0593  E1
        POP DE                      ; 0594  D1
        LD A,1Ah                    ; 0595  3E1A
        PUSH BC                     ; 0597  C5
        CPIR                        ; 0598  EDB1        1Ah keresése az átalakított szövegben
        POP BC                      ; 059A  C1
        JR NZ,TR_POP                ; 059B  200A
        EX AF,AF'                   ; 059D  08          mintha itt lenne a fájl vége (.EOF)
        LD A,0ECh                   ; 059E  3EEC
        OR A                        ; 05A0  B7
        EX AF,AF'                   ; 05A1  08
        SCF                         ; 05A2  37
        SBC HL,DE                   ; 05A3  ED52
        PUSH HL                     ; 05A5  E5
        POP BC                      ; 05A6  C1
TR_POP:
        POP DE                      ; 05A7  D1
        POP HL                      ; 05A8  E1
CF_CREATE:
        LD IX,DSTFCB                ; 05A9  DD218009    létre van már hozva a célfájl?
        BIT 7,(IX+14h)              ; 05AD  DDCB147E
        JP Z,CF_WRITE               ; 05B1  CA4A06
        PUSH BC                     ; 05B4  C5

;---------------------------------------------------------------------------
; A CÉLFÁJL LÉTREHOZÁSA: a név "?" jelei a forrásnévből töltődnek ki
;---------------------------------------------------------------------------
CR_RETRY:
        LD HL,SAVENAME              ; 05B5  21210A
        EX DE,HL                    ; 05B8  EB
        PUSH DE                     ; 05B9  D5
        LD HL,0FF67h                ; 05BA  2167FF
        ADD HL,DE                   ; 05BD  19
        PUSH HL                     ; 05BE  E5
        PUSH HL                     ; 05BF  E5
        LD BC,0Dh                   ; 05C0  010D00
        LDIR                        ; 05C3  EDB0
        POP DE                      ; 05C5  D1
        LD HL,0FFD0h                ; 05C6  21D0FF
        ADD HL,DE                   ; 05C9  19
        LD B,0Bh                    ; 05CA  060B
CR_NAME:
        LD A,(DE)                   ; 05CC  1A
        CP 3Fh                      ; 05CD  FE3F        '?'
        JR NZ,CR_NEXT               ; 05CF  2002
        LD A,(HL)                   ; 05D1  7E
        LD (DE),A                   ; 05D2  12
CR_NEXT:
        INC HL                      ; 05D3  23
        INC DE                      ; 05D4  13
        DJNZ CR_NAME                ; 05D5  10F5
        CALL FCB2                   ; 05D7  CD7207
        EXX                         ; 05DA  D9
        PUSH DE                     ; 05DB  D5
        EXX                         ; 05DC  D9
        POP HL                      ; 05DD  E1
        BIT 6,(IX-60h)              ; 05DE  DDCBA076
        JR Z,CR_CALL                ; 05E2  280F
        DI                          ; 05E4  F3          diszk-RAM belapozása a 3. lapra
        LD A,0F0h                   ; 05E5  3EF0
        OUT (02h),A                 ; 05E7  D302
        LD A,0FFh                   ; 05E9  3EFF        védelem: a fájl ne másolódhasson önmagára
        LD (SELFCOPY_CHK),A         ; 05EB  32F3DF
        LD A,0B0h                   ; 05EE  3EB0
        OUT (02h),A                 ; 05F0  D302
        EI                          ; 05F2  FB
CR_CALL:
        LD A,6                      ; 05F3  3E06
        PUSH HL                     ; 05F5  E5
        LD HL,STATE                 ; 05F6  21130A
        BIT 6,(HL)                  ; 05F9  CB76
        SET 6,(HL)                  ; 05FB  CBF6
        POP HL                      ; 05FD  E1
        JR NZ,CR_OPEN1              ; 05FE  2031
        CALL DOFISH                 ; 0600  CDEC06      .DIRX: ilyen nevű könyvtár van
        JR Z,CR_OPEN                ; 0603  2831
        CP 9Ch                      ; 0605  FE9C
        JR NZ,CR_REST               ; 0607  2037
        BIT 5,(IX+13h)              ; 0609  DDCB136E
        JR NZ,CR_REST               ; 060D  2031
        LD HL,0060h                 ; 060F  216000      abban a könyvtárban próbálja újra, a forrás nevével
        ADD HL,DE                   ; 0612  19
        PUSH HL                     ; 0613  E5
        EXX                         ; 0614  D9
        POP DE                      ; 0615  D1
        EXX                         ; 0616  D9
        EX DE,HL                    ; 0617  EB
        LD BC,0030h                 ; 0618  013000
        LDIR                        ; 061B  EDB0
        CALL SWAPFCB                ; 061D  CD2707
        LD A,(IX+73h)               ; 0620  DD7E73
        OR B                        ; 0623  B0
        LD (IX+13h),A               ; 0624  DD7713
        LD A,(IX+74h)               ; 0627  DD7E74
        LD (IX+14h),A               ; 062A  DD7714
        POP DE                      ; 062D  D1
        POP HL                      ; 062E  E1
        JR CR_RETRY                 ; 062F  1884
CR_OPEN1:
        CALL DOFISH                 ; 0631  CDEC06
        JR NZ,CR_REST               ; 0634  200A
CR_OPEN:
        LD HL,0030h                 ; 0636  213000
        ADD HL,DE                   ; 0639  19
        EX DE,HL                    ; 063A  EB
        LD A,0Ch                    ; 063B  3E0C        FISH 0Ch: fájl megnyitása
        CALL DOFISH                 ; 063D  CDEC06
CR_REST:
        POP DE                      ; 0640  D1          az eredeti névminta visszaállítása
        POP HL                      ; 0641  E1
        LD BC,0Dh                   ; 0642  010D00
        LDIR                        ; 0645  EDB0
        POP BC                      ; 0647  C1
        OR A                        ; 0648  B7
        RET NZ                      ; 0649  C0
CF_WRITE:
        RES 7,(IX+14h)              ; 064A  DDCB14BE
        EXX                         ; 064E  D9
        LD BC,(OUTBUF)              ; 064F  ED4B1C0A
        EXX                         ; 0653  D9
        LD BC,(OUTLEN)              ; 0654  ED4B1E0A
        CALL WRITE                  ; 0658  CD7306
        RET NZ                      ; 065B  C0
        PUSH HL                     ; 065C  E5
        XOR A                       ; 065D  AF
        LD B,(IX+07h)               ; 065E  DD4607
        LD C,A                      ; 0661  4F
        LD A,0Eh                    ; 0662  3E0E        FISH 0Eh: pufferek kiírása
        CALL DOFISH                 ; 0664  CDEC06
        POP HL                      ; 0667  E1
CF_CHK:
        LD DE,0FFA0h                ; 0668  11A0FF
        ADD IX,DE                   ; 066B  DD19        van még olvasnivaló
        EX AF,AF'                   ; 066D  08
        JP Z,CF_LOOP                ; 066E  CA1D05
        XOR A                       ; 0671  AF
        RET                         ; 0672  C9

;---------------------------------------------------------------------------
; FISH 10h írás / tetszőleges átvitel (RDWR): BC = hossz, BC' = cím. A' = 0 fájlvégnél
;---------------------------------------------------------------------------
WRITE:
        LD A,10h                    ; 0673  3E10
RDWR:
        PUSH BC                     ; 0675  C5
        CALL FCB2                   ; 0676  CD7207
        LD E,C                      ; 0679  59
        LD D,B                      ; 067A  50
        POP BC                      ; 067B  C1
        EXX                         ; 067C  D9
        PUSH BC                     ; 067D  C5
        EXX                         ; 067E  D9
        EX (SP),IX                  ; 067F  DDE3
        CALL DOFISH                 ; 0681  CDEC06
        POP IX                      ; 0684  DDE1
        RET Z                       ; 0686  C8
        CP 0ECh                     ; 0687  FEEC        .EOF nem számít hibának, de A'-ben megmarad
        RET NZ                      ; 0689  C0
        OR A                        ; 068A  B7
        EX AF,AF'                   ; 068B  08
        XOR A                       ; 068C  AF
        RET                         ; 068D  C9

;---------------------------------------------------------------------------
; Hiba (8Dh), ha sem meghajtó, sem útvonal, sem név nem volt megadva
;---------------------------------------------------------------------------
NEEDNAME:
        LD A,B                      ; 068E  78
        AND 5                       ; 068F  E605
        SUB 1                       ; 0691  D601
        SBC A,A                     ; 0693  9F
        AND 8Dh                     ; 0694  E68D
        RET                         ; 0696  C9
ENDCHK0:
        JR NZ,ENDCHK2               ; 0697  200B

;---------------------------------------------------------------------------
; Csak üres karakterek vannak-e még a sorban? Ha nem: 8Dh hiba
;---------------------------------------------------------------------------
ENDCHK:
        LD A,C                      ; 0699  79
ENDCHK1:
        INC DE                      ; 069A  13
        CALL ISSPACE_A              ; 069B  CDF707
        JR C,ENDCHK2                ; 069E  3804
        RET Z                       ; 06A0  C8
        LD A,8Dh                    ; 06A1  3E8D
        RET                         ; 06A3  C9
ENDCHK2:
        LD A,(DE)                   ; 06A4  1A
        LD C,A                      ; 06A5  4F
        JR ENDCHK1                  ; 06A6  18F2
DIRFOUND:
        EX AF,AF'                   ; 06A8  08
        POP HL                      ; 06A9  E1
        LD HL,OPTS2                 ; 06AA  21150A
        SET 4,(HL)                  ; 06AD  CBE6
        RET                         ; 06AF  C9

;---------------------------------------------------------------------------
; ELSŐ FORRÁSFÁJL KERESÉSE (könyvtár megadásakor annak a tartalmát veszi)
;---------------------------------------------------------------------------
FINDFIRST:
        LD DE,0749h                 ; 06B0  114907
        PUSH DE                     ; 06B3  D5
        PUSH BC                     ; 06B4  C5
        LD BC,0                     ; 06B5  010000
        LD (FILECNT),BC             ; 06B8  ED43100A
        CALL FCB2                   ; 06BC  CD7207
        CALL SEARCH1                ; 06BF  CDEA06
        EX AF,AF'                   ; 06C2  08
        JR C,DIRFOUND               ; 06C3  38E3
        EX AF,AF'                   ; 06C5  08
        EX DE,HL                    ; 06C6  EB
        POP BC                      ; 06C7  C1
        LD C,0                      ; 06C8  0E00        A1h (.NOFIL)
        JR Z,FFI_1                  ; 06CA  2805
        CP 0A1h                     ; 06CC  FEA1
        SCF                         ; 06CE  37
        JR NZ,FFI_2                 ; 06CF  200C
FFI_1:
        SCF                         ; 06D1  37
        BIT 5,B                     ; 06D2  CB68
        JR NZ,FFI_2                 ; 06D4  2007
        BIT 4,(IX+43h)              ; 06D6  DDCB4366    a talált bejegyzés könyvtár
        JR Z,FFI_2                  ; 06DA  2801
        OR A                        ; 06DC  B7
FFI_2:
        PUSH AF                     ; 06DD  F5
        CALL FCB2                   ; 06DE  CD7207
        POP AF                      ; 06E1  F1
        RET C                       ; 06E2  D8
        CALL SWAPFCB                ; 06E3  CD2707
        SET 5,(IX+13h)              ; 06E6  DDCB13EE
SEARCH1:
        LD A,4                      ; 06EA  3E04        FISH 04h: első keresése

;---------------------------------------------------------------------------
; FISH-hívás az IX megőrzésével. Hiba esetén CF=1
;---------------------------------------------------------------------------
DOFISH:
        PUSH IX                     ; 06EC  DDE5
        CALL FISH                   ; 06EE  CD0800
        POP IX                      ; 06F1  DDE1
        RET Z                       ; 06F3  C8
        SCF                         ; 06F4  37
        RET                         ; 06F5  C9

;---------------------------------------------------------------------------
; Elérhetetlen, a közös kódkönyvtárból maradt rész
;---------------------------------------------------------------------------
DEAD1:
        JR NC,L06FF                 ; 06F6  3007
        PUSH HL                     ; 06F8  E5
        LD HL,STATE                 ; 06F9  21130A
        SET 4,(HL)                  ; 06FC  CBE6
        POP HL                      ; 06FE  E1
L06FF:
        EX AF,AF'                   ; 06FF  08

;---------------------------------------------------------------------------
; Útvonal elemzése; ha nem volt név, az FCB nevébe csupa "?" kerül
;---------------------------------------------------------------------------
PARSENAME:
        LD A,1                      ; 0700  3E01        FISH 01h: útvonalnév elemzése
        CALL DOFISH                 ; 0702  CDEC06
        LD A,B                      ; 0705  78
        AND 18h                     ; 0706  E618
        JR NZ,PARSE_END             ; 0708  2018
FILLNAME:
        PUSH BC                     ; 070A  C5
        PUSH DE                     ; 070B  D5
        CALL FCB2                   ; 070C  CD7207
        LD A,8                      ; 070F  3E08
        ADD A,E                     ; 0711  83
        LD E,A                      ; 0712  5F
        JR NC,FILLN1                ; 0713  3001
        INC D                       ; 0715  14
FILLN1:
        LD A,3Fh                    ; 0716  3E3F
        LD B,0Bh                    ; 0718  060B
FILLN2:
        LD (DE),A                   ; 071A  12
        INC DE                      ; 071B  13
        DJNZ FILLN2                 ; 071C  10FC
        POP DE                      ; 071E  D1
        POP BC                      ; 071F  C1
        SET 5,B                     ; 0720  CBE8
PARSE_END:
        LD (IX+13h),B               ; 0722  DD7013
        XOR A                       ; 0725  AF
        RET                         ; 0726  C9

;---------------------------------------------------------------------------
; A keresési FCB és a mellette álló talált FCB cseréje (belépés könyvtárba)
;---------------------------------------------------------------------------
SWAPFCB:
        CALL FCB2                   ; 0727  CD7207
        PUSH DE                     ; 072A  D5
        PUSH BC                     ; 072B  C5
        LD L,C                      ; 072C  69
        LD H,B                      ; 072D  60
        LD B,30h                    ; 072E  0630
SWAP1:
        LD A,(DE)                   ; 0730  1A
        LD C,(HL)                   ; 0731  4E
        LD (HL),A                   ; 0732  77
        LD A,C                      ; 0733  79
        LD (DE),A                   ; 0734  12
        INC HL                      ; 0735  23
        INC DE                      ; 0736  13
        DJNZ SWAP1                  ; 0737  10F7
        POP HL                      ; 0739  E1
        POP DE                      ; 073A  D1
        CALL FILLNAME               ; 073B  CD0A07
        LD C,L                      ; 073E  4D
        LD B,H                      ; 073F  44
        RET                         ; 0740  C9

;---------------------------------------------------------------------------
; KÖVETKEZŐ EGYEZŐ FÁJL
;---------------------------------------------------------------------------
FINDNEXT:
        CALL FCB2                   ; 0741  CD7207
FNX_1:
        LD A,5                      ; 0744  3E05        FISH 05h: következő keresése
        CALL DOFISH                 ; 0746  CDEC06
        OR A                        ; 0749  B7
        CALL Z,HIDDENCHK            ; 074A  CCBD07      attribútum szerint kihagyandó?
        JR C,FNX_1                  ; 074D  38F5
        LD HL,(FILECNT)             ; 074F  2A100A
        JR NZ,FNX_2                 ; 0752  2005
        INC HL                      ; 0754  23
        LD (FILECNT),HL             ; 0755  22100A
        RET                         ; 0758  C9
FNX_2:
        CP 0A1h                     ; 0759  FEA1
        SCF                         ; 075B  37
        RET NZ                      ; 075C  C0
        LD A,H                      ; 075D  7C
        OR L                        ; 075E  B5
        SUB 1                       ; 075F  D601
        SBC A,A                     ; 0761  9F
        AND 0A1h                    ; 0762  E6A1
        SCF                         ; 0764  37
        RET Z                       ; 0765  C8
        LD A,(STATE)                ; 0766  3A130A
        BIT 4,A                     ; 0769  CB67        .FOPEN/.DIR jellegű kód: lásd a hibatáblát
        LD A,0A0h                   ; 076B  3EA0
        RET NZ                      ; 076D  C0
        SBC A,A                     ; 076E  9F
        LD A,0A1h                   ; 076F  3EA1
        RET                         ; 0771  C9

;---------------------------------------------------------------------------
; BC = az IX+30h címen álló második FCB, DE = IX
;---------------------------------------------------------------------------
FCB2:
        PUSH HL                     ; 0772  E5
        PUSH IX                     ; 0773  DDE5
        POP DE                      ; 0775  D1
        LD HL,0030h                 ; 0776  213000
        ADD HL,DE                   ; 0779  19
        LD C,L                      ; 077A  4D
        LD B,H                      ; 077B  44
        POP HL                      ; 077C  E1
        RET                         ; 077D  C9

;---------------------------------------------------------------------------
; A cél FCB-jének alaphelyzete
;---------------------------------------------------------------------------
SETDEST:
        XOR A                       ; 077E  AF
        LD IX,DSTFCB                ; 077F  DD218009
        PUSH IX                     ; 0783  DDE5
        POP DE                      ; 0785  D1
        LD (IX+06h),A               ; 0786  DD7706
        LD (IX+07h),A               ; 0789  DD7707
        LD C,A                      ; 078C  4F
        DEC A                       ; 078D  3D
        LD (DE),A                   ; 078E  12
        RET                         ; 078F  C9
OPT_FOUND:
        LD A,(OPTS2)                ; 0790  3A150A
        OR (HL)                     ; 0793  B6
        INC DE                      ; 0794  13
        POP HL                      ; 0795  E1
        LD C,0AFh                   ; 0796  0EAF
OPT_SET:
        SET 0,A                     ; 0798  CBC7
        LD (OPTS2),A                ; 079A  32150A
        EXX                         ; 079D  D9
        LD C,A                      ; 079E  4F
        EXX                         ; 079F  D9
        PUSH HL                     ; 07A0  E5
        CALL ENDCHK0                ; 07A1  CD9706
        LD A,C                      ; 07A4  79
        CP 2Fh                      ; 07A5  FE2F
        JR NZ,OPT_NONE              ; 07A7  2010
OPT_LOOK:
        LD A,(DE)                   ; 07A9  1A
        CALL UPCASE                 ; 07AA  CDFA08
        CP (HL)                     ; 07AD  BE
        INC HL                      ; 07AE  23
        JR Z,OPT_FOUND              ; 07AF  28DF
        INC HL                      ; 07B1  23
        LD A,(HL)                   ; 07B2  7E
        OR A                        ; 07B3  B7
        JR NZ,OPT_LOOK              ; 07B4  20F3
        OR 8Eh                      ; 07B6  F68E        8Eh (.IPARM); a JP Z sosem ugrik
        JP Z,LAF1B                  ; 07B8  CA1BAF
OPT_RET:
        POP HL                      ; 07BB  E1
        RET                         ; 07BC  C9

;---------------------------------------------------------------------------
; A1h, ha a talált bejegyzés könyvtár, vagy rejtett és nem volt /H
;---------------------------------------------------------------------------
HIDDENCHK:
        LD A,(IX+43h)               ; 07BD  DD7E43
        CPL                         ; 07C0  2F
        LD L,A                      ; 07C1  6F
        LD A,(OPTS2)                ; 07C2  3A150A
        OR L                        ; 07C5  B5
        CPL                         ; 07C6  2F
        AND 17h                     ; 07C7  E617
HID_NO:
        LD A,0A1h                   ; 07C9  3EA1
        SCF                         ; 07CB  37
        RET NZ                      ; 07CC  C0
        LD A,(STATE)                ; 07CD  3A130A
        AND L                       ; 07D0  A5
        AND 10h                     ; 07D1  E610
        JR NZ,HID_NO                ; 07D3  20F4
        RET                         ; 07D5  C9

;---------------------------------------------------------------------------
; Elérhetetlen könyvtári kód: név átlépése a szövegben
;---------------------------------------------------------------------------
DEAD2:
        LD B,6                      ; 07D6  0606
        NOP                         ; 07D8  00
        CALL SKIPSP                 ; 07D9  CDEA07
        INC C                       ; 07DC  0C
        JR Z,L07E4                  ; 07DD  2805
        CALL L07E4                  ; 07DF  CDE407
        OR A                        ; 07E2  B7
        RET                         ; 07E3  C9
L07E4:
        CALL ISDELIM                ; 07E4  CD0108
        RET C                       ; 07E7  D8
        RET Z                       ; 07E8  C8
        INC HL                      ; 07E9  23

;---------------------------------------------------------------------------
; Szóközök és tabulátorok átlépése. ZF=1: a szöveg végén áll
;---------------------------------------------------------------------------
SKIPSP:
        LD C,0                      ; 07EA  0E00
SKIPN:
        DEC C                       ; 07EC  0D
        SCF                         ; 07ED  37
        RET Z                       ; 07EE  C8
        CALL ISSPACE                ; 07EF  CDF607
        RET NC                      ; 07F2  D0
        INC HL                      ; 07F3  23
        JR SKIPN                    ; 07F4  18F6

;---------------------------------------------------------------------------
; CF=1: szóköz vagy tabulátor; ZF=1: 0 bájt
;---------------------------------------------------------------------------
ISSPACE:
        LD A,(HL)                   ; 07F6  7E
ISSPACE_A:
        CP 20h                      ; 07F7  FE20
        SCF                         ; 07F9  37
        RET Z                       ; 07FA  C8
        CP 9                        ; 07FB  FE09
        SCF                         ; 07FD  37
        RET Z                       ; 07FE  C8
        OR A                        ; 07FF  B7
        RET                         ; 0800  C9

;---------------------------------------------------------------------------
; Elválasztó karakter-e (elérhetetlen könyvtári kód)
;---------------------------------------------------------------------------
ISDELIM:
        PUSH HL                     ; 0801  E5
        PUSH BC                     ; 0802  C5
        LD HL,081Ah                 ; 0803  211A08
        LD C,0Ch                    ; 0806  0E0C
        INC B                       ; 0808  04
        DEC B                       ; 0809  05
        JR Z,L0812                  ; 080A  2806
        LD HL,081Dh                 ; 080C  211D08
        LD BC,9                     ; 080F  010900
L0812:
        CPIR                        ; 0812  EDB1
        POP BC                      ; 0814  C1
        POP HL                      ; 0815  E1
        SCF                         ; 0816  37
        RET NZ                      ; 0817  C0
        OR A                        ; 0818  B7
        RET                         ; 0819  C9
        DB ":-. ",09h,";,=/[]"      ; 081A
        DB 00h                      ; 0825

;---------------------------------------------------------------------------
; Szóközök átlépése BC megőrzésével
;---------------------------------------------------------------------------
SKIPBL:
        PUSH BC                     ; 0826  C5
        CALL SKIPSP                 ; 0827  CDEA07
        POP BC                      ; 082A  C1
        RET                         ; 082B  C9

;---------------------------------------------------------------------------
; Új sor
;---------------------------------------------------------------------------
CRLF:
        LD A,0Dh                    ; 082C  3E0D
        CALL PUTC                   ; 082E  CD3308
        LD A,0Ah                    ; 0831  3E0A

;---------------------------------------------------------------------------
; Egy karakter kiírása (A)
;---------------------------------------------------------------------------
PUTC:
        PUSH DE                     ; 0833  D5
        PUSH BC                     ; 0834  C5
        PUSH HL                     ; 0835  E5
        LD E,A                      ; 0836  5F
        LD C,2                      ; 0837  0E02        BDOS 02h: karakter kiírása
        CALL BDOS                   ; 0839  CD0500
        POP HL                      ; 083C  E1
        POP BC                      ; 083D  C1
        POP DE                      ; 083E  D1
        XOR A                       ; 083F  AF
        RET                         ; 0840  C9

;---------------------------------------------------------------------------
; Fájlnév kiírása az FCB-ből (BC)
;---------------------------------------------------------------------------
PRTNAME:
        PUSH BC                     ; 0841  C5
        PUSH HL                     ; 0842  E5
        LD HL,8                     ; 0843  210800
        ADD HL,BC                   ; 0846  09
        LD B,8                      ; 0847  0608
PN_1:
        LD A,(HL)                   ; 0849  7E
        INC HL                      ; 084A  23
        CP 20h                      ; 084B  FE20
        CALL NZ,PUTC                ; 084D  C43308
        DJNZ PN_1                   ; 0850  10F7
        LD A,(HL)                   ; 0852  7E
        CP 20h                      ; 0853  FE20
        JR Z,PN_2                   ; 0855  2802
        LD A,2Eh                    ; 0857  3E2E
PN_2:
        CALL PUTC                   ; 0859  CD3308
        LD B,3                      ; 085C  0603
PN_3:
        LD A,(HL)                   ; 085E  7E
        INC HL                      ; 085F  23
        CALL PUTC                   ; 0860  CD3308
        DJNZ PN_3                   ; 0863  10F9
        POP HL                      ; 0865  E1
        POP BC                      ; 0866  C1
        RET                         ; 0867  C9

;---------------------------------------------------------------------------
; Az A sorszámú üzenet kiírása
;---------------------------------------------------------------------------
PRTMSG:
        PUSH AF                     ; 0868  F5
        CALL CRLF                   ; 0869  CD2C08
        POP AF                      ; 086C  F1
        PUSH HL                     ; 086D  E5
        CALL FINDMSG                ; 086E  CDE608
        JR C,PM_RET                 ; 0871  380D
PM_1:
        LD A,(HL)                   ; 0873  7E
        OR A                        ; 0874  B7
        JR Z,PM_2                   ; 0875  2806
        CALL PUTC                   ; 0877  CD3308
        INC HL                      ; 087A  23
        JR PM_1                     ; 087B  18F6
PM_2:
        CALL CRLF                   ; 087D  CD2C08
PM_RET:
        POP HL                      ; 0880  E1
        RET                         ; 0881  C9

; ÜZENETTÁBLA: hossz, azonosító, szöveg, 0. Lezárás: FFh
MSGTAB:
        DB 26,01h                   ; 0882
        DB "*** Invalid transformation",0; 0884
        DB 31,02h                   ; 089F
        DB "*** Invalid transformation file",0; 08A1
        DB 33,03h                   ; 08C1
        DB "*** Transformation file not found",0; 08C3
        DB 0FFh                     ; 08E5              lezárás

;---------------------------------------------------------------------------
; Az A sorszámú üzenet címe HL-be, CF=1 ha nincs
;---------------------------------------------------------------------------
FINDMSG:
        PUSH BC                     ; 08E6  C5
        LD HL,MSGTAB                ; 08E7  218208
        LD BC,0                     ; 08EA  010000
L08ED:
        ADD HL,BC                   ; 08ED  09
        LD C,(HL)                   ; 08EE  4E
        INC C                       ; 08EF  0C
        SCF                         ; 08F0  37
        JR Z,L08F8                  ; 08F1  2805
        INC HL                      ; 08F3  23
        CP (HL)                     ; 08F4  BE
        INC HL                      ; 08F5  23
        JR NZ,L08ED                 ; 08F6  20F5
L08F8:
        POP BC                      ; 08F8  C1
        RET                         ; 08F9  C9

;---------------------------------------------------------------------------
; Nagybetűsítés; a 90h-98h ékezetes kisbetűket is a 80h-88h nagybetűkre váltja
;---------------------------------------------------------------------------
UPCASE:
        CP 61h                      ; 08FA  FE61
        RET C                       ; 08FC  D8
        CP 7Bh                      ; 08FD  FE7B
        JR C,L090A                  ; 08FF  3809
        CP 90h                      ; 0901  FE90
        RET C                       ; 0903  D8
        CP 99h                      ; 0904  FE99
        RET NC                      ; 0906  D0
        SUB 10h                     ; 0907  D610
        RET                         ; 0909  C9
L090A:
        SUB 20h                     ; 090A  D620
        RET                         ; 090C  C9

;---------------------------------------------------------------------------
; Kisbetűsítés, a párja
;---------------------------------------------------------------------------
LOCASE:
        CP 41h                      ; 090D  FE41
        RET C                       ; 090F  D8
        CP 5Bh                      ; 0910  FE5B
        JR C,L091D                  ; 0912  3809
        CP 80h                      ; 0914  FE80
        RET C                       ; 0916  D8
        CP 89h                      ; 0917  FE89
        RET NC                      ; 0919  D0
        ADD A,10h                   ; 091A  C610
        RET                         ; 091C  C9
L091D:
        ADD A,20h                   ; 091D  C620
        RET                         ; 091F  C9

;---------------------------------------------------------------------------
; MUNKATERÜLET
; Keresési FCB a forráshoz; utána a talált fájl FCB-je
;---------------------------------------------------------------------------
SRCFCB:
        DS 48,0                     ; 0920
SRCFILE:
        DS 48,0                     ; 0950

; A cél keresési FCB-je; utána a létrehozott fájlé
DSTFCB:
        DS 48,0                     ; 0980
DSTFILE:
        DS 96,0                     ; 09B0

; Az átmásolt fájlok száma
FILECNT:
        DB 00h                      ; 0A10
        DB 00h                      ; 0A11
TFLAG:
        DB 00h                      ; 0A12              bit 0: volt /T
STATE:
        DB 00h                      ; 0A13              belső állapotbitek
OPTS:
        DB 00h                      ; 0A14              bit 1: /H, bit 5: /C, bit 6: cél /A, bit 7: forrás /A
OPTS2:
        DB 00h                      ; 0A15
SAVESP:
        DB 00h                      ; 0A16
        DB 00h                      ; 0A17
INBUF:
        DB 00h                      ; 0A18              a bemeneti puffer címe
        DB 00h                      ; 0A19
INSIZE:
        DB 00h                      ; 0A1A              a bemeneti puffer hossza
        DB 00h                      ; 0A1B
OUTBUF:
        DB 00h                      ; 0A1C              a kimeneti puffer címe (a táblafájlnál: hátralévő bájtok)
        DB 00h                      ; 0A1D
OUTLEN:
        DB 00h                      ; 0A1E              az átalakított adat hossza
        DB 00h                      ; 0A1F
        DB 00h                      ; 0A20
SAVENAME:
        DS 12,0                     ; 0A21              a cél névmintája

; A betöltési útvonal másolata
LOADPATHBUF:
        DS 64,0                     ; 0A2D

; A paramétersor másolata
CMDLINE:
        DS 128,0                    ; 0A6D

; Átalakítási tábla: 256 bájt első új karakter, 256 bájt második. 0 = nincs csere
TRTAB:
        DS 787,0                    ; 0AED

        END
