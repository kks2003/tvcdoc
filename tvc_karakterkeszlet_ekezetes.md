# TVC karakterkészlet: a magyar ékezetes betűk kódjai

Gyors kereséshez összegyűjtve: milyen kódon vannak a TVC karakterkészletében
a magyar ékezetes betűk, és hogyan lehet őket programból kiírni.

## A kódok

| Betű | Kód (dec) | Kód (hex) | | Betű | Kód (dec) | Kód (hex) |
| --- | --- | --- | --- | --- | --- | --- |
| Á | 128 | `80H` | | á | 144 | `90H` |
| É | 129 | `81H` | | é | 145 | `91H` |
| Í | 130 | `82H` | | í | 146 | `92H` |
| Ó | 131 | `83H` | | ó | 147 | `93H` |
| Ö | 132 | `84H` | | ö | 148 | `94H` |
| Ő | 133 | `85H` | | ő | 149 | `95H` |
| Ú | 134 | `86H` | | ú | 150 | `96H` |
| Ü | 135 | `87H` | | ü | 151 | `97H` |
| Ű | 136 | `88H` | | ű | 152 | `98H` |

Szabály: nagybetű = `80H` + sorszám, kisbetű = `90H` + sorszám, a sorrend
**Á É Í Ó Ö Ő Ú Ü Ű**.

A 128–159 (`80H–9FH`) tartomány többi kódja a bekapcsolás utáni
alapállapotban:

| Kód | Karakter | Kód | Karakter |
| --- | --- | --- | --- |
| 137 (`89H`) | ┌ | 153 (`99H`) | ┘ |
| 138 (`8AH`) | ┐ | 154 (`9AH`) | └ |
| 139 (`8BH`) | │ | 155 (`9BH`) | ─ |
| 140 (`8CH`) | ├ | 156 (`9CH`) | ┬ |
| 141 (`8DH`) | ┴ | 157 (`9DH`) | ┴ |
| 142 (`8EH`) | ┼ | 158 (`9EH`) | inverz C (CAPS LOCK kurzor) |
| 143 (`8FH`) | inverz A (ALT LOCK kurzor) | 159 (`9FH`) | inverz S (SHIFT LOCK kurzor) |

- 0–31: vezérlőkarakterek; 32–126: ASCII.
- 128–159: újradefiniálható karakterek, a fenti alapállapottal.
- 160-tól: a felhasználó által definiálható karakterek.

## Billentyűzetről

- **SHIFT nélkül:** a kisbetűs ékezetesek (`90H..98H`).
- **SHIFT-tel:** a nagybetűsek (`80H..88H`).
- **ALT + számjegy:** `A0H..A9H`.
- **ALT + betű:** `B1H..CAH`.
- **ALT + ékezetes betű:** `D0H..D8H`.
- **CTRL + ékezetes betű:** `CFH..DFH` körül (a teljes táblázat az
  `ai_tananyag/TVC_Assembly_Programozas_AI_tananyag.md` 15. fejezetében van).

## Kiírás programból

- **BASIC:** `PRINT CHR$(144)` kiírja az `á`-t. Egy idézőjelek közötti
  szövegben a kódok közvetlenül is állhatnak, mert a BASIC a
  szövegkonstansokat nem tokenizálja (a `80H` fölötti bájtok máshol
  kulcsszavakat jelölnek), a PRINT pedig nyersen írja ki őket.
  Emulátorban kipróbálva (TVC 64k, BASIC 1.2): egy tárolt BASIC sor
  `PRINT "` + `80H 72H 76H 92H 7AH 74H 98H 72H 95H` + `"` kiírja, hogy
  `Árvíztűrő`.
- **Gépi kód:** a karakterkiíró rendszerhívás ugyanezeket a kódokat kapja.

## Források

- `tvc_basic.md`, 5.1. melléklet „Definiált karakterek” (a teljes 32–159-es
  táblázat).
- `ai_tananyag/TVC_Assembly_Programozas_AI_tananyag.md` (újradefiniálható
  karakterek, billentyűkódok) és az angol változata.
- `TRSE/TRSE_TVC_Tudastar.md`, `ai_tananyag/TVC_TRSE_Pascal_AI_tananyag.md`
  (Á = 128, a kis betűk 144-től).
- Ep128web `web/shell/ep128.js` (`TVC_HU`: a képernyő szövegének
  visszafejtése ugyanezzel a táblával).
