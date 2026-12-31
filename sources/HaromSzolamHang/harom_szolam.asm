; Három valódi szólam és zajos dobok a TVC beépített hangján, kártya nélkül, osztott képpel.
; Leírás: ../../TVC_harom_szolam_kartya_nelkul.md
; 1, 2, 3, 4: a dallam, a basszus, a kíséret és a dob ki-be kapcsolása.
;
; A hangerő-szabályzó 4 bites D/A. A hangszámláló 25-ös osztóval 400 órajelenként kér megszakítást (7812,5 Hz),
; ez pontosan két képsor; egy kép 157 minta. A főprogram képenként előre megkeveri a következő kép 157 mintáját,
; a megszakítás csak kiírja őket. A grafikus mód is a mintában van, így a képet is a mintaóra osztja ketté.

N       equ 25                  ; az osztó: 3125000 / 16 / 25 = 7812,5 Hz
TEMPO   equ 6                   ; ennyi kép egy tizenhatod: kb. 125 negyed percenként
HULLAM  equ 4000h               ; 32 lap: fűrész, impulzus, négyszög, zaj, mindegyik 8 hangerővel
PUF     equ 6000h               ; négy szakasz, mind lap végén végződik: 0. kép felső, alsó, 1. kép felső, alsó része
OSSZEG  equ PUF                 ; 160 bájt munkaterület az első szakasz előtt
FELSO   equ 0A0h                ; 96 minta = 192 képsor
ALSO    equ 0C3h                ; 61 minta = 122 képsor (48 látható + a keret és a képváltás)
FURESZ  equ HULLAM/256
IMPULZ  equ HULLAM/256+8
NEGYSZ  equ HULLAM/256+16
ZAJLAP  equ HULLAM/256+24

        org 19EFh
        db 15,10,0,43h,9Ah,55h,53h,52h,96h,"6704",95h,0FFh   ; 10 C=USR(6704)
        db 0
        ds 1A30h-$, 0

start:  di
        ld sp,1A30h
        ld a,50h                ; U0, U1, VID, SYS
        ld (3),a                ; előbb a P_SAVE, utána a port
        out (2),a
        ld hl,paletta
        ld bc,460h
.pal:   ld a,(hl)
        out (c),a
        inc hl
        inc c
        djnz .pal
        xor a
        out (0),a
        call kep
        call tablak
        call csend
        call indit

fo:     ld hl,kepek             ; a következő kép kezdete; HALT nem jó: az minden mintánál felébred
        ld a,(hl)
.var:   cp (hl)
        jr z,.var
        call kever              ; először a keverés: ennek a kép végéig kész kell lennie
        call zene
        call gombok
        jr fo

; ---------------------------------------------------------------------------------------------------------
; A mintamegszakítás: 114 órajel a belépéssel együtt. IY = a következő minta, másra nem használható
it:     push af
        ld a,(iy+0)
        out (6),a               ; hangerő (b5-b2) és grafikus mód (b1, b0) egyszerre
        out (7),a               ; nyugtázás
        inc iyl
        jr z,.szakasz
        pop af
        ei
        ret
.szakasz:                       ; képenként kétszer: a következő szakasz
        ld a,(szak)
        inc a
        and 3
        ld (szak),a
        add a,PUF/256
        ld iyh,a
        rra                     ; b0 = 1: alsó rész
        ld a,ALSO
        jr c,.also
        ld a,(kepek)
        inc a
        ld (kepek),a
        ld a,FELSO
.also:  ld iyl,a
        pop af
        ei
        ret

; A mintaóra indítása a képhez igazítva: a kurzor-megszakítás a 239. képsor végén jön
indit:  ld a,(0B12h)
        and 0C0h                ; b4 = 0: D/A mód, b5 = 0: még nincs hang-megszakítás
        or high(4096-N)
        out (5),a
        or 20h
        ld (0B12h),a
        ld a,low(4096-N)
        out (4),a
        ld a,0C3h
        ld (38h),a
        ld hl,elso
        ld (39h),hl
        im 1
        out (7),a
        ei
        halt                    ; HALT-ból a belépés ideje állandó
        ret
elso:   ld b,23                 ; idáig úgy számolva, hogy a kiírások a képsorok végi sötét részre essenek,
        djnz $                  ; és a módváltás a 0. meg a 192. képsor elé kerüljön
        nop
        nop
        in a,(5Bh)              ; a hangszámláló elölről indul
        ld a,(0B12h)
        out (5),a               ; hang-megszakítás engedélyezve
        ld a,10                 ; kurzor-megszakítás ki: b6, b5 = 0, 1
        out (70h),a
        ld a,20h
        out (71h),a
        ld hl,it
        ld (39h),hl
        ld iy,PUF+3*256+100h-36 ; a kép aljától a tetejéig még 36 minta van
        ld a,3
        ld (szak),a
        out (7),a
        ei
        ret

; ---------------------------------------------------------------------------------------------------------
; A következő kép 157 mintája. Szólamonként 16 bites fázis, a felső bájtja címzi a 256 bájtos hullámtáblát.
; A táblákban szólamonként 0..21 áll, a három összege 0..63: ennek a felső négy bitje épp a hangerő helyén van
kever:  ld hl,(bas_lep)         ; basszus: fél mintavétellel is elég, mert mély
        add hl,hl
        ex de,hl
        ld hl,(bas_faz)
        ld a,(bas_lap)
        ld b,a
        exx
        ld hl,OSSZEG
        exx
        ld ixl,10
.b:     DUP 8
        add hl,de
        ld c,h
        ld a,(bc)
        exx
        ld (hl),a
        inc l
        ld (hl),a
        inc l
        exx
        EDUP
        dec ixl
        jp nz,.b
        ld de,(bas_lep)
        call vissza3
        ld (bas_faz),hl

        ld hl,(kis_faz)         ; kíséret vagy dob
        ld de,(kis_lep)
        ld a,(kis_lap)
        ld b,a
        exx
        ld hl,OSSZEG
        exx
        ld ixl,20
.k:     DUP 8
        add hl,de
        ld c,h
        ld a,(bc)
        exx
        add a,(hl)
        ld (hl),a
        inc l
        exx
        EDUP
        dec ixl
        jp nz,.k
        call vissza3
        ld (kis_faz),hl

        ld hl,(dal_faz)         ; a dallam, és rögtön a kész minta a puffer most nem szóló felébe
        ld de,(dal_lep)
        ld a,(dal_lap)
        ld b,a
        ld a,(szak)
        and 2
        xor 2
        add a,PUF/256
        exx
        ld d,a
        ld e,FELSO
        ld hl,OSSZEG
        ld c,3Ch
        ld a,(modbit)
        or 2                    ; felül 16 szín
        ld b,a
        exx
        ld ixl,19               ; 95 + 1 minta: a szakasz utolsó mintája már a másik módot kapcsolja be
        call ot
        call modvalt
        call egy
        exx
        inc d
        ld e,ALSO
        exx
        ld ixl,12               ; 60 + 1 minta
        call ot
        call modvalt
        call egy
        ld (dal_faz),hl
        ret
        MACRO MINTA_KI
        add hl,de
        ld c,h
        ld a,(bc)
        exx
        add a,(hl)
        and c
        or b
        ld (de),a
        inc l
        inc e
        exx
        ENDM
ot:     DUP 5
        MINTA_KI
        EDUP
        dec ixl
        jp nz,ot
        ret
egy:    MINTA_KI
        ret
modvalt:exx                     ; 16 szín (2) <-> 4 szín (1)
        ld a,b
        xor 3
        ld b,a
        exx
        ret
vissza3:or a                    ; 160 mintányit léptettünk, de csak 157 szól
        sbc hl,de
        or a
        sbc hl,de
        or a
        sbc hl,de
        ret

; ---------------------------------------------------------------------------------------------------------
; A zene, képenként egyszer: a hangok kora, új tizenhatod, aztán a három szólam lépése és hullámlapja
zene:   ld hl,dal_kor
        call .egy
        ld hl,bas_kor
        call .egy
        ld hl,kis_kor
        call .egy
        ld hl,szamlalo
        dec (hl)
        call z,lepes
        ld hl,(dal_hang)        ; L = hang, H = kor
        ld de,dal_ero
        call szolam
        add a,FURESZ
        ld (dal_lap),a
        ld (dal_lep),de
        ld hl,(bas_hang)
        ld de,bas_ero
        call szolam
        add a,NEGYSZ
        ld (bas_lap),a
        ld (bas_lep),de
        ld hl,(dob_mut)         ; a dob néhány képre elveszi a kíséret szólamát
        ld a,h
        or l
        jr z,.nincs
        ld a,(hl)               ; hangerő; 0FFh: vége
        inc a
        jr nz,.dob
        ld l,a
        ld h,a
        ld (dob_mut),hl
.nincs: ld hl,(kis_hang)
        ld de,kis_ero
        call szolam
        add a,IMPULZ
        jr .ki
.dob:   dec a
        ld c,a
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (dob_mut),hl
        ld a,NEGYSZ
        bit 7,d
        jr z,.hang
        res 7,d
        push de
        call veletlen           ; a zaj képenként máshol kezdődik, különben zümmög
        ld (kis_faz),hl
        pop de
        ld a,ZAJLAP
.hang:  add a,c
.ki:    ld (kis_lap),a
        ld (kis_lep),de
        ret
.egy:   inc (hl)
        ret nz
        dec (hl)
        ret

; L = hang (0: csend), H = kora, DE = hangerőtábla (0..7 képenként, az utolsó kitart: b7) -> DE = lépés, A = hangerő
szolam: ld a,l
        or a
        ld b,0
        jr z,.n
        ex de,hl
.e:     ld a,(hl)
        inc hl
        bit 7,a
        jr nz,.v
        dec d
        bit 7,d                 ; a kor legfeljebb 127 képig számít
        jr z,.e
.v:     and 7
        ld b,a
        ex de,hl
.n:     ld h,0
        add hl,hl
        ld de,hangok
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,b
        ret

; Egy tizenhatod: soronként dallam, basszus, kíséret, dob. 0 = szól tovább, SZ = elhallgat
lepes:  ld (hl),TEMPO
        ld hl,(kotta_mut)
        ld a,(hl)
        cp 0FEh
        jr nz,.jo
        ld hl,kotta
.jo:    ld a,(kapcsolo)
        ld c,a
        ld de,dal_hang
        call .hang
        ld de,bas_hang
        call .hang
        ld de,kis_hang
        call .hang
        ld a,(hl)
        inc hl
        ld (kotta_mut),hl
        or a
        ret z
        bit 0,c
        ret z
        ld l,a
        ld h,0
        add hl,hl
        ld de,dobok-2
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (dob_mut),hl
        ret
.hang:  ld a,(hl)
        inc hl
        srl c                   ; átvitel: a szólam be van kapcsolva
        jr c,.be
        ld a,SZ
.be:    or a
        ret z
        cp SZ
        jr nz,.uj
        xor a
.uj:    ld (de),a
        inc de
        xor a                   ; kor
        ld (de),a
        ret

veletlen:                       ; 16 bites léptetőregiszter -> HL
        ld hl,(vel)
        srl h
        rr l
        jr nc,.v
        ld a,h
        xor 0B4h
        ld h,a
.v:     ld (vel),hl
        ret

; ---------------------------------------------------------------------------------------------------------
; Hullámtáblák: a k. hangerő 3k+1 szintet használ a 0..21 közepén
tablak: ld bc,HULLAM
        ld a,3                  ; 3 fűrész, 2 impulzus (25%), 1 négyszög, 0 zaj
.w:     ld (tw),a
        xor a
.k:     ld (tk),a
        ld e,a
        add a,a
        add a,e
        ld e,a                  ; DE = 3k
        ld d,0
        ld a,21
        sub e
        ld h,a                  ; HL = a legkisebb szint * 256
        ld l,d
        srl h
        rr l
        ld a,(tw)
        cp 3
        jr nz,.ket
.fu:    ld a,h                  ; fűrész: egyenletesen nő
        ld (bc),a
        add hl,de
        inc c
        jr nz,.fu
        jr .kov
.ket:   ld d,h                  ; D = alacsony, E = magas szint
        ld a,h
        add a,e
        ld e,a
.x:     ld a,(tw)
        or a
        jr z,.zaj
        dec a
        ld a,40h
        jr nz,.h
        add a,a
.h:     ld l,a
        ld a,c
        cp l
        jr .ir
.zaj:   call veletlen
        ld a,l
        rra
.ir:    ld a,e
        jr c,.i
        ld a,d
.i:     ld (bc),a
        inc c
        jr nz,.x
.kov:   inc b
        ld a,(tk)
        inc a
        cp 8
        jr nz,.k
        ld a,(tw)
        dec a
        jp p,.w
        ret

; Csendes minták a pufferbe, már a jó módbitekkel
csend:  ld a,(0B13h)
        and 0C0h                ; a nyomtató STROBE bitje marad
        ld (modbit),a
        ld d,PUF/256
.s:     bit 0,d
        ld e,FELSO
        ld c,22h                ; közepes szint + 16 szín
        jr z,.f
        ld e,ALSO
        ld c,21h                ; + 4 szín
.f:     ld a,(modbit)
        or c
.t:     ld (de),a
        inc e
        jr nz,.t
        dec e
        xor 3
        ld (de),a               ; az utolsó minta már vált
        inc d
        ld a,d
        cp PUF/256+4
        jr nz,.s
        ret

; ---------------------------------------------------------------------------------------------------------
; A kép: felül 16 színű sávok, alul 4 színű módban a négy kapcsoló
kep:    ld hl,8000h
        ld c,192
.sor:   ld b,64
.x:     ld a,b
        dec a
        rrca
        rrca
        and 0Fh                 ; 4 bájtonként más szín, a 0-15. színkód mindkét képpontra
        push hl
        ld e,a
        ld d,0
        ld hl,szinek
        add hl,de
        ld a,(hl)
        pop hl
        ld (hl),a
        inc hl
        djnz .x
        dec c
        jr nz,.sor
        ld d,h
        ld e,l
        inc de
        ld (hl),0
        ld bc,48*64-1
        ldir
mutat:  ld a,(kapcsolo)         ; csak a kapcsoláskor rajzol
        ld d,a
        ld hl,8000h+210*64+2
        ld b,4
.m:     rr d
        ld a,0FFh
        jr c,.be
        ld a,0Fh
.be:    push hl
        push bc
        push de
        ld de,64-12
        ld c,12
.s:     ld b,12
.b:     ld (hl),a
        inc hl
        djnz .b
        add hl,de
        dec c
        jr nz,.s
        pop de
        pop bc
        pop hl
        push de
        ld de,16
        add hl,de
        pop de
        djnz .m
        ret

; 1, 2, 3, 4 billentyű: 0. mátrixsor, b6, b2, b1, b7
gombok: ld a,(0B11h)
        and 0F0h
        out (3),a
        in a,(58h)
        cpl
        ld b,a
        ld a,(elozo)
        cpl
        and b                   ; most lenyomottak
        ld c,a
        ld a,b
        ld (elozo),a
        ld a,(kapcsolo)
        ld b,a
        bit 6,c
        jr z,.n1
        xor 1
.n1:    bit 2,c
        jr z,.n2
        xor 2
.n2:    bit 1,c
        jr z,.n3
        xor 4
.n3:    bit 7,c
        jr z,.n4
        xor 8
.n4:    cp b
        ret z
        ld (kapcsolo),a
        jp mutat

paletta: db 00h,55h,01h,54h     ; fekete, -, sötétkék, sárga
szinek: db 00h,03h,0Ch,0Fh,30h,33h,3Ch,3Fh,0C0h,0C3h,0CCh,0CFh,0F0h,0F3h,0FCh,0FFh
kepek:  db 0
szak:   db 0
modbit: db 0
tw:     db 0
tk:     db 0
kapcsolo: db 15
elozo:  db 0
vel:    dw 1234h
szamlalo: db 1
kotta_mut: dw kotta
dob_mut: dw 0
dal_hang: db 0                  ; a hang és a kora egymás után
dal_kor: db 0
bas_hang: db 0
bas_kor: db 0
kis_hang: db 0
kis_kor: db 0
dal_faz: dw 0                   ; fázis, lépés (= frekvencia * 65536 / 7812,5), a hullámtábla lapja
dal_lep: dw 0
dal_lap: db FURESZ
bas_faz: dw 0
bas_lep: dw 0
bas_lap: db NEGYSZ
kis_faz: dw 0
kis_lep: dw 0
kis_lap: db IMPULZ

; Hangerő képenként; a b7-es az utolsó, az kitart
dal_ero: db 5,6,6,6,6,5,5,5,5,5,5,5,84h
bas_ero: db 7,7,7,6,6,6,5,5,5,5,4,4,4,4,83h
kis_ero: db 5,4,4,3,2,1,80h

; Dobok: képenként hangerő, lépés. ZAJ: a zajtáblán szól, a lépés a színe (100h felett fehér zaj)
ZAJ     equ 8000h
LAB     equ 1
PERGO   equ 2
CIN     equ 3
TAM     equ 4
        MACRO UTES ero,lep
        db ero
        dw lep
        ENDM
dobok:  dw lab,pergo,cin,tam
lab:    UTES 7,ZAJ+0C0h
        UTES 7,1258
        UTES 7,839
        UTES 7,545
        UTES 6,419
        UTES 4,377
        db 0FFh
pergo:  UTES 7,1678
        UTES 7,ZAJ+0E0h
        UTES 6,ZAJ+0D0h
        UTES 5,ZAJ+0D0h
        UTES 4,ZAJ+0D0h
        UTES 3,ZAJ+0D0h
        UTES 2,ZAJ+0D0h
        db 0FFh
cin:    UTES 3,ZAJ+180h
        UTES 1,ZAJ+180h
        db 0FFh
tam:    UTES 7,1510
        UTES 7,1174
        UTES 6,923
        UTES 5,797
        UTES 3,755
        db 0FFh

; Hangsorszámok G1-től C6-ig (B = b, H = h)
G1      equ 1
GISZ1   equ 2
A1      equ 3
B1      equ 4
H1      equ 5
C2      equ 6
CISZ2   equ 7
D2      equ 8
DISZ2   equ 9
E2      equ 10
F2      equ 11
FISZ2   equ 12
G2      equ 13
GISZ2   equ 14
A2      equ 15
B2      equ 16
H2      equ 17
C3      equ 18
CISZ3   equ 19
D3      equ 20
DISZ3   equ 21
E3      equ 22
F3      equ 23
FISZ3   equ 24
G3      equ 25
GISZ3   equ 26
A3      equ 27
B3      equ 28
H3      equ 29
C4      equ 30
CISZ4   equ 31
D4      equ 32
DISZ4   equ 33
E4      equ 34
F4      equ 35
FISZ4   equ 36
G4      equ 37
GISZ4   equ 38
A4      equ 39
B4      equ 40
H4      equ 41
C5      equ 42
CISZ5   equ 43
D5      equ 44
DISZ5   equ 45
E5      equ 46
F5      equ 47
FISZ5   equ 48
G5      equ 49
GISZ5   equ 50
A5      equ 51
B5      equ 52
H5      equ 53
C6      equ 54
hangok: dw 0                    ; 0: csend
        dw 411,435,461,489,518,549,581,616,652,691,732,776
        dw 822,871,923,978,1036,1097,1163,1232,1305,1383,1465,1552
        dw 1644,1742,1845,1955,2071,2195,2325,2463,2610,2765,2930,3104
        dw 3288,3484,3691,3910,4143,4389,4650,4927,5220,5530,5859,6207
        dw 6577,6968,7382,7821,8286,8779

; A kotta: soronként egy tizenhatod: dallam, basszus, kíséret, dob
SZ      equ 0FFh                ; elhallgat
kotta:
; 1. ütem
        db A3,A1,0,LAB
        db 0,0,0,0
        db 0,0,C4,CIN
        db C4,A1,0,0
        db 0,0,0,PERGO
        db 0,0,0,0
        db E4,A2,E4,CIN
        db 0,0,0,0
        db A4,A1,0,LAB
        db 0,0,0,0
        db G4,0,C4,LAB
        db 0,A1,0,0
        db E4,0,0,PERGO
        db 0,0,0,0
        db C4,A2,E4,CIN
        db 0,0,0,0
; 2. ütem
        db D4,D2,0,LAB
        db 0,0,0,0
        db 0,0,D4,CIN
        db E4,D2,0,0
        db 0,0,0,PERGO
        db 0,0,0,0
        db F4,D3,F4,CIN
        db 0,0,0,0
        db E4,D2,0,LAB
        db 0,0,0,0
        db D4,0,D4,LAB
        db 0,D2,0,0
        db C4,0,0,PERGO
        db 0,0,0,0
        db D4,D3,F4,CIN
        db 0,0,0,0
; 3. ütem
        db E4,C2,0,LAB
        db 0,0,0,0
        db 0,0,E4,CIN
        db G4,C2,0,0
        db 0,0,0,PERGO
        db 0,0,0,0
        db C5,C3,G4,CIN
        db 0,0,0,0
        db H4,C2,0,LAB
        db 0,0,0,0
        db G4,0,E4,LAB
        db 0,C2,0,0
        db E4,0,0,PERGO
        db 0,0,0,0
        db G4,C3,G4,CIN
        db 0,0,0,0
; 4. ütem
        db A4,A1,0,LAB
        db 0,0,0,0
        db 0,0,C4,CIN
        db 0,A1,0,0
        db 0,0,0,PERGO
        db 0,0,0,0
        db 0,A2,E4,CIN
        db 0,0,0,0
        db SZ,A1,0,LAB
        db 0,0,0,0
        db E4,0,C4,LAB
        db 0,A1,0,0
        db G4,0,0,PERGO
        db 0,0,0,0
        db E4,A2,E4,CIN
        db 0,0,0,0
; 5. ütem
        db F4,F2,0,LAB
        db 0,0,0,0
        db 0,0,C4,CIN
        db A4,F2,0,0
        db 0,0,0,PERGO
        db 0,0,0,0
        db C5,F3,F4,CIN
        db 0,0,0,0
        db A4,F2,0,LAB
        db 0,0,0,0
        db F4,0,C4,LAB
        db 0,F2,0,0
        db C4,0,0,PERGO
        db 0,0,0,0
        db F4,F3,F4,CIN
        db 0,0,0,0
; 6. ütem
        db E4,C2,0,LAB
        db 0,0,0,0
        db 0,0,E4,CIN
        db G4,C2,0,0
        db 0,0,0,PERGO
        db 0,0,0,0
        db C5,C3,G4,CIN
        db 0,0,0,0
        db G4,C2,0,LAB
        db 0,0,0,0
        db E4,0,E4,LAB
        db 0,C2,0,0
        db D4,0,0,PERGO
        db 0,0,0,0
        db C4,C3,G4,CIN
        db 0,0,0,0
; 7. ütem
        db D4,D2,0,LAB
        db 0,0,0,0
        db 0,0,F4,CIN
        db F4,D2,0,0
        db 0,0,0,PERGO
        db 0,0,0,0
        db A4,E2,E4,CIN
        db 0,0,0,0
        db GISZ4,E2,0,LAB
        db 0,0,0,0
        db H4,0,F4,LAB
        db 0,E2,0,0
        db E4,0,0,PERGO
        db 0,0,0,0
        db GISZ4,E2,E4,CIN
        db 0,0,0,0
; 8. ütem
        db A4,A1,0,LAB
        db 0,0,0,0
        db 0,0,C4,CIN
        db 0,A1,0,0
        db 0,0,0,PERGO
        db 0,0,0,0
        db E4,A2,E4,CIN
        db 0,0,0,0
        db A3,A1,0,LAB
        db 0,0,0,0
        db 0,0,C4,LAB
        db 0,A1,0,0
        db SZ,0,0,PERGO
        db 0,0,0,TAM
        db 0,A2,E4,TAM
        db 0,0,0,TAM
        db 0FEh
        assert $ <= HULLAM
