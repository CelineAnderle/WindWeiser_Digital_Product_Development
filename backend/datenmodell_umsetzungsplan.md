# Umsetzungsplan — von der CSV zur laufenden Datenbank (Supabase)

Schritt-für-Schritt-Plan, wie aus `daten_bereinigt.csv` eine befüllte, vom Backend abfragbare
PostgreSQL-Datenbank wird. Das relationale Design aus [`datenmodell.md`](datenmodell.md) /
[`schema.sql`](schema.sql) bleibt **unverändert** — es läuft auf Supabase 1:1.

## Rahmen

- **Datenbank:** Supabase (managed PostgreSQL, EU-Region). Kein eigener Server-Admin.
- **Backend:** FastAPI, läuft beim Entwickeln **lokal**, verbindet sich über den
  Connection-String zur Supabase-DB.
- **App:** Flutter — bleibt unverändert, solange die Endpunkte die gleiche JSON-Form liefern.
- **Werkzeuge:** `pandas` (CSV bereinigen), `SQLAlchemy` + `psycopg` (DB-Zugriff).

**Kritischer Pfad:** Phase 2 (Import-Pipeline) — dort steckt die ganze Datenbereinigung.

---

## Phase 0 — Supabase aufsetzen
1. Auf supabase.com ein Projekt anlegen, **Region EU (Frankfurt)** wählen, DB-Passwort setzen
   (sicher notieren).
2. Connection-String holen: *Project Settings → Database → Connection string*. Für das lokal
   laufende FastAPI die **Session-/Direct-Connection** (Port 5432) nehmen, nicht den Transaction-
   Pooler. `sslmode=require` ist Pflicht.
3. Den String als `DATABASE_URL` in eine **`backend/.env`** schreiben (NICHT committen — in
   [`.gitignore`](.gitignore) aufnehmen).
4. `requirements.txt` ergänzen: `sqlalchemy`, `psycopg[binary]`, `pandas`, `python-dotenv`.
5. **Verify:** Im Supabase-SQL-Editor läuft `SELECT 1;`; lokal verbindet sich `psql "$DATABASE_URL"`.

## Phase 1 — Schema anlegen (nur Stammdaten)
1. Inhalt von [`schema.sql`](schema.sql) im Supabase-**SQL-Editor** ausführen. Die Gamification-/
   Nutzer-Tabellen kommen hier bewusst **noch nicht** dazu — die folgen erst in Phase 5.
2. **Verify:** Im *Table Editor* erscheinen die 6 Stammdaten-Tabellen (`anlage`, `windpark`,
   `betreiber`, `netzbetreiber`, `hersteller`, `gemeinde`), leer; die Fremdschlüssel sind angelegt.

> Wenn das Schema wachsen soll: später in **Alembic-Migrationen** überführen, statt SQL von Hand
> nachzuziehen.

## Phase 2 — Import-Pipeline — `backend/import_mastr.py`
Ein eigenständiges Skript, das die CSV bereinigt und in die DB lädt. Vier Schritte:

1. **Einlesen** — `pandas.read_csv(sep=';')`, fehlerhafte Zeilen abfangen.
   → *Verify:* 39 Spalten, ~42.532 Zeilen, Stichprobe stimmt.
2. **Bereinigen** — die Liste aus dem [Entscheidungs-Log](datenmodell_entscheidungen.md):
   Spaltenversatz, `.0`-Artefakte (`gemeindeschluessel`/`plz`), Datum `M/D/YYYY` → `date`,
   Bundesland-Müll, Enum-Werte auf die `CHECK`-Listen normalisieren, `energieträger` verwerfen.
   → *Verify:* 16 Bundesländer, keine `.0`, nur erlaubte Enum-Werte.
3. **Dimensionen extrahieren & deduplizieren** — `betreiber`/`netzbetreiber`/`gemeinde` über ihre
   echten Schlüssel; `hersteller`/`windpark` deduplizieren und Surrogat-ID vergeben (Namens-
   varianten zusammenführen). → *Verify:* distinct-Zahlen plausibel (~227 Hersteller, ~1.119
   Netzbetreiber, ~13,6k Parks).
4. **Laden in Reihenfolge** — erst alle Dimensionstabellen, dann `anlage` mit aufgelösten FKs
   (886 ohne Park → `windpark_id = NULL`). Bei ~42k Zeilen ist `COPY` (psycopg) am schnellsten.
   → *Verify:* 42.532 `anlage`-Zeilen, **keine** FK-Verletzung, Spot-Check (Windpark Kreuzstein
   hat seine Anlagen).

## Phase 3 — FastAPI an die DB anschließen
1. DB-Verbindung einrichten: Engine + Session-Dependency, `DATABASE_URL` aus `.env` lesen.
2. Die Mock-Endpunkte in [`main.py`](main.py) **schrittweise** durch echte Queries ersetzen —
   **gleiche JSON-Form beibehalten**, damit die App unverändert bleibt. Mit einem Endpunkt
   beginnen (z.B. `/windparks/detail/{id}`).
3. **Verify:** `/docs` aufrufen, Endpunkt liefert echte MaStR-Daten statt Mock.

## Phase 4 — App gegen die echte DB prüfen
1. Backend (lokal) + Supabase-DB laufen lassen, dann `& C:\dev\flutter\bin\flutter.bat run`.
2. **Verify:** Windparks-/Home-Screen lädt echte Daten ohne Fehler
   (`asyncValue.when` zeigt `data`, nicht `error`).

## Phase 5 — Ausblick (nach „fertig")
- **Zeitreihen** (SMARD/Open-Meteo): neue Tabellen + Abruf-Jobs, docken an `anlage`/`windpark`.
- **Gamification aktiv**: jetzt erst den DDL-Block aus
  [`datenmodell_gamification.md`](datenmodell_gamification.md) ausführen (die 6 App-Schicht-
  Tabellen anlegen) und befüllen; **Supabase Auth** für `app_user` nutzen (Anmeldung muss nicht
  selbst gebaut werden); Badge-Logik als Abfragen.
- **Geo/Performance**: ggf. PostGIS für Umkreissuche, Indizes nachschärfen.

---

## Sicherheit / Stolpersteine
- **`.env` mit `DATABASE_URL` niemals committen** — in `.gitignore` eintragen.
- **Direct-Connection (5432)** für das lokale FastAPI; der Transaction-Pooler (6543) macht mit
  Prepared Statements Ärger.
- Supabase Free-Tier **pausiert** das Projekt nach ~1 Woche Inaktivität → vor dem Arbeiten kurz
  im Dashboard aufwecken.
- App-seitig nichts ändern, solange die Endpunkt-JSON-Form gleich bleibt — das ist der ganze Sinn
  des mock-first-Aufbaus.
