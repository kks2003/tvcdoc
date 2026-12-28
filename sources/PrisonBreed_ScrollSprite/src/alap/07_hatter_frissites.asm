; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; Sprite-frissites: a regi helybol kilogo csikok hattere a csempekbol
; Forras: PrisonBreak3.c (v106), PB_HUD nelkuli (teljes kepernyos) epites. A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.

; -- PrisonBreak3.c 7223-7267. sor
; ---- pbSprUpd: sprite ujrarajzolasa, ha lepett vagy mas kep kell; a regi helybol kilogo csik torlese
pbSprUpd	call	pbSelSrc
	ld	a,(qpbMoved)
	or	a
	jr	nz,pbSU1
	ld	hl,(pbSrc)
	ld	de,(pbOldSrc)
	or	a
	sbc	hl,de
	ret	z
pbSU1	ld	hl,(pbOldX)		; a regi helyzet a haldoklo orok ellenorzesehez (pbGDieP)
	ld	(pbHOX),hl
	ld	hl,(pbOldY)
	ld	(pbHOY),hl
	ld	a,1
	ld	(pbHMov),a
	ld	hl,(qpbPX)		; elobb a regi helyzet kilogo csikjai (hatter), utana a sprite
	ld	(pbSX),hl
	ld	hl,(qpbPY)
	ld	(pbSY),hl
	ld	hl,(pbOldX)
	ld	(pbOX),hl
	ld	hl,(pbOldY)
	ld	(pbOY),hl
	call	pbStrips
	ld	hl,(qpbPX)		; (a pbStrips atirhatja: ujra)
	ld	(pbSX),hl
	ld	hl,(qpbPY)
	ld	(pbSY),hl
	call	pbSprDraw
	ld	a,(pbLastFast)		; koltseg: sprite 7 (padlon) / 19, csikok 3
	or	a
	ld	a,22
	jr	z,pbSU2
	ld	a,10
pbSU2	ld	hl,pbCost
	add	a,(hl)
	ld	(hl),a
	ld	hl,(qpbPX)
	ld	(pbOldX),hl
	ld	hl,(qpbPY)
	ld	(pbOldY),hl
	ld	hl,(pbSrc)
	ld	(pbOldSrc),hl
	ret

; -- PrisonBreak3.c 7269-7334. sor
; ---- pbStrips: a (pbOX,pbOY) 8x32-es teglalapnak a (pbSX,pbSY) teglalapon kivuli reszere hatteret rajzol
pbStrips	ld	hl,(pbSX)		; vizszintes csik
	ld	de,(pbOX)
	or	a
	sbc	hl,de
	jr	z,pbSUY
	jr	c,pbSUXL
	ld	c,8			; jobbra lepett: csik = regi bal szele
	call	pbClamp
	ld	(pbQW),a
	ld	hl,(pbOX)
	ld	(pbQX),hl
	jr	pbSUXD
pbSUXL	ex	de,hl			; balra lepett: csik = regi jobb szele
	ld	hl,0
	or	a
	sbc	hl,de
	ld	c,8
	call	pbClamp
	ld	(pbQW),a
	ld	c,a
	ld	a,8
	sub	c
	ld	e,a
	ld	d,0
	ld	hl,(pbOX)
	add	hl,de
	ld	(pbQX),hl
pbSUXD	ld	hl,(pbOY)
	ld	(pbQY),hl
	ld	a,32
	ld	(pbQH),a
	call	pbRestClip
pbSUY	ld	hl,(pbSY)		; fuggoleges csik
	ld	de,(pbOY)
	or	a
	sbc	hl,de
	jr	z,pbSUE
	jr	c,pbSUYU
	ld	c,32			; lefele lepett: csik = regi teteje
	call	pbClamp
	ld	(pbQH),a
	ld	hl,(pbOY)
	ld	(pbQY),hl
	jr	pbSUYD
pbSUYU	ex	de,hl			; felfele lepett: csik = regi alja
	ld	hl,0
	or	a
	sbc	hl,de
	ld	c,32
	call	pbClamp
	ld	(pbQH),a
	ld	c,a
	ld	a,32
	sub	c
	ld	e,a
	ld	d,0
	ld	hl,(pbOY)
	add	hl,de
	ld	(pbQY),hl
pbSUYD	ld	hl,(pbOX)
	ld	(pbQX),hl
	ld	a,8
	ld	(pbQW),a
	call	pbRestClip
pbSUE	ret

; -- PrisonBreak3.c 7213-7221. sor
; ---- pbClamp: be HL >= 1, C = korlat ; ki A = min(HL, C)
pbClamp	ld	a,h
	or	a
	jr	nz,pbCl1
	ld	a,l
	cp	c
	ret	c
pbCl1	ld	a,c
	ret

; -- PrisonBreak3.c 3259-3351. sor
; ---- pbRestClip: hatter (pbQX, pbQY, pbQW x pbQH) a kepre (+ a 2-2 rejtett sorra) vagva
pbRestClip	ld	hl,(pbQX)
	ld	(pbRDx0),hl
	ld	a,(pbQW)
	ld	(pbRCw),a
	ld	hl,(pbQY)
	ld	(pbRDy0),hl
	ld	a,(pbQH)
	ld	(pbRCh),a
	ld	hl,(pbRDx0)		; x: [camX, camX+64)
	ld	de,(qpbCamX)
	call	pbSMax
	ld	(pbQX),hl
	ld	hl,(qpbCamX)
	ld	de,64
	add	hl,de
	ex	de,hl
	ld	hl,(pbRDx0)
	ld	a,(pbRCw)
	ld	c,a
	ld	b,0
	add	hl,bc
	call	pbSMin
	ld	de,(pbQX)
	or	a
	sbc	hl,de
	ret	m
	ret	z
	ld	a,l
	ld	(pbQW),a
	ld	hl,(qpbCamY)		; y: [(camY-2)*4, (camY+62)*4) - a 2-2 rejtett sorral
	dec	hl
	dec	hl
	add	hl,hl
	add	hl,hl
	ex	de,hl
	ld	hl,(pbRDy0)
	call	pbSMax
	ld	(pbQY),hl
	ld	hl,(qpbCamY)
phV2
	ld	de,62
	add	hl,de
	add	hl,hl
	add	hl,hl
	ex	de,hl
	ld	hl,(pbRDy0)
	ld	a,(pbRCh)
	ld	c,a
	ld	b,0
	add	hl,bc
	call	pbSMin
	ld	de,(pbQY)
	or	a
	sbc	hl,de
	ret	m
	ret	z
	ld	a,l
	ld	(pbQH),a
	jp	pbRestore
pbSMax	push	hl			; HL = max(HL, DE), elojelesen
	or	a
	sbc	hl,de
	pop	hl
	ret	p
	ex	de,hl
	ret
pbSMin	push	hl			; HL = min(HL, DE), elojelesen
	or	a
	sbc	hl,de
	pop	hl
	ret	m
	ex	de,hl
	ret
pbAbs	or	a
	ret	p
	neg
	ret
pbKindOf	push	hl			; A = csempe -> A = tipus (BC, DE, HL marad)
	ld	hl,pbKind
	add	a,l
	ld	l,a
	jp	nc,pbKO1
	inc	h
pbKO1	ld	a,(hl)
	pop	hl
	ret
pbDirXY	db	0,1, 0,0FFh, 0FFh,0, 1,0	; cella-lepes: le, fel, balra, jobbra

	include	"C:/RetroSource/PrisonBreak2_TVC/pb_mapinv.asm"
	include	"C:/RetroSource/PrisonBreak2_TVC/pb_inv.asm"
	include	"C:/RetroSource/PrisonBreak2_TVC/pb_font.asm"

; -- PrisonBreak3.c 6968-7106. sor
; ---- pbRestore: hatter visszarajzolasa: (pbQX, pbQY) bal felso, pbQW byte (1..8) x pbQH sor
pbRestore	ld	a,(pbQW)
	cp	8
	jp	nc,pbRst8
	ld	a,(pbQY)		; keskeny, karaktersorra igazitott csik: oszloponkent pbColPart
	ld	c,a
	ld	a,(pbQH)
	or	c
	and	3
	jp	nz,pbRCol
	ld	a,(pbQH)
	rrca
	rrca
	and	3Fh
	ld	(pbQH),a
	ld	hl,(pbQX)
	ld	(pbCCX),hl
pbRK1	ld	hl,(pbCCX)
	ld	(pbCX),hl
	ld	hl,(pbQY)
	srl	h
	rr	l
	srl	h
	rr	l
	ld	(pbCY),hl
	ld	a,(pbQH)
	ld	(pbCLeft),a
	ld	a,(pbQW)
	ld	b,a
	call	pbCPairSet		; ket oszlop egyszerre, ha egy csempeben vannak
	call	pbColPart
	ld	a,(pbCPair)
	ld	e,a
	ld	d,0
	ld	hl,(pbCCX)
	inc	hl
	add	hl,de
	ld	(pbCCX),hl
	ld	a,(pbQW)
	dec	a
	sub	e
	ld	(pbQW),a
	jr	nz,pbRK1
	jp	pbFCx
pbRst8
	ld	a,(pbQY)
	ld	c,a
	ld	a,(pbQH)
	or	c
	and	3
	jp	nz,pbRLine
	ld	hl,(pbQY)		; karaktersorra igazitott 8 szeles csik: soronkent pbRowSeg
	srl	h
	rr	l
	srl	h
	rr	l
	ld	(pbRY),hl
	ld	a,(pbQH)
	rrca
	rrca
	and	3Fh
	ld	(pbQH),a
pbRR1	ld	hl,(pbQX)
	ld	(pbRX),hl
	ld	a,8
	ld	(pbRLeft),a
	call	pbRowSeg
	ld	hl,(pbRY)
	inc	hl
	ld	(pbRY),hl
	ld	a,(pbQH)
	dec	a
	ld	(pbQH),a
	jr	nz,pbRR1
	ret
pbRLine
	ld	de,(pbQX)
	ld	hl,(pbQY)
	call	pbBgStart
	ld	de,(pbQX)
	ld	hl,(pbQY)
	call	pbScrAddr
	ld	(pbSDst),hl
pbRS1	call	pbBgNext
	ld	hl,(pbSDst)
	ld	de,pbBgBuf
	ld	a,(pbQW)
	ld	b,a
pbRS2	ld	a,(de)
	ld	(hl),a
	inc	de
	inc	l
	ld	a,l
	and	3Fh
	jr	nz,pbRS3
	ld	a,l
	sub	40h
	ld	l,a
	inc	h
	res	6,h
pbRS3	djnz	pbRS2
	ld	hl,(pbSDst)
	ld	a,l
	add	a,64
	ld	l,a
	jr	nc,pbRS4
	inc	h
	res	6,h
pbRS4	ld	(pbSDst),hl
	ld	a,(pbQH)
	dec	a
	ld	(pbQH),a
	jp	nz,pbRS1
	ret

; -- PrisonBreak3.c 7109-7211. sor
; ---- pbRCol: keskeny csik (pbQW < 8 oszlop) visszaallitasa oszloponkent
pbRCol
	ld	hl,(pbQX)
	ld	(pbCCX),hl
pbRC0	ld	de,(pbCCX)
	ld	hl,(pbQY)
	call	pbScrAddr
	ex	de,hl
	ld	hl,(pbCCX)
	call	pbShr3
	ld	(pbCTX),a
	ld	hl,(pbQY)
	call	pbShr5
	ld	(pbCTY),a
	ld	a,(pbQY)
	and	31
	ld	c,a
	ld	a,32
	sub	c
	ld	(pbCCL),a
	ld	a,c
	add	a,a
	add	a,a
	add	a,a
	ld	(pbCCS),a
	push	de
	call	pbCCSrc
	pop	de
	ld	a,(pbQH)
	ld	b,a
	ld	a,(pbCCL)
	ld	c,a
pbRC1	ld	a,(hl)
	ld	(de),a
	ld	a,l
	add	a,8
	ld	l,a
	jr	nc,pbRC2
	inc	h
pbRC2	ld	a,e
	add	a,64
	ld	e,a
	jr	nc,pbRC3
	inc	d
	res	6,d
pbRC3	dec	c
	jr	z,pbRC5
pbRC4	djnz	pbRC1
	ld	hl,(pbCCX)
	inc	hl
	ld	(pbCCX),hl
	ld	a,(pbQW)
	dec	a
	ld	(pbQW),a
	jp	nz,pbRC0
	ret
pbRC5	push	bc
	push	de
	ld	a,(pbCTY)
	inc	a
	ld	(pbCTY),a
	xor	a
	ld	(pbCCS),a
	call	pbCCSrc
	pop	de
	pop	bc
	ld	c,32
	jr	pbRC4
; pbCCSrc: HL = csempe(pbCTX,pbCTY) + pbCCS + (pbCCX & 7)
pbCCSrc	ld	a,(pbCTX)
	ld	d,a
	ld	a,(pbCTY)
	ld	e,a
	call	pbTileAt
	ld	a,(pbCCX)
	and	7
	ld	c,a
	ld	a,(pbCCS)
	add	a,c
	ld	c,a
	ld	b,0
	add	hl,bc
	ret

; -- PrisonBreak3.c 5844-5941. sor
; ---- pbBgStart: be DE = wx, HL = wl ; utana minden pbBgNext a kovetkezo sor hatteret adja
;      (pbBgBuf[0..7] = wx..wx+7 byte-ok). A csempe-pointereket csak csempehataron szamolja ujra.
pbBgStart	ld	a,e
	and	7
	ld	(pbBC0),a
	ld	a,l
	and	31
	ld	b,a
	ld	a,32
	sub	b
	ld	(pbBLeft),a
	ld	a,b
	add	a,a
	add	a,a
	add	a,a
	ld	(pbBSub),a
	ld	a,l
	rlca
	rlca
	rlca
	and	7
	ld	c,a
	ld	a,h
	add	a,a
	add	a,a
	add	a,a
	or	c
	ld	(pbBTY),a
	ld	a,e
	rrca
	rrca
	rrca
	and	1Fh
	ld	b,a
	ld	a,d
	rrca
	rrca
	rrca
	and	0E0h
	or	b
	ld	(pbBTX),a
pbBgPtrs	ld	a,(pbBTX)
	ld	d,a
	ld	a,(pbBTY)
	ld	e,a
	call	pbTileAt
	ld	a,(pbBSub)
	ld	c,a
	ld	a,(pbBC0)
	add	a,c
	ld	c,a
	ld	b,0
	add	hl,bc
	ld	(pbBPA),hl
	inc	d
	call	pbTileAt
	ld	a,(pbBSub)
	ld	c,a
	ld	b,0
	add	hl,bc
	ld	(pbBPB),hl
	ret

pbBgNext	ld	hl,(pbBPA)
	ld	de,pbBgBuf
	ld	a,(pbBC0)
	ld	c,a
	ld	a,8
	sub	c
	ld	c,a
	ld	b,0
	ldir
	ld	a,(pbBC0)
	or	a
	jr	z,pbBN1
	ld	c,a
	ld	hl,(pbBPB)
	ldir
pbBN1	ld	a,(pbBLeft)
	dec	a
	jr	z,pbBN2
	ld	(pbBLeft),a
	ld	hl,(pbBPA)
	ld	bc,8
	add	hl,bc
	ld	(pbBPA),hl
	ld	hl,(pbBPB)
	add	hl,bc
	ld	(pbBPB),hl
	ret
pbBN2	ld	a,32
	ld	(pbBLeft),a
	xor	a
	ld	(pbBSub),a
	ld	a,(pbBTY)
	inc	a
	ld	(pbBTY),a
	jr	pbBgPtrs
