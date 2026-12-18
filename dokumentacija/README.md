# Dokumentacija projekta EventRadar

Za mejnik Načrtovanje in prototipna dokumentacija ohranjava že pripravljeno zasnovo in jo dopolnjujeva z organizacijo dela ter začetnim CI.

## Aktualni pregled

- [Kaj je na main in kaj še potrebujemo](pregled-projekta.md)
- [Opomnik za design](../vault/design-opomnik.md)
- [Toon zemljevid: predlagana izvedba](toon-zemljevid.md)
- [Naslednja podatkovna naloga: skupni katalog](naslednjic-skupni-katalog.md)

Spodnji mejnik in rok iz novembra sta zgodovina prvotne zasnove; aktualno stanje razvoja je v zgornjem pregledu.

## Obstoječa zasnova

[Prototipna dokumentacija](EventRadar_Prototipna_Dokumentacija.docx) vsebuje opis projekta, funkcionalnosti, ključne uporabniške scenarije, mockup petih zaslonov, navigacijo, začetni podatkovni model, arhitekturo, tehnologije, razvojne faze in tveganja. Dokument vsebinsko ohranjava.

![Obstoječi konceptni mockup aplikacije EventRadar](mockupi/koncept.png)

Mockup je izvoz slike iz obstoječega Wordovega dokumenta. Dogodki in datumi so ilustrativni. Novo različico zaslonov bova pripravila šele ob nadaljnjem razvoju.

## Dopolnitve za mejnik

- [Dejanski Mariborinfo zajem, časovni drsnik in testna lokacija](mariborinfo-zajem.md)

- [Zagon, gradnja in diagnostika prijave za sodelavce in agente](zagon-in-gradnja.md)

- [Načrt dela in odgovornosti](nacrt-dela.md)
- [Začetne naloge z odgovornimi člani, prioritetami in merili zaključka](zacetne-naloge.md)
- [Začetni workflow CI](../.github/workflows/ci.yml)

## Pregled zahtev

| Zahteva | Dokaz oziroma stanje |
| --- | --- |
| Opis in glavne funkcionalnosti | Prototipna dokumentacija, poglavji 1 in 2 |
| Ključni uporabniški scenariji | Prototipna dokumentacija, poglavje 3 |
| Mockupi in navigacija | Prototipna dokumentacija, poglavje 4; slika zgoraj |
| Podatkovni model, arhitektura in tehnologije | Prototipna dokumentacija, poglavji 5 in 6 |
| Začetna struktura in README | Korenski README ter mape app, importer in supabase |
| Člana ekipe | TalonBot in janvidgo imava dostop za pisanje; preverjeno 19. 11. 2026 |
| Dostop asistenta | Odprto: potrdiva GitHub račun Tilna Hliša in ga povabiva |
| Razdelitev dela in načrt razvoja | Načrt dela |
| GitHub Issues | Objavljenih je osem nalog z opisi, dodelitvami in prioritetami; povezave so v začetnih nalogah |
| Osnovni delujoč GitHub Actions | Workflow je pripravljen za lokalno preverjanje; uspešen zagon na GitHubu potrdiva po objavi |

Pred rokom **20. 11. 2026 ob 08.00 (Europe/Ljubljana)** preveriva objavljene datoteke, dejanske Issues z dodelitvami in prioritetami, dostop asistenta ter uspešen zagon CI. Lokalne datoteke same ne izpolnijo oddaje v GitHub repozitorij.

- [Območja in samodejno osveževanje](dogodki-obmocja-osvezevanje.md) — novi pregled po objavi UI-008 na main.

## Naslednja naloga

[Skupni strežniški katalog dogodkov in osveževanje v ozadju](naslednjic-skupni-katalog.md) — načrtovano za naslednjič, še ni implementirano.
