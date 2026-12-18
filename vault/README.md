# EventRadar vault — izgled aplikacije

Samostojen Markdown vault v repozitoriju EventRadar, ločen od Obsidiana za Roblox. Bereva ga v urejevalniku ali na GitHubu; dodatna aplikacija ni potrebna. Namen je ohraniti uporabnikove pripombe in preverjene odločitve o izgledu.

## Kazalo

- [Slikovne reference: dobre in slabe ideje](reference/README.md)
- [Kaj deluje](dobro.md)
- [Kaj ne deluje](slabo.md)
- [Odločitve in odprta vprašanja](odlocitve.md)
- [Vrsta vizualnih pregledov](pregledi.md)
- [Predloga posameznega pregleda](predloga-pregleda.md)
- [Zagon in označevanje popravkov](../dokumentacija/lokalno-preizkusanje.md)
- [Obstoječi koncept](../dokumentacija/mockupi/koncept.png)

## Način dela

1. Pred spremembo prebereva relevantne zapise in obstoječi koncept.
2. Za spremembo ustvariva zapis iz predloge: zaslon, problem, pričakovani rezultat in scenarij.
3. Priloživa posnetek pred in po spremembi ter oznako commita. Slike shranjujeva v `vault/posnetki/`; začasne lokalne zajeme lahko hraniva v prezrti `.local-review/`.
4. Asistent opravi tehnično preverjanje. Tilen spremembo vidi in preizkusi v aplikaciji.
5. Šele po uporabnikovi potrditvi označiva pregled kot potrjen in ugotovitev dodava med dobro/slabo. Predlogi do takrat ostanejo predlogi.

Stanja: **predlog → v delu → čaka na uporabniški preizkus → potrjeno / zavrnjeno**. Uspešen tehnični test sam po sebi ni vizualna potrditev.

## Trenutni pregled

[UI-004: enotne stavbe in palete](UI-004-palete-in-stavbe.md) — čaka na Tilna. [Kolaz štirih palet](palete/README.md).

[UI-005: enoten izris in izrazit signal teme](UI-005-enoten-izris-in-signal.md) — aktualni pregled po novih pripombah.

[UI-006: prava prijava](UI-006-prava-prijava.md) — aktualni cilj avtentikacije in pregled novega zaslona.

[UI-007: sintetični dogodki na 3D zemljevidu](UI-007-sinteticni-dogodki.md) — čaka na uporabniški preizkus.

[UI-008: resnični dogodki Mariborinfo, kumulativni čas in testna lokacija](UI-008-maribor-cas-in-lokacija.md) — potrjeno za trenutno fazo in objavljeno na main.

- [Območja in samodejno osveževanje](UI-009-obmocja-in-osvezevanje.md) — novi pregled po objavi UI-008 na main.

- [UI-010: enourni zamik in poenostavljena glava](UI-010-zamik-in-glava.md) — čaka na uporabniški preizkus.
