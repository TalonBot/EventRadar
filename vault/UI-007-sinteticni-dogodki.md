# UI-007 — sintetični dogodki na 3D zemljevidu

Stanje: **čaka na uporabniški preizkus**. Veja `codex/mariborinfo-event-import`.

Razvojni predogled uporablja obstoječi zemljevid in semantične barve tem. Votli krogi za dogodke se ločijo od polne oznake trenutne lokacije. Sintetični dogodek brez koordinat je dostopen s seznama. Podrobnosti prikažejo datum in razpoložljive podatke prizorišča.

Na Android emulatorju sem na nativnem 3D zemljevidu potrdil dve oznaki in odprl podrobnosti z dotikom oznake. Preveril sem tudi, da je dogodek brez koordinat na seznamu in da se njegove podrobnosti odprejo. [Tehnični posnetek predogleda](reference/dobre/UI-007-P1-podrobnosti-testnega-dogodka.png).

## Scenarij za Tilna

1. Zaženi [lokalni predogled](../app/README.md) in počakaj, da se odpre Maribor.
2. Tapni eno od dveh oznak, preveri naslov in zapri podrobnosti. Zamenjaj temo in preveri barvo oznak ter ohranitev položaja kamere.
3. Odpri **Dogodki**, izberi **Maribor** in odpri **Testna delavnica**. Prikaže naj se na seznamu, na zemljevidu pa zanjo ni oznake.
