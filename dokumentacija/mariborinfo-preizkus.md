# Preizkus vira Mariborinfo

Preizkus je bil izveden 17. decembra 2026 ob 22.09 po času Europe/Ljubljana. Običajen Python zahtevek `requests.get` je za koledar vrnil HTTP 200 in `text/html`. Razčlenjevanje s knjižnico BeautifulSoup4 je na dveh straneh našlo 39 različnih prihodnjih dogodkov na domeni Mariborinfo. Pri 25 zapisih je imelo prizorišče v imenu izrecno naveden Maribor. Iz teh sem sestavil diagnostični JSON z desetimi dogodki. [Koledar dogodkov](https://mariborinfo.com/dogodki), [druga stran](https://mariborinfo.com/dogodki?page=1).

## Dostop in razčlenjevanje

| Preverjanje | Rezultat |
| --- | --- |
| `robots.txt` | HTTP 200. Pravila za `User-agent: *` ne izključujejo `/dogodki` ali `/dogodek/`. [robots.txt](https://mariborinfo.com/robots.txt) |
| RSS, API in JSON-LD | Javno dokumentiranega API-ja za dogodke nisem našel. Pot `/dogodki/feed` vrne HTML. V pregledanih straneh koledarja in dveh podrobnostih ni bilo JSON-LD ali deklariranega RSS. [Pot feed](https://mariborinfo.com/dogodki/feed) |
| Paginacija in filtra | Povezava `?page=1` vrne drugo stran. Obrazec uporablja GET na `/dogodki/mariborinfo` s parametroma `vrsta_dogodka` in `termin`. Kombinacija Glasba in 18. december je vrnila osem veljavnih kartic Mariborinfo. [Preverjeni filter](https://mariborinfo.com/dogodki/mariborinfo?vrsta_dogodka=60769&termin=2026-12-18) |
| Podrobne strani | Mikrooznačbe schema.org Event izpostavijo `startDate`, povezavo s prizoriščem in kanonični URL. Pri dveh pregledanih dogodkih sta ura in prizorišče sovpadala z vidnim zapisom v koledarju. [Prihod dedka Mraza](https://mariborinfo.com/dogodek/prihod-dedka-mraza/459486), [Jakov Jozinović](https://mariborinfo.com/dogodek/jakov-jozinovic/456565) |
| Datumi | Na seznamu je bil npr. `datetime="2026-12-18CET17:12:00"`, vidna ura in zapis `startDate` v podrobnostih pa sta pokazala 17.30. Za vzorec sem razčlenil vidno uro s časovnim pasom Europe/Ljubljana. Preveril sem zimski odmik +01:00 in poletni +02:00. |
| Identiteta in manjkajoča polja | ID je številčni zaključek originalne poti. Zapise sem razločil po ID-ju znotraj vira. Vzorec uporablja `null` za manjkajoče ali nepotrjene vrednosti. Opisi in slike so izpuščeni. Dogodki brez preverjenih koordinat so primerni za seznam. |

## Dovoljenje in nadaljevanje

Noga portala navaja pridržane pravice. Med pregledanimi javnimi stranmi nisem našel licence ali objavljenih pogojev, ki bi dovoljevali redni avtomatski uvoz in prikaz metapodatkov v drugi aplikaciji. Dostopnost HTML-ja in pravila za pajke odgovarjajo na vprašanje tehničnega dostopa. Za izvedbeno fazo čakam na potrditev dopustnosti ponovne uporabe. [Koledar in obvestilo o pravicah](https://mariborinfo.com/dogodki), [kontakt izdajatelja](https://mariborinfo.com/kdo-smo-mariborinfo).

Po potrditvi je primeren uvoz iz javnega koledarja prek Python `requests` in BeautifulSoup4, s prednostjo strukturiranemu času na podrobnostih in kontrolirano paginacijo. Lokalna razvojna faza že vključuje [razčlenjevalnik shranjenega HTML-ja](../importer/README.md), [migracijo z enoličnim ključem in RLS](../supabase/README.md) ter [predogled s sintetičnimi podatki](../app/README.md). Dovoljenje vira in odobritev oddaljene migracije ostajata ločena koraka.
