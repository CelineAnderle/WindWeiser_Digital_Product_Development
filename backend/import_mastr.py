"""WindWeiser - Import der MaStR-Stammdaten (Daten_final.csv) in die Datenbank.

Liest die flache CSV, bereinigt sie, teilt sie in die 6 Stammdaten-Tabellen auf
(loest die Fremdschluessel auf) und schreibt sie in die per schema.sql angelegte DB.

Voraussetzungen:
    pip install pandas sqlalchemy "psycopg[binary]" python-dotenv
    backend/.env enthaelt:
        DATABASE_URL=postgresql://postgres:<pw>@<host>:5432/postgres
    Das Schema (schema.sql) ist bereits in der DB angelegt (Tabellen leer).

Lauf:
    cd backend
    python import_mastr.py
"""

import os

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine

CSV_PATH = r"D:\Uni_Leipzig\2_Semester\DPD\Daten\Second_Try\Daten_neu\Daten_final.csv"

# Deutsche CSV-Spalten -> Schema-Spalten. Nicht gelistete Spalten (Energietraeger)
# werden verworfen.
RENAME = {
    "MaStR-Nr. der Einheit": "anlage_mastr_nr",
    "Anzeige-Name der Einheit": "name",
    "Betriebs-Status": "status",
    "Bruttoleistung der Einheit": "bruttoleistung_kw",
    "Nettonennleistung der Einheit": "nettonennleistung_kw",
    "Inbetriebnahmedatum der Einheit": "inbetriebnahmedatum",
    "Registrierungsdatum der Einheit": "registrierungsdatum",
    "Bundesland": "bundesland",
    "Postleitzahl": "plz",
    "Ort": "ort",
    "Gemarkung": "gemarkung",
    "Flurstück": "flurstueck",
    "Gemeindeschlüssel": "gemeindeschluessel",
    "Gemeinde": "gemeinde_name",
    "Landkreis": "landkreis",
    "Koordinate: Breitengrad (WGS84)": "breitengrad",
    "Koordinate: Längengrad (WGS84)": "laengengrad",
    "Technologie der Stromerzeugung": "technologie",
    "Volleinspeisung oder Teileinspeisung": "einspeisungsart",
    "Name des Windparks": "windpark_name",
    "Wind an Land oder auf See": "standort_typ",
    "Nabenhöhe der Windenergieanlage": "nabenhoehe_m",
    "Rotordurchmesser der Windenergieanlage": "rotordurchmesser_m",
    "Hersteller der Windenergieanlage": "hersteller_name",
    "Typenbezeichnung": "typenbezeichnung",
    "Letzte Aktualisierung": "letzte_aktualisierung",
    "Name des Anlagenbetreibers (nur Org.)": "betreiber_name",
    "MaStR-Nr. des Anlagenbetreibers": "betreiber_mastr_nr",
    "MaStR-Nr. der Genehmigung": "genehmigung_mastr_nr",
    "Name des Anschluss-Netzbetreibers": "netzbetreiber_name",
    "MaStR-Nr. des Anschluss-Netzbetreibers": "netzbetreiber_mastr_nr",
    "Netzbetreiberprüfung": "netzbetreiberpruefung",
    "Spannungsebene": "spannungsebene",
    "MaStR-Nr. der Lokation": "lokation_mastr_nr",
    "MaStR-Nr. der EEG-Anlage": "eeg_mastr_nr",
    "EEG-Anlagenschlüssel": "eeg_anlagenschluessel",
    "Inbetriebnahmedatum der EEG-Anlage": "eeg_inbetriebnahmedatum",
    "Installierte Leistung der EEG-Anlage": "eeg_installierte_leistung_kw",
    "Einwohnerzahl Gemeinde": "einwohnerzahl",
}

# Erlaubte Enum-Werte (muessen mit den CHECK-Constraints in schema.sql uebereinstimmen).
ENUMS = {
    "status": {"In Betrieb", "In Planung",
               "Vorübergehend stillgelegt", "Endgültig stillgelegt"},
    "einspeisungsart": {"Volleinspeisung",
                        "Teileinspeisung (einschließlich Eigenverbrauch)"},
    "standort_typ": {"Windkraft an Land", "Windkraft auf See"},
    "netzbetreiberpruefung": {"Geprüft", "In Prüfung"},
    "spannungsebene": {"Niederspannung (= Hausanschluss/Haushaltsstrom)",
                       "Mittelspannung", "Hochspannung", "Höchstspannung",
                       "Umspannebene Hochspannung/Mittelspannung",
                       "Umspannebene Mittelspannung/Niederspannung"},
}

DATE_COLS = ["inbetriebnahmedatum", "registrierungsdatum",
             "letzte_aktualisierung", "eeg_inbetriebnahmedatum"]
NUM_COLS = ["bruttoleistung_kw", "nettonennleistung_kw", "breitengrad",
            "laengengrad", "nabenhoehe_m", "rotordurchmesser_m",
            "eeg_installierte_leistung_kw"]

ANLAGE_COLS = [
    "anlage_mastr_nr", "name", "status", "bruttoleistung_kw",
    "nettonennleistung_kw", "inbetriebnahmedatum", "registrierungsdatum",
    "breitengrad", "laengengrad", "gemarkung", "flurstueck", "technologie",
    "einspeisungsart", "standort_typ", "nabenhoehe_m", "rotordurchmesser_m",
    "typenbezeichnung", "letzte_aktualisierung", "netzbetreiberpruefung",
    "spannungsebene", "lokation_mastr_nr", "genehmigung_mastr_nr",
    "eeg_mastr_nr", "eeg_anlagenschluessel", "eeg_inbetriebnahmedatum",
    "eeg_installierte_leistung_kw", "windpark_id", "betreiber_mastr_nr",
    "netzbetreiber_mastr_nr", "hersteller_id", "gemeindeschluessel",
]


def to_num(s):
    """Deutsches Zahlenformat -> float (Punkt=Tausender weg, Komma=Dezimalpunkt)."""
    return pd.to_numeric(
        s.fillna("").str.replace(".", "", regex=False).str.replace(",", ".", regex=False),
        errors="coerce",
    )


def clean(df):
    df = df.apply(lambda c: c.str.strip()).replace("", pd.NA)

    for c in DATE_COLS:
        df[c] = pd.to_datetime(df[c], format="%m/%d/%Y", errors="coerce").dt.date
    for c in NUM_COLS:
        df[c] = to_num(df[c])
    df["einwohnerzahl"] = to_num(df["einwohnerzahl"]).astype("Int64")

    # Werte ausserhalb der erlaubten Enum-Liste (z.B. durch Spaltenversatz) -> NULL
    for c, allowed in ENUMS.items():
        df[c] = df[c].where(df[c].isin(allowed))

    # Manche Anlagen listen mehrere Netzbetreiber in einer Zelle (";"-getrennt)
    # -> den ersten (primaeren) nehmen, damit es ein sauberer Einzel-FK bleibt.
    df["netzbetreiber_mastr_nr"] = df["netzbetreiber_mastr_nr"].str.split(";").str[0].str.strip()
    df["netzbetreiber_name"] = df["netzbetreiber_name"].str.split(";").str[0].str.strip()

    # MaStR-Schluessel gegen verrutschte Werte absichern: nur gueltige Praefixe behalten
    df["betreiber_mastr_nr"] = df["betreiber_mastr_nr"].where(
        df["betreiber_mastr_nr"].str.startswith("ABR", na=False))
    df["netzbetreiber_mastr_nr"] = df["netzbetreiber_mastr_nr"].where(
        df["netzbetreiber_mastr_nr"].str.startswith("SNB", na=False))
    df["gemeindeschluessel"] = df["gemeindeschluessel"].where(
        df["gemeindeschluessel"].str.match(r"^\d+$", na=False))
    return df


def write(df, table, con, **kw):
    """to_sql, aber NaN/NaT/NA -> None, damit echte NULLs in der DB landen."""
    df.astype(object).where(pd.notnull(df), None).to_sql(
        table, con, if_exists="append", index=False, **kw)


def main():
    load_dotenv()
    url = os.environ["DATABASE_URL"]
    if url.startswith("postgresql://"):           # SQLAlchemy braucht den Treiber
        url = url.replace("postgresql://", "postgresql+psycopg://", 1)
    engine = create_engine(url)

    # 1. Einlesen (alles als Text, BOM entfernen) + Spalten umbenennen
    df = pd.read_csv(CSV_PATH, sep=";", dtype=str, keep_default_na=False,
                     encoding="utf-8-sig")
    df.columns = [c.strip() for c in df.columns]
    df = df.rename(columns=RENAME)[list(RENAME.values())]

    # 2. Bereinigen
    df = clean(df)

    # 3. Dimensionen extrahieren + deduplizieren
    gemeinde = (df[["gemeindeschluessel", "gemeinde_name", "ort", "plz",
                    "landkreis", "bundesland"]]
                .dropna(subset=["gemeindeschluessel"])
                .groupby("gemeindeschluessel", as_index=False).agg("first"))
    # Einwohnerzahl je Gemeinde: groessten (nicht-leeren) Wert nehmen
    ew = df.dropna(subset=["gemeindeschluessel"]).groupby("gemeindeschluessel")["einwohnerzahl"].max()
    gemeinde["einwohnerzahl"] = gemeinde["gemeindeschluessel"].map(ew)

    betreiber = (df[["betreiber_mastr_nr", "betreiber_name"]]
                 .dropna(subset=["betreiber_mastr_nr"])
                 .drop_duplicates("betreiber_mastr_nr")
                 .rename(columns={"betreiber_name": "name"}))
    netzbetreiber = (df[["netzbetreiber_mastr_nr", "netzbetreiber_name"]]
                     .dropna(subset=["netzbetreiber_mastr_nr"])
                     .drop_duplicates("netzbetreiber_mastr_nr")
                     .rename(columns={"netzbetreiber_name": "name"}))

    # Hersteller + Windpark: kuenstliche, 1-basierte IDs vergeben
    h_names = df["hersteller_name"].dropna().unique()
    hersteller = pd.DataFrame({"hersteller_id": range(1, len(h_names) + 1), "name": h_names})
    h_map = dict(zip(hersteller["name"], hersteller["hersteller_id"]))

    p_names = df["windpark_name"].dropna().unique()
    windpark = pd.DataFrame({"windpark_id": range(1, len(p_names) + 1), "name": p_names})
    p_map = dict(zip(windpark["name"], windpark["windpark_id"]))

    # 4. Faktentabelle: Fremdschluessel aufloesen
    df["hersteller_id"] = df["hersteller_name"].map(h_map).astype("Int64")
    df["windpark_id"] = df["windpark_name"].map(p_map).astype("Int64")
    anlage = (df[ANLAGE_COLS].dropna(subset=["anlage_mastr_nr"])
              .drop_duplicates("anlage_mastr_nr"))

    # 5. In Reihenfolge laden: erst Dimensionen, dann anlage (wegen der Fremdschluessel)
    with engine.begin() as con:
        write(gemeinde, "gemeinde", con)
        write(betreiber, "betreiber", con)
        write(netzbetreiber, "netzbetreiber", con)
        write(hersteller, "hersteller", con)
        write(windpark, "windpark", con)
        write(anlage, "anlage", con, chunksize=1000, method="multi")

    print(f"Fertig: {len(anlage)} Anlagen, {len(windpark)} Windparks, "
          f"{len(betreiber)} Betreiber, {len(netzbetreiber)} Netzbetreiber, "
          f"{len(hersteller)} Hersteller, {len(gemeinde)} Gemeinden.")


if __name__ == "__main__":
    main()
