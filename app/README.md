# Mobilna aplikacija

Prvi interaktivni prototip: prijava, ustvarjanje lokalnega profila z uporabniškim imenom ter modrim ali rožnatim stickmanom in temen zemljevid z lokacijsko piko v izbrani barvi. Profil in prijava se ohranita na napravi. To ni strežniška avtentikacija; brez gesla, Supabase in dogodkov.

## Zagon za Android

Potrebuješ Flutter 3.47.7, JDK iz Android Studia, Android SDK in NDK 28.2.13676358. Iz korena repozitorija zaženi `scripts/zazeni-emulator.ps1`, nato v tej mapi:

```sh
flutter pub get
flutter run -d emulator-5554
```

V aktivnem terminalu `r` osveži spremembe, `R` znova zažene aplikacijo in `d` odklopi razvojno sejo ter pusti aplikacijo odprto. ID naprave preveri z `flutter devices`.

## Uporabniški preizkus

1. Ob prvem zagonu izberi **Ustvari račun**. Vpiši 3–20 znakov in izberi modrega ali rožnatega stickmana.
2. Potrdi **Ustvari račun**. Odpre se zemljevid; premikaj ga in spreminjaj povečavo.
3. Izberi **Pokaži mojo lokacijo** in dovoli dostop v Androidovem pogovornem oknu. Pika uporablja barvo izbranega karakterja. Emulator kaže simulirano lokacijo naprave, ne lokacije računalnika. Lokacija se obnovi ob vrnitvi v aplikacijo ali ob pritisku na gumb.
4. Brez dovoljenja ostane prikazan predogled Ljubljane, brez lažne lokacijske pike. Izklopljena lokacija, trajna zavrnitev in neuspešno določanje imajo svoja obvestila in možnost ponovnega poskusa oziroma nastavitev.
5. Tapni karakter zgoraj desno za profil in odjavo. Obstoječ profil se prijavi samo z uporabniškim imenom. Ponovni zagon prijavljenega uporabnika odpre neposredno zemljevid.
6. Obrazca se pomikata tudi z odprto tipkovnico. Za vizualne pripombe uporabi [zajem v ShareX](../dokumentacija/lokalno-preizkusanje.md).

## Preverjanje

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
```

Sedem testov preverja oba karakterja, prehod prijava → ustvarjanje → zemljevid, barvo lokacijske pike, obnovo seje, validacijo, zavrnjeno lokacijo, manjši zaslon s povečano pisavo in začetni Androidov okvir z velikostjo 0. Testi zemljevida uporabljajo vbrizgano lokacijo in ne prenašajo mrežnih ploščic.

## Videz in viri

- [Potrjene reference](../vault/reference/README.md): temno steklo, futurističen glasbeni občutek, vijoličen sij in modro-rožnati poudarki.
- Pisava Space Grotesk je priložena za delovanje brez prenosa ob zagonu, z licenco SIL Open Font License v `assets/fonts/OFL.txt`.
- Premičen zemljevid uporablja `flutter_map` in standardne ploščice OpenStreetMap s temnim barvnim filtrom ter vidno atribucijo. Ploščice potrebujejo internet; ob napaki je prikazano obvestilo s ponovnim poskusom. Uporabljava identifikacijo aplikacije, privzeti predpomnilnik knjižnice in brez prenosa zemljevida vnaprej. Ponudnika za objavo ponovno izbereva glede na obremenitev in pogoje uporabe.
- Priloge so oblikovalske reference v vaultu, ne slike ozadja aplikacije.
