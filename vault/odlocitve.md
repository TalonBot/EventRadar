# Oblikovalske odločitve

## Potrjen način sodelovanja — 16. 12. 2026

- Vault za EventRadar je ločen od Roblox Obsidiana in se osredotoča na izgled aplikacije.
- Pri zahtevnih spremembah Tilen aplikacijo vidi, preizkusi in opiše potrebne popravke.
- Funkcionalnost združimo šele, ko deluje; uporabniški pregled je del zaključka.
- Za povratne informacije uporabiva označen posnetek zaslona: prostoročen obris, puščica, številka ali besedilo.

## Prva faza — interaktivni vizualni prototip

Dogovorjeno 16. 12. 2026:

- Najprej pripraviva design in postavitev zaslonov. Tilen še pošlje materiale in podrobne zahteve; do takrat ne določava končnega izgleda.
- Prototip mora omogočati drsenje po vsebini ter klikanje in prehajanje med dogovorjenimi zasloni.
- Uporabljava prikazne podatke. Prijava, baza, dejansko iskanje, shranjevanje in druge poslovne funkcionalnosti niso del te faze.
- Figma je orodje za oblikovanje in pripombe; cilj izvedbe je vizualni Flutter prototip, ki ga Tilen preizkusi v Android emulatorju.
- Končni obseg zaslonov in povezav določiva po prejemu materialov.

## Začetni zasloni in vizualna smer — 16. 12. 2026

- Vse štiri [nove reference](reference/README.md) so uporabnikove potrjene dobre ideje in imajo prednost pred prvotnim mockupom.
- Prvi obisk odpre prijavo. Nov profil zahteva samo uporabniško ime in izbiro enega od dveh stickmanov: moder ali rožnat.
- Po ustvarjanju profila oziroma lokalni prijavi se odpre temen zemljevid. Lokacijska pika prevzame izbrano barvo. Prijavljen profil ob ponovnem zagonu preskoči prijavo.
- Prijava je lokalna simulacija za pregled zaslonov, ne prava avtentikacija; brez gesla in Supabase.
- Zemljevid podpira premikanje in povečavo; dostop do lokacije zahteva dovoljenje naprave. Zavrnitev ne sme blokirati ogleda zemljevida ali prikazati izmišljene lokacije kot dejanske.
- Dogodkov, iskanja, poti in filtrov v tem koraku ne dodajava.
- Vsako novo sliko sproti arhivirava in oceniva med dobre/slabe reference; oceno agenta jasno ločiva od uporabnikove potrditve.

## 3D zemljevid — naslednji cilj

- Uporabnik je izrecno naročil združitev obstoječe osnove v `main` in novo vejo za zemljevid. Osnova je združena do `8ddada6`; nadaljujemo na `codex/eventradar-3d-zemljevid`.
- [REF-005–008](reference/README.md) opredeljujejo poševni 3D pogled in risankaste soseske, posebej neonsko nočno vzdušje REF-007.
- Transformacija temelji na globalnem vektorskem viru in skupnem slogu, ne na eni ilustraciji ali vnaprej modeliranem mestu. Prostorska pokritost in natančnost višin sta odvisni od podatkov.
- Prva osnova: resnični obrisi stavb, izris v višino, stilizirane barve stavb, cest, parkov in vode, premikanje, povečava, vrtenje ter preklop 2D/3D. Lokacijska barva ostane odvisna od karakterja.
- Nova 3D izvedba še potrebuje Tilnov pregled in ni dovoljena za samodejno združitev.

## Prilagodljive teme in stavbe

- Uporabnik želi več tipov/barv stavb ter možnost spremembe celotne barvne teme aplikacije.
- Prva izvedba uporablja tri vizualne višinske razrede, šest skupin barv fasad in ločene strehe. Vir ne daje zanesljive namembnosti stavb, zato razredov ne predstavljava kot dejansko stanovanjsko/poslovno rabo.
- Skupni semantični žetoni določajo barve zaslonov, površin, gumbov in 3D sveta. Za začetek so na voljo Vijolična, Ocean, Rožnata in Sončni zahod.
- Tema se shrani na napravi in je dostopna tudi pred prijavo. Karakter in lokacijska pika ohranita izbrano modro ali rožnato barvo.
- Podrobne fasade, oblikovani modeli streh, drevesa in vozila so možne nadaljnje izboljšave, ne del prve osnove.

## Še odprto

- Natančna tipografija, razmiki in končna podoba izvedenih komponent še potrebujejo uporabniški pregled.
- Neposreden laso čez živo aplikacijo bi zahteval dodatno razvojno orodje; za začetek uporabljava označevanje posnetkov.

## Palete in celotna stavba — UI-004

- Tilen zahteva Glass Purple, Sunset, Vice City in preprosto Monochrome paleto. Vsaka nova paleta vsebuje osem umirjenih materialov stavb, strehe so temnejši odtenki iste barve.
- Barvna enota je celotna stavba, ne posamezen podatkovni del. Deli pod skupnim obrisom delijo ključ; sosednjih hiš ne združujemo zaradi dotika. Ob manjkajočem obrisu ostane omejitev podatkov.
- Tilen je ponudil ročno preverjanje streh in s tipko Escape ustavil računalniško upravljanje emulatorja. Nadaljnji vizualni pregled opravi sam; agent v tem koraku ne upravlja emulatorja prek računalniškega vmesnika.
- [UI-004](UI-004-palete-in-stavbe.md) in [barvni kolaz](palete/README.md) čakata na potrditev; brez združitve v main.

## Sprememba barve karakterja in izrisa — UI-005

Nova uporabnikova zahteva nadomesti prejšnje pravilo o ločeni modri/rožnati identiteti. Izbire dveh barv ni več; karakter in večja lokacijska pika uporabljata izrazit `signal` trenutne teme. Obstoječi profili se ohranijo, njihov stari `tone` ne določa prikaza. Monochrome ima svetel nevtralen signal.

Preostali trikotniki na posnetku pomenijo, da UI-004 še ni rešen. Kot nov popravek uporabimo eno neprosojno 3D plast za vse višine in odstranimo samostojne strešne pokrove. To je tehnično utemeljen poskus odprave prekrivanja med plastmi, ne že vizualno potrjen vzrok in rezultat. [UI-005](UI-005-enoten-izris-in-signal.md).

## Prava avtentikacija — UI-006

Uporabnik je izrecno odobril naslednji cilj: dober prijavni zaslon, varna gesla in Google. Supabase je že predviden v zasnovi, uporabnik je med delom ustvaril projekt. Nova veja izhaja iz nezdružene 3D veje. Stara lokalna prijava ne šteje kot račun. Tema je lokalna nastavitev, identiteta pa preverjen Supabase ID. Dogodkov še ne dodajamo. Nastavitve ponudnikov in živ tok niso potrjeni samo z avtomatiziranimi testi. [UI-006](UI-006-prava-prijava.md).

Tilen je v UI-006 potrdil uspešno Google prijavo v emulatorju in odprtje zemljevida. E-poštni tok in obnova gesla ostajata ločen, še nepotrjen preizkus.

## Odobritev trenutne aplikacije za main

Po uspešnem živem Google preizkusu je Tilen izrecno naročil združitev: »to lahko tudi das na main saj deluje login in imamo funkcijonalno aplikacijo«. Odobritev zajema trenutno vejo prijave in njeno predhodno 3D osnovo. Za naslednjo funkcionalnost ustvarimo novo vejo iz posodobljenega main. Odprti e-poštni in posamezni vizualni preizkusi ostanejo označeni kot odprti, ne samodejno potrjeni.

## UI-008 — naloga 18. 12. 2026

Uporabnik zahteva resnične dogodke Mariborinfo. Spodnja kartica opusti osebne podatke in velik gumb lokacije; kaže kumulativni interval od zdaj do izbranega dne in podatke kliknjenega dogodka. Klik praznega zemljevida zapre izbor. Testna lokacija je jasno označena in ločena od GPS; to je potrjena zahteva, izvedba [UI-008](UI-008-maribor-cas-in-lokacija.md) je potrjena za trenutno fazo.

## UI-010 — zamudniki in glava

Potrjena zahteva: dogodek ostane viden 60 minut po začetku; dejanskega konca ne ugibamo. Pod logotipom ostane oznaka lokacije, oba slogana odstranimo. [Izvedba UI-010](UI-010-zamik-in-glava.md) čaka na pregled.

## Uskladitev design opomnika z main — 18. 12. 2026

Tilen je naročil, naj toon načrt shranimo kot opomnik za design, ga uskladimo z najnovejšo izvedbo in pripravljen pregled objavimo na main. Osnova je `4a30fd0`, ki že vključuje UI-008–010. Prenesemo samo načrt in REF-012 iz stare veje; ne vračamo stare kode ali starih AGENTS.md pravil. Toon pregled dobi UI-011, ker UI-007 že pripada dogodkom.

[Design opomnik](design-opomnik.md) vodi hiše, modele in vizualne regresije. [Pregled projekta](../dokumentacija/pregled-projekta.md) združi izvedeno, podatkovne naloge, design, preverjanja in omejitve. Naslednja podatkovna naloga ostaja skupni strežniški katalog. Odobritev te dokumentacije ne pomeni izvedene grafike, dovoljenja vira ali odobritve oddaljenih migracij.
