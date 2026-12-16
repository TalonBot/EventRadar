# Mobilna aplikacija

Interaktivni prototip: lokalna prijava, uporabniško ime, stickman v barvi teme, stiliziran 3D zemljevid in šest barvnih tem. Profil, prijava in tema se ohranijo na napravi. To ni strežniška avtentikacija; brez gesla, Supabase in dogodkov.

## Zagon za Android

Potrebuješ Flutter 3.47.7, JDK 21 ali novejši iz Android Studia, Android SDK, Android API 24+ in NDK 28.2.13676358. Iz korena repozitorija zaženi `scripts/zazeni-emulator.ps1`, nato v tej mapi:

```sh
flutter pub get
flutter run -d emulator-5554
```

V aktivnem terminalu `r` osveži spremembe, `R` znova zažene aplikacijo in `d` odklopi razvojno sejo ter pusti aplikacijo odprto. ID naprave preveri z `flutter devices`.

## Uporabniški preizkus

1. Ob prvem zagonu izberi **Ustvari račun**. Vpiši 3–20 znakov. Karakter samodejno prevzame izrazitejšo barvo izbrane teme.
2. Potrdi **Ustvari račun**. Odpre se 3D zemljevid; premikaj ga in spreminjaj povečavo. Gumb **3D/2D** preklopi naklon kamere; kompas poravna pogled proti severu. Z dvema prstoma lahko spreminjaš naklon in vrtenje.
3. Izberi **Pokaži mojo lokacijo** in dovoli dostop v Androidovem pogovornem oknu. Večja pika z belo obrobo uporablja izrazitejši signal izbrane teme. Emulator kaže simulirano lokacijo naprave, ne lokacije računalnika. Ob dovoljeni lokaciji se položaj med uporabo posodablja pri premiku vsaj 5 m. Ročno premikanje kamere ustavi sledenje; lokacijski gumb ga ponovno vključi. Ob odhodu v ozadje se naročnina prekine.
4. Brez dovoljenja ostane prikazan predogled Ljubljane, brez lažne lokacijske pike. Izklopljena lokacija, trajna zavrnitev in neuspešno določanje imajo svoja obvestila in možnost ponovnega poskusa oziroma nastavitev.
5. Tapni karakter zgoraj desno za profil in odjavo. Obstoječ profil se prijavi samo z uporabniškim imenom. Ponovni zagon prijavljenega uporabnika odpre neposredno zemljevid.
6. Obrazca se pomikata tudi z odprto tipkovnico. Za vizualne pripombe uporabi [zajem v ShareX](../dokumentacija/lokalno-preizkusanje.md).
7. Pri ikoni palete izberi **Glass Purple**, **Sunset**, **Vice City**, **Monochrome**, **Ocean** ali **Rožnata**. Prebarvajo se vmesnik, obrazci, površine, gumbi in svet. Karakter in lokacijska pika se sproti prilagodita temi. Izbira je dostopna tudi pred prijavo in se shrani za naslednji zagon.

## Preverjanje

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
```

Dvaindvajset testov preverja tok profilov, barvo pike, obnovo seje, validacijo, zavrnjeno lokacijo, manjši zaslon, začetni okvir z velikostjo 0, shranjevanje teme, prebarvanje brez izgube vnosa, prebarvanje signala ob menjavi teme, globalni vir sloga, 3D plasti, preklop kamere in posodabljanje lokacije. Widget testi uporabljajo vbrizgano lokacijo ter ne ustvarjajo nativnega prikaza ali mrežnih zahtev. Gradnja APK-ja in pregled v emulatorju ločeno preverita dejanski nativni izris.

## Videz in viri

- [Potrjene reference](../vault/reference/README.md): temno steklo, futurističen glasbeni občutek, vijoličen sij in modro-rožnati poudarki.
- Pisava Space Grotesk je priložena za delovanje brez prenosa ob zagonu, z licenco SIL Open Font License v `assets/fonts/OFL.txt`.
- Zemljevid uporablja `maplibre_gl` in globalne vektorske ploščice OpenFreeMap po shemi OpenMapTiles s podatki OpenStreetMap. Metapodatki `/planet` se preberejo ob zagonu, zato ni trdo zapisane tedenske izdaje podatkov. Prenesejo se vidna območja, ne cel svet vnaprej. Vir ne zahteva API ključa; zemljevid in napisi potrebujejo internet. Ob neuspešni pridobitvi metapodatkov ali predolgem začetnem nalaganju je omogočen ponovni poskus.
- `cartoon_style.dart` določa enoten slog za poljubno lokacijo: ceste, parke, vodo, sence, eno neprosojno 3D plast stavb, osem materialov za nove palete (šest za Ocean/Rožnato) in skupen material streh/fasad. Kjer ni uporabne višine, uporabi vizualno oceno 9 m; minimalna prikazana višina je 4 m. Razredi hiše/bloki/stolpnice so samo vizualna razdelitev po višini, ne podatki o dejanski namembnosti. Geometrija in podrobnost sta odvisni od vira. To je osnova iz izrisanih volumnov, brez fotogrametrije, podrobnih fasad, dreves ali avtomobilov.
- `appearance.dart` je skupni vir semantičnih barv za Flutter in zemljevid. Dodatno temo dodaš v `RadarThemeId` ter njene žetone in materiale v `RadarPalette`; ne spreminjaš posameznih zaslonov. Tema se shrani na napravi; žeton `signal` določa izrazitejšo barvo karakterja in lokacijske pike.
- Priloge so oblikovalske reference v vaultu, ne slike ozadja aplikacije.

## Viri zemljevida

- [MapLibre GL za Flutter](https://pub.dev/packages/maplibre_gl)
- [OpenFreeMap: globalni vektorski vir in atribucija](https://openfreemap.org/quick_start/)
- [OpenMapTiles: stavbe in render_height](https://openmaptiles.org/schema/#building)

## Enotne barve stavb

`building_units.dart` združi dele pod skupnim obrisom stavbe; sosednjih hiš ne združuje samo zaradi dotika. Izračun geometrije teče v ločenem izolatu. Skupni ključ barve se po nalaganju ploščic prenese v MapLibre feature state. Če vir ne vsebuje skupnega obrisa, deli ohranijo lastno identiteto. Testi vključujejo notranje dvorišče, stik sosedov, podvojitve ploščic in ohranitev identitete.

Streha in fasada sta del istega izrisa z enim materialom in nativno osvetlitvijo. Ločeni strešni pokrovi in plasti po višini so odstranjeni, ker prejšnji višinski zamiki niso odpravili trikotnikov. Nova izvedba še potrebuje Tilnov pregled: [UI-005](../vault/UI-005-enoten-izris-in-signal.md), [palete](../vault/palete/README.md). Stari profilni podatek `tone` se še bere zaradi združljivosti, vendar ne določa več vidne barve.
