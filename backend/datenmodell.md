# Datenmodell — MaStR-Stammdaten

Datenbankkonzept für das WindWeiser-Backend, abgeleitet aus dem Marktstammdaten­register-Export
(`Daten_neu/Daten_final.csv`, ~42.500 Windenergieanlagen, 40 Spalten). Modelliert ist **nur die Stammdaten-Domäne**
aus der CSV. Zeitreihen (Wetter, Erzeugung) und die App-Schicht (User, Badges, Investitionen)
sind **nicht** Teil dieses Modells — sie docken später per Fremdschlüssel an `anlage` bzw.
`windpark` an (siehe [Erweiterungspunkte](#erweiterungspunkte)).

## Grundidee

- Eine CSV-Zeile = **eine Windenergieanlage** (`anlage`). Das ist die zentrale Faktentabelle.
- Wiederkehrende Realwelt-Objekte mit eigenem MaStR-Schlüssel werden als eigene Tabellen
  ausgelagert: `betreiber`, `netzbetreiber`, `gemeinde`. `hersteller` und `windpark` bekommen
  einen künstlichen Schlüssel (haben in der CSV keinen MaStR-Schlüssel).
- Alles hängt **N:1 an der Anlage**.

## ER-Diagramm

```mermaid
erDiagram
    WINDPARK      |o--o{ ANLAGE : "umfasst"
    BETREIBER     |o--o{ ANLAGE : "betreibt"
    NETZBETREIBER |o--o{ ANLAGE : "schliesst an"
    HERSTELLER    |o--o{ ANLAGE : "fertigt"
    GEMEINDE      |o--o{ ANLAGE : "liegt in"

    ANLAGE {
        varchar anlage_mastr_nr PK "MaStR-Nr. der Einheit (SEE...)"
        varchar name "Anzeige-Name der Einheit"
        varchar status "Enum: In Betrieb / In Planung / stillgelegt"
        numeric bruttoleistung_kw
        numeric nettonennleistung_kw
        date    inbetriebnahmedatum
        date    registrierungsdatum
        numeric breitengrad "WGS84"
        numeric laengengrad "WGS84"
        varchar gemarkung
        varchar flurstueck
        varchar technologie "z.B. Horizontallaeufer"
        varchar einspeisungsart "Enum: Voll- / Teileinspeisung"
        varchar standort_typ "Enum: an Land / auf See"
        numeric nabenhoehe_m
        numeric rotordurchmesser_m
        varchar typenbezeichnung "z.B. E-115"
        date    letzte_aktualisierung
        varchar netzbetreiberpruefung "Enum"
        varchar spannungsebene "Enum: Nieder/Mittel/Hoch/Hoechst"
        varchar lokation_mastr_nr "MaStR-Ref (SEL...), kein FK"
        varchar genehmigung_mastr_nr "MaStR-Ref (SGE...), kein FK"
        varchar eeg_mastr_nr "EEG-Anlage (1:1 eingefaltet)"
        varchar eeg_anlagenschluessel
        date    eeg_inbetriebnahmedatum
        numeric eeg_installierte_leistung_kw
        int     windpark_id FK
        varchar betreiber_mastr_nr FK
        varchar netzbetreiber_mastr_nr FK
        int     hersteller_id FK
        varchar gemeindeschluessel FK
    }

    WINDPARK {
        int     windpark_id PK "kuenstlich (CSV hat keinen Schluessel)"
        varchar name "Name des Windparks"
    }

    BETREIBER {
        varchar betreiber_mastr_nr PK "MaStR-Nr. Anlagenbetreiber (ABR...)"
        varchar name
    }

    NETZBETREIBER {
        varchar netzbetreiber_mastr_nr PK "MaStR-Nr. Netzbetreiber (SNB...)"
        varchar name
    }

    HERSTELLER {
        int     hersteller_id PK "kuenstlich"
        varchar name "Hersteller der Anlage"
    }

    GEMEINDE {
        varchar gemeindeschluessel PK "amtlicher Gemeindeschluessel (AGS)"
        varchar gemeinde_name
        varchar ort
        varchar plz
        varchar landkreis
        varchar bundesland
        int     einwohnerzahl "Einwohnerzahl der Gemeinde, nullable"
    }
```

## Tabellen

### `anlage` — zentrale Faktentabelle
Eine Zeile pro Windenergieanlage. PK ist die **MaStR-Nr. der Einheit** (echter, eindeutiger
Schlüssel). Enthält alle anlagenindividuellen Werte (Leistung, Koordinaten, Nabenhöhe …),
die fünf Fremdschlüssel und — eingefaltet — die EEG-Felder.

| Besonderheit | Begründung |
|---|---|
| EEG-Felder (`eeg_*`) direkt hier | EEG-Anlage ist faktisch **1:1** zur Einheit (41.748 distinct bei 42.316) → eigene Tabelle bringt nur einen JOIN, keinen Normalisierungsgewinn. |
| `lokation_mastr_nr`, `genehmigung_mastr_nr` als reine Text-Referenz | Diese MaStR-Objekte liefern in der CSV **nur ihren Schlüssel**, kein weiteres Attribut → keine eigene (leere) Tabelle. Nummer bleibt zur Rückverfolgung ins MaStR erhalten. |
| `status`, `einspeisungsart`, `standort_typ`, `spannungsebene`, `netzbetreiberpruefung` als Enum/`CHECK` | Wenige feste Werte → `CHECK`-Constraint statt Lookup-Tabelle. |
| Alle FKs nullable | In der CSV fehlen teils Park-Name (886×), Betreiber, Netzbetreiber etc. |

### `windpark`
Gruppiert Anlagen zu einem Park. **Künstlicher Schlüssel** `windpark_id`, weil das MaStR dem
Park keinen Schlüssel gibt — nur einen Freitext-Namen. Namens-Chaos (Tippvarianten, 886 leere,
Müllwerte) wird **beim Import** bereinigt, nicht im Schema.

### `betreiber` / `netzbetreiber`
Eigene Tabellen, weil sie Name **und** echten MaStR-Schlüssel haben und sich stark wiederholen
(ein Netzbetreiber deckt bis zu 5.657 Anlagen, ein Betreiber bis zu 307).

### `hersteller`
Reine Lookup-Liste (~227 Einträge). Künstlicher `hersteller_id`, da kein MaStR-Schlüssel.
`typenbezeichnung` bleibt an der Anlage (uneinheitlicher Freitext, kein Modell-Katalog).

### `gemeinde`
Halb-normalisierte Geo-Tabelle, PK = **amtlicher Gemeindeschlüssel (AGS)**. Räumt die
wiederholten Bundesland-/Landkreis-Angaben auf und nutzt einen echten amtlichen Schlüssel.
Anlagenindividuelle Geo-Daten (Koordinaten, Gemarkung, Flurstück) bleiben an der `anlage`.
Die `einwohnerzahl` (CSV-Spalte 40) ist ebenfalls eine Gemeinde-Eigenschaft (gleich für alle
Anlagen der Gemeinde) und liegt daher hier, nicht an der Anlage.

> Hinweis: `plz`/`ort` liegen hier auf Gemeinde-Ebene. Da eine Gemeinde mehrere PLZ haben kann,
> ist das eine bewusste Vereinfachung. Wenn adressgenaue PLZ gebraucht wird, gehören die zwei
> Felder an die `anlage`.

## Kardinalitäten (aus den Daten belegt)

| Beziehung | distinct Werte | Kardinalität |
|---|---|---|
| `anlage` → `netzbetreiber` | 441 | N:1 (max. 5.657 Anlagen/Netzbetreiber) |
| `anlage` → `betreiber` | 12.479 | N:1 |
| `anlage` → `gemeinde` | — | N:1 |
| `anlage` → `hersteller` | 227 | N:1 |
| `anlage` → `windpark` | 13.635 Namen | N:1 (0..1, da 886 ohne Park) |
| EEG-Anlage ↔ Einheit | 41.748 / 42.316 | ~1:1 → eingefaltet |

## Import-Hinweise (Datenqualität)

Beim Laden der CSV vor dem Insert zu bereinigen:
- **Spaltenversatz**: einige Zeilen haben verrutschte Werte (z.B. „WEA 4" unter Energieträger,
  Park-Namen unter „Land/See") — vermutlich nicht-escapte `;` in Freitextfeldern.
- **Bundesland**: 22 statt 16 Werte. „Ausschließliche Wirtschaftszone" ist legitim (Offshore/EEZ);
  echter Müll sind nur die numerischen Werte (`2000`, `3300`, `2350`) → bereinigen.
- **Windpark-Name**: Tippvarianten zusammenführen (z.B. „Rothenmeer"/„Rothemeer"), leere
  Namen → kein Park (FK NULL).
- **Einwohnerzahl Gemeinde** (Spalte 40): 2.901 Werte leer → `NULL`; 146 Gemeinden tragen beim
  selben AGS abweichende Werte → beim Import **einen** Wert je Gemeinde wählen (z.B. den nicht-leeren).
- **Gemeindeschlüssel/PLZ**: in `Daten_final.csv` bereits sauber (kein `.0`-Artefakt mehr).
- **Datumsfelder** liegen als `M/D/YYYY` vor → nach `DATE` parsen.
- **Enum-Werte** vor dem Insert gegen die erlaubten `CHECK`-Werte prüfen (siehe `schema.sql`).
- `energietraeger` (konstant „Wind") wird **nicht** importiert.

## Erweiterungspunkte

Wenn das Backend später über die Stammdaten hinauswächst, docken neue Tabellen hier an:
- **Zeitreihen** (Wetter/Erzeugung aus Open-Meteo, SMARD): neue Tabelle mit FK auf `anlage`
  bzw. `windpark` + Zeitstempel.
- **App-/Gamification-Schicht** (User, Badges, Investitionen): eigene Tabellen, die `windpark`
  referenzieren.

Beide ändern dieses Modell **nicht** — sie erweitern es nur.

Vollständiges SQL-Schema: [`schema.sql`](schema.sql).
