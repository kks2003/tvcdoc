; 3. példa: mozgó szivárvány. A megszakítások helye állandó, a színeket körbeforgó táblából
; vesszük, és képenként egyet lépünk rajta. A képmemóriához egyetlen bájtot sem írunk.
        include "kozos.inc"
IT_X    equ 18
SAVOK   equ 60                          ; 4 képsoros sávok: minden karaktersor végén IT

main:   xor a
        out (60h),a
        ld a,FEHER
        out (63h),a
        ld a,0C3h
        ld (38h),a
        ld hl,it
        ld (39h),hl
        im 1
        ld hl,59*64+IT_X
        ld (hely),hl
        call crtc_it
        out (7),a
        ei
.fo:    halt
        jr .fo

it:     push af                 ; 11
        push hl                 ; 11
        push bc                 ; 11
        ld hl,(szin)            ; 16
        ld b,(hl)               ; 7
        inc l                   ; 4   a tábla egy 256-os lapon van
        ld c,(hl)               ; 7
        inc l                   ; 4
        nop                     ; 4
        ld a,b                  ; 4
        out (61h),a             ; 11
        ld a,c                  ; 4
        out (62h),a             ; 11
        out (7),a
        ld a,l
        cp low(szinek)+HOSSZ
        jr c,.jo
        ld l,low(szinek)
.jo:    ld (szin),hl
        ld hl,(hely)            ; a következő karaktersor
        ld bc,64
        add hl,bc
        ld a,h
        cp high(60*64)
        jr c,.be                ; még nincs vége a képnek
        ld hl,IT_X              ; utána a 0. karaktersor végén folytatjuk
        ld a,(lassu)
        inc a
        and 3
        ld (lassu),a
        jr nz,.ism
        push hl                 ; minden 4. képnél eggyel odébb kezdjük a színeket
        ld hl,(kezd)
        inc l
        inc l
        ld a,l
        cp low(szinek)+HOSSZ
        jr c,.k
        ld l,low(szinek)
.k:     ld (kezd),hl
        ld (szin),hl
        pop hl
        jr .be
.ism:   push hl
        ld hl,(kezd)
        ld (szin),hl
        pop hl
.be:    ld (hely),hl
        call crtc_it
        pop bc
        pop hl
        pop af
        ei
        ret

hely:   dw 0
szin:   dw szinek
kezd:   dw szinek
lassu:  db 0
        ALIGN 256
szinek:                                 ; sötét és világos pár
        DUP 3
        db SVOROS,VOROS
        EDUP
        DUP 3
        db SSARGA,SARGA
        EDUP
        DUP 3
        db SZOLD,ZOLD
        EDUP
        DUP 3
        db SCIAN,CIAN
        EDUP
        DUP 3
        db SKEK,KEK
        EDUP
        DUP 3
        db SLILA,LILA
        EDUP
HOSSZ   equ $-szinek
