; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; Tobb sprite (orok): lathatosag, koltseg-keret, piszkos-jeloles gorgeteskor, rajzolas
; Forras: PrisonBreak3.c (v106), PB_HUD nelkuli (teljes kepernyos) epites. A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.

; -- PrisonBreak3.c 2200-2232. sor
; ---- pbGNeedDraw: Z, ha a mostani helyen rajzolni kell (latszik, de nincs ott kint), vagy torolni
;      (nem latszik teljesen, de kint van)
pbGNeedDraw	bit	7,(ix+4)		; piszkos (a gorgetes felulirt belole): ujra kell rajzolni
	jr	nz,pbGNDy
	ld	l,(ix+0)
	ld	h,(ix+1)
	ld	e,(ix+2)
	ld	d,(ix+3)
	call	pbVisXY
	jr	nz,pbGND1
	ld	a,(ix+8)
	cp	(ix+0)
	jr	nz,pbGNDy
	ld	a,(ix+9)
	cp	(ix+1)
	jr	nz,pbGNDy
	ld	a,(ix+10)
	cp	(ix+2)
	jr	nz,pbGNDy
	ld	a,(ix+11)
	cp	(ix+3)
	jr	nz,pbGNDy
	or	1
	ret
pbGNDy	xor	a
	ret
pbGND1	ld	a,(ix+9)
	inc	a
	jr	z,pbGNDn
	xor	a
	ret
pbGNDn	or	1
	ret

; -- PrisonBreak3.c 2234-2243. sor
; ---- pbGWillDraw: Z, ha a (pbTX,pbTY)-ra lepeshez rajzolni kell (ott latszik, vagy most kint van)
pbGWillDraw	ld	hl,(pbTX)
	ld	de,(pbTY)
	call	pbVisXY
	ret	z
	ld	a,(ix+9)
	inc	a
	jr	z,pbGNDn
	xor	a
	ret

; -- PrisonBreak3.c 2245-2308. sor
; ---- pbGMarkRow / pbGMarkCol: a gorgetes most kirajzolt sora (pbEdgeArg = karaktersor) / oszlopa
;      (pbEdgeArg = byte) felulirhatta egy kint levo or pixeleit: azt piszkosnak jeloljuk (7. bit a
;      +4-en), es meg ebben a kepkockaban sorra kerul (idozito = 1)
pbGMarkRow	ld	hl,(pbEdgeArg)
	add	hl,hl
	add	hl,hl
	ld	(pbMkL),hl		; a sor elso raszterjele
	ld	a,1
	jr	pbGMk0
pbGMarkCol	xor	a
pbGMk0	ld	(pbMkT),a
	ld	a,(pbGActN)
	or	a
	ret	z
	ld	b,a
	ld	hl,pbGAct
pbGMk1	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	inc	hl
	push	hl
	push	bc
	push	de
	pop	ix
	ld	a,(ix+5)
	or	a
	jr	z,pbGMk9
	ld	a,(ix+9)
	inc	a
	jr	z,pbGMk9		; nincs kint
	ld	a,(pbMkT)
	or	a
	jr	z,pbGMkc
	ld	l,(ix+10)		; sor: dy - L0 a [-31, 3] tartomanyban?
	ld	h,(ix+11)
	ld	de,(pbMkL)
	or	a
	sbc	hl,de
	ld	de,31
	add	hl,de
	ld	a,h
	or	a
	jr	nz,pbGMk9
	ld	a,l
pbGMkH	cp	35			; SMC: 31 + 4*sorok (pbFRows)
	jr	nc,pbGMk9
	jr	pbGMkY
pbGMkc	ld	hl,(pbEdgeArg)		; oszlop: wx - dx a [0, 7] tartomanyban?
	ld	e,(ix+8)
	ld	d,(ix+9)
	or	a
	sbc	hl,de
	ld	a,h
	or	a
	jr	nz,pbGMk9
	ld	a,l
pbGMkW	cp	8			; SMC: 7 + oszlopok (pbFColRest)
	jr	nc,pbGMk9
pbGMkY	set	7,(ix+4)
	ld	(ix+6),1
pbGMk9	pop	bc
	pop	hl
	djnz	pbGMk1
	ret

; -- PrisonBreak3.c 2310-2330. sor
; ---- pbGCostAt: HL = x, DE = y (az or kirajzolando helye) -> Z, ha a rajzolas belefer a kepkockaba
;      (koltseg: latszik es alatta padlo 9, egyebkent 21; csak torles 5 - ezer T), es hozzaadja
pbGCostAt	ld	(pbSX),hl
	ld	(pbSY),de
	call	pbVisXY
	ld	c,5
	jr	nz,pbGCa
	call	pbBoxBlack
	ld	c,9
	jr	z,pbGCa
	ld	c,21
pbGCa	ld	a,(pbCost)
	add	a,c
	ld	hl,pbBudEff		; hatar: 61 (laza, gorgetes kozben is) vagy 53 (szigoru); G billentyu; 25 kep/mp: +40
	cp	(hl)
	jr	nc,pbGCn
	ld	(pbCost),a
	xor	a
	ret
pbGCn	or	1
	ret

; -- PrisonBreak3.c 2332-2499. sor
; ---- pbGDraw: az or kirajzolasa a mostani helyen (a regi helybol kilogo resz torlesevel),
;      vagy torlese, ha nem latszik teljesen.
pbGDraw	res	7,(ix+4)
	ld	l,(ix+0)
	ld	h,(ix+1)
	ld	e,(ix+2)
	ld	d,(ix+3)
	call	pbVisXY
	jr	nz,pbGDh
	ld	l,(ix+0)
	ld	h,(ix+1)
	ld	(pbSX),hl
	ld	l,(ix+2)
	ld	h,(ix+3)
	ld	(pbSY),hl
	call	pbGIdx			; kep: irany*4 + fazis
	call	pbGImgSel
	call	pbGFlSel
	ld	h,a
	ld	l,0
	ld	(pbSrc),hl
	push	ix
	call	pbSprDraw
	pop	ix
	ld	a,(ix+9)
	inc	a
	jr	z,pbGD1
	ld	l,(ix+8)
	ld	h,(ix+9)
	ld	(pbOX),hl
	ld	l,(ix+10)
	ld	h,(ix+11)
	ld	(pbOY),hl
	push	ix
	call	pbStrips
	pop	ix
pbGD1	ld	a,(ix+0)
	ld	(ix+8),a
	ld	a,(ix+1)
	ld	(ix+9),a
	ld	a,(ix+2)
	ld	(ix+10),a
	ld	a,(ix+3)
	ld	(ix+11),a
	ret
pbGDh	ld	a,(ix+9)
	inc	a
	ret	z
	call	pbGErase
	ret
; pbGIdx: C = a kep indexe a tipuson belul: irany*4 + fazis (fazis = (lepes / 2) & 3, allva 0)
pbGIdx	ld	a,(ix+4)
	and	3
	add	a,a
	add	a,a
	ld	c,a
	ld	a,(ix+12)
	rrca
	and	3
	or	c
	ld	c,a
	ret
; pbGFlags: A = az or tipusanak jelzoi (1 = kozelharc, 2 = gyors)
pbGFlags	push	hl
	push	de
	ld	a,(ix+4)
	rrca
	rrca
	rrca
	rrca
	and	3
	ld	e,a
	ld	d,0
	ld	hl,pbSlotFlg
	add	hl,de
	ld	a,(hl)
	pop	de
	pop	hl
	ret
; pbGImgSel: C = kep-index (0..15) -> A = a kep lapja: az U2-beli kep (80h + tipus*18 + C lap; haldoklonal
;      C = 16 + szakasz) a gyorstarbol (pbCachePg..+7); ha nincs ott, atmasoljuk (lapozva, ~6k T)
pbGImgSel	ld	a,(ix+5)		; haldoklik: a tipus sajat halal-kepe (16: talalat, 17: elesett)
	cp	3
	jr	nz,pbGIS0
	ld	a,(ix+12)
	add	a,16
	ld	c,a
pbGIS0	push	hl
	push	de
	push	bc
	ld	a,(ix+4)
	and	30h			; slot*16
	add	a,a
	or	c			; A = slot*32 + C (a cimke)
	ld	c,a
	ld	hl,pbCacheTag
	ld	b,6
pbGIS1	cp	(hl)
	jr	z,pbGIS3
	inc	hl
	djnz	pbGIS1
	ld	a,(pbCacheNx)		; nincs a tarban: a kovetkezo helyre (7 lap)
	ld	e,a
	inc	a
	cp	6
	jr	c,pbCN1
	xor	a
pbCN1	ld	(pbCacheNx),a
	ld	d,0
	ld	hl,pbCacheTag
	add	hl,de
	ld	(hl),c
	ld	a,c			; forras: U2 pbEnPg + slot*18 + index lap
	and	1Fh
	ld	h,a
	ld	a,c
	rrca
	rrca
	rrca
	rrca
	and	0Eh			; slot*2
	add	a,h
	ld	h,a
	ld	a,c
	and	60h			; slot*32
	rrca			; slot*16
	add	a,h
	add	a,pbEnPg
	ld	h,a
	ld	l,0
	ld	a,e
	add	a,pbCachePg
	ld	d,a
	ld	e,0
	push	de
	call	pbPgRam
	ld	bc,256
	ldir
	call	pbPgBack
	ld	a,(pbCost)		; koltseg: masolas
	add	a,6
	ld	(pbCost),a
	pop	de
	ld	a,d
	jr	pbGIS4
pbGIS3	ld	a,6			; talalat: a hely sorszama = 6 - B (6 lapos gyorstar)
	sub	b
	add	a,pbCachePg
pbGIS4	pop	bc
	pop	de
	pop	hl
	ret
