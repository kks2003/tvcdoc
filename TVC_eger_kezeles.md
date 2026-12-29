# Egér a TVC-n: TVC256k++ (USB) és GameCard (Amiga-egér)

Hogyan ismerhető fel és olvasható a két egér gépi kódból, és hogyan használhat egeret az a
program, amelyik közben fájlokat is tölt.

**Mire épül?** A [kártya leírására](TVC256k-kártya-20261101.pdf), az
[Ep128web](https://github.com/kks2003/Ep128web) emulátorra (a kártya firmware-kódjának egy
részét is futtatja), és egy mindkét egeret kezelő játék, a TVC-s *Lemmings* (Anystone Games)
visszafejtett viselkedésére. Az itteni kód saját. Az Ep128web magjával mindkét egérrel
lefutott, a példaprogramot magát valódi gépen még nem próbáltuk.

**Valódi kártyán kipróbálva** (2026. december, a *Night Lightning* játékban, ugyanezekkel a
regiszterekkel): az USB-egér mozgása és gombjai, a pendrive–egér csere, és kilépéskor a visszadugott
pendrive-ra mentés. A GameCard egere (Amiga-egér) valódi gépen még nincs kipróbálva.

## Röviden

| | TVC256k++ | GameCard |
|---|---|---|
| Egér | USB | Amiga (kvadratúrajeles), a joystick-csatlakozón |
| Neve a kártyahely RAM-jában | `256k++` | `JOY+SN` |
| Hol olvasható | a kártya `$D0`–`$D3` regisztere | alap + 2 (3. botkormány) vagy alap + 3 (4. botkormány) port |
| Milyen gyakran | képkockánként egyszer elég | képkockánként sokszor, mert a gyors mozgás elvész |
| Gombok | bal, középső, jobb | bal (a tűzgomb bitje) |
| Felismerhető, hogy be van dugva? | igen (`$D0`) | nem: a felhasználó választja ki |
| Pendrive mellette | **nem**: a kártya egyszerre egy USB-eszközt kezel, hubot nem | igen |

## A kártya megkeresése

A TVC minden kártyahelyhez tart 48 bájt RAM-ot: `$0040 + $30 * hely` (hely: 0–3). A kártya ide
írja a nevét, **előtte egy hosszbájttal**. A kártya alapportja `$10 + $10 * hely`. Addig működik,
amíg a program nem írta felül ezt a területet, és a 0. lapon az U0 RAM látszik.

```asm
; ---- kártya keresése -------------------------------------------------------
; HL = a kártya neve, előtte a hossza  ->  Z: megvan, A = az alapportja (10h, 20h, 30h, 40h)
kartya:     ld de, 0040h            ; a kártyahelyek RAM-ja: 0040h + 30h * hely, az elején a hossz és a név
            ld c, 10h
.hely:      push de
            push hl
            ld b, (hl)
            inc b                   ; a hosszbájt is számít
.betu:      ld a, (de)
            cp (hl)
            inc hl
            inc de
            jr nz, .nem
            djnz .betu
.nem:       pop hl
            pop de
            ld a, c
            ret z
            add a, 10h
            ld c, a
            ld a, e
            add a, 30h
            ld e, a
            cp 40h + 4 * 30h - 256  ; a negyedik hely után: nincs (NZ)
            jr nz, .hely
            inc a
            ret
n_256k:     db 6, "256k++"
n_game:     db 6, "JOY+SN"
```

## TVC256k++: USB-egér

| Regiszter | Tartalom |
|---|---|
| `$D0` | mi van az USB-n: 0 = semmi, 1 = egér, 2 = pendrive |
| `$D1` | gombok: 1 = bal, 2 = középső, 4 = jobb (összeadva) |
| `$D2` | X elmozdulás az előző olvasás óta, előjeles bájt, jobbra pozitív; az olvasás nullázza |
| `$D3` | Y elmozdulás ugyanígy, lefelé pozitív |
| `$D4` | görgő: **nincs megvalósítva** |
| `$D5` | sebességszorzó: felső 3 bit egész, alsó 5 bit tört; alapérték `$10` (0,5x) |

- **A `$D5`-öt lehetőleg ne írd.** A kártya a flashben tárolja, kikapcsolás után is megmarad,
  tehát a többi program sebessége is megváltozik. Az írások száma is véges: egy bekapcsolás alatt
  256 a biztonságos. A saját érzékenységet a programban szorozd.
- A regiszterszám minden olvasás után továbblép (a lépésköz bekapcsoláskor 1). Ezért választja ki
  a példa mindig újra. A *Lemmings* ezt használja ki: a `$D1` kiválasztása után három egymás
  utáni olvasással kapja meg a gombokat, az X-et és az Y-t.
- Ha megszakítás is használja a kártyát, ott a második portkészletet (alap + 4, + 5) olvasd.
  Miért: [TVC256k_fuggvenyhivas_varakozas.md](TVC256k_fuggvenyhivas_varakozas.md).

```asm
; ---- TVC256k++: USB-egér ---------------------------------------------------
; A = regiszter -> A = az értéke. Olvasás előtt mindig újra ki kell választani.
reg:        ld bc, (port_256k)      ; C = a kártya alapportja
            out (c), a
            inc c
            in a, (c)
            ret
; -> A = 0: semmi, 1: egér, 2: pendrive van az USB-n
usb_mi:     ld a, 0D0h
            jr reg
; képkockánként egyszer elég: a kártya összegyűjti az elmozdulást, az olvasás nullázza
usb_eger:   ld a, 0D1h
            call reg
            ld (gomb), a            ; 1 = bal, 2 = középső, 4 = jobb
            ld a, 0D2h
            call reg
            ld hl, eger_x
            call hozza
            ld a, 0D3h
            call reg
            ld hl, eger_y
; előjeles A hozzáadása a (HL) szóhoz
hozza:      ld e, a
            add a, a
            sbc a, a
            ld d, a
            ld a, (hl)
            add a, e
            ld (hl), a
            inc hl
            ld a, (hl)
            adc a, d
            ld (hl), a
            ret
```

## GameCard: Amiga-egér

A port bitjei aktív alacsonyak, ezért olvasás után `cpl`:

| Bit | Botkormány | Amiga-egér |
|---|---|---|
| 0 | fel | V |
| 1 | le | H |
| 2 | balra | VQ |
| 3 | jobbra | HQ |
| 4 | tűz | bal gomb |

A H és a HQ egymáshoz képest negyed periódussal eltolt négyszögjel. Jobbra mozgatva a (H, HQ)
sorrendje 00, 10, 11, 01; balra fordítva. Lefelé a (V, VQ) megy ugyanígy. Tehát amikor a H
megváltozik: ha az új H különbözik a HQ-tól, az egér jobbra lépett, különben balra.

**A gyakoriság a lényeg.** A kártya nem számolja a lépéseket, csak a pillanatnyi állapotot
mutatja. Ha két olvasás között az egér többet lép, a mozgás elvész, vagy ellenkező irányúnak
látszik. Képkockánként egy olvasás kevés. A *Lemmings* megszakításból olvas: a CRTC kurzorsorának
léptetésével képkockánként 11 megszakítást kér (kb. 550 Hz), és a kurzort minden 11.-nél
mozdítja el a közben összegyűlt értékkel.

```asm
; ---- GameCard: Amiga-egér a joystick-csatlakozón ----------------------------
; Sűrűn kell hívni (lásd a szöveget): amit két hívás között egynél többet lép, az elvész
amiga_eger: ld bc, (port_joy)       ; C = GameCard alapport + 2 (3. botkormány) vagy + 3 (4.)
            in a, (c)
            cpl                     ; bit 0: V, 1: H, 2: VQ, 3: HQ, 4: bal gomb
            ld b, a
            rrca
            rrca
            rrca
            rrca
            and 1
            ld (gomb), a
            ld hl, elozo
            ld a, (hl)
            ld (hl), b
            xor b
            ld c, a                 ; bit 1: H, bit 0: V változott
            ld a, b
            rrca
            rrca
            xor b
            ld b, a                 ; bit 1: H <> HQ: jobbra; bit 0: V <> VQ: lefelé
            ld hl, eger_x
            bit 1, c
            jr z, .y
            bit 1, b
            call .lep
.y:         bit 0, c
            ret z
            ld hl, eger_y
            bit 0, b
.lep:       ld a, 1
            jr nz, hozza_m
            ld a, -1
hozza_m:    push bc
            call hozza
            pop bc
            ret
```

A példa csak a H és a V változásait számolja, vagyis a felbontás felét használja. Az első hívás
eredményét érdemes eldobni, mert az `elozo` akkor még nem valódi állapot.

Az, hogy a csatlakozón egér vagy botkormány van, a jelekből nem derül ki biztosan (nyugalmi
botkormány = álló egér). Kérdezd meg a felhasználót, és azt is, hogy a 3. vagy a 4. csatlakozón van-e.

## Változók mindkét példához

```asm
port_256k:  dw 0
port_joy:   dw 0
elozo:      db 0
gomb:       db 0
eger_x:     dw 0
eger_y:     dw 0
```

## Egér és fájlok együtt a TVC256k++-on

Amíg egér van az USB-n, a pendrive nem érhető el. Három lehetőség:

1. **A kártya RAM-meghajtója (PSRAM drive).** A `$0F` függvény a pendrive egy könyvtárát a lassú
   RAM-ba másolja, és azonnal arra állítja a fájlműveleteket. Utána a pendrive kihúzható.
   - Paraméter: TVC-string a könyvtár nevével (üres: az aktuális), majd 1 bájt: látsszon-e a haladás.
   - Az eredmény a `$C2`-ben: 0 = jó, `$80` = nincs lassú RAM, `$81` = nincs pendrive.
   - A felhasználó maga is megteheti a betöltés előtt: az EXT parancssorban `LCDSR`, vagy
     `auto256k.tvc` fájl a pendrive gyökerében.
   - Csak a könyvtár fájljait másolja, az alkönyvtárakat nem.
   - **Helyfoglalás:** a fájlok összméretének kétszerese (legalább 512 KB, legfeljebb az egész lassú
     RAM), a lassú RAM elejétől. Ha a program maga is használ lassú RAM-ot, a szabad rész kezdetét
     a `$23` függvény adja meg.
   - Írható, de kikapcsoláskor elvész. Az ide mentett állás tehát nem marad meg.
   - A fájlnevek kisbetűsek, de a megnyitás a megadott nevet is kisbetűsre alakítja.
2. **Minden adat előre a memóriába.** A program induláskor mindent betölt a lassú RAM-ba (a
   `$89` olvasás, a `$14` ZX7-kibontás és a `$0E` másolás segítségével), utána nincs szüksége fájlra.
3. **Egér a GameCardon**, így a pendrive bent maradhat.

### A csere

A `$D0` regisztert figyelve a program észreveszi, mi van bedugva:

```asm
; "Húzd ki a pendrive-ot, és dugd be az egeret"
csere:      call usb_mi
            dec a                   ; 1: egér
            jr nz, csere
```

Mentéshez ugyanígy vissza: várd meg, hogy a `$D0` értéke 2 legyen, és csak utána nyiss fájlt.
Legyen kiút (például ESC), ha a felhasználó nem akarja visszadugni.

- **Csere előtt zárj be minden fájlt**, a régi fájlazonosító a csere után nem használható.
- **Valódi kártyán is működik**, mindkét irányban. A *Night Lightning* így csinálja: az egeret azonnal
  használja, amint a `$D0` értéke 1. Mentésnél, miután a `$D0` értéke 2 lett, vár 1 másodpercet, és csak
  utána nyitja meg a fájlt; hiba esetén 1 másodpercenként újra próbálja, összesen háromszor, aztán
  megkérdezi a felhasználót. Hogy ennél rövidebb várakozás is elég-e, azt nem mértük ki.
- A *Lemmings*ben nem találtunk ilyen cserét. A `$C5` regiszterből megnézi, melyik meghajtó van
  kiválasztva, és van benne egy üzenet arra, hogy az egér foglalja a portot: húzd ki, és indítsd újra a gépet.

## Kipróbálás Ep128web-ben

A 🖱 gomb a böngésző egerét a kártya USB-egerévé teszi (a pendrive ilyenkor kihúzottnak látszik),
vagy a GameCard 3. vagy 4. csatlakozójára adja Amiga-egérként. A Gép menüben választható.
