# UI-002 — stiliziran 3D svet in barvne teme

- Datum: 16. 12. 2026
- Veja: `codex/eventradar-3d-zemljevid`
- Stanje: **čaka na Tilnov pregled**. Osnova UI-001 je po njegovem izrecnem naročilu že združena in objavljena na `main`; ta nova sprememba ostaja na svoji veji.
- Smer: [REF-005–008](reference/README.md), prostor resničnega sveta, risankasti volumni in več različnih barv stavb; skupna prilagodljiva tema aplikacije.

## Izvedba

- Nativni MapLibre GL za Android z globalnim vektorskim virom OpenFreeMap/OpenMapTiles in podatki OpenStreetMap. Isti slog se uporabi na vidnih območjih sveta, brez vnaprejšnjega prenosa celotnega planeta in brez fiksne izdaje podatkov.
- Dejanski obrisi stavb, izrisane višine, tri vizualne višinske skupine, šest barvnih skupin, strešni volumni, sence ter slog cest, parkov in vode. Manjkajoča višina je prikazana z oceno 9 m; minimalna prikazana višina je 4 m. To niso podrobni modeli ali fotogrametrija.
- Poševna kamera, vrtenje in naklon z gestami, povečava, 2D/3D ter sever. Ročno premikanje kamere ustavi sledenje; lokacijski gumb ga ponovno vključi.
- Lokacijska pika se ob dovoljenju osvežuje med uporabo pri premiku vsaj 5 m. Posodobitve se ustavijo v ozadju. Barva identitete je neodvisna od teme.
- Štiri teme iz skupnih semantičnih žetonov: Vijolična, Ocean, Rožnata, Sončni zahod. Izbirnik deluje pred prijavo in na zemljevidu. Tema spremeni vmesnik in svet ter se shrani za naslednji zagon.

## Posnetki — začasna pozitivna ocena agenta

- [Vijoličen 3D svet](reference/dobre/UI-002-3d-violet.png): začetna tema, obnovljena po ponovnem zagonu končnega APK-ja.
- [3D svet v temi Ocean](reference/dobre/UI-002-3d-ocean.png): vidna globina stavb, strehe, več barv in modra lokacijska pika.
- [2D pogled istega območja](reference/dobre/UI-002-2d-ocean.png): delujoč preklop kamere brez menjave podatkovnega vira.
- [Izbirnik teme](reference/dobre/UI-003-izbirnik-teme.png): dostopne štiri barvne možnosti, ločena identiteta karakterja.

Ocena izvedenega izgleda je še agentova, ne Tilnova končna potrditev.

## Preverjanje

- `flutter analyze` brez težav; 16 testov uspešnih; Android debug APK zgrajen in nameščen.
- Testi vključujejo prejšnji tok profilov ter globalni vektorski slog, veljavne vire plasti, 3D geometrijo, več barv, odsotnost lažne pike, obnovo teme, ohranitev vpisanega imena ob menjavi teme, neodvisnost identitete, preklop kamere in posodabljanje lokacije.
- V vidnem Android emulatorju pregledani 3D izris dejanske Ljubljane, Ocean/Vijolična, prebarvanje sveta in odprtega izbirnika, nespremenjena modra pika ter preklop 2D/3D.
- Po končni namestitvi se je vijolična tema pravilno obnovila; aplikacija ostaja odprta v 3D pogledu za Tilnov pregled.
- Native preizkus premika: GPS emulatorja prestavljen iz (46.0569, 14.5058) na (46.0572, 14.5063); pika in kamera sta se samodejno premaknili. Nato je vrnjen začetni testni položaj. To je simulacija, ne lokacija uporabnika.
- Povezave do zaslug podatkovnih ponudnikov so vidne. Podrobnost geometrije in višine se med kraji razlikujejo; zemljevid potrebuje internet. Za prvo nalaganje sta dodana časovna omejitev in ponovni poskus.

## Tilnov pregled

1. Preveri občutek velikosti stavb in bližine kamere; preizkusi povečavo, premikanje in sever.
2. Preklopi 3D/2D in izberi barvno temo. Preveri, ali se barve in kontrast ujemajo z želenim futurističnim glasbenim občutkom.
3. Primerjaj osnovo z referencami in označi, kje želiš več detajlov, drugačne barve ali bolj risankasto obliko.
4. Preveri lokacijo ter ohranitev teme po ponovnem zagonu. Ta veja se brez nove potrditve ne združi v `main`.

Tilnova končna ocena: še ni podana.
