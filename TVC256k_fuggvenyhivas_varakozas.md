# TVC256k++: a kártya függvényeinek hívása és megvárása

Miért lehet hibás a valódi kártyán egy program, amely emulátorban jó, és hogyan kell
helyesen hívni a beépített függvényeket. A leírás a kártya 0.25-ös firmware-ének
forrásán ([dikdom/tvc256kplusplus](https://github.com/dikdom/tvc256kplusplus),
`TVC-IO-main-sys.c`) és a Zaxxon átirat valódi gépen talált és ott kipróbált hibáján alapul.

## A szabály röviden

> **Függvényhívás után addig ne nyúlj a kártyához, amíg a `$C0` (listás hívásnál a `$C6`)
> regiszter 255-öt nem ad. Várakozáskor minden olvasás előtt újra ki kell választani a
> regisztert.**

## A tünet

A Zaxxon 256k++-os változata emulátorban hibátlan volt. Valódi gépen a címkép helyén csak
egy sor fehér és egy sor zöld függőleges csík látszott, kb. 1 karakter magasan.

## Az ok

A kártyán két processzormag dolgozik:

1. Az egyik a Z80 buszát szolgálja ki. A regiszterbe írt értéket azonnal eltárolja, és egy
   várakozási sorba is beteszi.
2. A másik a sort dolgozza fel, és ez futtatja a függvényeket, **később**. Közben USB-vel is
   foglalkozik, ezért a késés változó.

A függvény a paramétereit **nem a híváskor, hanem az induláskor** olvassa ki: ekkor nézi meg
a `$C1` (paraméterek kezdete) és a P2/P3 lapválasztó (`$B0`, `$B1`) pillanatnyi értékét, és
ekkor olvassa a paraméterbájtokat is.

Ha a program a hívás után rögtön továbbmegy, és a következő híváshoz átírja a
paramétereket, akkor az első függvény már a második adataival fut le. Az elsőnek szánt munka
kimarad, a második kétszer történik meg.

Az az emulátor, amely a függvényt a hívás pillanatában végrehajtja, ezt elrejti.

## A helyes hívás

Példa: a kártya az 1-es portban van, az alapcíme `$20` (`$10 + $10 * port`).

```asm
CARD    equ $20             ; 0-s port: $10, 1-es: $20, 2-es: $30, 3-as: $40

; A = a fuggveny szama. A parameterek mar a helyukon vannak.
; Elrontja: AF
exec_func:
        push af
        ld   a, $C0         ; REG_FUNCTION_EXECUTE
        out  (CARD), a
        pop  af
        out  (CARD+1), a    ; a fuggveny bekerul a sorba
ef_wait:
        ld   a, $C0         ; MINDEN olvasas elott ujra kivalasztjuk
        out  (CARD), a
        in   a, (CARD+1)
        inc  a              ; 255 = kesz
        jr   nz, ef_wait
        ret
```

- **Listás hívás (`$C6`)**: ugyanez, a kiválasztott regiszter `$C6`, az érték a hívások száma,
  és a `$C6`-ot kell olvasni, nem a `$C0`-t.
- **Eredmény**: a `$C2` regiszter csak a várakozás után érvényes.
- **Megszakítás**: ha a megszakítási rutin is használja a kártyát, ugyanazon a portpáron
  elállítja a kiválasztott regisztert. Használd ott a második portkészletet (alap + 4, + 5,
  + 6), vagy tiltsd a megszakítást a kiválasztás és az adatművelet között. Függvényt pedig ne
  hívjon a megszakítás, amíg a főprogramé fut: a paraméterek helye közös.

## Miért kell újra kiválasztani a regisztert?

A kártya minden adatolvasás és -írás után továbblépteti a kiválasztott regisztert. A lépésköz
bekapcsoláskor **1**. Ezért ez a ciklus hibás:

```asm
        ld   a, $C0
        out  (CARD), a
rossz:  in   a, (CARD+1)    ; $C0, majd $C1, $C2, $C3 ...
        inc  a
        jr   nz, rossz      ; valamelyik regiszter veletlenul 255: "kesz"
```

A `$C7` regiszter (`REG_FUNCTION_BITMAP_BASE`) alapértéke 255, ezért ez a ciklus néhány
olvasás után akkor is kilép, ha a függvény még el sem indult.

Csak akkor működik, ha a lépésközt (alap + 2 port) előbb 0-ra állítottad. Az újbóli
kiválasztás mindkét esetben jó.

## Amit a várakozás vége előtt nem szabad

| Művelet | Mi történik |
|---|---|
| új hívás a `$C0` / `$C6` regiszterbe | a két hívás paraméterei összekeverednek; a 255 az első végét jelzi, nem a másodikét |
| `$C1` írása | a függvény máshonnan olvassa a paramétereit |
| P2 / P3 lapozása (`$B0`–`$B5`) | a függvény másik lapon keresi a paramétereit |
| a paraméterbájtok átírása | a függvény az új értékekkel fut |
| a forrásadat átírása, a cél olvasása | félkész vagy hibás adat |

## További buktatók

- **Fix várakozás (`djnz`, néhány `nop`) nem elég.** A futási idő a függvénytől, az
  adatmennyiségtől és az USB-forgalomtól is függ.
- **Bekapcsoláskor a `$C0` értéke 0, nem 255.** Az első hívás *előtt* ne várj 255-re, mert
  végtelen ciklus lesz. A hívás *után* várj.
- **Időkorlát**: ha a ciklusba időkorlátot teszel, lejártakor hibát jelezz. Ne menj tovább úgy,
  mintha a függvény kész lenne.
- **Sebesség**: ha a Z80 közben mást is tudna csinálni, a várakozást a következő
  kártyahasználat *elé* is teheted. Az első hívás előtt ezt ki kell hagyni (lásd fent). Sok
  apró hívás helyett használj listás hívást (`$C6`), így csak egyszer kell várni.

## TRSE: a `TVC256K.tru` unit

A unit `ExecFunction` eljárása (és a `LoadBMP` belső várakozása) nem választja ki újra a
regisztert olvasás előtt, és a unit a lépésközt sem állítja 0-ra. Alapbeállítással tehát nem
várja meg biztosan a függvényt. Megoldás a unit módosítása nélkül: a kártya megtalálása után,
a program elején egyszer

```pascal
TVC256K::SetRegisterIncrement(0);
```

Ezután a várakozás jó, de az a kód, amely az automatikus léptetésre épít (egymás utáni
regiszterek írása egy kiválasztással), nem fog működni. Ott a léptetést csak az írás idejére
kapcsold be. Ez a rész a unit forrásának olvasásán alapul, valódi kártyán nem lett kipróbálva.

## Ellenőrzés

- [ ] Minden `$C0` / `$C6` írás után van várakozás?
- [ ] A várakozás ugyanazt a regisztert olvassa, amelyikbe a hívás írt?
- [ ] A ciklus minden olvasás előtt újra kiválasztja a regisztert (vagy a lépésköz biztosan 0)?
- [ ] A megszakítás nem állítja el a kiválasztott regisztert?
- [ ] A program valódi kártyán is ki lett próbálva?

Az a tény, hogy egy program emulátorban jó, önmagában nem bizonyítja, hogy megvárja a kártyát.
