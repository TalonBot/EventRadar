# UI-004 — palete in enotne stavbe

Stanje: **čaka na uporabniški preizkus**. Veja: `codex/eventradar-3d-zemljevid`; brez združitve v main.

## Problem in dokazi

Tilen je opazil prekrivanje barv ter barvno razdrobljene dele iste stavbe. [Prvi posnetek](reference/slabe/UI-004-N1-prekrivanje-barv.png), [drugi izrez](reference/slabe/UI-004-N2-prekrivanje-barv.png), [razdrobljena stavba](reference/slabe/UI-004-N3-razdrobljena-stavba.png). Slabost zadeva izvedbo, ne prvotnih referenc.

## Izvedeni popravek

- Stene končamo 1 m pod vrhom strehe; pokrov začnemo 0,15 m nad stenami. Majhen determinističen zamik pod 0,25 m zmanjšuje sovpadanje enako visokih površin. Enote so metri.
- Barve niso odvisne od izrisa ali vsakokratnega naključja. Stabilen ključ stavbe določa material; barva strehe je temnejši odtenek iste fasade.
- Skupni obris združi vse vsebovane dele stavbe. Zgolj stik sosedov ni razlog za združitev. Notranja dvorišča izključujejo samostojne stavbe v njih, rob dvorišča pa še pripada stavbi. Podvojeni deli med ploščicami ohranijo identiteto.
- Geometrijsko združevanje teče v izolatu; posodobitve nativnega stanja pošiljamo le za spremenjene skupne ključe. Povezave se med premikanjem začasno ohranijo v omejenem pomnilniku seje.
- Omejitev: po prvem nalaganju se deli združijo, ko so podatki na voljo. Kjer vir nima skupnega obrisa, deli ohranijo posamezne ključe; to ni zagotovljena semantična identifikacija vseh stavb sveta. Preostala prekrivanja potrebujejo uporabniški posnetek konkretne stavbe.
- Dodane palete Glass Purple, Sunset, Vice City in Monochrome imajo osem materialov. Ocean in Rožnata ostaneta na voljo. Tema prebarva vmesnik in svet; karakter ohrani svojo identiteto. [Kolaz in izvoz](palete/README.md).

## Tehnično preverjanje

`flutter analyze`: brez opozoril. `flutter test`: 22 uspešnih testov, vključno z združevanjem kril, ločenimi sosedi, dvoriščem, podvojitvami in obstojnostjo identitete. Debug APK uspešno zgrajen. Razvojni dnevnik emulatorja je zaznal 184 delov in 44 povezav na skupne obrise, brez izpisane napake sinhronizacije. To ne potrjuje izgleda v nativnem izrisu.

## Tilnov preizkus

1. V emulatorju odpri isto stavbo kot na zadnjem posnetku in počakaj, da se podatki naložijo.
2. Spreminjaj povečavo in zavrti pogled: deli iste stavbe naj ostanejo v isti barvni družini; streha je lahko temnejša od fasade.
3. Preveri, ali prekrivajoči se barvni trikotniki ali utripanje še ostajajo. Če ostajajo, pošlji izrez skupaj z lokacijo oziroma imenom bližnje ulice.
4. Zamenjaj vse štiri nove palete. Monochrome naj bo nevtralna, barva karakterja pa ostane izbrana modra/rožnata.

Tilen je z Escape ustavil računalniško upravljanje emulatorja in ponudil ročni pregled. Zato novega vizualnega rezultata agent še ni potrdil in ne izvaja nadaljnjih računalniških vnosov. Potrditev: še ni podana.

## Nadaljevanje po uporabnikovem pregledu

Tilen je poslal [nov posnetek](reference/slabe/UI-005-N1-stresni-trikotniki.png); trikotniki še ostajajo. UI-004 zato ni potrjen kot odpravljen. [UI-005](UI-005-enoten-izris-in-signal.md) odstrani ločene strešne plasti in spremeni barvno identiteto skladno z novo uporabnikovo zahtevo. Zgornji opis ločene barve karakterja in višinskih pokrovov je zgodovina prejšnje izvedbe.
