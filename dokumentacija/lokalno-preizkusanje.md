# Lokalno preizkušanje in vizualne pripombe

## Okolje

EventRadar ima [Flutter aplikacijo za Android](../app/README.md): strežniško prijavo Supabase z geslom in Googlom, karakter v barvi teme, stiliziran 3D zemljevid in šest tem. Dogodki še niso implementirani. Ikona palete spremeni temo, gumb 3D/2D pa naklon zemljevida. Za nov računalnik najprej sledi [navodilom za konfiguracijo, zagon in gradnjo](zagon-in-gradnja.md).

Za delo uporabljava Flutter, Android Studio, Android SDK in Android Emulator. Za prostoročno označevanje posnetkov uporabljava ShareX. SDK, emulatorji in namestitve so lokalni ter ne sodijo v Git.

Nameščeno 16. 12. 2026: Android Studio 2026.2.3.6, Android SDK API 36 z Build Tools 36.0.0, Emulator 37.3.10 in ShareX 22.5.0. Obstoječi Flutter je 3.47.7. `flutter doctor -v` je potrdil Android orodja in licence, `emulator -accel-check` pa delujoč WHPX. Opozorilo za manjkajoči Visual Studio se nanaša na Windows namizne aplikacije; za trenutni Android cilj ga ne potrebujeva.

Za oblikovanje je dodana Figma Desktop 126.13.5. Prijavo v aplikacijo opravi Tilen. Za neposredno sodelovanje s Figmo v pogovoru mora povezati še svoj račun Figma; namestitev namizne aplikacije sama ne vzpostavi te povezave. Prva faza je [interaktivni vizualni prototip](../vault/odlocitve.md) z drsenjem in navigacijo med zasloni.

## Zagon virtualnega telefona

Za sprotno delo je na namizju še **EventRadar - Aplikacija**: zažene emulator in aplikacijo ter pusti odprt razvojni terminal za osveževanje. Enako iz korena projekta zažene `.\scripts\zazeni-aplikacijo.ps1`. Če uporabljaš drug ID naprave, dodaj `-Device emulator-5556`.

Na namizju sta pripravljeni tudi bližnjici **EventRadar - Android** in **EventRadar - Oznaci zaslon**. Prva zažene virtualni telefon, druga zajame njegov trenutni zaslon in odpre ShareX urejevalnik. Prvi zagon Androida lahko traja dlje.

Iz korena projekta v PowerShellu:

```powershell
.\scripts\zazeni-emulator.ps1
flutter devices
```

Privzeta naprava je `EventRadar_Pixel_7_API_36`. Uporabiš lahko tudi Android Studio > More Actions > Virtual Device Manager oziroma Tools > Device Manager ter gumb za zagon naprave.

V tej napravi je vključena fizična tipkovnica (`hw.keyboard=yes`). Za preizkus lokacije je GPS emulatorja nastavljen na Ljubljano (46.0569, 14.5058); to je testni položaj virtualnega telefona, ne lokacija uporabnika ali računalnika. Položaj lahko spremeniš v razširjenih kontrolah emulatorja pod **Location**.

Flutter projekt v `app/` zaženeva na ID-ju, ki ga vrne `flutter devices`:

```powershell
cd app
flutter pub get
flutter run -d emulator-5554 --dart-define-from-file=auth.shared.json
```

`emulator-5554` je primer; uporabi dejanski ID. V aktivnem Flutter terminalu `r` osveži spremembe, `R` znova zažene aplikacijo in `d` odklopi razvojno sejo ter pusti aplikacijo odprto. Med delom aplikacijo sproti prikazujeva v vidnem emulatorju, da Tilen lahko takoj poda pripombe.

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
