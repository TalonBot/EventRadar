# Zagon in gradnja EventRadarja

Navodila za sodelavce in agente na novem računalniku. Trenutni podprti cilj je **Android**; spletni ali Windows zagon ni preverjen nadomestek za preizkus prijave in nativnega zemljevida.

## 1. Koda in razvojno okolje

```sh
git clone https://github.com/TalonBot/EventRadar.git
cd EventRadar
git switch main
git pull --ff-only
```

Če repozitorij že obstaja, najprej preveri `git status`; pred preklopom ohrani svoje spremembe. Za razvoj ustvari vejo `codex/ime-naloge` iz posodobljenega `main`. Lokalna veja za prihodnji toon zemljevid ni potrebna za zagon objavljene aplikacije.

Namesti Git, **Flutter 3.47.7** (Dart 3.13.5, enako kot CI), Android Studio, Android SDK in JDK 21. Flutter mora biti na `PATH`. V Android Studio → SDK Manager namesti Android SDK Platform API 36, Build Tools 36.0.0, Platform Tools, Command-line Tools in NDK 28.2.13676358. Potrebuješ prostor in internet za prvi prenos Gradla ter odvisnosti.

```sh
flutter --version
flutter doctor -v
flutter doctor --android-licenses
```

Odpravi napake za Android toolchain. Če Flutter uporablja napačno Javo, uporabi `flutter config --jdk-dir="POT_DO_JDK_21"` z dejansko potjo do JDK. Visual Studio ni potreben za Android. Lokalnih poti SDK, JDK ali emulatorja ne kopiraj v Git.

V Android Studio → Device Manager ustvari in zaženi emulator API 36 ali priključi Android telefon z omogočenima Developer options in USB debugging ter potrdi povezavo. Emulator potrebuje brskalnik in internet; zemljevid uporablja spletne vektorske ploščice.

## 2. Konfiguracija prijave na vsakem računalniku

V Gitu je [auth.shared.json](../app/auth.shared.json) z dejanskim javnim URL-jem in publishable ključem skupnega Supabase projekta. Vsi sodelavci uporabljajo isto bazo in ponudnike prijave, vsak pa se prijavi s svojim Google računom ali e-pošto. Te datoteke ni treba dopolnjevati s skrivnostmi.

Spodnji ukazi datoteko vgradijo z `--dart-define-from-file=auth.shared.json`. Navaden `flutter run` ali `flutter build` je ne prebere samodejno. [Supabase dovoljuje javni publishable ključ v odjemalski kodi](https://supabase.com/docs/guides/getting-started/api-keys); strežniški secret ključ ima druge pravice in ne sodi sem.

Za drug projekt lahko po [primeru](../app/auth.example.json) pripraviš prezrti `app/auth.local.json` in v ukazih zamenjaš ime datoteke. Obstoječe lokalne datoteke ne prepisuj. Uporabi samo HTTPS Project URL in `sb_publishable_` ključ. Ne potrebuješ lokalne baze ali Supabase CLI. Google Client Secret, `service_role`, `sb_secret_`, gesla in seje ostanejo zunaj Gita. Za upravljanje projekta skrbnik povabi sodelavca v Supabase ekipo z ustreznimi pravicami; deljenje osebnega gesla ni potrebno.

Podrobne backend nastavitve so v [navodilih za Supabase in Google](prijava-supabase.md).

## 3. Zagon aplikacije

```sh
cd app
flutter pub get
flutter devices
flutter run -d emulator-5554 --dart-define-from-file=auth.shared.json
```

`emulator-5554` zamenjaj z dejanskim ID-jem iz `flutter devices`. Telefon izberi z njegovim ID-jem. Po spremembi konfiguracije ustavi zagon in ponovi celoten ukaz; hot reload ali hot restart ne vgradita novih `dart-define` vrednosti. Enako velja za zagon prek gumba IDE: konfiguraciji zagona dodaj `--dart-define-from-file=auth.shared.json`, delovna mapa pa naj bo `app/`.

Za lokalno Windows bližnjico lahko skupno konfiguracijo kopiraš v `app/auth.local.json`, če ta še ne obstaja. Windows bližnjica iz korena `./scripts/zazeni-aplikacijo.ps1` konfiguracijo doda samodejno, če datoteka obstaja. Pričakuje lokalni AVD `EventRadar_Pixel_7_API_36`; na drugem računalniku uporabi zgornji ročni zagon z lastnim emulatorjem. Namizne bližnjice so samo lokalne.

## 4. APK za sodelavca

Iz `app/`, z dejansko konfiguracijo:

```sh
flutter pub get
flutter build apk --debug --dart-define-from-file=auth.shared.json
adb -s emulator-5554 install -r build/app/outputs/flutter-apk/app-debug.apk
```

APK je v `app/build/app/outputs/flutter-apk/app-debug.apk` glede na koren repozitorija. `adb` je del Android SDK Platform Tools; če ni na `PATH`, uporabi njegovo polno pot. ID zamenjaj z ID-jem naprave. Po namestitvi odpri EventRadar v napravi. Kolega, ki prejme tako zgrajen APK, ne potrebuje JSON-a poleg APK-ja: javna konfiguracija je že vgrajena. Če APK zgradi sam, jo mora vgraditi sam.

Za preizkus optimizirane gradnje lahko uporabiš `flutter build apk --release --dart-define-from-file=auth.shared.json`; izhod je `build/app/outputs/flutter-apk/app-release.apk`. Trenutni Gradle tudi `release` podpiše z razvojnim ključem. To še ni pripravljena izdaja za Google Play; pred objavo je treba urediti lasten podpis. [Uradna navodila Flutter za Android izdajo](https://docs.flutter.dev/deployment/android).

Če namestitev javi `INSTALL_FAILED_UPDATE_INCOMPATIBLE`, ima obstoječa aplikacija drug podpis. Uporabi isto podpisan APK ali po dogovoru odstrani staro aplikacijo; odstranitev izbriše njeno lokalno sejo in nastavitve. Ne deli razvojnih keystore datotek. Drugačen podpis lahko prepreči nadgradnjo, ni pa nastavitev trenutnega brskalniškega Google OAuth toka.

## 5. Google dela pri Tilnu, pri kolegu pa ne

Najprej ponovi zagon/gradnjo iz teh navodil. Brez podatka, kje tok odpove, vzrok ni potrjen.

**Če je gumb siv že ob odprtju:** v kodi ga onemogoči nepripravljen ponudnik prijave ali trenutno izvajanje prijavnega opravila. Običajen vzrok na novem računalniku je manjkajoč `--dart-define-from-file`. Če zaslon izpiše »Prijave ni bilo mogoče pripraviti«, gre za napako inicializacije; preveri okolje in ponovni zagon tudi ob veljavni konfiguraciji. Napačna Google dovoljenja se pokažejo šele po začetku brskalniškega toka.

| Kaj se zgodi | Kaj preveriti |
| --- | --- |
| Prijava je onemogočena ali manjka povezava | Uporabi objavljeni `auth.shared.json` in ga podaj pri gradnji. Navaden `flutter run` ga ne vgradi. |
| Google zavrne račun, npr. `access_denied` | Skrbnik preveri Google Auth Platform → Audience in zahtevane scopes. Če dodatni scopes zahtevajo testni dostop, dodaj kolegov točen Google račun v Test users. Pri samih `openid`, `email`, `profile` velja izjema: seznam testnih uporabnikov ni obvezen. Preveri omejitve organizacijskega računa ali uporabnikov preklic. [Google: Audience](https://support.google.com/cloud/answer/15549945?hl=en). |
| `redirect_uri_mismatch` | V Google Web OAuth klientu mora biti točen HTTPS callback povezanega Supabase projekta: `https://PROJECT_REF.supabase.co/auth/v1/callback`. To ni Android povratna povezava. |
| Ponudnik Google ni omogočen | V Supabase projektu iz uporabljene konfiguracije preveri vključen Google ponudnik ter njegov Web Client ID in Client Secret. |
| Google uspe, nato ostane brskalnik, napačna spletna stran ali localhost | V Supabase → Authentication → URL Configuration preveri dovoljen `si.eventradar://auth/callback`; za obnovo še `si.eventradar://auth/recovery`. Dovoli brskalniku odpreti aplikacijo. |
| EventRadar se vrne, seja pa ne nastane | Začni nov tok na isti napravi in isti namestitvi. Med prijavo ne briši podatkov, ne odstranjuj aplikacije in ne odpiraj callback povezave na drugem telefonu: PKCE potrebuje lokalni verifier. |
| Brskalnik se sploh ne odpre | Preveri nameščen/omogočen brskalnik ter internet v napravi; dostop računalnika do spleta ne potrdi povezave emulatorja. |

EventRadar trenutno uporablja `signInWithOAuth` z zunanjim brskalnikom, Web OAuth klientom in Supabase PKCE, brez nativnega Google Sign-In SDK. Zato za ta tok ne dodajaj SHA-1/SHA-256 vsakega sodelavca ali `google-services.json`. Nastavitve za nativni SDK niso enake temu toku. [Supabase Google OAuth](https://supabase.com/docs/guides/auth/social-sign-in/auth-google), [mobilne povratne povezave](https://supabase.com/docs/guides/auth/native-mobile-deep-linking).

Za ločen preizkus Android povratne povezave na razvojni napravi uporabi:

```sh
adb -s emulator-5554 shell am start -W -a android.intent.action.VIEW -c android.intent.category.BROWSABLE -d "si.eventradar://auth/callback" -p si.eventradar.eventradar
```

Odpreti se mora EventRadar. Povezava nima kode in **ne prijavi uporabnika**; preveri samo Android usmerjanje, ne Googla, Supabase allowlista ali PKCE izmenjave.

Če še ne deluje, zabeleži commit (`git rev-parse --short HEAD`), različico Flutter, napravo, uporabljeni ukaz brez vrednosti ključev in natančno besedilo napake ter korak, kjer obstane. Ne pošiljaj celotnega OAuth URL-ja, callback kode, tokenov ali neprečiščenega dnevnika. Skrbnik naj ob istem času preveri Supabase Auth dnevnike. Živ preizkus kolegovega računa ostane odprt do njegove potrditve.

## 6. Preverjanja in navodila agentom

Iz korena:

```sh
python scripts/check_project.py
```

Iz `app/`:

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --debug --no-pub --dart-define-from-file=auth.shared.json
```

CI namerno gradi brez lokalne konfiguracije; tak APK nima omogočene prijave. Uspešna gradnja in mock testi ne potrdijo žive Google prijave. Ročno preveri: odjava → Google → izbrani račun → vrnitev v EventRadar → zemljevid → ponovni zagon z obnovljeno sejo. Preklic prijave ne sme odpreti zemljevida.

Agenti naj pred delom preberejo [AGENTS.md](../AGENTS.md), preverijo vejo in lokalne spremembe ter uporabljajo vsebinsko vejo `codex/`. Ne izpisujejo vsebine `auth.local.json` in ne nadomeščajo manjkajoče konfiguracije z lažno lokalno prijavo. Če nimajo vrednosti ali dostopa do Google/Supabase konzole, naj natančno navedejo manjkajoči korak; ne označijo integracije kot delujoče zgolj zaradi testov. Navodilo za objavo te dokumentacije na `main` ne pomeni odobritve združitve prihodnjega toon zemljevida.
