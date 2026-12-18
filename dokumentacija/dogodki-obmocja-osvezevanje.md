# Območja dogodkov in samodejno osveževanje

## Kaj je dejansko izvedeno

Trenutna aplikacija uporablja neposredni Mariborinfo odjemalec. Podatki se med uporabo zemljevida preverijo vsako minuto, nov spletni zajem pa se začne, ko poteče **30 minut od preverjanja vira**. Časovnik lahko zato zajem sproži do minuto pozneje. Ročni gumb spoštuje isti predpomnilnik in pokaže termin naslednjega preverjanja. Dogodki se skrijejo ob minutnem pregledu šele po eni uri od začetka, tudi če ni novega spletnega zajema.

Ob vrnitvi aplikacije iz ozadja se takoj preveri starost podatkov. Med neaktivnostjo ne začenjamo novih zajemov; že začet se lahko dokonča. **Ko je aplikacija zaprta, ni stalnega zbiranja na strežniku.** Ta korak ni namestil strežniškega delavca ali spreminjal oddaljene baze.

Ob napaki se samodejni poskusi zamaknejo za 5, 10, 20 in nato 30 minut. Odjemalec dodatno uveljavi omejitev vira: pri HTTP 403 počaka vsaj eno uro, pri številčnem Retry-After pa upošteva zahtevani zamik (najmanj 5 minut, največ 24 ur). Premik kamere ali ročni gumb ne obideta zamika. Stari podatki so uporabni največ 24 ur in so označeni. Veljajo tudi [obstoječe omejitve zajema](mariborinfo-zajem.md): največ štiri strani, ne celoten koledar.

Uspešen nov zajem zamenja lokalni posnetek. Spremenjeni termini in naslovi pridejo v naslednji posnetek, izbor istega ID-ja na kartici se posodobi. ID-ji preprečijo podvojitve med stranmi. Odsotnost dogodka na prvih štirih straneh ni dokaz odpovedi; lokalni prikaz je podmnožica vira, ne avtoritativni arhiv vseh dogodkov.

## Območje izbere zemljevid

Nativni zemljevid po koncu premika pošlje vidne geografske meje. Po 400 ms umiritve jih primerjamo z [registrom pokritosti virov](../app/lib/src/event_area.dart). Zunanje storitve za geokodiranje se pri vsakem premiku ne kličejo. Sam premik ne pomeni novega spletnega zajema: uporabimo že pridobljene podatke, razen če je urnik tega vira že potekel.

Prednost ima **prikazani del zemljevida**, ne GPS v ozadju. GPS ali testna lokacija ga lahko premakneta. Mariborinfo je trenutno vezan na vir za Maribor v Sloveniji. Tehnično območje za izbiro je približen pravokotnik okoli Maribora v razdalji približno 15 km; to ni administrativna meja mesta ali zagotovilo popolne pokritosti. Na širšem pogledu Slovenije se zato pokaže pokrito območje Maribora, ne domnevni dogodki za vso državo.

Če se vidni zemljevid ne prekriva s pokritostjo, se mariborski dogodki odstranijo iz lokalnega izbora, zajem tega vira se ne sproža in pojavi se obvestilo, da vira za to območje še nimamo. Gumb Pokaži Maribor vrne zemljevid na podprto območje. Pri vrnitvi uporabimo obstoječi predpomnilnik in isti urnik. Testi preverijo tudi mednarodno datumsko mejo.

Register ima stabilen ID območja, mesto, kodo države, ime države in območje vira ter omogoča razvrščanje po državah. Dejanski vir je še vedno **samo Mariborinfo za Maribor**. Sam dodatek imena države ne zagotovi podatkov; za novo območje bo treba povezati še njegov API oziroma adapter in ločen urnik. Ta korak ne trdi, da že zna samodejno odkriti vire za poljubno mesto.

## Predlog stalnega zbiranja za več virov

Naslednja arhitektura je **predlog, ni nameščena storitev**:

```mermaid
flowchart LR
  M[Zemljevid: območje in čas] --> Q[API: branje dogodkov za območje]
  Q --> B[(Skupna baza Supabase)]
  M --> D[Združeno povpraševanje po območju]
  D --> R[Register virov: država / mesto / regija]
  R --> J[Vrsta opravil z omejitvami in predpomnilnikom]
  C[Strežniški urnik] --> J
  J --> W[Adapterji API / RSS / scraper]
  W --> V[Normalizacija, lokacije, identitete]
  V --> B
```

Telefon naj hitro bere iz baze. Premikanje kamere oziroma hover nad območjem naj poveča prioriteto njegovega že registriranega vira, ne začne poljubnega iskanja ali scrapinga spletnih strani. Država naj združuje vire mest in regij. Šele viri z dejansko nacionalno pokritostjo dobijo nacionalno opravilo; ne zbiramo slepo celotnega sveta.

Za prvi strežniški pilot predlagamo:

| Vrsta območja | Predlagan interval | Namen |
| --- | --- | --- |
| Aktivno obiskano mesto | 30 minut | Novi dogodki in spremembe v bližnji prihodnosti |
| Druga omogočena mesta | 6 ur | Vnaprej pripravljen katalog tudi brez odprte aplikacije |
| Nacionalni feed, če obstaja | Po omejitvah ponudnika, začetno 6–24 ur | Dopolnitev pokritosti, ne nadomestilo preverjenih lokacij |

Povpraševanja združimo po stabilnem ključu območja, npr. celicah geohash/H3 ali registriranem mestu. Vsako opravilo potrebuje zaklep, interval vira, omejeno število strani, timeout, časovni proračun in zamik po napaki. Natančnih poti posameznih uporabnikov ne potrebujemo za načrtovanje zbiranja; zadošča grobo združeno zanimanje za območje.

V bazi hranimo ID vira in izvorni ID dogodka, ponovitve dogodka, izvorno povezavo, last_update/last_seen, status ter izvor in zanesljivost koordinat. Istega vira ne podvajamo po vsakem mestu, kadar en feed že pokriva več območij. Med viri združujemo le preverjena ujemanja; enak naslov sam po sebi ni dokaz istega dogodka.

Nov zajem dodaja nove zapise in posodablja iste izvorne identitete. Eksplicitno odpoved zabeležimo kot status. Potekle dogodke izločimo iz aktivnih poizvedb in jih lahko kasneje arhiviramo. **Izginulega dogodka ne brišemo zaradi neuspešnega ali delnega zajema.** Za sklepanje o umiku potrebujemo uspešen popoln zajem ustreznega intervala in jasno pravilo izvora. Vsak zagon beleži obseg datumov, popolnost, kazalec paginacije, napake in številčnost.

Za periodični sprožilec je primeren [Supabase Cron](https://supabase.com/docs/guides/cron), ki lahko sproži SQL ali HTTP opravilo. Sam scraper potrebuje ustrezno strežniško izvajalno okolje; dolgega poljubnega crawla ne predstavljamo kot že delujočo Edge Function. Strežniški ključi ostanejo na strežniku. Pred izvajanjem oddaljenih migracij in namestitvijo urnika velja ločena uporabnikova odobritev iz AGENTS.md.

## Preizkus trenutne izvedbe

1. V Mariboru preveri oznako vira, število dogodkov in naslednji termin preverjanja. Ročna osvežitev pred iztekom pokaže pojasnilo o predpomnilniku.
2. S testno lokacijo ali premikom zemljevida odpri Ljubljano. Mariborski dogodki ne smejo biti prikazani kot lokalni; prikazano mora biti obvestilo o nepokritem območju.
3. Vrni se prek Pokaži Maribor. Predpomnilnik se mora vrniti brez novega zajema, če še ni potekel.
4. Minutni pregled in 30-minutno osvežitev preverjajo testi z nadzorovano uro; za ponovitev ni treba čakati pol ure. Testi preverijo tudi ozadje, vrnitev, spremembo izbranega dogodka in HTTP 429.

Zagon ostaja enak kot v [navodilih](zagon-in-gradnja.md). UI-009 in UI-010 je uporabnik 18. 12. 2026 potrdil za trenutno fazo in odobril objavo na main; aktualna osnova pregleda je `4a30fd0`. Skupni strežniški katalog in stalni delavec še nista izvedena.
