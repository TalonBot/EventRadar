# Naslednjič: skupni strežniški katalog dogodkov

Prioriteta: **P1 — naslednja naloga**. Zapisano na Tilnovo zahtevo 18. 12. 2026. **Še ni implementirano**; v tej seji ne nameščamo strežniškega delavca ali oddaljenih migracij.

## Želeni rezultat

Ko so dogodki Mariborinfo enkrat pridobljeni, se preverjeni podatki shranijo v naš skupni strežniški katalog. Novi uporabnik naj najprej dobi že shranjene dogodke za prikazano območje, brez čakanja na lasten celoten scraping. V ozadju se nato preverjajo novi dogodki in spremembe ter sproti posodablja skupni katalog.

To izboljša razpoložljivost in hitrost začetnega prikaza: ob začasni nedosegljivosti Mariborinfo še vedno ponudimo zadnji uporaben posnetek z označeno starostjo. To samo po sebi še ni formalno zagotovilo lastnosti A iz CAP; določiti in preizkusiti moramo tudi obnašanje pri nedosegljivosti našega strežnika, omrežnih prekinitvah in zastarelih podatkih.

## Naloge

1. Poveži obstoječi model dogodkov s skupno bazo Supabase. Shrani identiteto vira in dogodka, termin, prizorišče, preverjene koordinate in njihov izvor, območje, čas zadnjega opažanja in posodobitve ter status.
2. Aplikacija naj najprej bere skupni katalog za območje zemljevida in časovni razpon. Lokalni predpomnilnik ostane rezerva ob nedosegljivosti strežnika. Jasno označi starost podatkov.
3. Pripravi varen strežniški vnos že pridobljenega posnetka. Odjemalskim zapisom ne zaupaj neposredno: strežnik preveri izvor, obliko, ID-je, termine, koordinate, omejitve in dovoljenja. Strežniškega ključa ne dodajaj v aplikacijo. Prednostna rešitev je, da naprava sproži deduplicirano strežniško opravilo za registriran vir in nato bere njegov preverjeni rezultat.
4. Zbiranje naj teče tudi brez odprte aplikacije. Dodaj strežniški urnik oziroma vrsto opravil s predpomnilnikom, zaklepom po viru/območju, omejitvami zahtevkov in zamikom po napakah. Več uporabnikov ne sme sprožiti več enakih vzporednih zajemov.
5. Nov posnetek primerjaj z obstoječim: dodaj nove ID-je, posodobi spremenjene termine in podatke, eksplicitne odpovedi označi. Ne briši dogodkov samo zato, ker jih ni na prvih štirih straneh ali ker zajem ni uspel. Beleži popolnost zajema in pokrit časovni interval.
6. Ohranimo enourni zamik prikaza: dogodek se skrije po začetku + 60 minut. Širši časovni razpon ostane kumulativen. Zastareli podatki ne smejo oživiti že poteklega dogodka.
7. Pripravi razširitev po mestih, regijah in državah. Premikanje zemljevida določa območje poizvedbe in prioriteto registriranih virov; ne sproža poljubnega ponovnega scrapinga pri vsakem premiku.

## Merila zaključka

- Naprava A pridobi oziroma sproži zajem; naprava B pokaže isti preverjeni katalog iz strežnika brez lastnega začetnega scrapinga.
- Nov in spremenjen testni dogodek prideta do obeh naprav; ID se ne podvoji.
- Ob izpadu Mariborinfo ostane zadnji uporaben katalog dosegljiv z oznako starosti. Ob izpadu našega API-ja se pokaže lokalni predpomnilnik ali pošteno obvestilo brez lažnih dogodkov.
- Neuspešen ali delen zajem ne izbriše prej znanih dogodkov. Potekli dogodki se skrijejo po istem pravilu +1 h.
- Zajem je preverjeno izveden na strežniku tudi ob zaprti aplikaciji. Preveri interval, sočasnost, RLS in pravice zapisovanja.
- Pred oddaljenimi migracijami pripravi pregledljivo izvedbo in pridobi izrecno odobritev za ta poseg; današnja odobritev velja za objavo trenutne kode na main.

Podrobnejši [načrt območij in osveževanja](dogodki-obmocja-osvezevanje.md) že vsebuje predlog arhitekture. Trenutno so dejansko izvedeni neposredni Flutter zajem, lokalni predpomnilnik in osveževanje med uporabo; skupni strežniški katalog še ni povezan.

## Povezava s skupnim pregledom

Ta dokument ostaja naslednja podatkovna naloga. [Pregled projekta](pregled-projekta.md) vsebuje stanje celotnega main in odvisnosti, [design opomnik](../vault/design-opomnik.md) pa ločeno načrtuje toon hiše. Objava obeh načrtov ne pomeni nameščenega kataloga, strežniškega urnika ali novega izrisa.
