# Lokalno preizkušanje in vizualne pripombe

## Okolje

EventRadar je načrtovan v Flutterju. Mapa `app/` trenutno vsebuje samo README: aplikacije in APK-ja še ni. Pripravljen Android telefon omogoča prihodnje preizkušanje, sam po sebi pa ne pomeni delujoče aplikacije.

Za delo uporabljava Flutter, Android Studio, Android SDK in Android Emulator. Za prostoročno označevanje posnetkov uporabljava ShareX. SDK, emulatorji in namestitve so lokalni ter ne sodijo v Git.

Nameščeno 16. 12. 2026: Android Studio 2026.2.3.6, Android SDK API 36 z Build Tools 36.0.0, Emulator 37.3.10 in ShareX 22.5.0. Obstoječi Flutter je 3.47.7. `flutter doctor -v` je potrdil Android orodja in licence, `emulator -accel-check` pa delujoč WHPX. Opozorilo za manjkajoči Visual Studio se nanaša na Windows namizne aplikacije; za trenutni Android cilj ga ne potrebujeva.

Za oblikovanje je dodana Figma Desktop 126.13.5. Prijavo v aplikacijo opravi Tilen. Za neposredno sodelovanje s Figmo v pogovoru mora povezati še svoj račun Figma; namestitev namizne aplikacije sama ne vzpostavi te povezave. Prva faza je [interaktivni vizualni prototip](../vault/odlocitve.md) z drsenjem in navigacijo med zasloni.

## Zagon virtualnega telefona

Na namizju sta pripravljeni tudi bližnjici **EventRadar - Android** in **EventRadar - Oznaci zaslon**. Prva zažene virtualni telefon, druga zajame njegov trenutni zaslon in odpre ShareX urejevalnik. Prvi zagon Androida lahko traja dlje.

Iz korena projekta v PowerShellu:

```powershell
.\scripts\zazeni-emulator.ps1
flutter devices
```

Privzeta naprava je `EventRadar_Pixel_7_API_36`. Uporabiš lahko tudi Android Studio > More Actions > Virtual Device Manager oziroma Tools > Device Manager ter gumb za zagon naprave.

Ko vzpostaviva Flutter projekt v `app/`, ga zaženeva na ID-ju, ki ga vrne `flutter devices`:

```powershell
cd app
flutter pub get
flutter run -d emulator-5554
```

`emulator-5554` je primer; uporabi dejanski ID. V aktivnem Flutter terminalu `r` osveži spremembe, `R` znova zažene aplikacijo in `q` ustavi razvojni zagon. Teh ukazov za aplikacijo še ni mogoče izvesti, dokler `app/pubspec.yaml` ne obstaja.

## Obkroži, napiši in pošlji pripombo

1. V emulatorju odpri zaslon, ki ga želiš popraviti.
2. Zaženi `.\scripts\oznaci-zaslon.ps1` iz korena projekta ali bližnjico **EventRadar - Oznaci zaslon**. Skripta zajame samo zaslon emulatorja in odpre lokalni urejevalnik ShareX. Če je emulatorjev več, dodaj `-Device emulator-5554`.
3. V ShareX izberi **Freehand** za obris, **Arrow** za puščico ali **Text** za pripombo. Na primer obkroži gumb in napiši »večji razmik nad gumbom«.
4. Shrani označeno sliko s **Save as** v `.local-review/` in jo priloži pogovoru. Sama lokalna shranitev mi je ne pošlje samodejno.
5. Popravek zabeleživa v [vault](../vault/README.md), ga izvedeva in ponoviva uporabniški pregled.

To je označevanje zamrznjenega posnetka, ne laso čez živo aplikacijo. Za hiter ročni zajem lahko uporabiš tudi Windows Izrezovalnik; za opis območja zadostujejo obris, puščica in kratko navodilo. Posnetkov za ta postopek ni treba nalagati prek ShareX.

## Kdaj je sprememba zaključena

- Asistent navede spremembo in izvedena tehnična preverjanja.
- Pripravi korake, s katerimi lahko Tilen preveri isti primer v vidnem emulatorju.
- Tilen opiše rezultat ali priloži označen posnetek; nadaljnje pripombe popraviva na veji.
- Zapis v vaultu do potrditve ostane **čaka na uporabniški preizkus**. Šele ko funkcionalnost deluje in je pregled potrjen, je pripravljena za združitev.

## Uradna navodila

- [Flutter: priprava Android okolja](https://docs.flutter.dev/platform-integration/android/setup)
- [Android: pospeševanje emulatorja](https://developer.android.com/studio/run/emulator-acceleration)
- [ShareX: urejevalnik in orodja za označevanje](https://getsharex.com/docs/image-editor)
