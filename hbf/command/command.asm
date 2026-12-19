;
;	VT-DOS COMMAND 1.2
;
;
;


	.org	00100h			; betöltési cím

	jp	L08CC			; ugrás a program tényleges kezdetére




;
;	A program névjegye (a kódban nincs rá hivatkozás)
;
	.db	01Bh,06Ch,00Dh
	.db	"VT-DOS COMMAND 1.2"
	.db	00Dh,00Ah
	.db	"Copyright "
	.db	"(1987) IS Systems Ltd."
	.db	00Dh,00Ah,01Ah



;
;---------------------------------------------------------------------------------------
;
;	Memória-rezidens programkódok és változók
;
;---------------------------------------------------------------------------------------
;


;
;
;	Ez a kódrészlet a COM program befejezése után a TPA terület tetején kialakított
;	rezidens területen fut, és feladata visszamásolni a többi kódrészt az eredeti címére
;
L013D:	ld	sp,00100h		; verem elhelyezése a memória elejére
	ld	hl,(00046h)		; HL= a COM program indításakor átmásolt, nem rezidens COMMAND.COM program végcíme
	ld	de,02B29h		; DE= eredeti végcím
	ld	bc,02A2Ah		; BC= másolandó hossz
L0149:	ld	a,(de)			; A reg.= a cél címen lévõ bájt
	ldd				; COMMAND.COM program mentett bájtjának visszamásolása
	inc	hl
	ld	(hl),a			; az átmásolt bájt helyére a célcímrõl kivett bájtot írja
	dec	hl
	ld	a,b			; másolt hossz ellenõrzése
	or	c
	jr	nz,L0149		; ismétlés a teljes program visszamásolásáig
	inc	hl			; HL az átmentett terület elejére mutat
	ld	(02A27h),hl		; cím mentése a SAVE parancsnál is használt változóba
	ld	hl,(0001h)		; HL= WBOOT vektor címe
	inc	hl
	ld	e,(hl)			; korábbi vektor DE-be
	inc	hl
	ld	d,(hl)
	push	hl			; vektor címe a verembe
	push	de			; korábbi vektor a verembe
	ex	de,hl			; HL= korábbi vektor által mutatott cím (az éppen futó rezidens kódnak az eleje)
	ld	de,0013Dh		; DE= a kód eredeti memóriacíme
	ld	bc,00033h		; BC= másolandó hossz
	ldir				; kód elejének visszamásolása
	push	de			; belépési pont címe a verembe (0170h)
	ld	bc,0075Ch		; BC= hátralévõ másolandó rész hossza
	ldir				; másolás befejezése
	ret				; ugrás az átmásolt kód következõ címére a memória elején

;
;	A további kódok már az eredeti címükön futnak
;
L0170:	pop	hl			; HL= korábbi rezidens kód címe
	dec	hl
	ld	a,(hl)
	dec	hl
	ld	l,(hl)
	ld	h,a			; HL= szövegkonstansok kezdõcíme
	inc	hl
	ld	(02998h),hl		; kezdõcím letárolása
	pop	hl			; HL= WBOOT vektor címe
	ld	bc,(0053Bh)		; BC= programindítás elõtti WBOOT vektor
	ld	(hl),b			; WBOOT vektor visszaírása
	dec	hl
	ld	(hl),c
	di
	ld	a,0F0h			; U0,U1,U2,EXT/IOMEM lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	iy,(0DFF5h)		; IY= diszk illesztõ belsõ változóinak báziscíme
	ld	a,(iy-060h)		; A reg.= BOOT_DRV változó
	ex	af,af'			; érték mentése A'-be
	ld	a,0B0h			; U0,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	hl,004DFh		; HL az eredeti programfejléc mentett bájtjaira mutat
	ld	de,00000h		; DE a memória elejére mutat
	ld	bc,0005Ch		; BC= a helyreállítandó hossz
	ldir				; memória elsõ 92 bájtjának helyreállítása
	ld	(0003Bh),a		; aktuális memórialapozás elmentése
	ei
	ld	de,00000h		; DE= 0000h -> korábbi rutin címének törlése lesz
	ld	c,083h			; funkciókód: diszk-hiba szubrutin definiálása
	call	0005h			; VT-DOS hívása
	ld	de,L024D		; DE= ABORT szubrutin címe
	ld	c,082h			; funkciókód: ABORT szubrutin definiálása
	call	0005h			; VT-DOS hívása
	ld	c,085h			; funkciókód: karakter I/O átirányítása (lekérdezése)
	ld	hl,00000h		; HL= 0000h (csak input  FCB címének lekérdezése lesz)
	ld	e,l			; DE= 0000h (csak output FCB címének lekérdezése lesz)
	ld	d,h
	call	0005h			; VT-DOS hívása
	push	de			; output FCB címe a verembe
	ld	de,02A9Ah		; DE= FCB3 címe
	ld	bc,00030h		; BC= egy FCB hossza
	ldir				; input FCB átmásolása FCB3-ba
	pop	hl			; HL= output FCB címe
	ld	c,030h			; BC= egy FCB hossza
	ldir				; output FCB átmásolása FCB4-be
	ld	hl,L08CB		; HL egy nulla bájtra mutat (input átirányítás nem aktív)
	ld	e,l			; DE is ugyanarra a nulla bájtra mutat (output átirányítás nem aktív)
	ld	d,h
	ld	c,085h			; funkciókód: karakter I/O átirányítása
	call	0005h			; VT-DOS hívása
	ld	de,L034B		; DE= konzolt alaphelyzetbe állító karakterlánc címe
	ld	c,009h			; funkciókód: string output
	call	0005h			; VT-DOS hívása
	ld	c,081h			; funkciókód: az elõzõ hiba kódjának beolvasása
	call	0005h			; VT-DOS hívása
	jr	nz,L01E4		; ugrás, ha a funkció során volt hiba (bug? - mindig 0-val tér vissza)
	ld	a,b			; elõzõ hibakód A reg.-be
L01E4:	ld	(L0206 + 1),a		; hibakód mentése a rutin végén lévõ 'LD A,000h1 utasítás paraméterébe
	ex	af,af'			; A reg.= BOOT_DRV változó
	ld	(L033D),a		; BOOT_DRV mentése a saját változóba (FCB fejlécben a meghajtószám a COMMAND.COM visszatöltéséhez)
L01EB:	ld	sp,02893h		; új veremterület beállítása
	call	L02F3			; visszaállított COMMAND.COM érvényességének vizsgálata
	jr	nz,L020B		; ugrás, ha sérült a kód
L01F3:	ld	de,00000h		; DE= 0000h -> korábbi rutin címének törlése lesz
	ld	c,083h			; funkciókód: diszk-hiba szubrutin definiálása
	call	0005h			; VT-DOS hívása
	ld	hl,02A9Ah		; HL= FCB3-ba mentett input  FCB címe
	ld	de,02ACAh		; DE= FCB4-be mentett output FCB címe
	ld	c,085h			; funkciókód: karakter I/O átirányítása
	call	0005h			; VT-DOS hívása
L0206:	ld	a,000h			; elõzõ hibakód A reg.-be
	jp	L0A58			; ugrás a COMMAND.COM eredeti ABORT címére


;
;	COMMAND.COM visszatöltése a lemezrõl
;
L020B:	ld	de,L02EC		; DE= új rutin címe
	ld	c,083h			; funkciókód: diszk-hiba szubrutin definiálása
L0210:	call	0005h			; VT-DOS hívása
	ld	hl,L0336		; HL= FCB fejléc a COMMAND.COM-hoz
	ld	de,02A3Ah		; DE= FCB1 címe
	ld	bc,00013h		; BC= 19 bájt másolása lesz
	push	de
	ldir				; FCB fejléc másolása FCB1-be
	pop	de			; DE= FCB1 címe (meghatározott FCB)
	ld	bc,02A6Ah		; BC= FCB2 címe (hely az új FCB-nek)
	ld	hl,L0349		; HL= útvonalnév string
	ld	a,004h			; funkciókód: elsõ keresése
	call	0008h			; FISH hívása
	push	af			; visszatérési értékek mentése
	push	de
	push	bc
	ld	de,00000h		; DE= 0000h -> korábbi rutin címének törlése lesz
	ld	c,083h			; funkciókód: diszk-hiba szubrutin definiálása
	call	0005h			; VT-DOS hívása
	pop	bc			; elsõ keresés visszatérési értékeinek helyreállítása
	pop	de
	pop	af
	cp	0A1h			; hibakód vizsgálata
	jr	z,L0267			; ugrás, ha .NOFIL (fájl nem található) hiba volt
	cp	0ADh
	jr	z,L0267			; ugrás, ha .ABORT (mûvelet megszakadt) hiba volt
	or	a
	call	z,L028F			; ha nem volt hiba, fájl megnyitása funkció meghívása
	call	z,L0297			; ha nem volt hiba, fájl olvasása funkció meghívása
	call	z,L02F3			; ha nem volt hiba, a visszatöltött COMMAND.COM érvényességének vizsgálata
	jr	z,L01F3			; ugrás a befejezésre, ha nem volt hiba

;
;	ABORT szubrutin belépési pontja COMMAND.COM visszaállítása közben
;	in:  A - hibakód
;	out: -
;
L024D:	push	af			; hibakód mentése
	cp	0F5h			; hibakód vizsgálata
	jr	z,L0254			; ugrás, ha .STOP (CTRL-ESC-et nyomtak) hiba volt
	cp	092h			; .CTRLC (CTRL-C-t nyomtak)
L0254:	call	z,L02D8			; ha CTRL-ESC vagy CTRL-C volt, akkor soremelés a konzolon
	call	L02D8			; soremelés a konzolon
	ld	a,003h			; A reg.= szövegazonosító: "*** "
	call	L02A9			; adott azonosítószámú szöveg kiírása a rezidens memóriaterületrõl
	pop	af			; A reg.= belépéskori hibakód
L0260:	call	L02A9			; adott azonosítószámú szöveg kiírása a rezidens memóriaterületrõl
	ld	a,021h			; A reg.= szövegazonosító: "Cannot load COMMAND.COM"
	jr	c,L0260			; ismétlés, ha nem található a hibakódnak megfelelõ üzenet
;
L0267:	call	L02D8			; soremelés a konzolon
	ld	a,022h			; A reg.= szövegazonosító: "Insert COMMAND.COM disk in drive "
	call	L02A9			; adott azonosítószámú szöveg kiírása a rezidens memóriaterületrõl
	ld	a,(L033D)		; A reg.= BOOT_DRV
	add	a,040h			; meghajtósorszám átalakítása betûjellé
	call	L02DF			; karakter kiírása a konzolra
	ld	a,03Ah			; A reg.= ':'
	call	L02DF			; karakter kiírása a konzolra
	call	L02D8			; soremelés a konzolon
L027F:	ld	a,011h			; A reg.= szövegazonosító: "Press RETURN to continue... "
	call	L02A9			; adott azonosítószámú szöveg kiírása a rezidens memóriaterületrõl
	call	L02C3			; egy karakter olvasása a konzolról és kiírása a képernyõre soremeléssel
	ld	a,c			; beolvasott karakter A reg.-be
	sub	00Dh			; RETURN kódjának kiolvasása
	jr	nz,L027F		; ismétlés, ha nem RETURN-t nyomtak
	jp	L01EB			; ugrás a visszatöltés újrapróbálására


;
;
;	Fájl megnyitása FISH funkció meghívása a COMMAND.COM visszatöltéséhez
;	in:  BC - meghatározott FCB
;	     DE - keresési FCB
;	out:  A - hibakód
;	     BC,DE,HL - funkciónak megfelelõen beállítva
;
L028F:	ex	de,hl			; HL= FCB1 címe (keresési FCB)
	ld	e,c			; DE= FCB2 címe (meghatározott FCB)
	ld	d,b
	ld	a,00Ch			; funkciókód: fájl megnyitása
	jp	0008h			; ugrás a FISH funkció végrehajtására


;
;
;	Fájl olvasása FISH funkció meghívása a COMMAND.COM visszatöltéséhez
;	in:  DE - a megnyitott FCB2
;	out:  A - hibakód
;	     BC,DE,HL - funkciónak megfelelõen beállítva
;
L0297:	ld	hl,L08CC		; HL= töltési cím
	push	hl
	pop	ix			; IX= töltési cím
	dec	h			; HL= HL - 0100h (a teljes program kezdetének töltési címe)
	ld	(02A92h),hl		; FCB2-ben a fájlmutató alsó szavának beállítása
	ld	bc,01E9Bh		; BC= olvasandó bájtok száma
	ld	a,00Fh			; funkciókód: olvasás fájlból
	jp	0008h			; ugrás a FISH funkció végrehajtására


;
;
;	Adott azonosítószámú szöveg kiírása a rezidens memóriaterületrõl
;	in:   A - azonosítószám
;	out: CY - CY=1 -> nem található adott azonosítószámmal üzenet
;
L02A9:	ld	hl,(02998h)		; HL= elmentett szövegkonstansok kezdõcíme a rezidens memóriaterületen
	ld	bc,00000h
L02AF:	add	hl,bc
	ld	c,(hl)			; 0. bájt: üzenet hossza
	inc	c
	scf
	ret	z			; ha a táblázatot záró 0FFh-t talál, visszatér CY=1-el
	inc	hl
	cp	(hl)			; 1. bájt: üzenet sorszáma
	inc	hl
	jr	nz,L02AF		; ugrás a következõ üzenet vizsgálatára, ha a sorszám nem egyezik
	ex	de,hl			; üzenet kezdõcíme DE-be
L02BA:	ld	a,(de)			; üzenet aktuális karaktere A reg.-be
	or	a
	ret	z			; visszatérés, ha a lezáró nulla bájt
	inc	de			; DE a következõ karakterre mutat
	call	L02DF			; egy karakter kiírása a konzolra
	jr	L02BA			; ugrás a következõ karakter feldolgozására


;
;
;	Egy karakter olvasása a konzolról és kiírása a képernyõre soremeléssel
;	in: -
;	out: C - beolvasott karakter
;
L02C3:	ld	c,00Bh			; C= konzol állapot lekérdezése
	call	0005h			; VT-DOS hívása
	push	af			; állapot mentése
	ld	c,008h			; C= konzol input echo nélkül
	call	0005h			; VT-DOS hívása
	ld	c,a			; beolvasott karakter C-be
	pop	af			; konzol állapot vissza
	jr	nz,L02C3		; ugrás, ha volt készenlétben karakter (kitakarítja a puffert)
	ld	a,c			; aktuálisan beolvasott karakter A reg.-be is
	cp	020h
	call	nc,L02DF		; ha nem vezérlõkarakter, akkor karakter kiírása a konzolra


;
;
;	Soremelés a konzolon
;	in:   -
;	out: BC,DE,HL - megõrzõdik
;
L02D8:	ld	a,00Dh			; A reg.= "RETURN" karakter
	call	L02DF			; karakter kiírása a konzolra
	ld	a,00Ah			; A reg.= soremelés karakter (folytatás a karakter kiírásával)


;
;
;	Egy karakter kiírása a konzolra
;	in:   A - karakter kódja
;	out: BC,DE,HL - megõrzõdik
;
L02DF:	push	bc
	push	de
	push	hl
	ld	e,a			; kiírandó karakter E-be
	ld	c,002h			; C= konzol output funkció
	call	0005h			; VT-DOS hívása
	pop	hl
	pop	de
	pop	bc
	ret


;
;
;	Diszk-hiba szubrutin a COMMAND.COM visszatöltéséhez
;	in:   B - hibakód
;	out:  A - választott hibakezelés
;
L02EC:	ld	a,b			; hibakód A reg.-be
	sub	0B2h			; .WDRV (MAPDISK esetén a megfelelõ lemez behelyezése a meghajtóba)
	ret	z			; visszatérés, ha .WDRV volt, A reg.= 000h -> normál hibakezelés kell
	ld	a,001h			; A reg.= 001h -> Abort
	ret


;
;
;	Visszaállított COMMAND.COM érvényességének vizsgálata
;	in: -
;	out:  A - hibakód
;	     ZF - ZF=0 -> hibás a COMMAND.COM
;
L02F3:	call	L030D			; ellenõrzõ összeg számítása a 08CCh-nál kezdõdõ kódra 4 x 07A6h bájt hosszon
	ld	bc,L0332		; BC= a korábban elmentett páratlan szavak összegének címe
	push	ix			; páratlan szavak összege a verembe
	ex	(sp),hl			; páros szavak összege a verembe, HL= páratlan szavak összege
	call	L0301			; HL-ben lévõ összeg helyességének vizsgálata
	pop	hl			; HL= páros szavak összege
	ret	nz			; visszatérés, ha a páratlan szavak összege nem megfelelõ

;
;
;	Adott összeg helyességének vizsgálata
;	in:  BC - ellenõrzõ összeg címe
;	     HL - összeg, amit vizsgálni kell
;	out:  A - hibakód
;	     BC - az ellenõrzõ összeg utáni címre mutat
;	     ZF - ZF=1 -> a HL-ben lévõ összeg helyes
;
L0301:	ld	a,(bc)			; ellenõrzõ összeg betöltése BC mutatta címrõl DE-be
	inc	bc
	ld	e,a
	ld	a,(bc)
	inc	bc
	ld	d,a
	or	a			; CY=0
	sbc	hl,de
	ld	a,093h			; hibakód: .BADCOM - hibás a visszaállított COMMAND.COM
	ret


;
;
;	Ellenõrzõ összeg számítása a 08CCh-nál kezdõdõ kódra (4 x 07A6h bájt hosszon)
;	in: -
;	out: HL - páros szavak összege
;	     IX - páratlan szavak összege
;
L030D:	ld	bc,007A6h		; BC'= ellenõrzendõ hossz / 4 bájt
	exx
	ld	bc,L08CC		; BC= ellenõrzés kezdete
	ld	hl,00000h		; HL= páros szavak kezdõ összege
	push	hl
	pop	ix			; IX= páratlan szavak kezdõ összege
L031A:	ld	a,(bc)
	inc	bc
	ld	e,a			; elsõ 2 bájt DE-be
	ld	a,(bc)
	inc	bc
	ld	d,a
	add	ix,de			; DE hozzáadása a páratlan szavak összegéhez
	ld	a,(bc)
	inc	bc
	ld	e,a			; második 2 bájt DE-be
	ld	a,(bc)
	inc	bc
	ld	d,a
	adc	hl,bc			; a címmutató hozzáadása HL-hez (bug? - DE-t kellene hozzáadni)
	exx
	dec	bc			; számláló csökkentése
	ld	a,b
	or	c
	exx
	jr	nz,L031A		; ismétlés amíg a megadott hosszot nem ellenõrizte
	ret

;
L0332	.dw	0000h			; páratlan szavak mentett összege
L0334	.dw	0000h			; páros szavak mentett összege


;
;	FCB fejléc a COMMAND.COM visszatöltéséhez (19 bájt)
;
L0336:	.db	0FFh,000h,000h,000h,000h,000h,000h
L033D:	.db	001h,"COMMAND COM"


;
;	Útvonalnév string a COMMAND.COM visszatöltéséhez
;
L0349:	.db	'\',000h


;
;	ESC szekvencia a konzol alaphelyzetének beállítására COM program végrehajtása után
;
L034B:	.db	01Bh,"x4"		; négyszög alakú kurzor kiválasztása
	.db	01Bh,"y5"		; kurzor bekapcsolása
	.db	01Bh,'i',000h		; normál megjelenítés kiválasztása (inverz mód kikapcsolva)
	.db	'$'			; stringet záró '$' karakter


;
;
;	Memória-rezidens részbe másolandó szövegkonstansok azonosítói
;
L0355:	.db	003h			; "*** "
	.db	021h			; "Cannot load COMMAND.COM"
	.db	022h			; "Insert COMMAND.COM disk in drive "
	.db	011h			; "Press RETURN to continue... "
	.db	093h			; "Invalid COMMAND.COM"
	.db	0F5h			; "CTRL-ESC pressed"
	.db	092h			; "CTRL-C pressed"
	.db	0ADh			; "Disk operation aborted"
	.db	000h			; listát záró nulla bájt


;
;	PATH string
;	- a rész-stringeket 000h bájt választja el
;	- szóköz (020h) a záró karakter
;	- max. 125 bájt (nincs ellenõrizve)
;
L035E:	.db	020h


;
;	Egyéb memória-rezidens változók területe (ld. comm_data.txt -ben)
;



	.org	008B9h

;
;	Parancssor az AUTOEXEC.BAT fájl indításához
;
L08B9:	.db	"A:",'\',"AUTOEXEC.BAT "; az AUTOEXEC.BAT fájl útvonala
L08C9:	.db	"A:"			; paraméter az AUTOEXEC.BAT futtatásához (?)
L08CB:	.db	000h			; záró nulla bájt


;
;---------------------------------------------------------------------------------------
;
;	Nem memória-rezidens programkódok
;
;---------------------------------------------------------------------------------------
;


;
;	Program kezdete
;
L08CC:	ld	sp,02893h		; veremmutató beállítása
	ld	de,L08CC
	ld	c,082h			; funkciókód: ABORT szubrutin definiálása (a saját hidegindítási pontját adja meg)
	call	0005h			; VT-DOS hívása
	ld	de,00000h		; DE= 0 -> korábban beállított rutincím törlése
	ld	c,083h			; funkciókód: diszk-hiba szubrutin definiálása
	call	0005h			; VT-DOS hívása
	ld	hl,00045h
	ld	a,(hl)			; rendszer indulásakor 0FFh-ra állított flag A reg.-be
	ld	(hl),000h		; flag törlése
	ex	af,af'			; flag korábbi értékének mentése A'-be
	ld	hl,00000h
	ld	de,004DFh
	ld	bc,0005Ch
	ldir				; eredeti programfejléc elmentése a 04DFh címre 05Ch hosszon
	ld	hl,00100h
	ld	(02A27h),hl		; kezdõcím beírás a változóba (pl. SAVE parancs használja)
	call	L1EE3			; adatbájt kiolvasása a diszk RAM megadott címérõl
;
	.dw	0D020h			; BOOT_DRV változó
;
	add	a,040h			; meghajtó sorszám átalakítása karakterré
	ld	(L08B9),a		; meghajtó betûjelének beírása a rutin elõtti útvonalstringekbe
	ld	(L08C9),a
	call	L030D			; ellenõrzõ összeg számítása a 08CCh-nál kezdõdõ kódra 4 x 07A6h bájt hosszon
	ld	(L0332),ix		; páratlan szavak összegének mentése
	ld	(L0334),hl		; páros (?) szavak összegének mentése
	ld	hl,00080h
	ld	c,(hl)			; induláskor megadott parancssor hossza BC-be
	ld	b,000h
	add	hl,bc
	inc	hl			; HL a parancssor utáni elsõ bájtra mutat
	ld	(hl),b			; lezáró nulla elhelyezése
	sbc	hl,bc			; HL a parancssor elsõ karakterére mutat
	call	L1E6E			; egy feldolgozható karakter olvasása a parancssorból
	ld	(004DCh),a		; karakter tárolása a változóba
	jr	nz,L0928		; ugrás, ha nem lezáró nulla volt
	ex	af,af'			; rendszer-indulás flag vissza A reg.-be
	or	a
	jr	z,L0928			; ugrás, ha nem rendszer-indulás
	ld	hl,L08B9		; HL az AUTOEXEC.BAT fájl útvonalára mutat
L0928:	ld	(004DBh),a		; rendszer-indulás flag mentése a saját változóba
	exx
	ld	a,0FFh
	ld	(0053Eh),a		; BAT fájl flag beállítása 0FFh-ra (nincs BAT végrehajtás)
	ld	hl,008CBh		; HL egy lezáró nulla bájtra mutat
	ld	(004DDh),hl		; cím beállítása a BAT fájl parancssorának
	ld	de,L0A58		; DE a tényleges ABORT rutinra mutat
	ld	c,082h			; funkciókód: ABORT szubrutin definiálása
	call	0005h			; VT-DOS hívása
	ld	a,0FFh			; A reg.= flag kikapcsolási érték
	call	L1ECA			; adatbájt beírása a diszk RAM megadott címére
;
	.dw	0D01Dh			; ECHO változó kikapcsolva
;
	xor	a
	ld	(00855h),a		; input  átirányítás flag nullázása
	ld	(00856h),a		; output átirányítás flag nullázása
	ld	hl,(0003Ch)		; HL= a PATH paranccsal definiált aktuális parancskeresési útvonal címe
	ld	de,L035E		; DE= a PATH pufferre mutat
L0953:	ld	a,(hl)			; keresési útvonalstring másolása a lezáró szóköz karakterig
	ldi
	cp	020h
	jr	nz,L0953		; ismétlés, amíg nem talált lezáró szóköz karaktert
	jp	L095D			; ugrás a program fõciklusára


;
;	A program fõciklusa
;
L095D:	exx
	ld	a,(hl)			; parancssor elsõ hasznos karaktere A reg.-be (vagy az AUTOEXEC.BAT fájl útvonala rendszer-induláskor)
	or	a
	jp	nz,L0A0C		; ugrás, ha lehetnek paraméterek a parancssorban
	ld	a,(0053Eh)		; BAT fájl flag A reg.-be
	inc	a
	jr	z,L09A1			; ugrás, ha 0FFh volt (nem BAT fájl végrehajtása van)
	ld	hl,0053Dh		; HL= elõzõ parancs-végrehajtás hibakódjának címe
	ld	a,(hl)			; hibakód A reg.-be
	ld	(hl),000h		; hibakód törlése
	or	a
	jr	z,L0997			; ugrás, ha nem volt korábban hiba
	push	af			; hibakód a verembe
	ld	hl,L10CC		; HL= parancsazonosítókat tartalmazó táblázat záró nulla bájtjának címe
	ld	(004DDh),hl		; cím beállítása a BAT fájl parancssorának
	ld	a,0FFh			; A reg.= flag kikapcsolási érték
	ld	(0053Eh),a		; BAT fájl flag beállítása 0FFh-ra (nincs BAT végrehajtás)
	call	L1ECA			; adatbájt beírása a diszk RAM megadott címére
;
	.dw	0D01Dh			; ECHO változó kikapcsolva
;
	ld	hl,00857h		; HL a BAT fájl végrehajtása elõtt elmentett átirányítási FCB-kre mutat
	ld	de,007F5h		; DE= az FCB eredeti címe
	ld	bc,00062h		; BC= 98 bájtot másol
	ldir				; átirányítási FCB-k és flagbájtok visszamásolása
	pop	af			; A reg.= mentett hibakód
	cp	095h			; hibakód vizsgálata: .OKCMD - a parancs végrehajtása rendben befejezõdött
	jr	nz,L0994		; ugrás, ha nem volt hibamentes a végrehajtás
	xor	a			; hibakód törlése
L0994:	jp	L0A58			; ugrás az ABORT szubrutinra
;
L0997:	call	L1EE3			; adatbájt kiolvasása a diszk RAM megadott címérõl
;
	.dw	0D01Dh			; ECHO változó
;
	jr	nz,L09EE		; ugrás, ha nem nulla (ECHO kikapcsolva)
	scf				; CY=1
	jr	L09AD			; ugrás a folytatásra
;
L09A1:	ld	a,(004DCh)		; A reg.= COMMAND.COM indításakor megadott parancssor elsõ bájtja
	or	a			; CY=0
	jr	z,L09AD			; ugrás, ha záró nulla bájt (nem paraméterekkel indították)
	ld	a,(02A26h)		; A reg.= visszatérési hibakód
	jp	L15BF			; ugrás a COMMAND.COM befejezésére (EXIT) az A reg.-ben adott hibakóddal

;
;	Prompt kiírása a konzolra
;
L09AD:	push	af			; CY mentése
	ld	de,L0B0E		; DE= szubrutin címe
	ld	c,083h			; funkciókód: diszk-hiba szubrutin definiálása
	call	0005h			; VT-DOS hívása
	ld	c,019h			; funkciókód: implicit meghajtó beolvasása
	call	0005h			; VT-DOS hívása
	ld	b,a			; meghajtószám B-be
	inc	b			; meghajtószám növelése (1-> A:  2-> B: stb.)
	push	af			; eredeti implicit meghajtószám a verembe
	call	L1EE3			; adatbájt kiolvasása a diszk RAM megadott címérõl
;
	.dw	0D01Eh			; CD_PROMPT változó
;
	call	z,L0B1A			; ha CD_PROMPT bekapcsolva, akkor a meghajtó aktuális útvonalának beolvasása
	ld	c,a			; C= CD_PROMPT változó értéke
	pop	af			; A reg.= implicit meghajtószám
	add	a,041h			; meghajtószámból betûjel kialakítása
	call	L02DF			; karakter kiírása a konzolra
	ld	a,c			; A reg.= CD_PROMPT változó értéke
	or	a
	jr	nz,L09DE		; ugrás, ha CD_PROMPT kikapcsolva
	ld	a,03Ah			; A reg.= ':'
	call	L02DF			; karakter kiírása a konzolra
	ld	a,05Ch			; A reg.= '\'
	call	L02DF			; karakter kiírása a konzolra
	call	L1F4D			; DE mutatta, nullával lezárt karakterlánc kiírása a konzolra (meghajtó aktuális útvonala)
L09DE:	ld	a,03Eh			; A reg.= '>'
	call	L02DF			; karakter kiírása a konzolra
	ld	de,00000h		; DE= 0 -> korábban beállított rutincím törlése
	ld	c,083h			; funkciókód: diszk-hiba szubrutin definiálása
	call	0005h			; VT-DOS hívása
	pop	af			; belépéskori CY visszaállítása
	jr	nc,L0A05		; ugrás, ha CY=0 (interaktív módban van)

;
;	Következõ feldolgozandó sor olvasása a BAT fájlból
;
L09EE:	call	L2138			; parancssor puffer feltöltése a feldolgozás alatt álló BAT fájlból
	jr	z,L0A01			; ugrás, ha nem történt hiba
	cp	0ECh			; .EOF (End of file) hiba ellenõrzése
	jr	z,L09FF			; ugrás, ha fájl vége volt
	push	af			; hibakód mentése
	call	L02D8			; soremelés kiírása
	pop	af			; hibakód vissza
	jp	L0A58			; ugrás a folytatásra
;
L09FF:	ld	a,095h			; hibakód: .OKCMD - a parancs végrehajtása rendben befejezõdött
L0A01:	ld	(0053Dh),a		; hibakód mentése (000h vagy .OKCMD)
	scf				; CY= 1
L0A05:	call	nc,L211B		; ha interaktív módban van (CY=0), akkor egy sor beolvasása a konzolról
	inc	hl			; HL a beolvasott parancssor elsõ karakterére mutat
	call	L1E6E			; elsõ feldolgozható karakter olvasása a parancssorból
L0A0C:	ex	de,hl			; DE a parancssor elsõ karakterére mutat
	ld	hl,02998h		; HL az aktuális útvonalnév string pufferre mutat
	call	L0B39			; teljes parancssor létrehozása a BAT fájl paramétereinek (%0..%9) behelyettesítésével
	jr	nz,L0A58		; ugrás, ha hiba történt (túl hosszú parancs)
	ex	de,hl			; DE a behelyettesített parancssorra mutat
	inc	de			; DE= az elsõ karakter címe
	push	de			; cím mentése
	call	L1EE3			; adatbájt kiolvasása a diszk RAM megadott címérõl
;
	.dw	0D01Dh			; ECHO változó
;
	call	z,L1F56			; ha ECHO bekapcsolva, akkor a behelyettesített parancssor kiírása a konzolra

;
;	Parancssori átirányítások
;
	ld	hl,00000h		; HL= 0000h (csak input  FCB címének lekérdezése lesz)
	ld	e,l			; DE= 0000h (csak output FCB címének lekérdezése lesz)
	ld	d,h
	ld	c,085h			; funkciókód: karakter I/O átirányítása (lekérdezése)
	call	0005h			; VT-DOS hívása
	jr	nz,L0A58		; ugrás, ha hiba történt
	push	de			; output FCB címének mentése
	ld	de,007F5h		; DE= saját puffer címe
	ld	bc,00030h		; BC= egy FCB hossza (48 bájt)
	ldir				; input FCB átmásolása a saját pufferterületre
	pop	hl			; HL= output FCB címe
	ld	c,030h			; BC= egy FCB hossza (48 bájt)
	ldir				; output FCB átmásolása a saját pufferterületre
	pop	de			; DE a behelyettesített parancssor elsõ karakterére mutat
	ld	hl,02916h		; HL= új parancssor címe
	call	L0B91			; parancssorban adott átirányítások kikeresése és végrehajtása
	jr	nz,L0A58		; ugrás, ha hiba történt
	ld	e,l			; DE= átirányításokat már nem tartalmazó parancssor címe
	ld	d,h
	ld	b,0FFh			; B= a parancssor elsõ elemének hossza
L0A47:	inc	b			; hossz növelése
	inc	hl			; parancssori pozíció növelése
	call	L1E3E			; egy karakter olvasása a parancssorból a karakter vizsgálatával
	jr	nz,L0A47		; ismétlés, amíg nem szóköz, TAB vagy a záró nulla karakter
	ld	a,b			; hossz A reg.-be
	or	a
	jr	z,L0A9E			; ugrás, ha 0 a parancssor hossza
	ld	(02A1Ah),a		; parancssor elsõ elemének hossza a változóba
	call	L0CA4			; a parancssor végrehajtása



;
;	Fõciklus vége, ABORT szubrutin, valamint az indulási cím visszatöltés után
;	in:   A - hibakód
;	out: HL'- az üres parancssorpufferre mutat
;
L0A58:	ld	sp,02893h		; veremterület alaphelyzetbe
	push	af			; hibakód mentése
	ld	de,L0A58		; DE= ABORT szubrutin címe (a saját belépési pontját adja meg)
	ld	c,082h			; funkciókód: ABORT szubrutin definiálása
	call	0005h			; VT-DOS hívása
	ld	bc,0FFFFh		; B= 0FFh -> mindegyik meghajtóhoz tartozó puffer  C= 0FFh -> pufferek törlése és érvénytelenítése
	ld	a,00Eh			; funkciókód: pufferek törlése
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	pop	af			; A reg.= belépéskor kapott hibakód
	ld	(02A26h),a		; hibakód a változóba
	ld	hl,02894h		; HL= az input puffer elejére mutat
	ld	(hl),000h		; hosszbájt nullázása
	exx
	ld	c,a			; C'= kapott hibakód
	ld	hl,004DBh		; HL'= rendszer-indulás flag
	inc	(hl)			; flag vizsgálata
	dec	(hl)
	ld	(hl),000h		; flag törlése
	jr	nz,L0A9E		; ugrás, ha 0FFh volt
	call	L1ECA			; adatbájt beírása a diszk RAM megadott címére
;
	.dw	0D01Ch			; DSK_ERR változó beállítása
;
	cp	020h			; kapott hibakód vizsgálata
	jr	c,L0A9E			; ugrás, ha 020h-nál kisebb
	cp	095h
	jr	z,L0A9E			; ugrás, ha .OKCMD (a parancs végrehajtása rendben befejezõdött)
	cp	094h
	jr	z,L0A9E			; ugrás, ha .BATEND (a batch-fájl véget ért)
	cp	092h
	jr	z,L0A97			; ugrás, ha .CTRLC (CTRL-C-t nyomtak)
	cp	0F5h			; .STOP (CTRL-ESC-t nyomtak) vizsgálata
L0A97:	call	z,L02D8			; ha CTRL-ESC vagy CTRL-C volt, akkor soremelés a konzolon
	ld	a,c			; hibakód ismét A reg.-be
	call	L20F5			; hibaüzenet kiírása
L0A9E:	ld	a,c			; hibakód ismét A reg.-be
	cp	094h
	jr	z,L0AE6			; ugrás, ha .BATEND (a batch-fájl véget ért)
	call	L0B11			; hibakód vizsgálata
	jr	nz,L0AEB		; ugrás, ha nem .ABORT vagy .CTRLC vagy .STOP hiba volt
	ld	a,(0053Eh)		; BAT fájl flag A reg.-be
	inc	a
	jr	z,L0AEB			; ugrás, ha 0FFh volt (nem BAT fájl végrehajtása van)
	ld	hl,00000h		; HL= 0000h (csak input  FCB címének lekérdezése lesz)
	ld	e,l			; DE= 0000h (csak output FCB címének lekérdezése lesz)
	ld	d,h
	ld	c,085h			; funkciókód: karakter I/O átirányítása (lekérdezése)
	call	0005h			; VT-DOS hívása
	push	de			; output FCB címe a verembe
	ld	de,02A3Ah		; DE= FCB1 címe
	ld	bc,00030h		; BC= egy FCB hossza
	ldir				; input FCB átmásolása FCB1-be
	pop	hl			; HL= output FCB címe
	ld	c,030h			; BC= egy FCB hossza
	ldir				; output FCB átmásolása FCB2-be
	ld	hl,L10CC		; HL egy nulla bájtra mutat (input átirányítás nem aktív)
	ld	e,l			; DE is ugyanarra a nulla bájtra mutat (output átirányítás nem aktív)
	ld	d,h
	ld	c,085h			; funkciókód: karakter I/O átirányítása
	call	0005h			; VT-DOS hívása
L0AD0:	ld	a,020h			; szöveg azonosítója: "Terminate batch file (Y/N)? "
	call	L1132			; kérdés kiírása a konzolra és az igen/nem választás bekérése
	jr	c,L0AD0			; ismétlés, ha nem Y/N válasz érkezett
	push	af			; ZF mentése
	ld	hl,02A3Ah		; HL= FCB1-be mentett input  FCB címe
	ld	de,02A6Ah		; DE= FCB2-be mentett output FCB címe
	ld	c,085h			; funkciókód: karakter I/O átirányítása
	call	0005h			; VT-DOS hívása
	pop	af			; kérdés utáni ZF helyreállítása
	jr	nz,L0AEB		; ugrás, ha ZF=0 -> 'nem' válasz volt
L0AE6:	ld	hl,0053Dh		; HL= elõzõ parancs-végrehajtás hibakódjának címe
	ld	(hl),094h		; .BATEND (a batch-fájl véget ért) hibakód beírása
L0AEB:	ld	hl,00855h		; HL= input átirányítás flag címe
	ld	a,(hl)			; flagbájt A reg.-be
	ld	(hl),000h		; input átirányítás flag törlése
	ld	e,a			; DE= 0FFFFh vagy 00000h
	ld	d,a
	or	a
	jr	z,L0AF9			; ugrás, ha az input átirányítás inaktív volt (DE= 0000h)
	ld	de,007F5h		; DE= eredeti konzol input FCB másolatának címe
L0AF9:	inc	hl			; HL= output átirányítás flag címe
	ld	a,(hl)			; flagbájt A reg.-be
	ld	(hl),000h		; output átirányítás flag törlése
	ld	l,a			; HL= 0FFFFh vagy 00000h
	ld	h,a
	or	a
	jr	z,L0B05			; ugrás, ha az output átirányítás inaktív volt (HL= 0000h)
	ld	hl,00825h		; HL= eredeti konzol output FCB másolatának címe
L0B05:	ex	de,hl			; HL és DE megcserélése a funkció-paramétereknek megfelelõen
	ld	c,085h			; funkciókód: karakter I/O átirányítása
	call	0005h			; VT-DOS hívása
	jp	L095D			; ugrás a fõciklus elejére



;
;
;	Diszk-hiba szubrutin
;
L0B0E:	ld	a,001h			; A reg.= 001h -> Abort
	ret


;
;
;	Hibakód vizsgálata
;	in:   A - hibakód
;	out: ZF - ZF=1 ha .ABORT vagy .CTRLC vagy .STOP hiba volt
;
L0B11:	cp	0ADh			; .ABORT - a diszkmûvelet félbeszakadt
	ret	z
	cp	092h			; .CTRLC - CTRL-C-t nyomtak
	ret	z
	cp	0F5h			; .STOP  - CTRL-ESC-t nyomtak
	ret


;
;
;	Meghajtó aktuális útvonalának beolvasása a saját útvonalnév pufferbe
;	in:   B - meghajtószám (1..26)
;	out:  A - hibakód
;	     BC - megõrzõdik
;	     DE - az átmásolt, nullával lezárt string elejére mutat
;
L0B1A:	ld	a,003h			; funkciókód: aktuális könyvtár beolvasása
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba történt


;
;
;	Aktuális útvonalnév string átmásolása a diszk RAM-ból
;	in:  HL - útvonalnév string címe a diszk RAM-ban
;	out:  A - hibakód (0)
;	     BC - megõrzõdik
;	     DE - az átmásolt, nullával lezárt string elejére mutat
;
L0B20:	ld	de,02998h		; DE a célcímre mutat
	push	de
	push	bc
	ld	a,0F0h			; U0,U1,U2,EXT/IOMEM lapozás
	di
	out	(002h),a		; memórialapozás beállítása
L0B2A:	ld	a,(hl)			; átmásolandó karakter A reg.-be is
	ldi				; karakter másolása
	or	a
	jr	nz,L0B2A		; ismétlés a záró nulla bájtig
	ld	a,0B0h			; U0,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	ei
	pop	bc			; BC helyreállítása
	pop	de			; DE a string elejére mutat
	xor	a			; A reg.= 000h
	ret


;
;
;	Teljes parancssor létrehozása a BAT fájl paramétereinek (%0..%9) behelyettesítésével
;	in:  DE - a BAT fájlból olvasott parancssor elsõ karakterére mutat
;	     HL - a kialakítandó parancssor hosszbájtjára mutat
;	out:  A - hibakód (.BUFUL - túl hosszú parancs)
;	     DE - ugyanannak a parancssornak a záró karakterére mutat
;	     HL - a belépéskori, már a teljes parancssort tartalmazó pufferre mutat
;
L0B39:	ld	(hl),000h		; új parancssor hosszbájtjának nullázása
L0B3B:	ld	a,(de)			; A reg.= aktuális karakter a feldolgozandó parancssorból
	inc	de			; parancssor-mutató növelése
	cp	025h			; '%'
	jr	nz,L0B55		; ugrás, ha nem '%' karakter
	ld	a,(de)			; A reg.= '%' jelet követõ karakter
	inc	de			; parancssor-mutató növelése
	cp	030h			; karakter vizsgálata
	jr	c,L0B55			; ugrás, ha kisebb az ASCII '0'-nál
	cp	03Ah
	jr	nc,L0B55		; ugrás, ha nagyobb az ASCII '9'-nél
	push	de			; parancssori pozíció mentése
	sub	02Fh			; karakterbõl paramétersorszám készítése ('0'-> 01h  '1'-> 02h stb.)  
	call	L0B5C			; adott sorszámú paraméter behelyettesítése
	pop	de			; parancssori pozíció vissza DE-be
	ret	nz			; visszatérés, ha hiba történt (túl hosszú parancs)
	jr	L0B3B			; ugrás a következõ karakter feldolgozására
;
L0B55:	call	L0C85			; karakter hozzáadása az új parancssor végéhez
	ret	nz			; visszatérés, ha már betelt a parancssor (hosszabb 127 karakternél)
	jr	c,L0B3B			; ugrás a következõ karakter átmásolására, ha még nem a záró nulla karakter volt
	ret


;
;
;	Adott sorszámú paraméter behelyettesítése
;	in:   A - BAT fájl paraméterének sorszáma + 1 (1..10)
;	     HL - a cél parancssor hosszbájtjára mutat
;	out:  A - hibakód
;	     HL - megõrzõdik
;
L0B5C:	ld	b,a			; B = paraméter sorszáma + 1
	ld	c,000h			; C = idézõjel flag (000h-> nincs nyitott idézõjel  0FFh-> van nyitott idézõjel)
	ld	de,(004DDh)		; DE= BAT fájl parancssorának címe
	ld	a,(hl)			; A reg.= új parancssor eredeti hosszbájtja
	ex	af,af'			; hosszbájt mentése
L0B65:	call	L0C7A			; karakter olvasása a parancssorból idézõjel (") vizsgálatával
	jr	nz,L0B8A		; ugrás, ha van nyitott idézõjel
	cp	022h			; idézõjel (") vizsgálata
	jr	z,L0B65			; ugrás, ha ez egy záró idézõjel
	cp	02Fh			; '/'
	jr	z,L0B77			; ugrás, ha '/' jel
	call	L1E3F			; A reg.-ben lévõ karakter kielemzése
	jr	nz,L0B8A		; ugrás, ha nem szóköz, TAB vagy záró nulla karakter
L0B77:	ex	de,hl			; HL= BAT fájl parancssor következõ karakterének címe
	dec	hl			; cím visszaléptetése
	call	L1E6E			; következõ feldolgozható karakter olvasása a parancssorból
	ex	de,hl			; HL és DE visszaállítása, DE a következõ paraméter elsõ bájtjára mutat
	djnz	L0B81			; paraméter számláló csökkentése, és ugrás ha még nem a kért sorszámú paramétert helyettesítette be
	xor	a			; hibakód törlése
	ret
;
L0B81:	ex	af,af'			; A reg.= új parancssor eredeti hosszbájtja
	ld	(hl),a			; eredeti hosszbájt visszaírása, ezzel törli az eddig behelyettesített paramétert
	ex	af,af'			; hosszbájt mentése
	ld	a,(de)			; A reg.= a BAT fájl következõ paraméterének elsõ bájtja
	cp	02Fh			; '/'
	jr	nz,L0B65		; ugrás, ha nem '/'
	inc	de			; paraméteren belüli karakterpozíció növelése
L0B8A:	call	L0C85			; karakter hozzáadása a parancssor végéhez
	ret	nz			; visszatérés, ha már nem fért a parancssorba
	jr	c,L0B65			; ugrás, ha nem záró nulla volt az eltárolt karakter
	ret


;
;
;	Parancssorban adott átirányítások végrehajtása
;	 - input  átirányítása: "<"
;	 - output átirányítása fájl felülírásával: ">"
;	 - output átirányítása létezõ fájl bõvítésével: ">>"
;
;	in:  DE - a teljes parancssor elsõ karakterére mutat
;	     HL - az új (átirányításokat már nem tartalmazó) parancssor hosszbájtjára mutat
;	out:  A - hibakód
;	     DE - ugyanannak a parancssornak a záró karakterére mutat
;	     HL - megõrzõdik, ez az új parancssor
;
L0B91:	xor	a			; A reg.= 000h
	ld	(0045Bh),a		; output átirányítás törlése
	ld	(003DBh),a		; input  átirányítás törlése
	ld	c,a			; C = idézõjel flag nullázása (000h-> nincs nyitott idézõjel  0FFh-> van nyitott idézõjel)
	ld	(hl),a			; új parancssor hosszbájtjának nullázása
L0B9A:	call	L0C7A			; karakter olvasása a parancssorból idézõjel (") vizsgálatával
	jr	nz,L0BF6		; ugrás, ha van nyitott idézõjel
	cp	03Ch			; '<'
	jr	z,L0BB4			; ugrás, ha '<' jel (input átirányítása fájlból)
	cp	03Eh			; '>'
	jr	nz,L0BF6		; ugrás, ha nem '>' jel
	ld	a,(de)			; A reg.= a '>' jelet követõ karakter
	cp	03Eh			; '>'
	jr	nz,L0BAD		; ugrás ha nem ">>" volt
	inc	de			; parancssori cím növelése
L0BAD:	ex	af,af'			; ZF mentése (ZF=0 -> ">"  ZF=1 -> ">>" volt megadva)
	push	hl			; HL mentése
	ld	hl,0045Bh		; HL= output FCB címe
	jr	L0BB8			; ugrás a folytatásra (output átirányítása fájlba)
;
L0BB4:	push	hl			; HL mentése
	ld	hl,003DBh		; HL= input FCB címe
L0BB8:	push	bc			; BC mentése
	ex	de,hl			; parancssor aktuális címe HL-be
	call	L1E6E			; következõ feldolgozható karakter olvasása a parancssorból (így HL az útvonalnév elejére mutat)
	push	de
	pop	ix			; átirányítás FCB címe IX-be
	xor	a			; A reg.= 000h
	ld	c,a			; C = 000h (fájlnév flag -> fájlnév másolása az FCB-be)
	ld	(ix+006h),a		; FCB keresési attribútum bájtja -> 000h
	ld	(ix+007h),a		; FCB meghajtószám -> default meghajtó
	dec	a			; A reg.= 0FFh
	ld	(de),a			; használatlan FCB jelölés
	ld	a,001h			; funkciókód: útvonalnév string elemzése
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	jr	nz,L0BF0		; ugrás, ha hiba történt
	bit	5,b
	jr	nz,L0BEE		; ugrás, ha a megadott útvonalnév utolsó eleme többértelmû volt
	ld	a,b			; A reg.= visszatérési jelzõbitek
	and	018h			; 4. és 3. bit vizsgálata
	jr	z,L0BEE			; ugrás, ha nem fájlnév vagy fájlnév kiterjesztés van az utolsó elemben
	push	de			; útvonalnév záró karakterének címe a verembe
	ld	de,00030h		; DE= egy FCB hossza
	add	ix,de			; IX átállítása az útvonalnév másolásához
L0BE0:	ld	a,(hl)			; A reg.= az útvonal aktuális karaktere
	ld	(ix+000h),a		; karakter átmásolása
	inc	hl			; mutatók növelése
	inc	ix
	or	a
	jr	nz,L0BE0		; ismétlés, amíg nem záró nulla karakter volt
	pop	hl			; HL= útvonalnév záró karakterének címe
	ld	(hl),c			; zárókarakter visszaírása
	ex	de,hl			; útvonalnév utáni parancssori pozíció DE-be
	.db	0C2h			; a következõ bájtokkal: JP NZ,LA93E (elfedi LD A,0A9h -t)
L0BEE:	ld	a,0A9h			; hibakód: .IFNM - érvénytelen fájlnév
L0BF0:	pop	bc			; C = idézõjel flag
	pop	hl
	or	a
	ret	nz			; visszatérés, ha hiba történt az átirányításkor
	jr	L0B9A			; ugrás a parancssor további karaktereinek kiértékelésére
;
L0BF6:	call	L0C85			; karakter hozzáadása az új parancssor végéhez
	ret	nz			; visszatérés, ha túl hosszú a parancssor
	jr	c,L0B9A			; ha nem záró nulla karakter volt, akkor ugrás a parancssor további karaktereinek kiértékelésére
	exx

;
;	Input átirányítása
;
	ld	de,003DBh		; DE'= input FCB címe
	ld	a,(de)			; FCB elsõ bájtja A reg.-be
	or	a
	jr	z,L0C28			; ugrás, ha nincs input átirányítás
	ld	hl,00030h		; HL'= egy FCB hossza
	add	hl,de			; HL' az input fájl útvonalnév-stringjére mutat
	ld	bc,02A3Ah		; BC'= FCB1 címe (hely az FCB számára)
	ld	a,004h			; funkciókód: elsõ keresése
	call	0008h			; FISH hívása
	ret	nz			; visszatérés, ha hiba történt
	ex	de,hl			; HL'= átirányítási input FCB címe
	ld	e,c			; DE'= FCB1 címe (ez lesz a megnyitott FCB)
	ld	d,b
	ld	a,00Ch			; funkciókód: fájl megnyitása
	call	0008h			; FISH hívása
	ret	nz			; visszatérés, ha hiba történt
	ex	de,hl			; HL= az új input FCB-re mutat
	ld	de,00000h		; DE= 0000h -> megmarad az aktuális output FCB
	ld	c,085h			; funkciókód: karakter I/O átirányítása
	call	0005h			; VT-DOS hívása
	ret	nz			; visszatérés, ha hiba történt
	dec	a			; A reg.= 0FFh
	ld	(00855h),a		; input átirányítás aktív jelzése

;
;	Output átirányítása
;
L0C28:	ld	de,0045Bh		; DE'= output FCB címe
	ld	a,(de)			; FCB elsõ bájtja A reg.-be
	or	a
	jr	z,L0C77			; ugrás, ha nincs output átirányítás
	ld	hl,00030h		; HL'= egy FCB hossza
	add	hl,de			; HL' az output fájl útvonalnév-stringjére mutat
	ld	bc,02A6Ah		; BC'= FCB2 címe (hely az FCB számára)
	ex	af,af'			; ZF vissza (ZF=0 -> ">"  ZF=1 -> ">>" volt megadva)
	jr	nz,L0C5B		; ugrás, ha ">" volt a parancssorban
	ld	a,004h			; funkciókód: elsõ keresése
	call	0008h			; FISH hívása
	cp	0A1h
	jr	z,L0C5B			; ugrás, ha .NOFIL (fájl nem található) hiba volt
	or	a
	ret	nz			; visszatérés, ha bármilyen más hiba volt
	ex	de,hl			; HL'= átirányítási output FCB címe
	ld	e,c			; DE'= FCB2 címe (ez lesz a megnyitott FCB)
	ld	d,b
	ld	a,00Ch			; funkciókód: fájl megnyitása
	call	0008h			; FISH hívása
	ret	nz			; visszatérés, ha hiba történt
	ld	hl,(02A81h)		; HL= fájlméret alsó szava (FCB2 + 17h)
	ld	(02A92h),hl		; FCB2 fájlmutató alsó szavának beállítása (FCB2 + 028h)
	ld	hl,(02A83h)		; HL= fájlméret felsõ szava (FCB2 + 19h)
	ld	(02A94h),hl		; FCB2 fájlmutató felsõ szavának beállítása (FCB2 + 02Ah)
	jr	L0C6A			; ugrás a befejezésre
;
L0C5B:	ld	a,006h			; funkciókód: fájl létrehozása
	call	0008h			; FISH hívása
	ret	nz			; visszatérés, ha hiba történt
	ex	de,hl			; HL'= átirányítási output FCB címe
	ld	e,c			; DE'= FCB2 címe (ez lesz a megnyitott FCB)
	ld	d,b
	ld	a,00Ch			; funkciókód: fájl megnyitása
	call	0008h			; FISH hívása
	ret	nz			; visszatérés, ha hiba történt
L0C6A:	ld	hl,00000h		; HL= 0000h -> megmarad az aktuális input FCB
	ld	c,085h			; funkciókód: karakter I/O átirányítása
	call	0005h			; VT-DOS hívása
	ret	nz			; visszatérés, ha hiba történt
	dec	a			; A reg.= 0FFh
	ld	(00856h),a		; output átirányítás aktív jelzése
L0C77:	exx
	xor	a			; hibakód törlése
	ret


;
;
;	Karakter olvasása a parancssorból idézõjel (") vizsgálatával
;	in:   C - flag érték (000h, vagy 0FFh)
;	     DE - olvasandó karakter címe
;	out:  A - olvasott karakter
;	      C - invertált érték, ha idézõjel (") következett, egyébként a belépéskori érték
;	     DE - megnövelt cím
;	     ZF - ZF=1 -> nincs nyitott idézõjel
;
L0C7A:	ld	a,(de)			; A reg.= aktuális karakter
	sub	022h			; idézõjel (") karakter értékének kivonása
	sub	001h			; további -1 (ha (") volt akkor CY=1 lesz)
	sbc	a,a			; A reg.= 0FFh ha (") volt, egyébként 000h
	xor	c			; C értékének bitenkénti invertálása, ha (") volt
	ld	c,a			; C frissített értékének visszaírása
	ld	a,(de)			; A reg.= aktuális karakter
	inc	de			; cím növelése
	ret


;
;
;	Karakter hozzáadása a parancssor végéhez
;	in:   A - beírandó karakter
;	     HL - a parancssor hosszbájtjára mutat
;	out:  A - hibakód
;	     CY - A reg.-ben hasznos karakter volt (nem záró nulla)
;	          és sikeresen hozzáadta a parancssorhoz
;
L0C85:	or	a			; beírandó karakter vizsgálata
	jr	z,L0C8E			; ugrás, ha lezáró nulla karakter
	call	L0C8E			; hasznos karakter beírása
	ret	nz			; visszatérés, ha már nem fér a pufferbe
	scf				; CY=1
	ret
;
L0C8E:	bit	7,(hl)			; parancssor hosszbájtjának vizsgálata
	jr	nz,L0CA1		; ugrás, ha hosszabb 127 karakternél
	push	bc
	ld	c,(hl)			; BC= parancssor hossza
	ld	b,000h
	inc	bc			; BC= parancssor hossza + 1
	add	hl,bc			; HL a parancssor utolsó utáni karakterére mutat
	ld	(hl),a			; A reg. értékének beírása
	sbc	hl,bc			; HL ismét a parancssor hosszbájtjára mutat
	pop	bc
	or	a			; beírt karakter vizsgálata
	ret	z			; visszatérés, ha a záró nulla karaktert kellett beírni
	inc	(hl)			; parancssor hosszának növelése
	xor	a			; A reg.= 000h
	ret
;
L0CA1:	ld	a,090h			; hibakód: .BUFUL - túl hosszú parancs
	ret


;
;
;	Parancssor végrehajtása
;	in:   B - a parancssor elsõ elemének hossza
;	     DE - parancssor címe
;	out:  A - hibakód
;
L0CA4:	ld	a,b			; parancssor elsõ elemének hossza A reg.-be
	cp	002h
	jr	nz,L0CC9		; ugrás, ha az elsõ elem hossza nem 2

;
;	Meghajtóváltás parancs végrehajtása
;
	push	de
	pop	ix			; IX= parancssor kezdete
	ld	a,(ix+002h)		; A reg.= parancssor 2. karaktere
	cp	03Ah			; ':'
	jr	nz,L0CC9		; ugrás, ha nem meghajtóváltás (pl. A: B: stb.)
	ld	a,(ix+001h)		; A reg.= meghajtó betûjele
	call	L0F6E			; angol kisbetû nagybetûvé alakítása
	cp	05Bh			; 'Z' ASCII kódja + 1
	jr	nc,L0CC9		; ugrás, ha a betûjel nagyobb 'Z'-nél
	sub	041h			; betûjel konvertálása meghajtósorszámmá (A->0  B->1 stb.)
	jr	c,L0CC9			; ugrás, ha a betûjel kisebb volt 'A'-nál
	ld	e,a			; E = meghajtósorszám
	ld	c,00Eh			; funkciókód: diszk kiválasztása
	call	0005h			; VT-DOS hívása
	xor	a			; hibakód törlése
	ret

;
;	Belsõ parancs végrehajtása
;
L0CC9:	ld	ix,02A3Ah		; IX= FCB1 címe
	ld	a,001h
	ld	(02A20h),a		; parancs opciós paramétereinek flagbájtja = 001h
	xor	a
	ld	(ix+006h),a		; FCB1 keresési attribútum nullázása
	ld	(ix+007h),a		; FCB1 meghajtója a default meghajtó
	ld	(ix+000h),0FFh		; FCB1 használatlan FCB
	ld	(02A1Bh),a		; parancs végrehajtása közbeni flag bájt nullázása
	ld	hl,L0FC6 - 2		; HL= a parancsazonosítók táblázatcíme - 2
L0CE3:	jr	nz,L0D04		; ugrás, ha a táblázatban lévõ azonosító hosszabb mint a parancssor (a táblázatban növekvõ sorrend van)
	inc	hl			; elõzõ parancs végrehajtási címének átlépése
	inc	hl
	ld	a,(hl)			; elsõ karakter A reg.-be
	or	a
	jr	z,L0D04			; ugrás, ha ez a táblázatot záró 000h bájt
	call	L0F54			; DE és HL mutatta karakterláncok összehasonlítása
	jr	c,L0CE3			; ha nem egyeznek meg, akkor ugrás a következõ azonosító vizsgálatára
	ld	a,(hl)			; beazonosított parancs végrehajtási címének betöltése
	inc	hl
	ld	h,(hl)			; HL= végrehajtási cím
	ld	l,a
	ex	de,hl			; DE= végrehajtási cím  HL= parancssor kezdete
	inc	b			; B= parancssor elsõ elemének hossza + 1
L0CF6:	inc	hl			; HL léptetése a parancs azonosító utolsó karakteréig
	djnz	L0CF6
	push	de			; parancs végrehajtási címe a verembe
	call	L1DAB			; BC és DE beállítása az FCB adatterületekre
	call	L1E6E			; következõ feldolgozható karakter olvasása a parancssorból (így HL a paraméterek elejére mutat)
	xor	a			; A reg.= 000h
	ld	c,a			; C = 000h
	dec	a			; A reg.= 0FFh
	ret				; ugrás a parancs végrehajtására

;
;	Külsõ parancs keresése
;
L0D04:	ex	de,hl			; HL= parancssor címe
	ld	de,02998h		; DE= aktuális útvonalnév string másolata a diszk RAM-ból
	ld	c,(hl)			; BC= parancssor hossza
	xor	a			; A reg.= 000h  CY=0 -> fájl mûvelet
	ld	b,a
	inc	hl			; HL a parancssor elsõ karakterére mutat
	inc	bc			; hosszérték növelése
	push	de
	ldir				; parancssor átmásolás az útvonalnév pufferbe
	pop	hl			; HL= átmásolt string eleje
	ld	c,a			; C = fájlnév flag (000h -> fájlnév másolása az FCB-be)
	ld	de,02A3Ah		; DE= FCB1 címe
	call	L1D2F			; fájlmód beállítása, útvonalnév elemzése, IX által mutatott FCB inicializálása
	ld	a,c			; A reg.= útvonalnév záró karaktere
	call	L1E3F			; A reg.-ben lévõ karakter kielemzése
	ld	a,091h			; hibakód: .BADCMD - ismeretlen parancs
	ret	nz			; visszatérés, ha nem szóköz, TAB vagy a záró nulla karakter
	bit	5,b			; útvonalnévelemzés visszatérési jelzõbitjeinek vizsgálata
	jr	nz,L0D31		; ugrás, ha az utolsó elem többértelmû
	exx
	ld	de,02A3Ah		; DE'= FCB1 címe
	call	L0FAC			; FCB-ben lévõ fájlnév kiterjesztésének vizsgálata
	exx
	jr	nc,L0D3D		; ugrás, ha a kiterjesztés alapján futtatható állomány
	bit	4,(ix+013h)		; ZF= van-e fájlnév kiterjesztés az utolsó elemben
L0D31:	ld	a,091h			; hibakód: .BADCMD - ismeretlen parancs
	ret	nz			; visszatérés, ha az útvonal utolsó eleme többértelmû, vagy ha van kiterjesztése, de nem "BAT" vagy "COM"
	ld	a,03Fh			; A reg.= '?'
	exx
	ld	(de),a			; FCB1-ben a kiterjesztés átírása "???"-re (külsõ parancs lehet megadva kiterjesztés nélkül)
	inc	de
	ld	(de),a
	inc	de
	ld	(de),a
	exx
L0D3D:	call	L0F77			; adott fájlnévhez tartozó BAT vagy COM állomány keresése
	jr	z,L0D75			; ugrás, ha nem volt hiba és talált COM vagy BAT fájlt
	ret	c			; visszatérés, ha nem .NOFIL (a fájl nem található) hiba volt
	ld	a,(ix+013h)		; A reg.= útvonalnév elemzés visszatérési bitjei FCB1 +13h bájtjáról
	and	006h			; 1. és 2. bit vizsgálata
	ld	a,091h			; hibakód: .BADCMD - ismeretlen parancs
	ret	nz			; visszatérés, ha volt specifikált meghajtó és/vagy könyvtárútvonal
	ld	hl,L035E		; HL= PATH string címe
L0D4E:	ld	a,(hl)			; PATH aktuális karakterének vizsgálata
	cp	020h
	ld	a,091h			; hibakód: .BADCMD - ismeretlen parancs
	ret	z			; visszatérés, ha elérte a PATH string végét
	ld	de,02998h		; DE= útvonalnév string címe
	inc	de			; cím növelése
	push	de			; kezdõcím a verembe
L0D59:	ld	a,(hl)			; aktuális PATH részstring átmásolása a záró nulla karakterig
	ldi
	or	a
	jr	nz,L0D59		; ismétlés a záró nulláig
	ex	(sp),hl			; HL= átmásolt string eleje
	call	L0F77			; adott fájlnévhez tartozó BAT vagy COM állomány keresése
	pop	hl
	jr	z,L0D75			; ugrás, ha nem volt hiba és talált COM vagy BAT fájlt
	jr	nc,L0D4E		; ugrás, ha .NOFIL (a fájl nem található) hiba volt
	cp	0ABh
	jr	z,L0D4E			; ugrás, ha .IDVR  (érvénytelen meghajtó) hiba volt
	cp	0AAh
	jr	z,L0D4E			; ugrás, ha .IPATH (érvénytelen útvonalnév string) hiba volt
	cp	0A0h
	jr	z,L0D4E			; ugrás, ha .NODIR (a könyvtár nem található) hiba volt
	ret

;
;	BAT fájl feldolgozása
;
L0D75:	jr	nc,L0DB9		; ugrás, ha COM fájl
	ld	hl,02A9Ah		; HL= FCB3 címe (keresési FCB)
	ld	de,02A6Ah		; DE= FCB2 címe (meghatározott FCB)
	ld	a,00Ch			; funkciókód: fájl megnyitása
	call	0008h			; FISH hívása
	ld	(0053Dh),a		; hibakód mentése a parancs végrehajtási hibakódba
	ret	nz			; visszatérés, ha hiba történt
	ld	(0053Eh),a		; BAT fájl flag nullázása -> BAT fájl végrehajtása van
	ld	l,a			; HL= 0000h
	ld	h,a
	ld	(0053Fh),hl		; BAT fájl puffer bájtszámlálójának nullázása
	ex	de,hl			; HL= FCB2 címe (megnyitott FCB)
	ld	de,00743h		; DE= BAT fájl FCB-je
	ld	bc,00030h		; BC= egy FCB hossza
	ldir				; FCB átmásolása
	ld	hl,007F5h		; HL= eredeti konzol input FCB másolata
	ld	de,00857h		; DE= mentés címe
	ld	bc,00062h		; BC= 2db FCB hossza + 2 bájt
	ldir				; eredeti konzol FCB másolatok és átirányítási flag-ek mentése
	ld	hl,00855h
	ld	(hl),c			; input átirányítás flag törlése
	inc	hl
	ld	(hl),c			; output átirányítás flag törlése
	ld	hl,02916h		; HL= átirányításokat már nem tartalmazó parancssor
	ld	de,00773h		; DE= BAT fájl parancssora (pl. a %0..%9 paraméterekhez)
	ld	(004DDh),de		; cím a változóba is
	ld	c,(hl)			; hosszbájt BC-be
	inc	hl			; HL az elsõ karakterre mutat
	inc	bc			; hossz növelése
	ldir				; parancssor átmásolása
	xor	a			; hibakód törlése
	ret

;
;	COM fájl indítása
;
L0DB9:	ld	hl,0045Bh		; HL= az átirányított output fájl keresési FCB-je
	ld	a,(02A41h)		; A reg.= meghajtószám FCB1-bõl
	add	a,040h			; meghajtószámból betûjel kialakítása
	ld	(hl),a			; betûjel beírása HL mutatta címre
	inc	hl
	ld	(hl),03Ah		; ':'
	inc	hl
	ld	(hl),05Ch		; '\'
	inc	hl
	ex	de,hl			; DE= a következõ karakter címe
	ld	hl,(02A1Ch)		; HL= útvonalnév string címe a diszk RAM-ban
	di
	ld	a,0F0h			; U0,U1,U2,EXT/IOMEM lapozás
	out	(002h),a		; memórialapozás beállítása
L0DD2:	ld	a,(hl)			; aktuális útvonalnév átmásolása
	ldi
	or	a
	jr	nz,L0DD2		; másolás a záró nulla karakterig
	ld	a,0B0h			; U0,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	ei
	ld	hl,(02A1Ah)		; HL= parancssor elsõ elemének hossza
	ld	h,000h
	ld	de,02917h		; DE= átirányításokat már nem tartalmazó parancssor elsõ karakterének címe
	add	hl,de			; HL= a parancssorban adott fájlnév után mutat
	push	hl			; cím mentése
	call	L1E6E			; következõ feldolgozható karakter olvasása a parancssorból
	ld	de,003DBh		; DE= az átirányított input fájl keresési FCB-je
L0DED:	ld	a,(hl)			; a parancssorban adott paraméterek átmásolása
	ldi
	or	a
	jr	nz,L0DED		; másolás a záró nulla karakterig
	pop	hl			; HL= a parancssorban adott fájlnév után mutat
	push	hl
	ld	de,00080h		; DE= COM program parancssorának címe a TPA elején
	ld	c,d			; C = 000h (másolt karakterek száma)
L0DF9:	inc	de			; parancssori célcím növelése
	ld	a,(hl)			; forrás karaktersor aktuális karaktere A reg.-be
	inc	hl			; forráscím növelése
	inc	c			; karakter számláló növelése
	call	L2750			; kisbetûbõl nagybetûvé alakítás A reg.-ben
	ld	(de),a			; konvertált karakter tárolása
	or	a
	jr	nz,L0DF9		; másolás a záró nulla karakterig
	dec	c			; karakterszámláló csökkentése (a záró nulla nem számít a hosszba)
	ld	a,c			; karakterek száma A reg.-be
	ld	e,080h
	ld	(de),a			; parancssor hosszának tárolása a 0080h címen
	.db	00Eh			; a következõ bájttal: LD C,0AFh (elfedi XOR A-t)
L0E0A:	xor	a			; memória nullázása 0080h..005Ch-ig visszafele
	ld	(de),a
	dec	de
	ld	a,e
	cp	05Ch			; cím ellenõrzése
	jr	nz,L0E0A		; ugrás, ha még nem ért a 005Ch-ra
	pop	hl			; HL= a parancssorban adott fájlnév után mutat
	call	L0F2D			; elsõ paraméter CP/M FCB fájlnevének kitöltése
	ld	e,06Ch			; DE a második paraméter CP/M FCB-re mutat
	call	L0F2D			; második paraméter CP/M FCB fájlnevének kitöltése
	ld	hl,02A3Ah		; HL= FCB1 címe
	ld	de,02A6Ah		; DE= FCB2 címe
	ld	a,00Ch			; funkciókód: fájl megnyitása
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba történt
	ld	de,00080h		; DE= alap diszkátviteli cím
	ld	c,01Ah			; funkciókód: diszkátviteli cím beállítása
	call	0005h			; VT-DOS hívása
	xor	a
	ld	(0003h),a		; UPM IOBYTE nullázása
	ld	c,019h			; funkciókód: implicit meghajtó beolvasása
	call	0005h			; VT-DOS hívása
	ld	(0004h),a		; meghajtósorszám beállítása a TPA terület elején
	ld	de,00000h		; DE= 0000h -> korábbi cím törlése lesz
	ld	c,082h			; funkciókód: ABORT szubrutin definiálása
	call	0005h			; VT-DOS hívása
	ld	hl,(0001h)		; HL= UIOS ugrási tábla WBOOT vektorának címe
	inc	hl
	ld	e,(hl)			; a mutatott JP XXXX utasítás célcíme DE-be
	inc	hl
	ld	d,(hl)
	ld	(0053Bh),de		; cím mentése a memória változóba
	push	hl			; WBOOT vektor címe a verembe
	ld	hl,(0006h)		; HL= TPA terület teteje
	ld	bc,0FFF9h		; BC= -7
	add	hl,bc			; HL a TPA tetõ -7 címre mutat
	ld	de,008CBh		; DE= lefoglalandó memóriaterület nagysága, egyben a másolandó terület vége
	xor	a			; A reg.= 000h  CY=0
	sbc	hl,de			; HL= a lefoglalt terület elejére mutat
	push	hl			; cím mentése
	add	hl,de			; HL ismét a TPA tetõ -7 címre mutat
	ex	de,hl			; DE= a TPA tetõ -7 címre   HL= másolandó memóriaterület vége
	ld	bc,0078Fh		; BC= másolandó bájtok száma
	lddr				; memóriaterület átmásolása címcsökkentéssel
	pop	bc			; BC= a lefoglalt terület elejére mutat
	ld	hl,L035E		; HL= PATH stringek kezdete
	add	hl,bc			; HL= PATH stringek kezdete a lefoglalt területen
	ld	(0003Ch),hl		; cím beírása a TPA elején lévõ változóba
	ld	hl,0045Bh		; HL a fájl betöltési útvonalnevére mutat
	add	hl,bc			; HL a fájl betöltési útvonalnevére mutat a lefoglalt területen
	ld	(0003Eh),hl		; cím beírása a TPA elején lévõ változóba
	ld	hl,003DBh		; HL a parancssorban megadott paraméterekre mutat
	add	hl,bc			; HL a parancssorban megadott paraméterekre mutat a lefoglalt területen
	ld	(00040h),hl		; cím beírása a TPA elején lévõ változóba
	pop	hl			; HL= WBOOT vektor címe
	inc	de			; DE az átmásolt kódrész elejére mutat
	ld	(hl),d			; cím beírása a WBOOT vektor JP XXXX utasításába
	dec	hl
	ld	(hl),e
	dec	hl			; HL további csökkentése
	dec	hl
	dec	hl
	dec	hl			; HL az UIOS tábla legelejére mutat
	ld	sp,hl			; veremmutató beállítása az UIOS tábla elé
	dec	de			; DE az átmásolt kódrész eleje - 2 címre mutat (ide tárolja majd a szövegkonstansok kezdõcímét)
	dec	de
	push	de			; cím a verembe
	dec	de
	dec	a			; A reg.= 0FFh -> a szövegkonstansok táblázatának zárókaraktere
	ld	(de),a
	dec	de
	ld	hl,L0355		; HL a lefoglalt területre másolandó szövegek azonosítóira mutat
L0E8E:	ld	a,(hl)			; másolandó szövegkonstans azonosítója A reg.-be
	push	hl
	call	L0F13			; adott azonosítójú szövegkonstans átmásolása címcsökkentéssel
	pop	hl
	inc	hl			; HL a következõ azonosítóra mutat
	ld	a,(hl)			; azonosító A reg.-be
	or	a
	jr	nz,L0E8E		; ugrás, ha nem a listát záró nulla karakter
	pop	hl			; HL a lefoglalt memória eleje - 2 címre mutat
	ld	(hl),e			; szövegkonstansok kezdõcímének elmentése
	inc	hl
	ld	(hl),d
	ld	bc,00009h
	lddr				; 9 bájt elõre másolása (DE csökkentése 9-el)
	ld	e,008h			; DE az aktuális, vagy ha már nem volt 8 szabad bájt, akkor a megelõzõ 256 bájtos lap 8. bájtjára mutat
	ld	hl,(0006h)		; HL= korábbi TPA tetõ címe (az alsó bájt mindig 006h)
	inc	hl
	inc	hl			; HL xx09h címre mutat (a JP XXXX utasítás felsõ bájtjára)
	ld	c,009h			; BC= másolandó hossz (9 bájt)
	lddr				; korábbi VT-BDOS belépési pont átmásolása
	ld	h,d			; HL az új belépési pontra mutat
	ld	l,006h
	inc	h
	ld	(0006h),hl		; új belépési pont beírása a TPA elején lévõ JP XXXX utasításba
	ld	hl,L0F12		; HL az átmásolandó kódrészlet végére mutat
	ld	bc,L0F12 - L0EC0 + 1	; BC= a kódrészlet hossza
	lddr				; kód átmásolása címcsökkentéssel (már nem a rezidens memóriarészre)
	ld	l,e			; HL= kód kezdõcíme - 1
	ld	h,d
	inc	hl			; HL= kód kezdõcíme
	jp	(hl)			; ugrás a másolt kódrészletre


;
;
;	COM fájl betöltését és elindítását végzõ kódrészlet
;	(közvetlenül a TPA memóriaterület új felsõ határa alá másolva fut)
;	in:  DE - kód kezdõcíme - 1
;	out:  -
;
L0EC0:	ld	a,d			; kód kezdõcímének felsõ bájtja A reg.-be
	cp	0C0h
	jr	c,L0EC8			; ugrás ha a cím kisebb 0C000h -nál
	ld	de,0BFFFh		; DE= a 2. memórialap legfelsõ címe
L0EC8:	ld	hl,02A99h		; HL= FCB2 utolsó bájtjára mutat
	ld	bc,00030h		; BC= egy FCB hossza
	lddr				; FCB3 átmásolása címcsökkentéssel
	ld	l,e			; HL= átmásolt FCB kezdõcíme - 1
	ld	h,d
	ld	sp,hl			; verem elhelyezése az FCB elé
	push	de			; FCB címe a verembe
	dec	d			; DE = DE - 256
	ld	(00046h),de		; DE mentése a TPA elején lévõ fenntartott, nem dokumentált címre
	push	de			; csökkentett cím is a verembe
	ld	hl,02B29h		; HL= FCB5 utolsó bájtjára mutat
	ld	bc,02A2Ah		; BC= a COMMAND.COM fájl hossza
	lddr				; a teljes program átmásolása a rezidens rész elõtti területre
	pop	bc			; BC= másolt program végcíme
	dec	b			; BC= BC - 256 (maximálisan olvasható fájlhossz)
	pop	de			; DE= másolt FCB címe - 1
	inc	de			; DE= másolt FCB címe
	ld	ix,00100h		; IX= program betöltésének címe
	ld	a,00Fh			; olvasás fájlból
	call	0008h			; FISH hívása
	jr	z,L0F0B			; ugrás, ha nem történt hiba
	cp	0ECh			; hibakód vizsgálata
	jr	nz,L0F0D		; ugrás, ha nem .EOF (fájl vége) hiba volt
	ld	a,b			; olvasott bájtszám vizsgálata
	or	c
	jr	z,L0F0D			; ugrás, ha nulla az olvasott hossz
	ld	de,(0001h)		; DE= UIOS ugrási tábla WBOOT vektorának címe
	dec	de
	dec	de
	dec	de
	dec	de			; DE az ugrási tábla elõtti címre mutat
	xor	a			; A reg.= 000h
	ld	b,a			; B = 000h
	ld	l,a			; HL= 0000h
	ld	h,a
	ld	c,0FFh			; C = 0FFh
	push	hl			; program befejezési cím (0000h) a verembe
	jp	0100h			; ugrás a program indítására
;
L0F0B:	ld	a,08Ch			; hibakód: .NORAM - nincs elég memória
L0F0D:	ld	b,a			; B = átadandó hibakód
	ld	c,080h			; funkciókód: befejezés hibakóddal
	jp	0005h			; ugrás a VT-DOS funkció végrehajtására

L0F12	.equ	$ - 1


;
;
;	Adott azonosítójú szövegkonstans átmásolása
;	in:   A - szöveg azonosítója
;	     DE - cél végcíme
;	out: DE - az átmásolt konstans hosszbájtja elõtti címre mutat
;
L0F13:	push	af			; A reg. a verembe
	ex	af,af'
	pop	af
	call	L273C			; adott azonosítószámú szöveg kezdõcímének kikeresése
	xor	a			; A reg.= 000h
	ld	c,a			; BC= 0000h
	ld	b,a
L0F1C:	inc	c			; számláló növelése
	cp	(hl)
	inc	hl			; cím növelése
	jr	nz,L0F1C		; ismétlés a záró nulla karakterig
	dec	hl
	ld	a,c			; hossz érték A reg.-be is
	lddr				; szöveg átmásolása címcsökkentéssel
	ex	af,af'			; A reg.= belépéskori szöveg azonosító
	ld	(de),a			; azonosító tárolása a szöveg elõtt
	dec	de
	ex	af,af'			; A reg.= szöveg hossza
	dec	a
	ld	(de),a			; hossz tárolása az azonosító elõtt
	dec	de			; DE a hosszbájt elé mutat
	ret


;
;
;	Paraméter CP/M FCB fájlnevének kitöltése
;	in:  DE - a kitöltendõ CP/M FCB-re mutat 
;	     HL - a parancssorban adott fájlnév után mutat
;	out: DE - az átmásolt fájlnév után mutat a CP/M FCB-ben
;	     HL - a feldolgozott parancssori útvonalnév után mutat
;
L0F2D:	push	de			; kitöltendõ FCB címe a verembe
	call	L1E6E			; következõ feldolgozható karakter olvasása a parancssorból
	ld	a,(hl)			; karakter A reg.-be
	push	af			; karakter mentése
	ld	c,000h			; C = fájlnév flag (000h -> fájlnév másolása az FCB-be)
	ld	de,02A9Ah		; DE= FCB3 címe
	ld	a,001h			; funkciókód: útvonalnév string elemzése
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	pop	af			
	ld	(hl),a			; elsõ karakter visszaírása az útvonalstringbe
	ld	a,c			; A reg.= záró karakter
	ld	(de),a			; záró karakter visszaírása az útvonalstringbe
	pop	hl			; HL= kitöltendõ FCB címe
	push	de			; útvonalnév végének mentése
	ex	de,hl			; DE= kitöltendõ FCB címe
	ld	hl,02AA1h		; HL az FCB3 meghajtó-számára mutat
	bit	2,b			; útvonalnévelemzés visszatérési jelzõbitjeinek vizsgálata
	ld	bc,0000Ch		; BC= másolandó hossz (meghajtószám + 11 karakteres fájlnév)
	jr	nz,L0F4F		; ugrás, ha van specifikált meghajtónév
	ld	(hl),b			; default meghajtó jelzése FCB3-ban
L0F4F:	ld	d,b			; D= 000h (bug? - DE a belépéskori értékét tartalmazza)
	ldir				; fájlnév átmásolása a CP/M FCB-be
	pop	hl			; HL a feldolgozott parancssori útvonalnév után mutat
	ret


;
;
;	Karakterláncok összehasonlítása
;	in:   B - a parancssori string hossza
;	     DE - a parancssori string kezdõkarakter-1 címre mutat
;	     HL - a tárolt string hosszbájtjára mutat
;	out:  A - 00h ha nem egyeznek meg a stringek  01h ha megegyeznek
;	     BC - megõrzõdik
;	     DE - megõrzõdik
;	     HL - a tárolt karakterlánc utolsó karakterére mutat
;	     CY - CY=1 ha nem egyeznek meg a stringek  CY=0 ha megegyeznek
;	     ZF - ZF=0 és CY=1 -> a tárolt string hosszabb
;
L0F54:	push	bc			; regiszterek mentése
	push	de
	ld	a,b			; A reg.= parancssori string hossza
	ld	b,(hl)			; B= a tárolt karakterlánc hossza
	cp	b
	jr	c,L0F6B			; ugrás, ha a tárolt string hosszabb
	inc	b			; hosszbájt növelése (közben CY=0 marad)
L0F5C:	jr	c,L0F61			; ugrás, ha az eddig vizsgált bájtok egyike nem egyezett meg (ha CY egyszer 1-be került, akkor végig 1 marad)
	sub	(hl)
	add	a,0FFh			; CY=1 ha A reg. tartalma és HL mutatta bájt nem azonos
L0F61:	inc	hl			; HL a következõ tárolt karakterre mutat
	inc	de			; DE a következõ parancssori karakterre mutat
	ld	a,(de)			; A reg.= a következõ parancssori karakter
	call	L0F6E			; angol kisbetû nagybetûvé alakítása
	djnz	L0F5C			; ismétlés az összes karakter feldolgozásáig
	sbc	a,a			; ha CY=1 akkor A reg.= 0FFh egyébként 00h
	inc	a			; A reg.= 00h (CY=1) vagy 01h (CY=0)
L0F6B:	pop	de			; regiszterek helyreállítása
	pop	bc
	ret


;
;
;	Angol kisbetû nagybetûvé alakítása
;	in:   A - ASCII karakterkód
;	out:  A - kisbetûvé alakított karakter ha A < 128
;	     CY - változatlan marad
;
L0F6E:	bit	7,a
	ret	nz
	bit	6,a
	ret	z
	res	5,a
	ret


;
;
;	Adott fájlnévhez tartozó BAT vagy COM állomány keresése
;	(ha van BAT és COM fájl is a megadott névvel, akkor a COM fájlt adja vissza)
;	in:  HL - útvonalnév string eleje
;	out:  A - hibakód
;	     CY - ha nem volt hiba: CY=0 -> COM fájl   CY=1 -> BAT fájl
;	          ha volt hiba: CY=0 -> .NOFIL (a fájl nem található) hiba
;	     ZF - ZF=0 -> hiba történt
;
L0F77:	ld	a,007h			; 1.bit - rejtett fájlok   0.bit - valid
	ld	(02A20h),a		; parancs opciós flag bájtjának beállítása
	push	hl
	exx
	pop	hl			; HL'= útvonalnév string eleje
	scf				; CY=1 -> csak fájl keresés kell
	ex	af,af'			; CY áthelyezése F'-be
	call	L1C96			; parancssorban adott fájl kikeresése
	jr	c,L0F9F			; ugrás, ha hiba történt
L0F86:	ld	e,c			; DE'= FCB2 címe
	ld	d,b
	call	L0FAC			; FCB-ben lévõ fájlnév kiterjesztésének vizsgálata
	jr	c,L0F9A			; ugrás, ha nem COM vagy BAT fájl
	ret	z			; visszatérés, ha COM fájl
	ex	af,af'			; ha BAT fájlt talált, akkor CY=0 mentése
	ld	hl,02A3Ah		; HL'= FCB1 címe
	ld	de,02A9Ah		; DE'= FCB3 címe
	ld	bc,00030h		; BC'= egy FCB hossza
	ldir				; FCB1 átmásolása FCB3-ba
L0F9A:	call	L1D7A			; következõ könyvtárbejegyzés keresése FCB1 alapján
	jr	nc,L0F86		; ugrás, ha nem volt hiba
L0F9F:	jr	z,L0FA5			; ugrás, ha már korábban talált legalább egy fájlt
	cp	0A1h			; hibakód vizsgálata
	scf				; CY=1
	ret	nz			; visszatérés, ha nem .NOFIL (a fájl nem található) hiba volt
L0FA5:	ex	af,af'			; elmentett CY vissza (ha volt BAT, akkor CY=0)
	sbc	a,a			; ha CY=1 akkor A reg.= 0FFh egyébként A reg.= 000h
	and	091h			; hibakód beállítása, ha CY=1 volt: .BADCMD - ismeretlen parancs
	ret	nz			; visszatérés, ha hiba volt
	scf				; CY=1
	ret


;
;
;	FCB-ben lévõ fájlnév kiterjesztésének vizsgálata
;	in:  DE - FCB címe
;	out:  A - 001h -> BAT fájl
;	     DE - az FCB-ben lévõ fájlnév kiterjesztésre mutat
;	     CY - CY=1 -> nem COM vagy BAT fájl
;	     ZF - ZF=0 -> BAT fájl  ZF=1 -> COM fájl
;
L0FAC:	ld	hl,0000Fh		; HL= fájlnév kitejesztés címe az FCB-ben - 1
	add	hl,de
	ex	de,hl			; DE az FCB-ben lévõ fájlnév kiterjesztés - 1 címre mutat
	ld	hl,L0FBE		; HL a "COM" azonosító szöveg kezdete
	ld	b,(hl)			; B = összahasonlítandó hossz
	call	L0F54			; karakterláncok összehasonlítása
	dec	a			; A reg.= 000h ha megegyeznek és CY=0
	call	c,L0F54			; ha nem "COM" akkor a "BAT" kiterjesztés vizsgálata
	inc	de			; DE az FCB-ben lévõ fájlnév kiterjesztésre mutat
	ret

;
;	Futtatható fájlok kiterjesztésének azonosítói
;
L0FBE	.db	003h,"COM"
L0FC2	.db	003h,"BAT"



;
;
;	Parancs-azonosítók karakterláncai és végrehajtási címük
;
L0FC6:	.db	002h,"CD"
	.dw	L10CD
;
	.db	002h,"MD"
	.dw	L114F
;
	.db	002h,"RD"
	.dw	L10F8
;
	.db	003h,"CLS"
	.dw	L14EA
;
	.db	003h,"DEL"
	.dw	L10F9
;
	.db	003h,"DIR"
	.dw	L1251
;
	.db	003h,"ERA"
	.dw	L10F9
;
	.db	003h,"REM"
	.dw	L1614
;
	.db	003h,"REN"
	.dw	L1167
;
	.db	003h,"VAR"
	.dw	L174A
;
	.db	003h,"VER"
	.dw	L179F
;
	.db	003h,"VOL"
	.dw	L13DF
;
	.db	004h,"ATTR"
	.dw	L11C9
;
	.db	004h,"COPY"
	.dw	L1852
;
	.db	004h,"DATE"
	.dw	L14F5
;
	.db	004h,"ECHO"
	.dw	L15AC
;
	.db	004h,"EXIT"
	.dw	L15B0
;
	.db	004h,"HELP"
	.dw	L17FA
;
	.db	004h,"MODE"
	.dw	L15CF
;
	.db	004h,"MOVE"
	.dw	L1164
;
	.db	004h,"PATH"
	.dw	L1646
;
	.db	004h,"SAVE"
	.dw	L1361
;
	.db	004h,"TIME"
	.dw	L1696
;
	.db	004h,"TYPE"
	.dw	L1857
;
	.db	005h,"ATDIR"
	.dw	L11C8
;
	.db	005h,"BASIC"
	.dw	L14BF
;
	.db	005h,"CHDIR"
	.dw	L10CD
;
	.db	005h,"ERASE"
	.dw	L10F9
;
	.db	005h,"MKDIR"
	.dw	L114F
;
	.db	005h,"MVDIR"
	.dw	L1163
;
	.db	005h,"PAUSE"
	.dw	L168A
;
	.db	005h,"RNDIR"
	.dw	L1166
;
	.db	005h,"RMDIR"
	.dw	L10F8
;
	.db	006h,"ASSIGN"
	.dw	L1473
;
	.db	006h,"FORMAT"
	.dw	L1420
;
	.db	006h,"RENAME"
	.dw	L1167
;
	.db	007h,"MAPDISK"
	.dw	L1472
;
L10CC:	.db	000h			; táblázatot záró nulla bájt



;
;-----------------------------------------------------
;	Parancsok megvalósítása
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
;
;	"CD" és "CHDIR" belépési pontja
;
L10CD:	ld	c,001h			; fájlnév az útvonalban maradjon jelzés
	call	L1D39			; útvonalnév elemzése, FCB1 inicializálása
	call	L1C6D			; hátralévõ karakterláncban szöveg keresése
	ret	nz			; visszatérés, ha volt még hasznos szöveg (érvénytelen számú paraméter)
	bit	0,b			; 0. jelzõbit ellenõrzése
	ld	a,002h			; A reg.= könyvtárváltoztatási funkció kódja
	jp	nz,L1D25		; ugrás a FISH funkció végrehajtására (majd vissza a hívóhoz), ha a meghajtó néven kívül más is volt megadva
	ld	b,(ix+007h)		; B= meghajtó sorszám FCB1-bõl
	ld	a,003h			; A reg.= aktuális könyvtár beolvasása funkció kódja
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba történt
	ld	de,L02D8		; DE= "soremelés a konzolon" rutin címe
	push	de			; rutincím a verembe
	call	L0B20			; aktuális útvonalnév string átmásolása a diszk RAM-ból
L10ED:	call	L1F5C			; aktuális meghajtó betûjelének kiírása a konzolra
	ld	a,05Ch			; '\'
	call	L02DF			; karakter kiírása a konzolra
	jp	L1F4D			; ugrás a befejezésre: nullával lezárt karakterlánc kiírása a konzolra


;
;
;	"RD" és "RMDIR" belépési pontja
;
L10F8:	scf				; könyvtáron végrehajtandó mûvelet jelzése
;
;
;	"DEL", "ERA" és "ERASE" belépési pontja
;
L10F9:	call	L1DC9			; parancssorban megadott útvonalnév és az azt követõ opcionális paraméterek feldolgozása
	call	z,L1C6D			; hátralévõ karakterláncban paraméter keresése
	ret	nz			; visszatérés, ha volt még hasznos szöveg (érvénytelen paraméterszám)
	ld	a,(02A20h)		; opcionális paraméterek flagbájtja A reg.-be
	and	0FEh			; 0.bit törlése (csak az érvényességet jelezte)
	ld	(02A20h),a		; visszaírás a változóba
	call	L1C96			; parancssorban adott fájl kikeresése (eredmények a belsõ FCB-kben)
	ret	c			; visszatérés, ha hiba történt
	ld	hl,02A42h		; HL a fájlnévre mutat FCB1-ben
	ld	b,00Bh			; max. 11 karaktert ellenõriz
	ld	a,03Fh			; '?'
L1113:	cp	(hl)
	jr	nz,L1121		; ugrás, ha nem többértelmû a fájlnév adott karaktere
	inc	hl
	djnz	L1113			; ismétlés a max. karakterszámig
L1119:	ld	a,00Eh			; A reg.-ben a "Erase all files (Y/N)? " azonosítója
	call	L1132			; kérdés kiírása a konzolra és az igen/nem választás bekérése
	jr	c,L1119			; ismétlés, ha nem érkezett megfelelõ karakter
	ret	nz			; visszatérés, ha 'N'-t választottak
L1121:	ld	hl,02A3Ah		; HL= FCB1-re mutat
	ld	de,02A6Ah		; DE= FCB2-re mutat
	ld	a,008h			; A reg.= törlés funkciókódja
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	call	nc,L1D7A		; ha nem volt hiba, következõ könyvtárbejegyzés keresése FCB1 alapján
	jr	nc,L1121		; ismétlés, ha van további könyvtárbejegyzés és nem volt lemezes hiba
	ret


;
;
;	Kérdés kiírása a konzolra és az igen/nem választás bekérése
;	in:   A - kérdés szövegének azonosítószáma
;	out:  A - 000h
;	      C - konzolról olvasott karakter
;	     CY - CY=1 nem 'N','n','Y','y' karaktert olvasott a konzolról
;	     ZF - ZF=0 -> 'nem' válasz  ZF=1 -> 'igen' válasz volt
;
L1132:	call	L1F45			; adott azonosítójú szöveg kiíratása
	call	L02C3			; karakter olvasása a konzolról és kiírása a képernyõre soremeléssel
	ld	a,002h			; A reg.= "Nn" azonosítója
	call	L1143			; konzolról olvasott karakter keresése az adott azonosítójú szövegben
	dec	a			; A reg.= 0FFh  -> ZF=0
	ld	a,000h
	ret	nc			; visszatérés, ha 'N' vagy 'n'-t olvasott a konzolról
	ld	a,001h			; A reg.= "Yy" azonosítója
L1143:	call	L273C			; adott azonosítószámú szöveg kezdõcímének kikeresése
L1146:	ld	a,(hl)			; szöveg aktuális karaktere A reg.-be
	or	a
	scf
	ret	z			; visszatérés, ha a lezáró nulla karakter
	inc	hl			; HL a szöveg következõ karakterére mutat
	sub	c			; korábbi karakter összhasonlítása a konzolról olvasottal
	jr	nz,L1146		; ugrás a következõ karakter ellenõrzésére, ha nem egyeznek
	ret


;
;
;	"MD" és "MKDIR" belépési pontja
;
L114F:	call	L1D39			; útvonalnév elemzése, FCB1 inicializálása
	call	L1C62			; hibakód beállítása A reg.-ben, ha nincs megfelelõ útvonalnév megadva
	push	hl
	call	z,L1C6D			; ha megfelelõ az útvonalnév, akkor a hátralévõ karakterláncban szöveg keresése
	pop	hl
	ret	nz			; visszatérés, ha nincs megfelelõ útvonalnév vagy ha a parancssorban további karakterek is voltak
	call	L1DAB			; BC és DE beállítása az FCB adatterületekre
	ld	a,007h			; A reg.-be a FISH funkciókód: könyvtár létrehozása
	jp	L1D25			; ugrás a folytatásra és befejezésre: FISH funkció végrehajtása IX mentésével


;
;
;	"MVDIR" belépési pontja
;
L1163:	scf				; könyvtáron végrehajtandó mûvelet jelzése

;
;
;	"MOVE" belépési pontja
;
L1164:	inc	a			; A= 00h
	.db	006h			; a következõ bájttal: LD B,037h  -> elfedi SCF-t

;
;
;	"RNDIR" belépési pontja
;
L1166:	scf				; könyvtáron végrehajtandó mûvelet jelzése

;
;
;	"REN" és "RENAME" belépési pontja
;
L1167:	call	L1DC9			; parancssorban megadott útvonalnév és az azt követõ opcionális paraméterek feldolgozása
	ret	nz			; visszatérés, ha hibás a megadott parancssor
	push	bc
	push	de
	call	L1C96			; a parancssorban adott fájl kikeresése
	pop	hl			; HL a parancssort záró karakterre mutat
	pop	bc
	ret	c			; visszatérés, ha hiba történt
	ld	(hl),c			; kiindulási fájlnév utáni parancssori karakter visszaírása
	push	hl
	call	L1DB7			; IX beállítása FCB3-ra, FCB3 inicializálása használatlan FCB-nek
	ld	a,(ix-059h)		; A reg.= meghajtó sorszám FCB1-bõl
	ld	(ix+007h),a		; FCB3 meghajtó sorszámának beállítása
	push	de
	exx
	pop	hl			; HL' FCB3-ra mutat
	exx
	pop	hl			; HL a parancssori cél fájlnévre/útvonalnévre mutat
	call	L1E6E			; következõ kiértékelhetõ karakter olvasása a stringbõl
	ld	c,000h			; C= 00h - átnevezés esetére (fájlnév flag FISH_01 funkcióhoz)
	ex	af,af'			; belépéskori jelzõbitek vissza
	jr	nz,L118D		; ugrás, ha átnevezési mûvelet van
	ld	c,001h			; egyébként C= 01h - mozgatás esetére
L118D:	ex	af,af'			; flag-ek mentése ismét
	call	L1D39			; útvonalnév elemzése, FCB3 inicializálása
	call	L1C6D			; hátralévõ karakterláncban paraméter keresése
	ret	nz			; visszatérés, ha volt még hasznos szöveg
	ld	ix,02A3Ah		; IX FCB1-re mutat
	ex	af,af'
	push	af			; belépéskori jelzõbitek a verembe
	ex	af,af'
	pop	af			; belépéskori jelzõbitek az aktív regiszterekbe is
	jr	nz,L11A5		; ugrás, ha átnevezési parancs végrehajtása van
	push	hl
	exx
	pop	hl			; HL' a parancssori cél útvonalnévre mutat
	exx
	jr	L11AD			; ugrás a folytatásra
;
L11A5:	bit	1,b			; útvonalnévelemzés jelzõbitjeinek ellenõrzése
	ld	a,08Eh			; hibakód: .IPARM - érvénytelen paraméter
	call	z,L1C62			; ha nem volt specifikált könyvtárútvonal, akkor hibakód beállítása A reg.-ben, ha nincs megfelelõ útvonalnév megadva
	ret	nz			; visszatérés, ha útvonalnév volt megadva
L11AD:	call	L1DAB			; BC és DE beállítása az FCB adatterületekre
L11B0:	ex	af,af'			; belépéskori jelzõbitek
	ld	l,00Ah			; L= áthelyezés funkciókódja
	jr	z,L11B6			; ugrás, ha mozgatási parancs végrehajtása van
	dec	l			; L= átnevezés funkciókódja
L11B6:	ex	af,af'			; flag-ek vissza
	ld	a,l			; funkciókód A reg.-be
	ex	de,hl			; HL= FCB1 címe
	ld	e,c			; DE= FCB2 címe
	ld	d,b
	exx
	push	hl			; HL' a verembe
	exx
	pop	bc			; BC= átnevezésnél FCB3 címe, mozgatásnál a parancssori cél útvonalnévre mutat
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	call	nc,L1D7A		; ha nincs hiba, következõ könyvtárbejegyzés keresése FCB1 alapján
	jr	nc,L11B0		; ismétlés, ha van még következõ könyvtárbejegyzés
	ret


;
;
;	"ATDIR" belépési pontja
;
L11C8:	scf				; könyvtáron végrehajtandó mûvelet jelzése


;
;
;	"ATTR" belépési pontja
;
L11C9:	ex	af,af'			; CY mentése
	ld	bc,02A22h		; BC= törlendõ attribútumok változójának címe
	xor	a
	ld	(bc),a			; törlendõ attribútumok változójának nullázása
	dec	bc
	ld	(bc),a			; beállítandó attribútumok változójának nullázása
	ld	c,a			; C= 000h
	ex	af,af'
	call	L1D2F			; könyvtár/fájlmód beállítása, útvonalnév elemzése, IX által mutatott FCB inicializálása
	ld	a,b			; útvonalnévelemzés visszatérési jelzõbitjei A reg.-be
	and	005h			; jelzõbitek ellenõrzése: van specifikált meghajtónév és a meghajtónéven kívül más karakterek is vannak
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	z			; visszatérés, ha nincs legalább a meghajtónév megadva
	push	hl			; a parancssorban megadott útvonalnév kezdõcíme a verembe
	ex	de,hl			; HL= útvonalnév zárókarakterének címe
	ld	a,c			; A reg.= záró karakter
	call	L1E3F			; karakter kielemzése
	jr	c,L11E7			; ugrás, ha szóköz vagy TAB karakter
	jr	z,L1231			; ugrás, ha lezáró nulla
	.db	028h			; a következõ bájttal: JR Z,L120B (elfedi INC HL-t)
L11E7:	inc	hl
	call	c,L1E6E			; ha szóköz vagy TAB volt, akkor a következõ feldolgozható karakter olvasása a parancssorból
	jr	z,L1231			; ugrás, ha lezáró nullát talált
	cp	02Fh			; '/'
	jr	nz,L1205		; ugrás, ha nem '/' karakter
	inc	hl
	ld	a,(hl)			; A reg.= a következõ karakter
	call	L0F6E			; angol kisbetû nagybetûvé alakítása
	cp	048h			; összehasonlítás 'H'-val
	ld	a,08Eh			; hibakód: .IPARM - érvénytelen paraméter
	jr	nz,L1231		; ugrás, ha nem 'H' volt a paraméter
	inc	hl			; HL a parancssor következõ karakterére mutat
	ld	a,(02A20h)		; A reg.= opcionális paraméterek flag bájtja
	or	002h			; mûvelet elvégzésének jelzése rejtett fájlokon is
	ld	(02A20h),a		; változó visszaírása
L1205:	call	L1E6E			; következõ feldolgozható karakter olvasása a parancssorból
	jr	z,L1231			; ugrás, ha lezáró nullát talált
	ld	de,02A21h		; változó címe DE-be (beállítandó attribútumok)
	cp	02Bh			; '+'
	jr	z,L1216			; ugrás, ha attribútum beállítás lesz (+)
	cp	02Dh			; '-'
	jr	nz,L1218		; ugrás, ha nem attribútum törlés lesz
	inc	de			; DE átállítása a másik változóra (törlendõ attribútumok)
L1216:	inc	hl
	ld	a,(hl)			; A reg.= a következõ karakter a parancssorból
L1218:	call	L0F6E			; angol kisbetû nagybetûvé alakítása
	cp	052h			; 'R'
	jr	z,L1228			; ugrás, ha a read only attribútumot kell állítani
	cp	048h			; 'H'
	ld	a,08Eh			; hibakód: .IPARM - érvénytelen paraméter
	jr	nz,L1231		; ugrás, ha nem 'R' vagy 'H' volt a paraméter
	ld	a,002h
	.db	0C2h			; a következõ bájtokkal: JP NZ,L013E (elfedi LD A,001h -t)
L1228:	ld	a,001h
	ex	de,hl			; aktuális attribútum változó (beállítás/törlés) címe HL-be
	or	(hl)			; a változtatandó attribútumnak megfelelõ bit beállítása
	ld	(hl),a			; változó visszaírása
	ex	de,hl			; változó címe vissza DE-be
	inc	hl			; HL a parancssor következõ karakterére mutat
	jr	L1205			; ugrás a további paraméterek kiértékelésére
;
L1231:	pop	hl			; HL= a parancssorban megadott útvonalnév kezdõcíme
	ret	nz			; visszatérés, ha hibás volt a parancssor
	call	L1C96			; a parancssorban adott fájl kikeresése
L1236:	ret	c			; visszatérés, ha hiba történt
	ld	hl,02A22h
	ld	a,(hl)			; A reg.= törlendõ attribútumok
	cpl				; bitek invertálása
	and	(ix+043h)		; A reg.= FCB2 attribútum bájtjának maszkolt értéke
	dec	hl			; HL a beállítandó attribútumokra mutat
	or	(hl)			; kívánt bitek beállítása A reg.-ben
	ld	(ix+043h),a		; módosított attribútum bájt visszaírása FCB2-be
	ex	de,hl			; HL= FCB1 címe
	ld	e,c			; DE= FCB2 címe
	ld	d,b
	ld	a,00Bh			; A reg.= attribútumok változtatása funkciókód
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	call	nc,L1D7A		; ha nincs hiba, következõ könyvtárbejegyzés keresése FCB1 alapján
	jr	L1236			; ismétlés a következõ könyvtárbejegyzésre


;
;
;	"DIR" belépési pontja
;
L1251:	call	L1D2F			; könyvtár/fájlmód beállítása, útvonalnév elemzése, IX által mutatott FCB inicializálása
	push	hl
	push	bc
	ld	hl,L135C		; HL= a keresendõ opcionális paraméterek táblázatcíme
	call	L1DDF			; opcionális paraméterek feldolgozása
	call	z,L1C6D			; ha nem volt hiba, akkor a hátralévõ karakterláncban szöveg keresése
	jr	nz,L1274		; ugrás, ha érvénytelen paraméter vagy további ismeretlen karakterek voltak
	ld	hl,L1360		; HL egy nulla hosszúságú stringre mutat
	set	3,(ix+006h)		; FCB1 keresési attribútumában a kötetnév bit beállítása
	call	L13EB			; kötetnév keresése és kiíratása (híváskor A reg. = 000h)
	res	3,(ix+006h)		; FCB1 keresési attribútumában kötetnév bit törlése
	ld	hl,02A1Bh		; HL= flag bájt címe
	set	0,(hl)			; bit beállítása
L1274:	pop	bc
	pop	hl
	ret	nz			; visszatérés, ha érvénytelen a parancssor vagy FISH hiba történt
	exx
	bit	7,c			; opcionális flag bájt ellenõrzése
	jr	nz,L1282		; ugrás, ha "széles" megjelenítés
	ld	a,c			; opcionális flag bájt A reg.-be
	or	010h			; könyvtár-flag
	ld	(02A20h),a		; flag bájt beállítása a változóba
L1282:	ld	c,000h			; flag bájt másolat törlése C'-ben
	exx
	ld	a,006h			; A reg.-ben a "Directory of " szöveg azonosítója
	call	L1F45			; adott azonosítójú szöveg kiíratása
	call	L1C96			; a parancssorban adott fájl kikeresése
	jr	z,L1294			; ugrás, ha nem volt hiba
	cp	0A1h			; .NOFIL hiba ellenõrzése
	ret	nz			; visszatérés, ha másféle hiba történt
	xor	a			; hibakód törlése
	scf				; CY=1
L1294:	ex	af,af'			; hibakód és flag-ek mentése
	call	L02D8			; soremelés a konzolon
	call	z,L02D8			; soremelés a konzolon
	ret	nz			; visszatérés, ha hiba volt (bug?)
	ld	hl,02A22h		; HL= 4 bájtos puffer címe bináris->decimális konverzióhoz
	ld	(hl),a			; puffer nullázása (A reg.= 00h)
	inc	hl			; (itt számolja a könyvtárban lévõ fájlok összesített méretét)
	ld	(hl),a			; puffer nullázása
	inc	hl
	ld	(hl),a			; puffer nullázása
	inc	hl
	ld	(hl),a			; puffer nullázása
	ex	af,af'			; hibakód és flag-ek vissza
L12A7:	jr	c,L1312			; ugrás, ha hiba volt
	call	L1DAB			; BC és DE beállítása az FCB adatterületekre
	call	L1F69			; fájlnév kiírása a konzolra (szóközöket is, mert CY=0)
	ld	hl,02A8Eh		; HL FCB2-ben a fájlméretre (+024h) mutat
	push	hl			; cím mentése
	ld	de,02A22h		; DE= 4 bájtos puffer címe bináris->decimális konverzióhoz
	call	L20E8			; HL mutatta 4-bájtos bináris szám hozzáadása a pufferhez
	pop	de			; DE FCB2-ben a fájlméretre (+024h) mutat
	ld	a,(02A20h)		; A reg.= parancssorban megadott opcionális paraméterek flagbájtja
	and	080h
	jr	nz,L12F9		; ugrás ha "széles" mód (W)
	call	L1FA4			; SPACE kiírása a konzolra
	ld	c,(ix+043h)		; C= FCB2 attribútum bájtja
	bit	0,c			; ZF= "csak olvasható" bit
	ld	a,072h			; A reg.= 'r'
	call	L1F9A			; A reg.-ben lévõ karakter (ZF=0) vagy SPACE (ZF=1) kiírása
	bit	1,c			; ZF= "rejtett fájl" bit
	ld	a,068h			; A reg.= 'h'
	call	L1F9A			; A reg.-ben lévõ karakter (ZF=0) vagy SPACE (ZF=1) kiírása
	bit	4,(ix+043h)		; FCB2 attribútum bájt vizsgálata
	jr	nz,L12E1		; ugrás, ha alkönyvtár
	ld	a,020h			; A reg.= bevezetõ nullák helyett kiírandó karakter (SPACE)
	call	L2091			; DE mutatta 4-bájtos szám kiírása decimális ASCII formátumban a konzolra
	xor	a			; ZF=1
L12E1:	ld	de,L1353		; DE a "<dir>  " szövegre mutat
	call	nz,L1F4D		; ha alkönyvtár, DE mutatta nullával lezárt karakterlánc kiírása a konzolra
	ld	hl,02A8Ah		; HL FCB2-ben a dátumra (+20h) mutat
	call	L2028			; dátum kiírása a konzolra
	ld	hl,02A89h		; HL FCB2-ben az idõ felsõ bájtjára (+1Fh) mutat
	call	L1FE6			; idõ kiírása a konzolra (óra:perc)
	call	L02D8			; soremelés a konzolon
	ret	nz			; visszatérés, ha hiba volt (bug?)
	jr	L130D			; ugrás, a folytatáshoz
;
L12F9:	exx				; "széles" mód (W)
	inc	c			; az adott sorba kiírt bejegyzések számának növelése
	ld	a,c
	sub	004h			; 4 fájlnév lehet egy sorban
	jr	nz,L1304		; ugrás, ha még nem érte el a max. értéket
	ld	c,a			; C'= 00h
	call	L02D8			; soremelés a konzolon
L1304:	exx
	jr	z,L130D			; ugrás, ha nem volt hiba
	call	L1F9D			; 3 szóköz karakter kiírása
	call	L1FA4			; +1 szóköz
L130D:	call	L1D7A			; következõ könyvtárbejegyzés keresése FCB1 alapján
	jr	L12A7			; ismétlés a következõ bejegyzés feldolgozásával
;
L1312:	ret	nz			; visszatérés, ha hiba volt
	exx
	or	c			; C ellenõrzése (A reg.= 00h volt)
	call	nz,L02D8		; soremelés, ha volt kiírás az adott sorban ("széles" mód)
	ret	nz			; visszatérés, ha hiba történt
	call	L1FA4			; egy szóköz kiírása
	ld	hl,02A22h		; HL= 4 bájtos szám puffer címe
	call	L1FA8			; elfoglalt lemezterület kiírása a konzolra
	ld	a,00Bh			; A reg.-ben a " in " szöveg azonosítója
	call	L1F45			; adott azonosítójú szöveg kiíratása
	ld	hl,(02A1Eh)		; HL= a könyvtárban talált fájlok száma
	ld	a,00Ch			; A reg.-ben a " file" szöveg azonosítója
	call	L1FBB			; HL-ben adott szám kiírása a megadott szöveg kiséretében
	call	L1F9D			; 3 szóköz karakter kiírása
	ld	b,(ix+007h)		; B= meghajtó sorszám FCB1-bõl
	ld	a,015h			; A reg.= lemezfoglaltsági információk beolvasása funkciókód
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba volt
	.db	03Eh			; a következõ bájttal: LD A,029h -> elfedi ADD HL,HL-t
L133C:	add	hl,hl			; HL (szabad klaszterek száma) szorzása a klaszterenkénti szektorszámmal
	srl	b			; B jobbra léptetése 1-el (klaszterenkénti szektorszám)
	jr	nz,L133C		; ugrás, ha nem nulla
	srl	h			; HL osztása 2-vel -> szabad szektorok száma
	rr	l
	call	L2084			; 16 bites bináris szám kiírása decimális ASCII formátumban a konzolra
	call	L1FE1			; 'K' karakter kiírása
	ld	a,00Dh			; A reg.-ben a " free" szöveg azonosítója
	call	L1F45			; adott azonosítójú szöveg kiíratása
	jp	L02D8			; soremelés a konzolon, majd visszatérés


;
;
;	Alkönyvtárt megjelölõ szöveg
;
L1353:	.db	" <dir>  ",000h


;
;
;	DIR parancs opcionális paramétereinek táblázata
;
L135C:	.db	'W',080h		; /W -> "széles" megjelenítés
L135E:	.db	'H',002h		; /H -> mûveletek engedélyezése rejtett fájlokon is
L1360:	.db	000h


;
;
;	"SAVE" belépési pontja
;
L1361:	jr	z,L1383			; ?
	call	L1E74			; 8 bites szám beolvasása HL mutatta stringbõl
	ld	a,(hl)			; utolsó karakter A reg.-be
	ex	de,hl			; karakter címének mentése DE-be
	ld	h,c			; HL= beolvasott érték * 256
	ld	l,000h
	call	L0F6E			; A reg.-ben lévõ angol kisbetû nagybetûvé alakítása
	cp	04Bh			; 'K'
	jr	nz,L1379		; ugrás, ha nem kB-ban van megadva a mentendõ terület nagysága
	add	hl,hl			; HL= beolvasott érték * 512
L1373:	ld	a,08Fh			; hibakód: .BADNO - érvénytelen szám
	ret	c			; visszatérés, ha HL-bõl túlcsordulás volt
	add	hl,hl			; HL= beolvasott érték * 1024
	ret	c			; visszatérés, ha HL-bõl túlcsordulás volt
	inc	de			; DE az utolsó feldolgozott parancssori karakter után mutat
L1379:	push	hl			; mentendõ bájtszám a verembe
	exx
	pop	hl			; HL'= mentendõ terület nagysága
	exx
	ex	de,hl			; HL a még nem feldolgozott parancssori karakterekre mutat
	call	L1E1E			; az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
	jr	c,L1373			; ugrás, ha nem talált ilyen karaktert
L1383:	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	z			; visszatérés, ha vége a parancssornak
	ld	c,000h			; C=0 -> fájlnév másolása az FCB-be
	ld	de,02A3Ah		; DE= FCB1 címe
	call	L1D39			; útvonalnév elemzése, FCB1 inicializálása
	call	L1C6D			; hátralévõ karakterláncban paraméter keresése
	ret	nz			; visszatérés, ha volt még hasznos szöveg
	call	L1DAB			; BC és DE beállítása az FCB adatterületekre
	ld	a,006h			; funkciókód: fájl létrehozása
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba történt
	ex	de,hl			; HL= FCB1 címe
	ld	e,c			; DE= FCB2 címe
	ld	d,b
	ld	a,00Ch			; funkciókód: fájl megnyitása
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	jr	nz,L13D4		; ugrás, ha hiba történt
	exx
	ld	bc,02A2Ah		; BC'= írandó bájtok száma
	or	a			; CY= 0
	sbc	hl,bc			; mentendõ terület nagyságának csökkentése BC'-vel
	jr	nc,L13B4		; ugrás, ha nem volt alulcsordulás
	add	hl,bc			; HL' helyreállítása
	ld	c,l			; teljes terület nagysága BC'-be (írandó bájtok száma)
	ld	b,h
	ld	hl,00000h		; hátralévõ bájtok számának nullázása
L13B4:	ld	ix,(02A27h)		; IX= mentendõ memóriaterület kezdõcíme
	ld	de,02A6Ah		; DE'= FCB2 címe (megnyitott FCB)
	ld	a,010h			; funkciókód: írás fájlba
	push	hl			; hátralévõ bájtok száma a verembe
	call	0008h			; FISH hívása
	pop	bc			; BC'= hátralévõ bájtok száma
	jr	nz,L13D4		; ugrás, ha hiba történt
	ld	ix,02B2Ah		; IX= mentendõ memóriaterület kezdõcíme
	ld	a,010h			; funkciókód: írás fájlba
	call	0008h			; FISH hívása
	jr	nz,L13D4		; ugrás, ha hiba történt
	ld	a,00Dh			; funkciókód: fájl lezárása
	jp	L1D25			; FISH funkció végrehajtása IX mentésével, majd visszatérés
;
L13D4:	push	af			; hibakód mentése
	ld	hl,02A3Ah		; HL= FCB1 címe
	ld	a,008h			; funkciókód: fájl törlése
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	pop	af			; hibakód helyreállítása
	ret


;
;
;	"VOL" belépési pontja
;
L13DF:	set	3,(ix+006h)		; FCB1 keresési attribútumában kötetnév bit beállítása
	call	L1D39			; útvonalnév elemzése, FCB1 inicializálása
	call	L1C6D			; hátralévõ karakterláncban paraméter keresése
	ret	nz			; visszatérés, ha volt még hasznos szöveg
	ld	a,b			; A reg.= útvonalnévelemzés visszatérési jelzõbitjei (0.bit a lényeg)

;
;
;	Kötetnév keresése és kiíratása, vagy létrehozása
;	in:   A - funkcióválasztás  0.bit =1 -> kötetnév létrehozása   =0 -> kötetnév kiíratása
;	out:  A - hibakód
;
L13EB:	call	L1DAB			; BC és DE beállítása az FCB adatterületekre
	and	001h			; A reg. belépéskori értékének ellenõrzése
	ld	a,006h			; funkciókód: fájl létrehozása
	jp	nz,L1D25		; ugrás a FISH funkció végrehajtására, ha A reg. 0. bitje belépéskor 1 volt
	ld	a,004h			; funkciókód: elsõ keresése
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	cp	0A1h			; .NOFIL hiba ellenõrzése
	jr	z,L1400			; ugrás, ha a fájl nem található
	or	a
	ret	nz			; visszatérés, ha bármilyen más hiba történt
L1400:	ex	af,af'			; hibakód mentése
	ld	a,007h			; A reg.-ben a "Volume in drive " szöveg azonosítója
	call	L1F45			; adott azonosítójú szöveg kiíratása
	call	L1F5C			; aktuális meghajtó betûjelének kiírása a konzolra
	ex	af,af'			; korábbi hibakód vissza
	or	a
	ld	a,009h			; A reg.-ben a " has no name" szöveg azonosítója
	jp	nz,L1F3F		; ha nem találta meg a kötetazonosítót, ugrás a befejezésre: szöveg kiírása soremeléssel
	ld	a,008h			; A reg.-ben a " is " szöveg azonosítója
	call	L1F45			; adott azonosítójú szöveg kiíratása
	ld	hl,02A7Dh		; HL FCB2-ben a kötetnév utáni bájtra mutat
	ld	(hl),000h		; lezáró nulla karakter elhelyezése
	ld	de,02A72h		; DE a FCB2-ben a kötetnév elejére mutat
	jp	L1F56			; nullával lezárt karakterlánc kiírása a konzolra soremeléssel, majd vissza a hívóhoz


;
;
;	"FORMAT" belépési pontja
;
L1420:	set	3,(ix+006h)		; FCB1 keresési attribútumában kötetnév bit beállítása
	call	L1D39			; útvonalnév elemzése, IX által mutatott FCB inicializálása
	push	bc
	ld	hl,L146B		; HL= a keresendõ opcionális paraméterek táblázatcíme
	call	L1DDF			; opcionális paraméterek feldolgozása
	call	z,L1C6D			; ha nem volt hiba, akkor a hátralévõ karakterláncban szöveg keresése
	jr	nz,L145F		; ugrás, ha érvénytelen paraméter vagy további ismeretlen karakterek voltak
	exx
	ld	a,c			; opciós flag bájt másolata A reg.-be
	or	a			; CY=0
	rra				; flag-ek jobbra léptetése
	xor	0F9h			; adott bitek negálása: 0F9h = 1111 1001
	ld	b,a			; eredmény B'-be (formázáshoz szükséges hordozóbájt)
	exx
L143B:	ld	a,00Fh			; A reg.-be a szövegazonosító: "Destroy data on "
	call	L1F45			; adott azonosítójú szöveg kiíratása
	ld	a,(ix+007h)		; A reg.= meghajtó sorszám FCB1-bõl (fölösleges utasítás, bug?)
	call	L1F5C			; aktuális meghajtó betûjelének kiírása a konzolra
	ld	a,010h			; A reg.-be a szövegazonosító: " (Y/N)? "
	call	L1132			; kérdés kiírása a konzolra és az igen/nem választás bekérése
	jr	c,L143B			; ismétlés, ha nem érkezett megfelelõ karakter
	jr	nz,L145F		; ugrás, ha 'N'-t választottak
	exx
	ld	a,b			; elõkészített hordozóbájt A reg.-be
	exx
	ld	b,a			; hordozóbájt B-be
	ld	a,(ix+007h)
	ld	c,a			; C = meghajtó sorszám FCB1-bõl
	ld	de,02B2Ah		; DE= lemezes pufferterület kezdõcíme
	ld	a,017h			; funkciókód: lemez formattálása
	call	L1D25			; FISH funkció végrehajtása IX mentésével
L145F:	pop	bc
	ret	nz
	ld	a,b			; A reg.= útvonalnévelemzés visszatérési jelzõbitjei
	and	001h			; 0. bit vizsgálata
	ret	z			; visszatérés, ha a meghajtónéven kívül nem volt más megadva
	ld	hl,L1471		; HL egy nulla hosszúságú útvonalnév-stringre mutat
	jp	L13EB			; ugrás a kötetnév létrehozására, majd vissza a hívóhoz


;
;
;	FORMAT parancs opcionális paramétereinek táblázata
;
L146B:	.db	'1',002h
	.db	'H',008h
	.db	'8',004h
L1471:	.db	000h


;
;
;	"MAPDISK" belépési pontja
;
L1472:	scf				; CY=1 -> MAPDISK mûvelet jelzése


;
;
;	"ASSIGN" belépési pontja
;
L1473:	ex	af,af'			; CY mentése F'-be
	ld	bc,00000h		; átirányítandó és cél meghajtók sorszámának nullázása
	push	bc			; meghajtósorszámok a verembe
	ld	a,(hl)			; parancssor aktuális karakterének vizsgálata
	or	a
	jr	z,L149A			; ugrás, ha lezáró nulla bájt
	call	L14A9			; parancssorban megadott meghajtóazonosító kiolvasása
	pop	de
	jr	c,L1497			; ugrás, ha hibásan megadott meghajtóazonosító volt
	ld	d,a			; D = átirányítandó meghajtó sorszáma
	push	de			; sorszám a verembe
	call	L1E6E			; következõ feldolgozható karakter olvasása a parancssorból
	jr	z,L149A			; ugrás, ha elérte a záró nulla karaktert
	call	L14A9			; parancssorban megadott meghajtóazonosító kiolvasása
	pop	de
	jr	c,L1497			; ugrás, ha hibásan megadott meghajtóazonosító volt
	ld	e,a			; E = cél meghajtó sorszáma
	push	de			; meghajtósorszámok a verembe
	call	L1C6D			; hátralévõ karakterláncban szöveg keresése
	pop	bc			; BC= meghajtósorszámok
	jr	z,L149B			; ugrás, ha nem voltak további paraméterek
L1497:	ld	a,08Eh			; hibakód: .IPARM - érvénytelen paraméter
	ret
;
L149A:	pop	bc			; BC= meghajtósorszámok
L149B:	ex	af,af'			; belépéskori flag-ek vissza
	jr	nc,L14A3		; ugrás, ha ASSIGN mûvelet kell
	inc	c			; cél meghajtósorszám vizsgálata
	dec	c
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	z			; visszatérés, ha nem volt megadva cél meghajtó
L14A3:	sbc	a,a			; A reg.= 00h ha ASSIGN kell  vagy 0FFh ha MAPDISK kell
	add	a,019h			; funkciókód: 19h - ASSIGN vagy 18h - MAPDISK
	jp	L1D25			; ugrás a folytatásra és befejezésre: FISH funkció végrehajtása IX mentésével


;
;
;	Parancssorban megadott meghajtóazonosító kiolvasása
;	in:  HL - a parancssori karakterláncra mutat
;	out:  A - a talált meghajtó-betûjelnek megfelelõ meghajtósorszám (A->1  B->2 stb.)
;	     HL - a feldolgozott meghajtóazonosító utáni karakterre mutat
;	     CY - CY=1 -> hibás meghajtóazonosító
;
L14A9:	inc	hl			; HL a következõ parancssori karakterre mutat
	ld	a,(hl)			; következõ karakter A reg.-be
	cp	03Ah			; ':'
	scf				; CY=1
	ret	nz			; visszatérés, ha nem ':' következett
	dec	hl			; HL az elõzõ karakterre mutat
	ld	a,(hl)			; elsõ karakter A reg.-be
	inc	hl
	inc	hl			; HL a ':' utáni karakterre mutat
	call	L0F6E			; A reg.-ben lévõ angol kisbetû nagybetûvé alakítása
	cp	05Bh			; 'Z' + 1 érték
	ccf
	ret	c			; visszatérés, ha a meghajtó betûjele nagyobb 'Z'-nél
	sub	041h			; betûjelbõl meghajtósorszám készítése (A->0  B->1 stb.)
	ret	c			; visszatérés, ha a meghajtó betûjele kisebb volt 'A'-nál
	inc	a			; meghajtósorszám növelése (A->1  B->2 stb.)
	ret


;
;
;	"BASIC" belépési pontja
;
L14BF:	call	L1E6E			; következõ feldolgozható karakter olvasása a parancssorból
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	nz			; visszatérés, ha nem a parancssor záró nulla karakterét érte el
	di
	ld	a,0F0h			; U0,U1,U2,EXT/IOMEM lapozás
	out	(002h),a		; memórialapozás beállítása
	xor	a
	ld	(0DFF2h),a		; DOSCART változó nullázása
	ld	(0D020h),a		; BOOT_DRV változó nullázása
	ld	a,0B0h			; U0,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	hl,L14E3		; HL az átkapcsolást végzõ átmásolandó kódrészletre mutat
	ld	de,0C000h		; DE a célterületre mutat (U3 RAM elsõ bájtja)
	ld	bc,00007h		; BC= a másolandó kód hossza
	ldir				; kód átmásolása
	jp	0C000h			; ugrás az átmásolt kódra az U3 RAM-ba

;
;	Átmásolt kódrészlet a BASIC-be váltáshoz
;
L14E3:	ld	a,0A0h			; SYS,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	jp	0000h			; ugrás a rendszerindítási címre


;
;
;	"CLS" belépési pontja
;
L14EA:	call	L1E6E			; következõ feldolgozható karakter olvasása a parancssorból
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	nz			; visszatérés, ha nem a parancssor záró nulla karakterét érte el
	ld	a,00Ch			; A reg.= képernyõtörlés vezérlõkarakterkódja
	jp	L02DF			; ugrás a befejezésre: karakter kiírása a konzolra


;
;
;	"DATE" belépési pontja
;
L14F5:	and	(hl)			; aktuális parancssori karakter ellenõrzése
	jr	nz,L153F		; ugrás, ha a parancssorban vannak további karakterek
	ld	a,01Bh			; A reg.= aktuális dátum beolvasása
	call	0008h			; FISH hívása
	ret	nz			; visszatérés, ha hiba volt
	push	hl			; kiolvasott értékek elmentése
	push	de
	push	bc
	ld	a,012h			; A reg.= "Current date is " azonosítója
	call	L1F45			; adott azonosítójú szöveg kiíratása
	pop	bc			; C= nap a héten belül
	ld	b,000h
	ld	hl,L15A5		; HL= napok azonosítójának táblázatcíme
	add	hl,bc			; a héten belüli nap hozzáadása HL-hez
	ld	a,(hl)			; hét napjának megfelelõ azonosító A reg.-be
	call	L1F45			; adott azonosítójú szöveg kiíratása
	pop	de			; kiolvasott dátum értékek a verembõl
	pop	hl
	ld	bc,0F844h		; BC= -1980
	add	hl,bc			; HL= relatív évszám (1980-hoz képest)
	ld	a,d			; A reg.= hónap
	add	a,a			; A reg. balra léptetése 5-el
	add	a,a
	add	a,a
	add	a,a
	add	a,a
	rl	l			; relatív év 1-el balra léptetve, CY belép a 0. bitre
	or	e			; A reg.= 7..5.bit: hónap  4..0.bit: nap
	ld	d,l			; D= 7..1.bit: eltolt relatív év  0.bit: hónap felsõ bit
	ld	hl,02A23h		; HL= 4 bájtos puffer második bájtjának címe
	ld	(hl),d			; alsó szó felsõ bájtjába az év és hónap felsõ bit
	dec	hl
	ld	(hl),a			; alsó szó alsó bájtjába hónap alsó bitek és nap, HL a puffer elejére mutat
	call	L2028			; dátum kiírása az outputra
	call	L02D8			; soremelés kiírása
L152D:	ld	a,01Ah			; A reg.= "Enter new date: " azonosítója
	call	L1F45			; adott azonosítójú szöveg kiíratása
	call	L211B			; sor beolvasása a konzolról
	jr	z,L153A			; ugrás, ha nem volt hiba (bug? - a konzol output funkció állítja be AF-t)
	cp	0ECh			; .EOF (End of file) hiba ellenõrzése
	ret	nz			; visszatérés, ha nem .EOF hiba
L153A:	inc	hl			; HL a beolvasott sor elsõ karakterére mutat
	call	L1E6E			; egy feldolgozható karakter olvasása a sorból
	ret	z			; visszatérés, ha vége a beolvasott sornak
L153F:	exx
	ld	a,01Bh			; A reg.= aktuális dátum beolvasása
	call	0008h			; FISH hívása
	ret	nz			; visszatérés, ha hiba volt
	exx
	call	L1EE3			; adatbájt kiolvasása a diszk RAM megadott címérõl
;
	.dw	0D01Fh			; DTFORM változó
;
	add	a,a
	add	a,a
	jr	nz,L1552		; ugrás, ha nem 0 (nem a default angol dátum sorrend kell)
	ld	a,06Ch			; angol dátumformátum (ld. pdf 118. oldal)
L1552:	ld	b,003h			; B = ciklusszámláló (bug? - felülíródik az L1E74 rutinban)
	push	af
	jr	L155E
;
L1557:	push	bc
	call	L1E1F			; elsõ hasznos (nem SPACE vagy TAB) karakter beolvasása
	pop	bc
	jr	c,L159C			; ugrás, ha elérte az szöveg végét vagy nem speciális karakter volt az elsõ karakter
L155E:	call	L1E74			; kétjegyû szám beolvasása HL mutatta stringbõl
	push	af			; hibakód a verembe
	ld	a,c			; beolvasott szám A reg.-be
	exx
	pop	bc			; B'= hibakód
	ld	c,a			; C'= beolvasott szám
	pop	af			; A reg.= formátum kód
	rlca				; forgatás 2-vel balra
	rlca
	push	af			; elforgatott kód mentése
	inc	b
	dec	b
	jr	nz,L158A		; ugrás, ha sikertelen volt a számbeolvasás
	and	003h
	jr	z,L158A			; ugrás, ha az adott pozícióban a formátum 0
	dec	a
	jr	z,L1589			; ugrás, ha az adott pozíció a nap
	dec	a
	jr	z,L1587			; ugrás, ha az adott pozíció a hónap
	ld	a,c
	sub	050h			; A reg.= beolvasott szám - 80
	jr	nc,L157F		; ugrás, ha nincs alulcsordulás
	add	a,064h			; A reg.= beolvasott szám - 80 + 100
L157F:	ld	c,a			; C'= relatív év
	ld	b,000h
	ld	hl,007BCh		; HL'= 1980
	add	hl,bc			; HL'= abszolút év (>=1980)
	ld	c,d			; C'= FISH-tõl lekérdezett vagy korábban már beállított hónap
L1587:	ld	d,c			; hónap beállítása
	.db	00Eh			; a következõ bájttal: LD C,059h -> elfedi LD E,C -t
L1589:	ld	e,c			; nap beállítása
L158A:	exx
	djnz	L1557			; ismétlés 3-szor (?)
	call	L1E6E			; következõ kiértékelhetõ karakter olvasása a sorból
	jr	nz,L159C		; ugrás, ha van még hátra hasznos karakter
	pop	af			; verem kitakarítása
	exx
	ld	a,01Ch			; A reg.= aktuális dátum beállítása
	call	0008h			; FISH hívása
	ret	z			; visszatérés, ha nem volt hiba
	jr	L159F			; ugrás a folytatásra
;
L159C:	pop	af			; verem kitakarítása
	ld	a,097h			; hibakód: .IDATE - érvénytelen dátum
L159F:	call	L20F5			; hibaüzenet kiírása a konzolra
	jp	L152D			; ugrás a dátum ismételt bekérésére


;
;
;	Hét napjainak megfelelõ azonosítók táblázata
;
L15A5:	.db	013h, 014h, 015h, 016h, 017h, 018h, 019h


;
;
;	"ECHO" belépési pontja
;
L15AC:	ex	de,hl			; aktuális parancssori karakterpozíció DE-be
	jp	L1F56			; nullával lezárt karakterlánc kiírása a konzolra soremeléssel, majd befejezés


;
;
;	"EXIT" belépési pontja
;
L15B0:	and	(hl)			; aktuális parancssori karakter vizsgálata
	jr	z,L15BF			; ugrás, ha az a záró nulla karakter
	call	L1E74			; 8 bites szám beolvasása HL mutatta stringbõl
	call	z,L1E9F			; ha nem volt hiba, akkor további nem speciális karakterek keresése a parancssorban hibakód beállítással
	ret	nz			; visszatérés, ha hibás volt a parancssor
	or	(hl)			; utolsó karakter vizsgálata
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	nz			; visszatérés, ha nem a parancssor végére jutott
	ld	a,c			; beolvasott 8 bites érték A reg.-be
L15BF:	push	af			; a paraméterként megadott hibakód a verembe (vagy 00h, ha nem volt megadva)
	ld	de,00000h		; DE=0 -> ABORT szubrutin törlése lesz
	ld	c,082h			; funkciókód: ABORT szubrutin definiálása
	call	0005h			; VT-DOS hívása
	pop	bc			; visszaadandó hibakód B-be
	ret	nz			; visszatérés, ha hiba történt (bug? - mindig hiba nélkül tér vissza)
	ld	c,080h			; funkciókód: befejezés hibakóddal (hibakód B-ben)
	jp	0005h			; ugrás a VT-DOS hívásra


;
;
;	"MODE" belépési pontja
;
L15CF:	and	(hl)			; aktuális parancssori karakter vizsgálata
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	z			; visszatérés, ha vége a parancssornak
	call	L1E97			; HL mutatta karakter decimális számjeggyé konvertálása
	jr	c,L1616			; ugrás, ha nem számjegy volt a karakter
	call	L1E74			; 8 bites szám beolvasása HL mutatta stringbõl
	ret	nz			; visszatérés, ha hibás volt a parancssori szám
	ld	e,c			; beolvasott 8 bites érték E-be
	call	L1E1E			; az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
	ld	a,08Eh			; hibakód: .IPARM - érvénytelen paraméter
	ld	c,000h			; C = a második paraméterkénr megadott szám alapértéke
	jr	z,L15F1			; ugrás, ha a parancssor végére ért
	ret	c			; visszatérés, ha már a számot követõ karakter nem speciális karakter volt
	call	L1E74			; 8 bites szám beolvasása HL mutatta stringbõl
	ret	nz			; visszatérés, ha hibás volt a parancssori szám
	call	L1E6E			; következõ kiértékelhetõ karakter olvasása a sorból
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	nz			; visszatérés, ha van még hátra hasznos karakter
L15F1:	ld	a,e			; A reg.= a parancssorban elsõként megadott számérték
	ld	e,c			; E = a parancssorban másodikként megadott számérték
	ld	hl,L163D		; HL= táblázat címe
	ld	bc,00009h		; BC= 9 elemet fog végignézni
	cpir				; az elsõként megadott szám (átviteli sebesség) megkeresése a táblázatban
	ld	a,08Eh			; hibakód: .IPARM - érvénytelen paraméter
	ret	nz			; visszatérés, ha nincs a megadott érték a táblázatban
	ld	a,c			; A reg.= a táblázat megfelelõ elemének indexe (vagyis 8 - index)
	call	L1ECA			; adatbájt beírása a diszk RAM megadott címére
;
	.dw	0D017h			; BAUD változó beállítása
;
	ld	a,e			; másodikként megadott érték (formátum) A reg.-be
	or	a
	jr	z,L160D			; ugrás, ha nem volt megadva
	call	L1ECA			; adatbájt beírása a diszk RAM megadott címére
;
	.dw	0D016h			; FORM változó beállítása
;
L160D:	ld	a,0FFh
	call	L1ECA			; adatbájt beírása a diszk RAM megadott címére
;
	.dw	0D015h			; SER_OK változó beállítása 0FFh -> változtak a beállítások
;

;
;
;	"REM" belépési pontja (egyben "MODE" befejezése is, ha a soros porti paraméterek beállítása volt)
;
L1614:	xor	a			; hibakód törlése
	ret


;
;
;	"MODE" parancs folytatása nyomtató átirányítás esetén
;
L1616:	scf				; CY=1 -> 1. paraméter kikeresése (output)
	call	L1EF1			; parancssorban adott periféra-azonosító keresése és a megfelelõ paraméter visszaadása
	ld	c,a			; paraméter C-be
	ld	a,08Eh			; hibakód: .IPARM - érvénytelen paraméter
	ret	nz			; visszatérés, ha a kiolvasott paraméter 7.bitje 1 volt (ilyen nincs - bug?)
	push	bc			; kiolvasott paraméter mentése
	call	L1E1E			; az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
	pop	bc			; mentett paraméter vissza
	ld	a,08Eh			; hibakód: .IPARM - érvénytelen paraméter
	ret	c			; visszatérés, ha már az elsõ karakter nem speciális karakter volt
	call	L1E6E			; következõ kiértékelhetõ karakter olvasása a sorból
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	nz			; visszatérés, ha van még hátra hasznos karakter
	ld	a,c			; kiolvasott paraméter A reg.-be
	cp	005h
	jr	z,L1637			; ugrás, ha nyomtató (PRN) kimenet
	cp	004h			; soros porti (AUX) kimenet?
	ld	a,087h			; hibakód: .IDEV - érvénytelen eszközhasználat
	ret	nz			; visszatérés, ha nem is soros porti kimenet
	scf				; CY=1
L1637:	sbc	a,a			; nyomtató esetén A reg.= 000h, soros portnál A reg.= 0FFh
	ld	(00042h),a		; UPM listázó funkció (párhuzamos nyomtató) output átirányítás beállítása
	xor	a			; hibakód törlése
	ret


;
;	Átviteli sebesség-kódok táblázata (9 bájt)
;
L163D:	.db	192			; 19200 baud
	.db	96			;  9600 baud
	.db	48			;  4800 baud
	.db	24			;  2400 baud
	.db	12			;  1200 baud
	.db	60			;   600 baud
	.db	30			;   300 baud
	.db	15			;   150 baud
	.db	11			;   110 baud


;
;
;	"PATH" belépési pontja
;
L1646:	ld	de,L035E		; DE a PATH tárolására szolgáló pufferterületre mutat
	ld	a,(hl)			; aktuális parancssori karakter A reg.-be
	or	a
	jr	nz,L1663		; ugrás, ha lehetnek paraméterek megadva
L164D:	ld	a,(de)			; A reg.= PATH string aktuális karaktere
	cp	020h			; karakter vizsgálata
	jp	z,L02D8			; ha a végsõ szóköz karakter, akkor soremelés a konzolon és vissza a hívóhoz
	or	a
	jr	nz,L165D		; ugrás, ha nem részstringet záró nulla karakter
	ld	a,03Bh			; A reg.= ';'
	call	L02DF			; karakter kiírása a konzolra
	ld	a,020h			; A reg.= szóköz
L165D:	call	L02DF			; karakter kiírása a konzolra
	inc	de			; DE a PATH következõ karakterére mutat
	jr	L164D			; PATH kiírásának folytatása
;
L1663:	push	de			; PATH aktuális címe a verembe
	ld	c,001h			; C =1 -> fájlnév az útvonalban maradjon
	ld	de,02A3Ah		; DE= FCB1 címe
	ld	a,001h			; funkciókód: útvonalnév-string elemzése
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	pop	de			; PATH címe vissza DE-be
L166F:	ld	a,(hl)			; útvonalstring aktuális karaktere A reg.-be
	ld	(de),a			; karakter átmásolása a PATH-ba
	inc	hl			; mutatók növelése
	inc	de
	or	a			; átmásolt karakter vizsgálata
	jr	nz,L166F		; ugrás a következõ karakter másolására, ha nem lezáró nulla volt
	dec	hl			; HL a lezáró nullára mutat a parancssorban
	ld	(hl),c			; eredeti zárókarakter visszaírása
	call	L1E1E			; az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
	ld	a,020h			; A reg.= szóköz
	jr	c,L1684			; ugrás, ha már az elsõ karakter nem speciális karakter volt
	jr	nz,L1663		; ugrás a következõ részstring átmásolására, ha még nem ért a parancssor végére
	ld	(de),a			; PATH stringet lezáró szóköz karakter elhelyezése
	xor	a			; hibakód törlése
	ret
;
L1684:	ld	(L035E),a		; záró szóköz beírása a PATH legelsõ karakterére (nincs PATH)
	ld	a,089h			; hibakód: .IPSTR - érvénytelen útvonalstring
	ret


;
;
;	"PAUSE" belépési pontja
;
L168A:	call	L15AC			; parancssorban megadott string kiírása az "ECHO" meghívásával
	ret	nz			; visszatérés, ha hiba történt
	ld	a,011h			; A reg.-ben az azonosító: "Press RETURN to continue... "
	call	L1F45			; adott azonosítójú szöveg kiíratása
	jp	L211B			; sor beolvasása a konzolról, majd befejezés (ez így bugos, mert nem csak RETURN-t lehet beírni)


;
;
;	"TIME" belépési pontja
;
L1696:	and	(hl)			; aktuális parancssori karakter ellenõrzése
	jr	nz,L16CD		; ugrás, ha a parancssorban vannak további karakterek
	ld	a,01Dh			; funkciókód: aktuális idõ beolvasása
	call	0008h			; FISH hívása
	ret	nz			; visszatérés, ha hiba volt
	ld	a,01Bh			; A reg.-ben az azonosító: "Current time is "
	call	L1F45			; adott azonosítójú szöveg kiíratása
	ld	a,l			; A reg.= perc
	add	a,a
	add	a,a			; A reg. balra léptetve 2-vel
	ld	b,003h			; újabb balra léptetés 3-szor
L16A9:	add	a,a
	rl	h			; az A reg.-bõl kilépõ bitek beléptetése H-ba
	djnz	L16A9
	ld	c,h			; C= 7..3.bit: óra  2..0.bit: perc felsõ 3 bit
	ld	hl,02A22h		; HL= 4 bájtos puffer címe bináris->decimális konverzióhoz
	ld	(hl),a			; puffer alsó bájt 7..5.bit: perc alsó 3 bit
	inc	hl
	ld	(hl),c			; puffer felsõ bájtja óra/perc felsõ 3 bit
	call	L1FE6			; idõ kiírása a konzolra (óra:perc)
	call	L02D8			; soremelés a konzolon
L16BB:	ld	a,01Ch			; A reg.-ben az azonosító: "Enter new time: "
	call	L1F45			; adott azonosítójú szöveg kiíratása
	call	L211B			; sor beolvasása a konzolról
	jr	z,L16C8			; ugrás, ha nem volt hiba
	cp	0ECh			; .EOF hiba ellenõrzése (ha a konzol input fájlból történik)
	ret	nz			; visszatérés, ha nem fájl vége volt
L16C8:	inc	hl			; beolvasott sor hosszbájtjának átlépése
	call	L1E6E			; következõ kiértékelhetõ karakter olvasása a sorból
	ret	z			; visszatérés, ha elérte a lezáró nulla bájtot
L16CD:	exx
	ld	a,01Dh			; funkciókód: aktuális idõ beolvasása
	call	0008h			; FISH hívása
	ret	nz			; visszatérés, ha hiba volt
	exx
	call	L1E74			; 8 bites szám beolvasása HL mutatta stringbõl
	jr	nz,L16DE		; ugrás, ha hibás volt a megadott szám
	ld	a,c			; beolvasott szám A reg.-be
	exx
	ld	h,a			; H'= beolvasott szám (óra)
	exx
L16DE:	call	L1E1F			; az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
	sbc	a,a			; beolvasott karakter kivonása önmagából, továbbá CY értékét is
	call	z,L1E74			; ha rendben, akkor 8 bites szám beolvasása HL mutatta stringbõl
	jr	nz,L16EB		; ugrás, ha hibás a parancssor
	ld	a,c			; beolvasott szám A reg.-be
	exx
	ld	l,a			; L'= beolvasott szám (perc)
	exx
L16EB:	call	L1E1F			; az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
	sbc	a,a			; beolvasott karakter kivonása önmagából, továbbá CY értékét is
	call	z,L1E74			; ha rendben, akkor 8 bites szám beolvasása HL mutatta stringbõl
	jr	nz,L16F8		; ugrás, ha hibás a parancssor
	ld	a,c			; beolvasott szám A reg.-be
	exx
	ld	d,a			; D'= beolvasott szám (másodperc)
	exx
L16F8:	call	L1E1F			; az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
	sbc	a,a			; beolvasott karakter kivonása önmagából, továbbá CY értékét is
	call	z,L1E74			; ha rendben, akkor 8 bites szám beolvasása HL mutatta stringbõl
	jr	nz,L1705		; ugrás, ha hibás a parancssor
	ld	a,c			; beolvasott szám A reg.-be
	exx
	ld	e,a			; E'= beolvasott szám (századmásodperc)
	exx
L1705:	call	L1E6E			; következõ kiértékelhetõ karakter olvasása a sorból
	call	L0F6E			; angol kisbetû nagybetûvé alakítása
	cp	041h			; 'A'
	jr	z,L171E			; ugrás, ha 'A' betû (CY=0)
	cp	050h			; 'P'
	scf				; CY=1
	jr	z,L171E			; ugrás, ha 'P' betû (CY=1)
	or	a
	exx
	jr	z,L173E			; ugrás, ha záró nulla karakter volt
	.db	03Eh			; a következõ bájttal: LD A,0F1h -> elfedi POP AF -t
L1719:	pop	af
L171A:	ld	a,096h			; hibakód: .ITIME - érvénytelen idõ
	jr	L1744
;
L171E:	push	af			; CY mentése
	inc	hl			; HL a következõ karakterre mutat
	call	L1E6E			; következõ kiértékelhetõ karakter olvasása a sorból
	jr	nz,L1719		; ugrás, ha nem érte el a sort lezáró nulla bájtot
	pop	af			; CY mutatja, hogy 'A' vagy 'P' volt a napszak
	exx
	ld	b,00Ch			; B'= 12
	ld	a,h			; A reg.= óra
	jr	c,L1736			; ugrás, ha délután ('P')
	cp	b
	jr	z,L1732			; ugrás, ha pont éji 12 óra
	jr	nc,L171A		; ugrás, ha nagyobb 12 óránál és délelõtt ('A') volt megjelölve
	.db	0D2h			; a következõ bájtokkal: JP NC,L0026 -> elfedi
L1732:	ld	h,000h
	jr	L173E			; ugrás a folytatásra
;
L1736:	or	a
	jr	z,L171A			; ugrás, ha 0 óra és délután volt megjelölve
	cp	b
	jr	nc,L173D		; ugrás, ha nagyobb vagy egyenlõ 12 órával
	add	a,b			; óra növelése 12-vel
L173D:	ld	h,a			; H'= 24 órás idõ
L173E:	ld	a,01Eh			; funkciókód: aktuális idõ beállítása
	call	0008h			; FISH hívása
	ret	z			; visszatérés, ha nem volt hiba
L1744:	call	L20F5			; hibaüzenet kiírása
	jp	L16BB			; beolvasás megismétlése


;
;
;	"VAR" belépési pontja
;
L174A:	and	(hl)			; aktuális parancssori karakter ellenõrzése
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	z			; visszatérés, ha nincs több karakter a parancssorban
	call	L1E74			; 8 bites szám beolvasása HL mutatta stringbõl
	call	z,L1E9F			; ha nem volt hiba, akkor további nem speciális karakterek keresése a parancssorban hibakód beállítással
	ret	nz			; visszatérés, ha hibás volt a parancssor
	or	(hl)			; az aktuális karakter vizsgálata
	jr	nz,L1769		; ugrás, ha nem záró nulla karakter
	ld	e,c			; E= a beolvasott kétjegyû szám (rendszerváltozó száma)
	ld	b,000h			; B= olvasási irány
	ld	a,01Ah			; A reg.= rendszerváltozó olvasása funkciókód
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba volt
	ld	l,d			; L= a változó aktuális értéke
	ld	h,a			; H= 00h
	call	L2084			; 16 bites bináris szám kiírása decimális ASCII formátumban a konzolra
	jp	L02D8			; soremelés a konzolon, majd visszatérés
;
L1769:	push	bc			; beolvasott kétjegyû szám a verembe (rendszerváltozó száma)
	ex	de,hl
	dec	de			; DE a következõ hasznos karaktert megelõzõ pozícióra mutat
	ld	hl,L1798		; HL az "ON" szövegre mutat
	ld	bc,00200h		; B= 002h (összehasonlítási hossz)  C= 000h
	call	L0F54			; karakterláncok összehasonlítása ("ON")
	jr	nc,L177E		; ugrás, ha megegyeznek
	inc	b			; B= 003h
	dec	c			; C= 0FFh
	call	L0F54			; karakterláncok összehasonlítása ("OFF")
	jr	c,L1781			; ugrás, ha nem egyeznek meg
L177E:	inc	de			; DE a parancssor következõ feldolgozott karakterére mutat
	djnz	L177E			; ismétlés a beazonosított szöveg hosszáig  (+2 ON vagy +3 OFF)
L1781:	inc	de			; DE a beazonosított szöveg utánra vagy a be nem azonosított elejére mutat
	ex	de,hl			; HL-be a cím
	sbc	a,a
	call	nz,L1E74		; ha nem talált "ON" vagy "OFF" szöveget, akkor 8 bites szám beolvasása
	call	z,L1E9F			; ha nem volt hiba, akkor további nem speciális karakterek keresése a parancssorban hibakód beállítással
	pop	de			; E= rendszerváltozó száma
	ret	nz			; visszatérés, ha nem volt speciális vagy záró nulla karakter vagy sikertelen volt a paraméter azonosítása
	or	(hl)
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	nz			; visszatérés, ha nem záró nulla karaktert talált
	ld	b,0FFh			; B= írási irány
	ld	d,c			; D= rendszerváltozó új adata ( 000h ha "ON", vagy 0FFh ha "OFF", vagy a beolvasott kétjegyû szám)
	ld	a,01Ah			; A reg.= rendszerváltozó beállítása funkciókód
	jp	L1D25			; ugrás a folytatásra és befejezésre: FISH funkció végrehajtása IX mentésével


;
;
;	Szövegkonstansok a rendszerváltozók beállításához
;
L1798:	.db	002h,"ON"
	.db	003h,"OFF"



;
;
;	"VER" belépési pontja
;
L179F:	and	(hl)			; aktuális parancssori karakter ellenõrzése
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret	nz			; visszatérés, ha vannak további karakterek a parancssorban
	ld	c,084h			; funkciókód: VT-DOS verziószámok beolvasása
	call	0005h			; VT-DOS hívása
	ret	nz			; visszatérés, ha hiba történt
	push	de			; VT-BDOS verziószám a verembe (BC= diszk ROM verziószám)
	ld	a,01Dh			; A reg.-ben az azonosító: "Disk card version "
	call	L17C3			; verziószám kiírása a megadott bevezetõ szöveggel
	pop	bc			; BC= VT-BDOS verziószám
	ld	a,01Eh			; A reg.-ben az azonosító: "Cartridge version "
	call	L17C3			; verziószám kiírása a megadott bevezetõ szöveggel
	ld	bc,00102h		; BC= COMMAND.COM verziószáma
	ld	a,01Fh			; A reg.-ben az azonosító: "COMMAND   version "
	call	L17C3			; verziószám kiírása a megadott bevezetõ szöveggel
	ld	de,L17D9		; DE a copyright stringre mutat
	jp	L1F56			; nullával lezárt karakterlánc kiírása a konzolra soremeléssel, majd befejezés


;
;
;	Verziószám kiírása a megadott bevezetõ szöveggel
;	in:  A - bevezetõ szöveg azonosítója
;	     B - fõ verziószám
;	     C - aktualizálási szám
;	out: -
;
L17C3:	ld	hl,L02D8		; HL= 'soremelés a konzolon' rutin címe
	push	hl			; cím elhelyezése a verembe, ezen keresztül tér majd vissza a hívóhoz
	call	L1F45			; megadott azonosítójú szöveg kiíratása
	ld	a,b			; A reg.= fõ verziószám
	call	L17D4			; számjegy kiírása
	ld	a,02Eh			; '.'
	call	L02DF			; karakter kiírása a konzolra
	ld	a,c			; A reg.= aktualizálási szám
L17D4:	add	a,030h			; számjegy konvertálása ASCII karakterré
	jp	L02DF			; karakter kiírása a konzolra, majd visszatérés


;
;	A programot fejlesztõ cég neve
;
L17D9:	.db	"Copyright "
	.db	"(1987) IS Systems Ltd.",000h



;
;
;	"HELP" belépési pontja
;
L17FA:	and	(hl)			; aktuális parancssori karakter ellenõrzése
	jr	nz,L1800		; ugrás, ha lehetnek paraméterek
	ld	hl,L1840		; HL a "HELP" szövegre mutat
L1800:	push	de			; FCB1 címe a verembe
	push	hl			; HL mutatta cím mentése
	ld	hl,L184A		; HL a "*:\HELP\" útvonalstringre mutat
	ld	de,02B2Ah		; DE a lemezes pufferterület kezdetére mutat
	ld	bc,00008h		; BC= a másolandó hossz
	ldir				; szöveg átmásolása a pufferbe
	pop	hl			; cím vissza HL-be (parancssori paraméter vagy "HELP" szöveg eleje)
L180E:	ld	a,(hl)			; HL mutatta aktuális karakter A reg.-be
	ldi				; karakter átmásolása a pufferben lévõ szöveg mögé
	or	a
	jr	nz,L180E		; ismétlés a záró nulla karakterig
	dec	de			; DE a záró karakterre mutat a pufferben
	ld	hl,L1845		; HL a ".HLP" szövegre mutat
	ld	bc,00005h		; BC= a másolandó hossz
	ldir				; kiterjesztés átmásolása a záró nulla karakterrel együtt
	call	L1EE3			; adatbájt kiolvasása a diszk RAM megadott címérõl
;
	.dw	0D020h			; BOOT_DRV változó
;
	ld	hl,02B2Ah		; HL a pufferben eddig összeállított string elejére mutat
	add	a,040h			; meghajtósorszám átalakítása betûjellé
	ld	(hl),a			; boot meghajtó betûjelének beírása a string elejére
	pop	de			; DE= FCB1 címe
	ld	c,000h
	call	L1857			; "TYPE" parancs meghívása
	cp	08Eh			; hibakód ellenõrzése: .IPARM - érvénytelen paraméter
	jr	z,L183D			; ugrás, ha hiba történt
	cp	08Dh			; hibakód ellenõrzése: .INP - érvénytelen számú paraméter
	jr	z,L183D			; ugrás, ha hiba történt
	cp	0A1h			; hibakód ellenõrzése: .NOFIL - a fájl nem található
	jr	z,L183D			; ugrás, ha hiba történt
	cp	0A0h			; hibakód ellenõrzése: .NODIR - a könyvtár nem található
	ret	nz			; visszatérés, ha egy ellenõrzött hiba sem történt
L183D:	ld	a,088h			; hibakód: .NOHLP - a HELP fájl nem található
	ret


;
;
;	Szövegkonstansok a HELP fájl útvonalának elkészítéséhez
;
L1840:	.db	"HELP",000h
L1845:	.db	".HLP",000h
L184A:	.db	"*:",05Ch,"HELP",05Ch



;
;
;	"COPY" belépési pontja
;
L1852:	ld	a,080h			; A reg.= flag bájt 7. bitje 1-re állítva
	ld	(02A1Bh),a		; flagbájt beírása a változóba


;
;
;	"TYPE" belépési pontja
;
L1857:	xor	a			; CY=0 -> periféria estén input kell
	call	L1A34			; útvonalnév vagy perifériahivatkozás elemzése, IX által mutatott FCB inicializálása
	bit	7,(ix+000h)		; inicializált FCB elsõ bájtjának vizsgálata
	jr	nz,L1868		; ugrás, ha a forrás nem periféria eszköz
	bit	6,(ix+000h)
	ld	a,087h			; hibakód: .IDEV - érvénytelen eszközhasználat
	ret	nz			; visszatérés, ha a 6. bit nem 0 az FCB elsõ bájtjában
L1868:	push	hl			; parancssori útvonalnév címének mentése
	push	bc			; jelzõbitek és zárókarakter mentése
	ld	hl,L1A29		; HL= forrás opcionális paramétereinek táblázata
	call	L1DDF			; opcionális paraméterek feldolgozás
	jr	nz,L18E3		; ugrás, ha érvénytelen paramétert talált
	call	L1C62			; hibakód beállítása A reg.-ben, ha nincs megfelelõ útvonalnév megadva
	jr	nz,L18E3		; ugrás, ha érvénytelen számú paraméter van
	exx
	ld	b,c			; B'= C'= opciós flag bájt másolata
	exx
	bit	7,(ix+000h)		; inicializált FCB elsõ bájtjának vizsgálata
	jr	nz,L1886		; ugrás, ha a forrás nem periféria eszköz
	exx
	ld	a,b			; A reg.= forrás opciós flag bájtja
	or	080h			; 7. bit beállítása
	ld	b,a			; módosított flag bájt vissza B'-be
	exx
L1886:	ex	de,hl			; HL az utolsó feldolgozott opciós karakterre mutat
	call	L1C4E			; flag bájt 7. bitjének vizsgálata
	jr	nz,L189D		; ugrás, ha "COPY" parancs végrehajtása van
	push	hl			; parancssori pozíció mentése
L188D:	ld	a,(hl)			; A reg.= aktuális karakter a parancssorból
	call	L1E3F			; A reg.-ben lévõ karakter kielemzése
	inc	hl			; cím növelése
	jr	c,L188D			; ugrás a következõ karakter vizsgálatára, ha szóköz vagy TAB
	jr	z,L189C			; ugrás, ha záró nulla karakter
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
L1898:	pop	hl
	pop	bc
	pop	bc
	ret
;
L189C:	pop	hl			; HL az utolsó feldolgozott opciós karakterre mutat
L189D:	call	L1DB7			; IX beállítása FCB3-ra, FCB3 inicializálása használatlan FCB-nek
	call	L1E6E			; következõ feldolgozható karakter olvasása a parancssorból
	xor	a
	call	L1C4E			; parancs flag bájt 7. bitjének vizsgálata
	jr	nz,L18B0		; ugrás, ha "COPY" parancs végrehajtása van
	exx
	set	7,b			; B'= 7. bit beállítása a forrás opciós flag bájtjában
	ld	c,a			; C'= 000h (cél opciós flag bájtja)
	exx
	jr	L18DA			; ugrás a "TYPE" folytatására
;
L18B0:	ld	c,a			; C = 000h
	scf				; CY=1 -> periféria estén output kell
	call	L1A34			; útvonalnév vagy perifériahivatkozás elemzése, IX által mutatott FCB inicializálása
	push	hl			; parancssori útvonalnév címének mentése
	ld	h,(ix+000h)		; H = inicializált FCB elsõ bájtja
	bit	7,h			; 7. bit vizsgálata
	jr	nz,L18C3		; ugrás, ha a cél nem periféria
	bit	6,h
	ld	a,087h			; hibakód: .IDEV - érvénytelen eszközhasználat
	jr	nz,L1898		; ugrás, ha a 6. bit nem 0 az FCB elsõ bájtjában
L18C3:	exx
	pop	de			; DE'= cél útvonalnév címe a parancssorban
	exx
	ld	hl,L1A2E		; HL= cél opcionális paramétereinek táblázata
	call	L1DDF			; opcionális paraméterek feldolgozás
	jr	nz,L18E3		; ugrás, ha érvénytelen paramétert talált
	bit	7,(ix+000h)		; inicializált FCB elsõ bájtjának vizsgálata
	jr	nz,L18DA		; ugrás, ha a cél nem periféria
	exx
	ld	a,c			; A reg.= cél opciós flag bájtja
	or	040h			; 6. bit beállítása
	ld	c,a			; módosított flag bájt vissza C'-be
	exx
L18DA:	xor	a
	call	L1C6D			; hátralévõ karakterláncban szöveg keresése, hibakód beállítása
	jr	z,L18E3			; ugrás, ha nem voltak további paraméterek
	pop	bc
	pop	hl
	ret
;
L18E3:	ld	ix,02A3Ah		; IX= FCB1 címe
	pop	bc			; BC= forrás útvonalnévelemzés jelzõbitjei és zárókaraktere
	pop	hl			; HL= forrás parancssori útvonalnevének címe
	ret	nz			; visszatérés, ha hiba esetén ugrott erre a kódrészre
	exx
	ld	a,b			; A reg.= forrás opciós flag bájtja
	or	c			; cél opciós flag-ek bemásolása
	ld	(02A39h),a		; flag bájt beírása a memóriaváltozókba
	ld	(02A20h),a
	exx
	ld	d,(ix+000h)		; D= inicializált forrás FCB elsõ bájtja
	bit	7,d			; 7. bit vizsgálata
	jr	z,L1903			; ugrás, ha a forrás periféria
	or	a
	ex	af,af'
	call	L1C96			; parancssorban adott forrás fájl kikeresése (eredmények a belsõ FCB-kben)
	ret	nz			; visszatérés, ha hiba történt
	jr	L190D			; ugrás a folytatásra
;
L1903:	bit	5,(ix+073h)		; FCB3 +13h bájtjának vizsgálata (útvonalnévelemzés visszatérési jelzõbitjei)
	ld	a,08Eh			; hibakód: .IPARM - érvénytelen paraméter
	ret	nz			; visszatérés, ha a cél útvonalnévben az utolsó elem többértelmû
	bit	6,d			; forrás FCB elsõ bájt 6. bitjének vizsgálata
	ret	nz			; visszatérés, ha érvénytelen a forrás periféria
L190D:	ld	hl,02A1Bh		; HL a parancs flagbájtjára mutat
	res	6,(hl)			; 6.bit törlése
L1912:	call	L1DAB			; BC és DE beállítása az FCB2 és FCB1 adatterületekre
	ex	de,hl			; HL= FCB1 címe
	ld	e,c			; DE= FCB2 címe
	ld	d,b
	ld	a,(ix+000h)		; A reg.= FCB1 elsõ bájtja
	bit	7,a
	ld	a,00Ch			; funkciókód: fájl megnyitása
	call	nz,L1D25		; ha nem periféria a forrás, akkor FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba történt
	exx
	ld	bc,02B2Ah		; BC'= lemezes pufferterület kezdete
	ld	hl,(0006h)		; HL'= TPA terület felsõ határa
	dec	hl			; HL'= a legnagyobb használható memóriacím
	ld	a,h
	cp	0C0h			; legnagyobb cím felsõ bájtjának vizsgálata
	jr	c,L1933			; ugrás, ha nem a 3. lapra esik
	ld	hl,0C000h		; legnagyobb cím limitálása a 3. lap kezdetére
L1933:	or	a			; CY=0
	sbc	hl,bc			; HL'= a rendelkezésre álló pufferterület nagysága
	ld	a,08Ch			; hibakód: .NORAM - nincs elég memória
	ret	z			; visszatérés, ha 0 bájt áll rendelkezésre
	ld	a,h
	and	0FEh			; pufferméret lekerekítése 512-vel osztható méretre
	jr	z,L1941			; ugrás, ha 512 bájtnál kisebb a puffer
	ld	h,a			; kerekített pufferméret HL-be
	ld	l,000h
L1941:	call	L1C4E			; parancs flag bájt 7. bitjének vizsgálata
	jr	nz,L194C		; ugrás, ha "COPY" mûvelet van
	ld	a,018h
	cp	h
	jr	nc,L194C		; ugrás, ha a puffer kisebb 1800h bájtnál
	ld	h,a			; pufferméret limitálása 1800h bájtra
L194C:	exx
	ld	de,L195C		; DE= ABORT szubrutin címe
	ld	c,082h			; funkciókód: ABORT szubrutin definiálása
	call	0005h			; VT-DOS hívása
	ld	(02A37h),sp		; aktuális veremmutató mentése a kritikus rész hívása elõtt
	call	L1A5C			; FCB2-ben adott nyitott forrásfájl olvasása és kiírása a képernyõre vagy másolása a célfájlba
L195C:	ld	sp,(02A37h)		; veremmutató helyreállítása
	or	a
	push	af			; hibakód mentése
	ld	de,02ACAh		; DE= FCB4 címe (létrehozott cél fájl)
	ld	hl,02A9Ah		; HL= FCB3 címe (prototípus FCB a cél fájl létrehozásához)
	push	hl
	pop	ix			; IX= FCB3 címe
	call	L1C4E			; parancs flag bájt 7. bitjének vizsgálata
	jr	z,L19AF			; ugrás, ha "TYPE" mûvelet van
	ld	a,(ix+000h)		; A reg.= FCB3 elsõ bájtja
	bit	7,a
	jr	z,L19F1			; ugrás, ha a cél egy periféria
	bit	7,(ix+014h)		; FCB3-ban a +14h bájt vizsgálata
	jp	nz,L1A0F		; ugrás, ha nem lett létrehozva és megnyitva a cél fájl

;
;	Fájlvég karakter írása, ha a cél egy ASCII típusú fájl volt
;
	pop	af			; hibakód vissza A reg.-be
	jr	nz,L1993		; ugrás, ha volt hiba
	push	de			; DE mentése
	exx
	ld	bc,L1A33		; BC' egy fájlvég karakterre mutat (CTRL-Z)
	exx
	ld	bc,0001h		; BC= 1 bájtot kell majd írni
	ld	a,(02A39h)		; A reg.= cél fájl opciós flag bájtja
	and	040h			; ASCII (/A opció) bit vizsgálata
	call	nz,L1C33		; ha ASCII típusú a cél fájl, akkor a fájlvég karakter kiírása
	pop	de			; DE vissza (FCB4 címe)
L1993:	push	af			; korábbi hibakód mentése
	ld	a,00Dh			; funkciókód: fájl lezárása
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	ld	b,a			; lezárás hibakódja B-be
	pop	af			; másolás hibakódja vissza
	jr	nz,L199E		; ugrás, ha már a másolásnál hiba volt
	or	b			; lezárás hibakódja A reg.-be
L199E:	push	af			; végsõ hibakód mentése a flag-ekkel együtt
	jr	z,L19AB			; ugrás, ha nem volt semmilyen hiba
	push	ix
	pop	hl			; HL= FCB3 címe
	ld	a,008h			; funkciókód: fájl törlése
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	jr	L1A0F			; ugrás a folytatásra

;
;	Másolt fájl dátum és idõ attribútumának beállítása, ha a forrás fájl volt
;
L19AB:	bit	7,(ix-060h)		; FCB1 elsõ bájtjának vizsgálata
L19AF:	jr	z,L1A0F			; ugrás, ha a forrás egy periféria vagy "TYPE" parancs van
	ld	a,(ix-01Dh)		; A reg.= FCB2 +13h bájtja
	set	5,a			; 5.bit=1 (archiválási attribútum bit)
	ld	(ix+043h),a		; módosított érték beírása FCB4 +13h bájtjára
	push	de			; DE= FCB4 címe
	ld	hl,00021h
	add	hl,de
	ex	de,hl			; DE= +021h bájt FCB4-ben (meghatározott FCB-ben az utolsó módosítás dátuma)
	ld	hl,0FFFBh		; HL= -05h
	ld	a,(02A39h)		; A reg.= cél fájl opciós flag bájtja
	bit	5,a			; /T opció vizsgálata
	jr	nz,L19CC		; ugrás, ha /T opció meg volt adva (aktuális dátum és idõ kerül a másolt fájl könyvtárbejegyzésébe)
	ld	hl,0FF9Bh		; HL= -65h
L19CC:	add	hl,de			; HL FCB2-ben vagy FCB4-ben a +01Ch bájtra mutat (nyitott FCB-ben az utolsó módosítás dátuma)
	push	hl			; cím mentése
	ldd				; 2 bájt másolása a forrás FCB-bõl FCB4-be (cím csökkentéssel)
	ldd
	pop	hl
	inc	hl
	inc	hl			; HL FCB2-ben vagy FCB4-ben az utolsó módosítás idejére mutat
	ldd				; 2 bájt másolása a forrás FCB-bõl FCB4-be (cím csökkentéssel)
	ldd
	pop	de			; DE= FCB4 címe
	push	ix
	pop	hl			; HL= FCB3 címe
	ld	a,00Bh			; funkciókód: attribútumok változtatása (+ dátum és idõ is)
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	ld	b,a			; hibakód mentése B-be
	pop	af			; korábbi hibakód vissza
	jr	nz,L19E7		; ugrás, ha korábban már volt hiba
	or	b			; attribútumok változtatása utáni hibakód A reg.-be és flag-ek beállítása
L19E7:	push	af			; végsõ hibakód mentése a flag-ekkel együtt
	ld	b,(ix+007h)		; B= FCB3-ból a meghajtó azonosító
	ld	c,a			; C= 00h (ha nem volt korábban hiba) -> csak pufferek törlése lesz
	ld	a,00Eh			; funkciókód: pufferek törlése
	call	z,L1D25			; ha korábban nem volt hiba, akkor FISH funkció végrehajtása IX mentésével

;
;	Fájlvég karakter kiírása, ha a cél egy ASCII típusú periféria volt
;
L19F1:	ld	a,(ix+000h)		; A reg.= FCB3 elsõ bájtja
	bit	7,a
	jr	nz,L1A0F		; ugrás, ha fájl volt a cél
	ld	a,(02A39h)		; A reg.= cél opciós flag bájtja
	bit	6,a			; ASCII (/A opció) bit vizsgálata
	jr	z,L1A0F			; ugrás, ha nem ASCII típusú a cél
	pop	af			; hibakód és flag-ek helyreállítása
	push	af			; majd ismét a verembe
	jr	nz,L1A0F		; ugrás, ha volt hiba a másolás közben
	ld	a,(ix+000h)		; A reg.= FCB3 elsõ bájtja
	or	a
	jr	z,L1A0F			; ugrás, ha a cél üres periféria ("NUL")
	ld	c,a			; C= VT-DOS karakter I/O funkciókódja az FCB3 elsõ bájtjából
	ld	a,01Ah			; A reg.= fájlvég karakter (CTRL-Z)
	call	L1C56			; VT-DOS karakter I/O funkció végrehajtása (fájlvég karakter kiírása)

;
;	Befejezõ rész minden TYPE és COPY esetében
;
L1A0F:	pop	af			; hibakód vissza A reg.-be
	ret	nz			; visszatérés, ha hiba történt a másolás közben
	call	L1C4E			; parancs flag bájt 7. bitjének vizsgálata
	jr	nz,L1A19		; ugrás, ha "COPY" parancs van
	call	L02D8			; soremelés a konzolon
L1A19:	ld	ix,02A3Ah		; IX= FCB1 címe
	bit	5,(ix+013h)		; FCB1-ben az útvonalnév flag-ek ellenõrzése
	ret	z			; visszatérés, ha az útvonalnévben az utolsó elem nem többértelmû
	call	L1D7A			; következõ könyvtárbejegyzés keresése FCB1 alapján
	jp	nc,L1912		; ismétlés, ha van további könyvtárbejegyzés és nem volt lemezes hiba
	ret


;
;
;	TYPE és COPY parancs forrásának opcionális paraméterei
;
L1A29:	.db	'H',002h		; /H -> mûveletek engedélyezése rejtett fájlokon is
	.db	'A',080h		; /A -> a másolt fájlokat ASCII szöveges fájlként kell kezelni
	.db	000h

;
;
;	COPY parancs céljának opcionális paraméterei
;
L1A2E:	.db	'T',020h
	.db	'A',040h
	.db	000h

;
;
;	Fájlvég karakter (CTRL-Z) a másolt fájl végének írásához
;
L1A33:	.db	01Ah



;
;
;	Útvonalnév vagy perifériahivatkozás elemzése, IX által mutatott FCB inicializálása
;	in:   C - fájlnév flag (ld. FISH_01 funkció)
;	     DE - FCB1-re mutat
;	     HL - a parancssorban megadott útvonalnévre mutat
;	     IX - FCB-re mutat (FCB1 vagy FCB3)
;	     CY - periféria esetén: CY=0 -> input kell   CY=1 -> output kell
;	out:  A - hibakód (0)
;	      B - útvonalnévelemzés visszatérési jelzõbitjei
;	      C - záró karakter
;	     DE - záró karakterre mutat
;	     HL - megõrzõdik
;	     IX - megõrzõdik
;	     CY - CY=1
;
L1A34:	ex	af,af'			; flag-ek mentése
	ld	a,(hl)			; aktuális parancssori karakter beolvasása A reg.-be
	exx
	ld	l,a			; L'= beolvasott karakter
	exx
	call	L1D39			; útvonalnév elemzése, IX által mutatott FCB inicializálása
	ld	a,c			; A reg.= talált záró karakter
	cp	03Ah			; ':'
	jr	nz,L1A52		; ugrás, ha nem ':'-ra végzõdik az útvonalnév (nem I/O készülék volt megadva)
	ld	(de),a			; zárókarakter visszaírása
	exx
	ld	a,l			; elsõ parancssori karakter vissza A reg.-be
	exx
	ld	(hl),a			; parancssori karakter visszaírása a string elejére
	ex	af,af'			; belépéskori flag-ek (CY) vissza
	call	L1EF1			; parancssorban adott periféra-azonosító keresése és a megfelelõ paraméter visszaadása
	ld	(ix+000h),a		; kapott paraméter beírása az IX által mutatott FCB elsõ bájtjába
	inc	de			; DE a ':' utáni parancssori pozícióra mutat
	ld	a,(de)			; aktuális karakter A reg.-be
	ld	c,a			; karakter C-be is
	ld	b,001h			; B= útvonalnévelemzés visszatérési jelzõbitjei -> a meghajtónéven kívül más karakterek is vannak
L1A52:	xor	a			; hibakód törlése
	scf				; CY=1
	set	7,(ix+014h)		; FCB-ben a +14h bájt legfelsõ bit beállítása
	ld	(ix+013h),b		; útvonalnévelemzés visszatérési jelzõbitjeinek elmentése az FCB-be
	ret


;
;
;	FCB2-ben lévõ nyitott forrásfájl olvasása és kiírása a konzolra ("TYPE") vagy
;	másolása adott útvonalon lévõ, FCB3-ban definiált létrehozandó fájlba ("COPY")
;	/megj.: a mûveletek után mind a forrás mind a cél fájl FCB-je nyitott marad/
;	in:  BC'- lemezes pufferterület kezdete
;	     HL'- lemezes pufferterület mérete
;	     DE'- a cél útvonalnév elejére mutat
;	     IX - FCB1-re mutat
;	out:  A - hibakód
;	     IX - FCB1-re mutat
;
L1A5C:	call	L1DAB			; BC és DE beállítása az FCB2 és FCB1 adatterületekre
	set	7,(ix+074h)		; FCB3 +14h bájtjában a 7.bit beállítása (nincs még létrehozva a cél fájl)
	bit	5,(ix+013h)		; FCB1-ben az útvonalnév flag-ek ellenõrzése
	jr	z,L1A70			; ugrás, ha az útvonalnévben az utolsó elem nem többértelmû
	scf				; CY=1 -> szóközök nélküli kiírás lesz
	call	L1F69			; fájlnév kiírása a konzolra
	call	L02D8			; soremelés a konzolon
L1A70:	xor	a			; A reg.= 000h  ZF=1
L1A71:	ex	af,af'			; A reg. és flag-ek mentése
L1A72:	ld	ix,02A3Ah		; IX= FCB1 címe
	bit	7,(ix+000h)		; FCB1 (forrás) elsõ bájtjának vizsgálata
	jr	z,L1A89			; ugrás, ha periféria a forrás
	exx
	push	hl			; a rendelkezésre álló pufferterület nagysága a verembe
	exx
	pop	bc			; BC= puffer mérete
	ld	a,00Fh			; FISH funkciókód: olvasás fájlból
	call	L1C35			; adatátvitel végrehajtása a lemezpufferen
	ret	nz			; visszatérés, ha hiba történt
	jp	L1AFD			; ugrás a folytatásra

;
;	Ha forrásnak periféria (I/O készülék) volt megadva
;
L1A89:	exx
	push	bc
	push	hl
	exx
	pop	hl			; HL= lemezes pufferterület mérete
	pop	de			; DE= lemezes pufferterület kezdete
L1A8F:	ld	a,(ix+000h)		; FCB1 elsõ bájtja A reg.-be (periféria azonosítója)
	cp	001h
	jr	nz,L1AD0		; ugrás, ha nem konzol input ("CON")
	ld	bc,00103h
	or	a			; CY=0
	sbc	hl,bc			; pufferterület méretének ellenõrzése
	add	hl,bc
	jr	c,L1AF3			; ugrás, ha a puffer kisebb 259 bájtnál
	push	hl			; pufferméret mentése
	push	de			; puffer kezdõcím mentése
	ld	a,0FFh
	ld	(de),a			; pufferterület elsõ bájtjára a tárolandó karakterek száma: 255
	ld	c,00Ah			; funkciókód: pufferelt sor-input
	call	0005h			; VT-DOS hívása
	call	L02D8			; soremelés a konzolon
	pop	hl			; HL= lemezes pufferterület kezdete
	ld	e,l			; kezdõcím DE-be is
	ld	d,h
	inc	hl			; HL a beolvasott karakterek számára mutat
	ld	c,(hl)			; C = beolvasott karakterek száma
	inc	hl			; HL az elsõ beolvasott karakterre mutat
	inc	c			; karakterszám növelése
L1AB3:	dec	c			; karakterszám csökkentése
	jr	z,L1AC3			; ugrás, ha feldolgozta mindet
	ld	a,(hl)			; aktuális beolvasott karakter A reg.-be
	cp	01Ah
	jr	z,L1AEE			; ugrás, ha fájl vége karakter volt (CTRL-Z)
	ld	(de),a			; karakter átmásolása a puffer elejére
	inc	hl			; címek növelése
	inc	de
	ex	(sp),hl			; HL= puffer szabad mérete
	dec	hl			; méret csökkentése
	ex	(sp),hl			; méret vissza a verembe, HL helyreállítása
	jr	L1AB3			; ugrás a következõ karakter feldolgozására
;
L1AC3:	ld	a,00Dh			; A reg.= "RETURN" karakter
	ld	(de),a			; karakter elhelyezése a pufferben
	inc	de			; puffercím növelése
	ld	a,00Ah			; A reg.= soremelés karakter
	ld	(de),a			; karakter elhelyezése a pufferben
	inc	de			; puffercím növelése
	pop	hl			; HL= puffer szabad mérete
	dec	hl			; csökkentés 2-vel
	dec	hl
	jr	L1ADE			; ugrás a folytatásra
;
L1AD0:	or	a			; periféria-azonosító további vizsgálata
	jr	z,L1AEF			; ugrás, ha üres periféria ("NUL")
	ld	c,a			; azonosító C-be (egyben az input funkciókód)
	call	L1C56			; VT-DOS karakter I/O funkció végrehajtása
	cp	01Ah			; olvasott karakter vizsgálata
	jr	z,L1AEF			; ugrás, ha fájl vége karakter volt (CTRL-Z)
	ld	(de),a			; karakter tárolása a pufferben
	inc	de			; puffercím növelése
	dec	hl			; szabad pufferméret csökkentése
L1ADE:	call	L1C4E			; parancs flag bájt 7. bitjének vizsgálata
	jr	z,L1AF3			; ugrás, ha "TYPE" parancs van
	bit	7,(ix+060h)		; FCB3 (cél) elsõ bájtjának vizsgálata
	jr	z,L1AF3			; ugrás, ha a cél is periféria
	ld	a,h			; szabad pufferterület ellenõrzése
	or	l
	jr	nz,L1A8F		; ugrás a forrás további olvasására, ha van még hely a pufferben
	.db	03Eh			; a következõ bájttal: LD A,0E1h (elfedi POP HL-t)
L1AEE:	pop	hl
L1AEF:	ld	a,0ECh			; hibakód: .EOF - fájl vége
	or	a			; flag-ek beállítása a hibakódnak megfelelõen
	ex	af,af'			; hibakód és flag-ek mentése
L1AF3:	exx
	push	hl
	exx
	pop	de			; DE= lemezes pufferterület mérete
	ex	de,hl			; DE= szabad puffer mérete  HL= a puffer teljes mérete
	or	a			; CY=0
	sbc	hl,de			; HL= olvasott bájtok száma
	ld	c,l			; olvasott bájtok száma BC-be
	ld	b,h

;
;	Az olvasási puffer feltölése után fájl-vég (CTRL-Z) karaktert
;	keres a beolvasott karakterek között
;
L1AFD:	ld	ix,02A9Ah		; IX= FCB3 címe
	ld	a,b
	or	c
	jp	z,L1B29			; ugrás, ha 0 az olvasott bájtok száma
	ld	a,(02A39h)		; A reg.= opciós paraméterek flag bájtja
	and	080h			; 7.bit vizsgálata
	jr	z,L1B29			; ugrás, ha nem "COPY" (?)
	push	hl			; regiszterek mentése
	push	de
	exx
	push	bc
	push	bc
	exx
	pop	hl			; HL= lemezes pufferterület kezdete
	pop	de			; DE= lemezes pufferterület kezdete
	ld	a,01Ah			; A reg.= fájl vége karakter (CTRL-Z)
	push	bc			; olvasott bájtok száma a verembe
	cpir				; fájl vége karakter keresése a beolvasott blokkban
	pop	bc			; BC helyreállítása
	jr	nz,L1B27		; ugrás, ha nem talált fájl véget
	ex	af,af'			; korábban beállított hibakód elõvétele
	ld	a,0ECh			; hibakód: .EOF - fájl vége
	or	a			; flag-ek beállítása a hibakódnak megfelelõen
	ex	af,af'			; hibakód és flag-ek mentése
	scf				; CY=1
	sbc	hl,de			; HL= fájlvége karakter helye a pufferben - puffer kezdete
	push	hl
	pop	bc			; számolt hossz a fájl vége karakterig BC-be
L1B27:	pop	de			; DE= szabad puffer mérete
	pop	hl			; HL= olvasott bájtok száma
L1B29:	call	L1C4E			; parancs flag bájt 7. bitjének vizsgálata
	jr	nz,L1B4F		; ugrás, ha "COPY" parancs van

;
;	"TYPE" esetén a pufferbe beolvasott karaktereket kiírja a konzolra
;
	ld	l,c			; HL= olvasott bájtok száma (a fájl vége karakterig, ha az is érkezett)
	ld	h,b
	exx
	push	bc
	exx
	pop	de			; DE= lemezes pufferterület kezdete
L1B34:	ld	a,h
	or	l
	jp	z,L1C28			; ugrás, ha 0 a hátralévõ karakterek száma
	ld	a,(de)			; puffer aktuális karaktere A reg.-be
	cp	01Ah			; karakter vizsgálata
	jr	nz,L1B46		; ugrás, ha nem fájl vége karakter (CTRL-Z)
	ld	a,0ECh			; hibakód: .EOF - fájl vége
	or	a			; flag-ek beállítása a hibakódnak megfelelõen
	ex	af,af'			; hibakód és flag-ek mentése
	xor	a			; A reg.= 000h
	jp	z,L1C28			; ugrás a folytatásra (bug? - itt mindig ZF=1)
;
L1B46:	inc	de			; DE a következõ beolvasott karakterre mutat a pufferben
	dec	hl			; bájtszámláló csökkentése
	ld	c,002h			; funkciókód: konzol output
	call	L1C56			; VT-DOS karakter I/O funkció végrehajtása (A reg.-ben adott karakter kiírása)
	jr	L1B34			; ugrás a következõ karakter feldolgozására

;
;	"COPY" folytatása a cél fájl létrehozásával és megnyitásával, ha nem egy periféria
;	a cél, és korábban még nem nyitotta meg a fájlt (pl. elsõ blokk másolásakor)
;
L1B4F:	ld	ix,02A9Ah		; IX= FCB3 címe
	bit	7,(ix+000h)		; cél FCB elsõ bájtjának vizsgálata
	jp	z,L1C0D			; ugrás, ha a cél egy periféria
	bit	7,(ix+014h)		; FCB3 +14h bájtjának vizsgálata
	jp	z,L1C03			; ugrás, ha nulla (a cél fájl már létrehozva és megnyitva)
	push	bc
L1B62:	ld	hl,02A2Ah
	ex	de,hl			; DE= kisebb átmeneti puffer címe
	push	de
	ld	hl,00078h		; (HL= 02A9Ah - 02A2Ah + 008h)
	add	hl,de			; HL= FCB3-ban a fájlnév címe
	push	hl			; cím kétszer a verembe
	push	hl
	ld	bc,0000Dh		; 13 bájt mozgatása lesz
	ldir				; fájlnév kimásolása FCB3-ból
	pop	de			; DE= FCB3-ban a fájlnév címe
	ld	hl,0FFD0h		; HL= -30h
	add	hl,de			; HL= FCB2-ben a fájlnév címe
	ld	b,00Bh			; B= 11 ciklus lesz (fájlnév hossza)
L1B79:	ld	a,(de)			; FCB3 fájlnevének karakterei A reg.-be
	cp	03Fh			; összehasonlítás '?'-el
	jr	nz,L1B80		; ugrás, ha nem joker karakter van a fájlnév adott pozíciójában
	ld	a,(hl)
	ld	(de),a			; FCB3-ban a kérdõjel felülírása az FCB2 azonos pozíciójában lévõ karakterrel
L1B80:	inc	hl			; mutatók növelése
	inc	de
	djnz	L1B79			; ismétlés, a teljes fájlnévre
	call	L1DAB			; BC és DE beállítása az FCB adatterületekre (FCB4 és FCB3)
	exx
	push	de
	exx
	pop	hl			; HL= cél útvonalnév eleje (vagy keresési FCB a második próbálkozásnál)
	bit	6,(ix-060h)		; FCB1 0. bájtjának vizsgálata
	jr	z,L1BA0			; ugrás, ha a forrás egy periféria volt
	di
	ld	a,0F0h			; U0,U1,U2,EXT/IOMEM lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	a,0FFh			; A reg.= változó bekapcsolási értéke
	ld	(0DFF3h),a		; PREVENT_SELFCPY változó: a fájl létrehozási funkció nem hoz létre fájlt, ha az megegyezik a legutoljára megnyitottal
	ld	a,0B0h			; U0,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	ei
L1BA0:	ld	a,006h			; A reg.= fájl létrehozása funkciókód
	push	hl			; HL mentése
	ld	hl,02A1Bh		; HL= parancs flag bájt címe
	bit	6,(hl)			; 6.bit vizsgálata
	set	6,(hl)			; 6.bit beállítása
	pop	hl			; HL= cél útvonalnév eleje
	jr	nz,L1BDE		; ugrás, ha a 6.bit=1 volt (már volt egy próbálkozás)
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	jr	z,L1BE3			; ugrás, ha nem történt hiba
	cp	09Ch			; hibakód vizsgálata: .DIRX - könyvtár létezik
	jr	nz,L1BF9		; ugrás, ha nem .DIRX hiba volt
	bit	5,(ix+013h)		; FCB3-ban az útvonalnév jelzõbitek (v. attribútum bájt) ellenõrzése
	jr	nz,L1BF9		; ugrás, ha többértelmû az utolsó elem (visszatérés hibajelzéssel)
	ld	hl,00060h
	add	hl,de			; HL FCB5-re mutat
	push	hl
	exx
	pop	de			; DE' FCB5-re mutat (keresési FCB)
	exx
	ex	de,hl			; DE= FCB5 címe   HL= FCB3 címe (a létezõ könyvtár keresési FCB-je)
	ld	bc,00030h		; BC= egy FCB hossza
	ldir				; a teljes FCB3 átmásolása FCB5-be
	call	L1D60			; FCB3 és FCB4 tartalmának felcserélése, FCB3 fájlnevének kitöltése kérdõjelekkel
	ld	a,(ix+073h)		; A reg.= FCB5 +13h bájtja
	or	b			; (bug?) B= 02Ah (FCB4 címének felsõ bájtja)
	ld	(ix+013h),a		; módosított bájt beállítása FCB3 azonos pozíciójába
	ld	a,(ix+074h)		; A reg.= FCB5 +14h bájtja
	ld	(ix+014h),a		; bájt átmásolása FCB3 azonos pozíciójába
	pop	de			; verem kitakarítása
	pop	hl
	jr	L1B62			; ismétlés (most a fájlt hozza létre a könyvtáron belül)
;
L1BDE:	call	L1D25			; FISH funkció végrehajtása IX mentésével
	jr	nz,L1BF9		; ugrás, ha hiba történt
L1BE3:	ld	a,(02AA1h)		; A reg.= FCB3  7.bájtja (meghajtószám)
	ld	b,a			; meghajtószám B-be
	ld	c,000h			; C= 000h -> csak puffertörlés
	ld	a,00Eh			; funkciókód: pufferek törlése
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	ld	de,02ACAh		; DE= FCB4 címe
	ld	hl,02A9Ah		; HL= FCB3 címe
	ld	a,00Ch			; funkciókód: fájl megnyitása
	call	L1D25			; FISH funkció végrehajtása IX mentésével
L1BF9:	pop	de			; DE= FCB3-ban a fájlnév címe
	pop	hl			; HL= a kisebb átmeneti puffer címe
	ld	bc,0000Dh		; 13 bájt mozgatása lesz
	ldir				; fájlnév és az azt követõ két bájt visszamásolása FCB3-ba (pl. joker karakterek miatt)
	pop	bc			; BC= pufferben lévõ hasznos adathossz
	or	a
	ret	nz			; visszatérés, ha korábban FISH hiba történt
L1C03:	res	7,(ix+014h)		; FCB3-ban +14h bájt 7.bit-jének törlése
	call	L1C33			; fájl írása a lemezpufferbõl
	ret	nz			; visszatérés, ha hiba történt
	jr	L1C28			; ugrás a folytatásra

;
;	Ha a "COPY"-nál egy periféria (I/O készülék) volt célnak megadva
;
L1C0D:	ld	a,(ix+000h)		; a cél FCB3 elsõ bájtjának vizsgálata
	or	a
	jr	z,L1C28			; ugrás, ha üres periféria ("NUL")
	push	bc
	pop	de			; DE= pufferben lévõ hasznos adathossz
	exx
	push	bc
	exx
	pop	hl			; HL= lemezes pufferterület kezdete
L1C19:	ld	a,d
	or	e
	jr	z,L1C28			; ugrás, ha 0 a hátralévõ karakterek száma
	ld	a,(hl)			; puffer aktuális karaktere A reg.-be
	ld	c,(ix+000h)		; C= VT-DOS karakter I/O funkciókódja az FCB3 elsõ bájtjából
	call	L1C56			; VT-DOS karakter I/O funkció végrehajtása (A reg.-ben adott karakter kiírása a cél perifériára)
	inc	hl			; HL a következõ karakterre mutat a pufferben
	dec	de			; bájtszámláló csökkentése
	jr	L1C19			; ugrás a következõ karakter kiküldésére

;
;	"TYPE" és "COPY" közös ciklus-befejezõ része
;
L1C28:	ld	de,0FFA0h		; DE= -60h
	add	ix,de			; IX FCB1-re mutat
	ex	af,af'			; elmentett hibakód visszaállítása (00h vagy .EOF)
	jp	z,L1A71			; ismétlés, amíg nincs vége a fájlnak
	xor	a			; hibakód törlése
	ret


;
;
;	Fájl írása a lemezpufferbõl
;
L1C33:	ld	a,010h			; FISH funkciókód: írás fájlba

;
;
;	Adatátvitel (írás v. olvasás) végrehajtása a lemezpuffer használatával
;	/megj. fájl vége esetén a hibakódot A'-be írja, A-ban nullát ad vissza/
;	in:   A - FISH funkciókód (00Fh - olvasás v. 010h - írás)
;	     BC - átviteli hossz
;	     BC'- lemezes pufferterület kezdõcíme
;	     IX - FCB1-re (v. FCB3-ra) mutat
;	out:  A - hibakód
;	      A'- fájl vége esetén .EOF hibakódot tartalmazza (ilyenkor A= 00h, F' is beállítva)
;	     BC - átvitt bájtok száma
;
L1C35:	push	bc			; átviteli hossz mentése
	call	L1DAB			; BC és DE beállítása az FCB2 és FCB1 adatterületekre
	ld	e,c			; DE= a megnyitott FCB2 (v. FCB4) címe
	ld	d,b
	pop	bc			; BC= átviteli hossz
	exx
	push	bc			; lemezes pufferterület kezdõcíme a verembe
	exx
	ex	(sp),ix			; IX= lemezes pufferterület kezdõcíme, régi érték a verembe
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	pop	ix			; IX helyreállítása
	ret	z			; visszatérés, ha nem volt hiba
	cp	0ECh
	ret	nz			; visszatérés, ha nem .EOF hiba volt
	or	a
	ex	af,af'			; hibakód és flag-ek mentése AF'-be
	xor	a			; hibakód törlése
	ret


;
;
;	Parancs flag bájt 7. bitjének vizsgálata
;	in:  -
;	out: ZF - ZF=0 ha a 7.bit 1 (COPY mûvelet van)
;
L1C4E:	push	hl			; HL mentése
	ld	hl,02A1Bh		; HL= flag bájt címe
	bit	7,(hl)			; ZF beállítása a 7. bit szerint
	pop	hl			; HL vissza
	ret


;
;
;	VT-DOS karakter I/O funkció végrehajtása a regiszterek mentésével
;	in:   A - írandó karakter output esetén
;	      C - funkciókód (konzol: 001h, 002h   soros port: 003h, 004h  nyomtató: 005h)
;	out:  A - olvasott karakter input esetén
;	     BC,DE,HL - megõrzõdik
;
L1C56:	push	bc			; regiszterek mentése
	push	de
	push	hl
	ld	e,a
	ld	a,c			; funkciókód A reg.-be is
	call	0005h			; VT-DOS hívása
	pop	hl			; regiszterek helyreállítása
	pop	de
	pop	bc
	ret




;
;-----------------------------------------------------
;	Általános parancs-végrehajtási segédrutinok
;-----------------------------------------------------
;


;
;
;	Hibakód beállítása A reg.-ben, ha nincs megfelelõ útvonalnév megadva
;	in:   B - útvonalnév-elemzés visszatérési jelzõbitjei
;	out:  A - hibakód
;
L1C62:	ld	a,b			; útvonalnév-elemzés jelzõbitjei A reg.-be
	and	005h			; van specifikált meghajtó név (2.bit) és a meghajtó néven kívül vannak más elemek is (0.bit)
	sub	001h
	sbc	a,a			; A reg. = 0FFh ha a két bit közül egyik sem volt 1 (egyébként 000h)
	and	08Dh			; A reg. = hibakód (.INP - érvénytelen számú paraméter), ha az elõbb 0FFh volt
	ret


;
;
;	Hátralévõ karakterláncban paraméter keresése
;	ZF jelzi a regiszterek állapotát:
;	  ZF=1 -> C reg.-ben van az elsõ karakter
;	  ZF=0 -> az elsõ karaktert DE mutatta címrõl be kell olvasni
;
L1C6B:	jr	nz,L1C78


;
;
;	Hátralévõ karakterláncban paraméter keresése
;	in:   C - elsõ ellenõrzendõ karakter
;	     DE - a karakterláncra mutat
;	out:  A - hibakód (volt még paraméter)
;	      C - utoljára kiolvasott karakter
;	     DE - a következõ karakterre mutat a karakterláncban
;
L1C6D:	ld	a,c
L1C6E:	inc	de
	call	L1E3F			; A reg.-ben lévõ karakter kielemzése
	jr	c,L1C78			; ugrás, ha SPACE vagy TAB karakter
	ret	z			; visszatérés, ha záró nulla karakter
	ld	a,08Dh			; hibakód: .INP - érvénytelen számú paraméter
	ret
;
L1C78:	ld	a,(de)			; következõ karakter A reg.-be
	ld	c,a			; karakter C-be is
	jr	L1C6E			; ellenõrzés ismétlése


;
;
;	Szöveg átmásolása szóköz karakterek kihagyásával
;	in:   A - a beírt elsõ karakter, ha L1C82 címen lép be
;	      B - átmásolandó szöveg hossza
;	     HL - forrás
;	     DE - cél
;	out:  A - utolsó átmásolt karakter
;	     DE,HL - a szövegek végére mutatnak
;
L1C7C:	ld	a,(hl)			; következõ karakter beolvasása
	inc	hl
	cp	020h
	jr	z,L1C84			; ugrás, ha HL mutatta címen szóköz karakter található
L1C82:	ld	(de),a			; egyébként másolás a cél területre
	inc	de
L1C84:	djnz	L1C7C			; ciklus ismétlése B reg.-ben adott számszor
	ret


;
;
;	Befejezõ kódrészlet fájlbejegyzés kikeresése után könyvtáron végrehajtandó mûvelet esetén
;
L1C87:	ex	af,af'			; CY ismételt mentése (könyvtár mûvelet jelzése)
	pop	hl			; verem kitakarítása
	ld	hl,02A20h		; HL az opciós flag bájtra mutat
	set	4,(hl)			; 4. bit beállítása (könyvtár mûvelet jelzése)
	ret


;
;
;	Aktuális meghajtó betûjelének és DE mutatta útvonalstringnek kiírása a konzolra
;	in:  DE - útvonalnév string címe a diszk RAM-ban
;	out:  A - a záró nulla karakter
;
L1C8F:	ex	de,hl
	call	L0B20			; aktuális útvonalnév string átmásolása a diszk RAM-ból
	jp	L10ED			; ugrás a meghajtó betûjelének és az aktuális útvonal kiírására


;
;
;	Parancssorban adott fájl kikeresése, és a fájlnév kiírása, ha szükséges
;	in:  B - útvonalnévelemzés visszatérési jelzõbitjei
;	    HL - útvonalnév string
;	     F'- CY=1 ha könyvtáron végrehajtott mûvelet lesz
;	out:  A - hibakód
;	     BC - FCB2-re mutat
;	     DE - FCB1-re mutat
;	     CY - 1- hiba történt
;
L1C96:	ld	de,L1D82		; DE= visszatérési hibakezelõ rutin címe
	push	de			; cím elhelyezése a verembe (mindig ezen keresztül tér vissza)
	push	bc			; BC mentése
	ld	bc,00000h
	ld	(02A1Eh),bc		; könyvtárban talált fájlok számának nullázása
	call	L1DAB			; BC és DE beállítása az FCB adatterületekre
	call	L1D23			; "elsõ keresése" FISH funkció meghívása
	ld	(02A1Ch),hl		; útvonalnév string címének mentése
	ex	af,af'			; korábban elmentett CY flag visszaállítása
	jr	c,L1C87			; ugrás, ha könyvtár-mûvelet van (pl. RMDIR)
	ex	af,af'			; CY ismételt mentése
	ex	de,hl			; HL-keresési FCB címe  DE-útvonalnév string
	pop	bc			; BC-be a belépéskori értéke
	ld	c,000h
	jr	z,L1CBA			; ugrás, ha kereséskor nem történt hiba
	cp	0A1h			; .NOFIL hiba ellenõrzése
	scf
	jr	nz,L1D11		; ugrás, ha nem .NOFIL hiba
L1CBA:	ld	hl,02A1Bh		; flag bájt címe HL-be
	ld	c,(hl)			; C= flag bájt
	jr	c,L1D11			; ugrás, ha korábban .NOFIL hiba volt
	scf
	bit	5,b			; belépéskor kapott jelzõbitek ellenõrzése
	jr	nz,L1D11		; ugrás, ha az útvonalnév utolsó eleme többértelmû
	bit	4,(ix+043h)		; FCB2-ben az attribútum bájt (+13h) vizsgálata
	jr	z,L1D11			; ugrás, ha nem alkönyvtár
	or	a			; CY= 0
	bit	0,c			; flag bájt 0. bit vizsgálata
	jr	z,L1D11			; ugrás, ha nincs beállítva
	di
	ld	a,0F0h			; U0,U1,U2,EXT/IOMEM lapozás
	out	(002h),a		; memórialapozás beállítása
	push	de
	push	bc
	ld	c,b			; belépéskor kapott jelzõbitek C-be
	dec	de			; útvonalnév string-mutató csökkentése
L1CD9:	ld	a,(de)			; aktuális karakter beolvasása
	inc	de			; mutató növelése
	or	a
	jr	nz,L1CD9		; ismétlés, amíg nem érte el a záró nulla bájtot
	dec	de			; DE az utolsó "hasznos" karakterre mutat
	bit	6,c			; az utolsó elem "." vagy ".." ?
	jr	z,L1CF2			; ugrás, ha nem
	bit	7,c			; az utolsó elem ".." ?
	jr	z,L1D05			; ugrás, ha nem
L1CE7:	dec	de			; útvonalnév mutató csökkentése
	ld	a,(de)
	cp	05Ch			; '\' ellenõrzése
	jr	z,L1D05			; ugrás, ha '\' jel
	or	a
	jr	z,L1D05			; ugrás, ha záró nulla karakter
	jr	L1CE7			; ismétlés a teljes utvonalnév átvizsgálásáig
;
L1CF2:	ld	hl,02A72h		; HL az FCB2-n belül a fájlnévre mutat (forrás) (a keresés által talált fájl)
	ld	a,05Ch			; A reg.= '\' (kezdõ karakter)
	ld	b,009h			; max. 9 karaktert másol
	call	L1C82			; szöveg átmásolása a szóköz karakterek kihagyásával DE címre
	bit	4,c			; jelzõbitek vizsgálata
	ld	a,02Eh			; A reg.= '.' (kezdõ karakter)
	ld	b,004h			; max. 4 karaktert másol
	call	nz,L1C82		; ha van fájlnév kiterjesztés, szöveg átmásolása SPACE karakterek kihagyásával DE címre
L1D05:	xor	a
	ld	(de),a			; útvonalnév aktuális pozíciójába záró nulla bájt elhelyezése
	inc	de
	ld	(de),a			; a következõ címet is kinullázza
	ld	a,0B0h			; U0,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	ei
	pop	bc
	pop	de
	xor	a			; hibakód nullázása
L1D11:	push	af			; flag-ek és keresés hibakódjának mentése
	bit	0,c			; flag bájt 0. bit vizsgálata
	call	nz,L1C8F		; ha nem nulla, aktuális meghajtó betûjelének és DE mutatta útvonalstringnek kiírása a konzolra
	call	L1DAB			; BC és DE beállítása az FCB adatterületekre
	pop	af			; keresés hibakód és flag-ek vissza
	ret	c			; visszatérés, ha korábban hiba volt
	call	L1D60			; FCB1 és FCB2 tartalmának felcserélése, FCB1 fájlnevének kitöltése kérdõjelekkel
	set	5,(ix+013h)		; az "utolsó elem többértelmû" jelzés FCB1-ben
;
L1D23:	ld	a,004h			; A reg.= "elsõ keresése" funkciókód


;
;	FISH funkció végrehajtása IX mentésével
;	in:   A - funkciókód
;	     BC,DE,HL - funkciófüggõ paraméterek
;	out:  A - hibakód
;	     BC,DE,HL - funkciófüggõ
;	     CY - CY=1 ha hiba történt
;
L1D25:	push	ix
	call	0008h			; FISH hívása
	pop	ix
	ret	z			; visszatérés, ha nem volt hiba
	scf				; egyébként CY=1
	ret


;
;
;	Könyvtár/fájlmód beállítása, útvonalnév elemzése, IX által mutatott FCB inicializálása
;	in:   CY - CY=1 -> könyvtár  CY=0 -> fájl
;	out: AF' - CY a másodlagos flag-regiszterbe kerül
;
L1D2F:	jr	nc,L1D38		; ugrás, ha fájlmûvelet (pl. DEL)
	push	hl
	ld	hl,02A1Bh		; HL= flag bájt címe
	set	4,(hl)			; 4.bit beállítása
	pop	hl
L1D38:	ex	af,af'			; CY flag mentése (fájl/könyvtár jelzés)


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
L1D39:	ld	a,001h			; A reg.= 01h - útvonalnév-string elemzése
	call	L1D25			; FISH funkció végrehajtása IX mentésével
	ld	a,b
	and	018h			; visszatérési jelzõbitek ellenõrzése
	jr	nz,L1D5B		; ugrás, ha az utolsó elem fájlnév vagy fájlnév kiterjesztés


;
;	FCB1 fájlnevének kitöltése kérdõjelekkel (joker karakterek)
;	in:   B - visszatérési jelzõbitek
;	out:  A - hibakód (0)
;	      B - visszatérési jelzõbitek
;	     DE,HL - megõrzõdik
;
L1D43:	push	bc
	push	de
	call	L1DAB			; BC és DE beállítása az FCB adatterületekre
	ld	a,008h
	add	a,e			; DE= DE+8 (fájlnév az FCB1-ben)
	ld	e,a
	jr	nc,L1D4F		; ugrás, ha nincs átvitel az alsó 8 bitrõl
	inc	d
L1D4F:	ld	a,03Fh			; A reg.= '?' karakter
	ld	b,00Bh			; 11 karakter hosszú a fájlnév
L1D53:	ld	(de),a			; joker karakter beírása
	inc	de
	djnz	L1D53			; ismétlés a teljes névre
	pop	de
	pop	bc
	set	5,b			; az utolsó elem "többértelmû" jelzés
L1D5B:	ld	(ix+013h),b		; jelzõbitek mentése az FCB1 nem használt bájtjára
	xor	a
	ret


;
;
;	FCB1 és FCB2 tartalmának felcserélése, FCB1 fájlnevének kitöltése kérdõjelekkel
;	in:  IX - FCB1 (v. FCB3) címe
;	out:  A - hibakód (0)
;	     BC - FCB2-re mutat
;	     DE - FCB1-re mutat
;
L1D60:	call	L1DAB			; BC és DE beállítása az FCB adatterületekre
	push	de			; regiszterek mentése
	push	bc
	ld	l,c			; HL= FCB2 címe
	ld	h,b
	ld	b,030h			; B= egy FCB hossza
L1D69:	ld	a,(de)			; FCB1 aktuális bájtja A reg.-be
	ld	c,(hl)			; FCB2 aktuális bájtja C reg.-be
	ld	(hl),a			; FCB1 bájtjának másolása FCB2-be
	ld	a,c
	ld	(de),a			; FCB2 bájtjának másolása FCB1-be
	inc	hl			; mutatók növelése
	inc	de
	djnz	L1D69			; ismétlés a teljes FCB-kre
	pop	hl			; HL= FCB2 kezdõ címe
	pop	de			; DE= FCB1 kezdõ címe
	call	L1D43			; FCB1 fájlnevének kitöltése kérdõjelekkel (joker karakterek)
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
L1D7A:	call	L1DAB			; BC és DE beállítása az FCB adatterületekre
L1D7D:	ld	a,005h			; A reg.= "következõ keresése" funkciókód
	call	L1D25			; FISH funkció végrehajtása IX mentésével
L1D82:	or	a			; hibakód ellenõrzése, CY=0
	call	z,L1E05			; ha nem volt hiba, belsõ flag-ek ellenõrzése FCB2-n
	jr	c,L1D7D			; ugrás, ha a flag-eknek nem felel meg
	ld	hl,(02A1Eh)		; HL= könyvtárban talált fájlok száma
	jr	nz,L1D92		; ugrás, ha már a keresés során volt hiba
	inc	hl			; fájlok számának növelése
	ld	(02A1Eh),hl		; növelt érték visszaírása a változóba
	ret
;
L1D92:	cp	0A1h			; .NOFIL hiba
	scf				; CY=1
	ret	nz			; visszatérés, ha nem .NOFIL hiba volt
	ld	a,h			; fájlszámláló ellenõrzése
	or	l
	sub	001h			; ha HL=0000h volt -> CY=1
	sbc	a,a			; ha CY=1 -> A= 0FFh és ZF=0, egyébként A= 00h és ZF=1
	and	0A1h			; bug? ha A reg. nulla volt akkor nulla is marad
	scf
	ret	z			; visszatérés, ha HL nem 0000h volt
	ld	a,(02A1Bh)		; flag bájt A reg.-be
	bit	4,a			; könyvtárjelzõ bit vizsgálata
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
L1DAB:	push	hl
	push	ix
	pop	de			; DE= FCB1 címe
	ld	hl,00030h		; HL= egy FCB hossza (48 bájt)
	add	hl,de
	ld	c,l			; BC-be FCB2 címe
	ld	b,h
	pop	hl
	ret


;
;
;	IX beállítása FCB3-ra, FCB3 inicializálása használatlan FCB-nek
;	in: -
;	out:  A - 0FFh
;	      C - 000h
;	     DE - FCB3 címe
;	     IX - FCB3 címe
;
L1DB7:	xor	a
	ld	ix,02A9Ah		; IX= FCB3 címe
	push	ix
	pop	de			; DE= FCB3 címe
	ld	(ix+006h),a		; keresési attribútum nullázása
	ld	(ix+007h),a		; meghajtó sorszám nullázása (default meghajtó)
	ld	c,a			; C= 000h
	dec	a			; A reg.= 0FFh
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
L1DC9:	call	L1D2F			; megadott útvonalnév elemzése, és CY-ben adott jelzés értelmezése
	call	L1C62			; hibakód beállítása A reg.-ben, ha nincs megfelelõ útvonalnév megadva
	push	hl
	ld	hl,L135E		; HL a lehetséges paraméterek táblázatára mutat
	call	z,L1DDF			; ha eddig nem volt hiba, záró karakter utáni karakterláncban opcionális paraméterek keresése
	pop	hl
	ret


;
;
;	Talált opciós paraméternek megfelelõ bit beállítása a flag bájtban
;	in:  HL - az opciós paraméter utáni bájtkódra mutat
;	out: -
;
L1DD8:	ld	a,(02A20h)		; eddigi opciós bitek A reg.-be
	or	(hl)			; talált opció bitjeinek beállítása
	inc	de			; feldolgozott parancssori karakter mutatójának növelése
	pop	hl
	.db	00Eh			; a következõ bájttal: LD C,0AFh -> elfedi XOR A-t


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
L1DDF:	xor	a			; A reg.= 000h, ZF=1 -> C reg.-ben van az elsõ karakter
	set	0,a			; 0.bit beállítása a flag bájtban
	ld	(02A20h),a		; flag mentése
	exx
	ld	c,a			; flagbájt C'-be is
	exx
	push	hl
	call	L1C6B			; hátralévõ karakterláncban paraméter keresése (ZF=1)
	ld	a,c			; utoljára kiolvasott karakter ellenõrzése
	cp	02Fh			; összehasonlítás '/'-el
	jr	nz,L1E01		; ugrás, ha nem '/' az utolsó karakter
L1DF1:	ld	a,(de)			; következõ karakter A reg.-be
	call	L0F6E			; angol kisbetû nagybetûvé alakítása
	cp	(hl)			; összehasonlítás a HL által mutatott karakterrel
	inc	hl			; HL az opciós paraméter utáni bájtkódra mutat
	jr	z,L1DD8			; ugrás, ha megegyeznek a paraméter karakterek
	inc	hl
	ld	a,(hl)			; következõ összehasonlítandó karakter A reg.-be
	or	a
	jr	nz,L1DF1		; ugrás, ha még nem ért a táblázat végére
	or	08Eh			; hibakód: .IPARAM - érvénytelen paraméter
	.db	0CAh			; a következõ két bájttal: JP Z,LAF1B -> elfedi DEC DE-t és XOR A-t
L1E01:	dec	de			; DE visszaléptetése az utolsó feldolgozott karakterre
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
L1E05:	ld	a,(ix+043h)		; A reg.= FCB2 attribútum bitjei
	cpl				; bitek negálása
	ld	l,a			; negált bitek L-be
	ld	a,(02A20h)		; A reg.= parancssorban megadott opcionális paraméterek flagbájtja
	or	l			; paraméter flagbájt VAGY-olása az attribútum bitekkel
	cpl				; az eredmény visszanegálása
	and	017h
L1E11:	ld	a,0A1h			; hibakód: .NOFIL - a fájl nem található
	scf
	ret	nz			; visszatérés, ha nem egyezik az eredmény
	ld	a,(02A1Bh)		; másik flagbájt A reg.-be
	and	l			; ÉS kapcsolat a negált attribútum bitekkel
	and	010h
	jr	nz,L1E11		; ugrás, ha a 4. bit (alkönyvtár) nem lett 0 (hiba)
	ret


;
;	Az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
;	A speciális karakterek halmaza korlátozott (':'  '-'  '.' kihagyva)
;
L1E1E:	.db	006h			; következõ bájtokkal: LD B,006h és NOP


;
;
;	Az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
;	in:  HL - a karakterláncra mutat
;	out:  A - karakter
;	     HL - aktuális karakterre mutat
;	     CY - nem speciális karakter (speciális a nulla is) volt az elsõ karakter vagy 256 karaktert dolgozott fel eddig
;	     ZF - ZF=1 -> elérte a sor végét (záró nullát vagy a 256. karaktert)
;
L1E1F:	ld	b,000h			; B = 000h -> összes speciális karakter ellenõrzése lesz
	call	L1E32			; következõ karakter olvasása a stringbõl SPACE és TAB karakterek kiszûrésével
	inc	c
	jr	z,L1E2C			; ugrás, ha már az elsõ karakter nem SPACE vagy TAB volt
	call	L1E2C
	or	a
	ret
;
L1E2C:	call	L1E49			; A reg.-ben lévõ karakter speciális karakter-e ?
	ret	c			; visszatérés, ha nem
	ret	z			; visszatérés, ha nulla karakter volt
	inc	hl			; HL a következõ karakterre mutat

;
;
;	Egy feldolgozható karakter olvasása a parancssorból, SPACE és TAB karakterek kiszûrésével
;	in:  HL - az aktuális karakterre mutat a parancssorban
;	out:  A - kiolvasott nem szóköz vagy TAB karakter
;	     HL - a kiolvasott karakter pozíciójára mutat
;
L1E32:	ld	c,000h
L1E34:	dec	c			; számláló csökkentése
	scf
	ret	z			; visszatérés ha elérte a sor végét
	call	L1E3E			; egy karakter olvasása a parancssorból
	ret	nc			; visszatérés, ha nem szóköz vagy TAB
	inc	hl			; HL a következõ karakterre mutat
	jr	L1E34			; ugrás az ismétlésre


;
;
;	Egy karakter olvasása a parancssorból
;	in:  HL - a karakter címére mutat
;	out:  A - kiolvasott karakter
;	     CY - CY=1 -> szóköz vagy TAB karaktert olvasott
;	     ZF - ZF=1 -> lezáró nulla
;
L1E3E:	ld	a,(hl)

;
;	A reg.-ben lévõ karakter kielemzése
;
L1E3F:	cp	020h			; szóköz ?
	scf
	ret	z
	cp	009h			; TAB ?
	scf
	ret	z
	or	a			; CY= 0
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
L1E49:	push	hl			; regiszterek mentése
	push	bc
	ld	hl,L1E62		; HL a teljes speciális karakter táblázat elejére mutat
	ld	c,00Ch			; 12 karakter lesz
	inc	b			; B ellenõrzése
	dec	b
	jr	z,L1E5A			; ugrás, ha B=0
	ld	hl,L1E65		; HL csak a rész táblázatra mutat
	ld	bc,00009h		; csak 9 karakter lesz
L1E5A:	cpir				; A reg. tartalmának keresése a táblázatban
	pop	bc			; regiszterek helyreállítása
	pop	hl
	scf				; CY=1
	ret	nz			; visszatérés, ha A reg. tartalma nem található a táblázatban
	or	a			; CY=0
	ret

	
;
;	Speciális karakterek táblázata
;
L1E62:	.db	03Ah,02Dh,02Eh		; ':'  '-'  '.'
L1E65:	.db	020h,009h,03Bh		; SPACE, TAB, ';'
	.db	02Ch,03Dh,02Fh		; ','  '='  '/'
	.db	05Bh,05Dh,000h		; '['  ']'  NULL


;
;
;	Egy feldolgozható karakter olvasása a parancssorból (BC mentésével)
;	in:  HL - a parancssor elsõ karakterére mutat
;	out:  A - kiolvasott nem szóköz vagy TAB karakter
;	     HL - a kiolvasott karakter pozíciójára mutat
;	     ZF - ZF=1 -> lezáró nulla
;	     BC,DE - megõrzõdik
;
L1E6E:	push	bc
	call	L1E32			; egy feldolgozható karakter olvasása a parancssorból
	pop	bc
	ret


;
;
;	8 bites szám beolvasása HL mutatta stringbõl
;	in:  HL - karakterláncra mutat
;	out:  A - hibakód  
;	      C - binárisra konvertált 8 bites szám
;	     HL - az utoljára feldolgozott karakterre mutat
;
L1E74:	call	L1E97			; HL mutatta karakter decimális számjeggyé konvertálása
	jr	c,L1E8F			; ugrás, ha nem számjegy volt
	xor	a			; A reg.= 0
L1E7A:	ld	c,a			; eddigi konverziók eredménye C-be
	call	L1E97			; HL mutatta karakter decimális számjeggyé konvertálása
	ld	b,a			; konvertált számjegy B-be
	ccf
	sbc	a,a
	ret	z			; visszatérés, ha a legutolsó konvertálás sikertelen volt (A reg.= 0)
	inc	hl			; HL a következõ karakterre mutat
	ld	a,c
	call	L1E93			; A reg.= C * 4
	call	nc,L1E93		; A reg.= C * 10
	jr	c,L1E8F			; ugrás, ha túlcsordulás volt
	add	a,b			; egyesek hozzáadása A reg.-hez
	jr	nc,L1E7A		; ugrás, ha a szám még ábrázolható egy bájton
L1E8F:	ld	a,08Fh			; hibakód: .BADNO - érvénytelen szám
	or	a
	ret


;
;
;	Segédrutin 10-zel való szorzáshoz
;	/ A reg.= (A reg. + C) * 2 /
;
L1E93:	add	a,c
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
L1E97:	ld	a,(hl)			; HL mutatta karakter A reg.-be
	sub	030h
	ret	c			; visszatérés, ha A reg. < '0'
	cp	00Ah
	ccf				; CY=1 ha A reg. > 9
	ret


;
;
;	További nem speciális karakterek keresése a parancssorban hibakód beállítással
;	in:  HL - karakterláncra mutat
;	out:  A - hibakód
;	     HL - az utoljára feldolgozott karakterre mutat
;	     ZF - ZF=1 -> nem volt hiba
;
L1E9F:	push	bc
	call	L1E1E			; az elsõ speciális karakter utáni hasznos (nem SPACE vagy TAB) karakter beolvasása
	pop	bc
	sbc	a,a			; beolvasott karakter kivonása önmagából, valamint CY értékét is
	and	08Eh			; hibakód: .IPARM - érvénytelen paraméter
	ret	nz			; visszatérés, ha még voltak nem speciális karakterek
	call	L1E6E			; következõ feldolgozható karakter olvasása a parancssorból 
	xor	a			; hibakód nullázása
	ret


;
;
;	Nem hívott rutin, címe: 1EAD
;
	ld	l,e
	ld	h,d
	inc	hl
	inc	hl
	ld	a,(hl)
	cp	03Ah
	scf
	ret	nz
	dec	hl
	ld	a,(hl)
	inc	hl
	inc	hl
	call	L0F6E
	cp	05Bh
	ccf
	ret	c
	sub	041h
	ret	c
	inc	a
	ex	af,af'
	ld	a,b
	cp	002h
	ret



;
;
;	Adatbájt beírása a diszk RAM megadott címére
;	megj.: az írandó cím a hívó CALL utasítást követõ 2 bájton helyezkedik el
;	in:   A - beírandó érték
;	out:  A - megõrzõdik
;	      F - flag-ek beállítva egy OR A utasítással
;
L1ECA:	ex	(sp),hl			; HL mentése, rutin visszatérési címe HL-be
	push	de			; DE mentése
	ld	e,(hl)			; hívó CALL utasítás utáni 2 bájt betöltése DE-be
	inc	hl
	ld	d,(hl)
	inc	hl
	push	af			; beírandó adat a verembe
	ld	a,0F0h			; U0,U1,U2,EXT/IOMEM lapozás
	di
	out	(002h),a		; memórialapozás beállítása
	pop	af			; A reg.= írandó adat
	ld	(de),a			; változó beállítása
L1ED8:	push	af			; A reg. tartalmának mentése
	ld	a,0B0h			; U0,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	ei
	pop	af			; A reg. helyreállítása
	pop	de			; DE helyreállítása
	ex	(sp),hl			; megnövelt visszatérési cím a verembe, HL helyreállítása
	or	a
	ret


;
;
;	Adatbájt kiolvasása a diszk RAM megadott címérõl
;	megj.: az olvasandó cím a hívó CALL utasítást követõ 2 bájton helyezkedik el
;	in:  -
;	out:  A - kiovasott érték
;	      F - flag-ek beállítva egy OR A utasítással
;
L1EE3:	ex	(sp),hl			; HL mentése, rutin visszatérési címe HL-be
	push	de			; DE mentése
	ld	e,(hl)			; hívó CALL utasítás utáni 2 bájt betöltése DE-be
	inc	hl
	ld	d,(hl)
	inc	hl
	ld	a,0F0h			; U0,U1,U2,EXT/IOMEM lapozás
	di
	out	(002h),a		; memórialapozás beállítása
	ld	a,(de)			; adat kiolvasása a megadott diszk RAM címrõl
	jr	L1ED8			; ugrás a befejezésre


;
;
;	Parancssorban adott periféra-azonosító keresése és a megfelelõ paraméter visszaadása
;	in:  HL - karakterláncra mutat
;	     CY - CY=0 -> 0. paraméter (input)   CY=1 -> 1. paraméter (output)
;	out:  A - a perifériához tartozó választott sorszámú paraméter
;	     BC - megõrzõdik
;	     DE - megõrzõdik
;	     HL - az utolsó feldolgozott karakter utáni címre mutat
;	     ZF - a kiolvasott paraméter 7.bitje alapján beállítva
;
L1EF1:	push	bc			; regiszterek mentése
	push	de
	push	af
	ld	de,L1F28		; táblázatcím DE-be
L1EF7:	push	hl			; kezdõ karakterpozíció mentése
	ld	b,003h			; B= 3 karaktert fog összehasonlítani
L1EFA:	ld	a,(de)			; A reg.= aktuális karakter a táblázatból
	or	a
	jr	z,L1F10			; ugrás, ha elérte a táblázatot záró nulla bájtot
	ld	c,a			; táblázatból olvasott karakter C-be
	ld	a,(hl)			; A reg.= parancssor aktuális karaktere
	call	L0F6E			; angol kisbetû nagybetûvé alakítása
	cp	c			; karakterek összehasonlítása
	jr	nz,L1F20		; ugrás, ha nem egyeznek meg
	inc	hl			; parancssori cím növelése
	inc	de			; táblázatbeli cím növelése
	djnz	L1EFA			; összehasonlítás folytatása a következõ karakterekkel
	ld	a,(hl)			; A reg.= a periféria azonosító utáni karakter a parancssorból
	inc	hl
	cp	03Ah			; ':'
	jr	z,L1F13			; ugrás, ha ':' követte a periféria azonosítóját
L1F10:	ld	de,L1F3D		; DE a hiba esetén beállítandó értékekre mutat
L1F13:	pop	bc			; BC= kezdõ parancssori karakterpozíció
	pop	af
	jr	nc,L1F18		; ugrás, ha belépéskor CY=0 volt
	inc	de			; DE a perifériához tartozó második adatbájtra mutat
L1F18:	ld	a,(de)			; a periféria nevet követõ adatbájt kiolvasása a táblázatból A reg.-be
	pop	de			; DE helyreállítása
	ld	b,a			; kiolvasott érték átmenetileg B-be is
	and	080h			; ZF beállítása az adat 7.bitje szerint
	ld	a,b			; adat vissza A reg.-be
	pop	bc			; BC helyreállítása
	ret
;
L1F20:	inc	de			; táblázatbeli cím növelése
	djnz	L1F20			; cím növelése az azonosító végéig
	inc	de			; további növelések, amíg DE a következõ azonosító elejére nem mutat
	inc	de
	pop	hl			; HL= kezdõ parancssori karakterpozíció helyreállítva
	jr	L1EF7			; ugrás a következõ azonosító vizsgálatára


;
;	Periféria-azonosítók és a hozzájuk tartozó paraméter-értékek táblázata
;
L1F28:	.db	"CON",001h,002h		; konzol
	.db	"PRN",0FFh,005h		; nyomtató
	.db	"AUX",003h,004h		; soros port
	.db	"NUL",000h,000h		; üres periféria
	.db	000h			; táblázatot záró nulla bájt

L1F3D:	.db	07Fh,07Fh		; értékek hibásan megadott periférianév esetére



;
;
;	Adott azonosítójú szöveg kiíratása soremeléssel
;	in:   A - azonosítószám
;	out: BC,HL - megõrzõdik
;
L1F3F:	call	L1F45			; adott azonosítójú szöveg kiíratása
	jp	L02D8			; befejezés soremeléssel a konzolon


;
;
;	Adott azonosítójú szöveg kiíratása
;	in:   A - azonosítószám
;	out: BC,HL - megõrzõdik
;
L1F45:	push	hl
	push	bc
	call	L273C			; adott azonosítószámú szöveg kezdõcímének kikeresése
	ex	de,hl			; kezdõcím DE-be
	pop	bc
	pop	hl


;
;
;	Nullával lezárt karakterlánc kiírása a konzolra
;	in:  DE - a nullával lezárt karakteláncra mutat
;	out:  A - a záró nulla karakter
;	     DE - a zárókarakter utánra mutat
;
L1F4D:	ld	a,(de)			; szöveg következõ karaktere A reg.-be
	inc	de
	or	a
	ret	z			; visszatérés, ha lezáró nulla
	call	L02DF			; karakter kiírása a konzolra
	jr	L1F4D			; ugrás a következõ karakter feldolgozására


;
;
;	Nullával lezárt karakterlánc kiírása a konzolra soremeléssel
;	in:  DE - a nullával lezárt karakteláncra mutat
;	out:  A - a záró nulla karakter
;	     DE - a zárókarakter utánra mutat
;
L1F56:	call	L1F4D			; nullával lezárt string kiírása
	jp	L02D8			; befejezés soremeléssel a konzolon


;
;
;	Aktuális meghajtó betûjelének kiírása a konzolra
;	in:  IX - FCB-re mutat
;	out:  A - hibakód
;	     BC,DE,HL - megõrzõdik
;
L1F5C:	ld	a,(ix+007h)		; meghajtó szám az FCB-bõl
	add	a,040h			; meghajtó betûjelének elõállítása
	call	L02DF			; karakter kiírása a konzolra
	ld	a,03Ah			; ':'
	jp	L02DF			; karakter kiírása a konzolra, majd visszatérés a hívóhoz


;
;
;	Fájlnév kiírása a konzolra
;	in:  BC - a fájlnevet tartalmazó FCB-re mutat (pl. FCB2)
;	     CY - CY=0 -> szóközöket is   CY=1 -> szóközök nélkül
;	out: -
;
L1F69:	sbc	a,a			; ZF beállítása CY-nek megfelelõen
	ld	hl,00008h
	add	hl,bc			; HL a fájlnévre mutat az FCB-ben
	ld	b,008h			; elõször a 8 karakteres fájlnév lesz
	jr	nz,L1F82		; ugrás, ha CY belépéskor 1 volt
	call	L1F7A			; B-ben adott számú karakter kiírása a konzolra
	call	L1FA4			; szóköz kiírása a konzolra
L1F78:	ld	b,003h			; a 3 karakteres kiterjesztés kiírása
;
;	B-ben adott számú karakter kiírása a konzolra
;
L1F7A:	ld	a,(hl)			; aktuális karakter A reg.-be
	inc	hl			; mutató növelése
	call	L02DF			; karakter kiírása a konzolra
	djnz	L1F7A			; ismétlés az összes karakterre
	ret
;
L1F82:	ld	b,008h			; elõször a 8 karakteres fájlnév lesz
L1F84:	ld	a,(hl)			; aktuális karakter A reg.-be
	inc	hl			; mutató növelése
	cp	020h			; karakter vizsgálata
	call	nz,L02DF		; ha nem szóköz, akkor a karakter kiírása a konzolra
	djnz	L1F84			; ismétlés az összes karakterre
	ld	a,(hl)			; kiterjesztés elsõ karaktere A reg.-be
	cp	020h			; karakter vizsgálata
	jr	z,L1F94			; ugrás, ha szóköz (kiírja)
	ld	a,02Eh			; A reg.= '.'
L1F94:	call	L02DF			; karakter kiírása a konzolra
	call	L1F78			; kitejesztés 3 karakterének kiírása
					; majd befejezés egy további szóköz kiírásával

;
;	A reg.-ben lévõ karakter (ZF=0) vagy SPACE (ZF=1) kiírása
;
L1F9A:	jr	nz,L1FE3		; ha ZF= 0, befejezés közvetett ugrással a karakter kiírása funkción keresztül
	.db	0F6h			; a következõ bájjtal: OR 037h -> CY=0 -> csak egy szóközt ír ki (és elfedi SCF-t is)

;
;	3 szóköz karakter kiírása
;
L1F9D:	scf
	call	c,L1FA1			; 3 szóköz kiírása, ha CY=1
L1FA1:	call	c,L1FA4

;
;	Szóköz kiírása a konzolra
;
L1FA4:	ld	a,020h			; A reg.= szóköz kódja
	jr	L1FE3			; befejezés közvetett ugrással a karakter kiírása funkción keresztül



;
;
;	Elfoglalt lemezterület kiírása a konzolra
;	in:  HL - a kiírandó 4 bájtos bináris szám
;	out:    -
;
L1FA8:	push	hl			; kiírandó szám címének mentése
	ld	e,(hl)			; alsó szó betöltése DE-be
	inc	hl
	ld	d,(hl)
	inc	hl
	ld	a,(hl)			; felsõ szó alsó bájtja A reg.-be
	inc	hl
	or	(hl)			; felsõ szó felsõ bájtjának ellenõrzése
	jr	nz,L1FCD		; ugrás, ha a felsõ szó nem 0000h
	ld	a,d
	and	0FCh			; alsó szó felsõ bájtjának ellenõrzése
	jr	nz,L1FCD		; ugrás, ha a felsõ 6 bitje nem nulla (az alsó szó nagyobb 1024-nél)
	ex	de,hl			; HL= az alsó szó (< 1 kbájt)
	pop	de			; DE= kiírandó szám címe
	ld	a,00Ah			; A reg.-ben " byte" szöveg azonosítója

;
;
;	HL-ben adott szám kiírása a megadott szöveg kiséretében
;	in:   A - szöveg azonosítója
;	     HL - 16 bites szám
;	out:    -
;
L1FBB:	push	hl
	push	af			; szövegazonosító mentése
	call	L2084			; HL-ben adott 16 bites bináris szám kiírása decimális ASCII formátumban a konzolra
	pop	af			; azonosító vissza A reg.-be
	call	L1F45			; adott azonosítójú szöveg kiíratása
	pop	hl			; HL= kiírt 16 bites szám
	dec	hl			; szám csökkentése
	ld	a,h
	or	l
	ret	z			; visszatérés ha HL= 0001h volt
	ld	a,073h			; A reg.= 's'  (-> "bytes" vagy "files")
	jr	L1FE3			; befejezés közvetett ugrással a karakter kiírása funkción keresztül


;
;	Elfoglalt terület kiírása kB-ban
;
L1FCD:	ld	c,00Ah			; C= 10 bittel kell a számot jobbra léptetni (osztás 1024-el)
L1FCF:	push	hl			; szám kezdõcíme a verembe
	ld	b,004h			; 4 bájtot fog elforgatni
	or	a			; CY= 0
L1FD3:	rr	(hl)			; aktuális bájt jobbra léptetés eggyel
	dec	hl
	djnz	L1FD3			; ismétlés mind a 4 bájtra
	pop	hl
	dec	c			; léptetés számának csökkentése
	jr	nz,L1FCF		; ismétlés, amíg kell
	pop	de			; DE= kiírandó szám címe
	xor	a			; A= 00h (bevezetõ nullák elhagyása)
	call	L2091			; DE mutatta 4-bájtos szám kiírása decimális ASCII formátumban a konzolra
L1FE1:	ld	a,04Bh			; A reg.= 'K'
L1FE3:	jp	L02DF			; karakter kiírása a konzolra, majd vissza a hívóhoz


;
;
;	Idõ kiírása a konzolra (óra:perc)
;	in:  HL - a 2 bájton kódolt idõ felsõ bájtjának címe (ld. pdf 62. oldal)
;	out:    -
;
L1FE6:	ld	a,020h			; A reg.= SPACE
	call	L02DF			; karakter kiírása a konzolra
	ld	b,a			; B = 00h  (CY=0)
	ld	a,(hl)			; idõ felsõ bájt A reg.-be
	rra
	rra
	rra
	and	01Fh			; A reg. jobbra léptetve 3-al, majd az alsó 5 bit megtartása
	ld	c,a			; C = óra
	call	L1EE3			; adatbájt kiolvasása a diszk RAM megadott címérõl
;
	.dw	0D01Fh			; DTFORM változó
;
	ld	a,c			; A reg.= óra
	jp	m,L200B			; ugrás, ha DTFORM-ban a 7.bit=1 -> 24 órás formátum (ld. pdf 118. oldal)
	ld	b,061h			; B = 'a' (délelõtt)
	cp	00Ch
	jr	c,L2006			; ugrás, ha az óra < 12
	sub	00Ch			; csökkentés 12-vel
	ld	b,070h			; B = 'p' (délután)
L2006:	or	a
	jr	nz,L200B		; ugrás, ha az óra nem 00
	ld	a,00Ch			; egyébként 12-re állítja
L200B:	call	L2070			; A reg.-ben lévõ bináris szám kiírása kétjegyû decimálisként
	ld	a,03Ah			; A reg.= ':'
	call	L02DF			; karakter kiírása a konzolra
	ld	a,(hl)			; idõ felsõ bájt A reg.-be
	dec	hl
	rl	(hl)			; alsó bájt forgatása balra CY-n keresztül
	rla				; kilépõ bitek beforgatása A reg.-be
	rl	(hl)
	rla
	rl	(hl)
	rla
	and	03Fh			; 3 bit átléptetése után A reg. alsó 6 bitjének megtartása (percek)
	call	L2070			; A reg.-ben lévõ bináris szám kiírása kétjegyû decimálisként
	xor	a
	or	b			; A reg.= B és flag-ek állítása
	ret	z			; visszatérés, ha B=0 volt (24 órás mód) , egyébként kiírja a napszakot ('a' vagy 'p')
L2026:	jr	L1FE3			; befejezés közvetett ugrással a karakter kiírása funkción keresztül


;
;
;	Dátum kiírása a konzolra
;	in:  HL - a 2 bájton kódolt dátum címe (ld. pdf 62. oldal)
;	out:  A - a dátum megjelenítési formátum kód
;
L2028:	ld	a,(hl)			; alsó bájt A reg.-be
	and	01Fh
	ld	c,a			; C= napok
	ld	a,(hl)			; alsó bájt ismét A reg.-be
	inc	hl
	ld	h,(hl)			; felsõ bájt H-ba
	srl	h			; alsó bit CY-be, H= relatív év
	rla
	rla
	rla
	rla				; A reg.= hónap
	and	00Fh			; csak az alsó 4 bit meghagyása
	ld	l,a			; L= hónap
	call	L1EE3			; adatbájt kiolvasása a diszk RAM megadott címérõl
;
	.dw	0D01Fh			; DTFORM változó
;
	add	a,a
	add	a,a			; A reg. balraléptetve 2 bittel
	jr	nz,L2043		; ugrás, ha nem 0 (nem a default angol dátum sorrend kell)
	ld	a,06Ch			; angol dátumformátum (ld. pdf 118. oldal)
L2043:	ld	b,003h			; B= ciklus számláló -> 3 kétjegyû számot ír ki (00-00-00)
	ld	e,020h			; E= a szám elõtt kiírandó karakter (az elsõnél SPACE)
L2047:	rlca
	rlca				; A reg. balra forgatva 2 bittel
	push	af			; A reg. mentése
	and	003h			; baloldali mezõ kódjának maszkolása
	ld	d,a			; kód D-be
	jr	z,L205A			; ugrás, ha nulla
	ld	a,c			; A reg.= napok
	dec	d
	jr	z,L205A			; ugrás, ha D=1 volt
	ld	a,l			; A reg.= hónap
	dec	d
	jr	z,L205A			; ugrás, ha D=2 volt
	ld	a,h			; A reg.= relatív év
	add	a,050h			; növelés 80-al (csak 2 számjegyû az év megjelenítése is)
L205A:	ld	d,a			; D= a kiírandó érték
	ld	a,e			; A reg.= számot megelõzõ karakter (SPACE vagy '-')
	call	L02DF			; karakter kiírása a konzolra
	ld	a,d			; A reg.= a kiírandó érték
	cp	064h
	jr	c,L2066			; ugrás, ha kisebb 100-nál
	sub	064h
L2066:	call	L2070			; A reg.-ben lévõ bináris szám kiírása kétjegyû decimálisként
	pop	af
	ld	e,02Dh			; E= '-'
	djnz	L2047			; ismétlés a teljes dátum kiírásáig
	or	a			; A reg.-ben a dátum megjelenítési formátum kód
	ret


;
;
;	A reg.-ben lévõ bináris szám kiírása kétjegyû decimálisként
;	in:   A - 8 bites szám
;	out: -
;
L2070:	ld	e,02Fh			; E= az ASCII '0' karaktert megelõzõ kód
L2072:	sub	00Ah			; A reg.= A reg. - 10
	inc	e
	jr	nc,L2072		; ugrás, ha A reg. >= 10 volt
	ld	d,a			; maradék mentése D-be (0 - az egyesek száma)
	ld	a,e			; A reg.= tízes helyiérték karaktere
	call	L02DF			; karakter kiírása a konzolra
	ld	a,d			; maradék vissza A reg.-be
	add	a,03Ah			; korrigálás a '9' karaktert követõ számértékkel
	jr	L2026			; közvetett ugrás a karakter kiírására, majd visszatérés


;
;
;	8 bites bináris szám kiírása decimális ASCII formátumban a konzolra
;	in:   A - 8 bites szám
;	out: -
;
L2081:	ld	l,a			; HL= kiírandó szám 16 biten ábrázolva
	ld	h,000h

;
;
;	16 bites bináris szám kiírása decimális ASCII formátumban a konzolra
;	megj.: a szám eleji bevezetõ nullákat levágja
;	in:  HL - kiírandó 16 bites szám
;	out: -
;
L2084:	ex	de,hl			; 16 bites szám DE-be
	ld	hl,02A25h		; HL a 4-bájtos munkaterületre mutat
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
;
;	DE mutatta 4-bájtos szám kiírása decimális ASCII formátumban a konzolra
;	in:  A - bevezetõ nullák helyett kiírandó karakter
;	    DE - kiírandó szám
;	out:   -
;
L2091:	exx
	ld	e,a			; E'= bevezetõ nullák helyett kiírandó karakter
	ld	d,030h			; D'= a '0' ASCII kódja
	exx
	ld	hl,L20C7		; HL a decimális helyiértékek táblázatára mutat
L2099:	ld	a,(hl)			; a táblázatban következõ 4-bájtos szám LSB bájtjának vizsgálata
	dec	a
	jr	nz,L20A0		; ugrás, ha ez nem az 1-es (az utolsó helyiérték)
	exx
	ld	e,d			; ha az utolsó helyiérték, akkor E'= 030h
	exx
L20A0:	xor	a			; A reg.= 00h  CY=0
	ld	c,a			; C= 00h (az osztás eredményét tárolja)
L20A2:	push	hl			; aktuális számok címének mentése
	push	de
	ld	b,004h			; 4-bájtosak a számok
L20A6:	ld	a,(de)			; DE által mutatott számból a HL által mutatott szám kivonása
	sbc	a,(hl)
	ld	(de),a			; eredmény tárolása a DE által mutatott címen
	inc	hl			; mutatók növelése
	inc	de
	djnz	L20A6			; ismétlés a hátralévõ bájtokra
	pop	de			; mutatók ismét az LSB bájtokra mutatnak
	pop	hl
	inc	c			; kivonások számlálása (1-el többet számol mint ahányszor ki lehet vonni)
	jr	nc,L20A2		; ismétlés, ha a legutolsó kivonásnál nem volt alulcsordulás
	call	L20E8			; az utoljára kivont szám hozzáadása DE mutatta számhoz
	ld	a,c			; A reg.-ben az osztás eredményének egész része +1
	exx
	dec	a			; A reg.-ben a korrekt eredmény
	jr	z,L20BD			; ugrás, ha az eredmény 0 (csak az adott helyiértéken)
	add	a,d			; A reg.= decimális számjegy ASCII kódja (és ZF=0)
	ld	e,d			; E'= 030h  (ASCII '0' karakter)
	.db	028h			; a következõ bájttal: JR Z,L2071  -> elfedi OR E -t
L20BD:	or	e			; utolsó számjegynél vagy ha volt már értékes számjegy E'= 030h, egyébként 000h
	call	nz,L02DF		; karakter kiírása a konzolra (ha nem 000h)
	exx
	ld	a,(hl)			; A reg.= következõ szám LSB bájtja a táblázatból
	inc	a
	jr	nz,L2099		; ugrás, ha még nem a táblázat záró bájtja
	ret


;
;
;	Decimális helyiértékeknek megfelelõ számok táblázata
;	(4 bájtos bináris számok, LSB->MSB sorrendben letárolva)
;
L20C7:	.db	080h,096h,098h,000h		;  10 millió hexadecimálisan (LSB->MSB)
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
L20E8:	push	de			; DE mentése
	ld	b,004h			; 4 bájt lesz
	or	a			; CY=0
L20EC:	ld	a,(de)
	adc	a,(hl)			; szám hozzáadása az átvitel figyelembe vételével
	ld	(de),a
	inc	hl			; mutatók növelése
	inc	de
	djnz	L20EC			; ismétlés az összes bájtra
	pop	de			; DE visszaállítása
	ret


;
;
;	Hibaüzenet kiírása
;	in:  A - hibakód
;	out: -
;
L20F5:	ld	c,a			; hibakód C-be
	call	L02D8			; soremelés a konzolon
	ld	a,003h			; A reg.= "*** " azonosítója
	call	L1F45			; adott azonosítójú szöveg kiíratása
	ld	a,c			; hibakód vissza A reg.-be
	cp	040h
	ld	a,005h			; A reg.= "User error " azonosítója
	jr	c,L210D			; ugrás, ha a hibakód kiseb 040h-nál
	ld	a,c			; hibakód ismét A reg.-be
	call	L273C			; hibakódnak megfelelõ szöveg kezdõcímének kikeresése
	jr	nc,L2115		; ugrás, ha talált megfelelõ szöveget
	ld	a,004h			; egyébként A reg.= "System error " azonosítója
L210D:	call	L1F45			; adott azonosítójú szöveg kiíratása
	ld	a,c			; hibakód ismét A reg.-be
	call	L2081			; 8 bites bináris szám kiírása decimális ASCII formátumban a konzolra
	scf				; CY=1 -> a következõ rutinhívást átlépi
L2115:	call	nc,L1F45		; adott azonosítójú szöveg kiíratása
	jp	L02D8			; soremelés a konzolon majd visszatérés a hívóhoz


;
;
;	Sor beolvasása a konzolról
;	in:  -
;	out: HL - a beolvasott sor hosszbájtjára mutat
;	     BC,DE - megõrzõdik
;
L211B:	push	de			; regiszterek mentése
	push	bc
	ld	de,02893h		; DE= input puffer címe
	ld	a,07Fh
	ld	(de),a			; tárolandó karakterek száma (127) a puffer elejére
	ld	c,00Ah			; C = pufferelt sor input
	call	0005h			; VT-DOS meghívása
	ld	hl,02894h		; HL= puffer + 1. bájt címe
	push	hl
	ld	c,(hl)			; C = pufferbe beolvasott karakterek száma
	ld	b,000h
	add	hl,bc			; HL az utolsó karakterre mutat
	inc	hl
	ld	(hl),b			; záró nulla karakter elhelyezése az utolsó karakter után
	pop	hl
	pop	bc
	pop	de
	jp	L02D8			; soremelés a konzolon majd visszatérés a hívóhoz


;
;
;	Parancssor puffer feltöltése a feldolgozás alatt álló BAT fájlból
;	in: -
;	out:  A - hibakód
;	     HL - a parancssor pufferre mutat
;
L2138:	ld	hl,02894h		; HL= parancssor puffer hosszbájtjának címe
	ld	(hl),000h		; hosszbájt nullázása
L213D:	inc	hl			; cím növelése
	ld	(hl),000h		; záró nulla bájt elhelyezése
L2140:	call	L216B			; következõ karakter olvasása a BAT fájl pufferbõl
	ld	hl,02894h		; HL= parancssor puffer elsõ hosszbájtjának címe
	ret	nz			; visszatérés, ha hiba történt
	ld	d,a			; D = 000h
	ld	a,c			; olvasott karakter A reg.-be
	cp	00Ah
	jr	z,L2140			; ugrás, ha soremelés karakter
	cp	01Ah
	jr	z,L2160			; ugrás, ha fájl vége karakter (CTRL-Z)
	sub	00Dh
	jr	z,L2162			; ugrás, ha RETURN karakter
	ld	a,(hl)			; A reg.= parancssor puffer hosszbájtja
	or	a
	jp	m,L2140			; ugrás, ha a 7.bit 1-es volt (betelt a puffer)
	inc	(hl)			; hossz növelése
	ld	e,(hl)			; hosszbájt E-be (D = 000h)
	add	hl,de			; HL az utolsó karakter címére mutat
	ld	(hl),c			; olvasott karakter tárolása
	jr	L213D			; ugrás a záró nulla elhelyezésére és a következõ karakter olvasására
;
L2160:	ld	a,0ECh			; hibakód: .EOF - fájl vége
L2162:	ld	e,a			; A reg. mentése E-be
	ld	a,(hl)			; A reg.= parancssor puffer hosszbájtja
	or	a
	ld	a,090h			; hibakód: .BUFUL - túl hosszú parancs
	ret	m			; visszatérés, ha a hosszbájt 7.bitje 1-es volt (betelt a puffer)
	ld	a,e			; korábbi hibakód visszaállítása (000h vagy .EOF)
	or	a
	ret


;
;
;	Következõ karakter olvasása a BAT fájl pufferbõl
;	in:  -
;	out:  A - hibakód
;	      C - olvasott karakter
;
L216B:	ld	hl,(0053Fh)		; HL= BAT fájl puffer bájtszámlálója
	ld	a,h
	or	l
	jr	nz,L2193		; ugrás, ha vannak még adatok a pufferben
	ld	bc,00200h		; BC= olvasandó hossz (512 bájt)
	ld	ix,00543h		; IX= BAT fájl puffer kezdõcíme
	ld	(00541h),ix		; kezdõcím az aktuális pozíció változójába is
	ld	de,00743h		; DE= BAT fájl megnyitott FCB-jének címe
	ld	a,00Fh			; funkciókód: olvasás fájlból
	call	0008h			; FISH hívása
	ld	l,c			; HL= olvasott bájtok száma
	ld	h,b
	jr	z,L218C			; ugrás, ha nem történt hiba
	cp	0ECh			; .EOF (End of file) hiba ellenõrzése
	ret	nz			; visszatérés, ha nem fájlvég hiba volt
L218C:	ld	a,b
	or	c
	jr	nz,L2193		; ugrás, ha nem nulla a beolvasott bájtok száma
	or	0ECh			; hibakód: .EOF - fájl vége (valamint a flag-ek beállítása)
	ret
;
L2193:	dec	hl			; bájtszámláló csökkentése
	ld	(0053Fh),hl		; új érték visszaírása a változóba
	ld	hl,(00541h)		; aktuális cím HL-be
	ld	c,(hl)			; aktuális karakter betöltése C-be
	inc	hl			; cím növelése
	ld	(00541h),hl		; új érték visszaírása a változóba
	xor	a			; hibakód törlése
	ret



;
;
;	Üzenetek táblázata
;	0. bájt - üzenet hossza
;	1. bájt - üzenet sorszáma
;	2. bájt - üzenet elsõ karaktere
;	n. bájt - lezáró 000h bájt
;
L21A1:
	.db	002h,001h,"Yy",000h
	.db	002h,002h,"Nn",000h
	.db	004h,003h,"*** ",000h
	.db	00Dh,004h,"System error ",000h
	.db	00Bh,005h,"User error ",000h
	.db	00Dh,006h,"Directory of ",000h
	.db	010h,007h,"Volume in drive ",000h
	.db	004h,008h," is ",000h
	.db	00Ch,009h," has no name",000h
	.db	005h,00Ah," byte",000h
	.db	004h,00Bh," in ",000h
	.db	005h,00Ch," file",000h
	.db	005h,00Dh," free",000h
	.db	017h,00Eh,"Erase all files (Y/N)? ",000h
	.db	010h,00Fh,"Destroy data on ",000h
	.db	008h,010h," (Y/N)? ",000h
	.db	01Ch,011h,"Press RETURN to continue... ",000h
	.db	010h,012h,"Current date is ",000h
	.db	003h,013h,"Sun",000h
	.db	003h,014h,"Mon",000h
	.db	003h,015h,"Tue",000h
	.db	003h,016h,"Wed",000h
	.db	003h,017h,"Thu",000h
	.db	003h,018h,"Fri",000h
	.db	003h,019h,"Sat",000h
	.db	010h,01Ah,"Enter new date: ",000h
	.db	010h,01Bh,"Current time is ",000h
	.db	010h,01Ch,"Enter new time: ",000h
	.db	012h,01Dh,"Disk card version ",000h
	.db	012h,01Eh,"Cartridge version ",000h
	.db	012h,01Fh,"COMMAND   version ",000h
	.db	01Ch,020h,"Terminate batch file (Y/N)? ",000h
	.db	017h,021h,"Cannot load COMMAND.COM",000h
	.db	021h,022h,"Insert COMMAND.COM disk in "
	.db	"drive ",000h						; elõzõ sor folytatása
	.db	010h,0F5h,"CTRL-ESC pressed",000h
	.db	00Bh,0ECh,"End of file",000h
	.db	009h,0BCh,"Not ready",000h
	.db	00Ch,0BAh,"Verify error",000h
	.db	00Ah,0B9h,"Data error",000h
	.db	010h,0B8h,"Sector not found",000h
	.db	014h,0B7h,"Write protected disk",000h
	.db	010h,0B6h,"Unformatted disk",000h
	.db	00Eh,0B5h,"Not a DOS disk",000h
	.db	00Ah,0B4h,"Wrong disk",000h
	.db	013h,0B3h,"Wrong file for file",000h
	.db	011h,0B1h,"Incompatible disk",000h
	.db	00Bh,0B0h,"Invalid FAT",000h
	.db	016h,0ADh,"Disk operation aborted",000h
	.db	00Dh,0ABh,"Invalid drive",000h
	.db	017h,0AAh,"Invalid pathname string",000h
	.db	010h,0A9h,"Invalid filename",000h
	.db	017h,0A8h,"Invalid file attributes",000h
	.db	019h,0A7h,"Invalid . or .. operation",000h
	.db	011h,0A5h,"File access error",000h
	.db	013h,0A4h,"Root directory full",000h
	.db	009h,0A3h,"Disk full",000h
	.db	012h,0A2h,"Duplicate filename",000h
	.db	00Eh,0A1h,"File not found",000h
	.db	013h,0A0h,"Directory not found",000h
	.db	016h,09Fh,"Invalid directory move",000h
	.db	013h,09Eh,"Directory not empty",000h
	.db	012h,09Dh,"System file exists",000h
	.db	010h,09Ch,"Directory exists",000h
	.db	00Bh,09Bh,"File exists",000h
	.db	00Eh,09Ah,"Read only file",000h
	.db	017h,099h,"Invalid variable number",000h
	.db	00Fh,098h,"Invalid MAPDISK",000h
	.db	00Ch,097h,"Invalid date",000h
	.db	00Ch,096h,"Invalid time",000h
	.db	013h,093h,"Invalid COMMAND.COM",000h
	.db	00Eh,092h,"CTRL-C pressed",000h
	.db	014h,091h,"Unrecognised command",000h
	.db	010h,090h,"Command too long",000h
	.db	00Eh,08Fh,"Invalid number",000h
	.db	011h,08Eh,"Invalid parameter",000h
	.db	01Ah,08Dh,"Wrong number of parameters",000h
	.db	011h,08Ch,"Not enough memory",000h
	.db	021h,08Ah,"File cannot be copied onto"
	.db	" itself",000h						; elõzõ sor folytatása
	.db	013h,089h,"Invalid PATH string",000h
	.db	017h,088h,"File for HELP not found",000h
	.db	012h,087h,"Invalid device use",000h
	.db	0FFh


;
;	Adott azonosítószámú szöveg kezdõcímének kikeresése
;	in:   A - azonosítószám
;	out: BC - megõrzõdik
;	     HL - nullával lezárt üzenet kezdõcíme
;	     CY - CY=1 -> nem található adott azonosítószámmal üzenet
;
L273C:	push	bc
	ld	hl,L21A1		; HL= táblázat kezdõcíme
	ld	bc,00000h
L2743:	add	hl,bc
	ld	c,(hl)			; 0. bájt: üzenet hossza
	inc	c
	scf
	jr	z,L274E			; ha a táblázatot záró 0FFh-t talál, visszatér CY=1-el
	inc	hl
	cp	(hl)			; 1. bájt: üzenet sorszáma
	inc	hl
	jr	nz,L2743		; ugrás a következõ üzenet vizsgálatára, ha a sorszám nem egyezik
L274E:	pop	bc
	ret


;
;	Kisbetûbõl nagybetûvé alakítás
;	in:  A - átalakítandó karakter
;	out: A - nagybetûvé alakított karakter
;
L2750:	cp	061h			; összehasonlítás az 'a' betûvel
	ret	c			; visszatér, ha kisebb
	cp	07Bh			; kisbetûk felsõ határa
	jr	c,L2760			; ugrás, ha kisbetû (átalakítja nagybetûvé)
	cp	090h
	ret	c			; visszatér, ha 7Bh-nál nagyobb és 90h-nál kisebb
	cp	099h
	ret	nc			; visszatér, ha 99h-nál nagyobb vagy egyenlõ
	sub	010h			; ékezetes kisbetûk nagybetûvé alakítása
	ret
;
L2760:	sub	020h			; ékezet nélküli kisbetû átalakítása nagybetûvé
	ret

	.db	000h,000h,000h,000h 

;
; További 25 bájtnyi "szemét"
;

.end

