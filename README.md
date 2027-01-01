# Smart Irrigation

Recommends irrigation water using an Artificial Bee Colony (ABC) search with employed, onlooker and scout bees, based on soil, crop and weather, and stores every reading in a relational database.

![Dashboard](screenshot.png)

**Stack:** Python, FastAPI, SQLite, SQL, HTML/JavaScript

## Database design
```mermaid
erDiagram
    soil_types ||--o{ fields : has
    crops ||--o{ fields : grows
    fields ||--o{ readings : records
    readings ||--o| recommendations : produces
```

## DBMS concepts used
- Normalised tables: soil and crop details are stored once
- Primary keys, foreign keys, `UNIQUE` and `CHECK` constraints
- A transaction that saves a reading and its recommendation together
- An index on `(field_id, recorded_at)` and a view, `irrigation_history`
- Parameterised queries to prevent SQL injection
- Joins, aggregation, `HAVING`, subquery, CTE and window function in `queries.sql`

## Run
```bash
pip install -r requirements.txt
uvicorn app:app --reload
```
Open http://127.0.0.1:8000

## What it does not do
- No real sensors or pump control: values are typed in
- The water model is a simplified formula, not agronomically validated
- Soil and crop factors are illustrative values, not measured ones
