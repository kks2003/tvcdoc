; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; Teljes ujrarajzolas (kamera a jatekoshoz, CRTC, 64 karaktersor, sprite)
; Forras: PrisonBreak3.c (v106), PB_HUD nelkuli (teljes kepernyos) epites. A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.

; -- PrisonBreak3.c 4036-4072. sor
; ---- pbRecamA: kamera a jatekoshoz, CRTC, teljes kep, sprite
pbRecamA
pbRecamB	call	pbCamTgt
	ld	hl,(pbTgtX)
	ld	(qpbCamX),hl
	ld	hl,(pbTgtY)
	ld	(qpbCamY),hl
	call	pbSetCrtc
	call	pbDrawAll
	; sprite kirajzolasa
	ld	hl,(qpbPX)
	ld	(pbOldX),hl
	ld	hl,(qpbPY)
	ld	(pbOldY),hl
	ld	hl,0
	ld	(pbOldSrc),hl
	xor	a
	ld	(qpbMoved),a
	ld	(qpbMoved+1),a
	call	pbSprUpd
	jp	pbGUndraw
