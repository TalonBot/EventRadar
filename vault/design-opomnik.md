# Opomnik za design

Posodobljeno 18. 12. 2026 po uporabnikovi zahtevi; usklajeno z izvedbo `main` pri `4a30fd0`. To je trajen seznam oblikovalskega dela v repozitoriju, ne časovno nastavljen opomnik ali že izvedena prenova. [Celoten pregled stanja](../dokumentacija/pregled-projekta.md).

## DESIGN-001 — toon hiše namesto samih volumnov

**Stanje: načrtovano za naslednjo prenovo zemljevida; še ni izvedeno.** Referenca [REF-012](reference/dobre/REF-012-toon-mesto.png); [pregled UI-011](UI-011-toon-mesto.md); [tehnični načrt](../dokumentacija/toon-zemljevid.md).

Cilj: geografsko pravilen zemljevid z različnimi strehami, okni, vrati in silhuetami hiš. Pravi obrisi ter dvorišča ostanejo osnova, manjša knjižnica prilagodljivih modelov/modulov doda risankast izgled. Uporabnikova tema prebarva materiale in ohrani izrazit lokacijski signal.

- [ ] Najprej preveri način izrisa ene hiše na pravi koordinati v Androidu: kamera, merilo, naklon in globina. Pred tem ne izdeluj velike zbirke modelov.
- [ ] Po uspehu pripravi sosesko približno 50–100 stavb. To je obseg preizkusa, ne obljubljena zmogljivost.
- [ ] Skupaj s Tilnom preglej strehe, proporce, prekrivanje in čitljivost oznak; shrani ocenjene posnetke v vault.
- [ ] Nato pripravi približno osem prilagodljivih osnov: manjša/večja hiša, vrstna, mestna, blok, vogalna, L/U in širok nizek objekt. Ne prilagajaj vsega z močnim raztegovanjem enega modela.
- [ ] Uskladi fasado, streho, obrobe in steklo z vsemi temami; modelov ne zakleni na eno barvo.
- [ ] Dodaj stopnje podrobnosti, ponovno uporabo in postopno nalaganje okolice; izmeri pomnilnik ter čas sličice na telefonu.
- [ ] Ohranjen mora biti uporaben obstoječi zemljevid, kadar model še ni pripravljen ali se ne naloži. Ne izriši dveh sovpadajočih streh.

**Merilo zaključka:** Tilen potrdi videz male soseske v aplikaciji, izmerjen je mobilen izris in spodnje obstoječe funkcije še delujejo. Objavljen načrt na main ne pomeni, da so modeli ali novi izris že izdelani.

## DESIGN-002 — dogodki morajo ostati uporabni na novem zemljevidu

**Stanje: regresijski seznam za DESIGN-001.** Izhodišče so uporabnikovo potrjeni UI-008, UI-009 in UI-010; ne vračaj stare postavitve iz načrta pred dogodki.

- [ ] Dogodkovne oznake se dotikajo pravilne lokacije, so čitljive med hišami in odprejo pravilen dogodek.
- [ ] Spodnja kartica ohrani podatke dogodka oziroma kumulativni časovni razpon; ostaneta seznam in izvorna povezava.
- [ ] Časovni filter še uporablja Europe/Ljubljana in prag začetek + 60 minut; grafična prenova ne spreminja časa vira.
- [ ] Kamera še pošilja vidno območje za izbor vira; nepokrito območje je jasno označeno in ne pokaže lažnih lokalnih dogodkov.
- [ ] Testna lokacija je vidno označena. V glavi ostaneta logotip in lokacija, brez odstranjenih sloganov.
- [ ] Lokacijska pika in karakter sledita močnejši barvi teme; gumbi, obrazci in kartice ostanejo usklajeni.

## DESIGN-003 — odprte pripombe o strehah

**Stanje: zgodovinske vizualne pripombe še preveriti ob novi izvedbi.** [UI-004](UI-004-palete-in-stavbe.md), [UI-005](UI-005-enoten-izris-in-signal.md).

- [ ] Ponovi pregled problematične stavbe pri vrtenju/povečavi: brez barvnih trikotnikov ali utripanja.
- [ ] Deli iste fizične stavbe imajo dosleden material, sosednje hiše pa ostanejo ločene. Manjkajoč skupni obris označi kot omejitev podatkov.

Prejšnja objava funkcionalne osnove na main ne dokazuje odprave vsake posamezne vizualne pripombe. Zapri jo po konkretnem pregledu, ne samo po uspešnih testih.

## Vrstni red pri naslednji seji

Najprej preberi [pregled projekta](../dokumentacija/pregled-projekta.md) in aktualna navodila AGENTS.md. Za podatkovni razvoj ostaja naslednja naloga skupni katalog; za oblikovalsko sejo začni z DESIGN-001, prvo hišo. Vsak izvedbeni cilj dobi novo vejo iz posodobljenega main. Združitev tega opomnika je uporabnik dovolil; izvedbo nove grafike mora še preizkusiti.
