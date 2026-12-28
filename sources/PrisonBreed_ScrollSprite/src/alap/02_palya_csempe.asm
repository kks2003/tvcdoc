; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; Palya-cella es csempe-grafika keresese
; Forras: PrisonBreak3.c (v106), PB_HUD nelkuli (teljes kepernyos) epites. A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.

; -- PrisonBreak3.c 5322-5344. sor
; ---- pbMapCell: be D = tx, E = ty ; ki A = csempe (0..15), HL = cella cime ; BC, DE marad
pbMapCell	ld	a,e
	cp	64
	jr	nc,pbMCo
	ld	a,d
	cp	64
	jr	nc,pbMCo
	ld	a,e			; cim = pbMap + ty*64 + tx: H = 0ECh + ty>>2, L = (ty<<6) | tx
	rrca
	rrca
	ld	h,a
	and	0C0h
	or	d
	ld	l,a
	ld	a,h
	and	3Fh
	add	a,0ECh			; pbMap lapja
	ld	h,a
	ld	a,(hl)
	ret
pbMCo	ld	hl,pbOutCell		; palyan kivul: fekete, de nem lehet belepni
	ld	a,(hl)
	ret

; -- PrisonBreak3.c 5346-5355. sor
; ---- pbTileAt: be D = tx, E = ty ; ki HL = a csempe grafikajanak cime ; BC, DE marad
pbTileAt	call	pbMapCell
	add	a,a
	ld	l,a
	ld	h,0C0h			; pbTileTab lapja (0C000h)
	ld	a,(hl)
	inc	l
	ld	h,(hl)
	ld	l,a
	ret
