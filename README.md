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
- Deelbetalingen: meerdere betalingen per factuur; restbedrag in de lijst, op de PDF ("Reeds betaald / Nog te betalen"), in herinneringen en in de export.
- Betaal-QR-code (EPC/SEPA) op de factuur bij betaling per overschrijving: de klant scant met zijn bank-app (aan/uit in Ayarlar). Niet elke bank-app kan dit scannen.
- Betaallink per factuur (Tikkie, Mollie …): klikbaar op de PDF en in het WhatsApp-/e-mailbericht.
- Periodieke facturen (wekelijks, 2-wekelijks, maandelijks, per kwartaal, jaarlijks): staan op de vervaldag klaar op het startscherm (Menü → Periyodik faturalar).
- Rapporten: openstaande posten per klant met ouderdom (0–30/31–60/61–90/90+ dagen, CSV) en omzet per maand.

Alle gegevens blijven op het toestel (localStorage; scans in IndexedDB). Maak regelmatig een back-up.

## Ontwikkelen
De broncode staat in `src/app.html`. `index.html` wordt daaruit gebouwd: jsPDF en het lettertype (DejaVu Sans, subset met Turkse tekens) worden erin opgenomen.

```
python3 tools/build.py
```

Vertaling: `src/nl.js` (Nederlandse teksten voor de interface).

Bibliotheken: jsPDF 2.5.1 (MIT), JSZip 3.10.1 (MIT), qrcode-generator 2.0.4 (MIT, Kazuhiko Arase) en DejaVu Sans (vrije licentie, zie `vendor/DejaVu-LICENSE.txt`).

## Versies per garage
In `presets/<naam>/` staan de voorinstellingen voor een klant (`preset.json`, `logo.jpg`, iconen). `tools/build.py` maakt daarvan `<naam>/index.html`. Elke versie heeft een eigen opslag op het toestel.

- Garage Em-Sa: https://app.manytools.nl/emsa/

## Accounts en cloud (Supabase)
- `app.manytools.nl` is de versie met inloggen. Gegevens per garage staan in Supabase (regio Frankfurt) en synchroniseren tussen apparaten; de app werkt ook offline door.
- `supabase/schema.sql`: tabellen, beveiliging per garage (Row Level Security), opslag voor scans en beheerfuncties. Eén keer uitvoeren in de SQL Editor.
- `supabase/make_admin.sql`: maakt een gebruiker beheerder.
- `supabase/config.json`: Project URL en publishable key (openbaar, hoort in de app).
- Beheer in de app: Menu → Yönetim (garages aanmaken, gebruikers koppelen, blokkeren, pakket).

## Bouw / zzp-modus

Het soort account (**garage** of **bouw / zzp**) kies je als beheerder bij *Yönetim → Nieuw account* en kun je daar later wijzigen. De klant ziet die keuze niet. Bij de losse versies (`/emsa/`, `/hid/`, `/bouw/`) ligt het vast in de preset. In de bouwmodus:

- **Tarieven per eenheid**: uur, dag, m², strekkende meter (m¹), m³, stuk, km, en een vaste prijs (post / aanneemsom). Op de PDF staat de eenheid achter het aantal ("40 uur", "12 m²").
- **Termijnfacturen**: een percentage of bedrag van de aanneemsom ("Termijn 1: 30% van de aanneemsom van € 10.000,00").
- **Meerwerk / minderwerk**, materiaal, reiskosten, huur materieel en afvoer bouwafval als snelle regels.
- **Btw verlegd** per klant (aannemer): geen btw op de factuur, de tekst "Btw verlegd naar … btw-nummer …", in het btw-overzicht bij rubriek 1e.
- **G-rekening**: percentage per klant; de factuur splitst het bedrag over de G-rekening en de gewone rekening.
- **Project**: projectnaam, werkadres, referentie/ordernummer van de aannemer en de periode (met weeknummers).
- **Mijn vak en tarieven** (*Ayarlar*): vak(ken) kiezen (timmerman, stukadoor, tegelzetter, schilder, metselaar, installateur, elektricien, dakdekker, stratenmaker/grondwerk, sloopwerk) met eigen snelle regels; tariefsoorten (uur, dag, m², m¹, m³, stuk, km, post) en extra's (termijnen, meer-/minderwerk, materiaal, reiskosten, huur, afvoer, urenregistratie, G-rekening) aan/uit. Wat uit staat verdwijnt overal uit beeld.
- **Vaste projecten + snel factureren**: klant, werkzaamheden, uur- of dagprijs en btw verlegd één keer vastleggen (*Menü → Projeler*). Op het startscherm *Hızlı fatura*: project kiezen, aantal uren/dagen invullen, vorige week / deze week, en *Oluştur ve gönder* maakt de factuur en opent WhatsApp/e-mail.
- **Urenregistratie** (tab *Saatler*): per dag uren of dagen per klant/project invoeren en daarna in één keer factureren: per week, per dag of als één regel.

Demo's: `/bouw/?demo` (fictief bedrijf) en `/hid/?demo`.

Na deze versie moet `supabase/schema.sql` opnieuw worden uitgevoerd (urenregistratie, pakket *Gratis*, branche per account).

## Btw-nummer controle (VIES)

Bij elk btw-nummerveld (klant, project, eigen bedrijf) controleert de app:

1. direct en offline: het formaat per EU-land en voor NL het controlecijfer (oude elfproef en het nieuwe btw-id). Spaties en puntjes worden weggehaald.
2. online bij VIES van de Europese Commissie, via de Supabase Edge Function `vies` (`supabase/functions/vies/index.ts`). De browser mag VIES niet rechtstreeks aanroepen.

Eenmalig instellen in Supabase: *Edge Functions → Deploy a new function → Via Editor*, naam `vies`, de code uit `supabase/functions/vies/index.ts` plakken, *Deploy*. Daarna bij de functie *Enforce JWT verification* uitzetten (de app gebruikt de publishable key).

## Factuurnummer bij overstap

Bij de eerste start vraagt de app het laatste factuurnummer uit het oude programma en herkent de vorm: `2026-034` → `2026-035` (nieuw jaar → `2027-001`), `196061` → `196062`, `HID-2026-0012` → `HID-2026-0013`, `F0099` → `F0100`. Later aan te passen in *Ayarlar → Eski programdaki son fatura numarası*.

## Uiterlijk van de factuur

*Ayarlar → Fatura görünümü*: drie lay-outs (Klassiek, Modern met gekleurde balk, Minimaal) en drie kleurpaletten (zakelijk blauw, antraciet, bosgroen) of een eigen kleur, met een knop om een voorbeeldfactuur te bekijken.

Wijzigingen in een preset (logo, adres, kleur) komen automatisch door op toestellen die de demo/klantversie al eerder openden, zolang de gebruiker die velden zelf niet heeft veranderd.

## Accounts klaarzetten (Beheer)
In *Menü → Yönetim* tik je op een account en kies je **Hesabı hazırla**: bedrijfsgegevens, laatste factuurnummer, vaste factuurregels (★-knoppen, met eenheid) en klanten (met btw verlegd) worden in het account gezet voordat de klant inlogt. Eenmalig nodig in Supabase: `supabase/admin_prepare.sql` uitvoeren (staat ook in `schema.sql`).
