# Dob, basszus és dallam egyetlen hangon

A TVC beépített hanggenerátora egyszerre egy hangot tud. Ha viszont **képkockánként** eldöntjük, hogy éppen a dob, a basszus
vagy a dallam szóljon rajta, a fül kiegészíti a megszakított dallamot, és az egész többszólamú zenének hallatszik. Így szól
az **Axis 2** introzenéje is, hangkártya nélkül. Ez a leírás a módszert mutatja be, saját dallammal írt, futtatható példával.

Példa: [sources/EgyHangTobbSzolam/](sources/EgyHangTobbSzolam/) (forrás, kész `.CAS` és meghallgatható `.mp3`).

## 1. Miben más, mint a valódi több szólam?

| | Egy hang, képkockánkénti váltással | Valódi 2-3 csatorna (pl. `3 csatornás asm lejátszó`) |
|---|---|---|
| Hogyan szól | a hanggenerátor négyszögjele, másodpercenként 50 döntés | több ezer hang-megszakítás keveri a mintákat |
| Gépidő | 1-2% | 29–77% |
| Megszakítás | nem kell hozzá, a `HALT` képszinkron marad | hang-megszakítás kell, a `HALT` arra is felébred |
| Egyszerre szóló hangok | **egy**, a többi csak odaképzelt | valóban 2-3 |
| Mire jó | játék alá, főcímhez, 16 színű mód és sok mozgás mellé | főcímhez; a 2 csatornás játék alá is |

Két hosszan kitartott hangot, akkordot ezzel nem lehet megszólaltatni. Ritmusos zenéhez való.

## 2. Az elv

Képkockánként egyszer, fontossági sorrendben:

1. **Dob:** ha most szól dob, akkor az kapja a hangot, 1–4 képkockára.
2. **Frissen pengetett basszus:** 2 képkockára.
3. **Dallam:** ez szól az idő legnagyobb részében.
4. **Basszus:** ha a dallam szünetet tart, végig a basszus szól.

A megszakított szólam közben is „öregszik”: a dallam nem kezdődik újra a dob után, hanem ott folytatódik, ahol tartana
(hangerő, vibrato). Ettől tűnik úgy, mintha végig szólt volna. Az új basszushang viszont megvárja, hogy a dob véget érjen,
különben teljesen elveszne.

```
képkocka   0  1  2  3  4  5  6  7  8  9 10 ... 36 37 38 39 ...
dob        L  L  L  L  .  .  .  .  .  .  .      .  .  .  .
basszus    .  .  .  .  B  B  .  .  .  .  .      B  B  .  .
dallam     -  -  -  -  -  -  D  D  D  D  D      -  -  D  D
                       L = lábdob, B = basszus, - = a dallam ilyenkor nem hallatszik
```

## 3. Az Axis 2-ben mért értékek

Emulátorban, az intro alatt, képkockánként kiolvasva a kiírt hangmagasságot és hangerőt:

| | Magasság képkockánként | Hangerő |
|---|---|---|
| Lábdob | 178, 93, 57, 51 Hz | 15 |
| Pergő | kb. 270 és 430 Hz között ugrál, 5-6 képkockán át | halkul |
| Basszus | 87, 87 Hz (két képkocka) | 15 |
| Dallam | pl. végig 175 Hz; jellemzően 100–220 Hz | 15-ről lassan halkul, 9-ig és lejjebb |

**500 Hz fölött szinte semmi nem szól**, cin sincs. A dallam halkabb a doboknál, és a dob előtt-után ugyanazon a
hangon van. A megszakításkezelő közben csak nyugtáz: nincs mintakeverés, nincs hang-megszakítás.

## 4. Hogyan lesz ebből dob?

- **Lábdob:** gyorsan zuhanó hangmagasság, 4 képkocka alatt kb. 180 Hz-ről 50 Hz-re, teljes hangerővel.
- **Pergő:** 4 képkocka, képkockánként véletlen magasság **270 és 420 Hz között**, halkulva.
- **Cin ne legyen.** A gépben nincs zajgenerátor, és egy képkockányi (20 ms) magas hang nem zajnak, hanem magas csipogásnak
  hallatszik. Ugyanezért ne menjen a pergő véletlen hangja 500 Hz fölé.

A legmélyebb hang 47,7 Hz (`PITCH` = 0), ennél mélyebbre a lábdob sem mehet.

## 5. A lejátszó magja

```z80-asm
zene:   ld   hl,szamlalo        ; képkockánként egyszer
        dec  (hl)
        call z,lepes            ; új tizenhatod a kottából
        ; ha (dob_mut) <> 0:  a dob következő képkockája -> DE, C, majd kiir
        ld   a,(bas_elony)      ; friss basszus?
        or   a
        jr   z,.dallam
        dec  a
        ld   (bas_elony),a
        jr   .basszus           ; ha nem, a dallam; ha az sincs, a basszus

kiir:   ld   a,c                ; DE = PITCH, C = hangerő 0..15
        add  a,a
        add  a,a
        ld   b,a
        ld   a,($0B13)          ; a $06 port tükre: a grafikus mód bitjei maradjanak
        and  $C3
        or   b
        ld   ($0B13),a
        out  ($06),a
        ld   a,e
        out  ($04),a
        ld   a,($0B12)          ; az $05 port tükre: b7, b6 a magnómotoré
        and  $C0                ; b5 = 0: nincs hang-megszakítás
        or   $10                ; b4 = 1: szól
        or   d
        ld   ($0B12),a
        out  ($05),a
        ret
```

Ez kivonat, a teljes, fordítható változat a példa forrásában van. `PITCH = 4096 - 195312,5 / f`.

## 6. Hogyan írj rá zenét?

- **A basszus a dobok közé kerüljön**, ne ugyanarra az ütésre. A példában a lábdob és a pergő a 0., 4., 8., 12. tizenhatodon van, a
  basszus a 6. és a 14.-en. A lábdob úgyis mélyen szól, azon az ütésen pótolja a basszust.
- **A dallam hangja legyen hosszabb** a megszakításoknál: legalább 6 képkocka, különben a dob elnyeli.
- **Ritkán szakítsd meg a dallamot.** Két basszuspengetés között legyen legalább 24 képkocka, két dob között legalább 11. A sűrű
  váltogatás és a gyors akkordbontás csilingel.
- **A dallam legyen mély:** kb. 100–260 Hz. Négyszögjelnél ez még telt, efölött egyre élesebb.
- **Hangerő:** dob 15, friss basszus 13-15, dallam 14-ről 9-re halkulva.
- **A dallam szüneteiben** hallatszik igazán a basszus, ezért érdemes szünetet írni a dallamba.

## 7. A példa használata

A `python3 build.py` (sjasmplus kell hozzá) elkészíti a `.CAS`-t. A program betöltés után magától indul.
A képen balról jobbra a dallam, a basszus és a dob mezője van; az világít, amelyik éppen szól. Az **1**, **2** és **3**
billentyű ki-be kapcsolja őket, így külön-külön is meghallgathatók. A kikapcsolt szólam mezője eltűnik.

A saját programodba a `zene` rutint és ami utána jön a `mutat` címkéig, valamint a változókat és a táblákat kell átvinni.
Induláskor tiltsd le a hang-megszakítást (`$05` port, b5 = 0), és hívd képkockánként egyszer a `zene` rutint. AF, BC, DE és HL
értéke elromlik. Hangeffekthez tegyél egy ötödik, mindent megelőző szintet a dob elé.

## 8. Mi van ellenőrizve?

A példa lefordult, és emulátorban (TVC 64k és 64k+) futott. A felvételből képkockánként visszamérve a lábdob, a basszus és a
dallam a várt magasságon szól, 500 Hz fölött nincs semmi, és a három kapcsoló is működik. A `zene` rutin gépidejét is ott mértük:
átlag 753, legfeljebb 1136 órajel képkockánként, vagyis a gépidő 1,2, legfeljebb 1,8%-a.
**Valódi gépen még nem próbáltuk.**
