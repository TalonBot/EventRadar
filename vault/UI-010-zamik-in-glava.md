# UI-010 — enourni zamik in poenostavljena glava

Stanje: **potrjeno za trenutno fazo**. Tilen je 18. 12. 2026 izrecno odobril objavo vseh dosedanjih sprememb na main. Dopolnitev na veji `codex/dogodki-obmocja-osvezevanje` po neposrednih pripombah Tilna.

## Zahteva in izvedba

Dogodek ostane viden za zamudnike še eno uro po objavljeni uri začetka. Novo skupno pravilo velja v zajemu Mariborinfo, toplem predpomnilniku, razvojnih podatkih, poizvedbi Supabase in časovnem filtru. Ne ugibamo dejanskega trajanja: prag je vedno začetek + 60 minut. Pri točni meji se dogodek izloči, prikaz pa se osveži ob obstoječem minutnem pregledu oziroma novi interakciji. Zamik je dejanska pretečena ura, tudi pri spremembi časovnega pasu ali prehodu na zimski čas. Dogodek, ki se je začel pred polnočjo, je lahko še viden po njej. Izvorna ura ostane nespremenjena.

Lokalni HTML uvoznik Python uporablja isto pravilo. Novi ključ predpomnilnika v3 izloči stare posnetke, ustvarjene s prejšnjim pravilom takojšnjega skrivanja. Oddaljena shema ni spremenjena.

Tilen je izrecno zahteval odstranitev besedil »Tvoje mesto v novi dimenziji« in »Tvoj svet.«. Pod logotipom ostane le obstoječa oznaka območja oziroma testne lokacije. Kontrole so pomaknjene višje, da ne ohranjajo praznega prostora odstranjenega naslova. Paleta in zemljevid ostaneta po obstoječih semantičnih žetonih.

## Preizkus

- Dogodek ob 19.00 je ob 19.59 še viden; po 20.00 ga minutni pregled odstrani tudi iz izbrane kartice, brez novega spletnega zajema.
- Pri kratkem in dolgem časovnem razponu velja isti enourni zamik; širjenje intervala še vedno ohrani prej vključene dogodke.
- Pod logotipom preveri samo oznako lokacije, brez obeh odstranjenih sloganov.

Samodejni testi preverijo 59:59/60:00, prehod polnoči in zimskega časa, topli predpomnilnik, filter Supabase, odstranitev oznake in kartice ter uvoznik Python. Vizualni pregled ostaja odprt do Tilnove potrditve.

## Tehnična preverjanja

Uspešni so Flutter analiza, 54 Flutter testov (živi omrežni test je privzeto preskočen), 9 testov uvoznika Python in debug APK. Preizkus vmesnika pri 59:59/60:00 potrdi odstranitev pike in izbrane kartice brez novega zajema. Native vizualna potrditev po odstranitvi sloganov in Tilnov preizkus še ostajata odprta.

## Zaključek seje

Uporabnik je potrdil trenutno izvedbo kot dobro in zahteval objavo na main. Naslednja ločena naloga je [skupni strežniški katalog](../dokumentacija/naslednjic-skupni-katalog.md); še ni izvedena. Prejšnje navedbe o odprtem preizkusu zgoraj so zgodovinski zapis pred to potrditvijo.
