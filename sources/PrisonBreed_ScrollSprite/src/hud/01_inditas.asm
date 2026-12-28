; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; Inditas: CRTC, 16 szinu mod, lapozas, megszakitas-vektor (GameLib nelkul)
; Forras: PrisonBreak3.c (v106), PB_HUD (a kiadott jatek: HUD + 59 soros gyuru). A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.

; -- PrisonBreak3.c 9545-9587. sor
; pbMainI: (v96, a main hivja, egyszer) amit a GameLib inditasa csinalt: CRTC (64 x 240, kurzor-IT a 0EFFh-n), 16 szinu mod,
;          lapozas (U2 = kepmemoria), torles, a 0038h-s megszakitas (pbUIT); utana a motor inditasa es a digi hangbank
pbMainI	halt
	di
	ld	hl,pbMiC
	ld	b,6
pbMz4	ld	a,(hl)
	out	(70h),a
	inc	hl
	ld	a,(hl)
	out	(71h),a
	inc	hl
	djnz	pbMz4
	ei
	ld	a,(0B13h)
	and	0C0h
	or	2
	ld	(0B13h),a
	out	(6),a
	ld	a,90h
	ld	(3),a
	out	(2),a
	ld	hl,8000h
	ld	de,8001h
	ld	bc,15359
	ld	(hl),0
	ldir
	di
	ld	a,0C3h
	ld	(0038h),a
	ld	hl,pbUIT
	ld	(0039h),hl
	ei
	call	pbInitA
	call	pbHookIT
	call	pbUnhookIT		; digi hangbank: a lemezrol (OS) a pufferbe, onnan az U2-be
	ld	hl,pbSNm
	ld	bc,6144
	call	pbLdB
	call	pbHookIT
	jp	pbSndInitA
pbMiC	db	1,64,2,75,6,60,7,66,14,0Eh,15,0FFh
pbSNm	db	9,"pbsfx.bin"		; digi hangbank (sfx/make_sfx.py)
