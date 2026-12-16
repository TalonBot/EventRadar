# Podatkovna plast in avtentikacija

Mobilna aplikacija zdaj uporablja Supabase Auth za e-pošto/geslo, potrditev, obnovitev gesla in Google OAuth. [Nastavitev in uporabniški preizkus](../dokumentacija/prijava-supabase.md). Gesla in `auth.users` upravlja Supabase, ne lastna javna tabela v aplikaciji.

V odjemalcu je samo javni publishable ključ. Strežniški ključi in Google Client Secret ne sodijo v Flutter ali repozitorij. Nastavitve najmanjše dolžine gesla, potrditve e-pošte, povratnih URL-jev, SMTP in Google ponudnika je treba uveljaviti v projektu; Flutter validacija ni nadomestilo strežniške zaščite.

Migracij za dogodke še ni. Jan Vid prevzame načrtovane Event, Venue, Category, Source in Favorite ter povezave s preverjenimi Supabase ID. Pred uporabo bo vsaka javna tabela potrebovala izrecne GRANT in pravila RLS; dostop do priljubljenih samo lastniku. Uvoznik bo pisal iz zaupanega strežniškega okolja. Ne uvajaj tabel samo zaradi prijave, ki jo pokriva Supabase Auth.
