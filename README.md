# Fatura

Factuurprogramma voor garages: de interface is in het Turks of Nederlands (instelbaar), de PDF-factuur in het Nederlands. Het is één HTML-bestand dat werkt op iPhone, Android en computer, ook offline.

**Online:** https://app.manytools.nl/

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
- Werkorders met klacht, foto's en handtekening van de klant; met één klik naar factuur.
- Kenteken opzoeken bij de RDW (merk, model, bouwjaar, brandstof, APK-datum).
- APK- en onderhoudsherinneringen via WhatsApp.
- Betaalherinneringen: 1e en 2e herinnering en aanmaning (met buitengerechtelijke incassokosten).
- Btw-overzicht per periode (rubrieken 1a/1b/1e, 5a/5b), ook als CSV in de export.
- Historie per voertuig en voorraad uit niet-doorbelaste inkoopregels.
- Back-up downloaden en terugzetten (ZIP, inclusief scans en foto's).

Alle gegevens blijven op het toestel (localStorage; scans in IndexedDB). Maak regelmatig een back-up.

## Ontwikkelen
De broncode staat in `src/app.html`. `index.html` wordt daaruit gebouwd: jsPDF en het lettertype (DejaVu Sans, subset met Turkse tekens) worden erin opgenomen.

```
python3 tools/build.py
```

Vertaling: `src/nl.js` (Nederlandse teksten voor de interface).

Bibliotheken: jsPDF 2.5.1 (MIT), JSZip 3.10.1 (MIT) en DejaVu Sans (vrije licentie, zie `vendor/DejaVu-LICENSE.txt`).

## Versies per garage
In `presets/<naam>/` staan de voorinstellingen voor een klant (`preset.json`, `logo.jpg`, iconen). `tools/build.py` maakt daarvan `<naam>/index.html`. Elke versie heeft een eigen opslag op het toestel.

- Garage Em-Sa: https://app.manytools.nl/emsa/

## Accounts en cloud (Supabase)
- `app.manytools.nl` is de versie met inloggen. Gegevens per garage staan in Supabase (regio Frankfurt) en synchroniseren tussen apparaten; de app werkt ook offline door.
- `supabase/schema.sql`: tabellen, beveiliging per garage (Row Level Security), opslag voor scans en beheerfuncties. Eén keer uitvoeren in de SQL Editor.
- `supabase/make_admin.sql`: maakt een gebruiker beheerder.
- `supabase/config.json`: Project URL en publishable key (openbaar, hoort in de app).
- Beheer in de app: Menu → Yönetim (garages aanmaken, gebruikers koppelen, blokkeren, pakket).
