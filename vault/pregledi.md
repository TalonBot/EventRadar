# Vrsta vizualnih pregledov

Aktualno stanje je spodaj; podrobnosti v nadaljevanju ohranjajo tudi zgodovinske zapise. Usklajeno z main pri `4a30fd0` in uporabnikovo zahtevo za design opomnik, 18. 12. 2026.

| ID | Sprememba | Aktualno stanje | Dokaz |
| --- | --- | --- | --- |
| OKOLJE-001 | Emulator in označevanje | Tehnično preverjeno; zagon posodobljen za skupno konfiguracijo | [Navodila](../dokumentacija/zagon-in-gradnja.md) |
| UI-001 | Začetni zasloni | Zgodovinska osnova, združena; lokalno prijavo je nadomestil UI-006 | [Pregled](UI-001-zacetni-zasloni.md) |
| UI-002 | 3D zemljevid in teme | Funkcionalna osnova na main; prenova modelov še načrtovana | [Pregled](UI-002-3d-in-teme.md) |
| UI-004 | Enotne stavbe in palete | Posamezne vizualne pripombe sledimo v DESIGN-003 | [Pregled](UI-004-palete-in-stavbe.md) |
| UI-005 | Enoten izris in signal | Osnova na main; vizualni pregled problematičnih streh ločen | [Pregled](UI-005-enoten-izris-in-signal.md) |
| UI-006 | Supabase in Google | Google potrjen v živo, e-poštni preizkus odprt | [Pregled](UI-006-prava-prijava.md) |
| UI-007 | Sintetični dogodki | Zgodovinski razvojni predogled | [Pregled](UI-007-sinteticni-dogodki.md) |
| UI-008 | Mariborinfo, čas in lokacija | Uporabnik potrdil trenutno fazo; na main | [Pregled](UI-008-maribor-cas-in-lokacija.md) |
| UI-009 | Območja in osveževanje | Uporabnik potrdil trenutno fazo; na main | [Pregled](UI-009-obmocja-in-osvezevanje.md) |
| UI-010 | Enourni zamik in glava | Uporabnik potrdil trenutno fazo; na main | [Pregled](UI-010-zamik-in-glava.md) |
| UI-011 | Toon hiše | Dokumentiran predlog, odobrena objava opomnika; brez novega izrisa | [Pregled](UI-011-toon-mesto.md) |

## OKOLJE-001 — tehnično preverjanje 16. 12. 2026

- Android Pixel 7 z API 36 se je zagnal do domačega zaslona; `sys.boot_completed` je vrnil `1`.
- Flutter prepozna napravo `emulator-5554`; Android toolchain in licence so veljavni.
- Skripta za zagon prepozna že odprt emulator in ne zažene drugega.
- Zajem ustvari lokalno sliko PNG in jo odpre v ShareX Image Editor z orodji za obris, puščice in besedilo; prikaz je pregledan.
- Ob ponovnem zajemu je en prenos ADB spodletel; skripta sedaj prenos ponovi največ trikrat in preveri, da slika ni prazna.
- Bližnjici na namizju: `EventRadar - Android` in `EventRadar - Oznaci zaslon`.
- Uporabniški preizkus: odpri bližnjico za označevanje, obkroži del zaslona, dodaj pripombo, shrani sliko in jo priloži pogovoru.
- Tilnova potrditev: še ni podana. To ni preizkus aplikacije EventRadar, saj še ni implementirana.

Nove preglede dodajava z zaporednimi ID-ji `UI-001`, `UI-002` itd. Posamezen zapis ustvariva iz [predloge](predloga-pregleda.md).

## UI-004 — palete in enotne stavbe

Čaka na Tilnov vizualni preizkus. [Popravek, dokazi in scenarij](UI-004-palete-in-stavbe.md). Uspešni avtomatizirani testi niso potrditev izgleda.

## UI-005 — enoten izris in signal teme

[Pregled](UI-005-enoten-izris-in-signal.md): prejšnji popravek streh ni potrjen. Nov enoten izris ter barva karakterja/pike po temi čakata na Tilnov preizkus.

## UI-006 — prijava Supabase in Google

[Pregled](UI-006-prava-prijava.md): nova strežniška prijava, obnova in Google PKCE. Google tok je Tilen potrdil v živo; registracija/pošta in obnovitev gesla ter končen izgled še čakajo na pregled.

## Združitev trenutne aplikacije

Tilen je po preizkusu Googla izrecno odobril prenos trenutne aplikacije v main. UI-006 in 3D osnova sta vključena v to odobritev. Preostali e-poštni/vizualni preizkusi se vodijo ločeno; niso izbrisani ali označeni kot izvedeni.

- [UI-008: Mariborinfo, časovni drsnik in testna lokacija](UI-008-maribor-cas-in-lokacija.md) — potrjeno za trenutno fazo in objavljeno na main; živi vir, Flutter testi in Android predogled preverjeni tehnično.

- [Območja in samodejno osveževanje](UI-009-obmocja-in-osvezevanje.md) — novi pregled po objavi UI-008 na main.

- [UI-010: enourni zamik in poenostavljena glava](UI-010-zamik-in-glava.md) — čaka na uporabniški preizkus.

## UI-011 — opomnik za novo prenovo

[Design opomnik](design-opomnik.md) in [pregled projekta](../dokumentacija/pregled-projekta.md) sta pripravljena na uporabnikovo zahtevo. Prenesen je samo načrt s stare toon veje; najnovejša izvedba dogodkov na main ostane ohranjena. Objava dokumentacije ne potrjuje nove grafike ali oddaljenih posegov.
