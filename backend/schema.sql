-- WindWeiser — Datenbankschema (MaStR-Stammdaten)
-- PostgreSQL. Abgeleitet aus Daten_final.csv (40 Spalten). Konzept: siehe datenmodell.md.
-- Nur die Stammdaten-Domaene; Zeitreihen/User docken spaeter per FK an.

-- ---------------------------------------------------------------------------
-- Dimensionstabellen (zuerst, wegen Fremdschluessel-Reihenfolge)
-- ---------------------------------------------------------------------------

CREATE TABLE windpark (
    windpark_id  SERIAL PRIMARY KEY,            -- kuenstlich: MaStR hat keinen Park-Schluessel
    name         TEXT NOT NULL
);

CREATE TABLE betreiber (
    betreiber_mastr_nr  VARCHAR(20) PRIMARY KEY,  -- ABR...
    name                TEXT NOT NULL
);

CREATE TABLE netzbetreiber (
    netzbetreiber_mastr_nr  VARCHAR(20) PRIMARY KEY,  -- SNB...
    name                    TEXT NOT NULL
);

CREATE TABLE hersteller (
    hersteller_id  SERIAL PRIMARY KEY,           -- kuenstlich: kein MaStR-Schluessel in der CSV
    name           TEXT NOT NULL UNIQUE
);

CREATE TABLE gemeinde (
    gemeindeschluessel  VARCHAR(12) PRIMARY KEY, -- amtlicher Gemeindeschluessel (AGS)
    gemeinde_name       TEXT,
    ort                 TEXT,
    plz                 VARCHAR(5),
    landkreis           TEXT,
    bundesland          TEXT,
    einwohnerzahl       INT                      -- Einwohnerzahl der Gemeinde (CSV-Spalte 40, nullable)
);

-- ---------------------------------------------------------------------------
-- Faktentabelle
-- ---------------------------------------------------------------------------

CREATE TABLE anlage (
    anlage_mastr_nr               VARCHAR(20) PRIMARY KEY,   -- MaStR-Nr. der Einheit (SEE...)
    name                          TEXT,
    status                        TEXT
        CHECK (status IN ('In Betrieb', 'In Planung',
                          'Vorübergehend stillgelegt', 'Endgültig stillgelegt')),
    bruttoleistung_kw             NUMERIC(10,2),
    nettonennleistung_kw          NUMERIC(10,2),
    inbetriebnahmedatum           DATE,
    registrierungsdatum           DATE,

    -- anlagenindividuelle Geo-Daten (gemeinsame Geo-Ebene -> Tabelle gemeinde)
    breitengrad                   NUMERIC(9,6),              -- WGS84
    laengengrad                   NUMERIC(9,6),              -- WGS84
    gemarkung                     TEXT,
    flurstueck                    TEXT,

    -- Technik
    technologie                   TEXT,
    einspeisungsart               TEXT
        CHECK (einspeisungsart IN ('Volleinspeisung',
                                   'Teileinspeisung (einschließlich Eigenverbrauch)')),
    standort_typ                  TEXT
        CHECK (standort_typ IN ('Windkraft an Land', 'Windkraft auf See')),
    nabenhoehe_m                  NUMERIC(6,2),
    rotordurchmesser_m            NUMERIC(6,2),
    typenbezeichnung              TEXT,                      -- z.B. E-115
    letzte_aktualisierung         DATE,

    -- Netzanschluss
    netzbetreiberpruefung         TEXT
        CHECK (netzbetreiberpruefung IN ('Geprüft', 'In Prüfung')),
    spannungsebene                TEXT
        CHECK (spannungsebene IN ('Niederspannung (= Hausanschluss/Haushaltsstrom)',
                                  'Mittelspannung', 'Hochspannung', 'Höchstspannung',
                                  'Umspannebene Hochspannung/Mittelspannung',
                                  'Umspannebene Mittelspannung/Niederspannung')),

    -- MaStR-Referenzen ohne eigene Tabelle (in der CSV nur der Schluessel vorhanden)
    lokation_mastr_nr             VARCHAR(20),               -- SEL...
    genehmigung_mastr_nr          VARCHAR(20),               -- SGE...

    -- EEG-Anlage 1:1 eingefaltet
    eeg_mastr_nr                  VARCHAR(20),               -- EEG...
    eeg_anlagenschluessel         VARCHAR(40),
    eeg_inbetriebnahmedatum       DATE,
    eeg_installierte_leistung_kw  NUMERIC(10,2),

    -- Fremdschluessel (alle nullable: in der CSV teils leer)
    windpark_id                   INT         REFERENCES windpark(windpark_id),
    betreiber_mastr_nr            VARCHAR(20) REFERENCES betreiber(betreiber_mastr_nr),
    netzbetreiber_mastr_nr        VARCHAR(20) REFERENCES netzbetreiber(netzbetreiber_mastr_nr),
    hersteller_id                 INT         REFERENCES hersteller(hersteller_id),
    gemeindeschluessel            VARCHAR(12) REFERENCES gemeinde(gemeindeschluessel)
);

-- Indizes auf den Fremdschluesseln (haeufige App-Abfragen: Anlagen je Park/Gemeinde/...)
CREATE INDEX idx_anlage_windpark       ON anlage (windpark_id);
CREATE INDEX idx_anlage_betreiber      ON anlage (betreiber_mastr_nr);
CREATE INDEX idx_anlage_netzbetreiber  ON anlage (netzbetreiber_mastr_nr);
CREATE INDEX idx_anlage_hersteller     ON anlage (hersteller_id);
CREATE INDEX idx_anlage_gemeinde       ON anlage (gemeindeschluessel);
CREATE INDEX idx_anlage_status         ON anlage (status);

-- Hinweis: Die CHECK-Wertelisten entsprechen den tatsaechlichen MaStR-Werten aus
-- Daten_final.csv (mit Umlauten, UTF-8). Das Import-Skript (import_mastr.py) setzt
-- Werte, die nicht in diesen Listen stehen (z.B. durch Spaltenversatz verrutschte),
-- auf NULL, damit der Import nicht an den Constraints scheitert.
