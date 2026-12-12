# Doberdo Brothers forráskódok – TVC Developer Tool 2.20+

A Doberdo Brothers (Major Tamás, Misi) TVC-s forráskódjai abban a változatban,
amely csak a **TVC Developer Tool (DevTool) 2.20 vagy újabb** verziójával fordítható
(`struct`, `mblock`, `sizeof()` direktívák).

| Mappa | Tartalom |
|---|---|
| `IKPlus/` | International Karate+ (2019): `IKPlusPlus.dt80asm` és a grafika (`IKGraph.dt80inc`). A változók a felső memórialapra (`UPPER_PAGE = $C000`) kerültek `mblock`-kal. |
| `Puckman/` | Puckman: `PacMan.dt80asm`, `struct GOBJ` szerkezetű sprite-tömbbel a felső lapon. |
| `DTMusicPlayer2/` | DevTool zenelejátszó 2 (`DTMusicPlayer2Uj.dt80asm`), megszakításból futó lejátszó. |

A régebbi DevTool-lal fordítható változatok és a hozzájuk tartozó egyéb fájlok
(`.dt80work`, `IKSONG.CAS`) itt vannak:
`sources/IK Plus source/` és `sources/puckman_source/`.

Az IK+ elkészítésének leírása: „IK Plus TV-Computer (2019) – Hogyan készült” (Doberdo Brothers).
