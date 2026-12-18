# Toon zemljevid — predlagan pristop

Načrt prvotno pripravljen na veji `codex/eventradar-toon-mesto` pri `0919a86`; usklajen 18. 12. 2026 z osnovo `main` pri `4a30fd0`. Za izvedbo odpri novo vsebinsko vejo iz takrat posodobljenega `main`. [Referenca REF-012](../vault/reference/dobre/REF-012-toon-mesto.png). To je oblikovalski opomnik in načrt, ne že izveden nov izris. Prijava, zemljevid in zdajšnji prikaz dogodkov ostanejo delujoča osnova. [Opomnik za design](../vault/design-opomnik.md), [pregled celotnega projekta](pregled-projekta.md).

## Uskladitev z najnovejšim main

Od prvotnega načrta so na main dodani dogodki Mariborinfo, kumulativni časovni drsnik, spodnja kartica podrobnosti, izbor vira po območju, lokalni predpomnilnik in osveževanje med uporabo. Dogodki ostanejo vidni do začetka + 60 minut; glava je brez odstranjenih sloganov. Testna lokacija mora ostati jasno označena. Nova grafika mora ohraniti te funkcije, oznake dogodkov in obvestilo o nepokritem območju, ne vrniti starega zaslona brez dogodkov.

Skupni strežniški katalog ostaja ločena [naslednja podatkovna naloga](naslednjic-skupni-katalog.md). Ta opomnik ne namešča izrisa modelov, ne spreminja oddaljene baze in ne uvaja novega zajema vira. Za grafični preizkus uporabi sintetične dogodke, da ni odvisen od živega vira. Zagon in gradnjo izvedi po [aktualnih navodilih](zagon-in-gradnja.md), s skupnim `auth.shared.json` za običajno aplikacijo.

Predhodno tehnično preverjanje knjižnice spodaj je iz načrta z 16. 12. 2026. Pred izvedbo ponovno preveri dejansko nameščeno različico in podporo; spletnega primera ne šteje za dokaz delovanja v Androidu.

## Predlog

Najprej majhen dokaz delovanja izrisa, nato manjša prilagodljiva knjižnica modelov. Predlagan hibrid ohrani prave obrise, položaj, orientacijo, dvorišča in višine stavb, kjer so znani. Na te osnove doda poenostavljene fasade, strehe in nekaj ponovljivih detajlov. Modeli se izbirajo po združljivem obrisu in razmerjih, barvne variante pa po stabilnem ključu stavbe ter izbrani temi.

Ne potrebujemo ročnega modela za vsako hišo na svetu ali vnaprejšnje obdelave cele Zemlje. Podatke in geometrijo nalagamo za vidno okolico, z robnim območjem in predpomnilnikom. Slog je skupen; generirane geometrije in materiali se ponovno uporabljajo. Ob premikanju ali ponovnem nalaganju ista stavba ne sme zamenjati videza.

## Zakaj ne samo množica naključnih GLB hiš

Poljuben model pogosto ne ustreza dejanskemu obrisu: L/U stavbe, dvorišča, strnjene vrstne hiše in poslovni kompleksi potrebujejo drugačno obravnavo. Močno neenakomerno skaliranje popači okna, strehe in vrata. Izbor naj bo omejen z geometrijo; za nezdružljive ali nepopolne podatke ostane preprostejši izris pravega obrisa.

Ločimo tri stvari:

- **Identiteta stavbe:** povezava podatkovnih delov iste fizične stavbe.
- **Izbira modela oziroma generatorja:** izbira primerne strehe/fasade glede na obris, razmerja in razpoložljive podatke.
- **Skupinski izris:** združevanje risanja različnih stavb zaradi hitrosti; to ne pomeni ene fizične stavbe ali ene barve za celo sosesko.

Iz oblikovne podobnosti ne sklepamo na dejansko stanovanjsko/poslovno rabo. Kjer ni podatkov o višini ali strehi, so odločitve stilizirane ocene. Obstoječe ploščice nimajo zagotovljenih vseh izvornih OSM oznak; novega generatorja ne smemo zasnovati, kot da jih že imamo.

## Prvi tehnični mejnik

V nameščenem paketu `maplibre_gl 0.28.1` pregled Dart API in Android pretvornika plasti ni pokazal neposrednega vmesnika za GLB/model plast. Trenutni `fill-extrusion` zna izrisati prostorske volumne iz obrisov, ne avtomatično uvoziti poljubnega modela hiše. MapLibre Native omogoča delo z lastnimi plastmi, vendar Android dokumentacija CustomLayer označuje kot eksperimentalno. Integracija globine med modeli in obstoječimi izrisi je posebej pomembna. To je treba dokazati na dejanskem Android izrisu, ne samo v spletnem primeru.

Prvi preizkus:

1. Ena zelo preprosta hiša s poševno streho na znani geografski koordinati. Model in izris se morata pravilno prilagajati povečavi, vrtenju in naklonu kamere.
2. Preveri globino, prikrivanje za drugimi stavbami, lokacijsko piko, oznake in izbiro dogodkov, spodnjo kartico, časovni drsnik, vidno območje vira, menjavo teme, premor/nadaljevanje aplikacije in življenjski cikel zemljevida.
3. Šele po uspehu nadomesti približno 50–100 stavb na majhnem testnem območju. To je predlagan obseg, ne že izmerjena zmogljivost.
4. Izmeri čas sličice, pomnilnik in nalaganje v profile/release načinu na fizičnem Android telefonu. Emulator je za sprotni pregled izgleda, ne končno merilo hitrosti. Za cilj vzamemo tekoč prikaz; število modelov in podrobnost prilagodimo meritvam.

Kandidati za preizkus so nativna povezava do lastnega 3D izrisa ali ločen preizkus MapLibre GL JS + Three.js znotraj Android WebView. Spletna pot ima uradni primer modela, vendar bi pomenila drugačen način izrisa zemljevida in zahteva meritev mobilne hitrosti, integracije lokacije in komunikacije s Flutterjem. Nobena pot še ni izbrana za produkcijo. Prijave ali celotne aplikacije ne prepisujemo samo zato, da bi preizkusili eno plast.

## Začetni komplet po uspelem preizkusu

Predlog osmih prilagodljivih osnov, ne osem naključnih datotek z različnimi merili:

| Osnova | Značilnosti |
| --- | --- |
| Majhna hiša | 1–2 etaži, dvokapna streha |
| Večja hiša | Širši pravokoten obris, druga strešna silhueta |
| Vrstna hiša | Ozek modul, prilagodljivo ponavljanje fasade |
| Manjša mestna stavba | 3–4 etaže, poenostavljena dekoracija |
| Večji blok | Več etaž, ravna streha, ponovljiva okna |
| Vogalna stavba | Fasada za vogal, prilagodljiva kraka |
| Stavba L/U | Parametrični kraki; ohranjeno dvorišče |
| Nizek širok objekt | Velik obris, nizka streha; brez trditve o dejanski namembnosti |

Skupni moduli: okna, vrata, napušč, dimnik in po potrebi vhod. Za prvi dokaz uporabimo samo hišo; knjižnico širimo po potrjenem izgledu. Drevesa, parkirišča in vozila iz reference so ločene morebitne razširitve, ne pogoj prvega mejnika.

## Pravila modelov in teme

- Dosledno merilo v metrih, jasno določena os orientacije, izhodišče pri tleh in znana meja modela. GLB je kandidat za izmenjavo modelov; dokončen format mora podpirati izbrani izris.
- Barvni sklopi: fasada, streha, obrobe, steklo in detajli. Barv ne zapečemo v vsako hišo posebej, ker mora uporabnik spreminjati celotno temo.
- Omejeno število materialov in skupen teksturni atlas ali barvne maske, kjer se izkažejo kot koristni. Število trikotnikov in risalnih klicev merimo; ne določamo velikega nabora visoko podrobnih modelov pred meritvami.
- Ponavljajoče module rišemo z instancingom oziroma združevanjem, če izbrani izris to podpira. Oddaljene stavbe dobijo nižjo podrobnost, nevidne pa se ne rišejo.
- Prvotni volumen posamezne stavbe odstranimo šele, ko je njegova zamenjava pripravljena. Ne rišemo hkrati dveh sovpadajočih streh; ob neuspelem nalaganju mora ostati uporaben zemljevid.

## Viri preverjanja

- [MapLibre Native: izris 3D modelov in globina](https://github.com/maplibre/maplibre-native/issues/2806)
- [Android CustomLayer](https://maplibre.org/maplibre-native/android/api/-map-libre%20-native%20-android/org.maplibre.android.style.layers/-custom-layer/index.html)
- [MapLibre GL JS: 3D model z Babylon.js](https://maplibre.org/maplibre-gl-js/docs/examples/add-a-3d-model-with-babylonjs/)
- [OpenMapTiles: shema vhodnih podatkov](https://openmaptiles.org/docs/schema/)
- [OSM: deli stavb in strehe](https://wiki.openstreetmap.org/wiki/Key:building:part)

Sklep za prvi korak: ena prava hiša na pravem zemljevidu, nato majhna soseska in šele nato več modelov. Količina modelov sama po sebi ne reši izrisa, geografskega ujemanja ali hitrosti.
