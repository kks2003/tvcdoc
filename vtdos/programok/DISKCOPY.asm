;===========================================================================
; DISKCOPY.COM 1.2 - teljes lemez másolása a VT-DOS-hoz (Copyright 1987 IS Systems Ltd.)
; Kommentelt disassembly. Eredeti: UTILS\DISKCOPY.COM, 13184 bájt, MD5 f6347cf0d1e0706c001fcaae6675ac18
;
; Formátum: DISKCOPY d: [d:]
; Fordítás: sjasmplus --raw=DISKCOPY.NEW DISKCOPY.asm  (az eredetivel bájtra azonos fájlt ad)
;
; A programot C nyelven írták (ugyanaz a fordító, mint az XDIR.COM-nál); a lemezkezelő rutinok kézzel írt Z80 kódok.
; Hívási mód: a paraméterek a veremben vannak (az első legfelül), az eredmény HL-ben, a hívó takarít.
;===========================================================================

BDOS         EQU 0005h              ; VT-BDOS belépési pont, C = funkció
MEMTOP       EQU 0006h              ; a szabad memória teteje
FISH         EQU 0008h              ; VT-DOS fájlkezelő, A = funkció
DISKIO       EQU 0010h              ; közvetlen lemezkezelő, A = funkció

        ORG 0100h

        JP START                    ; 0100  C3072C

; Azonosító szöveg a TYPE parancsnak (1Ah = szövegvég)
IDENT:
        DB 1Bh,"l",0Dh,"VT-DOS DISKCO"; 0103
        DB "PY 1.2",0Dh,0Ah,"Copyrigh"; 0113
        DB "t (1987) IS Syst"       ; 0123
        DB "ems Ltd.",0Dh,0Ah,1Ah   ; 0133

; VÁLTOZÓK
SRCDRV:
        DB 00h                      ; 013E              a forrásmeghajtó száma (1 = A:)
        DB 00h                      ; 013F
DSTDRV:
        DB 00h                      ; 0140              a célmeghajtó száma
        DB 00h                      ; 0141
APRICOT:
        DB 00h                      ; 0142              a forrás Apricot formátumú
        DB 00h                      ; 0143
OPT_X:
        DB 00h                      ; 0144              0: /X, nincs kérdés (se felülírás, se lemezcserék)
        DB 00h                      ; 0145
ONEDRIVE:
        DB 00h                      ; 0146              a két meghajtó ugyanaz a fizikai egység
        DB 00h                      ; 0147
NERRORS:
        DB 00h                      ; 0148
        DB 00h                      ; 0149
IO_BC:
        DB 00h                      ; 014A              a DISKIO által visszaadott regiszterek
        DB 00h                      ; 014B
IO_HL:
        DB 00h                      ; 014C
        DB 00h                      ; 014D
FMTBUF:
        DB 00h                      ; 014E              a formázandó sáv képe (1964h bájt)
        DB 00h                      ; 014F
SECBUF:
        DB 00h                      ; 0150              szektorpuffer, 512 bájt
V0151:
        DB 00h                      ; 0151
V0152:
        DS 6,0                      ; 0152
V0158:
        DS 4,0                      ; 0158
        DB "G+",0F5h,0CDh,0Eh,0Ch,0C4h,"$",0Ch,0C2h,":+"; 015C
V0168:
        DB "~",0F6h                 ; 0168
V016A:
        DB "@w",0F1h,0FEh,",",0C0h,0CDh,"U",0Bh,0C2h,0C1h,04h,0C3h,",+>"; 016A
        DB 01h,"2-=",0C9h,">",0FFh,"2.=",0C3h,"Y+",0AFh,"2."; 017A
        DB "=",0C3h,"@",0Bh,">",01h,"2.=",0C3h,"Y+",0AFh,0C3h,"}+"; 018A
        DB ">",0FFh,0C3h,"}+:",8Dh,"@/o:",0ECh,"<",0B7h,0CAh,"Y"; 019A
        DB "+}2"                    ; 01AA
V01AD:
        DB 8Dh,"@2*=",0C3h,"Y+>",01h,"2",0EAh,"<",0C3h,"Y+"; 01AD
        DB 0AFh,"2",0EAh,"<",0C3h,"Y+>",0FFh,"2",0F2h,"<",0CDh,0C4h,"(",0AFh; 01BD
        DB "2",0F2h,"<z",0B7h,0C2h,9Dh,04h,":",11h,">",0FEh," ",0C0h,"{="; 01CD
        DB 0F8h,0CAh,9Dh,04h,0FEh,10h,0D2h,9Dh,04h,"<2",0F1h,"<",0AFh,"gk"; 01DD
        DB 0C3h,"4",1Bh,0CDh,0C4h,"(z",0B7h,0C2h,9Dh,04h,":",0ECh,"<",0B7h,0C8h; 01ED
        DB "{",0B7h,0CAh,0E1h,"+",0FEh,0Ah,0DCh,9Dh,04h,":",11h,">",0FEh," ",0C2h; 01FD
        DB 0E1h,"+{22=",0CDh,"+",19h,0CDh,"?",04h,0C3h,"p",1Ah,0CDh; 020D
        DB "U",0Bh,0C2h,9Dh,04h,0F5h,":",0E9h,"=",0FEh,08h,0DAh,0FEh,"+",0CDh,0CDh; 021D
        DB 04h,">",07h,"!",0E3h,"=w#",22h,"?=:",0ECh,"<",0B7h,0Eh; 022D
        DB 03h,0C4h,0A9h,1Bh,0F1h,0FEh,",",0CAh,0EAh,"+",0C9h,":,=",0B7h,0C2h; 023D
        DB 0C1h,04h,0CDh,0C8h,0Bh,"*F=+",0CDh,"qN",0B7h,0CAh,"1,"; 024D
        DB 0CDh,"4O",0C3h,0DFh,04h,"=2,=*F=~#",22h; 025D
        DB "F=",0FEh,"!",0D2h,"5,",0C9h,0CDh,0C8h,0Bh,0FEh,"(",0C2h,9Dh,04h; 026D
        DB 0CDh,")",0Bh,0FEh,"'",0C2h,9Dh,04h,0CDh,"U",0Bh,0C2h,9Dh,04h,0FEh,"'"; 027D
        DB 0C2h,9Dh,04h,0CDh,")",0Bh,0FEh,")",0C2h,9Dh,04h,0CDh,"@",0Bh,":",0ECh; 028D
        DB "<",0B7h,0C0h,":",0E9h,"=",0FEh,06h,0DAh,"x,>",06h,11h,0EAh,"="; 029D
        DB "!]?G~",0B7h,0C2h,0B5h,04h,1Ah,"w#",13h,05h,0C2h,84h; 02AD
        DB ",p",0C9h,0CDh,0D4h,",",0CDh,0C8h,0Bh,0FEh,"/",0C2h,9Dh,04h,0CDh,"U"; 02BD
        DB 0Bh,0C4h,0CCh,",",0FEh,"/",0C2h,9Dh,04h,0CDh,"@",0Bh,0CDh,0FCh,0Ch,"#"; 02CD
        DB "~",0E6h,0D0h,0C2h,0B5h,04h,0E5h,"~",0F6h,"$w",0CDh,"2'",0E1h,"+"; 02DD
        DB 22h,0DAh,"=>",03h,"2",0D1h,"=!",00h,00h,22h,0D2h,"=",0C3h,0B1h; 02ED
        DB "&",0F5h,">",01h,"2",0E9h,"=",0F1h,0C9h,":",0E4h,"=",0B7h,0C8h,0C1h,0C3h; 02FD
        DB 0C7h,04h,11h,80h,00h,0CDh,"U",0Bh,0C2h,06h,"-",0F5h,0B7h,0D5h,0CDh,0FCh; 030D
        DB 0Ch,0CDh,15h,"-",0D1h,"~",0B2h,"w#~",0E6h,"d",0C2h,0Ch,"-~"; 031D
        DB 0E6h,03h,0B3h,"w",0F1h,0FEh,",",0CAh,0E0h,",",0C9h,0CDh,9Dh,04h,0C3h,00h; 032D
        DB "-",0F6h,10h,"w",0CDh,0B5h,04h,0C3h,0FFh,",~",0E6h,7Fh,0FEh,"B",0D8h; 033D
        DB 0AFh,"w",0E5h            ; 034D
TRACKS:
        DB 00h                      ; 0350              a forráslemez sávjainak száma
        DB 00h                      ; 0351
SECTORS:
        DB 00h                      ; 0352              szektor sávonként
        DB 00h                      ; 0353
SIDES:
        DB 00h                      ; 0354
        DB 00h                      ; 0355
SRCDBL:
        DB 00h                      ; 0356              a forrás 40 sávos lemez 80 sávos meghajtóban
        DB 00h                      ; 0357
DSTDBL:
        DB 00h                      ; 0358              ugyanez a célra
        DB 00h                      ; 0359
SRCUNIT:
        DB 00h                      ; 035A              fizikai egység
        DB 00h                      ; 035B
DSTUNIT:
        DB 00h                      ; 035C
        DB 00h                      ; 035D
ASKED:
        DB 00h                      ; 035E
        DB 00h                      ; 035F
CMDBUF:
        DS 129,0                    ; 0360
P_SRC:
        DB 00h                      ; 03E1
        DB 00h                      ; 03E2
P_CMD:
        DB 00h                      ; 03E3
        DB 00h                      ; 03E4
P_LEN:
        DB 00h                      ; 03E5
        DB 00h                      ; 03E6
P_I:
        DB 00h                      ; 03E7
        DB 00h                      ; 03E8
V03E9:
        DB 00h                      ; 03E9
        DB 00h                      ; 03EA
V03EB:
        DB 00h                      ; 03EB
        DB 00h                      ; 03EC
V03ED:
        DB 00h                      ; 03ED
        DB 00h                      ; 03EE
V03EF:
        DB 00h                      ; 03EF
        DB 00h                      ; 03F0
V03F1:
        DB 00h                      ; 03F1
        DB 00h                      ; 03F2
V03F3:
        DB 00h                      ; 03F3
        DB 00h                      ; 03F4
V03F5:
        DB 00h                      ; 03F5
        DB 00h                      ; 03F6
V03F7:
        DB 00h                      ; 03F7
        DB 00h                      ; 03F8
FORMATTING:
        DB 00h                      ; 03F9              FFFFh: a célt másolás közben formázni kell
        DB 00h                      ; 03FA
Q_TRACK:
        DS 20,0                     ; 03FB              a pufferekben lévő sávok száma
Q_SIDE:
        DS 20,0                     ; 040F              az oldalak száma
Q_BUF:
        DS 20,0                     ; 0423              a sávpufferek címei (legfeljebb 10)
V0437:
        DB 00h                      ; 0437
        DB 00h                      ; 0438
V0439:
        DB 00h                      ; 0439
        DB 00h                      ; 043A
V043B:
        DB 00h                      ; 043B
        DB 00h                      ; 043C
V043D:
        DB 00h                      ; 043D
        DB 00h                      ; 043E
V043F:
        DB 00h                      ; 043F
        DB 00h                      ; 0440
V0441:
        DB 00h                      ; 0441
        DB 00h                      ; 0442
V0443:
        DB 00h                      ; 0443
        DB 00h                      ; 0444
V0445:
        DB 00h                      ; 0445
        DB 00h                      ; 0446
V0447:
        DB 00h                      ; 0447
        DB 00h                      ; 0448
V0449:
        DB 00h                      ; 0449
        DB 00h                      ; 044A
V044B:
        DB 00h                      ; 044B
        DB 00h                      ; 044C
V044D:
        DB 00h                      ; 044D
        DB 00h                      ; 044E
V044F:
        DB 00h                      ; 044F
        DB 00h                      ; 0450
V0451:
        DB 00h                      ; 0451
        DB 00h                      ; 0452
V0453:
        DB 00h                      ; 0453
        DB 00h                      ; 0454
V0455:
        DB 00h                      ; 0455
        DB 00h                      ; 0456
V0457:
        DB 00h                      ; 0457
        DB 00h                      ; 0458
V0459:
        DB 00h                      ; 0459
        DB 00h                      ; 045A
V045B:
        DB 00h                      ; 045B
        DB 00h                      ; 045C
V045D:
        DB 00h                      ; 045D
        DB 00h                      ; 045E
V045F:
        DB 00h                      ; 045F
        DB 00h                      ; 0460
V0461:
        DB 00h                      ; 0461
        DB 00h                      ; 0462
V0463:
        DB 00h                      ; 0463
        DB 00h                      ; 0464
V0465:
        DB 00h                      ; 0465
        DB 00h                      ; 0466
V0467:
        DB 00h                      ; 0467
        DB 00h                      ; 0468
V0469:
        DB 00h                      ; 0469
        DB 00h                      ; 046A

; TÁBLÁZATOK
UNITMASK:
        DW 0001h                    ; 046B              egységszám -> DISKIO bitmaszk
        DW 0002h                    ; 046D
        DW 0004h                    ; 046F
        DW FISH                     ; 0471
T_TRACKS:
        DW 0050h                    ; 0473              sávok a FATID (F8h-FFh) szerint
        DW 0050h                    ; 0475
        DW 0050h                    ; 0477
        DW 0050h                    ; 0479
        DW 0028h                    ; 047B
        DW 0028h                    ; 047D
        DW 0028h                    ; 047F
        DW 0028h                    ; 0481
T_SECTORS:
        DW 0009h                    ; 0483              szektor/sáv a FATID szerint
        DW 0009h                    ; 0485
        DW FISH                     ; 0487
        DW FISH                     ; 0489
        DW 0009h                    ; 048B
        DW 0009h                    ; 048D
        DW FISH                     ; 048F
        DW FISH                     ; 0491
T_SIDES:
        DW 0001h                    ; 0493              oldalak a FATID szerint
        DW 0002h                    ; 0495
        DW 0001h                    ; 0497
        DW 0002h                    ; 0499
        DW 0001h                    ; 049B
        DW 0002h                    ; 049D
        DW 0001h                    ; 049F
        DW 0002h                    ; 04A1

;---------------------------------------------------------------------------
; FŐFÜGGVÉNY
;---------------------------------------------------------------------------
MAIN:
        LD HL,1964h                 ; 04A3  216419      puffer a sávformázáshoz
        PUSH HL                     ; 04A6  E5
        CALL SBRK                   ; 04A7  CD282C
        POP BC                      ; 04AA  C1
        LD (FMTBUF),HL              ; 04AB  224E01
        INC HL                      ; 04AE  23
        CALL C_NOT                  ; 04AF  CDDD2A
        JP Z,MA_1                   ; 04B2  CABD04
        LD HL,0Bh                   ; 04B5  210B00      nincs elég memória
        PUSH HL                     ; 04B8  E5
        CALL EXIT                   ; 04B9  CD9220
        POP BC                      ; 04BC  C1
MA_1:
        CALL MKTRACK                ; 04BD  CD2C1D
        LD HL,0FFFFh                ; 04C0  21FFFF
        LD (OPT_X),HL               ; 04C3  224401
        LD HL,0                     ; 04C6  210000
        LD (NERRORS),HL             ; 04C9  224801      parancssor vagy kérdések
        CALL PARSEARGS              ; 04CC  CD5307
        LD HL,(SRCDRV)              ; 04CF  2A3E01      a két meghajtó fizikai egysége
        PUSH HL                     ; 04D2  E5
        CALL TOUNIT                 ; 04D3  CD611B
        POP BC                      ; 04D6  C1
        LD (SRCUNIT),HL             ; 04D7  225A03
        LD HL,(DSTDRV)              ; 04DA  2A4001
        PUSH HL                     ; 04DD  E5
        CALL TOUNIT                 ; 04DE  CD611B
        POP BC                      ; 04E1  C1
        LD (DSTUNIT),HL             ; 04E2  225C03
        LD HL,(SRCUNIT)             ; 04E5  2A5A03
        PUSH HL                     ; 04E8  E5
        CALL VALIDDRV               ; 04E9  CDE01F
        POP BC                      ; 04EC  C1
        CALL C_NOT                  ; 04ED  CDDD2A
        JP Z,MA_2                   ; 04F0  CAFB04
        LD HL,2                     ; 04F3  210200
        PUSH HL                     ; 04F6  E5
        CALL EXIT                   ; 04F7  CD9220
        POP BC                      ; 04FA  C1
MA_2:
        LD HL,(DSTUNIT)             ; 04FB  2A5C03
        PUSH HL                     ; 04FE  E5
        CALL VALIDDRV               ; 04FF  CDE01F
        POP BC                      ; 0502  C1
        CALL C_NOT                  ; 0503  CDDD2A
        JP Z,MA_3                   ; 0506  CA1105
        LD HL,3                     ; 0509  210300
        PUSH HL                     ; 050C  E5
        CALL EXIT                   ; 050D  CD9220
        POP BC                      ; 0510  C1
MA_3:
        CALL FLUSHALL               ; 0511  CD861C      pufferek kiírása
        LD HL,(DSTUNIT)             ; 0514  2A5C03
        PUSH HL                     ; 0517  E5
        LD HL,(SRCUNIT)             ; 0518  2A5A03
        CALL C_EQ                   ; 051B  CDC92A
        JP Z,MA_4                   ; 051E  CA2A05
        LD HL,0FFFFh                ; 0521  21FFFF
        LD (ONEDRIVE),HL            ; 0524  224601
        JP MA_5                     ; 0527  C33005
MA_4:
        LD HL,0                     ; 052A  210000
        LD (ONEDRIVE),HL            ; 052D  224601
MA_5:
        CALL NEWLINE                ; 0530  CDA423
        LD HL,0                     ; 0533  210000
        LD (ASKED),HL               ; 0536  225E03
        LD HL,(ONEDRIVE)            ; 0539  2A4601
        LD A,H                      ; 053C  7C
        OR L                        ; 053D  B5
        JP NZ,MA_6                  ; 053E  C24405
        LD HL,(OPT_X)               ; 0541  2A4401
MA_6:
        CALL C_BOOL                 ; 0544  CDC12A      lemezek behelyezésének kérése
        JP Z,MA_7                   ; 0547  CA7005
        LD HL,(V2A83)               ; 054A  2A832A      22h: "Insert source disk in drive"
        PUSH HL                     ; 054D  E5
        CALL PRTMSG                 ; 054E  CD5723
        POP BC                      ; 0551  C1
        LD HL,(SRCDRV)              ; 0552  2A3E01
        DEC HL                      ; 0555  2B
        LD DE,0041h                 ; 0556  114100
        ADD HL,DE                   ; 0559  19
        PUSH HL                     ; 055A  E5
        CALL PUTCH                  ; 055B  CD9A23
        POP BC                      ; 055E  C1
        LD HL,003Ah                 ; 055F  213A00
        PUSH HL                     ; 0562  E5
        CALL PUTCH                  ; 0563  CD9A23
        POP BC                      ; 0566  C1
        CALL NEWLINE                ; 0567  CDA423
        LD HL,0FFFFh                ; 056A  21FFFF
        LD (ASKED),HL               ; 056D  225E03
MA_7:
        LD HL,(ONEDRIVE)            ; 0570  2A4601
        CALL C_NOT                  ; 0573  CDDD2A
        JP Z,MA_8                   ; 0576  CA7C05
        LD HL,(OPT_X)               ; 0579  2A4401
MA_8:
        CALL C_BOOL                 ; 057C  CDC12A
        JP Z,MA_9                   ; 057F  CAA805
        LD HL,(V2A87)               ; 0582  2A872A      23h: "Insert target disk in drive"
        PUSH HL                     ; 0585  E5
        CALL PRTMSG                 ; 0586  CD5723
        POP BC                      ; 0589  C1
        LD HL,(DSTDRV)              ; 058A  2A4001
        DEC HL                      ; 058D  2B
        LD DE,0041h                 ; 058E  114100
        ADD HL,DE                   ; 0591  19
        PUSH HL                     ; 0592  E5
        CALL PUTCH                  ; 0593  CD9A23
        POP BC                      ; 0596  C1
        LD HL,003Ah                 ; 0597  213A00
        PUSH HL                     ; 059A  E5
        CALL PUTCH                  ; 059B  CD9A23
        POP BC                      ; 059E  C1
        CALL NEWLINE                ; 059F  CDA423
        LD HL,0FFFFh                ; 05A2  21FFFF
        LD (ASKED),HL               ; 05A5  225E03
MA_9:
        LD HL,(ASKED)               ; 05A8  2A5E03
        LD A,H                      ; 05AB  7C
        OR L                        ; 05AC  B5
        JP Z,MA_10                  ; 05AD  CAC405
MA_RET:
        LD HL,(V2A85)               ; 05B0  2A852A      24h: "Press RETURN to continue..."; RETURN-re vár
        PUSH HL                     ; 05B3  E5
        CALL PRTMSG                 ; 05B4  CD5723
        POP BC                      ; 05B7  C1
        CALL GETCH                  ; 05B8  CD7223
        LD DE,0FFF3h                ; 05BB  11F3FF
        ADD HL,DE                   ; 05BE  19
        LD A,H                      ; 05BF  7C
        OR L                        ; 05C0  B5
        JP NZ,MA_RET                ; 05C1  C2B005
MA_10:
        CALL NEWLINE                ; 05C4  CDA423
        LD HL,(V2A4F)               ; 05C7  2A4F2A      08h: "Copying from drive"
        PUSH HL                     ; 05CA  E5
        CALL PRTMSG                 ; 05CB  CD5723
        POP BC                      ; 05CE  C1
        LD HL,(SRCDRV)              ; 05CF  2A3E01
        DEC HL                      ; 05D2  2B
        LD DE,0041h                 ; 05D3  114100
        ADD HL,DE                   ; 05D6  19
        PUSH HL                     ; 05D7  E5
        CALL PUTCH                  ; 05D8  CD9A23
        POP BC                      ; 05DB  C1
        LD HL,(V2A51)               ; 05DC  2A512A      09h: ": to drive"
        PUSH HL                     ; 05DF  E5
        CALL PRTMSG                 ; 05E0  CD5723
        POP BC                      ; 05E3  C1
        LD HL,(DSTDRV)              ; 05E4  2A4001
        DEC HL                      ; 05E7  2B
        LD DE,0041h                 ; 05E8  114100
        ADD HL,DE                   ; 05EB  19
        PUSH HL                     ; 05EC  E5
        CALL PUTCH                  ; 05ED  CD9A23
        POP BC                      ; 05F0  C1
        LD HL,(V2A53)               ; 05F1  2A532A      0Ah: ":"
        PUSH HL                     ; 05F4  E5
        CALL PRTMSG                 ; 05F5  CD5723
        POP BC                      ; 05F8  C1
        CALL NEWLINE                ; 05F9  CDA423
        LD HL,(SRCUNIT)             ; 05FC  2A5A03      a forráslemez felismerése
        PUSH HL                     ; 05FF  E5
        CALL DETECT                 ; 0600  CDF10C      a célmeghajtó és a céllemez vizsgálata
        POP BC                      ; 0603  C1
        LD HL,(SRCUNIT)             ; 0604  2A5A03
        PUSH HL                     ; 0607  E5
        LD HL,(DSTUNIT)             ; 0608  2A5C03
        PUSH HL                     ; 060B  E5
        CALL PREPDST                ; 060C  CD1E10
        POP BC                      ; 060F  C1
        POP BC                      ; 0610  C1
        LD HL,(SRCUNIT)             ; 0611  2A5A03      a másolás
        PUSH HL                     ; 0614  E5
        LD HL,(DSTUNIT)             ; 0615  2A5C03
        PUSH HL                     ; 0618  E5
        CALL COPYDISK               ; 0619  CD8018
        POP BC                      ; 061C  C1
        POP BC                      ; 061D  C1
        LD HL,(NERRORS)             ; 061E  2A4801
        LD A,H                      ; 0621  7C
        OR L                        ; 0622  B5
        JP Z,MA_OK                  ; 0623  CA4C06
        LD HL,(MSGNO)               ; 0626  2A452A      03h: "Warning:"
        PUSH HL                     ; 0629  E5
        CALL PRTMSG                 ; 062A  CD5723
        POP BC                      ; 062D  C1
        LD HL,(NERRORS)             ; 062E  2A4801
        PUSH HL                     ; 0631  E5
        CALL PRTNUM                 ; 0632  CDDA23
        POP BC                      ; 0635  C1
        LD HL,(V2A47)               ; 0636  2A472A      04h: "errors were detected, target disk may be unusable."
        PUSH HL                     ; 0639  E5
        CALL PRTMSG                 ; 063A  CD5723
        POP BC                      ; 063D  C1
        CALL NEWLINE                ; 063E  CDA423
        LD HL,1                     ; 0641  210100
        PUSH HL                     ; 0644  E5
        CALL DIE1                   ; 0645  CD7A20
        POP BC                      ; 0648  C1
        JP MA_END                   ; 0649  C35706
MA_OK:
        LD HL,(V2A49)               ; 064C  2A492A      05h: "Disk successfully copied"
        PUSH HL                     ; 064F  E5
        CALL PRTMSG                 ; 0650  CD5723
        POP BC                      ; 0653  C1
        CALL NEWLINE                ; 0654  CDA423
MA_END:
        RET                         ; 0657  C9

;---------------------------------------------------------------------------
; KAPCSOLÓK
; Csak a /X-et ismeri (nincs benne a súgóban): elhagyja a felülírási kérdést és a sok lemezcsere miatti figyelmeztetést.
;---------------------------------------------------------------------------
OPTIONS:
        LD HL,2                     ; 0658  210200
        ADD HL,SP                   ; 065B  39
        CALL LDW                    ; 065C  CD7A2B
        LD A,(HL)                   ; 065F  7E
        OR A                        ; 0660  B7
        JP Z,OP_RET                 ; 0661  CAE106
        LD HL,2                     ; 0664  210200
        ADD HL,SP                   ; 0667  39
        CALL LDW                    ; 0668  CD7A2B
        CALL LDB                    ; 066B  CD742B
        LD DE,0FFD1h                ; 066E  11D1FF
        ADD HL,DE                   ; 0671  19
        LD A,H                      ; 0672  7C
        OR L                        ; 0673  B5
        JP Z,OP_1                   ; 0674  CA7F06
        LD HL,1                     ; 0677  210100
        PUSH HL                     ; 067A  E5
        CALL EXIT                   ; 067B  CD9220
        POP BC                      ; 067E  C1
OP_1:
        LD HL,2                     ; 067F  210200
        ADD HL,SP                   ; 0682  39
        PUSH HL                     ; 0683  E5
        CALL LDW                    ; 0684  CD7A2B
        INC HL                      ; 0687  23
        CALL STW                    ; 0688  CD7F2B
        CALL LDB                    ; 068B  CD742B
        PUSH HL                     ; 068E  E5
        CALL TOLOWUP                ; 068F  CD2220
        POP BC                      ; 0692  C1
        JP OP_SW                    ; 0693  C3B206
OP_X:
        LD HL,0                     ; 0696  210000
        LD (OPT_X),HL               ; 0699  224401
        JP OP_SPC                   ; 069C  C3C206
OP_BAD0:
        LD HL,1                     ; 069F  210100
        PUSH HL                     ; 06A2  E5
        CALL EXIT                   ; 06A3  CD9220
        POP BC                      ; 06A6  C1
OP_BAD:
        LD HL,4                     ; 06A7  210400
        PUSH HL                     ; 06AA  E5
        CALL EXIT                   ; 06AB  CD9220
        POP BC                      ; 06AE  C1
        JP OP_SPC                   ; 06AF  C3C206
OP_SW:
        CALL C_SWITCH               ; 06B2  CD872B
        DW OP_X                     ; 06B5
        DW 0058h                    ; 06B7
        DW OP_BAD0                  ; 06B9
        DW 0000h                    ; 06BB
        DW 0000h                    ; 06BD
OP_DEF:
        JP OP_BAD                   ; 06BF  C3A706
OP_SPC:
        LD HL,2                     ; 06C2  210200
        ADD HL,SP                   ; 06C5  39
        PUSH HL                     ; 06C6  E5
        CALL LDW                    ; 06C7  CD7A2B
        INC HL                      ; 06CA  23
        CALL STW                    ; 06CB  CD7F2B
        CALL LDB                    ; 06CE  CD742B
        LD DE,0FFE0h                ; 06D1  11E0FF
        ADD HL,DE                   ; 06D4  19
        CALL C_NOT                  ; 06D5  CDDD2A
        JP Z,OP_NEXT                ; 06D8  CADE06
        JP OP_SPC                   ; 06DB  C3C206
OP_NEXT:
        JP OPTIONS                  ; 06DE  C35806
OP_RET:
        RET                         ; 06E1  C9

;---------------------------------------------------------------------------
; MEGHAJTÓ BEKÉRÉSE. ASKDRIVE(üzenet); addig kérdez, amíg érvényes betűt nem kap
;---------------------------------------------------------------------------
ASKDRIVE:
        DEC SP                      ; 06E2  3B
AD_1:
        LD HL,3                     ; 06E3  210300
        ADD HL,SP                   ; 06E6  39
        CALL LDW                    ; 06E7  CD7A2B
        PUSH HL                     ; 06EA  E5
        CALL PRTMSG                 ; 06EB  CD5723
        POP BC                      ; 06EE  C1
        LD HL,0                     ; 06EF  210000
        ADD HL,SP                   ; 06F2  39
        PUSH HL                     ; 06F3  E5
        CALL GETCH                  ; 06F4  CD7223
        PUSH HL                     ; 06F7  E5
        CALL TOLOWUP                ; 06F8  CD2220
        POP BC                      ; 06FB  C1
        POP DE                      ; 06FC  D1
        LD A,L                      ; 06FD  7D
        LD (DE),A                   ; 06FE  12
        PUSH HL                     ; 06FF  E5
        CALL TOUPPER                ; 0700  CDBF1F
        POP BC                      ; 0703  C1
        LD A,H                      ; 0704  7C
        OR L                        ; 0705  B5
        JP Z,AD_2                   ; 0706  CA1D07
        LD HL,0                     ; 0709  210000
        ADD HL,SP                   ; 070C  39
        CALL LDB                    ; 070D  CD742B
        LD DE,0FFBFh                ; 0710  11BFFF
        ADD HL,DE                   ; 0713  19
        INC HL                      ; 0714  23
        PUSH HL                     ; 0715  E5
        CALL TOUNIT                 ; 0716  CD611B
        POP BC                      ; 0719  C1
        JP AD_3                     ; 071A  C32007
AD_2:
        LD HL,0                     ; 071D  210000
AD_3:
        PUSH HL                     ; 0720  E5
        CALL VALIDDRV               ; 0721  CDE01F
        POP BC                      ; 0724  C1
        CALL C_NOT                  ; 0725  CDDD2A
        JP NZ,AD_1                  ; 0728  C2E306
        LD HL,0                     ; 072B  210000
        ADD HL,SP                   ; 072E  39
        CALL LDB                    ; 072F  CD742B
        LD DE,0FFBFh                ; 0732  11BFFF
        ADD HL,DE                   ; 0735  19
        INC HL                      ; 0736  23
        INC SP                      ; 0737  33
        RET                         ; 0738  C9

;---------------------------------------------------------------------------
; A forrás- és a célmeghajtó bekérése
;---------------------------------------------------------------------------
ASKBOTH:
        CALL NEWLINE                ; 0739  CDA423
        LD HL,(V2A4B)               ; 073C  2A4B2A      06h: "Enter source drive:"
        PUSH HL                     ; 073F  E5
        CALL ASKDRIVE               ; 0740  CDE206
        POP BC                      ; 0743  C1
        LD (SRCDRV),HL              ; 0744  223E01
        LD HL,(V2A4D)               ; 0747  2A4D2A      07h: "Enter target drive:"
        PUSH HL                     ; 074A  E5
        CALL ASKDRIVE               ; 074B  CDE206
        POP BC                      ; 074E  C1
        LD (DSTDRV),HL              ; 074F  224001
        RET                         ; 0752  C9

;---------------------------------------------------------------------------
; PARANCSSOR ELEMZÉSE. Cél nélkül az aktuális meghajtó a cél, paraméter nélkül mindkettőt bekéri
;---------------------------------------------------------------------------
PARSEARGS:
        LD HL,(P_I)                 ; 0753  2AE703
        PUSH HL                     ; 0756  E5
        LD HL,(P_LEN)               ; 0757  2AE503
        PUSH HL                     ; 075A  E5
        LD HL,(P_CMD)               ; 075B  2AE303
        PUSH HL                     ; 075E  E5
        LD HL,(P_SRC)               ; 075F  2AE103
        PUSH HL                     ; 0762  E5
        LD HL,0080h                 ; 0763  218000
        LD (P_SRC),HL               ; 0766  22E103
        LD HL,CMDBUF                ; 0769  216003
        LD (P_CMD),HL               ; 076C  22E303
        LD HL,(P_SRC)               ; 076F  2AE103
        INC HL                      ; 0772  23
        LD (P_SRC),HL               ; 0773  22E103
        DEC HL                      ; 0776  2B
        CALL LDB                    ; 0777  CD742B
        LD H,0                      ; 077A  2600
        LD (P_LEN),HL               ; 077C  22E503
        LD HL,0                     ; 077F  210000
        LD (P_I),HL                 ; 0782  22E703
PA_L1:
        LD HL,(P_LEN)               ; 0785  2AE503
        EX DE,HL                    ; 0788  EB
        LD HL,(P_I)                 ; 0789  2AE703
        CALL C_LT                   ; 078C  CD052B
        JP Z,PA_L6                  ; 078F  CAD007
        JP PA_L3                    ; 0792  C3B007
PA_L2:
        LD HL,(P_I)                 ; 0795  2AE703
        INC HL                      ; 0798  23
        LD (P_I),HL                 ; 0799  22E703
        DEC HL                      ; 079C  2B
        LD HL,(P_SRC)               ; 079D  2AE103
        INC HL                      ; 07A0  23
        LD (P_SRC),HL               ; 07A1  22E103
        DEC HL                      ; 07A4  2B
        LD HL,(P_CMD)               ; 07A5  2AE303
        INC HL                      ; 07A8  23
        LD (P_CMD),HL               ; 07A9  22E303
        DEC HL                      ; 07AC  2B
        JP PA_L1                    ; 07AD  C38507
PA_L3:
        LD HL,(P_SRC)               ; 07B0  2AE103
        LD A,(HL)                   ; 07B3  7E
        OR A                        ; 07B4  B7
        JP Z,PA_L4                  ; 07B5  CAC807
        LD HL,(P_CMD)               ; 07B8  2AE303
        PUSH HL                     ; 07BB  E5
        LD HL,(P_SRC)               ; 07BC  2AE103
        CALL LDB                    ; 07BF  CD742B
        POP DE                      ; 07C2  D1
        LD A,L                      ; 07C3  7D
        LD (DE),A                   ; 07C4  12
        JP PA_L5                    ; 07C5  C3CD07
PA_L4:
        LD HL,(P_CMD)               ; 07C8  2AE303
        LD (HL),20h                 ; 07CB  3620
PA_L5:
        JP PA_L2                    ; 07CD  C39507
PA_L6:
        LD HL,(P_CMD)               ; 07D0  2AE303
        LD (HL),0                   ; 07D3  3600
        LD HL,CMDBUF                ; 07D5  216003
        LD (P_CMD),HL               ; 07D8  22E303
PA_SP1:
        LD HL,(P_CMD)               ; 07DB  2AE303
        CALL LDB                    ; 07DE  CD742B
        LD DE,0FFE0h                ; 07E1  11E0FF
        ADD HL,DE                   ; 07E4  19
        LD A,H                      ; 07E5  7C
        OR L                        ; 07E6  B5
        JP NZ,PA_1                  ; 07E7  C2F507
        LD HL,(P_CMD)               ; 07EA  2AE303
        INC HL                      ; 07ED  23
        LD (P_CMD),HL               ; 07EE  22E303
        DEC HL                      ; 07F1  2B
        JP PA_SP1                   ; 07F2  C3DB07
PA_1:
        LD HL,(P_CMD)               ; 07F5  2AE303
        LD A,(HL)                   ; 07F8  7E
        OR A                        ; 07F9  B7
        JP Z,PA_ASK                 ; 07FA  CAE208
        LD HL,(P_CMD)               ; 07FD  2AE303
        CALL LDB                    ; 0800  CD742B
        PUSH HL                     ; 0803  E5
        CALL TOUPPER                ; 0804  CDBF1F
        POP BC                      ; 0807  C1
        CALL C_NOT                  ; 0808  CDDD2A
        JP Z,PA_2                   ; 080B  CA1C08
        LD HL,(P_CMD)               ; 080E  2AE303
        PUSH HL                     ; 0811  E5
        CALL OPTIONS                ; 0812  CD5806
        POP BC                      ; 0815  C1
        CALL ASKBOTH                ; 0816  CD3907
        JP PA_7                     ; 0819  C3DF08
PA_2:
        LD HL,(P_CMD)               ; 081C  2AE303
        CALL LDB                    ; 081F  CD742B
        LD DE,0FFBFh                ; 0822  11BFFF
        ADD HL,DE                   ; 0825  19
        INC HL                      ; 0826  23
        LD (SRCDRV),HL              ; 0827  223E01
        LD HL,(P_CMD)               ; 082A  2AE303
        INC HL                      ; 082D  23
        LD (P_CMD),HL               ; 082E  22E303
        CALL LDB                    ; 0831  CD742B
        LD DE,0FFC6h                ; 0834  11C6FF
        ADD HL,DE                   ; 0837  19
        CALL C_BOOL                 ; 0838  CDC12A
        JP Z,PA_3                   ; 083B  CA4608
        LD HL,1                     ; 083E  210100
        PUSH HL                     ; 0841  E5
        CALL EXIT                   ; 0842  CD9220
        POP BC                      ; 0845  C1
PA_3:
        LD HL,(P_CMD)               ; 0846  2AE303
        INC HL                      ; 0849  23
        LD (P_CMD),HL               ; 084A  22E303
        DEC HL                      ; 084D  2B
        LD HL,(P_CMD)               ; 084E  2AE303
        CALL LDB                    ; 0851  CD742B
        LD DE,0FFE0h                ; 0854  11E0FF
        ADD HL,DE                   ; 0857  19
        LD A,H                      ; 0858  7C
        OR L                        ; 0859  B5
        JP Z,PA_3                   ; 085A  CA4608
        LD HL,(P_CMD)               ; 085D  2AE303
        CALL LDB                    ; 0860  CD742B
        PUSH HL                     ; 0863  E5
        CALL TOUPPER                ; 0864  CDBF1F
        POP BC                      ; 0867  C1
        LD A,H                      ; 0868  7C
        OR L                        ; 0869  B5
        JP Z,PA_NODST               ; 086A  CAC008
        LD HL,(P_CMD)               ; 086D  2AE303
        CALL LDB                    ; 0870  CD742B
        LD DE,0FFBFh                ; 0873  11BFFF
        ADD HL,DE                   ; 0876  19
        INC HL                      ; 0877  23
        LD (DSTDRV),HL              ; 0878  224001
        LD HL,(P_CMD)               ; 087B  2AE303
        INC HL                      ; 087E  23
        LD (P_CMD),HL               ; 087F  22E303
        CALL LDB                    ; 0882  CD742B
        LD DE,0FFC6h                ; 0885  11C6FF
        ADD HL,DE                   ; 0888  19
        CALL C_BOOL                 ; 0889  CDC12A
        JP Z,PA_4                   ; 088C  CA9708
        LD HL,1                     ; 088F  210100
        PUSH HL                     ; 0892  E5
        CALL EXIT                   ; 0893  CD9220
        POP BC                      ; 0896  C1
PA_4:
        LD HL,(P_CMD)               ; 0897  2AE303
        INC HL                      ; 089A  23
        LD (P_CMD),HL               ; 089B  22E303
        LD HL,(P_CMD)               ; 089E  2AE303
        CALL LDB                    ; 08A1  CD742B
        LD DE,0FFE0h                ; 08A4  11E0FF
        ADD HL,DE                   ; 08A7  19
        LD A,H                      ; 08A8  7C
        OR L                        ; 08A9  B5
        JP Z,PA_4                   ; 08AA  CA9708
        LD HL,(P_CMD)               ; 08AD  2AE303
        LD A,(HL)                   ; 08B0  7E
        OR A                        ; 08B1  B7
        JP Z,PA_5                   ; 08B2  CABD08
        LD HL,(P_CMD)               ; 08B5  2AE303
        PUSH HL                     ; 08B8  E5
        CALL OPTIONS                ; 08B9  CD5806
        POP BC                      ; 08BC  C1
PA_5:
        JP PA_7                     ; 08BD  C3DF08
PA_NODST:
        LD HL,(P_CMD)               ; 08C0  2AE303
        LD A,(HL)                   ; 08C3  7E
        OR A                        ; 08C4  B7
        JP Z,PA_6                   ; 08C5  CAD908
        LD HL,(P_CMD)               ; 08C8  2AE303
        PUSH HL                     ; 08CB  E5
        CALL OPTIONS                ; 08CC  CD5806
        POP BC                      ; 08CF  C1
        CALL CURDRV                 ; 08D0  CD561B
        LD (DSTDRV),HL              ; 08D3  224001
        JP PA_7                     ; 08D6  C3DF08
PA_6:
        CALL CURDRV                 ; 08D9  CD561B
        LD (DSTDRV),HL              ; 08DC  224001
PA_7:
        JP PA_END                   ; 08DF  C3E508
PA_ASK:
        CALL ASKBOTH                ; 08E2  CD3907
PA_END:
        POP HL                      ; 08E5  E1
        LD (P_SRC),HL               ; 08E6  22E103
        POP HL                      ; 08E9  E1
        LD (P_CMD),HL               ; 08EA  22E303
        POP HL                      ; 08ED  E1
        LD (P_LEN),HL               ; 08EE  22E503
        POP HL                      ; 08F1  E1
        LD (P_I),HL                 ; 08F2  22E703
        RET                         ; 08F5  C9

;---------------------------------------------------------------------------
; Bájt előjel nélkül
;---------------------------------------------------------------------------
UBYTE:
        LD HL,2                     ; 08F6  210200
        ADD HL,SP                   ; 08F9  39
        CALL LDB                    ; 08FA  CD742B
        LD H,0                      ; 08FD  2600
        RET                         ; 08FF  C9

;---------------------------------------------------------------------------
; ÉRVÉNYES LEMEZPARAMÉTEREK A BOOTSZEKTORBAN? CHKBPB(cím); 512 bájtos szektor, 2 hatványa alapegység, 1-7 FAT stb.
;---------------------------------------------------------------------------
CHKBPB:
        LD HL,2                     ; 0900  210200
        ADD HL,SP                   ; 0903  39
        CALL LDW                    ; 0904  CD7A2B
        CALL LDB                    ; 0907  CD742B
        CALL C_NOT                  ; 090A  CDDD2A
        JP Z,L0920                  ; 090D  CA2009
        LD HL,2                     ; 0910  210200
        ADD HL,SP                   ; 0913  39
        CALL LDW                    ; 0914  CD7A2B
        INC HL                      ; 0917  23
        CALL LDB                    ; 0918  CD742B
        DEC HL                      ; 091B  2B
        DEC HL                      ; 091C  2B
        CALL C_NOT                  ; 091D  CDDD2A
L0920:
        CALL C_BOOL                 ; 0920  CDC12A
        JP Z,L0937                  ; 0923  CA3709
        LD HL,2                     ; 0926  210200
        ADD HL,SP                   ; 0929  39
        CALL LDW                    ; 092A  CD7A2B
        INC HL                      ; 092D  23
        INC HL                      ; 092E  23
        CALL LDB                    ; 092F  CD742B
        PUSH HL                     ; 0932  E5
        CALL POWER2                 ; 0933  CD0120
        POP BC                      ; 0936  C1
L0937:
        CALL C_BOOL                 ; 0937  CDC12A
        JP Z,L094C                  ; 093A  CA4C09
        LD HL,2                     ; 093D  210200
        ADD HL,SP                   ; 0940  39
        CALL LDW                    ; 0941  CD7A2B
        INC HL                      ; 0944  23
        INC HL                      ; 0945  23
        CALL LDB                    ; 0946  CD742B
        CALL C_BOOL                 ; 0949  CDC12A
L094C:
        CALL C_BOOL                 ; 094C  CDC12A
        JP Z,L096F                  ; 094F  CA6F09
        LD HL,2                     ; 0952  210200
        ADD HL,SP                   ; 0955  39
        CALL LDW                    ; 0956  CD7A2B
        LD DE,5                     ; 0959  110500
        ADD HL,DE                   ; 095C  19
        CALL LDB                    ; 095D  CD742B
        PUSH HL                     ; 0960  E5
        LD HL,1                     ; 0961  210100
        PUSH HL                     ; 0964  E5
        LD HL,7                     ; 0965  210700
        PUSH HL                     ; 0968  E5
        CALL INRANGE                ; 0969  CD4D20
        POP BC                      ; 096C  C1
        POP BC                      ; 096D  C1
        POP BC                      ; 096E  C1
L096F:
        CALL C_BOOL                 ; 096F  CDC12A
        JP Z,L0992                  ; 0972  CA9209
        LD HL,2                     ; 0975  210200
        ADD HL,SP                   ; 0978  39
        CALL LDW                    ; 0979  CD7A2B
        LD DE,0Bh                   ; 097C  110B00
        ADD HL,DE                   ; 097F  19
        CALL LDB                    ; 0980  CD742B
        PUSH HL                     ; 0983  E5
        LD HL,1                     ; 0984  210100
        PUSH HL                     ; 0987  E5
        LD HL,0Ch                   ; 0988  210C00
        PUSH HL                     ; 098B  E5
        CALL INRANGE                ; 098C  CD4D20
        POP BC                      ; 098F  C1
        POP BC                      ; 0990  C1
        POP BC                      ; 0991  C1
L0992:
        CALL C_BOOL                 ; 0992  CDC12A
        JP Z,L09A9                  ; 0995  CAA909
        LD HL,2                     ; 0998  210200
        ADD HL,SP                   ; 099B  39
        CALL LDW                    ; 099C  CD7A2B
        LD DE,0Ch                   ; 099F  110C00
        ADD HL,DE                   ; 09A2  19
        CALL LDB                    ; 09A3  CD742B
        CALL C_NOT                  ; 09A6  CDDD2A
L09A9:
        CALL C_BOOL                 ; 09A9  CDC12A
        RET                         ; 09AC  C9

;---------------------------------------------------------------------------
; Ugyanez, kiegészítve: 1-10 szektor/sáv és 1-2 oldal
;---------------------------------------------------------------------------
CHKBPB2:
        LD HL,2                     ; 09AD  210200
        ADD HL,SP                   ; 09B0  39
        CALL LDW                    ; 09B1  CD7A2B
        PUSH HL                     ; 09B4  E5
        CALL CHKBPB                 ; 09B5  CD0009
        POP BC                      ; 09B8  C1
        LD A,H                      ; 09B9  7C
        OR L                        ; 09BA  B5
        JP Z,L09DB                  ; 09BB  CADB09
        LD HL,2                     ; 09BE  210200
        ADD HL,SP                   ; 09C1  39
        CALL LDW                    ; 09C2  CD7A2B
        LD DE,0Dh                   ; 09C5  110D00
        ADD HL,DE                   ; 09C8  19
        CALL LDB                    ; 09C9  CD742B
        PUSH HL                     ; 09CC  E5
        LD HL,1                     ; 09CD  210100
        PUSH HL                     ; 09D0  E5
        LD HL,0Ah                   ; 09D1  210A00
        PUSH HL                     ; 09D4  E5
        CALL INRANGE                ; 09D5  CD4D20
        POP BC                      ; 09D8  C1
        POP BC                      ; 09D9  C1
        POP BC                      ; 09DA  C1
L09DB:
        CALL C_BOOL                 ; 09DB  CDC12A
        JP Z,L09F2                  ; 09DE  CAF209
        LD HL,2                     ; 09E1  210200
        ADD HL,SP                   ; 09E4  39
        CALL LDW                    ; 09E5  CD7A2B
        LD DE,0Eh                   ; 09E8  110E00
        ADD HL,DE                   ; 09EB  19
        CALL LDB                    ; 09EC  CD742B
        CALL C_NOT                  ; 09EF  CDDD2A
L09F2:
        CALL C_BOOL                 ; 09F2  CDC12A
        JP Z,L0A15                  ; 09F5  CA150A
        LD HL,2                     ; 09F8  210200
        ADD HL,SP                   ; 09FB  39
        CALL LDW                    ; 09FC  CD7A2B
        LD DE,0Fh                   ; 09FF  110F00
        ADD HL,DE                   ; 0A02  19
        CALL LDB                    ; 0A03  CD742B
        PUSH HL                     ; 0A06  E5
        LD HL,1                     ; 0A07  210100
        PUSH HL                     ; 0A0A  E5
        LD HL,2                     ; 0A0B  210200
        PUSH HL                     ; 0A0E  E5
        CALL INRANGE                ; 0A0F  CD4D20
        POP BC                      ; 0A12  C1
        POP BC                      ; 0A13  C1
        POP BC                      ; 0A14  C1
L0A15:
        CALL C_BOOL                 ; 0A15  CDC12A
        JP Z,L0A2C                  ; 0A18  CA2C0A
        LD HL,2                     ; 0A1B  210200
        ADD HL,SP                   ; 0A1E  39
        CALL LDW                    ; 0A1F  CD7A2B
        LD DE,0010h                 ; 0A22  111000
        ADD HL,DE                   ; 0A25  19
        CALL LDB                    ; 0A26  CD742B
        CALL C_NOT                  ; 0A29  CDDD2A
L0A2C:
        CALL C_BOOL                 ; 0A2C  CDC12A
        RET                         ; 0A2F  C9

;---------------------------------------------------------------------------
; Az összes szektor száma a paraméterekből
;---------------------------------------------------------------------------
TOTSEC:
        LD HL,2                     ; 0A30  210200
        ADD HL,SP                   ; 0A33  39
        CALL LDW                    ; 0A34  CD7A2B
        LD DE,0013h                 ; 0A37  111300
        ADD HL,DE                   ; 0A3A  19
        CALL LDB                    ; 0A3B  CD742B
        PUSH HL                     ; 0A3E  E5
        CALL UBYTE                  ; 0A3F  CDF608
        POP BC                      ; 0A42  C1
        PUSH HL                     ; 0A43  E5
        LD HL,4                     ; 0A44  210400
        ADD HL,SP                   ; 0A47  39
        CALL LDW                    ; 0A48  CD7A2B
        LD DE,0014h                 ; 0A4B  111400
        ADD HL,DE                   ; 0A4E  19
        CALL LDB                    ; 0A4F  CD742B
        PUSH HL                     ; 0A52  E5
        CALL UBYTE                  ; 0A53  CDF608
        POP BC                      ; 0A56  C1
        LD DE,0100h                 ; 0A57  110001
        CALL C_MUL                  ; 0A5A  CDA12B
        POP DE                      ; 0A5D  D1
        ADD HL,DE                   ; 0A5E  19
        PUSH HL                     ; 0A5F  E5
        LD HL,4                     ; 0A60  210400
        ADD HL,SP                   ; 0A63  39
        CALL LDW                    ; 0A64  CD7A2B
        LD DE,001Ch                 ; 0A67  111C00
        ADD HL,DE                   ; 0A6A  19
        CALL LDB                    ; 0A6B  CD742B
        PUSH HL                     ; 0A6E  E5
        CALL UBYTE                  ; 0A6F  CDF608
        POP BC                      ; 0A72  C1
        POP DE                      ; 0A73  D1
        ADD HL,DE                   ; 0A74  19
        PUSH HL                     ; 0A75  E5
        LD HL,4                     ; 0A76  210400
        ADD HL,SP                   ; 0A79  39
        CALL LDW                    ; 0A7A  CD7A2B
        LD DE,001Dh                 ; 0A7D  111D00
        ADD HL,DE                   ; 0A80  19
        CALL LDB                    ; 0A81  CD742B
        PUSH HL                     ; 0A84  E5
        CALL UBYTE                  ; 0A85  CDF608
        POP BC                      ; 0A88  C1
        LD DE,0100h                 ; 0A89  110001
        CALL C_MUL                  ; 0A8C  CDA12B
        POP DE                      ; 0A8F  D1
        ADD HL,DE                   ; 0A90  19
        RET                         ; 0A91  C9

;---------------------------------------------------------------------------
; Apricot formátumú paraméterek?
;---------------------------------------------------------------------------
CHKAPR:
        LD HL,2                     ; 0A92  210200
        ADD HL,SP                   ; 0A95  39
        CALL LDW                    ; 0A96  CD7A2B
        PUSH HL                     ; 0A99  E5
        CALL CHKBPB                 ; 0A9A  CD0009
        POP BC                      ; 0A9D  C1
        LD A,H                      ; 0A9E  7C
        OR L                        ; 0A9F  B5
        JP Z,L0AC0                  ; 0AA0  CAC00A
        LD HL,2                     ; 0AA3  210200
        ADD HL,SP                   ; 0AA6  39
        CALL LDW                    ; 0AA7  CD7A2B
        LD DE,0Dh                   ; 0AAA  110D00
        ADD HL,DE                   ; 0AAD  19
        CALL LDB                    ; 0AAE  CD742B
        PUSH HL                     ; 0AB1  E5
        LD HL,0                     ; 0AB2  210000
        PUSH HL                     ; 0AB5  E5
        LD HL,2                     ; 0AB6  210200
        PUSH HL                     ; 0AB9  E5
        CALL INRANGE                ; 0ABA  CD4D20
        POP BC                      ; 0ABD  C1
        POP BC                      ; 0ABE  C1
        POP BC                      ; 0ABF  C1
L0AC0:
        CALL C_BOOL                 ; 0AC0  CDC12A
        RET                         ; 0AC3  C9

;---------------------------------------------------------------------------
; A FAT első bájtjai alapján VT-DOS / MS-DOS lemez-e (F8h-FFh, FFh, FFh)
;---------------------------------------------------------------------------
CHKFAT:
        LD HL,2                     ; 0AC4  210200
        ADD HL,SP                   ; 0AC7  39
        CALL LDW                    ; 0AC8  CD7A2B
        CALL LDB                    ; 0ACB  CD742B
        PUSH HL                     ; 0ACE  E5
        CALL UBYTE                  ; 0ACF  CDF608
        POP BC                      ; 0AD2  C1
        PUSH HL                     ; 0AD3  E5
        LD HL,00F8h                 ; 0AD4  21F800
        PUSH HL                     ; 0AD7  E5
        LD HL,00FFh                 ; 0AD8  21FF00
        PUSH HL                     ; 0ADB  E5
        CALL INRANGE                ; 0ADC  CD4D20
        POP BC                      ; 0ADF  C1
        POP BC                      ; 0AE0  C1
        POP BC                      ; 0AE1  C1
        LD A,H                      ; 0AE2  7C
        OR L                        ; 0AE3  B5
        JP Z,L0AFE                  ; 0AE4  CAFE0A
        LD HL,2                     ; 0AE7  210200
        ADD HL,SP                   ; 0AEA  39
        CALL LDW                    ; 0AEB  CD7A2B
        INC HL                      ; 0AEE  23
        CALL LDB                    ; 0AEF  CD742B
        PUSH HL                     ; 0AF2  E5
        CALL UBYTE                  ; 0AF3  CDF608
        POP BC                      ; 0AF6  C1
        LD DE,0FF01h                ; 0AF7  1101FF
        ADD HL,DE                   ; 0AFA  19
        CALL C_NOT                  ; 0AFB  CDDD2A
L0AFE:
        CALL C_BOOL                 ; 0AFE  CDC12A
        JP Z,L0B1C                  ; 0B01  CA1C0B
        LD HL,2                     ; 0B04  210200
        ADD HL,SP                   ; 0B07  39
        CALL LDW                    ; 0B08  CD7A2B
        INC HL                      ; 0B0B  23
        INC HL                      ; 0B0C  23
        CALL LDB                    ; 0B0D  CD742B
        PUSH HL                     ; 0B10  E5
        CALL UBYTE                  ; 0B11  CDF608
        POP BC                      ; 0B14  C1
        LD DE,0FF01h                ; 0B15  1101FF
        ADD HL,DE                   ; 0B18  19
        CALL C_NOT                  ; 0B19  CDDD2A
L0B1C:
        CALL C_BOOL                 ; 0B1C  CDC12A
        RET                         ; 0B1F  C9

;---------------------------------------------------------------------------
; LEMEZMÉRET A FATID BÁJTBÓL: sávok, szektorok, oldalak a táblázatokból
;---------------------------------------------------------------------------
FROMFAT:
        LD HL,(V03E9)               ; 0B20  2AE903
        PUSH HL                     ; 0B23  E5
        LD HL,4                     ; 0B24  210400
        ADD HL,SP                   ; 0B27  39
        CALL LDW                    ; 0B28  CD7A2B
        CALL LDB                    ; 0B2B  CD742B
        PUSH HL                     ; 0B2E  E5
        CALL UBYTE                  ; 0B2F  CDF608
        POP BC                      ; 0B32  C1
        LD DE,0FF08h                ; 0B33  1108FF
        ADD HL,DE                   ; 0B36  19
        LD (V03E9),HL               ; 0B37  22E903
        LD HL,(V03E9)               ; 0B3A  2AE903
        ADD HL,HL                   ; 0B3D  29
        LD DE,T_TRACKS              ; 0B3E  117304
        ADD HL,DE                   ; 0B41  19
        CALL LDW                    ; 0B42  CD7A2B
        LD (TRACKS),HL              ; 0B45  225003
        LD HL,(V03E9)               ; 0B48  2AE903
        ADD HL,HL                   ; 0B4B  29
        LD DE,T_SECTORS             ; 0B4C  118304
        ADD HL,DE                   ; 0B4F  19
        CALL LDW                    ; 0B50  CD7A2B
        LD (SECTORS),HL             ; 0B53  225203
        LD HL,(V03E9)               ; 0B56  2AE903
        ADD HL,HL                   ; 0B59  29
        LD DE,T_SIDES               ; 0B5A  119304
        ADD HL,DE                   ; 0B5D  19
        CALL LDW                    ; 0B5E  CD7A2B
        LD (SIDES),HL               ; 0B61  225403
        POP HL                      ; 0B64  E1
        LD (V03E9),HL               ; 0B65  22E903
        RET                         ; 0B68  C9

;---------------------------------------------------------------------------
; DUPLA LÉPTETÉS FELISMERÉSE
; A 8. sávra lépve elolvas egy szektorfejet: ha azon 8 áll, rendben; ha 4, 40 sávos lemez van 80 sávos meghajtóban.
;---------------------------------------------------------------------------
CHKDBL:
        LD HL,(V03EF)               ; 0B69  2AEF03
        PUSH HL                     ; 0B6C  E5
        LD HL,(V03ED)               ; 0B6D  2AED03
        PUSH HL                     ; 0B70  E5
        LD HL,(V03EB)               ; 0B71  2AEB03
        PUSH HL                     ; 0B74  E5
        LD HL,2                     ; 0B75  210200
        LD (V03EB),HL               ; 0B78  22EB03
DB_1:
        LD HL,0                     ; 0B7B  210000
        PUSH HL                     ; 0B7E  E5
        LD HL,0Ah                   ; 0B7F  210A00
        ADD HL,SP                   ; 0B82  39
        CALL LDW                    ; 0B83  CD7A2B
        PUSH HL                     ; 0B86  E5
        LD HL,0                     ; 0B87  210000
        PUSH HL                     ; 0B8A  E5
        LD HL,0                     ; 0B8B  210000
        PUSH HL                     ; 0B8E  E5
        LD HL,0                     ; 0B8F  210000
        PUSH HL                     ; 0B92  E5
        LD HL,0                     ; 0B93  210000
        PUSH HL                     ; 0B96  E5
        LD HL,0                     ; 0B97  210000
        PUSH HL                     ; 0B9A  E5
        LD HL,0                     ; 0B9B  210000
        PUSH HL                     ; 0B9E  E5
        CALL DISKC                  ; 0B9F  CDFD22      DISKIO 0: reset
        EX DE,HL                    ; 0BA2  EB
        LD HL,0010h                 ; 0BA3  211000
        ADD HL,SP                   ; 0BA6  39
        LD SP,HL                    ; 0BA7  F9
        EX DE,HL                    ; 0BA8  EB
        LD HL,6                     ; 0BA9  210600
        PUSH HL                     ; 0BAC  E5
        LD HL,0Ah                   ; 0BAD  210A00
        ADD HL,SP                   ; 0BB0  39
        CALL LDW                    ; 0BB1  CD7A2B
        PUSH HL                     ; 0BB4  E5
        LD HL,0                     ; 0BB5  210000
        PUSH HL                     ; 0BB8  E5
        LD HL,8                     ; 0BB9  210800
        PUSH HL                     ; 0BBC  E5
        LD HL,0                     ; 0BBD  210000
        PUSH HL                     ; 0BC0  E5
        LD HL,0                     ; 0BC1  210000
        PUSH HL                     ; 0BC4  E5
        LD HL,1                     ; 0BC5  210100
        PUSH HL                     ; 0BC8  E5
        LD HL,SECBUF                ; 0BC9  215001
        PUSH HL                     ; 0BCC  E5
        CALL DISKC                  ; 0BCD  CDFD22      DISKIO 6: szektorfej olvasása
        EX DE,HL                    ; 0BD0  EB
        LD HL,0010h                 ; 0BD1  211000
        ADD HL,SP                   ; 0BD4  39
        LD SP,HL                    ; 0BD5  F9
        EX DE,HL                    ; 0BD6  EB
        LD (V03ED),HL               ; 0BD7  22ED03
        LD A,(SECBUF)               ; 0BDA  3A5001
        CALL C_SXT                  ; 0BDD  CD752B
        PUSH HL                     ; 0BE0  E5
        CALL UBYTE                  ; 0BE1  CDF608
        POP BC                      ; 0BE4  C1
        LD (V03EF),HL               ; 0BE5  22EF03
        LD HL,(V03ED)               ; 0BE8  2AED03
        CALL C_BOOL                 ; 0BEB  CDC12A
        JP Z,DB_2                   ; 0BEE  CAFC0B
        LD HL,(V03ED)               ; 0BF1  2AED03
        PUSH HL                     ; 0BF4  E5
        CALL RETRYABLE              ; 0BF5  CD3B1C
        POP BC                      ; 0BF8  C1
        CALL C_NOT                  ; 0BF9  CDDD2A
DB_2:
        CALL C_BOOL                 ; 0BFC  CDC12A
        JP Z,DB_3                   ; 0BFF  CA0D0C
        LD HL,7                     ; 0C02  210700
        PUSH HL                     ; 0C05  E5
        CALL EXIT                   ; 0C06  CD9220
        POP BC                      ; 0C09  C1
        JP DB_6                     ; 0C0A  C3450C
DB_3:
        LD HL,(V03ED)               ; 0C0D  2AED03
        LD A,H                      ; 0C10  7C
        OR L                        ; 0C11  B5
        JP NZ,DB_6                  ; 0C12  C2450C
        LD HL,(V03EF)               ; 0C15  2AEF03
        LD DE,0FFF8h                ; 0C18  11F8FF
        ADD HL,DE                   ; 0C1B  19
        LD A,H                      ; 0C1C  7C
        OR L                        ; 0C1D  B5
        JP NZ,DB_4                  ; 0C1E  C22A0C
        LD HL,0                     ; 0C21  210000
        LD (SRCDBL),HL              ; 0C24  225603
        JP DB_6                     ; 0C27  C3450C
DB_4:
        LD HL,(V03EF)               ; 0C2A  2AEF03
        LD DE,0FFFCh                ; 0C2D  11FCFF
        ADD HL,DE                   ; 0C30  19
        LD A,H                      ; 0C31  7C
        OR L                        ; 0C32  B5
        JP NZ,DB_5                  ; 0C33  C23F0C
        LD HL,0FFFFh                ; 0C36  21FFFF
        LD (SRCDBL),HL              ; 0C39  225603
        JP DB_6                     ; 0C3C  C3450C
DB_5:
        LD HL,0200h                 ; 0C3F  210002      más sávszám: úgy kezeli, mint a hibát
        LD (V03ED),HL               ; 0C42  22ED03
DB_6:
        LD HL,(V03EB)               ; 0C45  2AEB03
        DEC HL                      ; 0C48  2B
        LD (V03EB),HL               ; 0C49  22EB03
        INC HL                      ; 0C4C  23
        LD HL,(V03EB)               ; 0C4D  2AEB03
        LD DE,0                     ; 0C50  110000
        CALL L2B06                  ; 0C53  CD062B
        JP Z,L0C5F                  ; 0C56  CA5F0C
        LD HL,(V03ED)               ; 0C59  2AED03
        CALL C_BOOL                 ; 0C5C  CDC12A
L0C5F:
        CALL C_BOOL                 ; 0C5F  CDC12A
        JP NZ,DB_1                  ; 0C62  C27B0B
        LD HL,(V03ED)               ; 0C65  2AED03
        LD DE,0FE00h                ; 0C68  1100FE
        ADD HL,DE                   ; 0C6B  19
        LD A,H                      ; 0C6C  7C
        OR L                        ; 0C6D  B5
        JP NZ,L0C7C                 ; 0C6E  C27C0C
        LD HL,8                     ; 0C71  210800
        PUSH HL                     ; 0C74  E5
        CALL EXIT                   ; 0C75  CD9220
        POP BC                      ; 0C78  C1
        JP L0C8C                    ; 0C79  C38C0C
L0C7C:
        LD HL,(V03ED)               ; 0C7C  2AED03
        LD A,H                      ; 0C7F  7C
        OR L                        ; 0C80  B5
        JP Z,L0C8C                  ; 0C81  CA8C0C
        LD HL,7                     ; 0C84  210700
        PUSH HL                     ; 0C87  E5
        CALL EXIT                   ; 0C88  CD9220
        POP BC                      ; 0C8B  C1
L0C8C:
        POP HL                      ; 0C8C  E1
        LD (V03EB),HL               ; 0C8D  22EB03
        POP HL                      ; 0C90  E1
        LD (V03ED),HL               ; 0C91  22ED03
        POP HL                      ; 0C94  E1
        LD (V03EF),HL               ; 0C95  22EF03
        RET                         ; 0C98  C9

;---------------------------------------------------------------------------
; A forrásmeghajtó tudja-e olvasni a hátoldalt?
;---------------------------------------------------------------------------
CHKSIDE2:
        LD HL,6                     ; 0C99  210600
        PUSH HL                     ; 0C9C  E5
        LD HL,4                     ; 0C9D  210400
        ADD HL,SP                   ; 0CA0  39
        CALL LDW                    ; 0CA1  CD7A2B
        PUSH HL                     ; 0CA4  E5
        LD HL,1                     ; 0CA5  210100
        PUSH HL                     ; 0CA8  E5
        LD HL,0                     ; 0CA9  210000
        PUSH HL                     ; 0CAC  E5
        LD HL,0                     ; 0CAD  210000
        PUSH HL                     ; 0CB0  E5
        LD HL,0                     ; 0CB1  210000
        PUSH HL                     ; 0CB4  E5
        LD HL,1                     ; 0CB5  210100
        PUSH HL                     ; 0CB8  E5
        LD HL,SECBUF                ; 0CB9  215001
        PUSH HL                     ; 0CBC  E5
        CALL DISKRETRY              ; 0CBD  CD751B      DISKIO 6: szektorfej olvasása
        EX DE,HL                    ; 0CC0  EB
        LD HL,0010h                 ; 0CC1  211000
        ADD HL,SP                   ; 0CC4  39
        LD SP,HL                    ; 0CC5  F9
        EX DE,HL                    ; 0CC6  EB
        LD A,H                      ; 0CC7  7C
        OR L                        ; 0CC8  B5
        JP Z,L0CD7                  ; 0CC9  CAD70C
        LD HL,7                     ; 0CCC  210700
        PUSH HL                     ; 0CCF  E5
        CALL EXIT                   ; 0CD0  CD9220
        POP BC                      ; 0CD3  C1
        JP L0CF0                    ; 0CD4  C3F00C
L0CD7:
        LD A,(V0151)                ; 0CD7  3A5101
        CALL C_SXT                  ; 0CDA  CD752B
        PUSH HL                     ; 0CDD  E5
        CALL UBYTE                  ; 0CDE  CDF608
        POP BC                      ; 0CE1  C1
        DEC HL                      ; 0CE2  2B
        LD A,H                      ; 0CE3  7C
        OR L                        ; 0CE4  B5
        JP Z,L0CF0                  ; 0CE5  CAF00C
        LD HL,8                     ; 0CE8  210800
        PUSH HL                     ; 0CEB  E5
        CALL EXIT                   ; 0CEC  CD9220
        POP BC                      ; 0CEF  C1
L0CF0:
        RET                         ; 0CF0  C9

;---------------------------------------------------------------------------
; A FORRÁSLEMEZ FELISMERÉSE. DETECT(egység)
; Előbb a bootszektor paraméterei, majd az Apricot formátum, végül a FAT első bájtja alapján.
;---------------------------------------------------------------------------
DETECT:
        LD HL,(V03F3)               ; 0CF1  2AF303
        PUSH HL                     ; 0CF4  E5
        LD HL,(V03F1)               ; 0CF5  2AF103
        PUSH HL                     ; 0CF8  E5
        LD HL,6                     ; 0CF9  210600
        ADD HL,SP                   ; 0CFC  39
        CALL LDW                    ; 0CFD  CD7A2B
        DEC HL                      ; 0D00  2B
        ADD HL,HL                   ; 0D01  29
        LD DE,UNITMASK              ; 0D02  116B04
        ADD HL,DE                   ; 0D05  19
        CALL LDW                    ; 0D06  CD7A2B
        LD (V03F1),HL               ; 0D09  22F103
        LD HL,0                     ; 0D0C  210000
        PUSH HL                     ; 0D0F  E5
        LD HL,0Fh                   ; 0D10  210F00
        PUSH HL                     ; 0D13  E5
        LD HL,0                     ; 0D14  210000
        PUSH HL                     ; 0D17  E5
        LD HL,0                     ; 0D18  210000
        PUSH HL                     ; 0D1B  E5
        LD HL,0                     ; 0D1C  210000
        PUSH HL                     ; 0D1F  E5
        LD HL,0                     ; 0D20  210000
        PUSH HL                     ; 0D23  E5
        LD HL,0                     ; 0D24  210000
        PUSH HL                     ; 0D27  E5
        LD HL,0                     ; 0D28  210000
        PUSH HL                     ; 0D2B  E5
        CALL DISKC                  ; 0D2C  CDFD22      DISKIO 0: reset
        EX DE,HL                    ; 0D2F  EB
        LD HL,0010h                 ; 0D30  211000
        ADD HL,SP                   ; 0D33  39
        LD SP,HL                    ; 0D34  F9
        EX DE,HL                    ; 0D35  EB
        LD HL,1                     ; 0D36  210100
        PUSH HL                     ; 0D39  E5
        LD HL,(V03F1)               ; 0D3A  2AF103
        PUSH HL                     ; 0D3D  E5
        LD HL,0                     ; 0D3E  210000      0. sáv, 1. szektor
        PUSH HL                     ; 0D41  E5
        LD HL,0                     ; 0D42  210000
        PUSH HL                     ; 0D45  E5
        LD HL,1                     ; 0D46  210100
        PUSH HL                     ; 0D49  E5
        LD HL,0                     ; 0D4A  210000
        PUSH HL                     ; 0D4D  E5
        LD HL,1                     ; 0D4E  210100
        PUSH HL                     ; 0D51  E5
        LD HL,SECBUF                ; 0D52  215001
        PUSH HL                     ; 0D55  E5
        CALL DISKRETRY              ; 0D56  CD751B      DISKIO 1: szektorolvasás
        EX DE,HL                    ; 0D59  EB
        LD HL,0010h                 ; 0D5A  211000
        ADD HL,SP                   ; 0D5D  39
        LD SP,HL                    ; 0D5E  F9
        EX DE,HL                    ; 0D5F  EB
        LD (V03F3),HL               ; 0D60  22F303
        LD A,H                      ; 0D63  7C
        OR L                        ; 0D64  B5
        JP Z,DT_2                   ; 0D65  CA840D
        LD HL,(V03F3)               ; 0D68  2AF303
        DEC HL                      ; 0D6B  2B
        LD A,H                      ; 0D6C  7C
        OR L                        ; 0D6D  B5
        JP NZ,DT_1                  ; 0D6E  C27C0D
        LD HL,0013h                 ; 0D71  211300
        PUSH HL                     ; 0D74  E5
        CALL EXIT                   ; 0D75  CD9220
        POP BC                      ; 0D78  C1
        JP DT_2                     ; 0D79  C3840D
DT_1:
        LD HL,5                     ; 0D7C  210500
        PUSH HL                     ; 0D7F  E5
        CALL EXIT                   ; 0D80  CD9220
        POP BC                      ; 0D83  C1
DT_2:
        LD HL,0                     ; 0D84  210000
        LD (APRICOT),HL             ; 0D87  224201
        LD HL,015Bh                 ; 0D8A  215B01
        PUSH HL                     ; 0D8D  E5
        CALL CHKBPB2                ; 0D8E  CDAD09
        POP BC                      ; 0D91  C1
        LD A,H                      ; 0D92  7C
        OR L                        ; 0D93  B5
        JP Z,DT_APR                 ; 0D94  CAC70D
        LD A,(V0168)                ; 0D97  3A6801
        CALL C_SXT                  ; 0D9A  CD752B
        LD (SECTORS),HL             ; 0D9D  225203
        LD A,(V016A)                ; 0DA0  3A6A01
        CALL C_SXT                  ; 0DA3  CD752B
        LD (SIDES),HL               ; 0DA6  225403
        LD HL,SECBUF                ; 0DA9  215001
        PUSH HL                     ; 0DAC  E5
        CALL TOTSEC                 ; 0DAD  CD300A
        POP BC                      ; 0DB0  C1
        DEC HL                      ; 0DB1  2B
        EX DE,HL                    ; 0DB2  EB
        LD HL,(SECTORS)             ; 0DB3  2A5203
        CALL C_DIV                  ; 0DB6  CDC22B      sávok = összes szektor / szektor / oldal
        EX DE,HL                    ; 0DB9  EB
        LD HL,(SIDES)               ; 0DBA  2A5403
        CALL C_DIV                  ; 0DBD  CDC22B
        INC HL                      ; 0DC0  23
        LD (TRACKS),HL              ; 0DC1  225003
        JP DT_SHOW                  ; 0DC4  C3950E
DT_APR:
        LD A,(V0158)                ; 0DC7  3A5801      Apricot
        CALL C_SXT                  ; 0DCA  CD752B
        DEC HL                      ; 0DCD  2B
        CALL C_NOT                  ; 0DCE  CDDD2A
        JP Z,DT_3                   ; 0DD1  CADC0D
        LD HL,01A0h                 ; 0DD4  21A001
        PUSH HL                     ; 0DD7  E5
        CALL CHKAPR                 ; 0DD8  CD920A
        POP BC                      ; 0DDB  C1
DT_3:
        CALL C_BOOL                 ; 0DDC  CDC12A
        JP Z,DT_FAT                 ; 0DDF  CA3B0E
        LD HL,0FFFFh                ; 0DE2  21FFFF
        LD (APRICOT),HL             ; 0DE5  224201
        LD HL,9                     ; 0DE8  210900
        LD (SECTORS),HL             ; 0DEB  225203
        LD A,(V01AD)                ; 0DEE  3AAD01
        CALL C_SXT                  ; 0DF1  CD752B
        JP DT_ASW                   ; 0DF4  C3270E
DT_A0:
        LD HL,1                     ; 0DF7  210100      70 sáv, egy oldal
        LD (SIDES),HL               ; 0DFA  225403
        LD HL,0046h                 ; 0DFD  214600
        LD (TRACKS),HL              ; 0E00  225003
        JP DT_AEND                  ; 0E03  C3380E
DT_A1:
        LD HL,1                     ; 0E06  210100      80 sáv, egy oldal
        LD (SIDES),HL               ; 0E09  225403
        LD HL,0050h                 ; 0E0C  215000
        LD (TRACKS),HL              ; 0E0F  225003
        JP DT_AEND                  ; 0E12  C3380E
DT_A2:
        LD HL,2                     ; 0E15  210200      80 sáv, két oldal
        LD (SIDES),HL               ; 0E18  225403
        LD HL,0050h                 ; 0E1B  215000
        LD (TRACKS),HL              ; 0E1E  225003
        JP DT_AEND                  ; 0E21  C3380E
        DB 0C3h,"8",0Eh             ; 0E24
DT_ASW:
        CALL C_SWITCH               ; 0E27  CD872B
        DW DT_A0                    ; 0E2A
        DW 0000h                    ; 0E2C
        DW DT_A1                    ; 0E2E
        DW 0001h                    ; 0E30
        DW DT_A2                    ; 0E32
        DW 0002h                    ; 0E34
        DW 0000h                    ; 0E36
DT_AEND:
        JP DT_SHOW                  ; 0E38  C3950E
DT_FAT:
        LD HL,1                     ; 0E3B  210100      0. sáv, 2. szektor: a FAT
        PUSH HL                     ; 0E3E  E5
        LD HL,(V03F1)               ; 0E3F  2AF103
        PUSH HL                     ; 0E42  E5
        LD HL,0                     ; 0E43  210000
        PUSH HL                     ; 0E46  E5
        LD HL,0                     ; 0E47  210000
        PUSH HL                     ; 0E4A  E5
        LD HL,2                     ; 0E4B  210200
        PUSH HL                     ; 0E4E  E5
        LD HL,0                     ; 0E4F  210000
        PUSH HL                     ; 0E52  E5
        LD HL,1                     ; 0E53  210100
        PUSH HL                     ; 0E56  E5
        LD HL,SECBUF                ; 0E57  215001
        PUSH HL                     ; 0E5A  E5
        CALL DISKRETRY              ; 0E5B  CD751B      DISKIO 1: szektorolvasás
        EX DE,HL                    ; 0E5E  EB
        LD HL,0010h                 ; 0E5F  211000
        ADD HL,SP                   ; 0E62  39
        LD SP,HL                    ; 0E63  F9
        EX DE,HL                    ; 0E64  EB
        LD A,H                      ; 0E65  7C
        OR L                        ; 0E66  B5
        JP Z,DT_4                   ; 0E67  CA750E
        LD HL,5                     ; 0E6A  210500
        PUSH HL                     ; 0E6D  E5
        CALL EXIT                   ; 0E6E  CD9220
        POP BC                      ; 0E71  C1
        JP DT_SHOW                  ; 0E72  C3950E
DT_4:
        LD HL,SECBUF                ; 0E75  215001
        PUSH HL                     ; 0E78  E5
        CALL CHKFAT                 ; 0E79  CDC40A
        POP BC                      ; 0E7C  C1
        LD A,H                      ; 0E7D  7C
        OR L                        ; 0E7E  B5
        JP Z,DT_BAD                 ; 0E7F  CA8D0E
        LD HL,SECBUF                ; 0E82  215001
        PUSH HL                     ; 0E85  E5
        CALL FROMFAT                ; 0E86  CD200B
        POP BC                      ; 0E89  C1
        JP DT_SHOW                  ; 0E8A  C3950E
DT_BAD:
        LD HL,6                     ; 0E8D  210600
        PUSH HL                     ; 0E90  E5
        CALL EXIT                   ; 0E91  CD9220
        POP BC                      ; 0E94  C1
DT_SHOW:
        LD HL,(V03F1)               ; 0E95  2AF103
        PUSH HL                     ; 0E98  E5
        CALL CHKDBL                 ; 0E99  CD690B
        POP BC                      ; 0E9C  C1
        LD HL,(SIDES)               ; 0E9D  2A5403
        DEC HL                      ; 0EA0  2B
        DEC HL                      ; 0EA1  2B
        LD A,H                      ; 0EA2  7C
        OR L                        ; 0EA3  B5
        JP NZ,L0EAF                 ; 0EA4  C2AF0E
        LD HL,(V03F1)               ; 0EA7  2AF103      kétoldalasnál a hátoldal ellenőrzése
        PUSH HL                     ; 0EAA  E5
        CALL CHKSIDE2               ; 0EAB  CD990C
        POP BC                      ; 0EAE  C1
L0EAF:
        LD HL,(SECTORS)             ; 0EAF  2A5203
        LD DE,7FF6h                 ; 0EB2  11F67F      10 vagy több szektor: nem kezeli
        CALL C_CMPK                 ; 0EB5  CD222B
        JP NC,DT_5                  ; 0EB8  D2C30E
        LD HL,6                     ; 0EBB  210600
        PUSH HL                     ; 0EBE  E5
        CALL EXIT                   ; 0EBF  CD9220
        POP BC                      ; 0EC2  C1
DT_5:
        LD HL,(SIDES)               ; 0EC3  2A5403
        PUSH HL                     ; 0EC6  E5
        CALL PRTNUM                 ; 0EC7  CDDA23
        POP BC                      ; 0ECA  C1
        LD HL,(SIDES)               ; 0ECB  2A5403
        DEC HL                      ; 0ECE  2B
        LD A,H                      ; 0ECF  7C
        OR L                        ; 0ED0  B5
        JP NZ,DT_6                  ; 0ED1  C2DF0E
        LD HL,(V2A55)               ; 0ED4  2A552A      0Bh: "side,"
        PUSH HL                     ; 0ED7  E5
        CALL PRTMSG                 ; 0ED8  CD5723
        POP BC                      ; 0EDB  C1
        JP DT_7                     ; 0EDC  C3E70E
DT_6:
        LD HL,(V2A57)               ; 0EDF  2A572A      0Ch: "sides,"
        PUSH HL                     ; 0EE2  E5
        CALL PRTMSG                 ; 0EE3  CD5723
        POP BC                      ; 0EE6  C1
DT_7:
        LD HL,(TRACKS)              ; 0EE7  2A5003
        PUSH HL                     ; 0EEA  E5
        CALL PRTNUM                 ; 0EEB  CDDA23
        POP BC                      ; 0EEE  C1
        LD HL,(V2A59)               ; 0EEF  2A592A      0Dh: "tracks,"
        PUSH HL                     ; 0EF2  E5
        CALL PRTMSG                 ; 0EF3  CD5723
        POP BC                      ; 0EF6  C1
        LD HL,(SECTORS)             ; 0EF7  2A5203
        PUSH HL                     ; 0EFA  E5
        CALL PRTNUM                 ; 0EFB  CDDA23
        POP BC                      ; 0EFE  C1
        LD HL,(V2A5B)               ; 0EFF  2A5B2A      0Eh: "sectors per track"
        PUSH HL                     ; 0F02  E5
        CALL PRTMSG                 ; 0F03  CD5723
        POP BC                      ; 0F06  C1
        LD HL,(APRICOT)             ; 0F07  2A4201
        LD A,H                      ; 0F0A  7C
        OR L                        ; 0F0B  B5
        JP Z,DT_8                   ; 0F0C  CA170F
        LD HL,(V2A5D)               ; 0F0F  2A5D2A      0Fh: "(Apricot format)"
        PUSH HL                     ; 0F12  E5
        CALL PRTMSG                 ; 0F13  CD5723
        POP BC                      ; 0F16  C1
DT_8:
        CALL NEWLINE                ; 0F17  CDA423
        POP HL                      ; 0F1A  E1
        LD (V03F1),HL               ; 0F1B  22F103
        POP HL                      ; 0F1E  E1
        LD (V03F3),HL               ; 0F1F  22F303
        RET                         ; 0F22  C9

;---------------------------------------------------------------------------
; A CÉLMEGHAJTÓ SÁVJAI (DISKIO 8). 50 sávnál kevesebb a forráson: 80 sávos meghajtóban dupla léptetés
;---------------------------------------------------------------------------
CHKDST:
        LD HL,8                     ; 0F23  210800
        PUSH HL                     ; 0F26  E5
        LD HL,4                     ; 0F27  210400
        ADD HL,SP                   ; 0F2A  39
        CALL LDW                    ; 0F2B  CD7A2B
        PUSH HL                     ; 0F2E  E5
        LD HL,0                     ; 0F2F  210000
        PUSH HL                     ; 0F32  E5
        LD HL,0                     ; 0F33  210000
        PUSH HL                     ; 0F36  E5
        LD HL,0                     ; 0F37  210000
        PUSH HL                     ; 0F3A  E5
        LD HL,0                     ; 0F3B  210000
        PUSH HL                     ; 0F3E  E5
        LD HL,0                     ; 0F3F  210000
        PUSH HL                     ; 0F42  E5
        LD HL,0                     ; 0F43  210000
        PUSH HL                     ; 0F46  E5
        CALL DISKC                  ; 0F47  CDFD22      DISKIO 8: meghajtó vizsgálata
        EX DE,HL                    ; 0F4A  EB
        LD HL,0010h                 ; 0F4B  211000
        ADD HL,SP                   ; 0F4E  39
        LD SP,HL                    ; 0F4F  F9
        EX DE,HL                    ; 0F50  EB
        LD HL,(IO_HL)               ; 0F51  2A4C01
        LD A,H                      ; 0F54  7C
        OR L                        ; 0F55  B5
        JP Z,CD_40                  ; 0F56  CA770F
        LD HL,(TRACKS)              ; 0F59  2A5003
        LD DE,7FCEh                 ; 0F5C  11CE7F
        CALL C_CMPK                 ; 0F5F  CD222B
        JP C,CD_1                   ; 0F62  DA6E0F
        LD HL,0FFFFh                ; 0F65  21FFFF
        LD (DSTDBL),HL              ; 0F68  225803
        JP CD_2                     ; 0F6B  C3740F
CD_1:
        LD HL,0                     ; 0F6E  210000
        LD (DSTDBL),HL              ; 0F71  225803
CD_2:
        JP CD_RET                   ; 0F74  C3940F
CD_40:
        LD HL,(TRACKS)              ; 0F77  2A5003      40 sávos meghajtó
        LD DE,7FCEh                 ; 0F7A  11CE7F
        CALL C_CMPK                 ; 0F7D  CD222B
        JP C,CD_BAD                 ; 0F80  DA8C0F
        LD HL,0                     ; 0F83  210000
        LD (DSTDBL),HL              ; 0F86  225803
        JP CD_RET                   ; 0F89  C3940F
CD_BAD:
        LD HL,9                     ; 0F8C  210900      túl kevés sáv
        PUSH HL                     ; 0F8F  E5
        CALL EXIT                   ; 0F90  CD9220
        POP BC                      ; 0F93  C1
CD_RET:
        RET                         ; 0F94  C9

;---------------------------------------------------------------------------
; IGEN/NEM KÉRDÉS. ASKYN(üzenet)
;---------------------------------------------------------------------------
ASKYN:
        DEC SP                      ; 0F95  3B
AY_1:
        LD HL,3                     ; 0F96  210300
        ADD HL,SP                   ; 0F99  39
        CALL LDW                    ; 0F9A  CD7A2B
        PUSH HL                     ; 0F9D  E5
        CALL PRTMSG                 ; 0F9E  CD5723
        POP BC                      ; 0FA1  C1
        LD HL,0                     ; 0FA2  210000
        ADD HL,SP                   ; 0FA5  39
        PUSH HL                     ; 0FA6  E5
        CALL GETCH                  ; 0FA7  CD7223
        POP DE                      ; 0FAA  D1
        LD A,L                      ; 0FAB  7D
        LD (DE),A                   ; 0FAC  12
        PUSH HL                     ; 0FAD  E5
        CALL ISYN                   ; 0FAE  CD551F
        POP BC                      ; 0FB1  C1
        CALL C_NOT                  ; 0FB2  CDDD2A
        JP NZ,AY_1                  ; 0FB5  C2960F
        LD HL,0                     ; 0FB8  210000
        ADD HL,SP                   ; 0FBB  39
        CALL LDB                    ; 0FBC  CD742B
        PUSH HL                     ; 0FBF  E5
        CALL ISYES                  ; 0FC0  CD841F
        POP BC                      ; 0FC3  C1
        INC SP                      ; 0FC4  33
        RET                         ; 0FC5  C9

;---------------------------------------------------------------------------
; A célmeghajtó kétoldalas-e?
;---------------------------------------------------------------------------
CHKDSIDE:
        LD HL,6                     ; 0FC6  210600
        PUSH HL                     ; 0FC9  E5
        LD HL,4                     ; 0FCA  210400
        ADD HL,SP                   ; 0FCD  39
        CALL LDW                    ; 0FCE  CD7A2B
        PUSH HL                     ; 0FD1  E5
        LD HL,1                     ; 0FD2  210100
        PUSH HL                     ; 0FD5  E5
        LD HL,0                     ; 0FD6  210000
        PUSH HL                     ; 0FD9  E5
        LD HL,0                     ; 0FDA  210000
        PUSH HL                     ; 0FDD  E5
        LD HL,0                     ; 0FDE  210000
        PUSH HL                     ; 0FE1  E5
        LD HL,1                     ; 0FE2  210100
        PUSH HL                     ; 0FE5  E5
        LD HL,SECBUF                ; 0FE6  215001
        PUSH HL                     ; 0FE9  E5
        CALL DISKRETRY              ; 0FEA  CD751B      DISKIO 6: szektorfej olvasása
        EX DE,HL                    ; 0FED  EB
        LD HL,0010h                 ; 0FEE  211000
        ADD HL,SP                   ; 0FF1  39
        LD SP,HL                    ; 0FF2  F9
        EX DE,HL                    ; 0FF3  EB
        LD A,H                      ; 0FF4  7C
        OR L                        ; 0FF5  B5
        JP Z,CK_1                   ; 0FF6  CA0410
        LD HL,0Eh                   ; 0FF9  210E00
        PUSH HL                     ; 0FFC  E5
        CALL EXIT                   ; 0FFD  CD9220
        POP BC                      ; 1000  C1
        JP CK_RET                   ; 1001  C31D10
CK_1:
        LD A,(V0151)                ; 1004  3A5101
        CALL C_SXT                  ; 1007  CD752B
        PUSH HL                     ; 100A  E5
        CALL UBYTE                  ; 100B  CDF608
        POP BC                      ; 100E  C1
        DEC HL                      ; 100F  2B
        LD A,H                      ; 1010  7C
        OR L                        ; 1011  B5
        JP Z,CK_RET                 ; 1012  CA1D10
        LD HL,0Fh                   ; 1015  210F00
        PUSH HL                     ; 1018  E5
        CALL EXIT                   ; 1019  CD9220
        POP BC                      ; 101C  C1
CK_RET:
        RET                         ; 101D  C9

;---------------------------------------------------------------------------
; A CÉLLEMEZ ELŐKÉSZÍTÉSE
; Ha a lemez már formázott, rákérdez a felülírásra, utána újraformázza az első sávot (kétoldalasnál a hátoldalt is).
;---------------------------------------------------------------------------
PREPDST:
        LD HL,(V03F7)               ; 101E  2AF703
        PUSH HL                     ; 1021  E5
        LD HL,(V03F5)               ; 1022  2AF503
        PUSH HL                     ; 1025  E5
        LD HL,6                     ; 1026  210600
        ADD HL,SP                   ; 1029  39
        CALL LDW                    ; 102A  CD7A2B
        DEC HL                      ; 102D  2B
        ADD HL,HL                   ; 102E  29
        LD DE,UNITMASK              ; 102F  116B04
        ADD HL,DE                   ; 1032  19
        CALL LDW                    ; 1033  CD7A2B
        LD (V03F5),HL               ; 1036  22F503
        LD HL,(ONEDRIVE)            ; 1039  2A4601
        LD A,H                      ; 103C  7C
        OR L                        ; 103D  B5
        JP Z,PR_1                   ; 103E  CA4D10
        LD HL,(SRCDBL)              ; 1041  2A5603
        LD (DSTDBL),HL              ; 1044  225803
        CALL ASKDST                 ; 1047  CD181B
        JP PR_2                     ; 104A  C35510
PR_1:
        LD HL,(V03F5)               ; 104D  2AF503
        PUSH HL                     ; 1050  E5
        CALL CHKDST                 ; 1051  CD230F
        POP BC                      ; 1054  C1
PR_2:
        LD HL,1                     ; 1055  210100
        PUSH HL                     ; 1058  E5
        LD HL,(V03F5)               ; 1059  2AF503
        PUSH HL                     ; 105C  E5
        LD HL,0                     ; 105D  210000
        PUSH HL                     ; 1060  E5
        LD HL,0                     ; 1061  210000
        PUSH HL                     ; 1064  E5
        LD HL,1                     ; 1065  210100
        PUSH HL                     ; 1068  E5
        LD HL,0                     ; 1069  210000
        PUSH HL                     ; 106C  E5
        LD HL,1                     ; 106D  210100
        PUSH HL                     ; 1070  E5
        LD HL,SECBUF                ; 1071  215001
        PUSH HL                     ; 1074  E5
        CALL DISKRETRY              ; 1075  CD751B      DISKIO 1: szektorolvasás
        EX DE,HL                    ; 1078  EB
        LD HL,0010h                 ; 1079  211000
        ADD HL,SP                   ; 107C  39
        LD SP,HL                    ; 107D  F9
        EX DE,HL                    ; 107E  EB
        LD (V03F7),HL               ; 107F  22F703
        LD HL,(V03F7)               ; 1082  2AF703
        DEC HL                      ; 1085  2B
        LD A,H                      ; 1086  7C
        OR L                        ; 1087  B5
        JP NZ,PR_3                  ; 1088  C29610
        LD HL,0Ah                   ; 108B  210A00
        PUSH HL                     ; 108E  E5
        CALL EXIT                   ; 108F  CD9220
        POP BC                      ; 1092  C1
        JP PR_FMT                   ; 1093  C30511
PR_3:
        LD HL,(V03F7)               ; 1096  2AF703
        CALL C_NOT                  ; 1099  CDDD2A
        JP Z,PR_4                   ; 109C  CAA210
        LD HL,(OPT_X)               ; 109F  2A4401
PR_4:
        CALL C_BOOL                 ; 10A2  CDC12A      /X mellett nem kérdez
        JP Z,PR_FMT                 ; 10A5  CA0511
        LD HL,SECBUF                ; 10A8  215001
        PUSH HL                     ; 10AB  E5
        LD HL,8                     ; 10AC  210800
        ADD HL,SP                   ; 10AF  39
        CALL LDW                    ; 10B0  CD7A2B
        PUSH HL                     ; 10B3  E5
        CALL GETVOL                 ; 10B4  CD931C      van-e kötetneve?
        POP BC                      ; 10B7  C1
        POP BC                      ; 10B8  C1
        LD A,H                      ; 10B9  7C
        OR L                        ; 10BA  B5
        JP NZ,PR_6                  ; 10BB  C2E610
        CALL NEWLINE                ; 10BE  CDA423
        LD HL,(V2A5F)               ; 10C1  2A5F2A      10h: "Target disk is a formatted DOS disk"
        PUSH HL                     ; 10C4  E5
        CALL PRTMSG                 ; 10C5  CD5723
        POP BC                      ; 10C8  C1
        LD A,(SECBUF)               ; 10C9  3A5001
        OR A                        ; 10CC  B7
        JP Z,PR_5                   ; 10CD  CAE010
        LD HL,(V2A61)               ; 10D0  2A612A      11h: ": volume name is"
        PUSH HL                     ; 10D3  E5
        CALL PRTMSG                 ; 10D4  CD5723
        POP BC                      ; 10D7  C1
        LD HL,SECBUF                ; 10D8  215001
        PUSH HL                     ; 10DB  E5
        CALL PUTS                   ; 10DC  CDB523
        POP BC                      ; 10DF  C1
PR_5:
        CALL NEWLINE                ; 10E0  CDA423
        JP PR_7                     ; 10E3  C3F410
PR_6:
        CALL NEWLINE                ; 10E6  CDA423
        LD HL,(V2A63)               ; 10E9  2A632A      12h: "Target disk is a formatted non-DOS disk"
        PUSH HL                     ; 10EC  E5
        CALL PRTMSG                 ; 10ED  CD5723
        POP BC                      ; 10F0  C1
        CALL NEWLINE                ; 10F1  CDA423
PR_7:
        LD HL,(V2A65)               ; 10F4  2A652A      13h: "Are you sure you wish to overwrite it (Y/N)?"
        PUSH HL                     ; 10F7  E5
        CALL ASKYN                  ; 10F8  CD950F
        POP BC                      ; 10FB  C1
        CALL C_NOT                  ; 10FC  CDDD2A      nem: kilépés
        JP Z,PR_FMT                 ; 10FF  CA0511
        CALL L2C16                  ; 1102  CD162C
PR_FMT:
        LD HL,(SIDES)               ; 1105  2A5403
        DEC HL                      ; 1108  2B
        LD A,H                      ; 1109  7C
        OR L                        ; 110A  B5
        JP NZ,PR_TWO                ; 110B  C24A11
        LD HL,(V03F5)               ; 110E  2AF503
        PUSH HL                     ; 1111  E5
        LD HL,0                     ; 1112  210000
        PUSH HL                     ; 1115  E5
        LD HL,0                     ; 1116  210000
        PUSH HL                     ; 1119  E5
        CALL FMTTRK                 ; 111A  CDF61E      0. sáv, 0. oldal
        POP BC                      ; 111D  C1
        POP BC                      ; 111E  C1
        POP BC                      ; 111F  C1
        LD (V03F7),HL               ; 1120  22F703
        LD A,H                      ; 1123  7C
        OR L                        ; 1124  B5
        JP Z,PR_9                   ; 1125  CA4711
        LD HL,(V03F7)               ; 1128  2AF703
        LD DE,0FFC0h                ; 112B  11C0FF
        ADD HL,DE                   ; 112E  19
        LD A,H                      ; 112F  7C
        OR L                        ; 1130  B5
        JP NZ,PR_8                  ; 1131  C23F11
        LD HL,0Ch                   ; 1134  210C00
        PUSH HL                     ; 1137  E5
        CALL EXIT                   ; 1138  CD9220
        POP BC                      ; 113B  C1
        JP PR_9                     ; 113C  C34711
PR_8:
        LD HL,0Dh                   ; 113F  210D00      írásvédett (40h) vagy más hiba
        PUSH HL                     ; 1142  E5
        CALL EXIT                   ; 1143  CD9220
        POP BC                      ; 1146  C1
PR_9:
        JP PR_END                   ; 1147  C39411
PR_TWO:
        LD HL,(V03F5)               ; 114A  2AF503      a 0. sáv 1. oldala, majd a 0. oldal
        PUSH HL                     ; 114D  E5
        LD HL,0                     ; 114E  210000
        PUSH HL                     ; 1151  E5
        LD HL,1                     ; 1152  210100
        PUSH HL                     ; 1155  E5
        CALL FMTTRK                 ; 1156  CDF61E
        POP BC                      ; 1159  C1
        POP BC                      ; 115A  C1
        POP BC                      ; 115B  C1
        LD DE,0FFC0h                ; 115C  11C0FF
        ADD HL,DE                   ; 115F  19
        LD A,H                      ; 1160  7C
        OR L                        ; 1161  B5
        JP NZ,PR_10                 ; 1162  C26D11
        LD HL,0Ch                   ; 1165  210C00
        PUSH HL                     ; 1168  E5
        CALL EXIT                   ; 1169  CD9220
        POP BC                      ; 116C  C1
PR_10:
        LD HL,(V03F5)               ; 116D  2AF503
        PUSH HL                     ; 1170  E5
        LD HL,0                     ; 1171  210000
        PUSH HL                     ; 1174  E5
        LD HL,0                     ; 1175  210000
        PUSH HL                     ; 1178  E5
        CALL FMTTRK                 ; 1179  CDF61E
        POP BC                      ; 117C  C1
        POP BC                      ; 117D  C1
        POP BC                      ; 117E  C1
        LD A,H                      ; 117F  7C
        OR L                        ; 1180  B5
        JP Z,PR_11                  ; 1181  CA8C11
        LD HL,0Dh                   ; 1184  210D00
        PUSH HL                     ; 1187  E5
        CALL EXIT                   ; 1188  CD9220
        POP BC                      ; 118B  C1
PR_11:
        LD HL,(V03F5)               ; 118C  2AF503
        PUSH HL                     ; 118F  E5
        CALL CHKDSIDE               ; 1190  CDC60F
        POP BC                      ; 1193  C1
PR_END:
        CALL NEWLINE                ; 1194  CDA423
        POP HL                      ; 1197  E1
        LD (V03F5),HL               ; 1198  22F503
        POP HL                      ; 119B  E1
        LD (V03F7),HL               ; 119C  22F703
        RET                         ; 119F  C9

;---------------------------------------------------------------------------
; SÁVPUFFEREK LEFOGLALÁSA a 4000h-C000h területen, legfeljebb 10 darab. Ki: a darabszám
;---------------------------------------------------------------------------
ALLOCBUF:
        PUSH BC                     ; 11A0  C5
        PUSH BC                     ; 11A1  C5
        PUSH BC                     ; 11A2  C5
        PUSH BC                     ; 11A3  C5
        PUSH BC                     ; 11A4  C5
        LD HL,(V0439)               ; 11A5  2A3904
        PUSH HL                     ; 11A8  E5
        LD HL,(V0437)               ; 11A9  2A3704
        PUSH HL                     ; 11AC  E5
        LD HL,4                     ; 11AD  210400
        ADD HL,SP                   ; 11B0  39
        PUSH HL                     ; 11B1  E5
        LD HL,(SECTORS)             ; 11B2  2A5203
        LD DE,0200h                 ; 11B5  110002
        CALL C_MUL                  ; 11B8  CDA12B
        CALL STW                    ; 11BB  CD7F2B
        LD HL,0Ch                   ; 11BE  210C00
        ADD HL,SP                   ; 11C1  39
        PUSH HL                     ; 11C2  E5
        CALL TOPMEM                 ; 11C3  CD5123
        CALL STW                    ; 11C6  CD7F2B
        LD HL,0Ah                   ; 11C9  210A00
        ADD HL,SP                   ; 11CC  39
        PUSH HL                     ; 11CD  E5
        LD HL,1                     ; 11CE  210100
        PUSH HL                     ; 11D1  E5
        CALL SBRK                   ; 11D2  CD282C
        POP BC                      ; 11D5  C1
        CALL STW                    ; 11D6  CD7F2B
        INC HL                      ; 11D9  23
        CALL C_NOT                  ; 11DA  CDDD2A
        JP Z,AB_1                   ; 11DD  CAE811
        LD HL,0Bh                   ; 11E0  210B00
        PUSH HL                     ; 11E3  E5
        CALL EXIT                   ; 11E4  CD9220
        POP BC                      ; 11E7  C1
AB_1:
        LD HL,8                     ; 11E8  210800
        ADD HL,SP                   ; 11EB  39
        LD (HL),0                   ; 11EC  3600
        INC HL                      ; 11EE  23
        LD (HL),40h                 ; 11EF  3640
        LD HL,0Ah                   ; 11F1  210A00
        ADD HL,SP                   ; 11F4  39
        CALL LDW                    ; 11F5  CD7A2B
        PUSH HL                     ; 11F8  E5
        LD HL,0Ah                   ; 11F9  210A00
        ADD HL,SP                   ; 11FC  39
        CALL LDW                    ; 11FD  CD7A2B
        POP DE                      ; 1200  D1
        CALL C_ULT                  ; 1201  CD3A2B
        JP Z,AB_2                   ; 1204  CA1612
        LD HL,8                     ; 1207  210800
        ADD HL,SP                   ; 120A  39
        PUSH HL                     ; 120B  E5
        LD HL,0Ch                   ; 120C  210C00
        ADD HL,SP                   ; 120F  39
        CALL LDW                    ; 1210  CD7A2B
        CALL STW                    ; 1213  CD7F2B
AB_2:
        LD HL,6                     ; 1216  210600
        ADD HL,SP                   ; 1219  39
        LD (HL),0                   ; 121A  3600
        INC HL                      ; 121C  23
        LD (HL),0C0h                ; 121D  36C0
        LD HL,8                     ; 121F  210800
        ADD HL,SP                   ; 1222  39
        CALL LDW                    ; 1223  CD7A2B
        PUSH HL                     ; 1226  E5
        LD HL,8                     ; 1227  210800
        ADD HL,SP                   ; 122A  39
        CALL LDW                    ; 122B  CD7A2B
        POP DE                      ; 122E  D1
        CALL C_ULT                  ; 122F  CD3A2B
        JP Z,AB_3                   ; 1232  CA3D12
        LD HL,0Bh                   ; 1235  210B00
        PUSH HL                     ; 1238  E5
        CALL EXIT                   ; 1239  CD9220
        POP BC                      ; 123C  C1
AB_3:
        LD HL,0                     ; 123D  210000
        LD (V0437),HL               ; 1240  223704
AB_NEXT:
        LD HL,8                     ; 1243  210800
        ADD HL,SP                   ; 1246  39
        CALL LDW                    ; 1247  CD7A2B
        EX DE,HL                    ; 124A  EB
        LD HL,4                     ; 124B  210400
        ADD HL,SP                   ; 124E  39
        CALL LDW                    ; 124F  CD7A2B
        ADD HL,DE                   ; 1252  19
        PUSH HL                     ; 1253  E5
        LD HL,0Eh                   ; 1254  210E00
        ADD HL,SP                   ; 1257  39
        CALL LDW                    ; 1258  CD7A2B
        POP DE                      ; 125B  D1
        CALL L2B3B                  ; 125C  CD3B2B
        JP Z,AB_4                   ; 125F  CA6B12
        LD HL,(V0437)               ; 1262  2A3704
        LD DE,0Ah                   ; 1265  110A00
        CALL C_LT                   ; 1268  CD052B
AB_4:
        CALL C_BOOL                 ; 126B  CDC12A
        JP Z,AB_5                   ; 126E  CA8D12
        LD HL,8                     ; 1271  210800
        ADD HL,SP                   ; 1274  39
        CALL LDW                    ; 1275  CD7A2B
        EX DE,HL                    ; 1278  EB
        LD HL,4                     ; 1279  210400
        ADD HL,SP                   ; 127C  39
        CALL LDW                    ; 127D  CD7A2B
        ADD HL,DE                   ; 1280  19
        PUSH HL                     ; 1281  E5
        LD HL,8                     ; 1282  210800
        ADD HL,SP                   ; 1285  39
        CALL LDW                    ; 1286  CD7A2B
        POP DE                      ; 1289  D1
        CALL L2B3B                  ; 128A  CD3B2B
AB_5:
        CALL C_BOOL                 ; 128D  CDC12A
        JP Z,AB_END                 ; 1290  CAC512
        LD HL,(V0437)               ; 1293  2A3704
        ADD HL,HL                   ; 1296  29
        LD DE,Q_BUF                 ; 1297  112304
        ADD HL,DE                   ; 129A  19
        PUSH HL                     ; 129B  E5
        LD HL,0Ah                   ; 129C  210A00
        ADD HL,SP                   ; 129F  39
        CALL LDW                    ; 12A0  CD7A2B
        CALL STW                    ; 12A3  CD7F2B
        LD HL,(V0437)               ; 12A6  2A3704
        INC HL                      ; 12A9  23
        LD (V0437),HL               ; 12AA  223704
        DEC HL                      ; 12AD  2B
        LD HL,8                     ; 12AE  210800
        ADD HL,SP                   ; 12B1  39
        PUSH HL                     ; 12B2  E5
        CALL LDW                    ; 12B3  CD7A2B
        EX DE,HL                    ; 12B6  EB
        LD HL,6                     ; 12B7  210600
        ADD HL,SP                   ; 12BA  39
        CALL LDW                    ; 12BB  CD7A2B
        ADD HL,DE                   ; 12BE  19
        CALL STW                    ; 12BF  CD7F2B
        JP AB_NEXT                  ; 12C2  C34312
AB_END:
        LD HL,(V0437)               ; 12C5  2A3704
        EX DE,HL                    ; 12C8  EB
        POP HL                      ; 12C9  E1
        LD (V0437),HL               ; 12CA  223704
        POP HL                      ; 12CD  E1
        LD (V0439),HL               ; 12CE  223904
        POP BC                      ; 12D1  C1
        POP BC                      ; 12D2  C1
        POP BC                      ; 12D3  C1
        POP BC                      ; 12D4  C1
        POP BC                      ; 12D5  C1
        EX DE,HL                    ; 12D6  EB
        RET                         ; 12D7  C9

;---------------------------------------------------------------------------
; SÁVHIBA JELENTÉSE. TRKERR(oldal, sáv, művelet)
; A 0. sáv 0. oldalán végzetes; máshol csak számolja, és a másolás folytatódik.
;---------------------------------------------------------------------------
TRKERR:
        LD HL,4                     ; 12D8  210400
        ADD HL,SP                   ; 12DB  39
        CALL LDW                    ; 12DC  CD7A2B
        CALL C_NOT                  ; 12DF  CDDD2A
        JP Z,TE_1                   ; 12E2  CAEF12
        LD HL,2                     ; 12E5  210200
        ADD HL,SP                   ; 12E8  39
        CALL LDW                    ; 12E9  CD7A2B
        CALL C_NOT                  ; 12EC  CDDD2A
TE_1:
        CALL C_BOOL                 ; 12EF  CDC12A
        JP Z,TE_CNT                 ; 12F2  CA5113
        LD HL,6                     ; 12F5  210600
        ADD HL,SP                   ; 12F8  39
        CALL LDW                    ; 12F9  CD7A2B
        JP TE_SW0                   ; 12FC  C32E13
TE_F0:
        LD HL,(V2A67)               ; 12FF  2A672A      14h: "*** Unrecoverable error formatting"
        PUSH HL                     ; 1302  E5
        CALL PRTMSG                 ; 1303  CD5723
        POP BC                      ; 1306  C1
        JP TE_FATAL                 ; 1307  C34313
TE_W0:
        LD HL,(V2A69)               ; 130A  2A692A      15h: "*** Unrecoverable error writing"
        PUSH HL                     ; 130D  E5
        CALL PRTMSG                 ; 130E  CD5723
        POP BC                      ; 1311  C1
        JP TE_FATAL                 ; 1312  C34313
TE_R0:
        LD HL,(V2A6B)               ; 1315  2A6B2A      16h: "*** Unrecoverable error reading"
        PUSH HL                     ; 1318  E5
        CALL PRTMSG                 ; 1319  CD5723
        POP BC                      ; 131C  C1
        JP TE_FATAL                 ; 131D  C34313
TE_V0:
        LD HL,(V2A6D)               ; 1320  2A6D2A      17h: "*** Unrecoverable error verifying"
        PUSH HL                     ; 1323  E5
        CALL PRTMSG                 ; 1324  CD5723
        POP BC                      ; 1327  C1
        JP TE_FATAL                 ; 1328  C34313
        DB 0C3h,"C",13h             ; 132B
TE_SW0:
        CALL C_SWITCH               ; 132E  CD872B
        DW TE_F0                    ; 1331
        DW 0000h                    ; 1333
        DW TE_W0                    ; 1335
        DW 0002h                    ; 1337
        DW TE_R0                    ; 1339
        DW 0001h                    ; 133B
        DW TE_V0                    ; 133D
        DW 0003h                    ; 133F
        DW 0000h                    ; 1341
TE_FATAL:
        LD HL,(V2A6F)               ; 1343  2A6F2A      18h: "side 0, track 0"
        PUSH HL                     ; 1346  E5
        CALL PRTMSG                 ; 1347  CD5723
        POP BC                      ; 134A  C1
        CALL L2C16                  ; 134B  CD162C
        JP TE_RET                   ; 134E  C3D213
TE_CNT:
        LD HL,(NERRORS)             ; 1351  2A4801
        INC HL                      ; 1354  23
        LD (NERRORS),HL             ; 1355  224801
        DEC HL                      ; 1358  2B
        LD HL,6                     ; 1359  210600
        ADD HL,SP                   ; 135C  39
        CALL LDW                    ; 135D  CD7A2B
        JP TE_SW                    ; 1360  C39213
TE_F:
        LD HL,(V2A71)               ; 1363  2A712A      19h: "Error formatting"
        PUSH HL                     ; 1366  E5
        CALL PRTMSG                 ; 1367  CD5723
        POP BC                      ; 136A  C1
        JP TE_POS                   ; 136B  C3A713
TE_W:
        LD HL,(V2A73)               ; 136E  2A732A      1Ah: "Error writing"
        PUSH HL                     ; 1371  E5
        CALL PRTMSG                 ; 1372  CD5723
        POP BC                      ; 1375  C1
        JP TE_POS                   ; 1376  C3A713
TE_R:
        LD HL,(V2A75)               ; 1379  2A752A      1Bh: "Error reading"
        PUSH HL                     ; 137C  E5
        CALL PRTMSG                 ; 137D  CD5723
        POP BC                      ; 1380  C1
        JP TE_POS                   ; 1381  C3A713
TE_V:
        LD HL,(V2A77)               ; 1384  2A772A      1Ch: "Error verifying"
        PUSH HL                     ; 1387  E5
        CALL PRTMSG                 ; 1388  CD5723
        POP BC                      ; 138B  C1
        JP TE_POS                   ; 138C  C3A713
        DB 0C3h,0A7h,13h            ; 138F
TE_SW:
        CALL C_SWITCH               ; 1392  CD872B
        DW TE_F                     ; 1395
        DW 0000h                    ; 1397
        DW TE_W                     ; 1399
        DW 0002h                    ; 139B
        DW TE_R                     ; 139D
        DW 0001h                    ; 139F
        DW TE_V                     ; 13A1
        DW 0003h                    ; 13A3
        DW 0000h                    ; 13A5
TE_POS:
        LD HL,(V2A79)               ; 13A7  2A792A      1Dh: "side"
        PUSH HL                     ; 13AA  E5
        CALL PRTMSG                 ; 13AB  CD5723
        POP BC                      ; 13AE  C1
        LD HL,2                     ; 13AF  210200
        ADD HL,SP                   ; 13B2  39
        CALL LDW                    ; 13B3  CD7A2B
        PUSH HL                     ; 13B6  E5
        CALL PRTNUM                 ; 13B7  CDDA23
        POP BC                      ; 13BA  C1
        LD HL,(V2A7B)               ; 13BB  2A7B2A      1Eh: ", track"
        PUSH HL                     ; 13BE  E5
        CALL PRTMSG                 ; 13BF  CD5723
        POP BC                      ; 13C2  C1
        LD HL,4                     ; 13C3  210400
        ADD HL,SP                   ; 13C6  39
        CALL LDW                    ; 13C7  CD7A2B
        PUSH HL                     ; 13CA  E5
        CALL PRTNUM                 ; 13CB  CDDA23
        POP BC                      ; 13CE  C1
        CALL NEWLINE                ; 13CF  CDA423
TE_RET:
        RET                         ; 13D2  C9

;---------------------------------------------------------------------------
; EGY SÁV BEOLVASÁSA. READTRK(egység, puffer, oldal, sáv)
; Az első szektorfej alapján onnan kezdi, ahol a lemez éppen tart, így egy fordulat elég.
;---------------------------------------------------------------------------
READTRK:
        LD HL,(V0441)               ; 13D3  2A4104
        PUSH HL                     ; 13D6  E5
        LD HL,(V043F)               ; 13D7  2A3F04
        PUSH HL                     ; 13DA  E5
        LD HL,(V043D)               ; 13DB  2A3D04
        PUSH HL                     ; 13DE  E5
        LD HL,(V043B)               ; 13DF  2A3B04
        PUSH HL                     ; 13E2  E5
        LD HL,0010h                 ; 13E3  211000
        ADD HL,SP                   ; 13E6  39
        CALL LDW                    ; 13E7  CD7A2B
        PUSH HL                     ; 13EA  E5
        CALL SRCFLAGS               ; 13EB  CD641A
        POP BC                      ; 13EE  C1
        LD (V043F),HL               ; 13EF  223F04
        LD HL,6                     ; 13F2  210600
        PUSH HL                     ; 13F5  E5
        LD HL,0Ch                   ; 13F6  210C00
        ADD HL,SP                   ; 13F9  39
        CALL LDW                    ; 13FA  CD7A2B
        PUSH HL                     ; 13FD  E5
        LD HL,0012h                 ; 13FE  211200
        ADD HL,SP                   ; 1401  39
        CALL LDW                    ; 1402  CD7A2B
        PUSH HL                     ; 1405  E5
        LD HL,0016h                 ; 1406  211600
        ADD HL,SP                   ; 1409  39
        CALL LDW                    ; 140A  CD7A2B
        PUSH HL                     ; 140D  E5
        LD HL,0                     ; 140E  210000
        PUSH HL                     ; 1411  E5
        LD HL,(V043F)               ; 1412  2A3F04
        PUSH HL                     ; 1415  E5
        LD HL,1                     ; 1416  210100
        PUSH HL                     ; 1419  E5
        LD HL,SECBUF                ; 141A  215001
        PUSH HL                     ; 141D  E5
        CALL DISKRETRY              ; 141E  CD751B      DISKIO 6: szektorfej olvasása
        EX DE,HL                    ; 1421  EB
        LD HL,0010h                 ; 1422  211000
        ADD HL,SP                   ; 1425  39
        LD SP,HL                    ; 1426  F9
        EX DE,HL                    ; 1427  EB
        LD (V043B),HL               ; 1428  223B04
        LD HL,(V043B)               ; 142B  2A3B04
        LD A,H                      ; 142E  7C
        OR L                        ; 142F  B5
        JP Z,RT_1                   ; 1430  CA4914
        LD HL,(V043B)               ; 1433  2A3B04
RT_EXIT:
        EX DE,HL                    ; 1436  EB
        POP HL                      ; 1437  E1
        LD (V043B),HL               ; 1438  223B04
        POP HL                      ; 143B  E1
        LD (V043D),HL               ; 143C  223D04
        POP HL                      ; 143F  E1
        LD (V043F),HL               ; 1440  223F04
        POP HL                      ; 1443  E1
        LD (V0441),HL               ; 1444  224104
        EX DE,HL                    ; 1447  EB
        RET                         ; 1448  C9
RT_1:
        LD A,(V0152)                ; 1449  3A5201
        CALL C_SXT                  ; 144C  CD752B
        LD H,0                      ; 144F  2600
        INC HL                      ; 1451  23
        LD (V0441),HL               ; 1452  224104
        LD HL,(SECTORS)             ; 1455  2A5203
        EX DE,HL                    ; 1458  EB
        LD HL,(V0441)               ; 1459  2A4104
        CALL L2B06                  ; 145C  CD062B
        JP Z,RT_2                   ; 145F  CA6814
        LD HL,1                     ; 1462  210100
        LD (V0441),HL               ; 1465  224104
RT_2:
        LD HL,1                     ; 1468  210100      a soron következő szektortól a sáv végéig
        PUSH HL                     ; 146B  E5
        LD HL,0Ch                   ; 146C  210C00
        ADD HL,SP                   ; 146F  39
        CALL LDW                    ; 1470  CD7A2B
        PUSH HL                     ; 1473  E5
        LD HL,0012h                 ; 1474  211200
        ADD HL,SP                   ; 1477  39
        CALL LDW                    ; 1478  CD7A2B
        PUSH HL                     ; 147B  E5
        LD HL,0016h                 ; 147C  211600
        ADD HL,SP                   ; 147F  39
        CALL LDW                    ; 1480  CD7A2B
        PUSH HL                     ; 1483  E5
        LD HL,(V0441)               ; 1484  2A4104
        PUSH HL                     ; 1487  E5
        LD HL,(V043F)               ; 1488  2A3F04
        PUSH HL                     ; 148B  E5
        LD HL,(SECTORS)             ; 148C  2A5203
        PUSH HL                     ; 148F  E5
        LD HL,(V0441)               ; 1490  2A4104
        CALL C_SUB                  ; 1493  CD622B
        INC HL                      ; 1496  23
        PUSH HL                     ; 1497  E5
        LD HL,(V0441)               ; 1498  2A4104
        DEC HL                      ; 149B  2B
        LD DE,0200h                 ; 149C  110002
        CALL C_MUL                  ; 149F  CDA12B
        EX DE,HL                    ; 14A2  EB
        LD HL,001Ah                 ; 14A3  211A00
        ADD HL,SP                   ; 14A6  39
        CALL LDW                    ; 14A7  CD7A2B
        ADD HL,DE                   ; 14AA  19
        PUSH HL                     ; 14AB  E5
        CALL DISKRETRY              ; 14AC  CD751B
        EX DE,HL                    ; 14AF  EB
        LD HL,0010h                 ; 14B0  211000
        ADD HL,SP                   ; 14B3  39
        LD SP,HL                    ; 14B4  F9
        EX DE,HL                    ; 14B5  EB
        LD (V043B),HL               ; 14B6  223B04
        LD HL,(V0441)               ; 14B9  2A4104
        DEC HL                      ; 14BC  2B
        LD (V043D),HL               ; 14BD  223D04
        LD HL,(V043B)               ; 14C0  2A3B04
        CALL C_NOT                  ; 14C3  CDDD2A
        JP Z,RT_3                   ; 14C6  CACC14
        LD HL,(V043D)               ; 14C9  2A3D04
RT_3:
        CALL C_BOOL                 ; 14CC  CDC12A      majd a sáv eleje
        JP Z,RT_4                   ; 14CF  CA0F15
        LD HL,1                     ; 14D2  210100
        PUSH HL                     ; 14D5  E5
        LD HL,0Ch                   ; 14D6  210C00
        ADD HL,SP                   ; 14D9  39
        CALL LDW                    ; 14DA  CD7A2B
        PUSH HL                     ; 14DD  E5
        LD HL,0012h                 ; 14DE  211200
        ADD HL,SP                   ; 14E1  39
        CALL LDW                    ; 14E2  CD7A2B
        PUSH HL                     ; 14E5  E5
        LD HL,0016h                 ; 14E6  211600
        ADD HL,SP                   ; 14E9  39
        CALL LDW                    ; 14EA  CD7A2B
        PUSH HL                     ; 14ED  E5
        LD HL,1                     ; 14EE  210100
        PUSH HL                     ; 14F1  E5
        LD HL,(V043F)               ; 14F2  2A3F04
        PUSH HL                     ; 14F5  E5
        LD HL,(V043D)               ; 14F6  2A3D04
        PUSH HL                     ; 14F9  E5
        LD HL,001Ah                 ; 14FA  211A00
        ADD HL,SP                   ; 14FD  39
        CALL LDW                    ; 14FE  CD7A2B
        PUSH HL                     ; 1501  E5
        CALL DISKRETRY              ; 1502  CD751B      DISKIO 1: szektorolvasás
        EX DE,HL                    ; 1505  EB
        LD HL,0010h                 ; 1506  211000
        ADD HL,SP                   ; 1509  39
        LD SP,HL                    ; 150A  F9
        EX DE,HL                    ; 150B  EB
        LD (V043B),HL               ; 150C  223B04
RT_4:
        LD HL,(V043B)               ; 150F  2A3B04
        JP RT_EXIT                  ; 1512  C33614

;---------------------------------------------------------------------------
; ÚJ KÖTETAZONOSÍTÓ A MÁSOLT BOOTSZEKTORBA. NEWVOLID(puffer)
; Véletlen szám a RND_0-RND_3 rendszerváltozókból a 47h-4Ah bájtra.
; Figyelem: ha nincs "VOL_ID" szöveg (például MS-DOS lemez), a 46h-4Ah bájtokat akkor is átírja.
;---------------------------------------------------------------------------
NEWVOLID:
        LD HL,2                     ; 1515  210200
        ADD HL,SP                   ; 1518  39
        CALL LDW                    ; 1519  CD7A2B
        LD DE,0040h                 ; 151C  114000
        ADD HL,DE                   ; 151F  19
        LD DE,S_VOLID               ; 1520  115515
        LD B,6                      ; 1523  0606
NV_1:
        LD A,(DE)                   ; 1525  1A
        CP (HL)                     ; 1526  BE
        JR NZ,NV_2                  ; 1527  2006
        INC HL                      ; 1529  23
        INC DE                      ; 152A  13
        DJNZ NV_1                   ; 152B  10F8
        JR NV_3                     ; 152D  1805
NV_2:
        INC HL                      ; 152F  23          nincs VOL_ID: a 46h bájt 0 lesz
        DJNZ NV_2                   ; 1530  10FD
        LD (HL),0                   ; 1532  3600
NV_3:
        INC HL                      ; 1534  23
        PUSH HL                     ; 1535  E5
        LD L,4                      ; 1536  2E04
        LD H,27h                    ; 1538  2627
NV_4:
        LD E,H                      ; 153A  5C
        LD B,0                      ; 153B  0600
        PUSH HL                     ; 153D  E5
        LD A,1Ah                    ; 153E  3E1A        FISH 1Ah: rendszerváltozó
        CALL DOFISH                 ; 1540  CDDF21
        JP NZ,DIE                   ; 1543  C2F321
        POP HL                      ; 1546  E1
        LD A,D                      ; 1547  7A
        POP DE                      ; 1548  D1
        LD (DE),A                   ; 1549  12
        INC DE                      ; 154A  13
        PUSH DE                     ; 154B  D5
        INC H                       ; 154C  24
        DEC L                       ; 154D  2D
        JR NZ,NV_4                  ; 154E  20EA
        POP DE                      ; 1550  D1
        LD HL,0                     ; 1551  210000
        RET                         ; 1554  C9
S_VOLID:
        DB "VOL_ID",0C9h            ; 1555

;---------------------------------------------------------------------------
; EGY SÁV ÍRÁSA VAGY ELLENŐRZÉSE. WRITETRK(egység, puffer, oldal, sáv, DISKIO-parancs)
;---------------------------------------------------------------------------
WRITETRK:
        LD HL,(V0449)               ; 155C  2A4904
        PUSH HL                     ; 155F  E5
        LD HL,(V0447)               ; 1560  2A4704
        PUSH HL                     ; 1563  E5
        LD HL,(V0445)               ; 1564  2A4504
        PUSH HL                     ; 1567  E5
        LD HL,(V0443)               ; 1568  2A4304
        PUSH HL                     ; 156B  E5
        LD HL,0010h                 ; 156C  211000
        ADD HL,SP                   ; 156F  39
        CALL LDW                    ; 1570  CD7A2B
        PUSH HL                     ; 1573  E5
        CALL DSTFLAGS               ; 1574  CDA21A
        POP BC                      ; 1577  C1
        LD (V0443),HL               ; 1578  224304
        LD HL,6                     ; 157B  210600
        PUSH HL                     ; 157E  E5
        LD HL,0Ch                   ; 157F  210C00
        ADD HL,SP                   ; 1582  39
        CALL LDW                    ; 1583  CD7A2B
        PUSH HL                     ; 1586  E5
        LD HL,0012h                 ; 1587  211200
        ADD HL,SP                   ; 158A  39
        CALL LDW                    ; 158B  CD7A2B
        PUSH HL                     ; 158E  E5
        LD HL,0016h                 ; 158F  211600
        ADD HL,SP                   ; 1592  39
        CALL LDW                    ; 1593  CD7A2B
        PUSH HL                     ; 1596  E5
        LD HL,0                     ; 1597  210000
        PUSH HL                     ; 159A  E5
        LD HL,(V0443)               ; 159B  2A4304
        PUSH HL                     ; 159E  E5
        LD HL,1                     ; 159F  210100
        PUSH HL                     ; 15A2  E5
        LD HL,SECBUF                ; 15A3  215001
        PUSH HL                     ; 15A6  E5
        CALL DISKRETRY              ; 15A7  CD751B      DISKIO 6: szektorfej olvasása
        EX DE,HL                    ; 15AA  EB
        LD HL,0010h                 ; 15AB  211000
        ADD HL,SP                   ; 15AE  39
        LD SP,HL                    ; 15AF  F9
        EX DE,HL                    ; 15B0  EB
        LD (V0445),HL               ; 15B1  224504
        LD HL,(V0445)               ; 15B4  2A4504
        LD A,H                      ; 15B7  7C
        OR L                        ; 15B8  B5
        JP Z,WT_1                   ; 15B9  CAD215
        LD HL,(V0445)               ; 15BC  2A4504
WT_EXIT:
        EX DE,HL                    ; 15BF  EB
        POP HL                      ; 15C0  E1
        LD (V0443),HL               ; 15C1  224304
        POP HL                      ; 15C4  E1
        LD (V0445),HL               ; 15C5  224504
        POP HL                      ; 15C8  E1
        LD (V0447),HL               ; 15C9  224704
        POP HL                      ; 15CC  E1
        LD (V0449),HL               ; 15CD  224904
        EX DE,HL                    ; 15D0  EB
        RET                         ; 15D1  C9
WT_1:
        LD A,(V0152)                ; 15D2  3A5201
        CALL C_SXT                  ; 15D5  CD752B
        LD H,0                      ; 15D8  2600
        INC HL                      ; 15DA  23
        LD (V0447),HL               ; 15DB  224704
        LD HL,(SECTORS)             ; 15DE  2A5203
        EX DE,HL                    ; 15E1  EB
        LD HL,(V0447)               ; 15E2  2A4704
        CALL L2B06                  ; 15E5  CD062B
        JP Z,WT_2                   ; 15E8  CAF115
        LD HL,1                     ; 15EB  210100
        LD (V0447),HL               ; 15EE  224704
WT_2:
        LD HL,0012h                 ; 15F1  211200
        ADD HL,SP                   ; 15F4  39
        CALL LDW                    ; 15F5  CD7A2B
        PUSH HL                     ; 15F8  E5
        LD HL,0Ch                   ; 15F9  210C00
        ADD HL,SP                   ; 15FC  39
        CALL LDW                    ; 15FD  CD7A2B
        PUSH HL                     ; 1600  E5
        LD HL,0012h                 ; 1601  211200
        ADD HL,SP                   ; 1604  39
        CALL LDW                    ; 1605  CD7A2B
        PUSH HL                     ; 1608  E5
        LD HL,0016h                 ; 1609  211600
        ADD HL,SP                   ; 160C  39
        CALL LDW                    ; 160D  CD7A2B
        PUSH HL                     ; 1610  E5
        LD HL,(V0447)               ; 1611  2A4704
        PUSH HL                     ; 1614  E5
        LD HL,(V0443)               ; 1615  2A4304
        PUSH HL                     ; 1618  E5
        LD HL,(SECTORS)             ; 1619  2A5203
        PUSH HL                     ; 161C  E5
        LD HL,(V0447)               ; 161D  2A4704
        CALL C_SUB                  ; 1620  CD622B
        INC HL                      ; 1623  23
        PUSH HL                     ; 1624  E5
        LD HL,(V0447)               ; 1625  2A4704
        DEC HL                      ; 1628  2B
        LD DE,0200h                 ; 1629  110002
        CALL C_MUL                  ; 162C  CDA12B
        EX DE,HL                    ; 162F  EB
        LD HL,001Ah                 ; 1630  211A00
        ADD HL,SP                   ; 1633  39
        CALL LDW                    ; 1634  CD7A2B
        ADD HL,DE                   ; 1637  19
        PUSH HL                     ; 1638  E5
        CALL DISKRETRY              ; 1639  CD751B
        EX DE,HL                    ; 163C  EB
        LD HL,0010h                 ; 163D  211000
        ADD HL,SP                   ; 1640  39
        LD SP,HL                    ; 1641  F9
        EX DE,HL                    ; 1642  EB
        LD (V0445),HL               ; 1643  224504
        LD HL,(V0447)               ; 1646  2A4704
        DEC HL                      ; 1649  2B
        LD (V0449),HL               ; 164A  224904
        LD HL,(V0445)               ; 164D  2A4504
        CALL C_NOT                  ; 1650  CDDD2A
        JP Z,WT_3                   ; 1653  CA5916
        LD HL,(V0449)               ; 1656  2A4904
WT_3:
        CALL C_BOOL                 ; 1659  CDC12A
        JP Z,WT_4                   ; 165C  CAA016
        LD HL,0012h                 ; 165F  211200
        ADD HL,SP                   ; 1662  39
        CALL LDW                    ; 1663  CD7A2B
        PUSH HL                     ; 1666  E5
        LD HL,0Ch                   ; 1667  210C00
        ADD HL,SP                   ; 166A  39
        CALL LDW                    ; 166B  CD7A2B
        PUSH HL                     ; 166E  E5
        LD HL,0012h                 ; 166F  211200
        ADD HL,SP                   ; 1672  39
        CALL LDW                    ; 1673  CD7A2B
        PUSH HL                     ; 1676  E5
        LD HL,0016h                 ; 1677  211600
        ADD HL,SP                   ; 167A  39
        CALL LDW                    ; 167B  CD7A2B
        PUSH HL                     ; 167E  E5
        LD HL,1                     ; 167F  210100
        PUSH HL                     ; 1682  E5
        LD HL,(V0443)               ; 1683  2A4304
        PUSH HL                     ; 1686  E5
        LD HL,(V0449)               ; 1687  2A4904
        PUSH HL                     ; 168A  E5
        LD HL,001Ah                 ; 168B  211A00
        ADD HL,SP                   ; 168E  39
        CALL LDW                    ; 168F  CD7A2B
        PUSH HL                     ; 1692  E5
        CALL DISKRETRY              ; 1693  CD751B
        EX DE,HL                    ; 1696  EB
        LD HL,0010h                 ; 1697  211000
        ADD HL,SP                   ; 169A  39
        LD SP,HL                    ; 169B  F9
        EX DE,HL                    ; 169C  EB
        LD (V0445),HL               ; 169D  224504
WT_4:
        LD HL,(V0445)               ; 16A0  2A4504
        JP WT_EXIT                  ; 16A3  C3BF15

;---------------------------------------------------------------------------
; A PUFFEREK KIÍRÁSA A CÉLRA: (formázás,) írás, visszaellenőrzés. FLUSHBUF(egység, darab)
;---------------------------------------------------------------------------
FLUSHBUF:
        LD HL,(V0457)               ; 16A6  2A5704
        PUSH HL                     ; 16A9  E5
        LD HL,(V0455)               ; 16AA  2A5504
        PUSH HL                     ; 16AD  E5
        LD HL,(V0453)               ; 16AE  2A5304
        PUSH HL                     ; 16B1  E5
        LD HL,(V0451)               ; 16B2  2A5104
        PUSH HL                     ; 16B5  E5
        LD HL,(V044F)               ; 16B6  2A4F04
        PUSH HL                     ; 16B9  E5
        LD HL,(V044D)               ; 16BA  2A4D04
        PUSH HL                     ; 16BD  E5
        LD HL,(V044B)               ; 16BE  2A4B04
        PUSH HL                     ; 16C1  E5
        LD HL,0                     ; 16C2  210000
        LD (V0457),HL               ; 16C5  225704
FB_NEXT:
        LD HL,0012h                 ; 16C8  211200
        ADD HL,SP                   ; 16CB  39
        CALL LDW                    ; 16CC  CD7A2B
        EX DE,HL                    ; 16CF  EB
        LD HL,(V0457)               ; 16D0  2A5704
        CALL C_LT                   ; 16D3  CD052B
        JP Z,FB_END                 ; 16D6  CA6318
        JP FB_1                     ; 16D9  C3E716
FB_INC:
        LD HL,(V0457)               ; 16DC  2A5704
        INC HL                      ; 16DF  23
        LD (V0457),HL               ; 16E0  225704
        DEC HL                      ; 16E3  2B
        JP FB_NEXT                  ; 16E4  C3C816
FB_1:
        LD HL,(V0457)               ; 16E7  2A5704
        ADD HL,HL                   ; 16EA  29
        LD DE,Q_TRACK               ; 16EB  11FB03
        ADD HL,DE                   ; 16EE  19
        CALL LDW                    ; 16EF  CD7A2B
        LD (V0453),HL               ; 16F2  225304
        LD HL,(V0457)               ; 16F5  2A5704
        ADD HL,HL                   ; 16F8  29
        LD DE,Q_SIDE                ; 16F9  110F04
        ADD HL,DE                   ; 16FC  19
        CALL LDW                    ; 16FD  CD7A2B
        LD (V0455),HL               ; 1700  225504
        LD HL,(V0453)               ; 1703  2A5304
        PUSH HL                     ; 1706  E5
        CALL SRCFLAGS               ; 1707  CD641A
        POP BC                      ; 170A  C1
        LD (V044F),HL               ; 170B  224F04
        LD HL,(V0453)               ; 170E  2A5304
        CALL C_NOT                  ; 1711  CDDD2A
        JP Z,FB_2                   ; 1714  CA1D17
        LD HL,(V0455)               ; 1717  2A5504
        CALL C_NOT                  ; 171A  CDDD2A
FB_2:
        CALL C_BOOL                 ; 171D  CDC12A
        JP Z,FB_FMT                 ; 1720  CA3317
        LD HL,(V0457)               ; 1723  2A5704      0. sáv, 0. oldal: új kötetazonosító
        ADD HL,HL                   ; 1726  29
        LD DE,Q_BUF                 ; 1727  112304
        ADD HL,DE                   ; 172A  19
        CALL LDW                    ; 172B  CD7A2B
        PUSH HL                     ; 172E  E5
        CALL NEWVOLID               ; 172F  CD1515
        POP BC                      ; 1732  C1
FB_FMT:
        LD HL,(FORMATTING)          ; 1733  2AF903
        LD A,H                      ; 1736  7C
        OR L                        ; 1737  B5
        JP Z,FB_WRITE               ; 1738  CA8317
        CALL CHKBRK                 ; 173B  CD501B
        LD HL,0010h                 ; 173E  211000
        ADD HL,SP                   ; 1741  39
        CALL LDW                    ; 1742  CD7A2B
        PUSH HL                     ; 1745  E5
        LD HL,(V0453)               ; 1746  2A5304
        PUSH HL                     ; 1749  E5
        LD HL,(V0455)               ; 174A  2A5504
        PUSH HL                     ; 174D  E5
        CALL FMTTRK                 ; 174E  CDF61E
        POP BC                      ; 1751  C1
        POP BC                      ; 1752  C1
        POP BC                      ; 1753  C1
        LD (V044B),HL               ; 1754  224B04
        DEC HL                      ; 1757  2B
        CALL C_NOT                  ; 1758  CDDD2A
        JP Z,FB_3                   ; 175B  CA6917
        LD HL,0010h                 ; 175E  211000
        PUSH HL                     ; 1761  E5
        CALL EXIT                   ; 1762  CD9220
        POP BC                      ; 1765  C1
        JP FB_WRITE                 ; 1766  C38317
FB_3:
        LD HL,(V044B)               ; 1769  2A4B04
        LD A,H                      ; 176C  7C
        OR L                        ; 176D  B5
        JP Z,FB_WRITE               ; 176E  CA8317
        LD HL,0                     ; 1771  210000
        PUSH HL                     ; 1774  E5
        LD HL,(V0453)               ; 1775  2A5304
        PUSH HL                     ; 1778  E5
        LD HL,(V0455)               ; 1779  2A5504
        PUSH HL                     ; 177C  E5
        CALL TRKERR                 ; 177D  CDD812
        POP BC                      ; 1780  C1
        POP BC                      ; 1781  C1
        POP BC                      ; 1782  C1
FB_WRITE:
        CALL CHKBRK                 ; 1783  CD501B
        LD HL,2                     ; 1786  210200
        PUSH HL                     ; 1789  E5
        LD HL,(V0453)               ; 178A  2A5304
        PUSH HL                     ; 178D  E5
        LD HL,(V0455)               ; 178E  2A5504
        PUSH HL                     ; 1791  E5
        LD HL,(V0457)               ; 1792  2A5704
        ADD HL,HL                   ; 1795  29
        LD DE,Q_BUF                 ; 1796  112304
        ADD HL,DE                   ; 1799  19
        CALL LDW                    ; 179A  CD7A2B
        PUSH HL                     ; 179D  E5
        LD HL,0018h                 ; 179E  211800
        ADD HL,SP                   ; 17A1  39
        CALL LDW                    ; 17A2  CD7A2B
        PUSH HL                     ; 17A5  E5
        CALL WRITETRK               ; 17A6  CD5C15
        POP BC                      ; 17A9  C1
        POP BC                      ; 17AA  C1
        POP BC                      ; 17AB  C1
        POP BC                      ; 17AC  C1
        POP BC                      ; 17AD  C1
        LD (V044B),HL               ; 17AE  224B04
        LD HL,(V044B)               ; 17B1  2A4B04
        LD A,H                      ; 17B4  7C
        OR L                        ; 17B5  B5
        JP Z,FB_4                   ; 17B6  CABF17
        LD HL,(FORMATTING)          ; 17B9  2AF903
        CALL C_NOT                  ; 17BC  CDDD2A
FB_4:
        CALL C_BOOL                 ; 17BF  CDC12A
        JP Z,FB_5                   ; 17C2  CAD917
        LD HL,(V2A7D)               ; 17C5  2A7D2A      1Fh: "Formatting target disk while copying"; az első írási hiba után mostantól minden sávot formáz
        PUSH HL                     ; 17C8  E5
        CALL PRTMSG                 ; 17C9  CD5723
        POP BC                      ; 17CC  C1
        CALL NEWLINE                ; 17CD  CDA423
        LD HL,0FFFFh                ; 17D0  21FFFF
        LD (FORMATTING),HL          ; 17D3  22F903
        JP FB_FMT                   ; 17D6  C33317
FB_5:
        LD HL,(V044B)               ; 17D9  2A4B04
        DEC HL                      ; 17DC  2B
        LD A,H                      ; 17DD  7C
        OR L                        ; 17DE  B5
        JP NZ,FB_6                  ; 17DF  C2ED17
        LD HL,0010h                 ; 17E2  211000
        PUSH HL                     ; 17E5  E5
        CALL EXIT                   ; 17E6  CD9220
        POP BC                      ; 17E9  C1
        JP FB_VERIFY                ; 17EA  C30718
FB_6:
        LD HL,(V044B)               ; 17ED  2A4B04
        LD A,H                      ; 17F0  7C
        OR L                        ; 17F1  B5
        JP Z,FB_VERIFY              ; 17F2  CA0718
        LD HL,2                     ; 17F5  210200
        PUSH HL                     ; 17F8  E5
        LD HL,(V0453)               ; 17F9  2A5304
        PUSH HL                     ; 17FC  E5
        LD HL,(V0455)               ; 17FD  2A5504
        PUSH HL                     ; 1800  E5
        CALL TRKERR                 ; 1801  CDD812
        POP BC                      ; 1804  C1
        POP BC                      ; 1805  C1
        POP BC                      ; 1806  C1
FB_VERIFY:
        LD HL,3                     ; 1807  210300
        PUSH HL                     ; 180A  E5
        LD HL,(V0453)               ; 180B  2A5304
        PUSH HL                     ; 180E  E5
        LD HL,(V0455)               ; 180F  2A5504
        PUSH HL                     ; 1812  E5
        LD HL,(V0457)               ; 1813  2A5704
        ADD HL,HL                   ; 1816  29
        LD DE,Q_BUF                 ; 1817  112304
        ADD HL,DE                   ; 181A  19
        CALL LDW                    ; 181B  CD7A2B
        PUSH HL                     ; 181E  E5
        LD HL,0018h                 ; 181F  211800
        ADD HL,SP                   ; 1822  39
        CALL LDW                    ; 1823  CD7A2B
        PUSH HL                     ; 1826  E5
        CALL WRITETRK               ; 1827  CD5C15
        POP BC                      ; 182A  C1
        POP BC                      ; 182B  C1
        POP BC                      ; 182C  C1
        POP BC                      ; 182D  C1
        POP BC                      ; 182E  C1
        LD (V044B),HL               ; 182F  224B04
        LD HL,(V044B)               ; 1832  2A4B04
        DEC HL                      ; 1835  2B
        LD A,H                      ; 1836  7C
        OR L                        ; 1837  B5
        JP NZ,FB_7                  ; 1838  C24618
        LD HL,0010h                 ; 183B  211000
        PUSH HL                     ; 183E  E5
        CALL EXIT                   ; 183F  CD9220
        POP BC                      ; 1842  C1
        JP FB_8                     ; 1843  C36018
FB_7:
        LD HL,(V044B)               ; 1846  2A4B04
        LD A,H                      ; 1849  7C
        OR L                        ; 184A  B5
        JP Z,FB_8                   ; 184B  CA6018
        LD HL,3                     ; 184E  210300
        PUSH HL                     ; 1851  E5
        LD HL,(V0453)               ; 1852  2A5304
        PUSH HL                     ; 1855  E5
        LD HL,(V0455)               ; 1856  2A5504
        PUSH HL                     ; 1859  E5
        CALL TRKERR                 ; 185A  CDD812
        POP BC                      ; 185D  C1
        POP BC                      ; 185E  C1
        POP BC                      ; 185F  C1
FB_8:
        JP FB_INC                   ; 1860  C3DC16
FB_END:
        POP HL                      ; 1863  E1
        LD (V044B),HL               ; 1864  224B04
        POP HL                      ; 1867  E1
        LD (V044D),HL               ; 1868  224D04
        POP HL                      ; 186B  E1
        LD (V044F),HL               ; 186C  224F04
        POP HL                      ; 186F  E1
        LD (V0451),HL               ; 1870  225104
        POP HL                      ; 1873  E1
        LD (V0453),HL               ; 1874  225304
        POP HL                      ; 1877  E1
        LD (V0455),HL               ; 1878  225504
        POP HL                      ; 187B  E1
        LD (V0457),HL               ; 187C  225704
        RET                         ; 187F  C9

;---------------------------------------------------------------------------
; A MÁSOLÁS FŐ CIKLUSA. COPYDISK(célegység, forrásegység)
;---------------------------------------------------------------------------
COPYDISK:
        CALL ALLOCBUF               ; 1880  CDA011
        LD (V0459),HL               ; 1883  225904
        LD HL,(TRACKS)              ; 1886  2A5003      a szükséges lemezcserék száma
        DEC HL                      ; 1889  2B
        EX DE,HL                    ; 188A  EB
        LD HL,(V0459)               ; 188B  2A5904
        CALL C_DIV                  ; 188E  CDC22B
        INC HL                      ; 1891  23
        EX DE,HL                    ; 1892  EB
        LD HL,(SIDES)               ; 1893  2A5403
        CALL C_MUL                  ; 1896  CDA12B
        ADD HL,HL                   ; 1899  29
        LD (V045F),HL               ; 189A  225F04
        LD HL,2                     ; 189D  210200
        ADD HL,SP                   ; 18A0  39
        CALL LDW                    ; 18A1  CD7A2B
        PUSH HL                     ; 18A4  E5
        LD HL,6                     ; 18A5  210600
        ADD HL,SP                   ; 18A8  39
        CALL LDW                    ; 18A9  CD7A2B
        CALL C_EQ                   ; 18AC  CDC92A
        JP Z,CP_1                   ; 18AF  CABB18
        LD HL,(V045F)               ; 18B2  2A5F04      10-nél több lemezcsere?
        LD DE,0Ah                   ; 18B5  110A00
        CALL L2B06                  ; 18B8  CD062B
CP_1:
        CALL C_BOOL                 ; 18BB  CDC12A
        JP Z,CP_2                   ; 18BE  CAC418
        LD HL,(OPT_X)               ; 18C1  2A4401
CP_2:
        CALL C_BOOL                 ; 18C4  CDC12A
        JP Z,CP_3                   ; 18C7  CAE518
        LD HL,(V2A7F)               ; 18CA  2A7F2A      20h: "Warning: this disk copy will take"
        PUSH HL                     ; 18CD  E5
        CALL PRTMSG                 ; 18CE  CD5723
        POP BC                      ; 18D1  C1
        LD HL,(V045F)               ; 18D2  2A5F04
        PUSH HL                     ; 18D5  E5
        CALL PRTNUM                 ; 18D6  CDDA23
        POP BC                      ; 18D9  C1
        LD HL,(V2A81)               ; 18DA  2A812A      21h: "disk changes"
        PUSH HL                     ; 18DD  E5
        CALL PRTMSG                 ; 18DE  CD5723
        POP BC                      ; 18E1  C1
        CALL NEWLINE                ; 18E2  CDA423
CP_3:
        LD HL,0                     ; 18E5  210000
        LD (FORMATTING),HL          ; 18E8  22F903
        LD HL,4                     ; 18EB  210400
        ADD HL,SP                   ; 18EE  39
        CALL LDW                    ; 18EF  CD7A2B
        DEC HL                      ; 18F2  2B
        ADD HL,HL                   ; 18F3  29
        LD DE,UNITMASK              ; 18F4  116B04
        ADD HL,DE                   ; 18F7  19
        CALL LDW                    ; 18F8  CD7A2B
        LD (V0463),HL               ; 18FB  226304
        LD HL,2                     ; 18FE  210200
        ADD HL,SP                   ; 1901  39
        CALL LDW                    ; 1902  CD7A2B
        DEC HL                      ; 1905  2B
        ADD HL,HL                   ; 1906  29
        LD DE,UNITMASK              ; 1907  116B04
        ADD HL,DE                   ; 190A  19
        CALL LDW                    ; 190B  CD7A2B
        LD (V0465),HL               ; 190E  226504
        LD HL,0                     ; 1911  210000
        LD (V0461),HL               ; 1914  226104
        LD HL,0                     ; 1917  210000
        LD (V045B),HL               ; 191A  225B04
        LD HL,0                     ; 191D  210000
        LD (V045D),HL               ; 1920  225D04
        LD HL,0                     ; 1923  210000
        LD (V0469),HL               ; 1926  226904
CP_LOOP:
        CALL CHKBRK                 ; 1929  CD501B
        LD HL,(V0469)               ; 192C  2A6904
        CALL C_NOT                  ; 192F  CDDD2A
        JP Z,CP_4                   ; 1932  CA3819
        LD HL,(ONEDRIVE)            ; 1935  2A4601
CP_4:
        CALL C_BOOL                 ; 1938  CDC12A
        JP Z,CP_READ                ; 193B  CA4719
        CALL ASKSRC                 ; 193E  CDE01A
        LD HL,0FFFFh                ; 1941  21FFFF
        LD (V0469),HL               ; 1944  226904
CP_READ:
        LD HL,(V0461)               ; 1947  2A6104
        ADD HL,HL                   ; 194A  29
        LD DE,Q_TRACK               ; 194B  11FB03
        ADD HL,DE                   ; 194E  19
        PUSH HL                     ; 194F  E5
        LD HL,(V045B)               ; 1950  2A5B04
        CALL STW                    ; 1953  CD7F2B
        LD HL,(V0461)               ; 1956  2A6104
        ADD HL,HL                   ; 1959  29
        LD DE,Q_SIDE                ; 195A  110F04
        ADD HL,DE                   ; 195D  19
        PUSH HL                     ; 195E  E5
        LD HL,(V045D)               ; 195F  2A5D04
        CALL STW                    ; 1962  CD7F2B
        LD HL,(V045B)               ; 1965  2A5B04
        PUSH HL                     ; 1968  E5
        LD HL,(V045D)               ; 1969  2A5D04
        PUSH HL                     ; 196C  E5
        LD HL,(V0461)               ; 196D  2A6104
        ADD HL,HL                   ; 1970  29
        LD DE,Q_BUF                 ; 1971  112304
        ADD HL,DE                   ; 1974  19
        CALL LDW                    ; 1975  CD7A2B
        PUSH HL                     ; 1978  E5
        LD HL,(V0463)               ; 1979  2A6304
        PUSH HL                     ; 197C  E5
        CALL READTRK                ; 197D  CDD313
        POP BC                      ; 1980  C1
        POP BC                      ; 1981  C1
        POP BC                      ; 1982  C1
        POP BC                      ; 1983  C1
        LD (V0467),HL               ; 1984  226704
        LD A,H                      ; 1987  7C
        OR L                        ; 1988  B5
        JP Z,CP_6                   ; 1989  CAB219
        LD HL,(V0467)               ; 198C  2A6704
        DEC HL                      ; 198F  2B
        LD A,H                      ; 1990  7C
        OR L                        ; 1991  B5
        JP NZ,CP_5                  ; 1992  C2A019
        LD HL,0011h                 ; 1995  211100
        PUSH HL                     ; 1998  E5
        CALL EXIT                   ; 1999  CD9220
        POP BC                      ; 199C  C1
        JP CP_6                     ; 199D  C3B219
CP_5:
        LD HL,1                     ; 19A0  210100
        PUSH HL                     ; 19A3  E5
        LD HL,(V045B)               ; 19A4  2A5B04
        PUSH HL                     ; 19A7  E5
        LD HL,(V045D)               ; 19A8  2A5D04
        PUSH HL                     ; 19AB  E5
        CALL TRKERR                 ; 19AC  CDD812
        POP BC                      ; 19AF  C1
        POP BC                      ; 19B0  C1
        POP BC                      ; 19B1  C1
CP_6:
        LD HL,(V0461)               ; 19B2  2A6104      megteltek a pufferek?
        INC HL                      ; 19B5  23
        LD (V0461),HL               ; 19B6  226104
        DEC HL                      ; 19B9  2B
        LD HL,(V0459)               ; 19BA  2A5904
        PUSH HL                     ; 19BD  E5
        LD HL,(V0461)               ; 19BE  2A6104
        CALL C_EQ                   ; 19C1  CDC92A
        JP Z,CP_STEP                ; 19C4  CAEB19
        LD HL,(ONEDRIVE)            ; 19C7  2A4601
        LD A,H                      ; 19CA  7C
        OR L                        ; 19CB  B5
        JP Z,CP_7                   ; 19CC  CAD219
        CALL ASKDST                 ; 19CF  CD181B
CP_7:
        LD HL,0                     ; 19D2  210000
        LD (V0469),HL               ; 19D5  226904
        LD HL,(V0461)               ; 19D8  2A6104
        PUSH HL                     ; 19DB  E5
        LD HL,(V0465)               ; 19DC  2A6504
        PUSH HL                     ; 19DF  E5
        CALL FLUSHBUF               ; 19E0  CDA616
        POP BC                      ; 19E3  C1
        POP BC                      ; 19E4  C1
        LD HL,0                     ; 19E5  210000
        LD (V0461),HL               ; 19E8  226104
CP_STEP:
        LD HL,(SIDES)               ; 19EB  2A5403      következő oldal vagy sáv
        DEC HL                      ; 19EE  2B
        LD A,H                      ; 19EF  7C
        OR L                        ; 19F0  B5
        JP NZ,CP_8                  ; 19F1  C2FF19
        LD HL,(V045B)               ; 19F4  2A5B04
        INC HL                      ; 19F7  23
        LD (V045B),HL               ; 19F8  225B04
        DEC HL                      ; 19FB  2B
        JP CP_10                    ; 19FC  C31E1A
CP_8:
        LD HL,(V045D)               ; 19FF  2A5D04
        LD A,H                      ; 1A02  7C
        OR L                        ; 1A03  B5
        JP NZ,CP_9                  ; 1A04  C2101A
        LD HL,1                     ; 1A07  210100
        LD (V045D),HL               ; 1A0A  225D04
        JP CP_10                    ; 1A0D  C31E1A
CP_9:
        LD HL,(V045B)               ; 1A10  2A5B04
        INC HL                      ; 1A13  23
        LD (V045B),HL               ; 1A14  225B04
        DEC HL                      ; 1A17  2B
        LD HL,0                     ; 1A18  210000
        LD (V045D),HL               ; 1A1B  225D04
CP_10:
        LD HL,(TRACKS)              ; 1A1E  2A5003
        EX DE,HL                    ; 1A21  EB
        LD HL,(V045B)               ; 1A22  2A5B04
        CALL C_LT                   ; 1A25  CD052B
        JP NZ,CP_LOOP               ; 1A28  C22919
        LD HL,(V0461)               ; 1A2B  2A6104
        LD A,H                      ; 1A2E  7C
        OR L                        ; 1A2F  B5
        JP Z,CP_END                 ; 1A30  CA4B1A
        LD HL,(ONEDRIVE)            ; 1A33  2A4601
        LD A,H                      ; 1A36  7C
        OR L                        ; 1A37  B5
        JP Z,CP_11                  ; 1A38  CA3E1A
        CALL ASKDST                 ; 1A3B  CD181B
CP_11:
        LD HL,(V0461)               ; 1A3E  2A6104
        PUSH HL                     ; 1A41  E5
        LD HL,(V0465)               ; 1A42  2A6504
        PUSH HL                     ; 1A45  E5
        CALL FLUSHBUF               ; 1A46  CDA616
        POP BC                      ; 1A49  C1
        POP BC                      ; 1A4A  C1
CP_END:
        RET                         ; 1A4B  C9
V1A4C:
        DB 00h                      ; 1A4C
        DB 00h                      ; 1A4D
V1A4E:
        DB 00h                      ; 1A4E
        DB 00h                      ; 1A4F
V1A50:
        DB 00h                      ; 1A50
        DB 00h                      ; 1A51
V1A52:
        DB 00h                      ; 1A52
        DB 00h                      ; 1A53
V1A54:
        DB 00h                      ; 1A54
        DB 00h                      ; 1A55
V1A56:
        DB 00h                      ; 1A56
        DB 00h                      ; 1A57
V1A58:
        DB 00h                      ; 1A58
        DB 00h                      ; 1A59
V1A5A:
        DB 00h                      ; 1A5A
        DB 00h                      ; 1A5B
V1A5C:
        DB 00h                      ; 1A5C
        DB 00h                      ; 1A5D
V1A5E:
        DB 00h                      ; 1A5E
        DB 00h                      ; 1A5F
V1A60:
        DB 00h                      ; 1A60
        DB 00h                      ; 1A61
V1A62:
        DB 00h                      ; 1A62
        DB 00h                      ; 1A63

;---------------------------------------------------------------------------
; DISKIO-kapcsolók a forráshoz: dupla léptetés (8), előkompenzálás a belső sávokon (4)
;---------------------------------------------------------------------------
SRCFLAGS:
        LD HL,(SRCDBL)              ; 1A64  2A5603
        LD A,H                      ; 1A67  7C
        OR L                        ; 1A68  B5
        JP Z,SG_1                   ; 1A69  CA751A
        LD HL,8                     ; 1A6C  210800
        LD (V1A4C),HL               ; 1A6F  224C1A
        JP SG_2                     ; 1A72  C37B1A
SG_1:
        LD HL,0                     ; 1A75  210000
        LD (V1A4C),HL               ; 1A78  224C1A
SG_2:
        LD HL,(TRACKS)              ; 1A7B  2A5003
        EX DE,HL                    ; 1A7E  EB
        LD HL,2                     ; 1A7F  210200
        CALL C_DIV                  ; 1A82  CDC22B
        PUSH HL                     ; 1A85  E5
        LD HL,4                     ; 1A86  210400
        ADD HL,SP                   ; 1A89  39
        CALL LDW                    ; 1A8A  CD7A2B
        POP DE                      ; 1A8D  D1
        CALL L2B06                  ; 1A8E  CD062B
        JP Z,SG_3                   ; 1A91  CA9E1A
        LD HL,(V1A4C)               ; 1A94  2A4C1A
        LD A,L                      ; 1A97  7D
        OR 4                        ; 1A98  F604
        LD L,A                      ; 1A9A  6F
        LD (V1A4C),HL               ; 1A9B  224C1A
SG_3:
        LD HL,(V1A4C)               ; 1A9E  2A4C1A
        RET                         ; 1AA1  C9

;---------------------------------------------------------------------------
; DISKIO-kapcsolók a célhoz
;---------------------------------------------------------------------------
DSTFLAGS:
        LD HL,(DSTDBL)              ; 1AA2  2A5803
        LD A,H                      ; 1AA5  7C
        OR L                        ; 1AA6  B5
        JP Z,DG_1                   ; 1AA7  CAB31A
        LD HL,8                     ; 1AAA  210800
        LD (V1A4E),HL               ; 1AAD  224E1A
        JP DG_2                     ; 1AB0  C3B91A
DG_1:
        LD HL,0                     ; 1AB3  210000
        LD (V1A4E),HL               ; 1AB6  224E1A
DG_2:
        LD HL,(TRACKS)              ; 1AB9  2A5003
        EX DE,HL                    ; 1ABC  EB
        LD HL,2                     ; 1ABD  210200
        CALL C_DIV                  ; 1AC0  CDC22B
        PUSH HL                     ; 1AC3  E5
        LD HL,4                     ; 1AC4  210400
        ADD HL,SP                   ; 1AC7  39
        CALL LDW                    ; 1AC8  CD7A2B
        POP DE                      ; 1ACB  D1
        CALL L2B06                  ; 1ACC  CD062B
        JP Z,DG_3                   ; 1ACF  CADC1A
        LD HL,(V1A4E)               ; 1AD2  2A4E1A
        LD A,L                      ; 1AD5  7D
        OR 4                        ; 1AD6  F604
        LD L,A                      ; 1AD8  6F
        LD (V1A4E),HL               ; 1AD9  224E1A
DG_3:
        LD HL,(V1A4E)               ; 1ADC  2A4E1A
        RET                         ; 1ADF  C9

;---------------------------------------------------------------------------
; "Insert source disk in drive X:"
;---------------------------------------------------------------------------
ASKSRC:
        CALL NEWLINE                ; 1AE0  CDA423
        LD HL,(V2A83)               ; 1AE3  2A832A      22h: "Insert source disk in drive"
        PUSH HL                     ; 1AE6  E5
        CALL PRTMSG                 ; 1AE7  CD5723
        POP BC                      ; 1AEA  C1
        LD HL,(SRCDRV)              ; 1AEB  2A3E01
        DEC HL                      ; 1AEE  2B
        LD DE,0041h                 ; 1AEF  114100
        ADD HL,DE                   ; 1AF2  19
        PUSH HL                     ; 1AF3  E5
        CALL PUTCH                  ; 1AF4  CD9A23
        POP BC                      ; 1AF7  C1
        LD HL,003Ah                 ; 1AF8  213A00
        PUSH HL                     ; 1AFB  E5
        CALL PUTCH                  ; 1AFC  CD9A23
        POP BC                      ; 1AFF  C1
        CALL NEWLINE                ; 1B00  CDA423
AS_1:
        LD HL,(V2A85)               ; 1B03  2A852A      24h: "Press RETURN to continue..."
        PUSH HL                     ; 1B06  E5
        CALL PRTMSG                 ; 1B07  CD5723
        POP BC                      ; 1B0A  C1
        CALL GETCH                  ; 1B0B  CD7223
        LD DE,0FFF3h                ; 1B0E  11F3FF
        ADD HL,DE                   ; 1B11  19
        LD A,H                      ; 1B12  7C
        OR L                        ; 1B13  B5
        JP NZ,AS_1                  ; 1B14  C2031B
        RET                         ; 1B17  C9

;---------------------------------------------------------------------------
; "Insert target disk in drive X:"
;---------------------------------------------------------------------------
ASKDST:
        CALL NEWLINE                ; 1B18  CDA423
        LD HL,(V2A87)               ; 1B1B  2A872A      23h: "Insert target disk in drive"
        PUSH HL                     ; 1B1E  E5
        CALL PRTMSG                 ; 1B1F  CD5723
        POP BC                      ; 1B22  C1
        LD HL,(DSTDRV)              ; 1B23  2A4001
        DEC HL                      ; 1B26  2B
        LD DE,0041h                 ; 1B27  114100
        ADD HL,DE                   ; 1B2A  19
        PUSH HL                     ; 1B2B  E5
        CALL PUTCH                  ; 1B2C  CD9A23
        POP BC                      ; 1B2F  C1
        LD HL,003Ah                 ; 1B30  213A00
        PUSH HL                     ; 1B33  E5
        CALL PUTCH                  ; 1B34  CD9A23
        POP BC                      ; 1B37  C1
        CALL NEWLINE                ; 1B38  CDA423
AT_1:
        LD HL,(V2A85)               ; 1B3B  2A852A      24h: "Press RETURN to continue..."
        PUSH HL                     ; 1B3E  E5
        CALL PRTMSG                 ; 1B3F  CD5723
        POP BC                      ; 1B42  C1
        CALL GETCH                  ; 1B43  CD7223
        LD DE,0FFF3h                ; 1B46  11F3FF
        ADD HL,DE                   ; 1B49  19
        LD A,H                      ; 1B4A  7C
        OR L                        ; 1B4B  B5
        JP NZ,AT_1                  ; 1B4C  C23B1B
        RET                         ; 1B4F  C9

;---------------------------------------------------------------------------
; Konzolállapot lekérdezése, hogy a CTRL-C megszakíthassa a másolást
;---------------------------------------------------------------------------
CHKBRK:
        LD C,0Bh                    ; 1B50  0E0B        BDOS 0Bh: konzolállapot
        JP BDOS                     ; 1B52  C30500
        DB 0C9h                     ; 1B55

;---------------------------------------------------------------------------
; Az aktuális meghajtó száma
;---------------------------------------------------------------------------
CURDRV:
        LD C,19h                    ; 1B56  0E19        BDOS 19h: aktuális meghajtó
        CALL BDOS                   ; 1B58  CD0500
        LD L,A                      ; 1B5B  6F
        INC L                       ; 1B5C  2C
        LD H,0                      ; 1B5D  2600
        RET                         ; 1B5F  C9
        DB 0C9h                     ; 1B60

;---------------------------------------------------------------------------
; LOGIKAI MEGHAJTÓ -> AKTUÁLIS EGYSÉG (ASSIGN és MAPDISK szerint); 0, ha érvénytelen
;---------------------------------------------------------------------------
TOUNIT:
        LD HL,2                     ; 1B61  210200
        ADD HL,SP                   ; 1B64  39
        CALL LDW                    ; 1B65  CD7A2B
        LD B,L                      ; 1B68  45
        LD A,16h                    ; 1B69  3E16        FISH 16h: logikai meghajtó -> aktuális egység
        CALL DOFISH                 ; 1B6B  CDDF21
        LD L,C                      ; 1B6E  69
        LD H,0                      ; 1B6F  2600
        RET Z                       ; 1B71  C8
        LD L,H                      ; 1B72  6C
        RET                         ; 1B73  C9
        DB 0C9h                     ; 1B74

;---------------------------------------------------------------------------
; LEMEZMŰVELET LEGFELJEBB HÁROM PRÓBÁLKOZÁSSAL
; DISKRETRY(puffer, szektorszám, kapcsolók, első szektor, sáv, oldal, egység, parancs)
;---------------------------------------------------------------------------
DISKRETRY:
        LD HL,(V1A52)               ; 1B75  2A521A
        PUSH HL                     ; 1B78  E5
        LD HL,(V1A50)               ; 1B79  2A501A
        PUSH HL                     ; 1B7C  E5
        LD HL,3                     ; 1B7D  210300
        LD (V1A52),HL               ; 1B80  22521A
DR_1:
        LD HL,(V1A52)               ; 1B83  2A521A
        DEC HL                      ; 1B86  2B
        DEC HL                      ; 1B87  2B
        DEC HL                      ; 1B88  2B
        LD A,H                      ; 1B89  7C
        OR L                        ; 1B8A  B5
        JP Z,DR_2                   ; 1B8B  CABC1B
        LD HL,0                     ; 1B8E  210000      az utolsó próbálkozás előtt a meghajtó alaphelyzetbe állítása
        PUSH HL                     ; 1B91  E5
        LD HL,0014h                 ; 1B92  211400
        ADD HL,SP                   ; 1B95  39
        CALL LDW                    ; 1B96  CD7A2B
        PUSH HL                     ; 1B99  E5
        LD HL,0                     ; 1B9A  210000
        PUSH HL                     ; 1B9D  E5
        LD HL,0                     ; 1B9E  210000
        PUSH HL                     ; 1BA1  E5
        LD HL,0                     ; 1BA2  210000
        PUSH HL                     ; 1BA5  E5
        LD HL,0                     ; 1BA6  210000
        PUSH HL                     ; 1BA9  E5
        LD HL,0                     ; 1BAA  210000
        PUSH HL                     ; 1BAD  E5
        LD HL,0                     ; 1BAE  210000
        PUSH HL                     ; 1BB1  E5
        CALL DISKC                  ; 1BB2  CDFD22      DISKIO 0: reset
        EX DE,HL                    ; 1BB5  EB
        LD HL,0010h                 ; 1BB6  211000
        ADD HL,SP                   ; 1BB9  39
        LD SP,HL                    ; 1BBA  F9
        EX DE,HL                    ; 1BBB  EB
DR_2:
        LD HL,0014h                 ; 1BBC  211400
        ADD HL,SP                   ; 1BBF  39
        CALL LDW                    ; 1BC0  CD7A2B
        PUSH HL                     ; 1BC3  E5
        LD HL,0014h                 ; 1BC4  211400
        ADD HL,SP                   ; 1BC7  39
        CALL LDW                    ; 1BC8  CD7A2B
        PUSH HL                     ; 1BCB  E5
        LD HL,0014h                 ; 1BCC  211400
        ADD HL,SP                   ; 1BCF  39
        CALL LDW                    ; 1BD0  CD7A2B
        PUSH HL                     ; 1BD3  E5
        LD HL,0014h                 ; 1BD4  211400
        ADD HL,SP                   ; 1BD7  39
        CALL LDW                    ; 1BD8  CD7A2B
        PUSH HL                     ; 1BDB  E5
        LD HL,0014h                 ; 1BDC  211400
        ADD HL,SP                   ; 1BDF  39
        CALL LDW                    ; 1BE0  CD7A2B
        PUSH HL                     ; 1BE3  E5
        LD HL,0014h                 ; 1BE4  211400
        ADD HL,SP                   ; 1BE7  39
        CALL LDW                    ; 1BE8  CD7A2B
        PUSH HL                     ; 1BEB  E5
        LD HL,0014h                 ; 1BEC  211400
        ADD HL,SP                   ; 1BEF  39
        CALL LDW                    ; 1BF0  CD7A2B
        PUSH HL                     ; 1BF3  E5
        LD HL,0014h                 ; 1BF4  211400
        ADD HL,SP                   ; 1BF7  39
        CALL LDW                    ; 1BF8  CD7A2B
        PUSH HL                     ; 1BFB  E5
        CALL DISKC                  ; 1BFC  CDFD22
        EX DE,HL                    ; 1BFF  EB
        LD HL,0010h                 ; 1C00  211000
        ADD HL,SP                   ; 1C03  39
        LD SP,HL                    ; 1C04  F9
        EX DE,HL                    ; 1C05  EB
        LD (V1A50),HL               ; 1C06  22501A
        LD HL,(V1A52)               ; 1C09  2A521A
        DEC HL                      ; 1C0C  2B
        LD (V1A52),HL               ; 1C0D  22521A
        INC HL                      ; 1C10  23
        LD HL,(V1A50)               ; 1C11  2A501A
        PUSH HL                     ; 1C14  E5
        CALL RETRYABLE              ; 1C15  CD3B1C
        POP BC                      ; 1C18  C1
        LD A,H                      ; 1C19  7C
        OR L                        ; 1C1A  B5
        JP Z,DR_3                   ; 1C1B  CA271C
        LD HL,(V1A52)               ; 1C1E  2A521A
        LD DE,0                     ; 1C21  110000
        CALL L2B06                  ; 1C24  CD062B
DR_3:
        CALL C_BOOL                 ; 1C27  CDC12A
        JP NZ,DR_1                  ; 1C2A  C2831B
        LD HL,(V1A50)               ; 1C2D  2A501A
        EX DE,HL                    ; 1C30  EB
        POP HL                      ; 1C31  E1
        LD (V1A50),HL               ; 1C32  22501A
        POP HL                      ; 1C35  E1
        LD (V1A52),HL               ; 1C36  22521A
        EX DE,HL                    ; 1C39  EB
        RET                         ; 1C3A  C9

;---------------------------------------------------------------------------
; Ismételhető hiba-e (CRC, adatvesztés, szektor nem található)
;---------------------------------------------------------------------------
RETRYABLE:
        LD HL,2                     ; 1C3B  210200
        ADD HL,SP                   ; 1C3E  39
        CALL LDW                    ; 1C3F  CD7A2B
        LD DE,0FFF8h                ; 1C42  11F8FF
        ADD HL,DE                   ; 1C45  19
        CALL C_NOT                  ; 1C46  CDDD2A
        JP NZ,RE_1                  ; 1C49  C25A1C
        LD HL,2                     ; 1C4C  210200
        ADD HL,SP                   ; 1C4F  39
        CALL LDW                    ; 1C50  CD7A2B
        LD DE,0FFFCh                ; 1C53  11FCFF
        ADD HL,DE                   ; 1C56  19
        CALL C_NOT                  ; 1C57  CDDD2A
RE_1:
        CALL C_BOOL                 ; 1C5A  CDC12A
        JP NZ,RE_2                  ; 1C5D  C26E1C
        LD HL,2                     ; 1C60  210200
        ADD HL,SP                   ; 1C63  39
        CALL LDW                    ; 1C64  CD7A2B
        LD DE,0FFF0h                ; 1C67  11F0FF
        ADD HL,DE                   ; 1C6A  19
        CALL C_NOT                  ; 1C6B  CDDD2A
RE_2:
        CALL C_BOOL                 ; 1C6E  CDC12A
        JP NZ,RE_3                  ; 1C71  C2821C
        LD HL,2                     ; 1C74  210200
        ADD HL,SP                   ; 1C77  39
        CALL LDW                    ; 1C78  CD7A2B
        LD DE,0FFE0h                ; 1C7B  11E0FF
        ADD HL,DE                   ; 1C7E  19
        CALL C_NOT                  ; 1C7F  CDDD2A
RE_3:
        CALL C_BOOL                 ; 1C82  CDC12A
        RET                         ; 1C85  C9

;---------------------------------------------------------------------------
; Minden puffer kiírása és érvénytelenítése
;---------------------------------------------------------------------------
FLUSHALL:
        LD A,0Eh                    ; 1C86  3E0E        FISH 0Eh: pufferek kiírása
        LD BC,0FFFFh                ; 1C88  01FFFF
        CALL DOFISH                 ; 1C8B  CDDF21
        LD L,A                      ; 1C8E  6F
        LD H,0                      ; 1C8F  2600
        RET                         ; 1C91  C9
        DB 0C9h                     ; 1C92

;---------------------------------------------------------------------------
; KÖTETNÉV BEOLVASÁSA a célról; saját hibakezelővel, hogy a formázatlan lemez ne állítsa meg a programot
;---------------------------------------------------------------------------
GETVOL:
        LD DE,DISKERR               ; 1C93  11E81C
        LD C,83h                    ; 1C96  0E83        BDOS 83h: lemezhiba-szubrutin
        CALL BDOS                   ; 1C98  CD0500
        POP IX                      ; 1C9B  DDE1
        POP BC                      ; 1C9D  C1
        POP HL                      ; 1C9E  E1
        PUSH HL                     ; 1C9F  E5
        PUSH BC                     ; 1CA0  C5
        PUSH IX                     ; 1CA1  DDE5
        PUSH HL                     ; 1CA3  E5
        PUSH HL                     ; 1CA4  E5
        LD DE,0030h                 ; 1CA5  113000
        ADD HL,DE                   ; 1CA8  19
        LD D,H                      ; 1CA9  54
        LD E,L                      ; 1CAA  5D
        PUSH DE                     ; 1CAB  D5
        LD (HL),0FFh                ; 1CAC  36FF
        LD B,5                      ; 1CAE  0605
GV_1:
        INC HL                      ; 1CB0  23
        LD (HL),0                   ; 1CB1  3600
        DJNZ GV_1                   ; 1CB3  10FB
        INC HL                      ; 1CB5  23
        LD (HL),8                   ; 1CB6  3608
        INC HL                      ; 1CB8  23
        LD (HL),C                   ; 1CB9  71
        POP DE                      ; 1CBA  D1
        LD HL,0030h                 ; 1CBB  213000
        ADD HL,DE                   ; 1CBE  19
        LD (HL),0                   ; 1CBF  3600
        POP BC                      ; 1CC1  C1
        LD A,4                      ; 1CC2  3E04        FISH 04h: első keresése
        CALL DOFISH                 ; 1CC4  CDDF21
        POP HL                      ; 1CC7  E1
        JR Z,GV_FOUND               ; 1CC8  280E
        CP 0A1h                     ; 1CCA  FEA1
        JR Z,GV_NONE                ; 1CCC  2804
        LD L,A                      ; 1CCE  6F
        LD H,0                      ; 1CCF  2600
        RET                         ; 1CD1  C9
GV_NONE:
        LD (HL),0                   ; 1CD2  3600
        LD HL,0                     ; 1CD4  210000
        RET                         ; 1CD7  C9
GV_FOUND:
        EX DE,HL                    ; 1CD8  EB
        LD HL,8                     ; 1CD9  210800
        ADD HL,BC                   ; 1CDC  09
        LD BC,0Bh                   ; 1CDD  010B00
        LDIR                        ; 1CE0  EDB0
        XOR A                       ; 1CE2  AF
        LD (DE),A                   ; 1CE3  12
        LD HL,0                     ; 1CE4  210000
        RET                         ; 1CE7  C9

;---------------------------------------------------------------------------
; LEMEZHIBA-SZUBRUTIN (BDOS 83h): 0B2h-nál (.WDRV, MAPDISK-lemezcsere) ismétlés, más hibánál megszakítás
;---------------------------------------------------------------------------
DISKERR:
        CP 0B2h                     ; 1CE8  FEB2
        LD A,2                      ; 1CEA  3E02
        RET Z                       ; 1CEC  C8
        LD A,1                      ; 1CED  3E01
        RET                         ; 1CEF  C9
        DB 0C9h                     ; 1CF0

;---------------------------------------------------------------------------
; n darab azonos bájt a formázósablonba. PUTN(bájt, n)
;---------------------------------------------------------------------------
PUTN:
        LD HL,1                     ; 1CF1  210100
        LD (V1A56),HL               ; 1CF4  22561A
PU_1:
        LD HL,4                     ; 1CF7  210400
        ADD HL,SP                   ; 1CFA  39
        CALL LDW                    ; 1CFB  CD7A2B
        EX DE,HL                    ; 1CFE  EB
        LD HL,(V1A56)               ; 1CFF  2A561A
        CALL C_LE                   ; 1D02  CDF52A
        JP Z,PU_END                 ; 1D05  CA2B1D
        JP PU_3                     ; 1D08  C3151D
PU_2:
        LD HL,(V1A56)               ; 1D0B  2A561A
        INC HL                      ; 1D0E  23
        LD (V1A56),HL               ; 1D0F  22561A
        JP PU_1                     ; 1D12  C3F71C
PU_3:
        LD HL,(V1A54)               ; 1D15  2A541A
        INC HL                      ; 1D18  23
        LD (V1A54),HL               ; 1D19  22541A
        DEC HL                      ; 1D1C  2B
        PUSH HL                     ; 1D1D  E5
        LD HL,4                     ; 1D1E  210400
        ADD HL,SP                   ; 1D21  39
        CALL LDW                    ; 1D22  CD7A2B
        POP DE                      ; 1D25  D1
        LD A,L                      ; 1D26  7D
        LD (DE),A                   ; 1D27  12
        JP PU_2                     ; 1D28  C30B1D
PU_END:
        RET                         ; 1D2B  C9

;---------------------------------------------------------------------------
; A FORMÁZÓSABLON ÖSSZEÁLLÍTÁSA (IBM System 34, MFM)
; Mindig 9 darab, 512 bájtos, E5h-val töltött szektort készít. F5h, F6h és F7h a WD1793 vezérlőbájtjai.
;---------------------------------------------------------------------------
MKTRACK:
        LD HL,(FMTBUF)              ; 1D2C  2A4E01
        LD (V1A54),HL               ; 1D2F  22541A
        LD HL,003Ch                 ; 1D32  213C00
        PUSH HL                     ; 1D35  E5
        LD HL,004Eh                 ; 1D36  214E00
        PUSH HL                     ; 1D39  E5
        CALL PUTN                   ; 1D3A  CDF11C
        POP BC                      ; 1D3D  C1
        POP BC                      ; 1D3E  C1
        LD HL,0Ch                   ; 1D3F  210C00
        PUSH HL                     ; 1D42  E5
        LD HL,0                     ; 1D43  210000
        PUSH HL                     ; 1D46  E5
        CALL PUTN                   ; 1D47  CDF11C
        POP BC                      ; 1D4A  C1
        POP BC                      ; 1D4B  C1
        LD HL,3                     ; 1D4C  210300
        PUSH HL                     ; 1D4F  E5
        LD HL,00F6h                 ; 1D50  21F600
        PUSH HL                     ; 1D53  E5
        CALL PUTN                   ; 1D54  CDF11C
        POP BC                      ; 1D57  C1
        POP BC                      ; 1D58  C1
        LD HL,1                     ; 1D59  210100
        PUSH HL                     ; 1D5C  E5
        LD HL,00FCh                 ; 1D5D  21FC00
        PUSH HL                     ; 1D60  E5
        CALL PUTN                   ; 1D61  CDF11C
        POP BC                      ; 1D64  C1
        POP BC                      ; 1D65  C1
        LD HL,003Ch                 ; 1D66  213C00
        PUSH HL                     ; 1D69  E5
        LD HL,004Eh                 ; 1D6A  214E00
        PUSH HL                     ; 1D6D  E5
        CALL PUTN                   ; 1D6E  CDF11C
        POP BC                      ; 1D71  C1
        POP BC                      ; 1D72  C1
        LD HL,1                     ; 1D73  210100
        LD (V1A58),HL               ; 1D76  22581A
MK_1:
        LD HL,(V1A58)               ; 1D79  2A581A
        LD DE,7FF6h                 ; 1D7C  11F67F
        CALL C_CMPK                 ; 1D7F  CD222B
        JP C,MK_8                   ; 1D82  DA641E
        JP MK_3                     ; 1D85  C3921D
MK_2:
        LD HL,(V1A58)               ; 1D88  2A581A
        INC HL                      ; 1D8B  23
        LD (V1A58),HL               ; 1D8C  22581A
        JP MK_1                     ; 1D8F  C3791D
MK_3:
        LD HL,0Ch                   ; 1D92  210C00      szektorfej: FEh, sáv, oldal, szektor, 2 (= 512 bájt)
        PUSH HL                     ; 1D95  E5
        LD HL,0                     ; 1D96  210000
        PUSH HL                     ; 1D99  E5
        CALL PUTN                   ; 1D9A  CDF11C
        POP BC                      ; 1D9D  C1
        POP BC                      ; 1D9E  C1
        LD HL,3                     ; 1D9F  210300
        PUSH HL                     ; 1DA2  E5
        LD HL,00F5h                 ; 1DA3  21F500
        PUSH HL                     ; 1DA6  E5
        CALL PUTN                   ; 1DA7  CDF11C
        POP BC                      ; 1DAA  C1
        POP BC                      ; 1DAB  C1
        LD HL,(V1A54)               ; 1DAC  2A541A
        INC HL                      ; 1DAF  23
        LD (V1A54),HL               ; 1DB0  22541A
        DEC HL                      ; 1DB3  2B
        LD (HL),0FEh                ; 1DB4  36FE
        LD HL,(V1A54)               ; 1DB6  2A541A
        INC HL                      ; 1DB9  23
        LD (V1A54),HL               ; 1DBA  22541A
        DEC HL                      ; 1DBD  2B
        LD (HL),0                   ; 1DBE  3600
        LD HL,(V1A54)               ; 1DC0  2A541A
        INC HL                      ; 1DC3  23
        LD (V1A54),HL               ; 1DC4  22541A
        DEC HL                      ; 1DC7  2B
        LD (HL),0                   ; 1DC8  3600
        LD HL,(V1A54)               ; 1DCA  2A541A
        INC HL                      ; 1DCD  23
        LD (V1A54),HL               ; 1DCE  22541A
        DEC HL                      ; 1DD1  2B
        PUSH HL                     ; 1DD2  E5
        LD HL,(V1A58)               ; 1DD3  2A581A
        POP DE                      ; 1DD6  D1
        LD A,L                      ; 1DD7  7D
        LD (DE),A                   ; 1DD8  12
        LD HL,(V1A54)               ; 1DD9  2A541A
        INC HL                      ; 1DDC  23
        LD (V1A54),HL               ; 1DDD  22541A
        DEC HL                      ; 1DE0  2B
        LD (HL),2                   ; 1DE1  3602
        LD HL,(V1A54)               ; 1DE3  2A541A
        INC HL                      ; 1DE6  23
        LD (V1A54),HL               ; 1DE7  22541A
        DEC HL                      ; 1DEA  2B
        LD (HL),0F7h                ; 1DEB  36F7
        LD HL,0016h                 ; 1DED  211600
        PUSH HL                     ; 1DF0  E5
        LD HL,004Eh                 ; 1DF1  214E00
        PUSH HL                     ; 1DF4  E5
        CALL PUTN                   ; 1DF5  CDF11C
        POP BC                      ; 1DF8  C1
        POP BC                      ; 1DF9  C1
        LD HL,0Ch                   ; 1DFA  210C00
        PUSH HL                     ; 1DFD  E5
        LD HL,0                     ; 1DFE  210000
        PUSH HL                     ; 1E01  E5
        CALL PUTN                   ; 1E02  CDF11C
        POP BC                      ; 1E05  C1
        POP BC                      ; 1E06  C1
        LD HL,3                     ; 1E07  210300
        PUSH HL                     ; 1E0A  E5
        LD HL,00F5h                 ; 1E0B  21F500
        PUSH HL                     ; 1E0E  E5
        CALL PUTN                   ; 1E0F  CDF11C
        POP BC                      ; 1E12  C1
        POP BC                      ; 1E13  C1
        LD HL,(V1A54)               ; 1E14  2A541A
        INC HL                      ; 1E17  23
        LD (V1A54),HL               ; 1E18  22541A
        DEC HL                      ; 1E1B  2B
        LD (HL),0FBh                ; 1E1C  36FB
        LD HL,1                     ; 1E1E  210100
        LD (V1A5A),HL               ; 1E21  225A1A
MK_4:
        LD HL,(V1A5A)               ; 1E24  2A5A1A
        LD DE,7DFFh                 ; 1E27  11FF7D
        CALL C_CMPK                 ; 1E2A  CD222B
        JP C,MK_7                   ; 1E2D  DA4A1E
        JP MK_6                     ; 1E30  C33D1E
MK_5:
        LD HL,(V1A5A)               ; 1E33  2A5A1A
        INC HL                      ; 1E36  23
        LD (V1A5A),HL               ; 1E37  225A1A
        JP MK_4                     ; 1E3A  C3241E
MK_6:
        LD HL,(V1A54)               ; 1E3D  2A541A
        INC HL                      ; 1E40  23
        LD (V1A54),HL               ; 1E41  22541A
        DEC HL                      ; 1E44  2B
        LD (HL),0E5h                ; 1E45  36E5
        JP MK_5                     ; 1E47  C3331E
MK_7:
        LD HL,(V1A54)               ; 1E4A  2A541A
        INC HL                      ; 1E4D  23
        LD (V1A54),HL               ; 1E4E  22541A
        DEC HL                      ; 1E51  2B
        LD (HL),0F7h                ; 1E52  36F7
        LD HL,0054h                 ; 1E54  215400
        PUSH HL                     ; 1E57  E5
        LD HL,004Eh                 ; 1E58  214E00
        PUSH HL                     ; 1E5B  E5
        CALL PUTN                   ; 1E5C  CDF11C
        POP BC                      ; 1E5F  C1
        POP BC                      ; 1E60  C1
        JP MK_2                     ; 1E61  C3881D
MK_8:
        LD HL,(FMTBUF)              ; 1E64  2A4E01      a sáv végéig 4Eh
        LD DE,1964h                 ; 1E67  116419
        ADD HL,DE                   ; 1E6A  19
        LD (V1A5C),HL               ; 1E6B  225C1A
MK_9:
        LD HL,(V1A5C)               ; 1E6E  2A5C1A
        EX DE,HL                    ; 1E71  EB
        LD HL,(V1A54)               ; 1E72  2A541A
        CALL C_ULT                  ; 1E75  CD3A2B
        JP Z,MK_END                 ; 1E78  CA881E
        LD HL,(V1A54)               ; 1E7B  2A541A
        INC HL                      ; 1E7E  23
        LD (V1A54),HL               ; 1E7F  22541A
        DEC HL                      ; 1E82  2B
        LD (HL),4Eh                 ; 1E83  364E
        JP MK_9                     ; 1E85  C36E1E
MK_END:
        RET                         ; 1E88  C9

;---------------------------------------------------------------------------
; A sáv és az oldal számának beírása mind a kilenc szektorfejbe. SETTRK(oldal, sáv)
;---------------------------------------------------------------------------
SETTRK:
        LD HL,(FMTBUF)              ; 1E89  2A4E01
        LD (V1A5E),HL               ; 1E8C  225E1A
        LD HL,(V1A5E)               ; 1E8F  2A5E1A
        LD DE,0088h                 ; 1E92  118800
        ADD HL,DE                   ; 1E95  19
        LD (V1A5E),HL               ; 1E96  225E1A
        LD HL,1                     ; 1E99  210100
        LD (V1A60),HL               ; 1E9C  22601A
ST_1:
        LD HL,(V1A60)               ; 1E9F  2A601A
        LD DE,7FF6h                 ; 1EA2  11F67F
        CALL C_CMPK                 ; 1EA5  CD222B
        JP C,ST_END                 ; 1EA8  DAF51E
        JP ST_3                     ; 1EAB  C3B81E
ST_2:
        LD HL,(V1A60)               ; 1EAE  2A601A
        INC HL                      ; 1EB1  23
        LD (V1A60),HL               ; 1EB2  22601A
        JP ST_1                     ; 1EB5  C39F1E
ST_3:
        LD HL,(V1A5E)               ; 1EB8  2A5E1A
        LD DE,0010h                 ; 1EBB  111000
        ADD HL,DE                   ; 1EBE  19
        LD (V1A5E),HL               ; 1EBF  225E1A
        LD HL,(V1A5E)               ; 1EC2  2A5E1A
        INC HL                      ; 1EC5  23
        LD (V1A5E),HL               ; 1EC6  225E1A
        DEC HL                      ; 1EC9  2B
        PUSH HL                     ; 1ECA  E5
        LD HL,6                     ; 1ECB  210600
        ADD HL,SP                   ; 1ECE  39
        CALL LDW                    ; 1ECF  CD7A2B
        POP DE                      ; 1ED2  D1
        LD A,L                      ; 1ED3  7D
        LD (DE),A                   ; 1ED4  12
        LD HL,(V1A5E)               ; 1ED5  2A5E1A
        INC HL                      ; 1ED8  23
        LD (V1A5E),HL               ; 1ED9  225E1A
        DEC HL                      ; 1EDC  2B
        PUSH HL                     ; 1EDD  E5
        LD HL,4                     ; 1EDE  210400
        ADD HL,SP                   ; 1EE1  39
        CALL LDW                    ; 1EE2  CD7A2B
        POP DE                      ; 1EE5  D1
        LD A,L                      ; 1EE6  7D
        LD (DE),A                   ; 1EE7  12
        LD HL,(V1A5E)               ; 1EE8  2A5E1A
        LD DE,027Eh                 ; 1EEB  117E02
        ADD HL,DE                   ; 1EEE  19
        LD (V1A5E),HL               ; 1EEF  225E1A
        JP ST_2                     ; 1EF2  C3AE1E
ST_END:
        RET                         ; 1EF5  C9

;---------------------------------------------------------------------------
; EGY SÁV FORMÁZÁSA (DISKIO 4). FMTTRK(oldal, sáv, egység)
;---------------------------------------------------------------------------
FMTTRK:
        LD HL,(V1A62)               ; 1EF6  2A621A
        PUSH HL                     ; 1EF9  E5
        LD HL,6                     ; 1EFA  210600
        ADD HL,SP                   ; 1EFD  39
        CALL LDW                    ; 1EFE  CD7A2B
        PUSH HL                     ; 1F01  E5
        LD HL,6                     ; 1F02  210600
        ADD HL,SP                   ; 1F05  39
        CALL LDW                    ; 1F06  CD7A2B
        PUSH HL                     ; 1F09  E5
        CALL SETTRK                 ; 1F0A  CD891E
        POP BC                      ; 1F0D  C1
        POP BC                      ; 1F0E  C1
        LD HL,4                     ; 1F0F  210400
        PUSH HL                     ; 1F12  E5
        LD HL,0Ah                   ; 1F13  210A00
        ADD HL,SP                   ; 1F16  39
        CALL LDW                    ; 1F17  CD7A2B
        PUSH HL                     ; 1F1A  E5
        LD HL,8                     ; 1F1B  210800
        ADD HL,SP                   ; 1F1E  39
        CALL LDW                    ; 1F1F  CD7A2B
        PUSH HL                     ; 1F22  E5
        LD HL,0Ch                   ; 1F23  210C00
        ADD HL,SP                   ; 1F26  39
        CALL LDW                    ; 1F27  CD7A2B
        PUSH HL                     ; 1F2A  E5
        LD HL,0                     ; 1F2B  210000
        PUSH HL                     ; 1F2E  E5
        LD HL,0010h                 ; 1F2F  211000
        ADD HL,SP                   ; 1F32  39
        CALL LDW                    ; 1F33  CD7A2B
        PUSH HL                     ; 1F36  E5
        CALL DSTFLAGS               ; 1F37  CDA21A
        POP BC                      ; 1F3A  C1
        PUSH HL                     ; 1F3B  E5
        LD HL,0                     ; 1F3C  210000
        PUSH HL                     ; 1F3F  E5
        LD HL,(FMTBUF)              ; 1F40  2A4E01
        PUSH HL                     ; 1F43  E5
        CALL DISKC                  ; 1F44  CDFD22
        EX DE,HL                    ; 1F47  EB
        LD HL,0010h                 ; 1F48  211000
        ADD HL,SP                   ; 1F4B  39
        LD SP,HL                    ; 1F4C  F9
        EX DE,HL                    ; 1F4D  EB
        EX DE,HL                    ; 1F4E  EB
        POP HL                      ; 1F4F  E1
        LD (V1A62),HL               ; 1F50  22621A
        EX DE,HL                    ; 1F53  EB
        RET                         ; 1F54  C9

;---------------------------------------------------------------------------
; Az 1. vagy a 2. üzenet (Yy, Nn) betűi közé tartozik-e?
;---------------------------------------------------------------------------
ISYN:
        LD HL,2                     ; 1F55  210200
        ADD HL,SP                   ; 1F58  39
        CALL LDB                    ; 1F59  CD742B
        PUSH HL                     ; 1F5C  E5
        CALL ISYES                  ; 1F5D  CD841F
        POP BC                      ; 1F60  C1
        LD A,H                      ; 1F61  7C
        OR L                        ; 1F62  B5
        JP Z,YN_1                   ; 1F63  CA6A1F
        LD HL,0FFFFh                ; 1F66  21FFFF
        RET                         ; 1F69  C9
YN_1:
        LD A,2                      ; 1F6A  3E02
        CALL FINDMSG                ; 1F6C  CD312A
        POP BC                      ; 1F6F  C1
        POP DE                      ; 1F70  D1
        PUSH DE                     ; 1F71  D5
        PUSH BC                     ; 1F72  C5
YN_2:
        LD A,(HL)                   ; 1F73  7E
        OR A                        ; 1F74  B7
        JR Z,YN_3                   ; 1F75  2808
        CP E                        ; 1F77  BB
        INC HL                      ; 1F78  23
        JR NZ,YN_2                  ; 1F79  20F8
        LD HL,0FFFFh                ; 1F7B  21FFFF
        RET                         ; 1F7E  C9
YN_3:
        LD HL,0                     ; 1F7F  210000
        RET                         ; 1F82  C9
        DB 0C9h                     ; 1F83

;---------------------------------------------------------------------------
; Yy?
;---------------------------------------------------------------------------
ISYES:
        LD A,1                      ; 1F84  3E01
        CALL FINDMSG                ; 1F86  CD312A
        POP BC                      ; 1F89  C1
        POP DE                      ; 1F8A  D1
        PUSH DE                     ; 1F8B  D5
        PUSH BC                     ; 1F8C  C5
YE_1:
        LD A,(HL)                   ; 1F8D  7E
        OR A                        ; 1F8E  B7
        JR Z,YE_2                   ; 1F8F  2808
        CP E                        ; 1F91  BB
        INC HL                      ; 1F92  23
        JR NZ,YE_1                  ; 1F93  20F8
        LD HL,0FFFFh                ; 1F95  21FFFF
        RET                         ; 1F98  C9
YE_2:
        LD HL,0                     ; 1F99  210000
        RET                         ; 1F9C  C9
        DB 0C9h                     ; 1F9D

;---------------------------------------------------------------------------
; 'a' <= c <= 'z'
;---------------------------------------------------------------------------
ISLOWER:
        LD HL,2                     ; 1F9E  210200
        ADD HL,SP                   ; 1FA1  39
        CALL LDB                    ; 1FA2  CD742B
        LD DE,0061h                 ; 1FA5  116100
        CALL C_GE                   ; 1FA8  CDF62A
        JP Z,IL_1                   ; 1FAB  CABB1F
        LD HL,2                     ; 1FAE  210200
        ADD HL,SP                   ; 1FB1  39
        CALL LDB                    ; 1FB2  CD742B
        LD DE,007Ah                 ; 1FB5  117A00
        CALL C_LE                   ; 1FB8  CDF52A
IL_1:
        CALL C_BOOL                 ; 1FBB  CDC12A
        RET                         ; 1FBE  C9

;---------------------------------------------------------------------------
; Nagybetűsítés
;---------------------------------------------------------------------------
TOUPPER:
        LD HL,2                     ; 1FBF  210200
        ADD HL,SP                   ; 1FC2  39
        CALL LDB                    ; 1FC3  CD742B
        LD DE,0041h                 ; 1FC6  114100
        CALL C_GE                   ; 1FC9  CDF62A
        JP Z,L1FDC                  ; 1FCC  CADC1F
        LD HL,2                     ; 1FCF  210200
        ADD HL,SP                   ; 1FD2  39
        CALL LDB                    ; 1FD3  CD742B
        LD DE,005Ah                 ; 1FD6  115A00
        CALL C_LE                   ; 1FD9  CDF52A
L1FDC:
        CALL C_BOOL                 ; 1FDC  CDC12A
        RET                         ; 1FDF  C9

;---------------------------------------------------------------------------
; 1-4 közötti egységszám-e?
;---------------------------------------------------------------------------
VALIDDRV:
        LD HL,2                     ; 1FE0  210200
        ADD HL,SP                   ; 1FE3  39
        CALL LDW                    ; 1FE4  CD7A2B
        LD DE,1                     ; 1FE7  110100
        CALL C_GE                   ; 1FEA  CDF62A
        JP Z,VD_1                   ; 1FED  CAFD1F
        LD HL,2                     ; 1FF0  210200
        ADD HL,SP                   ; 1FF3  39
        CALL LDW                    ; 1FF4  CD7A2B
        LD DE,4                     ; 1FF7  110400
        CALL C_LE                   ; 1FFA  CDF52A
VD_1:
        CALL C_BOOL                 ; 1FFD  CDC12A
        RET                         ; 2000  C9

;---------------------------------------------------------------------------
; 2 hatványa-e?
;---------------------------------------------------------------------------
POWER2:
        LD HL,2                     ; 2001  210200
        ADD HL,SP                   ; 2004  39
        CALL LDW                    ; 2005  CD7A2B
        CALL C_NEG                  ; 2008  CD6C2B
        PUSH HL                     ; 200B  E5
        LD HL,4                     ; 200C  210400
        ADD HL,SP                   ; 200F  39
        CALL LDW                    ; 2010  CD7A2B
        CALL C_OR                   ; 2013  CDB72A
        PUSH HL                     ; 2016  E5
        LD HL,4                     ; 2017  210400
        ADD HL,SP                   ; 201A  39
        CALL LDW                    ; 201B  CD7A2B
        CALL C_EQ                   ; 201E  CDC92A
        RET                         ; 2021  C9

;---------------------------------------------------------------------------
; Nagybetűsítés
;---------------------------------------------------------------------------
TOLOWUP:
        LD HL,2                     ; 2022  210200
        ADD HL,SP                   ; 2025  39
        CALL LDB                    ; 2026  CD742B
        PUSH HL                     ; 2029  E5
        CALL ISLOWER                ; 202A  CD9E1F
        POP BC                      ; 202D  C1
        LD A,H                      ; 202E  7C
        OR L                        ; 202F  B5
        JP Z,TU_1                   ; 2030  CA4520
        LD HL,2                     ; 2033  210200
        ADD HL,SP                   ; 2036  39
        CALL LDB                    ; 2037  CD742B
        LD DE,0FF9Fh                ; 203A  119FFF
        ADD HL,DE                   ; 203D  19
        LD DE,0041h                 ; 203E  114100
        ADD HL,DE                   ; 2041  19
        JP TU_RET                   ; 2042  C34C20
TU_1:
        LD HL,2                     ; 2045  210200
        ADD HL,SP                   ; 2048  39
        CALL LDB                    ; 2049  CD742B
TU_RET:
        RET                         ; 204C  C9

;---------------------------------------------------------------------------
; INRANGE(felső határ, alsó határ, érték)
;---------------------------------------------------------------------------
INRANGE:
        LD HL,4                     ; 204D  210400
        ADD HL,SP                   ; 2050  39
        CALL LDW                    ; 2051  CD7A2B
        PUSH HL                     ; 2054  E5
        LD HL,8                     ; 2055  210800
        ADD HL,SP                   ; 2058  39
        CALL LDW                    ; 2059  CD7A2B
        POP DE                      ; 205C  D1
        CALL C_GE                   ; 205D  CDF62A
        JP Z,IR_1                   ; 2060  CA7620
        LD HL,6                     ; 2063  210600
        ADD HL,SP                   ; 2066  39
        CALL LDW                    ; 2067  CD7A2B
        PUSH HL                     ; 206A  E5
        LD HL,4                     ; 206B  210400
        ADD HL,SP                   ; 206E  39
        CALL LDW                    ; 206F  CD7A2B
        POP DE                      ; 2072  D1
        CALL C_GE                   ; 2073  CDF62A
IR_1:
        CALL C_BOOL                 ; 2076  CDC12A
        RET                         ; 2079  C9

;---------------------------------------------------------------------------
; KILÉPÉS a megadott hibakóddal
;---------------------------------------------------------------------------
DIE1:
        POP IX                      ; 207A  DDE1
        POP HL                      ; 207C  E1
        LD A,L                      ; 207D  7D
        JP DIE                      ; 207E  C3F321
        DB 0C9h                     ; 2081

;---------------------------------------------------------------------------
; Új sor és hibaüzenet
;---------------------------------------------------------------------------
ERRLINE:
        CALL NEWLINE                ; 2082  CDA423
        LD HL,2                     ; 2085  210200
        ADD HL,SP                   ; 2088  39
        CALL LDW                    ; 2089  CD7A2B
        PUSH HL                     ; 208C  E5
        CALL PRTMSG                 ; 208D  CD5723
        POP BC                      ; 2090  C1
        RET                         ; 2091  C9

;---------------------------------------------------------------------------
; HIBÁS KILÉPÉS. EXIT(belső hibaszám): üzenet vagy VT-DOS hibakód, majd kilépés 1Fh kóddal
;---------------------------------------------------------------------------
EXIT:
        LD HL,2                     ; 2092  210200
        ADD HL,SP                   ; 2095  39
        CALL LDW                    ; 2096  CD7A2B
        JP EX_SW                    ; 2099  C37B21
EX_0:
        LD HL,00ABh                 ; 209C  21AB00      0-4: 0ABh (.IDVR) vagy 8Eh (.IPARM)
        PUSH HL                     ; 209F  E5
        CALL DIE1                   ; 20A0  CD7A20
        POP BC                      ; 20A3  C1
        JP EX_END                   ; 20A4  C3D021
EX_1:
        LD HL,008Eh                 ; 20A7  218E00
        PUSH HL                     ; 20AA  E5
        CALL DIE1                   ; 20AB  CD7A20
        POP BC                      ; 20AE  C1
        JP EX_END                   ; 20AF  C3D021
EX_2:
        LD HL,00ABh                 ; 20B2  21AB00
        PUSH HL                     ; 20B5  E5
        CALL DIE1                   ; 20B6  CD7A20
        POP BC                      ; 20B9  C1
        JP EX_END                   ; 20BA  C3D021
EX_3:
        LD HL,00ABh                 ; 20BD  21AB00
        PUSH HL                     ; 20C0  E5
        CALL DIE1                   ; 20C1  CD7A20
        POP BC                      ; 20C4  C1
        JP EX_END                   ; 20C5  C3D021
EX_4:
        LD HL,008Eh                 ; 20C8  218E00
        PUSH HL                     ; 20CB  E5
        CALL DIE1                   ; 20CC  CD7A20
        POP BC                      ; 20CF  C1
        JP EX_END                   ; 20D0  C3D021
EX_5:
        LD HL,(V2A89)               ; 20D3  2A892A      25h: "*** Bad source disk"
        PUSH HL                     ; 20D6  E5
        CALL ERRLINE                ; 20D7  CD8220
        POP BC                      ; 20DA  C1
        JP EX_END                   ; 20DB  C3D021
EX_6:
        LD HL,(V2A8B)               ; 20DE  2A8B2A      26h: "*** Source is not a DOS disk"
        PUSH HL                     ; 20E1  E5
        CALL ERRLINE                ; 20E2  CD8220
        POP BC                      ; 20E5  C1
        JP EX_END                   ; 20E6  C3D021
EX_7:
        LD HL,(V2A8D)               ; 20E9  2A8D2A      27h: "*** Unrecoverable read error on source disk"
        PUSH HL                     ; 20EC  E5
        CALL ERRLINE                ; 20ED  CD8220
        POP BC                      ; 20F0  C1
        JP EX_END                   ; 20F1  C3D021
EX_8:
        LD HL,(V2A8F)               ; 20F4  2A8F2A      28h: "*** Source disk not compatible with drive"
        PUSH HL                     ; 20F7  E5
        CALL ERRLINE                ; 20F8  CD8220
        POP BC                      ; 20FB  C1
        JP EX_END                   ; 20FC  C3D021
EX_9:
        LD HL,(V2A91)               ; 20FF  2A912A      29h: "*** Target drive has insufficient tracks"
        PUSH HL                     ; 2102  E5
        CALL ERRLINE                ; 2103  CD8220
        POP BC                      ; 2106  C1
        JP EX_END                   ; 2107  C3D021
EX_10:
        LD HL,(V2A93)               ; 210A  2A932A      2Ah: "*** No disk in target drive"
        PUSH HL                     ; 210D  E5
        CALL ERRLINE                ; 210E  CD8220
        POP BC                      ; 2111  C1
        JP EX_END                   ; 2112  C3D021
EX_11:
        LD HL,008Ch                 ; 2115  218C00      8Ch (.NORAM)
        PUSH HL                     ; 2118  E5
        CALL DIE1                   ; 2119  CD7A20
        POP BC                      ; 211C  C1
        JP EX_END                   ; 211D  C3D021
EX_12:
        LD HL,(V2A95)               ; 2120  2A952A      2Bh: "*** Target disk is write protected"
        PUSH HL                     ; 2123  E5
        CALL ERRLINE                ; 2124  CD8220
        POP BC                      ; 2127  C1
        JP EX_END                   ; 2128  C3D021
EX_13:
        LD HL,(V2A97)               ; 212B  2A972A      2Ch: "*** Unrecoverable write error on target disk"
        PUSH HL                     ; 212E  E5
        CALL ERRLINE                ; 212F  CD8220
        POP BC                      ; 2132  C1
        JP EX_END                   ; 2133  C3D021
EX_14:
        LD HL,(V2A99)               ; 2136  2A992A      2Dh: "*** Unrecoverable read error on target disk"
        PUSH HL                     ; 2139  E5
        CALL ERRLINE                ; 213A  CD8220
        POP BC                      ; 213D  C1
        JP EX_END                   ; 213E  C3D021
EX_15:
        LD HL,(V2A9B)               ; 2141  2A9B2A      2Eh: "*** Target drive should be double sided"
        PUSH HL                     ; 2144  E5
        CALL ERRLINE                ; 2145  CD8220
        POP BC                      ; 2148  C1
        JP EX_END                   ; 2149  C3D021
EX_16:
        LD HL,(V2A9D)               ; 214C  2A9D2A      2Fh: "*** Target disk has been removed"
        PUSH HL                     ; 214F  E5
        CALL ERRLINE                ; 2150  CD8220
        POP BC                      ; 2153  C1
        JP EX_END                   ; 2154  C3D021
EX_17:
        LD HL,(V2A9F)               ; 2157  2A9F2A      30h: "*** Source disk has been removed"
        PUSH HL                     ; 215A  E5
        CALL ERRLINE                ; 215B  CD8220
        POP BC                      ; 215E  C1
        JP EX_END                   ; 215F  C3D021
EX_18:
        LD HL,00F5h                 ; 2162  21F500      F5h (.STOP)
        PUSH HL                     ; 2165  E5
        CALL DIE1                   ; 2166  CD7A20
        POP BC                      ; 2169  C1
        JP EX_END                   ; 216A  C3D021
EX_19:
        LD HL,(V2AA1)               ; 216D  2AA12A      31h: "*** No disk in source drive"
        PUSH HL                     ; 2170  E5
        CALL ERRLINE                ; 2171  CD8220
        POP BC                      ; 2174  C1
        JP EX_END                   ; 2175  C3D021
        DB 0C3h,0D0h,"!"            ; 2178
EX_SW:
        CALL C_SWITCH               ; 217B  CD872B
        DW EX_0                     ; 217E
        DW 0000h                    ; 2180
        DW EX_1                     ; 2182
        DW 0001h                    ; 2184
        DW EX_2                     ; 2186
        DW 0002h                    ; 2188
        DW EX_3                     ; 218A
        DW 0003h                    ; 218C
        DW EX_4                     ; 218E
        DW 0004h                    ; 2190
        DW EX_5                     ; 2192
        DW BDOS                     ; 2194
        DW EX_6                     ; 2196
        DW MEMTOP                   ; 2198
        DW EX_7                     ; 219A
        DW 0007h                    ; 219C
        DW EX_8                     ; 219E
        DW FISH                     ; 21A0
        DW EX_9                     ; 21A2
        DW 0009h                    ; 21A4
        DW EX_10                    ; 21A6
        DW 000Ah                    ; 21A8
        DW EX_11                    ; 21AA
        DW 000Bh                    ; 21AC
        DW EX_12                    ; 21AE
        DW 000Ch                    ; 21B0
        DW EX_13                    ; 21B2
        DW 000Dh                    ; 21B4
        DW EX_14                    ; 21B6
        DW 000Eh                    ; 21B8
        DW EX_15                    ; 21BA
        DW 000Fh                    ; 21BC
        DW EX_16                    ; 21BE
        DW DISKIO                   ; 21C0
        DW EX_17                    ; 21C2
        DW 0011h                    ; 21C4
        DW EX_18                    ; 21C6
        DW 0012h                    ; 21C8
        DW EX_19                    ; 21CA
        DW 0013h                    ; 21CC
        DW 0000h                    ; 21CE
EX_END:
        CALL NEWLINE                ; 21D0  CDA423
        LD HL,001Fh                 ; 21D3  211F00
        PUSH HL                     ; 21D6  E5
        CALL DIE1                   ; 21D7  CD7A20
        POP BC                      ; 21DA  C1
        CALL L2C16                  ; 21DB  CD162C
        RET                         ; 21DE  C9

;---------------------------------------------------------------------------
; FISH-hívás saját veremmel; .STOP esetén kilép
;---------------------------------------------------------------------------
DOFISH:
        LD (SAVESP),SP              ; 21DF  ED73F921
        LD SP,22FBh                 ; 21E3  31FB22
        CALL FISH                   ; 21E6  CD0800
        LD SP,(SAVESP)              ; 21E9  ED7BF921
        CP 0F5h                     ; 21ED  FEF5
        JR Z,DIE                    ; 21EF  2802
        OR A                        ; 21F1  B7
        RET                         ; 21F2  C9

;---------------------------------------------------------------------------
; Kilépés az A hibakóddal
;---------------------------------------------------------------------------
DIE:
        LD B,A                      ; 21F3  47
        LD C,80h                    ; 21F4  0E80        BDOS 80h: kilépés hibakóddal
        JP BDOS                     ; 21F6  C30500
SAVESP:
        DB 00h                      ; 21F9
        DB 00h                      ; 21FA

; Verem a rendszerhívásokhoz
FSTACK:
        DB 1Ah,0CDh,05h,00h,0D1h,01h,0C5h,0E5h,0Eh,10h,0CDh,05h,00h,0E1h,0C1h,0D1h; 21FB
        DB 0F1h,0C9h,0F5h,":",89h,"@",0B7h,0CAh,0B0h,"H",0D5h,":",0B4h,"@<",0CAh; 220B
        DB 0D8h,"K",0FAh,"dL>",0Dh,0CDh,"vL>",0Ah,0CDh,"vL>"; 221B
        DB 1Ah,0CDh,"vL",0E5h,"*CB",11h,"EB",0C5h,01h,0B4h,"@",0CDh; 222B
        DB "NL",11h,"EB",0Eh,1Ah,0CDh,05h,00h,0C1h,0E1h,11h,0B4h,"@",0C3h; 223B
        DB 0CFh,"K",0F5h,":",8Bh,"@",0B7h,0CAh,0B0h,"H",0D5h,":",93h,"@",0B7h,0FAh; 224B
        DB 0D8h,"K>",1Ah,0CDh,0DDh,"L",0E5h,"*AA",11h,"CA",0C5h,01h; 225B
        DB 93h,"@",0CDh,"NL",11h,"CA",0Eh,1Ah,0CDh,05h,00h,0C1h,0E1h,11h; 226B
        DB 93h,"@",0C3h,0CFh,"K|",0B5h,0C8h,"}",0E6h,7Fh,0CAh,"YL",0C6h,80h; 227B
        DB 17h,17h,0E6h,03h,")",84h,"`i",0C3h,0ADh,"L>",0Dh,0CDh,"vL"; 228B
        DB ">",0Ah,0CDh,"vL>",0Ch,0CDh,"vL",0D1h,0F1h,0C9h,0F5h,":",89h; 229B
        DB "@",0B7h,0CAh,0B0h,"H:",0B4h,"@<",0CAh,0EDh,"J",0FAh,"UM",0E3h; 22AB
        DB 0E5h,0D5h,"*CB|",0FEh,02h,0CCh,0A5h,"L#",22h,"CB",11h; 22BB
        DB "DB",19h,0D1h,0F1h,0F5h,0E6h,7Fh,"w",0F1h,0E1h,0C9h,11h,"EB!"; 22CB
        DB 0B4h,"@>",04h,0F5h,0C5h,0D5h,0E5h,0Eh,1Ah,0CDh,05h,00h,0D1h,0D5h,0Eh; 22DB
        DB 15h,0CDh,05h,00h,0B7h,0C2h,0A1h,"M",0D1h,0E1h,01h,80h,00h,09h,0EBh,0C1h; 22EB
        DB 00h,0C9h                 ; 22FB

;---------------------------------------------------------------------------
; DISKIO-HÍVÁS C-BŐL
; DISKC(puffer, szektorszám, kapcsolók, első szektor, sáv, oldal, egység, parancs). A fejléptetés sebességét a STEP_RATE
; rendszerváltozóból (22h) teszi a kapcsolókhoz. Ki: hibabitek.
;---------------------------------------------------------------------------
DISKC:
        POP IY                      ; 22FD  FDE1
        POP IX                      ; 22FF  DDE1
        POP HL                      ; 2301  E1
        POP DE                      ; 2302  D1
        LD H,E                      ; 2303  63
        POP DE                      ; 2304  D1
        POP BC                      ; 2305  C1
        LD D,C                      ; 2306  51
        POP BC                      ; 2307  C1
        EX (SP),HL                  ; 2308  E3
        LD B,L                      ; 2309  45
        POP HL                      ; 230A  E1
        EX (SP),HL                  ; 230B  E3
        LD A,L                      ; 230C  7D
        POP HL                      ; 230D  E1
        PUSH HL                     ; 230E  E5
        PUSH HL                     ; 230F  E5
        PUSH HL                     ; 2310  E5
        PUSH HL                     ; 2311  E5
        PUSH HL                     ; 2312  E5
        PUSH HL                     ; 2313  E5
        PUSH HL                     ; 2314  E5
        PUSH HL                     ; 2315  E5
        PUSH IY                     ; 2316  FDE5
        EX AF,AF'                   ; 2318  08
        LD (SAVESP),SP              ; 2319  ED73F921
        LD SP,22FBh                 ; 231D  31FB22
        LD A,H                      ; 2320  7C
        AND 0Ch                     ; 2321  E60C
        LD H,A                      ; 2323  67
        PUSH BC                     ; 2324  C5
        PUSH DE                     ; 2325  D5
        PUSH HL                     ; 2326  E5
        LD B,0                      ; 2327  0600
        LD E,22h                    ; 2329  1E22
        LD A,1Ah                    ; 232B  3E1A        FISH 1Ah: rendszerváltozó; rendszerváltozó olvasása: STEP_RATE
        CALL FISH                   ; 232D  CD0800
        JP NZ,DIE                   ; 2330  C2F321
        POP HL                      ; 2333  E1
        LD A,D                      ; 2334  7A
        POP DE                      ; 2335  D1
        POP BC                      ; 2336  C1
        AND 3                       ; 2337  E603
        OR H                        ; 2339  B4
        LD H,A                      ; 233A  67
        EX AF,AF'                   ; 233B  08
        CALL DISKIO                 ; 233C  CD1000
        LD SP,(SAVESP)              ; 233F  ED7BF921
        LD H,0                      ; 2343  2600
        LD (IO_HL),HL               ; 2345  224C01
        LD C,B                      ; 2348  48
        LD B,H                      ; 2349  44
        LD (IO_BC),BC               ; 234A  ED434A01
        LD L,A                      ; 234E  6F
        RET                         ; 234F  C9
        DB 0C9h                     ; 2350

;---------------------------------------------------------------------------
; A szabad memória teteje
;---------------------------------------------------------------------------
TOPMEM:
        LD HL,(0006h)               ; 2351  2A0600
        DEC HL                      ; 2354  2B
        RET                         ; 2355  C9
        DB 0C9h                     ; 2356

;---------------------------------------------------------------------------
; Üzenet kiírása sorszám szerint
;---------------------------------------------------------------------------
PRTMSG:
        LD HL,2                     ; 2357  210200
        ADD HL,SP                   ; 235A  39
        CALL LDW                    ; 235B  CD7A2B
        PUSH HL                     ; 235E  E5
        CALL GETMSG                 ; 235F  CD6923
        POP BC                      ; 2362  C1
        PUSH HL                     ; 2363  E5
        CALL PUTS                   ; 2364  CDB523
        POP BC                      ; 2367  C1
        RET                         ; 2368  C9

;---------------------------------------------------------------------------
; Üzenet címe sorszám szerint
;---------------------------------------------------------------------------
GETMSG:
        POP HL                      ; 2369  E1
        POP DE                      ; 236A  D1
        PUSH DE                     ; 236B  D5
        PUSH HL                     ; 236C  E5
        LD A,E                      ; 236D  7B
        JP FINDMSG                  ; 236E  C3312A
        DB 0C9h                     ; 2371

;---------------------------------------------------------------------------
; Billentyűpuffer ürítése, gomb olvasása és kiírása
;---------------------------------------------------------------------------
GETCH:
        LD C,0Bh                    ; 2372  0E0B        BDOS 0Bh: konzolállapot
        CALL BDOS                   ; 2374  CD0500
        PUSH AF                     ; 2377  F5
        LD C,8                      ; 2378  0E08        BDOS 08h: gomb visszhang nélkül
        CALL BDOS                   ; 237A  CD0500
        LD L,A                      ; 237D  6F
        LD H,0                      ; 237E  2600
        POP AF                      ; 2380  F1
        JR NZ,GETCH                 ; 2381  20EF
        LD A,L                      ; 2383  7D
        CP 20h                      ; 2384  FE20
        CALL NC,GC_1                ; 2386  D49023
        LD A,0Dh                    ; 2389  3E0D
        CALL GC_1                   ; 238B  CD9023
        LD A,0Ah                    ; 238E  3E0A
GC_1:
        PUSH HL                     ; 2390  E5
        LD E,A                      ; 2391  5F
        LD C,2                      ; 2392  0E02        BDOS 02h: karakter kiírása
        CALL BDOS                   ; 2394  CD0500
        POP HL                      ; 2397  E1
        RET                         ; 2398  C9
        DB 0C9h                     ; 2399

;---------------------------------------------------------------------------
; Egy karakter kiírása
;---------------------------------------------------------------------------
PUTCH:
        POP HL                      ; 239A  E1
        POP DE                      ; 239B  D1
        PUSH DE                     ; 239C  D5
        PUSH HL                     ; 239D  E5
        LD C,2                      ; 239E  0E02        BDOS 02h: karakter kiírása
        JP BDOS                     ; 23A0  C30500
        DB 0C9h                     ; 23A3

;---------------------------------------------------------------------------
; Új sor
;---------------------------------------------------------------------------
NEWLINE:
        LD HL,0Ah                   ; 23A4  210A00
        PUSH HL                     ; 23A7  E5
        CALL PUTCH                  ; 23A8  CD9A23
        POP BC                      ; 23AB  C1
        LD HL,0Dh                   ; 23AC  210D00
        PUSH HL                     ; 23AF  E5
        CALL PUTCH                  ; 23B0  CD9A23
        POP BC                      ; 23B3  C1
        RET                         ; 23B4  C9

;---------------------------------------------------------------------------
; 0-val lezárt szöveg kiírása
;---------------------------------------------------------------------------
PUTS:
        LD HL,2                     ; 23B5  210200
        ADD HL,SP                   ; 23B8  39
        CALL LDW                    ; 23B9  CD7A2B
        LD A,(HL)                   ; 23BC  7E
        OR A                        ; 23BD  B7
        JP Z,PS_RET                 ; 23BE  CAD923
        LD HL,2                     ; 23C1  210200
        ADD HL,SP                   ; 23C4  39
        PUSH HL                     ; 23C5  E5
        CALL LDW                    ; 23C6  CD7A2B
        INC HL                      ; 23C9  23
        CALL STW                    ; 23CA  CD7F2B
        DEC HL                      ; 23CD  2B
        CALL LDB                    ; 23CE  CD742B
        PUSH HL                     ; 23D1  E5
        CALL PUTCH                  ; 23D2  CD9A23
        POP BC                      ; 23D5  C1
        JP PUTS                     ; 23D6  C3B523
PS_RET:
        RET                         ; 23D9  C9

;---------------------------------------------------------------------------
; Szám kiírása tízes számrendszerben (önmagát hívja)
;---------------------------------------------------------------------------
PRTNUM:
        LD HL,2                     ; 23DA  210200
        ADD HL,SP                   ; 23DD  39
        CALL LDW                    ; 23DE  CD7A2B
        LD DE,0FFF6h                ; 23E1  11F6FF
        ADD HL,DE                   ; 23E4  19
        JP C,PN_1                   ; 23E5  DAFB23
        LD HL,2                     ; 23E8  210200
        ADD HL,SP                   ; 23EB  39
        CALL LDW                    ; 23EC  CD7A2B
        LD DE,0030h                 ; 23EF  113000
        ADD HL,DE                   ; 23F2  19
        PUSH HL                     ; 23F3  E5
        CALL PUTCH                  ; 23F4  CD9A23
        POP BC                      ; 23F7  C1
        JP PN_RET                   ; 23F8  C32624
PN_1:
        LD HL,2                     ; 23FB  210200
        ADD HL,SP                   ; 23FE  39
        CALL LDW                    ; 23FF  CD7A2B
        EX DE,HL                    ; 2402  EB
        LD HL,0Ah                   ; 2403  210A00
        CALL C_UDIV                 ; 2406  CDBD2B
        PUSH HL                     ; 2409  E5
        CALL PRTNUM                 ; 240A  CDDA23
        POP BC                      ; 240D  C1
        LD HL,2                     ; 240E  210200
        ADD HL,SP                   ; 2411  39
        CALL LDW                    ; 2412  CD7A2B
        EX DE,HL                    ; 2415  EB
        LD HL,0Ah                   ; 2416  210A00
        CALL C_UDIV                 ; 2419  CDBD2B
        EX DE,HL                    ; 241C  EB
        LD DE,0030h                 ; 241D  113000
        ADD HL,DE                   ; 2420  19
        PUSH HL                     ; 2421  E5
        CALL PUTCH                  ; 2422  CD9A23
        POP BC                      ; 2425  C1
PN_RET:
        RET                         ; 2426  C9
        DB "!",02h,00h,"9",0CDh,"z+",11h,00h,80h,0CDh,22h,"+",0DAh,"T$"; 2427
        DB "!-",00h,0E5h,0CDh,9Ah,"#",0C1h,"!",02h,00h,"9",0E5h,"!",04h,00h; 2437
        DB "9",0CDh,"z+",0CDh,"l+",0CDh,7Fh,"+",0C3h,5Ch,"$!+",00h; 2447
        DB 0E5h,0CDh,9Ah,"#",0C1h,"!",02h,00h,"9",0CDh,"z+",0E5h,0CDh,0DAh,"#"; 2457
        DB 0C1h,0C9h,"!",02h,00h,"9",0CDh,"z+",0EBh,"!",00h,01h,0CDh,0BDh,"+"; 2467
        DB 0E5h,0CDh,8Bh,"$",0C1h,"!",02h,00h,"9",0CDh,"z+&",00h,0E5h,0CDh; 2477
        DB 8Bh,"$",0C1h,0C9h,"!",02h,00h,"9",0CDh,"z+",0EBh,"!",10h,00h,0CDh; 2487
        DB 0C2h,"+",0E5h,0CDh,0B1h,"$",0C1h,"!",02h,00h,"9",0CDh,"z+&",00h; 2497
        DB "}",0E6h,0Fh,"o",0E5h,0CDh,0B1h,"$",0C1h,0C9h,"!",02h,00h,"9",0E5h,0CDh; 24A7
        DB "z+&",00h,"}",0E6h,0Fh,"o",0CDh,7Fh,"+!",02h,00h,"9",0CDh; 24B7
        DB "z+",11h,0F6h,7Fh,0CDh,22h,"+",0DAh,0E5h,"$!",02h,00h,"9",0CDh; 24C7
        DB "z+",11h,"0",00h,19h,0E5h,0CDh,9Ah,"#",0C1h,0C3h,0F9h,"$!",02h; 24D7
        DB 00h,"9",0CDh,"z+",11h,0F6h,0FFh,19h,11h,"A",00h,19h,0E5h,0CDh,9Ah; 24E7
        DB "#",0C1h,0C9h            ; 24F7

; ÜZENETTÁBLA: hossz, azonosító, szöveg, 0. Lezárás: FFh
MSGTAB:
        DB 2,01h                    ; 24FA
        DB "Yy",0                   ; 24FC
        DB 2,02h                    ; 24FF
        DB "Nn",0                   ; 2501
        DB 9,03h                    ; 2504
        DB "Warning: ",0            ; 2506
        DB 51,04h                   ; 2510
        DB " errors were detected, target disk may be unusable.",0; 2512
        DB 24,05h                   ; 2546
        DB "Disk successfully copied",0; 2548
        DB 20,06h                   ; 2561
        DB "Enter source drive: ",0 ; 2563
        DB 20,07h                   ; 2578
        DB "Enter target drive: ",0 ; 257A
        DB 19,08h                   ; 258F
        DB "Copying from drive ",0  ; 2591
        DB 11,09h                   ; 25A5
        DB ": to drive ",0          ; 25A7
        DB 1,0Ah                    ; 25B3
        DB ":",0                    ; 25B5
        DB 7,0Bh                    ; 25B7
        DB " side, ",0              ; 25B9
        DB 8,0Ch                    ; 25C1
        DB " sides, ",0             ; 25C3
        DB 9,0Dh                    ; 25CC
        DB " tracks, ",0            ; 25CE
        DB 18,0Eh                   ; 25D8
        DB " sectors per track",0   ; 25DA
        DB 17,0Fh                   ; 25ED
        DB " (Apricot format)",0    ; 25EF
        DB 35,10h                   ; 2601
        DB "Target disk is a formatted DOS disk",0; 2603
        DB 17,11h                   ; 2627
        DB ": volume name is ",0    ; 2629
        DB 40,12h                   ; 263B
        DB "Target disk is a formatted non-DOS disk ",0; 263D
        DB 45,13h                   ; 2666
        DB "Are you sure you wish to overwrite it (Y/N)? ",0; 2668
        DB 34,14h                   ; 2696
        DB "*** Unrecoverable error formatting",0; 2698
        DB 31,15h                   ; 26BB
        DB "*** Unrecoverable error writing",0; 26BD
        DB 31,16h                   ; 26DD
        DB "*** Unrecoverable error reading",0; 26DF
        DB 33,17h                   ; 26FF
        DB "*** Unrecoverable error verifying",0; 2701
        DB 16,18h                   ; 2723
        DB " side 0, track 0",0     ; 2725
        DB 16,19h                   ; 2736
        DB "Error formatting",0     ; 2738
        DB 13,1Ah                   ; 2749
        DB "Error writing",0        ; 274B
        DB 13,1Bh                   ; 2759
        DB "Error reading",0        ; 275B
        DB 15,1Ch                   ; 2769
        DB "Error verifying",0      ; 276B
        DB 6,1Dh                    ; 277B
        DB " side ",0               ; 277D
        DB 8,1Eh                    ; 2784
        DB ", track ",0             ; 2786
        DB 36,1Fh                   ; 278F
        DB "Formatting target disk while copying",0; 2791
        DB 34,20h                   ; 27B6
        DB "Warning: this disk copy will take ",0; 27B8
        DB 13,21h                   ; 27DB
        DB " disk changes",0        ; 27DD
        DB 28,22h                   ; 27EB
        DB "Insert source disk in drive ",0; 27ED
        DB 28,23h                   ; 280A
        DB "Insert target disk in drive ",0; 280C
        DB 28,24h                   ; 2829
        DB "Press RETURN to continue... ",0; 282B
        DB 19,25h                   ; 2848
        DB "*** Bad source disk",0  ; 284A
        DB 28,26h                   ; 285E
        DB "*** Source is not a DOS disk",0; 2860
        DB 43,27h                   ; 287D
        DB "*** Unrecoverable read error on source disk",0; 287F
        DB 41,28h                   ; 28AB
        DB "*** Source disk not compatible with drive",0; 28AD
        DB 40,29h                   ; 28D7
        DB "*** Target drive has insufficient tracks",0; 28D9
        DB 27,2Ah                   ; 2902
        DB "*** No disk in target drive",0; 2904
        DB 34,2Bh                   ; 2920
        DB "*** Target disk is write protected",0; 2922
        DB 44,2Ch                   ; 2945
        DB "*** Unrecoverable write error on target disk",0; 2947
        DB 43,2Dh                   ; 2974
        DB "*** Unrecoverable read error on target disk",0; 2976
        DB 39,2Eh                   ; 29A2
        DB "*** Target drive should be double sided",0; 29A4
        DB 32,2Fh                   ; 29CC
        DB "*** Target disk has been removed",0; 29CE
        DB 32,30h                   ; 29EF
        DB "*** Source disk has been removed",0; 29F1
        DB 27,31h                   ; 2A12
        DB "*** No disk in source drive",0; 2A14
        DB 0FFh                     ; 2A30              lezárás

;---------------------------------------------------------------------------
; Az A sorszámú üzenet címe HL-be
;---------------------------------------------------------------------------
FINDMSG:
        PUSH BC                     ; 2A31  C5
        LD HL,MSGTAB                ; 2A32  21FA24
        LD BC,0                     ; 2A35  010000
FM_1:
        ADD HL,BC                   ; 2A38  09
        LD C,(HL)                   ; 2A39  4E
        INC C                       ; 2A3A  0C
        SCF                         ; 2A3B  37
        JR Z,FM_2                   ; 2A3C  2805
        INC HL                      ; 2A3E  23
        CP (HL)                     ; 2A3F  BE
        INC HL                      ; 2A40  23
        JR NZ,FM_1                  ; 2A41  20F5
FM_2:
        POP BC                      ; 2A43  C1
        RET                         ; 2A44  C9

; Üzenetsorszám-konstansok
MSGNO:
        DW 0003h                    ; 2A45
V2A47:
        DW 0004h                    ; 2A47
V2A49:
        DW BDOS                     ; 2A49
V2A4B:
        DW MEMTOP                   ; 2A4B
V2A4D:
        DW 0007h                    ; 2A4D
V2A4F:
        DW FISH                     ; 2A4F
V2A51:
        DW 0009h                    ; 2A51
V2A53:
        DW 000Ah                    ; 2A53
V2A55:
        DW 000Bh                    ; 2A55
V2A57:
        DW 000Ch                    ; 2A57
V2A59:
        DW 000Dh                    ; 2A59
V2A5B:
        DW 000Eh                    ; 2A5B
V2A5D:
        DW 000Fh                    ; 2A5D
V2A5F:
        DW DISKIO                   ; 2A5F
V2A61:
        DW 0011h                    ; 2A61
V2A63:
        DW 0012h                    ; 2A63
V2A65:
        DW 0013h                    ; 2A65
V2A67:
        DW 0014h                    ; 2A67
V2A69:
        DW 0015h                    ; 2A69
V2A6B:
        DW 0016h                    ; 2A6B
V2A6D:
        DW 0017h                    ; 2A6D
V2A6F:
        DW 0018h                    ; 2A6F
V2A71:
        DW 0019h                    ; 2A71
V2A73:
        DW 001Ah                    ; 2A73
V2A75:
        DW 001Bh                    ; 2A75
V2A77:
        DW 001Ch                    ; 2A77
V2A79:
        DW 001Dh                    ; 2A79
V2A7B:
        DW 001Eh                    ; 2A7B
V2A7D:
        DW 001Fh                    ; 2A7D
V2A7F:
        DW 0020h                    ; 2A7F
V2A81:
        DW 0021h                    ; 2A81
V2A83:
        DW 0022h                    ; 2A83
V2A85:
        DW 0024h                    ; 2A85
V2A87:
        DW 0023h                    ; 2A87
V2A89:
        DW 0025h                    ; 2A89
V2A8B:
        DW 0026h                    ; 2A8B
V2A8D:
        DW 0027h                    ; 2A8D
V2A8F:
        DW 0028h                    ; 2A8F
V2A91:
        DW 0029h                    ; 2A91
V2A93:
        DW 002Ah                    ; 2A93
V2A95:
        DW 002Bh                    ; 2A95
V2A97:
        DW 002Ch                    ; 2A97
V2A99:
        DW 002Dh                    ; 2A99
V2A9B:
        DW 002Eh                    ; 2A9B
V2A9D:
        DW 002Fh                    ; 2A9D
V2A9F:
        DW 0030h                    ; 2A9F
V2AA1:
        DW 0031h                    ; 2AA1
        DW 0D1C1h                   ; 2AA3
        DW 7DC5h                    ; 2AA5
        DW 6FB3h                    ; 2AA7
        DW 0B27Ch                   ; 2AA9
        DW 0C967h                   ; 2AAB
        DW 0D1C1h                   ; 2AAD
        DW 7DC5h                    ; 2AAF
        DW 6FABh                    ; 2AB1
        DW 0AA7Ch                   ; 2AB3
        DW 0C967h                   ; 2AB5

;---------------------------------------------------------------------------
; A C FORDÍTÓ KÖNYVTÁRA. Bitenkénti műveletek: verem és HL
;---------------------------------------------------------------------------
C_OR:
        POP BC                      ; 2AB7  C1
        POP DE                      ; 2AB8  D1
        PUSH BC                     ; 2AB9  C5
        LD A,L                      ; 2ABA  7D
        AND E                       ; 2ABB  A3
        LD L,A                      ; 2ABC  6F
        LD A,H                      ; 2ABD  7C
        AND D                       ; 2ABE  A2
        LD H,A                      ; 2ABF  67
        RET                         ; 2AC0  C9

;---------------------------------------------------------------------------
; HL = (HL != 0)
;---------------------------------------------------------------------------
C_BOOL:
        LD A,H                      ; 2AC1  7C
        OR L                        ; 2AC2  B5
        RET Z                       ; 2AC3  C8
        LD HL,0                     ; 2AC4  210000
C_ONE:
        INC L                       ; 2AC7  2C
        RET                         ; 2AC8  C9

;---------------------------------------------------------------------------
; Összehasonlítások: HL = 1, ha igaz, ZF = 1, ha hamis
;---------------------------------------------------------------------------
C_EQ:
        POP BC                      ; 2AC9  C1
        POP DE                      ; 2ACA  D1
        PUSH BC                     ; 2ACB  C5
        LD A,H                      ; 2ACC  7C
        CP D                        ; 2ACD  BA
        LD A,L                      ; 2ACE  7D
        LD HL,0                     ; 2ACF  210000
        JP NZ,L2ADB                 ; 2AD2  C2DB2A
        CP E                        ; 2AD5  BB
        JP NZ,L2ADB                 ; 2AD6  C2DB2A
        INC L                       ; 2AD9  2C
        RET                         ; 2ADA  C9
L2ADB:
        XOR A                       ; 2ADB  AF
        RET                         ; 2ADC  C9

;---------------------------------------------------------------------------
; HL = !HL
;---------------------------------------------------------------------------
C_NOT:
        LD A,H                      ; 2ADD  7C
        OR L                        ; 2ADE  B5
        JP Z,C_ONE                  ; 2ADF  CAC72A
        LD HL,0                     ; 2AE2  210000
        XOR A                       ; 2AE5  AF
        RET                         ; 2AE6  C9
        DB 0C1h,0D1h,0C5h,"|",0BAh,"}!",01h,00h,0C0h,0BBh,0C0h,"-",0C9h; 2AE7
C_LE:
        EX DE,HL                    ; 2AF5  EB          előjeles
C_GE:
        LD A,D                      ; 2AF6  7A
        CP H                        ; 2AF7  BC
        JP NZ,C_GT                  ; 2AF8  C2072B
        LD A,E                      ; 2AFB  7B
        CP L                        ; 2AFC  BD
        JP NZ,C_CMP1                ; 2AFD  C2122B
        LD HL,0                     ; 2B00  210000
        INC L                       ; 2B03  2C
        RET                         ; 2B04  C9
C_LT:
        EX DE,HL                    ; 2B05  EB
L2B06:
        LD A,D                      ; 2B06  7A
C_GT:
        XOR H                       ; 2B07  AC
        JP M,C_CMP3                 ; 2B08  FA182B
        LD A,D                      ; 2B0B  7A
        CP H                        ; 2B0C  BC
        JP NZ,C_CMP1                ; 2B0D  C2122B
        LD A,E                      ; 2B10  7B
        CP L                        ; 2B11  BD
C_CMP1:
        LD HL,1                     ; 2B12  210100
        RET C                       ; 2B15  D8
C_CMP2:
        DEC L                       ; 2B16  2D
        RET                         ; 2B17  C9
C_CMP3:
        LD A,H                      ; 2B18  7C
        AND A                       ; 2B19  A7
        LD HL,1                     ; 2B1A  210100
        JP M,C_CMP2                 ; 2B1D  FA162B
        OR L                        ; 2B20  B5
        RET                         ; 2B21  C9

;---------------------------------------------------------------------------
; Előjeles összehasonlítás állandóval: CF=1, ha HL >= 8000h - DE
;---------------------------------------------------------------------------
C_CMPK:
        LD A,H                      ; 2B22  7C
        XOR 80h                     ; 2B23  EE80
        LD H,A                      ; 2B25  67
        ADD HL,DE                   ; 2B26  19
        RET                         ; 2B27  C9
C_UGE:
        EX DE,HL                    ; 2B28  EB          előjel nélküli
        LD A,H                      ; 2B29  7C
        CP D                        ; 2B2A  BA
        JP NZ,C_UG1                 ; 2B2B  C2302B
        LD A,L                      ; 2B2E  7D
        CP E                        ; 2B2F  BB
C_UG1:
        LD HL,1                     ; 2B30  210100
        JP NC,C_UG2                 ; 2B33  D2382B
        DEC L                       ; 2B36  2D
        RET                         ; 2B37  C9
C_UG2:
        OR L                        ; 2B38  B5
        RET                         ; 2B39  C9
C_ULT:
        EX DE,HL                    ; 2B3A  EB
L2B3B:
        LD A,D                      ; 2B3B  7A
        CP H                        ; 2B3C  BC
        JP NZ,C_UL1                 ; 2B3D  C2422B
        LD A,E                      ; 2B40  7B
        CP L                        ; 2B41  BD
C_UL1:
        LD HL,1                     ; 2B42  210100
        RET C                       ; 2B45  D8
        DEC L                       ; 2B46  2D
        RET                         ; 2B47  C9
        DB 0EBh,"|",17h,1Dh,0F8h,"|",1Fh,"g}",1Fh,"o",0C3h,"I+",0EBh,0AFh; 2B48
        DB 0C3h,"K+",0EBh,1Dh,0F8h,")",0C3h,5Ch,"+"; 2B58

;---------------------------------------------------------------------------
; HL = verem - HL
;---------------------------------------------------------------------------
C_SUB:
        POP BC                      ; 2B62  C1
        POP DE                      ; 2B63  D1
        PUSH BC                     ; 2B64  C5
        LD A,E                      ; 2B65  7B
        SUB L                       ; 2B66  95
        LD L,A                      ; 2B67  6F
        LD A,D                      ; 2B68  7A
        SBC A,H                     ; 2B69  9C
        LD H,A                      ; 2B6A  67
        RET                         ; 2B6B  C9

;---------------------------------------------------------------------------
; HL = -HL
;---------------------------------------------------------------------------
C_NEG:
        DEC HL                      ; 2B6C  2B
        LD A,H                      ; 2B6D  7C
        CPL                         ; 2B6E  2F
        LD H,A                      ; 2B6F  67
        LD A,L                      ; 2B70  7D
        CPL                         ; 2B71  2F
        LD L,A                      ; 2B72  6F
        RET                         ; 2B73  C9

;---------------------------------------------------------------------------
; HL = előjeles bájt a (HL) címről
;---------------------------------------------------------------------------
LDB:
        LD A,(HL)                   ; 2B74  7E
C_SXT:
        LD L,A                      ; 2B75  6F
        RLCA                        ; 2B76  07
        SBC A,A                     ; 2B77  9F
        LD H,A                      ; 2B78  67
        RET                         ; 2B79  C9

;---------------------------------------------------------------------------
; HL = szó a (HL) címről
;---------------------------------------------------------------------------
LDW:
        LD A,(HL)                   ; 2B7A  7E
        INC HL                      ; 2B7B  23
        LD H,(HL)                   ; 2B7C  66
        LD L,A                      ; 2B7D  6F
        RET                         ; 2B7E  C9

;---------------------------------------------------------------------------
; HL tárolása a veremben lévő címre
;---------------------------------------------------------------------------
STW:
        EX DE,HL                    ; 2B7F  EB
        POP HL                      ; 2B80  E1
        EX (SP),HL                  ; 2B81  E3
        LD (HL),E                   ; 2B82  73
        INC HL                      ; 2B83  23
        LD (HL),D                   ; 2B84  72
        EX DE,HL                    ; 2B85  EB
        RET                         ; 2B86  C9

;---------------------------------------------------------------------------
; ELÁGAZÁSI TÁBLA: a hívás után (cél, érték) párok, 0, majd az alapértelmezett ág
;---------------------------------------------------------------------------
C_SWITCH:
        EX DE,HL                    ; 2B87  EB
        POP HL                      ; 2B88  E1
SW_1:
        LD C,(HL)                   ; 2B89  4E
        INC HL                      ; 2B8A  23
        LD B,(HL)                   ; 2B8B  46
        INC HL                      ; 2B8C  23
        LD A,B                      ; 2B8D  78
        OR C                        ; 2B8E  B1
        JP Z,SW_2                   ; 2B8F  CAA02B
        LD A,(HL)                   ; 2B92  7E
        INC HL                      ; 2B93  23
        CP E                        ; 2B94  BB
        LD A,(HL)                   ; 2B95  7E
        INC HL                      ; 2B96  23
        JP NZ,SW_1                  ; 2B97  C2892B
        CP D                        ; 2B9A  BA
        JP NZ,SW_1                  ; 2B9B  C2892B
        LD H,B                      ; 2B9E  60
        LD L,C                      ; 2B9F  69
SW_2:
        JP (HL)                     ; 2BA0  E9

;---------------------------------------------------------------------------
; Szorzás (nem használt)
;---------------------------------------------------------------------------
C_MUL:
        LD B,H                      ; 2BA1  44
        LD C,L                      ; 2BA2  4D
        LD HL,0                     ; 2BA3  210000
        LD A,D                      ; 2BA6  7A
        OR A                        ; 2BA7  B7
        LD A,10h                    ; 2BA8  3E10
        JP NZ,L2BB0                 ; 2BAA  C2B02B
        LD D,E                      ; 2BAD  53
        LD E,H                      ; 2BAE  5C
        RRCA                        ; 2BAF  0F
L2BB0:
        ADD HL,HL                   ; 2BB0  29
        EX DE,HL                    ; 2BB1  EB
        ADD HL,HL                   ; 2BB2  29
        EX DE,HL                    ; 2BB3  EB
        JP NC,L2BB8                 ; 2BB4  D2B82B
        ADD HL,BC                   ; 2BB7  09
L2BB8:
        DEC A                       ; 2BB8  3D
        JP NZ,L2BB0                 ; 2BB9  C2B02B
        RET                         ; 2BBC  C9

;---------------------------------------------------------------------------
; OSZTÁS: HL = DE / HL, DE = maradék
;---------------------------------------------------------------------------
C_UDIV:
        XOR A                       ; 2BBD  AF
        PUSH AF                     ; 2BBE  F5
        JP DV_1                     ; 2BBF  C3CD2B
C_DIV:
        LD A,D                      ; 2BC2  7A          előjeles osztás
        XOR H                       ; 2BC3  AC
        PUSH AF                     ; 2BC4  F5
        XOR H                       ; 2BC5  AC
        EX DE,HL                    ; 2BC6  EB
        CALL M,C_NEG                ; 2BC7  FC6C2B
        EX DE,HL                    ; 2BCA  EB
        LD A,H                      ; 2BCB  7C
        OR A                        ; 2BCC  B7
DV_1:
        CALL P,C_NEG                ; 2BCD  F46C2B
        LD C,L                      ; 2BD0  4D
        LD B,H                      ; 2BD1  44
        LD HL,0                     ; 2BD2  210000
        LD A,B                      ; 2BD5  78
        INC A                       ; 2BD6  3C
        JP NZ,DV_2                  ; 2BD7  C2E12B
        LD A,D                      ; 2BDA  7A
        ADD A,C                     ; 2BDB  81
        LD A,10h                    ; 2BDC  3E10
        JP C,DV_3                   ; 2BDE  DAE62B
DV_2:
        LD L,D                      ; 2BE1  6A
        LD D,E                      ; 2BE2  53
        LD E,H                      ; 2BE3  5C
        LD A,8                      ; 2BE4  3E08
DV_3:
        ADD HL,HL                   ; 2BE6  29
        EX DE,HL                    ; 2BE7  EB
        ADD HL,HL                   ; 2BE8  29
        EX DE,HL                    ; 2BE9  EB
        JP NC,DV_4                  ; 2BEA  D2EE2B
        INC HL                      ; 2BED  23
DV_4:
        PUSH HL                     ; 2BEE  E5
        ADD HL,BC                   ; 2BEF  09
        POP HL                      ; 2BF0  E1
        JP NC,DV_5                  ; 2BF1  D2F62B
        ADD HL,BC                   ; 2BF4  09
        INC DE                      ; 2BF5  13
DV_5:
        DEC A                       ; 2BF6  3D
        JP NZ,DV_3                  ; 2BF7  C2E62B
        EX DE,HL                    ; 2BFA  EB
        POP AF                      ; 2BFB  F1
        RET P                       ; 2BFC  F0
        EX DE,HL                    ; 2BFD  EB
        CALL C_NEG                  ; 2BFE  CD6C2B
        EX DE,HL                    ; 2C01  EB
        JP C_NEG                    ; 2C02  C36C2B
        DB 0C9h                     ; 2C05
        DB 00h                      ; 2C06

;---------------------------------------------------------------------------
; BELÉPÉSI PONT: verem és kupac beállítása, főfüggvény, kilépés
;---------------------------------------------------------------------------
START:
        LD SP,345Bh                 ; 2C07  315B34
        LD HL,345Ch                 ; 2C0A  215C34
        LD (HEAP),HL                ; 2C0D  224F2C
        CALL MAIN                   ; 2C10  CDA304
        LD HL,0                     ; 2C13  210000
L2C16:
        PUSH HL                     ; 2C16  E5
        LD DE,0                     ; 2C17  110000
        LD C,82h                    ; 2C1A  0E82        BDOS 82h: ABORT szubrutin
        CALL BDOS                   ; 2C1C  CD0500
        POP HL                      ; 2C1F  E1
        LD B,L                      ; 2C20  45
        LD C,80h                    ; 2C21  0E80        BDOS 80h: kilépés hibakóddal
        CALL BDOS                   ; 2C23  CD0500
        RST 0                       ; 2C26  C7
        RET                         ; 2C27  C9

;---------------------------------------------------------------------------
; MEMÓRIAFOGLALÁS A KUPACON. SBRK(méret); FFFFh = nincs elég
;---------------------------------------------------------------------------
SBRK:
        POP DE                      ; 2C28  D1
        POP BC                      ; 2C29  C1
        PUSH BC                     ; 2C2A  C5
        PUSH DE                     ; 2C2B  D5
        LD HL,(HEAP)                ; 2C2C  2A4F2C
        PUSH HL                     ; 2C2F  E5
        LD D,H                      ; 2C30  54
        LD E,L                      ; 2C31  5D
        ADD HL,BC                   ; 2C32  09
        PUSH HL                     ; 2C33  E5
        PUSH HL                     ; 2C34  E5
        CALL C_ULT                  ; 2C35  CD3A2B
        POP DE                      ; 2C38  D1
        JR NZ,SK_1                  ; 2C39  2007
        LD HL,(0006h)               ; 2C3B  2A0600
        DEC HL                      ; 2C3E  2B
        CALL C_UGE                  ; 2C3F  CD282B
SK_1:
        POP DE                      ; 2C42  D1
        POP BC                      ; 2C43  C1
        LD HL,0FFFFh                ; 2C44  21FFFF
        RET NZ                      ; 2C47  C0
        EX DE,HL                    ; 2C48  EB
        LD (HEAP),HL                ; 2C49  224F2C
        PUSH BC                     ; 2C4C  C5
        POP HL                      ; 2C4D  E1
        RET                         ; 2C4E  C9
HEAP:
        DB 00h,00h,0C9h,0D1h,0E1h,0E5h,0D5h,22h,"O,",0C9h,0C9h; 2C4F
        DS 2048,0                   ; 2C5B
        DB 0C9h,0C9h                ; 345B
        DS 35,0                     ; 345D

        END
