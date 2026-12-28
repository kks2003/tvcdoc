; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; Megszakitas (kurzor-IT) befuzese, kepkocka-varakozas 50 / 25 kep/mp
; Forras: PrisonBreak3.c (v106), PB_HUD nelkuli (teljes kepernyos) epites. A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.

; -- PrisonBreak3.c 7336-7410. sor
; ---- pbHookIT: megszakitas-szamlalo a 0038h-s ugras ele lancolva (a rendszer / GameLib kezeloje utana
;      valtozatlanul fut; ha a 0038h-n nem JP van, nem kotunk be, ekkor 25 kep/mp = ket halt)
pbHookIT	di
	ld	a,(0038h)
	cp	0C3h
	jr	nz,pbHk9
	ld	hl,(0039h)
	ld	de,pbIT
	or	a
	sbc	hl,de
	jr	z,pbHk9			; mar be van kotve
	add	hl,de
	ld	(pbITJ+1),hl
	ld	hl,pbIT
	ld	(0039h),hl
	ld	a,1
	ld	(pbHooked),a
pbHk9	ei
	ret
; pbUnhookIT: az eredeti megszakitas-vektor vissza (a fajlbetoltes idejere)
pbUnhookIT	di
	ld	a,(pbHooked)
	or	a
	jr	z,pbUh9
	ld	hl,(pbITJ+1)
	ld	(0039h),hl
	xor	a
	ld	(pbHooked),a
pbUh9	ei
	ret
pbIT	push	af
	ld	a,(pbFrm)
	inc	a
	ld	(pbFrm),a
	ld	a,(pbSndPend)		; fuggo digi-inditas: itt, a kurzor-IT helyen
	or	a
	call	nz,pbSndIStart
	ld	a,(pbTnOn)		; (v60) targyfelvetel-hang: a hardveres hanggenerator kovetkezo lepese (50 Hz)
	or	a
	call	nz,pbTnStep
	call	pbMusTk			; (v64) zene a 256k++ kartya vSID-jen (ha szol)
	pop	af
pbITJ	jp	0			; SMC: az eredeti kezelo

; -- PrisonBreak3.c 7580-7773. sor
; ---- pbWaitA: kepkocka-varakozas. 50 kep/mp: a kovetkezo megszakitasig. 25 kep/mp: amig a szamlalo < 2.
;      Ha a kepkocka tulfutott (v50): a KOVETKEZO megszakitasig var - regen azonnal indult, a felkep kozepen,
;      es az a kepkocka a sugarhoz kepest rossz idoben irt (szemet a kep szelen, a foho "remegett").
pbWaitA	ld	a,(pbHooked)
	or	a
	jr	z,pbW0h
	ld	a,(qpb25)
	or	a
	jr	nz,pbW1
pbW5	ld	a,(pbFrm)		; 50 kep/mp: a kovetkezo megszakitasig (halt helyett: digi alatt a hang-IT is ebresztene;
	ld	b,a			; ha mar volt - tulfutott -, akkor az utana kovetkezoig)
pbW6	ld	a,(pbFrm)
	cp	b
	jr	z,pbW6
	call	pbSync
	xor	a
	ld	(pbFrm),a
	ret
pbW0h	ld	a,(qpb25)
	or	a
	jr	z,pbW50
pbW1	ld	hl,0FFFFh		; mar a varakozas elott letelt a ket felkep: tulfutott -> a kovetkezo megszakitasig
	ld	a,(pbFrm)
	cp	2
	jr	nc,pbWov
	inc	hl			; HL = 0: a tetlen ido szamlalasa (halt helyett; 45 T / kor)
pbW2	ld	a,(pbFrm)
	cp	2
	jr	nc,pbW3
	inc	hl
	jr	pbW2
pbWov	ld	b,a
pbWo1	ld	a,(pbFrm)
	cp	b
	jr	z,pbWo1		; (v56: tulfutas utan is igazitas - a tick utan a varakozas rovid, nem hangol)
pbW3	push	hl			; (HL = a tetlen korok: a T-szinthez)
	call	pbSync
	pop	hl
pbW3a	xor	a
	ld	(pbFrm),a
	ld	a,h			; terheles-szint (T): ket felkep = 125000 T = 2778 kor
	and	l
	inc	a
	ld	a,4
	jr	z,pbW4
	ld	b,0
	ld	de,-1111		; tetlen >= 40% -> 0
	call	pbWCmp
	ld	de,-694			; >= 25% -> 1
	call	pbWCmp
	ld	de,-278			; >= 10% -> 2
	call	pbWCmp
	ld	a,3
	jr	pbW4
pbWCmp	push	hl
	add	hl,de
	pop	hl
	jr	nc,pbWC1
	pop	de			; megvan: a hivo maradeka kimarad
	ld	a,b
	jr	pbW4
pbWC1	inc	b
	ret
pbW4	ld	(qpbTLv),a
	ret
pbW2h	halt
pbW50	halt
	ret
pbSync	ld	hl,pbSndOn
	ld	a,(hl)
	or	a
	ret	z
	dec	a			; (v60) 2 = a hang most indult - a kurzor-IT-ben, tehat ez a kepkocka mar a kephez
	jr	z,pbSy0			; igazodik: a szinkron kimarad (kulonben egy egesz felkepet varna, es a pbDgB is
	ld	(hl),a			; noveli), a kovetkezotol rendes (1)
	ret
pbSy0	di
	ld	a,(pbSndP5)		; hang-IT ki (a kimeneti szint marad)
	or	0Fh
	out	(5),a
	out	(7),a			; (v56) a kikapcsolas hamis jelzest adhat: a hang- es a kurzor-IT egy kozos jelen
					; van (hang-szamlalo 3. bitje VAGY kurzor), lefuto elre - ha a bit eppen 1 volt, a
					; tiltas maga "megszakitas": nyugtazzuk, kulonben a kurzor helyett ezt vartuk volna ki
	ld	a,3			; kurzor-IT be
	call	pbCurIT
	ld	c,59h
	ld	hl,0
pbSy1	in	a,(c)			; a kurzor-jelzesig (legfeljebb ~2 felkep)
	and	10h
	jr	z,pbSy2
	inc	hl
	ld	a,h
	cp	12
	jr	c,pbSy1
pbSy2	out	(7),a
	ld	a,23h
	call	pbCurIT
	ld	a,(pbSndP5)		; hang-IT vissza
	or	2Fh
	out	(5),a
	ei
	ld	a,h			; >= 512 kor (~20k T): a tick keson jott -> korabbi tick
	cp	2
	ret	c
	ld	hl,pbDgB
	ld	a,(hl)
	cp	6
	ret	nc
	inc	(hl)
	ret
