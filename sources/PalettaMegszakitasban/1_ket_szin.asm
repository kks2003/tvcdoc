; 1. példa: 30 sáv, sávonként 2 új szín. A lehető legegyszerűbb láncolt megszakítás.
; A megszakítás a sáv ELŐTTI képsor közepén (18. bájt) jön, így mire a kezelő a két OUT-hoz ér,
; a sugár már a sor végén, a visszafutásban van.
        include "kozos.inc"
IT_X    equ 18

main:   xor a
        out (60h),a             ; 0: fekete, állandó
        ld a,FEHER
        out (63h),a             ; 3: fehér, állandó
        ld a,0C3h               ; JP it a 0038h-ra: a ROM kezelője helyett
        ld (38h),a
        ld hl,it
        ld (39h),hl
        im 1
        ld hl,tabla
        ld (kov),hl
        ld hl,59*64+IT_X        ; az első sáv megszakítása a kép utolsó sorában (239.) van
        call crtc_it
        out (7),a               ; a függő kérés törlése
        ei
.fo:    halt
        jr .fo

it:     push af                 ; 11
        push hl                 ; 11
        push bc                 ; 11
        ld hl,(kov)             ; 16
        ld b,(hl)               ; 7
        inc hl                  ; 6
        ld c,(hl)               ; 7
        inc hl                  ; 6
        ld a,b                  ; 4
        out (61h),a             ; 11   <- a visszafutásban
        ld a,c                  ; 4
        out (62h),a             ; 11   <- a visszafutásban
        out (7),a               ; nyugtázás
        ld c,(hl)               ; a következő megszakítás helye
        inc hl
        ld b,(hl)
        inc hl
        ld a,(hl)
        inc a                   ; 0FFh = a tábla vége
        jr nz,.nem
        ld hl,tabla
.nem:   ld (kov),hl
        ld h,b
        ld l,c
        call crtc_it
        pop bc
        pop hl
        pop af
        ei
        ret

kov:    dw tabla
; 1-es szín, 2-es szín, a KÖVETKEZŐ megszakítás helye. A k. sáv a 8k. képsornál kezdődik,
; a megszakítása a 8k-1. sorban van: karaktersor = 2k-1, képsor = 3 (R10 = R11 = 3, az alapérték).
    MACRO SAV sotet,vilagos,k
        db sotet,vilagos
        dw (2*(k)+1)*64+IT_X
    ENDM
tabla:
N = 0
        DUP 5
        SAV SVOROS,VOROS,N+0
        SAV SSARGA,SARGA,N+1
        SAV SZOLD,ZOLD,N+2
        SAV SCIAN,CIAN,N+3
        SAV SKEK,KEK,N+4
        SAV SLILA,LILA,N+5
N = N+6
        EDUP
        db 0FFh
