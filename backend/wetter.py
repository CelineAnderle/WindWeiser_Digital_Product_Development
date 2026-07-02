"""Open-Meteo-Anbindung für die park-spezifische Live-Erzeugung.

Holt aktuelle + stündliche Wetterdaten (Wind auf Nabenhöhe, Temperatur,
Luftfeuchte, Luftdruck) am Park-Schwerpunkt und rechnet daraus über die
physikalische Windleistungsformel die *hochgerechnete* Park-Erzeugung:

    P_Wind   = ½ · ρ · A · v³                     A = π · (Rotordurchmesser/2)²
    P_Anlage = min(P_Wind · c_p, Nennleistung)    0 unter Einschalt-/über Abschaltwind
    P_Park   = Σ P_Anlage  (nur „In Betrieb")

Das ist ein Modell, keine Messung. Open-Meteo braucht keinen API-Key und liefert
die Höhe über NN der Gridzelle gleich mit, daher kein separater Elevation-Dienst.

Reine Funktionen + In-Memory-Cache; die FastAPI-Route ruft `fetch_park_production`
auf und ergänzt Name/Status aus der DB.

Open-Meteo-Doku: https://open-meteo.com/en/docs
"""

from __future__ import annotations

import math
import time

import httpx

_BASE = "https://api.open-meteo.com/v1/forecast"
_TIMEOUT = httpx.Timeout(10.0)
_TTL = 30 * 60  # Wetter ändert sich stündlich; 30 min Cache genügt
_cache: dict[str, tuple[float, object]] = {}

# --- Physik ------------------------------------------------------------------
_CP = 0.45            # Leistungsbeiwert (Annahme moderne Anlage, < Betz 0,593)
_CUT_IN = 3.0         # m/s Einschaltwind
_CUT_OUT = 25.0       # m/s Abschaltwind (Sturmabschaltung)
_R_D = 287.058        # spez. Gaskonstante trockene Luft   J/(kg·K)
_R_V = 461.495        # spez. Gaskonstante Wasserdampf      J/(kg·K)
_G = 9.80665          # Fallbeschleunigung                  m/s²
_HUB_BANDS = (10, 80, 120, 180)  # von Open-Meteo angebotene Wind-Höhen (m)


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


def _band(hub_m: float) -> int:
    """Nächstgelegenes Open-Meteo-Windhöhenband zur Nabenhöhe."""
    return min(_HUB_BANDS, key=lambda b: abs(b - hub_m))


def _air_density(temp_c: float, rh_pct: float, pressure_hpa: float, hub_m: float) -> float:
    """Luftdichte (kg/m³) aus Temperatur, Feuchte und Bodendruck (feuchte Luft,
    Magnus-Formel), barometrisch auf Nabenhöhe korrigiert."""
    t_k = temp_c + 273.15
    p = pressure_hpa * 100.0  # hPa -> Pa
    p_sat = 611.2 * math.exp(17.62 * temp_c / (243.12 + temp_c))  # Sättigungsdampfdruck
    p_v = (rh_pct / 100.0) * p_sat
    rho_boden = (p - p_v) / (_R_D * t_k) + p_v / (_R_V * t_k)
    return rho_boden * math.exp(-_G * hub_m / (_R_D * t_k))


def _turbine_power_kw(rho: float, rotor_m: float, v: float, rated_kw: float) -> float:
    """Leistung einer Anlage (kW) entlang der vereinfachten Kennlinie."""
    if v < _CUT_IN or v >= _CUT_OUT:
        return 0.0
    area = math.pi * (rotor_m / 2.0) ** 2
    p_w = 0.5 * rho * area * v ** 3 * _CP  # Watt
    return min(p_w / 1000.0, rated_kw)     # auf Nennleistung gedeckelt


def _fetch_weather(lat: float, lon: float, band: int) -> dict:
    """Rohes Open-Meteo-JSON (heute, stündlich) am Punkt – gecacht."""
    fields = f"wind_speed_{band}m,temperature_2m,relative_humidity_2m,surface_pressure"

    def produce() -> dict:
        resp = httpx.get(
            _BASE,
            params={
                "latitude": lat,
                "longitude": lon,
                "current": "temperature_2m",  # nur für current.time (Indexierung)
                "hourly": fields,
                "wind_speed_unit": "ms",
                "timezone": "Europe/Berlin",
                "forecast_days": 1,
            },
            timeout=_TIMEOUT,
        )
        resp.raise_for_status()
        return resp.json()

    # Nach Schwerpunkt + Band schlüsseln: nahe Parks teilen sich den Eintrag.
    return _cached(f"{round(lat, 3)}:{round(lon, 3)}:{band}", _TTL, produce)


def _nice_ceiling(x: float) -> float:
    """Kleinste glatte Achsen-Obergrenze >= x (eine signifikante Stelle).

    Skaliert die Tagesverlauf-Achse an den realen Peak — egal ob 0,05 MW
    (Einzelanlage bei Flaute) oder 70 MW (Großpark). Bei Null-Erzeugung eine
    kleine Default-Achse, damit nicht durch 0 geteilt wird.
    """
    if x <= 0:
        return 0.01  # 10 kW
    mag = 10 ** math.floor(math.log10(x))
    return round(math.ceil(round(x / mag, 6)) * mag, 6)


def fetch_park_production(
    lat: float, lon: float, turbines: list[tuple[float, float, float]]
) -> dict:
    """Hochgerechnete Erzeugung am Park-Schwerpunkt.

    `turbines`: je In-Betrieb-Anlage (Rotordurchmesser_m, Nabenhöhe_m,
    Nennleistung_kW). Eine Wetterabfrage je Park (Band aus mittlerer Nabenhöhe).
    """
    mean_hub = sum(t[1] for t in turbines) / len(turbines)
    band = _band(mean_hub)
    weather = _fetch_weather(lat, lon, band)
    wind_key = f"wind_speed_{band}m"

    hourly = weather["hourly"]
    times = hourly["time"]
    today = []
    for i in range(len(times)):
        v = hourly[wind_key][i] or 0.0
        rho = _air_density(
            hourly["temperature_2m"][i],
            hourly["relative_humidity_2m"][i],
            hourly["surface_pressure"][i],
            mean_hub,
        )
        kw = sum(_turbine_power_kw(rho, rotor, v, rated) for rotor, _, rated in turbines)
        today.append(kw / 1000.0)

    cur_hour = weather["current"]["time"][:13]  # 'YYYY-MM-DDTHH'
    idx = next((i for i, t in enumerate(times) if t[:13] == cur_hour), len(times) - 1)

    current_mw = today[idx]
    wind_now = hourly[wind_key][idx] or 0.0
    rated_total_kw = sum(rated for _, _, rated in turbines)
    capacity_percent = current_mw * 1000 / rated_total_kw * 100 if rated_total_kw else 0.0

    # Auflösung erhalten (kW-genau): kleine Parks liefern oft < 0,1 MW, ein
    # round(x, 1) würde sie auf 0 stauchen. Achse glatt an den Tagespeak skaliert
    # (keine 5-MW-Untergrenze mehr), damit auch ein 0,6-MW-Park sichtbar ist.
    today_rounded = [round(x, 3) for x in today]
    today_max = _nice_ceiling(max(today_rounded))

    return {
        "current_mw": current_mw,
        "capacity_percent": capacity_percent,
        "wind_speed": wind_now,
        "today": today_rounded,
        "current_index": idx,
        "today_max": today_max,
    }
