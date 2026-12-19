;
;
;	VT-DOS kompatibilis floppy diszk illesztõ ver.1.2
;
;	0. ROM lap: inicializálások, MDD, egységkezelõ, FISH funkciók
;
;

;
;	RAM-ba másolt rutinok címei (a fordíthatóság miatt)
;
LDB2E	.equ	0DB2Eh
LDB28	.equ	0DB28h
LDBC1	.equ	0DBC1h
LDC0E	.equ	0DC0Eh




	.org	0C000h
;
	.db	"MOPS"
	.db	004h			; azonosító név hossza
	.db	"DISK"			; azonosítónév
	.dw	0DB6Fh			; VT-DOS megszakításkiszolgáló rutin címe
;
	.dw	LC21C			; inicializáló rutin címe
	.db	00Ch			; funkciók száma
	.dw	LDBC1			; megszakításkiszolgáló rutin címe
	.dw	LC499			; karakter I/O
	.dw	LC4FF			; blokk I/O
	.dw	LC35B			; fájl megnyitása
	.dw	LC53B			; fájl lezárása
	.dw	LC5D5			; blokk ellenõrzés (VERIFY)
	.dw	LC5F5			; fájlmutató beállítása
	.dw	LC5F9			; fájlmutató beállítása az akt. állapothoz képest
	.dw	LC5FD			; fájlmutató beállítása a fájl végéhez képest
	.dw	LC6E8			; CLI puffer definiálása
	.dw	LC6FD			; CLI parancs végrehajtása
	.dw	LC703			; FISH-funkció végrehajtása
;


	.org	0C02Eh
;
;
;	Egy-egy belépési pont a FISH és a DISKIO modulok eléréséhez VT-DOS-ból
;
LC02E:	jp	LCD46			; ugrás a FISH funkció végrehajtására
;
;
LC031:	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EB49h)
;
	.dw	0EB49h			; DISKIO hívása
;
	ret


;
;
;	Szektorbufferek és meghajtó táblázatok létrehozása
;	továbbá:
;	 - logikai összerendelések törlése (ha A=00h)
;	 - meghajtók alaphelyzetbe állítása
;	 - egylemezes rendszer esetén 2. fizikai meghajtó 1.-hez rendelése
;	in:   A - funkcióválasztó:
;	           0 - rendszer alaphelyzetbe állítása meghajtók számának vizsgálatával
;	         <>0 - rendszer alaphelyzetbe állítása
;	out: -
;
LC037:	ld	iy,0D080h		; IY beállítása, hogy a RAM elsõ 256 bájtja elérhetõ legyen indexelt címzéssel
	ld	(0DFF5h),iy
	ld	hl,0D067h		; HL= elsõ szektorbuffer címét tartalmazó RAM változó címe
	ld	de,0D4FAh		; DE= az elsõ szektorbuffer címe
	ld	b,004h			; 4 ciklus -> 3 szektorbuffer lesz
LC047:	dec	b			; B reg. ellenõrzése
	jr	nz,LC04C		; ugrás, ha nem az utolsó ciklus következik
	ld	d,b			; DE= 0000h (az utolsó bufferben a "következõ buffer címe" 0000h)
	ld	e,b
LC04C:	inc	b			; B reg. visszaállítása
	ld	(hl),e			; következõ szektorbuffer kezdõcímének beírása HL mutatta címre (az elõzõ szektorbuffer elejére)
	inc	hl
	ld	(hl),d
	inc	hl
	ld	(hl),000h		; fizikai egységszám nullázása a bufferben (elsõ buffernél az "aktuális szektorbuffer címe" RAM változó, alsó bájt)
	inc	hl
	ld	(hl),000h		; flag bájt nullázása a bufferben (elsõ buffernél az "aktuális szektorbuffer címe" RAM változó, felsõ bájt)
	ld	hl,0020Bh		; HL= 512 + 11 (szektorméret + 11 bájtos buffer fejléc)
	add	hl,de
	ex	de,hl			; DE a következõ szektorbuffer elejére mutat, HL az elõzõre
	djnz	LC047
	or	a
	jr	nz,LC06D		; ugrás, ha belépéskor az A-ban átadott kód nem nulla volt
	inc	(iy-05Fh)		; DEF_UNIT változó növelése  (= 001h)
	dec	(iy-05Bh)		; VERIFY változó csökkentése (= 0FFh)
	ld	b,a			; B= 00h -> minden korábbi ASSIGN mûvelet törlõdik
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D1E2h)
;
	.dw	0D1E2h			; FISH 19h: ASSING (logikai és fizikai meghajtók összerendelése)
;
	xor	a			; egységkezelõ parancskód: 0 - rendszer alaphelyzetbe állítása meghajtók számának vizsgálatával
LC06D:	call	LC0C1			; meghajtó táblázatok létrehozása, meghajtó rendszer reset
	ret	nz			; visszatérés, ha nem egymeghajtós a rendszer (vagy A<>0 volt belépéskor)
	ld	bc,00201h		; második meghajtót az elsõhöz rendeli (B= elsõ fizikai egységszám C= második fizikai egységszám)
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D1A7h)
;
	.dw	0D1A7h			; FISH 18h: MAPDISK (fizikai meghajtók egymáshoz rendelése)
;
	ret


;
;
;	Használt meghajtók megjelölése, hogy a benne lévõ lemezt ellenõrizni kell (pdf. 79. oldal)
;	in:   -
;	out:  A - A=0
;
LC07A:	ld	b,010h			; 16 meghajtót vizsgál végig
LC07C:	ld	a,b			; A reg. = logikai meghajtó sorszáma
	call	LC095			; logikai meghajtó hozzárendelési táblázatelemének kiolvasása HL-be
	ld	e,(hl)
	inc	hl
	ld	d,(hl)			; DE = fizikai meghajtó adattáblázatának kezdõcíme
	ld	a,d
	or	e
	jr	z,LC091			; ugrás, ha DE=0000h
	ld	hl,00009h
	add	hl,de			; HL= belsõ használatra fenntartott bájt címe
	ld	a,(hl)
	or	a
	jr	z,LC091			; ugrás, ha 0 volt
	ld	(hl),001h		; jelzés, hogy ellenõrizni kell a lemezt (?)
LC091:	djnz	LC07C			; ismétlés, amíg az összes logikai meghajtón végig nem ment
	xor	a			; hibajelzõk törlése
	ret


;
;
;	Logikai meghajtó hozzárendelési táblázatelemének kiolvasása
;	in:   A - logikai meghajtó
;	out:  A - hozzárendelt fizikai meghajtó (1..16)
;	     HL - fizikai meghajtó táblázatelem címe (0D0BBh táblázatban)
;
LC095:	cp	011h
	jr	c,LC09A			; ugrás, ha A reg.< 17
	xor	a			; egyébként A=0
LC09A:	push	de
	ld	de,0D0DDh		; DE=logikai meghajtók hozzárendelési táblázata
	ld	l,a
	ld	h,000h
	add	hl,de			; HL= az adott logikai mehajtó táblázatelem címe
	ld	a,(hl)			; A= hozzárendelt fizikai meghajtó
	push	af
	call	LC0B3			; meghajtónak megfelelõ táblázatelem cím betöltése HL-be
	pop	af
	pop	de
	ret


;
;
;	Fizikai meghajtó táblázatcímének kiolvasása
;	in:   A - fizikai meghajtó
;	out: DE - fizikai meghajtó táblázatára mutat
;	     ZF - ZF=1 ha nem létezõ meghajtó (DE= 0000h)
;
LC0AA:	call	LC0B3			; meghajtónak megfelelõ táblázat-cím betöltése HL-be
	ld	e,(hl)			; táblázat elem DE-be
	inc	hl
	ld	d,(hl)
	ld	a,d
	or	a			; ha D=0, akkor hiba - nem létezõ fizikai meghajtó
	ret


;
;
;	Fizikai meghajtó táblázatelem címének meghatározása
;	in:   A - fizikai meghajtó
;	out: HL - cím a belsõ RAM-ban
;
LC0B3:	cp	011h
	jr	c,LC0B8			; ugrás, ha A reg.< 17
	xor	a			; egyébként A=0
LC0B8:	ld	e,a
	ld	d,000h
	ld	hl,0D0BBh
	add	hl,de
	add	hl,de			; HL=2*meghajtó sorszáma + 0D0BBh
	ret


;
;
;	Meghajtó táblázatok létrehozása (egységleíró terület, ld. pdf 84. oldal)
;	in:   A - egységkezelõ meghívásakor használandó parancskód:
;	           0 - rendszer alaphelyzetbe állítása meghajtók számának vizsgálatával
;	           1 - rendszer alaphelyzetbe állítása
;	out: egységkezelõ visszatérési értékei
;
LC0C1:	push	af			; A reg. mentése
	ld	b,004h			; 4 meghajtó táblázat lesz (egy táblázat 96 bájt hosszú)
	ld	de,0D0EEh		; DE= az elsõ fizikai meghajtó táblázatának kezdõcíme
	ld	hl,0D0BDh		; HL= a meghajtó táblázatok címét tartalmazó táblázat 1. eleme
LC0CA:	di
	ld	(hl),e			; meghajtó táblázat kezdõcímének beírása a táblázatok címét tartalmazó táblázatba
	inc	hl
	ld	(hl),d
	inc	hl
	push	hl			; aktuális táblázatcím mentése
	ei
	ld	hl,00006h
	add	hl,de			; HL a fizikai meghajtó táblázatának 6. elemére mutat
	ld	a,004h
	sub	b
	ld	(hl),a			; meghajtó sorszám az egységkezelõnek (0..3)
	inc	hl
	inc	a
	ld	(hl),a			; aktuális egységszám
	inc	hl
	ld	(hl),a			; fizikai egységszám
	inc	hl
	ld	(hl),000h		; meghajtó idõzítõ bájt nullázása
	ld	de,00016h
	add	hl,de			; HL a fizikai meghajtó táblázatának 31. (01Fh) elemére mutat
	ld	(hl),0FFh		; a meghajtó aktuális könyvtára a fõkönyvtár
	ld	e,041h			; HL növelése 65 bájttal (aktuális útvonalnév string puffer)
	add	hl,de
	ex	de,hl			; DE= a következõ meghajtó táblázat címe
	pop	hl			; HL= a meghajtó táblázatok címét tartalmazó táblázat aktuális eleme
	djnz	LC0CA			; ismétlés az összes meghajtó táblázat létrehozásáig
	ld	hl,0D0EEh		; HL az elsõ meghajtó táblázatára mutat
	pop	af			; A reg.= belépéskori érték
	sub	001h			; CY=1 ha belépéskor A reg.= 00h volt
	sbc	a,a			; A=00h vagy 0FFh
	inc	a			; A=01h vagy 00h (ha eredetileg is 00h volt)

;
;
;	Egységkezelõ meghívása konstans, belsõ RAM-ban lévõ diszk átviteli címmel
;
LC0F6:	ld	ix,0D26Eh

;
;
;	Egységkezelõ funkciójának meghívása
;	in:   A - funkciószám
;	      B - szektorok száma (4,5,6) vagy "hordozó" bájt (8)
;	     DE - szektorcím (4,5,6)
;	     HL - meghajtó adattáblázata
;	     IX - diszk átviteli cím
;	out:  A - hibajelzõ bitek
;	      F - jelzõbitek "OR A" utasítással beállítva
;	     BC - ???
;	      B - összes átvitt szektor (4,5,6)
;	      C - még hátralévõ átvivendõ szektorok száma (4,5,6) vagy "hordozó" bájt (8)
;	     DE - ???
;	     HL - változatlan
;
LC0FA:	push	ix			; megõrzendõ regiszterértékek a verembe
	push	iy
	push	hl
	exx
	ex	af,af'
	push	hl
	push	de
	push	bc
	push	af
	ex	af,af'
	exx
	push	de
	ld	de,00006h
	add	hl,de
LC10C:	ld	c,(hl)			; C = egységszám az egységkezelõnek (0..3)
	pop	de
	call	LC77F			; egységkezelõ parancsfeldolgozójának hívása
	ex	af,af'
	call	LC123			; CTRL-ESC állapotjelzõ vizsgálata
	pop	af
	ex	af,af'
	exx
	pop	bc			; regiszterek helyreállítása
	pop	de
	pop	hl
	exx
	pop	hl
	pop	iy
	pop	ix
	or	a			; jelzõbitek A reg.-nek megfelelõen beállítva
	ret


;
;	CTRL-ESC állapotjelzõ vizsgálata
;
LC123:	ld	a,(0DFF4h)		; A reg.= STOP_FLAG másolata
	inc	a
	ret	nz			; visszatérés, ha nem 0FFh volt
	ld	a,0F5h			; hibakód: .STOP - CTRL-ESC-t nyomtak
	ex	af,af'
	cp	a			; ZF=1
	ret


;
;--------------------------------------------------------------------------------------
;		Inicializáláskor a belsõ RAM-ba kerülõ programrészek
;--------------------------------------------------------------------------------------
;


;
;
;	FISH funkciók végrehajtása a RAM-on keresztül
;
LC12D:	call	LDB2E			; rutin RAM-beli kezdõcíme: 0DB28h
	.dw	00000h			; a hívandó FISH rutin címe itt helyezkedik el
	ret				; végrehajtás után ide tér vissza, majd vissza a hívóhoz


;
;
;	Lapozó rutin
;
	ld	(0DB1Bh),a		; A reg. mentése, rutin kezdõcíme: 0DB2Eh
	ld	(0DB1Ch),de		; DE reg. mentése
	ex	(sp),hl			; HL=visszatérési cím, HL mentése
	ld	e,(hl)			; az utána lévõ két bájtra másolta be a FISH rutin címét
	inc	hl
	ld	d,(hl)			; DE=rutin címe
	inc	hl
	ex	(sp),hl			; visszatérési cím+2 és HL helyreállítva
	ld	a,(0DFFAh)
	push	af
	ld	a,d			; rutin cím felsõ bájt
	ld	(0DFFAh),a		; D5..4 bitek választanak, többi nincs bekötve
	out	(008h),a		; HBF memórialapozó regiszter (18h,28h,38h,48h)
	ld	a,(0DB1Bh)		; A reg. helyreállítása
	push	hl			; HL mentése
	ld	hl,0DB57h
	ex	(sp),hl			; visszatérési cím a verembe, HL helyreállítása
	res	4,d			; ez a két bit állította a lapozó regisztert
	res	5,d
	push	de			; rutin címe a verembe
	ld	de,(0DB1Ch)		; DE helyreállítása
	ret				; ugrás a rutinra (a vermbõl veszi ki a címet)
;
LDB57:	ex	(sp),hl			; ez a visszatérési cím a rutin meghívása után
	push	af			; A reg. mentése, a korábban mentett felsõ címbájtot HL-be másolta
	ld	a,h
	ld	(0DFFAh),a		; 0DFFAh helyreállítása
	out	(008h),a		; lapozás helyreállítása
	pop	af			; A reg. vissza
	pop	hl			; HL vissza
	ret				; visszatérés az eredeti cím+2 -re


;
;
;	Konstans stringek a RAM-ban letárolva, hogy a lapozással hívott rutinoknak
;	paraméterként átadhatóak legyenek
;
LDB62:	.db	02Eh,02Eh			; ".."
	.db	020h,020h,020h,020h,020h	; összesen 10 db. SPACE karakter
	.db	020h,020h,020h,020h,020h
LDB6E:	.db	00h				; nulla karakter, pl. üres stringhez


;
;	VT-DOS megszakításkiszolgáló rutin
;
LC174:	push	ix			; RAM címe: 0DB6Fh
	push	iy
	ld	a,(0DB1Bh)		; lapozó rutin átmeneti változóinak elmentése a verembe
	ld	hl,(0DB1Ch)		; arra az esetre, ha pont a lapozást szakította volna meg az INT
	push	af			; (az idõzítési változók frissítése rutin lapozással lesz elérve)
	push	hl
	ld	a,(0DFFFh)
	push	af
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EEC0h)
;
	.dw	0EEC0h			; Idõzítési változók frissítése
;
	out	(007h),a		; cursor/hang INT törlése
	pop	af
	ld	(0DFFFh),a
	out	(002h),a
	pop	hl			; lapozó rutin átmeneti változói vissza
	pop	af
	ld	(0DB1Ch),hl
	ld	(0DB1Bh),a
	pop	iy
	pop	ix
	ret


;
;
;	Megszakítás kiszolgáló rutin (RAM címe: 0DB99h)
;	- közvetlenül a 0038h címrõl ugrik ide a program
;	- kártya inicializálása és MOPS funkciók végrehajtása alatt aktív
;	- 0DBA8h címen eltárolt rutint hívja meg, ezek: 0DBBBh vagy 0DBD7h
;
LC19E:	push	af
	push	hl
	ld	a,(0DFFFh)		; memórialapozás másolata A reg.-be
	ld	(00003h),a		; beírása P_SAVE-be
	ld	hl,(0DBA8h)		; 0DBA8h a következõ CALL L0000 utasítás paraméterének címe
	ld	(00039h),hl		; a hívandó rutint közvetlenül beállítja a megszak. kiszolgáló ugrási címének
	call	00000h			; rutin meghívása
	di
	ld	hl,0DB99h
	ld	(00039h),hl		; visszaállítja saját magát a fõ megszakítás kezelõnek
	ld	a,(00003h)
	ld	(0DFFFh),a		; és a memórialapozás állapotát ismét elmenti
	pop	hl
	pop	af
	ei
	ret

;
;
;	Eredeti megszakítás kiszolgáló hívása (RAM cím: 0DBBBh)
;
LC1C0:	push	af			; A reg. mentése és beállítása, az eredeti rutinnak megfelelõen
	ld	a,070h
	jp	0003Bh			; ugrás az eredeti megszakításkezelõ folytatására (az elsõ 3 bájtban a "JP 0DB99h" szerepel)

;
;
;	MOPS megszakításkezelõ rutin (0.funkció, RAM címe: 0DBC1h)
;
LC1C6:	ld	a,(0DB1Bh)		; az esetleg megszakított FISH funkció lementett regiszter-értékeinek beolvasása
	ld	hl,(0DB1Ch)
	push	af			; regiszterek mentése a verembe
	push	hl
	call	LDB2E			; 2.lapon (ROM-ban) lévõ rutin hívása (cím: 0EE5Dh)
;
	.dw	0EE5Dh			; a CALL utasítás paraméterének RAM címe: 0DBCCh, ezt átírja a meghívott rutin (!)
;
	pop	hl			; megszakított FISH funkció lementett értékeinek visszaállítása
	pop	af
	ld	(0DB1Ch),hl
	ld	(0DB1Bh),a
	ret


;
;
;	Megszakítás kiszolgálóból hívott rutin (RAM címe: 0DBD7h)
;
LC1DC:	push	af
	push	bc
	push	de
	push	hl
	push	ix
	push	iy
	exx
	push	bc
	push	de
	push	hl
	ex	af,af'
	push	af
	ld	a,(00003h)		; A reg.= P_SAVE
	push	af			; eredeti lapozási érték a verembe
	ld	a,0F0h			; új lapozás: U0, U1, U2, EXT
	ld	(00003h),a
	out	(002h),a		; lapozás beállítása
	out	(007h),a		; kurzor/hang INT törlése
	ld	hl,(0C00Eh)		; HL= MOPS megszakításkiszolgáló rutin címe (0DBC1h)
	call	LDC0E			; megszakítás rutin meghívása, közvetett ugrással
	pop	af
	ld	(00003h),a		; eredeti lapozás visszaállítása
	out	(002h),a
	pop	af
	ex	af,af'
	pop	hl
	pop	de
	pop	bc
	exx
	pop	iy
	pop	ix
	pop	hl
	pop	de
	pop	bc
	pop	af
	ei
	ret


;
LC213:	jp	(hl)			; ugró utasítás (RAM címe: 0DC0Eh)


;
;
;	BASIC CLI külsõ hibakezelõje (RAM címe: 0DC0Fh)
;
	ld	a,001h
	ret

; ---------------- eddig másolódik a RAM-ba --------------------------


;
;
;	Az átírandó I/O port címeket tartalmazó táblázat
;
LC217:	.db	002h			; számláló bájt: 2 memóriacímet tartalmaz a táblázat
	.dw	0DB44h			; megfelelõ címe a ROM-ban: 0C149h
	.dw	0DB5Eh			; megfelelõ címe a ROM-ban: 0C163h




;
;
;	Inicializáló rutin
;
LC21C:	di				; megszakítások tiltása
	ld	a,(00B21h)		; WARM_FLAG ellenõrzése
	or	a
	jp	nz,LC24C		; ugrás, ha meleg reset van folyamatban (0FFh)
	ld	hl,0DB2Eh		; HL= memória lapozó rutin címe a belsõ RAM-ban
	ld	de,0C133h		; DE= memória lapozó rutin címe a ROM-ban (prototípus)
	ld	b,006h			; 6 bájtot ellenõriz
LC22C:	ld	a,(de)
	cp	(hl)			; RAM tartalom összehasonlítása a ROM-ban lévõvel
	inc	hl			; mutatók a következõ bájtokra állítása
	inc	de
	jr	nz,LC23A		; ugrás, ha nem egyezik a ROM és a RAM tartalma
	djnz	LC22C			; ismétlés a szükséges számú bájt összehasonlításáig
	ld	a,(0DFF1h)
	or	a
	jr	nz,LC24C		; egyezés estén nem törli a memóriát
LC23A:	ld	hl,0D000h		; majdnem a teljes 4kB RAM terület nullázása
	ld	de,0D001h
	ld	bc,00FF2h		; 0FF3h hosszon (4083 bájt)
	ld	(hl),l
	ldir
	ld	a,0FFh
	ld	(0DFF2h),a		; jelzés az utolsó bájton
	xor	a			; A= 00h -> a meghajtók számát is ellenõrizni kell majd
LC24C:	ex	af,af'			; jó memóriánál itt folytatja, A reg. mentése A'-be
	ld	hl,0DFF3h		; utolsó 13 bájt nullázása minden esetben
	ld	b,00Dh
	xor	a
LC253:	ld	(hl),a
	inc	hl
	djnz	LC253
	ld	(0D020h),a		; BOOT_DRV változót is minden esetben törli
	push	ix			; IX= a kártyaazonosító utáni 40 bájtos pufferre mutata U0-ban (40h,70h,0A0h,0D0h kártya azonosítók kezdete + 8bájt)
	pop	hl			; HL= IX
	ld	a,l			; A= a puffer cím alsó bájtja
	sub	010h
	and	0C0h			; A= felsõ két biten a csatlakozó sorszáma
	ld	(0DFFEh),a		; mentés a RAM-ba
	rrca
	rrca				; A= 4..5 biten a sorszám
	add	a,010h
	ld	(0D02Bh),a		; kártya I/O port báziscímének beállítása a RAM változóba
	ld	de,00008h
	add	hl,de
	ex	de,hl			; 6 bájt átmásolása a ROM-ból a kártyapuffer 8. címére: "VT-DOS"
	ld	hl,0C32Ch
	ld	bc,00006h
	ldir
	ld	(0DB26h),de		; utolsó karakter utáni cím elmentése (ez majd az EXT2 belépési címe lesz)
	ld	c,021h			; további 33 bájt átmásolása U0-ba (EXT2 belépési rutin)
	ldir
	ld	hl,0C12Dh		; HL= átmásolandó terület kezdete a ROM-ban
	ld	de,0DB28h		; DE= belsõ RAM-ban lévõ cím
	ld	bc,000EAh		; 234 bájt lesz
	ldir				; memórialapozó rutin átmásolása a belsõ RAM-ba
	ld	b,(hl)			; a következõ ROM címrõl számláló betöltése B reg.-be
LC28D:	inc	hl
	ld	e,(hl)			; átírandó memóriacím betöltése DE-be
	inc	hl
	ld	d,(hl)
	ex	de,hl			; beolvasott érték HL-be, HL régi értéke DE-be mentve
	ld	a,(0D02Bh)		; A reg.= alap I/O port cím
	add	a,(hl)
	ld	(hl),a			; HL mutatta memóriacím értékének növelése az alap I/O címmel
	ex	de,hl			; HL ismét a ROM címre mutat
	djnz	LC28D			; ismétlés, amíg vannak átírandó memóriacímek
	xor	a			; A reg.= 0
	out	(058h),a		; az összes csatolókártya megszakításkérésének tiltása
	out	(059h),a
	out	(05Ah),a
	out	(05Bh),a
	out	(005h),a		; hang megszakításkérés tiltása
	ld	hl,0C31Ch		; HL= CRTC regiszterekbe beállítandó értékek táblázatcíme
	ld	b,010h			; 16 regisztert programoz fel
	ld	c,071h			; képernyõvezérlõ (CRTC) adatregiszter I/O címe
LC2AC:	ld	a,b			; a magasabb regisztercímekkel kezdi
	dec	a
	out	(070h),a		; beállítandó belsõ CRTC regiszter címe
	outi				; adatregiszterbe a táblázatból olvasott érték
	jr	nz,LC2AC		; ismétlés, amíg a B-ben adott számú regisztert be nem állította
	ld	a,080h			; port 6-ba írandó érték: 7.- nyomtató (nSTROBE)  5..2 - hang amplitúdó  1..0 - grafikus mód
	out	(006h),a		; 2-színû grafikus mód beállítása (?)
	ld	(0DFFCh),a		; mód mentése a RAM változóba is
	xor	a			; A reg.= 00h
	out	(060h),a		; 0. színregiszter nullázása
	out	(061h),a		; 1. színregiszter nullázása
	ld	a,0F0h
	ld	(0DFFFh),a		; P_SAVE másolata = 0F0h (U0,U1,U2,EXT)
	ld	a,0C3h			; JP NN - kódja
	ld	hl,0DB99h		; HL= memóriacím
	ld	(00038h),a		; megszakítási rutin elsõ 3 bátjának átírása
	ld	(00039h),hl		; új IT rutin: JP 0DB99h
	ld	hl,0DBD7h
	ld	(0DBA8h),hl		; az új IT által hívott rutin címének beállítása 0DBD7h-ra
	ei				; az inicializálás kezdete óta itt engedélyezi a megszakításokat elõször
	ex	af,af'			; A reg.= 00h -ha törölni kellett  a RAM területet, minden más esetben nem nulla
	call	LC037			; szektorbufferek és meghajtótáblázatok létrehozása, meghajtó rendszer alaphelyzetbe állítása
	di
	ld	a,0F5h			; A reg.= PUSH AF kódja
	ld	hl,0703Eh		; HL= LD A,070h kódja
	ld	(00038h),a		; megszakítás rutin eredeti elsõ 3 bátjának visszaállítása
	ld	(00039h),hl
	ld	hl,0DBBBh
	ld	(0DBA8h),hl		; a RAM-ban lévõ IT által hívott rutin címének beállítása 0DBBBh-ra
	xor	a
	ld	(0DFF1h),a		; 00h írása a RAM törlést engedélyezõ változóba
	ld	a,(0D02Bh)		; A reg.= alap I/O port cím
	ld	bc,0087Fh
LC2F7:	inc	c			; C-ben a csatlakozónak megfelelõ szám lesz: 80h..83h
	sla	b			; B-ben is a csatlakozónak megfelelõ érték: 10h..40h
	sub	010h			; port báziscím csökkentése
	jr	nz,LC2F7		; ismétlés a port báziscímének megfelelõ alkalommal
	ld	a,b			; csatlakozószámnak megfelelõ bit A reg.-be
	cpl				; A-ban lévõ bitek invertálása (maszk készítése)
	ld	hl,00B10h		; INT_DES változó címe: kurzor IT által kiszolgált eszközök
	and	(hl)			; a csatlakozónak megfelelõ IT kiszolgálásának tiltása (?)
	ld	(hl),a			; INT_DES változó frissítése
	ld	a,c
	ld	(00B05h),a		; kazetta input  direkt hozzárendelése az aktuális sorszámú kártyához
	ld	(00B0Dh),a		; kazetta output direkt hozzárendelése az aktuális sorszámú kártyához
	or	080h			; SF (sign flag) beállítása 1-re (hatására IX= 0DC45h lesz)
	call	LC311			; kétszer futtatja le a következõ rutint
LC311:	call	LC6CC			; IX értékének beállítása SF szerint
	xor	a			; A reg.= 00h  SF=0 (hatására IX= 0DD78h lesz)
	ld	(ix-033h),a		; 0DC12h= 00h  és  0DD45h = 00h (nincsenek megnyitott fájlok)
	ld	(ix-001h),a		; 0DC44h= 00h  és  0DD77h = 00h
	ret


;
;
;	CRTC regiszterekbe írandó értékek
;	(a magasabb címû belsõ regiszterekbe írandó adatok vannak elõbb, csökkenõ sorrendben)
;	megj.: egyedül a kurzor pozíció H regiszterbe írandó érték különbözik a def. op. rendszerétõl (0Eh helyett 0Ah)
;
LC31C:	.db	0FFh,00Ah,000h,000h,003h,003h,003h,000h
	.db	042h,03Ch,002h,04Dh,032h,04Bh,040h,063h
;
;
LC32C:	.db	"VT-DOS"


;
;
;	EXT2 belépési rutin (U0-n lévõ kártyapufferbe másolva inicializáláskor)
;	in:  HL - CLI parancssorra mutat
;	     IX - a BASIC változóterületére mutat (01700h)
;	     IY - a BASIC verem utolsó bájtjára mutat (magasabb címtõl az alacsonyabb felé terjeszkedik)
;	out:    -
;
LC332:	inc	hl			; (az itt kezdõdõ 33 bájt másolódik át a kártyapufferbe)
	ld	de,(01726h)		; DE= TOP - következõ szabad bájt címe a szimbólumtáblában
	ld	a,(iy-001h)		; BASIC verem ellenõrzése (?)
	cp	040h
	jr	nz,LC342
	ld	l,e			; a CLI puffer a szimbólumtábla utáni szabad területen kezdõdik
	ld	h,d
	ld	(hl),000h		; CLI interaktív mód jelzése
LC342:	push	iy
	ex	(sp),hl			; HL= BASIC verem alja, HL korábbi értéke a verembe
	dec	h			; 256 bájtot szabadon hagy a BASIC verem aljáig
	sbc	hl,de
	ld	c,l			; BC= puffer mérete bájtokban
	ld	b,h
	rst	30h			; MOPS funkcióhívás
;
	.db	059h			; CLI puffer definiálása
;
	rst	10h			; MOPS hibakezelõ meghívása (hibakód A reg.-ben)
	pop	de			; DE= a végrehajtandó parancssor karakterláncára mutat (0. bájt a hosszbájt, ha 00h akkor interaktív mód)
	ld	c,a			; C= I/O választás (00h, interaktív módban közömbös)
	rst	30h			; MOPS funkcióhívás
;
	.db	0DAh			; CLI parancs végrehajtása
;
	rst	10h			; MOPS hibakezelõ meghívása (hibakód A reg.-ben)
	ret				; visszatérés (az inicializáló rutin eddig másolja át a kártyapufferbe)


;
;
;	VT-DOS cartridge indítása (pl. CLI-bõl)
;
LC353:	di
	ld	a,0E0h			; lapozás: SYS, U1, U2, EXT
	out	(002h),a		; lapozó regiszter beállítása
	jp	00000h			; ugrás a reset-el egyenértékû 0000h címre




;
;-----------------------------------------------
;	MOPS: fájl megnyitása
;-----------------------------------------------
;  in: DE - útvonalnév stringre mutat (0. bájt a hosszbájt)
; out:  A - hibakód
;      DE - a fájlnévre mutat (az útvonalat nem adja vissza)
;-----------------------------------------------
;
LC35B:	call	LC736			; MOPS funkcióhívások kezdõ programrésze (INT beállítása)
	call	LC6CC			; IX értékének beállítása SF (sign flag) szerint
	ex	af,af'			; átviteli irány mentése (F'-be)
	push	de
	call	LC554			; I/O fájlpufferek kiírása a lemezre és a korábbi fájlok lezárása
	pop	de
	ret	nz			; visszatérés, ha hiba történt
	push	ix
	pop	bc
	ld	hl,00030h
	add	hl,bc			; HL az aktuális irány pufferének +030h címére mutat
	push	hl
	ex	de,hl			; HL= útvonalnév string  DE= puffer +030h címe
	ld	c,(hl)			; C= útvonalnév string hossza
	xor	a
	ld	b,a
	cp	c
	jr	z,LC37A			; ugrás, ha 0 hosszúságú az útvonalnév
	inc	hl
	ldir				; string átmásolása a pufferbe
LC37A:	ld	(de),a			; záró 00h karakter elhelyezése
	pop	de
	call	LC6D6			; bevezetõ szóköz és TAB karakterek eltávolítása a string elejérõl
	ex	de,hl			; HL a javított stringre mutat
	xor	a
	push	ix
	pop	de			; DE a puffer elejére mutat (FCB helye)
	ld	(ix+006h),a		; fájlattribútum (00h)
	ld	(ix+007h),a		; default meghajtó (00h)
	dec	a			; A reg.= 0FFh
	ld	(de),a			; használatlan FCB jelzése
	ld	a,001h			; parancskód: útvonalnév elemzése (C reg.= 00h)
	call	LC5CD			; FISH funkció végrehajtása
	ret	nz			; visszatérés, ha hiba történt
	ld	a,c			; A reg.= záró karakter
	call	LC6DE			; záró karakter vizsgálata
	jr	nz,LC39C		; ugrás, ha A reg. nem 00h, SPACE vagy TAB
	inc	de			; DE= záró karakter utáni cím
	call	c,LC6D6			; szóköz és TAB karakterek eltávolítása, ha a zárókarakter az volt
LC39C:	ld	a,0A9h			; hibakód: .IFNM - érvénytelen fájlnév
	ret	nz			; visszatérés, ha az utolsó karakter nem 00h
	ld	a,b			; útvonalnévelemzés visszatérési jelzõbitjei A reg.-be
	ex	af,af'			; jelzõbitek mentése, átviteli iránynak megfelelõ SF érték vissza
	ld	a,006h
	jp	p,LC3C3			; ugrás, ha írásra kell megnyitni
	ld	a,b			; jelzõbitek ismét A reg.-be
	and	018h
	jr	nz,LC3BC		; ugrás, ha fájlnév vagy fájlnév kiterjesztés van az útvonal utolsó elemében
	push	ix
	ex	(sp),hl			; HL= fájl belsõ puffere (FCB helye), régi értéke a verembe
	ld	de,00008h
	add	hl,de
	ex	de,hl			; DE= a fájlnév elejére mutat a használatlan FCB-ben
	ld	hl,0C48Eh		; HL= "START   " szövegre mutat a ROM-ban
	ld	bc,00008h
	ldir				; 8 karakter másolása az FCB-be
	pop	hl			; HL ismét az útvonalnév elejére mutat
LC3BC:	or	0FFh			; A reg.= 0FFh és SF=1 (olvasás)
	ld	(00B6Bh),a		; BUFFER változó = 0FFh -> pufferelt fájl
	ld	a,004h
LC3C3:	ex	af,af'			; útvonalnévelemzés jelzõbitjei ismét A reg.-be, átviteli irány mentése
	and	010h
	jr	nz,LC3D9		; ugrás, ha van fájlnév kiterjesztés
	push	ix
	ex	(sp),hl			; HL= fájl belsõ puffere (FCB helye), régi értéke a verembe
	ld	de,00010h
	add	hl,de
	ex	de,hl			; DE= a fájlnév kiterjesztésre mutat a használatlan FCB-ben
	ld	hl,0C496h		; HL= "CAS" szövegre mutat a ROM-ban
	ld	bc,00003h
	ldir				; 3 karakter másolása az FCB-be
	pop	hl			; HL ismét az útvonalnév elejére mutat
LC3D9:	call	LC6AE			; aktuális I/O iránynak megfelelõ FCB címének betöltése DE-be
	ld	c,e			; BC= új FCB címe
	ld	b,d
	push	ix
	pop	de			; DE= használatlan FCB címe
	ex	af,af'			; A=4 ha olvasás (elsõ keresése) és A=6 ha írás (fájl létrehozása)
	push	af			; A reg. mentése a verembe
	ex	af,af'			; átviteli irány jelzése ismét F'-be
	pop	af			; parancskód áthozása a "normál" A reg.-be
	call	LC5CD			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba történt
	ld	(ix-001h),a		; a bufferben lévõ karakterek száma = 00h
	ld	(ix-003h),a		; a bufferben hátralévõ karakterek száma = 00h
	bit	2,(ix-020h)		; attribútum bájt vizsgálata
	ld	a,0A8h			; hibakód: .IATTR - érvénytelen fájlattribútumok
	ret	nz			; visszatérés, ha rendszer fájl (SYSTEM)
	push	de			; FCB-k címeinek mentése
	push	bc
	ld	hl,00008h
	add	hl,bc
	ex	de,hl			; DE az új (meghatározott) FCB-ben a fájlnévre mutat
	ld	hl,00BF5h		; HL a kazetta munkaterület 5. bájtjára mutat (cél terület)
	ld	c,000h			; C-ben számolja az átmásolt karaktereket
	ld	b,008h			; B= max. 8 karaktert másol
	call	LC482			; string másolása szóközök kihagyásával
	ld	a,(de)			; A reg.= fájlnév kiterjesztés elsõ karaktere az FCB-bõl
	cp	020h
	jr	z,LC415			; ugrás, ha szóköz a kiterjesztés elsõ karaktere
	ld	(hl),02Eh		; '.' karakter beírása
	inc	hl
	inc	c			; karakterszám növelése
	ld	b,003h
	call	LC482			; kiterjesztés másolása szóközök kihagyásával
LC415:	ld	a,c
	ld	(00BF4h),a		; kazetta munkaterületre másolt fájlnév string hosszbájtjának beállítása
	pop	de			; DE= meghatározott FCB címe
	pop	hl			; HL= használatlan (v. keresési) FCB címe
	ld	a,00Ch			; A reg.= fájl megnyitása parancskód
	call	LC5CD			; FISH funkció végrehajtása IX mentésével
	call	z,LC46C			; megnyitott fájl kiterjesztésének ellenõrzése, ha nem volt hiba
	jr	nz,LC468		; ugrás, ha a nem volt hiba és a fájl kiterjesztése sem "CAS"
	ex	af,af'			; átviteli irány ellenõrzése
	jp	p,LC463			; ugrás, ha írás
	ld	bc,00080h		; BC= olvasandó bájtok száma (128)
	call	LC6AE			; aktuális I/O iránynak megfelelõ FCB címének betöltése DE-be
	ld	a,001h
	ld	(0DFF7h),a		; FSH_PG (a 3. memórialap lapozása): belsõ RAM
	ld	a,00Fh			; A reg.= olvasás fájlból parancskód
	call	LC5CD			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba történt
	ld	a,(ix+000h)		; elsõ beolvasott karakter ellenõrzése
	cp	011h
	jr	z,LC445			; ugrás, ha a fájl "CAS" fejléc azonosítóval kezdõdik
	dec	a
	ld	a,0E7h			; hibakód: .INTERR - érvénytelen .CAS fájl-fejléc
	ret	nz			; visszatérés, ha A reg. nem 011h vagy 01h volt
LC445:	ld	l,(ix+002h)
	ld	h,(ix+003h)		; HL= a program által elfoglalt 128 bájtos blokkok száma
	ld	a,(ix+004h)		; A reg.= az utolsó blokkban lévõ bájtok száma
	cp	080h
	jr	nz,LC454		; ugrás, ha nem 128 bájt van az utolsó blokkban
	inc	hl			; tényleges blokkok számának növelése
	xor	a
LC454:	srl	h			; HL= HL/2
	rr	l
	rla
	rrca				; CY beléptetése A reg. 7.bit-be
	ld	(ix-01Ah),h		; a számított érték alapján a fájlméret beállítása a nyitott FCB-ben
	ld	(ix-01Bh),l
	ld	(ix-01Ch),a
LC463:	ld	(ix-00Bh),080h		; fájlmutató beállítása 128-ra a nyitott FCB-ben
	xor	a			; hibakód törlése
LC468:	ld	de,00BF4h		; DE a megnyitott fájl nevére mutat a kazetta munkaterületen
	ret


;
;
;	Megnyitott fájl kiterjesztésének ellenõrzése
;	in:  IX - az aktuális I/O iránynak megfelelõ fájl adatterületének címe
;	out: ZF - ZF=1 a fájl kiterjesztése "CAS"
;
LC46C:	push	ix
	pop	hl
	ld	de,0FFDDh
	add	hl,de			; HL a fájlnév kiterjesztésre mutat az FCB-ben
	ld	de,0C496h		; DE= "CAS" szöveg címe a ROM-ban
	ld	b,003h			; B= 3 karakter összahasonlítása lesz
LC478:	ld	a,(de)
	cp	(hl)			; FCB-ben lévõ és a ROM-ban letárolt karakterek összahasonlítása
	ld	a,000h
	ret	nz			; visszatérés, ha nem egyeznek
	inc	hl			; mutatók következõ karakterekre állítása
	inc	de
	djnz	LC478			; ismétlés
	ret


;
;
;	String másolása szóközök kihagyásával
;	in:   B - forrás string hossza
;	      C - karakter számláló kezdõértéke (0)
;	     DE - forrás kezdõcíme
;	     HL - cél kezdõcíme
;	out:  C - átmásolt karakterek
;	     DE - a forrás string végére mutat
;	     HL - az átmásolt string végére mutat
;
LC482:	ld	a,(de)			; forrás aktuális karaktere A reg.-be
	inc	de			; forrásmutató növelése
	cp	020h
	jr	z,LC48B			; ugrás, ha SPACE karakter
	ld	(hl),a			; karakter bemásolása a cél területre
	inc	hl			; célmutató növelése
	inc	c			; karakter számláló növelése
LC48B:	djnz	LC482			; ismétlés
	ret
;
LC48E:	.db	"START"
	.db	020h,020h,020h
LC496:	.db	"CAS"



;
;-----------------------------------------------
;	MOPS: karakter I/O
;-----------------------------------------------
;  in:  C - karakter (írásnál)
; out:  A - hibakód
;       C - karakter (olvasásnál)
;-----------------------------------------------
;
LC499:	call	LC736			; MOPS funkcióhívások kezdõ programrésze (INT beállítása)
	call	LC6B8			; nyitott fájl ellenõrzése
	ret	z			; visszatérés, ha nincs megnyitott fájl egyik irányban sem
	ex	af,af'			; belépéskori flag-ek visszaállítása
	jp	p,LC4E1			; ugrás, ha írás
LC4A4:	ld	a,(ix-003h)		; A reg.= a bufferben hátralévõ bájtok száma 
	or	a
	jr	nz,LC4CC		; ugrás, ha még vannak adatok a bufferben
	call	LC5B8			; adatok kiírása a belsõ bufferbõl (?)
	ret	nz			; visszatérés, ha hiba történt
	inc	a			; A reg.= 1
	ld	(0DFF7h),a		; FSH_PG (a 3. memórialap lapozása): belsõ RAM 
	call	LC6AE			; aktuális I/O iránynak megfelelõ FCB címének betöltése DE-be
LC4B5:	ld	bc,00100h		; BC= átviteli hossz (256 bájt)
	ld	a,00Fh			; A reg.= FISH parancskód: olvasás fájlból
	call	LC5CD			; FISH funkció végrehajtása IX mentésével
	jr	z,LC4C2			; ugrás, ha nem volt hiba
	cp	0ECh			; .EOF hiba volt ?
	ret	nz			; visszatérés, ha nem
LC4C2:	ld	a,b			; beolvasott bájtok számának vizsgálata
	or	c
	ld	a,0ECh			; hibakód: .EOF - fájl vége
	ret	z			; visszatérés, ha egy bájtot sem sikerült beolvasni
	ld	(ix-002h),000h		; aktuális karakter címének nullázása
	ld	a,c			; A reg.= beolvasott bájtok száma
LC4CC:	dec	a			; hátralévõ bájtok számának csökkentése
	ld	(ix-003h),a		; mentés a RAM változóba
	call	z,LC67B			; ha nincs több bájt a bufferben, akkor a fájl-vég elérésének ellenõrzése (EOF változó beállítása)
	ld	c,(ix-002h)		; C= aktuális karakter címe
	inc	(ix-002h)		; aktuális cím növelése
	xor	a
LC4DA:	ld	b,a			; BC= eltolási érték
	add	ix,bc
	ld	c,(ix+000h)		; C= olvasott karakter
	ret
;
LC4E1:	push	bc			; írandó karakter a verembe
	call	LC654			; fájlmutató csökkentése a buffer nem használt karaktereinek számával
	ld	c,(ix-001h)		; C= a bufferben lévõ karakterek száma
	push	ix
	pop	hl			; HL a bufferre mutat
	xor	a
	ld	b,a
	add	hl,bc			; HL a buffer utolsó utáni bájtjára mutat
	pop	bc			; C= írandó karakter a verembõl
	ld	(hl),c			; karakter a bufferbe
	inc	(ix-001h)		; buffer méretének növelése
	push	af
	call	LC67B			; a fájl-vég elérésének ellenõrzése
	pop	af
	ret	nz			; visszatérés, ha még nem érte el a buffer végét
	ld	bc,00100h		; BC= átviteli hossz (256 bájt)
	jp	LC5C0			; folytatás az adatok kiírásával a belsõ bufferbõl



;
;-----------------------------------------------
;	MOPS: blokk I/O
;-----------------------------------------------
;  in: BC - karakterek száma
;      DE - a blokk elejére mutat
; out:  A - hibakód
;      BC - át nem vitt bájtok száma (hiba esetén)
;      DE - a blokk végének aktualizált memóriacíme
;-----------------------------------------------
;
LC4FF:	exx
	call	LC736			; MOPS funkcióhívások kezdõ programrésze (INT beállítása)
	call	LC6B8			; nyitott fájl ellenõrzése
	ret	z			; visszatérés, ha nincs megnyitott fájl egyik irányban sem
	call	LC5B8			; adatok kiírása a belsõ bufferbõl
	ret	nz			; visszatérés, ha hiba történt
	call	LC654			; fájlmutató csökkentése a buffer nem használt karaktereinek számával
	exx
	push	de			; regiszterek belépéskori értékének mentése
	push	bc
	push	de
	call	LC6AE			; aktuális I/O iránynak megfelelõ FCB címének betöltése DE-be
	pop	ix			; IX az átvivendõ blokk elejére mutat
	ex	af,af'			; belépéskori A reg. érték és flag-ek visszaállítása
	add	a,080h			; A reg. írásnál 082h  olvasásnál 002h lesz
	sbc	a,a			; A reg. írásnál 000h  olvasásnál 0FFh lesz
	add	a,010h			; A reg. írásnál 010h  olvasásnál 00Fh lesz
	call	LCD46			; FISH funkció végrehajtása
	pop	hl			; HL= belépéskori karakterek száma
	jr	z,LC52A			; ugrás, ha nem volt hiba
	cp	0ECh
	jr	z,LC52A			; ugrás, ha .EOF hiba volt
	pop	de			; DE= a blokk belépéskori elejére mutat
	jr	LC52F			; ugrás a folytatáshoz
LC52A:	sbc	hl,bc			; HL= át nem vitt bájtok száma
	ex	(sp),ix			; IX= a blokk belépéskori elejére mutat, korábbi értéke a verembe
	pop	de			; DE= a blokk végének aktualizált memóriacíme
LC52F:	ld	b,h			; BC= át nem vitt bájtok száma
	ld	c,l
	push	de			; kimeneti értékek mentése
	push	bc
	push	af
	call	LC67B			; a fájl-vég elérésének ellenõrzése (EOF változó beállítása, ha fájl-vége)
	pop	af			; kimeneti értékek visszaállítása
	pop	bc
	pop	de
	ret



;
;-----------------------------------------------
;	MOPS: fájl lezárása
;-----------------------------------------------
;  in:    -
; out:  A - hibakód
;-----------------------------------------------
;
LC53B:	call	LC736			; MOPS funkcióhívások kezdõ programrésze (INT beállítása)
	call	LC6CC			; IX értékének beállítása SF (sign flag) szerint
	call	LC554			; I/O fájlpufferek kiírása a lemezre és a korábbi fájlok lezárása
	ld	(ix-033h),000h		; aktuális iránynak megfelelõ FCB típusának kinullázása
	ex	af,af'			; hibakód mentése
	ld	bc,0FFFFh		; BC= az összes meghajtóhoz tartozó puffer törlése és érvénytelenítése
	ld	a,00Eh			; A reg.= szektorpufferek törlése parancskód
	call	LC5CD			; FISH funkció végrehajtása IX mentésével
	ret	nz			; visszatérés, ha hiba volt a pufferek törlésekor
	ex	af,af'			; fájl-lezáráskor keletkezett hibakód visszaállítása
	ret


;
;
;	I/O fájlpufferek kiírása a lemezre és a fájlok lezárása
;	- mindkét átviteli irány fájlpufferét törli és lezárja az (írásra) nyitott fájlokat
;	in: -
;	out:  A - hibakód
;	     IX - megõrzõdik
;
LC554:	push	ix			; eredeti IX mentése
	ld	ix,0DC45h		; IX az input fájl területére mutat
	call	LC5B8			; adatok kiírása lemezre a belsõ bufferbõl
	call	z,LC56D			; ha nem történt hiba, akkor a fájl lezárása
	ld	ix,0DD78h		; IX az output fájl területére mutat
	call	z,LC5B8			; ha nem történt hiba, az adatok kiírása lemezre a belsõ bufferbõl
	call	z,LC56D			; ha nem történt hiba, akkor a fájl lezárása
	pop	ix			; eredeti IX visszaállítása
	ret


;
;
;	Megnyitott fájl lezárása
;	- "CAS" fájlok esetén frissíti a fájl 128 bájtos fejlécét is
;	- minden esetben meghívja a fájl-lezárási funkciót, ha írás történt a fájlba
;	in:  IX - az aktuális I/O iránynak megfelelõ fájl adatterületének címe
;	out:  A - hibakód
;
LC56D:	ld	a,(ix-033h)		; A reg.= a megnyitott fájl FCB-je
	or	a
	ret	z			; visszatérés, ha még nem használt
	xor	a
	bit	6,(ix-013h)		; a fájlba írás történt ?
	ret	z			; visszatérés, ha még nem
	call	LC46C			; megnyitott fájl kiterjesztésének ellenõrzése
	jr	nz,LC5B1		; ugrás, ha nem "CAS" (csak egyszerûen lezárja a fájlt)
	push	ix
	pop	hl			; HL= fájl bufferére mutat
	ld	(hl),011h		; "CAS" fájl fejlécének elkészítése: 0. bájt : 011h
	inc	hl
	ld	(hl),a			; 1. bájt: 00h
	inc	hl
	ld	a,(ix-01Ch)		; A reg.= fájlméret LSB
	rlca
	srl	a			; A reg. 7.bit CY-be, és kinullázása A-ban
	ld	(ix+004h),a		; beírás a buffer 4. címére (az utolsó 128 bájtos blokkban lévõ hasznos bájtok száma)
	ld	a,(ix-01Bh)		; A reg.= fájlméret következõ bájtja
	adc	a,a
	ld	(hl),a			; beírás a buffer 2. címére (128 bájtos blokkok száma, alsó bájt)
	inc	hl
	ld	a,(ix-01Ah)		; A reg.= fájlméret következõ bájtja
	adc	a,a
	ld	(hl),a			; beírás a buffer 3. címére (128 bájtos blokkok száma, felsõ bájt)
	inc	hl
	inc	hl			; HL= fájl buffer 5. címére mutat
	ld	b,07Bh			; B= 123 bájt lesz (128-5)
	xor	a
LC59E:	ld	(hl),a			; maradék bájtok kinullázása a bufferben
	inc	hl
	djnz	LC59E			; ismétlés
	ld	de,0FF75h
	add	hl,de			; HL a fájlmutatóra mutat az FCB-ben
	ld	b,004h
LC5A8:	ld	(hl),a			; fájlmutató kinullázása (a fájl elejére mutasson)
	inc	hl
	djnz	LC5A8			; ismétlés
	ld	c,080h			; BC= írandó bájtok száma (128)
	call	LC5C0			; adatok kiírása a belsõ bufferbõl
LC5B1:	call	LC6AE			; aktuális I/O iránynak megfelelõ FCB címének betöltése DE-be
	ld	a,00Dh			; parancskód: fájl lezárása
	jr	LC5CD			; ugrás a folytatásra: FISH funkció végrehajtása IX mentésével


;
;
;	Adatok kiírása a belsõ bufferbõl
;	in:  IX - diszk átviteli cím
;	out:  A - hibakód
;	     BC - átvitt bájtok száma
;	     DE - FCB
;	     IX - megõrzõdik
;
LC5B8:	ld	a,(ix-001h)		; A reg.= a bufferben lévõ karakterek száma
	or	a
	ret	z			; visszatérés, ha nulla
	ld	c,a			; BC= írandó bájtok száma
	ld	b,000h
LC5C0:	call	LC6AE			; aktuális I/O iránynak megfelelõ FCB címének betöltése DE-be
	xor	a
	ld	(ix-001h),a		; a bufferben lévõ bájtok RAM változójának nullázása
	inc	a			; A reg. = 1
	ld	(0DFF7h),a		; FSH_PG (a 3. memórialap lapozása): belsõ RAM
	ld	a,010h			; parancskód: írás fájlba
LC5CD:	push	ix
	call	LCD46			; FISH funkció végrehajtása
	pop	ix
	ret



;
;-----------------------------------------------
;	MOPS: blokk ellenõrzés (VERIFY)
;-----------------------------------------------
;  in: BC - karakterek száma
;      DE - a blokk kezdetére mutat
; out:  A - hibakód
;-----------------------------------------------
;
LC5D5:	call	LC736			; MOPS funkcióhívások kezdõ programrésze (INT beállítása)
	call	LC6B8			; nyitott fájl ellenõrzése
	ret	z			; visszatérés, ha nincs megnyitott fájl egyik irányban sem
LC5DC:	push	de			; memóriacím mentése
	push	bc			; karakter számláló mentése
	push	ix
	call	LC4A4			; MOPS: karakter olvasása
	pop	ix
	ld	l,c			; olvasott karakter L reg.-be
	pop	bc
	pop	de
	ret	nz			; visszatérés, ha hiba történt a karakter olvasásnál
	ld	a,(de)
	cp	l			; fájlból olvasott karakter és a memóriában lévõ karakter összehasonlítása
	ld	a,0E8h			; hibakód: .VERIFY - hiba az ellenõrzésnél
	ret	nz			; visszatérés, ha a két karakter nem egyezett meg
	inc	de			; memóriacím növelése
	dec	bc			; hátralévõ karakterek számának csökkentése
	ld	a,b			; BC ellenõrzése
	or	c
	jr	nz,LC5DC		; ismétlés, ha BC még nem nulla
	ret



;
;-----------------------------------------------
;	MOPS: fájlmutató beállítása
;-----------------------------------------------
;  in: BC:DE - fájlmutató eltolás
; out:     A - hibakód
;      BC:DE - aktuális fájlmutató
;-----------------------------------------------
;
LC5F5:	ld	a,002h
	jr	LC5FF


;
;-----------------------------------------------
;	MOPS: fájlmutató beállítása az akt. állapothoz képest
;-----------------------------------------------
;  in: BC:DE - fájlmutató eltolás
; out:     A - hibakód
;      BC:DE - aktuális fájlmutató
;-----------------------------------------------
;
LC5F9:	ld	a,001h
	jr	LC5FF


;
;-----------------------------------------------
;	MOPS: fájlmutató beállítása a fájl végéhez képest
;-----------------------------------------------
;  in: BC:DE - fájlmutató eltolás
; out:     A - hibakód
;      BC:DE - aktuális fájlmutató
;-----------------------------------------------
;
LC5FD:	ld	a,000h
LC5FF:	push	af
	ex	af,af'			; flag-ek és A reg.-ben beállított mûveleti kód mentése
	pop	af			; irányjelzõ flag átmásolása a jelenleg használt AF-be
	exx
	call	LC736			; MOPS funkcióhívások kezdõ programrésze (INT beállítása)
	call	LC6B8			; nyitott fájl ellenõrzése
	ret	z			; visszatérés, ha nincs megnyitott fájl egyik irányban sem
	call	LC5B8			; adatok kiírása a belsõ bufferbõl
	ret	nz			; visszatérés, ha hiba történt
	call	LC654			; fájlmutató csökkentése a buffer nem használt karaktereinek számával
	exx
	push	bc
	ex	af,af'			; A reg.-ben beállított mûveleti kód visszaállítása
	sub	001h			; mûveleti kód csökkentése eggyel
	ld	a,b			; A reg.= eltolási érték MSB bájtja
	ld	bc,0FFE7h		; BC= eltolási érték a fájlmérethez az FCB-ben
	jr	c,LC628			; ugrás, ha a fájl végéhez képest kell beállítani
	ld	bc,0FFF8h		; BC= eltolási érték a fájlmutatóhoz az FCB-ben
	jr	z,LC628			; ugrás, ha az akt. állapothoz képest kell beállítani
	sbc	hl,hl			; HL= 0000h
	ld	c,l			; BC= 0000h
	ld	b,h
	add	a,a			; A reg.= eltolási érték MSB bájtja * 2
	jr	LC635			; folytatás az új fájlmutató kiszámításával
;
LC628:	push	ix
	pop	hl			; HL= aktuális iránynak megfelelõ fájl adatterülete
	add	hl,bc			; HL= az FCB-ben a fájlméret vagy a fájlmutató MSB bájtjának címe
	ld	b,(hl)			; BC= fájlméret/fájlmutató felsõ szava
	dec	hl
	ld	c,(hl)
	dec	hl
	add	a,a			; A reg.= eltolási érték MSB bájtja * 2
	ld	a,(hl)
	dec	hl
	ld	l,(hl)
	ld	h,a			; HL= fájlméret/fájlmutató alsó szava
LC635:	sbc	a,a			; A reg.= 0FFh ha az eltolási érték legfelsõ bitje 1 volt
	add	hl,de
	ex	de,hl			; DE= új fájlmutató érték alsó szava
	pop	hl
	adc	hl,bc
	ld	c,l
	ld	b,h			; BC= új fájlmutató érték felsõ szava
	ld	l,a			; L= 0FFh ha az eltolási érték legfelsõ bitje 1 volt
	sbc	a,a			; A reg.= 0FFh ha az eltolás során túlcsordulás volt (nagyobb 0FFFFFFFFh-nál)
	xor	l
	and	0E5h			; hibakód: .IPTR - érvénytelen fájlmutató váltás
	ret	nz			; visszatérés, ha A reg. és L értéke különbözõ
	ld	(ix-00Bh),e		; fájlmutató számított értékének beállítása az FCB-ben
	ld	(ix-00Ah),d
	ld	(ix-009h),c
	ld	(ix-008h),b
	call	LC67B			; a fájl-vég elérésének ellenõrzése (EOF változó beállítása, ha fájl-vége)
	xor	a			; hibakód törlése
	ret


;
;
;	Fájlmutató csökkentése a buffer nem használt karaktereinek számával
;	in:  IX - az aktuális I/O iránynak megfelelõ fájl adatterületének címe
;	out: -
;
LC654:	ld	a,(ix-003h)		; A reg.= a bufferben hátralévõ karakterek száma
	or	a
	ret	z			; visszatérés, ha a teljes buffer ki van használva
	push	ix
	pop	hl			; HL az aktuális I/O fájl adatterületére mutat
	ld	de,0FFF5h		; DE= eltolás az FCB-n belüli helyre (a fájlmutatóra)
	add	hl,de
	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	ex	de,hl			; HL= fájlmutató alsó szava, DE= fájlmutató alsó szó címe az FCB-ben
	ld	c,a
	xor	a
	ld	b,a			; BC= a bufferben hátralévõ (nem használt) karakterek száma
	ld	(ix-003h),a		; hátralevõ karakterek számának nullázása a RAM változóban
	sbc	hl,bc			; kivonás a fájlmutató alsó szavából
	ex	de,hl
	ld	(hl),d			; a nemhasznált karakterek számával csökkentett fájlmutató visszaírása az FCB-be
	dec	hl
	ld	(hl),e
	ret	nc			; visszatérés, ha nem volt alulcsordulás a kivonásnál
	inc	hl
	inc	hl
	ld	e,(hl)
	inc	hl
	ld	d,(hl)			; DE= fájlmutató felsõ szava
	dec	de			; felsõ szó csökkentése eggyel
	ld	(hl),d			; fájlmutató frissített felsõ szavának visszaírása
	dec	hl
	ld	(hl),e
	ret


;
;
;	Aktuális I/O iránynak megfelelõ fájl végének ellenõrzése
;	- ha elérte a fájl végét, akkor beállítja EOF változót
;	in:  IX - az aktuális I/O iránynak megfelelõ fájl adatterületének címe
;	out: CY - CY=0 elérte vagy már túl is lépte a fájl végét
;
LC67B:	push	ix
	pop	hl			; HL az aktuális I/O fájl adatterületére mutat
	ld	de,0FFE7h		; DE= eltolás az FCB-n belüli helyre
	add	hl,de
	push	hl			; HL= +01Ah cím az FCB-n belül
	ld	de,0000Eh
	add	hl,de			; HL= +028h cím az FCB-n belül
	ld	e,(hl)
	inc	hl
	ld	d,(hl)			; DE= fájlmutató alsó szava
	inc	hl
	ld	c,(hl)
	inc	hl
	ld	b,(hl)			; BC= fájlmutató felsõ szava
	ld	l,(ix-001h)
	ld	h,000h			; HL= pufferben lévõ karakterek száma
	add	hl,de
	ex	de,hl			; DE= fájlmutató megnövelt alsõ szava
	jr	nc,LC698		; ugrás, ha nincs átvitel a felsõ szóra
	inc	bc			; felsõ szó növelése
LC698:	pop	hl			; HL a fájlméret MSB bájtjára mutat
	ld	a,b
	cp	(hl)			; fájlmutató és fájlméret MSB bájt összehasonlítása
	ret	c			; visszatérés, ha a fájlméret a nagyobb
	dec	hl
	ld	a,c
	cp	(hl)			; felsõ szavak alsó bájtjának összahasonlítása
	ret	c			; visszatérés, ha a fájlméret a nagyobb
	dec	hl
	ld	a,d
	cp	(hl)			; alsó szavak felsõ bájtjának összahasonlítása
	ret	c			; visszatérés, ha a fájlméret a nagyobb
	dec	hl
	ld	a,e
	cp	(hl)			; alsó szavak alsó bájtjának összahasonlítása
	ret	c			; visszatérés, ha a fájlméret a nagyobb
LC6A8:	ld	hl,00B6Eh		; HL= EOF változó címe
	ld	(hl),0FFh		; fájl vége jelzés
	ret


;
;
;	Aktuális I/O iránynak megfelelõ FCB címének betöltése DE-be
;	in:  IX - az aktuális I/O iránynak megfelelõ fájl adatterületének címe
;	out: DE - az FCB kezdõcíme
;	     HL,IX - megõrzõdik
;
LC6AE:	push	ix
	ex	(sp),hl			; HL= aktuális I/O iránynak megfelelõ fájl adatterülete
	ld	de,0FFCDh		; DE= eltolási érték az FCB-hez
	add	hl,de
	ex	de,hl			; DE az FCB-re mutat
	pop	hl			; HL be a belépéskori értéke
	ret


;
;
;	MOPS által megnyitott fájl ellenõrzése
;	- ha a funkciókódban megadott irányban nincs megnyitott fájl, akkor ellenõrzi a másik irányt is
;	- csak akkor jelez hibát, ha egyik irányban sincs megnyitva fájl
;	in:   A - MOPS funkciókód
;	out:  A - hibakód
;	     IX - a talált megnyitott fájl adatterületére mutat
;
LC6B8:	ld	l,a			; L= funkciókód
	ex	af,af'			; funkcókód és flag-ek mentése
	ld	a,l
	or	a			; elõjel bit beállítása az I/O iránynak megfelelõen
	call	LC6C1			; megfelelõ FCB típusbájtjának vizsgálata
	ret	nz			; visszatérés, ha már használt az FCB
	xor	l			; elõjel bit invertálása (A reg.-ben 0E9h volt)
LC6C1:	call	LC6CC			; IX értékének beállítása SF (sign flag) szerint
	ld	a,(ix-033h)		; aktuális iránynak megfelelõ fájl FCB-jének vizsgálata
	or	a
	ret	nz			; visszatérés, ha már használt az FCB
	ld	a,0E9h			; hibakód: .NOTOP
	ret


;
;
;	IX értékének beállítása SF (sign flag) szerint
;
LC6CC:	ld	ix,0DC45h
	ret	m			; visszatérés, ha "sign negative"
	ld	ix,0DD78h
	ret


;
;
;	Bevezetõ szóköz és TAB karakterek eltávolítása a string elejérõl
;	in:  DE - string kezdõcíme
;	out: DE - az elsõ nem SPACE vagy TAB karakterre mutat
;
LC6D6:	ld	a,(de)			; A reg.= string következõ karaktere
	call	LC6DE			; SPACE, TAB vizsgálata
	ret	nc			; visszatérés, ha se SPACE se TAB
	inc	de			; cím növelése
	jr	LC6D6			; ismétlés


;
;
;	A reg.-ben lévõ karakter SPACE vagy TAB ?
;	in:   A - ASCII karakterkód
;	out: CY - CY=1 A reg.-ben SPACE vagy TAB van
;	          CY=0 minden más esetben
;	     ZF - ZF=1 ha A reg. 00h, SPACE vagy TAB
;
LC6DE:	cp	020h
	scf
	ret	z			; visszatérés, ha SPACE karakter
	cp	009h
	scf
	ret	z			; visszatérés, ha TAB karakter
	or	a			; CY=0
	ret



;
;-----------------------------------------------
;	MOPS: CLI puffer definiálása
;-----------------------------------------------
;  in: BC - a méret bájtokban
;      DE - a puffer elejére mutat
; out:  A - hibakód
;-----------------------------------------------
;
LC6E8:	ld	l,e
	ld	h,d
	add	hl,bc
	jr	c,LC6F0			; ugrás, ha a megadott puffer átlóg a 64kB-os határon
	ld	a,0BFh			; A reg.= a felsõ bájt határértéke
	cp	h
LC6F0:	ld	a,0FCh			; hibakód: .PAGE3 - a CLI puffere a 3. lapra nyúlik
LC6F2:	ret	c			; visszatérés, ha a puffer tényleg túllóg
	ld	(00BF0h),de		; puffer kezdõcím elmentése a kazetta munkaterület elejére
	ld	(00BF2h),bc		; méret elmentése a következõ szóra
	xor	a			; hibakód törlése
	ret



;
;-----------------------------------------------
;	MOPS: CLI parancs végrehajtása
;-----------------------------------------------
;  in:  C - I/O választás
;      DE - egy parancssorra mutat
; out:  A - hibakód
;      BC - a pufferben lévõ karakterek száma
;      DE - a puffer elejére mutat
;-----------------------------------------------
;
LC6FD:	call	LDB2E			; 3.lapon lévõ rutin hívása (cím: 0F010h)
;
	.dw	0F010h			; CLI parancs végrehajtása
;
	ret



;
;-----------------------------------------------
;	MOPS: FISH-funkció végrehajtása
;-----------------------------------------------
;  in:  C - FISH funkció kódja
;      DE - FISH paraméterblokkra (FPB) mutat
; out:  A - hibakód
;      DE - ugyanarra a frissített FPB-re mutat
;-----------------------------------------------
;
LC703:	call	LC741			; memórialapozás elmentése, INT (RST38H) vektor beállítása		
	ld	a,c			; funkciókód A reg.-be
	ex	de,hl			; HL az FPB kezdõcímére mutat
	ld	e,(hl)			; FISH funkció paramétereinek beolvasása a regiszterekbe
	inc	hl
	ld	d,(hl)
	inc	hl
	push	de
	pop	ix			; 0..1 - IX
	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	inc	hl
	push	de			; 2..3 - HL (egyelõre a veremben marad)
	ld	e,(hl)
	inc	hl
	ld	d,(hl)			; 4..5 - DE
	inc	hl
	ld	c,(hl)
	inc	hl
	ld	b,(hl)			; 6..7 - BC
	ex	(sp),hl			; HL beállítása a verembõl, FPB befejezõ címének mentése
	call	LCD46			; FISH funkció végrehajtása
	ex	(sp),hl			; HL= FPB befejezõ cím vissza, visszatérési érték a verembe
	ld	(hl),b			; FPB frissítése végétõl az eleje felé
	dec	hl
	ld	(hl),c
	dec	hl
	ld	(hl),d
	dec	hl
	ld	(hl),e
	dec	hl
	pop	de			; DE= HL visszatérési értéke
	ld	(hl),d
	dec	hl
	ld	(hl),e
	dec	hl
	push	ix
	pop	de			; DE= IX visszatérési értéke
	ld	(hl),d
	dec	hl
	ld	(hl),e
	ex	de,hl			; DE= FPB kezdõcíme
	jr	LC767			; memórialapozás és INT vektor visszamásolása, visszatérés


;
;
;	MOPS funkcióhívások kezdõ programrésze
;	in:  -
;	out: AF - megõrzõdik
;
LC736:	ld	hl,0C759h		; HL= MOPS funkciók befejezõ részének címe
	ex	(sp),hl			; visszatérési cím HL-be, 0C759h érték a verembe
	push	hl			; visszatérési cím ismét a verembe
	push	af			; A reg. mentése
	xor	a
	ld	(00B6Eh),a		; EOF változó nullázása (még nem értük el a fájl végét)
	pop	af			; A reg. vissza
;
;	memórialapozás mentése, INT beállítása
;
LC741:	di
	push	af			; A reg. mentése
	push	hl			; HL mentése
	ld	a,(00003h)		; A reg.= P_SAVE
	ld	(0DFFFh),a		; P_SAVE másolata a belsõ RAM-ba
	ld	a,0C3h			; 0C3h = JP NN
	ld	hl,0DB99h		; floppy megszak. rutin címe
	ld	(00038h),a		; INT vektor: JP 0DB99h
	ld	(00039h),hl
	pop	hl			; elmentett regiszterek vissza
	pop	af
	ei
	ret


;
;
;	MOPS funkcióhívások befejezõ programrésze
;	in:  A - hibakód
;	out: minden regiszter megõrzõdik
;
LC759:	push	af			; A reg. mentése
	cp	0ECh			; .EOF hibakód ellenõrzése
	call	z,LC6A8			; ha A reg.= .EOF , fájl vége jelzés beállítása
	sub	0F5h			; .STOP hibakód ellenõrzése
	jr	nz,LC766		; ugrás, ha nem nyomtak CTRL-ESC-et
	ld	(00B16h),a		; STOP_FLAG = 0
LC766:	pop	af
;
;	eredeti memórialapozási érték (P_SAVE) és INT visszaállítása
;
LC767:	di
	push	af			; regiszterek mentése
	push	hl
	ld	a,(0DFFFh)
	ld	(00003h),a
	ld	a,0F5h			;    0F5h = PUSH AF
	ld	hl,0703Eh		; 3Eh,70h = LD A,70h
	ld	(00038h),a		; az eredeti megszak. rutin elejének visszaállítása
	ld	(00039h),hl
	ei
	pop	hl			; regiszterek visszaállítása
	pop	af
	ret
;
;--------------------------------- MOPS vége ---------------------------------
;



;
;
;	Egységkezelõ parancsértelmezõje
;	in:   A - parancskód:
;	           0 - rendszer alaphelyzetbe állítása meghajtók számának vizsgálatával
;	           1 - rendszer alaphelyzetbe állítása
;	           2 - meghívja a DISKIO 7. számú, meg nem valósított funkcióját
;	           3 - UPB adatok beolvasása a lemezrõl
;	           4 - szektorok olvasása
;	           5 - szektorok írása
;	           6 - szektorok írása ellenõrzéssel
;	           8 - lemez formázása
;	out:  A - hibakód
;
LC77F:	ld	(iy-048h),a		; parancskód mentése
	sub	002h
	jr	c,LC797			; ugrás, ha A<2 (A=0..1)
	jr	z,LC7C7			; ugrás, ha A=2
	dec	a
	jr	z,LC7E8			; ugrás, ha A=3
	sub	004h
	jp	c,LC9E9			; ugrás, ha 3<A<7 (A=4..6)
	dec	a
	jp	z,LCBDE			; ugrás, ha A=8
	ld	a,0BFh			; egyébként hiba: .ICMD - érvénytelen parancs
	ret
;
;
;	Egységkezelõ 0. és 1. parancsának végrehajtása
;	in:  A - parancskód-2
;	out: A - 0. parancs esetén:   0 - egymeghajtós a rendszer
;	                            <>0 - nem egymeghajtós a rendszer
;
LC797:	ex	af,af'			; 2-vel csökkentett parancskód mentése A'-be
	xor	a			; diszk-rendszer reset
	ld	b,00Fh			; minden meghajtóra érvényes
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EB49h)
;
	.dw	0EB49h			; DISKIO hívása
;
	ld	c,008h			; 3. meghajtóval kezd
LC7A2:	ld	b,c
	ld	a,007h			; A reg.= parancskód: "fenntartott" (nincs dokumentálva)
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EB49h)
;
	.dw	0EB49h			; DISKIO hívása
;
	rrc	c			; meghajtó maszk léptetése jobbra
	jr	nc,LC7A2		; ismétlés, amíg mind a 4 meghajtón végig nem ment
	ld	bc,00401h
LC7B1:	ld	(iy-041h),c		; meghajtókat kiválasztó kód (1,2,4,8) beállítása a RAM-ban
	rlc	c
	inc	iy
	djnz	LC7B1			; mind a 4 meghajtó kódját beállítja
	ex	af,af'			; 2-vel csökkentett parancskód vissza A reg.-be
	cp	0FFh			; 1. parancs volt?
	ret	z			; visszatérés, ha igen
	ld	a,008h			; A reg.= parancskód: meghajtó vizsgálata
	ld	h,b			; H= 0  B= 0 -> rendszer vizsgálata: 1 vagy 2 meghajtó van?
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EB49h)
;
	.dw	0EB49h			; DISKIO hívása
;
	ret


;
;
;	Egységkezelõ 2. parancsának végrehajtása (a DISKIO 7. számú, dummy funkcióját hívja meg)
;	in:   C - egységszám (0..3)
;	out:  A - 0
;	      B - B = 0 - ha van UPB és meghívta az üres DISKIO funkciót
;		  B = 1 - az ezt beállító ág soha nem kerül végrehajtásra
;	          B = 0FFh - ha nincs UPB beolvasva
;	     CY - 0
;
LC7C7:	call	LCA79			; egységszám ellenõrzése, meghajtót kiválasztó kód beállítása B-ben
	bit	3,(ix-03Dh)		; 3.bit: UPB beolvasott-e
	jr	z,LC7E4			; ugrás, ha nincs
	ld	a,007h			; A reg.= parancskód: "fenntartott" (nincs dokumentálva)
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EB49h)
;
	.dw	0EB49h			; DISKIO hívása
;
	jr	nz,LC7E4		; ugrás, ha hiba történt (ez nem történhet meg, mert a meg nem valósított funkció mindig A=0-val tér vissza)
	ld	a,b			; B=0
	or	a
	ret	z			; itt mindig visszatér
	xor	a
	cp	(iy-05Ch)
	ld	b,a
	ret	z
	inc	b
	ret
LC7E4:	ld	b,0FFh
	xor	a
	ret


;
;
;	Egységkezelõ 3. parancsának végrehajtása
;	Mûködés:
;	 - reseteli a kívánt meghajtót
;	 - megpróbálja beolvasni a lemez 1. szektorát:
;	   - ha sikerül: BOOT szektorból kikeresi az UPB-t
;	       - ha megvan, kimásolja a lemez paramétereit
;	       - ha nincs, beolvassa a lemez 2. szektorát, és abból megpróbálja kivenni a média azonosítót:
;		  - ha talál média azonosítót, az alapján legenerál egy saját UPB-t és azzal dolgozik tovább
;	          - ha nem, akkor "nem DOS lemez" hibával tér vissza
;	    - ha nem sikerül: megpróbál szektorfejléceket olvasni MFM majd FM módban
;	       - ha talál szektorfejlécet, akkor "nem DOS lemez" hibával tér vissza
;	       - egyébként "formázatlan lemez" hibával
;
;	in:   C - egységszám (0..3)
;	out:  A - hibakód
;
LC7E8:	call	LCA79			; egységszám ellenõrzése, meghajtót kiválasztó kód beállítása B-ben
	res	3,(ix-03Dh)		; 3.bit: UPB bit törlése
	xor	a			; A reg.= parancskód: diszk-rendszer reset
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EB49h)
;
	.dw	0EB49h			; DISKIO hívása
;
	ld	de,00001h		; D= 0 (sávszám) E=1 (kezdõ szektor száma)
	ld	c,d			; C= 0 (oldal száma)
	ld	l,e			; L= 1 (átvivendõ szektorok száma)
	exx
	push	hl			; átviteli terület címe a verembe
	exx				; BOOT szektor olvasása (3. parancskódot olvasásként kezeli)
	call	LCB26			; egységkezelõ 4,5,6,8-as parancsának végrehajtása hibajavítással/újrapróbálkozással
	pop	hl			; HL = átviteli terület címe
	jr	nz,LC836		; ugrás, ha hiba történt
	push	hl			; átviteli terület címe vissza a verembe
	push	bc
	call	LC858			; UPB kikeresése és ellenõrzése
	pop	bc
	jr	nz,LC80F		; ugrás, ha hibás az UPB
	pop	bc			; BC= átviteli terület kezdete  HL= UPB-re mutat
	jp	LC924			; ugrás az UPB feldolgozására
;
LC80F:	pop	hl			; HL= átviteli terület kezdete
	push	hl			; átviteli terület címe a verembe
	push	hl			; átviteli terület címe a verembe mégegyszer
	exx
	pop	hl			; HL'= átviteli terület kezdete
	exx				; második szektor olvasása: ha DOS lemez, akkor ez az elsõ FAT szektor
	ld	de,00002h		; D= 0 (sávszám) E=2 (kezdõ szektor száma)
	ld	c,d			; C= 0 (oldal száma)
	ld	l,001h			; L= 1 (átvivendõ szektorok száma)
	call	LCB26			; egységkezelõ 4,5,6,8-as parancsának végrehajtása hibajavítással/újrapróbálkozással
	pop	hl			; HL = átviteli terület címe
	jr	nz,LC84B		; ugrás, ha hiba történt
	ld	c,(hl)			; C= 0. bájt
	inc	hl
	ld	a,(hl)			; A= 1. bájt
	inc	hl
	and	(hl)			; 2. bájt
	inc	a
	jr	nz,LC855		; ugrás, ha az 1. és 2. bájt nem 0FFh volt
	ld	a,c			; A reg.= 0. bájt
	cp	0F8h
	jr	c,LC855			; ugrás, ha kisebb 0F8h-nál (nem média azonosító bájt)
	dec	hl
	dec	hl			; HL = átviteli terület címe
	call	LC8C1			; lemez formátumának megfelelõ UPB adatterület elkészítése (kamu UPB)
	jp	LC924			; ugrás az UPB feldolgozására
;
LC836:	and	021h
	jr	nz,LC84D		; ugrás, ha a meghajtó nem üzemkész
	call	LCA95			; aktuális sávon egy szektorfejléc beolvasása (MFM kódolással)
	and	021h
	jr	nz,LC84D		; ugrás, ha a meghajtó nem üzemkész
	bit	4,d			; D-ben az eredeti hibajelzõk a DISKIO-tól
	jr	z,LC855			; ugrás, ha megtalálta a rekordot
	ld	de,0FF20h		; újra próbálkozik, de FM kódolással
	call	LCA99			; aktuális sávon egy szektorfejléc beolvasása
LC84B:	and	021h			; meghajtó nem üzemkész vizsgálata
LC84D:	jp	nz,LC9CE		; ugrás a hibakód meghatározására, ha DISKIO hiba történt
	bit	4,d
	ld	a,0B6h			; hibakód: .UFORM - formálatlan lemez
	ret	nz			; visszatéré, ha a rekord nem található
LC855:	ld	a,0B5h			; hibakód: .NDOS - nem DOS lemez
	ret


;
;
;	UPB kikeresése és ellenõrzése
;	in:  HL - adatátviteli terület címe
;	out:  A - fejek száma (vagy 24. bájt az UPB-bõl), ha CY=1
;	     HL - UPB-re mutat az adatátviteli területen belül (11. bájt vagy 80. bájt ha CY=1)
;	     ZF - 0 - hibás az UPB
;	     CY - 1 - felsõ memória területrõl kellett az UPB-t átmásolni
;
;
LC858:	ld	de,0000Bh		; DE= cím eltolás az adatátviteli területen
	add	hl,de			; HL= átviteli terület +11
	push	hl			; számított érték a verembe
	call	LC898			; UPB ellenõrzése
	jr	nz,LC874		; ugrás, ha hibás
	dec	a
	cp	00Ah
	jr	nc,LC874		; ugrás, ha a sávonkénti szektorszám > 9
	ld	d,(hl)			; D= 25. bájt (sávonkénti szektorszám, felsõ bájt)
	inc	hl
	ld	a,(hl)			; A= 26. bájt (fejek száma, alsó bájt)
	inc	hl
	dec	a
	srl	a
	or	(hl)			; 27. bájt (fejek száma, felsõ bájt)
	or	d
	jr	nz,LC874		; ugrás, ha a fejek száma > 2, vagy D nem nulla
	pop	hl			; HL= átviteli terület +11
	ret
;
LC874:	pop	hl			; HL= átviteli terület +11
	dec	hl
	dec	hl
	dec	hl
	ld	a,(hl)			; A= 8. bájt
	dec	a
	ret	nz			; visszatérés, ha a 8. bájt nem 1 volt
	ld	de,00048h		; DE= eltolás az UPB másik lehetséges helyéhez
	add	hl,de			; HL= átviteli terület +80
	call	LC898			; UPB ellenõrzése
	ret	nz			; visszatérés, ha hibás
	cp	003h			; A reg.-ben ilyenkor a fejek száma van (?)
	jr	nc,LC896		; ugrás, ha a fejek száma > 2
	ex	de,hl			; DE - a 94. bájtra mutat
	ld	hl,0FFBBh		; HL= -69
	add	hl,de
	ex	de,hl			; DE - a 25. bájtra mutat  HL a 94.-re
	ld	bc,0000Fh		; 15 bájtot másol
	lddr				; talált UPB átmozgatása a megszokott helyére (a 11. bájtra)
	inc	hl			; HL= átviteli terület +80
	cp	a			; ZF=1
	scf				; CY=1
	ret
;
LC896:	or	h			; ZF=0
	ret


;
;
;	UPB ellenõrzése (Unit Parameter Block -> BOOT szektorban van (ld. pdf 53.old)
;	in:  HL - UPB-re mutat az adatátviteli területen belül (11. bájt)
;	out:  A - sávonkénti szektorszám
;	     HL - a 25. bájtra mutat
;	     ZF - 0 - hibás az UPB
;
;
LC898:	ld	d,(hl)			; D= 11. bájt (szektoronkénti bájtszám alsó bájtja)
	inc	hl
	ld	a,(hl)			; A= 12. bájt (szektoronkénti bájtszám felsõ bájtja)
	inc	hl
	sub	002h
	or	d
	ret	nz			; visszatérés, ha a szektoronkénti bájtszám nem 512
	or	(hl)			; 13. bájt: klaszterenkénti szektorszám
	jr	z,LC896			; ugrás, ha nulla (hibás érték)
	neg				; A= 0-A
	and	(hl)
	cp	(hl)
	inc	hl
	ret	nz			; visszatérés, ha nem 2 hatványa (1,2,4,8,16)
	inc	hl
	inc	hl
	ld	a,(hl)			; A= 16. bájt (FAT példányok száma)
	dec	a
	cp	007h
	jr	nc,LC896		; ugrás, ha nagyobb 7-nél
LC8B1:	ld	e,006h
	add	hl,de
	ld	a,(hl)			; A= 22. bájt (egy FAT példány szektorainak száma, alsó bájt)
	inc	hl
	dec	a
	cp	00Ch
	jr	nc,LC896		; ugrás, ha nagyobb 12-nél
	ld	a,(hl)			; A= 23. bájt (egy FAT példány szektorainak száma, felsõ bájt)
	inc	hl
	or	a			; ZF törlése, ha a felsõ bájt nem nulla (hibás érték)
	ld	a,(hl)			; A= 24. bájt (sávonkénti szektorszám, alsó bájt)
	inc	hl
	ret


;
;
;	Lemez formátumának megfelelõ UPB adatterület elõkészítése (BOOT szektorhoz)
;	in:   A - "hordozó" bájt
;	      C - "hordozó" bájt
;	     HL - átviteli terület kezdõcíme
;	out: HL - átviteli terület kezdõcíme + 11
;
LC8C1:	ld	de,00064h
	add	hl,de			; HL= átviteli terület + 100
	ld	b,059h
LC8C7:	dec	hl			; átviteli terület kinullázása +100-tól visszafelé
	ld	(hl),d			; csak az elsõ 11 bájtot hagyja meg
	djnz	LC8C7
	push	hl			; aktuális cím a verembe
	ld	b,002h
	inc	hl			; 11. bájt = 0 (szektoronkénti bájtszám alsó bájtja)
	ld	(hl),b			; 12. bájt = 2 (szektoronkénti bájtszám felsõ bájtja)
	inc	hl
	inc	(hl)			; 13. bájt = 1 (klaszterenkénti szektorszám)
	and	005h			; "hordozó" bájt vizsgálata
	sub	004h
	jr	z,LC8D9			; ugrás, ha 1 oldalas és 40 sávos a kívánt lemez
	inc	(hl)			; 13. bájt = 2
LC8D9:	inc	hl
	inc	(hl)			; 14. bájt = 1 (fenntartott szektorok száma a lemez elején)
	inc	hl
	inc	hl
	ld	(hl),b			; 16. bájt = 2 (FAT példányok száma)
	inc	hl
	ld	(hl),040h		; 17. bájt = 040h (bejegyzések max. száma a fõkönyvtárban)
	or	a
	jr	z,LC8E6			; ugrás, ha 1 oldalas és 40 sávos a kívánt lemez
	ld	(hl),070h		; 17. bájt = 070h
LC8E6:	inc	hl
	inc	hl
	push	hl			; 19. bájt címe a verembe
	ld	a,c			; A reg. = "hordozó" bájt
	ld	hl,00140h		; HL= lemezen lévõ szektorok száma (1 oldal/8 szektor/40 sáv)
	ld	bc,00028h		; BC= 40 plusz szektor 9 szektor/sáv formátum esetére
	ld	de,00801h
	bit	1,a
	jr	nz,LC8F9		; ugrás, ha 8 szektoros a formátum
	inc	d			; D= 9
	add	hl,bc			; HL növelése plusz 1 szektornyi értékkel
LC8F9:	bit	0,a
	jr	z,LC8FF			; ugrás, ha 1 oldalas a formátum
	inc	e			; E= 2
	add	hl,hl			; HL megduplázása
LC8FF:	bit	2,a
	jr	nz,LC904		; ugrás, ha 40 sávos a formátum
	add	hl,hl			; HL megduplázása
LC904:	ex	de,hl			; DE = számított lemezen lévõ szektorok száma
	ex	(sp),hl			; HL = 19. bájt címe, DE korábbi értéke a verembe
	ld	(hl),e			; 19. bájt (összes szektor száma a lemezen, alsó bájt)
	inc	hl
	ld	(hl),d			; 20. bájt (összes szektor száma a lemezen, felsõ bájt)
	inc	hl
	ld	(hl),a			; 21. bájt (média azonosító = "hordozó" bájt)
	inc	hl
	inc	(hl)			; 22. bájt = 1 (egy FAT példány szektorainak száma, alsó bájt)
	cp	0FEh
	jr	nc,LC91A		; ugrás, ha 8 szektoros és 40 sávos (1 vagy 2 oldalas)
	sub	0FAh
	jr	z,LC91A			; ugrás, ha 1 oldalas 8 szektoros és 80 sávos
	inc	(hl)			; 22. bájt = 2
	inc	a
	jr	nz,LC91A		; ugrás, ha nem 2 oldalas 9 szektoros 80 sávos
	inc	(hl)			; 22. bájt = 3
LC91A:	inc	hl
	inc	hl
	pop	de
	ld	(hl),d			; 24. bájt = sávonkénti szektorok száma (8 vagy 9)
	inc	hl
	inc	hl
	ld	(hl),e			; 26. bájt = oldalak száma (1 vagy 2)
	pop	hl			; HL = 11. bájt címe
	or	a
	ret


;
;
;	Lemezinformációk kiolvasása az UPB-bõl és a RAM változók beállítása
;	in:   A - fejek száma (vagy 24. bájt az UPB-bõl), ha CY=1
;	     HL - UPB-re mutat (11. bájt, vagy 80. bájt ha CY=1)
;	     CY - 1 - felsõ memória területrõl kellett az UPB-t átmásolni
;
LC924:	ex	af,af'			; CY mentése
	ld	bc,00008h
	add	hl,bc
	ld	e,(hl)			; E= 19. bájt (szektorok száma a lemezen, alsó bájt)
	inc	hl
	ld	d,(hl)			; D= 20. bájt (szektorok száma a lemezen, felsõ bájt)
	inc	hl
	ld	(ix-02Dh),e		; legnagyobb szektorsorszám alsó bájtja
	ld	(ix-029h),d		; legnagyobb szektorsorszám felsõ bájtja
	ld	b,(hl)			; B= 21. bájt (média azonosító v. "hordozó" bájt)
	inc	hl
	inc	hl
	inc	hl
	ld	c,(hl)			; C= 24. bájt (sávonkénti szektorszám)
	inc	hl
	ex	af,af'
	jr	c,LC942			; ugrás, ha másolni kellett az UPB-t
	inc	hl
	ld	a,(hl)			; A= 26. bájt (fejek száma)
	inc	hl
	inc	hl
	jr	LC94A
;
LC942:	cp	002h			; fejek számának ellenõrzése CY=1 esetén
	jr	z,LC948			; ugrás, ha 2
	ld	a,001h			; egyébként 1
LC948:	ld	c,009h			; sávonkénti szektorszám = 9
LC94A:	ld	(ix-039h),c		; szektorszám a RAM változóba
	exx
	cp	(ix-031h)		; lemez oldalainak száma
	jr	z,LC97F			; ugrás, ha megegyezik a korábban letárolt értékkel
	cp	001h
	jr	z,LC97F			; ugrás, ha az UPB szerint egyoldalas a lemez
	ld	h,a			; H= 2 (?) lépéssebesség és ciklusszámláló egyben (?)
LC958:	ld	de,0FF00h		; D= aktuális sáv  E= FDC paraméterek
	ld	c,001h			; C= 1. oldal
	ld	b,(ix-041h)		; B= meghajtót kiválasztó kód
	call	LCA9D			; adott sávon egy szektorfejléc beolvasása
	jr	z,LC977			; ugrás, ha nem volt hiba
	and	021h
	jr	nz,LC9BF		; ugrás, ha nem üzemkész a meghajtó
	bit	4,d			; D-ben az eredeti hibajelzõk a DISKIO-tól
	jr	nz,LC970		; ugrás, ha a rekord nem található
	dec	h
	jr	nz,LC958		; 2-szer próbálkozik
LC970:	ld	a,0B1h			; hibakód: .NCOMP - nem kompatibilis lemez
	.db	21h			; a következõ bájtokkal: ld hl,0B53Eh - elfedi ld a,0B5h-t
LC973:	ld	a,0B5h			; hibakód: .NDOS - nem DOS lemez
LC975:	or	a
	ret
;
LC977:	ld	a,(iy-046h)		; A reg. = lemezrõl olvasott oldalszám
	dec	a
	jr	nz,LC970		; ugrás, ha nem 1 volt (hiba)
	ld	a,002h			; a lemez tényleg 2 oldalas
LC97F:	ld	(ix-031h),a		; lemez oldalainak száma a RAM változóba
	exx
	ld	a,(hl)			; A= 28. bájt (rejtett szektorok, alsó bájt)
	inc	hl
	ld	h,(hl)			; A= 29. bájt (rejtett szektorok, felsõ bájt)
	ld	(ix-025h),a
	ld	(ix-021h),h
	dec	de			; DE = legnagyobb szektorsorszám -1
	call	LCA47			; sáv/fej/szektor paraméterek kiszámítása az abszolút szektorsorszámból
	jr	c,LC973			; ugrás, ha túlcsordulás történt a szektorcím számításánál
	ld	a,d
	or	a
	ret	nz			; visszatérés, ha a sávszám felsõ bájtja nem nulla
	ld	a,e			; A reg.= sávszám alsó bájtja
	dec	a
	cp	0FEh
	jr	nc,LC973		; ugrás, ha nagyobb 254-nél (hiba)
	ld	(ix-035h),e		; legnagyobb sávszám tárolása a RAM-ban
	ld	a,b			; A reg.= média azonosító v. "hordozó" bájt
	cp	(ix-01Dh)
	jr	z,LC9C8			; ugrás, ha megegyezik a korábban tárolt értékkel
	ld	a,e			; A reg.= legnagyobb sávszám
	cp	033h			; összehasonlítás 51-el
	ld	a,(ix-03Dh)		; A reg.= meghajtó paraméter bájtja
	res	2,a			; 80 sávos jelzés törlése
	jr	c,LC9C2			; ugrás, ha a lemez sávszáma kisebb 51-nél
	set	2,a			; 80 sávos jelzés beállítása
	bit	1,a			; meghajtó sávszáma (?)
	jr	nz,LC9C2		; ugrás, ha a meghajtó is 80 sávos (?)
	ld	c,a
	push	bc			; média azonosító és meghajtó param. bájt a verembe
	ld	b,(ix-041h)		; B= meghajtót kiválasztó kód
	call	LCB85			; meghajtóban lévõ lemez sávszámának meghatározása (40 vagy 80)
	pop	bc
	jr	c,LC975			; ugrás, ha hiba történt (nem kompatibilis lemez)
LC9BF:	jr	nz,LC9CE		; ugrás, ha DISKIO hiba volt
	ld	a,c
LC9C2:	ld	(ix-03Dh),a		; meghajtó paraméter bájt a RAM változóba
	ld	(ix-01Dh),b		; média azonosító bájt a RAM változóba
LC9C8:	set	3,(ix-03Dh)		; érvényes UPB jelzése
	xor	a			; A reg.= nem történt hiba
	ret


;
;
;	DISKIO hibajelzõ bitek átkonvertálása hibakóddá
;	in:  A - hibajelzõk a DISKIO-tól
;	out: A - hibakód
;
LC9CE:	ld	hl,0C9E0h		; HL = hibakódok címe -1
LC9D1:	inc	hl			; következõ hibakód címe
	rrca				; következõ hibajelzõ bit CY-be
	jr	nc,LC9D1		; ugrás, ha a bit nem jelez hibát
	ld	a,(hl)			; hibakód A reg.-be
	exx
	cp	0AFh
	jr	nz,LC9DF		; ugrás, ha nem .NOUPB hiba
	res	3,(ix-03Dh)		; UPB bit törlése a meghajtó paraméterbájtjában
LC9DF:	or	a			; jelzõbitek A reg.-nek megfelelõen
	ret
;
LC9E1:	.db	0BCh			; .NRDY  - nem üzemkész
	.db	0BAh			; .VERFY - hiba az ellenõrzésnél
	.db	0B9h			; .DATA  - adatátviteli hiba (a lemez nem olvasható)
	.db	0B9h			; .DATA  - adatátviteli hiba (a lemez nem olvasható)
	.db	0B8h			; .RNF   - a szektor nem található
	.db	0AFh			; .NOUPB - nincs UPB
	.db	0B7h			; .WPROT - írásvédett lemez
	.db	0BFh			; .ICMD  - érvénytelen parancs


;
;
;	Egységkezelõ 4,5,6 parancsainak végrehajtása (fõciklus)
;	in:   B - szektorok száma
;	      C - egységszám (0..3)
;	     DE - szektorcím
;	out:  A - hibakód
;
LC9E9:	call	LCA79			; egységszám ellenõrzése, meghajtót kiválasztó kód beállítása B-ben
	exx
	ld	b,000h			; B' = összes átvitt szektor
	ld	c,a			; C' = szektorok száma
	exx
	bit	3,(ix-03Dh)		; meghajtó paraméter vizsgálata
	jr	z,LCA1C			; ugrás, ha nincs UPB beolvasva
	ld	l,a			; L reg.= szektorok száma
	or	a
	jr	z,LCA1E			; ugrás, ha a szektorok száma = 0
	xor	a
	bit	0,(ix-03Dh)		; sávszám ellenõrzött?
	call	z,LCB85			; meghajtóban lévõ lemez sávszámának meghatározása (40 vagy 80)
	jr	c,LCA1E			; ugrás, ha nem kompatibilis lemez
	or	a
	jr	nz,LC9CE		; ugrás a hibakód meghatározására, ha DISKIO hiba történt
	ld	h,a			; H=0
	dec	l			; L=szektorok száma-1
	add	hl,de			; HL = az utolsó szektor címe
	jr	c,LCA19			; ugrás, ha 16 biten nem ábrázolható, mert meghamisíthatja az ellenõrzést 
	push	bc
	ld	c,(ix-02Dh)		; BC= meghajtó legnagyobb szektorsorszáma
	ld	b,(ix-029h)
	sbc	hl,bc			; HL-ben lévõ szektorsorszám ellenõrzése
	pop	bc
	jr	c,LCA20			; ugrás, ha érvényes a szektorcím
LCA19:	ld	a,0BDh			; hibakód: .ISECT - érvénytelen szektor
	.db	021h			; a következõ bájtokkal: ld hl,0AF3Eh -így átlépi A reg. újabb beállítását
LCA1C:	ld	a,0AFh			; hibakód: .NOUPB - nincs UPB
LCA1E:	exx
	ret
LCA20:	call	LCA47			; sáv/fej/szektor paraméterek kiszámítása
	ld	d,e			; sávszám alsó bájtja D-be
	ld	e,a			; szektor száma E-be
LCA25:	ld	a,(ix-039h)		; A= sávonkénti szektorszám
	sub	e			; A reg.-ben a kezdõ szektortól az adott sáv
	inc	a			; adott oldalán hátralévõ szektorok száma +1
	exx
	cp	c			; összehasonlítás az átvivendõ szektorok számával (C')
	jr	c,LCA2F			; ugrás, ha az A-ban lévõ érték kisebb
	ld	a,c			; egyébként A reg. csökkentése az átvivendõ értékre
LCA2F:	exx
	ld	l,a			; L reg.-be a kiszámolt átvivendõ szektorok száma
	call	LCB26			; szektorátvitel DISKIO hívással, hibajavítás újrapróbálkozással
	jr	nz,LC9CE		; ugrás a hibakód meghatározására, ha DISKIO hiba történt
	exx
	or	c
	ret	z			; visszatérés, ha az összes szektort átvitte
	exx
	ld	e,001h			; kezdõ szektor száma = 1 (a másik oldalon folytatja az átvitelt)
	inc	c			; oldalszám növelése
	ld	a,(ix-031h)		; A reg.= meghajtóban lévõ lemez oldalainak száma (1 vagy 2)
	sub	c
	jr	nz,LCA45		; ugrás, ha az aktuális oldalszám nem érte el a max. értéket
	ld	c,a			; egyébként a 0. oldalra áll
	inc	d			; és az eggyel nagyobb sávon folytatja
LCA45:	jr	LCA25			; ismétlés, amíg az összes szektort át nem vitte


;
;
;	Sáv/fej/szektor paraméterek kiszámítása az abszolút szektorsorszámból
;	in:  DE - abszolút szektorsorszám
;	out:  A - szektor
;	      C - fej
;	     DE - sáv
;	     CY - 1 - a szektorsorszám túllóg a 16 biten ábrázolható értéken
;
LCA47:	xor	a			; A=0
	ld	l,(ix-025h)		; HL= eltolási érték (rejtett szektorok a lemez elején)
	ld	h,(ix-021h)
	add	hl,de
	ex	de,hl			; DE= abszolút szektorsorszám
	ret	c
	ld	c,(ix-039h)		; C= sávonkénti szektorszám
	call	LCA67			; DE osztása C-vel
	ld	c,(ix-031h)		; C= oldalak száma
	or	a			; CY=0, az egyoldalas lemez esetére
	dec	c
	jr	z,LCA63			; ugrás, ha egyoldalas a lemez
	dec	c			; C reg.=0
	sra	d			; DE osztása 2-vel a sávszámhoz
	rr	e
LCA63:	rl	c			; CY beléptetése C reg.-be -> oldalszám
	inc	a			; A = szektorsorszám (szektorok számozása 1-tõl indul)
	ret


;
;
;	DE osztása C-vel, DE-ben az eredmény, A-ban a maradék
;
LCA67:	push	bc			; BC mentése
	ld	b,010h			; 16-bites osztás lesz
	xor	a
LCA6B:	sla	e			; E léptetése balra, alsó bitbe 0 lép
	rl	d
	rla
	cp	c			; megnézi, hogy A >= C
	jr	c,LCA75			; ugrás, ha nem
	sub	c			; A reg. csökkentése C-vel
	inc	e			; E reg. növelése nem változtatja meg a felsõbb biteket, csak a 0.-at
LCA75:	djnz	LCA6B
	pop	bc			; BC visszaállítása
	ret


;
;
;	Egységszám ellenõrzése, meghajtót kiválasztó kód beállítása B-ben
;	in:   C - egységszám (0..3)
;	     IX - adatátviteli terület címe
;	     IY - változóblokk elejére mutat
;	out:  A - hibakód, egyébként B belépéskori értéke
;	      B - hiba esetén 0, egyébként az egységszámnak megfelelõ meghajtót kiválasztó kód (1,2,4,8)
;	     HL'- adatátviteli terület címe
;	     IX - IY-al megegyezõ helyre mutat, csak a meghajtó sorszámával eltolva
;
LCA79:	ld	a,c			; egységszám A reg.-be
	cp	004h			; összehasonlítás, hogy nagyobb-e 4-nél
	jr	nc,LCA8F		; ugrás, ha nagyobb vagy egyenlõ
	exx
	ld	d,000h
	ld	e,a			; DE'= egységszámnak megfelelõ eltolás
	push	iy
	ex	(sp),ix			; IX eredeti értéke a verembe, új értéke IY-ból átvéve 
	add	ix,de			; IX eltolása a meghajtó sorszámmal
	pop	hl			; korábbi IX vissza HL'-be (átviteli terület címe)
	exx
	ld	a,b
	ld	b,(ix-041h)		; meghajtót kiválasztó kód (1,2,4,8) B reg.-be
	ret
LCA8F:	pop	hl
	ld	a,0BEh			; belsõ hiba: .IUNUM - érvénytelen egységszám
	ld	b,000h
	ret


;
;
;	Adott sávon egy szektorfejléc beolvasása
;	in:   D - sáv száma (csak LCA97 és LCA99-nél belépve)
;	      E - FDC paraméterek (pl. MFM kódolás, dupla pálya)
;	out:  A - hibajelzõk a DISKIO-tól
;	      D - hibajelzõk a DISKIO-tól
;
LCA95:	ld	d,0FFh			; D = sáv száma (0FFh -> aktuális sáv)
LCA97:	ld	e,000h			; E = FDC vezérlõ paraméter módosítók
LCA99:	push	bc			; B = meghajtó száma
	ld	c,000h			; C = oldal száma
	.db	03Eh			; a következõ bájttal: ld a,0C5h , elfedve push bc-t
LCA9D:	push	bc
	push	hl
	push	ix
	ld	ix,0D039h		; IX-be belsõ RAM cím adatátviteli területnek
	ld	a,(iy-05Eh)		; fejléptetés sebessége A reg.-be
	and	003h			; alsó 2 bit maszkolása
	or	e
	ld	h,a			; H = FDC vezérlõ paraméterbájt
	ld	l,001h			; L = szektorok száma
	ld	a,006h			; parancskód: cím olvasása
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EB49h)
;
	.dw	0EB49h			; DISKIO hívása
;
	pop	ix
	pop	hl
	pop	bc
	ld	d,a			; hibajelzõ bitek D reg.-be is
	ret


;
;
;	Olvasás, írás, ellenõrzött írás, formázás végrehajtása DISKIO-val
;	in:   B - meghajtót kiválasztó kód (1,2,4,8)
;	      C - oldal száma (0,1)
;	      D - sávszám
;	      E - kezdõ szektor száma
;	      H - eddig átvitt szektorok száma
;	      L - a kiszámolt átvivendõ szektorok száma (adott sáv, adott oldalán)
;	      B'- összes eddig átvitt szektor
;	      C'- még hátralévõ átvivendõ szektorok száma
;	     HL'- diszk átviteli cím
;	out:  A - hibajelzõk a DISKIO-tól
;	     BC - változatlan
;	     DE - változatlan
;	      H - megnövelve az átvitt szektorokkal
;	      L - az át nem vitt szektorok száma
;	      B'- összes átvitt szektor (frissítve)
;	      C'- még hátralévõ átvivendõ szektorok száma (frissítve)
;	     HL'- átvitt szektorok számával megnövelt diszk átviteli cím
;
LCABB:	push	hl
	ld	a,(iy-05Eh)		; fejléptetés sebessége
	and	003h			; csak az alsó 2 bit kell
	ld	h,a
	ld	a,(ix-03Dh)
	and	006h
	cp	002h
	jr	nz,LCACD
	set	3,h			; "dupla pálya" jelzõ (pdf 100.old) - pl. 40-sávos lemeznél
LCACD:	ld	a,(ix-035h)		; A reg.-be a lemez sáv-száma
	sra	a			; osztás kettõvel
	cp	d			; összehasonlítás a sávszámmal
	jr	nc,LCAD7		; ha kisebb nála (külsõ sáv), nem kell elõkompenzáció (pdf 100.old)
	set	2,h			; elõkompenzálás engedélyezése (írásnál és formázásnál)
LCAD7:	exx
	push	hl
	ex	(sp),ix			; IX= diszk átviteli cím, régi értéke a verembe
	exx
	ld	a,(iy-048h)		; az egységkezelõ lementett parancskódja
	cp	008h
	jr	nz,LCAE6		; ugrás, ha nem formázás
	rrca				; parancskód osztása 2-vel
	jr	LCAED
LCAE6:	cp	005h
	ld	a,001h
	jr	c,LCAED			; ha kisebb volt mint 5, akkor olvasás
	inc	a			; ha >=5, akkor írás
LCAED:	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EB49h)
;
	.dw	0EB49h			; DISKIO hívása
;
	ex	af,af'			; visszatérési hibajelzõk mentése
	ld	a,(iy-048h)		; az egységkezelõ lementett parancskódja
	sub	006h
	jr	nz,LCB07		; ugrás, ha nem 6-os parancskód volt (írás ellenõrzéssel)
	or	l
	jr	z,LCB07			; ugrás, ha az átvitt szektorok száma 0
	ld	a,003h			; szektorok ellenõrzése
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EB49h)
;
	.dw	0EB49h			; DISKIO hívása
;
	jr	z,LCB07			; ugrás, ha nincs hiba
	ex	af,af'			; jelenlegi hibajelzõk mentése, az elõzõk elveszhetnek
LCB07:	pop	ix			; IX visszaállítása
	cp	008h			; flag-eket állít (?) vagy bug (?)
	ld	a,e			; A = szektor száma
	add	a,l
	ld	e,a			; E = kezdõ szektor + átvitt szektorok
	ld	a,l			; A = átvitt szektorok
	exx
	ld	e,a			; E'= átvitt szektorok
	add	a,h
	add	a,e
	ld	h,a			; H'= (diszk átviteli cím + átvitt szektorok * 512) felsõ bájtja
	ld	a,b
	add	a,e
	ld	b,a			; B'= összes átvitt szektor
	ld	a,c
	sub	e
	ld	c,a			; C'= még hátralévõ átvivendõ szektorok száma
	exx
	ld	a,l			; A = átvitt szektorok
	pop	hl			; HL = belépéskori értéke
	add	a,h
	ld	h,a			; H növelése az átvitt szektorokkal
	ld	a,l			; A = a kiszámolt átvivendõ szektorok száma
	exx
	sub	e			; A = számolt átvivendõ - átvitt szektorok
	exx
	ld	l,a			; L = az át nem vitt szektorok száma
	ex	af,af'			; hibajelzõk vissza A reg.-be
	ret


;
;
;	Egységkezelõ 4,5,6,8-as parancsának végrehajtása hibajavítással/újrapróbálkozással
;	(hibajavítási stratégiák: ld. pdf 103.old - nincs teljesen összhangban az itt lekódoltakkal)
;
;	in:   B - meghajtót kiválasztó kód (1,2,4,8)
;	      C - oldal száma (0,1)
;	      D - sávszám
;	      E - kezdõ szektor száma
;	      L - a kiszámolt átvivendõ szektorok száma (adott sáv, adott oldalán)
;	      B'- összes eddig átvitt szektor
;	      C'- még hátralévõ átvivendõ szektorok száma
;	     HL'- diszk átviteli cím
;	out:  A - hibajelzõk a DISKIO-tól
;	     BC - változatlan
;	     DE - változatlan
;	      L - átvitt szektorok száma
;
;
LCB26:	exx
	ld	d,004h			; D'=4 (próbálkozás-számláláshoz)
	exx
	ld	h,000h
LCB2C:	call	LCABB			; egységkezelõ 4,5,6,8-as parancsának végrehajtása
	or	a
	jr	z,LCB82			; ugrás, ha nem történt hiba
	push	hl
	ld	l,a			; hibakód mentése L-be is
	and	061h
	jr	nz,LCB62		; ugrás, ha 'írásvédett' vagy 'nem üzemkész' hiba jelzõk vannak (H=5 lesz, nincs újrapróbálkozás)
	ld	a,l			; eredeti hibajelzõk vissza A reg.-be
	and	00Eh
	jr	nz,LCB65		; ugrás, ha 'CRC' vagy 'adatvesztés' vagy 'ellenõrzési hiba' bitek jeleznek (H=1 lesz)
	exx				; 'a rekord nem található' hibabit lekezelése
	ld	a,d			; A reg. = D'
	exx
	cp	004h
	ld	a,l			; eredeti hibajelzõk vissza A reg.-be
	jr	nz,LCB68		; ugrás, ha nem az elsõ próbálkozás volt
	push	de
	ld	de,0FF00h		; D= 0FFh- aktuális pálya E= 00h- MFM kódolás
	call	LCA9D			; az aktuális pályán egy szektorfejlécet beolvas
	pop	de
	jr	z,LCB55			; ugrás, ha sikerült
	and	020h			; a fenntartott bitet vizsgálja (?)
	jr	nz,LCB62
	jr	LCB5B
;
LCB55:	ld	a,(iy-047h)
	cp	d			; összehasonlítás a sávszámmal
	jr	z,LCB5F			; ugrás, ha egyezik
LCB5B:	call	LCB85			; meghajtóban lévõ lemez sávszámának meghatározása (40 vagy 80)
	or	a
LCB5F:	ld	a,l			; eredeti hibajelzõk vissza A reg.-be
	jr	z,LCB68			; ugrás, ha nem volt hiba (H=2)
LCB62:	ld	h,005h			; ZF = 0
	.db	0CAh			; a következõ bájtokkal: jp z,L0126 elfedi ld h,001h-t
LCB65:	ld	h,001h
	.db	0CAh			; a következõ bájtokkal: jp z,L0226 elfedi ld h,002h-t
LCB68:	ld	h,002h
	push	af			; hibajelzõk a verembe
	exx
	ld	a,d			; A reg.= próbálkozás-számláló
	push	af
	exx
	sub	004h
	jr	z,LCB78			; ugrás, ha A=0, más esetben az A-ban évõ parancskóddal hívja a DISKIO-t
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EB49h)
;
	.dw	0EB49h			; DISKIO hívása, mindig ismeretlen parancs jelzéssel tér vissza (mert A=0FFh..0FCh) (bug?)
;
LCB78:	pop	af
	sub	h			; A reg.= D'-H
	exx
	ld	d,a			; számolt érték mentése D'-be
	exx
	pop	hl			; eredeti hibajelzõk vissza a verembõl H-ba (flag-ek nem változnak)
	ld	a,h			; majd A reg.-be, visszatérés esetére
	pop	hl
	jr	nc,LCB2C		; ismétlés D' értékének megfelelõen
LCB82:	ld	l,h			; L= átvitt szektorok száma
	or	a			; flag-ek a hibakód szerint beállítva
	ret


;
;
;	Meghajtóban lévõ lemez sávszámának meghatározása (40 vagy 80)
;	(Reseteli a meghajtót, az író/olvasó fejét a 8. sáv fölé mozgatja, majd újra reset)
;	in:   B - meghajtót kiválasztó kód (1,2,4,8)
;	     IX - belsõ változóblokkra mutat
;	out:  A - hibakód (DISKIO vagy MOPS)
;	     ZF - 0- volt hiba
;	     CY - 1- volt hiba (MOPS hibakód A reg.-ben)
;
LCB85:	push	bc			; B= meghajtó száma
	push	de			; DE mentése
	ld	c,002h			; C = próbálkozások száma
	res	0,(ix-03Dh)
	res	1,(ix-03Dh)
LCB91:	xor	a			; parancskód: diszk-rendszer reset
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EB49h)
;
	.dw	0EB49h			; DISKIO hívása
;
	ld	d,008h			; D = sáv száma (8.)
	call	LCA97			; szektor fejrész olvasása
	jr	z,LCBA9			; ugrás, ha nem történt hiba
	and	021h
	jr	nz,LCBD3		; ugrás, ha "nem üzemkész" jelzést kapott
LCBA2:	dec	c			; próbálkozások számának csökkentése
	jr	nz,LCB91		; ismétlés, ha még csak az elsõ próba volt
	ld	a,d			; hibajelzõ bitek ismét A reg.-be
	or	a
	jr	LCBD3			; ugrás a visszatérési procedurára
;
LCBA9:	ld	e,(ix-03Dh)		; meghajtó paraméterbájtja
	set	1,e			; 40 sávosra állítja
	ld	a,(iy-047h)		; ellenõrzi, hogy a 4. vagy a 8. sáv fölé került-e a fej
	cp	004h			; ha a 4. fölött van, akkor csak 40-sávos a lemez
	jr	z,LCBCB
	cp	008h			; ha a 8. fölött van, akkor 80-sávos
	jr	z,LCBC4
	cp	010h			; megvizsgálja 16-ra is
	ld	d,010h
	jr	nz,LCBA2		; ugrás, ha nem egyenlõ, újra kell próbálkozni
	ld	a,0B1h			; hibakód: .NCOMP - nem kompatibilis lemez
	scf				; hiba jelzése
	jr	LCBD3			; ugrás a visszatérési procedurára
;
LCBC4:	bit	2,e
	jr	nz,LCBCD
	res	1,e			; 40-sávos jelzés törlése, ZF marad 1
	.db	0C2h			; a következõ bájtokkal: jp nz,L93CB - elfedi "res 2,e" -t
LCBCB:	res	2,e			; 80-sávos jelzés törlése
LCBCD:	set	0,e			; ellenõrzöttség jelzése (?)
	ld	(ix-03Dh),e		; meghajtó paraméter mentése
	xor	a
LCBD3:	push	af			; hibajelzõk mentése
	xor	a			; parancskód: diszk-rendszer reset
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EB49h)
;
	.dw	0EB49h			; DISKIO hívása
;
	pop	af			; hibajelzõk visszaállítása
	pop	de			; elmentett regiszterek vissza
	pop	bc
	ret


;
;
;	Egységkezelõ 8. parancsának végrehajtása (fõciklus)
;	Leformázza a lemezt és felírja a BOOT szektort.
;	in:   B - "hordozó" bájt (a lemez kívánt formátumát azonosítja pl. 0F9h -> 2 oldal, 9 szektor/old, 80 sáv)
;	      C - egységszám (0..3)
;	out:  A - hibakód
;
LCBDE:	call	LCA79			; egységszám ellenõrzése, meghajtót kiválasztó kód beállítása B-ben
	ld	c,a			; C= "hordozó" bájt
	cp	0F8h
	ld	a,0B5h			; hibajelzés: .NDOS - nem DOS lemez
	ret	c			; visszatérés, ha a "hordozó" bájt < 0F8h
	ld	h,(iy-05Eh)		; H= fejléptetés sebessége
	ld	a,008h			; A reg. = meghajtó vizsgálata parancskód
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0EB49h)
;
	.dw	0EB49h			; DISKIO hívása
;
	jp	nz,LC9CE		; ugrás a hibakód meghatározására, ha DISKIO hiba történt
	ld	d,003h			; meghajtó ellenõrzött és 80 sávos (???) jelzés
	inc	l			; meghajtó típusa
	jr	z,LCBFD			; ugrás, ha 80 sávos
	res	1,d			; (???)
	set	2,c			; a "hordozó" bájtot átállítja 40 sáv formátumúra (oldal- és szektorszám marad)
LCBFD:	bit	2,c			; "hordozó" bájt ellenõrzése sávszám szempontjából
	jr	nz,LCC03		; ugrás, ha 40 sávos a formátum
	set	2,d			; 80 sávos lemez jelzése
LCC03:	ld	(ix-03Dh),d		; meghajtó paraméter mentése
	ld	d,a			; D=0
	call	LCA97			; adott sávon (0.) egy szektorfejléc beolvasása
	and	0A1h			; hibajelzõk maszkolása: ismeretlen parancs, fenntartott, nem üzemkész
	ld	a,0BCh			; hibakód: .NRDY - a meghajtó nem üzemkész
	ret	nz			; visszatérés, ha a maszkolt bitek közül bármelyik aktív
	exx				; a formázáshoz szükséges adattömb elkészítése (kb. 6500 bájt):
	push	hl			; HL' a verembe (átviteli terület címe)
	ld	de,0CD1Ch		; "tömörített" adatblokkok címe a ROM-ban
	ld	b,005h			; 5 adatblokk bevezetésnek
	call	LCD0E			; adatblokkok kiterítése HL' címre
	ld	c,009h			; 9 szektor lesz
	ld	a,001h			; szektorsorszám
	ex	af,af'			; A reg. mentése
LCC1E:	ld	de,0CD26h		; "tömörített" adatblokkok címe a ROM-ban
	ld	b,004h			; 4 adatblokk következik
	call	LCD0E			; adatblokkok kiterítése HL' címre folytatólagosan
	ex	af,af'			; A reg.-be vissza a szektorsorszám
	ld	(hl),a			; szektorsorszám letárolása a blokk után
	inc	hl			; cím növelése
	inc	a			; szektorsorszám növelése
	ex	af,af'			; A reg. mentése
	ld	b,00Ah			; következó 10 blokk kicsomagolása
	call	LCD0E
	dec	c			; ciklusszámláló csökkentése
	jr	nz,LCC1E		; ismétlés, a kívánt szektorszám eléréséig
	ld	b,002h			; még további 2 adatblokk kiterítése
	call	LCD0E
	pop	hl			; átviteli terület visszaállítása HL'-be
	exx
LCC3A:	call	LCC96			; lemez formázása a 0. sávtól a legbelsõig (40 v. 80)
	ld	(iy-048h),a		; az egységkezelõ lementett parancskódja = 0
	call	LCC96			; visszaolvas az összes sáv minden oldalán minden szektort
	ld	a,c			; "hordozó" bájt A reg.-be
	exx
	push	hl			; HL' a verembe (átviteli terület címe)
	ld	c,a			; "hordozó" bájt C' reg.-be
	call	LC8C1			; formátumnak megfelelõ adatterület elõkészítése (BOOT szektorhoz)
	ex	de,hl			; DE' = átviteli terület címe + 11
	ld	hl,0CC8Fh		; 11 bájtnyi adat bemásolása a ROM-ból az adatterület elejére:
	ld	bc,0000Bh		; 0EBh,0FEh,090h,"VTDOS1.2"
	dec	de
	lddr
	ld	c,01Fh			; C = eltolási érték
	ex	de,hl
	add	hl,bc
	ld	(hl),0C9h		; 30. bájt = 0C9h
	ld	c,022h
	add	hl,bc
	ex	de,hl			; DE' = 64. bájt címe
	ld	hl,0CC90h		; 6 bájtnyi adat bemásolása a ROM-ból DE címre:
	ld	c,006h			; "VOL_ID"
	ldir
	inc	de			; DE' = 71. bájt címe
	push	iy
	pop	hl
	ld	bc,0FFA7h		; BC' = -89
	add	hl,bc			; HL' = 0D080h - 059h = 0D027h
	ld	bc,00004h		; 4 bájt lesz
	ldir				; 28 bites véletlenszám bemásolása a 71. bájttól
	pop	hl			; átviteli terület visszaállítása HL'-be
	exx
	push	bc			; BC mentése
	ld	de,00001h		; 1 szektor írása a 0. oldal 0. sáv 1. szektorától
	ld	c,d
	ld	l,e
	ld	(iy-048h),005h		; az egységkezelõ lementett parancskódja = 5 (szektorok írása)
	call	LCB26			; egységkezelõ 4,5,6,8-as parancsának végrehajtása hibajavítással/újrapróbálkozással
	pop	bc			; BC visszaállítása
	jr	nz,LCCD0		; ugrás, ha hiba volt (hibakód meghatározása)
	ret


;
LCC85:	.db	0EBh,0FEh,090h,"VTDOS1.2"
;
LCC90:	.db	"VOL_ID"


;
;
;	Meghajtó összes sávján és oldalán formázás vagy szektorok visszaolvasása (ellenõrzés)
;	megj.:
;	- 2 oldalas lemez formázása esetén ellenõrzi, hogy a 0. sáv 1. oldalán sikeres-e
;	  a mûvelet végrehajtása. Ha nem, akkor megváltoztatja a "hordozó" bájt értékét
;	  1 oldalas formátumra és ismét "meghívatja" magát a fõrutinból.
;	- hiba esetén nem tér vissza a hívó rutinhoz, hanem közvetlenül annak meghívójához
;
;	in:
;	out:
;
LCC96:	pop	hl			; visszatérési cím HL-be
	ld	e,000h
LCC99:	ld	a,c			; "hordozó" bájt A reg.-be
	and	001h
	ld	d,a			; D= oldalak száma
LCC9D:	push	hl			; visszatérési cím ismét vissza a verembe
	push	de
	exx
	pop	bc
	push	hl			; átviteli terület kezdõcíme a verembe
	bit	3,(iy-048h)		; az egységkezelõ lementett parancskódja
	jr	z,LCCB7			; ugrás, ha nem formázás (parancskód < 8)
	ld	a,009h			; 9 szektor van
	ld	de,00098h		; az elsõ szektor adatához az eltolási érték
LCCAD:	add	hl,de			; HL'= az átviteli területen a megfelelõ helyre mutat
	ld	(hl),c			; sávszám beállítása
	inc	hl
	ld	(hl),b			; oldalszám beállítása
	ld	de,0028Fh
	dec	a
	jr	nz,LCCAD		; ismétlés az összes szektor beállításáig
LCCB7:	pop	hl			; HL' megint az átviteli terület elejére mutat
	push	hl
	exx
	push	bc
	push	de
	ld	l,009h			; L = 9 szektor
	bit	1,c			; "hordozó" bájt vizsgálata
	jr	z,LCCC3			; ugrás, ha sávonként 9 szektor kell
	dec	l			; L = 8 szektor
LCCC3:	ld	c,d			; C = oldal száma (0,1)
	ld	d,e			; D = sávszám
	ld	e,001h			; E = kezdõ szektor száma
	call	LCB26			; egységkezelõ 4,5,6,8-as parancsának végrehajtása hibajavítással/újrapróbálkozással
	pop	de			; elmentett regiszterek vissza
	pop	bc
	exx
	pop	hl			; HL' megint az átviteli terület elejére mutat
	exx
	pop	hl			; visszatérési cím HL-be
LCCD0:	jp	nz,LC9CE		; ugrás a hibakód meghatározására, ha DISKIO hiba történt
	call	LC123			; CTRL-ESC állapotjelzõ vizsgálata
	ret	z			; visszatérés, ha felhasználói megszakítás volt (az eredeti hívó rutin fölötti szintre)
	dec	d			; oldalszám csökkentése
	jp	p,LCC9D			; ugrás, ha a 0. oldal következik
	bit	0,c			; "hordozó" bájt vizsgálata
	jr	z,LCD02			; ugrás, ha egyoldalas a lemez
	bit	3,(iy-048h)		; az egységkezelõ lementett parancskódja
	jr	z,LCD02			; ugrás, ha nem formázás (parancskód < 8)
	ld	a,e
	or	e			; sávszám vizsgálata
	jr	nz,LCD02		; ugrás, ha nem a 0. sávon van
	push	de
	push	bc
	ld	c,001h			; C= 1. oldal kiválasztása
	call	LCA9D			; adott sávon egy szektorfejléc beolvasása
	pop	bc
	pop	de
	jr	z,LCCFC			; ugrás, ha nincs hiba
	and	021h			; "fenntartott" és "nem üzemkész" bitek maszkolása
	jr	nz,LCCD0		; ugrás, ha hibát jeleznek
LCCF8:	dec	c			; átállítja a "hordozó" bájtot 1 oldalas formátumra
	jp	LCC3A			; ismét meghívatja önmagát
;
LCCFC:	ld	a,(iy-046h)		; lemezrõl olvasott oldalszám (?) vizsgálata
	dec	a
	jr	nz,LCCF8		; ugrás, ha nem 1 volt
LCD02:	ld	a,028h			; A reg. = 40
	bit	2,c			; "hordozó" bájt vizsgálata
	jr	nz,LCD09		; ugrás, ha 40 sávos lemez kell
	add	a,a			; A reg. = 80
LCD09:	inc	e			; sávszám növelése
	sub	e			; összehasonlítás a kívánt sávszámmal
	jr	nz,LCC99		; ugrás, ha még nem érte el
	jp	(hl)			; ugrás a visszatérési címre


;
;
;	Adatblokkok kitömörítése
;	in:   B - adatblokkok száma, minden blokk elsõ bájtja megadja a blokk hosszát, második az adatbájtot
;	     DE - forrás terület, B darab blokkal
;	     HL - cél terület, az adatbájtból a blokkhossznak megfelelõ darabszámút másol ide
;	out: BC - megõrzõdik
;	     DE,HL - az átmásolt blokkok utánra mutatnak (a forrás ill. a cél területen)
;
LCD0E:	push	bc
	ld	a,(de)
	ld	b,a			; B= aktuális blokk hossza
	inc	de
	ld	a,(de)			; A= adatbájt
	inc	de
LCD14:	ld	(hl),a			; B darab adatbájt letárolása HL címre
	inc	hl
	djnz	LCD14
	pop	bc
	djnz	LCD0E			; következõ blokk "kicsomagolása"
	ret


;
;	Tömörített adatblokkok (egy sáv formázási adatterületének elkészítéséhez)
;
LCD1C:	.db	03Ch,04Eh,00Ch,000h,003h,0F6h,001h,0FCh,03Ch,04Eh
;
LCD26:	.db	00Ch,000h,003h,0F5h,001h,0FEh,002h,000h
;
	.db	001h,002h,001h,0F7h,016h,04Eh,00Ch,000h,003h,0F5h
	.db	001h,0FBh,000h,0E5h,000h,0E5h,001h,0F7h,054h,04Eh
;
	.db	000h,04Eh,0CCh,04Eh




;
;
;	FISH funkció végrehajtása
;
;	in:   A - funkciókód
;	out:  A - hibakód
;	     AF',BC',DE',HL',IY - megõrzõdik
;
LCD46:	cp	020h
LCD48:	jr	nc,LCD98		; ugrás, ha A>= 20h (1Fh a legnagyobb funkciószám)
	cp	00Fh
	jr	nc,LCD51		; ugrás, ha A>= 0Fh (nem kell reg. csere)
	push	de			; DE átkerül IX-be
	pop	ix
LCD51:	push	iy			; regiszterek mentése a verembe
	exx
	push	hl
	push	de
	push	bc
	add	a,a			; A reg.= funkciószám *2
	ld	c,a
	ld	b,000h			; BC = funkciószám *2
	ex	af,af'
LCD5C:	push	af			; AF' mentése
	ld	iy,0D080h
	ld	(iy+007h),b		; írás/olvasás vezérlõ flag-jeinek nullázása
	ld	(0D06Bh),sp		; veremmutató mentése a RAM-ba
	ld	hl,0CD9Ch		; HL= FISH funkciótábla báziscíme
	add	hl,bc
	ld	e,(hl)
	inc	hl
	ld	d,(hl)			; DE-ben a funkció végrehajtási (memórialapozásos) címe
	ld	(0DB2Bh),de		; ezt a RAM-ba menti
	exx
	xor	a			; A reg. nullázása
LCD75:	call	LDB28			; funkció meghívása
	ld	sp,(0D06Bh)		; veremmutató visszaállítása
	ex	af,af'			; AF'= hibakód
	call	LC123			; CTL-ESC-t nyomtak?
	jr	nz,LCD86		; ugrás, ha nem
	xor	a
	ld	(0DFF4h),a		; CTRL-ESC jelzõ törlése, A'-ben a .STOP hibakód
LCD86:	xor	a
	ld	(0DFF7h),a		; FSH_PG = 0 (felhasználói RAM a 3. lapon)
	ld	(0DFF3h),a		; fájl önmagára másolását megakadályozó flag törlése
	pop	af
	ex	af,af'			; AF' visszaállítása, A reg.-ben a hibakód
	exx
	pop	bc			; BC', DE', HL' visszaállítása
	pop	de
	pop	hl
	exx
	pop	iy			; IY visszaállítása
	or	a			; flag-ek beállítása a hibakódnak megfelelõen
	ret
;
LCD98:	ld	a,0AEh			; hibakód beállítása
	or	a			; A=.ICALL - érvénytelen FISH funkciószám
	ret


;
;
;	FISH funkciótábla
;
	.dw	0CD98h		; 00h - hibajelzés
	.dw	0E010h		; 01h - Útvonalnév-string elemzése
	.dw	0E038h		; 02h - Könyvtár-változtatás
	.dw	0E060h		; 03h - Aktuális könyvtár beolvasása
	.dw	0E0A8h		; 04h - Elsõ keresése
	.dw	0E0B7h		; 05h - Következõ keresése
	.dw	0E081h		; 06h - Fájl létrehozása
	.dw	0E078h		; 07h - Könyvtár létrehozása
	.dw	0E37Fh		; 08h - Törlés
	.dw	0E429h		; 09h - Átnevezés
	.dw	0E492h		; 0Ah - Áthelyezés
	.dw	0E567h		; 0Bh - Attribútumok változtatása
	.dw	0E652h		; 0Ch - Fájl megnyitása
	.dw	0E5A0h		; 0Dh - Fájl lezárása
	.dw	0CE6Ch		; 0Eh - Pufferek törlése
	.dw	0E6B9h		; 0Fh - Olvasás fájlból
	.dw	0E6BAh		; 10h - Írás fájlba
	.dw	0E6B8h		; 11h - Írás 0-töltéssel
	.dw	0E673h		; 12h - Abszolút szektor olvasás
	.dw	0E674h		; 13h - Abszolút szektor írás
	.dw	0CECCh		; 14h - Login vektor beolvasása
	.dw	0CE91h		; 15h - Lemez-foglaltsági információk beolvasása
	.dw	0D208h		; 16h - Logikai meghajtó konvertálása fizikai meghajtóvá
	.dw	0CDE5h		; 17h - Lemez formattálása
	.dw	0D1A7h		; 18h - MAPDISK (fizikai meghajtók egymáshoz rendelése)
	.dw	0D1E2h		; 19h - ASSING (logikai és fizikai meghajtók összerendelése)
	.dw	0CEE7h		; 1Ah - Rendszerváltozók beolvasása/beállítása
	.dw	0EF37h		; 1Bh - Aktuális dátum beolvasása
	.dw	0EF70h		; 1Ch - Aktuális dátum beállítása
	.dw	0EFA1h		; 1Dh - Aktuális idõ beolvasása
	.dw	0EFACh		; 1Eh - Aktuális idõ beállítása
	.dw	0CDE1h		; 1Fh - Verziószám lekérdezése



;
;	Külsõ hibakezelõ függvényre ugró rutin
;	in:   B - hibakód
;	     HL - a külsõ hibakezelõ függvény címe
;	out: -
;
LCDDC:	ld	a,(0D06Dh)		; A reg.= IGNORE válasz felajánlásának lehetõsége: 0 - lehet 0FFh - nem lehet
	or	a
LCDE0:	jp	(hl)			; ugrás a külsõ hibakezelõ függvényre


;
;
;	FISH 1Fh: Verziószám lekérdezése
;
;	in: -
;	out: A - hibakód (0)
;	     B - fõ verziószám
;	     C - aktualizálási szám
;
LCDE1:	ld	bc,00102h		; verziószám: 1.2
	ret


;
;
;	FISH 17h: Lemez formattálása
;
;	in:  B - "hordozó" bájt a kívánt formátumhoz
;	     C - logikai egységszám
;	    DE - pufferterület (6500 bájt) címe
;	out: A - hibakód
;
LCDE5:	call	LCE53			; meghajtó szektorbuffereinek felszabadítása, idõzítõ nullázása
	ret	nz			; visszatérés, ha hiba történt
	push	bc
	ld	a,008h			; parancskód: 8 - lemez formázása
	call	LC0FA			; egységkezelõ funkciójának meghívása
	pop	bc
	jr	z,LCDF8			; ugrás, ha nem történt hiba
	cp	0BFh			; hibakód .ICMD ?
	ret	nz			; visszatérés, ha nem illegális parancs miatt volt a hiba
	ld	a,0ABh			; új hibakód: .IDVR - érvénytelen meghajtó
	ret
;
LCDF8:	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D0B7h)
;
	.dw	0D0B7h			; lemezcsere ellenõrzés, szektorbufferek felszabadítása, UPB beolvasása, belsõ FCB pufferrel
;
	or	a
	ret	nz			; visszatérés, ha hiba történt
	push	hl			; HL a fizikai meghajtó táblázatára mutat
	push	hl
	ld	de,0001Dh
	add	hl,de
	ld	c,(hl)			; C= média azonosító ("hordozóbájt") a meghajtó táblázatból
	ld	b,00Fh			; BC= beállítandó 12 bites FAT érték 
	ld	h,c
	ex	(sp),hl			; HL a fizikai meghajtó táblázatára mutat, hordozóbájt a verembe
	ld	e,d			; DE= 0000h
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D512h)
;
	.dw	0D512h			; FAT elem beállítása (a 0. elem a hordozóbájtot tartalmazza)
;
	inc	de			; DE= 00001h
	ld	bc,0FFFFh		; BC= 0FFFFh
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D512h)
;
	.dw	0D512h			; FAT elem beállítása (a 1. elem mindig 0FFFh)
;
LCE19:	inc	de			; DE= következõ klaszter azonosító
	ld	bc,00000h		; BC= 00000h (szabad klaszter jelzése)
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D512h)
;
	.dw	0D512h			; FAT elem beállítása
;
	push	hl			; HL a fizikai meghajtó táblázatára mutat
	ld	bc,00016h
	add	hl,bc
	ld	a,(hl)
	inc	hl
	ld	h,(hl)
	ld	l,a			; HL= max. klaszter szám
	dec	hl
	sbc	hl,de			; HL= max. klaszter szám - aktuálisan beállított FAT elem
	pop	hl			; HL a fizikai meghajtó táblázatára mutat
	jr	nz,LCE19		; ismétlés, amíg az összes klaszterbejegyzést nem állította szabadra
	ld	bc,00012h
	add	hl,bc			; HL a meghajtó táblázat adott elemére mutat
	ld	c,(hl)
	inc	hl
	ld	b,(hl)			; BC= fõkönyvtár kezdõ szektora
	inc	hl
	ld	e,(hl)
	inc	hl
	ld	d,(hl)			; DE= adatterület kezdete
	ld	h,d
	ld	l,e
	sbc	hl,bc			; HL= adatterület kezdete - fõkönyvtár kezdõ szektora
	pop	af			; A reg.= hordozóbájt
	cp	0FEh			; összehasonlítás 1 oldal/8 szektor/ 40 sáv formátummal
	ld	a,l			; A reg.= fõkönyvtár hossza szektorban
	pop	hl			; HL a fizikai meghajtó táblázatára mutat
	dec	de			; DE= adatterület kezdete -1
	jr	nc,LCE4D		; ugrás, ha a hordozó bájt 0FFh vagy 0FEh
	call	LDB2E			; 2.lapon lévõ rutin hívása (cím: 0E310h)
;
	.dw	0E310h			; adott szektorterület (fõkönyvtár) törlése
;
LCE4D:	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D45Dh)
;
	.dw	0D45Dh			; HL-el adott meghajtóhoz tartozó szektorbufferek "megtisztítása"
;
	ret


;
;
;	Meghajtó szektorbuffereinek felszabadítása, idõzítõ nullázása
;
LCE53:	push	de
	push	bc
	ld	b,002h			; funkcióválasztás: adott logikai meghajtóhoz tartozó fizikai meghajtó szektorbuffereinek "megtisztítása"
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D0BDh)
;
	.dw	0D0BDh			; lemezcsere ellenõrzés, szektorbufferek felszabadítása, UPB beolvasása
;
	pop	bc
	pop	ix
	or	a
	ret	nz			; visszatérés, ha hiba történt
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D46Dh)
;
	.dw	0D46Dh			; adott meghajtóhoz tartozó szektorbufferekben a meghajtó azonosító törlése
;
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D1D4h)
;
	.dw	0D1D4h			; meghajtó idõzítõjének nullázása, aktuális könyvtár a fõkönyvtár
;
	ret


;
;
;	FISH 0Eh: Pufferek törlése
;
;	in:  B  - meghajtó száma (0-default  0FFh-mind)
;	     C  - 0-csak puffertörlés  0FFh-pufferek törlése és érvénytelenítése
;	out: A  - állapotkód
;
LCE6C:	ld	a,b			; választott meghajtó A reg.-be
	inc	b
	jr	z,LCE7F			; ugrás, ha minden meghajtóra vonatkozik
	dec	b
	jr	nz,LCE76		; ugrás, ha nem a default meghajtó
	ld	a,(0D021h)		; default meghajtó A reg.-be
LCE76:	call	LC095			; logikai meghajtó hozzárendelési táblázatelemének kiolvasása
	or	a			; A reg.-ben a fizikai meghajtó sorszáma
	jr	nz,LCE7F		; ugrás, ha nem nulla
	ld	a,0ABh			; hibakód: .IDRV - érvénytelen meghajtó
	ret				; visszatérés
;
LCE7F:	ld	b,a			; meghajtó sorszám mentése B reg.-be
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D45Eh)
;
	.dw	0D45Eh			; A reg.-ben adott meghajtóhoz tartozó szektorbufferek "megtisztítása" 
;
	or	c			; C=0-csak puffertörlés
	ret	z			; visszatérés, ha nem volt hiba és C=0 volt
	ld	a,b			; választott meghajtó A reg.-be
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D46Eh)
;
	.dw	0D46Eh			; A reg.-ben adott meghajtóhoz tartozó szektorbufferek felszabadítása
;
	call	LC07A			; logikai meghajtók megjelölése, hogy a bennük lévõ lemezt ellenõrizni kell
	ret


;
;
;	FISH 15h: Lemez-foglaltsági információk beolvasása
;
;	in:  B  - logikai egységszám
;	out: A  - állapotkód
;	     B  - szektorok száma alapegységenként
;	     DE - alapegységek száma a lemezen
;	     HL - szabad alapegységek száma (HL<DE)
;	     IX - az egység-leíró terület címe
;
LCE91:	ld	c,b			; C= logikai egységszám
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D0B7h)
;
	.dw	0D0B7h			; lemezcsere ellenõrzés, szektorbufferek felszabadítása, UPB beolvasása, belsõ FCB pufferrel
;
	or	a
	ret	nz			; visszatérés, ha hiba történt
	push	hl
	pop	ix			; IX a fizikai meghajtó táblázatára mutat
	ld	e,(ix+016h)
	ld	d,(ix+017h)		; DE= max. klaszter szám
	push	de			; DE mentése a verembe
	ld	de,00002h		; DE= kezdõ klasztersorszám (0002h)
	ld	b,d			; BC= szabad klaszterek száma (0000h)
	ld	c,d
LCEA8:	push	de
	call	LDB2E			; 1.lapon lévõ rutin hívása (cím: 0D4C8h)
;
	.dw	0D4C8h			; adott klaszterhez tartozó FAT bejegyzés kiolvasása
;
	ld	a,d
	or	e
	jr	nz,LCEB3		; ugrás, ha a kiolvasott érték nem 0000h
	inc	bc			; szabad klaszterek számlálójának növelése
LCEB3:	pop	de			; DE= aktuális klasztersorszám
	inc	de			; klasztersorszám növelése
	ex	(sp),hl			; HL= max. klaszter szám
	sbc	hl,de
	add	hl,de
	ex	(sp),hl			; max. klaszter szám vissza a verembe
	jr	nz,LCEA8		; ugrás, ha még nem érte el a max. klaszter számot
	ld	h,b
	ld	l,c			; HL= szabad klaszterek száma
	pop	de			; DE= max. klaszter szám
	dec	de
	dec	de			; DE= max. klaszter szám - az elsõ kettõ nem használt bejegyzés
	ld	bc,00008h
	add	ix,bc			; IX a fizikai meghajtó táblázatának 8. bájtjára mutat (ld. pdf 84. oldal)
	ld	b,(ix+002h)
	inc	b			; B= klaszterenkénti szektorszám
	xor	a
	ret


;
;
;	FISH 14h: Login vektor beolvasása
;
;	in:     -
;	out: A  - állapotkód
;	     DE - a login vektor nagyobb helyiértékû része
;	     HL - a login vektor kisebb helyiértékû része
;
LCECC:	ld	h,a			; HL = 0
	ld	l,a
	ld	d,a			; DE = 0
	ld	e,a
	ld	b,010h			; 16 logikai meghajtót ellenõriz
LCED2:	ld	a,b
	exx
	call	LC095			; logikai meghajtó hozzárendelési táblázatelemének kiolvasása
	ld	a,(hl)			; HL a hozzárendelt fizikai meghajtó táblázatának címére mutat
	inc	hl
	or	(hl)			; ha a meghajtó táblázatának címe nem nulla,
	add	a,0FFh			; akkor CY=1
	exx
	adc	hl,hl			; CY értékének beléptetése HL-be jobbról, HL shiftelése balra
	rl	e			; legfelsõ kilépõ bit beléptetése DE-be
	rl	d
	djnz	LCED2			; ismétlés, amíg az összes meghajtót nem ellenõrizte
	xor	a			; hibakód törlése
	ret


;
;
;	FISH 1Ah : Rendszerváltozók beolvasása/beállítása
;
;	in:  B  - ha B=0, akkor olvasás, egyébként írás
;	     D  - új adat, ha írás
;	     E  - változó sorszáma
;	out: A  - állapotkód
;	     D  - változó aktuális értéke
;	     HL - a változóra mutat a diszk RAM-jában
;
LCEE7:	ld	a,e			; változósorszám ellenõrzése
	cp	02Bh
	ld	a,099h			; hibakód: .VAR - nem létezõ változósorszám
	ret	nc			; visszatér, ha sorszám > 02Ah
	ld	a,d			; A reg.= írandó adat
	ld	hl,0D000h		; változó RAM címének kiszámítása
	ld	d,000h
	add	hl,de			; cím HL-ben
	inc	b
	dec	b
	jr	z,LCEF9			; ugrás, ha csak olvasás
	ld	(hl),a			; új érték beírása
LCEF9:	ld	d,(hl)			; D= kiolvasott érték
	xor	a			; hibakód törlése
	ret


	.org	0CFFFh			; kitöltés 0-val a 4kB-os ROM lap végéig
	.db	000h


.end
