-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE TABLE holidays (
  holiday_date DATE CONSTRAINT nn_holidays_date NOT NULL,
  holiday_name VARCHAR2(150 CHAR) CONSTRAINT nn_holidays_name NOT NULL,
  CONSTRAINT pk_holidays PRIMARY KEY (holiday_date) USING INDEX TABLESPACE nightwatch_idx,
  CONSTRAINT ck_holidays_midnight CHECK (holiday_date = TRUNC(holiday_date))
) TABLESPACE nightwatch_data;

CREATE SEQUENCE nw_audit_seq CACHE 50;

CREATE TABLE audit_log (
  audit_id NUMBER DEFAULT nw_audit_seq.NEXTVAL CONSTRAINT nn_audit_log_id NOT NULL,
  database_user VARCHAR2(128 CHAR) CONSTRAINT nn_audit_log_user NOT NULL,
  attempted_at TIMESTAMP(6) WITH TIME ZONE CONSTRAINT nn_audit_log_time NOT NULL,
  effective_date DATE CONSTRAINT nn_audit_log_day NOT NULL,
  pdb_name VARCHAR2(128 CHAR) CONSTRAINT nn_audit_log_pdb NOT NULL,
  table_name VARCHAR2(128 CHAR) CONSTRAINT nn_audit_log_table NOT NULL,
  operation VARCHAR2(6 CHAR) CONSTRAINT nn_audit_log_op NOT NULL,
  result VARCHAR2(7 CHAR) CONSTRAINT nn_audit_log_result NOT NULL,
  reason VARCHAR2(200 CHAR) CONSTRAINT nn_audit_log_reason NOT NULL,
  CONSTRAINT pk_audit_log PRIMARY KEY (audit_id) USING INDEX TABLESPACE nightwatch_idx,
  CONSTRAINT ck_audit_log_op CHECK (operation IN ('INSERT','UPDATE','DELETE')),
  CONSTRAINT ck_audit_log_result CHECK (result IN ('ALLOWED','DENIED'))
) TABLESPACE nightwatch_data;

CREATE INDEX idx_audit_log_attempted_at ON audit_log (attempted_at) TABLESPACE nightwatch_idx;

INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-25', 'Christmas Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-26', 'Boxing Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-01', 'New Year''s Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-02', 'Day after New Year''s Day');
INSERT INTO holidays VALUES (DATE '2026-12-28', 'Boxing Day observed');
INSERT INTO holidays VALUES (DATE '2027-01-04', 'Day after New Year observed');
INSERT INTO holidays VALUES (DATE '2027-02-01', 'National Heroes Day');
COMMIT;
