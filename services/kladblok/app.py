import os
import sqlite3

from flask import Flask, jsonify, request

app = Flask(__name__, static_folder="templates", static_url_path="")

DATABASE = os.environ.get("DATABASE", "kladblok.db")


def db():
    """Open de database en maak de tabel aan als die nog niet bestaat."""
    conn = sqlite3.connect(DATABASE)
    conn.execute("CREATE TABLE IF NOT EXISTS kladblok (id INTEGER PRIMARY KEY, tekst TEXT NOT NULL)")
    return conn


@app.route("/")
def startpagina():
    """Stuur de pagina. JavaScript haalt daarna de tekst op."""
    return app.send_static_file("index.html")


@app.route("/api/tekst", methods=["GET"])
def tekst_ophalen():
    """Geef de bewaarde tekst terug (leeg als er nog niets is)."""
    with db() as conn:
        rij = conn.execute("SELECT tekst FROM kladblok WHERE id = 1").fetchone()
    return jsonify({"tekst": rij[0] if rij else ""})


@app.route("/api/tekst", methods=["PUT"])
def tekst_opslaan():
    """Bewaar de hele tekst. Er is altijd maar één rij: id 1."""
    gegevens = request.get_json(silent=True) or {}
    tekst = str(gegevens.get("tekst", ""))
    with db() as conn:
        conn.execute("INSERT OR REPLACE INTO kladblok (id, tekst) VALUES (1, ?)", (tekst,))
    return jsonify({"ok": True})


@app.route("/health")
def health():
    """Voor Uptime Kuma: antwoordt alleen als de app echt draait."""
    with db() as conn:
        conn.execute("SELECT 1")
    return "kladblok online"