# Pravila sodelovanja za EventRadar

- Delaj na vsebinskih vejah s predpono `codex/`; ne spreminjaj neposredno `main`.
- Trenutna pripravljalna veja: `codex/eventradar-okolje-vault`.
- Vsak commit naj ima jedrnat slovenski opis: `add: dodano ...`, `fix: popravljeno ...`, `docs: opisano ...`, `chore: pripravljeno ...` ali `refactor: poenostavljeno ...`. Ob commitu uporabniku sporoči oznako in opis.
- Spremembe združimo šele, ko funkcionalnost deluje, ustrezna preverjanja uspejo in Tilen potrdi uporabniški preizkus. Vizualni pregled asistenta ne nadomesti njegove potrditve. Ne združuj samodejno.
- Pri zahtevnih popravkih pripravi ponovljiv scenarij, zaženi vidni predogled, ko je izvedljivo, in povej, kaj naj Tilen preveri. Brez njegove potrditve stanje ostane »čaka na uporabniški preizkus«.
- Oblikovalski spomin vodi v `vault/`: kaj deluje, kaj ne deluje, razlog, zaslon, dokaz in stanje. Pred spremembami izgleda preberi kazalo in relevantne zapise; po pregledu jih posodobi.
- EventRadar vault je samostojen del tega repozitorija. Ne uporabljaj ali spreminjaj Obsidian vaulta za Roblox in ne prenašaj njegovih zapisov sem.
- Obkrožene posnetke in pripombe uporabnika obravnavaj kot konkretne naloge. Loči predlog od potrjene oblikovalske odločitve.
- Za razvoj je predviden Flutter v `app/`. Trenutno vsebuje samo načrt, zato ne poročaj, da aplikacija že deluje, in ne dodajaj funkcionalnosti brez dogovorjenega obsega.
- Izvajaj obstoječa preverjanja z `python scripts/check_project.py`; z uvedbo izvedbene kode dodaj smiselna preverjanja za dejanski obseg spremembe.
- V repozitorij ne dodajaj poverilnic, lokalnih SDK-jev, emulatorjev ali namestitvenih datotek.
