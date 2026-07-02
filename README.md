# WindWeiser

**WindWeiser** ist eine Flutter-App, die die **Akzeptanz von Windparks** in der
Bevölkerung steigern soll, indem sie Windkraft transparent, lokal und
nachvollziehbar macht. Sie zeigt echte Anlagen aus dem
**Marktstammdatenregister (MaStR)** sowie Live-Stromdaten und ordnet sie
verständlich ein.

> Studienprojekt der Universität Leipzig. Die App ist durchgängig
> deutschsprachig.

## Features im Überblick

Fünf Tabs über eine persistente Navi-Leiste:

- **Start** — Begrüßung, Tagesüberblick „Windkraft Deutschland heute",
  Schnellzugriff-Kacheln, Funfact des Tages.
- **Windparks** — Park per **GPS-Umkreissuche** oder **manueller Suche**
  (Ort/PLZ/Name) finden. **Park-Dashboard** mit vier Tabs:
  - *Live* — hochgerechnete aktuelle Erzeugung (Wettermodell)
  - *Wirkung* — §6-EEG-Einnahmen für die Gemeinde, CO₂-Ersparnis
  - *Größe* — Maßstabsvergleich mit bekannten Bauwerken
  - *Technik* — Anlagentypen, Hersteller, Leistung

  Dazu: gespeicherte Parks und **Datenqualität melden** (Bürger-Hinweise auf
  fehlende/falsche Einträge).
- **Analysen** — bundesweite Dashboards: Live-Erzeugung, Ausbau-Zeitstrahl,
  Bürgerenergie-Anteil, Mit-Investieren, Hersteller-Landschaft.
- **Infos & Funfacts** — FAQ-Artikel (Mythen · Technik · Natur · Wirtschaft) mit
  Quellenangaben, plus Funfacts.
- **Windnadeln** — spielerische Sammlung („Windnadeln"): Sammlungen, Bundesländer,
  Eigenschaften, besondere Momente.

## Verwendete Technologien

**Frontend (Flutter / Dart)**
- **Riverpod** (State-Management), **go_router** (Navigation, persistente Tabs),
  **dio** (HTTP), **flutter_svg** (Figma-SVGs), **geolocator** (GPS),
  **shared_preferences** (lokale Persistenz), **url_launcher**.
- Eigene Diagramm-Widgets (CustomPainter + Widget-Komposition) — keine externe
  Chart-Library.

**Backend (Python)**
- **FastAPI** + **uvicorn**, **SQLAlchemy** (synchron), **psycopg**
  (PostgreSQL-Treiber), **httpx**, **python-dotenv**, **pandas** (Daten-Import).

**Daten & externe Quellen**
- **Supabase** (PostgreSQL, ~42.500 MaStR-Anlagen) als Datenbank.
- **SMARD** (Bundesnetzagentur) für die deutschlandweite Live-Stromerzeugung.
- **Open-Meteo** für die park-spezifische Erzeugungs-Hochrechnung.

**Plattformen:** primär **Android** (Emulator); Web läuft ebenfalls.

## Architektur

```
Flutter-App  ──HTTP──►  FastAPI-Backend  ──SQL──►  Supabase (PostgreSQL)
  (lib/)                  (backend/)                 ~42.500 MaStR-Anlagen
                             │
                             ├── SMARD-API   (Live-Erzeugung Deutschland)
                             └── Open-Meteo  (Wetter → park-spezifische Live-Erzeugung)
```


Die App spricht **ausschließlich** mit dem Backend — es liegen **keine**
API-Keys oder DB-Zugangsdaten in der App. Zugangsdaten liegen serverseitig in
`backend/.env` (wird **nicht** geteilt). Der Wechsel von Mock- auf Echtdaten
passiert nur im Backend, nicht in der App.

## Projektstruktur

```
lib/                     Flutter-App
  core/                  Theme, Router, Netzwerk (dio), geteilte Widgets
  features/<feature>/    je Feature: data/ (Models + Repository)
                                     presentation/ (Screens, Providers, Widgets)
backend/
  main.py                FastAPI-Endpunkte (DB-Queries + einige Mocks)
  db.py                  DB-Engine (liest DATABASE_URL aus .env)
  smard.py               SMARD-Live-Daten
  wetter.py              Open-Meteo → park-spezifische Erzeugung
  schema.sql             PostgreSQL-Schema
  import_mastr.py        CSV → DB Import
  datenmodell*.md        Datenmodell, Entscheidungen, Umsetzungsplan
  .env.example           Vorlage für die DB-Verbindung (.env wird nicht geteilt)
```

## Voraussetzungen

- **Flutter** 3.44+ (Dart 3.12+) — getestet mit 3.44.2
- **Python** 3.12+
- **Supabase-Zugang:** `DATABASE_URL`

---

## Schnellstart

Es braucht **zwei Terminals**: eines fürs **Backend**, eines für die **App**. Das
Backend muss laufen, damit die App Daten lädt.

### 1. Backend starten

Der einzige echte Unterschied zwischen den Betriebssystemen ist das **Anlegen
und Aktivieren der virtuellen Umgebung** sowie das Kopieren der `.env`.

**macOS / Linux**

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env          # danach .env öffnen und DATABASE_URL eintragen
uvicorn main:app --reload --port 8000
```

**Windows (PowerShell)**

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
copy .env.example .env        # danach .env öffnen und DATABASE_URL eintragen
uvicorn main:app --reload --port 8000
```

> **`.env` füllen:** `DATABASE_URL` mit dem Supabase-Connection-String
> (Dashboard → *Connect* → **Session pooler**, Port **5432**). Zur IPv6-Falle
> siehe [Troubleshooting](#troubleshooting).

**Check:** <http://localhost:8000/docs> zeigt alle Endpunkte;
<http://localhost:8000/windparks/search?q=borkum> liefert echte Parks als JSON.

### 2. App starten

Im **zweiten** Terminal (in der Projekt-Wurzel, nicht in `backend/`):

```bash
flutter pub get
flutter run -d chrome      # am einfachsten (Browser); oder: flutter run (Android-Emulator)
```

Die Backend-Adresse wählt die App automatisch: `localhost:8000` (Web/Desktop)
bzw. `10.0.2.2:8000` (Android-Emulator) — keine Konfiguration nötig, solange das
Backend auf Port 8000 läuft.

> Falls `flutter` nicht im PATH ist, den vollen Pfad verwenden — z.B.
> Windows: `& C:\dev\flutter\bin\flutter.bat run -d chrome`,
> macOS/Linux: `~/development/flutter/bin/flutter run -d chrome`.

---


## Troubleshooting

- **`failed to resolve host db.<ref>.supabase.co`** — Die **direkte**
  Supabase-Verbindung (`db.<ref>.supabase.co:5432`) ist **IPv6-only** und
  schlägt auf Rechnern ohne funktionierendes IPv6 fehl. Lösung: den
  **Session-Pooler**-String verwenden (Dashboard → *Connect* → *Session
  pooler*): Host `...pooler.supabase.com`, Port **5432**, Nutzer
  `postgres.<ref>` — dieser ist IPv4-kompatibel. **Nicht** den
  Transaction-Pooler (Port 6543) nehmen.
- **`.env`-Änderung wirkt nicht** — `uvicorn --reload` überwacht nur
  `.py`-Dateien. Nach dem Ändern der `.env` das Backend **neu starten**.
- **App zeigt alte/keine Daten** — läuft das Backend? Nach Backend-Änderungen
  ggf. neu starten und im Screen neu laden.
- **`Port 8000 already in use`** — ein alter `uvicorn` läuft noch: beenden oder
  `--port 8001` (dann greift die automatische Adresswahl der App nicht mehr —
  Port 8000 bevorzugen).
- **Supabase Free-Tier** pausiert nach ~1 Woche Inaktivität → im Dashboard kurz
  aufwecken, dann läuft die DB wieder.
- **`flutter` nicht gefunden** — den vollen Pfad zur `flutter`/`flutter.bat`
  verwenden.

---

## KI-Nutzung & Transparenz

Bei der Entwicklung dieses Projekts wurde KI-Unterstützung eingesetzt. Der Transparenz halber offengelegt, wofür:

- **Code-Kommentare** — Formulierung und Ergänzung erklärender Kommentare.
- **Code-Überarbeitung** — Refactoring, Bugfixes und Anpassungen
- **Dokumentation** — Mitarbeit an README, Datenmodell-Beschreibungen und
  Setup-Anleitungen.
- **Debugging & Recherche** — Fehlersuche und Einordnung von Fachfragen.
---

Vollständige Endpunkt-Übersicht des Backends: [`backend/README.md`](backend/README.md).
