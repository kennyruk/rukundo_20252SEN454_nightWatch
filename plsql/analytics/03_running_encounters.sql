-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
-- How many dated encounters had accumulated by the end of each UTC calendar month?
SELECT approach_month, encounter_count,
       SUM(encounter_count) OVER (ORDER BY approach_month ROWS UNBOUNDED PRECEDING) AS running_count
FROM vw_approach_monthly ORDER BY approach_month DESC FETCH FIRST 12 ROWS ONLY;
