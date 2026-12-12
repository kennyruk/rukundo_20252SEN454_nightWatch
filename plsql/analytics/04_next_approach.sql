-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Which recorded pairs give the shortest gaps between visits by the same asteroid?
SELECT designation, id, approach_utc, next_utc, next_utc - approach_utc AS time_to_next
FROM (
  SELECT designation, id, approach_utc,
         LEAD(approach_utc) OVER (PARTITION BY designation ORDER BY approach_utc, id) AS next_utc
  FROM close_approach WHERE approach_utc IS NOT NULL
)
WHERE next_utc IS NOT NULL ORDER BY time_to_next, id FETCH FIRST 12 ROWS ONLY;
