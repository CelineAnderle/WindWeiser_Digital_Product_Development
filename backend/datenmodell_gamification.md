# Datenmodell-Erweiterung — Nutzer & Gamification

Zeigt, wie das [Stammdaten-Modell](datenmodell.md) um eine **Nutzer-Schicht** und das
**Gamification-Feature** (Badges, gespeicherte Parks, Level) erweitert wird.

**Leitprinzip:** Diese Erweiterung ändert die bestehenden 6 Stammdaten-Tabellen **nicht**.
Die neuen Tabellen docken ausschließlich per Fremdschlüssel an `windpark` an; für die
Badge-Logik werden `anlage`/`gemeinde` nur **gelesen**. Stammdaten (Technik) und Nutzerdaten
(Mensch) bleiben sauber getrennt.

Abgeleitet aus dem, was die App heute schon anzeigt (`main.py`): Badges mit `earned`-Status,
Freischaltdatum und verknüpftem Park, „gespeicherte Windparks", `windparksDiscovered` sowie
das Level (`Level 3 · Botschafter`).

## ER-Diagramm (Erweiterung)

`WINDPARK` ist hier nur als **bestehende** Anker-Tabelle dargestellt (grau gedacht) — neu sind
die fünf Tabellen darum herum.

```mermaid
erDiagram
    APP_USER ||--o{ USER_BADGE : "erhaelt"
    BADGE    ||--o{ USER_BADGE : "vergeben als"
    APP_USER ||--o{ GESPEICHERTER_WINDPARK : "speichert"
    WINDPARK ||--o{ GESPEICHERTER_WINDPARK : "gespeichert von"
    APP_USER ||--o{ PARK_BESUCH : "besucht"
    WINDPARK ||--o{ PARK_BESUCH : "besucht von"
    LEVEL    |o--o{ APP_USER : "stuft ein"
    WINDPARK |o..o{ USER_BADGE : "verknuepft mit"

    APP_USER {
        int     user_id PK
        string  anzeigename
        string  email UK
        datetime erstellt_am
        int     level_id FK "abgeleitet aus Badge-Anzahl"
    }
    LEVEL {
        int     level_id PK
        int     stufe "z.B. 3"
        string  bezeichnung "z.B. Botschafter"
        int     min_badges "Schwelle zum Erreichen"
    }
    BADGE {
        string  badge_id PK "Slug, z.B. erstes-windrad"
        string  titel
        string  untertitel
        string  beschreibung
        string  farbe
    }
    USER_BADGE {
        int     user_id PK, FK
        string  badge_id PK, FK
        datetime freigeschaltet_am
        int     windpark_id FK "linkedPark, nullable"
    }
    GESPEICHERTER_WINDPARK {
        int     user_id PK, FK
        int     windpark_id PK, FK
        datetime gespeichert_am
    }
    PARK_BESUCH {
        int     besuch_id PK
        int     user_id FK
        int     windpark_id FK
        datetime besucht_am
    }

    WINDPARK {
        int     windpark_id PK "bestehend"
    }
```

## Tabellen

| Tabelle | Zweck | Schlüssel |
|---|---|---|
| **`app_user`** | App-Nutzer (Name „Lina" im Home-Screen). `user` ist in PostgreSQL ein reserviertes Wort → `app_user`. | `user_id` (künstlich) |
| **`level`** | Lookup für die Stufen (`Level 3 · Botschafter`). Mappt Badge-Anzahl auf Bezeichnung. | `level_id` |
| **`badge`** | Katalog **aller** Badges (titel, untertitel, beschreibung, farbe). Statisch, unabhängig vom Nutzer. | `badge_id` (Slug) |
| **`user_badge`** | **M:N-Verknüpfung** Nutzer ↔ Badge = die *freigeschalteten* Badges. Trägt `freigeschaltet_am` und den optional verknüpften Park (`linkedPark`). | zusammengesetzt (`user_id`, `badge_id`) |
| **`gespeicherter_windpark`** | **M:N** Nutzer ↔ Windpark = die gemerkten Parks (`savedCount`, Herz-Symbol). | zusammengesetzt (`user_id`, `windpark_id`) |
| **`park_besuch`** | Eine Zeile **pro Besuch** (nicht pro Park) — Basis für `windparksDiscovered` und zähl-basierte Badges. | `besuch_id` (künstlich) |

Warum `park_besuch` eine Zeile *pro Besuch* statt eines Zählers: Badges wie „Stammbesucher
(3× selber Park)" brauchen die Einzelbesuche zum Zählen. Ein bloßer Counter ginge auch, verliert
aber Zeitpunkt und Verlauf.

## Wie die Badges auf Abfragen abbilden

Der Clou: Die Badge-Bedingungen aus der App lassen sich **direkt** aus diesen Tabellen +
den Stammdaten berechnen — ohne die Logik fest zu verdrahten.

| Badge (aus `main.py`) | Bedingung als Abfrage |
|---|---|
| „Sammler · 5 Parks gespeichert" | `COUNT(gespeicherter_windpark) ≥ 5` je Nutzer |
| „Stammbesucher · 3× selber Park" | `COUNT(park_besuch) ≥ 3` je (Nutzer, Windpark) |
| „Reiseführer · 3 Bundesländer" | `COUNT(DISTINCT gemeinde.bundesland) ≥ 3` über `park_besuch → windpark → anlage → gemeinde` |
| „Hoch hinaus · Nabe > 100 m" | besuchter Park hat eine `anlage` mit `nabenhoehe_m > 100` |
| „Großpark-Fan · > 20 Anlagen" | besuchter Park hat `COUNT(anlage) > 20` |
| „Nordlicht · Offshore-Park" | besuchter Park hat `anlage.standort_typ = 'Windkraft auf See'` |

Das `earned`-Flag und `unlockedLabel` der API kommen damit aus `user_badge`
(`freigeschaltet_am` gesetzt ⇒ `earned = true`), statt wie im Mock fest im Code zu stehen.

## SQL — Erweiterung (PostgreSQL)

Ergänzt [`schema.sql`](schema.sql); setzt die dortige Tabelle `windpark` voraus.

```sql
CREATE TABLE level (
    level_id     SERIAL PRIMARY KEY,
    stufe        INT  NOT NULL,
    bezeichnung  TEXT NOT NULL,        -- z.B. 'Botschafter'
    min_badges   INT  NOT NULL         -- ab so vielen Badges erreicht
);

CREATE TABLE app_user (               -- 'user' ist in PostgreSQL reserviert
    user_id      SERIAL PRIMARY KEY,
    anzeigename  TEXT NOT NULL,
    email        TEXT UNIQUE,
    erstellt_am  TIMESTAMP NOT NULL DEFAULT now(),
    level_id     INT REFERENCES level(level_id)
);

CREATE TABLE badge (                  -- Katalog aller Badges (nutzerunabhaengig)
    badge_id     TEXT PRIMARY KEY,     -- Slug, z.B. 'erstes-windrad'
    titel        TEXT NOT NULL,
    untertitel   TEXT,
    beschreibung TEXT,
    farbe        TEXT
);

CREATE TABLE user_badge (             -- M:N: welcher Nutzer welches Badge erreicht hat
    user_id           INT  NOT NULL REFERENCES app_user(user_id),
    badge_id          TEXT NOT NULL REFERENCES badge(badge_id),
    freigeschaltet_am TIMESTAMP NOT NULL DEFAULT now(),
    windpark_id       INT  REFERENCES windpark(windpark_id),   -- linkedPark, optional
    PRIMARY KEY (user_id, badge_id)
);

CREATE TABLE gespeicherter_windpark ( -- M:N: gemerkte Parks
    user_id        INT NOT NULL REFERENCES app_user(user_id),
    windpark_id    INT NOT NULL REFERENCES windpark(windpark_id),
    gespeichert_am TIMESTAMP NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, windpark_id)
);

CREATE TABLE park_besuch (            -- eine Zeile pro Besuch (fuer Zaehl-Badges)
    besuch_id    SERIAL PRIMARY KEY,
    user_id      INT NOT NULL REFERENCES app_user(user_id),
    windpark_id  INT NOT NULL REFERENCES windpark(windpark_id),
    besucht_am   TIMESTAMP NOT NULL DEFAULT now()
);

CREATE INDEX idx_user_badge_user    ON user_badge (user_id);
CREATE INDEX idx_gespeichert_user   ON gespeicherter_windpark (user_id);
CREATE INDEX idx_besuch_user_park   ON park_besuch (user_id, windpark_id);
```

## Bewusst weggelassen

- **Regionsbezug des Nutzers** (`heimat_gemeindeschluessel` → `gemeinde`): nur nötig, falls der
  Filter „In meiner Region" / die Entfernungsanzeige serverseitig laufen soll. Dann eine
  nullable FK-Spalte auf `app_user` ergänzen — kein neues Tabellen-Design.
- **Investieren/Bürgerenergie**: eigenes Feature, keine Gamification → separates Modell, wenn
  benötigt.
- **Auth/Passwörter, Sessions**: gehören in die Authentifizierungs-Schicht, nicht ins Datenmodell.
