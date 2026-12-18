# UI-008 — Mariborinfo, časovni razpon in testna lokacija

Stanje: **potrjeno za trenutno fazo**. Tilen je 18. 12. 2026 sporočil »vse dela zadostno dobro za zdaj« in nato izrecno zahteval objavo na main. Commit `6219c4f` je objavljen na main. Veja `codex/maribor-dogodki-cas-lokacija`. Izrecna zahteva Tilna 18. 12. 2026: dejanski spletni zajem Mariborinfo, oznake na zemljevidu, informacije v isti spodnji kartici, kumulativni časovni drsnik in testiranje lokacije brez premikanja.

## Oblikovalska odločitev

[Uporabnikova priloga](reference/slabe/UI-008-N1-kartica-lokacije.png) označuje vsebino stare kartice kot nepotrebno: ime uporabnika in velik gumb za osvežitev lokacije. Ohranimo stekleno površino in semantične barve. Kartica kaže razpon od zdaj do konca izbranega dne v Europe/Ljubljana, privzeto +14 dni, največ +30. Povečanje razpona ohrani prej vključene prihodnje dogodke. Dotik pike izbere dogodek v tej kartici, dotik praznega zemljevida ali križca ga zapre. Prekrivajoča se prizorišča ponudijo seznam terminov, koordinat dogodkov ne zamikamo umetno.

## Podatki in omejitve

[Odjemalec](../app/lib/src/mariborinfo_repository.dart) se dejansko poveže prek HTTPS, prebere največ štiri strani in podrobne strani. Uporabi strukturiran startDate z odmikom; vidna ura seznama je rezervni vir. Časovnemu proračunu po 55 sekundah ne dodaja novih podrobnih zahtevkov. Omejen zajem in rezervni termini so označeni. Javno izdajanje koledarja in dovoljenje vira nista potrjena s tem razvojnim preizkusom. Opisov ali fotografij dogodkov ne kopira. Ne piše v oddaljeno bazo.

Živi preizkus prve strani: 13 resničnih dogodkov, 12 s preverjenimi lokacijami prizorišč, brez rezervnega časa zaradi nedostopne podrobnosti. Prvi zajem štirih strani je dal 62 dogodkov; to ni obljuba popolne ali stalne pokritosti. Časovni filter in prihodnost se preverjata ob vsakem prikazu. Dejanski dogodki in shranjeni HTML ostanejo izven Gita.

[Slovar prizorišč](../app/lib/src/maribor_venues.dart) vsebuje samo točna pregledana imena in izvor koordinat. Koordinate pomenijo prizorišče oziroma stavbo ali trg, ne natančnega odra ali vhoda. Neznana prizorišča so samo na seznamu. Semantična barva oznak sledi temi.

Emulator je 18. 12. vrnil GPS `46.056898, 14.505800` (Ljubljana). To je testni položaj naprave, ne geolokacija Ethernet povezave. Brez lokacije je bila Ljubljana tudi začetna kamera. V razvojnem načinu gumb Testna lokacija podpira Maribor, Ljubljano, ročne koordinate in vrnitev na GPS. Simulacija je označena, ni trajno shranjena in ne spreminja sistemskega GPS. Med simulacijo zakasneli GPS odgovori ne smejo premakniti pike.

## Ponovljiv uporabniški preizkus

1. Zaženi običajno aplikacijo z `auth.shared.json`, prijavi se in počakaj na Mariborinfo. Za ločen razvojni preizkus lahko uporabiš `-t lib/events_preview.dart`; to je jasno ločen predogled brez prijavne seje.
2. Izberi +1 dan in nato +14 dni. Vsi še prihodnji dogodki iz prve izbire morajo ostati vidni; koledar nima nujno dogodkov na vseh datumih.
3. Tapni piko. Če je na istem prizorišču več dogodkov, izberi termin. V spodnji kartici preveri naslov, čas, prizorišče in povezavo do originala. Tapni prazno mesto na zemljevidu: informacije se skrijejo.
4. Na seznamu Dogodki preveri še dogodek brez lokacije; dobi kartico, na zemljevidu pa ne izmišljene pike.
5. Odpri Testna lokacija, izberi Maribor, nato ročne koordinate in nazadnje GPS naprave. Testni položaj mora biti jasno označen in ob prehodu v ozadje ne sme preskočiti nazaj na GPS.
6. Zamenjaj temo in preveri berljivost kartice in barvo oznak. Preveri tudi manjši zaslon.

Samodejni testi ne nadomestijo Tilnove potrditve. Tilen je po preizkusu izrecno odobril objavo na main; nova razširitev območij in osveževanja ima ločen pregled UI-009.

## Tehnični dokaz

[Android: resnični dogodki in časovni razpon](reference/dobre/UI-008-P1-casovni-razpon.png). Na emulatorju sta bila opažena prikaz informacij dogodka JANKO IN METKA ter vrnitev na zemljevid. Dopolnjeno je tudi zadetje prekrivajočih se oznak in ohranitev pripravljenega sloga med hot reloadom. To je tehnični dokaz; uporabnikova poznejša potrditev je zabeležena na vrhu.
