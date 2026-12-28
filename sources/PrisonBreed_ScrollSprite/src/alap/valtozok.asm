; PRISON BREED (Videoton TV Computer) - scroll / sprite motor, KIVONAT
; A motor valtozoi es a tablak cimei (memoriaterkep)
; Forras: PrisonBreak3.c (v106), PB_HUD nelkuli (teljes kepernyos) epites. A kommentek a forrasbol (ekezet nelkul).
; Nem fordithato onmagaban: a valtozok a valtozok.asm-ban, a jatek tobbi resze nincs benne.

; -- PrisonBreak3.c 8242-9536. sor
; ---- motor valtozok
pbFrm	db	0
pbFlashT	db	0		; torkolattuz: hatralevo kepkockak
pbCachePg	equ	78h			; ellenfel-kep gyorstar: U1 78h..7Dh (6 lap)
pbLitLUT	equ	7Fh			; megvilagitas: byte -> byte (minden szines pixel I bitje be), pbLevelBA epiti
pbLitIdx	db	0FFh			; a pbLitPg-n levo megvilagitott kep (foho-kep sorszama; FFh: ervenytelen)
pbHurtPg	equ	0FFh			; a serules szincsere-tablaja (byte -> byte), inditaskor a qhurt-bol (U3 utolso lapja)
pbLitPg	equ	77h			; a megvilagitott foho lapja (U1, az inditas utan mar nem kello GameLib sprite-blokk helyen)
pbGFlT	db	0			; or torkolattuz: hatralevo kepkockak
pbGFlIX	dw	0			; a villano or rekordja
pbGFlPg	equ	7Eh			; a villano or kepe (U1; a 76h lap igy a kode)
pbGIDog	db	0
pbSlotFlg	db	0,0,0			; a 3 ellenfel-tipus jelzoi (1 = kozelharc, 2 = gyors), pbLevelEA
pbCacheTag	db	0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh	; gyorstar: melyik kep (tipus*16 + index) van a lapon
pbCacheNx	db	0
pbHooked	db	0
pbStpX	db	1			; lepeskoz: vizszintes (byte), fuggoleges (sor) - pbFrameB allitja
pbStpY	db	4
pbGPatV	db	PB_GPATROL		; or idozitok (kepkocka / lepes) - pbFrameB allitja
pbGChV	db	PB_GCHASE
pbBudEff	db	61
pbColN	db	0
pbColArg	dw	0
pbRowN	db	0
pbRowArg	dw	0
pbCurDefer	db	0
pbCurPend	db	0
pbCurLast	dw	0			; (v65) az utoljara kiirt kurzor (R14/R15)
pbCurV	dw	0
pbFCX	dw	0
pbFCY	dw	0
pbFCC	db	0
pbAStep	dw	0
pbEdge	db	0
pbEdgeN	db	0
pbEdgeArg	dw	0
pbOX	dw	0
pbOY	dw	0
pbCXMax	dw	0
pbPgSave	db	0
pbStX	db	0
pbStY	db	0
pbBlank	ds	256
pbGCnt	db	0
pbGSi	db	0
pbGScN	db	0
pbGBldN	db	0
pbGBld	ds	PB_GACT*2
pbOcc	equ	0FC00h			; 512 byte foglaltsag-bitterkep (U3, a regi bejart-terkep helyen)
pbCost	db	0
pbMkT	db	0
pbMkL	dw	0
pbDiag2	db	0
pbDiag3	db	0
pbLastFast	db	0
pbGActN	db	0
pbGAct	ds	PB_GACT*2
pbTX	dw	0
pbTY	dw	0
pbGsx	db	0
pbGsy	db	0
pbPrevX	dw	0
pbPrevY	dw	0
pbGSelf	dw	0
pbShX	dw	0
pbShY	dw	0
pbShBest	dw	0
pbShG	dw	0
pbShTX	db	0
pbShTY	db	0
pbRCw	db	0
pbRCh	db	0
pbSX	dw	0
pbSY	dw	0
pbMVVal	db	0
pbGDX	db	0
pbGDY	db	0
pbGTD	db	0
pbPTX	db	0
pbPTY	db	0
pbShN	db	0
pbRDx0	dw	0
pbRDy0	dw	0
pbMVL	db	0
pbCYMax	dw	0
pbTgtX	dw	0
pbTgtY	dw	0
pbNX	dw	0
pbNY	dw	0
pbOldX	dw	0
pbOldY	dw	0
pbSrc	dw	0
pbOldSrc	dw	0
pbHOX	dw	0
pbHOY	dw	0
pbHMov	db	0
pbT0	db	0
pbT1	db	0
pbT2	db	0
pbT3	db	0
pbRX	dw	0
pbRY	dw	0
pbRN	db	0
pbRLeft	db	0
pbRDst	dw	0
pbRTX	db	0
pbRTY	db	0
pbRSub	db	0
pbRCx0	db	0
pbCX	dw	0
pbCY	dw	0
pbCN	db	0
pbCLeft	db	0
pbCDst	dw	0
pbCTX	db	0
pbCTY	db	0
pbCR0	db	0
pbCUS	dw	0
pbCUSv	db	0
pbAY	dw	0
pbBC0	db	0
pbBSub	db	0
pbBLeft	db	0
pbBTX	db	0
pbBTY	db	0
pbBPA	dw	0
pbBPB	dw	0
pbSDst	dw	0
pbQX	dw	0
pbQY	dw	0
pbQW	db	0
pbQH	db	0
pbCCX	dw	0
pbCCL	db	0
pbCCS	db	0
pbKH	db	0
pbKY	dw	0
pbKS	dw	0
pbMPage	db	0
pbFD	dw	0
pbFBg	dw	0
pbPK1	dw	0
pbPK2	dw	0
pbBgBuf	ds	8
; futas kozben hasznalt tablak az U3 RAM-ban (jatek kozben a GameLib $90 lapozasa: 0C000h-tol U3):
;   0C000h pbTileTab | 0C080h pbGuards | 0C300h pbItemT (12 targy-csempe) | 0CF00h pbMaskT
;   0D000h pbHeroT (a foho's 24 kepe) | 0EC00h pbMap (64x64)
pbTileTab	equ	0C000h		; csempe-grafika cimek, 2*(17+pbNW) byte
pbItemT	equ	0C300h		; 12 x 256 byte: a 3..15 csempek grafikaja (a 13 = or nem csempe)
pbMaskT	equ	0CF00h		; 256 byte maszk-tabla (lapra igazitva)
pbHeroT	equ	0D000h		; 24 x 256 byte: a foho's kepei (irany*3 + fazis)
pbMap	equ	0EC00h		; 64x64 palya (0FC00h-ig)
pbEnPg	equ	84h		; az ellenfel-tipusok (3 x 18 lap, 84h-B9h) / a fonok (12 lap) U2-lapja. Az U2 80h-83h
				; lapjait (1 KB) a lemezes fajlbetoltes (OS, rst 30h) atmeneti tarnak hasznalja: ott
				; korabban a piros or lefele kepei voltak, es a falkeszlettel irodtak felul
pbExpl	equ	08000h		; 64x64 bit: bejart (a kepen mar latott) cellak, soronkent 8 byte - az U2-ben (lapozva,
				; pbU2In / pbU2Out; az ellenfel-tipusok 0B5FFh-ig, a kartya parameterei 0BF80h-tol)
;PB_WALLGFX_BEGIN
; generalva: walltiles/make_wall_tiles_tvc.py (4 falkeszlet, keszletenkent 20 fal-csempe, alak = N1|E2|S4|W8)
; A falkeszlet palyankent fajlbol toltodik (pbt<k>w.bin: falak + padlo + pbFloorBlkV, pbt<k>i.bin: targyak).
pbNW	equ	20
pbNVD	equ	4	; oldalso ajtok (55..58) kepei a falak utan
; csempe-kodok: 0 padlo, 1-2 fal (betolteskor 16.. lesz) / ures, 3 / 4 / 13 ellenfel (3., 2., 1. tipus),
; 5 eletero, 6 arany kulcs, 7 ezust kulcs, 8 hordo, 9 kincs, 10 kijarat (lift), 11 bokor, 12 geppisztoly,
; 14 lada, 15 titkos fal (v61, vizszintes falsorban) | 16..16+pbNW-1 fal | 16+pbNW palyan kivul | 47 titkos fal
; (fuggoleges falsorban) | 48 piros kulcs, 49 kek kulcs, 50-53 ajto (arany,
; ezust, piros, kek), 54 tolteny, 55-58 oldalso ajto (fal felette-alatta; felfele-lefele nyilik).
; (A palyafajlban a 15-os kod utan jon a 15-nel nagyobb kod.)
; tipus: 0 padlo, 1 fal / disz (nem lehet atmenni), 2 felveheto, 3 atjarhato, 4 ajto (kulccsal nyilik), 5 kijarat
pbKind	db	0,1,1,0,0,2,2,2,1,2,5,1,2,0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
	db	1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,1,2,2,4,4,4,4,2,4,4,4,4,0,0,0,0,0	; (v61) 15, 47: titkos fal
pbOutCell	db	36
; ajto (50..53, 55..58) -> a nyito kulcs kodja (54: nem ajto)
pbDoorKey	db	6,7,48,49,0,6,7,48,49
; targy-csempek (pbt<k>i.bin) kodjai a lapok sorrendjeben
pbItemCodes	db	5,6,7,8,9,10,11,12,14,48,49,50,51,52,53,54
; alakonkent: az elso valtozat sorszama es a valtozatok szama
pbWBase	db	0,1,2,3,4,5,8,9,10,11,12,15,16,17,18,19
pbWCnt	db	1,1,1,1,1,3,1,1,1,1,3,1,1,1,1,1
; a betoltott falkeszlet (pbt<k>w.bin) - ugyanebben a sorrendben, utana az oldalso ajtok, egyben toltodik
pbWallGfx	ds	6144
pbFloorGfx	ds	256
pbFloorBlkV	ds	1	; 1: a padlo csupa 0 (fekete) - csak ekkor rajzolhato maszk nelkul a sprite
pbCrateK	ds	1	; (v63) a 14-es kod (lada) tipusa ebben a keszletben: 1 disz, 3 atjarhato (tocsa)
;PB_WALLGFX_END
