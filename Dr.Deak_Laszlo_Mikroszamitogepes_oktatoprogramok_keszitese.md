<!-- TVC PDF -> Markdown | Forras: Dr.Deak_Laszlo_Mikroszamitogepes_oktatoprogramok_keszitese.pdf | Oldalak: 1-154 -->
<!-- Keszult: 2026-10-01 17:48:25 (Beagyazott OCR szovegbol kinyerve) -->

<!-- page:1 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:2 -->
### DR. OBÁDOVICS' J.GYULA 

# MATEMATIKA
**A könyv két kötete a középiskolai, technikumi matematika anyagot rendszerezett formában tárgyalja. Segítséget kíván nyújtani a korábban tanult ismeretek felfrissítéséhez, újratanulásához, illetve kibővítéséhez. A " Nyitott Egyetem " matematikai és szaktárgyi anyagának elsajátításához a könyv elméleti anyagának biztos tudása mellett, annak gyakorlati alkalmazásában is kellő jártasságot kell szerezni. Az Olvasót ebben való törekvésében a könyv számos kidolgozott példája támogatja. Az anyag nehezebb részeinek elsajátítását a Commodore 64 típusú személyi számítógépre kidolgozott program-csomag is elősegíti. A program-csomag az oktatási feladatok ellátása mellett az ellenőrző kérdésekre adott válaszok alapján a tudásszint mérését is lehetővé teszi.**

---

<!-- page:3 -->
**DR. DEÁK LÁSZLÓ** 

## MIKROSZÁMÍTÓGÉPES
## KÉSZÍTÉSE ÉS ALKALMAZÁSA
**ALKALMAZÁSTECHNIKAI TANÁCSADÓ SZOLGÁLAT DUDAPEST,** 1988

---

<!-- page:4 -->
Lektorálta: 

Dr. Lukács József Dr. Szilassi Lajos főiskolai docens 

Kiadó; LSI Alkalmazástechnikai Tanácsadó Szolgálat Felelős kiadó: Dr. Kovács Magda Témafelelős: Sziklai Klára Szedés: LSI ATSz Technikai szerkesztő: Nagy Olivér ISBN: 963 592 751 7 Engedélyszám: 51938 **Készült az O M IK K nyomdájában 1011 Budapest, Gyorskocsi u. 5—7. Felelős vezető: Tóth Károly**

---

<!-- page:5 -->
Tartalomjegyzék 

###### TARTALOMJEGYZÉK 

|Beveze|tés ..............................................................................................................................................
5|
|---|---|
|1.|Mi az o kta tó p ro g ra m ? .........................................................................................................
6|
|2.|M it adhat a m ikroszám ítógép az oktatásnak?............................................................
15|
|3.|Mire használhatjuk a m ikroszám ítógépet az iskolában?.........................................
18|
|4.|Készítsünk saját program ot is !..........................................................................................
23|
|5.|Hogy fogjunk hozzá?.
.......................................................................
25|
|6.|Hogy építsük fel program unkat?......................................................................................
29|
|7.|A m odulok gépi m e g v a ló s ítá s a ......................................................................................
32|
|7.1.|Az inform ációs m o d u l.........................................................................................................
32|
|7.1.1.|Szöveg k ö z lé s e ....................................................................................................................
32|
|7.1.2.|A karakterek m ó d o s ítá s a .................................................................................................
36|
|7.1.3.|Táblázatok.................................................................................................................................
43|
|7.2.|A kérdező m odul (ké rd é s-vá la sz)..................................................................................
45|
|7.3.|A válaszelemző m o d u l.........................................................................................................
53|
|8.|G ra fik a .......................................................................................................................................
62|
|8.1.|Karakteres g ra fik a ................................................................................................................
63|
|8.1.1.|R a jz o lá s ...................................................................................................................................
63|
|8.1.2.|M o z g a tá s ...............................................................................................................................
65|
|8.2.|P ontgrafika...............................................................................................................................
74|
|8.2.1.|R a jz o lá s ...................................................................................................................................
76|
|8.2.2.|M o z g a tá s ...............................................................................................................................
87|
|8.2.3.|S p rite -g ra fik a ........................................................................................................................
96|
|8.3.|
Színek a program okban
....................................................* ........................................
105|
|9.|Hangos is lehet a p r o g r a m .............................................................................................
110|
|9.1.|
Hang e lő á llítá s a ....................................................................................................................
110|
|9.2.|Program ok ö ssze fű zé se .....................................................................................................
119|
|10.|Játék, verseny, o k t a tá s.....................................................................................
121|
|10.1.|
Szaktárgyi játékok..............................
121|
|10.2.|P rogram védelem ....................................................................................................................
129|
|11.|Egyéb iskolai fe lh a s z n á lá s o k ..........................................................................................
132|
|11.1.|
A d a tfe ld o lg o z á s ..............................................................................
132|
|11.2.|P erifériák...................................................................................................................................
141|
|12.|Iro d a lo m je g yzé k....................................................................................................................
143|
|12.1.|
Hivatkozások
.......................................................................................................................
143|
|12.2.|A jánlott ir o d a lo m .................................
144|
|12.2.1|Könyvek
...............................................................................................................................
144|
|12.2.2|Folyóiratcikkek
....................................................................................................................
145|

3

---

<!-- page:6 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:7 -->
Bevezetés 

###### bevezetés 

Örvendetes, hogy a magyar iskolák csaknem mindegyike rendelkezik m ikroszám ítógéppel. A jó program ok biztosítása azonban zökkenőkkel halad. G yakorlott pedagógusoknak ritkán van idejük és lehetőségük arra, hogy programozóvá képezzék magukat. Sok programozó viszont nem ism eri az iskolák igényeit és lehetőségeit, így a kereskedelemben kapható oktatóprogram ok nem mindig segítik igazán az iskolai munkát. E könyv szándéka, hogy szerény lehetőségeivel szűkítse a m eglévő szakadékot, a két oldalt közelítse egymáshoz. 

M atem atikus és program ozó legfeljebb az első hat fejezetet olvassa el, a többi olyan pedagógusoknak szól, akik csak a BASIC alapelemeit ismerik, de van szám ítógépük és szeretnének valam it önállóan csinálni. Ezért egy gyakorlott program ozó sok m indent furcsának találna, nem értené, m iért nem irtuk a program okat szebben, töm örebben, úgy, hogy gyorsabban fusson, kevesebb helyet foglaljon, m iért magyarázunk 'egyszerű' dolgokat, stb. Akiknek viszont szól a könyv, ezeket feltehetőleg nem róják fel. Egy pedagógus az iskolai munka m ellett, jó ha a BASIC nyelv alapjait el tudja sajátítani, fu tta tni a kész program okat. Ez a könyv azoknak kíván segíteni, akik az alapokon túl kívánnak lépni, szeretnének testre szabott, saját munkájukat segítő egyedi program okat írni és használni. M egpróbálunk a könyvben olyan modulokat, mintákat adni, amelyekben a szöveget sajátjukra cserélve, s a m odulokat összefűzve kész az első használható program. E gy-egy program részt bem utatunk a 'legkezdetlegesebb' formában, majd fejlesztve, töm örítve, jobb m egoldásokat ismertetve. Ebben a folyam atban azonban nem m együnk messzire, alapvető szempont a könnyű megértés. Az egyes m egoldásokat tö b b nyire bem utatjuk a legelterjedtebb gépekre (C16, plus/4, C64, PRIMO, TVC), ezért érte lemszerűen mindenki talál a könyvben számára feleslegeset - am iért elnézést kérünk. 

A könyv első részében az oktatóprogram ok történeti tapasztalatai és didaktikája kapott helyet. Úgy gondoljuk, ezzel segíthetünk abban, hogy a készítendő program ok fontos, konkrét didaktikai feladatok megoldását tűzhessék ki célul. 

A készen kapható oktatóprogram okhoz rendszerint nincs sem m ilyen felhasználói útm utató, m ódszertani ajánlás. Bízunk abban, hogy a könyv első része e kész program ok alkalmazásában is segítséget nyújthat. 

A könyvben szereplő program listák részben tanárjelöltek oktatására, illetve iskolákban felhasználásra került program okból valók, részben a könyv m ondanivalójának illusztrálására készültek. Kazettán is m egrendelhetők a könyv végében elhelyezett m egrendelőlap beküldésével. A jelölésekben a magyar nyelvű számítástechnikai (részben a pedagógiai) irodalom ban m egszokottakhoz alkalmazkodtunk. 

A könyv elsősorban a nem matematika szakos pedagógusokhoz szól - a szerző sem az. Célunk, hogy reál és humán szakosok egyaránt kedvet kapjanak a program íráshoz, amelyet csak elkezdeni nehéz. Ehhez a kezdéshez kíván sok sikert 

Szeged, 1988. 

a szerző. 

5

---

<!-- page:8 -->
Mi az oktatóprogram? 

###### 1. Mi az oktatóprogram? 

A program ozott oktatás kezdeteire vonatkozóan nem egységesek a vélemények. Akik az elgondolás lényegét a gépek alkalmazásában látják, a XIX. századra teszik kezdetét, ugyanis az első oktatógép szabadalmat 1866-ban adták ki egy helyesírást tanító gépre. Akik az egyéni ütemben való haladást tekintik legfontosabbnak, az ókori Görögországig vezetik vissza a gondolatot: ott alakultak ki az egyéni oktatás első form ái. Vannak, akik a program ozott oktatást a tanulók egyéni munkája egyik válfajának tekintik, nem pedig más módszernek. 

A program ozott oktatás tulajdonképpeni története azonban 1954-től szám ítható, B.F. Skinner nagyhatású tanulm ányának [1] megjelenésétől. Bár az alapok jóval messzebbre nyúlnak vissza, nem véletlen, hogy a program ozott oktatás nagyarányú elterjedése az 50-es évek m ásodik feleben es a 60-as években következett be. A fejle tt országokban ekkor érte el a tudom ányos-technikai forradalom a közoktatást, és döntő változást sürgetett. A pedagógia egykori célja - átadni az emberiség által alkotott, g yű jtö tt minden lényeges értéket, ism eretet - végleg tarthatatlanná vált. A legfontosabb kényszerítő hatások: 

   - Az oktatás tartalm át adó tananyag mennyiségileg és m inőségileg növekedett, változékonyabb lett. 

- A képzés legtöbb szintjén töm egigénnyé vált a tanulás. A követelm ények em elkedése ellenére a képzési időt nem lehetett lényegesen növelni. 

   - A fejlődés egyre gyorsuló tem pója m iatt a permanens tanulás igénye került előt érbe, nélkülözhetetlenné váltak az átképző és továbbképző tanfolyam ok. 

A tudom ányos-technikai forradalom eredményeként technikai téren m egindulhatott az oktatás korszerűsítése: egyre modernebb inform ációközlő berendezések jelentek meg az iskolákban. Az új technika azonban nem jelentette a módszerek, szervezeti form ák, vagyis a tanítási technológia olyan fejlődését, amely m egfelelt volna a m egnövekedett társadalm i igényeknek. Mind jobban kiütköztek a hagyományos oktatási m ódszerek fogyatékosságai, melyek alapvetően egy szempont köré csoportosíthatók: a tanulót passzív befogadónak tekintik, a tananyag csak célként funkcionál, eszközként nem. A szakirodalom ban leggyakrabban felvetett hiányosságok: a tanítási órákon túlsúlyban van a tanár tevékenysége; túl nagy a szerepe az averziv ellenőrzésnek, kényszerítésnek; a tanítási órákon kevés a m egfelelő visszacsatolás és megerősítés; a tananyag m egértése, megtanulása és ellenőrzése időben túlzottan szétválik; az oktatási rendszer túlzottan épít az otthoni tanulásra. 

A fentiek elemzése alapján kirajzolódott a jövő iskolájának alapvető feladata: **tanulni** tanítson meg, készítse fel az ifjúságot a permanens önművelésre, továbbképzésre, m űvelődésre, alkotásra. Ennek m egvalósítása érdekében fel kell számolni az averziv m ódszerek túlsúlyát, a tanulókat csak befogadó közegnek tekintő szem léletet, csökkenteni kell az otthoni tanulás szerepét, meg kell terem teni az iskolai munka individualizálásának lehetőségét - csak a legfontosabbakat említve. Érthető, hogy am ikor a program ozott oktatás ezekre a problémákra kínált megoldási lehetőséget, nagy figyelm et keltett. 

A program ozott oktatás pszichológiai alapjai E. L. Thorndike tanuláselm életéig [2] nyúlnak vissza, aki állatkisérletekre alapozva új módon tudta m egközelíteni a tanulás és gondolkodás fogalm at. Tanuláselm éle tét három alaptörvényben foglalta össze: 

6

---

<!-- page:9 -->
Mi az oktatóprogram? 

- A gyakorlás törvénye (The Law of Exercise) szerint a gyakorlás révén az inger és reakció kapcsolata erősödik, nem gyakorlás révén gyengül. 

- A következmény, vagy effektus törvénye (The Law of Effect) szerint az a kapcsolat, melyet a dolgok m egnyugtató állapota kisér, ezáltal erősödik, az viszont, am it kielégületlenség kisér, gyengül. 

- A készség törvénye (The Law of Readness) szerint ha egy cselekvésre nem vagyunk felkészülve és mégis kényszerítenek rá, akkor az számunkra kellemetlen. 

Thorndike tanulási törvényei elég mechanikus szemléletűek,de a m egerősítés fogalm ának megalkotása és az emberi tanulásra való alkalmazhatósága m iatt előrem utatóak, továbbfejleszthetőek. 

A program ozott oktatás első gyakorlati úttörőiéként S. L. Presseyt ism erik el, aki 1926ban olyan mechanikus vizsgáztatógépet szerkesztett, amely csak a helyes válasz megtalálása után adja a következő kérdést. 

A társadalmi szükségletek akkor még nem igényelték a változást, igy gépe feledésbe merült. A 60-as években azután sok olyan elektrom os feleltető gépet forgalm aztak, melyek sem m ivel nem nyújtottak többet Pressey gépénél. 

Skinner a pavlovi feltételes reflex egyszerű inger-válasz kapcsolatát, a klasszikus kondicionálást fejlesztette tovább operatív (vagy instrum entális) kondicionálássá. Skinner szerint a helyesen beállított megerősítésekkel kell elérni a magatartás pozitív irányú befolyásolását. A tanulás tehát az erősítő mechanizmusok tudatos létrehozása, a tanulói magatartás és e magatartás következményei közötti kapcsolatok által jön létre. A skinneri lineáris program ok pszichológiai alapelvei: 

1. A tanulásnak állandó aktivitásra kell épülnie. 

2. A tanulás sikerét szüntelenül ellenőrizni és m egerősíteni kell; ez tartja fenn a m otiválást. 

3. A feladatm egoldásokat apró logikai lépésekkel, a kérdések minél egyszerűbb fogalmazásával kell megközelíteni. 

A skinneri tanuláselm élet 1, és 2. alapelve önmagában ma is helyesnek fogadható el, de Skinnernél a m egerősítés a cselekvés sikerére vonatkozik, a gyors m egtanulást azonosítja a megértéssel. 

A skinneri lineáris program ban a tanuló egy-egy inform áció után kérdést kap, s ha válaszolt megkapja a m egerősítést, majd a következő inform ációt. Bármilyen válasz esetén tovább lehet haladni, de a kérdések megfogalmazása olyan, hogy csaknem mindig sikerül jól válaszolni. Az eredeti skinneri programoknál a kérdéseket rendszerint hiányzó szavak pótlása, vagy egyéb kiegészítést igénylő feladat jelenti. 

Skinner tanuláselm életét és programozási technikáját sokan bírálták. N. A. Crowder kiemelte a helytelen válaszok szerepét: a tanulásban, m int kom m unikációs folyam atban a tanulóhoz jutó visszajelentések ellenőrzik, szabályozzák a folyam atot, s ebben nélkülözhetetlen a helytelen válaszok szerepe [3]. 

A Crowder által m egalkotott elágazásos program kérdéseit feleletválasztásos form ában teszi fel. Jó válasz esetén lineáris programhoz hasonlóan haladhat tovább a tanuló. 

7

---

<!-- page:10 -->
Mi az oktatóprogram? 

Helytelen válasz után m agyarázatot kap hibájáról, majd újra kell válaszolnia. A program sémája: 

A hibás válaszok kiigazításának indokolása jobban eligazítja a tanulót, m int a skinneri m erev sor. A helyes válasz felism erése azonban nem követel valóban önálló, produktív értelm i tevékenységet, és tekintetbe kell venni a véletlen eltalálások lehetőségét is. 

Az oktatóprogram ok két fő típusát sokan fejlesztették tovább. A lineáris program okba a jobb tanulók számára beiktattak olyan lépéseket, melyeket átugorhatnak, illetve a program főágába nem tartozó kiegészítéseket: 

Az elágazásos program típus lényegesen nagyobb fejlesztési lehetőséget rejt magában: a ma használatos szám ítógépes oktatóprogram ok is innen vezethetők le. A visszautaló (backward branching) program hibás feleletválasztás esetén visszaküldi a tanulót egy 

8

---

<!-- page:11 -->
Mi az oktatóprogram? 

korábbi inform ációhoz: 

Az előrehaladó m ódszernél (forward branching) hibás válasz esetén mellékágra ju t a tanuló, ahol apró lépésekben, több magyarázattal, de továbbra is előre halad: 

Az ugró előrehaladásos (skipbranching), vagy sheffieldi módszer az adott lehetőségek engedte maximális adaptivitást igyekszik m egvalósítani. A tanuló önállóan szerkesztett válaszát összehasonlítja a program által megadottal, s ha jól válaszolt, tovább halad a főágon. Rossz válasz esetén mellékágra tér át, ahol kisebb lépésekben kapja a tananyagot. Az itt elhelyezett kritérium -kérdés dönti el a főágra való visszatérés lehetőségét. 

9

---

<!-- page:12 -->
Mi az oktatóprogram? 

A program típus blokksémája: 

A nyo m ta tott szövegként elkészíthető oktatóprogram ok fejlődése itt m egállt, a nagyobb adaptivitás eléréséhez már gépekre volt szükség. 

A tanulói munka nyom onkövethetősége felé te tt lépést egy a szerző által kidolgozott program típus, am elyet a kémiaoktatás több szintjén kipróbáltak [4,5,6], Az elágazásos program típussal szemben az alábbi követelm ényeket fogalm aztuk meg: 

- biztosítson önálló feleletalkotási lehetőséget, 

- minden lépés után biztosítson önellenőrzési lehetőséget, 

- regisztrálja a téves válaszokat és a segítség igénybevételét, 

- válaszadás előtt a tanuló ne láthassa a válaszokat elbíráló m agyarázatokat és a kisegítő inform ációkat. 

A vázolt követelm ényeket biztosító technikai megoldás lényegében a program, két részre bontásával oldható meg: az egyik rész tartalmazza egyszerű nyom tatott lapokon a közléseket, kérdéseket - a program fő ágának nagy részét. A másik rész, a "se gítő" a helyes és helytelen válaszok magyarázatait és a szükség esetén igénybe vehető kisegítő kérdéseket, magyarázatokat tartalmazza. A segítő teljes szövegét a sorszámok kivételével egy ráragasztott üres papírlap takarja, amely a sorszámok m ellett perforálva van. Miután a tanuló eldöntötte, hogy az alternatív lehetőségek közül m elyiket választja, illetőleg m ilyen segítséget kíván igénybe venni, ceruzaheggyel felszakítva a perforációt elolvashatja a szöveget. Önálló feleletalkotás esetén a letakart szöveg a válasz lénye ges jegyei alapján küldi tovább a m egfelelő lépéshez a tanulót. Az utólag összeszedett lapokból pontosan m egállapítható a tanuló program beli útja, és term észetesen értékelhető is. 

1 j 

10

---

<!-- page:13 -->
Mi az oktatóprogram? 

Egy ilyen program hálódiagrammja: 

Az eddig em líte tt program típusok közül néhány pontosan idézve olvasható az akkori magyar szakirodalomban - tanulmányozásuk segítheti a számítógépes oktatóprogram ok készítését is [4-15]. A két alapvető program típus - lineáris és elágazásos - közötti különbséget jól jellem zi az alábbi rajz, ahol a feladat: felmászni a fal tetejére: 

A program ozott oktatás gyors terjedése sok elektromechanikus oktatógép m egjelenését hozta magával [15,16], A több magyar oktatógép, illetve visszacsatoló berendezés közül talán a DIACORR BYO-02 egyéni oktatógép érdemel em lítést. Sajnos a gyakori m eghi

11

---

<!-- page:14 -->
Mi az oktatóprogram? 

básodások és a javíthatatlanná válás m iatt csak rövid ideig használhattuk ezeket a gépeket [6]. 

A nagyobb egyetemek, kutatóközpontok már a 60-as években rendelkeztek nagyszám ítógépekkel - kézenfekvő volt ezek bevonása a program ozott oktatás további fejlesztésébe. A szám ítógép képes volt a tanulót egész munkája alapján folyam atosan értékelve a sokirányba elágaztatott program m egfelelő nehézségű részeire vezetni, önállóan alkoto tt feleleteket is értékelni és hosszú program ot, sok adatot tárolni. A két legism ertebb ilyen rendszer a CAI és a PLATÓ [16,17], Mint a továbbiakban látni fogjuk, tulajdonképpen a mai m ikroszám ítógépek egy-egy tanulóra vonatkoztatva ugyanolyan eredm ényesen használhatók, m int az iskolák számára ma is elérhetetlenül drága nagyszám ítógépes rendszerek. 

A program ozott oktatás történetének első évtizedében egyértelműen a sikerekről olvashattunk a szakirodalomban, majd m egjelentek a problémák, ellenvetések. A 70-es években úgyszólván 'eltűnt' a program ozott oktatás és csak az 'utódairól' lehet már olvasni. 

A pszichológiai alapokat egyre többen vitatták, ugyanakkor nem lehetett letagadni a sikereket. Ez a látszólagos ellentm ondás arra utalt, hogy a sikerek gyökere talán nem az alapelvekben rejlik. Az érdeklődés a program készítő tevékenysége felé fordult, és kiderült, hogy eddig soha nem elemezték ilyen alaposan a m egtanítandó tananyagot, nem készítettek ilyen pontos e lő - és utótesztet, nem próbálták ki, m ódosították ennyiszer a tanítási szövegeket. Egyre több tapasztalat utalt arra, hogy a program ok összeállításánál alkalm azott elemző munka a hagyományos tankönyvek elkészítésében is hasznos [18], 

A szorosan vett program ozott oktatás története ezzel két évtized alatt lezárult, tapasztalatai és hatása azonban óriási jeletőségűek a pedagógia további története szem pontjából. A szám ítógépprogram okat váró kedves olvasók türelm ét kérve feltétlenül indokolt, hogy röviden áttekintsük azokat a területeket, melyek léte, illetve fejlődése jórészt a program ozott oktatásnak köszönhető. 

Az ókorban és a középkorban m egszokott volt az individualizált oktatás - term észetesen csak nagyon szűk réteg számára. A modern kor osztálytanításának fellazítására, az individualizálásra számos törekvést ism er a szakirodalom, elsősorban az amerikai kísérleteket: Dalton-Plan, W innetka-Plan. A program ozott oktatás megjelenése ezeknek a tö rekvéseknek újabb lehetőséget jelentett, de kifulladása nem érintette őket. A két legismertebb, széles körben alkalm azott amerikai project az IPI és a PLÁN. 

Az IPI (Individually Prescribed Instruction = egyénileg előirt oktatás) lényege a tantervi tém ák sok egységre bontása, s az egységekhez kidolgozott részletes követelm ényrendszer. Előteszt alapján jelöli ki a pedagógus az önállóan feldolgozandó tanulási egységeket, majd a záróteszt alapján a következőt, és így tovább. 

A PLÁN (Program fó r Learning in Accordance w ith Needs = igényeknek m egfelelő tanulás program ja) alapeleme a m integy kéthetes tanuláshoz szükséges tananyagot, feladatokat, teszteket tartalm azó modul, melynek feldolgozása során váltakozhat az egyéni és kiscsoportos foglalkozás, a tanári konzultáció. 

Pszichológiailag m egalapozott tananyagfeldolgozási módszer a strukturális kom m unikáció. Kidolgozói, az angol Hodgson és Bennett alapnak tekintik Bruner tanuláselm életét [19]. Céljuk a megértés struktúrájának átadása, ennek érdekében az individualizálást a tanulás ütem éről kiterjesztik a tanulási stratégia szabad megválasztására. Minden lépésben arra törekszenek, hogy a linearitás korlátáit kiküszöbölve a tanulók átlássák az egész tém a strukturális kom plexitását [17], 

12

---

<!-- page:15 -->
Mi az o kta tó p ro g ra m ? 

Hazai vonatkozásban három fő területen fedezhetjük fel elsősorban a program ozott oktatás utóhatásait : az oktatócsom agok, a munkatankönyvek és az iskolai szám ítógépprogram ok megjelenésében. 

Az oktatócsom agok tulajdonképpen taneszközegyüttest jelentenek, amelyek egy tananyagrész feldolgozását biztosítják többféle inform ációhordozó (munkalap, film , dia, fó lia, stb.) és javasolt feldolgozási menet, módszertani útm utató segítségével. Elég sok oktatócsom ag láto tt napvilágot a központi tám ogatások segítségével, de tapasztalatunk szerint a pedagógusok inkább egy-egy inform ációhordozó részegységüket használják csak a tanítási órákon. 

A munkatankönyvek gyorsan elterjedtek világszerte, hazánkban is több általános iskolai tankönyv készült ebben a formában. A 'hagyományos' program ozott oktatás egyes jellem zői leginkább itt fedezhetők fel. A munkatankönyvben egym ást váltják a hagyományos leiró részek, a lineárisan és elágazóan program ozott részek. így biztosítható a módszerek változatossága, az önálló tanulói munka és bizonyos m értékig az egyéni haladási ütem. Egy jól szerkesztett munkatankönyv logikai egységei: közlés - kérdés - m egerősítés. A tanuló önálló válasza után ügyesen rejtve m egtalálja a m egerősítést - vagy a tanár közösen ellenőrzi a válaszokat és adja a m egerősítést. Egy rövid idézet a 8. osztályos kémia munkatankönyvből [20]: 

Hasonlítsuk össze a képleteket! 

- _b2)_ Karikázd be a propán képletében azt a részt - atomcsoportot - amellyel nagyobb a molekula az etánmolekulánál! 

- _hy)_ Karikázd be a bután képletében azt a részt, amellyel nagyobb a molekula a propánmolekulánál! 

A telített, nyílt láncú szénhidrogének molekuláit növekvő szénatomszám szerint sorba állítva a molekulák egymástól azonos - CH2 - atomcsoporttal különböznek, sorozatot alkotnak. A sorozat tagjainak összefoglaló neve: paraffinok. A sorozat első négy tagja: a metán, az etán, a propán és a hután. 

- _b4)_ Számítsd ki, hány g egy mól etán, egy mól propán, illetve egy mól bután! 

Tanulmányozd az alábbi grafikont! A nem elágazó láncú paralfinok olvadás- és forráspontját ábrázolja a szénatomszám növekedésének függvényében. 

_bs)_ Milyen szabályszerűségei látsz a grafikonon? 

- _h(l)_ Állapítsd mega grafikonról, hogy szobahőmérsékleten melyik szénalomszámú paralfinok a légnemück:...................................................... 

   - cseppfolyósak: ................................................ szilárdak: ........................................................ 

**A paraffinok** tulajdonságai a szénatomszám növekedésével együtt változnak: nő a sűrűségük, az olvadáspontjuk, a forráspontjuk. A sorozat első négy tagja szobahőmérsékleten _gáz,_ további tizenkét tagja _cseppfolyós,_ a többi _szilárd_ halmazállapotú. 

13

---

<!-- page:16 -->
###### Mi az oktatóprogram? 

Természetesen sok buktatója van a munkatankönyveknek - de minden más önálló munkára alapozott módszernek is. A magyar iskolákban a legélesebb ilyen gond a rossz olvasási készség és a nem elégséges motiváció, nyersebben: a gyerekek nem akarnak tanulni és nem tudnak értelmesen, összefüggően olvasni. Általános tapasztalat szerint egyre kevesebbet tanulnak otthon a gyerekek, tehát a mai magyar iskolának a tanórai elsajátításra kell koncentrálnia - ebben nyújthatnak többet a munkatankönyvek. Az oktatási célú szám ítógépprogram okban felfedezhetjük a program ozott oktatás szinte minden előrem utató jegyét : tananyag kis lépésekre bontása, egyéni ütem, önálló feleletalkotás, megerősítések, egyéni haladási ütem, stb. Ezekhez hozzájárultak az eddigiekben vázolt tapasztalatok, és természetesen a sokat tudó, de olcsó m ikroszám ítógépek elterjedése. A következő fejezetben ezen új lehetőségeket elemezzük. 

14

---

<!-- page:17 -->
Mit adhat a számítógép az oktatásnak 

###### 2. Mit adhat a mikroszámítógép az oktatásnak? 

Az előző fejezetben láttunk példát a pedagógiában jellegzetes túlzásra: a program ozott oktatás m indent helyettesítő felfogására, majd eltemetésére. Hogy a m ikroszám ítógépeket ne érje ez a sors, arra két biztató tényezőt találhatunk: 

- az oktatáson kívül még igen sok területen terjednek e gépek, 

- a pedagógia tudom ánya és gyakorlata okult a program ozott oktatás történetéből. 

A bajokat m egelőzendő törekedni kell a mikroszámítógépnek, m int sokoldalú oktatási eszköznek a pedagógiai technológia átfogó értelmezésébe való beillesztésére. Feltétlenül káros az a próbálkozás, amely mindenáron bizonyítani akarja a számítógépekkel tá m ogatott oktatás nagyobb hatékonyságát az egyéb tényezők figyelm en kívül hagyásával. Sajnos a magyar oktatásügyben mindig is jellemző volt egy-egy - egyébként fontos - tényező túlhangsúlyozása, ami rendszerint torzulásokhoz vezetett. Ezért már a fejezet címében is szeretnénk hangsúlyozni, hogy a m ikroszám ítógép a tanításhoz hozzáadhat valamit, de nem helyettesíti, nem pótolja a többi módszert. 

Ebben a fejezetben áttekintjük azokat a tulajdonságokat, lehetőségeket, m elyeket kizárólag a m ikroszám ítógép biztosíthat az oktatásban, illetve azokat, melyekben többet nyújthat más eszközöknél, módszereknél. 

Az **interaktivitás** a BASIC program nyelv egyik - a tanítás számára - talán legfontosabb tulajdonsága. Annyit jelent, hogy a gép kezelője (=tanuló) a program futása közben beavatkozhat, válaszokkal, adatokkal befolyásolhatja a program futását, vagyis állandó párbeszédben áll a géppel. Valamilyen term észeti jelenséget szimuláló program nál pedig a szám ítógép kizárólagos adottsága a bemenő adatok, feltételek tetszőleges választása, m egváltoztatása révén a jelenség más és más lefolyásának bemutatása. Az interaktivitás körébe tartozik a tetszőleges beszédstílus alkalmazása. Egy párbeszédrészlet a fentiek illusztrálására: 

- "- Szeretettel üdvözöllek Kedves barátom, kérlek, írd le a nevedet ! 

- Balogh István 

- Nagyon örülök Pista, hogy éppen Veled kezdhetem a munkát. A víz párolgásának folyam atát fogod látni. Kérlek, írd be, hány Celsius fokos vizet kívánsz párologtatni a 18 Celsius fokos szobában. 

- 80 . 

- Nagyszerűen választottál, látni fogod, hogy milyen gyorsan párolog az ilyen meleg víz." 

A tanulás kibernetikai m odellje az irányításnak két típusát különbözteti meg: - A vezérlés előre m eghatározott utasítások alapján történik, nem veszi figyelem be az irányított rendszer változásait. Ilyen a lineáris oktatóprogram is. - A szabályozás figyelem be veszi az irányított rendszer egyes jellem zőinek változásait, és ennek m egfelelően irányít (pl. hűtőszekrény, gázkonvektor hőmérsékletszabályozása). A szabályozás fontos eleme a visszacsatolás, amellyel az irányító rendszer inform ációt kap az irá nyított rendszer állapotáról. A jól kivitelezett elágazásos oktatóprogram (elsősorban oktatógéppel) korlátozott mértékben szabályozást tud m egvalósítani. A m ikroszám ítógép lényegesen magasabb fokra emeli a szabályozás lehetőségét, a program készítőn múlik, hány visszacsatoló param étert tud figyelem be venni a továbbhaladási irányok eldöntésekor. Egy azonban biztos : a pedagógus számára a gyerekek aktivitása, válaszai, mozdulatai, stb. olyan sokparaméteres visszacsatolást 

15

---

<!-- page:18 -->
M it adhat **a s z á m í t ó g é p a z** oktatásnak 

jelentenek, am elyet sem m ilyen szám ítógépprogram nem képes utánozni. Az is igaz viszont, hogy a szám ítógép nem fárad el, nem lesz ideges, túlterhelt... 

Az adaptivitás - alkalmazkodó készség - a számítógépen m egvalósított elágazásos oktatóprogram ok egyik nagy előnye. Sok param étert figyelem be vehet a program a soron következő feladatok, kérdések kiválasztásánál, a továbbhaladási irány eldöntésénél. Megfelelően szerkesztett program jól tud differenciálni: a legjobbak néhány lépéssel eljuthatnak a megoldásig, míg a gyengébbek részére akár több száz lépést is biztosit ugyanaz a program. Az adaptivitás olyan látszólag kevéssé fontos kérdésekre is kiterjedhet, m int a tanuló által választható betűméret, képernyőszín, ábrázolási mód, hangeffektus, stb. 

A tanulók feleleteinek értékelése a program ozott oktatás különböző adathordozókon történő m egvalósításainál egyaránt problem atikus volt. A szám ítógép lehetőséget ad feleltválasztás esetén korlátlan számú alternatívára - bár egy ésszerű mértéken túlm enni nem érdemes. Az önálló feleltalkotás lehetőségében m inőségi ugrást jelent a szám ítógép : számadatokat, képleteket, szavakat, mondatokat, képes összehasonlítani a m em óriájában tá rolt sok variációval, sőt a válasz egyes elemeire vonatkozóan is elvégezheti az összehasonlítást. Természetes lehetőség többféle válaszra külön-külön m agyarázatot adni. A számadatok esetében változatos kerekítési, pontossági követelm ényt adhatunk meg. Az egyes kérdésekre adott válaszok pontértékeit, vagy egyéb jellem zőit tárolhatjuk és bárm ikor összesítve értékelhetjük a géppel dolgozó tanuló munkáját. Mivel a legegyszerűbb m ikroszám ítógép is sok adat tárolására képes, így a munka értékelése nagyon sokrétű lehet ( az itt vázolt lehetőségeket a későbbiekben részletes példákon tárgyajuk). 

A tanítás szem pontjából igen fontos jellem ző az egyes mikrogépek grafikai képessége. A grafikus m egjelenítési lehetőségek olyan pluszt adnak a mikroszámítógépeknek, amely más tanítási eszközzel nem érhető el. A képernyőn m ozgatott ábráknak sajnos a legjobb gépnél is vannak korlátái - ezért egyszerű m ozgást sokkal szebben m utathat egy anim ációs film . A számítógépes grafika előnyét az interaktivitásnál lényegében em lítettük. Elég a kedves olvasó által is biztosan ism ert kalandjátékokra (autóverseny, sport-,háborús játékok, stb.) utalni: a képernyőn látható mozgások sok param éterét a játékos befolyásolja a gép billentyűzetéről, vagy joystickkel (botkormány). A m ikrovilág, vagy a nagy sebességű folyam atok számos jelenségét lehet úgy modellezni, hogy a felhasználó dönti el a különböző paraméterek kezdőértékét, változásait. De egy történelm i csata is szim ulálható hasonlóan - s a gyerekek között akadhat olyan jó stratéga, aki szám ítógépe képernyőjén megnyeri a mohácsi csatát! 

Jelentős szerep juthat egyes programokban a színeknek.. Az egyes szám ítógépek ism ertetői szeretnek egymásra licitálni a színeket illetően ( C 16: 121 szín!), az igazság az, hogy csak igen kevés színt lehet igazán jól használni. A későbbiekben leírt "színek program ja" futtatásáról érdemes statisztikát készíteni: hány színkom bináció nyú jtott élvezhető látványt! E kritika különösen igaz az esetek többségében alkalm azott kom m ersz TV-készülékekre - viszont el kell ismernünk, hogy a drága színes m on itorokon sokkal jobb a színhatás. 

Tanítási célú program oknál általában elég, ha kellemes, m egnyugtató színekre törekszünk, esetleg a válaszok elbírálásánál a színnel nyom atékosítunk. Tartalm i jelentőségű kérdéssé léphet elő a szín egyes képletek, ábrák, rajzok részeinek kiemelésénél, a figyelem irányításánál, vagy rajz-m űvészettörténet órán használt színdinam ikai oktatóprogram ban. 

**16**

---

<!-- page:19 -->
M it adhat a szám itó gé p az okta tá snak 

A legelterjedtebb m ikroszám ítógépek mindegyike tud hangot előállítani, ném elyikük teljes értékű szintetizátorként is alkalmazható. Mire használjuk a gépek kitűnő zenei adottságait, am ikor nem az ének-zene oktatásához készítünk programot? Lehet dicsérő, vagy elm arasztaló hatású kis dallamokat bejátszani; valamilyen ism ert zenével jutalmazni; a tartalom hoz kapcsolódó zörejeket, hangeffektusokat alkalmazni, stb. Egy a lényeg: ne terelje el a figyelm et, valamilyen módon a program didaktikai célját szolgálja. 

Cddig azt vizsgáltuk, m it adhat a kikroszám ítógép a tanításnak. A fejezet befejezéseképpen térjünk át arra, hogy m it nem adhat? 

Egy program lehet tökéletes program mivoltában: precíz, türelm es, igazságos, szép, stb. Egy nem lehet: emberi. A pedagógust segítheti, de nem pótolhatja. A tanítási módszereket váltogatni kell, m ert unalmassá válnak, megszűnik a m otiváció. Minden módszert gyakran kell felváltson a pedagógus élő szava. A szám ítógépek jelenlegi erős motiváló hatása csak a m érsékelt és célzott "adagolással" tartható fenn. Nincs arra remény, hogy minden tanulónak külön gépe legyen az osztályterem ben, ezért nem is érdemes teljes tanítási egységeket programban feldolgozni (bár néhány iskola egy termében ez elérhető, illetve az lesz). 

Hogy m it célszerű programban feldolgozni, milyen célra és hogyan - ezzel foglalkozunk a íovábbi fejezetekben. 

17

---

<!-- page:20 -->
Mire használjuk a számítógépet az iskolában 

###### 3. Mire használhatjuk a mikroszámítógépet az iskolában? 

A cím beli kérdés megválaszolásához át kell tekintenünk az iskolai tanítás-tanulás részleteit, vagyis az oktatási folyam at szerkezetét. A különböző didaktika-könyvek több kérdésben eltérően tagolják e folyam atot, de az alábbi négy alapvető m ozzanat nem lehet vitás: 

- ism eretszerzés 

- ism eretek alkalmazása 

- rendszerezés, rögzítés 

- ellenőrzés 

Az iskolai oktatás döntő részét az ismeretszerzés és alkalmazás teszi ki, tantárgyanként eltérő arányban: matematikában, magyar nyelvtanban jelentősebb az a lka lm a zá s, míg történelem ben jóval nagyobb az ismeretszerzés aránya. Természetesen az alkalmazásba bele is érthetünk bizonyos rendszerezést, rögzítést, ellenőrzést, ezért érthető az a felfogás, mely szerint a tanítási-tanulási folyam at az ismeretszerzés és alkalmazás ciklikus váltakozása. 

Az ism eretszerzés meglehetősen összetett folyam at, a didaktika _a z_ oktatási folyamai: kom plex fázisaként több részmozzanatát tárgyalja: 

- a tanulás pszichikai feltételeit biztosító m otiváció 

- az új ism eretek tényanyagának nyújtása 

- a tényanyag elemzése 

- absztrakciók m egértése, megfogalmazása 

- elsődleges rendszerezés és rögzítés 

- visszacsatolások, _a z_ ellenőrzés bizonyos indirekt form ái 

Hol lehet, és hol érdemes a m ikroszám ítógép alkalmazásával próbálkozni az ism e retszerzés egyes mozzanataiban? A m otivációban biztosan segít, de ez elválaszthatatlan a további mozzanatoktól. M otiválhat a következő tanári bejelentés: "Most egy szemmel nem látható jelenség szám ítógépes szim ulációját fogjuk látni, a körülm ényeket Ti választhatjátok meg." Az ismeretszerzés folyamatában a szim ulációt tartjuk a m ikroszám ítógép elsődleges alkalmazási területének, ezért indokolt kissé részletesebben foglalkozni vele. 

A szim uláció kifejezés magyarul utánzást jelent. A szimuláció, m int kutatási, vizsgálati m ódszer egy valóságos rendszer elemeinek _és a z_ azok közötti viszonyoknak egy helyettesítő rendszerre való leképezését, és a helyettesítő rendszer segítségével való tanulm ányozását jelenti. Vajon szimulációnak tekinthetjük-e egy szobor m egalkotását, hiszen az is m egfelel az előbbi definíciónak? Amennyiben a szobor például anatóm iai tanulmányok részére készült, akkor jogosan merülhet fel a kérdés - de mint képzőm űvészeti alkotás, nem a jelenség vizsgálata, tanulmányozása céljából készült. Általánosan elfogadott az a meghatározás is, amely csak dinamikus rendszerek leképezését tekinti szimulációnak, így a szobrok vonatkozásában csak a mobil szobrok jöhetnek szóba - a képzőm űvészet azonban nem a szigorúan precíz tükrözésre törekszik: ezért művészet! 

A m odell a valóság bizonyos szem pontok szerint leegyszerűsített mása, egy tudom ányos elm élet speciális megjelenési formája (pl. atommodellek). A modell szerkezeti pontosságra törekszik, a szimuláció viszont magában foglalja az eredeti rendszerben lejátszódó folyam atoknak a tükrözését is, melyek többször m egism ételhetők, lejátszha- 

18

---

<!-- page:21 -->
**M ire h a s z n á lju k a s z á m í t ó g é p e t a z is k o lá b a n** 

tók. Ha tehát számitógépünkkel a képernyőre rajzoltatjuk egy molekula, vagy kristály szerkezetét - ez csak modell. Szimuláció akkor lesz belőle, ha a molekula létrejöttét, vagy a kristály feloldódását mutatja be, megism ételhetően. 

A szám ítógépes szim uláció az utóbbi évtizedek egyik legjelentősebb új tudom ányos módszere. Igaz ez az oktatásra is: az olcsó, minden iskolában m egtalálható m ikroszám ítógépekkel olyan szim ulációkat lehet megvalósítani, melyek új perspektívát nyitnak az ism eretszerzés számára. 

Az ism eretközlés fázisában a számítógépes szimuláció lehetővé teszi más módon be nem m utatható jelenségek tanulmányozását. Ilyen terület a m ikrovilág történései: elemi részecskék, atomok, molekulák mozgásai; oldódás, halmazállapotváltozások, stb. Ezekben a szimulációkban más m ódon nem biztosítható többletet jelent a különböző paraméterek, körülm ények felhasználó általi megválasztása. Egy jelenség szim ulációját változó feltételek között látva komplex, a realitásokat tükröző ism ereteket nyújthatunk - egyszerűen és gyorsan. A közgazdasági képzésben elterjedt gazdasági, vállalati szim ulációs program ok egy bonyolult, sokparaméteres valódi környezetet szimulálva pillanatok alatt meg tudják m utatni egy konkrét döntés következm ényeit - szám ítógép nélkül hosszas számolást, elemzést igényelne ugyanez. 

Nem m indent érdemes azonban számítógéppel szimulálni. A konkrét probléma elem zésével kell eldönteni, vajon nyújt-e olyan többletet, amely megéri a program elkészítését. Ismeretes olyan kémiai program, melyben két klóratom (vegyjel+külső elektronok pontokkal jelölve) közelít egymás felé, majd megállnak egymás m ellett, mutatva ezzel a klórm olekula létrejöttét: 

Ugyanezt a folyam atot be lehet m utatni mágneses táblán modellekkel - sem m ivel nem nyújt többet a számítógépen a fenti megoldás. A m otiváció term észetesen erősebb lehet, de érdem es-e "verébre ágyúval lőni"? Ha ügyes grafikával az atomok, elektronok állandó mozgását is szimuláljuk, akkor már lehet, hogy megéri. 

M ódszertani szem pontból a szim uláció kétféleképpen szolgálhatja a tényanyagnyújtást. Am ikor a szim uláció alapját képező jelenség ism ert a tanulók előtt, akkor a feltételek változtatásával a rendszer viselkedését lehet alapos vizsgálat tárgyává tenni, ezáltal m élyebb ismeretekhez jutni, törvényszerűségeket megállapítani - ez a deduktív m egism erési mód a jelenségek analízisét teszi lehetővé. Az induktív, felfedező m ódszer "új" jelenségek megismerését, összefüggések feltárását biztosítja, a tanulót bevonva a kutatásba, felfedezésbe. 

A szám ítógépes szim uláció tanításbeli alkalmazására sok lehetőséget találhatunk. Csupán kedvcsinálásként említünk néhány kézenfekvő területet: 

- m atematika: véletlen események, valószínűségszámítás, függvények, szim m etria 

- fizika: mozgások, mikrojelenségek, elektromosság, áramlások, statisztikus mechanika 

- földrajz: csillagászat, tájékozódás, áramlatok, hegységek keletkezése, térképészet 

- biológia: genetika, populációdinamika, evolúció, életfolyam atok, sejt, szervek m űködése 

- kémia: kötések létrejötte, kinetikus gázmodell, oldódás, elektrokémia, technológiai fo lyam atok 

- technika: anyagtulajdonságok, megmunkálási folyamatok, robotm űködés 

19

---

<!-- page:22 -->
M ire **h a s z n á l j u k a** szá m ító g é p e t az iskolában 

- környezetism eret: term észeti folyam atok, fűtési rendszerek, közlekedés, környezetünk rendezése 

- történelem : híres csaták, "mi lett volna ha..." játékok 

- irodalom : drám a-rendezés 

- rajz-m űvészettörténet: színdinamika, perspektíva, fényhatások 

- ének-zene: hangszer-szim ulációk, zeneszerzés 

- testnevelés: sportjátékok, taktika, játszmaelemzés 

- idegen nyelvek: m ondatszerkezetek variációi 

- anyanyelv: hibaszim ulációk, elemzések(helyesírás) 

Az oktatási folyam at másik nagy komplex fázisa az ism eretek alkalmazása. Minden új ism eret m egértése a korábbi tudáson, tapasztalaton alapul, vagyis minden új ism eret elsajátítása egyúttal a m egelőző ism eretek alkalmazása is. Az utóbbi években a társadalom igénye az alkalmazás súlyát kívánja növelni: sürgetik a közoktatást, hogy inkább kevesebb, de jobban elsajátított tananyagot tanítson, növelje a gyakorlásra fo rd íto tt időt az ism eretközlés rovására. 

Az alkalmazás fogalm át többféleképpen értelmezik. Alapvető különbség látszik a készségfejlesztést szolgáló állandó gyakorlás és az alkotó alkalmazás között, pedig az utóbbi lehetőségét a megelőző gyakorlás adja. Egy leegyszerűsítő példa: hogy valaki jó regényt írjon, először gyakorolnia kellett a helyesírást, a fogalmazást. A tevékenység célját illetően azonban nagy a különbség: a gyakorlással - azaz reproduktív alkalmazással - egy m egtanult ism eretet mélyítünk, készséget fejlesztünk, míg az alkotó - produktív - alkalmazással újat akarunk létrehozni. Az alkalmazás e két form ája nem választható szét mereven: matematikában, vagy magyar nyelvtanban m egszokott, hogy e g y-eg y szabály gyakorlása során elvileg hasonló, de valam iben új feladatot kell m egoldani, s ez tulajdonképpen új ismerethez, a megoldás koncepciójának kialakításához vezethet. 

Az alkalmazás didaktikai mozzanata az, amelyben minden tantárgynak sok lehetősége van a m ikroszám ítógépek felhasználására. Gyakorlóórán néhány szám ítógéppel differenciált csoportfoglalkozást lehet m egvalósítani; a megfelelő program biztosítja a differenciálást. A szám ítógép türelm e végtelen, ezért különösen alkalmas a kissé m onoton gyakoroltatásra (drill and praktice): idegen szavak, évszámok, földrajzi nevek, kémiai képletek, biológiai rendszertan, helyesírás, zenei hangközök, stb. Van rá példa, hogy szünetekben a folyosón lévő gépeken ilyen programokkal gyakorolhatnak a gyerekek [21], Fizika, kémia, biológia, technika tárgyakban a m ikroszám ítógépet laboratórium i eszközként is használhatjuk. Alkalmazhatjuk egy már ism ert jelenség olyan szim ulációjára, m ellyel a tanulók méréseket végezhetnek: mozgások, elektrom os mérések, anyagcsere, reakciósebesség vizsgálata, robotm űködés, stb. 

Az oktatási folyam at lényeges mozzanata a rendszerezés és rögzítés. A m ikroszám ítógépek alkalmazása szem pontjából a rögzítés területén van nagyobb lehetőség, hiszen a rögzítés legjelentősebb eszköze az ism eretek gyakorlati alkalmazása. A rendszerezésbeli felhasználásról kevés a tapasztalat, pedig sokszor grafikus módszerek (táblázat, grafikon) segítik az ism étlő-rend szerező órán a pedagógust. Vannak jó tapasztalatok az ism étjés, rendszerezés individualizálásáról, illetve csoportm unkában végzéséről. Ezek arra mutatnak, hogy készíthetünk olyan szám ítógépprogram okat is melyek hatékonyak segítik az egyéni, vagy csoportos ism étlést, rendszerezést. 

Az ellenőrzés különböző változatai az oktatási folyam at egészében jelen vannak, de időközönként önálló didaktikai feladatként kell megjelenniük. A m ikroszám ítógépek alkalmazása magával hozza, hogy az ellenőrzés - és önellenőrzés - sokkal jobban átszőhesse akár az új ism eretek elsajátítását, akár a gyakorlást, vagy az ism étlést, 

20

---

<!-- page:23 -->
M ire használjuk a számítógépet az iskolában 

rendszerezést. Az első fejezetben láttuk, hogy egy oktatóprogram nak m indig jellem zője a kérdés és a válasz - legyen akár gyakorló, akár ismeretközlő. A jól szerkesztett szám ítógépprogram igen aprólékos és differenciált ellenőrzést, értékelést valósíthat meg, miközben a program mal dolgozó tanuló esetleg nem is gondol erre, hiszen ő gyakorol, vagy tanul. Éppen ezért kell fokozottan ügyelni a m inősítéssel kapcsolatos m egfogalmazásokra, hogy az támogassa a kedvező m otivációt. 

Az ellenőrzést, m int fő didaktikai feladatot m egvalósító szám ítógépprogram ok alkalmazásával kapcsolatban sokan fenntartásokat hangoztatnak. A gyerekek könnyen tévedhetnek a gép kezelésében - s ez nem számíthat szaktárgyi hibának. Jó program ezt a tévedési lehetőséget azonban minimumra csökkentheti. A módszer jelentős pozitívum a a tan uló -gép kapcsolat feszültségmentessége, a gép objektivitásába vetett bizalom. 

A felsőoktatásban gyakori a számítógépes vizsga, teszt - az eredmények hasznosnak m utatják a módszert. Az ilyen alkalmazhatóság azonban erősen életkorfüggő: minél fiatalabb diákokról van szó, annál többet jelent a tanár szerepe az ellenőrzésben - pozitív és negatív irányban is . 

Vannak forgalom ban olyan programok, melyek valamilyen ism eret tárgyalása után ellenőrzésre, önellenőrzésre, gyakorlásra is alkalmas feladatokat adnak, a program dem onstrációt szolgáló részéhez hasonló technikával. Egy matematikai példa a "Tengelyes tükrözés" című program ból [Novotrade]: a bevonalkázott képernyőn kirajzol egy alakzatot, s ezt kell a tanulónak tükröznie rajzoló és törlő funkciót ellátó gom bok segítségével. Egy kémiai példa: a "Hidratáció" című program ból [VORKER]; kémiai részecskéket mozgatva a kurzorm ozgató billentyűvel létre kell hozni m egadott kémiai szerkezeteket. Mindkét programban gombnyomással be lehet kérni a feladat m egoldását segítség, illetve önellenőrzés céljából. Véleményünk szerint az ilyen jellegű, főleg önellenőrzés a legcélszerűbb ellenőrzési funkciója egy programnak. 

Az oktatási folyam at egyes mozzanatainak megvalósítása nem csupán a tanítási órák feladata, sok óránkívüli tevékenységnek van jelentős lehetősége a szem élyiségfejlesztésben: szakkörök, házi feladatok, korrepetálás, kirándulás, üzemlátogatás, egyéni pályázatok kidolgozása, stb. 

A szakkörök célja a tantervi törzsanyagon túlm utató érdeklődés kielégítése, a képességfejlesztés. A term észettudom ányos tárgyak legfontosabb óránkívüli lehetősége a szakkör, m ert olyan kísérletek bemutatására, mérések elvégzésére van lehetőség, amelyek fontosak, érdekesek, de a tanítási óra időkeretébe nem férnek be. Mindebből érezhető, hogy az érdekesebb szimulációs programok, vagy szaktárgyi já té k- és versenyprogram ok szakkörön használhatók a legjobban: itt van idő az alaposabb kipróbálásra, megbeszélésre. Érdemes tehát szakkörön a tanítási órákon használt program okat is elővenni. 

Egyes tárgyakban (főleg matematika) a házi feladatoknak kiemelkedő jelentőségük van a tanultak gyakorlásában. Reális lehetőség ma már az otthoni számítógépekre is építeni: tízezres nagyságrendű a magántulajdonú gépek száma. Az iskola és a program készítők fontos feladata, hogy ezt a tanulás szempontjából "holt tőkét" mozgásba hozzák: ne csak játékprogram ok fussanak e sok gépen. A szülők szívesen meg is vásárolják a program kazettákat, ha az iskola felhívja rá figyelm üket. A tanulókat m otiválja a szám ítógép, otthon szívesebben ülnek a gép, m int a tankönyv mellé. 

Az iskolai tevékenységek sorában jelentős - és sajnos növekvő - szerepet játszik a korrepetálás. Itt különösen fontos az aprólékos magyarázat, többszöri ismétlés, türelem . E követelm ények m iatt a m ikroszám ítógépek iskolai alkalmazási területei között egyik 

**21**

---

<!-- page:24 -->
M ire használjuk a számitógépet az iskolában 

legfontosabb a korrepetálás. Néhány géppel ellátott tanterem ben, szertárban, egyéb helyiségben tanítás után akár szorosan vett tanári felügyelet nélkül is gyakorolhatnak a gyerekek. Az eredményes korrepetálás olyan program okat igényel, amelyek szorosan alkalmazkodnak a használt tankönyv szövegéhez, sokirányban elágazóak, minden tanulói választ azonnal korrigálnak, és a munkát részletesen értékelik. Az ilyen program ok készítése alapos elemző munkát igényel, m ert ki kell térnie minden elképzelhető tanulói tévedésre, azokat részletesen meg kell magyaráznia, biztosítania kell egyes lépések hiányt nem okozó átugrási lehetőségét. 

A felzárkóztatásnak nevezett kompenzáló tevékenység is eredményesen segíthető a korrepetálás céljára készült program okkal. Felzárkóztató tevékenységre a jobb tanulóknak is szükségük lehet betegség, vagy egyéb tanulm ányi elmaradások esetén. Itt különösen fontos a program ok többirányú elágaztatása, a jobb és gyengébb képességű tanulókhoz való alkalmazkodás céljából. 

A M űvelődési M inisztérium által kiadott szaktárgyi m ódszertani folyóiratok (....Tanítása) szinte m indegyike közölt már cikket a m ikroszám ítógépek saját tantárgybeli alkalm azásáról, legtöbbet talán a Fizika Tanítása. M ielőtt saját program ot tervezne valaki, célszerű e lapokból áttekinteni a rokon tantárgyak tapasztalatait. Ehhez kívánunk segítséget adni a könyv végén közölt ajánló bibliográfiával. 

Összegzésként elm ondható, hogy az oktatási folyam at minden mozzanatában, minden tantárgyban találhatunk olyan témát, amelyben lehetőség van a számítógépes tám ogatásra. E m egállapítás m egfordítása azonban túlzás: mindenképpen kerülendő a szám ítógép állandó alkalmazása, a téma elemzését m ellőző "minden áron való" program készítés és alkalmazás. 

22

---

<!-- page:25 -->
Készítsünk saját programot is! 

###### 4. Készítsünk saját programot is! 

Az iskolai oktatás története meggyőzően bizonyította, hogy a minden tanulónak ugyanazt és ugyanúgy tanító iskola eredményessége egyenlőtlen. Am ikor a különböző ta n u ló - rétegeknek eltérő követelm ényű iskolákat állítottak fel, ekkor sem lett egyenletesebb az eredmény, sőt ez a megoldás csökkentette a társadalom vertikális m obilitásának lehetőségét. 

Mai közoktatásunk lépéseket tesz az individualizálás felé: választható tankönyvek jelennek meg, a könyvekben élesen elkülönül a minimum, a törzsanyag és a kiegészítő anyag - mindez új lehetőségeket ad a pedagógus kezébe. Az iskolák között nagyok a különbségek tanulói anyagban, felszereltségben, kialakult szokásokban, szakos e llá to ttságban, stb. A pedagógusok is indivídumok, nem egyform ák - és nem is lehetnek azok - tanítási módszereik. Mindezek alátámasztják az egyéni, saját készítésű szám ítógépprogramok létjogosultságát és szükségességét. 

Magyarországon jó néhány cég (túl sok is) foglalkozik szoftverforgalm azással, iskolai program okat viszont alig néhány terjeszt (pl: Tudományszervezési és Inform atikai Intézet, Novotrade, VORKER). Ezek a készen vásárolható program ok sok jó tulajdonsággal rendelkeznek, de vannak hátrányaik is. 

A készen beszerezhető program ok legnagyobb előnye az, hogy csak meg kell venni és használni - ez nem kis dolog a pedagógusok mai elfoglaltsága m ellett. Az ilyen programok szerzői általában jól ism erik és maximálisan kihasználják az adott típusú szám í- tógép lehetőségeit, a fogyatékosságokat pedig igyekeznek sokféle program ozói fogással enyhíteni. A közforgalm ú program ok általában szaktárgyilag és program ozástechnikailag egzakt, ellenőrzött, lektorált, és szerzői jogi védelemben részesülő szellemi term ékek - ezért értelem szerűen tilos a másolásuk és továbbadásuk. Szerzőik a program ba védelmet is építenek be, ezért listázásuk és SAVÉ paranccsal való kim entésük nem lehetséges. "Profi" program ozók azonban gyakran megoldják ezt a feladatot is - így terjednek kézről kézre a játékprogram ok. 

Tartalmi szem pontból e program ok többnyire átfogják a téma egészét, minden részletre kiterjednek. Forgalomba hozásuk előtt rendszerint iskolákban kipróbálásra kerülnek, a tapasztalatok alapján m ódosítják szerzőik. 

A készen vásárolt program ok hátrányai között jelentkeznek olyan tényezők, m elyeket az előnyök között is em lítettünk: nagy témákat fognak át, ezért általában hosszúak, használatuk időigényes. E program ok célja, hogy m indenütt használhatók legyenek, ezért fejlesztésük során a "statisztikai átlaghoz" igyekeznek igazítani, így nem biztos, hogy a konkrét iskola tanulóihoz, a tanár egyéniségéhez, az iskola stílusához illeszkednek. Mivel e program ok védettek, a pedagógusnak nincs lehetősége a változtatásra, az igényei szerinti módosításra. Mindehhez hozzájárul egy sajnálatos technikai probléma: a számítógépekhez kapott kazettás magnók (Commodore) nagyon silány kivitelűek, gyakran elállítódnak, és igy már nem lehet beolvasni a kész programokat. 

Sok készen vásárolt program legnagyobb hibája, hogy nincs világos didaktikai célja, nincs mellékelve hozzá m ódszertani ajánlás, útm utató. Vannak olyan program ok, melyek egy tanítási egység teljes anyagát feldolgozzák -íg y alkalmasak lennének tanításra egy harminc géppel ellátott tanterem ben, kissé rövidítve m egfelelnének otthoni tanulásra, korrepetálásra. A pedagógusok jelentős része m ost találkozik először szám ítógéppel, az alkalmazás didaktikája nem kidolgozott, ezért felhasználásuk eredm ényessége igen 

23

---

<!-- page:26 -->
Készítsünk saját programot is! 

bizonytalan. Alapvető követelm ény egy oktató célú program mal szemben, hogy világos, egyértelm ű didaktikai célja legyen, s a felhasználó pontosan ismerje a program iró szándékait, javaslatait. 

A saját készítésű program sok em lített hátrányt kiküszöbölhet. Egy oktatóprogram ot m egírni BASIC nyelven nem ördöngösség, nem igényel sem m iféle program ozói előképzettséget. A gépek leírásában szereplő rövid BASIC-összefoglaló ism erete bőségesen elegendő program íráshoz. Természetesen egy program megírása jelentős időt igényel, és még a legegyszerűbb BASIC utasítások esetén is vannak buktatók, sok apró fogásra kell rájönni. E könyv további része ebben próbál segíteni, olyan ötleteket, m intákat adni a program ok egyes elemeihez, melyekkel az em lített buktatók elkerülhetők. Sokak kezdeti félelm ét már itt kell eloszlatni: egy BASIC nyelvű oktatóprogram m egírásához még a legalapvetőbb m atematikai ismeretekre sincs szükség - a könyv végigolvasása ezt fogja bizonyítani. 

A saját készítésű oktatóprogram egyéni stílusú, a m egszokott tanítási módszerekhez alkalmazkodó, bárm ikor változtatható, fejleszthető és az iskola, osztály szintjéhez illeszthető. Tapasztalataink szerint az ilyen program ok m indig rövidek, egy-egy konkrét célt szolgálnak. Technikai előny is m utatkozik: az elállítódott magnók a rajtuk felve tt program ot vissza tudják olvasni. 

A program készítő tevékenység hatással van a tanári személyiségre: az alkotói sikerélmény nagy m otiváló hatású. A program írást megelőző elemző tevékenység a tananyag m élyebb összefüggéseit tárhatja fel, hatással van a tanítás egyéb területeire, más m ódszereire - a program ozott oktatás tapasztalatai között már láttuk ezt a hatást. 

Saját program készítése hasznos a tanárnak és a diáknak, pozitív hatást gyakorol az oktatásra és a tanári személyiség fejlődésére egyaránt. 

24

---

<!-- page:27 -->
Hogyan fogjunk hozzá? 

###### 5. Hogyan fogjunk hozzá? 

Amikor egy program ot tervezünk, az alábbi kérdéseket tegyük fel először: M egéri-e ? Többet ad-e, hatékonyabb lehet-e más módszereknél ? Természetesen nem biztos, hogy ezekre a kérdésekre azonnal pontos választ lehet adni. A gondos elemzés, a lehetőségek és körülm ények felm érése azonban nagy valószínűséggel csökkenti a felesleges munka veszélyét. 

Egy kémiai program írását m egelőző rövid elemzés talán jól illusztrálja az előbbieket. A bírálás, vagy térfogatos elemzés egyszerű kémiai analitikai módszer, az általános iskolában is ta n íto tt sav-bázis reakciók alkalmazásaként fogható fel. Olyan program ot terveztünk, amely képernyőre rajzolja a bürettát és a poharat, s gom bnyom ással lehet a m érőoldatot a bürettából a pohárban lévő ism eretlen oldathoz adagolni, színátcsapás jelzi a reakció teljes végbemenését, a titrálás végpontját. Csaknem minden iskola szertárában van azonban legalább egy büretta, titrálni lehet a m indenütt meglévő n á trium - hidroxid-oldattal és sósavval. Ebből arra következtethetünk, hogy nem éri meg: helyesebb valóságban bem utatni órán a titrálást, nem igényel sok előkészületet. Felmerül viszont a tanulói kísérletezés, verseny lehetősége: a titrálás alapesete a tanulók számára egyszerű, érthető és veszélytelen. Több büretta azonban nem szokott lenni a szertárakban, de ha lenne is, a több ismeretlen oldat elkészítése olyan időigényes, hogy ezt kevés pedagógus tudná megoldani, legfeljebb szakkörön néhány tanuló számára. Úgy tűnik tehát, hogy versenylehetőséget biztosító titrálási program ot érdemes készíteni: mérje a titrálás pontosságát és gyorsaságát, véletlenszerűen adja az ism eretlen oldatokat. A kémia iránti csökkenő érdeklődés m iatt minden m otivációs lehetőséget ki kell használni, ezért is készítettük el a program ot. Az elemzésből körvonalazódik az alkalmazás legcélszerűbb módja: órán bem utatni a titrálást valóságos eszközökkel, majd a programmal szimulálva néhány tanulónak jutalom -versenyt biztosítani; órán kívüli keretben pedig más szaktárgyi versenyjátékkal kom binált bajnokságot rendezni egyének, csapatok, osztályok között. 

Ha az előzetes elemzés alapján a program elkészítése m ellett döntünk, akkor a program didaktikai célját kell pontosítani: az oktatási folyam at melyik mozzanatát, vagy m ozzanatait kívánjuk segíteni. A fő didaktikai cél alapján az alábbi csoportosítás lehetséges: 

- Új ism eret közlő program: taníthat egy konkrét tanítási egységet, vagy szim ulálhat egy tanítandó jelenséget, amivel a tényanyagnyújtást valósítja meg. 

- Alkalmazást szolgáló program: kérdések feladatok sorozatával gyakoroltathat, vagy laboratórium i kísérlet, mérés vezérlésével, szimulációjával szolgálja az ism eretek alkalmazását. 

- Rendszerezést, rögzítést szolgáló program: megfelelően cso p ortosíto tt feladatokkal, kérdésekkel, táblázatok, grafikonok készítésével, bem utatásával rendszerez, rögzít. 

- Ellenőrző program: fő didaktikai feladatnak ellenőrzést választani m eggondolandó (Id. 21. oldal). 

Eddigi m egfontolásaink alapján az iskolai mikroszámítógépeken m egvalósítható programokat célszerűnek látszik a fő didaktikai feladat és a program ozási stratégia, programszerkesztés módja szerint az alábbi csoportokba sorolni: 

1. Szimulációs program ok 

2. Egyéni tanulást, korrepetálást segítő és új ism eretet tanító programok. 

3. G yakoroltató programok. 

4. Műszeres méréseket, gépeket vezérlő programok 

25

---

<!-- page:28 -->
Hogyan fogjunk hozzá? 

A továbbiakban az első három csoportba sorolható program ok készítésével fog lalkozunk. A műszerek adatait feldolgozó, technikai eszközök működését vezérlő program ok speciális területet jelentenek, működtetésükhöz hardver kiegészítők (interface) szükségesek, m eghaladják e könyv lehetőségeit és szándékait. 

Szim ulációs program ot akkor célszerű tervezni, ha 

- a kérdéses jelenség valóságosan nem m utatható be (veszélyes, bonyolult, stb.),. 

- időben, vagy térben transzform álni kell, m ert túl lassú, vagy túl gyors le folyású, illetve túl nagy, vagy túl kis méretben játszódik le (csillagászat, m ikrovilág jelenségei), 

- a jelenség közvetlenül nem észlelhető absztrakció (történelm i, társadalmi fo lyamatok), 

- egy valóságosan is bem utatható jelenségnél a jobb m egfigyelés m iatt szükséges a paraméterek szabad változtatása, és ez iskolai körülm ények között nem m egoldható (term észettudom ányos kísérletek), 

- jelentősen növelheti a m otivációt. 

Szim ulációs program tervezésekor először a tanítási anyagot kell elemezni, pontosan m egállapítani, hogy a program mal milyen ismeret, fogalom, tulajdonság tanítását szeretnénk elősegíteni. Ismerni kell a pontos célt és követelm ényeket (tanterv). Hasznos lehet a tanítási tapasztalatok összegyűjtése: m it értettek meg legnehezebben a tanulók eddig. 

A szim ulálandó jelenséget elemezni kell szaktudományi szempontból. Modellalkotásnál el kell dönteni, mely szempont(ok) szerint kell pontosan tükröznie a valóságot m odellünknek, mely szem ponttól lehet eltekinteni az adott feladatnál. A szim uláció mindin dinamikus, tehát a (statikus) modellünkkel végzett, bem utatott folyam at a tulajdonképpeni szim uláció. Mindez talán bonyolultnak tűnik, de a m odellalkotás köztudottan a szaktudom ányok feladata. A tanítás számára készen állnak az elm életi (absztrakt, tud ományos) modellek, sőt általában a konkrét fizikai m odellek is, melyeket a tanításban alkalmazni szokás (növényi részek, gépek, kristályok, hegységek, stb. modelljei). A program készítőnek érdemes ezeket a kész m odelleket tanulm ányozni m ielőtt munkához lát. 

Az új ism eretet tanító és egyéni tanulást szolgáló, korrepetáló program ok szerkezete és funkciói sok mindenben hasonlítanak a hagyományos oktatóprogram okéhoz (Id. 2. fejezet), ezért felhasználhatjuk a kialakult programkészítési módszerek elemeit. 

Az oktatóprogram ok legtöbbje vagy empirikus, tapasztalati úton, vagy valamilyen pszichológiai tanuláselm élet alapján készült. A hatalmas kiterjedésű szakirodalom töb bnyire egyetért a program készítés fő feladataiban, eltérés a sorrendiségben és a hány súlyban tapasztalható. Az általánosan elfogadott lépések: 

- a m egtanítandó anyag elemzése 

- a tanulási cél kitűzése (célok hierarchiája) 

- a kindulási színvonal tisztázása 

- az eredmény mérésének kidolgozása 

- a program megtervezése, kidolgozása 

- kipróbálás, m ódosítás 

A m ikroszám ítógépes oktatóprogram ok készítésének első lépéséül a tanulási célok m egállapítása javasolható. Meg kell különböztetni egy téma általános - nem biztos, 

**26**

---

<!-- page:29 -->
Hogyan fogjunk hozzá? 

hogy m érhető célját. Ilyen lehet pl.: "e rő s íts e a történeti szemléletet", "fejlessze a fizika törvényeinek felism erését a mindennapi történésekben", stb. Ezeket a célokat szem előtt kell tartani a program készítés teljes folyamatában, de nem köthetjük őket egy-egy konkrét programrészhez. Minden témának m egállapíthatók konkrét (m érhető) részcéljai, ebben segítenek a tantervi követelmények, tanmenetek, tanári kézikönyvek. Ilyen részcél pl.: "Tudjanak egyenlő nevezőjű törteket összeadni, kivonni","ism erjék fel és nevezzék meg az összetett szavak szófaját". Érdemes e részcélokat még jobban lebontani - ami egyúttal már a tananyag elemzését, blokkokra bontását jelenti, pl: "tudják a szerves savak funkciós csoportjának nevét, képletét". E blokkok megfelelő rendszerbe állítása, a közi ük lévő kapcsolatok jelölése lényegében az oktatóprogram folyam atábráját adja. 

_/\_ célrendszer megállapítása m ellett a kiinduló helyzet tisztázása is szükséges: melyek azok a m eglévő ismeretek, amelyekre építhetünk a program során. Ezt egyrészt ismernünk kell elm életben (tanterv szerint), de érdemes gyakorlatilag is (teszt) felm érni, ez alapján lehet a programba beépíteni a hiányos előism eretek pótlását biztosító elágazási pontokat, kerülő utakat. 

Lineáris program ok készítésére fejlesztették ki az Amerikából elterjedt RULEG-módszert [22]. A tisztán lineáris program okat nem tartjuk követhetőknek, de a m ódszer elemei jól használhatók a szám ítógépes oktatóprogram ok előkészítésekor is. A részcélokat tükröző blokkok többnyire lineárisan helyezkednek el, a blokkokon belül kell m inél több elágazással biztosítani a az optim ális haladási irányt. A RULEG-módszerből kiindulva követhetjük az alábbi m űveletsort: 

1. Tanulási cél kitűzése. 

2. Az anyaghoz tartozó összes szabály meghatározása, fogalom jegyzék összeállítása, a fogalm ak lebontása elemi szabályokra, megállapításokra. 

3. Az elemi szabályok logikus sorrendbe állítása, a programszekvencia m egalkotása. 

4. A programszekvenciába rendezett szabályok sorrendjének felülvizsgálata és m ódosítása a közöttük lévő kapcsolatok alapján. 

5. Folyam at-diagram összeállítása a m ódosított szabálysor szerint: visszalépések, kerülő utak kijelölése. 

7. A szabálysor elemeinek program -m odulokká alakítása (Id. következő fejezet). 

A logikus szabálysor megállapítása, a módosítás gyakrah az illető tananyagrész átstrukturálását jelenti. Ezzel a módszerrel tehát program készítéstől függetlenül is hasznosítható elemzéseket végezhetünk egy-egy téma, tankönyvrészlet szerkezetén. A gyakoroltató program ok könyvünk szempontjából talán a legfontosabbak, m ert az iskolai gépállomány (néhány gép iskolánként) és az otthoni gépek esetleges alkalm azása leginkább az egyéni gyakorlást támogatja, és főleg mert e program ok készítése sokkal kevesebb program ozói ism eretet kíván, m int a - többnyire grafikus szim ulációs programoké. 

A gyakorlás lényege a m egértett, emlékezetben tá rolt ism eret céltudatos alkalmazása, felhasználása, aktualizálása. A gyakorlásban alapvető a reproduktív alkalmazás, ezzel érhetjük el a m egfelelő jártasságok, készségek kialakítását, amelyek alapjai a produktív, alkotó alkalmazásnak. A gyakorlás alapvető feltétele a tudatosság, tehát a gyakorolni kívánt ism eret tökéletes megértése. Sokszor a gyakorlás célja nem a tanult ism eretek alkalmazása, hanem az ism eretek jobb megértése, bevésése. 

A gyakoroltató program ok készítésének első lépése a pontos, m érhető cél kitűzése kell legyen: mely fogalmakat, ism eretet, m ódszert akarjuk gyakoroltatni, és m ilyen szintre 

27

---

<!-- page:30 -->
Hogyan fogjunk hozzá? 

kívánjuk eljuttatni a tanulókat a programmal. A m érhető cél kifejezést itt lehet szó szerint is érteni, pl. "30 másodperc alatt állapítsa meg az egyszerű m ondái alanyát és állítm ányát" (az idő m érését a program biztosíthatja). Ki kell gyűjteni m indazt a fogalmat, ism eretet, amelyekre építhetünk, de a gyakorló programnak bármely ism eret hiányát tudnia kell pótolni. A program elágaztatását a tanuló válasza, helyenként segítségkérése döntse el. 

A tananyag elem zését gyakoroltató program nál a lehetséges tévedések, hibák, az ezzel kapcsolatos tapasztalatok szem pontjából kell végezni, arra törekedve, hogy ne lehessen olyan tanulói tévedés, m elyre a program nem tud konkrét választ adni. 

A gyakorlotató program ok legjobban igénylik a "karbantartást", azaz a tapasztalatok alapján történő állandó továbbfejlesztést, m ódosítást. A legnagyobb tapasztalattal rendelkező pedagógus is kaphat programjában olyan tanulói választ, m elyre az elemzésnél nem gondolt. A program bővítése ilyen válaszvariánsokkal technikailag igen egyszerű a saját program nál - egy készen vett (védett) programnál viszont lehetetlen. 

Az iskolákban elterjedt m ikroszám ítógép-típusok között vannak olyan különbségek, melyek befolyásolhatják a tervezett program célszerűségét. Egy program -terv alapján ki lehet választani a legalkalmasabb géptípust - amennyiben van választékunk: 

- Képleteket, hatványokat, indexszámokat tartalm azó szöveges program ot célszerű PRIMO gépen kivitelezni. 

- Rajzokat, ábrákat (színeseket is) igénylő programokhoz jobb a Com m odore 16, plus/4 és TVC. 

- Mozgó figurákat (sprite) használó program ot Com m odore 64 gépen lehet könnyebben és jobban kivitelezni. 

- Speciális karaktereket (pl. gyökjel, görög betűk, stb.) igénylő program ot TVC gépen valósíthatunk meg könnyen. 

E m egállapítások elsősorban a BASIC nyelvű programozásra - kezdőkre - vonatkoznak. A gyakorlott program ozók gépi kódú programokkal, rutinokkal át tudják hidalni a gépek közötti különbségeket. Mint látni fogjuk a későbbiekben egyszerű BASIC program okkal is van lehetőség bárm elyik gépen megoldani feladatunkat, legfeljebb m inőségi különbségek lesznek a géptől függően. 

Összegezve az eddig leírtakat, elmondhatjuk, hogy nyugodtan használható az "elfelejtett, elásott" program ozott oktatás sok módszere, m ert a m ikroszám ítógép adta meg azt a technikai lehetőséget, ami valóra válthatja a húsz év előtti "divat" előrem utató elemeit, humanizálhatja a merevnek, mechanikusnak ta rto tt egykori program ozott oktatást. Bátran elővehetünk akkori oktatóprogram okat (irodalomjegyzék), tanulm ányozásuk segíteni fog a szám ítógépprogram ok tervezésében, a tém ák kiválasztásában. 

28

---

<!-- page:31 -->
Hogyan ép ítsük fel pro gra m unka t? 

###### 6. Hogyan építsük fel programunkat?
Ebben a fejezetben a tanító, gyakoroltató, korrepetáló program ok felépítését boncolgatjuk, e program ok ugyanis nagyon hasonló részekből állíthatók össze. A szim ulációs program ok rendszerint egyedi megoldásokat igényelnek, melyekben a grafikus képernyő program ozástechnikai problémái a döntőek - a további fejezetekben fogunk kitérni a szim ulációs programokra. 

Lényegében három alapm odulból felépíthetjük a legtöbb program ot: 

- Inform áció (közlés) 

- Kérdésfeltevés (kérdés-válasz) 

- Válaszelemzés 

Az inform ációs m odul megfogalmazása és kivitelezése jelenti a legkevesebb problém át. Minden közlendőt ezekbe a modulokba kell sűríteni, ezért különösen fontos a töm örítés, a világos, egyszerű fogalmazás. Nem szabad a képernyőt teljesen teleírni tördelés nélkül, m ert ez pszichikailag kedvezőtlen és nehezebben olvasható a gyerekek számára. Vannak olyan programok, amelyek lassan, betűnként, szavanként írják ki a szöveget - nem tartjuk jónak ezt a megoldást, m ert a gyorsabban olvasót (pl. a tanár) lassítja m unkájában. Egyszerűbb és célszerűbb a gép gyors alap kiíró m ódját használni, de m egfelelő időt adni a szöveg feldolgozására. Nem szerencsés az inform ációs m odulban m aximálni az elsajátításra szánható időt. Általános tapasztalatok szerint legjobb megoldás, ha a felhasználó bárm ikor gombnyomással jelezheti továbbhaladási szándékát. 

A képváltások gyakorisága nem jó a szemnek, ezért meg kell találni azt az optim um ot, am eddig teleírhatjuk a képernyőt. Sorkihagyás, vagy más tördelés nélkül 10 sornál tö b bet ne írjunk ki. A különböző funkciójú m odulokat nem kell feltétlenül képváltással elválasztani, egy inform ációs modul után következő kérdés term észetszerűleg lehet egy képen az inform ációval, illetve egy részével. A válasznak azonban a kérdéssel egy képen kell lennie, akár feleletválasztást, akár feleletalkotást igénylő a kérdés, ezért a válasz helyigénye döntő lehet. Mivel a képernyőn elhelyezhető karakterek száma véges (általában 24 sor, soronként 40 karakter), ezért szükség lehet a kérdés feltevésekor visszalapozási lehetőséget biztosítani a felhasználónak: gombnyomással újra kérhesse a már elolvasott szöveget. 

Az inform ációs modul kivitelezésében egy technikai nehézség lehet szám ottevő: a képletekben az alsó-, vagy felső index. A PRIMO gépeknek alapfunkciói között ez szerepel, a Com m odore, TVC és a legtöbb más gép esetében két megoldás szokásos: új karakterként definiálni alsó- és felsőindexeket (Id. következő fejezet), vagy a számokat másik sorba írni: 

A rossz válaszokat a program nak értékelnie kell szövegesen, rámutatva a hibára, azt megmagyarázva, esetleg visszairányítva egy korábbi inform ációhoz, vagy új kérdést fe ladva dönteni el a továbbhaladást. A programnak ez a része egy kisegítő inform ációs m odulként fogható fel, amelynek tartalm a a konkrét hibára vonatkozik. 

A kérdésfeltevésben egyaránt szükség van a pedagógiai tapasztalatra és a szám ítógép lehetőségeinek figyelem be vételére. A kérdésfeltevő modul nélkülözhetetlen része a válasz megadási módjának elmagyarázása. Alapvetően kétféle válaszadási mód lehetséges: feleletválasztásos és feleletalkotó. A feleletválasztásos módszernél a tanuló látja a lehetséges válaszokat és döntését gombnyomással jelzi. Ennél a megoldásnál m egkér- 

29

---

<!-- page:32 -->
H ogyan é p ítsü k fel program unkat? 

dőjelezhető a tényleges szellemi erőfeszítés, hiszen a felism erés szintje elegendő a válaszadáshoz. Szám itógépes oktatóprogram ban sokkal kevésbé indokolható a feleletválasztásos technika, m int az írásos program ozott anyagokban, egyszerű oktatógépeknél. Alkalmazását ezért m inim álisra kell szorítani. 

A feleltalkotást igénylő kérdések használják ki igazán a szám ítógép adottságait. Teljesen szabadon, kötetlenül fogalm azott, "m esélő" válaszok értékelése azonban csak bonyolult szövegelem ző program okkal lehetséges, ezért jelentősen korlátoznunk kell a íeleletalkotás szabadságát. A legegyszerűbb, de jól használható megoldás, am ikor válaszként néhány szavas nevet, kifejezést, adatot, verssort kérünk. A program nak tartalm aznia kell az összes elképzelhető választ, s az ezekkel való összehasonlítás alapján a gép pillanat alatt képes értékelni. A szaktárgyi tapasztalat és a program ozói türelem dönti el a figyelem be vett válaszlegetőségek számát - a kipróbálások itt eredm ényezhetnek leginkább változtatásokat. A gyerekek fantáziája azonban végtelen, ezért m indig készen kell állnia a program nak a számára érthetetlen válaszra. Bizonyos korlátozott lehetőség van egyszerű BASIC-program ban is arra, hogy a válasz egyes részeit külön is megvizsgálva ne csak a teljes válasz összehasonlításával értékelhessen a program. 

A kérdésfeltevő modul nélkülözhetetlen része a m egkívánt válasz form ai jegyeinek tö kéletesen egyértelm ű és világos közlése. Ki kell térni a következőkre: kisbetű, nagybetű, írásjelek, kötőszók, számok, indexek, kitevők, mértékegységek, javítási lehetőség, válaszírás befejezésének jelzése. Kiemelten kell hangsúlyozni több alkalommal is - amíg nem autom atizálódik - a magyar ékezetes betűk használatának módját. A lehetséges hibás válaszok program beli felsorolásánál sem szabad elfeledkezni az ékezetek esetleges hiá— nyáról. Az egyszerűbb feleletválasztásos kérdések esetén is jelezni kell, hogy a lenyom ott betűt, vagy szám ot lehet-e javítani és kell—e utána RETURN-gombot nyomni. 

Vannak olyan kérdések, melyekre _a_ választ semmiképp nem tudjuk olyan form ában m egtervezni, hogy a tanuló önállóan írhassa be a gépbe. Ekkor a feleletválasztásos m ódszert kell alkalmazni, de "enyhíthetjük" a következő módon: a válasz írásbeli m egadására utasítjuk a tanulót, azzal, hogy elkészülte után nyom jon meg egy gom bot, s csak ekkor látja meg az alternatívákat, melyekből ki kell válassza az általa leírtat. Az inform ációs m odullal ellentétben a kérdésfeltevésnél elképzelhetőnek tartjuk a felhasználható idő megadását, ekkor azonban állandóan ki kell jelezni láthatóan az idő múlását. Pszichikailag semmiképpen nem jó hatású, m ert feszültséget kelthet, ezért inkább csak verseny jellegű feladatoknál alkalmazzuk. Az viszont javasolható, hogy egy-egy pro gramrész, illetve az egész program futása közben eltelt időt közöljük a tanulóval, és beszám ítsuk munkája értékelésébe. 

A válaszelemző modul kivitelezése általában több gondot okoz az előbbieknél, feladatai: a tanulói válasz felismerése, azonosítása, hibapontok regisztrálása és a program elágaztatása. E m odulnak kell tartalm aznia az előbbiekben már em lített összes elképzelhető válaszlehetőséget és ezek következm ényeit (pontozás, továbbirányítás). A hibaregisztrálásra nagyon jó lehetőséget ad, hogy a m ikrogépek sok változóval tudnak dolgozni, így gyakorlatilag egy program során elkövetett összes hibát nyilvántarthatjuk és felhasználhatjuk az értékelésben, vagy az elágaztatásoknál. A program m al való munka után e hibapontok alapján különböző szöveges értékelést kaphat a tanuló; a pedagógus pedig részletes tapasztalatokhoz jut. 

A m odulok összekapcsolása m egtörténhet lineárisan, vagy elágazóan. A lineáris programnál az inform áció - kérdésfeltevés - válaszelemzés - (kisegítő inform áció) sorrend ism étlődik folyam atosan, ahol a kisegítő inform áció tartalmazza a rossz válasz korrigálását. Lineárisak lehetnek leggyakrabban a versenyt, feleltetést m egvalósító, vagy a ta nári dem onstrációt szolgáló (többnyire szimulációs) programok. Ilyen egyszerű lineáris program pl. egy idegen nyelv tanításában gyakorlásra használt szókikérdező program. Egy m agyar szó kiírása után a tanulónak be kell írni a szó idegen nyelvű m egfelelőjét (vagy fordítva), a program értékeli a választ, majd adja az újabb kérdést (lista a későb- 

30

---

<!-- page:33 -->
Hogyan ép ítsük fel pro gra m unka t? 

biekben). Bonyolultabb verseny-játék program ok is gyakran lineárisak, pl. az előzőekben elem ezett kémiai titrálási program. Sémája: 

Inform áció - > feladatleírás - > 1 .játék - > 2.játék - > 3-játék - > értékelés 

M inim ális elágazási lehetőséget az ilyen programnak is kell tartalmaznia, pl. a fela da t- leírás után érdemes megkérdezni, hogy indulhat-e a játék, vagy újra kéri a leírást, inform ációt. 

A tanító, gyakoroltató, korrepetáló programok esetében a m odulokat elágazásos programmá jobb összefűzni. Helyes tanulói válaszadás esetén lineáris program hoz hasonlóan a következő inform ációt kapja a tanuló. Hibás válasz esetén a válasz tartalm a dönti el a továbbhaladás útját, amelyre több lehetőség is van a válasz m inősítése után: 

- újra a kérdést feladni 

- a kérdést m egelőző inform ációt adni újra, 

- a program korábbi részére visszalépni, 

- kisegítő inform áció után továbbhaladni, 

- kisegítő inform áció utáni újabb kérdéssel eldönteni a mellékágon haladást, vagy főágon továbbhaladást. 

Pedagógiailag helyes az a módszer, amikor segítségkérési lehetőséget biztosítunk válaszadás előtt. Ekkor a kérdés m ellett ki kell írni: "Ha ........ ismeretben nem vagy biztos, írd le: segítség! (nyomd meg az S betűt). "Természetesen a hibás válaszokhoz hasonlóan a segítségkérések is pontosan regisztrálhatók egy változóval. A vázolt elágaztatási lehetőségeket érzékelteti az alábbi ábra: 

31

---

<!-- page:34 -->
Az információs modul 

###### 7. _A_ modulok gépi megvalósítása 

Az előző fejezetben tárgyalt m odulok megvalósításához tulajdonképpen a BASIC nyelv alapelemeinek ism erete elegendő. A továbbiakban feltételezzük, hogy az olvasó birtokában van ezen alapismereteknek, ezért nem tárgyaljuk a közismertebb, egyszerű parancsok, utasítások (run, load, input, print, stb.) jelentését, szintaxisát. Javasoljuk, hogy program íráskor m indig legyen kéznél a gép felhasználói kézikönyve, amelyből pillanatok alatt kikereshető egy-egy utasítás használatával kapcsolatos minden tudnivaló. Könyvünkben csak a konkrét példákkal kapcsolatos legszükségesebb BASIC-ism eretek kerülnek em lítésre. Mivel ezt a könyvet a program írást m ost kezdők számára készítettük, igy a BASIC alapjainál több ism eretet sem feltételezünk, minden m egoldást a BASIC lehetőségein belül keresünk, nem térünk ki a gépi kódú programozással m egoldható feladatokra. Néhány fejezet a tankönyvekből ism ert "kiegészítő anyag"-ként fogható fel (karakterszerkesztés, sprite-grafika, C64 hangkeltése), ezek nehezebbek a könyv többi részénél, de kihagyásuk nem érinti az egyéb fejezetek m egértését. A könyv végén lévő ajánló bibliográfiában néhány jó BASIC-tankönyvet és egyéb szakkönyvet em lítünk meg. 

###### 7.1. Az információs modul
###### 7.1.1. Szöveg közlése 

Az inform áció közlése történhet szöveggel, táblázatokkal, rajzokkal, ábrákkal - leggyakrabban ezek kombinációival. A következő fejezetben külön elemezzük a grafikai megoldásokat, ezért itt csak a szövegek és táblázatok készítésével foglalkozunk. 

A szöveges inform ációban maximálisan alkalmazkodni kell a könyvekben, egyéb nyo m ta tott anyagokban m egszokott formákhoz. Ezért legjobbnak tartjuk a kis és nagybetűk m egszokott használatát. A PRIMO és TVC gépek bekapcsoláskor ebbe, az úgynevezett írógépm ódba, vagy nagybetű/kisbeiű módija kei ülnek, míg a Com m odore g épek alapállapota a nagybeiű/graíika. Commodore program ok írásakor ezért a program elején be kell állítani az írógép-üzem m ódot. Ennek legegyszerűbb módja a PRINT CHR$(14) utasítás kiadása. Ezután a felhasználó kézzel (SHIFT+C=) vissza tudja váltani az üzem m ódot, de ha meg akarjuk tiltani, írjuk a programba: PRINT CHR$(8). Sajnos ez a tiltás az úgynevezett "C om m odore-gom bot" (C=) tiltja, ezért a továbbiakban az is hatástalan lesz. E tiltás feloldása: PRINT CHR$(9). Természetesen egy program on belül ezen utasításokat bármennyiszer kiadhatjuk, íqy, ha fontosnak érezzük a tanulók számára a váltás letiltását, minden olyan esetben hatástalanítani kell egy-egy program részre, am ikor a felhasználónak szüksége van a C= gombra, pl.: ékezet es betűk beírása egy kérdésre. A program író munkáját könnyíti, ha ezt a tiltást csak a program elkészülte után, a program elejére írja be. 

A képernyőre írt szövegben többféle kiemelést is végezhetünk: inverz, villogó, aláhúzott, színes betűk - sajnos ezek nagyrészt gépfüggőek, nem m indegyikei lehet bármelyik gépen BASIC-program m al megvalósítani. Az em lített kiemeléseket a PRINT utasításban az idézőjelen kívül írt CHR$ függvény m egfelelő értékadásával érhetjük el, pl. PRINT CHR$(18) "A" a Com m odore gépeken inverz A betűt eredményez: a karakter és az alap színe felcserélődik. A kiíratás szem pontjából fontosabb CHR$ kódokat foglaltuk össze az alábbi táblázatban. 

32

---

<!-- page:35 -->
Az információs modul 

|C|16, plus/4|C 64|PRIMO|
|---|---|---|---|
|inverz be|18|18|4|
|inverz ki|146|146|20|
|villogás be|130|-|_|
|villogás ki|132|-|_-_|
|cursor le|17|17|_-_|
|cursor fel|145|145|-|
|cursor jobbra|29|29|32|
|cursor balra|157|157|8|
|aláhúzás be|-|-|5|
|aláhúzás ki|-|-|21|
|n yú jtott karakter be|-|-|2|
|nyú jtott karakter ki|-|-|18|
|alsóindex|-|-|16|
|felsőindex|-|-|17|

Am ikor egyes karaktereket külön szeretnénk színezni, hasonlóképpen adhatjuk meg a színt: 

###### PRINT CHR$(158)"A" 

egy sárga A betűt ír a Commodore gépeken. A színek CHR$ kódját m indig a gépkönyvben kell megkeresni, mert még a Commodore egyes gépein is különbözőek. Ne felejtsük el, hogy egy ilyen vezérlő karakter hatása mindaddig megmarad, amig nem adunk ellentétes, illetve m ódosító értelm ű vezérlő karaktert. 

Az e m líte tt kiemeléseket a Commodore gépeken más módszerrel is elérhetjük: a kiírandó szövegbe a PRINT utasítás idézőjelén belül a megfelelő billentyű lenyomásával is bevihetjük a vezérlő karaktereket: 

PRINT"H<crsr le > 2 < c rs r fe l> O" 

A < zárójel> a benne jelzett gomb megnyomását jelenti a továbbiakban. Ilyenkor a vezérlő billentyűk lenyomásának hatására a képernyőn valamilyen inverz jel jelenik meg, de program futtatáskor a m egfelelő vezérlő utasítás hajtódik végre. Ugyanez a módszer használható a karakterek színezésére is, ekkor az idézőjelen belül a m egfelelő színbillentyűket kell használni. 

A Com m odore 16 és plus/4 gépek érdekes lehetősége, hogy a képernyőn ablakot definiálhatunk, s ezután a gép csak ezt a képernyőterületet használja, a többi rész változatlan marad az ablak megszüntetéséig. A gépkönyvek az ablak parancs módban történ ő megadását írják le: az [ESC] billentyű és a [t] betű együttes lenyomása _az_ ablak bal felső, míg az [ESC] billentyű és a [b] betű együttes lenyomása az ablak jobb alsó sarkát határozza meg az aktuális kurzorpoziciónál. Megfelelő vezerlő karakterek segítségével program ból is egyszerűen definiálhatunk képernyőablakot: az [ESC] billentyű lenyom ását a CHR$(27) kóddal helyettesíthetjük. Az ablak m egszüntetését az [ESC] billentyű és az [n] betű együttes lenyomása biztosítja. A PRINT utasításban alkalm azott kurzorm ozgató vezérlő karakterekkel a képernyő bármely részén kialakíthatunk ablakot. 

A képernyőre íratásnál lehetőség van az írógépeknél m egszokott tabulálásra is : 

###### PRINT TAB(20)"Gyorsulás" 

33

---

<!-- page:36 -->
Az in fo rm á c ió s m odul 

Ez a program sor a 20. betűhelyen kezdi kiírni a szöveget. Ugyanezt elérhetjük az idézőjelben lévő szóközökkel is, de az kényelmetlen és csúnya megoldás, ha nem csak néhány betűhelyről van szó. 

Az eddig elm ondottakat m utatja be az alábbi rövid program lista C 16 vagy plus/4 gépen. 

A program ok beírásánál m indig a beállított üzemmódnak m egfelelően kis-, vagy nagybetűkkel kell írni a BASIC-szavakat, a kiírandó szövegben (PRINT után idézőjelben) használhatunk tetszőleges betűket. A Commodore 16 és plus/4 gépeken a m agyar ékezetes betűk m iatt a kisbetű/nagybetű üzem m ódot kell használni, ezért a könyvben közölt program listákat így írjuk. Szöveg közben a kiemelés céljából írjuk nagybetűkkel a BASIC-szavakat. 

A fenti listában a 20-as sor a képernyő törlését végzi, minden program elején alkalmazni kell (idézőjel után egyszerre m egnyom ott [SHIFT] és [CLR] gombok). A listában látható néhány "üres" PRINT utasítás egy-egy üres sort hoz létre a jobban áttekinthető képernyő érdekében. Futtatáskor a 100-as sor érzékelteti, hogy a program csak a képernyőablak területén dolgozik. A 110-es sor szerepe a lassítás, m ielőtt tö rö lnénk az ablakot. A C16 és plus/4 gépek CHAR utasításával a képernyő bármely részén elhelyezhetünk szöveget: 

###### CHAR a,x,y,"szöveg",b 

(a) a színtipus (Id. később), ha a=1, akkor az írás színét használja. (x,y) a "szöveg"-et pozícionálja: (x) kezdő oszlopszám (0-39), (y) kezdő sorszám (0-24). (b) az írásmód, ha értéke 0, akkor normál, ha b=1 , akkor inverz a kiírás. A CHAR utasítás elsősorban a rajzok, táblázatok készítésénél válik fontossá, grafikus üzemmódban is ugyanígy használható. 

A PRIMO gépek PRINT$ utasítása fentivel azonos szerepet tö lt be: 

PRINT$y,x,"szöveg" 

- (y) kezdő sorszámmal (0-15), (x) kezdő oszlopszámmal (0—4 I) írja ki _a_ "szöveg"-et. 

A TVC gépek hasonló utasítása a PRINT AT: 

###### PRINT AT y,x,"szöveg" 

- (y) kezdő sorszámmal, (x) kezdő oszlopszámmal írja ki a "szöveg"-et. 

34

---

<!-- page:37 -->
Az információs modul 

A Com m odore gépek színeket is tudnak kezelni. A karakterek színének beállítását már láttuk, de szükség lehet a keret és a háttér színének m egváltoztatására - a bekapcsoláskor beálló színek nem a legjobbak. A C16 és plus/4 gépek BASIC nyelvében külön utasítás áll rendelkezésre: COLOR a,b,c . A három paraméter közül az első (a) egy kódszám, értéke 0, ha a háttér; 1, ha a karakterek és 4, ha a keret színét kívánjuk beállítani. A m ásodik paraméter (b) a színt adja meg 1 és 16 között (Id. gépkönyv), a harmadik param éter (c) a színerő értéke 0 és 7 között. A harmadik param étert elhagyhatjuk, ekkor a legnagyobb színerőt (7) állítja be az utasítás. 

A C64 gép BASIC nyelve nem tartalm az ilyen utasítást, igy a POKE utasítással kell közvetlenül a m egfelelő címre beírni a kívánt színeket. A címek: keret:53280, alap: 53281. Az alábbi program sor tehát kék keretben sárga alapot állít be: 

###### 10 POKE 53280,6:POKE 53281,7 

A TVC gépek az egyes területek színének beállítására külön-külön BASIC utasítással rendelkeznek: 

SET INK a : írás színe SET PAPER a : háttér színe SET BORDÉR a : keret színe 

(a) a gépkönyvben található színkód. 

Speciális esetben szükség lehet arra is, hogy a képernyő m egadott pontjára kiírassunk egy karaktert, függetlenül attól, hogy egyébként mi van a képernyőn. Ezt a feladatot is a POKE utasítással végezhetjük el a képernyőmemória cím einek ism eretében. A gépkönyvek általában táblázatos formában tartalmazzák e címeket. Példaképpen: a C64 képernyőm em óriájának kezdőcíme 1024. Egy képernyősor 40 karakterhelyet tartalm az, ezért a további sorok kezdőcímei: 1064, 1104, stb. (25 a sorok száma). Minden m egjeleníthető karakternek megfelel egy képernyőkód, melyet a POKE utasításban használni kell. Mivel egyszerre csak az egyik karakterkészlet használható, ezért egy képernyőkód két karaktert is jelent. Az alábbi program sor a képernyő m ásodik sorának 10. karakterhelyére ír egy [a], vagy [A] betűt a beállított üzem m ódtól függően: 

20 POKE 1074,1 

A karakterkódokat szintén a gépkönyvekben találhatjuk 

E fejezet összefoglalásaként azt tanácsoljuk, hogy programírás előtt minden itt em lített és esetleg máshol látott, olvasott lehetőséget próbáljunk ki, tanulm ányozzuk át alaposan a gépkönyveket - különösen a PRINT utasítás lehetőségeit. 

35

---

<!-- page:38 -->
Az in fo rm á c ió s m odul 

###### 7.1.2. A karakterek módosítása 

Fizikai és kémiai program ok Írásakor kom oly gondokat okoz az indexszámok kiírása. A PRIMO gépek nagyszerű tulajdonsága, hogy alsó és felső indexeket is tudnak írni a már e m líte tt CHR$ kódok alkalmazásával, illetve a PRINT utasításban idézőjel után a [CTR] és [P] gom bok (alsó index), [CTR] és [Q] gom bok (felső index) egyidejű lenyomásával. Com m odore gépeken az indexszámok másik sorba írása egy lehetséges megoldás, de elegánsabb és didaktikailag is jobb új karaktert definiálni az indexszámok céljára. A TVC gépeken igen könnyű lehetőség van tetszőleges karakterek tervezésére. 

Az eredeti karakterkészlet m egváltoztatása nem könnyű feladat kezdő program ozók számára. Lehet készen kapni karakterszerkesztő programokat, melyek több-kevesebb sikerrel használhatók saját programban. A szakfolyóiratok gyakran közölnek ilyen program okat (listával), melyek célja általában a magyar ékezetes betűkészlet használata az ezt nem tartalm azó gepeken, de ezeket a program okat egy kis ügyességgel fel lehet használni új karakterek szerkesztésére is. C64 géphez m egfelelő ilyen program ot olvashatunk a M ikroszám ítógép Magazin 1986. júniusi és októberi számában, cirill betűket szerkesztő program ot pedig az 1986. 11-12. számban. PRIMO gépre közölt karakterszerkesztő program ot az Ötlet 1986-ban. 

A C16 és plus/4 gépek elterjedtsége és a viszonylag egyszerűbb lehetőség m iatt indokoltnak érezzük, hogy bemutassunk egy könnyű m ódszert e gépeken új karakterek szerkesztesere. Aki nem kíván ennyire belemélyedni a programozásba, nyugodtan kihagyhatja ezt a fejezetet, a továbbiak m egértését nem befolyásolja. A TVC már e m líte tt egyszerű m egoldását a fejezet végén ismertetjük. 

A szám ítógépek m em óriájának két része a ROM és a RAM. A ROM (Read Only Memory= csak olvasható m em ória) tartalm a csak kiolvasható, nem m ódosítható, erre a m em óriaterületre nem lehet inform ációt beírni, a ROM tartalmazza a gép működéséhez szükséges összes - gyárilag beégetett - inform ációt. A RAM (Random Access Memory= véletlen hozzáférésű m em ória) gyárilag üres, erre a területre bármilyen inform ációt beírhatunk, azt kiolvashatjuk - a gép kikapcsolásakor azonban tartalm a elvész. A gépbe bárm ilyen program ot, adatokat viszünk be, az mindig a RAM-ba kerül. 

A C16 és a plus/4 gépek alapvetően csak a tár méretében különböznek: a RAM m érete a C 16-ban 16K, a plus/4-ben pedig közel 64K. Az alábbi vázlatos memória térképen a C16 tára egyes részeinek funkcióit láthatjuk: 

Am ennyiben nagyfelbontású grafikát használunk, a szabad BASIC terület jelentősen csökken, ugyanis a grafikus képernyő bittérképe, fé n y- és színmemóriája lefoglalja a 6144 - 16383 ($1800 - $3FFF) területet. 

A PLUS/4 és a tárbővítővel ellátott C16 gép szabad BASIC területe (RAM): 4096 - 64768 $1000 - $FD00 

36

---

<!-- page:39 -->
Az információs modul 

Rögtön szem beötlő, hogy ez utóbbi esetben 32768 - 64768 ($8000 - SFD00) közötti címeken ROM és RAM is van. Ennek technikai okai vannak, a gépek operációs rendszere (KERNAL) biztosítja a két terület közti megfelelő "lapozást". Részletesebben tárgyalja a tém akört pl. az alábbi könyv: Babán G.-Masa I.: Gépi kódú programozás kezdőknek és haladóknak. (Novotrade, 1987). 

A ROM tartalmazza a gép által használható karakterek alakját is (karakter-generátor ROM). Minden karakter egy 8x8-as pontráccsal ábrázolható, a pontok m indegyike lehet bekapcsolt (1), vagy kikapcsolt (0) állapotban. A karakter teljes alakjának tárolásához 8 bytera van szükség, ahol egy-egy byte a pontrács egy-egy sorát reprezentálja. A C16 és plus/4 gépekben a karakter memória az 53248 ($D000) cím től az 57343 ($D7FF) cím ig tart. (nagy betű/grafikus: $D000 - $D3FF, kis/nagy betű: $D400 - $D7FF ). A karakterek között második a nagy A betű: 

A bináris, dec.(=decimális) és hex.(=hexadecimális) jelölések a kettes, tízes és tizenhatos számrendszerekre utalnak, melyekről valam ennyit tudni kell a karakterm ódosításhoz. A bináris szám két jegye (0 és 1) pontosan visszaadja pontrács k i- és bekapcsolt pontjait. Decimális számokra a BASIC-ben, hexadecimális számokra pedig a gépi kódban van szükség. A karakter tervezésekor a m egrajzolt pontrács alapján könnyű az egyes byte -o k (egy-egy pontsor) értékét felírni bináris alakban : bekapcsolt=1, kikapcsolt=0. E bináris számot úgy alakíthatjuk át decimálissá, hogy jobbról balra haladva felírjuk 2 hatványait 0.-tól 8.-ig és alá Írjuk a byte egyes bitjeit. Az 1-es bitek fele tti számértékeket összeadva készen áll a decimális megfelelő. Az eljárást illusztráljuk az [A] karakter első byte-ján: 

16 + 8 = 24 , tehát a byte értéke decimálisán 24. A byte értékét POKE utasítással közvetlenül be lehet írni a RAM bármely címére, így létrehozhatunk tetszés szerinti új karaktereket. A gép azonban billentyű-leütés hatására a ROM-ból keresi ki a m egfelelő karaktert, ezért utasítanunk kell arra, hogy máshonnan vegye. Két címen kell a m em ória tartalm at m ódosítani aszerint, hogy a RAM-ban hol hoztuk létre az új karakterkészletet. A két cím: 65298 és 65299. A gép karakterkészlete azonban 2-szer 256 karakterből áll, ennyit újraírni óriási munka lenne. Ezért az a szokás, hogy a ROM-ból RAM-ba m ásoljuk át a m eglévő karakterkészletet, majd a szükségeseket módosítjuk. 

A C16 és plus/4 gépek egy TEDMON nevű beépített gépi nyelvű program m al rendelkeznek, amely igen egyszerű lehetőséget ad arra, hogy a felhasználó gépi kódú program ot írjon. A TEDMON egyetlen karakterből álló parancsaival azonban különösebb program ozói ism eretek nélkül is lehetővé válik a m em óriacím ek közvetlen olvasása (ROM is!), írása, elmentése, betöltése. A TEDMON-t BASIC-ből a MONITOR parancs kiadásával lehet elérni. A parancs hatására kiírja a regiszterek tartalm át, majd várja a 

37

---

<!-- page:40 -->
Az in fo rm á c ió s m odul 

parancsokat. A TEDMON-parancsok param étereit azonban hexadecimális számként kell beírni, ezért ki kell térnünk a 16-os számrendszerre röviden. E számrendszer az alábbi szám jegyeket használja: 

0 1 2 3 4 5 6 7 8 9 A B C D E F 

A betűket m indig [SHIFT] nélkül kell írni, az éppen használatos üzemmódban. Szerencsére a C16 és plus/4 gépek BASIC-je tartalm az két függvényt (HEX$ és DEC) amelyekkel átírhatunk decim ális számot hexadecimálissá és fordítva: 

PRINT DEC("3C") parancs kiírja: 60 (=3C decimálisán) 

PRINT HEX$(60) parancs kiírja: 3C (=60 hexadecimálisán) 

A hexadecimális számok elé szövegben $ jelet szokás tenni, pl: $5000, SD7FF. 

A TEDMON egyik parancsával (TRANSFER) lehetséges egy egész tártartom ány átírása egy m egadott cím től kezdődő új helyre. A parancs formája: 

T < 1 .c ím > < 2 .c ím > < 3 .c ím > 

Az l.cím tő l a 2.címig terjedő tartom ányt írja át a S.címtől kezdődően. 

A karakterm ódosítás sorrendje: 

- Karakterkészlet áthelyezése MONITORban 

- M ódosított karakter byte-jainak beírása (BASIC) 

- M utató beállítás az új helyre (BASIC) 

A karakterkészletet (53248 - 57343) a 8192($2000)-vel kezdődő címre toljuk el az alábbi TEDMON-paranccsal: 

T D000 D7FF 2000 

Am ennyiben csa k a kis/nagy betűs készletre van szükségünk (ebben vannak a gyárilag ékezetesített betűk is), akkor $D000 helyett $D400 az első cím. Olyan kezdőcím et választottunk, hogy az új készlettel írandó BASIC program számára is maradjon elég hely $1000 és $2000 között (a BASIC-program ot $ 1000-től Írja be a RAM-ba a gép). A cím eket úgy választottuk, hogy a C= gombbal együtt nyom ott [x] (grafikus karakter, amire nincs szükségünk) adja az alsóindexbeli kettest. A megfelelő cím eket a képernyőkódok (gépkönyv) alapján (és némi próbálkozással...) lehet kiszámítani. A karaktergenerátor ROM ugyanis e kódok sorrendjében tárolja az egyes karaktereket, s term észetesen az áthelyezés után is megmarad a sorrend (egy karakter: 8 byte!). Az első karakter;@ ("kukac"-nak nevezik a programozók), erre ritkán van szükség, ezért kezdhető itt a m ódosítás (könnyebb a cím eket kiszámolni). 

38

---

<!-- page:41 -->
Az információs modul 

A karakterkészlet MONITOR-ban történő áthelyezése után az [X] param éter nélküli paranccsal visszatérve BASIC-be az alábbi kis program mal írhatjuk be a lá to tt egy karakterm ódosítást: 

A program 180. sora végzi a m utatók beállítását az új címre. A 65298-as cím re beírt 192 annyit közöl a geppel, hogy ezután ne a ROM-ból, hanem a RAM -ból vegye a karakterek képét. A 65299-s cím ($FF 13) tartalm a jelöli ki az új karakterkészlet helyét. Érdemes kissé pontosabban megnézni ezt az úgynevezett TED vezérlő regisztert, m ert használatának ism eretében bárhová tehetjük a karakterkészletet. A gép bekapcsolásakor e cím tartalm a: 209. Bitekre bontva: 

A regiszter 2.-7. bitje tartalmazza a karaktergenerátor kezdőcímét (felső byte) 

A 208 értéket hexadecimálissá alakítva $D0 adódik, ami a karakter ROM $D000-al kezdődő 4 kilobyte-os területére állítja be a m utatót. $D00 helyett $2000-től kezdve a karakterek képeit, $20-at kell beírni, ami decimálisán: 32. A megfelelő bitek: 

Ne felejtsük el, hogy a regiszter 0. és 1. bitje más célt szolgál, változatlanul kell hagyni, tehát az egész byte: 

Ezért írtunk a 65299-es cím re 33-at. 

A C16 és plus/4 gépek grafikus képernyő használata esetén nem $1000, hanem $4000 c ím tő l tároljak a BASIC-program ot, az $1.000 és $4000 közötti területet a grafikus képernyő működtetése ^ lefoglalja, ezért az előzőekben átm ásolt karakterkészlet is törlődik. G rafikai igénylő program tervezése esetén jobb a karaktereket magasabb, pl. az $5000 cím től kezdve tárolni. Ebben az esetben az előző módszerrel kiszámítva a 65299-es cím re 81 -et kell írni, annak a grafikus karakternek, m elyet alsóindexbeli kettesre m ódosítottunk 22504-es cím az első byte-ja. 

Az így m ódosított karakterkészletet kimenteni a TEDMON megfelelő parancsával lehet: 

S < "n é v "> <egység szám a> < első c ím > cm ásodik c ím > 

Kazettára kimentés tehát: 

S "karakter" 1 2000 2800 

39

---

<!-- page:42 -->
Az in fo rm á c ió s m odul 

Ez a parancs "karakter" néven szalagra veszi a tártartalm at $2000 cím től $2800 címig. Az így kim entett tártartalm at be lehet olvasni szintén m onitorból: 

L < "n é v "> <egység szám a> azaz konkrétan: 

L "karakter" 1 

A betöltés lehetséges a m egszokott BASIC-paranccsal is, de ekkor ott is használni kell egységszám ot és utána egy 1-est, ami utasítja a gépet, hogy m indent arra a cím re írjon, ahonnan ki lett mentve: 

LOAD "karakter", 1,1 

Az új karakterkészletet használó program írása a karakterkészlet áthelyezése, illetve a m ód osíto tt készlet betöltése után a szokásos módon történhet az alábbiak figyelem be vételével: 

- a program elején be kell állítani a TED-regisztert, m ert ez nincs benne a kim entett tártartalom ban (180. sor az előző listában) 

- ha grafikát használ a program (új karakterkészlet $5000—tői!) célszerű előtte egy GRAPHIC 1,1:GRAPHIC0 parancsot kiadni, ekkor eleve $4000-től tárolja a program ot. 

A kész program ot a m egszokott módon lehet kimenteni, de betöltése előtt m indig be kell tölten i a karakterkészletet is. Amennyiben program unk $4000-nél kezdődik, lehet a karakterkészlettel együtt kim enteni MONITORból: 

S "név" 1 4000 5800 (kazettára) S "név" 8 4000 5800 (lemezre) 

Ilyenkor betöltés előtt ki kell adni egy GRAPHIC1,1:GRAPHIC0 parancsot, ebből a gép tudja, hogy $4000-nél kezdődik a program. A betöltés: 

L "név" 1 (kazettáról) L "név" 8 (lemezről) 

A BASIC is ad lehetőséget arra, hogy a betöltendő program ugyanazokra a címekre kerüljön, ahonnan ki lett mentve: 

LOAD"név" 1,1 (kazettáról) LOAD"név" 8,1 (lemezről) 

Az eddig lá to tt eljárásnak az a szépséghibája, hogy a m ódosított karakterkészlet előtt nem fér el túl hosszú program, esetleg a program "belelóg" a karakterkészletbe és elrontja. Ezért gyakorlott program ozók a karakterkészletet $ 1000—tői, tehát a program előtt helyezik el. Ez a megoldás annyival bonyolultabb, hogy ilyenkor a program m utatót is át kell állítani, m ert különben a gép $1000 címen keresi a program ot. Az eljárás m űveletei: 

- M onitorba kapcsolás 

- Karakterkészlet áthelyezés: T D000 D7FF 1000 

- A leendő program helyére 0 byte-okat tenni: F 1800 4000 0 

- Visszakapcsolás BASIC-be: X 

- A karakterm utatók beállítása: 

40

---

<!-- page:43 -->
Az in fo rm á ció s m o d u l 

POKE 65299,16:P0KE 65299,33 

- A program m utató beállítása: POKE 44,24:POKE46,24 

Ezután lehet program ot írni, vagy betölteni és bárm ikor a karakterkészletet m ódosítani. Az így m egírt program ot MONITOR-ból kell kimenteni: 

S "név" 8 1000 3000 (lemezre) 

S "név" 1 1000 3000 (kazettára) 

A fenti adatok az $1000-$3000 közti tártartalm at mentik ki, de lehet ennél hosszabb is a program , akkor nagyobb területet kell kimenteni. M onitorban meg lehet állapítani a m egírt program által elfoglalt cím tartom ányt az [M] parancs segítségével: 

M cím : a cím et követő 96 byte tartalm át kiírja a képernyőre. Addig kell folyam atosan keresni, amíg egymás után három nullát találunk, itt a program vége. 

Az így készített program betöltéséhez érdemes egy betöltő program ot írni, amely átállítja a mutatókat, majd betölti a karakterkészletet is tartalm azó program ot: 

- 1 0 KEY1,"POKE65298,33:POKE65299,16"+CHR$(13) 20 POKE44,24:POKE46,24 

   - 30 POKE65298,33:POKE65299,16 

   - 40 LOAD"név",1,1 

A program 10-es sora az F1 funkcióbillentyű tartalmává teszi a karakterm utatók beállítását és egy [RETURN] billentyűnyom ást. Ezáltal, ha elszáll a kép - ami előfordulhat - gom bnyom ásra visszajön. Ezt természetesen a programnak is közölnie kell a felhasználóval. A fenti program ot betöltve és elindítva a m utatók átállítása után betölti a "név" program ot kazettáról és el is indítja. A program elindításakor furcsa zavaros képet látunk, m ert a karaktereket üres helyről keresi a gép, majd a program töltésekül gyo rsan, de látható fokozatossággal megjelennek a betűk - ahogy a program ból helyükre kerülnek a karakterek képei. Természetesen ki is lehet kapcsolni a képernyőt erre az időre: POKE65286,239, visszakapcsolás: POKE65286,27. 

G yakorlott program ozói fogásokkal mindezt lehet másképpen is végezni, de könyvünk célja, hogy a legkevesebb (BASIC alapjai) programozói ism erettel is képessé tegyen jó oktatóprogram ok írására - ezért nem mehetünk bele mélyebben ebbe a témába. 

A fenti eljárás nemcsak a karakterek módosítására használható, hanem egy gyárilag ékezetesített gép karakterkészletének egy nem ékezetesített gépre való átvitelére, azaz gépek házi ékezetesítésére. Az ékezetesítő program ot (melyeket készen is lehet kapni szaküzletben) minden bekapcsolás után be kell tölteni. 

Külön meg kell em lítenünk a C64 tulajdonosok körében igen népszerű SIMON'S BASIC nevű program ot, amely sok új BASIC utasítás használatát teszi lehetővé, nagyszerűen lehet vele rajzolni, és tetszés szerinti karaktereket kialakítani. Szaküzletekben kevéssé kapható, de a legtöbb C64 felhasználó szívesen tovább adja új érdeklődőknek. 

A TVC gépek összesen 192 karaktere közül 64 bekapcsoláskor szóköz, e karaktereket a felhasználó szerkesztheti meg programból. Egy karakter létrehozása egyetlen BASIC utasítással egyetlen program sorral lehetséges! E felhasználó által definiálható karakterek karakter-kódja 160-223 között lehet. 

41

---

<!-- page:44 -->
Az in fo rm á c ió s m odul 

A TVC gépeken egy karakter 10X8-as pontm átrix, tehát betűi magasabbak a C om m odore karaktereknél, és egy karakter képe így 10 b yte -o t igényel. Az előzőekben lá to tt alsó indexbeli kettes képe: 

Az új karaktert definiáló utasítás: 

SET CHARACTER 162,0,0,0,0,0,96,144,32,64,112 

Ezen utasítás végrehajtása után a 162-es karakterkód az alsó kettest jelenti. Kiíratható két módon: 

PRINT CHR$(162) 

< A LT>2 

Ez utóbbi didaktikailag kitűnő megoldás: az < A LT > gombbal együtt nyom ott 2-es szám alsó indexbe írja a 2-est. Az egyes karakterkódok billentyűknek való m egfeleltetését a géphez adott táblázat tartalmazza. Újabb számítás nélkül alkothatunk felső indexbeli kettest az első és a második öt byte megcserélósével: 

SFT CHARACTER 138,96,144,32,64,112,0,0,0,0,0 

Ezáltal a <C TR L> gom bbal nyom ott kettes felső indexbe kerül. 

Egy karakter rajzolt figurák számára elég kicsi, de több m ódosított karakter egymás mellé írásával nagyobb alakzatot is lehet létrehozni. Mint később látni fogjuk, több karaktert együtt m ozgathatunk, ezzel a lehetőségek szélesre nyílnak. 

A karakterszerkesztés összefoglalásaként elmondhatjuk, hogy a munka - TVC kivételével - fáradságos, de megéri. A saját igény szerint tervezett karakterek új lehetőségeket nyitnak meg a program író számára: 

- indexszámok, speciális karakterek (görög, cirill betűk, gyökjel, stb.) használata 

- játékokhoz tetszőleges figurák, melyek m ozgathatók is 

- szim ulációs program okhoz atomok, ionok, sejtek, stb. 

- kottán elhelyezhető, m ozgatható hangjegyek 

- drámarendezéshez színészek m ozgatható figurái 

- sakkfigurák 

42

---

<!-- page:45 -->
Az in fo rm á ció s m od ul 

###### 7.1.3. Táblázatok 

Több tantárgyban az inform ációs modul gyakran igényli adatok, tények, tulajdonságok táblázatos összefoglalását, illetve m egfigyelendő adatok táblázatos közlését a tö rvé nyek, szabályok "felfedezése" céljából. A Commodore gépek sok grafikus karakterrel rendelkeznek, melyekből változatos táblázatokat és ábrákat lehet felépíteni, míg a PRIMO gépen a táblázatokat grafikusan kell elkészíteni. Három egyszerű m ódszer javasolható a táblázatok kiíratására: 

- PRINT utasításokkal, szóközökkel. 

- PRINT utasításban használt TAB(n) függvénnyel írni m egfelelő helyre a grafikus karaktereket. 

- POKE, vagy CHAR utasításokkal a grafikus karakterek képernyő pozíciókra való elhelyezésével. 

Az első m ódszer előnye, hogy program írás közben látszik a táblázat formája, azonnal lehet m ódosítani. A másik két módszernél négyzetrácsos papíron kell a rajzot m egtervezni, a m egfelelő képernyőpozíciót kiszámolni. A PRINT utasítás esetén gondolni kell a már képernyőre vitt és ott maradó szövegre is - mert ez az utasítás folyam atosan írja a sorokat, ha szükséges felfelé "tolja" a képernyő tartalm át -, vagy táblázatkészítés előtt törölni a képet. A POKE utasítás a képernyőn lévő karaktereket felülírja, így arra is alkalmas, hogy egy már ott lévő szövegben bizonyos részek törlésével más részeket bekeretezzünk, vagy egyéb módon kiemeljünk. 

Didaktikai szem pontból nem előnyös a számítógépek számkiírási form átum a: a tizedesvessző helyett pontot kell használni és változó, vagy számolt adat kiírásánál a tizedespont előtt nem ír ki nullát egynél kisebb számoknál: .567 = 0.567 ( PRINT utasítással term észetesen kiírathatjuk- PRINT"0.567"). Egész számok esetén is szükség lehet az ilyen kiíratásra : 45.00 , ha pl. a pontosságot érzékeltetjük vele. A tizedespont használatát meg kell szokni (sok országban használják így kézírásban is), a másik problém án szerencsére egyszerű BASIC utasításokkal lehet segíteni: a PRINT utasításban alkalm azott STR$ és MID$ függvényekkel (Commodore és PRIMO). 

Az STR$(A) függvény értéke az (A) aritm etikai kifejezés (pl. egy változó) értékének sztring alakját adja meg. A MID$ sztring-függvény az első param étereként m egadott sztring bizonyos karaktereiből új sztringet állít elő. például: 

A$="m olekula" , akkor MID$(A$,2,4) = "ölek" 

Látható, hogy a m ásodik paraméter az első paraméterként m egadott sztring azon karakterhelyét jelöli, ahol kezdődik az új sztring, a harmadik paraméter pedig az új sztring hosszát. A harmadik paraméter elhagyható, ekkor az eredeti sztring végéig tart az új (maximum 255 karakter). Egy rövid program listán bem utatjuk e függvények alkalmazását: 

10 A=23 

20 PRINT STR$(A)+".00" 

30 A=0.632: PRINT A 

40 B$="0"+MID$(STR$(A),2): PRINT B$ 

A 20. sor így írja ki A értékét: 23.00 

A 30. sor bem utatja a 0 nélküli kiírást: .632 

A 40. sor úgy hozza létre B$ sztringet, hogy egy nullát ír a tizedespont elé, a MID$ "levágja" az egyébként tizedespont előtt mindig ott levő szóközt. Az eredmény: 0.632 . 

43

---

<!-- page:46 -->
**A z** in fo rm á c ió s m odul 

Gyakran szükség van egy számadat kerekítésére. Legegyszerűbb módja pl. két tizedesre kerekítésnél: a szám ot százzal megszorozzuk, hozzáadunk 0.5-et, egész részét képezzük és elosztjuk 100—al. Próbáljuk ki: 

10 INPUT X 

20 X=INT(X* 100+0.5) 30 X=X/100 

40 PRINT X 

Am elyik gépek ism erik a form ázott kiíratást biztosító PRINT USING utasítást (C16, Plus/4, PRIMO, TVC), o tt nem szükséges a kerekítés fenti megoldása. 

PRINT USING "$##.##";A 

Ez a program sor (A) változó értékét két egész számjegy utáni két tizedesre kerekített form ában írja ki. Ha pl. A=3.2782, akkor a kiírás: 

*3.28 

Látható, hogy a form átum ot szigorúan betartva, a hiányzó számjegy helyett csillagot ír. Egynél kisebb szám esetén a tizedespont elé 0 -t ír. Amennyiben kevés helyet foglalunk #-jelekkel, akkor hiba történik, ezért gondosan kell figyelni a helyfoglalás és a változó értéke közti m egfelelésre, inkább több helyet foglaljunk. 

Az előző fejezetben em lítettük a képváltások gyakoriságát, módját. Leghelyesebb, ha a tanuló gom bnyom ással kérheti a továbbhaladást amikor végzett a képernyőn levő anyag feldolgozásával. Ennek a megoldásnak a technikai kivitelezése igen egyszerű, de gépenként más. A Com m odore gépeken használható a GET utasítás az alábbi módon: 

20 GET A$: IF A$=" "THEN 20 

M indaddig ezt a sort "ism étli" magában a gép, amíg bármely billentyűt le nem nyomjuk, utána a következő program sorra lép, ahol képernyőtörlés után írathatjuk az újabb szöveget. A C16 és plus/4 gépek ismerik a GETKEY utasítást, amely az előző sort helyettesítheti: 

20 GETKEY A$ 

Addig fog állni a program, amíg le nem nyom unk egy billentyűt. 

A PRIMO és TVC gépeken az INKEY$ utasítás alkalmas erre a célra, amely hasonló a GEThez : 

20 A$=INKEY$: IF A$="" THEN 20 ELSE 30 

Az INKEY$ utasítás m intát vesz a billentyűzetről, és ennek eredménye lesz A$ értéke. A m intavevés addig folyik, míg egy billentyűt le nem ütünk. A TVC gépeken használható a GET változó nélkül is: 

20 GET 

Addig vár a program, amíg le nem nyomunk egy billentyűt. 

Nem szabad elfelejteni az első egy-két alkalommal érthetően közölni a továbbhaladás m ódját a felhasználóval, amíg meg nem szokja. Például: '' Ha a jobb alsó sarokban a TOVÁBB? fe lira to t látod, akkor bárm elyik gombbal továbbhaladhatsz." 

A m ikroszám ítógép lehetőséget ad tetszőleges, szép táblázatok, grafikonok bem utatására. Érdemes e lehetőséget alaposan megismerni, m ert több didaktikai feladat m egoldását eredm ényesen segítheti (m otiváció, tényanyagnyújtás, általánosítás, alkalmazás, gyakorlás, stb.). 

44

---

<!-- page:47 -->
A kérdező m odul 

###### 7.2. A kérdező modul (kérdés-válasz)
E m odul része a kérdésfeltevés, a válaszhoz szükséges útm utatás és a válasz fogadása - feleletválasztás esetén a válaszlehetőségek felsorolása. 

A kérdések megfogalmazásában körültekintőbben kell eljárni a tanítási órákon m egszokottnál, m ert itt nem lehet közben m ódosítani a kérdést sikertelen válaszok m iatt, legfeljebb a rossz válasz utáni elágaztatás vezeti új kérdéshez a tanulót. A feleletválasztásos módszer alkalmazásánál az írásbeli tesztekhez hasonlóan fogalm azhatunk. Feleletalkotást igénylő kérdéseknél fontos a rövidség, töm örség, egyértelm űség. A tanulónak itt teljesen önállóan és precízen kell válaszolnia, nem úgy, m int szóban, vagy írásbeli dolgozatban, ahol egy kis pontatlanság még nem biztos, hogy hiba. 

A feleletválasztásos kérdéseknél a megszokott módon felsorolhatjuk a válaszlehetőségeket számokkal, vagy betűkkel jelölve: 1 2 3 4, A B C D. A tanulói válasz fogadására két utasítást használhatunk: INPUT és GET (GETKEY). Az INPUT előnye, hogy a le ütött betű m indaddig javítható, amíg [RETURN] billentyűvel nem jelzi a válasz eldöntését a tanuló. A GET használata annyival egyszerűbb, hogy csak a billentyűt kell leütni [RETURN] nélkül - ez egyúttal a hátránya is: nem javítható a téves leütés. Az INPUT a legtöbb gépen azonos módon használható: 

10 INPUT "Válaszod:"; A$ 

TVC gépnél, ha szöveget is kívánunk közölni az INPUT után, akkor az INPUT PROMPT utasítást használhatjuk: 

10 INPUT PROMPT"Válaszod:":A$ 

A program a [RETURN] leütéséig vár, és minden leütött karakter A$ sztring része lesz (betű, szám és szóköz is). A vezérlő billentyűk (pl.kurzormozgatók) közben m űködtethetők - erre vigyázni kell, de ki is használhatjuk (Id. később). 

A GET illetve GETKEY utasítás eltérő az egyes gépeken. Mint az előző fejezetben már egy alkalmazásnál láttuk, a GET a billentyűzetről m intát véve a m intavétel értékét adja eredm ényül, akkor is ha nem ütünk le semmilyen billentyűt (üres karakter). Ezért gondoskodni kell róla, hogy, hogy a program ne haladjon tovább, amíg valam ilyen karakter nem lesz a minta értéke. Ennek szokásos megoldása: 

20 GET A$: IF A$= "" THEN 20 

A PRIMO és TVC gépek a GET helyett az INKEYS utasítást használják: 

30 A$=INKEY$: IF A$="" THEN 30 

A C16 és Plus/4 gépen: 

40 GETKEY A$ 

A fenti m egoldások teljesen megegyeznek az inform ációs modul képváltásaira javasolttal, ezért vigyázni kell a változók elnevezésére: INPUT utasításnál a karakter nélkül le ütött [RETURN] esetén a kért változó előző értéke megmarad - lapváltásnál bárm elyik gom b lenyom ását megengedtük! Legjobb képváltásra m indig ugyanazt a - másra nem használt - változót igénybe venni (pl. T$). 

45

---

<!-- page:48 -->
A kérdező m odul 

Lehetséges úgy kivitelezni a választást, hogy a program kiírja a választható betűket, számokat és a kurzorm ozgató gombokkal kell a kívánt helyre vinni a kurzort, majd [RETURN]-el jelezni a döntést. Az alábbi kis program ezt a m egoldást m utatja be: 

50 PR IN T"A<crsrle> < c rs rb a lra > B < c rs rle > < crsrbalra> C " 

- 60 INPUT A$ 

70 PRINT "< C L R > " 

80 PRINT"Válaszod:"; A$ 

Futtatáskor egymás alá írja a három választható betűt ( A B C ) , majd a választás ([RETURN] ) után töröl és kiírja a döntés eredményét. 

Minden esetben gondoskodni kell a szabálytalan válaszra történő reagálásról. Ha a választást tartalm azó változó értéke nem a megengedettek valamelyikével megegyező, akkor erre figyelm eztetni kell a tanulót és visszairányítani újraválaszolásra. Ennek érdekében a válaszértékelő modul részét képező (Id.ott) IF...THEN utasítást tartalm azó sorok után kell írnunk: 

100 PRINT"Kérlek a m egadott betűkkel válaszolj!": GOTO 60 

így, ha a tanuló válaszra használt karaktere nincs az IF...THEN sorokban, akkor a 100. sorra kerül a program és a figyelm eztető mondat után újra várja a választ (60-as sor). Ha a képernyő m egtelt, akkor szükség van képváltásra, ezért a 100-as sorba törlő utasítást kell írni, és a kérdés kiíratására küldeni vissza: 

100 PRINT"<CLR>" 

110 PRINT"Kérlek, a m egadott betűkkel válaszolj!" 

120 GOTO 10 

Az önállóan szerkesztett válaszok fogadása szintén az INPUT és GET utasításokkal oldható meg. E két utasítás alapvető alkalmazását már em lítettük, itt kitérünk néhány hasznos m ódosítási lehetőségre, előbb azonban meg kell ismerkedni a billentyűzet gép általi olvasásával. 

A Com m odore gépek egy tíz karakter hosszúságú billentyűzet pufferrel rendelkeznek, amely a leütött, de még fel nem használt karakterek tárolására szolgál. E pufferbe a program futása közben is lehet karaktereket bevinni, melyek például egy soron következő INPUT vagy GET utasításnál használódnak fel. Egy oktatási program nál ez kom oly gondokat okozhat: a szöveg olvasása közben véletlenül m egnyom ott billentyűk a pufferbe kerülve egy INPUT vagy GET útján változók nem szándékolt értékeivé válnak - így például folyam atosan továbblapoznak a "Tovább?" jelzésnél, stb. Alaphelyzetben a billentyűk ism étlik önm agukat folyam atos nyom vatartás esetén: egy elgondolkozó tanuló ujját a billentyűn felejtve zavart okoz a programban. Szerencsére a billentyűzet puffer beállításai m egváltoztathatók POKE utasításokkal. A m em óriahelyek (decimálisán): 

|C16, Plus/4|C64||
|---|---|---|
|239|198|a pufferben lévő karakterek száma|
|1343|649|a puffer mérete ( 0 - 1 0 )|
|1344|650|az ism étlés módja|
|1319-1328|631-640|a billentyűzet puffer|

46

---

<!-- page:49 -->
A kérdező m odul 

A billentyűzet ism étlés módjánál az alábbi értékek fontosak: 

- 0 csak a kurzorm ozgató, léptető billentyűk ism ételhetők 

- 64 sem m ilyen billentyű nem ism ételhető 

128 minden ism étlés újraengedélyezése 

Legcélszerűbb a program elején a betűk ism étlését letiltani, de a léptetéseket nem : 

10 POKE 1344,0 ( C16, Plus/4) 10 POKE 650,0 ( C64) 

Vigyázat: a billentyűzet puffer hosszát 0-ra állítva gyakorlatilag letiltjuk a billentyűzetet, utána már csak a RESET, vagy a kikapcsolás segít, hiszen sem m ilyen billentyű sem kerülhet a pufferbe! 

A billentyűzet puffer címeire POKE utasítással bármilyen karaktert elhelyezhetünk program ból. így például segítségképpen egy kérdésnél a válasz kezdőbetűjét beírhatjuk a tanuló helyett. 

Az INPUT utasítás néhány fontos tulajdonsága: 

- A legtöbb karaktert a változó részének tekinti, kivétel: idézőjel, kettőspont, vessző. 

- A vesszőt és kettőspontot két változó értéke közötti elválasztó jelnek tekinti. Idézőjelek között azonban ezeket is karakternek fogadja el. 

- A kérdőjeltől a [RETURN]-ig terjedő karaktereket (max.88) dolgozza fel. 

- Ha nem a változónak megfelelő értéket kap, pl. numerikus változót kérdezve betűt írunk - akkor ?REDO FROM START üzenettel újra várja a m egfelelő értékeket. 

Többször jó lenne, ha a tanuló válaszában használhatna kettőspontot, vagy vesszőt anélkül, hogy idézőjelet kellene írnia. Ezt elérhetjük úgy, hogy a billentyűzet puffer hosszát 1-re állítva beviszünk program ból egy idézőjelet: az INPUT a kérdőjel után az idézőjelet kiírja, s az utána következőket sztringnek tekintve elfogadja a vesszőt és a kettőspontot is. Az alábbi kis program az előbbieket mutatja be (C16, Plus/4): 

10 POKE 239,1 20 POKE 1319,34 30 INPUT A$ 40 PRINT A$ 

Lehetőség van a kérdőjel kiírásának letiltására is, ha zavaró : 

10 POKE 19,1 

A GET utasítás csak egy karakter beolvasására használható. Mivel a sztringeket össze lehet adni, így sorozatban alkalmazott GET utasításokkal szavakat is lehet bekérni: 

10 RÉM " C16 és P lus/4-re" 

20 PRINT"CLR":PRINT:PRINT 

30 GETKEY A$:PR IN T"<crsrfel>"A$ 

40 GETKEY B$:PRINT"<crsrfel > C crsrjobbra>"B $ 

50 GETKEY C $:PR IN T"<crsrfel> C crsrjobbra> C crsrjobbra>"C $ 60 X$=A$+B$+C$ 100 RÉM" C 64-re" 

110 PRINT"CLR":PRINT:PRINT 120 GET A$:IF A$="" THEN 120 125 P R IN T"<crsrfel>A $ 

47

---

<!-- page:50 -->
**A k é r d e z ő m o d u l** 

Az egy-egy GET-utasítással bekért karaktereket a kurzorm ozgató vezérlőkarakterek segítségével úgy írathatjuk ki, mintha folyam atosan írta volna a tanuló válaszát egy INPUT-ra. X$ több egykarakteres sztring összege is lehet. E megoldás lehetővé teszi, hogy a választ betűnként külön—külön értékeljük, mert A$, B$, C$ értéke az összeadás után is megmarad. Kétségtelenül elég bonyolult és hosszadalmas ez a GETfelhasználás, de bizonyos pl. nyelvi feladatokban hallatlan előnyt jelent a betűnkénti válaszértekelés lehetősége. A sztringek összeadása előtt is lehet értékelni a beírt egy karaktert: így kiszűrhetők a meg nem engedett karakterek. A válasz fogadása akkor okoz újabb problémákat, ha alsó vagy felső indexet kell használni a válaszban a tanulónak (fizika, kémia, matematika). Az előző fejezetben láto tt karakterm ódosítás jelenti a "legelegánsabb" m egoldást az inform ációs modulban. A válaszadásnál is jó ez a módszer, de problémákat vet fel. Az átdefiniált karakterek jelentését nehéz és nem célszerű egy-egy program erejéig billentyűre ragasztott cédulával jelölni. A tanulónak gondolkodás és válaszolás közben fokozottan kell figyelni a billentyűhasználatra. Többnyire az adott program, illetve a felhasználók ism erete döntheti el a legjobb megoldást, ezért itt még két lehetőséget ismertetünk. 

Com m odore gépeken INPUT utasításra történő válaszadásnál a kurzorm ozgató billentyűk eredeti funkciójuknak megfelelően használhatók, vagyis a tanuló egy képlet beírásakor term észetes módon léptethet le, vagy fel az indexszám írásához. Az INPUT azonban az egy képernyősorban lévő karaktereket sorrendben alakítja a változó értékévé: egy sorban elférő válasznál nem vesz tudom ást a másik sorban lévő karakterekről. A probléma áthidalható két INPUT egymásutáni alkalmazásával: 

Itt a válasz fogadása két részre bomlik. Amennyiben az első INPUT-ra jó a válasz ( oxigén vegyjele: O), a 190-es sor tovább küldi a program ot az indexszámot beolvasó 210-es sorra - egyéb válasz esetén a 200-as sor a vegyieteket értékelő (240-es sorral kezdődő) részre küldi a program ot. A 210-es sor beolvassa az egy sorral lejjebb - tehát 

**4 8** 

/•

---

<!-- page:51 -->
A kérdező m od ul 

alsó indexbe - irt számot és az O nevű numerikus változó értékévé teszi. A 220-as sor a jó válasz ( 0=2) esetén a 400-as sorra küld, egyébként a 300-asra, ahol a jó vegyjelű, de rossz indexszámú válaszok értékelése következik. A 170-es sorban a kérdőjel kiírását tilto ttu k le, m ert a m ásodik INPUT azt is beolvasná. 

A C16 és Plus/4 gépek rendelkeznek szabadon program ozható F1, F2.. billentyűkkel, am elyeket felhasználhatunk a fenti két INPUT összeolvasztására. Próbáljuk ki az alábbi program ot: 

A 20. sor az F1 billentyűnek kétszeri [RETURN]-lenyom ás funkcióját adja, ezért közölni kell a kérdés feladásánál, hogy a képlet leírása után [RETURN] helyett F1-et kell lenyom ni. A 60. és 70. sor az eredeti formában írja ki a tanuló által beírtakat. Ez a m egoldás olyan képletekre jó, ahol egybetűs vegyjel után indexszám következik: 

Az INPUT és GET utasításokban sok változót használhatunk egy programban. A BASIC nyelvben három féle változó ismert: 

- numerikus valós változó, értéke pozitív, vagy negatív szám lehet 9 szám jegy pontossággal, 

- num erikus egész változó, értéke -32768 és 32767 közé eső egész szám lehet, 

- - karakterváltozó (sztring), értéke bármilyen, a gép által ism ert karakter, vagy karaktersorozat lehet. 

A változóknak adott nevet azonosítónak szokás nevezni. Az azonosító több karakterből is állhat, de a gép csak az első kettőt veszi figyelem be, ^ezért nem célszerű több karakteres azonosítókat használni. Az azonosító lehet egy betű, két betű, egy betű és egy szám. Az azonosítóban jelölni kell a változótipust is: 

num erikus valós változók azonosítói: A , C2 , DB num erikus egész változók azonosítói: A%, B1% , DD% karakterazonosítók (sztringváltozók): A$ , H5$ , BB$ 

A num erikus változók között az egész változó a m em óriabeli helytakarékosság célját szolgálja, oktatóprogram ban nem szükséges alkalmazni. 

A változók elnevezési lehetőségei, m int láttuk igen tágak, hosszú program számára is elegendő változót lehet adni. Minden programbeli kérdésnél azonban nem szükséges új változót bevezetni a válasz fogadására, csak akkor, ha a választ meg akarjuk őrizni az értékeléshez. Már láttuk, hogy az INPUTnál karakter nélkül le ütött [RETURN] a változó előző értékét tartja meg, ezért az INPUT utasítás előtt egy értékadó utasítással nullázni kell a változót: 

100 A=0:A$="" 

120 input A,A$ 

49

---

<!-- page:52 -->
A kérdező m od ul 

Egy hosszú és sokfelé elágazó program készítője könnyen elkeveredhet a sok változó között, ezért legjobb a változókat úgy elnevezni, hogy az azonosítónak legyen köze a változó várt értékéhez.Pl: 

A BASIC nyelv lehetővé teszi m indhárom változótípusnál indexes változók töm bbé szervezését. Az A(0), A(1)....A(n) változók egy töm bbe rendezhetők, ha a töm bnek előre helyet foglalunk a tárban (10-nél kisebb indexig nem kötelező a helyfoglalás): 

10 DIM A(100), B$(20) 

Ezzel az utasítással helyet biztosítottunk az A(0)...A(100) és a B$(0)...B$(20) indexes változók számára, létrehoztunk két egydim enziós töm böt. A BASIC m egengedi a kétindexes változókat és kétdim enziós töm böket is, így gyakorlatilag kim eríthetetlen a felhasználható változók száma. Az indexes változók oktatóprogram okban ritkábban szükségesek, nagym ennyiségű adattal való számításoknál viszont nélkülözhetetlenek. Egy oktatóprogram beli példát látunk azonban a későbbiekben. 

Minden szám ítógép rendelkezik belső órával, ami bekapcsolástól kezdve működik, két fe n n ta rto tt változó értékévé téve pillanatnyi állását (Commodore gépek): 

- TI valós változó, amely csak olvasható, másodpercenként 60-al nő az értéke, azaz TI/60 a bekapcsolás óta eltelt m ásodpercek számát adja. 

- Tl$ egy hat karakteres sztring, két-két karaktere a digitális kijelzésű órákhoz hasonlóan az órát, percet, m ásodpercet adja meg. Pillanatnyi értékét program ból beállíthatjuk, igy könnyen használható intervallum ok (válaszadási idő) mérésére. 

Az alábbi kis program rész bemutatja, hogyan lehet a válaszadás közbeni időt praktikusan kijelezni Tl$ segítségével: 

A Tl$ "nullázásával" elvesztettük addigi értékét, ezért jó előbb elm enteni a későbbiek m iatt. Az idő másodpercekben kijelzésére alkalmas TI/60 kiíratása' de hogy a válaszra használt időt mutassa , ezért a kijelzett értékből ki kell vonni a kérdés feladásakori értéket. E két m ódszer megvalósítása: 

50

---

<!-- page:53 -->
A **k é r d e z ő** m o d u l 

A másodpercek tö rt részére nyilván itt nincs szükség, ezért használjuk az INT függvényt, amely argum entum ának egész részét adja eredményül. 

A nagyszám ítógépek működtetésére jellem ző a m ultiprogram ozás: több program egyidejű futtatása. Természetesen ez csak trükkel lehetséges, hiszen egyidőben csak egy program futhat, ezért időosztásos módszerrel végzik a m ultiprogram ozást: a gép igen sűrűn váltogatja a futó programokat,s a felhasználó úgy érzi, egyszerre futnak. Többnyire azért van szükség ilyen módszerre, mert a nagygép sebességét nem tudják követni a ki- és bemeneti egységek. Bizonyos mértékig egy m ikroszám ítógép is képes erre a módszerre, így lehet pl. program futás közben állandóan kijelezni az időt. E program megírása nem könnyű, C64-re készen m egtalálható az alábbi ism ert könyv 181. oldalán: 

Angerhausen, Eglisch, Gerits: Tippek és trükkök a Com m odore 64-eshez (DATA BECKER-NOVOTRADE). 

Nagym ennyiségű adattal dolgozó program ok használják a DATA-READ utasításpárt, de oktatóprogram ban is van lehetőség érdekes felhasználásukra. A belső (program on belüli) adatbevitel szervezhető meg az utasításpárral: 

E két program sor eredménye: a$=ablak, b$=ajtó, c$=szék,d$=asztal - azaz a "DATAsorban" felso rolt adatlistát rendeli hozzá a "READ-sorban" felsorolt változókhoz. A DATA utasításokat a programban bárhol elhelyezhetjük, a READ utasítások végrehajtási sorrendje szerint olvassa ki a program az adatokat. Többnyire a program végére szokták írni a DATA-sorokat. Két dologra kell nagyon figyelni: 

- az adatok és a változók száma pontosan egyezzen meg, 

- az egymáshoz tartozó adatok és változók típusa azonos legyen (sztring, numerikus). 

A DATA-READ utasításpárral olyan kérdéseket szerkeszthetünk, melyekben a tanuló gom bnyom ással addig kér újabb és újabb adatokat, amíg rá nem jön a megoldásra: 

51

---

<!-- page:54 -->
A kérdező m odul 

###### 800 data alföldi város,képzőművészet,majolika, porcelán,mérlegek,Hódmezővásárhely,északi város 810 data hegy vidéki,kohászat,Avas-hegy,M iskolc 

E program részlet csak a m űködést mutatja be, de a kérdések és DATA-sorok cseréjével bárm ilyen tantárgyi program felépíthető belőle. Elindítás után egy gom bot m egnyom va újabb adatot ír ki a keresett városról. Ha a tanuló közben rájön a megoldásra, az S betűvel jelezheti, ekkor a program kéri tőle a város nevét (ennek az értékelésével itt nem foglalkozunk). Amennyiben az adatok elfogynak, a program kiírja a keresett nevet, ezzel a tanuló elvesztette ezt a játszmát. A megoldáshoz bekért adatok számát a P változóban gyűjtjük. A 800-810 sorokban vannak a szükséges adatok. Minden adatot vesszővel kell elválasztani, egy adat több szó is lehet: a gép vesszőtől vesszőig olvassa. Akárhány sorba Írhatjuk az adatokat, ha a sor elején ott a DATA, akkor a gép folyam atosan olvassa. Ilyen program ok alkalmasak versenyre, óra alatti jutalom játékra, gyakorlásra, és term észetesen lehetnek egy nagyobb program részei is. 

Foglaljuk össze a kérdés-válasz modul legfontosabb kritérium ait, illetve problém áit: 

- Kérdés egyértelm ű, világos fogalmazása 

- A válasz m egkívánt form ai jegyeinek pontos közlése 

- Felkészítés a nem értelm ezhető válaszokra 

- Billentyűzet puffer beállítása 

- Indexszámok beolvasása 

- A zonosítók korrekt használata 

- Időkijelzés 

**52**

---

<!-- page:55 -->
A válaszelem ző m odul 

###### 7.3. A válaszelemző modul
A tanuló válaszadása nem más, m int egy, vagy több változó értékadása. így a válaszelemző modul feladata lényegében a változó(k) értékének elemzése, az eredm ény regisztrálása, visszajelzés a tanuló számára, és az elemzés eredményének m egfelelő következm ény (továbbirányítás) végrehajtása. 

O ktatóprogram ban leggyakrabban sztringváltozót szokás alkalmazni a tanulói válaszokra, hiszen a válaszok legnagyobb része szöveges. Számadat fogadására is több esetben előnyösebb a numerikus változónál, pl.: 

100 print"Egy m éter hány centiméter?" 

110 input a$ 

120 a= val(a$) 

A 100-as sorban fe lte tt kérdésre a tanuló válasza lehet : 100 , de lehet 100 cm is. Ha az INPUT-ban numerikus változót használunk, akkor utóbbi válasz esetén "REDO FROM START" kiírással addig kéri a gép újra a választ, amíg szintaktikailag helyeset - azaz csak számjegyekből állót - nem kap. A VAL függvény az argum entum aként szereplő sztring kifejezés numerikus értékét számítja ki, az első számként nem értelm ezhető karakterig dolgozva fel a sztringet. így pl.: 

VAL("100 cm") = 100 

Minden számadat bekérésekor ezt a megoldást használva jelentős hibaforrást lehet kiiktatni. 

A számadatok értékelésével kapcsolatban ki kell térni a szám ítógépek számolási pontosságára, m ert kellemetlen meglepetések érhetik ezen a téren a felhasználót. A szám ítógép nem a matematika, hanem az úgynevezett lebegőpontos aritm etika szabályai szerint korlátozott számú számjeggyel dolgozik (kilenccel). A pontatlanság veszélye jelentős, am ikor két igen közeli nagy szám különbségét képezzük, vagy nagy számból nagyságrendekkel kisebb számot vonunk ki : a kilencediken túli értékes jegyek elvesznek. E tulajdonságok m iatt sohasem szabad két numerikus változó, illetve num erikus változó és számadat azonosságát feltételül szabni, csak számítás nélküli esetben: 

Azonosság helyett általában a két számadat különbségének m értékét kell feltételül szabni, legjobb a különbség abszolút értékét használni: 

100 if a b s(a -b )< 0.000001 then print"a=b" 

Az ABS függvény argum entum ának (előjeles szám) abszolút értékét adja, tehát: 

ABS(a-b) = ABS(b-a) 

Term észetesen a program írásakor a várható adatokkal kell kipróbálni a feltételeket a véglegesítés előtt.

---

<!-- page:56 -->
A válaszelem ző m odul 

A válaszelemzés feladata feleletválasztásos kérdéseknél a legegyszerűbb, m ert ekkor csak az általunk m egadott (A,B,C,1,2,3..stb.) válaszlehetőségek fogadására kell a program ot felkészíteni. Az összes többi esetleges választást egyetlen program sorral el lehet "intézni". Egy ilyen részlet a "Kémiai egyenletek írása" című program ból (VORKER): 

Az IF...THEN utasításpárok m indig külön sorban kell legyenek, nem úgy m int a legtöbb BASIC-utasítás, amelyekből kettősponttal elválasztva többet is írhatunk egy sorba helytakarékosság céljából. Egy oktatóprogram ot azonban gyakran érdemes m ódosítani a tapasztalatok alapján, ezért az áttekinthetőség m iatt jobb csak kevéssé töm öríteni. A fenti program 5255-5272 sorait egy sorral helyettesíthetjük az ON utasítás felhasználásával: 

Az ON utasítást követő kifejezés értéke amennyiben 1, akkor a GOTO utáni első sorszámra, ha 2, akkor a m ásodik sorszámra lép, stb. Feleletválasztásos kérdések értékelésében m indig ezt a m ódszert érdemes követni. 

Az önállóan alkotott feleletet igénylő kérdések jelentik a szám ítógép adottságainak igazi kihasználását. Az ilyen kérdéseknek is vannak azonban egyszerű form ái, például a nyelvtanulást segítő szótár, illetve szókikérdező programok. Szótárt helyettesítő program ban a keresett szót kell beírni, szókikérdező programban pedig a kért szó jelentését. Ezekben a programokban különösen fontos a beírandó szavakra vonatkozó form ai utasítás. Természetesen egy ilyen program m ikroszám ítógépen nem helyettesíthet egy igazi szótárt (nagygépen igen), inkább csak a lehetőség érzékeltetésére szolgál az alábbi lista: 

54

---

<!-- page:57 -->
**A v á l a s z e l e m z ő m o d u l** 

A szókikérdező program jó alap lehet a kezdő program író számára, m ert egyszerű kivitelezhetősége, lineáris program felépítése ellenére jól használható a tanításban. 

Fontos a kérdezett szó jelentésének minden elfogadható szinonim áját szerepeltetni a jó válaszok között. Bármilyen más válasz esetén az 5590-es sorra kerül a program . A válaszelem zést a fentihez hasonló esetben lehet egyszerűsíteni a LEFT függvény segítségével (a _*_ bárm ilyen karaktert jelenthet): 

LEFT (A$,4) = fuss, ha A $ = "fuss** * * ..." 

Általánosan: LEFT (A$,X) az A$ sztring baloldalli X számú karakterét adja eredményül, így a program 5560-5580 sorait helyett elég egy sor: 

5560 if left(a$,4)="fuss" then gosub 5800:goto 5600 

E m egoldással minden olyan szó, vagy mondat is jó válaszként értékelődik, am elyiknek első négy karaktere: fuss. Azért elővigyázatosnak kell lenni: egy tréfás kedvű diák beírhatja: "fuss, ha bírsz", s ez is jó válasz lesz! 

Ilyen program okban érdemes a jó és a rossz válasz visszajelzését, illetve a jó és rossz pontok számának növelését egy-egy szubrutinra bízni: 5800 és 5900. 

A s z u b r u t i n a program oknak olyan része, amely a program bármely részéből m eghívva végrehajtódik, majd a program visszatér a m eghívó GOSUB utasítás utánra. Olyan tevékenységet érdemes szubrutinként megírni, amelyiket a program futása közben többször kell teljesen azonos módon használni. A szubrutinok alkalmazásának m ódjáról a gépkönyvek leírják a legfontosabbakat, itt két dologra hívjuk fel a figyelm et: 

- a szubrutin végén m indig ott legyen a RETURN utasítás (nem [RETURN] gomb!), 

- a szubrutin végrehajtása után mindig a GOSUB-ot közvetlenül követő utasításra tér rá a program - ez lehet a GOSUB-al egy sorban is! 

M atem atikusok és hivatásos program ozók gyakran csupa szubrutinból építik fel program jaikat. Ez a struktúráit programozás felé közelítést jelent - amely nem 

**55**

---

<!-- page:58 -->
A válaszelem ző m odul 

elsősorban a BASIC nyelvű program ok lehetősége. A strukturált program ozás röviden annyit jelent, hogy egy program ot teljesen önálló kisebb program okból építünk fel, amelyek szintén önálló alprograrnokból állhatnak. 

Az előző program részletben a jó, illetve rossz válaszok számlálását is a két szubrutin végzi: jv és rv változók értéke nő eggyel-eggyel minden szubrutinhíváskor. A hibaregisztrálásnak ezt a m egoldását csak akkor használhatjuk, ha minden kérdés, illetve minden hibás válasz után hívásra kerül a szubrutin. Általánosabban az a m ódszer javasolható, am ikor a rossz válaszokat magyarázó szöveges sorban helyezzük el a hibapontok számát növelő értékadó utasítást. Természetesen a hiba súlyossága alapján bárm ennyivel növelhetjük a változó értékét. Mivel egy m ikroszám ítógép igen sok változóval tud dolgozni, ezért tetszés szerinti bontásban nyilvántarthatjuk az elkövetett hibákat. A változók elnevezésében itt is célszerű a jelentésre utaló azonosítók használata: HP, H1, H2, RV, stb. 

Az előbbiekhez hasonló program tartalm azhat a hibás válaszokra vonatkozó különböző m agyarázatokat is. Amennyiben e magyarázatokat tartalm azó válaszértékelő m odul nem ágaztatja el több irányba a program ot, lineáris programnak kell tekintsük, hiszen elágazás csak egy-egy modulon belül van. Az ellenőrző, feleltető program ok lehetnek ilyenek de a rossz válaszok magyarázatán keresztül tanítanak is, kisegítő inform ációt adva a kérdés újrafeltevése előtt. 

Néhány esetben numerikus változókat használva több feltételezhető rossz választ lehet "csokorba foglalni", így egyszerűsíteni a program ot. Az illető szaktárgy ism erője tapasztalata alapján el tudja dönteni az azonos m inősítéssel értékelhető hibák dim enzióit: 

A 6080-as és 6090-es sorban nem használható az abszolút érték, m ert a jó dátum nál korábbi, illetve későbbi időpontokat szét kell választani. Még ilyen világos, és a 6030-as sorban tu d a to síto tt válasz-írásm ód esetén is indokolt az évszám sztringkénti bekérése és a num erikus változóvá alakítás (6050-es sor). 

56

---

<!-- page:59 -->
A **v á l a s z e l e m z ő** m od ul 

A gyakorló, korrepetáló program ok igénylik a legtöbb elágazást, a többszörös lépésszámú mellékutakat. Az alábbiakban egy jellem ző program részlet listáját láthatjuk a "Kémiai egyenletek irása" című programból. 

57

---

<!-- page:60 -->
###### A v á l a s z e l e m z ő m o d u l
A program részletben az alábbi m odulokat találjuk : 

- főág kérdező m odul: 270 - 330 

- főág válaszelemző modul: 335 - 500 

- mellékág inform ációs modul: 510 “ 520 

- mellékág kérdező modul: 530 - 540 

- mellékág válaszelemző modul: 545 - 650 

- mellékág inform ációs modul: 680 - 730 

A "gosub 9000" utasítások egy olyan szubrutint hívnak meg, am elyik újra m egm agyarázza az ékezetes betűk használatát. Minden programban érdemes egy ilyen szubrutint használni, és a szöveges választ igénylő kérdések elemzésében gondoskodni az "elfelejtett" ékezetekről (342, 343, 344 és 545-548.sorok). Természetesen ékezethibáért nem célszerű hibapontot adni, bár tanulságképpen egy változóban összegyűjthető az ilyen tévesztések száma. A szubrutint olyan rövidre jó fogalmazni, hogy képváltás nélkül elférjen az újra feladott kérdés "inputjával" 

9000 he=he+1:print"Sajnos nem jól használtad az ékezetes" 

9010 prinf'betűket! Figyelj jobban, ha szükséges" 9020 prinf'nézd meg a táblázatot.":return 

A program részlet sorszámozása láthatóan nem teljesen egyenletes. Általában 10-el növekedő sorszám okat jó használni, m ert így könnyen lehet utólag beszúrni újabb sorokat (a részletben az ékezethibára vonatkozóakat). A C16 és plus/4 gépek RENUMBER parancsával a program befejezése után lehet újrasorszám ozni tetszés szerinti növekm énnyel (a RENUMBER után sem m it sem írva 10-ről indulva 10-esével sorszámoz). Ha program unkat tovább kívánjuk fejleszteni, akkor legalább 10-es növekm ényt érdemes használni az újrasorszámozásban is. A kihagyott sorszám ok term észetesen nem terhelik a gép memóriáját, 64000-ig sorszámozhatunk. 

Az idézett program részlet szerkezetét mutatja az alábbi séma: 

**5 8**

---

<!-- page:61 -->
A **v á l a s z e l e m z ő** m od ul 

Az idézett program részlet szerkezete tulajdonképpen bármilyen tantárgy gyakoroltató, korrepetáló program jának megfelelő. Az új ism eretet közlő, tanító program annyiban tér el, hogy az inform ációs m odulok terjedelmesebbek. Ha jó tanító program ot akarunk írni, akkor az idézetthez hasonlóan - vagy még részletesebben - gondoskodni kell a m enetközbeni ellenőrzésről, az ez alapján történő elágaztatásról, kisegítő inform ációkról. 

A m ikroszám ítógép a program író kezébe adja azt a lehetőséget, hogy több kérdés, feladat eredm ényét, addigi összpontszám ot, kiem elt kritérium -lépés pontszám át is figyelem be vegye a továbbhaladási út kijelölésében: 

Az AND ebben az esetben m int egyszerű "és" fogható fel: ha az AND -el összekapcsolt feltételek m indegyike teljesül, akkor kerül a program a THEN utáni sorszámra. 

**59**

---

<!-- page:62 -->
**A v á la s z e le m z ő m o d u l** 

Az IF...THEN sorok lezárásaképpen sosem szabad elfeledkezni az előre feltételezettektől eltérő - így a program számára érthetetlen válaszokról (460-as és 640-es sorok). M int a program listán látható az ilyen hibákra fenntarthatunk a hiba helyére utaló kétbetűs azonosítójú változókat, míg az egyéb hibákat egy betű-egy szám kom binációjú azonosítóval jelölve a program futtatása után minden egyes kérdésről m egállapíthatjuk az adott válasz m ilyenségét. A minden kérdés minden válaszlehetőségére vonatkozó "hibanyilvántartás" term észetesen csak a program író számára fontos a változtatások, a program fejlesztése céljából. A rendszeres iskolai használat céljára egy ésszerű m értékig össze kell vonni és egy-egy változóba gyűjteni az egyes hibákat (1, h2, h3, h4, stb.). Az értékelésnél egy-egy változó értéke alapján m egfogalm azott részm inősítések után a változók összértéke szerint is kell egy záró m ondatot mondani: 

A tanuló számára adott m inősítés után a program megáll, de CONT paranccsal továbbindítva kiírja a változók értékeit. Itt term észetesen az összes kérdés összes válaszlehetőségére vonatkozó változókat kiírathatjuk - melyek értékeit a program fejlesztése érdekében minden tanuló munkája után érdemes begyűjteni. A program ban is össze lehetne gyűjteni az egymásután dolgozó tanulók pontértékeit - de a gép kikapcsolásakor a változók értékei elvesznek - így jobb papíron gyűjteni az adatokat. 

A tanulói munka értékelésében van legnagyobb jelentősége a stílusnak. A program szem élyessége az, ami a humanizált gép felé vezet. A finom humor, közvetlenség, a partner szem élyiségének tisztelete azok a tulajdonságok, melyek egy pedagógus diákok általi m egbecsüléséhez vezetnek. Mindezeket kiegészítve a szám ítógép következetességével, türelm ével, sikerre szám íthat programunk. A legjobb stílus függ az életkortól, 

**6 0**

---

<!-- page:63 -->
**A v á l a s z e l e m z ő m o d u l** 

ezért szöveges program lehetőleg egy korosztálynak szóljon. Szimulációs, dem onstrációt segítő program okat azonban lehet úgy készíteni, hogy felső tagozaton és középiskolában is alkalmazható legyen. 

A dicséret és a kritika m egfelelő adagolása minden program fontos eleme, m otivációs szerepe lényeges lehet. A m otivációt erősítheti a személyes m egszólítás is, amely m egoldható egy kis pluszmunkával. A következő program részlet a kölcsönös bem utatkozás után becézett keresztnevén szólítja a tanulókat. 

Egy program ozó talán m egbotránkozhat azon, hogy ennyi program sort (tárterületet) ilyen "lényegtelen" célra használunk, de a programírás közben tanulóit szem előtt tartó pedagógus talán nem sajnálja a 100 program sort és a megírására fo rd íto tt félórát! Am ennyiben csak saját osztálya részére készit valaki program ot, akkor nem is lesz olyan hosszú ez a rész. A leggyakoribb 50, esetleg 100 nevet feldolgozva a magyar gyerekek döntő többsége megkapja a becenevet. Ha nincs a listában a beirt név, akkor becézés nélkül szólít a b$- ben tárolt néven a program. Többször is érdemes program közben néven szólítani a tanulót, különösen az elmarasztaló és dicsérő értékelésekben. A 150- és 170-es sorokban fe lte tt kérdést figyelem -elterelőnek szántuk, de az életkort fel lehet használni pl. az elmarasztalásban: 

A válaszelemző modul kivitelezésében az alábbiakra figyeljünk különösen 

- Számadat fogadása, számolási pontosság 

- Áttekinthetőség (IF...THEN-sorok) 

- Minden elképzelhető válasz feldolgozása 

- Szubrutinok alkalmazása 

- Hibaregisztrálás, ékezethibák 

- Értékelés részletesen és összegezve 

- Stílus 

**61**

---

<!-- page:64 -->
Karakteres grafika 

###### 8. Grafika 

Grafikai szem pontból a m ikroszám ítógép intelligens és interaktív rajzeszközként fogható fel. Intelligens, amennyiben a rajzhoz szükséges adatokat saját maga szám íthatja ki (pl. függvények ábrázolása). Interaktív, m ert a felhasználóval fo lyta to tt párbeszéd alapján végezheti a rajzolást, rajzok mozgatását. Az esetek legnagyobb részében - főleg iskolákban - a rajzeszköz kifejezést idézőjelben kell érteni, hiszen csak a képernyőre tud rajzolni, nem lévén nyom tató. Ha lassan is, de terjedni fog a nyom tatók iskolai felhasználása - az egyszerűbb m átrixnyom tatók ára két-három szorosa a m ikroszám ítógépek árainak - szolgáltatásaikat érzékelteti, hogy e könyv ábráinak nagy része is ilyen nyom tatón készült. 

A szám ítógép elsődleges outputja (kimenete) a képernyő, amely egyszínű, hom ogén keretből és az inform ációt hordozó pontrácsból áll. E pontrács a PRIMO gépeknél 192x256, a Com m odore gépeknél 200x320, a TVC-nél 240x512 pontból áll. A képernyőn elhelyezhető karakterek a pontrács 8x8 (Commodore), 6x12 (PRIMO), illetve 10x8 (TVC) pontját foglalják el, ezzel 25 sort és 40 oszlopot (Commodore), 16 sort, 42 oszlopot (PRIMO), illetve a TVC-n maximum 24 sort, 64 oszlopot hozva létre. 

A PRIMO és TVC gépeknél karakterek m egjelenítése m ellett a pontrács bármely pontját is kivilágíthatjuk, azaz rajzolhatunk. A Commodore gépek két alapvető üzem m óddal rendelkeznek: 

- karakteres, vagy alacsony felbontású, 

- bittérképes, vagy nagyfelbontású. 

A karakteres üzemmódban a karakter ROM-ban tárolt, vagy definiált 256 karakter bárm elyike a képernyő 25 sorának 40-40 helyére vihető. 

A bittérképes üzemmódban a 200x320-as képernyő minden pontját külön-külön lehet bekapcsolni és bizonyos korlátozásokkal színezni. E sok pont adatainak tárolása term észetesen jelentősen csökkenti a szabad tárkapacitást. 

A szám ítógép képernyőjén lévő ábrák mozgatása a rajzfilmhez hasonló elven alapszik: a képek gyors egymásutánban változnak, így szemünk folyam atosnak látja. Ez a m egállapítás azonban csak a gépi kódban m egírt programokra igaz maradéktalanul, BASIC-program ból lassúbb a mozgatás. A BASIC-interpreter soronként fordítja, értelmezi a program ot - ez nagyságrendekkel lassúbb m ozgást eredményez, m int pl. a játékprogram okban látottak, vagy a képzett program ozók által készített - igen kevés(!) - grafikus oktató program némely megoldása. 

M ielőtt m ozgásos grafikus program készítéséhez fognánk, dönteni kell az interaktivitással kapcsolatos lehetőségekben. Egy mozgást a felhasználó által nem befolyásolható módon bem utató program helyett jobb az animációs film - más kérdés, hogy programot, vagy rajzfilm et könnyebb-e készíteni. Szerző m indkettőt kipróbálva nyugodt lelkiism erettel ajánlhatja nem interaktív m egoldáshoz a teljes form ai és m ozgatási szabadsággal bíró anim ációs film et. A m ikroszám ítógép grafikai lehetőségeit sok tényező korlátozza, am elyeket még a legképzettebb hivatásos program ozók verejtékes munkájával készült népszerű játékprogram okban is felfedezhetünk. 

A korlátok után nézzük a lehetőségeket. Az ábrák mozgását vezérelheti a program, vagy közvetlenül a felhasználó. Program vezérelte mozgatásnál az interaktivitás a m ozgatás megkezdése előtt a mozgás módjára, irányára, sebességére, stb.-re adott felhasználói 

62

---

<!-- page:65 -->
Karakteres grafika 

kívánságok alapján valósulhat meg. Magasabb szintű az interaktivitás, ha a felhasználó program futás közben joystickkel, vagy kurzorm ozgató billentyűkkel irányíthat valam ilyen mozgást. A kétféle vezérlés természetesen kombinálható is. 

A következőkben először az egyszerűbb karakteres grafikával, majd a bonyolultabb, de többet nyújtó bittérképes grafikával foglalkozunk. 

###### 8.1 Karakteres grafika 

###### 8.1.1. Rajzolás 

A Com m odore gépek sok grafikus karakterrel rendelkeznek, de bárm elyik gépen lehetséges m egfelelő karakterek definiálása - akár grafikus célra is. Figyelembe kell azonban venni, hogy BASIC program mal a karaktereket csak a soroknak és oszlopoknak m egfelelően tudjuk a képernyőn elhelyezni. Emiatt a karakterek mozgatása kissé "darabos", ugráló. 

A Com m odore gépek igen jól összeállított grafikus karakterkészletével (62 karakter!) sok műszaki, technológiai jellegű ábra felépíthető. A grafikus karakterek m egfelelő cserélgetésével mozgást, folyam atot is lehet szimulálni. Az alábbi C64-re készült program két ta rtályt ábrázol, am int az egyik tartályból fogyó anyag a másik tartályban átalakulva jelenik meg: 

63

---

<!-- page:66 -->
Karakteres grafika 

990 stop 

1000 fora=1 to 300:next:return 

A program POKE utasításokkal közvetlenül a képernyőtárba viszi be a karakterkódokat: 

20 - 100 sorok: a két tartály megrajzolása 110 - 130 sorok: felső tartály kezd ürülni 140 : alsó tartályban m egjelenik a term ék 

1000 : lassító ciklus szubrutinja 

A szín m egváltoztatását az alsó tartályban szintén POKE utasítással végezzük: a karakter bevitele után a színtár m egfelelő helyeire beírt színkóddal (140, 190, 240 sorok). A felső tartály folyadékszintjének csökkenését egy karakterhelyen belül négy karakter cseréjével' (képernyő kódjuk: 99-69-67-82) végezzük. Egy sorral lefelé lépéskor az addigi karkterhelyen lévő "folyadékszintet" a SPACE billentyű kódjának (32) beírásával tö rölhe tjü k (160,200 sorok). Minden változás után lassító ciklusra van szükség (GOSUB 1000), különben láthatatlanul gyors lesz a folyam at. 

Az ilyen program ot nógyzetrácsos papíron előre pontosan meg kell tervezni, a négyzetrácsokba beírva a képernyőtár cím eit, s csak ezután írni be a gépbe a sok POKE-utasítást, illetve DATA-sorokat (Id. alább). Az első pillanatra ijesztően sok szám ot tartalm azó lista m egtévesztő: a szerző rövid óra alatt írta ezt a program ot a számolással együtt! A négyzetrácson lévő rajzot el kell tenni, így más Com m odore gépre való átíráskor csak a cím eket kell változtatni: a Plus/4 képernyőtár kezdőcíme: 3072, a G64-é: 1024. Plus/4-re való átíráshoz tehát a POKE utasítások első param éterét kell 3072-1024=2048-al megnövelni. A színtárok kezdőcímei: C64: 55296, Plus/4:2048. 

A 990-es sor azért szükséges, m ert különben az 1000-es sorra jutva a program egy GOSUB (szubrutin-hívás) nélküli RETURN utasítást találva hibát jelez ( STOP helyett END is lehet). Az alábbi ábrák m utatják a program futás néhány fázisának képernyőjét. 

Vannak olyan program ok, melyekben igen sokszor szerepel ugyanaz az utasítás, m int fentiben a POKE. Ilyenkor a DATA-READ utasításpárral célszerű ciklust szervezni az adatok beolvasására. Kezdő program ozó könnyebben megírja a fenti listát, de érdemes törekedni a program ok rövidítésére, töm örítésére, ezáltal gyorsabb is lesz a program futás. Természetesen az ilyen egyszerű program nál nincs jelentősége a rövidítésnek és gyorsításnak, de a program fejlesztés folyam ata m iatt nézzük meg az alábbi listát, am elyik pontosan a fenti program mal megegyező eredm ényt ad. 

64

---

<!-- page:67 -->
K arakteres gra fika 

A 20-40 sorok ciklusa a DATA sorokból beolvassa A és B értéket, a 40-es sor POKE A,B utasítása pedig végrehajtja a rajzolást. A 30-as sor a lassító ciklusokat biztosítja a DATA sorokba írt (0,0) adatoknak m egfelelő helyeken. A 40-es sor észleli az adatsor végét. 

A két lista, vagy a program futás összehasonlítása nem m utat lényeges különbséget a két m egoldás között, de hosszabb, bonyolultabb program oknál már jelentős különbségek mutatkoznak, ezért ahol lehet ilyen ciklusszervezésekre kell törekedni. 

A TVC gépek is rendelkeznek néhány grafikus karakterrel , de könnyen szerkeszthetünk tetszőlegeseket, például a Commodore gépeken megszokottakat. 

###### 8.1.2. Mozgatás 

A karakterek mozgatását lehetővé teszi, hogy a POKE utasításokban a param éterek számok helyett változók is lehetnek. Ciklusszervezéssel folyam atosan változtatva a POKE első paraméterét, a legegyszerűbb mozgatási lehetőséghez jutunk: 

Ebben a kis program ban az [a] változó a C64 egy képernyősorának kezdőcím étől a végéig változik egyesével. A cikluson (70-30 sor) belül POKE utasításokkal az aktuális [a] értékkel m egadott cím re elhelyezzük a m ozgatott karaktert (labda, képernyőkód: 81), de előtte [a— 1] címen egy SPACE-el töröljük az előzőleg odahelyezett karaktert. Az 50 - es sor végzi a lassítást: a felhasználó által választható [b] érték arányos a sebességgel. 

65

---

<!-- page:68 -->
###### Karakteres grafika 

Lehet több karaktert egyszerre mozgatni, de egymásba ágyazott ciklusok estén is egyszerre csak egy FOR...NEXT ciklus van érvényben. Ezért, ha különböző irányú mozgásokat szeretnénk, akkor egy változóból kell m atem atikai műveletekkel létrehoznunk a többféle mozgást: 

E kis program (C16, Plus/4) 20-as sora vízszintesen jobbra, 30-as sora vízszintesen balra, 40-es sora függőlegesen lefelé és 50-es sora átlósan mozgatja a labdát. Az ilyen m ozgatásoknál a törlési cím re kell jobban odafigyelni, néhány próbálkozás gyakran szükséges a sikerhez. 

A több m ozgatott karakter össze is kapcsolható, így mozgó alakzatok hozhatók létre. Ilyen esetben azonban eléggé viliódzó képet kapunk, m ert a BASIC program sebessége olyan, hogy több karakter törlése, újrarajzolása már szemmel észlelhető időcsúszást jelent (gépi kódú program sebessége nagyságrendekkel több, ezért nem viliódzik). Az alábbi lista egy autó alakját m ozgató program C64-re, de az 5-ös sorban FÓR A=3272 TO 3302 ciklushatárokkal C16 és Plus/4 gépen is fut: 

Itt a törlés legegyszerűbb m ódját választottuk: a 10-es sor a ciklusváltozó minden növelésekor a rajzolás előtt tö rli az egész képernyőt. Ilyen sok karakter mozgatásánál a m unkaigényesebb karakterenként! törlés sem ad villódzásm entes képet. A számok írásának egyszerűsítése és%a hibázási valószínűség csökkentése érdekében a négyjegyű számok (képernyőtár címek)- helyett egybetűs változót érdemes használni, még akkor is, ha ez nem ciklusváltozó, m int fent. A rajzok négyzetrácsos papíron való m egtervezését

---

<!-- page:69 -->
Karakteres grafika 

###### könnyítheti az alábbi módszer: 

így könnyebb a cím eket a koordinátarendszerből kiolvasni, a program elején pedig beírjuk: 

10 A=1023 (C64) , vagy 

10 A=3073 (C16 és Plus/4) 

Ekkor POKE a+1,81 utasítás az első sor első karakterhelyére írja a labdát. 

A m ozgatási sebességet az eddigi programokban kétféleképpen kértük be a felhasználótól: 

- a ciklusváltozó növelésében a lépésköz megadásával: 

- 10 input"sebesség:";b 

- 20 f or a=1 to 100 step b 

- a lassító ciklusbeli lépésköz megadásával: 

- 10 input"sebesség:";b 

- 100 f o r i=1 to 1000 step b 

Ez utóbbi esetben kérdezhetnénk azt is, meddig növekedjen a lassító ciklus változója, de ez nem szerencsés megoldás, hiszen így a nagyobb szám jelentené a lassúbb mozgást. 

E sebességadatok bekérésénél - m int minden hasonló esetben - gondoskodni kell a nem m egfelelő adatok kiszűréséről. Ezért itt is javasolt a sztringkénti beolvasás, majd num erikus változóvá alakítás. A lehetséges határértékeket érdemes előre közölni, és utólag is ellenőrizni: 

67

---

<!-- page:70 -->
###### K arakteres grafika 

A viszonylag egyszerű karakteres grafika sokféle szimulációs program elkészítésére ad lehetőséget. A következő program arra m utat példát, hogy a csúcstechnológia bonyolult eljárásainak lényegét is be lehet m utatni egyszerűen. A program egy ipari robot m űködését szimulálja: a kurzorm ozgató billentyűk felhasználásával "betanítjuk" a szám ítógépet, hogy hova tegyen a képernyőn csillagokat, utána akárhányszor ism étli a kézzel vezérelt folyam atot. A képernyőt nevezzük ki munkadarabnak, a csillagokat furatoknak, vagy hegesztési pontoknak - kész a számítógép vezérelte robot. De elképzelhetjük rajzgépnek is, amely az általunk szabadkézzel rajzolt "alkotást" ism ételgeti kérésre. Ezzel a példával arra is akarunk utalni, hogy a szim uláció sokszor lehet olyan általános, ami csak a "csupasz" lényeget mutatja, de könnyen felruházható többféle konkrét "öltözékkel". Jó pedagógiai gyakorlattal és érzékkel eltalálható az optim ális absztrakciós szint. A program listája (C16): 

A program 10-es sora letiltja a billentyűism étlést, a 20-as sorban CLR tö rli a változó töm böt, hogy újra definiálhassuk 50-ben. A 90-es sor a billentyűkód értékét indexes num erikus változóvá alakítja, melynek értékei a ciklus ism ételgetésekor tö ltik fel a lefoglalt töm böt. A 150-es sor minden lenyomásnál kirajzolja a kívánt helyre a csillagot. Am ikor a ciklusváltozó eléri a bekért [h] értékét, a program a 130-as sorban várakozik, majd gom bnyom ásra újabb ciklusban a 150-es sor a változó értékének m egfelelő karaktert állítja elő (kurzorm ozgató vezérlő karakter) és egy csillagot nyom tat. A 160-as 

68

---

<!-- page:71 -->
Karakteres gra fika 

sor a m ár m egszokott lassító ciklus. Természetesen a program felhasználásakor m egfelelő szöveget is kell elébe írni, közölni, hogy csak a kurzorm ozgató billentyűket használja. Ki is lehet szűrni más billentyűk használatát az alábbi részlet betoldásával: 

Az interaktivitás magasabb szintjét valósítjuk meg - és érdekesebb program ot készíthetünk - ha a mozgás a felhasználó által vezérelhető. A kurzorm ozgató billentyűk használatának előnye, hogy semmi egyéb hardver-eszközt nem igényel. A joystickkel való vezérlés hátránya, hogy joystick nélkül nem működik, előnye viszont a 8 irányba való haladás, és a gyerekek szívesebben nyomkodják a botkorm ányt. A joystick em líte tt hátrányát könnyű kiküszöbölni : a program elején megkérdezni, hogy a felhasználó mivel kíván irányítani, s ez alapján elágaztatni a m indkettőt tartalm azó program ot. 

Mindkét megoldás alapja egy ciklus, amelyik állandóan ellenőrzi a billentyűzetet, illetve a joystick állását, és ez alapján kiszámítja a mozgó karakter aktuális koordinátáit. Az alábbi program C16-on m ozgat egy csillagot: 

A 20-as sor megadja a kezdő koordinátákat (képernyő közepe), majd a 50-80 sorok végzik a koordináták átírását. A 40-es sor a lenyom ott billentyű ASCII—kódját adja, ami a Com m odore gépeknél megegyezik: 

|billentyű|ASCII-|kód|
|---|---|---|
|kurzor fel||145|
|kurzor le||17|
|kurzor jobbra||29|
|kurzor balra||157|

A 9 0 -120-as sorokban korlátot szabunk a mozgatásnak, m ert csak a képernyő oszlopés sorszámának engedélyezett tartom ányába (0-39, 0-24) eshetnek a CHAR utasítás paraméterei. A rajzolást és a törlé st a 130-as sor végzi. A CHAR utasítás sztringje tartalm azhat vezérlő karaktereket is, így a csillag előtt, m ögött, alatt és fe le tt 

69

---

<!-- page:72 -->
Karakteres grafika 

**helyeztünk el egy-egy üres** szóközt **(SPACE):** 

Ezáltal **bármerről is** érkezik **a csillag az adott helyre, mind a négy lehetséges** megelőző **pozíciót töröljük. A ciklus állandóan működik, STOP-al lehet leállítani. Egyszerű megoldani, hogy valamelyik billentyű megnyomására álljon meg:** 

**85 if i=32 then end** 

###### Ekkor a SPACE-billentyűvel leállítható a program.
**Lényeges ellenőrizni a működő programot abból a szempontból, hogy valamilyen nem kívánatos billentyű lenyomása zavart okozhat-e. Ebben a programban az IF...THEN sorok csak a kurzormozgató billentyűkre vizsgálnak, tehát bármi mást nyomunk** meg, **továbbhalad a program: a 130-as sor újra kirajzolja az előbbi helyre a csillagot,** majd **kezdődik élőiről a ciklus - vagyis semmit nem észlelünk.** 

**A joystickéi való mozgatásnál a ciklusnak a JOY(1), illetve JOY(2) függvény** (1-es, **vagy 2-es joystick) értékét kell figyelni a C16 és Plus/4 gépeknél. E függvény értékei:** 

**Amennyiben a tűzgombot is lenyomjuk, a fenti értékek 128-al nagyobbak. Az alábbi program a csillag mozgatását végzi:** 

70

---

<!-- page:73 -->
K arakteres gra fika 

A 270-es sorban a betűk jelentése: 

q:<CRSR le > , Q:<CRSR fe l> , í:<CRSR balra> 

A 270-es sor itt hosszabb, m ert 8 lehetséges irányból érkezhet a csillag éppen aktuális helyére: 

A sok IF...THEN sor lassítja program futását, ezért célszerű ON-al helyettesíteni: 

így egy sorral hosszabb lett a program, de gyorsabb, m ert nem kell az összes IF-sort vizsgálni minden ciklusban. A 150-es sor JOY(1) értéke alapján közvetlenül a m egfelelő sorba irányít. 

A Com m odore 6 4 -es gépen valamivel nehezebb a fentiek megoldása, m ert nem ism er a CHAR utasításnak és a JOY függvénynek megfelelőt. A joystick pillanatnyi állását az 56320 (1-es joystick), illetve 56321 (2-es joystick) címek tartalmazzák. A PEEK(56320) értékei: 

Tűzgom b lenyomására 16-al csökkennek a fenti értékek. 

Az alábbi kis program a C64-en az előző programhoz hasonlóan működik. A törlé st és kirajzolást itt a POKE utasítással lehet végezni, aminek egy szépséghibája van: sor végere érkezve az írásnak megfelelően a képernyő másik szélén folytatja mozgását. 

71

---

<!-- page:74 -->
###### Karakteres grafika
Itt is meg lehet akadályozni a nem kívánatos értékeket. A képernyő első és utolsó cím én való túljutást feltétlenül tiltani kell ( 110és 120-as sorok), m ert ellenőrizhetetlenül átírhatjuk a POKE-utasításokkal az egész m em óriát. A sor végi továbbhaladás megakadályozása valamivel nehezebb. Az összes sor végi cím et (48 cím!) fel kell sorolni, és ezekre az esetekre m egtiltani a rajzolást. Szerencsére ciklussal meg lehet úszni sokkal rövidebben: 

Ezzel a megoldással ugyan lelassítjuk a program ot, de a kép bal, vagy jobb szélét egy betűköznyire m egközelítve nem engedi a rajzolást, hanem m egállítja. 

A TVC gépeken hasonlóan írható meg ez a program, a CHAR utasítást a PRINT A T-vel helyettesítve: 

Már em lítettük, hogy a sok IF...THEN sor lassítja a program futását. A C16 és Plus/4 gépek BASIC-je ism eri az INSTR függvényt: 

INSTR (< sztrin g 1 > ,< s z trin g 2 > ) 

**72**

---

<!-- page:75 -->
Karakteres gra fika 

értéke megadja, hogy a < sztring 2 > a < sztring 1 > -n e k hányadik karakterén kezdődik (ha < sztring 2 > nem része < sztring 1 > -n e k, akkor 0 az értéke). A csillagot kurzorm ozgatókkal vezérlő program ot helyettesíthetjük az alábbival a 130-as sorig: 

Az a$ sztring a kurzorm ozgató billentyűk összesét tartalmazza, és a 40-es sor aszerint irányít, hogy a$ értéke hányadik karakterének m egfelelő billentyűt nyom tuk meg. A koordináták új értékeit megadó sorokban egyúttal ki is szűrjük a nem m egengedett értékeket (eredetiben 50-120 sorok). Ez a program azt a lehetőséget villantja fel, hogy apró fogásokkal lehet fejleszteni, gyorsítani egy program ot - a konkrét esetben elég gyors az első megoldás is. 

A karakteres grafika könnyen m egismerhető, és jól használható program okra ad lehetőséget. A karakterek megfelelő m ódosítását elvégezve tetszés szerinti m ozgatásokat tartalm azó szimulációs és játékprogram ok készíthetők. A karakteres grafika nagy előnye a pontgrafikával szemben gyorsasága: BASIC program m al is m egfelelő sebességű mozgásokat hozhatunk létre. 

73

---

<!-- page:76 -->
P ontgrafika 

###### 8.2. Pontgrafika
A nagyfelbontású, vagy bittérképes grafikát legegyszerűbben - magyarosan - pontgrafikának lehet nevezni, hiszen a teljes képet pontokból kell megalkotni. A Com m odore gépeken ennek az üzemmódnak két fajtáját használhatjuk: 

1. Standard (nagyfelbontású) bittérképes mód 

2. Többszínű bittérképes mód 

Az elsőben a képernyő 200x320 pontot tartalm az az alábbi koordinátarendszer szerint: 

Ebben az üzemmódban csak két szint lehet használni, a bittérkép tárolása még így is 8 kilobyte helyet foglal. 

A többszínű bittérképes üzemmód négy szín használatát teszi lehetővé annak az árán, hogy a vízszintes felbontás felére csökken. A megfelelő koordinátarendszer: 

A Com m odore 64 BASIC-je (BASIC V2) sajnos nem tartalm az grafikus utasításokat, így a grafikus üzemmód használata segédprogram nélkül igen nehéz, nem kezdő program ozóknak való feladat. A 8.2.3. fejezetben kitérünk az ilyen segédprogram okra és az úgynevezett sprite-üzem m ódra, amely a C64 egyedi lehetősége, viszonylag könnyen program ozható. 

A C16 és a Plus/4 BASIC-je (BASIC V3.5) közvetlenül tám ogatja a grafikus üzem m ódok használatát. E gépek grafikus üzemmódban lehetőséget adnak az osztott képernyőre: a grafikus képernyő alsó ötödét karakteresen használhatjuk. Ez a lehetőség oktatóprogramoknál nagyszerűen használható a rajz m elletti közlésekre, kérdésekre a m egszokott utasításokkal (PRINT, INPUT, GET, stb.). Az üzemmódok kiválasztását a GRAPHIC a,b form ájú utasítással végezhetjük. Az első [a] paraméter 0 -4 között lehet, jelentése: 

- 0: karakteres üzemmód 

- 1: nagyfelbontású grafika 

- 2: nagyfelbontású grafika, osztott képernyő 

- 3: többszínű grafika 

- 4: többszínű grafika, osztott képernyő 

74

---

<!-- page:77 -->
P on tgrafika 

A m ásodik [b] param éter 0 vagy értékű lehet: ha 1, akkor tö rli az előző grafikus képernyő tartalm át, ha 0, akkor az előző tartalom m al jeleníti meg. Amennyiben nem írunk m ásodik paramétert, akkor 0-nak veszi, vagyis megmarad az előző tartalom . A grafikus képernyő törlése nem lehetséges a [CLR] gombbal, vagy a PRINT"<CLR>" utasítással - ezek csak a karakteres képernyőt törlik, osztott képernyőnél a karakteres alsó részt. A grafikus képet tö rli a m em óriából a GRAPHIC CLR utasítás (parancs is lehet), míg az SCNCLR törli az üzemmódnak megfelelő teljes képernyőt (grafikus és karakteres részt is). 

Jól használható program ban a GRAPHIC 0 utasítás, amely törli a grafikus képernyőt, de a m egfelelő m em óriát nem, azaz később a GRAPHIC utasítás második param éter nélküli (vagy =0) alakjával visszahozható az előző grafikus képernyőtartalom . 

A PRIMO gépek egy üzem m ódot használnak: egyszerre m egjeleníthetők karakterek és grafikus ábrák, rajzok minden korlátozás nélkül. A grafikus funkciót két utasítás valósítja meg: 

SET(x,y) : a képernyő x,y koordinátájú pontját bekapcsolja RESET(x,y): az x,y koordinátájú pontot kikapcsolja 

A PRIMO képernyőjének megfelelő koordinátarendszer: 

A koordinátarendszer ilyen beosztása jobban megfelel az iskolában tanultaknak. Más grafikus utasításai nincsnek a PRIMO BASIC-jének, ezért a rajzolás hosszadalmasabb, m int a C16-on. A PRIMO programokban bizonyos rajz-elem eket (kör, egyenes,stb) elkészítő rutinokkal lehet pótolni a C16 grafikus utasításait. 

A TVC gépeknek három üzemmódja van, mindháromban karakterek és rajzok is m egjeleníthetők. A koordinátarendszer beosztása olyan, hogy m indegyik üzemmódban azonosan használhatjuk, a gép átszámítja : 

Az üzem m ódok a használható színek száma szerint: 

1. Kétszínű üzemmód. 

Beállítása a GRAPHICS 2 utasítással történik. Ekkor 24 sorban, soronként 64 karakter jeleníthető meg, illetve 240x512 képpont címezhető, a függőleges koordináták 4-el, a vízszintesek 2-vel osztódnak. Ekkor csak két szín (háttér és írás) használható. 

75

---

<!-- page:78 -->
P ontgrafika 

2. Négyszínű üzemmód. 

   - Beállítása a GRAPHICS 4 utasítással lehetséges: 24 sorban, soronként 32 karakterhelyet, illetve 240x256 képpontot tartalm az a képernyő. A koordináták osztója függőlegesen és vízszintesen Is 4. 

3. Tizenhatszínű üzemmód. 

Beállítása: GRAPHICS 16. Ekkor 24 sorban soronként 16 karakter, illetve 240x128 képpont jeleníthető meg. A koordináták osztója függőlegesen 4, vízszintesen 8. 

A JVC rendszerének az a nagy előnye, hogy a koordináták értékeit bármely üzem m ódban azonosan adhatjuk meg, pl. a képernyő középpontja mindig az (511, 479) koordinátapárral adható meg. A grafikus utasításkészlet a PRIMO gépekéhez hasonló: A PLOT utasítással lehet pontokat, illetve vonalakat rajzolni, minden egyéb rajzot e pontokból és vonalakból kell felépíteni. 

###### 8.2.1. Rajzolás 

Rajzolás szem pontjából a PRIMO utasításkészlete a legegyszerűbb: SET, RÉSÉT. Pontokat elhelyezni a SET utasítással könnyű, azonban minden ábrát pontokból kell felépíteni, s ez már munkaigényes. A SET és RESET utasítások paraméterei lehetnek változók, így ügyes ciklusszervezésekkel jelentősen felgyorsíthatjuk a vonalak (=pontsorok) rajzolását. Húzzunk egy vízszintes egyenest a képernyő közepén! Az egyesnes szakasz kezdőpontjának koordinátái: 0,95 , a végpont koordinátái: 255,95. Láthatjuk, hogy az egyenesszakasz rajzolásához az x-koordinátát kell 0 -tó l 255-ig növelni, tehát a program: 

30 next x 

Ha nem vízszintes, vagy függőleges egyenest szeretnénk rajzolni, akkor nyilván m indkét param éternek változnia kell. Egyszerre azonban csak egy ciklus lehet érvényben, tehát a labdam ozgató program hoz hasonlóan matematikai m űvelettel kell egy ciklusváltozóból kialakítani a m egfelelően változó koordinátákat. A bal felső sarokból induló átló programja: 

20 y= 191-x*191/255 

30 set(x,y) 

40 next x 

Mivel itt az y-koordinátának a m axim um tól kell csökkennie (felső sarok!) ezért a kivonás. x-koordinátából az y-koordinátát a képernyő méretarányának m egfelelő szorzással kaphatjuk: <*, 

y = x*191/255 x = y*255/191 

Ha a két koordinátát nem arányosan kívánjuk változtatni, akkor term észetesen a szorzótényező más lesz. Cseréljük a 20-as sort az alábbira: 

20 y= 191- x * 191/510 

M ost x értéke az előzőnek csak fele, tehát y-koordináta értéke 191-től nem 0-ig, hanem 95 -ig fog csökkenni, azaz a bal felső sarokból a jobb képernyőoldal közepéig tart az egyenesszakasz. 

76

---

<!-- page:79 -->
P ontgrafika 

A m atem atikában kevéssé járatos olvasó számára leírunk egy olyan szubrutint, amely a program ba írva bárm ikor m eghívható egyenesszakaszok rajzolására. Az első sorokban megkérdezi a rajzolandó szakasz kezdő és végpontját, valam int a lépésközt (1=1 fo lya m a to s vonal, l> 1: szaggatott). 

Ez a rutin ugyanúgy végzi a rajzolást, m int az előtte látott egyszerű példák, csak általánosan lett megfogalmazva. 

Körök rajzolása nem nélkülözheti a polárkoordináták ismeretét. Ezért erre a célra is közlünk egy általános szubrutint, amely matematikai ism eretek nélkül, teljesen mechanikusan is nyugodtan használható: 

A kör rajzolását a 50-90 sorok végzik. Ellipszis rajzolásához a koordináták arányait kell m egváltoztatni. Vízszintesen elnyúlt ellipszist kapunk az x-koordináta u—tói jobban eltávolodó értékeivel, pl.: 

60 x=u+2*r*sin(a) 

Függőlegesen nyújtott ellipszishez az y-koordinátát kell hasonló m ódon változtatni: 

70 y=y+2*r*cos(a) 

Körívet is rajzolhatunk az 50-es sor változtatásával: 0 - 6.28 a teljes kör, 0 - 3.14 félkört rajzol felülről indulva, az óram utató járásának irányába haladva, stb. 

Besatírozott ábrák több egyenes egymás mellé rajzolásával készíthetők. Az alábbi program részlet a "Titrálás" cimű program ból egy büretta és az alatta lévő pohár rajzolását végzi el (m ellette a rajz): 

10 f o r p=238 to 247 

20 f o r r=80 to 180 

77

---

<!-- page:80 -->
P ontgrafika 

A 10-es és 20-as sor két ciklusváltozót ad, ezek alapján rajzol a 30-as sor. Term észetesen egyszerre csak egy ciklus fut: először a belső ciklus (r), majd a külső ciklus (p) - így a kitö ltö tt büretta egymás mellé rajzolódó vonalakból épül fel. 

A SET, RESET utasítások paraméterei, vagyis a koordináták (x,y) értelem szerűen csak egész számok lehetnek. A fenti programokban azonban több helyen is a program m al szám oltattuk ki a koordinátákat, s a számítás eredménye ritkán egész szám. Az egész számmá alakítás könnyű az INT(a) függvény segítségével, de a gépek autom atikusan elvégzik ezt az átalakítást, azaz pl. 

45.875 - bői 45 , 

-12.325 - bői -13 lesz, am ikor grafikus utasítás paramétereként szerepel. A PRIMO gépek azonban nem tudják értelm ezni a negatív koordinátákat, csak a képernyő látható részére szabad címezni,^különben hibajelzést kapunk (Commodore gépeknél m egengedett a negatív érték). 

A TVC gépek PLOT utasítása után több koordinátapárt felsorolhatunk. Az összetartozó párok között vessző kell legyen, az egyes koordinátapárokat is vesszővel választva el pontokat rajzol, pontosvesszővel elválasztva viszont egyenessel köti össze a pontokat, gy a képernyőátló: 

PLOT,0,0; 1023;959 

78

---

<!-- page:81 -->
P ontgrafika 

A képernyő közepére rajzolt 100 egység sugarú kör programja: 

10 r=100:u=511:v=479 

20 fo r a=0 to 6.28 step 0.02 

30 x=u+r*sin(a) 

40 y=u+r*cos(a) 

50 plot,x,y; 

60 next a 

Lehetőség van többféle szaggatott vonal rajzolására, melyeket a gépkönyv m intái alapján a SET STYLE utasítással állíthatunk be. Zárt alakzatok kifesthetők a PAINT utasítással: 

70 plot,511,479,paint 

Ez a program sor a m egrajzolt kört befesti. A PRIMO-nál látott bürettát rajzolja m |g az alábbi program: 

A 90-es sor a kifestés színét állítja be (Id. 8.3. fejezet) 

A Com m odore 16 és Plus/4 gépeinek BASIC-nyelve több grafikus utasítással segíti a program ozót. Könyvünk ugyan nem akarja pótolni a BASIC-tankönyveket, de az o kta tó - program ok szem pontjából legfontosabb grafikus utasítások használatának rövid áttekintése nélkülözhetetlen. A nagyfelbontású és a többszínű üzemmódban azonosan használhatók a grafikus utasítások, csak a képernyő vízszintes felbontásának (x-koordináta) különbségére kell ügyelni. E gépek jó tulajdonsága, hogy a képernyő méretén túlm u ta tó koordináták megadása esetén nem jelez hibát, de a rajzból csak a képernyőterületre eső rész fog látszani. Az utasítások első paramétere (a) a nagyfelbontású üzemmódban csak 0 vagy 1 lehet (törlés vagy rajzolás), többszínű üzemmódban 2 és 3 is lehet, amivel a lehetséges színeket állíthatjuk be. A legfontosabb utasítások: 

###### COLOR
A színek beállítására szolgál, parancs módban is (pl. programírás előtt). 

COLOR a,b,c : a-val a színtípust (0-4), b-vel a szint (1-16), c-vel a színerőt (0-6) állíthatjuk be. Az első paraméter (a) értékeinek jelentése: 

- 0 : háttér színe 

- 1 : írás színe 1. 

- 2 : írás színe 2. 

- 3 : írás színe 3. 

- 4 : keret színe 

79

---

<!-- page:82 -->
P ontgrafika 

Nagyfelbontású üzemmódban csak az első írás-szín jelentkezik, többszínű üzemmódban a további utasítások első paramétere dönti el, hogy a COLOR-ral m egadottakból m elyik kerül használatra. Érdekes lehetősége ennek az utasításnak, hogy az előzőleg m egrajzolt képen is m egváltoztatja a színeket egy új COLOR utasítás. 

###### DRAW 

Pontok, vonalak rajzolására alkalmas. 

DRAW a,x,y : az (x,y) koordinátákkal pontot rajzolja) a COLOR utasításban m egadott színt jelenti (ha a=0, akkor töröl!) 

DRAW a,x,y TO u,v : egyenes vonalat húz (x,y) és (u,v) pontok közé. 

DRAW a TO x,y TO u,v TO ... : a grafikus kurzor aktuális pozíciójától (x,y), onnan (u,v), stb. pontig húz egyenest. Az aktuális pozíció mindig a legutolsó rajzolt, vagy tö rö lt pont. A grafikus kurzor pozíciója be is állítható a LOCATE x,y utasítással. 

DRAW a,x,y to l;f : (x,y) pontból (I) hosszúságú szakaszt rajzol a függőlegestől jobbra (f) fokkal (I és f között pontosvessző van!). A paramétereket ciklusban változtatva nagyon érdekes rajzokat hozhatunk létre. 

###### BOX 

###### Elforgatható és kifesthető téglalapok rajzolására alkalmas. 

BOX a,x,y,u,v,f,s : olyan téglalapot rajzol, melynek bal felső sarka (x,y), jobb alsó sarka (u,v) koordinátájú pontoknál van, és ezt a téglalapot középpontja körül az óram utató járásával megegyező irányba (f) fokkal elforgatja. Ha s=1 akkor be is satírozza, s=0 esetben csak a körvonalakat rajzolja. Az alábbi három program sor eredm ényét m utatja az ábra: 

20 box 1,10,10,30,50 

30 box 1,60,10,80,50,45 40 box 1,140,10,160,50,135,1 

###### CIRCLE 

Sokoldalú, bonyolult paraméterezésű utasítás: kört, ellipszist, iveket, sokszögeket rajzol, elforgat. 

CIRCLE a,u,v,r : (u,v) középpont körül (r) sugarú kört rajzol. 

CIRCLE a,u,v,r,p,bf,jf,f,sz: olyan ellipszist rajzol, melynek középpontja (u,v) vízszintes tengelye (r), függőleges tengelye (p) hosszúságú, középpontja körül (f) szöggel van elforgatva. Lehet csak egy ívdarabot rajzolni, ekkor (bf) és (jf) az ív végpontjainak fü g gőlegestől m ért bal, illetve jobboldali szögtávolságai. Az (sz) paraméter megadása esetén az ellipszis középpontjától (sz) szögtávolságra lévő pontokat rajzolja meg és egyenesszakasszal köti össze. Az alábbi sorok rendre kört, elforgatott ellipszist, negyed körívet, három szöget, négyzetet, hatszöget, nyolcszöget rajzolnak. 

> 10 circle 1,22,22,20 

> 20 circle 1,60,30,10,25,,,45 

> 30 circle 1,90,30,20,25,0,90 

> 40 circle 1,130,30,20,,,,,120 

80

---

<!-- page:83 -->
P on tgrafika 

50 circle 1,180,30,20....90 60 circle 1,230,30,20....60 70 circle 1,270,30,20,,,,,45 

A program futás eredménye: 

###### PAINT
Zárt idom ok kifestését végző utasítás. 

PAINT a,x,y,m : az (x,y) pontot magában foglaló zárt idom belsejét festi ki (a) színtípusnak megfelelően. A festés a vonalig tart, ha m=0 és a vonalat is festi, ha m=1. 

A grafikus utasításokban vannak elhagyható paraméterek, ilyenkor helyüket vesszővel kell jelölni, és a gép az úgynevezett alapértelmezéssel számol: 

a (színtípus) alapértelmezése: 1 (rajzolás) 

f (elforgatás) alapértelmezése: 0 (nincs elforgatás) 

s (satírozás) alapértelmezése: 0 (nincs satírozás) 

p (ellipszis tengelye) alapértelmezése: r (kör) 

bf (ív szögtávolság) alapértelmezése: 0 

jf (ív szögtávolság) alapértelmezése: 360 (teljes kör, ellipszis) 

sz (szögtávolság) alapértelmezése: 2 (360/2 = 180-szög, azaz kör, ellipszis) 

Helykoordináták elhagyásakor az aktuális kurzorpozíciót veszi figyelem be a gép. 

A grafikus utasítások m indegyikére látunk példát a továbbiakban. Az alábbi lista összehasonlítás céljából a már látott bürettát rajzolja meg C16-on: 

A Com m odore 64-es gép közism ert segédprogramja a SIMON'S BASIC, amely m integy 100 új utasításával nagyszerűen kibővíti a C64 lehetőségeit. Grafikus utasításai hasonlítanak a BASIC V3.5-éhez (fentiek). A program kazettán és lemezen is "terjed", szerző tapasztalatai szerint sajnos hibás m ásolatok és hibás felhasználói leírások is (1987-ben

---

<!-- page:84 -->
###### P ontgrafika 

végre m egjelent egy részletes leírás: Plenge-Szczepanowsky SIMON'S BASIC, DATA BECKER - NOVOTRADE). A be töltött program RUN-nal elindítva rövidesen bejelentkezik, ezután írhatjuk a régi és az új utasításokat is tartalm azó program okat. Természetesen az így írt program ok felhasználása előtt m indig be kell tölteni és elindítani a Simon's Basic-et, s csak utána tölteni be a saját program ot. E kis kényelm etlenségért bőségesen kárpótol a C16 és Plus/4 grafikáját meghaladó utasításrendszer. Az oktatóprogram ok szem pontjából legfontosabb utasítások röviden: 

COLOUR ■ 

A háttér (sh) és a keret (sk) színét állítja be a színkódok értékeivel (0-15): 

COLOUR sh,sk 

###### HÍRES 

Beállítja a nagyfelbontású képernyőt: 

HÍRES sp,sh : az írás színe (sp) és a háttér színe (sh). 

###### MULTI 

A többszínű üzem m ódot és színeit állítja be. 

MULTI s1,s2,s3 : e három színnel lehet rajzolni. 

###### REC 

Téglalap rajzolására alkalmas. 

REC x,y,a,b,pl : olyan téglalapot rajzol, amelynek bal felső sarka (x,y), jobb alsó sarka pedig (x+a,y+b) koordinátájú pontoknál van. A (pl) paraméter az úgynevezett p lo t- typ (rajzolási mód), amelynek minden további utasításban az alábbi a jelentése: 

Nagyfelbontású üzemmódban: 

0 : törlés 

1 : rajzolás 

2 : invertálás (írás és háttér színét felcseréli) 

Többszínű üzemmódban: 

0 : törlés 

1 : s 1 színnel rajzol (MULTI utasításból) 

2 : s2 színnel rajzol 

3 : s3 színnel rajzol 

4 : invertálás (háttérszíh inverze s3, s1 inverze s2, s2 inverze s1, s3 inverze a háttérszín) 

###### PLOT 

Pontok rajzolására szolgál. 

PLOT x,y,pl : az (x,y) koordinátájú pontot (pl) szerint állítja be. 

82

---

<!-- page:85 -->
P on tgrafika 

###### LINE 

Egyenesszakaszt rajzol. 

LINE x,y,u,v,pl : az (x,y) és (u,v) koordinátájú pontokat köti össze. 

###### CIRCLE 

Kör és ellipszis rajzolására alkalmas. 

CIRCLE x,y,r,p,pl : (x,y) középpontú, (r) vízszintes, (p) függőleges tengelyű ellipszist rajzol. Kört kapunk, ha r=p 

###### ARC 

Ívek és sokszögek rajzolására alkalmas. 

ARC x,y,bf,jf,i,r,p,pl : az (x,y) középpontú, (r) és (p) tengelyű ellipszisből rajzol olyan ívet, m elyet a függőleges tengelytől balra m ért (bf) és jobbra m ért (jf) szögek határoznak meg. Az ellipszis úgy áll össze pontokból, hogy először a (bf) szöghöz tartozó pontot rajzolja a gép, majd a (bf+i), (bf+2i), stb. szögekhez tartozókat, majd a pontokat egyenesszakaszokkal köti össze. Minél kisebb (i), annál "szebb" az ellipszis. Nagyobb (i) értékekkel sokszögeket rajzolhatunk (r=p, azaz kör esetén szabályos sokszögeket). 

###### PAINT 

Zárt alakzat belsejét festi ki. 

PAINT x,y,pl : (x,y) pontból indulva fest a határoló vonalakig. 

###### BLOCK 

K ifestett téglalapot rajzol. 

BLOCK x,y,u,v,pl : az (x,y) bal felső sarkú és (u,v) jobb alsó sarkú téglalap minden pontjára érvényesíti (pl) hatását. 

###### ROT 

A ROT után DRAW utasítással rajzolt alakzatot forgatja és nagyítja. 

ROT r,s : az alakzatot r*45 fokkal forgatja el a DRAW utasításbeli kezdőpont körül, (r) lehetséges értékei: 0 - 7. A nagyítás mértéke : (s)-szeres. 

###### DRAW 

Érdekes rajzolási mód, a ceruza papíron siklását utánozza. 

DRAW < sztrin g> ,x,y,pl : az (x,y) ponttól indulva a sztringben lévő karakterek által je lö lt irányba halad és/vagy rajzol. A sztring összesen 74 karaktert tartalm azhat, melyek az alábbiak lehetnek: 

- 0 : kurzor jobbra 

- 1 : kurzor fel 

- 2 : kurzor le 

- 3 : kurzor balra 

- 5 : pont és kurzor jobbra 

- 6 : pont és kurzor fel 

83

---

<!-- page:86 -->
P ontgrafika 

- 7 : pont és kurzor le 

- 8 : pont és kurzor balra 

9 : a rajzolás befejezése 

A DRAW utasítás hatása csak egy előzetes ROT utasítás után lesz látható - term észetesen a ROT utasításban a forgatás és nagyítás nem kötelező, ROT 0,1 változatlanul hagyja az alakzatot. 

M int láthattuk, a Simon's Basic grafikus utasításai valamivel egyszerűbbek, m int a BASIC V3.5 tö m öríte tteb b és így kevesebb utasítása - de nagyobb lehetőséget biztosítanak. Az alábbi rövid program illusztrálja e lehetőségeket: 

A program 10-es és 20-as sora beállítja a többszínű üzem m ódot és színeit, majd az 50-es sor nagyfelbontású üzem m ódot állít be. A 30-as és 60-as sor azonos koordinátákkal rajzol egyenest (színük más), ezen összehasonlíthatjuk a kétféle grafikus m ódot. A 9 0 -1 10-es sorok három eltérő színű ellipszist rajzolnak. A 140-180-sorok különböző színű ívdarabokból rajzolnak egy ellipszist, majd bele egy kitö ltö tt téglalapot. A 200-250 sorok a DRAW és ROT hatását mutatják, a 260-as sor besatírozza az ellipszis téglalap által szabadon hagyott területét másik színnel. A 140-260 sorok 

84

---

<!-- page:87 -->
P ontgrafika 

###### eredm ényét m utatja az ábra: 

A program 280-as sora újra nagyfelbontású képernyőt állit be, a további sorok egy kört és a bele írható szabályos hatszöget, illetve négyzetet rajzolják meg. Kinyom tatásnál a rajzok arányai torzulnak a nyom tató soremelésének megfelelően: 

O ktatóprogram ok ábráinál fontos a m egfelelő szövegek elhelyezése. A PRIMO és TVC gépeknél csak egyféle képernyő van, amelyen rajzok és karakterek is elhelyezhetők az inform ációs m odulnál látott kiíratási módokkal. A Commodore gépek grafikus üzem m ódjaiban nem ilyen egyszerű a helyzet. A C16 és Plus/4 vágott képernyő esetén az alsó öt sort karakteresen használja, így ott a m egszokott módon lehet kommunikálni. Bevihetünk azonban a grafikus képernyőterületre is karaktereket a CHAR utasítással: 

CHAR a,x,y,<sztring>,m 

(a) jelű színnel (0-3 többszínű, 0-1 nagyfelbontású üzemmódban) (x) oszlop, (y) sorszámmal kezdődően kiírja a < s z trin g > karaktereit, (m) alapértelmezése: 0, normál írás, ha m=1, akkor inverz írás. 

E gépek a CHAR utasítással csak a nagybetű/grafikus karakterkészletet tudják használni, ha kisbetűket és ékezetes betűket, vagy definiált karaktereket szeretnénk a grafikus képernyőre íratni, akkor a megfelelő karakterképek helyét közölni kell a géppel. A tár $02E4 (740) címe tartalmazza a megfelelő m utatót, ami bekapcsolás után $D0 (208), vagyis a karakter-ROM kezdőcímének felső byte-ja. A kisbetűs karakterkészlet $D400 címen kezdődik, ennek felső byte-ja $D4 (212), tehát ezt az értéket kell beírni $02E4 címre. Az átírás m onitorban és BASIC-ben is lehetséges. BASIC-ben (a program elején): 

10 POKE 740,212 

Amennyiben m ódosított karakterkészletet helyeztünk el egy 4k-s (2k-s) blokkban, akkor term észetesen a m egfelelő kezdőcím felső byte-ját kell beírni. 

85

---

<!-- page:88 -->
P ontgrafika 

A Sim on's Basic változatosabb lehetőséget biztosit a C64-nek feliratozásra két utasítással: 

CHAR x,y,k,pl,n 

Az (x,y) koordinátájú pontból indulva jobbra és lefelé elhelyezi a (k) karakterkódnak m egfelelő karaktert függőlegesen (n)-szeresre nagyítva (n: 1-8). 

TEXT x,y,<sztring>,pl,n,i 

Az (x,y) koordinátájú pontból indulva jobbra, lefelé elhelyezi a < s z trin g > karaktersorozatot. Itt (n) a függőleges nagyítás mértéke (1-7), (i-8) a karakterek közötti pontközöket jeleni. Amennyiben i=8, akkor a szokásos módon egymás mellé íródnak a karakterek, ha i=16, akkor egy-egy szóköz kerül közéjük (i=12: fél szóköz, stb.), ha i< 8 , akkor egymásba íródnak a karakterek. Az alábbi rövid program eredm ényét m utatja az ábra (tényleges méretben): 

Az eddigiekből látható, hogy a pontgrafika segítségével tetszőleges rajzok, Com m odore és TVC gépeken a valóságot közelítő színes képek is létrehozhatók. A program ok futtatását összehasonlítva egy "profi" játékprogram m al, az is világos, hogy részletgazdag, finom képekhez a BASIC lassú, ilyeneket csak gépi kódban, esetleg jó grafikai segédprogram m al érdemes tervezni. Oktatási célból azonban a jelenségek lényegét kell ábrázolni, szim ulálni - ezért általában elegendő a leegyszerűsített, kevésbé valósághű rajz. A dolgok term észetes m ivoltának bemutatása nem a szám ítógép feladata, erre szolgálnak a diaképek, filmek, videofelvételek - am ikor pedig lehetséges, a valódi bemutatás. 

86

---

<!-- page:89 -->
P on tgrafika 

###### 8.2.2. Mozgatás 

A rajzok mozgatása történhet a karakterek mozgatásához hasonlóan (PRIMO, TVC), de egyes gépek alapvetően más lehetőségeket is kínálnak (pl. a C64 sprite—jai: következő fejezet). 

A C16 és Plus/4 utasításrendszerében a GSHAPE, SSHAPE utasításpár segíti a m ozgatást, illetve a rajzok ism étlését, többszörözését: 

SSHAPE A$,x,y,u,v, 

A$ sztringváltozóban tárolja az (x,y) bal felső, (u,v) jobb alsó sarkú téglalap alakú képernyőterület tartalm át. Mivel a sztringáltozók maximális hossza 255 karakter, ezért a tárolható terület nem lehet bármekkora, de a mozgatás sebessége érdekében is a lehető legkisebb terület tárolására kell törekedni. (u,v) koordináták elhagyhatók, ekkor a grafikus kurzor helyzete határozza meg a téglalap jobb alsó sarkát. 

###### GSHAPE A$,x,y,m 

Az SSHAPE utasítással A$ sztringáltozóban tárolt téglalap alakú képet másolja vissza, bal felső sarkát (x,y) koordinátájú pontba helyezve. A másolás m ódját (m) értéke határozza meg. Ha a másolandó terület egy pontjának értéke (a), az új terület m egfelelő pontjának értéke (b), akkor a mód szerint az új érték a következő (bináris, tehát a,b értéke: 0 vagy 1): 

mód(m) új érték 0 a (egyszerű másolás) 1 1-a (inverz) 2 a OR b (logikai vagy) 3 a AND b (logikai és) 4 a EOR b (logikai kizáró vagy) 

Az (m) elhagyható, alapértelmezése: 0. 

A két utasítás egyszerű alkalmazásához elég annyit tudni, hogy m=0 esetén kirajzolja a kívánt helyre a téglalap alakú képet, m=1 esetén inverzét rajzolja, m=4 esetén pedig tö rli az o tt lévő azonos képet. 

Itt kell kitérnünk a fenti logikai operátorokra. Az AND és OR egyszerűen és praktikusan használható feltételek összekapcsolására, szó szerint a magyar 'és' 'vagy' hétköznapi jelentésének megfelelően: 

IF A=B AND C=D THEN PRINT "JÓ" 

A program sor akkor írja ki a "JÓ "-t, ha A=B és C=D (m indkettő igaz). 

IF A > 10 OR A < 0 THEN PRINT "Rossz!" 

Ez a sor pedig akkor ad "Rossz!" m inősítést, ha az egyik feltétel teljesül, azaz (A) értéke 10-nél nagyobb, vagy 0-nál kisebb. 

A m ozgatási folyam at a kép kirajzolásának és törlésének váltogatásából tevődik össze, term észetesen minden újabb rajzolás, törlés helyzete más és más. A törlésre a SSHAPE utasítás m=4 paraméterezése az egyik lehetőség. Bizonyos esetekben jobb (gyorsabb) lehet egy BOX utasítással rajzolt alapszínű kitöltö tt téglalap, amely mozgásában szorosan követi az SSHAPE által rajzolt területet. A téglalap legjobb méretének m egállapításához először írás színű téglalapot érdemes használni, ekkor pontosan látjuk 

87

---

<!-- page:90 -->
###### P ontgrafika 

a tö rö lt területet. Am ikor beállítottuk a m egfelelő paramétereket, akkor a BOX utasításban az írás színét háttérszínre cseréljük, így már törölni fog. Gyors (kevésbé viliódzó) törlési lehetőséget ad a CHAR utasítás is: szóközöket téve a törlendő helyre. Hátránya, hogy a szóközöket csak karakterpozícióknak m egfelelően helyezhetjük el. Az SSHAPE utasítás m=0 esetén term észetesen automatikusan törli azt a területet, ahová rajzol. A három törlési m ódot érdemes kipróbálni, és a próba alapján választani ki az adott feladathoz leginkább alkalmasat. Ilyen program írásakor az elkészült program részeket (egy-egy rajz) azonnal érdemes kipróbálni, m ert ritkán sikerül pontosan eltalálni a szükséges koordinátákat - a kipróbálás alapján lehet m ódosítgatni. A próbálgatás érdekében magas sorszámmal írjuk be már a program elején: 

1000 getkey t$:graphic 0:end 

Ugyanis a program lefutása után megmarad a grafikus üzemmód, tehát nem látjuk am it a billentyűzeten írunk. Am ennyiben a fenti sor a program utolsó sora, gom bnyom ásra visszaáll a karakteres üzemmód, írhatunk, listázhatunk. GRAPHIC 0 utasítás esetén nem vész el a grafikus képernyőtartalom , GRAPHIC 1 hatására visszakapjuk, míg GRAPHIG CLR (GRAPHIC1,1) utasítás töröl is! 

A grafikáról eddig elmondottakat néhány rövid, de önállóan is használható, s az olvasó által saját céljára könnyen m ódosítható program mal illusztráljuk. E program ok listáit úgy írtuk, hogy könnyen érthetőek legyenek, kis gyakorlat után fejleszthetők, töm öríthetők. 

A "Kristály" cím ű program egy ionkristályt rajzol, amelynek néhány ionját a poláris oldószer (víz) m olekulái körbeveszik (hidratálják): 

88

---

<!-- page:91 -->
P ontgrafika 

A program első sora kérdez a mozgatás kívánt sebességére (a), amely a m ozgató ciklus lépésköze lesz (220-as sor). A 20-as sor a rosszabb TV-készülékekre tekintettel csökkenti a képméretet, parancsban ugyanez két gombnyomás: [ESC] [R]. 

A 30-130-as sorok kirajzolják a képernyő tetejére a szükséges részecskéket, és SSHAPE utasításokkal sztringekbe tárolják a megfelelő képernyőterületeket. 

A 140-es sor gom bnyom ásig vár, majd a grafikus képernyő tartalm át törli, és újra beállítja a grafikus üzem m ódot. A már sztringekben tárolt képernyőterületek tartalm a term észetesen megmarad. 

A 150-es és 160-as sor a kristály rácspontjaiban elhelyezi az ionokat (a$, b$), majd a 170-210-es sorok kirajzolják a kristály éleit. 

A 220-350-es sorok tartalm azzák a mozgató ciklust. Az e$ és f$ sztringek esetén először töröl (230 és 310), azután rajzolja az új pozícióba az iont (240 és 320), míg a többinél először kirajzolja az újat, azután törli a régit. A két módszer közötti különbség nem feltűnő. 

A 300-as es 340-es sorok a mozgó ion által kitörölt egyenesszakaszokat rajzolják újra. 

A program futás egyik fázisának képét mutatja az alábbi ábra: 

89

---

<!-- page:92 -->
###### P ontgrafika 

Az "lonm ozgatás" cím ű program a kurzorm ozgató billentyűkkel való irányítást m utatja be grafikus képernyőn. A program két részecskét rajzol ki, megkérdezi a mozgatás kívánt sebességét. Mozgatás közben bárm ikor lehetővé teszi a részecske adott helyen történ ő rögzítését, és váltást a másik részecskére. Végső soron tetszés szerinti számú részecskével "népesíthetjük" be a képernyőt, létrehozva különböző alakzatokat, modelleket. 

A 120-180 sorok kira jzollak egy iont és egy poláris molekulát, a rajzokat letárolják két sztringben (a$ és b$). 

A 190-es sorban bekért sebesség-adat a koordinátaértékek változtatásának mértéke lesz (250-280 sorok). 

A 200-as és a 340-es sor rajzolja ki a m ozgatni kívánt részecskét induló helyzetébe, a m ozgató-rajzoló ciklusok: 210-320 és 350-440 sorok. 

A rajzok törlése az új koordináták beadása után a GSHAPE utasítás m=4 paraméterezésével történik: 220-as és 350-es sorok. 

90

---

<!-- page:93 -->
P ontgrafika 

A billentyűlekérdezés a már látott módon történik: a 230-as és 350-es sor a billentyűkód értékét numerikus változóvá alakitja. A négy kurzorm ozgató billentyű lenyomása esetén a m egfelelő koordináta-átírást végzi el, [SPACE] lenyomása esetén (i=32) az előző koordinátáknak megfelelő helyen kirajzolja, és a kiinduló helyzetbe (200as, illetve 340-es sor) ugorva újra kezdi a mozgatást. [A], vagy [B] betű lenyomása esetén a másik részecskét mozgató ciklus kezdetére lép: 310-es, 420-as sorok, míg [T] betű tovább küldi a program ot a következő részre, amely ezen a listán nem szerepel: 240-es, 360-as sorok. Az alábbi ábra egy kialakítható képet mutat: 

A lá to tt m ozgatási lehetőségek úgy is kombinálhatok, hogy egyszerre több m ozgó alakzat legyen a képernyőn. Programból mozgatni elvileg bármennyi alakzatot lehet, de számukkal arányosan csökken a mozgás sebessége; az ésszerűség szab határt. Kurzorm ozgató billentyűrendszer egy van, joystick csatlakozás kettő, vagyis e módszerekkel egy, illetve két független mozgás érhető el. Láttuk, hogy bár egyszerre csak egy ciklus lehet érvényben, a ciklusváltozóból matematikai m űveletekkel több irányú m ozgást is létre lehet hozni. Felhasználó által vezérelt mozgásnál nem szabad ezt az eljárást alkalmazni, m ert nehéz követni az egy gom bnyom ásra másfelé m ozgó különböző alakzatokat. Egy pszichológiai vizsgálat (pl. figyelem m egosztás) céljára azonban készíthetünk ilyen program ot is. 

Több alakzat mozgatásánál természetesen vetődik fel az ütközés kérdése. Am ennyiben azonos képernyőterületre több alakzat 'érkezik', mindig az utóbb érkező tö rli az előtte ott lévőt karaktermozgatás, illetve GSHAPE utasításban m=0 esetén. A GSHAPE (m) param éterének más értékei az egyes képpontok bitjei között az az előzőekben leírt logikai m űveleteket eredményezik, legjobb kipróbálni a hatásukat. 

Két alakzat ütközésének vizsgálata a m egfelelő koordináták értékei közötti különbségre alapozható. Ismerve az SSHAPE utasítással elm entett területet, kiszám ítható, hogy két alakzat mekkora koordináta-különbség esetén érinti meg egymást: a koordináták a terület bal felső pontját adják meg. Természetesen itt is a kipróbálás dönt végül. 

Az alábbi program az ütközés legegyszerűbb esetét mutatja be: két kör halad egymással szemben, összeütközve "felrobbannak": 

2000 renrT'Ütközés" 2010 graphic2,1 2012 circle 1,5,5,3 2014 circle 1,25,5,4 2020 sshape a$,0,0,10,10 2030 sshape b$,20,0,30,10 2050 rem "m ozgatás" 2060 fó r z=1 to 300 step 5 :y=50 2065 x=z-5:v=305-z 

91

---

<!-- page:94 -->
###### P ontgrafika 

A program ban csak a 2120-as sor jelent újdonságot: azt a közelséget adja meg, amelynél már 'robban'. Itt nem engedi meg a program a teljes érintkezést. Ha az alakzatok pontos összeérését kívánjuk észlelni, akkor tekintettel kell lenni a következőkre: 

- a m ozgó területek nagysága: 10x10 

- a ciklusváltozó lépésköze legyen 1 

- a koordináták különbsége érintkezéskor: 10 (vízszintesen) 

Ennek érdekében m ódosítsuk az alábbi két sort: 

2060 f or z= 1 to 300: y=50 2120 if ab s(x-v)< 11 then 2300 

A "Kergetés" cím ű program egy, a fentihez hasonlóan mozgó kör másik kör általi üldözését teszi lehetővé, az üldöző kurzormozgatókkal, vagy joystickkel irányítható: 

92

---

<!-- page:95 -->
P on tgrafika 

Az ilyen program nál különösen kell ügyelni a ciklusszervezésre. A program által m ozgatott részecske m ozgató ciklusának (3060-3220) magában kell foglalnia a billentyű-lekérdező és koordináta-frissítő ciklust is (3120-3190). 

A 3200-as sor a ciklus minden futásánál megvizsgálja az ütközést, amely m ost csak akkor eredményes, ha a részecskék egymásbahatolnak (részben fedik egymást). 

A 3040-es sor meghatározza az irányítható részecske sebességét, de ez a szokásos m ódon a felhasználó által is meghatározható: 

3040 u=100:v=100:input"sebesség:";s 

Ebben az esetben azonban gondoskodni kell m egfelelő sebességhatárokról, m ert túl nagy lépésköznél esetleg a kergető részecske átugorja az üldözöttet! 

A 3240-es sor abban az esetben értékel, ha az üldözött épségben eléri a ciklus végét. 

3500-as sorban kezdődik a program másik része, amely a joystickkel való vezérlést választva indul. Innen indítva a program ot, teljes program ként használhatjuk, a 35003530-as sorok elvégzik a rajzolást, sztringgé alakítást úgy, m int a 3010-3030-as sorok. 

A program ok fejlesztése során törekedni kell a töm örítésre, gyorsításra. A fenti program ban a továbbfejlesztés első lépése lehet - m int gyakorló feladat - az IF...THEN sorok átírása ON...GOTO-ra. 

A C16 és Plus/4 gépek grafikus üzemmódba kapcsolásánál gyakran felvillan az előző grafikus képernyő tartalm a, illetve színes foltok. E szépséghibát el lehet kerülni a képernyő rövid időre történő elsötétítésével (kikapcsolásával), amely egyébként a m ikroprocesszor működését is gyorsítja (pl. kazettáról való betöltésnél). A m űvelet igen egyszerű: 

- elsötétítés: POKE 65286,PEEK(65286) AND 239 

- visszakapcsolás: POKE 65286,PEEK(65286) OR 16 

93

---

<!-- page:96 -->
P ontgrafika 

Pontosan: a TED $FF06 című regiszterének 4. bitjét kell alacsonyra (0), illetve magasra (1) állítani, m ert ez vezérli a videó chip működését. A fenti megoldással elérjük, hogy csak ennek a bitnek az értéke változzon. 

Az elsötétítést érdemes alkalmazni rajzolás közben, ha jobbnak ítéljük a kész rajz pillanatszerű m egjelenését. Egy időzítő ciklussal, vagy a belső óra felhasználásával m egoldható a rajzok m eghatározott ideig tartó megmutatása, majd kérdezés a rajz tartalm áról,s a válasz után a rajz újra bemutatása (vizuális m em óriát fejlesztő program ok, vetélkedők). 

A PRIMO gépek rajzainak mozgatása elvileg hasolóan oldható meg: kirajzolás és törlés állandó váltakozásával. A SET és RESET utasításokat kell m egfelelő ciklusba foglalni, törlésre használható a teljes képet törlő CLR is - ha csak a mozgó ábra van a képernyőn. Az alábbi program egy kis négyzetet mozgat függőlegesen felfelé: 

A 40 -70 -es sorok kirajzolják, majd a 8 0 -1 10-es sorok törlik a négyzetet. A 70-es sor után érdemes különböző lassító ciklusokat kipróbálva megkeresni a szemnek legkellem esebb mozgást - enélkül igen gyors. 

A PRIMO gépek nem rendelkeznek kurzorm ozgató billentyűkkel, de bármely négy billentyűt használhatjuk a mozgó ábra irányítására. Az előzőekben látott C16program okhoz hasonló ciklusban kell lekérdezni a billentyűzetet és az eredmény alapján m ódosítani a koordinátákat. Egy másik lekérdezési lehetőség: 

Ez a kis program egy pontot mozgat, kurzorm ozgató billentyűknek az 'u,m,k,j' betűket választottuk m egfelelő elhelyezkedésük miatt. Természetesen nincs akadálya a nyolc irányba való m ozgatásnak sem (m int joystickkel) nyolc betű felhasználásával. 

Ugyanezt a feladatot TVC gépen egyszerűbben lehet megoldani karakterszerkesztéssel kialakított négyzettel. Az alábbi program a beépített joystick segítségével m ozgatja a kis négyzetet: 

94

---

<!-- page:97 -->
P ontgrafika 

A fejezet példáiból látható, hogy rajzok, alakzatok mozgatásával sok jelenséget lehet grafikusan szimulálni. Zárásképpen néhány ajánlás: 

- C16 és Plus/4 gépen az SSHAPE-GSHAPE utasításpárral kisebb, egyszerűbb alakzatok elfogadhatóan m ozgathatók akár a program, akár a felhasználó által vezérelve. 

- Könnyen m egoldható a m ozgatott alakzat többszörözése, rögzítése, így változatos, önálló feladatokat adhat a program a tanulóknak. 

- Két vagy több alakzat egymáshoz viszonyított helyzetét folyam atosan vizsgálhatja a program (közelség, ütközés), ezzel fizikai, kémiai jelenségek, sportjátékok, stb szim ulációja válik lehetővé. 

- PRIMO és TVC gépeknél a program kell pótolja a GSHAPE utasítást (illetve TVCnél a karakterszerkesztés is): minden törlés után újra rajzolni a teljes alakzatot. 

- Ilyen program okat úgy érdemes megírni, hogy a felhasználó választhasson a kurzorm ozgató (esetleg egyéb) billentyűk és a joystick között. 

95

---

<!-- page:98 -->
S p rite -g ra fik a 

###### 8.2.3. S prite-grafika 

A sp rite -o k (=szellemek) a C64 egyedi grafikus lehetőségei, melyek lehetővé teszik BASIC-ben is magas színvonalú mozgásos, grafikus program írását. A C16 és plus/4 GSHAPE-SSHAPE utasításpárja ezt utánozza, de e gépeknél elfogadható m inőségben csak gépi kódú program mal lehet utolérni a C64 sprite-jait. 

A sprite a képernyő bármely részén m egjeleníthető 24x21 képpontból álló alakzatot jelent. A C64 egyszerre 8 független és különböző sp rite -o t tud kezelni, melyek fontosabb tulajdonságai: 

- színeik különbözhetnek, 

- nagyíthatók, 

- tetszés szerint mozgathatók, 

- egymás közti és háttérrel való takarásuk választható, 

- egymással, vagy háttérrel való ütközésük regisztrálható, 

- többszínű üzemmód is lehetséges (egy sprite-ban 4 szín). 

A sprite -okat a C64 VIC-II chipje (Videó Interface Chip) kezeli, amelynek fontosabb m em óriacím ei (sprite-regiszterek): 

Báziscím: 53248 (ehhez kell hozzáadni a regiszterek számait) 

|regiszter|tartalom|
|---|---|
|0
|0. sprite x-koordinátája
|
|1|0. sprite y-koordinátája|
|2|1. sprite x-koordinátája|
|3|1. sprite y-koordinátája|
|15|7. sprite y-koordinátája|
|16|sprite -o k M SB-regisztere|
|21|sp rite -o k engedélyezése|
|23|y-irányú nagyítás|
|27|sprite -h á tté r prioritás|
|28|többszínű üzemmód bekapcsolás|
|29|x-irányú nagyítás|
|30|sprite -sprite-ü tkö zés|
|31|sprite -háttór-ü tkö zés|
|37|többszínű üzemmód 0.szín|
|38|többszínű üzemmód 1.szín|
|39|0. sprite színe|
|40|1. sprite színe|
|46|7. sprite színe|

Egy sprite 24x21=504 képpontból áll, tehát 504/8=63 byte szükséges alakjának leírásához. A sprite -o k adatait a video-chiphez tartozó 16 k m em óriaterületen lehet elhelyezni, amely 64 byte-onként lapokra (blokkokra) van osztva. Az egyes sprite -o k adatainak helyét megadó m utatókat _a_ 2040-2047 címeken kell elhelyezni: 

Az egyes lapok (blokkok) kezdőcím eit a lapszám 64-szerese adja, pl. a 13. lap kezdőcíme: 13x64=832. 

96

---

<!-- page:99 -->
S p rite -g ra fik a 

A továbbiakban egy későbbi játékprogramban szereplő sprite megszerkesztésén keresztül illusztráljuk az elm ondottakat. 

Engedélyezzük a 7. sp rite -ot, egyúttal megadva a báziscím et is: 

5 V=53248 

10 POKE V+21,128 

A 21-es regiszter végzi m indegyik sprite engedélyezését, az engedélyezett sprite bitje magas (1), a nem engedélyezett sprite bitje alacsony (0): 

Mivel csak a 7. sp rite -o t engedélyezzük, a byte értéke: 128 Helyezzük el engedélyezett sprite-unk leírását a 13. blokkba: 

20 POKE 2047,13 

A 13. blokk (lap) kezdőcíme: 13x64=832, tehát a 832-vel kezdődő 63 byte tartalm azza a sprite adatait. A kép megrajzolását 24x21 pontként négyzetrácsos papíron célszerű elvégezni: 

A pontm inta m ellett a soronkénti bitekből összeadott három byte értékeit tü n te ttü k fel, m elyeket ilyen hármas csoportokban kell elhelyezni a 13. blokkban. 63 b y te -o t egyenként POKE utasításokkal beírni nagyon fáradságos, a READ-DATA utasításpár jelentősen m egkönnyíti a munkát. 

30 FÓR N=0 TO 62 

40 READ A: POKE 832+N,A 

50 NEXT N 

200 DATA 0,0,0,0,0,0,0,0,0,0,0,0,7,255,192 

210 DATA 8,0,32,16,0,16,20,78,72,36,89,68,39,216,68 220 DATA 36,88,68,36,89,68,20,78,108,16,0,8,8,0,16 230 DATA 7,255,224,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 

97

---

<!-- page:100 -->
###### S p rite -g ra fik a 

A DATA-sorokat a program végére szokás írni, de bárhol lehet, a READ 'megkeresi'. Am ennyiben több sp rite -o t használunk, folyam atosan lehet adataikat közölni a DATAsorokban, csak a 30-50 sorokat kell minden sprite-hoz m egism ételni a POKE utáni m egfelelő címmel. Lehetséges több egyform a sp rite -o t készíteni, ekkor a D ATA-sorokat nem kell ism ételni, az utolsó után elég egy sor: 

###### 240 RESTORE 

Ez az utasítás lehetővé teszi, hogy a READ többször kiolvassa ugyanazt az adatsort - és több s p rite -o t rajzoljon belőle. Ne felejtsük el, hogy a több sp rite -o t előbb engedélyezni kell a 21-es regiszter m egfelelő értékével (10-es sor). 

A sp rite -o k mozgatása a már láto tt mozgatásokhoz hasonló: koordinátáikat kell ciklusváltozóval, kurzorm ozgató billentyűkkel, vagy joystickkel átírni, és a 0-15. regiszterekbe beírni POKE-utasításokkal az aktuális koordinátákat: 

- 60 FOR X=10 TO 150 

- 70 POKE V+14,X: POKE V+15,X/2 80 NEXT X 

E három sor a bal felső sarok irányából a képernyő közepe felé mozgatja a sprite -ot. 

A képernyő és a s p rite -té r (amiben a sp rit-o k mozoghatnak) nem esik egybe, utóbbi nagyobb, így a sprite -o k símán úszhatnak be a képbe. A sp rite -té r nagysága: 512x256 képpont, ebből látható: 320x200. A sprite-térben úgy helyezkedik el a látható rész, hogy a kétszeresre nagyított sprite is csaknem elfér bárhol a látható területen kívül. A sp rite - ok X -koordinátája 0-511, az Y-koordinátája 0-255 között lehet. Mivel egy byte értéke legfeljebb 255 lehet, látható, hogy a X-koordináták teljes tartom ánya nem adható meg egy byte-on. Ezért első közelítésben az X-koordináta értékét csak 255-ig növelhetjük - a kimaradó terület alkalmas lehet szövegek, adatok közlésére (képernyő jobboldali harmada). Amennyiben a teljes területet szeretnénk használni, vegyük figyelem be a következőket: 

   - a 1€-os regiszter tárolja m indegyik sprite X-koordinátájának legmagasabb helyiértékű bitjét (Most Significant Bit =MSB) az alábbi módon: 0. b it— > 0. sprite, 1 .bit— > 1, sprite, stb. 

   - ha a kérdéses bit magas (1), akkor a 0-16 regiszterben tárolt m egfelelő byte-hoz 25 6-o t adva kapjuk a kérdéses koordinátát. 

- Egy példa: 

90 POKE V+16,128 100 FOR X= 0 TO 100 110 POKE V+14,X 120 NEXT X 

így a 7. sprite a kép jobb széle felé mozog az X=255 pozíciótól. 

Az egyes sprite -o k színe különbözhet (16 szín), de egy sprite kivilágított pontjai azonos színűek alapmódban. A színek beállítására szolgálnak a 39-46. regiszterek, melyekbe a m egfelelő színkódokat kell beírni, célszerűen a koordináták beírása előtt: 

51 POKE V+46,7 

Ezzel sp rite -unk sárga színben jelenik meg. 

98

---

<!-- page:101 -->
S p rite -g ra fik a 

A többszínű üzemmód négy színt enged meg egy sprite-on belül a vízszintes felbontás csökkenése árán. Ebben az üzemmódban a soronkénti 24 képpont csak párosával használható, vagyis lényegében 12 független dupla szélességű pontból áll egy sor. A színeket a m egfelelő regiszterekben tárolt színek közül a pontpárok bit-kom binációival választhatjuk ki: 

pontpár (bit-pár) szín 00 háttérszín 01 többszín 1 (37. regiszter) 11 többszín 2 (38. regiszter) 10 sprite szín (40-46. regiszterek) 

A többszínű üzem m ódot sprite-onként külön-külön engedélyezhetjük a 28-as regiszter m egfelelő bitjeivel: 0=standard, 1=többszínű. A 7. sprite többszínűvé alakításának első lépése tehát: 

52 POKE V+28,128 54 POKE V+37,6 56 POKE V+38,2 

így sárga (51-es sor), kék (54), piros (56) és háttérszínű pontokból építhetjük fel a sp rite -o t. Természetesen a DATA-sorokat is újra kell írnunk. A szerkesztéshez használt négyzetrácsot dupla széles pontokkal kell elkészíteni, amelyben a pontokat bejelöljük a kívánt színekkel, majd beleírjuk a megfelelő bit-párokat: 

00 háttér (átlátszó) 01 piros 11 kék 10 sárga 

Az alábbi ábra a színek kezdőbetűivel mutatja a négyzetrácsot: 

99

---

<!-- page:102 -->
###### Sprite—grafikn 

A munka következő része a betűknek m egfelelő bitpárok beírása a négyzetrácsba. Legegyszerűbb átttetsző papírt helyezni a fenti ábrára, és a betűk helyére írni a bitpárokat. Az alábbi ábra már a DATA-sorokba írandó byte -o k értékeit is tartalmazza: 

A sp rite -okat egyik, vagy m indkét irányban kétszeresére lehet növelni a 23. és a 29. regiszter beállításával. Am elyik sprite-nak m egfelelő bitet magasra (1) állítjuk, a sprite abban az irányban kétszeresére nő. Az alábbi program sor mindkét irányban m egnöveli sprite-unkat: 

58 POKE V+23,128:POKE V+29,128 

Talán sok vo lt már a sprite-grafikából, pihenésül írjuk be és futtassuk le az eddig összeállított program ot: 

**100**

---

<!-- page:103 -->
Sprite-grafika 

Mivel egyszerre több sprite m ozoghat és egyéb rajzok, karakterek (háttér) is lehetnek a képernyőn, ezért meg kell határozni a prioritásokat, azaz, hogy fedésnél m elyik m elyiket takarja. A sp rite -h á tté r közti prioritást a 27. regiszter bitjei határozzák meg: 0 esetén a sprite látszik, 1 esetén a háttér. A sprite-ok közötti prioritás a sorszámnak m egfelelő: a kisebb sorszámú takarja a nagyobb sorszámút. Ha eddig szerkesztett sprite -unka t a háttér m ögött akarjuk mozgatni, írjuk be: 

15 POKE V+27,128 

E sor nélkül a háttér előtt mozog minden sprite, hiszen beavatkozás nélkül a regiszterek tartalm a: 0. 

A VIC-II chip nagyszerű szolgáltatása a sprite -ok közötti ütközés jelzése. Két regiszter m egfelelő bitjei jelzik, hogy tö rté n t-e ütközés (1), vagy sem (0). Ütközés szem pontjából a sprite -nak csak a nem átlátszó (nem háttérszínű) része számít, vagyis csak a m egrajzolt alak, nem pedig a 24x21-es pontrács. 

A 30-as regiszter annyiadik bitje lesz magas (1), amelyik sorszámú sprite háttérrel ütközött. A 3 1-es regiszternek pedig az a bitje, ahányadik sprite ütközött bárm elyik másik sprite-vel. 

PEEK(V+30) =1 , ha a 0. sprite ütközött a háttérrel, PEEK(V+30) =128, ha a 7. sprite ütközött a háttérrel, PEEK(V+30)=129, ha a 7. és a 0. sprite is ütközött a háttérrel, stb. 

Az alábbi program az előző kibővítése úgy, hogy két sprite mozog és ütközik: 

Az 5-ö s sorban töröljük a képernyőt és nullázzuk az ütközést jelző regisztert. A nullázást minden ütközés vizsgálat előtt meg kell tenni. 

A 10-es sorban a 129 (128+1) engedélyezi a 0. és a 7. sprite-ot. 

101

---

<!-- page:104 -->
S p rite -g ra fik a 

A 20-as sort úgy m ódosítottuk, hogy a 2040-es címen is elhelyeztünk egy sp rite - m utatót, így a 0. sprite ugyanúgy épül fel, m int a 7. (13-as blokk). 

Az 58-as sort, am elyik a nagyítást engedélyezte, nem m ódosítjuk, így új sp rite -unk 24x21 pont m éretű marad. 

A 75. sor a 0. sprite m ozgatását végzi a 7. sprite útját keresztező irányba. 

A 78-as sor minden ciklusban m egvizsgálja az ütközési regiszter tartalm át, s amennyiben a 0. és a 7. sprite bitje magas, akkor a 100. sorra lép. 

A 100-as sor kiírja: DURRI és a két sp rite -o t áthelyezi nem látható területre. 

A 250-es sor a READ számára engedélyezi az egyszer már kiolvasott adatok újraolvasását a 0. sprite felépítése céljára. Mivel itt a két sprite a program által vezérelt pályán mozog, biztos az ütközés, ezért nem kell a program elágaztatásáról gondoskodni ellenkező esetre. 

Felmerülhet, m iért kell a 100-as sorban új helyre küldeni a két sprite-ot? Mivel a program megállása nem tö rli a sprite-okat, ezért a következő program -indításnál az ütközés helyén felvillannának a sprite-ok, újabb ütközést jelezve. Próbáljuk meg e négy POKE utasítás nélkül is a program ot! 

A népszerű Simon's Basic segédprogram term észetesen a sprite-grafikát is tám ogatja. Előnye főleg a m ozgatás sebességében mutatkozik: sokkal gyorsabb a BASICprogram nál. A sprite adatainak megadásánál m entesít a fáradságos szám olástól - más vonatkozásban nem egyszerűbb az előzőeknél. A Simon's Basic legfontosabb sp rite - utasításai: 

###### DESIGN
###### Sprite definiálását biztosítja. 

DESIGN a,c : standard (a=0), vagy többszínű sprite-nak (a=1) foglal helyet a memóriában, (c) cím től kezdve, amely 64 többszöröse lehet, úgy, m int BASIC-ben. A DESIGN után huszonegy soron át @ jellel kezdve a sorokat írhatjuk le a sprite alakját, ha a=0, akkor 24, ha a=1, akkor 12 karakterrel soronként. Standard üzemmódban pont (.) jelzi a háttérszínű, B betű a szín-regiszterben m egadott színt. Többszínű sprite esetén még a C és D betűket használhatjuk a CMOB utasításban m egadott két szín jelölésére. 

###### CM O B
A többszínű sp rite -o k további színeit adja meg. 

CMOB c,d : A DESIGN után C és D betűkkel m egadott pontok veszik fel a (c), illetve (d) színeket (értékük 0-15 között lehet). 

###### M OB SET
Létrehoz egy sprite -ot. 

MOB SET sz,lsz,sz,pr,m : az (sz) sorszámú sp rite -o t az (Isz) lapszámú m em óriaterületről (sz) színnel engedélyezi felépíteni. A háttérrel szembeni prioritás (pr) lehet 0 (sprite látszik), vagy 1 (háttér látszik), az üzemmód (m) lehet 0 (standard), vagy 1 (többszínű). 

###### M M O B
102

---

<!-- page:105 -->
S p rite -g ra fik a 

Képernyőre állít és mozgat egy sprite-ot. 

MMOB sz,x,y,u,v,n,seb : az (sz) sorszámú sp rite -o t az (x,y) pontból (u,v) pontba mozgatja, (seb) sebességgel, és (n) m ódon nagyítva. A koordináták határértékei: 0 - 511(X) és 0-255(Y). A sebesség értéke 1-255 között lehet, de ebből 255 a leglassúbb! Az (n) param éter lehetséges értékei: 

- 0: norm ál m éret (24x21) 

- 1: X -irányú kétszeres nagyítás (48x21) 

- 2: Y -irányú kétszeres nagyítás (24x42) 

- 3: m indkét irányban kétszeres nagyítás (48x42) 

###### RLOGMOB
Képernyőn lévő sprite mozgatását végzi 

RLOCMOB sz,u,v,n,seb : az (sz) sorszámú sp rite -o t aktuális helyétől (u,v) pontba mozgatja, paraméterei a MMOB-nál leírtakkal megegyeznek. 

###### M OB OFF
Sprite kikapcsolását végzi. 

MOB OFF sz : (sz) sorszámú sprite eltűnik. 

###### DETECT
Előkészíti az ütközés lekérdezését. 

DETECT ü : ü=1 eseten a sprite-háttér, ü=0 esetén a sp rite -sprite ütközés regisztert törli. 

###### CHECtC 

A függvény értékéből az ütközésre lehet következtetni. 

CHECK(sz1,sz2) : e függvény értéké 0, ha az 1-es és a 2-es sprite ütközött egymással, vagy egyszerre másik sprite-al (utóbbinak kicsi az esélye). 

CHECK(O) : a függvény értéke 0, ha valamelyik sprite a háttérrel ütközött. 

A Sim on's Basic előnyei a sprite adatainak bevitelében és a mozgatás gyorsaságában rejlenek - m int em lítettük. Az alábbi program e két előnyt illusztrálja: elkészítése tizedannyi ideig sem tartott, m int a 'HCI'-program é, m ert nem kell a byte-okat számolni. A mozgási sebességet érzékelendő, a 370-es sor utolsó param éterét cseréljük 200-ról 1-re.. 

A program egyébként egy piros kétpettyes katicabogarat másztat a képernyő aljáról' a közepére. Természetesen lehet utánozni a rajzfilm et finomabban is: a katicabogár lábai m ozoghatnak menet közben! Az ilyen megoldás elve: a mozgás fázisainak m egfelelő számú (2 vagy 3 eleg itt) sp rite -o t kell alkotni, és felváltva tenni e sprite -okat a mozgás irányába m indig kissé előrébb. A film ek m ásodpercenkénti 24 képváltását el lehet érni. Természetesen ha több sp rite -o t mozgat egy ciklus, úgy lassul a mozgás. 

Javasoljuk a kedves olvasónak, hogy e fejezet áttanulmányozása és a program ok kipróbálása után vágjon neki az előbb felvetett program megírásának. 

103

---

<!-- page:106 -->
S p rite -g ra fik a 

Összefoglalóan elm ondhatjuk, hogy a sprite-grafika a C64 olyan lehetősége, ami nagyon hiányzik a többi Com m odore gépből. Igaz, hogy első látásra nem tűnik könnyűnek a sprite -o k programozása, de bízunk benne, hogy a fejezet elolvasása és példáinak kipróbálása után már készülnek a sprite-okat felhasználó szim ulációs program ok. A könnyen beszerezhető Simon's Basic segédprogram m al a csak BASIC nyelvet ismerő, kevéssé gyakorlott program írónak is lehetősége van szép és mozgalmas játékprogramokat készíteni és a tanítás szolgálatába állítani. 

104

---

<!-- page:107 -->
Színek a pro g ra m o kb a n 

###### 8.3. Színek a programokban
A színes televíziók olyan m inőségi többletet jelentenek a fekete-fehérrel szemben, hogy az átlagban négyszeres ár ellenére is vezetik az eladási statisztikát. 

A színek létrehozása az additív színkeverés elvén alapul: a televíziós rendszerekben a piros, zöld és kék alapszínek intenzitását külön-külön veszik fel a kamerával és három elektronágyúval külön-külön hoznak létre minden képpont színének m egfelelő keverési arányt a vevőkészülék képcsövében. A színeket is kezelő m ikroszám ítógépek a program által m eghatározott színeket a televíziós rendszerrel megegyezően állítják be a kimenő jelben, ezért bárm ilyen - CCIR normában is dolgozó - televíziós vevőkészülék használható displayként. A legtöbb számítógép két kim enettel rendelkezik: RF és VIDEÓ. A VIDEÓ jelű kim enet csak a videojelet adja, ide speciális m onitort, illetve vid e ó - bem enettel is rendelkező TV-készüléket lehet csatlakoztatni. Az RF-jelű kim enet a vivőfrekvenciát m odulálva ugyanolyan jelet ad, amit a TV-antennán kapunk, ezért a TVkészülék antennabem enetére csatlakoztatható. A két megoldás között igen jelentős a m inőségi különbség a video-csatlakozás javára: színekben gazdag program nál különösen feltűnő. Hogy színes m onitort kevesen használnak, annak oka a magas ár (színes tv készülék 2-3-szorosa), de az is, hogy a m onitor nem használható T V -m űsor nézésére... 

A színek jelentősége a művészetekben sem volt m indig egyforma, a festészet történetében gyakori volt a hangsúlyeltolódás. A velencei reneszánsz nagy mestere, G iorgione - a színek költője - nyugalmas, m ozdulatlanságot sugalló kom pozícióinak legfontosabb eleme a színfolt, a látvány. A G iorgionet példaképüknek tekintő im presszionisták szemében a világ színfoltok, fénytünem ények összessége; a form át csak tapasztalatunk súgja, szemünk a színárnyalatokat látja, nem érzi a teret vélem ényük szerint. Az im presszionista festm ények kissé vázlatszerűek, az első benyom áson alapuló, gyorsan felrakott színfoltokból tevődnek össze csodálatosan eleven, derűs képekké. Számítógépes grafikával elvileg jól utánozhatnánk az im presszionistákat a kis képernyőre felvitt sokszínű pontokkal - a szám ítógépes grafika m ár m űvészeti irányzatként is jelentkezett. 

Más azonban a m űvészet és az oktatás, más a vászonra festeni és a képernyőre rajzolni. Oktatóprogram készítésénél m értékletességet kell tanúsítani, a színeknek legyen didaktikai jelentőségük, ne a látványra törekedjünk. Szöveges program ban legfeljebb eg y-két élénk, a szövegtől eltérő színt használjunk a fontos kifejezések, képletek, vagy a hibák kiemelésére. Sok esetben szép, és feltűnő lehet az alap színezése. Nagyon fontos a felhasználó szemének kímélése, főleg gyerekeknél. Ne használjunk túl kontrasztos megoldást, csak ha többen, messziről nézik a program ot. A C16 és plus/4 alap színbeállítása erre jó, de közelről fárasztó. A C64 világoskéksötétkék beállítása kedvező közelről a szemnek, de messzebbről nem látszik tisztán. A program betöltése előtt be lehet állítani s karakterek színét a színbillentyűkkel, ez meg is marad, ha a program nem ír elő mást. A C16 és plus/4 keret és háttér színe könnyen állítható a COLOR utasítással. A C64-nél az 53280 címre a keret, az 53281 cím re a háttér színét lehet POKE utasítással beírni. Programból PR IN T"<színbillentyű>", vagy PRINT C H R $(<színkód> ) utasítással változtathatjuk az írás színét betűnként, vagy szavanként is. Egy ilyen utasítás hatása mindaddig megmarad, míg nem m ódosítjuk. A gépek színtárába a képernyőtárhoz hasonlóan POKE utasításokkal bevihetjük a képernyő adott helyén lévő karakter kívánt színét. A színtár címe: 

C16, plus/4 : 2048 - 3047 

105

---

<!-- page:108 -->
S zínek a p ro gra m okba n 

C64 : 55296 - 56295 

A színtár cím ei a képernyőtárral megegyezően sorfolytonosan helyezkednek el. 

A Com m odore gépeken lehetőség van több színű karakterek alkotására és a karakterek alapszíneinek egyedi beállítására is. E speciális igényeket kielégítő m egoldások leírása m egtalálható az alábbi két könyvben: 

Úry L: Com m odore 64, LSI ATSZ, Budapest 1985. Úry L.: Com m odore C-16, C— 116, LSI ATSZ Budapest, 1986. 

A színkontraszt jelensége TV-képernyőn különösen feltűnő : egy szín a környezete színétől függően másként jelenhet meg. Didaktikai hibát követhetünk el, ha egy je len té s- tartalom m al bíró szín egyszer pl. sárga, máskor kék alapon jelenik meg : a felhasználó különbözőnek fogja látni. 

A továbbiakban két példát m utatunk, amelyekben a színeknek döntő jelentőségük van. A szim ulációs program ok olyan jelenségeket is szimulálhatnak, melyekben a színek változása, vagy állandósága lényegi kérdés. A már em lített kémiai elemzési módszer, a titrálás az indikátor színének m egváltozását használja fel egy kémiai reakció teljes lefolyásának jelzésére. Az alábbi kis program kirajzolja a bürettát, alá a poharat, és bem utatja a pohárban lévő oldat folyam atos színváltozását (C16 és plus/4): 

A 2 0 -60 -as sorok beállítják a keret, háttér, írás színét és a többszínű üzemmód két újabb színét. A 210-240-es sorok a COLOR utasítás lehetőségét használják ki: az eddig (3) param éterrel m egadott erős piros színt (50-es sor) egyre halványabbra, majd háttér színűre változtatják. Vigyázni kell, hogy ezt a (3)-as színt máshol ne használjuk, m ert a COLOR utasítás m indenütt kicseréli! Ebben a programban csak a 200-as sorban 

106

---

<!-- page:109 -->
Színek a pro g ra m o kb a n 

szerepel, a pohárban lévő oldatot színeztük ki egy BOX utasítással. Ugyanezt a feladatot a PAINT utasítás is elvégzi, de sokkal lassabban, míg a COLOR-ral való színcsere azonnali. 

A színdinamika a színek pszichológiai, fiziológiai hatásaival, és a színek gyakorlati alkalmazásával foglalkozik, s bizonyos vonatkozásainak helye van az iskolai rajz-m űvészettörtén et oktatásában. A m ikroszám ítógépek gazdag színskálája jó lehetőséget ad a színdinamika számára. Könnyen készíthetők a színlátást vizsgáló teszt-program ok, építészeti, lakberendezési színtervezést segítő programok, stb. Az alábbi program a színdinam ika iskolai tanításában használható program ok készítéséhez ad ötletet. Kirajzol egy virágot, majd külön-külön kéri a virág, a váza, a levél és a háttér színét, színerejét. A C16on futó program használhatja mind a 16 színt és színenként a 8 színerőt, m indezt négy terület színezésére: a lehetséges variációk száma 100 m illiós nagyságrendű! 

107

---

<!-- page:110 -->
Színek a p ro gra m okba n 

A program a használható ötféle színt és a hat színerőt változók aktuális értékeiként tartja nyilván, mely értékeket INPUT-al kéri be a 400-460-as sorokban. A 95-ös sor megad egy kezdő színösszeállítást, m elyet a 110-180-as sorok beállítanak. A 210-220as sor a vázát, a 250-270-sor a virágot és levelét rajzolja, a 290-310-es sorok kiszínezik a virágot, a vázát és a levelet. A 320-346-os sorokkal kiírjuk a szükséges tudnivalókat. Sajnos többszínű üzemmódban torzulnak a betűk, ezért e kiíratást elhagyva és egy papírra leírva a színek számait, talán esztétikusabb lesz a munka. A 350-362-es sorok a játék folytatása, illetve befejezése választást biztosítják, utóbbi esetben lehet színeket választani, majd gom bnyom ással indítani az újrarajzolást. A program futás egy ábrája: 

Ilyen program könnyen készíthető egy iskolai rajzfeladat, dekoráció, színpadkép tervezéséhez, és term észetesen kom binálható mozgásokkal is. S prite-okat m ozgató C64-program ban a sp rite -ok színregisztereinek átírásával érhetünk el hasonló pillanatszerű színváltásokat. 

A TVC gépek a beállított üzemmódnak m egfelelően 2, 4, vagy 16 színt használhatnak. A keret, alap és írás színét a C16-hoz hasonlóan külön kell beállítani: 

SET PAPER szs : a karakterek alapszíne (szs) színsorszámnak m egfelelő lesz. SET INK szs : az írás színe (szs) színsorszámnak megfelelő lesz. SET BORDER pk : a képkeret színe a (pk) palettakódnak megfelelő lesz. 

16 színű üzemmódban az (szs) színsorszám bármelyik lehet. 2 és 4 színű üzemmódban a SET PALETTE utasítással kell kiválasztani a használni kívánt 2, illetve 4 színt, pl.: 

SET PALETTE 0,65,68,84 * 

négyszínű üzem m ódban a fekete, kék, vörös és sárga színeket engedélyezi. Ebben az utasításban a színsorszám ok paletta kód-m egfelelőjét kell használni (Id. gépkönyv). E beállítás után az engedélyezett 4 szín (szs) színsorszám ait használhatjuk a SET PAPER és a SET INK utasításokban. 

Zárt alakzatok kifestése is a C16-hoz hasonló módon történhet: 

PLOT a,b,PAINT : az (a,b) koordinátájú pontot körülvevő zárt síkidom ot festi a SET INK utasítással m egadott színűre. 

108

---

<!-- page:111 -->
**S z í n e k** a programokban 

Az iskolákban rendszerint kevés a színes TV-készülék és otthon sincs mindenkinek. Ezért a program készítésnél feltétlenül gondolni kell a fekete-fehér készülékekre: olyan színeket használjunk, amelyek fekete-fehérben is m egkülönböztethetők. 

A grafika összefoglalásaképpen egy javaslat, amellyel a program okat végigpróbáló olvasó bizonyára egyetért: 

M ozgatott alakzatokat karaktermozgatással érdemes létrehozni, m ódosítva a karakterkészletet, illetve C64-en a Simon's Basic sprite-jaival. A GSHAPE-SSHAPE utasításpár felhasználását azon olvasóinknak ajánljuk, akik nem kívánnak belemélyedni a karakterszerkesztés munkájába. A bem utatott egyszerű, kisméretű alakzatok így is elfogadhatóan mozognak, nagyobb alakzatot több m ódosított karakter együtt m ozgatásával érdemes létrehozni. 

109

---

<!-- page:112 -->
**H a n g e lő á llít á s a** 

###### 9. Hangos is lehet a program. 

###### 9.1. **Hang előállítása** 

Csaknem minden m ikroszám ítógép rendelkezik valamilyen hangkeltési lehetőséggel. Az egyszerűbbek csak "csipognak", a C64 szinte teljes értékű szintetizátorként használható. 

Játékprogram okban fontos a szim ulált jelenség atm oszféráját képben és hangban egyaránt m egterem teni (pl. futballm eccs, autóverseny). Oktatóprogram oknál azonban m inden olyan tényezőre vigyázni kell, amelyik a szim ulált jelenség m egfigyelését, a kérdések m egértését befolyásolhatja - ilyen tényező a hang is. Szöveges gyakoroltató programoknál legfeljebb a válasz m inősítését kisérő dicsérő, illetve elmarasztaló kis dallam, hangeffektus javasolható. Ekkor is érdemes azonban a programnak megkérdeznie a fe lhasználót, hogy nem zavarja-e a hang, s a válasz alapján engedélyezni a hang m egszólalását. Természetesen a TV-készülék hangerőszabályzója is használható. Program bevezetéseképpen, vagy jutalom ként elképzelhető rövid, ism ert dallamok lejátszása, egy program tanórai alkalmazását azonban a legkisebb hangeffektus is zavarhatja. Tanítási órán kívül inkább helye lehet a programban egy kis zenének. Más kategória az énekzene tanítását segítő program, itt a hang tartalm i kérdéssé válhat. Egyszerűen készíthetünk adott frekvenciájú hangot m egszólaltató program ot, m etronóm ot utánzó program ot. A C64 alkalmas többféle hangszer szimulálására, segítheti a zeneszerzést. 

Az elterjedt m ikroszám ítógépek között a PRIMO rendelkezik a legegyszerűbb hanggenerátorral. Programozása könnyű, de szolgáltatásai is szerények. A PRIMO hangja négyszögim pulzusok sorozata: 

A program ozást egyetlen utasítással végezhetjük: 

BEEP a1,b1;a2,b2;a3,b3;... 

Egy param éterpár (a1,b1) megadása kötelező, a többi tetszőleges - minden param éterpár egy hang m egszólaltatását végzi. A param éterpárok első tagja a hang magasságát (frekvenciáját), második tagja a m egszólaltatott hang id ő ta rta m á t állítja be az alábbi képietek szerint; 

A képletekben (T) a periódusidő, (f) a frekvencia Hz-ben, (h) a hang hosszúsága másodpercben. 

**110**

---

<!-- page:113 -->
Hang elő á llítá sa 

A PRIMO 32 - 1000 Hz frekvenciatartom ányban képes hangot kiadni, ez az (a) param éter 1816 - 56 közötti értékeinek felel meg. A második paraméter (b) a periódusok számát jelenti, ezért azonos hosszúságú hangokhoz a frekvenciától függően más és más értékek tartoznak. E paraméter maximális értéke 32 767, ez a legkisebb frekvenciánál kb. 1000 másodpercet, a legmagasabbnál kb. 32 m ásodpercet jelent. Egy m ásodpercig szóló norm ál A hang keltése: 

BEEP 131,440 

Ahhoz, hogy a frekvencia biztosan pontos legyen, az úgynevezett NMI m egszakításokat ki kell kapcsolni, ekkor a RÉSÉT gomb is hatástalan lesz: 

POKE 16443,PEEK( 16443) AND 127 

Visszakapcsolás: 

POKE 16443,PEEK( 16443) OR 128:OUT 0,PEEK(16443) 

Tulajdonképpen a 16443-as elmen a 7.bitet kell 0-ra (kikapcsolás), illetve 1-re állítani (bekapcsolás). 

A következő program egy tízbillentyűs zongorát szimulál, term észetesen egyszerre csak egy billentyű "szólhat", nem úgy, m int az igazi zongoránál: 

A hanghosszúság értékének 10-et adva kb. 1 másodperces hangot kapunk. 

Az ilyen "zongora" - program ot egy rövid hangeffektus készítésében lehet felhasználni: "zongorázással" megkeresni az alkalmas dallamot, majd a zongora-program m egfelelő BEEP-paramétereit programunkba szubrutinként beépíteni. 

Érdekes hanghatásokat általában ciklusban változtatott paraméterekkel lehet elérni. Az alábbi példa egy repülőgépm otor, vagy rakéta hangját utánozza: 

111

---

<!-- page:114 -->
###### Hang **előállítása** 

G yakoroltató oktatóprogram okban használhatók az alábbi hangeffektusok. A 10-es sor a jó válasz dicséretére, a 20-as sor pedig a rossz válasz esetén, m integy azt mondja: ejnyel 

10 to r a=0 to 3 step O.V.beep 100*sin(a),10*a:next a 

20 f or a=20 to 100:beep a,a/10:next a 

Az ilyen hangeffektusok nem tervezhetők pontosan előre, sok próbálkozással lehet eltalálni a m egfelelőt. 

A TVC gépek hangja hasonlóan program ozható: 

SOUND PITCH a, VOLUME b, DURATION c 

(a) param éter a hangmagasság (frekvencia) megadására szolgál az alábbi képlet szerint: a = 4 0 9 6 - 1 9 5 3 1 .5 /f, ahol (f) a frekvencia Hz- ben. 

A hangerőt megadó (b) param éter értéke 0-15 között lehet, de elhagyható, alapórtelmezese: 7. 

Az időtartam ot megadó (c) paraméter 20 rnsec lépésközzel állítható, azaz pl.: 

c=1 : 20 msec, c=50 : 1 sec, c=6000 : 1 perc 

Ez a param éter is elhagyható, alapértelmezése: c=50 (1 sec). 

A SOUND után nem írva írásjelet (m int fent), az új hang megszakítja a régit, míg pontosvesszőt írva befejeződik az előző hang az új megszólalása előtt. 1 m ásodpercig szóló normál 'A' hang keltése: 

SOUND PITCH 3652 

A PRIMO-ná l lá to tt zongora-program TVC-re: 

A rakéta hangja: 

112

---

<!-- page:115 -->
Hang előállítása 

A Com m odore gépek igényesebb hanggenerátorral rendelkeznek. 2 egym ástól fü g g e tlen, egyidejűleg megszólaló hangot képes előállítani a C16 és a plus/4. E gépekben 5 TED -regiszter végzi a hangkeltés vezérlését, de a programozás könnyű, m ert két BASIC utasítással állíthatjuk e regisztereket: 

VOL h : a hangerőt állítja be, h=0 esetén nem szól, h=7 a maximális hangerő. SOUND a,b,e : az első paraméter a hangforrást választja ki. Lehetséges értékei: 1 : zenei hangforrás (négyszögjel) 

2 : zenei hangforrás (négyszögjel) 

3 : m ásodik (zaj) hangforrás 

A m ásodik param éter (b) értékével a hang magasságát (frekvenciáját) állíthatjuk be az alábbi képlet szerint: 

b= 1024-(1 11840.45/f) 

(f) a Hz-ben m éri frekvenciát jelenti. Gyakorlatilag kb. 100-4000 Hz között lehet élvezhető hangokat kelteni ( b=1023 lehet a legnagyobb érték). 

A harm adik param éter a hang megszólalásának idejét állítja be, értéke 65535-ig terjedhet, (c) értékének kiszámítása: 

c - t*6Q , ahol (t) a másodpercek száma. 

Egy másodperces normál 'A' hang programja: 

10 vol 5: sound 1,770,60 

A PRIMO-nál látott zongora-program , rakétahang és a két hangeffektus (jó és rossz válasz) program ja C16-ra: 

113

---

<!-- page:116 -->
###### Hang e lőállítása 

A Com m odore 64 zenei képességei kiemelkedőek, de teljes kihasználásuk kom oly programozói munkát igényel. Ezért a fejezet további részét tekintse a kedves olvasó "kiegészítő anyagnak", kihagyása nem befolyásolja más fejezetek megértését. Elsősorban zeneértő fizikatanároknak, program ot író énektanároknak szólnak a továbbiak. 

A hangok keltését a SÍD (Sound Interface Device) chip biztosítja. A SID 29 vezérlő regiszterrel rendelkezik, m elyeket program ból POKE utasításokkal lehet beállítani a VIChez hasonlóan (Id. 8.2.3. fejezet). A SID szolgáltatásai magas zenei igényeket is képesek kielégíteni. A legfontosabb lehetőségek: 

- három független hang 

- 4 féle hullám form a 

- burkoló görbe program ozhatósága 

- szinkronizáció, moduláció 

- program ozható szűrés 

E sok lehetőség igen bonyolulttá teszi a programozást, itt úgy próbáljuk összefoglalni az alapokat, hogy bárki meg tudja szólaltatni gépét. A gépkönyvek a részleteket ugyanis nem magyarázzák el, ezért kezdő program ozók nehezen boldogulnak e témával. Énekzene szakosok és zeneileg képzett olvasók részére ajánluk az alábbi könyvet: 

Zenekönyv a Com m odore 64-hez. DATA-BECKER-NOVOTRADE,1986. 

A hangkeltés első lépéseként a hangerőt lehet beállítani a 24. regszterrel: 

- 10 S=54272: POKE S+24,15 

A báziscím (SID kezdőcíme) megadása után maximális hangerőt állít be ez a sor (0-15 között lehet). 

Következő lépésként célszerű a hangmagasság (frekvencia) beállítása. Mindhárom hang frekvenciáját két-két regiszterrel kell beállítani (alsó és felső byte): 

1. hang alsó byte: 0. regiszter 1. hang felső byte: 1. regiszter 

2. hang alsó byte: 7. regiszter 

2. hang felső byte: 8. regiszter 

3. hang alsó byte: 14. regiszter 3. hang felső byte: 15. regiszter 

Az egyes frekvenciáknak, illetve zenei hangoknak megfelelő regiszterpárok értékeit a gépkönyvekben lévő táblázatból olvashatjuk ki. A normál 'A' hang (440 Hz) beállítása az 1. hangforrásra: 

20 POKE S,69: POKE S+1,29 

114

---

<!-- page:117 -->
**H a n g e lő á llít á s a** 

A SÍD négyféle hullám form át tud előállítani, ezek értékeit a 4. (I.hang), 11. (2.hang), illetve 18. (3.hang) regiszterbe kell beírni. E három regiszter 0. bitje segítségével lehet lágyan, kattanás nélkül kikapcsolni a hangot. Az alábbi ábrák m utatják a hullám form ákat, az alattuk lévő szám a m egfelelő regiszterekbe (4,11,18) írandó értéket adja meg. Kikapcsolás céljából m indegyik értéket eggyel kell csökkenteni (O.bit 0-ra állítása). 

Az 1. hangforráson három szög-hullám ot ad az alábbi programsor: 30 POKES+4,17 

A zenében igen fontos az egyes hangok hangerejének változása a m egszólalástól elhalásig. Ezt az időtartam ot négy részre osztva lehet program ozni a burkológörbegenerátor (ADSR-generátor) segítségével. Az alábbi ábra érzékelteti a felfutási idő (A -attack time), lecsengési idő (D=decay time), kitartási idő (S=sustain tim e) és az elengedési idő (R=release tim e) fogalm át: 

A burkoló görbe alakjanak kialakításával utánozhatjuk az egyes hangszerek jellem ző hangját és létrehozhatunk bármilyen új hangzást is. A görbe mind a négy részének időtartam át 0-15 közötti paraméterekkel adhatjuk meg, melyek néhány m illisecundum tól néhány secundum ig terjedő időnek felelnek meg. Az AD szakasz után az S szakasz addig tart, amíg az előzőekben em lített módon ki nem kapcsoljuk az illető hangot a 4. regiszter 0. bitjének 0-ra állításával: 

50 FOR I=1 TO 50 :NEXT: POKE S+4,16 

**1 15**

---

<!-- page:118 -->
Hang e lőállítása 

Miután ez m egtörtént, akkor következik a megfelelő regiszterben m egadott SR szakasz. Az ADSR -generátor regiszterei: 

1. hang AD: 5. regiszter 

1. hang SR: 6. regiszter 

2. hang AD: 12. regiszter 

2. hang SR: 13. regiszter 

3. hang AD: 19. regiszter 

3. hang SR: 20. regiszter 

A 8 bites regiszterek alsó 4 bitje a D, illetve R, felső négy bitje az A, illetve S param éterek értékeit kell tartalmazza (mind a négy paraméter 0-15 között lehet). A regiszterek programozása: 

POKE $+5,A*16+D: POKE S+6,S*16+R 

Ha az 'A' hangot zongoraszerűen akarjuk hallani, akkor gyors felfutást (A=0), lassú lecsengést (D=9) és gyors elengedést (R=0) állítsunk be. A zongorabillentyű nyom vatartási idejét jelenti az 50-es sorban m egadott idő, ennek letelte után lép életbe a 6. regiszterben m egadott S és R érték. Az elm ondottak programja: 

40 POKE S+5,9:POKE $+6,240 

Hullám form ának négyszög-hullám ot választva még két regiszter beállítására van szükség az im pulzusszélesség megadására. E regiszterek: 

1. hang, felső byte: 3. regiszter alsó byte: 2. regiszter 

2. hang, felső byte: 10.regiszter alsó byte: 9. regiszter 

3. hang, felső byte: 17.regiszter alsó byte: 16.regiszter 

Az im pulzusszélességet az impulzus pozitív részének a teljes periódushoz való arányával kell megadni, az arány 0 -tó l 4095-ig változhat. E 12 bites egész szám magasabb helyiértékű 4 bitje adja a felső byte értékét ( 0-15), alacsonyabb helyiértékű 8 bitje pedig az alsó byte értékét (0-255). A mélyebben érdeklődők kedvéért álljon itt egy példa e 12 bites számra. A bináris-decim ális átszámítást a karakterszerkesztésnél láto tt sémában m utatjuk be: 

A 2047-e számérték kb. megfelel az 50 % -os (szabályos) négyszögjelnek. A felső byte értéke a magasabb helyiértékű (csillag előtti) 4 bit, a m egszokott 8 bites számként írva: 

Az alsó byte értéke a további 8 bit (mind =1), azaz 255. Az 1. hangforráson tehát szabályos négyszögjelet kapunk az alábbi utasításokkal: 

POKE S+4,65:POKE S+2,255:POKE S+3,7 

A C64 az eddigieken kívül még sok lehetőséget biztosít a hangprogramozásra. A SÍD három féle szűrőként program ozható: alul-, felü l-, illetve sáváteresztő szűrőként. A szűrőkkel változtathatjuk a hangok felharm onikus struktúráját, így jobban m egközelíthetjük 

116

---

<!-- page:119 -->
az egyes hangszerek hangjai. További szolgáltatás a három hangforrás kimenő jeleinek szinkronizálása, illetve modulálása egymással. Ezeket a m ego ldá soka t kombinálva gyakorlatilag végtelen variációs lehetőséghez juthat a programozó. Harangzúgástól _az_ is m ert zeneművek új hangszereléséig, és soha nem hallott hangzásokig, m indent m eg le - het csinálni. Az igényes zeneprogramozáshoz _az_ em lített szakkönyvön túl csak türelem és idő szükséges. 

A PRIMO és C16 gépekre közölt 'zongora -program ' m egfelelője C64-re: 

117

---

<!-- page:120 -->
###### Hang előállítása 

A program az 1. hangforrást használja. A 80-as sor a hangerőt, a 90-100-as sorok a burkológörbét, a 270-es sor a hullám form át állítja be a billentyűnyom ás után. A 120-as sor kitartja a hangot, majd kikapcsolja. A 140-260-as sorok a billentyűnyom ás alapján a frekvencia beállítását végzik végtelen ciklusban. A zongorázást leállítani < s to p > billentyűvel lehet. 

A 300 - 670- es sorok az eddig látott rakéta-indulás, illetve a jó és rossz válaszra adható hangeffektus egy lehetőségét m utatják be. Mindenképpen érdemes felhasználás előtt e minta listákat ízlés szerint módosítani.

---

<!-- page:121 -->
Programok összefűzése 

###### 9.2. Programok összefűzése
A hangeffektusok általában nem lényegi részei egy oktatóprogram nak - így elkészítésük is többnyire a munka végére marad. Egy-egy jól bevált dallam viszont több program ban felhasználható, nem kell m indig újat kitalálni. Más jellegű programrészek, pl. új karakterek, kérdező rutinok, rajzok szintén alkalmasak lehetnek több programban való felhasználásra. Természetesen könnyebb egy kész listát bepötyögni a gépbe, m int m egírni a m egfelelő program részt. Legkönnyebb azonban a már egyszer m egírt és újra felhasználható program részeket összefűzni, általánosan használható rutinokat kifejleszteni és az egyes program okba szubrutinként beépíteni. A gyakran m eghívandó szubrutinokat legjobb a program elején elhelyezni. Egy szubrutin híváskor ugyanis a gép a legkisebb sorszám tól kezdve keresi a szubrutint - így hamarabb megtalálja. 

Az eddig vázoltak m egvalósítását - program ok összetűzését - a legtöbb gép BASIC nyelve nem segíti alkalmas utasítással. A feladat megoldása azonban nem nehéz, csak a program tárbeli elhelyezéséről kell egy keveset tudni. A Commodore gépek a program után helyezik el a változókat. A program, változók és egyéb, a belső szervezés m iatt fontos adatok tárbeli cím eit (mutatók) a memória alsó 2 Kbyte-ja tartalmazza, C16, Plus/4 és C64 gépeknél is azonosan: 

|BASIC-program kezdőcíme,|alsó|byte:|43 ($2B)|
|---|---|---|---|
||felső|byte:|44 ($2C)|
|V áltozóterület kezdete,|alsó|byte:|45 ($2D)|
||felső|byte:|46 ($2E)|
|Töm bváltozók kezdete,|alsó|byte:|47 ($2F)|
||felső|byte:|48 ($30)|
|Első szabad byte címe,|alsó|byte:|49 ($31)|
||felső|byte:|50 ($32)|

E néhány m utató ism eretében könnyen fűzhetünk össze programokat. Ha a gépbe betöltőnk, elindítunk, vagy listáztatunk egy programot, a gép a 43 és 44 cím ekből veszi a program kezdetét. E címek tartalm a azonban BASIC-programból, vagy parancsból m ódosítható. Az összetűzés elve: 

- A hozzáfűzendő program ot átsorszámozni úgy, hogy a legkisebb sorszám is nagyobb legyen az első program legmagasabb sorszámánál. 

- Az első program ot betölteni. 

- A program kezdetét jelző m utatókat átállítani a program végére. 

- Betölteni a második program ot. 

- Visszaállítani a program kezdetét jelző m utatókat az eredeti értékre. 

A program átsorszám ozását a C16 és Plus/4 gépek a RENUMBER paranccsal elvégzik: 

RENUMBER a,b,c : (c) sorszám tól kezdve átsorszámoz, az új sorszámok (a)-val kezdődnek, a soronkénti növekmény (b). Ha egyik param étert sem írjuk ki, akkor az egész program ot sorszámozza át 10—el kezdve 10-es növekménnyel. Ha véletlenül egy ugró utasításban olyan sorszám szerepel, amilyen a programban nincs - futtatás közben nem feltétlenül kapunk hibajelzést - RENUMBER parancs esetén a program elszállhat. Emiatt átsorszámozás előtt mindenképpen tároljuk a programot. 

A C16 és a Plus/4 felülről kom patibilis a C64-el - azaz a C64 BASIC minden utasítását ismeri, így a C 64-program ok is átsorszámozhatók a C16-on, vagy Plus/4-en. A C64 BASIC-program ok futtathatók is a másik kettőn, amennyiben nem tartalm aznak POKE utasítást (a tárbeli címek eltérnek!). 

119

---

<!-- page:122 -->
**P r o g r a m o k ö s s z e f ű z é s e** 

A z első program betöltése után PRINT PEEK(45) és PRINT PEEK(46) parancsokkal kiolvashatjuk a változóterület kezdőcímét. Ennek értékét kettővel csökkentve kapjuk a program végének címé t, a m it a 43 és 44 címekre kell beírni. A45- ös címen van az alsó byte (alacsonyabb helyiérté k ű byte), ezért ennek számértékét kell 2-ve l csökkenteni. Ha ennek az értéke 0, vagy 1, akkor csökkentve 254, vagy 255 lesz, de ekkor a felső b yte (46-os, cím ) értékét is eggyel csökkenteni kell. A csökkentéssel kapo tt értékeket POKE parancsokkal lehet betölteni a 43, 44 cím ekre. 

A m ásodik program ot a gép a m ódosított cím től kezdi tölteni, így folyam atosan kapcsolódik a már tárban lévő programhoz. 

A m utatók visszaállítása azt jelenti, hogy a 43 és 44 címekre az eredetileg o tt lévő értékeket írjuk vissza - ezt érdemes a m űvelet előtt feljegyezni. Alapesetben ezek az értékek: 

C 16, Plus/4: PEEK(43) = 1 PEEK(44) = 16 C64: PEEK(43) = 1 PEEK(44) = 8 

A PRIMO gépek sem sokban térnek el. A programok tárbeli elhelyezése hasonló, ezért az összefűzés az eddig leírtakkal teljesen azonosan végezhető, csak a cím ek különböznek: 

M ivel a PRIMO gépek nem ism erik a RENUMBER parancsot, ezért a sorszámozási p ro b lémák kikerülésének legegyszerűbb két lehetősége: 

   - Minden program írását 1000-es so rszámmal kezdeni, ekkor a kis so rszámmal írt szubrutinok elférnek előtte. 

- A szubrutinokat egyenként különböző magas sorszámokkal írni (50000 felett), így bárm ely program után elhelyezhetők. 

A Sim on's Basic egyszerű lehetőséget ad a C64- en program ok összetűzésére: 

MERGE < n é v> ,ksz : a < n é v > program ot a (ksz) számú készülékről (1: magnó, 8:floppy) hozzáfűzi a gépben lévőhöz. 

Minden program -összetűzésnél két dologra nagyon ügyeljünk: 

- A betöltendő program minden sorszáma nagyobb legyen a tárban lévő program legmagasabb sorszámánál! 

- A két összefűzendő program ban ne legyenek azonos változók! Ennek az eltévesztése nem okoz feltétlenül hibát, de ha igen, akkor nehéz felfedezni és kijavítani. 

G yakorlott program ozók sokszor az egész program ot szubrutinokból állítják össze. Oktatóprogram nál ez az eljárás kevéssé követhető, de hasznosítható elem eit érdemes átvenni. Az első néhány program elkészítése után m indenkinek kialakul bizonyos program ozói módszere, stílusa. Tulajdonképpen minden program nál csak a felhasználó által láthatók döntik el értékét, nem a program listája, belső szerkezete - ezért: mondhatjuk, hogy utóbbi a program író magánügye. Ennek ellenére érdemes a gyakorlottabb programozók fogásait m egism erni, ötleteket m eríteni program jaikból. 

120

---

<!-- page:123 -->
Játék, verseny, okta tá s 

###### 10. Játék, verseny, oktatás 

###### 10.1. Szaktárgyi játékok
"Az em ber valam ennyi állapota közül épp a játék és csak a játék az, ami teljessé teszi őt" - írta Schiller 1793-ban. Ma az ügyesebbnél ügyesebb gyerm ekjátékok (modellek, lego,stb.) néha jobban vonzzák a szülőket, a szerencsejátékok népszerűek - mindenki játszik valam ilyen formában. A kisgyerm ek fejlődésében nélkülözhetetlen szerepe van a játéknak - a tárgyaknak és a cselekvésnek egyaránt. Az iskolának nem szabad a játékot és a tanulást szembeállítania - ebben csak az utóbbi veszíthet! Az alsó tagozatban még sokszor játékos a tanulás, a felső tagozat és a középiskola komolyabb tanulm ányait is segítheti a játék, a versengés. 

A m agyar nyelv a 'játék' szót kétféle értelemben használja: az angol 'play' és 'garrie' m egfelelőjeként is. A 'play' folyam atos tevékenység általában, míg a 'gam e' egy konkrét véges játékszakasz, magyarul játszmának jobb fordítani. Pedagógiai szem pontból m indkét értelm ezés fontos. A játékos tevékenység kezdetben csak öncélú, később a m otiváció szem pontjából is jelentőssé válhat. A játszma, m int küzdelem, verseny erős nevelő hatású, a problém am egoldó szellemi küzdelem az értelm i fejlődés előm ozdítója. A szám ítógépes játékok az utóbbi években m eghódították a fiatalokat és kevésbé fiatalokat. A sok öncélú lövöldözős játék m ellett nem kevés a hasznos, reflexeket, stratégia kialakítást, gondolkodást fejlesztő játék. Ezért semmiképpen nem szabad kategorikusan elvetni az ism ert játékprogram okat, az iskolában is lehet helye egy autóverseny, futball, stb. programnak. 

Az oktatás számára legnagyobb lehetőséget a szaktárgyak iránti érdeklődést felkeltő, egyes alkalmazásokat gyakorló speciális játékok jelentik, melyekből sajnos kevés van. E fejezetben ilyen játékok készítésére kívánjuk m otiválni az olvasót. 

Az igazán látványos gyorsan mozgó figurákat használó program ok gépi kódban készülnek. Az a tény, hogy a gép értelm ező programjának (BASIC interpreter) nem kell soronként saját nyelvére fordítani a BASIC-sorokat, többszázszoros sebességnövekedést eredményez. A gépi kódú programozás lényegesen több ism eretet kíván, m int a BASIC, de jelentősebb m atem atikai előképzettség nélkül is m egtanulható (Id. ajánló bibliográfia). A C64-en könnyű összehasonlítani a két módszert. Próbáljuk meg ugyanazt a s p rite -o t előállítani és mozgatni BASIC-programmal és a Simon's Basic segédprogram mal (ez gépi kódú rutinokkal mozgat). BASIC-programban úgy gyorsíthatok a mozgások, hogy a ciklusváltozó értéke nem 1 —el, hanem nagyobb számmal növekszik. Term észetesen így a mozgás nem lesz olyan folyam atos, de ez nem m indig baj. A 'HCI' cím ű pro gram érzékelteti, hogy ebből még előnyt is lehet kovácsolni: a molekulák ugráló m ozgását utánozni. 

Versengést lehetővé tevő programokban az esélyegyenlőség m egköveteli, hogy bizonyos kiinduló adatokat véletlenszerűen adjunk, m int kártyában a lapot. Minden szám ítógép rendelkezik úgynevezett véletlenszám -generátorral, amelyik szám elm életi fü g g vé nyek felhasználásával állít elő véletlen számokat. A megfelelő utasítás a Com m odore és PRIMO gépeken azonosan használható: 

RND(X): 0 és 1 közé eső véletlen számot állít elő. Leggyakrabban egy adott intervallum ban van szükségünk véletlen számra: 

121

---

<!-- page:124 -->
Játék, verseny, oktatás 

A=100 + 100*RND(1) : hatására (A) 100 és 200 közé eső véletlen szám lesz. Hogy kapott számunk minél 'véletlenebb' legyen, az alábbi m ódszert javasoljuk: 

10 A=RND(0) 

20 A =100+100*RND( 1) 

A továbbiakban két olyan játékot m utatunk be részletesebben, amelyek ugyan a kémia tantárgy népszerűsítését szolgálják, de szerkezetük és m egoldásaik könnyen átültethetők más témára. 

A már em lített 'Titrálás' című játék lényege: véletlenszerűen adott m ennyiségű oldatot kell ism ert oldattal "m egtitrálni", a program a pontosságot és gyorsaságot értékeli. A szükséges tudnivalók után felhasználói kérésre kezdődik a játék (Id. folyam atábra): 

- Véletlenszerűen adja a titrálandó mennyiséget, nullázza az időt, és a m érőoldat m ennyiségét: 1160-1180-as sorok. 

- Kirajzolja a poharat és a bürettát, közben elsötétítve a képernyőt: 2350-2600-as sorok. 

- Bekéri a m érőoldat egy gom bnyom ásra eső mennyiségét (X):1230-1240-es sorok. - Megvizsgálja a billentyűzetet : 'S' (=stop), vagy 'M' (=még) billentyű le tt-e lenyomva, ha más, akkor az 1320-as sor visszaküld a billentyűvizsgálatra - azaz más betűk hatástalanok: 1260, 1280 és 1300-as sorok. 

- 'S' betű esetén megvizsgálja, hogy a hozzáengedett m érőoldat (B) elérte-e a pohárban lévő (A) m ennyiséget: ha igen, továbbküld a m ásodik játékra, ha nem, akkor újra kezdeti a játékot, de az eddigi idő kárbaveszett: 1340-1350-es sorok. 

- 'M' betű esetén m egnöveli B értékét, meghívja a cseppentést rajzoló rutint, kiírja B új értékét: 128-1290-es sorok. 

- Megvizsgálja, van-e még mérőoldatunk, B nem nagyobb-e 20-nál. Ha igen, akkor kiírja és a m ásodik játékra küld: 1310-es sor. 

- Ha van még m érőoldat, akkor megvizsgálja, hogy a hozzáengedett m érőoldat m ennyisége (B) elérte-e már a m eghatározandó oldat mennyiségét (A), ha igen, akkor színátcsapást m utat és visszatér a billentyűvizsgálatra: 1330-as sor. 

- Ha még nem érte el A értékét, akkor megvizsgálja, hogy m egközelítette-e 0.05-nál jobban. Ha igen akkor színt halványít és visszatér a billentyűvizsgálatra: 13151320-as sorok. 

A program azzal is utánozza a valódi titrálást, hogy figyelm etlen munka esetén lehet túltitráln i, azaz átcsapás után is engedi a további hozzácsepegtetést, amíg el nem fogy a m érőoldat. Az alábbi lista C16, illetve Plus/4 gépen fut, a rajzoló rutinok kivételével C64-en is. A blokkséma alapján azonban bármilyen gépre könnyen átírható. 

122

---

<!-- page:125 -->
Játék, verseny, okta tá s 

123

---

<!-- page:126 -->
**J á té k ,** verseny, oktatás 

124

---

<!-- page:127 -->
**Játék, verseny, okiai** _h_ **s** 

A 'HCI' nevű program ban (C64) joystickkel vezérelhető HCI-molekulával kell minél többet eltalálni a képernyőn lassan 'átdiffundáló' am m ónia-m olekulák közül. A program a találatok számát és a gyorsaságot értékeli. Hat játszm át engedélyez, m indegyikben máshová helyezett 'adszorbensek' veszélyeztetik a 'vadászó' HCI-m olekulát: ütközve elnyelik (egy játszma elvész). A mozgás sebességét a felhasználó adhatja meg (K), értéke 5 és 10 között lehet. A program folyam atábrája valamivel egyszerűbb az előzőnél, de a lista sokkal hosszabb a sprite-ok, illetve a joystick miatt. A közölt lista jelentősen rövidíthető ON...GOTO és DATA utasítások felhasználásával, de a könnyebb érthetőség m iatt ezt nem tettük meg. 

A program a szükséges tudnivalók közlése után felhasználói kérésre indul: 

- Bekéri a kívánt sebességet: 250-330-as sorok. 

- Időt, játszm ák számát, találatok számát nullázza, sprite -okat definiálja: 360-520-as sorok. 

- Megvizsgálja a játszmák számát, ha nagyobb 6-nál, a sprite -okat letiltja, értékelésre küld, különben továbbenged: 470-es sor. 

- Elindítja a ciklust: 530-as sor (940-ig). 

- HC I-sprite induló koordinátáit megadja véletlen ingadozással:550-es sor 

- A joystick állása alapján frissíti az X,Y koordinátákat: 560-760-as sorok. 

- A többi sprite koordinátáinak értéket ad: 790-850-es sorok. 

- Lekérdezi a 7. sprite (HCI) és a háttér ütközését: 860-as sor, ha nincs ütközés, továbbenged. 

- Ha tö rtén t ütközés, büntet: időveszteség, visszaküldés: 1040-1050-es sorok. 

- Lekérdezi a 7. sprite másik sprite-okkal való ütközését, ha nincs, m ehet tovább a ciklus: 870-940-es sorok. 

- Ha van ütközés, a "lelőtt" sp rite -o t pillanatra letiltja, a találatok számát növeli és folytatja a ciklust (a lelőtt sp rite -o t a következő pozícióban újra engedélyezi):9501010-es sorok. 

A folyam atábra elem eit term észetesen a programban másképpen is meg lehet fogalm azni. Ugyanakkor a folyam atábra tartalm át bárm ely m ikroszám ítógépen m egvalósíthatjuk, ha a sprite-okat egy-egy karakterrel (vag y több együttm ozgatottal, m ódosítottal) helyettesítjük. Egy óvodásoknak való játék: a 7. sprite legyen a 'pí' betű, m int kutya, a többi sprite pedig 'Ö' betű, m int macska! 

**125**

---

<!-- page:128 -->
Játék, verseny, oktatás 

126

---

<!-- page:129 -->
**J á té k , verseny, oktatás** 

**127**

---

<!-- page:130 -->
Játék, verseny, oktatás 

128

---

<!-- page:131 -->
Játék, verseny, okta tá s 

A két példából látható, hogy bárm elyik term észettudom ányos tantárgyban könnyen ta lálható egyszerű játéklehetőség valamilyen élőlény, részecske mozgatásával, valam ilyen m érhető mennyiség meghatározásával , stb. kapcsolatban. A humán tantárgyak terü le tén talán még nagyobb szükség lenne ilyen szaktárgyi játékokra, mivel e tárgyaktól é rthetően távolabb áll a számítógép. 

###### 10.2. Programvédelem
A játékprogram okat szokták leggyakrabban engedély nélkül másolni, ezért kívánkozik ide néhány gondolat a program védelem ről. A kereskedelemben vásárolható kész program ok m indegyike kom oly módszerekkel lett védve. E program ok lemásolása gyakorlott programozóknak is nehéz feladat: a szerzők arra törekednek, hogy a védelem m egfejtése olyan nagy munka legyen, amely már nem éri meg. Saját célra készített program nál m iért lenne szükség védelemre? Elsősorban azért, hogy a valam ennyit hozzáértő tanuló ne tudja megnézni a megoldásokat, ne tudja lemásolni, esetleg elrontani. Erre a célra igen egyszerű módszerek is megfelelnek, hiszen egy számítógéphez kitűnően értő tanuló sem "babrálhat" sokáig a programmal, úgy, hogy a tanár ne vegye észre. Gyakorlatilag a listázás, vagy a program megállításának letiltása már elegendő esetünkben. A to vá b biakban ezekre a tiltásokra adunk ötleteket. 

129

---

<!-- page:132 -->
**J á t é k ,** verseny, **o k t a t á s** 

A listázást nehezen használhatóvá tehetjük a sorszámkiíratás tiltásával (C64 és C16, Plus/4): 

POKE 22,35 

engedélyezés: 

POKE 22,25 A listázást teljesen m egtiltja: 

POKE 775,191 : C64 (engedélyezi: POKE 775,167) POKE 774,187 : C16, Plus/4 (eng: POKE 774,110) POKE 16863,195,204,6 : PRIMO 

A listázás letiltásával a program ok még m egállíthatók és másolhatók. A SAVE parancsot is lehet hatástalanítani: 

POKE 819,246 : C64 (eng: POKE 819,245) POKE 816,136 : C16, Plus/4 (eng: POKE 816,164) 

Az eddigieket a program elejére beírva a program elindításával fejtik ki hatásukat, de parancsként is használhatók. A C64-en a RUN/STOP és a RESTORE billentyűket, a PRIMO gépeken a RESET-gombot megnyomva a program _leáll és a gép_ alapállapotba kerül: a programba írt fenti utasítások hatása elvész. Ezért ezeket is le kell tiltani. A STOP tiltása: 

POKE 808,239 : C64 POKE 806,103 : C16, Plus/4 

Visszakapcsolás: 

POKE 808,237 : C64 POKE 806,101 : C16, Plus/4 

A C64-en a RUN/STOP és a RESTORE együttes tiltását érjük el az alábbi utasítással: 

POKE 808,254 , engedélyezés: POKE 808,237 

Ebben az esetben nem lehet a program ot megállítani, s ha az utolsó program sor GOTO-val az elsőre küld vissza, akkor kemény dió belenézni a programba. A PRIMO RÉSÉT gom bját az NMI kikapcsolásával lehet letiltani: 

POKE 16443,PEEK(16443)AND 127:OUT 0,PEEK(16443) 

Engedélyezés: 

POKE 16443,PEEK( 16443) OR 128: OUT 0,PEEK(16443) 

A C16 és Plus/4 gépek RESET gom bját nem lehet ilyen egyszerűen letiltani, de nem is olyan fontos. E gépek csak a STOP és RESET egyidejű lenyomásával kerülnek a másik két géphez hasonlóan alapállapotba. A STOP gom bot letiltva a RESET úgy szakítja meg a program ot, hogy a BASIC-m utatókat is elállítja, tehát "am atőr" számára elvesz a program : HUN, vagy LIST parancs nem találja a programot. 

Nem interaktív program oknál (pl. szimuláció) letilthatjuk a teljes billentyűzetet, ekkor bárm it csinálunk, fut a program. 

POKE 649,0 : C64 POKE 1343,0 : C16 és Plus/4 POKE 16408,195 : PRIMO 

130

---

<!-- page:133 -->
**J á té k ,** verseny, okta tá s 

A C64 népszerű segédprogram ja a Simon's Basic is ad lehetőséget többféle védelemre, az alábbi könyv több gépre átvihető ötleteket mutat: 

H.T.WELTNER: Tippek és trükkök a C64-hez. Data Becker- 

-N ovotrade, Budapest 1986. 

A program védelem m el kapcsolatban hívjuk fel a figyelm et arra, hogy a kereskedelem - ben készén kaphatók olyan gyorstöltő programok, melyek a be töltött program ot azonnal indítják, nem adva lehetőséget a programban lévő védelem futtatás előtti kijátszására. Az autom atikus indítás másik lehetősége, hogy betöltőprogram ot készítünk, a program ból tö ltö tt új program automatikusan indul: 

10 rem "Betöltőprogram " 

20 load''név" 

Ha kazettáról töltünk, előtte a magnó PLAY gombja lenyomva kell legyen! 

Befejezésül egy lényeges tanács: mindig legyen egy nem védett "törzspéldányunk" a program okból, nehogy a védelemmel öngólt rúgjunk! 

131

---

<!-- page:134 -->
A d a tfe ld o lg o zá s 

###### 11. Egyéb iskolai felhasználások 

###### 11.1. **Adatfeldolgozás** 

A mai iskolákban rengeteg az olyan nem oktatási feladat, amely szám ítógéppel segíthető lenne. A pedagógusokra nagy terhet rónak az adm inisztrációs feladatok: statisztikák készítése, felm érések értékelése, jelentések és beszámolók írása, leltározási munkák, könyvelések, órarend készítés, helyettesítések nyilvántartása, stb. Mindezek és még sok egyéb feladat m egoldható számítógéppel. Egy viszonylag nagy iskola teljes adm inisztrációját képes lenne ellátni a m egfelelő perifériákkal rendelkező m ikroszám ítógép egy iskolai adm inisztrátor kezelésében - akinek nem kell értenie a program íráshoz. Léteznek ilyen célú program ok, de egy központi szerv könnyen készíttethetne minden iskolai feladatot ellátó program csom agot. Iskolánként mindössze egy lem ezm eghajtó és egy nyom tató szükséges a m eglévő m ikroszám ítógép mellé - 1987-ben sok iskola vásárolhatott m indössze 15-20 ezer forintos áron ilyen perifériákat. 

Néhány egyszerű, de a tanítás szem pontjából is hasznos lehetőséget szeretnénk ebben a fejezetben bem utatni. 

A m ikroszám ítógépek jó grafikai képességeit kihasználhatjuk különböző grafikonok készítésére, sőt egy ilyen program ot megfogalm azhatunk általánosan: fizikai, kémiai, te ch nikai tananyagokban, vagy a pedagógiai statisztikában összetartozó értékpárok ábrázolásával törvények felism erését könnyíthetjük anélkül, hogy a konkrét tananyaghoz kellene ezért program ot írni. Egy nagyon egyszerű, de a fenti célra alkalmas kis program fo lyamatábrája, és a C16 vagy Plus/4 gépen futó listája: 

132

---

<!-- page:135 -->
**A d a t f e ld o lg o z á s** 

Grafikus képernyőre a CHAR utasítással csak sztringeket lehet kiíratni, változó aktuális értékét közvetlenül nem, ezért szükséges egy kis trükk: X I, X2, Y1, Y2 értékét az STR$ függvény sztringként állítja elő, így már ki lehet írni. 

A 170-180-as sorok állítják elő azt az arányossági tényezőt (XL, YL), amely a kirajzolt koordinátarendszer és a beadott szélső értékek közti viszonyt fejezi ki. Az ábrázolandó pozíciókat a beadott adatpárok ezekkel való szorzásával kaphatjuk meg (250 -es sor). A 230-240-es sorok arra a gyakori esetre alkalmazzák a program ot, am ikor az ábrázolandó legkisebb érték 1-nél kisebb (többnyire 0). A 200-260-as sorok közötti ciklus folyam atosan végzi az adatbekérést, átszám olást és rajzolást, a ciklusból kilépni - azaz a program ot befejezni - 0,0 értékpár beadásával lehet (220-as sor). A következő ábra egy lehetséges képernyőt mutat: 

A tudom ányok fejlődésének egyik fokm érője a kvantitatív módszerek alkalmazása. A pedagógiában néhány évtizede kezdődött a matematikai statisztika intenzív felhasználása, a széles körű, összehasonlító eredményvizsgálatok. Az eredménymérés elsődleges feladata a visszacsatolás a pedagógus számára, aki ez alapján határozhatja meg további stratégiáját - így valósul meg az oktatási folyam at irányítása. Az eredm énym érés másik fontos feladata lehet hipotézisek értékelése, a hipotézisek igazolására szervezett kísérletek eredm ényeinek egzakt vizsgálata, különböző módszerek hatékonyságának m egállapítása. Az ilyen pedagógiai vizsgálatoknak sok buktatója van: a minta kiválasztása, a mérés objektivitása, az adatok csoportosítása és feldolgozása. A buktatók elkerülését bőséges szakirodalom segíti [22,23,24], a továbbiakban két "rövid program m al ötle te t adunk a m ikroszám ítógépek bevonására. A pedagógiában m egszokott átlag (számtani közép) sokszor a lényeget fedi el, ezért szükséges a szórás vizsgálata is. Két eredm énysor közötti különbség sokszor vezet egy tanítási módszer túlértékelésére, am it egy t-p ró b a elvégzésével megelőzhetünk. 

A számtani közép, vagyis az átlag kiszámítását minden pedagógus jól ismeri: az adatokat összeadjuk és elosztjuk az adatok számával, precízen: 

Az átlag nem ad inform ációt az adatok közötti eltérésekről, amely a pedagógiában igen fontos. 10 db. jeles és 10 db. elégtelen osztályzat átlaga ugyanaz, m int 20 db. közepesé. Az adatok szóródását több számszerű jellemzővel vizsgálhatjuk. A standard eltérés (S) - am it többnyire egyszerűen szórásnak neveznek - azt jelenti, hogy mekkora az egyes 

133

---

<!-- page:136 -->
###### Adatfeldolgozás 

adatok átlagos eltérése az adatok átlagától, míg a relatív szórás (V) ezt az eltérést az átlag százalékában fejezi ki, ezért alkalmasabb az összehasonlításokra: 

adatsor között fennálló összefüggés szorosságának megállapítása. Egy valódi példa: a term észettudom ányok egybehangolt oktatási kísérlete során m egvizsgáltuk az egyes term észettudom ányos tárgyak eredményei közötti korrelációt az egybehangolt tananyagot tanuló és a többi osztálynál egyaránt [25]. A korrelációs együttható (r) értéke utal a kapcsolat szorosságára: r=0.75 fele tt szoros, r=0.6-0.75 között közepes, r< 0 .5 esetén laza az összefüggés (r értéke 0-1 között lehet). A korrelációs együttható kiszámítása: 

A szignifikanciavizsgálat két eredmény közötti különbség okát kutatja. A pedagógiai jelenségekben nagy szerepe van a véletlennek, ezért pl. két osztály teljesítm ényében m utatkozó különbség nem biztos, hogy lényeges, tartalm i különbséget jelent. E kérdés eldöntésében segít a szignifikanciavizsgálat. Itt nem m ehetünk részletekbe, m indössze az egyik leggyakrabban használt számítási módra közlünk m intaprogram ot. A kétm intás t-p ró b a eldönti, hogy a m atem atikai statisztika szerint két eredm énysor közötti különbség szignifikáns (lényeges, valódi), vagy csak véletlen tényezőkre vezethető vissza biztonsággal. Az alábbi képlettel kiszám ított t-é rté ke t össze kell hasonlítani a m egfelelő táblázat [24] adatával, amennyiben annál nagyobb, úgy a két adatsor között szignifikáns a különbség: 

legjobbjai (pl.TI 58, 59) bizonyos ilyen statisztikai számításokra tartalm aznak kész programokat. M ikroszám ítógéppel azonban igen gyorsan és kényelmesen végezhetjük el az ilyen vizsgálatokat. A beírt adatok a képernyőn ellenőrizhetők (RETURN előtt), az eredmény néhány másodperc alatt készen van. Az ilyen számítások program jaiban a lénye

134

---

<!-- page:137 -->
A d a tfe ld o lg o zá s 

ges különbség az eddig tárgyaltakhoz képest, hogy a programnak tárolni kell és szám ítás közben többször újra felhasználni az adatokat. E műveleteket egyszerű ciklusokkal könnyen elvégezhetjük. 

A kedves olvasó m ost ért el ahhoz a ponthoz, ahonnan kezdve egy hivatásos programozó is program nak nevezné a leírt listákat. Ebben van egy kis túlzás, de az kétségtelen, hogy az eddigi program ok - és módszereik - csak oktatásra vagy játékra alkalm asak. A gyakorlati életben alkalm azott számítástechnika (adatfeldolgozás, nyilvántartás, tervezés, stb.) a továbbiakban látható kis programokhoz hasonló elemekből építkezik. 

Az eddig lá to tt folyam atábrák inkább a tanítás szem pontjából próbálták bem utatni a feladat megoldását, ezért jelöléseik nem a számítástechnikában elfogadottaknak m egfelelőek voltak. M ost célszerűnek látszik megismerkedni néhány szabványos jelöléssel: 

Határoló blokk (stop, vagy start) 

Beviteli, illetve kiviteli blokk Itt a program adatot vár, vagy ad. 

Általános m űveleti blokk A BASIC-ben lehetséges m űveleteket tartalmazhatja. 

Elágazási, vagy döntési blokk Egy feltételtől függően két irányban folytatódhat a program. 

Egy máshol már részletezett, egyetlen start, illetve stop-blokkal határolt eljárás. 

135

---

<!-- page:138 -->
A d a tfe ld o lg o zá s 

Az egyértelm ű m űveleti előírást, m űveletsorozatot (pl.: vedd le a kagylót-dobj be két forin to t-vá rd a búgó hangot...), amely valam ilyen feladat m egoldását eredményezi algoritm usnak szokás nevezni. A t-prób a szám ítási algoritm usának megtervezése a probléma lényegének m egoldását jelenti, a konkrét gépre való program megírása gyakorlott program ozónak már csak rutinfeladat, de kezdőnek sem nehéz. 

E kitérő után térjünk vissza az adatbevitel és tárolás megoldásához. Nagyobb m ennyiségű adatot indexes változók értékeiként töm bökben lehet tárolni, előtte a töm böket dim enzionálni kell, azaz m egfelelő tárhelyet biztosítani. Az adatok beolvasása és a töm bökből való kiolvasása egyaránt ciklusokkal oldható meg. A jobb oldalon látható egy beolvasási ciklus folyam atábrája (N számú adatra): 

A folyam atábra kódolása a m egfelelő BASIC-program megírása: 

10 INPUT N 20 DIM X(N) 30 l=0 40 1=1+1 50. INPUT X(l) 60 IF K N THEN 40 70 END 

Ez a kis program N számú adatot beolvas és tárol. A ciklust másképpen is szervezhetjük, a FOR...NEXT utasításpárral: 

30 FÓR 1=1 TO N 40 INPUT X(l) 50 NEXT I 60 END 

Ez utóbbi m egoldás a m egszokottabb, gyorsabb. 

Az adatok összegzését tartalm azó képletek alapján való számítás is ciklussal oldható meg. A f-p ró b a egy részképlete: 

136

---

<!-- page:139 -->
A d a tfe ld o lg o zá s 

A kiszámítás folyamatábrája: 

Term észetesen ezt a folyam atrészt meg kell előzze az adatbevitel, amely egy töm bben letárolta az X(l) adatokat, ez a program m odul onnan olvas. A megfelelő lista: 

100 Q1=0 

110 FÓR 1=1 TO ISI 120 Q1=Q1+(X(I)-M1)!2 130 NEXT I 

Ez a program rész semmi "láthatót" nem csinál, csak a m eglévő adatokból és a már kiszám ított M1 (átlag) értékéből kiszámol valam it és ezt Q1 változó értékeként tárolja a további felhasznalasig. Amennyiben érdekes Q1 értéke, term észetesen egy PRINT utasítással ki is lehet íratni. 

A következő oldalon látható a kétmintás t-prób a kiszámításának folyam atábrája, és a bárm ely gépen m űködő BASIC-programja. 

137

---

<!-- page:140 -->
A d a tfe ld o lg o zá s 

100 rém "t-pro ba " 110 inpuf'adatok szama 1.=";n 120 input"adatok szama 2.=";m 130 dim x(n),y(m) 140 print" 1. adatsor" 150 fó r i=1 to n 160 input x(i) 170 next i 180 print"2.adatsor" 190 fó r j=1 to m 200 input v(j) 210 next j 220 s1=0 230 fó r i=1 to n 240 s1=s1+x(i) 250 next i 260 m 1=s1/n 270 print" 1. atlag=";m1 280 s2=0 290 fó r j=1 to m 300 s2=s2+y(j) 310 next j 320 m 2=s2/m 330 print"2. atlag=";m2 340 q1=0 350 fó r i=1 to n 360 q1=q1+(x(i)-m 1)t 2 370 next i 380 d1=sqr(q1/n) 390 print" 1. standard elteres=";d1 400 q2=0 410 fó r j=1 to m 420 q2=q2+(y(j)-m 2)t 2 430 next j 440 d2=sqr(q2/m ) 450 print"2. standard elteres=";d2 460 t=(m 1-m 2)/sqr((q1+q2)*(n+m )/ ((n+m -2)*n*m )) 470 print "t=";t 480 end 

138

---

<!-- page:141 -->
A d a tfe ld o lg o zá s 

A korrelációs együttható kiszámítása hasonló programmal lehetséges. A lá to tt képlet alapján való számítás folyamatábrája, és a BASIC-program (bármely gépre): 

139

---

<!-- page:142 -->
###### A d a tfe ld o lg o zá s 

Észrevehetjük, hogy az ilyen program ok mennyire kevéssé gépfüggőek. A program írás lényege a megoldás algoritm usának elkészítése, a folyam atábra (m űveletterv) összeállítása. Ennek ism eretében már kevés gyakorlattal bármilyen gépre m egírhatjuk a programot, szerencsés esetben - m int fent - csak a legáltalánosabb (minden gépen azonos) utasításokra van szükségünk. 

Több iskolai adm inisztrációs feladatra lehet kész program okat kapni, ilyen az órarendkészítés is. Elképzelhető, hogy ideális esetben (kevés osztály, sok tanár, sok terem ) ezekkel a program okkal lehet jó órarendet készíteni. A valóság azonban sok nehezen param éterezhető kívánságot tám aszt az órarendekkel szemben: személyes kívánságok, szaktanterm ek, kísérletes tárgyak igényei, stb. Általános tapasztalatok szerint még sokáig megmarad az órarend hagyományos készítése... 

A pedagógiai - statisztikai vizsgálatokat segítő program ok készítéséről m ondottakat összefoglalva egy javasolt munkaszervezési sorrend: 

- Alapos szakirodalmi tájékozódás a statisztikai m utatók pontos értelm ezéséről. - a vizsgálat pontos céljának és majdani következtetéseink korlátainak m egállapítása. 

- A számítási képletek kisebb részekre bontása (bonyolultabb képleteknél). 

- Az egyes rész-szám ítások folyam atábráinak kidolgozása. 

- A rész-szám ítások eredményeinek képlet szerinti összegzéséhez szükséges fo lya matábra (főprogram ) kidolgozása. 

- Az adatbevitel és tárolás folyam atának megszervezése (folyamatábra). 

- Az adatok kiíratásának megszervezése. 

- A program megírása. 

- Kipróbálás ism ert adatok (szakirodalom), vagy egyszerű számokból kézzel kiszám olt eredm ények alapján. * 

140

---

<!-- page:143 -->
Perifériák 

###### 11.2. Perifériák
Perifériáknak szokás nevezni a számitógépek központi egységéhez csatolható különböző készülékeket, melyek megléte nem feltétele a számítógép működésének. A m ikroszám ítógépek leggyakoribb perifériái: 

- kazettás egység (magnó) 

- m ágneslem ez-m eghajtó (floppy) 

- nyom tató 

- botkorm ány (joystick), fényceruza 

A Com m odore gépeket rendszerint speciális kazettás egységükkel együtt forgalmazzák, míg a PRIMO, TVC és a legtöbb mikrogép kommersz m agnetofont használ kazettás egységként. E magnók olcsó, egyszerű kazettákon tárolnak adatokat, program okat, de csak sorosan, ezért használatuk kényelmetlen. Legjobb kizárólag rövid játékidejű kazettát használni és minden program ot külön kazettán tárolni - így a keresgélés kiküszöbölésével csökkenthetjük a magnók lassúsága m iatti időveszteséget. Feltétlenül indokolt többféle gyorstöltő program ot (turbó) is beszerezni a kereskedelemtől, vagy gyakorlottabb program ozóktól. Ezek a program ok 10-15-szörösére sűrítik az adatokat, így ennyiszer gyorsabb a betöltés és kimentés, ennyivel kevesebb szalag szükséges. Néhány tu r- bo-program címe: HER-turbo, Turbo-16, Turbo-64, Turbo Typ. 

A m ágneslem ez-m eghajtó (floppy disk drive), vagy floppy lényegesen nagyobb hatásfokú adat- és program tárolást valósít meg, sajnos az ára az alapgépek árának 2 -3 -s z o ro - sa. Ezek a készülékek kisméretű hajlékony mágneslemezt használnak tárolásra, egy lemez kapacitása kb. 170 Kbyte. A lemezmeghajtóknak saját m ikroprocesszoruk és operációs rendszerük van, képesek bizonyos tevékenységeket a szám ítógép utasításai után önállóan végezni, miközben a számítógép más feladatot hajt végre. 

Hazánkban legjobban elterjedt a Commodore cég VIC 1540/1541 típusú készüléke, mely minden Com m odore géphez - m egfelelő interface segítségével egyéb gépekhez is (pl. PRIMO) - csatlakoztatható. Floppy segítségével megoldhatjuk C64 program ok C16, vagy Plus/4 gépbe töltését, ami az eltérő kazettás egységekkel közvetlenül nem lehetséges. Mivel a C16 és Plus/4 felülről kom patibilis a C64-el, ezért minden olyan C64-re írt BASIC-program, amelyik nem tartalm az gépi kódú részeket,.POKE és PEEK utasításokat, futta tható a C16-on és Plus/4-en. C64-program ok fejlesztéséhez is igénybevehetünk Plus/4, illetve C16 gépet olyan műveletekhez, amelyeket a C64 nem tud,pl. átsorszám o- zás, DELETE parancs. A C 16—nál azonban a jóval kisebb tárkapacitás akadályt jelenthet. 

A nyom tató a képernyőhöz hasonló output (kimeneti) eszköz, de a vezérlő karakterek értelm e más, m int a képernyőn. A nagyobb gépekhez egyszerre egész sorokat nyom tató igen gyors sornyom tatókat használnák, míg a mikrogépekhez szinte kizárólag m átrixnyom tatókat. Az elnevezés arra utal, hogy a képernyőhöz hasonlóan pl. 8x8-as, vagy egyéb m éretű pontrácsból áll össze egy kinyom tatott karakter. A papír előtt gyorsan m ozgó nyom tatófejben egymás felett 7-9 tű van, melyek im pulzust kapva rácsapnak a festékszalagra, ami a papírhoz nyomódva pontot hagy. A legtöbb ilyen nyom tató m ásodpercenként 20-100 karaktert képes kinyom tatni, a gyorsabbak nemcsak balról jobbra tudnak írni, hanem visszafelé is, így nincs üresjáratuk. 

A nyom tatók saját ROM-jukban tárolják a nyom tatható karakterek képeit, a Com m odore nyom tatói (MPS 801,MPS 802) az alapgépről ism ert grafikus karaktereket is. A m odernebbek (pl. MPS 1000) többféle nemzeti karakterkészletet is tárolnak, és a szám ítógép segítségével szerkeszthetünk tetszőleges új karaktereket. A nyom tatók egy része rendelkezik pontgrafikus üzemmóddal, amelyben a grafikánál látottakhoz hasonlóan rajzok 

141

---

<!-- page:144 -->
###### Perifériák 

készíthetők. Sajnos még a Com m odore nyom tatói sem teljesen kom patibilisek, röviden a legism ertebbek: 

MPS 801 és 803 karakteres és grafikus üzemmód, sorsűrűség állandó. MPS 802 : csak karakteres üzemmód, sorsűrűség programozható. MPS 1000: előző kettővel felülről kom patibilis, nemzeti karakterkészletek, IBM gépekkel is kapcsolható. 

A nyom tatók elsőrendű felhasználása a program listák kinyomtatása. Aki írt már hosszabb program ot, az tudja, milyen nehéz program írás közben a hosszú listában a képernyőn kikeresni bizonyos elágazásokat, értékadásokat, stb -t. A nyom tatóknak azonban ennél sokkal nagyobb a jelentőségük, elsősorban két területen: rajzeszközként és írógépként. 

A grafikus üzemmóddal rendelkező nyom tatók képesek a képernyő tartalm ának papírra írására. Erre a célra egy külön program, úgynevezett 'hard copy' szükséges. Az eredeti program m al - vagy parancs módban - elkészített rajz után GRAPHIC 0 (C16, Plus/4) utasítással karakteres üzemmódba váltunk, NEW paranccsal töröljük a program ot (a tö rlés nem minden hard copy program nál kötelező) és betöltjük a 'hard copy' program ot. Ezután a m egadott módon elindítva papírra másolja a - képernyőn nem is látszó - grafikus képernyőtartalm at. M egoldható a programba épített rajzoló szubrutin is, am elyik felhasználói kívánságra kinyom tatja az aktuális grafikus képernyőtartalm at. Egy ilyen program listája m egtalálható Ury L.: Commodore C-16, C -1 16 című könyvének (LSI ATSZ kiadás) 236. oldalán. A C64 népszerű segédprogramja, a Simon's Basic rendelkezik nyom tató parancsokkal: 

COPY : a grafikus képernyő-tartalm at nyomtatja HRDCPY : a karakteres képernyő-tartalm at nyomtatja 

A tanításban kitűnően lehet hasznosítani a nyom tatókat. A tanulók munkája végeztével, vagy akár közben írásbeli értékelést adhatunk, jutalom ként rajzot, díszes oklevelet, stb. Az előző fejezetben leírt grafikon-program hoz is hozzákapcsolható a kész grafikont kinyom tató program. 

A nyom tatók írógépkénti alkalmazása napjainkban egyre jobban terjed. Sokféle szövegszerkesztő program van forgalom ban, a Plus/4 alapkiépítésben tartalm az ilyen programot. A jobb szövegszerkesztő program ok többféle nyom tatót tudnak kezelni, sőt m egfelelő interface közbeiktatásával IBM, vagy ROBOTRON villanyírógépet is. Szinte minden m ikroszám ítógéphez kaphatók szövegszerkesztő program ok kazettán, vagy lemezen. A legelterjedtebb hazánkban a C64-en futó 'EASY SCRIPT' nevű program, m elynek több 'm agyarított' - azaz ékezetes betűket is író - változata ismeretes. 

A szövegszerkesztő program ok szabad form átum os bevitelt biztosítanak, azaz gépeléskor nem kell sem m ire figyelni, csak a szövegre. A sorok hosszát, sorközt, lapszámozást, jobbra, balra igazítást, stB. form átum parancsokkal állíthatjuk be gépelés előtt, vagy után. A képernyőn a kiviteli form átum nak megfelelő alakban is végignézhetjük a szöveget nyom tatás előtt. Bármikor lehet a szövegben javítani, szavakat, mondatokat, bekezdéseket áthelyezni, törölni, beszúrni. Az elkészített iratok lemezen, vagy kazettán tá ro lhatók, így később újrafelhasználhatok m ódosíthatók. Az EASY SCRIPT postai szerkesztésre is alkalmas: m egadott listán szereplő címekre megcímezi az iratokat, körleveleket, kitölt űrlapokat, stb. A kom m unális ellátást végző vállalatok rendszerint nagyszám ítógépekkel készítik a számlákat, de ugyanezt - kevesebb adattal - egy m ikroszám ítógépes szövegszerkesztővel is elvégezhetjük. 

Összefoglalva elm ondhatjuk, hogy egy titkárnő, vagy sokat gépelő, levelező szakember szövegszerkesztőt m egism erve többet nem akar nélküle dolgozni. 

142

---

<!-- page:145 -->
Iro d a lo m je g yzé k 

###### 12. Irodalomjegyzék 

###### 12.1 Hivatkozások 

1. B.F.Skinner: The Science of learning and the art of teaching. Harvard Educational Review,1954. 

2. G. Leith: Second thoughts of programmed learning. London, 1969. 

3. N.A.Crowder: Autom atic teaching.Wiley,New York,1959. 

4. Deák L,Gyülvészi P.: Módszertani Közlemények, XIV.évf. 278-280.p. 1974. 

5. Deák L.: Módszertani Közlemények XV.évf. 34-38.p. 1975. 

6. Deák L.: A tanulm ányi teljesítm ény ellenőrzése a magyar felsőoktatásban. Tanulm ánykötet, FPK Budapest, 1979. 304-334.p. 

7. Kiss Á.: A tanulás programozása. Tankönyvkidó, Budapest, 1973 

8. Sárik T.: A Kémia Tanítása. 1971. 33.p. 

9. Garami K.: A program ozott oktatás. Eredmények és feladatok. OPI, Budapest, 1969. 247.p. 

10. M ichalovszky Cs.-né: Programozás a kémiában. Tankönyvkiadó, Budapest, 1971. 

11. J.B.Pattison: Program ozott bevezetés a gáz-folyadék kromatográfiába. Műszaki Könyvkiadó, Budapest, 1975. 

12. Szabó S.-né: Pécsi Tanárképző Főiskola Tudományos Közleményei. Tom.18.Ser.6. 1974. 

13. Szebeni Sz.,Müllner E.: Szakmódszertani Közlemények ELTE TTK Vili. 95.p. 1975. 

14. Fürjes J.,Biszterszky E.: Tanítógépek és programok. OMKDK, Budapest, 1972. 

15. W.R.Fuchs: Az új tanulási módszerek. Közgazdasági és Jogi Könyvkiadó, Budapest,1971. 

16. Vári P.: A program ozott oktatás új irányzatainak kritikai elemzése. OOK, Veszprém, 1982. 

17. C.Kupisiewicz: Felsőoktatási Szemle 24. 481.p. 1975. 

143

---

<!-- page:146 -->
Iro d a lo m je g yzé k 

18. J.S.Bruner: Az oktatás folyamata. Tankönyvkiadó Budapest, 1968. 

19. Deák L.,Dévényi l.-né,Siposné Kedves É.: Kémia 8. Tankönyvkiadó, Budapest, 1987. 

20. Agócs L: A Fizika Tanítása XXIV. 2. 60.p. 1986. 

21. Fürjes J.-Biszterszky E.: Tanítógépek és programok. OMKDK Budapest, 1972. . 

22. Ágoston Gy.,Nagy J.,Orosz S.:Méréses módszerek a pedagógiában. Tankönyvkiadó, Budapest, 1979. 

23. Nagy J.: A tém azáró tudásszintm érés gyakorlati kérdései Tankönyvkiadó, Budapest, 1972. 

24. Hajtman B.: Bevezetés a m atematikai statisztikába. Akadémiai Kiadó, Budapest, 1968. 

25. Síposné Kedves É.,Deák L.: Módszertani Közlemények XXVI.évf.3.sz. 174.p. 

12.2 A jánlott irodalom 

###### 12.2.1. Könyvek 

Felhasználói kézikönyvek: C64, C16, plus/4, PRIMO, TV-Com puter 

Hámori M.: Tanulás és tanítás számítógéppel. Tankönyvkiadó, Budapest, 1984. 

Bodor T.,Gerő P.: A BASIC programozás technikája. SZÁMALK, Budapest, 1983. 

Mágoriné Huhn Á.,Puskás A.: Számítógép az általános iskolában. M ódszertani Közlemények Könyvtára, Szeged, 1986. 

Hetedhét... sorozat. NOVOTRADE, Budapest 1985-87. 

Úry L.: Com m odore 64. I-II. LSI ATSZ, Budapest, 1985. 

Angerhausen,Englisch,Gertts: Tippek és trükkök a Com m odore 64-eshez. Data Becker - Novotrade, Budapest, 1985. 

W eltner H.: További tippek és trükkök a Commodore 64-eshez. Data Becker - Novotrade, Budapest 1986. 

Plenge,Szczepanowsky: Simon's Basic gyakorlatok. Data Becker - Novotrade, Budapest 1986. 

144

---

<!-- page:147 -->
Iro d a lo m je g yzé k 

Liesert: PEEK-ek és P0KE4?k a C 64-esen.Data Becker - Novotrade, Budapest, 1986. Angerhausen,Brückman,Englisch,Gerits: A Commodore 6 4 -es belső felépítése. Data Becker - Novotrade, Budapest, 1985. 

Kőhegyi J.(szerk): Ismerd meg a BASIC nyelvjárásait! sorozat, Műszaki Könyvkiadó Budapest 1986. 

Úry L.: Com m odore C-16, C-116. LSI ATSZ, Budapest, 1986. 

Theisz Gy.: BASIC tanácsadó C-16, plus/4. Műszaki Könyvkiadó, Budapest, 1987. 

Tóth V.: A Com m odore 16-os belső felépítése. Novotrade, Budapest, 1986. 

Babán G.,Masa I.: Gépi kódú programozás kezdőknek és haladóknak. Novotrade, Budapest, 1987. 

PRIMO füzetek, szoftver. MTA-SZTAKI-COSY, Budapest, 1985. 

PRIMO füzetek, hardver. MTA-SZTAKI-COSY, Budapest, 1985. 

Soós G.,Szilassi L.: Algoritm usok, játékok. OPI, Budapest, 1988. 

Bencsikne Takacs M.: Feladatgyűjtemény C16-os számítógéphez általános iskolásoknak. Novotrade, Budapest, 1986. 

Lőcs Gy.: A BASIC és a Kiváncsi. Tankönyvkiadó, Budapest, 1986. 

Lőcs Gy.: A BASIC és a kíváncsi Feladatgyűjtemény. Tankönyvkiadó, Budapest, 1986. 

Csákány A.,Vajda F.: Játékok számítógéppel. Műszaki Könyvkiadó, Budapest, 1980. Dedinszky F.,Horányi I.: Számítástechnika a történelem tanításában. Novotrade, 1987. ("Sulikom p" sorozatban) 

###### 12,2.2. Folyóiratcikkek 

Solti A.: Ö tlet 6. évf.18.sz. 30-35.p. (1987. ápr.30.) (éle[játék C64-re) 

Horváth Z.: Ö tlet 6. évf. 28.sz. 13.p. (1987.júl.9.) (szintetizátor C64-re) 

Hábeller Zs.: Ö tlet 6. évf. 40.sz. 30.p. (1987.okt.1.) (hang C16-ra) 

Ö tlet 6. évf. 35.sz. 39.p. (1987.aug.21.) (ABC szerinti rendezés) 

Fekete Gy.: Ö tlet 6. évf. 40.sz. 28-30.p. (1987.okt.1.) (PRIMO rajzolás) 

Szilassi L.: Ö tlet 5.évf. 1986.jún.26. 36-37.p. (PRIMO térbeli rajzolás) 

A m ikroszám ítógépek konkrét tanítási alkalmazásairól:

---

<!-- page:148 -->
###### Irodalomjegyzék 

A FIZIKA TANÍTÁSA: 

Kalamár Cs.,Papp Gy.-né: XXII.évf. 2.sz. 42-46.p. (1983) (statisztikus jelenségek) 

Farkas O.-né: XXIV.évf. 6.sz. 170-174.p. (1985) (dem onstrációs és gyakorló program PRIMO-ra) 

Agócs L.: XXIV.évf. 2.sz.60-61.p. (1986) (gyakoroltató programok) 

Nagy L.,Szegedi E.: XXV.évf.3.sz. 73-77.p. (1986) és 5.sz. 144-177.p. (feladatok egyéni tanuláshoz) 

Gudenus L.-né:XXV.évf.3.sz.78-79.p.(1986) (fogyasztók kapcsolása) 

Isza S.: XXV.évf.3.sz. 80-84.p. (1986) (mozgás kiértékelés) 

Kosa J.: XXVI.évf. 3.sz. 93-94.p. (1987) (stopper nagy számjegyekkel) 

Hevér M.,Szabó S.,Harangozó J.: XXVI.évf. 1.sz. 12-16.p. (1987) (Millikan kísérlet szim ulációja) 

Takács E.: XXV. I.sz.12-16.p. (1986) (mechanikai dem onstrációs kísérletek) 

Zátonyi S.: XXV. 1.sz. 16-21.p. (1986) (szimulációs, dem onstrációs programok) 

Tűri L.: XXVr-4rsz. 119-121.p. (1986) (hangsebesség mérés vezérlése) 

Szatmári R.: XXV. 4.sz.122.p. (1986) (jelek, mértékegységek gyakorlása) 

Smidéliusz Zs.,Zátonyi S.:XXVI.évf.4.sz. 125-127.p. (1987) 

###### FIZIKAI SZEMLE 

XXXII.évf. 7-8-sz. több cikk (1982) (program ozható zsebszámológép) 

A BIOLÓGIA TANÍTÁSA: 

Majer J.,Bordács M.: XXVI.évf. 1.sz. 18-21.p. (1987) (munkafüzeti kérdések lineáris program ja) 

Dem eter T.,Békés F.,Szathmáry E.: XXVI.évf. 6.sz. 172-177.p. (1987) (növények tápanyagfelvétele, grafikus szim ulációs program) 

Nagy L,Takács T.: XXVI. évf. 6.sz. 177-179.p. (1987) (öröklödési program) 

A KÉMIA TANÍTÁSA 

Hobinka l.,Riedel M.: XXII. évf. 112.p. (1983) 

Riedel M.,Hobinka I.: XXIII. évf. 102.p. (1984)

---

<!-- page:149 -->
Iro d a lo m je g yzé k 

Deák L.: XXIII.óvf. 5.sz. 141-145.p. (1984) (zsebszámológép programok) 

XXV.évf.l.sz. 30-32.p. (1986) 

Clugston M.: XXV.évf. 5.sz. 134-138.p. (1986) (nemzetközi tapasztalatok) 

Zsidai E.: XXV.évf. 5.sz. 138-142.p.( 1986) XXVI.évf. 2.sz. 60-63.p. (1987) XXVI.évf. 3.sz. 87-90.p. (1987) (zsebszámítógép programok) 

Győri E.: XXVI.évf.2.sz. 63-65.p. (1987) (Novotrade programok ismertetése) 

Berecz Á.-né,Deák L.,Nagyné Várkonyi K.:XXVII.évf. 2.sz. (1988) (kutatási terv és program ok ism ertetése) 

Berecz Á.-né,Deák L.,Nagyné Várkonyi K.:XXVII.évf. 3.sz. (1988) (számítógép lehetőségei a kémiaoktatásban) 

###### A TECHNIKA TANÍTÁSA 

SZ.Lukács J.:XVI.évf. 6.sz. 169-175.p.(1984) (a számítógép lehetőségei az általános iskolai technika tanításában) 

Papp S.:XVII.évf.2.sz. 33-39.p.(1985) (javaslat szám ítás-technikai képzésre) 

Illés L.-né:XVIII.évf.1.sz. 5-10.p.(1986) (számítástechnika külföldön) 

Kőrösné Mikis M.:XVIII.évf.1.sz. 13-17.p. (1986) (számítógépek ergonóm iai kérdései) 

Korösné Mikis M.:XIX.évf.2.sz. 60-64.p.(1987) (új perspektívák a szám ítógépek iskolai alkalmazásában) 

###### NYELVOKTATÁS 

Tokody L.: Idegen Nyelvek Tanítása 1987. 6.sz. 185-188.p. (számítógép az angol tanításában) 

Papp F.: Magyar Nyelvőr 108.évf. 1.sz. 8389.p. (1984) (magyar nyelvtan oktatása) Papp F.: Szám ítógép és nyelvoktatás. VEAB Értesítő, 1983. I., II. 

###### TÖRTÉNELEM 

Sávoly M.,Jancsó **F.:** Pedagógiai Szemle XXXIII.évf. 1.sz. és XXXIV. 11. sz. 1071-1079.p. (gyakorló feladatlapok feldolgozása) 

###### RAJZ 

Lázárné Berkecz É.: Rajztanítás XXVIII.évf. 1.sz. 3 -7 .p. (1986) 

147

---

<!-- page:150 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:151 -->
###### M E G R E N D E L Ő 

M egrendelem az LSI A IS Z kiadásában m egjelenő 'Dr. Deák László: M ikroszám itógépes oktatóprogram ok készítése és alkalmazása' című kiadványt ... példányban. (Ára: 175.-Ft) Továbbá oktató kazettát ................................... ............ géptípusra ... példányban. (Irányára 200-300 Ft között a kazetta m éretétől függően.) Fizetés utánvéttel vagy átutalással. Szállítás megjelenés után azonnal, vagy ....................... 

M egrendelő neve: 

Szállítási cím: 

Ügyintéző neve, telefonszáma: 

LSI Alkalmazástechnikai Tanácsadó Szolgálat Budapest 1300, Pf.: 114.

---

<!-- page:152 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:153 -->
#### Ez itt a reklám helyei
**így hát** felhívjuk **figyelmét kiadványunkra,** amely minden **hónapban** 32 **oldalon a következő témakörökkel foglalkozik:** 

- **rövid játékismertetők,** 

- **használati útmutatók,** 

- **részletes játékleírások,** 

- **játék POKE-ok, cheat-ek,** 

- **térképek, pályák,** 

- **Enterprise melléklet** 

- **felhasználói programok,** 

- **BASIC tippek és trükkök,** 

- **programozástechnika,** 

- **gépi kód tanfolyam,** 

- **programküldő szolgálat. (C 64 és Spectrum gépekre)** 

**Terjeszti a Magyar Posta, megvásárolható az újságárusoknál.** 

##### Spectrum Világ
**Budapest-3 Postán maradó** 

1300

---

<!-- page:154 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---
