-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE SEQUENCE nw_alert_seq CACHE 20;

CREATE TABLE asteroid (
    designation         VARCHAR2(64 CHAR) CONSTRAINT nn_asteroid_designation NOT NULL
) TABLESPACE nightwatch_data;

CREATE TABLE catalogue_object (
    designation         VARCHAR2(64 CHAR) CONSTRAINT nn_catalogue_object_designation NOT NULL,
    id                  VARCHAR2(80 CHAR) CONSTRAINT nn_catalogue_object_id NOT NULL,
    spkid               VARCHAR2(50 CHAR),
    full_name           VARCHAR2(260 CHAR),
    name                VARCHAR2(160 CHAR),
    prefix              VARCHAR2(12 CHAR),
    neo                 VARCHAR2(1 CHAR),
    pha                 VARCHAR2(1 CHAR)
) TABLESPACE nightwatch_data;

CREATE TABLE physical_properties (
    designation         VARCHAR2(64 CHAR) CONSTRAINT nn_physical_properties_designation NOT NULL,
    h                   NUMBER,
    diameter            NUMBER,
    albedo              NUMBER,
    diameter_sigma      NUMBER
) TABLESPACE nightwatch_data;

CREATE TABLE orbit_solution (
    designation         VARCHAR2(64 CHAR) CONSTRAINT nn_orbit_solution_designation NOT NULL,
    orbit_id            VARCHAR2(80 CHAR),
    epoch               NUMBER,
    epoch_mjd           NUMBER,
    epoch_cal           NUMBER,
    equinox             VARCHAR2(20 CHAR),
    e                   NUMBER,
    a                   NUMBER,
    q                   NUMBER,
    i                   NUMBER,
    om                  NUMBER,
    w                   NUMBER,
    ma                  NUMBER,
    ad                  NUMBER,
    n                   NUMBER,
    tp                  NUMBER,
    tp_cal              NUMBER,
    per                 NUMBER,
    per_y               NUMBER,
    moid                NUMBER,
    moid_ld             NUMBER,
    sigma_e             NUMBER,
    sigma_a             NUMBER,
    sigma_q             NUMBER,
    sigma_i             NUMBER,
    sigma_om            NUMBER,
    sigma_w             NUMBER,
    sigma_ma            NUMBER,
    sigma_ad            NUMBER,
    sigma_n             NUMBER,
    sigma_tp            NUMBER,
    sigma_per           NUMBER,
    class               VARCHAR2(20 CHAR),
    rms                 NUMBER
) TABLESPACE nightwatch_data;

CREATE TABLE close_approach (
    id                  VARCHAR2(110 CHAR) CONSTRAINT nn_close_approach_id NOT NULL,
    designation         VARCHAR2(64 CHAR) CONSTRAINT nn_close_approach_designation NOT NULL,
    full_name           VARCHAR2(260 CHAR),
    approach_utc        TIMESTAMP(0),
    distance_au         NUMBER,
    distance_ld         NUMBER,
    distance_km         NUMBER,
    distance_min_au     NUMBER,
    distance_max_au     NUMBER,
    velocity_km_s       NUMBER,
    abs_magnitude_h     NUMBER,
    diameter_km         NUMBER,
    time_uncertainty    VARCHAR2(100 CHAR),
    url                 VARCHAR2(1000 CHAR)
) TABLESPACE nightwatch_data;

CREATE TABLE risk_rule (
    severity            VARCHAR2(10 CHAR) CONSTRAINT nn_risk_rule_severity NOT NULL,
    priority            NUMBER CONSTRAINT nn_risk_rule_priority NOT NULL,
    max_au              NUMBER CONSTRAINT nn_risk_rule_max_au NOT NULL
) TABLESPACE nightwatch_data;

CREATE TABLE alert (
    alert_id            NUMBER DEFAULT nw_alert_seq.NEXTVAL CONSTRAINT nn_alert_alert_id NOT NULL,
    approach_id         VARCHAR2(110 CHAR),
    severity            VARCHAR2(10 CHAR) CONSTRAINT nn_alert_severity NOT NULL,
    status              VARCHAR2(12 CHAR) DEFAULT 'OPEN' CONSTRAINT nn_alert_status NOT NULL,
    created_at          TIMESTAMP(6) WITH TIME ZONE DEFAULT SYSTIMESTAMP CONSTRAINT nn_alert_created_at NOT NULL
) TABLESPACE nightwatch_data;
