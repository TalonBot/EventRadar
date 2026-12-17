# Uvoz dogodkov

Adapter bere lokalno shranjeni HTML v obliki koledarja Mariborinfo. Dokler dovoljenje ni potrjeno, uporabljaj sintetične vzorce. Uvoznik ne pošilja zahtevkov na portal in se ne izvaja periodično.

Iz korena repozitorija:

```powershell
python -m pip install -r importer/requirements.txt
python -m unittest discover -s importer/tests -v
python -m importer importer/tests/fixtures/listing.html --details-dir importer/tests/fixtures/details --reviewed-venues importer/tests/fixtures/reviewed-venues.json --synthetic --as-of 2026-12-17T22:00:00+01:00 --dry-run
```

Izhod JSON je na standardnem izhodu, število veljavnih zapisov, dvojnikov in zavrnitev pa v diagnostičnem izpisu. Privzeti način je dry-run. Izrecni `--write-local` zahteva `--synthetic`, lokalno Supabase zbirko z nameščeno migracijo ter okoljski spremenljivki `EVENTRADAR_LOCAL_SUPABASE_URL` in `EVENTRADAR_LOCAL_SUPABASE_KEY`. Zapisovalnik sprejema samo lokalni naslov (npr. `http://127.0.0.1:54321`) in shranjuje neobjavljene sintetične podatke. Ključ z dovoljenjem za zapis je samo v lokalnem okolju.

Podrobna stran z ujemajočim se kanoničnim URL-jem ima prednost, kadar objavi `startDate` z odmikom. Sicer velja vidna ura na kartici v Europe/Ljubljana. Atribut `datetime` s kartice se prezre. Dvoumni ali neobstoječi krajevni časi zahtevajo potrjen odmik. Enaki ključi s konfliktnimi podatki se zavrnejo, popolnoma enaki zapisi pa se združijo.

Za geokodiranje pripravi seznam preverjenih rezultatov po [sintetičnem vzorcu](tests/fixtures/reviewed-venues.json). Rezultat iz dovoljenega geokoderja ali drugega zanesljivega vira označi kot `approved` po pregledu in navedi izvor koordinat. Uvoznik uporabi samo eno potrjeno ujemanje po prizorišču, naslovu, mestu in državi. Neznana ali dvoumna prizorišča ostanejo brez koordinat, zato jih aplikacija lahko prikaže samo na seznamu.
