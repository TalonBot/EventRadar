# EventRadar trenutno stanje projekta

Tilen Gabor in Jan Vid Gorenjak, RVIR 2026/2027

18. december 2026

Razvijava mobilno aplikacijo Flutter za odkrivanje dogodkov na zemljevidu. Trenutno imava delujoč Android prototip z osnovnim 3D zemljevidom, prilagodljivimi barvnimi temami in prijavo. Dogodke za zdaj prikazujeva samo za Maribor v razvojnem predogledu.

## Kaj sva že naredila

- Vključila sva geografsko pravilen 3D zemljevid MapLibre, preklop med 2D in 3D ter prikaz položaja. Uporabnik lahko izbere barvno temo, ki velja tudi za karakter in lokacijsko oznako, izbira pa se shrani.
- Izdelala sva prijavni zaslon in povezavo s Supabase Auth. Google prijavo sva preverila v živo. Dodala sva tudi e-poštno prijavo in obnovo gesla, ki še potrebujeta ločen celovit preizkus.
- Povezala sva razvojni zajem dogodkov Mariborinfo, seznam in podrobnosti z izvornimi povezavami. Dogodke s preverjeno lokacijo pokaževa na zemljevidu, ostale na seznamu. Dodala sva časovni razpon, lokalni predpomnilnik in osveževanje med uporabo.
- Vzpostavila sva GitHub repozitorij, dokumentacijo in CI s preverjanji kode. Pripravila sva tudi uvoznik Python ter začetno podatkovno shemo za skupni katalog.

## Kaj načrtujeva

Zemljevid želiva preoblikovati v risankast oziroma toon slog. Pripravila bova standardni 3D blok oziroma model stavbe, s katerim bova nadomestila trenutne volumne in ohranila geografsko razporeditev. Ob dogodkih v bližini bodo stavbe animirane oziroma bodo »plesale«.

Razviti želiva pametni parser s pomočjo jezikovnega modela (LLM), ki bo poenotil podatke iz različnih dovoljenih spletnih virov in omogočil širitev na druga mesta ter države. Skupni strežniški katalog bo podatke shranjeval in jih v ozadju posodabljal glede na območje. Uporabnik bo najprej dobil že shranjene dogodke. Pozneje želiva dodati še iskanje, kategorijske filtre in priljubljene.

## Težave in odprto delo

Glavna izziva sta zanesljivost podatkov in zmogljivost 3D zemljevida. Viri uporabljajo različne zapise datumov in prizorišč, nekaterim dogodkom manjkajo potrjene koordinate. Trenutni zajem Maribora je omejen in ne zagotavlja celotnega koledarja. Za redno zbiranje in javno objavo morava urediti dovoljenja virov.

Skupni katalog in stalno strežniško osveževanje še nista vključena v običajni tok aplikacije. Pri LLM parserju bova morala preverjati pravilnost izluščenih podatkov, pri toon modelih in animacijah pa tekoče delovanje na telefonu. Nadaljevati morava tudi s preizkusi prijave ter povezovanjem funkcij.
