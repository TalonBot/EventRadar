# EventRadar vault — izgled aplikacije

Samostojen Markdown vault v repozitoriju EventRadar, ločen od Obsidiana za Roblox. Bereva ga v urejevalniku ali na GitHubu; dodatna aplikacija ni potrebna. Namen je ohraniti uporabnikove pripombe in preverjene odločitve o izgledu.

## Kazalo

- [Opomnik za design](design-opomnik.md)
- [Pregled celotnega projekta](../dokumentacija/pregled-projekta.md)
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

## Trenutni pregled — usklajeno 18. 12. 2026

| Pregled | Aktualno stanje |
| --- | --- |
| [UI-004: palete in stavbe](UI-004-palete-in-stavbe.md) | Zgodovinske pripombe; pregled posameznih streh vključen v DESIGN-003. [Palete](palete/README.md) ostanejo izhodišče. |
| [UI-005: enoten izris in signal](UI-005-enoten-izris-in-signal.md) | Funkcionalna osnova je na main; konkretne vizualne pripombe še preverimo ob prenovi. |
| [UI-006: prava prijava](UI-006-prava-prijava.md) | Google potrjen v živo; e-poštni tok in obnova še potrebujeta ločen preizkus. |
| [UI-007: sintetični dogodki](UI-007-sinteticni-dogodki.md) | Zgodovinski razvojni predogled; današnji prikaz temelji tudi na UI-008–010. |
| [UI-008: Mariborinfo in čas](UI-008-maribor-cas-in-lokacija.md) | Potrjeno za trenutno fazo, na main. Dovoljenje za redno zbiranje/javno objavo vira ostaja odprto. |
| [UI-009: območja in osveževanje](UI-009-obmocja-in-osvezevanje.md) | Potrjeno za trenutno fazo, na main; stalnega strežniškega delavca še ni. |
| [UI-010: zamik in glava](UI-010-zamik-in-glava.md) | Potrjeno za trenutno fazo, na main; začetek + 60 minut in poenostavljena glava. |
| [UI-011: toon mesto](UI-011-toon-mesto.md) | Načrt in [design opomnik](design-opomnik.md) pripravljena za main; še brez novih modelov ali novega izrisa. |

Ta tabela povzema najnovejše stanje. Posamezni pregledi ohranjajo tudi starejše zapise pred uporabnikovo potrditvijo. UI-011 je preneseni toon načrt; UI-007 ostaja namenjen dogodkom, zato se oznaki ne prekrivata.
