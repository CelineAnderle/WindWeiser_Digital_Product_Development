"""Datenbank-Anbindung (Supabase / PostgreSQL) fuer das echte Backend.

Die Endpunkte in main.py nutzen diese Engine, um echte MaStR-Daten statt der
Mock-Daten zu liefern. Der Connection-String kommt aus backend/.env
(DATABASE_URL) und wird nie eingecheckt.

Bewusst die *synchrone* SQLAlchemy-Engine: die DB-Endpunkte sind normale
`def`-Funktionen, die FastAPI in einem Threadpool ausfuehrt. Das vermeidet das
psycopg-Async-/Windows-Event-Loop-Problem (ProactorEventLoop) und laeuft auf
Windows wie auf Linux identisch.
"""

import os

from dotenv import load_dotenv
from sqlalchemy import create_engine

load_dotenv()

_url = os.environ["DATABASE_URL"]
# Supabase liefert "postgresql://..."; SQLAlchemy + psycopg3 braucht den Treiber.
if _url.startswith("postgresql://"):
    _url = _url.replace("postgresql://", "postgresql+psycopg://", 1)

# pool_pre_ping faengt Verbindungen ab, die Supabase nach Inaktivitaet schliesst.
engine = create_engine(_url, pool_pre_ping=True)
