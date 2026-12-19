;
;	VT-DOS 1.1 Cartridge
;
;
;

#define PG0ADR(addr)	addr - 0C000h	; makró a 0. lapra lapozott U3 RAM-beli címek számításához

LC02E	.equ	0C02Eh			; FISH belépési pont a floppy ROM-ban
LC031	.equ	0C031h			; DISKIO belépési pont a floppy ROM-ban
LDDEB	.equ	0DDEBh			; a floppy RAM-ba töltött rutin címe 1.
LDF01	.equ	0DF01h			; a floppy RAM-ba töltött rutin címe 2.
LDF49	.equ	0DF49h			; a floppy RAM-ba töltött rutin címe 3.



	.org	0C000h
;
	.db	"MOPS"
;
	ld	a,030h			; U0,U1,U2,CART lapozás
	out	(002h),a		; memórialapozás beállítása
	exx
	ld	hl,00048h		; HL' a 0. interfészkártya RAM területére mutat
	ld	de,00030h
	in	a,(05Ah)		; kártyaazonosító port beolvasása A reg.-be
	ld	b,h			; B'= csatlakozó sorszáma (0)
LC012:	ld	c,a
	and	003h
	cp	002h			; floppy csatoló keresése a kártyaazonosító bájtban
	jr	z,LC053			; ugrás, ha megtalálta
	ld	a,c			; egyébként az azonosító bájt léptetése a következõ kártyahelyre
	rrca
	rrca
	inc	b
	add	hl,de			; HL' a következõ csatoló RAM területére mutat
	inc	h
	dec	h
	jr	z,LC012			; ismétlés, amig nem haladta meg a 4. csatoló memóriacímét
LC022:	exx
	ld	hl,0FFEAh		; HL= -22
	add	hl,de			; HL= 00322h (DE belépéskor a SYS ROM-ban egy "MOPS" szöveg utánra mutatott)
	ld	a,020h			; SYS,U1,U2,CART lapozás
	out	(002h),a		; memórialapozás beállítása
	jp	(hl)			; visszatérés a rendszer ROM-ba
;



LC02C:	.db	"VT-DOS  "
	.db	"Copyright (1986) IS Systems Ltd"


LC053:	ld	a,b			; A reg.= floppy illesztõt tartalmazó csatlakozó sorszáma
	rrca
	rrca
	out	(003h),a		; a csatolónak megfelelõ IOMEM kiválasztása
	ld	de,LC02C		; DE= a "VT-DOS  " szövegre mutat
	ld	b,006h
LC05D:	ld	a,(de)			; szöveg ellenõrzése
	cp	(hl)			; HL= a diszk illesztõ MOPS-os RAM területére mutat
	jr	nz,LC022		; visszatérés a ROM-ba, ha nem egyezik (pl. a floppy rendszer nem inicializálódott, vagy nem VT-DOS-os)
	inc	hl			; összehasonlítandó szövegek mutatóinak növelése
	inc	de
	djnz	LC05D			; ismétlés 6 karakterre
	ld	a,(00B1Bh)		; A reg.= P3RAM változó
	or	a
	jr	nz,LC022		; ugrás, ha hibás az U3-as RAM lap (vagy csak 32kB-os a gép)
	ld	a,038h			; U3,U1,U2,CART lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	hl,LC08B		; HL= átmásolandó memóriaterület kezdete
	ld	de,PG0ADR(LC08B)	; DE= célcím az U3 RAM-ban a 0. lapon
	ld	bc,U3COPY_END - LC08B	; BC= másolandó hossz (majdnem a teljes 16kB-os ROM)
	ldir				; memóriatartalom átmásolása
	ld	hl,LFF09		; HL= megszakításkiszolgáló második lehetséges belépési pontjának címe
	ld	(PG0ADR(LFDFD +1)),hl	; cím beállítása az LFDFD címen lévõ "JP xxxx" utasítás paraméterébe
	call	PG0ADR(LE644)		; adat betöltése a floppy RAM-ból A reg.-be, megszakítások tiltása
;
	.dw	0DFF2h			; DOSCART változó címe
;
	or	a
	jr	z,LC022			; visszatérés, ha DOSCART = 000h
	jp	PG0ADR(LC08B)		; ugrás a 0.lapon lévõ U3 RAM-ba (megegyezik a ROM következõ tartalmával)

;
;
;	A következõ kódrészletek már az U3 RAM-ba átmásolva futnak a 0. lapon
;
LC08B:	ld	a,0F8h			; U3,U1,U2,EXT/IOMEM lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	a,0FFh
	ld	(0DFF1h),a		; DISK_RAM_OK beállítása a floppy vezérlõ belsõ RAM-jában
	ld	hl,PG0ADR(LC0E8)	; HL= másolandó kódrészlet kezdõcíme
	ld	de,0DDDDh		; DE= célcím a floppy RAM-ban (konstans címérték!!!)
	ld	a,d			; A reg.= 0DDh
	ld	bc,FCOPY_1 - LC0E8	; BC= másolandó hossz
	ldir				; kódrészlet másolása (megszakítás rutin belépési és kilépési kód)
LC0A0:	ld	(de),a			; 256 darab 0DDh bájt elhelyezése a 0DE00h címtõl (!!!)
	inc	de
	djnz	LC0A0			; ismétlés a teljes hosszra
	ld	(de),a			; a 257. bájt elhelyezése a 0DF00h címre (így megszakításkor mindig a 0DDDDh címre ugrik)
	inc	de
	ld	bc,FCOPY_2 - FCOPY_1	; további 100 darab bájt másolása a 0010Bh címrõl a floppy 0DF01h címére
	ldir
	ld	iy,(0DFF5h)		; IY= floppy változók báziscíme
	ld	(02686h),iy		; báziscím mentése az U3 RAM-ba is
	ld	a,018h			; U3,U1,VID,CART lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	hl,0BE80h		; HL a videomemória utolsó 384 bájtjára mutat
	ld	de,0BE81h		; DE a következõ címre
	xor	a
	out	(000h),a		; BORDER feketére állítása
	ld	(hl),a
	ld	bc,0002Fh		; 48 bájt kinullázása a videó memória végén
	ldir
	call	LC8AC			; VT-DOS rendszer HW inicializálása (rutin meghívása a CART-ban)
	ld	a,0B8h			; U3,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	jp	LC0D0			; ugrás a következõ utasításra de a 3. memórialapon
;
LC0D0:	ld	a,0B0h			; U0,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	hl,00000h		; HL az U0 RAM 0. címére mutat
	ld	e,l
	ld	d,h
	inc	de
	ld	bc,03FFFh
	ld	(hl),l
	ldir				; a teljes U0 RAM kinullázása
	ld	a,0FFh
	ld	(00045h),a		; bájt beírása az U0 adott címére
	jp	LE410			; ugrás a folytatásra az U3 RAM megfelelõ címén



;
;
;	A floppy csatoló belsõ RAM-jába átmásolt kódrészletek
;	(35 bájt a 0DDDDh címre + 100 bájt a 0DF01h címre)
;	
;
LC0E8:	push	af			; megszakítás kiszolgáló rutin belépési pontja (0DDDDh címen)
	push	hl
	ld	a,(0DFFFh)		; A reg.= aktuális memórialapozási érték másolata (P_SAVE_COPY)
	ex	af,af'			; érték mentése A'-be
	push	af
	ld	a,0F8h			; U3,U1,U2,EXT/IOMEM lapozás
	out	(002h),a		; memórialapozás beállítása
	jp	PG0ADR(LFF2C)		; ugrás a 0. lapon az U3 RAM-ban lévõ megszakítás-kiszolgáló rutinra


;
LC0F6:	ex	af,af'			; megszakítás kiszolgáló rutin befejezõ kódrészlete (0DDEBh címen)
	ld	(0DFFFh),a		; memórialapozási érték visszaírása a belsõ változóba
	out	(002h),a		; memórialapozás beállítása a porton
	pop	af
	ex	af,af'			; eredeti A' helyreállítása
	pop	hl
	pop	af
	ei
	ret

;
; 	Kitöltõ bájtok (9 db.), az utolsó a 0DDFFh címre kerül
;
	.db	000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h

FCOPY_1	.equ	$

;
;	A következõ 100 bájt a floppy RAM 0DF01h címére másolva
;

;
;
;	FISH funkció végrehajtása U0,U1,U2,EXT/IOMEM lapozással (címe a floppy RAM-ban: 0DF01h)
;	in:   A - FISH funkciókód
;	     BC,DE,IX - FISH funkciónak megfelelõen beállítva
;	out:  A - hibakód
;	     BC,DE,IX - FISH funkciónak megfelelõen beállítva
;
LC10B:	ld	(02688h),sp		; veremmutató mentése az 0. lapon lévõ U3 RAM-ba
	ld	sp,0DDDDh		; új verem létrehozása a IT ugróutasítás alatti floppy RAM területen
	push	af			; A reg. mentése
	ld	a,0F0h			; U0,U1,U2,EXT/IOMEM lapozás
	ld	(0DFFFh),a		; P_SAVE másolatának beállítása
	out	(002h),a		; új memórialapozás beállítása
	pop	af			; A reg. vissza
	call	LC02E			; FISH funkció végrehajtása (fix cím a floppy ROM-ban)
	push	af			; A reg. mentése
	ld	a,0F8h			; U3,U1,U2,EXT/IOMEM lapozás
	ld	(0DFFFh),a		; P_SAVE másolatának beállítása
	out	(002h),a		; új memórialapozás beállítása
	pop	af
	ld	sp,(02688h)		; veremmutató visszaállítása
	ret


;
;	Floppy SW külsõ hibakezelõ függvénye (címe a floppy RAM-ban: 0DF22h)
;	in:   A - 0FFh-> IGNORE válasz ajánlható  000h-> nem ajánlható (bug? - fordítva?)
;	      B - hibakód
;	      C - meghajtó száma, ahol a hiba történt
;	out:  A - választott mûvelet sorszáma (1->Abort  2-> Retry  3->Ignore) 
;
LC12C:	ld	e,a			; E= IGNORE választ engedélyezõ flag
	ld	a,(0DFFFh)		; A reg.= P_SAVE másolata
	ld	d,a			; érték mentése D-be
	ld	a,0F8h			; U3,U1,U2,EXT/IOMEM lapozás
	ld	(0DFFFh),a		; P_SAVE másolatának beállítása
	out	(002h),a		; új memórialapozás beállítása
	ld	(0DF40h),sp		; veremmutató beírása a rutin végén lévõ LD SP,0000h utasítás paraméterébe
	ld	hl,(02688h)		; HL= veremmutató korábbi értéke
	ld	a,h
	or	l
	jr	z,LC144			; ugrás, ha nulla
	ld	sp,hl			; egyébként a veremmmutató átállítása
LC144:	push	de			; eredeti P_SAVE másolat a verembe
	call	PG0ADR(LE309)		; diszk hiba kiírása a képernyõre és felhasználói beavatkozás megvárása
	pop	af			; A reg.= eredeti P_SAVE másolat
	ld	sp,00000h		; veremmutató helyreállítása
	ld	(0DFFFh),a		; P_SAVE másolat helyreállítása
	out	(002h),a		; memórialapozás helyreállítása
	ld	a,e			; A reg.= választott hibakezelés
	ret


;
;
;	Belépési rutin a felhasználói programból hívott FISH és DISKIO funkciók végrehajtásához
;	(címe a floppy RAM-ban: 0DF49h)
;	in:   A - felhasználói memórialapozás
;	     CY - CY=0 -> FISH funkció  CY=1 -> DISKIO funkció
;	out:  A - felhasználói memórialapozás
;
LC153:	ld	(0DFFFh),a		; P_SAVE másolat mentése
	ld	a,0DEh
	ld	i,a			; megszakításvektor beállítása 0DExx -re (floppy RAM)
	ei
	pop	hl
	pop	af
	call	nc,LC02E		; ha CY=0, akkor FISH funkció végrehajtása
	call	c,LC031			; ha CY=1, akkor a DISKIO hívása
	push	af			; hibakód mentése
	di
	ld	a,0FEh
	ld	i,a			; megszakításvektor beállítása 0FExx -re (U3 RAM)
	ld	a,(0003Bh)		; A reg.= felhasználói memórialapozás
	jp	000Bh			; vissza a 0. lapon lévõ U0 RAM-ba

FCOPY_2	.equ	$

;
; ----------------- eddig másolódik a floppy RAM-ba -----------------
;


;
;
;	UPM I/O funkciók
;
;	megj.: mindig a cartridge ROM-ban futnak, függetlenül attól, hogy
;	       induláskor ez a ROM terület is bemásolódik az U3 RAM-ba
;

;
;
;	UPM konzol output funkció végrehajtása (CONOUT)
;
LC16F:	ex	af,af'			; másodlagos regiszterek mentése
	push	af
	exx
	push	bc
	push	de
	push	hl
	push	ix
	exx
	xor	a
	ld	(0BE8Bh),a		; konzol output állapot: 0 -> folyamatban
	ld	hl,(0BE88h)		; HL= aktuális konzolkimenetet kezelõ rutin címe (állapotgép az ESC szekvenciákhoz)
	call	LC1E7			; HL-ben adott funkció meghívása (egy "JP (HL)" utasítás)
	ld	hl,0BE8Ch
	ld	(hl),002h		; a karakter kiírása után a kurzor átváltásának kezdeti idõzítése (?)
	dec	hl
	dec	(hl)			; konzol output állapot: 0FFh -> kész
	pop	ix			; elmentett regiszterek helyreállítása
	pop	hl
	pop	de
	pop	bc
	exx
	pop	af
	ex	af,af'
	xor	a
	ei				; megszakítások engedélyezése
	ret


;
;
;	Vezérlõ karakterek megjelenítése a képernyõ kimeneten (belépés az ESC szekvenciába)
;	in:  C - karakterkód
;	out: -
;
LC194:	call	LC438			; kurzor megjelenítése
	ld	a,c
	ld	hl,LC493		; HL= speciális karakterek táblázatcíme
	ld	bc,00021h		; 33 karaktert ellenõriz
	cpir
	jr	nz,LC1E0		; ugrás, ha nem találta meg
	ld	a,c
	ld	(0BE85h),a		; talált táblázat-pozíció mentése
	add	hl,bc			; HL a speciális karakterek táblázata 
	add	hl,bc			; utáni táblázat megfelelõ elemére mutat
	ld	a,(hl)			; a speciális karakterhez tartozó érték kiolvasása
	or	a
	jr	z,LC1CE			; ugrás, ha kiolvasott érték nulla
	ld	(0BE87h),a		; kiolvasott érték tárolása /'i'->1,'d'->2,'u'->2,'y'->1,'x'->1,'Y'->2/
	ld	hl,LC1B4		; új konzol output rutin címe HL-be
	jr	LC1E3			; ugrás a cím letárolására, majd visszatérés a hívóhoz


;
;
;	Konzol output rutin (állapot az ESC szekvencia 1. paramétere után)
;	in:  C - karakterkód
;	out: -
;
LC1B4:	call	LC438			; kurzor megjelenítése
	ld	hl,0BE87h		; HL= paraméter számláló címe
	dec	(hl)			; számláló csökkentése
	jr	z,LC1CE			; ugrás, ha csak egy paraméter kell
	ld	a,c			; karakterkód A reg.-be
	ld	(0BE86h),a		; karakterkód mentése
	ld	hl,LC1C6		; új konzol output rutin címe HL-be
	jr	LC1E3			; ugrás a cím letárolására, majd visszatérés a hívóhoz


;
;
;	Konzol output rutin (állapot az ESC szekvencia 2. paramétere után)
;	in:  C - karakterkód
;	out: -
;
LC1C6:	call	LC438			; kurzor megjelenítése
	ld	b,c			; 2. paraméter B-be
	ld	a,(0BE86h)
	ld	c,a			; 1. paraméter C-be
LC1CE:	ld	a,(0BE85h)		; A reg.= vezérlõ karakter helye (33-sorszám) a táblázatban
	add	a,a
	ld	e,a			; DE= vezérlõ karakter táblázatcíme * 2
	xor	a
	ld	d,a
	ld	hl,LC4D5		; HL= rutincím táblázat kezdõcíme
	add	hl,de			; HL= a 16 bites elem címe a táblázatban
	ld	e,(hl)			; rutincím beolvasása DE-be a táblázatból
	inc	hl
	ld	d,(hl)
	ex	de,hl			; rutin címe HL-be
	call	LC1E7			; rutin meghívása egy JP (HL) utasításon keresztül
LC1E0:	ld	hl,LC1EE		; default konzol output rutin címe HL-be
LC1E3:	ld	(0BE88h),hl		; rutin címének letárolása
	ret
;
LC1E7:	jp	(hl)
;


;
;
;	ESC szekvencia végrehajtása
;	in:  -
;	out: -
;
LC1E8:	pop	hl			; visszatérési cím kivétele a verembõl
	ld	hl,LC194		; új konzol output rutin címe HL-be
	jr	LC1E3			; ugrás a cím letárolására, majd visszatérés a hívót meghívóhoz


;
;
;	Alapértelmezett konzol kimeneti rutin a képernyõre
;	in:  C - karakterkód
;	out:   -
;
LC1EE:	ld	a,c
	cp	07Fh
	jr	z,LC194			; ugrás, ha balra esõ karakter kiejtése (DEL) kód
	cp	020h
	jr	c,LC194			; ugrás, ha bármilyen más vezérlõ karakter kódja

;
;
;	Karakter kiírása a kurzor jobbra léptetésével
;	in:  C - karakterkód
;	out:   -
;	
LC1F7:	call	LC3BA			; karakter kiírása a képernyõre
	xor	a
	ld	(0BE8Eh),a
	ld	a,(0BE83h)		; karakteres X koordináta növelése
	inc	a
	cp	040h			; X koordináta > 63 ?
	jp	nc,LC235		; ha igen, ugrás képernyõ pozíció következõ sor elejére állítására, majd visszatérés
	ld	(0BE83h),a		; megnövelt X koordináta mentése
	exx
	ld	hl,(0BE80h)		; HL= az aktuális karakterhez tartozó videómemória cím
	inc	hl			; cím növelése eggyel
LC20Fh:	ld	(0BE80h),hl		; videómemória cím tárolása
	ret


;
;
;	Teljes képernyõ törlése
;
LC213:	call	LC22F			; a 0. képernyõsorra áll

;
;
;	Az aktuális karaktertõl jobbra és lefelé az összes karakter törlése
;
LC216:	call	LC242			; sor hátralévõ karaktereinek törlése
	ld	bc,(0BE82h)		; C= aktuális sor száma
	ld	a,017h			; A reg.= 23 (legnagyobb sor száma)
	sub	c			; A reg.= hátralévõ sorok száma
	ret	z			; visszatérés, ha a képernyõ alján van
	ld	b,a			; B= hátralévõ sorok száma
	ld	a,c			; A reg.= aktuális sor
	inc	a			; következõ sor száma
	call	LC28B			; A reg.-ben adott sor számából videómemória cím kiszámítása
	ld	a,b			; A reg.= hátralévõ sorok száma
LC228:	call	LC26C			; egy teljes karaktersor törlése
	dec	a			; bug? - ide kell még egy 'INC HL' is, a csúszás miatt a képernyõ utolsó 22 bájtját nem törli
	jr	nz,LC228		; ismétlés az összes hátralévõ sorra
	ret


;
;
;	Az aktuális képernyõ-pozíció nullázása (bal felsõ sarok, X= 0  Y= 0)
;	in:  -
;	out: -
;
LC22F:	xor	a
	ld	(0BE82h),a		; Y koordináta = 0
	jr	LC280			; ugrás az X koordináta 0-ra állítására


;
;
;	Képernyõ pozíció következõ sor elejére állítása
;	in:  -
;	out: -
;
LC235:	call	LC280			; az aktuális sor elejére áll
LC238:	call	LC34E			; karakteres Y koordináta növelése eggyel
	ret	c			; visszatérés, ha a képernyõre esik az új koordináta
	ld	bc,01700h		; B= alsó sor (23)  C= felsõ sor (0)
	jp	LC29F			; ugrás a karakteres képernyõ felfele mozgatására (scrollozás), majd visszatérés


;
;
;	Aktuális karaktersor hátralévõ karaktereinek letörlése a képernyõrõl
;
LC242:	ld	hl,(0BE80h)		; HL= aktuális karakterpozíció a videómemóriában
	ld	a,03Fh
	sub	l
	and	03Fh			; A reg.= a sorban hátralévõ karakterek száma -1
	inc	a
	ld	de,00040h		; DE= egy képernyõsor hossza (64 bájt)
	ld	b,00Ah			; B = egy karakter magassága (10 TV sor)
LC250:	push	hl
	exx
	pop	hl			; HL'= aktuális pozíció a videómemóriában
	ld	e,l
	ld	d,h
	inc	de			; DE'= HL' + 1
	ld	c,a
	ld	b,000h			; BC'= a sorban hátralévõ karakterek száma
	ld	(hl),b			; elsõ karakter kinullázása
	dec	c
	jr	z,LC25F			; ugrás, ha csak 1 karakter volt
	ldir				; maradék karakterbájtok kinullázása
LC25F:	exx
	add	hl,de			; HL a karaktersor következõ TV sorára mutat
	djnz	LC250			; ismétlés az összes TV sorra
	ret


;
;
;	Az aktuális sor törlése
;	in:  -
;	out: -
;
LC264:	ld	a,(0BE82h)		; A reg.= Y koordináta
	ld	b,a			; B= Y koordináta

;
;
;	Adott sor törlése
;	in:   B - sor száma
;	out:  -
;
LC268:	ld	a,b			; sor száma A reg.-be
	call	LC28B			; A reg.-ben adott sor számából videómemória cím kiszámítása

;
;
;	Egy teljes karaktersor törlése
;	in:  HL - a karaktersor kezdõ videómemória beli címe
;	out: -
;
LC26C:	ld	e,l			; videómemória cím DE-be is
	ld	d,h
	inc	de			; cím növelése
	ld	(hl),000h		; elsõ bájt nullázása
	ld	bc,0027Fh		; BC= 639 (10 * 64 bájt -1)
	ldir				; karaktersor törlése
	ret


;
;
;	Az aktuális sor kiejtése az alatta lévõk felfelé mozgatásával, kurzor a sor elejére áll
;
LC277:	ld	bc,(0BE82h)		; B= X koordináta  C= Y koordináta (felsõ sor)
	ld	b,017h			; B= 23 (alsó sor)
	call	LC29F			; karakteres képernyõ mozgatása felfelé (scrollozás)

;
;
;	Aktuális sor elejére állás (X koordináta = 0)
;
LC280:	xor	a
	ld	(0BE83h),a
	ld	hl,LC20Fh		; HL= a rutin új visszatérési címe
	push	hl			; új visszatérési cím  a verembe
	ld	a,(0BE82h)		; A reg.= aktuális sor száma

;
;
;	A reg.-ben adott sor számából videómemória cím kiszámítása
;	in:   A - képernyõ sor száma
;	out:  A - u.a. mint H értéke, de a 7. bit = 0
;	     HL - a sor videómemóriabeli címe
;	     BC - megõrzõdik
;
LC28B:	add	a,a			; A reg. szorzása 10-el
	ld	d,a
	add	a,a
	add	a,a
	add	a,d			; A reg. = 10 * A reg.
	ld	l,000h
	rra				; A:L = 256 * 10 * A reg.
	rr	l			; A:L = 256 * 10 * A reg. / 4
	rra
	rr	l
	ld	h,a			; HL= 640 * A reg.
	set	7,h			; H legfelsõ bitjének beállítása (08000h offszet)
	ret


;
;
;	Képernyõ felfelé görgetése 1 sorral (scrollozás felfelé)
;	in:   B - 2. paraméter ( alsó sor Y koordinátája, ahol az üres sor keletkezik)
;	      C - 1. paraméter (felsõ sor Y koordinátája, ami "kilép")
;	out:  -
;
LC29C:	call	LC42C			; paraméterek értékének vizsgálata és módosítása


;
;
;	Karakteres képernyõ mozgatása felfelé (scrollozás)
;	in:   B - legalsó sor száma, amit még mozgatni kell felfelé
;	      C - legfelsõ sor száma, ami törlõdik
;	out: -
;
LC29F:	ld	a,b			; A reg.= legalsó sor száma
	sub	c
	ret	c			; visszatérés, ha a legfelsõ sor száma nagyobb a legalsó sornál
	jp	z,LC268			; ugrás a B-ben adott sor törlésére, ha a felsõ sor megegyezik az alsó sorral, majd visszatérés
	call	LC28B			; A reg.-ben lévõ sortávolságból a mozgatandó memóriaterület kiszámítása
	ld	b,a			; BC= 640 * sortávolság
	ld	a,c			; A= cél sor száma
	ld	c,l
	call	LC28B			; A reg.-ben adott sor számából videómemória cím kiszámítása
	ex	de,hl			; DE= cél videómemória cím
	ld	hl,00280h		; HL= 640
	add	hl,de			; HL= DE + 640
	ldir				; sorok mozgatása felfelé
	ex	de,hl			; HL= utolsó sor videómemórabeli címe
	jp	LC26C			; ugrás a HL-ben adott teljes karaktersor törlésére, majd visszatérés


;
;
;	Kurzor mozgatása egy sorral feljebb, és képernyõ scrollozása lefelé, ha szükséges
;	in:  -
;	out: -
;
LC2B9:	call	LC34F			; karakteres Y koordináta csökkentése eggyel
	ret	c			; visszatérés, ha a képernyõ tartományon belül maradt az új pozíció
	scf				; CY=1 -> átlépi a következõ CALL NC,xxxx utasítást


;
;
;	Egy üres sor beszúrása az aktuális Y koordinátánál a képernyõ lefelé görgetésével
;	in:  -
;	out: -
;
LC2BE:	call	nc,LC280		; ha CY=0, akkor az aktuális sor elejére áll (X koordináta = 0)
	ld	bc,(0BE82h)		; B= X koordináta  C= Y koordináta
	ld	b,017h			; B= 23
	scf				; CY=1 -> átlépi a következõ CALL NC,xxxx utasítást


;
;
;	Képernyõ lefele görgetése 1 sorral (scrollozás lefelé)
;	in:   B - 2. paraméter ( alsó sor Y koordinátája, ami "kilép")
;	      C - 1. paraméter (felsõ sor Y koordinátája, ahol az üres sor keletkezik)
;	     CY - CY= 0 -> paraméterek vizsgálata és módosítása
;	out:  -
;
LC2C8:	call	nc,LC42C		; ha CY=0, akkor a paraméterek értékének vizsgálata és módosítása
	ld	a,b			; A reg.= alsó sor Y koordinátája
	ld	b,c			; B és C tartalmának felcserélése
	ld	c,a
	sub	b			; A reg.= sorok közti távolság
	ret	c			; visszatérés, ha a felsõ Y koordináta nagyobb az alsó Y koordinátánál
	jp	z,LC268			; ugrás a B-ben adott sor törlésére, ha a felsõ sor megegyezik az alsó sorral, majd visszatérés
	call	LC28B			; A reg.-ben adott sor számából videómemória cím kiszámítása
	ld	b,a			; videómemória beli offszet cím mentése BC-be (másolandó bájtok száma)
	ld	a,c			; A reg.= alsó sor Y koordinátája
	ld	c,l
	inc	a			; A reg.= alsó sor utáni következõ sor száma
	call	LC28B			; A reg.-ben adott sor számából videómemória cím kiszámítása
	dec	hl			; HL az alsó sor utolsó bájtjára mutat
	ex	de,hl			; videómemória cím DE-be
	ld	hl,0FD80h		; HL= -640
	add	hl,de			; HL az alsó sor elõtti sor utolsó bájtjára mutat
	lddr				; sorok másolása (görgetés lefelé)
	inc	hl			; HL a felsõ sor bal felsõ bájtjára mutat
	jp	LC26C			; ugrás a teljes karaktersor törlésére, majd visszatérés


;
;
;	Vezérlõ szekvencia feldolgozása: ESC + 'x'
;	in:  C - paraméter karakter: C='4' -> 10 soros kurzor   C='5'-> kurzor kikapcsolása
;	out: -
;
LC2E9:	ld	a,c			; A reg.= paraméter karakter
	cp	034h
	jr	z,LC300			; ugrás, ha a karakter '4'
	cp	035h
	ret	nz			; visszatérés, ha a karakter nem '5'
	.db	03Eh			; a következõ bájttal: 'LD A,0AFH' (elfedi 'XOR A'-t)
LC2F2:	xor	a
	ld	(0BE8Ah),a		; kurzor állapotának beállítása (be/ki)
	ret


;
;
;	Vezérlõ szekvencia feldolgozása: ESC + 'y'
;	in:  C - paraméter karakter: C='4' -> 2 soros kurzor   C='5'-> kurzor bekapcsolása
;	out: -
;
LC2F7:	ld	a,c			; A reg.= paraméter karakter
	cp	035h
	jr	z,LC2F2			; ugrás, ha a karakter '5'
	cp	034h
	ret	nz			; visszatérés, ha a karakter nem '4'
	.db	03Eh			; a következõ bájttal: 'LD A,0AFH' (elfedi 'XOR A'-t)
LC300:	xor	a
	ld	(0BE84h),a		; kurzor típusának beállítása
	ret


;
;
;	Karakter megjelenítési mód beállítása (normál/inverz)
;	in:  C - paraméter (C=0 -> normál  C<>0 -> inverz)
;	out: -
;
LC305:	ld	a,c			; A reg.= paraméter
	add	a,0FFh
	sbc	a,a			; A reg.= 000h vagy 0FFh
	ld	(0BE8Fh),a		; karakter megjelenítési mód beállítása
	ret


;
;
;	Csökkenõ amplitudójú fix hang megszólaltatása (BEEP)
;	in:  -
;	out: -
;
LC30D:	di				; megszak. tiltása
	ld	a,000h
	out	(004h),a		; PITCH alsó 8 bit beállítása
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0DFFDh			; Port 5 másolata
;
	and	0C0h
	or	01Fh			; hang jel engedélyezése és PITCH felsõ 4 bit = 00Fh
	out	(005h),a		; port 5 beállítása
	ld	bc,00F3Ch		; B= ismétlések száma (15)  C= hang kezdõ amplitudója
LC320:	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0DFFCh			; Port 6 másolata
;
	and	0C3h			; hang amplitudó kimaszkolása
	or	c			; amplitudó beállítása a maximális értékre
	out	(006h),a		; port 6 beállítása
	ld	de,007D0h		; DE= várakozási ciklus hossza
LC32D:	dec	de
	ld	a,d
	or	e
	jr	nz,LC32D		; várakozás a megadott ideig
	dec	a			; A reg.= 0FFh
	call	PG0ADR(LE652)		; adatbájt beállítása a floppy RAM-ban, megszakítások tiltása
;
	.dw	0D015h			; SER_OK változó
;
	ld	a,c			; A reg.= hang amplitudó
	sub	004h			; amplitudó csökkentése
	ld	c,a			; csökkentett érték vissza C-be
	djnz	LC320			; ismétlés 15-ször
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0DFFCh			; Port 6 másolata
;
	out	(006h),a		; port 6 visszaállítása az eredeti értékre
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0DFFDh			; Port 5 másolata
;
	out	(005h),a		; port 5 visszaállítása az eredeti értékre
	ei				; megszak. engedélyezése
	ret


;
;
;	Karakteres Y koordináta növelése eggyel
;	in:  -
;	out: CY - CY= 0 -> képernyõn kívülre esne az új koordináta
;	          CY= 1 -> a koordináta frissítve lett
;
LC34E:	.db	0F6h			; CY= 0 (0F6h a következõ bájttal: 'OR 037h' (elfedi 'SCF'-t))
;
;
;	Karakteres Y koordináta csökkentése eggyel
;	in:  -
;	out: CY - CY= 0 -> képernyõn kívülre esne az új koordináta
;	          CY= 1 -> a koordináta frissítve lett
;
LC34F:	scf				; CY= 1
	sbc	hl,hl			; HL= 0000h (ha CY=0 volt) vagy 0FFFFh (ha CY=1 volt)
	set	0,l			; HL= 0001h (ha CY=0 volt) vagy 0FFFFh (ha CY=1 volt)
	jr	LC35E


;
;
;	Karakteres X koordináta növelése eggyel
;	in:  -
;	out: CY - CY= 0 -> képernyõn kívülre esne az új koordináta
;	          CY= 1 -> a koordináta frissítve lett
;
LC356:	.db	0F6h			; CY= 0 (0F6h a következõ bájttal: 'OR 037h' (elfedi 'SCF'-t))
;
;
;	Karakteres X koordináta csökkentése eggyel
;	in:  -
;	out: CY - CY= 0 -> képernyõn kívülre esne az új koordináta
;	          CY= 1 -> a koordináta frissítve lett
;
LC357:	scf				; CY= 1
	sbc	a,a			; A reg.= 000h (ha CY=0 volt) vagy 0FFh (ha CY=1 volt)
	or	001h			; A reg.= 001h (ha CY=0 volt) vagy 0FFh (ha CY=1 volt)
	ld	h,a			; HL= 00100h vagy 0FF00h
	ld	l,000h

;
;
;	Karakteres képernyõkoordináták frissítése
;	in:   H - X koordináta változása, 001h (X= X+1) vagy 0FFh (X= X-1)
;	      L - Y koordináta változása, +127...-128
;	out: CY - CY= 0 -> képernyõn kívülre esne az új koordináta
;	          CY= 1 -> a koordináták frissítve lettek
;
LC35E:	ld	e,l			; HL értékének mentése DE-be
	ld	d,h
	ld	bc,(0BE82h)		; B= X koordináta  C= Y koordináta a karakteres képernyõn
	add	hl,bc			; koordináták növelése a HL-ben adott értékekkel
	ld	a,l			; A reg.= új Y koordináta
	cp	018h
	ret	nc			; visszatérés, ha Y > 23
	ld	a,h			; A reg.= új X koordináta
	cp	040h
	ret	nc			; visszatérés, ha X > 63
	ld	(0BE82h),hl		; módosított karakteres koordináta értékek elmentése
	ld	a,e			; A reg.= Y koordináta változása
	or	a
	jr	nz,LC37B		; ugrás, ha az Y koordináta változott
	ld	e,d			; E= X változása
	dec	d
	jr	z,LC38A			; ugrás, ha X koordináta 1-el növekedett (ilyenkor DE= 0001h)
	inc	d
	jr	LC38A			; ha X koordináta 1-el csökkent, akkor DE= 0FFFFh (= -1)
;
LC37B:	add	a,a			; A reg.= 10 * Y koordináta változása
	add	a,a
	add	a,e
	add	a,a
	ld	e,000h
	sra	a			; kapott érték léptetése kétszer jobbra
	rr	e			; kilépõ bitek E-be
	sra	a
	rr	e
	ld	d,a			; DE= 64 * 10 * Y koordináta változása
LC38A:	ld	hl,(0BE80h)		; HL= az aktuális karakterhez tartozó videómemória cím
	add	hl,de			; videómemória cím növelése a koordináta változásnak megfelelõen
	ld	(0BE80h),hl		; frissített memóriacím mentése
	scf
	ret


;
;
;	Karakteres X koordináta csökkentése eggyel, sor elején az elõzõ sor végére áll
;	in:  -
;	out: CY - CY=0 -> elérte a képernyõ bal felsõ sarkát
;
LC393:	call	LC357			; karakteres X koordináta csökkentése eggyel
	ret	c			; visszatérés, ha a képernyõ tartományon belül maradt
	call	LC34F			; karakteres Y koordináta csökkentése eggyel
	ret	nc			; visszatérés, ha elérte a képernyõ tetejét
	ld	a,03Fh
	ld	(0BE83h),a		; X koordináta beállítása 63-ra (elõzõ sor vége)
	ld	e,a			; DE= eltolási érték X koordinátának megfelelõen
	ld	d,000h
	jr	LC38A			; ugrás az aktuális videómemória cím frissítésére, majd visszatérés


;
;
;	Karakteres X koordináta növelése eggyel, sor végén a következõ sor elejére áll
;	in:  -
;	out: -
;
LC3A5:	call	LC356			; karakteres X koordináta növelése eggyel
	ret	c			; visszatérés, ha a képernyõ tartományon belül maradt
	call	LC34E			; karakteres Y koordináta növelése eggyel
	ret	nc			; visszatérés, ha elérte a képernyõ alját
	jp	LC280			; ugrás az aktuális sor elejére állásra, majd visszatérés


;
;
;	Kurzor balra léptetése és karakter törlése (DEL)
;	in:  -
;	out: -
;
LC3B0:	call	LC393			; karakteres X koordináta csökkentése eggyel, sor elején az elõzõ sor végére áll
	ret	nc			; visszatérés, ha elérte a képernyõ bal felsõ sarkát
	ld	c,020h			; C= SPACE karakter kódja
	ld	e,000h			; E= normál megjelenítés
	jr	LC3BE			; ugrás a karakter kiírására, majd visszatérés


;
;
;	Karakter kiírása a képernyõre
;	in:   C - karakterkód (>020h)
;	out: CY - CY=1
;
LC3BA:	ld	a,(0BE8Fh)		; A reg.= karakter megjelenítési mód
	ld	e,a			; E= karakter megjelenítési mód (000h - normál  0FFh - invertált)
LC3BE:	ld	a,c
	sub	020h			; karakterkód csökkentése (vezérlõ karakter nem lehet)
	cp	080h
	jr	c,LC3C7			; ugrás, ha az eredeti karakterkód kisebb 0A0h-nál
	ld	a,05Fh			; karakter helyettesítése 07Fh-nak megfelelõ kóddal
LC3C7:	ld	c,a			; módosított karakterkód kiterjesztve 16 bitre BC-ben
	ld	b,000h
	ld	h,b			; HL= módosított karakterkód
	ld	l,c
	add	hl,hl			; karakterkód szorzása
	add	hl,hl
	add	hl,bc
	add	hl,hl			; HL= karakterkód * 10
	ld	bc,LC97A		; BC= karaktermintázatok kezdõcíme
	add	hl,bc			; HL= kiírandó karaktermintazat címe
	ld	c,e			; C = invertálási kód
	ld	b,00Ah			; B = 10 karaktersor lesz
	exx
	ld	hl,(0BE80h)		; HL'= az aktuális karakterhez tartozó videómemória cím
	exx
LC3DC:	ld	a,(hl)			; A reg.= karakter aktuális sorának bitmintája
	xor	c			; sor invertálása, ha kell
	exx
	ld	(hl),a			; karakter sorának kiírása a képernyõre
	ld	bc,00040h
	add	hl,bc			; HL' a karakter következõ képernyõsorának címére mutat
	exx
	inc	hl			; HL a karakter következõ sorának bitmintájára mutat
	djnz	LC3DC			; ismétlés az összes sorra
	scf				; CY= 1
	ret


;
;
;	Karakteres X koordináta növelése a TAB mérettel, szóközök kiírásával
;	in:  -
;	out: -
;
LC3EA:	ld	a,(0BE83h)		; A reg.= X koordináta
	ld	c,a			; érték C-be is
	add	a,008h			; koordináta növelése a TAB értékkel (8 karakter)
	and	078h			; lekerekítés a legközelebbi 8-al osztható értékre
	sub	c			; A reg.= tényleges X koordináta növelés értéke
	ld	b,a			; koordináta változás B-be
	ld	c,020h			; C= SPACE karakter
LC3F6:	push	bc
	call	LC1F7			; karakter kiírása a kurzor jobbra léptetésével
	pop	bc
	djnz	LC3F6			; a szükséges számú szóköz kiírása a képernyõre
	ret


;
;
;	Kurzor pozícionálása
;	in:   B - 2. paraméter (oszlop X koordinátája)
;	      C - 1. paraméter (   sor Y koordinátája)
;	out:  -
;
LC3FE:	call	LC423			; vezérlõ karakter utáni paraméterek értékének csökkentése 020h-val
	ld	a,b
	cp	040h			; X koordináta ellenõrzése
	jr	c,LC408			; ugrás, ha kisebb 64-nél
	ld	b,03Fh			; koordináta beállítása 63-ra
LC408:	ld	h,b			; H= limitált X koordináta
	ld	a,c
	cp	018h			; Y koordináta ellenõrzése
	jr	c,LC410			; ugrás, ha kisebb 24-nél
	ld	c,017h			; koordináta beállítása 23-ra
LC410:	ld	l,c			; L= limitált Y koordináta
	ld	(0BE82h),hl		; aktuális karakterpozíció beállítása
	ld	a,l
	call	LC28B			; A reg.-ben adott sor számából videómemória cím kiszámítása
	ld	a,(0BE83h)		; A reg.= X koordináta
	ld	e,a
	ld	d,000h
	add	hl,de			; számított videó memória cím növelése az X koordinátának megfelelõen
	ld	(0BE80h),hl		; memória cím mentése
	ret


;
;
;	Vezérlõ karakter utáni paraméterek értékének csökkentése 020h-val
;	in:   B - 2. paraméter
;	      C - 1. paraméter
;	out:  B - 2. paraméter - 32
;	      C - 1. paraméter - 32
;
LC423:	ld	a,b			; A reg.= 1. paraméter a vezérlõ karakter után
	sub	020h
	ld	b,a			; 32-vel csökkentett paraméterérték vissza B-be
	ld	a,c			; A reg.= 2. paraméter a vezérlõ karakter után
	sub	020h
	ld	c,a			; 32-vel csökkentett paraméterérték vissza C-be
	ret


;
;
;	Vezérlõ karakter utáni paraméterek vizsgálata (Y koordináta adatok képernyõ görgetéshez),
;	csak akkor tér vissza a hívóhoz, ha 1. paraméter < 038h és 2. paraméter < vagy = 1. paraméter
;	in:   B - 2. paraméter
;	      C - 1. paraméter
;	out:  B - 2. paraméter - 32
;	      C - 1. paraméter - 32
;
LC42C:	call	LC423			; vezérlõ karakter utáni paraméterek értékének csökkentése 020h-val
	ld	a,b
	cp	c			; módosított paraméterek összehasonlítása
	jr	c,LC436			; ugrás, ha 2. paraméter > 1. paraméter
	cp	018h
	ret	c			; visszatérés a hívóhoz, ha 1. paraméter < 018h (eredetileg 038h)
LC436:	pop	hl			; egyébként a hívó visszatérési címének eltávolítása a verembõl
	ret				; visszatérés a hívót meghívó rutinhoz


;
;
;	Kurzor megjelenítése
;	in:   -
;	out:  BC - megõrzõdik
;
LC438:	ld	a,(0BE8Eh)		; kurzor fázisának ellenõrzése
	or	a
	ret	z			; visszatérés, ha nem látszik (?)
LC43D:	push	bc
	ld	hl,0BE8Eh		; ? kurzor fázisa
	ld	a,(hl)
	cpl
	ld	(hl),a
	ld	hl,(0BE80h)		; HL= az aktuális karakterhez tartozó videómemória cím
	ld	de,00040h		; DE= 64
	ld	bc,00A03h		; B = teljes karakter magassága (10)  C= kurzor magassága+1 (3)
	ld	a,(0BE84h)		; A reg.= kurzor típusa
	or	a
	jr	nz,LC455		; ugrás, ha csak 2 soros a kurzor
	ld	c,00Bh			; egyébként: C= 11
LC455:	ld	a,b
	cp	c
	jr	nc,LC45C		; ugrás, ha a karakter aktuális sora még nem esik bele a kurzor tartományába
	ld	a,(hl)			; egyébként a képernyõtartalom invertálása
	cpl
	ld	(hl),a
LC45C:	add	hl,de			; HL= HL + 64
	djnz	LC455			; ismétlés a karakter összes sorára
	pop	bc
	ret


;
;
;	Megszakítás-kiszolgálóból hívott rutin
;	(kurzor frissítése)
;
LC461:	ld	hl,0BE8Ah		; kurzor állapot változó címe
	ld	a,(hl)			; A reg.= kurzor állapot ( 0-> bekapcsolva  nem 0 -> kikapcsolva)
	or	a
	ret	nz			; visszatérés, ha a kurzor ki van kapcsolva
	inc	hl
	or	(hl)			; konzol output állapot (?) vizsgálata
	ret	z			; visszatérés, ha karakter kirajzolás van folyamatban
	inc	hl
	and	(hl)			; konzol output utáni kurzor idõzítõ vizsgálata (elõtte A reg.-ben 0FFh volt)
	jr	z,LC472			; ugrás, ha már lejárt az idõzítõ
	dec	(hl)			; idõzítõ csökkentése
	ret	nz			; visszatérés, ha még nem nulla
	inc	hl
;
	.db	0C2h			; a következõ két bájttal: JP NZ,03523h (elfedi INC HL-t és DEC (HL)-t)
;
LC472:	inc	hl
	dec	(hl)			; normál kurzor idõzítõ csökkentése
	ret	nz			; visszatérés, ha még nem nulla
	ld	(hl),00Ah		; normál idõzítõ alapértékének beállítása
	jr	LC43D			; ugrás az aktuális kurzorfázis megjelenítésére, majd visszatérés


;
;
;	Képernyõ inicializálása
;
LC479:	xor	a
	ld	(0BE84h),a		; kurzor típusa: 10 sor magas
	ld	hl,LC1EE
	ld	(0BE88h),hl		; aktuális konzol output rutin címe
	call	LC213			; a teljes képernyõ letörlése
	ld	hl,0BE8Ch
	ld	(hl),001h		; kurzor idõzítés közvetlenül a konzol output végrehajtása után
	dec	hl
	ld	(hl),0FFh		; konzol output állapot: kész
	xor	a
	ld	(0BE8Ah),a		; kurzor állapot: 0-> bekapcsolva
	ret


;
;
;	Vezérlõ karakterek kódjai (33 bájt) (ld. pdf. 100. oldal)
;
LC493:
	.db	01Bh, 019h, 00Ah, 00Dh, 00Ch, 007h, 008h, 07Fh, 009h, 00Bh, 01Ch
	.db	01Dh, 01Eh, 01Fh, 06Ah, 045h, 04Bh, 04Ah, 06Ch, 04Ch, 04Dh, 059h
	.db	041h, 042h, 043h, 044h, 048h, 078h, 079h, 075h, 064h, 049h, 069h

;
;
;	Vezérlõ karakterek utáni "paraméter karakterek" száma
;	az elsõ táblázathoz képest fordított sorrendben (33 bájt)
;
	.db	001h, 000h, 002h, 002h, 001h, 001h, 000h, 000h, 000h, 000h, 000h
	.db	002h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h
	.db	000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h

;
;
;	Vezérlõ karakterekhez tartozó végrehajtandó rutinok címei
;	az elsõ táblázathoz képest fordított sorrendben (33 x 2 bájt)
;
LC4D5:
	.dw	LC305			; 'i'  - karakter megjelenítési mód beállítása (normál/inverz)
	.dw	LC2B9			; 'I'  - kurzor mozgatása egy sorral feljebb, és képernyõ scroll-ozása, ha szükséges
	.dw	LC2C8			; 'd'  - képernyõ lefelé görgetése 1 sorral, a felsõ és alsó sor a paraméterekben megadva
	.dw	LC29C			; 'u'  - képernyõ felfelé görgetése 1 sorral, a felsõ és alsó sor a paraméterekben megadva
	.dw	LC2F7			; 'y'  -  2 soros kurzor (1. paraméter = '4') vagy kurzor bekapcsolása (1. paraméter = '5')
	.dw	LC2E9			; 'x'  - 10 soros kurzor (1. paraméter = '4') vagy kurzor kikapcsolása (1. paraméter = '5')
	.dw	LC22F			; 'H'  - kurzor a képernyõ bal felsõ sarokba állítása (u.a. mint 00Bh)
	.dw	LC357			; 'D'  - karakteres X koordináta csökkentése eggyel
	.dw	LC356			; 'C'  - karakteres X koordináta növelése eggyel
	.dw	LC34E			; 'B'  - karakteres Y koordináta növelése eggyel    (u.a. mint 01Fh)
	.dw	LC34F			; 'A'  - karakteres Y koordináta csökkentése eggyel (u.a. mint 01Eh)
	.dw	LC3FE			; 'Y'  - kurzor pozícionálása
	.dw	LC277			; 'M'  - az aktuális sor kiejtése az alatta lévõk felfelé mozgatásával, kurzor a sor elejére áll
	.dw	LC2BE			; 'L'  - egy üres sor beszúrása az aktuális Y koordinátánál a képernyõ lefelé görgetésével
	.dw	LC264			; 'l'  - az aktuális sor törlése
	.dw	LC216			; 'J'  - az aktuális karaktertõl jobbra és lefelé az összes karakter törlése
	.dw	LC242			; 'K'  - az aktuális karaktersor hátralévõ karaktereinek törlése (u.a. mint 019h)
	.dw	LC213			; 'E'  - teljes képernyõ törlése
	.dw	LC213			; 'j'  - teljes képernyõ törlése
	.dw	LC34E			; 01Fh - karakteres Y koordináta növelése eggyel
	.dw	LC34F			; 01Eh - karakteres Y koordináta csökkentése eggyel
	.dw	LC393			; 01Dh - karakteres X koordináta csökkentése eggyel, sor elején az elõzõ sor végére áll
	.dw	LC3A5			; 01Ch - karakteres X koordináta növelése eggyel, sor végén a következõ sor elejére áll
	.dw	LC22F			; 00Bh - kurzor a képernyõ bal felsõ sarokba állítása
	.dw	LC3EA			; 009h - TAB a következõ 8-al osztható X koordinátáig, szóközök kiírásával
	.dw	LC3B0			; 07Fh - kurzor balra léptetése és karakter törlése (DEL)
	.dw	LC393			; 008h - karakteres X koordináta csökkentése eggyel, sor elején az elõzõ sor végére áll
	.dw	LC30D			; 007h - csökkenõ amplitudójú fix hang megszólaltatása (BEEP)
	.dw	LC213			; 00Ch - teljes képernyõ törlése
	.dw	LC280			; 00Dh - kurzor a sor elejére
	.dw	LC238			; 00Ah - kurzor a következõ sorra (soremelés), a képernyõ alján scrollozás
	.dw	LC242			; 019h - az aktuális karaktersor hátralévõ karaktereinek törlése
	.dw	LC1E8			; 01Bh - ESC  (kilépés)



;
;
;	UPM konzol input funkció végrehajtása (CONIN)
;	in:   A - A= 0 -> várakozás egy billentyû lenyomására
;	          A<>0 -> csak jelzi, hogy van-e lenyomott billentyû
;	out:  A - A = 000h
;	      C - beolvasott karakter kódja v. billentyûzet állapot
;
LC517:	or	a
	jr	z,LC520
	ld	bc,(0BE90h)
	xor	a
	ret
;
LC520:	ld	hl,0BE90h		; HL= érvényes karaktert jelzõ flag címe
LC523:	ld	a,(hl)			; flag ellenõrzése
	or	a
	jr	z,LC523			; várakozás, amíg nem érkezik érvényes karakter
	ld	a,(0BE94h)
	ld	c,a			; beolvasott karakter kódja C-be
	xor	a
	ld	(hl),a			; karakter feldolgozottságának jelzése
	ret


;
;
;	Billentyûzet idõzítési paramétereinek alaphelyzetbe állítása
;	in: -
;	out:  A - 000h
;
LC52E:	ld	a,01Eh
	call	PG0ADR(LE652)		; adatbájt beállítása a floppy RAM-ban, megszakítások tiltása
;
	.dw	0D01Bh			; DLY_KEY
;
	ld	a,003h
	call	PG0ADR(LE652)		; adatbájt beállítása a floppy RAM-ban, megszakítások tiltása
;
	.dw	0D019h			; RATE_KEY
;
	xor	a
	ret


;
;
;	Megszakítás-kiszolgáló CART-ban futó része
;
LC53E:	call	LC461			; kurzor frissítése
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0D01Ah			; LOCK_KEY
;
	and	00Bh			; használt jelzõbitek megtartása
	ld	b,a			; bitek B-be is
	neg				; A= 0-A
	and	b			; billentyûzet lock prioritás szerint átkódolva: nagybetû > SHIFT > ALT
	call	PG0ADR(LE652)		; adatbájt beállítása a floppy RAM-ban, megszakítások tiltása
;
	.dw	0D01Ah			; LOCK_KEY (módosítva)
;
	call	LC69D			; billentyûzet mátrix beolvasása és tárolása
	ld	hl,0BE92h		; HL= LOCK flag változó címe
	bit	5,(iy+006h)		; billentyûzet 6. sor 5. bitjének vizsgálata (LOCK)
	jr	z,LC56C			; ugrás, ha nincs lenyomva
	ld	a,(hl)
	or	a
	ret	nz			; visszatérés, ha a LOCK már korábban is le volt nyomva
	dec	(hl)			; LOCK flag = 0FFh
	ld	a,001h			; A reg.= 001h -> CTRL lenyomása CAPS LOCK kódot fog visszaadni
	call	LC688			; váltóbillentyûk (CTRL/SHIFT/ALT) állapotának lekérdezése
	call	PG0ADR(LE652)		; adatbájt beállítása a floppy RAM-ban, megszakítások tiltása
;
	.dw	0D01Ah			; LOCK_KEY (a beolvasott váltóbillentyû állapottal frissítve)
;
	ret	nz			; visszatérés, ha volt váltóbillentyû lenyomva
LC56C:	ld	(hl),b			; LOCK flag változó nullázása (B = 000h volt)
	ld	a,004h			; CTRL lenyomási kódja 004h lesz
	call	LC688			; váltóbillentyûk (CTRL/SHIFT/ALT) állapotának lekérdezése
	ld	(0BE93h),a		; állapot tárolása
LC575:	call	LC5E0			; lenyomott gomb (ASCII) kódjának kikeresése
	inc	e
	jr	z,LC58D			; ugrás, ha E=0FFh volt
	ld	a,c
	ld	(0BE94h),a		; lenyomott billentyû kódjának tárolása
	ld	a,0FFh
	ld	(0BE90h),a		; érvényes kód jelzése
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0D01Bh			; DLY_KEY
;
	ld	(0BE95h),a		; billentyû-ismétlés kezdet idõzítésének beállítása
	ret
;
LC58D:	ld	hl,0BE95h		; HL= billentyû-ismétlés kezdetének idõzítõje (DLY_KEY)
	call	LC5D9			; idõzítõ értékének csökkentése
	inc	hl			; HL= billentyû-ismétlés periódus idõzítõje (RATE_KEY)
	call	nc,LC5D9		; idõzítõ csökkentése, kivéve, ha a DLY_KEY idõzítõ éppen lejárt
	ret	nc			; visszatérés, ha még nem járt le egyik idõzítõ sem
	ld	a,(0BE99h)
	ld	c,a			; C = a legutóbb feldolgozott billentyû mátrixsora (a megfelelõ bit 1)
	ld	de,(0BE97h)		; DE= a billentyûhöz tartozó mátrixsor címe
	ld	hl,0BEADh		; HL= az utolsó mátrixsor címe
	sbc	hl,de			; HL= HL-DE -1 (CY=1 volt)
	ex	de,hl
	jr	z,LC5B2			; ugrás, ha az utolsó elõtti sor (jobb oldali joystick)
	or	a			; most CY=0
	ex	de,hl			; DE= az utoljára lenyomott billentyûhöz tartozó mátrixsor címe
	ld	hl,0BEADh
	sbc	hl,de			; HL= HL-DE
	ex	de,hl
	jr	nz,LC5BB		; ugrás, ha nem az utolsó sor (nem a bal oldali joystick)
LC5B2:	ld	d,066h
	and	d			; DOWN/UP/LEFT/RIGHT bitek megtartása
	jr	z,LC5BB			; ugrás, ha egyik irány sem volt aktív
	xor	d			; csak az inaktív irányok bitjei lesznek 1-esek 
	and	(hl)			; összeveti a feldolgozott billentyûzet adatokkal
	jr	nz,LC5CC		; ugrás, ha valamelyik másik irány is aktív
LC5BB:	ld	a,c			; A reg. = a legutoljára lenyomott billentyû
	and	(hl)
	jr	nz,LC5CC		; ugrás, ha még mindig nyomva van
	ld	hl,0BEA4h		; feldolgozottsági mátrix címe HL-be
	ld	b,00Ah			; 10 sor lesz
LC5C4:	ld	(hl),a			; a mátrix minden sorának törlése (A reg.= 000h)
	inc	hl
	djnz	LC5C4
	ld	(0BE96h),a		; billentyû-ismétlési periódus idõzítõjének törlése
	ret
;
LC5CC:	cpl				; aktív billentyû bitje 0-ba
	and	(hl)			; aktív billentyû bitjének törlése (így azt jelzi, hogy nincs még feldolgozva a gomb)
	ld	(hl),a			; módosított bájt visszaírása a mátrixba
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0D019h			; RATE_KEY
;
	ld	(0BE96h),a		; billentyû-ismétlési periódus idõzítésének beállítása
	jr	LC575			; ugrás a gomb kódjának kikeresésére (a folyamatosan nyomott gombot új gombként fogja érzékelni a rutin)


;
;
;	Idõzítõ értékének csökkentése
;	in:  HL - az egybájtos ídõzítõ címére mutat
;	out: CY - CY=1 -> az idõzítõ éppen lejárt
;	     ZF - ZF=1 -> az idõzítõ értéke nulla
;
LC5D9:	ld	a,(hl)
	or	a
	ret	z			; visszatérés, ha az idõzítõ már korábban lenullázódott
	dec	(hl)
	ret	nz			; visszatérés, ha csökkentés után még nem lett nulla
	scf				; CY=1 ha az idõzítõ nulla lett
	ret


;
;
;	Lenyomott gomb (ASCII) kódjának kikeresése
;	in:  IY - a beolvasott billentyûzet mátrix 0. sorára mutat
;	out:  C - lenyomott billentyûhöz tartozó karakterkód
;	      E - E=0FFh - egyik gombot vagy váltóbillentyû+gombot folyamatosan nyomva tartják
;	                   vagy nincs új gomb lenyomva
;
LC5E0:	res	3,(iy+006h)		; 6. sor 3. bit nullázása (SHIFT)
	res	4,(iy+007h)		; 7. sor 4. bit nullázása (CTRL)
	res	0,(iy+007h)		; 7. sor 0. bit nullázása (ALT)
	res	5,(iy+006h)		; 6. sor 5. bit nullázása (LOCK)
	ld	de,000FFh		; D=000h - késõbbi használatra  E=0FFh - visszatérési érték
	exx
	ld	hl,0BEA4h		; HL'= feldolgozott billentyûzet mátrix címe
	ld	de,0BE9Ah		; DE'=   beolvasott billentyûzet mátrix címe
	ld	bc,00A00h		; B'= 10 sor lesz   C'= 000h
LC5FD:	ld	a,(de)			; billentyûzet mátrix aktuális sora A reg.-be
	xor	(hl)			; változások keresése (amelyik gomb változott, ott 1 lesz)
	cpl				; amelyik gomb nem változott, az lesz most 1
	and	(hl)			; csak a változatlan állapotú (folyamatosan nyomva tartott) gombok megtartása
	ld	(hl),a			; módosított érték visszaírása
	inc	de			; következõ sor a beolvasott mátrixban
	inc	hl			; következõ sor a feldolgozott mátrixban
	or	c
	ld	c,a			; változatlan oszlopok gyûjtése C'-ben
	djnz	LC5FD			; ismétlés az összes sorra
	ld	a,(0BE93h)		; A reg.= váltóbillentyûk állapota
	add	a,0FFh			; A reg. - 1
	sbc	a,a			; A reg.=000h (ha nem volt váltó) vagy 0FFh (ha volt váltóbillentyû)
	and	c			; váltóbillentyû-állapot össze-ÉS-elése a folyamatosan nyomott gomb jelzésével
	exx
	ret	nz			; visszatérés, ha volt váltóbillentyû és valamelyik gombot folyamatosan nyomva tartották
	ld	e,00Ah			; E= 10 - ismét tíz sort vizsgál, de most visszafele
	exx
LC614:	dec	de			; sormutatók csökkentése
	dec	hl
	exx
	dec	e			; számláló csökkentése
	ret	m			; visszatérés ha E= 0FFh -> nem volt újonnan lenyomott gomb
	exx
	ld	a,(de)			; visszafelé haladva az aktuális billentyûzet sor A reg.-be
	xor	(hl)			; éppen lenyomott gombok keresése
	jr	z,LC614			; ugrás a következõ sor vizsgálatára, ha nincs újonnan lenyomott gomb
	ld	b,a			; új gomb sora B-be
	neg				; A reg.= 0 - A reg.
	and	b			; a legkisebb biten lévõ lenyomott gomb megtartása
	ld	b,a
	xor	(hl)
	ld	(hl),a			; az új gomb bitjének tárolása a feldolgozottságot jelzõ mátrixban
	ld	a,b
	ld	(0BE97h),hl		; cím mentése
	ld	(0BE99h),a		; gomb bit mentése
	ld	a,050h			; A reg.= 80 (8 bit x 10 sor)
LC62E:	sub	00Ah			; annyiszor kivon 10-et, ahányadik biten van az aktív billentyû
	srl	b
	jr	nc,LC62E		; ismétlés amíg az aktív billentyû bitje ki nem lép
	exx
	add	a,e			; a billentyû mátrix-pozícójának kialakítása
	ld	e,a			; mátrixpozíció E-be (billentyûk számozása a mátrixban fentrõl lefelé és balról jobbra)
	ld	a,(0BE93h)		; A reg.= váltóbillentyûk állapota
	ld	b,a			; váltóbillentyûk állapota B-be
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0D01Ah			; LOCK_KEY
;
	xor	b			; lenyomott váltóbillentyûk összehozása a LOCK-olt állapottal
	ld	b,a			; módosított váltóállapot B-be (pl. lockolt SHIFT + SHIFT lenyomása kioltja egymást)
	ld	hl,LC7A9		; ALT táblázatcím HL-be
	bit	3,b
	jr	nz,LC685		; ugrás, ha ALT mód van
	bit	2,b
	jr	z,LC660			; ugrás, ha nem CTRL mód van
	ld	hl,LC759		; CTRL táblázatcím HL-be
	push	hl
	add	hl,de			; táblázaton belüli cím számítása
	ld	a,(hl)			; kiolvasott érték A reg.-be
	pop	hl
	cp	0FFh			; összehasonlítás az ESC helyén álló kóddal
	jr	nz,LC685		; ugrás, ha nem CTRL-ESC
	call	PG0ADR(LE652)		; adatbájt beállítása a floppy RAM-ban, megszakítások tiltása
;
	.dw	0DFF4h			; STOP_FLAG másolata (-> 0FFh: CTRL-ESC-t nyomtak)
;
	ld	c,01Bh			; C= ESC karakter kódja
	ret
;
LC660:	bit	0,b			; CAPS LOCK jelzés ellenõrzése
	scf
	jr	z,LC679			; ugrás, ha nincs CAPS LOCK
	ld	hl,LC6B9		; alapállapot-beli táblázatcím HL-be
	add	hl,de
	ld	a,(hl)			; kód kiolvasása A reg.-be
	cp	061h			; 'a'
	jr	c,LC679			; ugrás, ha kisebb az 'a' betû kódjánál
	cp	07Bh			; 'z' + 1
	jr	c,LC678			; ugrás, ha nem nagyobb a 'z' betû kódjánál
	cp	090h			; 'á'
	jr	c,LC679			; ugrás, ha kisebb az 'á' betû kódjánál
	cp	099h			; 'û' + 1
LC678:	ccf				; 'a'..'z', 'á'..'û' esetekben CY=0
LC679:	sbc	a,a			; A reg.= 000h vagy 0FFh (CY-tõl függõen)
	xor	b			; SHIFT bit invertálása, ha CY=1 volt
	and	002h			; SHIFT bit megtartása
	ld	hl,LC709		; SHIFT táblázatcím HL-be
	jr	z,LC685			; ugrás, ha a SHIFT bit 0 lett
	ld	hl,LC6B9		; alapállapot-beli táblázatcím HL-be
LC685:	add	hl,de
	ld	c,(hl)			; kód kiolvasása C-be
	ret


;
;
;	Váltóbillentyûk (CTRL/SHIFT/ALT) állapotának lekérdezése
;	in:   A - CTRL lenyomásához tartozó kód érték (001h -> CAPS LOCK  vagy 004h -> CTRL váltó)
;	     IY - a billentyûzet mátrix 0. sorára mutat
;	out:  A - a lenyomott váltóbillentyû kódja:
;	          0 - nincs  1 - CAPS LOCK  2 - SHIFT/SHIFT LOCK  4 - CTRL  8- ALT/ALT LOCK
;	     IY - megõrzõdik
;	     ZF - ZF=1 -> nincs lenyomva váltóbillentyû
;
LC688:	bit	4,(iy+007h)		; 7. sor 4. bit vizsgálata (CTRL)
	ret	nz			; visszatérés, ha aktív
	ld	a,002h
	bit	3,(iy+006h)		; 6. sor 3. bit vizsgálata (SHIFT)
	ret	nz			; visszatérés, ha aktív
	bit	0,(iy+007h)		; 7. sor 0. bit vizsgálata (ALT)
	ld	a,008h
	ret	nz			; visszatérés, ha aktív
	xor	a			; egyébként A reg.= 0
	ret


;
;
;	Billentyûzet mátrix beolvasása és tárolása
;	in:  -
;	out:  B - 000h
;	     IY - a beolvasott billentyûzet mátrix 0. sorára mutat
;
LC69D:	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0DFFEh			; Port3 másolata
;
	and	0F0h			; IOMEM lapozási érték megtartása, alsó bitek nullázása
	ld	c,a			; érték C-be is
	ld	hl,0BE9Ah		; HL= beolvasott billentyûzet mátrix tárolási címe
	push	hl
	pop	iy			; cím IY-ba is
	ld	b,00Ah			; 10 sort kérdez le
LC6AD:	ld	a,c			; aktuális billentyûzetsor kiválasztó érték A reg.-be
	out	(003h),a		; sor kiválasztása
	in	a,(058h)		; sor beolvasása
	cpl				; érték negálása (az aktív billentyûk helyén 1 lesz)
	ld	(hl),a			; érték tárolása a memóriában
	inc	c			; következõ sor kiválasztó értéke
	inc	hl			; következõ tárolási cím
	djnz	LC6AD			; ismétlés az összes sorra
	ret


;
;
;	Billentyûzet "scan" kódok táblázatai (4 x 80 bájt)
;	megj.: a billentyûzet mátrix balra elforgatva, balról jobbra a 10 sor, fentrõl lefelé 7.bit -> 0.bit 
;

;
;	Alap állapotbeli kódok
;
LC6B9:
	.db	034h, 037h, 072h, 075h, 066h, 06Ah, 076h, 06Dh, 02Ah, 02Ah
	.db	031h, 094h, 071h, 070h, 061h, 091h, 079h, 02Dh, 01Dh, 0FDh
	.db	092h, 093h, 040h, 096h, 03Ch, 098h, 02Ah, 020h, 01Ch, 0FCh
	.db	036h, 02Ah, 07Ah, 05Bh, 068h, 00Dh, 06Eh, 02Ah, 0E9h, 0F9h
	.db	030h, 097h, 03Bh, 095h, 05Ch, 090h, 02Ah, 01Bh, 0E8h, 0F8h
	.db	032h, 039h, 077h, 06Fh, 073h, 06Ch, 078h, 02Eh, 01Fh, 0FFh
	.db	033h, 038h, 065h, 069h, 064h, 06Bh, 063h, 02Ch, 01Eh, 0FEh
	.db	035h, 05Eh, 074h, 05Dh, 067h, 008h, 062h, 02Ah, 0ECh, 043h

;
;	SHIFT lenyomásakori kódok
;
LC709:
	.db	021h, 03Dh, 052h, 055h, 046h, 04Ah, 056h, 04Dh, 02Ah, 02Ah
	.db	027h, 084h, 051h, 050h, 041h, 081h, 059h, 05Fh, 0E5h, 0F5h
	.db	082h, 083h, 060h, 086h, 03Eh, 088h, 02Ah, 020h, 0E4h, 0F4h
	.db	02Fh, 023h, 05Ah, 07Bh, 048h, 00Dh, 04Eh, 02Ah, 0E9h, 0F9h
	.db	026h, 087h, 024h, 085h, 07Ch, 080h, 02Ah, 01Bh, 0E8h, 0F8h
	.db	022h, 029h, 057h, 04Fh, 053h, 04Ch, 058h, 03Ah, 0E7h, 0F7h
	.db	02Bh, 028h, 045h, 049h, 044h, 04Bh, 043h, 03Fh, 0E6h, 0F6h
	.db	025h, 07Eh, 054h, 07Dh, 047h, 0EFh, 042h, 02Ah, 0EEh, 049h

;
;	CTRL lenyomásakori kódok
;
LC759:
	.db	08Bh, 09Ch, 012h, 015h, 006h, 00Ah, 016h, 00Dh, 02Ah, 02Ah
	.db	099h, 0DCh, 011h, 010h, 001h, 0D9h, 019h, 01Fh, 0E1h, 0F1h
	.db	0DAh, 0DBh, 000h, 0DEh, 03Ch, 098h, 02Ah, 009h, 0E0h, 0F0h
	.db	08Ch, 08Eh, 01Ah, 01Bh, 008h, 00Dh, 00Eh, 02Ah, 0E9h, 0F9h
	.db	089h, 0DFh, 03Bh, 0DDh, 01Ch, 0CFh, 02Ah, 0FFh, 0E8h, 0F8h
	.db	08Ah, 09Dh, 017h, 00Fh, 013h, 00Ch, 018h, 02Eh, 0E3h, 0F3h
	.db	09Ah, 08Dh, 005h, 009h, 004h, 00Bh, 003h, 02Ch, 0E2h, 0F2h
	.db	09Bh, 01Eh, 014h, 01Dh, 007h, 07Fh, 002h, 02Ah, 0EDh, 053h

;
;	ALT lenyomásakori kódok
;
LC7A9:
	.db	0A4h, 0A7h, 0C2h, 0C5h, 0B6h, 0BAh, 0C6h, 0BDh, 02Ah, 02Ah
	.db	0A1h, 0D4h, 0C1h, 0C0h, 0B1h, 0D1h, 0C9h, 0ADh, 01Dh, 0FDh
	.db	0D2h, 0D3h, 0B0h, 0D6h, 0ACh, 0D8h, 02Ah, 020h, 01Ch, 0FCh
	.db	0A6h, 0AAh, 0CAh, 0CBh, 0B8h, 00Dh, 0BEh, 02Ah, 0E9h, 0F9h
	.db	0A0h, 0D7h, 0ABh, 0D5h, 0CCh, 0D0h, 02Ah, 01Bh, 0E8h, 0F8h
	.db	0A2h, 0A9h, 0C7h, 0BFh, 0C3h, 0BCh, 0C8h, 0AEh, 01Fh, 0FFh
	.db	0A3h, 0A8h, 0B5h, 0B9h, 0B4h, 0BBh, 0B3h, 0AFh, 01Eh, 0FEh
	.db	0A5h, 0CEh, 0C4h, 0CDh, 0B7h, 008h, 0B2h, 02Ah, 0ECh, 04Ch




;
;
;	Soros input/output UPM funkció végrehajtása
;	in:   A - A=0FFh -> output  A=000h -> input
;	      C - küldendõ karakter (ha output)
;	out:  A - hibakód
;	      C - vett karakter (ha input)
;
LC7F9:	or	a			; átviteli irány ellenõrzése
	jr	z,LC81C			; ugrás, ha input
	ld	h,c			; küldendõ adat H-ba
	call	LC891			; várakozás a soros porti csatoló szabad állapotára
	ret	nc			; visszatérés, ha nincs csatoló vagy CTRL-ESC-t nyomtak
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0D015h			; SER_OK
;
	or	a
	call	nz,LC8D7		; soros port inicializálása, ha a HW-t elállították más funkciók
	ld	a,005h			; A reg.= SEND_BREAK (az adatvonal L lesz a karakter kiküldése elõtt és után) és TxEn
	out	(c),a			; USART parancs beállítása
LC80E:	call	LC8A3			; CTRL-ESC megnyomásának vizsgálata
	ret	nz			; visszatérés ha CTRL-ESC-t nyomtak
	in	a,(c)			; USART állapot beolvasása
	rrca				; 0.(TxRDY) bit CY-be
	jr	nc,LC80E		; várakozás, amíg az USART nem kész az adatküldésre
	dec	c			; C az USART adatregiszterére mutat
	out	(c),h			; adat kiküldése
	xor	a			; hibakód törlése
	ret


;
;
;	Soros input
;	in:   -
;	out:  A - hibakód
;	      C - vett karakter
;
LC81C:	call	LC883			; soros porti csatoló I/O címének beállítása
	ret	nc			; visszatérés, ha nincs sorosporti csatoló
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0D015h			; SER_OK
;
	or	a
	call	nz,LC8D7		; soros port inicializálása, ha a HW-t elállították más funkciók
	in	a,(c)			; USART állapot beolvasása
	rrca
	rrca				; 1.(RxRDY) bit CY-be
	jr	c,LC863			; ugrás, ha az USART tartalmaz vett adatot
	di
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0DFFEh			; floppy kártyacsatlakozó sorszáma
;
	and	0F0h			; IOMEM lapozás megtartása
	or	007h			; a 7. billentyûzetsor kiválasztása
	out	(003h),a		; port beállítása
	ld	a,025h			; A reg.= RTS (kész a vételre) és SEND_BREAK és TxEn
	out	(c),a			; USART parancs beállítása
LC83F:	in	a,(058h)		; billentyûzet adat beolvasása
	and	018h			; CTRL és ESC vizsgálata
	jr	nz,LC859		; ugrás, ha nincsenek egyszerre lenyomva
	ld	a,005h			; A reg.= SEND_BREAK és TxEn (nem kész a vételre)
	out	(c),a			; USART parancs beállítása
	ld	hl,0BEABh
	set	3,(hl)			; ESC gombnak megfelelõ bit beállítása a módosított billentyûzet mátrixban
	ld	a,0FFh
	call	PG0ADR(LE652)		; adatbájt beállítása a floppy RAM-ban, megszakítások tiltása
;
	.dw	0DFF4h			; STOP_FLAG másolata
;
	ei
	ld	a,0F5h			; A reg.= hibakód: .STOP (CTRL-ESC-t nyomtak)
	ret
;
LC859:	in	a,(c)			; USART állapot beolvasása
	rrca
	rrca				; 1.(RxRDY) bit CY-be
	jr	nc,LC83F		; ugrás, ha az USART még nem vett adatot
	ld	a,005h			; A reg.= SEND_BREAK és TxEn (nem kész a vételre)
	out	(c),a			; USART parancs beállítása
LC863:	in	a,(c)			; USART állapot A reg.-be
	dec	c
	in	h,(c)			; vett adat H-ba
	ei
	and	038h			; FE és OE és PE hiba-jelzõbitek vizsgálata
	jr	z,LC881			; ugrás, ha nem történt hiba
	ld	b,a			; hibajelzõk B-be
	inc	c			; C az USART parancsregiszter címére mutat
	ld	a,011h			; A reg.= ERROR_RESET (hibajelzõk törlése) és TxEN
	out	(c),a			; USART parancs beállítása
	ld	a,0F4h			; hibakód: .PARITY (paritás hiba a soros vonalon)
	bit	3,b
	jr	nz,LC881		; ugrás, ha a PE bit aktív volt
	ld	a,0F2h			; hibakód: .OVERRUN (karaktervesztés a soros vonalon)
	bit	4,b
	jr	nz,LC881		; ugrás, ha az OE bit aktív volt
	ld	a,0F3h			; hibakód: .FRAME (formátumhiba a soros vonalon)
LC881:	ld	c,h			; vett karakter C-be
	ret


;
;
;	Soros porti csatoló I/O címének beállítása
;	in:  -
;	out:  A - hibakód (0F1h), ha CY=0
;	      C - I/O báziscím + 1
;	     CY - CY=0 -> nincs érvényes sorosporti csatoló
;
LC883:	call	LC8A3			; CTRL-ESC megnyomásának vizsgálata
	ret	nz			; visszatérés, ha volt CTRL-ESC
	ld	a,(0BEAEh)		; A reg.= soros porti csatoló I/O báziscíme + 1
	ld	c,a			; regisztercím C-be
	cp	050h
	ret	c			; visszatérés, ha érvényes az I/O báziscím
	ld	a,0F1h			; A reg.= hibakód: .NCARD (nincs soros vonali kártya)
	ret


;
;
;	Várakozás a soros porti csatoló szabad állapotára
;	(az ellenállomás vételre kész és nincs írás folyamatban)
;	in:  -
;	out:  A - hibakód
;	      C - soros port I/O báziscím + 1
;	     CY - CY=1 a csatoló szabad állapotban van
;
LC891:	call	LC883			; soros porti csatoló I/O címének beállítása
	ret	nc			; visszatérés, ha nincs sorosporti csatoló
LC895:	in	a,(c)			; USART állapotregiszter beolvasása
	and	081h			; 7.(DSR) és 0.(TxRDY) bit maszkolása
	cp	081h			; bitek vizsgálata
	ccf				; CY= 1 ha mindkét bit 1-es
	ret	c			; visszatérés, ha nincs vétel és nincs adás folyamatban
	call	LC8A3			; CTRL-ESC megnyomásának vizsgálata
	jr	z,LC895			; ismétlés, ha nem nyomtak CTRL-ESC-t
	ret


;
;
;	CTRL-ESC megnyomásának vizsgálata
;	in:   -
;	out:  A - hibakód: A=000h -> nem nyomtak CTRL-ESC-t
;	                   A=0F5h -> CTRL-ESC-t nyomtak
;	     ZF - ZF=1 -> nem nyomtak CTRL-ESC-t
;
LC8A3:	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0DFF4h			; STOP_FLAG másolata
;
	ei
	and	0F5h			; változó ellenõrzése, egyben hibakód beállítása A reg.-be (0F5h)
	ret


;
;
;	VT-DOS rendszer HW inicializálása
;
LC8AC:	call	LC479			; képernyõ inicializálása
	call	LC52E			; billentyûzet idõzítési paramétereinek alaphelyzetbe állítása
	ld	a,004h
	call	PG0ADR(LE652)		; adatbájt beállítása a floppy RAM-ban, megszakítások tiltása
;
	.dw	0D017h			; BAUD
;
	ld	a,0EEh
	call	PG0ADR(LE652)		; adatbájt beállítása a floppy RAM-ban, megszakítások tiltása
;
	.dw	0D016h			; FORM
;
	in	a,(05Ah)		; kártyaazonosító port beolvasása A reg.-be
	ld	bc,00411h		; B= 4 -> ennyi csatolóhelyet ellenõriz  C= csatolókártya port báziscíme + 1
LC8C5:	ld	e,a
	and	003h			; soros vonali csatoló keresése
	jr	z,LC8D3			; ugrás, ha megtalálta
	ld	a,c
	add	a,010h			; port báziscím növelése a következõ csatlakozóhoz
	ld	c,a
	ld	a,e			; azonosítóbájt jobbraléptetése 2-vel
	rrca
	rrca
	djnz	LC8C5			; ismétlés az összes csatlakozóhelyre
LC8D3:	ld	a,c
	ld	(0BEAEh),a		; portcím mentése
;
;
;	Soros port inicializálása
;
LC8D7:	push	bc
	push	hl
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0DFFCh			; VIDMODE (Port6 másolata)
;
	and	0C3h			; hang amplitudó törlése
	call	PG0ADR(LE652)		; adatbájt beállítása a floppy RAM-ban, megszakítások tiltása
;
	.dw	0DFFCh
;
	out	(006h),a		; Port6 tényleges beállítása
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0D017h			; BAUD
;
	cp	009h
	jr	c,LC8F7			; ugrás, ha 9-nél kisebb a BAUD értéke
	ld	a,008h			; BAUD beállítása 8-ra (19.2 kbit/s)
	call	PG0ADR(LE652)		; adatbájt beállítása a floppy RAM-ban, megszakítások tiltása
;
	.dw	0D017h
;
LC8F7:	ld	l,a			; BAUD érték HL-be
	ld	h,000h
	add	hl,hl
	ld	de,LC946		; DE= táblázat kezdõcíme
	add	hl,de			; HL a BAUD-nak megfelelõ elemre mutat
	ld	e,(hl)			; pitch érték beolvasása DE-be
	inc	hl
	ld	d,(hl)
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0DFFDh			; Port5 másolata
;
	and	0C0h			; változó felsõ 2 bitjének meghagyása
	or	d			; pitch felsõ 4 bit beírása az alsó bitekre
	call	PG0ADR(LE652)		; adatbájt beállítása a floppy RAM-ban, megszakítások tiltása
;
	.dw	0DFFDh
;
	out	(005h),a		; Port5 tényleges beállítása: pitch felsõ 4 bit
	ld	a,e
	out	(004h),a		; Port4 beállítása: pitch alsó 8 bit
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0D016h			; FORM
;
	and	0B4h
	or	04Ah
	ld	h,a			; módosított FORM H-ba
	ld	bc,00411h		; B= 4 -> ennyi csatolóhelyet ellenõriz  C= csatolókártya port báziscíme + 1
	ld	de,04003h		; D= 040h   E= maszk a kártyaazonosítóhoz
	in	a,(05Ah)		; kártyaazonosító port beolvasása A reg.-be
LC926:	ld	l,a
	and	e
	jr	nz,LC934		; ugrás, ha nem soros porti kártya
	out	(c),a			; 3-szor 000h ír az USART parancsregiszterébe
	out	(c),a
	out	(c),a
	out	(c),d			; belsõ reset kiadása
	out	(c),h			; üzemmód-kiválasztás
LC934:	ld	a,010h			; port báziscím növelése a következõ csatlakozóhoz
	add	a,c
	ld	c,a
	ld	a,l			; azonosítóbájt jobbraléptetése 2-vel
	rrca
	rrca
	djnz	LC926			; ismétlés az összes csatlakozóhelyre
	xor	a
	call	PG0ADR(LE652)		; adatbájt beállítása a floppy RAM-ban, megszakítások tiltása
;
	.dw	0D015h			; SER_OK
;
	pop	hl
	pop	bc
	ret


;
;
;	Pitch értékek a soros port inicializálásához
;
LC946:
	.dw	01C88h			;   110 baud
	.dw	01D75h			;   150 baud
	.dw	01EBAh			;   300 baud
	.dw	01F5Dh			;   600 baud
	.dw	01FAFh			;  1200 baud
	.dw	01FD7h			;  2400 baud
	.dw	01FECh			;  4800 baud
	.dw	01FF6h			;  9600 baud
	.dw	01FFBh			; 19200 baud


;
;
;	Listázó (párhuzamos) output funkció végrehajtása (LIST)
;	in:   C - kiküldendõ adatbájt
;	out:  A - hibakód (0)
;	     ZF - ZF=1 -> nem volt hiba
;
LC958:	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0DFF4h			; STOP_FLAG másolata
;
	and	0F5h			; változó értékének vizsgálata
	ei
	ret	nz			; visszatérés, ha CTRL-ESC-t nyomtak
	in	a,(059h)		; nyomtató ACK jelének beolvasása
	rlca				; ACK bit CY-be
	jr	nc,LC958		; várakozás, amíg a nyomtató nem képes fogadni az adatot
	di
	ld	a,c			; adat A reg.-be
	out	(001h),a		; adat kiírása a nyomtatóportra
	call	PG0ADR(LE644)		; adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;
	.dw	0DFFCh			; Port6 másolata
;
	and	07Fh			; 7. bit nullázása
	out	(006h),a		; STROBE jel kiírása a portra
	or	080h			; 7. bit 1-be állítása
	out	(006h),a		; STROBE jel törlése
	ei
	xor	a
	ret


;
;	Karaktermátrixok (128 * 10 bájt)
;
LC97A:
;
	.db	000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h
	.db	000h, 018h, 018h, 018h, 018h, 018h, 000h, 018h, 000h, 000h
	.db	000h, 036h, 036h, 036h, 000h, 000h, 000h, 000h, 000h, 000h
	.db	000h, 036h, 036h, 07Fh, 036h, 07Fh, 036h, 036h, 000h, 000h
	.db	000h, 018h, 03Eh, 058h, 03Ch, 01Ah, 07Ch, 018h, 000h, 000h
	.db	000h, 060h, 066h, 00Ch, 018h, 030h, 066h, 006h, 000h, 000h
	.db	000h, 010h, 028h, 028h, 030h, 054h, 048h, 034h, 000h, 000h
	.db	000h, 018h, 018h, 030h, 000h, 000h, 000h, 000h, 000h, 000h
	.db	000h, 00Ch, 018h, 030h, 030h, 030h, 018h, 00Ch, 000h, 000h
	.db	000h, 030h, 018h, 00Ch, 00Ch, 00Ch, 018h, 030h, 000h, 000h
	.db	000h, 000h, 010h, 054h, 038h, 038h, 054h, 010h, 000h, 000h
	.db	000h, 000h, 018h, 018h, 07Eh, 018h, 018h, 000h, 000h, 000h
	.db	000h, 000h, 000h, 000h, 000h, 000h, 018h, 018h, 030h, 000h
	.db	000h, 000h, 000h, 000h, 07Ch, 07Ch, 000h, 000h, 000h, 000h
	.db	000h, 000h, 000h, 000h, 000h, 000h, 018h, 018h, 000h, 000h
	.db	000h, 000h, 006h, 00Ch, 018h, 030h, 060h, 000h, 000h, 000h
	.db	000h, 03Ch, 066h, 06Eh, 07Eh, 076h, 066h, 03Ch, 000h, 000h
	.db	000h, 018h, 038h, 018h, 018h, 018h, 018h, 018h, 000h, 000h
	.db	000h, 03Ch, 066h, 006h, 01Ch, 030h, 060h, 07Eh, 000h, 000h
	.db	000h, 07Eh, 006h, 00Ch, 01Ch, 006h, 046h, 03Ch, 000h, 000h
	.db	000h, 00Ch, 01Ch, 02Ch, 04Ch, 07Eh, 00Ch, 00Ch, 000h, 000h
	.db	000h, 07Eh, 060h, 07Ch, 006h, 006h, 046h, 03Ch, 000h, 000h
	.db	000h, 03Ch, 060h, 060h, 07Ch, 066h, 066h, 03Ch, 000h, 000h
	.db	000h, 07Eh, 006h, 00Ch, 018h, 030h, 060h, 060h, 000h, 000h
	.db	000h, 03Ch, 066h, 066h, 03Ch, 066h, 066h, 03Ch, 000h, 000h
	.db	000h, 03Ch, 066h, 066h, 03Eh, 006h, 00Ch, 038h, 000h, 000h
	.db	000h, 000h, 000h, 018h, 018h, 000h, 018h, 018h, 000h, 000h
	.db	000h, 000h, 000h, 018h, 018h, 000h, 018h, 018h, 030h, 000h
	.db	000h, 006h, 00Ch, 018h, 030h, 018h, 00Ch, 006h, 000h, 000h
	.db	000h, 000h, 000h, 07Ch, 000h, 07Ch, 000h, 000h, 000h, 000h
	.db	000h, 030h, 018h, 00Ch, 006h, 00Ch, 018h, 030h, 000h, 000h
	.db	000h, 03Ch, 066h, 006h, 00Ch, 018h, 000h, 018h, 000h, 000h
	.db	000h, 03Eh, 063h, 067h, 06Bh, 06Fh, 060h, 03Ch, 000h, 000h
	.db	000h, 01Ch, 03Eh, 063h, 063h, 07Fh, 063h, 063h, 000h, 000h
	.db	000h, 07Eh, 063h, 063h, 07Eh, 063h, 063h, 07Eh, 000h, 000h
	.db	000h, 03Eh, 063h, 060h, 060h, 060h, 063h, 03Eh, 000h, 000h
	.db	000h, 07Eh, 033h, 033h, 033h, 033h, 033h, 07Eh, 000h, 000h
	.db	000h, 07Eh, 060h, 060h, 07Ch, 060h, 060h, 07Eh, 000h, 000h
	.db	000h, 07Eh, 060h, 060h, 07Ch, 060h, 060h, 060h, 000h, 000h
	.db	000h, 03Eh, 063h, 060h, 060h, 067h, 063h, 03Eh, 000h, 000h
	.db	000h, 063h, 063h, 063h, 07Fh, 063h, 063h, 063h, 000h, 000h
	.db	000h, 03Ch, 018h, 018h, 018h, 018h, 018h, 03Ch, 000h, 000h
	.db	000h, 006h, 006h, 006h, 006h, 066h, 066h, 03Ch, 000h, 000h
	.db	000h, 063h, 066h, 06Ch, 078h, 06Ch, 066h, 063h, 000h, 000h
	.db	000h, 060h, 060h, 060h, 060h, 060h, 060h, 07Eh, 000h, 000h
	.db	000h, 063h, 077h, 06Bh, 063h, 063h, 063h, 063h, 000h, 000h
	.db	000h, 066h, 066h, 076h, 06Eh, 066h, 066h, 066h, 000h, 000h
	.db	000h, 03Eh, 063h, 063h, 063h, 063h, 063h, 03Eh, 000h, 000h
	.db	000h, 07Eh, 063h, 063h, 07Eh, 060h, 060h, 060h, 000h, 000h
	.db	000h, 03Eh, 063h, 063h, 063h, 06Bh, 067h, 03Eh, 001h, 000h
	.db	000h, 07Eh, 063h, 063h, 07Eh, 06Ch, 066h, 063h, 000h, 000h
	.db	000h, 03Eh, 063h, 060h, 03Eh, 003h, 063h, 03Eh, 000h, 000h
	.db	000h, 07Eh, 05Ah, 018h, 018h, 018h, 018h, 018h, 000h, 000h
	.db	000h, 063h, 063h, 063h, 063h, 063h, 063h, 03Eh, 000h, 000h
	.db	000h, 063h, 063h, 063h, 063h, 036h, 01Ch, 008h, 000h, 000h
	.db	000h, 063h, 063h, 063h, 06Bh, 06Bh, 03Eh, 014h, 000h, 000h
	.db	000h, 066h, 066h, 03Ch, 018h, 03Ch, 066h, 066h, 000h, 000h
	.db	000h, 066h, 066h, 03Ch, 018h, 018h, 018h, 018h, 000h, 000h
	.db	000h, 07Eh, 006h, 00Ch, 018h, 030h, 060h, 07Eh, 000h, 000h
	.db	000h, 03Ch, 030h, 030h, 030h, 030h, 030h, 03Ch, 000h, 000h
	.db	000h, 000h, 060h, 030h, 018h, 00Ch, 006h, 000h, 000h, 000h
	.db	000h, 03Ch, 00Ch, 00Ch, 00Ch, 00Ch, 00Ch, 03Ch, 000h, 000h
	.db	000h, 018h, 03Ch, 066h, 042h, 000h, 000h, 000h, 000h, 000h
	.db	000h, 000h, 000h, 000h, 000h, 000h, 000h, 07Eh, 000h, 000h
	.db	000h, 030h, 030h, 018h, 000h, 000h, 000h, 000h, 000h, 000h
	.db	000h, 000h, 000h, 03Ch, 006h, 03Eh, 066h, 03Eh, 000h, 000h
	.db	000h, 060h, 060h, 07Ch, 066h, 066h, 066h, 07Ch, 000h, 000h
	.db	000h, 000h, 000h, 01Eh, 030h, 030h, 030h, 01Eh, 000h, 000h
	.db	000h, 006h, 006h, 03Eh, 066h, 066h, 066h, 03Eh, 000h, 000h
	.db	000h, 000h, 000h, 03Ch, 066h, 07Eh, 060h, 03Ch, 000h, 000h
	.db	000h, 00Ch, 018h, 018h, 03Ch, 018h, 018h, 018h, 000h, 000h
	.db	000h, 000h, 000h, 03Eh, 066h, 066h, 066h, 03Eh, 006h, 03Ch
	.db	000h, 060h, 060h, 07Ch, 066h, 066h, 066h, 066h, 000h, 000h
	.db	000h, 018h, 000h, 038h, 018h, 018h, 018h, 03Ch, 000h, 000h
	.db	000h, 018h, 000h, 038h, 018h, 018h, 018h, 018h, 018h, 070h
	.db	000h, 060h, 060h, 066h, 06Ch, 078h, 06Ch, 066h, 000h, 000h
	.db	000h, 018h, 018h, 018h, 018h, 018h, 018h, 018h, 000h, 000h
	.db	000h, 000h, 000h, 076h, 06Bh, 06Bh, 06Bh, 06Bh, 000h, 000h
	.db	000h, 000h, 000h, 07Ch, 066h, 066h, 066h, 066h, 000h, 000h
	.db	000h, 000h, 000h, 03Ch, 066h, 066h, 066h, 03Ch, 000h, 000h
	.db	000h, 000h, 000h, 07Ch, 066h, 066h, 066h, 07Ch, 060h, 060h
	.db	000h, 000h, 000h, 03Eh, 066h, 066h, 066h, 03Eh, 006h, 006h
	.db	000h, 000h, 000h, 036h, 038h, 030h, 030h, 030h, 000h, 000h
	.db	000h, 000h, 000h, 01Eh, 030h, 01Ch, 006h, 03Ch, 000h, 000h
	.db	000h, 018h, 018h, 03Ch, 018h, 018h, 018h, 00Ch, 000h, 000h
	.db	000h, 000h, 000h, 066h, 066h, 066h, 066h, 03Eh, 000h, 000h
	.db	000h, 000h, 000h, 066h, 066h, 066h, 03Ch, 018h, 000h, 000h
	.db	000h, 000h, 000h, 063h, 063h, 06Bh, 03Eh, 014h, 000h, 000h
	.db	000h, 000h, 000h, 066h, 03Ch, 018h, 03Ch, 066h, 000h, 000h
	.db	000h, 000h, 000h, 066h, 066h, 066h, 066h, 03Eh, 006h, 03Ch
	.db	000h, 000h, 000h, 07Eh, 00Ch, 018h, 030h, 07Eh, 000h, 000h
	.db	000h, 00Eh, 018h, 018h, 070h, 018h, 018h, 00Eh, 000h, 000h
	.db	000h, 018h, 018h, 018h, 000h, 018h, 018h, 018h, 000h, 000h
	.db	000h, 070h, 018h, 018h, 00Eh, 018h, 018h, 070h, 000h, 000h
	.db	000h, 000h, 000h, 033h, 06Bh, 066h, 000h, 000h, 000h, 000h
	.db	000h, 07Eh, 07Eh, 07Eh, 07Eh, 07Eh, 07Eh, 07Eh, 000h, 000h
	.db	008h, 008h, 03Eh, 06Bh, 063h, 07Fh, 063h, 063h, 000h, 000h
	.db	008h, 008h, 07Eh, 068h, 060h, 07Ch, 060h, 07Eh, 000h, 000h
	.db	008h, 008h, 03Ch, 018h, 018h, 018h, 018h, 03Ch, 000h, 000h
	.db	008h, 008h, 03Eh, 06Bh, 063h, 063h, 063h, 03Eh, 000h, 000h
	.db	014h, 000h, 03Eh, 063h, 063h, 063h, 063h, 03Eh, 000h, 000h
	.db	014h, 014h, 03Eh, 063h, 063h, 063h, 063h, 03Eh, 000h, 000h
	.db	008h, 008h, 06Bh, 063h, 063h, 063h, 063h, 03Eh, 000h, 000h
	.db	014h, 000h, 063h, 063h, 063h, 063h, 063h, 03Eh, 000h, 000h
	.db	014h, 014h, 077h, 063h, 063h, 063h, 063h, 03Eh, 000h, 000h
	.db	000h, 000h, 000h, 000h, 01Fh, 01Fh, 018h, 018h, 018h, 018h
	.db	018h, 018h, 018h, 018h, 01Fh, 01Fh, 000h, 000h, 000h, 000h
	.db	018h, 018h, 018h, 018h, 018h, 018h, 018h, 018h, 018h, 018h
	.db	018h, 018h, 018h, 018h, 01Fh, 01Fh, 018h, 018h, 018h, 018h
	.db	000h, 000h, 000h, 000h, 0FFh, 0FFh, 018h, 018h, 018h, 018h
	.db	018h, 018h, 018h, 018h, 0FFh, 0FFh, 018h, 018h, 018h, 018h
	.db	0FFh, 0E7h, 0C3h, 099h, 099h, 081h, 099h, 099h, 0FFh, 0FFh
	.db	008h, 008h, 008h, 03Ch, 006h, 03Eh, 066h, 03Eh, 000h, 000h
	.db	008h, 008h, 008h, 03Ch, 066h, 07Eh, 060h, 03Ch, 000h, 000h
	.db	008h, 008h, 000h, 038h, 018h, 018h, 018h, 03Ch, 000h, 000h
	.db	008h, 008h, 008h, 03Ch, 066h, 066h, 066h, 03Ch, 000h, 000h
	.db	000h, 024h, 000h, 03Ch, 066h, 066h, 066h, 03Ch, 000h, 000h
	.db	024h, 024h, 000h, 03Ch, 066h, 066h, 066h, 03Ch, 000h, 000h
	.db	008h, 008h, 008h, 066h, 066h, 066h, 066h, 03Eh, 000h, 000h
	.db	000h, 024h, 000h, 066h, 066h, 066h, 066h, 03Eh, 000h, 000h
	.db	024h, 024h, 000h, 066h, 066h, 066h, 066h, 03Eh, 000h, 000h
	.db	000h, 000h, 000h, 000h, 0F8h, 0F8h, 018h, 018h, 018h, 018h
	.db	018h, 018h, 018h, 018h, 0F8h, 0F8h, 000h, 000h, 000h, 000h
	.db	000h, 000h, 000h, 000h, 0FFh, 0FFh, 000h, 000h, 000h, 000h
	.db	018h, 018h, 018h, 018h, 0F8h, 0F8h, 018h, 018h, 018h, 018h
	.db	018h, 018h, 018h, 018h, 0FFh, 0FFh, 000h, 000h, 000h, 000h
	.db	0FFh, 0C3h, 099h, 09Fh, 09Fh, 09Fh, 099h, 0C3h, 0FFh, 0FFh
	.db	0FFh, 0C3h, 099h, 09Fh, 0C3h, 0F9h, 099h, 0C3h, 0FFh, 0FFh

LCE7A:
;
; ---- Eddig tartanak a karaktermátrixok, egyben az UPM I/O rutinok vége ----
;




;
;
;	A következõ programrészek már mindig az U3 RAM-ban futnak
;

;
;
;	CP/M verziószám és BDOS belépési vektor a COMMAND.COM indításához
;
;	megj.: mindig 256 bájtos laphatáron kell elhelyezkednie, a BDOS
;	       ugrási utasításnak pedig a xx06h címen; ez a kezdeti TPA
;	       terület legfelsõ határa
;

	.org	0E100h

	.db	000h
	.db	016h			; CP/M verziószám: 1.6 (decimálisan 22, lehet hogy bug?)
	.db	000h
	.db	000h
	.db	000h
	.db	000h
;
LE106:	jp	LEE62			; BDOS belépési vektor a COMMAND.COM indulásához


;
; ---- Veremterület az U3 RAM-ban ----
;
	
	.org	0E200h

;
;
;	UIOS ugrási tábla
;	(UPM kompatibilitás miatt, 17 funkció, ld. pdf 72. oldal)
;
;
LE200:	jp	LE410			; WBOOT  - meleg indítás
LE203:	jp	LE410			; WBOOT  - meleg indítás
LE206:	jp	LE23B			; CONST  - konzol állapot
LE209:	jp	LE260			; CONIN  - konzol input
LE20C:	jp	LE265			; CONOUT - konzol output
LE20F:	jp	LE24D			; LIST   - listázó (párhuzamos nyomtató) output
LE212:	jp	LE256			; PUNCH  - lyukasztó (soros) output
LE215:	jp	LE25B			; READER - olvasó (soros) input
	jp	LE233			; RETURN   (UPM-ben: home)
	jp	LE233			; RETURN   (UPM-ben: diszk kiváltás)
	jp	LE233			; RETURN   (UPM-ben: pályacímzés)
	jp	LE233			; RETURN   (UPM-ben: szektorcímzés)
	jp	LE233			; RETURN   (UPM-ben: DMA cím)
	jp	LE233			; RETURN   (UPM-ben: szektor-olvasás)
	jp	LE233			; RETURN   (UPM-ben: szektor-írás)
	jp	LE239			; LSTST  - lista állapot
	jp	LE233			; RETURN   (UPM-ben: szektorszám-konverzió)
;

;
;
;	Nem megvalósított funkciók visszatérési rutinja (RETURN funkció)
;
LE233:	ld	hl,00000h
	ld	a,0FFh
	ret

;
;
;	Lista állapot funkció (LSTST)
;
LE239:	xor	a
	ret

;
;
;	Konzol állapot funkció (CONST)
;	in:  -
;	out:  A - van/nincs érvényes karakter a billentyûzetrõl jelzés
;
LE23B:	di
	ld	a,090h			; U0,U1,VID,U3 lapozás
	out	(002h),a
	ld	bc,(0BE90h)		; C= érvényes billentyûzet karaktert jelzõ flag
	ld	a,(0003Bh)		; A reg.= felhasználói lapozás
	out	(002h),a		; lapozás vissza
	ei
	ld	a,c
	or	a
	ret

;
;
;	Listázó (párhuzamos nyomtató) output funkció (LIST)
;	in:   C - kiküldendõ adatbájt
;	out:  A - hibakód
;
LE24D:	ld	hl,PG0ADR(LE2A9)	; HL= végrehajtandó rutin címe a 0. lapra lapozott U3-ban
	ld	a,(00042h)		; A reg.= átirányítás, 000h -> párhuzamos nyomtató  <>0 -> soros egység
	ld	b,a
	jr	LE268

;
;
;	Lyukasztó (soros) output funkció (PUNCH)
;	in:   C - küldendõ karakter
;	out:  A - hibakód
;
LE256:	ld	hl,PG0ADR(LE2B7)	; HL= végrehajtandó rutin címe a 0. lapra lapozott U3-ban
	jr	LE268

;
;
;	Olvasó (soros) input funkció (READER)
;	in:   -
;	out:  A - hibakód
;	      C - vett karakter
;
LE25B:	ld	hl,PG0ADR(LE2BB)	; HL= végrehajtandó rutin címe a 0. lapra lapozott U3-ban
	jr	LE268

;
;
;	Konzol input funkció (CONIN)
;	in:   -
;	out:  A - hibakód (000h)
;	      C - beolvasott karakter kódja
;
LE260:	ld	hl,PG0ADR(LE2B0)	; HL= végrehajtandó rutin címe a 0. lapra lapozott U3-ban
	jr	LE268

;
;
;	Konzol output funkció (CONOUT)
;	in:  C - karakterkód
;	out: -
;
LE265:	ld	hl,PG0ADR(LE2B4)	; HL= végrehajtandó rutin címe a 0. lapra lapozott U3-ban

;
;
;	UPM-es konzol I/O funkciók végrehajtása
;	in:  HL - a tényleges végrehajtó rutin címe
;	out: -
;
LE268:	ld	(LE2A2 + 1),sp		; SP értéke a rutin végén lévõ "LD SP,xxxx" utasítás paraméterébe
	ld	(LE28E + 1),hl		; végrehajtó rutin címe a "CALL xxxx" utasítás paraméterébe
	ld	hl,0E200h		; saját veremterület beállítása
	xor	a
	sbc	hl,sp			; jelenlegi verempozíció ellenõrzése
	jr	c,LE27A			; ugrás, ha a kijelölendõ cím felett van
	or	h
	jr	z,LE27C			; ugrás, ha 256 bájtnál nem nagyobb a távolság
LE27A:	add	hl,sp			; HL ismét 0E200h
	ld	sp,hl			; veremmutató beállítása 0E200h-ra
LE27C:	di				; megszak. tilt
	ld	hl,04000h		; veremmmutató áthelyezése a 0. lapra
	add	hl,sp
	ld	sp,hl
	ld	a,0B8h			; U3,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	jp	PG0ADR(LE289)		; ugrás a következõ utasításra a 0. lapon
;
LE289:	ld	a,018h			; U3,U1,VID,CART lapozás
	out	(002h),a		; memórialapozás beállítása
	ei
LE28E:	call	00000h			; megadott UPM funkció meghívása
	di
	ld	a,0B8h			; U3,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	jp	LE299			; ugrás a következõ utasításra a 3. lapon
;
LE299:	ld	a,0B0h			; U0,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	a,(0003Bh)		; A reg.= aktuális (felhasználói) memórialapozás
	out	(002h),a		; memórialapozás beállítása
LE2A2:	ld	sp,00000h		; veremmutató helyreállítása (ld. rutin belépésénél)
	ei				; megszak. eng.
	ld	a,c
	or	a
	ret
;

;
;
;	Listázó (párhuzamos) output funkció végrehajtása (LIST)
;
LE2A9:	ld	a,b
	or	a
	jp	z,LC958			; ugrás a 3. lapon lévõ CART-ba
	jr	LE2B7			; ugrás a lyukasztó (soros) outputra

;
;
;	Konzol input funkció végrehajtása (CONIN)
;
LE2B0:	xor	a
	jp	LC517			; ugrás a 3. lapon lévõ CART-ba

;
;
;	Konzol output funkció végrehajtása (CONOUT)
;
LE2B4:	jp	LC16F			; ugrás a 3. lapon lévõ CART-ba

;
;
;	Lyukasztó output funkció végrehajtása (PUNCH)
;
LE2B7:	ld	a,0FFh			; átviteli irány jelzése A reg.-ben
	jr	LE2BC			; ugrás a folytatásra

;
;
;	Olvasó input funkció végrehajtása (READER)
;
LE2BB:	xor	a			; átviteli irány jelzése A reg.-ben
LE2BC:	jp	LC7F9			; ugrás a 3. lapon lévõ CART-ba


;
;
;	Floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
;	in: -
;	out: - minden regiszter megõrzõdik
;
LE2BF:	push	hl			; használandó regiszterek mentése
	push	af
	ld	a,0B8h			; U3,U1,U2,U3 lapozás
	di				; megszak. tilt
	out	(002h),a		; memórialapozás beállítása
	jp	PG0ADR(LE2C9)		; ugrás a következõ utasításra a 0. lapon
LE2C9:	ld	hl,04000h
	add	hl,sp
	ld	sp,hl			; verem mutatót is áthelyezi a 0. lapra, de lényegében ugyanoda mutat
	ld	a,0F8h			; U3,U1,U2,EXT/IOMEM lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	(0DFFFh),a		; lapozási értéket a floppy RAM változójába is elmenti
	ld	a,0DEh			; interrupt vektor beállítása 0DExxh-ra (floppy RAM cím)
	ld	i,a
	ei				; megszak. eng.
	pop	af			; használt regiszterek helyreállítása
	pop	hl
	ex	(sp),hl			; HL= visszatérési cím
	res	7,h			; visszatérési cím a 0. lapra mutat
	res	6,h
	ex	(sp),hl			; módosított cím vissza a verembe
	ret


;
;
;	U3 visszaállítása a 3. lapra (floppy rutin végrehajtása után)
;	in: -
;	out: - minden regiszter megõrzõdik
;
LE2E3:	push	hl			; használandó regiszterek mentése
	push	af
	ld	a,0B8h			; U3,U1,U2,U3 lapozás
	di
	out	(002h),a		; memórialapozás beállítása
	jp	LE2ED			; ugrás a következõ utasításra a 3. lapon
LE2ED:	ld	hl,0C000h
	add	hl,sp
	ld	sp,hl			; verem mutatót is áthelyezi a 3. lapra, de lényegében ugyanoda mutat
	ld	a,0B0h			; U0,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	a,(0003Bh)		; A reg.= felhasználói memórialapozás
	out	(002h),a		; felhasználói memórialapozás beállítása
	ld	a,0FEh			; interrupt vektor beállítása 0FExxh-ra (U3-on)
	ld	i,a
	ei				; megszak. eng.
	pop	af			; használt regiszterek helyreállítása
	pop	hl
	ex	(sp),hl			; HL= visszatérési cím
	set	7,h			; visszatérési cím a 3. lapra mutat
	set	6,h
	ex	(sp),hl			; módosított cím vissza a verembe
	ret


;
;
;	Diszk hiba kiírása a képernyõre és felhasználói beavatkozás megvárása
;	(megj.: a floppy RAM-ból hívott rutin)
;	in:   B - hibakód
;	      C - meghajtó száma, ahol a hiba történt
;	      E - 0FFh-> IGNORE válasz ajánlható  000h-> nem ajánlható (bug? - fordítva?)
;	out:  E - választott mûvelet sorszáma (1->Abort  2-> Retry  3->Ignore) 
;
LE309:	call	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra
	ld	hl,0EDABh		; HL= konzol-bemenetként megnyitott fájl FCB-je
	ld	d,(hl)			; eredeti elsõ bájt D-be
	ld	(hl),000h		; elsõ bájt nullázása (nincs átirányítás)
	ld	hl,0EDDBh		; HL= konzol-kimenetként megnyitott fájl FCB-je
	ld	a,(hl)
	ld	(hl),000h		; elsõ bájt nullázása (nincs átirányítás)
	ld	l,a			; output FCB eredeti elsõ bájt L-be
	ld	h,d			;  input FCB eredeti elsõ bájt H-ba
	push	hl			; elsõ bájtok mentése a verembe
	push	de			; DE mentése
	ld	hl,(0E684h)		; HL= diszk-hibakezelõ szubrutin címe 
	ld	a,h
	or	l
	push	bc			; BC mentése
	call	nz,LE3AB		; ha nem nulla a cím, akkor a diszk-hibakezelõ rutin meghívása
	pop	hl			; H = belépéskori hibakód   L = meghajtó száma, ahol a hiba volt
	pop	bc			; C = IGNORE válasz ajánlható-e
	or	a			; visszaadott válasz vizsgálata
	ld	e,a			; válasz E-be is
	jr	nz,LE39E		; ugrás, ha nem a normál hibakezelés kell (pl. volt hibakazelõ rutin hívás)
	push	bc			; BC mentése
	call	LE3C2			; soremelés a konzolon
	ld	a,h			; belépéskori hibakód ellenõrzése
	cp	0B2h			; .WDRV hiba volt? (megfelelõ lemez behelyezés kérése)
	ld	a,009h			; azonosító: "Insert disk for"
	jr	z,LE34C			; ugrás, ha .WDRV volt
	ld	a,h
	call	LFD1F			; hibakódnak megfelelõ rendszerüzenet kezdõcímének meghatározása
	jr	nc,LE346		; ugrás, ha talált megfelelõ üzenetet
	ld	a,001h			; azonosító: "Error "
	call	LE3D6			; rendszerüzenet kiírása a konzolra
	ld	a,h			; A reg.= hibakód
	call	LE3E2			; hibakód kiírása decimális formátumban
	scf				; CY=1 -> a következõ rutinhívást átlépi
LE346:	call	nc,LE3D9		; talált hiba-üzenet kiírása a konzolra
	ld	a,002h			; azonosító: " --"
	or	a
LE34C:	push	af			; ZF=1 ha lemez behelyezés kérése volt
	call	LE3D6			; rendszerüzenet kiírása a konzolra
	ld	a,003h			; azonosító: " drive "
	call	LE3D6			; rendszerüzenet kiírása a konzolra
	ld	a,l			; A reg.= meghajtó száma, ahol a hiba volt
	add	a,040h			; meghajtószámból ASCII karakter (1-> 'A'  2-> 'B' stb.)
	call	LE3C9			; karakter kiírása
	ld	a,03Ah			; A reg.= ':'
	call	LE3C9			; karakter kiírása
	call	LE3C2			; soremelés a konzolon
LE363:	pop	af
	push	af
	ld	a,00Ah			; azonosító: "Press RETURN to continue... "
	jr	z,LE375			; ugrás, ha lemez-behelyezés kérése volt
	pop	af
	pop	bc			; C = IGNORE válasz ajánlható-e
	push	bc			; értékek vissza a verembe
	push	af
	inc	c
	dec	c
	ld	a,004h			; azonosító: "Abort, Retry or Ignore (A/R/I)? "
	jr	z,LE375			; ugrás, ha IGNORE nem ajánlható (bug?)
	ld	a,005h			; "Abort or Retry (A/R)? "
LE375:	call	LE3D6			; rendszerüzenet kiírása a konzolra
	call	LE3AD			; várakozás egy gombnyomásra, a válasz kiírása a képernyõre
	pop	af
	push	af
	jr	nz,LE388		; ugrás, ha nem lemez-behelyezés kérése volt
	ld	a,h			; válasz karaktere A reg.-be
	cp	00Dh
	jr	nz,LE363		; ugrás, ha nem a RETURN volt (újra kiírja a választási lehetõségeket)
	ld	e,002h			; E= 002h -> Retry
	jr	LE39C			; ugrás a befejezésre
;
LE388:	ld	l,000h			; L= számláló nullázása
	ld	a,006h			; azonosító: "Aa"
	call	LE403			; válasz karakter keresése az adott azonosítójú üzenetben
	ld	a,007h			; azonosító: "Rr"
	call	nc,LE403		; ha még nem volt találat, tovább keres az adott üzenetben
	ld	a,008h			; azonosító: "Ii"
	call	nc,LE403		; ha még nem volt találat, tovább keres az adott üzenetben
	jr	nc,LE363		; ha nem volt megfelelõ válasz, akkor újra kiírja a választási lehetõségeket
	ld	e,l			; E= választott karakter sorszáma (A->1  R->2  I->3) 
LE39C:	pop	bc			; verem kitakarítása
	pop	bc
LE39E:	pop	hl			; HL= konzol I/O FCB elsõ bájtok mentett értéke
	ld	a,h
	ld	(0EDABh),a		; konzol-bemenet FCB-jének helyreállítása
	ld	a,l
	ld	(0EDDBh),a		; konzol-kimenet FCB-jének helyreállítása
	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	ret

;
LE3AB:	ld	a,e			; A reg.= IGNORE válasz ajánlható-e
	jp	(hl)			; ugrás a felhasználói diszk-hibakezelõ rutinra


;
;
;	Várakozás egy gombnyomásra és a leütött karakter beolvasása,
;	majd kiírása a képernyõre és soremelés
;	in:    -
;	out: H - leütött karakter
;
LE3AD:	ld	c,00Bh			; C= funkció kód: Konzol állapot
	call	LEE62			; VT-DOS funkció végrehajtása
	push	af			; eredmény a verembe
	ld	c,008h			; C= funkció kód: Konzol input echo nélkül
	call	LEE62			; VT-DOS funkció végrehajtása
	ld	h,a			; beolvasott karakter H-ba
	pop	af
	jr	nz,LE3AD		; ismétlés, ha nem volt készenlétben karakter
	ld	a,h			; beolvasott karakter vissza A reg.-be
	cp	020h
	call	nc,LE3C9		; karakter kiírása a konzolra, ha nem SPACE volt
;
;
;	Soremelés a konzolon
;	in: -
;	out: BC,DE,HL - megõrzõdik
;
LE3C2:	ld	a,00Dh			; A reg.= kocsi vissza karakter
	call	LE3C9			; karakter kiírása
	ld	a,00Ah			; A reg.= új sor karakter
;
;
;	Karakter kiírása a konzolra
;	in:   A - karakterkód
;	out: BC,DE,HL - megõrzõdik
;
LE3C9:	push	hl
	push	de
	push	bc
	ld	c,002h			; C= funkció kód: Konzol output
	ld	e,a			; E= kiírandó karakter
	call	LEE62			; VT-DOS funkció végrehajtása
	pop	bc
	pop	de
	pop	hl
	ret


;
;
;	Rendszerüzenet kiírása a konzolra
;	in:   A - rendszerüzenet azonosítója
;	out:  A - A= 000h (az üzenetet lezáró nulla karakter)
;
LE3D6:	call	LFD1F			; rendszerüzenet kezdõcímének meghatározása

;
;
;	Nullával lezárt string kiírása a konzolra
;	in:  DE - string kezdõkarakterének címe
;	out:  A - A= 000h (az üzenetet lezáró nulla karakter)
;
LE3D9:	ld	a,(de)			; A reg.= következõ karakter
	inc	de
	or	a
	ret	z			; visszatérés, ha a lezáró nulla
	call	LE3C9			; karakter kiírása a konzolra
	jr	LE3D9			; ismétlés


;
;
;	Szám kiírása decimális formátumban, a bevezetõ nullák elhagyásával (a hibakiíró rutinhoz)
;	in:  A - kiírandó 8 bites szám
;	out:   -
;
LE3E2:	ld	bc,00064h		; B= 000h -> nem írja ki a 0-t  C= osztó (100)
	call	LE3F0			; százas helyiérték kiírása
	ld	c,00Ah			; C= osztó (10)
	call	LE3F0			; tízes helyiérték kiírása
	ld	bc,03001h		; B= 030h -> kiírja a 0-t is  C= osztó (1)
LE3F0:	ld	d,0FFh			; egyesek kiírása
LE3F2:	sub	c			; A reg. csökkentése C-vel, amíg nem lesz alulcsordulás
	inc	d			; D= eredmény (A reg. osztva C-vel)
	jr	nc,LE3F2		; ismétlés, amíg C megvan A reg.-ben
	ld	e,a			; osztás maradéka E-be
	ld	a,d			; egész rész A reg.-be
	jr	z,LE3FC			; ugrás, ha nulla lett az eredmény
	ld	b,030h			; B= ASCII '0' karakter kódja
LE3FC:	or	b			; számjegy ASCII kódja A reg.-be
	call	nz,LE3C9		; számjegy kiírása a konzolra, ha nem 000h az ASCII kód
	ld	a,e			; maradék A reg.-be
	add	a,c			; utolsó kivonás visszaállítása
	ret


;
;
;	Karakter keresése az adott azonosítójú üzenetben (a hibakiíró rutinhoz)
;	in:   A - rendszerüzenet azonosítója
;	      H - keresett karakter
;	      L - számláló, amit eggyel megnövel
;	out: DE - a keresett karakter utáni bájtra mutat a rendszerüzenetben
;	     CY - CY=1 -> megtalálta a keresett karaktert
;
LE403:	inc	l
	call	LFD1F			; rendszerüzenet kezdõcímének meghatározása
LE407:	ld	a,(de)			; A reg.= üzenet aktuális karaktere
	or	a
	ret	z			; visszatérés, ha a lezáró nulla
	inc	de			; DE az üzenet következõ karakterére mutat
	cp	h
	jr	nz,LE407		; ugrás, ha nem a keresett karakter volt
	scf				; CY= 1
	ret



;
;
;	START
;
LE410:	di
	ld	a,0B0h			; U0,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	(0003Bh),a		; másolat a memórialapozásról
	ld	sp,LE200		; veremterület kezdete
	ld	hl,LE669		; 11 bájtnyi kód átmásolása
	ld	de,00008h
	ld	bc,0000Bh
	ldir
	ld	de,00048h		; további 16 bájt másolása
	ld	c,010h
	ldir
	ld	a,0C3h			; A reg. = JP NNNN kódja
	ld	hl,00000h
	ld	(hl),a
	inc	hl
	ld	(hl),LE203 & 255	; 0. cím: JP 0E203h (program befejezése)
	inc	hl
	ld	(hl),LE203 >> 8
	inc	hl
	ld	(hl),000h
	inc	hl
	inc	hl
	ld	(hl),a			; 5. cím: JP 0E106h (VT-DOS funkcó végrehajtása)
	inc	hl
	ld	(hl),LE106 & 255
	inc	hl
	ld	(hl),LE106 >> 8
	xor	a			; változók inicializálása az U3 RAM-ban
	ld	(0EE0Bh),a		; program visszatérési hibakódja: 000h
	ld	(0EDABh),a		; konzol-bemenet: billentyûzet
	ld	(0EDDBh),a		; konzol-kimenet: képernyõ
	ld	hl,0ECABh
	ld	(0ECA3h),hl
	ld	(0ECA5h),hl
	ld	de,000FFh
LE45B:	ld	(hl),00Dh		; 255 darab 00Dh bájt beírása U3-ba 0ECABh-tól kezdve
	inc	hl
	dec	de
	ld	a,d
	or	e
	jr	nz,LE45B
	ld	(0ECA7h),a		; belsõ sorpuffer üres (kurzor fel/le nem fog szövegeket visszaadni)
	ld	(0EC99h),a		; konzol inputról olvasott karakter kódja: kiolvasva
	ld	(0EC97h),a		; 5.bit - konzolkimenet a nyomtatóra: 0 -> tiltva
	ld	a,0FEh			; interrupt vektor beállítása 0FExxh-ra
	ld	i,a
	im	2			; 2-es megszakítási mód beállítása
	ei				; megszakítások engedélyezése
	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	ld	hl,0DF22h
	ld	(0DFF8h),hl		; floppy hibakezelõ függvény címének beállítása
	ld	iy,(0DFF5h)		; IY a floppy változók báziscímére mutat
	ld	hl,0DF22h
	ld	(0DFF8h),hl		; floppy hibakezelõ függvény címének beállítása ismét (bug?)
	xor	a
	ld	(0DFF2h),a		; DOSCART = 000h -> nincs VT-DOS (még nem fut)
	ld	l,a
	ld	h,a
	ld	(02688h),hl		; veremmutató /SP/ mentett értékének nullázása (-> nincs mentett érték)
LE48F:	ld	a,(iy-060h)		; A reg.= BOOT_DRV (a floppy RAM-ból)
	or	a
	jr	nz,LE4A9		; ugrás, ha nem nulla (már korábban próbálkozott betölteni a COMMAND.COM-ot (?))
	ld	a,001h			; az A: meghajtóval kezdi próbálkozást
LE497:	call	PG0ADR(LE4B1)		; COMMAND.COM betöltése és elindítása
	inc	a			; ha visszatért a szubrutinból, akkor nem sikerült betölteni
	cp	005h
	jr	nz,LE497		; próbálkozás a következõ meghajtón
	ld	a,001h
	ld	(PG0ADR(LE5D5)),a	; meghajtó sorszámának visszaállítása 1-re
	call	PG0ADR(LE55E)		; hibakezelés hibakód nélkül
	jr	LE48F			; újrakezdi az összes meghajtó végigvizsgálásával
;
LE4A9:	call	PG0ADR(LE4B1)		; COMMAND.COM betöltése és elindítása
	call	PG0ADR(LE55E)		; hibakezelés hibakód nélkül, ha nem sikerült
	jr	LE48F			; ugrás az újrapróbálkozáshoz


;
;
;	COMMAND.COM betöltése és elindítása
;	(megj.: a funkció címe a 0. lapon: L24B1)
;	in:  A - meghajtó sorszáma (1->A  2->B ..)
;	out: A - belépéskori érték (?)
;
LE4B1:	push	af
	ld	(PG0ADR(LE5D5)),a	; meghajtó sorszám beállítása, egyben az FCB fejlécébe is belekerül
LE4B5:	ld	hl,LE5CB
	ld	(02684h),hl		; diszk-hibakezelõ rutin címének beállítása
	ld	hl,PG0ADR(LE5CE)	; keresési FCB elkészítése a COMMAND.COM-hoz
	ld	de,025E1h
	ld	bc,00013h		; 19 bájt másolása
	push	de
	ldir
	pop	de			; DE= használatlan FCB
	ld	bc,02611h		; BC= hely az FCB számára
	ld	hl,02641h		; HL= útvonalnév
	ld	a,004h			; A reg.= 004h - Elsõ keresése
	call	LC02E			; FISH hívása
	sbc	hl,hl
	ld	(02684h),hl		; diszk-hibakezelõ szubrutin címének nullázása
	cp	0A1h			; fájl nem található (.NOFIL) hiba volt?
	jr	z,LE4E4			; ugrás, ha igen
	cp	0ABh			; érvénytelen meghajtó (.IDRV)?
	jr	z,LE4E4			; ugrás, ha igen
	cp	0ADh			; mûvelet megszakadt (.ABORT)?
	jr	nz,LE4E6		; ugrás, ha nem
LE4E4:	pop	af
	ret
;
LE4E6:	or	a			; ZF beállítása A reg. értéke szerint
	ex	de,hl			; HL= keresési FCB
	ld	e,c			; DE= meghatározott FCB
	ld	d,b
	call	z,PG0ADR(LE5C1)		; fájl megnyitása, ha kereséskor nem volt lemezes hiba
	ld	ix,04000h		; IX= cél memóriacím (U1 RAM elsõ bájtja)
	ld	bc,08000h		; BC= olvasandó bájtok száma (32768)
	call	z,PG0ADR(LE5C6)		; olvasás fájlból
	jr	z,LE54E			; ugrás, ha nem volt hiba
	cp	0ECh
	jr	nz,LE550		; ugrás, ha nem .EOF hiba
	ld	a,b
	or	c			; ZF=1 ha BC= 0000h volt (olvasott bájtok száma)
	ld	a,093h			; A reg.= .BADCOM - érvénytelen COMMAND.COM
	jr	z,LE550			; ugrás, ha nem olvasott egy bájtot sem
	ld	a,0FFh
	ld	(0DFF2h),a		; DOSCART = 0FFh (VT-DOS fut)
	ld	a,(PG0ADR(LE5D5))	; A reg.= meghajtó sorszáma
	ld	(iy-060h),a		; BOOT_DRV beállítása
	ld	(iy-05Fh),a		; DEF_UNIT beállítása
	call	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra
	dec	a
	ld	(0004h),a		; meghajtó sorszám -1 tárolása U0 elején
	ld	hl,04000h		; a beolvasott adatblokk átmásolása az U0 256. címére
	ld	de,00100h
	ldir
	ld	hl,0005Ch
LE523:	ld	(hl),h			; U0 kinullázása az 005Ch címtõl 00FFh-ig
	inc	l
	jr	nz,LE523
	ld	l,05Dh			; HL a 005Ch címen kezdõdõ CP/M FCB fájlnevére mutat
	call	LE556			; fájlnév kitöltése SPACE karakterekkel
	ld	l,06Dh			; HL a 006Ch címen kezdõdõ CP/M FCB fájlnevére mutat
	call	LE556			; fájlnév kitöltése SPACE karakterekkel
	ld	hl,00080h
	ld	(0E68Ah),hl		; diszk átviteli cím változó beállítása
	ld	hl,0E643h
	ld	(0003Ch),hl		; parancskeresési útvonal címének beállítása
	xor	a
	ld	l,a			; HL= 0000h
	ld	h,a
	ld	(0003Eh),hl		; programbetöltési útvonal címének kinullázása
	ld	(00040h),hl		; parancsparaméter string címének kinullázása
	push	hl			; visszatérési cím beállítása 0000h-ra (ott JP 0E203h utasítás áll)
	ld	de,0E1FFh		; DE= 0E1FFh
	dec	c			; C = 0FFh
	jp	00100h			; ugrás a betöltött program kezdetére
;
LE54E:	ld	a,08Ch			; A reg.= .NORAM hibakód (nincs elég memória)
LE550:	call	PG0ADR(LE55F)		; hibakód kiírása és felhasználói beavatkozás kérése
	jp	PG0ADR(LE4B5)		; ugrás az újrapróbálkozásra, a meghajtó sorszáma marad a régi


;
;
;	Fájlnév kitöltése SPACE karakterekkel
;	in:  HL - fájlnévre mutat
;	out: HL - a fájlnév utánra mutat 
;
LE556:	ld	b,00Bh
LE558:	ld	(hl),020h
	inc	hl
	djnz	LE558
	ret


;
;
;	Hibakezelés hibakód nélkül
;	in:  -
;	out: -
;
LE55E:	xor	a			; hibakód kinullázása

;
;
;	Hibakezelés, ha nem sikerült betölteni a COMMAND.COM-ot
;	in:   A - hibakód
;	out:    -
;
LE55F:	call	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra
	ld	hl,LE5B5
	ld	(LEEBE + 1),hl		; a 0EEBEh címen lévõ "CALL NZ,xxxx" utasítás paraméterének beállítása
	or	a
	jr	z,LE588			; ugrás, ha nem volt belépéskor hibakód megadva
	push	af			; hibakód mentése
	cp	0F5h			; A reg.= .STOP ? (CTRL-ESC -et nyomtak)
	jr	z,LE572			; ugrás, ha igen
	cp	092h			; A reg.= .CTRLC ? (CTRL-C -t nyomtak)
LE572:	call	z,LE3C2			; soremelés a konzolon, ha igen
	call	LE3C2			; soremelés a konzolon
	ld	a,00Bh			; A reg.= "*** " string azonosítója
	call	LE3D6			; string kiírása a konzolra
	pop	af			; A reg.= hibakód
LE57E:	call	LFD1F			; hibakódnak megfelelõ rendszerüzenet kezdõcímének meghatározása
	ld	a,00Dh			; A reg.= "Cannot load COMMAND.COM" string azonosítója
	jr	c,LE57E			; újabb keresés, ha nem található a hibakódnak megfelelõ üzenet
	call	LE3D9			; nullával lezárt string kiírása a konzolra
LE588:	call	LE3C2			; soremelés a konzolon
	ld	a,00Ch			; A reg.= "Insert COMMAND.COM disk in drive " string azonosítója
	call	LE3D6			; string kiírása a konzolra
	ld	a,(LE5D5)		; A reg.= meghajtó sorszáma
	add	a,040h			; sorszám konvertálása A,B,C.. karakterre
	call	LE3C9			; karakter kiírása a konzolra
	ld	a,03Ah			; A reg.= ":"
	call	LE3C9			; karakter kiírása a konzolra
	call	LE3C2			; soremelés a konzolon
LE5A0:	ld	a,00Ah			; A reg.= "Press RETURN to continue... " string azonosítója
	call	LE3D6			; string kiírása a konzolra
	call	LE3AD			; várakozás egy gombnyomásra
	ld	a,h			; leütött gomb vizsgálata
	sub	00Dh
	jr	nz,LE5A0		; ismétlés, ha nem a RETURN volt
	ld	l,a			; HL= 0000h
	ld	h,a
	ld	(LEEBE + 1),hl		; "Abort" szubrutin címének beállítása
	jp	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
					; majd visszatérés a hívóhoz
;
;
;	"Abort" szubrutin
;	(megj.: a 0EEBEh címen lévõ "CALL NZ,xxxx" utasítás paraméterébe kerül)
;
LE5B5:	ld	sp,0E200h
	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	call	PG0ADR(LE55F)		; hibakezelés
	jp	PG0ADR(LE48F)		; újrakezdi az összes meghajtó végigvizsgálásával


;
;
;	Fájl megnyitása FISH funkció meghívása
;
LE5C1:	ld	a,00Ch
	jp	LC02E


;
;
;	Olvasás fájlból FISH funkció meghívása
;
LE5C6:	ld	a,00Fh
	jp	LC02E


;
;
;	Lemezes hibakezelõ rutin
;
LE5CB:	ld	a,001h
	ret


;
;
;	FCB fix bájtjai a "COMMAND.COM" betöltéséhez
;
LE5CE:	.db	0FFh, 000h, 000h, 000h
	.db	000h, 000h, 000h
LE5D5:	.db	001h			; meghajtó sorszáma
	.db	"COMMAND COM"		; fájlnév
;

;
;	2 x 48 bájtos FISH típusú FCB a "COMMAND.COM" betöltéséhez
;
LE5E1:					; FCB1 (48 bájt)
LE611:					; FCB2 (48 bájt)


	.org	0E641h

	.db	05Ch, 000h		; '\' - nullával lezárt útvonalnév string a COMMAND.COM betöltéséhez
	.db	020h			; parancskeresési útvonal ide mutat a COMMAND.COM betöltése után


;
;	Adatbájt kiolvasása a floppy RAM-ból, megszakítások tiltása
;	(floppy RAM cím a hívó rutin utáni két bájton letárolva)
;	in:   -
;	out:  A - kiolvasott adat, minden más regiszter megõrzõdik
;
LE644:	di				; (U3-ban a 0. lapon: L2644)
	ex	(sp),hl			; HL mentése, visszatérési cím HL-be
	push	de			; DE mentése
	ld	e,(hl)			; cím betöltése DE-be a visszatérési címrõl
	inc	hl
	ld	d,(hl)
	inc	hl
	ld	a,0F8h			; U3,U1,U2,EXT/IOMEM lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	a,(de)			; adat betöltése a floppy RAM-ból A reg.-be
	jr	LE660			; ugrás a befejezõ részre


;
;
;	Adatbájt beállítása a floppy RAM-ban, megszakítások tiltása
;	(floppy RAM cím a hívó rutin utáni két bájton letárolva)
;	in:   A - beállítandó érték
;	out:    - minden regiszter megõrzõdik
;
LE652:	di				; (U3-ban a 0. lapon: L2652)
	ex	(sp),hl			; HL mentése, visszatérési cím HL-be
	push	de			; DE mentése
	ld	e,(hl)			; cím betöltése DE-be a visszatérési címrõl
	inc	hl
	ld	d,(hl)
	inc	hl
	push	af			; beállítandó érték mentése
	ld	a,0F8h			; U3,U1,U2,EXT/IOMEM lapozás
	out	(002h),a		; memórialapozás beállítása
	pop	af
	ld	(de),a			; új érték beállítása
LE660:	push	af			; A reg. mentése
	ld	a,018h			; U3,U1,VID,CART lapozás
	out	(002h),a		; memórialapozás beállítása
	pop	af			; A reg. vissza
	pop	de			; DE vissza
	ex	(sp),hl			; HL vissza, megnövelt visszatérési cím ismét a verembe
	ret



;
;
; ---------------- Rendszerinduláskor az U0 RAM elejére másolt kódrészek ----------------
;

LE669:
;
;	Felhasználói programból hívott FISH funkciók végrehajtásának belépési pontja
;
L0008h:	or	a			; CY=0
	jr	$ + 03Fh		; relatív ugrás 00048h-ra

;
;
;	Felhasználói programból hívott FISH és DISKIO funkciók végrehajtásának befejezõ része
;
L000Bh:	out	(002h),a		; felhasználói memórialapozás visszaállítása
	pop	af			; A reg. helyreállítása (hibakód)
	ei
	ret

;
;
;	Felhasználói programból hívott DISKIO funkciók végrehajtásának belépési pontja
;
L0010h:	scf				; CY=1
	jr	$ + 037h		; relatív ugrás 00048h-ra


;
;	Felhasználói programból hívott FISH és DISKIO funkciók közös belépési része
;
L0048h:	push	af			; funkciókód a verembe
	push	hl			; HL-ben adott paraméter a verembe
	ld	hl,02200h
	ld	(0E688h),hl		; használandó veremmutató-érték beállítása
	di
	ld	a,0F0h			; U0,U1,U2,EXT/IOMEM lapozás
	out	(002h),a		; memórialapozás beállítása
	jp	LDF49			; ugrás a floppy RAM-ba töltött belépési rutinra

LE683:

;
; ---------------- eddig másol ----------------
;



LE684:

;
;	Belsõ VT-DOS változók területe az U3 RAM-ban
;
;	tartomány: 0E684h ... 0EE61h
;


	.org	0EE62h

;
;
;	VT-DOS funkció végrehajtása
;	(elõkészíti a saját veremterületet, majd meghívja a funkció címét kikeresõ rutint és végrehajtja)
;	in:   B - paraméter
;	      C - funkciókód
;	     DE - paraméter
;	     HL - paraméter
;	out:  A - általában a funkció hibakódja  
;	     minden más - a funkciónak megfelelõen beállított regiszterértékek
;
LEE62:	push	hl
	ld	hl,(LEEAA + 1)		; HL= a 0EEAAh címen lévõ "LD SP,xxxx" utasítás paramétere
	ld	(LEEAA + 1),sp		; ugyanannak az utasításnak a paraméterének átállítása
	ex	(sp),hl			; az eredeti érték lementése a verembe, HL= belépéskori érték
	push	hl			; HL belépéskori értéke a verembe
	ld	hl,0E200h		; HL= veremterület indulási kezdõcíme
	xor	a			; A reg.= 000h  CY= 0
	sbc	hl,sp			; HL= a veremben lévõ adatok száma
	jr	c,LEE77			; ugrás, ha a veremmutató értéke nagyobb a kiindulási értéknél (?)
	or	h
	jr	z,LEE7C			; ugrás, ha 256-nél kevesebb bájt van a veremben
LEE77:	pop	hl			; HL= belépéskori érték
	ld	sp,0E200h		; veremmutató alaphelyzetbe
	.db	03Eh			; a következõ bájttal: LD A,0E1H (elfedi POP HL-t)
LEE7C:	pop	hl			; HL= belépéskori érték
	ei				; megszak. eng.
	push	iy			; IY mentése
	push	ix			; IX mentése
	ex	af,af'
	push	af			; AF' mentése
	push	hl			; HL belépéskori érték mentése
	ld	hl,(LEE9B + 1)		; HL= a 0EE9Bh címen lévõ "LD SP,xxxx" utasítás paramétere
	ex	(sp),hl			; az eredeti érték lementése a verembe, HL= belépéskori érték
	ld	iy,(0E686h)		; IY az U3-ban lévõ változóterületre mutat
	ld	(LEE9B + 1),sp		; a 0EE9Bh címen lévõ "LD SP,xxxx" utasítás paraméterének beállítása
	call	LEEC7			; VT-DOS funkció címének kikeresése a táblázatból és ugrás a funkcióra
	ex	af,af'
	ld	a,0C9h
	ld	(LEEB3),a		; a rutin végén lévõ "RET" utasítás helyreállítása
	ex	af,af'
LEE9B:	ld	sp,00000h		; SP= a funkcióra ugrás elõtti saját veremcím
	ex	(sp),hl			; HL átmeneti mentése, az elõzõ utasítás eredeti paraméterének betöltése HL-be
	ld	(LEE9B + 1),hl		; az elõzõ "LD SP,xxxx" utasítás paraméterének visszaállítása
	pop	hl			; HL helyreállítása
	ex	af,af'
	pop	af			; AF', IX és IY helyreállítása
	ex	af,af'
	pop	ix
	pop	iy
LEEAA:	ld	sp,00000h		; SP= a belépéskori érték (ld. rutin elején ide menti el)
	ex	(sp),hl			; HL átmeneti mentése, az elõzõ utasítás eredeti paraméterének betöltése HL-be
	ld	(LEEAA + 1),hl		; az elõzõ "LD SP,xxxx" utasítás paraméterének visszaállítása
	pop	hl			; HL helyreállítása
	or	a
LEEB3:	ret


;
;
;	"Abort" szubrutin meghívása majd program befejezése
;
;
LEEB4:	push	hl			; ezt a rutinrészt nem közvetlenül hívja, hanem az elõzõ "RET" utasítás "NOP"-ra
	push	af			;  állítása után itt folytatódik a funkció végrehajtása
	ld	hl,(LEEBE + 1)		; HL= a "CALL NZ,xxxx" utasítás paramétere ("Abort" szubrutin címe)
	ld	a,h			; paraméter ellenõrzése, hogy nulla-e
	or	l
	pop	hl			; A reg. helyreállítása
	ld	a,h
	pop	hl			; HL helyreállítása
LEEBE:	call	nz,00000h		; "Abort" szubrutin meghívása, ha nem 0000h a beállított rutincím 
	ld	(0EE0Bh),a		; hibakód mentése
	jp	00000h			; ugrás a memória 0. címén lévõ program-befejezésre


;
;
;
;	VT-DOS funkció címének kikeresése a táblázatból és ugrás a funkcióra
;	in:   B - paraméter
;	      C - funkciókód
;	     DE - paraméter
;	     HL - paraméter
;	out:  A - általában a funkció hibakódja  
;	     minden más - a funkciónak megfelelõen beállított regiszterértékek
;
LEEC7:	push	de			; DE mentése
	push	hl
	ld	hl,LEEF0
	ex	(sp),hl			; LEEF0 rutin címének beírása a verembe, HL= a belépéskori érték
	ld	a,c
	cp	031h
	jr	c,LEEDF			; ugrás, ha A reg. < 031h
	cp	080h
	jr	c,LEF01			; ugrás, ha A reg. < 080h  (A reg. és B nullázása, majd ugrás LEEF0-ra)
	cp	087h
	jr	nc,LEF01		; ugrás, ha A reg. >= 087h (A reg. és B nullázása, majd ugrás LEEF0-ra)
	sub	04Fh			; itt A reg.= 080h...086h -> majd A= 031h...037h
	inc	sp			; verembe írt 0EEF0h érték eldobása (nem UPM kompatibilis funkció)
	inc	sp
	pop	de			; DE= belépéskori érték
LEEDF:	push	hl			; HL és BC belépéskori értékének mentése
	push	bc
	ld	b,000h			; BC= funkció sorszáma 16 biten ábrázolva
	ld	c,a
	ld	hl,LEF05		; HL= címtáblázat eleje
	add	hl,bc			; táblázatbeli cím számítása, egy elem 2 bájtos
	add	hl,bc
	ld	c,(hl)			; funkció címének betöltése HL-be
	inc	hl
	ld	h,(hl)
	ld	l,c
	pop	bc			; BC= belépéskori érték
	ex	(sp),hl			; funkció címe a verembe, HL= belépéskori érték
	ret				; ugrás a kért funkció végrehajtására, ha UPM kompatibilis, akkor az LEEF0 rutinon keresztül tér vissza


;
;
;	UPM kompatibilis funkciók visszatérési kódrésze
;
LEEF0:	ld	l,a			; A reg.= L és B = H beállítása az UPM kompatibilitás miatt
	ld	h,b
	pop	de			; DE= a funkció meghívásakori érték
	ld	c,e			; C = E beállítása
	ret


;
;
;	DOS_84h - VT-DOS verziószámainak beolvasása
;	in:     -
;	out:  A - állapotkód
;	     BC - diszk ROM verziószám
;	     DE - VT-BDOS verziószám
;
LEEF5:	ld	a,01Fh			; funkciókód: diszk ROM verziószámának beolvasása
	call	LF890			; FISH funkció meghívása
	ld	de,00101h		; DE= VT-BDOS verziószám: 1.1
	ret


;
;
;	DOS_0Ch - CP/M verziószám beolvasása
;	in:     -
;	out:  A - CP/M verziószáma
;	      B - 000h
;
LEEFE:	ld	a,022h			; ver. 2.2
	.db	006h			; a következõ bájttal: LD B,0AFH (elfedi XOR A-t)


;
;
;	DOS_29h - Nem használt funkciók rutinja
;	in: -
;	out:  A - 000h
;	      B - 000h
;
LEF01:	xor	a
	ld	b,000h
	ret


;
;
;	VT-DOS funkciók címtáblázata (55 darab funkció)
;
LEF05:
	.dw	LEF7F			; DOS_00h - Befejezés hiba nélkül
	.dw	LF013			; DOS_01h - Konzol input
	.dw	LF021			; DOS_02h - Konzol output
	.dw	LF0AE			; DOS_03h - Segéd input
	.dw	LF0B8			; DOS_04h - Segéd output
	.dw	LF0C1			; DOS_05h - Lista output
	.dw	LF04B			; DOS_06h - Közvetlen konzol I/O
	.dw	LF062			; DOS_07h - Közvetlen konzol input
	.dw	LF037			; DOS_08h - Konzol input echo nélkül
	.dw	LF02F			; DOS_09h - String output
	.dw	LF0FE			; DOS_0Ah - Pufferelt sor-input
	.dw	LF045			; DOS_0Bh - Konzol állapot
	.dw	LEEFE			; DOS_0Ch - CP/M verziószám beolvasása
	.dw	LF52A			; DOS_0Dh - Diszk reset
	.dw	LF53F			; DOS_0Eh - Diszk kiválasztása
	.dw	LF561			; DOS_0Fh - Fájl megnyitása
	.dw	LF5A4			; DOS_10h - Fájl lezárása
	.dw	LF5B6			; DOS_11h - Elsõ keresése
	.dw	LF5CA			; DOS_12h - Következõ keresése
	.dw	LF629			; DOS_13h - Fájl törlése
	.dw	LF65A			; DOS_14h - Szekvenciális olvasás
	.dw	LF678			; DOS_15h - Szekvenciális írás
	.dw	LF69E			; DOS_16h - Fájl létrehozása
	.dw	LF6C9			; DOS_17h - Fájl átnevezése
	.dw	LF705			; DOS_18h - Login vektor beolvasása
	.dw	LF70D			; DOS_19h - Implicit meghajtó beolvasása
	.dw	LF717			; DOS_1Ah - Diszk-átviteli cím beállítása
	.dw	LF71C			; DOS_1Bh - Helyfoglalási információ beolvasása
	.dw	LEF01			; DOS_1Ch - Nem használt funkció
	.dw	LEF01			; DOS_1Dh - Nem használt funkció
	.dw	LEF01			; DOS_1Eh - Nem használt funkció
	.dw	LEF01			; DOS_1Fh - Nem használt funkció
	.dw	LEF01			; DOS_20h - Nem használt funkció
	.dw	LF731			; DOS_21h - Véletlen elérésû olvasás
	.dw	LF74B			; DOS_22h - Véletlen elérésû írás
	.dw	LF762			; DOS_23h - Fájlméret beolvasása
	.dw	LF791			; DOS_24h - Véletlen rekordszám beállítása
	.dw	LEF01			; DOS_25h - Nem használt funkció
	.dw	LFA25			; DOS_26h - Blokk írás
	.dw	LFA22			; DOS_27h - Blokk olvasás
	.dw	LF74E			; DOS_28h - Véletlen elérésû rekord létrehozása
	.dw	LEF01			; DOS_29h - Nem használt funkció
	.dw	LEF9D			; DOS_2Ah - Dátum beolvasása
	.dw	LEFAC			; DOS_2Bh - Dátum beállítása
	.dw	LEFB0			; DOS_2Ch - Idõ beolvasása
	.dw	LEFB6			; DOS_2Dh - Idõ beállítása
	.dw	LF79A			; DOS_2Eh - Írás-ellenõrzés jelzõ beállítása / törlése
	.dw	LF7AE			; DOS_2Fh - Abszolút szektor olvasás
	.dw	LF7B1			; DOS_30h - Abszolút szektor írás
	.dw	LEF81			; DOS_80h - Befejezés hibakóddal
	.dw	LEF8B			; DOS_81h - Az elõzõ hiba kódjának beolvasása
	.dw	LEF73			; DOS_82h - Abort szubrutin definiálása
	.dw	LEF79			; DOS_83h - Diszk-hiba szubrutin definiálása
	.dw	LEEF5			; DOS_84h - VT-DOS verziószámainak beolvasása
	.dw	LEFEA			; DOS_85h - Karakter I/O átirányítása


;
;
;	DOS_82h - Abort szubrutin definiálása
;	in:  DE - Abort szubrutin címe
;	out:  A - 000h
;
LEF73:	ld	(LEEBE + 1),de		; cím közvetlen beírása egy CALL NZ,xxxx utasításba
	xor	a			; A reg.= 000h
	ret


;
;
;	DOS_83h - Diszk-hiba szubrutin definiálása
;	in:  DE - diszk-hiba szubrutin címe
;	out:  A - 000h
;
LEF79:	ld	(0E684h),de		; cím beírása a belsõ változóba
	xor	a			; A reg.= 000h
	ret


;
;
;	DOS_00h - Befejezés hiba nélkül
;	in:  -
;	out: -
;
LEF7F:	ld	b,000h			; hibakód = 000h


;
;
;	DOS_80h - Befejezés hibakóddal
;	in:   B - az átadandó hibakód
;	out:    -
;
LEF81:	ld	a,b
LEF82:	push	af
	xor	a
	ld	(LEEB3),a		; "RET" utasítás átírása "NOP"-ra a funkcióvégrehajtó fõrutin végén
	pop	af
	jp	LEE9B			; ugrás vissza a fõrutin befejezõ szakaszára, ahonnan az "Abort" rutin meghívására lép tovább


;
;
;	DOS_81h - Az elõzõ hiba kódjának beolvasása
;	in:     -
;	out:  B - hibakód
;
LEF8B:	ld	hl,0EE0Bh		; HL= hibakód címe
	ld	b,(hl)			; hibakód B-be
	xor	a
	ld	(hl),a			; hibakód törlése
	ret


;
; ------ nem hívott rutin ??? ------
;
LEF92:	call	LE2BF
	ld	a,01Ah			; funkciókód: rendszerváltozók beolvasása/beállítása
	call	LC02E
	jp	PG0ADR(LE2E3)


;
;
;	DOS_2Ah - Dátum beolvasása
;	in:  -
;	out:  A - a hét napja (0- vasárnap  1- hétfõ stb.)
;	      D - hónap (1..12)
;	      E - nap (1..31)
;	     HL - év (1980..2079)
;
LEF9D:	pop	bc			; közbensõ visszatérési cím és lementett DE paraméter kivétele a verembõl
	pop	bc
	ld	a,01Bh			; funkciókód: aktuális dátum beolvasása
	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	call	LC02E			; FISH funkció meghívása közvetlenül a floppy ROM-ban
	call	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra
	ld	a,c			; a hét napja A reg.-be
	ret				; visszatérés közvetlenül a hívóhoz


;
;
;	DOS_2Bh - Dátum beállítása
;	in:   D - hónap (1..12)
;	      E - nap (1..31)
;	     HL - év (1980..2079)
;	out:  A - hiba jelzése: 000h-> érvényes volt a dátum  0FFh-> nem volt érvényes
;
LEFAC:	ld	a,01Ch			; funkciókód: aktuális dátum beállítása
	jr	LEFB8			; ugrás a folytatásra


;
;
;	DOS_2Ch - Idõ beolvasása
;	in:  -
;	out:  D - másodperc (0..59)
;	      E - századmásodperc (0..99)
;	      H - óra (0..23)
;	      L - perc (0..59)
;
LEFB0:	pop	bc			; közbensõ visszatérési cím és lementett DE paraméter kivétele a verembõl
	pop	bc
	ld	a,01Dh			; funkciókód: aktuális idõ beolvasása
	jr	LEFB8			; ugrás a folytatásra


;
;
;	DOS_2Dh - Idõ beállítása
;	in:   D - másodperc (0..59)
;	      E - századmásodperc (0..99)
;	      H - óra (0..23)
;	      L - perc (0..59)
;	out:  A - hiba jelzése: 000h-> érvényes volt az idõ  0FFh-> nem volt érvényes
;
LEFB6:	ld	a,01Eh			; funkciókód: aktuális idõ beállítása
LEFB8:	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	call	LC02E			; FISH funkció meghívása közvetlenül a floppy ROM-ban
	call	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra
	add	a,0FFh			; 0FFh hozzáadása a hibakódhoz, ha volt hiba akkor CY=1
	sbc	a,a			; A reg.= 000h ha nem volt hiba, és A reg.= 0FFh ha volt hiba
	ret


;
; ------ nem hívott rutin ??? ------
;
LEFC5:	push	hl
	push	de
	ld	a,l
	ld	hl,0EFDDh		; HL= táblázatcím -1
	and	003h
	ld	e,d
	ld	d,000h
	add	hl,de
	sub	001h
	ld	a,(hl)
	bit	7,a
	jr	z,LEFDA
	adc	a,09Ch
LEFDA:	ld	b,a
	pop	de
	pop	hl
	ret


;
;	valamilyen adatok (12 bájt)
;
LEFDE:
	.db	01Fh, 080h, 01Fh, 01Eh, 01Fh, 01Eh, 01Fh, 01Fh, 01Eh, 01Fh, 01Eh, 01Fh


;
;
;	DOS_85h - Karakter I/O átirányítása
;	in:  DE - az új output FCB-re mutat, ha 0000h -> megmarad a régi
;	     HL - az új  input FCB-re mutat, ha 0000h -> megmarad a régi
;	out:  A - hibakód
;	     DE - az aktuális output FCB-re mutat
;	     HL - az aktuális  input FCB-re mutat
;
LEFEA:	push	de			; új output FCB címe a verembe
	ld	de,0EDABh		; DE= aktuális input FCB címe
	call	LF00A			; új FCB átmásolása az input FCB-be, ha nem nulla a címe
	ld	a,(0EDDBh)		; A reg.= aktuális output FCB elsõ bájtja
	or	a			; bájt vizsgálata
	ld	de,02DDBh		; DE= aktuális output FCB címe a 0.lapon lévõ U3 RAM-ban
	ld	a,00Dh			; funkciókód: fájl lezárása
	call	nz,LF890		; ha nem a képernyõ volt a kimenet, akkor a FISH funkció meghívása
	ld	d,0EDh			; DE= aktuális output FCB címe a 3.lapon
	pop	hl			; HL= az új output FCB címe
	push	de			; aktuális output FCB címe a verembe
	call	LF00A			; új FCB átmásolása az output FCB-be, ha nem nulla a címe
	pop	de			; DE= aktuális output FCB címe
	ld	hl,0EDABh		; HL= aktuális input FCB címe
	xor	a
	ret


;
;
;	FCB átmásolása a megfelelõ belsõ karakteres I/O FCB-be, ha nem nulla a címe
;	in:  DE - belsõ FCB címe
;	     HL - átmásolandó FCB címe
;	out: -
;
LF00A:	ld	a,h			; HL értékének vizsgálata
	or	l
	ret	z			; visszatérés ha HL= 0000h
	ld	bc,00030h		; 48 bájtot másol
	ldir				; FCB átmásolása
	ret


;
;
;	DOS_01h - Konzol input
;	in: -
;	out:  A - karakterkód
;	      B - 000h
;
LF013:	call	LF037			; karakter olvasása a billentyûzetrõl vagy a megnyitott fájlból
	push	af			; karakter mentése a verembe
	call	LF19E			; ASCII karakterkód ellenõrzése
	call	nc,LF156		; karakter kiírása a konzolra, ha a kód nem kisebb 020h-nál vagy feldolgozható vezérlõkód
	pop	af			; karakterkód A reg.-be
	ld	b,000h			; B= 000h
	ret


;
;
;	DOS_02h - Konzol output
;	in:   E - kiküldendõ karakter
;	out:  A - 000h
;	      B - 000h
;
LF021:	ld	a,e			; karakterkód A reg.-be
	call	LF156			; karakter kiírása a konzolra
	xor	a			; A reg.= 000h
	ld	b,a			; B= 000h
	ret


;
;
;	String kiírási ciklus eleje
;
LF028:	push	de			; karakterpozíció mentése
	ld	e,a			; kiírandó karakter E-be
	call	LF021			; DOS_02h - Konzol output funkció hívása
	pop	de			; karaktercím vissza DE-be
	inc	de			; cím növelése

;
;
;	DOS_09h - String output
;	in:  DE - karakterlánc címe (a string végét '$' jelzi)
;	out:  A - 000h
;	      B - 000h
;
LF02F:	ld	a,(de)			; aktuális karakter A reg.-be
	cp	024h
	jr	nz,LF028		; ugrás a következõ karakter kiírására, ha a karakter nem '$'
	xor	a			; A reg.= 000h
	ld	b,a			; B= 000h
	ret


;
;
;	DOS_08h - Konzol input echo nélkül
;	(karakter olvasása a billentyûzetrõl vagy fájlból)
;	in: -
;	out:  A - olvasott karakterkód
;	      B - B= 000h
;
LF037:	ld	a,(0EDABh)		; konzolbemeneti FCB elsõ bájtjának vizsgálata
	ld	c,a			; bájt C-be is (fájlbemenet esetén CTRL-Z és CTRL-C is ellenõrzi)
	or	a
	jp	nz,LF070		; ugrás, ha a konzolbemenet egy fájlból történik
	call	LF1CD			; karakter olvasása a billentyûzetrõl
	ld	b,000h
	ret


;
;
;	DOS_0Bh - Konzol állapot
;	in: -
;	out:  A - 000h -> nincs érvényes karakter  0FFh -> van érvényes karakter
;	      B - B= 000h
;
LF045:	call	LF1B0			; karakter olvasása a billentyûzetrõl várakozás nélkül
	ld	b,000h
	ret


;
;
;	DOS_06h - Közvetlen konzol I/O
;	in:   E - kiküldendõ karakter v. input kérés jelzése (ha E=0FFh)
;	out:  A - 000h v. olvasott karakter, ha híváskor E=0FFh volt
;	      B - 000h
;
LF04B:	ld	a,e			; E-ben adott paraméter vizsgálata
	inc	a
	jr	z,LF05D			; ugrás, ha input szükséges
	ld	a,(0EDDBh)		; konzolkimeneti FCB elsõ bájtjának vizsgálata
	or	a
	ld	a,e			; karakterkód A reg.-be
	jr	nz,LF098		; ugrás, ha a konzolkimenet fájlba van irányítva
	ld	c,a			; karakterkód C-be
	call	LE20C			; UPM CONOUT funkció hívása
	xor	a			; A reg.= 000h
	ld	b,a			; B= 000h
	ret
;
LF05D:	call	LE206			; UPM CONST funkció hívása (konzol állapot)
	ld	b,a
	ret	z			; visszatérés, ha nincs érvényes karakter


;
;
;	DOS_07h - Közvetlen konzol input
;	in:  -
;	out:  A - olvasott karakter
;	      B - 000h
;
LF062:	ld	a,(0EDABh)		; konzolbemeneti FCB elsõ bájtjának vizsgálata
	or	a
	ld	c,000h			; CTRL-Z és CTRL-C ellenõrzésének tiltása fájl bemenet esetére
	jr	nz,LF070		; ugrás, ha a konzolbemenet egy fájlból történik
	call	LE209			; UPM CONIN funkció hívása (konzol input)
	ld	b,000h			; B= 000h
	ret


;
;
;	Karakter olvasása, ha a konzolbemenet egy fájlból történik
;	in:   C - ha 000h, akkor nem ellenõrzi az olvasott karaktert CTRL-Z és CTRL-C -re
;	out:  A - olvasott karakter
;	      B - B= 000h (ha nem történt hiba)
;
LF070:	push	bc
	ld	de,02DABh		; DE= konzolbemenetként megnyitott FCB címe
	ld	ix,02C98h		; IX= cél memóriacím
	ld	bc,00001h		; BC= olvasandó bájtok száma
	ld	a,00Fh			; A reg.-be funkciókód: olvasás fájlból
	call	LF890			; FISH funkció meghívása
	pop	bc
	jr	nz,LF095		; ugrás, ha hiba történt
	ld	b,a			; B= 000h
	or	c
	ld	a,(0EC98h)		; beolvasott bájt A reg.-be
	ret	z			; visszatérés, ha nem volt valós FCB (?)
	cp	01Ah			; CTRL-Z kódjának ellenõrzése (fájlvég TXT fájloknál)
	jr	z,LF093			; ugrás, ha fájlvég jelet talált
	cp	003h			; CTRL-C kódjának ellenõrzése
	ret	nz			; visszatérés, ha nem az
	ld	a,092h			; hibakód: .CTRLC (CTRL-C-t nyomtak)
;
	.db	0C2h			; a következõ bájtokkal: "JP NZ,LEC3E" (elfedi A reg. betöltését)
;
LF093:	ld	a,0ECh			; hibakód: .EOF (End of file - fájl vége)
LF095:	jp	LEF82			; szubrutin befejezése az "Abort" rutinon keresztül


;
;
;	Karakter kiírása, ha a konzolkimenet fájlba történik
;	in:   A - karakterkód
;	out:  A - A= 000h (ha nem történt hiba)
;	      B - B= 000h (ha nem történt hiba)
;
LF098:	ld	(0EC98h),a		; fájlba írandó karakter letárolása
	ld	de,02DDBh		; DE= konzolkimenetként megnyitott FCB címe, ha U3 a 0. lapra van lapozva
	ld	ix,02C98h		; IX= átviteli cím U3-ban a 0. lapra lapozva
	ld	bc,00001h		; BC= átviteli hossz
	ld	a,010h			; A reg.= írás fájlba funkciókód
	call	LF890			; FISH funkció meghívása
	jr	nz,LF095		; ugrás, ha hiba történt
	ld	b,a			; B= 000h
	ret


;
;
;	DOS_03h - Segéd input
;	in: -
;	out:  A - beolvasott karakterkód
;	      B - 000h
;
LF0AE:	call	LE215			; UPM READER funkció hívása (soros input)
	ld	c,a			; olvasott karakter C-be
	call	LF204			; CTRL-ESC ellenõrzése
	ld	b,a			; B= 000h
	ld	a,c			; olvasott karakter A reg.-be
	ret


;
;
; 	DOS_04h - Segéd output
;	in:   E - kiküldendõ karakter
;	out:  A - 000h
;	      B - 000h
;
LF0B8:	ld	c,e			; karakterkód C-be
	call	LE212			; UPM PUNCH funkció hívása (soros output)
	call	LF204			; CTRL-ESC ellenõrzése
	ld	b,a			; B= A reg.= 000h
	ret


;
;
;	DOS_05h - Lista output
;	in:   E - kiküldendõ karakter
;	out:  A - 000h
;	      B - 000h
;
LF0C1:	call	LF0C8			; konzolkimenet a nyomtatóra
	ld	b,a			; B= 000h v. 0F5h
	ret	z			; visszatérés, ha nem történt hiba (ilyenkor B= 000h)
	jr	LF095			; egyébként visszatérés az "Abort" rutinon keresztül


;
;
;	Konzolkimenet a nyomtatóra
;	in:   E - karakterkód
;	out:  A - hibakód (0F5h v. 000h)
;	     ZF - ZF=0 -> volt CTRL-ESC
;
LF0C8:	ld	hl,(0EC9Ch)		; HL= nyomtató karakteres oszloppozíciója
	call	LF181			; oszloppozíció beállítása vezérlõkarakter esetén
	ld	(0EC9Ch),hl		; módosított oszloppozíció visszaírása
	ld	c,e			; kiküldendõ adatbájt C-be
	call	LE20F			; UPM LIST funkció meghívása (párhuzamos nyomtató output)


;
;
;	.STOP_FLAG értékének kiolvasása a floppy RAM-ból (CTRL-ESC megnyomásának vizsgálata)
;	in: -
;	out:  A - hibakód (0F5h v. 000h)
;	     ZF - ZF=0 -> volt CTRL-ESC
;
LF0D5:	di				; megszak. tiltása
	ld	a,0B8h			; U3,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	jp	PG0ADR(LF0DD)		; ugrás a 0. lapon a következõ utasításra
;
LF0DD:	ld	a,0F8h			; U3,U1,U2,EXT/IOMEM lapozás 
	out	(002h),a		; memórialapozás beállítása
	ld	hl,0DFF4h
	ld	a,(hl)			; A reg.= STOP_FLAG másolata (ha 0FFh: CTRL-ESC-t nyomtak)
	ld	(hl),000h
	or	a			; ZF beállítása a STOP_FLAG szerint
	ld	a,0B8h			; U3,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	jp	LF0EF			; ugrás a 3. lapon a következõ utasításra
;
LF0EF:	ld	a,0B0h			; U0,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	a,(0003Bh)		; A reg.= aktuális memórialapozás
	out	(002h),a		; memórialapozás beállítása
	ei				; megszak. engedélyezése
	ld	a,0F5h			; A reg.= .STOP hibakód (CTRL-ESC-et nyomtak)
	ret	nz			; visszatérés ha CTRL-ESC volt
	xor	a			; hibakód törlése és visszatérés
	ret


;
;
;	DOS_0Ah - Pufferelt sor-input
;	in:  DE - input puffer címe
;	out:  A - 000h
;	      B - 000h
;	     DE - input puffer címe
;
LF0FE:	push	de			; puffercím mentése
	ld	a,(0EDABh)		; konzolbemeneti FCB elsõ bájtjának vizsgálata
	or	a
	jr	nz,LF10A		; ugrás, ha a konzolbemenet egy fájlból történik
	call	LF23F			; pufferelt sor-input közvetlenül a billentyûzetrõl
	jr	LF144			; ugrás az utolsó RETURN karakter letárolására, ha a pufferben van még hely

;
LF10A:	ex	de,hl			; puffercím HL-be
	ld	b,(hl)			; puffer elsõ bájtja B-be (puffer hossza)
	ld	c,000h			; C számolja a beolvasott karaktereket
	inc	hl
	push	hl			; puffer második bájt címének mentése
LF110:	push	hl			; aktuális puffercím mentése
	push	bc			; karakterszámlálók mentése
	ld	c,0FFh			; CTRL-Z és CTRL-C -t is ellenõrizni fogja
	call	LF070			; karakter olvasása a konzolbemeneti fájlból
	pop	bc			; számlálók vissza
	pop	hl			; puffercím vissza
	or	a
	jr	z,LF110			; ismétlés, ha 000h karaktert olvasott
	cp	00Ah
	jr	z,LF110			; ismétlés, ha 00Ah (soremelés) karaktert olvasott
	cp	00Dh
	jr	z,LF13F			; ugrás, ha RETURN karaktert olvasott
	ld	e,a			; olvasott karakter E-be
	ld	a,b
	cp	c
	jr	z,LF134			; ugrás, ha betelt a puffer
	inc	c			; karakterszámláló növelése
	inc	hl			; puffercím növelése
	ld	(hl),e			; olvasott karakter tárolása
	ld	a,e			; karakter A reg.-be is
	push	hl			; regiszterek mentése
	push	bc
	call	LF156			; karakter kiírása a konzolra
	jr	LF13B			; ugrás a folytatásra
;
LF134:	push	hl			; regiszterek mentése
	push	bc
	ld	c,007h			; C= BEEP karakter kódja (hangjelzés)
	call	LE20C			; UPM CONOUT funkció hívása (konzol output)
LF13B:	pop	bc			; regiszterek vissza
	pop	hl
	jr	LF110			; ugrás a következõ karakter beolvasására
;
LF13F:	pop	hl			; HL= puffer második bájtjának címe
	ld	(hl),c			; beolvasott karakterszám tárolása
	call	LF156			; utolsó karakter kiírása a konzolra (RETURN)
LF144:	pop	hl			; HL= puffer kezdõcíme
	push	hl
	ld	a,(hl)			; A reg.= pufferhossz
	inc	hl
	cp	(hl)			; pufferhossz összehasonlítása a beolvasott karakterszámmal
	jr	z,LF152			; ugrás, ha betelt a puffer
	ld	e,(hl)			; olvasott karakterszám E-be
	ld	d,000h
	add	hl,de			; HL= pufferben letárolt utolsó karakter címe
	inc	hl			; HL most az utolsó karakter utánra mutat
	ld	(hl),00Dh		; RETURN karakter letárolása
LF152:	pop	de			; DE= puffer címe
	xor	a			; A reg.= 000h
	ld	b,a			; B= 000h
	ret


;
;
;	Karakter kiírása a konzolra
;	in:  A - ASCII karakterkód
;	out:   -
;
LF156:	cp	009h
	jr	nz,LF167		; ugrás, ha nem TAB karakter
LF15A:	ld	a,020h			; TAB kiírása szóközökkel
	call	LF167			; egy SPACE karakter kiírása
	ld	a,(0EC9Ah)		; oszloppozíció alsó bájtja A reg.-be
	and	007h			; 8-cal való osztás maradékának ellenõrzése
	jr	nz,LF15A		; ismétlés, amíg nem töltötte ki a TAB szélességet
	ret
;
LF167:	push	af			; karakterkód mentése
	call	LF1B0			; karakter olvasása a billentyûzetrõl várakozás nélkül (CTRL-ESC vizsgálata (?))
	pop	af
	ld	hl,(0EC9Ah)		; HL= oszloppozíció
	call	LF181			; oszloppozíció módosítása vezérlõkarakter esetén
	ld	(0EC9Ah),hl		; módosított oszloppozíció mentése
	ld	e,a			; karakterkód mentése E-be
	ld	a,(0EDDBh)		; konzolkimeneti FCB elsõ bájtjának vizsgálata
	or	a
	ld	a,e			; karakterkód vissza A reg.-be
	jp	nz,LF098		; karakter kiírása, ha a konzolkimenet fájlba van irányítva
	jp	LF225			; egyébként konzol kimenet a képernyõre és a nyomtatóra


;
;
;	Oszloppozíció módosítása vezérlõkarakter esetén
;	in:   A - karakterkód
;	     HL - oszloppozíció
;	out:  A - változatlan karakterkód
;	     HL - módosított oszloppozíció
;
LF181:	inc	hl
	cp	07Fh			; karakterkód ellenõrzése  !! ez a sor nincs a VT-DOS 1.2-ben
	jr	z,LF189			; ugrás, ha CTRL-DEL       !! ez a sor nincs a VT-DOS 1.2-ben
	cp	020h
	ret	nc			; visszatérés, ha nem kisebb 020h-nál
LF189:	dec	hl			; HL a belépéskori értékét tartalmazza
	ld	b,a			; karakterkód mentése B-be
	ld	a,h			; HL vizsgálata
	or	l
	ld	a,b			; karakterkód vissza A reg.-be
	ret	z			; visszatérés, ha HL=0000h volt (sor elején volt)
	dec	hl			; pozíció balra léptetése eggyel
	cp	008h
	ret	z			; visszatérés, ha DEL volt
	cp	07Fh
	ret	z			; visszatérés, ha CTRL-DEL volt
	inc	hl			; a további karakterek esetén az eredeti pozíció visszaállítása
	cp	00Dh
	ret	nz			; visszatérés, ha nem RETURN (kocsi vissza) karakter volt
	ld	hl,0000h		; oszloppozíció a sor elejére
	ret


;
;
;	ASCII karakterkód ellenõrzése
;	in:   A - karakterkód
;	out:  A - megörzõdik
;	     ZF - ZF=1 ha a karakterkód egy vezérlõkarakter
;	     CY - CY=1 ha a karakterkód kisebb 020h-nál
;	
LF19E:	cp	00Dh			; RETURN
	ret	z
	cp	00Ah			; LF (soremelés)
	ret	z
	cp	009h			; TAB
	ret	z
	cp	008h			; DEL
	ret	z
	cp	07Fh			; BACK SPACE
	ret	z
	cp	020h			; SPACE
	ret


;
;
;	Karakter olvasása a billentyûzetrõl várakozás nélkül
;	in: -
;	out:  A - 000h -> nincs érvényes karakter  0FFh -> van érvényes karakter
;
LF1B0:	ld	hl,0EC99h		; billentyûzetrõl olvasott karakterkód ellenõrzése
	ld	a,(hl)
	or	a
	jr	nz,LF1C8		; ugrás, ha van valós karakter
	call	LE206			; CONST - konzol állapot beolvasása
	jp	z,LF204			; ugrás a CTRL-ESC ellenõrzésére, ha nincs érvényes bejövõ karakter
	call	LE209			; CONIN - konzol input
	call	LF1DD			; karakterkód szûrése, speciális vezérlõkódok végrehajtása
	or	a
	ret	z			; visszatérés, ha végrehajtott vezérlõkód volt
	ld	(0EC99h),a		; karakterkód mentése
LF1C8:	call	LF204			; CTRL-ESC ellenõrzése (ha volt, akkor már nem tér vissza)
	dec	a			; A reg.= 0FFh
	ret


;
;
;	Karakter olvasása a billentyûzetrõl
;	(ha vezérlõ kódot olvas, azt végrehajtja, majd várakozik egy újabb gombnyomásra)
;	in: -
;	out:  A - olvasott karakterkód
;
LF1CD:	ld	hl,0EC99h
	ld	a,(hl)
	ld	(hl),000h
LF1D3:	or	a			; A reg. vizsgálata
	ret	nz			; visszatérés, ha A reg. tartalma nem nulla (használható karakter)
	call	LE209			; UPM CONIN funkció meghívása
	call	LF1DD			; karakterkód szûrése, speciális vezérlõkódok végrehajtása
	jr	LF1D3			; ismétlés, amíg nem olvasott be egy használható karaktert


;
;
;	Karakterkód szûrése
;	(kiszûrt kódok, amiket értelmez és végrehajt: CTRL-ESC, CTRL-P, CTRL-C, CTRL-S)
;	in:  A - karakterkód
;	out: A - megszûrt karakterkód (kiszûrt karakter esetén 000h)
;
LF1DD:	push	af
	call	LF204			; CTRL-ESC lenyomásának vizsgálata (ha lenyomták, akkor ide már nem tér vissza)
	pop	af
	cp	010h			; karakterkód ellenõrzése
	jr	z,LF1FA			; ugrás, ha CTRL-P (nyomtató be/ki kapcsolása)
	cp	003h
	jr	z,LF1F5			; ugrás, ha CTRL-C (folytatás)
	cp	013h
	ret	nz			; visszatérés, ha nem CTRL-S (szünet)
	call	LE209			; UPM CONIN funkció meghívása
	cp	003h
	ld	a,000h			; visszaadott karakterkód: 000h
	ret	nz			; visszatérés, ha nem CTRL-C (folytatás)
LF1F5:	ld	a,092h			; hibakód: .CTRLC (CTRL-C -t nyomtak)
	jp	LEF82			; funkció befejezése az "Abort" szubrutinon keresztül
;
LF1FA:	ld	a,(0EC97h)		; flag bájt A reg.-be
	xor	020h			; nyomtató bit invertálása
	ld	(0EC97h),a
	xor	a			; visszaadott karakterkód: 000h
	ret


;
;
;	CTRL-ESC ellenõrzése
;	(csak akkor tér vissza a hívó rutinhoz, ha nem nyomtak CTRL-ESC-et)
;	in:  -
;	out: -
;
LF204:	call	LF0D5			; CTRL-ESC megnyomásának vizsgálata
	ret	z			; visszatérés, ha nem volt CTRL-ESC
	jp	LEF82			; program befejezése az "Abort" szubrutin meghívásával


;
;
; ------ nem hívott rutin ??? ------
;
LF20B:	cp	009h
	jr	nz,LF21C
LF20F:	ld	a,020h
	call	LF21C
	ld	a,(0EC9Ah)
	and	007h
	jr	nz,LF20F
	ret
;
LF21C:	ld	hl,(0EC9Ah)
	call	LF181
	ld	(0EC9Ah),hl



;
;
;	Konzol kimenet a képernyõre és a nyomtatóra is, ha engedélyezett
;	in:   A - karakterkód
;	out:  -
;
LF225:	ld	c,a			; karakterkód C-be is
	ld	hl,0EC97h		; HL= flag bájt címe
	bit	5,(hl)
	jr	z,LF23C			; ugrás, ha a konzolkimenet nem engedélyezett a nyomtatóra
	push	hl			; flagbájt címének mentése
	push	bc			; karakterkód mentése
	ld	e,a			; karakterkód E-be
	call	LF0C8			; konzolkimenet a nyomtatóra
	pop	bc			; C = karakterkód
	pop	hl			; HL= flag bájt címe
	jr	z,LF23C			; ugrás, ha nem történt hiba
	res	5,(hl)			; nyomtatókimenet tiltása
	jp	LEF82			; befejezés hiba nélkül
;
LF23C:	jp	LE20C			; ugrás az UPM-es CONOUT funkcióra


;
;
;	Pufferelt sor-input közvetlenül a billentyûzetrõl
;	in:   DE - input puffer címe
;	out:  -
;
LF23F:	inc	de			; puffercím növelése
	xor	a
	ld	(de),a			; olvasott karakterek számának nullázása
	dec	de			; DE ismét a puffer elejére mutat
	ld	(0ECAAh),a		; változó nullázása
LF246:	push	de			; felhasználói puffercím elmentése
	call	LF316			; sor beolvasása a felhasználói pufferbe
	pop	de			; DE= felhasználói puffercím
	dec	a
	jr	z,LF297			; ugrás, ha kurzor fel volt (elõzõ sor a belsõ pufferbõl)
	dec	a
	jr	z,LF2B5			; ugrás, ha kurzor le (következõ sor a belsõ pufferbõl)
	inc	de
	ld	a,(de)			; A reg.= beolvasott karakterek száma
	or	a
	ret	z			; visszatérés, ha egy karaktert sem olvasott
	ld	b,a
	ld	(0ECA7h),a		; olvasott hossz mentése
	ld	a,(0ECAAh)		; A reg.= legutóbb a belsõ sorpufferbõl felhasznált szöveg hossza
	or	a
	jr	z,LF275			; ugrás, ha nem volt a pufferbõl szöveg kimásolva a szerkesztõmezõbe
	push	de			; felhasználói puffercím mentése
	push	bc			; olvasott karakterszám mentése
	ld	hl,(0ECA3h)		; HL= a legutóbb begépelt szöveg címe a belsõ pufferben
LF264:	inc	de
	ld	a,(de)			; karakterek összehasonlítása a két pufferben
	cp	(hl)
	jr	nz,LF271		; ugrás, ha nem azonosak
	call	LF2F2			; sorpuffer aktuális címének növelése (cirkuláris puffer)
	djnz	LF264			; ismétlés az olvasott hosszon
	ld	a,(hl)			; utolsó karakter vizsgálata a belsõ pufferben
	cp	00Dh			; sorelválasztó karakter ? (vége a sornak)
LF271:	pop	bc			; B = ismét az olvasott karakterek száma
	pop	de			; DE= felhasználói puffercím
	jr	z,LF289			; ugrás, ha a két puffer tartalma megegyezett
LF275:	ld	hl,(0ECA5h)		; HL= elsõ szabad hely címe a belsõ sorpufferben
LF278:	inc	de
	ld	a,(de)			; puffer tartalmának átmásolása a saját belsõ pufferbe
	ld	(hl),a
	call	LF2F2			; cirkuláris sorpuffer aktuális címének növelése
	djnz	LF278
	ld	a,(hl)			; szöveg utáni korábbi karakter A reg.-be
	ld	(hl),00Dh		; sorelválasztó karakter elhelyezése
	call	LF2F2			; cirkuláris sorpuffer aktuális címének növelése
	ld	(0ECA5h),hl		; elsõ szabad hely címének frissítése
LF289:	ld	(0ECA3h),hl		; legutóbb begépelt szöveg címének mentése
LF28C:	cp	00Dh			; a félig felülírt korábbi szöveget kitörli teljesen
	ret	z			; visszatérés, ha már üres területre/ a korábbi szöveg végére ért
	ld	a,(hl)			; korábbi karakter A reg.-be
	ld	(hl),00Dh		; törlési érték beírása
	call	LF2F2			; cirkuláris sorpuffer aktuális címének növelése
	jr	LF28C			; ismétlés, amíg a szövegmaradvány tart


;
;
;	Kurzor fel (elõzõ sor a belsõ pufferbõl)
;	in:  DE - a felhasználó input pufferére mutat
;	out: DE - megõrzõdik
;
LF297:	ld	a,(0ECA7h)		; A reg.= legutóbb a sorpufferbe másolt szöveg hossza
	or	a
	jr	z,LF246			; ugrás, ha nincs még egy sor sem a belsõ pufferben
	ld	hl,(0ECA3h)		; HL= a legutóbb begépelt szöveg kezdõcíme
LF2A0:	call	LF304			; a cirkuláris sorpuffer aktuális címének csökkentése
	ld	a,(hl)			; elõzõ karakter vizsgálata
	cp	00Dh
	jr	z,LF2A0			; ugrás, ha üres hely karakter
LF2A8:	call	LF304			; a cirkuláris sorpuffer aktuális címének csökkentése
	ld	a,(hl)			; karakter vizsgálata
	cp	00Dh
	jr	nz,LF2A8		; ismétlés, amíg meg nem találta az elõzõ szöveg elejét
	call	LF2F2			; HL-t a szöveg elsõ karakterére állítja
	jr	LF2CF			; ugrás a folytatásra

;
;
;	Kurzor le (következõ sor a belsõ pufferbõl)
;	in:  DE - a felhasználó input pufferére mutat
;	out: DE - megõrzõdik
;
LF2B5:	ld	a,(0ECA7h)		; A reg.= legutóbb a sorpufferbe másolt szöveg hossza
	or	a
	jr	z,LF246			; ugrás, ha nincs még egy sor sem a belsõ pufferben
	ld	hl,(0ECA3h)		; HL= a legutóbb begépelt szöveg kezdõcíme
LF2BE:	ld	a,(hl)			; karakter vizsgálata
	cp	00Dh
	call	LF2F2			; puffercím növelése
	jr	nz,LF2BE		; ismétlés, amíg az utoljára begépelt szöveg végére nem ért
	scf				; CY=1 -> a következõ címnövelést átlépi
LF2C7:	call	nc,LF2F2		; puffercím növelése (ha CY=0)
	ld	a,(hl)
	cp	00Dh
	jr	z,LF2C7			; ismétlés, amíg meg nem találta a következõ szöveg elejét
LF2CF:	ld	(0ECA3h),hl		; cím mentése, mint a legutoljára begépelt szöveg címe
	push	de			; felhasználói puffer címének mentése
	ld	a,(de)
	ld	b,a			; B= felhasználói puffer hossza
	inc	de
	inc	de
	ld	c,0FFh			; C= átmásolt karakterek
LF2D9:	ld	a,(hl)			; szöveg átmásolása a belsõ pufferbõl a felhasználói pufferbe
	ld	(de),a
	inc	c
	call	LF2F2			; a cirkuláris sorpuffer aktuális címének növelése
	cp	00Dh			; legutóbb átmásolt karakter vizsgálata
	inc	de			; DE= felhasználói puffer következõ címe
	jr	z,LF2E7			; ugrás, ha a másolandó szöveg végére ért
	djnz	LF2D9			; szöveg másolása, amíg a felhasználói puffer be nem telik
	inc	c			; átmásolt karakterek számának növelése
LF2E7:	pop	de			; DE ismét a felhasználói puffer elejére mutat
	inc	de
	ld	a,c
	ld	(de),a			; pufferben lévõ karakterek számának beállítása
	dec	de			; DE ismét a felhasználói puffer elejére mutat
	ld	(0ECAAh),a		; karakterszám a változóba is
	jp	LF246			; ugrás a felhasználói puffer szerkesztésére


;
;
;	Cirkuláris sorpuffer aktuális címének növelése
;	in:   HL - a belsõ sorpuffer aktuális címe
;	out:  HL - eggyel megnövelt cím, vagy a cirkuláris puffer eleje, ha már a végénél tartott
;
LF2F2:	push	af
	push	de
	ld	de,0EDA9h		; DE= utolsó bájt címe a belsõ sorpufferben
	or	a
	sbc	hl,de
	add	hl,de
	inc	hl			; sorpuffer aktuális címének növelése
	jr	nz,LF301		; ugrás, ha még nem ért a végére
	ld	hl,0ECABh		; HL a belsõ sorpuffer elejére mutat
LF301:	pop	de
	pop	af
	ret


;
;
;	Cirkuláris sorpuffer aktuális címének csökkentése
;	in:   HL - a belsõ sorpuffer aktuális címe
;	out:  HL - eggyel csökkentett cím, vagy a cirkuláris puffer vége, ha már az elejénél tartott
;
LF304:	push	af
	push	de
	ld	de,0ECABh		; DE= elsõ bájt címe a belsõ sorpufferben
	or	a
	sbc	hl,de
	add	hl,de
	dec	hl			; sorpuffer aktuális címének csökkentése
	jr	nz,LF313		; ugrás, ha még nem ért az elejére
	ld	hl,0EDA9h		; HL a belsõ sorpuffer végére mutat
LF313:	pop	de
	pop	af
	ret


;
;
;	Egy sor szerkesztése és beolvasása a pufferbe
;	in:  DE - puffer kezdõcíme
;	out:  A - vezérlés a belsõ sorpuffer-kezelõnek: 0-> RETURN volt  1-> kurzor fel  2-> kurzor le
;
LF316:	ld	hl,(0EC9Ah)		; HL= karakteres oszloppozíció a képernyõn
	ld	(0EC9Eh),hl		; a szerkesztõ mezõ kezdõ oszloppozíciója (bal széle)
	ld	(0ECA8h),hl		; aktuális szerkesztési oszloppozíció(?)
	ex	de,hl			; puffer kezdõcíme HL-be
LF320:	ld	c,(hl)			; C= puffer hossza
	inc	hl
	ld	(0ECA1h),hl		; puffer második bájt címének mentése
	ld	a,(hl)			; A reg.= pufferben már benne lévõ karakterek száma (pl. kurzor fel/le után belemásolt korábbi szövegek)
	or	a
	ld	b,a			; karakterek száma B-be is
	jr	z,LF330			; ugrás, ha még üres a puffer
	inc	hl
	call	LF4BD			; karakterek kiírása a konzolra a pufferbõl
	dec	hl
	ld	a,b
LF330:	ld	(0ECA0h),a		; karakterek számának mentése
LF333:	ld	de,LF333
	push	de			; köztes visszatérési cím a verembe (0F333h)
	push	bc			; B = a pufferben lévõ karakterek száma  C= puffer hossza
	push	hl
	ld	hl,0ECA0h
	ld	a,(hl)			; A reg.= pufferbe kezdéskor (?) bentlévõ karakterek száma
	cp	b
	jr	nc,LF341		; ugrás, ha még nem lépte túl 
	ld	(hl),b			; új érték beírása
LF341:	call	LF1CD			; karakter olvasása a billentyûzetrõl
	pop	hl
	pop	bc
	or	a
	ret	z			; visszatérés LF333-ra, ha az olvasott karakterkód 000h
	cp	00Dh
	jp	z,LF49C			; ugrás, ha RETURN karaktert olvasott
	cp	00Ah
	ret	z			; visszatérés LF333-ra, ha soremelés karaktert olvasott
	cp	01Dh
	jp	z,LF419			; ugrás, ha kurzor balra
	cp	01Ch
	jp	z,LF3FD			; ugrás, ha kurzor jobbra
	cp	008h
	jr	z,LF360			; ugrás, ha DEL
	cp	07Fh
LF360:	jp	z,LF458			; ugrás, ha DEL vagy CTRL-DEL
	cp	0EFh
	jp	z,LF45F			; ugrás, ha SHIFT-DEL
	cp	0ECh
	jp	z,LF3D6			; ugrás, ha INS
	cp	01Bh
	jr	z,LF37B			; ugrás, ha ESC
	cp	015h
	jr	z,LF37B			; ugrás, ha CTRL-U (UPM : törli az éppen beírás alatt álló sort)
	cp	018h
	jr	z,LF37B			; ugrás, ha CTRL-X (UPM : törli az éppen beírás alatt álló sort)
	cp	019h
LF37B:	jp	z,LF495			; ugrás, ha CTRL-Y (MOPS: törli az éppen beírás alatt álló sort)
	cp	01Eh
	jp	z,LF4AF			; ugrás, ha kurzor fel
	cp	01Fh
	jp	z,LF4B6			; ugrás, ha kurzor le
	cp	0E5h
	jp	z,LF408			; ugrás, ha SHIFT-balra
	cp	0E4h
	jp	z,LF40F			; ugrás, ha SHIFT-jobbra
	ld	e,a			; karakterkód E-be
	ld	a,b			; A reg.= pufferbe eddig beolvasott karakterek száma
	cp	c			; összehasonlítás a puffer hosszával
	jr	z,LF3CC			; ugrás, ha betelt a puffer
	inc	hl			; HL a következõ karakter tárolási címére mutat
	ld	a,(0ECA0h)		; A reg.= eddig elért maximális szöveghossz
	cp	b
	jr	z,LF3C5			; ugrás, ha a szöveg végére kerül a karakter
	ld	a,(hl)			; felülírandó karakter A reg.-be
	ld	(hl),e			; új karakter tárolása
	call	LF19E			; A reg.-ben lévõ ASCII karakterkód ellenõrzése
	jr	c,LF3BE			; ugrás, ha a karakterkód kisebb 020h-nál
	jr	nz,LF3AB		; ugrás, ha nem feldolgozható vezérlõkarakter
	cp	020h
	jr	nz,LF3BE		; ugrás, ha nem szóköz
LF3AB:	ld	a,e			; új karakterkód A reg.-be
	call	LF19E			; A reg.-ben lévõ ASCII karakterkód ellenõrzése
	jr	c,LF3BE			; ugrás, ha a karakterkód kisebb 020h-nál
	jr	nz,LF3B7		; ugrás, ha nem feldolgozható vezérlõkarakter
	cp	020h
	jr	nz,LF3BE		; ugrás, ha nem szóköz
LF3B7:	inc	b			; karakterek számának növelése
	call	LF4FD			; karakter kiírása a konzolra, a nem feldolgozott vezérlõkaraktereket '^' elõjellel és eltolt értékkel
	jp	LF515			; visszatérés LF333-ra az aktuális oszloppozíció ellenõrzése után
;
LF3BE:	call	LF4CD			; a kijelzett és szerkesztési pozíció közötti helyek kitöltése szóközzel
	inc	b			; karakterek számának növelése
	jp	LF41D			; ugrás a konzol kurzorpozíciójának kiigazítására
;
LF3C5:	cp	c			; összehasonlítás a puffer hosszával
	jr	nc,LF3CC		; ugrás, ha betelt a puffer
	ld	(hl),e			; karakter tárolása
	ld	a,e			; új karakterkód A reg.-be is
	jr	LF3B7
;
LF3CC:	push	bc			; regiszterek mentése
	push	hl
	ld	c,007h			; C= BEEP karakter kódja (hangjelzés)
	call	LE20C			; UPM CONOUT funkció hívása (konzol output)
	pop	hl			; regiszterek visszaállítása
	pop	bc
	ret				; vissza LF333-ra

;
;
;	Szerkesztõ-mûveletek végrehajtása
;
;

;
;	INS végrehajtása
;	in:   B - pufferen belüli aktuális pozíció (ide szúr be egy szóközt)
;	      C - puffer hossza
;	     HL - aktuális pufferpozíció memóriacíme
;	out: -
;
LF3D6:	ld	a,(0ECA0h)		; A reg.= beolvasott karakterek száma
	cp	c
	jr	nc,LF3CC		; ugrás a BEEP kiküldésére, ha nincs már hely a pufferben
	ld	e,020h			; E= szóköz kódja
	push	hl			; regiszterek mentése
	push	de
	push	bc
	inc	a			; pufferben lévõ karakterszám növelése
	ld	(0ECA0h),a		; érték visszaírása a változóba is
	dec	a
	sub	b			; A reg.= az aktuális karakterpozíció után álló karakterek száma
	jr	z,LF3F2			; ugrás, ha a puffer utolsó karakterén áll
	ld	c,a
	ld	b,000h
	add	hl,bc			; HL a pufferen utolsó karakterére mutat
	ld	d,h
	ld	e,l
	inc	de			; DE az utolsó karakter utáni címre mutat
	lddr				; karakter hátrébb mozgatása
LF3F2:	pop	bc			; regiszterek helyreállítása
	pop	de
	pop	hl
	inc	hl			; HL a beszúrt karakter címére mutat
	ld	(hl),e			; szóköz beírása az új pozícióba
	call	LF4CD			; szóköz beszúrása a konzolon is
	jp	LF41D			; ugrás a konzol kurzorpozíciójának kiigazítására

;
;	Kurzor jobbra
;	in:   B - pufferen belüli aktuális pozíció
;	     HL - aktuális pufferpozíció memóriacíme
;	out: -
;
LF3FD:	ld	a,(0ECA0h)		; A reg.= beolvasott karakterek száma
	cp	b
	ret	z			; visszatérés, ha az utolsó karakternél van a kurzor
	inc	hl			; HL= puffer következõ memóricíme
	inc	b
	ld	a,(hl)
	jp	LF4FD			; karakter kiírása a konzolra, majd visszatérés a hívóhoz

;
;	SHIFT-balra (sor elejére ugrik)
;	in:   B - pufferen belüli aktuális pozíció
;	     HL - aktuális pufferpozíció memóriacíme
;	out: -
;
LF408:	ld	a,b
	or	a
	ret	z			; visszatérés, ha már a sor elején van a kurzor
	ld	b,000h			; aktuális pozíció = 0
	jr	LF41D			; ugrás a befejezésre

;
;	SHIFT-jobbra (sor végére ugrik)
;	in:   B - pufferen belüli aktuális pozíció
;	     HL - aktuális pufferpozíció memóriacíme
;	out: -
;
LF40F:	inc	hl
	call	LF4CD			; kurzort a sor végére viszi
	ld	a,(0ECA0h)		; A reg.= pufferben lévõ karakterek száma
	ld	b,a			; B = az utolsó karakter sorszáma
	jr	LF41D			; ugrás a befejezésre

;
;
;	Kurzor balra
;	in:   B - pufferen belüli aktuális pozíció
;	     HL - aktuális pufferpozíció memóriacíme
;	out:  B - új aktuális pozíció
;	     HL - az új pozíciónak megfelelõ memóriacím
;
LF419:	ld	a,b
	or	a
	ret	z			; visszatérés, ha már a sor elején van a kurzor
	dec	b			; pufferen belüli pozíció csökkentése

;
;
;	A pufferben az aktuális szerkesztõ pozíció elõtt (balra) lévõ szöveg
;	hosszának kiszámítása és a konzol kurzorpozíció hozzáigazítása (balra léptetése)
;	in:   B - pufferen belüli aktuális pozíció
;	out:  B - u.a. mint belépéskor
;	     HL - a pozíciónak megfelelõ puffercím
;
LF41D:	ld	hl,(0ECA1h)		; HL= a puffer +1 címre mutat
	ld	de,(0EC9Eh)		; DE= a szerkesztõ mezõ kezdõ oszloppozíciója (bal széle)
	push	bc			; aktuális pufferen belüli pozíció mentése
	inc	b			; pozíció + 1 karaktert fog végignézni
	jr	LF440
;
LF428:	inc	hl			; HL a következõ karakterre mutat
	ld	a,(hl)			; A reg.= karakter a pufferbõl
	cp	009h
	jr	nz,LF439		; ugrás, ha nem TAB
	ld	a,e			; A reg.= oszloppozíció alsó bájtja
	add	a,008h			; tabulálási méret hozzáadása (8 karakter)
	jr	nc,LF434		; ugrás, ha nincs átvitel a felsõ bájtra
	inc	d			; felsõ bájt növelése
LF434:	and	0F8h			; oszloppozíció kerekítése a legközelebbi TAB pozícióra
	ld	e,a			; új pozíció DE-be
	jr	LF440			; ugrás a következõ karkater feldolgozására
;
LF439:	call	LF19E			; A reg.-ben lévõ ASCII karakterkód ellenõrzése
	inc	de			; oszloppozíció növelése
	jr	nc,LF440		; ugrás, ha 020h-nál nem kisebb vagy feldolgozható vezérlõkarakter
	inc	de			; oszloppozíció további növelése (^ + karakter formában írja ki)
LF440:	djnz	LF428			; ismétlés a B-ben megadott számú karakterre
	push	hl			; puffer-pozíció mentése
	ld	hl,(0EC9Ah)		; HL= karakteres oszloppozíció a képernyõn
	or	a
	sbc	hl,de			; oszloppozíciók összehasonlítása
	jr	z,LF455			; ugrás, ha a számolt és tényleges oszloppozíció megegyezik
LF44B:	ld	a,008h			; DEL karakter kiírása (konzol karakterpozíció visszaléptetése balra)
	call	LF4FD			; karakter kiírása a konzolra
	dec	hl			; különbség csökkentése
	ld	a,h
	or	l
	jr	nz,LF44B		; ismétlés az oszloppozíciók különbségének megfelelõ számban
LF455:	pop	hl
	pop	bc
	ret


;
;
;	DEL vagy CTRL-DEL
;
LF458:	ld	a,b			; aktuális pozíció vizsgálata
	or	a
	ret	z			; visszatérés, ha a puffer elején áll
	dec	b			; pozíció csökkentése
	call	LF41D			; csökkentés a konzolon is (eddig u.a. mint a 'kurzor balra')

;
;
;	SHIFT-DEL
;	in:   B - pufferen belüli aktuális pozíció
;	     HL - aktuális pufferpozíció memóriacíme
;	out:  B - pufferen belüli új pozíció
;	     HL - a pozíciónak megfelelõ puffercím
;
LF45F:	ld	a,(0ECA0h)		; A reg.= eddigi maximális szerkesztési hossz
	cp	b
	ret	z			; visszatérés, ha a szerkesztett szöveg végén állt
	dec	a
	ld	(0ECA0h),a		; szöveghossz csökkentése és tárolása
	sub	b			; A reg.= az aktuális pozíció és a szöveg vége közötti karakterek száma
	jr	z,LF478			; ugrás, ha a végén áll
	push	bc			; aktuális pozíciók a verembe
	push	hl
	ld	c,a			; BC= a jobbra lévõ karakterek száma
	ld	b,000h
	inc	hl
	ld	d,h			; DE az elsõ jobbra lévõ karakterre mutat
	ld	e,l
	inc	hl			; HL a kettõvel elõbbire
	ldir				; szövegrészlet balra másolása
	pop	hl
	pop	bc
LF478:	inc	hl			; aktuális pufferpozíció növelése
	call	LF4CD			; jobbra lévõ szövegrészlet kiírása, konzol igazítása szóközökkel
	dec	hl			; aktuális pufferpozíció csökkentése
	jp	LF41D			; igazítás DEL karakterekkel, majd kész


;
;
;	Input puffer törlése és alaphelyzetbe állítása
;	in:   B - pufferen belüli aktuális pozíció
;	out:  B - pufferen belüli új pozíció (000h)
;	     HL - az input puffer elejére mutat
;
LF480:	xor	a
	cp	b			; aktuális pozíció vizsgálata
	ld	b,a			; aktuális pozíció nullázása
	call	nz,LF41D		; ha nem a puffer elején állt, akkor az aktuális oszloppozíciót oda állítja, és DEL karakterekkel törli a konzolt
	call	LF4F8			; konzol kurzor jobbra igazítása
	ld	b,000h
	call	LF41D			; konzol kurzor balra igazítása
	ld	hl,(0ECA1h)		; felhasználói input puffer cím + 1
	ld	(hl),000h		; pufferben lévõ karakterek száma = 000h
	dec	hl			; HL a puffer elejére mutat
	ret

;
;
;	Törli az éppen beírás alatt álló sort (ESC, CTRL-U, CTRL-X, CTRL-Y)
;
LF495:	call	LF480			; input puffer törlése és alaphelyzetbe állítása
	pop	de			; köztes cím (LF333) kivétele a verembõl
	jp	LF320			; ugrás a puffer szerkesztõ rutin elejére


;
;
;	RETURN karakter után
;	in: -
;	out:  A - 000h
;
LF49C:	inc	hl
	call	LF4CD			; ??? a kijelzett és szerkesztési pozíció közötti helyek kitöltése szóközzel
	ld	hl,(0ECA1h)
	ld	a,(0ECA0h)
	ld	(hl),a
	ld	a,00Dh
	call	LF4FD
	pop	hl			; köztes visszatérési cím kivétele a verembõl
	xor	a			; A reg.= 000h
	ret				; vissza a hívóhoz


;
;
;	Kurzor fel karakter után
;	in: -
;	out:  A - 001h
;
LF4AF:	pop	hl			; köztes visszatérési cím kivétele a verembõl
	call	LF480			; input puffer törlése és alaphelyzetbe állítása
	ld	a,001h
	ret				; vissza a hívóhoz


;
;
;	Kurzor le karakter után
;	in: -
;	out:  A - 002h
;
LF4B6:	pop	hl			; köztes visszatérési cím kivétele a verembõl
	call	LF480			; input puffer törlése és alaphelyzetbe állítása
	ld	a,002h
	ret				; vissza a hívóhoz


;
;
;	Karakterek kiírása a konzolra pufferbõl
;	in:   B - kiírandó karakterszám
;	     HL - puffercím
;	out:  B - megörzõdik
;	     HL - az utolsó kiírt karakter puffercíme utánra mutat
;
LF4BD:	push	bc			; B mentése
	inc	b			; karakterszámláló növelése, ha esetleg 0 lenne
	jr	LF4C9			; ugrás a ciklus tesztfeltételére
;
LF4C1:	ld	a,(hl)			; A reg.= kiírandó karakter
	call	LF4FD			; karakter kiírása a konzolra, a vezérlõkaraktereket '^' elõjellel
	call	LF515			; aktuális oszloppozíció összehasonlítása a képernyõ pozícióval és korrigálás, ha kisebb nála
	inc	hl			; puffermutató növelése
LF4C9:	djnz	LF4C1			; az összes karakter kiírása a pufferbõl
	pop	bc			; B visszaállítása
	ret

;
;
;	Puffer aktuális szerkesztési pozíciójától jobbra esõ karakterek kiírása,
;	majd a kijelzett és szerkesztési pozíció közötti helyek kitöltése szóközzel (?)
;	in:   -
;	out:  -
;
LF4CD:	push	bc			; regiszterek mentése
	push	de
	push	hl
	ld	a,(0ECA0h)		; A reg.= pufferben lévõ karakterek száma
	sub	b			; az aktuális karakterpozíció kivonása
	ld	b,a			; B= az aktuális pozíció után álló karakterek száma
	call	LF4BD			; karakterek kiírása a konzolra a pufferbõl
LF4D8:	ld	de,(0EC9Ah)		; DE= karakteres oszloppozíció a képernyõn
	ld	hl,(0ECA8h)		; HL= aktuális szerkesztési oszloppozíció
	or	a
	sbc	hl,de
	jr	z,LF4F4			; ugrás, ha az aktuális képernyõpozíció a sor végével megegyezik
	jr	c,LF4F4			; ugrás, ha sor vége után van
LF4E6:	ld	a,020h			; A reg.= szóköz kódja
	call	LF4FD			; szóköz kiírása a konzolra
	dec	hl
	ld	a,h
	or	l
	jr	nz,LF4E6		; ismétlés a megfelelõ számú szóköz beszúrásáig
	ld	(0ECA8h),de		; aktuális pozíció frissítése
LF4F4:	pop	hl			; regiszterek helyreállítása
	pop	de
	pop	bc
	ret


;
;
;	A kijelzett és szerkesztési pozíció közötti helyek kitöltése szóközzel
;	in:   -
;	out:  -
;
LF4F8:	push	bc
	push	de
	push	hl
	jr	LF4D8

;
;
;	Karakter kiírása a konzolra, a nem feldolgozható vezérlõkaraktereket '^' elõjellel és eltolt értékkel
;	(feldolgozható: RETURN, LF (soremelés), TAB, DEL, BACK SPACE (07Fh))
;	in:   A - karakterkód
;	out:  BC,DE,HL - megõrzõdik
;
LF4FD:	push	bc			; regiszterek mentése
	push	de
	push	hl
	call	LF19E			; ASCII karakterkód ellenõrzése
	jr	nc,LF50E		; ugrás, ha nem kisebb 020h-nál vagy feldolgozható vezérlõkarakter
	push	af
	ld	a,05Eh			; A reg.= '^'
	call	LF156			; karakter kiírása a konzolra
	pop	af
	add	a,040h			; A reg.= A reg. + 64
LF50E:	call	LF156			; karakter kiírása a konzolra
	pop	hl			; regiszterek helyreállítása
	pop	de
	pop	bc
	ret

;
;
;	Aktuális szerkesztési oszloppozíció összehasonlítása
;	a képernyõ pozícióval és korrigálás, ha kell
;	in: -
;	out: A,BC,DE,HL - megõrzõdik
;
LF515:	push	hl			; regiszterek mentése
	push	bc
	ld	hl,(0ECA8h)		; HL= aktuális szerkesztési oszloppozíció
	ld	bc,(0EC9Ah)		; BC= konzol karakteres oszloppozíciója a képernyõn
	or	a			; CY= 0
	sbc	hl,bc
	jr	nc,LF527		; ugrás, ha a aktuális szerkesztési oszloppozíció nem kisebb a képernyõ pozíciónál
	ld	(0ECA8h),bc		; szerkesztési pozíció kiigazítása
LF527:	pop	bc			; regiszterek helyreállítása
	pop	hl
	ret


;
;
;	DOS_0Dh - Diszk reset
;	in:   -
;	out:  A - 000h
;	      B - 000h
;
LF52A:	ld	b,000h			; B= 000h -> aktuális meghajtó (C= 00Dh !)
	ld	a,00Eh			; funkciókód: pufferek törlése
	call	LF890			; FISH funkció meghívása
	ld	hl,00080h
	ld	(0E68Ah),hl		; diszk átviteli cím visszaállítása 0080h-ra
	ld	a,0FFh
	ld	(0E68Ch),a
	xor	a			; A reg.= 000h
	ld	b,a			; B = 000h
	ret


;
;
;	DOS_0Eh - Diszk kiválasztása
;	in:   E - meghajtószám: 0->A:  1->B: stb.
;	out:  A - meghajtók száma
;	      B - 000h
;
LF53F:	ld	a,e			; meghajtószám A reg.-be
	and	00Fh			; csak max. 16 meghajtó lehet
	ld	(0004h),a		; meghajtószám tárolása a memória elején
	inc	a			; meghajtószám növelése (1->A:  2->B: stb.)
	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	ld	(iy-05Fh),a		; DEF_UNIT változó beállítása a floppy RAM-ban (0D021h)
	call	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra
	ld	a,014h			; funkciókód: login vektor beolvasása
	call	LF890			; FISH funkció meghívása
	ld	b,020h			; B = 32 bitet vizsgál
	xor	a			; A reg. számolja majd a meghajtókat
LF557:	add	hl,hl			; DE:HL 4 bájtos login vektor érték léptetése balra
	rl	e
	rl	d
	adc	a,000h			; a legfelsõ kilépõ bit hozzáadása A reg.-hez
	djnz	LF557
	ret


;
;
;	DOS_0Fh - Fájl megnyitása
;	in:  DE - megnyitni kívánt FCB-re mutat
;	out:  A - hiba jelzése: 000h-> nem volt hiba  0FFh-> hiba történt
;	      B - 000h
;
LF561:	call	LF7C6			; DE-ben adott DOS típusú FCB konvertálása FISH típusú FCB-re, és letárolása a floppy RAM-ban
	ld	hl,PG0ADR(LE2E3)	; "U3 visszaállítása a 3. lapra" rutin címe a verembe
	push	hl
	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
LF56B:	call	PG0ADR(LF82C)		; elsõ illeszkedõ fájl keresése
	ret	nz			; ha hiba volt, akkor U3 visszaállítása a 3. lapra és visszatérés
LF56F:	ld	hl,0DC85h		; HL= keresési FCB (a floppy RAM-ban)
	ld	de,0DCB5h		; DE= meghatározott FCB (a floppy RAM-ban)
	ld	a,00Ch			; funkciókód: fájl megnyitása
	call	PG0ADR(LF899)		; FISH funkció meghívása (ha U3 már a 0. lapra van lapozva)
	ld	hl,0DCB5h		; HL= megnyitott fájl FCB címe
	ld	de,0DC85h		; DE= általánosan használt FCB címe
	ld	a,0FFh			; A reg.= visszatérési hibakód
	ld	(0268Ch),a		; a rekord pufferben lévõ blokk aktuális meghajtószámának érvénytelenítése
	ld	b,000h
	ret	nz			; visszatérés, ha hiba történt
	ld	c,030h
	ldir				; megnyitott FCB átmásolása 0DC85h címre
	call	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra
	call	LF9F8			; megnyitott FISH típusú FCB átkonvertálása az U3-ban lévõ DOS típusú FCB-be
	xor	a			; A reg.= 000h
	ld	l,a
	ld	h,a			; HL= 0000h
	ld	(0EE1Ah),hl		; DOS FCB +00Dh (nem használt) és +00Eh (bõvítési szám UPM-hez) bejegyzéseinek nullázása
	call	LF9C9			; véletlen rekordszám beállítása a DOS FCB-ben és fájlmutató beállítása a FISH FCB-ben
	call	LF98A			; "Rekordok száma az UPM-es funkciókhoz" mezõ beállítása a belsõ DOS típusú FCB-ben
	call	LF80C			; belsõ DOS típusú FCB visszamásolása a felhasználó saját FCB-jébe
	jp	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra, majd visszatérés
					; (azért kell, mert a veremben az "U3 visszaállítása a 3. lapra" rutin címe van)


;
;
;	DOS_10h - Fájl lezárása
;	in:  DE - a megnyitott FCB-re mutat
;	out:  A - hiba jelzése: 000h-> nem volt hiba  0FFh-> hiba történt
;	      B - 000h
;
LF5A4:	call	LF7C6			; DE-ben adott DOS típusú FCB konvertálása FISH típusú FCB-re, és letárolása a floppy RAM-ban
	ld	de,0DC85h		; DE= FISH FCB címe a floppy RAM-ban
	ld	a,00Dh			; funkciókód: fájl lezárása
	call	LF890			; FISH funkció meghívása
	ld	a,0FFh
	ld	b,000h			; B= 000h
	ret	nz			; visszatérés, ha hiba történt (A reg.= 0FFh)
	xor	a			; egyébként A reg.= 000h
	ret


;
;
;	DOS_11h - Elsõ keresése
;	in:  DE - megnyitatlan FCB-re mutat
;	out:  A - hiba jelzése: 000h-> talált fájlt  0FFh-> nem talált fájlt
;	      B - 000h
;
LF5B6:	call	LF7C6			; DE-ben adott DOS típusú FCB konvertálása FISH típusú FCB-re, és letárolása a floppy RAM-ban
	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	ld	a,(02E19h)		; A reg.= bõvítési szám alsó bájtja a 0. lapon lévõ DOS FCB-bõl
	ld	(02C93h),a		; érték átmásolása (?)
	call	PG0ADR(LF82C)		; elsõ illeszkedõ fájl keresése
	jp	nz,PG0ADR(LE2E3)	; ha hiba volt, akkor U3 visszaállítása a 3. lapra és visszatérés
	jr	LF5DE			; ugrás a folytatásra


;
;
;	DOS_12h - Következõ keresése
;	in:  -
;	out:  A - hiba jelzése: 000h-> talált fájlt  0FFh-> nem talált fájlt
;	      B - 000h
;
LF5CA:	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	ld	hl,02E32h		; HL= FCB másolat címe az U3 RAM-ban a 0. lapon
	ld	de,0DC85h		; DE= FCB címe a floppy RAM-ban
	ld	bc,00030h
	ldir				; FCB átmásolása az U3 RAM-ból a floppy RAM-ba
	call	PG0ADR(LF832)		; következõ fájl keresése
	jp	nz,PG0ADR(LE2E3)	; ha hiba volt, akkor U3 visszaállítása a 3. lapra és visszatérés
LF5DE:	ld	hl,0DC85h		; HL= keresési FCB címe a floppy RAM-ban
	ld	de,02E32h		; DE= FCB másolat címe az U3 RAM-ban a 0. lapon
	ld	bc,00030h
	ldir				; keresési FCB átmásolása a floppy RAM-ból az U3 RAM-ba
	ld	hl,0DCBCh		; HL= meghajtó szám címe a talált FCB-ben
	ld	de,02E0Dh		; DE= DOS típusú FCB kezdõcíme U3 RAM-ban
	ld	bc,0000Ch
	ldir				; meghajtó szám és 8+3 fájlnév átmásolása
	ld	a,(02C93h)		; A reg.= bõvítési szám alsó bájtja az átmeneti változóból
	ld	(de),a			; bõvítési szám beírása a DOS FCB-be
	inc	de
	inc	hl
	xor	a
	ld	(de),a			; DOS FCB +00Dh mezõbe 000h
	inc	de
	inc	hl
	ld	(de),a			; DOS FCB +00Eh mezõbe 000h
	inc	de			; DE= a DOS FCB +00Fh mezõre mutat
	inc	hl			; HL= talált FISH FCB +016h mezõre mutat
	ld	c,012h			
	ldir				; további 18 bájt átmásolása a DOS FCB-be
	dec	de			; DE= a DOS FCB +020h mezõre mutat (ide másolódott a talált könyvtárbejegyzés fájlméret mezõje)
	ld	hl,0DC9Fh		; HL= a fájlméret MSB bájtjára mutat a FISH FCB-ben
	ex	de,hl
	ld	c,004h
	lddr				; a 4 bájtos fájlméret visszamásolása a talált DOS FCB-bõl a FISH FCB fájlméretébe
	call	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra
	xor	a			; A reg.= aktuális rekordszám (000h)
	call	LF9C9			; véletlen rekordszám beállítása a DOS FCB-ben
	call	LF98A			; rekordok száma (+00Fh) mezõ beállítása a belsõ DOS típusú FCB-ben
	jr	c,LF5CA			; következõ fájl keresése, ha nincs egy rekord sem a fájlban
	ld	hl,0EE0Dh		; HL= talált DOS típusú FCB másolata
	ld	de,(0E68Ah)		; DE= felhasználói FCB címe
	ld	bc,00021h
	ldir				; talált FCB átmásolása a felhasználó adatterületére
	xor	a			; A reg.= 000h
	ld	b,a			; B = 000h
	ret


;
;
;	DOS_13h - Fájl törlése
;	in:  DE - megnyitatlan FCB-re mutat
;	out:  A - hiba jelzése: 000h-> törölt fájlt  0FFh-> nem törölt fájlt
;	      B - 000h
;
LF629:	call	LF7C6			; DE-ben adott DOS típusú FCB konvertálása FISH típusú FCB-re, és letárolása a floppy RAM-ban
	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	ld	a,0FFh
	ld	(0268Ch),a		; flag beállítása
	ex	af,af'			; mentés A'-be -> egyben ez lesz a visszaadott hibajelzés alapértéke is
	call	PG0ADR(LF82C)		; elsõ illeszkedõ fájl keresése
	jr	LF640
;
LF63A:	ex	af,af'			; hibajelzõ érték ismét A reg.-be
	xor	a			; hibajelzés törlése (egy fájlt már biztosan törölt)
	ex	af,af'			; jelzés vissza A'-be
LF63D:	call	PG0ADR(LF832)		; következõ fájl keresése
LF640:	jr	nz,LF654		; ugrás, ha hiba történt
	ld	a,(hl)			; talált könyvtárbejegyzés attribútumbájtja A reg.-be
	and	000h			; itt mindig nulla lesz az eredmény (bug?)
	jr	nz,LF63D
	ld	de,0DCB5h		; DE= meghatározott FCB
	ld	hl,0DC85h		; HL= keresési FCB
	ld	a,008h			; funkciókód: törlés
	call	PG0ADR(LF899)		; FISH funkció meghívása (ha U3 már a 0. lapra van lapozva)
	jr	z,LF63A			; ugrás, ha sikeres volt
LF654:	ex	af,af'			; hibajelzõ érték ismét A reg.-be
	ld	b,000h			; B = 000h
	jp	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra, majd visszatérés a hívóhoz


;
;
;	DOS_14h - Szekvenciális olvasás
;	in:  DE - a megnyitott FCB-re mutat
;	out:  A - hiba jelzése: 000h-> nem volt hiba  001h-> hiba történt
;	      B - 000h
;
LF65A:	call	LF7C6			; DE-ben adott DOS típusú FCB konvertálása FISH típusú FCB-re, és letárolása a floppy RAM-ban
	call	LF9C6			; véletlen rekordszám beállítása az FCB aktuális rekordja alapján
	call	LF8B9			; rekord pufferben lévõ adatok érvényességének ellenõrzése
	jr	z,LF66C			; ugrás, ha minden rendben (HL az adatok kezdetére mutat)
	call	LF900			; rekordok beolvasása a lemezrõl a belsõ rekord pufferbe
	ret	nz			; visszatérés, ha hiba történt
	ld	hl,0E693h		; HL a rekordpuffer elejére mutat
LF66C:	call	LF822			; egy 128 bájtos rekord átmásolása a felhasználói diszk átviteli területre
	call	LF96C			; rekordszám és bõvítési szám növelése a belsõ DOS FCB-ben
	call	LF9F8			; megnyitott FISH típusú FCB átkonvertálása az U3-ban lévõ DOS típusú FCB-be
	jp	LF80C			; belsõ DOS típusú FCB visszamásolása a felhasználó saját FCB-jébe, majd visszatérés


;
;
;	DOS_15h - Szekvenciális írás
;	in:  DE - a megnyitott FCB-re mutat
;	out:  A - hiba jelzése: 000h-> nem volt hiba  001h-> hiba történt
;	      B - 000h
;
LF678:	call	LF7C6			; DE-ben adott DOS típusú FCB konvertálása FISH típusú FCB-re, és letárolása a floppy RAM-ban
	call	LF9C6			; véletlen rekordszám beállítása az FCB aktuális rekordja alapján
	call	LF8E3			; rekord puffer meghajtószámának érvénytelenítése
	ld	a,010h			; funkciókód: írás fájlba
	call	LF876			; egy rekord írása: FISH funkció végrejhajtása a belsõ FISH FCB-vel, közvetlenül a felhasználói átviteli címre
	ld	a,001h			; A reg.= hiba jelzése
	ld	b,000h			; B= 000h
	ret	nz			; visszatérés, ha hiba történt
	call	LF96C			; véletlen rekordszám beállítása az FCB aktuális rekordja alapján
	call	LF9F8			; megnyitott FISH típusú FCB átkonvertálása az U3-ban lévõ DOS típusú FCB-be
	ld	a,(0EE2Dh)		; A reg.= aktuális rekord a DOS FCB-bõl
	ld	hl,0EE1Ch		; HL= rekordok száma mezõ címe a DOS FCB-ben
	cp	(hl)			; értékek összehasonlítása
	jr	c,LF69B			; ugrás, ha a rekordok száma nagyobb az aktuális rekordnál
	ld	(hl),a			; aktuális rekord beírása a rekordok száma mezõbe
LF69B:	jp	LF80C			; belsõ DOS típusú FCB visszamásolása a felhasználó saját FCB-jébe, majd visszatérés


;
;
;	DOS_16h - Fájl létrehozása
;	in:  DE - megnyitatlan FCB-re mutat
;	out:  A - hiba jelzése: 000h-> törölt fájlt  0FFh-> nem törölt fájlt
;	      B - 000h
;
LF69E:	call	LF7C6			; DE-ben adott DOS típusú FCB konvertálása FISH típusú FCB-re, és letárolása a floppy RAM-ban
	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	ld	a,(02E19h)		; A reg.= bõvítési szám alsó bájtja a DOS FCB-bõl
	or	a
	jr	z,LF6B1			; ugrás, ha nulla (létrehozza a fájlt)
	call	PG0ADR(LF56B)		; fájl megnyitása
	or	a
	jp	z,PG0ADR(LE2E3)		; ha a fájl létezik: U3 visszaállítása a 3. lapra, majd visszatérés a hívóhoz
LF6B1:	ld	hl,PG0ADR(LF84B)	; HL= útvonalnév string (csak egy null-stringre mutat)
	ld	de,0DC85h		; DE= használatlan FCB
	ld	bc,0DCB5h		; BC= hely az FCB számára
	ld	a,006h			; funkciókód: fájl létrehozása
	call	PG0ADR(LF899)		; FISH funkció meghívása (ha U3 már a 0. lapra van lapozva)
	ld	a,0FFh			; visszatérési hibakód A reg.-be
	ld	b,000h			; B= 000h
	call	z,PG0ADR(LF56F)		; ha nem volt hiba, akkor a létrehozott fájl megnyitása
	jp	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra, majd visszatérés a hívóhoz


;
;
;	DOS_17h - Fájl átnevezése
;	in:  DE - megnyitatlan módosított FCB-re mutat
;	out:  A - hiba jelzése: 000h-> átnevezett legalább egy fájlt  0FFh-> nem nevezett át fájlt
;	      B - 000h
;
LF6C9:	call	LF7C6			; DE-ben adott DOS típusú FCB konvertálása FISH típusú FCB-re, és letárolása a floppy RAM-ban
	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	ld	a,0FFh
	ex	af,af'			; visszatérési hibajelzés alapértéke A'-be
	call	PG0ADR(LF82C)		; elsõ illeszkedõ fájl keresése
	ld	a,(0DC8Ch)		; A reg.= meghajtó szám a FISH FCB-bõl
	ld	de,0DCECh
	ld	(de),a			; átmásolás a harmadik belsõ FISH FCB meghajtószámába
	inc	de			; DE a harmadik FISH FCB fájlnév mezõjére mutat
	ld	hl,02E1Eh		; HL= a módosított FCB-ben lévõ új fájlnév kezdete
	ld	bc,0000Bh
	ldir				; 8+3 -as új fájlnév átmásolása a FISH FCB-be
	jr	LF6ED			; ugrás a folytatásra
;
LF6E7:	ex	af,af'			; visszatérési hibajelzés A reg.-be
	xor	a			; hibajelzés törlése (egy fájlt már átnevezett)
	ex	af,af'			; hibajelzés mentése A'-be
	call	PG0ADR(LF832)		; következõ fájl keresése
LF6ED:	jr	nz,LF6FF		; ugrás, ha hiba volt
	ld	bc,0DCE5h		; BC= használatlan FCB az új névvel
	ld	de,0DCB5h		; DE= meghatározott FCB
	ld	hl,0DC85h		; HL= keresési FCB
	ld	a,009h			; funkciókód: átnevezés
	call	PG0ADR(LF899)		; FISH funkció meghívása (ha U3 már a 0. lapra van lapozva)
	jr	z,LF6E7			; ugrás a következõ fájl átnevezésére, ha nem történt hiba
LF6FF:	ex	af,af'			; hibajelzõ A reg.-be
	ld	b,000h			; B= 000h
	jp	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra, majd visszatérés a hívóhoz


;
;
;	DOS_18h - Login vektor beolvasása
;	in: -
;	out:  A - login vektor L része
;	      B - login vektor H része
;	     HL - login vektor  alsó szava (u.a. mint B + A reg.)
;	     DE - login vektor felsõ szava
;
LF705:	ld	a,014h			; funkciókód: loginvektor beolvasása
	call	LF890			; FISH funkció meghívása
	ld	a,l			; login vektor alsó szó alsó bájtja A reg.-be
	ld	b,h			; alsó szó felsõ bájtja B-be
	ret


;
;
;	DOS_19h - Implicit meghajtó beolvasása
;	in:  -
;	out:  A - az aktuális implicit meghajtó
;	      B - 000h
;
LF70D:	call	LF7BD			; DEF_UNIT változó kiolvasása a floppy RAM-ból
	dec	a			; érték csökkentése (0 -> A:  1-> B: stb.)
	ld	(0004h),a		; meghajtósorszám tárolása a felhasználói adatterületen is
	ld	b,000h			; B= 000h
	ret


;
;
;	DOS_1Ah - Diszk-átviteli cím beállítása
;	in:  DE - a kívánt diszkátviteli cím
;	out: -
;
LF717:	ld	(0E68Ah),de		; felhasználói diszkátviteli cím változó beállítása
	ret


;
;
;	DOS_1Bh - Helyfoglalási információ beolvasása
;	in:   E - meghajtószám (0= implicit meghajtó)
;	out:  A - alapegységenkénti szektorszám vagy 0FFh, ha hiba történt
;	     BC - szektorméret (mindig 512)
;	     DE - lemezen lévõ alapegységek száma
;	     HL - lemezen lévõ szabad alapegységek száma
;
LF71C:	pop	hl			; visszatérési cím kivétele a verembõl (LEEF0)
	pop	hl			; DE híváskori értékének kivétele a verembõl
	ld	a,e			; A reg.= meghajtószám
	or	a
	call	z,LF7BD			; ha implicit meghajtó, akkor DEF_UNIT változó kiolvasása a floppy RAM-ból
	ld	b,a			; B = meghajtószám
	ld	a,015h			; funkciókód: lemez-foglaltsági információk beolvasása
	call	LF890			; FISH funkció meghívása
	ld	a,b			; A reg.= alapegységenkénti szektorszám
	ld	bc,00200h		; BC= 512
	ret	z			; közvetlen visszatérés a hívóhoz, ha nem volt hiba
	ld	a,0FFh			; hiba jelzése
	ret				; közvetlen visszatérés a hívóhoz


;
;
;	DOS_21h - Véletlen elérésû olvasás
;	in:  DE - a megnyitott FCB-re mutat
;	out:  A - hiba jelzése: 000h-> nem volt hiba  001h-> hiba történt
;	      B - 000h
;
LF731:	ld	a,00Fh			; funkciókód: olvasás fájlból
	call	LF84C			; egy 128 bájtos rekord olvasása a DOS típusú FCB-ben adott véletlen rekordszám alapján
	add	ix,bc			; IX (diszk átviteli cím) növelése a beolvasott bájtok számával
	jr	z,LF73E			; ugrás, ha nem történt hiba
	sub	0ECh
	jr	nz,LF75E		; ugrás, ha nem fájlvég hiba (.EOF) történt
LF73E:	or	c
	jr	z,LF75E			; ugrás, ha egy bájtot sem olvasott
	neg				; A reg.= 0 - olvasott bájtok száma
	and	07Fh			; A reg.= a beolvasott rekord végén található üres bájtok száma
	ld	c,a			; üres bájtok száma C-be
	call	nz,LF960		; ha vannak üres bájtok, akkor kitölti azokat 01Ah karakterrel (CTRL-Z)
	jr	LF755			; ugrás a befejezésre


;
;
;	DOS_22h - Véletlen elérésû írás
;	in:  DE - a megnyitott FCB-re mutat
;	out:  A - hiba jelzése: 000h-> nem volt hiba  001h-> hiba történt
;	      B - 000h
;
LF74B:	ld	a,010h			; funkciókód: írás fájlba
;
	.db	021h			; a következõ bájtokkal: LD HL,0113Eh (elfedi 'LD A,011h' -t)
;

;
;
;	DOS_28h - Véletlen elérésû rekord létrehozása / írása 0-töltéssel
;	in:  DE - a megnyitott FCB-re mutat
;	out:  A - hiba jelzése: 000h-> nem volt hiba  001h-> hiba történt
;	      B - 000h
;
LF74E:	ld	a,011h			; funkciókód: írás 0-töltéssel
	call	LF84C			; egy 128 bájtos rekord írása a DOS típusú FCB-ben adott véletlen rekordszám alapján
	jr	nz,LF75E		; ugrás, ha hiba történt
LF755:	call	LF98A			; rekordok száma (+00Fh) mezõ beállítása a belsõ DOS típusú FCB-ben
	call	LF9F8			; megnyitott FISH típusú FCB átkonvertálása az U3-ban lévõ DOS típusú FCB-be
	jp	LF810			; belsõ FCB visszamásolása a felhasználó saját FCB-jébe, 36 bájt hosszon, majd visszatérés
;
LF75E:	xor	a			; hibajelzés beállítása
	ld	b,a			; B= 000h
	inc	a			; A reg.= 001h
	ret


;
;
;	DOS_23h - Fájlméret beolvasása
;	in:  DE - megnyitatlan FCB-re mutat
;	out:  A - hiba jelzése: 000h-> megtalálta a fájlt  0FFh-> nem találja a fájlt
;	      B - 000h
;
LF762:	call	LF7C6			; DE-ben adott DOS típusú FCB konvertálása FISH típusú FCB-re, és letárolása a floppy RAM-ban
	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	call	PG0ADR(LF82C)		; elsõ illeszkedõ fájl keresése
	jp	nz,PG0ADR(LE2E3)	; ha nem találja, akkor U3 visszaállítása a 3. lapra, majd visszatérés a hívóhoz
	ld	bc,(0DCD1h)		; BC= fájlméret  alsó szava a talált FISH FCB-ben (bug? +008h -at még hozzá kellene adni ?)
	ld	de,(0DCD3h)		; DE= fájlméret felsõ szava a talált FISH FCB-ben (bug? +008h -at még hozzá kellene adni ?)
	xor	a
	ld	h,a
	sub	c			; A reg.= 0 - az utolsó 128 bájtos rekordban lévõ bájtok száma
	and	07Fh
	ld	l,a			; HL= üres bájtok száma az utolsó 128 bájtos rekordban
	add	hl,bc
	jr	nc,LF780		; ugrás, ha az utolsó rekord nem 64KB-os határ alatt található
	inc	de			; fájlméret felsõ szavának növelése
LF780:	add	hl,hl			; felkerekített alsó szó balra léptetése eggyel
	ld	a,h			; 128 bájtos rekordszám A reg.-be
	ex	de,hl			; HL-be a fájlméret felsõ szava
	adc	hl,hl			; felsõ szót is balra lépteti eggyel
	call	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra
	ld	(0EE2Eh),a		; véletlen rekordszám alsó 3 bájtjának beállítása a fájlméret rekordszámára
	ld	(0EE2Fh),hl
	jp	LF810			; belsõ FCB visszamásolása a felhasználó saját FCB-jébe, 36 bájt hosszon, majd visszatérés


;
;
;	DOS_24h - Véletlen rekordszám beállítása
;	in:  DE - az FCB-re mutat
;	out:  A - 000h
;	      B - 000h
;
LF791:	call	LF7C6			; DE-ben adott DOS típusú FCB konvertálása FISH típusú FCB-re, és letárolása a floppy RAM-ban
	call	LF9C6			; véletlen rekordszám beállítása az FCB aktuális rekordja alapján
	jp	LF810			; belsõ FCB visszamásolása a felhasználó saját FCB-jébe, 36 bájt hosszon, majd visszatérés


;
;
;	DOS_2Eh - Írás-ellenõrzés jelzõ beállítása / törlése
;	in:   E - 000h -> ellenõrzés letiltása   <>000h -> ellenõrzés engedélyezése
;	out:  A - 000h
;	      B - 000h
;
LF79A:	xor	a			; A reg.= 000h
	cp	e
	jr	nz,LF79F		; ugrás, ha engedélyezés van
	dec	a			; A reg.= 0FFh
LF79F:	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	ld	(iy-05Bh),a		; VERIFY változó állítása a floppy RAM-ban
	call	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra
	ld	(0EE0Ch),a		; saját belsõ változóba is beállítja
	xor	a			; A reg.= 000h
	ld	b,a			; B = 000h
	ret


;
;
;	DOS_2Fh - Abszolút szektor olvasás
;	in:  DE - szektorszám
;	      L - meghajtószám (0-> A:  1-> B: stb.)
;	      H - olvasandó szektorok száma
;	out:  A - hiba jelzése: 000h-> nem volt  0FFh-> hiba történt
;	      B - 000h
;	     DE - következõ szektorszám
;	      H - beolvasott szektorok száma
;
LF7AE:	ld	a,012h			; funkciókód: abszolút szektor olvasás
;
	.db	001h			; a következõ bájtokkal: LD BC,0133Eh (elfedi 'LD A,013h'-t)
;

;
;
;	DOS_30h - Abszolút szektor írás
;	in:  DE - szektorszám
;	      L - meghajtószám (0-> A:  1-> B: stb.)
;	      H - írandó szektorok száma
;	out:  A - hiba jelzése: 000h-> nem volt  0FFh-> hiba történt
;	      B - 000h
;	     DE - következõ szektorszám
;	      H - felírt szektorok száma	
;
LF7B1:	ld	a,013h			; funkciókód: abszolút szektor írás
	inc	l			; (bug?) meghajtószám növelése (1-> A:  2-> B: stb.)
	call	LF87C			; FISH funkció végrejhajtása közvetlenül a felhasználói átviteli címre
	ld	b,000h			; B = 000h
	ld	a,b			; A reg.= 000h
	ret	z			; visszatérés, ha nem volt hiba
	dec	a			; A reg.= 0FFh
	ret


;
;
;	DEF_UNIT változó kiolvasása a floppy RAM-ból
;	in:  -
;	out:  A - DEF_UNIT változó értéke
;
LF7BD:	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	ld	a,(iy-05Fh)		; A reg.= DEF_UNIT változó a floppy RAM-ból
	jp	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra, majd visszatérés a hívóhoz


;
;
;	Felhasználói DOS típusú FCB lemásolása, és konvertálása FISH típusú FCB-re is a floppy RAM-ban
;	in:  DE - felhasználói DOS típusú FCB-re mutat
;	out:  -
;
LF7C6:	ex	de,hl			; FCB címe HL-be
	ld	(0EC95h),hl		; cím mentése
	ld	de,0EE0Dh
	ld	bc,00025h
	ldir				; FCB elsõ 37 bájtjának átmásolása az U3 RAM-ba
	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	xor	a
	ld	de,0DC8Bh		; DE a floppy RAM-ban lévõ FISH típusú FCB 6. bájtjára mutat
	ld	(de),a			; keresési attribútum törlése a FISH FCB-ben
	dec	a
	ld	(0DC85h),a		; használatlan FCB jelzése a 0. bájton (0FFh)
	inc	de
	ld	hl,02E0Dh		; HL-be a DOS típusú FCB elsõ bájtjának címe a 0. lapon
	ld	a,(hl)			; meghajtószám vizsgálata
	or	a
	jr	nz,LF7E9		; ugrás, ha van meghajtó megadva
	ld	a,(iy-05Fh)		; egyébként A reg.-be az aktuális meghajtó sorszáma
LF7E9:	ld	(de),a			; meghajtó sorszámának tárolása a FISH FCB 7. bájtján
	inc	hl
	inc	de
	ld	bc,0000Bh		; 11 karakteres fájlnév átmásolása
	ldir
	ld	hl,02E1Dh		; HL a DOS FCB fájlméret mezõjére mutat
	ld	de,0DC9Ch		; DE a FISH FCB fájlméretére mutat
	ld	c,004h
	ldir				; fájlméret átmásolása
	ld	de,0DCB1h		; DE a FISH FCB kötetazonosítójára mutat
	ld	c,004h
	ldir				; kötetazonosító átmásolása
	ld	de,0DCA4h		; FISH belsõ használatú FCB adatok címe
	ld	c,008h
	ldir				; belsõ használatú adatok átmásolása
	jp	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra, majd visszatérés a hívóhoz


;
;
;	Belsõ DOS típusú FCB visszamásolása a felhasználó saját FCB-jébe
;	in: -
;	out:  A - 000h
;	      B - 000h
;
LF80C:	ld	bc,00021h		; BC= FCB hossza 33 bájt
;					; alternatív belépési pontok más FCB méret esetére
	.db	021h			; a következõ bájtokkal: LD HL,02401h és NOP
;
LF810:	ld	bc,00024h		; BC= FCB hossza 36 bájt
;
	.db	021h			; a következõ bájtokkal: LD HL,02501h és NOP
;
LF814:	ld	bc,00025h		; BC= FCB hossza 37 bájt
;
	ld	hl,0EE0Dh		; HL= belsõ DOS típusú FCB másolat címe
	ld	de,(0EC95h)		; DE= eredeti felhasználói FCB címe
	ldir				; belsõ FCB visszamásolása a felhasználó FCB-jébe
	xor	a			; A reg.= 000h
	ret


;
;
;	Egy 128 bájtos rekord átmásolása a felhasználói diszk átviteli területre
;	in:  HL - átmásolandó adatok kezdete
;	out: -
;
LF822:	ld	de,(0E68Ah)		; DE= felhasználói diszk átviteli cím
	ld	bc,00080h		; 128 bájtot másol
	ldir
	ret


;
;
;	Elsõ illeszkedõ fájl keresése
;	(megj.: csak a 0. lapon fut)
;	in: -
;	out:  A - hiba jelzése: 000h-> nem volt hiba  0FFh-> hiba történt
;	     HL - a talált FCB-ben az attribútumbájtra mutat (a floppy RAM-ban)
;
LF82C:	ld	a,004h			; funkciókód: elsõ keresése
	ld	hl,PG0ADR(LF84B)	; HL= útvonalnév string (csak egy null-stringre mutat)
;
	.db	011h			; a következõ bájtokkal: LD DE,0053Eh (elfedi 'LD A,005h'-t)

;
;
;	Következõ fájl keresése
;	(megj.: csak a 0. lapon fut)
;	in: -
;	out:  A - hiba jelzése: 000h-> nem volt hiba  0FFh-> hiba történt
;	     HL - a talált FCB-ben az attribútumbájtra mutat (a floppy RAM-ban)
;
LF832:	ld	a,005h			; funkciókód: következõ keresése
	ld	de,0DC85h		; DE= használatlan (vagy keresési) FCB (a floppy RAM-ban van!)
	ld	bc,0DCB5h		; BC= hely az FCB számára (szintén a floppy RAM-ban)
	call	PG0ADR(LF899)		; FISH funkció meghívása (ha U3 már a 0. lapra van lapozva)
	ld	a,0FFh
	ld	b,000h
	ret	nz			; visszatérés, ha bármilyen hiba történt
	ld	hl,0DCC8h		; talált könyvtárbejegyzés attribútum-bájtjának vizsgálata
	ld	a,(hl)
	and	009h
	jr	nz,LF832		; ismétlés, ha kötetnév vagy csak olvasható fájl (bug?)
	ret
;

LF84B	.db	000h			; nulla hosszúságú string az útvonalnévhez


;
;
;	FISH funkció végrehajtása a DOS típusú FCB-ben adott véletlen rekordszám alapján
;	in:   A - FISH funkciókód
;	     DE - a megnyitott DOS típusú FCB-re mutat
;	out:  A - hibakód
;	     IX - változatlan marad
;
LF84C:	ex	af,af'			; FISH funkciókód mentése A'-be
	call	LF7C6			; DE-ben adott DOS típusú FCB konvertálása FISH típusú FCB-re, és letárolása a floppy RAM-ban
	ld	a,(0EE2Eh)		; A reg.= véletlen rekordszám alsó bájtja a DOS FCB-bõl
	ld	bc,(0EE2Fh)		; BC= véletlen rekordszám két középsõ bájtja a DOS FCB-bõl
	call	LF9E0			; fájlmutató beállítása a FISH FCB-ben a véletlen rekordszám alapján
	call	LF8E3			; rekord puffer meghajtószámának érvénytelenítése
	ld	a,(0EE2Eh)		; véletlen rekordszám HL:A regiszterekbe a DOS FCB-bõl
	ld	hl,(0EE2Fh)
	ld	b,a			; alsó bájt B-be is
	add	a,a
	adc	hl,hl			; véletlen rekordszám balraléptetése eggyel
	ld	a,l
	ld	(0EE19h),a		; a rekordszám 127-nél nagyobb részének beírása a FCB bõvítési számának alsó bájtjába
	ld	a,h
	ld	(0EE1Bh),a		; és a bõvítési szám felsõ bájtjába
	ld	a,b
	and	07Fh			; eredeti véletlen rekordszám alsó 7 bitjének megtartása (0..127)
	ld	(0EE2Dh),a		; aktuális rekord a kiterjesztésben nevû mezõ beállítása az FCB-ben
	ex	af,af'			; FISH funkciókód visszaállítása A reg.-be és a funkció végrehajtása


;
;
;	FISH funkció végrejhajtása a belsõ FISH FCB-vel, közvetlenül a felhasználói átviteli címre
;	(megj.: egy darab 128 bájtos rekordot ír vagy olvas)
;	in:   A - funkciókód
;	out:  A - hibakód
;	     IX - változatlan marad
;
LF876:	ld	bc,00080h		; BC= átviteli hossz
LF879:	ld	de,0DC85h		; DE= FISH típusú FCB
LF87C:	ld	ix,(0E68Ah)		; IX= felhasználói diszk átviteli cím
	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	push	ix
	call	LDF01			; FISH funkció végrehajtása U0,U1,U2,EXT/IOMEM lapozással
	call	nz,PG0ADR(LF8AC)	; hiba vizsgálata, ha volt hiba
	pop	ix
	jp	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra, majd visszatérés a hívóhoz


;
;
;	FISH funkció meghívása
;	in:   A - funkciókód
;	out:  A - hibakód
;	     IX - változatlan marad
;
LF890:	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	call	PG0ADR(LF899)		; a következõ rutin meghívása, már a 0. lapon
	jp	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra, majd visszatérés a hívóhoz
;
LF899:	ld	(02688h),sp		; veremmutató mentése
	ld	sp,0DDDDh		; verem beállítása a floppy RAM-ba
	push	ix
	call	LC02E			; FISH funkció végrehajtására
	pop	ix
	ld	sp,(02688h)		; veremmutató helyreállítása
	ret	z			; visszatérés, ha nem volt hiba
LF8AC:	cp	0ADh			; hibakód ellenõrzése
	jr	z,LF8B3			; ugrás, ha .ABORT hiba volt
	cp	0F5h
	ret	nz			; visszatérés, ha nem .STOP (CTRL-ESC) hiba volt
LF8B3:	call	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra
	jp	LEF82			; szubrutin befejezése az "Abort" rutinon keresztül


;
;
;	Rekord pufferben lévõ adatok érvényességének ellenõrzése olvasáshoz
;	in:  -
;	out:  HL - adatok kezdõcíme a rekord pufferben
;	      ZF - ZF=0 -> a rekordpufferben lévõ adatok nem érvényesek
;
LF8B9:	call	LF8ED			; meghajtószám ellenõrzése (???)
	ret	nz			; visszatérés, ha nem egyezik
	ld	a,(0E68Fh)
	ld	b,a			; a rekord pufferben lévõ blokk kezdetének rekordszáma DE:B regiszterekbe
	ld	de,(0E690h)
	ld	a,(0EE2Eh)		; A reg.= DOS FCB-bõl a véletlen rekordszám alsó bájtja
	ld	hl,(0EE2Fh)		; HL= DOS FCB-bõl a véletlen rekordszám középsõ két bájtja
	sub	b			; rekordszámok összehasonlítása
	sbc	hl,de
	ret	nz			; visszatérés, ha 255-nél nagyobb a rekordszámok közötti eltérés
	ld	b,a			; B= rekordszámok alsó bájtjának különbsége
	ld	a,(0E692h)		; A reg.= a rekord pufferben lévõ rekordok száma
	sub	001h			; A reg. - 1
	ret	c			; visszatérés, ha eredetileg A reg. = 000h volt
	cp	b
	ret	c			; visszatérés, ha a rekordszámok közötti különbség nagyobb a pufferben lévõ rekordok számánál
	xor	a
	srl	b			; BC= rekordszámok közötti eltérés * 128 bájt
	rra
	ld	c,a
	ld	hl,0E693h		; HL= rekord puffer kezdõcíme
	add	hl,bc			; offszet hozzáadása a puffer kezdõcíméhez
	xor	a			; CY= 0
	ret


;
;
;	Rekord pufferben lévõ adatok érvényességének ellenõrzése íráshoz
;	in:  -
;	out:  ZF - ZF=0 -> a rekordpufferben lévõ adatok nem érvényesek
;	
LF8E3:	call	LF8ED			; meghajtószám ellenõrzése (???)
	ret	nz			; visszatérés, ha nem egyezik
	ld	a,0FFh
	ld	(0E68Ch),a		; rekord pufferben lévõ blokk meghajtószámának érvénytelenítése
	ret


;
;
;	Rekord pufferben lévõ blokkhoz tartozó meghajtószám ellenõrzése (???)
;	in: -
;	out: ZF - ZF=1 -> rendben
;
LF8ED:	ld	a,(0EE0Dh)		; A reg.= meghajtószám a DOS típusú FCB-bõl
	ld	b,a			; meghajtószám B-be
	ld	a,(0E68Ch)		; A reg.= rekordpufferben lévõ blokk meghajtószáma
	cp	b			; meghajtószám ellenõrzése
	ret	nz			; visszatérés, ha nem egyezik
	ld	hl,(0EE27h)		; HL= DOS FCB +01Ah és +01Bh mezõje (nem dokumentált)
	ld	de,(0E68Dh)		; DE= a rekord pufferben tárolt adatokhoz tartozó mezõ értékek
	sbc	hl,de			; értékek összehasonlítása
	ret


;
;
;	Rekordok beolvasása a lemezrõl a belsõ rekord pufferbe
;	in: -
;	out:  A - hibajelzés: 000h - nem volt hiba  001h - hiba történt
;
LF900:	ld	a,0FFh
	ld	(0E68Ch),a		; rekord pufferben lévõ blokk meghajtószámának érvénytelenítése
	ld	a,(0EE2Eh)		; A reg.= véletlen rekordszám alsó bájtja
	and	003h			; alsó 2 bit megtartása (4 * 128= 512 bájtos egy szektor)
	ld	b,a
	ld	a,00Ch			; 12 rekord fér el a belsõ pufferben
	sub	b
	ld	b,a			; B= 12 - rekordszám alsó 2 bitje
	xor	a			; (csak annyi rekordot olvas be, hogy 512 bájtos szektorhatárnál fejezze be)
	srl	b			; BC= olvasandó bájtok száma (számolt rekordszám * 128 bájt)
	rr	a
	ld	c,a
	ld	de,0DC85h		; DE= megnyitott FISH típusú FCB
	ld	ix,02693h		; IX= átviteli cím (rekord puffer eleje az U3 RAM-ban a 0. lapon)
	ld	a,00Fh			; funkciókód: olvasás fájlból
	call	LF890			; FISH funkció meghívása
	jr	z,LF927			; ugrás, ha nem volt hiba
	cp	0ECh			; fájl vége (.EOF) hiba?
	jr	nz,LF95C		; ugrás, ha nem
LF927:	ld	a,b			; beolvasott bájtok számának ellenõrzése
	or	c
	jr	z,LF95C			; ugrás, ha nem olvasott egy bájtot sem
	ld	hl,0007Fh
	add	hl,bc			; HL= olvasott bájtszám + 127 (felkerekítés 128 bájtos egységekre)
	add	hl,hl			; HL= felkerekített bájtszám balraléptetése eggyel
	ld	a,h			; 128 bájtos rekordok száma A reg.-be
	ld	(0E692h),a		; a pufferbe beolvasott 128 bájtos rekordok számának letárolása
	set	7,b			; BC= olvasott bájtszám + 0C000h
	set	6,b
	add	ix,bc			; IX= utolsó olvasott bájt utáni cím a 3. lapon
	xor	a
	ld	b,a			; B= 000h
	sub	c			; A reg.= 0 - olvasott bájtszám alsó bájtja
	and	07Fh			; csak az alsó 7 bit meghagyása
	ld	c,a			; BC= az utolsó rekordban lévõ nem használt bájtok száma
	call	nz,LF960		; ha vannak üres bájtok, akkor azokat kitölti 01Ah karakterrel
	ld	hl,0EE2Eh		; HL= véletlen rekordszám a DOS FCB-ben
	ld	de,0E68Fh		; DE= a pufferben lévõ blokk kezdetének rekordszáma
	ld	bc,00003h
	ldir				; 3 bájt átmásolása az FCB-bõl
	ld	hl,(0EE27h)		; HL= a DOS FCB +01Ah és 01Bh nem dokumentált mezõje
	ld	(0E68Dh),hl		; érték átmásolása
	ld	a,(0EE0Dh)		; A reg.= meghajtószám
	ld	(0E68Ch),a		; meghajtószám átmásolása
	xor	a
	ret
;
LF95C:	xor	a			; hibajelzések beállítása
	ld	b,a			; B= 000h
	inc	a			; A reg.= 001h
	ret


;
;
;	Az utolsó nem teljes rekord üres helyeinek kitöltése
;	in:  BC - üres bájtok száma a rekord végén
;	     IX - a rekord elsõ nem használt bájtjára mutat
;	out: -
;
LF960:	push	ix
	pop	hl			; rekord nem használt területének kezdete HL-be
LF963:	ld	(hl),01Ah		; fájl vége karakter elhelyezése (CTRL-Z)
	inc	hl			; bájtcím növelése
	dec	bc			; bájtszámláló csökkentése
	ld	a,b
	or	c
	jr	nz,LF963		; ismétlés a rekord végéig
	ret


;
;
;	Rekordszám és bõvítési szám növelése a belsõ DOS FCB-ben
;	in:  -
;	out: -
;
LF96C:	ld	a,(0EE19h)
	ld	l,a			; L= bõvítési szám alsó bájtja a DOS típusú FCB-bõl
	ld	a,(0EE1Bh)
	ld	h,a			; H= bõvítési szám felsõ bájtja a DOS típusú FCB-bõl
	ld	a,(0EE2Dh)		; A reg.= aktuális rekord a kiterjesztésben
	inc	a			; rekordsorszám növelése
	jp	p,LF97E			; ugrás, ha A reg. kisebb maradt 128-nál
	inc	hl			; bõvítési szám növelése
	ld	a,000h			; rekordszám nullázása
LF97E:	ld	(0EE2Dh),a		; új értékek visszaírása az FCB-be
	ld	a,l
	ld	(0EE19h),a
	ld	a,h
	ld	(0EE1Bh),a
	ret	p			; visszatérés, ha nem növekedett a bõvítési szám
					; egyébként folytatás a "rekordok száma" mezõ beállításával

;
;
;	"Rekordok száma az UPM-es funkcióknál" mezõ beállítása a belsõ DOS típusú FCB-ben
;	(a fájl mutató után a fájl végéig hátralévõ bájtok száma osztva 128-al, de max. 128)
;	in: -
;	out: CY - CY=1 -> nincs egy rekord sem a fájlban
;
LF98A:	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	ld	hl,(0DC9Ch)		; HL= fájlméret alsó szava a FISH FCB-bõl (a floppy RAM-ban)
	xor	a
	ld	b,a
	sub	l
	and	07Fh
	ld	c,a			; BC= szabad bájtok száma az utolsó 128 bájtos blokkban
	add	hl,bc			; szabad bájtok hozzáadása az aktuális fájlméret alsó szavához
	ld	bc,(0DC9Eh)		; BC= fájlméret felsõ szava
	jr	nc,LF99E		; ugrás, ha fájl utolsó blokkja nem közvetlenül egy 64kB-os határ alatt helyezkedik el
	inc	bc			; egyébként BC= fájlméret felsõ szava + 1
LF99E:	ld	a,(0DCAEh)		; A reg.= fájlmutató második bájtja
	and	0C0h
	ld	d,a			; DE= fájlmutató alsó szava lefelé kerekítve 16kB-os egységekre
	xor	a
	ld	e,a
	sbc	hl,de			; HL= fájlméret alsó szó - 16 kB-ra kerekített fájlmutató alsó szava
	push	bc			; fájlméret felsõ szava a verembe
	ex	(sp),hl			; HL= fájlméret felsõ szava, HL korábbi értéke a verembe
	ld	bc,(0DCAFh)		; BC= fájlmutató felsõ szava
	sbc	hl,bc			; 128 bájtra felkerekített fájlméret felsõ szava - fájlmutató felsõ szava
	pop	hl			; HL= az alsó szavak különbsége (a fájl utolsó 16kB-os blokkjában lévõ bájtok száma 128 bájtra felkerekítve)
	ld	b,a			; B = 000h
	jr	c,LF9BF			; ugrás, ha a fájlmutató túlmutat a fájl végén (-> rekordszám = 000h)
	ld	b,080h
	jr	nz,LF9BF		; ugrás, ha a fájlmutató nem a fájl utolsó 64kB-ján belül van (-> rekordszám = 080h)
	ld	a,h
	and	0C0h
	jr	nz,LF9BF		; ugrás, ha a fájlmutató nem a fájl utolsó 16kB-ján belül van (-> rekordszám = 080h)
	add	hl,hl
	ld	b,h			; B= fájlmutató utáni bájtok száma / 128
LF9BF:	ld	a,b
	ld	(0EE1Ch),a		; (bug? a 3. lapon a floppy RAM van) DOS FCB-ben a +00Fh bájt beállítása: rekordok száma az UPM-es funkciókhoz
	jp	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra, majd visszatérés a hívóhoz


;
;
;	Véletlen rekordszám beállítása az FCB aktuális rekordja alapján
;	in: -
;	out: -
;
LF9C6:	ld	a,(0EE2Dh)		; DOS típusú FCB-másolat aktuális rekordszáma A reg.-be


;
;
;	Véletlen rekordszám beállítása a DOS FCB-ben,
;	és ennek megfelelõen a fájlmutató beállítása a FISH FCB-ben
;	in:  A - aktuális rekordszám (0..127)
;	out: -
;
LF9C9:	push	af			; rekordszám alsó bájtja a verembe
	ld	a,(0EE1Bh)
	ld	b,a			; B= bõvítési szám felsõ bájtja a DOS FCB-bõl
	ld	a,(0EE19h)
	ld	c,a			; C= bõvítési szám alsó bájtja a DOS FCB-bõl
	pop	af
	add	a,a			; a balra léptetése eggyel (mert késõbb jobbra lépteti majd)
	srl	b			; BC osztása 2-vel
	rr	c
	rra				; BC-bõl kilépõ bit beléptetése A reg. 7. bitjére
	ld	(0EE2Eh),a		; véletlen rekordszám tárolása a DOS FCB-ben (128 bájt/rekord)
	ld	(0EE2Fh),bc
LF9E0:	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	ld	hl,0DCADh		; HL= fájlmutató címe a FISH FCB-ben (a floppy RAM-ban)
	ld	(hl),000h
	srl	b			; BC:A -ban tárolt rekordszám jobbra léptetése (szorzás 128 bájttal)
	rr	c
	rra
	rr	(hl)			; a kilépõ bit beléptetése a fájlmutató 0. bájtjának 7. bitjére
	inc	hl
	ld	(hl),a			; fájlmutató 1. bájtja
	inc	hl
	ld	(hl),c			; fájlmutató 2. bájtja
	inc	hl
	ld	(hl),b			; fájlmutató 3. bájtja (MSB)
	jp	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra, majd visszatérés a hívóhoz


;
;
;	Megnyitott FISH típusú FCB átkonvertálása az U3-ban lévõ DOS típusú FCB-be
;	in:  -
;	out: -
;
LF9F8:	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	ld	hl,0DC8Dh		; HL= fájlnév címe a FISH típusú FCB-ben (floppy RAM-ban)
	ld	de,02E0Eh		; DE= fájlnév címe a DOS típusú FCB-ben (U3 RAM-ban)
	ld	bc,0000Bh		; BC= 11 karaktert másol
	ldir				; fájlnév átmásolása
	ld	hl,0DC9Ch		; HL= fájlméret címe a FISH FCB-ben
	inc	de
	inc	de
	inc	de
	inc	de			; DE= fájlméret címe a DOS FCB-ben
	ld	c,004h
	ldir				; 4 bájt átmásolása
	ld	hl,0DCB1h		; HL= kötetazonosító címe a FISH FCB-ben
	ld	c,004h
	ldir				; 4 bájt átmásolása
	ld	hl,0DCA4h		; HL= belsõ FISH paraméterek címe az FCB-ben
	ld	c,008h
	ldir				; 8 bájt átmásolása
	jp	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra, majd visszatérés a hívóhoz


;
;
;	DOS_27h - Blokk olvasás
;	in:  DE - a megnyitott FCB-re mutat
;	     HL - felírandó szektorok száma
;	out:  A - hibajelzés: 000h - nem volt hiba  001h - hiba történt
;
LFA22:	ld	a,00Fh			; FISH funkciókód: olvasás fájlból
;
	.db	001h			; a következõ bájtokkal: LD BC,0103Eh (elfedi 'LD A,010h'-t)


;
;
;	DOS_26h - Blokk írás
;	in:  DE - a megnyitott FCB-re mutat
;	     HL - felírandó szektorok száma
;	out:  A - hibajelzés: 000h - nem volt hiba  001h - hiba történt
;
LFA25:	ld	a,010h			; FISH funkciókód: írás fájlba
	ex	af,af'			; funkciókód mentése A'-be
	push	hl			; szektorszám a verembe
	call	LF7C6			; DE-ben adott DOS típusú FCB konvertálása FISH típusú FCB-re, és letárolása a floppy RAM-ban
	call	LF8E3			; rekord puffer meghajtószámának érvénytelenítése
	ld	bc,(0EE1Bh)		; BC= rekordméret a DOS FCB-bõl (+00Eh és +00Fh mezõk)
	ld	hl,0003Fh
	xor	a
	sbc	hl,bc			; rekordméret vizsgálata
	ld	de,(0EE30h)		; DE= véletlen rekordszám felsõ szava
	jr	nc,LFA41		; ugrás, ha a rekordméret kisebb 64-nél
	ld	d,a			; véletlen rekordszám legfelsõ bájtjának nullázása
	dec	a			; A reg.= 0FFh
LFA41:	ld	(0EC94h),a		; flag beállítása: 000h-> rekordméret kisebb 64-nél   0FFh-> rekordméret >= 64 bájt
	call	LFAEB			; véletlen rekordszám felsõ szavának szorzása a rekordmérettel
	ld	a,h
	or	l
	jr	nz,LFA6F		; ugrás, ha az eredmény nem fért el 16 biten
	push	de			; eredmény alsó szava a verembe
	ld	de,(0EE2Eh)		; DE= véletlen rekordszám alsó szava
	call	LFAEB			; véletlen rekordszám alsó szavának szorzása a rekordmérettel
	pop	bc			; felsõ szó szorzata BC-be
	add	hl,bc			; alsó szó túlcsordulásának hozzáadása a felsõ szó eredményéhez
	jr	c,LFACD			; ugrás, ha az eredmény nem fér el 16 biten
	call	LE2BF			; floppy csatoló memóriájának belapozása a 3. lapra, U3 áthelyezése a 0. lapra
	ld	(0DCADh),de		; kiszámolt értékek beírása a FISH FCB fájlmutatójába
	ld	(0DCAFh),hl
	call	PG0ADR(LE2E3)		; U3 visszaállítása a 3. lapra
	pop	de			; DE= szektorszám a verembõl
	push	de			; szektorszám vissza a verembe
	ld	bc,(0EE1Bh)		; BC= rekordméret a DOS FCB-bõl (+00Eh és +00Fh mezõk)
	call	LFAEB			; szektorszám szorzása a rekordmérettel
	ld	a,h
	or	l
LFA6F:	jr	nz,LFACD		; ugrás, ha az eredmény nem fért el 16 biten
	ld	c,e			; BC= átviteli hossz bájtokban
	ld	b,d
	push	bc			; átviteli hossz a verembe is
	ex	af,af'			; funkciókód visszaállítása A reg.-be
	push	af			; kód mentése a verembe is
	call	LF879			; FISH funkció végrejhajtása a belsõ FISH FCB-vel, közvetlenül a felhasználói átviteli címre
	jr	z,LFA82			; ugrás, ha nem történt hiba
	sub	0ECh
	jr	z,LFA82			; ugrás, ha fájl vége hiba (.EOF) volt
	ld	bc,00000h		; átvitt bájtok számának nullázása
LFA82:	add	ix,bc			; átviteli memóriacím növelése az átvitt bájtok számával
	pop	af			; A reg.= funkciókód a verembõl
	ex	af,af'			; funkciókód mentése A'-be
	xor	a			; visszatérési hibakód alapértéke: 000h  és CY= 0
	pop	hl			; HL= kért átviteli hossz
	sbc	hl,bc			; ténylegesen átvitt bájtok számának kivonása
	jr	z,LFAA9			; ugrás, ha annyi bájtot vitt át, amennyit kértek
	pop	de			; DE= szektorszám a verembõl
	ld	de,(0EE1Bh)		; DE= rekordméret a DOS FCB-bõl (+00Eh és +00Fh mezõk)
	call	LFAD5			; átvitt bájtok számának osztása a rekordmérettel
	ld	a,h			; osztás maradékának vizsgálata
	or	l
	push	bc			; átvitt rekordszám egészrésze a verembe
	jr	z,LFAA7			; ugrás, ha a rekordméret egész számú többszörösét vitte át
	pop	bc			; BC= rekordszám egész része
	inc	bc			; kerekítés felfelé
	push	bc			; felkerekített rekordszám a verembe
	ex	de,hl			; osztó HL-be, maradék DE-be
	sbc	hl,de
	ld	b,h			; BC= a rekord végén található üres bájtok száma
	ld	c,l
	ex	af,af'			; funkciókód vissza A reg.-be
	cp	00Fh
	call	z,LF960			; ha olvasás volt, akkor az üres bájtokat kitölti 01Ah karakterrel (CTRL-Z)
LFAA7:	ld	a,001h			; visszatérési hibakód: 001h
LFAA9:	ex	af,af'			; hibakód mentése A'-be
	call	LF9F8			; megnyitott FISH típusú FCB átkonvertálása az U3-ban lévõ DOS típusú FCB-be
	pop	de			; DE= átvitt rekordszám
	ld	hl,(0EE2Eh)		; HL= véletlen rekordszám alsó szava a DOS FCB-bõl
	add	hl,de			; rekordszám növelése az átvvitt rekordszámmal
	ld	(0EE2Eh),hl		; új érték visszaírása
	jr	nc,LFABE		; ugrás, ha nincs átvitel a felsõ szóra
	ld	hl,(0EE30h)		; HL= véletlen rekordszám felsõ szava
	inc	hl			; felsõ szó növelése
	ld	(0EE30h),hl		; új érték visszaírása
LFABE:	push	de			; átvitt rekordszám a verembe
	ld	a,(0EC94h)		; A reg.= rekordméret flag
	or	a
	call	z,LF814			; ha rekordméret kisebb 64-nél, akkor 37 bájt hosszon,
	call	nz,LF810		; egyébként 36 bájt hosszon a belsõ FCB visszamásolása a felhasználó saját FCB-jébe 
	pop	hl			; HL= átvitt rekordszám
	ex	af,af'			; elmentett visszatérési hibakód A reg.-be
	jr	LFAD2			; ugrás a befejezésre
;
LFACD:	pop	hl			; szektorszám kivétele a verembõl
	xor	a
	ld	h,a			; HL= 0000h
	ld	l,a
	inc	a			; A reg.= 001h
LFAD2:	pop	de			; visszatérési cím és DE bemeneti értékének kivétele a verembõl
	pop	de
	ret				; közvetlen visszatérés a hívóhoz


;
;
;	Átvitt bájtok számának osztása a rekordmérettel
;	in:  BC - átvitt bájtok (osztandó)
;	     DE - rekordméret (osztó)
;	out: BC - eredmény
;	     DE - megõrzõdik
;	     HL - maradék
;
LFAD5:	xor	a			; A reg.= 000h  CY= 0
	ld	h,a			; HL= munkaregiszter (0000h)
	ld	l,a
	ld	a,010h			; A reg.= 16 bites mûvelet lesz
LFADA:	ccf				; CY invertálása
LFADB:	rl	c			; eredmény bit beléptetése
	rl	b			; osztandó bit kiléptetése CY-be
	dec	a			; ciklusszámláló csökkentése
	ret	m			; visszatérés, ha A reg. kisebb lett nullánál
	adc	hl,hl			; osztandó következõ bitjének beléptetése HL-be
	sbc	hl,de			; osztó kivonása
	jr	nc,LFADA		; ugrás, ha megvan az osztandóban
	add	hl,de			; egyébként a kivonás visszaállítása
	or	a			; CY= 0
	jr	LFADB			; folytatás a következõ bittel


;
;
;	Rekordszámok szorzása a rekordmérettel
;	in:  BC - rekordméret (szorzó)
;	     DE - rekordszám alsó vagy felsõ szava (szorzandó)
;	out: BC - megõrzõdik
;	     DE - eredmény alsó szava
;	     HL - eredmény felsõ szava
;
LFAEB:	push	bc
	ld	a,b			; szorzó felsõ bájtja A reg.-be
	ld	hl,00000h		; HL-ben lesz az eredmény alsó szava
	ld	b,010h			; B= 16-bites szorzás lesz
LFAF2:	add	hl,hl			; eredmény balra léptetése
	rl	c			; A reg.-ben és C-ben lévõ szorzó balra léptetése
	rla
	jr	nc,LFAFF		; ugrás, ha 0 a kilépõ bit
	add	hl,de			; szorzandó hozzáadása az eredményhez
	jr	nc,LFAFF		; ugrás, ha nincs túlcsordulás
	inc	c			; túlcsordulások hozzáadása C-hez
	jr	nz,LFAFF		; ugrás, ha C még nem csordult túl
	inc	a			; további átvitel hozzáadása A reg.-hez
LFAFF:	djnz	LFAF2			; ismétlés mind a 16 bitre
	ex	de,hl			; eredmény alsó szava DE-be
	ld	l,c			; eredmény felsõ szava HL-be
	ld	h,a
	pop	bc			; BC helyreállítása
	ret


;
;
;	Rendszerüzenetek táblázata
;	0. bájt - üzenet hossza
;	1. bájt - üzenet sorszáma
;	2. bájt - üzenet elsõ karaktere
;	n. bájt - lezáró 000h bájt
;
LFB06:
	.db	009h,0BCh,"Not ready",000h
	.db	00Ch,0BAh,"Verify error",000h
	.db	00Ah,0B9h,"Data error",000h
	.db	010h,0B8h,"Sector not found",000h
	.db	014h,0B7h,"Write protected disk",000h
	.db	010h,0B6h,"Unformatted disk",000h
	.db	00Eh,0B5h,"Not a DOS disk",000h
	.db	00Ah,0B4h,"Wrong disk",000h
	.db	013h,0B3h,"Wrong disk for file",000h
	.db	011h,0B1h,"Incompatible disk",000h
	.db	00Bh,0B0h,"Invalid FAT",000h
	.db	006h,001h,"Error ",000h
	.db	003h,002h," --",000h
	.db	007h,003h," drive ",000h
	.db	020h,004h,"Abort, Retry or Ignore "
	.db	"(A/R/I)? ",000h				; elõzõ sor folytatása
	.db	016h,005h,"Abort or Retry (A/R)? ",000h
	.db	002h,006h,"Aa",000h
	.db	002h,007h,"Rr",000h
	.db	002h,008h,"Ii",000h
	.db	00Fh,009h,"Insert disk for",000h
	.db	01Ch,00Ah,"Press RETURN to continue... ",000h
	.db	017h,0A1h,"Cannot find COMMAND.COM",000h
	.db	013h,093h,"Invalid COMMAND.COM",000h
	.db	010h,0F5h,"CTRL-ESC pressed",000h
	.db	00Eh,092h,"CTRL-C pressed",000h
	.db	016h,0ADh,"Disk operation aborted",000h
	.db	013h,08Ch,"COMMAND.COM too big",000h
	.db	004h,00Bh,"*** ",000h
	.db	021h,00Ch,"Insert COMMAND.COM disk "
	.db	"in drive ",000h				; elõzõ sor folytatása
	.db	017h,00Dh,"Cannot load COMMAND.COM",000h
	.db	0FFh

;
;
;	Adott sorszámú rendszerüzenet kezdõcímének meghatározása
;	in:   A - üzenet sorszáma
;	out: BC - megõrzõdik
;	     DE - nullával lezárt üzenet kezdõcíme
;	     HL - megõrzõdik
;	     CY - CY=1 -> nem található adott sorszámmal üzenet
;
LFD1F:	push	hl
	push	bc
LFD21:	ld	hl,LFB06		; HL= táblázat kezdõcíme
	ld	bc,00000h		; BC= a következõ üzenet "távolsága"
LFD27:	add	hl,bc
	ld	c,(hl)			; 0. bájt: üzenet hossza
	inc	c
	scf
	jr	z,LFD33			; ha a táblázatot záró 255-t talál, visszatér CY=1-el
LFD2D:	inc	hl
	cp	(hl)			; 1. bájt: üzenet sorszáma
	inc	hl
	jr	nz,LFD27		; ugrás a következõ üzenet vizsgálatára, ha a sorszám nem egyezik
	ex	de,hl			; egyébként a talált üzenet elsõ karakterének címe DE-be
LFD33:	pop	bc
	pop	hl
	ret


;
; ---- 199 darab kitöltõ nulla bájt ----
;

	.org	0FDFDh

;
LFDFD:	jp	LFF01			; ugrás a tényleges megszakításkiszolgáló rutinra
;
LFE00:	.db	0FDh, 0FDh, 0FDh, 0FDh	; 257 darab 0FDh bájt 0FE00h..0FF00h -ig
	.db	0FDh, 0FDh, 0FDh, 0FDh	; (a processzor IM2 módban van)
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh, 0FDh, 0FDh, 0FDh
	.db	0FDh


;
;
;	Megszakításkiszolgáló rutin belépési pontjai
;

;
;	Belépési pont, ha a CART volt a 3. lapon (U3 pedig a 0. lapon)
;
LFF01:	push	af			; egyik lehetséges belépési pont
	push	hl
	ld	hl,PG0ADR(LFF1D)	; HL= befejezõ rutin címe
	jp	PG0ADR(LFF2F)
;
;
;	Belépési pont, ha a felhasználói program futott
;
LFF09:	push	af			; másik lehetséges belépési pont
	push	hl
	ld	a,0B8h			; U3,U1,U2,U3 lapozás
	out	(002h),a
	ld	hl,LFF15		; HL= befejezõ rutin címe (a 3. lapon)
	jp	PG0ADR(LFF2F)


;
;
; 	Megszakítások befejezõ kódrészletei
;
LFF15:	ld	a,0B0h			; U0,U1,U2,U3 lapozás
	out	(002h),a
	ld	a,(0003Bh)		; A reg.= aktuális (felhasználói) memórialapozás
;
	.db	021h			; a következõ bájtokkal: "LD HL,0183EH" (elfedi "LD A,018H"-t)
;
LFF1D:	ld	a,018h			; U3,U1,VID,CART lapozás
	out	(002h),a
	pop	hl
	pop	af
	ei
	ret

;
;
;	Befejezõ rutin, ha a floppy RAM volt eredetileg a 3. lapra belapozva:
;	ugrás a floppy RAM-ba
;
LFF25:	ld	a,0F8h			; U3,U1,U2,EXT/IOMEM lapozás
	out	(002h),a		; memórialapozás beállítása
	jp	LDDEB			; ugrás a floppy RAM-ban lévõ befejezõ rutinra


;
;
;	Belépési pont, ha a floppy RAM volt eredetileg a 3. lapra belapozva
;
LFF2C:	ld	hl,PG0ADR(LFF25)	; HL= befejezõ rutin címe (visszaugrik majd a floppy RAM-ba)


;
;
;	Megszakítás-kiszolgálás fõ rutinja
;	 - meghívja az egyes részegységek (floppy és CART-ban lévõ) IT kiszolgáló rutinját
;	 - mindig a 0. lapon fut
;
;	in:  HL - befejezõ rutin címe
;	out:    -
;
LFF2F:	ld	(PG0ADR(LFF68) + 1),sp	; régi veremmutató elmentése a LFF68 címen található utasítás paraméterébe
	ld	sp,04000h		; verem elhelyezése az 0. lap végére (a rutin után, max. 74 szó fér el)
	push	hl			; regiszterek mentése
	push	ix
	push	iy
	push	bc
	push	de
	exx
	push	bc			; másodlagos regiszterkészlet mentése
	push	de
	push	hl
	ex	af,af'
	push	af
	ld	a,0F8h			; U3,U1,U2,EXT/IOMEM lapozás
	out	(002h),a		; memórialapozás beállítása
	ld	(0DFFFh),a		; memórialapozó érték a floppy belsõ változójába is (P_SAVE_COPY)
	ld	hl,(0C009h)		; HL= floppy csatoló megszakításkiszolgálójának címe
	call	PG0ADR(LFF6B)		; a LFF6B címen lévõ "JP (HL)" utasítás meghívása
	ld	a,018h			; U3,U1,VID,CART lapozás
	out	(002h),a		; memórialapozás beállítása
	call	LC53E			; megszakítás-kiszolgáló CART-ban futó részének meghívása
	ld	a,0B8h			; U3,U1,U2,U3 lapozás
	out	(002h),a		; memórialapozás beállítása
	pop	af			; másodlagos regiszterkészlet visszaállítása
	ex	af,af'
	pop	hl
	pop	de
	pop	bc
	exx
	pop	de			; további regiszterek visszaállítása
	pop	bc
	pop	iy
	pop	ix
	pop	hl
LFF68:	ld	sp,00000h		; régi veremmutató helyreállítása (belépéskor ide menti az SP eredeti értékét)
LFF6B:	jp	(hl)			; ugrás a megadott befejezõ rutinra
;

U3COPY_END	.equ	$		; eddig másolódik az U3 RAM-ba


	.org	0FFF8h

	.db	000h, 000h, 000h, 000h	; csak azért, hogy fordításkor teljesen kitöltse a 16kB-ot
	.db	000h, 000h, 000h, 000h


.end
