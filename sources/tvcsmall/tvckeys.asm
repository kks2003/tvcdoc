
; Code
TVCKEYS_INIT:
        xor     a
        ld (TVCKEYS_CODE),a
        ret

TVCKEYS_READKEY:
        SYSCALL 93h     ; KBD-STAT @ 0D612h in ROM0
        ld a,c
        or a
        jr z,TVCKEYS_NOKEY
        SYSCALL 91h     ; KBD-CHIN @ 0D618h in ROM0
        ld a,c          ; (possible overwrite of errorcode in A)
TVCKEYS_NOKEY:
        ret

; Variables
TVCKEYS_CODE:    db      0
