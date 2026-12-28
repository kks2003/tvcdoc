; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; Kamera, CRTC kezdocim + kurzor-IT, vilag -> videocim
; Forras: PrisonBreak3.c (v106), PB_HUD nelkuli (teljes kepernyos) epites. A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.

; -- PrisonBreak3.c 5151-5202. sor
; ---- pbCamTgt: kamera cel a jatekosbol -> pbTgtX (0..pbCXMax), pbTgtY (0..pbCYMax)
pbCamTgt	ld	a,(qpbCenter)
	or	a
	jr	z,pbCTc
	ld	hl,(qpbPX)		; kozepen: nincs korlat (a palyan kivul fal latszik)
	ld	bc,0FFE4h
	add	hl,bc
	ld	(pbTgtX),hl
	ld	hl,(qpbPY)
	srl	h
	rr	l
	srl	h
	rr	l
phVA
	ld	bc,0FFE6h
	add	hl,bc
	ld	(pbTgtY),hl
	ret
pbCTc	ld	hl,(qpbPX)
	ld	bc,28
	or	a
	sbc	hl,bc
	jr	nc,pbCT1
	ld	hl,0
pbCT1	ld	de,(pbCXMax)
	push	hl
	or	a
	sbc	hl,de
	pop	hl
	jr	c,pbCT3
	ex	de,hl
pbCT3	ld	(pbTgtX),hl
	ld	hl,(qpbPY)
	srl	h
	rr	l
	srl	h
	rr	l
phV8
	ld	bc,26
	or	a
	sbc	hl,bc
	jr	nc,pbCT4
	ld	hl,0
pbCT4	ld	de,(pbCYMax)
	push	hl
	or	a
	sbc	hl,de
	pop	hl
	jr	c,pbCT6
	ex	de,hl
pbCT6	ld	(pbTgtY),hl
	ret

; -- PrisonBreak3.c 5204-5267. sor
; ---- pbSetCrtc: R12/R13 = (pbCamY*64 + pbCamX) & 0FFFh, R14/R15 (kurzor = IT) = kezdocim + 0BFFh
pbSetCrtc	ld	hl,(qpbCamY)
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	add	hl,hl
	ld	de,(qpbCamX)
	add	hl,de
	ld	a,h
	and	0Fh
	ld	h,a
	; a TVC megszakitas a CRTC kurzorjelebol jon (GameLib: kurzor = 0EFFh = a kep utolso
	; karaktere, ha a kezdocim 0). A kurzort a kezdocimmel egyutt toljuk, kulonben 0F00h feletti
	; kezdocimnel a kurzor nem latszik, nincs megszakitas, es a halt orokre var.
	; A 47. karaktersor vegere tesszuk (0BFFh): a megszakitas 48 sorral (~9600 T) a kep vege elott
	; jon, ennyivel tobb ido marad a kovetkezo kep elejeig (a motor ilyenkor csak a regi kep mar
	; kirajzolt reszeit irja).
	; 25 kep/mp: a 16. karaktersor vegere (043Fh), igy a munka ~2/3 kepnyivel korabban indul. Kepkockan
	; belul (pbCurDefer) a kurzort csak a sprite utan irjuk ki: elore gorgeteskor az uj kurzor a regi
	; kepen a sugar elott lenne, es ugyanabban a kepben meg egy megszakitast adna (elrontana a
	; 25 kep/mp-es szamlalast).
	push	hl
	ld	de,0BFFh
	ld	a,(qpb25)
	or	a
	jr	z,pbSC1
	ld	de,043Fh
pbSC1	ld	a,(pbSndOn)		; (v55) hang alatt a megszakitas pbSndLead karaktersorral feljebb: a kepkocka
	or	a			; korabban indul (a hang-IT ~7% idot vesz el, a gepen igy elveszett a sugarverseny)
	jr	z,pbSC1b
	ld	a,e
	sub	pbSndLead*64
	ld	e,a
	jr	nc,pbSC1b
	dec	d
pbSC1b	add	hl,de
	ld	a,(pbCurDefer)
	or	a
	jr	z,pbSC2
	push	hl			; (v65) az uj kurzor a regi elott (felfele / balra): azonnal - halasztva a kovetkezo
	ld	de,(pbCurLast)		; kep 67. sora utan a regi (lejjebb levo) es az uj hely kozott a sugar mogott maradt
	or	a			; (elveszett megszakitas, 3 felkepes kepkocka); az azonnali iras itt (a 67. sor utan,
	sbc	hl,de			; a regi kepen) mar a sugar mogott van, a kovetkezo kepben a helyen
	pop	hl
	jr	c,pbSC2
	ld	(pbCurV),hl
	ld	a,1
	ld	(pbCurPend),a
	jr	pbSC3
pbSC2	call	pbCurOut
pbSC3	pop	hl
	ld	a,12
	out	(112),a
	ld	a,h
	out	(113),a
	ld	a,13
	out	(112),a
	ld	a,l
	out	(113),a
	jp	pbMusRun		; (v65) a halasztott zene-tick mar itt (gorgeteskor a sprite csak a sorok / oszlopok
					; utan jon, addigra gyakran a kovetkezo megszakitas is eljott: ket tick egyszerre)

; -- PrisonBreak3.c 5271-5281. sor
; ---- pbCurOut: HL -> CRTC R14/R15 (kurzor = a megszakitas helye)
pbCurOut	ld	(pbCurLast),hl		; (v65) az utoljara kiirt kurzor (pbSetCrtc: halasszuk-e)
	ld	a,14
	out	(112),a
	ld	a,h
	out	(113),a
	ld	a,15
	out	(112),a
	ld	a,l
	out	(113),a
	ret

; -- PrisonBreak3.c 5284-5320. sor
; ---- pbScrAddr: be DE = wx (byte), HL = wl (sor) ; ki HL = videocim ; rontja A,BC
pbScrAddr	ld	a,l
	and	3
	rrca
	rrca
	ld	b,a
	ld	a,e
	and	3Fh
	or	b
	ld	c,a
	srl	h
	rr	l
	srl	h
	rr	l
	ld	a,e
	rlca
	rlca
	and	3
	ld	b,a
	ld	a,d
	add	a,a
	add	a,a
	or	b
phSA
	add	a,l
	and	3Fh
	or	80h
	ld	h,a
	ld	l,c
	ret

; -- PrisonBreak3.c 5138-5149. sor
pbShr5	srl	h
	rr	l
	srl	h
	rr	l
pbShr3	srl	h
	rr	l
	srl	h
	rr	l
	srl	h
	rr	l
	ld	a,l
	ret
