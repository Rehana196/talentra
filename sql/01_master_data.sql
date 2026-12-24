-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 01_master_data.sql  (Phase 1 Common Module: Master Data)
-- Standards: Singular snake_case, id PK, UTC timestamptz, lookup-based enums,
--            UTF-8 multilingual UI keys + translations, retention policy table.
-- ============================================================================

-- 1. Core Geography & Localization
CREATE TABLE master_data.language (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    language_code   varchar(10)  NOT NULL,
    language_name   varchar(100) NOT NULL,
    native_name     varchar(100) NOT NULL,
    is_rtl          boolean      NOT NULL DEFAULT false,
    is_default      boolean      NOT NULL DEFAULT false,
    is_active       boolean      NOT NULL DEFAULT true,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_language_language_code UNIQUE (language_code),
    CONSTRAINT uq_language_language_name UNIQUE (language_name)
);
CREATE UNIQUE INDEX uq_language_single_default ON master_data.language (is_default) WHERE is_default = true;
COMMENT ON TABLE master_data.language IS 'Supported UI and content languages (hard-delete prohibited; deactivate via is_active).';

CREATE TABLE master_data.currency (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    currency_code   char(3)      NOT NULL,
    currency_name   varchar(100) NOT NULL,
    currency_symbol varchar(10),
    minor_unit      smallint     NOT NULL DEFAULT 2,
    is_active       boolean      NOT NULL DEFAULT true,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_currency_currency_code UNIQUE (currency_code),
    CONSTRAINT chk_currency_code_upper CHECK (currency_code = upper(currency_code)),
    CONSTRAINT chk_currency_minor_unit CHECK (minor_unit BETWEEN 0 AND 4)
);

CREATE TABLE master_data.country (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    country_code    char(2)      NOT NULL,
    country_name    varchar(100) NOT NULL,
    dial_code       varchar(8)   NOT NULL,
    default_currency_id bigint   REFERENCES master_data.currency(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    is_active       boolean      NOT NULL DEFAULT true,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_country_country_code UNIQUE (country_code),
    CONSTRAINT uq_country_country_name UNIQUE (country_name),
    CONSTRAINT chk_country_code_upper CHECK (country_code = upper(country_code)),
    CONSTRAINT chk_country_dial_code CHECK (dial_code ~ '^\+[1-9][0-9]{0,5}$')
);

CREATE TABLE master_data.state (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    country_id      bigint       NOT NULL REFERENCES master_data.country(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    state_code      varchar(20),
    state_name      varchar(100) NOT NULL,
    is_active       boolean      NOT NULL DEFAULT true,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_state_country_name UNIQUE (country_id, state_name)
);

CREATE TABLE master_data.city (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    state_id        bigint       NOT NULL REFERENCES master_data.state(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    city_name       varchar(100) NOT NULL,
    latitude        numeric(9,6),
    longitude       numeric(9,6),
    coord_source    varchar(50),
    timezone_name   varchar(64)  NOT NULL DEFAULT 'UTC',
    is_active       boolean      NOT NULL DEFAULT true,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_city_state_name UNIQUE (state_id, city_name),
    CONSTRAINT chk_city_latitude CHECK (latitude IS NULL OR latitude BETWEEN -90 AND 90),
    CONSTRAINT chk_city_longitude CHECK (longitude IS NULL OR longitude BETWEEN -180 AND 180)
);

-- 2. Multilingual UI Labels & Translations (Rule 7)
CREATE TABLE master_data.ui_label (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    label_key       varchar(150) NOT NULL,
    module_name     varchar(80)  NOT NULL,
    description     varchar(300),
    is_active       boolean      NOT NULL DEFAULT true,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_ui_label_label_key UNIQUE (label_key)
);

CREATE TABLE master_data.ui_translation (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ui_label_id     bigint       NOT NULL REFERENCES master_data.ui_label(id) ON UPDATE CASCADE ON DELETE CASCADE,
    language_id     bigint       NOT NULL REFERENCES master_data.language(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    translated_text varchar(1000) NOT NULL,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_ui_translation_label_lang UNIQUE (ui_label_id, language_id)
);

-- 3. Universal Enumeration Lookups (Rule 3: NO free-text enumerations)
CREATE TABLE master_data.enum_type (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    enum_type_code  varchar(80)  NOT NULL,
    description     varchar(300) NOT NULL,
    is_active       boolean      NOT NULL DEFAULT true,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_enum_type_code UNIQUE (enum_type_code)
);

CREATE TABLE master_data.enum_value (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    enum_type_id    bigint       NOT NULL REFERENCES master_data.enum_type(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    enum_code       varchar(60)  NOT NULL,
    sort_order      integer      NOT NULL DEFAULT 1,
    is_active       boolean      NOT NULL DEFAULT true,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_enum_value_type_code UNIQUE (enum_type_id, enum_code),
    CONSTRAINT chk_enum_value_sort CHECK (sort_order >= 0)
);

CREATE TABLE master_data.enum_value_translation (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    enum_value_id   bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE CASCADE,
    language_id     bigint       NOT NULL REFERENCES master_data.language(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    display_name    varchar(150) NOT NULL,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_enum_value_translation_pair UNIQUE (enum_value_id, language_id)
);

-- 4. Domain Master Taxonomies
CREATE TABLE master_data.skill (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    skill_name      varchar(100) NOT NULL,
    skill_category  varchar(100) NOT NULL,
    is_active       boolean      NOT NULL DEFAULT true,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_skill_skill_name UNIQUE (skill_name)
);

CREATE TABLE master_data.qualification (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    qualification_code  varchar(50)  NOT NULL,
    qualification_name  varchar(150) NOT NULL,
    education_level     varchar(60)  NOT NULL,
    sort_order          integer      NOT NULL DEFAULT 1,
    is_active           boolean      NOT NULL DEFAULT true,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_qualification_code UNIQUE (qualification_code)
);

CREATE TABLE master_data.industry (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    industry_code   varchar(50)  NOT NULL,
    industry_name   varchar(150) NOT NULL,
    is_active       boolean      NOT NULL DEFAULT true,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_industry_code UNIQUE (industry_code),
    CONSTRAINT uq_industry_name UNIQUE (industry_name)
);

CREATE TABLE master_data.job_role (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    industry_id     bigint       REFERENCES master_data.industry(id) ON UPDATE CASCADE ON DELETE SET NULL,
    job_role_code   varchar(60)  NOT NULL,
    job_role_name   varchar(150) NOT NULL,
    is_active       boolean      NOT NULL DEFAULT true,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_job_role_code UNIQUE (job_role_code)
);

CREATE TABLE master_data.employment_type (
    id                   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    employment_type_code varchar(50)  NOT NULL,
    label_key            varchar(150) NOT NULL,
    sort_order           integer      NOT NULL DEFAULT 1,
    is_active            boolean      NOT NULL DEFAULT true,
    created_at           timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by           bigint,
    updated_at           timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by           bigint,
    CONSTRAINT uq_employment_type_code UNIQUE (employment_type_code)
);

CREATE TABLE master_data.work_mode (
    id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    work_mode_code  varchar(50)  NOT NULL,
    label_key       varchar(150) NOT NULL,
    sort_order      integer      NOT NULL DEFAULT 1,
    is_active       boolean      NOT NULL DEFAULT true,
    created_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by      bigint,
    updated_at      timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by      bigint,
    CONSTRAINT uq_work_mode_code UNIQUE (work_mode_code)
);

CREATE TABLE master_data.job_category (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    job_category_code   varchar(60)  NOT NULL,
    label_key           varchar(150) NOT NULL,
    is_primary_revenue  boolean      NOT NULL DEFAULT false,
    sort_order          integer      NOT NULL DEFAULT 1,
    is_active           boolean      NOT NULL DEFAULT true,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_job_category_code UNIQUE (job_category_code)
);

CREATE TABLE master_data.recruitment_stage (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    stage_code          varchar(50)  NOT NULL,
    label_key           varchar(150) NOT NULL,
    stage_order         integer      NOT NULL,
    is_terminal         boolean      NOT NULL DEFAULT false,
    is_active           boolean      NOT NULL DEFAULT true,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_recruitment_stage_code UNIQUE (stage_code),
    CONSTRAINT uq_recruitment_stage_order UNIQUE (stage_order),
    CONSTRAINT chk_recruitment_stage_order CHECK (stage_order > 0)
);

-- 5. Data Retention Policy Registry (Rule 4)
CREATE TABLE master_data.retention_policy (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    schema_name             varchar(64)  NOT NULL,
    table_name              varchar(64)  NOT NULL,
    delete_mode             varchar(20)  NOT NULL,
    inactivity_retain_days  integer,
    deletion_request_days   integer,
    legal_basis             varchar(250) NOT NULL,
    is_active               boolean      NOT NULL DEFAULT true,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_retention_policy_entity UNIQUE (schema_name, table_name),
    CONSTRAINT chk_retention_delete_mode CHECK (delete_mode IN ('soft_delete', 'hard_delete', 'append_only', 'anonymise')),
    CONSTRAINT chk_retention_days_pos CHECK (
        (inactivity_retain_days IS NULL OR inactivity_retain_days > 0) AND
        (deletion_request_days IS NULL OR deletion_request_days >= 0)
    )
);

-- Sensitivity Comments (Rule 6)
COMMENT ON COLUMN master_data.city.latitude IS 'Sensitivity: Public | Coordinates precision numeric(9,6) WGS84';
COMMENT ON COLUMN master_data.city.longitude IS 'Sensitivity: Public | Coordinates precision numeric(9,6) WGS84';
COMMENT ON COLUMN master_data.country.country_code IS 'Sensitivity: Public | ISO 3166-1 alpha-2';
COMMENT ON COLUMN master_data.currency.currency_code IS 'Sensitivity: Public | ISO 4217 alpha-3';
COMMENT ON COLUMN master_data.skill.skill_name IS 'Sensitivity: Public | Standardized skill taxonomy term';
COMMENT ON COLUMN master_data.ui_translation.translated_text IS 'Sensitivity: Public | Localized UI string';
