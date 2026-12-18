# Dejanski zajem Mariborinfo in prikaz dogodkov

## Zagon

Iz `app/` z odprtim Android emulatorjem:

```sh
flutter pub get
flutter run -d emulator-5554 --dart-define-from-file=auth.shared.json
```

Po pravi prijavi odjemalec sam prenese koledar Mariborinfo. Supabase ostane ponudnik prijave; ta pot dogodkov ne potrebuje migracije, strežniškega ključa, lokalnega Python strežnika ali datoteke z desetimi dogodki. Obstoječi `EVENTRADAR_EVENT_CATALOG=true` izrecno preklopi na Supabase katalog in zahteva posebej pripravljeno bazo; za Mariborinfo ga ne podajaj.

Za ločen razvojni predogled istega živega vira:

```sh
flutter run -d emulator-5554 --dart-define-from-file=auth.shared.json -t lib/events_preview.dart
```

Sintetični predogled je še mogoč z dodatnim `--dart-define=EVENTRADAR_SAMPLE_EVENTS=true`. Stari zasebni base64 vzorec prek `EVENTRADAR_PREVIEW_EVENTS` ostaja združljiv. Običajna aplikacija nima obvoda avtentikacije.

## Območja in osveževanje

Med uporabo se zdaj samodejno preverja 30-minutna starost vira in pokritost območja zemljevida; zaprta aplikacija še nima strežniškega zbiranja. [Podroben opis, scenarij in naslednja arhitektura](dogodki-obmocja-osvezevanje.md).

## Kaj odjemalec naredi

[Izvedba](../app/lib/src/mariborinfo_repository.dart) uporablja javni HTTPS koledar `https://mariborinfo.com/dogodki` in največ štiri strani (`?page=1` itd.). Najprej izlušči Maribor po točnem preverjenem prizorišču ali izrecnem mestu v imenu lokacije. Izvenmariborski dogodki niso samodejno uvrščeni v Maribor. Iz vsakega dogodka ohrani ID, naslov, termin, prizorišče in izvorno povezavo. Naslov dogodka, opis in fotografija se ne uporabljajo za ugibanje lokacije; opisov in fotografij ne prenaša za prikaz.

Obstoječi HTML uvoznik Python ostaja za offline normalizacijo. Novi odjemalec je neposredno v Flutterju: ne gre za shranjen vzorec ali domnevni javni JSON API.

Podrobna stran z ujemajočim se kanoničnim URL-jem ima prednost pri začetku (`startDate` z odmikom). Rezervno se uporabi vidna ura koledarja v Europe/Ljubljana, ker je njegov atribut `datetime` lahko napačen. Dvoumni in neobstoječi krajevni časi se ne ugibajo. ID vira prepreči podvojitve med stranmi.

Zahtevki se izvajajo zaporedno z označenim User-Agentom in najmanj 350 ms premora, brez obhajanja zaščit. HTTP 403 ali 429 prekine zajem. Po 55 sekundah se novi podrobni zahtevki ne začenjajo; trenutno odprti se lahko zaključi ali poteče. Ostali zapisi uporabijo vidno uro, kar kartica označi. Podatki so 30 minut v lokalnem predpomnilniku; ponovni gumb v tem času ne obremenjuje izvora. Ob omrežni napaki so na voljo največ 24 ur stari podatki z opozorilom. Ob prvem neuspehu ni lažnih testnih dogodkov.

Zajem prvih štirih strani **ni celoten koledar** in ne zagotavlja pokritosti vseh 30 dni drsnika. Kartica to označi. Odpovedi ali spremembe so vidne šele ob naslednjem zajemu in le, če jih objavi vir. Za večjo javno uporabo je primernejši dogovorjen strežniški feed, da vsak telefon ne bere istih strani. Dovoljenje vira za javno ponovno objavo s tem razvojnim korakom ni potrjeno.

## Lokacije in čas

[Pregledani slovar](../app/lib/src/maribor_venues.dart) veže točna imena prizorišč na koordinate in URL izvora. Oznaka predstavlja znano prizorišče/stavbo/trg, ne natančne postavitve odra. Neznana ali drugače zapisana prizorišča ostanejo na seznamu brez oznake. Ni samodejnega geokodiranja naslovov in ni pike na središču mesta za neznano lokacijo.

Drsnik kaže **vse dogodke do konca izbranega koledarskega dne v Europe/Ljubljana, vključno z dogodki, ki so se začeli pred manj kot eno uro**. Dogodek ostane viden do `starts_at + 1 ura`; pri točno tej meji se izloči. Zamik velja tudi čez polnoč in ne predstavlja potrjenega trajanja dogodka. Sprememba ne prestavi njegove objavljene ure začetka. +14 dni vključuje tudi jutrišnje dogodke; ne izbira samo štirinajstega dne. Dotik oznake odpre spodnjo kartico; dotik praznega zemljevida jo zapre. Več dogodkov na isti lokaciji ponudi izbiro.

Ljubljana v starem predogledu je izhajala iz začetne kamere ali testnega GPS v emulatorju, ne iz Ethernet povezave. Emulatorjev položaj lahko spremeniš v Extended Controls → Location. V debug aplikaciji je dodana Testna lokacija s prednastavitvama Maribor/Ljubljana in ročnimi koordinatami. Spremeni samo položaj v aplikaciji, ima vidno oznako in se izgubi ob novem zagonu; GPS lahko ponovno vključiš v istem meniju. V release gradnji to orodje ni prikazano.

## Preverjanje

```sh
flutter analyze
flutter test
flutter test --dart-define=LIVE_MARIBORINFO=true test/mariborinfo_repository_test.dart --plain-name "LIVE Mariborinfo"
flutter build apk --debug --dart-define-from-file=auth.shared.json
```

Živi test je izrecno vključen in preveri eno stran z dejanskimi podrobnostmi; običajni testi uporabljajo sintetičen HTML in prestrežene HTTP odgovore. [Scenarij uporabniškega pregleda](../vault/UI-008-maribor-cas-in-lokacija.md).
