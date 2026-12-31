; 2. példa: a Monty on the Run módszere, saját kóddal. Sávonként 3 új szín OUTI-val, változó
; magasságú sávok, és egy képenként egyszer futó rész (zene, játéklogika helye).
; A megszakítás a sáv előtti képsor UTOLSÓ bájtjánál (63.) jön. A kezelő először a CRTC-t írja
; át (ez alatt telik el egy képsor nagy része), és csak a következő visszafutásban küldi ki a
; színeket. Ezért a sávhatár egy képsorral lejjebb van, mint a megszakítás sora + 1.
        include "kozos.inc"

main:   xor a
        out (60h),a             ; a háttér állandó
        ld a,0C3h
        ld (38h),a
        ld hl,it
        ld (39h),hl
        im 1
        xor a
        ld (lepes),a
        ld hl,59*64+63
        call crtc_it
        out (7),a
        ei
.fo:    ld a,(kepek)            ; képszinkron: HALT itt nem jó, képenként LEPESEK-szer ébredne
.var:   ld hl,kepek
        cp (hl)
        jr z,.var
        jr .fo                  ; <- itt futna a játék, képenként egyszer

it:     push af                 ; 11
        push bc                 ; 11
        push hl                 ; 11
        ld bc,(lepes)           ; 20   lépés*2 (a felső bájt mindig 0)
        ld hl,helyek            ; 10
        add hl,bc               ; 11
        ld a,15                 ; 7    a következő megszakítás helye
        out (70h),a             ; 11
        ld a,(hl)               ; 7
        out (71h),a             ; 11
        inc hl                  ; 6
        ld a,14                 ; 7
        out (70h),a             ; 11
        ld a,(hl)               ; 7
        out (71h),a             ; 11
        ld hl,szinek            ; 10
        add hl,bc               ; 11
        add hl,bc               ; 11
        ld a,c                  ; 4    a lépést megőrizzük: a C kell a portnak
        ld c,61h                ; 7
        outi                    ; 16   1-es szín
        inc c                   ; 4
        outi                    ; 16   2-es szín
        inc c                   ; 4
        outi                    ; 16   3-as szín
        add a,2
        cp LEPESEK*2
        jr c,.kesz
        xor a                   ; az utolsó lépés: a kép alja, innen bőven van idő
        ld hl,kepek
        inc (hl)                ; ide jöhet a zene léptetése is (PUSH DE/IX/IY kellhet)
.kesz:  ld (lepes),a
        pop hl
        pop bc
        pop af
        out (7),a
        ei
        ret

lepes:  dw 0
kepek:  db 0

; A két tábla sorai összetartoznak: a színek a most kezdődő sávé, a hely a KÖVETKEZŐ megszakításé.
helyek: dw 5*64+63,   9*64+63,  11*64+63, 13*64+63, 15*64+63, 29*64+63, 49*64+63, 59*64+63
LEPESEK equ ($-helyek)/2
szinek: db SKEK,KEK,CIAN,0              ;   0. képsortól
        db SCIAN,CIAN,FEHER,0           ;  24.
        db SVOROS,VOROS,FEHER,0         ;  40.
        db SSARGA,SARGA,FEHER,0         ;  48.
        db SZOLD,ZOLD,FEHER,0           ;  56.
        db SZURKE,FEHER,SARGA,0         ;  64.
        db SLILA,LILA,FEHER,0           ; 120.
        db SVOROS,SSARGA,SARGA,0        ; 200.
