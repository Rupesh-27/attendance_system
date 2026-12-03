-- ============================================================================
-- BrandHRMS Mobile Attendance & Leave Management - Complete Database Schema
-- Engine: PostgreSQL
-- Consolidated from migrations/000001 through migrations/000013 (mob_* tables)
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ----------------------------------------------------------------------------
-- 1. Table: mob_offices
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mob_offices (
    id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name          VARCHAR(100) NOT NULL,
    latitude      DOUBLE PRECISION NOT NULL,
    longitude     DOUBLE PRECISION NOT NULL,
    radius_meters DOUBLE PRECISION NOT NULL DEFAULT 10.0,
    timezone      VARCHAR(50) NOT NULL DEFAULT 'Asia/Kolkata',
    is_active     BOOLEAN NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_office_latitude CHECK (latitude BETWEEN -90 AND 90),
    CONSTRAINT chk_office_longitude CHECK (longitude BETWEEN -180 AND 180),
    CONSTRAINT chk_office_radius CHECK (radius_meters > 0)
);

-- ----------------------------------------------------------------------------
-- 2. Table: mob_employees
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mob_employees (
    id                          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_code               VARCHAR(50) NOT NULL UNIQUE,
    password_hash               VARCHAR(255) NOT NULL,
    full_name                   VARCHAR(150) NOT NULL,
    email                       VARCHAR(150) NULL UNIQUE,
    role                        VARCHAR(20) NOT NULL DEFAULT 'EMPLOYEE',
    office_id                   UUID NOT NULL REFERENCES mob_offices(id) ON DELETE RESTRICT,
    is_active                   BOOLEAN NOT NULL DEFAULT TRUE,
    location_attendance_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    active_session_id           UUID NULL,
    device_id                   VARCHAR(150) NULL,
    device_model                VARCHAR(150) NULL,
    device_bound_at             TIMESTAMPTZ NULL,
    created_at                  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at                  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_employee_role CHECK (role = 'EMPLOYEE')
);

CREATE INDEX IF NOT EXISTS idx_employees_code ON mob_employees(employee_code);
CREATE INDEX IF NOT EXISTS idx_employees_office ON mob_employees(office_id);
CREATE INDEX IF NOT EXISTS idx_employees_active_session ON mob_employees(active_session_id);
CREATE INDEX IF NOT EXISTS idx_mob_employees_device_id ON mob_employees(device_id);

-- ----------------------------------------------------------------------------
-- 3. Table: mob_attendance_sessions
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mob_attendance_sessions (
    id                        UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id               UUID NOT NULL REFERENCES mob_employees(id) ON DELETE RESTRICT,
    office_id                 UUID NOT NULL REFERENCES mob_offices(id) ON DELETE RESTRICT,
    attendance_day            DATE NOT NULL DEFAULT CURRENT_DATE,

    office_snapshot_name      VARCHAR(100) NOT NULL,
    office_snapshot_lat       DOUBLE PRECISION NOT NULL,
    office_snapshot_lon       DOUBLE PRECISION NOT NULL,
    office_snapshot_radius    DOUBLE PRECISION NOT NULL,

    check_in_time             TIMESTAMPTZ NOT NULL,
    check_in_latitude         DOUBLE PRECISION NOT NULL,
    check_in_longitude        DOUBLE PRECISION NOT NULL,
    check_in_accuracy_meters  DOUBLE PRECISION NOT NULL,
    check_in_captured_at      TIMESTAMPTZ NOT NULL,
    check_in_distance_meters  DOUBLE PRECISION NOT NULL,
    check_in_address          TEXT NULL,

    check_out_time            TIMESTAMPTZ NULL,
    check_out_latitude        DOUBLE PRECISION NULL,
    check_out_longitude       DOUBLE PRECISION NULL,
    check_out_accuracy_meters DOUBLE PRECISION NULL,
    check_out_captured_at     TIMESTAMPTZ NULL,
    check_out_distance_meters DOUBLE PRECISION NULL,
    check_out_address         TEXT NULL,

    duration_seconds          BIGINT NULL,
    checkout_reason           VARCHAR(50) NOT NULL DEFAULT 'MANUAL',
    initial_out_of_radius_at  TIMESTAMPTZ NULL,
    status                    VARCHAR(20) NOT NULL DEFAULT 'CHECKED_IN',
    created_at                TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at                TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_attendance_status CHECK (status IN ('CHECKED_IN', 'CARRIED_OVER', 'COMPLETED')),
    CONSTRAINT chk_duration_non_negative CHECK (duration_seconds IS NULL OR duration_seconds >= 0)
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_unique_active_session_per_employee
ON mob_attendance_sessions (employee_id)
WHERE status IN ('CHECKED_IN', 'CARRIED_OVER');

CREATE INDEX IF NOT EXISTS idx_attendance_employee_history
ON mob_attendance_sessions (employee_id, check_in_time DESC);

CREATE INDEX IF NOT EXISTS idx_attendance_day
ON mob_attendance_sessions (employee_id, attendance_day DESC);

-- ----------------------------------------------------------------------------
-- 4. Table: mob_system_settings
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mob_system_settings (
    id                          SERIAL PRIMARY KEY,
    retry_interval_minutes      INT NOT NULL DEFAULT 2,
    max_retries                 INT NOT NULL DEFAULT 1,
    telegram_alerts_enabled     BOOLEAN NOT NULL DEFAULT TRUE,
    force_checkout_enabled      BOOLEAN NOT NULL DEFAULT TRUE,
    location_attendance_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    telegram_bot_token          VARCHAR(255) NULL,
    telegram_chat_id            VARCHAR(100) NULL,
    updated_at                  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO mob_system_settings (id, retry_interval_minutes, max_retries, telegram_alerts_enabled, force_checkout_enabled, location_attendance_enabled)
VALUES (1, 2, 1, TRUE, TRUE, TRUE)
ON CONFLICT (id) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 5. Table: mob_leave_types
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mob_leave_types (
    id               UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name             VARCHAR(100) NOT NULL UNIQUE,
    code             VARCHAR(20) NOT NULL UNIQUE,
    description      TEXT NULL,
    annual_allowance INT NOT NULL DEFAULT 0,
    is_paid          BOOLEAN NOT NULL DEFAULT TRUE,
    is_active        BOOLEAN NOT NULL DEFAULT TRUE,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO mob_leave_types (name, code, description, annual_allowance, is_paid)
VALUES
    ('Casual Leave', 'CL', 'For short personal matters and unforeseen urgent personal work', 12, TRUE),
    ('Sick Leave', 'SL', 'For illness, doctor visits, and medical recovery', 8, TRUE),
    ('Paid Leave', 'PL', 'Annual privilege leave for vacations and planned family events', 15, TRUE)
ON CONFLICT (code) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 6. Table: mob_employee_leave_balances
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mob_employee_leave_balances (
    id             UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id    UUID NOT NULL REFERENCES mob_employees(id) ON DELETE CASCADE,
    leave_type_id  UUID NOT NULL REFERENCES mob_leave_types(id) ON DELETE RESTRICT,
    year           INT NOT NULL,
    allocated_days NUMERIC(4, 1) NOT NULL DEFAULT 0.0,
    used_days      NUMERIC(4, 1) NOT NULL DEFAULT 0.0,
    remaining_days NUMERIC(4, 1) NOT NULL DEFAULT 0.0,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_employee_leave_balance UNIQUE (employee_id, leave_type_id, year),
    CONSTRAINT chk_balances_positive CHECK (allocated_days >= 0 AND used_days >= 0)
);

CREATE INDEX IF NOT EXISTS idx_leave_balances_emp_year
ON mob_employee_leave_balances(employee_id, year);

-- ----------------------------------------------------------------------------
-- 7. Table: mob_leave_applications
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mob_leave_applications (
    id               UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id      UUID NOT NULL REFERENCES mob_employees(id) ON DELETE CASCADE,
    leave_type_id    UUID NOT NULL REFERENCES mob_leave_types(id) ON DELETE RESTRICT,
    start_date       DATE NOT NULL,
    end_date         DATE NOT NULL,
    total_days       NUMERIC(4, 1) NOT NULL,
    is_half_day      BOOLEAN NOT NULL DEFAULT FALSE,
    half_day_session VARCHAR(20) NULL,
    reason           TEXT NOT NULL,
    applying_to      VARCHAR(150) DEFAULT 'Mathumitha',
    cc               TEXT NULL,
    attachment_url   VARCHAR(500) NULL,
    status           VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    reviewed_by      UUID NULL REFERENCES mob_employees(id) ON DELETE SET NULL,
    reviewed_at      TIMESTAMPTZ NULL,
    manager_remarks  TEXT NULL,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_leave_dates CHECK (start_date <= end_date),
    CONSTRAINT chk_leave_status CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'CANCELLED', 'WITHDRAWN', 'CANCELLATION_PENDING')),
    CONSTRAINT chk_half_day_session CHECK (half_day_session IS NULL OR half_day_session IN ('FIRST_HALF', 'SECOND_HALF'))
);

CREATE INDEX IF NOT EXISTS idx_leave_applications_employee ON mob_leave_applications(employee_id);
CREATE INDEX IF NOT EXISTS idx_leave_applications_status ON mob_leave_applications(status);
CREATE INDEX IF NOT EXISTS idx_leave_applications_dates ON mob_leave_applications(start_date, end_date);

-- ----------------------------------------------------------------------------
-- 8. Table: mob_leave_attachment_files
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mob_leave_attachment_files (
    id                   UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    file_name            VARCHAR(255) NOT NULL,
    content_type         VARCHAR(100) NOT NULL,
    file_size            INT NOT NULL,
    file_data            BYTEA NOT NULL,
    employee_id          UUID NULL REFERENCES mob_employees(id) ON DELETE CASCADE,
    leave_application_id UUID NULL REFERENCES mob_leave_applications(id) ON DELETE SET NULL,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_leave_attachment_files_created_at ON mob_leave_attachment_files(created_at);
CREATE INDEX IF NOT EXISTS idx_leave_attachment_files_employee_id ON mob_leave_attachment_files(employee_id);
CREATE INDEX IF NOT EXISTS idx_leave_attachment_files_application_id ON mob_leave_attachment_files(leave_application_id);
