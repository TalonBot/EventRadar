# Pravila sodelovanja za EventRadar

- Delaj na vsebinskih vejah s predpono `codex/`; ne spreminjaj neposredno `main`.
- Trenutna razvojna veja: `codex/eventradar-vizualni-prototip`.
- Vsak commit naj ima jedrnat slovenski opis: `add: dodano ...`, `fix: popravljeno ...`, `docs: opisano ...`, `chore: pripravljeno ...` ali `refactor: poenostavljeno ...`. Ob commitu uporabniku sporoči oznako in opis.
- Spremembe združimo šele, ko funkcionalnost deluje, ustrezna preverjanja uspejo in Tilen potrdi uporabniški preizkus. Vizualni pregled asistenta ne nadomesti njegove potrditve. Ne združuj samodejno.
- Pri zahtevnih popravkih pripravi ponovljiv scenarij, zaženi vidni predogled, ko je izvedljivo, in povej, kaj naj Tilen preveri. Brez njegove potrditve stanje ostane »čaka na uporabniški preizkus«.
- Med razvojem aplikacijo čim prej zaženi v vidnem Android emulatorju in jo po spremembah sproti osvežuj. Ne čakaj na končni pregled: Tilen želi sproti komentirati, kaj je v redu in kaj je treba popraviti.
- Oblikovalski spomin vodi v `vault/`: kaj deluje, kaj ne deluje, razlog, zaslon, dokaz in stanje. Pred spremembami izgleda preberi kazalo in relevantne zapise; po pregledu jih posodobi.
- Ob vsakem delu z agentom preveri nove slikovne priloge. Pred uporabo vsako sliko arhiviraj in razvrsti v `vault/reference/dobre/` ali `vault/reference/slabe/`, z ID-jem ter zapisom v `vault/reference/README.md`: izvor, razlog, uporabniška ocena oziroma začasna presoja agenta in elementi za uporabo ali izogibanje. Uporabnikova razvrstitev ima prednost. Brez izrecne ocene svojo presojo označi kot predlog, ki še čaka na potrditev. Ne pusti novih referenc samo v začasni mapi.
- Enako ovrednoti pomembne posnetke izvedbe: ohrani jih v vaultu kot dober ali slab primer z razlogom in povezavo na pregled. Uspešen tehnični posnetek ni uporabnikova potrditev. Ne označi celotne reference za slabo, če uporabnik zavrača le posamezen element.
- EventRadar vault je samostojen del tega repozitorija. Ne uporabljaj ali spreminjaj Obsidian vaulta za Roblox in ne prenašaj njegovih zapisov sem.
- Obkrožene posnetke in pripombe uporabnika obravnavaj kot konkretne naloge. Loči predlog od potrjene oblikovalske odločitve.
- Aplikacijo razvijaj v Flutterju v `app/`. Prva faza: lokalna prototipna prijava, uporabniško ime, izbira modrega/rožnatega stickmana in temen zemljevid z barvno lokacijsko piko. Brez dogodkov, strežniške prijave in drugih poslovnih funkcionalnosti. Ne razširjaj dogovorjenega obsega.
- Izvajaj obstoječa preverjanja z `python scripts/check_project.py`; z uvedbo izvedbene kode dodaj smiselna preverjanja za dejanski obseg spremembe.
- V repozitorij ne dodajaj poverilnic, lokalnih SDK-jev, emulatorjev ali namestitvenih datotek.
