;
;
;	VT-DOS kompatibilis floppy diszk illesztõ ver.1.2
;
;	2. ROM lap: FISH funkciók, DISKIO, ISR fõrutin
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
;	FISH 01h: Útvonalnév-string elemzése
;
;	in:  C  - fájlnév flag: 0-fájlnév másolása az FCB-be  1-fájlnév az útvonalban marad
;	     DE - az inicializálandó FCB
;	     HL - útvonalnév string
;	out: A  - állapotkód
;	     HL - új aktuális könyvtár string
;
LC010:	push	hl
	push	bc
	res	2,c			; C reg.-ben további belsõ flag-ek törlése
	res	7,c
	ex	de,hl			; DE= kielemezendõ string címe
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D6DDh)
;
	.dw	0D6DDh			; útvonalnév elemzése, valamint fájlnév vagy kötetnév átmásolása a belsõ névpufferbe
;
	pop	hl			; bemeneti BC érték HL-be
	jr	nz,LC036		; ugrás, ha hiba történt
	bit	0,l			; fájlnevet át kell másolni az FCB-be?
	jr	nz,LC035		; ugrás, ha nem kell
	exx
	push	ix
	pop	hl			; FCB címe HL-be
	ld	bc,00008h
	add	hl,bc			; HL+8 címre másol
	ex	de,hl
	ld	hl,0D49Eh		; belsõ név puffer címe, ahol a feldolgozott fájlnév v. kötetnév található
	ld	bc,0000Bh		; 11 karakter másolása (8+3)
	ldir
	exx
LC035:	xor	a			; hibajelzések törlése
LC036:	pop	hl			; HL= a bemeneti útvonalnév elsõ karakterére mutat
	ret


;
;
;	FISH 02h : Könyvtár-változtatás
;
;	in:  HL - útvonalnév string
;	out: A  - állapotkód
;	     HL - új aktuális könyvtár string
;
LC038:	ex	de,hl			; DE= kielemzendõ string címe
	xor	a			; A reg. = keresési attribútum (00h)
	ld	c,081h			; C= belsõ flag-ek: 7.bit =1 (ld. FISH 01h) 0.bit = 1 (fájlnév az útvonalban marad)
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D6D1h)
;
	.dw	0D6D1h			; útvonalnév elemzése, feldolgozása
;
	ret	nz			; visszatérés, ha hiba történt
	or	c			; utoljára feldolgozott karakter
	ld	a,0AAh			; hibakód: .IPATH - "Invalid pathname string"
	ret	nz			; visszatérés, ha nem nullával végzõdött az útvonal string
	ld	bc,0001Eh		; BC eltolás a meghajtó táblázatban
	add	hl,bc			; HL= az aktuális meghajtó táblázatának elemére mutat
	ld	de,(0D06Fh)		; DE= aktuális könyvtár klasztersorszáma
	ld	(hl),e			; aktuális könyvtár klaszterének beállítása a meghajtó táblázatában
	inc	hl
	ld	(hl),d
	inc	hl
	ex	de,hl			; DE= aktuális útvonal címe a meghajtó táblázatában
	call	LC05C			; aktuális útvonalnév címének betöltése HL-be
LC056:	ld	a,(hl)			; szöveg másolása a záró 00h bájtig
	ldi
	or	a
	jr	nz,LC056
LC05C:	ld	hl,0D4ABh		; HL= aktuális útvonalnév string puffer címe
	ret


;
;
;	FISH 03h: Aktuális könyvtár beolvasása
;
;	in:  B  - meghajtó sorszáma
;	out: A  - állapotkód
;	     HL - aktuális útvonal string
;
LC060:	ld	a,b
	call	LDB2E			; 0. lapon lévõ rutin hívása (cím: 0C095h)
;
	.dw	0C095h			; logikai meghajtó hozzárendelési táblázatelemének kiolvasása
;
	ld	b,a			; B = hozzárendelt fizikai meghajtó
	or	a
	ld	a,0ABh			; hiba: .IDVR - nem létezõ meghajtó
	ret	z			; visszatérés, ha hiba volt
	xor	a			; A reg. = keresési attribútum (00h)
	ld	c,080h			; C= belsõ flag-ek: 7.bit =1 (->aktuális könyvtár aktiválása)
	ld	de,0DB6Eh		; bemeneti üres útvonalnév string kezdõcíme (egy nulla bájt a belsõ RAM-ban)
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D6D3h)
;
	.dw	0D6D3h			; útvonalnév elemzése, feldolgozása (B reg.-ben megadott fizikai meghajtóra)
;
	jr	LC05C			; ugrás a funkció befejezéséhez


;
;
;	FISH 07h: Könyvtár létrehozása
;
;	in:  BC - hely az FCB számára (48 bájt)
;	     DE - használatlan vagy meghatározott FCB
;	     HL - útvonal-név string vagy keresési FCB
;	     IX - FCB (u.a. mint DE (?))
;	out: A  - állapotkód
;	     BC - u.a. a cím meghatározott FCB-vel
;	     DE - u.a. az FCB (aktualizálva)
;	     HL - teljes útvonal string
;
LC078:	bit	3,(ix+006h)		; FCB attribútum bájtjának vizsgálata
	ld	a,0A8h			; hibakód: .IATTR - érvénytelen fájl-attribútumok
	ret	nz			; visszatérés, ha kötetnév van megadva
	ld	a,010h			; A= vezérlõ flag-ek, a funkció folytatása megegyezik a "fájl létrehozásával"


;
;
;	FISH 06h: Fájl létrehozása
;
;	in:   A - vezérlõ flag-ek
;	     BC - hely az FCB számára (48 bájt)
;	     DE - használatlan vagy meghatározott FCB
;	     HL - útvonal-név string vagy keresési FCB
;	     IX - FCB (u.a. mint DE (?))
;	out: A  - állapotkód
;	     BC - u.a. a cím meghatározott FCB-vel
;	     DE - u.a. az FCB (aktualizálva)
;	     HL - teljes útvonal string
;
LC081:	ex	af,af'			; A reg. mentése
	push	hl			; regiszterek mentése
	push	bc
	call	LC090			; FCB-ben lévõ fájlnév ellenõrzése speciális könyvtárnévre
	pop	bc			; regiszterek vissza
	pop	hl
	call	nz,LC161		; ha nem speciális könyvtárnév, akkor az FCB-ben lévõ fájlnév érvényességének ellenõrzése
	ret	nz			; visszatérés, ha hiba történt (nem megengedett karakterek a fájlnévben)
	ex	af,af'			; A reg.= vezérlõ flag-ek
	jr	LC0AA			; funkció folytatása az "elsõ keresése" funkciónál (A reg. flag-jei határozzák meg a pontos mûködést)


;
;
;	FCB-ben lévõ fájlnév ellenõrzése speciális könyvtárnévre
;	in:  DE - FCB-re mutat
;	out: ZF - ZF=1 ha "." vagy ".." könyvtárnév szerepel az FCB-ben
;
LC090:	ld	hl,00008h		; HL= eltolási érték
	add	hl,de			; HL a fájl nevére mutat az FCB-ben
	ld	a,02Eh			; A reg.= '.'
	cp	(hl)			; fájlnév elsõ karakterének ellenõrzése
	ret	nz			; visszatérés, ha nem '.'-al kezdõdik
	inc	hl			; HL a fájlnév következõ karakterére mutat
	cp	(hl)
	ld	a,020h			; A reg.= SPACE
	jr	z,LC0A0			; ugrás, ha a második karakter is '.'
	cp	(hl)
	ret	nz			; visszatérés, ha a második karakter nem SPACE
LC0A0:	ld	b,009h			; B= a fájlnév hátralévõ karaktereinek száma (11-2=9)
LC0A2:	inc	hl			; következõ karakter vizsgálata
	cp	(hl)
	ret	nz			; visszatérés, ha nem SPACE
	djnz	LC0A2			; ismétlés az összes karakterre
	ret


;
;
;	FISH 04h: Elsõ keresése
;
;	in:  BC - hely az FCB számára (48 bájt)
;	     DE - használatlan vagy meghatározott FCB
;	     HL - útvonal-név string vagy keresési FCB
;	out: A  - állapotkód
;	     BC - u.a. a cím meghatározott FCB-vel
;	     DE - u.a. az FCB (most keresési FCB)
;	     HL - teljes útvonal string
;
LC0A8:	ld	a,080h			; keresést jelzõ flag (?)
LC0AA:	ld	(0D09Ch),a		; vezérlõ flag-ek mentése a RAM változóba
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D64Fh)
;
	.dw	0D64Fh			; belépés a HL által mutatta könyvtárba, a könyvtár elsõ bejegyzésének kikeresése
;
	ret	nz			; visszatérés, ha hiba történt
	or	a			; CY=0
	push	bc			; BC-ben adott FCB buffer címének mentése
	jr	LC0C7			; ugrás a folytatáshoz


;
;
;	FISH 05h: Következõ keresése
;
;	in:  BC - hely az FCB számára (48 bájt)
;	     DE - keresési FCB
;	out: A  - állapotkód
;	     BC - u.a. a cím meghatározott FCB-vel
;	     DE - u.a. az a keresési FCB (aktualizálva)
;	     HL - teljes útvonal string
;
LC0B7:	ld	(iy+01Ch),080h		; 0D09Ch címen lévõ keresést jelzõ flag
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D6A6h)
;
	.dw	0D6A6h			; DE-ben adott keresési FCB-nek megfelelõ meghajtó aktiválása, aktuális könyvtárkezelési változók beállítása
;
	ret	nz			; visszatérés, ha hiba történt
	push	bc
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0DA04h)
;
	.dw	0DA04h			; könyvtár következõ bejegyzésének kikeresése
;
LC0C7:	call	LC21C			; fájlnév keresése az aktuális könyvtárban (FCB címe IX-ben)(és elsõ üres bejegyzés címének megjegyzése)
	jr	c,LC0D9			; ugrás, ha megtalálta
	bit	7,(iy+01Ch)		; keresés flag ellenõrzése
	ld	a,0A1h			; hibakód: .NOFIL - a fájl nem található
	call	z,LC24E			; ha nem csak keresés van, akkor az elsõ üres vagy törölt könyvtárbejegyzés pozícójának beállítása a belsõ változókba
	jr	nz,LC112		; ugrás, ha hiba történt vagy csak keresési funkció volt
	jr	LC0F7			; egyébként ugrás a fájl vagy könyvtárbejegyzés létrehozásához
;
LC0D9:	bit	7,(iy+01Ch)		; flag ellenõrzése
	jr	nz,LC130		; ugrás, ha csak keresési funkció volt
	bit	2,a			; talált bejegyzés attribútumának vizsgálata
	jr	nz,LC0F0		; ugrás, ha rendszer fájl (SYSTEM)
	and	010h			; könyvtár bit maszkolása (és CY=0)
	ld	a,09Ch			; hibakód A reg.-be: .DIRX - a könyvtár létezik
	jr	nz,LC131		; visszatérés, ha a talált bejegyzés könyvtár
	bit	4,(iy+01Ch)		; könyvtár létrehozása vezérlõ flag
	ld	a,09Bh			; hibakód A reg.-be: .FILEX - a fájl létezik
	.db	0DAh			; a következõ bájtokkal: jp c,L9D3E - elfedi ld	a,09Dh-t
LC0F0:	ld	a,09Dh			; hibakód A reg.-be: .SYSX - a rendszerfájl létezik
	call	z,LC3BD			; ha ZF=1, könyvtárbejegyzéshez tartozó fájl törlése
	jr	nz,LC131		; visszatérés, ha hiba történt vagy rendszer fájl vagy könyvtár létrehozása funkció volt
;
LC0F7:	ld	a,(ix+008h)		; A reg.= fájlnév elsõ karaktere az FCB-bõl
	cp	02Eh
	ld	a,0A7h			; hibakód: .DOT - illegális mûvelet a "." vagy ".." könyvtárral
	jr	z,LC152			; ugrás, ha a fájlnév elsõ karaktere '.'
	ld	a,(0D09Ch)		; A reg.= keresést vezérlõ bájt
	and	010h			; könyvtár létrehozása flag
	ld	b,a			; BC=0000h, ha nem könyvtárat hozunk létre
	ld	c,a
	set	5,a			; A reg.= archív bit beállítása az attribútum bájtban
	jr	z,LC116			; ugrás, ha nem könyvtár létrehozása funkció van
	set	2,(iy+007h)		; "alkönyvtár klaszter létehozása" jelzés (a "." és ".." bejegyzések elkészítése)
	call	LC285			; egy darab klaszter lefoglalása a nem használt lemezterületen
LC112:	jr	nz,LC152		; ugrás, ha hiba történt
	ld	a,010h			; A reg.= könyvtár attribútum bájt
LC116:	push	af			; A reg. mentése
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D9FBh)
;
	.dw	0D9FBh			; könyvtár aktuális (legutoljára használt) bejegyzésének kikeresése
;					; DE= könyvtárbejegyzés kezdõcíme
	push	ix
	pop	hl			; HL= FCB kezdõcíme
	pop	af			; A reg. visszaállíása
	push	bc			; BC= bõvítõ FAT láncolat kezdete vagy 0000h
	ld	b,a
	ld	a,(ix+006h)		; A reg.= attribútum bájt az FCB-bõl
	and	008h			; kötetazonosító bit
	or	b			; A reg.-ben az attribútum a kötetazonosító bittel kiegészítve
	ld	bc,00008h
	add	hl,bc			; HL a fájlnévre mutat az FCB-ben
	pop	bc			; BC helyreállítása
	call	LC1A7			; könyvtárbejegyzés létrehozása
LC130:	xor	a			; hibakód törlése
LC131:	pop	hl			; HL= új FCB buffer címe (belépéskor BC-ben volt megadva)
	push	hl			; cím ismét a verembe
	push	af			; hibakód mentése a verembe
	push	de			; DE= talált könyvtárbejegyzés kezdõcíme
	push	ix
	pop	de			; DE= meghatározott FCB címe (keresett fájlnevet tartalmazza)
	ld	(hl),0FEh		; új FCB típusa: meghatározott FCB
	inc	hl
	inc	de
	ld	bc,00007h		; a következõ 7 bájt átmásolása a DE-ben adott bemeneti FCB-bõl
	ex	de,hl			; DE az új FCB-re mutat, HL a keresett fájlnevet tartalmazóra
	ldir				; másolás
	pop	hl			; HL= talált könyvtárbejegyzés kezdõcíme
	ld	a,(hl)			; A reg.= talált fájlnév elsõ karaktere
	cp	005h
	jr	nz,LC14A		; ugrás, ha nem 05h
	ld	a,0E5h			; karakterkód kicserélése a helyes értékre
LC14A:	ld	(de),a			; elsõ karakter átmásolása az új FCB-be
	inc	hl
	inc	de
	ld	c,01Fh			; a könyvtárbejegyzés hátralevõ 31 bájtját
	ldir				; változtatás nélkül átmásolja az új FCB-be
	pop	af			; elmentett hibakód visszaállítása
LC152:	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D6C3h)
;
	.dw	0D6C3h			; IX-ben adott keresési FCB könyvtárkezelési változóinak kikeresése
;
	ex	de,hl			; DE= könyvtárkezelési változók címe az FCB-n belül  HL= belsõ RAM változók címe
	ldir				; aktuális változóértékek átmásolása az FCB-be
	push	ix
	pop	de			; FCB címe DE-be (keresési FCB)
	pop	bc			; BC helyreállítása
	jp	LC05C			; ugrás a befejezéshez (HL az útvonalnév stringre fog mutatni)


;
;
;	FCB-ben lévõ fájlnév érvényességének ellenõrzése
;	(a megengedett karaktereket tartalmazza-e)
;	megj.: kötetazonosító esetén nem ellenõriz semmit, csak hiba nélkül visszatér
;	in:  IX - FCB-re mutat
;	out:  A - hibakód
;	     BC,HL - megõrzõdik
;
LC161:	bit	3,(ix+006h)		; attribútum bájt az FCB-ben
	jr	nz,LC198		; ugrás, ha kötetazonosító (visszatérés hiba nélkül -> bármilyen karakter mengengedett)
	push	bc			; BC mentése
	push	ix
	ex	(sp),hl			; HL= FCB kezdõcíme, régi értéke a verembe
	ld	bc,00008h
	add	hl,bc			; HL a fájlnévre mutat az FCB-ben
	ld	b,008h			; B= 8 karakter lesz
	ld	a,020h			; A reg.= SPACE kódja
	call	LC17E			; fájlnév érvényességének ellenõrzése
	ld	b,003h			; B= 3 karaktert ellenõriz
	call	z,LC17E			; fájlnév-kiterjesztés érvényességének ellenõrzése
	pop	hl			; regiszterek visszaállítása
	pop	bc
	ret


;
;
;	Fájlnév érvényességének ellenõrzése (a megengedett karaktereket tartalmazza-e)
;	in:   A - karakterkód az elsõ karakter ellenõrzéséhez (pl. SPACE)
;	      B - ellenõrzendõ hossz
;	     HL - ellenõrzendõ fájlnév(részlet) kezdete
;	out:  A - hibakód
;	     HL - utolsó ellenõrzött karakter utáni cím
;
LC17E:	cp	(hl)			; elsõ karakter ellenõrzése
	jr	z,LC1A3			; ugrás, ha A reg.-ben adott karakterrel kezdõdik (hiba)
LC181:	ld	a,(hl)			; elsõ karakter A reg.-be
	inc	hl			; HL a következõ karakterre mutat
	cp	020h
	jr	z,LC19C			; ugrás, ha SPACE
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D855h)
;
	.dw	0D855h			; megvizsgálja, hogy A reg. speciális karaktert tartalmaz-e?
;
	jr	z,LC1A3			; ugrás, ha speciális karakter (hiba)
	cp	03Fh
	jr	z,LC1A3			; ugrás, ha '?' (hiba)
	cp	02Ah
	jr	z,LC1A3			; ugrás, ha '*' (hiba)
	djnz	LC181
LC198:	xor	a			; hibajelzés törlése
	ret
;
LC19A:	ld	a,(hl)			; következõ karakter A reg.-be
	inc	hl			; cím növelése
LC19C:	sub	020h			; A reg. csökkentése (a SPACE kódjával)
	jr	nz,LC1A3		; ugrás, ha nem SPACE volt
	djnz	LC19A			; a fájlnév hátralévõ karaktereinek ellenõrzése
	ret				; visszatérés (a hátralévõ karakterek mind SPACE-k voltak, A reg.=00h)
;
LC1A3:	ld	a,0A9h			; hibakód A reg.-be: .IFNM - érvénytelen fájlnév
	or	a
	ret


;
;
;	Könyvtárbejegyzés létrehozása
;	in:   A - fájl attributum
;	     BC - klaszter sorszáma
;	     DE - adatterület (könyvtárbejegyzés) kezdete
;	     HL - fájlnév (11 karakter)
;	out: DE - megõrzõdik
;
LC1A7:	push	de
	push	bc
	ld	b,a
	ld	a,(hl)			; A= fájlnév elsõ karaktere
	cp	0E5h			; megegyezik a töröltség jelzéssel?
	jr	nz,LC1B1		; ugrás, ha nem
	ld	a,005h			; egyébként helyettesítés 05h-val
LC1B1:	ld	(de),a			; karakter másolása a szektor adatterületére
	ld	a,b			; A= belépéskori érték
	inc	hl			; forrás és célmutatók léptetése
	inc	de
	ld	bc,0000Ah		; további 10 karaktert másol
	ldir
	ld	(de),a			; a 11 karakter után A-ban adott érték eltárolása (attributum bájt)
	ex	de,hl			; HL= célmutató
	ld	b,014h			; a hátralevõ 20 bájt kinullázása
LC1BE:	inc	hl
	ld	(hl),c			; C=0 beírása a szektor adatterületre
	djnz	LC1BE			; ismétlés a hátralevõ bájtokra
	pop	de			; DE= klaszter sorszáma
	bit	7,d
	jr	z,LC1C9			; ugrás, ha kisebb 08000h-nál
	ld	d,b			; DE= 0000h
	ld	e,b
LC1C9:	ld	bc,0FFFCh		; BC= -4
	add	hl,bc			; HL csökkentése 4-el
	ld	(hl),d			; fájl elsõ klaszterének beállítása a bejegyzésben (felsõ bájt)
	dec	hl
	ld	(hl),e			; fájl elsõ klaszterének beállítása a bejegyzésben (alsó bájt)
	pop	de			; DE= adatterület kezdete
	ex	af,af'

;
;
;	Fájl utolsó módosítás idejének és dátumának beállítása
;	in:  DE - könyvtárbejegyzés kezdete
;	out: BC,DE,HL - megõrzõdik
;
LC1D2:	push	hl
	push	bc
	push	de
	ld	hl,00016h
	add	hl,de			; HL a 22. bájtra mutat
	call	LC1E5			; írás idõpontjának és dátumának beállítása
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D442h)
;
	.dw	0D442h			; aktuális szektorbuffer "piszkos"-nak jelölése
;
	pop	de			; regiszterek visszaállítása
	pop	bc
	pop	hl
	ret


;
;
;	Könyvtárbejegyzés írási idõpontjának és dátumának beállítása
;	in:  HL - idõbejegyzés memóriacímére mutat
;	out: -
;
LC1E5:	push	hl
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EFA1h)
;
	.dw	0EFA1h			; aktuális rendszeridõ lekérdezése
;
	ld	a,l			; A reg. = percek
	add	a,a			; léptetés balra 2 bittel (0..59 lehet a perc érték)
	add	a,a
	ld	b,003h			; további léptetés balra 3 bittel
LC1F0:	add	a,a			; percek shiftelése
	rl	h			; órák shiftelése (és A-ból kilépõ bitek beléptetése H-ba)
	djnz	LC1F0			; ismétlés
	srl	d			; D= D/2 (másodpercek, 2-es lépésközzel)
	add	a,d			; A-ban a percek alsó 3 bitje (bit 5..7) és a másodpercek/2 (bit 0..4) 
	ld	c,h			; C-ben az órák (bit 3..7) és percek felsõ bitjei (bit 0..2)
	pop	hl			; HL= belépéskori érték
	ld	(hl),a			; idõpont alsó bájtja
	inc	hl
	ld	(hl),c			; idõpont felsõ bájtja
	inc	hl
	push	hl			; dátum címének mentése a verembe
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EF37h)
;
	.dw	0EF37h			; aktuális dátum lekérdezése
;
	ld	bc,0F844h		; BC= -1980
	add	hl,bc			; HL= relatív évszám
	ld	a,d			; A= hónap (1..12)
	or	a			; CY=0
	rra				; alsó bitek átmozgatása a felsõ pozíciókba (CY-n keresztül)
	rra
	rra
	rra				; A reg. bit 5..7 = hónap alsó 3 bit
	rl	l			; L reg. bit 0= hónap felsõ 1 bit   bit 1..7 = relatív év (1980..2107)
	add	a,e			; A reg. bit 0..4 = napok
	ld	c,l			; felsõ bájt C-be
	pop	hl			; dátum címe vissza a verembõl
	ld	(hl),a			; dátum alsó bájtja
	inc	hl
	ld	(hl),c			; dátum felsõ bájtja
	ret


;
;
;	Fájlnév keresése az aktuális könyvtárban, elsõ üres bejegyzés címének megjegyzése
;	- ha (iy+01Ch) bájt 0.bit=0 akkor az elsõ talált üres vagy törölt könyvtárbejegyzés
;	  pozícióját elmenti a keresési RAM változók utáni területre, majd a bitet 1-be állítja
;	in:  DE - aktuális könyvtár-bejegyzés kezdõcíme
;	     HL - a fizikai meghajtó táblázatára mutat
;	     IX - meghatározott FCB címe (keresett fájlnevet tartalmazza)
;	out:  A - hibakód (ha CY=0) vagy a talált egyezõ bejegyzés attribútum bájtja (ha CY=1)
;	     DE - talált könyvtár-bejegyzés kezdõcíme
;	     HL - megõrzõdik
;	     CY - CY=1 talált egyezõ bejegyzést
;
LC217:	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0DA04h)
;
	.dw	0DA04h			; könyvtár következõ bejegyzésének kikeresése
;
LC21C:	jr	c,LC238			; ugrás, ha elérte a könyvtár végét (CY=1)
	push	ix
	ex	(sp),hl			; FCB címe HL-be, régi értéke a verembe
	ld	bc,00008h
	add	hl,bc			; HL a keresett fájlnévre mutat az FCB-n belül
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D9A5h)
;
	.dw	0D9A5h			; könyvtárbejegyzés fájlnevének összehasonlítása a keresési fájlnévvel
;
	pop	hl			; HL helyreállítása
	ret	c			; visszatérés, ha a bejegyzés megfelel a keresett fájlnévnek (CY=1) 
	jr	nz,LC217		; következõ bejegyzés vizsgálata, ha nem üres vagy törölt bejegyzést talált
	bit	0,(iy+01Ch)		; vezérlõ flag ellenõrzése
	call	z,LC23A			; ha nulla, akkor a szabad bejegyzés pozíciójának elmentése
	or	a
	jr	nz,LC217		; következõ bejegyzés vizsgálata, ha nem üres bejegyzés volt
LC238:	xor	a			; hibajelzõk törlése, CY=0 (nem volt találat)
	ret


;
;
;	Másolat készítése a könyvtárkezelési RAM változókról
;	(pl. a talált szabad bejegyzés pozíciójának elmentésere)
;	in:  IX - FCB címe
;	out: DE,HL,IX - megõrzõdik
;
LC23A:	push	hl			; regiszterek mentése
	push	de
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D6C3h)
;
	.dw	0D6C3h			; könyvtárkezelési változók kezdõcíme DE-be, tömb hossza BC-be
;
	ld	h,d			; HL= 'aktuális könyvtár klasztersorszáma' RAM változó címe
	ld	l,e
	add	hl,bc			; HL a könyvtárkeresési változók területe utáni címre mutat
	ex	de,hl			; DE= változók utáni terület  HL= változók kezdete
	ldir				; változók átmásolása
	set	0,(iy+01Ch)		; flag beállítása (legközelebb nem hívja meg ezt a rutint (?))
	pop	de			; regiszterek vissza
	pop	hl
	ret


;
;
;	Elsõ üres vagy törölt könyvtárbejegyzés pozícójának beállítása a belsõ változókba
;	- ha az aktuális könyvtár betelt és alkönyvtár, akkor egy klaszterrel bõvíti
;	in:  HL - meghajtó (vagy lemez) adattáblázatára mutat
;	     IX - FCB címe (keresési, de lehet másmilyen is)
;	out:  A - hibakód
;	     HL - megõrzõdik
;
LC24E:	set	2,(iy+022h)		; frissíteni kell a könyvtárkezelés által használandó szektorbuffereket
	bit	0,(iy+01Ch)		; találati flag ellenõrzése
	jr	z,LC266			; ugrás, ha keresés közben nem talált üres vagy törölt bejegyzést
	push	hl			; HL mentése
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D6C3h)
;
	.dw	0D6C3h			; keresési FCB könyvtárkezelési változóinak kikeresése
;
	ld	h,d			; DE= belsõ könyvtárkeresési RAM változók címe
	ld	l,e
	add	hl,bc			; HL= keresési változók utáni cím  BC= változó terület hossza
	ldir				; lementett keresési változók visszamásolása a munkaterületre
	pop	hl			; HL vissza
	xor	a			; hibajelzõk törlése
	ret
;
LC266:	ld	de,(0D071h)		; DE= könyvtár aktuális klasztere
	bit	7,d
	ld	a,0A4h			; hibakód: .DRFUL - a fõkönyvtár megtelt
	ret	nz			; visszatérés, ha a fõkönyvtár az aktuális könyvtár
	call	LC285			; 1 klaszternyi új FAT láncolat létrehozása
	ret	nz			; visszatérés, ha hiba történt
	push	bc			; BC mentése
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D50Fh)
;
	.dw	0D50Fh			; FAT elem beállítása (a könyvtár aktuális klaszteréhez fûzi az új klasztert)
;
	pop	bc			; BC= lefoglalt láncolat kezdete
	ld	(0D073h),bc		; "alkönyvtár következõ klasztere" RAM változóba az új klaszter
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0DA04h)
;
	.dw	0DA04h			; könyvtár következõ bejegyzésének kikeresése
;
	xor	a			; hibajelzõk törlése
	ret


;
;
;	Egy darab klaszter lefoglalása a nem használt lemezterületen
;	in:  HL - a fizikai meghajtó táblázatára mutat
;	out:  A - hibakód
;	     BC - láncolat kezdete
;	     DE - megõrzõdik
;	     HL - megõrzõdik
;
LC285:	ld	bc,00001h		; BC= 1 darab klaszter kell
	set	1,(iy+007h)		; flag: 0-val kell kitölteni az üres szektorokat

;
;
;	Adott számú elembõl álló FAT láncolat létrehozása a nem használt lemezterületen,
;	a láncolathoz tartozó klaszterek adatterületének feltöltése 0-val, ha (iy+7) 1.bit =1
;	in:  BC - FAT láncolat hossza (klaszterben)
;	     HL - a fizikai meghajtó táblázatára mutat
;	out:  A - hibakód
;	     BC - láncolat kezdete
;	     DE - megõrzõdik
;	     HL - megõrzõdik
;
LC28C:	push	de
	ld	de,00001h		; a lemez elsõ FAT bejegyzését olvassa ki
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D4C8h)
;
	.dw	0D4C8h			; adott klaszterhez tartozó FAT bejegyzés kiolvasása
;
	push	de			; kiolvasott érték mentése a verembe
	ld	de,00001h
LC299:	push	bc
	push	de
LC29B:	inc	de			; végigvizsgálja a FAT-ot az elsõ üres jelzésû klaszterig
	push	hl			; fizikai meghajtó táblázat címe a verembe
	ld	bc,00016h
	add	hl,bc			; HL = max. klaszterszám címe a táblázatban
	ld	a,(hl)
	inc	hl
	ld	h,(hl)
	ld	l,a			; HL= max. klaszter szám
	sbc	hl,de
	pop	hl
	jr	z,LC2E3			; ugrás, ha DE elérte a max. klasztersorszámot
	push	de
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D4C8h)
;
	.dw	0D4C8h			; adott klaszterhez tartozó FAT bejegyzés kiolvasása
;
	ld	a,d
	or	e
	pop	de
	jr	nz,LC29B		; ismétlés, amíg a kiolvasott érték nem 0000h
	ld	b,d			; BC= az elsõ üres klaszter sorszáma
	ld	c,e
	pop	de			; DE= az elõzõleg talált üres bejegyzés (v. elsõ körben 00001h)
	push	bc
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D50Fh)
;
	.dw	0D50Fh			; FAT elem beállítása
;
	pop	de			; DE= az elsõ üres klaszter sorszáma
	push	de
	ld	b,d			; BC= az elsõ üres klaszter sorszáma
	ld	c,e
	bit	1,(iy+007h)		; vezérlõ flag-ek ellenõrzése
	call	nz,LC2FD		; klaszter adatterületének törlése (kinullázása), ha szükséges
	pop	de			; DE= az elsõ üres klaszter sorszáma
	pop	bc			; BC= írandó klaszterszám
	dec	bc			; írandó klaszterszám csökkentése
	ld	a,b
	or	c
	jr	nz,LC299		; ismétlés, ha még nem nulla
	ld	bc,0FFFFh		; fájl vége jelzés
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D512h)
;
	.dw	0D512h			; FAT elem beállítása (piszkos diszk megtisztítása nélkül)
;
	ld	de,00001h		; az elsõ bejegyzés kiolvasása
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D4C8h)
;
	.dw	0D4C8h			; adott klaszterhez tartozó FAT bejegyzés kiolvasása
;
	xor	a			; hibakód törlése (nincs hiba)
	jr	LC2ED
LC2E3:	pop	de			; verem kitakarítása
	pop	de
	ld	de,00001h
	call	LC364			; eddig kialakított FAT láncolat törlése
	ld	a,0A3h			; hibakód: .DKFUL - a lemez megtelt
LC2ED:	pop	bc			; BC= az elsõ bejegyzés eredeti értéke
	push	af			; hibakód mentése
	push	de			; DE= a most kialakított láncolat elsõ eleme (amit átmeneteileg az elsõ elemben tárolt)
	ld	de,00001h		; az elsõ elem visszaállítása az eredeti értékére
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D512h)
;
	.dw	0D512h			; FAT elem beállítása (piszkos diszk megtisztítása nélkül)
;
	pop	bc			; BC= a most kialakított láncolat elsõ eleme
	pop	af			; hibakód visszaállítása
	or	a
	pop	de			; DE= belépéskori érték
	ret


;
;
;	Adott klaszter adatterületének törlése
;	(és feltöltése default könyvtárbejegyzésekkel, ha könyvtár-klaszter(?) (iy+7) 2.bitje = 1)
;	in:  BC - klaszter sorszáma
;	     HL - a fizikai meghajtó táblázatára mutat
;	out: BC - megõrzõdik, ha (iy+7) 2.bitje = 0
;	     HL - megõrzõdik
;
LC2FD:	push	bc			; klaszter sorszáma a verembe
	ld	d,b			; és DE-be is
	ld	e,c
	push	hl			; meghajtó táblázat kezdõcíme a verembe
	ld	bc,0000Ah		; a 10. elem kiolvasása
	add	hl,bc
	ld	b,(hl)			; B= alapegység maszk (klaszter szektorszámának megfelelõ)
	pop	hl			; táblázat kezdõcíme vissza
	ld	a,b			; A= klaszteren belüli szektorsorszám (az utolsó szektor)
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D4F1h)
;
	.dw	0D4F1h			; abszolút szektorcím kiszámítása a klaszter sorszámából
;
	ld	a,b			; A= klaszteren belüli szektorsorszám
	inc	a			; szektorsorszám növelése (és ZF=0)
	pop	bc			; BC= belépéskori érték
LC310:	push	hl			; meghajtó táblázat kezdõcíme a verembe
	ex	(sp),ix			; táblázatcím IX-be, régi értéke a verembe
	push	bc			; BC belépéskori értéke megint a verembe
	ld	b,a			; B= klaszteren belüli szektorok száma +1
LC315:	push	bc
	jr	nz,LC31D		; ugrás, ha ez az elsõ ciklus (ZF jelzi)
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D2EBh)
;
	.dw	0D2EBh			; HL-ben adott szektorbuffert beállítja elsõ szektorbuffernek.
;
LC31D:	ld	b,00h			; B - ha nincs meg a szektor, csak egy "üres" buffert ad vissza, és nem lehet IGNORE
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D3A4h)
;
	.dw	0D3A4h			; DE-ben adott szektor beolvasása (1 FAT példányt használva)
;
	push	hl			; olvasott szektorbuffer címe a verembe
	ld	bc,0000Bh
	add	hl,bc			; HL a buffer adatterületére mutat
	xor	a
LC32A:	ld	(hl),a			; adatterület kinullázása (256 * 2 bájt)
	inc	hl
	ld	(hl),a
	inc	hl
	djnz	LC32A
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D442h)
;
	.dw	0D442h			; aktuális szektorbuffer "piszkos"-nak jelölése
;
	pop	hl			; HL= olvasott szektorbuffer címe
	pop	bc			; B= klaszteren belüli szektorsorszám
	dec	de			; szektorcím csökkentése
	xor	a			; ZF=1
	djnz	LC315			; ismétlés, a klaszter összes szektorára
	pop	bc			; BC= belépéskori érték
	bit	2,(iy+007h)
	jr	z,LC360			; ugrás, ha nem kell könyvtárbejegyzéseket létrehozni
	ld	de,0000Bh		; DE= eltolás az adatterület kezdetéhez
	add	hl,de
	ex	de,hl			; DE a buffer adatterületére mutat
	ld	hl,0DB63h		; HL a belsõ RAM-ban egy fájlnévre (aktuális könyvtár-> ".")
	ld	a,012h			; A= fájl attribútum: DIRECTORY|HIDDEN
	call	LC1A7			; könyvtárbejegyzés létrehozása
	ld	hl,00020h		; HL= egy bejegyzés hossza (32 bájt)
	add	hl,de			; HL a következõ bejegyzés kezdõcímére mutat
	ex	de,hl			; cím DE-be
	ld	hl,0DB62h		; HL a belsõ RAM-ban egy fájlnévre (szülõkönyvtár-> "..")
	ld	bc,(0D06Fh)		: BC= szülõkönyvtár klasztersorszáma (?)
	ld	a,012h			; A= fájl attribútum: DIRECTORY|HIDDEN
	call	LC1A7			; könyvtárbejegyzés létrehozása
LC360:	ex	(sp),ix			; IX helyreállítása
	pop	hl			; HL helyreállítása
	ret


;
;
;	FAT láncolat törlése
;	in:  DE - láncolat kezdõ klasztere
;	     HL - meghajtó (vagy lemez) adattáblázatára mutat
;	out: DE - utolsó törölt klaszter eredeti értéke (0 v. 0FFFFh)
;	     HL - megõrzõdik
;
LC364:	push	de
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D4C8h)
;
	.dw	0D4C8h			; adott klaszterhez tartozó FAT bejegyzés kiolvasása
;
	pop	bc
	push	de			; kiolvasott érték a verembe
	ld	d,b			; DE= belépéskori FAT elem sorszám
	ld	e,c
	ld	bc,00000h		; BC= szabad klaszter jelzése
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D512h)
;
	.dw	0D512h			; FAT elem beállítása (piszkos diszk megtisztítása nélkül)
;
	pop	de			; DE= kiolvasott érték
	ld	a,d
	or	e
	ret	z			; visszatérés, ha már eredetileg is szabad klaszter volt
	bit	7,d			; DE >= 08000h ?
	jr	z,LC364			; ismétlés, amíg nem ért a láncolat végére
	ret


;
;
;	FISH 08h: Törlés
;
;	in:  DE - meghatározott FCB
;	     HL - keresési FCB
;	out: A  - állapotkód
;
LC37F:	ld	b,h			; HL mentése BC-be
	ld	c,l
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D679h)
;
	.dw	0D679h			; keresési FCB-nek megfelelõ meghajtó kiválasztása, legutóbb használt könyvtárbejegyzés kikeresése
;
	ret	nz			; visszatérés, ha hiba törént
	bit	4,a			; bejegyzés attribútum bájtjának vizsgálata
	jr	z,LC3B8			; ugrás, ha nem könyvtárbejegyzés
	call	LC410			; adott könyvtárbejegyzés speciális alkönyvtár-e
	ret	c			; visszatérés, ha igen (hibakód: .DOT )
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D985h)
;
	.dw	0D985h			; belépés az aktuális bejegyzés által mutatott könyvtárba
;
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D9DEh)
;
	.dw	0D9DEh			; elsõ könyvtárbejegyzés kikeresése
;
LC399:	jr	z,LC3A8			; ugrás, ha a könyvtárbejegyzés üres (ZF=1)
	call	LC410			; adott könyvtárbejegyzés speciális alkönyvtár-e
	ld	a,09Eh			; hibakód: .DIRNE - a könyvtár nem üres
	ret	nz			; visszatérés, ha a bejegyzés nem üres ??????
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0DA04h)
;
	.dw	0DA04h			; könyvtár következõ bejegyzésének kikeresése
;
	jr	nc,LC399		; ugrás, ha még nem érte el a könyvtár végét
LC3A8:	push	ix
	pop	de			; DE= FCB címe
	ld	h,b			; HL= keresési FCB (belépéskori érték)
	ld	l,c
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D679h)
;
	.dw	0D679h			; keresési FCB-nek megfelelõ meghajtó kiválasztása, legutóbb használt könyvtárbejegyzés kikeresése
;
	ret	nz			; visszatérés, ha hiba történt
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D2AEh)
;
	.dw	0D2AEh			; aktuális alkönyvtár kezdõ klasztercímének törlése az adott meghajtó-táblázatban
;
LC3B8:	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D5E3h)
;
	.dw	0D5E3h			; ha tiszta a lemez, akkor az elsõ FAT tábla szektorait tartalmazó összes szektorbuffer felszabadítása

;
;
;	Könyvtárbejegyzéshez tartozó fájl törlése
;	in:  DE - könyvtár-bejegyzés (feltételezett)kezdõcíme
;	     HL - a fizikai meghajtó táblázatára mutat
;	out:  A - hibakód
;	     DE - a törölt könyvtárbejegyzésre mutat
;	     BC,HL - megõrzõdik
;
LC3BD:	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D9FBh)
;
	.dw	0D9FBh			; könyvtár aktuális (legutoljára használt) bejegyzésének kikeresése
;
	push	hl			; HL mentése
	ld	hl,0000Bh
	add	hl,de			; HL a bejegyzés attribútumbájtjára mutat
	ld	a,(hl)			; A reg.= attribútum
	bit	0,a			; READ ONLY bit ellenõrzése
	ld	a,09Ah			; hibakód: .FILRO - csak olvasható fájl
	pop	hl			; HL visszaállítása
	ret	nz			; visszatérés, ha "csak olvasható" a fájl
	push	de			; regiszterek mentése
	push	hl
	ld	hl,0001Ah
	add	hl,de			; HL a fájl elsõ klaszterének címére mutata a bejegyzésben
	ld	e,(hl)
	inc	hl
	ld	d,(hl)			; DE= a fájl elsõ klasztere
	ld	a,(0DFF3h)
	or	a
	jr	z,LC3EC			; ugrás, ha (DFF3h)=00h (nem fájl mozgatása parancs (?))
	ld	a,(0D06Eh)		; A reg.= fizikai meghajtó sorszáma
	cp	(iy+01Fh)		; cél meghajtó (?)
	jr	nz,LC3EC
	ld	hl,(0D0A0h)		; cél klasztersorszám (?)
	sbc	hl,de
	jr	z,LC40A			; ugrás, ha megegyeznek a klasztersorszámok
LC3EC:	pop	hl			; HL= a fizikai meghajtó táblázatára mutat
	ld	a,d			; fájl elsõ klasztersorszámának vizsgálata
	or	e
	call	nz,LC364		; ha DE nem 0000h, akkor FAT láncolat törlése
	pop	de
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D9FBh)
;
	.dw	0D9FBh			; könyvtár aktuális (legutoljára használt) bejegyzésének kikeresése
;
	push	hl			; HL mentése
	ld	hl,0000Ch
	add	hl,de			; HL a könyvtárbejegyzés fenntartott bájtjára mutat
	ld	a,(de)			; A reg. = a fájlnév eredeti elsõ karaktere
	ld	(hl),a			; eredeti karakter elmentése a fenntartott bájtra
	ld	a,0E5h			; töröltség jelzõ kód A reg.-be
	ld	(de),a			; könyvtárbejegyzés elsõ bátjának beállítása törölt jelzésûre
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D442h)
;
	.dw	0D442h			; aktuális szektorbuffer "piszkos"-nak jelölése
;
	pop	hl			; HL helyreállítása
	xor	a			; hibakód törlése
	ret
;
LC40A:	ld	a,08Ah			; hibakód: .ICOPY - a fájl nem másolható önmagára
	pop	hl
	pop	de
	or	a
	ret


;
;
;	Adott könyvtárbejegyzés speciális alkönyvtár-e
;	in:  DE - könyvtár-bejegyzés kezdõcíme
;	     IX - FCB-re mutat
;	out:  A - elõkészített hibakód (0A7h)
;	     BC,DE,HL,IX - megõrzõdik
;	     CY - CY=1 ha a bejegyzés speciális alkönyvtár ("." vagy "..")
;	     ZF - ZF=1 üres vagy törölt bejegyzés, ha CY=0
;
LC410:	push	hl
	push	bc
	ld	hl,0DB63h		; HL a belsõ RAM-ban a "." stringre mutat
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D9A5h)
;
	.dw	0D9A5h			; könyvtárbejegyzés fájlnevének összehasonlítása a keresési fájlnévvel
;
	jr	z,LC424			; ugrás, ha üres vagy törölt bejegyzés
	ld	hl,0DB62h		; HL a belsõ RAM-ban a ".." stringre mutat
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D9A5h)
;
	.dw	0D9A5h			; könyvtárbejegyzés fájlnevének összehasonlítása a keresési fájlnévvel
;
LC424:	pop	bc
	pop	hl
	ld	a,0A7h			; hibakód elõkészítése: .DOT - illegális mûvelet a "." vagy ".." könyvtárral
	ret


;
;
;	FISH 09h: Átnevezés
;
;	in:  BC - használatlan FCB az új névvel
;	     DE - meghatározott FCB
;	     HL - keresési FCB
;	out: A  - állapotkód
;
LC429:	push	hl			; HL mentése
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D679h)
;
	.dw	0D679h			; keresési FCB-nek megfelelõ meghajtó kiválasztása, legutóbb használt könyvtárbejegyzés kikeresése
;
	jr	nz,LC490		; ugrás, ha hiba történt
	bit	4,a			; könyvtárbejegyzés attribútum bájtjának vizsgálata
	jr	z,LC43A			; ugrás, ha nem alkönyvtár
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D2AEh)
;
	.dw	0D2AEh			; aktuális alkönyvtár kezdõ klasztercímének törlése az adott meghajtó-táblázatban
;
LC43A:	call	LC410			; adott könyvtárbejegyzés speciális alkönyvtár-e
	jr	c,LC490			; ugrás, ha a bejegyzés speciális alkönyvtár (CY=1)
	push	bc			; BC a verembe
	exx
	push	ix
	pop	hl			; HL'= belépéskori meghatározott FCB címe (DE-bõl)
	ld	bc,00007h
	add	hl,bc			; HL' a meghajtó számra mutat az FCB-ben
	ex	de,hl			; meghajtó szám címe DE'-be
	pop	hl			; HL' az új nevet tartalmazó FCB-re mutat
	add	hl,bc			; HL' is a meghajtó számra mutat, de az új FCB-ben
	ld	a,(de)			; A reg.= meghatározott FCB meghajtó száma
	cp	(hl)			; összehasonlítás az új FCB-jével
	ld	a,0ABh			; hibakód: .IDVR - érvénytelen meghajtó
	jr	nz,LC490		; ugrás, ha a két meghajtó szám nem egyezik meg
	ld	b,00Bh			; 11 karakter feldolgozása lesz
LC453:	inc	de			; mutató növelése a meghatározott FCB-ben
	inc	hl			; mutató növelése az új FCB-ben
	ld	a,(hl)			; A reg.= karakter az új FCB-bõl
	cp	03Fh			; összahasonlítás '?'-el
	jr	z,LC45B			; ugrás, ha kérdõjel (bármi lehet a helyén)
	ld	(de),a			; karakter átmásolása a meghatározott FCB-be
LC45B:	djnz	LC453			; ismétlés
	exx
	call	LC161			; IX mutatta FCB-ben lévõ fájlnév érvényességének ellenõrzése
	jr	nz,LC490		; ugrás, ha érvénytelen karaktereket is tartalmaz
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D9DEh)
;
	.dw	0D9DEh			; elsõ könyvtárbejegyzés kikeresése
;
	call	LC21C			; IX mutatta FCB-ben lévõ (átnevezett) fájlnév keresése az aktuális könyvtárban
	pop	hl			; HL= keresési FCB (belépéskori érték)
	ld	a,0A2h			; hibakód: .DUPF - duplikált fájlnév
	ret	c			; visszatérés, ha talált egyezõ bejegyzést (CY=1)
	push	ix
	pop	de			; DE az átnevezett FCB-re mutat
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D679h)
;
	.dw	0D679h			; keresési FCB-nek megfelelõ meghajtó kiválasztása, legutóbb használt könyvtárbejegyzés kikeresése
;
	ret	nz			; visszatérés, ha hiba történt
	push	ix
	pop	hl			; HL= meghatározott FCB címe
	ld	bc,00008h
	add	hl,bc			; HL az átnevezett fájlnévre mutat az FCB-ben
	ld	a,(hl)			; elsõ karakter vizsgálata
	cp	0E5h
	jr	nz,LC486		; ugrás, ha nem 0E5h karakterrel kezdõdik
	ld	a,005h			; egyébként helyettesítés 005h-val
LC486:	ld	(de),a			; javított kezdõbetû beírása a keresési FCB szerinti könyvtárbejegyzés elsõ karakterébe
	inc	hl			; meghatározott FCB beli névmutató növelése
	inc	de			; könyvtárbejegyzés beli névmutató növelése
	ld	c,00Ah			; BC=000Ah -> a hátralévõ 10 karakter másolása
	jp	LC594			; ugrás a befejezõ rutinra
;
LC48E:	ld	a,0A8h			; hibakód: .IATTR - érvénytelen fájl attribútumok
LC490:	pop	hl			; hiba esetén verem takarítása
	ret


;
;
;	FISH 0Ah: Áthelyezés
;
;	in:  BC - új útvonalnév string
;	     DE - meghatározott FCB
;	     HL - keresési FCB
;	out: A  - állapotkód
;
LC492:	push	hl			; HL mentése
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D679h)
;
	.dw	0D679h			; keresési FCB-nek megfelelõ meghajtó kiválasztása, legutóbb használt könyvtárbejegyzés kikeresése
;
	jr	nz,LC490		; ugrás, ha hiba történt
	bit	3,(ix+006h)		; meghatározott FCB attribútum bájtjának vizsgálata
	jr	nz,LC48E		; ugrás, ha kötetazonosító
	bit	3,a			; aktuális könyvtárbejegyzés attribútumának vizsgálata
	jr	nz,LC48E		; ugrás, ha kötetazonosító
	push	bc			; útvonalnév kezdõcím mentése
	ld	c,081h			; C= belsõ flag-ek útvonalnév elemzéshez
	bit	4,a			; aktuális könyvtárbejegyzés attribútumának vizsgálata
	jr	z,LC4C1			; ugrás, ha nem alkönyvtár
	set	2,c			; összehasonlítási funkció engedélyezése
	push	hl
	ld	hl,0001Ah
	add	hl,de			; HL az aktuális könyvtárbejegyzésben az elsõ klaszter címére mutat
	ld	a,(hl)
	ld	(iy+01Dh),a		; fájl elsõ klaszterének sorszámát átmásolja 0D09Dh RAM változóba
	inc	hl
	ld	a,(hl)
	ld	(iy+01Eh),a
	pop	hl
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D2AEh)
;
	.dw	0D2AEh			; aktuális alkönyvtár kezdõ klasztercímének törlése az adott meghajtó-táblázatban
;
LC4C1:	call	LC410			; az aktuális könyvtárbejegyzés speciális alkönyvtár-e
	pop	de			; DE= útvonalnév string
	jr	c,LC490			; ugrás, ha speciális alkönyvtár ("." vagy "..")
	ld	(iy+01Ch),000h		; összes keresési flag nullázása
	ld	a,(ix+007h)		; A reg.= meghatározott FCB meghajtó száma
	ex	af,af'
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D6DDh)
;
	.dw	0D6DDh			; Útvonalnév elemzése, feldolgozása
;
	jr	nz,LC490		; ugrás, ha hiba történt
	or	c			; ha A reg. vagy C reg. nem nulla -> ZF=0
	ld	a,0AAh			; hibakód: .IPATH
	jr	nz,LC490		; visszatérés, ha hiba történt vagy a zárókarakter nem 00h volt
	ex	af,af'			; A reg.= belépéskori meghatározott FCB meghajtó száma
	cp	(ix+007h)		; IX által mutatott FCB-ben most az útvonalnév stringbõl származó meghajtó szám van
	ld	a,0ABh			; hibakód: .IDVR - érvénytelen meghajtó
	jr	nz,LC490		; ugrás, ha nem egyezik a két meghajtó száma
	bit	6,(iy+01Ch)		; az aktuális könyvtár klasztersorszáma megegyezik az áthelyezni kívánt alkönyvtár kezdõ klaszterével ?
	ld	a,09Fh			; hibakód: .DIRE - érvénytelen könyvtáráthelyezés
	jr	nz,LC490		; ugrás, ha az egyezõséget jelzõ bit 1
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D9DEh)
;
	.dw	0D9DEh			; elsõ könyvtárbejegyzés kikeresése
;
	call	LC21C			; fájlnév keresése az aktuális könyvtárban, elsõ üres bejegyzés címének megjegyzése
	ld	a,0A2h			; hibakód: .DUPF - duplikált fájlnév
	jr	c,LC490			; ugrás, ha talált egyezõ bejegyzést (CY=1)
	call	LC24E			; elsõ üres vagy törölt könyvtárbejegyzés pozícójának beállítása a belsõ változókba
	jr	nz,LC490		; ugrás, ha hiba történt
	call	LC23A			; másolat készítése a könyvtárkezelési RAM változókról
	pop	hl			; HL= a (belépéskori) keresési FCB
	push	ix
	pop	de			; DE= meghatározott FCB
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D679h)
;
	.dw	0D679h			; keresési FCB-nek megfelelõ meghajtó kiválasztása, legutóbb használt könyvtárbejegyzés kikeresése
;
	ret	nz			; visszatérés, ha hiba történt
	bit	4,a			; a keresési FCB szerinti könyvtárbejegyzés attribútumának vizsgálata
	push	af			; attribútum és alkönyvtár jelzõ bit a verembe
	jr	z,LC513			; ugrás, ha nem alkönyvtár
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D2AEh)
;
	.dw	0D2AEh			; aktuális alkönyvtár kezdõ klasztercímének törlése az adott meghajtó-táblázatban
;
LC513:	push	hl			; HL mentése
	ld	hl,0D46Eh		; HL-be a belsõ FCB puffer címe, bár most csak a könyvtárbejegyzést menti ide
	push	hl
	push	de			; DE= keresési FCB szerinti könyvtár-bejegyzés kezdõcíme
	ex	de,hl
	ld	bc,00020h		; 32 bájt (a teljes könyvtárbejegyzés)
	ldir				; átmozgatása a belsõ FCB pufferbe
	pop	hl			; HL= keresési FCB szerinti könyvtár-bejegyzés kezdõcíme
	ld	(hl),0E5h		; az elsõ karakterbe töröltség jelzés beállítása
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D442h)
;
	.dw	0D442h			; aktuális szektorbuffer "piszkos"-nak jelölése
;
	pop	de			; DE= a belsõ FCB puffer címe
	pop	hl			; HL= a fizikai meghajtó táblázatára mutat
	push	de			; DE mentése
	call	LC24E			; elsõ üres vagy törölt könyvtárbejegyzés pozícójának visszamásolása a belsõ változókba
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D9FBh)
;
	.dw	0D9FBh			; könyvtár aktuális (legutoljára használt) bejegyzésének kikeresése
;
	ex	(sp),hl			; HL= a belsõ FCB puffer címe, régi érték a verembe
	ld	bc,00020h		; 32 bájt másolása lesz
	push	de			; DE= könyvtárbejegyzés kezdõcíme
	ldir				; átmozgatandó bejegyzés átmásolása a pufferbõl a könyvtárszektorba
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D442h)
;
	.dw	0D442h			; aktuális szektorbuffer "piszkos"-nak jelölése
;
	pop	de			; DE= könyvtárbejegyzés kezdõcíme
	pop	hl			; HL= a fizikai meghajtó táblázatára mutat
	pop	af			; átmozgatott bejegyzés attribútuma és alkönyvtár jelzõ bit a verembõl
	ld	a,b			; A=00h (nincs hiba)
	ret	z			; visszatérés, ha nem alkönyvtárat mozgattunk
	ld	bc,(0D06Fh)		; BC= aktuális könyvtár klasztersorszáma (ahova mozgattunk)
	push	bc
	ld	ix,0DB5Ah		; IX= olyan belsõ FCB cím, aminek a fájlnév kezdete 0DB62h címre esik ("..")
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D985h)
;
	.dw	0D985h			; belépés az aktuális bejegyzés által mutatott könyvtárba
;
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D9DEh)
;
	.dw	0D9DEh			; elsõ könyvtárbejegyzés kikeresése
;
	call	LC21C			; fájlnév keresése az aktuális könyvtárban, elsõ üres bejegyzés címének megjegyzése
	pop	bc			; BC= könyvtár klasztersorszáma, ahova mozgattunk
	ret	nc			; visszatérés, ha nem találta meg a ".." könyvtárbejegyzést
	and	010h			; az attribútum bájtját is ellenõrzi
	ret	z			; visszatérés, ha nem alkönyvtár
	ld	hl,0001Ah
	add	hl,de			; HL a talált könyvtárbejegyzésben a kezdõ klaszter címére mutat
	ld	(hl),c			; új szülõkönyvtár kezdõ klaszterértékek beállítása
	inc	hl
	ld	(hl),b
	jr	LC596			; ugrás a funkció befejezésére


;
;
;	FISH 0Bh: Attribútumok változtatása
;
;	in:  DE - meghatározott FCB
;	     HL - keresési FCB
;	out: A  - állapotkód
;
LC567:	push	de			; DE mentése
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D679h)
;
	.dw	0D679h			; keresési FCB-nek megfelelõ meghajtó kiválasztása, legutóbb használt könyvtárbejegyzés kikeresése
;
	pop	hl			; HL= meghatározott FCB
	ret	nz			; visszatérés, ha hiba történt
	ld	bc,00013h
	add	hl,bc
	ex	de,hl			; DE a fájl attribútum bájtra mutat az FCB-ben
	ld	c,00Bh
	add	hl,bc			; HL= keresési FCB szerinti könyvtárbejegyzés attribútum bájt címe
	dec	b			; B= 0FFh (nem megváltoztatható attribútumok maszkja)
	bit	3,a			; könyvtárbejegyzés attribútumának vizsgálata
	jr	nz,LC584		; ugrás, ha kötetazonosító
	ld	b,0FDh			; B= 0FDh
	bit	4,a			; attribútum további vizsgálata
	jr	nz,LC584		; ugrás, ha alkönyvtár
	ld	b,0D8h			; B= 0D8h
LC584:	ld	a,(de)			; A reg.= attribútum bájt a meghatározott FCB-bõl
	ld	c,a			; bájt mentése C-be
	xor	(hl)			; kizáró VAGY a könyvtárbejegyzés attribútumával (A reg.-ben a megváltozó bitek helyén 1 lesz)
	and	b			; nem megváltoztatható bitek maszkolása
	ld	a,0A8h			; hibakód: .IATTR - érvénytelen fájl attribútumok
	ret	nz			; visszatérés, ha nem megváltoztatható bitet akartunk átállítani
	ld	(hl),c			; attribútum bájt közvetlen átmásolása a könyvtárbejegyzésbe
	ld	bc,0000Bh
	add	hl,bc
	ex	de,hl			; DE az idõ címére mutat a könyvtárbejegyzésben
	add	hl,bc			; HL az idõ címére mutat az FCB-ben
	ld	c,004h			; 4 bájtot kell másolni (idõpont és dátum)
LC594:	ldir				; bájtok (karakterek) másolása
LC596:	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D442h)
;
	.dw	0D442h			; aktuális szektorbuffer "piszkos"-nak jelölése
;
	xor	a			; hibakód törlése
	ret

;
;
LC59D:	ld	a,0A1h			; hibakód: .NOFIL - a fájl nem található
	ret				; vissszatérés a "fájl lezárása" funkcióból

;
;
;	FISH 0Dh: Fájl lezárása
;
;	in:  DE - nyitott FCB
;	out: A  - állapotkód
;	     DE - u.a. a nyitott FCB
;
LC5A0:	ld	hl,0C66Fh		; közbensõ visszatérési cím a verembe: LC66F
	push	hl
	ld	e,(ix+01Fh)		; DE= nem dokumentált bájtok a nyitott FCB-ben
	ld	d,(ix+020h)
	bit	6,d			; jelzõbit ellenõrzése
	ret	z			; visszatérés, ha csak olvasás volt a fájlból
	res	6,d			; zavaró jelzõbitek kinullázása
	res	5,d
	ld	(0D06Fh),de		; fájlt tartalmazó könyvtár kezdõ klasztersorszáma
	ld	c,(ix+007h)		; C= meghajtó szám az FCB-bõl
	ld	b,001h			; B= vezérlõkód
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D0BDh)
;
	.dw	0D0BDh			; meghajtó elõkészítése (lemezcsere ellenõrzés, szektorbufferek felszabadítása, UPB beolvasása)
;
	or	a
	ret	nz			; visszatérés, ha hiba történt
LC5C1:	call	LDB2E
;
	.dw	0D9DEh			; fájlt tartalmazó könyvtár elsõ könyvtárbejegyzésének kikeresése
;
	call	LC21C			; fájlnév keresése az aktuális könyvtárban
	jr	nc,LC59D		; ugrás, ha nem talált egyezõ bejegyzést
	and	007h			; attribútum bájt vizsgálata
	ld	a,0A8h			; hibakód: .IATTR - érvénytelen fájl attribútumok
	ret	nz			; visszatérés, ha READ_ONLY vagy HIDDEN vagy SYSTEM a fájl attribútuma
	call	LC1D2			; fájl utolsó módosítás idejének és dátumának beállítása
	push	de
	push	ix
	ex	(sp),hl			; HL= FCB címe, fizikai meghajtó táblázat címe a verembe
	ld	bc,00017h
	add	hl,bc
	ex	de,hl			; DE a fájlméretre mutat a nyitott FCB-ben
	ld	c,00Bh
	add	hl,bc			; HL az attribútum bájtra mutat a könyvtárbejegyzésben
	set	5,(hl)			; ARCHIVE bit beállítása
	ld	c,00Fh
	add	hl,bc			; HL a fájl elsõ klaszterére mutat a könyvtárbejegyzésben
	ld	a,(ix+021h)		; A reg.= fájl elsõ klasztere alsó bájt a nyitott FCB-bõl
	ld	(hl),a			; átmásolás a könyvtárbejegyzésbe
	inc	hl
	ld	a,(ix+022h)		; A reg.= fájl elsõ klasztere felsõ bájt
	ld	(hl),a			; átmásolás a könyvtárbejegyzésbe
	inc	hl
	ex	de,hl			; DE a fájl méretére mutat a könyvtárbejegyzésben, HL pedig az FCB-ben
	ld	c,004h
	ldir				; 4 bájtos fájlméret másolása az FCB-bõl a könyvtárbejegyzésbe
	pop	hl			; HL a fizikai meghajtó táblázatára mutat
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D45Dh)
;
	.dw	0D45Dh			; HL-ben adott meghajtóhoz tartozó szektorbufferek "megtisztítása"
;
	pop	de			; DE= fájl könyvtárbejegyzésének kezdõcíme
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D9FBh)
;
	.dw	0D9FBh			; fájl bejegyzésének kikeresése a szektorbufferben
;
	ld	b,000h			; nem "READ ONLY" fájl jelzése

;
;
;	Nyitott FCB kitöltése a fájl könyvtárbejegyzése alapján
;	in:   B - fájl attribútum bájtja (csak "READ ONLY" flag az érdekes)
;	     DE - fájl könyvtárbejegyzésének kezdõcíme
;	     IX - nyitott FCB címe
;	out:  A - 00h (hibakód)
;	     HL - +26h címre mutat a nyitott FCB-ben
;	     IX - megõrzõdik
;
LC601:	push	bc			; BC mentése
	push	ix
	pop	hl			; HL= nyitott FCB címe
	ld	bc,00017h
	add	hl,bc
	ex	de,hl			; DE a fájlméretre mutat a nyitott FCB-ben
	ld	c,01Ch
	add	hl,bc			; HL a fájlméretre mutat a könyvtárbejegyzésben
	ld	c,004h			; BC= 0004h
	push	hl
	ldir				; fájlméret átmásolása a könyvtárbejegyzésbõl az FCB-be
	pop	hl
	dec	hl			; HL a fájl elsõ klaszterére mutat a könyvtárbejegyzésben
	ld	b,(hl)			; BC= fájl elsõ klasztere
	dec	hl
	ld	c,(hl)
	push	bc			; BC mentése a verembe
	ld	(0D0A0h),bc		; BC beírása a belsõ RAM változóba is
	ld	a,(0D06Eh)		; A reg.= fizikai meghajtó sorszáma
	ld	(0D09Fh),a		; meghajtó számának átmásolása (?)
	dec	hl
	dec	hl
	ldi				; dátum átmásolása a nyitott FCB-be
	ldi
	dec	hl
	dec	hl
	dec	hl
	dec	hl
	ldi				; utolsó módosítása idejének átmásolása a nyitott FCB-be
	ldi
	ex	de,hl			; HL a 01Fh címre mutat a nyitott FCB-ben (fenntartott, nem dokumentált bájtok)
	pop	bc			; BC= fájl elsõ klasztere
	ld	de,(0D06Fh)		; DE= aktuális könyvtár klasztersorszáma
	res	6,d			; klasztersorszámban az 5. és 6. bit jelzõ bit lesz
	res	5,d
	pop	af			; A reg.= fájl attribútum bájtja
	bit	0,a			; "READ ONLY" flag
	jr	z,LC641			; ugrás, ha nem csak olvasható a fájl
	set	5,d			; jelzõ bit beállítása
LC641:	ld	(hl),e			; aktuális könyvtár klasztersorszám mentése a nyitott FCB nem dokumentált helyére
	inc	hl
	ld	(hl),d
	inc	hl
	ld	(hl),c			; fájl elsõ klasztere
	inc	hl
	ld	(hl),b
	inc	hl
	ld	(hl),c			; fájl aktuális klasztere
	inc	hl
	ld	(hl),b
	inc	hl
	xor	a			; A reg.= 00h
	ld	(hl),a			; fájl aktuális klaszterének sorszáma (a fájl FAT láncolatában)-> a legelsõ (vagyis a nulladik)
	inc	hl
	ld	(hl),a
	ret


;
;
;	FISH 0Ch: Fájl megnyitása
;
;	in:  DE - meghatározott FCB
;	     HL - keresési FCB
;	out: A  - állapotkód
;	     DE - u.a. az FCB (megnyitva, ha nincs hiba)
;
LC652:	ld	bc,0C66Fh		; közbensõ visszatérési cím a verembe: LC66F
	push	bc
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D679h)
;
	.dw	0D679h			; keresési FCB-nek megfelelõ meghajtó kiválasztása, legutóbb használt könyvtárbejegyzés kikeresése
;
	ret	nz			; visszatérés, ha hiba történt
	ld	b,a			; könyvtárbejegyzés attribútum bájtja B reg.-be
	and	018h			; attribútum ellenõrzése
	ld	a,0A8h			; hibakód: .IATTR - érvénytelen fájl attribútumok
	ret	nz			; visszatérés, ha alkönyvtár vagy kötetazonosító a hivatkozott bejegyzés
	call	LC601			; nyitott FCB kitöltése a fájl könyvtárbejegyzése alapján
	inc	hl
	inc	hl			; HL= a fájlmutató címe a nyitott FCB-ben
	ld	(hl),a			; 4 bájtos fájlmutató nullázása (A reg.= 00h)
	inc	hl
	ld	(hl),a
	inc	hl
	ld	(hl),a
	inc	hl
	ld	(hl),a
	ret
;
LC66F:	push	ix			; közbensõ visszatérési rutin
	pop	de			; a fájl megnyitási vagy lezárási funkciók mindig ezen a kódrészleten keresztül térnek vissza
	ret


;
;
;	FISH 12h: Abszolút szektor olvasás
;
;	in:  DE - logikai szektorszám
;	      H - olvasandó szektorok száma
;	      L - meghajtó száma
;	     IX - diszk átviteli cím
;	out:  A - állapotkód
;	     DE - következõ logikai szektorszám
;	      H - olvasott szektorok száma
;	      L - u.a. a meghajtó szám
;	     IX - aktualizált memóriacím
;
LC673:	inc	a			; A reg.-ben az olvasási iránynak megfelelõ érték (01h)

;
;
;	FISH 13h: Abszolút szektor írás
;
;	in:  DE - logikai szektorszám
;	      H - írandó szektorok száma
;	      L - meghajtó száma
;	     IX - diszk átviteli cím
;	out:  A - állapotkód
;	     DE - következõ logikai szektorszám
;	      H - írt szektorok száma
;	      L - u.a. a meghajtó szám
;	     IX - aktualizált memóriacím
;
LC674:	ld	(0D087h),a		; átviteli irány (írás=00h /olvasás =01h ) beállítása a flag bájtban (iy+007h)
	ld	(0D096h),de		; kezdõ logikai szektorszám beállítása a RAM változóba
	push	hl
	push	ix
	pop	bc			; BC= diszk átviteli cím
	ld	(0D088h),bc		; lemezes átvitel (írás/olvasás) kezdõ memóriacíme
	ld	a,b
	add	a,h			; szektorok számának hozzáadása az átviteli memóriacím felsõ bájtjához
	jr	c,LC688			; ugrás, ha már ekkor is túlcsordul
	add	a,h			; szektorszám hozzáadása mégegyszer (egy szektor 512 bájtos)
LC688:	ld	a,0A6h			; hibakód: .OV64K
	jr	c,LC6AC			; ugrás, ha bármelyik összeadásnál túlcsordulás volt
	ld	c,l			; C= meghajtó száma
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D0B7h)
;
	.dw	0D0B7h			; meghajtó elõkészítése (lemezcsere ellenõrzés, szektorbufferek felszabadítása, UPB beolvasása)
;
	or	a
	jr	nz,LC6AC		; ugrás, ha hiba történt
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D45Dh)
;
	.dw	0D45Dh			; HL-ben adott meghajtóhoz tartozó szektorbufferek "megtisztítása"
;
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D46Dh)
;
	.dw	0D46Dh			; HL-ben adott meghajtóhoz tartozó szektorbufferekben a meghajtó azonosító törlése
;
	pop	bc			; B= átvivendõ szektorok száma
	push	bc
	call	LC7CF			; egy blokkban lévõ szektorok írása vagy olvasása
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D46Dh)
;
	.dw	0D46Dh			; HL-ben adott meghajtóhoz tartozó szektorbufferekben a meghajtó azonosító törlése
;
	pop	hl			; HL visszatérési értékének beállítása (gyakorlatilag u.a. mint belépéskor)
	xor	a			; hibakód törlése
	.db	011h			; a következõ bájtokkal: ld de,026E1h  és nop ;elfedve: pop hl  és ld h,00h
LC6AC:	pop	hl
	ld	h,000h			; hiba esetén az átvitt szektorok száma 0
	ld	ix,(0D088h)		; IX az átvitt blokk utáni elsõ memóriacímre mutat
	ld	de,(0D096h)		; DE= következõ logikai szektorszám
	ret


;
;
;	FISH 11h: Írás 0-töltéssel
;
;	in:  BC - írandó bájtok száma
;	     DE - megnyitott FCB
;	     IX - diszk átviteli cím
;	out: A  - állapotkód
;	     BC - írt bájtok száma
;	     DE - ugyanaz az FCB
;	     IX - aktualizált memóriacím
;
	inc	a			; A reg. növelése (FISH 11h esetén a flag bájtba 02h íródik)

;
;
;	FISH 0Fh: Olvasás fájlból
;
;	in:  BC - olvasandó bájtok száma
;	     DE - megnyitott FCB
;	     IX - diszk átviteli cím
;	out: A  - állapotkód
;	     BC - olvasott bájtok száma
;	     DE - ugyanaz az FCB
;	     IX - aktualizált memóriacím
;
	inc	a			; A reg. növelése (FISH 0Fh esetén A=01h lesz)

;
;
;	FISH 10h: Írás fájlba
;
;	in:  BC - írandó bájtok száma
;	     DE - megnyitott FCB
;	     IX - diszk átviteli cím
;	out: A  - állapotkód
;	     BC - írt bájtok száma
;	     DE - ugyanaz az FCB
;	     IX - aktualizált memóriacím
;
	ld	(0D087h),a		; átviteli irány (írás/olvasás) beállítása a flag bájtban (iy+007h)
	xor	a
	ld	(0D08Ch),a		; átvitt bájtok száma = 0 (alsó bájt)
	ld	(0D08Dh),a		; átvitt bájtok száma = 0 (felsõ bájt)
	ld	(0D08Ah),bc		; lemezes átvitel hossza
	push	de
	ex	(sp),ix			; DE átmásolása IX-be
	pop	hl			; IX korábbi tartalma HL-be
	ld	(0D088h),hl		; átviteli cím mentése
	call	LC6FE			; fájl írása vagy olvasása a fájlmutatótól
	ld	bc,(0D08Ch)		; BC-be az átvitt bájtok száma
	ld	hl,(0D088h)		; megnövelt átviteli cím vissza HL-be
	push	hl
	ex	(sp),ix			; majd IX-be
	pop	de			; DE-be vissza az FCB cím
	ex	af,af'			; hibakód mentése
	push	hl
	ld	hl,00028h		; HL= fájlmutató címe az FCB-ben
	add	hl,de
	ld	a,(hl)
	add	a,c			; 4 bájtos fájlmutató növelése az átvitt hosszal
	ld	(hl),a
	inc	hl
	ld	a,(hl)
	adc	a,b
	ld	(hl),a
	jr	nc,LC6F2		; ugrás, ha nincs túlcsordulás az alsó két bájtról
	inc	hl
	inc	(hl)			; következõ bájt növelése, ha szükséges
	jr	nz,LC6F2		; ugrás, ha nincs túlcsordulás az alsó három bájtról
	inc	hl
	inc	(hl)			; legfelsõ bájt növelése, ha szükséges
LC6F2:	pop	hl			; visszatérési értékek helyreállítása
	ex	af,af'			; hibakód visszaállítása
	or	a
	ret	nz			; visszatérés, ha nem volt hiba
	bit	7,(iy+007h)		; olvasásnál új hossz értéket számolt (többet akartunk olvasni a fájl hosszánál)
	ret	z			; ha a bit nulla, akkor hiba nélkül tér vissza
	ld	a,0ECh			; MOPS hibakód: .EOF - end of file hiba
	ret


;
;
;	Fájl írása vagy olvasása
;	in:  BC - átviteli hossz
;	     HL - átviteli memóriacím
;	     IX - nyitott FCB
;	out:  A - hibakód
;
LC6FE:	ld	a,b
	or	c			; átviteli hossz ellenõrzése
	ret	z			; visszatérés, ha BC=0
	dec	bc
	add	hl,bc			; HL= utolsó átvitt bájt címe
	ld	a,0A6h			; hibakód: .OV64K - 64kB-os memóriahatár megsértése
	ret	c			; visszatérés, ha memóriahatár sértés van
	ld	c,(ix+007h)		; C= meghajtó sorszáma az FCB-bõl
	ld	b,001h
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D0BDh)
;
	.dw	0D0BDh			; meghajtó elõkészítése (lemezcsere ellenõrzés, szektorbufferek felszabadítása, UPB beolvasása)
;
	or	a
	ret	nz			; visszatérés, ha hiba történt
	call	LC9D5			; átviteli hossz összehasonlítása a fájl hosszával (ZF=1 ha jó)
	ld	de,(0D08Eh)		; DE= a fájlmutató klaszter sorszáma a file FAT láncolatában
	call	z,LCB17			; ha a hossz megfelelõ, fájl láncolaton belüli klasztersorszám tényleges klaszterazonosítóvá konvertálása
	ld	(0D094h),de		; tényleges klasztersorszám mentése
	ret	nz			; visszatérés, ha az elõzõ két szubrutin bármelyikénél hiba történt
	ld	bc,(0D091h)		; BC= fájlmutató szektoron belüli bájtcíme
	ld	a,b
	or	c			; ha BC nem a szektor elejére mutat, akkor
	call	nz,LC7A6		; egy "rész" szektor átvitele a fájlmutató (klaszteres) pozíciójától
	ret	nz			; visszatérés, ha hiba történt
LC72B:	ld	c,(iy+00Bh)		; C= lemezes átvitel (még hátralévõ) hossza, felsõ bájt
	srl	c			; C osztása 2-vel -> teljes szektorok száma
	jr	z,LC78A			; ugrás, ha 0 a teljesen átvivendõ szektorok száma
	call	LC8BC			; fájlmutató következõ szektorra állítása
	ret	nz			; visszatérés, ha hiba történt
	sub	(iy+010h)		; A= 0 - fájlmutató szektorsorszáma a klaszteren belül
	ld	b,a			; számított érték B-be
	ld	de,(0D094h)		; DE= fájlmutató tényleges klaszterazonosítója
	call	LC8F2			; fájlmutató abszolút szektorcímének kiszámítása
LC741:	ld	a,b
	add	a,(iy+013h)		; A reg. növelése a klaszterenkénti szektorszámmal
	ld	b,a			; B= az eddigi klaszterekben lévõ szektorok száma
	cp	c			; összehasonlítás az összes teljes szektor számával
	jr	nc,LC76A		; ugrás, ha az olvasandó szektorok mind az eddig "feltérképezett" klasztereken belül vannak
	push	de			; klaszterszám a verembe
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D4C8h)
;
	.dw	0D4C8h			; adott klaszterhez tartozó FAT bejegyzés kiolvasása
;
	ex	(sp),hl			; HL= korábbi klasztersorszám, régi értéke a verembe
	or	a
	inc	hl			; klasztersorszám növelése
	sbc	hl,de
	jr	nz,LC761		; ugrás, ha a fájl következõ klasztere nem közvetlenül az elõzõ után helyezkedik el a lemezen (vagy fájl vége)
	inc	(iy+00Eh)		; fájlmutató klaszter sorszám növelése (alsó bájt)
	jr	nz,LC75E		; ugrás, ha nincs átvitel
	inc	(iy+00Fh)		; fájlmutató klaszter sorszám növelése (felsõ bájt)
LC75E:	pop	hl			; HL helyreállítása
	jr	LC741			; ismétlés
;
LC761:	add	hl,de
	ex	de,hl			; HL= a következõ klaszter
	dec	de			; DE= az utolsó klaszter ami még egy tömbben van
	pop	hl			; HL helyreállítása
	ld	a,(0D093h)		; A reg.= klaszterenkénti szektorszám
	jr	LC770
;
LC76A:	ld	a,(0D093h)		; A reg.= klaszterenkénti szektorszám
	sub	b
	add	a,c			; A= az utolsó klaszterben lévõ olvasandó szektorok száma
	ld	b,c			; B= hátralévõ teljes szektorok száma
LC770:	dec	a			; fájlmutató beállítása az utolsó olvasott szektorra:
	ld	(0D090h),a		; fájlmutató szektorsorszáma a klaszteren belül
	ld	(0D094h),de		; fájlmutató tényleges klaszterazonosítója
	push	bc
	call	LC7CF			; egy blokkban lévõ szektorok írása vagy olvasása
	pop	bc
	sla	b
	ld	c,000h			; BC= átvitt bájtok száma
	call	LC9C3			; átvitt hossz és hátralévõ bájtok számának módosítása
	set	6,(iy+007h)		; fájlmutató következõ szektorra léptetésének engedélyezése
	jr	LC72B			; ugrás a következõ egy blokkban lévõ szektorok olvasására
;
LC78A:	ld	bc,00000h		; BC= fájlmutató szektoron belüli bájtcíme
	call	LC7A6			; egy "rész" szektor írása/olvasása a fájlmutató (klaszteres) pozíciójától
	ret	nz			; visszatérés, ha hiba történt
	ld	de,(0D094h)		; DE= fájlmutató tényleges klaszterazonosítója
	ld	(ix+023h),e		; tényleges klasztersorszám frissítése az FCB-ben
	ld	(ix+024h),d
	ld	de,(0D08Eh)		; DE= fájlmutató klaszter sorszáma a file FAT láncolatában
	ld	(ix+025h),e		; fájlon belüli klasztersorszám frissítése az FCB-ben
	ld	(ix+026h),d
	ret


;
;
;	Egy "rész" szektor írása/olvasása a fájlmutató (klaszteres) pozíciójától
;	in:  BC - fájlmutató szektoron belüli bájtcíme
;	     HL - a fizikai meghajtó táblázatára mutat
;	out:  A - hibakód
;
LC7A6:	push	hl			; HL mentése a verembe
	ld	hl,00200h		; HL= egy szektor hossza (512 bájt)
	or	a
	sbc	hl,bc
	ex	de,hl			; DE= hátralévõ bájtok a szektorban
	ld	hl,(0D08Ah)		; HL= lemezes átvitel (írás/olvasás) hossza
	sbc	hl,de
	jr	nc,LC7B8		; ugrás, ha az átvivendõ bájtok kilógnak a szektorból
	add	hl,de
	ld	e,l			; DE= a szektorban lévõ átvivendõ bájtok száma
	ld	d,h
LC7B8:	ld	a,d
	or	e
	pop	hl			; HL-ben a belépéskori értéke
	ret	z			; visszatérés, ha DE=0
	call	LC8BC			; fájlmutató következõ szektorra állítása
	ret	nz			; visszatérés, ha hiba történt
	call	LC8F2			; fájlmutató abszolút szektorcímének kiszámítása
	call	LC905			; fájl írás vagy olvasás egy szektoron belül
	set	6,(iy+007h)		; fájlmutató következõ szektorra léptetésének engedélyezése
	call	LC9C3			; átvitt hossz és hátralévõ bájtok számának módosítása 
	xor	a			; hibajelzõ törlése
	ret


;
;
;	Egy blokkban lévõ szektorok írása vagy olvasása
;	Megj.:
;	  - a 3. memórialapon lévõ szektorokat egyessével viszi át szektorbufferen keresztül
;	  - a fájlmutató abszolút szektorcímét használja
;	  - olvasásnál a blokkba esõ "piszkos" szektorbuffereket másolja az átviteli területre
;	  - írásnál a blokkba esõ, az adott meghajtóhoz tartozó szektorbuffereket felszabadítja
;	in:   B - átvivendõ teljes szektorok száma
;	     HL - a fizikai meghajtó táblázatára mutat
;	out: -
;
LC7CF:	xor	a
	cp	b			; hátralévõ szektorok számának ellenõrzése
	ret	z			; visszatérés, ha B=0
	push	hl			; HL mentése
	ld	de,(0D088h)		; DE= lemezes átvitel (írás/olvasás) kezdõ memóriacíme
	ld	a,(0DFF7h)		; A= a 3. memórialap lapozása: 0-> felhasználói RAM
	or	a
	ld	hl,0FE00h		; felsõ memóriahatár, ha belsõ RAM van belapozva
	jr	nz,LC7E3		; ugrás, ha belsõ RAM
	ld	hl,0BE00h		; felsõ memóriahatár U3 lapozása esetén
LC7E3:	sbc	hl,de
	jr	c,LC84F			; ugrás, ha az átvivendõ terület a határ fölött kezdõdik
	ld	a,h			; A= a határ és kezdõcím közötti terület 256 bájtos lépésekben
	srl	a			; A=A/2 -> 512 bájtos lépésekben
	inc	a			; A-ban az így számított szektorok száma
	cp	b			; összehasonlítás a bejövõ paraméterrel
	jr	c,LC7EF			; ugrás, ha kevesebb mint a B reg.-ben kért
	ld	a,b			; egyébként limitálás a kért mennyiségre
LC7EF:	ld	c,a			; C= átvivendõ szektorok
	pop	hl			; HL visszaállítása
	sub	b			; A= most átvivendõ - kért szektorok száma
	neg
	ld	b,a			; B= most át nem vitt (hátralévõ) szektorok száma
	push	bc			; számított értékek mentése a verembe
	ld	b,c			; B= átvivendõ szektorok száma
	ld	c,0FFh			; C reg. jelzés hibakezelés esetére
	push	bc
LC7FA:	push	bc
	push	de			; DE= lemezes átvitel (írás/olvasás) kezdõ memóriacíme
	push	de
	ex	(sp),ix			; átviteli terület címe IX-be, régi értéke a verembe
	ld	a,004h			; A reg.= egységkezelõ parancskódja: 4 - szektorok olvasása
	bit	0,(iy+007h)		; írás 0/olvasás 1 (?)
	jr	nz,LC80C		; ugrás, ha olvasás
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D38Dh)
;
	.dw	0D38Dh			; VERIFY változónak megfelelõ szektorírási parancskód meghatározása
;
LC80C:	ld	de,(0D096h)		; DE= fájlmutató abszolút szektorcíme
	push	de			; szektorcím a verembe
	dec	c
	inc	c
	jr	z,LC81A			; ugrás, ha C=0 (ZF=1 -> nem jelez majd hibát)
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D010h)
;
	.dw	0D010h			; lemezmûvelet végrehajtása (lemezcsere ellenõrzéssel)
;
LC81A:	ex	af,af'			; hibakód mentése
	pop	de			; DE= fájlmutató abszolút szektorcíme
	pop	ix			; IX eredeti értéke
	push	hl			; HL mentése
	ld	l,b
	ld	h,000h			; HL= átvitt szektorok
	add	hl,de			; fájlmutató szektorcímének növelése
	ld	(0D096h),hl		; új érték mentése a RAM változóba
	pop	hl			; HL visszaállítása
	pop	de			; DE= lemezes átvitel (írás/olvasás) kezdõ memóriacíme
	ld	a,d
	add	a,b
	add	a,b
	ld	d,a			; DE növelése az átvitt szektorok hosszával
	ld	a,b			; A reg.= átvitt szektorok
	pop	bc			; B= számított átvivendõ szektorok száma
	sub	b
	neg
	ld	b,a			; B= számított átvivendõ - ténylegesen átvitt szektorok száma
	ex	af,af'			; hibakód vissza A reg.-be
	jr	z,LC840			; ugrás, ha nem történt hiba
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0DAA8h)
;
	.dw	0DAA8h			; hibakezelõ rutin, IGNORE lehetõséggel
;
	jr	z,LC83E			; ugrás, ha RETRY
	ld	c,000h			; C=0 hatására átlépi a lemezmûvelet végrehajtást az ismétlésnél és ZF=1 lesz (IGNORE)
LC83E:	jr	LC7FA			; ugrás az ismétlésre
;
LC840:	pop	bc			; B= számított átvivendõ szektorok száma
	call	LC865			; a folytonos szektorblokkba esõ szektorbufferek ellenõrzése
	pop	bc			; B= hátralévõ szektorok száma  C= átvitt szektorok száma
	ld	a,(iy+009h)		; A reg.= lemezes átvitel kezdõ memóriacíme (felsõ bájt)
	add	a,c
	add	a,c			; memóriacím növelése az átvitt szektoroknak megfelelõ hosszal
	ld	(iy+009h),a		; megnövelt cím mentése
LC84D:	jr	LC7CF			; ugrás az elejére, ahol ellenõrzi, hogy átvitte-e már az összes szektort
;
LC84F:	pop	hl			; HL visszaállítása
	dec	b			; átvivendõ teljes szektorok számának csökkentése eggyel
	push	bc			; érték a verembe
	ld	de,00200h		; DE= a szektorban lévõ átvivendõ bájtok száma (512)
	ld	b,e			; BC= fájlmutató szektoron belüli bájtcíme (0000h)
	ld	c,e
	call	LC905			; fájl írás vagy olvasás egy szektoron belül
	pop	bc			; BC visszaállítása
	inc	(iy+016h)		; fájlmutató abszolút szektorcíme +1 (alsó bájt)
	jr	nz,LC863		; ugrás, ha nincs átvitel
	inc	(iy+017h)		; fájlmutató felsõ bájt növelése
LC863:	jr	LC84D			; ugrás az ellenõrzésre


;
;
;	Szektorbufferek ellenõrzése folytonos szektorblokk átvitele után.
;	Megvizsgálja az adott meghajtóhoz tartozó szektorbuffereket,
;	és ha egy buffer az átvitt szektorblokkba esik:
;	 - olvasás esetén a "piszkos" szektorbuffer adatával módosítja az átviteli
;	   területre beolvasott adatokat
;	 - írás esetén a szektorbuffert felszabadítja és a buffer-láncolat elejére helyezi
;	(Megj.: a fájlmutatónak az átvitt szektorblokk utánra kell mutatnia)
;	in:   B - az egy blokkban átvitt szektorok száma
;	     HL - a fizikai meghajtó táblázatára mutat
;	     DE - lemezes átvitel aktuális kezdõ memóriacíme (az átvitt blokk utánra mutat)
;	out: BC - megõrzõdik
;	     HL - megõrzõdik
;	     DE - megõrzõdik
;
LC865:	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D483h)
;
	.dw	0D483h			; HL-ben adott táblázatú meghajtóhoz tartozó szektorbufferek megjelölése
;
LC86A:	push	bc			; BC a verembe (hogy BC'-be lehessen másolni)
	exx
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D4B3h)
;
	.dw	0D4B3h			; a következõ megjelölt szektorbuffer címének lekérdezése
;
	jr	z,LC8B9			; ugrás, ha a buffer-láncolat végére ért és nincs találat
	ld	bc,00004h		; BC'= eltolás az abszolút szektorcím elemhez
	add	hl,bc			; HL'= szektorbuffer abszolút szektorcímére mutat
	ld	e,(hl)
	inc	hl
	ld	d,(hl)			; DE'= szektorbuffer abszolút szektorcíme
	ex	de,hl			; szektorcím HL-be
	ld	bc,(0D096h)		; BC'= fájlmutató abszolút szektorcíme
	sbc	hl,bc			; HL'= szektorbuffer címe - fájlmutató szektorcíme
	pop	bc			; BC'-be BC a verembõl
	ld	a,h
	inc	a
	jr	nz,LC89D		; ugrás, ha H' nem 0FFh (a szektor biztosan nem az átvitt tartományba esik)
	ld	a,l
	add	a,b			; különbség alsó bájtjának növelése az átvitt szektorszámmal
	jr	nc,LC89D		; ugrás, ha az átvitt szektorszám kisebb a címek különbségénél (a szektor nincs a tartományban)
	dec	de
	dec	de
	ex	de,hl			; HL' a szektorbuffer flag bájtjára mutat, DE' a szektorcímek különbsége
	bit	0,(iy+007h)		; 0.bit: írás 0/olvasás 1 (?)
	jr	nz,LC8A0		; ugrás, ha olvasás volt
	dec	hl			; HL' a szektorbuffer fizikai egységszámára mutat
	ld	(hl),000h		; buffer felszabadítása
	dec	hl
	dec	hl			; HL' a szektorbuffer elejére mutat
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D2EBh)
;
	.dw	0D2EBh			; az adott szektorbuffert beállítja elsõ szektorbuffernek
;
LC89D:	exx
	jr	LC86A			; ugrás a ciklus elejére
LC8A0:	bit	7,(hl)			; flag bájt ellenõrzése
	jr	z,LC89D			; ugrás, ha a buffert nem módosították (nem "piszkos")
	exx
	push	de			; DE a verembe (átvitel aktuális kezdõ memóriacíme)
	exx
	ld	bc,00008h
	add	hl,bc			; HL' a szektorbuffer adatterületére mutat
	ex	(sp),hl			; DE bemásolása HL'-be, adatterület címe a verembe
	ld	d,e			; DE'= szektorbuffer címe - fájlmutató szektorcíme (alsó bájt)
	ld	e,b			; E=0
	add	hl,de			; DE'-ben negatív szám van (!)
	add	hl,de			; HL= átvitel memóriacíme megnövelve az aktuális szektornak megfelelõ pozícióval
	ex	de,hl			; memóriacím DE-be
	pop	hl			; HL= szektorbuffer adatterülete
	ld	bc,00200h		; BC= 512 bájtot másol
	ldir				; buffer átmásolása a memóriába
	jr	LC89D			; ugrás a folytatáshoz
;
LC8B9:	exx
	pop	bc			; verem kitakarítása
	ret


;
;
;	Fájlmutató következõ szektorra állítása
;	in:  HL - a fizikai meghajtó táblázatára mutat
;	out:  A - hibakód
;	     DE - megõrzõdik
;	     HL - megõrzõdik
;
LC8BC:	xor	a			; hibakód törlése
	bit	6,(iy+007h)		; fájlmutató következõ szektorra léptetésének engedélyezése
	ret	z			; visszatérés, ha nem engedélyezett
	res	6,(iy+007h)		; továbbiakban léptetés tiltása
	ld	a,(0D090h)		; A= fájlmutató szektorsorszáma a klaszteren belül
	inc	a			; szektorsorszám növelése
	cp	(iy+013h)		; klaszterenkénti szektorszám
	jr	nz,LC8ED		; ugrás, ha nem az utolsó szektor volt a klaszteren belül
	push	de			; DE mentése
	ld	de,(0D08Eh)		; DE= fájlmutató klaszter sorszáma a file FAT láncolatában
	inc	de			; klasztersorszám növelése,
	ld	(0D08Eh),de		; majd az új érték elmentése
	ld	de,(0D094h)		; DE= fájlmutató tényleges klaszterazonosítója
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D4C8h)
;
	.dw	0D4C8h			; adott klaszterhez tartozó FAT bejegyzés kiolvasása
;
	ld	(0D094h),de		; új klaszterazonosító elmentése
	bit	7,d
	pop	de			; DE belépéskori értékének visszaállítása
	ld	a,0A5h			; hiba: .FILE - hibás FAT láncolat
	ret	nz			; visszatérés, ha a kiolvasott klaszterazonosító >= 08000h
	xor	a			; A reg. = klaszteren belüli szektorsorszám
LC8ED:	ld	(0D090h),a		; fájlmutató új szektorsorszámának elmentése
	xor	a			; hibajelzés törlése
	ret


;
;
;	Fájlmutató abszolút szektorcímének kiszámítása
;	in:  HL - a fizikai meghajtó táblázatára mutat
;	out: DE - megõrzõdik
;	     HL - megõrzõdik
;
LC8F2:	push	de			; DE mentése
	ld	a,(0D090h)		; A= fájlmutató szektorsorszáma a klaszteren belül
	ld	de,(0D094h)		; DE= fájlmutató tényleges klaszterazonosítója
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D4F1h)
;
	.dw	0D4F1h			; abszolút szektorcím kiszámítása a klaszter sorszámából
;
	ld	(0D096h),de		; abszolút szektorcím mentése
	pop	de			; DE visszaállítása
	ret


;
;
;	Fájl írás vagy olvasás egy szektoron belül (szektorbufferen keresztül)
;	in:  BC - fájlmutató szektoron belüli bájtcíme (0..511)
;	     DE - a szektorban lévõ átvivendõ bájtok száma (0..512)
;	     HL - a fizikai meghajtó táblázatára mutat
;	out: BC - átvitt bájtok
;	     HL - megõrzõdik
;	     IX - megõrzõdik
;
LC905:	push	hl			; HL mentése
	ex	(sp),ix			; IX= meghajtó táblázatcíme, régi érték a verembe
	push	de			; átvivendõ bájtok száma a verembe
	push	bc			; fájlmutató a verembe
	bit	0,(iy+007h)		; írás 0/olvasás 1 (?)
	jr	nz,LC935		; ugrás, ha olvasás
	bit	1,d
	jr	nz,LC938		; ugrás, ha az írandó bájtok száma >= 511 (a teljes szektort írni kell)
	bit	1,(iy+007h)		; 1 - klaszter adatterületét inicializálni kell (???)
	jr	nz,LC935		; ugrás, ha igen
	push	de			; DE mentése
	ld	hl,(0D08Ah)		; HL= lemezes átvitel (írás) hossza
	ld	de,(0D098h)		; DE= íráshoz szükséges fájlméret-növelés bájtokban
	or	a
	sbc	hl,de			; HL= az eredeti fájlméreten belül írandó bájtok száma
	pop	de			; DE visszaállítása
	jr	c,LC932			; ugrás, ha több bájttal kell növelni a fájl méretét, mint amit írni akarunk (lesz nem használt rés)
	ld	a,b
	or	c
	jr	nz,LC935		; ugrás, ha BC nem nulla
	sbc	hl,de			; HL= a fájlon belüli bájtok - a most átvivendõ bájtok
	jr	c,LC938			; ugrás, ha a jelenleg átvivendõ bájtok nem férnek a fájlba
	jr	LC935			; ugrás
LC932:	add	hl,bc			; HL= a fájlon belüli bájtok + fájlmutató szektoron belüli bájtcíme
	jr	nc,LC938
LC935:	ld	b,003h			; B= hibakezelés esetén lehet IGNORE; ha nem találja a bufferekben töltse be a lemezrõl
	.db	021h			; a következõ bájtokkal: ld hl,00206h (elfedi ld b,2 -t)
LC938:	ld	b,002h			; B= hibakezelés esetén lehet IGNORE; ha nincs beolvasva a szektorbuffer, csak egy "üres" buffert ad vissza
	ld	de,(0D096h)		; DE= fájlmutató abszolút szektorcíme
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D3A4h)
;
	.dw	0D3A4h			; DE-ben adott szektor beolvasása (szektorbufferbe)
;
	pop	de			; DE= fájlmutató szektoron belüli bájtcíme
	add	hl,de
	ld	bc,0000Bh
	add	hl,bc			; HL a szektorbuffer adatterületén a fájlmutató pozíciójában
	pop	bc			; BC= a szektorban lévõ átvivendõ bájtok száma
	push	de
	push	bc
	ld	de,(0D088h)		; DE= lemezes átvitel (írás/olvasás) kezdõ memóriacíme
	push	de			; memóriacím a verembe
	push	bc
	push	hl			; szektoron belüli fájlmutató mentése
	ld	a,(0DFF7h)		; A reg.= a 3. memórialap lapozása (ld. pdf 94. oldal)
	or	a
	ld	hl,0FFFFh
	jr	nz,LC95F		; ugrás, ha a csatoló belsõ RAM-ja van kiválasztva
	ld	hl,0BFFFh
LC95F:	sbc	hl,de
	jr	c,LC986			; ugrás, ha a kezdõ cím a megengedett terület felett van
	dec	bc			; BC= átvivendõ bájtok száma -1
	sbc	hl,bc
	jr	nc,LC96B		; ugrás, ha az átvivendõ adathossz még belefér a memóriába
	add	hl,bc
	ld	b,h			; átviteli hossz limitálása a memóriaméretre
	ld	c,l
LC96B:	inc	bc			; átviteli hossz növelése eggyel (a kezdõ bájtra kerül még egy bájt)
	pop	hl			; HL= fájlmutató a szektoron belül
	push	bc			; limitált átviteli hossz a verembe
	bit	0,(iy+007h)		; írás 0/olvasás 1 (?)
	jr	nz,LC975		; ugrás, ha olvasás
	ex	de,hl			; cél és forrás felcserélése
LC975:	ldir				; adatok mozgatása a szektorbuffer és a "memória" között
	jr	nz,LC97A		; ugrás, ha olvasás
	ex	de,hl			; cél és forrás visszacserélése
LC97A:	pop	bc			; BC= limitált átviteli hossz a verembõl
	ex	(sp),hl			; HL= belépéskori átviteli hossz, régi érték a verembe
	or	a
	sbc	hl,bc
	ld	b,h			; BC= át nem vitt bájtok száma
	ld	c,l
	pop	hl			; HL visszaállítása (fájlmutató)
	jr	z,LC9A0			; ugrás, ha minden bájtot átvitt
	push	bc			; át nem vitt bájtok száma a verembe
	push	hl			; fájlmutató a verembe
LC986:	pop	hl			; fájlmutató vissza HL-be
	res	7,d			; memóriacím felsõ két bitjének nullázása (0. lapra mutat)
	res	6,d
	di				; megszakítások tiltása
	ld	a,0F8h			; lapozás: U3,U1,U2,EXT
	out	(002h),a		; memórialapozó regiszter írása
	bit	0,(iy+007h)		; írás 0/olvasás 1 (?)
	jr	nz,LC997		; ugrás, ha olvasás
	ex	de,hl			; cél és forrás felcserélése
LC997:	ldir				; adatok mozgatása a szektorbuffer és az U3 memória között
	ld	a,(0DFFFh)		; A reg.= P_SAVE másolata
	out	(002h),a		; memórialapozás helyreállítása
	ei				; megszakítások engedélyezése
	pop	bc			; BC= legutóbb átvitt bájtok száma
LC9A0:	pop	hl			; HL= kezdõ memóriacím a verembõl
	pop	bc			; BC= összes átvitt bájtok száma
	add	hl,bc			; átviteli memóriacím növelése az átvitt bájtok számával
	ld	(0D088h),hl		; új átviteli memóriacím letárolása a belsõ változóba
	bit	0,(iy+007h)		; írás 0/olvasás 1 (?)
	jr	nz,LC9B1		; ugrás, ha olvasás
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D442h)
;
	.dw	0D442h			; aktuális szektorbuffer "piszkos"-nak jelölése
;
LC9B1:	pop	hl			; HL= fájlmutató szektoron belüli bájtcíme
	add	hl,bc			; fájlmutató növelése az átvitt bájtok számával
	bit	1,h
	jr	z,LC9BF			; ugrás, ha nem nagyobb 511-nél
	ld	hl,(0D069h)		; HL= aktuális szektorbuffer címe
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D2E8h)
;
	.dw	0D2E8h			; HL-ben adott szektorbuffert elmenti, ha piszkos, és beállítja elsõ szektorbuffernek
;
LC9BF:	ex	(sp),ix			; IX helyreállítása
	pop	hl			; HL= meghajtó táblázatcíme
	ret


;
;
;	Átvitt hossz és hátralévõ bájtok számának módosítása 
;	in:  BC - átvitt bájtok
;	out: BC - megõrzõdik
;	     HL - megõrzõdik
;
LC9C3:	push	hl			; HL mentése
	ld	hl,(0D08Ch)		; HL= eddig a lemezrõl beolvasott hossz
	add	hl,bc			; hossz növelése a most átvitt bájtok számával
	ld	(0D08Ch),hl		; új érték mentése
	ld	hl,(0D08Ah)		; HL= lemezes átvitel (írás/olvasás) hossza
	sbc	hl,bc			; hátralévõ bájtok számának csökkentése
	ld	(0D08Ah),hl		; új érték mentése
	pop	hl			; HL visszaállítása
	ret


;
;
;	Olvasandó/írandó hossz ellenõrzése, fájlmutatónak megfelelõ klaszter/szektor/bájt cím kiszámítása
;	(max. 08000h klaszter hosszúságú fájlokat kezel)
;	  - olvasásnál: ha max. 64kB-al akartunk többet olvasni, módosítja az olvasási hosszt
;	                és nem jelez hibát
;	  - írásnál: ha fájl vége után is tart az írás, kibõvíti a fájl FAT láncolatát
;	             a szükséges klaszterszámmal, és a fájl méretét megnöveli az FCB-ben
;	in:  HL - a fizikai meghajtó táblázatára mutat
;	     IX - nyitott FCB
;	out:  A - hibakód
;	     HL - megõrzõdik
;
LC9D5:	push	hl			; HL mentése	
	ld	c,(ix+028h)		; DE:BC tartalmazza a fájlmutatót az FCB-bõl
	ld	b,(ix+029h)
	ld	e,(ix+02Ah)
	ld	d,(ix+02Bh)
	push	de			; 32 bites fájlmutató a verembe
	push	bc
	call	LCAE1			; fájlmutató konvertálása klaszter/szektor/bájt címzésre
	jr	nz,LCA07		; ugrás, ha nem megengedett cím keletkezett
	ld	(0D08Eh),de		; DE= klaszter sorszáma a file FAT láncolatában
	ld	(0D090h),a		; A = szektorsorszám a klaszteren belül
	ld	(0D091h),bc		; BC= szektoron belüli bájtcím (<512)
	pop	hl			; HL= fájlmutató alsó szava
	ld	de,(0D08Ah)		; DE= lemezrõl olvasandó/írandó hossz
	dec	de
	add	hl,de			; fájlmutató alsó szavának növelése a hosszal-1 (utolsó olvasandó bájt)
	ex	(sp),hl			; fájlmutató felsõ szó HL-be
	pop	bc			; megnövelt alsó szó BC-be
	ex	de,hl			; HL= hossz-1 DE= fájlmutató eredeti felsõ szava
	ex	(sp),hl			; hossz-1 mentése a verembe, HL-be a belépéskori érték
	jr	nc,LCA02		; ugrás ha nincs átvitel a fájlmutató alsó szavának növelésekor
	inc	de			; felsõ szó növelése, ha szükséges
LCA02:	push	de			; utolsó bájt 32 bites címe a verembe
	push	bc
	call	LCAE1			; utolsó bájt címének konvertálása klaszter/szektor/bájt címzésre
LCA07:	jr	nz,LCA6F		; ugrás, ha nem megengedett cím keletkezett
	push	de			; záró klaszter sorszám mentése
	ld	c,(ix+017h)		; fájlméret betöltése DE:BC-be
	ld	b,(ix+018h)
	ld	e,(ix+019h)
	ld	d,(ix+01Ah)
	ld	a,b			; fájlméret csökkentése eggyel
	or	c			; BC vizsgálata
	dec	bc			; BC csökkentése eggyel, nem állítja a jelzõbiteket
	jr	nz,LCA1E		; ugrás, ha az eredeti alsó szó nem nulla (a felsõ szót nem kell csökkenteni)
	or	d
	or	e			; DE vizsgálata
	dec	de			; DE csökkentése
LCA1E:	push	de			; fájlméret-1 a verembe
	push	bc
	call	nz,LCAE1		; fájlméret-1 konvertálása a klaszterben adott hossz meghatározásához, ha a fájlméret nem nulla
	exx
	pop	hl			; DE':HL'= fájlméret-1
	pop	de
	exx
	pop	bc			; BC= utolsó olvasandó bájt klaszterének sorszáma
	jr	nz,LCA6F		; ugrás, ha nem megengedett cím keletkezett a fájlméretbõl
	exx
	pop	bc			; BC'= utolsó bájt címének alsó szava
	xor	a			; CY nullázása a kivonáshoz
	sbc	hl,bc			; utolsó bájt cím alsó szavának kivonása a fájlméretbõl
	ex	(sp),hl			; alsó szavak különbsége a verembe
	ex	de,hl			; HL'= fájlméret-1 felsõ szava DE'= utolsó bájt címének felsõ szava
	sbc	hl,de			; HL'= felsõ szavak különbsége, CY=1 ha utolsó bájt címe > (fájlméret-1)
	exx
	bit	7,d			; D reg. 7. bitjének tesztelése, CY-t nem változtatja
	ex	af,af'			; flag-ek mentés
	bit	0,(iy+007h)		; írás vagy olvasás jelzése (?)
	jp	nz,LCAC2		; ugrás, ha olvasás (?)
	bit	5,(ix+020h)		; bit tesztelés az FCB 20h-ik bájtjában (nem dokumentált bájt)
	ld	a,09Ah			; hibakód: .FILRO - "csak olvasható" fájlt akartunk írni vagy törölni
	jr	nz,LCA70		; ugrás, ha "csak olvasható" a fájl (?)
	set	6,(ix+020h)		; bit beállítás az FCB 20h-ik bájtjában (nem dokumentált bájt)
	push	hl			; HL belépéskori értékének mentése
	ld	h,b			; HL= az utolsó írandó bájt klaszterének sorszám
	ld	l,c
	inc	de			; DE= (fájlméret-1)-bõl számított záró klaszter sorszám +1
	or	a			; CY nullázása
	sbc	hl,de
	ld	c,l			; BC= utolsó írandó bájt klaszterének sorszám - fájlméret klasztersorszám
	ld	b,h
	inc	bc
	pop	hl			; HL-be a belépéskori érték
	jr	c,LCA85			; ugrás, ha a fájlméret klaszterszám >= az utolsó írandó bájt klasztersorszáma
	call	LC28C			; BC-ben adott számú elembõl álló FAT láncolat létrehozása
	jr	nz,LCA70		; ugrás, ha hiba történt
	dec	de			; DE= (fájlméret-1)-bõl számított záró klaszter sorszám
	bit	7,d
	jr	nz,LCA73		; ugrás, ha a klaszterek száma >= 08000h
	push	bc			; BC mentése
	call	LCB17			; fájl láncolaton belüli klasztersorszám tényleges klaszterazonosítóvá konvertálása
	pop	bc			; BC= bõvítõ FAT láncolat kezdete  DE= a fájl jelenlegi utolsó klasztere
	jr	nz,LCA70		; ugrás, ha hiba történt
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D512h)
;
	.dw	0D512h			; FAT elem beállítása (piszkos diszk megtisztítása nélkül)
;					; a fájl korábbi FAT láncolatához hozzáfûzi a bõvítõ láncolatot
	jr	LCA85			; ugrás a fájlméret beállítására
LCA6F:	pop	de			; hiba esetén a verem kitisztítása
LCA70:	pop	de
	pop	de
	ret
;
LCA73:	ld	(ix+021h),c		; FCB-beli klasztermutatók beállítása
	ld	(ix+022h),b		; kezdõ klaszter= bõvítõ FAT láncolat kezdete
	ld	(ix+023h),c		; aktuális klaszter= bõvítõ FAT láncolat kezdete
	ld	(ix+024h),b
	ld	(ix+025h),a		; aktuális klaszter sorszáma= 0000h
	ld	(ix+026h),a
LCA85:	exx
	ex	af,af'			; elmentett jelzõbitek visszaállítása
	jr	nz,LCA8B		; ugrás, ha a klaszterben adott fájlhossz >08000h (D reg. korábbi értékének 7. bitje nem nulla volt)
	jr	nc,LCA9D		; ugrás, ha utolsó bájt címe <= (fájlméret-1)
LCA8B:	inc	bc			; BC'= utolsó bájt címének alsó szava +1
	ld	a,b			; /DE'= utolsó bájt címének felsõ szava/
	or	c
	jr	nz,LCA91		; ugrás ha nem volt átvitel BC növelésekor
	inc	de			; DE' növelése, ha szükséges
LCA91:	ld	(ix+017h),c		; új fájlméret beállítása az FCB-ben
	ld	(ix+018h),b
	ld	(ix+019h),e
	ld	(ix+01Ah),d
LCA9D:	pop	bc			; BC'= (fájlméret-1 - utolsó bájt cím) alsó szava
	pop	de			; DE'= írandó hossz-1
	ld	a,b			; /HL'= felsõ szavak különbsége/
	or	c
	dec	bc			; HL':BC'-ben lévõ különbség csökkentése 1-el
	jr	nz,LCAA5		; ugrás, ha nincs alulcsordulás az alsó szóról
	dec	hl
LCAA5:	bit	7,h			; H' reg. 7 bitje (alulcsordulásnál 1-be vált)
	jr	z,LCAB9			; ugrás, ha biztosan nem történt alulcsordulás (utolsó bájt címe < fájlméret-1)
	ld	a,h
	and	l
	inc	a
	ld	hl,0FFFFh		; 64kB-nál nagyobb különbség jelzése - pl. a fájlírás a valós fájlméret után kezdõdik
	jr	nz,LCABC		; ugrás, ha a csökkentés után HL' nem 0FFFFh volt
	inc	hl			; HL'=0000h
	sbc	hl,bc			; BC'=-BC' az íráshoz szükséges bõvítés bájtszáma
	jr	nz,LCABC		; ugrás, ha nem nulla
	dec	hl			; HL'=0FFFFh
	jr	LCABC
LCAB9:	ld	hl,00000h
LCABC:	ld	(0D098h),hl		; íráshoz szükséges fájlméret-növelés bájtokban
	exx
	xor	a			; hibakód törlése
	ret
;
LCAC2:	ex	af,af'			; fájlolvasás esetén: elmentett jelzõbitek visszaállítása
	pop	de			; DE= (fájlméret-1 - utolsó bájt cím) alsó szava
	ex	(sp),hl			; HL=olvasandó hossz-1, HL belépéskori értékének mentése
	jr	nz,LCACE		; ugrás, ha a klaszterben adott fájlhossz >08000h (D reg. korábbi értékének 7. bitje nem nulla volt)
	jr	nc,LCADE		; ugrás, ha utolsó bájt címe <= (fájlméret-1), A=0
	exx
	ld	a,h			; HL'= (fájlméret-1 - utolsó bájt cím) felsõ szava
	and	l			; 0FFFFh -nak kell lennie (max. 64kB-al akartunk többet olvasni)
	inc	a			; ebben az esetben A=00h, ZF=1
	exx
LCACE:	ld	a,0ECh			; MOPS hibakód: .EOF - end of file hiba
	jr	nz,LCADE		; ugrás, ha ZF hibát jelez (ZF=0)
	add	hl,de			; HL= (olvasandó hossz-1) - amennyivel többet akartunk olvasni a fájl hosszánál (DE-ben negatív szám van)
	jr	nc,LCADE		; ugrás, ha továbbra is negatív érték adódik-> a hiba nem kezelhetõ
	inc	hl			; növeli HL-et, mert eddig olvasandó hossz-1 -el számolt
	ld	(0D08Ah),hl		; a hiba javítva: új olvasandó hossz érték (csak a fájl végéig olvas)
	set	7,(iy+007h)		; jelzés
	xor	a			; hibakód törlése
LCADE:	pop	hl			; HL belépéskori értékének visszaállítása
	or	a
	ret


;
;
;	Fájlmutató konvertálása klaszter/szektor/bájt címzésre
;	in:  BC - fájlmutató alsó szó
;	     DE - fájlmutató felsõ szó
;	     HL - a fizikai meghajtó táblázatára mutat
;	out:  A - szektorsorszám a klaszteren belül
;	     BC - szektoron belüli bájtcím (<512)
;	     DE - klaszter sorszáma a file FAT láncolatában (?)
;	     HL - belépéskori érték megõrizve
;	     ZF - 0: hiba történt
;
LCAE1:	push	hl			; HL mentése
	ld	a,b			; fájlmutató osztása 512-vel
	srl	d
	rr	e
	rra				; eredmény DE:A regiszterhármasban (szektor cím)
	ld	b,000h
	rl	b			; maradék BC-ben
	push	bc			; maradék a verembe
	ld	bc,0000Ah
	add	hl,bc
	push	af
	and	(hl)			; maszkolás a klaszter szektorszámának megfelelõen
	ld	c,a			; eredmény C-be
	ld	a,(hl)
	inc	a			; a maszk eggyel növelve megadja a klaszterenkénti szektorszámot
	ld	(0D093h),a		; klaszterenkénti szektorszám mentése (?)
	pop	af
	inc	hl
	ld	b,(hl)			; B= klaszterenkénti szektorszám 2 alapú logaritmusa(?)
	inc	b			; B növelése eggyel a DJNZ utasításhoz
	jr	LCB04			; ugrás a ciklus tesztfeltételére
LCAFF:	srl	d			; DE:A regiszterhármas jobbraléptetése B-szer
	rr	e			; (osztás a klaszterenkénti szektorszámmal)
	rra
LCB04:	djnz	LCAFF
	inc	d
	dec	d
	jr	nz,LCB12		; ugrás, ha D nem nulla
	bit	7,e
	jr	nz,LCB12		; ugrás, ha E regiszter legfelsõ bitje sem nulla
	ld	d,e			; DE= klaszter sorszáma a file FAT láncolatában (?)
	ld	e,a
	ld	a,c			; A= szektorsorszám a klaszteren belül
;
	.db	021h			; a következõ 2 bájttal ezt az utasítást adja:ld hl,0A53Eh
;
LCB12:	ld	a,0A5h			; hibakód beállítás, ha az LCB12 címre ugrik: .FILE - sérült FAT láncolat
	pop	bc			; BC szektoron belüli bájtcím (<512)
	pop	hl			; HL visszaállítása
	ret


;
;
;	Fájl láncolaton belüli klasztersorszám tényleges klaszterazonosítóvá konvertálása
;	in:  DE - fájl FAT láncolatán belüli klaszter sorszám
;	     HL - a fizikai meghajtó táblázatára mutat
;	     IX - nyitott FCB
;	out: DE - a FAT táblázaton belüli klaszter sorszám
;	     HL - megõrzõdik
;	     IX - megõrzõdik
;
LCB17:	push	hl
	ex	de,hl			; HL= keresett sorszám
	ld	e,(ix+023h)		; DE= ? fájl aktuális klasztere
	ld	d,(ix+024h)
	ld	a,d
	or	e
	jr	z,LCB44			; ugrás, ha DE= 0000h
	ld	c,(ix+025h)		; BC= ? fájl aktuális klaszterének sorszáma (a fájl FAT láncolatában)
	ld	b,(ix+026h)
	sbc	hl,bc
	jr	nc,LCB34		; ugrás ha a cél sorszám >= az aktuális sorszámmal
	add	hl,bc			; egyébként a fájl elejérõl indul
	ld	e,(ix+021h)		; DE= ? a fájl elsõ klasztere
	ld	d,(ix+022h)
LCB34:	ex	(sp),hl			; HL a fizikai meghajtó táblázatára mutat
	pop	bc			; BC= klaszterek száma
LCB36:	ld	a,b			; ciklusszámláló (BC) ellenõrzése
	or	c
	ret	z			; visszatérés, ha BC= 0000h
	dec	bc			; ciklusszámláló csökkentése
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D4C8h)
;
	.dw	0D4C8h			; adott klaszterhez tartozó FAT bejegyzés kiolvasása
;
	bit	7,d
	jr	z,LCB36			; ismétlés, ha még nincs fájl vége jelzés (valójában: DE>=08000h)
	.db	03Eh			; a következõ bájttal: ld a,0E1h (elfedi pop hl-t)
LCB44:	pop	hl
	ld	a,0A5h			; hiba: .FILE - a FAT láncolat rövidebb mint, ami a fájl méretébõl adódik
	or	a
	ret



;
;
;	DISKIO belépési pont
;	in:   A - parancskód
;	      B - meghajtó kiválasztása vagy meghajtó maszk (0. parancs)
;	      C - oldal száma
;	      D - sáv száma
;	      E - szektor száma
;	      H - floppy vezérlõ paraméterbájt
;	      L - (átvivendõ) szektorok száma
;	     IX - diszk átviteli cím
;	out:  A - hibajelzõ bitek
;	      F - jelzõbitek "OR A" utasítással beállítva
;	      B - változatlan (kivéve 7. parancs)
;	      L - át nem vitt szektorok száma vagy meghajtó típusa (8. parancs)
;	     összes többi regiszter (normál és másodlagos) - megõrzõdik
;
LCB49:	push	iy			; régi adatterület báziscímének mentése
	ld	iy,0D080h		; új adatterület-báziscím beállítása
	ld	(iy-04Ah),06Eh		; belsõ idõzítõ (SEL_TIME) beállítása 110-re
	ld	(iy-04Fh),a		; belépési paraméterek lementése
	ld	(iy-04Dh),c
	ld	(iy-04Bh),e
	ld	(iy-04Ch),d
	push	de
	push	ix
	pop	de			; DE= diszk átviteli cím
	push	de
	push	bc
	ld	c,(iy-055h)		; C= floppy illesztõ kártya csatlakozó száma (alap I/O port cím)
	or	a
	jr	z,LCB86			; ugrás, ha A=0
	sub	007h
	jp	c,LCBFC			; ugrás, ha A<7
	jr	z,LCB81			; ugrás, ha A=7
	dec	a
	jr	z,LCBB3			; ugrás, ha A=8
LCB75:	ld	a,080h			; hibajelzõ: ismeretlen parancs
	ld	l,000h
LCB79:	pop	bc
LCB7A:	pop	ix
	pop	de
	pop	iy
	or	a			; flag-ek beállítása
	ret				; visszatérés a hívóhoz


;
;
;	DISKIO: 7. parancs (nem használt)
;
LCB81:	pop	bc
	ld	b,a			; B= 00h
	ld	l,a			; L= 00h
	jr	LCB7A			; ugrás a befejezésre (A reg.= 00h)


;
;
;	DISKIO: 0. parancs - diszk-rendszer reset
;	in:  B - meghajtó maszk
;	out: -
;
LCB86:	ld	a,b			; A reg.= meghajtó maszk
	and	00Fh			; csak az alsó 4 bit meghagyása -> minden bit egy meghajtó
	push	iy
LCB8B:	srl	a			; aktuális meghajtó maszk-bitjének kiléptetése CY-be
	jr	nc,LCB93		; ugrás, ha nem kell reset-elni
	ld	(iy-053h),0FFh		; aktuális sáv beállítása "határozatlan" értékre
LCB93:	inc	iy
	jr	nz,LCB8B		; ismétlés, ha van még hátra meghajtó
	pop	iy
	in	a,(c)			; A reg.= FDC állapotregiszter
	rrca
	jr	nc,LCBA2		; ugrás, ha a BUSY jel nem aktív
	ld	a,0D0h			; A reg.= befejezés interrupt nélkül parancs
	out	(c),a			; parancs az FDC-nek
LCBA2:	xor	a
	cp	b			; meghajtómaszk ellenõrzése
	jr	nz,LCB79		; visszatérés a funkcióból, ha B nem 0 volt
	xor	a
	set	2,c			; C= paraméter regiszter címe
	out	(c),a			; regiszter kinullázása (egy meghajtó sincs kiválasztva)
	ld	(0DFFBh),a		; érték beállítás a RAM változóba
	ld	(iy-054h),a		; és a 0D02Ch címre is
	jr	LCB79			; visszatérés a funkcióból


;
;
;	DISKIO: 8. parancs - meghajtó vizsgálata
;	in:   B - kiválasztott meghajtó (1,2,4,8) vagy 0 ha a meghajtók számának vizsgálata kell
;	out:  A - hibakód vagy 0 ha egy meghajtó van és <>0 ha kettõ
;
LCBB3:	ld	(iy-04Eh),040h		; motor bekapcsolt állapot jelzése a flag bájtban (0D032h)
	ld	a,b			; A reg.= meghajtót kiválasztó kód
	neg				; A reg.= 0 - A reg.
	and	b			; csak a legkisebb sorszámú meghajtót hagyja meg, ha több bit is aktív lett volna
	and	00Fh
	jr	z,LCBEB			; ugrás, ha nincs meghajtó megadva
	call	LCDE0			; A reg.-ben adott meghajtó alaphelyzetbe állítása (fej a 0. sávra)
	call	LCE47			; várakozás
	ld	d,032h			; D= 50 sávot fog befelé léptetni
LCBC7:	ld	b,058h			; B= FDC Step In (fej mozgatása a következõ nagyobb sorszámú sávra)
	call	LCDF7			; parancs végrehajtása
	dec	d
	jr	nz,LCBC7		; ismétlés 50-szer
	call	LCE47			; várakozás
LCBD2:	ld	b,078h			; B= FDC Step Out (fej mozgatása a következõ kisebb sorszámú sávra)
	call	LCDF7			; parancs végrehajtása
	jr	nz,LCBE0		; ugrás, ha elérte a 0. sávot
	inc	d
	jr	nz,LCBD2		; ismétlés legfeljebb 256-szor
	ld	a,001h			; hibakód: a meghajtó nem üzemkész
	jr	LCBF6			; ugrás a befejezésre
;
LCBE0:	ld	l,000h			; 40 sávos meghajtó jelzése L-ben
	ld	a,d			; A reg.= kiléptetések száma
	sub	031h			; A reg.= A reg. - 49
	ld	a,l			; hibakód: nincs hiba
	jr	c,LCBF6			; ugrás, ha 49-nél kevesebbszer kellett kifelé léptetni (L= 000h)
	dec	l			; L= 0FFh -> 80 sávos a meghajtó
	jr	LCBF6			; ugrás a befejezésre
;
LCBEB:	inc	a			; A reg.= 001h (A: meghajtó)
	call	LCDE0			; adott meghajtó alaphelyzetbe állítása
	sub	002h
	ld	a,002h			; A reg.= 002h (B: meghajtó)
	call	z,LCDE0			; ha volt A: meghajtó, akkor B: meghajtó alaphelyzetbe állítása
LCBF6:	call	LCE47			; várakozás
	jp	LCB79			; visszatérés a funkcióból


;
;
;	DISKIO: 1.-6. parancs
;	in:   B - meghajtót kiválasztó kód (1,2,4,8)
;	      C - floppy illesztõ alap I/O címe
;	     DE - diszk átviteli cím
;	      H - floppy vezérlõ paraméterbájt
;	      L - szektorok száma
;	out:  A - hibajelzõ bitek
;	      L - át nem vitt szektorok száma
;
LCBFC:	ld	a,(0DFFBh)		; A reg.= paraméter regiszter másolata
	and	040h			; motorvezérlõ bit meghagyása
	ld	(iy-04Eh),a		; kezdõérték a flag bájtba is (0D032h)
	ld	a,b			; A reg.= meghajtót kiválasztó kód
	neg
	and	b			; csak a legkisebb sorszámút hagyja meg, ha több bit is aktív lett volna
	and	00Fh			; összesen 4 meghajtót kezel, ami az alsó 4 biten van tárolva
	jp	z,LCB75			; ha nulla, akkor visszatérés a funkcióból, hibajelzés: nincs megadva meghajtó
	push	de			; diszk átviteli cím a verembe
	ld	e,a			; meghajtó bit E-be
	push	iy
	pop	ix			; IX= 0D080h
LCC13:	inc	ix			; IX eltolása a kiválasztott meghajtónak megfelelõen (1..4)
	rrca
	jr	nc,LCC13
	ld	d,(ix-054h)		; D= meghajtó aktuális sáv sorszáma (0D02Dh..0D030h címrõl)
	bit	0,(iy-04Dh)		; oldal szám ellenõrzése
	jr	z,LCC23			; ugrás, ha a 0. oldal kell
	set	7,e			; 7.bit beállítása E-ben
LCC23:	bit	5,h			; 5.bit átmásolása a paraméterbájtból (dupla sûrûségû mód)
	jr	z,LCC29
	set	5,e
LCC29:	set	6,e			; 6.bit beállítása E-ben: motor bekapcsolása
	ld	a,e			; paraméter regiszterbe írandó érték A reg.-be is
	ld	(0DFFBh),a		; port másolatának mentése a RAM változóba
	set	2,c			; C a paraméter regiszter címére mutat (x4h)
	out	(c),a			; paraméter regiszter beállítása
	res	2,c			; C visszaállítása az alap I/O címre
	xor	(iy-054h)		; 0D02Ch cím alsó 4 bitjének invertálása a kiválasztott meghajtóval
	and	00Fh
	jr	z,LCC42			; ugrás, ha korábban is az aktuális meghajtó volt kiválasztva
	inc	(iy-04Eh)		; fej felemelés jelzése a flag bájt 0. bitjén (0D032h)
	ld	(iy-054h),e		; aktuális paraméter regiszter mentése a 0D02Ch címre is
LCC42:	inc	d			; meghajtó aktuális sávszámának növelése
	jr	nz,LCC4C		; ugrás, ha nem 0FFh volt
	inc	d			; D= 001h (megõrzõdik a szubrutin-hívások után)
	call	LCDF5			; FDC restore: fej mozgatása a 0. sávra
	call	LCE47			; várakozás
LCC4C:	dec	d			; D= ismét a meghajtó aktuális sávszáma
	ld	a,(iy-04Ch)		; A reg.= beállítandó sávszám
	ld	e,a			; beállítandó sávszám E-be is
	inc	a
	jr	nz,LCC55		; ugrás, ha nem 0FFh a megadott sávszám
	ld	e,d			; aktuális sávszám másolása E-be
LCC55:	push	de			; aktuális és beállítandó sávszám a verembe
	bit	3,h			; duplapálya jelzõ bit vizsgálata a megadott paraméterbájtban
	jr	z,LCC5E			; ugrás, ha nem kell
	sla	d			; sávszámok szorzása 2-vel
	sla	e
LCC5E:	inc	c			; I/O cím növelése
	out	(c),d			; FDC sáv regiszter írása az aktuális sávszámmal
	inc	c			; I/O cím növelése
	ld	a,(iy-04Bh)		; A reg.= szektor (0D035h)
	out	(c),a			; FDC szektor regiszter írása
	inc	c			; I/O cím növelése
	out	(c),e			; FDC adat regiszter írása a beállítandó sávszámmal
	dec	c
	dec	c
	dec	c			; C vissza az alap I/O címre
	ld	a,d
	cp	e			; sávszámok összehasonlítása
	jr	z,LCC75			; ugrás, ha megegyeznek
	set	2,(iy-04Eh)		; flag bájtban (0D032h) a 2.bit beállítása
LCC75:	ld	b,018h			; B= FDC Seek (fej mozgatása az adat regiszterben lévõ sávra)
	call	LCDF7			; TYPE I Parancs végrehajtása
	pop	de			; sávszámok visszatöltése a verembõl
	inc	c			; I/O cím növelése
	out	(c),e			; FDC sáv regiszter írása az új sávszámmal
	dec	c
	ld	(ix-054h),e		; új sávszám beírása az aktuális meghajtó táblázatába
	ld	a,(iy-04Fh)		; A reg.= lementett parancskód (0D031h)
	ld	d,a			; parancskód D-be is
	sub	004h
	cp	002h
	jr	nc,LCC8E		; ugrás, ha 1,2,3,6 -os parancs volt
	ld	l,001h			; szektorszám beállítása 1-re
LCC8E:	ld	b,l			; szektorszám B-be is
	ex	(sp),hl			; HL= átviteli memóriacím, a módosított szektorszám a verembe
	call	LCE4F			; megszakítások tiltása
	push	af			; CY mentése
LCC94:	ld	a,082h			; FDC parancskód kialakítása A reg.-ben: 82h- olvasás, oldal ellenõrzéssel
	bit	0,(iy-04Dh)		; oldal száma (0D033h)
	jr	z,LCC9E			; ugrás, ha 0. oldal
	set	3,a			; 1. oldal bállítása az FDC parancskódban
LCC9E:	dec	d			; DISKIO parancskód csökkentése
	jr	z,LCCB8			; ugrás, ha 1. parancs volt (szektorok olvasása)
	add	a,020h			; írásflag beállítása az FDC parancskódban
	dec	d
	jr	z,LCCEA			; ugrás, ha 2. parancs volt (szektorok írása)
	sub	020h			; írásflag törlése
	dec	d
	jp	z,LCD15			; ugrás, ha 3. parancs volt (szektorok ellenõrzése)
	dec	d
	ld	a,0F8h			; A reg.= write track
	jr	z,LCCEA			; ugrás, ha 4. parancs volt (sáv formázása)
	dec	d
	ld	a,0E8h			; A reg.= read track
	jr	z,LCCB8			; ugrás, ha 5. parancs volt (sáv olvasása)
	ld	a,0C8h			; 6. parancs (cím olvasása)

;
;
;	1.(szektorok olvasása), 5.(sáv olvasása) és 6.(cím olvasása) parancs végrehajtása
;
LCCB8:	call	LCDB6			; parancs kiadása az FDC-nek
	jp	nz,LCD46		; ugrás, ha nem sikerült
	set	2,c			; I/O cím beállítása a hardver állapotregiszterre (x4h)
	ld	de,09B93h		; DE= várakozási idõ a parancs végrehajtásának elkezdéshez
LCCC3:	jr	LCCC5			; a pontos idõzítéshez kell (?)
LCCC5:	in	a,(c)			; állapotregiszter olvasása
	jp	m,LCCDA			; ugrás, ha a 7.bit=1 (DRQ)
	dec	de			; idõzítõ csökkentése
	in	a,(c)			; állapotregiszter olvasása
	jp	m,LCCDA			; ugrás, ha a 7.bit=1 (DRQ)
	ld	a,d			; idõzítõ ellenõrzése
	or	e
	jp	z,LCD46			; ugrás, ha letelt a megengedett idõ
	in	a,(c)			; állapotregiszter olvasása
	jp	p,LCCC3			; ugrás, ha a 7.bit=0 (nincs DRQ)
LCCDA:	dec	c			; C az FDC adatregiszterére mutat
	in	a,(c)			; adat beolvasása A reg.-be
	ld	(hl),a			; adat tárolása
	inc	hl			; memóriacím növelése
	inc	c			; I/O cím visszaállítása az állapotregiszterre
LCCE0:	in	a,(c)			; állapotregiszter olvasása
	jr	z,LCCE0			; ugrás, ha 0 (nincs INTRQ és nincs DRQ)
	jp	m,LCCDA			; ugrás, ha a 7.bit=1 (DRQ)
	jp	LCD5C			; ugrás a parancs befejezésére (INTRQ volt)

;
;
;	2.(szektorok írása) és 4.(sáv formázása) parancs végrehajtása
;
LCCEA:	call	LCDB6			; parancs kiadása az FDC-nek
	jr	nz,LCD46		; ugrás, ha nem sikerült
	set	2,c			; I/O cím beállítása a hardver állapotregiszterre (x4h)
	ld	de,0DF82h		; DE= várakozási idõ a parancs végrehajtásának elkezdéshez
LCCF4:	dec	de			; idõzítõ csökkentése
	ld	a,d			; idõzítõ ellenõrzése
	or	e
	jr	z,LCD46			; ugrás, ha letelt a megengedett idõ
	in	a,(c)			; állapotregiszter olvasása
	jp	m,LCD02			; ugrás, ha a 7.bit=1 (DRQ)
	jr	nz,LCD46		; ugrás, ha a 0.bit=1 (INTRQ)
	jr	LCCF4			; ugrás a várakozás folytatására
;
LCD02:	dec	c			; C az FDC adatregiszterére mutat
	ld	e,c			; cím E-be is
LCD04:	inc	c			; I/O cím visszaállítása az állapotregiszterre
	ld	d,(hl)			; írandó adat D-be
	inc	hl			; memóriacím növelése
LCD07:	in	a,(c)			; állapotregiszter olvasása
	jr	z,LCD07			; ugrás, ha 0 (nincs INTRQ és nincs DRQ)
	ld	c,e			; adatregiszter címe C-be
	out	(c),d			; adat írása
	jp	m,LCD04			; ugrás, ha a 7.bit=1 volt (DRQ)
	inc	c			; C az állapotregiszterre mutat
	dec	hl			; memóriacím visszaállítása
	jr	LCD5C			; ugrás a parancs befejezésére (INTRQ volt)

;
;
;	3.(szektorok ellenõrzése) parancs végrehajtása
;
LCD15:	call	LCDB6			; parancs kiadása az FDC-nek
	jr	nz,LCD46		; ugrás, ha nem sikerült
	set	2,c			; I/O cím beállítása a hardver állapotregiszterre (x4h)
	ld	de,09B93h		; DE= várakozási idõ a parancs végrehajtásának elkezdéshez
LCD1F:	jr	LCD21			; a pontos idõzítéshez kell (?)
LCD21:	in	a,(c)			; állapotregiszter olvasása
	jp	m,LCD35			; ugrás, ha a 7.bit=1 (DRQ)
	dec	de			; idõzítõ csökkentése
	in	a,(c)			; állapotregiszter olvasása
	jp	m,LCD35			; ugrás, ha a 7.bit=1 (DRQ)
	ld	a,d			; idõzítõ ellenõrzése
	or	e
	jr	z,LCD46			; ugrás, ha letelt a megengedett idõ
	in	a,(c)			; állapotregiszter olvasása
	jp	p,LCD1F			; ugrás, ha a 7.bit=0 (nincs DRQ)
LCD35:	dec	c			; C az FDC adatregiszterére mutat
	in	a,(c)			; adat beolvasása A reg.-be
	inc	c			; I/O cím visszaállítása az állapotregiszterre
	cp	(hl)			; adat összehasonlítása a memóriában lévõvel
	jr	nz,LCD52		; ugrás, ha nem egyeznek meg
	inc	hl			; memóriacím növelése
LCD3D:	in	a,(c)			; állapotregiszter olvasása
	jr	z,LCD3D			; ugrás, ha 0 (nincs INTRQ és nincs DRQ)
	jp	m,LCD35			; ugrás, ha a 7.bit=1 volt (DRQ)
	jr	LCD5C			; ugrás a parancs befejezésére (INTRQ volt)

;
;
;	Idõtúllépési hibák kezelése
;
LCD46:	ld	d,001h			; D= hibakód: nem üzemkész
	set	2,c			; I/O cím beállítása a hardver állapotregiszterre (x4h)
	in	a,(c)			; állapotregiszter olvasása
	and	001h			; INTRQ bit vizsgálata
	jr	nz,LCD5E		; ugrás, ha az FDC megszakításkérése aktív
	jr	LCD54			; egyébként az aktuális parancs befejezése

;
;
;	Szektor ellenõrzési hiba
;
LCD52:	ld	d,002h			; D= hibakód: hiba az adat-ellenõrzésnél
LCD54:	ld	a,0D0h			; A reg.= Forced Interrupt parancs (befejezi az aktuális parancs végrehajtását)
	res	2,c			; C visszaállítása az alap I/O címre
	out	(c),a			; FDC parancsregiszter írása
	jr	LCD80

;
;
;	Hibátlan parancsvégrehajtás
;
LCD5C:	ld	d,000h			; D= hibakód: nincs hiba
LCD5E:	res	2,c			; C visszaállítása az alap I/O címre
	in	a,(c)			; FDC állapotregiszterének olvasása (megszakításkérés nyugtázása)
	and	0DCh			; státuszbitek maszkolása
	jr	nz,LCD7F		; ugrás, ha valamelyik vizsgált bit aktív
	or	d			; D-ben lévõ hibakód ellenõrzése és bemásolása A reg.-be
	jr	nz,LCD7F		; ugrás, ha volt hiba
	dec	b			; szektorszámláló csökkentése
	jr	z,LCD7F			; ugrás, ha minden szektort átvitt
	inc	c
	inc	c			; C az FDC szektorregiszterére mutat
	in	a,(c)			; szektorcím beolvasása
	inc	a			; szektorcím növelése
	out	(c),a			; növelt érték visszaírása
	dec	c
	dec	c			; C visszaállítása az alap I/O címre
	ld	(iy-04Eh),040h		; 0D032h 6.bit=1 -> motor bekapcsolva
	ld	d,(iy-04Fh)		; lementett parancskód vissza D-be (0D031h)
	jp	LCC94			; parancs végrehajtása a következõ szektoron

;
;
;	Parancs befejezése
;
LCD7F:	ld	d,a			; hibakód vagy státuszbitek D-be
LCD80:	ld	a,(iy-04Fh)		; lementett parancskód A reg.-be (0D031h)
	sub	002h
	jr	z,LCD8D			; ugrás ha a 2. parancs volt (szektorok írása)
	sub	002h
	jr	nz,LCD90		; ugrás ha nem a 4. parancs volt (sáv formázása)
	ld	a,0BFh			; A reg.= várakozási érték
LCD8D:	dec	a			; A reg. csökkentése, amíg nem lesz nulla
	jr	nz,LCD8D
LCD90:	ld	(iy-04Ah),06Eh		; SEL_TIME (0D036h) beállítása 110-re
	pop	af			; megszakítások letiltásánál kapott CY érték visszaállítása
	jr	c,LCD98			; ugrás, ha CY=1 volt (nem volt korábban engedélyezve a megszakítás (?))
	ei				; megszakítások engedélyezése
LCD98:	pop	hl			; szektorszám vissza L-be
	ld	a,l			; tervezett szektorszám A reg.-be
	sub	b			; ténylegesen átvitt szektorok számának kivonása
	ld	l,a			; át nem vitt szektorszám L-be
	ld	a,(iy-049h)		; véletlenszám címszámlálója A reg.-be (0D037h)
	inc	(iy-049h)		; számláló növelése
	and	003h			; az alsó két bit megtartása (4 bájtos a véletlenszám)
	ld	c,a			; aktuális cím BC-be
	ld	b,000h
	push	iy
	pop	ix			; adatterület báziscímének betöltése IX-be
	add	ix,bc			; véletlenszám aktuális címének hozzáadása
	ld	a,r			; R regiszter A reg.-be (7 bites véletlenszám)
	ld	(ix-059h),a		; szám tárolása a 0D027h..0D02Ah címen
	ld	a,d			; hibakód A reg.-be
	jp	LCB79			; ugrás a hívóhoz való visszatérésre


;
;
;	TYPE II v. III Parancs kiadása az FDC-nek
;	in:   A - FDC parancskód
;	      C - I/O báziscím
;	out:  A - hibakód: 0FFh - hiba történt
;	     BC - megõrzõdik
;	     HL - megõrzõdik
;
LCDB6:	ld	de,02925h		; DE= várakozási idõ (kb. 275ms)
	bit	6,(iy-04Eh)		; 0D032h flagbájt 6.bit: motor
	jr	nz,LCDC2		; ugrás, ha a motor be van kapcsolva
	ld	de,0B24Eh		; várakozási idõ megnövelése (kb. 1180ms)
LCDC2:	push	af			; FDC parancskód mentése
LCDC3:	ex	(sp),hl			; várakozás (+19 órajel)
	ex	(sp),hl			; várakozás (+19 órajel)
	dec	de			; idõzítõ csökkentése
	ld	a,d
	or	e
	jr	z,LCDDC			; ugrás, ha letelt a várakozási idõ
	in	a,(c)			; FDC állapotregiszter olvasása
	jp	m,LCDC3			; ugrás, ha a 7.bit=1 (not ready)
	pop	af			; parancskód vissza A reg.-be
	bit	2,(iy-04Eh)		; flag bájt (0D032h) 2.bit viszgálata: sávszámok eltérnek
	jr	z,LCDD8			; ugrás, ha nem
	set	2,a			; 15ms-os késleltetés beállítása a parancskódban
LCDD8:	out	(c),a			; parancs regiszter írása
	xor	a			; hibakód törlése
	ret
;
LCDDC:	pop	af			; verem kitakarítása
	xor	a
	dec	a			; A reg.= 0FFh  ZF=0
	ret


;
;
;	Adott meghajtó alaphelyzetbe állítása
;	in:   A - meghajtót kiválasztó érték
;	out:  -
;
LCDE0:	ld	b,a			; meghajtókód B-be
	xor	a			; A reg.= 0. parancs -> diszk-rendszer reset
	call	LCB49			; reset végrehajtása a DISKIO fõrutin meghívásával
	ld	a,(0DFFBh)		; A reg.= paraméter regiszter korábbi értéke
	xor	b			; felsõ 4 bit elõ-invertálása a paraméterként adott értékkel
	and	0F0h			; alsó bitek törlése
	xor	b			; ismételt invertálás, így végül csak az alsó 4 bit változik meg
	ld	(0DFFBh),a		; paraméter regiszter új értékének mentése a RAM-ba is
	set	2,c
	out	(c),a			; paraméter regiszter írása
	res	2,c
;
LCDF5:	ld	b,008h			; B= FDC parancs: restore (fej mozgatása a 0. sávra)


;
;
;	TYPE I Parancs végrehajtása, fejleengedéssel a parancs kezdetekor (h= 1)
;	in:   B - TYPE I FDC parancs:
;	           008h - Restore  (fej mozgatása a 0. sávra)
;	           018h - Seek     (fej mozgatása az adat regiszterben lévõ sávra)
;	           058h - Step In  (fej mozgatása a következõ nagyobb sorszámú sávra)
;	           078h - Step Out (fej mozgatása a következõ kisebb  sorszámú sávra)
;	      C - I/O báziscím
;	      H - bit1..0 - fejléptetési sebesség
;	out:  A - TRACK00 bit a státusz regiszterbõl (az 1.biten)
;	      C - megõrzõdik
;	      D - megõrzõdik
;	     HL - megõrzõdik
;
LCDF7:	push	hl			; HL mentése
	ld	a,h
	and	003h			; A reg.= fejléptetési sebesség
	or	b			; parancskód összeállítása
	out	(c),a			; parancs regiszter írása
	ld	e,(iy-04Eh)		; flag bájt (0D032h) E-be
	ld	a,(iy-04Fh)		; A reg.= a DISKIO lementett parancskódja (0D031h)
	res	1,a
	dec	a
	jr	z,LCE35			; ugrás, ha 1.(szektorok olvasása) vagy 3.(szektorok ellenõrzése) parancs
	bit	0,e
	jr	z,LCE16			; ugrás, ha a fej már le volt engedve
	res	0,e			; fej leengedés jelzése
	ld	b,022h			; várakozás kb. 34 * 256 * 16 gépi ciklusig (~ 45 ms)
LCE11:	dec	a
	jr	nz,LCE11
	djnz	LCE11
LCE16:	bit	6,e
	jr	nz,LCE34		; ugrás, ha a motor bekapcsolt állapotban van
	set	6,e			; motor bekapcsolás jelzése
	in	b,(c)			; FDC státusz beolvasása B-be
	ld	hl,0B631h		; HL= várakozási idõ kezdõértéke
LCE21:	in	a,(c)			; FDC státusz beolvasása A reg.-be
	xor	b
	rlca				; üzemkész bit kiléptetése CY-e
	jr	nc,LCE2F		; ugrás, ha nem változott
	in	b,(c)			; új FDC státusz beolvasása B-be
	ld	a,00Ch			; eddig eltelt várakozási idõ vizsgálata
	cp	h
	jr	nc,LCE2F		; ugrás, ha H kisebb 13-nál
	ld	h,a			; hátralévõ várakozási idõ lecsökkentése (H=12)
LCE2F:	dec	hl			; számláló csökkentése
	ld	a,h
	or	l
	jr	nz,LCE21		; ismétlés, amíg a várakozási idõ le nem telt
LCE34:	.db	021h			; a következõ bájtokkal: LD HL,093CBh -> elfedi RES 2,E -t
LCE35:	res	2,e
	ld	(iy-04Eh),e		; állapotjelzõk elmentése (0D032h)
LCE3A:	ld	(iy-04Ah),06Eh		; SEL_TIME = 110 (0D036h)
	in	a,(c)			; FDC státusz beolvasása A reg.-be
	rrca				; legalsó (BUSY) bit beléptetése CY-be
	jr	c,LCE3A			; ismétlés, amíg az FDC foglalt (BUSY=1)
	pop	hl			; HL helyreállítása
	and	002h			; TRACK00 bit megtartása a státuszból A reg.-ben (korábban A reg.-et jobbra léptette)
	ret


;
;
;	Várakozó rutin (kb. 30 ms)
;	in:   E - elsõ ciklus hossza
;	out:  B - 000h
;	      E - 000h
;
LCE47:	ld	b,018h			; B= külsõ ciklusok számlálója
LCE49:	dec	e
	jr	nz,LCE49		; belsõ ciklus
	djnz	LCE49			; külsõ ciklus
	ret

;
;
;	Megszakítások tiltása
;	in:  -
;	out:  CY - CY=1 -> korábban nem volt engedélyezve a megszakítás
;
LCE4F:	xor	a			; A reg. nullázása
	push	af			; érték tárolása a veremben
	pop	af			; veremmutató visszaállítása a visszatérési címre
	ld	a,r			; IFF2 bit bemásolása a PF flag-be
	di				; megszakítások tiltása: IFF2 <- 0
	ret	pe			; visszatérés, ha korábban az IFF2 bit 1 volt (engedélyezett volt a megszakítás)
	dec	sp			; veremmutató átállítása a rutin elején letárolt AF értékre
	dec	sp
	pop	af			; korábban letárolt érték visszatöltése
	or	a
	ret	nz			; visszatérés, ha a veremtartalom megváltozott (?)
	scf				; CY beállítása
	ret

;
;
;	-------- Eddig tart a DISKIO --------
;
;




;
;
;	MOPS megszakításkezelõ (0.funkció) ROM-ban futó része
;
;	elsõ híváskor:
;	- EXT2 ellenõrzése, ha még nem használt és megfelelõ a BASIC verzió, EXT2-t beállítja a saját kód címére
;	- EXT2 sikeres beállítása esetén a MOPS megszakításkezelõ rutin CALL utasításának paraméterét átírja,
;	  hogy legközelebb csak az idõzítõk frissítése legyen meghívva
;	minden megszakításkor:
;	- idõzítõ változók frissítése
;
LCE5D:	ld	hl,(00025h)		; EXT2 címe az USRTAB -ban
	ld	a,h
	or	l
	jr	nz,LCE84		; ugrás, ha már foglalt
	ld	hl,00E98h		; PROGID (programazonosító) címe (csak a BASIC 1.3 verziótól)
	ld	b,011h			; 17 karakter összehasonlítása
	call	LCEA1			; "TV COMPUTER BASIC" szöveg ellenõrzése
	jr	z,LCE78			; ugrás, ha megegyezik
	ld	hl,00100h		; egyébként az ASCII képernyõ memóriaterületén próbálkozik
	ld	b,003h			; de most csak 3 karaktert ellenõriz
	call	LCEA1			; "TV " szöveg ellenõrzése
	jr	nz,LCE84		; ugrás, ha ez sem egyezik
LCE78:	ld	hl,0EE84h
	ld	(0DBCCh),hl		; 0EE84h cím beírása a RAM-ba (legközelebbi megszakításkor már csak ez a programrészlet kerül meghívásra)
	ld	hl,(0DB26h)		; HL= a kártya azonosító neve (VT-DOS) utáni bájt címe (az U0 RAM eljén lévõ "kártyapufferben")
	ld	(00025h),hl		; cím beállítása EXT2-nek

;
;	EXT2 címének beállítása után már csak ez a programrész hívódik meg a megszakításkor
;
LCE84:	ld	hl,0DB1Eh		; belsõ STOP_FLAG
	ld	a,(00B16h)		; A reg.= STOP_FLAG ( 0FFH: CTRL+ESC-et nyomtak)
	cp	(hl)
	jr	z,LCE91			; ugrás, ha megegyezik az op. rendszer stop flag-je a saját belsõ flag-el
	ld	(hl),a			; egyébként átmásolás a belsõ STOP_FLAG-be
	ld	(0DFF4h),a		; és a másik belsõ RAM változóba is
LCE91:	ld	a,(00003h)		; A ref.= P_SAVE (elmentett felhasználói memórialapozás)
	ld	(0DFFFh),a		; P_SAVE mentése a belsõ RAM-ba
	call	LCEC0			; idõzítési változók frissítése
	ld	a,(0DFFFh)		; P_SAVE visszaállítása
	ld	(00003h),a
	ret				; visszatérés a fõ megszakítási rutinba


;
;
;	TVC BASIC verzió ellenõrzése
;	in:   B - összehasonlítás hossza
;	     HL - ellenõrzendõ szöveg kezdõcíme
;	out: DE - aktuális pozíció a saját szövegben
;	     HL - aktuális pozíció az ellenõrzendõ szövegben
;	     ZF - ZF=1 ha megegyezik a saját szöveggel
;
LCEA1:	ld	de,LCEAC		; DE= saját letárolt szöveg kezdete
LCEA4:	ld	a,(de)
	cp	(hl)			; aktuális karakterek összehasonlítása
	ret	nz			; visszatérés, ha nem egyeznek meg (ZF=0)
	inc	de			; karakterpozíciók növelése
	inc	hl
	djnz	LCEA4			; ismétlés a kívánt hossz eléréséig
	ret


LCEAC:	.db	"TV COMPUTER BASIC 1."


;
;
;	Idõzítési változók frissítése
;	  - rendszer idõ és dátum léptetése
;	  - meghajtók táblázatbeli számlálójának csökkentése
;	  - DISKIO belsõ számlálójának csökkentése, összes meghajtó "deszelektálása" ha nulla
;	in:  -
;	out: -
;
LCEC0:	ld	hl,0DB24h		; HL= rendszeridõ századmásodperc memóriacíme
	inc	(hl)
	ld	b,064h			; határérték: 100
	call	LCF2F			; századmásodperc növelése eggyel, vagy nullázása, ha elérte B értékét
	inc	hl			; HL= rendszeridõ másodperc memóriacíme
	ld	b,03Ch			; határérték: 60
	call	nc,LCF2F		; ha a századmásodperc "átfordult", a másodperc számláló növelése
	ld	hl,0DB22h		; HL= rendszeridõ perc memóriacíme
	call	nc,LCF2F		; ha a másodperc "átfordult", a perc számláló növelése
	inc	hl			; HL= rendszeridõ óra memóriacíme
	ld	b,018h			; határérték: 24
	call	nc,LCF2F		; ha a perc "átfordult", az óra számláló növelése
	jr	c,LCEFE			; ugrás, ha nem telt el 24 óra
	ld	a,(0DB1Fh)		; év (1980-hoz képest relatív) (0..99)
	ld	l,a
	ld	a,(0DB21h)		; hónap (1..12)
	ld	d,a
	call	LCFD7			; adott hónapon belüli napok számának meghatározása (B-ben az érték)
	ld	hl,0DB20h		; HL= nap (1..31) memóriacíme
	call	LCF2F			; napok számának növelése
	jr	c,LCEFE			; ugrás, ha nem érte el a hónap végét
LCEF0:	inc	(hl)			; ha elérte, növelni kell a nap számát (0-val nem kezdõdik hónap)
	inc	hl			; HL= hónap (1..12) memóriacíme
	ld	b,00Ch			; határérték: 12 (???)
	call	LCF2F			; hónapok számának növelése
	jr	c,LCEFE			; ugrás, ha nem érte el az év végét
	inc	(hl)			; egyébként az 1. hónap következik
	ld	hl,0DB1Fh		; HL= év memóriacíme
	inc	(hl)			; évszám növelése
LCEFE:	ld	hl,0D0BDh		; 1. fizikai meghajtó táblázatcímének címe a belsõ RAM-ban
	ld	b,010h			; 16 db. meghajtó van
LCF03:	ld	e,(hl)
	inc	hl
	ld	d,(hl)			; DE= meghajtó táblázat kezdõcíme
	inc	hl
	ld	a,d			; táblázat cím ellenõrzése
	or	e
	jr	z,LCF18			; ugrás, ha nem használt meghajtó
	ld	a,009h			; meghajtó táblázat 9. bájtjának megcímzése
	add	a,e
	ld	e,a
	jr	nc,LCF12
	inc	d
LCF12:	ld	a,(de)			; A reg.= 9. bájt értéke
	cp	003h			; CY=1 ha a számláló kisebb mint 3 (0,1,2)
	adc	a,0FFh			; számláló csökkentése, ha nagyobb 2-nél
	ld	(de),a			; új érték visszaírása
LCF18:	djnz	LCF03			; ismétlés az összes meghajtóra
	ld	a,(0D036h)		; DISKIO belsõ idõzítõjének csökkentése
	or	a
	ret	z			; visszatérés, ha már korábban lejárt
	dec	a
	ld	(0D036h),a		; egyébként a csökkentett érték beírása
	ret	nz			; visszatérés, ha még most sem lett nulla
	ld	b,a			; A=0 (reset parancskód) és B=0 (összes meghajtó deszelektálása)
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EB49h)
;
	.dw	0EB49h			; DISKIO hívása
;
	xor	a			; A reg.= 00h
	ld	(0D036h),a		; DISKIO belsõ idõzítõ ismételt nullázása (a hívás 110-re állította)
	ret


;
;
;	HL által mutatott memória cím növelése eggyel, vagy nullázása, ha elérte B értékét
;	in:   B - határérték
;	     HL - memóriacím
;	out:  A - aktuális érték
;	     CY - CY=0 a számláló "átfordult"
;
LCF2F:	ld	a,(hl)
	ld	(hl),000h
	inc	a
	cp	b
	ret	nc
	ld	(hl),a
	ret


;
;
;	FISH 1Bh: Aktuális dátum beolvasása
;	in: -
;	out:  A - hibakód (0)
;	      C - a hét napja (0..6, 0-> vasárnap)
;	      D - hónap (1..12)
;	      E - nap (1..31)
;	     HL - évszám (1980..2079)
;
LCF37:	di
	ld	a,(0DB1Fh)		; A= (relatív) év
	ld	de,(0DB20h)		; DE= hónap/nap
	ei
	ld	c,a
	ld	b,000h			; BC= relatív évszám
	ld	hl,007BCh		; HL= eltolási érték (1980)
	add	hl,bc			; HL= évszám (1980..2079)
	ld	a,d
	cp	003h			; CY=1 ha a hónap<3 (az elsõ két hónapban nem számít a szökõnap)
	ld	a,c			; A= (relatív) év
	sbc	a,0FCh			; A= A-(-4)-CY -> A=A+4 ha hónap>=3 vagy A=A+3 ha hónap<3
	and	0FCh			; alsó 2 bit törlése
	rrca				; jobbra léptetés 2-szer (osztás 4-el)
	rrca
	add	a,c			; A= 1.25 * (relatív év) + 1 ha a hónap>=3
	push	hl			; évszám mentése a verembe
	ld	hl,LCF64 - 1		; HL a ROM-beli táblázatra mutat (-1)
	ld	c,d			; BC= hónap (1..12)
	add	hl,bc			; HL a hónapnak megfelelõ elemre mutat
	add	a,(hl)			; A reg. növelése a táblázat értékével
	pop	hl			; évszám vissza HL-be
	add	a,e			; napok hozzáadása A-hoz
LCF5B:	sub	007h			; osztás 7-el, a maradék meghatározásához
	jr	nc,LCF5B		; ismétlés, amíg nincs alulcsordulás
	add	a,007h
	ld	c,a			; C= a hét napja (0..6)
	xor	a
	ret


;
;	Táblázat a hét napjának meghatározásához
;
LCF64:	.db	001h,004h,004h,007h,009h,00Ch,00Eh,011h,014h,016h,019h,01Bh


;
;
;	FISH 1Ch: Aktuális dátum beállítása
;	in:   D - hónap (1..12)
;	      E - nap (1..31)
;	     HL - évszám (1980..2079)
;	out:  A - hibakód
;
LCF70:	ld	bc,007BCh		; BC= eltolási érték (1980)
	xor	a
	sbc	hl,bc			; évszámból 1980 kivonása
	jr	c,LCF9E			; ugrás, ha a megadott év kisebb volt mint 1980
	or	h			; relatív évszám felsõbájt ellenõrzése (az évszám csak egy bájtos lehet)
	ld	a,l			; A reg.= alsó bájt
	ld	b,064h			; a relatív évszám felsõ határa 100
	call	z,LCFD3			; A reg. < B reg. ?
	jr	nz,LCF9E		; ugrás, ha az évszám felsõ bájtja nem nulla vagy A reg. nem kisebb 100-nál
	ld	a,d			; A reg.= hónap
	ld	b,00Dh			; B= 13
	call	z,LCFD0			; 0 < A reg. < B reg. ?
	jr	nz,LCF9E		; ugrás, ha a hónap nem esik a megadott tartományba
	call	LCFD7			; hónapon belüli napok számának meghatározása (eredmény B reg.-ben)
	ld	a,e			; A reg.= nap
	call	LCFD0			; 0 < A reg. < B reg. ?
	jr	nz,LCF9E		; ugrás, ha a nap nem esik a megadott tartományba
	di
	ld	a,l
	ld	(0DB1Fh),a		; relatív évszám beállítása a RAM változóba
	ld	(0DB20h),de		; hónap és nap   beállítása a RAM változóba
	ei
	xor	a			; hibakód törlése
	ret
;
LCF9E:	ld	a,097h			; hibakód: .IDATE - érvénytelen dátum
	ret


;
;
;	FISH 1Dh: Aktuális idõ beolvasása
;	in: -
;	out: A - hibakód (0)
;	     H - óra (0..23)
;	     L - perc (0..59)
;	     D - másodperc (0..59)
;	     E - századmásodperc (0..99)
;
LCFA1:	di
	ld	hl,(0DB22h)		; HL= óra/perc
	ld	de,(0DB24h)		; DE= másodperc/századmásodperc
	ei
	xor	a
	ret


;
;
;	FISH 1Eh: Aktuális idõ beállítása
;	in:  H - óra (0..23)
;	     L - perc (0..59)
;	     D - másodperc (0..59)
;	     E - századmásodperc (0..99)
;	out: A - hibakód
;
LCFAC:	ld	a,e			; A reg.= századmásodperc
	ld	b,064h			; B= limit (100)
	call	LCFD3			; A reg. < B reg. ?
	ld	a,d			; A reg.= másodperc
	ld	b,03Ch			; B= limit (60)
	call	z,LCFD3			; A reg. < B reg. ? (ha korábban még nem volt hiba)
	ld	a,l			; A reg.= perc
	call	z,LCFD3			; A reg. < B reg. ? (ha korábban még nem volt hiba)
	ld	a,h			; A reg.= óra
	ld	b,018h			; B= limit (24)
	call	z,LCFD3			; A reg. < B reg. ? (ha korábban még nem volt hiba)
	ld	a,096h			; hibakód: .ITIME
	ret	nz			; visszatérés, ha valamelyik érték nem volt a határon belül
	di
	ld	(0DB22h),hl		; óra/perc beállítása
	ld	(0DB24h),de		; másodperc/századmásodperc  beállítása
	ei
	xor	a			; hibakód törlése
	ret


;
;
;	A regiszter tartalmának ellenõrzése 0 és B reg.-ben adott határok között
;	in:   A - ellenõrzendõ érték
;	      B - felsõ határérték
;	out:  A - 00h vagy 0FFh
;	     ZF - ZF=1 ha 0 < A reg. < B reg.
;	          LCFD3-nál belépve: ZF=1 ha A reg. < B reg.
;
LCFD0:	or	a			; CY=0
	jr	z,LCFD4			; ugrás, ha A reg.= 00h
LCFD3:	cp	b			; összehasonlítás B-vel
LCFD4:	ccf				; CY komplementálása
	sbc	a,a
	ret


;
;
;	Adott hónapon belüli napok számának meghatározása
;	in:   D - hónap (1..12)
;	     HL - relatív évszám 1980-hoz képest (0..255)
;	out:  B - napok száma az adott hónapban +1
;	     DE,HL - megõrzõdik
;
LCFD7:	push	hl			; regiszterek mentése
	push	de
	ld	a,l			; A= relatív évszám
	ld	hl,LCFF0 - 1		; HL= táblázat kezdete-1
	and	003h			; A= mod (évszám / 4)
	ld	e,d			; DE= hónap (1..12)
	ld	d,000h
	add	hl,de			; HL a hónapnak megfelelõ táblázatelemre mutat
	sub	001h			; CY=1 ha A reg.= 00h (szökõév)
	ld	a,(hl)			; A reg.= hónapnak megfelelõ táblázatelem
	bit	7,a
	jr	z,LCFEC			; ugrás, ha a hónap nem február
	adc	a,09Dh			; A reg. + 128 + 29 + CY
LCFEC:	ld	b,a			; B= a táblázatból kiolvasott érték vagy február esetén a számolt napok
	pop	de			; regiszterek visszaállítása
	pop	hl
	ret


;
;	Hónapokon belüli napok számát tartalmazó táblázat
;
LCFF0: .db	020h,080h,020h,01Fh,020h,01Fh,20h,20h,1Fh,020h,01Fh,020h


	.org	0CFFFh			; kitöltés 0-val a 4kB-os ROM lap végéig
	.db	000h


.end
