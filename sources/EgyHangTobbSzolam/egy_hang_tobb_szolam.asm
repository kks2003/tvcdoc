; Dob, basszus és dallam EGYETLEN hangon, a TVC beépített hanggenerátorán. Leírás: ../../TVC_egy_hangon_tobb_szolam.md
; Képkockánként az a szólam szól, amelyik éppen a legfontosabb: dob > új basszushang > dallam > basszus.
; 1, 2, 3: a dallam, a basszus és a dob ki-be kapcsolása. A képen a három mező mutatja, éppen melyik szól.

TEMPO     equ 6                 ; ennyi képkocka egy tizenhatod: 50 * 60 / (6 * 4) = 125 negyed percenként
DOB_HOSSZ equ 4                 ; ennyi képkockára szakítja meg a dob a dallamot
BAS_HOSSZ equ 2                 ; és ennyire egy új basszushang

        org 19EFh
        db 15,10,0,43h,9Ah,55h,53h,52h,96h,"6704",95h,0FFh   ; 10 C=USR(6704)
        db 0
        ds 1A30h-$, 0

start:  di
        ld sp,1A30h
        ld a,50h                ; U0, U1, VID, SYS
        ld (3),a                ; előbb a P_SAVE, utána a port
        out (2),a
        ld a,(0B12h)            ; a hang-megszakítás tiltva: így a HALT képszinkron
        and 0C0h
        ld (0B12h),a
        out (5),a
        ld a,(0B13h)            ; 4 színű mód
        and 0C0h
        or 1
        ld (0B13h),a
        out (6),a
        ld hl,paletta
        ld bc,460h              ; B = 4 szín, C = a 60h port
.pal:   ld a,(hl)
        out (c),a
        inc hl
        inc c
        djnz .pal
        xor a
        out (0),a
        ld hl,8000h             ; képtörlés
        ld de,8001h
        ld bc,3BFFh
        ld (hl),a
        ldir
        im 1
        ei

fo:     halt                    ; képenként egyszer
        call zene
        call mutat
        call gombok
        jr fo

; ---------------------------------------------------------------------------------------------------------
; A lejátszó: képkockánként egyszer kell hívni. Elrontja: AF, BC, DE, HL
zene:   ld hl,szamlalo
        dec (hl)
        call z,lepes            ; új tizenhatod
        ld hl,(dob_mut)         ; 1. a dob: az első DOB_HOSSZ képkockán mindenkit megelőz
        ld a,h
        or l
        jr z,.nincs_dob
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld c,(hl)               ; C = hangerő
        inc hl
        ld a,c
        inc a                   ; 0FFh: vége
        jr nz,.dob
        ld hl,0
        ld (dob_mut),hl
        jr .nincs_dob
.dob:   ld (dob_mut),hl
        call oregit             ; közben a másik két szólam is „öregszik”
        ld a,3
        bit 7,d                 ; zaj: képkockánként véletlen magasság
        jr z,.szol
        call veletlen
        and 0FFh
        add a,e
        ld e,a
        jr nc,.zaj
        inc d
.zaj:   ld a,3
        jr .szol
.nincs_dob:
        call oregit
        ld a,(bas_hang)
        or a
        jr z,.dallam
        ld a,(bas_elony)        ; 2. frissen pengetett basszus
        or a
        jr z,.dallam
        dec a                   ; a dob alatt nem fogy: utána még megszólal
        ld (bas_elony),a
        jr .basszus
.dallam:
        ld a,(dal_hang)         ; 3. dallam
        or a
        jr z,.basszus
        call magassag
        ld a,(dal_kor)
        cp 12                   ; a hosszú hang 12 képkocka után vibrál
        jr c,.nem_vib
        bit 2,a
        jr z,.nem_vib
        inc de
.nem_vib:
        ld a,(dal_kor)
        call hangero
        ld a,1
        jr .szol
.basszus:
        ld a,(bas_hang)         ; 4. a dallam szünetében a basszus
        or a
        jr z,.csend
        call magassag
        ld a,(bas_kor)
        call hangero
        ld a,2
        jr .szol
.csend: xor a
        ld c,a
.szol:  ld (ki_szol),a

; Kiírás: DE = PITCH, C = hangerő. A b7,b6 (magnómotor), illetve az üzemmód és a STROBE bitje marad.
kiir:   ld a,c
        add a,a
        add a,a
        ld b,a
        ld a,(0B13h)
        and 0C3h
        or b
        ld (0B13h),a
        out (6),a
        ld a,e
        out (4),a
        ld a,(0B12h)
        and 0C0h
        inc c
        dec c
        jr z,.nema              ; csendnél a hangjel is ki
        or 10h
        ld b,a
        ld a,d
        and 0Fh
        or b
.nema:  ld (0B12h),a
        out (5),a
        ret

; A = hang sorszáma -> DE = PITCH
magassag:
        ld l,a
        ld h,0
        add hl,hl
        ld de,hangok-2
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ret

; A = a hang kora képkockában -> C = hangerő: 4 képkockánként egyet halkul, 9-nél megáll
hangero:
        rrca
        rrca
        and 3Fh
        ld c,a
        ld a,14
        sub c
        jr c,.also
        cp 9
        jr nc,.jo
.also:  ld a,9
.jo:    ld c,a
        ret

oregit: ld hl,dal_kor
        call .egy
        ld hl,bas_kor
.egy:   inc (hl)
        ret nz
        dec (hl)
        ret

veletlen:                       ; 16 bites léptetőregiszter, A = véletlen bájt; HL elromlik
        ld hl,(vel)
        add hl,hl
        jr nc,.v
        ld a,l
        xor 2Dh
        ld l,a
.v:     ld (vel),hl
        ld a,h
        xor l
        ret

; Egy tizenhatod: soronként dallam, basszus, dob. 0 = szól tovább, 0FFh = elhallgat
lepes:  ld (hl),TEMPO
        ld hl,(kotta_mut)
        ld a,(hl)
        cp 0FEh                 ; a dal vége: elölről
        jr nz,.jo
        ld hl,kotta
.jo:    ld a,(kapcsolo)
        ld c,a
        ld a,(hl)
        inc hl
        ld de,dal_hang
        bit 0,c
        call hang_be
        ld a,(hl)
        inc hl
        ld de,bas_hang
        bit 1,c
        call hang_be
        jr nc,.b
        ld a,BAS_HOSSZ
        ld (bas_elony),a
.b:     ld a,(hl)
        inc hl
        ld (kotta_mut),hl
        or a
        ret z
        bit 2,c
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

; A = kottaérték, DE = xxx_hang (utána az xxx_kor), Z = a szólam ki van kapcsolva; átvitel: új hang indult
hang_be:
        jr nz,.be
        ld a,0FFh
.be:    or a
        ret z
        inc a
        jr z,.ki
        dec a
        ld (de),a
        inc de
        ld a,0FFh               ; az oregit 0-ra lépteti
        ld (de),a
        ld a,0FFh
        add a,a                 ; átvitel = 1
        ret
.ki:    ld (de),a
        or a
        ret

; ---------------------------------------------------------------------------------------------------------
; A képernyő: három mező, az éppen szóló szólamé világít; a kikapcsolt szólamé üres
mutat:  ld a,(ki_szol)
        ld e,a
        ld a,(kapcsolo)
        ld d,a
        ld b,3
        ld c,1
        ld hl,8000h+90*64+5
.m:     rr d
        ld a,0
        jr nc,.szin             ; ki van kapcsolva: fekete
        ld a,0Fh                ; sötét
        ex af,af'
        ld a,c
        cp e
        jr z,.fenyes
        ex af,af'
        jr .szin
.fenyes:
        ld a,0FFh
.szin:  push hl
        push bc
        push de
        ld c,60
        ld de,50
.sor:   ld b,14
.x:     ld (hl),a
        inc hl
        djnz .x
        add hl,de
        dec c
        jr nz,.sor
        pop de
        pop bc
        pop hl
        push bc
        ld bc,20
        add hl,bc
        pop bc
        inc c
        djnz .m
        ret

; 1, 2, 3 billentyű (0. mátrixsor, b6, b2, b1): lenyomáskor átkapcsol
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
        bit 6,c
        jr z,.n1
        xor 1
.n1:    bit 2,c
        jr z,.n2
        xor 2
.n2:    bit 1,c
        jr z,.n3
        xor 4
.n3:    ld (kapcsolo),a
        ret

paletta:  db 00h,00h,01h,54h    ; fekete, -, sötétkék, sárga
szamlalo: db 1
kotta_mut: dw kotta
dal_hang: db 0
dal_kor:  db 0
bas_hang: db 0
bas_kor:  db 0
bas_elony: db 0
dob_mut:  dw 0
ki_szol:  db 0                  ; 0 csend, 1 dallam, 2 basszus, 3 dob
kapcsolo: db 7
elozo:    db 0
vel:      dw 1234h

; Dobok: képkockánként PITCH, hangerő. ZAJ: a magassághoz véletlen szám (0..255) adódik.
; Zajgenerátor nincs, egy-egy képkocka magas hang nem zaj, hanem SÍPOLÁS: ezért nincs cin, és a pergő is mélyen marad.
ZAJ     equ 8000h
LAB     equ 1
PERGO   equ 2
dobok:  dw lab,pergo
        MACRO UTES pitch,ero
        dw pitch
        db ero
        ENDM
lab:    UTES 3000,15            ; 178 Hz-ről
        UTES 2100,15            ; 98
        UTES 800,15             ; 59
        UTES 400,14             ; 53 Hz-re esik
        db 0,0,0FFh
pergo:  UTES 3500,15            ; 328 Hz, utána véletlenül 270 és 420 Hz között ugrál
        UTES ZAJ+3373,14
        UTES ZAJ+3373,12
        UTES ZAJ+3373,10
        db 0,0,0FFh

; Hangsorszámok A1-től A5-ig (B = b, H = h)
A1      equ 1
B1      equ 2
H1      equ 3
C2      equ 4
CISZ2   equ 5
D2      equ 6
DISZ2   equ 7
E2      equ 8
F2      equ 9
FISZ2   equ 10
G2      equ 11
GISZ2   equ 12
A2      equ 13
B2      equ 14
H2      equ 15
C3      equ 16
CISZ3   equ 17
D3      equ 18
DISZ3   equ 19
E3      equ 20
F3      equ 21
FISZ3   equ 22
G3      equ 23
GISZ3   equ 24
A3      equ 25
B3      equ 26
H3      equ 27
C4      equ 28
CISZ4   equ 29
D4      equ 30
DISZ4   equ 31
E4      equ 32
F4      equ 33
FISZ4   equ 34
G4      equ 35
GISZ4   equ 36
A4      equ 37
B4      equ 38
H4      equ 39
C5      equ 40
CISZ5   equ 41
D5      equ 42
DISZ5   equ 43
E5      equ 44
F5      equ 45
FISZ5   equ 46
G5      equ 47
GISZ5   equ 48
A5      equ 49
hangok:                         ; PITCH = 4096 - 195312,5 / f
        dw 545,744,932,1110,1277,1436,1585,1726,1859,1984,2103,2215
        dw 2320,2420,2514,2603,2687,2766,2840,2911,2977,3040,3099,3155
        dw 3208,3258,3305,3349,3391,3431,3468,3503,3537,3568,3598,3626
        dw 3652,3677,3701,3723,3744,3763,3782,3800,3816,3832,3847,3861
        dw 3874

; A kotta: soronként egy tizenhatod: dallam, basszus, dob.
; A basszus a dobok KÖZÉ esik (6. és 14. sor), és ritkán: a sűrű váltogatás csilingel.
SZ      equ 0FFh                ; elhallgat
kotta:
; 1. ütem
        db A2,A1,LAB
        db 0,0,0
        db 0,0,0
        db C3,0,0
        db 0,0,PERGO
        db 0,0,0
        db E3,A1,0
        db 0,0,0
        db A3,0,LAB
        db 0,0,0
        db G3,0,0
        db 0,0,0
        db E3,0,PERGO
        db 0,0,0
        db C3,A1,0
        db 0,0,0
; 2. ütem
        db D3,D2,LAB
        db 0,0,0
        db 0,0,0
        db E3,0,0
        db 0,0,PERGO
        db 0,0,0
        db F3,D2,0
        db 0,0,0
        db E3,0,LAB
        db 0,0,0
        db D3,0,0
        db 0,0,0
        db C3,0,PERGO
        db 0,0,0
        db D3,D2,0
        db 0,0,0
; 3. ütem
        db E3,C2,LAB
        db 0,0,0
        db 0,0,0
        db G3,0,0
        db 0,0,PERGO
        db 0,0,0
        db C4,C2,0
        db 0,0,0
        db H3,0,LAB
        db 0,0,0
        db G3,0,0
        db 0,0,0
        db E3,0,PERGO
        db 0,0,0
        db G3,C2,0
        db 0,0,0
; 4. ütem
        db A3,A1,LAB
        db 0,0,0
        db 0,0,0
        db 0,0,0
        db 0,0,PERGO
        db 0,0,0
        db 0,A1,0
        db 0,0,0
        db SZ,0,LAB
        db 0,0,0
        db E3,0,0
        db 0,0,0
        db G3,0,PERGO
        db 0,0,0
        db E3,A1,0
        db 0,0,0
; 5. ütem
        db F3,F2,LAB
        db 0,0,0
        db 0,0,0
        db A3,0,0
        db 0,0,PERGO
        db 0,0,0
        db C4,F2,0
        db 0,0,0
        db A3,0,LAB
        db 0,0,0
        db F3,0,0
        db 0,0,0
        db C3,0,PERGO
        db 0,0,0
        db F3,F2,0
        db 0,0,0
; 6. ütem
        db E3,C2,LAB
        db 0,0,0
        db 0,0,0
        db G3,0,0
        db 0,0,PERGO
        db 0,0,0
        db C4,C2,0
        db 0,0,0
        db G3,0,LAB
        db 0,0,0
        db E3,0,0
        db 0,0,0
        db D3,0,PERGO
        db 0,0,0
        db C3,C2,0
        db 0,0,0
; 7. ütem
        db D3,D2,LAB
        db 0,0,0
        db 0,0,0
        db F3,0,0
        db 0,0,PERGO
        db 0,0,0
        db A3,D2,0
        db 0,0,0
        db GISZ3,0,LAB
        db 0,0,0
        db H3,0,0
        db 0,0,0
        db E3,0,PERGO
        db 0,0,0
        db GISZ3,E2,0
        db 0,0,0
; 8. ütem
        db A3,A1,LAB
        db 0,0,0
        db 0,0,0
        db 0,0,0
        db 0,0,PERGO
        db 0,0,0
        db E3,A1,0
        db 0,0,0
        db A2,0,LAB
        db 0,0,0
        db 0,0,LAB
        db 0,0,0
        db SZ,0,PERGO
        db 0,0,0
        db 0,0,PERGO
        db 0,0,0
        db 0FEh
