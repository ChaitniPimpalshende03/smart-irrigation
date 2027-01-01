-- 1. Total and average water per field (JOIN, GROUP BY)
SELECT field, COUNT(*) AS runs, ROUND(SUM(litres), 2) AS total, ROUND(AVG(litres), 2) AS average
FROM irrigation_history GROUP BY field ORDER BY total DESC;

-- 2. Fields averaging more than 20 litres (HAVING)
SELECT field, AVG(litres) AS average FROM irrigation_history
GROUP BY field HAVING AVG(litres) > 20;

-- 3. Latest reading for each field (CTE, window function)
WITH ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY field ORDER BY reading_id DESC) AS rn
    FROM irrigation_history
)
SELECT field, moisture, litres, pump FROM ranked WHERE rn = 1;

-- 4. Readings that needed more than the overall average (subquery)
SELECT field, litres, recorded_at FROM irrigation_history
WHERE litres > (SELECT AVG(litres) FROM recommendations);

-- 5. Fields with no readings yet (LEFT JOIN)
SELECT f.name FROM fields f LEFT JOIN readings r USING (field_id)
WHERE r.reading_id IS NULL;
