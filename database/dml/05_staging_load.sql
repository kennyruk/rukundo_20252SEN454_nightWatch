-- Rukundo Kenny | 20252SEN454 | Group D | Night Watch
CREATE TABLE ext_catalogue (
    id                  VARCHAR2(4000 BYTE),
    spkid               VARCHAR2(4000 BYTE),
    full_name           VARCHAR2(4000 BYTE),
    pdes                VARCHAR2(4000 BYTE),
    name                VARCHAR2(4000 BYTE),
    prefix              VARCHAR2(4000 BYTE),
    neo                 VARCHAR2(4000 BYTE),
    pha                 VARCHAR2(4000 BYTE),
    h                   VARCHAR2(4000 BYTE),
    diameter            VARCHAR2(4000 BYTE),
    albedo              VARCHAR2(4000 BYTE),
    diameter_sigma      VARCHAR2(4000 BYTE),
    orbit_id            VARCHAR2(4000 BYTE),
    epoch               VARCHAR2(4000 BYTE),
    epoch_mjd           VARCHAR2(4000 BYTE),
    epoch_cal           VARCHAR2(4000 BYTE),
    equinox             VARCHAR2(4000 BYTE),
    e                   VARCHAR2(4000 BYTE),
    a                   VARCHAR2(4000 BYTE),
    q                   VARCHAR2(4000 BYTE),
    i                   VARCHAR2(4000 BYTE),
    om                  VARCHAR2(4000 BYTE),
    w                   VARCHAR2(4000 BYTE),
    ma                  VARCHAR2(4000 BYTE),
    ad                  VARCHAR2(4000 BYTE),
    n                   VARCHAR2(4000 BYTE),
    tp                  VARCHAR2(4000 BYTE),
    tp_cal              VARCHAR2(4000 BYTE),
    per                 VARCHAR2(4000 BYTE),
    per_y               VARCHAR2(4000 BYTE),
    moid                VARCHAR2(4000 BYTE),
    moid_ld             VARCHAR2(4000 BYTE),
    sigma_e             VARCHAR2(4000 BYTE),
    sigma_a             VARCHAR2(4000 BYTE),
    sigma_q             VARCHAR2(4000 BYTE),
    sigma_i             VARCHAR2(4000 BYTE),
    sigma_om            VARCHAR2(4000 BYTE),
    sigma_w             VARCHAR2(4000 BYTE),
    sigma_ma            VARCHAR2(4000 BYTE),
    sigma_ad            VARCHAR2(4000 BYTE),
    sigma_n             VARCHAR2(4000 BYTE),
    sigma_tp            VARCHAR2(4000 BYTE),
    sigma_per           VARCHAR2(4000 BYTE),
    class               VARCHAR2(4000 BYTE),
    rms                 VARCHAR2(4000 BYTE)
)
ORGANIZATION EXTERNAL (
  TYPE ORACLE_LOADER
  DEFAULT DIRECTORY nw_stage_dir
  ACCESS PARAMETERS (
    RECORDS DELIMITED BY NEWLINE
    CHARACTERSET AL32UTF8
    NOBADFILE NODISCARDFILE NOLOGFILE
    FIELDS CSV WITH EMBEDDED
    MISSING FIELD VALUES ARE NULL (
        id                  CHAR(4000),
        spkid               CHAR(4000),
        full_name           CHAR(4000),
        pdes                CHAR(4000),
        name                CHAR(4000),
        prefix              CHAR(4000),
        neo                 CHAR(4000),
        pha                 CHAR(4000),
        h                   CHAR(4000),
        diameter            CHAR(4000),
        albedo              CHAR(4000),
        diameter_sigma      CHAR(4000),
        orbit_id            CHAR(4000),
        epoch               CHAR(4000),
        epoch_mjd           CHAR(4000),
        epoch_cal           CHAR(4000),
        equinox             CHAR(4000),
        e                   CHAR(4000),
        a                   CHAR(4000),
        q                   CHAR(4000),
        i                   CHAR(4000),
        om                  CHAR(4000),
        w                   CHAR(4000),
        ma                  CHAR(4000),
        ad                  CHAR(4000),
        n                   CHAR(4000),
        tp                  CHAR(4000),
        tp_cal              CHAR(4000),
        per                 CHAR(4000),
        per_y               CHAR(4000),
        moid                CHAR(4000),
        moid_ld             CHAR(4000),
        sigma_e             CHAR(4000),
        sigma_a             CHAR(4000),
        sigma_q             CHAR(4000),
        sigma_i             CHAR(4000),
        sigma_om            CHAR(4000),
        sigma_w             CHAR(4000),
        sigma_ma            CHAR(4000),
        sigma_ad            CHAR(4000),
        sigma_n             CHAR(4000),
        sigma_tp            CHAR(4000),
        sigma_per           CHAR(4000),
        class               CHAR(4000),
        rms                 CHAR(4000)
    )
  )
  LOCATION ('catalogue.csv')
)
REJECT LIMIT 0;

CREATE TABLE stg_catalogue (
    id                  VARCHAR2(4000 BYTE),
    spkid               VARCHAR2(4000 BYTE),
    full_name           VARCHAR2(4000 BYTE),
    pdes                VARCHAR2(4000 BYTE),
    name                VARCHAR2(4000 BYTE),
    prefix              VARCHAR2(4000 BYTE),
    neo                 VARCHAR2(4000 BYTE),
    pha                 VARCHAR2(4000 BYTE),
    h                   VARCHAR2(4000 BYTE),
    diameter            VARCHAR2(4000 BYTE),
    albedo              VARCHAR2(4000 BYTE),
    diameter_sigma      VARCHAR2(4000 BYTE),
    orbit_id            VARCHAR2(4000 BYTE),
    epoch               VARCHAR2(4000 BYTE),
    epoch_mjd           VARCHAR2(4000 BYTE),
    epoch_cal           VARCHAR2(4000 BYTE),
    equinox             VARCHAR2(4000 BYTE),
    e                   VARCHAR2(4000 BYTE),
    a                   VARCHAR2(4000 BYTE),
    q                   VARCHAR2(4000 BYTE),
    i                   VARCHAR2(4000 BYTE),
    om                  VARCHAR2(4000 BYTE),
    w                   VARCHAR2(4000 BYTE),
    ma                  VARCHAR2(4000 BYTE),
    ad                  VARCHAR2(4000 BYTE),
    n                   VARCHAR2(4000 BYTE),
    tp                  VARCHAR2(4000 BYTE),
    tp_cal              VARCHAR2(4000 BYTE),
    per                 VARCHAR2(4000 BYTE),
    per_y               VARCHAR2(4000 BYTE),
    moid                VARCHAR2(4000 BYTE),
    moid_ld             VARCHAR2(4000 BYTE),
    sigma_e             VARCHAR2(4000 BYTE),
    sigma_a             VARCHAR2(4000 BYTE),
    sigma_q             VARCHAR2(4000 BYTE),
    sigma_i             VARCHAR2(4000 BYTE),
    sigma_om            VARCHAR2(4000 BYTE),
    sigma_w             VARCHAR2(4000 BYTE),
    sigma_ma            VARCHAR2(4000 BYTE),
    sigma_ad            VARCHAR2(4000 BYTE),
    sigma_n             VARCHAR2(4000 BYTE),
    sigma_tp            VARCHAR2(4000 BYTE),
    sigma_per           VARCHAR2(4000 BYTE),
    class               VARCHAR2(4000 BYTE),
    rms                 VARCHAR2(4000 BYTE)
) TABLESPACE nightwatch_data;

INSERT INTO stg_catalogue SELECT * FROM ext_catalogue;

CREATE TABLE ext_approach (
    id                  VARCHAR2(4000 BYTE),
    designation         VARCHAR2(4000 BYTE),
    full_name           VARCHAR2(4000 BYTE),
    src_date            VARCHAR2(4000 BYTE),
    distance_au         VARCHAR2(4000 BYTE),
    distance_ld         VARCHAR2(4000 BYTE),
    distance_km         VARCHAR2(4000 BYTE),
    distance_min_au     VARCHAR2(4000 BYTE),
    distance_max_au     VARCHAR2(4000 BYTE),
    velocity_km_s       VARCHAR2(4000 BYTE),
    abs_magnitude_h     VARCHAR2(4000 BYTE),
    diameter_km         VARCHAR2(4000 BYTE),
    time_uncertainty    VARCHAR2(4000 BYTE),
    url                 VARCHAR2(4000 BYTE)
)
ORGANIZATION EXTERNAL (
  TYPE ORACLE_LOADER
  DEFAULT DIRECTORY nw_stage_dir
  ACCESS PARAMETERS (
    RECORDS DELIMITED BY NEWLINE
    CHARACTERSET AL32UTF8
    NOBADFILE NODISCARDFILE NOLOGFILE
    FIELDS CSV WITH EMBEDDED
    MISSING FIELD VALUES ARE NULL (
        id                  CHAR(4000),
        designation         CHAR(4000),
        full_name           CHAR(4000),
        src_date            CHAR(4000),
        distance_au         CHAR(4000),
        distance_ld         CHAR(4000),
        distance_km         CHAR(4000),
        distance_min_au     CHAR(4000),
        distance_max_au     CHAR(4000),
        velocity_km_s       CHAR(4000),
        abs_magnitude_h     CHAR(4000),
        diameter_km         CHAR(4000),
        time_uncertainty    CHAR(4000),
        url                 CHAR(4000)
    )
  )
  LOCATION ('approach.csv')
)
REJECT LIMIT 0;

CREATE TABLE stg_approach (
    id                  VARCHAR2(4000 BYTE),
    designation         VARCHAR2(4000 BYTE),
    full_name           VARCHAR2(4000 BYTE),
    src_date            VARCHAR2(4000 BYTE),
    distance_au         VARCHAR2(4000 BYTE),
    distance_ld         VARCHAR2(4000 BYTE),
    distance_km         VARCHAR2(4000 BYTE),
    distance_min_au     VARCHAR2(4000 BYTE),
    distance_max_au     VARCHAR2(4000 BYTE),
    velocity_km_s       VARCHAR2(4000 BYTE),
    abs_magnitude_h     VARCHAR2(4000 BYTE),
    diameter_km         VARCHAR2(4000 BYTE),
    time_uncertainty    VARCHAR2(4000 BYTE),
    url                 VARCHAR2(4000 BYTE)
) TABLESPACE nightwatch_data;

INSERT INTO stg_approach SELECT * FROM ext_approach;

COMMIT;
