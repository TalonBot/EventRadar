# Mobilna aplikacija

Flutter aplikacija s prijavo Supabase Auth, karakterjem v barvi teme, stiliziranim 3D zemljevidom in šestimi temami. Prijavni ponudniki in resničen tok zahtevajo nastavitev projekta.

Lokalni predogled odpre isti 3D zemljevid z živim virom Mariborinfo. Za sintetične podatke dodaj `--dart-define=EVENTRADAR_SAMPLE_EVENTS=true`. Iz mape `app/` zaženi:

```powershell
flutter run -d emulator-5554 --dart-define-from-file=auth.shared.json -t lib/events_preview.dart
```

Vstopna točka deluje samo v razvojni gradnji in nima prijavne seje. Običajni zagon `lib/main.dart` uporablja obstoječo prijavo. Običajni zagon uporablja neposredni Mariborinfo odjemalec. Branje Supabase kataloga je izklopljeno, dokler po odobreni migraciji izrecno ne podaš `--dart-define=EVENTRADAR_EVENT_CATALOG=true`.

## Zagon za Android

Razvojna različica na tej veji vključuje [dejanski HTTPS zajem Mariborinfo, kumulativni časovni drsnik in testno lokacijo](../dokumentacija/mariborinfo-zajem.md). Običajni zagon po prijavi uporabi živi vir; ne potrebuje zasebne datoteke z dogodki.


Za pripravo novega računalnika in gradnjo z delujočo konfiguracijo prijave uporabi [celoten vodič za ljudi in agente](../dokumentacija/zagon-in-gradnja.md). Skupni `auth.shared.json` z javno konfiguracijo je v Gitu; lokalni `auth.local.json` ostaja prezrt. Če je gumb Google siv, najprej preveri konfiguracijo in argumente zagona v tem vodiču.

Potrebuješ Flutter 3.47.7, JDK 21 ali novejši iz Android Studia, Android SDK, Android API 24+ in NDK 28.2.13676358. Iz korena repozitorija zaženi `scripts/zazeni-emulator.ps1`, nato v tej mapi:

```sh
flutter pub get
flutter run -d emulator-5554 --dart-define-from-file=auth.shared.json
```

V aktivnem terminalu `r` osveži spremembe, `R` znova zažene aplikacijo in `d` odklopi razvojno sejo ter pusti aplikacijo odprto. ID naprave preveri z `flutter devices`.

## Prijava in preizkus

Nova avtentikacija uporablja Supabase Auth. Prijava potrebuje e-pošto in geslo; nov račun še uporabniško ime, dolgo geslo in potrditev gesla. Google uporablja zunanji brskalnik s PKCE. Podprti so potrditev e-pošte, ponovno pošiljanje potrditve, ponastavitev gesla in varno shranjena seja. Lokalna prototipna imena ne štejejo kot pravi računi.

Za skupni projekt uporabi objavljeni `auth.shared.json`. Za drug projekt kopiraj `auth.example.json` v prezrti `auth.local.json`, vnesi njegov javni URL in publishable ključ ter prilagodi ime datoteke v ukazu. Skupni projekt zaženeš:

```sh
flutter run -d emulator-5554 --dart-define-from-file=auth.shared.json
```

Brez konfiguracije je prijavni zaslon viden, prijavna dejanja pa onemogočena. Nikoli ne dodajaj Google Client Secret ali Supabase secret/service_role ključa v aplikacijo. [Natančna nastavitev ponudnikov in preizkus](../dokumentacija/prijava-supabase.md).

Po uspešni preverjeni prijavi se odpre 3D zemljevid. Dovoli lokacijo naprave; ob zavrnitvi ostane predogled Ljubljane brez izmišljene pike. Položaj se med uporabo posodablja pri premiku vsaj 5 m. Premikanje kamere ustavi sledenje; lokacijski gumb ga ponovno vključi. V ozadju se naročnina prekine. Gumbi podpirajo povečavo, poravnavo severa in 2D/3D. Profil odpre odjavo in e-pošto računa.

Izbira Glass Purple, Sunset, Vice City, Monochrome, Ocean ali Rožnata prebarva vmesnik in svet; karakter ter lokacijska pika sledita izrazitemu `signal` izbrane teme. Tema ostane shranjena po odjavi. Za pripombe uporabi [zajem in označevanje](../dokumentacija/lokalno-preizkusanje.md).

## Preverjanje

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug --dart-define-from-file=auth.shared.json
```

Testi preverjajo strežniško prijavno mejo, zavrnjeno geslo, obvezno potrditev, obnovitev gesla, povratne povezave PKCE, varno shrambo, obnovo seje, odsotnost lokalnega obvoda ter obstoječe teme, zemljevid in lokacijo. SDK testi prestrežejo HTTP; widget testi ne ustvarjajo nativnega zemljevida ali resničnih uporabnikov. Gradnja APK-ja ne potrdi uspešne prijave z Googlom ali dostave e-pošte; to preverimo na napravi.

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

Streha in fasada sta del istega izrisa z enim materialom in nativno osvetlitvijo. Ločeni strešni pokrovi in plasti po višini so odstranjeni, ker prejšnji višinski zamiki niso odpravili trikotnikov. Nova izvedba še potrebuje Tilnov pregled: [UI-005](../vault/UI-005-enoten-izris-in-signal.md), [palete](../vault/palete/README.md). Stari lokalni podatki `profiles`/`tone` ostanejo neaktivni in ne določajo prikaza ali prijave.
