# Fatura

Factuurprogramma voor garages: de interface is in het Turks, de PDF-factuur in het Nederlands. Het is één HTML-bestand dat werkt op iPhone, Android en computer, ook offline.

**Online:** https://many-tools.github.io/Fatura-tool/

## Functies
- Bedrijfsgegevens, logo en factuurkleur stel je in de app zelf in (Ayarlar).
- Factuurnummers lopen door per jaar (2026-0001, 2026-0002 …).
- Klant, kenteken, merk/model en kilometerstand komen op de factuur.
- Snelknoppen voor veelvoorkomende regels (arbeidsloon, olie verversen, remblokken …).
- Btw-tarieven 21%, 9% en 0%; prijzen invoeren inclusief of exclusief btw.
- Korting per regel (% of €) en korting op het totaal.
- Offertes (eigen nummering OF-2026-0001) die met één knop een factuur worden.
- Creditfacturen die naar de oorspronkelijke factuur verwijzen.
- Productlijst met vaste onderdelen en prijzen.
- Chassisnummer (VIN) en APK-vervaldatum op de factuur.
- Status betaald of open, met het VOLDAAN-stempel en de betaalwijze (pin/contant/overboeking).
- Factuur versturen via WhatsApp of e-mail met een kant-en-klaar bericht (op de computer via wa.me/mailto).
- Inkoopfacturen: scan of PDF toevoegen, onderdelen met lijstprijs en garagekorting, doorbelasten op de verkoopfactuur met winstberekening.
- Export naar de boekhouding: ZIP per periode met verkoopfacturen, inkoopdocumenten en CSV-overzichten.
- Klantenlijst wordt automatisch bijgehouden.
- Back-up downloaden en terugzetten (ZIP, inclusief scans).

Alle gegevens blijven op het toestel (localStorage; scans in IndexedDB). Maak regelmatig een back-up.

## Ontwikkelen
De broncode staat in `src/app.html`. `index.html` wordt daaruit gebouwd: jsPDF en het lettertype (DejaVu Sans, subset met Turkse tekens) worden erin opgenomen.

```
python3 tools/build.py
```

Bibliotheken: jsPDF 2.5.1 (MIT), JSZip 3.10.1 (MIT) en DejaVu Sans (vrije licentie, zie `vendor/DejaVu-LICENSE.txt`).

## Versies per garage
In `presets/<naam>/` staan de voorinstellingen voor een klant (`preset.json`, `logo.jpg`, iconen). `tools/build.py` maakt daarvan `<naam>/index.html`. Elke versie heeft een eigen opslag op het toestel.

- Garage Em-Sa: https://many-tools.github.io/Fatura-tool/emsa/
