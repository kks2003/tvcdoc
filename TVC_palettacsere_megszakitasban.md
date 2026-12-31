# Palettacsere megszakításban: több szín 4 színű módban

4 színű módban (256×240) egyszerre 4 szín látszik. Ha viszont a palettát a kép rajzolása közben, megszakításból
átírjuk, akkor **képsoronként** lesz 4 szín, a teljes képen pedig akár mind a 16. Így dolgozik többek között a
**Monty on the Run** TVC-változata (Doberdo Brothers, 2024). Ez a leírás az ottani módszert mutatja be, három saját,
futtatható példával.

![A három példa képe](sources/PalettaMegszakitasban/peldak.png)

Példák: [sources/PalettaMegszakitasban/](sources/PalettaMegszakitasban/) (forrás és kész `.CAS`).

| Példa | Mit mutat |
|---|---|
| `1_ket_szin` | 30 egyforma sáv, sávonként 2 új szín; a legegyszerűbb változat |
| `2_harom_szin_outi` | a Monty módszere: sávonként 3 új szín `OUTI`-val, változó sávmagasság, képenként egyszer futó rész |
| `3_mozgo_savok` | 60 sáv, mozgó szivárvány; a képmemóriához nem nyúl |

## 1. Mire épül?

- A képpont 4 színű módban csak egy sorszám (0–3). A színe az, ami éppen a `$60`–`$63` portban van, ezért a port
  átírása azonnal látszik. 2 színű módban ugyanez megy két színnel. **16 színű módban nincs paletta, ott nem használható.**
- A képernyő-megszakítást a CRTC „kurzora” kéri, a helye az R14/R15 regiszterben szabadon állítható.
- Alapból képenként egy megszakítás van. Ha viszont a kezelő minden alkalommal beírja a **következő** helyet, akkor egy képen
  belül annyi megszakítás jön, ahány sávot szeretnénk (láncolt megszakítás).

## 2. Hova kerüljön a megszakítás?

```
R14:R15 = karaktersor * 64 + bájt        karaktersor = képsor / 4,  bájt = 1..63 (0 soha!)
R10 = R11 = képsor AND 3                 alapértéke 3, vagyis a karaktersor alsó képsora
```

Ha a sávok magassága 4 többszöröse, az R10/R11 maradhat 3, és elég két regisztert írni. A `k`. karaktersornál kezdődő
sáv megszakítása ekkor a `k-1`. karaktersorba kerül, a kép tetején kezdődőé pedig a kép aljára (59. karaktersor).

## 3. Az időzítés

Egy képsor 100 karakterütem, azaz **200 órajel**: 128 alatt rajzolódik ki a 64 bájt, 72 a keret és a sorvisszafutás.
A színeket ebben a 72 órajelben kell kiírni, különben a váltás a kép közepén látszik.

| | 1. példa: „előre jön” | 2. példa: a Monty módszere |
|---|---|---|
| A megszakítás helye | a sáv előtti képsor 18. bájtja | a sáv előtti képsor 63. bájtja |
| Sorrend | előbb a színek, utána a CRTC | előbb a CRTC, utána a színek |
| Mikor íródnak a színek | még ugyanannak a képsornak a végén | a **következő** képsor végén, tehát egy képsorral lejjebb |
| Hány szín fér bele | itt 2 (`LD A,r` + `OUT`) | 3 (`OUTI`), de a harmadik már szoros |

- A megszakítás elfogadása attól is függ, milyen hosszú utasítás futott éppen. `HALT` mellett néhány, futó program mellett
  akár 20 órajel a bizonytalanság. Hagyj ennyi tartalékot.
- Emulátorban mérve a 2. példa három `OUTI` írása legfeljebb kb. 50 órajelen belül lezajlik, a futó program okozta csúszással
  együtt is a képsor kezdete előtt.
- Egy megszakítás ára nagyjából 300–350 órajel. 30 sáv a gépidő kb. 16%-a, 8 sáv kb. 4%-a. Ahol nem kell színváltás, ott legyen
  magasabb a sáv.

## 4. Hogyan csinálja a Monty?

A futó program memóriájából kiolvasva (dicsőséglista képernyő), a `$0038`-on `JP $3413` áll. A kezelő lépései:

1. `PUSH AF, BC, HL`, majd a lépésszámláló (`$34CF`) betöltése.
2. A **következő** megszakítás helye a `$34D1` táblából a CRTC-be: előbb az R15, utána az R14.
3. A sáv három színe a `$3468` táblából (4 bájt lépésenként, az utolsó nem használt): `LD C,$61`, `OUTI`, `INC C`, `OUTI`, `INC C`, `OUTI`.
   A `$60` (a háttér) nem változik, végig fekete.
4. A számláló léptetése. A 27. lépés után nullázódik, ekkor futnak le a **képenként egyszer** kellő rutinok, és itt nő a rendszer
   képszámlálója (`INTINC`, `$0B1D`) is, mert a ROM kezelője ilyenkor nem fut.
5. `POP`-ok, nyugtázás a `$07` porton, `EI`, `RET`.

A helytábla 8 képsoronként lép, a kép alján nagyobbat. Ezért lehet a listában soronként más színű a szöveg: a betűk végig az
1-es palettaszínnel vannak kirajzolva, csak a hozzá tartozó szín változik sávonként.

Érdekesség: a táblában `$FC`, `$0F` és hasonló értékek vannak. A paletta csak a b6, b4, b2, b0 bitet nézi, a többi közömbös.

## 5. A kezelő magja (2. példa)

```z80-asm
it:     push af
        push bc
        push hl
        ld   bc,(lepes)         ; lépés*2, a felső bájt mindig 0
        ld   hl,helyek
        add  hl,bc
        ld   a,15               ; a KÖVETKEZŐ megszakítás helye
        out  ($70),a
        ld   a,(hl)
        out  ($71),a
        inc  hl
        ld   a,14
        out  ($70),a
        ld   a,(hl)
        out  ($71),a
        ld   hl,szinek          ; a MOST kezdődő sáv színei, 4 bájt lépésenként
        add  hl,bc
        add  hl,bc
        ld   a,c
        ld   c,$61
        outi                    ; $61
        inc  c
        outi                    ; $62
        inc  c
        outi                    ; $63
        add  a,2
        cp   LEPESEK*2
        jr   c,kesz
        xor  a                  ; utolsó lépés: a kép alja
        ld   hl,kepek
        inc  (hl)               ; képszámláló; ide jöhet a zene léptetése
kesz:   ld   (lepes),a
        pop  hl
        pop  bc
        pop  af
        out  ($07),a            ; nyugtázás
        ei
        ret
```

Az `OUTI` a `B` regisztert is csökkenti, ezért a lépésszámot előtte át kell tenni az `A`-ba.

## 6. Bekapcsolás

```z80-asm
        di
        xor  a
        out  ($05),a            ; a hang-megszakítás tiltva: ugyanide futna be
        ld   a,$C3              ; JP it a $0038-ra
        ld   ($0038),a
        ld   hl,it
        ld   ($0039),hl
        ld   hl,59*64+63        ; az első sáv megszakítása a kép alján
        call crtc_it
        out  ($07),a            ; a függő kérés törlése
        ei
```

## 7. Amire figyelj

- **Képszinkron:** a `HALT` képenként annyiszor ébred, ahány sáv van. Várj inkább a képszámláló változására (2. példa, `.fo`).
- **`DI`:** a hosszan letiltott megszakítás elcsúsztatja a sávokat. Veremmel másoló rajzolást csak a kép alján, a két utolsó sáv
  között használj, vagy kerüld.
- **Lapozás:** a kezelőnek és a tábláinak mindig belapozott memóriában kell lennie. A lapozást a kezelő nem bántja, így nem is kell
  visszaállítania.
- **A ROM kezelője nem fut:** billentyűzetet a `$03`/`$58` porton kell olvasni, a rendszeróra és a `PICTURE` nem frissül. Rendszerhívás
  előtt tedd vissza az eredeti `$0038`-at és a CRTC alapértékét (R14 = `$0E`, R15 = `$FF`).
- **Hang-megszakítás:** szoftverből nem különböztethető meg a kurzorétól, ezért tiltva kell lennie. Zenét a képenként egyszer futó
  részből léptess.
- **Verem és táblák:** ha a verem belelóg a színtáblába, az első sáv után „beragad” a szín. Ez a hiba könnyen elkövethető.
- **Grafika:** ami több sávon átér (mozgó sprite), az sávonként más színű lesz. A sprite-okat a minden sávban azonos
  színnel (például a fehérrel) érdemes rajzolni.

## 8. Mi van ellenőrizve?

A három példa lefordult, és az Ep128web emulátorban (TVC 64k) futott, a képük fent látható; az írások helyét is ott mértük.
**Valódi gépen még nem próbáltuk.**
