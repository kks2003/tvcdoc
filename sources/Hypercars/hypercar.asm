; =============================================================================
;  HYPER CARS – autóverseny, versenyek öt pályán, hét ellenféllel
;  (a program munkacíme és mappája: grandprix)
;  Videoton TV-Computer 64k, célgép: tvc64-12
; =============================================================================
;
;  Pszeudo-3D pálya piros-fehér rázókővel, mozgó hegyekkel és irányítható
;  autóval. GRAPHICS 16 mód: 128 x 240 képpont, 16 szín. Saját grafika.
;  Négy csapat két-két autóval: hét gépi ellenfél, egyszerre legfeljebb három
;  a képen (a rajtrácson négy).
;  Pálya-, kör- és nehézségválasztás, pályatérkép, időmérés. Hang
;  az egyetlen hangcsatornán; a választóban és az eredménytábla alatt
;  hangmegszakításból kevert, kétcsatornás zene. Induláskor címkép.
;
;  Irányítás botkormánnyal vagy a W, A, S, D gombokkal: fel (W) = gáz, le (S) = fék,
;  balra / jobbra = kormány. A váltó automatikus és fokozatmentes. Gáz nélkül
;  a légellenállás és a motorfék lassít, nagy sebességnél erősen. Az M billentyű ki- és bekapcsolja a hangot.
;  Választás: fel / le a sor, balra / jobbra az értéke, tűz vagy szóköz: rajt.
;
;  A gyors rajzolás elve:
;    1. A pálya a kép alján van (152–239. tv sor). A cursor-IT a 239. sor
;       végén jön, a sugár innen kb. 226 sor (45 200 órajel) múlva ér a pálya
;       tetejéhez. Levezetett: 314 sor x 200 órajel. A rajzolás ekkor indul,
;       és fentről lefelé halad, ezért nem kell második képpuffer.
;    2. Az út egy sorát egyetlen bájt írja le: 2*(bal szél - 2) + csíkszín.
;       Ha ez nem változott, a sorhoz nem nyúlunk. Ha változott, csak a két
;       rázókő keskeny csíkja íródik át, az aszfalt és a fű belseje nem.
;    3. A SCAN a látható kép alatt listát készít a változó sorokról, a
;       DRAWROAD a kép vége után ezt már csak kimásolja.
;    4. Az autó mindig az egyszínű aszfalton áll, ezért nincs maszkolás.
;       Csak akkor rajzoljuk újra, ha elmozdult.
;    5. A hegysáv csak kanyarban mozdul, és egy lépését három tv kép között
;       osztjuk meg.
;    6. Az ellenfelek képe kész, előre kicsinyített méretekből áll. Nem lehet
;       átfedés a játékos autójával, ezért itt sincs maszkolás. A hegyekkel
;       felváltva rajzolódnak, hogy egy tv képbe beleférjen minden.
;
;  Megszakítás: S3 forgatókönyv, a projekt tulajdonosának minimális
;  kezelőjével a 0038H címen (tvc-interrupts.md 6.3); zene alatt a helyén az
;  ISR másolata áll, és a cursor-IT helyett a hang-IT adja az ütemet. A program nem hív
;  operációs rendszert, és nem tér vissza a BASIC-be.
;
;  Memóriatérkép:
;    19EFH–1A02H  BASIC indítófej
;    1A03H–22F3H  kód (rutinonként rögzített kezdőcímmel)
;    2300H–23DAH  kis táblák, a zene hangmagasságai és hangszerlistája
;    2400H–2BFFH  úttáblák és csíkminták
;    2C00H–2CD7H  T2 és FRAC, a görbületi táblák előállításához
;    2C58H–2C7CH  választás, út, körhossz, parkolóhely, térkép, célvonal, zene, időmérő,
;                 a bajnokság pontjai és állapota
;    2D00H–2DFFH  változók
;    2E00H–34D5H  görbületi mutatók, betűk, autóképek, a negyedik pálya alaprajza
;    3500H–35DAH  az öt pálya; 3630H–36F7H kis táblák, az ellenfelek időmérő köre
;    3700H–3CDFH  az ellenfelek kódja
;    3D00H–3FD7H  az ellenfelek táblái
;    4000H–466BH  a zöld ellenfél képei 8 méretben
;    466CH–46C7H  a zene hangszereinek makrói
;    4700H–48FEH  a hang és a célvonal kódja
;    4900H–4AFFH  motorhang és effektek táblái
;    4B00H–50F6H  a verseny menete, versenyóra, feliratok, zenei megszakítás
;    5100H–52FBH  feliratok, pályanevek és kis táblák
;    5300H–58FEH  időmérés, végeredmény-táblázat, pályatérkép, zenelejátszó
;    5900H–5BFFH  az első három pálya alaprajza
;    5C00H–5D96H  nehézségi táblák, nevek, az ellenfelek induló adatai, esélyesek
;    5DA0H–5E47H  a gyorsasági sorrend sorsolása (SORSOL)
;    5E48H–5FE6H  lekörözés, a verseny vége a játékos nélkül (KORVALT, CK_DNF)
;    5FE7H–608BH  az ellenfelek saját íve, a lassítás határa (IVKER, AI_FEK)
;    608CH–6123H  billentyűzet, gumicsúszás (KBD, SN_GAZ)
;    6124H–64AFH  időmérő kör, START GRID, rajthelyek (INDIT, GRIDSC, RAJTHE, RES_Q, QIDOK)
;    64B0H–678CH  bajnokság, ESC (SG_BAJ … B_ALLAS, HK_ESC, MENUESC)
;    678DH–67FBH  a pálya neve, a CHAMPIONSHIP és a nehézségi szint az égen (EGFEL)
;    67FCH–6808H  a MODE sor SINGLE RACE értéke
;    6809H–692BH  pályánkénti háttér: ég és táj (BG_TEL … EF_HAT)
;    692CH–69A0H  csillogás a címen (CS_TIT, CSILLAG)
;    69A1H–69D9H  kockás szegélyű tábla (KFRAME)
;    69DAH–6A89H  kockás zászló célba érés után (ZASZLO)
;    6A8AH–6C65H  díjátadó kép és konfetti (DIJ)
;    6C66H–6C8FH  a kockás célvonal színei (LN_SZIN, LN_SOR)
;    6C90H–6CAAH  a díjátadó neveinek középre igazítása (DJ_KOZ)
;    6CABH–6CE2H  az elforduló autó (KC_KI, KDOL)
;    6CE3H–6DC4H  villogó felirat az égen (EG_KOR, EGU); 6DC5H–6FF8H  füst, por, szikra (PZ_RAJZ)
;    7000H–70FFH  induláskor színátíró tábla; utána célvonal (7000H–701BH),
;                 a zene adatai (701CH–703CH), a lejátszó verme (7100H-tól lefelé)
;    7100H–71FFH  a változók induló értékei
;    7200H–727FH  a verseny sorsolt sorrendje és az időmérő eredménye (SORN, SORP, QIDO)
;    72E0H–75DFH  a pályatérkép tiszta példánya
;    75F0H–77FFH  a rajzolólista (legfeljebb 88 x 6 bájt, lefelé nő)
;    7820H–78FFH  az ellenfelek adatai
;    7900H–79FFH  időadatok autónként
;    7A00H–7B07H  az ötödik pálya alaprajza; 7B08H–7B24H  HATTAB, KOCSIC, FOKEPC; 7B25H–7BFCH  ZFOLY, ENGFX, TB_PNEV, CD_ALL;
;                 7BFDH–7D9FH  szabad
;    7DA0H–7DBAH  a díjátadó, a zászló, a csillogás és a célvonal változói
;    7DDDH–7DFFH  a háttér rajzolójának változói (SKYC … SORBUF)
;    7E00H–7E8DH  kicsomagoló; 7E8EH–7EB3H  kis segédrutinok
;    7FFFH-tól lefelé verem
;    0100H–0AFFH és 0C00H–18FFH  versenyben a táj sávjának képe (BG_HEGY), zene
;                 közben a hullámtáblák (MUSGEN)
;    FE00H–FFAAH  (U3) a zenék kottája
;    8000H–A9FFH  (U2, a képernyő alatt) tömörített adatok, lásd UNPACK; a 9B31H-tól a címkép
;                 áll (Z_FOKEP), csak induláskor kell, és a TITKEP területére is átnyúlik
;    AA00H–AFFFH  (U2) TITKEP: a cím tiszta képe
;    B000H–BDFFH  (U2) SKYBUF: a kibontott ég; előtte rövid ideig a kibontott táj
;    C000H–E417H  (U3) KTAB, görbületi táblák; a SETUP állítja elő
;    E418H–F75BH  (U3) a másik három csapatszín; a RECOLOR állítja elő
;    F75CH–FD8BH  (U3) az ESC kérdése alatti képrész mentése
;
;  Szöveges fájl formátum: UTF-8 BOM nélkül, CRLF sorvégek.
; =============================================================================

; --- Rendszercímek. Ellenőrzött (könyv, képről): tvc-memory-paging.md 3.1,
;     tvc-interrupts.md 4.3, tvc-sound.md (PORT05, PORT06 tükörképe).
P_SAVE      EQU 0003H   ; az aktuális lapozási összetétel
IT_VECTOR   EQU 0038H   ; IM 1 belépési cím az U0 RAM-ban
M_PORT03    EQU 0B11H   ; PORT03 tükörképe
M_PORT05    EQU 0B12H   ; PORT05 tükörképe
M_PORT06    EQU 0B13H   ; PORT06 tükörképe

; --- I/O portok. Ellenőrzött (könyv, képről): tvc-hardware-io-port-reference.md
PORT_BORDER EQU 00H     ; keretszín
PORT_PAGE   EQU 02H     ; lapozás
PORT_ROW    EQU 03H     ; B3–B0: billentyűzetsor, B7–B6: IOMEM
PORT_PITCH  EQU 04H     ; a hangmagasság (PITCH) alsó 8 bitje
PORT_SND    EQU 05H     ; B7–B6 magnómotor, B5 hang-IT, B4 hang, B3–B0 PITCH
PORT_MODE   EQU 06H     ; B5–B2 hangerő, B1–B0 grafikus mód: 1X = GRAPHICS 16
PORT_ITACK  EQU 07H     ; a cursor/hang IT nyugtázása
PORT_KEY    EQU 58H     ; olvasás: billentyűoszlopok, 0 = lenyomva
PORT_CRTCA  EQU 70H     ; CRTC regisztercím
PORT_CRTCD  EQU 71H     ; CRTC regiszteradat

; --- Memória. A 90H lapozás (U0, U1, VID, U3) a könyv bittáblájából adódik;
;     Ellenőrzött (emulátor) a Kardforgatóban (tvc64-12, build nem rögzítve),
;     valódi TVC-n Feltételezés.
PAGE_U2     EQU 0B0H    ; U0, U1, U2, U3: a raktár belapozva (könyv)
PAGE_SHOW   EQU 90H
VIDEO       EQU 8000H   ; 64 bájt/tv sor (tvc-video-hardware.md)
STACKTOP    EQU 8000H   ; az első PUSH a 7FFFH címre ír (U1)
LISTTOP     EQU 7800H   ; a rajzolólista innen lefelé épül
SKYTOP      EQU 8600H   ; 24. tv sor: az ég kezdete
HILLTOP     EQU 0A100H  ; 132. tv sor: a hegysáv teteje
ROADTOP     EQU 0A600H  ; 152. tv sor: a pálya kezdete
CARROW      EQU 0B400H  ; 208. tv sor: az autó teteje (a pálya 56. sora)
HUD_SEB     EQU 8002H   ; a kijelző 1. sora a 0., a 2. sora a 12. tv sortól
PANEL       EQU 8686H   ; a választótábla: 26. tv sor, 6. bájt; 182 sor, 52 bájt
PANEL_R     EQU 9386H   ; a játékos eredménye: 78. tv sor, 6. bájt; 70 sor
PANEL_T     EQU 8680H   ; az eredménytáblák és a START GRID: 26. tv sor, 0. bájt, a képernyő teljes szélessége
MAPSCR      EQU 872BH   ; a pályatérkép az égen: 28. tv sor, 43. bájt; 48 sor, 20 bájt
MAPBUF      EQU 72E0H   ; a térkép tiszta példánya: 24 sor, soronként 32 bájt
LAMPBOX     EQU 9314H   ; a rajtlámpák kerete, 76. tv sor, 20. bájt; 36 sor, 24 bájt
LAMP1       EQU 97D7H   ; az első lámpa, 95. tv sor, 23. bájt

; --- Színek két egyforma képpontként (GRAPHICS 16, IGRB; 9. Függelék).
C_GRASS     EQU 30H     ; 4 sötétzöld
C_ROAD      EQU 3FH     ; 7 szürke
C_WHITE     EQU 0FFH    ; 15 fehér
C_LGREEN    EQU 0F0H    ; 12 zöld
C_YELLOW    EQU 0FCH    ; 14 sárga
C_RED       EQU 0CCH    ; 10 vörös
C_DRED      EQU 0CH     ; 2 sötétvörös
C_CYAN      EQU 0F3H    ; 13 kékeszöld

; --- Játékállandók.
ROADLINES   EQU 88      ; a pálya magassága tv sorban
CARLINES    EQU 30      ; az autó magassága
HILLPART    EQU 448     ; a hegysáv egy része: 7 sor x 64 bájt
LIM_L       EQU 8       ; bal korlát: a 60. sor bal csíkja 4 bájt = 8 képpont
LIM_W       EQU 46      ; az autó mozgástere képpontban (gen.js írja ki)
KERBSPD     EQU 60      ; a rázókő eddig a sebességig lassít
KERBTIME    EQU 30      ; a rázókő fékhatása ennyi tv képig tart
STRAIGHT    EQU 52      ; az egyenes görbületi szintje (0–104)
KT_MID      EQU 0D1E0H  ; KTAB (C000H) + 52 * 88: az egyenes sorai
CARTOP      EQU 56      ; az autó felső sora a pályán belül
CARBODY     EQU 60      ; innen lefelé teljes szélességű az autó
OVERLAP     EQU 8       ; elölről ennyi sornyi átfedésig nincs ütközés
TRKNO       EQU T2+88   ; a választott pálya, 0–4 (a két érték a versenyek közt megmarad)
LAPS        EQU T2+89   ; a körök száma, 1–9
DIST        EQU T2+90   ; a rajttól megtett csíkpárok
LAPLEN      EQU T2+92   ; a kör hossza csíkpárban
LEVEL       EQU T2+94   ; nehézség: 0 EASY, 1 MEDIUM, 2 HARD
SELROW      EQU T2+95   ; a választótábla kijelölt sora, 0–4
PARKB       EQU T2+96   ; a célvonal helye + 19 csíkpár (PARK)
MAPP        EQU T2+98   ; a pálya pontjainak címe (MAPMK)
LNPOS       EQU T2+100  ; a következő célvonal helye, csíkpár a rajttól
LNOLD       EQU T2+102  ; a kirajzolt célvonal: sorok száma (0 = nincs), felső sor
TITON       EQU T2+104  ; 1 = a kijelzősávban a játék címe látszik
MUSF        EQU T2+105  ; 1 = szól a zene
FRM         EQU T2+106  ; zene közben 1 = új tv kép kezdődött
SEED        EQU T2+107  ; a sorsolás 16 bites magja, a versenyek közt megmarad
SORN        EQU 7200H   ; a nevek és színek a sorsolt sorrendben, 8 × 12 bájt
SORP        EQU 7260H   ; helyenként a pilóta sorszáma, 8 bájt
QIDO        EQU 7270H   ; az időmérő köridők a SORN rekeszei szerint, 8 × 2 bájt
QSZOR       EQU 24      ; az ellenfelek időmérő idejének véletlen szórása, tv kép
RAJTH       EQU T2+109  ; a játékos rajthelye, 1–8: ennyi csíkpárral áll a célvonal mögött
QSTAT       EQU T2+110  ; 0 = nincs időmérő, 1 = az időmérő kör tart, 2 = megvan az eredménye
QUAL        EQU T2+111  ; beállítás: 0 = QUALI YES, 1 = NO
LAPSV       EQU T2+112  ; a beállított körszám őrzője az időmérő kör alatt
PONT        EQU T2+113  ; a bajnokság pontjai pilótánként, 8 bájt; az utolsó a játékosé
CHAMP       EQU T2+121  ; beállítás: MODE: 0 = CHAMPIONSHIP, 1 = SINGLE RACE
BFUT        EQU T2+122  ; 0 = nem tart bajnokság, 1–3 = a bajnokság ennyiedik versenye
ESCO        EQU T2+123  ; az ESC előző állapota (08H = lenyomva)
ESVAL       EQU T2+124  ; a megszakítás kérdésének kijelölt válasza: 0 = NO, 1 = YES
BSOR        EQU 2D28H   ; a pilóták sorszáma a verseny befutási sorrendjében, 8 bájt
ESWIN       EQU 940AH   ; a megszakítás kérdésének ablaka: 80. tv sor, 10. bájt; 36 sor, 44 bájt
ESMENT      EQU 0F75CH  ; az ablak alatti kép mentése (U3), 1584 bájt, F75CH–FD8BH
LNBOX       EQU 7000H   ; a LINE munkaterülete (induláskor az RCTAB): autók
LNCOL       EQU 7016H   ; a festendő szín: páros, páratlan, páros bájtoszlop
LNBOT       EQU 7019H   ; az utolsó festendő sor + 1
LNSP        EQU 701AH   ; az SP őrzője festés közben

; --- A háttér. A táj (hegysáv) kicsomagolt képe: 7, illetve 13 sor, soronként egy lap. Zene
;     közben ugyanitt a hullámtáblák vannak (MUSGEN).
SKYBUF      EQU 0B000H  ; az U2 lapon: a kibontott ég, 56 sor x 64 bájt (a verseny végéig megmarad)
FOKBUF      EQU 0C000H  ; induláskor a kibontott címkép (U3), utána a KTAB helye
TITKEP      EQU 0AA00H  ; az U2 lapon: a címsáv (24 sor) tiszta képe, a képernyővel azonos beosztásban
DOBH        EQU 7DA0H   ; a végső sorrend pilótái (7DA0H–7DACH, hézagosan); a díjátadóhoz a 0., 2. és 3. bájt kell
ZK          EQU 7DB6H   ; a zászló most rajzolt oszlopa, 0–12
ZF          EQU 7DB7H   ; a zászló hullámának állása (közvetlenül a ZK után)
CSP         EQU 7DB8H   ; a csillogó sáv helye: 0–65 a címen, fölötte szünet
KFN         EQU 7DB9H   ; a konfetti képszámlálója
LNMID       EQU 7DBAH   ; a célvonal alsó kockasorának első sora
ZBUF        EQU 7DBBH   ; a menü zenéjének mentett állása a ZFOLY alatt, 34 bájt
EGHELY      EQU 9093H   ; a villogó felirat helye: 66. tv sor, 19. bájt
KOCSI       EQU 0F75CH  ; versenyben az elfordult autó képei: jobbra, KOCSI2-től balra; alakjuk a CARIMG-é
KOCSI2      EQU 0FA2AH  ; KOCSI + 718
TDKES       EQU 4       ; ennyi képig tartó kormányzás után fordul el az autó
KONF        EQU 7600H   ; 24 x 8 bájt konfetti a rajzolólista helyén (laphatáron); az úttal együtt nem él
EGTOP       EQU 9300H   ; 76. tv sor: az ég képének (SKYBUF) teteje; fölötte az ég egyszínű
SKYC        EQU 7DDDH   ; az ég egyszínű részének színe (két képpont)
BGN         EQU 7DDEH   ; a képernyőn lévő háttér pályája, 0–4
BG_W        EQU 7DDFH   ; a kirajzolandó szélesség: a bal és a jobb szélen ennyi bájt (32 = az egész kép)
SORBUF      EQU 7DE0H   ; 32 bájt: átmeneti hely az U2 és a képernyő között (egyszerre csak egyik látszik)
HEGY1       EQU 0100H
HEGY2       EQU 0C00H
TITBUF      EQU 0C00H   ; a kicsomagolt címgrafika, csak a kirajzolásáig
PATTAB      EQU 0FE00H  ; a kicsomagolt kotta az U3-ban

; --- Zene. Az IS_ nevek a 0038H-ra másolt megszakításkezelő (ISR) futás közben
;     módosított operandusai.
MSPSV       EQU 701CH   ; a főprogram SP-je a lejátszó futása alatt
MTCK        EQU 701EH   ; a következő tizenhatodig hátralévő képek
MSPD        EQU 701FH   ; tempó: tv kép / tizenhatod
MCH1        EQU 7020H   ; az 1. csatorna (dallam) adatai, 16 bájt
MCH2        EQU 7030H   ; a 2. csatorna (basszus és dob) adatai
MUSTK       EQU 7100H   ; a lejátszó verme innen lefelé
W_A0        EQU 1       ; a csend hullámlapja az 1. csatornán
W_B0        EQU 0DH     ; és a 2.-on
IS_ST1      EQU 003DH
IS_ST2      EQU 0042H
IS_W2       EQU 0047H
IS_W1       EQU 004BH
IS_N        EQU 0052H
IS_CNT      EQU 0056H
IS_PH       EQU 0062H
STAT        EQU 7900H   ; az autók időadatai (lásd LT_INIT)
VARSAV      EQU 7100H   ; a változók lapjának induló másolata
G_COLON     EQU 37      ; a kettőspont és a pont jelkódja (gen.js, GL)
G_DOT       EQU 38
G_DASH      EQU 40
G_LT        EQU 42      ; < és >
G_GT        EQU 43
FEKH        EQU 20      ; ennyi képig tartó fékezés után csúsznak a gumik (0,4 mp)

; --- Ellenfelek. Egy autó adatai 32 bájton, CARS-tól; a mezők eltolása:
CARS        EQU 7820H   ; a hét ellenfél adatai; az induló értékük a CARINI
OPIMG2      EQU 0E418H  ; a RECOLOR készítette képkészletek kezdete (U3)
OPLEN       EQU 1644    ; egy szín képkészletének hossza
RCTAB       EQU 7000H   ; munkaterület a színek átírásához
; a 0–3. bájt a távolság a játékostól: 1/65536 csíkpár, 32 bites, előjeles;
; mindig a pálya mentén legközelebbi, legfeljebb fél kör
O_SPD       EQU 4       ; sebesség, 8.8
O_LAT       EQU 6       ; sáv: 0 bal szél – 32 jobb szél
O_LTG       EQU 7       ; célsáv
O_PACE      EQU 8       ; saját legnagyobb tempó
O_IDX       EQU 9       ; távolságindex, 0FFH = nem látszik
O_IMG       EQU 10      ; a szín képkészletének címe
O_CW        EQU 12      ; ennyivel lassabb kanyarban a CVTAB-nál
O_RB        EQU 13      ; ennyi csíkpár előnynél kezd lassítani
O_KOR       EQU 14      ; ennyi teljes körrel van még előbbre, előjeles (KORVALT)
O_NT        EQU 16      ; új kép: felső sor
O_NR        EQU 17      ; sorok száma, 0 = nem látszik
O_NX        EQU 18      ; bájtoszlop
O_NW        EQU 19      ; bájtszélesség
O_NI        EQU 20      ; a kép címe
O_OT        EQU 22      ; a képernyőn lévő kép ugyanígy
O_OR        EQU 23
O_OX        EQU 24
O_OW        EQU 25
O_CHG       EQU 28      ; nem 0: változott, rajzolni kell

            ORG 6639    ; = 19EFH

; ---------------------------------------------------------------------------
;  20 bájtos BASIC indítófej: a „10 PRINT USR(6659)” BASIC sor.
;  Ellenőrzött: pontos bájtsorozat a tvc-cas-and-basic-loader.md 1.
;  szakaszából; feltételezett tokenértékek alapján nem módosítható.
; ---------------------------------------------------------------------------
BASICHDR:   DB 0FH,0AH,00H,0DDH   ; BASIC sor/token bájtok
            DB ' USR'             ; ASCII: szóköz, U, S, R
            DB 96H                ; nyitó zárójel tokenje
            DB '6659'             ; belépési cím (1A03H) decimálisan
            DB 95H,0FFH           ; záró zárójel, sorvége
            DB 0,0,0,0,0          ; kitöltés 20 bájtra

; =============================================================================
;  START – belépési pont (1A03H = 6659), egyszeri előkészítés
; =============================================================================
START:      DI                    ; a saját kezelő beírásáig nincs IT
            LD SP,STACKTOP
            LD A,PAGE_SHOW
            LD (P_SAVE),A         ; a könyv szabálya szerint előbb a feljegyzés
            OUT (PORT_PAGE),A     ; innen végig ez a lapozás él
; --- Hang és hang-IT ki, a magnómotor bitjei (B7–B6) változatlanok.
            LD A,(M_PORT05)
            AND 0C0H
            OUT (PORT_SND),A
; --- GRAPHICS 16, hangerő 0, a nyomtató /STROBE bitje (B7) változatlan.
            CALL CK_BE            ; a címkép az U3-ra, a képernyő fekete; A = M_PORT06
            AND 0C0H
            OR 02H
            OUT (PORT_MODE),A
; --- Kártyamegszakítások tiltása: a minimális kezelő csak a cursor-IT-t
;     nyugtázza. Ellenőrzött (könyv, képről): tvc-interrupts.md 3.1.
            XOR A
            OUT (58H),A
            OUT (59H),A
            OUT (5AH),A
            OUT (5BH),A
            OUT (PORT_BORDER),A   ; fekete keret
            CALL CK_KI            ; a címkép a képernyőre, majd a SETUP: a táblák
; --- CRTC: 6 (regiszter, adat) pár a gyári értékekkel.
            LD HL,CRTC_T
            LD B,6
ST_CRTC:    LD A,(HL)
            OUT (PORT_CRTCA),A
            INC HL
            LD A,(HL)
            OUT (PORT_CRTCD),A
            INC HL
            DJNZ ST_CRTC
; --- A minimális megszakításkezelő a 0038H címre.
            LD HL,IT_CODE
            LD DE,IT_VECTOR
            LD BC,4
            LDIR
            OUT (PORT_ITACK),A    ; az esetleg függő IT törlése
            EI
            JP UPINIT             ; a kotta kicsomagolása, utána a RACE0
            DS 1A4FH-$

; =============================================================================
;  MAIN – főciklus, körönként egy tv kép (50/másodperc)
;  A HALT a 239. tv sor végén engedi tovább a programot. Előbb a rajzolás jön
;  fentről lefelé, hogy a sugár előtt haladjon, utána a számítás. Ha egy kör
;  egyszer túllépi a tv képet, a következő HALT a rákövetkező képnél indul.
; =============================================================================
MAIN:       HALT
            CALL PZ_KEZD          ; füst, por, szikra le, majd a DRAWHILL
            CALL CARERASE         ; a régi autó kilógó széle
            CALL DRAWROAD
            CALL OPPDRAW
            CALL PZ_RAJZ          ; az autó, a célvonal, füst, por, szikra
            CALL CONTROL          ; botkormány, sebesség, oldalirány
            CALL TRACKSTEP        ; haladás a pályán, kanyar, hegyek
            CALL LIMIT            ; az autó az aszfalton marad
            CALL KERBDRAG         ; a rázókő utóhatása
            CALL OPPS3            ; ellenfelek, ütközés, helyezés
            CALL SCAN             ; a következő kép útlistája
            CALL CLOCK            ; óra, körök, kijelző
            CALL SOUND
            CALL MAPSTEP          ; egy autó pöttye a pályatérképen
            JR MAIN
; ---------------------------------------------------------------------------
;  TITLE – a DRAWSCENE része: a játék neve a (már fekete) kijelzősávba
;  A címkép 22 sor x 58 bájt, az 1. tv sor 3. bájtjától. A TITON jelzi, hogy a
;  sáv most a címé, a kijelző nem írhat bele. Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
TITLE:      LD HL,0
            LD (LNOLD),HL         ; az új képen még nincs célvonal
            LD A,1
            LD (TITON),A
            CALL TI_UP            ; kicsomagolás; HL = a kép
            LD DE,VIDEO+67
TI_M:       LD A,22               ; innen a CS_TIT is hívja, az U2-re
TI_1:       LD BC,58
            LDIR
            EX DE,HL
            LD C,6                ; a következő tv sorig (B = 0)
            ADD HL,BC
            EX DE,HL
            DEC A
            JR NZ,TI_1
            RET
; --- STHUD: a STATIC vége. Amíg a cím látszik, csak a képszámláló lép.
STHUD:      LD A,(TITON)
            OR A
            JP Z,HUD
            JP CK_6
; --- LSTART: a választás után: zene ki, a cím helyére a kijelző feliratai (a
;     jegyeit a HUD írja ki, mert a HSHOWN még érvénytelen), majd a rajt.
LSTART:     CALL MUSOFF           ; a hátteret már a SCENE előállította
            XOR A
            LD (TITON),A
            LD HL,VIDEO
            LD BC,0600H
            CALL FILL
            CALL LABELS
            JP LT_INIT
; --- O4_END: az OPPS3 vége. A harmadik autó távolságindexe visszakerül (a SET nem
;     állítja a carryt), és a negyediknek a harmadik mellett is el kell férnie.
O4_END:     POP BC
            POP HL
            LD D,L
            SET 3,L
            SET 0,L
            LD (HL),B
            RET NC                ; nincs negyedik
            LD A,D
            CALL FITS
            RET C
            JP O3_HIDE
            DS 1AD0H-$

; =============================================================================
;  DRAWROAD – a SCAN listájának kirajzolása
;  Egy listaelem három szó, a kivétel sorrendjében:
;    AF: A = a bal csík vége és a jobb csík kezdete közti távolság (F érdektelen)
;    HL: a csíkminta címe, a bal és a jobb csík egymás után
;    DE: a bal csík videocíme
;  Az LDI nem bántja az A-t, és egy sor 64 bájtján belül nincs átvitel E-ből.
;  Három ciklus van a 3, 4 és 5 bájtos csíkokhoz. B a számláló; az LDI BC-t is
;  csökkenti, ezért C minden sorban nagy értéket (D >= 0A6H) kap, így B ép.
;  A megszakítás engedélyezve maradhat: a verem már kiolvasott részére ír.
;  Változik: AF, BC, DE, HL.
; =============================================================================
DRAWROAD:   LD (SPSAVE),SP
            LD SP,(LISTSP)
            LD A,(N3)             ; távoli sorok, fent
            OR A
            JR Z,DR_4
            LD B,A
DR_L3:      POP AF
            POP HL
            POP DE
            LD C,D                ; B védelme
            LDI                   ; bal csík
            LDI
            LDI
            ADD A,E               ; át a jobb csíkra
            LD E,A
            LDI                   ; jobb csík
            LDI
            LDI
            DJNZ DR_L3
DR_4:       LD A,(N4)             ; középső sorok
            OR A
            JR Z,DR_5
            LD B,A
DR_L4:      POP AF
            POP HL
            POP DE
            LD C,D
            LDI
            LDI
            LDI
            LDI
            ADD A,E
            LD E,A
            LDI
            LDI
            LDI
            LDI
            DJNZ DR_L4
DR_5:       LD A,(N5)             ; közeli sorok
            OR A
            JR Z,DR_END
            LD B,A
DR_L5:      POP AF
            POP HL
            POP DE
            LD C,D
            LDI
            LDI
            LDI
            LDI
            LDI
            ADD A,E
            LD E,A
            LDI
            LDI
            LDI
            LDI
            LDI
            DJNZ DR_L5
DR_END:     LD SP,(SPSAVE)
            RET
            DS 1B40H-$

; =============================================================================
;  DRAWCAR – a játékos autója, csak ha elmozdult vagy elfordult (TDIR)
;  A képnek nincs aszfaltszínű pereme, ezért az autó egészen a rázókő mellé
;  állhat. A régi hely kilógó szélét a CARERASE törli, még az út rajzolása
;  előtt. A tető négy sora két-két bájttal keskenyebb: ott a kanyarodó rázókő
;  már közelebb jár, mint a karosszéria magasságában.
;  Változik: AF, BC, DE, HL, IY.
; =============================================================================
DRAWCAR:    LD A,(TDIR)
            LD B,A
            LD HL,TOLD
            CP (HL)
            LD (HL),A
            LD A,(CARPX)          ; a jelző marad
            LD HL,OLDX
            JR NZ,DC_GO           ; elfordult: helyben is újra kell rajzolni
            CP (HL)
            RET Z                 ; áll: nincs rajzolás
DC_GO:      LD (HL),A
            LD HL,CARIMG
            DEC B
            JP M,DC_IMG           ; 0: egyenes
            LD HL,KOCSI
            JR Z,DC_IMG           ; 1: jobbra
            LD HL,KOCSI2          ; 2: balra
DC_IMG:     LD BC,0408H           ; a tető: 4 sor, 8 bájt
            SRL A                 ; bájt = képpont / 2, carry = paritás
            JR NC,DC_EVEN
            LD DE,CARIMG2-CARIMG
            ADD HL,DE             ; az 1 képponttal eltolt változat
            INC C                 ; minden sora egy bájttal szélesebb
DC_EVEN:    INC A                 ; a tető 2 bájttal beljebb kezdődik
            INC A
            LD E,A
            LD D,HIGH CARROW      ; a sorcím alsó bájtja 0
            PUSH BC
            CALL DC_PART
            POP BC
            DEC E
            DEC E
            LD A,C
            ADD A,4               ; a karosszéria: 12 vagy 13 bájt
            LD C,A
            LD B,26
            JP DC_PART
            DS 1B90H-$

; =============================================================================
;  SETUP – egyszeri előkészítés: a görbületi táblák, majd a csapatszínek
;  KTAB az U3-ban: 105 szint (-52…+52 képpont kitérés a horizonton) x 88 sor,
;  a KCUR formátumában. A középső szint az egyenes. A kifelé következő szint
;  az előzőből készül: soronként összegyűlik a T2 = 256 * (távolság aránya)^2,
;  és minden túlcsordulás 1 képpontnyi eltolás, jobbra és balra tükrözve.
;  Letiltott megszakítással fut. Változik: minden regiszter.
; =============================================================================
SETUP:      LD HL,KCUR            ; az egyenes sorai
            LD DE,KT_MID
            LD BC,ROADLINES
            LDIR
            LD HL,FRAC
            LD B,ROADLINES
SU_FR:      LD (HL),80H           ; fél egység: kerekítés
            INC L
            DJNZ SU_FR
            LD IX,KT_MID          ; jobb kanyarok, felfelé
            LD IY,KT_MID          ; bal kanyarok, lefelé
            LD A,STRAIGHT         ; 52 szint mindkét irányban
SU_LEV:     PUSH AF
            LD HL,T2
            LD DE,FRAC
            LD B,ROADLINES
SU_ROW:     LD A,(DE)
            ADD A,(HL)
            LD (DE),A
            SBC A,A               ; 0FFH, ha átcsordult
            ADD A,A               ; -2 vagy 0: a bájt 2 * képpont
            LD C,A
            ADD A,(IY+0)
            LD (IY-88),A          ; a következő bal szint
            LD A,(IX+0)
            SUB C
            LD (IX+88),A          ; a következő jobb szint
            INC IX
            INC IY
            INC E
            INC L
            DJNZ SU_ROW
            LD DE,-176            ; IY az imént írt szint elejére
            ADD IY,DE
            POP AF
            DEC A
            JR NZ,SU_LEV
            JP RECOLOR
            DS 1BE0H-$

; =============================================================================
;  KERBDRAG – a rázókő utóhatása
;  A LIMIT érintéskor beállítja a KERBT számlálót. Amíg ez nem telik le, az
;  autó képenként 4 km/h-t veszít KERBSPD-ig. Így a rázókőnek ütközni mindig
;  rosszabb, mint időben lassítani. Változik: AF.
; =============================================================================
KERBDRAG:   LD A,(KERBT)
            OR A
            RET Z
            DEC A
            LD (KERBT),A
            LD A,(SPD+1)
            CP KERBSPD
            RET C
            SUB 4
            LD (SPD+1),A
            RET
; ---------------------------------------------------------------------------
;  HILLSTEP – a hegysáv egy lépése. Ha az előző lépés rajza még nem készült el,
;  a HACC a csúcson marad, és a következő képen újra próbálkozik.
;  Be: HL = HACC, B = irány. Változik: AF.
; ---------------------------------------------------------------------------
HILLSTEP:   LD A,(HPART)
            OR A
            JR Z,HS_GO
            LD (HL),0FFH
            RET
HS_GO:      LD A,(HOFS)
            ADD A,B
            AND 7FH               ; 128 bájtos ismétlődés
            LD (HOFS),A
            LD A,3
            LD (HPART),A          ; három részletben rajzolódik
            RET
            DS 1C40H-$

; =============================================================================
;  TRACKSTEP – haladás, szakaszváltás, görbület, hegymozgás
;  POS egésze a csíkfázis (256 = egy piros-fehér pár), képenként SPD/4 a
;  növekménye: 240 km/h-nál 60, tehát a csík sosem lép fél periódust, és nem
;  látszik visszafelé mozogni.
;  Változik: AF, BC, DE, HL.
; =============================================================================
TRACKSTEP:  LD HL,(SPD)
            SRL H
            RR L
            SRL H
            RR L
            LD DE,(POS)
            ADD HL,DE
            LD (POS),HL
            JR NC,TR_CURVE        ; nem telt le csíkpár
            LD HL,(DIST)
            INC HL
            LD (DIST),HL
            LD HL,TRKREM
            DEC (HL)
            JR NZ,TR_CURVE        ; a szakasz még tart
            LD HL,(TRKPTR)
            LD A,(HL)
            OR A
            JR NZ,TR_SEG
            LD HL,LAP             ; 0 = a kör vége: új kör
            INC (HL)
            LD HL,(TRKBASE)
            LD A,(HL)
TR_SEG:     LD (TRKREM),A
            INC HL
            LD A,(HL)
            LD (CTARG),A
            INC HL
            LD (TRKPTR),HL
; --- A görbület a sebességgel arányos ütemben közelít a szakasz értékéhez,
;     egyszerre 1 szinttel. Egy szint a horizonton is csak 1 képpont, ezért a
;     csíkok 1 bájtos pereme mindig letörli a régi szélt.
TR_CURVE:   LD A,(SPD+1)
            LD HL,LEVACC
            ADD A,(HL)
            LD (HL),A
            JR NC,TR_HILL
            DEC HL                ; HL = CLEV
            LD A,(CTARG)
            CP (HL)
            JR Z,TR_HILL
            INC (HL)              ; az INC nem bántja a carry-t
            JR NC,TR_COPY
            DEC (HL)              ; a cél kisebb: összesen -1
            DEC (HL)
TR_COPY:    LD A,(HL)             ; az új szint 88 bájtos sora a KCUR-ba
            ADD A,A               ; legfeljebb 208
            LD L,A
            LD H,HIGH LEVPTR
            LD E,(HL)
            INC L
            LD D,(HL)
            EX DE,HL
            LD DE,KCUR
            LD BC,ROADLINES
            LDIR
; --- Hegyek: |görbület| * (sebesség / 64) / 2 gyűlik, túlcsorduláskor egy
;     bájtos (2 képpontos) lépés. Legfeljebb 78/256 képenként. A lépést a
;     HILLSTEP teszi meg, ha az előző lépés rajza már kész.
TR_HILL:    LD A,(CLEV)
            SUB STRAIGHT
            LD B,1                ; jobb kanyar: a hegyek balra mennek
            JR NC,TR_HABS
            NEG
            LD B,0FFH             ; bal kanyar
TR_HABS:    LD C,A
            LD A,(SPD+1)
            RLCA
            RLCA
            AND 3
            RET Z                 ; 64 km/h alatt állnak a hegyek
            LD E,A
            XOR A
TR_HADD:    ADD A,C               ; legfeljebb 3 * 52
            DEC E
            JR NZ,TR_HADD
            SRL A
            LD HL,HACC
            ADD A,(HL)
            LD (HL),A
            RET NC
            JP HILLSTEP
            DS 1CD0H-$

; =============================================================================
;  LIMIT – az autó nem hagyhatja el az aszfaltot
;  A karosszéria legfelső sorához (a pálya 60. sora) mér, mert lejjebb az út
;  már szélesebb: az autó első bájtja a bal csík utáni, utolsó bájtja a jobb
;  csík előtti bájtig mehet. Így 1–3 képpontra közelíti meg a rázókövet, és az
;  út frissítése sosem ír bele az autóba. Ha az autó a korlátnak ütközik, az a
;  rázókő érintése: elindul a KERBDRAG fékhatása.
;  Változik: AF, BC.
; =============================================================================
LIMIT:      LD A,(KCUR+CARBODY)
            RRCA
            AND 7EH               ; 2 * a bal csík kezdő bájtja
            ADD A,LIM_L
            LD B,A                ; legkisebb hely
            ADD A,LIM_W
            LD C,A                ; legnagyobb hely
            LD A,(CARPX)
            CP B
            JR C,LI_HIT           ; túl balra
            CP C
            RET C
            RET Z                 ; a megengedett sávban van
            LD B,C                ; túl jobbra
LI_HIT:     LD A,B
            LD (CARPX),A
            XOR A
            LD (CARX),A           ; a törtrész törlése
            LD A,KERBTIME
            LD (KERBT),A
            LD A,B
            SUB C                 ; bal oldalon kisebb, jobb oldalon egyenlő
            SBC A,A
            LD (POLD),A           ; a por oldala: 0FFH bal, 0 jobb
            RET
            DS 1D00H-$

; =============================================================================
;  SCAN – a változó pályasorok listája a következő képhez
;  Alulról felfelé halad és veremként épít, így a DRAWROAD fentről lefelé kapja
;  a sorokat. A lista közben az SP, ezért CALL helyett az IY a visszatérési
;  cím. A megszakítás engedélyezve maradhat: a lista alá ír.
;  Ki: LISTSP, N3, N4, N5, OLD. Változik: AF, BC, DE, HL, IX, IY.
; =============================================================================
SCAN:       LD (SPSAVE),SP
            LD SP,LISTTOP
            LD A,(POS+1)
            LD C,A                ; csíkfázis
            LD L,87               ; a legalsó pályasor
            LD B,11               ; 87–77. sor: 5 bájtos csíkok
            LD IY,SC_R5
            JR SC_PART
SC_R5:      LD (N5),A
            LD B,66               ; 76–11. sor: 4 bájtos csíkok
            LD IY,SC_R4
            JR SC_PART
SC_R4:      LD (N4),A
            LD B,11               ; 10–0. sor: 3 bájtos csíkok
            LD IY,SC_R3
            JR SC_PART
SC_R3:      LD (N3),A
            LD (LISTSP),SP
            LD SP,(SPSAVE)
            RET
; --- B sor feldolgozása az L-ediktől felfelé. Ki: A = a listára vett sorok.
SC_PART:    LD IX,0               ; számláló
SC_LINE:    LD H,HIGH DEPTH
            LD A,(HL)
            ADD A,C               ; távolság + megtett út
            RLA                   ; B7 (a csík színe) a carry-be
            INC H                 ; KCUR
            LD A,(HL)
            ADC A,0               ; a szín a B0 helyére
            INC H                 ; OLD
            CP (HL)
            JR Z,SC_NEXT          ; a sor képe nem változott
            LD (HL),A
            RRCA                  ; B7 = paritás, B6 = szín,
            RRCA                  ; B5–B0 = a csík kezdő bájtja
            LD D,A
            AND 3FH
            INC H                 ; ROWLO
            OR (HL)
            LD E,A
            LD A,D
            AND 0C0H
            INC H                 ; ROWHI
            LD D,(HL)
            PUSH DE               ; videocím
            INC H                 ; KOFS
            OR (HL)
            LD E,A
            LD D,HIGH PAT
            PUSH DE               ; mintacím
            INC H                 ; RD
            LD D,(HL)
            PUSH DE               ; a jobb csík távolsága (A-ba kerül)
            INC IX
SC_NEXT:    DEC L
            DJNZ SC_LINE
            PUSH IX               ; IX alsó bájtja az A-ba
            POP DE
            LD A,E
            JP (IY)
            DS 1D70H-$

; =============================================================================
;  HUD – kijelző: sebesség, helyezés, kör
;  Nyolc képes ciklus, hogy egy képre kevés munka jusson. A 0–5. képen egy-egy
;  jegy kerül ki, ha megváltozott; a 6. képen a sebesség, a 7. képen a kör és a
;  helyezés jegyei készülnek el. A sebesség így másodpercenként 6-szor frissül.
;  Változik: AF, BC, DE, HL.
; =============================================================================
HUD:        LD HL,HPH
            LD A,(HL)
            INC A
            AND 7
            LD (HL),A
            CP 6
            JP Z,HU_SPD
            JP NC,HU_LAP
            ADD A,LOW HBUF
            LD L,A
            LD E,(HL)             ; a kívánt jegy
            ADD A,6
            LD L,A                ; HSHOWN
            LD A,E
            CP (HL)
            RET Z
            LD (HL),A
            LD C,E
            LD A,L
            ADD A,6
            LD L,A                ; HADR
            LD E,(HL)
            LD D,HIGH HUD_SEB
            LD A,C
            JR DIGOUT
            DS 1D9BH-$
; ---------------------------------------------------------------------------
;  DIGOUT – egy jel (4 x 10 képpont, a betűsorok kettőzve) a képernyőre
;  Be: A = jelkód, DE = videocím (a cím B6 bitje 0, páros tv sor).
;  Ki: DE a következő jel helye. BC megmarad, AF és HL változik.
; ---------------------------------------------------------------------------
DIGOUT:     PUSH BC
            PUSH DE
            LD L,A
            LD H,0
            ADD HL,HL             ; 2 * kód
            LD C,L
            LD B,H
            ADD HL,HL
            ADD HL,HL             ; 8 * kód
            ADD HL,BC             ; 10 * kód: egy jel 10 bájt
            LD BC,FONT
            ADD HL,BC
            EX DE,HL              ; DE = betűkép, HL = képernyő
            LD B,5
            LD A,(HCOL)
            LD C,A                ; a maszkból színt csináló bájt
DO_ROW:     LD A,(DE)
            INC DE
            AND C
            LD (HL),A
            SET 6,L               ; a következő tv sor
            LD (HL),A
            INC L
            LD A,(DE)
            INC DE
            AND C
            LD (HL),A
            RES 6,L               ; vissza a felső sorba
            LD (HL),A
            LD A,127              ; két tv sorral lejjebb, egy bájttal balra
            ADD A,L
            LD L,A
            JR NC,DO_NC
            INC H
DO_NC:      DJNZ DO_ROW
            POP DE
            INC DE
            INC DE
            POP BC
            RET
            DS 1DDCH-$
; ---------------------------------------------------------------------------
;  PRINT – 0FFH-val zárt jelkódsor kiírása. Be: HL = szöveg, DE = videocím.
; ---------------------------------------------------------------------------
PRINT:      LD A,(HL)
            INC HL
            CP 0FFH
            RET Z
            PUSH HL
            CALL DIGOUT
            POP HL
            JR PRINT
            DS 1DF0H-$

; =============================================================================
;  DRAWSCENE – az induló kép: kijelző, ég, fű, aszfalt, feliratok
;  Az ég és a táj a pályáé (BG_TEL). A rázókövet és az autót a főciklus első körei rajzolják ki.
;  Változik: AF, BC, DE, HL.
; =============================================================================
DRAWSCENE:  LD HL,VIDEO
            LD BC,0600H           ; 24 tv sor fekete kijelző
            XOR A
            CALL FILL
            CALL BG_TEL           ; cím, ég és táj: a 24–151. tv sor
            JR DS_FU
            DS 1E05H-$
DS_FU:      LD HL,ROADTOP
            LD BC,1600H           ; 88 tv sor fű
            LD A,C_GRASS
            CALL FILL
            JR DS_ROAD
            DS 1E25H-$
; --- Aszfalt: a két csík közti rész. A 3 bájtos csíkoknál ez két bájttal
;     belelóg a jobb csíkba, de azt az első DRAWROAD felülírja.
DS_ROAD:    LD L,0
DS_AS:      LD H,HIGH KCUR
            LD A,(HL)
            RRCA
            RRCA
            AND 3FH               ; a bal csík kezdő bájtja
            INC H
            INC H                 ; ROWLO
            OR (HL)
            LD E,A
            INC H                 ; ROWHI
            LD D,(HL)
            INC H
            INC H                 ; RD
            LD B,(HL)
            INC B
            INC B                 ; RD + 2 bájt
            INC E
            INC E
            INC E                 ; a 3. bájttól
            LD A,C_ROAD
DS_A2:      LD (DE),A
            INC E
            DJNZ DS_A2
            INC L
            LD A,L
            CP ROADLINES
            JR NZ,DS_AS
            RET
            DS 1E63H-$
FILL:       LD (HL),A
            LD D,H
            LD E,L
            INC DE
            DEC BC
            LDIR                  ; a már beírt bájt másolódik tovább
            RET
            DS 1E70H-$

; =============================================================================
;  DRAWHILL – a hegysáv egyik harmadának kirajzolása
;  HGO = 3: a felső 7 sor, 2: a középső 7, 1: az alsó 6, 0: nincs teendő. A hegysávban
;  minden sor külön memórialapon van, ezért a vízszintes eltolás egyszerűen a
;  cím alsó bájtja. A képernyősorok folytonosak, DE magától jó helyre ér.
;  BC a másolandó bájtok száma; az LDI P/V jelzője 0, ha elfogyott. Az LDI az
;  A-t nem bántja, így abban marad az eltolás.
;  Változik: AF, BC, DE, HL.
; =============================================================================
DRAWHILL:   LD A,(HGO)            ; az OPPS engedélyezi
            OR A
            RET Z
            DEC A
            LD (HPART),A
            LD BC,HILLPART
            LD H,HIGH HEGY1-1     ; a ciklus elején lép a saját lapjára
            LD DE,HILLTOP
            CP 2
            JR Z,DH_GO            ; felső rész
            LD H,HIGH HEGY2-1     ; a középső és az alsó rész a HEGY2-ben
            LD DE,HILLTOP+HILLPART
            DEC A
            JR Z,DH_GO            ; középső rész
            LD H,HIGH HEGY2+6
            LD DE,HILLTOP+2*HILLPART
            LD BC,HILLPART-64     ; az alsó rész csak 6 sor
DH_GO:      LD A,(HOFS)
DH_ROW:     INC H
            LD L,A
            LDI                   ; 64 bájt: egy teljes tv sor
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            JP PE,DH_ROW
            RET
            DS 1F20H-$

; =============================================================================
;  CONTROL – botkormány, sebesség, oldalirányú mozgás
;  A 8. sor a beépített, a 9. sor a másik külső botkormány. Bitek: B6 balra,
;  B5 jobbra, B2 le, B1 fel; 0 = lenyomva. Ellenőrzött (könyv, képről):
;  tvc-keyboard.md 4. Feltételezés: a sorválasztás után néhány órajel elég a
;  vonalak beállásához.
;  Ki: SPD, CARX/CARPX frissül. Változik: AF, BC, DE, HL.
; =============================================================================
CONTROL:    CALL KEYS
            CALL KDOL             ; kormányzáskor az autó képe is elfordul
            JR CO_GO
            DS 1F39H-$
CO_GO:      LD HL,(SPD)           ; H = km/h, L = törtrész
            LD A,H
            RRCA
            RRCA
            RRCA
            RRCA
            AND 0FH
            LD B,A
            BIT 1,C
            JR Z,CO_NOGAS
            ADD A,LOW ACCT        ; gáz: a tempóval csökkenő gyorsulás
            CALL GETTAB
            ADD HL,DE             ; 240 km/h-nál a gyorsulás 0
            JR CO_STORE
; --- Gáz nélkül a DRAGT lassít (légellenállás és motorfék), féknél ehhez jön
;     még 1,5 km/h tv képenként.
CO_NOGAS:   ADD A,LOW DRAGT
            CALL GETTAB
            BIT 2,C
            JR Z,CO_SUB
            PUSH HL
            LD HL,384
            ADD HL,DE
            EX DE,HL
            POP HL
CO_SUB:     OR A
            SBC HL,DE
            JR NC,CO_STORE
            LD HL,0               ; megállt
CO_STORE:   LD (SPD),HL
; --- Kormány: a lépés a sebességtől függ, legfeljebb 208/256 képpont.
            LD A,B
            ADD A,LOW STEERT
            CALL GETTAB
            LD HL,(CARX)          ; H = képpont, L = törtrész
            BIT 5,C
            JR Z,CO_LEFT
            ADD HL,DE             ; jobbra
CO_LEFT:    BIT 6,C
            JR Z,CO_DRIFT
            OR A
            SBC HL,DE             ; balra
; --- Sodródás a kanyar külső íve felé: |görbület| * GTAB / 4. A szorzás
;     ismételt összeadás, mert a szorzó legfeljebb 34.
CO_DRIFT:   EX DE,HL              ; DE = az autó helye
            LD A,B
            ADD A,LOW GTAB
            LD L,A
            LD H,HIGH GTAB
            LD C,(HL)
            LD A,(CLEV)
            SUB STRAIGHT
            PUSH AF               ; carry = 1: bal kanyar
            JR NC,CO_ABS
            NEG
CO_ABS:     LD HL,0
            LD B,C
            LD C,A                ; |görbület|, 0–52
            LD A,B
            LD B,0
            OR A
            JR Z,CO_MDONE
CO_MUL:     ADD HL,BC
            DEC A
            JR NZ,CO_MUL
CO_MDONE:   SRL H                 ; osztás 4-gyel
            RR L
            SRL H
            RR L
            POP AF
            EX DE,HL              ; HL = hely, DE = sodródás
            JR C,CO_PLUS
            OR A
            SBC HL,DE             ; jobb kanyar: balra sodor
            JR CO_CLAMP
CO_PLUS:    ADD HL,DE             ; bal kanyar: jobbra sodor
; --- Az elmozdulás legfeljebb 2 képpont lehet, ennyit töröl az autó képének
;     pereme. H = -2, -1, 0 vagy 1 a megengedett.
CO_CLAMP:   LD DE,(CARX)
            OR A
            SBC HL,DE
            LD A,H
            ADD A,2
            CP 4
            JR C,CO_SAVE
            BIT 7,H               ; a két LD nem bántja a jelzőt
            LD HL,-512
            JR NZ,CO_SAVE
            LD HL,511
CO_SAVE:    ADD HL,DE
            LD (CARX),HL
            RET
; ---------------------------------------------------------------------------
;  GETTAB – DE = a 23H lapon lévő, A alsó című táblabájt. Változik: A, DE.
; ---------------------------------------------------------------------------
GETTAB:     LD E,A
            LD D,HIGH ACCT
            LD A,(DE)
            LD E,A
            LD D,0
            RET
; ---------------------------------------------------------------------------
;  HU_SPD – a kijelzett sebesség jegyei: A + A/4 + A/8, legfeljebb 330 km/h
;  16 bites kivonás, mert az érték 255 fölé mehet. Változik: AF, BC, HL.
; ---------------------------------------------------------------------------
HU_SPD:     LD A,(SPD+1)
            LD L,A
            LD H,0
            SRL A
            SRL A
            LD C,A                ; negyede
            SRL A                 ; nyolcada
            ADD A,C
            ADD A,L
            LD L,A
            JR NC,HU_HUND
            INC H
HU_HUND:    LD B,100
            LD C,0FFH             ; C = százasok
HU_SUB:     INC C
            LD A,L
            SUB B
            LD L,A
            JR NC,HU_SUB
            DEC H                 ; kölcsön a felső bájtból
            JP P,HU_SUB
            ADD A,B               ; az utolsó kivonás visszavétele
            LD HL,HBUF
            LD (HL),C
            INC L
; --- A (0–99) két jegye a (HL)-re. Változik: AF, C, HL.
HU_TWO:     LD C,0FFH
HU_TEN:     INC C
            SUB 10
            JR NC,HU_TEN
            ADD A,10
            LD (HL),C
            INC L
            LD (HL),A
            RET
; ---------------------------------------------------------------------------
;  CARERASE – ha a játékos autója elmozdult, a régi helyének kilógó bájtoszlopa
;  aszfaltszínű lesz. Egy lépés legfeljebb 2 képpont, ez egyetlen oszlop: jobbra
;  lépéskor a régi bal, balra lépéskor a régi jobb szél. A tetőnél az oszlop 2
;  bájttal beljebb van. A DRAWROAD előtt kell futnia: ha a rázókő épp erre az
;  oszlopra lép, azt az út rajza utána felülírja. Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
CARERASE:   LD A,(OLDX)
            LD C,A
            INC A
            RET Z                 ; 0FFH: még nincs kirajzolva
            LD A,(CARPX)
            CP C
            RET Z
            JR C,CE_LEFT
            SRL A
            LD B,A                ; az új bal szél bájtja
            LD A,C
            SRL A
            CP B
            RET Z
            LD C,2
            JR CE_GO
CE_LEFT:    ADD A,23
            SRL A
            LD B,A                ; az új jobb szél bájtja
            LD A,C
            ADD A,23
            SRL A
            CP B
            RET Z
            LD C,0FEH             ; -2
CE_GO:      LD H,HIGH CARROW+1    ; a 60. pályasor, 4-gyel a tető alatt
            LD L,A
            LD B,26
            CALL CE_COL
            ADD A,C
            LD L,A
            LD H,HIGH CARROW
            LD B,4
CE_COL:     LD DE,64
CE_1:       LD (HL),C_ROAD
            ADD HL,DE
            DJNZ CE_1
            RET
; ---------------------------------------------------------------------------
;  DC_PART – az autókép egy része. Be: HL = kép, DE = videocím, B = sorok,
;  C = bájt soronként (8–13). Ki: HL a kép, DE a képernyő következő sora.
;  Mint az OBLIT: belépés egy kifejtett LDI-sorba; C = D védi a B-t.
;  Változik: AF, BC, DE, HL, IY, OBSTEP.
; ---------------------------------------------------------------------------
DC_PART:    LD A,64
            SUB C
            LD (OBSTEP),A
            LD A,LOW DC_END
            SUB C
            SUB C
            PUSH HL
            LD L,A
            LD H,HIGH DC_END
            PUSH HL
            POP IY
            POP HL
DC_ROW:     LD C,D
            JP (IY)
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
DC_END:     LD A,(OBSTEP)
            ADD A,E
            LD E,A
            JR NC,DC_NC
            INC D
DC_NC:      DJNZ DC_ROW
            RET
; ---------------------------------------------------------------------------
;  PARK – az OPPAI hívja: célba ért-e már ez az autó?
;  Ha nem, az OPPAI folytatódik (A = távolság egészrésze + 20). Ha igen, innen
;  ez a rutin vezeti: a befutás sorrendjében kap helyet, az 1. a célvonal után
;  18 csíkpárral, minden további 1-gyel hátrébb; a páratlanok balra, a párosak
;  jobbra állnak. A lassulást a PARKT adja a hátralévő útból. A saját
;  magasságunkban lévő autó nem vált sávot.
;  Be: IX = autó, DE = távolság 8.8, B = célsebesség. Változik: AF, C, HL; ha
;  célba ért, B és DE is.
; ---------------------------------------------------------------------------
PARK:       PUSH DE
            LD A,(POS+1)
            ADD A,E
            LD C,A                ; a hely törtrésze
            LD HL,(DIST)
            LD E,(IX+2)
            LD D,(IX+3)
            ADC HL,DE
            CALL PK_KOR           ; DE = a teljes út, HL = PARKB
            NOP                   ; (kitöltés)
            OR A
            SBC HL,DE
            LD A,H
            OR A
            JP M,PK_ON
            JR NZ,PK_NO
            LD A,L
            CP 20
            JR C,PK_ON
PK_NO:      POP DE
            LD A,D
            ADD A,20
            RET
PK_ON:      POP DE
            POP DE                ; az OPPAI folytatása elmarad
            PUSH IX
            POP DE
            LD A,E
            ADD A,12
            LD E,A
            LD D,HIGH STAT        ; a rekesz +12: a befutás helye
            LD A,(DE)
            OR A
            JR NZ,PK_HAS
            PUSH HL               ; most ért be: a következő szabad hely
            LD HL,FINCNT
PK_N:       INC (HL)
            LD A,(PLPARK)
            CP (HL)
            JR Z,PK_N             ; az a játékosé
            LD A,(HL)
            LD (DE),A
            POP HL
PK_HAS:     PUSH AF
            CALL PKSPD
            CP B
            JR NC,PK_1
            LD B,A
PK_1:       LD A,(IX+O_SPD+1)
            ADD A,4               ; a megengedettnél lassabb: gyorsít
            CP B
            JR C,PK_2
            LD A,B
PK_2:       LD (IX+O_SPD+1),A
            LD (IX+O_SPD),0
            POP AF
            RRCA                  ; carry = páratlan hely
            LD A,2
            JR C,PK_3
            LD A,30
PK_3:       LD C,A
            LD A,(IX+O_IDX)
            INC A
            JR NZ,PK_4
            LD (IX+O_LAT),C       ; nem látszik: azonnal átáll
            JR PK_5
PK_4:       LD A,(IX+2)
            DEC A
            CP 100
            RET NC                ; 1 csíkpárnál közelebb: sávot tart
PK_5:       LD (IX+O_LTG),C
            RET
; ---------------------------------------------------------------------------
;  PKSPD – a hátralévő úthoz tartozó sebesség. Be: HL = PARKB - az autó helye,
;  C = a hely törtrésze, A = a befutás helye. Ki: A = sebesség, a parkolóhelyen
;  túl 0. Változik: DE, HL.
; ---------------------------------------------------------------------------
PKSPD:      LD E,A
            LD D,0
            OR A
            SBC HL,DE
            ADD HL,HL             ; fél csíkpárokban, lefelé kerekítve
            DEC HL
            BIT 7,C
            JR Z,PS_1
            DEC HL
PS_1:       XOR A
            BIT 7,H
            RET NZ
            LD A,L
            CP 32
            JR C,PS_2
            LD A,31
PS_2:       ADD A,LOW PARKT
            LD L,A
            LD H,HIGH PARKT
            LD A,(HL)
            RET
; ---------------------------------------------------------------------------
;  AUTOP – a célvonal után a program vezeti a játékost is: ugyanazzal a
;  lassulással áll a befutásának megfelelő helyre és oldalra, mint az
;  ellenfelek. Ha autó van mellette, nem kormányoz.
;  Ki: C a KEYS bitjeivel. Változik: AF, B, DE, HL.
; ---------------------------------------------------------------------------
AUTOP:      LD HL,(PARKB)
            LD DE,(DIST)
            OR A
            SBC HL,DE
            LD A,(POS+1)
            LD C,A
            LD A,(PLPARK)
            CALL PKSPD
            LD B,A
            LD A,(SPD+1)
            LD C,04H              ; gyorsabb a megengedettnél: fék
            CP B
            JR NC,AP_ST
            LD C,0
            CP 120
            JR NC,AP_ST           ; gurul
            ADD A,16
            CP B
            JR NC,AP_ST
            LD C,02H              ; nagyon lassan jött: gáz
AP_ST:      LD A,(ZONE)
            OR A
            RET NZ
            LD A,(KCUR+CARBODY)
            RRCA
            AND 7EH
            ADD A,LIM_L+4         ; a bal oldali hely
            LD B,A
            LD A,(PLPARK)
            RRA
            JR C,AP_X
            LD A,B
            ADD A,LIM_W-8         ; páros: a jobb oldali
            LD B,A
AP_X:       LD A,(CARPX)
            SUB B
            INC A
            CP 3
            RET C                 ; 1 képponton belül van
            RLCA                  ; a különbség előjele
            JR C,AP_R
            SET 6,C               ; balra
            RET
AP_R:       SET 5,C               ; jobbra
            RET
; ---------------------------------------------------------------------------
;  ZC_OV – a ZCHECK hívja, ha az ellenfél nem fér el a játékos mellett
;  Amíg elölről legfeljebb OVERLAP sornyi az átfedés, még nincs ütközés: az
;  ellenfél képe a játékos tetejénél véget ér, mintha a mi autónk takarná el
;  az alját. Ekkor egyből a ZCHECK hívójához tér vissza, carry = 0. Nagyobb
;  átfedésnél A = OLDX, és a ZCHECK folytatódik. Változik: AF, HL.
; ---------------------------------------------------------------------------
ZC_OV:      LD A,(IX+O_NT)
            ADD A,(IX+O_NR)
            CP CARTOP+OVERLAP+1
            JR NC,ZO_HIT
            LD A,CARTOP
            SUB (IX+O_NT)
            LD (IX+O_NR),A
            POP HL
            RET
ZO_HIT:     LD A,(OLDX)
            RET
; ---------------------------------------------------------------------------
;  OPPS3 – az OPPS, majd ha jut rá hely, a harmadik legközelebbi ellenfél is
;  Amíg a játékos a rajtvonalig nem ér (DIST negatív), a negyedik is: így a
;  rajtrácson mind a négy előttünk álló autó látszik, és induláskor sem tűnik
;  el egyik sem hirtelen. Ilyenkor kicsi a sebesség, van rá processzoridő.
;  Változik: AF, BC, DE, HL, IX.
; ---------------------------------------------------------------------------
OPPS3:      CALL OPPS_Q           ; időmérő körben üres
            LD A,(HGO)
            OR A
            RET NZ                ; hegyes kép: az ellenfelek nem változnak
            CALL O3_ONE
            RET NC                ; nincs harmadik, vagy nem fér el
            LD A,(DIST+1)
            RLA
            RET NC                ; már áthaladtunk a rajtvonalon
            PUSH IX
            LD A,(IX+O_IDX)
            PUSH AF
            LD (IX+O_IDX),0FFH    ; átmenetileg a harmadik is kizárva
            CALL O3_ONE
            JP O4_END
; --- O3_ONE: a két legközelebbin kívüli legközelebbi autó. Csak 2 csíkpárnál
;     távolabb, ahol a képe már kicsi. Ki: carry = 1, ha kirajzolható; IX = autó.
O3_ONE:     LD A,(NEARP)
            OR A
            RET Z
            LD H,HIGH CARS
            LD L,A
            SET 3,L               ; + O_IDX: az autók címe 32-vel osztható
            SET 0,L
            LD C,(HL)
            LD (HL),0FFH          ; átmenetileg az első is
            PUSH BC
            PUSH HL
            LD A,(NEAR2)
            LD E,A                ; a második kizárva
            CALL FINDMIN
            LD A,C
            POP HL
            POP BC
            LD (HL),C
            OR A
            RET Z
            CALL PROJA
            LD A,(IX+O_IDX)
            CP 148                ; 2 csíkpár
            CCF
            JR NC,O3_HIDE
            LD A,(NEAR2)
            CALL FITS
            JR NC,O3_HIDE
            LD A,(NEARP)
            CALL FITS
            RET C
            NOP
O3_HIDE:    LD (IX+O_NR),0
            RET

; =============================================================================
;  DRAWCL – a játékos autója (DRAWCAR), majd a rajt-célvonal (LINE)
;
;  LINE – a kockás rajt-célvonal az aszfalton. A vonal helye (LNPOS) csíkpárban
;  mért távolság a rajttól; ha elhagytuk, egy körhosszal előrébb kerül. A
;  játékos hátulja és a vonal közti út (8.8) ugyanabból a táblából adja a vonal
;  alsó képsorát, mint az ellenfelekét: az OPROW 20–147. eleme 1/64, a 148–179.
;  és a 192–255. eleme 1/16 csíkpáronként. A vonal vastagsága sor / 16 + 1.
;  Az autók után rajzol, és kihagyja a helyüket, ezért nem kell őket újra
;  kitenni. A vonal csak közeledhet: előbb a régi sorai közül a fölöslegesek
;  lesznek újra aszfaltszínűek, utána jönnek a fekete-fehér sorok.
;  Változik: AF, BC, DE, HL, IX, IY.
; =============================================================================
DRAWCL:     CALL DRAWCAR
LINE:       LD HL,(LNPOS)
            LD DE,(DIST)
            OR A
            SBC HL,DE             ; egész csíkpárok a vonalig
            LD A,(POS+1)
            LD E,A
            LD A,H
            OR A
            JR NZ,LN_FAR
            LD H,L                ; * 256, és le a megtett törtrész
            LD L,A
            LD D,A
            SBC HL,DE
            JR C,LN_PASS          ; már mögöttünk van
            LD A,H
            CP 8
            JR NC,LN_NO           ; még túl messze van
            CP 2
            JR NC,LN_MID
            SRL H                 ; 2 csíkpárig 1/64-es lépés
            RR L
            SRL H
            RR L
            LD A,L
            ADD A,20              ; a tábla -0,3125-nél kezdődik
            JR LN_IX
LN_MID:     ADD HL,HL             ; onnan 1/16-os
            ADD HL,HL
            ADD HL,HL
            ADD HL,HL
            LD A,H
            ADD A,148-32
            CP 180
            JR C,LN_IX
            ADD A,12              ; 4 csíkpártól a 192. elem
LN_IX:      LD L,A
            LD H,HIGH OPROW
            LD A,(HL)             ; a vonal legalsó sora
            OR A
            JR Z,LN_NO
            LD B,A
            RRCA
            RRCA
            RRCA
            RRCA
            AND 0FH
            LD C,A
            LD A,B
            SUB C
            LD B,A                ; B = legfelső sor
            INC C                 ; C = sorok száma
            JR LN_GO
LN_FAR:     BIT 7,H
            JR Z,LN_NO
LN_PASS:    LD HL,(LNPOS)         ; a következő áthaladás helye
            LD DE,(LAPLEN)
            ADD HL,DE
            LD (LNPOS),HL
LN_NO:      LD BC,0               ; nem látszik vonal
LN_GO:      LD DE,(LNOLD)         ; D = a régi felső sora, E = sorai
            LD (LNOLD),BC
            LD A,E
            OR A
            JR Z,LN_WH            ; eddig nem volt
            LD A,C
            OR A
            JR Z,LN_ER            ; eltűnt: az egész régi törlődik
            LD A,B
            SUB D
            JR Z,LN_WH            ; ugyanott van
            CP E
            JR NC,LN_ER
            LD E,A                ; csak az új vonal fölötti sorok
LN_ER:      PUSH BC
            LD B,D
            LD C,E
            LD A,C_ROAD
            CALL LNPNT
            POP BC
LN_WH:      LD A,C
            OR A
            RET Z
            LD A,C_WHITE
; ---------------------------------------------------------------------------
;  LNPNT – C darab pályasor aszfaltja a B-ediktől A színűre, az autók helyének
;  kihagyásával. Előbb az e sorokat érintő autók téglalapjai kerülnek az
;  LNBOX listába (felső sor, alsó + 1, bal bájt, jobb + 1), 0FFH-val lezárva.
;  Az ellenfeleknél a képernyőn lévő kép adatai számítanak (O_OT–O_OW), a
;  játékosé két téglalap: a keskenyebb tető és a karosszéria.
; ---------------------------------------------------------------------------
LNPNT:      CALL LN_SZIN          ; fehérből kockás lesz
            NOP                   ; (kitöltés)
            NOP
            LD D,B                ; D = első sor
            LD A,B
            ADD A,C
            LD E,A                ; E = utolsó + 1
            LD (LNBOT),A
            LD IX,LNBOX
            LD HL,CARS+O_OT
            LD B,7
LB_1:       LD C,L
            LD A,(HL)
            CP E
            JR NC,LB_N            ; a vonal alatt van
            LD (IX+0),A
            INC L
            ADD A,(HL)
            CP D
            JR Z,LB_N             ; a vonal fölött ér véget
            JR C,LB_N
            CP (IX+0)
            JR Z,LB_N             ; nincs kirajzolva
            LD (IX+1),A
            INC L
            LD A,(HL)
            LD (IX+2),A
            INC L
            ADD A,(HL)
            LD (IX+3),A
            INC IX
            INC IX
            INC IX
            INC IX
LB_N:       LD A,C
            ADD A,32
            LD L,A
            DJNZ LB_1
            LD A,E
            CP CARTOP+1
            JR C,LB_E             ; a játékos fölött vagyunk
            LD A,(OLDX)
            SRL A                 ; carry = páratlan hely
            LD C,A
            LD A,12
            ADC A,C               ; 12 vagy 13 bájt széles
            LD (IX+7),A
            SUB 2
            LD (IX+3),A
            LD (IX+6),C
            INC C
            INC C
            LD (IX+2),C
            LD (IX+0),CARTOP
            LD (IX+1),CARBODY
            LD (IX+4),CARBODY
            LD (IX+5),CARTOP+CARLINES
            LD BC,8
            ADD IX,BC
LB_E:       LD (IX+0),0FFH
            JP LNROWS
            DS 2300H-$
; =============================================================================
;  KIS TÁBLÁK (a 23H lapon; a tools/gen.js állítja elő, kivéve IT_CODE, CRTC_T)
; =============================================================================
; Gyorsulás a sebesség felső 4 bitje szerint, 1/256 km/h / tv kép. A lassan
; csökkenő sor adja a fokozatmentes automata váltó érzetét.
ACCT:       DB 0FFH,0FFH,0FAH,0F0H,0E4H,0D6H,0C6H,0B4H,0A0H,8CH,78H,64H,52H,40H,2CH,00H
; Kormányzás: 1/256 képpont / tv kép. Álló autó nem mozdul oldalra.
STEERT:     DB 00H,40H,74H,9CH,0B8H,0C8H,0D0H,0D0H,0D0H,0D0H,0D0H,0D0H,0D0H,0D0H,0D0H,0D0H
; Sodródás erőssége, a sebesség négyzetével arányos (0–34). A legélesebb
; kanyar (52) kb. 165 km/h-ig, a 40-es kb. 190-ig tartható teljes kormánnyal.
GTAB:       DB 00H,00H,01H,02H,03H,05H,06H,09H,0BH,0EH,11H,14H,18H,1CH,20H,22H
; CRTC: (regiszter, adat) párok. R10–R11: cursor-sor, R12–R13: képkezdet,
; R14–R15: cursor-cím 0EFFH, azaz a 239. tv sor vége (gyári értékek).
CRTC_T:     DB 0AH,03H,0BH,03H,0CH,00H,0DH,00H,0EH,0EH,0FH,0FFH
            DS 2340H-$
; Lassulás gáz nélkül, 1/256 km/h / tv kép: állandó rész (gördülés, motorfék)
; és a sebesség négyzetével növő légellenállás. 240-nél kb. 38, 100-nál kb. 14,
; kis tempónál kb. 9 km/h másodpercenként.
DRAGT:      DB 2DH,2FH,31H,35H,3BH,41H,49H,53H,5DH,69H,76H,85H,95H,0A7H,0B9H,0C3H
; CVTAB: az ellenfelek legnagyobb sebessége a kanyar élessége (|szint - 52| / 4) szerint.
CVTAB:      DB 0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0E1H,0D4H,0C6H,0C6H,0B0H,0B0H,9BH,9BH
            DS 2380H-$
; A 0038H-ra másolt megszakításkezelő: OUT (7),A / EI / RET.
IT_CODE:    DB 0D3H,07H,0FBH,0C9H
            DS 2390H-$
; A zene táblái. NOTET: a 6. oktáv (C6–H6) lépései mintánként, 1/65536 hullám.
NOTET:      DW 36F0H,3A34H,3DAAH,4155H,4537H,4955H,4DB1H,5250H
            DW 5735H,5C64H,61E3H,67B5H
; WTAB: a hullámtáblák fajtája és hangereje a 01H laptól (a 0BH kimarad).
WTAB:       DB 00H,08H,07H,06H,05H,04H,03H,18H,17H,15H,14H,20H,27H,26H,25H,24H
            DB 23H,37H,35H,33H,32H,47H,45H,0FFH
; INSTAB: a hangszerek makrói; SONGS: tempó, az 1. és a 2. csatorna sorrendje.
INSTAB:     DW 466CH,4678H,4686H,468EH,469CH,46B8H,46C4H,46C4H
SONGS:      DB 05H,1FH,0FFH,52H,0FFH
            DB 06H,85H,0FFH,98H,0FFH
MUSFF:      DB 0FFH
            DS 2400H-$
; =============================================================================
;  ÚTTÁBLÁK – egymás utáni lapokon, mindegyik a pálya sorával (0–87) indexelve
; =============================================================================
; DEPTH: távolság, 256 = egy piros-fehér csíkpár.
DEPTH:      DB 0B9H,0F9H,55H,0C7H,4BH,0DDH,7BH,24H,0D5H,8EH,4EH,13H,0DCH,0ABH,7DH,52H
            DB 2BH,06H,0E4H,0C3H,0A5H,89H,6EH,55H,3EH,27H,12H,0FEH,0EBH,0D8H,0C7H,0B7H
            DB 0A7H,98H,89H,7BH,6EH,62H,55H,4AH,3EH,34H,29H,1FH,15H,0CH,03H,0FAH
            DB 0F2H,0EAH,0E2H,0DAH,0D3H,0CBH,0C5H,0BEH,0B7H,0B1H,0ABH,0A5H,9FH,99H,94H,8EH
            DB 89H,84H,7FH,7AH,75H,71H,6CH,68H,64H,5FH,5BH,57H,53H,50H,4CH,48H
            DB 45H,41H,3EH,3AH,37H,34H,31H,2EH
            DS 2500H-$
; KCUR: az aktuális görbület sora: 2*(bal szél képpontja - 2). B0 = 0, ide kerül
; a csík színe; B1 = a szél paritása; B7–B2 = a bal csík kezdő bájtja.
KCUR:       DB 70H,70H,6EH,6EH,6CH,6CH,6AH,6AH,68H,68H,66H,62H,62H,60H,5EH,5EH
            DB 5CH,5CH,5AH,5AH,58H,58H,56H,56H,54H,52H,52H,50H,50H,4EH,4EH,4CH
            DB 4CH,4AH,48H,48H,46H,46H,44H,42H,42H,40H,40H,3EH,3EH,3CH,3CH,3AH
            DB 3AH,38H,36H,36H,34H,34H,32H,2EH,2EH,2CH,2CH,2AH,2AH,28H,28H,26H
            DB 24H,24H,22H,22H,20H,20H,1EH,1EH,1CH,1CH,1AH,18H,18H,16H,14H,14H
            DB 12H,12H,10H,10H,0EH,0EH,0CH,0AH
            DS 2600H-$
; OLD: a képernyőn lévő állapot ugyanígy; 0FFH = még nincs kirajzolva.
OLD:        DB 0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH
            DB 0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH
            DB 0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH
            DB 0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH
            DB 0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH
            DB 0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH,0FFH
            DS 2700H-$
; ROWLO, ROWHI: a pályasorok videocíme.
ROWLO:      DB 00H,40H,80H,0C0H,00H,40H,80H,0C0H,00H,40H,80H,0C0H,00H,40H,80H,0C0H
            DB 00H,40H,80H,0C0H,00H,40H,80H,0C0H,00H,40H,80H,0C0H,00H,40H,80H,0C0H
            DB 00H,40H,80H,0C0H,00H,40H,80H,0C0H,00H,40H,80H,0C0H,00H,40H,80H,0C0H
            DB 00H,40H,80H,0C0H,00H,40H,80H,0C0H,00H,40H,80H,0C0H,00H,40H,80H,0C0H
            DB 00H,40H,80H,0C0H,00H,40H,80H,0C0H,00H,40H,80H,0C0H,00H,40H,80H,0C0H
            DB 00H,40H,80H,0C0H,00H,40H,80H,0C0H
            DS 2800H-$
ROWHI:      DB 0A6H,0A6H,0A6H,0A6H,0A7H,0A7H,0A7H,0A7H,0A8H,0A8H,0A8H,0A8H,0A9H,0A9H,0A9H,0A9H
            DB 0AAH,0AAH,0AAH,0AAH,0ABH,0ABH,0ABH,0ABH,0ACH,0ACH,0ACH,0ACH,0ADH,0ADH,0ADH,0ADH
            DB 0AEH,0AEH,0AEH,0AEH,0AFH,0AFH,0AFH,0AFH,0B0H,0B0H,0B0H,0B0H,0B1H,0B1H,0B1H,0B1H
            DB 0B2H,0B2H,0B2H,0B2H,0B3H,0B3H,0B3H,0B3H,0B4H,0B4H,0B4H,0B4H,0B5H,0B5H,0B5H,0B5H
            DB 0B6H,0B6H,0B6H,0B6H,0B7H,0B7H,0B7H,0B7H,0B8H,0B8H,0B8H,0B8H,0B9H,0B9H,0B9H,0B9H
            DB 0BAH,0BAH,0BAH,0BAH,0BBH,0BBH,0BBH,0BBH
            DS 2900H-$
; KOFS: a sor rázókőszélességéhez tartozó minta helye a 64 bájtos csoportban.
KOFS:       DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,0AH,0AH,0AH,0AH,0AH
            DB 0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH
            DB 0AH,14H,14H,14H,14H,14H,14H,14H,14H,14H,14H,14H,14H,14H,14H,14H
            DB 14H,14H,14H,14H,14H,14H,14H,1EH,1EH,1EH,1EH,1EH,1EH,1EH,1EH,1EH
            DB 1EH,1EH,1EH,1EH,1EH,1EH,1EH,1EH,1EH,1EH,1EH,1EH,1EH,28H,28H,28H
            DB 28H,28H,28H,28H,28H,28H,28H,28H
            DS 2A00H-$
; RD: a bal csík vége és a jobb csík kezdete közti bájtok száma.
RD:         DB 03H,03H,04H,04H,05H,05H,06H,06H,07H,07H,08H,08H,08H,09H,0AH,0AH
            DB 0BH,0BH,0CH,0CH,0DH,0DH,0EH,0EH,0FH,10H,10H,11H,11H,12H,12H,13H
            DB 13H,14H,15H,15H,16H,16H,17H,18H,18H,19H,19H,1AH,1AH,1BH,1BH,1CH
            DB 1CH,1DH,1EH,1EH,1FH,1FH,20H,21H,21H,22H,22H,23H,23H,24H,24H,25H
            DB 26H,26H,27H,27H,28H,28H,29H,29H,2AH,2AH,2BH,2CH,2CH,2CH,2DH,2DH
            DB 2EH,2EH,2FH,2FH,30H,30H,31H,32H
            DS 2B00H-$
; PAT: csíkminták. Cím: B7 = paritás, B6 = szín (0 fehér, 1 piros), B5–B0 = KOFS.
; Egy minta a bal (zöld, kő, aszfalt), majd a jobb (aszfalt, kő, zöld) csík.
PAT:        DB 30H,0BFH,3FH,3FH,0BAH,30H,00H,00H,00H,00H,30H,0FFH,3FH,3FH,3FH,0FFH
            DB 30H,30H,00H,00H,30H,0FFH,0BFH,3FH,3FH,0FFH,0BAH,30H,00H,00H,30H,0FFH
            DB 0FFH,3FH,3FH,0FFH,0FFH,30H,00H,00H,30H,0FFH,0FFH,0BFH,3FH,3FH,0FFH,0FFH
            DB 0BAH,30H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 30H,9DH,3FH,3FH,98H,30H,00H,00H,00H,00H,30H,0CCH,3FH,3FH,3FH,0CCH
            DB 30H,30H,00H,00H,30H,0CCH,9DH,3FH,3FH,0CCH,98H,30H,00H,00H,30H,0CCH
            DB 0CCH,3FH,3FH,0CCH,0CCH,30H,00H,00H,30H,0CCH,0CCH,9DH,3FH,3FH,0CCH,0CCH
            DB 98H,30H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 30H,75H,3FH,3FH,7FH,30H,00H,00H,00H,00H,30H,75H,0BFH,3FH,3FH,7FH
            DB 0BAH,30H,00H,00H,30H,75H,0FFH,3FH,3FH,7FH,0FFH,30H,00H,00H,30H,75H
            DB 0FFH,0BFH,3FH,7FH,0FFH,0BAH,00H,00H,30H,75H,0FFH,0FFH,3FH,3FH,7FH,0FFH
            DB 0FFH,30H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 30H,64H,3FH,3FH,6EH,30H,00H,00H,00H,00H,30H,64H,9DH,3FH,3FH,6EH
            DB 98H,30H,00H,00H,30H,64H,0CCH,3FH,3FH,6EH,0CCH,30H,00H,00H,30H,64H
            DB 0CCH,9DH,3FH,6EH,0CCH,98H,00H,00H,30H,64H,0CCH,0CCH,3FH,3FH,6EH,0CCH
            DB 0CCH,30H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
; T2: 256 * (a sor távolságaránya)^2; a SETUP ebből építi a görbületi táblákat.
T2:         DB 0FFH,0FAH,0F4H,0EFH,0E9H,0E3H,0DEH,0D8H,0D3H,0CEH,0C9H,0C3H,0BEH,0B9H,0B4H,0AFH
            DB 0AAH,0A6H,0A1H,9CH,98H,93H,8FH,8BH,86H,82H,7EH,7AH,76H,72H,6EH,6AH
            DB 66H,63H,5FH,5BH,58H,55H,51H,4EH,4BH,48H,44H,41H,3FH,3CH,39H,36H
            DB 33H,31H,2EH,2CH,29H,27H,25H,23H,21H,1EH,1CH,1BH,19H,17H,15H,13H
            DB 12H,10H,0FH,0EH,0CH,0BH,0AH,09H,08H,07H,06H,05H,04H,03H,03H,02H
            DB 02H,01H,01H,01H,00H,00H,00H,00H
; A választott pálya (TRKNO) és a körök száma (LAPS).
SELDAT:     DB 00H,03H
; DIST, LAPLEN; LEVEL, SELROW; PARKB, MAPP helye.
DISTV:      DB 00H,00H,00H,00H,01H,00H,00H,00H,00H,00H
            DS 2C79H-$
; CHAMP induló értéke: SINGLE RACE.
CHAMPI:     DB 01H
            DS 2C80H-$
; FRAC: munkaterület a SETUP számára.
FRAC:       DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H
            DS 2D00H-$
; =============================================================================
;  VÁLTOZÓK (kezdőértékkel)
; =============================================================================
SPD:        DB 00H,00H   ; sebesség, 8.8 (km/h)
POS:        DB 00H,00H   ; megtett út: törtrész, csíkfázis
TRKREM:     DB 10H   ; a szakaszból hátralévő csíkpárok
TRKPTR:     DW 3502H   ; a következő szakasz
CTARG:      DB 34H   ; a szakasz görbületi szintje (52 = egyenes)
CLEV:       DB 34H   ; a pillanatnyi görbületi szint
LEVACC:     DB 00H   ; görbületváltás ütemezője
HACC:       DB 00H   ; hegymozgás ütemezője
HOFS:       DB 00H   ; a hegyek eltolása, 0–127 bájt
HPART:      DB 03H   ; a hegysáv kirajzolandó harmadai: 3–0
CARX:       DB 00H   ; az autó helyének törtrésze
CARPX:      DB 1EH   ; az autó bal széle, képpont
OLDX:       DB 0FFH   ; a kirajzolt autó helye
KERBT:      DB 00H   ; a rázókő hátralévő fékhatása, tv kép
LISTSP:     DW 0000H   ; a rajzolólista eleje
N3:         DB 00H   ; 3 bájtos csíkok a listában
N4:         DB 00H   ; 4 bájtos csíkok
N5:         DB 00H   ; 5 bájtos csíkok
LAP:        DB 01H   ; kör
FINCNT:     DB 00H   ; ennyi ellenfél kapott már parkolóhelyet
SPSAVE:     DW 0000H   ; az SP őrzője
PLPARK:     DB 00H   ; a játékos parkolóhelye
HCOL:       DB 0FFH   ; szövegszín (két egyforma képpont)
HGO:        DB 03H   ; a hegysáv most kirajzolható része; 0 = várjon
HTOG:       DB 00H   ; hegyek és ellenfelek váltása
RANK:       DB 05H   ; a játékos helyezése
HPH:        DB 00H   ; a kijelző ütemezője, 0–7
NAHEAD:     DB 05H   ; 1 + a pálya mentén közelebb előttünk lévők száma
KANY:       DB 00H   ; 1 = már volt valaki fél körnél messzebb
FEKM:       DB 3CH   ; a felzárkózási lassítás mostani felső határa (IVKER)
FEKN:       DB 00H   ; ennyi képe tart a fékezés, legfeljebb FEKH (KBD)
GASK:       DB 00H   ; a vezérlés bitjei e képen, mint a KEYS-nél
TDIR:       DB 00H   ; az autó képe: 0 egyenes, 1 jobbra, 2 balra fordult (KDOL)
TCNT:       DB 00H   ; ennyi képe kér mást a kormány
TOLD:       DB 00H   ; a kirajzolt kép
; A 2D28H–2D2FH a BSOR. Az ellenfelek adatai a CARS lapján vannak.
            DS 2D30H-$
; PZL: a füst, a por és a szikra alóli képrészek, elemenként cím, felső bájt, alsó bájt; közvetlenül utána a PZV.
PZL:        DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
PZV:        DB 00H   ; a PZL lista hossza bájtban
PZS:        DB 00H   ; a FELHO oldala: 0 jobb, 0FFH bal
PZB:        DB 00H   ; a FELHO kezdő bájtoszlopa
FUT:        DB 00H   ; a kerékfüst képszámlálója, 0 = nincs
POLD:       DB 00H   ; a rázókő oldala: 0 jobb, 0FFH bal
SZIT:       DB 00H   ; a szikrák képszámlálója, 0 = nincs
SZO:        DW 0000H   ; a szikrák kezdő videocíme
; Az EGM–EGC sorrendje kötött, mert a kód végiglépked rajtuk.
EGM:        DB 00H   ; kért égi feliratok: B0 LAST LAP, B1 NEW BEST LAP
EGT:        DB 00H   ; a villogó felirat hátralévő végigfutásai, 0 = nincs
EGK:        DB 00H   ; a következő betű sorszáma
EGSZ:       DB 00H   ; a szöveg címének alsó bájtja
EGC:        DB 00H   ; a betű és az ég színének különbsége
; A motorhang változói (ENGFX); az ENGG–ENGC sorrendje kötött, mert a kód végiglépked rajtuk.
ENGG:       DB 00H   ; a motor fokozata (0–5) az előző képen
ENGR:       DB 00H   ; a fordulat emelése a fokozaton belül, 1/128-ad egységben (0–12)
ENGC:       DB 00H   ; a felváltás hátralévő halk képei
HBUF:       DB 00H,00H,00H,03H,01H,05H   ; kiírandó jegyek: sebesség 3, összes kör, kör, helyezés
HSHOWN:     DB 0FFH,0FFH,0FFH,0FFH,0FFH,0FFH   ; a kiírt jegyek
HADR:       DB 0CH,0EH,10H,3CH,38H,26H   ; a jegyek videocímének alsó bájtja (80xxH)
OBSTEP:     DB 00H   ; sorlépés az ellenfél rajzolásához
AIIDX:      DB 20H   ; az éppen döntő ellenfél adatainak alsó címe
NEARP:      DB 00H   ; a legközelebbi látható ellenfél, 0 = nincs
NEAR2:      DB 00H   ; a második látható ellenfél
ZONE:       DB 00H   ; nem 0: ellenfél a játékos autója mellett
RND:        DB 25H   ; álvéletlen szám
GO:         DB 00H   ; 0 = a rajtlámpa még nem zöld
; A SOUND változói; a sorrend kötött, mert a kód végiglépked rajtuk.
FXREQ:      DB 00H   ; kért effekt: ZCHECK + 1, CRASH 4
RANKO:      DB 05H   ; az előző kép helyezése
LAPO:       DB 01H   ; az előző kép köre
FXPRI:      DB 00H   ; a futó effekt sorszáma, 0 = nincs
FXP:        DB 00H   ; a következő lépése a 4AH lapon
KEYO:       DB 00H   ; az M billentyű előző állapota
MUTE:       DB 00H   ; 0FFH = némítva
ENGV:       DB 00H   ; a motorhanghoz tartozó sebesség
ENGOLD:     DB 00H,00H   ; az előző kép sebessége
RSTATE:     DB 00H   ; 0 = rajt előtt, 1 = verseny, 2 = célba ért, 3 = eredmény
LAPT:       DW 0000H   ; a kör ideje, tv kép
RACET:      DW 0000H   ; a verseny ideje
BEST:       DW 0FFFFH   ; a legjobb kör
LASTT:      DW 0000H   ; az utolsó kör
TKDIV:      DB 05H   ; tizedmásodperc-osztó
TDIG:       DB 0FFH   ; az óra lépő jegye, 0FFH = egyik sem
TIMD:       DB 00H,00H,00H,00H   ; az óra jegyei: tized, mp, tíz mp, perc
LAPC:       DB 01H   ; az előző kép köre (CLOCK)
LPEND:      DB 00H   ; a köridő kiírásának hátralévő lépései
LDIG:       DB 00H,00H,00H,00H,00H   ; a köridő jegyei
FINR:       DB 00H   ; helyezés a célban
PANT:       DB 00H   ; a rajtlámpa eltüntetésének számlálója
TRKBASE:    DW 3500H   ; a pálya kezdete
KEYP:       DB 0FFH   ; az előző kép irányai (MENUKEY)
CNT:        DB 00H   ; a rajtlámpa számlálója; verseny végén a játékos állásának képei (CD_ALL)
MAPI:       DB 0E0H   ; a térképen soron lévő autó rekesze
; LEVPTR: a 105 görbületi szint táblájának címe az U3-ban (KTAB).
LEVPTR:     DW 0C000H,0C058H,0C0B0H,0C108H,0C160H,0C1B8H,0C210H,0C268H
            DW 0C2C0H,0C318H,0C370H,0C3C8H,0C420H,0C478H,0C4D0H,0C528H
            DW 0C580H,0C5D8H,0C630H,0C688H,0C6E0H,0C738H,0C790H,0C7E8H
            DW 0C840H,0C898H,0C8F0H,0C948H,0C9A0H,0C9F8H,0CA50H,0CAA8H
            DW 0CB00H,0CB58H,0CBB0H,0CC08H,0CC60H,0CCB8H,0CD10H,0CD68H
            DW 0CDC0H,0CE18H,0CE70H,0CEC8H,0CF20H,0CF78H,0CFD0H,0D028H
            DW 0D080H,0D0D8H,0D130H,0D188H,0D1E0H,0D238H,0D290H,0D2E8H
            DW 0D340H,0D398H,0D3F0H,0D448H,0D4A0H,0D4F8H,0D550H,0D5A8H
            DW 0D600H,0D658H,0D6B0H,0D708H,0D760H,0D7B8H,0D810H,0D868H
            DW 0D8C0H,0D918H,0D970H,0D9C8H,0DA20H,0DA78H,0DAD0H,0DB28H
            DW 0DB80H,0DBD8H,0DC30H,0DC88H,0DCE0H,0DD38H,0DD90H,0DDE8H
            DW 0DE40H,0DE98H,0DEF0H,0DF48H,0DFA0H,0DFF8H,0E050H,0E0A8H
            DW 0E100H,0E158H,0E1B0H,0E208H,0E260H,0E2B8H,0E310H,0E368H
            DW 0E3C0H
            DS 2F00H-$
; FONT: 3 x 5-ös jelek, soronként 2 bájt maszk.
FONT:       DB 0FFH,0AAH,0AAH,0AAH,0AAH,0AAH,0AAH,0AAH,0FFH,0AAH
            DB 55H,00H,0FFH,00H,55H,00H,55H,00H,0FFH,0AAH
            DB 0FFH,0AAH,00H,0AAH,0FFH,0AAH,0AAH,00H,0FFH,0AAH
            DB 0FFH,0AAH,00H,0AAH,0FFH,0AAH,00H,0AAH,0FFH,0AAH
            DB 0AAH,0AAH,0AAH,0AAH,0FFH,0AAH,00H,0AAH,00H,0AAH
            DB 0FFH,0AAH,0AAH,00H,0FFH,0AAH,00H,0AAH,0FFH,0AAH
            DB 0FFH,0AAH,0AAH,00H,0FFH,0AAH,0AAH,0AAH,0FFH,0AAH
            DB 0FFH,0AAH,00H,0AAH,00H,0AAH,55H,00H,55H,00H
            DB 0FFH,0AAH,0AAH,0AAH,0FFH,0AAH,0AAH,0AAH,0FFH,0AAH
            DB 0FFH,0AAH,0AAH,0AAH,0FFH,0AAH,00H,0AAH,0FFH,0AAH
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 55H,0AAH,0AAH,00H,55H,00H,00H,0AAH,0FFH,00H
            DB 0FFH,0AAH,0AAH,00H,0FFH,00H,0AAH,00H,0FFH,0AAH
            DB 0FFH,00H,0AAH,0AAH,0FFH,00H,0AAH,0AAH,0FFH,00H
            DB 0AAH,0AAH,0AAH,0AAH,0FFH,00H,0AAH,0AAH,0AAH,0AAH
            DB 0AAH,0AAH,0FFH,0AAH,0FFH,0AAH,0AAH,0AAH,0AAH,0AAH
            DB 0AAH,0AAH,0AAH,0AAH,0FFH,0AAH,0AAH,0AAH,0AAH,0AAH
            DB 55H,00H,0AAH,0AAH,0AAH,0AAH,0AAH,0AAH,55H,00H
            DB 0FFH,00H,0AAH,0AAH,0FFH,00H,0AAH,0AAH,0AAH,0AAH
            DB 0AAH,00H,0AAH,00H,0AAH,00H,0AAH,00H,0FFH,0AAH
            DB 0AAH,0AAH,0AAH,0AAH,55H,00H,55H,00H,55H,00H
            DB 55H,00H,0AAH,0AAH,0FFH,0AAH,0AAH,0AAH,0AAH,0AAH
            DB 55H,0AAH,0AAH,00H,0AAH,00H,0AAH,00H,55H,0AAH
            DB 0FFH,00H,0AAH,0AAH,0AAH,0AAH,0AAH,0AAH,0FFH,00H
            DB 0FFH,0AAH,0AAH,00H,0FFH,00H,0AAH,00H,0AAH,00H
            DB 55H,0AAH,0AAH,00H,0AAH,0AAH,0AAH,0AAH,55H,0AAH
            DB 0FFH,0AAH,55H,00H,55H,00H,55H,00H,0FFH,0AAH
            DB 00H,0AAH,00H,0AAH,00H,0AAH,0AAH,0AAH,55H,00H
            DB 0FFH,00H,0AAH,0AAH,0AAH,0AAH,0AAH,0AAH,0AAH,0AAH
            DB 0FFH,00H,0AAH,0AAH,0FFH,00H,0AAH,00H,0AAH,00H
            DB 55H,00H,0AAH,0AAH,0AAH,0AAH,0FFH,00H,55H,0AAH
            DB 0FFH,0AAH,55H,00H,55H,00H,55H,00H,55H,00H
            DB 0AAH,0AAH,0AAH,0AAH,0AAH,0AAH,0AAH,0AAH,0FFH,0AAH
            DB 0AAH,0AAH,0AAH,0AAH,0AAH,0AAH,0AAH,0AAH,55H,00H
            DB 0AAH,0AAH,0AAH,0AAH,0FFH,0AAH,0FFH,0AAH,0AAH,0AAH
            DB 0AAH,0AAH,0AAH,0AAH,55H,00H,0AAH,0AAH,0AAH,0AAH
            DB 0FFH,0AAH,00H,0AAH,55H,00H,0AAH,00H,0FFH,0AAH
            DB 00H,00H,55H,00H,00H,00H,55H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,55H,00H
            DB 00H,0AAH,00H,0AAH,55H,00H,0AAH,00H,0AAH,00H
            DB 00H,00H,00H,00H,0FFH,0AAH,00H,00H,00H,00H
            DB 55H,00H,55H,00H,55H,00H,00H,00H,55H,00H
            DB 00H,0AAH,55H,00H,0AAH,00H,55H,00H,00H,0AAH
            DB 0AAH,00H,55H,00H,00H,0AAH,55H,00H,0AAH,00H
            DB 00H,00H,55H,00H,0FFH,0AAH,00H,00H,00H,00H
            DB 00H,00H,00H,00H,0FFH,0AAH,55H,00H,00H,00H
            DB 0FFH,00H,00H,0AAH,55H,00H,00H,00H,55H,00H
            DS 3100H-$
; CARIMG: a játékos autója páros helyre: 4 sor x 8 bájt (a tető, 2 bájttal
; beljebb), 26 sor x 12 bájt; CARIMG2: 1 képponttal jobbra tolva, 9 és 13 bájt.
CARIMG:     DB 3FH,2AH,00H,00H,00H,00H,15H,3FH,3FH,44H,0CCH,0CCH
            DB 0CCH,0CCH,88H,3FH,3FH,01H,0F3H,02H,01H,03H,02H,3FH
            DB 2AH,03H,03H,46H,89H,03H,03H,15H,0EEH,0CCH,0CCH,0CCH
            DB 0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,8CH,0EEH,0CCH,0CCH,0CCH
            DB 0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,8CH,0AEH,0CH,0CH,0CH
            DB 0CH,0CH,0CH,0CH,0CH,0CH,0CH,0CH,8CH,3FH,2AH,03H
            DB 03H,46H,89H,03H,03H,15H,3FH,8CH,8CH,3FH,00H,03H
            DB 03H,46H,89H,03H,03H,00H,3FH,8CH,8CH,44H,0CCH,0CCH
            DB 0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,88H,8CH,0EEH,0CCH,0CCH,0CCH
            DB 0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,8CH,0EEH,0DDH,0EEH,0CCH
            DB 0CCH,0CCH,0CCH,0CCH,0CCH,0DDH,0EEH,8CH,0EEH,0CCH,0CCH,0CCH
            DB 0CCH,0FFH,0FFH,0CCH,0CCH,0CCH,0CCH,8CH,0EEH,0CCH,0CCH,0CCH
            DB 0CCH,0AAH,55H,0CCH,0CCH,0CCH,0CCH,8CH,0CCH,0CCH,0CCH,0CCH
            DB 0CCH,0FFH,0FFH,0CCH,0CCH,0CCH,0CCH,8CH,0CH,0CH,0CH,0CH
            DB 0CH,0CH,0CH,0CH,0CH,0CH,0CH,0CH,44H,0CCH,88H,00H
            DB 00H,00H,00H,00H,00H,44H,0CCH,88H,44H,0CCH,88H,00H
            DB 00H,00H,00H,00H,00H,44H,0CCH,88H,08H,00H,00H,2AH
            DB 15H,00H,00H,2AH,15H,00H,00H,04H,8CH,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,0CH,0CCH,0CH,00H,00H
            DB 44H,0CCH,0CCH,88H,00H,00H,0CH,8CH,0CCH,0CCH,0CH,0CH
            DB 4CH,0DCH,0ECH,8CH,0CH,0CH,0CCH,8CH,00H,00H,00H,0CCH
            DB 8CH,0CH,0CH,4CH,0CCH,00H,00H,00H,00H,00H,00H,4CH
            DB 88H,00H,00H,44H,8CH,00H,00H,00H,00H,02H,00H,04H
            DB 00H,08H,04H,00H,08H,00H,02H,00H,00H,02H,00H,04H
            DB 00H,08H,04H,00H,08H,00H,02H,00H,00H,02H,00H,04H
            DB 00H,08H,04H,00H,08H,00H,02H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,2AH
            DB 2AH,2AH,2AH,2AH,2AH,00H,00H,00H,2AH,00H,15H,15H
            DB 15H,15H,15H,15H,15H,00H,00H,15H
CARIMG2:    DB 3FH,3FH,00H,00H,00H,00H,00H,3FH,3FH,3FH,2AH,0CCH,0CCH
            DB 0CCH,0CCH,0CCH,15H,3FH,3FH,2AH,53H,0A3H,00H,03H,03H,15H
            DB 3FH,3FH,01H,03H,03H,0CCH,03H,03H,02H,3FH,7FH,0CCH,0CCH
            DB 0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,1DH,7FH,0CCH,0CCH
            DB 0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,1DH,7FH,0CH,0CH
            DB 0CH,0CH,0CH,0CH,0CH,0CH,0CH,0CH,0CH,1DH,6EH,1DH,3FH
            DB 01H,03H,03H,0CCH,03H,03H,02H,3FH,6EH,1DH,6EH,1DH,2AH
            DB 01H,03H,03H,0CCH,03H,03H,02H,15H,6EH,1DH,6EH,08H,0CCH
            DB 0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,44H,1DH,7FH,0CCH,0CCH
            DB 0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,1DH,7FH,0CCH,0FFH
            DB 0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0CCH,0FFH,0CCH,1DH,7FH,0CCH,0CCH
            DB 0CCH,0CCH,0DDH,0FFH,0EEH,0CCH,0CCH,0CCH,0CCH,1DH,7FH,0CCH,0CCH
            DB 0CCH,0CCH,0DDH,00H,0EEH,0CCH,0CCH,0CCH,0CCH,1DH,6EH,0CCH,0CCH
            DB 0CCH,0CCH,0DDH,0FFH,0EEH,0CCH,0CCH,0CCH,0CCH,1DH,2EH,0CH,0CH
            DB 0CH,0CH,0CH,0CH,0CH,0CH,0CH,0CH,0CH,1DH,2AH,0CCH,0CCH
            DB 00H,00H,00H,00H,00H,00H,00H,0CCH,0CCH,15H,2AH,0CCH,0CCH
            DB 00H,00H,00H,00H,00H,00H,00H,0CCH,0CCH,15H,2EH,00H,00H
            DB 15H,00H,2AH,00H,15H,00H,2AH,00H,00H,1DH,6EH,08H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,04H,1DH,6EH,8CH,08H
            DB 00H,00H,0CCH,0CCH,0CCH,00H,00H,04H,4CH,1DH,6EH,0CCH,8CH
            DB 0CH,0CH,0CCH,0FCH,0CCH,0CH,0CH,4CH,0CCH,1DH,2AH,00H,00H
            DB 44H,0CCH,0CH,0CH,0CH,0CCH,88H,00H,00H,15H,2AH,00H,00H
            DB 04H,0CCH,00H,00H,00H,0CCH,08H,00H,00H,15H,2AH,01H,00H
            DB 00H,08H,04H,00H,08H,04H,00H,01H,00H,15H,2AH,01H,00H
            DB 00H,08H,04H,00H,08H,04H,00H,01H,00H,15H,2AH,01H,00H
            DB 00H,08H,04H,00H,08H,04H,00H,01H,00H,15H,2AH,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,15H,2AH,00H,00H
            DB 15H,15H,15H,15H,15H,15H,00H,00H,00H,15H,3FH,00H,00H
            DB 2AH,2AH,2AH,2AH,2AH,2AH,2AH,00H,00H,3FH
; MAP4: a SILVERTON pálya alaprajza (tools/terkep.js); a formája a MAP1-ével egyező.
MAP4:       DB 0EH,04H,0FH,05H,0FH,05H,10H,06H,11H,06H,12H,07H,13H,07H,13H,07H
            DB 13H,08H,13H,09H,13H,09H,14H,0AH,14H,0BH,14H,0CH,15H,0DH,16H,0DH
            DB 17H,0DH,17H,0EH,17H,0EH,17H,0FH,17H,10H,16H,10H,16H,11H,16H,11H
            DB 17H,12H,18H,12H,18H,11H,19H,11H,19H,11H,1AH,10H,1AH,10H,1AH,0FH
            DB 1BH,0EH,1BH,0DH,1BH,0DH,1CH,0CH,1CH,0BH,1DH,0AH,1DH,09H,1EH,08H
            DB 1EH,07H,1FH,06H,1FH,06H,1FH,05H,1FH,05H,1EH,05H,1DH,04H,1CH,05H
            DB 1BH,05H,1BH,04H,1AH,03H,1AH,03H,1BH,02H,1BH,02H,1CH,01H,1DH,01H
            DB 1EH,01H,1FH,02H,20H,02H,21H,03H,22H,03H,23H,04H,23H,06H,23H,07H
            DB 24H,08H,24H,09H,24H,0AH,25H,0BH,25H,0CH,25H,0DH,25H,0EH,25H,0FH
            DB 24H,0FH,23H,10H,22H,10H,22H,11H,21H,11H,20H,11H,1FH,11H,1EH,12H
            DB 1DH,12H,1CH,13H,1CH,13H,1BH,14H,1AH,14H,19H,14H,18H,14H,17H,14H
            DB 16H,15H,16H,15H,15H,16H,14H,15H,13H,15H,12H,14H,11H,14H,10H,13H
            DB 0FH,13H,0EH,13H,0CH,12H,0BH,12H,0AH,11H,08H,11H,07H,10H,06H,10H
            DB 05H,0FH,04H,0FH,03H,0EH,03H,0EH,02H,0EH,02H,0DH,03H,0CH,04H,0BH
            DB 05H,09H,06H,08H,07H,07H,07H,06H,07H,06H,06H,05H,06H,04H,07H,03H
            DB 07H,02H,08H,02H,09H,02H,0AH,02H,0BH,03H,0CH,03H,0DH,04H,0EH,04H
            DB 0FFH,0EH,03H,0EH,04H,0EH,05H,0FFH
            DS 3500H-$
; A pályák szakaszai (hossz csíkpárban, görbületi szint); 0 = a kör vége.
TRACK:      DB 10H,34H,1CH,50H,0EH,34H,28H,68H,14H,34H,16H,18H,16H,50H,1EH,34H
            DB 2DH,00H,0CH,34H,23H,5CH,2DH,34H,1EH,0CH,1EH,5CH,0CH,34H,19H,00H
            DB 32H,34H,00H
TRACK2:     DB 14H,34H,28H,4CH,14H,34H,32H,1EH,0EH,34H,1EH,54H,28H,34H,24H,18H
            DB 18H,4AH,28H,34H,2CH,50H,10H,34H,1EH,12H,3CH,34H,00H
TRACK3:     DB 0EH,34H,18H,64H,08H,34H,1AH,06H,0AH,34H,16H,60H,16H,0AH,0CH,34H
            DB 28H,68H,14H,34H,12H,0EH,12H,5CH,12H,08H,1AH,34H,2CH,00H,0CH,34H
            DB 1AH,60H,0EH,34H,16H,14H,1EH,34H,00H
TRACK4:     DB 14H,34H,12H,54H,10H,1AH,08H,34H,10H,5CH,22H,00H,0EH,1EH,26H,34H
            DB 12H,0EH,24H,68H,14H,4AH,1CH,34H,16H,60H,10H,34H,0CH,1EH,0CH,50H
            DB 0CH,18H,12H,64H,0CH,24H,2EH,34H,18H,5EH,0CH,34H,0AH,08H,18H,62H
            DB 14H,34H,00H
TRACK5:     DB 18H,34H,0EH,28H,0AH,34H,0CH,0EH,0CH,5CH,0CH,14H,1EH,34H,0CH,10H
            DB 0CH,5EH,12H,34H,20H,00H,14H,34H,0EH,4AH,16H,08H,14H,34H,0EH,58H
            DB 10H,64H,22H,34H,0AH,62H,0CH,06H,0CH,34H,18H,20H,0EH,34H,0CH,50H
            DB 0AH,34H,12H,06H,08H,34H,12H,04H,0EH,34H,0EH,48H,0CH,34H,00H
            DS 3600H-$
            DS 3630H-$
; SELTAB: a választótábla sorai: az érték alsó címe (2CH lap), legkisebb,
; legnagyobb + 1. Sorban: CHAMP, TRKNO, LAPS, LEVEL, QUAL.
SELTAB:     DB 79H,00H,02H
            DB 58H,00H,05H
            DB 59H,01H,0AH
            DB 5EH,00H,03H
            DB 6FH,00H,02H
            DS 3640H-$
; PARKT: a célvonal utáni lassulás: sebesség a hátralévő fél csíkpárok szerint.
; Egyenletes, képenként 1,6 egységnyi lassulás; a legvégén lépésben gurul be.
PARKT:      DB 0EH,28H,39H,46H,51H,5BH,63H,6BH,72H,79H,80H,86H,8CH,92H,97H,9DH
            DB 0A2H,0A7H,0ACH,0B0H,0B5H,0B9H,0BEH,0C2H,0C6H,0CAH,0CEH,0D2H,0D6H,0DAH,0DEH,0E1H
; MAPTAB: a pályák alaprajzának címe.
MAPTAB:     DW 33CEH,7A00H,5900H,59F8H,5AEAH
TRKTAB:     DW 3569H,359CH,3500H,3523H,3540H   ; az öt pálya szakaszainak címe
            DS 3680H-$
; QTAB: pályánként EASY, MEDIUM, HARD: a hét ellenfél időmérő köre: a leggyorsabb köridő
; (2 bájt) és hat különbség, tv képben. A QIDOK használja.
QTAB:       DB 94H,0BH,3DH,4AH,43H,42H,5CH,51H
            DB 2EH,0BH,2DH,3CH,44H,4AH,4CH,58H
            DB 0F0H,0AH,1FH,2DH,34H,48H,4BH,46H
            DB 79H,0BH,37H,44H,52H,42H,53H,40H
            DB 18H,0BH,27H,43H,42H,48H,4FH,45H
            DB 0CBH,0AH,25H,32H,32H,47H,45H,46H
            DB 0E2H,0AH,38H,3CH,3FH,49H,58H,4AH
            DB 80H,0AH,27H,36H,40H,4DH,46H,51H
            DB 31H,0AH,20H,2DH,2DH,45H,4AH,43H
            DB 0DH,09H,37H,39H,3BH,4AH,46H,3AH
            DB 0B3H,08H,29H,34H,35H,4BH,44H,48H
            DB 8DH,08H,1CH,28H,2AH,41H,35H,39H
            DB 7FH,0AH,3CH,42H,45H,49H,63H,48H
            DB 12H,0AH,30H,38H,39H,59H,4CH,51H
            DB 0B5H,09H,29H,3DH,2CH,3FH,5BH,53H
            DS 3700H-$
; =============================================================================
;  RECOLOR – a három másik csapatszín előállítása (közben a címkép látszik)
;  A zöld képkészletből (OPIMG) készül a másik három, az U3-ba. A CMAP
;  három színt ad: a világos zöld (12), a sötétzöld (4) és a fehér (15)
;  helyére valót. Előbb egy 256 bájtos átíró tábla készül (RCTAB), utána a
;  képek bájtjai ezen át másolódnak. A vörös lámpák így vörösek maradnak.
;  Letiltott megszakítással fut. Változik: AF, BC, DE, HL.
; =============================================================================
RECOLOR:    JR RC_GO
            DS 370CH-$
RC_GO:      LD DE,OPIMG2          ; az első szabad bájt a KTAB után
            LD HL,CMAP
            LD B,3                ; három új szín
RC_SET:     PUSH BC
            PUSH DE
            LD DE,RCTAB           ; E = a lefordítandó bájt
RC_B:       LD B,0AAH             ; a bal képpont bitjei
            CALL RC_PIX
            LD C,A
            LD B,55H              ; a jobb képpont bitjei
            CALL RC_PIX
            OR C
            LD (DE),A
            INC E
            JR NZ,RC_B
            POP DE                ; a készülő képkészlet címe
            PUSH HL
            LD HL,OPIMG
            LD BC,OPLEN
RC_CP:      PUSH HL
            LD L,(HL)             ; a kép bájtja a tábla indexe
            LD H,HIGH RCTAB
            LD A,(HL)
            LD (DE),A
            POP HL
            INC DE
            INC HL
            DEC BC
            LD A,B
            OR C
            JR NZ,RC_CP
            POP HL
            INC HL                ; a következő szín három bájtja
            INC HL
            INC HL
            POP BC
            DJNZ RC_SET
            RET
; --- Egy képpont fordítása. Be: E = bájt, B = a képpont bitjei, HL = a szín
;     három bájtja. Ki: A = az új képpont bitjei. BC, DE, HL megmarad.
RC_PIX:     PUSH HL
            LD A,E
            XOR C_LGREEN
            AND B
            JR Z,RP_0             ; világos karosszéria
            LD A,E
            XOR C_GRASS
            AND B
            JR Z,RP_1             ; sötét karosszéria
            LD A,E
            CPL                   ; a fehér minden bitje 1
            AND B
            JR Z,RP_2             ; csillogás
            LD A,E                ; minden más szín változatlan
            JR RP_END
RP_2:       INC HL
RP_1:       INC HL
RP_0:       LD A,(HL)
RP_END:     AND B
            POP HL
            RET
            DS 3770H-$

; =============================================================================
;  OPPS – az ellenfelek egy tv képnyi lépése
;  1. Mind a hét autó távolsága a sebességkülönbséggel változik; közben
;     kiderül a játékos helyezése.
;  2. Képenként egy autó dönt a tempójáról és a sávjáról (OPPAI).
;  3. A két legközelebbi látható autó kap helyet a képen.
;  4. Ha a hegysáv is rajzolásra vár, a hegyek és az ellenfelek felváltva
;     kerülnek sorra, így együtt sosem terhelik ugyanazt a tv képet. Amíg
;     ellenfél van a játékos mellett, a hegyek várnak.
;  5. A legközelebbi autót a ZCHECK a játékoshoz igazítja: a két rajz nem
;     fedheti egymást.
;  Változik: AF, BC, DE, HL, IX.
; =============================================================================
OPPS:       CALL OP_INI           ; RANK = 1, HL = CARS
            JR OM_ALL
            DS 3777H-$
OM_ALL:     LD B,7
OM_CAR:     PUSH BC
            CALL DELTA
            CALL OADD             ; A = a távolság legfelső bájtja
            RLCA
            JR C,OM_BEH           ; negatív: a játékos mögött van
            LD A,(RANK)
            INC A
            LD (RANK),A
OM_BEH:     CALL OIDX
            LD A,L
            ADD A,23              ; a következő autó adatai
            LD L,A
            POP BC
            DJNZ OM_CAR
            CALL OPPKOR           ; helyezés, majd AIGATE
            LD E,0                ; senki sincs kizárva
            CALL FINDMIN
            LD A,C
            LD (NEARP),A
            OR A
            JR Z,OP_N2            ; egy autó sem látszik
            LD E,A                ; a legközelebbi kizárva
            CALL FINDMIN
            LD A,C
OP_N2:      LD (NEAR2),A
; --- Hegyek vagy ellenfelek a következő képen?
            LD A,(HPART)
            OR A
            JR Z,OP_NOH           ; a hegysáv kész
            LD C,A
            LD A,(NEARP)
            OR A
            JR Z,OP_HILL          ; nincs ellenfél: mehet a hegy
            LD A,(ZONE)
            OR A
            JR NZ,OP_NOH          ; autó van mellettünk: a hegy vár
            LD A,(HTOG)
            XOR 1
            LD (HTOG),A
            JR Z,OP_NOH
            LD A,C
            LD (HGO),A            ; a hegy rajzolódik, az ellenfelek
            RET                   ; képe egy tv képig változatlan
OP_HILL:    LD A,C
            JR OP_HG
OP_NOH:     XOR A
OP_HG:      LD (HGO),A
; --- Az új helyek. Alapállapot: egyik autó sem látszik (O_NR = 0).
            XOR A
            LD (ZONE),A
            LD HL,CARS+O_NR
            LD DE,32
            LD B,7
OP_CLR:     LD (HL),A
            ADD HL,DE
            DJNZ OP_CLR
            LD A,(NEARP)
            OR A
            RET Z
            CALL PROJA
            CALL ZCHECK
            CALL C,CRASH          ; nem fér el a játékos mellett
            JR OP_2
            DS 37F9H-$
OP_2:       LD A,(NEAR2)
            OR A
            CALL NZ,PROJA
            NOP
            LD A,(NEAR2)
            OR A
            RET Z
; --- Ha a távolabbi autó a közelebbi soraiba lóg, és mellette sem fér el, a
;     FITS levágja az alját, mintha a közelebbi takarná. Nem látszik, ha nála
;     lejjebb kezdődne, vagy ha maga is a játékos magasságában lenne.
            LD A,(IX+O_NT)
            ADD A,(IX+O_NR)       ; az autó alatti első sor
            CP CARTOP+1
            JR NC,OP_HIDE
            LD A,(NEARP)
            CALL FITS
            RET C                 ; látszik, legfeljebb rövidebben
            DS 381BH-$
OP_HIDE:    LD (IX+O_NR),0
            RET

; ---------------------------------------------------------------------------
;  DELTA – a távolság tv képenkénti változása: (ellenfél - játékos) / 4
;  A sebességek 8.8 alakúak, 16 biten előjel nélkül; a kivonás carry bitje az
;  előjel, ezt az első RR lépteti be. Egység: 1/65536 csíkpár, mint a POS-nál.
;  Be: HL = autó. Ki: DE = előjeles változás. HL megmarad. Változik: AF.
; ---------------------------------------------------------------------------
DELTA:      PUSH HL
            LD A,L
            ADD A,O_SPD
            LD L,A
            LD E,(HL)
            INC L
            LD D,(HL)
            LD HL,(SPD)
            EX DE,HL
            OR A
            SBC HL,DE
            RR H
            RR L
            SRA H
            RR L
            EX DE,HL
            POP HL
            RET
; ---------------------------------------------------------------------------
;  OADD – a 32 bites távolsághoz az előjeles DE hozzáadása
;  Be: HL = autó. Ki: HL = autó + 3, A = a legfelső bájt. Változik: AF, C.
; ---------------------------------------------------------------------------
OADD:       LD A,D
            RLA
            SBC A,A
            LD C,A                ; előjel-kiterjesztés: 0 vagy 0FFH
            LD A,(HL)
            ADD A,E
            LD (HL),A
            INC L
            LD A,(HL)
            ADC A,D
            LD (HL),A
            INC L
            LD A,(HL)
            ADC A,C
            LD (HL),A
            INC L
            LD A,(HL)
            ADC A,C
            LD (HL),A
            RET
; ---------------------------------------------------------------------------
;  OIDX – a távolságból az OPROW indexe (O_IDX), 0FFH = nem látszik
;  DE = távolság + 0,3125 csíkpár, 1/256 egységben. 592-ig (2 csíkpár) 1/64-es
;  a lépés, azon túl 1/16-os. Be: HL = autó + 3. Ki: HL = autó + 9.
;  Változik: AF, DE.
; ---------------------------------------------------------------------------
OIDX:       DEC L
            DEC L
            LD A,(HL)
            ADD A,50H
            LD E,A
            INC L
            LD A,(HL)
            ADC A,0
            LD D,A
            INC L
            LD A,(HL)
            ADC A,0
            JR NZ,OI_NO           ; mögöttünk vagy nagyon messze
            PUSH HL
            LD HL,-592
            ADD HL,DE
            JR C,OI_FAR
            SRL D
            RR E
            SRL D
            RR E
            LD A,E
            JR OI_ST
OI_FAR:     LD A,H
            CP 3
            JR NC,OI_N2
            ADD HL,HL             ; * 16: az osztás eredménye a H-ban
            ADD HL,HL
            ADD HL,HL
            ADD HL,HL
            LD A,H
            ADD A,148
            CP 192
            JR C,OI_ST
OI_N2:      LD A,0FFH
OI_ST:      POP HL
            JR OI_W
OI_NO:      LD A,0FFH
OI_W:       LD E,A
            LD A,L
            ADD A,O_IDX-3
            LD L,A
            LD (HL),E
            RET
; ---------------------------------------------------------------------------
;  FINDMIN – a legközelebbi látható autó
;  Be: E = a kizárt autó alsó címe. Ki: C = a talált autóé, 0 = nincs.
;  Változik: AF, B, D, HL.
; ---------------------------------------------------------------------------
FINDMIN:    LD HL,CARS+O_IDX
            LD BC,0700H
            LD D,0FFH
FM_L:       LD A,L
            SUB O_IDX
            CP E
            JR Z,FM_N
            LD A,(HL)
            CP D
            JR NC,FM_N
            LD D,A
            LD A,L
            SUB O_IDX
            LD C,A
FM_N:       LD A,L
            ADD A,32
            LD L,A
            DJNZ FM_L
            RET
            DS 38B0H-$

; =============================================================================
;  PROJA – egy ellenfél helye a képen
;  A távolság indexéből táblázat adja az autó legalsó sorát, abból a méretét.
;  Az oldalirány a sávból (0 bal, 32 jobb szél) adódik: az autó felső és alsó
;  soránál is megnézi az aszfalt két szélét, és a szűkebbhez igazodik.
;  Be: A = az autó alsó címe. Ki: IX = autó, O_NT…O_NI. Minden második képen a
;  sáv egyet lép a célsáv felé; a PJ_LAT belépés ezt kihagyja (IX = autó).
;  Változik: AF, BC, DE, HL, IX.
; =============================================================================
PROJA:      LD E,A
            LD D,HIGH CARS
            PUSH DE
            POP IX
            LD A,(HPH)
            RRA
            JR NC,PJ_LAT
            LD A,(IX+O_LAT)
            CP (IX+O_LTG)
            JR Z,PJ_LAT
            JR C,PJ_UP
            DEC (IX+O_LAT)
            JR PJ_LAT
PJ_UP:      INC (IX+O_LAT)
PJ_LAT:     LD L,(IX+O_IDX)
            LD H,HIGH OPROW
            LD A,(HL)             ; az autó legalsó sora
            LD (IX+O_NR),A        ; 0 = nem látszik
            OR A
            RET Z
            LD C,A
            LD L,A
            INC H                 ; SIZEB
            LD L,(HL)             ; az SZT sora ugyanezen a lapon
            LD B,(HL)             ; szélesség
            INC L
            INC A
            LD D,(HL)             ; magasság
            SUB D
            LD (IX+O_NT),A        ; felső sor
            LD E,A
            INC L
            PUSH HL
            LD A,ROADLINES
            SUB E
            CP D
            JR C,PJ_CL            ; alul kilóg: kevesebb sor
            LD A,D
PJ_CL:      LD (IX+O_NR),A
            LD A,C
            CP ROADLINES
            JR C,PJ_BOT
            LD A,ROADLINES-1
PJ_BOT:     LD C,A
; --- Az aszfalt két széle a felső és az alsó sornál.
            LD A,E
            CALL PEDGE
            PUSH DE
            LD A,C
            CALL PEDGE
            POP HL
            LD A,H
            CP D
            JR NC,PJ_L
            LD A,D
PJ_L:       LD D,A                ; a nagyobb bal szél
            LD A,L
            CP E
            JR C,PJ_R
            LD A,E                ; a kisebb jobb szél
PJ_R:       SUB B
            SUB D                 ; a mozgástér képpontban
            JR NC,PJ_RNG
            XOR A
; --- Hely = bal szél + sáv * mozgástér / 32. Hatlépéses szorzás, H az eredmény.
PJ_RNG:     LD C,D
            LD E,A
            LD D,0
            LD HL,0
            LD A,(IX+O_LAT)
            ADD A,A
            ADD A,A
            LD B,6
PJ_M:       ADD HL,HL
            ADD A,A
            JR NC,PJ_M2
            ADD HL,DE
PJ_M2:      DJNZ PJ_M
            ADD HL,HL
            ADD HL,HL
            ADD HL,HL
            LD A,H
            ADD A,C
            POP HL
            SRL A                 ; carry = páratlan hely
            LD (IX+O_NX),A
            JR NC,PJ_EVEN
            INC L                 ; az eltolt képváltozat adatai
            INC L
            INC L
PJ_EVEN:    LD A,(HL)
            LD (IX+O_NW),A
            INC L
            LD E,(HL)
            INC L
            LD D,(HL)
            LD A,(IX+O_IMG)
            ADD A,E
            LD (IX+O_NI),A
            LD A,(IX+O_IMG+1)
            ADC A,D
            LD (IX+O_NI+1),A
            RET
; --- PEDGE: A = pályasor. Ki: D, E = a mozgástér bal és jobb széle. BC marad.
PEDGE:      LD L,A
            LD H,HIGH KCUR
            LD A,(HL)
            SRL A                 ; a bal rázókő széle - 2 képpont
            LD H,HIGH LADD
            LD E,A
            ADD A,(HL)
            LD D,A
            SET 7,L               ; RADD
            LD A,E
            ADD A,(HL)
            LD E,A
            RET
            DS 3970H-$

; =============================================================================
;  ZCHECK – a legközelebbi ellenfél és a játékos viszonya
;  Csak akkor van teendő, ha az ellenfél sorai érintik a játékos autójának
;  sorait (56–85.). Ekkor a bal sávban lévő autó a játékos bal, a jobb sávban
;  lévő a jobb oldali határa. Ha a játékos átlépné, a program legfeljebb 2
;  képponttal visszatolja: ez az oldalérintés, ára 1 km/h képenként.
;  Be: IX = autó. Ki: carry = 1, ha így nem férnek el egymás mellett.
;  Változik: AF, BC, HL; CARX, SPD, ZONE, FXREQ.
; =============================================================================
ZCHECK:     LD A,(IX+O_NR)
            OR A
            RET Z                 ; nem látszik
            LD A,(IX+O_NT)
            CP CARTOP+CARLINES
            RET NC                ; már a játékos alatt van
            ADD A,(IX+O_NR)
            CP CARTOP+1
            CCF
            RET NC                ; még a játékos előtt van
            LD (ZONE),A
            LD A,(IX+O_LAT)
            CP 16
            LD A,(IX+O_NX)
            JR NC,ZC_RIGHT
            ADD A,(IX+O_NW)       ; balra van: CARPX legalább
            INC A                 ; 2 * (jobb széle + 1 bájt perem)
            ADD A,A
            LD C,A
            LD A,(CARPX)
            CP C
            RET NC
            JR ZC_PUSH
ZC_RIGHT:   SUB 14                ; jobbra van: a játékos 15 bájtos
            ADD A,A               ; képe az ellenfél pereméig érhet
            INC A
            LD C,A
            LD A,(CARPX)
            CP C
            RET Z
            CCF
            RET NC
; --- A játékos új helye C lenne. Feltétel: a képernyőn lévő képétől legfeljebb
;     2 képpontra van (ennyit töröl a perem), és az aszfalton marad.
ZC_PUSH:    CALL ZC_OV            ; kis átfedés: nincs ütközés; A = OLDX
            SUB C
            ADD A,2
            CP 5
            CCF
            RET C
            LD A,(KCUR+CARBODY)
            RRCA
            AND 7EH
            ADD A,LIM_L
            LD B,A
            LD A,C
            SUB B
            RET C
            CP LIM_W+1
            CCF
            RET C
            LD A,C
            LD (CARPX),A
            CALL SZ_OL            ; szikra; HL = FXREQ
            INC (HL)              ; súrlódó hang kérése
            XOR A
            LD (CARX),A
            LD A,(SPD+1)
            CP 40
            CCF
            RET NC                ; lassan nincs további veszteség
            DEC A
            LD (SPD+1),A
            OR A
            RET
            DS 39E0H-$

; =============================================================================
;  REJECT – ütközés: az ellenfél és a játékos nem fér el egymás mellett
;  Az ellenfél e képen tett közeledését visszavonja. Ha a játékos volt a
;  gyorsabb, hátulról ütközött: az ellenfélnél 16 km/h-val lassabb lesz. Ha az
;  ellenfél volt a gyorsabb, ő veszi át a játékos sebességét. Ha a kanyar miatt
;  még így sincs hely, az ellenfél közvetlenül a játékos elé vagy mögé kerül.
;  Be: IX = autó. Változik: AF, BC, DE, HL.
; =============================================================================
REJECT:     PUSH IX
            POP HL
            CALL DELTA
            LD A,D
            PUSH AF               ; B7 = a játékos a gyorsabb
            XOR A
            SUB E
            LD E,A
            LD A,0
            SBC A,D
            LD D,A                ; DE = -változás
            CALL OADD
            CALL OIDX
            POP AF
            OR A
            JP P,RJ_OPP
            LD A,(IX+O_SPD+1)
            SUB 16
            JR NC,RJ_1
            XOR A
RJ_1:       LD HL,SPD+1
            CP (HL)
            JR NC,RJ_2            ; már lassabb
            LD (HL),A
RJ_2:       JR RJ_RE
RJ_OPP:     LD A,(SPD+1)
            LD (IX+O_SPD+1),A
RJ_RE:      CALL PJ_LAT
            CALL ZCHECK
            RET NC
; --- Nincs hely. Elöl: 138/256 csíkpár (55. sor, a játékos teteje fölött),
;     hátul: -88/256 csíkpár, ott már nem látszik.
            LD A,(IX+O_NT)
            CP 54
            LD HL,8A00H
            LD DE,0
            JR C,RJ_SET
            LD HL,0A800H
            LD DE,-1
RJ_SET:     LD (IX+0),L
            LD (IX+1),H
            LD (IX+2),E
            LD (IX+3),D
            PUSH IX
            POP HL
            INC L
            INC L
            INC L
            CALL OIDX
            XOR A
            LD (ZONE),A
            JP PJ_LAT
            DS 3A50H-$

; =============================================================================
;  OPPAI – egy ellenfél döntései; képenként a soron következő autóé
;  Célsebesség: a saját tempó, de legfeljebb a kanyar élességéhez tartozó
;  CVTAB – O_CW érték; az ívet az autó saját helye adja (IVKER). Aki az O_RB-nél többel vezet a játékos előtt, csíkpá-
;  ronként 2 egységgel lassabb, így a lemaradt játékos utolérheti. 3 csík-
;  párnál jobban nem zárkóznak fel egymásra. A lassítás legfeljebb FEKM: aki a
;  szakaszán elérhető sebesség felénél lassabban megy, ahhoz senki sem lassít.
;  Sáv: a közeli autó a közelebbi szélre húzódik, a mögöttünk lévő a játékossal
;  ellentétes szélre áll, a távolabbi néha véletlen sávot választ.
;  Változik: AF, BC, DE, HL, IX.
; =============================================================================
OPPAI:      LD HL,AIIDX
            LD A,(HL)
            ADD A,32
            JR NZ,AI_0            ; a lap vége után újra az első
            LD A,LOW CARS
            NOP                   ; (kitöltés)
            NOP
AI_0:       LD (HL),A
            LD E,A
            LD D,HIGH CARS
            PUSH DE
            POP IX
            LD A,(RND)            ; 5x + 17: 256 hosszú sorozat
            LD C,A
            ADD A,A
            ADD A,A
            ADD A,C
            ADD A,17
            LD (RND),A
; --- B = célsebesség.
            CALL IVKER            ; A = az autó saját szakaszának szintje
            SUB STRAIGHT
            JR NC,AI_ABS
            NEG
AI_ABS:     RRCA
            RRCA
            AND 0FH
            ADD A,LOW CVTAB
            CALL GETTAB
            LD A,E
            SUB (IX+O_CW)         ; a gyengébb versenyző lassabban fordul
            CP (IX+O_PACE)
            JR C,AI_1
            LD A,(IX+O_PACE)
AI_1:       LD B,A
            LD E,(IX+1)           ; DE = távolság, 8.8 csíkpár
            LD D,(IX+2)
            CALL AI_KOR           ; A = előjel; más körben járónál 80H
            OR A
            JP M,AI_2             ; mögöttünk vagy más körben: saját tempó
            JR NZ,AI_FAR
            LD A,D
            SUB (IX+O_RB)
            JR C,AI_2
            ADD A,A               ; csíkpáronként 2 egységgel lassabb
            JR C,AI_FAR
            CP 60
            JR C,AI_LAG
AI_FAR:     LD A,60               ; legfeljebb ennyivel (kb. 80 km/h)
AI_LAG:     CALL AI_FEK           ; de csak amennyit a játékos tempója indokol
            LD B,A
AI_2:       CALL PARK             ; célba ért? Ha nem: A = D + 20
            CP 80
            JR NC,AI_SPD
            PUSH IX
            POP HL
            LD C,L
            INC C                 ; a saját adat, kihagyandó
            LD HL,CARS+1
AI_Q:       LD A,L
            CP C
            JR Z,AI_QN
            LD A,(HL)
            SUB E
            INC L
            LD A,(HL)
            SBC A,D               ; ennyivel van előbbre a másik
            DEC L
            CP 3
            JR NC,AI_QN           ; mögötte vagy elég messze
            CALL AI_QK            ; a másik sebessége, ha egy körben járnak
            JR AI_Q0
            DS 3AD6H-$
AI_Q0:      SUB 6
            JR NC,AI_Q1
            XOR A
AI_Q1:      CP B
            JR NC,AI_QN
            LD B,A
AI_QN:      LD A,L
            ADD A,32
            LD L,A
            CP LOW CARS           ; az utolsó után az L átfordul
            JR NC,AI_Q
; --- A sebesség közelít a célhoz: gyorsulás az ACCT 5,5-szeresével, fékezés
;     8 egységnyi lépéssel (egy autó minden 7. képen kerül sorra).
AI_SPD:     LD L,(IX+O_SPD)
            LD H,(IX+O_SPD+1)
            LD A,H
            CP B
            JR Z,AI_LANE
            JR NC,AI_BRK
            RRCA
            RRCA
            RRCA
            RRCA
            AND 0FH
            ADD A,LOW ACCT
            CALL GETTAB
            CALL AI_ACC
            NOP                   ; (kitöltés)
            LD A,H
            CP B
            JR C,AI_ST
            LD H,B
            LD L,0
            JR AI_ST
AI_BRK:     SUB 8
            JR C,AI_BB
            CP B
            JR NC,AI_BH
AI_BB:      LD A,B
AI_BH:      LD H,A
AI_ST:      LD (IX+O_SPD),L
            LD (IX+O_SPD+1),H
; --- Sáv.
AI_LANE:    LD A,(IX+3)
            OR A
            JP M,AI_LB
            LD A,(IX+2)
            CP 2
            JR NC,AI_LR
            LD A,(IX+O_LAT)       ; közel: ki a közelebbi szélre
            CP 16
            LD A,0
            JR C,AI_LT
            LD A,32
            JR AI_LT
AI_LB:      LD A,(IX+O_IDX)
            INC A
            RET NZ                ; már mellettünk: sávot nem vált
            LD A,(KCUR+CARBODY)
            SRL A
            ADD A,LIM_L+23        ; a játékos mozgásterének közepe
            LD B,A
            LD A,(CARPX)
            CP B
            SBC A,A               ; a játékos balra van: jobb sáv
            AND 32
            LD (IX+O_LAT),A
AI_LT:      LD (IX+O_LTG),A
            RET
AI_LR:      LD A,(RND)
            CP 32
            RET NC                ; nyolcból hétszer marad a sáv
            AND 18H
            ADD A,4
            JR AI_LT
            DS 3B60H-$

; =============================================================================
;  OPPDRAW – az ellenfelek kirajzolása
;  Előbb minden autó régi képének kimaradó részei törlődnek, csak utána
;  rajzolódnak az új képek, így egyik törlése sem ronthat a másikon.
;  Változik: AF, BC, DE, HL, IX, IY.
; =============================================================================
OPPDRAW:    LD HL,CARS+O_NR
            LD B,7
OD_1:       LD A,(HL)
            LD C,L
            LD D,A
            LD A,L
            ADD A,O_OR-O_NR
            LD L,A
            LD A,D
            OR (HL)               ; 0: most sem látszik, eddig sem
            PUSH BC
            CALL NZ,OERASE
            POP BC
            LD A,C
            ADD A,32
            LD L,A
            LD H,HIGH CARS
            DJNZ OD_1
            LD HL,CARS+O_NR
            LD B,7
OD_2:       LD A,(HL)
            OR A
            LD C,L
            PUSH BC
            CALL NZ,OBLIT
            POP BC
            LD A,C
            ADD A,32
            LD L,A
            LD H,HIGH CARS
            DJNZ OD_2
            RET
; ---------------------------------------------------------------------------
;  OERASE – a régi kép azon részei, amelyeket az új kép és pereme nem fed le
;  Az O_CHG jelzi az OBLIT-nek, hogy változott-e valami. Négy téglalap lehet:
;  fölül, alul, balra, jobbra. Be: C = az O_NR alsó címe.
; ---------------------------------------------------------------------------
OERASE:     LD A,C
            SUB O_NR
            LD E,A
            LD D,HIGH CARS
            PUSH DE
            POP IX
            ADD A,O_NT
            LD L,A
            ADD A,6
            LD E,A
            LD B,6
OE_C:       LD A,(DE)             ; hely, méret és kép összevetése
            CP (HL)
            JR NZ,OE_DIF
            INC L
            INC E
            DJNZ OE_C
            LD (IX+O_CHG),B       ; 0: nincs teendő
            RET
OE_DIF:     LD (IX+O_CHG),1
            LD A,(IX+O_OR)
            OR A
            RET Z                 ; eddig nem látszott
            LD A,(IX+O_NR)
            OR A
            JR NZ,OE_PART
            LD L,(IX+O_OT)        ; eltűnt: az egész törlődik
            LD B,(IX+O_OR)
            LD (IX+O_OR),0
            JR OE_OX
; --- Fölül: a régi teteje az új fölött van.
OE_PART:    LD A,(IX+O_NT)
            SUB (IX+O_OT)
            JR Z,OE_BEL
            JR C,OE_BEL
            CP (IX+O_OR)
            JR C,OE_AB
            LD A,(IX+O_OR)
OE_AB:      LD B,A
            LD L,(IX+O_OT)
            CALL OE_OX
; --- Alul.
OE_BEL:     LD A,(IX+O_NT)
            ADD A,(IX+O_NR)
            CP (IX+O_OT)
            JR NC,OE_B1
            LD A,(IX+O_OT)
OE_B1:      LD L,A
            LD A,(IX+O_OT)
            ADD A,(IX+O_OR)
            SUB L
            JR Z,OE_LEFT
            JR C,OE_LEFT
            LD B,A
            CALL OE_OX
; --- Balra: a régi bal széle az új peremén kívül van.
OE_LEFT:    LD A,(IX+O_NX)
            DEC A
            SUB (IX+O_OX)
            JR Z,OE_RIGHT
            JR C,OE_RIGHT
            CP (IX+O_OW)
            JR C,OE_L1
            LD A,(IX+O_OW)
OE_L1:      LD C,A
            LD E,(IX+O_OX)
            CALL OE_ROWS
; --- Jobbra.
OE_RIGHT:   LD A,(IX+O_NX)
            ADD A,(IX+O_NW)
            INC A
            CP (IX+O_OX)
            JR NC,OE_R1
            LD A,(IX+O_OX)
OE_R1:      LD E,A
            LD A,(IX+O_OX)
            ADD A,(IX+O_OW)
            SUB E
            RET Z
            RET C
            LD C,A
OE_ROWS:    LD L,(IX+O_OT)
            LD B,(IX+O_OR)
            JR FILLR
OE_OX:      LD E,(IX+O_OX)
            LD C,(IX+O_OW)
; ---------------------------------------------------------------------------
;  FILLR – téglalap feltöltése aszfaltszínnel
;  Be: L = pályasor, B = sorok, E = bájtoszlop, C = bájtok. Változik: AF, B,
;  DE, HL.
; ---------------------------------------------------------------------------
FILLR:      LD H,HIGH ROWLO
            LD A,(HL)
            ADD A,E
            LD E,A
            INC H                 ; ROWHI
            LD D,(HL)
            EX DE,HL
FR_ROW:     LD D,C
            LD A,C_ROAD
FR_B:       LD (HL),A
            INC L
            DEC D
            JR NZ,FR_B
            LD A,L
            SUB C
            ADD A,64
            LD L,A
            JR NC,FR_NC
            INC H
FR_NC:      DJNZ FR_ROW
            RET
; ---------------------------------------------------------------------------
;  OBLIT – az ellenfél új képe, két oldalán egy-egy bájt aszfaltszínű peremmel
;  A sor másolása 11 kifejtett LDI-ból áll; az IY annyival előbbre mutat, ahány
;  bájt széles a kép. B a sorszámláló: az LDI miatt C minden sorban nagy
;  értéket kap (D >= 0A6H). Be: C = az O_NR alsó címe.
; ---------------------------------------------------------------------------
OBLIT:      LD A,C
            SUB O_NR
            LD E,A
            LD D,HIGH CARS
            PUSH DE
            POP IX
            LD A,(IX+O_CHG)
            OR A
            RET Z
            LD A,63
            SUB (IX+O_NW)
            LD (OBSTEP),A         ; a jobb peremtől a következő sorig
            LD A,LOW OB_END
            SUB (IX+O_NW)
            SUB (IX+O_NW)
            LD L,A
            LD H,HIGH OB_END
            PUSH HL
            POP IY                ; belépés az LDI-sorba
            LD L,(IX+O_NT)
            LD H,HIGH ROWLO
            LD A,(IX+O_NX)
            DEC A
            ADD A,(HL)
            LD E,A
            INC H
            LD D,(HL)
            LD B,(IX+O_NR)
            LD L,(IX+O_NI)
            LD H,(IX+O_NI+1)
OB_ROW:     LD C,D                ; B védelme
            LD A,C_ROAD
            LD (DE),A             ; bal perem
            INC E
            JP (IY)
OB_CH:      LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
            LDI
OB_END:     LD (DE),A             ; jobb perem, az A még C_ROAD
            LD A,(OBSTEP)
            ADD A,E
            LD E,A
            JR NC,OB_NC
            INC D
OB_NC:      DJNZ OB_ROW
            PUSH IX               ; az új hely lesz a régi
            POP HL
            LD A,L
            ADD A,O_NT
            LD L,A
            ADD A,6
            LD E,A
            LD D,H
            LD BC,6
            LDIR
            RET
; ---------------------------------------------------------------------------
;  AIGATE – az ellenfelek akkor indulnak, amikor a rajtlámpa zöldre vált (GO)
;  Azokon a képeken, amelyeken a hegysáv rajzolódott, a döntés kimarad, hogy
;  minden beleférjen a tv képbe. Változik: mint az OPPAI-nál.
; ---------------------------------------------------------------------------
AIGATE:     LD A,(HGO)
            OR A
            RET NZ
            LD A,(GO)
            OR A
            RET Z
            CALL OPPAI
            JP KORVALT            ; áthaladt-e a célvonalon, fél körnél messzebb van-e
            DS 3D00H-$
; =============================================================================
;  AZ ELLENFELEK TÁBLÁI ÉS KÉPEI
; =============================================================================
; OPROW: az ellenfél legalsó képsora a távolság szerint. 0–147: 1/64 csíkpár
; lépések -0,3125-től, 148–191: 1/16 csíkpár lépések 2-től. 0 = nem látszik.
; 192–254: a célvonal (LINE) sora 1/16 csíkpár lépésekben 4-től. A 255. elem
; mindig 0: a 0FFH index a nem látszó autóé.
OPROW:      DB 00H,00H,00H,00H,6EH,6CH,6BH,69H,67H,65H,63H,62H,60H,5FH,5DH,5CH
            DB 5AH,59H,58H,56H,55H,54H,53H,51H,50H,4FH,4EH,4DH,4CH,4BH,4AH,49H
            DB 48H,47H,46H,45H,44H,43H,43H,42H,41H,40H,3FH,3FH,3EH,3DH,3DH,3CH
            DB 3BH,3AH,3AH,39H,39H,38H,37H,37H,36H,36H,35H,34H,34H,33H,33H,32H
            DB 32H,31H,31H,30H,30H,2FH,2FH,2EH,2EH,2DH,2DH,2DH,2CH,2CH,2BH,2BH
            DB 2BH,2AH,2AH,29H,29H,29H,28H,28H,28H,27H,27H,26H,26H,26H,25H,25H
            DB 25H,24H,24H,24H,24H,23H,23H,23H,22H,22H,22H,22H,21H,21H,21H,20H
            DB 20H,20H,20H,1FH,1FH,1FH,1FH,1EH,1EH,1EH,1EH,1DH,1DH,1DH,1DH,1DH
            DB 1CH,1CH,1CH,1CH,1CH,1BH,1BH,1BH,1BH,1AH,1AH,1AH,1AH,1AH,1AH,19H
            DB 19H,19H,19H,19H,18H,18H,17H,16H,16H,15H,15H,14H,14H,13H,12H,12H
            DB 12H,11H,11H,10H,10H,0FH,0FH,0FH,0EH,0EH,0DH,0DH,0DH,0CH,0CH,0CH
            DB 0CH,0BH,0BH,0BH,0AH,0AH,0AH,0AH,00H,00H,00H,00H,00H,00H,00H,00H
            DB 0AH,0AH,0AH,0AH,09H,09H,09H,09H,08H,08H,08H,08H,08H,07H,07H,07H
            DB 07H,07H,06H,06H,06H,06H,06H,06H,05H,05H,05H,05H,05H,05H,04H,04H
            DB 04H,04H,04H,04H,04H,04H,03H,03H,03H,03H,03H,03H,03H,03H,02H,02H
            DB 02H,02H,02H,02H,02H,02H,02H,02H,01H,01H,01H,01H,01H,01H,01H,00H
; SIZEB: képsor -> a méret SZT-beli adatainak alsó címe.
SIZEB:      DB 80H,80H,80H,80H,80H,80H,80H,80H,80H,80H,80H,80H,80H,80H,80H,80H
            DB 80H,88H,88H,88H,88H,88H,88H,90H,90H,90H,90H,98H,98H,98H,98H,98H
            DB 98H,98H,0A0H,0A0H,0A0H,0A0H,0A0H,0A0H,0A0H,0A0H,0A8H,0A8H,0A8H,0A8H,0A8H,0A8H
            DB 0A8H,0A8H,0B0H,0B0H,0B0H,0B0H,0B0H,0B0H,0B0H,0B0H,0B0H,0B0H,0B0H,0B0H,0B0H,0B0H
            DB 0B0H,0B0H,0B0H,0B0H,0B0H,0B0H,0B0H,0B0H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H
            DB 0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H
            DB 0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H
            DS 3E80H-$
; SZT: szélesség, magasság, (bájtszélesség, képcím eltolása) páros és páratlan helyre.
SZT:        DB 04H,05H,02H,00H,00H,03H,0AH,00H
            DB 06H,08H,03H,19H,00H,04H,31H,00H
            DB 08H,0AH,04H,51H,00H,05H,79H,00H
            DB 0AH,0DH,05H,0ABH,00H,06H,0ECH,00H
            DB 0CH,0FH,06H,3AH,01H,07H,94H,01H
            DB 0EH,12H,07H,0FDH,01H,08H,7BH,02H
            DB 10H,14H,08H,0BH,03H,09H,0ABH,03H
            DB 14H,19H,0AH,5FH,04H,0BH,59H,05H
; CMAP: a többi csapatszín (vörös, fehér, sárga): világos, sötét karosszéria, csillogás (két képpontos bájt).
CMAP:       DB 0CCH,0CH,0FFH
            DB 0FFH,00H,0F3H
            DB 0FCH,3CH,0FFH
            DS 3F00H-$
; LADD, RADD: a bal szélhez (KCUR/2) adva az ellenfél mozgásterének két széle.
LADD:       DB 08H,08H,08H,08H,08H,08H,08H,08H,08H,08H,08H,0AH,0AH,0AH,0AH,0AH
            DB 0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0AH
            DB 0AH,0BH,0BH,0BH,0BH,0BH,0BH,0BH,0BH,0BH,0BH,0BH,0BH,0BH,0BH,0BH
            DB 0BH,0BH,0BH,0BH,0BH,0BH,0BH,0CH,0CH,0CH,0CH,0CH,0CH,0CH,0CH,0CH
            DB 0CH,0CH,0CH,0CH,0CH,0CH,0CH,0CH,0CH,0CH,0CH,0CH,0CH,0DH,0DH,0DH
            DB 0DH,0DH,0DH,0DH,0DH,0DH,0DH,0DH
            DS 3F80H-$
RADD:       DB 09H,09H,0BH,0BH,0DH,0DH,0FH,0FH,11H,11H,13H,14H,14H,16H,18H,18H
            DB 1AH,1AH,1CH,1CH,1EH,1EH,20H,20H,22H,24H,24H,26H,26H,28H,28H,2AH
            DB 2AH,2CH,2EH,2EH,30H,30H,32H,34H,34H,36H,36H,38H,38H,3AH,3AH,3CH
            DB 3CH,3EH,40H,40H,42H,42H,44H,46H,46H,48H,48H,4AH,4AH,4CH,4CH,4EH
            DB 50H,50H,52H,52H,54H,54H,56H,56H,58H,58H,5AH,5CH,5CH,5EH,60H,60H
            DB 62H,62H,64H,64H,66H,66H,68H,6AH
            DS 4000H-$
; OPIMG: a zöld ellenfél képei 4–20 képpont szélességben, páros, majd páratlan helyre.
OPIMG:      DB 2BH,17H,0F0H,0A0H,30H,30H,0F0H,70H,00H,00H,3FH,03H,3FH,7AH,0F0H,15H
            DB 3AH,30H,35H,7AH,0B0H,0B5H,2AH,00H,15H,2AH,0F0H,3FH,0F0H,0F0H,0F0H,50H
            DB 0F0H,0F0H,0F0H,0FAH,0F0H,88H,00H,44H,20H,0F0H,50H,02H,20H,00H,15H,3FH
            DB 00H,3FH,50H,0B5H,3FH,7AH,0F0H,0F0H,0B5H,2AH,0F0H,0F0H,0B5H,7AH,0F5H,0F0H
            DB 0B5H,6EH,00H,00H,9DH,3AH,50H,0A0H,0B5H,2BH,10H,00H,15H,2AH,3FH,2AH
            DB 15H,3FH,0F0H,0F0H,3FH,0F0H,0F0H,0F0H,0F0H,35H,03H,03H,7AH,0F0H,0F0H,0F0H
            DB 0F0H,0F0H,0F5H,0FAH,0F0H,0CCH,00H,00H,0CCH,20H,00H,00H,10H,00H,0B0H,70H
            DB 00H,00H,30H,30H,00H,00H,15H,15H,00H,3FH,7AH,0F0H,0B5H,3FH,7AH,0F0H
            DB 0F0H,0F0H,0B5H,3AH,2BH,03H,17H,0B5H,7AH,0F0H,0F0H,0F0H,0B5H,7AH,0F0H,0FFH
            DB 0F0H,0B5H,6EH,88H,00H,44H,9DH,3AH,00H,00H,00H,35H,2AH,50H,30H,0A0H
            DB 15H,2AH,10H,30H,20H,15H,2AH,00H,2AH,2AH,15H,3FH,50H,0F0H,0B5H,3FH
            DB 3FH,03H,03H,02H,3FH,0F0H,0F0H,0F0H,0F0H,0F0H,35H,03H,03H,02H,7AH,0F0H
            DB 0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0FFH,0F0H,0F0H,30H,30H,30H,30H,30H,0CCH,00H
            DB 00H,00H,0CCH,20H,00H,00H,00H,10H,0F0H,30H,0F0H,30H,0F0H,00H,00H,30H
            DB 00H,02H,00H,00H,30H,00H,02H,00H,3FH,2AH,00H,00H,3FH,2AH,0F0H,0F0H
            DB 3FH,3FH,3FH,2BH,03H,03H,15H,3FH,7AH,0F0H,0F0H,0F0H,0F0H,0B5H,3AH,2BH
            DB 03H,03H,15H,0B5H,7AH,0F0H,0F0H,0F0H,0F0H,0B5H,7AH,0F0H,0F5H,0FAH,0F0H,0B5H
            DB 3AH,30H,30H,30H,30H,35H,6EH,88H,00H,00H,44H,9DH,3AH,00H,00H,00H
            DB 00H,35H,7AH,0B0H,70H,0B0H,70H,0B5H,2AH,00H,10H,20H,01H,15H,2AH,00H
            DB 10H,20H,01H,15H,2AH,15H,3FH,00H,00H,15H,3FH,7AH,0F0H,0F0H,15H,3FH
            DB 3FH,01H,52H,03H,17H,3FH,0F0H,0F0H,0F0H,0F0H,0F0H,0B0H,35H,01H,52H,03H
            DB 17H,3AH,70H,0F0H,0F0H,0F0H,0F0H,10H,0F5H,0F0H,0F0H,0F0H,0F5H,0B0H,0F0H,0F0H
            DB 0A0H,0FAH,0F0H,0B0H,30H,30H,30H,30H,30H,30H,0CCH,00H,00H,00H,44H,88H
            DB 20H,00H,00H,00H,00H,10H,0F0H,30H,0F4H,0B0H,30H,0B0H,00H,50H,00H,50H
            DB 20H,00H,00H,10H,00H,20H,00H,00H,00H,00H,00H,00H,00H,00H,00H,3FH
            DB 3FH,3FH,2AH,15H,3FH,3FH,0F0H,0F0H,0A0H,3FH,3FH,3FH,2AH,03H,0A1H,03H
            DB 3FH,3FH,7AH,0F0H,0F0H,0F0H,0F0H,0F0H,35H,3AH,2AH,03H,0A1H,03H,3FH,35H
            DB 3AH,0F0H,0F0H,0F0H,0F0H,0A0H,35H,7AH,0FAH,0F0H,0F0H,0F0H,0FAH,35H,7AH,0F0H
            DB 0F0H,55H,0F0H,0F0H,35H,3AH,30H,30H,30H,30H,30H,35H,6EH,88H,00H,00H
            DB 00H,0CCH,15H,3AH,00H,00H,00H,00H,00H,35H,7AH,0B0H,70H,0F8H,30H,70H
            DB 35H,2AH,00H,0A0H,00H,0B0H,00H,15H,2AH,00H,20H,10H,00H,00H,15H,2AH
            DB 00H,00H,00H,00H,00H,15H,2AH,15H,3FH,3FH,3FH,00H,3FH,3FH,3FH,00H
            DB 00H,00H,3FH,3FH,3FH,2AH,53H,00H,03H,3FH,3FH,0FAH,0F0H,0F0H,0F0H,0F0H
            DB 0F0H,0B0H,0FAH,0F0H,0F0H,0F0H,0F0H,0F0H,0B0H,0B5H,2BH,03H,0F0H,03H,15H,3AH
            DB 0A0H,0F0H,0F0H,0F0H,0F0H,0F0H,10H,0FAH,0F0H,0F0H,0F0H,0F0H,0F0H,0B0H,0FAH,0F0H
            DB 0F0H,0FFH,0F0H,0F0H,0B0H,0F0H,0F0H,0F0H,0FFH,0F0H,0F0H,0B0H,30H,30H,30H,30H
            DB 30H,30H,30H,44H,88H,00H,00H,00H,44H,88H,0A0H,00H,00H,00H,00H,00H
            DB 10H,0B0H,00H,50H,0F0H,0A0H,00H,30H,00H,50H,0B0H,30H,70H,00H,00H,01H
            DB 00H,20H,00H,10H,00H,00H,01H,00H,20H,00H,10H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,2AH,00H,3FH,2AH,00H,00H,15H,3FH,3FH,2AH,00H,00H
            DB 15H,3FH,3FH,3FH,3FH,01H,0A2H,01H,17H,3FH,3FH,7FH,0F0H,0F0H,0F0H,0F0H
            DB 0F0H,0F0H,35H,7FH,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,35H,7AH,3FH,03H,52H,0A1H
            DB 02H,3FH,35H,7AH,50H,0F0H,0F0H,0F0H,0F0H,0A0H,35H,7FH,0F0H,0F0H,0F0H,0F0H
            DB 0F0H,0F0H,35H,7FH,0F0H,0F0H,0F5H,0FAH,0F0H,0F0H,35H,7AH,0F0H,0F0H,0F5H,0FAH
            DB 0F0H,0F0H,35H,3AH,30H,30H,30H,30H,30H,30H,35H,2AH,0CCH,00H,00H,00H
            DB 00H,0CCH,15H,7AH,00H,00H,00H,00H,00H,00H,35H,7AH,20H,00H,0F0H,0F0H
            DB 00H,10H,35H,2AH,00H,0F0H,30H,30H,0A0H,00H,15H,2AH,02H,10H,00H,00H
            DB 20H,00H,15H,2AH,02H,10H,00H,00H,20H,00H,15H,2AH,00H,00H,00H,00H
            DB 00H,00H,15H,3FH,00H,15H,3FH,00H,00H,00H,3FH,3FH,3FH,2AH,00H,00H
            DB 15H,3FH,3FH,3FH,3FH,51H,0A2H,01H,02H,3FH,3FH,3FH,2AH,03H,52H,0A1H
            DB 03H,15H,3FH,0FAH,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0B0H,0BAH,30H,30H,30H,30H
            DB 30H,30H,30H,0B5H,2AH,03H,52H,0A1H,03H,15H,3AH,0A0H,0F0H,0F0H,0F0H,0F0H
            DB 0F0H,0F0H,10H,0FAH,0FAH,0F0H,0F0H,0F0H,0F0H,0F5H,0B0H,0FAH,0F0H,0F0H,0F5H,0FAH
            DB 0F0H,0F0H,0B0H,0F0H,0F0H,0F0H,0F5H,0FAH,0F0H,0F0H,0B0H,30H,30H,30H,30H,30H
            DB 30H,30H,30H,44H,88H,00H,00H,00H,00H,44H,88H,20H,00H,2AH,2AH,15H
            DB 15H,00H,10H,0B0H,20H,00H,0F0H,0F0H,00H,10H,30H,0F0H,0B0H,30H,0F4H,0F8H
            DB 30H,70H,0B0H,00H,00H,70H,00H,00H,0B0H,00H,00H,01H,00H,00H,00H,00H
            DB 00H,01H,00H,01H,00H,00H,00H,00H,00H,01H,00H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,2AH,15H,00H,3FH,00H,3FH,00H,15H,3FH,3FH,3FH,00H,00H
            DB 00H,3FH,3FH,3FH,3FH,3FH,2AH,0F3H,00H,03H,15H,3FH,3FH,3FH,3FH,01H
            DB 03H,0F0H,03H,02H,3FH,3FH,7FH,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,35H,7FH
            DB 30H,30H,30H,30H,30H,30H,30H,35H,7AH,3FH,01H,03H,0F0H,03H,02H,3FH
            DB 35H,7AH,50H,0F0H,0F0H,0F0H,0F0H,0F0H,0A0H,35H,7FH,0F5H,0F0H,0F0H,0F0H,0F0H
            DB 0F0H,0FAH,35H,7FH,0F0H,0F0H,0F0H,0FFH,0F0H,0F0H,0F0H,35H,7AH,0F0H,0F0H,0F0H
            DB 0FFH,0F0H,0F0H,0F0H,35H,3AH,30H,30H,30H,30H,30H,30H,30H,35H,2AH,0CCH
            DB 00H,00H,00H,00H,00H,0CCH,15H,3AH,00H,15H,15H,00H,2AH,2AH,00H,35H
            DB 7AH,30H,00H,50H,0F0H,0A0H,00H,30H,35H,7AH,0F0H,30H,70H,0FCH,0B0H,30H
            DB 0F0H,35H,2AH,00H,10H,0A0H,00H,50H,20H,00H,15H,2AH,02H,00H,00H,00H
            DB 00H,00H,02H,15H,2AH,02H,00H,00H,00H,00H,00H,02H,15H,2AH,00H,00H
            DB 00H,00H,00H,00H,00H,15H,3FH,00H,2AH,15H,2AH,15H,2AH,00H,3FH,3FH
            DB 3FH,3FH,00H,00H,00H,00H,3FH,3FH,3FH,3FH,3FH,2AH,0F0H,0F0H,0F0H,0F0H
            DB 15H,3FH,3FH,3FH,3FH,01H,03H,52H,0A1H,03H,02H,3FH,3FH,0FAH,0F0H,0F0H
            DB 0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0B0H,0FAH,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H
            DB 0B0H,0BAH,30H,30H,30H,30H,30H,30H,30H,30H,30H,0B0H,3FH,01H,03H,52H
            DB 0A1H,03H,02H,3FH,0B0H,0B0H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0A0H,0B0H,0FAH
            DB 0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0B0H,0FAH,0FFH,0F0H,0F0H,0F0H,0F0H,0F0H
            DB 0F0H,0FAH,0B0H,0FAH,0F0H,0F0H,0F0H,0FFH,0FFH,0F0H,0F0H,0F0H,0B0H,0FAH,0F0H,0F0H
            DB 0F0H,0AAH,55H,0F0H,0F0H,0F0H,0B0H,30H,30H,30H,30H,30H,30H,30H,30H,30H
            DB 30H,44H,0CCH,00H,00H,00H,00H,00H,00H,0CCH,88H,44H,0CCH,00H,00H,00H
            DB 00H,00H,00H,0CCH,88H,20H,00H,15H,15H,00H,00H,00H,2AH,00H,10H,0B0H
            DB 00H,00H,00H,00H,00H,00H,00H,00H,30H,0F0H,0B0H,30H,70H,0F4H,0F8H,30H
            DB 30H,70H,0B0H,00H,00H,50H,0B0H,30H,30H,0F0H,0A0H,00H,00H,00H,00H,10H
            DB 0A0H,00H,00H,0F0H,20H,00H,00H,00H,00H,00H,20H,20H,10H,10H,00H,00H
            DB 00H,00H,00H,00H,20H,20H,10H,10H,00H,00H,00H,00H,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,00H,00H,15H,00H,2AH,2AH,15H,00H,00H,00H,2AH
            DB 00H,2AH,3FH,15H,15H,2AH,2AH,00H,15H,3FH,3FH,3FH,2AH,00H,00H,00H
            DB 15H,3FH,3FH,3FH,3FH,3FH,3FH,50H,0F0H,0F0H,0F0H,0A0H,3FH,3FH,3FH,3FH
            DB 3FH,2AH,03H,03H,0F0H,03H,03H,15H,3FH,3FH,7FH,0F0H,0F0H,0F0H,0F0H,0F0H
            DB 0F0H,0F0H,0F0H,0F0H,35H,7FH,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,35H
            DB 7FH,30H,30H,30H,30H,30H,30H,30H,30H,30H,35H,7AH,35H,2AH,03H,03H
            DB 0F0H,03H,03H,15H,7AH,35H,7AH,70H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,50H
            DB 35H,7FH,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,0F0H,35H,7FH,0F5H,0FAH,0F0H
            DB 0F0H,0F0H,0F0H,0F0H,0F5H,0F0H,35H,7FH,0F0H,0F0H,0F0H,0F5H,0FFH,0FAH,0F0H,0F0H
            DB 0F0H,35H,7FH,0F0H,0F0H,0F0H,0F5H,00H,0FAH,0F0H,0F0H,0F0H,35H,3AH,30H,30H
            DB 30H,30H,30H,30H,30H,30H,30H,35H,2AH,0CCH,88H,00H,00H,00H,00H,00H
            DB 44H,0CCH,15H,2AH,0CCH,88H,00H,00H,00H,00H,00H,44H,0CCH,15H,3AH,00H
            DB 00H,2AH,2AH,00H,00H,15H,00H,00H,35H,7AH,20H,00H,00H,00H,00H,00H
            DB 00H,00H,10H,35H,7AH,0F0H,30H,30H,0F0H,0FCH,0B0H,30H,30H,0F0H,35H,2AH
            DB 00H,00H,0F0H,30H,30H,70H,0F0H,00H,00H,15H,2AH,00H,00H,70H,00H,00H
            DB 50H,0B0H,00H,00H,15H,2AH,00H,00H,10H,10H,00H,20H,20H,00H,00H,15H
            DB 2AH,00H,00H,10H,10H,00H,20H,20H,00H,00H,15H,2AH,00H,00H,00H,00H
            DB 00H,00H,00H,00H,00H,15H,2AH,00H,00H,2AH,15H,15H,00H,2AH,00H,00H
            DB 15H,3FH,00H,15H,15H,2AH,2AH,3FH,15H,00H,00H,3FH
; A zene hangszereinek makrói (tools/zene.js): (hullámlap, érték) képenként; 0, n: vissza n bájttal.
M_K:        DB 97H,0BEH,97H,78H,97H,4CH,98H,32H,0DH,00H,00H,03H
M_S:        DB 97H,96H,93H,0C8H,94H,96H,95H,6EH,96H,5AH,0DH,00H,00H,03H
M_T:        DB 94H,0FFH,96H,0F0H,0DH,00H,00H,03H
M_BASSZ:    DB 0EH,0CH,0EH,00H,0FH,00H,10H,00H,11H,00H,12H,00H,00H,03H
M_DALLAM:   DB 02H,0CH,02H,00H,02H,00H,03H,00H,03H,00H,04H,00H,04H,00H,04H,00H
            DB 05H,00H,05H,00H,45H,00H,45H,00H,45H,00H,00H,0BH
M_ARP:      DB 08H,00H,08H,00H,09H,00H,0AH,00H,0CH,00H,00H,03H
M_CSEND:    DB 01H,00H,00H,03H
            DS 4700H-$

; =============================================================================
;  SOUND – a hang egy tv képnyi lépése
;  Egyetlen hangcsatorna van, ezért képenként egy hang szól, ebben a sorrendben:
;  futó effekt (ütközés, új kör, előzés, oldalérintés), rázókő, motor.
;  A rajt és a cél hangját (5–7.) az FXSET indítja. A többit nem kell kérni: a helyezés és a kör változását itt veszi
;  észre a program. Csak a ZCHECK és a CRASH jelez az FXREQ-ben.
;  Az M billentyű lenyomása ki- vagy bekapcsolja a hangot (7. sor, B7).
;  Hangmagasság: f = 195312,5 / (4096 - PITCH) Hz. Ellenőrzött (könyv, képről):
;  tvc-sound.md 4., 5.; tvc-keyboard.md 4.1.
;  Változik: AF, BC, DE, HL.
; =============================================================================
SOUND:      CALL HK_ESC           ; némítás: H; megszakítás: ESC
            JR SN_EV
; --- FITS: elfér-e az IX autó az A alsó című, közelebbi autó fölött vagy
;     mellett? Ha csak az alja lóg bele, az O_NR rövidül (OP_CLIP).
;     Ki: carry = 1, ha kirajzolható. Változik: AF, HL.
FITS:       LD L,A
            SET 4,L               ; + O_NT
            LD H,HIGH CARS
            LD A,(IX+O_NT)
            ADD A,(IX+O_NR)
            DEC A                 ; az utolsó sora
            CP (HL)
            RET C
            INC L
            LD A,(HL)
            OR A
            SCF
            RET Z                 ; a közelebbi nincs kirajzolva
            INC L                 ; O_NX
            JP OP_CLIP
; --- C = az e képen kért legfontosabb effekt: 1 oldalérintés, 2 előzés,
;     3 új kör, 4 ütközés, 0 = semmi.
SN_EV:      LD HL,FXREQ
            LD C,(HL)
            LD (HL),0
            INC L                 ; RANKO
            LD A,(NAHEAD)         ; a lekörző autók elhaladása is számít
            CP (HL)
            JR Z,SN_LAP
            LD (HL),A
            CALL PASSV
            JR C,SN_LAP           ; lassú előzés: nincs külön hang
            LD A,C
            CP 2
            JR NC,SN_LAP
            LD C,2                ; gyorsan haladtunk el egymás mellett
SN_LAP:     INC L                 ; LAPO
            LD A,(LAP)
            CP (HL)
            JR Z,SN_PRI
            LD (HL),A
            LD A,C
            CP 3
            JR NC,SN_PRI
            LD C,3
; --- Az új effekt csak a nála kisebb sorszámút szakítja félbe.
SN_PRI:     INC L                 ; FXPRI
            LD A,C
            CP 5
            JR C,SN_CL
            LD A,4                ; ütközés és oldalérintés együtt
SN_CL:      CP (HL)
            JR Z,SN_PLAY
            JR C,SN_PLAY
            LD (HL),A
            LD E,A
            LD D,HIGH FXTAB
            LD A,(DE)             ; az effekt első lépése
            INC L                 ; FXP
            LD (HL),A
; --- Futó effekt: képenként egy szó. DE = hangerő (B15–B12) és PITCH.
SN_PLAY:    LD HL,FXPRI
            LD A,(HL)
            OR A
            JR Z,SN_KERB
            INC L
            LD E,(HL)
            LD D,HIGH FXTAB
            LD A,(DE)
            LD C,A
            INC E
            LD A,(DE)
            INC E
            CALL SN_ADV           ; DE = a lépés, és az FXP továbblép
            OR A
            JR NZ,SN_OUT
            DEC L                 ; 0 felső bájt: vége
            LD (HL),A
; --- Rázókő: két mély hang képenként váltva, amíg az autó hozzáér.
SN_KERB:    LD A,(KERBT)
            CP 24
            JR C,SN_ENG
            LD A,(HPH)            ; képenként eggyel nő
            AND 1
            ADD A,A
            ADD A,LOW FXKERB
            LD L,A
            LD H,HIGH FXTAB
            JR SN_LD
; --- Motor. Ha a sebesség csökken vagy nulla, halkabb. Az ENGV csak 4 egység
;     csökkenés után követi a sebességet, így állandó tempónál a hang nem
;     ugrál két fokozat között. A hangmagasságot az ENGFX finomítja: fordulat,
;     remegés és a váltások hangja.
SN_ENG:     LD HL,(SPD)
            LD DE,(ENGOLD)
            LD (ENGOLD),HL
            LD B,H
            LD C,0B0H             ; hangerő gázzal: 11
            OR A
            SBC HL,DE
            JR C,SN_COAST
            LD A,B
            OR A
            JR NZ,SN_HYS
SN_COAST:   LD C,70H              ; gáz nélkül és alapjáraton: 7
SN_HYS:     CALL SN_GAZ           ; HL = ENGV; gáz nélkül pöfög, vagy csúszik
            LD A,B
            CP (HL)
            JR NC,SN_SET
            ADD A,4
            CP (HL)
            JR NC,SN_KEEP
SN_SET:     LD (HL),B
SN_KEEP:    LD A,(HL)
            AND 0FEH              ; 2 egységenként egy szó
            LD L,A
            LD H,HIGH ENGT
            JP ENGFX              ; fordulat, remegés, váltás, majd SN_OUT
            DS 47C0H-$
SN_LD:      LD E,(HL)
            INC L
            LD D,(HL)
; --- Kiírás. A két közös port idegen bitjei a tükörképükből jönnek.
SN_OUT:     LD A,(MUTE)
            OR A
            JR Z,SN_ON
            LD A,D
            AND 0FH               ; némítva: 0 hangerő
            LD D,A
SN_ON:      LD A,E
            OUT (PORT_PITCH),A
            LD A,(M_PORT05)
            AND 0C0H              ; magnómotorok
            OR 10H                ; hang be, hang-IT tiltva
            LD L,A
            LD A,D
            AND 0FH
            OR L
            OUT (PORT_SND),A
            LD A,D
            AND 0F0H
            RRCA
            RRCA                  ; hangerő a B5–B2 bitekre
            OR 02H                ; GRAPHICS 16 marad
            LD L,A
            LD A,(M_PORT06)
            AND 0C0H
            OR L
            OUT (PORT_MODE),A
            RET
; ---------------------------------------------------------------------------
;  CRASH – ütközés: hang kérése, majd a REJECT. Be: IX = ellenfél.
; ---------------------------------------------------------------------------
CRASH:      LD HL,FXREQ
            LD (HL),4
            JP SZ_CR              ; szikra, majd a REJECT
; --- SKT: a csúszó gumi hangjának képenkénti ingadozása (SN_GAZ).
SKT:        DB 0,32,8,40,16,36,4,28
            DS 4807H-$
; ---------------------------------------------------------------------------
;  LNROWS – az LNPNT sorciklusa. Be: D = első sor, LNBOT = az utolsó + 1.
;  Egy sor aszfaltja a bal csík utáni bájttól RD bájt; a csík 3, 4 vagy 5
;  bájtos (0–10., 11–76., 77–87. sor). Változik: AF, BC, DE, HL, IX.
; ---------------------------------------------------------------------------
LNROWS:     CALL LN_SOR           ; HL = KCUR + D
            LD A,(HL)
            RRCA
            RRCA
            AND 3FH               ; a bal csík kezdő bájtja
            LD B,3
            LD C,A
            LD A,D
            CP 11
            JR C,LR_N
            INC B
            CP 77
            JR C,LR_N
            INC B
LR_N:       LD A,C
            ADD A,B
            LD H,HIGH ROWLO
            LD E,(HL)             ; E = a sorcím alsó bájtja
            ADD A,E
            LD B,A                ; B = az aszfalt első bájtja
            INC H                 ; ROWHI
            LD C,(HL)
            INC H
            INC H                 ; RD
            LD A,(HL)
            ADD A,B
            LD H,C
            LD C,A                ; C = az utolsó + 1
            LD IX,LNBOX
            CALL LNSUB
            INC D
            LD A,(LNBOT)
            CP D
            JR NZ,LNROWS
            RET
; ---------------------------------------------------------------------------
;  LNSUB – a D. sor B-től C-ig tartó szakasza az IX-től felsorolt téglalapok
;  nélkül. Ha egy téglalap beleesik, a tőle balra lévő rész önmagát hívva, a
;  maradék listával készül el, és a ciklus a jobb oldali résszel folytatódik.
;  Be: H = a videocím felső bájtja, B, C, E = alsó bájtok. Marad: D, E, H.
; ---------------------------------------------------------------------------
LNSUB:      LD A,D
            CP (IX+0)
            JR C,LS_END           ; lejjebb van, vagy a lista vége
            CP (IX+1)
            JR NC,LS_N
            LD A,(IX+3)
            ADD A,E
            CP B
            JR C,LS_N             ; a szakasztól balra van
            LD A,(IX+2)
            ADD A,E
            CP C
            JR NC,LS_N            ; a szakasztól jobbra van
            PUSH BC
            PUSH IX
            LD C,A
            CALL LS_N
            POP IX
            POP BC
            LD A,(IX+3)
            ADD A,E
            LD B,A
LS_N:       INC IX
            INC IX
            INC IX
            INC IX
            JR LNSUB
LS_END:     LD A,(IX+0)
            INC A
            JR NZ,LS_N
; --- Kitöltés veremírással, hátulról előre: két bájt 11 órajel. Az első bájt
;     külön íródik, így páratlan hossznál is teljes. Közben tiltott a
;     megszakítás, mert az a verem miatt a képernyőre írna.
LNSEG:      LD A,C
            SUB B
            RET Z
            RET C                 ; a téglalap kilóg: nincs mit festeni
            PUSH DE
            LD DE,(LNCOL)         ; E a páros, D a páratlan oszlopok színe
            BIT 0,C
            JR Z,LG_P
            LD DE,(LNCOL+1)       ; páratlan végnél fordítva, mert a PUSH a végétől halad
LG_P:       LD L,B
            LD (HL),D             ; páratlan hossznál ez marad, párosnál felülíródik
            SRL A                 ; bájtpárok
            LD L,C
            LD C,H
            DI
            LD (LNSP),SP
            LD SP,HL
            LD L,A
            LD A,LOW LG_END
            SUB L
            LD L,A
            LD H,HIGH LG_END
            JP (HL)               ; ennyi PUSH marad hátra
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
            PUSH DE
LG_END:     LD SP,(LNSP)
            EI
            LD H,C
            POP DE
            RET
; ---------------------------------------------------------------------------
;  (Az ST_GRID helye: kod7, a RAJTHE után.)
; ---------------------------------------------------------------------------
            DS 48C9H-$
; ---------------------------------------------------------------------------
;  MKEY – az M (Mute) billentyű (7. sor, B7) lenyomása ki- vagy bekapcsolja a hangot
;  Verseny közben a SOUND, zene alatt a WAITFR hívja. Változik: AF, HL.
;  Ellenőrzött (könyv, képről): tvc-keyboard.md 4.1.
; ---------------------------------------------------------------------------
MKEY:       LD A,(M_PORT03)
            AND 0F0H              ; az IOMEM bitek megmaradnak
            OR 07H                ; 7. sor
            OUT (PORT_ROW),A
            LD HL,KEYO            ; közben beáll az oszlop
            IN A,(PORT_KEY)
            CPL                   ; 1 = lenyomva
            AND 80H               ; M
            CP (HL)
            RET Z                 ; nem változott
            LD (HL),A
            OR A
            RET Z                 ; most engedték el
            INC L                 ; MUTE
            LD A,(HL)
            CPL
            LD (HL),A
            RET
; --- Egy álló kép a következő tv képhez igazítva, zenével és a térkép pöttyeivel.
            DS 48EAH-$
WSTATM:     CALL WAITFR
            JP STATMAP
; --- A választótábla, majd a menü zenéje; az utolsó idő kiírása, majd az
;     eredménytáblák zenéje.
SELIN:      CALL PNLSEL
            XOR A
            JP MUSGO
RESMUS:     CALL PTIME
            LD A,1
            JP MUSGO
            DS 4900H-$
; =============================================================================
;  HANGTÁBLÁK
; =============================================================================
; ENGT: a motorhang PITCH értéke a sebesség 2 egységenként. Hat fokozat: a hang
; mindegyikben a sebességgel arányosan emelkedik, váltáskor visszaesik. Erre jön az ENGFX
; fordulat-emelése és remegése.
ENGT:       DW 001BH,001BH,001BH,0111H,02AEH,03FAH,050BH,05F0H
            DW 06B2H,0759H,07EAH,0869H,08DAH,093EH,0998H,09E9H
            DW 0A32H,0A75H,0AB2H,069DH,0715H,0782H,07E5H,083FH
            DW 0892H,08DEH,0924H,0965H,09A1H,09DAH,0A0EH,0A3FH
            DW 0A6DH,0A98H,0AC1H,0AE8H,08C2H,08F4H,0923H,0950H
            DW 097BH,09A4H,09CBH,09F0H,0A13H,0A35H,0A55H,0A74H
            DW 0A91H,0AAEH,0AC9H,0AE3H,0AFCH,0B15H,09A2H,09C0H
            DW 09DCH,09F8H,0A13H,0A2CH,0A45H,0A5DH,0A74H,0A8BH
            DW 0AA1H,0AB6H,0ACAH,0ADEH,0AF2H,0B04H,0B17H,0B28H
            DW 0B3AH,0A27H,0A3BH,0A4FH,0A62H,0A75H,0A87H,0A99H
            DW 0AAAH,0ABBH,0ACBH,0ADBH,0AEBH,0AFAH,0B09H,0B18H
            DW 0B26H,0B34H,0B42H,0B4FH,0B5CH,0B69H,0A91H,0AA0H
            DW 0AAEH,0ABCH,0ACAH,0AD7H,0AE4H,0AF1H,0AFEH,0B0BH
            DW 0B17H,0B23H,0B2FH,0B3AH,0B45H,0B50H,0B5BH,0B66H
            DW 0B71H,0B7BH,0B85H,0B8FH,0B99H,0BA2H,0BACH,0BB5H
            DW 0BBEH
            DS 4A00H-$
; FXTAB: az 1–7. effekt kezdete ezen a lapon. Egy lépés egy tv kép, az előzésé kettő:
; B15–B12 hangerő, B11–B0 PITCH; 0 felső bájt = vége.
FXTAB:      DB 00H,0CH,18H,3EH,58H,7AH,0BAH,0CCH
FXKERB:     DW 0E01BH,0E5F6H   ; a rázókő két váltakozó hangja
; Oldalérintés, előzés (süvítés), új kör, ütközés, céldallam, lámpák.
FXDAT:      DW 0A51AH,0AA22H,0A3B2H,9910H,8221H,0000H,6BA4H,0BC1CH
            DW 0CC2FH,0CC07H,0CBD5H,0BB59H,0AAC6H,9A83H,89FEH,89BFH
            DW 795EH,6930H,58F0H,48BCH,48AAH,3885H,2885H,185FH
            DW 0000H,0CF22H,0CF22H,0BF22H,9F22H,0F22H,0F22H,0CF5AH
            DW 0CF5AH,0CF5AH,0BF5AH,9F5AH,6F5AH,0000H,0FE2FH,0F786H
            DW 0FD8AH,0F51AH,0ECD2H,0E3B2H,0DBFCH,0C221H,0BAEAH,0A677H
            DW 99A4H,8154H,77F8H,6349H,45D4H,30BEH,0000H,0CE8BH
            DW 0CE8BH,0BE8BH,9E8BH,6E8BH,0CED8H,0CED8H,0BED8H,9ED8H
            DW 6ED8H,0CF07H,0CF07H,0BF07H,9F07H,6F07H,0DF45H,0DF45H
            DW 0DF45H,0DF45H,0CF45H,0CF45H,0BF45H,0BF45H,0AF45H,9F45H
            DW 8F45H,7F45H,6F45H,5F45H,4F45H,3F45H,0000H,0CE44H
            DW 0CE44H,0CE44H,0CE44H,0CE44H,0BE44H,9E44H,5E44H,0000H
            DW 0DF22H,0DF22H,0DF22H,0DF22H,0DF22H,0DF22H,0DF22H,0CF22H
            DW 0BF22H,0AF22H,8F22H,6F22H,3F22H,0000H
            DS 4B00H-$

; =============================================================================
;  NEWRACE, SCENE – a verseny menete
;  Választás (MODE, pálya, körszám, nehézség, QUALI) -> [időmérő kör ->] START GRID -> rajtlámpa -> MAIN -> eredmény -> választás.
;  A változók induló értéke egyszer félrekerül a VARSAV-ba; minden új verseny
;  ebből áll vissza, így nem marad semmi az előzőből. Csak a némítás, valamint
;  a TRKNO és a LAPS (a 2CH lapon) él tovább.
; =============================================================================
NEWRACE:    CALL NR_INI           ; az 5. rajthely, majd SCENE
            CALL SELIN            ; a tábla és a menü zenéje
            JP SEL
            DS 4B0BH-$
; --- SCENE: a változók alaphelyzetbe, és az induló kép. Az első
;     rajzolólista is elkészül. Változik: minden, kivéve IY.
SCENE:      LD A,(MUTE)
            LD (VARSAV+0DFH),A
            LD HL,VARSAV
            LD DE,SPD
            LD BC,256
            LDIR
            CALL CARRST           ; az ellenfelek alaphelyzetbe, a zene véget ér
            LD HL,KT_MID          ; az út egyenes
            LD DE,KCUR
            LD BC,ROADLINES
            LDIR
            LD HL,OLD             ; minden pályasor újrarajzolandó
            LD BC,ROADLINES
            LD A,0FFH
            CALL FILL
            CALL SETTRK
            CALL DRAWSCENE
            JP SCAN               ; az első rajzolólista
            DS 4B41H-$
; --- Választás: fel/le a sor, balra/jobbra az értéke, tűz vagy szóköz
;     az indítás.
SEL:        CALL CSILLAG          ; új kép, csillogó cím; áll a kép: a tábla az útra is rálóg
            NOP                   ; (kitöltés)
            CALL MENUKEY
            JR Z,SEL
            BIT 3,A
            JR NZ,LIGHTS
            CALL SELCHG
            CALL BG_MENU          ; az értékek; új pályánál az ég és a táj is
            JR SEL
; --- Rajtlámpa: 1, 2 és 3 mp múlva gyullad ki egy-egy vörös lámpa mély
;     sípszóval, a 4. mp végén mind zöld lesz, magas sípszóval. Eddig a gáz
;     hatástalan; az ellenfelek is ekkor indulnak (GO).
LIGHTS:     CALL B_RAJT           ; bajnokság indul? időmérő kör vagy START GRID, majd az LSTART
LT_START:   LD A,200              ; 4 mp tv képekben
            LD (CNT),A
LT_LOOP:    HALT
            CALL STATMAP
            CALL SOUND
            LD HL,CNT
            DEC (HL)
            JR Z,LT_GO
            LD A,(HL)
            LD C,0                ; a lámpa sorszáma
            CP 150
            JR Z,LT_ON
            INC C
            CP 100
            JR Z,LT_ON
            INC C
            CP 50
            JR NZ,LT_LOOP
LT_ON:      LD A,C_RED
            CALL LAMP
            LD A,6
            CALL FXSET
            JR LT_LOOP
LT_GO:      LD C,0
LT_G2:      LD A,C_LGREEN
            CALL LAMP
            INC C
            LD A,C
            CP 3
            JR NZ,LT_G2
            LD A,7
            CALL FXSET
            LD HL,GO
            LD (HL),1
            LD HL,RSTATE
            LD (HL),1
            LD A,60               ; a zöld lámpa 0,8 mp múlva tűnik el
            LD (PANT),A
            JP MAIN
; ---------------------------------------------------------------------------
;  STATIC – egy kép a MAIN-en kívül: a játékos áll, minden más él
; ---------------------------------------------------------------------------
STATIC:     CALL DRAWHILL
            CALL DRAWROAD
            CALL OPPDRAW
            CALL DRAWCL
            CALL OPPS3
            CALL SCAN
            JP STHUD
; ---------------------------------------------------------------------------
;  SETTRK – a TRKNO (0–4) pálya első szakaszának beállítása
;  Változik: AF, DE, HL.
; ---------------------------------------------------------------------------
SETTRK:     LD A,(TRKNO)
            ADD A,A
            ADD A,LOW TRKTAB
            LD L,A
            LD H,HIGH TRKTAB
            LD E,(HL)
            INC L
            LD D,(HL)
            EX DE,HL
            LD (TRKBASE),HL       ; ide tér vissza a kör végén
            LD A,(HL)
            LD (TRKREM),A
            INC HL
            LD A,(HL)
            LD (CTARG),A
            INC HL
            JP ST_GRID
            DS 4BDFH-$
; ---------------------------------------------------------------------------
;  SELCHG – a választás módosítása: fel/le a kijelölt sor, balra/jobbra az
;  értéke, mindkettő körbeér. Be: A = az újonnan lenyomott irányok.
;  Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
SELCHG:     LD C,A
            LD HL,SELROW
            BIT 1,C
            JR Z,SG_DN
            DEC (HL)              ; fel
            JP P,SG_DN
            LD (HL),4             ; körbeér
SG_DN:      BIT 2,C
            JR Z,SG_V
            INC (HL)              ; le
            LD A,(HL)
            CP 5
            JR C,SG_V
            LD (HL),0
SG_V:       JP SG_BAJ             ; A = 3 * sor; a TRACK kimaradhat
SG_T:       ADD A,LOW SELTAB       ; a sor három bájtja a SELTAB-ban
            LD L,A
            LD H,HIGH SELTAB
            LD E,(HL)             ; az érték alsó címe
            INC L
            LD B,(HL)             ; legkisebb érték
            INC L
            LD L,(HL)             ; legnagyobb + 1
            JP SG_2
            DS 4C0FH-$
; ---------------------------------------------------------------------------
;  KEYS – a botkormányok és a W, A, S, D gombok állása. Ki: C, 1 = aktív: B1 fel, B2 le, B3 tűz,
;  B5 jobbra, B6 balra. A 8. sor a beépített, a 9. a másik külső botkormány.
;  Célba érés után (RSTATE = 2) a program vezet, lásd AUTOP.
;  Változik: AF, B.
; ---------------------------------------------------------------------------
KEYS:       LD A,(M_PORT03)
            AND 0F0H              ; az IOMEM bitek megmaradnak
            OR 08H                ; 8. sor
            OUT (PORT_ROW),A
            LD B,A
            NOP                   ; beállási idő
            IN A,(PORT_KEY)
            LD C,A
            LD A,B
            INC A                 ; 9. sor
            OUT (PORT_ROW),A
            NOP
            NOP
            IN A,(PORT_KEY)
            JP KBD                ; a billentyűk, és kilépés
            DS 4C43H-$
; ---------------------------------------------------------------------------
;  MENUKEY – az újonnan lenyomott irányok és a tűz; a szóköz (7. sor, B5) is
;  tűznek számít. Ki: A a KEYS bitjeivel, Z = nincs új. Változik: BC, HL.
;  Ellenőrzött (könyv, képről): tvc-keyboard.md 4.1.
; ---------------------------------------------------------------------------
MENUKEY:    CALL KEYS
            LD A,(M_PORT03)
            AND 0F0H
            OR 07H                ; 7. sor
            OUT (PORT_ROW),A
            NOP
            NOP
            IN A,(PORT_KEY)
            AND 20H
            JR NZ,MK_1
            SET 3,C
MK_1:       LD A,C
            AND 6EH               ; csak a használt bitek
            LD HL,KEYP
            LD C,(HL)
            LD (HL),A
            CPL                   ; most igen, az előbb nem:
            OR C                  ; A AND NOT C
            CPL
            OR A
            RET
; ---------------------------------------------------------------------------
;  FXSET – az A. hangeffekt azonnali indítása. Változik: AF, HL.
; ---------------------------------------------------------------------------
FXSET:      LD (FXPRI),A
            LD L,A
            LD H,HIGH FXTAB
            LD A,(HL)
            LD (FXP),A
            RET
; --- SILENT: 0 hangerő. Változik: AF.
SILENT:     LD A,(M_PORT06)
            AND 0C0H
            OR 02H                ; GRAPHICS 16 marad
            OUT (PORT_MODE),A
            RET
; ---------------------------------------------------------------------------
;  LAMP – a C. rajtlámpa (0–2) kifestése az A színnel: 8 x 14 képpont.
;  Változik: AF, DE, HL.
; ---------------------------------------------------------------------------
LAMP:       LD B,A
            LD A,C
            ADD A,A
            ADD A,A
            ADD A,A
            SUB C                 ; 7 bájtonként egy lámpa
            ADD A,LOW LAMP1
            LD L,A
            LD H,HIGH LAMP1
            LD A,B
            PUSH BC
            LD DE,0E04H           ; 14 sor, 4 bájt
            CALL BOX
            POP BC
            RET
; --- BOX: téglalap. Be: HL = bal felső videocím, D = sorok, E = bájtok,
;     A = szín. Változik: BC, D, HL.
BOX:        PUSH HL
            LD B,E
BX_1:       LD (HL),A
            INC HL
            DJNZ BX_1
            POP HL
            LD BC,64
            ADD HL,BC
            DEC D
            JR NZ,BOX
            RET
; ---------------------------------------------------------------------------
;  TEXTS – feliratok kiírása táblából: videocím (2 bájt), szín, jelkódok, 0FFH;
;  a végén két 0 bájt. Be: HL. Változik: AF, BC, DE, HL; HCOL = fehér.
; ---------------------------------------------------------------------------
TEXTS:      LD E,(HL)
            INC HL
            LD D,(HL)
            INC HL
            LD A,D
            OR A
            JR Z,TX_END
            LD A,(HL)
            LD (HCOL),A
            INC HL
            CALL PRINT
            JR TEXTS
TX_END:     LD A,0FFH
            LD (HCOL),A
            RET
LABELS:     LD HL,TX_HUD          ; a kijelző álló feliratai
            JR TEXTS
; =============================================================================
;  CÍMKÉP – a program indulásakor egyszer megjelenő kép (art/fokep.bmp)
;  CK_BE: a START hívja a grafikus mód beállítása előtt, letiltott megszakítással: a képet
;  az U2 lapról az U3-ra bontja ki (C000H–F5BFH, itt még nincs semmi), és feketére törli a
;  videomemóriát. Ki: A = az M_PORT06 értéke (a START ezzel folytatja). Változik: AF, BC, DE, HL.
; =============================================================================
CK_BE:      LD HL,(FOKEPC)       ; a tömörített kép címe az U2 lapon
            LD DE,FOKBUF
            CALL UNPACK           ; utána újra a videomemória látszik
            LD HL,VIDEO
            LD DE,VIDEO+1
            LD BC,3BFFH           ; a 240 látható sor
            LD (HL),L             ; L = 0: fekete
            LDIR
            LD A,(M_PORT06)
            RET
; --- CK_KI: a SETUP helyett hívja a START, már GRAPHICS 16 módban: a kép a képernyőre,
;     középre (215 sor, a 12. tv sortól). A SETUP ezután felülírja az U3-at a táblákkal,
;     közben a kép már látszik. Változik: minden regiszter.
CK_KI:      LD HL,FOKBUF
            LD DE,8300H           ; 12. tv sor
            LD BC,13760           ; 215 sor x 64 bájt
            LDIR
            JP SETUP
; --- FOCIM: a RACE0 vége: a címkép alatt szól a menü zenéje, és bármelyik gomb (az M kivételével,
;     az némít) vagy a botkormány továbblép a választótáblára. Előbb elengedett gombokra
;     vár, hogy az indítás még lenyomott billentyűje ne számítson. A végén a NEWRACE lépései;
;     a ZFOLY miatt a zene ott folytatódik, ahol a címképnél tartott.
FOCIM:      XOR A                 ; a menü zenéje
            CALL MUSGO
FC_1:       CALL FC_GOMB
            JR NZ,FC_1
FC_2:       CALL FC_GOMB
            JR Z,FC_2
            CALL ZFOLY            ; a menü képe, a zene folytatódik
            LD A,0FFH             ; a még lenyomott gomb a menüben ne számítson újnak
            LD (KEYP),A
            JP SEL
            DS 4CFFH-$
; --- FC_GOMB: egy képet vár, majd végignézi a tíz billentyűsort. Ki: Z = semmi sincs lenyomva.
;     A 7–9. sorban a B7 kimarad: a 7.-ben ez az M, a másik kettőben nincs bekötve.
;     Ellenőrzött (könyv, képről): tvc-keyboard.md. Változik: AF, BC, DE, HL.
FC_GOMB:    CALL WAITFR           ; a némítást is figyeli
            LD BC,0A00H           ; B = sor + 1, C = az összegyűjtött bitek
FC_3:       LD A,(M_PORT03)
            AND 0F0H              ; az IOMEM bitek megmaradnak
            ADD A,B
            DEC A
            OUT (PORT_ROW),A
            LD A,B
            CP 8                  ; C = 1: 0–6. sor; közben beáll az oszlop
            IN A,(PORT_KEY)
            CPL                   ; 1 = lenyomva; a C jelzőbit marad
            JR C,FC_4
            RES 7,A
FC_4:       OR C
            LD C,A
            DJNZ FC_3
            RET
            DS 4D1FH-$

; =============================================================================
;  CLOCK – versenyóra; a MAIN a HUD helyett ezt hívja
;  Számolja a kör és a verseny idejét (tv képekben), figyeli az új kört és a
;  célba érést, és képenként legfeljebb egy jegyet ír ki. Az óra jegyei 0,1
;  mp-enként lépnek; az átvitel a következő képre marad, így egy képre egy jegy
;  jut. Ha az órának nincs dolga, az utolsó köridő, végül a HUD következik.
;  Célba érés után az óra áll, és amikor az autó is megállt, jön a RESULT. A
;  verseny akkor is véget ér, ha mind a hét ellenfél célba ért, és a játékos legalább 5 mp-ig áll (CK_DNF).
;  Változik: AF, BC, DE, HL.
; =============================================================================
CK_FIN:     LD HL,(SPD)
            LD A,H
            OR L
            JR NZ,CK_2
            POP HL                ; a MAIN visszatérési címe nem kell
            JP RES_Q              ; időmérő kör vagy verseny eredménye
CLOCK:      LD A,(RSTATE)
            CP 2
            JR Z,CK_FIN
            CALL CK_DNF           ; HL = LAPT, ha még tart a verseny
            INC HL
            LD (LAPT),HL
            LD HL,(RACET)
            INC HL
            LD (RACET),HL
            LD HL,PANT
            LD A,(HL)
            OR A
            CALL NZ,WIPE
            LD HL,LAPC
            LD A,(LAP)
            CP (HL)
            CALL NZ,NEWLAP
            LD HL,TKDIV
            DEC (HL)
            JR NZ,CK_2
            LD (HL),5             ; 5 tv kép = 0,1 mp
            INC L                 ; TDIG
            LD (HL),0             ; a tizedmásodperc jegye lép
CK_2:       LD A,(TDIG)
            CP 4
            JR NC,CK_LAP          ; 0FFH: az óra kész
            LD C,A
            ADD A,LOW TIMD
            LD L,A
            LD H,HIGH TIMD
            LD A,C
            LD B,10
            CP 2
            JR NZ,CK_3
            LD B,6                ; tíz másodpercek
CK_3:       INC (HL)
            LD A,(HL)
            CP B
            LD A,0FFH             ; nincs átvitel
            JR C,CK_4
            LD (HL),0
            LD A,C
            INC A                 ; a következő képen a nagyobb jegy
CK_4:       LD (TDIG),A
            LD B,(HL)
            LD A,C
            ADD A,LOW TADR
CK_5:       LD L,A
            LD H,HIGH TADR
            LD E,(HL)
            LD D,83H              ; a kijelző 2. sora
            LD A,B
            CALL DIGOUT
CK_6:       LD HL,HPH             ; a HUD kimaradt, a képszámláló nem
            LD A,(HL)
            INC A
            AND 7
            LD (HL),A
            RET
; --- Az utolsó köridő: LPEND = 6 átszámítás, 5–1 egy-egy jegy.
CK_LAP:     LD HL,LPEND
            LD A,(HL)
            OR A
            JP Z,HUD
            DEC (HL)
            CP 6
            JR Z,CK_CNV
            LD C,A
            LD A,5
            SUB C
            LD C,A
            ADD A,LOW LDIG
            LD L,A
            LD B,(HL)
            LD A,C
            ADD A,LOW LADR
            JR CK_5
CK_CNV:     LD HL,(LASTT)
            LD DE,LDIG
            CALL TCONV
            JR CK_6
; ---------------------------------------------------------------------------
;  NEWLAP – új kör kezdődött: köridő, legjobb kör, célba érés
;  Be: A = LAP, HL = LAPC. Változik: AF, DE, HL.
; ---------------------------------------------------------------------------
NEWLAP:     LD (HL),A
            LD HL,(LAPT)
            LD (LASTT),HL
            EX DE,HL
            LD HL,0
            LD (LAPT),HL
            LD HL,(BEST)
            OR A
            SBC HL,DE
            JR C,NL_1
            LD (BEST),DE
NL_1:       CALL EG_KOR           ; a köridő kiírása és a villogó feliratok
            NOP                   ; (kitöltés)
            NOP
            LD A,(LAPS)
            LD HL,LAP
            CP (HL)
            RET NC                ; van még hátra kör
            LD A,2                ; cél: innen a program vezet
            LD (RSTATE),A
            LD A,(RANK)
            LD (FINR),A
            LD A,5                ; céldallam
            JP FINPK
; ---------------------------------------------------------------------------
;  HU_LAP – a HUD 7. lépése: a kör és a helyezés jegye. Célba érés után a
;  befutáskori érték marad. Változik: AF, BC.
; ---------------------------------------------------------------------------
HU_LAP:     LD A,(LAP)
            LD C,A
            LD A,(RANK)
            LD B,A
            LD A,(RSTATE)
            CP 2
            JR C,HL_1
            DEC C                 ; a LAP már eggyel több
            CALL HL_LAP
            LD B,A
HL_1:       CALL HU_Q             ; időmérő körben nincs helyezés
            NOP                   ; (kitöltés)
            LD A,C
            LD (HBUF+4),A
            RET
; ---------------------------------------------------------------------------
;  WIPE – a rajtlámpa eltüntetése: az utolsó 36 képen soronként, alulról. Az ég
;  takart része az U2 lapon lévő SKYBUF-ból kerül vissza (EGVIS).
;  Be: A = PANT, HL = a címe. Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
WIPE:       DEC A
            LD (HL),A
            CP 36
            RET NC
            LD L,A
            LD H,0
            ADD HL,HL             ; * 64
            ADD HL,HL
            ADD HL,HL
            ADD HL,HL
            ADD HL,HL
            ADD HL,HL
            LD DE,LAMPBOX
            ADD HL,DE
            JP EGVIS
            DS 4E2BH-$
; ---------------------------------------------------------------------------
;  TCONV – idő átszámítása jegyekre. Be: HL = tv képek (1/50 mp), DE = cél.
;  Ki: perc, tíz másodperc, másodperc, tized, század. Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
TCONV:      LD BC,3000
            CALL DIVD
            LD BC,500
            CALL DIVD
            LD BC,50
            CALL DIVD
            ADD HL,HL             ; a maradék századokban
            LD BC,10
            CALL DIVD
            LD A,L
            LD (DE),A
            RET
; --- DIVD: HL / BC kivonásokkal, a hányados a (DE)-re, HL = maradék.
DIVD:       LD A,0FFH
DV_1:       INC A
            OR A
            SBC HL,BC
            JR NC,DV_1
            ADD HL,BC
            LD (DE),A
            INC DE
            RET

; =============================================================================
;  RESULT – a verseny vége: helyezés, összidő, legjobb kör
;  A játékos áll, a többiek sorra mögé érnek. Tűzre vagy szóközre a
;  végeredmény táblázata jön.
; =============================================================================
RESULT:     LD A,3
            LD (RSTATE),A         ; a KEYS újra a botkormányt adja
            CALL PZ_RS
            LD HL,PANEL_R
            LD DE,4634H           ; 70 sor, 52 bájt
            XOR A
            CALL KFRAME
            LD HL,TX_RES
            CALL RS_TX
            LD A,C_YELLOW
            LD (HCOL),A
            LD A,(FINR)
            LD DE,962CH           ; 88. tv sor, 44. bájt
            CALL DIGOUT
            LD HL,(RACET)
            LD DE,99A4H           ; 102. tv sor, 36. bájt
            CALL PTIME
            LD HL,(BEST)
            LD DE,9CA4H           ; 114. tv sor, 36. bájt
            CALL RESMUS           ; kiírás, és indul a zene
            LD A,0FFH
            LD (HCOL),A
RS_LOOP:    CALL WSTATM
            NOP                   ; (kitöltés)
            CALL MENUESC
            AND 08H
            JR Z,RS_LOOP
            JP TABLE
; ---------------------------------------------------------------------------
;  PTIME – idő kiírása p:mm.tt alakban. Be: HL = tv képek, DE = videocím.
;  Változik: AF, BC, DE, HL, LDIG.
; ---------------------------------------------------------------------------
PTIME:      JP PT_X
            DS 4EA2H-$
PT_1:       CALL TCONV
            POP DE
            LD HL,LDIG
            CALL PDIG
            LD A,G_COLON
            CALL PCH
            CALL PDIG
            CALL PDIG
            LD A,G_DOT
            CALL PCH
            CALL PDIG
PDIG:       LD A,(HL)             ; egy jegy az LDIG-ből
            INC HL
PCH:        PUSH HL               ; egy jel, a HL megmarad
            CALL DIGOUT
            POP HL
            RET
; ---------------------------------------------------------------------------
;  SG_2 – a SELCHG második fele: az érték léptetése B és L - 1 között, körbe
; ---------------------------------------------------------------------------
SG_2:       LD D,HIGH T2
            LD A,(DE)
            BIT 5,C
            JR Z,SG_L
            INC A
            CP L
            JR C,SG_L
            LD A,B
SG_L:       BIT 6,C
            JR Z,SG_W
            CP B
            JR NZ,SG_M
            LD A,L
SG_M:       DEC A
SG_W:       LD (DE),A
            JP SG_VEG
; ---------------------------------------------------------------------------
;  HILLW – vár, amíg a hegysáv egésze kirajzolódik (HPART = 0), mert a táblák
;  a hegyekre is rálógnak. Változik: mint a STATIC-nál.
; ---------------------------------------------------------------------------
HILLW:      LD A,(HPART)
            OR A
            RET Z
            XOR A
            LD (ZONE),A           ; mellettünk álló autó ne tartsa fel
            HALT
            CALL STATIC
            JR HILLW
; ---------------------------------------------------------------------------
;  PNLSEL – a választótábla: fent a pálya rajza, alatta öt állítható sor
;  PNLVAL – csak a rajz és az értékek, a kijelölt sor két oldalán nyíllal; a
;  körszám a kijelző „LAP n/m” részébe is bekerül. Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
PNLSEL:     CALL SEL_KEP
            LD HL,PANEL
            LD DE,0B634H          ; 182 sor, 52 bájt
            CALL FRAME
            LD HL,TX_SEL
            CALL TEXTS
PNLVAL:     XOR A                 ; fekete alapon
            CALL MAPMK
            LD DE,8896H           ; 34. tv sor, 22. bájt
            CALL MAPSHOW
            LD A,C_YELLOW
            LD (HCOL),A
            LD HL,TNAMES
            CALL PV_PAL           ; a pálya neve vagy ALL 5
            LD DE,999CH           ; 102. tv sor, 28. bájt
            CALL PNAME
            LD A,(LEVEL)
            LD HL,LNAMES
            LD DE,0A09CH          ; 130. tv sor
            CALL PNAME
            LD A,(LAPS)
            LD (HBUF+3),A
            LD DE,9D1CH           ; 116. tv sor
            CALL PV_QU            ; körszám, QUALI és MODE értéke
; --- Nyilak a 24. és az 54. bájtnál; a nem kijelölt sorokban feketék.
            LD B,0
            LD HL,9618H
PV_A:       LD A,(SELROW)
            CP B
            LD A,0
            JR NZ,PV_B
            LD A,C_CYAN
PV_B:       LD (HCOL),A
            PUSH HL
            EX DE,HL
            LD A,G_LT
            CALL DIGOUT
            LD A,E
            ADD A,28
            LD E,A
            LD A,G_GT
            CALL DIGOUT
            POP HL
            LD DE,380H            ; 14 tv sorral lejjebb
            ADD HL,DE
            INC B
            LD A,B
            CP 5
            JR NZ,PV_A
            LD A,0FFH
            LD (HCOL),A
            RET
; --- PNAME: az A. név kiírása 12 bájtos rekeszekből. Be: HL = az első név,
;     DE = videocím. Változik: AF, DE, HL.
PNAME:      PUSH DE
            LD DE,12
            OR A
            JR Z,PN_2
PN_1:       ADD HL,DE
            DEC A
            JR NZ,PN_1
PN_2:       POP DE
            JP PRINT
; ---------------------------------------------------------------------------
;  PNLLAMP – a frissen kirajzolt égre (SCENE) a pályatérkép, a pálya neve és három sötét
;  rajtlámpa
; ---------------------------------------------------------------------------
PNLLAMP:    LD A,(SKYC)           ; a térkép alapja az ég színe
            CALL MAPMK
            JR PL_0
            DS 4F8BH-$
PL_0:       LD DE,MAPSCR
            CALL EGFEL            ; a térkép, a pálya neve, CHAMPIONSHIP, szint
            LD HL,LAMPBOX
            LD DE,2418H           ; 36 sor, 24 bájt
            XOR A
            CALL LP_KER           ; a keret és benne a felirat
            LD C,0
PL_1:       LD A,C_DRED
            CALL LAMP
            INC C
            LD A,C
            CP 3
            JR NZ,PL_1
            RET
; ---------------------------------------------------------------------------
;  LT_LEV – az LT_INIT második fele: a választott nehézség tempó-, kanyar- és
;  felzárkózási értékei a hét autó adataiba; a parkolóhelyek alapja; a
;  rekeszekben a befutás helye (+12), a térképpont (+16, +17) és színe (+18).
; ---------------------------------------------------------------------------
LT_LEV:     CALL SO_KEP           ; az autók színe a sorsolt sorrendben; A = LEVEL
            LD B,A
            ADD A,A
            ADD A,A
            ADD A,B
            ADD A,A
            ADD A,A
            ADD A,B               ; 21 bájt fokozatonként
            LD L,A                ; a LVTAB laphatáron kezdődik
            LD H,HIGH LVTAB
            NOP                   ; (kitöltés)
            LD DE,CARS+O_PACE
            LD B,7
LV_1:       LD A,(HL)
            LD (DE),A             ; O_PACE
            INC HL
            LD A,E
            ADD A,O_CW-O_PACE
            LD E,A
            LD A,(HL)
            LD (DE),A             ; O_CW
            INC HL
            INC E
            LD A,(HL)
            LD (DE),A             ; O_RB
            INC HL
            LD A,E
            ADD A,27
            LD E,A
            DJNZ LV_1
            LD HL,19
            LD DE,(LAPLEN)
            LD A,(LAPS)
            LD B,A
LV_2:       ADD HL,DE
            DJNZ LV_2
            LD (PARKB),HL
            LD HL,STAT+32+12      ; hét ellenfél, aztán az L átfordul a játékoséra
            LD DE,SORN            ; a nevek első bájtja az autó színe
            LD B,8
LV_3:       LD (HL),0
            LD A,L
            ADD A,4
            LD L,A
            LD (HL),0FFH          ; nincs pöttye
            INC L
            INC L
            LD A,(DE)
            LD (HL),A
            LD A,L
            ADD A,26
            LD L,A
            LD A,E
            ADD A,12
            LD E,A
            DJNZ LV_3
            JP PNLLAMP
; ---------------------------------------------------------------------------
;  FINPK – a játékos parkolóhelye: a helyezése, de legalább eggyel több, mint
;  ahány ellenfél már helyet kapott. Utána a FINISH. Változik: B.
; ---------------------------------------------------------------------------
FINPK:      PUSH AF
            LD A,(FINR)
            LD B,A
            LD A,(FINCNT)
            INC A
            CP B
            JR NC,FP_1
            LD A,B
FP_1:       LD (PLPARK),A
            POP AF
            JP FINISH
; --- Egy álló kép úgy, hogy a térkép pöttyei is mozognak.
STATMAP:    CALL STATIC
            JP MAPSTEP
; --- Az eredménytábla előtt: csend, és a hegysáv befejezése.
RS_PRE:     CALL SILENT
            JP HILLW

; =============================================================================
;  ZENE – két hangcsatorna egyetlen kimeneten, hangmegszakításból keverve
;  Az elvet a barbarian.cas lejátszója adta (annak elemzése alapján); a kód, a
;  hullámformák és a dallamok sajátok. A hangosztó 40 * 16 = 640 órajelenként
;  kér megszakítást (4877 minta/mp), és minden kérésre a két hullámtábla soron
;  következő értékének összege kerül a 4 bites hangerő-kimenetre.
;  97 * 640 + 1 * 720 = 62 800 órajel, ezért a zene a tv képhez rögzített: minden
;  98. megszakítás képkezdet. Közben a cursor-IT ki van kapcsolva (R10).
;
;  ISR – a kezelő mintapéldánya. A MUSON a 0038H-ra másolja, ott futás közben
;  módosítja a saját operandusait (IS_ címek). Az AF' és a másik regiszterkészlet
;  az övé: HL' és DE' a két csatorna fázisa 8.8 formában. Így a főprogram
;  vermére csak a visszatérési cím kerül, és az SP-vel rajzoló rutinok (SCAN,
;  DRAWROAD) alatt is futhat. Kb. 200 órajel, a processzoridő harmada.
;  Ellenőrzött (könyv, képről): tvc-sound.md (PORT04–PORT06, PORT5B),
;  tvc-interrupts.md (PORT07, PORT59 B4, cursor-IT).
; =============================================================================
ISR:        EX AF,AF'
            EXX
            OUT (PORT_ITACK),A
            LD BC,0               ; IS_ST1: az 1. csatorna lépése
            ADD HL,BC
            EX DE,HL
            LD BC,0               ; IS_ST2: a 2. csatorna lépése
            ADD HL,BC
            LD C,H
            LD B,W_B0             ; IS_W2: a 2. hullámtábla lapja
            LD A,(BC)
            LD C,D
            LD B,W_A0             ; IS_W1: az 1. hullámtábla lapja
            EX DE,HL
            LD (IS_N),A
            LD A,(BC)             ; ebben van a grafikus mód is
            ADD A,0               ; IS_N: a 2. csatorna mintája
            OUT (PORT_MODE),A
            LD A,97               ; IS_CNT: számláló
            DEC A
            LD (IS_CNT),A
            JR Z,IS_Z
IS_X:       EXX
            EX AF,AF'
            EI
            RET
IS_Z:       LD A,0                ; IS_PH: 1 = a hosszabb szakasz jön
            XOR 1
            LD (IS_PH),A
            JR Z,IS_FR
            LD A,1
            LD (IS_CNT),A
            LD A,0D3H             ; a következő szakasz 45 * 16 = 720
            OUT (PORT_PITCH),A
            JR IS_X
IS_FR:      LD A,97               ; képkezdet
            LD (IS_CNT),A
            LD A,0D8H             ; újra 40 * 16 = 640
            OUT (PORT_PITCH),A
            EXX
            EX AF,AF'
            JP MUSFR
; ---------------------------------------------------------------------------
;  MUSON – az A. zene indítása (0 = menü, 1 = eredmény), a képkezdethez
;  igazítva: megvárja a cursor-IT-t, utána tiltja (R10 = 23H: nincs cursor),
;  és a hangosztót nulláról indítja. Változik: AF, BC, DE, HL, IX.
; ---------------------------------------------------------------------------
MUSON:      DI
            CALL MINIT
            LD HL,ISR
            LD DE,IT_VECTOR
            LD BC,75
            LDIR
            EXX
            LD HL,0
            LD D,H
            LD E,L
            EXX
            OUT (PORT_ITACK),A
MU_W:       IN A,(59H)            ; B4 = 0: cursor- vagy hang-IT vár
            AND 10H
            JR NZ,MU_W
            OUT (PORT_ITACK),A
            LD A,10
            OUT (PORT_CRTCA),A
            LD A,23H
            OUT (PORT_CRTCD),A
            LD A,0D8H             ; PITCH = 0FD8H: osztás 40-nel
            OUT (PORT_PITCH),A
            LD A,(M_PORT05)
            AND 0C0H
            OR 2FH                ; hang-IT be, a hanggenerátor ki
            OUT (PORT_SND),A
            CALL SILENT
            LD A,1
            LD (MUSF),A
            XOR A
            LD (FRM),A
            IN A,(5BH)            ; a hangosztó újraindítása
            OUT (PORT_ITACK),A
            EI
            RET
; --- MUSOFF: a zene leállítása; vissza a cursor-IT és a négybájtos kezelő.
;     Ha nem szól zene, csak elhallgattat. Változik: AF, BC, DE, HL.
MUSOFF:     LD A,(MUSF)
            OR A
            JP Z,SILENT
            DI
            XOR A
            LD (MUSF),A
            LD A,(M_PORT05)
            AND 0C0H
            OUT (PORT_SND),A
            CALL SILENT
            LD HL,IT_CODE
            LD DE,IT_VECTOR
            LD BC,4
            LDIR
            LD A,10
            OUT (PORT_CRTCA),A
            LD A,3                ; a gyári érték
            OUT (PORT_CRTCD),A
            OUT (PORT_ITACK),A
            EI
            RET
; --- WAITFR: várakozás a következő képkezdetre. Zene alatt a HALT-ból minden
;     minta felébreszt, ezért a MUSFR jelzésére vár; közben figyeli a H-t.
WAITFR:     LD A,(MUSF)
            OR A
            JR NZ,WF_1
            HALT
            RET
WF_1:       HALT
            LD A,(FRM)
            OR A
            JR Z,WF_1
            XOR A
            LD (FRM),A
            JP MKEY
            DS 5100H-$
; =============================================================================
;  A VERSENY TÁBLÁI ÉS FELIRATAI
; =============================================================================
            DS 5106H-$
TADR:       DB 16H,12H,10H,0CH   ; az óra jegyeinek videocíme (83xxH)
LADR:       DB 30H,34H,36H,3AH,3CH   ; az utolsó köridő jegyeié
            DS 5110H-$
; Feliratok: videocím, szín, jelkódok, 0FFH; a tábla végén két 0 bájt.
; Jelkódok sorrendje: 0123456789 SEBKMHORLYACDFGIJNPQTUVWXZ:./-!<>^_?
TX_HUD:     DB 01H,80H,3FH,0BH,1DH,0CH,0CH,17H,0FFH   ; SPEED
TX_HUD1:    DB 13H,80H,3FH,0EH,0FH,10H,0FFH   ; KMH
TX_HUD2:    DB 1EH,80H,3FH,1DH,11H,0BH,0FFH   ; POS
TX_HUD3:    DB 30H,80H,3FH,13H,15H,1DH,0FFH   ; LAP
TX_HUD4:    DB 3AH,80H,0FFH,27H,0FFH   ; /
TX_HUD5:    DB 01H,83H,3FH,1FH,1AH,0FH,0CH,0FFH   ; TIME
TX_HUD6:    DB 0CH,83H,0FFH,00H,25H,00H,00H,26H,00H,0FFH   ; 0:00.0
TX_HUD7:    DB 1EH,83H,3FH,13H,15H,0BH,1FH,0AH,13H,15H,1DH,0FFH   ; LAST LAP
TX_HUD8:    DB 30H,83H,0FFH,28H,25H,28H,28H,26H,28H,28H,0FFH   ; -:--.--
TX_HUDV:    DB 00H,00H
            DS 5160H-$
TX_SEL:     DB 0CH,96H,0FFH,0FH,11H,17H,0CH,0FFH   ; MODE
TX_SEL1:    DB 8CH,99H,0FFH,1FH,12H,15H,16H,0EH,0FFH   ; TRACK
TX_SEL2:    DB 0CH,9DH,0FFH,13H,15H,1DH,0BH,0FFH   ; LAPS
TX_SEL3:    DB 8CH,0A0H,0FFH,13H,0CH,21H,0CH,13H,0FFH   ; LEVEL
TX_SEL4:    DB 0CH,0A4H,0FFH,1EH,20H,15H,13H,1AH,0FFH   ; QUALI
TX_SEL5:    DB 8CH,0A8H,3FH,16H,11H,1CH,1FH,12H,11H,13H,25H,0FFH   ; CONTROL:
TX_SEL6:    DB 9EH,0A8H,0FFH,1BH,11H,14H,0FFH   ; JOY
TX_SEL7:    DB 0A6H,0A8H,3FH,11H,12H,0FFH   ; OR
TX_SEL8:    DB 0ACH,0A8H,0FFH,22H,15H,0BH,17H,0FFH   ; WASD
TX_SEL9:    DB 8CH,0ABH,0FFH,0FH,0FFH   ; M
TX_SEL10:   DB 8EH,0ABH,3FH,25H,0AH,0FH,20H,1FH,0CH,0FFH   ; : MUTE
TX_SEL11:   DB 9EH,0ABH,0FFH,0CH,0BH,16H,0FFH   ; ESC
TX_SEL12:   DB 0A4H,0ABH,3FH,25H,0AH,15H,0DH,11H,12H,1FH,0FFH   ; : ABORT
TX_SEL13:   DB 8CH,0AFH,0F0H,18H,1AH,12H,0CH,0AH,11H,12H,0AH,0BH,1DH,15H,16H,0CH,25H,0AH,0BH,1FH,15H,12H,1FH,0FFH   ; FIRE OR SPACE: START
TX_SELV:    DB 00H,00H
            DS 51E8H-$
TX_RES:     DB 0CH,96H,0F0H,18H,1AH,1CH,1AH,0BH,10H,29H,0FFH   ; FINISH!
TX_RES1:    DB 20H,96H,0FFH,1DH,13H,15H,16H,0CH,0FFH   ; PLACE
TX_RES2:    DB 8CH,99H,0FFH,1FH,11H,1FH,15H,13H,0AH,1FH,1AH,0FH,0CH,0FFH   ; TOTAL TIME
TX_RES3:    DB 8CH,9CH,0FFH,0DH,0CH,0BH,1FH,0AH,13H,15H,1DH,0FFH   ; BEST LAP
TX_RES4:    DB 89H,0A0H,0F3H,18H,1AH,12H,0CH,0AH,11H,12H,0AH,0BH,1DH,15H,16H,0CH,25H,0AH,16H,11H,1CH,1FH,1AH,1CH   ; FIRE OR SPACE: CONTINUE
            DB 20H,0CH,0FFH
TX_RESV:    DB 00H,00H
            DS 5240H-$
TX_TAB:     DB 06H,8BH,0FCH,12H,15H,16H,0CH,0AH,12H,0CH,0BH,20H,13H,1FH,0BH,0FFH   ; RACE RESULTS
TX_TAB1:    DB 89H,90H,0F3H,17H,12H,1AH,21H,0CH,12H,0FFH   ; DRIVER
TX_TAB2:    DB 9FH,90H,0F3H,1FH,1AH,0FH,0CH,0FFH   ; TIME
TX_TAB3:    DB 0AEH,90H,0F3H,0DH,0CH,0BH,1FH,0FFH   ; BEST
TX_TABV:    DB 00H,00H
            DS 5280H-$
TNAMES:     DB 0BH,1AH,13H,21H,0CH,12H,1FH,11H,1CH,0AH,0AH,0FFH   ; SILVERTON
TNAME2:     DB 1AH,0FH,11H,13H,15H,12H,15H,0AH,0AH,0AH,0AH,0FFH   ; IMOLARA
TNAME3:     DB 21H,15H,13H,17H,11H,12H,15H,0AH,0AH,0AH,0AH,0FFH   ; VALDORA
TNAME4:     DB 0EH,11H,12H,21H,15H,13H,0AH,12H,1AH,1CH,19H,0FFH   ; KORVAL RING
TNAME5:     DB 0FH,11H,1CH,1FH,0CH,0AH,12H,11H,21H,11H,0AH,0FFH   ; MONTE ROVO
            DS 52CEH-$
TRKLEN:     DW 01FAH,01FAH,01DCH,01D0H,01AAH   ; a pályák hossza csíkpárban
LNAMES:     DB 0CH,15H,0BH,14H,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0FFH   ; EASY
LNAME2:     DB 0FH,0CH,17H,1AH,20H,0FH,0AH,0AH,0AH,0AH,0AH,0FFH   ; MEDIUM
LNAME3:     DB 10H,15H,12H,17H,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0FFH   ; HARD
            DS 5300H-$

; =============================================================================
;  OP_COL – elfér-e egymás mellett a két látható ellenfél, ha a soraik
;  érintkeznek? Az egyik képe a másik 1 bájtos peremébe sem érhet.
;  Be: IX = a távolabbi, HL = a közelebbi O_NX mezője. Ki: carry = 1, ha
;  elférnek; ha nem, HL változatlan.
;  Változik: AF, HL.
; =============================================================================
            DS 5308H-$
OP_COL:     LD A,(HL)
            INC L
            ADD A,(HL)            ; a közelebbi jobb széle utáni bájt
            CP (IX+O_NX)
            RET C
            LD A,(IX+O_NX)
            ADD A,(IX+O_NW)
            DEC L
            CP (HL)
            RET
; ---------------------------------------------------------------------------
;  FRAME – fekete tábla fehér kerettel (2 tv sor, illetve 2 képpont vastag)
;  Be: HL = bal felső videocím, D = sorok, E = bájtok. Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
FRAME:      PUSH HL
            PUSH DE
            LD A,C_WHITE
            CALL BOX
            POP DE
            POP HL
            LD BC,129             ; 2 sorral lejjebb, 1 bájttal jobbra
            ADD HL,BC
            LD A,D
            SUB 4
            LD D,A
            DEC E
            DEC E
            XOR A
            JP BOX
            DS 5346H-$

; =============================================================================
;  LT_INIT – az időmérés előkészítése a rajthoz, majd a rajtlámpák
;  Az ellenfelek időadatai a STAT lapon, autónként 32 bájton, ugyanazzal az
;  alsó címmel, mint az autó adatai:
;    +0 a következő célvonal (csíkpár a rajttól), +2 az utolsó áthaladás ideje,
;    +4 legjobb kör, +6 teljesített körök, +7 célidő, +9 távolság a célban.
;  Az ellenfelek a 20H, 40H, … 0E0H alsó címen vannak. A 0. rekesz (00H) a
;  játékosé: a lapon végiglépkedő L a hetedik ellenfél után erre fordul át. Azt a TABLE tölti ki.
; =============================================================================
LT_INIT:    LD A,(TRKNO)
            ADD A,A
            ADD A,LOW TRKLEN
            LD L,A
            LD H,HIGH TRKLEN
            LD E,(HL)
            INC L
            LD D,(HL)
            LD (LAPLEN),DE        ; a kör hossza csíkpárban
            PUSH DE
            CALL KC_KI            ; az elfordult autó képei
            POP DE
            NOP                   ; (a DIST-et az ST_GRID állította be)
            LD HL,STAT+32
            LD B,7
LI_1:       LD (HL),E
            INC L
            LD (HL),D
            INC L
            XOR A
            LD (HL),A
            INC L
            LD (HL),A
            INC L
            LD (HL),0FFH
            INC L
            LD (HL),0FFH
            INC L
            LD (HL),A
            LD A,L
            ADD A,26
            LD L,A
            DJNZ LI_1
            JP LT_LEV
; ---------------------------------------------------------------------------
;  OPPLAP – az éppen döntő ellenfél áthaladt-e a célvonalon?
;  Helye = DIST + POS + távolság. Egy autó legalább 5 tv képenként kerül sorra,
;  ezért a vonalon túli útból és a sebességéből visszaszámolja az áthaladás
;  pontos képét. Be: IX = autó. Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
OPPLAP:     LD A,(RSTATE)
            DEC A
            RET NZ                ; csak verseny közben
            LD A,(POS+1)
            ADD A,(IX+1)
            LD C,A                ; törtrész
            LD HL,(DIST)
            LD E,(IX+2)
            LD D,(IX+3)
            ADC HL,DE
            EX DE,HL
            PUSH IX
            POP HL
            LD H,HIGH STAT
            LD A,E
            SUB (HL)
            LD E,A
            INC L
            LD A,D
            SBC A,(HL)
            RET M                 ; még nem ért oda
            LD D,A
            PUSH HL
            LD H,E                ; HL = a vonalon túli út, 8.8
            LD L,C
            LD A,(IX+O_SPD+1)
            RRCA
            RRCA
            AND 3FH               ; út egy tv kép alatt
            JR NZ,OL_1
            INC A
OL_1:       LD C,A
            LD B,0
            LD DE,(RACET)
OL_2:       OR A
            SBC HL,BC
            JR C,OL_3
            DEC DE
            JR OL_2
OL_3:       POP HL                ; DE = az áthaladás ideje
            DEC L
            LD BC,(LAPLEN)
            LD A,(HL)
            ADD A,C
            LD (HL),A
            INC L
            LD A,(HL)
            ADC A,B
            LD (HL),A
            INC L
            LD A,E                ; BC = köridő, közben DE a +2-re
            SUB (HL)
            LD C,A
            LD (HL),E
            INC L
            LD A,D
            SBC A,(HL)
            LD B,A
            LD (HL),D
            INC L
            LD A,C
            SUB (HL)
            INC L
            LD A,B
            SBC A,(HL)
            JR NC,OL_4
            LD (HL),B             ; új legjobb kör
            DEC L
            LD (HL),C
            INC L
OL_4:       INC L
            INC (HL)
            LD A,(LAPS)
            CP (HL)
            RET NZ
            INC L
            LD (HL),E             ; célba ért
            INC L
            LD (HL),D
            LD A,L
            SUB 7
            LD L,A
            LD (HL),40H           ; több célvonal nincs (a KORVALT ezt is eltolja)
            RET
; ---------------------------------------------------------------------------
;  FINISH – a játékos célba ért: az A. effekt, és az ellenfelek pillanatnyi
;  távolságának mentése a STAT +9…+11 bájtjaira. Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
FINISH:     CALL FXSET
            JP FIN2
            DS 540CH-$
; --- EST: távolság becsült ideje. Be: DE = csíkpár, C = törtrész. Ki: HL = tv
;     kép, csíkpáronként 5 (kb. 280 km/h). Változik: AF, DE.
EST:        LD H,D
            LD L,E
            ADD HL,HL
            ADD HL,HL
            ADD HL,DE
            LD A,C
            RLCA
            RLCA
            AND 3
            LD E,A
            LD D,0
            ADD HL,DE
            RET

; =============================================================================
;  TABLE – a verseny végeredménye: hely, név az autó színével, idő, legjobb kör
;  A játékos előtt befutottak ideje mért érték. Akik a játékos után jönnek,
;  azoké a célban mért távolságból becsült. Tűzre vagy szóközre új választás.
; =============================================================================
TABLE:      LD HL,TX_TAB
            CALL TB_HEAD
            JR TB_GO
; --- TB_HEAD: a tábla kerete, feliratai (HL: TEXTS-tábla) és a pálya neve; a
;     TB_FEL a keret nélküli rész, a START GRID ezt használja (ott a cím a 36., az eredménytáblán a 44. tv sorban).
;     Az eredménytábla kerete a teljes képernyőszélesség, 182 sor (26.–207. tv sor, mint a START GRID). A szöveg a 4.–59. bájton van, így
;     a szegély (1 bájt) és a szöveg között oldalt 3 bájt = 6 képpont a margó; fent és lent ugyanennyi, 14 tv sor a 4 sor vastag
;     szegélyen belül. Feltételezés (levezetett): egy képpont kb. 2,4 tv sor széles (64 bájt kb. 41 µs a kb. 52 µs-os
;     látható sorból, 240 sor a 288-ból, 4:3-as képen); valódi képernyőn nincs lemérve. Változik: AF, BC, DE, HL; HCOL = fehér.
TB_HEAD:    PUSH HL
            LD HL,PANEL_T
            LD DE,0B640H          ; 182 sor, 64 bájt
            CALL KFRAME
            POP HL
            CALL TEXTS
            LD DE,8B24H           ; a pálya neve: 44. tv sor, 36. bájt
            JR TB_PN
TB_FEL:     CALL TEXTS            ; a START GRID innen, saját kerettel
            LD DE,8924H           ; 36. tv sor, 36. bájt
TB_PN:      JP TB_PNEV
            DS 5440H-$
TB_GO:      LD IX,STAT+224        ; az utolsó ellenféltől visszafelé
            LD B,7
TB_2:       PUSH BC
            CALL TB_CAR
            LD DE,-32
            ADD IX,DE
            POP BC
            DJNZ TB_2
            LD HL,(RACET)         ; a 0. rekesz a játékosé
            LD (IX+7),L
            LD (IX+8),H
            LD HL,(BEST)
            LD (IX+4),L
            LD (IX+5),H
            LD DE,9484H           ; 82. tv sor, 4. bájt
            LD B,1                ; helyezés
TB_R:       PUSH BC
            PUSH DE
            CALL TB_ROW
            POP HL
            LD BC,380H            ; 14 tv sorral lejjebb
            ADD HL,BC
            EX DE,HL
            POP BC
            INC B
            LD A,B
            CP 9
            JR NZ,TB_R
            LD A,0FFH
            LD (HCOL),A
TB_LOOP:    CALL WAITFR           ; áll a kép: semmi sem rajzolhat a táblára
            NOP                   ; (kitöltés)
            CALL MENUESC
            AND 08H
            JR Z,TB_LOOP
            JP B_ALLAS            ; a bajnokság állása vagy a menü
; ---------------------------------------------------------------------------
;  TB_ROW – egy sor: a még ki nem írt legkisebb célidő tulajdonosa
;  Be: B = helyezés, DE = videocím. A kiírt rekesz célideje 0FFFFH lesz.
;  Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
TB_ROW:     PUSH DE
            PUSH BC
            LD HL,STAT+32+7
            LD DE,0FFFFH
            LD B,8
TR_1:       LD A,(HL)
            SUB E
            INC L
            LD A,(HL)
            SBC A,D
            JR NC,TR_2
            LD D,(HL)
            DEC L
            LD E,(HL)
            LD C,L                ; az eddigi legjobb rekesz
            INC L
TR_2:       LD A,L
            ADD A,31
            LD L,A
            DJNZ TR_1
            LD L,C
            LD (HL),0FFH
            INC L
            LD (HL),0FFH
            LD A,C
            SUB 27H               ; 32 * sorszám
            RRCA
            RRCA
            RRCA
            LD B,A
            ADD A,A
            ADD A,B               ; 12 * sorszám
            ADD A,LOW SORN
            LD L,A
            LD H,HIGH SORN
            LD A,(HL)             ; az autó színe
            CALL B_PONT           ; a név színe, és a bajnoki pont
            INC HL
            LD A,C
            POP BC
            LD C,B                ; C = helyezés
            LD B,A                ; B = rekesz
            EX DE,HL              ; HL = célidő, DE = név
            EX (SP),HL            ; HL = videocím, a célidő a veremben
            EX DE,HL
            LD A,C
            CALL PCH
            LD A,G_DOT
            CALL PCH
            INC DE
            CALL PRINT            ; 10 jeles név
            INC DE
            INC DE
            POP HL
            LD A,B
            CP LOW STAT+7         ; a játékos egész sora színes
            JR Z,TR_3
            LD A,0FFH
            LD (HCOL),A
TR_3:       PUSH BC
            CALL PTIME
            POP BC
            INC DE
            LD A,B
            SUB 3                 ; +4: a legjobb kör
            LD L,A
            LD H,HIGH STAT
            LD A,(HL)
            INC L
            LD H,(HL)
            LD L,A
            JP PTIME
; ---------------------------------------------------------------------------
;  TB_CAR – egy ellenfél célideje (+7) és legjobb köre (+4)
;  Be: IX = a STAT rekesze. Változik: AF, C, DE, HL.
; ---------------------------------------------------------------------------
TB_CAR:     LD C,(IX+9)
            LD E,(IX+10)
            LD D,(IX+11)
            BIT 7,D
            JR Z,TC_AH
            LD A,C                ; a játékos mögött: becsült idő
            CPL
            LD C,A
            LD A,E
            CPL
            LD E,A
            LD A,D
            CPL
            LD D,A
            CALL EST
            LD DE,(RACET)
            INC DE
            ADD HL,DE
            JR TC_T
TC_AH:      LD A,(LAPS)
            CP (IX+6)
            JR NZ,TC_E
            LD L,(IX+7)           ; mért célidő
            LD H,(IX+8)
            LD DE,(RACET)
            PUSH HL
            OR A
            SBC HL,DE
            POP HL
            JR C,TC_T
            EX DE,HL              ; legalább egy képpel a játékos előtt
            JR TC_D
TC_E:       CALL EST              ; épp a játékos előtt ért be, az
            EX DE,HL              ; OPPLAP még nem látta
            LD HL,(RACET)
            OR A
            SBC HL,DE
TC_D:       DEC HL
TC_T:       LD (IX+7),L
            LD (IX+8),H
            LD A,(LAPS)
            CP (IX+6)
            RET Z
            LD E,(IX+2)           ; az utolsó, nem mért kör
            LD D,(IX+3)
            OR A
            SBC HL,DE
            LD E,(IX+4)
            LD D,(IX+5)
            PUSH HL
            OR A
            SBC HL,DE
            POP HL
            RET NC
            LD (IX+4),L
            LD (IX+5),H
            RET
; ---------------------------------------------------------------------------
;  PASSV – elég nagy-e a sebességkülönbség az előzés hangjához?
;  Az az autó számít, amelyik most van a legközelebb a játékoshoz, hiszen a
;  helyezés vele cserélődött. Csak az 1 csíkpárnál közelebbieket nézi: ezeknél
;  az egészrész és az előjel bájtja egyforma, 0 vagy 0FFH, és ez egyben a
;  törtrész abszolút értékéhez kellő XOR maszk is.
;  Ki: carry = 1, ha nem: 10 egységnél (kb. 14 km/h-nál) kisebb. Változik: AF.
; ---------------------------------------------------------------------------
PASSV:      PUSH HL
            PUSH DE
            PUSH BC
            LD HL,CARS+1
            LD BC,07FFH           ; B = 7 autó, C = az eddigi legkisebb
PA_1:       LD D,(HL)             ; törtrész
            INC L
            LD A,(HL)             ; egészrész
            INC L
            CP (HL)
            JR NZ,PA_N
            INC A
            CP 2
            JR NC,PA_N            ; nem 0 és nem 0FFH: messze van
            DEC A
            XOR D                 ; a távolság nagysága
            CP C
            JR NC,PA_N
            LD C,A
            INC L
            INC L
            LD E,(HL)             ; a sebessége (O_SPD+1)
            DEC L
            DEC L
PA_N:       LD A,L
            ADD A,30              ; a következő autó törtrészére
            LD L,A
            DJNZ PA_1
            INC C
            SCF
            JR Z,PA_E             ; senki sincs a közelben
            LD A,(SPD+1)
            SUB E
            JR NC,PA_3
            NEG
PA_3:       CP 10
PA_E:       POP BC
            POP DE
            POP HL
            RET

; =============================================================================
;  MAPMK – a választott pálya alaprajza a MAPBUF-ba, 40 x 24 képpont
;  A pontok (x, y) párok, 4 csíkpáronként egy; a szomszédosak közé egy felező
;  is kerül. Az első 0FFH után a rajtvonal három pontja következik, fehéren. A
;  puffer marad a térkép tiszta példánya: ebből törlődnek a pöttyök.
;  Be: A = háttérszín. Változik: AF, BC, DE, HL; MAPP = az első pont címe.
; =============================================================================
MAPMK:      LD HL,MAPBUF
            LD BC,300H
            CALL FILL
            LD A,(TRKNO)
            ADD A,A
            ADD A,LOW MAPTAB
            LD L,A
            LD H,HIGH MAPTAB
            LD A,(HL)
            INC L
            LD H,(HL)
            LD L,A
            LD (MAPP),HL
            LD C,C_ROAD
            CALL MM_L
            LD C,C_WHITE
MM_L:       LD E,(HL)
            INC HL
            LD D,(HL)
            INC HL
            CALL MPLOT
            LD A,(HL)
            INC A
            JR Z,MM_E             ; 0FFH: vége
            DEC A
            ADD A,E               ; felezőpont a következővel; nincs
            RRA                   ; átvitel, így az RRA tiszta felezés
            LD E,A
            INC HL
            LD A,(HL)
            DEC HL
            ADD A,D
            RRA
            LD D,A
            CALL MPLOT
            JR MM_L
MM_E:       INC HL
            RET
; --- MPLOT: egy képpont a pufferbe. Be: E = x, D = y, C = szín (két egyforma
;     képpont). Változik: AF, B.
MPLOT:      PUSH HL
            CALL MADR
            LD B,0AAH             ; a bal képpont bitjei
            BIT 0,E
            JR Z,MT_1
            LD B,55H
MT_1:       LD A,(HL)
            XOR C
            AND B
            XOR (HL)              ; csak a B bitjei cserélődnek a színre
            LD (HL),A
            POP HL
            RET
; --- MADR: HL = MAPBUF + 32 * D + E / 2. Változik: AF.
MADR:       LD A,D
            RRCA
            RRCA
            RRCA
            LD H,A
            AND 0E0H
            LD L,A
            LD A,H
            AND 1FH
            LD H,A
            LD A,E
            SRL A
            OR L
            ADD A,LOW MAPBUF
            LD L,A
            LD A,H
            ADC A,HIGH MAPBUF
            LD H,A
            RET
; ---------------------------------------------------------------------------
;  MAPSHOW – a puffer a képernyőre, minden sor két tv sorba: 20 bájt x 48 sor
;  Be: DE = videocím. Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
MAPSHOW:    LD HL,MAPBUF
            LD B,24
MS_1:       PUSH BC
            CALL MS_2
            CALL MS_2
            LD C,32               ; B = 0 a másolás után
            ADD HL,BC
            POP BC
            DJNZ MS_1
            RET
MS_2:       PUSH HL
            PUSH DE
            LD BC,20
            LDIR
            POP HL
            LD C,64
            ADD HL,BC
            EX DE,HL
            POP HL
            RET

; =============================================================================
;  MAPSTEP – a térkép pöttyei: minden 4. képen egyetlen autó lép, így a nyolc
;  autó 32 képenként (0,64 mp) kerül sorra
;  Az autó pontja: (DIST + távolság) mod LAPLEN, négyesével. Ha a pont nem
;  változott, csak újrarajzolódik. A törlés a MAPBUF-ból állítja vissza a
;  térképet; ha ez egy másik pöttyöt is megcsonkít, az a saját lépésekor
;  javul. A játékosé minden lépésben újra legfelülre kerül.
;  Változik: AF, BC, DE, HL.
; =============================================================================
MAPSTEP:    JP ZASZLO             ; a kép sorszáma szerint vissza ide, vagy a zászló
            DS 562EH-$
MP_0:       CALL MP_LEP           ; a következő rekesz; időmérő körben mindig a 0.
            NOP                   ; (kitöltés)
            NOP
            NOP
            NOP
            NOP
            LD DE,0
            OR A
            JR Z,MP_2             ; a játékos távolsága 0
            ADD A,2
            LD L,A
            LD H,HIGH CARS
            LD E,(HL)
            INC L
            LD D,(HL)
            JR MP_2
            DS 5649H-$
MP_2:       LD HL,(DIST)
            ADD HL,DE
            LD DE,(LAPLEN)
            BIT 7,H
            JR Z,MP_3
            ADD HL,DE             ; a rajtnál a vonal mögött áll
MP_3:       OR A
            SBC HL,DE
            JR NC,MP_3
            ADD HL,DE
            SRL H
            RR L
            RES 0,L               ; 2 bájt négy csíkpáronként
            LD DE,(MAPP)
            ADD HL,DE
            LD E,(HL)
            INC HL
            LD D,(HL)             ; E = x, D = y: az új pont
            LD H,HIGH STAT
            LD A,C
            ADD A,16
            LD L,A
            LD A,(HL)             ; a régi pont
            INC L
            CP E
            JR NZ,MP_4
            LD A,(HL)
            CP D
            JR Z,MP_5
MP_4:       PUSH HL
            PUSH DE
            LD D,(HL)
            DEC L
            LD E,(HL)
            LD A,E
            INC A
            CALL NZ,MERASE        ; 0FFH: még nem volt pöttye
            POP DE
            POP HL
            LD (HL),D
            DEC L
            LD (HL),E
            INC L
MP_5:       INC L
            LD C,(HL)             ; az autó színe
            CALL MDOT
            LD HL,STAT+16         ; a játékos pontja
            LD E,(HL)
            INC L
            LD D,(HL)
            INC L
            LD C,(HL)
            LD A,E
            INC A
            RET Z
; --- MDOT: 2 képpont széles, 4 tv sor magas pötty. Be: E = x, D = y, C = szín.
MDOT:       CALL MSCR
            LD B,2
            BIT 0,E
            JR NZ,MD_ODD
MD_1:       LD (HL),C
            SET 6,L               ; a következő tv sor
            LD (HL),C
            LD A,L
            ADD A,64
            LD L,A
            JR NC,MD_2
            INC H
MD_2:       DJNZ MD_1
            RET
MD_ODD:     LD A,(HL)             ; páratlan x: két bájt egy-egy képpontja
            XOR C
            AND 55H
            XOR (HL)
            LD (HL),A
            SET 6,L
            LD (HL),A
            INC L
            LD A,(HL)
            XOR C
            AND 0AAH
            XOR (HL)
            LD (HL),A
            RES 6,L
            LD (HL),A
            LD A,127              ; két tv sorral lejjebb, egy bájttal balra
            ADD A,L
            LD L,A
            JR NC,MD_3
            INC H
MD_3:       DJNZ MD_ODD
            RET
; --- MERASE: a pötty helyére a tiszta térkép. Be: E = x, D = y.
MERASE:     CALL MADR
            PUSH HL
            CALL MSCR
            POP DE                ; DE = puffer, HL = képernyő
            LD B,2
ME_1:       LD A,(DE)
            INC DE
            LD (HL),A
            SET 6,L
            LD (HL),A
            INC L
            LD A,(DE)
            LD (HL),A
            RES 6,L
            LD (HL),A
            LD A,127
            ADD A,L
            LD L,A
            JR NC,ME_2
            INC H
ME_2:       LD A,E
            ADD A,31
            LD E,A
            JR NC,ME_3
            INC D
ME_3:       DJNZ ME_1
            RET
; --- MSCR: HL = MAPSCR + 128 * D + E / 2. Változik: AF.
MSCR:       LD H,D
            LD L,0
            SRL H
            RR L
            LD A,E
            SRL A
            ADD A,LOW MAPSCR
            ADD A,L               ; legfeljebb 0BEH: nincs átvitel
            LD L,A
            LD A,H
            ADD A,HIGH MAPSCR
            LD H,A
            RET

; =============================================================================
;  MUSFR – képkezdet zene közben: a lejátszó egy lépése, saját vermen
;  A megszakítás újra él, mert a PLAY ideje alatt is kellenek a minták. Nem
;  függ a főprogramtól: ha az egy képet lekésik, a zene nem akad meg.
; =============================================================================
MUSFR:      LD (MSPSV),SP
            LD SP,MUSTK
            PUSH AF
            PUSH BC
            PUSH DE
            PUSH HL
            PUSH IX
            LD A,1
            LD (FRM),A
            EI
            CALL PLAY
            DI
            POP IX
            POP HL
            POP DE
            POP BC
            POP AF
            LD SP,(MSPSV)
            EI
            RET
; ---------------------------------------------------------------------------
;  PLAY – a lejátszó egy képnyi lépése. MSPD képenként egy tizenhatod: ekkor a
;  CHROW olvassa a kottát; a CHTICK minden képen a hangszer makróját lépteti.
;  Egy csatorna adatai (IX): +0 kotta, +2 sorrendlista, +4 hátralévő, +5 beállított
;  hossz, +6 transzponálás, +7 hangszer, +8 makró, +10 hang, +12 csend lapja.
; ---------------------------------------------------------------------------
PLAY:       LD HL,MTCK
            DEC (HL)
            JR NZ,PY_1
            INC L                 ; MSPD
            LD A,(HL)
            DEC L
            LD (HL),A
            LD IX,MCH1
            CALL CHROW
            LD IX,MCH2
            CALL CHROW
PY_1:       LD IX,MCH1
            CALL CHTICK
            LD (IS_ST1),HL        ; egy utasítás: nem szakadhat félbe
            LD (IS_W1),A
            LD IX,MCH2
            CALL CHTICK
            LD (IS_ST2),HL
            LD (IS_W2),A
            RET
; ---------------------------------------------------------------------------
;  CHROW – egy tizenhatod a kottából. Kódok: 00–3FH hang (félhang C1-től),
;  40–5FH a következő hangok hossza (1–32), 60–6FH hangszer, 70H kitartás,
;  80–8FH dob (a hangszert nem állítja át), 0FFH a minta vége. A
;  sorrendlista (minta, transzponálás) párokból áll; 0FEH és egy cím: ugrás.
;  Be: IX. Változik: AF, C, DE, HL.
; ---------------------------------------------------------------------------
CHROW:      DEC (IX+4)
            RET NZ                ; az előző hang még tart
            LD L,(IX+0)
            LD H,(IX+1)
CR_2:       LD A,(HL)
            INC HL
            CP 40H
            JR C,CR_NOTE
            CP 60H
            JR NC,CR_3
            SUB 3FH
            LD (IX+5),A
            JR CR_2
CR_3:       CP 70H
            JR NC,CR_4
            AND 0FH
            LD (IX+7),A
            JR CR_2
CR_4:       JR Z,CR_END           ; kitartás
            CP 0FFH
            JR Z,CR_ORD
            AND 0FH               ; dob
            JR CR_INS
CR_NOTE:    ADD A,(IX+6)
            LD (IX+10),A
            LD A,(IX+7)
CR_INS:     EX DE,HL
            ADD A,A
            ADD A,LOW INSTAB
            LD L,A
            LD H,HIGH INSTAB
            LD A,(HL)
            LD (IX+8),A           ; a hangszer makrója elölről
            INC L
            LD A,(HL)
            LD (IX+9),A
            EX DE,HL
CR_END:     LD (IX+0),L
            LD (IX+1),H
            LD A,(IX+5)
            LD (IX+4),A
            RET
CR_ORD:     LD L,(IX+2)           ; a következő minta
            LD H,(IX+3)
CO_1:       LD A,(HL)
            INC HL
            CP 0FEH
            JR NZ,CO_2
            LD A,(HL)             ; a lista elölről
            INC HL
            LD H,(HL)
            LD L,A
            JR CO_1
CO_2:       LD C,(HL)
            INC HL
            LD (IX+6),C
            LD (IX+2),L
            LD (IX+3),H
            ADD A,A
            ADD A,LOW PATTAB
            LD L,A
            LD H,HIGH PATTAB
            LD A,(HL)
            INC L
            LD H,(HL)
            LD L,A
            JR CR_2
; ---------------------------------------------------------------------------
;  CHTICK – a makró egy lépése: (hullámlap, érték) pár képenként. 0 lap: vissza
;  ennyi bájttal. B7 = 1: az érték a lépés tizenhatoda (dobok), különben félhang
;  eltolás; B6 = 1: a hang 1/128-dal magasabb (vibrató).
;  A hangok lépése a NOTET legfelső oktávjából, oktávonként felezve adódik.
;  Be: IX. Ki: HL = lépés, A = hullámlap (némítva a csend). Változik: AF–HL.
; ---------------------------------------------------------------------------
CHTICK:     LD L,(IX+8)
            LD H,(IX+9)
CT_1:       LD A,(HL)
            INC HL
            LD C,(HL)
            OR A
            JR NZ,CT_2
            LD B,A
            SBC HL,BC
            JR CT_1
CT_2:       INC HL
            LD (IX+8),L
            LD (IX+9),H
            PUSH AF
            RLCA
            JR NC,CT_T
            LD L,C
            LD H,0
            ADD HL,HL
            ADD HL,HL
            ADD HL,HL
            ADD HL,HL
            JR CT_E
CT_T:       LD A,(IX+10)
            ADD A,C
            LD B,6
CT_O:       DEC B                 ; B = ennyiszer kell felezni
            SUB 12
            JR NC,CT_O
            ADD A,12
            ADD A,A
            ADD A,LOW NOTET
            LD L,A
            LD H,HIGH NOTET
            LD A,(HL)
            INC L
            LD H,(HL)
            LD L,A
            INC B
            JR CT_S2
CT_S:       SRL H
            RR L
CT_S2:      DJNZ CT_S
            POP AF
            PUSH AF
            BIT 6,A
            JR Z,CT_E
            LD A,L                ; DE = HL / 128
            RLA
            LD A,H
            RLA
            LD E,A
            LD D,0
            ADD HL,DE
CT_E:       POP AF
            AND 1FH
            LD B,A
            LD A,(MUTE)
            OR A
            LD A,B
            RET Z
            LD A,(IX+12)
            RET
; ---------------------------------------------------------------------------
;  MINIT – az A. zene a kezdetére: tempó és a két sorrendlista a SONGS-ból. A
;  kotta mutatója egy 0FFH bájtra áll, így az első lépés a listából indul.
;  Változik: AF, HL, IX.
; ---------------------------------------------------------------------------
MINIT:      LD HL,SONGS
            OR A
            JR Z,MI_1
            LD HL,SONGS+5
MI_1:       LD A,(HL)
            INC HL
            LD (MSPD),A
            LD A,1
            LD (MTCK),A
            LD IX,MCH1
            LD A,W_A0
            CALL MI_C
            LD A,W_B0
            LD IX,MCH2
MI_C:       LD (IX+12),A
            LD A,(HL)
            INC HL
            LD (IX+2),A
            LD A,(HL)
            INC HL
            LD (IX+3),A
            LD (IX+0),LOW MUSFF
            LD (IX+1),HIGH MUSFF
            LD (IX+4),1
            RET
; ---------------------------------------------------------------------------
;  MUSGEN – minden zene előtt: 23 hullámtábla, egyenként 256 bájt, az operációs
;  rendszer már nem használt lapjaira (0100H–0AFFH, 0C00H–18FFH). A 0BH lap
;  kimarad, ott vannak a porttükrök (M_PORT03–M_PORT06). A WTAB egy bájtja egy
;  tábla: B3–B0 a hangerő, B7–B4 a fajta: 0 négyszög 50 %, 1 négyszög 25 %
;  (ezek az 1. csatornáé, bennük a grafikus mód bitjeivel), 2 fűrész, 3 zaj,
;  4 négyszög a 2. csatornára. Az értékek a hangerő helyén, a B5–B2 biteken.
;  A hegysáv ezeken a lapokon lévő képét felülírja. Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
MUSGEN:     LD DE,0100H
            LD HL,WTAB
MG_1:       LD A,(HL)
            INC HL
            CP 0FFH
            RET Z
            NOP                   ; (kitöltés)
            NOP
            PUSH HL
            LD C,A
            LD H,0A5H             ; HL: a zaj léptetőregisztere
            AND 0FH
            LD L,A
            ADD A,A
            ADD A,A
            LD B,A                ; B = a hangerő a helyén
MG_B:       LD A,C
            AND 0F0H
            CP 20H
            JR Z,MG_SAW
            JR C,MG_SQA
            CP 30H
            JR Z,MG_NOI
            BIT 7,E
            JR MG_V
MG_SQA:     BIT 4,C
            LD A,80H
            JR Z,MG_S1
            LD A,0C0H
MG_S1:      AND E
            LD A,B
            JR Z,MG_S2            ; a hullám első fele vagy negyede
            XOR A
MG_S2:      LD L,A
            LD A,(M_PORT06)
            AND 0C0H
            OR 02H                ; GRAPHICS 16 marad
            OR L
            JR MG_W
MG_SAW:     PUSH BC
            LD A,E                ; (E / 16) * (hangerő + 1) / 16
            RRCA
            RRCA
            RRCA
            RRCA
            AND 0FH
            LD L,A
            LD A,C
            AND 0FH
            LD B,A
            INC B
            XOR A
MG_S3:      ADD A,L
            DJNZ MG_S3
            POP BC
            RRCA
            RRCA
            AND 3CH
            JR MG_W
MG_NOI:     ADD HL,HL             ; 16 bites léptetőregiszter
            JR NC,MG_N1
            LD A,L
            XOR 2DH
            LD L,A
MG_N1:      BIT 7,H
MG_V:       LD A,B
            JR Z,MG_W
            XOR A
MG_W:       LD (DE),A
            INC E
            JR NZ,MG_B
            INC D
            LD A,D
            CP HIGH M_PORT03
            JR NZ,MG_2
            INC D                 ; a porttükrök lapja kimarad
MG_2:       POP HL
            JR MG_1
; ---------------------------------------------------------------------------
;  OP_CLIP – a FITS vége: ha a két autó egymás mellett sem fér el, a távolabbi
;  képe a közelebbi tetejénél véget ér. Be: mint az OP_COL. Ki: carry = 1, ha
;  maradt belőle látható sor. Változik: AF, HL.
; ---------------------------------------------------------------------------
OP_CLIP:    CALL OP_COL
            RET C
            DEC L
            DEC L                 ; a közelebbi O_NT-je
            LD A,(IX+O_NT)
            SUB (HL)
            RET NC                ; nem látszik ki fölötte
            NEG                   ; a látható sorok; a NEG carryt ad
            LD (IX+O_NR),A
            RET
            DS 5900H-$
; =============================================================================
;  A PÁLYÁK ALAPRAJZA (tools/terkep.js): (x, y) képpont 4 csíkpáronként, 0FFH;
;  utána a rajtvonal három pontja, 0FFH. A 4. és az 5. pályáé a MAP4-nél és a MAP5-nél áll.
; =============================================================================
MAP1:       DB 0EH,15H,0DH,15H,0DH,15H,0CH,15H,0BH,15H,0AH,15H,0AH,14H,09H,14H
            DB 08H,13H,08H,12H,07H,11H,06H,10H,06H,0FH,06H,0EH,05H,0DH,05H,0BH
            DB 05H,0AH,05H,09H,05H,07H,05H,06H,05H,05H,06H,04H,07H,03H,07H,03H
            DB 08H,02H,09H,02H,0AH,02H,0AH,02H,0BH,02H,0CH,02H,0DH,02H,0DH,02H
            DB 0EH,02H,0FH,02H,0FH,02H,10H,02H,11H,02H,12H,02H,12H,02H,13H,02H
            DB 13H,02H,14H,03H,14H,03H,14H,04H,15H,04H,15H,04H,15H,05H,15H,06H
            DB 16H,06H,16H,07H,16H,07H,16H,08H,17H,08H,17H,08H,18H,08H,19H,08H
            DB 19H,08H,1AH,08H,1BH,08H,1CH,07H,1CH,07H,1DH,06H,1EH,06H,1FH,06H
            DB 20H,06H,20H,05H,21H,06H,21H,06H,22H,06H,22H,07H,22H,07H,22H,08H
            DB 22H,08H,22H,09H,22H,09H,22H,0AH,22H,0AH,22H,0BH,21H,0BH,21H,0CH
            DB 21H,0CH,20H,0DH,20H,0DH,1FH,0EH,1FH,0EH,1FH,0FH,1FH,0FH,1EH,10H
            DB 1EH,10H,1EH,11H,1EH,11H,1EH,12H,1EH,12H,1EH,13H,1DH,13H,1DH,13H
            DB 1CH,14H,1CH,14H,1BH,13H,1AH,13H,19H,13H,19H,13H,18H,13H,17H,13H
            DB 17H,13H,16H,13H,15H,13H,15H,13H,15H,14H,14H,14H,14H,14H,13H,15H
            DB 12H,15H,12H,15H,11H,15H,11H,15H,10H,15H,0FH,15H,0FH,15H,0EH,15H
            DB 0FFH,0EH,14H,0EH,15H,0EH,16H,0FFH
MAP2:       DB 1AH,02H,1BH,02H,1BH,02H,1CH,03H,1CH,03H,1DH,03H,1DH,04H,1EH,04H
            DB 1EH,05H,1EH,05H,1EH,06H,1FH,06H,1EH,07H,1EH,08H,1EH,08H,1EH,09H
            DB 1EH,09H,1DH,0AH,1DH,0AH,1DH,0BH,1CH,0BH,1CH,0BH,1BH,0CH,1BH,0CH
            DB 1BH,0DH,1AH,0DH,1AH,0EH,1AH,0EH,1AH,0FH,1AH,0FH,19H,10H,19H,11H
            DB 19H,11H,19H,12H,19H,12H,19H,13H,19H,14H,18H,14H,18H,15H,18H,15H
            DB 17H,15H,17H,15H,16H,15H,16H,15H,15H,15H,15H,15H,14H,15H,14H,14H
            DB 13H,14H,13H,14H,13H,13H,12H,13H,12H,12H,11H,12H,11H,11H,11H,11H
            DB 10H,10H,10H,10H,0FH,10H,0FH,0FH,0EH,0FH,0EH,0FH,0DH,0FH,0DH,0FH
            DB 0CH,0FH,0CH,0FH,0BH,0EH,0BH,0EH,0BH,0DH,0AH,0DH,0AH,0CH,0AH,0CH
            DB 09H,0BH,09H,0AH,09H,0AH,09H,09H,09H,08H,09H,08H,09H,07H,08H,06H
            DB 09H,06H,09H,05H,09H,04H,09H,04H,0AH,03H,0AH,03H,0AH,02H,0BH,02H
            DB 0CH,02H,0CH,02H,0DH,02H,0DH,02H,0EH,02H,0EH,03H,0FH,03H,0FH,03H
            DB 10H,03H,10H,03H,11H,03H,11H,03H,12H,03H,12H,03H,13H,03H,13H,02H
            DB 14H,02H,15H,02H,15H,02H,16H,02H,16H,02H,17H,02H,17H,02H,18H,02H
            DB 18H,02H,19H,02H,19H,02H,1AH,02H,1AH,02H,0FFH,1AH,01H,1AH,02H,1AH
            DB 03H,0FFH
MAP3:       DB 09H,08H,09H,09H,09H,09H,09H,0AH,09H,0AH,09H,0BH,09H,0CH,09H,0CH
            DB 08H,0DH,08H,0EH,07H,0EH,07H,0FH,06H,0FH,06H,10H,06H,11H,06H,11H
            DB 06H,12H,06H,12H,07H,13H,07H,13H,08H,13H,08H,13H,09H,13H,09H,13H
            DB 0AH,14H,0AH,14H,0BH,14H,0BH,15H,0BH,15H,0CH,15H,0DH,15H,0DH,15H
            DB 0EH,15H,0EH,14H,0FH,14H,10H,13H,10H,12H,11H,12H,12H,12H,12H,12H
            DB 13H,12H,13H,12H,14H,12H,14H,12H,15H,13H,15H,13H,15H,14H,16H,14H
            DB 16H,15H,16H,15H,17H,15H,17H,15H,18H,15H,18H,15H,19H,15H,1AH,15H
            DB 1AH,14H,1BH,14H,1CH,14H,1CH,14H,1DH,14H,1DH,13H,1EH,13H,1FH,12H
            DB 1FH,11H,1FH,10H,20H,0FH,20H,0EH,21H,0DH,21H,0BH,21H,0AH,21H,09H
            DB 21H,08H,21H,06H,20H,05H,20H,04H,1FH,03H,1EH,02H,1DH,02H,1CH,02H
            DB 1BH,02H,1BH,02H,1AH,02H,19H,02H,18H,02H,17H,03H,17H,03H,16H,03H
            DB 15H,03H,14H,03H,13H,02H,12H,02H,11H,02H,10H,02H,0FH,02H,0EH,02H
            DB 0EH,02H,0DH,02H,0CH,03H,0CH,03H,0BH,04H,0BH,04H,0AH,05H,0AH,06H
            DB 0AH,06H,0AH,07H,09H,08H,09H,08H,0FFH,08H,08H,09H,08H,0AH,08H,0FFH
            DS 5C00H-$
; LVTAB: nehézségenként (EASY, MEDIUM, HARD) a rajtrács hét helyének tempója,
; kanyarhátránya és az az előny csíkpárban, amelynél lassítani kezd.
LVTAB:      DB 0DAH,09H,06H,0D5H,0CH,05H,0D0H,0FH,05H,0CCH,12H,04H,0C7H,15H,04H,0C2H,19H,03H,0BEH,1CH,03H
            DB 0EAH,00H,0EH,0E5H,03H,0AH,0DFH,06H,08H,0DAH,09H,07H,0D4H,0DH,06H,0CFH,11H,05H,0C9H,15H,04H
            DB 0F0H,0F8H,15H,0EDH,0FAH,11H,0E9H,0FEH,0DH,0E5H,01H,0AH,0E0H,05H,09H,0DCH,09H,08H,0D7H,0DH,07H
            DS 5C40H-$
; DNAMES: a versenyzők: szín, 10 jeles név, 0FFH. Az utolsó a játékos. A szín a
; névé és a térképpöttyé. A játékos csapattársáé a térképen sötétebb (TB_COL).
DNAMES:     DB 0FFH,0BH,26H,0AH,0DH,20H,0CH,0FH,1AH,0AH,0AH,0FFH   ; S. BUEMI
DNAME2:     DB 0FCH,12H,26H,0AH,0EH,20H,0DH,1AH,16H,15H,0AH,0FFH   ; R. KUBICA
DNAME3:     DB 0CH,15H,26H,0AH,19H,1AH,11H,21H,1AH,1CH,15H,0FFH   ; A. GIOVINA
DNAME4:     DB 0FFH,0DH,26H,0AH,10H,15H,12H,1FH,13H,0CH,14H,0FFH   ; B. HARTLEY
DNAME5:     DB 0F0H,1DH,26H,0AH,19H,20H,1AH,17H,1AH,0AH,0AH,0FFH   ; P. GUIDI
DNAME6:     DB 0FCH,0EH,26H,0AH,0CH,0BH,1FH,12H,0CH,0AH,0AH,0FFH   ; K. ESTRE
DNAME7:     DB 0F0H,1BH,26H,0AH,16H,15H,13H,15H,17H,11H,0AH,0FFH   ; J. CALADO
DNAME8:     DB 0CCH,14H,11H,20H,0AH,0AH,0AH,0AH,0AH,0AH,0AH,0FFH   ; YOU
; CARINI: a hét ellenfél induló adatai, 32 bájt autónként; minden verseny előtt a
; CARS-ba másolódnak (CARRST); a pilóták a SORSOL után cserélnek helyet. Mezők: lásd az O_ állandókat. Csapatok: vörös, zöld, fehér, sárga.
CARINI:     DB 00H,1AH,04H,00H,00H,00H,02H,02H,0EAH,0FFH,84H,0EAH,00H,0EH,00H,00H   ; S. BUEMI, fehér
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
CARIN2:     DB 00H,1AH,03H,00H,00H,00H,1EH,1EH,0E5H,0FFH,0F0H,0F0H,03H,0AH,00H,00H   ; R. KUBICA, sárga
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
CARIN3:     DB 00H,0ECH,01H,00H,00H,00H,02H,02H,0DFH,0FFH,18H,0E4H,06H,08H,00H,00H   ; A. GIOVINA, vörös
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
CARIN4:     DB 00H,00H,01H,00H,00H,00H,1EH,1EH,0DAH,0FFH,84H,0EAH,09H,07H,00H,00H   ; B. HARTLEY, fehér
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
CARIN5:     DB 00H,00H,0FFH,0FFH,00H,00H,1EH,1EH,0D4H,0FFH,00H,40H,0DH,06H,00H,00H   ; P. GUIDI, zöld
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
CARIN6:     DB 00H,00H,0FEH,0FFH,00H,00H,02H,02H,0CFH,0FFH,0F0H,0F0H,11H,05H,00H,00H   ; K. ESTRE, sárga
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
CARIN7:     DB 00H,00H,0FDH,0FFH,00H,00H,1EH,1EH,0C9H,0FFH,00H,40H,15H,04H,00H,00H   ; J. CALADO, zöld
            DB 00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H,00H
; ESELY: pályánként a három esélyes sorszáma (0–6, a DNAMES sorrendjében).
ESELY:      DB 03H,01H,02H
            DB 04H,02H,05H
            DB 00H,02H,04H
            DB 01H,03H,06H
            DB 05H,00H,03H
; KEPEK: pilótánként a csapata színének képkészlete.
KEPEK:      DW 0EA84H,0F0F0H,0E418H,0EA84H,4000H,0F0F0H,4000H
            DS 5DA0H-$

; =============================================================================
;  SORSOL – a gyorsasági sorrend kisorsolása minden verseny előtt
;  Az ellenfelek helye, tempója és sávja a rajtrács helyeihez tartozik (CARINI,
;  LVTAB): az első helyről induló a leggyorsabb. Itt dől el, melyik helyre ki
;  ül. Az első helyre a pálya három esélyese (ESELY) közül kerül valaki, a
;  többi hat helyre a többiek, egyforma eséllyel (Fisher–Yates-keverés).
;  Ki: SORP = helyenként a pilóta sorszáma, a 8. mindig a játékos;
;      SORN = a DNAMES rekeszei ebben a sorrendben (név, szín);
;      a hét autó O_IMG mezője; A = LEVEL (az LT_LEV folytatásához).
;  A véletlent az R regiszter adja: az indítógomb lenyomásának pillanatától
;  függ. A SEED a versenyek közt megmarad. Változik: AF, BC, DE, HL.
; =============================================================================
SORSOL:     LD HL,(SEED)
            LD A,R
            XOR L
            LD L,A
            OR H
            JR NZ,SO_0            ; a 0 magból mindig 0 lenne
            INC L
SO_0:       LD (SEED),HL
; --- Kiinduló sorrend: 0–6 az ellenfelek, 7 a játékos.
            LD HL,SORP
            XOR A
SO_1:       LD (HL),A
            INC L
            INC A
            CP 8
            JR NZ,SO_1
; --- Az egyik esélyes és a 0. sorszámú pilóta helyet cserél.
            LD A,3
            CALL SO_RND
            LD HL,TRKNO
            ADD A,(HL)
            ADD A,(HL)
            ADD A,(HL)            ; 3 * pálya + 0, 1 vagy 2
            ADD A,LOW ESELY
            LD L,A
            LD H,HIGH ESELY
            LD A,(HL)             ; az esélyes sorszáma
            LD HL,SORP
            LD (HL),A
            ADD A,L
            LD L,A
            LD (HL),0             ; ha ő a 0. pilóta, ez is helyes
; --- A többi hat hely: a B. hely (6-tól 1-ig) az 1–B. helyek egyikével cserél.
            LD B,6
SO_2:       LD A,B
            CALL SO_RND           ; 0 … B-1
            ADD A,LOW SORP+1
            LD L,A
            LD H,HIGH SORP
            LD D,H
            LD A,B
            ADD A,LOW SORP
            LD E,A
            LD A,(DE)
            LD C,(HL)
            LD (HL),A
            LD A,C
            LD (DE),A
            DJNZ SO_2
; --- A nevek és a színek a sorsolt sorrendben.
            LD DE,SORN
            LD HL,SORP
SO_3:       LD A,(HL)
            PUSH HL
            LD L,A
            ADD A,A
            ADD A,L
            ADD A,A
            ADD A,A               ; 12 * sorszám
            ADD A,LOW DNAMES
            LD L,A
            LD H,HIGH DNAMES
            LD BC,12
            LDIR
            POP HL
            INC L
            LD A,L
            CP LOW SORP+8
            JR NZ,SO_3
; --- Az autók képkészlete: a pilóta csapatának színe.
SO_KEP:     LD HL,SORP
            LD DE,CARS+O_IMG
SO_4:       LD A,(HL)
            INC L
            PUSH HL
            ADD A,A
            ADD A,LOW KEPEK
            LD L,A
            LD H,HIGH KEPEK
            LD A,(HL)
            LD (DE),A
            INC E
            INC L
            LD A,(HL)
            LD (DE),A
            POP HL
            LD A,E
            ADD A,31              ; a következő autó; a 7. után átfordul
            LD E,A
            JR NC,SO_4
            LD A,(LEVEL)
            RET
; --- SO_RND: álvéletlen szám 0 és A-1 között. A SEED 16 bites xorshift lépése
;     (7, 9, 8): 65535 lépés után ismétlődik. Az eredmény a felső bájt és az A
;     szorzatának felső bájtja. Be: A = 1–255. Marad: B, C. Változik: A, DE, HL.
SO_RND:     PUSH BC
            LD B,A
            LD HL,(SEED)
            LD A,H
            RRA
            LD A,L
            RRA
            XOR H
            LD H,A
            LD A,L
            RRA
            LD A,H
            RRA
            XOR L
            LD L,A
            XOR H
            LD H,A
            LD (SEED),HL
            LD E,H
            LD D,0
            LD H,D
            LD L,D
SR_1:       ADD HL,DE
            DJNZ SR_1
            LD A,H
            POP BC
            RET

; =============================================================================
;  LEKÖRÖZÉS – az autók távolsága mindig a pálya mentén legközelebbi
;  Egy autó 0–3. bájtja a játékostól mért, fél körnél nem nagyobb távolság, az
;  O_KOR mező pedig, hogy ezen felül hány körrel van előbbre (1 = lekörözött,
;  0FFH = mi köröztük le). A teljes távolság = távolság + O_KOR * LAPLEN. Így a
;  kirajzolás, az ütközés és a sávválasztás a lekörző autókkal is működik, mert
;  csak a közeli távolságot nézi; a helyezés, a kör- és a célidő a teljeset.
;
;  KORVALT – az AIGATE vége. Előbb az OPPLAP, utána ha a most döntő autó
;  messzebb van fél körnél, egy teljes kör átkerül az O_KOR-ba vagy vissza. A
;  következő célvonala (STAT +0) ugyanennyivel változik, így az OPPLAP-nak nem
;  kell az O_KOR-ral számolnia. A NAHEAD és a RANKO együtt lép: ez nem előzés.
;  Be: IX = autó. Változik: AF, BC, DE, HL.
; =============================================================================
KORVALT:    CALL OPPLAP
            LD L,(IX+2)           ; egész csíkpárok, előjelesen
            LD H,(IX+3)
            LD DE,(LAPLEN)
            LD B,D
            LD C,E
            SRL B                 ; BC = fél kör
            RR C
            BIT 7,H
            JR NZ,KV_M
            SCF
            SBC HL,BC
            RET C                 ; legfeljebb fél körrel előttünk
            INC HL
            ADD HL,BC
            OR A
            SBC HL,DE             ; innen a másik irányban van közelebb
            INC (IX+O_KOR)
            XOR A
            SUB E
            LD E,A
            SBC A,A
            SUB D
            LD D,A                ; DE = -körhossz
            LD C,0FFH             ; eggyel kevesebb autó van előttünk
            JR KV_T
KV_M:       ADD HL,BC
            RET C                 ; legfeljebb fél körrel mögöttünk
            OR A
            SBC HL,BC
            ADD HL,DE
            DEC (IX+O_KOR)
            LD C,1
KV_T:       LD (IX+2),L
            LD (IX+3),H
            PUSH IX
            POP HL
            LD H,HIGH STAT        ; a következő célvonala
            LD A,(HL)
            ADD A,E
            LD (HL),A
            INC L
            LD A,(HL)
            ADC A,D
            LD (HL),A
            LD HL,NAHEAD
            LD A,(HL)
            ADD A,C
            LD (HL),A
            INC L                 ; KANY: innen az OPPKOR is számol
            LD (HL),1
            LD HL,RANKO
            LD A,(HL)
            ADD A,C
            LD (HL),A
            RET
; ---------------------------------------------------------------------------
;  OPPKOR – az OPPS hívja a hét autó léptetése után: a helyezés javítása
;  Az OPPS a közeli távolság előjele szerint számolt. Aki körrel előbbre van, az
;  akkor is előttünk áll a versenyben, ha éppen mögöttünk jön; akit lekörözünk,
;  az akkor sem, ha előttünk látszik. A nyers szám a NAHEAD-be kerül: ennek a
;  változása jelzi a SOUND-nak, hogy valaki elhaladt mellettünk. Utána AIGATE.
;  Változik: AF, BC, DE, HL, IX.
; ---------------------------------------------------------------------------
OPPKOR:     LD HL,RANK
            LD A,(HL)
            LD (NAHEAD),A
            LD C,A
            LD A,(KANY)
            OR A
            JP Z,AIGATE           ; még senki sem volt fél körnél messzebb
            LD HL,CARS+O_KOR
            LD B,7
OK_1:       LD A,(HL)
            OR A
            JR Z,OK_N             ; velünk egy körben van
            LD E,A
            LD A,L
            SUB O_KOR-3
            LD L,A
            LD D,(HL)             ; 0 = előttünk, 0FFH = mögöttünk jön
            ADD A,O_KOR-3
            LD L,A
            LD A,C
            SUB D                 ; + 1, ha mögöttünk jön: ő nem volt benne
            BIT 7,E
            JR Z,OK_S
            DEC A                 ; lekörözött: semmiképp sincs előttünk
OK_S:       LD C,A
OK_N:       LD A,L
            ADD A,32
            LD L,A
            DJNZ OK_1
            LD A,C
            LD (RANK),A
            JP AIGATE
; --- KORAD: HL = HL + A * LAPLEN, A előjeles. Változik: AF, DE.
KORAD:      OR A
            RET Z
            LD DE,(LAPLEN)
            JP M,KA_M
KA_P:       ADD HL,DE
            DEC A
            JR NZ,KA_P
            RET
KA_M:       OR A
            SBC HL,DE
            INC A
            JR NZ,KA_M
            RET
; --- PK_KOR: a PARK eleje. Be: HL = DIST + közeli távolság. Ki: DE = az autó
;     teljes útja a rajttól, HL = PARKB. Változik: AF.
PK_KOR:     LD A,(IX+O_KOR)
            CALL KORAD
            EX DE,HL
            LD HL,(PARKB)
            RET
; --- AI_KOR: a felzárkózási fék csak a velünk egy körben lévőkre vonatkozik. Ki:
;     A = a távolság előjele, lekörzőnél és lekörözöttnél 80H, azaz „mögöttünk”.
AI_KOR:     LD A,(IX+O_KOR)
            OR A
            LD A,(IX+3)
            RET Z
            LD A,80H
            RET
; --- AI_QK: a másik autó sebessége a követéshez. Aki más körben jár (például a
;     célvonal után már parkol), az nem tartja fel ezt az autót: 0FFH.
;     Be: HL = a másik autó + 1, IX = ez az autó. Ki: A. Minden más marad.
AI_QK:      PUSH HL
            LD A,L
            ADD A,O_KOR-1
            LD L,A
            LD A,(HL)
            SUB (IX+O_KOR)
            JR NZ,QK_N
            LD A,L
            SUB O_KOR-O_SPD-1
            LD L,A
            LD A,(HL)
            POP HL
            RET
QK_N:       LD A,0FFH
            POP HL
            RET
; ---------------------------------------------------------------------------
;  FIN2 – a FINISH vége: az ellenfelek teljes távolságának mentése a STAT
;  +9…+11 bájtjaira (törtrész, egész csíkpárok). Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
FIN2:       LD DE,CARS+1
            LD B,7
F2_1:       LD A,(DE)
            LD C,A                ; törtrész
            INC E
            LD A,(DE)
            LD L,A
            INC E
            LD A,(DE)
            LD H,A
            PUSH DE
            LD A,E
            ADD A,O_KOR-3
            LD E,A
            LD A,(DE)
            CALL KORAD
            POP DE
            EX DE,HL              ; DE = egész csíkpárok
            LD A,L
            ADD A,6
            LD L,A
            LD H,HIGH STAT
            LD (HL),C
            INC L
            LD (HL),E
            INC L
            LD (HL),D
            LD A,L
            ADD A,22              ; a következő autó + 1
            LD E,A
            LD D,HIGH CARS
            DJNZ F2_1
            RET

; =============================================================================
;  A VERSENY VÉGE A JÁTÉKOS NÉLKÜL – mind a hét ellenfél célba ért
;  A játékos ekkor az utolsó helyen végzett. Célideje nincs: a RACET 0FFFEH lesz,
;  ez jelzi a többi rutinnak is ezt az esetet, és a táblázat ezért teszi a
;  végére. A program megállítja az autót, utána jön az eredmény. 2026-12-17 óta csak akkor, ha a játékos
;  autója már legalább 5 mp-ig áll (CD_ALL); ha halad, a játékos célba érhet, és a saját idejével a 8. lesz.
;  Határ: 9:59.04 versenyidőnél ekkor is vége (CD_ALL).
;
;  CK_DNF – a CLOCK hívja verseny közben. Ki: HL = LAPT, ha megy tovább a
;  verseny. Ha a játékos éppen most ért be ő is, a NEWLAP dönt a szokott módon.
;  Változik: AF, HL; a verseny végén minden.
; =============================================================================
AUTOP2:     LD A,(RACET+1)        ; a KEYS innen megy az AUTOP-ra
            INC A
            JP NZ,AUTOP
            JP AP_2               ; a játékos nem ért célba
CK_DNF:     CALL CD_ALL           ; Z: vége, HL = LAP
            JR Z,CD_GO
            LD HL,(LAPT)
            RET
            DS 5F63H-$
CD_GO:      POP DE                ; a CLOCK folytatása elmarad
            INC (HL)              ; a HU_LAP célba érés után eggyel kevesebbet ír
            LD HL,0FFFEH
            LD (RACET),HL
            LD A,2
            LD (RSTATE),A
            LD A,8
            LD (FINR),A           ; az utolsó hely
            LD A,5                ; céldallam
            CALL FINPK
            JP CK_6
; --- PT_X: a PTIME eleje. Ha nincs idő (0FF00H fölött), „-:--.--” kerül ki.
PT_X:       LD A,H
            INC A
            JR Z,PT_N
            PUSH DE
            LD DE,LDIG
            JP PT_1
PT_N:       LD HL,TX_NIDO
            JP PRINT
; --- RS_TX: a RESULT feliratai; ha a játékos nem ért célba, a FINISH! helyén
;     pirossal RACE OVER áll. Be: HL = TX_RES.
RS_TX:      CALL TEXTS
            LD A,(RACET+1)
            INC A
            RET NZ
            LD HL,TX_OVER
            JP TEXTS
; ---------------------------------------------------------------------------
;  SN_ADV – a SOUND hívja: a futó effekt a következő lépésére áll. Az előzés
;  (2.) minden lépése két tv képig szól, így a hosszú, elhalkuló süvítés is
;  elfér az FXTAB egyetlen lapján. Be: HL = FXP, E = a következő lépés címe, C és
;  A = a mostani lépés két bájtja. Ki: DE = a lépés, A = D. Változik: F.
; ---------------------------------------------------------------------------
SN_ADV:     LD D,A
            DEC L                 ; FXPRI
            LD A,(HL)
            INC L
            CP 2
            JR NZ,SA_1
            LD A,(HPH)            ; képenként eggyel nő
            RRCA
            JR C,SA_2
SA_1:       LD (HL),E
SA_2:       LD E,C
            LD A,D
            RET
; --- „-:--.--” jelkódjai; a RACE OVER felirat (88. tv sor, 12. bájt, piros).
TX_NIDO:    DB 28H,25H,28H,28H,26H,28H,28H,0FFH
TX_OVER:    DB 0CH,96H,0CCH,12H,15H,16H,0CH,0AH,11H,21H,0CH,12H,0FFH
TX_OVERV:   DB 00H,00H
; --- AP_2: a vezetés, ha a verseny a játékos nélkül ért véget. A célvonal előtti
;     utolsó 30 csíkpáron az AUTOP gurítja be a 8. helyre, máshol csak fékez.
AP_2:       LD HL,(PARKB)
            LD DE,(DIST)
            OR A
            SBC HL,DE
            LD A,H
            OR A
            JR NZ,AP_3
            LD A,L
            CP 50                 ; 19 + 31: a PARKB a vonal után van
            JP C,AUTOP
AP_3:       LD C,04H
            RET
; --- HL_LAP: a HU_LAP hívja célba érés után. Be: C = LAP - 1. Ki: C = a kiírandó
;     kör, legfeljebb LAPS (a beguruló autó még átmehet a vonalon), A = FINR.
HL_LAP:     LD A,(LAPS)
            CP C
            JR NC,HX_1
            LD C,A
HX_1:       LD A,(FINR)
            RET
; =============================================================================
;  IVKER – az OPPAI eleje: milyen ívben jár éppen a döntő autó
;  Nincs autónkénti szakaszszámláló és külön táblázat: a keresés a játékos
;  szakaszától indul, és a pályatáblában (hossz, szint párok) lép előre vagy hátra,
;  amíg az autó távolsága el nem fogy. Fél körnél messzebb senki sincs, a képen
;  látható autókhoz 1–3 lépés elég.
;  Előtte a FEKM, a felzárkózási lassítás felső határa egy lépést közelít a
;  céljához: a játékos sebessége mínusz a szakaszán elérhető sebesség (CVTAB)
;  fele, 0 és 60 között. Aki ennél lassabban megy, ahhoz senki sem igazodik; a
;  képenkénti egy lépés miatt nincs hirtelen váltás.
;  Be: IX = autó. Ki: A = a szakasz görbületi szintje. Változik: F, BC, DE, HL.
; =============================================================================
IVKER:      LD A,(CTARG)
            CALL IV_CV
            SRL A
            LD C,A                ; az elérhető sebesség fele
            LD A,(SPD+1)
            SUB C
            JR NC,IV_1
            XOR A
IV_1:       CP 60
            JR C,IV_2
            LD A,60               ; kb. 80 km/h
IV_2:       LD HL,FEKM
            CP (HL)
            JR Z,IV_POS
            INC (HL)              ; az INC nem bántja a carry-t
            JR NC,IV_POS
            DEC (HL)              ; a cél kisebb: összesen -1
            DEC (HL)
; --- CA = ennyi csíkpárral jár előrébb a játékosnál, a csíkpáron belüli helyekkel
IV_POS:     LD A,(POS+1)
            ADD A,(IX+1)
            LD A,(IX+2)
            ADC A,0
            LD C,A
            LD A,(IX+3)
            ADC A,0
            LD HL,(TRKPTR)        ; a játékos utáni szakasz
            OR A
            LD A,C
            JR NZ,IV_BE           ; mögöttünk jár
            LD DE,(TRKREM)
            SUB E
            JR C,IV_SAJ           ; a játékos szakaszában van
IV_F:       LD C,A
            LD A,(HL)
            OR A
            JR NZ,IV_G
            LD HL,(TRKBASE)       ; 0 = a kör vége: elölről
            LD A,(HL)
IV_G:       LD E,A
            LD A,C
            SUB E
            INC HL
            JR C,IV_HL            ; ebben a szakaszban jár
            INC HL
            JR IV_F
IV_HL:      LD A,(HL)
            RET
IV_SAJ:     LD A,(CTARG)
            RET
IV_BE:      NEG                   ; ennyi csíkpárral van mögöttünk
            DEC HL
            DEC HL                ; a játékos szakasza
            LD C,A
            LD A,(TRKREM)
            LD B,A
            LD A,(HL)
            SUB B
            LD B,A                ; ennyit tett meg belőle a játékos
            LD A,C
            JR C,IV_R
            SUB B
            JR C,IV_SAJ
            JR Z,IV_SAJ
            JR IV_B
IV_R:       SUB B                 ; a rajtrácson a játékos még a vonal előtt áll
IV_B:       LD C,A
            LD A,(TRKBASE)        ; az öt pálya táblája egy lapon van
            CP L
            JR NZ,IV_D
IV_E:       LD A,(HL)             ; az első szakasz előtt az utolsó van
            OR A
            JR Z,IV_D
            INC L
            INC L
            JR IV_E
IV_D:       DEC L
            DEC L
            LD A,C
            SUB (HL)
            JR C,IV_V
            JR NZ,IV_B
IV_V:       INC HL
            LD A,(HL)
            RET
; --- IV_CV: egy szint kanyarsebessége. Be: A = szint. Ki: A. Változik: F, HL.
IV_CV:      SUB STRAIGHT
            JR NC,IV_A
            NEG
IV_A:       RRCA
            RRCA
            AND 0FH
            ADD A,LOW CVTAB
            LD L,A
            LD H,HIGH CVTAB
            LD A,(HL)
            RET
; --- AI_FEK: a lassítás alkalmazása. Be: A = a kívánt lassítás, B = célsebesség.
;     Ki: A = B mínusz a lassítás, amely legfeljebb FEKM. Változik: F, C.
AI_FEK:     LD C,A
            LD A,(FEKM)
            CP C
            JR NC,AF_1
            LD C,A
AF_1:       LD A,B
            SUB C
            RET
; =============================================================================
;  KBD – a KEYS folytatása: a billentyűzet, a féktartás számlálója és a célba érés
;  utáni önműködő vezetés. Az A, D, W, S ugyanazt a bitet állítja, mint a botkormány
;  bal, jobb, fel és le iránya. A W a 2. sorban van (B2), a többi a 4.-ben: A = B6,
;  S = B2, D = B1. Az A és az S oszlopa egybeesik a botkormány bitjeivel.
;  Be: A, C = a két botkormánysor (0 = aktív), B = a 8. sor kiválasztó bájtja.
;  Ki: C mint a KEYS-nél; GASK = ugyanez; FEKN = hány képe tart a fékezés (legfeljebb
;  FEKH); gáz mellett, 24 egység (34 km/h) alatt és a célba érés után 0.
;  Változik: AF, B, HL.
;  Ellenőrzött (könyv, képről): tvc-keyboard.md 4.1.
; =============================================================================
KBD:        AND C                 ; 0, ha bármelyik botkormányon aktív
            CPL                   ; innen 1 = lenyomva
            LD C,A
            LD A,B
            XOR 0AH               ; 8. sor helyett a 2.
            OUT (PORT_ROW),A
            NOP                   ; beállási idő
            NOP
            IN A,(PORT_KEY)
            BIT 2,A
            JR NZ,KB_1
            SET 1,C               ; W: gáz
KB_1:       LD A,B
            XOR 0CH               ; 8. sor helyett a 4.
            OUT (PORT_ROW),A
            NOP
            NOP
            IN A,(PORT_KEY)
            CPL
            LD B,A
            AND 44H               ; A: balra, S: fék
            OR C
            LD C,A
            BIT 1,B
            JR Z,KB_2
            SET 5,C               ; D: jobbra
KB_2:       LD HL,FEKN
            LD A,(RSTATE)
            CP 2
            JR Z,KB_F
            BIT 1,C
            JR NZ,KB_N            ; gáz mellett a fék hatástalan
            BIT 2,C
            JR Z,KB_N
            LD A,(SPD+1)
            CP 24
            JR C,KB_N
            LD A,(HL)
            CP FEKH
            JR Z,KB_V
            INC (HL)
KB_V:       INC L                 ; GASK
            LD (HL),C
            RET
KB_N:       LD (HL),0
            JR KB_V
KB_F:       LD (HL),0             ; célba érés után a program vezet
            CALL AUTOP2
            LD A,C
            LD (GASK),A
            RET
; ---------------------------------------------------------------------------
;  SN_GAZ – a motorhang szünetei és a gumicsúszás
;  Gáz és fék nélkül, valamint álló autónál minden második képen 0 a hangerő, így a
;  hang 25-ször szakad meg másodpercenként: pöfögő kipufogó. Ha a fékezés már FEKH
;  képe tart, a motor helyett a csúszó gumi sivít: a SKT nyolc értéke képenként
;  váltja egymást, és a hang a lassulással mélyül (kb. 1250–780 Hz). A magasabb rendű
;  hangokat (effektek, rázókő) ez nem érinti.
;  Be: B = sebesség, C = hangerő, (SP) = a SOUND folytatása. Ki: C, HL = ENGV; csúszás
;  közben az SN_OUT-ra megy. Változik: AF, DE.
; ---------------------------------------------------------------------------
SN_GAZ:     LD A,B
            OR A
            JR Z,SZ_P             ; áll: alapjárat
            LD A,(FEKN)
            CP FEKH
            JR Z,SKID
            LD A,(GASK)
            AND 06H               ; gáz vagy fék: folyamatos hang
            JR NZ,SZ_1
SZ_P:       LD A,(HPH)            ; képenként eggyel nő
            RRCA
            JR NC,SZ_1
            LD C,0
SZ_1:       LD HL,ENGV
            RET
SKID:       POP HL                ; a motorhang számítása kimarad
            LD A,(HPH)
            ADD A,LOW SKT
            LD L,A
            LD H,HIGH SKT
            LD A,B
            RRCA
            RRCA
            AND 3FH               ; sebesség / 4
            ADD A,(HL)
            LD E,A
            LD D,9FH              ; hangerő 9, PITCH = 0FxxH
            JP SN_OUT
; ---------------------------------------------------------------------------
;  RACE0 – az indulás vége: a változók induló értékének mentése, majd az első menü
; ---------------------------------------------------------------------------
RACE0:      LD HL,SPD             ; a változók lapja
            LD DE,VARSAV
            LD BC,256
            LDIR
            JP FOCIM
; =============================================================================
;  INDIT – a választás után: időmérő kör (QUALI = YES) vagy rögtön a START GRID
;  A sorsolás mindkét esetben itt történik. Az időmérő kör ugyanaz a MAIN, mint a
;  verseny, csak QSTAT = 1: a körszám átmenetileg 1, a játékos közvetlenül a vonal
;  mögül indul, és az ellenfelek számítása kimarad (OPPS_Q). A LIGHTS hívja, és a
;  rajtlámpával folytatja. Változik: minden, kivéve IY.
; =============================================================================
INDIT:      CALL SORSOL           ; ki milyen gyors
            LD A,(QUAL)
            OR A
            JR NZ,GRIDSC          ; NO: rögtön a rajtrács
            LD A,(LAPS)
            LD (LAPSV),A
            LD A,1
            LD (LAPS),A
            LD (QSTAT),A
            LD (RAJTH),A
            CALL SCENE
            CALL RAJTHE
            LD A,1
            LD (HBUF+3),A         ; LAP 1/1
            LD A,G_DASH
            LD (HBUF+5),A         ; helyezés még nincs
            JP LSTART
; =============================================================================
;  GRIDSC – START GRID: a verseny előtt az eredménytábla stílusában a rajtrács
;  A RAJTH. sorban a játékos áll (a SORN 7. rekesze), fölötte és alatta a többiek a
;  SORN sorrendjében. Időmérő kör után (QSTAT = 2) a nevek mellett az idők is; a
;  játékos sorát nyilak fogják közre. Közben szól a zene. Tűzre vagy szóközre az
;  induló kép újrarajzolódik (SCENE), mert a tábla az útra is rálóg, és az LSTART a
;  rajtlámpákkal folytatja. Változik: minden, kivéve IY.
; =============================================================================
GRIDSC:     LD HL,PANEL_T         ; teljes szélesség, mint az eredménytábláké, így bajnokságban azokat is elfedi
            LD DE,0B640H          ; 182 sor: a választótáblát (a 208. tv sorig) teljesen elfedi
            CALL FRAME
            LD HL,TX_GRID
            LD DE,9293H           ; 74. tv sor, 19. bájt
            LD A,(QSTAT)
            CP 2
            JR NZ,GS_1
            LD HL,TX_GRQ
            LD DE,928AH           ; idővel szélesebb: a 10. bájttól
GS_1:       PUSH DE
            CALL TB_FEL
            POP DE
            LD B,1                ; rajthely
GR_1:       PUSH BC
            PUSH DE
            LD A,(RAJTH)
            LD C,A
            LD A,B
            CP C
            JR Z,GR_P
            JR C,GR_K
            DEC A                 ; a játékos mögött eggyel kisebb a rekesz
GR_K:       DEC A
            JR GR_2
GR_P:       LD A,7
GR_2:       LD C,A                ; C = rekesz
            ADD A,A
            ADD A,C
            ADD A,A
            ADD A,A               ; 12 * rekesz; a SORN laphatáron kezdődik
            LD L,A
            LD H,HIGH SORN
            LD A,(HL)             ; az autó színe
            CALL TB_COL
            INC HL
            LD A,B
            CALL PCH
            LD A,G_DOT
            CALL PCH
            INC DE
            CALL PRINT            ; 10 jeles név
            LD A,(QSTAT)
            CP 2
            JR Z,GR_T
            LD A,E
            SUB 13                ; a jobb nyíl helye a YOU után
            LD E,A
            JR GR_N
GR_T:       INC DE
            INC DE
            INC DE
            LD A,C
            CP 7                  ; a játékos egész sora színes
            JR Z,GR_5
            LD A,0FFH
            LD (HCOL),A
GR_5:       LD A,C
            ADD A,A
            ADD A,LOW QIDO
            LD L,A
            LD H,HIGH QIDO
            LD A,(HL)
            INC L
            LD H,(HL)
            LD L,A                ; az időmérő köre
            PUSH BC
            CALL PTIME
            POP BC
GR_N:       LD A,C
            CP 7
            JR NZ,GR_4
            LD A,C_YELLOW         ; nyilak a játékos sorának két oldalán
            LD (HCOL),A
            INC DE
            LD A,G_LT
            CALL PCH
            POP DE
            PUSH DE
            DEC DE
            DEC DE
            DEC DE
            LD A,G_GT
            CALL PCH
GR_4:       POP HL
            LD BC,300H            ; 12 tv sorral lejjebb
            ADD HL,BC
            EX DE,HL
            POP BC
            INC B
            LD A,B
            CP 9
            JR NZ,GR_1
            LD A,0FFH
            LD (HCOL),A
GR_3:       CALL CSILLAG          ; a menüből jőve a cím itt is csillog; áll a kép, mint az eredménytáblánál
            CALL MENUESC
            AND 08H
            JR Z,GR_3
            CALL SCENE
            LD A,(LAPS)           ; a SCENE a kijelző „LAP n/m” részét is
            LD (HBUF+3),A         ; alaphelyzetbe tette
            CALL RAJTHE
            JP LSTART
; ---------------------------------------------------------------------------
;  RAJTHE – a nyolc autó a rajtrácsra, ha a játékos a RAJTH. helyről indul
;  A q. hely q csíkpárral van a vonal mögött; a páratlan helyek balra, a párosak
;  jobbra állnak. A távolság a játékostól RAJTH - q, de előtte az 1-nél nagyobbak
;  kissé mások (1,92; 3,1; 4,1 …), hogy a távolabbi autók képe ne takarja egymást.
;  A DIST-et és a TRKREM-et már az ST_GRID beállította. Az ellenfelek sorrendje marad.
;  Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
RAJTHE:     LD A,(RAJTH)
            LD (RANK),A
            LD (RANKO),A
            LD (NAHEAD),A
            LD (HBUF+5),A
            LD C,A
            RRA                   ; páratlan: carry = 1
            LD A,30               ; bal oldal
            JR C,RH_0
            LD A,66               ; jobb oldal
RH_0:       LD (CARPX),A
            LD HL,CARS+1
            LD B,1                ; rajthely
RH_1:       LD A,B
            CP C
            JR NZ,RH_2
            INC B                 ; ez a játékosé
RH_2:       LD A,C
            SUB B
            LD D,A                ; egész csíkpárok, előjelesen
            LD E,0                ; törtrész
            BIT 7,D
            JR NZ,RH_4            ; a játékos mögött
            CP 2
            JR C,RH_4
            LD E,1AH              ; + 0,1
            JR NZ,RH_4
            LD DE,01ECH           ; 2 helyett 1,92
RH_4:       LD (HL),E
            INC L
            LD (HL),D
            INC L
            LD A,D
            RLA
            SBC A,A               ; az előjel bájtja
            LD (HL),A
            INC L
            INC L
            INC L                 ; O_LAT, utána a kívánt sáv
            LD A,B
            RRA
            LD A,2
            JR C,RH_5
            LD A,30
RH_5:       LD (HL),A
            INC L
            LD (HL),A
            INC B
            LD A,L
            ADD A,26              ; a következő autó; a hetedik után átfordul
            LD L,A
            JR NC,RH_1
            RET
; --- ST_GRID: a SETTRK vége: a játékos RAJTH csíkpárral a vonal mögött áll. A megtett
;     út ezért -RAJTH-ról indul, és a pálya első szakasza az első körben ennyivel
;     hosszabb; így a kör számlálásához nem kell nyúlni. Be: HL = a következő szakasz.
;     Változik: AF, DE, HL.
ST_GRID:    LD (TRKPTR),HL
            LD HL,TRKREM
            LD A,(RAJTH)
            LD E,A
            LD D,0
            ADD A,(HL)
            LD (HL),A
            LD HL,0
            LD (LNPOS),HL         ; az első vonal a 0. csíkpárnál
            OR A
            SBC HL,DE
            LD (DIST),HL
            RET
; --- NR_INI: a NEWRACE eleje: a menüben a játékos az 5. helyen áll, és nincs időmérés.
NR_INI:     LD A,5
            LD (RAJTH),A
            XOR A
            LD (QSTAT),A
            JP SCENE
; --- OPPS_Q: időmérő körben nincs ellenfél: a hegysáv minden képen mehet, egy autónak
;     sincs képe, a helyezés nem változik. Máskor az OPPS. Változik: mint az OPPS-nál.
OPPS_Q:     LD A,(QSTAT)
            DEC A
            JP NZ,OPPS
            LD A,(HPART)
            LD (HGO),A
            RET
; --- MP_LEP: a térkép következő rekesze (A = C = alsó cím); időmérő körben csak a
;     játékosé, a 0. Változik: F, HL.
MP_LEP:     LD HL,MAPI
            LD A,(QSTAT)
            DEC A
            JR Z,ML_1
            LD A,(HL)
            ADD A,32
ML_1:       LD (HL),A
            LD C,A
            RET
; --- HU_Q: a helyezés jegye (B) a HBUF-ba; időmérő körben kötőjel. Változik: AF.
HU_Q:       LD A,(QSTAT)
            DEC A
            LD A,G_DASH
            JR Z,HQ_1
            LD A,B
HQ_1:       LD (HBUF+5),A
            RET
; --- PV_QU: a PNLVAL része: a körszám jegye (A, DE), majd a QUALI értéke a 144. tv
;     sorban. Változik: AF, DE, HL.
PV_QU:      CALL DIGOUT
            LD DE,0A41CH
            LD HL,TX_YES
            LD A,(QUAL)
            OR A
            JR Z,PQ_1
            LD HL,TX_NO
PQ_1:       JP PV_CH
; --- SEL_KEP: a választótábla előtt: a hegysáv befejezése, majd még hét álló kép, hogy
;     a rajtrács összes látható autója a képre kerüljön. A tábla az útra is rálóg, ezért
;     utána a választás végéig semmi sem rajzol. Változik: mint a STATIC-nál.
SEL_KEP:    CALL HILLW
            LD B,7
SK_1:       PUSH BC
            HALT
            CALL STATIC
            POP BC
            DJNZ SK_1
            RET
; =============================================================================
;  RES_Q – az autó megállt a célban. Verseny után a RESULT következik; időmérő kör
;  után a köridő táblája, az ellenfelek ideje (QIDOK), a START GRID és a rajtlámpa.
;  Változik: minden.
; =============================================================================
RES_Q:      LD A,(QSTAT)
            DEC A
            JP NZ,RESULT
            LD A,3
            LD (RSTATE),A         ; a KEYS újra a botkormányt adja
            CALL PZ_RS
            LD HL,PANEL_R
            LD DE,4634H           ; 70 sor, 52 bájt
            CALL KFRAME
            LD HL,TX_QRES
            CALL TEXTS
            LD A,C_YELLOW
            LD (HCOL),A
            LD HL,(BEST)          ; egyetlen köre volt
            LD DE,9B24H           ; 108. tv sor, 36. bájt
            CALL RESMUS           ; kiírás, és indul a zene
            LD A,0FFH
            LD (HCOL),A
RQ_1:       CALL WSTATM
            CALL MENUESC
            AND 08H
            JR Z,RQ_1
            LD A,(LAPSV)
            LD (LAPS),A           ; a verseny beállított körszáma
            LD A,2
            LD (QSTAT),A
            CALL QIDOK
            CALL GRIDSC
            JP LT_START
; ---------------------------------------------------------------------------
;  QIDOK – az ellenfelek időmérő köre és a játékos rajthelye
;  A QTAB pályánként és fokozatonként a hét hely köridejét adja (az első, majd a
;  különbségek): az ellenfelek mért, álló rajtos köre, pályánként azonos idővel
;  csökkentve, mert az időmérőn senki sem tartja fel őket. Mindegyikhez
;  QSZOR-nál kisebb véletlen számú tv kép adódik, de a sorrend marad: aki a sorsolás
;  szerint gyorsabb, az az időmérőn is elöl van, legalább 1/50 mp-cel.
;  Ki: QIDO = nyolc idő a SORN rekeszei szerint, RAJTH = 1 + a játékosnál gyorsabbak
;  száma. Változik: AF, BC, DE, HL, IX.
; ---------------------------------------------------------------------------
QIDOK:      LD A,(TRKNO)
            LD B,A
            ADD A,A
            ADD A,B
            LD HL,LEVEL
            ADD A,(HL)            ; 3 * pálya + fokozat
            ADD A,A
            ADD A,A
            ADD A,A
            LD E,A
            LD D,0
            LD IX,QTAB
            ADD IX,DE
            LD E,(IX+0)
            LD D,(IX+1)           ; DE = a leggyorsabb alapideje
            LD BC,0               ; az előző autó ideje
            LD HL,QIDO
QI_1:       PUSH HL
            PUSH DE
            LD A,QSZOR
            CALL SO_RND
            POP DE
            LD L,A
            LD H,0
            ADD HL,DE
            OR A
            SBC HL,BC
            JR Z,QI_2
            JR NC,QI_3
QI_2:       LD HL,1
QI_3:       ADD HL,BC
            LD B,H
            LD C,L
            POP HL
            LD (HL),C
            INC L
            LD (HL),B
            INC L
            LD A,(IX+2)           ; ennyivel lassabb a következő
            INC IX
            ADD A,E
            LD E,A
            JR NC,QI_4
            INC D
QI_4:       LD A,L
            CP LOW QIDO+14
            JR NZ,QI_1
            LD DE,(BEST)
            LD (HL),E
            INC L
            LD (HL),D
            LD HL,QIDO
            LD BC,0701H           ; B = 7 autó, C = rajthely
QI_5:       LD A,(HL)
            SUB E
            INC L
            LD A,(HL)
            SBC A,D
            INC L
            JR NC,QI_6            ; egyenlő időnél a játékos van elöl
            INC C
QI_6:       DJNZ QI_5
            LD A,C
            LD (RAJTH),A
            RET
; --- BA_SZ: a B_ALLAS része: a pontszám három jegyen, vezető nullák helyett szóközzel; öt
;     győzelem 125 pont. Be: A = pont, DE = videocím. Ki: DE a jelek után.
;     Változik: AF, BC, HL.
BA_SZ:      LD B,100
            LD C,10               ; a szóköz jelkódja: ez áll a vezető nulla helyén
            CALL BS_J
            LD B,10
            CALL BS_J
            JP PCH                ; az egyesek mindig kiíródnak
; --- BS_J: egy jegy: A / B. Ki: A = a maradék; az első nem nulla jegy után C = 0.
BS_J:       LD L,0
BJ_1:       SUB B
            JR C,BJ_2
            INC L
            JR BJ_1
BJ_2:       ADD A,B
            LD H,A                ; a maradék
            LD A,L
            OR A
            JR Z,BJ_3
            LD C,0                ; innen a nulla is kiíródik
BJ_3:       ADD A,C               ; a jegy, vagy nullánál a C
            CALL PCH              ; a BC és a HL megmarad
            LD A,H
            RET
            DS 63DCH-$
; Feliratok: videocím, szín, jelkódok, 0FFH; a táblák végén két 0 bájt (TEXTS). A DRIVER sor
; a 60., a FIRE OR SPACE: START a 186. tv sorban: a magasabb kerethez mindkettő fölött 6 sorral több a hely.
TX_GRID:    DB 06H,89H,0FCH,0BH,1FH,15H,12H,1FH,0AH,19H,12H,1AH,17H,0FFH   ; START GRID
TX_GR1:     DB 18H,8FH,0F3H,17H,12H,1AH,21H,0CH,12H,0FFH   ; DRIVER
TX_GR2:     DB 8CH,0AEH,0F0H,18H,1AH,12H,0CH,0AH,11H,12H,0AH,0BH,1DH,15H,16H,0CH,25H,0AH,0BH,1FH,15H,12H,1FH,0FFH   ; FIRE OR SPACE: START
TX_GRV:     DB 00H,00H
TX_GRQ:     DB 06H,89H,0FCH,0BH,1FH,15H,12H,1FH,0AH,19H,12H,1AH,17H,0FFH   ; START GRID
TX_GQ1:     DB 0FH,8FH,0F3H,17H,12H,1AH,21H,0CH,12H,0FFH   ; DRIVER
TX_GQ2:     DB 26H,8FH,0F3H,1FH,1AH,0FH,0CH,0FFH   ; TIME
TX_GQ3:     DB 8CH,0AEH,0F0H,18H,1AH,12H,0CH,0AH,11H,12H,0AH,0BH,1DH,15H,16H,0CH,25H,0AH,0BH,1FH,15H,12H,1FH,0FFH   ; FIRE OR SPACE: START
TX_GQV:     DB 00H,00H
TX_QRES:    DB 16H,96H,0FCH,1EH,20H,15H,13H,1AH,18H,14H,1AH,1CH,19H,0FFH   ; QUALIFYING
TX_QR1:     DB 0CH,9BH,0FFH,13H,15H,1DH,0AH,1FH,1AH,0FH,0CH,0FFH   ; LAP TIME
TX_QR2:     DB 8CH,0A0H,0F0H,18H,1AH,12H,0CH,0AH,11H,12H,0AH,0BH,1DH,15H,16H,0CH,25H,0AH,0BH,1FH,15H,12H,1FH,0FFH   ; FIRE OR SPACE: START
TX_QRV:     DB 00H,00H
TX_YES:     DB 14H,0CH,0BH,0FFH   ; YES
TX_NO:      DB 1CH,11H,0AH,0FFH   ; NO
; --- LP_KER: a PNLLAMP része: a rajtlámpák kerete, benne a lámpák fölött a menet neve:
;     időmérő körben (QSTAT = 1) QUALIFYING, máskor RACE. A WIPE a kerettel együtt törli.
;     Be: HL, DE, A, mint a BOX-nál. Változik: AF, BC, DE, HL.
LP_KER:     CALL BOX
            LD HL,TX_LQ
            LD A,(QSTAT)
            DEC A
            JR Z,LK_1
            LD HL,TX_LR
LK_1:       JP TEXTS
TX_LQ:      DB 16H,94H,0FCH,1EH,20H,15H,13H,1AH,18H,14H,1AH,1CH,19H,0FFH   ; QUALIFYING, 80. tv sor
            DB 00H,00H
TX_LR:      DB 1CH,94H,0FCH,12H,15H,16H,0CH,0FFH   ; RACE
            DB 00H,00H

; =============================================================================
;  BAJNOKSÁG – öt verseny egymás után, pályánként egy, összesített pontokkal
;  CHAMP a MODE beállítás (0 = CHAMPIONSHIP), BFUT az állapot: 0 = nincs bajnokság, 1–5 = ennyiedik
;  verseny. A PONT pilótánként tárolja a pontokat, mert a SORSOL a rajthelyeket
;  versenyenként újraosztja. Bajnokságnál a menüben TRKNO mindig 0, így a menü
;  térképe az első pályáé; a versenyek közt a B_ALLAS lépteti.
; =============================================================================
; --- SG_BAJ: a SELCHG része: a kijelölt sor szerinti 3 * sorszám. Ha a MODE értéke
;     CHAMPIONSHIP, a TRACK sor (1.) kimarad: fölfelé a MODE, lefelé a LAPS következik.
;     Be: HL = SELROW, C = irányok. Változik: AF.
SG_BAJ:     LD A,(HL)
            DEC A                 ; az 1. sor a TRACK
            JR NZ,SB_2
            LD A,(CHAMP)
            OR A
            JR NZ,SB_2            ; egyedi verseny: a pálya választható
            BIT 1,C
            JR Z,SB_1             ; lefelé
            LD (HL),0
            JR SB_2
SB_1:       LD (HL),2
SB_2:       LD A,(HL)
            ADD A,A
            ADD A,(HL)
            JP SG_T
; --- SG_VEG: az SG_2 vége: ha a bajnokság be van kapcsolva, a pálya az első. Utána a
;     SETTRK. Változik: AF, DE, HL.
SG_VEG:     LD A,(CHAMP)
            OR A
            JR NZ,SV_1
            LD (TRKNO),A
SV_1:       JP SETTRK
; --- PV_PAL: a PNLVAL része: a TRACK sor értéke. Be: HL = TNAMES. Ki: HL, A a PNAME-nek:
;     a pálya neve, bajnokságnál ALL 5.
PV_PAL:     LD A,(CHAMP)
            OR A
            LD A,(TRKNO)          ; a Z marad
            RET NZ
            LD HL,TX_MIND
            XOR A
            RET
; --- PV_CH: a PV_QU vége: kiírja a QUALI értékét (HL, DE), majd a MODE-ét (SINGLE
;     RACE vagy CHAMPIONSHIP) a 88. tv sorba. Változik: AF, DE, HL.
PV_CH:      CALL PRINT
            LD DE,961CH
            LD HL,TX_EGB          ; közös az égen lévő felirattal
            LD A,(CHAMP)
            OR A
            JR Z,PC_1
            LD HL,TX_RACE
PC_1:       JP PRINT
; --- B_RAJT: a LIGHTS eleje. A menüből indulva (BFUT = 0), ha a MODE CHAMPIONSHIP, elkezdődik a
;     bajnokság: 1. verseny, mindenkinek 0 pont. Utána az INDIT. Változik: minden, kivéve IY.
B_RAJT:     LD A,(CHAMP)
            OR A
            JR NZ,BR_2
            LD HL,BFUT
            LD A,(HL)
            OR A
            JR NZ,BR_2            ; a 2–5. verseny jön
            INC (HL)
            LD HL,PONT
            LD B,8
BR_1:       LD (HL),A             ; A = 0
            INC L
            DJNZ BR_1
BR_2:       JP INDIT
; --- B_PONT: a TB_ROW hívja minden kiírt sornál: a név színe (TB_COL), és a helyezésért
;     járó pont a pilótának. A BSOR-ba a befutás sorrendje kerül. Bajnokságon kívül a
;     PONT értéke közömbös, a B_RAJT nulláz. Be: A = szín, C = 7 + 32 * rekesz (a 0. rekesz a
;     játékosé), a veremben a visszatérési cím alatt B = helyezés. Változik: AF, HCOL.
B_PONT:     CALL TB_COL
            PUSH HL
            PUSH DE
            LD HL,7
            ADD HL,SP             ; DE, HL, visszatérési cím, C, B
            LD A,(HL)
            ADD A,LOW BPTAB-1
            LD E,A
            LD D,HIGH BPTAB
            LD A,(DE)
            LD D,A                ; D = a helyezés pontja
            LD A,(HL)
            ADD A,LOW BSOR-1
            LD E,A                ; E = a BSOR bájtjának alsó címe
            LD A,C
            SUB 27H
            RLCA
            RLCA
            RLCA                  ; rekesz - 1; a játékosé 7
            ADD A,LOW SORP
            LD L,A
            LD H,HIGH SORP
            LD A,(HL)             ; a pilóta sorszáma
            LD L,E
            LD H,HIGH BSOR
            LD (HL),A
            ADD A,LOW PONT
            LD L,A
            LD H,HIGH PONT
            LD A,(HL)
            ADD A,D
            LD (HL),A
            POP DE
            POP HL
            RET
BPTAB:      DB 25,18,15,12,10,8,6,4   ; pont az 1–8. helyért; egy lapon áll
; =============================================================================
;  B_ALLAS – a végeredmény után. Bajnokságon kívül a menübe megy. Bajnokságban az állás
;  táblája jön: helyezés, név, összes pont. Az első négy verseny után utána a következő
;  pálya indul (LIGHTS), az ötödik után a cím CHAMPIONSHIP FINAL RESULT, és utána a menü.
;  A sorrendet kiválasztás adja: nyolcszor a legtöbb pontú, még ki nem írt pilóta. A BSOR a
;  befutás sorrendjében áll, és egyenlőnél az előbb talált marad, ezért azonos
;  pontszámnál az utolsó versenyen jobb helyezés dönt. Változik: minden, kivéve IY.
; =============================================================================
B_ALLAS:    LD A,(BFUT)
            OR A
            JP Z,NEWRACE
            CP 5
            LD HL,TX_BALL
            JR NZ,BA_1
            LD HL,TX_BVEG
BA_1:       PUSH HL
            LD HL,PANEL_T
            LD DE,0B640H          ; 182 sor, 64 bájt: pontosan az eredménytáblán
            CALL KFRAME
            POP HL
            CALL TEXTS
            LD HL,TX_BFEJ
            CALL TEXTS
            LD DE,948DH           ; 82. tv sor, 13. bájt
            LD B,1                ; helyezés
BA_2:       PUSH BC
            PUSH DE
            PUSH DE
            PUSH BC
            LD HL,BSOR
            LD BC,0800H           ; nyolc pilóta
            LD D,C                ; az eddigi legtöbb pont
BA_3:       LD A,(HL)
            LD E,A
            INC A
            JR Z,BA_4             ; már kiírva
            LD A,E
            PUSH HL
            ADD A,LOW PONT
            LD L,A
            LD H,HIGH PONT
            LD A,(HL)
            POP HL
            CP D
            JR Z,BA_4             ; egyenlő: az előbbi marad
            JR C,BA_4
            LD D,A
            LD C,L
BA_4:       INC L
            DJNZ BA_3
            LD L,C
            LD E,(HL)             ; E = pilóta, D = pontja
            LD (HL),0FFH
            LD A,E
            ADD A,A
            ADD A,E
            ADD A,A
            ADD A,A               ; 12 * pilóta
            ADD A,LOW DNAMES
            LD L,A
            LD H,HIGH DNAMES
            LD A,(HL)
            CALL TB_COL
            INC HL
            POP BC                ; B = helyezés
            EX DE,HL
            EX (SP),HL            ; a pont és a pilóta a verembe
            EX DE,HL              ; DE = videocím, HL = név
            LD A,B
            CALL PCH
            LD A,G_DOT
            CALL PCH
            INC DE
            CALL PRINT            ; 10 jeles név
            LD A,E
            ADD A,4
            LD E,A                ; 42. bájt
            POP HL                ; H = pont, L = pilóta
            CALL BA_HOL           ; A = L, Z = a játékos; a sorrend a díjátadóhoz
            JR Z,BA_5             ; a játékos egész sora színes
            LD A,0FFH
            LD (HCOL),A
BA_5:       LD A,H
            CALL BA_SZ
            JR BA_8
            DS 65E4H-$
BA_8:       POP HL
            LD BC,380H            ; 14 tv sorral lejjebb, mint az eredménytáblán
            ADD HL,BC
            EX DE,HL
            POP BC
            INC B
            LD A,B
            CP 9
            JR NZ,BA_2
            LD A,0FFH
            LD (HCOL),A
BA_9:       CALL WAITFR           ; áll a kép, mint az eredménytáblánál
            CALL MENUESC
            AND 08H
            JR Z,BA_9
            LD HL,BFUT
            LD A,(HL)
            CP 5
            JP Z,DIJ              ; vége: díjátadó, aztán a menü
            INC (HL)
            LD HL,TRKNO
            INC (HL)              ; a következő pálya
            JP BG_KOV             ; háttér, majd LIGHTS: a START GRID éppen eltakarja ezt a táblát
; =============================================================================
;  ESC – a verseny vagy a bajnokság megszakítása
;  Az ESC (7. sor, B3) lenyomására minden megáll, és a kép közepén kérdés jelenik meg.
;  A lemásolt képrész utána bájtra pontosan visszakerül. Kérdés közben semmi más nem
;  fut: sem óra, sem autók, sem hang (az eredménytáblák zenéje igen), ezért a NO után minden
;  onnan folytatódik. Ellenőrzött (könyv, képről): tvc-keyboard.md 4.1.
; =============================================================================
; --- HK_ESC: a SOUND hívja a MAIN és a rajtlámpák minden képén. MENUESC: MENUKEY a
;     tábláknak. Változik: HK_ESC: AF, HL; kérdésnél és a MENUESC-nél BC, DE is.
HK_ESC:     CALL MKEY             ; némítás
            JR ESCT
MENUESC:    CALL ESCT
            JP MENUKEY
ESCT:       LD A,(M_PORT03)
            AND 0F0H              ; az IOMEM bitek megmaradnak
            OR 07H                ; 7. sor
            OUT (PORT_ROW),A
            LD HL,ESCO            ; közben beáll az oszlop
            IN A,(PORT_KEY)
            CPL                   ; 1 = lenyomva
            AND 08H               ; ESC
            CP (HL)
            RET Z                 ; nem változott
            LD (HL),A
            OR A
            RET Z                 ; most engedték el
; --- A kérdés. A KEYS a FEKN-t és a GASK-ot is írja, és célba érés után az AUTOP-ot
;     olvassa, ezért a két változó és az RSTATE félrekerül, és RSTATE = 3.
            CALL SILENT
            LD HL,(FEKN)
            PUSH HL
            LD A,(RSTATE)
            PUSH AF
            LD A,3
            LD (RSTATE),A
            LD HL,ESWIN
            LD DE,ESMENT
            LD A,36
ES_1:       LD BC,44              ; a képrész mentése
            LDIR
            LD C,20               ; a következő tv sorig (B = 0)
            ADD HL,BC
            DEC A
            JR NZ,ES_1
            LD HL,ESWIN
            LD DE,242CH           ; 36 sor, 44 bájt
            CALL FRAME
            LD HL,TX_EBAJ
            LD A,(BFUT)
            OR A
            JR NZ,ES_2
            LD HL,TX_EVER
ES_2:       CALL TEXTS
            CALL MENUKEY          ; ami már le van nyomva, nem számít újnak
            XOR A                 ; kezdetben NO
ES_3:       LD (ESVAL),A
            LD HL,TX_ENO
            OR A
            JR Z,ES_4
            LD HL,TX_EYES
ES_4:       CALL TEXTS
ES_5:       CALL WAITFR
            CALL MENUKEY
            BIT 3,A
            JR NZ,ES_6            ; tűz vagy szóköz: döntés
            AND 60H               ; balra vagy jobbra
            JR Z,ES_5
            LD A,(ESVAL)
            XOR 1
            JR ES_3
ES_6:       LD A,(ESVAL)
            OR A
            JR NZ,ES_VEGE
            LD HL,ESMENT
            LD DE,ESWIN
            LD A,36
ES_7:       LD BC,44              ; a képrész vissza
            LDIR
            EX DE,HL
            LD C,20
            ADD HL,BC
            EX DE,HL
            DEC A
            JR NZ,ES_7
            POP AF
            LD (RSTATE),A
            POP HL
            CALL ES_KI            ; a FEKN is; az ESMENT felülírta az elfordult autó képeit
            RET
; --- ES_VEGE: vissza a beállításokhoz, megszakításkor és a bajnokság végén. Az időmérő kör
;     alatt félretett körszám visszakerül. A NEWRACE a többi változót és a zenét rendezi.
ES_VEGE:    LD SP,STACKTOP
            LD HL,QSTAT
            DEC (HL)
            JR NZ,EV_1            ; nem az időmérő kör tartott
            LD A,(LAPSV)
            LD (LAPS),A
EV_1:       XOR A
            LD (BFUT),A
            LD HL,CHAMP
            CP (HL)
            JR NZ,EV_2            ; egyedi verseny: a választott pálya marad
            LD (TRKNO),A
EV_2:       JP NEWRACE
; --- A bajnokság és a kérdés feliratai.
TX_MIND:    DB 15H,13H,13H,0AH,05H,0AH,0AH,0AH,0AH,0AH,0AH,0FFH   ; ALL 5
TX_BALL:    DB 06H,8BH,0FCH,16H,10H,15H,0FH,1DH,1AH,11H,1CH,0BH,10H,1AH,1DH,0AH,0BH,1FH,15H,1CH,17H,1AH,1CH,19H,0BH,0FFH   ; CHAMPIONSHIP STANDINGS
            DB 00H,00H
TX_BVEG:    DB 06H,8BH,0FCH,16H,10H,15H,0FH,1DH,1AH,11H,1CH,0BH,10H,1AH,1DH,0AH,18H,1AH,1CH,15H,13H,0AH,12H,0CH,0BH,20H,13H,1FH,0FFH   ; CHAMPIONSHIP FINAL RESULT
            DB 00H,00H
TX_BFEJ:    DB 92H,90H,0F3H,17H,12H,1AH,21H,0CH,12H,0FFH   ; DRIVER
TX_BFE1:    DB 0A8H,90H,0F3H,1DH,11H,1AH,1CH,1FH,0BH,0FFH   ; POINTS
            DB 00H,00H
TX_EBAJ:    DB 8DH,95H,0FFH,15H,0DH,11H,12H,1FH,0AH,16H,10H,15H,0FH,1DH,1AH,11H,1CH,0BH,10H,1AH,1DH,2EH,0FFH   ; ABORT CHAMPIONSHIP?
            DB 00H,00H
TX_EVER:    DB 95H,95H,0FFH,15H,0DH,11H,12H,1FH,0AH,12H,15H,16H,0CH,2EH,0FFH   ; ABORT RACE?
            DB 00H,00H
TX_ENO:     DB 11H,99H,0FCH,2BH,0AH,1CH,11H,0AH,2AH,0FFH   ; > NO <
TX_ENO1:    DB 22H,99H,0FFH,0AH,0AH,14H,0CH,0BH,0AH,0AH,0FFH   ;   YES
            DB 00H,00H
TX_EYES:    DB 11H,99H,0FFH,0AH,0AH,1CH,11H,0AH,0AH,0FFH   ;   NO
TX_EYE1:    DB 22H,99H,0FCH,2BH,0AH,14H,0CH,0BH,0AH,2AH,0FFH   ; > YES <
            DB 00H,00H

; =============================================================================
;  EGFEL – a PNLLAMP hívja: a pályatérkép, majd az ég bal szélén a pálya neve, bajnokságban
;  (BFUT nem 0) 14 tv sorral lejjebb CHAMPIONSHIP, legalul a nehézségi szint (EASY, MEDIUM, HARD). A felirat teteje a térkép legfelső
;  képpontjával van egy vonalban; ezt a MAPBUF első nem ég színű bájtja adja meg. A PRINT
;  fekete alapra ír; mivel a betű fehér (minden bit 1), egy OR az ég színével (SKYC)
;  a hátteret is kicseréli (EF_HAT). Egyszer, a rajtlámpák előtt rajzolódik ki, és a verseny végéig érintetlen marad.
;  Be: DE = MAPSCR. Változik: AF, BC, DE, HL; HCOL = fehér.
; =============================================================================
EGFEL:      CALL MAPSHOW
            CALL EF_ELO           ; HL = MAPBUF, A = az ég színe
            NOP                   ; (kitöltés)
            NOP
EF_1:       CP (HL)
            INC HL                ; a Z megmarad
            JR Z,EF_1
            DEC HL
            LD DE,-MAPBUF
            ADD HL,DE             ; 32 * y + x (y legfeljebb 7), H = 0
            LD A,L
            AND 0E0H
            LD L,A
            ADD HL,HL
            ADD HL,HL             ; 128 * y: egy térképsor két tv sor
            LD DE,8702H           ; 28. tv sor (a térkép teteje), 2. bájt
            ADD HL,DE
            PUSH HL
            EX DE,HL
            LD A,C_WHITE
            LD (HCOL),A
            LD A,(TRKNO)
            LD HL,TNAMES
            PUSH DE
            CALL PNAME
            POP HL
            LD DE,380H            ; 14 tv sor
            ADD HL,DE
            LD A,(BFUT)
            OR A
            JR Z,EF_2             ; egyedi verseny
            PUSH HL
            EX DE,HL
            LD HL,TX_EGB
            CALL PRINT
            POP HL
            LD DE,380H
            ADD HL,DE
EF_2:       EX DE,HL              ; DE = a nehézségi szint helye
            LD A,(LEVEL)
            LD HL,LNAMES
            CALL PNAME
            POP HL
            JP EF_HAT             ; a három felirat háttere az ég színére
            DS 67EFH-$
TX_EGB:     DB 16H,10H,15H,0FH,1DH,1AH,11H,1CH,0BH,10H,1AH,1DH,0FFH   ; CHAMPIONSHIP
; A MODE sor értéke egyedi versenynél; 12 jel, mint a CHAMPIONSHIP (TX_EGB), hogy váltáskor azt letörölje.
TX_RACE:    DB 0BH,1AH,1CH,19H,13H,0CH,0AH,12H,15H,16H,0CH,0AH,0FFH   ; SINGLE RACE

; =============================================================================
;  HÁTTÉR – minden pályának saját ege és tája van
;  Az ég 24–75. tv sora egyszínű (SKYC), mert fehér és szürke feliratok, valamint a térkép
;  vannak rajta. A 76–131. sor képe (színátmenet, felhők) és a 132–151. sor tája tömörítve van
;  az U2 lapon, a címüket a HATTAB adja. A SKYBUF is az U2-n van, ezért a képernyőre csak a
;  SORBUF-on át, két lapváltással kerülhet. Versenyben csak a táj mozog (DRAWHILL, HEGY1-ből),
;  az ég állókép, így nem kerül a képidőből semmibe.
;
;  BG_TEL  – a DRAWSCENE része: cím, teljes háttér, és a táj a HEGY1-be, HEGY2-be.
;  BG_SZEL – csak a kép bal és jobb szélén A bájt széles csík (32 = minden), mert a menüben a
;            kép közepét a tábla takarja. A HOFS itt mindig 0, ezért a táj az első bájtjától látszik.
;  Zene közben is hívható: A < 32 esetén a HEGY1 helyén lévő hullámtáblákhoz nem nyúl.
;  Változik: AF, BC, DE, HL.
; =============================================================================
BG_TEL:     CALL CS_TIT           ; a HEGY2 helyén bontja ki a címet, ezért ez az első
            LD A,32
BG_SZEL:    LD (BG_W),A
            LD A,(TRKNO)
            LD (BGN),A
            LD E,A
            ADD A,A
            ADD A,A
            ADD A,E               ; 5 bájt pályánként
            ADD A,LOW HATTAB
            LD L,A
            LD H,HIGH HATTAB
            LD A,(HL)
            LD (SKYC),A
            INC HL
            LD E,(HL)
            INC HL
            LD D,(HL)
            INC HL
            PUSH DE               ; az ég tömörített képe, a végén kell
            LD E,(HL)
            INC HL
            LD D,(HL)
            EX DE,HL
            LD DE,SKYBUF
            CALL UNPACK           ; a táj
            LD HL,SKYBUF
            LD DE,HILLTOP
            LD BC,1440H           ; 20 sor, 128 bájtonként
            CALL BG_SOR
            LD A,(BG_W)
            BIT 5,A
            CALL NZ,BG_HEGY       ; teljes kép: verseny jöhet, kell a HEGY1 is
; --- Az ég egyszínű része: a tábla fölötti két sor, majd a két szél 50 sora.
            LD A,(SKYC)
            LD HL,SKYTOP
            LD BC,80H
            CALL FILL
            INC HL                ; 8680H: a 26. tv sor
            LD D,50
            PUSH AF
            LD A,(BG_W)
            LD E,A
            POP AF
            PUSH HL
            PUSH DE
            CALL BOX
            POP DE
            POP HL
            LD B,A
            LD A,0C0H             ; a sor vége után
            SUB E
            LD L,A
            LD A,B
            CALL BOX
; --- Az ég képe. A SKYBUF-ban marad: a WIPE innen állítja vissza a lámpák helyét.
            POP HL
            LD DE,SKYBUF
            PUSH DE
            CALL UNPACK
            POP HL
            LD DE,EGTOP
            LD BC,3800H           ; 56 sor, 64 bájtonként
; --- BG_SOR: B sor a SKYBUF-ból a képre, a bal és a jobb szélen BG_W bájt. Be: HL = forrás (U2),
;     DE = videocím (sor eleje), C = a forrás sorhossza - 64. Változik: AF, BC, DE, HL.
BG_SOR:     PUSH BC
            LD A,(BG_W)
            LD C,A
            LD B,0
            CALL EGSOR
            LD A,64
            SUB C
            SUB C                 ; a középső, kimaradó rész
            LD B,A
            ADD A,L               ; soron belül nincs átvitel
            LD L,A
            LD A,B
            ADD A,E
            LD E,A
            LD B,0
            CALL EGSOR
            POP BC
            LD A,C
            ADD A,L
            LD L,A
            JR NC,BS_1
            INC H
BS_1:       DJNZ BG_SOR
            RET
; --- EGVIS: a WIPE vége: az ég egy sora a rajtlámpák helyén, 24 bájt. Be: HL = videocím.
;     EGSOR: BC bájt (legfeljebb 32) a HL-ről (U2) a DE-re (képernyő). Ki: HL és DE a másolt rész
;     után. A megszakítás élhet. Változik: AF, DE, HL; EGVIS: BC is.
EGVIS:      LD D,H
            LD E,L
            LD A,H
            ADD A,HIGH(SKYBUF-EGTOP)
            LD H,A
            LD BC,24
EGSOR:      PUSH BC
            PUSH DE
            LD DE,SORBUF
            LD A,PAGE_U2
            CALL UP_PG
            LDIR
            LD A,PAGE_SHOW
            CALL UP_PG
            POP DE
            POP BC
            PUSH BC
            PUSH HL
            LD HL,SORBUF
            LDIR
            POP HL
            POP BC
            RET
; --- BG_HEGY: a SKYBUF-ban lévő táj a DRAWHILL formájában: minden sor külön lapon, a 128 bájt
;     kétszer egymás után, hogy a 64 bájtos ablak bármely eltolásnál összefüggő legyen. A kép már
;     rajta van, ezért a HPART és a HGO 0. Változik: AF, BC, DE, HL.
BG_HEGY:    LD A,PAGE_U2
            CALL UP_PG
            LD HL,SKYBUF
            LD DE,HEGY1
            LD B,20
BH_1:       PUSH BC
            PUSH HL
            LD BC,128
            LDIR
            POP HL
            LD C,128              ; B = 0 a másolás után
            LDIR
            POP BC
            LD A,D
            CP 8
            JR NZ,BH_2
            LD D,HIGH HEGY2       ; 7 sor után: a 0BH lapon a porttükrök vannak
BH_2:       DJNZ BH_1
            XOR A
            LD (HPART),A
            LD (HGO),A
            LD A,PAGE_SHOW
            JP UP_PG
; --- BG_MENU: a menü értékei; ha más pálya lett kijelölve, a tábla két oldalán az ég és a táj is.
;     Változik: AF, BC, DE, HL.
BG_MENU:    CALL PNLVAL
            LD A,(TRKNO)
            LD HL,BGN
            CP (HL)
            RET Z
            LD A,6                ; a tábla a 6–57. bájton áll
            JP BG_SZEL
; --- BG_KOV: a bajnokság következő versenye: a tábla (2–61. bájt) mellett már az új pálya háttere.
BG_KOV:     LD A,2
            CALL BG_SZEL
            JP LIGHTS
; --- EF_ELO, EF_HAT: az EGFEL részei. EF_ELO: HL = MAPBUF, A = az ég színe. EF_HAT: a HL-től 38 sor
;     x 24 bájt fekete háttere az ég színére. Változik: AF, BC, DE, HL.
EF_ELO:     LD HL,MAPBUF
            LD A,(SKYC)
            RET
EF_HAT:     LD A,(SKYC)
            LD E,A
            LD B,38
EH_1:       LD C,24
EH_2:       LD A,(HL)
            OR E
            LD (HL),A
            INC HL
            DEC C
            JR NZ,EH_2
            LD A,40               ; a következő tv sorig
            ADD A,L
            LD L,A
            JR NC,EH_3
            INC H
EH_3:       DJNZ EH_1
            RET

; =============================================================================
;  CSILLAGÁS – a választóképernyő címén ferde fehér sáv fut végig, kb. 5 mp-enként
;  A cím tiszta példánya a TITKEP-ben van (U2), a képernyővel azonos beosztásban. A sáv 3 bájt
;  széles: képenként az elejére egy új, fehérített bájtoszlop kerül, mögötte egy visszakapja az
;  eredeti színét. Négy tv soronként egy bájttal balra lép, így a betűk dőlését követi.
; =============================================================================
; --- CS_TIT: a cím kirajzolása, és a példánya az U2-re. Változik: AF, BC, DE, HL.
CS_TIT:     CALL TITLE
            LD A,0C0H             ; az első csillanás 1,3 mp múlva
            LD (CSP),A
            LD A,PAGE_U2
            CALL UP_PG
            LD HL,TITBUF
            LD DE,TITKEP+67
            CALL TI_M
            LD A,PAGE_SHOW
            JP UP_PG
; --- CSILLAG: a WAITFR helyett a menüben és a START GRID-nél: új képre vár, majd a sáv egy lépése.
;     Ha nem a cím látszik (TITON = 0), csak vár. Változik: AF, BC, DE, HL.
CSILLAG:    CALL WAITFR
            LD A,(TITON)
            OR A
            RET Z
            LD HL,CSP
            INC (HL)
            LD A,(HL)
            CP 66                 ; a sáv már túl van a címen: szünet 256-ig
            RET NC
            LD D,1                ; a sáv eleje fehér
            PUSH AF
            CALL CS_OSZ
            POP AF
            SUB 3
            DEC D                 ; a vége az eredeti színével
; --- CS_OSZ: egy ferde, 1 bájt széles oszlop. Be: A = a felső sor bájtja (0–57 kívül kimarad),
;     D = 0: eredeti, más: minden nem fekete képpont fehér. Változik: AF, BC, E, HL.
CS_OSZ:     LD C,A
            LD HL,TITKEP+67
            LD B,22
CSO_1:      LD A,C
            CP 58
            JR NC,CSO_3
            PUSH HL
            ADD A,L               ; soron belül nincs átvitel
            LD L,A
            LD A,PAGE_U2
            CALL UP_PG
            LD E,(HL)
            LD A,PAGE_SHOW
            CALL UP_PG
            LD A,H
            SUB HIGH(TITKEP-VIDEO)
            LD H,A
            LD A,D
            OR A
            JR Z,CSO_2
            LD A,E                ; egy képpont négy bitjének VAGY kapcsolata
            RRCA                  ; mind a négy helyére: két bittel, majd
            RRCA                  ; néggyel forgatva
            OR E
            LD E,A
            RRCA
            RRCA
            RRCA
            RRCA
            OR E
            LD E,A
CSO_2:      LD (HL),E
            POP HL
CSO_3:      LD A,L
            ADD A,64
            LD L,A
            JR NC,CSO_4
            INC H
CSO_4:      LD A,B
            AND 3
            CP 3
            JR NZ,CSO_5
            DEC C                 ; minden 4. sor után egy bájttal balrább
CSO_5:      DJNZ CSO_1
            RET
; =============================================================================
;  KFRAME – fekete tábla, 2 képpont és 4 tv sor vastag kockás szegéllyel: az eredménytábláké
;  Egy kocka 1 képpont x 2 tv sor. Be: HL = bal felső videocím, D = sorok, E = bájtok, mint a
;  FRAME-nél. Változik: AF, BC, DE, HL.
; =============================================================================
KFRAME:     PUSH HL
            PUSH DE
            CALL FRAME
            POP DE
            POP HL
            LD C,0                ; C = a kész, D = a hátralévő sorok
KK_1:       LD A,C
            AND 2
            LD A,0AAH             ; a bal képpont fehér
            JR Z,KK_2
            LD A,55H              ; a jobb képpont fehér
KK_2:       LD B,A
            PUSH HL
            LD A,C
            CP 4
            JR C,KK_3             ; a felső 4 sor végig
            LD A,D
            CP 5
            JR C,KK_3             ; az alsó 4 sor végig
            LD (HL),B
            LD A,L
            ADD A,E
            DEC A
            LD L,A
            LD (HL),B
            JR KK_5
KK_3:       LD A,B
            LD B,E
KK_4:       LD (HL),A
            INC HL
            DJNZ KK_4
KK_5:       POP HL
            LD A,L
            ADD A,64
            LD L,A
            JR NC,KK_6
            INC H
KK_6:       INC C
            DEC D
            JR NZ,KK_1
            RET
; =============================================================================
;  ZASZLO – a célba érés után kockás zászló lobog az égen, a felirat és a térkép között
;  A MAPSTEP eleje: minden 4. képen a térképé a lépés, a többin, ha RSTATE >= 2, a zászló három
;  bájtoszlopa rajzolódik újra. A 0. oszlop (27. bájt) a rúd, az 1–12. a vászon: 4 x 8 sornyi
;  kocka a ZSIN szerint 0–6 sorral lejjebb; a rúdnál fele ekkora a kitérés. A hullám minden körben
;  egyet halad. A hely háttere egyszínű (SKYC), ezért nem kell menteni. Változik: AF, BC, DE, HL.
; =============================================================================
ZASZLO:     LD A,(HPH)
            AND 3
            JP Z,MP_0
            CALL EGU              ; verseny közben a villogó felirat
            RET C
            NOP                   ; (kitöltés)
            NOP
            CALL ZA_OSZ
            CALL ZA_OSZ
ZA_OSZ:     LD HL,ZK
            LD A,(HL)
            INC A
            CP 13
            JR C,ZA_1
            XOR A
            INC HL                ; ZF
            INC (HL)
            DEC HL
ZA_1:       LD (HL),A
            LD C,A
            ADD A,1BH             ; 871BH: 28. tv sor, 27. bájt
            LD L,A
            LD H,87H
            LD DE,64
            LD A,C
            OR A
            JR Z,ZA_RUD
            LD A,(ZF)
            LD B,A
            LD A,C
            SUB B
            AND 0FH
            ADD A,LOW ZSIN
            PUSH HL
            LD L,A
            LD H,HIGH ZSIN
            LD B,(HL)             ; B2–B0: eltolás, B7: árnyékos oldal
            POP HL
            LD A,C
            CP 4
            JR NC,ZA_2
            LD A,B                ; a rúd mellett fele kitérés, árnyék nélkül
            AND 6
            RRCA
            LD B,A
ZA_2:       LD A,C
            DEC A
            LD C,C_WHITE
            BIT 7,B
            JR Z,ZA_3
            LD C,C_ROAD           ; szürke
ZA_3:       BIT 1,A               ; két oszloponként vált a kezdő kocka
            LD A,C
            JR Z,ZA_4
            XOR A
ZA_4:       PUSH AF
            LD A,B
            AND 7
            LD B,A
            PUSH BC
            CALL ZA_EG            ; fölötte ég
            POP BC
            POP AF
            PUSH BC
            LD B,4
ZA_5:       LD (HL),A             ; egy kocka: 8 sor
            ADD HL,DE
            LD (HL),A
            ADD HL,DE
            LD (HL),A
            ADD HL,DE
            LD (HL),A
            ADD HL,DE
            LD (HL),A
            ADD HL,DE
            LD (HL),A
            ADD HL,DE
            LD (HL),A
            ADD HL,DE
            LD (HL),A
            ADD HL,DE
            XOR C                 ; fekete <-> fehér vagy szürke
            DJNZ ZA_5
            POP BC
            LD A,7
            SUB B
            LD B,A                ; alatta ég, hogy az előző helye eltűnjön
; --- ZA_EG: B sor (0 is lehet) az ég színével. Változik: AF, B, HL.
ZA_EG:      LD A,(SKYC)
            INC B
            JR ZA_7
ZA_6:       LD (HL),A
            ADD HL,DE
ZA_7:       DJNZ ZA_6
            RET
; --- A rúd: a jobb képpont, 2 sor sárga gomb és 44 sor sötétsárga.
ZA_RUD:     LD A,(SKYC)
            AND 0AAH
            OR 54H
            LD (HL),A
            ADD HL,DE
            LD (HL),A
            ADD HL,DE
            AND 0AAH
            OR 14H
            LD B,44
ZA_8:       LD (HL),A
            ADD HL,DE
            DJNZ ZA_8
            RET
ZSIN:       DB 00H,00H,01H,01H,82H,83H,84H,85H,86H,06H,05H,05H,04H,03H,02H,01H   ; egy hullám; B7 = a lejtő oldala szürke

; =============================================================================
;  DIJ – díjátadó kép a bajnokság végén, a végeredmény után
;  A dobogó képe (art/dobogo.bmp, Z_DIJ) a teljes képernyőt kitölti. Forrás és cél is a 2. lapon
;  volna, ezért a tömörített kép előbb az ESMENT-be (U3) kerül; ESC-kérdés itt nincs. A három pilóta
;  ruhája a rajzon zöld, a csapatuk színére festődik; a nevük a dobogó alatt áll. Közben hull a
;  konfetti és szól az eredmény zenéje. Tűzre vagy szóközre vissza a menübe. Változik: minden.
; =============================================================================
; --- BA_HOL: a B_ALLAS része: L = a most kiírt pilóta, a helye a D-ből adódik. A sorok 14 tv sorral (3,5 lappal) követik
;     egymást, D = 94H, 98H, 9BH, 9FH, A2H, A6H, A9H, ADH; D/2 + 56H = A0H, A2H, A3H, A5H, A7H, A9H, AAH, ACH, mind különböző.
;     Az első három tehát a DOBH 0., 2. és 3. bájtja. Ki: A = L, Z = a játékos. Változik: AF, C.
BA_HOL:     LD A,D
            SRL A
            ADD A,LOW DOBH-4AH    ; 94H/2 = 4AH: az első sor a DOBH-ra
            PUSH HL
            LD C,L
            LD L,A
            LD H,HIGH DOBH
            LD (HL),C
            POP HL
            LD A,L
            CP 7
            RET
; --- DJ_NEV: az A. pilóta rekesze (DE) és színe (A, HCOL). Változik: AF, DE.
DJ_NEV:     LD E,A
            ADD A,A
            ADD A,E
            ADD A,A
            ADD A,A               ; 12 * pilóta
            ADD A,LOW DNAMES
            LD E,A
            LD D,HIGH DNAMES
            LD A,(DE)
            JP TB_COL
DIJ:        LD A,PAGE_U2
            CALL UP_PG
            LD HL,Z_DIJ
            LD DE,ESMENT
            LD BC,1584            ; az ESMENT teljes hossza, a Z_DIJ ennél rövidebb
            LDIR
            LD A,PAGE_SHOW
            CALL UP_PG
            LD HL,ESMENT
            LD DE,VIDEO
            CALL DZX0
            LD HL,TX_DIJ
            CALL TEXTS
            LD HL,DIJTAB
            LD B,3
DJ_1:       PUSH BC
            LD E,(HL)
            INC HL
            LD D,HIGH DOBH
            LD A,(DE)             ; a pilóta
            CALL DJ_NEV
            PUSH DE
            LD E,(HL)
            INC HL
            LD D,(HL)             ; az alakja a képen
            INC HL
            AND 3FH               ; a szín fényerő nélkül
            LD C,A
            PUSH HL
            EX DE,HL
            CALL DJ_SZIN
            POP HL
            LD E,(HL)
            INC HL
            LD D,(HL)             ; a neve helye
            INC HL
            POP BC
            PUSH HL
            LD H,B
            LD L,C
            INC HL                ; a szín után a név
            CALL DJ_KOZ
            POP HL
            POP BC
            DJNZ DJ_1
            LD HL,TX_GRAT
            LD A,(DOBH)
            CP 7
            JR Z,DJ_2             ; a játékos nyert: CONGRATULATIONS!
            CALL DJ_NEV           ; más nyert: a bajnok neve
            INC DE
            EX DE,HL
            LD DE,8416H           ; 16. tv sor, 22. bájt
            CALL DJ_KOZ
            JR DJ_3
DJ_2:       CALL TEXTS
DJ_3:       LD A,0FFH
            LD (HCOL),A
; --- Konfetti: 24 darab, egyenként 8 bájt a KONF-ban: +0 videocím, +2 és +3 a két fedett bájt,
;     +4 a megmaradó képpont maszkja, +5 a szín a másik képponton, +6 a lépés (64 vagy 128).
            LD HL,KONF
            LD B,24
KI_1:       PUSH BC
            LD A,3BH              ; a 0–235. tv sor valamelyike
            CALL KF_RND
            ADD A,HIGH VIDEO
            LD D,A
            LD A,255
            CALL KF_RND
            LD E,A
            LD (HL),E
            INC L
            LD (HL),D
            INC L
            INC L
            INC L
            POP BC
            LD C,55H
            BIT 3,B
            JR Z,KI_2
            LD C,0AAH
KI_2:       LD (HL),C
            INC L
            LD A,B
            AND 7
            ADD A,LOW KFSZ
            LD E,A
            LD D,HIGH KFSZ
            LD A,(DE)
            LD E,A
            LD A,C
            CPL
            AND E
            LD (HL),A
            INC L
            LD A,64
            BIT 0,B
            JR Z,KI_3
            ADD A,A               ; minden második kétszer olyan gyors
KI_3:       LD (HL),A
            INC L
            INC L
            DJNZ KI_1
DJ_4:       CALL KF_RAJ
            CALL WAITFR
            CALL MENUKEY
            AND 08H
            JP NZ,ES_VEGE
            CALL KF_VIS
            JR DJ_4
; --- KF_RAJ: minden konfetti lejjebb, néha egy bájttal oldalra; a fedett két bájt mentése és a rajz.
;     Alul kiérve felül, véletlen helyen folytatja. Változik: AF, BC, DE, HL.
KF_RAJ:     LD HL,KONF
            LD B,24
KR_1:       PUSH BC
            LD E,(HL)
            INC L
            LD D,(HL)
            LD A,L
            ADD A,5
            LD L,A
            LD A,(HL)
            ADD A,E
            LD E,A
            JR NC,KR_2
            INC D
KR_2:       LD A,(KFN)
            ADD A,B
            AND 0FH
            JR NZ,KR_3
            LD A,E                ; 16 képenként libben: 1 bájt ide, aztán vissza
            XOR 1
            LD E,A
KR_3:       LD A,D
            CP 0BBH
            JR C,KR_4
            LD A,64
            CALL KF_RND
            LD E,A
            LD D,HIGH VIDEO
KR_4:       LD A,L
            SUB 6
            LD L,A
            LD (HL),E
            INC L
            LD (HL),D
            INC L
            LD A,(DE)
            LD (HL),A
            INC L
            LD B,A
            LD A,E
            ADD A,64
            LD E,A
            JR NC,KR_5
            INC D
KR_5:       LD A,(DE)
            LD (HL),A
            INC L
            LD C,(HL)
            INC L
            AND C
            OR (HL)
            LD (DE),A
            LD A,E
            SUB 64
            LD E,A
            JR NC,KR_6
            DEC D
KR_6:       LD A,B
            AND C
            OR (HL)
            LD (DE),A
            INC L
            INC L
            INC L
            POP BC
            DJNZ KR_1
            LD HL,KFN
            INC (HL)
            RET
; --- KF_VIS: a fedett bájtok vissza, a rajzolással ellentétes sorrendben, így az egymást takaró
;     darabok sem hagynak nyomot. Változik: AF, B, DE, HL.
KF_VIS:     LD HL,KONF+192
            LD B,24
KV_1:       LD A,L
            SUB 8
            LD L,A
            LD E,(HL)
            INC L
            LD D,(HL)
            INC L
            LD A,(HL)
            LD (DE),A
            INC L
            LD A,E
            ADD A,64
            LD E,A
            JR NC,KV_2
            INC D
KV_2:       LD A,(HL)
            LD (DE),A
            LD A,L
            SUB 3
            LD L,A
            DJNZ KV_1
            RET
; --- DJ_SZIN: 60 sor x 6 bájtban a világos- és sötétzöld képpontok a C színre; a fényerőbit marad,
;     így a ruha árnyékos része is sötétebb. Zöld: G = 1, R = B = 0. A B-be képpontonként egy bit
;     kerül, a három színbit helyére szétosztva. Be: HL = videocím. Változik: AF, B, D, HL.
DJ_SZIN:    LD D,60
DK_1:       LD B,6
DK_2:       PUSH BC
            LD A,(HL)
            CPL
            LD B,A
            RRCA
            RRCA
            AND B
            LD B,A                ; B1–B0: sem vörös, sem kék
            LD A,(HL)
            RRCA
            RRCA
            RRCA
            RRCA
            AND B
            AND 3                 ; és zöld
            LD B,A
            ADD A,A
            ADD A,A
            OR B
            LD B,A
            ADD A,A
            ADD A,A
            OR B
            LD B,A
            LD A,(HL)
            XOR C
            AND B
            XOR (HL)              ; csak a B bitjei cserélődnek
            LD (HL),A
            INC HL
            POP BC
            DJNZ DK_2
            LD A,L
            ADD A,58
            LD L,A
            JR NC,DK_3
            INC H
DK_3:       DEC D
            JR NZ,DK_1
            RET
; --- DIJTAB: helyezettenként a DOBH alsó címe, az alak és a név videocíme (1., 2., 3.).
DIJTAB:     DB 0A0H,9DH,98H,16H,0B5H
            DB 0A2H,09H,9CH,02H,0B5H
            DB 0A3H,31H,9EH,2AH,0B5H
KFSZ:       DB 0FCH,0CCH,0F0H,0F3H,0FFH,0CFH,0FCH,0F3H   ; a konfetti színei
TX_DIJ:     DB 8DH,80H,0FCH,10H,14H,1DH,0CH,12H,0AH,16H,15H,12H,0BH,0AH,16H,10H,15H,0FH,1DH,1AH,11H,1CH,0FFH   ; HYPER CARS CHAMPION
            DB 00H,00H
TX_GRAT:    DB 10H,84H,0FFH,16H,11H,1CH,19H,12H,15H,1FH,20H,13H,15H,1FH,1AH,11H,1CH,0BH,29H,0FFH   ; CONGRATULATIONS!
            DB 00H,00H
; --- KF_RND: a SO_RND úgy, hogy a DE és a HL is megmarad. Be: A = 1–255, ki: A = 0 … A-1.
KF_RND:     PUSH HL
            PUSH DE
            CALL SO_RND
            POP DE
            POP HL
            RET

; =============================================================================
;  A KOCKÁS RAJT-CÉLVONAL segédrutinjai (a LINE, az LNPNT és az LNROWS hívja)
;  Egy kocka 1 bájt (2 képpont) széles; a kockák a képernyő bájtoszlopaihoz igazodnak, nem az út
;  széléhez, így nem vibrálnak. Az LNCOL három bájtja: páros oszlop, páratlan oszlop, páros oszlop.
; =============================================================================
; --- LN_SZIN: a színek és a két kockasor határa. Be: A = C_WHITE: kockás, más: egyszínű (törlés);
;     B = első sor, C = sorok száma. Ki: LNCOL, LNMID. Marad: B, C, DE. Változik: AF, HL.
LN_SZIN:    LD L,A
            LD H,A
            INC A
            JR NZ,LZ_1
            LD H,A                ; a páratlan oszlopok feketék
LZ_1:       LD (LNCOL),HL
            LD A,L
            LD (LNCOL+2),A
            LD A,C                ; a felső kockasor a fele, fölfelé kerekítve
            INC A
            SRL A
            ADD A,B
            LD (LNMID),A
            RET
; --- LN_SOR: az LNROWS sorainak eleje: az alsó kockasor első soránál megcseréli a két színt.
;     Törléskor a két szín egyforma, ezért ott a csere hatástalan. Be: D = sor. Ki: HL = a KCUR
;     D. bájtja. Változik: AF, HL.
LN_SOR:     LD A,(LNMID)
            CP D
            JR NZ,LO_1
            LD HL,(LNCOL+1)
            LD (LNCOL),HL
            LD A,L
            LD (LNCOL+2),A
LO_1:       LD L,D
            LD H,HIGH KCUR
            RET
; --- DJ_KOZ: egy pilóta neve középre igazítva. A rekeszben 10 betűnyi hely van, a végén szóközökkel;
;     minden ilyen szóköz fél betűvel, 1 bájttal jobbra tolja a nevet. A szóközöket nem írja ki, mert
;     az eltolás miatt a szomszéd névre lógnának. Be: HL = a név, DE = a tíz betűnyi hely videocíme.
;     Változik: AF, B, DE, HL.
DJ_KOZ:     PUSH HL
            LD A,9
            ADD A,L               ; a DNAMES egy lapon van
            LD L,A
            LD B,10
DK_4:       LD A,(HL)
            CP 0AH                ; szóköz
            JR NZ,DK_5
            INC E
            DEC L
            DJNZ DK_4
DK_5:       POP HL                ; B = a név hossza
DK_6:       LD A,(HL)
            INC HL
            PUSH HL
            CALL DIGOUT
            POP HL
            DJNZ DK_6
            RET

; =============================================================================
;  AZ ELFORDULÓ AUTÓ – kormányzáskor a játékos autója kissé elfordul
;  A két elfordult kép (art/auto-balra.txt, art/auto-jobbra.txt) tömörítve az U2 lapon van, versenyben
;  kibontva a KOCSI-ban (U3), ugyanakkora területen, mint az ESC kérdése alatti képrész mentése. Ezért
;  minden rajt előtt és minden kérdés után újra ki kell bontani. A DRAWCAR választ a képek közül.
; =============================================================================
; --- ES_KI: az ESC kérdésének vége: a FEKN és a GASK vissza, majd a képek. Változik: AF, BC, DE, HL.
ES_KI:      LD (FEKN),HL
; --- KC_KI: a négy kép kibontása. Változik: AF, BC, DE, HL.
KC_KI:      LD HL,(KOCSIC)        ; a tömörített képek címe az U2 lapon
            LD DE,KOCSI
            JP UNPACK
; --- KDOL: a CONTROL hívja a botkormány olvasása után. Ha a kormány TDKES egymás utáni képen mást kér,
;     mint a mostani helyzet, az autó átfordul: egyenesből a kért oldalra, elfordultból mindig előbb
;     egyenesbe. Így egy-egy rövid igazítástól nem rángatózik. 16 km/h-egység alatt a kormány sem mozdít,
;     ott mindig egyenes. Be: C = a KEYS bitjei (B5 jobbra, B6 balra). C marad. Változik: AF, B, HL.
KDOL:       LD A,(SPD+1)
            CP 16
            LD A,C
            JR NC,KD_1
            XOR A                 ; lassan: egyenes
KD_1:       RLCA
            RLCA
            RLCA                  ; B0 = jobbra, B1 = balra
            AND 3
            CP 3
            JR NZ,KD_2
            XOR A                 ; mindkettő egyszerre: egyenes
KD_2:       LD HL,TDIR
            CP (HL)
            INC HL                ; TCNT; a jelzőt nem bántja
            JR Z,KD_4             ; már így áll: a számlálás elölről
            INC (HL)
            LD B,A
            LD A,(HL)
            CP TDKES
            RET C                 ; még nem tart elég ideje
            DEC HL
            LD A,(HL)
            OR A
            LD A,B                ; a jelzőt nem bántja
            JR Z,KD_3
            XOR A                 ; elfordultból előbb egyenesbe
KD_3:       LD (HL),A
            INC HL
KD_4:       LD (HL),0
            RET
; =============================================================================
;  VILLOGÓ FELIRAT AZ ÉGEN – LAST LAP az utolsó kör elején, NEW BEST LAP, ha a kör a
;  legjobb volt (az első körnél nem); ha mindkettő igaz, egymás után látszanak. Képenként
;  egy betű rajzolódik, ezért a felirat balról jobbra végigfutva villan fel és tűnik el.
;  A helye (EGHELY, 66–75. tv sor, 19–42. bájt) egyszínű ég, ezért nem kell menteni.
; =============================================================================
; --- EG_KOR: a NEWLAP része: a köridő kiírásának indítása és a kért feliratok. Be: carry = 1,
;     ha nem ez volt a legjobb kör. Célba éréskor nincs felirat. Változik: AF, E, HL.
EG_KOR:     LD HL,EGM
            LD (HL),0
            JR C,EK_1
            LD A,(LAP)
            CP 3
            JR C,EK_1             ; az első kör mindig a legjobb
            SET 1,(HL)            ; NEW BEST LAP
EK_1:       LD A,6
            LD (LPEND),A
            LD A,(LAP)
            LD E,A
            LD A,(LAPS)
            CP E
            JR C,EK_2             ; célba ért
            RET NZ
            SET 0,(HL)            ; LAST LAP
            RET
EK_2:       LD (HL),0
            RET
; --- EGU: a ZASZLO hívja négyből három képen. Verseny közben a felirat egy lépése. Célba
;     érés után a félbemaradt feliratot egyszerre letörli, mert ott a zászló lobog.
;     Ki: carry = 1: most ne legyen zászló. Változik: AF, BC, DE, HL.
EGU:        LD HL,EGT
            LD A,(RSTATE)
            CP 2
            JR NC,EU_VEG
            CALL EU_LEP
            SCF
            RET
EU_VEG:     LD A,(HL)             ; be: HL = EGT
            OR A
            RET Z                 ; nincs felirat; carry = 0
            LD (HL),0
            LD HL,EGHELY
            LD DE,40              ; a következő tv sorig
            LD A,(SKYC)
            LD B,10
EGV_1:      LD C,24
EGV_2:      LD (HL),A
            INC HL
            DEC C
            JR NZ,EGV_2
            ADD HL,DE
            DJNZ EGV_1
            SCF
            RET
; --- EU_LEP: ha nincs futó felirat, a következő kért indul; különben egy betű. Az EGT a
;     hátralévő végigfutások száma: párosnál kiír, páratlannál letöröl. Be: HL = EGT.
EU_LEP:     LD A,(HL)
            OR A
            JR NZ,EU_1
            DEC HL                ; EGM
            LD A,(HL)
            OR A
            RET Z
            RES 0,(HL)
            RRA                   ; carry = LAST LAP
            LD DE,0FF00H+LOW TX_LAST   ; D = szín (fehér)
            JR C,EU_0
            LD (HL),0
            LD DE,0FC00H+LOW TX_BEST   ; sárga
EU_0:       LD A,(SKYC)
            XOR D                 ; ami az eget a betű színére váltja
            LD HL,EGC
            LD (HL),A
            DEC HL                ; EGSZ
            LD (HL),E
            DEC HL                ; EGK
            LD (HL),0
            DEC HL                ; EGT
            LD (HL),10            ; ötször villan fel
            RET
EU_1:       RRCA                  ; carry = páratlan
            LD A,(EGC)
            JR NC,EU_2
            XOR A                 ; törlés: minden képpont ég
EU_2:       LD C,A
            INC HL                ; EGK
            LD A,(HL)
            LD B,A                ; B = a betű sorszáma
            INC (HL)
            CP 11
            JR C,EU_3
            LD (HL),0             ; az utolsó betű volt
            DEC HL
            DEC (HL)              ; EGT
            INC HL
EU_3:       INC HL                ; EGSZ
            LD A,(HL)
            ADD A,B
            LD L,A
            LD H,HIGH TX_LAST
            LD L,(HL)             ; a betű kódja
            LD H,0
            ADD HL,HL
            LD E,L
            LD D,0
            ADD HL,HL
            ADD HL,HL
            ADD HL,DE             ; 10 * kód
            LD DE,FONT
            ADD HL,DE
            EX DE,HL              ; DE = betűkép
            LD A,B
            ADD A,A
            ADD A,LOW EGHELY
            LD L,A
            LD H,HIGH EGHELY
            LD A,(SKYC)
            LD B,A
EU_4:       LD A,(DE)             ; öt betűsor, mindegyik két tv sor
            INC DE
            AND C
            XOR B
            LD (HL),A
            SET 6,L
            LD (HL),A
            INC L
            LD A,(DE)
            INC DE
            AND C
            XOR B
            LD (HL),A
            RES 6,L
            LD (HL),A
            LD A,L
            ADD A,127             ; két tv sorral lejjebb, egy bájttal balra
            LD L,A
            JR NC,EU_4
            INC H
            LD A,H
            CP 93H                ; az 5. betűsor után lép ide
            JR NZ,EU_4
            RET
; A két felirat azonos hosszú: 12 jel.
TX_LAST:    DB 0AH,0AH,13H,15H,0BH,1FH,0AH,13H,15H,1DH,0AH,0AH   ; LAST LAP
TX_BEST:    DB 1CH,0CH,22H,0AH,0DH,0CH,0BH,1FH,0AH,13H,15H,1DH   ; NEW BEST LAP

; =============================================================================
;  FÜST, POR, SZIKRA – apró csíkok a kész kép fölött
;  Egy csíkelem 1 bájt széles és 2 tv soros: a felső sorban csak a bal, az alsóban csak a
;  jobb képpont színes, ezért a füst és a por félig átlátszó. A CSIK minden elem alól elteszi
;  a régi képet a PZL listába (cím, felső bájt, alsó bájt; legfeljebb 32 elem). A következő
;  kép a lista visszafelé haladó visszaírásával kezdődik (PZ_TOR), így a többi rajzoló
;  mindig az eredeti képet találja a helyén. Ha nincs effekt, szinte semmi időbe nem kerül.
; =============================================================================
; --- PZ_KEZD: a MAIN első hívása: a csíkok le, utána a DRAWHILL.
PZ_KEZD:    CALL PZ_TOR
            JP DRAWHILL
; --- PZ_TOR: a régi képrészek vissza, a lista kiürül. Változik: AF, BC, DE, HL.
PZ_TOR:     LD HL,PZV
            LD A,(HL)
            LD (HL),0
            OR A
            RET Z
            ADD A,LOW PZL
            LD L,A
PZT_1:      DEC L
            LD B,(HL)             ; az alsó sor bájtja
            DEC L
            LD C,(HL)             ; a felső soré
            DEC L
            LD D,(HL)
            DEC L
            LD E,(HL)
            LD A,C
            LD (DE),A
            LD A,E
            ADD A,64
            LD E,A
            JR NC,PZT_2
            INC D
PZT_2:      LD A,B
            LD (DE),A
            LD A,L
            CP LOW PZL
            JR NZ,PZT_1
            RET
; --- PZ_RS: az RS_PRE előtt: az autó megállt, a MAIN véget ér; semmi sem maradhat a képen.
PZ_RS:      LD HL,EGT
            CALL EU_VEG
            CALL PZ_TOR
            JP RS_PRE
; --- CSIK: B csíkelem egymás alatt. Be: DE = cím, C = szín (két egyforma képpont), HL = a
;     lista vége. Ki: HL az új vége. Ha a lista megtelt, nem rajzol. Változik: AF, B, DE.
CSIK:       LD A,L
            CP LOW PZV
            RET NC
            LD (HL),E
            INC L
            LD (HL),D
            INC L
            LD A,(DE)
            LD (HL),A
            INC L
            XOR C
            AND 55H
            XOR C                 ; a jobb képpont a régi, a bal C színű
            LD (DE),A
            LD A,E
            ADD A,64
            LD E,A
            JR NC,CS_1
            INC D
CS_1:       LD A,(DE)
            LD (HL),A
            INC L
            XOR C
            AND 0AAH
            XOR C                 ; itt fordítva
            LD (DE),A
            LD A,E
            ADD A,64
            LD E,A
            JR NC,CS_2
            INC D
CS_2:       DJNZ CSIK
            RET
; --- FELHO: egy minta csíkjai a játékos autója mellett. Egy csík egy bájt: B7–B6 = távolság az
;     autótól (0–3 bájt), B5–B2 = a felső sora (64 + 2 * érték a 88 pályasorból), B1–B0 = hossz - 1;
;     a minta vége 0. Be: A = 0 jobb, 0FFH bal oldal (tükörkép), IX = minta, C = szín, HL = lista.
;     Marad: C. Változik: AF, B, DE, IX; HL az új listavég.
FELHO:      LD (PZS),A
            LD E,A
            LD A,(CARPX)
            INC E
            JR Z,FE_B
            ADD A,25              ; az autó utáni első bájt, 12 vagy 13 bájttal odébb
FE_B:       SRL A
            LD (PZB),A
FE_1:       LD A,(IX+0)
            INC IX
            OR A
            RET Z
            LD B,A
            RLCA
            RLCA
            AND 3
            LD E,A
            LD A,(PZS)
            XOR E                 ; balra -1 - távolság
            LD E,A
            LD A,(PZB)
            ADD A,E
            LD E,A                ; a bájtoszlop
            LD A,B
            RRCA
            RRCA
            RRCA
            LD D,A
            AND 80H               ; B2: páratlan sorpár
            OR E
            LD E,A
            LD A,D
            AND 7
            ADD A,0B6H            ; a 64. pályasor címe 0B600H
            LD D,A
            LD A,B
            AND 3
            INC A
            LD B,A
            CALL CSIK
            JR FE_1
; --- PZ_RAJZ: a MAIN hívja: a játékos autója, a célvonal, és föléjük az effektek.
PZ_RAJZ:    CALL DRAWCL
            LD HL,PZL
            CALL FUST
            CALL FUSTE
            CALL POR
            CALL SZIKRA
            LD A,L
            SUB LOW PZL
            LD (PZV),A            ; a lista hossza
            RET
; --- FUST: ha a játékos állásból gázt ad, 40 képig füstölnek a kerekei: a felhő a FUTAB
;     szerint nő, gomolyog, majd szétoszlik. Változik: AF, BC, DE, IX; HL = lista.
FUST:       LD A,(FUT)
            OR A
            JR NZ,FU_1            ; már füstöl
            LD A,(SPD+1)
            CP 3
            RET NC
            LD A,(GASK)
            AND 2                 ; gáz
            RET Z
            LD A,(RSTATE)
            DEC A
            RET NZ                ; csak versenyben; itt A = 0
FU_1:       INC A
            CP 41
            JR C,FU_2
            XOR A
FU_2:       LD (FUT),A            ; a jelzőt nem bántja
            RET Z                 ; vége
            DEC A
            RRCA
            RRCA                  ; négy képenként másik minta
            AND 0FH
            ADD A,LOW FUTAB
            LD E,A
            LD D,HIGH FUTAB
            LD A,(DE)
            LD E,A                ; a minták ugyanazon a lapon vannak
            LD C,C_WHITE
            PUSH DE
            POP IX
            PUSH DE
            XOR A
            CALL FELHO
            POP IX
            LD A,0FFH
            JP FELHO
; --- FUSTE: a verseny első 18 képén a látható ellenfelek kerekei is füstölnek: az autó két
;     oldalán 4-4 tv sor. Változik: AF, BC, DE, IX; HL = lista.
FUSTE:      LD DE,(RACET)
            LD A,D
            OR A
            RET NZ
            LD A,E
            CP 18
            RET NC
            LD C,C_WHITE
            LD IX,CARS
            LD B,7
FS_1:       PUSH BC
            CALL FS_AUTO
            POP BC
            LD DE,32
            ADD IX,DE
            DJNZ FS_1
            RET
FS_AUTO:    LD A,(IX+O_OR)        ; a most kirajzolt kép
            OR A
            RET Z                 ; nem látszik
            ADD A,(IX+O_OT)
            SUB 4                 ; az alja fölött 4 sorral
            LD D,A
            XOR A
            SRL D
            RRA
            SRL D
            RRA
            LD E,A                ; DE = 64 * sor
            LD A,D
            ADD A,HIGH ROADTOP
            LD D,A
            LD A,(IX+O_OX)
            DEC A
            CALL FS_CS
            LD A,(IX+O_OX)
            ADD A,(IX+O_OW)
FS_CS:      PUSH DE
            ADD A,E
            LD E,A
            LD B,2
            CALL CSIK
            POP DE
            RET
; --- POR: amíg a rázókő érintésének hangja szól (KERBT 24 vagy több), 32 km/h-egység fölött por
;     száll az érintett oldalon. Két képenként másik minta. Változik: AF, B, C, DE, IX; HL = lista.
POR:        LD A,(KERBT)
            CP 24
            RET C
            LD A,(SPD+1)
            CP 32
            RET C
            LD A,(HPH)
            AND 6
            RRCA
            ADD A,LOW PORTAB
            LD E,A
            LD D,HIGH PORTAB
            LD A,(DE)
            LD E,A
            PUSH DE
            POP IX
            LD C,C_WHITE
            LD A,(POLD)           ; a LIMIT jegyezte fel
            JP FELHO
; --- SZIKRA: 12 képig tíz szikra repül szét az SZO címről, két képenként egy SZVEK lépéssel
;     messzebb; a második felében már vörösek. Változik: AF, BC, DE, IX; HL = lista.
SZIKRA:     LD A,(SZIT)
            OR A
            RET Z
            INC A
            LD B,A
            CP 13
            JR C,SZK_1
            XOR A                 ; ez az utolsó kép
SZK_1:      LD (SZIT),A
            SRL B                 ; B = 1–6 lépés
            LD A,B
            CP 4
            LD C,C_YELLOW
            JR C,SZ_2
            LD C,C_RED
SZ_2:       LD IX,SZVEK
SZ_3:       LD E,(IX+0)
            LD D,(IX+1)
            LD A,D
            CP 80H
            RET Z                 ; a táblázat vége
            PUSH BC
            PUSH HL
            LD HL,(SZO)
SZ_4:       ADD HL,DE
            DJNZ SZ_4
            EX DE,HL
            POP HL
            INC B                 ; egy csíkelem
            CALL CSIK
            POP BC
            INC IX
            INC IX
            JR SZ_3
; --- SZ_CR: a CRASH vége: szikra az autó elején, vagy ha az ellenfél hátulról jött, a
;     hátulján; utána a REJECT. Be: IX = ellenfél. Változik: AF, BC, DE, HL.
SZ_CR:      LD DE,0B386H          ; az 54. pályasor, 6 bájttal az autó széle után
            LD A,(IX+O_NT)
            CP 54
            JR C,SZ_5
            LD D,0BAH             ; a 82. pályasor
SZ_5:       CALL SZ_KEZD
            JP REJECT
; --- SZ_OL: a ZCHECK része oldalérintéskor: szikra az ellenfél felőli oldalon, a 66. pályasorban.
;     Be: IX = ellenfél. Ki: HL = FXREQ. Marad: DE. Változik: AF.
SZ_OL:      PUSH DE
            LD DE,0B680H
            LD A,(IX+O_LAT)
            CP 16
            JR C,SZ_6             ; balra van
            LD E,8CH              ; 12 bájttal jobbra
SZ_6:       CALL SZ_KEZD
            POP DE
            LD HL,FXREQ
            RET
; --- SZ_KEZD: szikrák indítása, ha nem repülnek még. Be: DE = cím az autó bal széléhez képest.
SZ_KEZD:    LD HL,SZIT
            LD A,(HL)
            OR A
            RET NZ
            LD (HL),1
            LD A,(CARPX)
            SRL A
            ADD A,E
            LD E,A
            LD (SZO),DE
            RET
; A szikrák iránya: 64 * függőleges + vízszintes lépés (tv sor, bájt); a vége 8000H. Lefelé
; legfeljebb 2 lehet, különben a 82. sorról indulva elhagyná a videomemóriát.
SZVEK:      DW 0FF01H,0FEFFH,0FF82H,0FF7EH,0FEC0H,0002H,0FFFEH,0081H,007FH,0FFC1H,8000H
; A FUST mintái (a FELHO formájában) és a sorrendjük, négy képenként.
FUTAB:      DB 0C6H,0C8H,0CBH,0D0H,0CBH,0D0H,0CBH,0D0H,0D5H,0DCH
            DB 22H,00H
            DB 1FH,62H,00H
            DB 1BH,28H,5BH,0A2H,00H
            DB 1FH,57H,9EH,0E4H,00H
            DB 24H,59H,68H,95H,0A4H,0DDH,00H
            DB 54H,9CH,0D0H,0E4H,00H
; A POR mintái, két képenként.
PORTAB:     DB 0E5H,0EAH,0EFH,0F4H
            DB 07H,4FH,9BH,0E6H,00H
            DB 03H,4EH,97H,0E2H,00H
            DB 0AH,4BH,9AH,0E3H,00H
            DB 06H,53H,96H,0E5H,00H
            DS 7A00H-$
; MAP5: az IMOLARA pálya alaprajza (tools/terkep.js); a formája a MAP1-ével egyező.
MAP5:       DB 1AH,09H,1AH,08H,19H,07H,19H,07H,18H,06H,17H,05H,17H,05H,15H,04H
            DB 14H,03H,12H,02H,11H,02H,11H,02H,10H,02H,10H,01H,0FH,01H,0FH,02H
            DB 0FH,02H,0FH,03H,0EH,03H,0EH,03H,0DH,03H,0CH,04H,0BH,04H,0AH,05H
            DB 0AH,06H,09H,07H,08H,08H,07H,09H,07H,0AH,06H,0AH,06H,0BH,06H,0BH
            DB 06H,0BH,06H,0CH,06H,0CH,05H,0DH,04H,0DH,03H,0DH,03H,0EH,02H,0EH
            DB 01H,0EH,01H,0EH,01H,0EH,01H,0FH,01H,0FH,01H,0FH,01H,0FH,02H,10H
            DB 02H,10H,03H,11H,04H,11H,06H,12H,07H,12H,08H,13H,09H,14H,0AH,15H
            DB 0BH,16H,0BH,15H,0CH,15H,0CH,14H,0DH,14H,0DH,13H,0EH,12H,0EH,11H
            DB 0EH,10H,0EH,0FH,0EH,0EH,0EH,0DH,0FH,0DH,0FH,0DH,0FH,0CH,0FH,0CH
            DB 10H,0CH,10H,0CH,11H,0CH,12H,0DH,13H,0DH,14H,0EH,14H,0FH,15H,0FH
            DB 16H,10H,17H,11H,18H,11H,18H,12H,18H,12H,18H,13H,19H,13H,19H,13H
            DB 19H,13H,1AH,13H,1BH,13H,1CH,13H,1DH,13H,1DH,13H,1EH,13H,1EH,12H
            DB 1FH,12H,1FH,12H,20H,11H,21H,11H,22H,11H,22H,10H,23H,10H,23H,10H
            DB 24H,10H,25H,10H,25H,10H,26H,10H,26H,10H,26H,10H,26H,0FH,26H,0FH
            DB 26H,0EH,26H,0EH,26H,0DH,26H,0DH,25H,0DH,24H,0DH,23H,0DH,22H,0DH
            DB 21H,0CH,20H,0CH,20H,0CH,1FH,0CH,1EH,0BH,1CH,0AH,1BH,09H,1AH,09H
            DB 0FFH,1AH,08H,1AH,09H,1AH,0AH,0FFH
; HATTAB: pályánként az ég egyszínű részének színe (két képpont), majd az ég (Z_EG) és a táj
; (Z_TAJ) tömörített képének címe az U2 lapon.
HATTAB:     DB 0C3H,0A0H,88H,0B4H,89H   ; SILVERTON
HATTAB2:    DB 03H,6CH,8CH,86H,8DH   ; IMOLARA
HATTAB3:    DB 0C3H,0F3H,8FH,9FH,90H   ; VALDORA
HATTAB4:    DB 0C3H,23H,93H,0DCH,93H   ; KORVAL RING
HATTAB5:    DB 0C3H,50H,95H,00H,96H   ; MONTE ROVO
KOCSIC:     DW 98D8H   ; a Z_KOCSI címe
FOKEPC:     DW 9AE0H   ; a Z_FOKEP címe

; =============================================================================
;  ZFOLY, ENGFX – a menü zenéjének folytatása és a motorhang finomítása
;  (a tulajdonos kérése, 2026-12-17). Az U1 eddig üres részén, a FOKEPC után.
; =============================================================================
; --- ZFOLY: a FOCIM hívja, amikor a címképről a választótáblára lépünk. A NEWRACE
;     lépései (NR_INI, SELIN) a hullámtáblák helyére rajzolnak, ezért a zene közben
;     elhallgat, és a MUSGO a kezdetére állítja. A lejátszó állását (MTCK, MSPD, a két
;     csatorna 16-16 bájtja, együtt 34 bájt) előbb a ZBUF-ba mentjük, a MUSGO után
;     visszaírjuk: a zene onnan folytatódik, ahol a címképnél abbamaradt. A visszaírás
;     tiltott megszakítással történik, mert a képkezdeti MUSFR ugyanezeket olvassa; a
;     MUSON utáni első képkezdet még előtte van (kb. 20 ms múlva jönne).
;     Változik: minden, kivéve IY.
ZFOLY:      LD HL,MTCK            ; a lejátszó állása: tempószámláló, két csatorna
            LD DE,ZBUF
            LD BC,34
            LDIR
            CALL NR_INI           ; a menü képe; ezalatt nincs zene
            CALL SELIN            ; a választótábla, a zene a kezdetéről indulna
            DI
            LD HL,ZBUF            ; vissza a mentett állás
            LD DE,MTCK
            LD BC,34
            LDIR
            EI
            RET
; ---------------------------------------------------------------------------
;  ENGFX – a motorhang egy képe, a SOUND (SN_KEEP) folytatása. Az ENGT a sebességhez
;  tartozó alaphangot adja; erre három dolog kerül:
;  1. fordulat: gázzal (C = 0B0H) képenként eggyel nő az ENGR (legfeljebb 8), gáz
;     nélkül eggyel csökken (0-ig), így a hang gázadásra felfut, elengedésre leesik;
;  2. remegés: a JT négy értéke képenként váltja egymást (1, 3, 2, 4), ettől nem
;     egyenletes, hanem „brummogó” a hang;
;  3. váltás: a fokozatot a GEARB határaiból számolja. Felváltáskor 3 képig halk (4)
;     a hang, mint a versenyautók gyújtáskimaradásánál, és a fordulat nulláról indul;
;     visszaváltáskor az ENGR 12-re ugrik: rövid gázfröccs, ami aztán lecseng.
;  A hang emelése (4096 - PITCH) * k / 128, k = ENGR + remegés (1–16): egységenként
;  kb. 0,8 %, legfeljebb kb. 13 %. A (4096 - PITCH) / 16 helyett a 256 - PITCH / 16
;  közelítést használja; a hiba legfeljebb egy egység, nem hallható.
;  Be: HL = az ENGT szava (L páros: a sebesség), C = hangerő a felső négy biten
;  (0B0H gázzal, 70H gáz nélkül, 0 a pöfögés szünetében). Ki: JP SN_OUT, DE = a szó.
;  Változik: AF, BC, DE, HL. Ellenőrzött (könyv, képről): f = 195312,5 / (4096 - PITCH)
;  Hz, tvc-sound.md.
; ---------------------------------------------------------------------------
ENGFX:      LD A,L                ; a sebesség (páros): ebből a fokozat
            PUSH HL
            LD HL,GEARB
            LD B,0
MO_1:       CP (HL)
            JR C,MO_2             ; ez alatti határ: B a fokozat (0–5)
            INC HL
            INC B
            JR MO_1               ; a tábla 0FFH-val zárul, a sebesség ennél kisebb
MO_2:       LD HL,ENGG
            LD A,B
            SUB (HL)              ; > 0: felváltott, < 0: visszaváltott
            LD (HL),B
            INC HL                ; ENGR
            JR Z,MO_4
            JR C,MO_3
            INC HL                ; ENGC
            LD (HL),3             ; felváltás: 3 képig halkabb
            DEC HL
            LD (HL),0             ; a fordulat a fokozat aljáról indul
            JR MO_4
MO_3:       LD (HL),12            ; visszaváltás: gázfröccs
MO_4:       LD A,C
            CP 0B0H               ; gáz: a sebesség nem csökken
            LD A,(HL)             ; ENGR; a jelzőbitek maradnak
            JR NZ,MO_5
            INC A                 ; gázzal felfut
            CP 9
            JR C,MO_6
            LD A,8                ; legfeljebb 8 (a gázfröccs is ide esik vissza)
            JR MO_6
MO_5:       SUB 1                 ; gáz nélkül leesik
            ADC A,0               ; 0 alá nem: 0FFH + átvitel = 0
MO_6:       LD (HL),A
            LD B,A                ; B = fordulat
            INC HL                ; ENGC
            LD A,(HL)
            OR A
            JR Z,MO_7
            DEC (HL)
            LD C,40H              ; felváltás közben 4-es hangerő
MO_7:       LD A,(HPH)            ; képenként eggyel nő
            AND 3
            ADD A,LOW JT          ; a JT nem lépi át a laphatárt
            LD L,A
            LD H,HIGH JT
            LD A,(HL)
            ADD A,B
            LD B,A                ; B = k = fordulat + remegés, 1–16
            POP HL                ; az ENGT szava
            LD E,(HL)
            INC L
            LD D,(HL)             ; DE = PITCH (0–0FFFH)
            LD A,E
            AND 0F0H
            OR D
            RRCA
            RRCA
            RRCA
            RRCA                  ; A = PITCH / 16 (legalább 1)
            NEG                   ; A ≈ (4096 - PITCH) / 16, 69–255
            PUSH DE
            LD E,A
            LD D,0
            LD HL,0
MO_8:       ADD HL,DE             ; HL = A * k, legfeljebb 4080
            DJNZ MO_8
            SRL H
            RR L
            SRL H
            RR L
            SRL H
            RR L                  ; HL = (4096 - PITCH) * k / 128
            POP DE
            ADD HL,DE             ; nagyobb PITCH: magasabb hang; legfeljebb 0C40H
            LD A,H
            OR C                  ; a hangerő a felső négy bitre
            LD D,A
            LD E,L
            JP SN_OUT
; GEARB: a fokozatok felső sebességhatára (a gen.js GEAR táblája szerint), 0FFH zárja.
GEARB:      DB 26H,48H,6CH,92H,0BCH,0FFH
; JT: a remegés képenként, egy lapon belül (7BC4H–7BC7H).
JT:         DB 01H,03H,02H,04H
; --- TB_PNEV: a pálya neve az eredménytábla vagy a START GRID címsorába (a TB_HEAD és a TB_FEL
;     folytatása; a TB_HEAD 5440H-ig tartó helyére már nem fért). Be: DE = videocím.
;     Változik: AF, BC, DE, HL.
TB_PNEV:    LD A,(TRKNO)
            LD HL,TNAMES
            JP PNAME
; --- CD_ALL: a CK_DNF dönt vele, amikor mind a hét ellenfél célba ért, a játékos pedig még nem. A verseny csak
;     akkor ér véget, ha a játékos autója legalább 5 mp-ig (250 hívás, a CLOCK egyszer fut képenként) egyfolytában áll
;     (SPD = 0). Amíg halad, a számláló nullázódik, és a játékos célba érhet, a saját idejével. Számlálónak a CNT-t
;     használja: a rajtlámpa számlálója a lámpák után 0, és a verseny alatt mást nem tárol.
;     Biztonsági határ: ha a versenyidő eléri a 7500H képet (9:59.04), akkor is vége. Az óra percjegye egyjegyű, és a
;     0FF00H fölötti RACET a „nem ért célba” jele (AUTOP2, PT_X), ezért a nagyon lassan haladó autó sem futhat túl rajta.
;     Ki: Z = a verseny véget ér, ekkor HL = LAP (a CD_GO ezt várja); NZ = tovább. Változik: AF, HL.
CD_ALL:     LD A,(FINCNT)
            CP 7
            RET C                 ; még nincs mind célban: C, NZ
            LD A,(LAPS)
            LD HL,LAP
            CP (HL)
            RET C                 ; a játékos most ért be: a NEWLAP dönt (C, NZ)
            LD A,(RACET+1)
            CP 75H                ; 7500H kép = 9:59.04
            JR NC,CA_END          ; 7BF8H − (7BE4H + 2) = 12H
            LD HL,(SPD)
            LD A,H
            OR L
            LD HL,CNT
            JR Z,CA_1             ; áll
            LD (HL),0             ; halad: elölről kell kivárni az 5 mp-et
            RET                   ; NZ (az OR óta)
CA_1:       INC (HL)
            LD A,(HL)
            CP 250                ; 250 kép = 5 mp
            RET C                 ; még nem telt le: NZ
CA_END:     LD HL,LAP
            XOR A                 ; Z: vége
            RET
            DS 7E00H-$

; =============================================================================
;  KICSOMAGOLÁS – a verseny közben nem használt adatok tárolása
;  A fájl vége (8000H-tól) betöltéskor az U2 RAM-lapra kerül. Futás közben ott
;  a videomemória látszik, ezért az U2 csak raktár: ZX0-val tömörített adatok
;  vannak benne, és csak a kicsomagolás idejére lapozzuk be.
;    Z_EG1–5, Z_TAJ1–5 a pályák ege és tája -> SKYBUF (U2), lásd BG_SZEL
;    Z_CIM             a címgrafika -> TITBUF (a HEGY2 helye, csak átmenetileg)
;    Z_ZENE            a kotta -> PATTAB (U3, induláskor egyszer)
;  A HEGY1 és a HEGY2 helyén zene közben a hullámtáblák vannak, ezért a zene
;  előtt a MUSGO, verseny előtt a SCENE (BG_HEGY) állítja elő, ami éppen kell.
;
;  UNPACK – Be: HL = a tömörített adat az U2-n, DE = cél bármely
;  lapon (a 8000H–BFFFH itt az U2). A megszakítás közben is élhet: a kezelő nem nyúl a 2. laphoz.
;  Változik: AF, BC, DE, HL.
; =============================================================================
UNPACK:     LD A,PAGE_U2
            CALL UP_PG
            CALL DZX0
            LD A,PAGE_SHOW
UP_PG:      LD (P_SAVE),A         ; a könyv szabálya szerint előbb a feljegyzés
            OUT (PORT_PAGE),A
            RET
; --- UPINIT: az indulás utolsó lépése. A kotta az U3 üres végére kerül.
UPINIT:     LD HL,Z_ZENE
            LD DE,PATTAB
            CALL UNPACK
            JP RACE0
            DS 7E35H-$
; --- MUSGO: az A. zene (0 = menü, 1 = eredmény) a hullámtáblákkal együtt. A
;     hegysávnak ekkorra készen kell állnia a képernyőn (HILLW).
MUSGO:      PUSH AF
            CALL MUSGEN
            POP AF
            JP MUSON
; --- TI_UP: a címgrafika a TITBUF-ba. Ki: HL = TITBUF.
TI_UP:      LD HL,Z_CIM
            LD DE,TITBUF
            CALL UNPACK
            LD HL,TITBUF
            RET
; ---------------------------------------------------------------------------
;  DZX0 – a ZX0 (v2) formátum kicsomagolója, Einar Saukas szabadon használható
;  „standard” rutinjának utasításai. Az A a bittároló: a legfelső bitje jön,
;  és ha kiürült (0), új bájt töltődik. A verem tetején az utolsó eltolás van
;  (negatív). A hosszak Elias-gamma kódban jönnek: 0 és egy adatbit, míg 1 nem
;  érkezik. Be: HL = forrás, DE = cél. Változik: AF, BC, DE, HL.
; ---------------------------------------------------------------------------
DZX0:       LD BC,0FFFFH          ; a kezdő eltolás 1
            PUSH BC
            INC BC
            LD A,80H              ; üres bittároló
DZ_LIT:     CALL DZ_EL            ; ennyi bájt jön tömörítetlenül
            LDIR
            ADD A,A
            JR C,DZ_NEW           ; 1: másolás új eltolással
            CALL DZ_EL            ; 0: másolás az előző eltolással
DZ_COPY:    EX (SP),HL            ; a forrás a verembe, az eltolás a HL-be
            PUSH HL
            ADD HL,DE             ; a már kibontott adat megismétlendő része
            LDIR
            POP HL
            EX (SP),HL
            ADD A,A
            JR NC,DZ_LIT
DZ_NEW:     POP BC                ; a régi eltolás már nem kell
            LD C,0FEH
            CALL DZ_E1            ; az eltolás felső része, fordított bitekkel
            INC C
            RET Z                 ; 256: az adat vége
            LD B,C
            LD C,(HL)             ; az alsó 7 bit és a hossz első bitje
            INC HL
            RR B
            RR C
            PUSH BC
            LD BC,1
            CALL NC,DZ_E3
            INC BC
            JR DZ_COPY
DZ_EL:      INC C                 ; a hossz legfelső bitje
DZ_E1:      ADD A,A
            JR NZ,DZ_E2
            LD A,(HL)             ; a tároló kiürült: a következő 8 bit
            INC HL
            RLA
DZ_E2:      RET C                 ; 1: a szám véget ért
DZ_E3:      ADD A,A
            RL C
            RL B
            JR DZ_E1
; ---------------------------------------------------------------------------
;  KIS SEGÉDRUTINOK – az ellenfelek kódjából ide kerültek, mert ott nincs hely
; ---------------------------------------------------------------------------
; --- OP_INI: az OPPS eleje. Ki: RANK = 1, HL = CARS.
OP_INI:     LD HL,RANK
            LD (HL),1
            LD HL,CARS
            RET
; --- AI_ACC: HL = HL + 5,5 * DE (DE legfeljebb 255). Egy ellenfél minden 7.
;     képen dönt, így a gyorsulása képenként kb. 0,8-szorosa a játékosénak.
AI_ACC:     ADD HL,DE
            ADD HL,DE
            ADD HL,DE
            ADD HL,DE
            ADD HL,DE
            SRL E
            ADD HL,DE
            RET
; --- CARRST: új verseny: az ellenfelek induló adatai (CARINI) a helyükre, a
;     zene véget ér. Változik: AF, BC, DE, HL.
CARRST:     LD HL,CARINI
            LD DE,CARS
            LD BC,224
            LDIR
            JP MUSOFF
; --- TB_COL: a név színe az eredménytáblában: a csapattárs sötétebb színéből is
;     a világos lesz. Be: A = két egyforma képpont. Változik: AF, HCOL.
TB_COL:     OR 0C0H               ; mindkét képpont I (fényerő) bitje
            LD (HCOL),A
            RET
            DS 7F00H-$
; =============================================================================
;  RAKTÁR AZ U2 LAPON – ZX0-val tömörített adatok (tools/zx0.js), lásd UNPACK
;  A kezdőcímek rögzítettek, így a rajzok és a kotta átírása nem érinti a kódot.
; =============================================================================
; 7F00H–7FFFH: verem futás közben, a fájlban nullák.
            DS 8000H-$
; A választóképernyő címgrafikája (art/cim.txt), kibontva 22 sor x 58 bájt.
Z_CIM:      DB 0A6H,00H,55H,0FFH,00H,26H,0FFH,0AAH,00H,45H,0FEH,0BBH,0B9H,0FEH,13H,0F5H
            DB 0D5H,8CH,7EH,8FH,8DH,85H,0FFH,69H,55H,43H,0F1H,0C7H,8CH,5FH,92H,0E4H
            DB 8CH,22H,0FDH,0A8H,7EH,0F7H,0F2H,7BH,0E4H,0E3H,0F7H,0D4H,0FBH,0E0H,0F8H,0FFH
            DB 0F4H,0DEH,0B8H,0F9H,55H,0DAH,68H,55H,67H,54H,0FCH,0A8H,88H,0F6H,0FFH,0FCH
            DB 0FCH,0F3H,0F9H,0EFH,0FFH,0FFH,0DEH,0F2H,0FFH,0D4H,0FDH,8FH,0BEH,0FFH,9AH,0DAH
            DB 0A8H,1EH,0B6H,3FH,96H,0FFH,0FFH,0EEH,8CH,79H,98H,0F3H,0B2H,0F7H,0FFH,8CH
            DB 96H,0DAH,0F5H,0FCH,8CH,0FFH,0B8H,0B2H,0F3H,0E6H,0CFH,0B2H,0E8H,0F3H,0FEH,0DFH
            DB 0DAH,6AH,0E1H,8CH,0FDH,0F1H,0FAH,0FFH,0AAH,0C8H,0E7H,72H,0FCH,0E2H,8EH,0F7H
            DB 0DAH,9FH,0D2H,8CH,0DH,0C7H,98H,0E8H,8CH,00H,5FH,0E5H,0DFH,0DAH,0A2H,0EAH
            DB 0FEH,0DCH,0E6H,0F6H,0E3H,54H,0FBH,0DCH,88H,0FBH,0EEH,0F8H,0FBH,0E9H,0FEH,88H
            DB 0F7H,0FBH,0BEH,0F8H,8EH,0DAH,7EH,0F7H,0F2H,0EBH,0FFH,0ECH,0AAH,0F9H,44H,0A8H
            DB 7FH,0F4H,0FFH,0E4H,0F9H,0EDH,0FFH,0FEH,0E6H,0CFH,0BEH,0F2H,0FBH,0C5H,0BEH,8FH
            DB 0E6H,0C2H,0DAH,9EH,3AH,0CCH,0CCH,0F9H,44H,0A7H,88H,0FFH,0ECH,0EFH,0F8H,0FFH
            DB 0E0H,0FFH,0FDH,0CAH,0F4H,0B9H,44H,0BAH,0F3H,0DAH,0F8H,0F3H,0E5H,8CH,4AH,44H
            DB 5AH,44H,0F8H,0F5H,0B4H,7CH,8CH,0E7H,0CEH,0DFH,0B0H,8CH,79H,0F6H,0E7H,7EH
            DB 0F9H,0FEH,0CH,0F3H,0D8H,0FCH,60H,0DAH,0FFH,0F3H,0FBH,8CH,7DH,0DEH,0E6H,8CH
            DB 84H,88H,3DH,0F4H,0F7H,0C6H,87H,96H,93H,8CH,0CDH,0A4H,0DDH,24H,0DFH,70H
            DB 0E5H,93H,8CH,0E0H,0F3H,0FEH,0F3H,06H,0E4H,0BBH,0FEH,0FH,8CH,56H,0F0H,0FFH
            DB 0FCH,3CH,0FEH,0DDH,9CH,0E1H,8CH,02H,3CH,55H,0AAH,0FCH,1EH,8CH,1AH,88H
            DB 62H,44H,88H,11H,35H,55H,58H
            DS 8200H-$
; A kotta (tools/zene.js), kibontva az FE00H-tól: a minták címei (PATTAB), a minták és
; a két zene két-két sorrendlistája. A kódok leírása: CHROW.
Z_ZENE:     DB 41H,3AH,28H,0FEH,33H,0FEH,3EH,0FEH,49H,0FEH,54H,0FEH,5EH,0FEH,68H,0FEH
            DB 71H,0FEH,84H,0FEH,97H,0FEH,0AAH,0FEH,0BDH,0FEH,0C8H,0FEH,0D1H,0FEH,0DAH,0FEH
            DB 0E3H,0FEH,0EDH,0FEH,0F6H,0FEH,00H,0FFH,09H,0FFH,64H,42H,2DH,30H,41H,34H
            DB 32H,30H,43H,2DH,0EAH,28H,2BH,2DH,66H,30H,45H,2DH,41H,86H,9FH,29H
            DB 0D4H,22H,2FH,32H,87H,37H,35H,34H,43H,32H,0C9H,0A8H,0EEH,43H,37H,34H
            DB 0ECH,0DFH,0AFH,41H,43H,0BDH,0BAH,0EDH,45H,0EFH,2FH,8AH,2CH,2FH,03H,65H
            DB 40H,00H,04H,07H,0CH,07H,04H,0E6H,0F4H,10H,0CH,07H,7EH,0DAH,9AH,03H
            DB 03H,0A2H,03H,8AH,0FH,03H,6AH,63H,1EH,80H,00H,0CH,00H,81H,0F8H,0EAH
            DB 0F0H,80H,0FH,0DAH,0EH,0FDH,6EH,81H,81H,82H,43H,18H,41H,2BH,40H,2BH
            DB 2BH,8EH,34H,37H,40H,0AAH,39H,37H,8EH,35H,39H,2EH,0AAH,37H,35H,0AFH
            DB 32H,0EFH,0BDH,0D0H,0E9H,8BH,0B6H,34H,6AH,0E3H,2DH,9AH,30H,45H,0DFH,0D1H
            DB 0EFH,77H,0A6H,0BAH,0A3H,32H,0B5H,47H,0FBH,77H,0CBH,32H,0ADH,43H,41H,9EH
            DB 0F3H,07H,41H,81H,0F7H,0F7H,0CH,0ECH,0A9H,2DH,0FFH,7AH,0FCH,01H,0FCH,02H
            DB 0FCH,03H,0FCH,0F1H,04H,0AAH,05H,06H,0F5H,0E0H,93H,07H,25H,07H,27H,08H
            DB 29H,0F8H,0FDH,0F0H,0E1H,07H,24H,0FDH,9AH,0FEH,1FH,0FFH,09H,11H,0DH,0B9H
            DB 0FH,0F0H,8FH,0AH,0CH,0E0H,5FH,0E8H,3AH,0FDH,0DH,0A8H,0FH,0A4H,0CH,0AH
            DB 0AAH,0FEH,52H,0FFH,0BH,0FBH,0CH,0DH,0AAH,0EH,0FH,0AAH,10H,11H,0A1H,12H
            DB 0AAH,0FEH,85H,0FFH,13H,13H,0CH,0BBH,0EH,0FFH,10H,0EAH,0F0H,0AH,75H,0FEH
            DB 98H,0FFH,55H,58H
            DS 8400H-$
; A díjátadó képe (art/dobogo.bmp), kibontva a teljes képernyő. Legfeljebb 1584 bájt lehet (ESMENT).
Z_DIJ:      DB 95H,00H,00H,06H,0BDH,0FFH,0F8H,51H,77H,04H,55H,1EH,0F1H,02H,01H,03H
            DB 17H,3FH,3FH,3FH,43H,03H,3BH,0FFH,83H,0E4H,0FBH,0F0H,1BH,43H,0AFH,92H
            DB 2BH,0F1H,9AH,80H,83H,1AH,43H,39H,0F0H,06H,0E7H,83H,80H,81H,00H,4AH
            DB 83H,50H,0AH,41H,04H,18H,2AH,03H,0FFH,0FFH,0EBH,43H,41H,2FH,57H,91H
            DB 9EH,0E0H,0F1H,0F0H,0ABH,00H,5BH,0D7H,0BDH,80H,00H,02H,81H,43H,16H,64H
            DB 56H,0FCH,43H,42H,7DH,03H,0FCH,0A9H,80H,0BCH,03H,00H,03H,0E3H,0A1H,9BH
            DB 0FCH,0E9H,0DEH,60H,00H,0A4H,41H,13H,0DFH,0E0H,0E7H,0C4H,00H,7FH,0F1H,00H
            DB 40H,0A0H,43H,4AH,83H,40H,3AH,61H,43H,47H,0C4H,00H,5AH,83H,05H,5AH
            DB 03H,69H,83H,11H,29H,43H,0A1H,03H,00H,0A4H,43H,44H,0A0H,83H,0AH,03H
            DB 14H,68H,0C3H,52H,85H,83H,1AH,03H,54H,4AH,0C3H,14H,0A1H,43H,42H,94H
            DB 01H,0A4H,03H,45H,0A4H,43H,0AH,0C3H,55H,68H,0C3H,40H,2EH,0FCH,0FEH,3DH
            DB 00H,68H,83H,16H,84H,03H,79H,80H,0E4H,00H,1AH,83H,56H,82H,0FDH,94H
            DB 7CH,4EH,80H,7DH,00H,28H,43H,44H,88H,0A9H,0FEH,88H,0BCH,56H,44H,0A5H
            DB 43H,79H,80H,0E1H,00H,69H,03H,44H,0A5H,83H,52H,94H,43H,28H,83H,40H
            DB 0A0H,03H,0AH,01H,11H,0AH,56H,0AH,0A9H,52H,94H,83H,29H,43H,4EH,80H
            DB 7DH,00H,06H,22H,03H,0FDH,25H,7CH,03H,13H,9FH,80H,0F1H,59H,0B0H,5DH
            DB 75H,50H,3AH,01H,56H,28H,29H,51H,0A5H,43H,3FH,80H,0D1H,00H,6AH,03H
            DB 20H,0BCH,03H,56H,84H,03H,3FH,80H,0D4H,00H,22H,56H,29H,11H,0A1H,03H
            DB 03H,0F1H,81H,00H,0A4H,43H,00H,0A5H,41H,03H,0C8H,0FBH,00H,13H,0E5H,0B9H
            DB 00H,4FH,81H,0C2H,00H,92H,43H,91H,03H,69H,83H,0BH,00H,0BDH,0FEH,00H
            DB 17H,0FDH,80H,00H,16H,09H,14H,3CH,3CH,28H,0AH,83H,4AH,03H,10H,0A4H
            DB 03H,0A1H,43H,6FH,0FCH,80H,0BDH,0FCH,00H,07H,0C1H,8BH,73H,39H,7BH,0D1H
            DB 00H,20H,85H,17H,3FH,3FH,2BH,0A0H,43H,42H,85H,83H,0FEH,80H,00H,55H
            DB 0A1H,43H,28H,0F0H,28H,0B0H,06H,85H,83H,28H,03H,07H,9EH,80H,00H,1AH
            DB 83H,40H,35H,2BH,00H,0A9H,0C0H,00H,28H,83H,4FH,80H,0E4H,00H,0AH,03H
            DB 05H,88H,54H,0A8H,5AH,0C3H,41H,3EH,81H,00H,12H,94H,43H,7DH,0FFH,95H
            DB 00H,0A5H,0C3H,53H,0F0H,0C1H,00H,18H,84H,0FFH,0FFH,0A1H,43H,5CH,0C1H,40H
            DB 0FEH,80H,00H,41H,0D3H,0A9H,60H,00H,28H,03H,0B8H,03H,00H,0AH,03H,15H
            DB 0FDH,81H,00H,79H,80H,0F6H,00H,95H,83H,28H,17H,0A4H,6BH,0A1H,0C3H,22H
            DB 0F4H,0F8H,10H,68H,17H,0A5H,2BH,7FH,80H,81H,00H,0A4H,03H,18H,95H,3FH
            DB 6BH,82H,52H,0F5H,0FAH,0A1H,02H,80H,43H,4DH,0D0H,0FFH,0C7H,40H,8EH,80H
            DB 00H,15H,0D2H,0A8H,0BFH,0E9H,40H,0FDH,30H,00H,0A2H,0F0H,84H,0F0H,0DH,3BH
            DB 28H,83H,0D3H,00H,0FDH,80H,00H,0A0H,83H,02H,20H,54H,0A8H,0AH,52H,0AH
            DB 21H,57H,5BH,30H,91H,00H,0F8H,81H,00H,29H,83H,39H,80H,0F5H,00H,0F6H
            DB 81H,00H,15H,0A6H,03H,0D4H,0B0H,31H,0C0H,0F5H,0C1H,0F7H,30H,00H,53H,0DEH
            DB 00H,80H,7DH,00H,28H,97H,0A1H,2BH,19H,80H,3CH,3CH,0A9H,0A5H,43H,98H
            DB 52H,0F0H,0F0H,43H,0E1H,7FH,00H,7FH,81H,00H,5FH,80H,0F6H,00H,80H,83H
            DB 0F7H,80H,0D7H,00H,0FH,0A8H,80H,00H,0D8H,00H,28H,41H,1DH,0F7H,30H,00H
            DB 5FH,80H,78H,00H,29H,83H,7EH,81H,00H,03H,8EH,80H,00H,16H,20H,0F4H
            DB 0F8H,43H,5FH,30H,91H,00H,0FEH,81H,0F9H,00H,05H,0F9H,81H,00H,0DH,3CH
            DB 0A8H,82H,00H,84H,43H,0F5H,00H,0D9H,00H,5FH,80H,0F4H,00H,0FDH,80H,85H
            DB 00H,6FH,52H,00H,0A4H,61H,0AH,43H,16H,21H,3CH,3CH,0AH,52H,0AH,21H
            DB 01H,3FH,80H,0C0H,00H,0A0H,21H,69H,41H,07H,5FH,30H,0C0H,00H,39H,0D0H
            DB 3FH,80H,84H,00H,88H,0F0H,70H,89H,0B0H,0B0H,58H,20H,02H,54H,0A8H,01H
            DB 18H,81H,0F4H,0F8H,3DH,80H,0C9H,30H,3FH,0D0H,0FDH,80H,00H,3FH,80H,91H
            DB 00H,0DFH,0A9H,81H,60H,00H,68H,0A1H,34H,97H,0D0H,7EH,30H,00H,43H,0F5H
            DB 0A9H,00H,0E3H,80H,0D7H,00H,0F6H,80H,00H,01H,0FCH,0F1H,00H,0A5H,21H,33H
            DB 30H,36H,00H,14H,0FFH,80H,00H,0A0H,83H,7CH,80H,0E5H,00H,68H,03H,02H
            DB 26H,70H,0B0H,91H,43H,0AH,83H,7FH,80H,90H,00H,22H,0F0H,0F0H,04H,89H
            DB 0B0H,50H,5FH,30H,33H,00H,57H,0DFH,00H,81H,0E8H,00H,83H,4FH,80H,38H
            DB 00H,12H,84H,43H,39H,0B0H,0F5H,00H,1FH,0B1H,85H,00H,88H,0FCH,52H,88H
            DB 0A1H,0FCH,46H,85H,0C3H,0D9H,00H,4FH,80H,76H,00H,5AH,83H,14H,3CH,81H
            DB 2FH,0A8H,0F7H,97H,50H,61H,00H,0E1H,0B0H,0E5H,00H,7DH,80H,0F0H,50H,0E0H
            DB 00H,0E4H,0B0H,0F0H,00H,30H,9FH,0A8H,00H,57H,25H,00H,7DH,80H,0E0H,00H
            DB 5FH,0B1H,95H,00H,0A5H,21H,56H,95H,21H,48H,9CH,70H,0B0H,06H,00H,02H
            DB 8DH,01H,20H,0B0H,79H,00H,0FH,81H,0D3H,00H,9EH,80H,00H,5FH,80H,78H
            DB 00H,58H,81H,0B0H,0D2H,0B8H,0FFH,0FEH,4DH,30H,0B0H,3FH,71H,80H,29H,52H
            DB 68H,43H,56H,81H,43H,0F4H,00H,0DH,77H,30H,0D4H,00H,0B8H,00H,0FEH,4DH
            DB 30H,0B0H,0F5H,00H,2EH,3FH,0FEH,06H,0E4H,00H,00H,0A0H,21H,02H,0E4H,7FH
            DB 80H,28H,43H,1FH,00H,56H,94H,7FH,62H,70H,0B0H,55H,3FH,81H,00H,50H
            DB 0F9H,0B1H,00H,06H,20H,7EH,0BDH,4FH,0B1H,90H,00H,7FH,81H,00H,51H,0A1H
            DB 0FCH,13H,0AH,0A9H,82H,3DH,00H,68H,0FCH,44H,0E8H,81H,02H,0DCH,00H,07H
            DB 19H,28H,0DH,85H,00H,3CH,80H,0FH,00H,11H,30H,90H,28H,0E4H,00H,4CH
            DB 24H,28H,39H,00H,13H,18H,0A8H,5EH,00H,15H,0E5H,80H,0DH,30H,0B0H,0E1H
            DB 00H,48H,21H,7EH,0FCH,0FCH,0BDH,74H,0D7H,0B0H,94H,80H,35H,85H,0B0H,0F0H
            DB 80H,0FCH,0E3H,80H,3DH,0FEH,0F0H,80H,56H,09H,7FH,0BFH,7FH,0BFH,43H,85H
            DB 0FEH,0E4H,80H,5DH,21H,0B0H,73H,80H,1FH,80H,46H,84H,7FH,62H,0FH,0FH
            DB 54H,38H,85H,0C8H,01H,01H,80H,28H,7FH,0E5H,80H,58H,25H,01H,01H,02H
            DB 02H,43H,0E4H,85H,00H,0F8H,83H,00H,42H,64H,2EH,0CH,0CH,7DH,80H,13H
            DB 0DCH,00H,0DDH,84H,85H,00H,22H,2EH,1DH,43H,0D0H,80H,3DH,00H,66H,0FFH
            DB 0FFH,0BFH,44H,3DH,80H,03H,35H,00H,0A0H,3FH,52H,95H,3FH,0F4H,80H,5FH
            DB 00H,5DH,0C1H,00H,7DH,80H,17H,89H,01H,00H,00H,50H,0FDH,0FFH,00H,01H
            DB 0C7H,80H,0F4H,00H,5FH,80H,0F4H,00H,4FH,0FEH,0F0H,00H,0A0H,3FH,5EH,0D8H
            DB 15H,0FFH,00H,80H,45H,0E9H,0FFH,02H,55H,0A0H,00H,01H,55H,75H,55H,58H
; A pályák háttere (art/eg-*.bmp, art/taj-*.bmp), a címük a HATTAB-ban van. Kibontva a
; SKYBUF-ba: Z_EG: az ég alsó része, 56 sor x 64 bájt; Z_TAJ: a horizont sávja, 20 sor x
; 128 bájt (256 képpont). A BG_HEGY ezt soronként kétszer teszi a HEGY1-be és a HEGY2-be.
Z_EG1:      DB 95H,0C3H,55H,6FH,0E3H,0FCH,51H,0DCH,0FEH,45H,8EH,0F7H,0FFH,0FEH,0DDH,0FEH   ; SILVERTON
            DB 06H,0FFH,0D7H,87H,0FEH,0D7H,02H,90H,0FEH,29H,0FFH,2FH,0EBH,0D4H,1EH,02H
            DB 40H,0FDH,8DH,7EH,0F0H,00H,0DH,8EH,0EH,80H,1EH,00H,55H,0DFH,0FH,0FEH
            DB 1EH,00H,55H,0EDH,9AH,0C1H,0FEH,0AFH,0D3H,0FCH,57H,0F5H,03H,80H,0E5H,0C4H
            DB 0E5H,34H,0F8H,0CDH,02H,17H,0E5H,0FFH,0C4H,0F7H,6EH,0CFH,4AH,02H,53H,0DEH
            DB 0FEH,0C0H,1CH,0D3H,3AH,35H,06H,33H,0FAH,5EH,0FFH,93H,0D3H,0DAH,4EH,0FBH
            DB 0F1H,0FEH,0F5H,8EH,0E0H,0B0H,3DH,36H,7DH,06H,5DH,0D7H,0FEH,0D3H,32H,0E1H
            DB 4FH,02H,0FH,0FFH,0DAH,00H,0F3H,0FFH,0FCH,48H,1FH,0E1H,0CFH,0FCH,03H,0C0H
            DB 0FEH,0F7H,0B8H,8BH,76H,0D7H,65H,46H,27H,97H,7FH,3FH,95H,0FCH,0F7H,0BAH
            DB 0BCH,7AH,46H,18H,0F0H,0B7H,0BFH,0FEH,37H,0BAH,7CH,7DH,90H,44H,0E4H,0FEH
            DB 0DH,94H,38H,0B8H,0F3H,0FEH,57H,0F7H,02H,0FCH,44H,0F2H,01H,40H,53H,90H
            DB 00H,32H,3EH,53H,90H,00H,32H,40H,53H,24H,0FEH,1FH,0FCH,54H,0E4H,0FEH
            DB 7DH,02H,54H,0F5H,0FEH,55H,0C3H,0D4H,3CH,0C4H,47H,0F0H,0FEH,0CFH,0F4H,0C4H
            DB 10H,0F7H,0BEH,0C0H,0B4H,0F0H,0CAH,37H,0C4H,7CH,0FEH,3DH,0C0H,1FH,82H,57H
            DB 0D7H,34H,0FDH,0DCH,80H,4DH,5DH,0EAH,2FH,7BH,82H,4FH,80H,57H,47H,16H
            DB 5BH,0FBH,71H,0C8H,35H,28H,0A5H,0F7H,51H,0A0H,0B7H,1DH,49H,22H,47H,16H
            DB 0DEH,07H,60H,70H,0F1H,0FEH,4FH,70H,7CH,80H,57H,76H,70H,0E1H,0F3H,0FEH
            DB 45H,35H,55H,58H
Z_TAJ1:     DB 85H,0F3H,41H,68H,33H,39H,9EH,02H,9EH,51H,0FEH,5FH,08H,51H,0A0H,0B3H   ; SILVERTON
            DB 0BEH,32H,0FDH,71H,81H,73H,5BH,11H,0B9H,0ABH,31H,0FEH,7DH,0E3H,97H,70H
            DB 0C5H,70H,0FDH,0C9H,0EH,3FH,0FEH,93H,6EH,84H,02H,27H,22H,0AAH,32H,0D7H
            DB 0FEH,0B8H,74H,06H,0F7H,0E4H,65H,2EH,7FH,0C8H,0F3H,0FFH,08H,0D7H,76H,0F8H
            DB 8CH,90H,5DH,0C7H,5CH,8DH,8DH,20H,0BFH,0CCH,0A2H,0D3H,0F6H,0C3H,0E6H,85H
            DB 72H,0E1H,0C4H,0E2H,0FFH,20H,00H,0B8H,11H,74H,5BH,73H,0E1H,0B1H,0FEH,0A1H
            DB 00H,0D6H,0C8H,0D8H,0FAH,7AH,0E8H,0DH,77H,0BFH,0CH,0CH,85H,88H,0E7H,0F2H
            DB 0FEH,9CH,4BH,9CH,37H,06H,4EH,0ACH,4EH,0BDH,0FH,50H,14H,3CH,28H,0F5H
            DB 81H,74H,0D9H,72H,36H,0BBH,0E3H,30H,0FEH,0B7H,60H,94H,39H,0ECH,93H,75H
            DB 15H,0FFH,0FFH,31H,30H,93H,0FCH,0DDH,0AFH,6AH,0E9H,0BEH,0F9H,70H,70H,50H
            DB 0FBH,0DCH,0D8H,78H,0F7H,04H,0FFH,0C2H,0A9H,4EH,38H,0BDH,0FFH,34H,3CH,0FEH
            DB 0B3H,0CFH,78H,0FEH,0F2H,0C4H,0F2H,32H,0FEH,61H,00H,10H,30H,86H,14H,20H
            DB 0BCH,0FCH,00H,48H,0BBH,50H,0F0H,0F7H,10H,62H,01H,0AAH,0AAH,13H,0B7H,0D2H
            DB 6AH,0E6H,0FEH,8BH,0F0H,0A0H,0BEH,0F8H,0F2H,0DDH,00H,5EH,0E0H,0FFH,81H,0F0H
            DB 70H,0B0H,0FFH,8FH,32H,22H,73H,0BFH,0C2H,09H,0FEH,0ECH,8EH,0D8H,0FCH,97H
            DB 0F0H,30H,73H,06H,0C8H,02H,7DH,20H,7CH,78H,0B0H,7CH,0FEH,0EEH,71H,70H
            DB 0FFH,0AH,20H,55H,0BFH,0FFH,97H,30H,0BDH,0B3H,3CH,6CH,0BDH,70H,0FEH,33H
            DB 0D6H,3DH,99H,0ABH,0E4H,0B0H,8DH,0FEH,0B6H,3AH,76H,0EDH,0C8H,0E0H,9DH,0FEH
            DB 0FEH,0DFH,2DH,0B9H,8CH,00H,0DDH,30H,0F7H,0F8H,0B8H,0D9H,06H,0AEH,0FCH,87H
            DB 0CFH,54H,0FFH,0FCH,0BAH,0A8H,70H,0EBH,20H,66H,0F5H,0B2H,00H,0B8H,0FH,6CH
            DB 7EH,0A1H,0FEH,7DH,0F0H,0CAH,0FBH,70H,1BH,72H,0F9H,98H,0F9H,29H,44H,0E9H
            DB 0EEH,0F8H,0EEH,0D6H,0EFH,0F4H,0D7H,88H,0CEH,0FBH,0F6H,9CH,8EH,0AH,30H,0EFH
            DB 0C1H,70H,00H,0F4H,89H,0F2H,24H,2EH,37H,35H,77H,0D9H,06H,0EDH,0FFH,38H
            DB 2DH,0FEH,8FH,06H,0D9H,0EDH,00H,50H,9FH,48H,0FH,0B6H,0C4H,5EH,0B9H,34H
            DB 06H,0BCH,20H,0DBH,9DH,0C8H,0DFH,06H,60H,0FBH,0D5H,6CH,0FEH,98H,0EFH,7BH
            DB 07H,0D7H,0DCH,0C6H,0F5H,0ECH,0D7H,0ECH,0E1H,0A8H,0FEH,2EH,0CH,62H,0F0H,34H
            DB 14H,0FBH,10H,0CDH,6EH,0B4H,0B8H,8EH,30H,4AH,77H,82H,3FH,0D9H,0C9H,6FH
            DB 17H,0F8H,0F1H,5BH,40H,67H,06H,3EH,0DCH,01H,69H,0F0H,50H,0A0H,0DAH,10H
            DB 0A0H,30H,0FAH,9EH,0B0H,71H,0E0H,78H,0A0H,0DDH,0AH,0AFH,0B0H,53H,63H,60H
            DB 58H,0B8H,38H,0FFH,0E4H,54H,0D8H,09H,0F3H,0D7H,0F4H,0DDH,0D2H,0ECH,0AAH,00H
            DB 0F3H,0F3H,0CH,87H,0B8H,0E8H,80H,0B0H,0DFH,0F6H,0F8H,3DH,00H,0E2H,54H,7CH
            DB 0E4H,0B2H,50H,5EH,0EH,0FEH,0FFH,0A4H,28H,0BFH,20H,0F7H,7FH,0F3H,05H,0A0H
            DB 0EEH,70H,00H,0B4H,7BH,0D0H,0CH,90H,0FFH,60H,4EH,0BBH,20H,7BH,3FH,0DBH
            DB 0FEH,3AH,0A8H,92H,00H,0EFH,90H,0C0H,0FFH,8CH,0FFH,0F3H,50H,8AH,0FFH,88H
            DB 26H,7BH,0B2H,7FH,29H,0F7H,0FEH,1EH,0AEH,0E3H,48H,08H,0E2H,78H,0C8H,7BH
            DB 0E2H,0F6H,0F2H,0EEH,39H,0BAH,0BFH,10H,0E2H,0F9H,47H,0F3H,0FEH,0DCH,3CH,0FEH
            DB 0F2H,05H,0FEH,20H,0BAH,86H,1FH,0B8H,7BH,0D6H,0AEH,7FH,70H,0FCH,0FEH,40H
            DB 0F0H,0F5H,0FEH,0DCH,0C2H,0B6H,10H,0A2H,0F9H,0E9H,0C0H,7FH,0E9H,0D9H,9CH,0F0H
            DB 0CFH,6EH,3DH,0BCH,0FEH,0BCH,3EH,0DDH,4CH,7AH,45H,0A0H,7BH,0B2H,0C7H,4AH
            DB 0DDH,88H,0DAH,0DAH,10H,6BH,30H,8FH,0D0H,0F0H,0A4H,0B0H,0F0H,0FEH,0F0H,0BCH
            DB 0FFH,0E8H,0FCH,0FDH,8DH,0CCH,0F7H,0D4H,0CCH,44H,97H,6EH,0FDH,0FAH,58H,0E4H
            DB 0BCH,0FDH,88H,0CDH,0EAH,84H,06H,0FAH,0CCH,70H,43H,0C4H,0BCH,3DH,44H,5DH
            DB 0CFH,8EH,0FEH,0E1H,0BCH,37H,12H,7CH,0FCH,0E5H,0CCH,0F1H,0BCH,0F0H,0D4H,0F7H
            DB 0E8H,0DFH,48H,44H,17H,55H,55H,80H
Z_EG2:      DB 95H,03H,55H,0A5H,0BH,57H,80H,00H,02H,0F5H,07H,0FCH,1FH,00H,55H,0AFH   ; IMOLARA
            DB 07H,0FCH,51H,89H,0BH,0FH,54H,0F5H,00H,5BH,0FH,0D1H,0FEH,10H,0A1H,8FH
            DB 68H,0FH,51H,88H,4FH,0CFH,47H,94H,78H,7CH,0FEH,77H,0C2H,03H,71H,48H
            DB 1DH,97H,0D2H,0C4H,7AH,77H,0CEH,75H,0C5H,14H,03H,91H,98H,2EH,8DH,0FEH
            DB 68H,0CFH,06H,20H,8FH,8DH,47H,59H,14H,1EH,00H,45H,0F5H,0FCH,18H,80H
            DB 0FH,4EH,18H,81H,0CEH,8FH,0E0H,0C4H,7DH,44H,1BH,0CDH,08H,0EAH,4FH,0BCH
            DB 1BH,4EH,0D5H,0FEH,0A4H,4FH,7DH,0C4H,7BH,01H,0CCH,85H,0FCH,22H,0ECH,0ADH
            DB 1FH,0D0H,5BH,4EH,85H,0FEH,6AH,5EH,8AH,0FCH,4EH,01H,0A0H,0CCH,56H,0A9H
            DB 0ECH,0FCH,0A2H,0ECH,91H,0CCH,4AH,0DCH,0A0H,0FCH,0E3H,6AH,0CAH,0FEH,0CCH,14H
            DB 68H,0FCH,42H,0F0H,0ECH,80H,0DH,0E1H,0EFH,0FEH,0D9H,42H,77H,0D6H,57H,68H
            DB 02H,0F8H,0FDH,0FFH,0F9H,0BEH,5DH,81H,0D6H,7EH,13H,01H,67H,0FFH,0FFH,0FEH
            DB 90H,0C6H,0E4H,0FEH,0E5H,00H,3FH,02H,0F3H,0FFH,0F5H,00H,40H,0EDH,02H,0BFH
            DB 0FEH,01H,0FEH,14H,99H,0FCH,0DCH,0DDH,0AAH,0DCH,0CCH,41H,5DH,74H,0E4H,0EBH
            DB 0E8H,0EEH,0F4H,0FEH,84H,92H,75H,0D7H,0E6H,7AH,02H,0FDH,0FFH,0FEH,0E1H,0D7H
            DB 30H,90H,0FEH,0E1H,82H,0F7H,0FEH,0DFH,80H,0ACH,5CH,0E1H,0DFH,0FCH,0FH,00H
            DB 7FH,5DH,0CCH,4BH,0ECH,0D5H,0FEH,0F5H,00H,78H,0FEH,43H,93H,00H,0D6H,0D0H
            DB 0E1H,0ECH,0FCH,1FH,80H,7DH,0D4H,38H,00H,01H,0E1H,0FEH,5FH,80H,7DH,0FCH
            DB 28H,0DCH,15H,0F7H,80H,0D7H,9CH,55H,55H,80H
Z_TAJ2:     DB 84H,0FCH,48H,95H,54H,0FCH,46H,3DH,0A8H,00H,00H,54H,0A5H,0A8H,41H,8EH   ; IMOLARA
            DB 0ECH,0CCH,0FEH,9EH,88H,00H,0CCH,06H,45H,89H,0CCH,0DCH,0A0H,0A8H,05H,0FAH
            DB 6DH,0FFH,4EH,67H,0AH,00H,4EH,0DEH,0EFH,0F9H,0FEH,36H,0A0H,04H,0FEH,9FH
            DB 0F9H,0A3H,0BDH,44H,0FEH,0F4H,04H,4BH,8DH,8EH,0FFH,88H,05H,0FBH,0B2H,00H
            DB 0F8H,0BEH,05H,0E5H,0FCH,0EFH,0FFH,0DCH,04H,17H,0FEH,0B8H,0FFH,0F5H,08H,88H
            DB 0A8H,00H,00H,0E7H,0FCH,0C1H,9AH,0D8H,0BEH,5FH,79H,0DDH,0A3H,70H,0EBH,0FDH
            DB 0FH,8EH,71H,0FH,0AH,0F9H,0A7H,44H,0A8H,44H,4EH,0CDH,0FEH,0C0H,5EH,0FFH
            DB 9AH,98H,0C8H,9AH,0B3H,54H,97H,87H,0FEH,0E4H,0CDH,1CH,0FDH,43H,0EAH,0DDH
            DB 0BEH,0EFH,0FFH,54H,0C6H,7FH,0E0H,0DFH,0CCH,0FEH,0EEH,70H,0FFH,0FFH,0A8H,0F7H
            DB 0FEH,8EH,0DEH,0C0H,36H,06H,57H,82H,0FEH,0F7H,88H,0A2H,87H,98H,93H,44H
            DB 0D7H,0FFH,4CH,7FH,0F6H,62H,0A2H,7AH,0CCH,8CH,0CH,0FEH,91H,4EH,0A7H,0FH
            DB 0ABH,0CH,0A8H,63H,0FAH,0FDH,0FBH,0E0H,0FDH,47H,0FEH,0DBH,78H,54H,92H,06H
            DB 0FFH,44H,9CH,0FEH,7FH,9AH,0EFH,5EH,0DH,9CH,0F9H,0FDH,0FEH,0F9H,0BDH,0FEH
            DB 76H,0B2H,37H,0C0H,23H,08H,20H,0BBH,0AAH,0FCH,0EAH,0FFH,0E0H,05H,3DH,0FCH
            DB 0AFH,0FH,02H,0FFH,0BH,0F9H,5EH,7EH,0B7H,0CEH,3CH,23H,33H,0CEH,0DDH,0FEH
            DB 6BH,19H,05H,8EH,9CH,0FDH,0E3H,0EH,0B2H,0CBH,0FCH,0CH,0F3H,0E1H,5CH,4FH
            DB 72H,97H,0FEH,6DH,0D2H,6FH,4DH,04H,0BFH,0E6H,0FEH,0AH,20H,0EH,5FH,9BH
            DB 3DH,0E9H,0D1H,0C7H,6EH,0DFH,0FEH,0BCH,2EH,0CH,0C0H,0B8H,0EH,8EH,0DCH,93H
            DB 92H,0A4H,23H,00H,0AH,0FFH,0FBH,04H,68H,7EH,5EH,8CH,04H,0A7H,93H,05H
            DB 0FCH,0FDH,37H,50H,0DFH,0C2H,0EAH,0EDH,7EH,04H,0BEH,24H,0C1H,6EH,78H,0F2H
            DB 0F3H,56H,67H,0AH,0F3H,0FDH,0A6H,0D7H,0FEH,97H,0AAH,0CDH,0E4H,0EAH,40H,10H
            DB 0FDH,25H,01H,0A2H,3BH,0BDH,00H,0EFH,26H,00H,69H,7FH,00H,4FH,0AFH,0F0H
            DB 0EH,0CAH,77H,0C6H,0DBH,01H,04H,62H,0A6H,24H,0AH,00H,0E3H,0E8H,8EH,56H
            DB 6AH,0F9H,0FEH,84H,0EH,0CH,0EH,3EH,0AFH,9EH,32H,92H,0EH,36H,21H,0F0H
            DB 0AH,05H,05H,08H,04H,0B2H,0F6H,0BCH,0D9H,00H,36H,7EH,17H,0CAH,6EH,0DH
            DB 9AH,0EDH,0A1H,10H,66H,0ACH,8FH,04H,0E0H,0FFH,0F4H,0B3H,0F3H,0F4H,0CBH,0FAH
            DB 0ADH,0FCH,0DH,11H,0AEH,05H,90H,37H,45H,93H,0D8H,0AFH,66H,04H,0FBH,0D3H
            DB 0ACH,0FAH,67H,0F0H,10H,0E4H,0A4H,0DEH,0B7H,0C8H,76H,7EH,0A8H,00H,0A2H,24H
            DB 00H,1AH,30H,76H,90H,6CH,10H,0CFH,0E8H,0DEH,0E9H,0CBH,0EH,0BEH,30H,0F5H
            DB 0FEH,17H,0EFH,0AFH,90H,0B4H,0E5H,0D8H,0FBH,9DH,0FAH,64H,00H,73H,94H,3DH
            DB 0B0H,0CDH,98H,0B6H,10H,0A1H,0E3H,00H,3BH,20H,30H,0D2H,0FFH,0F2H,72H,0B0H
            DB 7EH,0E9H,0CAH,7FH,0CCH,0F5H,0C8H,84H,04H,0FBH,95H,90H,0F9H,92H,0D8H,7EH
            DB 9DH,0FAH,0EBH,0C9H,18H,8DH,0FEH,77H,00H,9FH,0A2H,0A4H,0AFH,24H,0B0H,75H
            DB 0D9H,00H,0F7H,00H,20H,10H,0FEH,0FEH,0BEH,57H,0B2H,6FH,0EH,0CAH,5FH,0DEH
            DB 0CFH,0E4H,0DFH,0FEH,0AFH,82H,0C8H,81H,0EH,0EFH,9CH,0FBH,0FCH,70H,94H,3BH
            DB 66H,0F1H,0EDH,36H,0FEH,0B7H,39H,9AH,0A7H,25H,7EH,3EH,0F8H,4AH,10H,7BH
            DB 0A4H,9EH,0B4H,0CCH,5EH,0FEH,78H,0A4H,68H,10H,33H,0C2H,2BH,25H,9FH,0C8H
            DB 87H,0F1H,81H,60H,0DAH,1DH,0DH,0FFH,66H,0D4H,1FH,0B7H,0FAH,0F9H,0FEH,10H
            DB 04H,0FH,6CH,13H,0C5H,34H,0DFH,0EBH,0FCH,54H,75H,55H,58H
Z_EG3:      DB 95H,0C3H,55H,0BDH,0E3H,0FCH,47H,64H,0FEH,10H,0BCH,0EBH,0FEH,0E4H,02H,3DH   ; VALDORA
            DB 0FEH,1AH,0FFH,00H,89H,0EBH,0E3H,4AH,0C3H,00H,68H,0D7H,4EH,00H,17H,0D5H
            DB 0FEH,29H,0C3H,55H,0F5H,00H,5AH,0D3H,0F6H,0FCH,20H,0FBH,0EBH,3EH,0E9H,0FCH
            DB 41H,0CEH,36H,0B8H,0F7H,0FEH,4EH,00H,14H,0F2H,72H,0F1H,0D7H,0FEH,0D9H,0FEH
            DB 07H,60H,00H,03H,95H,0FEH,28H,0FBH,0FH,0E0H,39H,2AH,13H,20H,0B8H,6EH
            DB 0EBH,00H,55H,0C9H,0B8H,78H,0DEH,0DDH,00H,00H,0F5H,0FEH,0F5H,00H,56H,0BDH
            DB 0F3H,0FCH,47H,5CH,3EH,0EH,00H,14H,0F0H,66H,0D7H,42H,5DH,81H,0FEH,35H
            DB 0C1H,3EH,0D8H,00H,53H,0D5H,0FEH,3CH,4CH,1EH,00H,05H,5BH,0FBH,93H,0FEH
            DB 94H,00H,74H,79H,0C1H,0FEH,0DH,0CEH,0FEH,0FCH,11H,89H,0F7H,0D7H,1FH,0D0H
            DB 76H,00H,00H,7DH,0FCH,53H,81H,0FEH,1AH,0FBH,03H,0C0H,8AH,72H,50H,07H
            DB 0C0H,76H,2EH,0F7H,0FEH,4AH,0F3H,00H,45H,5DH,55H,56H
Z_TAJ3:     DB 80H,0F3H,52H,20H,0FFH,0F3H,51H,0BDH,0FBH,00H,51H,0A4H,0F7H,02H,81H,0F7H   ; VALDORA
            DB 52H,21H,0FFH,0FFH,52H,2AH,0FFH,0FFH,0FBH,04H,5AH,0FFH,05H,28H,0FBH,5FH
            DB 0FFH,5DH,56H,57H,0E5H,0C3H,64H,1DH,7FH,0B6H,0ECH,7FH,9CH,0D4H,56H,0FEH
            DB 0A0H,62H,14H,0CAH,65H,0AAH,0D2H,0D1H,95H,53H,73H,1AH,0F6H,02H,2AH,7FH
            DB 0AAH,0ABH,0A0H,51H,5FH,0B8H,0F7H,0B4H,74H,56H,7DH,0C2H,0E2H,01H,7FH,0BFH
            DB 82H,3FH,0F3H,51H,0A3H,0A5H,0A2H,1FH,0A1H,82H,9EH,0AAH,0F7H,55H,7BH,0FFH
            DB 03H,0A2H,9AH,75H,16H,0F9H,0B7H,0EAH,3DH,00H,0DH,0FDH,62H,00H,0A2H,00H
            DB 0AAH,0A3H,0A2H,0C8H,02H,30H,4EH,00H,1DH,0EBH,1FH,9CH,51H,0E0H,00H,0AAH
            DB 0B7H,7FH,15H,3FH,0ABH,0A7H,00H,03H,02H,51H,71H,16H,0F9H,0EDH,0EAH,6DH
            DB 57H,69H,0E9H,0A2H,03H,0FBH,62H,87H,51H,0F8H,0CCH,69H,0F8H,00H,0BFH,0F9H
            DB 05H,0DCH,00H,01H,0F7H,0C3H,0CEH,0E4H,0EDH,62H,0ABH,0A3H,03H,89H,5FH,0AAH
            DB 51H,0BAH,0B7H,0A1H,3FH,23H,2AH,01H,68H,0FFH,00H,0DCH,0B4H,3CH,57H,0FFH
            DB 6BH,0AFH,54H,9BH,0FDH,0F7H,57H,0ABH,0BDH,0A7H,00H,0E7H,80H,6EH,0BEH,01H
            DB 62H,9FH,0ABH,67H,98H,62H,0BEH,2AH,15H,0FFH,68H,0BCH,00H,5BH,30H,0E6H
            DB 0FDH,62H,3CH,0CDH,00H,8AH,03H,0ABH,0AAH,0ABH,00H,23H,00H,0A2H,9DH,0A0H
            DB 83H,0FEH,5AH,0D0H,80H,57H,0D3H,0D1H,0B5H,1AH,0EEH,6EH,0A3H,0A7H,23H,03H
            DB 57H,0FCH,0FDH,9DH,58H,7AH,0C1H,2BH,0EFH,0ACH,62H,0A7H,53H,68H,63H,3FH
            DB 7DH,59H,8FH,0FEH,0CAH,8FH,57H,0FFH,7FH,0DDH,62H,7BH,33H,7CH,0ABH,02H
            DB 0A3H,0ABH,9EH,03H,0EFH,1FH,0E3H,15H,0A0H,3DH,0F3H,8DH,0FEH,0FBH,0CFH,05H
            DB 29H,0AAH,59H,0D0H,9BH,3FH,7FH,15H,0CFH,0BDH,6BH,9BH,0FFH,0A7H,01H,5FH
            DB 01H,0B7H,3AH,6EH,99H,55H,0FFH,7FH,37H,22H,0FEH,71H,0C3H,0FEH,3BH,62H
            DB 0F4H,69H,62H,0A7H,0A3H,2EH,0D2H,94H,0BEH,0A2H,63H,0D1H,2AH,0BFH,2BH,51H
            DB 0EFH,00H,0A0H,7BH,0FFH,15H,67H,02H,0B9H,0C8H,9CH,0DEH,0CFH,2DH,9FH,57H
            DB 4AH,0FBH,70H,2BH,3FH,70H,0FEH,28H,00H,72H,6EH,3AH,00H,9FH,53H,4FH
            DB 3FH,2CH,0C2H,29H,02H,0F4H,64H,0F2H,0CBH,8EH,0A0H,51H,0B9H,0B7H,0D0H,0D9H
            DB 0D6H,0E0H,0A0H,0FDH,0DDH,9EH,0FFH,2FH,0A2H,0FAH,28H,9FH,03H,77H,19H,0FBH
            DB 02H,0D2H,8FH,72H,0D3H,0DDH,9EH,0F2H,9AH,6EH,0A2H,55H,9FH,03H,0BFH,0BAH
            DB 89H,33H,0FEH,0DDH,23H,0C0H,0F9H,0E1H,5CH,0FEH,6CH,5EH,3FH,0D2H,0F8H,98H
            DB 64H,6EH,13H,0A4H,0C9H,9EH,74H,0DFH,9EH,00H,7FH,0FFH,61H,8CH,0CEH,64H
            DB 0CEH,0F7H,9EH,83H,9CH,7CH,0A4H,0BEH,0FEH,0EBH,06H,0DDH,0FCH,0FFH,85H,6FH
            DB 96H,7BH,6CH,86H,5EH,0AFH,11H,22H,34H,7FH,07H,0A0H,0D8H,0FCH,0F0H,9EH
            DB 0FDH,5FH,0A2H,0F9H,0A7H,0FEH,0F3H,9EH,8CH,6BH,13H,22H,0DFH,0FEH,0C3H,60H
            DB 0D0H,0E7H,0A4H,0F7H,0E8H,0FEH,3EH,93H,0DAH,0E0H,64H,3FH,0F2H,0BCH,0C9H,22H
            DB 5CH,0BFH,3BH,0A8H,0CDH,0F8H,8EH,0FEH,9EH,1FH,0FBH,9FH,0A2H,0CBH,93H,0B8H
            DB 0E7H,0D7H,8EH,0BFH,7CH,0C9H,00H,0CCH,6EH,7BH,0E1H,15H,0F8H,5DH,0AFH,9EH
            DB 6AH,37H,93H,3BH,0B7H,0EDH,01H,62H,0FH,0C9H,0D7H,0F8H,27H,0FAH,0BFH,12H
            DB 0FBH,0EBH,0FCH,8CH,0A4H,0F1H,0B8H,0E4H,88H,0FDH,00H,8FH,02H,0A1H,0C3H,0FEH
            DB 0C6H,9EH,97H,22H,0B6H,71H,23H,0FEH,79H,06H,0DH,76H,9AH,0FDH,17H,67H
            DB 0A0H,0EFH,8AH,0A5H,5BH,0B0H,0C0H,0A0H,0F1H,0A5H,9FH,0A0H,0D0H,5BH,30H,94H
            DB 0FEH,88H,31H,33H,7FH,0EAH,0C5H,0BAH,0F0H,0E4H,0A0H,32H,0F1H,5EH,28H,22H
            DB 17H,55H,55H,80H
Z_EG4:      DB 95H,0C3H,55H,6FH,0E3H,0FCH,51H,0D9H,0FEH,55H,7FH,7FH,0FEH,54H,0DDH,00H   ; KORVAL RING
            DB 55H,6BH,0D3H,0D4H,0FCH,7DH,00H,57H,75H,00H,55H,0F5H,02H,4AH,0D3H,15H
            DB 63H,0F7H,0FFH,0B7H,0FEH,00H,0EH,0FEH,50H,88H,0D7H,0FFH,79H,0DCH,3CH,04H
            DB 07H,0FCH,0FEH,00H,53H,0CDH,84H,0A0H,0FFH,0FBH,6BH,0F3H,90H,0FCH,7EH,03H
            DB 0FEH,0EH,0D8H,0DH,0C0H,04H,7DH,0FEH,0E7H,0D8H,90H,06H,3CH,88H,37H,0FAH
            DB 0A1H,0EBH,0D9H,0AH,57H,75H,0FEH,0B9H,0F3H,0FEH,36H,40H,78H,0E2H,3DH,0CAH
            DB 7DH,0FEH,6FH,0FBH,0CEH,0D8H,42H,4EH,00H,42H,38H,0F7H,0F3H,0FCH,1FH,00H
            DB 4FH,50H,0FH,0FEH,5AH,0FBH,05H,0FCH,0D0H,0C0H,44H,0E1H,0FEH,4FH,0AH,38H
            DB 0FEH,1AH,0F3H,05H,6FH,0D3H,0FDH,85H,82H,0DFH,75H,0D1H,81H,0FCH,73H,46H
            DB 37H,0FEH,40H,0FCH,7AH,85H,46H,0F9H,0FDH,02H,03H,0A1H,0FFH,0FBH,0AH,0F3H
            DB 40H,04H,0D3H,0CAH,7DH,82H,53H,0F4H,0FFH,8AH,1FH,7EH,15H,0C7H,0E2H,5FH
            DB 0FEH,00H,0C6H,0E6H,50H,53H,55H,55H,80H
Z_TAJ4:     DB 94H,0F3H,41H,0BDH,0F9H,02H,51H,88H,0E6H,0CCH,55H,8FH,0F2H,0F0H,0FEH,0E1H   ; KORVAL RING
            DB 00H,02H,21H,0F7H,0FFH,47H,8FH,0DH,0B0H,30H,0FEH,0DDH,0FAH,0DDH,0E5H,0C4H
            DB 00H,5EH,17H,3FH,30H,32H,0FCH,8AH,0FEH,0F0H,09H,8EH,0B0H,33H,0F0H,88H
            DB 11H,0E4H,0FEH,77H,01H,91H,04H,7CH,0FEH,0BFH,31H,0FCH,86H,0FEH,3DH,0F0H
            DB 0F1H,88H,68H,0FBH,02H,8FH,0F2H,0FEH,5EH,78H,63H,0F5H,0FFH,64H,80H,2EH
            DB 03H,0FEH,1BH,0ABH,0EFH,0F6H,52H,0B5H,0F7H,7CH,06H,3DH,0FCH,0A3H,33H,88H
            DB 0FEH,0A9H,72H,0F0H,03H,1BH,0FFH,0C7H,0E2H,5DH,94H,0FCH,0FFH,78H,0A4H,30H
            DB 73H,0F0H,0F4H,7CH,83H,0C3H,0C3H,0D2H,0E1H,0BEH,0FDH,0C3H,0FEH,26H,0FFH,0C3H
            DB 59H,96H,3CH,78H,0B4H,78H,0B4H,3CH,13H,8FH,0A0H,98H,6AH,0D6H,0B9H,0EBH
            DB 0FEH,68H,0FCH,61H,85H,0F8H,0F4H,0F8H,0F4H,0FCH,3FH,0CAH,0FFH,0AEH,92H,0CBH
            DB 76H,0B0H,6FH,0DDH,70H,68H,0A0H,0C6H,0F7H,0E0H,0C4H,0FEH,0FFH,0C0H,0F8H,0F3H
            DB 00H,94H,0BCH,0F1H,86H,3EH,0E8H,84H,0FFH,9FH,0E1H,92H,0B0H,0F9H,0DFH,00H
            DB 0E0H,7CH,00H,4FH,0C0H,0F6H,0B8H,0F8H,0CH,0FFH,0BCH,69H,0EBH,1FH,86H,13H
            DB 0A3H,29H,0D2H,86H,0B2H,0FFH,82H,0F6H,68H,79H,0E0H,0F4H,0FEH,3EH,0C1H,98H
            DB 0AH,86H,0B8H,49H,0BCH,68H,0FFH,5FH,86H,43H,9FH,00H,0E8H,7AH,69H,0C3H
            DB 53H,0F5H,0E1H,00H,39H,0B8H,1BH,0C7H,0FDH,58H,7CH,5FH,0CBH,77H,28H,0FDH
            DB 0E8H,0A4H,7CH,00H,40H,0AAH,86H,49H,12H,95H,41H,0A5H,41H,5FH,0C1H,0D7H
            DB 0B8H,77H,58H,0D1H,7CH,0F5H,0CAH,0F8H,0E9H,00H,46H,3CH,0D7H,0FFH,0F6H,0FEH
            DB 0F4H,00H,17H,0D3H,0D5H,0E8H,1FH,0C5H,0D7H,88H,0D4H,00H,27H,0CCH,0CCH,0C9H
            DB 57H,4CH,0B6H,0E9H,00H,57H,0F9H,0BEH,7CH,59H,0E3H,0CFH,0CFH,0CBH,88H,0D1H
            DB 00H,7FH,0DFH,0F6H,7AH,01H,41H,57H,0D5H,7CH,0F7H,88H,0C0H,00H,83H,0FCH
            DB 7CH,0A8H,00H,0E5H,0F9H,0FCH,0F5H,0E0H,0E8H,0F5H,54H,22H,54H,0FCH,5FH,0C1H
            DB 0D7H,0B8H,0F0H,0D5H,7CH,3FH,89H,0C0H,18H,0BDH,28H,00H,0E8H,2FH,0BCH,0FCH
            DB 54H,75H,55H,58H
Z_EG5:      DB 95H,0C3H,55H,0BDH,0E3H,0FCH,53H,0D5H,0FEH,69H,0E3H,55H,0F5H,00H,56H,0BDH   ; MONTE ROVO
            DB 0D3H,0FCH,47H,0D5H,00H,7FH,7BH,0FCH,62H,0EBH,0FBH,5DH,94H,0FEH,3FH,7DH
            DB 0FEH,0A5H,0FFH,6DH,0EBH,90H,00H,7CH,0FEH,0A1H,0D7H,68H,0D3H,45H,0A5H,0E3H
            DB 57H,0F5H,7DH,0FCH,18H,95H,0F3H,0E3H,4FH,00H,55H,0F5H,02H,4AH,0F3H,10H
            DB 2EH,0FBH,0FEH,1DH,0C7H,00H,80H,0FEH,22H,0F7H,0FFH,10H,0FCH,0D1H,0FCH,0A0H
            DB 0D3H,16H,25H,0D7H,0F7H,39H,0C8H,7DH,0FEH,52H,0F5H,0D3H,0FCH,4EH,0FEH,51H
            DB 10H,0A0H,0FBH,38H,0AAH,13H,0D3H,0FCH,56H,2CH,07H,0F1H,0D9H,0FCH,78H,0FEH
            DB 4AH,0F7H,17H,60H,0FEH,4FH,0FCH,54H,0F5H,0FEH,4AH,0FBH,55H,77H,3DH,95H
            DB 0FCH,62H,0FFH,0FBH,4EH,0E4H,79H,24H,47H,5DH,0CAH,7EH,0FFH,02H,55H,0E5H
            DB 0FEH,0FDH,0E0H,80H,00H,0FH,0FEH,54H,0F5H,00H,56H,0BDH,0FFH,0FCH,43H,80H
            DB 00H,1FH,0FEH,54H,0F5H,00H,53H,0A5H,0FDH,0F7H,53H,0D5H,02H,5DH,55H,56H
Z_TAJ5:     DB 3DH,0FDH,0FFH,0FCH,51H,0E5H,0FEH,1AH,0FCH,1BH,0FDH,0C5H,0C6H,0F9H,0FFH,56H   ; MONTE ROVO
            DB 43H,73H,0F2H,0DFH,88H,7AH,76H,6AH,52H,58H,8CH,0CCH,0CCH,8CH,0CH,0CH
            DB 5DH,53H,0FEH,0CBH,0C4H,0FFH,0CCH,55H,0FEH,13H,0AFH,8CH,4CH,0F9H,0F8H,0FBH
            DB 0F3H,7DH,0F6H,08H,04H,3DH,0A6H,53H,0CEH,00H,0C8H,43H,93H,00H,81H,0FEH
            DB 0CCH,0D0H,0BH,0FDH,9FH,0FEH,00H,5BH,0FDH,91H,0FEH,0A6H,3CH,0EFH,2CH,0C4H
            DB 64H,0E4H,0FEH,0A1H,0FCH,0FFH,0CBH,0C4H,0B9H,01H,54H,0E2H,0F0H,8EH,0EBH,4CH
            DB 08H,90H,56H,8EH,0FEH,0FFH,0FCH,38H,88H,0E7H,7EH,0EFH,00H,5CH,0DDH,0FFH
            DB 7AH,0F5H,0FCH,4DH,9FH,3CH,0C5H,0B9H,64H,0D0H,76H,88H,77H,00H,7FH,83H
            DB 7BH,0AEH,0FAH,54H,0BCH,5EH,00H,3EH,0F1H,0FCH,03H,70H,00H,7FH,0ECH,75H
            DB 0A6H,0BCH,0ECH,3CH,0FEH,0C7H,65H,0D0H,5EH,00H,4AH,4CH,06H,0CDH,55H,8EH
            DB 37H,00H,0D3H,36H,1FH,0FEH,0D9H,0F2H,0BCH,0AEH,00H,7FH,85H,0D9H,0F7H,0ECH
            DB 0A6H,4BH,0BEH,27H,0BCH,0BBH,3CH,64H,96H,0CCH,0E4H,3CH,0FEH,0E1H,00H,0E5H
            DB 0BCH,0DFH,00H,2DH,56H,83H,0B0H,0F2H,38H,0BEH,36H,0F6H,2FH,0BCH,7EH,0FH
            DB 0C8H,0B6H,04H,9CH,0B7H,2CH,00H,59H,0EDH,6CH,6CH,2CH,0FAH,0F6H,3CH,00H
            DB 17H,0CBH,0C4H,2CH,61H,00H,6FH,0ECH,00H,0EFH,62H,00H,0EH,0BEH,2FH,0FEH
            DB 0FEH,0CAH,8CH,0AEH,9CH,1CH,0F9H,3BH,4CH,9CH,0ECH,9BH,00H,4DH,63H,00H
            DB 0C2H,0FEH,39H,0EEH,9CH,0B0H,0E9H,01H,44H,0B9H,5CH,0CEH,3EH,01H,88H,0F2H
            DB 0C4H,0F3H,8CH,00H,0E0H,75H,0C0H,0C9H,8EH,0BDH,28H,0D9H,21H,32H,0D8H,00H
            DB 0FDH,0CAH,7BH,0DBH,0FDH,0ECH,67H,8CH,0DFH,0F9H,78H,0E2H,0FDH,00H,0DEH,4CH
            DB 0ECH,1FH,4DH,0CFH,0DEH,0FDH,0F4H,0BCH,0E3H,0B4H,60H,3CH,0B8H,1CH,64H,93H
            DB 5DH,0EDH,0CFH,0CFH,0E5H,0CFH,0AEH,0FEH,9EH,0E2H,0FFH,88H,74H,3DH,00H,0FCH
            DB 0F3H,8CH,0F8H,0BDH,0C4H,0EBH,00H,5CH,31H,00H,0FDH,0C4H,0ADH,0C5H,0F4H,0A7H
            DB 87H,8CH,6AH,7EH,1CH,7FH,0FDH,0C8H,0B7H,14H,0B6H,0D8H,79H,61H,05H,4FH
            DB 0E5H,65H,0E5H,8FH,0EFH,0CFH,0C5H,96H,0B0H,0E0H,88H,0B9H,39H,0CEH,0FH,0E4H
            DB 25H,0E4H,0FH,4EH,0FH,88H,3FH,0ECH,83H,00H,0EDH,23H,92H,0A3H,0BCH,4EH
            DB 4EH,9EH,0C4H,01H,81H,0CH,0A7H,88H,2AH,0BEH,0F4H,0BBH,0CFH,3FH,0E4H,73H
            DB 8CH,77H,78H,0F3H,00H,0ECH,61H,0F8H,8DH,0A5H,25H,0A5H,0CFH,0FEH,0FCH,8FH
            DB 0E4H,0C5H,0B0H,3BH,0B9H,0DH,0E7H,0C6H,8DH,8DH,8CH,0F6H,0D8H,00H,4AH,2CH
            DB 03H,0FBH,0F9H,93H,0BCH,0BCH,0BFH,0E4H,9CH,0CCH,91H,82H,00H,9FH,28H,0FBH
            DB 68H,46H,75H,4EH,0A5H,34H,0E4H,9CH,0C2H,00H,8FH,9CH,0ADH,8AH,0ECH,8CH
            DB 27H,0DH,0F0H,70H,7DH,3AH,9BH,37H,0E4H,64H,0B4H,0C3H,0B0H,0AEH,3CH,44H
            DB 0C7H,2FH,0A5H,4EH,88H,0FH,0EDH,0F3H,0F5H,00H,0FBH,3CH,45H,64H,0BEH,0BDH
            DB 0A4H,3DH,0C4H,2EH,8CH,0B0H,5FH,0C4H,0A6H,0CH,0F7H,8DH,79H,00H,5BH,7CH
            DB 56H,0C8H,0B3H,0ECH,0ECH,67H,0DH,25H,8DH,8EH,0FEH,01H,0BCH,0E4H,0B0H,37H
            DB 63H,2EH,0C4H,0C6H,0F1H,88H,0FEH,0ECH,00H,75H,7DH,3CH,0E7H,82H,0A5H,0CCH
            DB 0A4H,0FCH,8BH,0C5H,38H,7EH,0C6H,0FAH,0ACH,0B1H,0C4H,2DH,0FH,9CH,65H,50H
            DB 0F5H,0EDH,24H,0BEH,8EH,0CCH,5CH,0F0H,0A3H,74H,6BH,02H,0EH,6EH,0B2H,0C4H
            DB 0A5H,0DCH,0F6H,0F8H,9FH,74H,88H,7DH,0C4H,99H,0ECH,04H,5CH,7EH,0E6H,76H
            DB 25H,4EH,0CCH,0F9H,0B9H,0B4H,38H,78H,78H,66H,0ACH,20H,4EH,7DH,0E4H,9BH
            DB 0ADH,8DH,0DCH,0A1H,0FFH,7CH,38H,0E6H,0A3H,54H,0ADH,0D4H,8DH,0FCH,2AH,0C4H
            DB 7EH,0F8H,9FH,54H,8EH,0FEH,0FFH,0C7H,0C4H,0FH,0B4H,0EH,44H,0F6H,8BH,9AH
            DB 5FH,0C4H,49H,0FCH,0BCH,0FCH,14H,0F9H,0FCH,0BFH,0FCH,0F4H,85H,0FEH,0FBH,0C8H
            DB 74H,0C1H,0C4H,0FEH,0FEH,0C4H,1EH,0B4H,5EH,44H,7FH,34H,0DFH,0FCH,0C4H,5BH
            DB 7CH,81H,0FEH,0A7H,3CH,0F7H,0F0H,2AH,5EH,0FEH,51H,0FFH,74H,8AH,7CH,0C6H
            DB 4DH,0C7H,32H,0CBH,0FEH,3CH,0C8H,0FDH,0FAH,1FH,0FDH,95H,0FEH,0DDH,52H,7DH
            DB 78H,7AH,0C5H,0BCH,41H,0D5H,55H,60H
; Az elfordult autó képei (art/auto-jobbra.txt, art/auto-balra.txt), kibontva 4 x a CARIMG, illetve CARIMG2 alakja.
Z_KOCSI:    DB 0A2H,3FH,2AH,00H,62H,15H,3FH,89H,44H,0CCH,0B9H,88H,0F1H,2EH,01H,0F3H
            DB 02H,01H,03H,02H,0F9H,7BH,03H,0CCH,03H,0F1H,0EEH,0F6H,0D9H,0FEH,0E5H,1DH
            DB 0E8H,8EH,0AEH,0CH,0FEH,08H,0F8H,1DH,9DH,79H,0A7H,0A2H,46H,89H,03H,15H
            DB 0EAH,0E8H,00H,4AH,00H,2FH,88H,88H,69H,88H,19H,0E6H,08H,0EEH,0FFH,5EH
            DB 8BH,0DDH,0CH,0EEH,0D0H,0FFH,0E0H,39H,0E8H,89H,0AAH,55H,2EH,0CCH,0D0H,4EH
            DB 0FEH,48H,21H,00H,44H,0CCH,00H,0E3H,0F1H,88H,8CH,96H,0E8H,0BH,08H,00H
            DB 2AH,15H,89H,0F8H,0BDH,04H,00H,88H,0FEH,0FBH,0A1H,0CEH,6EH,4EH,0DCH,0EAH
            DB 5DH,00H,1FH,8CH,0CH,4CH,0DCH,0ECH,0F7H,0BFH,46H,0E1H,0E4H,0FEH,0E3H,7CH
            DB 8BH,01H,4CH,0EFH,0BFH,0B3H,8CH,0E8H,0FBH,0E7H,81H,08H,0EFH,0FBH,95H,02H
            DB 0E8H,0AH,00H,17H,0D2H,0FEH,87H,2AH,0ABH,0EEH,15H,0E3H,0FBH,0FEH,3EH,62H
            DB 0FEH,0E3H,0C4H,0ADH,0F0H,2AH,8EH,74H,0DAH,9BH,2AH,53H,0A3H,2CH,0B6H,82H
            DB 0A4H,0CDH,7FH,0DCH,0EBH,0C5H,8CH,0C7H,0E6H,64H,1AH,9DH,3FH,6EH,3FH,76H
            DB 0E6H,0FAH,6EH,0CDH,0E7H,2AH,5AH,44H,6FH,44H,7EH,69H,44H,4FH,4BH,39H
            DB 49H,0E6H,0A2H,0FFH,0BAH,1DH,0EEH,0BFH,0DDH,0DEH,0DAH,0E6H,00H,5BH,6EH,96H
            DB 0CCH,0E1H,2EH,18H,0B7H,08H,69H,3FH,98H,0FEH,0EBH,0CDH,44H,0C2H,0E6H,0DDH
            DB 2EH,45H,0E3H,19H,0F8H,22H,0E5H,15H,6EH,06H,0EAH,04H,0E6H,0CH,3BH,6CH
            DB 0B3H,0E8H,61H,0D7H,0E7H,91H,2BH,1BH,0FCH,3FH,38H,0E7H,0DEH,0A9H,0ADH,52H
            DB 0E2H,72H,0EBH,17H,0E7H,04H,0EEH,68H,08H,0E6H,2CH,02H,0BEH,52H,0FAH,0F4H
            DB 01H,0E6H,0A5H,15H,3DH,32H,0CCH,30H,73H,40H,0D6H,0FCH,1CH,70H,68H,33H
            DB 80H,72H,9FH,0C8H,0EEH,0B8H,7CH,0E8H,31H,93H,62H,31H,37H,0D8H,64H,20H
            DB 3FH,8CH,6EH,8CH,3FH,0E8H,0F6H,55H,88H,85H,4CH,8CH,0CCH,0EEH,83H,28H
            DB 0B1H,0E8H,83H,90H,0F1H,0E8H,0DEH,60H,0D1H,84H,0CCH,0C6H,62H,5CH,0CDH,63H
            DB 4CH,0F9H,0F1H,0E8H,6CH,0CH,0C7H,0C9H,60H,31H,88H,63H,04H,8CH,4FH,0CBH
            DB 0C6H,0FBH,60H,7BH,0D4H,0BH,0CCH,19H,60H,98H,4CH,8CH,02H,58H,84H,02H
            DB 00H,99H,02H,00H,02H,72H,76H,0E5H,0E8H,79H,0FCH,2BH,2AH,24H,64H,0C7H
            DB 62H,68H,15H,0C7H,68H,07H,1CH,66H,0FBH,0ECH,0DDH,52H,0C2H,4FH,0E6H,4DH
            DB 87H,1CH,0F5H,0E7H,0E1H,83H,0E4H,0A9H,0E6H,08H,68H,15H,78H,7EH,69H,2EH
            DB 0BH,6EH,0D4H,0E7H,83H,9AH,0F1H,0E6H,83H,94H,0DAH,0E6H,00H,4BH,0CCH,92H
            DB 0CCH,0C9H,2EH,32H,3AH,0CDH,88H,0D4H,0DDH,0A8H,0F0H,87H,0E6H,0FCH,0B3H,0F3H
            DB 77H,60H,18H,31H,0C6H,4CH,08H,62H,0FH,0E7H,3BH,7FH,0E4H,0BAH,6AH,0E7H
            DB 4CH,73H,43H,1CH,60H,0EFH,4BH,2BH,0DDH,1DH,60H,0FBH,91H,0E6H,1DH,60H
            DB 0FAH,0E6H,01H,0C7H,94H,36H,5DH,0F1H,2AH,0E6H,38H,0FEH,73H,48H,0D4H,97H
            DB 90H,5DH,0FEH,0A3H,2AH,55H,55H,80H
; A címkép (art/fokep.bmp, 128 x 215 képpont), kibontva 215 sor x 64 bájt. Csak induláskor kell, ezért mindig a
; fájl utolsó adata: a TITKEP és a SKYBUF később felülírhatja.
Z_FOKEP:    DB 96H,0C3H,0A9H,0EBH,0C3H,51H,0E9H,81H,93H,46H,95H,0F3H,20H,94H,0D7H,0FFH
            DB 0FFH,77H,62H,0FFH,0D7H,50H,88H,0EBH,77H,8FH,0FBH,77H,0C0H,13H,0DFH,0C3H
            DB 0BFH,04H,13H,0F4H,03H,0BEH,2EH,0D3H,0C2H,0A4H,0FFH,4AH,0C3H,7FH,0BEH,0C0H
            DB 7CH,0FEH,43H,0C0H,0BCH,77H,04H,1FH,7CH,39H,0C0H,08H,96H,63H,0EBH,3DH
            DB 0BBH,63H,80H,4FH,0EDH,59H,0CAH,1EH,40H,0A0H,0F7H,0A4H,0E3H,7DH,0A6H,0FDH
            DB 0CCH,0DDH,7CH,85H,78H,0E7H,4AH,8AH,80H,0EBH,46H,0D9H,0F3H,46H,3EH,0BFH
            DB 8AH,0E4H,80H,28H,77H,37H,0FBH,0CDH,0C4H,71H,0D8H,0B9H,0D7H,80H,0FAH,0D3H
            DB 0FAH,2AH,77H,0D7H,93H,0EFH,0FEH,02H,5AH,0F7H,1BH,63H,0F4H,0FBH,0C6H,0B3H
            DB 0FBH,9EH,36H,48H,0BAH,77H,88H,0ECH,0E3H,0F8H,98H,09H,0D3H,0D3H,93H,43H
            DB 0BFH,87H,0BBH,84H,0F4H,0C5H,0D0H,0FFH,15H,0F0H,0F5H,0CCH,0C0H,0C8H,0E8H,0B0H
            DB 8BH,0F7H,0F7H,0BBH,90H,52H,0FAH,7FH,0C0H,0D8H,0FBH,54H,0F1H,80H,36H,57H
            DB 80H,0E3H,3CH,91H,0CDH,1AH,0F0H,83H,08H,35H,0FFH,0BCH,0BAH,5AH,0D6H,85H
            DB 0E3H,2EH,0F7H,88H,0CBH,88H,0C1H,04H,0E3H,0B4H,08H,0AH,4DH,0D3H,5DH,0A0H
            DB 33H,0DEH,0F0H,02H,76H,3CH,2BH,0FBH,1EH,1EH,80H,43H,7EH,0D3H,08H,0A4H
            DB 0FBH,0BAH,00H,0FEH,63H,0C3H,82H,00H,0C6H,80H,35H,0BBH,0BBH,0A3H,53H,0D7H
            DB 0DFH,0BCH,84H,6BH,73H,0DFH,80H,0E9H,0D2H,80H,90H,41H,0D2H,9EH,32H,0C2H
            DB 39H,0C9H,0F6H,55H,3FH,2AH,0C7H,0D2H,5FH,0CAH,0D8H,0E0H,28H,55H,0BFH,00H
            DB 0F6H,0C3H,80H,0FCH,8DH,09H,04H,0FAH,3FH,0C6H,0B4H,0FFH,83H,8EH,27H,98H
            DB 82H,80H,85H,83H,0E4H,0FEH,7FH,82H,0F7H,0C5H,80H,34H,9CH,0E8H,81H,0FFH
            DB 29H,0FFH,12H,0FAH,82H,0CBH,0C4H,83H,0AAH,6FH,0D6H,11H,0C0H,80H,0A0H,0C3H
            DB 07H,0F3H,82H,0F8H,0E7H,0FCH,0CEH,0C2H,81H,0A9H,0BFH,82H,16H,9CH,55H,0CCH
            DB 0FEH,0FCH,16H,72H,0FFH,6CH,80H,68H,0AAH,40H,0D7H,0F8H,7FH,87H,00H,0F3H
            DB 0E4H,7BH,0C8H,97H,0F9H,0F6H,80H,1AH,82H,04H,0DCH,0FEH,0E4H,80H,0A5H,55H
            DB 48H,84H,00H,55H,0DDH,00H,7FH,8AH,0CAH,0F7H,82H,24H,01H,83H,1FH,80H
            DB 0F4H,42H,0D2H,82H,07H,89H,0FFH,41H,00H,3EH,0ABH,0F4H,39H,0E8H,0F2H,80H
            DB 0F7H,0AAH,0CEH,0DEH,0CCH,80H,5AH,83H,0EH,0B3H,9DH,41H,63H,0A8H,6EH,98H
            DB 0E5H,9FH,01H,0FDH,0BFH,80H,0C8H,0A5H,0CFH,55H,0FAH,0EFH,0E3H,7FH,0EEH,0CEH
            DB 80H,4AH,82H,10H,0A4H,00H,0A2H,0D7H,80H,0BFH,28H,0FFH,4AH,82H,89H,0FDH
            DB 0A8H,89H,0FDH,0FDH,0A0H,00H,3BH,0E8H,0DFH,9CH,59H,0EFH,0CBH,0BFH,0FEH,0C9H
            DB 8EH,0E4H,0BCH,78H,0C2H,0F6H,80H,98H,0FDH,8FH,00H,0FDH,0CDH,0F5H,92H,9EH
            DB 0A6H,80H,69H,0FFH,1EH,0CEH,4FH,0B7H,0F4H,0F4H,0C8H,82H,8FH,0FEH,0FEH,0C1H
            DB 0BBH,0FFH,55H,0F0H,0E0H,0F5H,80H,6EH,54H,0BEH,9FH,04H,0FDH,0FCH,80H,12H
            DB 62H,0FEH,0FCH,0FCH,96H,0AAH,0FEH,0FDH,0F9H,27H,18H,0EFH,0DCH,0FBH,0BEH,0AH
            DB 80H,3AH,0A8H,54H,0D5H,00H,37H,0B6H,0F7H,0CEH,0F2H,0FFH,80H,39H,00H,0FCH
            DB 0FEH,0BBH,0A8H,0D9H,0A8H,0BFH,0C4H,0A5H,0B3H,0FFH,0F4H,0F3H,0E3H,0F2H,0F1H,51H
            DB 0CBH,0F5H,54H,0C9H,0F6H,0A2H,3BH,0EEH,0FFH,4CH,0CEH,0A7H,0FDH,0EFH,36H,28H
            DB 80H,5AH,0FCH,2AH,0FCH,0A2H,7CH,0FDH,7DH,0A2H,0FCH,20H,0BEH,7DH,08H,80H
            DB 7DH,0FCH,0A1H,0FDH,0A4H,00H,0A0H,54H,38H,0F5H,93H,0A8H,54H,0BFH,0F9H,7CH
            DB 9BH,0E8H,0EFH,0FEH,81H,0F9H,0F6H,0FEH,0EFH,0CEH,0A4H,0F8H,0C5H,0DCH,0F0H,80H
            DB 7FH,0F4H,0FDH,0A6H,80H,0A0H,0A8H,68H,0A8H,68H,54H,5AH,82H,13H,0E7H,0D7H
            DB 0F4H,0CEH,80H,0B2H,6BH,41H,0D7H,80H,0E4H,0F1H,80H,28H,00H,68H,00H,1AH
            DB 0FCH,00H,0EFH,0B8H,80H,0AH,41H,4AH,0FCH,11H,0A0H,0BCH,1AH,7CH,1AH,0FCH
            DB 5FH,0FFH,0D8H,80H,6EH,0DCH,0BCH,0ECH,0DCH,0DCH,0F7H,0A0H,54H,0EFH,0ECH,44H
            DB 0FCH,0DCH,0FBH,9CH,9FH,0F9H,0E3H,0E9H,0FFH,0EDH,0DCH,54H,0ECH,8EH,7EH,03H
            DB 0C5H,80H,3FH,0DFH,0FFH,9EH,97H,0CCH,0BCH,28H,0EBH,0A9H,44H,0FCH,0BCH,0C3H
            DB 00H,0FFH,0A6H,0F9H,0B8H,0A4H,1FH,0EEH,6CH,0A8H,0F5H,0ACH,0ADH,0FFH,0BCH,0BFH
            DB 0D4H,0BFH,8DH,88H,80H,0FFH,0E9H,82H,4FH,0FFH,54H,49H,66H,0F8H,0CFH,0F3H
            DB 0F3H,0CCH,0A8H,80H,0A3H,0DDH,7CH,0AFH,0A5H,88H,92H,0E6H,80H,9FH,0FCH,0D5H
            DB 0EFH,80H,41H,0C1H,0F6H,0E9H,80H,8AH,0DCH,04H,62H,41H,82H,28H,0ECH,49H
            DB 8DH,0DCH,9CH,0ECH,0A2H,0A1H,0A8H,0DAH,28H,81H,88H,29H,88H,0A8H,54H,0A9H
            DB 0CCH,0DCH,88H,0EEH,80H,0E8H,0FDH,1FH,8BH,0AAH,0C8H,4CH,7EH,7CH,14H,0CCH
            DB 0A7H,81H,0DFH,14H,80H,0BEH,48H,0FEH,0DAH,0D6H,5DH,0DCH,0FFH,1BH,53H,0DBH
            DB 0A2H,0FBH,9CH,0AAH,0CCH,54H,0B6H,0FCH,5CH,0FFH,0DDH,0CFH,00H,0A7H,54H,0CFH
            DB 8DH,0C9H,9FH,27H,0BCH,03H,0AAH,0FBH,63H,00H,9AH,80H,46H,0F7H,0FFH,0C7H
            DB 0BAH,0F9H,88H,0FAH,0FBH,0ECH,0EDH,0F4H,0FFH,0E7H,0FAH,59H,0BFH,0E8H,80H,0F9H
            DB 0C0H,0C2H,0EEH,0B4H,0FAH,0EFH,80H,0C8H,7EH,0FEH,0FEH,44H,0ECH,80H,7FH,0FFH
            DB 80H,0A1H,08H,62H,00H,43H,10H,62H,00H,44H,5AH,00H,7BH,0F4H,9AH,80H
            DB 0C3H,0AH,88H,4AH,00H,1AH,88H,29H,00H,41H,0A0H,88H,29H,44H,1AH,0C3H
            DB 4EH,0ACH,7FH,0F2H,0FFH,0F6H,29H,80H,63H,8CH,4CH,0DFH,0DAH,80H,0CFH,03H
            DB 0ACH,0F6H,80H,98H,82H,81H,00H,82H,0F8H,0F7H,0FEH,7FH,0A8H,0F9H,80H,0FEH
            DB 3FH,75H,80H,7FH,48H,8AH,80H,0CCH,49H,84H,88H,41H,00H,0A0H,44H,4AH
            DB 44H,16H,80H,0CCH,68H,0CCH,29H,44H,54H,0D8H,76H,0E7H,0B4H,81H,80H,0A0H
            DB 88H,1AH,88H,06H,80H,88H,68H,00H,52H,85H,44H,0D7H,82H,68H,00H,2EH
            DB 02H,0D2H,7DH,80H,0A1H,00H,0A5H,88H,0FDH,0F3H,0DAH,0E9H,0EDH,00H,0F2H,0DCH
            DB 0E4H,08H,80H,0E7H,0F6H,92H,80H,80H,44H,1FH,0F1H,49H,82H,7DH,76H,0E7H
            DB 0EH,5BH,0E0H,73H,28H,59H,3EH,0DDH,3AH,0E8H,81H,44H,1AH,88H,53H,0F4H
            DB 3EH,0CFH,2EH,0EDH,19H,0BCH,0D0H,0DEH,0BCH,0ECH,71H,0F0H,18H,99H,5DH,04H
            DB 0CH,08H,0F7H,0C8H,0DFH,0C4H,0BH,0B6H,0FEH,58H,3DH,80H,5DH,09H,94H,0F5H
            DB 80H,0A0H,0C3H,34H,8FH,0FAH,0BAH,0F7H,0A8H,82H,80H,80H,41H,68H,41H,5BH
            DB 82H,33H,9CH,0FFH,0F4H,0E0H,77H,0D4H,19H,3CH,0E7H,26H,83H,80H,0DFH,0DCH
            DB 80H,0AAH,0E3H,02H,01H,0D4H,34H,0C4H,0F7H,0A4H,9FH,8CH,80H,4FH,0E8H,93H
            DB 03H,03H,0B3H,0D3H,0D3H,0A2H,0E2H,80H,00H,11H,4EH,0FCH,41H,0A8H,0F3H,0BEH
            DB 0E3H,0D3H,0F6H,0D9H,82H,0CH,0D6H,1AH,38H,0FEH,56H,98H,0E3H,0FAH,0F3H,0D3H
            DB 07H,75H,93H,0D7H,43H,82H,80H,21H,63H,93H,3FH,0C9H,0B5H,0BBH,47H,63H
            DB 0F8H,0FBH,0A0H,30H,0FEH,0F1H,0F5H,0F7H,0CCH,0A7H,93H,0FEH,0D1H,0E9H,00H,6DH
            DB 33H,0D3H,0F3H,22H,38H,0BAH,22H,80H,0B8H,0B3H,94H,0FDH,86H,0BBH,0CAH,0F8H
            DB 0FEH,0BDH,38H,0E0H,0BFH,93H,0F7H,0E5H,0FBH,85H,10H,73H,0F8H,0DDH,0D7H,0CH
            DB 0EDH,58H,0C2H,0F9H,72H,6FH,51H,0F4H,0B8H,51H,9AH,0FFH,0A9H,0FBH,41H,0BFH
            DB 2AH,1CH,0BFH,0FAH,08H,0FFH,97H,0D2H,67H,0BFH,0CAH,4AH,0D8H,0EDH,0CH,0FEH
            DB 0C4H,0D3H,34H,82H,08H,0EBH,89H,80H,0CH,4BH,41H,11H,0FBH,24H,56H,0DDH
            DB 12H,0BEH,0C5H,0B3H,0F9H,22H,3BH,0A4H,05H,0FAH,8FH,29H,0D5H,63H,0AEH,93H
            DB 0DFH,0FBH,63H,0F1H,0CCH,0F6H,0EFH,0E5H,7AH,0D6H,36H,22H,13H,0A2H,6FH,41H
            DB 0E2H,0FFH,0C5H,1EH,0B2H,0EEH,3CH,0A0H,0B3H,0FEH,0B6H,7FH,0EFH,0F7H,81H,0EBH
            DB 0D4H,0CCH,0EEH,0BFH,73H,0C4H,0E6H,0E5H,81H,73H,63H,22H,0EH,74H,2EH,51H
            DB 0CFH,0EDH,33H,56H,0B6H,0ACH,9AH,0ADH,73H,0F6H,3AH,0F2H,0CBH,0A8H,0C1H,0DH
            DB 3BH,90H,0FBH,77H,0D5H,42H,0FBH,0DFH,0B8H,0FCH,0F9H,0FDH,64H,0FEH,0CH,1AH
            DB 0EFH,0F4H,2DH,7EH,5CH,0C0H,76H,0C8H,0D9H,0F2H,0FFH,67H,27H,0EFH,01H,8FH
            DB 96H,7FH,0DAH,0E9H,48H,87H,0D3H,0E6H,33H,0E4H,0FEH,0F3H,00H,0DEH,0FDH,0F4H
            DB 9FH,80H,9BH,0DCH,0F5H,80H,8FH,33H,33H,6DH,76H,1FH,84H,0FAH,80H,0FFH
            DB 0FBH,4BH,56H,0BFH,5EH,0C8H,5FH,0E8H,2DH,0C7H,93H,0FBH,0DBH,6FH,6CH,0FCH
            DB 0F6H,0AFH,0FBH,20H,0D6H,22H,4AH,0B7H,33H,80H,77H,35H,0FFH,0BH,87H,0FEH
            DB 0F3H,0E8H,0CAH,7BH,0EEH,37H,4BH,0BAH,0DFH,0C5H,0A2H,0FCH,0F6H,0F5H,0ACH,0DFH
            DB 0CCH,77H,0DFH,0ABH,0E0H,0BFH,2EH,83H,0FEH,2BH,0FBH,0BDH,0DAH,1FH,0F3H,0BCH
            DB 0B2H,0FFH,0CDH,0BEH,0E3H,59H,20H,0BFH,0ECH,0DBH,0BH,63H,80H,0FFH,62H,36H
            DB 0F6H,41H,0C9H,68H,0E7H,88H,9EH,0F4H,0EH,0FEH,4AH,7CH,0D7H,0BCH,77H,0EFH
            DB 0BFH,12H,0F3H,98H,0FFH,0E3H,68H,0F5H,0D6H,9FH,7EH,56H,0EFH,0FBH,0F7H,90H
            DB 0CBH,86H,0BEH,0F8H,0FFH,0E0H,0FBH,1FH,9CH,0FEH,53H,22H,00H,0AFH,0F3H,0C7H
            DB 0AFH,0E3H,0B3H,98H,0FEH,94H,01H,93H,63H,0B3H,34H,0E6H,0F8H,0FFH,80H,0A0H
            DB 0FBH,7FH,0B6H,0EFH,0C8H,0F3H,0FEH,35H,8DH,4EH,2CH,1EH,0F7H,9AH,0E9H,73H
            DB 80H,0FCH,0C5H,0B8H,8FH,0B4H,8FH,0EFH,84H,0F3H,0FBH,0BDH,0F8H,0DDH,0A9H,0D6H
            DB 63H,0E9H,81H,73H,0EH,1DH,8FH,73H,0FCH,0FDH,0DEH,0DDH,80H,0B9H,0B8H,0BEH
            DB 0FEH,0FDH,0FBH,0FEH,1EH,4AH,0F8H,0C9H,02H,6FH,0FFH,80H,0ECH,24H,7FH,0AAH
            DB 0FEH,04H,0D6H,4EH,3CH,42H,0E5H,0F4H,0AH,0A2H,1DH,67H,0D4H,2FH,0CEH,80H
            DB 00H,0A5H,55H,0F1H,7EH,48H,0DDH,0A2H,0FFH,84H,0D3H,48H,79H,02H,42H,0A8H
            DB 0A2H,0EEH,39H,8CH,0E7H,74H,20H,0CCH,37H,0C9H,61H,84H,69H,0FFH,22H,0EEH
            DB 0CCH,13H,9FH,0F2H,0E5H,0D3H,80H,0B9H,0CEH,80H,5DH,0D1H,85H,0E3H,25H,3CH
            DB 4FH,56H,0F6H,2EH,00H,0F1H,0A4H,0F7H,0D7H,0D8H,4FH,0D0H,7FH,0B3H,02H,0AAH
            DB 0CCH,0DDH,3FH,8BH,8EH,0D3H,46H,0FFH,0AEH,22H,0F5H,80H,0A5H,0F7H,3FH,0D4H
            DB 0EFH,0B2H,02H,03H,0D7H,80H,0D6H,0FEH,93H,0FFH,0D3H,82H,23H,0ACH,2BH,87H
            DB 57H,0B4H,83H,0AAH,0D1H,52H,0D6H,0D2H,17H,47H,0F6H,72H,87H,0E9H,0EEH,83H
            DB 00H,17H,74H,0DFH,67H,22H,7FH,0A4H,04H,4FH,0D9H,0FBH,03H,05H,0F1H,00H
            DB 0C5H,80H,0A1H,0FFH,0C3H,1CH,0FDH,9BH,02H,3AH,82H,0EAH,7FH,80H,0AAH,45H
            DB 0FFH,0AFH,88H,0FCH,0FDH,80H,80H,80H,0D6H,0BH,8DH,00H,0BCH,84H,80H,5DH
            DB 3FH,0CCH,82H,0C6H,8FH,84H,0FBH,33H,09H,6FH,85H,2AH,80H,70H,0C0H,90H
            DB 7EH,82H,3CH,15H,3FH,80H,56H,0D9H,0A2H,84H,0B7H,3FH,0FFH,0C4H,82H,74H
            DB 0FDH,0CH,83H,0F7H,0FEH,84H,11H,0FFH,03H,82H,7FH,0FEH,80H,05H,8AH,0B3H
            DB 0EEH,21H,0DDH,0FFH,0ADH,15H,0C4H,84H,6EH,0EEH,82H,75H,83H,80H,51H,0F6H
            DB 0C8H,84H,45H,0F6H,82H,0F2H,55H,80H,84H,0E3H,4DH,7FH,0AH,80H,4DH,43H
            DB 2CH,39H,02H,17H,7EH,0FH,80H,90H,51H,0B5H,93H,85H,0AH,28H,0BFH,0F5H
            DB 87H,0FFH,8DH,82H,69H,0FDH,81H,84H,0C3H,0FEH,13H,51H,0D0H,82H,0EBH,02H
            DB 0AAH,58H,8CH,0E9H,81H,0F3H,0A1H,0B3H,3CH,7FH,0D5H,0EAH,0DEH,84H,9DH,0FFH
            DB 33H,8AH,0FEH,80H,0A3H,0FEH,4FH,0BEH,0CDH,0EAH,1CH,8DH,87H,0DDH,0DDH,66H
            DB 8EH,9CH,0AAH,0B8H,80H,08H,88H,0E3H,33H,0F3H,7EH,0A8H,6EH,73H,0F0H,80H
            DB 6AH,0CCH,81H,0AAH,0A7H,0A2H,0B4H,86H,5CH,0C2H,0E3H,0EH,0FFH,0E7H,0EBH,0F5H
            DB 0FBH,0C1H,80H,0DFH,85H,80H,7EH,83H,80H,34H,5BH,2EH,0B6H,97H,0B3H,0FDH
            DB 80H,0C3H,0CBH,0DAH,0E5H,5FH,80H,6DH,0DDH,66H,8AH,7EH,51H,0A2H,0AAH,83H
            DB 80H,3AH,06H,0ABH,73H,73H,0C8H,0FDH,0ECH,0A3H,93H,54H,0FBH,84H,7CH,94H
            DB 80H,0A2H,0AAH,9AH,3FH,0F3H,1AH,88H,75H,4AH,18H,0D1H,63H,67H,6AH,7EH
            DB 0EDH,0FBH,0EFH,9FH,63H,7DH,0D3H,7EH,0BCH,0A8H,0EEH,0D6H,8AH,78H,6EH,0FBH
            DB 80H,54H,41H,98H,0F3H,0B3H,51H,0B3H,3CH,11H,0CDH,7AH,0FBH,7AH,57H,0D3H
            DB 0F0H,0F9H,82H,0F6H,7EH,9BH,0F3H,2AH,0FAH,0DCH,80H,4AH,54H,69H,41H,0D6H
            DB 0C3H,73H,0AFH,11H,0F3H,0F8H,0CFH,73H,95H,8BH,7EH,73H,0F2H,00H,6CH,0D2H
            DB 96H,68H,51H,71H,6FH,0AAH,66H,77H,17H,0FAH,0DBH,0F7H,80H,0A2H,54H,41H
            DB 4CH,0AFH,0B3H,6BH,0DFH,9DH,0F9H,7BH,0EFH,0A1H,9AH,83H,3CH,88H,0FAH,0E4H
            DB 7FH,33H,0EH,0C4H,0B1H,20H,6EH,0EAH,0A0H,0F6H,80H,9AH,0F3H,0A2H,68H,54H
            DB 9FH,0C3H,0CCH,54H,89H,0EFH,0EBH,78H,0DBH,0D0H,0A5H,6FH,0F8H,00H,0F9H,87H
            DB 63H,0BEH,0F3H,63H,73H,65H,0DBH,0FAH,0B3H,80H,22H,37H,26H,0E1H,80H,0AAH
            DB 11H,00H,18H,0A2H,0D6H,0C6H,0E9H,73H,63H,73H,33H,5BH,0E0H,0BCH,0EFH,0F3H
            DB 81H,9DH,7AH,0A8H,80H,0D3H,0FBH,0F0H,0A2H,0F5H,0ADH,0CBH,0BDH,0B2H,80H,28H
            DB 0A2H,0A9H,02H,0AAH,83H,0D6H,0C3H,0DCH,31H,22H,23H,49H,94H,0DDH,0FDH,19H
            DB 0CAH,0DFH,0FEH,0DAH,05H,59H,0E3H,0DAH,62H,0D3H,93H,0A8H,2EH,15H,0F4H,33H
            DB 0E0H,38H,81H,89H,01H,00H,68H,82H,44H,0D6H,0C3H,0DCH,4CH,5CH,8AH,00H
            DB 22H,11H,6BH,22H,7EH,75H,7EH,87H,0F3H,0CCH,45H,10H,0F2H,0FEH,83H,0FFH
            DB 0FEH,8DH,3EH,80H,0A2H,00H,2BH,0FCH,02H,56H,45H,62H,51H,0A8H,0D6H,0F7H
            DB 0FH,0BCH,0EFH,80H,0F5H,7EH,7DH,6FH,0BFH,0C7H,73H,6CH,0DBH,9FH,73H,0FFH
            DB 82H,80H,4DH,0A3H,6DH,21H,75H,5EH,99H,0FEH,0E3H,80H,0D7H,0DBH,0E7H,45H
            DB 6AH,6CH,0E9H,96H,44H,54H,01H,0DCH,88H,0C3H,04H,0E1H,0FEH,8FH,73H,22H
            DB 81H,8EH,0B8H,81H,20H,15H,88H,0E3H,0D4H,15H,3DH,0C8H,0CH,21H,28H,1EH
            DB 9FH,44H,88H,0FDH,0EAH,80H,07H,0AAH,0C3H,88H,0AAH,88H,0CCH,0BCH,0C6H,0FEH
            DB 22H,82H,51H,0DAH,0BAH,2BH,0B3H,0E3H,88H,6AH,54H,33H,3FH,92H,9FH,0FH
            DB 55H,9DH,88H,0C6H,8BH,08H,0F3H,0F9H,87H,5CH,0E8H,44H,08H,0E9H,80H,66H
            DB 0D6H,0DCH,0E9H,0D6H,0E9H,85H,20H,0C3H,0CEH,0D7H,6DH,3FH,0EBH,29H,0E8H,0E0H
            DB 80H,0A1H,0CCH,0FFH,06H,0FFH,0E5H,80H,92H,0FCH,0C3H,0BCH,0C3H,7CH,0C9H,0D6H
            DB 90H,0A0H,0F9H,0B4H,0DBH,73H,51H,33H,81H,0FFH,0DFH,0FEH,81H,0E5H,7BH,80H
            DB 0EDH,0A3H,41H,0ACH,03H,41H,0FAH,7DH,80H,0C9H,99H,50H,50H,0F0H,88H,50H
            DB 0A0H,5DH,0AAH,97H,0F3H,88H,0ABH,0DDH,0EEH,9AH,80H,8CH,68H,8CH,68H,00H
            DB 24H,86H,0F0H,54H,43H,0FCH,0A8H,8CH,8AH,0C9H,0FFH,0AH,0F0H,0AAH,0F0H,50H
            DB 06H,8AH,51H,0B3H,7DH,0FEH,0DFH,27H,74H,0D7H,0FEH,0DCH,58H,0C7H,15H,74H
            DB 83H,0EBH,11H,80H,93H,0FEH,0CEH,83H,80H,12H,90H,0A2H,0AFH,55H,0FEH,6EH
            DB 0AAH,80H,69H,44H,9FH,0C3H,08H,0FDH,0DCH,0AFH,7FH,83H,0AAH,0FCH,0A0H,33H
            DB 20H,70H,0F2H,0EH,80H,4CH,0B8H,0ECH,7EH,7EH,78H,0E2H,89H,87H,0C3H,0DDH
            DB 79H,0FDH,0BEH,03H,02H,3FH,87H,0FCH,2BH,0B0H,0D3H,80H,0DCH,0ECH,0FCH,07H
            DB 14H,77H,0F2H,0EBH,0DAH,4BH,0A0H,88H,0A3H,0BBH,3FH,03H,0ABH,03H,01H,0F7H
            DB 0F5H,91H,7EH,0FCH,0FEH,50H,0F8H,0D0H,80H,1FH,0D5H,97H,7FH,11H,23H,03H
            DB 03H,57H,0FFH,0ABH,43H,22H,0EEH,0FFH,30H,09H,0BH,0BFH,0ABH,3FH,2BH,86H
            DB 81H,01H,17H,3FH,7FH,0FFH,0AH,0BDH,49H,9AH,49H,0C3H,00H,10H,0A0H,10H
            DB 71H,17H,50H,0A9H,0AAH,0F8H,82H,13H,03H,80H,0C3H,03H,82H,91H,0BAH,3EH
            DB 37H,02H,9FH,2AH,02H,01H,0DDH,67H,5AH,0EAH,81H,7DH,0AAH,9DH,50H,00H
            DB 0A3H,0B1H,97H,0AAH,81H,50H,50H,5EH,83H,0C0H,6EH,0E7H,2CH,0D7H,02H,33H
            DB 86H,81H,13H,0FFH,0BFH,17H,03H,0A7H,02H,0DAH,8DH,13H,2BH,0EFH,4CH,80H
            DB 38H,9FH,89H,20H,0A8H,0F7H,70H,70H,0B0H,81H,0C2H,0D6H,0E6H,2FH,20H,81H
            DB 4CH,0AH,0E7H,0FFH,41H,0ABH,11H,0A8H,80H,03H,0A2H,57H,23H,83H,57H,0F7H
            DB 0EBH,0AH,6DH,5DH,03H,0FFH,01H,22H,81H,0FAH,0FEH,81H,0D6H,02H,85H,0A0H
            DB 8DH,55H,83H,0E8H,02H,02H,0F5H,0FH,3FH,0AFH,81H,01H,0A7H,0BH,0BFH,2FH
            DB 0F6H,0D7H,0B3H,80H,46H,98H,0A8H,0FCH,0FCH,68H,04H,0F3H,65H,0EAH,0F2H,81H
            DB 70H,1DH,88H,03H,33H,23H,0A3H,0D7H,0E2H,0A0H,63H,0AAH,0EDH,8AH,9FH,74H
            DB 80H,88H,37H,01H,75H,0C5H,5FH,4EH,0CEH,0A7H,0FDH,0FDH,3EH,82H,1FH,0E2H
            DB 0D3H,0FFH,97H,0FDH,0B4H,80H,0AAH,83H,43H,17H,0FFH,8DH,98H,80H,0CFH,59H
            DB 0FFH,8CH,80H,50H,0DBH,74H,0E9H,05H,22H,0D1H,10H,10H,0CFH,68H,7FH,0B6H
            DB 0A9H,0E8H,80H,0ABH,0CAH,03H,13H,77H,0EH,0AEH,23H,8EH,0CFH,86H,0BBH,7EH
            DB 86H,0DDH,80H,0A7H,0FBH,41H,8BH,0F2H,82H,0D3H,8BH,0DCH,0F6H,0CFH,0AH,0D3H
            DB 0E2H,32H,82H,2BH,0FFH,0A6H,80H,01H,41H,0D7H,0DH,43H,0FEH,0BCH,55H,88H
            DB 0E7H,80H,0DAH,0F4H,02H,0C2H,45H,0CAH,11H,0F8H,0D2H,55H,0B7H,0E9H,0EEH,0B7H
            DB 88H,2EH,11H,81H,0A8H,01H,0EBH,72H,7EH,9DH,15H,0BFH,0AAH,78H,0D2H,27H
            DB 5DH,0BFH,0BFH,7FH,92H,80H,0ECH,0A9H,0B1H,57H,0DBH,37H,0FBH,41H,0A4H,81H
            DB 0A0H,0CFH,0A8H,2BH,0F0H,01H,0A8H,81H,0F7H,86H,0ABH,0ABH,0BEH,0C3H,0DFH,80H
            DB 3BH,0D6H,79H,0EBH,00H,75H,78H,0D3H,81H,66H,0FFH,13H,00H,22H,0AAH,60H
            DB 00H,44H,55H,0B7H,55H,0F8H,0EBH,0A9H,08H,0A8H,80H,03H,28H,00H,82H,0AAH
            DB 0ABH,02H,00H,4FH,2BH,0FDH,0FDH,0E9H,0FEH,0E2H,81H,82H,23H,2AH,02H,9CH
            DB 03H,0AFH,0FH,0AAH,81H,0EBH,8BH,0FBH,0EEH,3FH,7FH,0A3H,93H,0FFH,63H,87H
            DB 80H,5AH,0FEH,0FFH,02H,14H,0D5H,0EAH,8BH,80H,02H,4CH,0CAH,29H,90H,34H
            DB 0A8H,22H,0CBH,45H,29H,02H,7EH,3DH,80H,0AAH,88H,0DDH,0B5H,08H,63H,76H
            DB 52H,0DAH,0AFH,8CH,0CDH,0CBH,80H,0A3H,27H,96H,0CH,42H,0E6H,82H,5BH,55H
            DB 0BDH,0C3H,01H,43H,02H,0A8H,0AAH,80H,83H,81H,41H,0A2H,0CCH,0A8H,4CH,0FFH
            DB 24H,9AH,0DDH,41H,55H,0AAH,55H,01H,02H,88H,0C3H,0D7H,5DH,0DDH,7BH,0F7H
            DB 0F5H,8CH,0FCH,13H,0E4H,0FAH,82H,0BDH,00H,0E2H,0C0H,1DH,02H,0DDH,0AEH,0CH
            DB 55H,0EH,08H,8FH,0FFH,0F3H,58H,6EH,0EFH,0C8H,0FDH,0D5H,43H,0CDH,54H,73H
            DB 84H,0A2H,80H,0A0H,0FCH,81H,0BBH,82H,0FFH,0C3H,0D6H,0BCH,00H,02H,7FH,43H
            DB 5FH,23H,8FH,2BH,0AAH,04H,4FH,0AFH,00H,44H,8FH,15H,0DFH,0B1H,7AH,0C7H
            DB 63H,0E4H,0E5H,0FEH,0BFH,4CH,0D7H,0DBH,0CBH,89H,76H,4EH,02H,2EH,0E9H,0D6H
            DB 7FH,0D7H,76H,0F4H,0EAH,80H,02H,89H,0C3H,0C3H,7FH,5DH,0B3H,8BH,7EH,8CH
            DB 0A9H,81H,0BFH,60H,7FH,4CH,0CH,0CCH,0CH,0CH,88H,0CDH,47H,0FBH,54H,5AH
            DB 70H,5FH,16H,75H,0AH,0AEH,0A8H,0A9H,54H,8AH,0EBH,0D7H,0D1H,86H,82H,3AH
            DB 01H,28H,80H,0F4H,6CH,75H,32H,78H,9BH,0DDH,2AH,53H,0E5H,0EBH,0EAH,9DH
            DB 66H,0F9H,15H,0EEH,0DDH,1FH,00H,0EAH,81H,0BEH,0CDH,0A8H,9BH,57H,0EH,0C6H
            DB 78H,0DBH,0B0H,8AH,81H,7EH,0E9H,26H,54H,0A8H,20H,0EEH,03H,0D9H,7CH,0EDH
            DB 7EH,3FH,0E5H,0D9H,6AH,0E2H,81H,55H,0CCH,0A4H,08H,0CEH,58H,3FH,54H,00H
            DB 80H,0DFH,0FFH,0F8H,0EH,7AH,0FEH,55H,0F1H,80H,0A8H,0FFH,0AAH,0B1H,0DDH,77H
            DB 0F6H,4EH,12H,8EH,0FFH,7EH,0FBH,0F1H,0E8H,6FH,89H,44H,54H,0D6H,5AH,3EH
            DB 81H,97H,0CEH,02H,15H,7BH,8BH,83H,0D6H,0DEH,7FH,0F2H,2EH,44H,00H,81H
            DB 6CH,0FFH,88H,56H,0F9H,06H,80H,0A1H,00H,0C3H,56H,0CFH,0FH,75H,0E2H,0F5H
            DB 0D4H,0DAH,01H,7FH,0FFH,9AH,54H,02H,0FCH,0F1H,03H,9BH,52H,82H,0E4H,80H
            DB 3FH,7EH,0F7H,0F2H,7EH,0EAH,96H,0DDH,0EDH,6FH,0BFH,0FFH,6EH,0D4H,0E8H,07H
            DB 80H,8AH,14H,2AH,0A9H,9AH,55H,0EEH,0A8H,0A8H,0FDH,0C3H,27H,0EBH,01H,04H
            DB 1AH,38H,0E3H,0BFH,81H,2AH,0A9H,0D1H,31H,0FAH,0D6H,0ACH,0FEH,4CH,7EH,94H
            DB 0CFH,0FEH,0F9H,08H,80H,0A2H,02H,28H,01H,00H,0A8H,00H,0BCH,01H,8DH,0FEH
            DB 0FEH,0BAH,70H,80H,0A2H,0E9H,02H,44H,08H,0A8H,0CCH,7FH,0A8H,0A2H,88H,0FCH
            DB 0CH,7EH,37H,77H,7EH,0F2H,80H,80H,44H,0EBH,87H,03H,0AAH,80H,0A8H,98H
            DB 54H,20H,0FFH,41H,0D6H,0FCH,86H,0C3H,54H,5CH,44H,2AH,0CFH,0C2H,0F4H,80H
            DB 75H,0D5H,0DCH,19H,0FBH,0E8H,7AH,55H,0E3H,94H,0CFH,81H,0BH,75H,66H,56H
            DB 0C3H,01H,66H,0EBH,0B0H,41H,0E2H,97H,81H,49H,0C3H,89H,0E9H,7EH,8BH,0DDH
            DB 0FDH,0E9H,0BBH,0C3H,0DDH,0EAH,95H,54H,0ECH,0FCH,7DH,08H,8CH,24H,08H,72H
            DB 6FH,44H,80H,0D3H,0B2H,0DDH,81H,1FH,0A9H,80H,0A8H,15H,29H,44H,0ECH,0FCH
            DB 89H,9AH,96H,0FCH,0D6H,7DH,88H,04H,2AH,5BH,0FEH,9DH,7DH,0ECH,44H,44H
            DB 0FCH,0FEH,82H,0F4H,81H,0E2H,52H,00H,08H,0A7H,15H,0DFH,80H,01H,72H,01H
            DB 82H,0BEH,76H,25H,80H,88H,00H,28H,28H,01H,0FH,0FBH,0E8H,80H,0CCH,1AH
            DB 44H,66H,88H,04H,28H,5AH,08H,88H,0E9H,0BDH,33H,21H,5FH,80H,0A2H,80H
            DB 14H,0CCH,0A8H,2AH,86H,88H,44H,86H,8CH,27H,0FFH,0ECH,0BCH,0E9H,0DDH,7EH
            DB 0FDH,02H,0BDH,5BH,28H,0D5H,6EH,00H,81H,88H,19H,0A8H,0D6H,0BDH,0D6H,0A2H
            DB 0C9H,9DH,0C3H,0BAH,00H,81H,82H,22H,6EH,55H,7BH,6BH,0FDH,0ECH,0CFH,0FDH
            DB 0A8H,8EH,8CH,80H,5FH,0D0H,8DH,0ECH,88H,58H,02H,0A7H,7EH,53H,01H,00H
            DB 28H,5DH,0C9H,0F8H,80H,8FH,97H,0FDH,7FH,82H,80H,65H,4CH,0CCH,0FDH,0F9H
            DB 0FFH,00H,7EH,54H,0FCH,88H,0BDH,80H,0A9H,0E9H,88H,4CH,0ACH,41H,88H,00H
            DB 0D6H,9AH,0D6H,0DDH,0AAH,28H,0EEH,0FH,0FFH,0CAH,80H,88H,00H,0A1H,89H,68H
            DB 00H,68H,54H,98H,0A8H,44H,9CH,0A0H,0EEH,26H,44H,0FDH,0FFH,0EEH,74H,00H
            DB 68H,0DDH,4AH,8CH,6EH,88H,0E0H,0EAH,80H,54H,77H,15H,5DH,0F5H,58H,02H
            DB 78H,81H,96H,6EH,00H,0B5H,4CH,0F2H,7EH,29H,0FAH,0EEH,80H,5DH,42H,20H
            DB 0ECH,0CCH,2AH,0FCH,0B4H,02H,2FH,0F8H,80H,68H,82H,6AH,0CCH,0A8H,7FH,09H
            DB 0A7H,0CH,52H,38H,0DBH,8AH,0F8H,94H,80H,37H,0C1H,76H,51H,0ADH,0FAH,88H
            DB 80H,01H,28H,54H,0AAH,0FCH,82H,4DH,0F8H,74H,80H,8AH,0AAH,2AH,8AH,2AH
            DB 8CH,4DH,23H,06H,83H,80H,57H,0C6H,0BCH,0FCH,0D3H,0D0H,0B7H,0CEH,7AH,81H
            DB 23H,54H,0E9H,0BCH,7FH,43H,7AH,0BAH,15H,80H,0A2H,0DDH,22H,54H,56H,64H
            DB 0FFH,0EEH,0DDH,0EFH,0F6H,0BH,7BH,0D4H,0F4H,0F3H,0A7H,7AH,03H,0AH,0F6H,00H
            DB 0E9H,0C3H,81H,4EH,0E8H,01H,22H,98H,88H,54H,0FDH,72H,88H,78H,80H,88H
            DB 0AEH,7DH,18H,97H,0F0H,30H,0DDH,0FEH,0D0H,0FDH,0FAH,97H,80H,46H,1AH,02H
            DB 60H,98H,44H,0DCH,0FCH,0FCH,81H,00H,55H,88H,0EEH,0FFH,4AH,0F0H,0E1H,0FEH
            DB 79H,00H,74H,6AH,80H,0FCH,0CH,7DH,61H,8AH,0C8H,0EAH,0F1H,80H,26H,03H
            DB 3FH,55H,0A2H,44H,8AH,88H,2AH,69H,04H,75H,6EH,96H,80H,1CH,57H,0E1H
            DB 35H,81H,0B9H,80H,00H,5EH,80H,0EDH,23H,00H,0F5H,80H,7FH,32H,80H,3AH
            DB 0EEH,0F3H,0DDH,80H,0B6H,0D6H,0D0H,0F1H,80H,29H,01H,68H,0EEH,28H,00H,0A7H
            DB 08H,63H,0FAH,0DFH,82H,0FFH,8EH,80H,84H,43H,06H,41H,27H,54H,05H,0E8H
            DB 80H,0FFH,6CH,0CH,69H,0CDH,0A8H,78H,80H,0D8H,64H,0FFH,0FBH,0F3H,80H,02H
            DB 26H,01H,4CH,9AH,0AAH,6CH,5AH,88H,42H,82H,00H,24H,04H,0CH,5AH,00H
            DB 02H,90H,0EEH,7BH,0F8H,0D1H,80H,0AAH,88H,04H,0AH,88H,46H,81H,0DDH,0A4H
            DB 88H,0A1H,2AH,1AH,0A8H,88H,0DDH,0AAH,8DH,54H,46H,68H,2DH,6EH,0FAH,80H
            DB 0AAH,5FH,0F6H,79H,5CH,0C1H,8EH,52H,80H,12H,0A8H,00H,0CCH,0AH,0BFH,0C9H
            DB 06H,0E5H,80H,6EH,7FH,7EH,17H,1FH,79H,0C6H,0C1H,0DFH,0D5H,0A3H,7EH,4DH
            DB 0F7H,95H,0F6H,0E9H,80H,04H,0FFH,2FH,7FH,80H,06H,8CH,0CCH,0C7H,0FBH,0F6H
            DB 0E4H,80H,2EH,4CH,8CH,0D4H,63H,0C6H,90H,80H,98H,00H,02H,0ABH,0CEH,0A0H
            DB 0E8H,6CH,81H,44H,43H,0FEH,0C5H,80H,7FH,84H,88H,0F9H,91H,0FEH,23H,56H
            DB 0A9H,0FBH,0BDH,0BAH,04H,0FFH,80H,0CAH,17H,25H,0DDH,0A3H,0AH,0FFH,0EDH,0FDH
            DB 80H,68H,02H,5AH,01H,57H,0F8H,0A8H,00H,7CH,80H,98H,0C3H,82H,01H,0DH
            DB 0EFH,0BEH,0AAH,7EH,7FH,85H,80H,0AH,03H,68H,0CCH,29H,0CCH,0B5H,03H,0BH
            DB 0BEH,44H,0E1H,43H,00H,0A2H,44H,9FH,0DDH,85H,0E8H,7EH,57H,33H,0F4H,5AH
            DB 03H,0FFH,00H,4CH,7FH,0DEH,6AH,08H,82H,0E7H,07H,44H,0C3H,83H,0E5H,0C9H
            DB 80H,0FEH,7FH,0FBH,80H,17H,6FH,8CH,8CH,0F4H,91H,5AH,4CH,96H,82H,0D3H
            DB 0C3H,0F4H,70H,5AH,38H,9CH,88H,09H,54H,0D2H,0F0H,0E1H,80H,3EH,86H,9DH
            DB 43H,47H,0DBH,61H,52H,0CCH,2AH,7FH,80H,6DH,36H,68H,75H,5DH,17H,8FH
            DB 76H,0AFH,0FFH,72H,0F9H,56H,79H,0FEH,0C8H,0AEH,75H,0CH,0E2H,0B8H,88H,80H
            DB 5FH,0FEH,46H,35H,43H,83H,0CEH,0D8H,7EH,29H,00H,0F1H,0FEH,1BH,0CCH,0DAH
            DB 7EH,0AAH,45H,29H,44H,22H,88H,0FFH,45H,2AH,20H,81H,0CCH,0F0H,80H,1AH
            DB 10H,6BH,88H,45H,9AH,0CAH,55H,3CH,80H,02H,0AH,50H,50H,30H,10H,93H
            DB 0DDH,06H,0B8H,0F0H,80H,1BH,0F0H,0EFH,7DH,90H,7EH,3CH,80H,16H,20H,0F0H
            DB 0B0H,6BH,0AAH,70H,0FEH,08H,0ABH,0A0H,0A0H,0A0H,0F7H,11H,7EH,0F0H,0FDH,80H
            DB 0BH,0B0H,0D9H,0FBH,0FEH,29H,0BFH,00H,0AAH,00H,50H,88H,00H,50H,0DH,30H
            DB 76H,4DH,0B3H,82H,7BH,71H,0FFH,4CH,5AH,0BCH,7FH,80H,17H,6FH,7EH,83H
            DB 1DH,74H,0A4H,00H,43H,0C7H,81H,0F6H,41H,0BEH,50H,80H,80H,44H,0A7H,55H
            DB 0C4H,0FCH,4AH,3FH,8AH,2AH,15H,0BH,11H,22H,33H,11H,50H,0FCH,95H,0EDH
            DB 0E3H,55H,0F9H,0C4H,0F1H,0FFH,3FH,15H,15H,0E3H,0FFH,0E0H,0F9H,0CDH,0B7H,0FFH
            DB 22H,11H,11H,0BBH,0BDH,0C4H,0FAH,0D3H,0C3H,2AH,0FFH,0BFH,0E0H,0FFH,0F9H,0D3H
            DB 0E7H,0FFH,0FFH,0C1H,0FDH,0FFH,0D1H,0E3H,0FDH,0E4H,0A9H,8AH,00H,0FEH,76H,0F5H
            DB 0FEH,11H,0FCH,0FEH,7FH,71H,0C2H,0EFH,84H,0F6H,0FFH,0E0H,0D6H,0A7H,3FH,0BFH
            DB 84H,49H,80H,7EH,95H,0FEH,0DFH,0F8H,0FEH,0FEH,0F3H,80H,28H,33H,7FH,0BDH
            DB 00H,0FEH,0B8H,0F4H,0FFH,0E5H,0FCH,0FEH,95H,96H,04H,39H,00H,29H,15H,38H
            DB 0F0H,0E5H,00H,0F7H,0BCH,0A5H,01H,00H,0FDH,80H,0FFH,00H,80H,64H,00H,0F3H
            DB 80H,0F7H,0CAH,01H,0F7H,04H,28H,0F8H,0F9H,80H,0F9H,0D5H,80H,0E3H,0D0H,0BDH
            DB 94H,0FEH,53H,55H,55H,80H
