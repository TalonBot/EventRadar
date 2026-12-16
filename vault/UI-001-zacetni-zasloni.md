# UI-001 — prvi zasloni EventRadar

- Datum: 16. 12. 2026
- Veja: `codex/eventradar-vizualni-prototip`
- Stanje: **združeno v main na izrecno uporabnikovo naročilo**, do `8ddada6`. Zapis spodaj ohranja prejšnji tehnični pregled; nova 3D izvedba je v UI-002.
- Zahteva: [REF-001–004](reference/README.md), futurističen glasbeni občutek. Prijava → uporabniško ime in moder/rožnat stickman → zemljevid z barvno lokacijsko piko. Brez dogodkov.
- Izvedba: Flutter za Android, lokalni profili in ohranjena seja; dostop do lokacije šele ob uporabnikovi akciji. Dejanska lokacija naprave, v emulatorju simulirana. Brez dovoljenja je prikazan predogled Ljubljane brez izmišljene pike.
- Interakcije: pomikanje obrazcev, tipkanje, izbira karakterja, prehodi, premikanje/povečava zemljevida, osvežitev lokacije, profil in odjava.

## Dokazi in ocena agenta

- [Prijava](reference/dobre/UI-001-prijava.png): dobra prva hierarhija in vijoličen glasbeni motiv; uporabnik še ni potrdil.
- [Karakterja](reference/dobre/UI-001-karakterja.png): jasno vidna modra/rožnata izbira; uporabnik še ni potrdil.
- [Zemljevid](reference/dobre/UI-001-zemljevid.png): delujoč temen zemljevid s profilom in dovoljenjem za lokacijo; uporabnik še ni potrdil.
- [Slab primer CARTO](reference/slabe/UI-001-carto-api.png): tehnična napaka dobavitelja, popravljena z OpenStreetMap in temnim barvnim filtrom.

## Preverjanje

- Sedem avtomatskih testov: lokalni profili in seja, validacija, oba karakterja in barvi pike, prehod po ustvarjanju in ponovna prijava, zavrnjena lokacija, majhen zaslon in povečana pisava ter Androidov začetni okvir z velikostjo 0.
- `flutter analyze` brez težav; razvojni Android APK zgrajen.
- V emulatorju sta pregledana prijava in ustvarjanje profila; zaslonska tipkovnica in prehod do zemljevida delujeta. Vnos prek orodja za prilepljanje ni deloval, zato je za nadaljnje delo v virtualni napravi vključena fizična tipkovnica (`hw.keyboard=yes`). Zaslonska tipkovnica je delovala tudi pred tem.
- Popravljeno prelivanje glave pri večji pisavi in neveljavna minimalna višina med začetnim Androidovim okvirjem z višino 0.
- Ploščice OpenStreetMap so pregledane v emulatorju; končni izgled in dostop do lokacije mora potrditi Tilen. Lokacijska pika za obe barvi je pokrita s testi z vbrizgano lokacijo.
- Aplikacija je med delom prikazana v vidnem emulatorju in se sproti osvežuje. Na namizju je bližnjica `EventRadar - Aplikacija`.
- Za ponovljiv test je GPS emulatorja nastavljen na Ljubljano (46.0569, 14.5058); to je simulacija, ne lokacija uporabnika.

## Tilnov preizkus

1. Ustvari svoj profil z imenom in izbranim karakterjem.
2. Preveri razmike, velikost naslovov, sij in jasno označeno izbiro. Po potrebi priloži obkrožen posnetek.
3. Na zemljevidu izberi **Pokaži mojo lokacijo**, dovoli dostop in preveri barvo pike. Emulator uporablja lokacijo navidezne naprave, ne lokacije računalnika.
4. Preveri premikanje in povečavo; tapni karakter za odjavo in ponovno prijavo.
5. Napiši, katere dele ohraniva in katere popraviva. Brez te potrditve veje ne združiva.

Tilnova končna ocena: še ni podana.
