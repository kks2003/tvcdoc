; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; A kepkocka: mozgas, kamera, gorgetes sorrendje (sugarverseny), sprite
; Forras: PrisonBreak3.c (v106), PB_HUD nelkuli (teljes kepernyos) epites. A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.
; A jatek-rutinok (pbTryCard, pbAssist, pbPick, pbGuardsA, pbGMarkRow/Col, pbSndFrame ...) hivasai
; bent maradtak, de a rutinok nincsenek a kivonatban.

; -- PrisonBreak3.c 4143-4487. sor
; ================= PbFrame =================
pbFrameA	call	pbFrameB		; mozgas, gorgetes, sprite
	call	pbExMark		; a kepen levo cellak bejartnak jelolese (terkep)
	call	pbDoorTk		; nyilo ajto animacioja
	xor	a
	ld	(pbCurDefer),a
	ld	a,(qpbFire)		; loves: a megvilagitott foho a kovetkezo kepkocka sprite-jahoz (itt mar
	or	a			; nincs sugarverseny - a kepkocka elejen kesleltetne a gorgetest)
	call	nz,pbLitStart
	call	pbGuardsA		; utana az orok (a sugarverseny szempontjabol mar mindegy)
	jp	pbSndFrame		; vegul a kepkocka hangkerese + a digi gyuru toltese
pbFrameB	xor	a
	ld	(pbHMov),a
	ld	a,15			; becsult koltseg (ezer T): alap (C, megszakitas, jatekos- es or-logika)
	ld	(pbCost),a
	ld	a,(qpbBudget)		; 25 kep/mp: ket megszakitasnyi ido -> lepes 2 byte / 8 sor, orok fele annyi
	ld	b,a			; kepkockankent lepnek, a keret 40-nel nagyobb (ket kep 125k T; a becsles alulbecsul, tartalek a C-re)
	ld	a,(qpb25)
	or	a
	ld	hl,0401h		; L = vizszintes, H = fuggoleges lepes
	ld	de,PB_GCHASE*256+PB_GPATROL	; E = jaror, D = uldozo idozito
	jp	z,pbFS0
	ld	hl,0802h
	ld	de,PB_GCHA25*256+PB_GPAT25
	ld	a,b
	add	a,40
	ld	b,a
pbFS0	ld	(pbStpX),hl
	ld	(pbGPatV),de
	ld	a,b
	ld	(pbBudEff),a
	ld	a,(qpb25)
	ld	(pbCurDefer),a
	ld	a,(pbFlashT)		; torkolattuz: lejar / ujraindul
	or	a
	jr	z,pbFS1
	dec	a
	ld	(pbFlashT),a
pbFS1
	ld	hl,(qpbPX)
	ld	(pbPrevX),hl
	ld	hl,(qpbPY)
	ld	(pbPrevY),hl
	xor	a
	ld	(qpbMoved),a
	ld	(qpbMoved+1),a
	ld	(qpbLastPick),a
	ld	(qpbLastPick+1),a
	ld	hl,(qpbPX)
	ld	(pbNX),hl
	ld	hl,(qpbPY)
	ld	(pbNY),hl
	ld	a,(qpbDir)
	or	a
	jp	z,pbFCam0
	cp	5
	jp	nc,pbFDiag
	call	pbTryCard
	jp	z,pbFDo
	call	pbAssist		; fal: bekanyarodas-segites
	jp	nz,pbFCam0
	jp	pbFDo
pbFDiag	sub	5			; atlosan: 25 kep/mp-nel a ket osszetevo ugyanabban a kepkockaban (falnal a
	add	a,a			; masik menten csuszik); 50 kep/mp-nel kepkockankent felvaltva (a ket
	ld	e,a			; iranyu gorgetes egyutt nem fer bele egy kepkockaba)
	ld	d,0
	ld	hl,pbDiagTab
	add	hl,de
	ld	b,(hl)			; B = vizszintes, C = fuggoleges osszetevo
	inc	hl
	ld	c,(hl)
	ld	a,b			; mindket modban egy kepkockaban mindket iranyba egyet (1 byte + 4 sor)
	ld	(pbDiag2),a
	ld	a,c
	ld	(pbDiag3),a
pbFDB	ld	hl,0401h		; 25 kep/mp: mindket osszetevo, tengelyenkent fel lepessel (1 byte, 4 sor:
	ld	(pbStpX),hl		; atlosan ugyanaz a sebesseg, mint 50 kep/mp-nel; 1 oszlop + 1 sor rajzolas)
	ld	a,(pbDiag2)
	call	pbTryCard
	call	z,pbFCommit
	ld	a,(pbDiag3)
	call	pbTryCard
	jp	nz,pbFDB2
	call	pbFCommit		; a pbFree csempei (pbPick) a vegso dobozei
	jp	pbFCam
pbFDB2	ld	a,(qpbMoved)
	or	a
	jp	z,pbFCam
	ld	hl,(qpbPX)		; csak a vizszintes sikerult: a vegso doboz csempei kellenek (pbPick)
	ld	(pbNX),hl
	ld	hl,(qpbPY)
	ld	(pbNY),hl
	call	pbFree
	jp	pbFCam
pbFCommit	ld	hl,(pbNX)
	ld	(qpbPX),hl
	ld	hl,(pbNY)
	ld	(qpbPY),hl
	ld	a,1
	ld	(qpbMoved),a
	ret
pbFCam0	jp	pbFCam
pbFDo	ld	hl,(pbNX)
	ld	(qpbPX),hl
	ld	hl,(pbNY)
	ld	(qpbPY),hl
	ld	a,1
	ld	(qpbMoved),a
pbFCam	call	pbCamTgt
pbFCamN					; (v83) a halal utani visszagordules ide lep (sajat celponttal)
	; A kepernyon 4 rejtett karaktersor van: a camY-2., camY-1., camY+60. es camY+61. sort mindig
	; keszen tartjuk (a 64 soros gyuru tele van), igy fuggoleges gorgeteskor (1 vagy 2 sor) csak
	; rejtett sort kell rajzolni. Vizszintesen nincs rejtett oszlop: az uj oszlop(ok) (64 sor) minden
	; sorat abban az idoablakban kell megirni, amikor a sugar a regi kepen mar tulment rajta, de az uj
	; kepen meg nem ert oda.
	; Sorrend: az oszlopok a sprite aljaig, sprite, oszlopok maradeka, rejtett sorok.
	; 50 kep/mp: megszakitas a 47. sornal. 25 kep/mp: a 16. sornal (ket kep ido): a ket oszlop
	; (~640 T/karaktersor) lassabban halad a sugarnal (800 T), igy a regi kepen mindig a sugar
	; mogott, az ujon elotte ir; a sprite elott a sugar a regi kepen mar a sprite alatt jar; a kurzort
	; a sprite utan irjuk ki (lasd pbSetCrtc). Csak fuggoleges gorgeteskor 25 kep/mp-nel a rejtett
	; sorok jonnek elobb (hogy a sugar a regi kepen a sprite ala erjen). Meres: scratchpad beam2.py.
	; Atlosan a ket irany ugyanabban a kepkockaban (egy CRTC-valtas).
	xor	a
	ld	(pbEdge),a
	ld	(pbColN),a
	ld	(pbRowN),a
	ld	hl,(pbTgtX)
	ld	de,(qpbCamX)
	or	a
	sbc	hl,de
	jr	z,pbFV
	ld	a,l			; elmozdulas (elojeles, -2..2)
	ld	hl,(pbTgtX)
	ld	(qpbCamX),hl
	bit	7,a
	jr	nz,pbFLeft
	ld	(pbColN),a		; jobbra d-t: uj oszlopok camX+64-d .. camX+63
	neg
	ld	e,a
	ld	d,0FFh
	add	hl,de
	ld	de,64
	add	hl,de
	jr	pbFH0
pbFLeft	neg				; balra d-t: uj oszlopok camX .. camX+d-1
	ld	(pbColN),a
pbFH0	ld	(pbColArg),hl		; az elso uj oszlop
pbFV	ld	hl,(pbTgtY)
	ld	de,(qpbCamY)
	or	a
	sbc	hl,de
	jr	z,pbFV2
	ld	a,l			; elmozdulas (elojeles, -2..2)
	ld	hl,(pbTgtY)
	ld	(qpbCamY),hl
	bit	7,a
	jr	nz,pbFUp
	ld	(pbRowN),a		; le d-t: uj rejtett sorok camY+62-d .. camY+61
	neg
	ld	e,a
	ld	d,0FFh
	add	hl,de
phV3
	ld	de,62
	add	hl,de
	jr	pbFV1
pbFUp	neg				; fel d-t: uj rejtett sorok camY-2 .. camY-3+d
	ld	(pbRowN),a
	dec	hl
	dec	hl
pbFV1	ld	(pbRowArg),hl
pbFV2	ld	a,(pbColN)		; koltseg: 13 oszloponkent / soronkent
	ld	hl,pbRowN
	add	a,(hl)
	jp	z,pbFSprite		; nincs gorgetes
	ld	b,a
	ld	a,(pbCost)
pbFHc	add	a,13
	djnz	pbFHc
	ld	(pbCost),a
	call	pbSetCrtc
	ld	a,(pbColN)
	or	a
	jr	nz,pbFH3
	ld	a,(qpb25)		; csak fuggoleges
	or	a
	jr	nz,pbF25
	call	pbFSprite		; 50 kep/mp: sprite, utana a rejtett sorok
	jp	pbFRows
pbF25
	call	pbFRows			; 25 kep/mp: elobb a rejtett sorok - kozben a sugar a regi kepen a
	jp	pbFSprite		; sprite ala er (kulonben az uj sprite a regi kepen latszana)
pbFH3	ld	hl,(qpbPY)		; elso resz: camY .. a sprite also karaktersora
	ld	de,31
	add	hl,de
	srl	h
	rr	l
	srl	h
	rr	l
	ld	de,(qpbCamY)
	or	a
	sbc	hl,de			; a sprite also sora a kepen (karaktersor)
	inc	hl			; darab = also sor + 1
	bit	7,h
	jr	z,pbFH1
	ld	hl,0
pbFH1	ld	de,61
	or	a
	sbc	hl,de
	jr	c,pbFH2
	ld	hl,0
pbFH2	add	hl,de
	ld	a,l
	ld	(pbEdgeN),a
	ld	hl,(qpbCamY)
	call	pbFCols
	call	pbFSprite
	call	pbFColRest
	jp	pbFRows
; pbFColRest: az uj oszlopok maradeka (camY+pbEdgeN .. camY+61), a rejtett felso sorok cellai
; (camY-2, camY-1), es az oszlopokba eso orok megjelolese
pbFColRest	ld	a,(pbEdgeN)
	ld	e,a
	ld	d,0
	ld	hl,(qpbCamY)
	add	hl,de
phV5
	ld	a,62
	sub	e
	call	pbFCols
	ld	hl,(qpbCamY)
	dec	hl
	dec	hl
	ld	a,2
	call	pbFCols
	ld	a,(pbColN)		; (v50) egy menetben az osszes uj oszlopra: wx_utolso - dx a [0, 7+n-1]-ben
	or	a
	ret	z
	ld	e,a
	add	a,7
	ld	(pbGMkW+1),a
	ld	d,0
	ld	hl,(pbColArg)
	add	hl,de
	dec	hl
	ld	(pbEdgeArg),hl
	jp	pbGMarkCol
; pbFRows: az uj rejtett sorok (a mar uj camX-szel, teljes szelessegben) + orok megjelolese
pbFRows	ld	a,(pbRowN)
	or	a
	ret	z
	ld	b,a
	ld	hl,(pbRowArg)
	ld	(pbEdgeArg),hl
pbFR1	push	bc
	ld	hl,(pbEdgeArg)
	call	pbDrawRow
	ld	hl,(pbEdgeArg)
	inc	hl
	ld	(pbEdgeArg),hl
	pop	bc
	djnz	pbFR1
pbFRg	ld	a,(pbRowN)		; (v50) a jeloles egy menetben: L0 = az elso uj sor
	ld	e,a
	add	a,a
	add	a,a
	add	a,31
	ld	(pbGMkH+1),a
	ld	d,0
	ld	hl,(pbEdgeArg)
	or	a
	sbc	hl,de
	ld	(pbEdgeArg),hl
	jp	pbGMarkRow
; pbFCols: az uj oszlopok (pbColArg-tol pbColN darab) HL. karaktersortol A darab cellaja
pbFCols	ld	(pbFCY),hl
	ld	(pbFCC),a
	ld	a,(pbColN)
	or	a
	ret	z
	ld	b,a
	ld	hl,(pbColArg)
	ld	(pbFCX),hl
pbFC1	push	bc
	ld	hl,(pbFCX)
	ld	(pbCX),hl
	ld	hl,(pbFCY)
	ld	(pbCY),hl
	ld	a,(pbFCC)
	ld	(pbCLeft),a
	call	pbCPairSet		; ket oszlop egyszerre, ha egy csempeben vannak
	call	pbColPart
	ld	a,(pbCPair)
	ld	e,a
	ld	d,0
	ld	hl,(pbFCX)
	inc	hl
	add	hl,de
	ld	(pbFCX),hl
	pop	bc
	ld	a,b
	sub	e
	ld	b,a
	djnz	pbFC1
pbFCx	xor	a
	ld	(pbCPair),a
	ret
pbFSprite	ld	a,(qpbMoved)
	or	a
	call	nz,pbPick
	call	pbSprUpd
	ld	a,(pbCurPend)		; 25 kep/mp: a halasztott kurzor (megszakitas helye) kiirasa
	or	a
	jp	z,pbMusRun		; (v64) utana a halasztott zene-tick
	xor	a
	ld	(pbCurPend),a
	ld	hl,(pbCurV)
	call	pbCurOut
	jp	pbMusRun
