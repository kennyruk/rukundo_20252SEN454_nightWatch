-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- Which recorded encounters rank closest for each asteroid?
SELECT designation, id, distance_au, distance_rank
FROM (
  SELECT designation, id, distance_au,
         DENSE_RANK() OVER (PARTITION BY designation ORDER BY distance_au) AS distance_rank
  FROM close_approach WHERE distance_au IS NOT NULL
)
WHERE distance_rank = 1 ORDER BY distance_au, designation, id FETCH FIRST 12 ROWS ONLY;
