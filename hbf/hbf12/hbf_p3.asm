;
;
;	VT-DOS kompatibilis floppy diszk illesztõ ver.1.2
;
;	3. ROM lap: BASIC CLI
;
;


;
;	RAM-ba másolt rutinok címei (a fordíthatóság miatt)
;
LDB2E	.equ	0DB2Eh



	.org	0C000h
;
	.db	"MOPS"
	.db	004h			; azonosító név hossza
	.db	"DISK"			; azonosítónév
	.dw	0DB6Fh			; VT-DOS megszakításkiszolgáló rutin címe
;
	.dw	00000h			; inicializáló rutin címe
	.db	001h			; funkciók száma
	.dw	0DBC1h			; megszakításkiszolgáló rutin címe


;
;
;
;-----------------------------------------------
;	CLI parancs végrehajtása
;-----------------------------------------------
;  in:  C - I/O választás
;      DE - egy parancssorra mutat
; out:  A - hibakód
;      BC - a pufferben lévõ karakterek száma
;      DE - a puffer elejére mutat
;-----------------------------------------------
;
LC010:	ld	a,c
	ld	(00D6Dh),a		; I/O választás mentése (csak nem interaktív módban érdekes)
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C741h)
;
	.dw	0C741h			; memórialapozás mentése, saját megszakítási rutin beállítása
;
	ld	(00D7Eh),sp		; SP mentése az U0 RAM-ba a kazetta munkaterületre
	xor	a
	ld	(00D7Ch),a		; további változók kinullázása a kazetta munkaterületen
	ld	(00D7Dh),a		; interaktív mód jelzése (00h)
	ld	(00D80h),a		; a CLI pufferbe írt karakterek száma (0000h)
	ld	(00D81h),a
	ld	a,(de)			; A reg.= parancssor hosszbájtja
	or	a
	jr	z,LC040			; ugrás, ha a parancssor egy üres string (interaktív mód)
	ld	hl,00D7Dh		; HL= parancsmód/interaktívmód flag változó címe
	dec	(hl)			; 0FFh -> nem interaktív mód jelzése
	ld	a,(de)			; A reg.= parancssor hosszbájtja
	ld	c,a			; hosszbájt C-be is
	and	080h			; hosszbájt vizsgálata
	jp	nz,LC0C4		; ugrás, ha a parancssor hosszabb 128 bájtnál
	xor	a
	ld	b,a			; BC= parancssor hossza
	inc	de
	ex	de,hl			; HL= parancssor elsõ karakterének címe
	jp	LC0CE			; ugrás a folytatásra (parancssor bemásolása a saját munkaterületre, és kiértékelése)

;
;
;	Interaktív mód belépési pontja
;
LC040:	ld	iy,(0DFF5h)		; IY beállítása a kezdeti értékére (0D080h)
	xor	a
	ld	(00D6Dh),a		; I/O választás nullázása (képernyõre ír)
	call	LCD2D			; soremelés a választott output eszközön
	ld	a,00Bh			; szövegazonosító: "VT-DOS CLI 1.2"
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	call	LCD2D			; soremelés a választott output eszközön
LC053:	ld	hl,0C2A8h		; HL karaktermátrix címe a ROM-ban
	ld	de,00D7Bh		; DE a kazetta munkaterületre mutat
	ld	bc,0000Ah
	lddr				; 10 darab bájt átmásolása a ROM-ból az U0 RAM-ba címcsökkentéssel
	inc	de			; DE az utoljára másolt bájtra mutat (0D71h)
	ld	c,0DFh			; karakterkód: 223 (az utolsó definiálható karakter)
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C767h)
;
	.dw	0C767h			; eredeti memórialapozás (P_SAVE) és INT vektor visszaállítása
;
	rst	30h			; funkcióhívás
;
	.db	00Bh			; DEFC - karakter definiálása (saját '>' karakter 0DFh ASCII kóddal)
;
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C741h)
;
	.dw	0C741h			; P_SAVE mentése a belsõ RAM-ba, INT vektor beállítása a floppy-ra
;
	ld	c,(iy-062h)		; C= CD_PROMPT változó
	ld	b,(iy-05Fh)		; B= DEF_UNIT  változó
	ld	hl,0DC0Fh
	ld	(0DFF8h),hl		; ERV_ADDR: külsõ hibakezelõ függvény címe
	inc	c
	dec	c			; ZF beállítása CD_PROMPT változó szerint (?)
	push	bc			; beolvasott változó értékek a verembe
	ld	a,(00D6Dh)		; I/O választás A reg.-be
	and	001h			; állítja ZF-et (?)
	ld	(00D6Dh),a		; csak a CLI puffer vagy a képernyõ lehet az output
	ld	a,003h			; parancskód: aktuális könyvtár beolvasása
	jr	nz,LC08D		; ugrás, ha a CLI puffer van kiválasztva (bug?)
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0CD46h)
;
	.dw	0CD46h			; FISH funkció végrehajtása
;
LC08D:	pop	bc			; B= DEF_UNIT  változó
	ld	c,a			; hibakód mentése C-be
	ld	a,b			; A reg.= DEF_UNIT  változó
	add	a,040h			; meghajtó sorszám eltolása, így az 1. meghajtó az 'A' ASCII kódot adja
	call	LCCD8			; karakter kiírása a választott outputra
	or	c
	jr	nz,LC0A6		; ugrás, ha korábban a FISH lemez-mûveletnél hiba történt
	ld	a,03Ah			; A reg.= ':'
	call	LCCD8			; karakter kiírása a választott outputra
	ld	a,05Ch			; A reg.= '\'
	call	LCCD8			; karakter kiírása a választott outputra
	ex	de,hl			; DE az aktuális útvonal-stringre mutat
	call	LCD48			; nullával lezárt karakterlánc kiírása a választott outputra
LC0A6:	ld	a,0DFh			; A reg.= saját '>' karakter
	call	LCCD8			; karakter kiírása a választott outputra
	ld	hl,00000h
	ld	(0DFF8h),hl		; ERV_ADDR: külsõ hibakezelõ függvény címének nullázása
	call	LCD75			; parancssor beolvasása a billentyûzetrõl
	jp	nz,LC10F		; ugrás, ha MOPS hiba történt
	jp	c,LC14D			; ugrás, ha ESC-et nyomtak
	ld	a,(00BF5h)		; A reg. = parancssor hossza
	or	a
	jr	z,LC053			; ugrás, ha nincs beolvasott karakter
	cp	07Fh
	jr	nz,LC0C8		; ugrás, ha nem telt be a 128 bájtos parancssor
LC0C4:	ld	a,090h			; hibakód: .BUFUL - túl hosszú parancs, vagy betelt a CLI puffer
	jr	LC10F			; ugrás, a folytatásra
;
LC0C8:	ld	c,a			; C= parancssor hossza
	xor	a			; A reg.= 0
	ld	b,a			; B= 0
	ld	hl,00BF6h		; HL= parancssor elsõ karakterére mutat
LC0CE:	ld	de,00BF5h		; az elsõ kiértékelendõ karakter ezen a címen fog elhelyezkedni
	push	de
	ldir				; parancssor hátralévõ részének elõremozgatása
	ld	(de),a
	pop	hl			; HL az elsõ kiértékelendõ karakterre mutat
	call	LCC8C			; következõ kiértékelhetõ karakter olvasása a stringbõl
	inc	hl
LC0DA:	jp	z,LC053			; ugrás, ha A reg.=0 vagy elérte a parancssor végét
	cp	02Ah
	jr	z,LC0DA			; ugrás, ha A reg.= '*'
	ld	b,a			; legelsõ karakter mentése B-be
	ld	a,(hl)			; következõ karakter beolvasása A reg.-be
	cp	03Ah
	jr	nz,LC108		; ugrás, ha a következõ karakter nem ':'
	inc	hl			; továbblép a következõ karakterre
	call	LCC8C			; következõ kiértékelhetõ karakter olvasása a stringbõl
	ld	a,091h
	jp	nz,LC10F		; ugrás, ha még nem ért a parancssor végére és A reg. nem 0
	ld	a,b			; legelsõ karakter A reg.-be
	call	LC1D3			; angol kisbetû nagybetûvé alakítása
	sub	040h			; karakterbõl meghajtó sorszám készítése (A->1 B->2 ..)
	ld	b,a			; B= meghajtó sorszám
	push	bc			; B mentése a verembe
	ld	a,003h			; parancskód: aktuális könyvtár beolvasása (a B-ben adott meghajtón)
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0CD46h)
;
	.dw	0CD46h			; FISH funkció végrehajtása
;
	pop	bc			; B= meghajtó sorszám a verembõl
	jr	nz,LC10F		; ugrás, ha hiba történt
	ld	a,b
	ld	(iy-05Fh),a		; meghajtó sorszám beírása DEF_UNIT változóba
	jr	LC12F			; ugrás a folytatásra
;
LC108:	dec	hl			; karakter-mutató visszaállítása a legelsõ karakterre
	call	LC165			; az aktuális parancs beazonosítása és végrehajtása
	or	a
	jr	z,LC12F			; ugrás, ha nem történt hiba
LC10F:	push	af			; hibakód mentése
	ld	hl,00D6Dh		; HL= CLI karakteres output választó bájt címe
	res	1,(hl)			; nyomtatóra küldés tiltása
	ld	hl,00D7Dh		; HL az interaktívmód/parancsmód jelzõ flag-re mutat
	bit	0,(hl)
	jr	nz,LC147		; ugrás, ha közvetlen CLI parancs végrehajtás volt
	sub	0F5h
	jr	nz,LC12B		; ugrás, ha a hibakód nem .STOP (CTRL-ESC) volt
	call	LCD2D			; soremelés a választott output eszközön (és A reg.=00h)
	ld	(00B16h),a		; STOP_FLAG = 00h
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0DC2Eh)
;
	.dw	0DC2Eh			; billentyûzet puffer kitakarítása (?)
;
LC12B:	pop	af			; hibakód visszaállítása a verembõl
	call	LCEBD			; hibaüzenet kiírása a választott karakteres outputra
LC12F:	call	LC13C			; összes szektorpuffer felszabadítása
	ld	hl,00D7Dh		; HL az interaktívmód/parancsmód jelzõ flag-re mutat
	bit	0,(hl)
	jr	nz,LC150		; ugrás, ha közvetlen CLI parancs végrehajtás volt
	jp	LC053			; egyébként ugrás az interaktív mód elejére
;
;
;	Összes szektorpuffer felszabadítása
;
LC13C:	ld	bc,0FFFFh		; minden meghajtóra vonatkozik a parancs
	ld	a,00Eh			; parancskód: szektorpufferek törlése és érvénytelenítése
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0CD46h)
;
	.dw	0CD46h			; FISH funkció végrehajtása
;
	ret
	
;
LC147:	call	LC13C			; összes szektorpuffer felszabadítása
	pop	af			; hibakód visszaállítása a verembõl
	jr	LC156			; ugrás a befejezõ programrészre
;
LC14D:	call	LCD2D			; soremelés kiírása
LC150:	xor	a			; hibakód törlése
	jp	LC156			; ugrás a befejezõ programrészre
;
	ld	a,08Eh			; hibakód: .IPARM - érvénytelen paraméter (?? nem használt belépési pont ???)
LC156:	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C767h)
;
	.dw	0C767h			; eredeti memórialapozás (P_SAVE) és INT vektor visszaállítása
;
	ld	hl,(00D80h)		; HL= a CLI pufferbe írt karakterek száma
	push	hl
	pop	bc			; BC= a CLI pufferbe írt karakterek száma
	ld	de,(00BF0h)		; DE a CLI puffer elejére mutat
	ret


;
;
;	Az aktuális parancs beazonosítása és végrehajtása
;	in:  HL - karakterlánc elejére mutat
;	out:  A - hibakód
;	     HL - a következõ kiértékelhetõ karakterre mutat
;
LC165:	dec	hl			; HL a legelsõ karakter elõtti bájtra mutat (pl. 0BF4h)
	xor	a
	ld	(hl),a			; bájt nullázása (hosszbájt)
	push	hl			; cím mentése
	ld	b,0FFh			; B a talált karaktereket számolja
LC16B:	inc	b			; karakterszámláló növelése
	inc	hl			; HL a következõ kiértékelendõ karakterre mutat
	call	LCC5C			; HL mutatta szöveg következõ karakterének beolvasása (A reg.-be)
	jr	nz,LC16B		; ugrás, ha nem 00h vagy SPACE vagy TAB
	pop	de			; DE= az egybefüggõ string-részlet kezdõcíme
	push	hl			; aktuális karakterpozíció mentése
	ex	de,hl			; HL= az egybefüggõ string-részlet kezdõcíme (hosszbájt)
	ld	a,b
	ld	(hl),a			; string hosszának beállítása a számolt hosszra
	ex	de,hl			; DE a string hosszbájtjára mutat
	ld	ix,00C79h		; IX-ben a báziscím beállítása (FCB1)
	ld	a,001h
	ld	(00D6Fh),a
	xor	a			; A reg.= 00h  ZF=1
	ld	(ix+006h),a
	ld	(ix+007h),a
	ld	(ix+000h),0FFh
	ld	hl,00D6Bh
	res	4,(hl)
	ld	hl,LC1DC - 2		; HL= a ROM-ban letárolt elsõ parancs karakterláncának címe -2
LC194:	jr	nz,LC1B5		; ugrás, ha a ROM-ban lévõ string hosszabb volt (összehasonlítás után)
	inc	hl			; a karakterlánc utáni címbájtok átlépése
	inc	hl
	ld	a,(hl)			; A reg.= ROM-ban tárolt következõ karakterlánc hosszbájtja
	or	a
	jr	z,LC1B5			; ugrás, ha ez a táblázatot záró nulla bájt
	call	LC1B9			; karakterláncok összehasonlítása
	jr	c,LC194			; ugrás, ha nem egyeznek meg a stringek
	ld	a,(hl)			; karakterlánc utáni címbájtok betöltése
	inc	hl
	ld	h,(hl)
	ld	l,a
	ex	de,hl			; DE= beazonosított parancsot végrehajtó rutin címe
	pop	hl			; HL= aktuális parancssori karakterpozíció
	push	de			; parancsot végrehajtó rutin címe a verembe (a RET utasítás hatására ide ugrik)
	call	LCBBE			; BC és DE beállítása az FCB adatterületekre
	call	LCC8C			; következõ kiértékelhetõ karakter olvasása a parancssori stringbõl
	xor	a			; A reg.= 00h  CY=0
	ld	(00D71h),a		; a saját '>' karakter mátrixának 1. bájtja (?) = 00h
	ld	c,a			; C= 00h
	dec	a			; A reg.= 0FFh
	ret				; ugrás a beazonosított parancsot végrehajtó rutinra
;
LC1B5:	ld	a,091h			; hibakód: .BADCMD - ismeretlen parancs
	pop	de			; verem kitakarítása
	ret				; visszatérés a hívó rutinra


;
;
;	Karakterláncok összehasonlítása
;	in:   B - a parancssori string hossza
;	     DE - a parancssori string kezdõkarakter-1 címre mutat
;	     HL - a ROM-ban tárolt string hosszbájtjára mutat
;	out:  A - 00h ha nem egyeznek meg a stringek  01h ha megegyeznek
;	     BC,DE - megõrzõdik
;	     HL - a ROM-beli karakterlánc utolsó karakterére mutat
;	     CY - CY=1 ha nem egyeznek meg a stringek  CY=0 ha megegyeznek
;	     ZF - ZF=0 és CY=1 -> a ROM-ban lévõ string hosszabb
;
LC1B9:	push	bc			; regiszterek mentése
	push	de
	ld	a,b			; A reg.= parancssori string hossza
	ld	b,(hl)			; B= ROM-ban tárolt karakterlánc hossza
	cp	b
	jr	c,LC1D0			; ugrás, ha a ROM-ban lévõ string hosszabb
	inc	b			; hosszbájt növelése, és CY=0 (mert egyik ROM-beli hosszbájt sem 0FFh)
LC1C1:	jr	c,LC1C6			; ugrás, ha az elõzõ bájtpárok egyike nem egyezett meg (ha CY egyszer 1-be került, akkor végig 1 marad)
	sub	(hl)
	add	a,0FFh			; CY=1 ha A reg. tartalma és HL mutatta bájt nem azonos
LC1C6:	inc	hl			; HL a következõ ROM-beli karakterre mutat
	inc	de			; DE a következõ parancssori karakterre mutat
	ld	a,(de)			; A reg.= a következõ parancssori karakter
	call	LC1D3			; angol kisbetû nagybetûvé alakítása
	djnz	LC1C1			; ismétlés az összes karakter feldolgozásáig
	sbc	a,a			; ha CY=1 akkor A reg.= 0FFh egyébként 00h
	inc	a			; A reg.= 00h (CY=1) vagy 01h (CY=0)
LC1D0:	pop	de			; regiszterek visszaállítása
	pop	bc
	ret


;
;
;	Angol kisbetû nagybetûvé alakítása
;	in:   A - ASCII karakterkód
;	out:  A - kisbetûvé alakított karakter ha A < 128
;	     CY - változatlan marad
;
LC1D3:	bit	7,a
	ret	nz
	bit	6,a
	ret	z
	res	5,a
	ret


;
;
;	Parancs-azonosítók karakterláncai és végrehajtási címük
;
LC1DC:	.db	002h,"CD"
	.dw	0C2A9h
;
	.db	002h,"MD"
	.dw	0C333h
;
	.db	002h,"RD"
	.dw	0C2D2h
;
	.db	003h,"DEL"
	.dw	0C2D3h
;
	.db	003h,"ERA"
	.dw	0C2D3h
;
	.db	003h,"VOL"
	.dw	0C557h
;
	.db	003h,"DIR"
	.dw	0C416h
;
	.db	003h,"DOS"
	.dw	0CA24h
;
	.db	003h,"REN"
	.dw	0C34Bh
;
	.db	003h,"CLS"
	.dw	0CA0Bh
;
	.db	003h,"VAR"
	.dw	0C740h
;
	.db	004h,"LDIR"
	.dw	0C413h
;
	.db	004h,"COPY"
	.dw	0C7A5h
;
	.db	004h,"DATE"
	.dw	0C59Bh
;
	.db	004h,"HELP"
	.dw	0CA47h
;
	.db	004h,"TIME"
	.dw	0C66Eh
;
	.db	004h,"MOVE"
	.dw	0C348h
;
	.db	004h,"TYPE"
	.dw	0C79Fh
;
	.db	005h,"LTYPE"
	.dw	0C79Ch
;
	.db	005h,"MVDIR"
	.dw	0C347h
;
	.db	005h,"RNDIR"
	.dw	0C34Ah
;
	.db	005h,"CHDIR"
	.dw	0C2A9h
;
	.db	005h,"ERASE"
	.dw	0C2D3h
;
	.db	005h,"MKDIR"
	.dw	0C333h
;
	.db	005h,"RMDIR"
	.dw	0C2D2h
;
	.db	005h,"ERASE"
	.dw	0C2D3h
;
	.db	006h,"FORMAT"
	.dw	0C3ACh
;
	.db	006h,"RENAME"
	.dw	0C34Bh
;
	.db	000h			; táblázatot záró nulla bájt


;
;
;	Karaktermátrixot meghatározó 10 bájt karakterdefiniáláshoz
;	( a '>' karakter a 223 ASCII kódra definiálva)
;
LC29F:	.db	000h,030h,018h,00Ch,006h
	.db	00Ch,018h,030h,000h,000h
;


;
;-----------------------------------------------------
;	CLI parancsok megvalósítása
;-----------------------------------------------------
;
;	in:   A - 0FFh
;	     BC - FCB2-re mutat
;	     DE - FCB1-re mutat
;	     HL - aktuális parancssori karakterpozíció
;	     IX - FCB1-re mutat
;	     CY - 0
;	out:  A - hibakód
;-----------------------------------------------------
;

;
;	"CD" és "CHDIR" belépési pontja
;
LC2A9:	ld	c,001h			; fájlnév az útvonalban maradjon jelzés
	call	LCB4E			; útvonalnév elemzése
	call	LCA95			; hátralévõ karakterláncban szöveg keresése
	ret	nz			; visszatérés, ha volt még hasznos szöveg (nem csak SPACE és TAB)
	bit	0,b			; 0. jelzõbit ellenõrzése
	ld	a,002h			; A reg.= könyvtárváltoztatási funkció kódja
	jp	nz,LCB38		; ugrás a FISH funkció végrehajtására (ide már nem tér vissza), ha a meghajtó néven kívül más is volt megadva
	ld	b,(ix+007h)		; B= meghajtó sorszám FCB1-bõl
	ld	a,003h			; A reg.= aktuális könyvtár beolvasása funkció kódja
	call	LCB38			; FISH funkció végrehajtása
	ret	nz			; visszatérés, ha hiba történt
	ld	de,0CD2Dh
	push	de
	ex	de,hl			; DE az aktuális útvonalnév string  HL
LC2C7:	call	LCD36			; aktuális meghajtó betûjelének kiírása az output-ra
	ld	a,05Ch			; '\'
	call	LCCD8			; karakter kiírása az output-ra
	jp	LCD48			; ugrás a befejezésre: nullával lezárt karakterlánc kiírása a választott outputra
;
;
;	"RD" és "RMDIR" belépési pontja
;
LC2D2:	scf
;
;
;	"DEL", "ERA" és "ERASE" belépési pontja
;
LC2D3:	call	LCBDC			; parancssorban megadott útvonalnév és az azt követõ opcionális paraméterek feldolgozása
	call	z,LCA95			; hátralévõ karakterláncban szöveg keresése
	ret	nz			; visszatérés, ha volt még hasznos szöveg
	ld	a,(00D6Fh)		; opcionális paraméterek flagbájtja A reg.-be
	and	0FEh			; 0.bit törlése (?)
	ld	(00D6Fh),a		; visszaírás a változóba
	call	LCAB7			; parancssorban adott fájl kikeresése (eredmények a belsõ FCB-kben)
	ret	c			; visszatérés, ha hiba történt
	ld	hl,00C81h		; HL a fájlnévre mutat FCB1-ben
	ld	b,00Bh			; max. 11 karaktert ellenõriz
	ld	a,03Fh			; '?'
LC2ED:	cp	(hl)
	jr	nz,LC2FB		; ugrás, ha nem többértelmû a fájlnév adott karaktere
	inc	hl
	djnz	LC2ED			; ismétlés a max. karakterszámig
LC2F3:	ld	a,018h			; A reg.-ben a "Erase all files (Y/N)? " azonosítója
	call	LC30C			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	jr	nc,LC2F3		; ismétlés, ha nem megengedett betût választottak
	ret	nz			; visszatérés ha 'N'-t választottak
LC2FB:	ld	hl,00C79h		; HL= FCB1-re mutat
	ld	de,00CA9h		; DE= FCB2-re mutat
	ld	a,008h			; A= törlés funkciókód
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	call	nc,LCB8F		; ha nem volt hiba, következõ könyvtárbejegyzés keresése FCB1 alapján
	jr	nc,LC2FB		; ismétlés, ha van további könyvtárbejegyzés és nem volt lemezes hiba
	ret
;
;
;	Az 1.lapon tárolt adott azonosítójú szöveg kiíratása,
;	majd várakozás az 'Y' vagy 'N' gomb lenyomására
;	in:   A - azonosítószám
;	out:  A - 0 ha, 'Y'-t vagy 'N'-t nyomtak
;	     ZF - 0 ha, nem 'Y'-t nyomtak  1 ha 'Y'-t nyomtak
;	     CY - 1 ha, 'Y'-t vagy 'N'-t nyomtak
;
LC30C:	call	LCD42
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0DB92h)
;
	.dw	0DB92h			; egy karakter beolvasása a billentyûzetrõl, közben a kurzor villogtatása
;
	ret	 nz
	ld	a,h			; beolvasott karakterkód A reg.-be is
	cp	020h
	call	nc,LCCD8		; karakter kiírása a választott outputra, ha nem vezérlõkarakter
	call	LCD2D			; Soremelés a választott output eszközön
	ld	a,00Dh			; A reg.-ben az "Nn" szöveg azonosítója
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0DB82h)
;
	.dw	0DB82h			; H reg.-ben lévõ karakter keresése az adott azonosítójú szövegben
;
	sbc	a,a
	ld	a,000h
	ret	nz			; visszatérés, ha volt találat (CY=1 volt)
	ld	a,00Ch			; A reg.-ben az "Yy" szöveg azonosítója
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0DB82h)
;
	.dw	0DB82h			; H reg.-ben lévõ karakter keresése az adott azonosítójú szövegben
;
	sbc	a,a
	inc	a			; A reg.= 0 'Y'-t nyomtak
	ret
;
;
;	"MD" és "MKDIR" belépési pontja
;
LC333:	call	LCB4E			; útvonalnév elemzése
	call	LCA8A			; hibakód beállítása A reg.-ben, ha nincs megfelelõ útvonalnév megadva
	push	hl
	call	z,LCA95			; ha megfelelõ az útvonalnév, akkor a hátralévõ karakterláncban szöveg keresése
	pop	hl
	ret	nz			; visszatérés, ha nincs megfelelõ útvonalnév vagy ha volt még további parancssori szöveg
	call	LCBBE			; BC és DE beállítása az FCB adatterületekre
	ld	a,007h			; A reg.-be a FISH funkciókód: könyvtár létrehozása
	jp	LCB38			; ugrás a folytatásra és befejezésre: FISH funkció végrehajtása IX mentésével
;
;
;	"MVDIR" belépési pontja
;
LC347:	scf
;
;
;	"MOVE" belépési pontja
;
LC348:	inc	a			; A= 00h
	.db	006h			; a következõ bájttal: ld b,037h  -> elfedi SCF-t
;
;
;	"RNDIR" belépési pontja
;
LC34A:	scf
;
;
;	"REN" és "RENAME" belépési pontja
;
LC34B:	call	LCBDC			; parancssorban megadott útvonalnév és az azt követõ opcionális paraméterek feldolgozása
	ret	nz			; visszatérés, ha hibás a megadott parancssor
	push	bc
	push	de
	call	LCAB7			; parancssorban adott fájl kikeresése
	pop	hl			; HL a parancssort záró karakterre mutat
	pop	bc
	ret	c			; visszatérés, ha hiba történt
	ld	(hl),c			; kiindulási fájlnév utáni parancssori karakter visszaírása
	push	hl
	call	LCBCA			; IX beállítása FCB3-ra, FCB3 inicializálása használatlan FCB-nek
	ld	a,(ix-059h)		; A reg.= FCB1 meghajtó sorszáma
	ld	(ix+007h),a		; FCB3 meghajtó sorszám beállítása
	push	de
	exx
	pop	hl			; HL' FCB3-ra mutat
	exx
	pop	hl			; HL a parancssori cél fájlnévre/útvonalnévre mutat
	call	LCC8C			; következõ kiértékelhetõ karakter olvasása a stringbõl
	ld	c,000h			; C= 00h - átnevezés esetén (fájlnév flag FISH_01 funkcióhoz)
	ex	af,af'			; belépéskori jelzõbitek vissza
	jr	nz,LC371		; ugrás, ha átnevezési parancs végrehajtása van
	ld	c,001h			; egyébként C= 01h - mozgatás esetén
LC371:	ex	af,af'			; flag-ek vissza
	call	LCB4E			; útvonalnév elemzése, FCB3 inicializálása
	call	z,LCA95			; hátralévõ karakterláncban paraméter keresése
	ret	nz			; visszatérés, ha volt még hasznos szöveg
	ld	ix,00C79h		; IX FCB1-re mutat
	ex	af,af'
	push	af			; belépéskori jelzõbitek a verembe
	ex	af,af'
	pop	af			; belépéskori jelzõbitek az aktív regiszterekbe is
	jr	nz,LC389		; ugrás, ha átnevezési parancs végrehajtása van
	push	hl
	exx
	pop	hl			; HL' a parancssori cél útvonalnévre mutat
	exx
	jr	LC391			; ugrás a folytatásra
;
LC389:	bit	1,b			; útvonalnévelemzés jelzõbitjeinek ellenõrzése
	ld	a,08Eh			; hibakód: .IPARM - érvénytelen paraméter
	call	z,LCA8A			; ha nem volt specifikált könyvtárútvonal, akkor hibakód beállítása A reg.-ben, ha nincs megfelelõ útvonalnév megadva
	ret	nz			; visszatérés, ha útvonalnév volt megadva
LC391:	call	LCBBE			; BC és DE beállítása az FCB adatterületekre
LC394:	ex	af,af'			; belépéskori jelzõbitek
	ld	l,00Ah			; L= áthelyezési funkciókód
	jr	z,LC39A			; ugrás, ha mozgatási parancs végrehajtása van
	dec	l			; L= átnevezési funkciókód
LC39A:	ex	af,af'			; flag-ek vissza
	ld	a,l			; funkciókód A reg.-be
	ex	de,hl			; HL= FCB1 címe
	ld	e,c			; DE= FCB2 címe
	ld	d,b
	exx
	push	hl
	exx
	pop	bc			; BC= FCB3 címe átnevezésnél, vagy a parancssori cél útvonalnévre mutat mozgatásnál
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	call	nc,LCB8F		; ha nincs hiba, következõ könyvtárbejegyzés keresése FCB1 alapján
	jr	nc,LC394		; ismétlés, ha van még következõ könyvtárbejegyzés
	ret
;
;
;	"FORMAT" belépési pontja
;
LC3AC:	set	3,(ix+006h)		; FCB1 keresési attribútumában kötetnév bit beállítása
	call	LCB4E			; útvonalnév elemzése, IX által mutatott FCB inicializálása
	push	bc
	ld	hl,0C40Ch		; HL= a keresendõ opcionális paraméterek táblázatcíme
	call	LCBFD			; opcionális paraméterek feldolgozása
	call	z,LCA95			; ha nincs hiba, a hátralévõ karakterláncban szöveg keresése
	jr	nz,LC3CC		; ugrás, ha érvénytelen paraméter vagy további ismeretlen karakterek voltak
	ld	hl,(00BF2h)		; HL= CLI puffer mérete
	ld	de,01964h
	and	a			; CY= 0
	sbc	hl,de			; CLI puffer méretének összehasonlítása 6500-al
	ld	a,08Eh			; hibakód: .IPARAM - érvénytelen paraméter
	jr	nc,LC3D6		; ugrás, ha a CLI puffer >= 6500 bájt
LC3CC:	pop	bc
	ret	nz			; visszatérés, ha érvénytelen paraméter volt, vagy kicsi a CLI puffer, vagy a format FISH funkciónál hiba történt
	ld	a,b			; A reg.= útvonalnévelemzés visszatérési jelzõbitjei (csak a FISH format funkció sikeres végrehajtása után kerül ide a vezérlés)
	and	001h
	ret	z			; visszatérés, ha a meghajtónéven kívül más karakterek nem voltak az útvonalban
	ld	a,b			; A reg.= útvonalnévelemzés visszatérési jelzõbitjei
	jp	LC563			; ugrás a kötetnév beállítási funkcióra (A reg. 0. bitje 1)
;
LC3D6:	exx
	ld	a,c			; opcionális flag bájt A reg.-be
	or	a			; CY= 0
	rra				; flag-ek jobbra léptetése
	xor	0F9h			; adott bitek negálása: 0F9h = 1111 1001
	ld	b,a			; eredmény B'-be (formázáshoz szükséges hordozóbájt)
	exx
	ld	a,(00D6Dh)		; A reg.-be CLI karakteres output választó bájt
	bit	0,a
	jr	nz,LC3F9		; ugrás, ha a CLI pufferbe kerülne az output is
LC3E5:	ld	a,021h			; A reg.-be a szövegazonosító: "Destroy data on "
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	ld	a,(ix+007h)		; A reg.= meghajtó sorszám FCB1-bõl (fölösleges utasítás, bug)
	call	LCD36			; aktuális meghajtó betûjelének kiírása az output-ra FCB1-bõl
	ld	a,022h			; A reg.-be a szövegazonosító: " (Y/N)? "
	call	LC30C			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása, várakozás a billentyûlenyomásra
	jr	nc,LC3E5		; ismétlés, ha nem megengedett betût választottak
	jr	nz,LC3CC		; ugrás, ha 'N'-t választottak
LC3F9:	exx
	ld	a,b			; elõkezelt opcionális flag-ek A reg.-be
	exx
	ld	b,a			; flag-ek B-be (hordozó bájt)
	ld	a,(ix+007h)
	ld	c,a			; C = meghajtó sorszám FCB1-bõl
	ld	de,(00BF0h)		; DE= CLI puffer kezdõcíme
	ld	a,017h			; A reg.= lemezformázás funkciókódja
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	jr	LC3CC			; ugrás a hibakezelésre és a parancs befejezõ szakaszára
;
;
;	FORMAT parancs opcionális paramétereinek táblázata
;
LC40C:	.db	'1',002h
	.db	'H',008h
	.db	'8',004h
	.db	000h

;
;
;	"LDIR" belépési pontja
;
LC413:	call	LCCCB			; az aktuális kimenet beállítása a nyomtatóra
;
;
;	"DIR" belépési pontja
;
LC416:	ld	(00D71h),a		; a saját '>' karakter mátrixának elsõ bájtja= 0FFh
	call	LCB44			; könyvtár/fájlmód beállítása, útvonalnév elemzése, IX által mutatott FCB inicializálása
	push	hl
	push	bc
	ld	hl,0C54Eh		; HL= a keresendõ opcionális paraméterek táblázatcíme
	call	LCBFD			; opcionális paraméterek feldolgozása
	call	z,LCA95			; ha nincs hiba, a hátralévõ karakterláncban szöveg keresése
	jr	nz,LC437		; ugrás, ha érvénytelen paraméter vagy további ismeretlen karakterek voltak
	ld	hl,00D7Ch
	set	3,(ix+006h)		; FCB1 keresési attribútumában kötetnév bit beállítása
	call	LC563			; kötetnév keresése és kiíratása (A=0)
	res	3,(ix+006h)		; FCB1 keresési attribútumában kötetnév bit törlése
LC437:	pop	bc
	pop	hl
	ret	nz			; visszatérés, ha érvénytelen a parancssor vagy FISH hiba történt
	exx
	bit	7,c			; opcionális flag bájt ellenõrzése
	jr	nz,LC447		; ugrás, ha "széles" megjelenítés (?)
	ld	a,c			; opcionális flag bájt A reg.-be
	and	0F3h			; flag-ek maszkolása (S és T opciók törlése)
	or	010h			; könyvtár-flag (?)
	ld	(00D6Fh),a		; flag bájt visszaírása
LC447:	ld	b,001h
	ld	a,(00D6Dh)		; A reg.= CLI karakteres output választás
	bit	0,a			; CLI puffer a kimenet ?
	jr	nz,LC456		; ugrás, ha igen
	ld	a,(00B73h)		; A reg.= videó üzemmód
	or	a
	jr	nz,LC45C		; ugrás, ha nem 2-színû mód
LC456:	ld	a,00Ch			; S és T opciók engedélyezése -> a fájl minden adata megjelenik
	ld	b,004h			; B'= az egy sorba kiírható könyvtárbejegyzések száma (csak "széles" mód esetén)
	jr	LC46B
;
LC45C:	dec	a
	jr	nz,LC46A		; ugrás, ha nem 4-színû mód
	ld	b,002h
	ld	a,c			; opcionális flag bájt A reg.-be
	and	004h			; T flag ellenõrzése
	jr	nz,LC46A		; ugrás, ha aktív
	or	008h			; egyébként S flag beállítása
	jr	LC46B
;
LC46A:	ld	a,c			; opcionális flag bájt A reg.-be
LC46B:	ld	(00D6Eh),a		; módosított flag bájt mentése
	ld	c,000h			; C' törlése (az egy sorba kiírt könyvtárbejegyzéseket számolja)
	exx
	ld	a,019h			; A reg.-be a szövegazonosító: "Directory of "
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	call	LCAB7			; parancssorban adott fájl kikeresése
	jr	z,LC480			; ugrás, ha nem volt hiba
	cp	0A1h			; .NOFIL hiba ellenõrzése
	ret	nz			; visszatérés, ha másféle hiba történt
	xor	a			; hibakód törlése
	scf				; CY=1
LC480:	ex	af,af'			; hibakód és flag-ek mentése
	call	LCD2D			; soremelés a választott output eszközön
	call	LCD2D			; + mégegyszer
	ld	hl,00C75h		; HL= 4 bájtos puffer címe bináris->decimális konverzióhoz
	ld	(hl),a			; puffer nullázása (A reg.= 00h)
	inc	hl			; itt számolja a könyvtárban lévõ fájlok összesített méretét
	ld	(hl),a
	inc	hl
	ld	(hl),a
	inc	hl
	ld	(hl),a
	ex	af,af'			; hibakód és flag-ek vissza
LC492:	jr	c,LC506			; ugrás, ha hiba volt
	call	LCBBE			; BC és DE beállítása az FCB adatterületekre
	call	LCDB0			; fájlnév kiírása FCB2-bõl az outputra
	ld	hl,00CCDh		; HL FCB2-ben a fájlméretre (+024h) mutat
	push	hl			; cím mentése
	ld	de,00C75h		; DE= 4 bájtos puffer címe bináris->decimális konverzióhoz
	call	LCF4E			; HL mutatta 4-bájtos bináris szám hozzáadása a pufferhez
	pop	de			; DE FCB2-ben a fájlméretre (+024h) mutat
	ld	a,(00D6Fh)		; A reg.= parancssorban megadott opcionális paraméterek flagbájtja
	and	080h
	jr	nz,LC4F1		; ugrás ha "széles" mód (W)
	call	LCDE3			; SPACE kiírása az outputra
	ld	c,(ix+043h)		; C= FCB2 attribútum bájtja
	bit	0,c			; ZF= "csak olvasható" bit
	ld	a,072h			; A reg.= 'r'
	call	LCDE1			; A reg.-ben lévõ karakter (ZF=0) vagy SPACE (ZF=1) kiírása
	bit	1,c			; ZF= "rejtett fájl"
	ld	a,068h			; A reg.= 'h'
	call	LCDE1			; A reg.-ben lévõ karakter (ZF=0) vagy SPACE (ZF=1) kiírása
	ld	a,(00D6Eh)		; A reg.= módosított opcionális flag-eket tartalmazó bájt
	bit	3,a
	jr	z,LC4D9			; ugrás, ha S nem aktív (nem kell fájlméretet kiírni)
	bit	4,(ix+043h)		; FCB2 attribútum bájt vizsgálata
	jr	nz,LC4D3		; ugrás, ha alkönyvtár
	ld	a,020h			; A reg.= bevezetõ nullák helyett kiírandó karakter (SPACE)
	call	LCEF5			; DE mutatta 4-bájtos szám kiírása decimális ASCII formátumban a választott outputra
	xor	a			; ZF=0
LC4D3:	ld	de,0C545h		; DE a "<dir>  " szövegre mutat
	call	nz,LCD48		; ha alkönyvtár, DE mutatta nullával lezárt karakterlánc kiírása a választott outputra
LC4D9:	ld	a,(00D6Eh)		; A reg.= módosított opcionális flag-eket tartalmazó bájt
	bit	2,a
	jr	z,LC4EC			; ugrás, ha T nem aktív (nem kell dátumot és idõt kiírni)
	ld	hl,00CC9h		; HL FCB2-ben a dátumra (+20h) mutat
	call	LCE66			; dátum kiírása az outputra
	ld	hl,00CC8h		; HL FCB2-ben az idõ felsõ bájtjára (+1Fh) mutat
	call	LCE25			; idõ kiírása az outputra (óra:perc)
LC4EC:	call	LCD2D			; soremelés
	jr	LC501			; ugrás, a folytatáshoz
;
LC4F1:	exx				; "széles" mód
	inc	c			; az adott sorba kiírt bejegyzések számának növelése
	ld	a,c
	sub	b
	jr	nz,LC4FB		; ugrás, ha még nem érte el a max. értéket
	ld	c,a			; C'= 00h
	call	LCD2D			; soremelés
LC4FB:	exx
	ld	a,01Eh			; A reg.-be a szövegazonosító: "    "
	call	nz,LCD42		; ha nem volt soremelés, az 1.lapon tárolt adott azonosítójú szöveg kiíratása
LC501:	call	LCB8F			; következõ könyvtárbejegyzés keresése FCB1 alapján
	jr	LC492			; ismétlés a következõ bejegyzés feldolgozásával
;
LC506:	ret	nz			; visszatérés, ha egy bejegyzést sem talált
	exx
	or	c			; C ellenõrzése (A reg.= 00h)
	call	nz,LCD2D		; soremelés, ha volt kiírás az adott sorban ("széles" mód)
	call	LCDE3			; SPACE kiírása az outputra
	ld	hl,00C75h		; HL= 4 bájtos szám puffer címe
	call	LCDE7			; elfoglalt lemezterület kiírása az outputra
	ld	a,01Bh			; A reg.-be a szövegazonosító: " in "
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	ld	hl,(00D69h)		; HL= a könyvtárban talált fájlok száma
	ld	a,01Ch			; A reg.-be a szövegazonosító: " file"
	call	LCDFA			; HL-ben adott szám kiírása a megadott szöveg kiséretében
	ld	a,01Dh			; A reg.-be a szövegazonosító: "  "
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	ld	b,(ix+007h)		; B= meghajtó sorszám FCB1-bõl
	ld	a,015h			; A reg.= lemezfoglaltsági információk beolvasása funkciókód
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba volt
	.db	03Eh			; a következõ bájttal: ld a,029h -> elfedi ADD HL,HL-t
LC531:	add	hl,hl			; HL (szabad klaszterek száma) szorzása a klaszterenkénti szektorszámmal
	srl	b			; B jobbra léptetése 1-el (klaszterenkénti szektorszám)
	jr	nz,LC531		; ugrás, ha nem nulla
	srl	h			; HL osztása 2-vel -> szabad szektorok száma
	rr	l
	call	LCEE8			; 16 bites bináris szám kiírása decimális ASCII formátumban a választott outputra
	call	LCCD6			; 'K' karakter kiírása az outputra
	ld	a,01Fh			; A reg.-be a szövegazonosító: " free"
	jp	LCD2A			; ugrás a befejezésre: az 1.lapon tárolt adott azonosítójú szöveg kiíratása soremeléssel
;
;
;	Alkönyvtárt megjelölõ szöveg
;
LC545:	.db	" <dir>  ",000h
;
;
;	DIR parancs opcionális paramétereinek táblázata
;
LC54E:	.db	'S',008h		; /S -> fájlméret kiírása
	.db	'T',004h		; /T -> fájl dátumának és idejének kiírása
	.db	'W',080h		; /W -> "széles" megjelenítés
LC554:	.db	'H',002h		; /H -> mûveletek engedélyezése rejtett fájlokon is
	.db	000h
;
;
;	"VOL" belépési pontja
;
LC557:	set	3,(ix+006h)		; FCB1 keresési attribútumában kötetnév bit beállítása
	call	LCB4E			; útvonalnév elemzése, IX által mutatott FCB inicializálása
	call	LCA95			; a hátralévõ karakterláncban szöveg keresése
	ret	nz			; visszatérés, ha további ismeretlen karakterek voltak
	ld	a,b			; A reg.= útvonalnévelemzés visszatérési jelzõbitjei (0.bit a lényeg)
;
;
;	Kötetnév keresése és kiíratása, vagy létrehozása
;	in:   A - funkcióválasztás  0.bit =1 -> kötetnév létrehozása   =0 -> kötetnév kiíratása
;	out:  A - hibakód
;
LC563:	call	LCBBE			; BC és DE beállítása az FCB adatterületekre
	and	001h			; A reg. ellenõrzése
	ld	a,006h			; funkciókód: fájl létrehozása
	jp	nz,LCB38		; ugrás a FISH funkció végrehajtására, ha a 0. bit 1 volt
	ld	a,004h			; funkciókód: elsõ keresése
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	cp	0A1h			; .NOFIL hiba ellenõrzése
	jr	z,LC578			; ugrás, ha a fájl nem található
	or	a
	ret	nz			; visszatérés, ha bármilyen más hiba történt
LC578:	ex	af,af'			; hibakód mentése
	ld	a,026h			; A reg.-ben az azonosító: "Volume in "
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	call	LCD36			; aktuális meghajtó betûjelének kiírása az output-ra FCB1-bõl
	ex	af,af'			; hibakód vissza
	or	a
LC583:	ld	a,027h			; A reg.-ben az azonosító: " has no name"
	jp	nz,LCD2A		; ha nem találta meg a kötetazonosítót, ugrás a befejezésre: szöveg kiírása soremeléssel 
	ld	a,028h			; A reg.-ben az újabb azonosító: " is "
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	ld	hl,00CBCh		; HL FCB2-ben az útvonalnév elemzés jelzõbitjeire mutat
	ld	(hl),000h		; jelzõbitek nullázása és egyben a fájlnevet lezáró nulla karakter
	ld	de,00CB1h		; DE FCB2-ben a fájlnévre mutat (talált fájlnév)
	call	LCD48			; nullával lezárt karakterlánc kiírása a választott outputra
	jp	LCD2D			; ugrás a befejezésre: soremelés kiírása
;
;
;	"DATE" belépési pontja
;
LC59B:	and	(hl)			; aktuális parancssori karakter ellenõrzése
	jr	nz,LC5FD		; ugrás, ha a parancssorban vannak további karakterek
	ld	a,01Bh			; A reg.= aktuális dátum beolvasása
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba volt
	push	hl			; funkció visszatérési értékeinek elmentése
	push	de
	push	bc
	ld	a,00Fh			; A reg.-ben az azonosító: "Current date is "
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	pop	bc			; C= nap a héten belül
	ld	b,000h
	ld	hl,LC667		; azonosítók táblázatának címe
	add	hl,bc
	ld	a,(hl)			; hét napjának megfelelõ azonosító A reg.-be
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	pop	de
	pop	hl			; dátum funkció visszatérési értékeinek helyreállítása a verembõl
	ld	bc,0F844h		; BC= -1980
	add	hl,bc			; HL= relatív évszám (1980-hoz képest)
	ld	a,d			; A reg.= hónap
	add	a,a
	add	a,a
	add	a,a
	add	a,a
	add	a,a			; A reg. balra léptetve 5-el
	rl	l			; relatív év 1-el balra léptetve, CY belép a 0. bitre
	or	e			; A reg.= 7..5.bit: hónap  4..0.bit: nap
	ld	d,l			; D= 7..1.bit: eltolt relatív év  0.bit: hónap felsõ bit
	ld	hl,00C76h		; HL= 4 bájtos puffer második bájtjának címe
	ld	(hl),d			; alsó szó felsõ bájtba év/hónap MSB
	dec	hl
	ld	(hl),a			; alsó szó alsó bájtba hónap LSB/nap, HL a puffer elejére mutat
	call	LCE66			; dátum kiírása az outputra
	call	LCD2D			; soremelés kiírása
LC5D3:	ld	a,(00D6Dh)		; A reg.= CLI karakteres output választás
	bit	0,a
	ld	a,000h			; hibakód törlése
	ret	nz			; visszatérés, ha a CLI puffer az output
	ld	a,010h			; A reg.-ben az azonosító: "Enter new date"
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	call	LCD51			; adatok beolvasása a parancssorból, a sor elején ':' jellel
	ret	nz			; visszatérés, ha hiba történt
	jr	nc,LC5EA		; ugrás, ha nem nyomtak ESC-et
	call	LCD2D			; soremelés kiírása
	ret				; visszatérés
;
LC5EA:	ld	a,(00BF5h)		; A reg.= a beolvasott parancssor hossza
	or	a
	ret	z			; visszatérés, ha nincs beolvasott karakter
	ld	hl,00BF6h		; HL= parancssori string kezdõcíme
	push	hl
	ld	c,a			; C= parancssori string hossza
	xor	a			; A reg.= 0
	ld	b,a			; B= 0
	add	hl,bc
	ld	(hl),a			; parancssori string végére záró nulla karakter elhelyezése
	pop	hl			; HL= parancssori string kezdõcíme
	call	LCC8C			; következõ kiértékelhetõ karakter olvasása a stringbõl
	ret	z			; visszatérés, ha elérte a string végét
LC5FD:	exx
	ld	a,01Bh			; A reg.= aktuális dátum beolvasása
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba volt
	exx
	ld	a,(iy-061h)		; A reg.= DTFORM (0D01Fh címrõl)
	add	a,a			; felsõ bit kiléptetése
	jr	nz,LC60D		; ugrás, ha a dátum formátuma nem a default
	ld	a,036h			; formátum kód: angol (balra léptetve 1-el)
LC60D:	add	a,a			; további léptetés balra 1-el
	ld	b,003h			; B= ciklusszámláló (felülíródik a LCC92-s rutinban, bug (!!!))
	push	af			; formátum kód mentése
	jr	LC61A
;
LC613:	push	bc
	call	LCC3D			; az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
	pop	bc
	jr	c,LC658			; ugrás, ha elérte az szöveg végét vagy nem speciális karakter volt az elsõ karakter
LC61A:	call	LCC92			; kétjegyû szám beolvasása HL mutatta stringbõl
	push	af			; hibakód a verembe
	ld	a,c			; beolvasott szám A reg.-be
	exx
	pop	bc			; hibakód B'-be
	ld	c,a			; C'= beolvasott szám
	pop	af			; A reg.= formátum kód
	rlca
	rlca				; forgatás 2-vel balra
	push	af			; elforgatott kód mentése
	inc	b
	dec	b
	jr	nz,LC646		; ugrás, ha sikertelen volt a számbeolvasás
	and	003h
	jr	z,LC646			; ugrás, ha az adott pozícióban a formátum 0
	dec	a
	jr	z,LC645			; ugrás, ha az adott pozíció a nap
	dec	a
	jr	z,LC643			; ugrás, ha az adott pozíció a hónap
	ld	a,c
	sub	050h			; A reg.= beolvasott szám - 80
	jr	nc,LC63B		; ugrás, ha nincs alulcsordulás
	add	a,064h			; A reg.= beolvasott szám - 80 + 100
LC63B:	ld	c,a			; C'= relatív év
	ld	b,000h
	ld	hl,007BCh		; HL'= 1980
	add	hl,bc			; HL'= abszolút év (>=1980)
	ld	c,d			; C'= FISH-tõl lekérdezett vagy korábban már beállított hónap
LC643:	ld	d,c			; hónap beállítása
	.db	00Eh			; a következõ bájttal: ld c,059h -> elfedi LD E,C -t
LC645:	ld	e,c			; nap beállítása
LC646:	exx
	djnz	LC613			; ismétlés 3-szor (?)
	call	LCC8C			; következõ kiértékelhetõ karakter olvasása a stringbõl
	jr	nz,LC658		; ugrás, ha van még hátra hasznos karakter
	pop	af			; verem kitakarítása
	exx
	ld	a,01Ch			; A reg.= aktuális dátum beállítása
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	ret	z			; visszatérés, ha nem volt hiba
	jr	LC65B			; ugrás a folytatásra
;
LC658:	pop	af			; verem kitakarítása
	ld	a,097h			; hibakód: .IDATE - érvénytelen dátum
LC65B:	ld	hl,00D6Dh		; CLI karakteres output választó változó címe
	bit	0,(hl)
	ret	nz			; visszatérés, ha CLI puffer a kimenet
	call	LCEBD			; hibaüzenet kiírása a választott karakteres outputra
	jp	LC5D3			; beolvasás megismétlése
;
;
;	Hét napjainak megfelelõ azonosítók az 1. lapon tárolt szövegekhez
;
LC667:	.db	017h,011h,012h,013h,014h,015h,016h

;
;
;	"TIME" belépési pontja
;
LC66E:	and	(hl)			; aktuális parancssori karakter ellenõrzése
	jr	nz,LC6B7		; ugrás, ha a parancssorban vannak további karakterek
	ld	a,01Dh			; A reg.= aktuális idõ beolvasása
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba volt
	ld	a,024h			; A reg.-ben az azonosító: "Current time is "
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	ld	a,l			; A reg.= perc
	add	a,a
	add	a,a			; A reg. balra léptetve 2-vel
	ld	b,003h			; újabb balra léptetés 3-szor
LC681:	add	a,a
	rl	h			; az A reg.-bõl kilépõ bitek beléptetése H-ba
	djnz	LC681
	ld	c,h			; C= 7..3.bit: óra  2..0.bit: perc felsõ 3 bit
	ld	hl,00C75h		; HL= 4 bájtos puffer címe bináris->decimális konverzióhoz
	ld	(hl),a			; puffer alsó bájtja 7..5.bit: perc alsó 3 bit
	inc	hl
	ld	(hl),c			; puffer felsõ bájtja óra/perc felsõ 3 bit
	call	LCE25			; idõ kiírása az outputra (óra:perc)
	call	LCD2D			; soremelés kiírása
LC693:	ld	a,(00D6Dh)		; A reg.= CLI karakteres output választás
	bit	0,a
	ld	a,000h			; hibakód törlése
	ret	nz			; visszatérés, ha a CLI puffer az output
	ld	a,025h			; A reg.-ben az azonosító: "Enter new time"
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	call	LCD51			; adatok beolvasása a parancssorból, a sor elején ':' jellel
	ret	c			; visszatérés, ha ESC-et nyomtak
	ret	nz			; visszatérés, ha hiba történt
	ld	hl,00BF5h		; HL= a beolvasott parancssor-string hosszára mutat
	ld	a,(hl)			; A reg.= parancssor-string hossza
	inc	hl			; HL a stringre mutat
	or	a
	ret	z			; visszatérés, ha nulla a hossz
	push	hl			; HL mentése
	ld	c,a
	xor	a			; A reg.= 00h
	ld	b,a
	add	hl,bc			; HL a string végére mutat
	ld	(hl),a			; záró nulla karakter elhelyezése
	pop	hl			; HL ismét a string elejére mutat
	call	LCC8C			; következõ kiértékelhetõ karakter olvasása a stringbõl
	ret	z			; visszatérés, ha nincs több karakter
LC6B7:	exx
	ld	a,01Dh			; A reg.= aktuális idõ beolvasása
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba volt
	exx
	call	LCC92			; kétjegyû szám beolvasása HL mutatta stringbõl
	jr	nz,LC6C8		; ugrás, ha hiba történt
	ld	a,c			; beolvasott szám A reg.-be
	exx
	ld	h,a			; H'= beolvasott szám (óra)
	exx
LC6C8:	call	LCC3D			; az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
	sbc	a,a
	jr	nz,LC6D1		; ugrás, ha elérte a szöveg végét vagy nem speciális karakter volt az elsõ karakter
	call	LCC92			; kétjegyû szám beolvasása HL mutatta stringbõl
LC6D1:	jr	nz,LC6D7		; ugrás, ha hiba történt
	ld	a,c
	exx
	ld	l,a			; L'= beolvasott szám (perc)
	exx
LC6D7:	call	LCC3D			; az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
	sbc	a,a
	jr	nz,LC6E0		; ugrás, ha elérte a szöveg végét vagy nem speciális karakter volt az elsõ karakter
	call	LCC92			; kétjegyû szám beolvasása HL mutatta stringbõl
LC6E0:	jr	nz,LC6E6		; ugrás, ha hiba történt
	ld	a,c
	exx
	ld	d,a			; D'= beolvasott szám (másodperc)
	exx
LC6E6:	call	LCC3D			; az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
	sbc	a,a
	jr	nz,LC6EF		; ugrás, ha elérte a szöveg végét vagy nem speciális karakter volt az elsõ karakter
	call	LCC92			; kétjegyû szám beolvasása HL mutatta stringbõl
LC6EF:	jr	nz,LC6F5		; ugrás, ha hiba történt
	ld	a,c
	exx
	ld	e,a			; E'= beolvasott szám (századmásodperc)
	exx
LC6F5:	call	LCC8C			; következõ kiértékelhetõ karakter olvasása a stringbõl
	call	LC1D3			; angol kisbetû nagybetûvé alakítása
	cp	041h
	jr	z,LC70E			; ugrás, ha 'A' betû (CY=0)
	cp	050h
	scf				; CY=1
	jr	z,LC70E			; ugrás, ha 'P' betû (CY=1)
	or	a
	exx
	jr	z,LC72E			; ugrás, ha záró nulla karakter volt
	.db	03Eh			; a következõ bájttal: ld a,0F1h -> elfedi POP AF -t
LC709:	pop	af
LC70A:	ld	a,096h			; hibakód: .ITIME - érvénytelen idõ
	jr	LC734			; ugrás a hibakezelésre
;
LC70E:	push	af			; CY mentése
	inc	hl			; HL a következõ karakterre mutat
	call	LCC8C			; következõ kiértékelhetõ karakter olvasása a stringbõl
	jr	nz,LC709		; ugrás, ha nem záró nulla karakter következett
	pop	af			; CY mutatja, hogy 'A' vagy 'P' volt a napszak
	exx
	ld	b,00Ch			; B'= 12
	ld	a,h			; A reg.= óra
	jr	c,LC726			; ugrás, ha délután ('P')
	cp	b
	jr	z,LC722			; ugrás, ha pont éji 12 óra
	jr	nc,LC70A		; ugrás, ha nagyobb 12 óránál és délelõtt ('A') volt megjelölve
	.db	0D2h			; a következõ bájtokkal: jp nc,L0026 -> elfedi LD H,000h -t
LC722:	ld	h,000h
	jr	LC72E
;
LC726:	or	a
	jr	z,LC70A			; ugrás, ha 0 óra és délután volt megjelölve
	cp	b
	jr	nc,LC72D		; ugrás, ha nagyobb vagy egyenlõ 12 órával
	add	a,b			; óra növelése 12-vel
LC72D:	ld	h,a			; H= 24 órás idõ
LC72E:	ld	a,01Eh			; A reg.= aktuális idõ beállítása
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	ret	z			; visszatérés, ha nem volt hiba
LC734:	ld	hl,00D6Dh		; CLI karakteres output választó változó címe
	bit	0,(hl)
	ret	nz			; visszatérés, ha CLI puffer a kimenet
	call	LCEBD			; hibaüzenet kiírása a választott karakteres outputra
	jp	LC693			; beolvasás megismétlése
;
;
;	"VAR" belépési pontja
;
LC740:	and	(hl)			; aktuális parancssori karakter ellenõrzése
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	z			; visszatérés, ha nincs több karakter a parancssorban
	call	LCC92			; kétjegyû szám beolvasása HL mutatta stringbõl
	ret	nz			; visszatérés, ha hiba volt
	call	LCCBD			; az elsõ speciális karaktert követõ karakter keresése, ha közben nincs záró nulla
	ret	nz			; visszatérés, ha nem volt speciális vagy záró nulla karakter
	or	(hl)			; az aktuális karakter vizsgálata
	jr	nz,LC761		; ugrás, ha nem záró nulla karakter
	ld	e,c			; E= a beolvasott kétjegyû szám (rendszerváltozó száma)
	ld	b,000h			; B= olvasási irány
	ld	a,01Ah			; A reg.= rendszerváltozó olvasása funkciókód
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba volt
	ld	l,d			; L= a változó aktuális értéke
	ld	h,a			; H= 00h
	call	LCEE8			; 16 bites bináris szám kiírása decimális ASCII formátumban a választott outputra
	call	LCD2D			; soremelés kiírása
	ret
;
LC761:	push	bc			; beolvasott kétjegyû szám a verembe (rendszerváltozó száma)
	ex	de,hl
	dec	de			; DE a hasznos karaktert megelõzõ pozícióra mutat
	ld	hl,LC795		; HL az "ON" és "OFF" szövegekre mutat
	ld	bc,00200h		; B= 002h (összehasonlítási hossz)  C= 000h
	call	LC1B9			; karakterláncok összehasonlítása
	jr	nc,LC776		; ugrás, ha megegyeznek
	inc	b			; B= 003h
	dec	c			; C= 0FFh
	call	LC1B9			; karakterláncok összehasonlítása
	jr	c,LC779			; ugrás, ha nem egyeznek meg
LC776:	inc	de			; DE= hasznos szöveg utolsó karakterére mutat (vagy +2 (ON) vagy +3 (OFF))
	djnz	LC776
LC779:	inc	de			; DE a beazonosított szöveg utánra vagy a be nem azonosított elejére mutat
	ex	de,hl			; HL-be a cím
	sbc	a,a
	jr	z,LC783			; ugrás, ha sikeresen beazonosította a szöveget
	call	LCC92			; egyébként, kétjegyû szám beolvasása HL mutatta stringbõl
	jr	nz,LC786		; ugrás, ha ez is sikertelen
LC783:	call	LCCBD			; az elsõ speciális karaktert követõ karakter keresése, ha közben nincs záró nulla
LC786:	pop	de			; E= rendszerváltozó száma
	ret	nz			; visszatérés, ha nem volt speciális vagy záró nulla karakter vagy sikertelen volt a paraméter azonosítása
	or	(hl)
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	nz			; visszatérés, ha nem záró nulla karaktert talált
	ld	b,0FFh			; B= írási irány
	ld	d,c			; D= rendszerváltozó új adata ( 000h (ON) vagy 0FFh (OFF) vagy a beolvasott kétjegyû szám)
	ld	a,01Ah			; A reg.= rendszerváltozó beállítása funkciókód
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	ret
;
;
;	Szövegkonstansok a rendszerváltozók beállításához
;
LC795:	.db	002h,"ON"
	.db	003h,"OFF"

;
;
;	"LTYPE" belépési pontja
;
LC79C:	call	LCCCB			; az aktuális kimenet beállítása a nyomtatóra
;
;
;	"TYPE" belépési pontja
;
LC79F:	xor	a			; "TYPE" mûvelet jelzése az 5.biten
	ld	(00D6Ch),a		; flag változó beállítása
	jr	LC7AB			; ugrás a folytatásra
;
;
;	"COPY" belépési pontja
;
LC7A5:	ld	a,020h			; "COPY" mûvelet jelzése az 5.biten
	ld	(00D6Ch),a		; flag változó beállítása
	xor	a
LC7AB:	call	LC8C7			; útvonalnév elemzése, helyreállítás ha nem device-ra hivatkozik
	push	hl			; parancssori string kezdõcíme a verembe
	push	bc			; útvonal jelzõbitek és záró karakter a verembe
	ld	hl,0C8C4h		; HL= opcionális paraméterek táblázata
	call	LCBEB			; opcionális paraméterek feldolgozása CY-tõl függõen
	jr	nz,LC800		; ugrás, ha érvénytelen paraméter
	call	LCA8A			; hibakód beállítása A reg.-ben, ha nincs megfelelõ útvonalnév megadva
	jr	nz,LC800		; ugrás, ha nem megfelelõ az útvonalnév
	exx
	ld	b,c			; B'= C'= opciós flag bájt másolata
	exx
	ex	de,hl			; HL - az utolsó feldolgozott parancssori karakterre mutat
	call	LCA03			; "TYPE" és "COPY" parancs végrehajtásának megkülönböztetése
	jr	nz,LC7D7		; ugrás, ha "COPY"
	push	hl			; parancssori pozíció mentése
LC7C7:	ld	a,(hl)			; utolsó feldolgozott karakter A reg.-be
	call	LCC5D			; A reg.-ben lévõ karakter kielemzése
	inc	hl			; HL= következõ karakter címe
	jr	c,LC7C7			; ugrás, ha SPACE vagy TAB
	jr	z,LC7D6			; ugrás, ha záró nulla karakter
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	pop	hl			; verem kitakarítása
	pop	bc
	pop	bc
	ret				; visszatérés (hiba)
;
LC7D6:	pop	hl			; HL az opcionális paraméterek utánra mutat
LC7D7:	call	LCBCA			; IX beállítása FCB3-ra, FCB3 inicializálása használatlan FCB-nek
	call	LCC8C			; következõ kiértékelhetõ karakter olvasása a stringbõl
	xor	a
	call	LCA03			; "TYPE" és "COPY" parancs végrehajtásának megkülönböztetése
	jr	nz,LC7E8		; ugrás, ha "COPY"
	exx
	ld	c,a			; C'= 000h
	exx
	jr	LC7F8			; ugrás a "TYPE" folytatására
;
LC7E8:	ld	c,a			; C= 000h
	call	LC8C7			; útvonalnév elemzése (eredmény FCB3-ban), parancssor helyreállítása, ha nem device-ra hivatkozik
	push	hl
	exx
	pop	de			; DE'= cél útvonalnév eleje
	exx
	ld	hl,LC8C6		; HL egy záró nulla bájtra mutat (nincs opciós paraméter)
	call	LCBEB			; opcionális paraméterek feldolgozása CY-tõl függõen
	jr	nz,LC800		; ugrás, ha érvénytelen paraméter
LC7F8:	call	LCA95			; hátralévõ karakterláncban paraméter keresése
	jr	z,LC800			; ugrás, ha nincs több paraméter
	pop	bc			; verem kitakarítása
	pop	hl
	ret				; visszatérés (hiba)
;
LC800:	ld	de,0FFA0h		; DE= -60h
	add	ix,de			; IX FCB1-re mutat (nem állítja ZF-et)
	pop	bc			; BC= útvonal jelzõbitek és záró karakter
	pop	hl			; HL= parancssori string kezdõcíme
	ret	nz			; visszatérés, ha ZF=0 (érvénytelen paraméter volt)
	exx
	ld	a,b			; A reg.= opciós paraméterek flagjai
	or	c			; össze VAGY-olás a másik opciós flag-ekkel
	ld	(00D6Fh),a		; eredmény tárolása a RAM változóban
	exx
	call	LCAB7			; parancssorban adott fájl kikeresése
	ret	nz			; visszatérés, ha hiba történt
	ld	hl,00D6Ch		; HL= "TYPE" és "COPY" megkülönböztetõ változó címe
	res	6,(hl)			; 6.bit törlése
LC818:	call	LCBBE			; BC és DE beállítása az FCB adatterületekre
	ex	de,hl			; HL FCB1-re mutat (keresési FCB)
	ld	e,c			; DE FCB2-re mutat (meghatározott FCB)
	ld	d,b
	ld	a,00Ch			; A reg.= fájl megnyitás funkciókód
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba történt
	exx
	ld	bc,(00BF0h)		; BC'= CLI puffer kezdõcíme
	ld	hl,(00BF2h)		; HL'= CLI puffer mérete
	ld	a,h			; HL' lefelé kerekítése n*512 bájtra
	and	0FEh
	ld	h,a
	ld	l,000h
	ld	a,08Ch			; hibakód: .NORAM - nincs elég memória
	ret	z			; visszatérés, ha a CLI puffer kisebb 512 bájtnál
	call	LCA03			; "TYPE" és "COPY" parancs végrehajtásának megkülönböztetése
	jr	nz,LC840		; ugrás, ha "COPY"
	ld	a,018h
	cp	h
	jr	nc,LC840		; ugrás, ha H'<= 24 ( a CLI puffer < 12kB)
	ld	h,a			; puffer méretének korlátozása
LC840:	exx
	call	LC8E3			; FCB2-ben adott nyitott forrásfájl olvasása és kiírása a képernyõre vagy másolása a célfájlba
	push	af			; hibakód mentése
	ld	de,00D09h		; DE= FCB4 címe (létrehozott cél fájl)
	ld	hl,00CD9h		; HL= FCB3 címe (prototípus FCB a cél fájl létrehozásához)
	push	hl
	pop	ix			; IX= FCB3 címe
	call	LCA03			; "TYPE" és "COPY" parancs végrehajtásának megkülönböztetése
	jr	z,LC8A6			; ugrás, ha "TYPE"
	bit	7,(ix+014h)		; FCB3-ban a +14h bájt vizsgálata
	jr	nz,LC8A6		; ugrás, ha nem lett létrehozva és megnyitva a cél fájl
	ld	a,00Dh			; A reg.= fájl lezárása funkciókód (FCB4-t)
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	ld	b,a			; hibakód mentése B-be
	pop	af			; A reg.= a másolás utáni hibakód
	jr	nz,LC863		; ugrás, ha volt hiba
	or	b			; fájl lezárása utáni hibakód A reg.-be és flag-ek beállítása
LC863:	push	af			; hibakód a verembe
	jr	z,LC870			; ugrás, ha egyébként nem volt hiba
	push	ix
	pop	hl			; HL= FCB3 címe
	ld	a,008h			; A reg.= törlés funkciókód
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	jr	LC8A6			; ugrás a folytatásra
;
LC870:	ld	a,(ix-01Dh)		; A reg.= FCB2 +13h bájtja
	set	5,a			; 5.bit=1 (archiválási attribútum bit)
	ld	(ix+043h),a		; módosított érték beírása FCB4 +13h bájtjára
	push	de			; DE= FCB4 címe
	ld	hl,00021h
	add	hl,de
	ex	de,hl			; DE= +021h bájt FCB4-ben (meghatározott FCB-ben az utolsó módosítás dátuma)
	ld	hl,0FF9Bh		; HL= -65h
	add	hl,de			; HL FCB2-ben a +01Ch bájtra mutat (nyitott FCB-ben az utolsó módosítás dátuma)
	push	hl			; cím mentése
	ldd				; 2 bájt másolása FCB2-bõl FCB4-be (cím csökkentéssel)
	ldd
	pop	hl
	inc	hl
	inc	hl			; HL FCB2-ben az utolsó módosítás idejére mutat
	ldd				; 2 bájt másolása FCB2-bõl FCB4-be (cím csökkentéssel)
	ldd
	pop	de			; DE= FCB4 címe
	push	ix
	pop	hl			; HL= FCB3 címe
	ld	a,00Bh			; A reg.= attribútumok változtatása (+ dátum és idõ is)
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	ld	b,a			; hibakód mentése B-be
	pop	af			; korábbi hibakód vissza
	jr	nz,LC89C		; ugrás, ha már volt hiba
	or	b			; attribútumok változtatása utáni hibakód A reg.-be és flag-ek beállítása
LC89C:	push	af			; hibakód a verembe
	ld	b,(ix+007h)		; B= FCB3-ból a meghajtó azonosító
	ld	c,a			; C= 00h (ha nem volt korábban hiba) -> csak pufferek törlése lesz
	ld	a,00Eh			; A reg.= pufferek törlése funkció
	call	z,LCB38			; ha korábban nem volt hiba, FISH funkció végrehajtása IX mentésével
LC8A6:	pop	af			; hibakód vissza
	ret	nz			; visszatérés, ha korábban volt hiba 
	call	LCA03			; "TYPE" és "COPY" parancs végrehajtásának megkülönböztetése
	jr	nz,LC8B3		; ugrás, ha "COPY"
	call	LC9FB			; CLI karakteres output választás megkülönböztetése
	call	z,LCD2D			; ha nem CLI puffer a kimenet, soremelés kiírása
LC8B3:	ld	de,0FFA0h		; DE= -60h
	add	ix,de			; IX FCB1-re mutat (keresési FCB)
	bit	5,(ix+013h)
	ret	z
	call	LCB8F			; következõ könyvtárbejegyzés keresése FCB1 alapján
	jp	nc,LC818		; ugrás, ha nem történt hiba
	ret
;
;
;	TYPE és COPY parancs opcionális paramétereinek táblázata
;
LC8C4:	.db	'H',002h
LC8C6:	.db	000h

;
;
;	Útvonalnév elemzése, helyreállítás ha nem device-ra hivatkozik
;	/megj.: a device kezelések nincsenek megvalósítva (ellentétben a pdf.-ben állítottakkal)/
;	in:   C - fájlnév flag (ld. FISH_01 funkció)
;	     DE - FCB1-re mutat
;	     HL - a parancssorban megadott útvonalnévre mutat
;	     IX - FCB-re mutat (FCB1 vagy FCB3)
;	out:  A - hibakód (0)
;	      B - útvonalnévelemzés visszatérési jelzõbitjei
;	      C - záró karakter
;	     DE - záró karakterre mutat
;	     HL - megõrzõdik
;	     IX - megõrzõdik
;	     CY - CY=1
;
LC8C7:	ex	af,af'
	ld	a,(hl)			; aktuális parancssori karakter beolvasása A reg.-be
	exx
	ld	l,a			; L'= beolvasott karakter
	exx
	call	LCB4E			; útvonalnév elemzése, IX által mutatott FCB inicializálása
	ld	a,c			; A reg.= záró karakter
	cp	03Ah
	jr	nz,LC8D9		; ugrás, ha nem ':' (nem device volt megadva)
	ld	(de),a			; záró karakter visszaírása
	exx
	ld	a,l			; elsõ parancssori karakter vissza A reg.-be
	exx
	ld	(hl),a			; parancssori karakter visszaírása a string elejére
LC8D9:	xor	a			; A reg.= 000h
	scf				; CY=1
	set	7,(ix+014h)		; FCB1-ben a +14h bájt legfelsõ bit beállítása
	ld	(ix+013h),b		; útvonalnévelemzés visszatérési jelzõbitjeinek elmentése FCB1-be
	ret
;
;
;	FCB2-ben adott nyitott forrásfájl olvasása és kiírása a képernyõre ("TYPE") vagy
;	másolása adott útvonalon lévõ, FCB3-ban definiált létrehozandó fájlba
;	/megj.: a mûveletek után mind a forrás mind a cél fájl FCB-je nyitott marad/
;	in:/ DE - FCB2-re mutat (nyitott meghatározott FCB) /
;	   / HL - FCB1-re mutat (keresési FCB)              /
;	     BC'- CLI puffer kezdõcíme
;	     DE'- cél útvonalnév eleje
;	     HL'- CLI puffer mérete
;	     IX - FCB1-re mutat
;	out:  A - hibakód
;	     IX - FCB1-re mutat
;
LC8E3:	call	LCBBE			; BC és DE beállítása az FCB adatterületekre
	set	7,(ix+074h)		; FCB3 +14h bájtjának 7.bitje=1 (nincs még létrehozva a cél fájl)
	bit	5,(ix+013h)		; FCB1-ben az útvonalnév flag-ek ellenõrzése
	jr	z,LC8FC			; ugrás, ha az utolsó elem nem többértelmû
	scf
	call	LC9FB			; CLI karakteres output választás megkülönböztetése
	jr	nz,LC8FC		; ugrás, ha CLI puffer a kimenet
	call	LCDB0			; fájlnév kiírása az outputra FCB2-bõl (aktuális forrás fájl neve)
	call	LCD2D			; soremelés kiírása
LC8FC:	xor	a			; A reg.= 000h  ZF=1
LC8FD:	ex	af,af'
	exx
	push	hl
	exx
	pop	bc			; BC= CLI puffer mérete
	ld	a,00Fh			; A reg.= olvasás fájlból funkciókód
	call	LC9E2			; FISH adatátvitel végrehajtása a CLI pufferen
	ret	nz			; visszatérés, ha hiba volt (kivéve .EOF, ilyenkor A=00h A'=.EOF)
	ld	de,00060h
	add	ix,de			; IX FCB3-ra mutat
	call	LCA03			; "TYPE" és "COPY" parancs végrehajtásának megkülönböztetése
	jr	nz,LC93A		; ugrás, ha "COPY"
	ld	l,c			; HL= olvasott bájtok száma
	ld	h,b
	exx
	push	bc
	exx
	pop	de			; DE= CLI puffer kezdõcíme
LC918:	ld	a,h
	or	l
	jp	z,LC9D5			; ugrás, ha az összes olvasott bájtot feldolgozta
	ld	a,(de)			; A reg.= elsõ olvasott bájt
	cp	01Ah
	jr	nz,LC929		; ugrás, ha nem CTRL-Z (fájl vége jelzés)
	xor	0FEh			; A reg.= 0E4h (nem definiált hibakód)
	ex	af,af'			; hibakód és flag-ek mentése
	xor	a			; ZF=1
	jp	z,LC9D5			; ugrás, ha ZF=1 (? bug)
LC929:	inc	de			; DE a következõ olvasott karakterre mutat
	dec	hl			; bájtok számának csökkentése
	call	LC9FB			; CLI karakteres output választás megkülönböztetése
	call	z,LCCD8			; ha nem CLI puffer, karakter kiírása a választott outputra
	ld	a,(0DFF4h)		; A reg.= STOP_FLAG másolata
	or	a
	jr	z,LC918			; ugrás az ismétléshez, ha nem nyomtak CTRL-ESC-t
	ld	a,0F5h			; hibakód: .STOP - CTRL-ESC-t nyomtak
	ret
;
LC93A:	bit	7,(ix+014h)		; FCB3 +14h bájtjának vizsgálata
	jp	z,LC9CD			; ugrás, ha nulla (a cél fájl már létrehozva és megnyitva)
	push	bc			; BC= olvasott bájtok száma
LC942:	ld	hl,00D83h
	ex	de,hl			; DE= 00D83h (átmeneti puffer címe)
	push	de
	ld	hl,0FF5Eh		; HL= -0A2h
	add	hl,de			; HL= FCB3-ban a fájlnév címe
	push	hl			; cím kétszer a verembe
	push	hl
	ld	bc,0000Dh		; 13 bájt mozgatása lesz
	ldir				; adatok másolása a 00D83h címre
	pop	de			; DE= FCB3-ban a fájlnév címe
	ld	hl,0FFD0h		; HL= -30h
	add	hl,de			; HL= FCB2-ben a fájlnév címe
	ld	b,00Bh			; B= 11 ciklus lesz (fájlnév hossza)
LC959:	ld	a,(de)			; FCB3 fájlnevének karakterei A reg.-be
	cp	03Fh			; összehasonlítás '?'-el
	jr	nz,LC960		; ugrás, ha nem joker karakter van a fájlnév adott pozíciójában
	ld	a,(hl)
	ld	(de),a			; FCB3-ban a kérdõjel felülírása az FCB2 azonos pozíciójában lévõ karakterrel
LC960:	inc	hl			; mutatók növelése
	inc	de
	djnz	LC959			; ismétlés, a teljes fájlnévre
	call	LCBBE			; BC és DE beállítása az FCB adatterületekre (FCB4 és FCB3)
	exx
	push	de
	exx
	pop	hl			; HL= cél útvonalnév eleje (vagy keresési FCB a második próbálkozásnál)
	bit	6,(ix-060h)		; FCB1 0. bájtjának vizsgálata
	jr	z,LC976			; ugrás, ha nulla a 6. bit (?)
	ld	a,0FFh
	ld	(0DFF3h),a		; RAM változó beállítása 0FFh-ra
LC976:	ld	a,006h			; A reg.= fájl létrehozása funkciókód
	push	hl			; HL mentése
	ld	hl,00D6Ch		; HL= flag bájt címe
	bit	6,(hl)			; 6.bit vizsgálata
	set	6,(hl)			; 6.bit beállítása
	pop	hl			; HL= cél útvonalnév eleje
	jr	nz,LC9B4		; ugrás, ha a 6.bit=1 volt (már volt egy próbálkozás)
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	jr	z,LC9B9			; ugrás, ha nem volt hiba
	cp	09Ch			; .DIRX hiba ellenõrzése
	jr	nz,LC9C3		; ugrás, ha nem .DIRX hiba volt
	bit	5,(ix+013h)		; FCB3-ban az útvonalnév jelzõbitek (v. attribútum bájt) ellenõrzése
	jr	nz,LC9C3		; ugrás, ha többértelmû az utolsó elem (visszatérés hibajelzéssel)
	ld	hl,00060h
	add	hl,de			; HL FCB5-re mutat
	push	hl
	exx
	pop	de			; DE' FCB5-re mutat (keresési FCB)
	exx
	ex	de,hl			; DE= FCB5 címe   HL= FCB3 címe (a létezõ könyvtár keresési FCB-je)
	ld	bc,00030h
	ldir				; a teljes FCB3 átmásolása FCB5-be
	call	LCB75			; FCB3 és FCB4 tartalmának felcserélése, FCB3 fájlnevének kitöltése kérdõjelekkel
	ld	a,(ix+073h)		; A reg.= FCB5 +13h bájtja
	or	b			; (?) B= 0Dh (FCB4 címének felsõ bájtja)
	ld	(ix+013h),a		; módosított bájt beállítása FCB3 azonos pozíciójába
	ld	a,(ix+074h)		; A reg.= FCB5 +14h bájtja
	ld	(ix+014h),a		; bájt átmásolása FCB3 azonos pozíciójába
	pop	de			; verem kitakarítása
	pop	hl
	jr	LC942			; ismétlés (most a fájlt hozza létre a könyvtáron belül)
;
LC9B4:	call	LCB38			; FISH funkció végrehajtása IX mentésével
	jr	nz,LC9C3		; ugrás, ha hiba volt
LC9B9:	ld	hl,00030h
	add	hl,de
	ex	de,hl			; DE= FCB4 címe (létrehozott cél fájl meghatározott FCB-je)  HL= FCB3 címe (keresési FCB)
	ld	a,00Ch			; A reg.= fájl megnyitása funkció
	call	LCB38			; FISH funkció végrehajtása IX mentésével
LC9C3:	pop	de			; DE= FCB3-ban a fájlnév címe
	pop	hl			; HL= FCB3-ból kimásolt fájlnév címe
	ld	bc,0000Dh
	ldir				; kimásolt bájtok visszamásolása FCB3-ba (pl. joker karakterek miatt)
	pop	bc			; BC= forrásból olvasott bájtok száma
	or	a
	ret	nz			; visszatérés, ha hiba történt
LC9CD:	res	7,(ix+014h)		; FCB3-ban +14h bájt 7.bit-jének törlése
	call	LC9E0			; fájl írása a CLI pufferbõl (FCB4-ben megnyitott fájlba)
	ret	nz			; visszatérés, ha hiba történt
LC9D5:	ld	de,0FFA0h		; DE= -60h
	add	ix,de			; IX FCB1-re mutat
	ex	af,af'			; elmentett hibakód visszaállítása (00h vagy .EOF vagy 0E4h)
	jp	z,LC8FD			; ismétlés, amíg nincs vége a fájlnak
	xor	a			; hibakód törlése
	ret
;
;
;	Fájl írása a CLI pufferbõl
;
LC9E0:	ld	a,010h			; A reg.= írás fájlba funkciókód
;
;
;	FISH adatátvitel végrehajtása a CLI pufferen
;	/megj. fájl vége esetén a hibakódot A'-be írja, A-ban nullát ad vissza/
;	in:   A - FISH funkciókód (0Fh -olvasás v. 10h - írás)
;	     BC - átviteli hossz
;	     BC'- CLI puffer kezdõcíme
;	     IX - FCB1-re (v. FCB3-ra) mutat
;	out:  A - hibakód
;	      A'- fájl vége esetén .EOF hibakódot tartalmazza (ilyenkor A= 00h, F' is beállítva)
;	     BC - átvitt bájtok száma
;
LC9E2:	push	bc			; BC mentése
	call	LCBBE			; BC és DE beállítása az FCB adatterületekre
	ld	e,c			; DE= a megnyitott FCB2 (v. FCB4) címe
	ld	d,b
	pop	bc			; BC vissza
	exx
	push	bc
	exx
	ex	(sp),ix			; IX= CLI puffer kezdõcíme, régi érték a verembe
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	pop	ix			; IX helyreállítása
	ret	z			; visszatérés, ha nem volt hiba
	cp	0ECh
	ret	nz			; visszatérés, ha nem .EOF hiba
	or	a
	ex	af,af'			; hibakód és flag-ek mentése AF'-be
	xor	a			; hibakód törlése
	ret
;
;
;	CLI karakteres output választás megkülönböztetése
;	in:  -
;	out: ZF - ZF=1 ha képernyõ v. nyomtató   ZF=0 ha CLI puffer
;
LC9FB:	push	hl			; HL mentése
	ld	hl,00D6Dh		; HL= CLI karakteres output választás változó
	bit	0,(hl)			; 0. bit vizsgálata
	pop	hl			; HL vissza
	ret
;
;
;	"TYPE" és "COPY" parancs végrehajtásának megkülönböztetése
;	in:  -
;	out: ZF - ZF=1 ha "TYPE" v. "LTYPE"  ZF=0 ha "COPY"
;
LCA03:	push	hl			; HL mentése
	ld	hl,00D6Ch		; "TYPE" és "COPY" megkülönböztetõ változó
	bit	5,(hl)			; bit vizsgálata
	pop	hl			; HL vissza
	ret
;
;
;	"CLS" belépési pontja
;
LCA0B:	and	(hl)
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	nz			; visszatérés, ha még van hátra karakter
	ld	a,(00D6Dh)		; A reg.= CLI karakteres output választás
	and	001h
	ld	a,000h
	ret	nz			; visszatérés, ha buffer a kimenet
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C767h)
;
	.dw	0C767h			; eredeti memórialapozás (P_SAVE) és INT vektor visszaállítása
;
	rst	30h			; MOPS funkcióhívás
;
	.db	005h			; képernyõtörlés
;
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C741h)
;
	.dw	0C741h			; memórialapozás mentése, saját megszakítási rutin beállítása
;
	ret
;
;
;	"DOS" belépési pontja
;
LCA24:	and	(hl)
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	nz			; visszatérés, ha még van hátra karakter
	ld	hl,0DFF2h
	ld	a,(hl)			; A reg.= VT-DOS cartridge flagbájt
	or	a
	ld	a,08Bh			; hibakód: .NCART - nincs VT-DOS programmodul
	ret	nz			; visszatérés, ha flagbájt nem nulla
	ld	a,(00D6Dh)		; A reg.= CLI karakteres output választás
	bit	0,a
	jr	nz,LCA41		; ugrás, ha buffer a kimenet
	push	hl
LCA38:	ld	a,020h			; A reg. a "Enter VT-DOS (Y/N)? " szöveg-azonosítót tartalmazza
	call	LC30C			; adott azonosítójú szöveg kiíratása, várakozás 'Y' vagy 'N'-re
	jr	nc,LCA38		; ismétlés, ha nem 'Y'-t vagy 'N'-t nyomtak
	pop	hl
	ret	nz			; visszatérés, ha 'N'-t választottak
LCA41:	dec	(hl)
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C353h)
;
	.dw	0C353h			; VT-DOS cartridge indítása (már nem tér vissza)

;
;
;	"HELP" belépési pontja
;
LCA47:	and	(hl)
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	nz			; visszatérés, ha még van hátra karakter
	ld	a,023h			; A reg.= szövegazonosító: "Press ESC to exit CLI.\r\nCommands are:\r\n"
	call	LCD2A			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása soremeléssel
	ld	a,(00D6Dh)		; A reg.= CLI karakteres output választás
	rrca				; A reg. 0.bit CY-be
	jr	c,LCA5B			; ugrás, ha a CLI puffer az output (64 karakter/sor lesz)
	ld	a,(00B73h)		; A reg.= videó üzemmód
	sub	001h
LCA5B:	ld	a,040h			; A reg.= 64
	jr	c,LCA63			; ugrás, ha 2-színû mód
	rrca				; A reg.= A reg. / 2 = 32
	jr	z,LCA63			; ugrás, ha 4-színû mód
	rrca				; A reg.= A reg. / 2 = 16
LCA63:	ld	e,a			; E= soronkénti karakterek száma
	ld	d,000h			; D= aktuális soron belüli karakterpozíció
	ld	hl,0C1DCh		; HL= CLI parancs-azonosítók táblázata
LCA69:	ld	a,(hl)			; következõ azonosító hosszbájtja A reg.-be
	or	a
	jp	z,LCD2D			; ha nulla (táblázat vége), ugrás a soremelés kiírásra, majd visszatérés a hívóhoz
	inc	a
	add	a,d			; A reg.= kiírandó azonosító utáni karakterpozíció
	cp	e			; összehasonlítás a sor hosszával
	ld	a,d			; kezdõ karakterpozíció A reg.-be
	call	nc,LCD2D		; ha nem fér ki a teljes azonosító, akkor soremelés
	ld	d,a			; D=00h ha soremelés volt, vagy az eredeti pozíció, ha nem volt soremelés
	ld	b,(hl)			; B= azonosító hossza
	inc	hl			; HL az azonosítóra mutat
LCA78:	ld	a,(hl)			; aktuális karakter A reg.-be
	call	LCCD8			; karakter kiírása a választott outputra
	inc	d			; karakter pozíció növelése
	inc	hl			; HL az azonosító következõ karakterére mutat
	djnz	LCA78			; ismétlés az összes karakterre
	ld	a,020h			; A reg.= SPACE
	call	LCCD8			; karakter kiírása a választott outputra
	inc	d			; karakter pozíció növelése
	inc	hl			; az azonosító utáni rutincímek átlépése
	inc	hl
	jr	LCA69			; ismétlés a következõ azonosító kiírásával


;
;-----------------------------------------------------
;	CLI általános parancs-végrehajtási segédrutinok
;-----------------------------------------------------
;

;
;
;	Hibakód beállítása A reg.-ben, ha nincs megfelelõ útvonalnév megadva
;	in:   B - útvonalnév-elemzés visszatérési jelzõbitjei
;	out:  A - hibakód
;
LCA8A:	ld	a,b			; útvonalnév-elemzés jelzõbitjei A reg.-be
	and	005h			; van specifikált meghajtó név (2.bit) és a meghajtó néven kívül vannak más elemek is(0.bit)
	sub	001h
	sbc	a,a			; A reg. = 0FFh ha a két bit közül egyik sem volt 1 (egyébként 000h)
	and	08Dh			; A reg. = hibakód (.INP - érvénytelen számú paraméter), ha az elõbb 0FFh volt
	ret
;
;	Hátralévõ karakterláncban paraméter keresése
;	ZF jelzi a regiszteek állapotát:
;	  ZF=1 -> C reg.-ben van az elsõ karakter
;	  ZF=0 -> az elsõ karaktert DE mutatta címrõl be kell olvasni
;
LCA93:	jr	nz,LCAA0		; ugrás, ha DE címrõl kell olvasni az elsõ karaktert
;
;
;	Hátralévõ karakterláncban paraméter keresése
;	in:   C - elsõ ellenõrzendõ karakter
;	     DE - a karakterláncra mutat
;	out:  A - hibakód (volt még paraméter)
;	      C - utoljára kiolvasott karakter
;	     DE - a következõ karakterre mutat a karakterláncban
;
LCA95:	ld	a,c
LCA96:	inc	de			; karaktermutató növelése
	call	LCC5D			; A reg.-ben lévõ karakter kielemzése
	jr	c,LCAA0			; ugrás, ha SPACE vagy TAB karakter
	ret	z			; visszatérés, ha záró nulla karakter
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret
;
LCAA0:	ld	a,(de)			; következõ karakter A reg.-be
	ld	c,a			; karakter C-be is
	jr	LCA96			; ellenõrzés ismétlése
;
;
;
;	Szöveg átmásolása SPACE karakterek kihagyásával
;	in:   A - a beírt elsõ karakter, ha LCAAA címen lép be
;	      B - átmásolandó szöveg hossza
;	     HL - forrás
;	     DE - cél
;	out:  A - utolsó átmásolt karakter
;	     DE,HL - a szövegek végére mutatnak
;
LCAA4:	ld	a,(hl)			; következõ karakter beolvasása
	inc	hl
	cp	020h
	jr	z,LCAAC			; ugrás, ha HL mutatta címen SPACE karakter található
LCAAA:	ld	(de),a			; egyébként másolás a cél területre
	inc	de
LCAAC:	djnz	LCAA4			; ciklus ismétlése B reg.-ben adott számszor
	ret
;
;	Ide ugrik pl. könyvtártörlés esetén
;
LCAAF:	ex	af,af'			; CY ismételt mentése
	pop	hl			; verem kitakarítása
	ld	hl,00D6Fh		; HL a parancssorban megadott opcionális paraméterek flagbájtjára mutat
	set	4,(hl)			; 4. bit (?) beállítása
	ret				; visszatérés (avagy ugrás a veremben elhelyezett rutin címére)
;
;
;	Parancssorban adott fájl kikeresése
;	in:  B - útvonalnévelemzés visszatérési jelzõbitjei
;	    HL - útvonalnév string
;	     F'- CY=1 ha könyvtártörlés
;	out:  A - hibakód
;	     BC - FCB2-re mutat
;	     DE - FCB1-re mutat
;	     CY - 1- hiba történt
;
LCAB7:	ld	de,LCB97		; DE= visszatérési hibakezelõ rutin címe
	push	de			; cím elhelyezése a verembe (mindig ezen keresztül tér vissza)
	push	bc
	ld	bc,00000h
	ld	(00D69h),bc		; számláló (?) nullázása
	call	LCBBE			; BC és DE beállítása az FCB adatterületekre
	call	LCB36			; elsõ keresése FISH funkció meghívása
	ex	af,af'			; korábban elmentett CY flag visszaállítása
	jr	c,LCAAF			; ugrás, ha könyvtártörlés van (RMDIR)
	ex	af,af'			; CY ismételt mentése
	ex	de,hl			; HL-keresési FCB címe  DE-útvonalnév string
	pop	bc			; BC-be a belépéskori értéke
	ld	c,000h
	jr	z,LCAD8			; ugrás, ha kereséskor nem történt hiba
	cp	0A1h			; .NOFIL hiba ellenõrzése
	scf
	jr	nz,LCB24		; ugrás, ha nem .NOFIL hiba
LCAD8:	ld	hl,00D71h		; HL= a saját '>' karakter mátrixának kezdõcíme
	ld	c,(hl)			; a karaktermátrix elsõ sora C-be
	jr	c,LCB24			; ugrás, ha korábban .NOFIL hiba volt
	scf
	bit	5,b			; jelzõbitek ellenõrzése
	jr	nz,LCB24		; ugrás, ha az útvonalnév utolsó eleme többértelmû
	bit	4,(ix+043h)		; FCB2-ben az attribútum bájt (+13h) vizsgálata
	jr	z,LCB24			; ugrás, ha nem alkönyvtár
	ld	a,c
	or	a
	jr	z,LCB24			; ugrás, ha a karakter-mátrix elsõ bájtja 0
	push	de			; regiszterek mentése
	push	bc
	ld	c,b			; jelzõbitek C-be
	dec	de			; útvonalnév string-mutató csökkentése
LCAF1:	ld	a,(de)			; aktuális karakter beolvasása
	inc	de			; mutató növelése
	or	a
	jr	nz,LCAF1		; ismétlés, amíg nem érte el a záró nulla bájtot
	dec	de			; DE az utolsó "hasznos" karakterre mutat
	bit	6,c			; az utolsó elem "." vagy ".." ?
	jr	z,LCB0A			; ugrás ha nem
	bit	7,c			; az utolsó elem ".." ?
	jr	z,LCB1D			; ugrás, ha nem
LCAFF:	dec	de			; útvonalnév mutató csökkentése
	ld	a,(de)
	cp	05Ch			; '\' ellenõrzése
	jr	z,LCB1D			; ugrás, ha '\' jel
	or	a
	jr	z,LCB1D			; ugrás, ha záró nulla karakter
	jr	LCAFF			; ismétlés a teljes utvonalnév átvizsgálásáig
;
LCB0A:	ld	hl,00CB1h		; HL az FCB2-n belül a fájlnévre mutat (forrás) (a keresés által talált fájl)
	ld	a,05Ch			; A reg.= '\' (kezdõ karakter)
	ld	b,009h			; max. 9 karaktert másol
	call	LCAAA			; szöveg átmásolása SPACE karakterek kihagyásával DE címre
	bit	4,c			; jelzõbitek vizsgálata
	ld	a,02Eh			; A reg.= '.' (kezdõ karakter)
	ld	b,004h			; max. 4 karaktert másol
	call	nz,LCAAA		; ha van fájlnév kiterjesztés, szöveg átmásolása SPACE karakterek kihagyásával DE címre
LCB1D:	xor	a
	ex	de,hl
	ld	(hl),a			; útvonalnév aktuális pozíciójába záró nulla bájt elhelyezése
	inc	hl
	ld	(hl),a			; a következõ címet is kinullázza
	pop	bc			; elmentett regiszterek visszaállítása
	pop	de
LCB24:	push	af			; flag-ek és keresés hibakódjának mentése
	inc	c
	dec	c			; saját '>' karaktermátrix elsõ bájtjának vizsgálata
	call	nz,LC2C7		; ha nem nulla, aktuális meghajtó betûjelének és DE mutatta útvonalstringnek kiírása az output-ra
	call	LCBBE			; BC és DE beállítása az FCB adatterületekre
	pop	af			; keresés hibakód és flag-ek vissza
	ret	c			; visszatérés, ha korábban hiba volt
	call	LCB75			; FCB1 és FCB2 tartalmának felcserélése, FCB1 fájlnevének kitöltése kérdõjelekkel
	set	5,(ix+013h)		; az "utolsó elem többértelmû" jelzés FCB1-ben (?)
;
LCB36:	ld	a,004h			; A reg.= "elsõ keresése" funkciókód
;
;	FISH funkció végrehajtása IX mentésével
;
LCB38:	push	ix
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0CD46h)
;
	.dw	0CD46h			; FISH funkció végrehajtása 
;
	pop	ix
	ret	z			; visszatérés, ha nem volt hiba
	scf				; egyébként CY=1
	ret
;
;
;	Könyvtár/fájlmód beállítása (?), útvonalnév elemzése, IX által mutatott FCB inicializálása
;	in:   CY - 1: könyvtártörlés  0: fájltörlés
;	out: AF' - CY a másodlagos flag-regiszterbe kerül
;
LCB44:	jr	nc,LCB4D		; ugrás, ha fájlmûvelet (pl. DEL)
	push	hl
	ld	hl,00D6Bh
	set	4,(hl)			; jelzés (?)
	pop	hl
LCB4D:	ex	af,af'			; CY flag mentése (fájl/könyvtár jelzés)
;
;
;	Útvonalnév elemzése, IX által mutatott FCB inicializálása
;	(FCB-ben lévõ fájlnév kitöltése joker karakterekkel, ha nem volt megadva)
;	in:   C - fájlnév flag (ld. FISH_01 funkció)
;	     DE - FCB1-re mutat
;	     HL - a parancssorban megadott útvonalnévre mutat
;	     IX - FCB-re mutat (FCB1 vagy FCB3)
;	out:  A - hibakód (0)
;	      B - útvonalnévelemzés visszatérési jelzõbitjei
;	      C - záró karakter
;	     DE - záró karakterre mutat
;	     HL - megõrzõdik
;	     IX - megõrzõdik
;
LCB4E:	ld	a,001h			; A reg.= 01h - Útvonalnév-string elemzése
	call	LCB38			; FISH funkció végrehajtása IX mentésével
	ld	a,b
	and	018h			; visszatérési jelzõbitek ellenõrzése
	jr	nz,LCB70		; ugrás, ha az utolsó elem fájlnév vagy fájlnév kiterjesztés
;
;	FCB1 fájlnevének kitöltése kérdõjelekkel (joker karakterek)
;	in:   B - visszatérési jelzõbitek
;	out:  A - hibakód (0)
;	      B - visszatérési jelzõbitek
;	     DE,HL - megõrzõdik
;
LCB58:	push	bc
	push	de
	call	LCBBE			; BC és DE beállítása
	ld	a,008h
	add	a,e			; DE= DE+8 (fájlnév az FCB1-ben)
	ld	e,a
	jr	nc,LCB64		; ugrás, ha nincs átvitel az alsó 8 bitrõl
	inc	d
LCB64:	ld	a,03Fh			; A reg.= '?'
	ld	b,00Bh			; 11 karakter lesz
LCB68:	ld	(de),a
	inc	de
	djnz	LCB68			; FCB1-beli fájlnév kitöltése kérdõjelekkel
	pop	de
	pop	bc
	set	5,b			; az utolsó elem "többértelmû" jelzés
LCB70:	ld	(ix+013h),b		; jelzõbitek mentése az FCB1 nem használt bájtjára
	xor	a
	ret
;
;	FCB1 és FCB2 tartalmának felcserélése, FCB1 fájlnevének kitöltése kérdõjelekkel
;	in:  IX - FCB1 (v. FCB3) címe
;	out:  A - hibakód (0)
;	     BC - FCB2-re mutat
;	     DE - FCB1-re mutat
;
LCB75:	call	LCBBE			; BC és DE beállítása az FCB adatterületekre
	push	de			; regiszterek mentése
	push	bc
	ld	l,c			; HL= FCB2 címe
	ld	h,b
	ld	b,030h			; B= egy FCB hossza
LCB7E:	ld	a,(de)			; FCB1 aktuális bájtja A reg.-be
	ld	c,(hl)			; FCB2 aktuális bájtja C reg.-be
	ld	(hl),a			; FCB1 bájtjának másolása FCB2-be
	ld	a,c
	ld	(de),a			; FCB2 bájtjának másolása FCB1-be
	inc	hl			; mutatók növelése
	inc	de
	djnz	LCB7E			; ismétlés a teljes FCB-kre
	pop	hl			; HL= FCB2 kezdõ címe
	pop	de			; DE= FCB1 kezdõ címe
	call	LCB58			; FCB1 fájlnevének kitöltése kérdõjelekkel (joker karakterek)
	ld	c,l			; BC= FCB2 kezdõ címe
	ld	b,h
	ret
;
;
;	Következõ könyvtárbejegyzés keresése FCB1 alapján
;	in: -
;	out:  A - hibakód
;	     CY - 1: ha bármilyen hiba történt
;	     ZF - 1: már volt talált bejegyzés (ilyenkor A= 00h)
;
LCB8F:	call	LCBBE			; BC és DE beállítása az FCB adatterületekre
;
;
;	Hibakezelés, keresés ismétlése, ha a fájlt nem sikerült megtalálni
;	in: -
;	out:  A - hibakód
;	     CY - 1: ha bármilyen hiba történt
;	     ZF - 1: már volt talált bejegyzés (ilyenkor A= 00h)
;
LCB92:	ld	a,005h			; A reg.= "következõ keresése" funkciókód
	call	LCB38			; FISH funkció végrehajtása
LCB97:	or	a			; hibakód ellenõrzése, CY=0
	call	z,LCC23			; ha nem volt hiba, belsõ flag-ek ellenõrzése FCB2-n
	jr	c,LCB92			; ugrás, ha a flag-eknek nem felel meg
	ld	hl,(00D69h)
	jr	nz,LCBA7		; ugrás, ha már a keresés során volt hiba
	inc	hl			; számláló növelése
	ld	(00D69h),hl		; frissített érték elmentése
	ret
;
LCBA7:	cp	0A1h
	scf				; CY=1
	ret	nz			; visszatérés, ha nem .NOFIL hiba volt
	ld	a,h			; számláló ellenõrzése
	or	l
	sub	001h			; ha HL=0000h -> CY=1
	sbc	a,a			; ha CY=1  -> NZ, egyébként A= 00h
	scf
	ret	z			; visszatérés, ha HL nem 0000h
	ld	a,(00D6Bh)		; flag bájt A reg.-be
	bit	4,a
	ld	a,0A0h			; hibakód: .NODIR - a könyvtár nem található
	ret	nz			; visszatérés, ha könyvtármûvelet volt
	sbc	a,a			; CY=1  ZF= 0
	ld	a,0A1h			; hibakód: .NOFIL - a fájl nem található
	ret
;
;
;	BC és DE beállítása az FCB adatterületekre
;	in:  IX - FCB1 címe
;	out: BC - FCB2 címe (IX+30h)
;	     DE - FCB1 címe (IX)
;	     HL - megõrzõdik
;
LCBBE:	push	hl
	push	ix
	pop	de			; DE= IX
	ld	hl,00030h
	add	hl,de
	ld	c,l
	ld	b,h
	pop	hl
	ret
;
;
;	IX beállítása FCB3-ra, FCB3 inicializálása használatlan FCB-nek
;
LCBCA:	ld	ix,00CD9h		; IX= FCB3 címe
	xor	a
	push	ix
	pop	de			; DE= FCB3 címe
	ld	(ix+006h),a		; keresési attribútum nullázása
	ld	(ix+007h),a		; meghajtó sorszám nullázása (default meghajtó)
	ld	c,a			; C= 0
	dec	a
	ld	(de),a			; használatlan FCB jelzése
	ret
;
;
;	Parancssorban megadott útvonalnév és az azt követõ opciós paraméterek feldolgozása
;	in:   C - fájlnév flag (ld. FISH_01 funkció)
;	     DE - belsõ FCB-re mutat
;	     HL - a parancssorban megadott útvonalnévre mutat
;	     IX - belsõ FCB-re mutat
;	out:  A - hibakód
;	      B - útvonalnévelemzés visszatérési jelzõbitjei
;	      C - záró karakter
;	     DE - záró karakterre mutat
;	     HL - megõrzõdik
;	     IX - megõrzõdik
;
LCBDC:	call	LCB44			; megadott útvonalnév elemzése, és CY-ben adott jelzés értelmezése
	call	LCA8A			; hibakód beállítása A reg.-ben, ha nincs megfelelõ útvonalnév megadva
	push	hl
	ld	hl,LC554		; HL a lehetséges paraméterek táblázatára mutat
	call	z,LCBFD			; ha eddig nem volt hiba, záró karakter utáni karakterláncban opcionális paraméterek keresése
	pop	hl
	ret
;
;
;	Opcionális paraméterek feldolgozása CY-tõl függõen
;	in:   C - aktuális karakter (DE címrõl)
;	     DE - parancssori string aktuális pozíciója
;	     HL - a keresendõ opcionális paraméterek táblázatcíme
;	     CY - CY=0 HL mutatta táblázatcím növelése 4-el
;
LCBEB:	jr	c,LCBFD			; ugrás, ha CY=1
	inc	hl			; egyébként a táblázatcím növelése 4-el
	inc	hl
	inc	hl
	inc	hl
	jr	LCBFD			; ugrás az opcionális paraméterek feldolgozására
;
;
;	Talált opciós paraméternek megfelelõ bit beállítása a flag bájtban
;
LCBF3:	ld	a,(00D6Fh)		; eddigi opciós bitek A reg.-be
	or	(hl)			; talált opció bitjeinek beállítása
	ld	(00D6Fh),a		; frissített opciós flagbájt mentése
	inc	de			; feldolgozott parancssori karakter mutatójának növelése
	pop	hl
	.db	00Eh			; a következõ bájttal: ld c,0AFh -> elfedi XOR A-t
;
;
;	Opcionális paraméterek feldolgozása
;	in:   C - aktuális karakter (DE címrõl)
;	     DE - parancssori string aktuális pozíciója
;	     HL - a keresendõ opcionális paraméterek táblázatcíme
;	out:  A - hibakód
;	     DE - az utolsó feldolgozott karakterre mutat
;	     HL - megõrzõdik
;	      C'- opciós flag bájt másolata
;
LCBFD:	xor	a			; A reg.= 0  ZF= 1
	set	0,a			; opciós flagbájt érvényes jelzés (?)
	ld	(00D6Fh),a		; flagbájt mentése
	exx
	ld	c,a			; flagbájt C'-be is
	exx
	push	hl
	call	LCA93			; hátralévõ karakterláncban paraméter keresése
	ld	a,c			; utoljára kiolvasott karakter ellenõrzése
	cp	02Fh			; '/'
	jr	nz,LCC1F		; ugrás, ha nem '/' az utolsó karakter
LCC0F:	ld	a,(de)			; következõ karakter A reg.-be
	call	LC1D3			; angol kisbetû nagybetûvé alakítása
	cp	(hl)			; összehasonlítás a HL által mutatott karakterrel
	inc	hl			; HL az opciós paraméter utáni bájtkódra mutat
	jr	z,LCBF3			; ugrás, ha megegyeznek a paraméter karakterek
	inc	hl
	ld	a,(hl)			; következõ összehasonlítandó karakter A reg.-be
	or	a
	jr	nz,LCC0F		; ugrás, ha még nem ért a táblázat végére
	or	08Eh			; hibakód: .IPARAM - érvénytelen paraméter
	.db	0CAh			; a következõ két bájttal: jp z,LAF1B -> elfedi DEC DE-t és XOR A-t
LCC1F:	dec	de			; DE visszaléptetése az utolsó feldolgozott karakterre
	xor	a			; hibakód törlése
	pop	hl
	ret
;
;
;	Bûvészkedés FCB2 attribútum bitjeivel és az opcionális paraméterek flag-bájtjával
;	.NOFIL hiba generálása, ha a bitek ezt mutatják
;	in:  IX - FCB1-re mutat
;	out:  A - hibakód
;	     CY - CY=1 ha hiba van
;
LCC23:	ld	a,(ix+043h)		; A reg.= FCB2 attribútum bitjei
	cpl				; bitek negálása
	ld	l,a			; negált bitek L-be
	ld	a,(00D6Fh)		; A reg.= parancssorban megadott opcionális paraméterek flagbájtja
	or	l			; paraméter flagbájt VAGY-olása az attribútum bitekkel
	cpl				; az eredmény visszanegálása
	and	017h
LCC2F:	ld	a,0A1h			; hibakód: .NOFIL - a fájl nem található
	scf
	ret	nz			; visszatérés, ha nem egyezik az eredmény
	ld	a,(00D6Bh)		; másik flagbájt A reg.-be
	and	l			; ÉS kapcsolat a negált attribútum bitekkel
	and	010h
	jr	nz,LCC2F		; ugrás, ha a 4. bit (alkönyvtár) nem lett 0 (hiba)
	ret


;
;-----------------------------------------------------
;	CLI karakteres megjelenítés I/O segédrutinjai
;-----------------------------------------------------
;

;
;	Az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
;	A speciális karakterek halmaza korlátozott (':'  '-'  '.' kihagyva)
;

LCC3C:	.db	006h			; következõ bájtokkal: ld b,006h és nop

;
;
;	Az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
;	megj.: viszont a SPACE vagy TAB is speciális karakter !!!
;	in:  HL - a karakterláncra mutat
;	out:  A - karakter
;	     HL - aktuális karakterre mutat
;	     CY - nem speciális karakter (speciális a nulla is) volt az elsõ karakter vagy 256 karaktert dolgozott fel eddig
;
LCC3D:	ld	b,000h			; B= összes speciális karakter ellenõrzése lesz
	call	LCC50			; következõ karakter olvasása a stringbõl SPACE és TAB karakterek kiszûrésével
	inc	c
	jr	z,LCC4A			; ugrás, ha már az elsõ karakter nem SPACE vagy TAB volt
	call	LCC4A
	or	a			; CY=0
	ret
;
LCC4A:	call	LCC67			; A reg.-ben lévõ karakter speciális karakter-e ?
	ret	c			; visszatérés, ha nem
	ret	z			; visszatérés, ha nulla karakter volt
	inc	hl			; HL a következõ karakterre mutat
;
;
;	Következõ karakter olvasása a stringbõl SPACE és TAB karakterek kiszûrésével
;	in:  HL - a karakterláncra mutat
;	out:  A - aktuális karakter
;	     HL - aktuális karakterre mutat
;	     CY - CY=1 256 karaktert dolgozott fel és nem érte el a szöveg végét
;	     ZF - ZF=1 ha A reg.-ben záró nulla karakter van
;
LCC50:	ld	c,000h
LCC52:	dec	c			; karakterszámláló csökkentése
	scf
	ret	z			; visszatérés, ha már 256 karaktert dolgozott fel
	call	LCC5C			; HL mutatta szöveg következõ karakterének beolvasása
	ret	nc			; visszatérés, ha nem SPACE vagy TAB karakter
	inc	hl			; HL a következõ karakterre mutat
	jr	LCC52			; ismétlés
;
;
;	HL mutatta szöveg következõ karakterének beolvasása
;	in:  HL - a string aktuális karakterére mutat
;	out:  A - aktuális karakter
;	     CY - CY=1 -> SPACE vagy TAB karakter
;	     ZF - ZF=1 -> 00h vagy SPACE vagy TAB karakter
;
LCC5C:	ld	a,(hl)			; aktuális karakter A reg.-be
;
;	A reg.-ben lévõ karakter kielemzése
;
LCC5D:	cp	020h
	scf
	ret	z			; visszatérés, ha SPACE, CY=1
	cp	009h
	scf
	ret	z			; visszatérés, ha TAB, CY=1
	or	a			; egyébként CY=0
	ret
;
;
;	A reg.-ben lévõ karakter speciális karakter-e
;	in:   A - ellenõrzendõ karakter
;	      B - ha B=0 akkor a teljes speciális karakter listára ellenõriz, egyébként ':'  '-'  '.' kihagyja
;	out:  A - megõrzõdik
;	     BC,HL - megõrzõdik
;	     CY - CY=0-> A reg.-ben speciális karakter van
;
LCC67:	push	hl			; regiszterek mentése
	push	bc
	ld	hl,LCC80		; HL a teljes speciális karakter táblázat elejére mutat
	ld	c,00Ch			; 12 karakter lesz
	inc	b			; B ellenõrzése
	dec	b
	jr	z,LCC78			; ugrás, ha B=0
	ld	hl,LCC83		; HL csak a rész táblázatra mutat
	ld	bc,00009h		; csak 9 karakter lesz
LCC78:	cpir				; A reg. tartalmának keresése a táblázatban
	pop	bc			; regiszterek helyreéllítása
	pop	hl
	scf				; CY=1
	ret	nz			; visszatérés, ha A reg. tartalma nem található a táblázatban
	or	a			; CY=0
	ret
;
;	Speciális karakterek táblázata
;
LCC80:	.db	03Ah,02Dh,02Eh		; ':'  '-'  '.'
LCC83:	.db	020h,009h,03Bh		; SPACE, TAB, ';'
	.db	02Ch,03Dh,02Fh		; ','  '='  '/'
	.db	05Bh,05Dh,000h		; '['  ']'  NULL

;
;
;	Következõ kiértékelhetõ karakter olvasása a stringbõl
;	in:  HL - a karakterláncra mutat
;	out:  A - kiolvasott karakter
;	     HL - kiolvasott karakterre mutat
;	     BC,DE - megõrzõdik
;	     CY - CY=1 -> elérte az szöveg végét
;	     ZF - ZF=1 -> A reg.=0 vagy elérte az szöveg végét
;
LCC8C:	push	bc
	call	LCC50			; következõ karakter olvasása a stringbõl SPACE és TAB karakterek kiszûrésével
	pop	bc
	ret
;
;
;	Kétjegyû (8 bites) szám beolvasása HL mutatta stringbõl
;	in:  HL - karakterláncra mutat
;	out:  A - hibakód  
;	      C - binárisra konvertált kétjegyû szám
;	     HL - az utoljára feldolgozott karakterre mutat
;
LCC92:	call	LCCB5			; HL mutatta karakter decimális számjeggyé konvertálása
	jr	c,LCCAD			; ugrás, ha nem számjegy volt
	xor	a			; A reg.= 0
LCC98:	ld	c,a			; eddigi konverziók eredménye C-be
	call	LCCB5			; HL mutatta karakter decimális számjeggyé konvertálása
	ld	b,a			; konvertált számjegy B-be
	ccf
	sbc	a,a
	ret	z			; visszatérés, ha a legutolsó konvertálás sikertelen volt (A reg.= 0)
	inc	hl			; HL a következõ karakterre mutat
	ld	a,c
	call	LCCB1			; A reg.= C * 4
	call	nc,LCCB1		; A reg.= C * 10
	jr	c,LCCAD			; ugrás, ha túlcsordulás volt
	add	a,b			; egyesek hozzáadása A reg.-hez
	jr	nc,LCC98		; ugrás, ha a szám még ábrázolható egy bájton
LCCAD:	ld	a,08Fh			; hibakód: .BADNO - érvénytelen szám
	or	a
	ret
;
;	Segédrutin 10-zel való szorzáshoz
;	/ A reg.= (A reg. + C) * 2 /
;
LCCB1:	add	a,c
	ret	c			; visszatérés, ha túlcsordulás volt
	add	a,a
	ret
;
;
;	HL mutatta karakter decimális számjeggyé konvertálása
;	in:  HL - konvertálandó karakterre mutat
;	out:  A - számérték 0..9 (ha CY=0)
;	     HL - megõrzõdik
;	     CY - CY=1 -> sikertelen konvertálás
;
LCCB5:	ld	a,(hl)			; HL mutatta karakter A reg.-be
	sub	030h
	ret	c			; visszatérés, ha A reg. < '0'
	cp	00Ah
	ccf				; CY=1 ha A reg. > 9
	ret
;
;
;	Az elsõ speciális karaktert követõ karakter keresése
;	in:  HL - a stringre mutat
;	out:  A - hibakód
;	     BC - megõrzõdik
;	     HL - az aktuális karakterre mutat
;
LCCBD:	push	bc			; BC mentése
	call	LCC3C			; az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
	pop	bc			; BC vissza
	sbc	a,a
	and	08Eh			; hibakód: .IPARAM - érvénytelen paraméter
	ret	nz			; visszatérés, ha nem speciális karakter volt a legelsõ karakter
	call	LCC8C			; újra beolvassa a karaktert (bug ?)
	xor	a			; hibakód törlése (és a beolvasott karaktert is, bug ?)
	ret
;
;
;	Az aktuális kimenet beállítása a nyomtatóra
;	in:  -
;	out: -
;
LCCCB:	push	af
	ld	a,(00D6Dh)		; A reg.= CLI karakteres output választás
	or	002h			; nyomtató bit beállítása
	ld	(00D6Dh),a		; output vezérlõ bájt visszaírása
	pop	af
	ret
;
;
;	'K' karakter kiírása az outputra
;
LCCD6:	ld	a,04Bh			; A reg.= 'K'
;
;
;	Karakter kiírása a választott outputra
;
;	/ a 0D6Dh címre mentett bájt választ:
;	  00h - képernyõ a kimenet
;	  01h - a definiált CLI pufferbe kerülnek a kiírandó karakterek
;	  02h - a nyomtatóra kerül a kimenet /
;
;	in:   A - karakterkód
;	out:  A - hibakód (0)
;	     BC,DE,HL - megõrzõdik
;
LCCD8:	push	hl			; megörzendõ regiszterek mentése
	push	de
	push	af			; karakterkód mentése
	ld	a,(00D6Dh)		; I/O választás ellenõrzése
	bit	0,a
	jr	z,LCD0A			; ugrás, ha a képernyõre vagy a nyomtatóra kell írni
	ld	hl,(00D80h)		; HL= CLI pufferben eddig letárolt karakterek száma
	push	hl
	ex	de,hl
	ld	hl,(00BF2h)		; HL= CLI puffer mérete
	xor	a
	sbc	hl,de
	jr	z,LCD03			; ugrás, ha betelt a puffer
	ld	hl,(00BF0h)		; HL= CLI puffer kezdõcím
	pop	de
	xor	a
	adc	hl,de			; HL a CLI pufferben a következõ üres karakterhelyre mutat
	pop	af
	ld	(hl),a			; karakter tárolása
	pop	de
	ld	hl,(00D80h)		; letárolt karakterek számának növelése
	inc	hl
	ld	(00D80h),hl
	pop	hl
	xor	a			; hibakód törlése
	ret
;
LCD03:	ld	sp,(00D7Eh)		; veremmutató helyreállítása
	jp	LC0C4			; ugrás, a puffer betelt hibakód beállítására
;
LCD0A:	bit	1,a
	jr	z,LCD16			; ugrás, ha a képernyõ a kimenet
	pop	af			; A reg.= kiírandó karakter
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0DBE0h)
;
	.dw	0DBE0h			; egy karakter kiírása a nyomtatóra
;
	jr	LCD27
;
LCD16:	pop	af			; A reg.= kiírandó karakter
	push	af
	cp	00Dh
	jr	nz,LCD21		; ugrás, ha nem "RETURN" karakter
	ld	a,00Bh			; helyettesítés "sormaradék-törlés" karakterrel (a kurzortól jobbra lévõ karaktereket letörli)
	call	LCCD8			; a helyettesítõ karakter kiírása
LCD21:	pop	af			; A reg.= eredeti kiírandó karakter
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0DBCDh)
;
	.dw	0DBCDh			; egy karakter kiírása a képernyõre
;
LCD27:	pop	de			; megörzendõ regiszterek visszaállítása
	pop	hl
	ret
;
;
;	Az 1.lapon tárolt adott azonosítójú szöveg kiíratása soremeléssel
;	in:   A - azonosítószám
;	out:  -
;
LCD2A:	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
;
;
;	Soremelés a választott output eszközön
;	in:   -
;	out:  A - hibakód (0)
;	     BC,DE,HL - megõrzõdik
;
LCD2D:	ld	a,00Dh			; A reg.= "RETURN" karakter
	call	LCCD8			; karakter kiírása a választott outputra
	ld	a,00Ah			; A reg.= soremelés karakter
	jr	LCCD8			; karakter kiírása a választott outputra, majd vissza a hívó rutinra
;
;
;	Aktuális meghajtó betûjelének kiírása az output-ra
;	in:  IX - FCB-re mutat
;	out:  A - hibakód (0)
;	     BC,DE,HL - megõrzõdik
;
LCD36:	ld	a,(ix+007h)		; meghajtó szám az FCB-bõl (?)
	add	a,040h			; meghajtó betûjelének kiírása
	call	LCCD8			; karakter kiírása a választott outputra
	ld	a,03Ah			; ':'
	jr	LCCD8			; ugrás a befejezéshez: karakter kiírása a választott outputra
;
;
;
;	Az 1.lapon tárolt adott azonosítójú szöveg kiíratása
;	in:   A - azonosítószám
;	out:  -
;
LCD42:	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0DBFBh)
;
	.dw	0DBFBh			; az 1.lapon tárolt szöveg karaktereinek átadása egyesével a CLI feldolgozójának
;
	ret
;
;
;	Nullával lezárt karakterlánc kiírása a választott outputra
;	in:  DE - a nullával lezárt karakteláncra mutat
;	out:  A - 0
;	     DE - a zárókarakter utánra mutat
;
LCD48:	ld	a,(de)			; string következõ karakterének vizsgálata
	inc	de			; mutató növelése
	or	a
	ret	z			; visszatérés, ha záró nulla karakter
	call	LCCD8			; karakter kiírása a választott outputra
	jr	LCD48			; ismétlés a string végéig
;
;
;	Adatok beolvasása a parancssorból, a sor elején ':' jellel
;	(beolvasott karakterek a parancssor pufferben)
;
LCD51:	ld	hl,LCDAF		; ':' karaktermátrix utolsó bájtjának címe
	ld	de,00D7Bh		; cél: a saját '>' karakter mátrix utolsó utáni bájtcíme
	ld	bc,0000Ah		; 10 bájtot másol
	lddr				; adatok másolása
	inc	de			; DE az átmásolt területen a mátrix elsõ bájtjára mutat (0D72h)
	ld	c,0DFh			; átdefiniálandó karakter kódja: 223
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C767h)
;
	.dw	0C767h			; eredeti memórialapozás (P_SAVE) és INT vektor visszaállítása
;
	rst	30h
;
	.db	00Bh			; DEFC - karakterdefiniálás
;
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C741h)
;
	.dw	0C741h			; memórialapozás mentése, saját megszakítási rutin beállítása
;
	ld	a,0DFh			; A reg.= a most definált karakter kódja
	call	LCCD8			; karakter kiírása a választott outputra
	ld	a,020h			; A reg.= SPACE
	call	LCCD8			; karakter kiírása a választott outputra
;
;
;	Parancssor beolvasása a billentyûzetrõl (a parancssor pufferbe)
;	in: -
;	out:  A - hibakód, ha ZF=0
;	     ZF - ZF=0 -> MOPS hiba történt
;	     CY - CY=1 -> ESC-et nyomtak (ha ZF=1)
;
LCD75:	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C767h)
;
	.dw	0C767h			; eredeti memórialapozás (P_SAVE) és INT vektor visszaállítása
;
LCD7A:	ld	hl,00BF6h		; HL= parancssor puffer
	xor	a			; A reg.= 0
LCD7E:	ld	(00BF5h),a		; parancssor pufferben tárolt karakterek számának beállítása
LCD81:	rst	30h			; funkcióhívás
;
	.db	0A1h			; ED_CHIN: karakterbeolvasás
;
	jr	nz,LCDA0		; ugrás, ha hiba történt
	ld	a,c			; beolvasott karakterkód A reg.-be
	cp	0DFh
	jr	z,LCD7A			; ugrás, ha ez megegyezik a prompt utolsó karakterével (saját '>' vagy ':')
	sub	00Dh
	jr	z,LCDA0			; ugrás, ha RETURN karakter, CY=0 (visszatérés)
	ld	a,c
	sub	01Bh			; ESC kódjának kivonása
	scf
	jr	z,LCDA0			; ugrás, ha ESC karakter, CY=1 (visszatérés)
	ld	a,(00BF5h)		; karakterszámláló A reg.-be
	inc	a			; számláló növelése
	jp	m,LCD81			; ugrás, ha a karakterek száma elérte a 128-at (7.bit 1 lett)
	ld	(hl),c			; egyébként a beolvasott karakter tárolása
	inc	hl			; karakter-mutató növelése
	jp	LCD7E			; folytatás a számláló mentésével és a következõ karakter beolvasásával
;
LCDA0:	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C741h)
;
	.dw	0C741h			; memórialapozás mentése, saját megszakítási rutin beállítása
;
	ret
;
;
;	Saját ':' karakter mátrixa
;
	.db	000h,000h,000h,018h,018h,000h,018h,018h,000h
LCDAF:	.db	000h
;
;
;	Fájlnév kiírása az outputra
;	in:  BC - FCB-re mutat (pl. FCB2)
;	     CY - 0: SPACE-eket is   1: SPACE nélkül
;	out: -
;
LCDB0:	sbc	a,a
	ld	hl,00008h
	add	hl,bc			; HL FCB2-ben a fájlnévre mutat
	ld	b,008h			; elõször a 8 karakteres fájlnév lesz
	jr	nz,LCDC9		; ugrás, ha CY belépéskor 1 volt
	call	LCDC1			; B-ben adott számú karakter kiírása az outputra
	call	LCDE3			; SPACE kiírása az outputra
LCDBF:	ld	b,003h			; 3 karakteres fájlnév kiterjesztés kiírása
;
;	B-ben adott számú karakter kiírása az outputra
;
LCDC1:	ld	a,(hl)			; aktuális karakter A reg.-be
	inc	hl			; mutató növelése
	call	LCCD8			; karakter kiírása a választott outputra
	djnz	LCDC1			; ismétlés az összes karakterre
	ret
;
LCDC9:	ld	b,008h			; elõször a 8 karakteres fájlnév lesz
LCDCB:	ld	a,(hl)			; aktuális karakter A reg.-be
	inc	hl			; mutató növelése
	cp	020h			; SPACE karakter ellenõrzése
	call	nz,LCCD8		; ha nem SPACE, karakter kiírása a választott outputra
	djnz	LCDCB			; ismétlés az összes karakterre
	ld	a,(hl)			; aktuális karakter A reg.-be
	cp	020h			; SPACE karakter ellenõrzése
	jr	z,LCDDB			; ugrás, ha SPACE
	ld	a,02Eh			; A reg.= '.'
LCDDB:	call	LCCD8			; karakter kiírása a választott outputra
	call	LCDBF			; 3 karakteres fájlnév kiterjesztés kiírása (utána ZF=1)
;
;	A reg.-ben lévõ karakter (ZF=0) vagy SPACE (ZF=1) kiírása
;
LCDE1:	jr	nz,LCE22		; ha ZF= 0, befejezés közvetett ugrással a karakter kiírása funkción keresztül
;
;	SPACE kiírása az outputra
;
LCDE3:	ld	a,020h			; A reg.= SPACE kódja
	jr	LCE22			; befejezés közvetett ugrással a karakter kiírása funkción keresztül
;
;
;	Elfoglalt lemezterület kiírása az outputra
;	in:  HL - a kiírandó 4 bájtos bináris szám
;	out:    -
;
LCDE7:	push	hl			; kiírandó szám címének mentése
	ld	e,(hl)			; alsó szó betöltése DE-be
	inc	hl
	ld	d,(hl)
	inc	hl
	ld	a,(hl)			; felsõ szó alsó bájtja A reg.-be
	inc	hl
	or	(hl)			; felsõ szó felsõ bájtjának ellenõrzése
	jr	nz,LCE0C		; ugrás, ha a felsõ szó nem 0000h
	ld	a,d
	and	0FCh			; alsó szó felsõ bájt ellenõrzése
	jr	nz,LCE0C		; ugrás, ha a felsõ 6 bitje nem nulla (az alsó szó nagyobb 1024-nél)
	ex	de,hl			; HL= az alsó szó (< 1 kbájt)
	pop	de			; DE= kiírandó szám címe
	ld	a,01Ah			; A reg.-ben az azonosító: " byte"
;
;
;	HL-ben adott szám kiírása a megadott szöveg kiséretében
;	in:   A - az 1.lapon lévõ szöveg azonosítója
;	     HL - 16 bites szám
;	out:    -
;
LCDFA:	push	hl
	push	af
	call	LCEE8			; HL-ben adott 16 bites bináris szám kiírása decimális ASCII formátumban a választott outputra
	pop	af
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	pop	hl			; HL= kiírt 16 bites szám
	dec	hl			; szám csökkentése
	ld	a,h
	or	l
	ret	z			; visszatérés ha HL= 0001h volt
	ld	a,073h			; A reg.= 's'  (-> "bytes" vagy "files")
	jr	LCE22			; befejezés közvetett ugrással a karakter kiírása funkción keresztül
;
LCE0C:	ld	c,00Ah			; C= 10 bittel kell a számot jobbra léptetni (osztás 1024-el)
LCE0E:	push	hl			; szám kezdõcíme a verembe
	ld	b,004h			; 4 bájtot fog elforgatni
	or	a			; CY= 0
LCE12:	rr	(hl)			; aktuális bájt jobbra léptetés eggyel
	dec	hl
	djnz	LCE12			; ismétlés mind a 4 bájtra
	pop	hl
	dec	c			; léptetés számának csökkentése
	jr	nz,LCE0E		; ismétlés, amíg kell
	pop	de			; DE= kiírandó szám címe
	xor	a			; A= 00h (bevezetõ nullák elhagyása)
	call	LCEF5			; DE mutatta 4-bájtos szám kiírása decimális ASCII formátumban a választott outputra
	ld	a,04Bh			; A reg.= 'K'
LCE22:	jp	LCCD8			; befejezés a karakter kiírása funkción keresztül
;
;
;	Idõ kiírása az outputra (óra:perc)
;	in:  HL - a 2 bájton kódolt idõ címe felsõ bájt (ld. pdf 62. oldal)
;	out:    -
;
LCE25:	ld	a,020h			; A reg.= SPACE
	call	LCCD8			; karakter kiírása a választott outputra
	ld	b,a			; B= 00h  (CY=0)
	ld	a,(hl)			; idõ felsõ bájt A reg.-be
	rra
	rra
	rra
	and	01Fh			; A reg. jobbra léptetve 3-al, majd az alsó 5 bit megtartva
	ld	c,a			; C= óra
	ld	a,(iy-061h)		; A reg.= DTFORM (0D01Fh címrõl)
	or	a			; SF beállítása
	ld	a,c			; A reg.= óra
	jp	m,LCE49			; ugrás, ha a 7.bit=1 -> 24 órás formátum (ld. pdf 118. oldal)
	ld	b,061h			; B= 'a' (délelõtt)
	cp	00Ch
	jr	c,LCE44			; ugrás, ha az óra < 12
	sub	00Ch			; csökkentés 12-vel
	ld	b,070h			; B= 'p' (délután)
LCE44:	or	a
	jr	nz,LCE49		; ugrás, ha az óra nem 00
	ld	a,00Ch			; egyébként 12-re állítja
LCE49:	call	LCEAC			; A reg.-ben lévõ bináris szám kiírása kétjegyû decimálisként
	ld	a,03Ah			; A reg.= ':'
	call	LCCD8			; karakter kiírása a választott outputra
	ld	a,(hl)			; idõ felsõ bájt A reg.-be
	dec	hl
	rl	(hl)			; alsó bájt forgatása balra CY-n keresztül
	rla				; kilépõ bitek beforgatása A reg.-be
	rl	(hl)
	rla
	rl	(hl)
	rla
	and	03Fh			; 3 bit átléptetése után A reg. alsó 6 bitjének megtartása (percek)
	call	LCEAC			; A reg.-ben lévõ bináris szám kiírása kétjegyû decimálisként
	xor	a
	or	b			; A reg.=B és flag-ek állítása
	ret	z			; visszatérés, ha B=0 volt (24 órás mód)
LCE64:	jr	LCE22			; befejezés közvetett ugrással a karakter kiírása funkción keresztül
;
;
;	Dátum kiírása az outputra
;	in:  HL - a 2 bájton kódolt dátum címe (ld. pdf 62. oldal)
;	out:  A - a dátum megjelenítési formátum kód
;
LCE66:	ld	a,(hl)			; alsó bájt A reg.-be
	and	01Fh
	ld	c,a			; C= napok
	ld	a,(hl)			; alsó bájt A reg.-be
	inc	hl
	ld	h,(hl)			; felsõ bájt H-ba
	srl	h			; alsó bit CY-be, H= relatív év
	rla
	rla
	rla
	rla				; A reg.= hónap
	and	00Fh			; csak az alsó 4 bit meghagyása
	ld	l,a			; L= hónap
	ld	a,(iy-061h)		; A reg.= DTFORM (0D01Fh címrõl)
	add	a,a
	add	a,a			; A reg. balraléptetve 2 bittel
	jr	nz,LCE7F		; ugrás, ha nem 0 (nem a default angol dátum sorrend kell)
	ld	a,06Ch			; angol dátumformátum (ld. pdf 118. oldal)
LCE7F:	ld	b,003h			; B= ciklus számláló -> 3 kétjegyû számot ír ki (00-00-00)
	ld	e,020h			; E= a szám elõtt kiírandó karakter (az elsõnél SPACE)
LCE83:	rlca
	rlca				; A reg. balra forgatva 2 bittel
	push	af			; A reg. mentése
	and	003h			; baloldali mezõ kódjának maszkolása
	ld	d,a			; kód D-be
	jr	z,LCE96			; ugrás, ha nulla
	ld	a,c			; A reg.= napok
	dec	d
	jr	z,LCE96			; ugrás, ha D=1 volt
	ld	a,l			; A reg.= hónap
	dec	d
	jr	z,LCE96			; ugrás, ha D=2 volt
	ld	a,h			; A= relatív év
	add	a,050h			; növelés 80-al (csak 2 számjegyû az év megjelenítése is)
LCE96:	ld	d,a			; D= a kiírandó érték
	ld	a,e			; A reg.= számot megelõzõ karakter (SPACE vagy '-')
	call	LCCD8			; karakter kiírása a választott outputra
	ld	a,d			; A reg.= a kiírandó érték
	cp	064h
	jr	c,LCEA2			; ugrás, ha kisebb 100-nál
	sub	064h			; csökkentés 100-al
LCEA2:	call	LCEAC			; A reg.-ben lévõ bináris szám kiírása kétjegyû decimálisként
	pop	af			; elmentett dátum formátum bájt visszaállítása
	ld	e,02Dh			; E= '-'
	djnz	LCE83			; ismétlés a teljes dátum kiírásáig
	or	a			; A reg.-ben a dátum megjelenítési formátum kód
	ret
;
;
;	A reg.-ben lévõ bináris szám kiírása kétjegyû decimálisként
;
LCEAC:	ld	e,02Fh			; E= a '0' karaktert megelõzõ számérték
LCEAE:	sub	00Ah			; A reg.= A reg. - 10
	inc	e			; E növelése a tízes helyiértéknek megfelelõen
	jr	nc,LCEAE		; ugrás, ha A reg. >= 10 volt
	ld	d,a			; D= "maradék" (0 - az egyesek száma)
	ld	a,e			; A reg.= tízes helyiérték karaktere
	call	LCCD8			; karakter kiírása a választott outputra
	ld	a,d			; maradék vissza A reg.-be
	add	a,03Ah			; korrigálás a '9' karaktert követõ számértékkel
	jr	LCE64			; közvetett ugrás a karakter kiírására, majd visszatérés
;
;
;	Hibaüzenet kiírása a választott karakteres outputra
;	megj.: nem azonosított hibakódokat közvetlenül numerikus fomában írja ki (*** Error xxx)
;	in:   A - hibakód
;	out:  -
;
LCEBD:	push	af			; hibakód mentése
	call	LCD2D			; soremelés a választott output eszközön
	ld	a,00Eh			; A reg.= "*** " azonosító kódja
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	pop	hl			; hibakód H-ba
	ld	a,h			; a hibakódnak megfelelõ azonosítójú szöveg kikeresése
	ld	de,0D42Dh		; DE= default cím, ha nem szerepel a keresett szöveg a tábázatban
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0DFD5h)
;
	.dw	0DFD5h			; adott azonosítószámú szöveg kezdõcímének kikeresése
;
	jr	nc,LCEDD		; ugrás, ha van találat
	ld	a,00Ah			; A reg.= "Error " azonosító kódja
	call	LCD42			; az 1.lapon tárolt adott azonosítójú szöveg kiíratása
	ld	a,h			; A reg.= hibakód
	call	LCEE5			; 8 bites bináris szám kiírása decimálisan
	jr	LCEE2			; ugrás a befejezésre
;
LCEDD:	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0DC02h)
;
	.dw	0DC02h			; kezdõcímmel adott szöveg karaktereinek átadása egyesével a CLI karakteres outputjának
;
LCEE2:	jp	0CD2Dh			; Soremelés a választott output eszközön, majd visszatérés a hívóhoz
;
;
;	8 bites bináris szám kiírása decimális ASCII formátumban a választott outputra
;	in:   A - 8 bites szám
;	out: -
;
LCEE5:	ld	l,a			; 8 bites szám HL-be
	ld	h,00h			; felsõ bitekre nulla
;
;
;	16 bites bináris szám kiírása decimális ASCII formátumban a választott outputra
;	megj.: a szám eleji bevezetõ nullákat levágja
;	in:  HL - kiírandó 16 bites szám
;	out: -
;
LCEE8:	ex	de,hl			; 16 bites szám DE regiszterbe
	ld	hl,00C78h		; HL a 4-bájtos munkaterületre mutat
	xor	a
	ld	(hl),a			; MSB bájt nullázása
	dec	hl
	ld	(hl),a			; következõ bájtot is nulláza
	dec	hl
	ld	(hl),d			; alsó szóra kerül a 16 bites szám
	dec	hl
	ld	(hl),e
	ex	de,hl			; DE a 4-bájtos munkaterületre mutat
;
;	DE mutatta 4-bájtos szám kiírása decimális ASCII formátumban a választott outputra
;	in:  A - bevezetõ nullák helyett kiírandó karakter
;	    DE - kiírandó szám
;	out:   -
;
LCEF5:	exx
	ld	e,a			; E'= bevezetõ nullák helyett kiírandó karakter
	ld	d,030h			; D'= a '0' ASCII kódja
	exx
	ld	hl,LCF2D		; HL a decimális helyiértékek táblázatára mutat
LCEFD:	ld	a,(hl)			; a táblázatban következõ 4-bájtos szám LSB bájtjának vizsgálata
	dec	a
	jr	nz,LCF04		; ugrás, ha ez nem az 1-es (az utolsó helyiérték)
	exx
	ld	e,d			; ha az utolsó helyiérték, akkor E'= 030h
	exx
LCF04:	xor	a			; A reg.= 00h  CY=0
	ld	c,a			; C= 00h (az osztás eredményét tárolja)
LCF06:	push	hl			; aktuális számok címének mentése
	push	de
	ld	b,004h			; 4-bájtosak a számok
LCF0A:	ld	a,(de)			; DE által mutatott számból a HL által mutatott szám kivonása 
	sbc	a,(hl)
	ld	(de),a			; eredmény tárolása a DE által mutatott címen
	inc	hl			; mutatók növelése
	inc	de
	djnz	LCF0A			; ismétlés a következõ bájtokra
	pop	de			; mutatók ismét az LSB bájtokra mutatnak
	pop	hl
	inc	c			; kivonások számlálása (1-el többet számol mint ahányszor ki lehet vonni)
	jr	nc,LCF06		; ismétlés, ha a legutolsó kivonásnál nem volt alulcsordulás
	call	LCF4E			; az utoljára kivont szám hozzáadása DE mutatta számhoz
	ld	a,c			; A reg.-ben az osztás eredményének egész része +1
	exx
	dec	a			; A reg.-ben a korrekt eredmény
	jr	z,LCF21			; ugrás, ha az eredmény 0 (csak az adott helyiértéken)
	add	a,d			; A reg.= decimális számjegy ASCII kódja  ZF=0
	ld	e,d			; E'= 030h  (ASCII '0' karakter)
	.db	028h			; a következõ bájttal: jr z,LCED5  -> elfedi OR E -t
LCF21:	or	e			; utolsó számjegynél vagy ha volt már értékes számjegy E'= 030h, egyébként 00h
	jr	z,LCF27			; ugrás, ha még nem az utolsó számjegy és eddig 0 az eredmény
	call	LCCD8			; karakter kiírása a választott outputra
LCF27:	exx
	ld	a,(hl)			; A reg.= következõ szám LSB bájtja a táblázatból
	inc	a
	jr	nz,LCEFD		; ugrás, ha még nem a táblázat záró bájtja
	ret
;
;
;	Decimális helyiértékeknek megfelelõ számok táblázata
;	(4 bájtos bináris számok, LSB->MSB sorrendben letárolva)
;
LCF2D:	.db	080h,096h,098h,000h		;  10 millió hexadecimálisan (LSB->MSB)
	.db	040h,042h,00Fh,000h		;   1 millió hexadecimálisan (LSB->MSB)
	.db	0A0h,086h,001h,000h		; 100 ezer
	.db	010h,027h,000h,000h		;  10 ezer
	.db	0E8h,003h,000h,000h		;   1 ezer
	.db	064h,000h,000h,000h		; 100
	.db	00Ah,000h,000h,000h		;  10
	.db	001h,000h,000h,000h		;   1
	.db	0FFh				; táblázatot záró bájt
;
;
;	Két 4-bájtos bináris szám összeadása
;	in:  DE - cél 4 bájtos szám címe (LSB->MSB)
;	     HL - hozzáadandó 4 bájtos szám címe (LSB->MSB)
;	out: DE - megõrzõdik, az eredményre mutat
;	     HL - a hozzáadandó szám utáni bájtra mutat
;
LCF4E:	push	de			; DE mentése
	ld	b,004h			; 4 bájt lesz
	or	a			; CY=0
LCF52:	ld	a,(de)
	adc	a,(hl)			; szám hozzáadása az átvitel figyelembe vételével
	ld	(de),a
	inc	hl			; mutatók növelése
	inc	de
	djnz	LCF52			; ismétlés az összes bájtra
	pop	de			; DE visszaállítása
	ret

;
;	itt volt még némi saláta, a kb. LCEDD..LCEFD tartó kód másolata
;


	.org	0CFFFh			; kitöltés 0FFh-val a 4kB-os ROM lap végéig
	.db	0FFh


.end
