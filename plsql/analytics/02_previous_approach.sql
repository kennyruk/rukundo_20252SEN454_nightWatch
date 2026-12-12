-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- How does nominal distance change from one encounter to the next for the same asteroid?
SELECT designation, approach_utc, id, distance_au, previous_au, distance_au - previous_au AS change_au
FROM (
  SELECT designation, approach_utc, id, distance_au,
         LAG(distance_au) OVER (PARTITION BY designation ORDER BY approach_utc, id) AS previous_au
  FROM close_approach WHERE approach_utc IS NOT NULL AND distance_au IS NOT NULL
)
WHERE previous_au IS NOT NULL ORDER BY ABS(distance_au - previous_au) DESC, id FETCH FIRST 12 ROWS ONLY;
