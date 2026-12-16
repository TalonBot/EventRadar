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

## Še odprto

- Natančna tipografija, razmiki in končna podoba izvedenih komponent še potrebujejo uporabniški pregled.
- Neposreden laso čez živo aplikacijo bi zahteval dodatno razvojno orodje; za začetek uporabljava označevanje posnetkov.
