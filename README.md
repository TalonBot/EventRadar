# EventRadar

EventRadar razvijava kot mobilno aplikacijo za odkrivanje dogodkov v Sloveniji pri predmetu RVIR v študijskem letu 2026/2027. Na enem mestu želiva omogočiti pregled koncertov, zabav, festivalov, športnih in kulturnih dogodkov.

**Člana ekipe:** Tilen Gabor ([@TalonBot](https://github.com/TalonBot)) in Jan Vid Gorenjak ([@janvidgo](https://github.com/janvidgo)).

## Stanje projekta

**Pregled za naslednjo sejo:** [kaj je na main in kaj še potrebujemo](dokumentacija/pregled-projekta.md). Za oblikovalsko delo je pripravljen [opomnik za design](vault/design-opomnik.md), vključno s toon hišami; novi modeli še niso izvedeni.

Trenutna razvojna različica na `main` vključuje [dejanski HTTPS zajem Mariborinfo, kumulativni časovni drsnik in testno lokacijo](dokumentacija/mariborinfo-zajem.md). Običajni zagon po prijavi uporabi živi vir; ne potrebuje zasebne datoteke z dogodki.


**Prvi zagon na drugem računalniku:** [zagon, gradnja APK-ja in diagnostika Google prijave za sodelavce ter agente](dokumentacija/zagon-in-gradnja.md). Siv gumb »Nadaljuj z Googlom« najprej preveri z lokalno konfiguracijo Supabase: skupni `app/auth.shared.json` je v Gitu, pri `flutter run` in `flutter build` ga moraš podati z `--dart-define-from-file=auth.shared.json` iz mape `app/`.

EventRadar za Android vključuje prijavo Supabase Auth, stiliziran 3D zemljevid z lokacijo naprave, karakter in šest barvnih tem. Google prijavo in vrnitev na zemljevid je uporabnik potrdil v emulatorju. E-poštni tok in obnova gesla še potrebujeta živ preizkus.

Lokalni prototip dogodkov vključuje razčlenjevanje shranjenega HTML-ja, normalizacijo, dry-run, migracijo kataloga in Flutter predogled. Predogled prikazuje seznam, podrobnosti in izvorne povezave; na zemljevid postavi samo dogodke s preverjenimi koordinatami. V emulatorju je bilo preverjenih vseh 10 dejanskih dogodkov iz zasebnega vzorca Mariborinfo, ki je ostal zunaj Gita. Ta starejši prototip je ohranjen; novi predogled uporablja živi Mariborinfo vir, sintetični je izbiren. [Uvoznik](importer/README.md), [migracija](supabase/README.md), [Flutter predogled](app/README.md), [preizkus vira](dokumentacija/mariborinfo-preizkus.md).

Oddaljena migracija čaka na potrditev. Redni uvoz in javni prikaz podatkov Mariborinfo čakata na dovoljenje vira.

## Načrtovane funkcionalnosti

- Pregled, iskanje in filtriranje dogodkov po mestu, kategoriji in datumu.
- Podrobnosti dogodka, povezava do vstopnic in prikaz na zemljevidu.
- Brskanje brez prijave ter prijava in shranjevanje priljubljenih.
- Uvoz iz dovoljenih virov s preverjanjem in prepoznavanjem podvojitev.

Komentarje in ročni vnos organizatorjev bova obravnavala kot razširitev po osnovni različici. Podrobno zasnovo in obstoječe mockupe ohranjava v [prototipni dokumentaciji](dokumentacija/EventRadar_Prototipna_Dokumentacija.docx).

## Predvidene tehnologije

| Del | Tehnologija |
| --- | --- |
| Mobilna aplikacija | Flutter in Dart |
| Podatki in prijava | Supabase, PostgreSQL, Supabase Auth in RLS |
| Uvoz dogodkov | Python |
| Zemljevid | MapLibre GL, OpenFreeMap/OpenMapTiles in podatki OpenStreetMap |
| Organizacija in preverjanje | GitHub Issues, Pull Requests in GitHub Actions |

Tehnologije izhajajo iz že pripravljene zasnove. Odprte odločitve spremljava v [načrtu dela](dokumentacija/nacrt-dela.md).

## Struktura repozitorija

```text
.github/workflows/   začetno preverjanje projekta
app/                interaktivni vizualni prototip Flutter za Android
importer/           prostor za uvoznik Python
supabase/           prostor za shemo in migracije podatkovne baze
dokumentacija/      obstoječa zasnova, mockup, načrt dela in pregled mejnika
scripts/            lokalna preverjanja, ki jih izvaja tudi CI
vault/              ločen oblikovalski spomin in razvrščene slikovne reference
```

## Dokumentacija in delo

- [Pregled izvedenega, odprtega in naslednjih nalog](dokumentacija/pregled-projekta.md)
- [Opomnik za design in toon mesto](vault/design-opomnik.md)
- [Prava prijava in nastavitev Supabase/Google](dokumentacija/prijava-supabase.md)
- [EventRadar vault za izgled aplikacije](vault/README.md)
- [Lokalni emulator in označevanje popravkov](dokumentacija/lokalno-preizkusanje.md)
- [Kazalo dokumentacije in pregled zahtev](dokumentacija/README.md)
- [Načrt razvoja in razdelitev odgovornosti](dokumentacija/nacrt-dela.md)
- [Pripravljene začetne naloge](dokumentacija/zacetne-naloge.md)
- [GitHub Issues](https://github.com/TalonBot/EventRadar/issues)
- [GitHub Actions](https://github.com/TalonBot/EventRadar/actions)

## Lokalno preverjanje

Za trenutno preverjanje potrebujeva Python 3.12 brez dodatnih paketov. Iz korena repozitorija zaženeva:

```sh
python scripts/check_project.py
```

Preveriva zahtevane datoteke, vsebino Wordovega dokumenta, vključeno sliko mockupa in lokalne povezave v Markdownu. Enak ukaz izvaja workflow ob pushu, pull requestu ali ročnem zagonu. Za aplikacijo v `app/` izvajava še `flutter analyze`, `flutter test` in `flutter build apk --debug`; podrobnosti so v njenem README.

Spremembe pripravljava na vsebinskih vejah, jih poveževa z nalogo ter jih pred združitvijo medsebojno pregledava. Gesel, dostopnih žetonov in ključa Supabase `service_role` ne vključujeva v repozitorij.

## Naslednja naloga

[Skupni strežniški katalog dogodkov in osveževanje v ozadju](dokumentacija/naslednjic-skupni-katalog.md) ostaja naslednja podatkovna naloga. [Toon hiše](vault/design-opomnik.md) so ločen opomnik za naslednjo prenovo izgleda. Oboje je načrtovano, še ne izvedeno; vrstni red in odvisnosti so v [pregledu projekta](dokumentacija/pregled-projekta.md).
