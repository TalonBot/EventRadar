# UI-011 — načrt toon mesta

Stanje: **načrt odobren za zapis na main; nova grafika še ni izvedena**. Usklajeno 18. 12. 2026 z osnovo `main` pri `4a30fd0` na veji `codex/pregled-projekta-in-design`.

Toon načrt je nastal 16. 12. na stari veji pri `0919a86`. V njej je uporabljal oznako UI-007; ta je na novejšem main že dodeljena sintetičnim dogodkom. Zato ima toon načrt zdaj UI-011, brez spreminjanja zgodovine dogodkov ali izgube referenc.

Uporabnik želi prave geografske stavbe z zanimivejšimi risankastimi modeli po [REF-012](reference/dobre/REF-012-toon-mesto.png). Njegov opis kolegove izvedbe ni preverjena tehnična dokumentacija. Predlog: pravi obrisi + parametrične fasade/strehe + majhna knjižnica osnov. Najprej ena hiša v Androidu, nato 50–100 stavb in meritve, šele nato razširitev knjižnice. Izris modelov v sedanjem paketu še zahteva tehnični dokaz.

Nova osnova vključuje tudi dogodke, časovni drsnik, spodnjo kartico, vidno območje vira in osveževanje. Grafika mora vse to ohraniti; ne prenašamo stare kode iz veje pred dogodki. [Opomnik z merili zaključka](design-opomnik.md), [podroben načrt](../dokumentacija/toon-zemljevid.md), [skupni pregled projekta](../dokumentacija/pregled-projekta.md).

Tilen je naročil, naj se načrt shrani kot opomnik za design, uskladi z najnovejšim main in objavi na main, ko bo pripravljen. Ta odobritev zajema dokumentacijo; ne pomeni vizualne potrditve bodočega izrisa ali odobritve oddaljenih migracij. V tem koraku ni novih modelov, sprememb aplikacije ali razloga za nov Android predogled.
