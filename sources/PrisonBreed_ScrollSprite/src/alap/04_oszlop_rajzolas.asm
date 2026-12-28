; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; Uj oszlop (1 byte szeles fuggoleges csik) kirajzolasa, kigorgetett belso ciklus
; Forras: PrisonBreak3.c (v106), PB_HUD nelkuli (teljes kepernyos) epites. A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.

; -- PrisonBreak3.c 5544-5659. sor
; ---- pbCU: egy csempe-szegmens oszlopa kigorgetve (8 karaktersor x 4 raszter); IX = csempe+oszlop+128,
;      H = kep sora, L-ertekek: C (0. raszter), B, D, E (3.); 23 byte / karaktersor
pbCU
	ld	a,(ix-128)
	ld	l,c
	ld	(hl),a
	ld	a,(ix-120)
	ld	l,b
	ld	(hl),a
	ld	a,(ix-112)
	ld	l,d
	ld	(hl),a
	ld	a,(ix-104)
	ld	l,e
	ld	(hl),a
	inc	h
	res	6,h
	ld	a,(ix-96)
	ld	l,c
	ld	(hl),a
	ld	a,(ix-88)
	ld	l,b
	ld	(hl),a
	ld	a,(ix-80)
	ld	l,d
	ld	(hl),a
	ld	a,(ix-72)
	ld	l,e
	ld	(hl),a
	inc	h
	res	6,h
	ld	a,(ix-64)
	ld	l,c
	ld	(hl),a
	ld	a,(ix-56)
	ld	l,b
	ld	(hl),a
	ld	a,(ix-48)
	ld	l,d
	ld	(hl),a
	ld	a,(ix-40)
	ld	l,e
	ld	(hl),a
	inc	h
	res	6,h
	ld	a,(ix-32)
	ld	l,c
	ld	(hl),a
	ld	a,(ix-24)
	ld	l,b
	ld	(hl),a
	ld	a,(ix-16)
	ld	l,d
	ld	(hl),a
	ld	a,(ix-8)
	ld	l,e
	ld	(hl),a
	inc	h
	res	6,h
	ld	a,(ix+0)
	ld	l,c
	ld	(hl),a
	ld	a,(ix+8)
	ld	l,b
	ld	(hl),a
	ld	a,(ix+16)
	ld	l,d
	ld	(hl),a
	ld	a,(ix+24)
	ld	l,e
	ld	(hl),a
	inc	h
	res	6,h
	ld	a,(ix+32)
	ld	l,c
	ld	(hl),a
	ld	a,(ix+40)
	ld	l,b
	ld	(hl),a
	ld	a,(ix+48)
	ld	l,d
	ld	(hl),a
	ld	a,(ix+56)
	ld	l,e
	ld	(hl),a
	inc	h
	res	6,h
	ld	a,(ix+64)
	ld	l,c
	ld	(hl),a
	ld	a,(ix+72)
	ld	l,b
	ld	(hl),a
	ld	a,(ix+80)
	ld	l,d
	ld	(hl),a
	ld	a,(ix+88)
	ld	l,e
	ld	(hl),a
	inc	h
	res	6,h
	ld	a,(ix+96)
	ld	l,c
	ld	(hl),a
	ld	a,(ix+104)
	ld	l,b
	ld	(hl),a
	ld	a,(ix+112)
	ld	l,d
	ld	(hl),a
	ld	a,(ix+120)
	ld	l,e
	ld	(hl),a
	inc	h
	res	6,h
	ret

; -- PrisonBreak3.c 5660-5675. sor
; ---- pbMul23: HL = pbCU + A*23 (A = 0..8)
pbMul23	ld	l,a
	add	a,a
	ld	h,a
	add	a,a
	add	a,h
	add	a,a
	add	a,a
	sub	l
	ld	l,a
	ld	h,0
	push	de
	ld	de,pbCU
	add	hl,de
	pop	de
	ret

; -- PrisonBreak3.c 5677-5825. sor
; ---- pbColPart: 1 byte szeles oszlop: wx = pbCX, karaktersor pbCY-tol pbCLeft darab (0 is lehet)
pbColPart	ld	a,(pbCLeft)
	or	a
	ret	z
	ld	de,(pbCX)
	ld	hl,(pbCY)
	add	hl,hl
	add	hl,hl
	call	pbScrAddr
	ld	(pbCDst),hl
	ld	hl,(pbCX)
	call	pbShr3
	ld	(pbCTX),a
	ld	hl,(pbCY)
	call	pbShr3
	ld	(pbCTY),a
	ld	a,(pbCY)
	and	7
	ld	(pbCR0),a
pbDC1	ld	a,(pbCR0)
	ld	c,a
	ld	a,8
	sub	c
	ld	b,a
	ld	a,(pbCLeft)
	cp	b
	jr	nc,pbDC2
	ld	b,a
pbDC2	ld	a,b
	ld	(pbCN),a
	ld	a,(pbCTX)
	ld	d,a
	ld	a,(pbCTY)
	ld	e,a
	call	pbTileAt
	ld	a,(pbCX)		; IX = csempe + oszlop + 128: a szegmens minden sora -128..+120 eltolassal
	and	7
	add	a,128
	ld	e,a
	ld	d,0
	add	hl,de
	push	hl
	pop	ix
	ld	a,(pbCN)		; teljes szegmens (0. sortol 8 sor): egyenesen pbCU, nincs ret-beiras
	cp	8
	jr	nz,pbCUP
	ld	a,(pbCDst)
	ld	c,a
	or	40h
	ld	b,a
	ld	a,c
	or	80h
	ld	d,a
	or	0C0h
	ld	e,a
	ld	hl,pbCU
	ld	(pbCUjp+1),hl
	ld	hl,(pbCDst)
	call	pbCUpr
	ld	l,c
	ld	(pbCDst),hl
	jr	pbCUE
pbCUP	ld	a,(pbCR0)		; belepes: pbCU + r0*23, kilepes: pbCU + (r0+n)*23 (oda ideiglenesen ret)
	call	pbMul23
	ld	(pbCUjp+1),hl
	ld	a,(pbCR0)
	ld	b,a
	ld	a,(pbCN)
	add	a,b
	call	pbMul23
	ld	(pbCUS),hl
	ld	a,(hl)
	ld	(pbCUSv),a
	ld	(hl),0C9h
	ld	a,(pbCDst)		; a 4 raszter L erteke: C, B, D, E
	ld	c,a
	or	40h
	ld	b,a
	ld	a,c
	or	80h
	ld	d,a
	or	0C0h
	ld	e,a
	ld	hl,(pbCDst)
	call	pbCUpr
	ld	l,c
	ld	(pbCDst),hl
	ld	hl,(pbCUS)
	ld	a,(pbCUSv)
	ld	(hl),a
pbCUE
	xor	a
	ld	(pbCR0),a
	jr	pbCUE2
; pbCUpr: a szegmens (pbCUjp: pbCU vagy annak belso belepese) - par modban (pbCPair) a szomszedos oszlop is:
; ugyanaz a csempe (IX+1), a kep L-ertekei +1, H vissza a szegmens elejere
pbCUpr	ld	a,(pbCPair)
	or	a
	jr	nz,pbCUp2
pbCUjp	jp	0			; SMC
pbCUp2	push	hl
	call	pbCUjp
	pop	hl
	inc	ix
	inc	c
	inc	b
	inc	d
	inc	e
	call	pbCUjp
	dec	c
	ret
; pbCPairSet: B = hatralevo oszlopok, (pbCX) -> pbCPair: 1, ha legalabb 2 van, es a ket oszlop egy csempeben
pbCPairSet	ld	a,b
	cp	2
	ld	a,0
	jr	c,pbCPs1
	ld	a,(pbCX)
	and	7
	cp	7
	ld	a,0
	jr	z,pbCPs1
	inc	a
pbCPs1	ld	(pbCPair),a
	ret
pbCPair	db	0
pbCUE2
	ld	a,(pbCTY)
	inc	a
	ld	(pbCTY),a
	ld	a,(pbCN)
	ld	c,a
	ld	a,(pbCLeft)
	sub	c
	ld	(pbCLeft),a
	jp	nz,pbDC1
	ret
