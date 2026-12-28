; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; Cimzes a 59 karaktersoros gyuruben (mod 59), oszlop vagasa, tukor-sorok
; Forras: PrisonBreak3.c (v106), PB_HUD (a kiadott jatek: HUD + 59 soros gyuru). A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.

; -- PrisonBreak3.c 11227-11308. sor
; ---- phToggle: (I gomb) a HUD ki / be: a gyuru vege (14 hely: C0h / BBh), az ablak-allandok (60 / 55 latszo sor),
;      a pbScrAddr (HUD-ban jp phSAh: mod 59), a kamera-korlat; utana teljes ujrarajzolas (pbRecamA)
phToggle	ld	a,(phHud)
	xor	1
	ld	(phHud),a
	ld	c,0C0h
	jr	z,phTg1
	ld	c,0BBh
phTg1	ld	hl,phWTab
	ld	b,14
phTg2	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	inc	hl
	inc	de
	ld	a,c
	ld	(de),a
	djnz	phTg2
	ld	hl,phVTab
	ld	b,11
phTg3	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	inc	hl
	inc	de
	ld	a,(phHud)
	or	a
	ld	a,(hl)
	jr	z,phTg4
	inc	hl
	ld	a,(hl)
	dec	hl
phTg4	ld	(de),a
	inc	hl
	inc	hl
	djnz	phTg3
	ld	hl,phSA
	ld	a,(phHud)
	or	a
	jr	z,phTg5
	ld	de,phSAh
	ld	(hl),0C3h
	inc	hl
	ld	(hl),e
	inc	hl
	ld	(hl),d
	ld	hl,(pbCYMax)
	ld	de,5
	jr	phTg6
phTg5	ld	(hl),85h		; add a,l
	inc	hl
	ld	(hl),0E6h		; and 3Fh
	inc	hl
	ld	(hl),3Fh
	ld	hl,(pbCYMax)
	ld	de,0FFFBh
phTg6	add	hl,de
	ld	(pbCYMax),hl
phTgJ	jp	pbRecamA		; (v84) a pbInitA idejen ret
phWTab	dw	phW01,phW02,phW03,phW04,phW05,phW06,phW07,phW08,phW09,phW10,phW11,phW12,phW13,phW14
phVTab	dw	phV1			; pbVisXY: a sprite teljesen latszik (sor)
	db	209,189
	dw	phV2			; pbRestClip: [camY-2, camY+62) karaktersor
	db	62,57
	dw	phV3			; pbFCam: lefele az uj rejtett sorok
	db	62,57
	dw	pbFH1			; az oszlop elso resze legfeljebb
	db	61,56
	dw	phV5			; pbFColRest: az oszlop maradeka
	db	62,57
	dw	phV6			; pbTileFull: a csempe teljesen a gyuruben
	db	225,205
	dw	phV7			; pbDrawAll: sorok
	db	64,59
	dw	phV8			; pbCTc: a jatekos fuggolegesen kozepen
	db	26,24
	dw	phVA			; pbCamTgt kozepen-mod: a jatekos fuggolegesen kozepen (-26 / -24, also byte)
	db	0E6h,0E8h
	dw	phVB			; phBuild: az utem sora 25 kep/mp-nel (a sprite HUD-ban 2 sorral feljebb, a munka tobb)
	db	16,6
	dw	phVC			; ... 50 kep/mp-nel
	db	47,21

; -- PrisonBreak3.c 11310-11335. sor
; ---- phSAh: (HUD-mod) a pbScrAddr vege: memoriasor = (vilag-sor + wx>>6) mod 59 - a phR0n (= B - (camY + q), a
;      phBuild irja) korul egy javitassal (a kamera +- 59 soros kornyezeteben pontos). A = wx>>6, HL = vilag-sor
;      (mindketto elojeles: kozepen-modban a kamera a palyan kivul is lehet),
;      C = az also byte; DE marad
phSAh	push	de
	ld	e,a			; HL + wx >> 6, elojelesen (a palyatol balra: -1)
	add	a,a
	sbc	a,a
	ld	d,a
	add	hl,de
	ld	de,(phR0n)
	add	hl,de
	pop	de
	ld	a,l
	bit	7,h
	jr	z,phSh2
	add	a,PH_NRING
	jr	phSh3
phSh2	cp	PH_NRING
	jr	c,phSh3
	sub	PH_NRING
phSh3	or	80h
	ld	h,a
	ld	l,c
	ret
phR0n	dw	0

; -- PrisonBreak3.c 11337-11449. sor
; ---- phColSeg: (HUD-mod, a pbColPart-bol) a szakasz (pbCR0. sortol pbCN sor, IX = csempe + oszlop + 128, pbCDst) a
;      59 soros gyuruben: a gyuru vegen ket reszre vagva (a pbCU reszleges be- / kilepesevel), a 0. / 1. memoriasorba
;      eso sorai a tukorbe (+3Bh lap) is; vegul a pbCDst a kovetkezo szakasz lapja
phColSeg	ld	(phCIX),ix
	ld	a,(pbCDst+1)
	ld	(phCh0),a
	ld	a,(pbCR0)
	ld	(phCa),a
	ld	b,a
	ld	a,(pbCN)
	add	a,b
	ld	(phCe),a
	ld	a,(phCh0)
	ld	c,a
	ld	a,0BBh
	sub	c			; sorok a gyuru vegeig
	ld	c,a
	ld	a,(pbCN)
	cp	c
	jr	c,phCs1
	ld	a,c
phCs1	ld	b,a
	ld	a,(phCa)
	add	a,b
	ld	(phCb),a
	ld	a,(phCh0)
	call	phCUpart
	ld	a,(phCb)
	ld	hl,phCe
	cp	(hl)
	jr	z,phCs2
	ld	(phCa),a		; a gyuru elejetol
	ld	a,(hl)
	ld	(phCb),a
	ld	a,80h
	call	phCUpart
	ld	a,(phCb)
	ld	hl,phCa
	sub	(hl)
	add	a,80h
	jr	phCs3
phCs2	ld	a,(phCh0)
	ld	hl,pbCN
	add	a,(hl)
	cp	0BBh
	jr	c,phCs3
	ld	a,80h
phCs3	ld	(pbCDst+1),a
	jp	pbCUE
; phCUpart: A = lap: a phCa..phCb-1 sorok; ha a lap 80h / 81h, azok a sorai a tukorbe is
phCUpart	ld	(phCh),a
	call	phCUr
	ld	a,(phCh)
	cp	82h
	ret	nc
	ld	c,a
	ld	a,82h
	sub	c
	ld	hl,phCa
	add	a,(hl)
	ld	hl,phCb
	cp	(hl)
	jr	c,phCp1
	ld	a,(hl)
phCp1	ld	b,a
	ld	a,(phCb)
	push	af
	ld	a,b
	ld	(phCb),a
	ld	a,(phCh)
	add	a,3Bh
	ld	(phCh),a
	call	phCUr
	pop	af
	ld	(phCb),a
	ret
; phCUr: a phCa..phCb-1 sorok a phCh lapon: belepes pbCU + phCa * 23, kilepes (ideiglenes ret) pbCU + phCb * 23;
;        az IX es a negy L-ertek minden hivas elott ujra (a par-mod +1-en hagyja)
phCUr	ld	a,(phCa)
	call	pbMul23
	ld	(pbCUjp+1),hl
	ld	a,(phCb)
	call	pbMul23
	ld	(phCUs),hl
	ld	a,(hl)
	ld	(phCUv),a
	ld	(hl),0C9h
	ld	ix,(phCIX)
	ld	a,(pbCDst)
	ld	c,a
	or	40h
	ld	b,a
	ld	a,c
	or	80h
	ld	d,a
	or	0C0h
	ld	e,a
	ld	a,(phCh)
	ld	h,a
	ld	l,c
	call	pbCUpr
	ld	hl,(phCUs)
	ld	a,(phCUv)
	ld	(hl),a
	ret
phCIX	dw	0
phCUs	dw	0
phCUv	db	0
phCa	db	0
phCb	db	0
phCe	db	0
phCh	db	0
phCh0	db	0

; -- PrisonBreak3.c 11451-11563. sor
; ---- tukor-utomasolas (HUD-mod): a primitivek vegen a 0. / 1. memoriasorba esett resz a 59. / 60. sorba
phTA	dw	0			; az elso irt byte cime
phRW	db	0			; szelesseg (byte)
phRH	db	0			; pontsorok
phRowE	ld	hl,(phTA)		; pbRowSeg vege: 4 pontsor
	ld	a,(phRW)
	ld	b,a
	ld	c,4
	jp	phMir
phTileE	ld	hl,(phTA)		; pbTileFull / gyors sprite vege: 8 byte x 32 pontsor
	ld	bc,0820h
	jp	phMir
phSprE	ld	de,(pbSX)		; maszkolt sprite vege
	ld	hl,(pbSY)
	call	pbScrAddr
	ld	bc,0820h
	jp	phMir
phRecR	ld	(phTA),hl		; pbRLine / pbRCol eleje: HL = cim, pbQW x pbQH
	ld	a,(pbQW)
	ld	(phRW),a
	ld	a,(pbQH)
	ld	(phRH),a
	ret
phRectE	ld	hl,(phTA)
	ld	a,(phRW)
	ld	b,a
	ld	a,(phRH)
	ld	c,a
; phMir: HL = az elso irt byte, B = szelesseg (1..64), C = pontsorok: a 80h / 81h lapra eso reszek a tukorbe (+3Bh);
;        a 64 byte-os memoriasor vegen a kovetkezo memoriasor elejen folytatodik (a gyuru vegen a 0.-ban)
phMir	ld	a,(phHud)
	or	a
	ret	z
	ld	a,c
	or	a
	ret	z
	ld	a,h			; gyors szures: a 82h..BAh lapokon belul marad -> nincs dolga
	cp	82h
	jr	c,phMi1
	ld	a,l
	rlca
	rlca
	and	3
	add	a,c
	add	a,7
	srl	a
	srl	a
	add	a,h
	cp	0BBh
	ret	c
phMi1	ld	a,h			; (gyorsitas) a 82h..B9h lapon a sor (a 64 byte-os vegen tovabb is) nem eri a tukrozott lapokat
	cp	82h
	jr	c,phMi1s
	cp	0BAh
	jr	c,phMi4b
phMi1s	push	bc
	ld	a,l
	and	3Fh
	ld	e,a
	ld	a,64
	sub	e
	cp	b
	jr	c,phMi2
	ld	a,b
phMi2	ld	d,a
	ld	a,h
	cp	82h
	call	c,phMcp
	ld	a,b
	sub	d
	jr	z,phMi4
	push	hl
	ld	e,a
	ld	a,l
	and	0C0h
	ld	l,a
	inc	h
	ld	a,h
	cp	0BBh
	jr	c,phMi3
	ld	h,80h
phMi3	ld	d,e
	ld	a,h
	cp	82h
	call	c,phMcp
	pop	hl
phMi4	pop	bc
phMi4b	ld	a,l
	add	a,64
	ld	l,a
	jr	nc,phMi5
	inc	h
	ld	a,h
	cp	0BBh
	jr	c,phMi5
	ld	h,80h
phMi5	dec	c
	jr	nz,phMi1
	ret
phMcp	push	hl			; D byte HL-tol a tukorbe (lap + 3Bh); HL, BC, DE marad
	push	de
	push	bc
	ld	c,d
	ld	b,0
	ld	e,l
	ld	a,h
	add	a,3Bh
	ld	d,a
	ldir
	pop	bc
	pop	de
	pop	hl
	ret
