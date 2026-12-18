# Pregled projekta in odprte naloge

Posodobljeno **18. 12. 2026**. Pregled temelji na kodi in dokumentaciji `main` pri `4a30fd0`; vključuje današnji opomnik za toon design. Ne predpostavlja, da so nezdružene veje, lokalni zasebni podatki ali pripravljene migracije že del produkcije. To je vstopna točka za naslednjo razvojno sejo.

## Kaj je na main

| Področje | Izvedeno | Potrditev oziroma omejitev |
| --- | --- | --- |
| Prijava | Supabase Auth: e-pošta/geslo, Google PKCE, potrditev e-pošte, ponovna potrditev, obnova in varna seja | Google je Tilen potrdil v živo. E-poštni tok in obnova še potrebujeta ločen živ preizkus. [UI-006](../vault/UI-006-prava-prijava.md) |
| Zagon in konfiguracija | Skupni javni `app/auth.shared.json`, prezrta lokalna prilagoditev in navodila za run/build | Konfiguracijo je treba vgraditi z dart-define; uspešna gradnja brez nje ne potrjuje prijave. [Vodič](zagon-in-gradnja.md) |
| Zemljevid in tema | MapLibre, globalne vektorske ploščice, izrisani 3D obrisi, položaj, 2D/3D, premikanje in šest tem | Tematski signal karakterja/lokacije; novi toon modeli še niso izvedeni. Posamezne vizualne pripombe ostajajo v vaultu. [Design opomnik](../vault/design-opomnik.md) |
| Dogodki v aplikaciji | Razvojni HTTPS zajem Mariborinfo, seznam/podrobnosti, izvorni URL, oznake samo s preverjenimi koordinatami, sintetični način | Zasebni razvojni predogled; največ štiri strani, ne celoten koledar ali pokritost cele Slovenije. [Zajem](mariborinfo-zajem.md) |
| Čas in postavitev | Kumulativni razpon dni, spodnja kartica in prikaz dogodka do začetka + 60 minut; odstranjena stara slogana | Pravilno časovno območje Europe/Ljubljana. Uporabnik je UI-008–010 odobril za trenutno fazo. [UI-010](../vault/UI-010-zamik-in-glava.md) |
| Območja in svežina | Vidni zemljevid izbere registrirani vir; minutni pregled, zajem po 30 minutah starosti, predpomnilnik in zamik po napaki | Izveden je samo vir Maribor. Ob zaprti aplikaciji ni stalnega zbiranja. [Območja](dogodki-obmocja-osvezevanje.md) |
| Uvoznik Python | Lokalni HTML parser, normalizacija, deduplikacija, izvor časa in potrjenih koordinat, dry-run in sintetični testi | Ni periodični strežniški delavec. Dejanski razvojni vzorci ostanejo zunaj Gita. [Uvoznik](../importer/README.md) |
| Podatkovna shema | SQL migracija virov, kategorij, prizorišč/dogodkov, RLS in SQL preverjanje; odjemalec kataloga v kodi | Oddaljena migracija ni izvedena; skupni katalog ni povezan v privzetem toku. [Supabase](../supabase/README.md) |

Referenčni commiti: `6348e04` prijava, `d2a3901` javna konfiguracija, `6219c4f` živi razvojni prikaz, `9a900a2` območja/osveževanje, `1e14476` enourni zamik in glava, `4a30fd0` naslednja naloga kataloga. To so dokazi razvoja, ne nadomestilo uporabniškega preizkusa.

## Naslednje delo in odvisnosti

| ID | Naloga | Naslednji konkretni korak | Zaključek |
| --- | --- | --- | --- |
| DATA-001 | Skupni strežniški katalog — naslednja podatkovna naloga | Pripravi varen strežniški vnos in branje istega kataloga na dveh napravah; načrt je že pripravljen | Napravi dobita isti preverjeni katalog brez dveh lastnih začetnih zajemov. [Celotna merila](naslednjic-skupni-katalog.md) |
| DATA-002 | Stalno zbiranje brez odprte aplikacije | Po registriranih virih dodaj strežniški urnik, zaklepe, omejitve, ponovitve in evidenco popolnosti zajema | Zajem preverjeno teče tudi ob zaprti aplikaciji; delen/neuspešen zajem ne izbriše znanih dogodkov |
| DATA-003 | Več mest/regij/držav | Poveži dovoljen adapter za novo registrirano območje; ne zamenjuj registra območij z dejansko pokritostjo | Novo območje ima resničen vir, preverjene lokacije, ločen urnik in pošten prikaz pokritosti |
| DESIGN-001 | Toon hiše | Dokaz izrisa ene hiše na pravi lokaciji v Androidu, potem mala soseska | Tilen potrdi videz, izmerjena je zmogljivost in obstoječe funkcije ostanejo. [Opomnik](../vault/design-opomnik.md) |
| DESIGN-002/003 | Dogodki na novem izrisu in preostale strešne pripombe | Oznake, drsnik/kartica, lokacijski signal in pregled problematičnih streh | Ni regresij postavitve, geografije ali časa; konkretne vizualne pripombe so pregledane |
| QA-001 | E-poštna avtentikacija | Živa registracija, potrditev, napačno/pravilno geslo, obnova ter ponovni zagon | Preverjeno s testnim računom; preveri tudi strežniško pravilo dolžine gesla. [Scenarij](prijava-supabase.md) |
| PRODUCT-001 | Preostanek prvotne zasnove | Pred izvedbo določi obseg iskanja, kategorijskih filtrov, priljubljenih in brskanja brez prijave | To so še načrtovane funkcije; ne štej jih kot izvedene zaradi delujočega seznama ali Google prijave. [Prvotni načrt](nacrt-dela.md) |

Podatkovni katalog in design sta ločena sklopa. Zadnja uporabnikova zahteva v tej seji je zapis in uskladitev opomnika; ne začne implementacije obeh sklopov hkrati. Drevesa, vozila in dodatna dekoracija toon mesta so morebitna poznejša razširitev, ne pogoj prve hiše.

## Meje, ki ostajajo odprte

- **Dovoljenje vira:** redni avtomatski dostop in javna objava Mariborinfo zahtevata potrjeno dovoljenje. Sedanja zasebna razvojna izvedba tega ne dokazuje. Opisov/fotografij ne prevzemaj brez dovoljenja.
- **Oddaljena baza:** koda migracije, SQL testi in vgrajena možnost odjemalca niso dokaz uporabljene oddaljene sheme. Pred posegom pripravi pregledljive spremembe in pridobi izrecno uporabnikovo potrditev. Objava te dokumentacije je ne nadomesti.
- **Pokritost:** samo Mariborinfo/Maribor; približno območje vira ni administrativna meja ali zagotovilo popolnosti. Brez vira pokaži nepokritost, ne lažnega praznega kataloga.
- **Zanesljivost:** 24-urni lokalni posnetek in osveževanje med uporabo nista skupna baza ali zbiranje na strežniku. Odpovedi, odsotnost v delnem zajemu in potek dogodka so različna stanja.
- **Nove hiše:** objavljen načrt še ni modelna knjižnica ali delujoča integracija GLB. Najprej preveri sedanje knjižnice in Android izris.

## Preverjanje in način posodabljanja pregleda

V [zapisu UI-010](../vault/UI-010-zamik-in-glava.md) je za zadnjo izvedbeno spremembo zabeležena uspešna analiza, 54 Flutter testov (živi omrežni test privzeto preskočen), 9 testov uvoznika in debug APK. To je zgodovinski rezultat te izvedbe, ne novo izvajanje testov v današnji dokumentacijski seji. Tu preverjamo strukturo in povezave z `python scripts/check_project.py` ter celovitost diff-a.

Ob naslednjem cilju ustvari novo vejo iz posodobljenega main, najprej preberi ta pregled, AGENTS.md in relevantni UI zapis. Posodobi stanje »načrtovano / izvedeno / tehnično preverjeno / uporabniško potrjeno«, pripni dokaz in ohrani odprte omejitve. Pri kodi izvedi pripadajoče teste; pri gradnji uporabi [aktualna navodila](zagon-in-gradnja.md). Ne oživljaj stare celotne veje samo zaradi načrta: toon opomnik je sem prenesen brez vračanja stare aplikacije.
