# Három valódi szólam kártya nélkül, osztott képpel

A TVC hangerő-szabályzója 4 bites D/A-nak is használható, így szoftverből több szólamot lehet összekeverni, zajos dobokkal
együtt. Ez a leírás egy olyan keverőt mutat be, amelynek a mintaórája pontosan a képsorokhoz igazodik: ezért ugyanaz a
megszakítás **a képet is két grafikus módra tudja osztani**, külön raszter-megszakítás nélkül. A Craterfall menüje is így szól.

Példa: [sources/HaromSzolamHang/](sources/HaromSzolamHang/) (forrás, kész `.CAS`, meghallgatható `.mp3`).

Az alapötlet (a hang-megszakítás mint mintaóra, hullámtáblák) Szalontai Béla
[többcsatornás csomagjából](<sources/3 csatornás asm lejátszó/>) való, és a
[tvc-midi-player](https://github.com/kks2003/tvc-midi-player) többszólamú lejátszója is erre épül.

## 1. Mire való?

| | Ez a keverő | `3 csatornás asm lejátszó` | tvc-midi-player, többszólamú |
|---|---|---|---|
| Mintavétel | 7812,5 Hz | kb. 4300–8500 Hz | alapból 10 280 Hz |
| Hol kever | a főprogram, képenként előre 157 mintát | a megszakítás | a megszakítás |
| Gépidő | kb. 69% a megszakítással, a keveréssel és a zenével együtt | 29–77% | 56–83% |
| Kép | a mintaóra a képet is osztja | a változatok egy részében képszinkron | a kurzor-megszakítás áll |
| Foglalt | `IY`; keverés közben a többi is | az árnyékregiszterek, van, ahol `IX`, `IY` is | `IX`, `IY`, árnyékregiszterek |

Főcímhez, menühöz, állóképhez való. Sok mozgás mellé már kevés a maradék gépidő.

## 2. A D/A

- A `$05` port b4 = 0 állásánál a hanggenerátor négyszögjele nem jut ki, a hangszóró azt a szintet kapja, amit a `$06` port
  b5–b2 bitjébe írunk (0–15).
- A hangszámláló közben tovább jár. A `$05` port b5 = 1 mellett minden körülfordulásakor megszakítást kér, tehát ez a mintaóra.

## 3. Miért éppen 25 az osztó?

```
mintavétel       = 3125000 / 16 / N Hz
két minta között = 16 * N órajel          N = 25:  400 órajel = pontosan 2 képsor
egy kép          = 314 képsor             = pontosan 157 minta
192 képsor       = 96 minta,   122 képsor = 61 minta
```

A minta kiírása ezért minden képen ugyanarra a helyre esik. A grafikus mód a `$06` port b1, b0 bitje, vagyis **ugyanabban a
bájtban van, mint a hangerő**. Elég a mintákba beleírni a módot: 96 mintáig 16 színű, 61 mintáig 4 színű, és a kép kettéoszlik.

A képszámlálót is a mintaóra lépteti. A `HALT` itt nem képszinkron, mert minden mintánál felébred.

## 4. A megszakítás

A kész minták egy pufferben várnak, a kezelő csak kiírja a következőt. A belépéssel együtt 114 órajel, a gépidő 28%-a:

```z80-asm
it:     push af
        ld   a,(iy+0)
        out  ($06),a            ; hangerő és grafikus mód egyszerre
        out  ($07),a            ; nyugtázás
        inc  iyl
        jr   z,.szakasz         ; lap vége: a következő szakasz
        pop  af
        ei
        ret
```

A puffer négy szakaszból áll (két kép, mindegyikben egy felső és egy alsó rész), és mindegyik **lap végén végződik**
(`$xxA0`–`$xxFF` és `$xxC3`–`$xxFF`). Így a szakasz végét az `INC IYL` nulla jelzője mutatja, külön számláló nem kell.
A szakasz utolsó mintája már a másik mód bitjeit viszi, tehát a szakaszváltás mindig eggyel a módváltás után jön.

## 5. A keverés

Képenként egyszer, a főprogramból, abba a képbe, amelyik éppen nem szól:

- Szólamonként egy 16 bites fázis. A lépése `frekvencia * 65536 / 7812,5`, a felső bájtja címzi a 256 bájtos hullámtáblát.
- 4 hullámforma (fűrész, 25%-os impulzus, négyszög, zaj) × 8 hangerő = 32 tábla, 8 KB. Induláskor a gép számolja ki őket.
- Egy szólam értéke 0–21, így három összege 0–63. Ennek a felső négy bitje **épp a b5–b2 helyen áll**: `AND $3C`, `OR mód`,
  és kész a kiírandó bájt, keverőtábla és léptetés nélkül.
- A basszus fél mintavétellel számolódik, mert mély hangnál ez nem hallatszik.

```z80-asm
        add  hl,de              ; a dallam fázisa
        ld   c,h
        ld   a,(bc)             ; B = a hullámforma és hangerő lapja
        exx
        add  a,(hl)             ; + a másik két szólam összege
        and  c                  ; $3C
        or   b                  ; grafikus mód
        ld   (de),a
        inc  l
        inc  e
        exx
```

## 6. A dob

A dob néhány képre a kíséret szólamát veszi el. Képenként egy hangerő és egy lépés írja le:

- **Lábdob:** egy kép zajkattanás, aztán 150 Hz-ről 45 Hz-re zuhanó négyszög.
- **Pergő:** egy kép 200 Hz-es hang, utána hat kép halkuló zaj. **Cin:** két kép halk zaj. **Tam:** 180 Hz-ről 90 Hz-re csúszik.
- **A zaj** véletlen bitekből álló hullámtábla. A lépés a színe: `$100` és fölötte fehér zaj, alatta egyre tompább. Képenként
  véletlen helyről indul, különben a 256 elemes tábla ismétlődése zümmögne.

Ez igazi zaj. A beépített hanggenerátorral képenként egy-egy magas hangot kiadni nem az: az csipog.

## 7. Az indítás

A mintaórát egyszer kell a képhez igazítani:

1. A hang-megszakítás még tiltva, a kurzor-megszakítás az alaphelyén (239. képsor vége). `HALT`-tal várunk rá, mert abból a belépés
   ideje mindig ugyanannyi.
2. Kiszámolt várakozás után `IN A,($5B)`: a hangszámláló elölről indul. A példában a várakozás úgy van beállítva, hogy a kiírások a
   képsor végi sötét, 72 órajeles részre essenek.
3. Hang-megszakítás be (`$05` b5), kurzor-megszakítás ki (R10 = `$20`), új kezelő a `$0038`-ra, `OUT ($07),A`.

Innentől a kép és a hang ugyanabból az órajelből megy, nem csúsznak el egymástól.

Ha a két képrésznek külön kezdőcíme vagy görgetése is van (mint a Craterfallban), a CRTC átírása a szakaszváltás után jöhet,
már engedélyezett megszakítással, hogy közben a minták is menjenek.

## 8. Amire figyelj

- **`DI`:** 280 órajelnél hosszabb tiltás mintát veszít, és onnantól a képosztás is elcsúszik. Lapozáshoz a rövid `DI` belefér.
- **`IY`** a lejátszóé. Az árnyékregisztereket csak a keverés használja, a megszakítás nem.
- **Lapozás:** a puffer mindig belapozott memóriában legyen, a táblák és a kód a keverés alatt szintén.
- **`$06` port:** a mintákban a b7 (nyomtató-STROBE) és a mód is benne van, más ne írja a portot, amíg a zene szól.
- **A keverésnek a kép végéig kész kell lennie.** A főciklusban ez legyen az első, a rajzolás utána jöjjön.
- **ROM-hívás** közben nem mehet, mert a ROM kezelője nem fut. Előbb állítsd vissza a `$0038`-at és a CRTC-t.

## 9. A példa használata

A `python3 build.py` (sjasmplus kell hozzá) elkészíti a `.CAS`-t, a program betöltés után magától indul. Felül 16 színű sávok, alul
4 színű módban négy mező látszik: dallam, basszus, kíséret, dob. Az **1**, **2**, **3**, **4** billentyű kapcsolja őket.

A kotta soronként egy tizenhatod: dallam, basszus, kíséret, dob. A 0 azt jelenti, hogy a hang szól tovább, az `SZ` elhallgattatja.

## 10. Mi van ellenőrizve?

A példa emulátorban, TVC 64k-n és 64k+-on is futott. A képosztás 12, különböző pillanatban készült képen képpontra a 192. képsor után
van, a basszus hangmagassága a felvételen fél hertzen belül egyezik a számítottal, és a kapcsolók működnek. A keverés és a zene képenként
legfeljebb 36 524 órajel alatt kész a 62 800-ból, a közben futó megszakításokkal együtt. A megszakítás a kép maradék részéből is
elvesz 28%-ot, ezért a programnak a gépidő kb. 31%-a marad. **Valódi gépen még nem próbáltuk.**
