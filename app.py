import sqlite3
from contextlib import closing
from pathlib import Path

from fastapi import FastAPI, HTTPException
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel, Field

from abc_optimizer import optimize_irrigation

ROOT = Path(__file__).parent
DB = ROOT / "irrigation.db"


def connect():
    con = sqlite3.connect(DB)
    con.row_factory = sqlite3.Row
    con.execute("PRAGMA foreign_keys = ON")
    return con


with closing(connect()) as con:
    con.executescript((ROOT / "schema.sql").read_text())

app = FastAPI(title="Smart Irrigation")


class Reading(BaseModel):
    field_id: int
    moisture: float = Field(ge=0, le=100)
    temperature: float
    rainfall: float = Field(ge=0)


def query(sql, params=()):
    with closing(connect()) as con:
        return [dict(row) for row in con.execute(sql, params)]


@app.get("/api/fields")
def fields():
    return query("SELECT field_id, name FROM fields ORDER BY field_id")


@app.get("/api/history")
def history():
    return query("SELECT * FROM irrigation_history ORDER BY reading_id DESC LIMIT 10")


@app.post("/api/optimize")
def optimize(r: Reading):
    found = query(
        "SELECT c.crop_factor * s.water_factor AS factor FROM fields f "
        "JOIN crops c USING (crop_id) JOIN soil_types s USING (soil_id) WHERE f.field_id = ?",
        (r.field_id,),
    )
    if not found:
        raise HTTPException(404, "Unknown field")
    litres = optimize_irrigation(r.moisture, r.temperature, r.rainfall, found[0]["factor"])

    # One transaction: both rows are saved, or neither is
    with closing(connect()) as con, con:
        cur = con.execute(
            "INSERT INTO readings(field_id, moisture, temperature, rainfall) VALUES (?, ?, ?, ?)",
            (r.field_id, r.moisture, r.temperature, r.rainfall),
        )
        con.execute("INSERT INTO recommendations VALUES (?, ?)", (cur.lastrowid, litres))
    return {"litres": litres, "pump": "ON" if litres > 5 else "OFF"}


app.mount("/", StaticFiles(directory=ROOT / "static", html=True))
