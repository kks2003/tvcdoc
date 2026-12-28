; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; A felkep-terv kiadasa es a CRTC-lanc inditasa
; Forras: PrisonBreak3.c (v106), PB_HUD (a kiadott jatek: HUD + 59 soros gyuru). A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.

; -- PrisonBreak3.c 8439-8442. sor
; ---- pbSetCrtc (PB_HUD): a kamera (qpbCamX / qpbCamY) terve a kovetkezo felkepre - kiadas (phPublish)
pbSetCrtc	call	phBuild
	call	phPublish
	jp	pbMusRun

; -- PrisonBreak3.c 8443-8491. sor
; ---- phPublish: HL = terv -> kiadva. PB_PUBWAIT (v99): ha a felkep vegi IT mar atvette a regit (phHDone), az uj
;      csak a kovetkezo felkep vegen ervenyes (azonnali atvetelnel a P1 keret mar indulhatott: elveszett P1-IT).
;      Nelkule (v98): a kesoi kiadas azonnal atveve (50 kep/mp-nel a 47. sori utem utan a kepkocka munkaja a 55. /
;      59. sori felkep-veg utan is ide erhet): kezdocim, az elso lepes; ha a hang-IT szol, a kovetkezonel kiter
phPublish	di
	ld	(phPub),hl
	ld	a,(phHDone)		; kesoi kiadas: csak phPub (a kovetkezo felkep vege veszi at); a phLastPub marad a futo
	or	a			; terv mode (a kovetkezo terv F0-ja ehhez kell: ha a mostanit felulirja, a futo utan jon)
	jr	nz,phPb9
	ld	a,(phBMode)
	ld	(phLastPub),a
phPb9	ei
	ret

; -- PrisonBreak3.c 8493-8552. sor
; ---- phBoot: (di) a lanc indul: egy teljes keret (R4 77, R5 2, R6 60, R7 66), a mostani kamera teljes kepes, F0-val
;      indulo terve; az F0 a kovetkezo keret 0. soraban jon. A hivo utana kiadja a valodi tervet (phHookPub).
phBoot	ld	a,(pbSndP5)
	or	0Fh
	out	(5),a
	xor	a
	ld	(pbSndOn),a
	ld	(phK),a
	ld	(phHDone),a
	ld	(phBMode),a
	inc	a
	ld	(phLastPub),a
	call	phBuildB
	ld	(phCur),hl
	ld	(phPub),hl
	push	hl
	ld	hl,phCrtcF
	ld	b,4
phBo1	ld	a,(hl)
	out	(70h),a
	inc	hl
	ld	a,(hl)
	out	(71h),a
	inc	hl
	djnz	phBo1
	pop	hl
	push	hl
	ld	de,PL_START
	add	hl,de
	ld	a,12
	out	(70h),a
	inc	hl
	ld	a,(hl)
	out	(71h),a
	ld	a,13
	out	(70h),a
	dec	hl
	ld	a,(hl)
	out	(71h),a
	pop	hl
	ld	de,PL_STEP
	add	hl,de
	ld	(phStep),hl
	call	phCurW
	ld	hl,(phVec)
	ld	(0039h),hl
	xor	a
	ld	(phLastPub),a
	out	(7),a
	ret
phCrtcF	db	4,77,5,2,6,60,7,66
; phHookPub: (di) inditas + a valodi terv kiadasa (a mostani modban)
phHookPub	call	phBoot
	ld	a,(phHud)
	ld	(phBMode),a
	call	phBuildB
	ld	(phPub),hl
	ld	a,(phBMode)
	ld	(phLastPub),a
	ret
