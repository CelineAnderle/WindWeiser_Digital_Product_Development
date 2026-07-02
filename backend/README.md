# WindWeiser – Backend

FastAPI-Server. Liefert echte Daten aus der **MaStR-Datenbank** (Supabase) sowie
Live-Daten von **SMARD** (deutschlandweite Erzeugung) und **Open-Meteo**
(park-spezifisches Wettermodell); einige Endpunkte sind bewusst noch statische
Mocks. Die Flutter-App spricht ausschließlich mit diesem Server.

## Starten

Voraussetzung: `backend/.env` mit gültigem `DATABASE_URL` (siehe
[`.env.example`](.env.example) und den README im Projekt-Root).

**macOS / Linux**

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn main:app --reload --port 8000
```

**Windows (PowerShell)**

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn main:app --reload --port 8000
```

- Interaktive API-Doku: <http://localhost:8000/docs>
- Health-Check: <http://localhost:8000/health>

## Zugriff aus der App

| Ziel | Basis-URL |
|------|-----------|
| Android-Emulator | `http://10.0.2.2:8000` |
| Web / Desktop | `http://localhost:8000` |

(Die App wählt das automatisch, siehe `lib/core/network/dio_client.dart`.)

## Endpunkte

| Methode | Pfad | Zweck |
|---------|------|-------|
| GET | `/health` | Statusprüfung |
| GET | `/home/summary` | Daten für den Home-Screen |
| GET | `/infos/overview` | Funfact + häufige Fragen (Infos-Tab) |
| GET | `/infos/articles/{id}` | Einzelner FAQ-Artikel |
| GET | `/windparks/hub` | Windparks-Tab (Suche, zuletzt angesehen) |
| GET | `/windparks/saved` | Gespeicherte Windparks |
| GET | `/windparks/search?q=` | Suchvorschläge (Park/Ort/PLZ) |
| GET | `/windparks/nearby?lat=&lng=` | Nächstgelegener Park (GPS) |
| GET | `/windparks/umkreis?lat=&lng=&radius_km=` | Parks im Umkreis (GPS) |
| GET | `/windparks/detail/{id}` | Detaildaten eines Windparks |
| GET | `/windparks/{id}/live` | Park-Dashboard „Live" (Erzeugung, Anlagen-Status) |
| GET | `/windparks/{id}/impact` | Park-Dashboard „Wirkung" (Gemeinde-Einnahmen, CO₂) |
| GET | `/windparks/{id}/size` | Park-Dashboard „Größe" (Maßstabsvergleich) |
| GET | `/windparks/{id}/tech` | Park-Dashboard „Technik" (Anlagentypen) |
| GET | `/analysen/hub` | Analysen-Hub (Übersicht + Dashboards) |
| GET | `/analysen/live` | Live-Erzeugung Deutschland (SMARD) |
| GET | `/analysen/ausbau` | Ausbau-Zeitstrahl |
| GET | `/analysen/buergerenergie` | Bürgerenergie-Anteil |
| GET | `/analysen/investieren` | Mit-Investieren (Bürgerprojekte) |
| GET | `/analysen/hersteller` | Hersteller-Landschaft |
| GET | `/nadeln/overview` | Nadeln-Tab (Fortschritt + Sammlungen) |
| GET | `/nadeln/bundeslaender` | Sammlung „Bundesländer" |
| GET | `/nadeln/bundesland/{id}` | Detail zu einem Bundesland |
| GET | `/nadeln/eigenschaften` | Sammlung „Eigenschaften" |
| GET | `/nadeln/momente` | Besondere Momente |
