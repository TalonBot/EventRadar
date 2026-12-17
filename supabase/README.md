# Podatkovna plast in avtentikacija

Mobilna aplikacija zdaj uporablja Supabase Auth za e-pošto/geslo, potrditev, obnovitev gesla in Google OAuth. [Nastavitev in uporabniški preizkus](../dokumentacija/prijava-supabase.md). Gesla in `auth.users` upravlja Supabase, ne lastna javna tabela v aplikaciji.

V odjemalcu je samo javni publishable ključ. Strežniški ključi in Google Client Secret ne sodijo v Flutter ali repozitorij. Nastavitve najmanjše dolžine gesla, potrditve e-pošte, povratnih URL-jev, SMTP in Google ponudnika je treba uveljaviti v projektu; Flutter validacija ni nadomestilo strežniške zaščite.

Za dogodke je pripravljena [migracija kataloga](migrations/202612170001_event_catalog.sql). Ustvari vire, kategorije, prizorišča in dogodke. Par `source_id, external_id` je enoličen. Koordinate so na prizorišču skupaj z izvorom. Objavljene dogodke bere pogled `published_events` s pravicami klicatelja, javni vlogi pa imata samo bralni dostop. Vloga `service_role` lahko zapisuje, funkcija `import_local_events` pa sprejema samo neobjavljene sintetične zapise.

Migracijo in [SQL preverjanje](tests/event_catalog.sql) zaženi v lokalni Supabase zbirki. Preverjanje je transakcijsko in se konča z razveljavitvijo vnesenih testnih podatkov. Oddaljena migracija ter omogočanje branja kataloga v aplikaciji zahtevata ločeno potrditev.
