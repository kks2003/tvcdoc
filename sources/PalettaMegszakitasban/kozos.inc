; Közös rész: önindító BASIC sor, 4 színű mód, próbakép.
; A kép: 14 oszlop, az 1-es, 2-es és 3-as palettaszínnel felváltva; köztük a 0-s háttér.

        org 19EFh
        db 15,10,0,43h,9Ah,55h,53h,52h,96h,"6704",95h,0FFh   ; 10 C=USR(6704)
        db 0
        ds 1A30h-$, 0

start:  di
        ld sp,1A30h             ; a verem a kód alatt: ne lógjon bele a táblákba
        ld a,50h                ; U0, U1, VID, SYS
        ld (3),a                ; előbb a P_SAVE, utána a port
        out (2),a
        xor a
        out (0),a               ; fekete keret
        out (5),a               ; a hang-megszakítás TILTVA: ugyanide futna be
        ld (0B12h),a
        ld a,1                  ; 4 színű mód
        ld (0B13h),a
        out (6),a
        ld hl,8000h             ; próbakép: 240 egyforma sor
        ld c,240
.sor:   ld de,minta
        ld b,64
.bajt:  ld a,(de)
        ld (hl),a
        inc de
        inc hl
        djnz .bajt
        dec c
        jr nz,.sor
        jp main

minta:  db 0,0,0,0
        DUP 4
        db 0F0h,0F0h,0F0h,0, 0Fh,0Fh,0Fh,0, 0FFh,0FFh,0FFh,0
        EDUP
        db 0F0h,0F0h,0F0h,0, 0Fh,0Fh,0Fh,0, 0,0,0,0

; A CRTC kurzor (= megszakítás) helye: HL = karaktersor*64 + bájt
crtc_it:
        ld a,14
        out (70h),a
        ld a,h
        out (71h),a
        ld a,15
        out (70h),a
        ld a,l
        out (71h),a
        ret

; Palettakódok (-I-G-R-B)
FEKETE  equ 00h
SKEK    equ 01h
SVOROS  equ 04h
SLILA   equ 05h
SZOLD   equ 10h
SCIAN   equ 11h
SSARGA  equ 14h
SZURKE  equ 15h
KEK     equ 41h
VOROS   equ 44h
LILA    equ 45h
ZOLD    equ 50h
CIAN    equ 51h
SARGA   equ 54h
FEHER   equ 55h
