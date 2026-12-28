; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; A kovetkezo felkep terve (lepesek: kurzor-IT helye, kezelo)
; Forras: PrisonBreak3.c (v106), PB_HUD (a kiadott jatek: HUD + 59 soros gyuru). A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.

; -- PrisonBreak3.c 9024-9030. sor
; ---- phWdog: (pbWaitA) ~3 felkepig nem jott utem: a lanc ujraindul
phWdog	di
	call	phHookPub
	ei
	ld	hl,phWd
	inc	(hl)
	ret

; -- PrisonBreak3.c 9032-9335. sor
; ---- phBuild: a kovetkezo felkep terve (qpbCamX / qpbCamY, phHud, qpb25, digi) egy szabad pufferbe -> HL (IX marad).
;      A lepesek sor szerint (phEmit): kurzor (a sor 63. karaktere), kezelo, k (hang-IT-ek a kovetkezo lepesig).
phBuild	ld	a,(phHud)
	ld	(phBMode),a
phBuildB	push	ix
	ld	hl,phPlans		; szabad: se nem a futo, se nem a kiadott
	ld	b,3
phBf1	ld	de,(phCur)
	or	a
	sbc	hl,de
	add	hl,de
	jr	z,phBf2
	ld	de,(phPub)
	or	a
	sbc	hl,de
	add	hl,de
	jr	nz,phBf3
phBf2	ld	de,PLLEN
	add	hl,de
	djnz	phBf1
phBf3	push	hl
	pop	ix
	ld	de,PL_STEP
	add	hl,de
	ld	(phBW),hl
	ld	a,0FFh
	ld	(phBRi),a
	ld	a,(phBMode)
	ld	(ix+PL_MODE),a
	ld	hl,(qpbCamX)
	ld	a,l
	and	63
	ld	(phBCx),a
	ld	a,l
	rlca
	rlca
	and	3
	ld	c,a
	ld	a,h
	add	a,a
	add	a,a
	or	c			; q = camX >> 6
	ld	hl,(qpbCamY)
	ld	e,a			; HL = camY + q, elojelesen (kozepen-modban a kamera a palyan kivul is lehet)
	add	a,a
	sbc	a,a
	ld	d,a
	add	hl,de
	ld	a,(qpb25)		; utem: 47. / 16. sor; (v55) digi alatt pbSndLead sorral korabban; HUD-ban 21. / 6. sor
	or	a			; (phVB / phVC: a sprite es a szelso oszlopok a sugarverseny ablakaban - HUD_TERV.md 13. 9.)
phVB
	ld	a,16
	jr	nz,phBt1
phVC
	ld	a,47
phBt1	ld	b,a
	ld	a,(pbSndOn)
	or	a
	ld	a,b
	jr	z,phBt2
	sub	pbSndLead
phBt2	ld	(phBT),a
	ld	a,(phBMode)
	or	a
	jp	z,phBFull
	push	hl			; ---- HUD: B = (camY + q) mod 59 (elojeles: negativnal +59-ek)
	ld	de,PH_NRING
	bit	7,h
	jr	z,phBm0
phBmn	add	hl,de
	bit	7,h
	jr	nz,phBmn
	jr	phBm2
phBm0	ld	de,0FFC5h
phBm1	add	hl,de
	jr	c,phBm1
	ld	de,PH_NRING
	add	hl,de
phBm2	pop	de
	ld	a,l
	ld	(phBB),a
	or	a
	sbc	hl,de
	ld	(phR0n),hl		; B - (camY + q): a pbScrAddr HUD-valtozatanak
	ld	l,a
	ld	h,0
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	ld	a,(phBCx)
	or	l
	ld	l,a
	ld	(phBS1),hl		; S1 = B * 64 + cx
	ld	(ix+PL_START),l
	ld	(ix+PL_START+1),h
	ld	a,(phBB)		; P1: B <= 5: 55 (B = 5: a 2. tukorsorig), 6..57: 59 - B, 58: 2 (nyujtva)
	cp	6
	ld	b,PH_VISH
	jr	c,phBp1
	cp	PH_NRING-1
	ld	b,2
	jr	z,phBp1
	ld	b,a
	ld	a,PH_NRING
	sub	b
	ld	b,a
phBp1	ld	(ix+PL_P1),b
	ld	a,PH_VISH
	sub	b
	ld	(ix+PL_P2),a
	ld	c,a
	ld	a,(phBCx)
	ld	l,a
	ld	h,0
	ld	a,(phBB)
	cp	PH_NRING-1
	jr	nz,phBs2
	ld	a,l			; B = 58: a P2 az 1. gyurusortol
	add	a,64
	ld	l,a
phBs2	ld	(phBS2),hl
	ld	a,c
	or	a
	jr	nz,phBnx
	ld	hl,0F40h
phBnx	ld	(ix+PL_NEXT),l
	ld	(ix+PL_NEXT+1),h
	xor	a			; P1 a 0. sorban
	ld	de,phP1
	call	phEmit
	ld	a,(ix+PL_P2)
	or	a
	jr	z,phBtk			; nincs vagas: utem, H
	ld	a,(phBT)
	cp	(ix+PL_P1)
	jr	z,phBeq
	jr	c,phBtk2
	ld	a,(ix+PL_P1)		; T > P1: P2, utem
	ld	de,phP2
	call	phEmit
phBtk	ld	a,(phBT)
	ld	de,phTk
	call	phEmit
	jr	phBhh
phBtk2	ld	de,phTk			; T < P1: utem, P2
	call	phEmit
	ld	a,(ix+PL_P1)
	ld	de,phP2
	call	phEmit
	jr	phBhh
phBeq	ld	de,phP2T		; T = P1: a P2 kezeloje az utem is
	call	phEmit
phBhh	ld	a,PH_VISH
	ld	de,phH
	jr	phBEnd
phBFull	ld	a,l			; ---- teljes kep: Sf = ((camY + q) & 63) * 64 + cx (12 bit)
	and	63
	ld	l,a
	ld	h,0
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	ld	a,(phBCx)
	or	l
	ld	l,a
	ld	(phBS1),hl
	ld	(ix+PL_START),l
	ld	(ix+PL_START+1),h
	ld	a,(phLastPub)		; F0 csak a HUD utani elso felkepen (utana az elso lepes az utem: a kovetkezo felkep
	or	a			; 0. soranak kurzora a 0FFFh-n atfordulo kezdocimnel a mostani keret nem latszo
	jr	z,phBf0			; soraiba eshetne - a valodi 6845 ott is elsuthet)
	xor	a
	ld	de,phF0
	call	phEmit
phBf0	ld	a,(phBT)
	ld	de,phTk
	call	phEmit
	ld	a,59
	ld	de,phV
phBEnd	call	phEmit
	push	ix
	pop	hl
	pop	ix
	ret
; phEmit: A = sor, DE = kezelo: uj lepes a phBW-re (kurzor, kezelo, k = 0); az elozo lepes k-ja = kRows(sor - elozo);
;         az elso lepesnel a terv KH / KF-je (a felkep vegi IT-tol idaig)
phEmit	push	de
	ld	c,a
	ld	a,(phBRi)
	ld	b,a			; B = az elozo sor (FFh: ez az elso)
	ld	a,c
	ld	(phBRi),a
	ld	a,b
	cp	0FFh
	jr	nz,phEm1
	ld	a,c
	call	phKin
	jr	phEm2
phEm1	ld	a,c
	sub	b
	call	phKr
	ld	hl,(phBW)
	dec	hl
	ld	(hl),a
phEm2	call	phBMA
	ex	de,hl
	ld	hl,(phBW)
	ld	(hl),e
	inc	hl
	ld	(hl),d
	inc	hl
	pop	de
	ld	(hl),e
	inc	hl
	ld	(hl),d
	inc	hl
	ld	(hl),0
	inc	hl
	ld	(phBW),hl
	ret
; phBMA: (phBRi) sor -> HL = a sor 63. karakterenek MA-ja (a kurzor; 14 bites, nem maszkolt)
phBMA	ld	a,(phBMode)
	or	a
	ld	a,(phBRi)
	ld	de,(phBS1)
	jr	z,phBMm
	cp	PH_VISH
	jr	nz,phBMp
	ld	hl,0F7Fh
	ret
phBMp	cp	(ix+PL_P1)
	jr	c,phBMm
	sub	(ix+PL_P1)
	ld	de,(phBS2)
phBMm	ld	l,a
	ld	h,0
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,de
	ld	de,63
	add	hl,de
	ret
; phKin: A = az elso lepes sora -> PL_KH / PL_KF: hang-IT-ek a felkep vegi IT-tol (H: 94, V: 78 pontsor a 0. sorig)
phKin	add	a,a
	add	a,a
	ld	c,a
	ld	b,0
	ld	hl,94
	add	hl,bc
	call	phKl
	ld	(ix+PL_KH),a
	ld	hl,78
	add	hl,bc
	call	phKl
	ld	(ix+PL_KF),a
	ret
; phKl: HL = pontsor -> x = pontsor * 5 - 44 (< 0: 0); A = (x - x >> 5) >> 5 = max(0, (pontsor * 200 - 1730) / 1321)
;       (a lanc-IT jeletol a hangszamlalo nullazasaig <= 450 T; az utolso hang-IT >= egy 1321 T-s periodussal a lanc-IT elott:
;       a valodi gep hangszamlalojanak lassubb periodusara is marad tartalek)
phKl	push	bc
	ld	e,l
	ld	d,h
	add	hl,hl
	add	hl,hl
	add	hl,de
	ld	de,-44
	add	hl,de
	pop	bc
	jr	nc,phK0
	call	phKs			; A = x >> 5 (<= 47)
	ld	e,a
	ld	d,0
	sbc	hl,de			; (a phKs or-ja utan C = 0)
phKs	ld	a,l			; A = HL >> 5
	rlca
	rlca
	rlca
	and	7
	ld	e,a
	ld	a,h
	add	a,a
	add	a,a
	add	a,a
	or	e
	ret
phK0	xor	a
	ret
; phKr: A = karaktersor-tavolsag (4 pontsor) -> phKl
phKr	ld	l,a
	ld	h,0
	add	hl,hl
	add	hl,hl
	jr	phKl
