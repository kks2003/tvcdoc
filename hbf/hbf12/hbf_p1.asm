;
;
;	VT-DOS kompatibilis floppy diszk illesztõ ver.1.2
;
;	1. ROM lap: FISH segédfunkciók, hibakezelõ rutinok, szövegkonstansok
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
;	Lemezmûvelet végrehajtása lemezcsere ellenõrzéssel
;	in:   A - funkciószám az egységkezelõnek (0..8)
;	      B - szektorok száma
;	     BC - 001FFh
;	     DE - számított érték (szektorcím)
;	     HL - meghajtó (vagy lemez) adattáblázatára mutat
;	     IX - szektor adatterület kezdete
;	out:  A - hibakód
;
LC010:	call	LC024			; lemezcsere ellenõrzése
	call	LDB2E			; 0. lapon lévõ rutin hívása (cím: 0C0FAh) 
;
	.dw	0C0FAh			; egységkezelõ funkciójának meghívása 
;
LC018:	push	hl
	ex	(sp),ix
	ld	(ix+009h),064h		; meghajtó idõzítõjének beállítása 100-ra
	ex	(sp),ix
	pop	hl
	or	a
	ret


;
;
;	Lemezcsere ellenõrzése a 4-bájtos kötetazonosító szám segítségével (ha engedélyezett)
;	in:  HL - meghajtó (vagy lemez) adattáblázat címe
;	out: AF,DE,HL - megõrzõdik
;
LC024:	push	af
	push	de
	push	hl
	ld	de,00009h		; DE= eltolási érték
	add	hl,de
	ld	a,002h
	cp	(hl)			; meghajtó idõzítõjének ellenõrzése
	pop	hl			; HL-be a belépéskori érték
	jr	c,LC04B			; ugrás, ha a meghajtó idõzítõje < 2 (még nem volt inicializálva)
	push	bc
	call	z,LC04E			; DSK_CHK változó ellenõrzése, ha a meghajtó idõzítõje = 2 (az elõzõ mûvelet után lejárt)
	jr	z,LC04A			; ugrás, ha DSK_CHK változó kikapcsolva
	push	ix			; átviteli terület címének mentése
LC039:	call	LC05F			; lemez UPB-jének beolvasása
	call	LC072			; 4-bájtos azonosító és "hordozó" bájt összehasonlítása a memóriában lévõvel
	jr	z,LC048			; ugrás, ha megegyeznek
	ld	a,0B4h			; hibakód: .WDISK - wrong disk
	call	LCAA6			; hibakezelõ rutin hívása (IGNORE nélkül, ABORT-nál nem tér vissza)
	jr	LC039			; ugrás az ismétléshez (RETRY-t választottak)
LC048:	pop	ix
LC04A:	pop	bc
LC04B:	pop	de
	pop	af
	ret


;
;
;	DSK_CHK változó ellenõrzése
;	in:  -
;	out: CY - 0- nincs UPB  1- van UPB, ZF érvényes
;	     ZF - 0- DSK_CHK aktív  1- DSK_CHK kikapcsolva
;
LC04E:	ld	a,002h			; A reg. = 2. parancskód az egységkezelõnek (nem megvalósított DISKIO funkció)
	call	LDB2E			; 0. lapon lévõ rutin hívása (cím: 0C0FAh) 
;
	.dw	0C0FAh			; egységkezelõ funkciójának meghívása 
;
	dec	b			; B mindig 0 vagy 0FFh, CY=0
	ret	z
	inc	b
	ret	nz			; itt visszatér, ha nem volt UPB (B=0FFh)
	ld	a,(0D023h)		; DSK_CHK változó, 00h- bekapcsolva  0FFh- kikapcsolva
	inc	a			; ZF=1 ha kikapcsolva
	scf				; CY=1
	ret


;
;
;	Lemez UPB beolvasása
;	in:  HL - a fizikai meghajtó táblázatára mutat
;	out: BC,DE,HL - megõrzõdik
;	     IX - a belsõ RAM-ban lévõ diszk átviteli terület (512 bájt) elejére mutat
;
LC05F:	push	bc
	push	de
LC061:	ld	a,003h			; A reg. = "UPB adatok beolvasása a lemezrõl" parancskód
	call	LDB2E			; 0. lapon lévõ rutin hívása (cím: 0C0F6h) 
;
	.dw	0C0F6h			; egységkezelõ funkció végrehajtása belsõ RAM-beli területen
;
	jr	z,LC06F			; ugrás, ha nem történt hiba
	call	LCAA6			; hibakezelõ rutin hívása (IGNORE nélkül, ABORT-nál nem tér vissza)
	jr	LC061			; ugrás az ismétléshez (RETRY-t választottak)
LC06F:	pop	de
	pop	bc
	ret


;
;
;	Lemezrõl olvasott BOOT szektor 4-bájtos kötetazonosítójának és "hordozó" bájtjának
;	összehasonlítása a meghajtó táblázatában lévõvel
;	in:  HL - a fizikai meghajtó táblázatára mutat
;	     IX - adatátviteli terület címe (BOOT szektort tartalmazza)
;	out: DE - a 4 bájtos azonosító szám utáni címre mutat a BOOT szektorban
;	     HL - megõrzõdik
;	     ZF - ZF=1 megegyeznek  ZF=0 különbözõek
;
LC072:	push	hl
	call	LC088			; VOL_ID érték és 4-bájtos azonosító szám keresése a boot szektorban
	ex	de,hl			; DE= a 4 bájtos azonosító számra mutat
	pop	hl			; HL= a fizikai meghajtó táblázatára mutat
	push	hl
	ld	bc,00019h
	add	hl,bc			; HL= a meghajtó táblázatban a kötetazonosító bájtok címe
	call	LC0AD			; 4-bájtos azonosító számok összehasonlítása
	jr	nz,LC086		; ugrás, ha nem egyenlõek
	ld	a,(hl)			; A reg.= média azonosító a táblázatból
	cp	(ix+015h)		; média azonosító ("hordozó") bájtok összehasonlítása
LC086:	pop	hl
	ret


;
;
;	VOL_ID érték és 4-bájtos azonosító szám keresése a boot szektorban
;	in:  IX - adatátviteli terület címe
;	out: HL - a 4 bájtos azonosító számra mutat
;
LC088:	push	ix
	pop	hl
	ld	de,00040h		; VT-DOS-os lemez boot szektorában a VOL_ID szöveg kezdete
	add	hl,de
	ld	de,0C0A2h		; "VOL_ID" szöveg címe a ROM-ban
	ld	b,006h			; 6 karakter összehasonlítása
LC094:	ld	a,(de)			; stringek összehasonlítása karakterenként
	cp	(hl)
	jr	nz,LC09E		; ugrás, ha nem egyeznek a karakterek
	inc	hl
	inc	de
	djnz	LC094
	inc	hl			; HL a 4 bájtos azonosító számra mutat
	ret
LC09E:	ld	hl,0C0A9h		; HL a 4 darab 0FFh bájtra mutat
	ret


;
LC0A2:	.db	"VOL_ID",00h
LC0A9:	.db	0FFh,0FFh,0FFh,0FFh


;
;
;	4-bájtos kötetazonosító számok összehasonlítása
;	in:  DE - elsõ azonosító szám címe
;	     HL - második azonosító szám címe
;	out: DE,HL - az azonosítók utáni címekre mutatnak
;	     ZF - ZF=1 megegyeznek  ZF=0 különbözõek
;
LC0AD:	ld	b,004h			; 4 bájt összehasonlítása
LC0AF:	ld	a,(de)			; aktuális bájtok kivonása
	sub	(hl)
	ret	nz			; visszatérés, ha nem egyenlõek
	inc	de			; következõ bájtok címe
	inc	hl
	djnz	LC0AF			; ismétlés
	ret


;
;
;	Lemezcsere ellenõrzés, szektorbufferek felszabadítása, UPB beolvasása (adott meghajtó elõkészítése (?))
;	in:   B - funkcióválasztás (?)
;	           0 - pl. az FCB-ben is frissíti a kötetazonosítót
;	           1 - pl. fájlolvasásnál (ellenõrzi a lemezcserét, és takarítja a buffereket, ha szükséges)
;	           2 - adott logikai meghajtóhoz tartozó fizikai meghajtó szektorbuffereinek "megtisztítása" (?)
;	      C - meghajtó sorszáma
;	     IX - FCB-re mutat
;	out:  A - hibakód
;	     HL - a fizikai meghajtó táblázatára mutat
;	     IX - FCB-re mutat
;
LC0B7:	ld	b,000h			; B= a 0. funkció választása
	ld	ix,0D46Eh		; IX= belsõ FCB puffer
LC0BD:	ld	a,c			; A= meghajtó sorszáma
	call	LDB2E			; 0. lapon lévõ rutin hívása (cím: 0C095h) 
;
	.dw	0C095h			; logikai meghajtó hozzárendelési táblázatelemének kiolvasása
;
	ld	c,a			; C= fizikai meghajtó sorszáma
	ld	(0D06Eh),a		; mentés a RAM-ba is
	ld	e,(hl)			; HL=fizikai meghajtó táblázatelem címe
	inc	hl
	ld	d,(hl)			; DE a meghajtó táblázatára mutat
	ld	a,d
	or	e			; DE=0 ?
	ld	a,0ABh			; hiba: .IDVR - nem létezõ meghajtó
	ret	z			; visszatérés, ha hiba volt
	push	de			; táblázat kezdõcíme a verembe
	ld	hl,00007h
	add	hl,de
	ld	e,(hl)			; táblázatból a 7. paraméter
	ld	d,000h
	ld	hl,0D0AAh
	add	hl,de
	ld	a,(hl)			; A=RAM(D0AAh + táblázat 7.paramétere) - adott meghajtóban lévõ logikai lemez azonosítója
	cp	c
	jr	z,LC0EC			; ugrás, ha A=C
	or	a
	jr	z,LC0EC			; ugrás, ha A=0
	call	LC45E			; adott meghajtóhoz tartozó szektorbufferek "megtisztítása"
	ld	a,0B2h			; lemez behelyezés kérése kód (Insert disk for drive ...)
	ex	(sp),hl			; HL= meghajtó táblázat címe a verembõl
	call	LCAA6			; hibakazelõ rutin (ez írja ki a szöveget és vár a felhasználóra)
	ex	(sp),hl
LC0EC:	ld	(hl),c			; RAM(D0AAh + táblázat 7.paramétere) = C
	dec	b
	jr	nz,LC154		; ugrás, ha B reg. belépéskori értéke <>1 volt
LC0F0:	push	ix
	pop	hl			; HL= FCB címe
	ld	bc,0002Ch
	add	hl,bc
	ex	de,hl			; DE= 4 bájtos kötetazonosító címe az FCB-ben
	pop	hl			; HL= meghajtó táblázat címe a verembõl
	push	ix
	push	hl
	ld	c,009h			; BC= eltolás a meghajtó táblázaton belül (+9)
	add	hl,bc
	ld	a,(hl)			; meghajtó idõzítõjének ellenõrzése
	or	a
	jr	z,LC114			; ugrás, ha még nem volt hozzáférés a lemezhez
	ld	c,010h
	add	hl,bc			; HL = 25. bájt címe (kötetazonosító)
	ld	c,a			; C= idõzítõ értéke
	push	de
	call	LC0AD			; 4-bájtos kötetazonosító számok összehasonlítása
	pop	de
	jr	z,LC11D			; ugrás, ha megegyezik az FCB-ben lévõ a fizikai meghajtóéval
	ld	a,(0D06Eh)		; A reg.= fizikai meghajtó sorszáma
	call	LC45E			; adott meghajtóhoz tartozó szektorbufferek "megtisztítása"
LC114:	pop	hl			; HL= meghajtó táblázat címe a verembõl
	call	LC05F			; lemez UPB beolvasása
	push	hl
	ld	c,001h			; C= idõzítõ értéke (01h)-> inicializálni kell a meghajtó táblázatot
	jr	LC130
;
LC11D:	pop	hl			; HL= meghajtó táblázat címe a verembõl
	push	hl
	dec	c			; C= idõzítõ értéke - 1
	jr	z,LC12C			; ugrás, ha C=1 volt
	dec	c
	jr	nz,LC145		; ugrás, ha C>2 volt
	push	de			; DE= 4 bájtos kötetazonosító címe az FCB-ben
	call	LC04E			; DSK_CHK változó ellenõrzése
	pop	de
	jr	z,LC145			; ugrás, ha DSK_CHK kikapcsolva
LC12C:	call	LC05F			; lemez UPB beolvasása
	ld	c,h
LC130:	push	de
	call	LC088			; VOL_ID érték és 4-bájtos kötetazonosító szám keresése a boot szektorban
	pop	de
	call	LC0AD			; 4-bájtos kötetazonosító számok összehasonlítása
	pop	hl			; HL= meghajtó táblázat címe a verembõl
	push	hl
	jr	nz,LC147		; ugrás, ha a kötetazonosító számok nem egyeznek meg
	dec	c
	jr	nz,LC145		; ugrás, ha nem a LC114 címet érintve jutott ide a programvégrehajtás
	call	LC225			; egységleíró terület kitöltése az UPB alapján
	call	LC46D			; adott meghajtóhoz tartozó szektorbufferek felszabadítása (HL a meghajtó adattáblázatára mutat)
LC145:	jr	LC19C
;
LC147:	ld	a,0B3h			; A = hibakód: .WFILE - kicserélték a lemezt miközben a fájl nyitva volt
	call	LCAA8			; hibakezelõ rutin hívása (IGNORE-al)
	pop	hl
	jr	nz,LC186		; ugrás, ha nem RETRY
	pop	ix
	push	hl
	jr	LC0F0			; ugrás az ismétléshez
;
;
LC154:	pop	hl			; HL = meghajtó táblázat kezdõcíme a verembõl
	call	LC45D			; HL táblázatban lévõ meghajtóhoz tartozó szektorbufferek "megtisztítása"
	xor	a			; hibakód törlése
	dec	b
	ret	z			; visszatérés, ha B=2 volt
	push	ix			; IX= az FCB-re mutat
	push	hl
	ld	bc,00009h
	add	hl,bc			; HL a meghajtó táblázatában a +09h címre mutat
	ld	a,(hl)
	sub	002h
	ld	d,a			; D= meghajtó idõzítõérték -2
	pop	hl			; HL= meghajtó táblázat kezdõcíme
	jr	c,LC174			; ugrás, ha 2-nél kisebb volt a meghajtó idõzítõértéke
	jr	nz,LC18C		; ugrás, ha nem 2 volt
	push	de			; D= 00h
	call	LC04E			; UPB és DSK_CHK változó ellenõrzése
	pop	de
	jr	c,LC174			; ugrás, ha van UPB beolvasva
	jr	z,LC18C			; ugrás, ha az egységkezelõ 2. funkciója 01h-val tért vissza (?)(DSK_CHK kikapcsolva(?))
LC174:	call	LC05F			; lemez UPB beolvasása
	inc	d
	inc	d
	jr	z,LC186			; ugrás, ha a meghajtó idõzítõérték nulla volt (nem volt még használva)
	call	LC072			; lemez 4-bájtos kötetazonosítójának és "hordozó" bájtjának összehasonlítása a meghajtó táblázatában lévõvel
	jr	nz,LC186		; ugrás, ha nem egyeznek meg
	dec	de			; DE= a 4 bájtos azonosító szám utolsó bájtjára mutat a BOOT szektorban
	ld	a,(de)			; A reg.-be az értéke
	bit	7,a
	jr	z,LC18C			; ugrás, ha érvényes az azonosító
LC186:	call	LC225			; meghajtó táblázat kitöltése az UPB alapján
	call	LC46D			; HL-ben adott meghajtóhoz tartozó szektorbufferekben a meghajtó azonosító törlése
LC18C:	pop	de			; DE= az FCB-re mutat
	push	de
	push	hl			; meghajtó táblázat címének mentése
	ld	bc,00019h
	add	hl,bc
	ex	de,hl			; DE= a meghajtó táblázatban a 4 bájtos kötetazonosítóra mutat
	ld	c,02Ch
	add	hl,bc			; HL= az FCB-ben a kötetazonosító címe
	ex	de,hl			; DE és HL felcserélve
	ld	c,004h
	ldir				; 4 bájtos kötetazonosító másolása a meghajtó táblázatból az FCB-be
LC19C:	pop	hl			; HL= meghajtó táblázat címe
	pop	ix			; IX= az FCB-re mutat
	xor	a			; hibakód törlése
	jp	LC018			; ugrás a meghajtó idõzítõjének beállítására, majd visszatérés a hívóhoz
;
;
	pop	hl
	ld	a,098h
	ret


;
;
;	FISH 18h: MAPDISK (fizikai meghajtók egymáshoz rendelése)
;
;	in:  B  - elsõ fizikai egységszám
;	     C  - második fizikai egységszám
;	out: A  - állapotkód
;
LC1A7:	ld	hl,0D46Eh		; HL= belsõ puffer
	push	hl
	ld	a,c			; A reg. = második fizikai meghajtó
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C0AAh)
;
	.dw	0C0AAh			; fizikai meghajtó táblázatcímének meghatározása
;
	ex	de,hl			; HL= második fizikai meghajtó táblázatára mutat
	pop	de			; DE= belsõ puffer
	ld	a,098h			; hibakód: .IMAP - "Invalid mapdisk" (nemlétezõ fizikai egységszám)
	ret	z			; visszatérés, ha hiba történt
	push	de			; puffer címe a verembe is
	ld	a,b			; A reg. = elsõ fizikai meghajtó
	ld	bc,00008h		; 8 bájt lesz
	ldir				; második meghajtó adatainak másolása az átmeneti területre
	push	af			; A reg. mentése (A reg. = elsõ fizikai meghajtó)
	call	LC45E			; A reg.-ben adott meghajtóhoz tartozó szektorbufferek "megtisztítása"
	call	LC46E			; A reg.-ben adott meghajtóhoz tartozó szektorbufferek felszabadítása
	pop	af			; A reg. visszaállítása
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0C0AAh)
;
	.dw	0C0AAh			; fizikai meghajtó táblázatcímének meghatározása
;
	pop	hl			; HL= belsõ puffer
	ld	a,098h			; hibakód: .IMAP - "Invalid mapdisk" (nemlétezõ fizikai egységszám)
	ret	z			; visszatérés, ha hiba történt
	push	de			; DE= elsõ fizikai meghajtó táblázatára mutat
	ld	c,008h			; 8 bájtot másol
	ldir				; átmeneti területrõl az elsõ meghajtó adatterületére másolás
	pop	hl			; HL= elsõ fizikai meghajtó táblázatára mutat
LC1D4:	push	hl
	ld	de,00009h		; DE= eltolási érték a meghajtó táblázatban
	add	hl,de
	ld	(hl),d			; elsõ meghajtó idõzítõje = 00h
	ld	e,015h
	add	hl,de
	ld	(hl),0FFh		; elsõ meghajtó aktuális könyvtár klasztere = 0FFh -> fõkönyvtár
	pop	hl			; HL = elsõ meghajtó adatterülete
	xor	a			; A=0 -> nem volt hiba
	ret


;
;
;	FISH 19h: ASSING (logikai és fizikai meghajtók összerendelése)
;
;	in:  B  - elsõ (logikai) egységszám
;	     C  - második (fizikai) egységszám
;	out: A  - állapotkód
;
LC1E2:	ld	hl,0D0DDh		; HL=logikai meghajtók hozzárendelési táblázata
	ld	a,b
	or	a			; ha a logikai meghajtó száma 0, akkor
	jr	z,LC1FF			; minden elõzõ ASSIGN mûvelet törlõdik
	cp	011h			; logikai meghajtó sorszáma > 16 ?
	ld	a,0ABh			; hibakód: .IDVR - "Invalid drive"
	ret	nc			; visszatérés, ha érvénytelen meghajtó
	ld	e,b
	ld	d,000h
	add	hl,de			; HL=logikai meghajtó hozzárendelési táblázat beli címe
	ld	a,c			; fizikai meghajtó sorszámának ellenõrzése
	or	a
	jr	z,LC1FC			; ha nulla, akkor a megadott logikai meghajtót önmagához rendeli
	cp	011h			; fizikai meghajtó sorszáma > 16 ?
	ld	a,0ABh			; hibakód: .IDVR - "Invalid drive"
	ret	nc			; visszatérés, ha érvénytelen meghajtó
	ld	b,c			; fizikai meghajtó B-be
LC1FC:	ld	(hl),b			; logikai meghajtó hozzárendelése a B-ben adott fizikai meghajtóhoz
	xor	a			; hibajelzõk törlése
	ret
;
LC1FF:	ld	(hl),a			; hozzárendelések törlése: minden logikai meghajtót
	inc	hl			; az azonos sorszámú fizikaihoz rendeli
	inc	a
	cp	011h			; 16 db. bejegyzést állít alaphelyzetbe
	jr	nz,LC1FF		; ismétlés, amíg nincs mindegyikkel készen
	xor	a			; hibajelzõk törlése
	ret


;
;
;	FISH 16h: Logikai meghajtó konvertálása fizikai meghajtóvá
;
;	in:  B  - bit7:     0- logikai  1- fizikai egységszám
;	          bit6..0:  egységszám
;	out: A  - állapotkód
;	     B  - fizikai meghajtószám
;	     C  - aktuális meghajtószám (DISKIO-nak)
;	     IX - az egységleíró terület címe
;
LC208:	ld	a,b			; egységszám A reg-be
	bit	7,a
	jr	nz,LC212		; ugrás, ha fizikai meghajtószám
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C095h)
;
	.dw	0C095h			; logikai meghajtó hozzárendelési táblázatelemének kiolvasása
;
LC212:	and	07Fh			; A reg.= fizikai meghajtó (1..16)
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C0AAh)
;
	.dw	0C0AAh			; fizikai meghajtó táblázatcímének meghatározása
;
	ld	a,0ABh			; hibakód: .IDVR - "Invalid drive"
	ret	z			; visszatérés, ha a meghajtó táblázatának címe = 0000h
	ld	hl,00007h
	add	hl,de
	ld	c,(hl)			; C= aktuális egységszám (0..16) a meghajtó táblázatából
	inc	hl
	ld	b,(hl)			; B= fizikai egységszám (0..16) a meghajtó táblázatából
	xor	a			; hibakód törlése
	ret


;
;
;	Egységleíró terület (meghajtó táblázat) kitöltése az UPB alapján
;	(ld. pdf 84. oldal, doksihoz képes +8-as címek)
;	in:  HL - meghajtó adattáblázata
;	     IX - adatátviteli terület címe (BOOT szektort tartalmazza)
;	out: HL, IX - változatlan
;
LC225:	push	hl
	ld	bc,0000Ah		; BC= kezdeti eltolás (10)
	add	hl,bc
	ld	a,(ix+00Dh)		; A reg. = klaszterenkénti szektorszám
	dec	a
	ld	(hl),a			; 10. bájt = alapegység maszk (alapegységenkénti szektorszám - 1)
	inc	hl
	ld	c,0FFh
LC232:	inc	c			; A reg.-ben lévõ érték 2-es alapú logaritmusának számítása
	rrca
	jr	c,LC232
	ld	(hl),c			; 11. bájt = alapegység eltolás
	inc	hl
	ld	e,(ix+00Eh)		; E = fenntartott szektorok a kötet elején (alsó bájt)
	ld	(hl),e			; 12. bájt = az elsõ FAT szektor szektorszáma (alsó bájt)
	inc	hl
	ld	d,(ix+00Fh)		; D = fenntartott szektorok a kötet elején (felsõ bájt)
	ld	(hl),d			; 13. bájt = az elsõ FAT szektor szektorszáma (felsõ bájt)
	inc	hl
	push	de
	ld	b,(ix+010h)
	ld	(hl),b			; 14. bájt = FAT példányok száma
	inc	hl
	ld	e,(ix+011h)		; DE = bejegyzések száma a fõkönyvtárban
	ld	d,(ix+012h)
	ld	a,e
	and	00Fh
	ld	(hl),a			; 15. bájt = szabad bejegyzések száma az utolsó (használt fõkönyvtári) szektorban
	ld	a,004h
LC254:	srl	d			; DE = DE/16 -> fõkönyvtár szektorainak száma (16 bejegyzés van egy szektorban)
	rr	e
	dec	a
	jr	nz,LC254
	cp	(hl)			; összehasonlítás, hogy az alsó 4 bit nulla volt-e
	inc	hl
	ld	(hl),e			; 16. bájt = fõkönyvtár szektorainak száma (kivéve, ha az alsó 4 bit nem nulla volt - bug)
	inc	hl
	jr	nc,LC262		; ugrás, ha az alsó 4 bit nulla volt
	inc	de
LC262:	ld	a,(ix+016h)
	ld	(hl),a			; 17. bájt = egy FAT példány szektorainak száma
	inc	hl
	ex	(sp),hl			; 18. bájt címe a verembe, HL= fenntarott szektorok
	push	de			; fõkönyvtár szektorainak száma a verembe
	ld	e,a
	xor	a
	ld	d,a
LC26C:	add	a,e			; DE= egy FAT példány szektorszáma * példányok száma
	jr	nc,LC270
	inc	d
LC270:	djnz	LC26C
	ld	e,a
	add	hl,de
	ex	de,hl			; DE= fenntartott szektorok + FAT példányok által elfoglalt szektorok száma
	pop	hl
	add	hl,de			; HL= DE + fõkönyvtár szektorai => adatterület kezdete
	ex	(sp),hl			; számított érték a verembe, táblázat cím vissza HL-be
	ld	(hl),e			; 18. bájt = fõkönyvtár kezdõ szektora (alsó bájt)
	inc	hl
	ld	(hl),d			; 19. bájt = fõkönyvtár kezdõ szektora (felsõ bájt)
	inc	hl
	pop	de
	ld	(hl),e			; 20. bájt = adatterület kezdete (alsó bájt)
	inc	hl
	ld	(hl),d			; 21. bájt = adatterület kezdete (felsõ bájt)
	inc	hl
	push	hl			; 22. bájt címe a verembe
	ld	l,(ix+013h)		; HL = összes szektor száma a kötetben
	ld	h,(ix+014h)
	or	a
	sbc	hl,de			; HL = adatterület mérete (szektorban)
	inc	c			; C = alapegység eltolás + 1
LC28C:	dec	c			; HL osztása a klaszterenkénti szektorszámmal
	jr	z,LC295
	srl	h
	rr	l
	jr	LC28C
LC295:	inc	hl			; további 2 klaszter hozzáadása HL-hez (az elsõ két klaszter nem használt)
	inc	hl
	ex	de,hl			; DE = legnagyobb klaszterszám
	pop	hl
	ld	(hl),e			; 22. bájt = adatalapegységek száma +2 (alsó bájt)
	inc	hl
	ld	(hl),d			; 23. bájt = adatalapegységek száma +2 (felsõ bájt)
	inc	hl
	push	hl			; 24. bájt címe a verembe
	call	LC088			; 4-bájtos kötetazonosító szám kikeresése a boot szektorban
	pop	de
	dec	hl			; a kötetazonosító elõtti bájttól (piszkos diszk) kezdõdõen átmásolás a táblázatba
	ld	bc,00005h
	ldir
	ex	de,hl			; HL = 29. bájt címe
	ld	a,(ix+015h)
	ld	(hl),a			; 29. bájt = média azonosító (v. "hordozó" bájt)
	pop	hl			; HL = táblázat kezdõcíme


;
;
;	Aktuális alkönyvtár kezdõ klasztercímének törlése az adott meghajtó-táblázatban
;	in:  HL - a fizikai meghajtó táblázatára mutat
;	out:  A - 00h
;	     BC,HL - megõrzõdik
;
LC2AE:	push	hl
	push	bc			; BC = 0000h (?)
	ld	bc,0001Fh
	add	hl,bc			; HL = 31. bájt címe
	pop	bc
	xor	a
	bit	7,(hl)			; 31. bájt 7. bit vizsgálata
	jr	nz,LC2BD		; ugrás, ha fõkönyvtár
	ld	(hl),a			; 31. bájt = 0
	dec	hl
	ld	(hl),a			; 30. bájt = 0
LC2BD:	pop	hl			; HL = táblázat kezdõcíme
	ret


;
;
;	Adott szektorbuffert a láncolat legvégére helyezi
;	in:  HL - szektorbuffer címe
;	out: BC,DE,HL - az eredeti érték
;
LC2BF:	ld	a,(hl)			; következõ buffer címének ellenõrzése
	inc	hl
	or	(hl)
	dec	hl
	ret	z			; visszatérés, ha nincs következõ
	push	de
	push	bc
	push	hl
	ld	e,(hl)			; DE = következõ szektorbuffer címe
	inc	hl
	ld	d,(hl)
	push	de			; eredeti cím a verembe
	xor	a
	ld	(hl),a			; következõ láncolt buffer címének kinullázása (nem lesz utána már másik buffer)
	dec	hl
	ld	(hl),a
	ld	b,h			; BC = aktuális szektorbuffer címe
	ld	c,l
	ld	hl,0D067h		; HL = elsõ szektorbuffer címe
	call	LC30B			; BC által mutatott buffer címének keresése a láncolatban
	ex	de,hl			; HL = az utolsó megvizsgált buffer címe
	pop	de			; DE = eredetileg láncolt buffer címe a verembõl
	ld	(hl),e			; beláncolja a talált címre (az aktuális helyére)
	inc	hl
	ld	(hl),d
	dec	hl			; a talált buffertõl folytatja a keresést (így jut el biztosan az utolsó bufferig)
	call	LC30B			; BC által mutatott buffer címének keresése a láncolatban
LC2E0:	ex	de,hl			; DE-ben adott bufferhez hozzáláncolja
	ld	(hl),c			; BC-ben adott buffert
	inc	hl
	ld	(hl),b
	pop	hl
	pop	bc
LC2E6:	pop	de
	ret


;
;
;	Az adott szektorbuffert beállítja elsõ szektorbuffernek. Elõtte elmenti, ha piszkos.
;
;
LC2E8:	call	LC31A			; Használt (v. "piszkos") szektorbuffer lemezre mentése
;
;
;	Az adott szektorbuffert beállítja elsõ szektorbuffernek.
;	A korábbi elsõ buffert HL-ben adotthoz láncolja, míg a korábban a
;	HL-ben adotthoz láncolt buffert az adott buffer régi helyére láncolja be.
;	in:  HL - szektorbuffer címe
;	out: BC,DE,HL megõrzõdik
;
LC2EB:	push	de
	ld	de,(0D067h)		; DE= elsõ szektorbuffer
	or	a			; CY=0
	sbc	hl,de
	add	hl,de			; ZF-et az összeadás nem állítja
	jr	z,LC2E6			; visszatérés, ha HL=DE (HL az elsõ szektorbufferre mutat)
	push	bc
	push	hl
	ld	(0D067h),hl		; a HL által mutatott buffer beállítása elsõ szektorbuffernek
	ld	c,(hl)
	inc	hl
	ld	b,(hl)
	push	bc			; BC= korábban az aktuális bufferhez láncolt következõ szektorbuffer
	ld	(hl),d			; a korábbi elsõ buffer hozzáláncolása az aktuálishoz
	dec	hl
	ld	(hl),e
	ex	de,hl			; HL = a korábbi elsõ bufferre mutat
	ld	b,d			; BC = az aktuális buffer címe
	ld	c,e
	call	LC30B			; ellenõrzés, hogy BC szerepelt-e már a láncolatban, ZF jelzi, DE=cím
	pop	bc			; BC = az aktuális bufferhez korábban láncolt buffer címe
	jr	LC2E0			; DE = a buffer címe, amihez korábban az aktuális láncolva volt


;
;
;	Buffer címének keresése a láncolatban
;	in:  BC - keresendõ buffercím
;	     HL - kezdõ szektorbuffer címe
;	out: DE - az utolsó megvizsgált buffer címe
;	     ZF - 0: megtalálta  1: nincs találat
;
LC30B:	ld	e,(hl)			; kiolvassa a HL által mutatott szektorbufferbõl
	inc	hl			; a következõ buffer címét
	ld	d,(hl)
	dec	hl
	ex	de,hl			; HL a következõ bufferre mutat
	ld	a,h
	or	l
	ret	z			; visszatér ZF=1 -el, ha a láncolat végére ért
	sbc	hl,bc			; következõ buffer címének összehasonlítása BC-vel
	add	hl,bc			; ZF-et az összeadás nem állítja
	jr	nz,LC30B		; folytatja a láncolat átvizsgálását, ha nem azonos BC-vel
	or	a			; visszatérés ZF=0 -val
	ret


;
;
;	Módosított adatterületû (v. "piszkos") szektorbuffer lemezre mentése
;	(utána "tisztának" jelöli)
;	in:   HL - szektorbuffer kezdõcíme
;	out:  BC,DE,HL,IX értéke megõrzõdik
;
;
LC31A:	set	2,(iy+022h)		; jelzés a könyvtárkezelõ rutinoknak, hogy a szektorbuffer tartalma változhatott
	push	hl			; szektorbuffer kezdõcíme a verembe
	inc	hl
	inc	hl
	ld	a,(hl)			; A= fizikai egységszám, amihez a buffer tartozik
	or	a
	jr	z,LC38B			; ugrás, ha A=0 (szabad buffer)
	inc	hl
	bit	7,(hl)			; flag bájt, 7.bit
	jr	z,LC38B			; ugrás, ha nem módosított ("tiszta")
	res	7,(hl)			; 7.bit nullázása
	push	de			; megõrzendõ regiszterek a verembe
	push	bc
	push	ix
LC330:	push	hl			; flag bájt címe a verembe (hibakezelés esetén az ismétléshez kell majd)
	bit	6,(hl)
	inc	hl
	ld	e,(hl)			; DE= (abszolú) szektorsorszám
	inc	hl
	ld	d,(hl)
	inc	hl
	ld	b,(hl)			; B= +6. bájt ((használható) FAT példányok száma (?))
	inc	hl
	jr	z,LC346			; ugrás ha flag bájt 6.bit nulla
	ld	a,e
LC33D:	add	a,(hl)			; DE-hez 1 FAT példány méretének hozzáadása B-szer
	jr	nc,LC341
	inc	d			; D-t is növeli ha kell
LC341:	djnz	LC33D
	ld	e,a			; DE-ben az eredmény (az utolsó (használható?) FAT példány utáni elsõ szektorra mutat)
	ld	b,001h			; B reg.: 1 db. szektor írás lesz
LC346:	push	de			; eredmény a verembe
	inc	hl
	inc	hl
	ld	e,(hl)			; +9. bájt (meghajtó adattáblázat címe alsó bájt)
	inc	hl
	ld	d,(hl)			; +10. bájt (meghajtó adattáblázat címe felsõ bájt)
	inc	hl
	ex	de,hl			; HL= meghajtó (vagy lemez) adattáblázat címe
	push	de
	pop	ix			; szektorbuffer adatterület-kezdetének címe IX-be
	ld	c,001h
	pop	de			; DE= számított érték
LC354:	push	de
	push	bc
	ld	bc,001FFh		; B=1 -> 1 szektort kell átvinni
	call	LC38D			; VERIFY változó ellenõrzése, A=5 ha inaktív, A=6 ha aktív
	call	LC010			; szektor írása ( elõtte lemezcsere ellenõrzéssel)
	pop	bc
	pop	de
	jr	nz,LC364		; ugrás, ha hiba történt
	inc	c
LC364:	cp	0AFh			; .NOUPB hiba ?
	jr	nz,LC36B		; ugrás, ha nem
	ld	bc,00101h		; B=1 -> kilép a ciklusból C=1 -> hibakezelés
LC36B:	push	af			; hibakód mentése
	ld	a,e
	add	a,(ix-004h)		; DE növelése egy FAT példány méretével
	ld	e,a
	jr	nc,LC374		; ugrás, ha nincs átvitel az alsó bájtról
	inc	d
LC374:	pop	af			; A= hibakód, CY=0
	djnz	LC354			; ismétlés, amíg a példányszámláló nem lesz nulla
	dec	c
	jr	nz,LC384		; ugrás, ha nem volt hiba
	bit	1,(ix-008h)		; IX-8: flag bájt, 1.bit
	jr	nz,LC381
	scf				; CY=1 -> hibakezelés IGNORE nélkül
LC381:	call	LCAA9			; Hibakezelõ rutin hívása (CY=0 esetén IGNORE-al)
LC384:	pop	hl
	jr	z,LC330			; ugrás, ha RETRY-t választottak
	pop	ix			; regiszterek helyreállítása
	pop	bc
	pop	de
LC38B:	pop	hl
	ret


;
;
;	VERIFY változónak megfelelõ szektorírási parancskód meghatározása
;	in:  -
;	out: A - parancskód az egységkezelõnek:
;	          A=5 ha az ellenõrzés nincs bekapcsolva (VERIFY = 255)
;	          A=6 ha az ellenõrzés be van kapcsolva (VERIFY = 0)
;
LC38D:	ld	a,(0D025h)		; VERIFY változó
	or	a
	ld	a,005h			; A=5 (szektorok írása)
	ret	nz			; visszatér, ha nem nulla
	inc	a			; A=6 (szektorok írása ellenõrzéssel)
	ret


;
;
;	Adott szektor beolvasása szektorbufferbe
;	  - ellenõrzi az aktuális szektorbufferben
;	  - ha ott nincs, akkor keresi a többi szektorbufferben
;	  - ha ott sincs, akkor betölti az elsõ vagy a második (?) bufferbe (ha B reg. 0. bit=1)
;	in:   B - 0.bit: 1 - ha nem találja a bufferekben töltse be a lemezrõl  0 - ha nincs meg, csak egy "üres" buffert ad vissza
;	          1.bit: 1 - hibakezelés esetén lehet IGNORE lehetõség
;	     DE - abszolút szektor sorszám
;	     IX - meghajtó vagy lemez adattáblázatára mutat
;	out:  A - hibajelzõ (mindig 0 (?))
;	     HL - a szektorbufferre mutat
;
LC396:	ld	b,001h			; B = IGNORE lehetõség tiltása / szektor olvasása a lemezrõl, ha nincs a bufferekben
	ld	a,(ix+00Eh)		; FAT példányok száma
	bit	0,(ix+018h)		; "piszkos diszk" jelzõ
	jr	z,LC3A6			; ugrás, ha tiszta
	dec	a			; csökkenti a FAT példány azonosítót
	jr	nz,LC3A6		; ugrás, ha nem nulla
LC3A4:	ld	a,001h			; egyébként 1
LC3A6:	ld	(0D0A7h),a		; (használható) FAT példányok száma
	ld	c,(ix+008h)		; C= fizikai egységszám
	ld	hl,(0D069h)		; aktuális szektorbuffer címe
	ld	a,h
	sub	001h			; ha H=0 akkor nem hívja meg a köv.rutint
	call	nc,LC44B		; szektorbuffer ellenõrzése
	ret	z			; visszatér, ha a kívánt szektor van a bufferben
	ld	hl,(0D067h)		; elsõ szektorbuffer címe
	push	hl
LC3BA:	call	LC44B			; szektorbuffer ellenõrzése
	jr	z,LC435			; ugrás, ha a memóriában van a kívánt szektor
	ld	a,(hl)			; egyébként következõ buffer címe HL-be
	inc	hl
	ld	h,(hl)
	ld	l,a
	or	h
	jr	nz,LC3BA		; ugrás, ha nem 0000h a következõ buffer címe
	pop	hl			; HL = elsõ buffer címe
	inc	hl
	inc	hl
	bit	7,(hl)
	dec	hl
	ld	a,(hl)			; A reg.-be következõ buffer felsõ bájtja
	dec	hl			; HL megint a buffer elejére mutat
	jr	z,LC3D2			; ugrás, ha a fizikai egységszám 7. bitje 0
	ld	l,(hl)			; HL-be a következõ szektorbuffer címe
	ld	h,a
LC3D2:	call	LC31A			; használt (v. "piszkos") szektorbuffer lemezre mentése
	push	hl
	inc	hl
	inc	hl
	ld	(hl),c			; az egységleíró táblában adott fizikai meghajtóhoz rendeli a buffert
	inc	hl
	ld	a,b
	and	002h			; az 1. bit másolása B reg.-bõl
	ld	(hl),a			; flag bájt beállítása, az 1. biten kívül minden bit nulla
	inc	hl
	ld	(hl),e			; szektorsorszám beállítása
	inc	hl
	ld	(hl),d
	inc	hl
	ld	a,(iy+027h)		; A = (használható) FAT példányok száma
	ld	(hl),a			; másolás a +6. bájtba
	inc	hl
	ld	c,(ix+011h)		; C = egy FAT példány szektorainak száma
	ld	(hl),c			; másolás a +7. bájtba
	inc	hl
	push	de			; DE mentése (fölöslegesen (??? bug?))
	inc	hl
	inc	hl
	inc	hl			; HL = adatterület kezdete a szektorbufferben
	push	hl
	ex	(sp),ix			; IX = adatterület kezdete, régi érték a verembe
	pop	hl			; HL = IX régi értéke (meghajtó táblázat címe)
	ld	(ix-002h),l		; szektorbuffer +9. és +10. bájtja a meghajtó táblázat címe
	ld	(ix-001h),h
	pop	de			; DE visszaállítása (fölöslegesen volt mentve (??? bug?))
	bit	0,b
	jr	z,LC431			; ugrás, ha B reg. 0. bitje belépéskor 0 volt
LC400:	push	bc
	push	de
	ld	b,(iy+027h)		; B = (használható) FAT példányok száma
	jr	LC40D
;
LC407:	ld	a,e			; A = szektorsorszám alsó bájtja
	add	a,c			; növelés egy FAT példány szektorainak számával
	ld	e,a			; vissza E-be a növelt alsó bájt
	jr	nc,LC40D		; ugrás, ha nem volt átvitel
	inc	d			; D növelése
LC40D:	push	de
	push	bc
	ld	bc,001FFh		; B = 1 szektort kell olvasni  C = közömbös (?)
	ld	a,004h			; A = szektorok olvasása kód
	call	LC010			; lemezmûvelet végrehajtása lemezcsere ellenõrzéssel
	pop	bc
	pop	de
	jr	z,LC42F			; ugrás, ha nem volt hiba
	cp	0AFh
	jr	z,LC421			; ugrás, ha .NOUPB hiba volt
	djnz	LC407			; egyébként ismétlés, amíg vannak további FAT példányok
LC421:	pop	de
	pop	bc
	or	a			; CY=0 -> lehet IGNORE
	bit	1,b
	jr	nz,LC429		; ugrás, ha B reg. 1. bitje belépéskor 1 volt
	scf				; egyébként CY=1 -> nem lehet IGNORE
LC429:	call	LCAA9			; hibakezelõ rutin hívása
	jr	z,LC400			; ugrás az ismétlésre, ha RETRY-t választottak
	.db	0CAh			; a következõ 2 bájttal: "jp z,LC1D1" így elfedi "pop de"-t és "pop bc"-t
LC42F:	pop	de
	pop	bc
LC431:	ex	(sp),hl			; HL megint a szektorbuffer elejére mutat
	pop	ix			; IX eredeti értéke (meghajtó táblázat címe)
	.db	0FEh			; a következõ bájttal "cp 0C1h", így átlépi a "pop bc"-t
LC435:	pop	bc
	set	2,(iy+022h)
	ld	(0D069h),hl		; aktuális szektorbuffer címének mentése
	call	LC2BF			; az aktuális szektorbuffert a láncolat legvégére helyezi
	xor	a			; hibajelzõk törlése
	ret


;
;
;	Aktuális szektorbuffer "piszkos"-nak jelölése
;	in: -
;	out: HL - az aktuális szektorbuffer flag bájtjára mutat (+3. bájt)
;
LC442:	ld	hl,(0D069h)		; HL = aktuális szektorbuffer címe
	inc	hl
	inc	hl
	inc	hl			; +3. bájt
	set	7,(hl)			; 7.bit: 1 ha a buffer használatban (írtak bele(?)) van ("piszkos")
	ret


;
;
;	Szektorbufferben lévõ szektor címének összehasonlítása a megadottal
;	in:   C - fizikai egységszám
;	     DE - szektorsorszám
;	     HL - szektorbuffer kezdõcíme
;	out: ZF=1 ha megegyezik mind a három reg.
;
LC44B:	push	hl
	inc	hl
	inc	hl
	ld	a,(hl)		; táblázat +2. eleme
	sub	c
	jr	nz,LC45B
	inc	hl
	inc	hl
	ld	a,(hl)		; táblázat +4. eleme
	sub	e
	jr	nz,LC45B
	inc	hl
	ld	a,(hl)		; táblázat +5. eleme
	sub	d
LC45B:	pop	hl
	ret


;
;
;	Adott meghajtóhoz tartozó szektorbufferek "megtisztítása"
;	in:   A - fizikai meghajtó sorszáma (LC45E címen belépve)
;	     HL - meghajtó adattáblázatára mutat (LC45D címen belépve)
;
LC45D:	.db	0F6h		; a következõ bájttal az értelme: OR 037h -> CY-t 0-ra állítja, A reg. tartalma közömbös
LC45E:	scf			; CY=1 - A reg. tartalmazza a meghajtó sorszámát, HL tartalma közömbös
	call	LC481		; adott sorszámú meghajtóhoz tartozó szektorbufferek megjelölése
	push	hl
LC463:	call	LC4B3		; a következõ megjelölt szektorbuffer címének lekérdezése HL-be
	jr	z,LC4B1		; visszatér, ha végigment a buffer-láncolaton és nem talált jelölt buffert
	call	LC31A		; használt (v. "piszkos") szektorbuffer lemezre mentése
	jr	LC463		; ismétlés a láncolat végéig


;
;
;	Adott meghajtóhoz tartozó szektorbufferekben a meghajtó azonosító törlése
;	Az így felszabadított bufferek a láncolat elejére kerülnek.
;	in:   A - fizikai meghajtó sorszáma (LC46E címen belépve)
;	     HL - meghajtó adattáblázatára mutat (LC46D címen belépve)
;
LC46D:	.db	0F6h		; a következõ bájttal az értelme: OR 037h -> CY-t 0-ra állítja, A reg. tartalma közömbös
LC46E:	scf			; CY=1 - A reg. tartalmazza a meghajtó sorszámát, HL tartalma közömbös
	call	LC481		; adott sorszámú meghajtóhoz tartozó szektorbufferek megjelölése
	push	hl
LC473:	call	LC4B3		; a következõ megjelölt szektorbuffer címének lekérdezése HL-be
	jr	z,LC4B1		; visszatér, ha végigment a buffer-láncolaton és nem talált jelölt buffert
	call	LC2EB		; a HL-ben adott szektorbuffert beállítja elsõ szektorbuffernek
	inc	hl
	inc	hl
	ld	(hl),000h	; meghajtó sorszáma=0
	jr	LC473		; ismétlés a láncolat végéig


;
;
;	Adott sorszámú meghajtóhoz tartozó szektorbufferek megjelölése
;	Ha a keresett meghajtó 0FFh, akkor mindet megjelöli.
;	in:   A - fizikai meghajtó (0FFh -> összes meghajtó) (érvényes ha CY=1)
;	     HL - meghajtó adattáblázatára mutat (érvényes ha CY=0)
;	     CY - mûködési mód: CY=1 - A reg. tartalmazza a meghajtó sorszámát
;	                        CY=0 - HL+8 címrõl olvassa be a sorszámot
;	out:    -
;
LC481:	jr	c,LC48C			; ugrás, ha CY=1
	push	hl
	push	bc
	ld	bc,00008h
	add	hl,bc			; HL= meghajtó adattáblázat 8. eleme
	ld	a,(hl)			; betölti a meghajtó sorszámát HL címrõl
	pop	bc
	pop	hl
LC48C:	push	hl
	push	de
	push	bc
	ld	b,a			; B= fizikai meghajtó sorszáma
	ld	hl,(0D067h)		; elsõ szektorbuffer címe
LC493:	ld	e,(hl)
	inc	hl
	ld	d,(hl)			; DE= mutató a következõ szektorbufferre
	inc	hl
	ld	a,(hl)			; A= meghajtó sorszáma
	inc	hl
	res	0,(hl)			; flag bájt, 0.bit = 0
	or	a
	jr	z,LC4AA			; ugrás, ha meghajtó sorszáma=0 (nem használt (?))
	cp	b
	jr	z,LC4A8			; ugrás, ha a meghajtó sorszáma megegyezik a keresettel
	rlca
	jr	c,LC4AA			; ugrás, ha a meghajtó sorszám 7.bit =1
	ld	a,b			; A= keresett meghajtó
	inc	a			; (0FFh -> összes meghajtó)
	jr	nz,LC4AA		; ugrás, ha nem az összes meghajtóra vonatkozik a végrehajtás
LC4A8:	set	0,(hl)			; flag bájt, 0.bit = 1 (megegyezik a keresett meghajtóval)
LC4AA:	ld	a,d
	or	e
	ex	de,hl
	jr	nz,LC493		; ismétlés az új címen, amíg DE-be olvasott mutató nem 0
	pop	bc
	pop	de
LC4B1:	pop	hl
	ret


;
;
;	A következõ megjelölt szektorbuffer címének lekérdezése
;	out: HL - az elsõ megtalált és megjelölt szektorbuffer kezdõcíme
;	     ZF - 0: talált szektorbuffert  1: a buffer-láncolat végére ért és nincs találat
;
LC4B3:	ld	hl,(0D067h)		; elsõ szektorbuffer címe
LC4B6:	push	hl
	inc	hl
	inc	hl
	inc	hl
	bit	0,(hl)			; flag bájt, teszteli a 0.bitet, amit 0C48Ch rutin beállít
	res	0,(hl)			; 0.bit nullázása -> feldolgozva
	pop	hl			; HL=aktuális szektorbuffer kezdete
	ret	nz			; visszatér, ha meg volt jelölve
	ld	a,(hl)			; következõ szektorbuffer címének betöltése HL-be
	inc	hl
	ld	h,(hl)
	ld	l,a
	or	h			; ellenõrzi, hogy van-e következõ szektorbuffer
	jr	nz,LC4B6		; ismétlés, amig nem ér a buffer-láncolat végére
	ret


;
;
;	Adott klaszterhez tartozó FAT bejegyzés kiolvasása
;	(hiba esetén felhasználói hibaüzenet küldése)
;	in:  DE - klasztersorszám
;	out: DE - kiolvasott FAT elem értéke, fájl vége esetén 0FFFFh
;
;
LC4C8:	call	LC56B			; DE-ben adott klaszterhez tartozó FAT elem kikeresése
	jr	z,LC4D6			; ugrás, ha sikeresen megtalálta
LC4CD:	ld	a,0B0h			; hibakód: .IFAT - klasztercím kívül esik a lemez címtartományán
	call	LCAA8			; felhasználói hibaüzenet kiírása (IGNORE lehetõséggel)
	jr	z,LC4CD			; ismét kiírja a hibaüzenetet, ha RETRY-t választottak
	jr	LC4ED			; IGNORE esetén ugrás
LC4D6:	push	hl
	ld	a,(de)			; FAT elem alsó bájt kiolvasása
	ld	l,a
	inc	de
	ld	a,(de)			; FAT elem felsõ bájt kiolvasása
	jr	nc,LC4E2		; ugrás, ha páros klasztersorszám
	ld	h,a
	call	LC5CD			; HL balraléptetése 4-el, eredmény A:H-ban
	ld	l,h
LC4E2:	and	00Fh			; felsõ 4 bit maszkolása
	ld	h,a
	ex	de,hl			; DE-ben a kiolvasott érték (12-bites)
	ld	hl,00FF7h		; ellenõrzés, hogy nem-e fájl vége jelzést tartalmaz
	sbc	hl,de
	pop	hl
	ret	nc			; visszatérés, ha nem
LC4ED:	ld	de,0FFFFh		; fájl vége jelzése 0FFFFh értékkel
	ret


;
;
;	Abszolút szektorcím kiszámítása a klaszter sorszámából
;	in:   A - klaszteren belüli szektorsorszám
;	     DE - klaszter sorszáma
;	     HL - a fizikai meghajtó táblázatára mutat
;	out: BC - megõrzõdik
;	     DE - abszolút szektorcím
;	     HL - megõrzõdik
;
LC4F1:	push	hl			; meghajtó táblázat kezdõcíme a verembe
	push	bc
	ld	bc,0000Bh		; a 11. elem kiolvasása
	add	hl,bc
	ld	b,(hl)			; B= klaszterenkénti szektorszám 2 alapú logaritmusa
	inc	b
	ex	de,hl			; HL= klasztersorszám
	dec	hl			; klasztersorszám csökkentése 2-vel
	dec	hl
	.db	0Eh			; a következõ bájttal: ld c,029h - elfedi add hl,hl-t
LC4FD:	add	hl,hl			; klasztersorszám szorozva a klaszterenkénti szektorszámmal
	djnz	LC4FD
	add	a,l			; szektorcím eltolása A-val (klaszteren belüli szektor)
	ld	l,a
	ex	de,hl			; DE= számított szektorcím
	ld	c,009h
	add	hl,bc			; HL= meghajtó táblázat 20. eleme
	ld	a,(hl)			; táblázatelem kiolvasása
	inc	hl
	ld	h,(hl)
	ld	l,a			; HL= lemez adatterület kezdete
	add	hl,de			; HL= terület kezdete + számított szektorcím
	ex	de,hl			; DE-be a tényleges szektorcím
	pop	bc			; elmentett értékek vissza
	pop	hl
	ret


;
;
;	FAT elem beállítása
;	in:  BC - beállítandó 12 bites érték
;	     DE - klaszter sorszáma
;	     HL - meghajtó (vagy lemez) adattáblázatára mutat
;	out: DE,HL,IX - megõrzõdik
;
LC50F:	call	LC5D7			; piszkos diszk megtisztítása (módosított FAT szektorok mentése, FAT példányok szinkronizálása)
LC512:	push	de			; klaszter sorszám a verembe
	ld	a,b
	cp	010h
	jr	c,LC51B			; ugrás, ha a beállítandó érték felsõ bájtja nem nagyobb 0Fh-nál
	ld	bc,00FFFh		; BC= FAT lánc vége jelzés
LC51B:	call	LC56B			; adott klasztersorszámhoz tartozó FAT bejegyzés kikeresése
	jr	z,LC529			; ugrás, ha sikerült
LC520:	ld	a,0B0h			; A = hibakód: .IFAT - a hivatkozott klaszter a FAT-on kívül esik
	call	LCAA8			; hibakezelés IGNORE-al
	jr	z,LC520			; ugrás, ha RETRY
	jr	LC569			; ugrás, ha IGNORE
;
LC529:	push	hl			; meghajtó (vagy lemez) adattáblázatának címe a verembe
	jr	c,LC536			; ugrás, ha páratlan a klasztersorszám
	ld	a,c			; alsó bájt beállítása
	ld	(de),a
	inc	de
	ld	a,(de)			; felsõ bájt beállítása
	and	0F0h			; összefésülés a következõ bejegyzés alsó bájtjával
	or	b
	ld	(de),a
	jr	LC543
;
LC536:	ld	h,b			; HL= beállítandó érték
	ld	l,c
	call	LC5CD			; páratlan sorszámú 12 bites FAT elem balraléptetése 4-el
	ld	a,(de)
	and	00Fh			; alsó 4 bit összefésülése a megelõzõ bejegyzés felsõ 4 bitjével
	or	l
	ld	(de),a
	inc	de
	ld	a,h
	ld	(de),a			; felsõ 8 bit közvetlenül beállítható
LC543:	call	LC442			; aktuális szektorbuffer "piszkos"-nak jelölése
	bit	0,(iy+022h)
	jr	z,LC568			; ugrás, ha a FAT elem nem lóg át a szektorhatáron
	ld	bc,00008h
	add	hl,bc			; HL az adatterület kezdetére mutat
	ld	(hl),a			; átlógó elem esetén most valósul meg a tényleges beállítás
	dec	de
	ld	a,(de)			; A = a korábban már összefésült alsó 4 bit
	ld	de,(0D0A3h)		; DE = a másik FAT szektor sorszáma
	ex	(sp),ix			; IX = meghajtó vagy lemez adattáblázatára mutat
	push	af
	call	LC396			; adott FAT szektor beolvasása
	call	LC442			; szektorbuffer "piszkos"-nak jelölése
	ld	bc,00207h
	add	hl,bc			; HL az adatterület utolsó bájtjára mutat
	pop	af			; A = a korábban már összefésült alsó 4 bit
	ld	(hl),a			; most valósul meg a tényleges beállítás
	ex	(sp),ix			; IX-be ismét az eredeti értéke
LC568:	pop	hl			; meghajtó (vagy lemez) adattáblázatának címe
LC569:	pop	de
	ret


;
;
;	Adott klasztersorszámhoz tartozó FAT bejegyzés kikeresése
;	in:  DE - klaszter sorszáma
;	     HL - meghajtó (vagy lemez) adattáblázatára mutat
;	out:  A - páros (00h) v. páratlan (0FFh) a klasztersorszám
;	     DE - a keresett FAT elemre mutat
;	     ZF - ZF=1 - sikeres keresés
;	     CY - páros (0) v. páratlan (1) a klasztersorszám
;
;
LC56B:	push	ix
	push	bc
	push	hl			; HL - meghajtó (vagy lemez) adattáblázatára mutat
	push	hl
	pop	ix
	res	0,(iy+022h)
	ld	l,(ix+016h)		; HL = max. klasztersorszám
	ld	h,(ix+017h)
	dec	hl
	xor	a
	sbc	hl,de			; DE = klaszter sorszáma
	jr	c,LC5C8			; visszatérés, ha DE>HL
	ld	h,d			; cím számítása FAT12 szerint
	ld	l,e
	add	hl,hl
	add	hl,de			; HL = DE*3
	srl	h
	rr	l			; HL = (DE*3)/2
	push	af			; CY mentése
	push	hl
	ld	e,h			; 
	srl	e			; E = a megfelelõ FAT szektor sorszáma (HL osztva 512-vel) 
	ld	d,a			; DE = FAT szektor sorszáma 16 biten ábrázolva (D=0)
	ld	l,(ix+00Ch)
	ld	h,(ix+00Dh)		; HL = az elsõ FAT szektor szektorszáma
	add	hl,de
	ex	de,hl			; DE = FAT szektor sorszáma
	call	LC396			; adott FAT szektor beolvasása
	ld	bc,0000Bh		; 11 bájtos bufferfejléc átlépése
	add	hl,bc			; HL - a szektorbuffer adatterületére mutat
	pop	bc			; korábban kiszámolt FAT elem cím BC-be
	ld	a,b			; alsó 9 bit maszkolása (szektoron belüli cím)
	and	001h
	ld	b,a
	add	hl,bc			; HL = FAT elem címe a bufferben
	add	a,c
	jr	nc,LC5C3		; ugrás, ha BC nem 01FFh (a FAT elem nem lóg át a szektorhatáron)
	ld	a,(hl)			; az átlógó FAT elem alsó bájtja A reg.-be
	set	0,(iy+022h)
	ld	(0D0A3h),de		; DE = FAT szektor sorszáma
	ld	(0D0A5h),a		; FAT elem egyik bájtja
	inc	de			; FAT szektor sorszám növelése
	call	LC396			; adott FAT szektor beolvasása
	ld	bc,0000Bh
	add	hl,bc
	ld	a,(hl)			; az átlógó FAT elem felsõ bájtja A reg.-be
	ld	(0D0A6h),a		; FAT elem másik bájtja
	ld	hl,0D0A5h		; HL a FAT elemre mutat
LC5C3:	ex	de,hl			; visszatérési érték DE-be
	pop	af			; CY visszaállítása: páros v. páratlan a klasztersorszám
	sbc	a,a			; A = 00h (ha CY=0) v. 0FFh (ha CY=1), CY marad az eredeti
	cp	a			; ZF=1 CY=0
	rrca				; CY megint az eredeti értékkel, A reg. változatlan
LC5C8:	pop	hl
	pop	bc
	pop	ix
	ret


;
;
;	Páratlan sorszámú 12 bites FAT elem balraléptetése 4-el
;	in:  HL - FAT elem (klasztersorszám)
;	out:  A - felsõ 4 bit
;	     HL - alsó 12 bit balraléptetve 4-el
;
LC5CD:	xor	a
	add	hl,hl
	rla
	add	hl,hl
	rla
	add	hl,hl
	rla
	add	hl,hl
	rla
	ret


;
;
;	Piszkos diszk megtisztítása
;	  - ha a meghajtó táblázatában tisztának jelölt, akkor nem csinál semmit
;	  - több FAT példány esetén: módosított FAT szektorok lemezre mentése, FAT példányok szinkronizálása
;	  - minden esetben (1 vagy több FAT példány): lemez BOOT szektorának beolvasása, "piszkos diszk" jelzõ tisztára állítása
;	in:  HL - meghajtó (vagy lemez) adattáblázatára mutat
;	out: BC,DE,HL,IX - megõrzõdik
;
LC5D7:	push	hl
	ex	(sp),ix			; IX mentése, majd a fizikai meghajtó táblázatára mutat
	bit	0,(ix+018h)		; "piszkos diszk" jelzõ
	jr	z,LC64B			; ugrás, ha tiszta
	xor	a			; A= 0 vezérlõkód beállítása
	jr	LC5F4			; ugrás a "tisztító" rutinra


;
;
;	Az elsõ FAT tábla szektorait tartalmazó összes szektorbuffer felszabadítása (elmenti ha piszkos a buffer),
;	ha az adott meghajtó tiszta, van érvényes kötetazonosítója és 1-nél több FAT táblája van
;	in:  HL - meghajtó (vagy lemez) adattáblázatára mutat
;	out: BC,DE,HL,IX - megõrzõdik
;
LC5E3:	push	hl
	ex	(sp),ix			; IX mentése, majd a fizikai meghajtó táblázatára mutat
	bit	7,(ix+019h)		; 4-bájtos kötetazonosító legalsó bájtjának 7.bitje
	jr	nz,LC64B		; ugrás, ha nincs érvényes kötetazonosítója a lemeznek
	bit	0,(ix+018h)		; "piszkos diszk" jelzõ
	jr	nz,LC64B		; ugrás, ha "piszkos"
	ld	a,001h			; A= 1 vezérlõkód beállítása
;
LC5F4:	push	bc
	push	de
	ld	b,(ix+00Eh)		; B = FAT példányok száma
	dec	b
	jr	z,LC62B			; ugrás, ha csak 1 FAT példány van
	ld	e,(ix+00Ch)		; DE = az elsõ FAT szektor szektorszáma
	ld	d,(ix+00Dh)
	ld	b,(ix+011h)		; B = egy FAT példány szektorainak száma
LC605:	push	bc
	push	af
	dec	a			; A=0 vagy 1 (funkcióválasztás)
	ld	b,000h			; B=0 -> nem kell betölteni a szektort, ha nincs bufferben
	jr	nz,LC611		; ugrás, ha A <> 1
	call	LC3A4			; DE-ben adott szektor beolvasása szektorbufferbe
	jr	LC61E
LC611:	call	LC396			; adott FAT szektor beolvasása
	call	LC31A			; használt (v. "piszkos") szektorbuffer lemezre mentése
	push	hl			; szektorbuffer kezdõcíme a verembe
	call	LC442			; aktuális szektorbuffer "piszkos"-nak jelölése
	set	6,(hl)			; flag bájt 6.bit: az összes FAT példányt állítani kell
	pop	hl			; szektorbuffer kezdõcíme vissza
LC61E:	call	LC2E8			; az adott szektorbuffert beállítja elsõ szektorbuffernek. Elõtte elmenti, ha piszkos.
	inc	hl
	inc	hl
	ld	(hl),000h		; fizikai egységszám = 0 (a buffer szabad)
	pop	af			; A= funkcióválasztás
	pop	bc
	inc	de
	djnz	LC605			; ismétlés az FAT példány összes szektorára
	ld	b,a
LC62B:	ld	a,b			; ha csak 1 FAT példány van A=0, egyébként a funkcióválasztó érték
	cp	(ix+018h)		; "piszkos diszk" jelzõ (0-tiszta / 1-piszkos)
	jr	z,LC649			; ugrás, ha tiszta volt a meghajtó, vagy 1-es funkció volt és piszkos volt
	push	bc
	ld	de,00000h		; 0. (BOOT) szektor
	ld	b,001h			; B = IGNORE lehetõség tiltása / szektor olvasása a lemezrõl, ha nincs a bufferekben
	call	LC3A4			; BOOT szektor beolvasása
	call	LC2EB			; a szektorbuffert beállítja elsõ szektorbuffernek
	call	LC442			; majd "piszkos"-nak jelöli (visszatéréskor HL a +3. bájtra mutat)
	ld	de,0004Eh
	add	hl,de			; HL = 70. bájt (46h) címe az adatterületen
	pop	bc
	ld	(hl),b			; "piszkos diszk" jelzõ állítása a BOOT szektorban a kért érték szerint (0-tiszta / 1-piszkos)
	ld	(ix+018h),b		; jelzõ állítása a meghajtó táblázatban is (0-tiszta / 1-piszkos)
LC649:	pop	de
	pop	bc
LC64B:	ex	(sp),ix			; IX = belépéskori érték
	pop	hl			; HL = meghajtó táblázat címe
	ret


;
;
;	Belépés az útvonalnév string vagy a keresési FCB által mutatott könyvtárba, a könyvtár elsõ bejegyzésének kikeresése
;	 - ha DE használatlan FCB, akkor HL-nek egy útvonalnév stringre kell mutatnia
;	 - ha DE meghatározott FCB, akkor HL-nek egy keresési FCB címére kell mutatnia
;	 - ha HL keresési FCB-re mutat, a hozzátartozó könyvtárbejegyzésnek alkönyvtárnak kell lennie (egyébként hiba)
;	in:  DE - használatlan vagy meghatározott FCB
;	     HL - útvonal-név string vagy keresési FCB (egy alkönyvtárra mutat)
;	out:  A - hibakód (ha ZF=0) vagy a könyvtárbejegyzés elsõ bájtja (ha ZF=1)
;	     BC - megõrzõdik
;	     HL - a fizikai meghajtó táblázatára mutat
;	     DE - az elsõ könyvtárbejegyzés kezdõcíme
;	     IX - meghatározott FCB címe
;
LC64F:	ld	a,(de)			; FCB elsõ bájtja A reg.-be
	inc	a			; 0FFh = használatlan FCB
	jr	z,LC663			; ugrás, ha DE használatlan FCB-re mutat
	call	LC679			; legutóbb használt könyvtárbejegyzés kikeresése (HL által mutatott keresési FCB alapján)
	ret	nz			; visszatérés, ha hiba volt
	and	010h			; bejegyzés attribútumának vizsgálata
	cp	010h			; alkönyvtár ?
	ld	a,0A8h			; hibakód: .IATTR - érvénytelen fájl attribútum
	ret	nz			; visszatérés, ha nem alkönyvtárat talált
	call	LC985			; belépés az aktuális bejegyzés által mutatott könyvtárba
	jr	LC674			; ugrás, a folytatásra
;
LC663:	push	de
	pop	ix			; használatlan FCB címe IX-be
	push	bc
	ex	de,hl			; DE= útvonalnév string
	ld	c,081h			; C= belsõ flag-ek: 7.bit =1 (könyvtárváltások végrehajtása) 0.bit = 1 (fájlnév az útvonalban marad)
	call	LC6DD			; útvonalnév elemzése, feldolgozása
	jr	nz,LC672		; ugrás, ha hiba történt
	or	c			; C reg. (utoljára feldolgozott karakter) ellenõrzése
	ld	a,0AAh			; hibakód: .IPATH - érvénytelen útvonalnév string
LC672:	pop	bc
	ret	nz			; visszatérés, ha hiba történt vagy nem 00h-val végzõdött az útvonalnév string
LC674:	call	LC9DE			; elsõ könyvtárbejegyzés kikeresése
	cp	a			; ZF=1, A reg.= a könyvtárbejegyzés elsõ bájtja
	ret


;
;
;	Keresési FCB-nek megfelelõ meghajtó kiválasztása, legutóbb használt könyvtárbejegyzés kikeresése
;	 + frissíti a meghatározott FCB kötetazonosítóját a keresési FCB meghajtója szerintire
;	 + visszaadja a keresési FCB szerinti bejegyzés attribútum bájtját és a bejegyzés kezdõcímét
;	in:  DE - meghatározott FCB
;	     HL - keresési FCB
;	out:  A - hibakód (ha ZF=0) vagy attribútum bájt (ha ZF=1)
;	     BC - megõrzõdik
;	     DE - keresési FCB szerinti könyvtár-bejegyzés kezdõcíme
;	     HL - a fizikai meghajtó táblázatára mutat
;	     IX - meghatározott FCB címe (DE belépéskori értéke)
;	     ZF - ld. A reg.-nél
;
LC679:	ld	a,(de)			; FCB elsõ bájtja A reg.-be
	cp	0FEh			; meghatározott FCB?
	ld	a,0ACh			; hibakód: .IFCB - érvénytelen FCB
	ret	nz			; visszatérés, ha nem meghatározott FCB
	push	de			; FCB kezdõcím mentése
	ex	de,hl			; DE= keresési FCB
	call	LC6A6			; FCB-nek megfelelõ meghajtó aktiválása, aktuális könyvtárkezelési változók beállítása
	pop	de
	ret	nz			; visszatérés ha hiba történt
	push	bc			; BC= találati FCB puffer
	push	de			; DE= meghatározott FCB
	push	hl			; HL= fizikai meghajtó táblázata
	ld	bc,00019h		; BC eltolással
	add	hl,bc			; adott elem kijelölése a meghajtó táblázatban
	ex	de,hl			; DE a meghajtó 4 bájtos kötetazonosítójára mutat
	ld	c,02Ch
	add	hl,bc			; elem kijelölése a meghatározott FCB-ben
	ex	de,hl			; DE= kötetazonosító az FCB-ben  HL= kötetazonosító a meghajtó táblázatban
	ld	c,004h			; BC= 0004h
	ldir				; meghajtó 4-bájtos kötetazonosítójának átmásolása az FCB-be
	pop	hl			; HL= fizikai meghajtó táblázata
	call	LC9FB			; a keresési FCB-ben adott (legutoljára használt) könyvtárbejegyzés kikeresése
	push	hl			; meghajtó táblázat címének mentése
	ld	hl,0000Bh
	add	hl,de			; HL a talált könyvtárbejegyzés attribútumára mutat
	ld	a,(hl)			; A reg.= attribútum bájt
	pop	hl			; HL= fizikai meghajtó táblázata
	pop	ix			; IX= meghatározott FCB
	pop	bc			; BC= belépéskori érték
	cp	a			; ZF=1
	ret


;
;
;	Keresési FCB-nek megfelelõ meghajtó aktiválása, aktuális könyvtárkezelési változók beállítása
;	in:  DE - keresési FCB
;	out:  A - hibakód
;	     BC - megõrzõdik
;	     HL - a fizikai meghajtó táblázatára mutat
;	     IX - FCB címe (DE belépéskori értéke)
;
LC6A6:	push	bc			; BC mentése
	push	de
	pop	ix			; FCB címe IX-be
	ld	c,(ix+007h)		; FCB-beli meghajtó szám C reg.-be
	ld	b,001h			; B= funkcióválasztás: 1
	call	LC0BD			; lemezcsere ellenõrzés, szektorbufferek felszabadítása, UPB beolvasása
	or	a
	jr	nz,LC6BD		; ugrás, ha hiba történt
	push	hl			; meghajtó táblázat a verembe
	call	LC6C3			; regiszterek beállítása FCB kezeléshez
	ldir				; aktuális könyvtárkezelési változók feltöltése az FCB-bõl
	pop	hl			; meghajtó táblázat cím vissza HL-be
	xor	a			; hibakód törlése
LC6BD:	pop	bc
	set	2,(iy+022h)		; jelzés a könyvtárkezelõnek, szektorbuffereket frissíteni kell
	ret


;
;
;	Keresési FCB könyvtárkezelési változóinak kikeresése
;	in:  IX - FCB címe
;	out: BC - adatterület hossza (12 bájt)
;	     DE - 'aktuális könyvtár klasztersorszáma' RAM változó címe
;	     HL - könyvtárkezelési változók címe az FCB-n belül
;	     IX - megõrzõdik
;
LC6C3:	ld	de,0D06Fh		; DE= 'aktuális könyvtár klasztersorszáma' RAM változó címe
	push	ix
	pop	hl			; HL= FCB címe
	ld	bc,00017h		; BC= eltolás az FCB-n belül
	add	hl,bc			; HL az FCB-n belül a könyvtárkezelési változók kezdetére mutat
LC6CD:	ld	bc,0000Ch		; BC-be az adatterület hossza
	ret


;
;
;	Útvonalnév elemzése, feldolgozása:
;	 - útvonalban vagy FCB-ben megadott, vagy ha nem, akkor default meghajtó beállítása
;	 - meghajtó aktiválása (ha C reg. 7.bit=1)
;	 - meghajtó táblázata szerinti aktuális könyvtár beállítása (ha C reg. 7.bit=1)
;	 - útvonalnév stringben megadott (feldolgozott) utolsó elem átmásolása a belsõ névpufferbe
;	 - útvonalnév stringnek megfelelõ könyvtár-változtatás (az aktuális vagy fõkönyvtártól, ha C reg. 7.bit=1)
;	 - utolsó elem kihagyása a könyvtár-váltásnál (ha C reg. 0.bit=0)
;	 - kötetnév attribútum esetén a meghajtó név utáni 11 karaktert másolja a belsõ névpufferbe (és az aktuális útvonalat állítja be, ha C reg. 7.bit=1)
;	/megj.: normál reg. készlettel lép be, másodlagos reg. készlettel tér vissza (?)/
;	in:   A - keresési attribútum (LC6D1 vagy LC6D3-nál belépve)
;	      B - fizikai meghajtó    (LC6D3-nál belépve)
;	      C - belsõ flag-ek (?)
;	     DE - útvonalnév string kezdõcíme
;	     IX - FCB címe            (LC6DD-nél belépve)
;	out:  A - hibakód
;	      B - visszatérési jelzõbitek
;	      C - zárókarakter (utoljára feldolgozott karakter)
;	     DE - utoljára feldolgozott karakter címe
;	     HL - a fizikai meghajtó táblázatára mutat (ha C reg. 7.bit=1 volt)
;	     IX - FCB címe
;
LC6D1:	ld	b,000h			; B'= default meghajtó
LC6D3:	ld	ix,0D46Eh		; belsõ FCB címe
	ld	(ix+006h),a		; keresési attribútum
	ld	(ix+007h),b		; meghajtó szám
LC6DD:	res	1,c			; C'=belsõ flagek
	exx
	ld	b,004h			; B reg.: visszatérési jelzõbitek (2.bit: van specifikált meghajtónév)
	call	LC882			; DE' által mutatott karakter nagybetûvé vagy '\' jellé  alakítása
	jr	z,LC6FE			; ugrás, ha vége a stringnek, átalakított karakter A-ban
	call	LC84A			; 'A'..'Z' tartomány vizsgálata A regiszteren
	jr	nz,LC6FB		; ugrás, ha nincs 'A'..'Z' tartományban
	sub	040h			; az 'A' betûbõl 1 lesz, 'B'-bõl 2 stb.
	ld	c,a			; érték mentése C-be
	call	LC882			; következõ karakter átalakítása
	jr	z,LC6FB			; ugrás, ha vége a stringnek
	cp	03Ah			; ':' vizsgálata
	jr	z,LC70A			; ugrás, ha kettõspont->meghajtó névvel kezdõdik
	call	LC89C			; DE' csökkentése eggyel, ez nem meghajtó azonosító volt
LC6FB:	call	LC89C			; DE' csökkentése eggyel, visszaáll a legelsõ karakterre
LC6FE:	ld	a,(ix+007h)		; IX az FCB-re mutat, 07h->meghajtó sorszáma
	ld	c,(iy-05Fh)		; default meghajtó (DEF_UNIT) sorszáma C-be
	or	a
	jr	z,LC708			; ugrás, ha default meghajtó
	ld	c,a			; egyébként meghajtó sorszám az FCB-bõl
LC708:	res	2,b			; jelzés, hogy nincs specifikált meghajtónév
LC70A:	ld	(ix+007h),c		; meghajtósorszám FCB-be
	push	bc			; jelzõbitek mentése
	xor	a
	ld	b,a
	exx
	bit	7,c			; 7. bit vizsgálata a vezérlõ flag bájtban
	exx
	jr	z,LC719			; ugrás, ha a 7. bit =0 (pl. FISH 01h funkciónál)
	call	LC0BD			; lemezcsere ellenõrzés, szektorbufferek felszabadítása, UPB beolvasása
LC719:	pop	bc			; jelzõbitek ismét B-ben, meghajtósorszám C-ben
	or	a
	ret	nz			; visszatérés, ha hiba történt
	bit	3,(ix+006h)		; attributum bájt az FCB-ben: 3bit->kötetnév jelzõ bit
	push	af
	jr	nz,LC72E		; ugrás, ha kötetnév
	call	LC882			; következõ karakter átalakítása
	jr	z,LC731			; ugrás, ha vége a stringnek
	cp	05Ch			; '\' jel?
	jr	nz,LC731
	set	0,b			; 0. jelzõbit: a meghajtó néven kívûl más kielemzett karakterek is vannak
LC72E:	set	1,b			; 1. jelzõbit: van specifikált könyvtár útvonal
	xor	a
LC731:	call	nz,LC89C		; DE' csökkentése eggyel (DE'-> az aktuális könyvtártól beállítandó útvonalnév string)
	exx
	bit	7,c			; belsõ flagek
	exx
	call	nz,LC8A0		; ha C' 7.bit=1, az adott meghajtó aktuális útvonalának megfelelõ könyvtár beállítása
	exx
	ld	(0D09Ah),de		; DE' mentése 0D09Ah címre (elemzés aktuális pozíciója)
	exx
	pop	af			; ZF= ismét a kötetnév jelzõ bit
	jr	nz,LC77F		; ugrás, ha kötetnév
LC744:	call	LC7AD			; 8+3 karakter formátumú fájlnév feldolgozása (belsõ névpufferbe)
	cp	05Ch			; utolsó karakter = '\' ?
	jr	nz,LC756		; ugrás, ha nem (ez már az utolsó útvonal elem lesz)
	call	LC911			; belépés a belsõ névpufferben adott alkönyvtárba (ha C' 7.bit=1)
	or	a
	jr	nz,LC763		; ugrás, ha hiba történt
	call	LC882			; következõ karakter átalakítása (DE'=DE'+1)
	jr	LC744
LC756:	xor	a			; A reg.-ben késõbbi hibajelzés törlése
	exx
	bit	0,c			; belsõ flagek  (0. bit=0 fájlnév másolása az FCB-be)
	exx
	jr	z,LC763			; ugrás, ha nulla (->a záró nulla karakter az utolsó útvonal elem elé fog kerülni, így az kiesik az útvonal stringbõl)
	ld	a,b			; visszatérési jelzõbitek vizsgálata
	and	018h			; ha fájlnév vagy fájlnév kiterjesztés az utolsó elem,
	call	nz,LC911		; akkor belépés a belsõ névpufferben adott alkönyvtárba (+ ha C' 7.bit=1)
LC763:	push	af			; A reg. mentése
	call	LC882			; következõ karakter átalakítása (DE'=DE'+1)
	call	nz,LC89C		; DE' csökkentése eggyel, ha még nincs vége a stringnek
	ld	c,a			; utoljára feldolgozott karakter C-be
	pop	af			; A reg. vissza
	exx
	ld	b,000h
	bit	7,c			; belsõ flag-ek ellenõrzése
	jr	z,LC776			; ugrás, ha C' 7.bit=0 (pl. FISH 01h esetén)
	ld	(hl),b			; aktuális útvonalnév string végére 2 db. nulla karakter elhelyezése
	inc	hl
	ld	(hl),b
LC776:	ld	hl,(0D09Ah)		; HL'= utoljára feldolgozott elem utáni karakter címe
	ld	(hl),b			; záró nulla karakter elhelyezése
	push	de			; DE' átmásolása a 'normál' regiszterkészletbe
	exx
	pop	de			; DE= az utoljára feldolgozott karakter címe
	or	a			; A-ban a hibajelzések
	ret
;
LC77F:	exx				; kötetnév feldolgozása
	set	1,c			; flag beállítása C'-ben
	exx
	push	hl
	ld	hl,0D49Eh		; HL= belsõ névpufferbe másol (11 bájt)
	ld	c,00Bh			; C= 11 karakter hosszú lesz a kimeneti string
LC789:	inc	c
LC78A:	call	LC882			; DE' által mutatott karakter nagybetûvé vagy '\' jellé  alakítása
	jr	z,LC7A1			; ugrás, ha vége a stringnek, átalakított karakter A-ban
	cp	02Fh			; '/'
	jr	z,LC79E			; ugrás, ha '/'-t talál
	set	0,b			; visszatérési jelzõbitek beállítása
	set	3,b
	dec	c
	jr	z,LC789			; nincs másolás, ha a megadott karakterszámot (11) már elérte
	ld	(hl),a			; karakter másolása a belsõ névpufferbe
	inc	hl
	jr	LC78A			; ismétlés
;
LC79E:	call	LC89C			; DE' csökkentése eggyel
LC7A1:	dec	c			; hátralévõ helyek feltöltése SPACE-el
	jr	z,LC7A9
	ld	(hl),020h		; SPACE-k beírása a névpufferbe
	inc	hl
	jr	LC7A1			; ismétlés a puffer végéig
LC7A9:	pop	hl
	xor	a			; hibakód törlése
	jr	LC763			; folytatás a fõágban


;
;
;	8+3 karakter formátumú fájlnév feldolgozása
;	A talált fájlnév a belsõ névpufferbe kerül SPACE-ekkel 8 karakterre kiegészítve + 3 karakter fájlnév kiterjesztés
;	in:   B - visszatérési jelzõbitek
;	     DE'- feldolgozandó fájlnév
;	out:  A - utolsó feldolgozott karakter (00h vagy speciális karakter)
;	      B - visszatérési jelzõbitek
;	     DE - megõrzõdik
;	     HL - megõrzõdik
;
LC7AD:	push	de
	push	hl
	ld	hl,0D49Eh		; HL= belsõ név puffer (11 bájt)
	ld	c,008h			; C= 8 karakter hosszú lesz a kimeneti string
	ld	a,b			; felsõ 5 visszatérési jelzõbit nullázása B-ben
	and	007h
	ld	b,a
	call	LC882			; DE' által mutatott karakter nagybetûvé vagy '\' jellé  alakítása
	jr	z,LC7FB			; ugrás, ha vége a stringnek, átalakított karakter A-ban
	cp	02Eh			; '.' vizsgálata #1
	jr	nz,LC7F8		; ugrás, ha nem '.' (DE'= DE'-1)
	ld	d,001h			; D=1 -> jelzi, hány '.' karaktert talált
	call	LC882			; DE' által mutatott karakter nagybetûvé vagy '\' jellé  alakítása
	jr	z,LC7E5			; ugrás, ha vége a stringnek
	call	LC855			; A reg. tartalma speciális karakter? 
	jr	nz,LC7F5		; ugrás, ha nem (DE'= DE'-2)
	cp	02Eh			; '.' vizsgálata #2
	jr	nz,LC7E2		; ugrás, ha nem '.'
	set	7,b			; visszatérési jelzõbit: 7.- az utolsó elem ".."
	inc	d			; D=2
	call	LC882			; DE' által mutatott karakter nagybetûvé vagy '\' jellé  alakítása
	jr	z,LC7E5			; ugrás, ha vége a stringnek (jó)
	call	LC855			; A reg. tartalma speciális karakter? 
	jr	nz,LC7F2		; ugrás, ha nem
	cp	02Eh			; '.' vizsgálata #3
	jr	z,LC7F2			; ugrás, ha '.'
LC7E2:	call	LC89C			; DE' csökkentése eggyel
LC7E5:	ld	(hl),02Eh		; '.' karakterek írása a kimenti pufferbe
	inc	hl
	dec	c
	dec	d			; "." vagy ".." D reg. értékének megfelelõen
	jr	nz,LC7E5
	ld	a,b			; visszatérési jelzõbitek beállítása: 0.=1  3.=1  6.=1
	or	049h
	ld	b,a
	jr	LC7FB
LC7F2:	call	LC89C			; DE' csökkentése eggyel
LC7F5:	call	LC89C			; DE' csökkentése eggyel
LC7F8:	call	LC89C			; DE' csökkentése eggyel
LC7FB:	call	LC814			; karakterlánc feldolgozása
	dec	d			; D=1 ha volt feldolgozás
	jr	nz,LC803
	set	3,b			; visszatérési jelzõbit beállítása: 3.-fájlnév van az utolsó elemben
LC803:	cp	02Eh			; utolsó karakter = '.' ?
	jr	nz,LC80C		; ugrás, ha nem
	set	4,b			; visszatérési jelzõbit beállítása: 4.-fájlnév kiegészítés van az utolsó elemben
	call	LC882			; DE' által mutatott karakter nagybetûvé vagy '\' jellé  alakítása
LC80C:	ld	c,003h			; még 3 karaktert feldolgoz (fájlnév kiterjesztése)
	call	LC814			; karakterlánc feldolgozása
	pop	hl
	pop	de
	ret


;
;
;	Karakterlánc feldolgozása
;	- speciális karakter esetén vagy ha záró 00h bájtot talál (mielõtt eléri a feldolgozandó hosszt)
;	  attól a pozíciótól a kimeneti puffert SPACE-el tölti ki (a megadott hosszban)
;	- akkor tér vissza, ha elérte a karakterláncot záró 00h bájtot vagy speciális karaktert talált
;	in:   B - visszatérési jelzõbitek
;	      C - feldolgozandó hossz
;	     HL - kimeneti puffer kezdete
;	     DE'- feldolgozandó karakterlánc
;	out:  A - utolsó feldolgozott karakter (00h vagy speciális karakter)
;	      B - visszatérési jelzõbitek
;	      C - C=0
;	      D - 0: nem volt feldolgozás   1: volt feldolgozott karakter
;	     HL - a kimenti puffer utolsó karaktere utáni címre mutat
;	     DE'- a bemeneti stringben a záró 00h karakterre vagy speciális karakter esetén a spec. karakterre mutat (pl. '\')
;
LC814:	ld	d,000h			; D=0 - jelzi, hogy még egy karaktert sem dolgozott fel
LC816:	inc	c
LC817:	call	LC882			; DE' által mutatott karakter nagybetûvé vagy '\' jellé  alakítása
	jr	z,LC843			; ugrás, ha vége a stringnek, átalakított karakter A-ban
	call	LC855			; A reg. tartalma speciális karakter? 
	jr	z,LC840			; ugrás, ha igen
	cp	02Ah			; '*' - joker karakterek vizsgálata
	jr	z,LC836
	cp	03Fh			; '?'
	jr	nz,LC82B
LC829:	set	5,b			; visszatérési jelzõbitek állítása
LC82B:	set	0,b
	ld	d,001h			; D=1 - legalább már 1 karaktert feldolgozott
	dec	c
	jr	z,LC816			; nincs másolás, ha a megadott karakterszámot már elérte
	ld	(hl),a			; karakter átmásolása a kimeneti pufferbe
	inc	hl
	jr	LC817			; ismétlés
;
LC836:	ld	a,c			; hátralévõ helyek feltöltése '?'-el
LC837:	ld	c,a
	dec	a
	jr	z,LC829
	ld	(hl),03Fh		; '?' karakter beírása
	inc	hl
	jr	LC837
;
LC840:	call	LC89C			; DE' csökkentése eggyel
LC843:	dec	c			; hátralévõ helyek feltöltése SPACE-el
	ret	z			; visszatérés, ha kész
	ld	(hl),020h
	inc	hl
	jr	LC843


;
;
;	Megvizsgálja, hogy A reg. tartalma 'A'..'Z' tartományban van-e?
;	in:   A - vizsgálandó karakter
;	out: ZF - 0: nincs a tartományban  1: a tartományban van
;
LC84A:	cp	041h			; 'A' betû
	ret	c			; visszatér, ha kisebb, ZF=0
	cp	05Bh
	jr	nc,LC853		; ugrás, ha nagyobb 'Z'-nél
	cp	a			; ZF=1
	ret
LC853:	or	a			; ZF=0
	ret


;
;
;	Megvizsgálja, hogy A reg. tartalma speciális karakter-e?
;	in:   A - vizsgálandó karakter
;	out: ZF - 0: nem speciális  1: speciális karakter
;
LC855:	cp	020h			; SPACE
	jr	nc,LC85B		; ugrás, ha A reg.> 20h
	cp	a			; ZF=0 - nem speciális karakter
	ret
LC85B:	push	hl
	push	bc
	ld	bc,00013h		; 19 speciális karaktert vizsgál át
	jr	LC867
	push	hl			; nem használt belépési pont (?)
	push	bc
	ld	bc,00002h
LC867:	ld	hl,LC86F
	cpir				; összehasonlítás, amíg nem talál A-val megegyezõ karaktert
	pop	bc
	pop	hl
	ret				; ZF=1 ha speciális karakter
;
LC86F:					; speciális karakterek táblázata
	.db	20h,09h,3Ah,3Bh		; SPACE TAB ':' ';'
	.db	2Eh,2Ch,3Dh,2Bh		; '.' ',' '=' '+'
	.db	23h,5Ch,21h,27h		; '#' '\' '!' '''
	.db	3Ch,3Eh,7Ch,2Fh		; '<' '>' '|' '/'
	.db	22h,5Bh,5Dh		; '"' '[' ']'


;
;
;	DE' mutatta karaktert nagybetûvé, vagy a "!" és "'" jeleket "\"-ré alakító rutin
;	in:  DE'- az átalakítandó karakterre mutat
;	out: ZF - 1 ha a mutatott karakter 00h volt	
;
LC882:	exx
	ld	a,(de)
	or	a			; eredmény az A regiszterben
	jr	z,LC89A			; ugrás, ha A=0
	inc	de
	bit	1,c			; C=fájlnév flag, 1.bit->rejtett fájl
	jr	nz,LC89A		; ugrás, ha rejtett
	call	LCFEC			; nagybetûvé alakítás
	cp	021h			; '!' betû
	jr	z,LC897
	cp	027h			; ''' betû
	jr	nz,LC899
LC897:	ld	a,05Ch			; ezeket '\' jellé alakítja
LC899:	or	a			; CY törlése, ZF A reg. értékét tükrözi
LC89A:	exx
	ret


;
; 	DE' csökkentése eggyel
;
LC89C:	exx
	dec	de
	exx
	ret


;
;
;	Meghajtó táblázat aktuális útvonalának megfelelõ könyvtár beállítása
;	in:   B - visszatérési jelzõbitek (az eddigi elemzések eredményei)
;	     HL - a fizikai meghajtó táblázatára mutat
;	      C'- belsõ flag-ek
;	     IX - FCB-re mutat
;	out:  A - hibakód
;	     HL - megõrzõdik
;	     BC',DE',IX - megõrzõdik
;
LC8A0:	push	hl			; HL mentése
	bit	1,b
	jr	nz,LC8E9		; ugrás, ha nem volt könyvtár-útvonal megadva (->fõkönyvtár)
	ld	de,0001Eh		; DE= eltolási érték a meghajtó táblázatban
	add	hl,de			; HL a kívánt elemre mutat
	ld	e,(hl)
	inc	hl
	ld	d,(hl)			; DE= aktuális könyvtár klasztere
	bit	7,d
	jr	nz,LC8E9		; ugrás ha fõkönyvtár
	ld	a,d
	or	e			; DE vizsgálata -> ZF=1 ha DE=0000h
	ex	(sp),hl			; HL ismét a meghajtó táblázat elejére mutat, az elõzõ cím a verembe
	exx
	pop	hl			; meghajtó táblázatbeli cím HL'-be
	push	hl			; majd újra a verembe
	push	bc			; többi regiszter mentése
	push	de
	inc	hl
	ex	de,hl			; DE' a meghajtó táblázatban az aktuális útvonal stringre mutat
	set	7,c			; C' reg. 7. bitje=1
	jr	z,LC8C0			; ugrás, ha az aktuális könyvtár klasztere = 0000h
	res	7,c			; egyébként C' reg. 7. bitje=0
LC8C0:	exx
	push	bc			; BC mentése a verembe
	push	de
	call	LC8E8			; kiindulásként a fõkönyvtár beállítása
	pop	de
LC8C7:	call	LC7AD			; 8+3 karakter formátumú fájlnév feldolgozása (a belsõ névpufferbe kerül)
	call	LC91D			; belépés a belsõ névpufferben adott alkönyvtárba, aktuális útvonalnév string frissítése
	or	a
	jr	nz,LC8D6		; ugrás, ha hiba történt (ekkor a fõkönyvtárra tér vissza)
	call	LC882			; DE' által mutatott karakter nagybetûvé vagy '\' jellé  alakítása
	jr	nz,LC8C7		; ismétlés, ha nem záró karakter volt
	.db	0C2h			; a következõ bájtokkal: jp nz,LFF16 - elfedi ld d,0FFh-t
LC8D6:	ld	d,0FFh			; D reg.  beállítása fõkönyvtár jelzésére
	pop	bc			; BC helyreállítása
	exx
	pop	de			; DE' helyreállítása
	pop	bc			; BC' helyreállítása
	exx
	ex	(sp),hl			; meghajtó táblázatbeli cím vissza HL-be, táblázat kezdõcíme a verembe
	ld	(hl),d			; aktuális könyvtár klaszterének beállítása a meghajtó táblázatban
	dec	hl
	ld	(hl),e
	jr	z,LC8F8			; ugrás, ha nem történt hiba az útvonalnév feldolgozása során
	inc	hl
	inc	hl
	ld	(hl),000h		; egyébként üres stringet állít be a meghajtó aktuális útvonalának (fõkönyvtár)
	pop	hl			; HL a fizikai meghajtó táblázatára mutat
LC8E8:	push	hl
LC8E9:	exx
	push	de			; DE' mentése
	ld	hl,0D4EBh
	ld	(hl),03Ah		; ':' karakter beírása HL' mutatta címre (puffer vége jelzés)
	ld	de,0FFBFh		; DE'= -65
	add	hl,de			; HL'= 0D4AAh
	pop	de			; DE' visszaállítása
	exx
LC8F6:	ld	d,0FFh			; D= 0FFh -> fõkönyvtár jelzése
LC8F8:	ld	(0D06Fh),de		; aktuális könyvtár klasztersorszámának beállítása
	exx
	bit	2,c			; belsõ flag-ek vizsgálata
	exx
	jr	z,LC90E			; ugrás, ha C' 2.bitje nulla
	ld	hl,(0D09Dh)		; HL= áthelyezendõ alkönyvtár elsõ klasztersorszáma
	or	a
	sbc	hl,de
	jr	nz,LC90E		; ugrás, ha nem egyenlõek
	set	6,(iy+01Ch)
LC90E:	xor	a			; hibajelzés törlése
	pop	hl			; HL a fizikai meghajtó táblázatára mutat
	ret


;
;
;	Belépés a belsõ névpufferben adott alkönyvtárba,
;	és az aktuális útvonalnév string frissítése ennek megfelelõen
;	- "."-nél az útvonalstring nem változik, ".."-nél egy könyvtárnévvel visszalépteti
;	  majd az adott speciális alkönyvtár bejegyzést keresi ki és azok kezdõ klaszterét állítja be (mint bármely más alkönyvtár esetén)
;	- LC911-nél belépve ha C' 7.bitje =0, akkor nem csinál semmit (csak DE'-t menti a RAM változóba)
;	in:   B - visszatérési jelzõbitek
;	     HL - a fizikai meghajtó táblázatára mutat
;	      C'- belsõ flag-ek
;	     DE'- útvonalnév pozíció (csak LC911-nél belépve)
;	     HL'- aktuális útvonalnév string jelenlegi vége
;	out:  A - hibakód
;	      B - visszatérési jelzõbitek
;	     DE - megõrzõdik, ha C' 7.bitje nulla (ilyenkor csak az útvonalnév stringet módosítja)
;	     HL - megõrzõdik
;	     BC',DE' - megõrzõdik
;	     HL'- útvonalnév string puffer frissített pozíciója (utolsó utáni karakter címe)
;
LC911:	xor	a			; hibajelzés törlése
	set	1,b			; volt specifikált könyvtár útvonal jelzése
	exx
	bit	7,c			; belsõ flag ellenõrzése
	ld	(0D09Ah),de		; DE' mentése
	exx
	ret	z			; visszatérés, ha C' 7.bitje nulla
LC91D:	push	de			; DE mentése
	ld	de,0D49Eh		; DE= belsõ névpuffer címe (11 bájt)
	ld	a,b			; visszatérési jelzõbitek A reg.-be
	exx
	push	bc
	push	de
	ex	de,hl			; DE'= útvonalnév string puffer aktuális pozíciója (elsõ üres karakter)
	ld	c,a			; visszatérési jelzõbitek C' reg.-be
	bit	6,c
	jr	z,LC940			; ugrás, ha az útvonalnév utolsó eleme nem "." vagy ".."
	bit	7,c
	jr	z,LC959			; ugrás, ha az útvonalnév utolsó eleme "."
LC92F:	dec	de			; útvonalnév string pozíció átállítása az elõzõ könyvtár neve utáni elsõ karakterre
	ld	a,(de)			; elõzõ karakter vizsgálata
	cp	05Ch			; '\' jel?
	jr	z,LC959			; ugrás, ha igen
	or	a
	jr	nz,LC92F		; ismétlés, amíg érvényes karaktert talál
LC938:	ex	de,hl
	pop	de
	pop	bc
LC93B:	ld	a,0AAh			; hibakód: .IPATH - érvénytelen útvonalnév (pl. túl hosszú)
	exx
	pop	de
	ret
;
LC940:	exx
	push	de			; DE a verembe (névpuffer címe)
	exx
	pop	hl			; HL'= belsõ névpuffer címe (11 bájt)
	ld	b,009h			; 8+1 karakter másolása (az elsõ a '\' lesz)
	ld	a,05Ch			; A reg.-be a kezdõ karakter: '\'
	call	LC99B			; fájlnév átmásolása az aktuális útvonalnév stringbe
	jr	z,LC938			; ugrás, ha elérte a puffer végét (hiba: túl hosszú útvonalnév)
	bit	4,c			; visszatérési jelzõbitek vizsgálata
	ld	a,02Eh			; A reg.-be a kezdõ karakter: '.'
	ld	b,004h			; 3 karakteres fájlnévkiterjesztés +1 a kezdõ karakter
	call	nz,LC99B		; fájlnévkiterjesztés átmásolása az aktuális útvonalnév stringbe, ha van
	or	a			; A reg. ellenõrzése
	jr	z,LC938			; ugrás, ha elérte a puffer végét (hiba: túl hosszú útvonalnév)
LC959:	ex	de,hl			; HL'= útvonalnév string puffer aktuális pozíciója
	ld	a,c			; visszatérési jelzõbitek A reg.-be
	pop	de			; DE' a meghajtó táblázat aktuális útvonal stringjében a már feldolgozott rész utánra mutat
	pop	bc			; C'= belsõ flag-ek
	and	028h			; visszatérési jelzõbitek maszkolása
	sub	008h			; fájlnév van az utolsó elemben ?
	jr	nz,LC93B		; ugrás (hiba), ha nem fájlnév van az utolsó elemben vagy szerepelnek joker karakterek (?,*)
	bit	7,c			; belsõ flag-ek vizsgálata
	exx
	pop	de			; DE-be a belépéskori értéke
	ret	z			; visszatérés, ha C' 7.bitje nulla
	call	LC9DE			; elsõ könyvtárbejegyzés kikeresése
LC96B:	jr	z,LC982			; ugrás, ha üres könyvtárbejegyzés
	push	hl			; regiszterek mentése
	push	bc
	ld	hl,0D49Eh		; HL= belsõ név puffer (11 bájt)
	call	LC9A5			; könyvtárbejegyzés fájlnevének összehasonlítása a keresési fájlnévvel
	pop	bc			; elmentett értékek visszaállítása
	pop	hl
	jr	nc,LC97D		; ugrás, ha nem egyezik meg a keresett fájlnévvel
	bit	4,a			; bejegyzés attribútum bájtjának vizsgálata
	jr	nz,LC985		; ugrás, ha alkönyvtárt talált
LC97D:	call	LCA04			; könyvtár következõ bejegyzésének kikeresése
	jr	nc,LC96B		; ugrás, ha még nem érte el a könyvtár végét
LC982:	ld	a,0A0h			; hibakód A reg.-be: .NODIR - a könyvtár nem található
	ret


;
;
;	Belépés az aktuális bejegyzés által mutatott könyvtárba
;	in:  DE - a könyvtárt tartalmazó bejegyzésre mutat
;	      C'- belsõ flag-ek
;	out:  A - hibajelzés (0)
;	     DE - elsõ klaszter sorszáma
;	     BC,HL - megõrzõdik
;
LC985:	push	hl			; HL mentése
	ld	hl,0001Ah
	add	hl,de			; HL az elsõ klaszter címére mutat a könyvtárbejegyzésben
	ld	e,(hl)
	inc	hl
	ld	d,(hl)			; DE= elsõ klaszter sorszáma
	ld	a,d			; DE ellenõrzése
	or	e
	jp	nz,LC8F8		; ugrás az aktuális könyvtár beállítására, ha DE nem nulla
	jp	LC8F6			; egyébként a fõkönyvtárt állítja be aktuálisnak


;
;
;	Fájlnév átmásolása az aktuális útvonalnév stringbe
;	(SPACE karaktereket kihagyja)	
;	in:   A - kezdõ karakter (ha belépés LC99B címen, pl. '\')
;	      B - útvonalnév stringbe másolandó karakterek száma
;	     DE - útvonalnév string puffer aktuális pozíciójára mutat
;	     HL - forrás névpuffer címe
;	out:  A - A=00h ha elérte a puffer végét
;	     HL - forrás névpuffer aktuális pozíciójára mutat
;	     DE - útvonalnév string puffer aktuális pozíciójára mutat
;	     ZF - ZF=1  ha elérte a puffer végét
;
LC995:	ld	a,(hl)			; következõ másolandó karakter A reg.-be
	inc	hl
	cp	020h			; a SPACE karaktereket nem másolja át
	jr	z,LC9A1			; ugrás, ha SPACE
LC99B:	ld	(de),a			; karakter másolása az aktuális útvonal stringbe
	inc	de
	ld	a,(de)			; a következõ karakter vizsgálata a célpufferben
	sub	03Ah			; a puffer végét ':' karakter jelzi
	ret	z			; visszatérés, ha A reg.-ben ':' volt
LC9A1:	djnz	LC995
	or	a
	ret


;
;
;	Könyvtárbejegyzés fájlnevének összehasonlítása a keresési fájlnévvel
;	in:  DE - könyvtár-bejegyzés kezdõcíme
;	     HL - belsõ név puffer (11 bájt)
;	     IX - FCB-re mutat
;	out:  A - bejegyzés attribútum bájtja CY=1 esetén
;	     DE - megõrzõdik
;	     CY - CY=1 ha megfelel a keresési fájlnévnek
;	     ZF - ZF=1 üres vagy törölt bejegyzés, ha CY=0
;
LC9A5:	ld	a,(de)			; A reg. = bejegyzés elsõ bájtja
	or	a
	ret	z			; visszatérés, ha üres bejegyzés
	cp	0E5h			; töröltség jelzés ellenõrzése
	ret	z			; visszatérés, ha törölt bejegyzés
	push	de			; bejegyzés kezdõcíme a verembe
	cp	005h			; 05h az elsõ karakter ?
	jr	nz,LC9B2		; ugrás, ha nem
	ld	a,0E5h			; egyébként átírás a helyes értékre
LC9B2:	ld	c,(ix+006h)		; C= attribútum bájt
	ld	b,00Bh			; 11 karaktert hasonlít össze
LC9B7:	bit	3,c			; kötetnév bit ellenõrzése
	jr	nz,LC9CC		; ugrás, ha kötetnév
	push	de
	call	LCFEC			; kisbetûbõl nagybetûvé alakítás
	ld	e,a			; átalakított karakter E-be
	ld	a,(hl)			; A reg.-be a következõ karakter a név pufferbõl
	call	LCFEC			; kisbetûbõl nagybetûvé alakítás
	cp	e			; karakterek összehasonlítása
	pop	de
	jr	z,LC9CC			; ugrás, ha megegyeznek
	sub	03Fh			; A reg. = '?' (joker karakter)
	jr	nz,LC9DB		; ugrás, ha nem -> nem egyeznek meg
LC9CC:	inc	hl			; mutatók következõ karakterre állítása
	inc	de
	ld	a,(de)			; A reg.= könyvtárbejegyzés következõ karaktere
	djnz	LC9B7			; ismétlés mind a 11 karakterre
	ex	de,hl			; HL= attribútum bájt címe a könyvtárbejegyzésben
	ld	a,c			; C= attribútum bájt az FCB-bõl
	xor	(hl)			; az azonos bitek nullák lesznek
	and	008h
	jr	nz,LC9DB		; ugrás, ha a kötetnév bit nem a várt értékû volt
	ld	a,(hl)			; bejegyzés attribútum bájtja A reg.-be
	scf				; CY=1
	.db	06h			; a következõ bájttal: ld b,0B7h (elfedi or a -t)
LC9DB:	or	a			; CY=0
	pop	de			; DE= bejegyzés kezdõcíme a verembõl
	ret


;
;
;	Elsõ könyvtárbejegyzés kikeresése
;	in:  HL - a fizikai meghajtó táblázatára mutat
;	out:  A - a könyvtárbejegyzés elsõ bájtja
;	     BC - megõrzõdik
;	     DE - a keresett könyvtár-bejegyzés kezdõcíme
;	     HL - megõrzõdik
;	     ZF - ZF=1 ha a könyvtárbejegyzés üres (elsõ bájtja 00h)
;
LC9DE:	ld	de,(0D06Fh)		; DE= aktuális (al)könyvtár klasztersorszáma
	bit	7,d
	jr	z,LCA3E			; ugrás, ha nem fõkönyvtár
	push	bc
	push	hl			; táblázat kezdõcíme a verembe
	ld	bc,0000Fh		; BC= eltolási érték
	add	hl,bc			; HL= meghajtó táblázaton belüli cím
	ld	c,(hl)			; C= szabad bejegyzések száma az utolsó (használt fõkönyvtári) szektorban
	inc	hl
	ld	a,(hl)			; A= fõkönyvtár szektorainak száma
	inc	hl
	inc	hl
	ld	e,(hl)
	inc	hl
	ld	d,(hl)			; DE= fõkönyvtár kezdõ szektora
	pop	hl			; táblázat kezdõcíme vissza
	ld	b,0FFh			; BC az új értékkel többszörösen a verembe
	push	bc
	push	bc
	jr	LCA58			; ugrás a folytatásra


;
;
;	Könyvtár aktuális (legutoljára használt) bejegyzésének kikeresése
;	/megj.: (iy+022h) 2.bit=1 -nek kell lennie, hogy újra beolvassa a könyvtárszektort/
;	in:  DE - aktuális könyvtár-bejegyzés (feltételezett)kezdõcíme
;	     HL - a fizikai meghajtó táblázatára mutat
;	out: BC - megõrzõdik
;	     DE - könyvtár-bejegyzés kezdõcíme
;	     HL - megõrzõdik
;	     CY - CY=1 elérte a könyvtár végét
;	     ZF - ZF=1 ha a könyvtárbejegyzés üres (elsõ bájtja 00h)
;
LC9FB:	inc	(iy-008h)		; 0D078h cím növelése: hátralévõ bejegyzések az aktuális könyvtárszektorban
	push	bc			; BC mentése
	ld	bc,00000h		; BC= eltolási érték (0000h-> a DE-ben kijelölt bejegyzést adja vissza, ha a szektorbufferek rendben vannak)
	jr	LCA08			; ugrás a folytatáshoz


;
;
;	Könyvtár következõ bejegyzésének kikeresése
;	- szükség esetén beolvassa a könyvtár következõ szektorát:
;	    alkönyvtár esetén ez jelentheti az aktuális klaszteren belüli következõ szektort, vagy ha kell veszi a következõ klasztert
;	    fõkönyvtár esetén végigmegy a fõkönyvtár szektorain, az utolsó szektorból csak a megengedett számú bejegyzést használja
;	in:  DE - aktuális könyvtár-bejegyzés kezdõcíme
;	     HL - a fizikai meghajtó táblázatára mutat
;	out: BC - megõrzõdik
;	     DE - a következõ könyvtár-bejegyzés kezdõcíme
;	     HL - megõrzõdik
;	     CY - CY=1 elérte a könyvtár végét
;	     ZF - ZF=1 ha a könyvtárbejegyzés üres (elsõ bájtja 00h)
;
LCA04:	push	bc			; BC mentése
	ld	bc,00020h		; BC= egy bejegyzés hossza (32 bájt)
LCA08:	push	hl
	ex	de,hl
	add	hl,bc			; HL a következõ könyvtárbejegyzésre mutat
	ld	de,(0D075h)		; DE= könyvtár aktuális szektora
	ld	a,(0D078h)		; A= hátralévõ bejegyzések a könyvtárszektorban
	dec	a
	jr	z,LCA1E			; ugrás, ha ez volt az utolsó bejegyzés
	bit	2,(iy+022h)
	jp	z,LCA9D			; ugrás, ha a megfelelõ könyvtárszektor van a szektorbufferben és DE értéke helyes
	jr	LCA7D			; egyébként újra beolvassa az aktuális szektort
;
LCA1E:	ex	(sp),ix			; IX a fizikai meghajtó táblázatára mutat, régi értéke a verembe
	call	LC3A4			; DE-ben adott szektor beolvasása szektorbufferbe (B=0 -> ha nincs beolvasva szektorbufferbe, csak egy "üres" buffert ad vissza)
	call	LC2EB			; HL-ben adott szektorbuffert beállítja elsõ szektorbuffernek
	ex	(sp),ix			; IX helyreállítása
	pop	hl			; meghajtó táblázat címe újra HL-ben
	inc	de			; szektorsorszám növelése
	ld	a,(0D077h)		; A= hátralévõ szektorok száma
	dec	a
	jr	nz,LCA65		; ugrás, ha még van hátra könyvtárszektor
	cp	(iy-006h)		; ha fõkönyvtár, akkor az utolsó szektorában lévõ bejegyzések száma
	jr	nz,LCA67		; ugrás, ha vannak bejegyzések
	ld	de,(0D073h)		; DE= következõ klaszter (alkönyvtár esetén)
	bit	7,d			; ZF=1 ha van még (al)könyvtár klaszter hátra
	scf				; CY=1 visszatérés esetén a könyvtár végét jelzi majd
	pop	bc			; BC belépéskori értékének visszaállítása
	ret	nz			; visszatérés, ha fõkönyvtár vagy az alkönyvtár utolsó klasztere volt
;
LCA3E:	push	bc			; visszatérési jelzõbitek a verembe
	push	de			; klasztersorszám a verembe
	call	LC4C8			; adott klaszterhez tartozó FAT bejegyzés kiolvasása
	ld	b,d			; BC= kiolvasott érték
	ld	c,e
	pop	de			; DE= kiinduló klaszter a verembõl
	push	de
	xor	a			; A= klaszteren belüli szektorsorszám (0)
	call	LC4F1			; abszolút szektorcím kiszámítása a klaszter sorszámából
	push	de			; szektorcím a verembe
	ex	de,hl			; DE= meghajtó táblázat kezdõcíme
	ld	hl,0000Ah		; eltolás a meghajtó táblázaton belül
	add	hl,de
	ld	a,(hl)			; A reg. = klaszterenkénti szektorszám - 1
	inc	a
	ex	de,hl			; HL= meghajtó táblázat kezdõcíme
	pop	de			; DE= szektorcím a verembõl
	push	bc			; BC= következõ klaszter
	ld	c,000h
LCA58:	ld	(iy-006h),c		; C= szabad bejegyzések száma az utolsó (használt fõkönyvtári) szektorban
	pop	bc			; B= 0FFh C= szabad bejegyzések
	ld	(0D073h),bc
LCA60:	pop	bc			; B= 0FFh C= szabad bejegyzések / szülõkönyvtár klasztersorszáma (?)
	ld	(0D071h),bc		; elmenti a RAM-ba
LCA65:	ld	b,010h			; B= 16 bejegyzés lehet egy könyvtárszektorban
LCA67:	or	a
	jr	nz,LCA71		; ugrás, ha nem az utolsó könyvtárszektornál jár
	ld	b,(iy-006h)		; B= az utolsó könyvtárszektorban lévõ bejegyzések száma
	ld	(0D07Ah),a		; RAM változó törlése (A=00h)
	inc	a			; A reg. = 01h
LCA71:	ld	(0D077h),a		; hátralévõ szektorok számának mentése
	ld	(0D075h),de		; könyvtár aktuális szektor sorszámának mentése
	ld	(iy-007h),b		; bejegyzések számának mentése
	ld	a,b
	push	hl			; meghajtó táblázat kezdõcíme a verembe
LCA7D:	ex	(sp),ix			; IX a meghajtó táblázat címe, régi értéke a verembe
	push	af
	ld	b,001h			; B= 1 - ha nem találja a bufferekben töltse be a lemezrõl
	call	LC3A4			; DE-ben adott szektor beolvasása bufferbe
	pop	bc
	ex	(sp),ix			; IX visszaállítása
	ld	de,0FFEBh		; DE= -015h
	add	hl,de			; HL= szektorbuffer kezdõcím - 015h
	ld	a,(0D079h)		; A= összes bejegyzés
	inc	a
	sub	b			; A= aktuális bejegyzés sorszáma +1
	ld	de,00020h		; DE= egy könyvtárbejegyzés hossza (32 bájt)
LCA94:	add	hl,de			; HL= szektorbuffer adatterület kezdõcíme + ((A reg.-1) * 020h) 
	dec	a
	jr	nz,LCA94		; ismétlés a kívánt bejegyzésig
	ld	a,b			; A= hátralévõ könyvtárbejegyzések az aktuális szektorban
	res	2,(iy+022h)		; DE értéke helyes és a könyvtárszektoron belülre mutat jelzés
LCA9D:	ld	(0D078h),a		; hátralévõ könyvtárbejegyzések számának mentése
	ex	de,hl			; DE= a keresett könyvtár-bejegyzés kezdõcíme (a szektorbufferben)
	pop	hl			; HL= meghajtó táblázat kezdõcíme
	pop	bc			; BC= belépéskori érték
	ld	a,(de)			; könyvtárbejegyzés elsõ bájtja A reg.-be
	or	a			; ZF beállítása A reg. szerint
	ret


;
;
;	Hibakezelõ rutin (hibaüzenet megjelenítése, felhasználói beavatkozásra várakozás)(pdf - 91. oldal)
;	in:   A - hibakód (ld. pdf dokumentáció 120. oldal)
;	     HL - meghajtó táblázat címe
;	out:  A - felhasználó által választott hibakezelési mód sorszáma (0 - retry, 1 - ignore)
;	     ZF - ZF=1 - retry
;
LCAA6:	scf
	.db	30h			; a következõ bájttal: JR NC,LCA60  -> elfedi OR A -t
LCAA8:	or	a			; itt belépve nullázza CY-t -> lehet IGNORE
LCAA9:	push	hl
	push	de
	push	bc
	push	ix
	ld	b,a			; A reg. mentése
	sbc	a,a			; A= 0FFh, ha LCAA6-nál lép be
	ld	(0D06Dh),a		; IGNORE válasz felajánlásának lehetõsége: 0 - lehet 0FFh - nem lehet
	ld	de,00008h
	add	hl,de			; HL= meghajtó táblázat címe + 8
	ld	c,(hl)
	inc	hl
	ld	a,(hl)			; meghajtó táblázat + 9
	or	a
	jr	z,LCABF
	ld	(hl),001h
LCABF:	ld	a,b			; A reg. belépési értékének visszaállítása
	cp	0F5h			; bejövõ hibakód: .STOP - CTRL-ESC-t nyomtak
	jr	z,LCAE0			; ugrás, ha "stop" állapot van (kilépes "abort" hibával)
	cp	0AFh			; bejövõ hibakód: .NOUPB
	ld	a,002h			; ezt "retry"-al próbálja javítani
	jr	z,LCAE2			; visszatérés a hívó rutinhoz
	push	bc			; BC veremre mentése
	ld	hl,(0DFF8h)		; HL = külsõ hibakezelõ függvény címe
	ld	a,h
	or	l
	jr	z,LCAD7			; ugrás, ha HL=0000h
	call	LDB2E			; 0. lapon lévõ rutin hívása (cím: 0CDDCh) 
;
	.dw	0CDDCh			; a 0. lapon HL által mutatott címre ugrik, elõtte teszteli XD06D adatát
;
LCAD7:	pop	hl			; H= hibakód L= fizikai meghajtó sorszáma
	or	a			; ha nincs külsõ hibakezelõ függvény, vagy van és A=0-val tért vissza
	call	z,LCB01			; hiba szövegének kiírása, várakozás a felhasználói beavatkozásra
	cp	004h			; A reg. < 3 ?
	jr	c,LCAE2			; ugrás, ha megfelelõ hibakezelési kód érkezett
LCAE0:	ld	a,001h			; ismeretlen kód esetén "abort"-ot állít be
LCAE2:	pop	ix
	pop	bc
	pop	de
	dec	a
	jr	z,LCAEC			; ugrás, ha "abort"-ot választott a felhasználó
	pop	hl
	dec	a			; A reg. értéke 0 (retry) vagy 1 (ignore)
	ret
;
LCAEC:	ld	(iy-05Ah),h		; ABB_ERR változó beállítása
	pop	hl
	call	LC46D
	ld	a,0ADh			; hibakód: .ABORT - "Disk operation aborted"
	ld	hl,00000h		; HL = 0
	ld	b,h			; BC = 0
	ld	c,l
	ld	d,h			; DE = 0
	ld	e,l
	call	LDB2E			; 0. lapon lévõ rutin hívása (cím: 0CD78h)
;
	.dw	0CD78h			; FISH funkció végrehajtásából való kilépés (már nem tér ide vissza)


;
;
;	Hibaüzenet kiírása a képernyõre, felhasználói beavatkozás kérése
;	in:  H - hibakód (ld. pdf dokumentáció 120. oldal)
;	out: A - felhasználó által választott hibakezelési mód sorszáma (1,2,3 - abort, retry, ignore)
;
LCB01:	call	LCBC6			; soremelés a képernyõn
	ld	a,h			; A= belépési érték
	cp	0B2h
	ld	a,008h			; A reg.-be szövegazonosító: "Insert disk for",00h
	jr	z,LCB24			; ugrás, ha A= 0B2h funkció feldolgozása (lemezbehelyezés kérése)
	ld	a,h
	ld	de,0D42Dh		; DE= default cím, ha nem szerepel a keresett szöveg a tábázatban
	call	LCFD5			; adott azonosítószámú szöveg kezdõcímének kikeresése
	jr	nc,LCB1E		; ugrás, ha megtalálta a szöveget
	ld	a,00Ah			; "Error ",00h
	call	LCBEC			; szövegkiírás
	ld	a,h
	call	LCC0D			; A reg. számértékének kiírása a képernyõre
	scf				; CY beállítása a következõ szubrutinhívás átlépéséhez
LCB1E:	call	nc,LCBF2		; kezdõcímmel adott szöveg kiírása a képernyõre
	ld	a,001h			; " --",00h
	or	a			; ZF=0
LCB24:	push	af			; ZF mentése
	call	LCBEC			; szövegkiírás
	ld	a,002h			; " drive ",00h
	call	LCBEC			; szövegkiírás
	ld	a,l
	add	a,040h			; meghajtó betûjele: 'A'-1 + meghajtó sorszáma
	call	LCBCD			; karakter kiírása
	ld	a,03Ah			; ':'
	call	LCBCD			; karakter kiírása
	call	LCBC6			; soremelés
LCB3B:	pop	af
	push	af
	ld	a,009h			; "Press RETURN to continue... ",00h
	jr	z,LCB4B			; ugrás, ha A=0B2h funkciót hajtja végre
	ld	a,(0D06Dh)
	or	a
	ld	a,003h			; "Abort, Retry or Ignore (A/R/I)? ",00h
	jr	z,LCB4B
	ld	a,004h			; "Abort or Retry (A/R)? ",00h
LCB4B:	call	LCBEC			; szövegkiírás
	call	LCB92			; egy karakter beolvasása a billentyûzetrõl, várakozással
	pop	bc			; verem átmeneti felszabadítása (eredetileg AF értéke)
	ld	a,001h			; A= abort
	ret	nz			; visszatérés, ha hiba történt
	push	bc			; adat vissza a verembe
	ld	a,h			; A= beolvasott karakter
	cp	020h
	call	nc,LCBCD		; karakter kiírása a képernyõre, ha nem vezérlõkarakter
	call	LCBC6			; soremelés
	pop	af			; ZF visszatöltése
	push	af
	jr	nz,LCB6C		; ugrás, ha nem A=0B2h funkciót hajtja végre
	ld	a,h			; A= beolvasott karakter
	cp	00Dh
	jr	nz,LCB3B		; ugrás, ha nem RETURN-t nyomtak
	pop	af			; verem kitakarítása
	ld	a,002h			; A= retry
	ret
LCB6C:	ld	l,000h			; L jelzi, hogy melyik hibakezelést választották (abort/retry/ignore)
	ld	a,005h			; "Aa",00h
	call	LCB82			; H reg.-ben lévõ karakter keresése az adott azonosítójú szövegben
	ld	a,006h			; "Rr",00h
	call	nc,LCB82		; H reg.-ben lévõ karakter keresése, ha elõzõleg nem volt találat
	ld	a,007h			; "Ii",00h
	call	nc,LCB82		; H reg.-ben lévõ karakter keresése, ha elõzõleg nem volt találat
	jr	nc,LCB3B		; karakter bekérés megismétlése, ha nem a várt karakterek küzül választottak
	pop	af			; verem kitakarítása
	ld	a,l			; A= választott hibakezelés sorszáma (1,2,3)
	ret


;
;
;	H reg.-ben lévõ karakter keresése az adott azonosítójú szövegben
;	in:   A - azonosítószám
;	      H - keresett karakter
;	out:  L - L=L+1
;	     CY - 0: nincs találat  1: van találat
;
LCB82:	inc	l
	ld	de,0D42Dh		; DE= default cím, ha nem szerepel a keresett szöveg a tábázatban
	call	LCFD5			; adott azonosítószámú szöveg kezdõcímének kikeresése
LCB89:	ld	a,(de)
	or	a
	ret	z			; visszatérés, ha a szöveg végére ért
	inc	de
	cp	h
	jr	nz,LCB89		; ismétlés, amíg H-ban adott karaktert meg nem találta
	scf				; CY jelzi a találatot
	ret


;
;
;	Egy karakter beolvasása a billentyûzetrõl, közben a kurzor villogtatása
;	in:   -
;	out:  A - hibakód
;	      H - beolvasott karakterkód
;	     ZF - 0: nincs hiba  1: hiba történt
;
LCB92:	call	LDB2E			; 0. lapon lévõ rutin hívása (cím: 0C767h)
;
	.dw	0C767h			; eredeti memórialapozás (P_SAVE) és INT vektor visszaállítása
;
	ld	h,07Fh			; négyzetes kurzor karaktere
LCB99:	ld	c,h
	rst	30h			; funkcióhívás
	.db	21h			; ED_CHOUT - karakterkiküldés
	ld	c,013h			; kurzor pozíció balra léptetése eggyel
	rst	30h			; funkcióhívás
	.db	21h			; ED_CHOUT - karakterkiküldés
	ld	de,00400h		; DE a várakozási idõt számolja (egy kurzor villanás)
LCBA3:	push	de
	rst	30h			; funkcióhívás
	.db	93h			; KBD_STATUS - billentyûzetállapot olvasás
	pop	de
	jr	nz,LCBC0		; ugrás, ha hiba történt
	or	c			; C-ben a billentyûzetállapot jelzõ
	jr	nz,LCBB7		; ugrás, ha beolvasható a karakter
	dec	de			; számláló csökkentése
	ld	a,d
	or	e
	jr	nz,LCBA3		; ismétlés amíg DE nem nulla
LCBB1:	ld	a,h			; kurzor karakter megváltoztatása: 07Fh vagy 020h
	xor	05Fh
	ld	h,a
	jr	LCB99			; újabb kurzorperiódus számlálása
;
LCBB7:	bit	6,h			; megvizsgálja, milyen az aktuális kurzor karakter
	jr	nz,LCBB1		; ugrás, ha nem 020h (SPACE)
	rst	30h
	.db	91h			; KBD_CHIN - karakterbeolvasás
	jr	nz,LCBC0		; ugrás, ha hiba történt
	ld	h,c			; H-ba a beolvasott karakter
LCBC0:	call	LDB2E			; 0. lapon lévõ rutin hívása (cím: 0C741h)
;
	.dw	0C741h			; P_SAVE mentése a belsõ RAM-ba, INT vektor beállítása a floppy-ra
;
	ret


;
;
;	Soremelés karakterek (0Dh,0Ah) kiírása a képernyõre
;	in:   -
;	out:  A = 0
;
LCBC6:	ld	a,00Dh
	call	LCBCD
	ld	a,00Ah

;
;
;	Egy karakter kiírása a képernyõre
;	in:   A - karakterkód
;	out:  A - hibakód (0)
;	     BC,DE - megõrzõdik
;
LCBCD:	push	de
	push	bc
	call	LDB2E			; 0. lapon lévõ rutin hívása (cím: 0C767h)
;
	.dw	0C767h			; eredeti memórialapozás (P_SAVE) és INT vektor visszaállítása
;
	ld	c,a
	rst	30h			; funkcióhívás
;
	.db	21h			; ED_CHOUT - karakterkiküldés
;
LCBD7:	call	LDB2E			; 0. lapon lévõ rutin hívása (cím: 0C741h)
;
	.dw	0C741h			; P_SAVE mentése a belsõ RAM-ba, INT vektor beállítása a floppy-ra
;
	pop	bc			; elmentett regiszterek visssza
	pop	de
	xor	a			; hibakód törlése
	ret


;
;
;	Egy karakter kiírása a nyomtatóra (BASIC CLI használja)
;	in:   A - karakterkód
;	out:  A - hibakód (0)
;	     BC,DE - megõrzõdik
;
LCBE0:	push	de
	push	bc
	call	LDB2E			; 0. lapon lévõ rutin hívása (cím: 0C767h)
;
	.dw	0C767h			; eredeti memórialapozás (P_SAVE) és INT vektor visszaállítása
;
	ld	c,a
	rst	30h			; funkcióhívás
;
	.db	041h			; PAR_CHOUT - karakterkiküldés a nyomtatóra
;
	jr	LCBD7


;
;
;	Adott azonosítószámú szöveg kiírása a képernyõre
;	in:   A - azonosítószám
;	out:  -
;
LCBEC:	ld	de,0D42Dh		; DE= default cím, ha nem szerepel a keresett szöveg a tábázatban
	call	LCFD5			; adott azonosítószámú szöveg kezdõcímének kikeresése


;
;	Kezdõcímmel adott szöveg kiírása a képernyõre
;	in:   DE - szöveg kezdõcíme
;	out:  -
;
LCBF2:	ld	a,(de)			; aktuális karakter A reg.-be
	or	a
	ret	z			; visszatér, ha kiírta a teljes szöveget
	inc	de
	call	LCBCD			; egy karakter kiírása a képernyõre
	jr	LCBF2			; ismétlés a szöveg végéig


;
;
;	Kezdõcímmel adott szöveg karaktereinek átadása egyesével a CLI karakteres outputjának
;	in:   A - azonosítószám
;	out:  -
;
LCBFB:	ld	de,0D42Dh		; DE= default cím, ha nem szerepel a keresett szöveg a tábázatban
	call	LCFD5			; adott azonosítószámú szöveg kezdõcímének kikeresése
	ret	c			; visszatérés, ha nincs találat
LCC02:	ld	a,(de)			; aktuális karakter A reg.-be
	or	a
	ret	z			; visszatér, ha a szöveg végére ért
	inc	de
	call	LDB2E			; 3. lapon lévõ rutin hívása (cím: 0FCD8h)
;
	.dw	0FCD8h			; CLI karakteres output (callback függvény)
;
	jr	LCC02			; ismétlés a szöveg végéig


;
;
;	A reg. kiírása a képernyõre 3-jegyû decimális egész számként
;	in:  A - kiírandó érték
;	out: -
;
LCC0D:	ld	bc,00064h		; 100-asok kiírása, ha nulla, akkor nem írja ki
	call	LCC1B			; osztó rutin
	ld	c,00Ah			; 10-esek kiírása, ha nulla, akkor nem írja ki
	call	LCC1B			; osztó rutin
	ld	bc,03001h		; 1-esek kiírása, akkor is ha nulla


;
;	A reg. osztása C-vel, egész rész kiírása a képernyõre
;	in:  A - osztandó
;	     B - alap ASCII karakter (pl. 30h; vagy 00h ha nem akarja kiíratni a 0 eredményt)
;	     C - osztó
;	out: A - maradék
;
LCC1B:	ld	d,0FFh
LCC1D:	sub	c			; C reg. kivonása A reg.-bõl
	inc	d			; közben D-ben számolja a kivonásokat, ez CY-t nem változtatja
	jr	nc,LCC1D		; ismétlés, amíg A>=C
	ld	e,a			; E-ben az alulcsordult maradék
	ld	a,d			; A= az osztás egész része
	jr	z,LCC27			; ugrás, ha az egész rész nulla
	ld	b,030h			; B= ASCII '0'
LCC27:	or	b			; ASCII szám képzése az egész részbõl
	call	nz,LCBCD		; karakter kiírása a képernyõre, ha nem nulla az eredmény
	ld	a,e
	add	a,c			; A reg. = maradék
	ret


;
;
;	Lenyomott billentyûk beolvasása (BASIC CLI használja)
;	megj.: kitakarítja a billentyûzet puffert (?)
;	in:  -
;	out:  A - hibakód (0)
;	     BC,DE - megõrzõdik
;
LCC2E:	push	de
	push	bc
	call	LDB2E			; 0.lapon lévõ rutin hívása (cím: 0C767h)
;
	.dw	0C767h			; eredeti memórialapozás (P_SAVE) és INT vektor visszaállítása
;
LCC35:	rst	30h			; funkcióhívás
;
	.db	093h			; KBD_STATUS - bill. állapot beolvasása
;
	or	c
	jr	z,LCBD7			; ugrás, ha nincs beolvasandó karakter
	rst	30h			; funkcióhívás
;
	.db	91h			; KBD_CHIN - karakter beolvasása
;
	jr	LCC35			; ugrás az ismétlésre


;
;
;	Üzenetek és szövegkonstansok
;	/ hossz, azonosító, szöveg, lezáró nulla karakter /
;
LCC3E:	.db	09h,0BCh,"Not ready",00h
	.db	0Ch,0BAh,"Verify error",00h
	.db	0Ah,0B9h,"Data error",00h
	.db	10h,0B8h,"Sector not found",00h
	.db	14h,0B7h,"Write protected disk",00h
	.db	10h,0B6h,"Unformatted disk",00h
	.db	0Eh,0B5h,"Not a DOS disk",00h
	.db	11h,0B1h,"Incompatible disk",00h
	.db	03h,001h," --",00h
	.db	07h,002h," drive ",00h
	.db	20h,003h,"Abort, Retry or Ignore"
	.db	" (A/R/I)? ",00h				; az elõzõ sor folytatása
	.db	16h,004h,"Abort or Retry (A/R)? ",00h
	.db	02h,005h,"Aa",00h
	.db	02h,006h,"Rr",00h
	.db	02h,007h,"Ii",00h
	.db	0Fh,008h,"Insert disk for",00h
	.db	1Ch,009h,"Press RETURN to continue... ",00h
	.db	06h,00Ah,"Error ",00h
	.db	10h,0F5h,"CTRL-ESC pressed",00h
	.db	16h,0ADh,"Disk operation aborted",00h
	.db	14h,091h,"Unrecognised command",00h
	.db	0Eh,0A1h,"File not found",00h
	.db	13h,0A0h,"Directory not found",00h
	.db	0Dh,0ABh,"Invalid drive",00h
	.db	0Ch,097h,"Invalid date",00h
	.db	0Ch,096h,"Invalid time",00h
	.db	09h,0A3h,"Disk full",00h
	.db	11h,08Eh,"Invalid parameter",00h
	.db	1Ch,08Dh,"Invalid number of parameters",00h
	.db	13h,08Bh,"No VT-DOS cartridge",00h
	.db	1Ch,08Ah,"Cannot copy file onto itself",00h
	.db	0Eh,00Bh,"VT-DOS CLI 1.2",00h
	.db	02h,00Ch,"Yy",00h
	.db	02h,00Dh,"Nn",00h
	.db	04h,00Eh,"*** ",00h
	.db	10h,00Fh,"Current date is ",00h
	.db	0Eh,010h,"Enter new date",00h
	.db	03h,011h,"Mon",00h
	.db	03h,012h,"Tue",00h
	.db	03h,013h,"Wed",00h
	.db	03h,014h,"Thu",00h
	.db	03h,015h,"Fri",00h
	.db	03h,016h,"Sat",00h
	.db	03h,017h,"Sun",00h
	.db	17h,018h,"Erase all files (Y/N)? ",00h
	.db	0Dh,019h,"Directory of ",00h
	.db	05h,01Ah," byte",00h
	.db	04h,01Bh," in ",00h
	.db	05h,01Ch," file",00h
	.db	02h,01Dh,"  ",00h
	.db	04h,01Eh,"    ",00h
	.db	05h,01Fh," free",00h
	.db	14h,020h,"Enter VT-DOS (Y/N)? ",00h
	.db	10h,021h,"Destroy data on ",00h
	.db	08h,022h," (Y/N)? ",00h
	.db	27h,023h,"Press ESC to exit CLI.\r\n"
	.db	"Commands are:\r\n",00h				; az elõzõ sor folytatása
	.db	10h,024h,"Current time is ",00h
	.db	0Eh,025h,"Enter new time",00h
	.db	0Ah,026h,"Volume in ",00h
	.db	0Ch,027h," has no name",00h
	.db	04h,028h," is ",00h
	.db	0FFh


;
;	Adott azonosítószámú szöveg kezdõcímének kikeresése
;	in:   A - azonosítószám
;	out: DE - kezdõcím
;	     CY - 1: nincs találat
;
LCFD5:	push	hl
	push	bc
	ld	hl,LCC3E		; táblázat kezdete
	ld	bc,00000h
LCFDD:	add	hl,bc
	ld	c,(hl)			; elsõ bájt a hossz
	inc	c
	scf
	jr	z,LCFE9			; ha C=0FFh, visszatér
	inc	hl
LCFE4:	cp	(hl)			; második bájt az azonosítószám
	inc	hl
	jr	nz,LCFDD
LCFE8:	ex	de,hl			; cím DE-be
LCFE9:	pop	bc
	pop	hl
	ret


;
;	Kisbetûbõl nagybetûvé alakítás
;	in:  A - átalakítandó karakter
;	out: A - nagybetûvé alakított karakter
;
LCFEC:	cp	061h			; 'a' betû
	ret	c			; visszatér, ha kisebb
	cp	07Bh			; kisbetûk felsõ határa
	jr	c,LCFFC			; ugrás, ha kisbetû ->átalakítás nagybetûvé
	cp	090h
	ret	c			; visszatér, ha 7Bh-nál nagyobb és 90h-nál kisebb
	cp	099h
	ret	nc			; vissaztér, ha 99h-nál nagyobb vagy egyenlõ
	sub	010h			; ékezetes kisbetûk nagybetûvé alakítása
	ret
LCFFC:	sub	020h			; ékezet nélküli kisbetû átalakítása nagybetûvé
	ret


	.org	0CFFFh			; kitöltés 0-val a 4kB-os ROM lap végéig
	.db	000h


.end
