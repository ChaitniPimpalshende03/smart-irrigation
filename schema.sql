PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS soil_types (
    soil_id   INTEGER PRIMARY KEY,
    name      TEXT NOT NULL UNIQUE,
    water_factor REAL NOT NULL CHECK (water_factor > 0)
);

CREATE TABLE IF NOT EXISTS crops (
    crop_id     INTEGER PRIMARY KEY,
    name        TEXT NOT NULL UNIQUE,
    crop_factor REAL NOT NULL CHECK (crop_factor > 0)
);

CREATE TABLE IF NOT EXISTS fields (
    field_id  INTEGER PRIMARY KEY,
    name      TEXT NOT NULL UNIQUE,
    soil_id   INTEGER NOT NULL REFERENCES soil_types(soil_id),
    crop_id   INTEGER NOT NULL REFERENCES crops(crop_id)
);

CREATE TABLE IF NOT EXISTS readings (
    reading_id  INTEGER PRIMARY KEY,
    field_id    INTEGER NOT NULL REFERENCES fields(field_id) ON DELETE CASCADE,
    moisture    REAL NOT NULL CHECK (moisture BETWEEN 0 AND 100),
    temperature REAL NOT NULL,
    rainfall    REAL NOT NULL CHECK (rainfall >= 0),
    recorded_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS recommendations (
    reading_id INTEGER PRIMARY KEY REFERENCES readings(reading_id) ON DELETE CASCADE,
    litres     REAL NOT NULL CHECK (litres >= 0)
);

CREATE INDEX IF NOT EXISTS idx_readings_field_time ON readings(field_id, recorded_at);

-- Pump status is derived, not stored, to avoid redundant data
CREATE VIEW IF NOT EXISTS irrigation_history AS
SELECT r.reading_id, f.name AS field, c.name AS crop, s.name AS soil,
       r.moisture, r.temperature, r.rainfall, rec.litres,
       CASE WHEN rec.litres > 5 THEN 'ON' ELSE 'OFF' END AS pump,
       r.recorded_at
FROM readings r
JOIN recommendations rec USING (reading_id)
JOIN fields f USING (field_id)
JOIN crops c USING (crop_id)
JOIN soil_types s USING (soil_id);

INSERT OR IGNORE INTO soil_types(name, water_factor) VALUES ('Sandy', 1.2), ('Clay', 0.8), ('Loamy', 1.0);
INSERT OR IGNORE INTO crops(name, crop_factor) VALUES ('Wheat', 1.0), ('Rice', 1.5), ('Cactus', 0.2);
INSERT OR IGNORE INTO fields(name, soil_id, crop_id) VALUES
    ('North plot', 1, 1), ('South plot', 2, 2), ('Garden', 3, 3);
