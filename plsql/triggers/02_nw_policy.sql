-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE OR REPLACE PACKAGE nw_policy AUTHID DEFINER AS
  FUNCTION effective_date RETURN DATE;
  FUNCTION upcoming_start(p_as_of IN DATE) RETURN DATE;
  FUNCTION holiday_in_upcoming(p_day IN DATE, p_as_of IN DATE) RETURN BOOLEAN;
  FUNCTION denied_reason(p_day IN DATE) RETURN VARCHAR2;
  PROCEDURE set_test_date(p_day IN DATE);
  PROCEDURE enforce_statement(p_table IN VARCHAR2, p_operation IN VARCHAR2);
END nw_policy;
/
