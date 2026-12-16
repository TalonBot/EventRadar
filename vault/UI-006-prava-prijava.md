# UI-006 — prava prijava

Stanje: **Google tok potrjen v živo; e-poštni tok in končen izgled čakata na preizkus**. Veja `codex/eventradar-varna-prijava` izhaja iz `cf79bc6`; uporabnik je po Google preizkusu izrecno odobril združitev trenutne aplikacije v main.

## Cilj

Uporabnik je prototip zaključil kot prvi korak in izrecno naročil varna gesla ter Google prijavo. Nov zaslon ohrani temno steklo in izbrano temo, z jasnim Google gumbom, ločilom za e-pošto, polji za e-pošto/geslo, obnovitvijo in registracijo. Registracija ima ime, geslo in potrditev gesla; karakter je predogled v barvi teme.

## Izvedba

Supabase Auth nadomesti lokalno prijavo z imenom. Gesla se ne shranjujejo v aplikaciji. Seja in PKCE podatki uporabljajo šifrirano shrambo Androida. Veljavna server-side seja odpira zemljevid; stara `activeProfile` vrednost se odstrani, zgodovinski `profiles`/`tone` ostanejo neaktivni podatki. Barvna tema se ohrani.

Nova gesla zahtevajo vsaj 15 znakov in največ 72 UTF-8 bajtov. Ujemanje potrditve, prikaz/skritje, autofill, paste, e-poštna potrditev in generična obnovitvena obvestila so del toka. Mejo gesla mora uveljaviti tudi Supabase. Obnovitvena seja najprej pokaže novo geslo, ne zemljevida. Google teče v zunanjem brskalniku s PKCE; ni lastnega geselskega strežnika ali skrivnosti OAuth v aplikaciji.

## Dokazi in omejitve

[REF-010/011](reference/README.md) sta posnetka nastavitev, ne končno potrjen izgled. Javni `/auth/v1/settings` je vrnil 200: e-pošta je vključena in zahteva potrditev; ob prvem preverjanju je bil Google izključen. To ni dokaz uspešne prijave. Skrivni ključi se ne arhivirajo v vault.

Pravi Google račun, dostavo pošte, odpiranje potrditve na istem emulatorju, spremembo gesla in obnovo seje je treba preveriti v živo. Avtomatizirani testi uporabljajo testni API in pravi SDK s prestreženimi HTTP odgovori. [Navodila in scenarij](../dokumentacija/prijava-supabase.md).

## Pregled za Tilna

- Poglej nov login v emulatorju, preizkusi prikaz/skritje gesla ter registracijo in tipkovnico.
- Dokončaj nastavitve ponudnikov in oba povratna URL-ja, potrdi najmanjšo dolžino gesla na strežniku.
- Izvedi registracijo, potrditev, pravilno/napačno geslo, odjavo, ponovni zagon, obnovitev ter Google. Vizualni izgled in živa integracija še nista potrjena.

## Zaključno preverjanje

- `flutter analyze`: brez opozoril. Vseh 38 avtomatiziranih testov uspe, vključno s produkcijskim SDK na prestreženih HTTP odgovorih, varno shrambo in preprečitvijo vmesne nepotrjene seje med OAuth izmenjavo.
- Debug APK uspešno zgrajen in aplikacija z javno lokalno konfiguracijo nameščena v emulatorju.
- Ponovno preverjanje javnih nastavitev: e-pošta in Google sta vključena, potrditev e-pošte je obvezna.
- **Tilen je potrdil:** »Prijava deluje in odpre zemljevid.« To je živ preizkus Googla na emulatorju, ne zgolj mock test.
- Registracija/pošta, ponastavitev gesla in strežniška najmanjša dolžina gesla še nimajo žive potrditve. Navodila so pripravljena. Uporabnik je nato izrecno odobril združitev; e-poštni preizkus ostane ločeno odprt.

## Odobrena združitev

Tilen: »okej super to lahko tudi das na main saj deluje login in imamo funkcijonalno aplikacijo«. To je izrecna odobritev združitve trenutne aplikacije, vključno s predhodno 3D vejo. Ne pomeni, da je bil opravljen še nepotrjen e-poštni ali vsak vizualni preizkus. Koda prijave: `6348e04`.
