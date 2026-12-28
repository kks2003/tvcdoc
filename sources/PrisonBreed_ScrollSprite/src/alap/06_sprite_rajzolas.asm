; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; A 8x32-es sprite kirajzolasa (gyors ut padlon / hatterrel osszemasolva)
; Forras: PrisonBreak3.c (v106), PB_HUD nelkuli (teljes kepernyos) epites. A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.
; A vegen a maszk-tabla (pbMaskT) generalasa az inditasbol (pbInitA).

; -- PrisonBreak3.c 6103-6906. sor
; ---- pbSprDraw: a sprite (pbSrc = nyers kep, 8 byte x 32 sor, lapra igazitva) kirajzolasa (pbSX,pbSY)-ra.
; Ha alatta minden csempe padlo (fekete) es nem log at a 64 byte-os memoriasor vegen: a kep byte-jai
; egyszeruen a kepre (8 karaktersor x pbRFull, ~5k T). Kulonben hatterrel osszemasolva: soronkent a
; px&7 szerinti kigorgetett valtozat (pbSV0..7); IX a hatter (elso csempe, a csempehataron pbDelta-val a
; masodikra lep), B a maszk-tabla lapja (pbMaskT: [adat] = a hatter ES-maszkja, 0 szin atlatszo).
; Megszakitas-biztos (nincs DI, a veremhez nem nyul).
pbSprDraw	call	pbBoxBlack
	jp	nz,pbSprComp
	ld	a,1
	ld	(pbLastFast),a
	ld	de,(pbSX)
	ld	hl,(pbSY)
	call	pbScrAddr
	ex	de,hl
	ld	hl,(pbSrc)
	ld	b,8
pbSF1	push	bc
	push	de
	call	pbRFull
	pop	de
	inc	d
	res	6,d
	pop	bc
	djnz	pbSF1
	ret
pbSprComp	push	iy			; (IY: a C / az OS sajatja - itt a B csempe sora)
	call	pbSprC0
	pop	iy
	ret
pbSprC0	xor	a
	ld	(pbLastFast),a
	ld	a,(pbSX)
	and	7
	add	a,a
	ld	l,a
	ld	h,0
	ld	de,pbSVTab
	add	hl,de
	ld	a,(hl)
	inc	hl
	ld	h,(hl)
	ld	l,a
	ld	(pbSVJ+1),hl
	ld	hl,(pbSY)
	ld	(pbKY),hl
	ld	hl,(pbSrc)
	ld	(pbKS),hl
	ld	de,(pbSX)
	ld	hl,(pbSY)
	call	pbScrAddr
	ld	(pbFD),hl
	ld	a,(pbSY)
	and	31
	ld	c,a
	ld	a,32
	sub	c
	ld	(pbKH),a
	call	pbSVBlk
	ld	a,(pbSY)
	and	31
	ret	z
	ld	(pbKH),a
pbSVBlk	ld	hl,(pbSX)		; egy fuggoleges blokk (egy csempesoron belul)
	call	pbShr3
	ld	d,a
	ld	hl,(pbKY)
	call	pbShr5
	ld	e,a
	push	de
	call	pbTileAt
	ld	a,(pbKY)
	and	31
	add	a,a
	add	a,a
	add	a,a
	ld	c,a
	ld	b,0
	add	hl,bc
	push	hl
	pop	ix			; IX = A csempe + sor
	pop	de
	inc	d
	call	pbTileAt
	add	hl,bc			; IY = B csempe + sor (a valtozat a csempehatar utan ebbol olvas)
	push	hl
	pop	iy
	ld	a,(pbKH)		; a blokk vege: kezdo L + KH*8 (mod 256)
	add	a,a
	add	a,a
	add	a,a
	ld	hl,pbKS
	add	a,(hl)
	ld	(pbSVE+1),a
	ld	de,(pbFD)
	ld	b,0CFh			; pbMaskT lapja
	ld	hl,(pbKS)
pbSVL	push	de
pbSVJ	call	0			; SMC: pbSV0..7
	pop	de
	ld	a,e
	add	a,64
	ld	e,a
	jr	nc,pbSVL1
	inc	d
	res	6,d
pbSVL1	ld	bc,8
	add	ix,bc
	add	iy,bc
	ld	b,0CFh
	ld	a,l
pbSVE	cp	0			; SMC: a blokk vegi L
	jr	nz,pbSVL
	ld	(pbKS),hl
	ld	(pbFD),de
	ld	a,(pbKH)
	ld	e,a
	ld	d,0
	ld	hl,(pbKY)
	add	hl,de
	ld	(pbKY),hl
	ret

pbSVTab	dw	pbSV0,pbSV1,pbSV2,pbSV3,pbSV4,pbSV5,pbSV6,pbSV7

; sor-valtozatok: HL = kep (inc l), DE = kep a kepernyon, IX = hatter (A csempe sora), IY = a B csempe sora
; (a csempehatar utani byte-ok), B = maszk-tabla lapja
pbSV0
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+0)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+1)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+2)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+3)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+4)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+5)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+6)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+7)
	or	c
	ld	(de),a
	inc	e
	ret
pbSV1
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+1)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+2)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+3)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+4)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+5)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+6)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+7)
	or	c
	ld	(de),a
	inc	e
	ld	a,e			; 64 byte-os memoriasor vege: a kovetkezo memoriasor 0. oszlopa
	and	3Fh
	jr	nz,pbSVw1
	ld	a,e
	sub	40h
	ld	e,a
	inc	d
	res	6,d
pbSVw1	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+0)
	or	c
	ld	(de),a
	inc	e
	ret
pbSV2
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+2)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+3)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+4)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+5)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+6)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+7)
	or	c
	ld	(de),a
	inc	e
	ld	a,e			; 64 byte-os memoriasor vege: a kovetkezo memoriasor 0. oszlopa
	and	3Fh
	jr	nz,pbSVw2
	ld	a,e
	sub	40h
	ld	e,a
	inc	d
	res	6,d
pbSVw2	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+0)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+1)
	or	c
	ld	(de),a
	inc	e
	ret
pbSV3
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+3)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+4)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+5)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+6)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+7)
	or	c
	ld	(de),a
	inc	e
	ld	a,e			; 64 byte-os memoriasor vege: a kovetkezo memoriasor 0. oszlopa
	and	3Fh
	jr	nz,pbSVw3
	ld	a,e
	sub	40h
	ld	e,a
	inc	d
	res	6,d
pbSVw3	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+0)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+1)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+2)
	or	c
	ld	(de),a
	inc	e
	ret
pbSV4
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+4)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+5)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+6)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+7)
	or	c
	ld	(de),a
	inc	e
	ld	a,e			; 64 byte-os memoriasor vege: a kovetkezo memoriasor 0. oszlopa
	and	3Fh
	jr	nz,pbSVw4
	ld	a,e
	sub	40h
	ld	e,a
	inc	d
	res	6,d
pbSVw4	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+0)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+1)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+2)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+3)
	or	c
	ld	(de),a
	inc	e
	ret
pbSV5
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+5)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+6)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+7)
	or	c
	ld	(de),a
	inc	e
	ld	a,e			; 64 byte-os memoriasor vege: a kovetkezo memoriasor 0. oszlopa
	and	3Fh
	jr	nz,pbSVw5
	ld	a,e
	sub	40h
	ld	e,a
	inc	d
	res	6,d
pbSVw5	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+0)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+1)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+2)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+3)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+4)
	or	c
	ld	(de),a
	inc	e
	ret
pbSV6
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+6)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+7)
	or	c
	ld	(de),a
	inc	e
	ld	a,e			; 64 byte-os memoriasor vege: a kovetkezo memoriasor 0. oszlopa
	and	3Fh
	jr	nz,pbSVw6
	ld	a,e
	sub	40h
	ld	e,a
	inc	d
	res	6,d
pbSVw6	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+0)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+1)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+2)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+3)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+4)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+5)
	or	c
	ld	(de),a
	inc	e
	ret
pbSV7
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(ix+7)
	or	c
	ld	(de),a
	inc	e
	ld	a,e			; 64 byte-os memoriasor vege: a kovetkezo memoriasor 0. oszlopa
	and	3Fh
	jr	nz,pbSVw7
	ld	a,e
	sub	40h
	ld	e,a
	inc	d
	res	6,d
pbSVw7	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+0)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+1)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+2)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+3)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+4)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+5)
	or	c
	ld	(de),a
	inc	e
	ld	a,(hl)
	inc	l
	ld	c,a
	ld	a,(bc)
	and	(iy+6)
	or	c
	ld	(de),a
	inc	e
	ret

; -- PrisonBreak3.c 6908-6966. sor
; ---- pbBoxBlack: Z, ha a (pbSX,pbSY) 8x32-es doboz minden csempeje padlo (0) es nem log at a
;      64 byte-os memoriasor veget (px&63 <= 56). Maszk nelkuli modban (1-es gomb, qpbNoMask) a csempeket
;      nem nezi: a sprite mindig sima masolassal kerul ki, ha nem log at. Mintas talajon (pbFloorBlk = 0)
;      maszk nelkuli mod nelkul mindig NZ (a hatterrel ossze kell masolni).
pbBoxBlack	ld	a,(pbSX)
	and	3Fh
	cp	57
	jr	nc,pbBBn
	ld	a,(qpbNoMask)
	or	a
	jr	z,pbBBm
	xor	a			; maszk nelkul: Z (sima masolas)
	ret
pbBBm	ld	a,(pbFloorBlkV)
	or	a
	jr	z,pbBBn
	ld	hl,(pbSX)
	call	pbShr3
	ld	d,a
	ld	hl,(pbSY)
	call	pbShr5
	ld	e,a
	call	pbMapCell
	or	a
	ret	nz
	ld	hl,(pbSX)		; jobb also cella
	ld	bc,7
	add	hl,bc
	call	pbShr3
	ld	b,a
	ld	hl,(pbSY)
	push	bc
	ld	bc,31
	add	hl,bc
	pop	bc
	call	pbShr5
	ld	c,a
	ld	a,b			; (x1, y0)
	cp	d
	jr	z,pbBB1
	push	de
	ld	d,b
	call	pbMapCell
	pop	de
	or	a
	ret	nz
pbBB1	ld	a,c			; (x0, y1)
	cp	e
	ret	z			; egy csempesor: kesz (Z)
	ld	e,c
	call	pbMapCell
	or	a
	ret	nz
	ld	d,b			; (x1, y1)
	call	pbMapCell
	or	a
	ret
pbBBn	or	1
	ret

; -- PrisonBreak3.c 9607-9623. sor
	; maszk tabla (pbMaskT, lapra igazitva): [s] = az a maszk, amivel a hatteret ES-elni kell az
	; s sprite-byte ala (0 szinu pixel atlatszo; paros bitek = egyik pixel, paratlan = masik)
	ld	hl,pbMaskT
pbMK1	ld	a,l
	ld	c,0FFh
	and	55h
	jr	z,pbMK2
	ld	c,0AAh
pbMK2	ld	a,l
	and	0AAh
	jr	z,pbMK3
	ld	a,c
	and	55h
	ld	c,a
pbMK3	ld	(hl),c
	inc	l
	jr	nz,pbMK1
