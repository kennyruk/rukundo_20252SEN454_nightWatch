-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE PACKAGE night_watch_pkg AUTHID DEFINER AS
  PROCEDURE sync_ids(p_ids IN nw_approach_ids, p_changed OUT PLS_INTEGER);
  PROCEDURE refresh_all(p_batch_size IN PLS_INTEGER, p_changed OUT PLS_INTEGER);
END night_watch_pkg;
/
