# Vrsta vizualnih pregledov

| ID | Sprememba | Stanje | Dokaz |
| --- | --- | --- | --- |
| OKOLJE-001 | Priprava Android emulatorja in označevanja posnetkov | Čaka na uporabniški preizkus; tehnično preverjeno | [Navodila](../dokumentacija/lokalno-preizkusanje.md) |
| UI-001 | Prijava, dva karakterja in temen zemljevid | Združeno v main na izrecno uporabnikovo naročilo | [Pregled in posnetki](UI-001-zacetni-zasloni.md) |
| UI-002 | Stiliziran 3D zemljevid in barvne teme | Čaka na uporabniški pregled nove izvedbe | [Pregled](UI-002-3d-in-teme.md) |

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
