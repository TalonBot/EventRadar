# UI-005 — enoten izris stavb in signal teme

Stanje: **čaka na uporabniški preizkus**. Veja: `codex/eventradar-3d-zemljevid`; brez združitve v main.

## Opažanje

Tilen po UI-004 ni prepričan v odpravo težave. Na [novem posnetku](reference/slabe/UI-005-N1-stresni-trikotniki.png) so še vidni različno obarvani trikotniki čez strehe. Prejšnjih višinskih zamikov zato ne označujemo kot uspešen vizualni popravek.

## Sprememba

Vse višine stavb so v eni neprosojni `fill-extrusion` plasti. Streha in stene so del iste geometrije; ni dodatnega strešnega pokrova, ločenih plasti po višinskem razredu ali naključnih višinskih zamikov. Nativna svetloba daje občutek globine. Skupni ključ za dele pod obrisom ostaja; kjer obris manjka, ostaja omejitev podatkov. Več ločenih izrisov je možen vzrok prekrivanja; odstranitev mora še prestati uporabniški pregled.

Po novi izrecni zahtevi karakter in lokacija sledita izbrani temi. Ni izbire modre/rožnate osebe. Močnejši `signal` velja za prijavo, profil, karakter, lokacijski gumb in piko. Pika ima polmer 9 namesto 7, večji sij in belo obrobo. Monochrome ostane nevtralen s svetlim signalom. Obstoječi profili ostanejo berljivi, njihov stari `tone` se ne uporablja za prikaz.

## Preverjanje

Avtomatizirani preizkusi preverijo eno 3D plast, barvo v lokacijskih podatkih po temi, ohranitev položaja in kamere med menjavo vseh šestih tem ter registracijo brez stare izbire dveh barv. `flutter analyze`: brez opozoril. `flutter test`: vseh 22 testov uspe. `flutter build apk --debug`: uspešno. Preverjanje strukture in povezav prav tako uspe. Nativni izris streh pregleda Tilen; avtomatizirani testi ga ne potrjujejo.

## Scenarij za Tilna

1. Odpri stavbo z zadnjega posnetka, počakaj na ploščice, povečaj in zavrti pogled. Preveri, ali čez streho še nastajajo raznobarvni trikotniki.
2. Zamenjaj Glass Purple, Sunset, Vice City in Monochrome: karakter, lokacijski gumb in pika naj menjajo barvo skupaj. Položaj in ročno nastavljena kamera naj ostaneta.
3. Pri registraciji naj bo en predogled karakterja v barvi teme, brez modre/rožnate izbire. Stari profil se mora še vedno prijaviti.

Potrditev izgleda: še ni podana. Računalniško upravljanje emulatorja ostaja prepuščeno uporabniku; aplikacijo osvežujemo z razvojnim terminalom.
