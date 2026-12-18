# Slikovne reference EventRadar

## Posnetek za poročilo 18. decembra 2026

Tilen je za vključitev v predstavitev posredoval še tri posnetke. Arhivirani so kot [REPORT-002 seznam dogodkov](dobre/REPORT-002-seznam-dogodkov.png), [REPORT-003 podrobnosti dogodka](dobre/REPORT-003-podrobnosti-dogodka.png) in [REPORT-004 Google prijava](dobre/REPORT-004-google-prijava.png). Izvor so tri slikovne priloge v pogovoru. Začasna pozitivna presoja agenta zadeva uporabnost kot dokaz seznama, kartice dogodka in prijavnega zaslona. Uporabnik je zahteval uporabo v predstavitvi, splošna oblikovalska ocena še čaka na potrditev. Ohraniva dejanski vmesnik in podatke, brez prenosa prijavnih skrivnosti. Slike dopolnjujejo obstoječi posnetek in ne nadomeščajo preverjanja prijave.

REPORT-001: [trenutni zemljevid](dobre/REPORT-001-trenutni-zemljevid.png). Izvor je zajem obstoječega Android emulatorja pri pripravi poročila. Začasna pozitivna presoja agenta zaradi vidnega 3D zemljevida, teme in časovnega razpona. Uporabljava ga kot dokaz trenutnega razvojnega prototipa, ne kot potrditev vseh vizualnih podrobnosti ali popolnosti podatkov. Uporabniška potrditev tega posnetka še čaka. Pri poročilu ne uporabljava stare prijave z lokalnimi profili ali slik nastavitev s poverilnicami.

Vsaka nova slikovna priloga dobi ID, arhivirano sliko in razvrstitev. Uporabnikova ocena ima prednost; če oceno poda agent, ostane izrecno začasna do uporabnikove potrditve. Slik ne hraniva samo v začasnih priponkah. Pomembne posnetke izvedbe prav tako oceniva in poveževa s pregledom.

## Dobre ideje — uporabnik potrdil 16. 12. 2026

| ID | Slika | Kaj uporabiva | Česa ne prenašava v mobilni vmesnik |
| --- | --- | --- | --- |
| REF-001 | [Vijolično steklo](dobre/REF-001-vijolicno-steklo.png) | Temno ozadje, prosojne plošče, osvetljeni robovi, vijoličen sij in glasbeni občutek | Perspektive in premočnega sijanja okoli drobnega besedila |
| REF-002 | [Neonsko modra](dobre/REF-002-neonsko-modra.png) | Električno moder poudarek, temen zemljevid, jasna svetla primarna akcija | Gostote namizne nadzorne plošče ter nepovezanih grafov |
| REF-003 | [Glasbeni vijolični paneli](dobre/REF-003-glasbeni-vijolicni-paneli.png) | Vijolično-rožnata paleta, izraziti naslovi, zaobljene temne površine | Gamifikacije, grafov in drugih funkcij izven trenutnega obsega |
| REF-004 | [Temen zemljevid](dobre/REF-004-temen-zemljevid.png) | Zemljevid kot glavna površina, lebdeči gumbi, sijoča lokacijska oznaka | Dogodkov, poti, filtrov in kartic krajev v prvi fazi |

Izvor: štiri slike, ki jih je Tilen priložil v pogovoru. Slike so reference za oblikovanje in niso vključene kot ozadje ali sploščen posnetek uporabniškega vmesnika aplikacije.

## Reference za 3D svet — uporabnikova želena smer

| ID | Slika | Kaj uporabiva | Omejitev |
| --- | --- | --- | --- |
| REF-005 | [Prostorska mapa](dobre/REF-005-prostorska-mapa.png) | Poševna kamera, globina, zemljevid resničnega sveta in 3D stavbe | Fotorealizem je referenca za prostor; končni slog želimo risankast |
| REF-006 | [Cartoon stavbe](dobre/REF-006-cartoon-stavbe.png) | Preprosti volumni, čiste barve, jasno berljive ceste in zelenje | Ilustracij ne uporabljava kot ploščice ali modele brez ustreznih pravic |
| REF-007 | [Neonsko mesto](dobre/REF-007-neonsko-mesto.png) | Glavna umetniška smer: vijolično/modre stavbe, topli poudarki in glasbeno nočno vzdušje | Prva osnova uporablja izrisane stavbe; podrobni modeli oken, dreves in avtomobilov niso samodejno zagotovljeni |
| REF-008 | [Stilizirane soseske](dobre/REF-008-stilizirane-soseske.png) | Dosleden slog sosesk, parkov in ulic čez ves zemljevid | Vodni žig in komercialne ilustracije ostanejo samo referenca; ne vključujeva jih v aplikacijo |

Izvor: štiri nove slikovne priloge Tilna. Vse so dobre reference za izrecno zahtevani cilj; ocena po posameznih elementih je navedena zgoraj.

## Slabe ideje

Uporabnik je pri UI-004 posredoval slabe primere izvedbe. Ocena zadeva prekrivanje površin in razdrobljene barve; ne pomeni zavrnitve prvotnih oblikovalskih referenc.

| ID | Slika | Razlog in ocenjevalec | Stanje |
| --- | --- | --- | --- |
| UI-001-N1 | [Neuspešne ploščice CARTO](slabe/UI-001-carto-api.png) | Agent: zemljevide nadomesti slika »API key required«. To je opažena tehnična napaka, ne zavrnitev vizualne reference. | Popravljeno z OpenStreetMap in temnim filtrom |

## Posnetki prve izvedbe — začasna ocena agenta

Ti posnetki so razvrščeni kot dobri primeri prve izvedbe zaradi vidne hierarhije, neonske palete in jasno označene izbire. **Tilen izgleda še ni potrdil**; končna presoja ostaja v [pregledu UI-001](../UI-001-zacetni-zasloni.md).

| ID | Slika | Kaj preverjava |
| --- | --- | --- |
| UI-001-D1 | [Prijava](dobre/UI-001-prijava.png) | Velik naslov, jasen vnos in primarna akcija, glasbeni motiv |
| UI-001-D2 | [Izbira karakterja](dobre/UI-001-karakterja.png) | Oba stickmana, označena izbira, modra/rožnata barva |
| UI-001-D3 | [Temen zemljevid](dobre/UI-001-zemljevid.png) | Delujoče ploščice, lebdeči gumbi, profil in jasna zahteva za lokacijo |

## 3D izvedba in teme — začasna pozitivna ocena agenta

| ID | Slika | Kaj deluje v tehničnem pregledu | Potrditev |
| --- | --- | --- | --- |
| UI-002-D1 | [Ocean v 3D](dobre/UI-002-3d-ocean.png) | Prostorski volumni, barvne skupine stavb, geografsko pravilna modra pika | Čaka na Tilna |
| UI-002-D3 | [Vijolična v 3D](dobre/UI-002-3d-violet.png) | Obnovljena tema po ponovnem zagonu in barvna ločitev identitete | Čaka na Tilna |
| UI-002-D2 | [Ocean v 2D](dobre/UI-002-2d-ocean.png) | Preklop kamere in ohranjena lokacija | Čaka na Tilna |
| UI-003-D1 | [Izbirnik teme](dobre/UI-003-izbirnik-teme.png) | Štiri skupne teme in razumljiva ločitev barve karakterja | Čaka na Tilna |

Podrobnosti in omejitve: [UI-002](../UI-002-3d-in-teme.md). Podrobni modeli iz referenc še niso izvedeni; posnetki prikazujejo prvo geometrijsko osnovo.

[Mapa za prihodnje slabe reference](slabe/README.md)

## UI-004 — uporabnikove pripombe in nova barvna smer

Izvor: štiri nove slikovne priloge v pogovoru, arhivirane iz začasnih datotek. [Pregled popravka](../UI-004-palete-in-stavbe.md).

| ID | Slika | Razvrstitev in razlog | Stanje |
| --- | --- | --- | --- |
| REF-009 | [Sunset](dobre/REF-009-sunset-barve.png) | Dobra referenca po začasni presoji agenta: uporabnik jo je priložil ob zahtevi za palete; topel horizont, vijolična/modra podlaga | Umirjena prilagoditev za aplikacijo čaka na potrditev |
| UI-004-N1 | [Prekrivanje barv](slabe/UI-004-N1-prekrivanje-barv.png) | Uporabnik: barve glitchajo po strehi; slab primer izvedbe | Popravek čaka na vizualni preizkus |
| UI-004-N2 | [Prekrivanje od blizu](slabe/UI-004-N2-prekrivanje-barv.png) | Uporabnik: isto prekrivanje, drug izrez | Popravek čaka na vizualni preizkus |
| UI-004-N3 | [Razdrobljena stavba](slabe/UI-004-N3-razdrobljena-stavba.png) | Uporabnik: barva se deli po podatkovnih delih, stavba ni enota | Združevanje delov čaka na uporabniški preizkus |

[Ustvarjeni barvni kolaz](../palete/barvni-kolaz.png) je predlog agenta in natančen prikaz aplikacijskih žetonov, ne potrjen končni izgled.

## UI-005 — preostali trikotniki na strehah

| ID | Slika | Razvrstitev in razlog | Stanje |
| --- | --- | --- | --- |
| UI-005-N1 | [Preostali trikotniki](slabe/UI-005-N1-stresni-trikotniki.png) | Tilen: prejšnji popravek ni prepričljiv; agent na posnetku vidi večbarvne trikotnike na strehah. Slab primer izvedbe, ne zavrnitev palete. Izvor: nova slikovna priloga v pogovoru. | Nova izvedba v eni 3D plasti čaka na uporabniški preizkus |

[Pregled UI-005](../UI-005-enoten-izris-in-signal.md).

## Reference nastavitev avtentikacije

To sta uporabnikova posnetka nastavitev, ne vizualna navdiha za aplikacijo. Shranjena med dobre primere konteksta po začasni presoji agenta; sami sliki še ne dokazujeta končne varne konfiguracije.

| ID | Slika | Kaj upoštevava | Stanje |
| --- | --- | --- | --- |
| REF-010 | [Supabase Data API](dobre/REF-010-nastavitve-supabase.png) | Predlagano: samodejni RLS vključen, samodejni GRANT izključen; slika sama kaže še stanje pred priporočilom | Končne nastavitve niso preverjene |
| REF-011 | [Google ponudnik](dobre/REF-011-google-oauth-nastavitve.png) | Uporabnikova faza nastavitev; prazni Client ID/Secret, nonce/email stikali izključeni. Skrivnosti na sliki niso prikazane | OAuth je treba dokončati |

Izvor: novi slikovni prilogi v tem koraku. [Pregled UI-006](../UI-006-prava-prijava.md).

## UI-007 — predogled dogodkov

| ID | Slika | Razvrstitev in razlog | Stanje |
| --- | --- | --- | --- |
| UI-007-P1 | [Podrobnosti testnega dogodka](dobre/UI-007-P1-podrobnosti-testnega-dogodka.png) | Tehnični posnetek emulatorja po dotiku oznake. Predlog dobrega primera za jasno povezavo med oznako in podrobnostmi ter označevanje sintetičnih podatkov. | [Pregled UI-007](../UI-007-sinteticni-dogodki.md) čaka na uporabniški preizkus. |


## UI-008 — kartica, časovni razpon in testna lokacija

| ID | Slika | Razvrstitev in razlog | Stanje |
| --- | --- | --- | --- |
| UI-008-N1 | [Prejšnja kartica lokacije](slabe/UI-008-N1-kartica-lokacije.png) | Izvor: slikovna priloga Tilna z 18. 12. 2026. Uporabnik zahteva zamenjavo vsebine kartice: brez imena in velikega gumba za osvežitev lokacije; časovni drsnik oziroma izbrani dogodek. Slab primer samo za to vsebino, ne zavrnitev palete, stekla ali zemljevida. | Zahteva potrjena; [izvedba UI-008](../UI-008-maribor-cas-in-lokacija.md) čaka na uporabniški preizkus. |
| UI-008-P1 | [Živi dogodki in časovni razpon](dobre/UI-008-P1-casovni-razpon.png) | Tehnični posnetek emulatorja: 62 resničnih dogodkov iz Mariborinfo, kumulativni razpon in označeno omejeno pokritje vira. Dober primer po začasni presoji agenta, ne uporabnikova potrditev. | [UI-008](../UI-008-maribor-cas-in-lokacija.md) je uporabnik potrdil za trenutno fazo; nova razširitev UI-009 čaka na preizkus. |


## UI-009 — območja in urnik

| ID | Slika | Razvrstitev in razlog | Stanje |
| --- | --- | --- | --- |
| UI-009-P1 | [Pokriti vir in naslednje preverjanje](dobre/UI-009-P1-osvezevanje.png) | Tehnični posnetek Android emulatorja po samodejnem zajemu: vir Maribor/Slovenija, 62 dogodkov, preverjeno ob 01.03 in naslednji rok ob 01.33. Dober primer jasne označbe pokritosti in starosti po začasni presoji agenta. | [UI-009](../UI-009-obmocja-in-osvezevanje.md) čaka na uporabniški preizkus. |
| UI-009-P2 | [Nepokrito območje v Monochrome](dobre/UI-009-P2-nepokrito-obmocje.png) | Tehnični posnetek emulatorja v testni Ljubljani: Ni vira namesto lažne trditve o nič dogodkih, brez mariborskih oznak in s povratkom na Maribor. Predlog dobrega primera po presoji agenta, ne končna potrditev. | UI-009 čaka na uporabniški preizkus. |

## REF-012 — toon mesto, preneseno v aktualni načrt

| ID | Slika | Kaj uporabiva | Ocena in omejitev |
| --- | --- | --- | --- |
| REF-012 | [Toon mesto](dobre/REF-012-toon-mesto.png) | Različne silhuete, poševne strehe, dimniki, okna/vrata in mehka osvetlitev; materiale prilagodimo obstoječim temam | Dobra referenca za uporabnikovo želeno smer, prvotno poslana 16. 12. 2026. Končni modeli/izris še niso potrjeni; ilustracija ni geografski podatek ali model za neposreden uvoz. |

Izvor: uporabnikova slikovna priloga, že arhivirana v starem toon commitu `0919a86`, zdaj prenesena brez spreminjanja slike. Novih slikovnih prilog v tej dokumentacijski seji ni. [UI-011](../UI-011-toon-mesto.md) nadomesti staro oznako toon načrta UI-007; obstoječi UI-007 za dogodke ostane nespremenjen.

Aktualni status UI-008–010 je uporabniško potrjeno za trenutno fazo in objavljeno na main; starejše oznake čakanja ob tehničnih posnetkih zgoraj so zgodovinski zapis, ne novo odprtje odobrenih sprememb. [Pregled vseh stanj](../pregledi.md).
