# UI-009 — območja virov in samodejno osveževanje

Stanje: **potrjeno za trenutno fazo**. Tilen je 18. 12. 2026 izrecno odobril objavo vseh dosedanjih sprememb na main. Veja `codex/dogodki-obmocja-osvezevanje`, iz objavljenega main pri `6219c4f` na uporabnikovo zahtevo.

Tilen je potrdil UI-008 kot dovolj dober za trenutno fazo in izrecno zahteval njegovo objavo. Nato želi spremljanje novih dogodkov, posodabljanje starih ter dolgoročno zbiranje glede na mesto/državo in raziskovano območje zemljevida.

## Izvedena odločitev

Ohranimo spodnjo kartico in časovni drsnik. Dodana je oznaka dejanskega pokritega vira (Maribor, Slovenija), čas naslednjega preverjanja in jasno obvestilo pri nepokritem območju s povratkom na Maribor. Kamero obravnavamo kot področje zanimanja, GPS pa kot pripomoček za premik kamere. Za neznano mesto ali državo ne izmišljamo podatkov ali pokritosti.

Minutni pregled skrije dogodke po eni uri od začetka; zajem se med uporabo izvede po 30 minutah starosti vira. Premikanje kamere ne sproži novega zajema pred tem rokom. Ozadje ne začenja novih zajemov, vrnitev preveri starost. Napake imajo stopnjevan zamik in omejitev vira.

[Izvedba, omejitve in predlog strežnika](../dokumentacija/dogodki-obmocja-osvezevanje.md). Strežniški urnik pri zaprti aplikaciji, samodejno odkrivanje novih portalov in nacionalni viri še niso nameščeni. Oddaljena baza ni spremenjena.

## Scenarij za Tilna

1. Odpri Maribor, preveri oznako vira ter čas naslednjega preverjanja. Klikni osvežitev pred rokom: pokaže naj pojasnilo, ne novega zajema.
2. Premakni zemljevid ali izberi testno Ljubljano. Kartica naj jasno pove, da ni povezanega vira; mariborski dogodki ne smejo biti podani kot lokalni.
3. Pritisni Pokaži Maribor, preveri vrnitev dogodkov iz predpomnilnika in isti izbrani razpon dni.
4. Preveri še širši pogled Slovenije: pokritost ostane označena samo za Maribor. Lokacijske simulacije ostanejo jasno označene.

Samodejni testi nadzorujejo čas, ustavitev v ozadju, obnovo ob vrnitvi, posodobitev izbranega ID-ja, geografske meje in omejitev HTTP 429. Tehnični pregled ni Tilnova potrditev novega obnašanja.

## Tehnični pregled Androida

[Posnetek pokritega vira in urnika](reference/dobre/UI-009-P1-osvezevanje.png). V emulatorju sta bila preverjena testna Ljubljana (obvestilo o manjkajočem viru, brez mariborskih oznak) in povratek prek Pokaži Maribor (62 dogodkov iz istega predpomnilnika; čas preverjanja je ostal 01.03). Ne trdimo, da v Ljubljani ni dogodkov: končna oznaka števca pri nepokritem območju je Ni vira.

[Končni posnetek nepokrite Ljubljane v Monochrome](reference/dobre/UI-009-P2-nepokrito-obmocje.png) potrdi oznako Ni vira. Vseh 50 testov in debug APK sta uspela; UI-009 še ni uporabniško potrjen.

## Zaključek seje

Uporabnik je potrdil trenutno izvedbo kot dobro in zahteval objavo na main. Naslednja ločena naloga je [skupni strežniški katalog](../dokumentacija/naslednjic-skupni-katalog.md); še ni izvedena. Prejšnje navedbe o odprtem preizkusu zgoraj so zgodovinski zapis pred to potrditvijo.
