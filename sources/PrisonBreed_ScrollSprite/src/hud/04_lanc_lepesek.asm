; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; A lanc lepesei (F0, P1, P2, T, H, V): CRTC-keretek egy felkepen belul
; Forras: PrisonBreak3.c (v106), PB_HUD (a kiadott jatek: HUD + 59 soros gyuru). A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.
; A hang-IT (digi) resz (phSnd, phDigK) kimaradt; a lepesek kozti hang-IT szamlalas nyomai bent vannak.

; -- PrisonBreak3.c 10938-10962. sor
; ---- phNx: phK = a mostani lepes k-ja, phStep a kovetkezore, annak kurzora (R14/R15) es kezeloje (phVec)
phNx	ld	hl,(phStep)
	ld	de,4
	add	hl,de
	ld	a,(hl)
	ld	(phK),a
	inc	hl
	ld	(phStep),hl
phCurW	ld	e,(hl)			; HL = lepes: kurzor, kezelo
	inc	hl
	ld	d,(hl)
	inc	hl
	ld	a,14
	out	(70h),a
	ld	a,d
	out	(71h),a
	ld	a,15
	out	(70h),a
	ld	a,e
	out	(71h),a
	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	ld	(phVec),de
	ret

; -- PrisonBreak3.c 10984-10998. sor
; ---- phVecE: (a lepes-kezelok vege) vektor: hang szol -> phSnd, kulonben a kovetkezo lepes
phVecE	ld	de,(phVec)
	ld	a,(pbSndOn)
	or	a
	jr	z,phVe1
	ld	a,(phK)
	or	a
	jr	z,phVe1
	ld	de,phSnd
phVe1	ld	(0039h),de
	pop	de
	pop	hl
	pop	af
	ei
	ret

; -- PrisonBreak3.c 11000-11025. sor
; ---- F0: a teljes kep kerete (a 0. soraban; csak a HUD utani elso felkepen es inditaskor)
phF0	push	af
	push	hl
	push	de
	out	(7),a
	xor	a
	ld	(phHDone),a
	ld	a,4
	out	(70h),a
	ld	a,77
	out	(71h),a
	call	phNx
	call	phDigK
	ld	a,5
	out	(70h),a
	ld	a,2
	out	(71h),a
	ld	a,6
	out	(70h),a
	ld	a,60
	out	(71h),a
	ld	a,7
	out	(70h),a
	ld	a,66
	out	(71h),a
	jp	phVecE

; -- PrisonBreak3.c 11026-11067. sor
; ---- P1: a jatekter elso kerete (a 0. soraban): R4 = P1 - 1 elsonek (P1 = 2-nel a hatarido ~800 T), R5 0, R6 R7 127,
;      a kovetkezo keret (P2 / HUD) kezdocime
phP1	push	af
	push	hl
	push	de
	out	(7),a
	xor	a
	ld	(phHDone),a
	ld	hl,(phCur)
	inc	hl
	ld	a,4
	out	(70h),a
	ld	a,(hl)
	dec	a
	out	(71h),a
	call	phNx
	call	phDigK
	ld	a,5
	out	(70h),a
	xor	a
	out	(71h),a
	ld	a,6
	out	(70h),a
	ld	a,127
	out	(71h),a
	ld	a,7
	out	(70h),a
	ld	a,127
	out	(71h),a
	ld	hl,(phCur)
	ld	de,PL_NEXT+1
	add	hl,de
	ld	a,12
	out	(70h),a
	ld	a,(hl)
	out	(71h),a
	ld	a,13
	out	(70h),a
	dec	hl
	ld	a,(hl)
	out	(71h),a
	jp	phVecE

; -- PrisonBreak3.c 11068-11107. sor
; ---- P2: a gyuru elejetol (a 0. soraban): R4 = P2 - 1 elsonek (a P1 R4-evel indul); utana a HUD (0F40h).
;      P2T: az utem is ide esik
phP2T	push	af
	push	hl
	push	de
	out	(7),a
	ld	a,1
	jr	phP2b
phP2	push	af
	push	hl
	push	de
	out	(7),a
	xor	a
phP2b	ld	(phTkP),a
	ld	hl,(phCur)
	inc	hl
	inc	hl
	ld	a,4
	out	(70h),a
	ld	a,(hl)
	dec	a
	out	(71h),a
	call	phNx
	ld	a,(phTkP)
	or	a
	call	nz,phTkA
	call	phDigK
	ld	a,12
	out	(70h),a
	ld	a,0Fh
	out	(71h),a
	ld	a,13
	out	(70h),a
	ld	a,40h
	out	(71h),a
	ld	a,(phTkP)
	or	a
	jp	z,phVecE
	jr	phTkB
phTkP	db	0

; -- PrisonBreak3.c 11108-11165. sor
; ---- T: utem (a jatekban itt indul a kepkocka munkaja): kepkocka-szamlalo; a lassu resz (hardveres hang, kartyas
;      zene, a digi kor toltese) mar ei mellett (a kovetkezo lanc-IT akar 800 T mulva johet)
phTk	push	af
	push	hl
	push	de
	out	(7),a
	xor	a
	ld	(phHDone),a
	call	phNx
	call	phTkA
	call	phDigK
phTkB	ld	de,(phVec)
	ld	a,(pbSndOn)
	or	a
	jr	z,phTk1
	ld	a,(phK)
	or	a
	jr	z,phTk1
	ld	de,phSnd
phTk1	ld	(0039h),de
	exx
	ld	a,l
	exx
	ld	(phDgR),a
	push	bc
	ei
	ld	a,(pbTnOn)
	or	a
	call	nz,pbTnStep
	call	pbMusTk
	call	phDgFill
	pop	bc
	pop	de
	pop	hl
	pop	af
	ret
; phTkA: (di) kepkocka-szamlalo; a digi vege: ha a forras elfogyott es az olvaso tulment rajta, a digi le
phTkA	ld	hl,pbFrm
	inc	(hl)
	ld	a,(pbSndOn)
	or	a
	ret	z
	ld	a,(pbSndFin)
	or	a
	ret	z
	exx
	ld	a,l
	exx
	ld	hl,phDgEnd
	sub	(hl)
	cp	128
	ret	nc
	xor	a
	ld	(pbSndOn),a
	ld	(pbSndCur),a
	ld	a,22h			; a csend szintje (16 szinu mod)
	out	(6),a
	ret

; -- PrisonBreak3.c 11166-11190. sor
; ---- H: a HUD-keret (a 0. soraban): R4 = 22 elsonek (a HUD-keret az elozo keret R4-evel indul), R5 2, R6 3, R7 11
;      (VSYNC a 66. sorban, mint a teljes kepen)
phH	push	af
	push	hl
	push	de
	out	(7),a
	ld	a,4
	out	(70h),a
	ld	a,22
	out	(71h),a
	ld	de,PL_KH
	call	phLatch
	ld	a,5
	out	(70h),a
	ld	a,2
	out	(71h),a
	ld	a,6
	out	(70h),a
	ld	a,3
	out	(71h),a
	ld	a,7
	out	(70h),a
	ld	a,11
	out	(71h),a
	jr	phEnd

; -- PrisonBreak3.c 11191-11226. sor
; ---- V: a teljes kep utolso latszo sora (59.)
phV	push	af
	push	hl
	push	de
	out	(7),a
	ld	de,PL_KF
	call	phLatch
phEnd	ld	hl,(phCur)		; a kovetkezo felkep kezdocime es elso lepese
	ld	de,PL_START
	add	hl,de
	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	inc	hl
	ld	a,12
	out	(70h),a
	ld	a,d
	out	(71h),a
	ld	a,13
	out	(70h),a
	ld	a,e
	out	(71h),a
	ld	de,PL_STEP-PL_START-2
	add	hl,de
	ld	(phStep),hl
	call	phCurW
	ld	a,1
	ld	(phHDone),a
	jp	phVecE
; phLatch: a kiadott terv atvetele; DE = PL_KH / PL_KF: a hang-IT-ek szama az uj terv elso lepeseig -> digi
phLatch	ld	hl,(phPub)
	ld	(phCur),hl
	add	hl,de
	ld	a,(hl)
	ld	(phK),a
	jp	phDigK
