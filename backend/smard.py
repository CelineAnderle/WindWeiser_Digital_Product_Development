"""SMARD-Anbindung für die Live-Erzeugung (`/analysen/live`).

Holt stündliche Zeitreihen (Wind Onshore, Netzlast, Börsenpreis) aus
der SMARD-API der Bundesnetzagentur und schätzt den Merit-Order-Preiseffekt
über eine historische "Flaute-Baseline": vergleichbare Stunden in der
Vergangenheit (gleiche Last, aber windarm) liefern den hypothetischen Preis
"ohne Wind".

Reine Funktionen + In-Memory-Cache; die FastAPI-Route in main.py ruft nur
`fetch_live()` auf und formatiert das Ergebnis. Bei einem SMARD-Ausfall liefert
der Cache den letzten guten Stand (graceful degradation); ohne jeden Cache-
Eintrag propagiert der Fehler.

SMARD-API-Doku: https://smard.api.bund.dev/
"""

from __future__ import annotations

import time
from datetime import datetime
from zoneinfo import ZoneInfo

import httpx

# --- Filter-IDs (SMARD) ------------------------------------------------------
# Bewusst nur Onshore: Analysen-Tab und Home-Tagesbox rechnen durchgängig mit
# Onshore-Wind, Offshore (Filter 1225) wird nicht einbezogen.
WIND_ONSHORE = 4067
NETZLAST = 410
BOERSENPREIS = 4169

_BASE = "https://www.smard.de/app/chart_data"
_RESOLUTION = "hour"
_HOUR_MS = 3_600_000

_BERLIN = ZoneInfo("Europe/Berlin")

# --- Cache-TTLs (Sekunden) ---------------------------------------------------
_TTL_LIVE = 15 * 60  # Live-Werte (letzte 24 h): SMARD aktualisiert stündlich
_TTL_HISTORY = 6 * 60 * 60  # 30/90-Tage-Historie: ändert sich nur langsam

_TIMEOUT = httpx.Timeout(10.0)
_cache: dict[str, tuple[float, object]] = {}


def _cached(key: str, ttl: float, producer):
    """`producer()` mit TTL-Cache; bei Fehler letzter guter Stand (sofern da)."""
    now = time.time()
    hit = _cache.get(key)
    if hit is not None and now - hit[0] < ttl:
        return hit[1]
    try:
        value = producer()
    except Exception:
        if hit is not None:
            return hit[1]  # veraltet, aber besser als ein Fehler
        raise
    _cache[key] = (now, value)
    return value


# --- SMARD-HTTP --------------------------------------------------------------
def _index_timestamps(filter_id: int) -> list[int]:
    url = f"{_BASE}/{filter_id}/DE/index_{_RESOLUTION}.json"
    resp = httpx.get(url, timeout=_TIMEOUT)
    resp.raise_for_status()
    return resp.json()["timestamps"]


def _series_file(filter_id: int, timestamp: int) -> list[list]:
    url = f"{_BASE}/{filter_id}/DE/{filter_id}_DE_{_RESOLUTION}_{timestamp}.json"
    resp = httpx.get(url, timeout=_TIMEOUT)
    resp.raise_for_status()
    return resp.json()["series"]


def _series(filter_id: int, min_hours: int, ttl: float) -> list[tuple[int, float]]:
    """Sortierte (ts_ms, value)-Liste der jüngsten >= `min_hours` Stunden.

    Iteriert die Wochendateien vom Index-Ende rückwärts (die jüngste Woche ist
    teils noch nicht publiziert -> 404 wird übersprungen) und sammelt non-null-
    Werte, bis die geforderte Zeitspanne abgedeckt ist.
    """

    def produce() -> list[tuple[int, float]]:
        merged: dict[int, float] = {}
        for ts in reversed(_index_timestamps(filter_id)):
            try:
                points = _series_file(filter_id, ts)
            except httpx.HTTPStatusError as exc:
                if exc.response.status_code == 404:
                    continue  # Woche noch nicht veröffentlicht
                raise
            for point_ts, value in points:
                if value is not None:
                    merged[int(point_ts)] = float(value)
            if merged and (max(merged) - min(merged)) >= min_hours * _HOUR_MS:
                break
        return sorted(merged.items())

    return _cached(f"{filter_id}:{min_hours}", ttl, produce)


def _onshore_wind(min_hours: int, ttl: float) -> list[tuple[int, float]]:
    """Onshore-Winderzeugung (MW) als sortierte (ts, value)-Liste (Filter 4067).

    Bewusst ohne Offshore: Analysen-Tab und Home-Tagesbox rechnen durchgängig
    mit Onshore-Wind.
    """
    return _series(WIND_ONSHORE, min_hours, ttl)


def _value_at(by_ts: dict[int, float], ts: int) -> float:
    """Wert zum Zeitstempel `ts`, sonst der jüngste verfügbare (Verzug-Ausgleich)."""
    if ts in by_ts:
        return by_ts[ts]
    if not by_ts:
        raise RuntimeError("keine Daten zum Abgleich vorhanden")
    return by_ts[max(by_ts)]


# --- Flaute-Baseline (Merit-Order-Effekt) ------------------------------------
def _history_rows(days: int) -> list[tuple[float, float, float]]:
    """(last_mw, wind_mw, preis_eur) je Stunde der letzten `days` Tage."""
    hours = days * 24
    wind = dict(_onshore_wind(hours, _TTL_HISTORY))
    load = dict(_series(NETZLAST, hours, _TTL_HISTORY))
    price = dict(_series(BOERSENPREIS, hours, _TTL_HISTORY))
    common = wind.keys() & load.keys() & price.keys()
    return [(load[ts], wind[ts], price[ts]) for ts in common]


def _baseline_price(load_now_mw: float, rows: list[tuple[float, float, float]]):
    """Hypothetischer Preis "ohne Wind": Mittel der windärmsten ~10 % der
    Stunden mit vergleichbarer Last. Last-Band wird bei zu wenig Treffern
    geweitet. Gibt None zurück, wenn keine belastbare Baseline ermittelbar ist.
    """
    for tol in (0.05, 0.10):
        band = [
            (wind, price)
            for (load, wind, price) in rows
            if abs(load - load_now_mw) <= tol * load_now_mw
        ]
        if len(band) >= 5:
            band.sort(key=lambda wp: wp[0])  # windärmste zuerst
            calmest = band[: max(1, len(band) // 10)]
            return sum(price for _, price in calmest) / len(calmest)
    return None


def fetch_live() -> dict:
    """Roh-Kennzahlen für die Live-Erzeugung; Formatierung erfolgt in main.py."""
    # Live (TTL 15 min): letzte 24 h + aktueller Stundenwert.
    wind24 = _onshore_wind(24, _TTL_LIVE)
    if not wind24:
        raise RuntimeError("keine Wind-Daten von SMARD")
    load24 = dict(_series(NETZLAST, 24, _TTL_LIVE))
    price24 = dict(_series(BOERSENPREIS, 24, _TTL_LIVE))

    latest_ts, wind_now_mw = wind24[-1]
    load_now_mw = _value_at(load24, latest_ts)
    price_now_eur = _value_at(price24, latest_ts)

    window = wind24[-24:]
    today_gw = [round(mw / 1000, 1) for _, mw in window]
    today_ts = [ts for ts, _ in window]

    # Baseline (TTL 6 h): 30 Tage, bei zu wenig Treffern 90 Tage.
    baseline_eur = None
    for days in (30, 90):
        baseline_eur = _baseline_price(load_now_mw, _history_rows(days))
        if baseline_eur is not None:
            break

    return {
        "latest_ts": latest_ts,
        "today_gw": today_gw,
        "today_ts": today_ts,
        "wind_now_mw": wind_now_mw,
        "load_now_mw": load_now_mw,
        "price_now_eur": price_now_eur,
        "baseline_eur": baseline_eur,
    }


def fetch_today() -> dict:
    """Heute (ab 0 Uhr lokaler Zeit bis zum jüngsten Datenpunkt) erzeugte
    Windenergie und ihr Anteil am realisierten Stromverbrauch (Netzlast).

    Bei stündlicher Auflösung entspricht der MW-Mittelwert einer Stunde gerade
    deren MWh, daher ist die Summe der Stundenwerte die Tagesenergie in MWh.
    48 h Fenster, damit Mitternacht auch bei SMARD-Publikationsverzug enthalten
    ist; gefiltert wird anschließend auf die heutigen Stunden.
    """
    wind = _onshore_wind(48, _TTL_LIVE)
    if not wind:
        raise RuntimeError("keine Wind-Daten von SMARD")
    load = dict(_series(NETZLAST, 48, _TTL_LIVE))

    now = datetime.now(_BERLIN)
    midnight_ms = int(
        now.replace(hour=0, minute=0, second=0, microsecond=0).timestamp() * 1000
    )

    # Nur Stunden zählen, für die SMARD Wind UND Netzlast publiziert hat – so
    # bleiben Zähler (Erzeugung) und Nenner (Verbrauch) konsistent. Frühmorgens
    # (vor SMARDs erster Tagespublikation, ~1-2 h Verzug) ist die Menge leer:
    # kein Fehler, sondern ein gültiger "noch keine Daten"-Zustand -> None.
    today = {ts: mw for ts, mw in wind if ts >= midnight_ms and ts in load}
    if not today:
        return {"generation_gwh": None, "share_pct": None}

    wind_mwh = sum(today.values())
    load_mwh = sum(load[ts] for ts in today)

    return {
        "generation_gwh": wind_mwh / 1000,
        "share_pct": wind_mwh / load_mwh * 100,
    }
