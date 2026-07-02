# Designentscheidungen — Datenmodell

Begründung der Entscheidungen hinter dem WindWeiser-Datenmodell. Das Modell selbst steht in
[`datenmodell.md`](datenmodell.md) (Stammdaten) und [`datenmodell_gamification.md`](datenmodell_gamification.md)
(Erweiterung); das SQL in [`schema.sql`](schema.sql).

Grundlage ist der MaStR-Export `daten_bereinigt.csv`: **42.532 Zeilen = je eine
Windenergieanlage**, 39 Spalten.

## Überblick

| # | Entscheidung | Gewählt | Kern-Begründung |
|---|---|---|---|
| 1 | Scope | nur CSV-Stammdaten | konkret aus den Daten ableitbar; Zeitreihen/User später |
| 2 | Normalisierung | mehrere Tabellen statt flach | MaStR liefert eigene Schlüssel; vermeidet Redundanz |
| 3 | Windpark-Schlüssel | eigene Tabelle, künstliche ID | MaStR gibt dem Park keinen Schlüssel, nur Freitext-Name |
| 4 | Geo-Daten | halb-normalisiert (`gemeinde` per AGS) | AGS ist echter amtlicher Schlüssel; räumt Redundanz auf |
| 5 | Hersteller | Lookup-Tabelle | wiederholt sich stark; nur 227 Werte |
| 6 | EEG-Anlage | 1:1 in `anlage` eingefaltet | echte 1:1-Beziehung → eigene Tabelle bringt nur JOIN |
| 7 | Lokation / Genehmigung | nur MaStR-Nr. als Attribut | in der CSV kein weiteres Feld → keine leere Tabelle |
| 8 | Kategoriale Felder | Enum / `CHECK` | 2–4 feste Werte → Lookup-Tabelle wäre Über-Normalisierung |
| 9 | `energieträger` | weggelassen | konstant „Wind", kein Informationswert |
| 10 | Nutzer / Gamification | getrennte Schicht, dockt an `windpark` | Technik- und Nutzerdaten sauber trennen |

---

## 1 — Scope: nur die Stammdaten-Domäne

**Optionen:** (A) nur die MaStR-Stammdaten aus der CSV · (B) zusätzlich Zeitreihen
(Wetter/Erzeugung) und die App-/Gamification-Schicht.

**Gewählt: (A).** Die CSV ist ein statisches Standbild der Anlagen — daraus lässt sich ein
vollständiges, belastbares Modell ableiten. Zeitreihen und Nutzerdaten stehen **nicht** in der
CSV; sie jetzt mitzumodellieren hieße, Tabellen zu erfinden, deren Felder noch nicht feststehen.
Sie sind als Erweiterungspunkte vermerkt und docken später per FK an `anlage`/`windpark` an.

## 2 — Normalisierung statt einer flachen Tabelle

**Optionen:** (A) eine flache Tabelle mit allen 39 Spalten · (B) Aufteilung in mehrere Tabellen.

**Gewählt: (B).** Eine flache Tabelle würde dieselben Angaben massiv wiederholen (Park-/Betreiber-
Daten ~3× pro Park, „ENERCON GmbH" tausendfach). Entscheidend: Das MaStR liefert für die meisten
dieser Objekte **schon eigene Schlüssel** mit — quasi eine Einladung, sie auszulagern. Eine Zeile
bleibt = eine Anlage; alles andere wird N:1 verknüpft.

## 3 — Windpark mit künstlichem Schlüssel

**Optionen:** (A) eigene Tabelle mit künstlicher `windpark_id` · (B) Park über die Lokation
ableiten · (C) Park-Name nur als Attribut der Anlage.

**Gewählt: (A).** Der Windpark ist die zentrale Entität der App, aber das MaStR gibt ihm **keinen
Schlüssel** — nur einen Freitext-Namen, der schmutzig ist (886 Anlagen ohne Namen, Tippvarianten
wie „Rothenmeer"/„Rothemeer", Müllwerte). Eine künstliche `windpark_id` löst das sauber; die
Datenqualität wird **beim Import** bereinigt, nicht im Schema.

## 4 — Geo-Daten halb-normalisiert

**Optionen:** (A) `gemeinde`-Tabelle mit AGS als PK · (B) volle Hierarchie Bundesland→Landkreis→
Gemeinde (3NF) · (C) alle Geo-Spalten flach an der Anlage.

**Gewählt: (A).** Der `Gemeindeschlüssel` ist ein **echter amtlicher Schlüssel (AGS)** und damit
ein sauberer natürlicher PK; Bundesland/Landkreis folgen daraus, das räumt nebenbei den
„22-Bundesländer"-Müll auf. Volle 3NF (B) wäre für 16 Bundesländer + ~400 Kreise Overkill — die
Hierarchie steckt schon im AGS. Anlagenindividuelle Geo-Daten (Koordinaten, Gemarkung,
Flurstück) bleiben an der `anlage`.

## 5 — Hersteller als Lookup-Tabelle

**Optionen:** (A) `hersteller`-Lookup, Typ bleibt an der Anlage · (B) `anlagentyp`-Katalog
(Hersteller+Typ) · (C) Hersteller als Text an der Anlage.

**Gewählt: (A).** Nur 227 Hersteller, die sich stark wiederholen → saubere Deduplizierung als
Lookup. Ein voller Modell-Katalog (B) wäre nur sinnvoll mit gepflegten Modell-Eigenschaften; die
`typenbezeichnung` ist aber uneinheitlicher Freitext → mehr Pflegeaufwand als Nutzen. Nabenhöhe
und Rotordurchmesser gehören ohnehin zur **einzelnen Anlage** (gleicher Typ, andere Nabenhöhe).

## 6 — EEG-Anlage in die Anlage einfalten

**Optionen:** (A) eigene `eeg_anlage`-Tabelle (1:1) · (B) EEG-Felder als Spalten der Anlage.

**Gewählt: (B).** Die EEG-Anlage ist faktisch **1:1** zur Einheit (41.748 distinct bei 42.316).
Bei einer echten 1:1-Beziehung bringt eine eigene Tabelle keinen Normalisierungsgewinn, nur einen
zusätzlichen JOIN. Die 3–4 EEG-Felder + die EEG-MaStR-Nr. werden Attribute der `anlage`.

## 7 — Lokation & Genehmigung nur als Referenz-Nummer

**Optionen:** (A) eigene (dünne) Tabellen · (B) nur die MaStR-Nr. als Text-Attribut der Anlage.

**Gewählt: (B).** In der CSV haben Lokation (SEL…) und Genehmigung (SGE…) **nur ihren Schlüssel**,
kein weiteres Attribut. Eine Tabelle, die nur aus ihrem PK besteht, ist eine spekulative
Abstraktion ohne Mehrwert — die Gruppierungsfunktion deckt der `windpark` ab. Die Nummern bleiben
zur Rückverfolgung ins MaStR an der Anlage. Falls das reale Backend später echte Felder nachliefert
(z.B. Genehmigungsdatum), wird **dann** eine Tabelle daraus.

## 8 — Kategoriale Felder als Enum/`CHECK`

**Optionen:** (A) Text-/Enum-Spalten mit `CHECK`-Constraint · (B) je eine Lookup-Tabelle.

**Gewählt: (A).** Felder wie `status`, `standort_typ`, `spannungsebene` haben nur 2–4 feste Werte.
Eine eigene Lookup-Tabelle dafür wäre klassische Über-Normalisierung; ein `CHECK`-Constraint gibt
dieselbe „nur erlaubte Werte"-Garantie ohne Extra-Tabelle und hält das Diagramm lesbar.

## 9 — `energieträger` weglassen

Die Spalte ist konstant „Wind" (alle Zeilen) → kein Informationswert, wird nicht importiert.

## 10 — Nutzer & Gamification als getrennte Schicht

**Gewählt:** eigene Tabellen (`app_user`, `badge`, `user_badge`, `gespeicherter_windpark`,
`park_besuch`, `level`), die **nur per FK an `windpark`** andocken und die Stammdaten nicht
anfassen. Technik-Stammdaten (Mensch-unabhängig) und Nutzer-/Spieldaten bleiben sauber getrennt;
Badge-Bedingungen werden als Abfragen über beide Schichten berechnet statt im Code verdrahtet.
Details in [`datenmodell_gamification.md`](datenmodell_gamification.md).

---

## Querschnitt: Datenqualität wird beim Import gelöst, nicht im Schema

Wiederkehrendes Prinzip aller Entscheidungen: Das Schema bleibt sauber, die schmutzige Realität der
CSV wird beim **Import** bereinigt. Konkret zu behandeln:

- **Spaltenversatz** in einigen Zeilen (nicht-escapte `;` in Freitextfeldern)
- **22 statt 16 Bundesländer** (Tippfehler/Müll)
- **Windpark-Namensvarianten** zusammenführen, 886 leere → kein Park
- **Float-Artefakte** (`.0`) bei `gemeindeschluessel`/`plz`
- **Datumsformat** `M/D/YYYY` → `DATE`
- **Enum-Werte** gegen die `CHECK`-Listen prüfen/normalisieren
