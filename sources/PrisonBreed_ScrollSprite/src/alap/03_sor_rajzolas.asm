; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; Uj karaktersor (vizszintes csik) kirajzolasa, teljes kep
; Forras: PrisonBreak3.c (v106), PB_HUD nelkuli (teljes kepernyos) epites. A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.

; -- PrisonBreak3.c 5357-5362. sor
; ---- pbDrawRow: be HL = wy (karaktersor) ; 64 byte x 4 sor pbCamX-tol
pbDrawRow	ld	(pbRY),hl
	ld	hl,(qpbCamX)
	ld	(pbRX),hl
	ld	a,64
	ld	(pbRLeft),a

; -- PrisonBreak3.c 5363-5497. sor
; ---- pbRowSeg: a pbRY karaktersor pbRX-tol pbRLeft byte-ja (4 sor), csempe-szegmensenkent ldir
pbRowSeg	ld	hl,(pbRY)
	add	hl,hl
	add	hl,hl
	ld	de,(pbRX)
	call	pbScrAddr
	ld	(pbRDst),hl
	ld	hl,(pbRY)
	call	pbShr3
	ld	(pbRTY),a
	ld	hl,(pbRX)
	call	pbShr3
	ld	(pbRTX),a
	ld	a,(pbRY)
	and	7
	rrca
	rrca
	rrca
	ld	(pbRSub),a
	ld	a,(pbRX)
	and	7
	ld	(pbRCx0),a
	ld	c,a
	ld	a,8
	sub	c
	ld	b,a
pbDR1	ld	a,(pbRLeft)		; n = min(8 - c0, maradek)
	cp	b
	jr	nc,pbDR2
	ld	b,a
pbDR2	ld	a,b
	ld	(pbRN),a
	ld	(pbRB0+1),a
	ld	(pbRB1+1),a
	ld	(pbRB2+1),a
	ld	(pbRB3+1),a
	ld	a,(pbRTX)
	ld	d,a
	ld	a,(pbRTY)
	ld	e,a
	call	pbTileAt
	ld	a,(pbRSub)
	ld	c,a
	ld	a,(pbRCx0)
	add	a,c
	ld	c,a
	ld	b,0
	add	hl,bc
	ld	de,(pbRDst)
	ld	a,(pbRN)
	cp	8
	jr	nz,pbRPart
	call	pbRFull			; teljes csempe-szegmens: 4 x 8 ldi
	jr	pbRSegE
pbRPart	push	hl
	push	de
pbRB0	ld	bc,0			; SMC: n
	ldir
	pop	de
	pop	hl
	ld	bc,8
	add	hl,bc
	ld	a,e
	add	a,64
	ld	e,a
	push	hl
	push	de
pbRB1	ld	bc,0			; SMC: n
	ldir
	pop	de
	pop	hl
	ld	bc,8
	add	hl,bc
	ld	a,e
	add	a,64
	ld	e,a
	push	hl
	push	de
pbRB2	ld	bc,0			; SMC: n
	ldir
	pop	de
	pop	hl
	ld	bc,8
	add	hl,bc
	ld	a,e
	add	a,64
	ld	e,a
	push	hl
	push	de
pbRB3	ld	bc,0			; SMC: n
	ldir
	pop	de
	pop	hl
pbRSegE	ld	hl,(pbRDst)		; cel += n (64-es hataron: kovetkezo karaktersor 0. oszlop)
	ld	a,(pbRN)
	add	a,l
	ld	l,a
	and	3Fh
	jr	nz,pbDR4
	ld	l,a
	inc	h
	res	6,h
pbDR4	ld	(pbRDst),hl
	ld	a,(pbRTX)
	inc	a
	ld	(pbRTX),a
	xor	a
	ld	(pbRCx0),a
	ld	a,(pbRN)
	ld	c,a
	ld	a,(pbRLeft)
	sub	c
	ld	(pbRLeft),a
	ret	z
	ld	b,8
	jp	pbDR1

; -- PrisonBreak3.c 5499-5542. sor
; ---- pbRFull: HL = csempe sor eleje (8 byte/sor, folytonos), DE = kep (0. raszter): 4 sor x 8 byte
pbRFull
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ld	a,e
	add	a,56
	ld	e,a
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ld	a,e
	add	a,56
	ld	e,a
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ld	a,e
	add	a,56
	ld	e,a
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ldi
	ret

; -- PrisonBreak3.c 5827-5842. sor
; ---- pbDrawAll: a lathato 60 karaktersor + a folotte es alatta levo 2-2 rejtett sor (a teljes gyuru)
pbDrawAll	ld	hl,(qpbCamY)
	dec	hl
	dec	hl
	ld	(pbAY),hl
phV7
	ld	b,64
pbDA1	push	bc
	ld	hl,(pbAY)
	call	pbDrawRow
	ld	hl,(pbAY)
	inc	hl
	ld	(pbAY),hl
	pop	bc
	djnz	pbDA1
	ret
