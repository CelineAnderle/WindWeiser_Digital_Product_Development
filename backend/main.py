"""WindWeiser Mock-Backend.

Startet als reiner Mock mit statischen JSON-Antworten und soll später zum
echten Backend wachsen (MaStR-DB, SMARD/Open-Meteo/OpenWeatherMap/Google-
Elevation, Luftdichte-/Leistungsberechnung). Die App spricht ausschließlich
mit diesem Server.

Start:
    cd backend
    python -m venv .venv
    .venv\\Scripts\\activate        # Windows
    pip install -r requirements.txt
    uvicorn main:app --reload --port 8000

Doku/Test der Endpunkte: http://localhost:8000/docs
"""

import asyncio
import math
import re
import time
from datetime import datetime
from zoneinfo import ZoneInfo

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import text

import smard
import wetter
from db import engine

app = FastAPI(title="WindWeiser Mock API", version="0.1.0")

# CORS offen lassen, damit der Flutter-Web-Build den Server erreichen darf.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


# --- Analysen: gemeinsame Helfer ---------------------------------------------
# Anlagen-Status, der als vorhandener Bestand zaehlt (siehe Grilling-Spec):
# laufende + voruebergehend stillgelegte (= in Wartung) Anlagen.
_BESTAND = ["In Betrieb", "Vorübergehend stillgelegt"]


def _de(x: float, decimals: int = 1) -> str:
    """Deutsches Zahlenformat: 1234.5 -> '1.234,5'."""
    return f"{x:,.{decimals}f}".replace(",", "§").replace(".", ",").replace("§", ".")


_BERLIN = ZoneInfo("Europe/Berlin")


def _hh(ts_ms: int) -> str:
    """Stunde (lokale Zeit, '00'..'23') eines SMARD-Zeitstempels in Millisekunden."""
    return datetime.fromtimestamp(ts_ms / 1000, _BERLIN).strftime("%H")


def _fresh(latest_ts_ms: int) -> str:
    """Alter des jüngsten Datenpunkts als 'vor X min' / 'vor X Std.'."""
    minutes = max(0, int((time.time() * 1000 - latest_ts_ms) // 60_000))
    return f"vor {minutes} min" if minutes < 60 else f"vor {minutes // 60} Std."


@app.get("/health")
async def health() -> dict:
    return {"status": "ok"}


@app.get("/home/summary")
def home_summary() -> dict:
    # Grüne Tagesbox: heute erzeugte Windenergie + Anteil am realisierten
    # Stromverbrauch, live aus SMARD. Synchrone Route -> der blockierende
    # httpx-Aufruf läuft in FastAPIs Threadpool (wie /analysen/live).
    try:
        today = smard.fetch_today()
    except Exception as exc:  # SMARD nicht erreichbar und kein Cache-Stand
        raise HTTPException(status_code=503, detail="SMARD nicht erreichbar") from exc
    return {
        "greeting": "Guten Morgen",
        "userName": "Lina",
        "generationGwh": (
            round(today["generation_gwh"])
            if today["generation_gwh"] is not None
            else None
        ),
        "shareOfDemandPercent": (
            round(today["share_pct"]) if today["share_pct"] is not None else None
        ),
        "windparksDiscovered": 12,
        "newFunfacts": 3,
        "badgesEarned": 11,
        "badgesTotal": 26,
        "funfactOfDay": "Schon wenige Umdrehungen eines modernen Windrads "
        "können den durchschnittlichen Tagesstrombedarf eines Haushalts decken.",
    }


@app.get("/infos/overview")
async def infos_overview() -> dict:
    await asyncio.sleep(0.4)
    return {
        "funfact": {
            "number": "FUNFACT #042",
            "title": "Ein modernes Windrad dreht sich mehrere Millionen Mal "
            "pro Jahr.",
            "body": "Je nach Windstandort erzeugt es dabei jährlich genug "
            "Strom für rund 3.000 bis 4.500 Haushalte.",
        },
        "articles": [
            {
                "id": article_id,
                "title": article["title"],
                "category": article["category"],
                "readMinutes": article["readMinutes"],
            }
            for article_id, article in ARTICLES.items()
        ],
    }


# Vollständige Artikel (Faktencheck) zum jeweiligen Eintrag der „Häufigen
# Fragen". Werden über GET /infos/articles/{id} einzeln geladen. Der Inhalt
# besteht aus typisierten Blöcken (lead/heading/paragraph/bullets/fazit), die
# der Detailscreen entsprechend darstellt.
ARTICLES = {
    "voegel": {
        "title": "Stören Windräder Vögel?",
        "category": "Mythen",
        "readMinutes": 2,
        "blocks": [
            {
                "type": "lead",
                "text": "Windräder sind ein zentraler Baustein der "
                "Energiewende, stehen aber auch wie kaum eine andere "
                "Technologie im Kreuzfeuer der Kritik. In sozialen Netzwerken "
                "und Foren kursieren unzählige Behauptungen. Doch was sagt "
                "eigentlich die unabhängige Forschung? Wir haben die fünf "
                "häufigsten Mythen genauer unter die Lupe genommen und mit "
                "harten, wissenschaftlichen Fakten abgeglichen.",
            },
            {
                "type": "heading",
                "text": "Mythos: Windräder töten massenhaft Vögel",
            },
            {
                "type": "paragraph",
                "text": "Es trifft zu, dass Vögel mit den Rotorblättern "
                "kollidieren können. Betrachtet man jedoch die Relationen, "
                "verschwindet dieser Effekt fast in der Statistik. Die "
                "weitaus größten menschengemachten Gefahren für Vögel sind "
                "laut Naturschutzverbänden Glasfassaden durch Vogelschlag an "
                "Fenstern, der Straßen- und Schienenverkehr sowie Hauskatzen. "
                "Zudem verpflichtet der Gesetzgeber Betreiber zu strengen "
                "Artenschutzprüfungen und dem Einsatz moderner "
                "Antikollisionssysteme. Dazu gehören beispielsweise "
                "kamerabasierte KI-Systeme, die das Windrad automatisch "
                "stoppen, wenn sich ein Großvogel nähert.",
            },
        ],
        "sourceLabel": "NABU (Naturschutzbund Deutschland) e.V. – "
        "Windenergie & Artenschutz",
        "sourceUrl": "bergenhusen.nabu.de/forschung/windenergie-und-voegel/index.html",
    },
    "rueckbau": {
        "title": "Rückbau und Recycling in Deutschland",
        "category": "Technik",
        "readMinutes": 8,
        "blocks": [
            {
                "type": "paragraph",
                "text": "Für die Instandhaltung von Windenergieanlagen ist "
                "die regelmäßige Pflege und Wartung unabdingbar. "
                "Spezialisierte Reparaturverfahren ermöglichen es, Schäden an "
                "installierten Rotorblättern zu beheben, und die sorgfältige "
                "Steuerung und regelmäßige Wartung sichern zudem die "
                "Langlebigkeit von Getrieben, so dass sämtliche Anlagen stark "
                "positive Ökobilanzen aufweisen. Windenergie ist somit ein "
                "umweltfreundlicher Energieträger mit großem Potenzial, so "
                "dass der Ausbau nach wie vor erforderlich ist und dem "
                "Rückbau und Recycling von Altanlagen ein Repowering an den "
                "bestehenden Standorten folgen sollte.",
            },
            {
                "type": "paragraph",
                "text": "Während Photovoltaikmodule dem Elektro- und "
                "Elektronikgerätegesetz unterliegen und der allgemeinen "
                "Elektroaltgerätesammlung zugeführt werden können, sind für "
                "Windenergieanlagen eigene Rückbau- und Recyclingkonzepte "
                "erforderlich. Die Betreiberverantwortung nach dem "
                "Bundesimmissionsschutzgesetz ist dabei maßgeblich und auch "
                "technisch erforderlich, da die große Diversität an Anlagen "
                "und Standorten maßgeschneiderte Rückbaukonzepte erfordert.",
            },
            {
                "type": "heading",
                "text": "Worauf ist bei einem Anlagenrückbau zu achten?",
            },
            {"type": "subheading", "text": "Rückbauanzeige"},
            {
                "type": "paragraph",
                "text": "Sollte ein Betreiber eine Anlage zurückbauen, muss "
                "er dieses Vorhaben der Baubehörde vor Ort sowie dem "
                "Marktstammdatenregister der Bundesnetzagentur melden. In "
                "technischen Belangen sollten Betreiber qualifizierte "
                "Abbruch- und Entsorgungsunternehmen beauftragen und "
                "Anlagenhersteller einbeziehen. Oftmals halten Hersteller für "
                "den Rückbau wichtige technische Daten bereit, können "
                "anlagenspezifisch Rückbaukonzepte empfehlen und unterstützen "
                "das Repowering.",
            },
            {"type": "subheading", "text": "Stilllegung"},
            {
                "type": "paragraph",
                "text": "Zunächst erfolgt eine Stilllegung. Die Anlage wird "
                "vom Netz genommen. Dieser Arbeitsschritt ist unbedingt von "
                "schaltberechtigtem, qualifiziertem Fachpersonal "
                "durchzuführen. Er ist grundlegend für die Sicherheit der "
                "folgenden Rückbautätigkeiten.",
            },
            {"type": "subheading", "text": "Trockenlegung"},
            {
                "type": "paragraph",
                "text": "Getriebeöle sowie andere Altöle, Fette und "
                "Schmiermittel sind den Anlagen zu entnehmen und einer "
                "Verwertung gemäß Altölverordnung zuzuführen. Es ist "
                "unbedingt zu vermeiden, dass alte Betriebsflüssigkeiten "
                "während des Rückbaus in die Umwelt gelangen und dort "
                "verbleiben. Schaltanlagen enthalten meist "
                "Schwefelhexafluorid. Die Rückgewinnung dieses Gases darf "
                "nach der Verordnung (EU) 517/2014 sowie der nationalen "
                "ChemKlimaSchutzV nur durch zertifiziertes Personal erfolgen, "
                "um das Recycling, die Aufarbeitung oder Zerstörung "
                "sicherzustellen. Dieses Gas ist nach den Vorschriften der "
                "DIN EN 60480 zu behandeln. Zudem gilt die freiwillige "
                "Selbstverpflichtung der Hersteller und Betreiber von "
                "elektrischen Betriebsmitteln > 1 kV.",
            },
            {"type": "subheading", "text": "Rotorblätter"},
            {
                "type": "paragraph",
                "text": "Einer der ersten Schritte der Demontage ist das "
                "Entfernen von Rotorblättern. Sowohl bei der "
                "Einzelblattdemontage als auch bei der Sterndemontage werden "
                "die Anlagenteile mittels Krans abgeseilt. Der weitere "
                "Rückbau erfolgt am Boden. In den meisten Fällen folgt in "
                "Vorbereitung auf das Recycling eine Segmentierung mittels "
                "eingehauster Sägen, wobei Sägestäube und staubkontaminiertes "
                "Kühlwasser aufgefangen werden. Als Alternative gibt es ein "
                "Konzept, bei welchem eine Säge in einer unbemannten "
                "Rückbaukammer die Rotorblätter im montierten Zustand "
                "segmentiert. Auch bei diesem Verfahren ist der Sägeprozess "
                "umschlossen und sämtliche Segmente, Stäube und "
                "Kühlflüssigkeiten werden aufgefangen. In Rotorblättern "
                "befinden sich wertvolles Kupfer und Aluminium, welche "
                "nachfolgend zurückgewonnen werden sollten. "
                "Faserverbundwerkstoffe sind in glas- und "
                "carbonfaserverstärkte Kunststoffe zu trennen. Während "
                "glasfaserverstärkte Kunststoffe z.T. als Ersatzbrennstoff "
                "energetisch bzw. in Zementwerken auch stofflich und "
                "energetisch verwertet werden können, sollten "
                "carbonfaserverstärkte Segmente einer spezialisierten "
                "Verwertung mit Faserrückgewinnung zugeführt werden.",
            },
            {"type": "subheading", "text": "Türme"},
            {
                "type": "paragraph",
                "text": "Der beste Weg des Rückbaus besteht in einem "
                "sequentiellen Rückbau. Für Stahltürme ist dies immer die "
                "Methode der Wahl, denn die Segmente können mechanisch "
                "demontiert und mittels Krans zu Boden gebracht werden. "
                "Gleiches gilt für Gittertürme. Für die Zuführung zum "
                "Recycling erfolgt eine Einstufung gemäß Deutscher oder "
                "Europäischer Stahlschrottsortenliste. Für Betonhybridtürme "
                "gibt es ebenfalls Konzepte des sequentiellen Rückbaus, so "
                "dass Abriss oder Sprengungen nur in seltenen Ausnahmefällen "
                "erfolgen müssen. Der feinkörnige Turmbeton eignet sich für "
                "das Betonrecycling. Zum Schutz der Umwelt vor Lärm und Staub "
                "sind mechanische Rückbaukonzepte stark zu befürworten. Der "
                "Nutzen für Mensch und Umwelt übertrifft die eventuell "
                "höheren Kosten bei Weitem.",
            },
            {"type": "subheading", "text": "Fundamente"},
            {
                "type": "paragraph",
                "text": "Flachgründungen sind nach Empfehlung des "
                "Umweltbundesamtes vollständig zurückzubauen. Etablierte "
                "Methoden sind Losesprengungen und Abgraben. Für ein "
                "hochwertiges Recycling sollten Beton und Stahl voneinander "
                "getrennt und einem materialspezifischen Recycling zugeführt "
                "werden. Aus Betonstahl wird erneut Betonstahl und Betonbruch "
                "eignet sich für den Wegebau, z.B. in neuen Windparks. Die "
                "entstandene Grube sollte mit standorttypischem Boden gefüllt "
                "werden, so dass gemäß § 35 Abs. 5 BauGB nur uneingeschränkt "
                "nutzbare Flächen zurückbleiben. Pfahlgründungen können "
                "möglicherweise aufgrund des unverhältnismäßigen Aufwands für "
                "den Rückbau im Boden verbleiben. Ein Rückbau bis in wenige "
                "Meter Bodentiefe erscheint ausreichend.",
            },
            {
                "type": "heading",
                "text": "Recycling von Kupfer, Aluminium, Elektroschrott, "
                "seltenen Erden und PVC",
            },
            {
                "type": "paragraph",
                "text": "Das hochwertige Recycling erfordert eine sortenreine "
                "Trennung sämtlicher Materialien, auch Kupfer, Aluminium, "
                "Elektroschrott, Neodym und Kunststoffe. Diese Wertstoffe "
                "stecken im Kabel- und Antriebsstrang, in den "
                "Steuerungselementen sowie in manchen getriebelosen "
                "Generatoren. Die Usancen und Klassifizierungen des "
                "Metallhandels lenken das Kupfer- und Aluminiumrecycling. "
                "Elektroschrotte nehmen Sekundärkupferhütten entgegen und "
                "Neodymmagnete eignen sich zur Wiederverwendung durch "
                "Hersteller. Der Kunststoff PVC ist thermoplastisch "
                "verformbar und hat eine hohe Recyclingfähigkeit.",
            },
            {
                "type": "heading",
                "text": "Kranstellflächen, Zuwegungen und Kabeltrassen",
            },
            {
                "type": "paragraph",
                "text": "Ist die Anlage verschwunden, bleiben bisweilen "
                "Kranstellflächen, Wege und Kabeltrassen übrig, welche nicht "
                "mehr für Repoweringkonzepte genutzt werden können. Sie "
                "sollten daher ebenfalls zurückgebaut und recycelt werden, "
                "was im Fall von Kranstellflächen und Wegen ein "
                "vergleichsweise problemloses Unterfangen ist. Kabeltrassen "
                "liegen mitunter tief in der Erde. Der Vorteil des Rückbaus "
                "besteht darin, dass Nachnutzer der Fläche auch nach Jahren "
                "nicht auf tote Kabel mit unbekannter Funktion stoßen.",
            },
        ],
        "sourceLabel": "Umweltbundesamt – Windenergieanlagen: Rückbau, "
        "Recycling, Repowering",
        "sourceUrl": "umweltbundesamt.de/themen/abfall-ressourcen/"
        "produktverantwortung-in-der-abfallwirtschaft/"
        "windenergieanlagen-rueckbau-recycling-repowering",
    },
    "recycling": {
        "title": "Was passiert mit alten Rotorblättern?",
        "category": "Natur",
        "readMinutes": 6,
        "blocks": [
            {
                "type": "paragraph",
                "text": "Windenergie ist sauber, emissionsfrei und das "
                "Rückgrat der Energiewende. Doch was passiert, wenn eine "
                "Windenergieanlage nach etwa 20 bis 25 Jahren das Ende ihrer "
                "Lebensdauer erreicht? Während sich der Stahlturm, das "
                "Getriebe und das Betonfundament hervorragend recyceln lassen "
                "(die Recyclingquote einer kompletten Anlage liegt bei "
                "stolzen 80 bis 90 Prozent), galten die riesigen "
                "Rotorblätter lange als das große Sorgenkind der Branche.",
            },
            {
                "type": "heading",
                "text": "Für die Ewigkeit gebaut – und genau das ist das "
                "Problem",
            },
            {
                "type": "paragraph",
                "text": "Um zu verstehen, warum Rotorblätter so schwer zu "
                "recyceln sind, muss man sich ansehen, woraus sie bestehen. "
                "Sie sind Hightech-Konstruktionen, meist aus einem Verbund "
                "von Glas- oder Kohlefasern, Epoxidharz und Balsaholz. Diese "
                "Materialien werden unter Vakuum und Hitze untrennbar "
                "miteinander verbacken. Der Grund dafür ist simpel: Ein "
                "Rotorblatt muss jahrzehntelang extremen Witterungen, "
                "Stürmen, Hagel und enormen Fliehkräften standhalten. Ein "
                "Material, das praktisch unzerstörbar sein soll, lässt sich "
                "am Ende eben nicht einfach wieder in seine Einzelteile "
                "zerlegen oder einschmelzen wie eine Glasflasche.",
            },
            {
                "type": "heading",
                "text": "Der aktuelle Weg: Vom Windrad in den Zement",
            },
            {
                "type": "paragraph",
                "text": "Einfach auf die Mülldeponie werfen? Das ist in "
                "Deutschland für solche Abfälle bereits seit 2005 verboten. "
                "Die gängigste Lösung ist aktuell die sogenannte „thermische "
                "Verwertung“, genauer gesagt der Einsatz in der "
                "Zementindustrie. Dafür werden die ausgedienten Rotorblätter "
                "zunächst in speziellen Anlagen aufwendig zersägt und "
                "geschreddert. Die zerkleinerten Reste werden dann in "
                "Zementwerken verbrannt. Das Kunstharz und das Holz dienen "
                "als Ersatz für fossile Brennstoffe (wie Kohle), während die "
                "übrig bleibenden Glasfasern direkt mit dem Zement "
                "verschmelzen und den Quarzsand ersetzen. Das spart bei der "
                "ohnehin sehr energieintensiven Zementherstellung CO₂ ein. Es "
                "ist eine pragmatische Lösung, gilt unter Experten aber eher "
                "als „Downcycling“ und nicht als echter, geschlossener "
                "Kreislauf.",
            },
            {
                "type": "heading",
                "text": "Die Zukunft: Echte Kreisläufe und smarte Harze",
            },
            {
                "type": "paragraph",
                "text": "Die Wissenschaft ist hier längst einen Schritt "
                "weiter. Da durch das „Repowering“ (das Ersetzen alter "
                "Anlagen durch neue, leistungsstärkere) in den kommenden "
                "Jahren zehntausende Tonnen an alten Rotorblättern anfallen, "
                "forscht die Industrie unter Hochdruck an neuen Lösungen:",
            },
            {
                "type": "bullets",
                "items": [
                    "Pyrolyse und Solvolyse: Forschungsinstitute entwickeln "
                    "Verfahren, bei denen die Rotorblätter ohne Sauerstoff "
                    "extrem erhitzt oder mit speziellen Chemikalien behandelt "
                    "werden. So löst sich das Harz auf, und die wertvollen "
                    "Glas- und Kohlefasern können für neue Produkte – etwa im "
                    "Automobilbau oder für Sportgeräte – wiederverwendet "
                    "werden.",
                    "Das recycelbare Rotorblatt: Einige große Hersteller "
                    "produzieren bereits Anlagen der neuen Generation mit "
                    "speziellen Harzen. Diese neuen Rotorblätter lassen sich "
                    "am Ende ihrer Lebenszeit in einer milden, erwärmten "
                    "Säurelösung einfach wieder in ihre Bestandteile auflösen.",
                ],
            },
            {
                "type": "heading",
                "text": "Ein zweites Leben als Brücke oder Möbelstück",
            },
            {
                "type": "paragraph",
                "text": "Neben der technischen Verwertung gibt es auch "
                "kreative Ansätze für ein direktes „Second Life“. In den "
                "Niederlanden und Dänemark wurden ausrangierte Rotorblätter "
                "bereits zu innovativen Spielplatzgeräten, Lärmschutzwänden, "
                "Buswartehäuschen oder sogar zu stabilen Fußgängerbrücken "
                "umgebaut. Ihre aerodynamische Form und enorme Stabilität "
                "machen sie zu einem einzigartigen, extrem langlebigen "
                "Baumaterial.",
            },
            {
                "type": "fazit",
                "text": "Die Entsorgung von Rotorblättern ist eine "
                "technologische Herausforderung, aber schon lange kein "
                "ungelöstes Problem mehr. Die Windbranche wandelt sich "
                "rasant: von der pragmatischen Resteverwertung hin zu einer "
                "echten Kreislaufwirtschaft, damit Windkraft in Zukunft von "
                "Anfang bis Ende zu 100 Prozent grün ist.",
            },
        ],
        "sourceLabel": "NABU (Naturschutzbund Deutschland) e.V. – Windenergie",
        "sourceUrl": "www.nabu.de/umwelt-und-ressourcen/energie/"
        "erneuerbare-energien-energiewende/windenergie/index.html",
    },
    "buergerwind": {
        "title": "Wer profitiert von Bürgerwind?",
        "category": "Wirtschaft",
        "readMinutes": 4,
        "blocks": [
            {
                "type": "lead",
                "text": "Die Wertschöpfung muss nicht abfließen – sie kann "
                "genau dort bleiben, wo die Anlagen stehen.",
            },
            {
                "type": "paragraph",
                "text": "Bei Bürgerwindparks beteiligen sich Menschen aus "
                "der Region direkt an Planung, Finanzierung und Ertrag. Statt "
                "an überregionale Konzerne fließen Gewinne an Anwohnerinnen, "
                "lokale Genossenschaften und Landwirte.",
            },
            {
                "type": "paragraph",
                "text": "Kommunen erhalten Gewerbesteuer und können seit "
                "2023 zusätzlich pauschal an den Erträgen beteiligt werden – "
                "pro eingespeister Kilowattstunde. Das finanziert Kitas, "
                "Vereine oder günstigere Strompreise vor Ort.",
            },
            {
                "type": "paragraph",
                "text": "Studien zeigen, dass die Akzeptanz für Windkraft "
                "deutlich steigt, wenn Menschen finanziell und bei "
                "Entscheidungen eingebunden sind. Aus „Anlagen bei uns“ wird "
                "so „unsere Anlagen“.",
            },
            {
                "type": "fazit",
                "text": "Bürgerwind verteilt den Nutzen breit. Er macht aus "
                "der Energiewende ein lokales Gemeinschaftsprojekt statt "
                "eines Geschäfts von außen.",
            },
        ],
        "sourceLabel": "Agentur für Erneuerbare Energien – „Wertschöpfung und "
        "Beteiligung steigern die Akzeptanz erneuerbarer Energien“, 2023",
        "sourceUrl": "www.unendlich-viel-energie.de/die-agentur/presse-alt/"
        "nachrichtenarchiv/2023/aktuelle-forschungsergebnisse-wertschoepfung-"
        "und-beteiligung-steigern-die-akzeptanz-von-erneuerbaren-energien-"
        "wenn-die-buergerinnen-gut-informiert-werden",
    },
}


@app.get("/infos/articles/{article_id}")
async def infos_article(article_id: str) -> dict:
    await asyncio.sleep(0.3)
    article = ARTICLES.get(article_id)
    if article is None:
        raise HTTPException(status_code=404, detail="Artikel nicht gefunden")
    return {"id": article_id, **article}


# ---------------------------------------------------------------------------
# Windnadeln (früher "Badges"): Sammlungen aus eingeloggten Windparks.
# Reine Mock-Daten – die Gamification-Schicht (User/Besuche) existiert noch
# nicht in der DB. Speist /nadeln/overview, /nadeln/<sammlung> und das Detail.
# ---------------------------------------------------------------------------
_NADELN_INFO = (
    "Entdecke die Energielandschaft deiner Region. Jeder Windpark, den du im "
    "Umkreis von 1 km (15 km bei Offshore-Parks) besuchst, wird automatisch "
    "eingeloggt und schaltet neue Windnadeln frei."
)

_SAMMLUNGEN = [
    {"id": "bundeslaender", "title": "Bundesländer",
     "subtitle": "Sammle aus ganz Deutschland", "icon": "map"},
    {"id": "eigenschaften", "title": "Eigenschaften",
     "subtitle": "Besondere Park-Typen", "icon": "sparkles"},
    {"id": "momente", "title": "Besondere Momente",
     "subtitle": "Seltene Errungenschaften", "icon": "star"},
]

# tier None = gesperrt. Die Stufe ergibt sich aus count/threshold
# (bronze ab 1, silber ab 5, gold ab threshold). dates/parks nur exemplarisch.
_BUNDESLAENDER = [
    {"id": "bayern", "name": "Bayern", "tier": "gold", "count": 22, "threshold": 20,
     "dates": {"bronze": "12. Dez 2025", "silber": "23. Jan 2026", "gold": "18. Mai 2026"},
     "parks": [
         {"name": "Windpark Marktbergel", "subtitle": "Mittelfranken · 12 Anlagen"},
         {"name": "Windpark Aichach", "subtitle": "Schwaben · 8 Anlagen"},
         {"name": "Windpark Oberpfalz Nord", "subtitle": "Oberpfalz · 15 Anlagen"},
     ]},
    {"id": "brandenburg", "name": "Brandenburg", "tier": "silber", "count": 12, "threshold": 20,
     "dates": {"bronze": "5. Jan 2026", "silber": "2. Mär 2026"},
     "parks": [
         {"name": "Windpark Märkisch-Oderland", "subtitle": "Oderbruch · 18 Anlagen"},
         {"name": "Windpark Prignitz", "subtitle": "Prignitz · 9 Anlagen"},
     ]},
    {"id": "niedersachsen", "name": "Niedersachsen", "tier": "silber", "count": 8, "threshold": 20,
     "dates": {"bronze": "8. Jan 2026", "silber": "14. Mär 2026"},
     "parks": [
         {"name": "Windpark Holtriem", "subtitle": "Ostfriesland · 28 Anlagen"},
         {"name": "Windpark Wybelsum", "subtitle": "Emden · 11 Anlagen"},
     ]},
    {"id": "sachsen", "name": "Sachsen", "tier": "bronze", "count": 3, "threshold": 10,
     "dates": {"bronze": "20. Feb 2026"},
     "parks": [
         {"name": "Windpark Bockelwitz", "subtitle": "Mittelsachsen · 7 Anlagen"},
     ]},
    {"id": "nrw", "name": "NRW", "tier": "bronze", "count": 2, "threshold": 20,
     "dates": {"bronze": "1. Mär 2026"},
     "parks": [
         {"name": "Windpark Paderborn", "subtitle": "Ostwestfalen · 14 Anlagen"},
     ]},
    {"id": "schleswig-holstein", "name": "Schleswig-H.", "tier": "bronze", "count": 2, "threshold": 20,
     "dates": {"bronze": "3. Mär 2026"},
     "parks": [
         {"name": "Windpark Reußenköge", "subtitle": "Nordfriesland · 21 Anlagen"},
     ]},
    {"id": "mecklenburg-vorpommern", "name": "Meckl.-Vorp.", "tier": "bronze", "count": 1, "threshold": 20,
     "dates": {"bronze": "10. Mär 2026"},
     "parks": [
         {"name": "Windpark Iven", "subtitle": "Vorpommern · 6 Anlagen"},
     ]},
    {"id": "hessen", "name": "Hessen", "tier": None, "count": 0, "threshold": 20},
    {"id": "rheinland-pfalz", "name": "Rheinland-Pf.", "tier": None, "count": 0, "threshold": 20},
    {"id": "saarland", "name": "Saarland", "tier": None, "count": 0, "threshold": 20},
    {"id": "thueringen", "name": "Thüringen", "tier": None, "count": 0, "threshold": 20},
    {"id": "sachsen-anhalt", "name": "Sachsen-Anh.", "tier": None, "count": 0, "threshold": 20},
    {"id": "baden-wuerttemberg", "name": "Baden-Württ.", "tier": None, "count": 0, "threshold": 20},
    {"id": "bremen", "name": "Bremen", "tier": None, "count": 0, "threshold": 20},
    {"id": "hamburg", "name": "Hamburg", "tier": None, "count": 0, "threshold": 20},
    {"id": "berlin", "name": "Berlin", "tier": None, "count": 0, "threshold": 20},
]

_EIGENSCHAFTEN = [
    {"id": "hoehenjaeger", "title": "Höhenjäger", "subtitle": "Nabenhöhe über 150 m",
     "count": 3, "goal": 3, "icon": "mountain"},
    {"id": "veteran", "title": "Veteran", "subtitle": "Baujahr vor 2000",
     "count": 3, "goal": 3, "icon": "clock"},
    {"id": "hochseekind", "title": "Hochseekind", "subtitle": "Offshore-Park",
     "count": 1, "goal": 1, "icon": "waves"},
    {"id": "gigant", "title": "Gigant", "subtitle": "Über 20 Anlagen",
     "count": 2, "goal": 3, "icon": "bar"},
    {"id": "hidden-gem", "title": "Hidden Gem", "subtitle": "Unter 5 Anlagen",
     "count": 1, "goal": 3, "icon": "gem"},
    {"id": "buergermacht", "title": "Bürgermacht", "subtitle": "Bürgerwindparks",
     "count": 0, "goal": 3, "icon": "people"},
]

_MOMENTE = [
    {"id": "erstkontakt", "title": "Erstkontakt", "subtitle": "Dein erster eingeloggter Windpark",
     "status": "Erlebt", "unlocked": True, "icon": "flag"},
    {"id": "tagesreise", "title": "Tagesreise", "subtitle": "3 Parks an einem Tag",
     "status": "Noch nicht erlebt", "unlocked": False, "icon": "sun"},
    {"id": "marathon", "title": "Marathon-Sammler", "subtitle": "50 Parks insgesamt",
     "status": "19/50", "unlocked": False, "icon": "medal"},
    {"id": "windkoenig", "title": "Windkönig", "subtitle": "Park in allen 16 Bundesländern",
     "status": "7/16", "unlocked": False, "icon": "crown"},
]


def _progress(earned: int, total: int, label: str) -> dict:
    return {"earnedCount": earned, "total": total, "label": label}


# Gemeinsame Park-Zusammenfassung aus echten Daten. region = haeufigstes
# Bundesland des Parks; die Offshore-EEZ wird als "Offshore" angezeigt.
_PARK_SUMMARY_TOP_SQL = text(
    """
    select w.windpark_id, w.name,
           count(*) as turbine_count,
           mode() within group (order by g.bundesland) as bundesland,
           bool_or(a.standort_typ = 'Windkraft auf See') as is_offshore
    from windpark w
    join anlage a on a.windpark_id = w.windpark_id
    left join gemeinde g on g.gemeindeschluessel = a.gemeindeschluessel
    group by w.windpark_id, w.name
    order by count(*) desc
    limit :lim
    """
)

_PARK_SEARCH_SQL = text(
    """
    select w.windpark_id, w.name,
           count(*) as turbine_count,
           mode() within group (order by g.bundesland) as bundesland,
           bool_or(a.standort_typ = 'Windkraft auf See') as is_offshore
    from windpark w
    join anlage a on a.windpark_id = w.windpark_id
    left join gemeinde g on g.gemeindeschluessel = a.gemeindeschluessel
    where w.name ilike :pattern
    group by w.windpark_id, w.name
    order by w.name
    limit 25
    """
)


def _region(bundesland: str | None, is_offshore: bool) -> str:
    if is_offshore:
        return "Offshore"
    return bundesland or "Unbekannt"


@app.get("/windparks/hub")
def windparks_hub() -> dict:
    # "recent"/"savedCount" gehoeren zur User-Schicht (Phase 5). Bis dahin echte
    # Parks als Platzhalter, damit die App reale, anklickbare Parks zeigt.
    with engine.connect() as conn:
        rows = conn.execute(_PARK_SUMMARY_TOP_SQL, {"lim": 5}).mappings().all()
    return {
        "savedCount": 0,
        "recent": [
            {
                "id": str(r["windpark_id"]),
                "name": r["name"],
                "region": _region(r["bundesland"], r["is_offshore"]),
                "turbineCount": r["turbine_count"],
                "saved": False,
            }
            for r in rows
        ],
    }


@app.get("/windparks/search")
def windparks_search(q: str = "") -> list:
    needle = q.strip()
    with engine.connect() as conn:
        if needle:
            rows = conn.execute(
                _PARK_SEARCH_SQL, {"pattern": f"%{needle}%"}).mappings().all()
        else:
            rows = conn.execute(
                _PARK_SUMMARY_TOP_SQL, {"lim": 25}).mappings().all()
    return [
        {"id": str(r["windpark_id"]), "name": r["name"], "region": _region(r["bundesland"], r["is_offshore"]), "type": "park"}
        for r in rows
    ]


@app.get("/windparks/saved")
def windparks_saved() -> list:
    # Echte "gespeicherte" Parks gibt es erst mit der User-Schicht (Phase 5);
    # bis dahin echte Parks als Platzhalter (distanceKm braucht Geo -> 0).
    with engine.connect() as conn:
        rows = conn.execute(_PARK_SUMMARY_TOP_SQL, {"lim": 5}).mappings().all()
    return [
        {
            "id": str(r["windpark_id"]),
            "name": r["name"],
            "region": _region(r["bundesland"], r["is_offshore"]),
            "distanceKm": 0,
            "turbineCount": r["turbine_count"],
        }
        for r in rows
    ]


# Tagesverlauf (MW) – im Mock für alle Parks gleich; Achsenmaximum 100.
_PARK_PRODUCTION = [18, 29, 41, 55, 66, 53, 59, 73, 84, 80, 64, 69]
_PARK_DISTANCE_SQL = text(
    """
    with park_coords as (
        select a.windpark_id,
               avg(a.breitengrad) as latitude,
               avg(a.laengengrad) as longitude
        from anlage a
        where a.windpark_id = :pid
          and a.breitengrad is not null
          and a.laengengrad is not null
        group by a.windpark_id
    )
    select round(
        6371 * acos(
            least(
                1.0,
                greatest(
                    -1.0,
                    cos(radians(:lat)) * cos(radians(latitude))
                    * cos(radians(longitude) - radians(:lng))
                    + sin(radians(:lat)) * sin(radians(latitude))
                )
            )
        )
    ) as distance_km
    from park_coords
    """
)
_PARK_NEARBY_SQL = text(
    """
    with park_coords as (
        select w.windpark_id,
               w.name,
               avg(a.breitengrad)                           as latitude,
               avg(a.laengengrad)                           as longitude,
               mode() within group (order by g.ort)         as ort,
               mode() within group (order by g.bundesland)  as bundesland,
               bool_or(a.standort_typ = 'Windkraft auf See') as is_offshore
        from windpark w
        join anlage a on a.windpark_id = w.windpark_id
        left join gemeinde g on g.gemeindeschluessel = a.gemeindeschluessel
        where a.breitengrad is not null
          and a.laengengrad is not null
        group by w.windpark_id, w.name
    )
    select windpark_id,
           name,
           ort,
           bundesland,
           is_offshore,
           round(
               6371 * acos(
                   least(
                       1.0,
                       greatest(
                           -1.0,
                           cos(radians(:lat)) * cos(radians(latitude))
                           * cos(radians(longitude) - radians(:lng))
                           + sin(radians(:lat)) * sin(radians(latitude))
                       )
                   )
               )
           ) as distance_km
    from park_coords
    order by distance_km asc, name asc
    limit 1
    """
)
_PARK_UMKREIS_SQL = text(
    """
    with park_coords as (
        select w.windpark_id,
               w.name,
               avg(a.breitengrad)                           as latitude,
               avg(a.laengengrad)                           as longitude,
               mode() within group (order by g.bundesland)  as bundesland,
               bool_or(a.standort_typ = 'Windkraft auf See') as is_offshore
        from windpark w
        join anlage a on a.windpark_id = w.windpark_id
        left join gemeinde g on g.gemeindeschluessel = a.gemeindeschluessel
        where a.breitengrad is not null
          and a.laengengrad is not null
        group by w.windpark_id, w.name
    ),
    mit_distanz as (
        select windpark_id,
               name,
               bundesland,
               is_offshore,
               6371 * acos(
                   least(
                       1.0,
                       greatest(
                           -1.0,
                           cos(radians(:lat)) * cos(radians(latitude))
                           * cos(radians(longitude) - radians(:lng))
                           + sin(radians(:lat)) * sin(radians(latitude))
                       )
                   )
               ) as distance_km
        from park_coords
    )
    select windpark_id,
           name,
           bundesland,
           is_offshore,
           round(distance_km) as distance_km
    from mit_distanz
    where distance_km <= :radius
    order by distance_km asc
    limit 100
    """
)
# /windparks/detail auf echte DB-Abfrage umgestellt (Vorlage fuer die uebrigen
# Endpunkte). Aus den MaStR-Stammdaten kommen Name, Lage, Status, Anlagenzahl und
# Leistung; die Zeitreihen-/Geo-Felder bleiben Platzhalter bis Phase 5.
_PARK_DETAIL_SQL = text(
    """
    select w.name,
           count(*)                                              as turbine_count,
           round(coalesce(sum(a.bruttoleistung_kw), 0) / 1000.0) as capacity_mw,
           mode() within group (order by a.status)               as status,
           mode() within group (order by g.ort)                  as ort,
           mode() within group (order by g.bundesland)           as bundesland,
           bool_or(a.standort_typ = 'Windkraft auf See')         as is_offshore
    from windpark w
    join anlage a on a.windpark_id = w.windpark_id
    left join gemeinde g on g.gemeindeschluessel = a.gemeindeschluessel
    where w.windpark_id = :pid
    group by w.name
    """
)


@app.get("/windparks/nearby")
def windparks_nearby(lat: float, lng: float) -> dict:
    with engine.connect() as conn:
        row = conn.execute(_PARK_NEARBY_SQL, {"lat": lat, "lng": lng}).mappings().first()
    if row is None:
        raise HTTPException(status_code=404, detail="Kein Windpark mit Geo-Daten gefunden")

    return {
        "id": str(row["windpark_id"]),
        "name": row["name"],
        "location": _region(row["bundesland"], row["is_offshore"]),
        "distanceKm": int(row["distance_km"] or 0),
    }


@app.get("/windparks/umkreis")
def windparks_umkreis(lat: float, lng: float, radius_km: float = 5.0) -> list:
    with engine.connect() as conn:
        rows = conn.execute(
            _PARK_UMKREIS_SQL, {"lat": lat, "lng": lng, "radius": radius_km}
        ).mappings().all()
    return [
        {
            "id": str(r["windpark_id"]),
            "name": r["name"],
            "location": _region(r["bundesland"], r["is_offshore"]),
            "distanceKm": int(r["distance_km"] or 0),
        }
        for r in rows
    ]


@app.get("/windparks/detail/{park_id}")
def windparks_detail(park_id: int, lat: float | None = None, lng: float | None = None) -> dict:
    with engine.connect() as conn:
        row = conn.execute(_PARK_DETAIL_SQL, {"pid": park_id}).mappings().first()
        distance_km = 0
        if lat is not None and lng is not None and row is not None and not row["is_offshore"]:
            distance_row = conn.execute(
                _PARK_DISTANCE_SQL,
                {"pid": park_id, "lat": lat, "lng": lng},
            ).mappings().first()
            if distance_row is not None and distance_row["distance_km"] is not None:
                distance_km = int(distance_row["distance_km"])
    if row is None:
        raise HTTPException(status_code=404, detail="Windpark nicht gefunden")

    capacity_mw = int(row["capacity_mw"] or 0)
    if row["is_offshore"]:
        location = "Offshore"
    else:
        location = ", ".join(p for p in (row["ort"], row["bundesland"]) if p)
    # grobe Schaetzung: ~2000 Volllaststunden/Jahr, ~3,5 MWh/Haushalt/Jahr
    households = round(capacity_mw * 2000 / 3.5)

    return {
        "id": str(park_id),
        "name": row["name"],
        "location": location,
        "status": row["status"],
        "turbineCount": row["turbine_count"],
        "capacityMw": capacity_mw,
        "householdsLabel": f"~{households:,}".replace(",", "."),
        # --- noch Platzhalter: kommen aus Zeitreihen/Geo (Phase 5) ---
        "distanceKm": distance_km,
        "todayProduction": _PARK_PRODUCTION,
        "currentIndex": 9,
        "productionMaxMw": 100,
        "funFact": "Fun-Fact folgt aus der Inhalts-Quelle.",
        "photoLabel": f"Park-Foto · {row['name'][:24]}",
    }


# Park-Live: Stammdaten + Geometrie je Anlage (Erzeugung wird hochgerechnet).
_PARK_LIVE_SQL = text(
    """
    select w.name              as park_name,
           a.status            as status,
           a.bruttoleistung_kw as leistung_kw,
           a.rotordurchmesser_m as rotor_m,
           a.nabenhoehe_m      as nabe_m,
           a.breitengrad       as lat,
           a.laengengrad       as lon,
           a.standort_typ      as standort_typ,
           g.ort               as ort,
           g.bundesland        as bundesland
    from windpark w
    join anlage a on a.windpark_id = w.windpark_id
    left join gemeinde g on g.gemeindeschluessel = a.gemeindeschluessel
    where w.windpark_id = :pid
    """
)

# UI-Reihenfolge der vier Status-Kacheln -> echte MaStR-Status („Wartung" gibt
# es in den Stammdaten nicht, dafuer „In Planung").
_LIVE_STATUS = {
    "In Betrieb": "statusOperating",
    "In Planung": "statusPlanned",
    "Vorübergehend stillgelegt": "statusTempOff",
    "Endgültig stillgelegt": "statusPermOff",
}


def _mean(values: list[float]) -> float:
    return sum(values) / len(values)


@app.get("/windparks/{park_id}/live")
def windparks_live(park_id: int) -> dict:
    with engine.connect() as conn:
        rows = conn.execute(_PARK_LIVE_SQL, {"pid": park_id}).mappings().all()
    if not rows:
        raise HTTPException(status_code=404, detail="Windpark nicht gefunden")

    is_offshore = any(r["standort_typ"] == "Windkraft auf See" for r in rows)
    orte = [r["ort"] for r in rows if r["ort"]]
    laender = [r["bundesland"] for r in rows if r["bundesland"]]
    ort = max(set(orte), key=orte.count) if orte else None
    bundesland = max(set(laender), key=laender.count) if laender else None
    location = "Offshore" if is_offshore else ", ".join(
        p for p in (ort, bundesland) if p)

    total = len(rows)
    capacity_mw = sum(float(r["leistung_kw"] or 0) for r in rows) / 1000.0

    status_counts = {key: 0 for key in _LIVE_STATUS.values()}
    for r in rows:
        key = _LIVE_STATUS.get(r["status"])
        if key:
            status_counts[key] += 1

    base = {
        "parkName": rows[0]["park_name"],
        "parkSubtitle": f"{location} · {total} Anlagen · {_de(capacity_mw)} MW",
        "statusTotal": total,
        **status_counts,
    }

    # Erzeugung nur aus In-Betrieb-Anlagen mit Geometrie hochrechnen.
    betrieb = [r for r in rows if r["status"] == "In Betrieb"]
    geo = [r for r in betrieb if r["lat"] is not None and r["lon"] is not None]
    rotoren = [float(r["rotor_m"]) for r in betrieb if r["rotor_m"] is not None]
    naben = [float(r["nabe_m"]) for r in betrieb if r["nabe_m"] is not None]

    if not geo or not rotoren:
        return {
            **base,
            "available": False,
            "unavailableTitle": "Modellrechnung nicht möglich",
            "unavailableBody": "Für diesen Park fehlen Standort- oder "
            "Anlagendaten (Koordinaten/Rotordurchmesser), daher lässt sich die "
            "Erzeugung nicht hochrechnen.",
        }

    mean_rotor = _mean(rotoren)
    mean_hub = _mean(naben) if naben else 100.0
    turbines = [
        (
            float(r["rotor_m"]) if r["rotor_m"] is not None else mean_rotor,
            float(r["nabe_m"]) if r["nabe_m"] is not None else mean_hub,
            float(r["leistung_kw"] or 0),
        )
        for r in betrieb
    ]

    try:
        prod = wetter.fetch_park_production(
            _mean([float(r["lat"]) for r in geo]),
            _mean([float(r["lon"]) for r in geo]),
            turbines,
        )
    except Exception:
        return {
            **base,
            "available": False,
            "unavailableTitle": "Live-Schätzung nicht verfügbar",
            "unavailableBody": "Der Wetterdienst ist gerade nicht erreichbar. "
            "Bitte später erneut versuchen.",
        }

    current_mw = prod["current_mw"]
    # gerundet, damit das „~" zur Schätzung passt (keine Schein-Genauigkeit):
    people = round(current_mw * 1000 / 0.17, -2)   # ~0,17 kW/Einwohner (~1.500 kWh/a)
    machines = round(current_mw * 1000 / 2.3, -1)  # ~2,3 kW je Waschmaschine

    return {
        **base,
        "available": True,
        "modelLabel": "Live-Schätzung",
        "footnote": "Hochgerechnet aus Live-Wetter (open-meteo) + Anlagendaten "
        "— keine Messung.",
        "currentMw": round(current_mw, 3),
        "capacityPercent": round(prod["capacity_percent"]),
        "windSpeed": round(prod["wind_speed"], 1),
        "peopleSupplied": f"~{_de(people, 0)}",
        "washingMachines": f"~{_de(machines, 0)}",
        "today": prod["today"],
        "currentIndex": prod["current_index"],
        "todayMaxMw": prod["today_max"],
    }


# Park-Wirkung: §6-EEG-Gemeindezahlung + CO₂ als Modellrechnung aus MaStR.
# Jahresenergie = Bestand-Leistung × 8.760 h × Kapazitätsfaktor
# (Onshore 0,25 / Offshore 0,45 – realistische Auslastung statt Nennleistung).
_PARK_IMPACT_SQL = text(
    """
    select w.name              as park_name,
           a.status            as status,
           a.bruttoleistung_kw as leistung_kw,
           a.standort_typ      as standort_typ,
           g.ort               as ort,
           g.bundesland        as bundesland,
           g.gemeinde_name     as gemeinde_name
    from windpark w
    join anlage a on a.windpark_id = w.windpark_id
    left join gemeinde g on g.gemeindeschluessel = a.gemeindeschluessel
    where w.windpark_id = :pid
    """
)

_HOURS_YEAR = 8760
_CF_ONSHORE = 0.25         # Kapazitätsfaktor Onshore (~2.190 Volllaststunden)
_CF_OFFSHORE = 0.45        # Kapazitätsfaktor Offshore (~3.940 Volllaststunden)
_EEG_CT = 0.002            # €/kWh nach §6 EEG (0,2 ct)
_CO2_PRO_MWH = 0.37        # t CO₂ je MWh (Strommix-Faktor)
_CO2_PRO_AUTO = 2.0        # t CO₂ je Auto und Jahr
_KOSTEN_SPIELPLATZ = 30_000
_KOSTEN_BAUM = 100
_KOSTEN_KLASSENZIMMER = 30_000


@app.get("/windparks/{park_id}/impact")
def windparks_impact(park_id: int) -> dict:
    with engine.connect() as conn:
        rows = conn.execute(_PARK_IMPACT_SQL, {"pid": park_id}).mappings().all()
    if not rows:
        raise HTTPException(status_code=404, detail="Windpark nicht gefunden")

    is_offshore = any(r["standort_typ"] == "Windkraft auf See" for r in rows)
    orte = [r["ort"] for r in rows if r["ort"]]
    laender = [r["bundesland"] for r in rows if r["bundesland"]]
    ort = max(set(orte), key=orte.count) if orte else None
    bundesland = max(set(laender), key=laender.count) if laender else None
    location = "Offshore" if is_offshore else ", ".join(
        p for p in (ort, bundesland) if p)
    total_mw = sum(float(r["leistung_kw"] or 0) for r in rows) / 1000.0

    # Dominante Gemeinde (meiste Anlagen) als Empfängerin der §6-Zahlung.
    gemeinden = [r["gemeinde_name"] for r in rows if r["gemeinde_name"]]
    gemeinde = max(set(gemeinden), key=gemeinden.count) if gemeinden else None

    # Jahresenergie aus dem Bestand (In Betrieb + vorübergehend stillgelegt),
    # je Anlage mit Kapazitätsfaktor nach Standort (Onshore/Offshore).
    jahres_kwh = sum(
        float(r["leistung_kw"] or 0) * _HOURS_YEAR
        * (_CF_OFFSHORE if r["standort_typ"] == "Windkraft auf See" else _CF_ONSHORE)
        for r in rows
        if r["status"] in _BESTAND
    )
    betrag = jahres_kwh * _EEG_CT
    # Angezeigter Betrag wird auf volle 100 € abgerundet (nie aufgerundet, um
    # keine höhere Zahlung zu suggerieren als tatsächlich anfällt); die "Davon
    # könnte …"-Posten werden aus demselben Betrag abgeleitet, damit sich die
    # Zahlen für Nutzer:innen zusammenrechnen.
    betrag_gerundet = betrag // 100 * 100
    if betrag_gerundet <= 0:
        # Kein nennenswerter Bestand (alles in Planung/stillgelegt oder nur
        # winzige Leistung) -> ehrlicher Hinweis statt Null-Zahlen.
        return {
            "available": False,
            "parkName": rows[0]["park_name"],
            "parkSubtitle": f"{location} · {len(rows)} Anlagen · {_de(total_mw)} MW",
            "warningTitle": "Keine Wirkungs-Hochrechnung möglich",
            "warningBody": "Für diesen Park ist im Bestand (in Betrieb oder "
            "vorübergehend stillgelegt) keine nennenswerte Leistung erfasst, "
            "daher lässt sich weder die §6-Zahlung noch die CO₂-Ersparnis "
            "sinnvoll hochrechnen.",
        }
    co2_t = jahres_kwh / 1000.0 * _CO2_PRO_MWH
    autos = co2_t / _CO2_PRO_AUTO
    auslastung = "~45 % (Offshore)" if is_offshore else "~25 % (Onshore)"

    if gemeinde:
        community_note = f"Nach §6 EEG · 0,2 ct/kWh an Gemeinde {gemeinde}"
        finance_heading = f"DAVON KÖNNTE {gemeinde.upper()} FINANZIEREN"
    else:
        community_note = "Nach §6 EEG · 0,2 ct/kWh an deine Gemeinde"
        finance_heading = "DAVON KÖNNTE DEINE GEMEINDE FINANZIEREN"

    return {
        "available": True,
        "parkName": rows[0]["park_name"],
        "parkSubtitle": f"{location} · {len(rows)} Anlagen · {_de(total_mw)} MW",
        "warningTitle": "Modellrechnung zur Veranschaulichung",
        "warningBody": "Die hier verwendeten Werte basieren nicht auf "
        "Echtzeitdaten, sondern auf einer Modellrechnung mit konstanter "
        f"Auslastung von {auslastung}. Annahmen: §6 EEG 0,2 ct/kWh, "
        "CO₂-Faktor 0,37 t/MWh, 2,0 t CO₂ je Auto und Jahr.",
        "communityLabel": f"FÜR DEINE GEMEINDE {datetime.now(_BERLIN).year}",
        "communityAmount": f"{_de(betrag_gerundet, 0)} €",
        "communityNote": community_note,
        "financeHeading": finance_heading,
        "financeItems": [
            {
                "icon": "home",
                "title": f"{_de(betrag_gerundet // _KOSTEN_SPIELPLATZ, 0)} Spielplätze",
                "subtitle": "à ~30.000 €",
            },
            {
                "icon": "tree",
                "title": f"{_de(betrag_gerundet // _KOSTEN_BAUM, 0)} Bäume",
                "subtitle": f"à ~{_de(_KOSTEN_BAUM, 0)} € · für die Gemeinde",
            },
            {
                "icon": "screen",
                "title": f"{_de(betrag_gerundet // _KOSTEN_KLASSENZIMMER, 0)} "
                "Klassenzimmer-Renovierungen",
                "subtitle": "à ~30.000 €",
            },
        ],
        "funFact": f"Der Park spart jährlich rund {_de(round(co2_t, -2), 0)} t "
        f"CO₂ – das entspricht {_de(round(autos, -2), 0)} Autos.",
    }


_PARK_SIZE_SQL = text(
    """
    select w.name               as park_name,
           a.status             as status,
           a.bruttoleistung_kw  as leistung_kw,
           a.nabenhoehe_m        as nabe_m,
           a.rotordurchmesser_m  as rotor_m,
           a.typenbezeichnung    as typ,
           a.standort_typ       as standort_typ,
           g.ort                as ort,
           g.bundesland         as bundesland
    from windpark w
    join anlage a on a.windpark_id = w.windpark_id
    left join gemeinde g on g.gemeindeschluessel = a.gemeindeschluessel
    where w.windpark_id = :pid
    """
)

# Feste Vergleichswerte (keine MaStR-Daten) – Höhen bis zur Spitze.
_LANDMARKS = [
    {"name": "Brandenburger Tor", "heightMeters": 26, "kind": "brandenburger"},
    {"name": "Berliner Hochhaus", "heightMeters": 80, "kind": "hochhaus"},
    {"name": "Kölner Dom", "heightMeters": 157, "kind": "dom"},
]
# Generische Sicht-Größen-Illustration (parkunabhängig).
_DISTANCES = [
    {"label": "500 m", "note": "Direkter Nachbar", "scale": 1.0},
    {"label": "2 km", "note": "Gut erkennbar", "scale": 0.42},
    {"label": "10 km", "note": "Horizont", "scale": 0.16},
]


@app.get("/windparks/{park_id}/size")
def windparks_size(park_id: int) -> dict:
    with engine.connect() as conn:
        rows = conn.execute(_PARK_SIZE_SQL, {"pid": park_id}).mappings().all()
    if not rows:
        raise HTTPException(status_code=404, detail="Windpark nicht gefunden")

    is_offshore = any(r["standort_typ"] == "Windkraft auf See" for r in rows)
    orte = [r["ort"] for r in rows if r["ort"]]
    laender = [r["bundesland"] for r in rows if r["bundesland"]]
    ort = max(set(orte), key=orte.count) if orte else None
    bundesland = max(set(laender), key=laender.count) if laender else None
    location = "Offshore" if is_offshore else ", ".join(
        p for p in (ort, bundesland) if p)
    total_mw = sum(float(r["leistung_kw"] or 0) for r in rows) / 1000.0
    subtitle = f"{location} · {len(rows)} Anlagen · {_de(total_mw)} MW"

    # Repräsentative Anlage = höchste Nabenhöhe im Bestand.
    candidates = [
        r for r in rows if r["status"] in _BESTAND and r["nabe_m"] is not None]
    if not candidates:
        return {
            "available": False,
            "parkName": rows[0]["park_name"],
            "parkSubtitle": subtitle,
            "distances": _DISTANCES,
            "unavailableTitle": "Kein Größenvergleich möglich",
            "unavailableBody": "Für die Anlagen dieses Parks ist keine "
            "Nabenhöhe erfasst, daher lässt sich der Maßstabsvergleich nicht "
            "darstellen.",
        }

    top = max(candidates, key=lambda r: float(r["nabe_m"]))
    nabe = round(float(top["nabe_m"]))
    rotor = round(float(top["rotor_m"])) if top["rotor_m"] is not None else None
    spec = [f"Anlagentyp: {top['typ'] or 'unbekannt'}", f"Nabenhöhe {nabe} m"]
    if rotor is not None:
        spec.append(f"Rotor {rotor} m")

    buildings = [
        {**lm, "heightLabel": f"{lm['heightMeters']} m", "highlight": False}
        for lm in _LANDMARKS
    ]
    buildings.append({
        "name": "Diese Anlage",
        "heightMeters": nabe,
        "heightLabel": f"{nabe} m",
        "kind": "turbine",
        "highlight": True,
    })
    buildings.sort(key=lambda b: b["heightMeters"])  # aufsteigend

    return {
        "available": True,
        "parkName": rows[0]["park_name"],
        "parkSubtitle": subtitle,
        "turbineSpec": " · ".join(spec),
        "buildings": buildings,
        "distances": _DISTANCES,
    }


# Technik-Tab: alle *gebauten* Anlagen eines Parks (nur „In Planung" raus),
# gruppiert nach exakter Typenbezeichnung. Reine MaStR-Faktenanzeige.
_GEBAUT = ["In Betrieb", "Vorübergehend stillgelegt", "Endgültig stillgelegt"]

_PARK_TECH_SQL = text(
    """
    select w.name              as park_name,
           a.status            as status,
           a.typenbezeichnung  as typ,
           h.name              as hersteller,
           a.bruttoleistung_kw as leistung_kw,
           a.nabenhoehe_m      as nabe_m,
           a.rotordurchmesser_m as rotor_m,
           a.inbetriebnahmedatum as ibn,
           a.spannungsebene    as spannung,
           a.standort_typ      as standort_typ,
           g.ort               as ort,
           g.bundesland        as bundesland
    from windpark w
    join anlage a on a.windpark_id = w.windpark_id
    left join hersteller h on h.hersteller_id = a.hersteller_id
    left join gemeinde g on g.gemeindeschluessel = a.gemeindeschluessel
    where w.windpark_id = :pid
    """
)


def _num(v: float) -> str:
    """Ganzzahl ohne Nachkommastelle, sonst mit einer (deutsch)."""
    return str(int(v)) if float(v) == int(v) else _de(v, 1)


def _range(values: list, unit: str) -> str:
    """„min–max EINHEIT" (oder Einzelwert); leere Liste -> n.v."""
    if not values:
        return "n.v."
    lo, hi = min(values), max(values)
    return f"{_num(lo)} {unit}" if lo == hi else f"{_num(lo)}–{_num(hi)} {unit}"


def _leistung(values_kw: list) -> str:
    """Nennleistung als MW (>=1000 kW) bzw. kW; mit Bereich bei Streuung."""
    if not values_kw:
        return "n.v."
    lo, hi = min(values_kw), max(values_kw)
    if hi >= 1000:
        lo_s, hi_s, unit = _de(lo / 1000), _de(hi / 1000), "MW"
    else:
        lo_s, hi_s, unit = str(round(lo)), str(round(hi)), "kW"
    return f"{lo_s} {unit}" if lo == hi else f"{lo_s}–{hi_s} {unit}"


@app.get("/windparks/{park_id}/tech")
def windparks_tech(park_id: int) -> dict:
    with engine.connect() as conn:
        rows = conn.execute(_PARK_TECH_SQL, {"pid": park_id}).mappings().all()
    if not rows:
        raise HTTPException(status_code=404, detail="Windpark nicht gefunden")

    is_offshore = any(r["standort_typ"] == "Windkraft auf See" for r in rows)
    orte = [r["ort"] for r in rows if r["ort"]]
    laender = [r["bundesland"] for r in rows if r["bundesland"]]
    ort = max(set(orte), key=orte.count) if orte else None
    bundesland = max(set(laender), key=laender.count) if laender else None
    location = "Offshore" if is_offshore else ", ".join(
        p for p in (ort, bundesland) if p)

    gebaut = [r for r in rows if r["status"] in _GEBAUT]
    turbine_count = len(gebaut)
    capacity_mw = sum(float(r["leistung_kw"] or 0) for r in gebaut) / 1000.0
    wort = "Anlage" if turbine_count == 1 else "Anlagen"
    subtitle = location if turbine_count == 0 else (
        f"{location} · {turbine_count} {wort} · {_de(capacity_mw)} MW")

    # Nach exakter Typenbezeichnung gruppieren (None -> ein „nicht erfasst"-Topf).
    groups: dict = {}
    for r in gebaut:
        groups.setdefault(r["typ"], []).append(r)

    types = []
    for typ, grp in groups.items():
        herst = [g["hersteller"] for g in grp if g["hersteller"]]
        manufacturer = max(set(herst), key=herst.count) if herst else None

        naben = [float(g["nabe_m"]) for g in grp if g["nabe_m"] is not None]
        rotoren = [float(g["rotor_m"]) for g in grp if g["rotor_m"] is not None]
        leistungen = [float(g["leistung_kw"]) for g in grp
                      if g["leistung_kw"] is not None]
        jahre = [g["ibn"].year for g in grp if g["ibn"] is not None]
        spannungen = sorted({g["spannung"] for g in grp if g["spannung"]})
        ibn = "n.v." if not jahre else (
            str(min(jahre)) if min(jahre) == max(jahre)
            else f"{min(jahre)}–{max(jahre)}")

        specs = [
            {"label": "Nabenhöhe", "value": _range(naben, "m")},
            {"label": "Rotordurchmesser", "value": _range(rotoren, "m")},
            {"label": "Nennleistung pro Anlage", "value": _leistung(leistungen)},
            {"label": "Inbetriebnahme", "value": ibn},
            {"label": "Spannungsebene",
             "value": " / ".join(spannungen) if spannungen else "n.v."},
        ]
        incomplete = manufacturer is None or any(
            s["value"] == "n.v." for s in specs)

        types.append({
            "id": typ or "unbekannt",
            "name": typ or "Typ nicht erfasst",
            "count": len(grp),
            "manufacturer": manufacturer,
            "specs": specs,
            "incomplete": incomplete,
        })

    types.sort(key=lambda t: (-t["count"], t["name"]))

    return {
        "parkName": rows[0]["park_name"],
        "parkSubtitle": subtitle,
        "typeCount": len(types),
        "turbineCount": turbine_count,
        "types": types,
    }


@app.get("/analysen/hub")
def analysen_hub() -> dict:
    jahr_sql = text(
        """
        select extract(year from inbetriebnahmedatum)::int as jahr,
               sum(bruttoleistung_kw) / 1e6 as gw
        from anlage
        where status = any(:bestand) and standort_typ = 'Windkraft an Land'
          and inbetriebnahmedatum is not null
          and extract(year from inbetriebnahmedatum) between 1990 and 2025
        group by jahr order by jahr
        """
    )
    herst_sql = text(
        """
        select h.name, sum(a.bruttoleistung_kw) / 1e6 as gw
        from anlage a join hersteller h on h.hersteller_id = a.hersteller_id
        where a.status = any(:bestand) and a.standort_typ = 'Windkraft an Land'
        group by h.name
        """
    )
    with engine.connect() as conn:
        jahre = {j: float(g) for j, g in conn.execute(jahr_sql, {"bestand": _BESTAND})}
        gesamt_gw = float(conn.execute(
            text("select sum(bruttoleistung_kw)/1e6 from anlage where status = any(:bestand) "
                 "and standort_typ = 'Windkraft an Land'"),
            {"bestand": _BESTAND}).scalar() or 0)
        b_gesamt, b_buerger = conn.execute(
            text(_BUERGER_REGEX), {"bestand": _BESTAND}).one()
        herst_rows = conn.execute(herst_sql, {"bestand": _BESTAND}).all()

    # Jahresreihe -> kumuliert / Trend / Sparkline
    years = sorted(jahre)
    laufend, cumulative = 0.0, []
    for y in years:
        laufend += jahre[y]
        cumulative.append(round(laufend, 1))
    add_2025 = jahre.get(2025, 0.0)
    kum_2024 = sum(jahre[y] for y in years if y <= 2024)
    trend = add_2025 / kum_2024 * 100 if kum_2024 else 0.0

    buerger_pct = b_buerger / b_gesamt * 100 if b_gesamt else 0.0

    # Hersteller-Abdeckung: Top-6-Marken
    gw_je_marke: dict[str, float] = {}
    for name, gw in herst_rows:
        gw_je_marke.setdefault(_marke(name), 0.0)
        gw_je_marke[_marke(name)] += float(gw or 0)
    herst_total = sum(gw_je_marke.values()) or 1.0
    top6 = sorted((g for m, g in gw_je_marke.items() if m != "Sonstige"), reverse=True)[:6]

    # Live-Erzeugung: identischer Wert wie im Detail-Screen (/analysen/live),
    # damit Kachel und aufgeklappte Ansicht übereinstimmen. SMARD-Ausfall ->
    # ehrliches "n. v." statt eines hartkodierten Platzhalters.
    try:
        live_now_gw = smard.fetch_live()["wind_now_mw"] / 1000
        live_value = f"{_de(live_now_gw)} GW"
    except Exception:
        live_value = "n. v."

    return {
        "totalGw": f"{_de(gesamt_gw)} GW",
        "trendLabel": f"+{_de(trend)} % vs. Vorjahr",
        "sparkline": cumulative[-13:],
        "cards": [
            {
                "value": f"+{_de(add_2025)} GW",
                "sub": "2025 hinzugebaut",
                "title": "Ausbau-Zeitstrahl",
                "desc": "Kapazität seit 1990 in Deutschland",
                "color": "white",
                "source": "MaStR",
                "route": "ausbau",
            },
            {
                "value": live_value,
                "sub": "jetzt",
                "title": "Live-Erzeugung",
                "desc": "Wie viel Strom liefert Wind gerade?",
                "color": "brown",
                "source": "Live-API",
                "route": "live",
            },
            {
                "value": f"{_de(buerger_pct)} %",
                "sub": "in Bürgerhand",
                "title": "Bürgerenergie-Anteil",
                "desc": "Wieviel Wind gehört der Bevölkerung?",
                "color": "lightGreen",
                "source": "MaStR",
                "route": "buergerenergie",
            },
            {
                "value": f"{len(top6)} Hersteller",
                "sub": f"decken {round(sum(top6) / herst_total * 100)} %",
                "title": "Hersteller-Landschaft",
                "desc": "Welche Hersteller liefern die Anlagen?",
                "color": "blue",
                "source": "MaStR",
                "route": "hersteller",
            },
        ],
    }


# Installierte Wind-Leistung (Brutto, Bestand) aus dem MaStR — identische Query
# wie der Ausbau-Zeitstrahl, damit Zähler (SMARD-Live) und Nenner konsistent sind.
_INSTALLED_GW_SQL = text(
    "select sum(bruttoleistung_kw) / 1e6 from anlage "
    "where status = any(:bestand) and standort_typ = 'Windkraft an Land'"
)


@app.get("/analysen/live")
def analysen_live() -> dict:
    try:
        live = smard.fetch_live()
    except Exception as exc:  # SMARD nicht erreichbar und kein Cache-Stand
        raise HTTPException(status_code=503, detail="SMARD nicht erreichbar") from exc

    with engine.connect() as conn:
        installed_gw = float(conn.execute(_INSTALLED_GW_SQL, {"bestand": _BESTAND}).scalar())

    wind_now_gw = live["wind_now_mw"] / 1000
    capacity_fraction = wind_now_gw / installed_gw if installed_gw else 0.0
    consumption_pct = (
        live["wind_now_mw"] / live["load_now_mw"] * 100 if live["load_now_mw"] else 0.0
    )
    price_ct = live["price_now_eur"] / 10

    # Tagesverlauf: dynamische Achsen (glatter y-Max, echte Uhrzeiten + "jetzt").
    today = live["today_gw"]
    nice_max = max(10, math.ceil(max(today) / 10) * 10) if today else 10
    today_ts = live["today_ts"]
    x_anchor = [today_ts[i] for i in (0, 6, 12, 18) if i < len(today_ts)]
    x_labels = [_hh(ts) for ts in x_anchor] + ["jetzt"]

    # Preiseffekt: Reduktion ggü. Flaute-Baseline (ct/kWh). Unter ~0,2 ct oder
    # ohne belastbare Baseline -> neutraler Hinweis statt irreführender Zahl.
    baseline_eur = live["baseline_eur"]
    reduction_ct = (baseline_eur - live["price_now_eur"]) / 10 if baseline_eur else 0.0
    if reduction_ct > 0.2:
        price_reduction = f"↓ −{_de(reduction_ct)} ct durch Wind"
    else:
        price_reduction = "aktuell kein messbarer Effekt"

    return {
        "subtitle": f"Bundesweit · aktualisiert {_fresh(live['latest_ts'])}",
        "gaugeValue": _de(wind_now_gw),
        "gaugeUnit": f"GW von {_de(installed_gw)} GW",
        "gaugeFraction": round(min(1.0, capacity_fraction), 3),
        "capacityLabel": f"{_de(capacity_fraction * 100)} %",
        "consumptionValue": f"{_de(consumption_pct, 0)} %",
        "consumptionSub": "des Stromverbrauchs",
        "today": today,
        "currentIndex": len(today) - 1,
        "todayMax": float(nice_max),
        "currentTooltip": f"{_de(wind_now_gw)} GW",
        "yLabels": [str(nice_max), str(nice_max // 2), "0"],
        "xLabels": x_labels,
        "chartUnit": "Erzeugte Leistung in GW",
        "priceValue": f"{_de(price_ct)} ct",
        "priceUnit": "/ kWh Börsenstrompreis",
        "priceReduction": price_reduction,
        "priceBodyPre": "Je mehr Wind im Netz, desto günstiger der Strom an der Börse.",
        "priceDisclaimer": "Dieses Feature zeigt den Effekt auf den Börsenstrompreis. "
        "Dies entspricht nicht dem Preis für Endkunden.",
    }


@app.get("/analysen/ausbau")
def analysen_ausbau() -> dict:
    jahr_sql = text(
        """
        select extract(year from inbetriebnahmedatum)::int as jahr,
               sum(bruttoleistung_kw) / 1e6 as gw
        from anlage
        where status = any(:bestand)
          and standort_typ = 'Windkraft an Land'
          and inbetriebnahmedatum is not null
          and extract(year from inbetriebnahmedatum) between 1990 and 2025
        group by jahr order by jahr
        """
    )
    gesamt_sql = text(
        "select sum(bruttoleistung_kw) / 1e6, count(*) "
        "from anlage where status = any(:bestand) "
        "and standort_typ = 'Windkraft an Land'"
    )
    # Wachstumssieger 2025: nur Onshore-Bundesländer (Offshore ausgeschlossen).
    sieger_sql = text(
        """
        select region, sum(gw) as gw from (
            select g.bundesland as region,
                   a.bruttoleistung_kw / 1e6 as gw
            from anlage a
            left join gemeinde g on g.gemeindeschluessel = a.gemeindeschluessel
            where a.status = any(:bestand)
              and a.standort_typ = 'Windkraft an Land'
              and extract(year from a.inbetriebnahmedatum) = 2025
        ) t
        where region is not null
        group by region order by gw desc limit 5
        """
    )
    with engine.connect() as conn:
        jahre = conn.execute(jahr_sql, {"bestand": _BESTAND}).all()
        gesamt_gw, anlagen = conn.execute(gesamt_sql, {"bestand": _BESTAND}).one()
        sieger = conn.execute(sieger_sql, {"bestand": _BESTAND}).all()

    years = [j for j, _ in jahre]
    yearly = [round(float(gw), 2) for _, gw in jahre]
    cumulative, laufend = [], 0.0
    for gw in yearly:
        laufend += gw
        cumulative.append(round(laufend, 1))
    idx = sorted({0, len(years) // 3, 2 * len(years) // 3, len(years) - 1})
    year_labels = [str(years[i]) for i in idx] if years else []

    max_gw = float(sieger[0][1]) if sieger else 1.0
    leaders = [
        {
            "region": region,
            "label": f"+{_de(float(gw))} GW",
            "fraction": round(float(gw) / max_gw, 2),
            "highlight": i < 2,
        }
        for i, (region, gw) in enumerate(sieger)
    ]

    return {
        "subtitle": f"Installierte Leistung seit {years[0] if years else 1990}",
        "totalGw": f"{_de(float(gesamt_gw))} GW",
        "totalSub": f"{_de(anlagen, 0)} Anlagen · Stand 2025",
        "yearly": yearly,
        "yearlyMax": 10,
        "yearLabels": year_labels,
        "cumulative": cumulative,
        "leaders": leaders,
    }


# Bürgerenergie-Heuristik (Parkebene): Ein Windpark gilt als "in Bürgerhand",
# wenn mind. eine seiner Anlagen einen Betreiber mit "Bürger" im Namen ODER der
# Rechtsform "GbR" (als Wortgrenze) hat ODER der Windpark-Name "Bürger" enthält.
# Eine separate Rechtsform-Spalte gibt es nicht -> aus dem Namen. Gezählt werden
# Parks (group by windpark_id), nicht Anlagen.
_BUERGER_REGEX = r"select count(*) as gesamt, count(*) filter (where ist_buerger) as buerger from (select w.windpark_id, bool_or(b.name ~* 'bürger' or b.name ~* '\ygbr\y' or w.name ~* 'bürger') as ist_buerger from anlage a left join betreiber b using (betreiber_mastr_nr) left join windpark w using (windpark_id) where a.status = any(:bestand) and a.standort_typ = 'Windkraft an Land' group by w.windpark_id) parks"


@app.get("/analysen/buergerenergie")
def analysen_buergerenergie() -> dict:
    with engine.connect() as conn:
        gesamt, buerger = conn.execute(text(_BUERGER_REGEX), {"bestand": _BESTAND}).one()
    uebrige = gesamt - buerger
    pct = buerger / gesamt * 100 if gesamt else 0.0
    return {
        "subtitle": "Wem gehören Deutschlands Windräder?",
        "donutFraction": round(buerger / gesamt, 3) if gesamt else 0.0,
        "centerValue": f"{_de(pct)} %",
        "centerSub": "in Bürgerhand",
        "summaryValue": _de(buerger, 0),
        "summaryText": "Windparks sind in Bürgerhand.",
        "breakdown": [
            {"name": "In Bürgerhand", "anlagen": f"{_de(buerger, 0)} Windparks",
             "percent": f"{_de(pct)} %", "color": "green"},
            {"name": "Übrige Parks", "anlagen": f"{_de(uebrige, 0)} Windparks",
             "percent": f"{_de(100 - pct)} %", "color": "grey"},
        ],
        "funFactPre": "",
        "funFactBold": "Der Wind gehört allen – warum nicht auch die Windräder?",
        "funFactRest": "\n\nEin Bürgerwindpark ist ein Windpark, an dem sich die "
        "Menschen vor Ort direkt beteiligen können – als Mit-Eigentümer:innen. "
        "Dadurch bleibt die Wertschöpfung dort, wo die Anlagen stehen: in der Region.",
        "funFactSource": "",
    }


@app.get("/analysen/investieren")
async def analysen_investieren() -> dict:
    await asyncio.sleep(0.4)
    return {
        "subtitle": "Bundesweit · aktualisiert vor 47 s",
        "infoTitle": "Windkraft, die dir auch wirklich gehört.",
        "infoBody": "Bei Bürgerenergieprojekten kannst du dich ab kleinen "
        "Beträgen an einem Windpark beteiligen – als Mit-Eigentümer:in, nicht "
        "als Anleger:in eines Fonds.",
        "benefits": [
            {"icon": "euro", "title": "3 – 5 % Rendite p. a.", "desc": "Stabile, planbare Erträge über 15 – 20 Jahre Laufzeit."},
            {"icon": "home", "title": "Wertschöpfung bleibt vor Ort", "desc": "Pacht, Steuern und Gewinne fließen in deine Region."},
            {"icon": "people", "title": "Stimme & Mitsprache", "desc": "Eine Stimme pro Mitglied – unabhängig von der Beteiligungshöhe."},
            {"icon": "globe", "title": "Klimaschutz mit eigenem Anteil", "desc": "Deine kWh, deine CO₂-Ersparnis – messbar in der App."},
            {"icon": "shield", "title": "78 % Akzeptanz im Umfeld", "desc": "Bürgerwindparks führen zu deutlich weniger Konflikten."},
        ],
        "filters": ["In meiner Region", "< 500 €", "Genossenschaft", "GmbH & Co. KG", "Offen"],
        "projectsLabel": "3 PROJEKTE VERFÜGBAR",
        "sortLabel": "nach Entfernung ↓",
        "projects": [
            {"type": "Genossenschaft", "status": "● Offen", "name": "Bürgerwindpark Galmsbüll", "location": "📍 Galmsbüll, Schleswig-Holstein · 8 km", "raised": "1,8 Mio €", "goal": "2,8 Mio €", "percentLabel": "64 %", "fraction": 0.64, "minInvest": "500 €", "yieldPa": "4,2 %", "members": "247", "waitlist": False},
            {"type": "Genossenschaft", "status": "● Offen", "name": "WP Hüselitz Bürger eG", "location": "📍 Stendal, Sachsen-Anhalt · 46 km", "raised": "372 k €", "goal": "1,2 Mio €", "percentLabel": "31 %", "fraction": 0.31, "minInvest": "100 €", "yieldPa": "3,8 %", "members": "84", "waitlist": False},
            {"type": "Bürger-GmbH & Co. KG", "status": "Warteliste", "name": "Windpark Hilchenbach Bürger", "location": "📍 Hilchenbach, NRW · 84 km", "raised": "6,4 Mio €", "goal": "6,4 Mio €", "percentLabel": "100 %", "fraction": 1.0, "minInvest": "2500 €", "yieldPa": "5,1 %", "members": "312", "waitlist": True},
        ],
    }


# Marken-Konsolidierung der MaStR-Namen: Varianten ("ENERCON GmbH",
# "Nordex SE/Energy/Germany", "Siemens Wind"+"Gamesa", "Senvion"+"REpower")
# werden auf die Marke zusammengefasst. Kein Land/Sitz (nicht im MaStR).
_HERSTELLER = [
    ("ENERCON", ("enercon",)),
    ("Vestas", ("vestas",)),
    ("Nordex", ("nordex",)),
    ("Siemens Gamesa", ("siemens", "gamesa")),
    ("Senvion", ("senvion", "repower")),
    ("GE", ("general electric", "ge wind", "ge renewable")),
]
_HERST_COLORS = ["green", "lightGreen", "blue", "gold", "brown", "grey"]


def _marke(name: str | None) -> str:
    n = (name or "").lower()
    for marke, pats in _HERSTELLER:
        if any(p in n for p in pats):
            return marke
    return "Sonstige"


def _typ_key(name: str) -> str:
    """Normalisiert Schreibvarianten der Typenbezeichnung: 'E-82'/'E82' -> 'e82'."""
    return re.sub(r"[^a-z0-9]", "", name.lower())


# Leistungsklassen der Anlagen (MW-Schwellen für SQL width_bucket -> 0..3).
_POWER_LABELS = ["< 2 MW", "2 – 4 MW", "4 – 6 MW", "> 6 MW"]


@app.get("/analysen/hersteller")
def analysen_hersteller() -> dict:
    marken_sql = text(
        """
        select h.name, sum(a.bruttoleistung_kw) / 1e6 as gw
        from anlage a
        join hersteller h on h.hersteller_id = a.hersteller_id
        where a.status = any(:bestand) and a.standort_typ = 'Windkraft an Land'
        group by h.name
        """
    )
    typen_sql = text(
        """
        select a.typenbezeichnung as typ, h.name as hersteller,
               count(*) as cnt, sum(a.bruttoleistung_kw) / 1e6 as gw
        from anlage a
        left join hersteller h on h.hersteller_id = a.hersteller_id
        where a.status = any(:bestand) and a.standort_typ = 'Windkraft an Land'
          and a.typenbezeichnung is not null
        group by a.typenbezeichnung, h.name
        """
    )
    klassen_sql = text(
        """
        select width_bucket(bruttoleistung_kw / 1000.0, array[2, 4, 6]) as klasse,
               count(*) as cnt
        from anlage
        where status = any(:bestand) and standort_typ = 'Windkraft an Land'
          and bruttoleistung_kw is not null
        group by klasse order by klasse
        """
    )
    with engine.connect() as conn:
        rows = conn.execute(marken_sql, {"bestand": _BESTAND}).all()
        typ_rows = conn.execute(typen_sql, {"bestand": _BESTAND}).all()
        klasse_rows = conn.execute(klassen_sql, {"bestand": _BESTAND}).all()

    # --- Marken: Band + Liste (Top 5 + Sonstige nach Leistung) ---------------
    gw_je_marke: dict[str, float] = {}
    for name, gw in rows:
        gw_je_marke.setdefault(_marke(name), 0.0)
        gw_je_marke[_marke(name)] += float(gw or 0)
    gesamt = sum(gw_je_marke.values()) or 1.0

    top5 = sorted(
        ((m, g) for m, g in gw_je_marke.items() if m != "Sonstige"),
        key=lambda x: x[1], reverse=True,
    )[:5]
    sonstige_gw = gesamt - sum(g for _, g in top5)
    # Marke -> Farbe, damit die Typen-Liste dieselben Farbpunkte nutzt.
    farbe_je_marke = {marke: _HERST_COLORS[i] for i, (marke, _) in enumerate(top5)}

    manufacturers = [
        {
            "name": marke,
            "percent": f"{round(gw / gesamt * 100)} %",
            "gw": f"{_de(gw)} GW",
            "weight": max(round(gw / gesamt * 100), 1),
            "color": _HERST_COLORS[i],
        }
        for i, (marke, gw) in enumerate(top5 + [("Sonstige", sonstige_gw)])
    ]

    # --- Anlagentypen: Schreibvarianten zusammenfassen, Top 7 + Sonstige -----
    typ_agg: dict[str, dict] = {}
    for typ, hersteller, cnt, gw in typ_rows:
        eintrag = typ_agg.setdefault(
            _typ_key(typ), {"cnt": 0, "gw": 0.0, "names": {}, "marken": {}}
        )
        eintrag["cnt"] += cnt
        eintrag["gw"] += float(gw or 0)
        eintrag["names"][typ] = eintrag["names"].get(typ, 0) + cnt
        marke = _marke(hersteller)
        eintrag["marken"][marke] = eintrag["marken"].get(marke, 0) + cnt

    typ_sortiert = sorted(typ_agg.values(), key=lambda d: d["cnt"], reverse=True)
    types = [
        {
            # häufigste Original-Schreibweise als Anzeigename, modale Marke als Farbe
            "name": max(d["names"], key=d["names"].get),
            "count": _de(d["cnt"], 0),
            "gw": f"{_de(d['gw'])} GW",
            "color": farbe_je_marke.get(max(d["marken"], key=d["marken"].get), "grey"),
        }
        for d in typ_sortiert[:7]
    ]
    rest_cnt = sum(d["cnt"] for d in typ_sortiert[7:])
    if rest_cnt:
        types.append(
            {
                "name": "Sonstige",
                "count": _de(rest_cnt, 0),
                "gw": f"{_de(sum(d['gw'] for d in typ_sortiert[7:]))} GW",
                "color": "grey",
            }
        )

    # --- Leistungsklassen ----------------------------------------------------
    klasse_cnt = {int(b): cnt for b, cnt in klasse_rows}
    klasse_total = sum(klasse_cnt.values()) or 1
    power_classes = [
        {
            "label": _POWER_LABELS[b],
            "count": _de(klasse_cnt.get(b, 0), 0),
            "percent": f"{round(klasse_cnt.get(b, 0) / klasse_total * 100)} %",
            # Balkenbreite = Anteil am Gesamt, passt damit zur Prozentangabe.
            "fraction": round(klasse_cnt.get(b, 0) / klasse_total, 3),
        }
        for b in range(4)
    ]

    return {
        "subtitle": "Marktanteile nach installierter Leistung",
        "bandLabel": f"Marktanteile – das gesamte Band entspricht {_de(gesamt)} GW",
        "manufacturers": manufacturers,
        "types": types,
        "powerClasses": power_classes,
    }


@app.get("/nadeln/overview")
async def nadeln_overview() -> dict:
    await asyncio.sleep(0.4)
    bl = sum(1 for b in _BUNDESLAENDER if b["tier"])
    eig = sum(1 for e in _EIGENSCHAFTEN if e["count"] >= e["goal"])
    mom = sum(1 for m in _MOMENTE if m["unlocked"])
    total = len(_BUNDESLAENDER) + len(_EIGENSCHAFTEN) + len(_MOMENTE)
    return {
        "infoText": _NADELN_INFO,
        "progress": _progress(bl + eig + mom, total, "Windnadeln freigeschaltet"),
        "collections": _SAMMLUNGEN,
    }


@app.get("/nadeln/bundeslaender")
async def nadeln_bundeslaender() -> dict:
    await asyncio.sleep(0.3)
    counts = {"bronze": 0, "silber": 0, "gold": 0}
    for b in _BUNDESLAENDER:
        if b["tier"]:
            counts[b["tier"]] += 1
    unlocked = sum(counts.values())
    return {
        "subtitle": "Sammle Windparks aus ganz Deutschland. Jedes Bundesland "
        "hat seine eigene Nadel.",
        "progress": _progress(unlocked, len(_BUNDESLAENDER), "Bundesländern freigeschaltet"),
        "tierCounts": [
            {"tier": "bronze", "count": counts["bronze"]},
            {"tier": "silber", "count": counts["silber"]},
            {"tier": "gold", "count": counts["gold"]},
        ],
        "items": [
            {"id": b["id"], "name": b["name"], "tier": b["tier"],
             "count": b["count"], "threshold": b["threshold"],
             "unlocked": b["tier"] is not None}
            for b in _BUNDESLAENDER
        ],
    }


@app.get("/nadeln/bundesland/{bl_id}")
async def nadeln_bundesland(bl_id: str) -> dict:
    await asyncio.sleep(0.3)
    bl = next((b for b in _BUNDESLAENDER if b["id"] == bl_id), None)
    if bl is None:
        raise HTTPException(status_code=404, detail="Bundesland nicht gefunden")
    dates = bl.get("dates", {})
    tier_label = {
        "gold": "Gold-Stufe erreicht",
        "silber": "Silber-Stufe erreicht",
        "bronze": "Bronze-Stufe erreicht",
        None: "Noch nicht freigeschaltet",
    }[bl["tier"]]
    if bl["tier"] == "gold":
        description = (f"Du hast {bl['count']} Windparks in {bl['name']} "
                       "eingeloggt und damit die höchste Stufe erreicht.")
    elif bl["tier"]:
        description = (f"Du hast {bl['count']} Windpark"
                       f"{'s' if bl['count'] != 1 else ''} in {bl['name']} "
                       "eingeloggt.")
    else:
        description = (f"Logge deinen ersten Windpark in {bl['name']} ein, um "
                       "die Bronze-Nadel freizuschalten.")
    stufen = [
        {"tier": "bronze", "label": "Bronze", "threshold": "Ab 1 Park",
         "unlocked": bl["count"] >= 1, "date": dates.get("bronze")},
        {"tier": "silber", "label": "Silber", "threshold": "Ab 5 Parks",
         "unlocked": bl["count"] >= 5, "date": dates.get("silber")},
        {"tier": "gold", "label": "Gold", "threshold": f"Ab {bl['threshold']} Parks",
         "unlocked": bl["count"] >= bl["threshold"], "date": dates.get("gold")},
    ]
    return {
        "id": bl["id"], "name": bl["name"], "tier": bl["tier"],
        "tierLabel": tier_label, "description": description, "stufen": stufen,
        "parkCount": bl["count"], "parks": bl.get("parks", []),
    }


@app.get("/nadeln/eigenschaften")
async def nadeln_eigenschaften() -> dict:
    await asyncio.sleep(0.3)
    unlocked = sum(1 for e in _EIGENSCHAFTEN if e["count"] >= e["goal"])
    return {
        "subtitle": "Jeder Windpark hat seinen eigenen Charakter. Sammle Parks "
        "mit besonderen Merkmalen und schalte Themen-Nadeln frei.",
        "progress": _progress(unlocked, len(_EIGENSCHAFTEN), "Themen-Nadeln freigeschaltet"),
        "items": [
            {"id": e["id"], "title": e["title"], "subtitle": e["subtitle"],
             "count": e["count"], "goal": e["goal"], "icon": e["icon"],
             "unlocked": e["count"] >= e["goal"]}
            for e in _EIGENSCHAFTEN
        ],
    }


@app.get("/nadeln/momente")
async def nadeln_momente() -> dict:
    await asyncio.sleep(0.3)
    unlocked = sum(1 for m in _MOMENTE if m["unlocked"])
    return {
        "subtitle": "Meilensteine deiner Sammelreise. Vom ersten Park bis zur "
        "Krönung als Windkönig.",
        "progress": _progress(unlocked, len(_MOMENTE), "besonderen Momenten erlebt"),
        "items": _MOMENTE,
    }
