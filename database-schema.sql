--
-- PostgreSQL database dump
--

-- \restrict 2mECPuakTnICbvgZnJMy4kue0y4cuX25Gj9jI1NwXAcCm6nWUUDGLVJp0cFC1Ro

-- Dumped from database version 14.24 (Ubuntu 14.24-0ubuntu0.22.04.1)
-- Dumped by pg_dump version 14.24 (Ubuntu 14.24-0ubuntu0.22.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: pg_trgm; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;


--
-- Name: EXTENSION pg_trgm; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pg_trgm IS 'text similarity measurement and index searching based on trigrams';


--
-- Name: holiday_type_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.holiday_type_enum AS ENUM (
    'public',
    'restricted'
);


ALTER TYPE public.holiday_type_enum OWNER TO postgres;

--
-- Name: status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.status_enum AS ENUM (
    'approved',
    'rejected'
);


ALTER TYPE public.status_enum OWNER TO postgres;

--
-- Name: working_type_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.working_type_enum AS ENUM (
    'WORK_FROM_HOME',
    'ON_DUTY'
);


ALTER TYPE public.working_type_enum OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ask_hr_activities; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ask_hr_activities (
    id bigint NOT NULL,
    ask_hr_id bigint NOT NULL,
    employee_id character varying(50) NOT NULL,
    action character varying(30) NOT NULL,
    details text,
    actor_id bigint,
    actor_type character varying(20),
    actor_name character varying(120),
    created_at timestamp with time zone
);


ALTER TABLE public.ask_hr_activities OWNER TO postgres;

--
-- Name: ask_hr_activities_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.ask_hr_activities_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.ask_hr_activities_id_seq OWNER TO postgres;

--
-- Name: ask_hr_activities_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.ask_hr_activities_id_seq OWNED BY public.ask_hr_activities.id;


--
-- Name: ask_hr_admin_configs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ask_hr_admin_configs (
    id bigint NOT NULL,
    date timestamp with time zone,
    recurring_days text,
    start_time text,
    end_time text,
    slot_duration bigint,
    max_slots bigint,
    auto_email boolean,
    email_frequency text,
    email_time text,
    company_id bigint,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    slot_reminder boolean
);


ALTER TABLE public.ask_hr_admin_configs OWNER TO postgres;

--
-- Name: ask_hr_admin_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.ask_hr_admin_configs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.ask_hr_admin_configs_id_seq OWNER TO postgres;

--
-- Name: ask_hr_admin_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.ask_hr_admin_configs_id_seq OWNED BY public.ask_hr_admin_configs.id;


--
-- Name: ask_hr_email_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ask_hr_email_logs (
    id bigint NOT NULL,
    type text,
    sent_at timestamp with time zone,
    company_id bigint,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.ask_hr_email_logs OWNER TO postgres;

--
-- Name: ask_hr_email_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.ask_hr_email_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.ask_hr_email_logs_id_seq OWNER TO postgres;

--
-- Name: ask_hr_email_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.ask_hr_email_logs_id_seq OWNED BY public.ask_hr_email_logs.id;


--
-- Name: ask_hrs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ask_hrs (
    id bigint NOT NULL,
    employee_id text NOT NULL,
    employee_name text NOT NULL,
    department text,
    designation text,
    date text,
    priority text,
    from_time text,
    to_time text,
    reason text,
    company_id bigint,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    status text DEFAULT 'Pending'::text,
    reminder_sent boolean DEFAULT false,
    hr_reminder_sent boolean DEFAULT false
);


ALTER TABLE public.ask_hrs OWNER TO postgres;

--
-- Name: ask_hrs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.ask_hrs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.ask_hrs_id_seq OWNER TO postgres;

--
-- Name: ask_hrs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.ask_hrs_id_seq OWNED BY public.ask_hrs.id;


--
-- Name: attendance_cycles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.attendance_cycles (
    id integer NOT NULL,
    company_id bigint NOT NULL,
    branch_id bigint,
    cycle_type character varying(50) NOT NULL,
    start_day bigint NOT NULL,
    end_day bigint NOT NULL,
    payroll_process_day bigint NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


ALTER TABLE public.attendance_cycles OWNER TO postgres;

--
-- Name: attendance_cycles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.attendance_cycles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.attendance_cycles_id_seq OWNER TO postgres;

--
-- Name: attendance_cycles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.attendance_cycles_id_seq OWNED BY public.attendance_cycles.id;


--
-- Name: attendance_device_employee_mapping; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.attendance_device_employee_mapping (
    id bigint NOT NULL,
    company_id bigint DEFAULT 1 NOT NULL,
    branch_id bigint,
    device_id character varying(64) NOT NULL,
    device_user_id character varying(64) NOT NULL,
    employee_id character varying(64) NOT NULL,
    status character varying(32) DEFAULT 'active'::character varying,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.attendance_device_employee_mapping OWNER TO postgres;

--
-- Name: attendance_device_employee_mapping_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.attendance_device_employee_mapping_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.attendance_device_employee_mapping_id_seq OWNER TO postgres;

--
-- Name: attendance_device_employee_mapping_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.attendance_device_employee_mapping_id_seq OWNED BY public.attendance_device_employee_mapping.id;


--
-- Name: attendance_devices; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.attendance_devices (
    id bigint NOT NULL,
    company_id bigint DEFAULT 1 NOT NULL,
    branch_id bigint,
    device_id character varying(64) NOT NULL,
    device_name character varying(128),
    location character varying(255),
    status character varying(32) DEFAULT 'active'::character varying,
    api_key_hash character varying(128),
    last_sync_at timestamp with time zone,
    last_successful_sync_at timestamp with time zone,
    last_received_log_id bigint DEFAULT 0,
    last_error text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.attendance_devices OWNER TO postgres;

--
-- Name: attendance_devices_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.attendance_devices_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.attendance_devices_id_seq OWNER TO postgres;

--
-- Name: attendance_devices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.attendance_devices_id_seq OWNED BY public.attendance_devices.id;


--
-- Name: attendance_events; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.attendance_events (
    id bigint NOT NULL,
    attendance_id bigint,
    event_type text,
    event_time timestamp with time zone,
    created_at timestamp with time zone,
    company_id bigint,
    branch_id bigint,
    work_type text,
    login_source text,
    ip_address text,
    location text
);


ALTER TABLE public.attendance_events OWNER TO postgres;

--
-- Name: attendance_events_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.attendance_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.attendance_events_id_seq OWNER TO postgres;

--
-- Name: attendance_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.attendance_events_id_seq OWNED BY public.attendance_events.id;


--
-- Name: attendance_finalization_deductions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.attendance_finalization_deductions (
    id bigint NOT NULL,
    employee_id character varying(255) NOT NULL,
    attendance_date timestamp without time zone NOT NULL,
    exception character varying(80),
    days numeric(5,2) NOT NULL,
    leave_type character varying(30) NOT NULL,
    leave_grant_id bigint,
    reason text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.attendance_finalization_deductions OWNER TO postgres;

--
-- Name: attendance_finalization_deductions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.attendance_finalization_deductions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.attendance_finalization_deductions_id_seq OWNER TO postgres;

--
-- Name: attendance_finalization_deductions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.attendance_finalization_deductions_id_seq OWNED BY public.attendance_finalization_deductions.id;


--
-- Name: attendance_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.attendance_logs (
    id bigint NOT NULL,
    employee_id text,
    employee_name text,
    company_id bigint,
    branch_id bigint,
    attendance_date text,
    first_in text,
    last_out text,
    late_in text,
    early_out text,
    total_work_hrs text,
    break_hrs text,
    actual_work_hrs text,
    work_hrs_in_shift text,
    shortfall_hrs text,
    excess_hrs text,
    shift_id bigint,
    is_late boolean,
    web_login boolean,
    swipe boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    is_early boolean,
    permission_flag bigint,
    half_day_leave_flag bigint,
    full_day_leave_flag bigint,
    is_processed boolean DEFAULT false,
    session1_first_in text,
    session1_last_out text,
    session2_first_in text,
    session2_last_out text,
    attendance_status text,
    leave_type_name text,
    latitude text,
    longitude text,
    city text,
    area text,
    country text,
    device text,
    os text,
    browser text,
    user_agent text,
    location_status text,
    work_type text DEFAULT 'office'::text,
    ip_address text
);


ALTER TABLE public.attendance_logs OWNER TO postgres;

--
-- Name: attendance_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.attendance_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.attendance_logs_id_seq OWNER TO postgres;

--
-- Name: attendance_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.attendance_logs_id_seq OWNED BY public.attendance_logs.id;


--
-- Name: attendance_punches; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.attendance_punches (
    id bigint NOT NULL,
    company_id bigint DEFAULT 1 NOT NULL,
    branch_id bigint,
    device_id character varying(64) NOT NULL,
    device_log_id bigint DEFAULT 0,
    device_user_id character varying(64) NOT NULL,
    employee_id character varying(64) NOT NULL,
    punch_time timestamp with time zone NOT NULL,
    direction character varying(16) NOT NULL,
    external_id character varying(64) NOT NULL,
    source character varying(32) DEFAULT 'biometric'::character varying,
    created_at timestamp with time zone
);


ALTER TABLE public.attendance_punches OWNER TO postgres;

--
-- Name: attendance_punches_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.attendance_punches_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.attendance_punches_id_seq OWNER TO postgres;

--
-- Name: attendance_punches_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.attendance_punches_id_seq OWNED BY public.attendance_punches.id;


--
-- Name: attendance_sync_audit_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.attendance_sync_audit_logs (
    id bigint NOT NULL,
    company_id bigint DEFAULT 1 NOT NULL,
    device_id character varying(64) NOT NULL,
    batch_size bigint,
    accepted_count bigint,
    duplicate_count bigint,
    failed_count bigint,
    ip_address character varying(64),
    user_agent character varying(255),
    created_at timestamp with time zone
);


ALTER TABLE public.attendance_sync_audit_logs OWNER TO postgres;

--
-- Name: attendance_sync_audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.attendance_sync_audit_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.attendance_sync_audit_logs_id_seq OWNER TO postgres;

--
-- Name: attendance_sync_audit_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.attendance_sync_audit_logs_id_seq OWNED BY public.attendance_sync_audit_logs.id;


--
-- Name: attendances; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.attendances (
    id bigint NOT NULL,
    company_id bigint,
    branch_id bigint,
    user_id bigint,
    shift_id bigint,
    date timestamp with time zone NOT NULL,
    first_in timestamp with time zone,
    last_out timestamp with time zone,
    late_in bigint,
    early_out bigint,
    total_work_hrs bigint,
    break_hrs bigint,
    actual_work_hrs bigint,
    work_hrs_in_shift bigint,
    shortfall_hrs bigint,
    excess_hrs bigint,
    web_login boolean,
    swipe boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.attendances OWNER TO postgres;

--
-- Name: attendances_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.attendances_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.attendances_id_seq OWNER TO postgres;

--
-- Name: attendances_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.attendances_id_seq OWNED BY public.attendances.id;


--
-- Name: basic_rehire_infos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.basic_rehire_infos (
    id bigint NOT NULL,
    employee_no text,
    name text,
    date_of_birth timestamp with time zone,
    aadhar_number text,
    gender text,
    reporting_manager text,
    status text,
    date_of_joining timestamp with time zone,
    referred_by text,
    probation_period bigint DEFAULT 180,
    confirmation_date timestamp with time zone,
    email text,
    mobile_number text,
    emergency_contact_name text,
    emergency_contact_no text,
    fathers_name text,
    spouse_name text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.basic_rehire_infos OWNER TO postgres;

--
-- Name: basic_rehire_infos_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.basic_rehire_infos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.basic_rehire_infos_id_seq OWNER TO postgres;

--
-- Name: basic_rehire_infos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.basic_rehire_infos_id_seq OWNED BY public.basic_rehire_infos.id;


--
-- Name: branch_logins; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.branch_logins (
    id bigint NOT NULL,
    branch_id bigint NOT NULL,
    category_id bigint NOT NULL,
    email text NOT NULL,
    password text NOT NULL,
    role_id bigint,
    is_active boolean DEFAULT false,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    company_id bigint
);


ALTER TABLE public.branch_logins OWNER TO postgres;

--
-- Name: branch_logins_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.branch_logins_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.branch_logins_id_seq OWNER TO postgres;

--
-- Name: branch_logins_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.branch_logins_id_seq OWNED BY public.branch_logins.id;


--
-- Name: branches; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.branches (
    id bigint NOT NULL,
    company_id bigint NOT NULL,
    branch_name character varying(100) NOT NULL,
    type character varying(50),
    address character varying(255),
    city character varying(100),
    state character varying(100),
    country character varying(100),
    zip_code character varying(20),
    admin_name character varying(100),
    admin_email character varying(100),
    admin_phone_no character varying(20),
    registration_number character varying(100),
    registration_date text,
    poc_name character varying(100),
    poc_email character varying(100),
    poc_phone character varying(20),
    official_email character varying(100),
    official_phone character varying(20),
    website_url character varying(255),
    industry_type character varying(100),
    business_hours character varying(100),
    time_zone character varying(50),
    language character varying(20),
    currency character varying(20),
    status text DEFAULT 'active'::text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    deleted_at timestamp with time zone
);


ALTER TABLE public.branches OWNER TO postgres;

--
-- Name: branches_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.branches_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.branches_id_seq OWNER TO postgres;

--
-- Name: branches_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.branches_id_seq OWNED BY public.branches.id;


--
-- Name: bulk_import_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.bulk_import_logs (
    id bigint NOT NULL,
    company_id bigint NOT NULL,
    user_id bigint NOT NULL,
    file_name character varying(255),
    total_rows bigint,
    valid_rows bigint,
    error_rows bigint,
    created_rows bigint,
    failed_rows bigint,
    status character varying(20) DEFAULT 'completed'::character varying,
    errors text,
    created_at timestamp with time zone
);


ALTER TABLE public.bulk_import_logs OWNER TO postgres;

--
-- Name: bulk_import_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.bulk_import_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.bulk_import_logs_id_seq OWNER TO postgres;

--
-- Name: bulk_import_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.bulk_import_logs_id_seq OWNED BY public.bulk_import_logs.id;


--
-- Name: categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categories (
    id bigint NOT NULL,
    category_name character varying(100) NOT NULL,
    category_code character varying(100) NOT NULL,
    status character varying(50) DEFAULT 'active'::character varying,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.categories OWNER TO postgres;

--
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.categories_id_seq OWNER TO postgres;

--
-- Name: categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.categories_id_seq OWNED BY public.categories.id;


--
-- Name: companies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.companies (
    id bigint NOT NULL,
    name text NOT NULL,
    size text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.companies OWNER TO postgres;

--
-- Name: companies_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.companies_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.companies_id_seq OWNER TO postgres;

--
-- Name: companies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.companies_id_seq OWNED BY public.companies.id;


--
-- Name: company_infos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.company_infos (
    id bigint NOT NULL,
    company_id bigint NOT NULL,
    name text NOT NULL,
    type text NOT NULL,
    address text NOT NULL,
    city text NOT NULL,
    state text NOT NULL,
    country text NOT NULL,
    official_email text NOT NULL,
    official_telephone text NOT NULL,
    registration_number text NOT NULL,
    registration_date text NOT NULL,
    ceo_name text NOT NULL,
    ceo_email text NOT NULL,
    ceo_phone text NOT NULL,
    point_of_contact_name text NOT NULL,
    point_of_contact_email text NOT NULL,
    point_of_contact_phone text NOT NULL,
    website_url text,
    industry_type text NOT NULL,
    business_hours text,
    time_zone character varying(50),
    language text NOT NULL,
    currency text NOT NULL,
    is_approved boolean DEFAULT false,
    status text DEFAULT 'pending'::text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    deleted_at timestamp with time zone,
    logo text,
    parent_company_id bigint,
    zip_code text,
    size character varying(50),
    allow_restricted_holiday boolean DEFAULT false
);


ALTER TABLE public.company_infos OWNER TO postgres;

--
-- Name: company_infos_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.company_infos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.company_infos_id_seq OWNER TO postgres;

--
-- Name: company_infos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.company_infos_id_seq OWNED BY public.company_infos.id;


--
-- Name: company_policies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.company_policies (
    id bigint NOT NULL,
    title character varying(255) NOT NULL,
    description text,
    category_id bigint,
    file_path character varying(500) NOT NULL,
    is_enabled boolean DEFAULT false,
    requires_acknowledgment boolean DEFAULT true,
    effective_date timestamp with time zone,
    company_id bigint NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    deleted_at timestamp with time zone
);


ALTER TABLE public.company_policies OWNER TO postgres;

--
-- Name: company_policies_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.company_policies_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.company_policies_id_seq OWNER TO postgres;

--
-- Name: company_policies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.company_policies_id_seq OWNED BY public.company_policies.id;


--
-- Name: countries; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.countries (
    id bigint NOT NULL,
    name character varying(75) NOT NULL,
    tel_code integer NOT NULL,
    code character(2) NOT NULL
);


ALTER TABLE public.countries OWNER TO postgres;

--
-- Name: countries_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.countries ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.countries_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: ctc_templates; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ctc_templates (
    id bigint NOT NULL,
    company_id bigint NOT NULL,
    name character varying(50) NOT NULL,
    type character varying(20) NOT NULL,
    designation_id bigint,
    structure_id bigint NOT NULL,
    min_ctc numeric(15,2),
    max_ctc numeric(15,2),
    is_active boolean DEFAULT true,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.ctc_templates OWNER TO postgres;

--
-- Name: ctc_templates_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.ctc_templates_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.ctc_templates_id_seq OWNER TO postgres;

--
-- Name: ctc_templates_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.ctc_templates_id_seq OWNED BY public.ctc_templates.id;


--
-- Name: daily_quotes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.daily_quotes (
    id bigint NOT NULL,
    text text NOT NULL,
    author character varying(100),
    date timestamp with time zone,
    created_at timestamp with time zone
);


ALTER TABLE public.daily_quotes OWNER TO postgres;

--
-- Name: daily_quotes_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.daily_quotes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.daily_quotes_id_seq OWNER TO postgres;

--
-- Name: daily_quotes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.daily_quotes_id_seq OWNED BY public.daily_quotes.id;


--
-- Name: departments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.departments (
    id integer NOT NULL,
    name text,
    total_members bigint,
    status text,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    deleted_at timestamp with time zone,
    department_id character varying(255),
    manager_name character varying(100),
    manager_email character varying(100),
    manager_id text,
    branch_id bigint,
    company_id bigint,
    sub_company_id bigint
);


ALTER TABLE public.departments OWNER TO postgres;

--
-- Name: departments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.departments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.departments_id_seq OWNER TO postgres;

--
-- Name: departments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.departments_id_seq OWNED BY public.departments.id;


--
-- Name: designations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.designations (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    department_id character varying(255) NOT NULL,
    total_members bigint DEFAULT 0,
    manager_name character varying(100),
    manager_id text,
    manager_email character varying(100),
    status text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    company_id bigint,
    branch_id bigint,
    parent_designation_id bigint
);


ALTER TABLE public.designations OWNER TO postgres;

--
-- Name: designations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.designations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.designations_id_seq OWNER TO postgres;

--
-- Name: designations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.designations_id_seq OWNED BY public.designations.id;


--
-- Name: email_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.email_logs (
    id bigint NOT NULL,
    employee_id character varying(50) NOT NULL,
    email_type character varying(50) NOT NULL,
    sent_date date NOT NULL,
    created_at timestamp with time zone
);


ALTER TABLE public.email_logs OWNER TO postgres;

--
-- Name: email_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.email_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.email_logs_id_seq OWNER TO postgres;

--
-- Name: email_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.email_logs_id_seq OWNED BY public.email_logs.id;


--
-- Name: email_otps; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.email_otps (
    id bigint NOT NULL,
    email text,
    user_id bigint,
    category_id bigint,
    otp text,
    expires_at timestamp with time zone,
    created_at timestamp with time zone
);


ALTER TABLE public.email_otps OWNER TO postgres;

--
-- Name: email_otps_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.email_otps_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.email_otps_id_seq OWNER TO postgres;

--
-- Name: email_otps_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.email_otps_id_seq OWNED BY public.email_otps.id;


--
-- Name: employee_addresses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_addresses (
    id bigint NOT NULL,
    employee_id text NOT NULL,
    address_type text,
    street text,
    city text,
    state text,
    country text,
    pin_code text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.employee_addresses OWNER TO postgres;

--
-- Name: employee_addresses_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_addresses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_addresses_id_seq OWNER TO postgres;

--
-- Name: employee_addresses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_addresses_id_seq OWNED BY public.employee_addresses.id;


--
-- Name: employee_code_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_code_history (
    id integer NOT NULL,
    employee_id character varying(255) NOT NULL,
    old_code character varying(50),
    new_code character varying(50) NOT NULL,
    reason text NOT NULL,
    changed_by bigint,
    created_at timestamp with time zone
);


ALTER TABLE public.employee_code_history OWNER TO postgres;

--
-- Name: employee_code_history_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_code_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_code_history_id_seq OWNER TO postgres;

--
-- Name: employee_code_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_code_history_id_seq OWNED BY public.employee_code_history.id;


--
-- Name: employee_document_activities; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_document_activities (
    id bigint NOT NULL,
    document_file_id bigint NOT NULL,
    employee_id character varying(50) NOT NULL,
    action character varying(30) NOT NULL,
    details text,
    actor_user_id bigint,
    created_at timestamp with time zone
);


ALTER TABLE public.employee_document_activities OWNER TO postgres;

--
-- Name: employee_document_activities_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_document_activities_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_document_activities_id_seq OWNER TO postgres;

--
-- Name: employee_document_activities_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_document_activities_id_seq OWNED BY public.employee_document_activities.id;


--
-- Name: employee_document_categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_document_categories (
    id bigint NOT NULL,
    name character varying(100) NOT NULL,
    description character varying(255),
    sort_order bigint DEFAULT 0,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    deleted_at timestamp with time zone
);


ALTER TABLE public.employee_document_categories OWNER TO postgres;

--
-- Name: employee_document_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_document_categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_document_categories_id_seq OWNER TO postgres;

--
-- Name: employee_document_categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_document_categories_id_seq OWNED BY public.employee_document_categories.id;


--
-- Name: employee_document_files; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_document_files (
    id bigint NOT NULL,
    employee_id character varying(50) NOT NULL,
    document_type_id bigint NOT NULL,
    document_name character varying(255) NOT NULL,
    file_name character varying(255) NOT NULL,
    file_path character varying(500) NOT NULL,
    file_size bigint,
    mime_type character varying(100),
    status character varying(20) DEFAULT 'pending'::character varying,
    uploaded_by bigint,
    verified_by bigint,
    verified_at timestamp with time zone,
    remarks character varying(500),
    rejection_reason character varying(500),
    issue_date timestamp with time zone,
    expiry_date timestamp with time zone,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    deleted_at timestamp with time zone
);


ALTER TABLE public.employee_document_files OWNER TO postgres;

--
-- Name: employee_document_files_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_document_files_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_document_files_id_seq OWNER TO postgres;

--
-- Name: employee_document_files_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_document_files_id_seq OWNED BY public.employee_document_files.id;


--
-- Name: employee_document_types; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_document_types (
    id bigint NOT NULL,
    category_id bigint NOT NULL,
    name character varying(100) NOT NULL,
    required boolean DEFAULT false,
    sort_order bigint DEFAULT 0,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    deleted_at timestamp with time zone
);


ALTER TABLE public.employee_document_types OWNER TO postgres;

--
-- Name: employee_document_types_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_document_types_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_document_types_id_seq OWNER TO postgres;

--
-- Name: employee_document_types_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_document_types_id_seq OWNED BY public.employee_document_types.id;


--
-- Name: employee_documents; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_documents (
    id bigint NOT NULL,
    employee_id text,
    resume_file_name text,
    resume_file_path text,
    pan_or_aadhaar_file_name text,
    pan_or_aadhaar_file_path text,
    educatuion_cert_file_name text,
    educatuion_cert_file_path text,
    experience_letter_file_name text,
    experience_letter_file_path text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    education_cert_file_name text,
    education_cert_file_path text
);


ALTER TABLE public.employee_documents OWNER TO postgres;

--
-- Name: employee_documents_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_documents_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_documents_id_seq OWNER TO postgres;

--
-- Name: employee_documents_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_documents_id_seq OWNED BY public.employee_documents.id;


--
-- Name: employee_educations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_educations (
    id bigint NOT NULL,
    employee_id text NOT NULL,
    highest_qualification text,
    institute text,
    duration text,
    year_of_passing bigint,
    grade_percentage text,
    additional_certifications text,
    specialization text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.employee_educations OWNER TO postgres;

--
-- Name: employee_educations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_educations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_educations_id_seq OWNER TO postgres;

--
-- Name: employee_educations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_educations_id_seq OWNED BY public.employee_educations.id;


--
-- Name: employee_family_members; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_family_members (
    id bigint NOT NULL,
    employee_id text NOT NULL,
    name text,
    relation text,
    dob timestamp with time zone,
    blood_group text,
    nationality text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    occupation text,
    phone_number text,
    relation_type text,
    gender text
);


ALTER TABLE public.employee_family_members OWNER TO postgres;

--
-- Name: employee_family_members_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_family_members_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_family_members_id_seq OWNER TO postgres;

--
-- Name: employee_family_members_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_family_members_id_seq OWNED BY public.employee_family_members.id;


--
-- Name: employee_insurance_enrollments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_insurance_enrollments (
    id bigint NOT NULL,
    employee_id bigint NOT NULL,
    company_id bigint NOT NULL,
    policy_type_id bigint NOT NULL,
    status character varying(50) DEFAULT 'Pending'::character varying,
    custom_data jsonb,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.employee_insurance_enrollments OWNER TO postgres;

--
-- Name: employee_insurance_enrollments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_insurance_enrollments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_insurance_enrollments_id_seq OWNER TO postgres;

--
-- Name: employee_insurance_enrollments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_insurance_enrollments_id_seq OWNED BY public.employee_insurance_enrollments.id;


--
-- Name: employee_monthly_summaries; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_monthly_summaries (
    id bigint NOT NULL,
    employee_id text,
    month bigint,
    year bigint,
    total_work_hrs numeric,
    total_actual_work_hrs numeric,
    total_break_hrs numeric,
    total_excess_hrs numeric,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.employee_monthly_summaries OWNER TO postgres;

--
-- Name: employee_monthly_summaries_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_monthly_summaries_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_monthly_summaries_id_seq OWNER TO postgres;

--
-- Name: employee_monthly_summaries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_monthly_summaries_id_seq OWNED BY public.employee_monthly_summaries.id;


--
-- Name: employee_number_series; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_number_series (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    prefix character varying(10) NOT NULL,
    current_sequence integer DEFAULT 0,
    is_manual boolean DEFAULT false,
    company_id bigint,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.employee_number_series OWNER TO postgres;

--
-- Name: employee_number_series_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_number_series_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_number_series_id_seq OWNER TO postgres;

--
-- Name: employee_number_series_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_number_series_id_seq OWNED BY public.employee_number_series.id;


--
-- Name: employee_off_boardings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_off_boardings (
    id bigint NOT NULL,
    employee_no text,
    employee_name text,
    offboarding_type text,
    initiated_by_user text,
    effective_offboarding_date timestamp with time zone,
    reporting_manager text,
    department text,
    designation text,
    reason_for_offboarding text,
    supporting_document text,
    notice_period_served text,
    notice_months bigint,
    notice_period_from_date timestamp with time zone,
    notice_period_to_date timestamp with time zone,
    rehire_eligibility text,
    rehire_remarks text,
    offboarding_status text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.employee_off_boardings OWNER TO postgres;

--
-- Name: employee_off_boardings_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_off_boardings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_off_boardings_id_seq OWNER TO postgres;

--
-- Name: employee_off_boardings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_off_boardings_id_seq OWNED BY public.employee_off_boardings.id;


--
-- Name: employee_permissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_permissions (
    id bigint NOT NULL,
    company_id bigint,
    branch_id bigint,
    employee_id text NOT NULL,
    permission_type_id bigint NOT NULL,
    balance_hours_before bigint,
    balance_hours_after numeric,
    count_before bigint,
    count_after bigint,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.employee_permissions OWNER TO postgres;

--
-- Name: employee_permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_permissions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_permissions_id_seq OWNER TO postgres;

--
-- Name: employee_permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_permissions_id_seq OWNED BY public.employee_permissions.id;


--
-- Name: employee_personal_details; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_personal_details (
    id bigint NOT NULL,
    employee_id text NOT NULL,
    gender text,
    blood_group text,
    marital_status text,
    place_of_birth text,
    religion text,
    date_of_birth timestamp with time zone,
    marriage_date timestamp with time zone,
    residential_status text,
    physically_challenged text,
    nationality text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    age bigint,
    height text,
    weight text
);


ALTER TABLE public.employee_personal_details OWNER TO postgres;

--
-- Name: employee_personal_details_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_personal_details_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_personal_details_id_seq OWNER TO postgres;

--
-- Name: employee_personal_details_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_personal_details_id_seq OWNED BY public.employee_personal_details.id;


--
-- Name: employee_positions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_positions (
    employee_no text,
    division text,
    cost_center text,
    grade text,
    designation text,
    location text,
    department text,
    company text,
    web_sign_in text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    shift_id bigint
);


ALTER TABLE public.employee_positions OWNER TO postgres;

--
-- Name: employee_profiles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_profiles (
    id bigint NOT NULL,
    employee_id text,
    first_name text,
    last_name text,
    location text,
    mobile_number text,
    company_email text,
    personal_email text,
    profile_photo text,
    is_profile_complete boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    deleted_at timestamp without time zone,
    company_id bigint,
    created_by bigint,
    created_by_type text,
    branch_id bigint,
    nick_name text,
    wish_me_on timestamp with time zone,
    biography text,
    linked_in character varying(255),
    git_hub character varying(255),
    status character varying(20) DEFAULT 'pending'::character varying,
    is_off_boarded boolean,
    offboarded_type text,
    branch_location text
);


ALTER TABLE public.employee_profiles OWNER TO postgres;

--
-- Name: employee_profiles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_profiles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_profiles_id_seq OWNER TO postgres;

--
-- Name: employee_profiles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_profiles_id_seq OWNED BY public.employee_profiles.id;


--
-- Name: employee_salaries; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_salaries (
    id integer NOT NULL,
    employee_id bigint NOT NULL,
    company_id bigint NOT NULL,
    structure_id bigint NOT NULL,
    template_id bigint NOT NULL,
    annual_ctc numeric(15,2) NOT NULL,
    effective_date date NOT NULL,
    is_active boolean DEFAULT true,
    revision_id bigint,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.employee_salaries OWNER TO postgres;

--
-- Name: employee_salaries_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_salaries_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_salaries_id_seq OWNER TO postgres;

--
-- Name: employee_salaries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_salaries_id_seq OWNED BY public.employee_salaries.id;


--
-- Name: employee_separations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_separations (
    id bigint NOT NULL,
    employee_no text,
    employee_name text,
    separation_type text,
    initiated_by_role text,
    initiated_by_user text,
    initiation_date timestamp with time zone,
    effective_separation_date timestamp with time zone,
    reporting_manager text,
    department text,
    designation text,
    reason_for_separation text,
    supporting_document text,
    notice_period_served text,
    rehire_eligibility text,
    rehire_remarks text,
    separation_status text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.employee_separations OWNER TO postgres;

--
-- Name: employee_separations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_separations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_separations_id_seq OWNER TO postgres;

--
-- Name: employee_separations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_separations_id_seq OWNED BY public.employee_separations.id;


--
-- Name: employee_shifts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_shifts (
    id bigint NOT NULL,
    shift_name character varying(100) NOT NULL,
    from_time text NOT NULL,
    to_time text NOT NULL,
    week_off text,
    status text DEFAULT 'Active'::text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    grace_time bigint,
    morning_break_from text,
    morning_break_to text,
    lunch_break_from text,
    lunch_break_to text,
    evening_break_from text,
    evening_break_to text,
    company_id bigint,
    branch_id bigint
);


ALTER TABLE public.employee_shifts OWNER TO postgres;

--
-- Name: employee_shifts_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_shifts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_shifts_id_seq OWNER TO postgres;

--
-- Name: employee_shifts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_shifts_id_seq OWNED BY public.employee_shifts.id;


--
-- Name: employee_statutory_and_bank_details; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_statutory_and_bank_details (
    id bigint NOT NULL,
    employee_id text NOT NULL,
    pf_number text,
    uan_number text,
    aadhar_number text,
    pan_number text,
    bank_name text,
    account_number text,
    ifsc_code text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    bank_branch text,
    account_type text,
    payment_type text,
    pf_join_date timestamp with time zone,
    is_existing_member_of_eps boolean,
    allow_epf_excess_contribution boolean,
    allow_eps_excess_contribution boolean,
    kyc_status text,
    kyc_document text,
    document_number text,
    name_in_document text,
    nominee_name text,
    nominee_relation text,
    nominee_dob timestamp with time zone,
    nominee_share_percentage text
);


ALTER TABLE public.employee_statutory_and_bank_details OWNER TO postgres;

--
-- Name: employee_statutory_and_bank_details_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_statutory_and_bank_details_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_statutory_and_bank_details_id_seq OWNER TO postgres;

--
-- Name: employee_statutory_and_bank_details_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_statutory_and_bank_details_id_seq OWNED BY public.employee_statutory_and_bank_details.id;


--
-- Name: employee_web_login_requests; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employee_web_login_requests (
    id bigint NOT NULL,
    employee_id text NOT NULL,
    name text NOT NULL,
    department text NOT NULL,
    designation text NOT NULL,
    from_date timestamp with time zone NOT NULL,
    to_date timestamp with time zone NOT NULL,
    reason text,
    status character varying(20) DEFAULT 'Pending'::character varying,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.employee_web_login_requests OWNER TO postgres;

--
-- Name: employee_web_login_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employee_web_login_requests_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employee_web_login_requests_id_seq OWNER TO postgres;

--
-- Name: employee_web_login_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employee_web_login_requests_id_seq OWNED BY public.employee_web_login_requests.id;


--
-- Name: employment_details; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employment_details (
    id bigint NOT NULL,
    employee_id text,
    joining_date timestamp with time zone,
    employee_type text,
    reporting_to text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    work_location text,
    shift_type text,
    employee_status text,
    shift_id bigint,
    role_id bigint,
    department_id text,
    dept_manager_name text,
    desig_manager_name text,
    department_uni_id bigint,
    designation_id bigint,
    department_manager_name text,
    designation_manager_name text,
    previous_company text,
    previous_designation text,
    previous_from_date timestamp with time zone,
    previous_to_date timestamp with time zone,
    reason_for_leaving text,
    internship_company character varying(255),
    internship_designation character varying(255),
    internship_from_date timestamp with time zone,
    internship_to_date timestamp with time zone,
    internship_project text
);


ALTER TABLE public.employment_details OWNER TO postgres;

--
-- Name: employment_details_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.employment_details_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.employment_details_id_seq OWNER TO postgres;

--
-- Name: employment_details_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.employment_details_id_seq OWNED BY public.employment_details.id;


--
-- Name: favorite_reports; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.favorite_reports (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    report_id bigint NOT NULL,
    created_at timestamp with time zone,
    company_id bigint
);


ALTER TABLE public.favorite_reports OWNER TO postgres;

--
-- Name: favorite_reports_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.favorite_reports_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.favorite_reports_id_seq OWNER TO postgres;

--
-- Name: favorite_reports_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.favorite_reports_id_seq OWNED BY public.favorite_reports.id;


--
-- Name: favourite_menus; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.favourite_menus (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    url character varying(255),
    location character varying(255) NOT NULL,
    status boolean DEFAULT true,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.favourite_menus OWNER TO postgres;

--
-- Name: favourite_menus_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.favourite_menus_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.favourite_menus_id_seq OWNER TO postgres;

--
-- Name: favourite_menus_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.favourite_menus_id_seq OWNED BY public.favourite_menus.id;


--
-- Name: global_currencies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.global_currencies (
    id bigint NOT NULL,
    code character varying(3) NOT NULL,
    name character varying(50),
    symbol character varying(10),
    country character varying(50),
    locale character varying(20),
    decimal_separator character varying(1),
    group_separator character varying(1),
    max_decimals bigint,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.global_currencies OWNER TO postgres;

--
-- Name: global_currencies_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.global_currencies_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.global_currencies_id_seq OWNER TO postgres;

--
-- Name: global_currencies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.global_currencies_id_seq OWNED BY public.global_currencies.id;


--
-- Name: global_locales; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.global_locales (
    id bigint NOT NULL,
    code character varying(20) NOT NULL,
    label character varying(50),
    example character varying(50),
    is_active boolean DEFAULT true,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.global_locales OWNER TO postgres;

--
-- Name: global_locales_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.global_locales_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.global_locales_id_seq OWNER TO postgres;

--
-- Name: global_locales_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.global_locales_id_seq OWNED BY public.global_locales.id;


--
-- Name: holidays; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.holidays (
    id bigint NOT NULL,
    holiday_name character varying(255) NOT NULL,
    from_date date NOT NULL,
    to_date date NOT NULL,
    status character varying(50) NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    company_id bigint,
    branch_id bigint,
    day_name character varying(20),
    holiday_type character varying(20),
    description text,
    location character varying(255) NOT NULL
);


ALTER TABLE public.holidays OWNER TO postgres;

--
-- Name: holidays_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.holidays_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.holidays_id_seq OWNER TO postgres;

--
-- Name: holidays_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.holidays_id_seq OWNED BY public.holidays.id;


--
-- Name: insurance_custom_fields; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.insurance_custom_fields (
    id bigint NOT NULL,
    policy_type_id bigint NOT NULL,
    field_name character varying(100) NOT NULL,
    field_type character varying(30) DEFAULT 'Text'::character varying,
    placeholder character varying(200),
    is_required boolean DEFAULT false,
    sort_order bigint DEFAULT 0,
    options text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.insurance_custom_fields OWNER TO postgres;

--
-- Name: insurance_custom_fields_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.insurance_custom_fields_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.insurance_custom_fields_id_seq OWNER TO postgres;

--
-- Name: insurance_custom_fields_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.insurance_custom_fields_id_seq OWNED BY public.insurance_custom_fields.id;


--
-- Name: insurance_policy_types; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.insurance_policy_types (
    id bigint NOT NULL,
    company_id bigint NOT NULL,
    name character varying(100) NOT NULL,
    code character varying(30),
    type character varying(50) NOT NULL,
    provider character varying(150),
    policy_number character varying(80),
    coverage_amount numeric(15,2) DEFAULT 0,
    description text,
    status character varying(20) DEFAULT 'Draft'::character varying,
    is_default boolean DEFAULT false,
    target_companies jsonb DEFAULT '[]'::jsonb,
    target_branches jsonb DEFAULT '[]'::jsonb,
    target_departments jsonb DEFAULT '[]'::jsonb,
    employment_type character varying(50) DEFAULT 'All'::character varying,
    min_salary numeric(15,2) DEFAULT 0,
    min_experience bigint DEFAULT 0,
    gender_scope character varying(20) DEFAULT 'Any'::character varying,
    age_min bigint DEFAULT 18,
    age_max bigint DEFAULT 65,
    company_contrib_pct numeric(6,2) DEFAULT 80,
    employee_contrib_pct numeric(6,2) DEFAULT 20,
    deduction_frequency character varying(20) DEFAULT 'Monthly'::character varying,
    renewal_frequency character varying(20) DEFAULT '12 Months'::character varying,
    notification_schedule jsonb,
    notification_recipients jsonb,
    predefined_fields jsonb,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.insurance_policy_types OWNER TO postgres;

--
-- Name: insurance_policy_types_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.insurance_policy_types_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.insurance_policy_types_id_seq OWNER TO postgres;

--
-- Name: insurance_policy_types_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.insurance_policy_types_id_seq OWNED BY public.insurance_policy_types.id;


--
-- Name: issued_letters; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.issued_letters (
    id bigint NOT NULL,
    employee_id text,
    template_name text,
    letter_content text,
    issued_by character varying(255) NOT NULL,
    company_id bigint,
    branch_id bigint,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.issued_letters OWNER TO postgres;

--
-- Name: issued_letters_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.issued_letters_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.issued_letters_id_seq OWNER TO postgres;

--
-- Name: issued_letters_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.issued_letters_id_seq OWNED BY public.issued_letters.id;


--
-- Name: leave_applications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.leave_applications (
    id bigint NOT NULL,
    employee_id text NOT NULL,
    leave_type_id bigint NOT NULL,
    from_date timestamp with time zone NOT NULL,
    from_session character varying(20),
    to_date timestamp with time zone NOT NULL,
    to_session character varying(20),
    applying_to text NOT NULL,
    cc text,
    contact text,
    reason text,
    attach_file text,
    status character varying(50) DEFAULT 'Pending'::character varying,
    cancelled_at timestamp with time zone,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    no_of_days numeric(5,2),
    comp_off_days numeric(5,2) DEFAULT 0,
    cancel_reason text,
    applied_by character varying(50),
    leave_category character varying(20),
    approved_at timestamp without time zone,
    approved_by character varying(50)
);


ALTER TABLE public.leave_applications OWNER TO postgres;

--
-- Name: leave_applications_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.leave_applications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.leave_applications_id_seq OWNER TO postgres;

--
-- Name: leave_applications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.leave_applications_id_seq OWNED BY public.leave_applications.id;


--
-- Name: leave_assigns; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.leave_assigns (
    department text,
    designation text,
    gender text,
    leave_type_and_counts jsonb,
    id bigint NOT NULL
);


ALTER TABLE public.leave_assigns OWNER TO postgres;

--
-- Name: leave_assigns_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.leave_assigns_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.leave_assigns_id_seq OWNER TO postgres;

--
-- Name: leave_assigns_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.leave_assigns_id_seq OWNED BY public.leave_assigns.id;


--
-- Name: leave_grants; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.leave_grants (
    id bigint NOT NULL,
    leave_type_id bigint,
    employee_id text,
    start_date timestamp with time zone,
    start_session text,
    end_date timestamp with time zone,
    end_session text,
    granted numeric DEFAULT 0,
    availed numeric DEFAULT 0,
    applied numeric DEFAULT 0,
    leave_deduction numeric DEFAULT 0,
    lapsed numeric DEFAULT 0,
    balance numeric DEFAULT 0,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    year bigint,
    reason text,
    attach_file text,
    expire_date timestamp with time zone,
    days numeric DEFAULT 0,
    transaction_type character varying(50),
    status character varying(20) DEFAULT 'Approved'::character varying
);


ALTER TABLE public.leave_grants OWNER TO postgres;

--
-- Name: leave_grants_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.leave_grants_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.leave_grants_id_seq OWNER TO postgres;

--
-- Name: leave_grants_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.leave_grants_id_seq OWNED BY public.leave_grants.id;


--
-- Name: leaves; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.leaves (
    id bigint NOT NULL,
    leave_type text NOT NULL,
    leave_quota bigint NOT NULL,
    status text,
    remaining bigint,
    company_id integer,
    branch_id integer
);


ALTER TABLE public.leaves OWNER TO postgres;

--
-- Name: leaves_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.leaves_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.leaves_id_seq OWNER TO postgres;

--
-- Name: leaves_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.leaves_id_seq OWNED BY public.leaves.id;


--
-- Name: menus; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.menus (
    id integer NOT NULL,
    menu_name character varying(100) NOT NULL,
    parent_id bigint,
    is_active boolean DEFAULT true,
    sort_order integer DEFAULT 0,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    display_name character varying(100),
    menu_key character varying(100),
    route_path character varying(255),
    icon_key character varying(100),
    menu_type character varying(20) DEFAULT 'sidebar'::character varying NOT NULL,
    employee_section character varying(100),
    employee_icon character varying(100),
    employee_tab_id character varying(100),
    employee_tab_label character varying(150),
    employee_tab_url character varying(255),
    employee_tab_menus character varying(500)
);


ALTER TABLE public.menus OWNER TO postgres;

--
-- Name: menus_bak_20260824; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.menus_bak_20260824 (
    id integer,
    menu_name character varying(100),
    parent_id bigint,
    is_active boolean,
    sort_order integer,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    display_name character varying(100)
);


ALTER TABLE public.menus_bak_20260824 OWNER TO postgres;

--
-- Name: menus_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.menus_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.menus_id_seq OWNER TO postgres;

--
-- Name: menus_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.menus_id_seq OWNED BY public.menus.id;


--
-- Name: monthly_attendance_summaries; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.monthly_attendance_summaries (
    id bigint NOT NULL,
    employee_id text NOT NULL,
    month bigint NOT NULL,
    year bigint NOT NULL,
    total_expected_hrs numeric,
    total_actual_hrs numeric,
    company_id bigint NOT NULL,
    branch_id bigint,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.monthly_attendance_summaries OWNER TO postgres;

--
-- Name: monthly_attendance_summaries_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.monthly_attendance_summaries_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.monthly_attendance_summaries_id_seq OWNER TO postgres;

--
-- Name: monthly_attendance_summaries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.monthly_attendance_summaries_id_seq OWNED BY public.monthly_attendance_summaries.id;


--
-- Name: notification_attendances; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notification_attendances (
    id bigint NOT NULL,
    company_id bigint,
    sub_company_id bigint,
    branch_id bigint,
    employee_id text,
    title character varying(255) NOT NULL,
    message text NOT NULL,
    is_read boolean DEFAULT false,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    title_key character varying(64) DEFAULT ''::character varying NOT NULL,
    message_key character varying(64) DEFAULT ''::character varying NOT NULL
);


ALTER TABLE public.notification_attendances OWNER TO postgres;

--
-- Name: notification_attendances_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.notification_attendances_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.notification_attendances_id_seq OWNER TO postgres;

--
-- Name: notification_attendances_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.notification_attendances_id_seq OWNED BY public.notification_attendances.id;


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notifications (
    id bigint NOT NULL,
    employee_id text NOT NULL,
    title character varying(255) NOT NULL,
    reference_type character varying(50),
    reference_id bigint,
    is_read boolean DEFAULT false,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.notifications OWNER TO postgres;

--
-- Name: notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.notifications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.notifications_id_seq OWNER TO postgres;

--
-- Name: notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.notifications_id_seq OWNED BY public.notifications.id;


--
-- Name: org_chart_audit_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.org_chart_audit_logs (
    id integer NOT NULL,
    company_id bigint,
    actor_user_id bigint,
    action character varying(50),
    employee_ids text,
    manager_id character varying(50),
    details text,
    created_at timestamp with time zone
);


ALTER TABLE public.org_chart_audit_logs OWNER TO postgres;

--
-- Name: org_chart_audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.org_chart_audit_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.org_chart_audit_logs_id_seq OWNER TO postgres;

--
-- Name: org_chart_audit_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.org_chart_audit_logs_id_seq OWNED BY public.org_chart_audit_logs.id;


--
-- Name: org_chart_version_nodes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.org_chart_version_nodes (
    id integer NOT NULL,
    version_id bigint,
    employee_id text,
    reports_to_id text,
    designation_name text,
    department_name text,
    role_category text,
    action_type character varying(20) DEFAULT 'NoChange'::character varying
);


ALTER TABLE public.org_chart_version_nodes OWNER TO postgres;

--
-- Name: org_chart_version_nodes_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.org_chart_version_nodes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.org_chart_version_nodes_id_seq OWNER TO postgres;

--
-- Name: org_chart_version_nodes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.org_chart_version_nodes_id_seq OWNED BY public.org_chart_version_nodes.id;


--
-- Name: org_chart_versions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.org_chart_versions (
    id integer NOT NULL,
    version_number character varying(20),
    effective_date timestamp with time zone,
    review_date timestamp with time zone,
    next_review_date timestamp with time zone,
    status character varying(20) DEFAULT 'Draft'::character varying,
    key_changes text,
    rejection_reason text,
    is_live boolean DEFAULT false,
    company_id bigint,
    branch_id bigint,
    approved_by_id text,
    document_owner_id text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.org_chart_versions OWNER TO postgres;

--
-- Name: org_chart_versions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.org_chart_versions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.org_chart_versions_id_seq OWNER TO postgres;

--
-- Name: org_chart_versions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.org_chart_versions_id_seq OWNED BY public.org_chart_versions.id;


--
-- Name: password_reset_tokens; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.password_reset_tokens (
    id bigint NOT NULL,
    email text,
    token text,
    expires_at timestamp with time zone,
    created_at timestamp with time zone,
    category_id bigint
);


ALTER TABLE public.password_reset_tokens OWNER TO postgres;

--
-- Name: password_reset_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.password_reset_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.password_reset_tokens_id_seq OWNER TO postgres;

--
-- Name: password_reset_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.password_reset_tokens_id_seq OWNED BY public.password_reset_tokens.id;


--
-- Name: password_set_up_tokens; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.password_set_up_tokens (
    id bigint NOT NULL,
    email text NOT NULL,
    token text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    created_at timestamp with time zone,
    company_id bigint,
    branch_id bigint,
    category text,
    category_id text
);


ALTER TABLE public.password_set_up_tokens OWNER TO postgres;

--
-- Name: password_set_up_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.password_set_up_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.password_set_up_tokens_id_seq OWNER TO postgres;

--
-- Name: password_set_up_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.password_set_up_tokens_id_seq OWNED BY public.password_set_up_tokens.id;


--
-- Name: payment_modes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payment_modes (
    employee_no text,
    payment_type text,
    bank_name text,
    bank_branch text,
    account_number text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.payment_modes OWNER TO postgres;

--
-- Name: permission_applies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.permission_applies (
    id bigint NOT NULL,
    company_id bigint,
    branch_id bigint,
    employee_id text,
    permission_type_id bigint,
    from_time time without time zone,
    to_time time without time zone,
    reason text,
    remarks text,
    apply_to_employee_id text,
    add_cc text,
    status character varying(20) DEFAULT 'Pending'::character varying,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    date date,
    cancel_reason text,
    cancelled_at timestamp with time zone,
    applied_by_employee_id text,
    is_on_behalf boolean DEFAULT false,
    approved_at timestamp without time zone,
    approved_by character varying(50)
);


ALTER TABLE public.permission_applies OWNER TO postgres;

--
-- Name: permission_applies_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.permission_applies_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.permission_applies_id_seq OWNER TO postgres;

--
-- Name: permission_applies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.permission_applies_id_seq OWNED BY public.permission_applies.id;


--
-- Name: permission_types; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.permission_types (
    id bigint NOT NULL,
    company_id bigint,
    branch_id bigint,
    name character varying(100) NOT NULL,
    max_count bigint DEFAULT 0,
    max_hours bigint DEFAULT 0,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    status text
);


ALTER TABLE public.permission_types OWNER TO postgres;

--
-- Name: permission_types_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.permission_types_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.permission_types_id_seq OWNER TO postgres;

--
-- Name: permission_types_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.permission_types_id_seq OWNED BY public.permission_types.id;


--
-- Name: policy_acknowledgments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.policy_acknowledgments (
    id bigint NOT NULL,
    policy_id bigint,
    employee_id bigint,
    acknowledged_at timestamp with time zone
);


ALTER TABLE public.policy_acknowledgments OWNER TO postgres;

--
-- Name: policy_acknowledgments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.policy_acknowledgments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.policy_acknowledgments_id_seq OWNER TO postgres;

--
-- Name: policy_acknowledgments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.policy_acknowledgments_id_seq OWNED BY public.policy_acknowledgments.id;


--
-- Name: policy_categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.policy_categories (
    id bigint NOT NULL,
    name character varying(100) NOT NULL,
    description text NOT NULL,
    company_id bigint NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    deleted_at timestamp with time zone
);


ALTER TABLE public.policy_categories OWNER TO postgres;

--
-- Name: policy_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.policy_categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.policy_categories_id_seq OWNER TO postgres;

--
-- Name: policy_categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.policy_categories_id_seq OWNED BY public.policy_categories.id;


--
-- Name: regularization_types; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.regularization_types (
    id bigint NOT NULL,
    company_id bigint,
    branch_id bigint,
    reason character varying(100) NOT NULL,
    max_count bigint DEFAULT 0,
    max_hours bigint DEFAULT 0,
    status text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.regularization_types OWNER TO postgres;

--
-- Name: regularization_types_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.regularization_types_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.regularization_types_id_seq OWNER TO postgres;

--
-- Name: regularization_types_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.regularization_types_id_seq OWNED BY public.regularization_types.id;


--
-- Name: regularizations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.regularizations (
    id bigint NOT NULL,
    employee_id character varying(50) NOT NULL,
    company_id bigint NOT NULL,
    branch_id bigint,
    applying_to character varying(50) NOT NULL,
    cc text,
    shift_id bigint NOT NULL,
    from_time timestamp with time zone,
    to_time timestamp with time zone,
    reason text,
    status character varying(20) DEFAULT 'Pending'::character varying,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    date date
);


ALTER TABLE public.regularizations OWNER TO postgres;

--
-- Name: regularizations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.regularizations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.regularizations_id_seq OWNER TO postgres;

--
-- Name: regularizations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.regularizations_id_seq OWNED BY public.regularizations.id;


--
-- Name: report_histories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.report_histories (
    id bigint NOT NULL,
    report_id bigint NOT NULL,
    user_id bigint NOT NULL,
    report_name character varying(100),
    category character varying(50),
    output_type character varying(20),
    parameters text,
    generated_at timestamp with time zone,
    company_id bigint
);


ALTER TABLE public.report_histories OWNER TO postgres;

--
-- Name: report_histories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.report_histories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.report_histories_id_seq OWNER TO postgres;

--
-- Name: report_histories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.report_histories_id_seq OWNED BY public.report_histories.id;


--
-- Name: report_metadata; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.report_metadata (
    id bigint NOT NULL,
    report_name character varying(100) NOT NULL,
    category character varying(50) NOT NULL,
    description text,
    icon character varying(50)
);


ALTER TABLE public.report_metadata OWNER TO postgres;

--
-- Name: report_metadata_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.report_metadata_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.report_metadata_id_seq OWNER TO postgres;

--
-- Name: report_metadata_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.report_metadata_id_seq OWNED BY public.report_metadata.id;


--
-- Name: report_settings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.report_settings (
    id bigint NOT NULL,
    key character varying(50),
    value character varying(255),
    description character varying(255),
    company_id bigint
);


ALTER TABLE public.report_settings OWNER TO postgres;

--
-- Name: report_settings_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.report_settings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.report_settings_id_seq OWNER TO postgres;

--
-- Name: report_settings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.report_settings_id_seq OWNED BY public.report_settings.id;


--
-- Name: reporting_structures; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.reporting_structures (
    id integer NOT NULL,
    employee_id text,
    reports_to_id text,
    role text,
    total_people bigint
);


ALTER TABLE public.reporting_structures OWNER TO postgres;

--
-- Name: reporting_structures_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.reporting_structures_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.reporting_structures_id_seq OWNER TO postgres;

--
-- Name: reporting_structures_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.reporting_structures_id_seq OWNED BY public.reporting_structures.id;


--
-- Name: resignations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.resignations (
    id bigint NOT NULL,
    company_id bigint,
    sub_company_id bigint,
    branch_id bigint,
    employee_id text,
    employee_name text,
    department text,
    designation text,
    reporting_to text,
    preferred_last_working_date date NOT NULL,
    confirm_last_working_date date,
    reason text NOT NULL,
    resignation_document text,
    manager_remarks text,
    hr_remarks text,
    status character varying(50) DEFAULT 'Pending Manager Approval'::character varying,
    submitted_at timestamp with time zone,
    approved_at timestamp with time zone,
    rejected_at timestamp with time zone,
    rejected_reason text,
    is_withdrawn boolean DEFAULT false,
    withdrawn_at timestamp with time zone,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    notice_period_end_date date
);


ALTER TABLE public.resignations OWNER TO postgres;

--
-- Name: resignations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.resignations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.resignations_id_seq OWNER TO postgres;

--
-- Name: resignations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.resignations_id_seq OWNED BY public.resignations.id;


--
-- Name: role_menu_custom_order; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.role_menu_custom_order (
    id bigint NOT NULL,
    role_id bigint NOT NULL,
    menu_id bigint NOT NULL,
    custom_sort_order integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.role_menu_custom_order OWNER TO postgres;

--
-- Name: role_menu_custom_order_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.role_menu_custom_order_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.role_menu_custom_order_id_seq OWNER TO postgres;

--
-- Name: role_menu_custom_order_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.role_menu_custom_order_id_seq OWNED BY public.role_menu_custom_order.id;


--
-- Name: role_menu_custom_orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.role_menu_custom_orders (
    id bigint NOT NULL,
    role_id bigint NOT NULL,
    menu_id bigint NOT NULL,
    custom_sort_order bigint DEFAULT 0
);


ALTER TABLE public.role_menu_custom_orders OWNER TO postgres;

--
-- Name: role_menu_custom_orders_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.role_menu_custom_orders_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.role_menu_custom_orders_id_seq OWNER TO postgres;

--
-- Name: role_menu_custom_orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.role_menu_custom_orders_id_seq OWNED BY public.role_menu_custom_orders.id;


--
-- Name: role_privileges; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.role_privileges (
    id bigint NOT NULL,
    role_id bigint,
    menu_id bigint,
    can_read boolean,
    can_write boolean,
    can_delete boolean,
    can_import boolean,
    can_export boolean,
    allow_all boolean,
    company_id bigint,
    branch_id bigint,
    vendor_id bigint,
    can_edit boolean
);


ALTER TABLE public.role_privileges OWNER TO postgres;

--
-- Name: role_privileges_bak_20260824; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.role_privileges_bak_20260824 (
    id bigint,
    role_id bigint,
    menu_id bigint,
    can_read boolean,
    can_write boolean,
    can_delete boolean,
    can_import boolean,
    can_export boolean,
    allow_all boolean,
    company_id bigint,
    branch_id bigint,
    vendor_id bigint,
    can_edit boolean
);


ALTER TABLE public.role_privileges_bak_20260824 OWNER TO postgres;

--
-- Name: role_privileges_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.role_privileges_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.role_privileges_id_seq OWNER TO postgres;

--
-- Name: role_privileges_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.role_privileges_id_seq OWNED BY public.role_privileges.id;


--
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    id bigint NOT NULL,
    role_name character varying(100) NOT NULL,
    system_key character varying(100) NOT NULL,
    status character varying(20) NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    is_admin boolean DEFAULT false NOT NULL,
    menu_view character varying(20) DEFAULT 'admin'::character varying
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.roles_id_seq OWNER TO postgres;

--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: salary_components; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.salary_components (
    id bigint NOT NULL,
    company_id bigint NOT NULL,
    code character varying(20) NOT NULL,
    name character varying(50) NOT NULL,
    "group" character varying(50),
    calculation_strategy character varying(50),
    strategy_value character varying(150),
    is_taxable boolean DEFAULT true,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    is_system boolean DEFAULT false
);


ALTER TABLE public.salary_components OWNER TO postgres;

--
-- Name: salary_components_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.salary_components_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.salary_components_id_seq OWNER TO postgres;

--
-- Name: salary_components_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.salary_components_id_seq OWNED BY public.salary_components.id;


--
-- Name: salary_revisions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.salary_revisions (
    id bigint NOT NULL,
    employee_id bigint NOT NULL,
    company_id bigint NOT NULL,
    revision_type character varying(30) NOT NULL,
    previous_ctc numeric(15,2) DEFAULT NULL::numeric,
    new_ctc numeric(15,2) NOT NULL,
    hike_type character varying(15) DEFAULT NULL::character varying,
    hike_value numeric(10,2) DEFAULT NULL::numeric,
    effective_date date NOT NULL,
    reason text,
    status character varying(20) DEFAULT 'draft'::character varying NOT NULL,
    created_at timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp(3) with time zone DEFAULT CURRENT_TIMESTAMP,
    structure_id bigint,
    template_id bigint,
    approved_by bigint,
    approved_at timestamp with time zone,
    remarks text
);


ALTER TABLE public.salary_revisions OWNER TO postgres;

--
-- Name: salary_revisions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.salary_revisions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.salary_revisions_id_seq OWNER TO postgres;

--
-- Name: salary_revisions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.salary_revisions_id_seq OWNED BY public.salary_revisions.id;


--
-- Name: salary_structure_components; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.salary_structure_components (
    id bigint NOT NULL,
    structure_id bigint NOT NULL,
    component_id bigint NOT NULL,
    percentage numeric(6,2),
    flat_amount numeric(15,2),
    has_override boolean DEFAULT false,
    calculation_strategy character varying(50)
);


ALTER TABLE public.salary_structure_components OWNER TO postgres;

--
-- Name: salary_structure_components_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.salary_structure_components_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.salary_structure_components_id_seq OWNER TO postgres;

--
-- Name: salary_structure_components_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.salary_structure_components_id_seq OWNED BY public.salary_structure_components.id;


--
-- Name: salary_structures; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.salary_structures (
    id bigint NOT NULL,
    company_id bigint NOT NULL,
    name character varying(50) NOT NULL,
    code character varying(20),
    description text,
    effective_date date,
    is_active boolean DEFAULT true,
    is_default boolean DEFAULT false,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.salary_structures OWNER TO postgres;

--
-- Name: salary_structures_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.salary_structures_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.salary_structures_id_seq OWNER TO postgres;

--
-- Name: salary_structures_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.salary_structures_id_seq OWNED BY public.salary_structures.id;


--
-- Name: save_templates; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.save_templates (
    id bigint NOT NULL,
    company_id bigint,
    branch_id bigint,
    template_name text,
    template_type text,
    template_content text,
    status boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.save_templates OWNER TO postgres;

--
-- Name: save_templates_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.save_templates_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.save_templates_id_seq OWNER TO postgres;

--
-- Name: save_templates_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.save_templates_id_seq OWNED BY public.save_templates.id;


--
-- Name: sessions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sessions (
    id bigint NOT NULL,
    token text,
    user_id bigint,
    vendor_user_id bigint,
    branch_login_id bigint,
    category_id bigint NOT NULL,
    created_at timestamp with time zone,
    expires_at timestamp with time zone,
    is_verified boolean DEFAULT false,
    employee_login_id bigint,
    active_company_id bigint
);


ALTER TABLE public.sessions OWNER TO postgres;

--
-- Name: sessions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.sessions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.sessions_id_seq OWNER TO postgres;

--
-- Name: sessions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.sessions_id_seq OWNED BY public.sessions.id;


--
-- Name: signatures; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.signatures (
    id bigint NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    deleted_at timestamp with time zone,
    employee_id text,
    first_name text,
    last_name text,
    designation text,
    signature text
);


ALTER TABLE public.signatures OWNER TO postgres;

--
-- Name: signatures_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.signatures_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.signatures_id_seq OWNER TO postgres;

--
-- Name: signatures_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.signatures_id_seq OWNED BY public.signatures.id;


--
-- Name: statutory_infos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.statutory_infos (
    employee_no text,
    pan_number text,
    pf_number text,
    uan_number text,
    esi_number text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.statutory_infos OWNER TO postgres;

--
-- Name: user_crenditals; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_crenditals (
    id bigint NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    email text NOT NULL,
    phone_number text NOT NULL,
    status text DEFAULT 'pending'::text,
    company_id bigint,
    password text,
    login_url text NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    login_id text,
    category_id bigint,
    role_id bigint
);


ALTER TABLE public.user_crenditals OWNER TO postgres;

--
-- Name: user_crenditals_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.user_crenditals_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.user_crenditals_id_seq OWNER TO postgres;

--
-- Name: user_crenditals_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.user_crenditals_id_seq OWNED BY public.user_crenditals.id;


--
-- Name: user_favourite_menus; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_favourite_menus (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    menu_id bigint NOT NULL,
    starred boolean DEFAULT true,
    created_at timestamp with time zone
);


ALTER TABLE public.user_favourite_menus OWNER TO postgres;

--
-- Name: user_favourite_menus_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.user_favourite_menus_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.user_favourite_menus_id_seq OWNER TO postgres;

--
-- Name: user_favourite_menus_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.user_favourite_menus_id_seq OWNED BY public.user_favourite_menus.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    email text,
    employee_id text,
    password text NOT NULL,
    status text DEFAULT 'pending'::text,
    role_id bigint,
    category_id bigint NOT NULL,
    company_id bigint NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    branch_id bigint,
    change_password boolean DEFAULT true,
    language character varying(5)
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.users_id_seq OWNER TO postgres;

--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: vendor_users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vendor_users (
    id bigint NOT NULL,
    email text NOT NULL,
    password text NOT NULL,
    role_id bigint NOT NULL,
    category_id bigint NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.vendor_users OWNER TO postgres;

--
-- Name: vendor_users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.vendor_users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.vendor_users_id_seq OWNER TO postgres;

--
-- Name: vendor_users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.vendor_users_id_seq OWNED BY public.vendor_users.id;


--
-- Name: web_login_access_activities; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_login_access_activities (
    id bigint NOT NULL,
    web_login_access_id bigint NOT NULL,
    employee_id character varying(50) NOT NULL,
    action character varying(30) NOT NULL,
    details text,
    actor_id bigint,
    actor_type character varying(20),
    actor_name character varying(120),
    created_at timestamp with time zone
);


ALTER TABLE public.web_login_access_activities OWNER TO postgres;

--
-- Name: web_login_access_activities_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.web_login_access_activities_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.web_login_access_activities_id_seq OWNER TO postgres;

--
-- Name: web_login_access_activities_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.web_login_access_activities_id_seq OWNED BY public.web_login_access_activities.id;


--
-- Name: web_login_accesses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.web_login_accesses (
    id bigint NOT NULL,
    employee_id text NOT NULL,
    status public.status_enum DEFAULT 'rejected'::public.status_enum,
    effective_from timestamp with time zone NOT NULL,
    effective_to timestamp with time zone,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    deleted_at timestamp with time zone,
    working_type public.working_type_enum DEFAULT 'WORK_FROM_HOME'::public.working_type_enum,
    reason text
);


ALTER TABLE public.web_login_accesses OWNER TO postgres;

--
-- Name: web_login_accesses_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.web_login_accesses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.web_login_accesses_id_seq OWNER TO postgres;

--
-- Name: web_login_accesses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.web_login_accesses_id_seq OWNED BY public.web_login_accesses.id;


--
-- Name: ask_hr_activities id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ask_hr_activities ALTER COLUMN id SET DEFAULT nextval('public.ask_hr_activities_id_seq'::regclass);


--
-- Name: ask_hr_admin_configs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ask_hr_admin_configs ALTER COLUMN id SET DEFAULT nextval('public.ask_hr_admin_configs_id_seq'::regclass);


--
-- Name: ask_hr_email_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ask_hr_email_logs ALTER COLUMN id SET DEFAULT nextval('public.ask_hr_email_logs_id_seq'::regclass);


--
-- Name: ask_hrs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ask_hrs ALTER COLUMN id SET DEFAULT nextval('public.ask_hrs_id_seq'::regclass);


--
-- Name: attendance_cycles id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_cycles ALTER COLUMN id SET DEFAULT nextval('public.attendance_cycles_id_seq'::regclass);


--
-- Name: attendance_device_employee_mapping id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_device_employee_mapping ALTER COLUMN id SET DEFAULT nextval('public.attendance_device_employee_mapping_id_seq'::regclass);


--
-- Name: attendance_devices id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_devices ALTER COLUMN id SET DEFAULT nextval('public.attendance_devices_id_seq'::regclass);


--
-- Name: attendance_events id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_events ALTER COLUMN id SET DEFAULT nextval('public.attendance_events_id_seq'::regclass);


--
-- Name: attendance_finalization_deductions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_finalization_deductions ALTER COLUMN id SET DEFAULT nextval('public.attendance_finalization_deductions_id_seq'::regclass);


--
-- Name: attendance_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_logs ALTER COLUMN id SET DEFAULT nextval('public.attendance_logs_id_seq'::regclass);


--
-- Name: attendance_punches id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_punches ALTER COLUMN id SET DEFAULT nextval('public.attendance_punches_id_seq'::regclass);


--
-- Name: attendance_sync_audit_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_sync_audit_logs ALTER COLUMN id SET DEFAULT nextval('public.attendance_sync_audit_logs_id_seq'::regclass);


--
-- Name: attendances id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendances ALTER COLUMN id SET DEFAULT nextval('public.attendances_id_seq'::regclass);


--
-- Name: basic_rehire_infos id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.basic_rehire_infos ALTER COLUMN id SET DEFAULT nextval('public.basic_rehire_infos_id_seq'::regclass);


--
-- Name: branch_logins id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.branch_logins ALTER COLUMN id SET DEFAULT nextval('public.branch_logins_id_seq'::regclass);


--
-- Name: branches id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.branches ALTER COLUMN id SET DEFAULT nextval('public.branches_id_seq'::regclass);


--
-- Name: bulk_import_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.bulk_import_logs ALTER COLUMN id SET DEFAULT nextval('public.bulk_import_logs_id_seq'::regclass);


--
-- Name: categories id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories ALTER COLUMN id SET DEFAULT nextval('public.categories_id_seq'::regclass);


--
-- Name: companies id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.companies ALTER COLUMN id SET DEFAULT nextval('public.companies_id_seq'::regclass);


--
-- Name: company_infos id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.company_infos ALTER COLUMN id SET DEFAULT nextval('public.company_infos_id_seq'::regclass);


--
-- Name: company_policies id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.company_policies ALTER COLUMN id SET DEFAULT nextval('public.company_policies_id_seq'::regclass);


--
-- Name: ctc_templates id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ctc_templates ALTER COLUMN id SET DEFAULT nextval('public.ctc_templates_id_seq'::regclass);


--
-- Name: daily_quotes id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.daily_quotes ALTER COLUMN id SET DEFAULT nextval('public.daily_quotes_id_seq'::regclass);


--
-- Name: departments id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.departments ALTER COLUMN id SET DEFAULT nextval('public.departments_id_seq'::regclass);


--
-- Name: designations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.designations ALTER COLUMN id SET DEFAULT nextval('public.designations_id_seq'::regclass);


--
-- Name: email_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.email_logs ALTER COLUMN id SET DEFAULT nextval('public.email_logs_id_seq'::regclass);


--
-- Name: email_otps id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.email_otps ALTER COLUMN id SET DEFAULT nextval('public.email_otps_id_seq'::regclass);


--
-- Name: employee_addresses id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_addresses ALTER COLUMN id SET DEFAULT nextval('public.employee_addresses_id_seq'::regclass);


--
-- Name: employee_code_history id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_code_history ALTER COLUMN id SET DEFAULT nextval('public.employee_code_history_id_seq'::regclass);


--
-- Name: employee_document_activities id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_document_activities ALTER COLUMN id SET DEFAULT nextval('public.employee_document_activities_id_seq'::regclass);


--
-- Name: employee_document_categories id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_document_categories ALTER COLUMN id SET DEFAULT nextval('public.employee_document_categories_id_seq'::regclass);


--
-- Name: employee_document_files id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_document_files ALTER COLUMN id SET DEFAULT nextval('public.employee_document_files_id_seq'::regclass);


--
-- Name: employee_document_types id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_document_types ALTER COLUMN id SET DEFAULT nextval('public.employee_document_types_id_seq'::regclass);


--
-- Name: employee_documents id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_documents ALTER COLUMN id SET DEFAULT nextval('public.employee_documents_id_seq'::regclass);


--
-- Name: employee_educations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_educations ALTER COLUMN id SET DEFAULT nextval('public.employee_educations_id_seq'::regclass);


--
-- Name: employee_family_members id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_family_members ALTER COLUMN id SET DEFAULT nextval('public.employee_family_members_id_seq'::regclass);


--
-- Name: employee_insurance_enrollments id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_insurance_enrollments ALTER COLUMN id SET DEFAULT nextval('public.employee_insurance_enrollments_id_seq'::regclass);


--
-- Name: employee_monthly_summaries id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_monthly_summaries ALTER COLUMN id SET DEFAULT nextval('public.employee_monthly_summaries_id_seq'::regclass);


--
-- Name: employee_number_series id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_number_series ALTER COLUMN id SET DEFAULT nextval('public.employee_number_series_id_seq'::regclass);


--
-- Name: employee_off_boardings id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_off_boardings ALTER COLUMN id SET DEFAULT nextval('public.employee_off_boardings_id_seq'::regclass);


--
-- Name: employee_permissions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_permissions ALTER COLUMN id SET DEFAULT nextval('public.employee_permissions_id_seq'::regclass);


--
-- Name: employee_personal_details id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_personal_details ALTER COLUMN id SET DEFAULT nextval('public.employee_personal_details_id_seq'::regclass);


--
-- Name: employee_profiles id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_profiles ALTER COLUMN id SET DEFAULT nextval('public.employee_profiles_id_seq'::regclass);


--
-- Name: employee_salaries id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_salaries ALTER COLUMN id SET DEFAULT nextval('public.employee_salaries_id_seq'::regclass);


--
-- Name: employee_separations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_separations ALTER COLUMN id SET DEFAULT nextval('public.employee_separations_id_seq'::regclass);


--
-- Name: employee_shifts id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_shifts ALTER COLUMN id SET DEFAULT nextval('public.employee_shifts_id_seq'::regclass);


--
-- Name: employee_statutory_and_bank_details id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_statutory_and_bank_details ALTER COLUMN id SET DEFAULT nextval('public.employee_statutory_and_bank_details_id_seq'::regclass);


--
-- Name: employee_web_login_requests id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_web_login_requests ALTER COLUMN id SET DEFAULT nextval('public.employee_web_login_requests_id_seq'::regclass);


--
-- Name: employment_details id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employment_details ALTER COLUMN id SET DEFAULT nextval('public.employment_details_id_seq'::regclass);


--
-- Name: favorite_reports id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.favorite_reports ALTER COLUMN id SET DEFAULT nextval('public.favorite_reports_id_seq'::regclass);


--
-- Name: favourite_menus id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.favourite_menus ALTER COLUMN id SET DEFAULT nextval('public.favourite_menus_id_seq'::regclass);


--
-- Name: global_currencies id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.global_currencies ALTER COLUMN id SET DEFAULT nextval('public.global_currencies_id_seq'::regclass);


--
-- Name: global_locales id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.global_locales ALTER COLUMN id SET DEFAULT nextval('public.global_locales_id_seq'::regclass);


--
-- Name: holidays id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.holidays ALTER COLUMN id SET DEFAULT nextval('public.holidays_id_seq'::regclass);


--
-- Name: insurance_custom_fields id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.insurance_custom_fields ALTER COLUMN id SET DEFAULT nextval('public.insurance_custom_fields_id_seq'::regclass);


--
-- Name: insurance_policy_types id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.insurance_policy_types ALTER COLUMN id SET DEFAULT nextval('public.insurance_policy_types_id_seq'::regclass);


--
-- Name: issued_letters id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issued_letters ALTER COLUMN id SET DEFAULT nextval('public.issued_letters_id_seq'::regclass);


--
-- Name: leave_applications id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.leave_applications ALTER COLUMN id SET DEFAULT nextval('public.leave_applications_id_seq'::regclass);


--
-- Name: leave_assigns id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.leave_assigns ALTER COLUMN id SET DEFAULT nextval('public.leave_assigns_id_seq'::regclass);


--
-- Name: leave_grants id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.leave_grants ALTER COLUMN id SET DEFAULT nextval('public.leave_grants_id_seq'::regclass);


--
-- Name: leaves id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.leaves ALTER COLUMN id SET DEFAULT nextval('public.leaves_id_seq'::regclass);


--
-- Name: menus id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.menus ALTER COLUMN id SET DEFAULT nextval('public.menus_id_seq'::regclass);


--
-- Name: monthly_attendance_summaries id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.monthly_attendance_summaries ALTER COLUMN id SET DEFAULT nextval('public.monthly_attendance_summaries_id_seq'::regclass);


--
-- Name: notification_attendances id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification_attendances ALTER COLUMN id SET DEFAULT nextval('public.notification_attendances_id_seq'::regclass);


--
-- Name: notifications id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications ALTER COLUMN id SET DEFAULT nextval('public.notifications_id_seq'::regclass);


--
-- Name: org_chart_audit_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.org_chart_audit_logs ALTER COLUMN id SET DEFAULT nextval('public.org_chart_audit_logs_id_seq'::regclass);


--
-- Name: org_chart_version_nodes id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.org_chart_version_nodes ALTER COLUMN id SET DEFAULT nextval('public.org_chart_version_nodes_id_seq'::regclass);


--
-- Name: org_chart_versions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.org_chart_versions ALTER COLUMN id SET DEFAULT nextval('public.org_chart_versions_id_seq'::regclass);


--
-- Name: password_reset_tokens id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_reset_tokens ALTER COLUMN id SET DEFAULT nextval('public.password_reset_tokens_id_seq'::regclass);


--
-- Name: password_set_up_tokens id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_set_up_tokens ALTER COLUMN id SET DEFAULT nextval('public.password_set_up_tokens_id_seq'::regclass);


--
-- Name: permission_applies id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permission_applies ALTER COLUMN id SET DEFAULT nextval('public.permission_applies_id_seq'::regclass);


--
-- Name: permission_types id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permission_types ALTER COLUMN id SET DEFAULT nextval('public.permission_types_id_seq'::regclass);


--
-- Name: policy_acknowledgments id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.policy_acknowledgments ALTER COLUMN id SET DEFAULT nextval('public.policy_acknowledgments_id_seq'::regclass);


--
-- Name: policy_categories id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.policy_categories ALTER COLUMN id SET DEFAULT nextval('public.policy_categories_id_seq'::regclass);


--
-- Name: regularization_types id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.regularization_types ALTER COLUMN id SET DEFAULT nextval('public.regularization_types_id_seq'::regclass);


--
-- Name: regularizations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.regularizations ALTER COLUMN id SET DEFAULT nextval('public.regularizations_id_seq'::regclass);


--
-- Name: report_histories id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.report_histories ALTER COLUMN id SET DEFAULT nextval('public.report_histories_id_seq'::regclass);


--
-- Name: report_metadata id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.report_metadata ALTER COLUMN id SET DEFAULT nextval('public.report_metadata_id_seq'::regclass);


--
-- Name: report_settings id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.report_settings ALTER COLUMN id SET DEFAULT nextval('public.report_settings_id_seq'::regclass);


--
-- Name: reporting_structures id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reporting_structures ALTER COLUMN id SET DEFAULT nextval('public.reporting_structures_id_seq'::regclass);


--
-- Name: resignations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resignations ALTER COLUMN id SET DEFAULT nextval('public.resignations_id_seq'::regclass);


--
-- Name: role_menu_custom_order id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_menu_custom_order ALTER COLUMN id SET DEFAULT nextval('public.role_menu_custom_order_id_seq'::regclass);


--
-- Name: role_menu_custom_orders id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_menu_custom_orders ALTER COLUMN id SET DEFAULT nextval('public.role_menu_custom_orders_id_seq'::regclass);


--
-- Name: role_privileges id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_privileges ALTER COLUMN id SET DEFAULT nextval('public.role_privileges_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: salary_components id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.salary_components ALTER COLUMN id SET DEFAULT nextval('public.salary_components_id_seq'::regclass);


--
-- Name: salary_revisions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.salary_revisions ALTER COLUMN id SET DEFAULT nextval('public.salary_revisions_id_seq'::regclass);


--
-- Name: salary_structure_components id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.salary_structure_components ALTER COLUMN id SET DEFAULT nextval('public.salary_structure_components_id_seq'::regclass);


--
-- Name: salary_structures id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.salary_structures ALTER COLUMN id SET DEFAULT nextval('public.salary_structures_id_seq'::regclass);


--
-- Name: save_templates id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.save_templates ALTER COLUMN id SET DEFAULT nextval('public.save_templates_id_seq'::regclass);


--
-- Name: sessions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sessions ALTER COLUMN id SET DEFAULT nextval('public.sessions_id_seq'::regclass);


--
-- Name: signatures id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.signatures ALTER COLUMN id SET DEFAULT nextval('public.signatures_id_seq'::regclass);


--
-- Name: user_crenditals id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_crenditals ALTER COLUMN id SET DEFAULT nextval('public.user_crenditals_id_seq'::regclass);


--
-- Name: user_favourite_menus id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_favourite_menus ALTER COLUMN id SET DEFAULT nextval('public.user_favourite_menus_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: vendor_users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vendor_users ALTER COLUMN id SET DEFAULT nextval('public.vendor_users_id_seq'::regclass);


--
-- Name: web_login_access_activities id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.web_login_access_activities ALTER COLUMN id SET DEFAULT nextval('public.web_login_access_activities_id_seq'::regclass);


--
-- Name: web_login_accesses id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.web_login_accesses ALTER COLUMN id SET DEFAULT nextval('public.web_login_accesses_id_seq'::regclass);


--
-- Name: ask_hr_activities ask_hr_activities_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ask_hr_activities
    ADD CONSTRAINT ask_hr_activities_pkey PRIMARY KEY (id);


--
-- Name: ask_hr_admin_configs ask_hr_admin_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ask_hr_admin_configs
    ADD CONSTRAINT ask_hr_admin_configs_pkey PRIMARY KEY (id);


--
-- Name: ask_hr_email_logs ask_hr_email_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ask_hr_email_logs
    ADD CONSTRAINT ask_hr_email_logs_pkey PRIMARY KEY (id);


--
-- Name: ask_hrs ask_hrs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ask_hrs
    ADD CONSTRAINT ask_hrs_pkey PRIMARY KEY (id);


--
-- Name: attendance_cycles attendance_cycles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_cycles
    ADD CONSTRAINT attendance_cycles_pkey PRIMARY KEY (id);


--
-- Name: attendance_device_employee_mapping attendance_device_employee_mapping_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_device_employee_mapping
    ADD CONSTRAINT attendance_device_employee_mapping_pkey PRIMARY KEY (id);


--
-- Name: attendance_devices attendance_devices_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_devices
    ADD CONSTRAINT attendance_devices_pkey PRIMARY KEY (id);


--
-- Name: attendance_events attendance_events_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_events
    ADD CONSTRAINT attendance_events_pkey PRIMARY KEY (id);


--
-- Name: attendance_finalization_deductions attendance_finalization_deductions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_finalization_deductions
    ADD CONSTRAINT attendance_finalization_deductions_pkey PRIMARY KEY (id);


--
-- Name: attendance_logs attendance_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT attendance_logs_pkey PRIMARY KEY (id);


--
-- Name: attendance_punches attendance_punches_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_punches
    ADD CONSTRAINT attendance_punches_pkey PRIMARY KEY (id);


--
-- Name: attendance_sync_audit_logs attendance_sync_audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_sync_audit_logs
    ADD CONSTRAINT attendance_sync_audit_logs_pkey PRIMARY KEY (id);


--
-- Name: attendances attendances_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendances
    ADD CONSTRAINT attendances_pkey PRIMARY KEY (id);


--
-- Name: basic_rehire_infos basic_rehire_infos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.basic_rehire_infos
    ADD CONSTRAINT basic_rehire_infos_pkey PRIMARY KEY (id);


--
-- Name: branch_logins branch_logins_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.branch_logins
    ADD CONSTRAINT branch_logins_pkey PRIMARY KEY (id);


--
-- Name: branches branches_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.branches
    ADD CONSTRAINT branches_pkey PRIMARY KEY (id);


--
-- Name: bulk_import_logs bulk_import_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.bulk_import_logs
    ADD CONSTRAINT bulk_import_logs_pkey PRIMARY KEY (id);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: companies companies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_pkey PRIMARY KEY (id);


--
-- Name: company_infos company_infos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.company_infos
    ADD CONSTRAINT company_infos_pkey PRIMARY KEY (id);


--
-- Name: company_policies company_policies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.company_policies
    ADD CONSTRAINT company_policies_pkey PRIMARY KEY (id);


--
-- Name: countries countries_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.countries
    ADD CONSTRAINT countries_code_key UNIQUE (code);


--
-- Name: countries countries_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.countries
    ADD CONSTRAINT countries_pkey PRIMARY KEY (id);


--
-- Name: ctc_templates ctc_templates_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ctc_templates
    ADD CONSTRAINT ctc_templates_pkey PRIMARY KEY (id);


--
-- Name: daily_quotes daily_quotes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.daily_quotes
    ADD CONSTRAINT daily_quotes_pkey PRIMARY KEY (id);


--
-- Name: departments departments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_pkey PRIMARY KEY (id);


--
-- Name: designations designations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.designations
    ADD CONSTRAINT designations_pkey PRIMARY KEY (id);


--
-- Name: email_logs email_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.email_logs
    ADD CONSTRAINT email_logs_pkey PRIMARY KEY (id);


--
-- Name: email_otps email_otps_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.email_otps
    ADD CONSTRAINT email_otps_pkey PRIMARY KEY (id);


--
-- Name: employee_addresses employee_addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_addresses
    ADD CONSTRAINT employee_addresses_pkey PRIMARY KEY (id);


--
-- Name: employee_code_history employee_code_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_code_history
    ADD CONSTRAINT employee_code_history_pkey PRIMARY KEY (id);


--
-- Name: employee_document_activities employee_document_activities_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_document_activities
    ADD CONSTRAINT employee_document_activities_pkey PRIMARY KEY (id);


--
-- Name: employee_document_categories employee_document_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_document_categories
    ADD CONSTRAINT employee_document_categories_pkey PRIMARY KEY (id);


--
-- Name: employee_document_files employee_document_files_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_document_files
    ADD CONSTRAINT employee_document_files_pkey PRIMARY KEY (id);


--
-- Name: employee_document_types employee_document_types_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_document_types
    ADD CONSTRAINT employee_document_types_pkey PRIMARY KEY (id);


--
-- Name: employee_documents employee_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_documents
    ADD CONSTRAINT employee_documents_pkey PRIMARY KEY (id);


--
-- Name: employee_educations employee_educations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_educations
    ADD CONSTRAINT employee_educations_pkey PRIMARY KEY (id);


--
-- Name: employee_family_members employee_family_members_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_family_members
    ADD CONSTRAINT employee_family_members_pkey PRIMARY KEY (id);


--
-- Name: employee_insurance_enrollments employee_insurance_enrollments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_insurance_enrollments
    ADD CONSTRAINT employee_insurance_enrollments_pkey PRIMARY KEY (id);


--
-- Name: employee_monthly_summaries employee_monthly_summaries_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_monthly_summaries
    ADD CONSTRAINT employee_monthly_summaries_pkey PRIMARY KEY (id);


--
-- Name: employee_number_series employee_number_series_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_number_series
    ADD CONSTRAINT employee_number_series_pkey PRIMARY KEY (id);


--
-- Name: employee_number_series employee_number_series_prefix_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_number_series
    ADD CONSTRAINT employee_number_series_prefix_key UNIQUE (prefix);


--
-- Name: employee_off_boardings employee_off_boardings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_off_boardings
    ADD CONSTRAINT employee_off_boardings_pkey PRIMARY KEY (id);


--
-- Name: employee_permissions employee_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_permissions
    ADD CONSTRAINT employee_permissions_pkey PRIMARY KEY (id);


--
-- Name: employee_personal_details employee_personal_details_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_personal_details
    ADD CONSTRAINT employee_personal_details_pkey PRIMARY KEY (id);


--
-- Name: employee_profiles employee_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_profiles
    ADD CONSTRAINT employee_profiles_pkey PRIMARY KEY (id);


--
-- Name: employee_salaries employee_salaries_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_salaries
    ADD CONSTRAINT employee_salaries_pkey PRIMARY KEY (id);


--
-- Name: employee_separations employee_separations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_separations
    ADD CONSTRAINT employee_separations_pkey PRIMARY KEY (id);


--
-- Name: employee_shifts employee_shifts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_shifts
    ADD CONSTRAINT employee_shifts_pkey PRIMARY KEY (id);


--
-- Name: employee_statutory_and_bank_details employee_statutory_and_bank_details_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_statutory_and_bank_details
    ADD CONSTRAINT employee_statutory_and_bank_details_pkey PRIMARY KEY (id);


--
-- Name: employee_web_login_requests employee_web_login_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_web_login_requests
    ADD CONSTRAINT employee_web_login_requests_pkey PRIMARY KEY (id);


--
-- Name: employment_details employment_details_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employment_details
    ADD CONSTRAINT employment_details_pkey PRIMARY KEY (id);


--
-- Name: favorite_reports favorite_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.favorite_reports
    ADD CONSTRAINT favorite_reports_pkey PRIMARY KEY (id);


--
-- Name: favourite_menus favourite_menus_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.favourite_menus
    ADD CONSTRAINT favourite_menus_pkey PRIMARY KEY (id);


--
-- Name: global_currencies global_currencies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.global_currencies
    ADD CONSTRAINT global_currencies_pkey PRIMARY KEY (id);


--
-- Name: global_locales global_locales_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.global_locales
    ADD CONSTRAINT global_locales_pkey PRIMARY KEY (id);


--
-- Name: holidays holidays_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.holidays
    ADD CONSTRAINT holidays_pkey PRIMARY KEY (id);


--
-- Name: report_settings idx_report_settings_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.report_settings
    ADD CONSTRAINT idx_report_settings_key UNIQUE (key, company_id);


--
-- Name: insurance_custom_fields insurance_custom_fields_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.insurance_custom_fields
    ADD CONSTRAINT insurance_custom_fields_pkey PRIMARY KEY (id);


--
-- Name: insurance_policy_types insurance_policy_types_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.insurance_policy_types
    ADD CONSTRAINT insurance_policy_types_pkey PRIMARY KEY (id);


--
-- Name: issued_letters issued_letters_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issued_letters
    ADD CONSTRAINT issued_letters_pkey PRIMARY KEY (id);


--
-- Name: leave_applications leave_applications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.leave_applications
    ADD CONSTRAINT leave_applications_pkey PRIMARY KEY (id);


--
-- Name: leave_grants leave_grants_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.leave_grants
    ADD CONSTRAINT leave_grants_pkey PRIMARY KEY (id);


--
-- Name: leaves leaves_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.leaves
    ADD CONSTRAINT leaves_pkey PRIMARY KEY (id);


--
-- Name: menus menus_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.menus
    ADD CONSTRAINT menus_pkey PRIMARY KEY (id);


--
-- Name: monthly_attendance_summaries monthly_attendance_summaries_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.monthly_attendance_summaries
    ADD CONSTRAINT monthly_attendance_summaries_pkey PRIMARY KEY (id);


--
-- Name: notification_attendances notification_attendances_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification_attendances
    ADD CONSTRAINT notification_attendances_pkey PRIMARY KEY (id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: org_chart_audit_logs org_chart_audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.org_chart_audit_logs
    ADD CONSTRAINT org_chart_audit_logs_pkey PRIMARY KEY (id);


--
-- Name: org_chart_version_nodes org_chart_version_nodes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.org_chart_version_nodes
    ADD CONSTRAINT org_chart_version_nodes_pkey PRIMARY KEY (id);


--
-- Name: org_chart_versions org_chart_versions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.org_chart_versions
    ADD CONSTRAINT org_chart_versions_pkey PRIMARY KEY (id);


--
-- Name: password_reset_tokens password_reset_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (id);


--
-- Name: password_set_up_tokens password_set_up_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_set_up_tokens
    ADD CONSTRAINT password_set_up_tokens_pkey PRIMARY KEY (id);


--
-- Name: permission_applies permission_applies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permission_applies
    ADD CONSTRAINT permission_applies_pkey PRIMARY KEY (id);


--
-- Name: permission_types permission_types_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permission_types
    ADD CONSTRAINT permission_types_pkey PRIMARY KEY (id);


--
-- Name: policy_acknowledgments policy_acknowledgments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.policy_acknowledgments
    ADD CONSTRAINT policy_acknowledgments_pkey PRIMARY KEY (id);


--
-- Name: policy_categories policy_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.policy_categories
    ADD CONSTRAINT policy_categories_pkey PRIMARY KEY (id);


--
-- Name: regularization_types regularization_types_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.regularization_types
    ADD CONSTRAINT regularization_types_pkey PRIMARY KEY (id);


--
-- Name: regularizations regularizations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.regularizations
    ADD CONSTRAINT regularizations_pkey PRIMARY KEY (id);


--
-- Name: report_histories report_histories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.report_histories
    ADD CONSTRAINT report_histories_pkey PRIMARY KEY (id);


--
-- Name: report_metadata report_metadata_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.report_metadata
    ADD CONSTRAINT report_metadata_pkey PRIMARY KEY (id);


--
-- Name: report_settings report_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.report_settings
    ADD CONSTRAINT report_settings_pkey PRIMARY KEY (id);


--
-- Name: reporting_structures reporting_structures_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reporting_structures
    ADD CONSTRAINT reporting_structures_pkey PRIMARY KEY (id);


--
-- Name: resignations resignations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resignations
    ADD CONSTRAINT resignations_pkey PRIMARY KEY (id);


--
-- Name: role_menu_custom_order role_menu_custom_order_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_menu_custom_order
    ADD CONSTRAINT role_menu_custom_order_pkey PRIMARY KEY (id);


--
-- Name: role_menu_custom_order role_menu_custom_order_role_id_menu_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_menu_custom_order
    ADD CONSTRAINT role_menu_custom_order_role_id_menu_id_key UNIQUE (role_id, menu_id);


--
-- Name: role_menu_custom_orders role_menu_custom_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_menu_custom_orders
    ADD CONSTRAINT role_menu_custom_orders_pkey PRIMARY KEY (id);


--
-- Name: role_privileges role_privileges_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_privileges
    ADD CONSTRAINT role_privileges_pkey PRIMARY KEY (id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: salary_components salary_components_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.salary_components
    ADD CONSTRAINT salary_components_pkey PRIMARY KEY (id);


--
-- Name: salary_revisions salary_revisions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.salary_revisions
    ADD CONSTRAINT salary_revisions_pkey PRIMARY KEY (id);


--
-- Name: salary_structure_components salary_structure_components_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.salary_structure_components
    ADD CONSTRAINT salary_structure_components_pkey PRIMARY KEY (id);


--
-- Name: salary_structures salary_structures_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.salary_structures
    ADD CONSTRAINT salary_structures_pkey PRIMARY KEY (id);


--
-- Name: save_templates save_templates_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.save_templates
    ADD CONSTRAINT save_templates_pkey PRIMARY KEY (id);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: signatures signatures_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.signatures
    ADD CONSTRAINT signatures_pkey PRIMARY KEY (id);


--
-- Name: branch_logins uni_branch_logins_branch_id; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.branch_logins
    ADD CONSTRAINT uni_branch_logins_branch_id UNIQUE (branch_id);


--
-- Name: branch_logins uni_branch_logins_email; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.branch_logins
    ADD CONSTRAINT uni_branch_logins_email UNIQUE (email);


--
-- Name: companies uni_companies_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT uni_companies_name UNIQUE (name);


--
-- Name: company_infos uni_company_infos_registration_number; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.company_infos
    ADD CONSTRAINT uni_company_infos_registration_number UNIQUE (registration_number);


--
-- Name: employee_profiles uni_employee_profiles_employee_id; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_profiles
    ADD CONSTRAINT uni_employee_profiles_employee_id UNIQUE (employee_id);


--
-- Name: roles uni_roles_role_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT uni_roles_role_name UNIQUE (role_name);


--
-- Name: roles uni_roles_system_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT uni_roles_system_key UNIQUE (system_key);


--
-- Name: sessions uni_sessions_token; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT uni_sessions_token UNIQUE (token);


--
-- Name: user_crenditals uni_user_crenditals_email; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_crenditals
    ADD CONSTRAINT uni_user_crenditals_email UNIQUE (email);


--
-- Name: vendor_users uni_vendor_users_email; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vendor_users
    ADD CONSTRAINT uni_vendor_users_email UNIQUE (email);


--
-- Name: company_infos unique_company_id; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.company_infos
    ADD CONSTRAINT unique_company_id UNIQUE (company_id);


--
-- Name: attendance_logs unique_employee_date; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT unique_employee_date UNIQUE (employee_id, attendance_date);


--
-- Name: attendance_finalization_deductions uq_attendance_finalization_deduction; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_finalization_deductions
    ADD CONSTRAINT uq_attendance_finalization_deduction UNIQUE (employee_id, attendance_date);


--
-- Name: user_crenditals user_crenditals_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_crenditals
    ADD CONSTRAINT user_crenditals_pkey PRIMARY KEY (id);


--
-- Name: user_favourite_menus user_favourite_menus_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_favourite_menus
    ADD CONSTRAINT user_favourite_menus_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: vendor_users vendor_users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vendor_users
    ADD CONSTRAINT vendor_users_pkey PRIMARY KEY (id);


--
-- Name: web_login_access_activities web_login_access_activities_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.web_login_access_activities
    ADD CONSTRAINT web_login_access_activities_pkey PRIMARY KEY (id);


--
-- Name: web_login_accesses web_login_accesses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.web_login_accesses
    ADD CONSTRAINT web_login_accesses_pkey PRIMARY KEY (id);


--
-- Name: idx_ask_hr_activities_actor_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ask_hr_activities_actor_id ON public.ask_hr_activities USING btree (actor_id);


--
-- Name: idx_ask_hr_activities_ask_hr_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ask_hr_activities_ask_hr_id ON public.ask_hr_activities USING btree (ask_hr_id);


--
-- Name: idx_ask_hr_activities_employee_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ask_hr_activities_employee_id ON public.ask_hr_activities USING btree (employee_id);


--
-- Name: idx_attendance_events_attendance_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_attendance_events_attendance_id ON public.attendance_events USING btree (attendance_id);


--
-- Name: idx_audit_company_time; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_company_time ON public.attendance_sync_audit_logs USING btree (company_id, created_at);


--
-- Name: idx_branches_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_branches_deleted_at ON public.branches USING btree (deleted_at);


--
-- Name: idx_comp_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_comp_code ON public.salary_components USING btree (company_id, code);


--
-- Name: idx_comp_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_comp_name ON public.salary_components USING btree (company_id, name);


--
-- Name: idx_company_infos_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_company_infos_deleted_at ON public.company_infos USING btree (deleted_at);


--
-- Name: idx_company_policies_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_company_policies_deleted_at ON public.company_policies USING btree (deleted_at);


--
-- Name: idx_daily_quotes_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_daily_quotes_date ON public.daily_quotes USING btree (date);


--
-- Name: idx_departments_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_departments_deleted_at ON public.departments USING btree (deleted_at);


--
-- Name: idx_device_company; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_device_company ON public.attendance_devices USING btree (company_id);


--
-- Name: idx_email_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_email_unique ON public.email_logs USING btree (employee_id, email_type, sent_date);


--
-- Name: idx_emp_active_salary; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_emp_active_salary ON public.employee_salaries USING btree (employee_id);


--
-- Name: idx_emp_month_year; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_emp_month_year ON public.employee_monthly_summaries USING btree (employee_id, month, year);


--
-- Name: idx_emp_perm; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_emp_perm ON public.employee_permissions USING btree (employee_id, permission_type_id);


--
-- Name: idx_employee_code_history_employee_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_code_history_employee_id ON public.employee_code_history USING btree (employee_id);


--
-- Name: idx_employee_document_activities_actor_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_document_activities_actor_user_id ON public.employee_document_activities USING btree (actor_user_id);


--
-- Name: idx_employee_document_activities_document_file_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_document_activities_document_file_id ON public.employee_document_activities USING btree (document_file_id);


--
-- Name: idx_employee_document_activities_employee_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_document_activities_employee_id ON public.employee_document_activities USING btree (employee_id);


--
-- Name: idx_employee_document_categories_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_document_categories_deleted_at ON public.employee_document_categories USING btree (deleted_at);


--
-- Name: idx_employee_document_files_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_document_files_deleted_at ON public.employee_document_files USING btree (deleted_at);


--
-- Name: idx_employee_document_files_document_type_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_document_files_document_type_id ON public.employee_document_files USING btree (document_type_id);


--
-- Name: idx_employee_document_files_employee_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_document_files_employee_id ON public.employee_document_files USING btree (employee_id);


--
-- Name: idx_employee_document_files_uploaded_by; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_document_files_uploaded_by ON public.employee_document_files USING btree (uploaded_by);


--
-- Name: idx_employee_document_files_verified_by; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_document_files_verified_by ON public.employee_document_files USING btree (verified_by);


--
-- Name: idx_employee_document_types_category_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_document_types_category_id ON public.employee_document_types USING btree (category_id);


--
-- Name: idx_employee_document_types_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_document_types_deleted_at ON public.employee_document_types USING btree (deleted_at);


--
-- Name: idx_employee_insurance_enrollments_company_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_insurance_enrollments_company_id ON public.employee_insurance_enrollments USING btree (company_id);


--
-- Name: idx_employee_leave; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_employee_leave ON public.leave_grants USING btree (leave_type_id, employee_id);


--
-- Name: idx_employee_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_name ON public.employee_profiles USING gin (first_name public.gin_trgm_ops, last_name public.gin_trgm_ops);


--
-- Name: idx_employee_personal_details_employee_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_personal_details_employee_id ON public.employee_personal_details USING btree (employee_id);


--
-- Name: idx_employee_profiles_company; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_profiles_company ON public.employee_profiles USING btree (company_id) WHERE (deleted_at IS NULL);


--
-- Name: idx_employee_profiles_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employee_profiles_deleted_at ON public.employee_profiles USING btree (deleted_at);


--
-- Name: idx_employment_reporting_to; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_employment_reporting_to ON public.employment_details USING btree (reporting_to) WHERE ((reporting_to IS NOT NULL) AND (reporting_to <> ''::text));


--
-- Name: idx_global_currencies_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_global_currencies_code ON public.global_currencies USING btree (code);


--
-- Name: idx_global_locales_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_global_locales_code ON public.global_locales USING btree (code);


--
-- Name: idx_icf_policy_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_icf_policy_type ON public.insurance_custom_fields USING btree (policy_type_id, sort_order);


--
-- Name: idx_ipt_company_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ipt_company_status ON public.insurance_policy_types USING btree (company_id, status);


--
-- Name: idx_ipt_created; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ipt_created ON public.insurance_policy_types USING btree (created_at);


--
-- Name: idx_leave_apps_created_desc; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_leave_apps_created_desc ON public.leave_applications USING btree (created_at DESC);


--
-- Name: idx_leave_apps_emp_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_leave_apps_emp_status ON public.leave_applications USING btree (employee_id, status);


--
-- Name: idx_leave_apps_updated_desc; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_leave_apps_updated_desc ON public.leave_applications USING btree (updated_at DESC);


--
-- Name: idx_mapping_company; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_mapping_company ON public.attendance_device_employee_mapping USING btree (company_id);


--
-- Name: idx_mapping_employee; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_mapping_employee ON public.attendance_device_employee_mapping USING btree (employee_id);


--
-- Name: idx_menus_menu_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_menus_menu_key ON public.menus USING btree (menu_key);


--
-- Name: idx_monthly_attendance_summaries_employee_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_monthly_attendance_summaries_employee_id ON public.monthly_attendance_summaries USING btree (employee_id);


--
-- Name: idx_notifications_employee_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_notifications_employee_id ON public.notifications USING btree (employee_id);


--
-- Name: idx_org_chart_version_nodes_version_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_org_chart_version_nodes_version_id ON public.org_chart_version_nodes USING btree (version_id);


--
-- Name: idx_org_chart_versions_version_number; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_org_chart_versions_version_number ON public.org_chart_versions USING btree (version_number);


--
-- Name: idx_password_set_up_tokens_token; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_password_set_up_tokens_token ON public.password_set_up_tokens USING btree (token);


--
-- Name: idx_permission_applies_emp_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_permission_applies_emp_status ON public.permission_applies USING btree (employee_id, status);


--
-- Name: idx_policy_categories_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_policy_categories_deleted_at ON public.policy_categories USING btree (deleted_at);


--
-- Name: idx_punches_company_time; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_punches_company_time ON public.attendance_punches USING btree (company_id, punch_time);


--
-- Name: idx_punches_employee; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_punches_employee ON public.attendance_punches USING btree (employee_id);


--
-- Name: idx_report_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_report_name ON public.report_metadata USING gin (report_name public.gin_trgm_ops);


--
-- Name: idx_salary_revisions_company_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_salary_revisions_company_id ON public.salary_revisions USING btree (company_id);


--
-- Name: idx_salary_revisions_effective_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_salary_revisions_effective_date ON public.salary_revisions USING btree (effective_date);


--
-- Name: idx_salary_revisions_employee_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_salary_revisions_employee_id ON public.salary_revisions USING btree (employee_id);


--
-- Name: idx_salary_revisions_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_salary_revisions_status ON public.salary_revisions USING btree (status);


--
-- Name: idx_salary_structure_components_structure_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_salary_structure_components_structure_id ON public.salary_structure_components USING btree (structure_id);


--
-- Name: idx_signatures_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_signatures_deleted_at ON public.signatures USING btree (deleted_at);


--
-- Name: idx_signatures_employee_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_signatures_employee_id ON public.signatures USING btree (employee_id);


--
-- Name: idx_struct_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_struct_code ON public.salary_structures USING btree (company_id, code);


--
-- Name: idx_struct_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_struct_name ON public.salary_structures USING btree (company_id, name);


--
-- Name: idx_template_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_template_name ON public.ctc_templates USING btree (company_id, name);


--
-- Name: idx_user_report; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_user_report ON public.favorite_reports USING btree (user_id, report_id, company_id);


--
-- Name: idx_web_login_access_activities_actor_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_web_login_access_activities_actor_id ON public.web_login_access_activities USING btree (actor_id);


--
-- Name: idx_web_login_access_activities_employee_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_web_login_access_activities_employee_id ON public.web_login_access_activities USING btree (employee_id);


--
-- Name: idx_web_login_access_activities_web_login_access_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_web_login_access_activities_web_login_access_id ON public.web_login_access_activities USING btree (web_login_access_id);


--
-- Name: idx_web_login_accesses_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_web_login_accesses_deleted_at ON public.web_login_accesses USING btree (deleted_at);


--
-- Name: idx_web_login_accesses_employee_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_web_login_accesses_employee_id ON public.web_login_accesses USING btree (employee_id);


--
-- Name: uq_custom_field_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_custom_field_name ON public.insurance_custom_fields USING btree (policy_type_id, field_name);


--
-- Name: uq_device_company; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_device_company ON public.attendance_devices USING btree (company_id, device_id);


--
-- Name: uq_emp_policy; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_emp_policy ON public.employee_insurance_enrollments USING btree (employee_id, policy_type_id);


--
-- Name: uq_mapping_company_device_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_mapping_company_device_user ON public.attendance_device_employee_mapping USING btree (company_id, device_id, device_user_id);


--
-- Name: uq_policy_type_name_company; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_policy_type_name_company ON public.insurance_policy_types USING btree (company_id, name);


--
-- Name: uq_punches_external_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_punches_external_id ON public.attendance_punches USING btree (external_id);


--
-- Name: attendance_cycles fk_attendance_cycle_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_cycles
    ADD CONSTRAINT fk_attendance_cycle_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: attendance_cycles fk_attendance_cycle_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_cycles
    ADD CONSTRAINT fk_attendance_cycle_company FOREIGN KEY (company_id) REFERENCES public.company_infos(company_id);


--
-- Name: attendance_cycles fk_attendance_cycles_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_cycles
    ADD CONSTRAINT fk_attendance_cycles_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: attendance_cycles fk_attendance_cycles_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_cycles
    ADD CONSTRAINT fk_attendance_cycles_company FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- Name: attendance_events fk_attendance_events_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_events
    ADD CONSTRAINT fk_attendance_events_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: attendance_events fk_attendance_events_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_events
    ADD CONSTRAINT fk_attendance_events_company FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- Name: attendance_finalization_deductions fk_attendance_finalization_deduction_employee; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_finalization_deductions
    ADD CONSTRAINT fk_attendance_finalization_deduction_employee FOREIGN KEY (employee_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: attendance_finalization_deductions fk_attendance_finalization_deduction_grant; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_finalization_deductions
    ADD CONSTRAINT fk_attendance_finalization_deduction_grant FOREIGN KEY (leave_grant_id) REFERENCES public.leave_grants(id) ON DELETE SET NULL;


--
-- Name: attendance_events fk_attendance_logs_attendance_events; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_events
    ADD CONSTRAINT fk_attendance_logs_attendance_events FOREIGN KEY (attendance_id) REFERENCES public.attendance_logs(id);


--
-- Name: attendance_logs fk_attendance_logs_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT fk_attendance_logs_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: attendance_logs fk_attendance_logs_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT fk_attendance_logs_company FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- Name: attendance_logs fk_attendance_logs_shift; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendance_logs
    ADD CONSTRAINT fk_attendance_logs_shift FOREIGN KEY (shift_id) REFERENCES public.employee_shifts(id);


--
-- Name: attendances fk_attendances_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendances
    ADD CONSTRAINT fk_attendances_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: attendances fk_attendances_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendances
    ADD CONSTRAINT fk_attendances_company FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- Name: attendances fk_attendances_shift; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendances
    ADD CONSTRAINT fk_attendances_shift FOREIGN KEY (shift_id) REFERENCES public.employee_shifts(id);


--
-- Name: attendances fk_attendances_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attendances
    ADD CONSTRAINT fk_attendances_user FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: branch_logins fk_branch_logins_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.branch_logins
    ADD CONSTRAINT fk_branch_logins_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: branch_logins fk_branch_logins_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.branch_logins
    ADD CONSTRAINT fk_branch_logins_category FOREIGN KEY (category_id) REFERENCES public.categories(id);


--
-- Name: branch_logins fk_branch_logins_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.branch_logins
    ADD CONSTRAINT fk_branch_logins_company FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- Name: branch_logins fk_branch_logins_role; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.branch_logins
    ADD CONSTRAINT fk_branch_logins_role FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- Name: company_infos fk_company_infos_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.company_infos
    ADD CONSTRAINT fk_company_infos_company FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- Name: company_policies fk_company_policies_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.company_policies
    ADD CONSTRAINT fk_company_policies_category FOREIGN KEY (category_id) REFERENCES public.policy_categories(id);


--
-- Name: ctc_templates fk_ctc_templates_designation; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ctc_templates
    ADD CONSTRAINT fk_ctc_templates_designation FOREIGN KEY (designation_id) REFERENCES public.designations(id);


--
-- Name: ctc_templates fk_ctc_templates_structure; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ctc_templates
    ADD CONSTRAINT fk_ctc_templates_structure FOREIGN KEY (structure_id) REFERENCES public.salary_structures(id);


--
-- Name: employment_details fk_department; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employment_details
    ADD CONSTRAINT fk_department FOREIGN KEY (department_uni_id) REFERENCES public.departments(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: departments fk_departments_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT fk_departments_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: departments fk_departments_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT fk_departments_company FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employment_details fk_designation; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employment_details
    ADD CONSTRAINT fk_designation FOREIGN KEY (designation_id) REFERENCES public.designations(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: designations fk_designations_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.designations
    ADD CONSTRAINT fk_designations_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: designations fk_designations_child_designations; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.designations
    ADD CONSTRAINT fk_designations_child_designations FOREIGN KEY (parent_designation_id) REFERENCES public.designations(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: designations fk_designations_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.designations
    ADD CONSTRAINT fk_designations_company FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: email_otps fk_email_otps_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.email_otps
    ADD CONSTRAINT fk_email_otps_category FOREIGN KEY (category_id) REFERENCES public.categories(id);


--
-- Name: reporting_structures fk_employee; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reporting_structures
    ADD CONSTRAINT fk_employee FOREIGN KEY (employee_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_code_history fk_employee_code_history_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_code_history
    ADD CONSTRAINT fk_employee_code_history_user FOREIGN KEY (changed_by) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: employee_document_files fk_employee_document_files_document_type; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_document_files
    ADD CONSTRAINT fk_employee_document_files_document_type FOREIGN KEY (document_type_id) REFERENCES public.employee_document_types(id);


--
-- Name: employee_document_types fk_employee_document_types_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_document_types
    ADD CONSTRAINT fk_employee_document_types_category FOREIGN KEY (category_id) REFERENCES public.employee_document_categories(id);


--
-- Name: employee_permissions fk_employee_permissions_permission_type; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_permissions
    ADD CONSTRAINT fk_employee_permissions_permission_type FOREIGN KEY (permission_type_id) REFERENCES public.permission_types(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_personal_details fk_employee_personal_details_employee_profile; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_personal_details
    ADD CONSTRAINT fk_employee_personal_details_employee_profile FOREIGN KEY (employee_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_profiles fk_employee_profiles_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_profiles
    ADD CONSTRAINT fk_employee_profiles_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_profiles fk_employee_profiles_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_profiles
    ADD CONSTRAINT fk_employee_profiles_company FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: employee_addresses fk_employee_profiles_employee_addresses; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_addresses
    ADD CONSTRAINT fk_employee_profiles_employee_addresses FOREIGN KEY (employee_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_documents fk_employee_profiles_employee_documents; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_documents
    ADD CONSTRAINT fk_employee_profiles_employee_documents FOREIGN KEY (employee_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_educations fk_employee_profiles_employee_educations; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_educations
    ADD CONSTRAINT fk_employee_profiles_employee_educations FOREIGN KEY (employee_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_family_members fk_employee_profiles_employee_family_members; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_family_members
    ADD CONSTRAINT fk_employee_profiles_employee_family_members FOREIGN KEY (employee_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_statutory_and_bank_details fk_employee_profiles_employee_statutory_and_bank_details; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_statutory_and_bank_details
    ADD CONSTRAINT fk_employee_profiles_employee_statutory_and_bank_details FOREIGN KEY (employee_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employment_details fk_employee_profiles_employment_detail; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employment_details
    ADD CONSTRAINT fk_employee_profiles_employment_detail FOREIGN KEY (employee_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_personal_details fk_employee_profiles_personal_details; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_personal_details
    ADD CONSTRAINT fk_employee_profiles_personal_details FOREIGN KEY (employee_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: web_login_accesses fk_employee_profiles_web_login_access; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.web_login_accesses
    ADD CONSTRAINT fk_employee_profiles_web_login_access FOREIGN KEY (employee_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_shifts fk_employee_shifts_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_shifts
    ADD CONSTRAINT fk_employee_shifts_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_shifts fk_employee_shifts_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_shifts
    ADD CONSTRAINT fk_employee_shifts_company FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employment_details fk_employment_details_department; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employment_details
    ADD CONSTRAINT fk_employment_details_department FOREIGN KEY (department_uni_id) REFERENCES public.departments(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: employment_details fk_employment_details_designation; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employment_details
    ADD CONSTRAINT fk_employment_details_designation FOREIGN KEY (designation_id) REFERENCES public.designations(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: employment_details fk_employment_details_shift; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employment_details
    ADD CONSTRAINT fk_employment_details_shift FOREIGN KEY (shift_id) REFERENCES public.employee_shifts(id);


--
-- Name: favorite_reports fk_favorite_reports_report; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.favorite_reports
    ADD CONSTRAINT fk_favorite_reports_report FOREIGN KEY (report_id) REFERENCES public.report_metadata(id);


--
-- Name: employee_code_history fk_history_employee; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_code_history
    ADD CONSTRAINT fk_history_employee FOREIGN KEY (employee_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: employee_code_history fk_history_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employee_code_history
    ADD CONSTRAINT fk_history_user FOREIGN KEY (changed_by) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: insurance_custom_fields fk_insurance_policy_types_custom_fields; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.insurance_custom_fields
    ADD CONSTRAINT fk_insurance_policy_types_custom_fields FOREIGN KEY (policy_type_id) REFERENCES public.insurance_policy_types(id) ON DELETE CASCADE;


--
-- Name: issued_letters fk_issued_letters_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issued_letters
    ADD CONSTRAINT fk_issued_letters_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: issued_letters fk_issued_letters_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issued_letters
    ADD CONSTRAINT fk_issued_letters_company FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: leave_applications fk_leave_applications_leave_type; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.leave_applications
    ADD CONSTRAINT fk_leave_applications_leave_type FOREIGN KEY (leave_type_id) REFERENCES public.leaves(id);


--
-- Name: leave_grants fk_leave_grants_leave_type; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.leave_grants
    ADD CONSTRAINT fk_leave_grants_leave_type FOREIGN KEY (leave_type_id) REFERENCES public.leaves(id);


--
-- Name: monthly_attendance_summaries fk_monthly_attendance_summaries_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.monthly_attendance_summaries
    ADD CONSTRAINT fk_monthly_attendance_summaries_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: monthly_attendance_summaries fk_monthly_attendance_summaries_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.monthly_attendance_summaries
    ADD CONSTRAINT fk_monthly_attendance_summaries_company FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- Name: notification_attendances fk_notification_attendances_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification_attendances
    ADD CONSTRAINT fk_notification_attendances_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: notification_attendances fk_notification_attendances_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification_attendances
    ADD CONSTRAINT fk_notification_attendances_company FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- Name: org_chart_version_nodes fk_org_chart_version_nodes_reports_to_profile; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.org_chart_version_nodes
    ADD CONSTRAINT fk_org_chart_version_nodes_reports_to_profile FOREIGN KEY (reports_to_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: org_chart_versions fk_org_chart_versions_approved_by; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.org_chart_versions
    ADD CONSTRAINT fk_org_chart_versions_approved_by FOREIGN KEY (approved_by_id) REFERENCES public.employee_profiles(employee_id);


--
-- Name: org_chart_versions fk_org_chart_versions_document_owner; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.org_chart_versions
    ADD CONSTRAINT fk_org_chart_versions_document_owner FOREIGN KEY (document_owner_id) REFERENCES public.employee_profiles(employee_id);


--
-- Name: org_chart_version_nodes fk_org_chart_versions_nodes; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.org_chart_version_nodes
    ADD CONSTRAINT fk_org_chart_versions_nodes FOREIGN KEY (version_id) REFERENCES public.org_chart_versions(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: company_infos fk_parent_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.company_infos
    ADD CONSTRAINT fk_parent_company FOREIGN KEY (parent_company_id) REFERENCES public.companies(id) ON DELETE SET NULL;


--
-- Name: password_reset_tokens fk_password_reset_tokens_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT fk_password_reset_tokens_category FOREIGN KEY (category_id) REFERENCES public.categories(id);


--
-- Name: permission_applies fk_permission_applies_permission_type; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permission_applies
    ADD CONSTRAINT fk_permission_applies_permission_type FOREIGN KEY (permission_type_id) REFERENCES public.permission_types(id);


--
-- Name: permission_types fk_permission_types_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permission_types
    ADD CONSTRAINT fk_permission_types_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: permission_types fk_permission_types_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permission_types
    ADD CONSTRAINT fk_permission_types_company FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- Name: policy_acknowledgments fk_policy_acknowledgments_policy; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.policy_acknowledgments
    ADD CONSTRAINT fk_policy_acknowledgments_policy FOREIGN KEY (policy_id) REFERENCES public.company_policies(id);


--
-- Name: regularization_types fk_regularization_types_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.regularization_types
    ADD CONSTRAINT fk_regularization_types_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: regularization_types fk_regularization_types_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.regularization_types
    ADD CONSTRAINT fk_regularization_types_company FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- Name: regularizations fk_regularizations_shift; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.regularizations
    ADD CONSTRAINT fk_regularizations_shift FOREIGN KEY (shift_id) REFERENCES public.employee_shifts(id);


--
-- Name: report_histories fk_report_histories_report; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.report_histories
    ADD CONSTRAINT fk_report_histories_report FOREIGN KEY (report_id) REFERENCES public.report_metadata(id);


--
-- Name: reporting_structures fk_reporting_structures_reports_to_profile; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reporting_structures
    ADD CONSTRAINT fk_reporting_structures_reports_to_profile FOREIGN KEY (reports_to_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: reporting_structures fk_reports_to; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reporting_structures
    ADD CONSTRAINT fk_reports_to FOREIGN KEY (reports_to_id) REFERENCES public.employee_profiles(employee_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: role_privileges fk_role_privileges_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_privileges
    ADD CONSTRAINT fk_role_privileges_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: role_privileges fk_role_privileges_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_privileges
    ADD CONSTRAINT fk_role_privileges_company FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: role_privileges fk_role_privileges_menu; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_privileges
    ADD CONSTRAINT fk_role_privileges_menu FOREIGN KEY (menu_id) REFERENCES public.menus(id) ON DELETE CASCADE;


--
-- Name: role_privileges fk_role_privileges_vendor; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_privileges
    ADD CONSTRAINT fk_role_privileges_vendor FOREIGN KEY (vendor_id) REFERENCES public.vendor_users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: role_privileges fk_roles_role_privileges; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_privileges
    ADD CONSTRAINT fk_roles_role_privileges FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: salary_structure_components fk_salary_structure_components_component; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.salary_structure_components
    ADD CONSTRAINT fk_salary_structure_components_component FOREIGN KEY (component_id) REFERENCES public.salary_components(id);


--
-- Name: salary_structure_components fk_salary_structures_components; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.salary_structure_components
    ADD CONSTRAINT fk_salary_structures_components FOREIGN KEY (structure_id) REFERENCES public.salary_structures(id);


--
-- Name: save_templates fk_save_templates_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.save_templates
    ADD CONSTRAINT fk_save_templates_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: save_templates fk_save_templates_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.save_templates
    ADD CONSTRAINT fk_save_templates_company FOREIGN KEY (company_id) REFERENCES public.companies(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: sessions fk_sessions_active_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT fk_sessions_active_company FOREIGN KEY (active_company_id) REFERENCES public.company_infos(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: sessions fk_sessions_branch_login; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT fk_sessions_branch_login FOREIGN KEY (branch_login_id) REFERENCES public.branch_logins(id) ON DELETE CASCADE;


--
-- Name: sessions fk_sessions_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT fk_sessions_category FOREIGN KEY (category_id) REFERENCES public.categories(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: sessions fk_sessions_employee_login; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT fk_sessions_employee_login FOREIGN KEY (employee_login_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: sessions fk_sessions_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT fk_sessions_user FOREIGN KEY (user_id) REFERENCES public.user_crenditals(id) ON DELETE CASCADE;


--
-- Name: sessions fk_sessions_vendor_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT fk_sessions_vendor_user FOREIGN KEY (vendor_user_id) REFERENCES public.vendor_users(id) ON DELETE CASCADE;


--
-- Name: user_crenditals fk_user_crenditals_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_crenditals
    ADD CONSTRAINT fk_user_crenditals_category FOREIGN KEY (category_id) REFERENCES public.categories(id);


--
-- Name: user_crenditals fk_user_crenditals_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_crenditals
    ADD CONSTRAINT fk_user_crenditals_company FOREIGN KEY (company_id) REFERENCES public.companies(id) ON DELETE CASCADE;


--
-- Name: user_crenditals fk_user_crenditals_role; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_crenditals
    ADD CONSTRAINT fk_user_crenditals_role FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- Name: user_favourite_menus fk_user_favourite_menus_favourite_menu; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_favourite_menus
    ADD CONSTRAINT fk_user_favourite_menus_favourite_menu FOREIGN KEY (menu_id) REFERENCES public.favourite_menus(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: user_favourite_menus fk_user_favourite_menus_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_favourite_menus
    ADD CONSTRAINT fk_user_favourite_menus_user FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: users fk_users_branch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_users_branch FOREIGN KEY (branch_id) REFERENCES public.branches(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: users fk_users_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_users_category FOREIGN KEY (category_id) REFERENCES public.categories(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: users fk_users_role; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- Name: vendor_users fk_vendor_users_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vendor_users
    ADD CONSTRAINT fk_vendor_users_category FOREIGN KEY (category_id) REFERENCES public.categories(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: vendor_users fk_vendor_users_role; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vendor_users
    ADD CONSTRAINT fk_vendor_users_role FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- Name: menus menus_parent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.menus
    ADD CONSTRAINT menus_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES public.menus(id) ON DELETE CASCADE;


--
-- Name: org_chart_version_nodes org_chart_version_nodes_version_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.org_chart_version_nodes
    ADD CONSTRAINT org_chart_version_nodes_version_id_fkey FOREIGN KEY (version_id) REFERENCES public.org_chart_versions(id) ON DELETE CASCADE;


--
-- Name: role_menu_custom_order role_menu_custom_order_menu_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_menu_custom_order
    ADD CONSTRAINT role_menu_custom_order_menu_id_fkey FOREIGN KEY (menu_id) REFERENCES public.menus(id) ON DELETE CASCADE;


--
-- Name: role_menu_custom_order role_menu_custom_order_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_menu_custom_order
    ADD CONSTRAINT role_menu_custom_order_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

-- \unrestrict 2mECPuakTnICbvgZnJMy4kue0y4cuX25Gj9jI1NwXAcCm6nWUUDGLVJp0cFC1Ro

