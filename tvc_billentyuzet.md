# A TVC billentyűzete: kiosztás és mátrix

![A TV-Computer billentyűzete](tvc_billentyuzet.jpg)

A magyar kiosztású gép billentyűi, és az, hogy melyik billentyűt a mátrix melyik sorában és bitjén kell keresni.

## Mátrix (sor és bit)

A billentyűkön az első jel az alap-, a második a SHIFT-tel elérhető; a betűknél csak a nagybetű szerepel.

| Sor | b7 | b6 | b5 | b4 | b3 | b2 | b1 | b0 |
|---|---|---|---|---|---|---|---|---|
| 0 | `4` `!` | `1` `'` | Í | `6` `/` | `0` `&` | `2` `"` | `3` `+` | `5` `%` |
| 1 | `7` `=` | Ö | Ó | `*` `#` | Ü | `9` `)` | `8` `(` | `^` `~` |
| 2 | R | Q | `@` `` ` `` | Z | `;` `$` | W | E | T |
| 3 | U | P | Ú | `[` `{` | Ő | O | I | `]` `}` |
| 4 | F | A | `<` `>` | H | `\` `\|` | S | D | G |
| 5 | J | É | Ű | RETURN | Á | L | K | DEL |
| 6 | V | Y | LOCK | N | SHIFT | X | C | B |
| 7 | M | `-` `_` | SPACE | CTRL | ESC | `.` `:` | `,` `?` | ALT |
| 8 | – | balra | jobbra | gyorsítás | tűz | le | fel | INS |
| 9 | – | balra | jobbra | gyorsítás | tűz | le | fel | – |

- A **8. sor** a beépített botkormány és a vele párhuzamos jobb oldali (elülső) csatlakozó, a **9. sor** a bal oldali (hátsó).
  Az INS a 8. sorban van. A beépített botkormányon nincs tűz- és gyorsítógomb.
- A két SHIFT ugyanaz a mátrixhely, nem lehet őket megkülönböztetni.
- A billentyűk nincsenek diódával szétválasztva: kettőnél több egyidejű lenyomás téves billentyűt is mutathat.

## Hol van a billentyűzeten

A számpár: mátrixsor/bit. Az elrendezés a képét követi.

**1. billentyűsor**

| Í | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | Ö | Ü | Ó | `*` | `^` | INS | ESC |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0/5 | 0/3 | 0/6 | 0/2 | 0/1 | 0/7 | 0/0 | 0/4 | 1/7 | 1/1 | 1/2 | 1/6 | 1/3 | 1/5 | 1/4 | 1/0 | 8/0 | 7/3 |

**2. billentyűsor**

| `@` | `;` | Q | W | E | R | T | Z | U | I | O | P | Ő | Ú | `[` | `]` | DEL |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2/5 | 2/3 | 2/6 | 2/2 | 2/1 | 2/7 | 2/0 | 2/4 | 3/7 | 3/1 | 3/2 | 3/6 | 3/3 | 3/5 | 3/4 | 3/0 | 5/0 |

**3. billentyűsor**

| `<` | `\` | A | S | D | F | G | H | J | K | L | É | Á | Ű | RETURN |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 4/5 | 4/3 | 4/6 | 4/2 | 4/1 | 4/7 | 4/0 | 4/4 | 5/7 | 5/1 | 5/2 | 5/6 | 5/3 | 5/5 | 5/4 |

**4. billentyűsor**

| LOCK | SHIFT | Y | X | C | V | B | N | M | `,` | `.` | `-` | SHIFT |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 6/5 | 6/3 | 6/6 | 6/2 | 6/1 | 6/7 | 6/0 | 6/4 | 7/7 | 7/1 | 7/2 | 7/6 | 6/3 |

**5. billentyűsor**

| CTRL | SPACE | ALT |
|---|---|---|
| 7/4 | 7/5 | 7/0 |

## Közvetlen olvasás

A 03H port alsó négy bitje választja a sort, az 58H port adja a biteket: **a lenyomott billentyű bitje 0**. A 03H felső
bitjei a bővítőkártyát választják, ezért a `0B11H` tükörből kell venni őket.

```z80-asm
        LD   A,(0B11H)      ; a 03H port tükre
        AND  0F0H           ; a sor száma nulla: 0. sor
        OUT  (03H),A
        IN   A,(58H)
        BIT  5,A            ; Í: 0. sor, 5. bit
        JR   Z,LENYOMVA

        LD   A,(0B11H)
        AND  0F0H
        OR   7              ; 7. sor
        OUT  (03H),A
        IN   A,(58H)
        BIT  4,A            ; CTRL: 7. sor, 4. bit
        JR   Z,LENYOMVA
```

Ha a ROM megszakítása is ír a 03H portra, az `OUT` és az `IN` közé ne essen megszakítás (`DI`/`EI`).

Futó ROM-megszakítás mellett ugyanez a `PICTURE` rendszerváltozóból is olvasható: `0B51H` + sor, itt **a lenyomott billentyű bitje 1**.

```z80-asm
        LD   A,(0B51H)      ; 0. sor
        AND  20H            ; Í
        JR   NZ,LENYOMVA
```

BASIC-ben: `PEEK(2897+sor)`.

## Honnan való

- A mátrix a ROM dekódoló tábláiból készült (`D7BFH`: alap, `D80FH`: SHIFT; lásd a
  [ROM-listát](<Kaszanyiczki Laszlo - A Videoton TV-Computer ROM listaja.md>)); az alaptábla az `ep128emu_roms-2.0.11.bin`-ben lévő ROM-mal egyezik.
- Az elrendezés és a feliratok egy valódi gép fényképéről valók.
- Az Í, a CTRL, a SPACE, az ESC és a botkormány olvasása emulátorban, futó programban kipróbálva; a többi a ROM-tábla alapján.
- A [tvchardver.md](tvchardver.md) 10. ábrája és az [operaciosrendszer.md](operaciosrendszer.md) 13. függeléke beolvasásból készült, több billentyű ott hibás.
