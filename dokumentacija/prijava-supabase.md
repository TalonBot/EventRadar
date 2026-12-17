# Prijava: Supabase in Google

## Trenutno stanje

Aplikacija uporablja Supabase Auth: e-pošto in geslo, potrditev e-pošte, ponovno pošiljanje potrditve, ponastavitev gesla in Google OAuth s PKCE. Stara lokalna prijava samo z imenom je odstranjena; prototipni profili niso pravi računi in se ne prenesejo kot overjeni uporabniki. Teme in zemljevid ostanejo ohranjeni.

Google tok je Tilen med razvojem preizkusil na emulatorju in potrdil uspešno vrnitev v EventRadar ter odprtje zemljevida. Živ e-poštni tok, obnova gesla in strežniška nastavitev dolžine gesla še potrebujejo potrditev. Javno preverjanje `/auth/v1/settings` je potrdilo dosegljivost povezanega projekta, vključeno e-pošto in obvezno potrditev. Ob prvem preverjanju Google še ni bil vključen; po uporabnikovi nastavitvi je ponovno preverjanje potrdilo vključena oba ponudnika. Preverjanje nastavitev ločimo od uporabnikove potrditve uspešne prijave.

## Javna konfiguracija aplikacije

Za celoten postopek na novem računalniku in gradnjo APK-ja glej [zagon in gradnjo](zagon-in-gradnja.md). **Siv gumb »Nadaljuj z Googlom«:** najprej preveri, ali gradnja vsebuje veljaven HTTPS URL in `sb_publishable_` ključ. Navaden `flutter run` ne prebere lokalnega JSON-a; dodaj spodnji argument in aplikacijo povsem znova zaženi. Google testni uporabniki in callback nastavitve pridejo na vrsto, ko se brskalniški tok sploh začne.

Za skupni projekt je javna konfiguracija že v [auth.shared.json](../app/auth.shared.json). Spodnji ukaz uporabi to datoteko. Za drug projekt kopiraj [primer](../app/auth.example.json) v `app/auth.local.json` in nastavi samo `SUPABASE_URL` ter `SUPABASE_PUBLISHABLE_KEY`. URL je HTTPS API naslov projekta, ne naslov `db.…` za PostgreSQL. Ključ se začne z `sb_publishable_` in je javna odjemalska konfiguracija, ne strežniška skrivnost. Lokalna datoteka je v `.gitignore`.

Iz `app/`:

```sh
flutter pub get
flutter run -d emulator-5554 --dart-define-from-file=auth.shared.json
```

Za naslednje zagone bližnjica oziroma `scripts/zazeni-aplikacijo.ps1` samodejno uporabi lokalno datoteko, če obstaja; za skupni projekt jo lahko prej kopiraš iz `auth.shared.json`, če lokalne še nimaš. Sprememba `dart-define` zahteva ponoven zagon z novo konfiguracijo; hot reload je ne spremeni. CI lahko brez konfiguracije zgradi aplikacijo; dejanja prijave so takrat onemogočena in zaslon pojasni manjkajočo povezavo. Ni lažne prijave ali lokalnega obvoda.

Gesla baze, `service_role`, `sb_secret_…`, Google Client Secret in osebni dostopni žetoni ne sodijo v Flutter, ta JSON ali Git. Razkrit strežniški ključ prekliči oziroma zamenjaj v Supabase; skrivnosti ne vpisuj v pogovor. Google Client Secret ostane izključno v nastavitvah ponudnika Supabase.

## Nastavitve Supabase

1. **Authentication → Sign In / Providers → Email**: omogoči e-pošto, obvezno potrditev naslova in najmanj **15 znakov** gesla. Odjemalsko pravilo samo po sebi ne zavaruje strežnika; enako mejo mora uveljavljati Supabase. Aplikacija dopušča presledke in dolge fraze, omejuje UTF-8 zapis na 72 bajtov in ne obrezuje gesel. Pri prijavi ne zavrača starih krajših gesel lokalno; odločitev sprejme strežnik. [Varnost gesel Supabase](https://supabase.com/docs/guides/auth/password-security).
2. **Authentication → URL Configuration → Redirect URLs**: dodaj točno obe povezavi:

   ```text
   si.eventradar://auth/callback
   si.eventradar://auth/recovery
   ```

   Ne uporabljaj širokih nadomestnih vzorcev. Google Console potrebuje HTTPS povratni naslov Supabase, ta seznam pa povratni povezavi v Android. To sta različna koraka. [Mobilne povratne povezave](https://supabase.com/docs/guides/auth/native-mobile-deep-linking).
3. E-poštne predloge za potrditev in obnovitev naj ohranijo privzeto `ConfirmationURL`, ki omogoča pravilno preverjanje in povratek. Povezavo odpri na isti napravi, kjer si začel registracijo/obnovitev: PKCE potrebuje lokalni verifier. Za zanesljivo pošto resničnim uporabnikom nastavi SMTP svojega ponudnika. Privzeti pošiljatelj je namenjen testiranju, ima nizke omejitve in pošilja le članom ekipe projekta. [SMTP in omejitve](https://supabase.com/docs/guides/auth/auth-smtp).
4. Vključen RLS za nove javne tabele in izključeno samodejno dodeljevanje API pravic sta dobra osnova. Ta naloga ne ustvarja javnih tabel; `auth.users` in gesla upravlja Supabase. Pri prihodnjih tabelah morajo migracije posebej določiti GRANT in pravila RLS. [Zaščita Data API](https://supabase.com/docs/guides/api/securing-your-api).

Za javno objavo bo treba glede na uporabo urediti tudi omejevanje zlorab, preverjanje razkritih gesel, razpoložljivost SMTP in podpis izdaje aplikacije. V tem koraku ne dodajamo dogodkov ali podatkovne sheme zanje.

## Google OAuth

1. Odpri [Google Auth Platform](https://console.cloud.google.com/auth/clients). Izberi ali ustvari projekt. Izpolni Branding, podporni e-mail in kontakt razvijalca; Audience nastavi na External. V načinu Testing preveri zahtevane scopes: pri samih `openid`, `email`, `profile` Google dopušča prijavo tudi brez seznama testnih uporabnikov; pri dodatnih scopes dodaj dovoljene testne račune. [Pravila Audience](https://support.google.com/cloud/answer/15549945?hl=en).
2. Ustvari **OAuth Client → Web application**. Ta aplikacija uporablja zunanji brskalnik, ne nativnega Android Google SDK. Android SHA ključ zato ni konfiguracija tega toka.
3. V **Authorized redirect URIs** vnesi točno `https://PROJECT_REF.supabase.co/auth/v1/callback`, pri čemer uporabi dejanski ref projekta. Celoten naslov je prikazan tudi na dnu Google ponudnika v Supabase.
4. V Supabase pod **Authentication → Sign In / Providers → Google** vključi ponudnika, prilepi Web Client ID in Client Secret ter shrani. **Skip nonce checks** in **Allow users without an email** naj ostaneta izključena.
5. Ne dodajaj Google Client Secret v aplikacijo. Aplikacija odpre Supabase OAuth z `provider=google`, `redirect_to` in PKCE izzivom; izmenjavo skrivnosti upravlja ponudnik.

[Uradni postopek Supabase za Google](https://supabase.com/docs/guides/auth/social-sign-in/auth-google).

## Kako je prijava izvedena

- Gesla se pošljejo po HTTPS uradnemu SDK; aplikacija jih ne shranjuje, ne zapisuje v dnevnik in ne izračunava lastnih geselskih zgoščenk. Strežnik Supabase shranjuje zgoščena gesla. [Podrobnosti](https://supabase.com/docs/guides/auth/password-security).
- Seja, refresh token, stanje obnove in PKCE verifier so v `flutter_secure_storage`, ločeno po projektu. Nastavitve teme ostanejo v SharedPreferences. Android backup je izključen; produkcijski manifest ne dovoljuje nezaščitenega HTTP prometa.
- Ob ponovnem zagonu profil iz obnovljene seje preverimo s strežniškim `getUser`; lokalno uporabniško ime ali stari profil ne more odpreti zemljevida. Ob napaki preverjanja ostane prijava.
- Globoke povezave obravnava `app_links`: samo lastna shema, točen gostitelj in dve poti, brez implicitnih tokenov v fragmentu. Enkratno kodo izmenja uradni PKCE mehanizem. Odprtje brskalnika ne šteje kot uspešna prijava.
- Ob obnovitvi gesla se zemljevid skrije in pokaže obrazec za novo geslo. Označba obnove se varno ohrani tudi po ponovnem zagonu. Shranitev gesla zahteva preverjeno sejo obnove, ne samo prejetega URL-ja.
- Obvestila o obnovi in registraciji ne potrjujejo obstoja tujega računa. Napake ponudnika se prevedejo v kratka slovenska obvestila brez internih podrobnosti.
- Uporabniško ime je prikazni metapodatek, ne avtoriteta za dostop; identiteto določa ID preverjenega uporabnika.

## Uporabniški preizkus

1. Registriraj nov račun z naslovom, na katerega sme projekt poslati pošto, in novim dolgim geslom. Do potrditve e-pošte ne sme biti dostopa do zemljevida.
2. Odpri potrditev v brskalniku na emulatorju/telefonu, kjer je bila registracija. Vrni se v EventRadar. Poskusi odjavo in prijavo z geslom, nato napačno geslo; napačno geslo ne sme odpreti zemljevida.
3. Ponovno zaženi aplikacijo: veljavna preverjena seja se obnovi, odjavljena pa ostane odjavljena.
4. Zahtevaj obnovitev gesla, odpri povezavo na isti napravi, nastavi novo geslo. Preveri zavrnitev starega in sprejem novega gesla. Stara ali dvakrat uporabljena povezava naj vrne razumljivo obvestilo.
5. Nadaljuj z Googlom. Izberi dodan testni Google račun in se vrni v aplikacijo. Preklic brskalnika ne sme ustvariti seje.
6. Preveri prikaz/skritje gesla, paste/upravitelja gesel, odprto tipkovnico, manjši zaslon in vse teme. Karakter ter lokacijski signal ostaneta v barvi izbrane teme.

Samodejni testi uporabljajo ponarejenega ponudnika samo v `test/support/` ter pravi Supabase SDK s prestreženimi HTTP odgovori. Ne ustvarjajo resničnih uporabnikov in ne pošiljajo e-pošte. Google, pošta, Android povratek iz brskalnika in dejanska seja zahtevajo še živi uporabniški preizkus.
