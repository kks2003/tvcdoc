;===========================================================================
; CONVERT.COM - kommentelt visszafejtés
; "VT-DOS CONVERT 1.2, Copyright (1987) IS Systems Ltd."
;
; Eredeti: 10368 bájt, MD5 21a0d20dcb63f69fa0af7e2f243f6859, betöltés: 0100h
; Fordítás:  sjasmplus --raw=CONVERT.NEW CONVERT.asm
; A lefordított fájl bájtra azonos az eredetivel.
;
; A címkék és a megjegyzések a visszafejtéskor születtek, kivéve amit a
; fájl végén maradt szimbólumtábla nevez meg (VTDOS, FISH, DISKIO, LOAD...).
; Az Lxxxx címkék egyszerű ugrási célok. Jobb oldalon: cím, gépi kód, megjegyzés.
; A FISH- és DISKIO-hívások nevei és paraméterei a tvcdoc repó dokumentációját
; követik (tvcvt-doskompfdiszk.md, VT DOS operacios rendszer.md, hbf/*.asm).
;
; Rendszercímek:
;   0005h  VT-DOS (BDOS-szerű hívás, C = funkció)
;   0008h  FISH   (fájlkezelő hívás, A = funkció)
;   0010h  DISKIO (közvetlen lemezművelet, A = művelet)
;   0006h  a szabad memória teteje    003Eh  mutató a betöltési útvonalra
;   0080h  parancssor
;===========================================================================
        ORG 0100h
        JP START                    ; 0100  C33D01
        DB 1Bh,"l",0Dh,"VT-DOS CONVER"; 0103
        DB "T 1.2",0Dh,0Ah,"Copyright"; 0113
        DB " (1987) IS Syste"       ; 0123
        DB "ms Ltd.",0Dh,0Ah,1Ah    ; 0133

;---------------------------------------------------------------------------
; FŐPROGRAM
; A 0100h-n álló JP START ide ugrik. A 0103h-013Ch közti azonosító szöveget a TYPE parancs írná ki (1Ah = szövegvég).
;---------------------------------------------------------------------------
START:
        LD SP,LINEBUF               ; 013D  31E806      saját verem a program munkaterületén
        XOR A                       ; 0140  AF
        LD (CURS_HIDDEN),A          ; 0141  32B707      a konzolos kurzor látható
        LD (ASK_CPM_DISK),A         ; 0144  32B507      nincs függő "tedd be a CP/M lemezt" kérés
        LD (ASK_VT_DISK),A          ; 0147  32B607      nincs függő "tedd be a VT-DOS lemezt" kérés
        INC A                       ; 014A  3C
        LD (SILENT),A               ; 014B  32AF07      1 = indulás alatt a lemezhibákat némán kezeljük
        CALL GET_DRIVE              ; 014E  CD2704      az induláskor aktív meghajtó (1=A)
        LD (START_DRV),A            ; 0151  32AC07      elteszi, de a program sehol sem olvassa vissza
        LD B,0                      ; 0154  0600
        LD E,22h                    ; 0156  1E22        22h = STEP_RATE rendszerváltozó (B=0: olvasás)
        LD A,1Ah                    ; 0158  3E1A        FISH 1Ah: rendszerváltozó olvasása
        CALL FISH_RAW               ; 015A  CDFB05
        LD B,A                      ; 015D  47
        JP NZ,EXIT_CODE             ; 015E  C28902
        LD A,D                      ; 0161  7A
        LD (DRV_OPTS),A             ; 0162  32AD07      fejléptetési sebesség: 0-3 = 6, 12, 20, 30 ms
        CALL GET_DRIVE              ; 0165  CD2704
        LD (CPM_DRV),A              ; 0168  32B207      kezdetben a CP/M meghajtó is az aktuális meghajtó
        CALL FIND_FORMDATA          ; 016B  CD0A08      FORMDATA.DAT megkeresése
        CP 0A1h                     ; 016E  FEA1        A1h = nincs meg
        LD E,17h                    ; 0170  1E17        üzenet: "*** Format data file not found"
        JP Z,EXIT_MSG               ; 0172  CA7A02      "Format data file not found", kilépés
        LD B,A                      ; 0175  47
        OR A                        ; 0176  B7
        JP NZ,EXIT_CODE             ; 0177  C28902      más hiba: kilépés ezzel a hibakóddal
        LD DE,DISKERR_VT            ; 017A  119802      lemezhiba-kezelő beállítása
        LD C,83h                    ; 017D  0E83        BDOS 83h: lemezhiba-kezelő
        CALL 05h                    ; 017F  CD0500
        LD A,1                      ; 0182  3E01
        LD (FMT_USEDEF),A           ; 0184  32130C      1 = az alapértelmezett formátum menü nélkül
        CALL LOAD_FORMAT            ; 0187  CDE608      formátumfájl beolvasása és értelmezése
        JR Z,INIT_DRV               ; 018A  280A
        LD B,A                      ; 018C  47
        LD A,E                      ; 018D  7B
        CP 18h                      ; 018E  FE18        18h = hibás formátumfájl
        JP Z,EXIT_MSG               ; 0190  CA7A02
        JP EXIT_CODE                ; 0193  C38902
INIT_DRV:
        CALL GET_VTDRV              ; 0196  CDF703      VT-DOS meghajtó és fizikai egysége
ASK_DRV:
        CALL ASK_CPMDRV             ; 0199  CD4E04      kötelező megadni egy érvényes CP/M meghajtót
        JR Z,MENU_OK                ; 019C  2805
        CALL SHOW_ERR               ; 019E  CD9F03      hibaüzenet, majd újra kérdez
        JR ASK_DRV                  ; 01A1  18F6
MENU_OK:
        XOR A                       ; 01A3  AF          A=0: nincs kiírandó üzenet

;---------------------------------------------------------------------------
; FŐMENÜ
; Belépés: NZ esetén E = kiírandó üzenet száma. Minden művelet ide tér vissza.
;---------------------------------------------------------------------------
MENU:
        LD HL,SILENT                ; 01A4  21AF07
        LD (HL),0                   ; 01A7  3600        mostantól a lemezhibák párbeszédet nyitnak
        CALL NZ,SHOW_ERR            ; 01A9  C49F03      üzenet + várakozás RETURN-re
        LD DE,S_PROMPTAREA          ; 01AC  11D607
        CALL PRINT_STR              ; 01AF  CD9F05
        LD DE,ABORT                 ; 01B2  115A02      megszakításkezelő (CTRL-C, CTRL-ESC, lemezhiba)
        LD C,82h                    ; 01B5  0E82        BDOS 82h: megszakításkezelő
        LD (ABORT_VEC),DE           ; 01B7  ED53E707
        CALL 05h                    ; 01BB  CD0500
        LD E,1Fh                    ; 01BE  1E1F        üzenet: "CP/M drive is"
        CALL PRINT_MSG              ; 01C0  CD9805
        LD A,(CPM_DRV)              ; 01C3  3AB207
        ADD A,40h                   ; 01C6  C640
        LD DE,S_DRV                 ; 01C8  11E907
        LD (DE),A                   ; 01CB  12          meghajtó betűjele a "*:" szövegbe
        CALL PRINT_STR              ; 01CC  CD9F05
        LD E,20h                    ; 01CF  1E20        üzenet: "CP/M type is"
        CALL PRINT_MSG              ; 01D1  CD9805
        LD DE,FORMAT_NAME           ; 01D4  11EC07      a kiválasztott CP/M formátum neve
        CALL PRINT_STR              ; 01D7  CD9F05
        CALL PRINT_CRLF             ; 01DA  CDB005
        CALL GET_VTDRV              ; 01DD  CDF703
        LD HL,SILENT                ; 01E0  21AF07
        SET 0,(HL)                  ; 01E3  CBC6        az útvonal lekérése közben ne legyen hibapárbeszéd
        PUSH HL                     ; 01E5  E5
        CALL SHOW_PATH              ; 01E6  CDC903
        POP HL                      ; 01E9  E1
        RES 0,(HL)                  ; 01EA  CB86
        LD E,23h                    ; 01EC  1E23        üzenet: ""; a menü hat sora (23h-28h üzenet)
        CALL PRINT_MSGLN            ; 01EE  CDA805
        LD E,24h                    ; 01F1  1E24        üzenet: "1) Copy from CP/M to VT-DOS    2) Copy from VT-DOS to CP/M"
        CALL PRINT_MSGLN            ; 01F3  CDA805
        LD E,25h                    ; 01F6  1E25        üzenet: "3) Display CP/M directory      4) Display VT-DOS directory"
        CALL PRINT_MSGLN            ; 01F8  CDA805
        LD E,26h                    ; 01FB  1E26        üzenet: "5) Erase CP/M files            6) Erase VT-DOS files"
        CALL PRINT_MSGLN            ; 01FD  CDA805
        LD E,27h                    ; 0200  1E27        üzenet: "7) Change CP/M drive           8) Change VT-DOS pathname"
        CALL PRINT_MSGLN            ; 0202  CDA805
        LD E,28h                    ; 0205  1E28        üzenet: "9) Change CP/M type            0) EXIT to system"
        CALL PRINT_MSGLN            ; 0207  CDA805
        LD A,19h                    ; 020A  3E19        19h = törlés a sor végéig
        CALL PUTC                   ; 020C  CDBF05
MENU_NOMSG:
        XOR A                       ; 020F  AF

;---------------------------------------------------------------------------
; MENÜPONT BEKÉRÉSE ÉS ELÁGAZÁS
;---------------------------------------------------------------------------
MENU_SEL:
        CALL NZ,SHOW_ERR            ; 0210  C49F03      hiba esetén üzenet
        LD DE,S_PROMPTAREA          ; 0213  11D607
        CALL PRINT_STR              ; 0216  CD9F05
        LD E,29h                    ; 0219  1E29        üzenet: "Select option:"
        CALL PRINT_MSG              ; 021B  CD9805
        CALL GETKEY                 ; 021E  CDD205
        PUSH AF                     ; 0221  F5
        LD DE,S_PROMPTAREA          ; 0222  11D607
        CALL PRINT_STR              ; 0225  CD9F05
        POP AF                      ; 0228  F1
        SUB 30h                     ; 0229  D630        '0' levonása
        JR C,L0254                  ; 022B  3827
        JP Z,MENU_EXIT              ; 022D  CA6610      0) kilépés
        DEC A                       ; 0230  3D
        JP Z,COPY_TO_VT             ; 0231  CAF70C      1) CP/M -> VT-DOS
        DEC A                       ; 0234  3D
        JP Z,COPY_TO_CPM            ; 0235  CA050D      2) VT-DOS -> CP/M
        DEC A                       ; 0238  3D
        JP Z,DIR_CPM                ; 0239  CA1D0F      3) CP/M könyvtár
        DEC A                       ; 023C  3D
        JP Z,DIR_VT                 ; 023D  CA380F      4) VT-DOS könyvtár
        DEC A                       ; 0240  3D
        JP Z,ERA_CPM                ; 0241  CA0E10      5) CP/M törlés
        DEC A                       ; 0244  3D
        JP Z,ERA_VT                 ; 0245  CA1810      6) VT-DOS törlés
        DEC A                       ; 0248  3D
        JP Z,MENU_CPMDRV            ; 0249  CA3E10      7) CP/M meghajtó
        DEC A                       ; 024C  3D
        JP Z,MENU_VTPATH            ; 024D  CA4A10      8) VT-DOS útvonal
        DEC A                       ; 0250  3D
        JP Z,MENU_FORMAT            ; 0251  CA5610      9) CP/M formátum
L0254:
        CALL BEEP                   ; 0254  CDBA05      érvénytelen gomb: csengő
        XOR A                       ; 0257  AF
        JR MENU_SEL                 ; 0258  18B6

;---------------------------------------------------------------------------
; MEGSZAKÍTÁSKEZELŐ
; Belépés: A = ok. F5h, 92h és ADh esetén üzenettel vissza a menübe, másra kilép.
;---------------------------------------------------------------------------
ABORT:
        LD E,1Eh                    ; 025A  1E1E        üzenet: "*** CTRL-ESC pressed"
        CP 0F5h                     ; 025C  FEF5        F5h: CTRL-ESC
        JR Z,ABORT_MSG              ; 025E  2813
        LD E,1Dh                    ; 0260  1E1D        üzenet: "*** CTRL-C pressed"
        CP 92h                      ; 0262  FE92        92h: CTRL-C
        JR Z,ABORT_MSG              ; 0264  280D
        LD E,1Ch                    ; 0266  1E1C        üzenet: "*** Disk operation aborted"
        CP 0ADh                     ; 0268  FEAD        ADh: a felhasználó az Abortot választotta
        JR Z,ABORT_MSG              ; 026A  2807
        PUSH AF                     ; 026C  F5
        CALL SET_DRIVE              ; 026D  CD2F04      A itt a VT-BDOS-nak szánt hibakód, nem meghajtószám: programhiba
        POP BC                      ; 0270  C1          B = hibakód
        JR EXIT_CODE                ; 0271  1816
ABORT_MSG:
        LD SP,LINEBUF               ; 0273  31E806      verem alaphelyzetbe
        OR A                        ; 0276  B7          NZ jelzi, hogy van üzenet
        JP MENU                     ; 0277  C3A401

;---------------------------------------------------------------------------
; KILÉPÉSEK
; EXIT_MSG: E = üzenet, a kilépési kód 1Fh. EXIT_OK: kód 0. EXIT_CODE: kód B-ben.
;---------------------------------------------------------------------------
EXIT_MSG:
        CALL PRINT_CRLF             ; 027A  CDB005
        CALL PRINT_MSG              ; 027D  CD9805
        LD B,1Fh                    ; 0280  061F        kilépési kód
        JR EXIT_CRLF                ; 0282  1802
EXIT_OK:
        LD B,0                      ; 0284  0600
EXIT_CRLF:
        CALL PRINT_CRLF             ; 0286  CDB005
EXIT_CODE:
        LD C,80h                    ; 0289  0E80        BDOS 80h: kilépés hibakóddal
        PUSH BC                     ; 028B  C5
        LD C,82h                    ; 028C  0E82        BDOS 82h: megszakításkezelő
        LD DE,0                     ; 028E  110000      DE=0: a megszakításkezelő visszaállítása
        CALL BDOS_RAW               ; 0291  CDEF05
        POP BC                      ; 0294  C1
        JP BDOS_RAW                 ; 0295  C3EF05      kilépés B kóddal

;---------------------------------------------------------------------------
; VT-DOS LEMEZHIBA-KEZELŐ
; A rendszer hívja (83h funkcióval beállítva).
;---------------------------------------------------------------------------
DISKERR_VT:
        LD C,0                      ; 0298  0E00        C=0: VT-DOS meghajtó hibája
        PUSH IY                     ; 029A  FDE5
        CALL DISKERR                ; 029C  CDA202
        POP IY                      ; 029F  FDE1
        RET                         ; 02A1  C9

;---------------------------------------------------------------------------
; KÖZÖS LEMEZHIBA-PÁRBESZÉD
; Be: B = hibakód, C = 0 VT-DOS / nem 0 CP/M meghajtó, A = 0 ha az Ignore is választható.
; Ki: A = 1 megszakítás, 2 ismétlés, 3 kihagyás.
;---------------------------------------------------------------------------
DISKERR:
        LD (NO_IGNORE),A            ; 02A2  32B007
        LD HL,SILENT                ; 02A5  21AF07
        BIT 0,(HL)                  ; 02A8  CB46        néma mód?
        LD A,1                      ; 02AA  3E01        igen: azonnal megszakítás
        RET NZ                      ; 02AC  C0
        LD DE,S_ERRAREA             ; 02AD  11CA07
        CALL PRINT_STR              ; 02B0  CD9F05
        LD A,B                      ; 02B3  78
        CP 0B2h                     ; 02B4  FEB2        B2h: .WDRV, a MAPDISK lemezcserét kér
        LD E,10                     ; 02B6  1E0A        üzenet: "Insert disk for"
        JR Z,L02D2                  ; 02B8  2818
        CALL FIND_MSG               ; 02BA  CDD21A      hibakódhoz tartozó szöveg
        EX DE,HL                    ; 02BD  EB
        JR NC,L02CC                 ; 02BE  300C
        LD E,6                      ; 02C0  1E06        üzenet: "Error"
        CALL PRINT_MSG              ; 02C2  CD9805
        LD L,B                      ; 02C5  68          nincs szöveg: "Error " és a kód tízes számrendszerben
        LD H,0                      ; 02C6  2600
        CALL PRINT_DEC              ; 02C8  CD0605
        SCF                         ; 02CB  37
L02CC:
        CALL NC,PRINT_STR           ; 02CC  D49F05
        LD E,1                      ; 02CF  1E01        üzenet: "--"; " -- "
        SCF                         ; 02D1  37
L02D2:
        PUSH AF                     ; 02D2  F5
        CALL PRINT_MSG              ; 02D3  CD9805
        LD A,C                      ; 02D6  79
        OR A                        ; 02D7  B7
        LD E,2                      ; 02D8  1E02        üzenet: "CP/M drive"
        JR NZ,L02DE                 ; 02DA  2002
        LD E,3                      ; 02DC  1E03        üzenet: "VT-DOS drive"
L02DE:
        CALL PRINT_MSG              ; 02DE  CD9805
        CALL PRINT_CRLF             ; 02E1  CDB005
        POP AF                      ; 02E4  F1
        PUSH AF                     ; 02E5  F5
        LD E,13                     ; 02E6  1E0D        üzenet: "Press RETURN to continue..."; lemezcserénél "Press RETURN"
        JR NC,L02F4                 ; 02E8  300A
        LD A,(NO_IGNORE)            ; 02EA  3AB007
        OR A                        ; 02ED  B7          választható a kihagyás?
        LD E,4                      ; 02EE  1E04        üzenet: "Abort, Retry or Ignore (A/R/I)?"
        JR Z,L02F4                  ; 02F0  2802
        LD E,5                      ; 02F2  1E05        üzenet: "Abort or Retry (A/R)?"
L02F4:
        CALL PRINT_MSG              ; 02F4  CD9805
DISKERR_KEY:
        CALL BEEP                   ; 02F7  CDBA05      csengő, majd gomb
        CALL GETKEY                 ; 02FA  CDD205
        LD L,A                      ; 02FD  6F
        POP AF                      ; 02FE  F1
        PUSH AF                     ; 02FF  F5
        JR C,L030B                  ; 0300  3809
        LD A,L                      ; 0302  7D
        CP 13                       ; 0303  FE0D        lemezcserénél csak a RETURN jó
        JR NZ,DISKERR_KEY           ; 0305  20F0
        LD H,2                      ; 0307  2602        2 = ismétlés
        JR L031E                    ; 0309  1813
L030B:
        LD H,0                      ; 030B  2600
        LD A,7                      ; 030D  3E07        7. üzenet: "Aa"
        CALL KEY_IN_MSG             ; 030F  CD2703
        LD A,8                      ; 0312  3E08        8. üzenet: "Rr"
        CALL NC,KEY_IN_MSG          ; 0314  D42703
        LD A,9                      ; 0317  3E09        9. üzenet: "Ii"
        CALL NC,KEY_IN_MSG          ; 0319  D42703
        JR NC,DISKERR_KEY           ; 031C  30D9
L031E:
        POP AF                      ; 031E  F1
        LD DE,S_ERRAREA             ; 031F  11CA07
        CALL PRINT_STR              ; 0322  CD9F05
        LD A,H                      ; 0325  7C
        RET                         ; 0326  C9

;---------------------------------------------------------------------------
; GOMB KERESÉSE EGY ÜZENET BETŰI KÖZÖTT
; Be: A = üzenet, L = gomb. Ki: CY=1 ha benne van; H minden hívásnál eggyel nő.
;---------------------------------------------------------------------------
KEY_IN_MSG:
        INC H                       ; 0327  24
        PUSH HL                     ; 0328  E5
        CALL FIND_MSG               ; 0329  CDD21A
        EX DE,HL                    ; 032C  EB
        POP HL                      ; 032D  E1
L032E:
        LD A,(DE)                   ; 032E  1A
        OR A                        ; 032F  B7
        RET Z                       ; 0330  C8
        INC DE                      ; 0331  13
        CP L                        ; 0332  BD
        JR NZ,L032E                 ; 0333  20F9
        SCF                         ; 0335  37
        RET                         ; 0336  C9

;---------------------------------------------------------------------------
; CP/M LEMEZ BEKÉRÉSE, HA KELL
; Akkor kér cserét, ha a két oldal ugyanazt a fizikai egységet használja.
;---------------------------------------------------------------------------
NEED_CPM:
        PUSH AF                     ; 0337  F5
        PUSH BC                     ; 0338  C5
        LD A,(ASK_CPM_DISK)         ; 0339  3AB507
        OR A                        ; 033C  B7
        JR Z,L0359                  ; 033D  281A
        PUSH DE                     ; 033F  D5
        LD DE,S_ERRAREA             ; 0340  11CA07
        CALL PRINT_STR              ; 0343  CD9F05
        LD E,11                     ; 0346  1E0B        üzenet: "Insert CP/M disk and press RETURN"
        CALL PRINT_MSG              ; 0348  CD9805
        CALL GETKEY                 ; 034B  CDD205
        LD DE,S_ERRAREA             ; 034E  11CA07
        CALL PRINT_STR              ; 0351  CD9F05
        XOR A                       ; 0354  AF
        LD (ASK_CPM_DISK),A         ; 0355  32B507
        POP DE                      ; 0358  D1
L0359:
        LD A,(CPM_UNIT)             ; 0359  3AB107
        LD B,A                      ; 035C  47
        LD A,(VT_UNIT)              ; 035D  3AB307
        CP B                        ; 0360  B8          azonos fizikai egység?
        JR NZ,L0368                 ; 0361  2005
        LD A,0FFh                   ; 0363  3EFF
        LD (ASK_VT_DISK),A          ; 0365  32B607      akkor legközelebb a VT-DOS lemezt kell kérni
L0368:
        POP BC                      ; 0368  C1
        POP AF                      ; 0369  F1
        RET                         ; 036A  C9

;---------------------------------------------------------------------------
; VT-DOS LEMEZ BEKÉRÉSE, HA KELL
;---------------------------------------------------------------------------
NEED_VT:
        PUSH AF                     ; 036B  F5
        PUSH BC                     ; 036C  C5
        LD A,(ASK_VT_DISK)          ; 036D  3AB607
        OR A                        ; 0370  B7
        JR Z,L038D                  ; 0371  281A
        PUSH DE                     ; 0373  D5
        LD DE,S_ERRAREA             ; 0374  11CA07
        CALL PRINT_STR              ; 0377  CD9F05
        LD E,12                     ; 037A  1E0C        üzenet: "Insert VT-DOS disk and press RETURN"
        CALL PRINT_MSG              ; 037C  CD9805
        CALL GETKEY                 ; 037F  CDD205
        LD DE,S_ERRAREA             ; 0382  11CA07
        CALL PRINT_STR              ; 0385  CD9F05
        XOR A                       ; 0388  AF
        LD (ASK_VT_DISK),A          ; 0389  32B607
        POP DE                      ; 038C  D1
L038D:
        LD A,(CPM_UNIT)             ; 038D  3AB107
        LD B,A                      ; 0390  47
        LD A,(VT_UNIT)              ; 0391  3AB307
        CP B                        ; 0394  B8
        JR NZ,L039C                 ; 0395  2005
        LD A,0FFh                   ; 0397  3EFF
        LD (ASK_CPM_DISK),A         ; 0399  32B507      legközelebb a CP/M lemezt kell kérni
L039C:
        POP BC                      ; 039C  C1
        POP AF                      ; 039D  F1
        RET                         ; 039E  C9

;---------------------------------------------------------------------------
; ÜZENET KIÍRÁSA ÉS VÁRAKOZÁS RETURN-RE
; Be: E = üzenet száma.
;---------------------------------------------------------------------------
SHOW_ERR:
        PUSH DE                     ; 039F  D5
        LD DE,S_PROMPTAREA          ; 03A0  11D607
        CALL PRINT_STR              ; 03A3  CD9F05
        LD DE,S_ERRAREA             ; 03A6  11CA07
        CALL PRINT_STR              ; 03A9  CD9F05
        POP DE                      ; 03AC  D1
        CALL PRINT_MSG              ; 03AD  CD9805
        CALL PRINT_CRLF             ; 03B0  CDB005
        LD E,13                     ; 03B3  1E0D        üzenet: "Press RETURN to continue..."
        CALL PRINT_MSG              ; 03B5  CD9805
L03B8:
        CALL BEEP                   ; 03B8  CDBA05
        CALL GETKEY                 ; 03BB  CDD205
        CP 13                       ; 03BE  FE0D        RETURN?
        JR NZ,L03B8                 ; 03C0  20F6
        LD DE,S_ERRAREA             ; 03C2  11CA07
        CALL PRINT_STR              ; 03C5  CD9F05
        RET                         ; 03C8  C9

;---------------------------------------------------------------------------
; VT-DOS ÚTVONAL KIÍRÁSA
; Ki: Z = rendben, NZ = érvénytelen útvonal.
;---------------------------------------------------------------------------
SHOW_PATH:
        LD A,(VT_DRV)               ; 03C9  3AB407
        LD B,A                      ; 03CC  47
        CALL GET_PATH               ; 03CD  CD0804
        JR Z,L03DB                  ; 03D0  2809
        LD E,22h                    ; 03D2  1E22        üzenet: "VT-DOS pathname is invalid"
        CALL PRINT_MSG              ; 03D4  CD9805
        LD A,0FFh                   ; 03D7  3EFF
        OR A                        ; 03D9  B7
        RET                         ; 03DA  C9
L03DB:
        LD E,21h                    ; 03DB  1E21        üzenet: "VT-DOS pathname is"
        CALL PRINT_MSG              ; 03DD  CD9805
        LD A,(VT_DRV)               ; 03E0  3AB407
        LD DE,S_ROOT                ; 03E3  110608
        ADD A,40h                   ; 03E6  C640
        LD (DE),A                   ; 03E8  12
        CALL PRINT_STR              ; 03E9  CD9F05
        EX DE,HL                    ; 03EC  EB
        CALL PRINT_STR              ; 03ED  CD9F05
        LD A,19h                    ; 03F0  3E19
        CALL PUTC                   ; 03F2  CDBF05
        XOR A                       ; 03F5  AF
        RET                         ; 03F6  C9

;---------------------------------------------------------------------------
; AKTUÁLIS VT-DOS MEGHAJTÓ ÉS FIZIKAI EGYSÉGE
;---------------------------------------------------------------------------
GET_VTDRV:
        CALL GET_DRIVE              ; 03F7  CD2704
        LD (VT_DRV),A               ; 03FA  32B407
        LD B,A                      ; 03FD  47
        LD A,16h                    ; 03FE  3E16        FISH 16h: logikai meghajtó -> aktuális egység
        CALL FISH_RAW               ; 0400  CDFB05
        LD A,C                      ; 0403  79
        LD (VT_UNIT),A              ; 0404  32B307
        RET                         ; 0407  C9

;---------------------------------------------------------------------------
; AKTUÁLIS KÖNYVTÁR LEKÉRÉSE
; Be: B = meghajtó. Ki: HL = PATHBUF, Z = rendben.
;---------------------------------------------------------------------------
GET_PATH:
        LD A,3                      ; 0408  3E03        FISH 03h: aktuális könyvtár
        CALL FISH_VT                ; 040A  CDF805
        RET NZ                      ; 040D  C0
        DI                          ; 040E  F3          a visszakapott szöveg a bővítőmemóriában van,
        LD A,0F0h                   ; 040F  3EF0
        OUT (02h),A                 ; 0411  D302        ezért a 3. lapra azt lapozza (U0,U1,U2,EXT)
        LD DE,PATHBUF               ; 0413  113B07
L0416:
        LD A,(HL)                   ; 0416  7E
        LD (DE),A                   ; 0417  12
        INC HL                      ; 0418  23
        INC DE                      ; 0419  13
        OR A                        ; 041A  B7
        JR NZ,L0416                 ; 041B  20F9
        LD A,0B0h                   ; 041D  3EB0
        OUT (02h),A                 ; 041F  D302        vissza: 3. lap = U3
        EI                          ; 0421  FB
        LD HL,PATHBUF               ; 0422  213B07
        XOR A                       ; 0425  AF
        RET                         ; 0426  C9

;---------------------------------------------------------------------------
; AKTUÁLIS MEGHAJTÓ: A = D = 1 (A:), 2 (B:) ...
;---------------------------------------------------------------------------
GET_DRIVE:
        LD C,19h                    ; 0427  0E19        BDOS 19h: aktuális meghajtó
        CALL 05h                    ; 0429  CD0500
        INC A                       ; 042C  3C
        LD D,A                      ; 042D  57
        RET                         ; 042E  C9

;---------------------------------------------------------------------------
; MEGHAJTÓVÁLTÁS: A = 1 (A:), 2 (B:) ...
;---------------------------------------------------------------------------
SET_DRIVE:
        LD E,A                      ; 042F  5F
        DEC E                       ; 0430  1D
        LD C,14                     ; 0431  0E0E        BDOS 0Eh: meghajtó kiválasztása
        JP 05h                      ; 0433  C30500

;---------------------------------------------------------------------------
; CP/M OLDAL ELŐKÉSZÍTÉSE
; A lemez felismerése, foglaltsági térkép felépítése. Ki: NZ = hiba, E = üzenet.
;---------------------------------------------------------------------------
SEL_CPM:
        XOR A                       ; 0436  AF
        LD (SIDE),A                 ; 0437  32B807      SIDE=0: a forrás a CP/M oldal
        LD C,14                     ; 043A  0E0E        BDOS 0Eh: meghajtó kiválasztása
        CALL BDOS_CPM               ; 043C  CDF205
        LD E,11h                    ; 043F  1E11        üzenet: "*** Cannot access CP/M disk"
        OR A                        ; 0441  B7
        RET                         ; 0442  C9

;---------------------------------------------------------------------------
; VT-DOS OLDAL ELŐKÉSZÍTÉSE
; Ki: NZ = az útvonal nem érhető el, E = üzenet.
;---------------------------------------------------------------------------
SEL_VT:
        LD A,0FFh                   ; 0443  3EFF
        LD (SIDE),A                 ; 0445  32B807      SIDE=FFh: a forrás a VT-DOS oldal
        CALL SHOW_PATH              ; 0448  CDC903
        LD E,10h                    ; 044B  1E10        üzenet: "*** Cannot access VT-DOS disk"
        RET                         ; 044D  C9

;---------------------------------------------------------------------------
; 7) CP/M MEGHAJTÓ BEKÉRÉSE
; Üres válasz: marad a korábbi. Ki: NZ = hiba, E = üzenet.
;---------------------------------------------------------------------------
ASK_CPMDRV:
        LD E,38h                    ; 044E  1E38        üzenet: "Enter CP/M drive name:"
        CALL PRINT_MSG              ; 0450  CD9805
        CALL READ_LINE              ; 0453  CD6505
        LD A,(CPM_DRV)              ; 0456  3AB207
        LD B,A                      ; 0459  47
        LD A,(HL)                   ; 045A  7E
        CALL UPCASE                 ; 045B  CDE61A
        SUB 41h                     ; 045E  D641        'A' levonása
        JR C,L046F                  ; 0460  380D
        CP 1Ah                      ; 0462  FE1A
        JR NC,L046F                 ; 0464  3009
        LD B,A                      ; 0466  47
        INC B                       ; 0467  04          B = 1..26
        INC HL                      ; 0468  23
        LD A,(HL)                   ; 0469  7E
        CP 3Ah                      ; 046A  FE3A        ':' elhagyható
        JR NZ,L046F                 ; 046C  2001
        INC HL                      ; 046E  23
L046F:
        LD A,(HL)                   ; 046F  7E
        OR A                        ; 0470  B7          maradt még szöveg: hibás
        JR NZ,CPMDRV_BAD            ; 0471  202D
        PUSH BC                     ; 0473  C5
        LD A,16h                    ; 0474  3E16        FISH 16h: logikai meghajtó -> aktuális egység
        CALL FISH_RAW               ; 0476  CDFB05
        POP DE                      ; 0479  D1
        JR NZ,CPMDRV_BAD            ; 047A  2024
        LD A,C                      ; 047C  79
        DEC A                       ; 047D  3D
        CP 4                        ; 047E  FE04        csak az 1-4. fizikai egység használható
        JR NC,CPMDRV_BAD            ; 0480  301E
        LD A,D                      ; 0482  7A
        LD (CPM_DRV),A              ; 0483  32B207
        LD A,C                      ; 0486  79
        LD (CPM_UNIT),A             ; 0487  32B107
        LD A,(VT_UNIT)              ; 048A  3AB307
        CP C                        ; 048D  B9          azonos a VT-DOS egységével?
        JR Z,L0496                  ; 048E  2806
        XOR A                       ; 0490  AF
        LD (ASK_CPM_DISK),A         ; 0491  32B507
        JR L049E                    ; 0494  1808
L0496:
        LD A,0FFh                   ; 0496  3EFF        igen: mindkét lemezt be kell majd kérni
        LD (ASK_CPM_DISK),A         ; 0498  32B507
        LD (ASK_VT_DISK),A          ; 049B  32B607
L049E:
        XOR A                       ; 049E  AF
        RET                         ; 049F  C9
CPMDRV_BAD:
        LD E,14                     ; 04A0  1E0E        üzenet: "*** Invalid CP/M drive"
        LD A,0FFh                   ; 04A2  3EFF
        OR A                        ; 04A4  B7
        RET                         ; 04A5  C9

;---------------------------------------------------------------------------
; 8) VT-DOS MEGHAJTÓ ÉS ÚTVONAL BEKÉRÉSE
;---------------------------------------------------------------------------
ASK_VTPATH:
        LD E,39h                    ; 04A6  1E39        üzenet: "Enter VT-DOS drive and path name:"
        CALL PRINT_MSG              ; 04A8  CD9805
        LD HL,PATHBLK               ; 04AB  217C07
        LD B,30h                    ; 04AE  0630
L04B0:
        LD (HL),0                   ; 04B0  3600
        INC HL                      ; 04B2  23
        DJNZ L04B0                  ; 04B3  10FB
        CALL READ_LINE              ; 04B5  CD6505      sor beolvasása, HL = szöveg
        LD DE,PATHBLK               ; 04B8  117C07
        LD C,1                      ; 04BB  0E01        C=1: az utolsó név is az útvonalban marad
        LD A,1                      ; 04BD  3E01        FISH 01h: útvonalnév elemzése
        CALL FISH_RAW               ; 04BF  CDFB05
        JR NZ,VTPATH_BAD            ; 04C2  203C
        LD A,C                      ; 04C4  79          a lezáró karakternek szövegvégnek kell lennie
        OR A                        ; 04C5  B7
        JR NZ,VTPATH_BAD            ; 04C6  2038
        LD A,(0783h)                ; 04C8  3A8307      meghajtószám a FISH FCB 7. bájtjából
        LD (VT_DRV),A               ; 04CB  32B407
        LD B,A                      ; 04CE  47
        LD A,16h                    ; 04CF  3E16        FISH 16h: logikai meghajtó -> aktuális egység
        PUSH HL                     ; 04D1  E5
        CALL FISH_RAW               ; 04D2  CDFB05
        POP HL                      ; 04D5  E1
        LD A,C                      ; 04D6  79
        LD (VT_UNIT),A              ; 04D7  32B307
        OR A                        ; 04DA  B7
        JR Z,VTPATH_BAD             ; 04DB  2823        0: nem valódi lemezegység
        LD A,(CPM_UNIT)             ; 04DD  3AB107
        CP C                        ; 04E0  B9
        JR Z,L04E9                  ; 04E1  2806
        XOR A                       ; 04E3  AF
        LD (ASK_VT_DISK),A          ; 04E4  32B607
        JR L04F1                    ; 04E7  1808
L04E9:
        LD A,0FFh                   ; 04E9  3EFF
        LD (ASK_CPM_DISK),A         ; 04EB  32B507
        LD (ASK_VT_DISK),A          ; 04EE  32B607
L04F1:
        LD A,2                      ; 04F1  3E02        FISH 02h: könyvtárváltás
        CALL FISH_VT                ; 04F3  CDF805
        JR NZ,VTPATH_BAD            ; 04F6  2008
        LD A,(0783h)                ; 04F8  3A8307
        CALL SET_DRIVE              ; 04FB  CD2F04      legyen ez az aktuális meghajtó is
        XOR A                       ; 04FE  AF
        RET                         ; 04FF  C9
VTPATH_BAD:
        LD E,15                     ; 0500  1E0F        üzenet: "*** Invalid VT-DOS pathname"
        LD A,0FFh                   ; 0502  3EFF
        OR A                        ; 0504  B7
        RET                         ; 0505  C9

;---------------------------------------------------------------------------
; HL KIÍRÁSA ÖT HELYEN, TÍZES SZÁMRENDSZERBEN
; A vezető nullák helyén A=0 megy ki; az utolsó osztó (1) páratlan, ezért a 0 mindig látszik.
;---------------------------------------------------------------------------
PRINT_DEC:
        PUSH DE                     ; 0506  D5
        PUSH BC                     ; 0507  C5
        PUSH IX                     ; 0508  DDE5
        LD DE,DEC_TAB               ; 050A  113605
        LD B,5                      ; 050D  0605
        LD C,0                      ; 050F  0E00
L0511:
        EX DE,HL                    ; 0511  EB
        BIT 0,(HL)                  ; 0512  CB46
        JR Z,L0518                  ; 0514  2802
        LD C,30h                    ; 0516  0E30        innentől a nulla is számjegy
L0518:
        PUSH BC                     ; 0518  C5
        LD C,(HL)                   ; 0519  4E
        INC HL                      ; 051A  23
        LD B,(HL)                   ; 051B  46
        INC HL                      ; 051C  23
        EX DE,HL                    ; 051D  EB
        XOR A                       ; 051E  AF
L051F:
        SBC HL,BC                   ; 051F  ED42
        INC A                       ; 0521  3C
        JR NC,L051F                 ; 0522  30FB
        ADD HL,BC                   ; 0524  09
        POP BC                      ; 0525  C1
        DEC A                       ; 0526  3D
        JR Z,L052B                  ; 0527  2802
        LD C,30h                    ; 0529  0E30
L052B:
        ADD A,C                     ; 052B  81
        CALL PUTC                   ; 052C  CDBF05
        DJNZ L0511                  ; 052F  10E0
        POP IX                      ; 0531  DDE1
        POP BC                      ; 0533  C1
        POP DE                      ; 0534  D1
        RET                         ; 0535  C9

; osztók: 10000, 1000, 100, 10, 1
DEC_TAB:
        DW 10000                    ; 0536
        DW 1000                     ; 0538
        DW 100                      ; 053A
        DW 10                       ; 053C
        DW 1                        ; 053E

;---------------------------------------------------------------------------
; KURZOR KI (ESC x5), HA MÉG LÁTSZIK
;---------------------------------------------------------------------------
CURSOR_OFF:
        LD A,(CURS_HIDDEN)          ; 0540  3AB707
        OR A                        ; 0543  B7
        RET NZ                      ; 0544  C0
        LD A,0FFh                   ; 0545  3EFF
        LD (CURS_HIDDEN),A          ; 0547  32B707
        PUSH DE                     ; 054A  D5
        LD DE,S_CUROFF              ; 054B  11BD07
        CALL PRINT_STR              ; 054E  CD9F05
        POP DE                      ; 0551  D1
        RET                         ; 0552  C9

;---------------------------------------------------------------------------
; KURZOR BE (ESC y5), HA REJTVE VAN
;---------------------------------------------------------------------------
CURSOR_ON:
        LD A,(CURS_HIDDEN)          ; 0553  3AB707
        OR A                        ; 0556  B7
        RET Z                       ; 0557  C8
        PUSH DE                     ; 0558  D5
        LD DE,S_CURON               ; 0559  11B907
        CALL PRINT_STR              ; 055C  CD9F05
        POP DE                      ; 055F  D1
        XOR A                       ; 0560  AF
        LD (CURS_HIDDEN),A          ; 0561  32B707
        RET                         ; 0564  C9

;---------------------------------------------------------------------------
; SOR BEOLVASÁSA
; Ki: HL = az első nem szóköz karakter; a végéről is levágja a szóközt és TAB-ot, 0-val zár.
;---------------------------------------------------------------------------
READ_LINE:
        CALL CURSOR_ON              ; 0565  CD5305
        LD HL,LINEBUF               ; 0568  21E806
        LD (HL),50h                 ; 056B  3650        legfeljebb 80 karakter
        EX DE,HL                    ; 056D  EB
        LD C,10                     ; 056E  0E0A        BDOS 0Ah: sorbevitel
        CALL BDOS_RAW               ; 0570  CDEF05
        LD HL,06E9h                 ; 0573  21E906
        LD E,(HL)                   ; 0576  5E
        LD (HL),0FFh                ; 0577  36FF        az első karakter elé FFh őrjel
        LD D,0                      ; 0579  1600
        ADD HL,DE                   ; 057B  19
        INC HL                      ; 057C  23
L057D:
        DEC HL                      ; 057D  2B
        LD A,(HL)                   ; 057E  7E
        CP 20h                      ; 057F  FE20
        JR Z,L057D                  ; 0581  28FA
        CP 9                        ; 0583  FE09
        JR Z,L057D                  ; 0585  28F6
        INC HL                      ; 0587  23
        LD (HL),0                   ; 0588  3600
        LD HL,06E9h                 ; 058A  21E906
L058D:
        INC HL                      ; 058D  23
        LD A,(HL)                   ; 058E  7E
        CP 20h                      ; 058F  FE20
        JR Z,L058D                  ; 0591  28FA
        CP 9                        ; 0593  FE09
        JR Z,L058D                  ; 0595  28F6
        RET                         ; 0597  C9

;---------------------------------------------------------------------------
; E SORSZÁMÚ ÜZENET KIÍRÁSA
;---------------------------------------------------------------------------
PRINT_MSG:
        PUSH HL                     ; 0598  E5
        LD A,E                      ; 0599  7B
        CALL FIND_MSG               ; 059A  CDD21A
        EX DE,HL                    ; 059D  EB
        POP HL                      ; 059E  E1

;---------------------------------------------------------------------------
; DE-N ÁLLÓ, 0-VAL ZÁRT SZÖVEG KIÍRÁSA
;---------------------------------------------------------------------------
PRINT_STR:
        LD A,(DE)                   ; 059F  1A
        OR A                        ; 05A0  B7
        RET Z                       ; 05A1  C8
        INC DE                      ; 05A2  13
        CALL PUTC                   ; 05A3  CDBF05
        JR PRINT_STR                ; 05A6  18F7

;---------------------------------------------------------------------------
; E ÜZENET, SORVÉG TÖRLÉSE, ÚJ SOR
;---------------------------------------------------------------------------
PRINT_MSGLN:
        CALL PRINT_MSG              ; 05A8  CD9805
        LD A,19h                    ; 05AB  3E19
        CALL PUTC                   ; 05AD  CDBF05
PRINT_CRLF:
        LD A,13                     ; 05B0  3E0D
        CALL PUTC                   ; 05B2  CDBF05
        LD A,10                     ; 05B5  3E0A
        JP PUTC                     ; 05B7  C3BF05
BEEP:
        LD A,7                      ; 05BA  3E07
        JP PUTC                     ; 05BC  C3BF05

;---------------------------------------------------------------------------
; A KARAKTER KIÍRÁSA (közvetlen konzol, regiszterek megmaradnak)
;---------------------------------------------------------------------------
PUTC:
        PUSH HL                     ; 05BF  E5
        PUSH DE                     ; 05C0  D5
        PUSH BC                     ; 05C1  C5
        PUSH AF                     ; 05C2  F5
        CALL CURSOR_OFF             ; 05C3  CD4005
        POP AF                      ; 05C6  F1
        LD C,6                      ; 05C7  0E06        BDOS 06h: közvetlen konzol
        LD E,A                      ; 05C9  5F
        CALL 05h                    ; 05CA  CD0500
        POP BC                      ; 05CD  C1
        POP DE                      ; 05CE  D1
        POP HL                      ; 05CF  E1
        RET                         ; 05D0  C9
        JP (HL)                     ; 05D1  E9          ide semmi sem hivatkozik

;---------------------------------------------------------------------------
; GOMB BEOLVASÁSA VISSZHANG NÉLKÜL
; Addig olvas, amíg van várakozó karakter: az utolsót adja vissza.
;---------------------------------------------------------------------------
GETKEY:
        PUSH HL                     ; 05D2  E5
        PUSH DE                     ; 05D3  D5
        PUSH BC                     ; 05D4  C5
        CALL CURSOR_ON              ; 05D5  CD5305
L05D8:
        LD C,11                     ; 05D8  0E0B        BDOS 0Bh: konzolállapot
        CALL 05h                    ; 05DA  CD0500
        PUSH AF                     ; 05DD  F5
        LD C,8                      ; 05DE  0E08        BDOS 08h: gomb visszhang nélkül
        CALL 05h                    ; 05E0  CD0500
        LD H,A                      ; 05E3  67
        POP AF                      ; 05E4  F1
        JR NZ,L05D8                 ; 05E5  20F1
        LD A,H                      ; 05E7  7C
        POP BC                      ; 05E8  C1
        POP DE                      ; 05E9  D1
        POP HL                      ; 05EA  E1
        RET                         ; 05EB  C9

;---------------------------------------------------------------------------
; HÍVÁSI KAPUK
; BDOS_VT: BDOS, előtte szükség esetén VT-DOS lemezt kér. BDOS_RAW: BDOS közvetlenül.
; BDOS_CPM: a saját CP/M kezelő, előtte szükség esetén CP/M lemezt kér.
;---------------------------------------------------------------------------
BDOS_VT:
        CALL NEED_VT                ; 05EC  CD6B03
BDOS_RAW:
        JP 05h                      ; 05EF  C30500
BDOS_CPM:
        CALL NEED_CPM               ; 05F2  CD3703
        JP CPM_BDOS                 ; 05F5  C3F91A

;---------------------------------------------------------------------------
; FISH HÍVÁS (A = funkció)
; FISH_VT előtte szükség esetén VT-DOS lemezt kér. Ki: A = hibakód, Z = rendben.
;---------------------------------------------------------------------------
FISH_VT:
        CALL NEED_VT                ; 05F8  CD6B03
FISH_RAW:
        PUSH IY                     ; 05FB  FDE5
        CALL 08h                    ; 05FD  CD0800
        POP IY                      ; 0600  FDE1
        CP 0F5h                     ; 0602  FEF5        CTRL-ESC
        JP Z,ABORT                  ; 0604  CA5A02
        CP 0ADh                     ; 0607  FEAD        megszakított lemezművelet
        JR NZ,L0615                 ; 0609  200A
        PUSH HL                     ; 060B  E5
        LD HL,SILENT                ; 060C  21AF07
        BIT 0,(HL)                  ; 060F  CB46        néma módban a hívó kapja a hibát
        POP HL                      ; 0611  E1
        JP Z,ABORT                  ; 0612  CA5A02
L0615:
        OR A                        ; 0615  B7
        RET                         ; 0616  C9

;---------------------------------------------------------------------------
; DISKIO HÍVÁS (közvetlen szektorművelet)
; Be: A = művelet, B = egység bitmaszkja, C = oldal, D = sáv, E = szektor, H = kapcsolók, L = 1, IX = puffer.
;---------------------------------------------------------------------------
DISKIO:
        PUSH IY                     ; 0617  FDE5
        CALL 10h                    ; 0619  CD1000
        POP IY                      ; 061C  FDE1
        OR A                        ; 061E  B7
        RET                         ; 061F  C9

;---------------------------------------------------------------------------
; MUNKATERÜLET
; A verem 06E8h-tól lefelé nő.
;---------------------------------------------------------------------------
STACK_AREA:
        DS 200,0                    ; 0620

; sorpuffer: hossz, tényleges hossz, szöveg
LINEBUF:
        DS 83,0                     ; 06E8

; az aktuális VT-DOS könyvtár neve
PATHBUF:
        DS 65,0                     ; 073B

; 48 bájtos FISH FCB az útvonal elemzéséhez (+7 = meghajtószám)
PATHBLK:
        DS 48,0                     ; 077C

; induló meghajtó (csak írja a program)
START_DRV:
        DB 00h                      ; 07AC

; a STEP_RATE rendszerváltozó értéke; alsó 2 bitje a DISKIO H regiszterébe kerül
DRV_OPTS:
        DB 00h,00h                  ; 07AD

; bit 0 = 1: nincs hibapárbeszéd
SILENT:
        DB 00h                      ; 07AF

; nem 0: az Ignore nem választható
NO_IGNORE:
        DB 00h                      ; 07B0

; CP/M meghajtó fizikai egysége (1-4)
CPM_UNIT:
        DB 00h                      ; 07B1

; CP/M meghajtó száma (1=A)
CPM_DRV:
        DB 00h                      ; 07B2

; VT-DOS meghajtó fizikai egysége
VT_UNIT:
        DB 00h                      ; 07B3

; VT-DOS meghajtó száma (1=A)
VT_DRV:
        DB 00h                      ; 07B4

; FFh: a következő CP/M művelet előtt lemezt kell kérni
ASK_CPM_DISK:
        DB 00h                      ; 07B5

; FFh: a következő VT-DOS művelet előtt lemezt kell kérni
ASK_VT_DISK:
        DB 00h                      ; 07B6

; FFh: a kurzor rejtve
CURS_HIDDEN:
        DB 00h                      ; 07B7

; 0: a forrás CP/M; FFh: a forrás VT-DOS
SIDE:
        DB 00h                      ; 07B8

; ESC y5: kurzor be
S_CURON:
        DB 1Bh,"y5",00h             ; 07B9

; ESC x5: kurzor ki
S_CUROFF:
        DB 1Bh,"x5",00h             ; 07BD

; ESC u-7, majd kurzor a 23. sor elejére: új sor a listában
S_LISTLINE:
        DB 1Bh,"u-7",1Bh,"Y7 ",00h  ; 07C1

; a 9-10. sor törlése, kurzor a 9. sorba
S_ERRAREA:
        DB 1Bh,"Y) ",19h,0Ah,19h,1Bh,"Y)%",00h; 07CA

; a 11-12. sor törlése
S_PROMPTAREA:
        DB 1Bh,"Y+ ",19h,0Ah,19h,00h; 07D6

; három szóköz
S_SPACES:
        DB "   ",00h                ; 07DE

; kurzor a 23. sorba
S_GOTOCOL:
        DB 1Bh,"Y7"                 ; 07E2

; oszlop (+20h)
S_COL:
        DB " ",00h                  ; 07E5

; az érvényes megszakításkezelő címe (a CP/M kezelő ezt hívja)
ABORT_VEC:
        DB 00h,00h                  ; 07E7

; "meghajtó:"
S_DRV:
        DB "*:",00h                 ; 07E9

; a kiválasztott formátum neve
FORMAT_NAME:
        DS 26,0                     ; 07EC

; "meghajtó:\"
S_ROOT:
        DB "*:",5Ch,00h             ; 0806

;---------------------------------------------------------------------------
; FORMÁTUMFÁJL MEGKERESÉSE
; A parancssorban megadható fájl vagy könyvtár; alapértelmezett név: FORMDATA.DAT.
; Ha nincs útvonal megadva és az aktuális könyvtárban sincs meg, a 003Eh-n lévő mutató
; által jelölt útvonalon is keresi. Ki: A = 0 vagy hibakód.
;---------------------------------------------------------------------------
FIND_FORMDATA:
        LD HL,INFO1                 ; 080A  21660B
        LD B,30h                    ; 080D  0630
L080F:
        LD (HL),0                   ; 080F  3600
        INC HL                      ; 0811  23
        DJNZ L080F                  ; 0812  10FB
        LD DE,80h                   ; 0814  118000      parancssor: hossz + szöveg
        LD A,(DE)                   ; 0817  1A
        INC DE                      ; 0818  13
        LD L,A                      ; 0819  6F
        LD H,0                      ; 081A  2600
        ADD HL,DE                   ; 081C  19
        LD (HL),0                   ; 081D  3600        0 a végére
        EX DE,HL                    ; 081F  EB
L0820:
        LD A,(HL)                   ; 0820  7E
        INC HL                      ; 0821  23
        CP 20h                      ; 0822  FE20
        JR Z,L0820                  ; 0824  28FA
        CP 9                        ; 0826  FE09
        JR Z,L0820                  ; 0828  28F6
        DEC HL                      ; 082A  2B
        LD DE,INFO1                 ; 082B  11660B
        LD C,0                      ; 082E  0E00        C=0: a fájlnevet az FCB-be másolja
        LD A,1                      ; 0830  3E01        FISH 01h: útvonalnév elemzése
        CALL FISH_RAW               ; 0832  CDFB05
        RET NZ                      ; 0835  C0
        LD A,C                      ; 0836  79          a feldolgozatlan rész csak szóköz lehet
L0837:
        OR A                        ; 0837  B7
        JR Z,L0847                  ; 0838  280D
        CP 20h                      ; 083A  FE20
        JR Z,L0843                  ; 083C  2805
        CP 9                        ; 083E  FE09
        JP NZ,ERR_SYNTAX            ; 0840  C2CD08
L0843:
        INC DE                      ; 0843  13
        LD A,(DE)                   ; 0844  1A
        JR L0837                    ; 0845  18F0
L0847:
        LD DE,INFO1                 ; 0847  11660B
        LD A,0FFh                   ; 084A  3EFF
        LD (DE),A                   ; 084C  12          FFh: FISH FCB, nem szöveges útvonal
        BIT 5,B                     ; 084D  CB68        bit 5: helyettesítő karakter van a névben
        JR NZ,ERR_SYNTAX            ; 084F  207C
        LD A,B                      ; 0851  78
        LD (PARSE_FLAGS),A          ; 0852  32650B
        AND 18h                     ; 0855  E618        bit 3-4: megadtak nevet vagy kiterjesztést?
        LD BC,INFO2                 ; 0857  01960B
        JR Z,FORMDATA_DEF           ; 085A  281D
        LD A,4                      ; 085C  3E04        FISH 04h: első keresése
        PUSH HL                     ; 085E  E5
        CALL FISH_RAW               ; 085F  CDFB05
        POP HL                      ; 0862  E1
        CP 0A1h                     ; 0863  FEA1
        JR Z,FORMDATA_NOTF          ; 0865  2831
        OR A                        ; 0867  B7
        RET NZ                      ; 0868  C0
        LD A,(0BA9h)                ; 0869  3AA90B
        BIT 4,A                     ; 086C  CB67        bit 4 az attribútumban: könyvtár
        JR Z,FORMDATA_OK            ; 086E  2853        fájl: ez a formátumfájl
        LD HL,INFO1                 ; 0870  21660B      könyvtár: benne kell keresni
        LD DE,INFO2                 ; 0873  11960B
        LD BC,INFO1                 ; 0876  01660B
FORMDATA_DEF:
        PUSH HL                     ; 0879  E5
        PUSH DE                     ; 087A  D5
        PUSH BC                     ; 087B  C5
        LD HL,8                     ; 087C  210800      a név a FISH FCB 8. bájtjától áll
        ADD HL,DE                   ; 087F  19
        EX DE,HL                    ; 0880  EB
        LD HL,S_FORMDATA            ; 0881  214A0B
        LD BC,11                    ; 0884  010B00
        LDIR                        ; 0887  EDB0
        POP BC                      ; 0889  C1
        POP DE                      ; 088A  D1
        POP HL                      ; 088B  E1
        PUSH HL                     ; 088C  E5
        LD A,4                      ; 088D  3E04        FISH 04h: első keresése
        CALL FISH_RAW               ; 088F  CDFB05
        POP HL                      ; 0892  E1
        JR Z,FORMDATA_OK            ; 0893  282E
        CP 0A1h                     ; 0895  FEA1
        RET NZ                      ; 0897  C0
FORMDATA_NOTF:
        LD A,(HL)                   ; 0898  7E
        INC A                       ; 0899  3C          FCB-vel kerestünk: nincs több lehetőség
        JR Z,ERR_NOFILE             ; 089A  2835
        LD A,(PARSE_FLAGS)          ; 089C  3A650B
        AND 6                       ; 089F  E606        megadtak meghajtót vagy könyvtárt?
        JR NZ,ERR_NOFILE            ; 08A1  202E
        LD (0B6Dh),A                ; 08A3  326D0B
        LD (0B6Ch),A                ; 08A6  326C0B
        LD HL,(3Eh)                 ; 08A9  2A3E00      VT-DOS mutató a program betöltési útvonalára
        LD DE,LOADPATH              ; 08AC  11C60B
        PUSH DE                     ; 08AF  D5
L08B0:
        LD A,(HL)                   ; 08B0  7E
        LDI                         ; 08B1  EDA0
        OR A                        ; 08B3  B7
        JR NZ,L08B0                 ; 08B4  20FA
        POP HL                      ; 08B6  E1
        LD DE,INFO1                 ; 08B7  11660B
        LD BC,INFO2                 ; 08BA  01960B
        LD A,4                      ; 08BD  3E04        FISH 04h: első keresése
        CALL FISH_RAW               ; 08BF  CDFB05
        RET NZ                      ; 08C2  C0
FORMDATA_OK:
        LD (OPEN_HL),DE             ; 08C3  ED53060C    a két blokk címe a megnyitáshoz
        LD (OPEN_DE),BC             ; 08C7  ED43080C
        XOR A                       ; 08CB  AF
        RET                         ; 08CC  C9
ERR_SYNTAX:
        LD A,8Eh                    ; 08CD  3E8E        8Eh: .IPARM, érvénytelen paraméter
        OR A                        ; 08CF  B7
        RET                         ; 08D0  C9
ERR_NOFILE:
        LD A,0A1h                   ; 08D1  3EA1        A1h: .NOFIL
        OR A                        ; 08D3  B7
        RET                         ; 08D4  C9
ERR_BADFMT:
        LD E,18h                    ; 08D5  1E18        üzenet: "*** Invalid format data file"; hibás formátumfájl
        OR 0FFh                     ; 08D7  F6FF
        RET                         ; 08D9  C9
        LD E,19h                    ; 08DA  1E19        üzenet: "*** Cannot open format data file"; elérhetetlen kód
        RET                         ; 08DC  C9
ERR_FMTOPEN:
        LD E,17h                    ; 08DD  1E17        üzenet: "*** Format data file not found"
        RET                         ; 08DF  C9
ERR_NOMEM:
        LD E,1Bh                    ; 08E0  1E1B        üzenet: "*** Not enough memory"; 8Ch: .NORAM
        LD A,8Ch                    ; 08E2  3E8C
        OR A                        ; 08E4  B7
        RET                         ; 08E5  C9

;---------------------------------------------------------------------------
; 9) FORMÁTUMFÁJL BEOLVASÁSA, ELLENŐRZÉSE, FORMÁTUM KIVÁLASZTÁSA
; Ki: Z = rendben, különben E = üzenet, A = kód.
;---------------------------------------------------------------------------
LOAD_FORMAT:
        LD HL,(OPEN_HL)             ; 08E6  2A060C
        LD DE,(OPEN_DE)             ; 08E9  ED5B080C
        LD A,12                     ; 08ED  3E0C        FISH 0Ch: fájl megnyitása
        CALL FISH_RAW               ; 08EF  CDFB05
        JR NZ,ERR_FMTOPEN           ; 08F2  20E9
        LD HL,(06h)                 ; 08F4  2A0600      a szabad memória teteje
        DEC HL                      ; 08F7  2B
        LD BC,ALV                   ; 08F8  012527
        OR A                        ; 08FB  B7
        SBC HL,BC                   ; 08FC  ED42
        LD B,H                      ; 08FE  44
        LD C,L                      ; 08FF  4D
        LD IX,ALV                   ; 0900  DD212527    a munkaterület végére olvas
        LD A,15                     ; 0904  3E0F        FISH 0Fh: olvasás fájlból
        CALL FISH_RAW               ; 0906  CDFB05
        JR Z,ERR_NOMEM              ; 0909  28D5        nem ért véget a fájl: nem fér a memóriába
        CP 0ECh                     ; 090B  FEEC        ECh: fájlvég, ez a várt eredmény
        LD (FMT_END),IX             ; 090D  DD220A0C    a beolvasott adat vége
        JR NZ,ERR_BADFMT            ; 0911  20C2
        LD HL,ALV                   ; 0913  212527
        LD A,(HL)                   ; 0916  7E          formátumok száma
        OR A                        ; 0917  B7
        JR Z,ERR_BADFMT             ; 0918  28BB
        INC HL                      ; 091A  23
        LD (FMT_DEF),HL             ; 091B  220D0C
        EX DE,HL                    ; 091E  EB
        LD B,A                      ; 091F  47
FMT_CHECK:
        LD A,(DE)                   ; 0920  1A          minden rekord ellenőrzése
        CP 0FFh                     ; 0921  FEFF        idő előtti zárójel
        JR Z,ERR_BADFMT             ; 0923  28B0
        CALL NEXT_FMT               ; 0925  CD260B
        JR NZ,ERR_BADFMT            ; 0928  20AB        SPT felső bájtja csak 0 lehet
        PUSH HL                     ; 092A  E5
        PUSH DE                     ; 092B  D5
        LD HL,(FMT_REC)             ; 092C  2A0F0C
        LD DE,11h                   ; 092F  111100      rekord +17: alapértelmezett formátum jelzője
        ADD HL,DE                   ; 0932  19
        LD A,(HL)                   ; 0933  7E
        POP DE                      ; 0934  D1
        OR A                        ; 0935  B7
        JR Z,L093E                  ; 0936  2806
        LD HL,(FMT_NAME)            ; 0938  2A110C
        LD (FMT_DEF),HL             ; 093B  220D0C
L093E:
        LD HL,(FMT_END)             ; 093E  2A0A0C
        SCF                         ; 0941  37
        SBC HL,DE                   ; 0942  ED52        túllóg a fájl végén?
        POP HL                      ; 0944  E1
        JR C,ERR_BADFMT             ; 0945  388E
        DJNZ FMT_CHECK              ; 0947  10D7
        LD A,(DE)                   ; 0949  1A
        CP 0FFh                     ; 094A  FEFF        a rekordok után FFh zár
        JR NZ,ERR_BADFMT            ; 094C  2087
        LD A,(FMT_USEDEF)           ; 094E  3A130C
        OR A                        ; 0951  B7          0: választómenü, 1: alapértelmezett
        LD DE,(FMT_DEF)             ; 0952  ED5B0D0C
        CALL Z,SELECT_FMT           ; 0956  CCF709
        LD HL,FORMAT_NAME           ; 0959  21EC07
        LD B,19h                    ; 095C  0619        legfeljebb 25 bájt név, zárónullával
L095E:
        LD A,(DE)                   ; 095E  1A
        OR A                        ; 095F  B7
        LD (HL),A                   ; 0960  77
        JR Z,L0967                  ; 0961  2804
        INC HL                      ; 0963  23
        INC DE                      ; 0964  13
        DJNZ L095E                  ; 0965  10F7
L0967:
        INC DE                      ; 0967  13
        EX DE,HL                    ; 0968  EB
        LD C,(HL)                   ; 0969  4E
        INC HL                      ; 096A  23
        LD B,(HL)                   ; 096B  46
        DEC HL                      ; 096C  2B
        PUSH HL                     ; 096D  E5
        LD HL,14h                   ; 096E  211400      20 bájt fejléc + SPT bájt szektortábla
        ADD HL,BC                   ; 0971  09
        LD B,H                      ; 0972  44
        LD C,L                      ; 0973  4D
        LD DE,DPB                   ; 0974  110D26      a rekord az aktív paraméterblokkba kerül
        POP HL                      ; 0977  E1
        LDIR                        ; 0978  EDB0
        LD HL,DPB_BSH               ; 097A  210F26      BSH-ból számolja a többi mezőt
        LD B,(HL)                   ; 097D  46
        INC HL                      ; 097E  23
        LD A,1                      ; 097F  3E01
L0981:
        RLCA                        ; 0981  07
        DJNZ L0981                  ; 0982  10FD
        DEC A                       ; 0984  3D          BLM = 2^BSH - 1
        LD (HL),A                   ; 0985  77
        INC HL                      ; 0986  23
        SRL A                       ; 0987  CB3F
        SRL A                       ; 0989  CB3F
        SRL A                       ; 098B  CB3F
        PUSH AF                     ; 098D  F5          blokkméret 1 KB-ban, mínusz 1
        INC HL                      ; 098E  23
        INC HL                      ; 098F  23
        LD B,A                      ; 0990  47
        LD A,(HL)                   ; 0991  7E
        OR A                        ; 0992  B7          255-nél több blokk: 16 bites blokkszámok
        JR Z,L0997                  ; 0993  2802
        SRL B                       ; 0995  CB38
L0997:
        LD A,B                      ; 0997  78
        DEC HL                      ; 0998  2B
        DEC HL                      ; 0999  2B
        LD (HL),A                   ; 099A  77          EXM
        POP AF                      ; 099B  F1
        INC A                       ; 099C  3C
        LD HL,0                     ; 099D  210000
        LD DE,20h                   ; 09A0  112000      1 KB-ban 32 könyvtári bejegyzés fér el
        LD B,A                      ; 09A3  47
L09A4:
        ADD HL,DE                   ; 09A4  19
        DJNZ L09A4                  ; 09A5  10FD
        LD B,H                      ; 09A7  44
        LD C,L                      ; 09A8  4D
        LD HL,DPB_DRM               ; 09A9  211426
        LD E,(HL)                   ; 09AC  5E
        INC HL                      ; 09AD  23
        LD D,(HL)                   ; 09AE  56
        INC DE                      ; 09AF  13          DRM + 1
        INC HL                      ; 09B0  23
        PUSH HL                     ; 09B1  E5
        EX DE,HL                    ; 09B2  EB
        LD DE,0FFFFh                ; 09B3  11FFFF
L09B6:
        OR A                        ; 09B6  B7
        SBC HL,BC                   ; 09B7  ED42
        INC DE                      ; 09B9  13
        JR NC,L09B6                 ; 09BA  30FA        E = a könyvtár blokkjainak száma, lefelé kerekítve
        LD A,E                      ; 09BC  7B
        OR A                        ; 09BD  B7
        LD BC,0                     ; 09BE  010000
        JR Z,L09D0                  ; 09C1  280D
        LD B,80h                    ; 09C3  0680        E darab 1-es bit felülről
L09C5:
        DEC E                       ; 09C5  1D
        JR Z,L09D0                  ; 09C6  2808
        SRL B                       ; 09C8  CB38
        RR C                        ; 09CA  CB19
        SET 7,B                     ; 09CC  CBF8
        JR L09C5                    ; 09CE  18F5
L09D0:
        POP HL                      ; 09D0  E1
        LD (HL),B                   ; 09D1  70          AL0
        INC HL                      ; 09D2  23
        LD (HL),C                   ; 09D3  71          AL1
        LD HL,(DPB_DSM)             ; 09D4  2A1226
        INC HL                      ; 09D7  23
        SRL H                       ; 09D8  CB3C
        RR L                        ; 09DA  CB1D
        SRL H                       ; 09DC  CB3C
        RR L                        ; 09DE  CB1D
        SRL H                       ; 09E0  CB3C
        RR L                        ; 09E2  CB1D
        INC HL                      ; 09E4  23
        INC HL                      ; 09E5  23
        LD (ALV_LEN),HL             ; 09E6  222127      foglaltsági térkép hossza: (DSM+1)/8 + 2
        LD BC,ALV                   ; 09E9  012527
        ADD HL,BC                   ; 09EC  09
        LD (COPYBUF),HL             ; 09ED  222327      a másolópuffer közvetlenül utána kezdődik
        LD A,12                     ; 09F0  3E0C        0Ch: képernyőtörlés
        CALL PUTC                   ; 09F2  CDBF05
        XOR A                       ; 09F5  AF
        RET                         ; 09F6  C9

;---------------------------------------------------------------------------
; FORMÁTUMVÁLASZTÓ MENÜ
; Laponként 7 formátum. 2-8: választás, 1: előző lap, 9: következő lap, 0: kilépés a rendszerbe.
; Ki: DE = a választott formátum neve.
;---------------------------------------------------------------------------
SELECT_FMT:
        LD HL,ALV                   ; 09F7  212527
        LD A,(HL)                   ; 09FA  7E
        LD (FMT_LEFT),A             ; 09FB  320C0C
        XOR A                       ; 09FE  AF
        LD (FMT_PAGENO),A           ; 09FF  32220C
        INC HL                      ; 0A02  23
        EX DE,HL                    ; 0A03  EB
        LD HL,FMT_STACK             ; 0A04  21250C
        LD (FMT_STKPTR),HL          ; 0A07  22230C
FMT_PAGE:
        LD HL,(FMT_STKPTR)          ; 0A0A  2A230C      az aktuális lap adatai a lapveremre
        LD A,(FMT_LEFT)             ; 0A0D  3A0C0C
        LD (HL),A                   ; 0A10  77
        INC HL                      ; 0A11  23
        LD (HL),E                   ; 0A12  73
        INC HL                      ; 0A13  23
        LD (HL),D                   ; 0A14  72
        LD HL,FMT_LIST              ; 0A15  21140C      a hét névmutató feltöltése
        LD B,7                      ; 0A18  0607
L0A1A:
        LD A,(FMT_LEFT)             ; 0A1A  3A0C0C
        OR A                        ; 0A1D  B7
        JR NZ,L0A26                 ; 0A1E  2006
        LD (HL),A                   ; 0A20  77
        INC HL                      ; 0A21  23
        LD (HL),A                   ; 0A22  77
        INC HL                      ; 0A23  23
        JR L0A34                    ; 0A24  180E
L0A26:
        LD (HL),D                   ; 0A26  72
        INC HL                      ; 0A27  23
        LD (HL),E                   ; 0A28  73
        INC HL                      ; 0A29  23
        CALL NEXT_FMT               ; 0A2A  CD260B      ugrás a következő rekordra
        LD A,(FMT_LEFT)             ; 0A2D  3A0C0C
        DEC A                       ; 0A30  3D
        LD (FMT_LEFT),A             ; 0A31  320C0C
L0A34:
        DJNZ L0A1A                  ; 0A34  10E4
        LD DE,FMT_ABORT             ; 0A36  111C0B      saját megszakításkezelő a menühöz
        LD C,82h                    ; 0A39  0E82        BDOS 82h: megszakításkezelő
        CALL 05h                    ; 0A3B  CD0500
        LD E,3Ah                    ; 0A3E  1E3A        üzenet: "Select CP/M disk format"
        CALL PRINT_MSG              ; 0A40  CD9805
        LD DE,S_NL3                 ; 0A43  115B0B
        CALL PRINT_STR              ; 0A46  CD9F05
        LD A,(FMT_PAGENO)           ; 0A49  3A220C
        OR A                        ; 0A4C  B7
        LD E,3Ch                    ; 0A4D  1E3C        üzenet: "1) Previous formats page"
        JR NZ,L0A58                 ; 0A4F  2007
        LD DE,S_NL1                 ; 0A51  11610B
        CALL PRINT_STR              ; 0A54  CD9F05
        XOR A                       ; 0A57  AF
L0A58:
        CALL NZ,PRINT_MSG           ; 0A58  C49805
        LD HL,FMT_LIST              ; 0A5B  21140C
        LD B,7                      ; 0A5E  0607
L0A60:
        LD A,(HL)                   ; 0A60  7E
        OR A                        ; 0A61  B7
        JR Z,L0A7E                  ; 0A62  281A
        LD DE,S_NL2                 ; 0A64  11550B
        CALL PRINT_STR              ; 0A67  CD9F05
        LD A,7                      ; 0A6A  3E07
        SUB B                       ; 0A6C  90
        ADD A,32h                   ; 0A6D  C632        sorszám 2-8
        CALL PUTC                   ; 0A6F  CDBF05
        LD E,3Bh                    ; 0A72  1E3B        üzenet: ")"
        CALL PRINT_MSG              ; 0A74  CD9805
        LD D,(HL)                   ; 0A77  56
        INC HL                      ; 0A78  23
        LD E,(HL)                   ; 0A79  5E
        DEC HL                      ; 0A7A  2B
        CALL PRINT_STR              ; 0A7B  CD9F05
L0A7E:
        LD DE,S_NL1                 ; 0A7E  11610B
        CALL PRINT_STR              ; 0A81  CD9F05
        INC HL                      ; 0A84  23
        INC HL                      ; 0A85  23
        DJNZ L0A60                  ; 0A86  10D8
        LD A,(FMT_LEFT)             ; 0A88  3A0C0C
        OR A                        ; 0A8B  B7
        LD E,3Dh                    ; 0A8C  1E3D        üzenet: "9) Next page of formats"
        JR NZ,L0A97                 ; 0A8E  2007
        LD DE,S_NL1                 ; 0A90  11610B
        CALL PRINT_STR              ; 0A93  CD9F05
        XOR A                       ; 0A96  AF
L0A97:
        CALL NZ,PRINT_MSG           ; 0A97  C49805
        LD E,3Eh                    ; 0A9A  1E3E        üzenet: "0) EXIT to operating system"
        CALL PRINT_MSG              ; 0A9C  CD9805
FMT_KEY:
        LD E,3Fh                    ; 0A9F  1E3F        üzenet: "Select option :"
        CALL PRINT_MSG              ; 0AA1  CD9805
        CALL GETKEY                 ; 0AA4  CDD205
        CP 30h                      ; 0AA7  FE30        0: kilépés
        JP Z,EXIT_OK                ; 0AA9  CA8402
        PUSH AF                     ; 0AAC  F5
        LD E,40h                    ; 0AAD  1E40        üzenet: ""
        CALL PRINT_MSG              ; 0AAF  CD9805
        POP AF                      ; 0AB2  F1
        CP 31h                      ; 0AB3  FE31        1: előző lap
        JR NZ,L0AD6                 ; 0AB5  201F
        LD A,(FMT_PAGENO)           ; 0AB7  3A220C
        OR A                        ; 0ABA  B7
        JP Z,FMT_BADKEY             ; 0ABB  CA170B
        DEC A                       ; 0ABE  3D
        LD (FMT_PAGENO),A           ; 0ABF  32220C
        LD HL,(FMT_STKPTR)          ; 0AC2  2A230C
        DEC HL                      ; 0AC5  2B
        DEC HL                      ; 0AC6  2B
        DEC HL                      ; 0AC7  2B
        LD (FMT_STKPTR),HL          ; 0AC8  22230C
        LD A,(HL)                   ; 0ACB  7E
        LD (FMT_LEFT),A             ; 0ACC  320C0C
        INC HL                      ; 0ACF  23
        LD E,(HL)                   ; 0AD0  5E
        INC HL                      ; 0AD1  23
        LD D,(HL)                   ; 0AD2  56
        JP FMT_PAGE                 ; 0AD3  C30A0A
L0AD6:
        CP 39h                      ; 0AD6  FE39        9: következő lap
        JR NZ,L0AFD                 ; 0AD8  2023
        LD A,(FMT_LEFT)             ; 0ADA  3A0C0C
        OR A                        ; 0ADD  B7
        JP Z,FMT_BADKEY             ; 0ADE  CA170B
        LD A,(FMT_PAGENO)           ; 0AE1  3A220C
        INC A                       ; 0AE4  3C
        LD (FMT_PAGENO),A           ; 0AE5  32220C
        LD HL,(FMT_STKPTR)          ; 0AE8  2A230C
        INC HL                      ; 0AEB  23
        INC HL                      ; 0AEC  23
        INC HL                      ; 0AED  23
        LD (FMT_STKPTR),HL          ; 0AEE  22230C
        LD HL,FMT_LAST              ; 0AF1  21200C      a lap utolsó formátuma után folytatja
        LD D,(HL)                   ; 0AF4  56
        INC HL                      ; 0AF5  23
        LD E,(HL)                   ; 0AF6  5E
        CALL NEXT_FMT               ; 0AF7  CD260B
        JP FMT_PAGE                 ; 0AFA  C30A0A
L0AFD:
        CP 32h                      ; 0AFD  FE32        2-8: választás
        JP C,FMT_BADKEY             ; 0AFF  DA170B
        CP 39h                      ; 0B02  FE39
        JP NC,FMT_BADKEY            ; 0B04  D2170B
        SUB 32h                     ; 0B07  D632
        ADD A,A                     ; 0B09  87
        LD B,0                      ; 0B0A  0600
        LD C,A                      ; 0B0C  4F
        LD HL,FMT_LIST              ; 0B0D  21140C
        ADD HL,BC                   ; 0B10  09
        LD D,(HL)                   ; 0B11  56
        INC HL                      ; 0B12  23
        LD E,(HL)                   ; 0B13  5E
        LD A,D                      ; 0B14  7A          üres hely nem választható
        OR E                        ; 0B15  B3
        RET NZ                      ; 0B16  C0
FMT_BADKEY:
        CALL BEEP                   ; 0B17  CDBA05
        JR FMT_KEY                  ; 0B1A  1883

;---------------------------------------------------------------------------
; megszakításkezelő a formátummenühöz: képernyőtörlés, majd ABORT
;---------------------------------------------------------------------------
FMT_ABORT:
        PUSH AF                     ; 0B1C  F5
        LD A,12                     ; 0B1D  3E0C
        CALL PUTC                   ; 0B1F  CDBF05
        POP AF                      ; 0B22  F1
        JP ABORT                    ; 0B23  C35A02

;---------------------------------------------------------------------------
; EGY FORMÁTUMREKORD ÁTLÉPÉSE
; Be: DE = név. Ki: DE = következő rekord, FMT_REC = paraméterek, A = SPT felső bájtja.
;---------------------------------------------------------------------------
NEXT_FMT:
        PUSH HL                     ; 0B26  E5
        PUSH BC                     ; 0B27  C5
        LD (FMT_NAME),DE            ; 0B28  ED53110C
L0B2C:
        LD A,(DE)                   ; 0B2C  1A
        INC DE                      ; 0B2D  13
        OR A                        ; 0B2E  B7
        JR Z,L0B38                  ; 0B2F  2807
        SUB 24h                     ; 0B31  D624        '$' is lezárhatja a nevet, helyére 0 kerül
        JR NZ,L0B2C                 ; 0B33  20F7
        DEC DE                      ; 0B35  1B
        LD (DE),A                   ; 0B36  12
        INC DE                      ; 0B37  13
L0B38:
        EX DE,HL                    ; 0B38  EB
        LD (FMT_REC),HL             ; 0B39  220F0C
        LD C,(HL)                   ; 0B3C  4E
        INC HL                      ; 0B3D  23
        LD B,(HL)                   ; 0B3E  46
        LD A,B                      ; 0B3F  78
        ADD HL,BC                   ; 0B40  09
        LD BC,13h                   ; 0B41  011300
        ADD HL,BC                   ; 0B44  09
        EX DE,HL                    ; 0B45  EB
        POP BC                      ; 0B46  C1
        POP HL                      ; 0B47  E1
        OR A                        ; 0B48  B7
        RET                         ; 0B49  C9

; alapértelmezett fájlnév, 8+3 alakban
S_FORMDATA:
        DB "FORMDATADAT"            ; 0B4A

; sorvég törlése, új sor (S_NL3: három, S_NL1: egy)
S_NL2:
        DB "     ",00h              ; 0B55
S_NL3:
        DB 19h,0Dh,0Ah,19h,0Dh,0Ah  ; 0B5B
S_NL1:
        DB 19h,0Dh,0Ah,00h          ; 0B61

; a FISH 1 által adott jelzőbitek
PARSE_FLAGS:
        DB 00h                      ; 0B65

; 1. FISH FCB (48 bájt)
INFO1:
        DS 48,0                     ; 0B66

; 2. FISH FCB (48 bájt)
INFO2:
        DS 48,0                     ; 0B96

; a 003Eh-ról vett útvonal másolata
LOADPATH:
        DS 64,0                     ; 0BC6

; megnyitáshoz: a keresés blokkja
OPEN_HL:
        DB 00h,00h                  ; 0C06

; megnyitáshoz: a talált fájl blokkja
OPEN_DE:
        DB 00h,00h                  ; 0C08

; a beolvasott formátumadat vége
FMT_END:
        DB 00h,00h                  ; 0C0A

; hátralévő formátumok száma
FMT_LEFT:
        DB 00h                      ; 0C0C

; az alapértelmezett formátum nevének címe
; (a fájlban itt lévő nem nulla bájtok betöltési maradványok)
FMT_DEF:
        DB 0CDh,8Ch                 ; 0C0D

; az utoljára átlépett rekord paramétereinek címe
FMT_REC:
        DB "2",0Ch                  ; 0C0F

; az utoljára átlépett rekord nevének címe
FMT_NAME:
        DB 0FEh,0Dh                 ; 0C11

; 1: alapértelmezett formátum, 0: menü
FMT_USEDEF:
        DB 0CAh                     ; 0C13

; a lap hét névmutatója (felső, alsó bájt)
FMT_LIST:
        DS 12,0                     ; 0C14
FMT_LAST:
        DB 00h,00h                  ; 0C20

; lapszám 0-tól
FMT_PAGENO:
        DB 00h                      ; 0C22

; lapverem mutatója
FMT_STKPTR:
        DB 00h,00h                  ; 0C23

; lapverem: hátralévő darab + rekordcím laponként
FMT_STACK:
        DS 210,0                    ; 0C25

;---------------------------------------------------------------------------
; 1) MÁSOLÁS CP/M -> VT-DOS
; Az utoljára előkészített oldal állítja be SIDE-ot, ezért itt a CP/M jön másodiknak.
;---------------------------------------------------------------------------
COPY_TO_VT:
        CALL SEL_VT                 ; 0CF7  CD4304
        JP NZ,MENU_SEL              ; 0CFA  C21002
        CALL SEL_CPM                ; 0CFD  CD3604
        JP NZ,MENU_SEL              ; 0D00  C21002
        JR COPY                     ; 0D03  180C

;---------------------------------------------------------------------------
; 2) MÁSOLÁS VT-DOS -> CP/M
;---------------------------------------------------------------------------
COPY_TO_CPM:
        CALL SEL_CPM                ; 0D05  CD3604
        JP NZ,MENU_SEL              ; 0D08  C21002
        CALL SEL_VT                 ; 0D0B  CD4304
        JP NZ,MENU_SEL              ; 0D0E  C21002

;---------------------------------------------------------------------------
; KÖZÖS MÁSOLÓ
;---------------------------------------------------------------------------
COPY:
        LD E,2Ah                    ; 0D11  1E2A        üzenet: "Enter source"
        LD A,(SIDE)                 ; 0D13  3AB807
        CALL PROMPT_FILE            ; 0D16  CD6F10
        XOR A                       ; 0D19  AF
        LD (EMPTY_OK),A             ; 0D1A  32E812      a forrásnév kötelező
        LD DE,PAT_SRC               ; 0D1D  115E12
        CALL READ_FCB               ; 0D20  CD7F10
        JP NZ,MENU_SEL              ; 0D23  C21002
        LD E,2Bh                    ; 0D26  1E2B        üzenet: "Enter destination"
        LD A,(SIDE)                 ; 0D28  3AB807
        CPL                         ; 0D2B  2F          a másik oldal nevét kéri
        CALL PROMPT_FILE            ; 0D2C  CD6F10
        LD A,0FFh                   ; 0D2F  3EFF
        LD (EMPTY_OK),A             ; 0D31  32E812      üres célnév: *.*
        LD DE,PAT_DST               ; 0D34  117F12
        CALL READ_FCB               ; 0D37  CD7F10
        JP NZ,MENU_SEL              ; 0D3A  C21002
        XOR A                       ; 0D3D  AF
        LD (DST_OPEN),A             ; 0D3E  32ED12
        LD H,A                      ; 0D41  67
        LD L,A                      ; 0D42  6F
        LD (DONE_CNT),HL            ; 0D43  22EB12      0 fájl kész
        LD DE,COPY_ABORT            ; 0D46  11E30D      megszakításkor a félkész célfájlt törölni kell
        LD C,82h                    ; 0D49  0E82        BDOS 82h: megszakításkezelő
        LD (ABORT_VEC),DE           ; 0D4B  ED53E707
        CALL 05h                    ; 0D4F  CD0500
COPY_BATCH:
        LD DE,DMABUF                ; 0D52  116E11      legfeljebb 10 név összegyűjtése egy menetben
        LD C,1Ah                    ; 0D55  0E1A        BDOS 1Ah: átviteli cím
        CALL BDOS_SRC               ; 0D57  CD4911
        LD DE,NAMELIST              ; 0D5A  11EE11
        LD B,10                     ; 0D5D  060A
        LD HL,0                     ; 0D5F  210000
        LD (FOUND_CNT),HL           ; 0D62  22E912
        PUSH BC                     ; 0D65  C5
        PUSH DE                     ; 0D66  D5
        LD DE,PAT_SRC               ; 0D67  115E12
        LD C,11h                    ; 0D6A  0E11        BDOS 11h: első keresése
        CALL BDOS_SRC               ; 0D6C  CD4911
        JR L0D7B                    ; 0D6F  180A
L0D71:
        PUSH BC                     ; 0D71  C5
L0D72:
        PUSH DE                     ; 0D72  D5
        LD DE,PAT_SRC               ; 0D73  115E12
        LD C,12h                    ; 0D76  0E12        BDOS 12h: következő keresése
        CALL BDOS_SRC               ; 0D78  CD4911
L0D7B:
        CP 0FFh                     ; 0D7B  FEFF
        POP DE                      ; 0D7D  D1
        JR Z,COPY_LIST              ; 0D7E  2825
        LD HL,(FOUND_CNT)           ; 0D80  2AE912
        INC HL                      ; 0D83  23
        LD (FOUND_CNT),HL           ; 0D84  22E912
        LD BC,(DONE_CNT)            ; 0D87  ED4BEB12
        SCF                         ; 0D8B  37
        SBC HL,BC                   ; 0D8C  ED42        a már lemásoltakat átlépi
        JR C,L0D72                  ; 0D8E  38E2
        ADD A,A                     ; 0D90  87          könyvtárkód * 32
        ADD A,A                     ; 0D91  87
        ADD A,A                     ; 0D92  87
        ADD A,A                     ; 0D93  87
        ADD A,A                     ; 0D94  87
        LD C,A                      ; 0D95  4F
        LD B,0                      ; 0D96  0600
        LD HL,DMABUF+1              ; 0D98  216F11
        ADD HL,BC                   ; 0D9B  09
        LD BC,11                    ; 0D9C  010B00
        LDIR                        ; 0D9F  EDB0        11 bájtos név a listába
        POP BC                      ; 0DA1  C1
        DJNZ L0D71                  ; 0DA2  10CD
        PUSH BC                     ; 0DA4  C5
COPY_LIST:
        LD DE,NAMELIST              ; 0DA5  11EE11
L0DA8:
        LD HL,(FOUND_CNT)           ; 0DA8  2AE912
        LD BC,(DONE_CNT)            ; 0DAB  ED4BEB12
        OR A                        ; 0DAF  B7
        SBC HL,BC                   ; 0DB0  ED42
        JR Z,L0DC8                  ; 0DB2  2814        elfogyott az összegyűjtött lista
        INC BC                      ; 0DB4  03
        LD (DONE_CNT),BC            ; 0DB5  ED43EB12
        PUSH DE                     ; 0DB9  D5
        CALL COPY_FILE              ; 0DBA  CDE90D      egy fájl másolása
        POP DE                      ; 0DBD  D1
        OR A                        ; 0DBE  B7
        JR NZ,L0DDD                 ; 0DBF  201C        hiba: A = üzenet száma
        LD HL,11                    ; 0DC1  210B00
        ADD HL,DE                   ; 0DC4  19
        EX DE,HL                    ; 0DC5  EB
        JR L0DA8                    ; 0DC6  18E0
L0DC8:
        POP AF                      ; 0DC8  F1          a gyűjtésből megmaradt számláló
        OR A                        ; 0DC9  B7
        JR Z,COPY_BATCH             ; 0DCA  2886        tele volt a lista: következő menet
        LD HL,(DONE_CNT)            ; 0DCC  2AEB12
        LD A,L                      ; 0DCF  7D
        OR H                        ; 0DD0  B4
        JR Z,L0DD7                  ; 0DD1  2804        egyetlen fájl sem volt
        XOR A                       ; 0DD3  AF
        JP MENU                     ; 0DD4  C3A401
L0DD7:
        LD E,1Ah                    ; 0DD7  1E1A        üzenet: "*** File not found"
        DEC A                       ; 0DD9  3D
        JP MENU                     ; 0DDA  C3A401
L0DDD:
        POP BC                      ; 0DDD  C1
        LD E,A                      ; 0DDE  5F
        OR A                        ; 0DDF  B7
        JP MENU                     ; 0DE0  C3A401

;---------------------------------------------------------------------------
; MEGSZAKÍTÁS MÁSOLÁS KÖZBEN
;---------------------------------------------------------------------------
COPY_ABORT:
        CALL COPY_FAIL              ; 0DE3  CD020F      a félkész célfájl törlése
        JP ABORT                    ; 0DE6  C35A02

;---------------------------------------------------------------------------
; EGY FÁJL MÁSOLÁSA
; Be: DE = 11 bájtos forrásnév. Ki: A = 0 vagy az üzenet száma.
;---------------------------------------------------------------------------
COPY_FILE:
        LD HL,FCB_SRC               ; 0DE9  21A012
        LD B,21h                    ; 0DEC  0621
L0DEE:
        LD (HL),0                   ; 0DEE  3600
        INC HL                      ; 0DF0  23
        DJNZ L0DEE                  ; 0DF1  10FB
        EX DE,HL                    ; 0DF3  EB          forrás FCB
        LD DE,12A1h                 ; 0DF4  11A112
        LD BC,11                    ; 0DF7  010B00
        LDIR                        ; 0DFA  EDB0
        LD HL,FCB_DST               ; 0DFC  21C412      cél FCB a célmintából
        LD B,21h                    ; 0DFF  0621
L0E01:
        LD (HL),0                   ; 0E01  3600
        INC HL                      ; 0E03  23
        DJNZ L0E01                  ; 0E04  10FB
        LD HL,1280h                 ; 0E06  218012
        LD DE,12C5h                 ; 0E09  11C512
        LD BC,11                    ; 0E0C  010B00
        LDIR                        ; 0E0F  EDB0
        LD DE,12C5h                 ; 0E11  11C512
        LD HL,12A1h                 ; 0E14  21A112
        LD B,11                     ; 0E17  060B
L0E19:
        LD A,(DE)                   ; 0E19  1A
        CP 3Fh                      ; 0E1A  FE3F        a mintában a ? helyére a forrás karaktere kerül
        JR NZ,L0E20                 ; 0E1C  2002
        LD A,(HL)                   ; 0E1E  7E
        LD (DE),A                   ; 0E1F  12
L0E20:
        INC HL                      ; 0E20  23
        INC DE                      ; 0E21  13
        DJNZ L0E19                  ; 0E22  10F5
        LD E,2Eh                    ; 0E24  1E2E        üzenet: "Copying"
        CALL PRINT_MSG              ; 0E26  CD9805
        LD A,(SIDE)                 ; 0E29  3AB807
        CALL PRINT_DRV              ; 0E2C  CDF610
        LD DE,FCB_SRC               ; 0E2F  11A012
        LD C,20h                    ; 0E32  0E20
        CALL PRINT_NAME             ; 0E34  CD0A11
        LD E,2Fh                    ; 0E37  1E2F        üzenet: "to"
        CALL PRINT_MSG              ; 0E39  CD9805
        LD A,(SIDE)                 ; 0E3C  3AB807
        CPL                         ; 0E3F  2F
        CALL PRINT_DRV              ; 0E40  CDF610
        LD HL,12A1h                 ; 0E43  21A112      eltér a két név?
        LD DE,12C5h                 ; 0E46  11C512
        LD B,11                     ; 0E49  060B
L0E4B:
        LD A,(DE)                   ; 0E4B  1A
        CP (HL)                     ; 0E4C  BE
        JR NZ,L0E53                 ; 0E4D  2004
        INC HL                      ; 0E4F  23
        INC DE                      ; 0E50  13
        DJNZ L0E4B                  ; 0E51  10F8
L0E53:
        LD DE,FCB_DST               ; 0E53  11C412
        LD C,20h                    ; 0E56  0E20
        CALL NZ,PRINT_NAME          ; 0E58  C40A11      csak akkor írja ki a célnevet
        LD E,30h                    ; 0E5B  1E30        üzenet: ""
        CALL PRINT_MSG              ; 0E5D  CD9805
        LD DE,FCB_SRC               ; 0E60  11A012
        LD C,15                     ; 0E63  0E0F        BDOS 0Fh: megnyitás
        CALL BDOS_SRC               ; 0E65  CD4911
        CP 0FFh                     ; 0E68  FEFF
        LD A,13h                    ; 0E6A  3E13
        JP Z,COPY_FAIL              ; 0E6C  CA020F
        XOR A                       ; 0E6F  AF          véletlen rekordszám = 0
        LD L,A                      ; 0E70  6F
        LD H,A                      ; 0E71  67
        LD (12C1h),HL               ; 0E72  22C112
        LD (12C3h),A                ; 0E75  32C312
COPY_LOOP:
        LD DE,(COPYBUF)             ; 0E78  ED5B2327    puffer kezdete
        LD HL,(06h)                 ; 0E7C  2A0600      a szabad memória teteje,
        DEC HL                      ; 0E7F  2B
        LD A,H                      ; 0E80  7C
        CP 0C0h                     ; 0E81  FEC0        de legfeljebb C000h
        JR C,L0E88                  ; 0E83  3803
        LD HL,0C000h                ; 0E85  2100C0
L0E88:
        XOR A                       ; 0E88  AF
        SBC HL,DE                   ; 0E89  ED52
        SLA L                       ; 0E8B  CB25        HL = (HL / 128): rekordok száma
        LD L,H                      ; 0E8D  6C
        RL L                        ; 0E8E  CB15
        ADC A,A                     ; 0E90  8F
        LD H,A                      ; 0E91  67
        LD (BUFRECS),HL             ; 0E92  225C12
        LD C,1Ah                    ; 0E95  0E1A        BDOS 1Ah: átviteli cím; átviteli cím mindkét oldalnak
        PUSH DE                     ; 0E97  D5
        CALL BDOS_SRC               ; 0E98  CD4911
        POP DE                      ; 0E9B  D1
        LD C,1Ah                    ; 0E9C  0E1A        BDOS 1Ah: átviteli cím
        CALL BDOS_DST               ; 0E9E  CD4E11
        LD HL,(BUFRECS)             ; 0EA1  2A5C12
        LD DE,FCB_SRC               ; 0EA4  11A012
        LD C,27h                    ; 0EA7  0E27        BDOS 27h: blokkos olvasás; blokkos olvasás
        CALL BDOS_SRC               ; 0EA9  CD4911
        LD A,(DST_OPEN)             ; 0EAC  3AED12
        OR A                        ; 0EAF  B7
        JR NZ,COPY_WRITE            ; 0EB0  2026        a célfájl már nyitva van
        PUSH HL                     ; 0EB2  E5
        LD DE,FCB_DST               ; 0EB3  11C412
        LD C,13h                    ; 0EB6  0E13        BDOS 13h: törlés; a régi célfájl kérdés nélkül törlődik
        CALL BDOS_DST               ; 0EB8  CD4E11
        LD DE,FCB_DST               ; 0EBB  11C412
        LD C,16h                    ; 0EBE  0E16        BDOS 16h: létrehozás
        CALL BDOS_DST               ; 0EC0  CD4E11
        POP HL                      ; 0EC3  E1
        CP 0FFh                     ; 0EC4  FEFF
        LD A,14h                    ; 0EC6  3E14
        JR Z,COPY_FAIL              ; 0EC8  2838
        XOR A                       ; 0ECA  AF
        LD (12E5h),A                ; 0ECB  32E512
        LD (12E6h),A                ; 0ECE  32E612
        LD (12E7h),A                ; 0ED1  32E712
        DEC A                       ; 0ED4  3D
        LD (DST_OPEN),A             ; 0ED5  32ED12      a célfájl nyitva
COPY_WRITE:
        LD DE,FCB_DST               ; 0ED8  11C412      blokkos írás
        LD C,26h                    ; 0EDB  0E26        BDOS 26h: blokkos írás
        PUSH HL                     ; 0EDD  E5
        CALL BDOS_DST               ; 0EDE  CD4E11
        POP HL                      ; 0EE1  E1
        OR A                        ; 0EE2  B7
        LD A,15h                    ; 0EE3  3E15
        JR NZ,COPY_FAIL             ; 0EE5  201B
        LD DE,(BUFRECS)             ; 0EE7  ED5B5C12
        SBC HL,DE                   ; 0EEB  ED52        tele puffert olvasott: lehet még adat
        JR Z,COPY_LOOP              ; 0EED  2889
        LD DE,FCB_DST               ; 0EEF  11C412
        LD C,10h                    ; 0EF2  0E10        BDOS 10h: lezárás; célfájl lezárása
        CALL BDOS_DST               ; 0EF4  CD4E11
        CP 0FFh                     ; 0EF7  FEFF
        LD A,16h                    ; 0EF9  3E16
        JR Z,COPY_FAIL              ; 0EFB  2805
        XOR A                       ; 0EFD  AF
        LD (DST_OPEN),A             ; 0EFE  32ED12
        RET                         ; 0F01  C9

;---------------------------------------------------------------------------
; FÉLKÉSZ CÉLFÁJL LEZÁRÁSA ÉS TÖRLÉSE (A megmarad)
;---------------------------------------------------------------------------
COPY_FAIL:
        PUSH AF                     ; 0F02  F5
        LD HL,DST_OPEN              ; 0F03  21ED12
        LD A,(HL)                   ; 0F06  7E
        OR A                        ; 0F07  B7
        LD (HL),0                   ; 0F08  3600
        JR Z,L0F1B                  ; 0F0A  280F
        LD DE,FCB_DST               ; 0F0C  11C412
        LD C,10h                    ; 0F0F  0E10        BDOS 10h: lezárás
        PUSH DE                     ; 0F11  D5
        CALL BDOS_DST               ; 0F12  CD4E11
        POP DE                      ; 0F15  D1
        LD C,13h                    ; 0F16  0E13        BDOS 13h: törlés
        CALL BDOS_DST               ; 0F18  CD4E11
L0F1B:
        POP AF                      ; 0F1B  F1
        RET                         ; 0F1C  C9

;---------------------------------------------------------------------------
; 3) CP/M KÖNYVTÁR
;---------------------------------------------------------------------------
DIR_CPM:
        CALL SEL_CPM                ; 0F1D  CD3604
        JP NZ,MENU_SEL              ; 0F20  C21002
        LD HL,(FREE_BLOCKS)         ; 0F23  2AB11F      szabad blokkok
        LD A,(DPB_BLM)              ; 0F26  3A1026      BLM + 1 = 128 bájtos rekord blokkonként
        INC A                       ; 0F29  3C
        SCF                         ; 0F2A  37
        RRA                         ; 0F2B  1F
        RRA                         ; 0F2C  1F
        RRA                         ; 0F2D  1F
        LD E,31h                    ; 0F2E  1E31        üzenet: "Enter CP/M filename:"
        LD C,33h                    ; 0F30  0E33
L0F32:
        RRA                         ; 0F32  1F
        JR C,DIR                    ; 0F33  381F        átszámítás KB-ra
        ADD HL,HL                   ; 0F35  29
        JR L0F32                    ; 0F36  18FA

;---------------------------------------------------------------------------
; 4) VT-DOS KÖNYVTÁR
;---------------------------------------------------------------------------
DIR_VT:
        CALL SEL_VT                 ; 0F38  CD4304
        JP NZ,MENU_SEL              ; 0F3B  C21002
        LD C,1Bh                    ; 0F3E  0E1B        BDOS 1Bh: lemezfoglaltság
        LD E,0                      ; 0F40  1E00
        CALL BDOS_SRC               ; 0F42  CD4911      A = szektor/klaszter, HL = szabad klaszter
        SCF                         ; 0F45  37
L0F46:
        RRA                         ; 0F46  1F
        JR C,L0F4C                  ; 0F47  3803
        ADD HL,HL                   ; 0F49  29
        JR L0F46                    ; 0F4A  18FA
L0F4C:
        SRL H                       ; 0F4C  CB3C        512 bájtos szektorból KB
        RR L                        ; 0F4E  CB1D
        LD E,32h                    ; 0F50  1E32        üzenet: "Enter VT-DOS filename:"
        LD C,34h                    ; 0F52  0E34

;---------------------------------------------------------------------------
; KÖZÖS KÖNYVTÁRLISTA (HL = szabad KB, E = kérdés, C = fejléc)
;---------------------------------------------------------------------------
DIR:
        PUSH HL                     ; 0F54  E5
        PUSH BC                     ; 0F55  C5
        PUSH DE                     ; 0F56  D5
        LD DE,S_CLRLIST             ; 0F57  11EF12
        CALL PRINT_STR              ; 0F5A  CD9F05
        POP DE                      ; 0F5D  D1
        CALL PRINT_MSG              ; 0F5E  CD9805
        LD A,0FFh                   ; 0F61  3EFF
        LD (EMPTY_OK),A             ; 0F63  32E812      üres minta: *.*
        LD DE,PAT_SRC               ; 0F66  115E12
        CALL READ_FCB               ; 0F69  CD7F10
        POP BC                      ; 0F6C  C1
        POP HL                      ; 0F6D  E1
        JP NZ,MENU_SEL              ; 0F6E  C21002
        LD E,C                      ; 0F71  59
        PUSH HL                     ; 0F72  E5
        CALL LIST_NL                ; 0F73  CD0510
        CALL LIST_NL                ; 0F76  CD0510
        CALL PRINT_MSG              ; 0F79  CD9805
        LD A,(SIDE)                 ; 0F7C  3AB807
        CALL PRINT_DRV              ; 0F7F  CDF610
        LD DE,PAT_SRC               ; 0F82  115E12
        LD B,11                     ; 0F85  060B
L0F87:
        INC DE                      ; 0F87  13          csupa ? esetén a mintát nem írja ki
        LD A,(DE)                   ; 0F88  1A
        CP 3Fh                      ; 0F89  FE3F
        JR NZ,L0F8F                 ; 0F8B  2002
        DJNZ L0F87                  ; 0F8D  10F8
L0F8F:
        LD DE,PAT_SRC               ; 0F8F  115E12
        LD C,20h                    ; 0F92  0E20
        CALL NZ,PRINT_NAME          ; 0F94  C40A11
        LD DE,S_SPACES              ; 0F97  11DE07
        CALL PRINT_STR              ; 0F9A  CD9F05
        POP HL                      ; 0F9D  E1
        CALL PRINT_DEC              ; 0F9E  CD0605      szabad hely
        LD E,35h                    ; 0FA1  1E35        üzenet: "K free"
        CALL PRINT_MSG              ; 0FA3  CD9805
        CALL LIST_NL                ; 0FA6  CD0510
        LD DE,DMABUF                ; 0FA9  116E11
        LD C,1Ah                    ; 0FAC  0E1A        BDOS 1Ah: átviteli cím
        CALL BDOS_SRC               ; 0FAE  CD4911
        LD C,11h                    ; 0FB1  0E11        BDOS 11h: első keresése
        LD A,0FFh                   ; 0FB3  3EFF
        LD (DIR_EMPTY),A            ; 0FB5  32EE12
        LD D,1                      ; 0FB8  1601        új sorral kezd
        JR L0FBE                    ; 0FBA  1802
DIR_NEXT:
        LD C,12h                    ; 0FBC  0E12        BDOS 12h: következő keresése
L0FBE:
        PUSH DE                     ; 0FBE  D5
        LD DE,PAT_SRC               ; 0FBF  115E12
        CALL BDOS_SRC               ; 0FC2  CD4911
        POP DE                      ; 0FC5  D1
        CP 0FFh                     ; 0FC6  FEFF
        JR Z,DIR_END                ; 0FC8  2832
        ADD A,A                     ; 0FCA  87
        ADD A,A                     ; 0FCB  87
        ADD A,A                     ; 0FCC  87
        ADD A,A                     ; 0FCD  87
        ADD A,A                     ; 0FCE  87
        LD C,A                      ; 0FCF  4F
        LD B,0                      ; 0FD0  0600
        LD HL,DMABUF                ; 0FD2  216E11
        ADD HL,BC                   ; 0FD5  09
        XOR A                       ; 0FD6  AF
        LD (DIR_EMPTY),A            ; 0FD7  32EE12      volt találat
        LD A,E                      ; 0FDA  7B
        ADD A,15                    ; 0FDB  C60F        15 oszlopos hasábok
        LD E,A                      ; 0FDD  5F
        DEC D                       ; 0FDE  15
        JR NZ,L0FE8                 ; 0FDF  2007
        CALL LIST_NL                ; 0FE1  CD0510
        LD D,4                      ; 0FE4  1604        soronként négy név
        LD E,20h                    ; 0FE6  1E20
L0FE8:
        LD A,E                      ; 0FE8  7B
        LD (S_COL),A                ; 0FE9  32E507
        PUSH DE                     ; 0FEC  D5
        LD DE,S_GOTOCOL             ; 0FED  11E207
        CALL PRINT_STR              ; 0FF0  CD9F05
        EX DE,HL                    ; 0FF3  EB
        LD C,0                      ; 0FF4  0E00        a szóközöket is kiírja
        CALL PRINT_NAME             ; 0FF6  CD0A11
        POP DE                      ; 0FF9  D1
        JR DIR_NEXT                 ; 0FFA  18C0
DIR_END:
        LD A,(DIR_EMPTY)            ; 0FFC  3AEE12      nem volt találat: "File not found"
        OR A                        ; 0FFF  B7
        LD E,1Ah                    ; 1000  1E1A        üzenet: "*** File not found"
        JP MENU                     ; 1002  C3A401
LIST_NL:
        PUSH DE                     ; 1005  D5
        LD DE,S_LISTLINE            ; 1006  11C107
        CALL PRINT_STR              ; 1009  CD9F05
        POP DE                      ; 100C  D1
        RET                         ; 100D  C9

;---------------------------------------------------------------------------
; 5) CP/M FÁJLOK TÖRLÉSE
;---------------------------------------------------------------------------
ERA_CPM:
        CALL SEL_CPM                ; 100E  CD3604
        JP NZ,MENU_SEL              ; 1011  C21002
        LD E,36h                    ; 1014  1E36        üzenet: "Enter CP/M filename to erase:"
        JR ERASE                    ; 1016  1808

;---------------------------------------------------------------------------
; 6) VT-DOS FÁJLOK TÖRLÉSE
;---------------------------------------------------------------------------
ERA_VT:
        CALL SEL_VT                 ; 1018  CD4304
        JP NZ,MENU_SEL              ; 101B  C21002
        LD E,37h                    ; 101E  1E37        üzenet: "Enter VT-DOS filename to erase:"
ERASE:
        CALL PRINT_MSG              ; 1020  CD9805      nincs megerősítő kérdés
        XOR A                       ; 1023  AF
        LD (EMPTY_OK),A             ; 1024  32E812      a név kötelező
        LD DE,PAT_SRC               ; 1027  115E12
        CALL READ_FCB               ; 102A  CD7F10
        JP NZ,MENU_SEL              ; 102D  C21002
        LD DE,PAT_SRC               ; 1030  115E12
        LD C,13h                    ; 1033  0E13        BDOS 13h: törlés
        CALL BDOS_SRC               ; 1035  CD4911
        OR A                        ; 1038  B7
        LD E,1Ah                    ; 1039  1E1A        üzenet: "*** File not found"
        JP MENU                     ; 103B  C3A401

;---------------------------------------------------------------------------
; 7)
;---------------------------------------------------------------------------
MENU_CPMDRV:
        LD DE,S_CLRLIST             ; 103E  11EF12
        CALL PRINT_STR              ; 1041  CD9F05
        CALL ASK_CPMDRV             ; 1044  CD4E04
        JP MENU                     ; 1047  C3A401

;---------------------------------------------------------------------------
; 8)
;---------------------------------------------------------------------------
MENU_VTPATH:
        LD DE,S_CLRLIST             ; 104A  11EF12
        CALL PRINT_STR              ; 104D  CD9F05
        CALL ASK_VTPATH             ; 1050  CDA604
        JP MENU                     ; 1053  C3A401

;---------------------------------------------------------------------------
; 9)
;---------------------------------------------------------------------------
MENU_FORMAT:
        XOR A                       ; 1056  AF          menüből választ, nem az alapértelmezettet veszi
        LD (FMT_USEDEF),A           ; 1057  32130C
        LD DE,S_CLRLIST             ; 105A  11EF12
        CALL PRINT_STR              ; 105D  CD9F05
        CALL LOAD_FORMAT            ; 1060  CDE608
        JP MENU                     ; 1063  C3A401

;---------------------------------------------------------------------------
; 0)
;---------------------------------------------------------------------------
MENU_EXIT:
        LD DE,S_CLRLIST             ; 1066  11EF12
        CALL PRINT_STR              ; 1069  CD9F05
        JP EXIT_OK                  ; 106C  C38402

;---------------------------------------------------------------------------
; FÁJLNÉV KÉRÉSE (E = bevezető üzenet, A = 0: CP/M, különben VT-DOS)
;---------------------------------------------------------------------------
PROMPT_FILE:
        PUSH AF                     ; 106F  F5
        CALL PRINT_MSG              ; 1070  CD9805
        POP AF                      ; 1073  F1
        OR A                        ; 1074  B7
        LD E,2Ch                    ; 1075  1E2C        üzenet: "CP/M filename:"
        JP Z,PRINT_MSG              ; 1077  CA9805
        LD E,2Dh                    ; 107A  1E2D        üzenet: "VT-DOS filename:"
        JP PRINT_MSG                ; 107C  C39805

;---------------------------------------------------------------------------
; FÁJLNÉV BEOLVASÁSA FCB-BE
; Be: DE = FCB. Ki: NZ = hibás név, E = üzenet.
;---------------------------------------------------------------------------
READ_FCB:
        PUSH DE                     ; 107F  D5
        EX DE,HL                    ; 1080  EB
        LD B,21h                    ; 1081  0621
L1083:
        LD (HL),0                   ; 1083  3600
        INC HL                      ; 1085  23
        DJNZ L1083                  ; 1086  10FB
        CALL READ_LINE              ; 1088  CD6505
        POP DE                      ; 108B  D1
        LD A,(HL)                   ; 108C  7E
        OR A                        ; 108D  B7
        JR NZ,FCB_NAME              ; 108E  2009
        LD A,(EMPTY_OK)             ; 1090  3AE812
        OR A                        ; 1093  B7          üres név megengedett?
        JR Z,FCB_BAD                ; 1094  2819
        LD HL,S_ALL                 ; 1096  21B510      igen: *.*
FCB_NAME:
        LD B,8                      ; 1099  0608
        CALL FCB_PART               ; 109B  CDB910
        LD A,(HL)                   ; 109E  7E
        OR A                        ; 109F  B7
        JR Z,L10A7                  ; 10A0  2805
        INC HL                      ; 10A2  23
        CP 2Eh                      ; 10A3  FE2E
        JR NZ,FCB_BAD               ; 10A5  2008
L10A7:
        LD B,3                      ; 10A7  0603
        CALL FCB_PART               ; 10A9  CDB910
        LD A,(HL)                   ; 10AC  7E
        OR A                        ; 10AD  B7
        RET Z                       ; 10AE  C8
FCB_BAD:
        LD A,0FFh                   ; 10AF  3EFF
        OR A                        ; 10B1  B7
        LD E,12h                    ; 10B2  1E12        üzenet: "*** Invalid filename"
        RET                         ; 10B4  C9

; "*.*"
S_ALL:
        DB "*.*",00h                ; 10B5

;---------------------------------------------------------------------------
; EGY NÉVRÉSZ (B hosszú) KITÖLTÉSE, * -> ?, NAGYBETŰSÍTÉS
;---------------------------------------------------------------------------
FCB_PART:
        LD A,(HL)                   ; 10B9  7E
        CP 20h                      ; 10BA  FE20
        JR C,L10DA                  ; 10BC  381C
        PUSH HL                     ; 10BE  E5
        PUSH BC                     ; 10BF  C5
        LD HL,S_DELIMS              ; 10C0  21E510
        LD BC,11h                   ; 10C3  011100
        CPIR                        ; 10C6  EDB1
        POP BC                      ; 10C8  C1
        POP HL                      ; 10C9  E1
        JR Z,L10DA                  ; 10CA  280E
        INC HL                      ; 10CC  23
        LD C,3Fh                    ; 10CD  0E3F
        CP 2Ah                      ; 10CF  FE2A
        JR Z,L10DC                  ; 10D1  2809
        INC DE                      ; 10D3  13
        CALL UPCASE                 ; 10D4  CDE61A
        LD (DE),A                   ; 10D7  12
        DJNZ FCB_PART               ; 10D8  10DF
L10DA:
        LD C,20h                    ; 10DA  0E20
L10DC:
        LD A,B                      ; 10DC  78
        OR A                        ; 10DD  B7
        RET Z                       ; 10DE  C8
        DEC B                       ; 10DF  05
        LD A,C                      ; 10E0  79
        INC DE                      ; 10E1  13
        LD (DE),A                   ; 10E2  12
        JR L10DC                    ; 10E3  18F7

; a nevet lezáró 17 karakter
S_DELIMS:
        DB ":;.,=+#",5Ch,"!<>|/",22h,"[]"; 10E5
        DB " "                      ; 10F5

;---------------------------------------------------------------------------
; MEGHAJTÓ BETŰJELE (A = 0: CP/M, különben VT-DOS)
;---------------------------------------------------------------------------
PRINT_DRV:
        OR A                        ; 10F6  B7
        LD A,(CPM_DRV)              ; 10F7  3AB207
        JR Z,L10FF                  ; 10FA  2803
        LD A,(VT_DRV)               ; 10FC  3AB407
L10FF:
        ADD A,40h                   ; 10FF  C640
        CALL PUTC                   ; 1101  CDBF05
        LD A,3Ah                    ; 1104  3E3A
        CALL PUTC                   ; 1106  CDBF05
        RET                         ; 1109  C9

;---------------------------------------------------------------------------
; FÁJLNÉV KIÍRÁSA FCB-BŐL (DE), C = kihagyandó karakter
;---------------------------------------------------------------------------
PRINT_NAME:
        LD HL,8                     ; 110A  210800
        ADD HL,DE                   ; 110D  19
        LD B,8                      ; 110E  0608
        CALL PRINT_PART             ; 1110  CD2311
        LD E,L                      ; 1113  5D
        LD D,H                      ; 1114  54
        INC HL                      ; 1115  23
        LD A,(HL)                   ; 1116  7E
        CP 20h                      ; 1117  FE20
        RET Z                       ; 1119  C8
        LD A,2Eh                    ; 111A  3E2E
        CALL PUTC                   ; 111C  CDBF05
        INC HL                      ; 111F  23
        INC HL                      ; 1120  23
        LD B,3                      ; 1121  0603
PRINT_PART:
        PUSH HL                     ; 1123  E5
        PUSH BC                     ; 1124  C5
L1125:
        LD A,(HL)                   ; 1125  7E
        DEC HL                      ; 1126  2B
        CP 3Fh                      ; 1127  FE3F        záró ? sorozat helyett egyetlen *
        JR NZ,L112D                 ; 1129  2002
        DJNZ L1125                  ; 112B  10F8
L112D:
        LD A,B                      ; 112D  78
        POP BC                      ; 112E  C1
        SUB B                       ; 112F  90
        PUSH AF                     ; 1130  F5
        ADD A,B                     ; 1131  80
        LD B,A                      ; 1132  47
        INC B                       ; 1133  04
L1134:
        DJNZ L113E                  ; 1134  1008
        POP AF                      ; 1136  F1
        POP HL                      ; 1137  E1
        RET Z                       ; 1138  C8
        LD A,2Ah                    ; 1139  3E2A
        JP PUTC                     ; 113B  C3BF05
L113E:
        INC DE                      ; 113E  13
        LD A,(DE)                   ; 113F  1A
        CALL UPCASE                 ; 1140  CDE61A
        CP C                        ; 1143  B9
        CALL NZ,PUTC                ; 1144  C4BF05
        JR L1134                    ; 1147  18EB

;---------------------------------------------------------------------------
; BDOS A FORRÁS / A CÉL OLDALON
; SIDE szerint a saját CP/M kezelőt vagy a VT-DOS-t hívja.
;---------------------------------------------------------------------------
BDOS_SRC:
        LD A,(SIDE)                 ; 1149  3AB807
        JR BDOS_SIDE                ; 114C  1804
BDOS_DST:
        LD A,(SIDE)                 ; 114E  3AB807
        CPL                         ; 1151  2F
BDOS_SIDE:
        OR A                        ; 1152  B7          0: CP/M oldal
        JP Z,BDOS_CPM               ; 1153  CAF205
        LD A,C                      ; 1156  79
        CP 26h                      ; 1157  FE26
        JR Z,L1160                  ; 1159  2805
        CP 27h                      ; 115B  FE27
        JP NZ,BDOS_VT               ; 115D  C2EC05
L1160:
        PUSH DE                     ; 1160  D5
        POP IX                      ; 1161  DDE1
        LD (IX+14),80h              ; 1163  DD360E80    VT-DOS blokkműveletnél 128 bájtos rekordméret
        LD (IX+15),0                ; 1167  DD360F00
        JP BDOS_VT                  ; 116B  C3EC05

; 128 bájtos könyvtárpuffer a kereséshez
DMABUF:
        DS 128,0                    ; 116E

; 10 x 11 bájtos névlista
NAMELIST:
        DS 110,0                    ; 11EE

; a másolópuffer mérete rekordban
BUFRECS:
        DB 00h,00h                  ; 125C

; forrásminta / keresési minta FCB
PAT_SRC:
        DS 33,0                     ; 125E

; célminta FCB
PAT_DST:
        DS 33,0                     ; 127F

; a másolt fájl forrás FCB-je
FCB_SRC:
        DS 36,0                     ; 12A0

; a másolt fájl cél FCB-je
FCB_DST:
        DS 36,0                     ; 12C4

; FFh: üres fájlnév megengedett (*.*)
EMPTY_OK:
        DB 00h                      ; 12E8

; a menetben eddig talált nevek száma
FOUND_CNT:
        DB 00h,00h                  ; 12E9

; a már lemásolt fájlok száma
DONE_CNT:
        DB 00h,00h                  ; 12EB

; FFh: a célfájl nyitva van
DST_OPEN:
        DB 00h                      ; 12ED

; FFh: még nem volt találat
DIR_EMPTY:
        DB 00h                      ; 12EE

; a 13. sortól lefelé töröl
S_CLRLIST:
        DB 1Bh,"Y- ",19h,0Ah,19h,0Ah,19h,0Ah,19h,0Ah,19h,0Ah,19h,0Ah; 12EF
        DB 19h,0Ah,19h,0Ah,19h,0Ah,19h,0Ah,19h,00h; 12FF

;---------------------------------------------------------------------------
; ÜZENETTÁBLA
; Elemei: hossz, azonosító, szöveg, 0. A B0h-BCh azonosítók VT-DOS lemezhibakódok.
; Vezérlőkódok: 0Bh = kurzor haza, 19h = törlés a sor végéig, 1Bh "Y" sor oszlop = kurzormozgatás.
; Lezárás: FFh hossz.
;---------------------------------------------------------------------------
MSGTAB:
        DB 9,0BCh                   ; 1309
        DB "Not ready",0            ; 130B
        DB 12,0BAh                  ; 1315
        DB "Verify error",0         ; 1317
        DB 10,0B9h                  ; 1324
        DB "Data error",0           ; 1326
        DB 16,0B8h                  ; 1331
        DB "Sector not found",0     ; 1333
        DB 20,0B7h                  ; 1344
        DB "Write protected disk",0 ; 1346
        DB 16,0B6h                  ; 135B
        DB "Unformatted disk",0     ; 135D
        DB 14,0B5h                  ; 136E
        DB "Not a DOS disk",0       ; 1370
        DB 10,0B4h                  ; 137F
        DB "Wrong disk",0           ; 1381
        DB 19,0B3h                  ; 138C
        DB "Wrong disk for file",0  ; 138E
        DB 17,0B1h                  ; 13A2
        DB "Incompatible disk",0    ; 13A4
        DB 11,0B0h                  ; 13B6
        DB "Invalid FAT",0          ; 13B8
        DB 4,01h                    ; 13C4
        DB " -- ",0                 ; 13C6
        DB 10,02h                   ; 13CB
        DB "CP/M drive",0           ; 13CD
        DB 12,03h                   ; 13D8
        DB "VT-DOS drive",0         ; 13DA
        DB 37,04h                   ; 13E7
        DB "     Abort, Retry or Ignore (A/R/I)? ",0; 13E9
        DB 27,05h                   ; 140F
        DB "     Abort or Retry (A/R)? ",0; 1411
        DB 6,06h                    ; 142D
        DB "Error ",0               ; 142F
        DB 2,07h                    ; 1436
        DB "Aa",0                   ; 1438
        DB 2,08h                    ; 143B
        DB "Rr",0                   ; 143D
        DB 2,09h                    ; 1440
        DB "Ii",0                   ; 1442
        DB 16,0Ah                   ; 1445
        DB "Insert disk for ",0     ; 1447
        DB 33,0Bh                   ; 1458
        DB "Insert CP/M disk and press RETURN",0; 145A
        DB 35,0Ch                   ; 147C
        DB "Insert VT-DOS disk and press RETURN",0; 147E
        DB 33,0Dh                   ; 14A2
        DB "     Press RETURN to continue... ",0; 14A4
        DB 22,0Eh                   ; 14C6
        DB "*** Invalid CP/M drive",0; 14C8
        DB 27,0Fh                   ; 14DF
        DB "*** Invalid VT-DOS pathname",0; 14E1
        DB 29,10h                   ; 14FD
        DB "*** Cannot access VT-DOS disk",0; 14FF
        DB 27,11h                   ; 151D
        DB "*** Cannot access CP/M disk",0; 151F
        DB 20,12h                   ; 153B
        DB "*** Invalid filename",0 ; 153D
        DB 27,13h                   ; 1552
        DB "*** Cannot open source file",0; 1554
        DB 34,14h                   ; 1570
        DB "*** Cannot create destination file",0; 1572
        DB 13,15h                   ; 1595
        DB "*** Disk full",0        ; 1597
        DB 33,16h                   ; 15A5
        DB "*** Cannot close destination file",0; 15A7
        DB 30,17h                   ; 15C9
        DB "*** Format data file not found",0; 15CB
        DB 28,18h                   ; 15EA
        DB "*** Invalid format data file",0; 15EC
        DB 32,19h                   ; 1609
        DB "*** Cannot open format data file",0; 160B
        DB 18,1Ah                   ; 162C
        DB "*** File not found",0   ; 162E
        DB 21,1Bh                   ; 1641
        DB "*** Not enough memory",0; 1643
        DB 26,1Ch                   ; 1659
        DB "*** Disk operation aborted",0; 165B
        DB 18,1Dh                   ; 1676
        DB "*** CTRL-C pressed",0   ; 1678
        DB 20,1Eh                   ; 168B
        DB "*** CTRL-ESC pressed",0 ; 168D
        DB 15,1Fh                   ; 16A2
        DB 0Bh,"CP/M drive is ",0   ; 16A4
        DB 17,20h                   ; 16B4
        DB 1Bh,"Y @CP/M type is ",0 ; 16B6
        DB 23,21h                   ; 16C8
        DB 1Bh,"Y! VT-DOS pathname is ",0; 16CA
        DB 31,22h                   ; 16E2
        DB 1Bh,"Y! VT-DOS pathname is invalid",19h,0; 16E4
        DB 7,23h                    ; 1704
        DB 1Bh,"Y",'"'," ",19h,0Dh,0Ah,0; 1706
        DB 58,24h                   ; 170E
        DB "1) Copy from CP/M to VT-DOS    2) Copy from VT-DOS to CP/M",0; 1710
        DB 58,25h                   ; 174B
        DB "3) Display CP/M directory      4) Display VT-DOS directory",0; 174D
        DB 52,26h                   ; 1788
        DB "5) Erase CP/M files            6) Erase VT-DOS files",0; 178A
        DB 56,27h                   ; 17BF
        DB "7) Change CP/M drive           8) Change VT-DOS pathname",0; 17C1
        DB 48,28h                   ; 17FA
        DB "9) Change CP/M type            0) EXIT to system",0; 17FC
        DB 23,29h                   ; 182D
        DB 1Bh,"Y+    Select option: ",19h,0; 182F
        DB 22,2Ah                   ; 1847
        DB 1Bh,"Y+      Enter source ",0; 1849
        DB 27,2Bh                   ; 1860
        DB 1Bh,"Y,      Enter destination ",0; 1862
        DB 16,2Ch                   ; 187E
        DB "CP/M filename: ",19h,0  ; 1880
        DB 18,2Dh                   ; 1891
        DB "VT-DOS filename: ",19h,0; 1893
        DB 17,2Eh                   ; 18A6
        DB 1Bh,"Y+      Copying ",0 ; 18A8
        DB 4,2Fh                    ; 18BA
        DB " to ",0                 ; 18BC
        DB 4,30h                    ; 18C1
        DB 19h,0Dh,0Ah,19h,0        ; 18C3
        DB 32,31h                   ; 18C8
        DB 1Bh,"Y+       Enter CP/M filename: ",19h,0; 18CA
        DB 34,32h                   ; 18EB
        DB 1Bh,"Y+       Enter VT-DOS filename: ",19h,0; 18ED
        DB 32,33h                   ; 1910
        DB 1Bh,"Y7      Directory of CP/M disk ",0; 1912
        DB 34,34h                   ; 1933
        DB 1Bh,"Y7      Directory of VT-DOS disk ",0; 1935
        DB 7,35h                    ; 1958
        DB "K free",19h,0           ; 195A
        DB 41,36h                   ; 1962
        DB 1Bh,"Y+       Enter CP/M filename to erase: ",19h,0; 1964
        DB 43,37h                   ; 198E
        DB 1Bh,"Y+       Enter VT-DOS filename to erase: ",19h,0; 1990
        DB 33,38h                   ; 19BC
        DB 1Bh,"Y+      Enter CP/M drive name: ",19h,0; 19BE
        DB 44,39h                   ; 19E0
        DB 1Bh,"Y+      Enter VT-DOS drive and path name: ",19h,0; 19E2
        DB 39,3Ah                   ; 1A0F
        DB 0Bh,"               Select CP/M disk format",0; 1A11
        DB 2,3Bh                    ; 1A39
        DB ") ",0                   ; 1A3B
        DB 32,3Ch                   ; 1A3E
        DB "     1) Previous formats page",19h,0Dh,0Ah,0; 1A40
        DB 31,3Dh                   ; 1A61
        DB "     9) Next page of formats",19h,0Dh,0Ah,0; 1A63
        DB 38,3Eh                   ; 1A83
        DB "     0) EXIT to operating system",19h,0Dh,0Ah,19h,0Dh,0Ah,0; 1A85
        DB 26,3Fh                   ; 1AAC
        DB 1Bh,"Y.      Select option : ",19h,0; 1AAE
        DB 5,40h                    ; 1AC9
        DB 1Bh,"Y. ",19h,0          ; 1ACB
        DB 0FFh                     ; 1AD1

;---------------------------------------------------------------------------
; ÜZENET KERESÉSE
; Be: A = szám. Ki: HL = szöveg, CY = 1 ha nincs ilyen.
;---------------------------------------------------------------------------
FIND_MSG:
        PUSH BC                     ; 1AD2  C5
        LD HL,MSGTAB                ; 1AD3  210913
        LD BC,0                     ; 1AD6  010000
L1AD9:
        ADD HL,BC                   ; 1AD9  09
        LD C,(HL)                   ; 1ADA  4E
        INC C                       ; 1ADB  0C          a hossz FFh: a tábla vége
        SCF                         ; 1ADC  37
        JR Z,L1AE4                  ; 1ADD  2805
        INC HL                      ; 1ADF  23
        CP (HL)                     ; 1AE0  BE
        INC HL                      ; 1AE1  23
        JR NZ,L1AD9                 ; 1AE2  20F5
L1AE4:
        POP BC                      ; 1AE4  C1
        RET                         ; 1AE5  C9

;---------------------------------------------------------------------------
; NAGYBETŰSÍTÉS (a-z, valamint a 90h-98h -> 80h-88h kódok)
;---------------------------------------------------------------------------
UPCASE:
        CP 61h                      ; 1AE6  FE61
        RET C                       ; 1AE8  D8
        CP 7Bh                      ; 1AE9  FE7B
        JR C,L1AF6                  ; 1AEB  3809
        CP 90h                      ; 1AED  FE90
        RET C                       ; 1AEF  D8
        CP 99h                      ; 1AF0  FE99
        RET NC                      ; 1AF2  D0
        SUB 10h                     ; 1AF3  D610
        RET                         ; 1AF5  C9
L1AF6:
        SUB 20h                     ; 1AF6  D620
        RET                         ; 1AF8  C9

;---------------------------------------------------------------------------
; SAJÁT CP/M LEMEZKEZELŐ
; Be: C = BDOS funkció, DE = FCB vagy cím. Csak azt valósítja meg, ami a másoláshoz kell.
;---------------------------------------------------------------------------
CPM_BDOS:
        LD (FCB_ADR),DE             ; 1AF9  ED532E1F
        PUSH DE                     ; 1AFD  D5
        POP IX                      ; 1AFE  DDE1
        LD A,C                      ; 1B00  79
        CP 26h                      ; 1B01  FE26        26h: blokkos írás
        JP Z,CPM_BLKWR              ; 1B03  CA701E
        CP 27h                      ; 1B06  FE27        27h: blokkos olvasás
        JP Z,CPM_BLKRD              ; 1B08  CAD51D
        CP 1Ch                      ; 1B0B  FE1C
        RET NC                      ; 1B0D  D0
        PUSH HL                     ; 1B0E  E5
        PUSH BC                     ; 1B0F  C5
        LD B,0                      ; 1B10  0600
        LD HL,CPM_JPTAB             ; 1B12  21261B
        ADD HL,BC                   ; 1B15  09
        ADD HL,BC                   ; 1B16  09
        LD A,(HL)                   ; 1B17  7E
        INC HL                      ; 1B18  23
        LD H,(HL)                   ; 1B19  66
        LD L,A                      ; 1B1A  6F
        POP BC                      ; 1B1B  C1
        EX (SP),HL                  ; 1B1C  E3
        LD (FCB_ADR),DE             ; 1B1D  ED532E1F
        LD IX,(FCB_ADR)             ; 1B21  DD2A2E1F
CPM_NOP:
        RET                         ; 1B25  C9          nem megvalósított funkció: azonnal visszatér

; ugrótábla a 00h-1Bh funkciókhoz
; (csak 27 elem van, az 1Bh már a következő rutin kódját olvasná; a program nem hívja)
CPM_JPTAB:
        DW CPM_NOP                  ; 1B26              00h
        DW CPM_NOP                  ; 1B28              01h
        DW CPM_NOP                  ; 1B2A              02h
        DW CPM_NOP                  ; 1B2C              03h
        DW CPM_NOP                  ; 1B2E              04h
        DW CPM_NOP                  ; 1B30              05h
        DW CPM_NOP                  ; 1B32              06h
        DW CPM_NOP                  ; 1B34              07h
        DW CPM_NOP                  ; 1B36              08h
        DW CPM_NOP                  ; 1B38              09h
        DW CPM_NOP                  ; 1B3A              0Ah
        DW CPM_NOP                  ; 1B3C              0Bh
        DW CPM_NOP                  ; 1B3E              0Ch
        DW CPM_NOP                  ; 1B40              0Dh
        DW CPM_SELECT               ; 1B42              0Eh
        DW CPM_OPEN                 ; 1B44              0Fh
        DW CPM_CLOSE                ; 1B46              10h
        DW CPM_FIRST                ; 1B48              11h
        DW CPM_NEXT                 ; 1B4A              12h
        DW CPM_DELETE               ; 1B4C              13h
        DW CPM_NOP                  ; 1B4E              14h
        DW CPM_NOP                  ; 1B50              15h
        DW CPM_MAKE                 ; 1B52              16h
        DW CPM_NOP                  ; 1B54              17h
        DW CPM_NOP                  ; 1B56              18h
        DW CPM_NOP                  ; 1B58              19h
        DW CPM_SETDMA               ; 1B5A              1Ah

;---------------------------------------------------------------------------
; 0Eh: LEMEZ KIVÁLASZTÁSA
; Lemez felismerése, foglaltsági térkép, szabad blokkok számlálása.
;---------------------------------------------------------------------------
CPM_SELECT:
        CALL DETECT_DISK            ; 1B5C  CDB81F
        OR A                        ; 1B5F  B7
        RET NZ                      ; 1B60  C0
        CALL DMA_DIR                ; 1B61  CDF81E
        CALL BUILD_ALV              ; 1B64  CD891B
        PUSH AF                     ; 1B67  F5
        CALL DMA_USER               ; 1B68  CD031F
        POP AF                      ; 1B6B  F1
        RET NZ                      ; 1B6C  C0
        LD BC,0FFFFh                ; 1B6D  01FFFF
        LD DE,0                     ; 1B70  110000
L1B73:
        INC BC                      ; 1B73  03
        CALL ALV_BIT                ; 1B74  CD031C
        AND (HL)                    ; 1B77  A6
        JR NZ,L1B7B                 ; 1B78  2001
        INC DE                      ; 1B7A  13
L1B7B:
        LD HL,(DPB_DSM)             ; 1B7B  2A1226
        OR A                        ; 1B7E  B7
        SBC HL,BC                   ; 1B7F  ED42
        JR NZ,L1B73                 ; 1B81  20F0
        LD (FREE_BLOCKS),DE         ; 1B83  ED53B11F    szabad blokkok száma
        XOR A                       ; 1B87  AF
        RET                         ; 1B88  C9

;---------------------------------------------------------------------------
; FOGLALTSÁGI TÉRKÉP FELÉPÍTÉSE A KÖNYVTÁRBÓL
;---------------------------------------------------------------------------
BUILD_ALV:
        LD HL,ALV                   ; 1B89  212527
        LD BC,(ALV_LEN)             ; 1B8C  ED4B2127
L1B90:
        LD (HL),0                   ; 1B90  3600
        INC HL                      ; 1B92  23
        DEC BC                      ; 1B93  0B
        LD A,B                      ; 1B94  78
        OR C                        ; 1B95  B1
        JR NZ,L1B90                 ; 1B96  20F8
        LD HL,(DPB_AL)              ; 1B98  2A1626      a könyvtár blokkjai (AL0, AL1)
        LD (ALV),HL                 ; 1B9B  222527
        LD HL,0                     ; 1B9E  210000
L1BA1:
        LD A,L                      ; 1BA1  7D
        AND 3                       ; 1BA2  E603        128 bájtos rekordonként 4 bejegyzés
        JR NZ,L1BB1                 ; 1BA4  200B
        PUSH HL                     ; 1BA6  E5
        CALL ENTRY_REC              ; 1BA7  CD8B1C
        CALL RD_LOGICAL             ; 1BAA  CD121F
        OR A                        ; 1BAD  B7
        POP HL                      ; 1BAE  E1
        RET NZ                      ; 1BAF  C0
        XOR A                       ; 1BB0  AF
L1BB1:
        EX DE,HL                    ; 1BB1  EB
        CALL ENTRY_ADR              ; 1BB2  CDC81D
        LD A,(HL)                   ; 1BB5  7E
        CP 0E5h                     ; 1BB6  FEE5        E5h: törölt vagy üres
        JR Z,L1BDB                  ; 1BB8  2821
        PUSH DE                     ; 1BBA  D5
        LD BC,10h                   ; 1BBB  011000
        ADD HL,BC                   ; 1BBE  09
        LD D,10h                    ; 1BBF  1610
        LD A,(DPB_DSMH)             ; 1BC1  3A1326      DSM felső bájtja: 8 vagy 16 bites blokkszámok
        LD E,A                      ; 1BC4  5F
L1BC5:
        LD C,(HL)                   ; 1BC5  4E
        LD B,0                      ; 1BC6  0600
        LD A,E                      ; 1BC8  7B
        OR A                        ; 1BC9  B7
        JR Z,L1BCF                  ; 1BCA  2803
        INC HL                      ; 1BCC  23
        LD B,(HL)                   ; 1BCD  46
        DEC D                       ; 1BCE  15
L1BCF:
        PUSH HL                     ; 1BCF  E5
        CALL ALV_BIT                ; 1BD0  CD031C
        OR (HL)                     ; 1BD3  B6
        LD (HL),A                   ; 1BD4  77          blokk foglaltnak jelölve
        POP HL                      ; 1BD5  E1
        INC HL                      ; 1BD6  23
        DEC D                       ; 1BD7  15
        JR NZ,L1BC5                 ; 1BD8  20EB
        POP DE                      ; 1BDA  D1
L1BDB:
        LD HL,(DPB_DRM)             ; 1BDB  2A1426
        OR A                        ; 1BDE  B7
        SBC HL,DE                   ; 1BDF  ED52
        INC DE                      ; 1BE1  13
        EX DE,HL                    ; 1BE2  EB
        JR NZ,L1BA1                 ; 1BE3  20BC
        XOR A                       ; 1BE5  AF
        RET                         ; 1BE6  C9

;---------------------------------------------------------------------------
; AZ ELSŐ SZABAD BLOKK LEFOGLALÁSA
; Ki: BC = blokk, CY = 1 ha tele a lemez.
;---------------------------------------------------------------------------
ALLOC_BLOCK:
        LD BC,0FFFFh                ; 1BE7  01FFFF
L1BEA:
        INC BC                      ; 1BEA  03
        CALL ALV_BIT                ; 1BEB  CD031C
        PUSH BC                     ; 1BEE  C5
        LD B,A                      ; 1BEF  47
        AND (HL)                    ; 1BF0  A6
        JR Z,L1BFE                  ; 1BF1  280B
        POP BC                      ; 1BF3  C1
        LD HL,(DPB_DSM)             ; 1BF4  2A1226
        OR A                        ; 1BF7  B7
        SBC HL,BC                   ; 1BF8  ED42
        JR NZ,L1BEA                 ; 1BFA  20EE
        SCF                         ; 1BFC  37
        RET                         ; 1BFD  C9
L1BFE:
        LD A,B                      ; 1BFE  78
        OR (HL)                     ; 1BFF  B6
        LD (HL),A                   ; 1C00  77
        POP BC                      ; 1C01  C1
        RET                         ; 1C02  C9

;---------------------------------------------------------------------------
; BC BLOKK BITJE: HL = bájt, A = maszk
;---------------------------------------------------------------------------
ALV_BIT:
        PUSH DE                     ; 1C03  D5
        PUSH BC                     ; 1C04  C5
        SRL B                       ; 1C05  CB38
        RR C                        ; 1C07  CB19
        SRL B                       ; 1C09  CB38
        RR C                        ; 1C0B  CB19
        SRL B                       ; 1C0D  CB38
        RR C                        ; 1C0F  CB19
        LD HL,ALV                   ; 1C11  212527
        ADD HL,BC                   ; 1C14  09
        POP BC                      ; 1C15  C1
        PUSH BC                     ; 1C16  C5
        LD A,C                      ; 1C17  79
        AND 7                       ; 1C18  E607
        INC A                       ; 1C1A  3C
        LD B,A                      ; 1C1B  47
        XOR A                       ; 1C1C  AF
        SCF                         ; 1C1D  37
L1C1E:
        RRA                         ; 1C1E  1F
        DJNZ L1C1E                  ; 1C1F  10FD
        POP BC                      ; 1C21  C1
        POP DE                      ; 1C22  D1
        RET                         ; 1C23  C9

;---------------------------------------------------------------------------
; 11h: ELSŐ KERESÉSE
;---------------------------------------------------------------------------
CPM_FIRST:
        XOR A                       ; 1C24  AF
        LD (ANY_EXT),A              ; 1C25  32301F
SRCH_START:
        LD HL,0                     ; 1C28  210000
        JR SRCH_LOOP                ; 1C2B  1813

;---------------------------------------------------------------------------
; 12h: KÖVETKEZŐ KERESÉSE
; Ki: A = 0-3 a bejegyzés helye a pufferben, FFh = nincs több.
;---------------------------------------------------------------------------
CPM_NEXT:
        XOR A                       ; 1C2D  AF
        LD (ANY_EXT),A              ; 1C2E  32301F
SRCH_CONT:
        LD DE,(DIR_IDX)             ; 1C31  ED5B281F
        LD HL,(DPB_DRM)             ; 1C35  2A1426
        OR A                        ; 1C38  B7
        SBC HL,DE                   ; 1C39  ED52
        LD A,0FFh                   ; 1C3B  3EFF
        RET Z                       ; 1C3D  C8
        INC DE                      ; 1C3E  13
        EX DE,HL                    ; 1C3F  EB
SRCH_LOOP:
        LD (DIR_IDX),HL             ; 1C40  22281F
        CALL ENTRY_REC              ; 1C43  CD8B1C
        PUSH AF                     ; 1C46  F5
        OR A                        ; 1C47  B7
        JR NZ,L1C54                 ; 1C48  200A
        CALL RD_LOGICAL             ; 1C4A  CD121F
        OR A                        ; 1C4D  B7
        JR Z,L1C54                  ; 1C4E  2804
        POP AF                      ; 1C50  F1
        LD A,0FFh                   ; 1C51  3EFF
        RET                         ; 1C53  C9
L1C54:
        POP AF                      ; 1C54  F1
        CALL ENTRY_ADR              ; 1C55  CDC81D
        LD DE,(FCB_ADR)             ; 1C58  ED5B2E1F
        CALL MATCH_ENTRY            ; 1C5C  CD681C
        JR NZ,SRCH_CONT             ; 1C5F  20D0
        LD HL,(DIR_IDX)             ; 1C61  2A281F
        CALL ENTRY_REC              ; 1C64  CD8B1C
        RET                         ; 1C67  C9

;---------------------------------------------------------------------------
; BEJEGYZÉS ÖSSZEVETÉSE A MINTÁVAL (Z = egyezik)
; Csak a 0. felhasználói területet látja; ? mindenre illik.
;---------------------------------------------------------------------------
MATCH_ENTRY:
        XOR A                       ; 1C68  AF
        CP (HL)                     ; 1C69  BE
        RET NZ                      ; 1C6A  C0
        INC HL                      ; 1C6B  23
        INC DE                      ; 1C6C  13
        LD B,11                     ; 1C6D  060B
L1C6F:
        LD A,(DE)                   ; 1C6F  1A
        CP 3Fh                      ; 1C70  FE3F
        JR Z,L1C76                  ; 1C72  2802
        CP (HL)                     ; 1C74  BE
        RET NZ                      ; 1C75  C0
L1C76:
        INC HL                      ; 1C76  23
        INC DE                      ; 1C77  13
        DJNZ L1C6F                  ; 1C78  10F5
        LD A,(ANY_EXT)              ; 1C7A  3A301F      törléskor minden extent illik
        OR A                        ; 1C7D  B7
        JR Z,L1C82                  ; 1C7E  2802
        XOR A                       ; 1C80  AF
        RET                         ; 1C81  C9
L1C82:
        LD A,(DE)                   ; 1C82  1A
        XOR (HL)                    ; 1C83  AE
        LD B,A                      ; 1C84  47
        LD A,(DPB_EXM)              ; 1C85  3A1126
        CPL                         ; 1C88  2F
        AND B                       ; 1C89  A0          extent összevetése EXM figyelembevételével
        RET                         ; 1C8A  C9

;---------------------------------------------------------------------------
; BEJEGYZÉSSZÁM (HL) -> HL = rekord, A = helye a rekordban
;---------------------------------------------------------------------------
ENTRY_REC:
        LD A,L                      ; 1C8B  7D
        AND 3                       ; 1C8C  E603
        SRL H                       ; 1C8E  CB3C
        RR L                        ; 1C90  CB1D
        SRL H                       ; 1C92  CB3C
        RR L                        ; 1C94  CB1D
        RET                         ; 1C96  C9

;---------------------------------------------------------------------------
; 13h: TÖRLÉS
; Minden illeszkedő extentet E5h-val jelöl, majd újraépíti a térképet.
;---------------------------------------------------------------------------
CPM_DELETE:
        LD A,0FFh                   ; 1C97  3EFF
        LD (ANY_EXT),A              ; 1C99  32301F
        CALL DMA_DIR                ; 1C9C  CDF81E
        CALL SRCH_START             ; 1C9F  CD281C
        CP 0FFh                     ; 1CA2  FEFF
        JR Z,L1CC2                  ; 1CA4  281C
        CALL KILL_ENTRY             ; 1CA6  CDC81C
        JR NZ,L1CBD                 ; 1CA9  2012
L1CAB:
        LD DE,(FCB_ADR)             ; 1CAB  ED5B2E1F
        CALL SRCH_CONT              ; 1CAF  CD311C
        SUB 0FFh                    ; 1CB2  D6FF
        JR Z,L1CBD                  ; 1CB4  2807
        ADD A,0FFh                  ; 1CB6  C6FF
        CALL KILL_ENTRY             ; 1CB8  CDC81C
        JR Z,L1CAB                  ; 1CBB  28EE
L1CBD:
        PUSH AF                     ; 1CBD  F5
        CALL BUILD_ALV              ; 1CBE  CD891B
        POP AF                      ; 1CC1  F1
L1CC2:
        PUSH AF                     ; 1CC2  F5
        CALL DMA_USER               ; 1CC3  CD031F
        POP AF                      ; 1CC6  F1
        RET                         ; 1CC7  C9
KILL_ENTRY:
        CALL ENTRY_ADR              ; 1CC8  CDC81D
        LD A,0E5h                   ; 1CCB  3EE5
        LD (HL),A                   ; 1CCD  77
        LD HL,(DIR_IDX)             ; 1CCE  2A281F
        CALL ENTRY_REC              ; 1CD1  CD8B1C
        CALL WR_DIR                 ; 1CD4  CD1C1F
        OR A                        ; 1CD7  B7
        RET                         ; 1CD8  C9

;---------------------------------------------------------------------------
; 0Fh: MEGNYITÁS
;---------------------------------------------------------------------------
CPM_OPEN:
        CALL DMA_DIR                ; 1CD9  CDF81E
        CALL CPM_FIRST              ; 1CDC  CD241C
        CP 0FFh                     ; 1CDF  FEFF
        JR Z,L1D07                  ; 1CE1  2824
        CALL ENTRY_ADR              ; 1CE3  CDC81D
        LD A,(IX+12)                ; 1CE6  DD7E0C
        LD DE,(FCB_ADR)             ; 1CE9  ED5B2E1F
        INC DE                      ; 1CED  13
        INC HL                      ; 1CEE  23
        LD BC,1Fh                   ; 1CEF  011F00
        LDIR                        ; 1CF2  EDB0        a bejegyzés másolása az FCB-be
        CP (IX+12)                  ; 1CF4  DDBE0C      nem az utolsó extent: RC = 80h
        LD (IX+12),A                ; 1CF7  DD770C
        JR Z,L1D06                  ; 1CFA  280A
        LD (IX+15),80h              ; 1CFC  DD360F80
        JR C,L1D06                  ; 1D00  3804
        LD (IX+15),0                ; 1D02  DD360F00
L1D06:
        XOR A                       ; 1D06  AF
L1D07:
        PUSH AF                     ; 1D07  F5
        CALL DMA_USER               ; 1D08  CD031F
        POP AF                      ; 1D0B  F1
        RET                         ; 1D0C  C9

;---------------------------------------------------------------------------
; 16h: LÉTREHOZÁS / ÚJ EXTENT
;---------------------------------------------------------------------------
CPM_MAKE:
        LD (IX+15),0                ; 1D0D  DD360F00
        LD (IX+13),0                ; 1D11  DD360D00
        LD (IX+14),0                ; 1D15  DD360E00
        LD A,(DPB_EXM)              ; 1D19  3A1126      ugyanabban a fizikai bejegyzésben marad?
        AND (IX+12)                 ; 1D1C  DDA60C
        JR Z,L1D23                  ; 1D1F  2802
        XOR A                       ; 1D21  AF
        RET                         ; 1D22  C9
L1D23:
        CALL DMA_DIR                ; 1D23  CDF81E
        LD DE,(FCB_ADR)             ; 1D26  ED5B2E1F
        LD HL,10h                   ; 1D2A  211000
        ADD HL,DE                   ; 1D2D  19
        LD B,10h                    ; 1D2E  0610
L1D30:
        LD (HL),0                   ; 1D30  3600
        INC HL                      ; 1D32  23
        DJNZ L1D30                  ; 1D33  10FB
        LD HL,0                     ; 1D35  210000
        LD (DIR_IDX),HL             ; 1D38  22281F
L1D3B:
        CALL ENTRY_REC              ; 1D3B  CD8B1C
        PUSH AF                     ; 1D3E  F5
        CALL RD_LOGICAL             ; 1D3F  CD121F
        OR A                        ; 1D42  B7
        JR Z,L1D4A                  ; 1D43  2805
        POP AF                      ; 1D45  F1
        LD A,0FFh                   ; 1D46  3EFF
        JR L1D89                    ; 1D48  183F
L1D4A:
        POP AF                      ; 1D4A  F1
        CALL ENTRY_ADR              ; 1D4B  CDC81D
        LD A,(HL)                   ; 1D4E  7E
        CP 0E5h                     ; 1D4F  FEE5        szabad bejegyzés keresése
        JR Z,L1D72                  ; 1D51  281F
        LD DE,(DIR_IDX)             ; 1D53  ED5B281F
        LD HL,(DPB_DRM)             ; 1D57  2A1426
        OR A                        ; 1D5A  B7
        SBC HL,DE                   ; 1D5B  ED52
        LD A,0FFh                   ; 1D5D  3EFF        megtelt a könyvtár
        JR Z,L1D89                  ; 1D5F  2828
        INC DE                      ; 1D61  13
        LD (DIR_IDX),DE             ; 1D62  ED53281F
        EX DE,HL                    ; 1D66  EB
        LD A,L                      ; 1D67  7D
        AND 3                       ; 1D68  E603
        JR Z,L1D3B                  ; 1D6A  28CF
        CALL ENTRY_REC              ; 1D6C  CD8B1C
        PUSH AF                     ; 1D6F  F5
        JR L1D4A                    ; 1D70  18D8
L1D72:
        LD DE,(FCB_ADR)             ; 1D72  ED5B2E1F
        EX DE,HL                    ; 1D76  EB
        LD BC,20h                   ; 1D77  012000
        PUSH DE                     ; 1D7A  D5
        LDIR                        ; 1D7B  EDB0
        POP DE                      ; 1D7D  D1
        XOR A                       ; 1D7E  AF
        LD (DE),A                   ; 1D7F  12
        LD HL,(DIR_IDX)             ; 1D80  2A281F
        CALL ENTRY_REC              ; 1D83  CD8B1C
        CALL WR_DIR                 ; 1D86  CD1C1F
L1D89:
        PUSH AF                     ; 1D89  F5
        CALL DMA_USER               ; 1D8A  CD031F
        POP AF                      ; 1D8D  F1
        OR A                        ; 1D8E  B7
        RET                         ; 1D8F  C9

;---------------------------------------------------------------------------
; 10h: LEZÁRÁS (FCB visszaírása a könyvtárba, pufferürítés)
;---------------------------------------------------------------------------
CPM_CLOSE:
        CALL DMA_DIR                ; 1D90  CDF81E
        LD HL,(DIR_IDX)             ; 1D93  2A281F
        CALL ENTRY_REC              ; 1D96  CD8B1C
        PUSH AF                     ; 1D99  F5
        CALL RD_LOGICAL             ; 1D9A  CD121F
        OR A                        ; 1D9D  B7
        JR Z,L1DA3                  ; 1D9E  2803
        POP AF                      ; 1DA0  F1
        JR L1DC2                    ; 1DA1  181F
L1DA3:
        POP AF                      ; 1DA3  F1
        CALL ENTRY_ADR              ; 1DA4  CDC81D
        LD DE,(FCB_ADR)             ; 1DA7  ED5B2E1F
        LD BC,20h                   ; 1DAB  012000
        EX DE,HL                    ; 1DAE  EB
        PUSH DE                     ; 1DAF  D5
        LDIR                        ; 1DB0  EDB0
        POP DE                      ; 1DB2  D1
        XOR A                       ; 1DB3  AF
        LD (DE),A                   ; 1DB4  12
        LD HL,(DIR_IDX)             ; 1DB5  2A281F
        CALL ENTRY_REC              ; 1DB8  CD8B1C
        CALL WR_DIR                 ; 1DBB  CD1C1F
        OR A                        ; 1DBE  B7
        CALL Z,FLUSH                ; 1DBF  CC3220
L1DC2:
        PUSH AF                     ; 1DC2  F5
        CALL DMA_USER               ; 1DC3  CD031F
        POP AF                      ; 1DC6  F1
        RET                         ; 1DC7  C9

;---------------------------------------------------------------------------
; HL = könyvtárpuffer + A * 32
;---------------------------------------------------------------------------
ENTRY_ADR:
        ADD A,A                     ; 1DC8  87
        ADD A,A                     ; 1DC9  87
        ADD A,A                     ; 1DCA  87
        ADD A,A                     ; 1DCB  87
        ADD A,A                     ; 1DCC  87
        LD C,A                      ; 1DCD  4F
        LD B,0                      ; 1DCE  0600
        LD HL,(DMA_ADR)             ; 1DD0  2A2A1F
        ADD HL,BC                   ; 1DD3  09
        RET                         ; 1DD4  C9

;---------------------------------------------------------------------------
; 27h: BLOKKOS OLVASÁS (HL = rekordszám)
; Ki: HL = ténylegesen olvasott rekordok.
;---------------------------------------------------------------------------
CPM_BLKRD:
        PUSH HL                     ; 1DD5  E5
L1DD6:
        PUSH HL                     ; 1DD6  E5
        PUSH DE                     ; 1DD7  D5
        LD A,H                      ; 1DD8  7C
        OR L                        ; 1DD9  B5
        JR Z,L1DF2                  ; 1DDA  2816
        CALL READ_REC               ; 1DDC  CDF91D
        OR A                        ; 1DDF  B7
        JR NZ,L1DF2                 ; 1DE0  2010
        LD HL,(DMA_ADR)             ; 1DE2  2A2A1F
        LD BC,80h                   ; 1DE5  018000
        ADD HL,BC                   ; 1DE8  09
        EX DE,HL                    ; 1DE9  EB
        CALL CPM_SETDMA             ; 1DEA  CD071F
        POP DE                      ; 1DED  D1
        POP HL                      ; 1DEE  E1
        DEC HL                      ; 1DEF  2B
        JR L1DD6                    ; 1DF0  18E4
L1DF2:
        POP DE                      ; 1DF2  D1
        POP BC                      ; 1DF3  C1
        POP HL                      ; 1DF4  E1
        OR A                        ; 1DF5  B7
        SBC HL,BC                   ; 1DF6  ED42
        RET                         ; 1DF8  C9

;---------------------------------------------------------------------------
; EGY REKORD OLVASÁSA (CR szerint)
;---------------------------------------------------------------------------
READ_REC:
        LD A,(IX+20h)               ; 1DF9  DD7E20
        CP 80h                      ; 1DFC  FE80        extent vége: a következő megnyitása
        JR NZ,L1E0D                 ; 1DFE  200D
        LD (IX+20h),0               ; 1E00  DD362000
        INC (IX+12)                 ; 1E04  DD340C
        CALL CPM_OPEN               ; 1E07  CDD91C
        OR A                        ; 1E0A  B7
        JR NZ,L1E30                 ; 1E0B  2023
L1E0D:
        LD A,(IX+20h)               ; 1E0D  DD7E20
        CP (IX+15)                  ; 1E10  DDBE0F      RC-n túl: fájlvég
        JR NC,L1E30                 ; 1E13  301B
        CALL BLOCK_PTR              ; 1E15  CD331E
        LD A,(DPB_DSMH)             ; 1E18  3A1326
        OR A                        ; 1E1B  B7
        LD B,A                      ; 1E1C  47
        LD C,(HL)                   ; 1E1D  4E
        JR Z,L1E22                  ; 1E1E  2802
        INC HL                      ; 1E20  23
        LD B,(HL)                   ; 1E21  46
L1E22:
        LD A,B                      ; 1E22  78
        OR C                        ; 1E23  B1
        JR Z,L1E30                  ; 1E24  280A        0. blokk: nincs adat
        CALL BLOCK_REC              ; 1E26  CD5B1E
        INC (IX+20h)                ; 1E29  DD3420
        CALL RD_LOGICAL             ; 1E2C  CD121F
        RET                         ; 1E2F  C9
L1E30:
        LD A,0FFh                   ; 1E30  3EFF
        RET                         ; 1E32  C9

;---------------------------------------------------------------------------
; HL = A REKORD BLOKKSZÁMÁNAK HELYE AZ FCB-BEN
;---------------------------------------------------------------------------
BLOCK_PTR:
        LD A,(DPB_EXM)              ; 1E33  3A1126
        AND (IX+12)                 ; 1E36  DDA60C
        LD H,A                      ; 1E39  67
        LD A,(IX+20h)               ; 1E3A  DD7E20
        ADD A,A                     ; 1E3D  87
        LD L,A                      ; 1E3E  6F
        LD A,(DPB_BSH)              ; 1E3F  3A0F26
        LD B,A                      ; 1E42  47
        INC B                       ; 1E43  04
L1E44:
        SRL H                       ; 1E44  CB3C
        RR L                        ; 1E46  CB1D
        DJNZ L1E44                  ; 1E48  10FA
        LD A,(DPB_DSMH)             ; 1E4A  3A1326
        OR A                        ; 1E4D  B7
        JR Z,L1E51                  ; 1E4E  2801
        ADD HL,HL                   ; 1E50  29
L1E51:
        LD DE,10h                   ; 1E51  111000
        ADD HL,DE                   ; 1E54  19
        LD DE,(FCB_ADR)             ; 1E55  ED5B2E1F
        ADD HL,DE                   ; 1E59  19
        RET                         ; 1E5A  C9

;---------------------------------------------------------------------------
; HL = BC BLOKK ÉS CR SZERINTI ABSZOLÚT REKORDSZÁM
;---------------------------------------------------------------------------
BLOCK_REC:
        LD L,C                      ; 1E5B  69
        LD H,B                      ; 1E5C  60
        LD A,(DPB_BSH)              ; 1E5D  3A0F26
        OR A                        ; 1E60  B7
        JR Z,L1E67                  ; 1E61  2804
        LD B,A                      ; 1E63  47
L1E64:
        ADD HL,HL                   ; 1E64  29
        DJNZ L1E64                  ; 1E65  10FD
L1E67:
        LD A,(DPB_BLM)              ; 1E67  3A1026
        AND (IX+20h)                ; 1E6A  DDA620
        ADD A,L                     ; 1E6D  85
        LD L,A                      ; 1E6E  6F
        RET                         ; 1E6F  C9

;---------------------------------------------------------------------------
; 26h: BLOKKOS ÍRÁS (HL = rekordszám)
; Ki: A = 0 rendben, FFh = tele a lemez vagy a könyvtár.
;---------------------------------------------------------------------------
CPM_BLKWR:
        PUSH HL                     ; 1E70  E5
        PUSH DE                     ; 1E71  D5
        LD A,H                      ; 1E72  7C
        OR L                        ; 1E73  B5
        JR Z,L1E8C                  ; 1E74  2816
        CALL WRITE_REC              ; 1E76  CD8F1E
        OR A                        ; 1E79  B7
        JR NZ,L1E8C                 ; 1E7A  2010
        LD HL,(DMA_ADR)             ; 1E7C  2A2A1F
        LD BC,80h                   ; 1E7F  018000
        ADD HL,BC                   ; 1E82  09
        EX DE,HL                    ; 1E83  EB
        CALL CPM_SETDMA             ; 1E84  CD071F
        POP DE                      ; 1E87  D1
        POP HL                      ; 1E88  E1
        DEC HL                      ; 1E89  2B
        JR CPM_BLKWR                ; 1E8A  18E4
L1E8C:
        POP DE                      ; 1E8C  D1
        POP HL                      ; 1E8D  E1
        RET                         ; 1E8E  C9

;---------------------------------------------------------------------------
; EGY REKORD ÍRÁSA
;---------------------------------------------------------------------------
WRITE_REC:
        LD A,(IX+20h)               ; 1E8F  DD7E20
        CP 80h                      ; 1E92  FE80
        JR NZ,L1EAF                 ; 1E94  2019
        LD A,(IX+12)                ; 1E96  DD7E0C
        INC A                       ; 1E99  3C
        LD B,A                      ; 1E9A  47
        LD A,(DPB_EXM)              ; 1E9B  3A1126
        AND B                       ; 1E9E  A0
        CALL Z,CPM_CLOSE            ; 1E9F  CC901D      új bejegyzés kell: a régi lezárása
        LD (IX+20h),0               ; 1EA2  DD362000
        INC (IX+12)                 ; 1EA6  DD340C
        CALL CPM_MAKE               ; 1EA9  CD0D1D
        OR A                        ; 1EAC  B7
        JR NZ,WRITE_FULL            ; 1EAD  2046
L1EAF:
        CALL BLOCK_PTR              ; 1EAF  CD331E
        LD A,(DPB_DSMH)             ; 1EB2  3A1326
        OR A                        ; 1EB5  B7
        LD A,(HL)                   ; 1EB6  7E
        LD C,A                      ; 1EB7  4F
        LD B,0                      ; 1EB8  0600
        JR NZ,WRITE_16BIT           ; 1EBA  2026
        OR A                        ; 1EBC  B7
        LD A,0                      ; 1EBD  3E00
        JR NZ,WRITE_DATA            ; 1EBF  200A
        PUSH HL                     ; 1EC1  E5
        CALL ALLOC_BLOCK            ; 1EC2  CDE71B      új blokk foglalása
        POP HL                      ; 1EC5  E1
        JR C,WRITE_FULL             ; 1EC6  382D
        LD (HL),C                   ; 1EC8  71
L1EC9:
        LD A,2                      ; 1EC9  3E02        2 = új blokk első rekordja
WRITE_DATA:
        PUSH AF                     ; 1ECB  F5
        CALL BLOCK_REC              ; 1ECC  CD5B1E
        INC (IX+20h)                ; 1ECF  DD3420
        LD A,(IX+20h)               ; 1ED2  DD7E20
        CP (IX+15)                  ; 1ED5  DDBE0F
        JR C,L1EDD                  ; 1ED8  3803
        LD (IX+15),A                ; 1EDA  DD770F      RC növelése
L1EDD:
        POP AF                      ; 1EDD  F1
        CALL WR_LOGICAL             ; 1EDE  CD1E1F
        RET                         ; 1EE1  C9
WRITE_16BIT:
        INC HL                      ; 1EE2  23
        LD B,(HL)                   ; 1EE3  46
        OR B                        ; 1EE4  B0
        LD A,0                      ; 1EE5  3E00
        JR NZ,WRITE_DATA            ; 1EE7  20E2
        PUSH HL                     ; 1EE9  E5
        CALL ALLOC_BLOCK            ; 1EEA  CDE71B
        POP HL                      ; 1EED  E1
        JR C,WRITE_FULL             ; 1EEE  3805
        LD (HL),B                   ; 1EF0  70
        DEC HL                      ; 1EF1  2B
        LD (HL),C                   ; 1EF2  71
        JR L1EC9                    ; 1EF3  18D4
WRITE_FULL:
        LD A,0FFh                   ; 1EF5  3EFF
        RET                         ; 1EF7  C9

;---------------------------------------------------------------------------
; ÁTVITELI CÍM: SAJÁT KÖNYVTÁRPUFFER / VISSZA A HÍVÓÉRA / BEÁLLÍTÁS (1Ah)
;---------------------------------------------------------------------------
DMA_DIR:
        LD HL,(DMA_ADR)             ; 1EF8  2A2A1F
        LD (DMA_SAVE),HL            ; 1EFB  222C1F
        LD DE,DIRBUF                ; 1EFE  11311F
        JR CPM_SETDMA               ; 1F01  1804
DMA_USER:
        LD DE,(DMA_SAVE)            ; 1F03  ED5B2C1F
CPM_SETDMA:
        LD (DMA_ADR),DE             ; 1F07  ED532A1F
        LD B,D                      ; 1F0B  42
        LD C,E                      ; 1F0C  4B
        CALL SET_XFER               ; 1F0D  CDB31F
        XOR A                       ; 1F10  AF
        RET                         ; 1F11  C9

;---------------------------------------------------------------------------
; 128 BÁJTOS REKORD OLVASÁSA (HL = rekord)
;---------------------------------------------------------------------------
RD_LOGICAL:
        LD B,H                      ; 1F12  44
        LD C,L                      ; 1F13  4D
        PUSH IX                     ; 1F14  DDE5
        CALL READ128                ; 1F16  CD4F20
        POP IX                      ; 1F19  DDE1
        RET                         ; 1F1B  C9

;---------------------------------------------------------------------------
; REKORD ÍRÁSA (WR_DIR: könyvtár, azonnal lemezre; WR_LOGICAL: A = típus)
;---------------------------------------------------------------------------
WR_DIR:
        LD A,1                      ; 1F1C  3E01
WR_LOGICAL:
        LD B,H                      ; 1F1E  44
        LD C,L                      ; 1F1F  4D
        PUSH IX                     ; 1F20  DDE5
        CALL WRITE128               ; 1F22  CD6A20
        POP IX                      ; 1F25  DDE1
        RET                         ; 1F27  C9

; aktuális könyvtári bejegyzés száma
DIR_IDX:
        DB 00h,00h                  ; 1F28

; átviteli cím
DMA_ADR:
        DB 00h,00h                  ; 1F2A

; a hívó átviteli címe
DMA_SAVE:
        DB 00h,00h                  ; 1F2C

; a hívó FCB-je
FCB_ADR:
        DB 00h,00h                  ; 1F2E

; FFh: a keresés nem nézi az extentet
ANY_EXT:
        DB 00h                      ; 1F30

; 128 bájtos könyvtárpuffer
DIRBUF:
        DS 128,0                    ; 1F31

; szabad blokkok száma
FREE_BLOCKS:
        DB 00h,00h                  ; 1FB1
SET_XFER:
        LD (XFER_ADR),BC            ; 1FB3  ED43F821
        RET                         ; 1FB7  C9

;---------------------------------------------------------------------------
; CP/M LEMEZ FELISMERÉSE
; A lemez szektorazonosítóit olvasva ellenőrzi az oldal- és sávszámot. Ki: NZ = nem megfelelő lemez.
;---------------------------------------------------------------------------
DETECT_DISK:
        LD IX,DPB                   ; 1FB8  DD210D26
        LD A,(CPM_UNIT)             ; 1FBC  3AB107
        LD B,A                      ; 1FBF  47
        XOR A                       ; 1FC0  AF
        SCF                         ; 1FC1  37
L1FC2:
        RLA                         ; 1FC2  17
        DJNZ L1FC2                  ; 1FC3  10FD
        LD (IO_UNIT),A              ; 1FC5  320222      egység bitmaszkja: 1, 2, 4, 8
        LD A,(DRV_OPTS)             ; 1FC8  3AAD07
        AND 3                       ; 1FCB  E603
        LD B,A                      ; 1FCD  47
        BIT 0,(IX+15)               ; 1FCE  DDCB0F46    sűrűség: szimplánál a kapcsolók 5. bitje 1
        JR NZ,L1FD6                 ; 1FD2  2002
        SET 5,B                     ; 1FD4  CBE8
L1FD6:
        LD A,B                      ; 1FD6  78
        LD (IO_FLAGS),A             ; 1FD7  320122      DISKIO kapcsolói
        CALL DRV_RESET              ; 1FDA  CDE621      alaphelyzet
        LD H,6                      ; 1FDD  2606        6 = szektorazonosító olvasása
        LD C,0                      ; 1FDF  0E00
        LD D,8                      ; 1FE1  1608        a 8. sávon
        PUSH IX                     ; 1FE3  DDE5
        LD IX,SECTOR_ID             ; 1FE5  DD210722
        CALL DISK_RETRY             ; 1FE9  CD8E21
        POP IX                      ; 1FEC  DDE1
        LD A,(SECTOR_ID_SIDE)       ; 1FEE  3A0822
        OR A                        ; 1FF1  B7          a 0. oldal azonosítóját várja
        LD A,0FFh                   ; 1FF2  3EFF
        RET NZ                      ; 1FF4  C0
        LD A,(SECTOR_ID)            ; 1FF5  3A0722
        CP 8                        ; 1FF8  FE08        8-as sávszám: egyezik a sávtávolság
        JR Z,TRACK_OK               ; 1FFA  2810
        CP 4                        ; 1FFC  FE04        4-es: 40 sávos lemez, kettős léptetés kell
        JR Z,DOUBLE_STEP            ; 1FFE  2804
        LD A,0FFh                   ; 2000  3EFF
        OR A                        ; 2002  B7
        RET                         ; 2003  C9
DOUBLE_STEP:
        LD A,(IO_FLAGS)             ; 2004  3A0122
        SET 3,A                     ; 2007  CBDF
        LD (IO_FLAGS),A             ; 2009  320122
TRACK_OK:
        BIT 0,(IX+10h)              ; 200C  DDCB1046    kétoldalas formátum?
        JR Z,L202A                  ; 2010  2818
        LD H,6                      ; 2012  2606
        LD C,1                      ; 2014  0E01
        LD D,0FFh                   ; 2016  16FF        D=FFh: az aktuális sávon marad
        PUSH IX                     ; 2018  DDE5
        LD IX,SECTOR_ID             ; 201A  DD210722
        CALL DISK_RETRY             ; 201E  CD8E21
        POP IX                      ; 2021  DDE1
        LD A,(SECTOR_ID_SIDE)       ; 2023  3A0822
        DEC A                       ; 2026  3D          a hátoldalon 1-es oldalszám kell
        LD A,0FFh                   ; 2027  3EFF
        RET NZ                      ; 2029  C0
L202A:
        CALL DRV_RESET              ; 202A  CDE621
        CALL INVALIDATE             ; 202D  CD3E20
        XOR A                       ; 2030  AF
        RET                         ; 2031  C9

;---------------------------------------------------------------------------
; PISZKOS PUFFER KIÍRÁSA, GYORSÍTÓTÁR ÉRVÉNYTELENÍTÉSE
;---------------------------------------------------------------------------
FLUSH:
        LD A,(DIRTY)                ; 2032  3AFD21
        OR A                        ; 2035  B7
        CALL NZ,WR_SECTOR           ; 2036  C46421
        CALL INVALIDATE             ; 2039  CD3E20
        XOR A                       ; 203C  AF
        RET                         ; 203D  C9
INVALIDATE:
        LD HL,0FFFFh                ; 203E  21FFFF
        LD (BUF_SECTOR),HL          ; 2041  22FE21
        LD (UNA_REC),HL             ; 2044  22FA21
        XOR A                       ; 2047  AF
        LD (DIRTY),A                ; 2048  32FD21
        LD (UNA_CNT),A              ; 204B  32FC21
        RET                         ; 204E  C9

;---------------------------------------------------------------------------
; 128 BÁJTOS REKORD OLVASÁSA (BC = rekord)
; A fizikai szektort pufferelve bontja és egyesíti (blocking/deblocking).
;---------------------------------------------------------------------------
READ128:
        PUSH BC                     ; 204F  C5          CTRL-C figyelése
        LD C,11                     ; 2050  0E0B        BDOS 0Bh: konzolállapot
        CALL 05h                    ; 2052  CD0500
        POP BC                      ; 2055  C1
        LD IX,DPB                   ; 2056  DD210D26
        LD (REQ_REC),BC             ; 205A  ED43F421
        LD A,0FFh                   ; 205E  3EFF
        LD (IS_READ),A              ; 2060  32F221
        LD A,0                      ; 2063  3E00
        LD (WR_TYPE),A              ; 2065  32F121
        JR PREREAD                  ; 2068  1851

;---------------------------------------------------------------------------
; 128 BÁJTOS REKORD ÍRÁSA (BC = rekord, A = 0 adat, 1 könyvtár, 2 új blokk)
;---------------------------------------------------------------------------
WRITE128:
        PUSH AF                     ; 206A  F5
        PUSH BC                     ; 206B  C5
        LD C,11                     ; 206C  0E0B        BDOS 0Bh: konzolállapot
        CALL 05h                    ; 206E  CD0500
        POP BC                      ; 2071  C1
        POP AF                      ; 2072  F1
        LD IX,DPB                   ; 2073  DD210D26
        LD (REQ_REC),BC             ; 2077  ED43F421
        LD (WR_TYPE),A              ; 207B  32F121
        XOR A                       ; 207E  AF
        LD (IS_READ),A              ; 207F  32F221
        LD A,(IX+12h)               ; 2082  DD7E12
        OR A                        ; 2085  B7          128 bájtos szektornál nem kell előolvasás
        JR Z,NO_PREREAD             ; 2086  282D
        LD A,(WR_TYPE)              ; 2088  3AF121
        CP 2                        ; 208B  FE02
        JR NZ,L209C                 ; 208D  200D
        LD A,(IX+3)                 ; 208F  DD7E03      új blokk: ennyi rekordhoz nem kell előolvasni
        INC A                       ; 2092  3C
        LD (UNA_CNT),A              ; 2093  32FC21
        LD HL,(REQ_REC)             ; 2096  2AF421
        LD (UNA_REC),HL             ; 2099  22FA21
L209C:
        LD HL,UNA_CNT               ; 209C  21FC21
        LD A,(HL)                   ; 209F  7E
        OR A                        ; 20A0  B7
        JR Z,PREREAD                ; 20A1  2818
        DEC (HL)                    ; 20A3  35
        LD HL,(UNA_REC)             ; 20A4  2AFA21
        LD DE,(REQ_REC)             ; 20A7  ED5BF421
        OR A                        ; 20AB  B7
        SBC HL,DE                   ; 20AC  ED52
        JR NZ,PREREAD               ; 20AE  200B
        INC DE                      ; 20B0  13
        LD (UNA_REC),DE             ; 20B1  ED53FA21
NO_PREREAD:
        XOR A                       ; 20B5  AF
        LD (DO_PREREAD),A           ; 20B6  32F321
        JR XFER128                  ; 20B9  1808
PREREAD:
        XOR A                       ; 20BB  AF
        LD (UNA_CNT),A              ; 20BC  32FC21
        DEC A                       ; 20BF  3D
        LD (DO_PREREAD),A           ; 20C0  32F321
XFER128:
        LD HL,(REQ_REC)             ; 20C3  2AF421      rekord / SPT: sáv és sávon belüli rekord
        LD E,(IX)                   ; 20C6  DD5E00
        LD D,(IX+1)                 ; 20C9  DD5601
        CALL DIV16                  ; 20CC  CD4821
        LD C,(IX+13)                ; 20CF  DD4E0D      + OFF: fenntartott sávok
        LD B,(IX+14)                ; 20D2  DD460E
        ADD HL,BC                   ; 20D5  09
        LD A,L                      ; 20D6  7D
        LD (REQ_TRACK),A            ; 20D7  320422
        LD HL,DPB_XLT               ; 20DA  212126      szektorfordító tábla
        ADD HL,DE                   ; 20DD  19
        LD A,(HL)                   ; 20DE  7E
        DEC A                       ; 20DF  3D
        PUSH AF                     ; 20E0  F5
        LD B,(IX+12h)               ; 20E1  DD4612      szektorméret kitevője (0 = 128 bájt)
        INC B                       ; 20E4  04
        LD C,0                      ; 20E5  0E00
        JR L20EE                    ; 20E7  1805
L20E9:
        SRL A                       ; 20E9  CB3F
        SCF                         ; 20EB  37
        RL C                        ; 20EC  CB11
L20EE:
        DJNZ L20E9                  ; 20EE  10F9
        ADD A,(IX+13h)              ; 20F0  DD8613      első szektorszám hozzáadása
        LD (REQ_SECTOR),A           ; 20F3  320322
        POP AF                      ; 20F6  F1
        AND C                       ; 20F7  A1
        SRL A                       ; 20F8  CB3F        eltolás a szektoron belül
        LD H,A                      ; 20FA  67
        LD L,0                      ; 20FB  2E00
        RR L                        ; 20FD  CB1D
        LD BC,SECBUF                ; 20FF  010D22
        ADD HL,BC                   ; 2102  09
        LD (BUF_PTR),HL             ; 2103  220522
        LD HL,(BUF_SECTOR)          ; 2106  2AFE21
        LD DE,(REQ_SECTOR)          ; 2109  ED5B0322
        OR A                        ; 210D  B7
        SBC HL,DE                   ; 210E  ED52        ugyanaz a szektor van a pufferben?
        JR Z,XFER_COPY              ; 2110  2814
        LD A,(DIRTY)                ; 2112  3AFD21
        OR A                        ; 2115  B7
        CALL NZ,WR_SECTOR           ; 2116  C46421      piszkos puffer kiírása
        LD HL,(REQ_SECTOR)          ; 2119  2A0322
        LD (BUF_SECTOR),HL          ; 211C  22FE21
        LD A,(DO_PREREAD)           ; 211F  3AF321
        OR A                        ; 2122  B7
        CALL NZ,RD_SECTOR           ; 2123  C46821      szektor beolvasása, ha kell
XFER_COPY:
        LD HL,(BUF_PTR)             ; 2126  2A0522
        LD DE,(XFER_ADR)            ; 2129  ED5BF821
        LD A,(IS_READ)              ; 212D  3AF221
        OR A                        ; 2130  B7
        JR NZ,L2139                 ; 2131  2006
        LD A,0FFh                   ; 2133  3EFF
        LD (DIRTY),A                ; 2135  32FD21      írás: a puffer piszkos lesz
        EX DE,HL                    ; 2138  EB
L2139:
        LD BC,80h                   ; 2139  018000
        LDIR                        ; 213C  EDB0
        LD A,(WR_TYPE)              ; 213E  3AF121
        CP 1                        ; 2141  FE01        könyvtárnál azonnal kiírja
        CALL Z,WR_SECTOR            ; 2143  CC6421
        XOR A                       ; 2146  AF
        RET                         ; 2147  C9

;---------------------------------------------------------------------------
; HL / DE -> HL = hányados, DE = maradék
;---------------------------------------------------------------------------
DIV16:
        OR A                        ; 2148  B7
        LD A,H                      ; 2149  7C
        LD C,L                      ; 214A  4D
        LD HL,0                     ; 214B  210000
        LD B,10h                    ; 214E  0610
L2150:
        RL C                        ; 2150  CB11
        RLA                         ; 2152  17
        ADC HL,HL                   ; 2153  ED6A
        SBC HL,DE                   ; 2155  ED52
        JR NC,L215A                 ; 2157  3001
        ADD HL,DE                   ; 2159  19
L215A:
        CCF                         ; 215A  3F
        DJNZ L2150                  ; 215B  10F3
        RL C                        ; 215D  CB11
        RLA                         ; 215F  17
        EX DE,HL                    ; 2160  EB
        LD H,A                      ; 2161  67
        LD L,C                      ; 2162  69
        RET                         ; 2163  C9

;---------------------------------------------------------------------------
; FIZIKAI SZEKTOR ÍRÁSA (2) / OLVASÁSA (1)
;---------------------------------------------------------------------------
WR_SECTOR:
        LD H,2                      ; 2164  2602
        JR SECTOR_IO                ; 2166  1802
RD_SECTOR:
        LD H,1                      ; 2168  2601
SECTOR_IO:
        LD A,(BUF_TRACK)            ; 216A  3AFF21
        LD D,A                      ; 216D  57
        LD C,0                      ; 216E  0E00
        BIT 0,(IX+10h)              ; 2170  DDCB1046    kétoldalas: a sávszám alsó bitje az oldal
        JR Z,L217A                  ; 2174  2804
        SRL D                       ; 2176  CB3A
        RL C                        ; 2178  CB11
L217A:
        LD A,(BUF_SECTOR)           ; 217A  3AFE21
        LD E,A                      ; 217D  5F
        PUSH IX                     ; 217E  DDE5
        LD IX,SECBUF                ; 2180  DD210D22
        CALL DISK_RETRY             ; 2184  CD8E21
        POP IX                      ; 2187  DDE1
        XOR A                       ; 2189  AF
        LD (DIRTY),A                ; 218A  32FD21
        RET                         ; 218D  C9

;---------------------------------------------------------------------------
; DISKIO ISMÉTLÉSSEL ÉS HIBAPÁRBESZÉDDEL
; Be: H = művelet, C = oldal, D = sáv, E = szektor, IX = puffer.
;---------------------------------------------------------------------------
DISK_RETRY:
        LD L,4                      ; 218E  2E04
RETRY_LOOP:
        PUSH HL                     ; 2190  E5
        PUSH HL                     ; 2191  E5
        LD A,(IO_UNIT)              ; 2192  3A0222
        LD B,A                      ; 2195  47
        LD A,(IO_FLAGS)             ; 2196  3A0122
        LD H,A                      ; 2199  67
        LD L,1                      ; 219A  2E01
        POP AF                      ; 219C  F1
        CALL DISKIO                 ; 219D  CD1706
        POP HL                      ; 21A0  E1
        RET Z                       ; 21A1  C8          sikerült
        LD B,A                      ; 21A2  47
        PUSH BC                     ; 21A3  C5
        LD B,3                      ; 21A4  0603
        BIT 0,A                     ; 21A6  CB47        bit 0 hibánál 2, másnál 5 próbálkozás
        JR NZ,L21AC                 ; 21A8  2002
        LD B,1                      ; 21AA  0601
L21AC:
        LD A,L                      ; 21AC  7D
        CP 4                        ; 21AD  FE04
        PUSH AF                     ; 21AF  F5
        CALL NZ,DRV_RESET           ; 21B0  C4E621      alaphelyzetbe állítás
        POP AF                      ; 21B3  F1
        SUB B                       ; 21B4  90
        POP BC                      ; 21B5  C1
        LD L,A                      ; 21B6  6F
        JR NC,RETRY_LOOP            ; 21B7  30D7
        PUSH HL                     ; 21B9  E5
        PUSH BC                     ; 21BA  C5
        PUSH DE                     ; 21BB  D5
        LD HL,DISKERR_TAB           ; 21BC  21DD21      hibabit -> hibakód
L21BF:
        INC HL                      ; 21BF  23
        RRC B                       ; 21C0  CB08
        JR NC,L21BF                 ; 21C2  30FB
        LD B,(HL)                   ; 21C4  46
        XOR A                       ; 21C5  AF          az Ignore választható
        LD C,0FFh                   ; 21C6  0EFF
        CALL DISKERR                ; 21C8  CDA202
        POP DE                      ; 21CB  D1
        POP BC                      ; 21CC  C1
        POP HL                      ; 21CD  E1
        CP 2                        ; 21CE  FE02        2: teljes újrakezdés
        JR Z,DISK_RETRY             ; 21D0  28BC
        SUB 3                       ; 21D2  D603        3: kihagyás
        RET Z                       ; 21D4  C8
        CALL INVALIDATE             ; 21D5  CD3E20
        LD A,0ADh                   ; 21D8  3EAD        1: megszakítás
        LD HL,(ABORT_VEC)           ; 21DA  2AE707

;---------------------------------------------------------------------------
; hibabit (0-7) -> hibakód; az első bájtot (a JP (HL) kódja) átlépi
;---------------------------------------------------------------------------
DISKERR_TAB:
        JP (HL)                     ; 21DD  E9
        DB 0BCh,0BAh,0B9h,0B9h,0B8h,0FFh,0B7h,0BFh; 21DE

;---------------------------------------------------------------------------
; DISKIO 0: ALAPHELYZET
;---------------------------------------------------------------------------
DRV_RESET:
        PUSH BC                     ; 21E6  C5
        LD A,(IO_UNIT)              ; 21E7  3A0222
        LD B,A                      ; 21EA  47
        XOR A                       ; 21EB  AF
        CALL DISKIO                 ; 21EC  CD1706
        POP BC                      ; 21EF  C1
        RET                         ; 21F0  C9

; írás típusa (0 adat, 1 könyvtár, 2 új blokk)
WR_TYPE:
        DB 00h                      ; 21F1

; FFh: olvasás
IS_READ:
        DB 00h                      ; 21F2

; FFh: a szektort előbb be kell olvasni
DO_PREREAD:
        DB 00h                      ; 21F3

; kért rekord
REQ_REC:
        DS 4,0                      ; 21F4

; átviteli cím
XFER_ADR:
        DB 00h,00h                  ; 21F8

; új blokk következő várt rekordja
UNA_REC:
        DB 00h,00h                  ; 21FA

; az új blokkból hátralévő rekordok
UNA_CNT:
        DB 00h                      ; 21FC

; FFh: a pufferben kiíratlan adat van
DIRTY:
        DB 00h                      ; 21FD

; pufferelt szektor, sáv
BUF_SECTOR:
        DB 00h                      ; 21FE
BUF_TRACK:
        DB 00h,00h                  ; 21FF

; DISKIO H: bit 0-1 DRV_OPTS, bit 3 kettős léptetés, bit 5 szimpla sűrűség (FM)
IO_FLAGS:
        DB 00h                      ; 2201

; egység bitmaszkja
IO_UNIT:
        DB 00h                      ; 2202

; kért fizikai szektor, sáv
REQ_SECTOR:
        DB 00h                      ; 2203
REQ_TRACK:
        DB 00h                      ; 2204

; a rekord helye a szektorpufferben
BUF_PTR:
        DB 00h,00h                  ; 2205

; 6 bájtos szektorazonosító: sáv, oldal, szektor, méret, CRC
SECTOR_ID:
        DB 00h                      ; 2207
SECTOR_ID_SIDE:
        DS 5,0                      ; 2208

; 1024 bájtos szektorpuffer
SECBUF:
        DS 1024,0                   ; 220D

;---------------------------------------------------------------------------
; AKTÍV LEMEZPARAMÉTER-BLOKK (20 bájt + szektortábla)
; Innentől futáskor minden felülíródik. A fájlban itt a fordító szimbólumtáblájának maradványa áll;
; a VTDOS=5, FISH=8, DISKIO=10h, LOAD=3Eh, P_UUUX=F0h, CP_... nevek innen ismertek. SPT
;---------------------------------------------------------------------------
DPB:
        DB " ",02h                  ; 260D

; BSH
DPB_BSH:
        DB 00h                      ; 260F

; BLM (számított)
DPB_BLM:
        DB "F"                      ; 2610

; EXM (számított)
DPB_EXM:
        DB 07h                      ; 2611

; DSM: legnagyobb blokkszám
DPB_DSM:
        DB "D"                      ; 2612
DPB_DSMH:
        DB "E"                      ; 2613

; DRM: legnagyobb könyvtári bejegyzés
DPB_DRM:
        DB 00h,00h                  ; 2614

; AL0, AL1 (számított)
DPB_AL:
        DB 00h,00h,02h,"`"          ; 2616

; fenntartott sávok
DPB_OFF:
        DB " ",04h                  ; 261A

; sűrűség: bit 0 = 1 dupla (MFM), 0 szimpla (FM; a DISKIO kapcsolók 5. bitje 1)
DPB_FLG:
        DB 00h                      ; 261C

; bit 0 = 1: kétoldalas
DPB_SIDES:
        DB " "                      ; 261D

; alapértelmezett formátum jelzője
DPB_DEF:
        DB 0Bh                      ; 261E

; szektorméret: 128 << n bájt
DPB_PSH:
        DB "H"                      ; 261F

; első szektorszám
DPB_SEC0:
        DB "L"                      ; 2620

; szektorfordító tábla (SPT bájt, 1-től számozva)
DPB_XLT:
        DB 09h,"X",00h,00h,02h,"` ",06h,00h,"7",0CDh,"AFy_",00h; 2621
        DB 00h,02h,"h D",00h,"2 IX" ; 2631
        DS 4,0                      ; 263B
        DB 02h,"h d",00h,"?",0BEh,"IY/P",00h,00h,02h,"p "; 263F
        DB 00h,00h,0F9h,0C0h,"NZ"   ; 264F
        DS 4,0                      ; 2655
        DB 01h,"p ",01h,00h,0D4h,"zZVX",00h,00h,02h,"p ",02h; 2659
        DB 00h,">",02h,"NC"         ; 2669
        DS 4,0                      ; 266E
        DB 01h,"p ",06h,00h,"'~PUP",00h,00h,02h,"p ",04h; 2672
        DB 00h,1Dh,0CDh,"PO",8Eh,"Q",00h,00h,02h,"p ",05h,00h,">",07h; 2682
        DB "PE"                     ; 2692
        DS 4,0                      ; 2694
        DB 05h,0C0h," "             ; 2698
        DS 4,0                      ; 269B
        DB "FALSE",0A0h,"P",00h,00h,04h,0C0h," ",0FFh,0FFh,00h,00h; 269F
        DB "TRUELQ",00h,00h,03h,0C0h," "; 26AF
        DS 4,0                      ; 26BA
        DB "EOM",0CAh,"P",00h,00h,06h,0C0h," ",03h,00h,00h,00h,"CT"; 26BE
        DB "RL_C"                   ; 26CE
        DS 4,0                      ; 26D2
        DB 03h,0C0h," ",09h,00h,00h,00h,"TAB",1Fh,"Q",00h,00h,02h,0C0h; 26D6
        DB " ",0Ah,00h,00h,00h,"LF" ; 26E6
        DS 4,0                      ; 26ED
        DB 04h,0C0h," ",0Bh,00h,00h,00h,"HOME",0E5h,"P",00h,00h,03h; 26F1
        DB 0C0h," ",0Ch,00h,00h,00h,"CLSZQ",00h,00h,02h,0C0h," "; 2701
        DB 0Dh,00h,00h,00h,"CR",0CBh,"S",00h,00h,05h,0C0h," ",19h,00h,00h; 2711

; foglaltsági térkép hossza
ALV_LEN:
        DB 00h,"C"                  ; 2721

; a másolópuffer kezdete
COPYBUF:
        DB "LE"                     ; 2723

; formátumfájl beolvasási helye, később foglaltsági térkép, mögötte a másolópuffer
ALV:
        DB "OL",0FEh,"]",00h,00h,03h,0C0h," ",1Bh,00h,00h,00h,"ESC"; 2725
        DS 4,0                      ; 2735
        DB 02h,0C0h," ",1Eh,00h,00h,00h,"UP>Q",00h,00h,04h,0C0h," "; 2739
        DB 1Fh,00h,00h,00h,"DOWN"   ; 2749
        DS 4,0                      ; 2751
        DB 04h,0C0h," ",1Dh,00h,00h,00h,"LEFT",0CEh,"Q",00h,00h,05h; 2755
        DB 0C0h," ",1Ch,00h,00h,00h,"RIGHTYT",00h,00h,03h; 2765
        DB 0C0h," ",7Fh,00h,00h,00h,"DEL"; 2775
        DS 4,0                      ; 277E
        DB 03h,0C0h," ",1Ah,00h,00h,00h,"EOF"; 2782
        DS 4,0                      ; 278C
        DB 07h,0C0h," @",00h,00h,00h,"COLUMNS}Q"; 2790
        DB 00h,00h,06h,0C0h," ",0F0h,00h,00h,00h,"P_UUUX"; 27A0
        DS 4,0                      ; 27AF
        DB 06h,0C0h," ",0B0h,00h,00h,00h,"P_UUUU:`",00h; 27B3
        DB 00h,05h,0C0h," ",02h,00h,00h,00h,"PAGES"; 27C3
        DS 4,0                      ; 27D0
        DB 05h,0C0h," ",05h,00h,00h,00h,"VTDOS",05h,"U",00h,00h; 27D4
        DB 04h,0C0h," ",08h,00h,00h,00h,"FISH",0A9h,"S",00h,00h,06h; 27E4
        DB 0C0h," ",10h,00h,00h,00h,"DISKIO"; 27F4
        DS 4,0                      ; 2800
        DB 07h,0C0h," ",06h,00h,00h,00h,"RAM_TOP"; 2804
        DS 4,0                      ; 2812
        DB 04h,0C0h," >",00h,00h,00h,"LOAD]R",00h,00h,08h; 2816
        DB 0C0h," ",06h,00h,00h,00h,"CP_DIRIOpR"; 2826
        DB 00h,00h,07h,0C0h," ",08h,00h,00h,00h,"CP_INOE"; 2836
        DB "KR",00h,00h,07h,0C0h," ",0Ah,00h,00h,00h,"CP_RD"; 2846
        DB "CB:R",00h,00h,09h,0C0h," ",0Bh,00h,00h,00h,"CP_"; 2856
        DB "STATUS",0D0h,"R",00h,00h,06h,0C0h," ",0Eh,00h,00h; 2866
        DB 00h,"CP_SEL",83h,"R",00h,00h,07h,0C0h," ",0Fh,00h; 2876
        DB 00h,00h,"CP_OPEN",0E2h,"R",00h,00h,08h,0C0h," "; 2886
        DB 10h,00h,00h,00h,"CP_CLOSE"; 2896
        DS 4,0                      ; 28A2
        DB 08h,0C0h," ",11h,00h,00h,00h,"CP_FIRST",0A9h; 28A6
        DB "R",00h,00h,07h,0C0h," ",12h,00h,00h,00h,"CP_NEX"; 28B6
        DB "T"                      ; 28C6
        DS 4,0                      ; 28C7
        DB 09h,0C0h," ",13h,00h,00h,00h,"CP_DELETE"; 28CB
        DS 4,0                      ; 28DB
        DB 07h,0C0h," ",16h,00h,00h,00h,"CP_MAKE"; 28DF
        DS 4,0                      ; 28ED
        DB 0Ah,0C0h," ",19h,00h,00h,00h,"CP_GET_DE"; 28F1
        DB "F"                      ; 2901
        DS 4,0                      ; 2902
        DB 07h,0C0h," ",1Ah,00h,00h,00h,"CP_SDMA",1Bh,"S"; 2906
        DB 00h,00h,08h,0C0h," ",1Bh,00h,00h,00h,"CP_ALLO"; 2916
        DB "C"                      ; 2926
        DS 4,0                      ; 2927
        DB 08h,0C0h," &",00h,00h,00h,"CP_WRBLK"; 292B
        DS 4,0                      ; 293A
        DB 08h,0C0h," '",00h,00h,00h,"XT"; 293E
        DS 4,0                      ; 2947
        DB 09h,0C0h," ",13h,00h,00h,00h,"CP_DELETE"; 294B
        DS 4,0                      ; 295B
        DB 07h,0C0h," ",16h,00h,00h,00h,"CP_MAKE"; 295F
        DS 4,0                      ; 296D
        DB 0Ah,0C0h," ",19h,00h,00h,00h,"CP_GET_D"; 2971

        END
