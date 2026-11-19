# HRMS Portal - Complete Database Schema Documentation

**Database Engine:** PostgreSQL 14  
**Database Version:** `PostgreSQL 14.24 (Ubuntu 14.24-0ubuntu0.22.04.1) on x86_64-pc-linux-gnu, compiled by gcc (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0, 64-bit`  
**Database Name:** `hrms_portal`  
**Total Schemas:** `1` (`public`)  
**Total Tables:** `104`  
**Total Columns:** `1250`  
**Total Foreign Keys:** `110`  
**Total Primary Keys:** `98`  
**Total Indexes:** `194`  

---

## Table of Contents
1. [Extensions & Custom Types](#1-extensions--custom-types)
2. [Database Tables Inventory](#2-database-tables-inventory)
   - [ask_hr_activities](#ask-hr-activities)
   - [ask_hr_admin_configs](#ask-hr-admin-configs)
   - [ask_hr_email_logs](#ask-hr-email-logs)
   - [ask_hrs](#ask-hrs)
   - [attendance_cycles](#attendance-cycles)
   - [attendance_device_employee_mapping](#attendance-device-employee-mapping)
   - [attendance_devices](#attendance-devices)
   - [attendance_events](#attendance-events)
   - [attendance_finalization_deductions](#attendance-finalization-deductions)
   - [attendance_logs](#attendance-logs)
   - [attendance_punches](#attendance-punches)
   - [attendance_sync_audit_logs](#attendance-sync-audit-logs)
   - [attendances](#attendances)
   - [basic_rehire_infos](#basic-rehire-infos)
   - [branch_logins](#branch-logins)
   - [branches](#branches)
   - [bulk_import_logs](#bulk-import-logs)
   - [categories](#categories)
   - [companies](#companies)
   - [company_infos](#company-infos)
   - [company_policies](#company-policies)
   - [countries](#countries)
   - [ctc_templates](#ctc-templates)
   - [daily_quotes](#daily-quotes)
   - [departments](#departments)
   - [designations](#designations)
   - [email_logs](#email-logs)
   - [email_otps](#email-otps)
   - [employee_addresses](#employee-addresses)
   - [employee_code_history](#employee-code-history)
   - [employee_document_activities](#employee-document-activities)
   - [employee_document_categories](#employee-document-categories)
   - [employee_document_files](#employee-document-files)
   - [employee_document_types](#employee-document-types)
   - [employee_documents](#employee-documents)
   - [employee_educations](#employee-educations)
   - [employee_family_members](#employee-family-members)
   - [employee_insurance_enrollments](#employee-insurance-enrollments)
   - [employee_monthly_summaries](#employee-monthly-summaries)
   - [employee_number_series](#employee-number-series)
   - [employee_off_boardings](#employee-off-boardings)
   - [employee_permissions](#employee-permissions)
   - [employee_personal_details](#employee-personal-details)
   - [employee_positions](#employee-positions)
   - [employee_profiles](#employee-profiles)
   - [employee_salaries](#employee-salaries)
   - [employee_separations](#employee-separations)
   - [employee_shifts](#employee-shifts)
   - [employee_statutory_and_bank_details](#employee-statutory-and-bank-details)
   - [employee_web_login_requests](#employee-web-login-requests)
   - [employment_details](#employment-details)
   - [favorite_reports](#favorite-reports)
   - [favourite_menus](#favourite-menus)
   - [global_currencies](#global-currencies)
   - [global_locales](#global-locales)
   - [holidays](#holidays)
   - [insurance_custom_fields](#insurance-custom-fields)
   - [insurance_policy_types](#insurance-policy-types)
   - [issued_letters](#issued-letters)
   - [leave_applications](#leave-applications)
   - [leave_assigns](#leave-assigns)
   - [leave_grants](#leave-grants)
   - [leaves](#leaves)
   - [menus](#menus)
   - [menus_bak_20260824](#menus-bak-20260824)
   - [monthly_attendance_summaries](#monthly-attendance-summaries)
   - [notification_attendances](#notification-attendances)
   - [notifications](#notifications)
   - [org_chart_audit_logs](#org-chart-audit-logs)
   - [org_chart_version_nodes](#org-chart-version-nodes)
   - [org_chart_versions](#org-chart-versions)
   - [password_reset_tokens](#password-reset-tokens)
   - [password_set_up_tokens](#password-set-up-tokens)
   - [payment_modes](#payment-modes)
   - [permission_applies](#permission-applies)
   - [permission_types](#permission-types)
   - [policy_acknowledgments](#policy-acknowledgments)
   - [policy_categories](#policy-categories)
   - [regularization_types](#regularization-types)
   - [regularizations](#regularizations)
   - [report_histories](#report-histories)
   - [report_metadata](#report-metadata)
   - [report_settings](#report-settings)
   - [reporting_structures](#reporting-structures)
   - [resignations](#resignations)
   - [role_menu_custom_order](#role-menu-custom-order)
   - [role_menu_custom_orders](#role-menu-custom-orders)
   - [role_privileges](#role-privileges)
   - [role_privileges_bak_20260824](#role-privileges-bak-20260824)
   - [roles](#roles)
   - [salary_components](#salary-components)
   - [salary_revisions](#salary-revisions)
   - [salary_structure_components](#salary-structure-components)
   - [salary_structures](#salary-structures)
   - [save_templates](#save-templates)
   - [sessions](#sessions)
   - [signatures](#signatures)
   - [statutory_infos](#statutory-infos)
   - [user_crenditals](#user-crenditals)
   - [user_favourite_menus](#user-favourite-menus)
   - [users](#users)
   - [vendor_users](#vendor-users)
   - [web_login_access_activities](#web-login-access-activities)
   - [web_login_accesses](#web-login-accesses)
3. [Functions & Procedures](#3-functions--procedures)
4. [Sequences](#4-sequences)
5. [Relationship Topology & Dependency Analysis](#5-relationship-topology--dependency-analysis)

---

## 1. Extensions & Custom Types

### Installed Extensions
| Extension | Version |
| :--- | :--- |
| `pg_trgm` | `1.6` |
| `plpgsql` | `1.0` |

### Custom Enum Types
| Enum Type Name | Schema | Allowed Values |
| :--- | :--- | :--- |
| `holiday_type_enum` | `public` | `'public'`, `'restricted'` |
| `status_enum` | `public` | `'approved'`, `'rejected'` |
| `working_type_enum` | `public` | `'WORK_FROM_HOME'`, `'ON_DUTY'` |

---

## 2. Database Tables Inventory

### ask_hr_activities
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `9` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('ask_hr_activities_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `ask_hr_id` | `bigint` | NO | - | - | - |
| `employee_id` | `character varying(50)` | NO | - | - | - |
| `action` | `character varying(30)` | NO | - | - | - |
| `details` | `text` | YES | - | - | - |
| `actor_id` | `bigint` | YES | - | - | - |
| `actor_type` | `character varying(20)` | YES | - | - | - |
| `actor_name` | `character varying(120)` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `ask_hr_activities_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `ask_hr_activities_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX ask_hr_activities_pkey ON public.ask_hr_activities USING btree (id)` |
| `idx_ask_hr_activities_actor_id` | `btree` | NO | NO | `actor_id` | `CREATE INDEX idx_ask_hr_activities_actor_id ON public.ask_hr_activities USING btree (actor_id)` |
| `idx_ask_hr_activities_ask_hr_id` | `btree` | NO | NO | `ask_hr_id` | `CREATE INDEX idx_ask_hr_activities_ask_hr_id ON public.ask_hr_activities USING btree (ask_hr_id)` |
| `idx_ask_hr_activities_employee_id` | `btree` | NO | NO | `employee_id` | `CREATE INDEX idx_ask_hr_activities_employee_id ON public.ask_hr_activities USING btree (employee_id)` |

---

### ask_hr_admin_configs
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `14` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('ask_hr_admin_configs_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `date` | `timestamp with time zone` | YES | - | - | - |
| `recurring_days` | `text` | YES | - | - | - |
| `start_time` | `text` | YES | - | - | - |
| `end_time` | `text` | YES | - | - | - |
| `slot_duration` | `bigint` | YES | - | - | - |
| `max_slots` | `bigint` | YES | - | - | - |
| `auto_email` | `boolean` | YES | - | - | - |
| `email_frequency` | `text` | YES | - | - | - |
| `email_time` | `text` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `slot_reminder` | `boolean` | YES | - | - | - |

**Primary Key:** `ask_hr_admin_configs_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `ask_hr_admin_configs_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX ask_hr_admin_configs_pkey ON public.ask_hr_admin_configs USING btree (id)` |

---

### ask_hr_email_logs
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `6` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('ask_hr_email_logs_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `type` | `text` | YES | - | - | - |
| `sent_at` | `timestamp with time zone` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `ask_hr_email_logs_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `ask_hr_email_logs_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX ask_hr_email_logs_pkey ON public.ask_hr_email_logs USING btree (id)` |

---

### ask_hrs
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `16` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('ask_hrs_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | NO | - | - | - |
| `employee_name` | `text` | NO | - | - | - |
| `department` | `text` | YES | - | - | - |
| `designation` | `text` | YES | - | - | - |
| `date` | `text` | YES | - | - | - |
| `priority` | `text` | YES | - | - | - |
| `from_time` | `text` | YES | - | - | - |
| `to_time` | `text` | YES | - | - | - |
| `reason` | `text` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `status` | `text` | YES | `'Pending'::text` | - | - |
| `reminder_sent` | `boolean` | YES | `false` | - | - |
| `hr_reminder_sent` | `boolean` | YES | `false` | - | - |

**Primary Key:** `ask_hrs_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `ask_hrs_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX ask_hrs_pkey ON public.ask_hrs USING btree (id)` |

---

### attendance_cycles
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `10` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `integer` | NO | `nextval('attendance_cycles_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | NO | - | **FK** &rarr; `companies.id` | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `cycle_type` | `character varying(50)` | NO | - | - | - |
| `start_day` | `bigint` | NO | - | - | - |
| `end_day` | `bigint` | NO | - | - | - |
| `payroll_process_day` | `bigint` | NO | - | - | - |
| `is_active` | `boolean` | YES | `true` | - | - |
| `created_at` | `timestamp without time zone` | YES | - | - | - |
| `updated_at` | `timestamp without time zone` | YES | - | - | - |

**Primary Key:** `attendance_cycles_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_attendance_cycle_branch` | `branch_id` | `public.branches`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_attendance_cycle_company` | `company_id` | `public.company_infos`(`company_id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_attendance_cycles_branch` | `branch_id` | `public.branches`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_attendance_cycles_company` | `company_id` | `public.companies`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `attendance_cycles_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX attendance_cycles_pkey ON public.attendance_cycles USING btree (id)` |

---

### attendance_device_employee_mapping
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `9` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('attendance_device_employee_mapping_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | NO | `1` | - | - |
| `branch_id` | `bigint` | YES | - | - | - |
| `device_id` | `character varying(64)` | NO | - | - | - |
| `device_user_id` | `character varying(64)` | NO | - | - | - |
| `employee_id` | `character varying(64)` | NO | - | - | - |
| `status` | `character varying(32)` | YES | `'active'::character varying` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `attendance_device_employee_mapping_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `attendance_device_employee_mapping_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX attendance_device_employee_mapping_pkey ON public.attendance_device_employee_mapping USING btree (id)` |
| `idx_mapping_company` | `btree` | NO | NO | `company_id` | `CREATE INDEX idx_mapping_company ON public.attendance_device_employee_mapping USING btree (company_id)` |
| `idx_mapping_employee` | `btree` | NO | NO | `employee_id` | `CREATE INDEX idx_mapping_employee ON public.attendance_device_employee_mapping USING btree (employee_id)` |
| `uq_mapping_company_device_user` | `btree` | YES | NO | `company_id`, `device_id`, `device_user_id` | `CREATE UNIQUE INDEX uq_mapping_company_device_user ON public.attendance_device_employee_mapping USING btree (company_id, device_id, device_user_id)` |

---

### attendance_devices
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `14` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('attendance_devices_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | NO | `1` | - | - |
| `branch_id` | `bigint` | YES | - | - | - |
| `device_id` | `character varying(64)` | NO | - | - | - |
| `device_name` | `character varying(128)` | YES | - | - | - |
| `location` | `character varying(255)` | YES | - | - | - |
| `status` | `character varying(32)` | YES | `'active'::character varying` | - | - |
| `api_key_hash` | `character varying(128)` | YES | - | - | - |
| `last_sync_at` | `timestamp with time zone` | YES | - | - | - |
| `last_successful_sync_at` | `timestamp with time zone` | YES | - | - | - |
| `last_received_log_id` | `bigint` | YES | `0` | - | - |
| `last_error` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `attendance_devices_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `attendance_devices_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX attendance_devices_pkey ON public.attendance_devices USING btree (id)` |
| `idx_device_company` | `btree` | NO | NO | `company_id` | `CREATE INDEX idx_device_company ON public.attendance_devices USING btree (company_id)` |
| `uq_device_company` | `btree` | YES | NO | `company_id`, `device_id` | `CREATE UNIQUE INDEX uq_device_company ON public.attendance_devices USING btree (company_id, device_id)` |

---

### attendance_events
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `11` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('attendance_events_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `attendance_id` | `bigint` | YES | - | **FK** &rarr; `attendance_logs.id` | - |
| `event_type` | `text` | YES | - | - | - |
| `event_time` | `timestamp with time zone` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `work_type` | `text` | YES | - | - | - |
| `login_source` | `text` | YES | - | - | - |
| `ip_address` | `text` | YES | - | - | - |
| `location` | `text` | YES | - | - | - |

**Primary Key:** `attendance_events_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_attendance_events_branch` | `branch_id` | `public.branches`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_attendance_events_company` | `company_id` | `public.companies`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_attendance_logs_attendance_events` | `attendance_id` | `public.attendance_logs`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `attendance_events_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX attendance_events_pkey ON public.attendance_events USING btree (id)` |
| `idx_attendance_events_attendance_id` | `btree` | NO | NO | `attendance_id` | `CREATE INDEX idx_attendance_events_attendance_id ON public.attendance_events USING btree (attendance_id)` |

---

### attendance_finalization_deductions
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `10` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('attendance_finalization_deductions_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `character varying(255)` | NO | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `attendance_date` | `timestamp without time zone` | NO | - | - | - |
| `exception` | `character varying(80)` | YES | - | - | - |
| `days` | `numeric(5,2)` | NO | - | - | - |
| `leave_type` | `character varying(30)` | NO | - | - | - |
| `leave_grant_id` | `bigint` | YES | - | **FK** &rarr; `leave_grants.id` | - |
| `reason` | `text` | YES | - | - | - |
| `created_at` | `timestamp without time zone` | YES | `CURRENT_TIMESTAMP` | - | - |
| `updated_at` | `timestamp without time zone` | YES | `CURRENT_TIMESTAMP` | - | - |

**Primary Key:** `attendance_finalization_deductions_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_attendance_finalization_deduction_employee` | `employee_id` | `public.employee_profiles`(`employee_id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |
| `fk_attendance_finalization_deduction_grant` | `leave_grant_id` | `public.leave_grants`(`id`) | `SET NULL` | `NO ACTION` | NOT DEFERRABLE |

#### Unique Constraints
| Constraint Name | Columns |
| :--- | :--- |
| `uq_attendance_finalization_deduction` | `employee_id`, `attendance_date` |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `attendance_finalization_deductions_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX attendance_finalization_deductions_pkey ON public.attendance_finalization_deductions USING btree (id)` |
| `uq_attendance_finalization_deduction` | `btree` | YES | NO | `employee_id`, `attendance_date` | `CREATE UNIQUE INDEX uq_attendance_finalization_deduction ON public.attendance_finalization_deductions USING btree (employee_id, attendance_date)` |

---

### attendance_logs
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `45` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('attendance_logs_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | YES | - | - | - |
| `employee_name` | `text` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `attendance_date` | `text` | YES | - | - | - |
| `first_in` | `text` | YES | - | - | - |
| `last_out` | `text` | YES | - | - | - |
| `late_in` | `text` | YES | - | - | - |
| `early_out` | `text` | YES | - | - | - |
| `total_work_hrs` | `text` | YES | - | - | - |
| `break_hrs` | `text` | YES | - | - | - |
| `actual_work_hrs` | `text` | YES | - | - | - |
| `work_hrs_in_shift` | `text` | YES | - | - | - |
| `shortfall_hrs` | `text` | YES | - | - | - |
| `excess_hrs` | `text` | YES | - | - | - |
| `shift_id` | `bigint` | YES | - | **FK** &rarr; `employee_shifts.id` | - |
| `is_late` | `boolean` | YES | - | - | - |
| `web_login` | `boolean` | YES | - | - | - |
| `swipe` | `boolean` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `is_early` | `boolean` | YES | - | - | - |
| `permission_flag` | `bigint` | YES | - | - | - |
| `half_day_leave_flag` | `bigint` | YES | - | - | - |
| `full_day_leave_flag` | `bigint` | YES | - | - | - |
| `is_processed` | `boolean` | YES | `false` | - | - |
| `session1_first_in` | `text` | YES | - | - | - |
| `session1_last_out` | `text` | YES | - | - | - |
| `session2_first_in` | `text` | YES | - | - | - |
| `session2_last_out` | `text` | YES | - | - | - |
| `attendance_status` | `text` | YES | - | - | - |
| `leave_type_name` | `text` | YES | - | - | - |
| `latitude` | `text` | YES | - | - | - |
| `longitude` | `text` | YES | - | - | - |
| `city` | `text` | YES | - | - | - |
| `area` | `text` | YES | - | - | - |
| `country` | `text` | YES | - | - | - |
| `device` | `text` | YES | - | - | - |
| `os` | `text` | YES | - | - | - |
| `browser` | `text` | YES | - | - | - |
| `user_agent` | `text` | YES | - | - | - |
| `location_status` | `text` | YES | - | - | - |
| `work_type` | `text` | YES | `'office'::text` | - | - |
| `ip_address` | `text` | YES | - | - | - |

**Primary Key:** `attendance_logs_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_attendance_logs_branch` | `branch_id` | `public.branches`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_attendance_logs_company` | `company_id` | `public.companies`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_attendance_logs_shift` | `shift_id` | `public.employee_shifts`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Unique Constraints
| Constraint Name | Columns |
| :--- | :--- |
| `unique_employee_date` | `employee_id`, `attendance_date` |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `attendance_logs_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX attendance_logs_pkey ON public.attendance_logs USING btree (id)` |
| `unique_employee_date` | `btree` | YES | NO | `employee_id`, `attendance_date` | `CREATE UNIQUE INDEX unique_employee_date ON public.attendance_logs USING btree (employee_id, attendance_date)` |

---

### attendance_punches
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `12` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('attendance_punches_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | NO | `1` | - | - |
| `branch_id` | `bigint` | YES | - | - | - |
| `device_id` | `character varying(64)` | NO | - | - | - |
| `device_log_id` | `bigint` | YES | `0` | - | - |
| `device_user_id` | `character varying(64)` | NO | - | - | - |
| `employee_id` | `character varying(64)` | NO | - | - | - |
| `punch_time` | `timestamp with time zone` | NO | - | - | - |
| `direction` | `character varying(16)` | NO | - | - | - |
| `external_id` | `character varying(64)` | NO | - | UNIQUE | - |
| `source` | `character varying(32)` | YES | `'biometric'::character varying` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `attendance_punches_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `attendance_punches_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX attendance_punches_pkey ON public.attendance_punches USING btree (id)` |
| `idx_punches_company_time` | `btree` | NO | NO | `company_id`, `punch_time` | `CREATE INDEX idx_punches_company_time ON public.attendance_punches USING btree (company_id, punch_time)` |
| `idx_punches_employee` | `btree` | NO | NO | `employee_id` | `CREATE INDEX idx_punches_employee ON public.attendance_punches USING btree (employee_id)` |
| `uq_punches_external_id` | `btree` | YES | NO | `external_id` | `CREATE UNIQUE INDEX uq_punches_external_id ON public.attendance_punches USING btree (external_id)` |

---

### attendance_sync_audit_logs
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `10` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('attendance_sync_audit_logs_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | NO | `1` | - | - |
| `device_id` | `character varying(64)` | NO | - | - | - |
| `batch_size` | `bigint` | YES | - | - | - |
| `accepted_count` | `bigint` | YES | - | - | - |
| `duplicate_count` | `bigint` | YES | - | - | - |
| `failed_count` | `bigint` | YES | - | - | - |
| `ip_address` | `character varying(64)` | YES | - | - | - |
| `user_agent` | `character varying(255)` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `attendance_sync_audit_logs_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `attendance_sync_audit_logs_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX attendance_sync_audit_logs_pkey ON public.attendance_sync_audit_logs USING btree (id)` |
| `idx_audit_company_time` | `btree` | NO | NO | `company_id`, `created_at` | `CREATE INDEX idx_audit_company_time ON public.attendance_sync_audit_logs USING btree (company_id, created_at)` |

---

### attendances
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `20` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('attendances_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `user_id` | `bigint` | YES | - | **FK** &rarr; `users.id` | - |
| `shift_id` | `bigint` | YES | - | **FK** &rarr; `employee_shifts.id` | - |
| `date` | `timestamp with time zone` | NO | - | - | - |
| `first_in` | `timestamp with time zone` | YES | - | - | - |
| `last_out` | `timestamp with time zone` | YES | - | - | - |
| `late_in` | `bigint` | YES | - | - | - |
| `early_out` | `bigint` | YES | - | - | - |
| `total_work_hrs` | `bigint` | YES | - | - | - |
| `break_hrs` | `bigint` | YES | - | - | - |
| `actual_work_hrs` | `bigint` | YES | - | - | - |
| `work_hrs_in_shift` | `bigint` | YES | - | - | - |
| `shortfall_hrs` | `bigint` | YES | - | - | - |
| `excess_hrs` | `bigint` | YES | - | - | - |
| `web_login` | `boolean` | YES | - | - | - |
| `swipe` | `boolean` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `attendances_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_attendances_branch` | `branch_id` | `public.branches`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_attendances_company` | `company_id` | `public.companies`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_attendances_shift` | `shift_id` | `public.employee_shifts`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_attendances_user` | `user_id` | `public.users`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `attendances_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX attendances_pkey ON public.attendances USING btree (id)` |

---

### basic_rehire_infos
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `20` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('basic_rehire_infos_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_no` | `text` | YES | - | - | - |
| `name` | `text` | YES | - | - | - |
| `date_of_birth` | `timestamp with time zone` | YES | - | - | - |
| `aadhar_number` | `text` | YES | - | - | - |
| `gender` | `text` | YES | - | - | - |
| `reporting_manager` | `text` | YES | - | - | - |
| `status` | `text` | YES | - | - | - |
| `date_of_joining` | `timestamp with time zone` | YES | - | - | - |
| `referred_by` | `text` | YES | - | - | - |
| `probation_period` | `bigint` | YES | `180` | - | - |
| `confirmation_date` | `timestamp with time zone` | YES | - | - | - |
| `email` | `text` | YES | - | - | - |
| `mobile_number` | `text` | YES | - | - | - |
| `emergency_contact_name` | `text` | YES | - | - | - |
| `emergency_contact_no` | `text` | YES | - | - | - |
| `fathers_name` | `text` | YES | - | - | - |
| `spouse_name` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `basic_rehire_infos_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `basic_rehire_infos_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX basic_rehire_infos_pkey ON public.basic_rehire_infos USING btree (id)` |

---

### branch_logins
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `10` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('branch_logins_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `branch_id` | `bigint` | NO | - | **FK** &rarr; `branches.id`, UNIQUE | - |
| `category_id` | `bigint` | NO | - | **FK** &rarr; `categories.id` | - |
| `email` | `text` | NO | - | UNIQUE | - |
| `password` | `text` | NO | - | - | - |
| `role_id` | `bigint` | YES | - | **FK** &rarr; `roles.id` | - |
| `is_active` | `boolean` | YES | `false` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |

**Primary Key:** `branch_logins_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_branch_logins_branch` | `branch_id` | `public.branches`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_branch_logins_category` | `category_id` | `public.categories`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_branch_logins_company` | `company_id` | `public.companies`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_branch_logins_role` | `role_id` | `public.roles`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Unique Constraints
| Constraint Name | Columns |
| :--- | :--- |
| `uni_branch_logins_branch_id` | `branch_id` |
| `uni_branch_logins_email` | `email` |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `branch_logins_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX branch_logins_pkey ON public.branch_logins USING btree (id)` |
| `uni_branch_logins_branch_id` | `btree` | YES | NO | `branch_id` | `CREATE UNIQUE INDEX uni_branch_logins_branch_id ON public.branch_logins USING btree (branch_id)` |
| `uni_branch_logins_email` | `btree` | YES | NO | `email` | `CREATE UNIQUE INDEX uni_branch_logins_email ON public.branch_logins USING btree (email)` |

---

### branches
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `29` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('branches_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | NO | - | - | - |
| `branch_name` | `character varying(100)` | NO | - | - | - |
| `type` | `character varying(50)` | YES | - | - | - |
| `address` | `character varying(255)` | YES | - | - | - |
| `city` | `character varying(100)` | YES | - | - | - |
| `state` | `character varying(100)` | YES | - | - | - |
| `country` | `character varying(100)` | YES | - | - | - |
| `zip_code` | `character varying(20)` | YES | - | - | - |
| `admin_name` | `character varying(100)` | YES | - | - | - |
| `admin_email` | `character varying(100)` | YES | - | - | - |
| `admin_phone_no` | `character varying(20)` | YES | - | - | - |
| `registration_number` | `character varying(100)` | YES | - | - | - |
| `registration_date` | `text` | YES | - | - | - |
| `poc_name` | `character varying(100)` | YES | - | - | - |
| `poc_email` | `character varying(100)` | YES | - | - | - |
| `poc_phone` | `character varying(20)` | YES | - | - | - |
| `official_email` | `character varying(100)` | YES | - | - | - |
| `official_phone` | `character varying(20)` | YES | - | - | - |
| `website_url` | `character varying(255)` | YES | - | - | - |
| `industry_type` | `character varying(100)` | YES | - | - | - |
| `business_hours` | `character varying(100)` | YES | - | - | - |
| `time_zone` | `character varying(50)` | YES | - | - | - |
| `language` | `character varying(20)` | YES | - | - | - |
| `currency` | `character varying(20)` | YES | - | - | - |
| `status` | `text` | YES | `'active'::text` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `deleted_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `branches_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `branches_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX branches_pkey ON public.branches USING btree (id)` |
| `idx_branches_deleted_at` | `btree` | NO | NO | `deleted_at` | `CREATE INDEX idx_branches_deleted_at ON public.branches USING btree (deleted_at)` |

---

### bulk_import_logs
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `12` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('bulk_import_logs_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | NO | - | - | - |
| `user_id` | `bigint` | NO | - | - | - |
| `file_name` | `character varying(255)` | YES | - | - | - |
| `total_rows` | `bigint` | YES | - | - | - |
| `valid_rows` | `bigint` | YES | - | - | - |
| `error_rows` | `bigint` | YES | - | - | - |
| `created_rows` | `bigint` | YES | - | - | - |
| `failed_rows` | `bigint` | YES | - | - | - |
| `status` | `character varying(20)` | YES | `'completed'::character varying` | - | - |
| `errors` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `bulk_import_logs_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `bulk_import_logs_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX bulk_import_logs_pkey ON public.bulk_import_logs USING btree (id)` |

---

### categories
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `6` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('categories_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `category_name` | `character varying(100)` | NO | - | - | - |
| `category_code` | `character varying(100)` | NO | - | - | - |
| `status` | `character varying(50)` | YES | `'active'::character varying` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `categories_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `categories_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX categories_pkey ON public.categories USING btree (id)` |

---

### companies
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `5` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('companies_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `name` | `text` | NO | - | UNIQUE | - |
| `size` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `companies_pkey` (`id`)

#### Unique Constraints
| Constraint Name | Columns |
| :--- | :--- |
| `uni_companies_name` | `name` |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `companies_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX companies_pkey ON public.companies USING btree (id)` |
| `uni_companies_name` | `btree` | YES | NO | `name` | `CREATE UNIQUE INDEX uni_companies_name ON public.companies USING btree (name)` |

---

### company_infos
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `34` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('company_infos_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | NO | - | **FK** &rarr; `companies.id`, UNIQUE | - |
| `name` | `text` | NO | - | - | - |
| `type` | `text` | NO | - | - | - |
| `address` | `text` | NO | - | - | - |
| `city` | `text` | NO | - | - | - |
| `state` | `text` | NO | - | - | - |
| `country` | `text` | NO | - | - | - |
| `official_email` | `text` | NO | - | - | - |
| `official_telephone` | `text` | NO | - | - | - |
| `registration_number` | `text` | NO | - | UNIQUE | - |
| `registration_date` | `text` | NO | - | - | - |
| `ceo_name` | `text` | NO | - | - | - |
| `ceo_email` | `text` | NO | - | - | - |
| `ceo_phone` | `text` | NO | - | - | - |
| `point_of_contact_name` | `text` | NO | - | - | - |
| `point_of_contact_email` | `text` | NO | - | - | - |
| `point_of_contact_phone` | `text` | NO | - | - | - |
| `website_url` | `text` | YES | - | - | - |
| `industry_type` | `text` | NO | - | - | - |
| `business_hours` | `text` | YES | - | - | - |
| `time_zone` | `character varying(50)` | YES | - | - | - |
| `language` | `text` | NO | - | - | - |
| `currency` | `text` | NO | - | - | - |
| `is_approved` | `boolean` | YES | `false` | - | - |
| `status` | `text` | YES | `'pending'::text` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `deleted_at` | `timestamp with time zone` | YES | - | - | - |
| `logo` | `text` | YES | - | - | - |
| `parent_company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `zip_code` | `text` | YES | - | - | - |
| `size` | `character varying(50)` | YES | - | - | - |
| `allow_restricted_holiday` | `boolean` | YES | `false` | - | - |

**Primary Key:** `company_infos_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_company_infos_company` | `company_id` | `public.companies`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_parent_company` | `parent_company_id` | `public.companies`(`id`) | `SET NULL` | `NO ACTION` | NOT DEFERRABLE |

#### Unique Constraints
| Constraint Name | Columns |
| :--- | :--- |
| `uni_company_infos_registration_number` | `registration_number` |
| `unique_company_id` | `company_id` |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `company_infos_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX company_infos_pkey ON public.company_infos USING btree (id)` |
| `idx_company_infos_deleted_at` | `btree` | NO | NO | `deleted_at` | `CREATE INDEX idx_company_infos_deleted_at ON public.company_infos USING btree (deleted_at)` |
| `uni_company_infos_registration_number` | `btree` | YES | NO | `registration_number` | `CREATE UNIQUE INDEX uni_company_infos_registration_number ON public.company_infos USING btree (registration_number)` |
| `unique_company_id` | `btree` | YES | NO | `company_id` | `CREATE UNIQUE INDEX unique_company_id ON public.company_infos USING btree (company_id)` |

---

### company_policies
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `12` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('company_policies_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `title` | `character varying(255)` | NO | - | - | - |
| `description` | `text` | YES | - | - | - |
| `category_id` | `bigint` | YES | - | **FK** &rarr; `policy_categories.id` | - |
| `file_path` | `character varying(500)` | NO | - | - | - |
| `is_enabled` | `boolean` | YES | `false` | - | - |
| `requires_acknowledgment` | `boolean` | YES | `true` | - | - |
| `effective_date` | `timestamp with time zone` | YES | - | - | - |
| `company_id` | `bigint` | NO | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `deleted_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `company_policies_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_company_policies_category` | `category_id` | `public.policy_categories`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `company_policies_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX company_policies_pkey ON public.company_policies USING btree (id)` |
| `idx_company_policies_deleted_at` | `btree` | NO | NO | `deleted_at` | `CREATE INDEX idx_company_policies_deleted_at ON public.company_policies USING btree (deleted_at)` |

---

### countries
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `4` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | - | **PK** | - |
| `name` | `character varying(75)` | NO | - | - | - |
| `tel_code` | `integer` | NO | - | - | - |
| `code` | `character(2)` | NO | - | UNIQUE | - |

**Primary Key:** `countries_pkey` (`id`)

#### Unique Constraints
| Constraint Name | Columns |
| :--- | :--- |
| `countries_code_key` | `code` |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `countries_code_key` | `btree` | YES | NO | `code` | `CREATE UNIQUE INDEX countries_code_key ON public.countries USING btree (code)` |
| `countries_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX countries_pkey ON public.countries USING btree (id)` |

---

### ctc_templates
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `11` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('ctc_templates_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | NO | - | - | - |
| `name` | `character varying(50)` | NO | - | - | - |
| `type` | `character varying(20)` | NO | - | - | - |
| `designation_id` | `bigint` | YES | - | **FK** &rarr; `designations.id` | - |
| `structure_id` | `bigint` | NO | - | **FK** &rarr; `salary_structures.id` | - |
| `min_ctc` | `numeric(15,2)` | YES | - | - | - |
| `max_ctc` | `numeric(15,2)` | YES | - | - | - |
| `is_active` | `boolean` | YES | `true` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `ctc_templates_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_ctc_templates_designation` | `designation_id` | `public.designations`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_ctc_templates_structure` | `structure_id` | `public.salary_structures`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `ctc_templates_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX ctc_templates_pkey ON public.ctc_templates USING btree (id)` |
| `idx_template_name` | `btree` | YES | NO | `company_id`, `name` | `CREATE UNIQUE INDEX idx_template_name ON public.ctc_templates USING btree (company_id, name)` |

---

### daily_quotes
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `5` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('daily_quotes_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `text` | `text` | NO | - | - | - |
| `author` | `character varying(100)` | YES | - | - | - |
| `date` | `timestamp with time zone` | YES | - | UNIQUE | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `daily_quotes_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `daily_quotes_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX daily_quotes_pkey ON public.daily_quotes USING btree (id)` |
| `idx_daily_quotes_date` | `btree` | YES | NO | `date` | `CREATE UNIQUE INDEX idx_daily_quotes_date ON public.daily_quotes USING btree (date)` |

---

### departments
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `14` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `integer` | NO | `nextval('departments_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `name` | `text` | YES | - | - | - |
| `total_members` | `bigint` | YES | - | - | - |
| `status` | `text` | YES | - | - | - |
| `created_at` | `timestamp without time zone` | YES | - | - | - |
| `updated_at` | `timestamp without time zone` | YES | - | - | - |
| `deleted_at` | `timestamp with time zone` | YES | - | - | - |
| `department_id` | `character varying(255)` | YES | - | - | - |
| `manager_name` | `character varying(100)` | YES | - | - | - |
| `manager_email` | `character varying(100)` | YES | - | - | - |
| `manager_id` | `text` | YES | - | - | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `sub_company_id` | `bigint` | YES | - | - | - |

**Primary Key:** `departments_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_departments_branch` | `branch_id` | `public.branches`(`id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |
| `fk_departments_company` | `company_id` | `public.companies`(`id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `departments_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX departments_pkey ON public.departments USING btree (id)` |
| `idx_departments_deleted_at` | `btree` | NO | NO | `deleted_at` | `CREATE INDEX idx_departments_deleted_at ON public.departments USING btree (deleted_at)` |

---

### designations
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `13` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('designations_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `name` | `character varying(255)` | NO | - | - | - |
| `department_id` | `character varying(255)` | NO | - | - | - |
| `total_members` | `bigint` | YES | `0` | - | - |
| `manager_name` | `character varying(100)` | YES | - | - | - |
| `manager_id` | `text` | YES | - | - | - |
| `manager_email` | `character varying(100)` | YES | - | - | - |
| `status` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `parent_designation_id` | `bigint` | YES | - | **FK** &rarr; `designations.id` | - |

**Primary Key:** `designations_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_designations_branch` | `branch_id` | `public.branches`(`id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |
| `fk_designations_child_designations` | `parent_designation_id` | `public.designations`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_designations_company` | `company_id` | `public.companies`(`id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `designations_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX designations_pkey ON public.designations USING btree (id)` |

---

### email_logs
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `5` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('email_logs_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `character varying(50)` | NO | - | - | - |
| `email_type` | `character varying(50)` | NO | - | - | - |
| `sent_date` | `date` | NO | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `email_logs_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `email_logs_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX email_logs_pkey ON public.email_logs USING btree (id)` |
| `idx_email_unique` | `btree` | YES | NO | `employee_id`, `email_type`, `sent_date` | `CREATE UNIQUE INDEX idx_email_unique ON public.email_logs USING btree (employee_id, email_type, sent_date)` |

---

### email_otps
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `7` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('email_otps_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `email` | `text` | YES | - | - | - |
| `user_id` | `bigint` | YES | - | - | - |
| `category_id` | `bigint` | YES | - | **FK** &rarr; `categories.id` | - |
| `otp` | `text` | YES | - | - | - |
| `expires_at` | `timestamp with time zone` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `email_otps_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_email_otps_category` | `category_id` | `public.categories`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `email_otps_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX email_otps_pkey ON public.email_otps USING btree (id)` |

---

### employee_addresses
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `10` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_addresses_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | NO | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `address_type` | `text` | YES | - | - | - |
| `street` | `text` | YES | - | - | - |
| `city` | `text` | YES | - | - | - |
| `state` | `text` | YES | - | - | - |
| `country` | `text` | YES | - | - | - |
| `pin_code` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `employee_addresses_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_employee_profiles_employee_addresses` | `employee_id` | `public.employee_profiles`(`employee_id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_addresses_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_addresses_pkey ON public.employee_addresses USING btree (id)` |

---

### employee_code_history
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `7` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `integer` | NO | `nextval('employee_code_history_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `character varying(255)` | NO | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `old_code` | `character varying(50)` | YES | - | - | - |
| `new_code` | `character varying(50)` | NO | - | - | - |
| `reason` | `text` | NO | - | - | - |
| `changed_by` | `bigint` | YES | - | **FK** &rarr; `users.id` | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `employee_code_history_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_employee_code_history_user` | `changed_by` | `public.users`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_history_employee` | `employee_id` | `public.employee_profiles`(`employee_id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |
| `fk_history_user` | `changed_by` | `public.users`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_code_history_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_code_history_pkey ON public.employee_code_history USING btree (id)` |
| `idx_employee_code_history_employee_id` | `btree` | NO | NO | `employee_id` | `CREATE INDEX idx_employee_code_history_employee_id ON public.employee_code_history USING btree (employee_id)` |

---

### employee_document_activities
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `7` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_document_activities_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `document_file_id` | `bigint` | NO | - | - | - |
| `employee_id` | `character varying(50)` | NO | - | - | - |
| `action` | `character varying(30)` | NO | - | - | - |
| `details` | `text` | YES | - | - | - |
| `actor_user_id` | `bigint` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `employee_document_activities_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_document_activities_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_document_activities_pkey ON public.employee_document_activities USING btree (id)` |
| `idx_employee_document_activities_actor_user_id` | `btree` | NO | NO | `actor_user_id` | `CREATE INDEX idx_employee_document_activities_actor_user_id ON public.employee_document_activities USING btree (actor_user_id)` |
| `idx_employee_document_activities_document_file_id` | `btree` | NO | NO | `document_file_id` | `CREATE INDEX idx_employee_document_activities_document_file_id ON public.employee_document_activities USING btree (document_file_id)` |
| `idx_employee_document_activities_employee_id` | `btree` | NO | NO | `employee_id` | `CREATE INDEX idx_employee_document_activities_employee_id ON public.employee_document_activities USING btree (employee_id)` |

---

### employee_document_categories
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `7` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_document_categories_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `name` | `character varying(100)` | NO | - | - | - |
| `description` | `character varying(255)` | YES | - | - | - |
| `sort_order` | `bigint` | YES | `0` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `deleted_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `employee_document_categories_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_document_categories_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_document_categories_pkey ON public.employee_document_categories USING btree (id)` |
| `idx_employee_document_categories_deleted_at` | `btree` | NO | NO | `deleted_at` | `CREATE INDEX idx_employee_document_categories_deleted_at ON public.employee_document_categories USING btree (deleted_at)` |

---

### employee_document_files
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `19` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_document_files_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `character varying(50)` | NO | - | - | - |
| `document_type_id` | `bigint` | NO | - | **FK** &rarr; `employee_document_types.id` | - |
| `document_name` | `character varying(255)` | NO | - | - | - |
| `file_name` | `character varying(255)` | NO | - | - | - |
| `file_path` | `character varying(500)` | NO | - | - | - |
| `file_size` | `bigint` | YES | - | - | - |
| `mime_type` | `character varying(100)` | YES | - | - | - |
| `status` | `character varying(20)` | YES | `'pending'::character varying` | - | - |
| `uploaded_by` | `bigint` | YES | - | - | - |
| `verified_by` | `bigint` | YES | - | - | - |
| `verified_at` | `timestamp with time zone` | YES | - | - | - |
| `remarks` | `character varying(500)` | YES | - | - | - |
| `rejection_reason` | `character varying(500)` | YES | - | - | - |
| `issue_date` | `timestamp with time zone` | YES | - | - | - |
| `expiry_date` | `timestamp with time zone` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `deleted_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `employee_document_files_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_employee_document_files_document_type` | `document_type_id` | `public.employee_document_types`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_document_files_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_document_files_pkey ON public.employee_document_files USING btree (id)` |
| `idx_employee_document_files_deleted_at` | `btree` | NO | NO | `deleted_at` | `CREATE INDEX idx_employee_document_files_deleted_at ON public.employee_document_files USING btree (deleted_at)` |
| `idx_employee_document_files_document_type_id` | `btree` | NO | NO | `document_type_id` | `CREATE INDEX idx_employee_document_files_document_type_id ON public.employee_document_files USING btree (document_type_id)` |
| `idx_employee_document_files_employee_id` | `btree` | NO | NO | `employee_id` | `CREATE INDEX idx_employee_document_files_employee_id ON public.employee_document_files USING btree (employee_id)` |
| `idx_employee_document_files_uploaded_by` | `btree` | NO | NO | `uploaded_by` | `CREATE INDEX idx_employee_document_files_uploaded_by ON public.employee_document_files USING btree (uploaded_by)` |
| `idx_employee_document_files_verified_by` | `btree` | NO | NO | `verified_by` | `CREATE INDEX idx_employee_document_files_verified_by ON public.employee_document_files USING btree (verified_by)` |

---

### employee_document_types
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `8` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_document_types_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `category_id` | `bigint` | NO | - | **FK** &rarr; `employee_document_categories.id` | - |
| `name` | `character varying(100)` | NO | - | - | - |
| `required` | `boolean` | YES | `false` | - | - |
| `sort_order` | `bigint` | YES | `0` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `deleted_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `employee_document_types_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_employee_document_types_category` | `category_id` | `public.employee_document_categories`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_document_types_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_document_types_pkey ON public.employee_document_types USING btree (id)` |
| `idx_employee_document_types_category_id` | `btree` | NO | NO | `category_id` | `CREATE INDEX idx_employee_document_types_category_id ON public.employee_document_types USING btree (category_id)` |
| `idx_employee_document_types_deleted_at` | `btree` | NO | NO | `deleted_at` | `CREATE INDEX idx_employee_document_types_deleted_at ON public.employee_document_types USING btree (deleted_at)` |

---

### employee_documents
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `14` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_documents_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | YES | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `resume_file_name` | `text` | YES | - | - | - |
| `resume_file_path` | `text` | YES | - | - | - |
| `pan_or_aadhaar_file_name` | `text` | YES | - | - | - |
| `pan_or_aadhaar_file_path` | `text` | YES | - | - | - |
| `educatuion_cert_file_name` | `text` | YES | - | - | - |
| `educatuion_cert_file_path` | `text` | YES | - | - | - |
| `experience_letter_file_name` | `text` | YES | - | - | - |
| `experience_letter_file_path` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `education_cert_file_name` | `text` | YES | - | - | - |
| `education_cert_file_path` | `text` | YES | - | - | - |

**Primary Key:** `employee_documents_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_employee_profiles_employee_documents` | `employee_id` | `public.employee_profiles`(`employee_id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_documents_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_documents_pkey ON public.employee_documents USING btree (id)` |

---

### employee_educations
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `11` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_educations_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | NO | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `highest_qualification` | `text` | YES | - | - | - |
| `institute` | `text` | YES | - | - | - |
| `duration` | `text` | YES | - | - | - |
| `year_of_passing` | `bigint` | YES | - | - | - |
| `grade_percentage` | `text` | YES | - | - | - |
| `additional_certifications` | `text` | YES | - | - | - |
| `specialization` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `employee_educations_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_employee_profiles_employee_educations` | `employee_id` | `public.employee_profiles`(`employee_id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_educations_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_educations_pkey ON public.employee_educations USING btree (id)` |

---

### employee_family_members
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `13` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_family_members_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | NO | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `name` | `text` | YES | - | - | - |
| `relation` | `text` | YES | - | - | - |
| `dob` | `timestamp with time zone` | YES | - | - | - |
| `blood_group` | `text` | YES | - | - | - |
| `nationality` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `occupation` | `text` | YES | - | - | - |
| `phone_number` | `text` | YES | - | - | - |
| `relation_type` | `text` | YES | - | - | - |
| `gender` | `text` | YES | - | - | - |

**Primary Key:** `employee_family_members_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_employee_profiles_employee_family_members` | `employee_id` | `public.employee_profiles`(`employee_id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_family_members_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_family_members_pkey ON public.employee_family_members USING btree (id)` |

---

### employee_insurance_enrollments
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `8` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_insurance_enrollments_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `bigint` | NO | - | - | - |
| `company_id` | `bigint` | NO | - | - | - |
| `policy_type_id` | `bigint` | NO | - | - | - |
| `status` | `character varying(50)` | YES | `'Pending'::character varying` | - | - |
| `custom_data` | `jsonb` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `employee_insurance_enrollments_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_insurance_enrollments_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_insurance_enrollments_pkey ON public.employee_insurance_enrollments USING btree (id)` |
| `idx_employee_insurance_enrollments_company_id` | `btree` | NO | NO | `company_id` | `CREATE INDEX idx_employee_insurance_enrollments_company_id ON public.employee_insurance_enrollments USING btree (company_id)` |
| `uq_emp_policy` | `btree` | YES | NO | `employee_id`, `policy_type_id` | `CREATE UNIQUE INDEX uq_emp_policy ON public.employee_insurance_enrollments USING btree (employee_id, policy_type_id)` |

---

### employee_monthly_summaries
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `10` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_monthly_summaries_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | YES | - | - | - |
| `month` | `bigint` | YES | - | - | - |
| `year` | `bigint` | YES | - | - | - |
| `total_work_hrs` | `numeric` | YES | - | - | - |
| `total_actual_work_hrs` | `numeric` | YES | - | - | - |
| `total_break_hrs` | `numeric` | YES | - | - | - |
| `total_excess_hrs` | `numeric` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `employee_monthly_summaries_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_monthly_summaries_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_monthly_summaries_pkey ON public.employee_monthly_summaries USING btree (id)` |
| `idx_emp_month_year` | `btree` | YES | NO | `employee_id`, `month`, `year` | `CREATE UNIQUE INDEX idx_emp_month_year ON public.employee_monthly_summaries USING btree (employee_id, month, year)` |

---

### employee_number_series
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `8` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `integer` | NO | `nextval('employee_number_series_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `name` | `character varying(100)` | NO | - | - | - |
| `prefix` | `character varying(10)` | NO | - | UNIQUE | - |
| `current_sequence` | `integer` | YES | `0` | - | - |
| `is_manual` | `boolean` | YES | `false` | - | - |
| `company_id` | `bigint` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `employee_number_series_pkey` (`id`)

#### Unique Constraints
| Constraint Name | Columns |
| :--- | :--- |
| `employee_number_series_prefix_key` | `prefix` |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_number_series_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_number_series_pkey ON public.employee_number_series USING btree (id)` |
| `employee_number_series_prefix_key` | `btree` | YES | NO | `prefix` | `CREATE UNIQUE INDEX employee_number_series_prefix_key ON public.employee_number_series USING btree (prefix)` |

---

### employee_off_boardings
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `20` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_off_boardings_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_no` | `text` | YES | - | - | - |
| `employee_name` | `text` | YES | - | - | - |
| `offboarding_type` | `text` | YES | - | - | - |
| `initiated_by_user` | `text` | YES | - | - | - |
| `effective_offboarding_date` | `timestamp with time zone` | YES | - | - | - |
| `reporting_manager` | `text` | YES | - | - | - |
| `department` | `text` | YES | - | - | - |
| `designation` | `text` | YES | - | - | - |
| `reason_for_offboarding` | `text` | YES | - | - | - |
| `supporting_document` | `text` | YES | - | - | - |
| `notice_period_served` | `text` | YES | - | - | - |
| `notice_months` | `bigint` | YES | - | - | - |
| `notice_period_from_date` | `timestamp with time zone` | YES | - | - | - |
| `notice_period_to_date` | `timestamp with time zone` | YES | - | - | - |
| `rehire_eligibility` | `text` | YES | - | - | - |
| `rehire_remarks` | `text` | YES | - | - | - |
| `offboarding_status` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `employee_off_boardings_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_off_boardings_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_off_boardings_pkey ON public.employee_off_boardings USING btree (id)` |

---

### employee_permissions
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `11` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_permissions_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | YES | - | - | - |
| `branch_id` | `bigint` | YES | - | - | - |
| `employee_id` | `text` | NO | - | - | - |
| `permission_type_id` | `bigint` | NO | - | **FK** &rarr; `permission_types.id` | - |
| `balance_hours_before` | `bigint` | YES | - | - | - |
| `balance_hours_after` | `numeric` | YES | - | - | - |
| `count_before` | `bigint` | YES | - | - | - |
| `count_after` | `bigint` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `employee_permissions_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_employee_permissions_permission_type` | `permission_type_id` | `public.permission_types`(`id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_permissions_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_permissions_pkey ON public.employee_permissions USING btree (id)` |
| `idx_emp_perm` | `btree` | YES | NO | `employee_id`, `permission_type_id` | `CREATE UNIQUE INDEX idx_emp_perm ON public.employee_permissions USING btree (employee_id, permission_type_id)` |

---

### employee_personal_details
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `17` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_personal_details_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | NO | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `gender` | `text` | YES | - | - | - |
| `blood_group` | `text` | YES | - | - | - |
| `marital_status` | `text` | YES | - | - | - |
| `place_of_birth` | `text` | YES | - | - | - |
| `religion` | `text` | YES | - | - | - |
| `date_of_birth` | `timestamp with time zone` | YES | - | - | - |
| `marriage_date` | `timestamp with time zone` | YES | - | - | - |
| `residential_status` | `text` | YES | - | - | - |
| `physically_challenged` | `text` | YES | - | - | - |
| `nationality` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `age` | `bigint` | YES | - | - | - |
| `height` | `text` | YES | - | - | - |
| `weight` | `text` | YES | - | - | - |

**Primary Key:** `employee_personal_details_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_employee_personal_details_employee_profile` | `employee_id` | `public.employee_profiles`(`employee_id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |
| `fk_employee_profiles_personal_details` | `employee_id` | `public.employee_profiles`(`employee_id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_personal_details_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_personal_details_pkey ON public.employee_personal_details USING btree (id)` |
| `idx_employee_personal_details_employee_id` | `btree` | NO | NO | `employee_id` | `CREATE INDEX idx_employee_personal_details_employee_id ON public.employee_personal_details USING btree (employee_id)` |

---

### employee_positions
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `12` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `employee_no` | `text` | YES | - | - | - |
| `division` | `text` | YES | - | - | - |
| `cost_center` | `text` | YES | - | - | - |
| `grade` | `text` | YES | - | - | - |
| `designation` | `text` | YES | - | - | - |
| `location` | `text` | YES | - | - | - |
| `department` | `text` | YES | - | - | - |
| `company` | `text` | YES | - | - | - |
| `web_sign_in` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `shift_id` | `bigint` | YES | - | - | - |

---

### employee_profiles
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `26` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_profiles_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | YES | - | UNIQUE | - |
| `first_name` | `text` | YES | - | - | - |
| `last_name` | `text` | YES | - | - | - |
| `location` | `text` | YES | - | - | - |
| `mobile_number` | `text` | YES | - | - | - |
| `company_email` | `text` | YES | - | - | - |
| `personal_email` | `text` | YES | - | - | - |
| `profile_photo` | `text` | YES | - | - | - |
| `is_profile_complete` | `boolean` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `deleted_at` | `timestamp without time zone` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `created_by` | `bigint` | YES | - | - | - |
| `created_by_type` | `text` | YES | - | - | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `nick_name` | `text` | YES | - | - | - |
| `wish_me_on` | `timestamp with time zone` | YES | - | - | - |
| `biography` | `text` | YES | - | - | - |
| `linked_in` | `character varying(255)` | YES | - | - | - |
| `git_hub` | `character varying(255)` | YES | - | - | - |
| `status` | `character varying(20)` | YES | `'pending'::character varying` | - | - |
| `is_off_boarded` | `boolean` | YES | - | - | - |
| `offboarded_type` | `text` | YES | - | - | - |
| `branch_location` | `text` | YES | - | - | - |

**Primary Key:** `employee_profiles_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_employee_profiles_branch` | `branch_id` | `public.branches`(`id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |
| `fk_employee_profiles_company` | `company_id` | `public.companies`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |

#### Unique Constraints
| Constraint Name | Columns |
| :--- | :--- |
| `uni_employee_profiles_employee_id` | `employee_id` |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_profiles_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_profiles_pkey ON public.employee_profiles USING btree (id)` |
| `idx_employee_name` | `gin` | NO | NO | `first_name`, `last_name` | `CREATE INDEX idx_employee_name ON public.employee_profiles USING gin (first_name gin_trgm_ops, last_name gin_trgm_ops)` |
| `idx_employee_profiles_company` | `btree` | NO | NO | `company_id` | `CREATE INDEX idx_employee_profiles_company ON public.employee_profiles USING btree (company_id) WHERE (deleted_at IS NULL)` |
| `idx_employee_profiles_deleted_at` | `btree` | NO | NO | `deleted_at` | `CREATE INDEX idx_employee_profiles_deleted_at ON public.employee_profiles USING btree (deleted_at)` |
| `uni_employee_profiles_employee_id` | `btree` | YES | NO | `employee_id` | `CREATE UNIQUE INDEX uni_employee_profiles_employee_id ON public.employee_profiles USING btree (employee_id)` |

---

### employee_salaries
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `11` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `integer` | NO | `nextval('employee_salaries_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `bigint` | NO | - | UNIQUE | - |
| `company_id` | `bigint` | NO | - | - | - |
| `structure_id` | `bigint` | NO | - | - | - |
| `template_id` | `bigint` | NO | - | - | - |
| `annual_ctc` | `numeric(15,2)` | NO | - | - | - |
| `effective_date` | `date` | NO | - | - | - |
| `is_active` | `boolean` | YES | `true` | - | - |
| `revision_id` | `bigint` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | `CURRENT_TIMESTAMP` | - | - |
| `updated_at` | `timestamp with time zone` | YES | `CURRENT_TIMESTAMP` | - | - |

**Primary Key:** `employee_salaries_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_salaries_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_salaries_pkey ON public.employee_salaries USING btree (id)` |
| `idx_emp_active_salary` | `btree` | YES | NO | `employee_id` | `CREATE UNIQUE INDEX idx_emp_active_salary ON public.employee_salaries USING btree (employee_id)` |

---

### employee_separations
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `19` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_separations_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_no` | `text` | YES | - | - | - |
| `employee_name` | `text` | YES | - | - | - |
| `separation_type` | `text` | YES | - | - | - |
| `initiated_by_role` | `text` | YES | - | - | - |
| `initiated_by_user` | `text` | YES | - | - | - |
| `initiation_date` | `timestamp with time zone` | YES | - | - | - |
| `effective_separation_date` | `timestamp with time zone` | YES | - | - | - |
| `reporting_manager` | `text` | YES | - | - | - |
| `department` | `text` | YES | - | - | - |
| `designation` | `text` | YES | - | - | - |
| `reason_for_separation` | `text` | YES | - | - | - |
| `supporting_document` | `text` | YES | - | - | - |
| `notice_period_served` | `text` | YES | - | - | - |
| `rehire_eligibility` | `text` | YES | - | - | - |
| `rehire_remarks` | `text` | YES | - | - | - |
| `separation_status` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `employee_separations_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_separations_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_separations_pkey ON public.employee_separations USING btree (id)` |

---

### employee_shifts
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `17` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_shifts_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `shift_name` | `character varying(100)` | NO | - | - | - |
| `from_time` | `text` | NO | - | - | - |
| `to_time` | `text` | NO | - | - | - |
| `week_off` | `text` | YES | - | - | - |
| `status` | `text` | YES | `'Active'::text` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `grace_time` | `bigint` | YES | - | - | - |
| `morning_break_from` | `text` | YES | - | - | - |
| `morning_break_to` | `text` | YES | - | - | - |
| `lunch_break_from` | `text` | YES | - | - | - |
| `lunch_break_to` | `text` | YES | - | - | - |
| `evening_break_from` | `text` | YES | - | - | - |
| `evening_break_to` | `text` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |

**Primary Key:** `employee_shifts_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_employee_shifts_branch` | `branch_id` | `public.branches`(`id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |
| `fk_employee_shifts_company` | `company_id` | `public.companies`(`id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_shifts_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_shifts_pkey ON public.employee_shifts USING btree (id)` |

---

### employee_statutory_and_bank_details
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `26` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_statutory_and_bank_details_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | NO | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `pf_number` | `text` | YES | - | - | - |
| `uan_number` | `text` | YES | - | - | - |
| `aadhar_number` | `text` | YES | - | - | - |
| `pan_number` | `text` | YES | - | - | - |
| `bank_name` | `text` | YES | - | - | - |
| `account_number` | `text` | YES | - | - | - |
| `ifsc_code` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `bank_branch` | `text` | YES | - | - | - |
| `account_type` | `text` | YES | - | - | - |
| `payment_type` | `text` | YES | - | - | - |
| `pf_join_date` | `timestamp with time zone` | YES | - | - | - |
| `is_existing_member_of_eps` | `boolean` | YES | - | - | - |
| `allow_epf_excess_contribution` | `boolean` | YES | - | - | - |
| `allow_eps_excess_contribution` | `boolean` | YES | - | - | - |
| `kyc_status` | `text` | YES | - | - | - |
| `kyc_document` | `text` | YES | - | - | - |
| `document_number` | `text` | YES | - | - | - |
| `name_in_document` | `text` | YES | - | - | - |
| `nominee_name` | `text` | YES | - | - | - |
| `nominee_relation` | `text` | YES | - | - | - |
| `nominee_dob` | `timestamp with time zone` | YES | - | - | - |
| `nominee_share_percentage` | `text` | YES | - | - | - |

**Primary Key:** `employee_statutory_and_bank_details_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_employee_profiles_employee_statutory_and_bank_details` | `employee_id` | `public.employee_profiles`(`employee_id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_statutory_and_bank_details_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_statutory_and_bank_details_pkey ON public.employee_statutory_and_bank_details USING btree (id)` |

---

### employee_web_login_requests
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `11` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employee_web_login_requests_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | NO | - | - | - |
| `name` | `text` | NO | - | - | - |
| `department` | `text` | NO | - | - | - |
| `designation` | `text` | NO | - | - | - |
| `from_date` | `timestamp with time zone` | NO | - | - | - |
| `to_date` | `timestamp with time zone` | NO | - | - | - |
| `reason` | `text` | YES | - | - | - |
| `status` | `character varying(20)` | YES | `'Pending'::character varying` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `employee_web_login_requests_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employee_web_login_requests_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employee_web_login_requests_pkey ON public.employee_web_login_requests USING btree (id)` |

---

### employment_details
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `29` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('employment_details_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | YES | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `joining_date` | `timestamp with time zone` | YES | - | - | - |
| `employee_type` | `text` | YES | - | - | - |
| `reporting_to` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `work_location` | `text` | YES | - | - | - |
| `shift_type` | `text` | YES | - | - | - |
| `employee_status` | `text` | YES | - | - | - |
| `shift_id` | `bigint` | YES | - | **FK** &rarr; `employee_shifts.id` | - |
| `role_id` | `bigint` | YES | - | - | - |
| `department_id` | `text` | YES | - | - | - |
| `dept_manager_name` | `text` | YES | - | - | - |
| `desig_manager_name` | `text` | YES | - | - | - |
| `department_uni_id` | `bigint` | YES | - | **FK** &rarr; `departments.id` | - |
| `designation_id` | `bigint` | YES | - | **FK** &rarr; `designations.id` | - |
| `department_manager_name` | `text` | YES | - | - | - |
| `designation_manager_name` | `text` | YES | - | - | - |
| `previous_company` | `text` | YES | - | - | - |
| `previous_designation` | `text` | YES | - | - | - |
| `previous_from_date` | `timestamp with time zone` | YES | - | - | - |
| `previous_to_date` | `timestamp with time zone` | YES | - | - | - |
| `reason_for_leaving` | `text` | YES | - | - | - |
| `internship_company` | `character varying(255)` | YES | - | - | - |
| `internship_designation` | `character varying(255)` | YES | - | - | - |
| `internship_from_date` | `timestamp with time zone` | YES | - | - | - |
| `internship_to_date` | `timestamp with time zone` | YES | - | - | - |
| `internship_project` | `text` | YES | - | - | - |

**Primary Key:** `employment_details_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_department` | `department_uni_id` | `public.departments`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_designation` | `designation_id` | `public.designations`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_employee_profiles_employment_detail` | `employee_id` | `public.employee_profiles`(`employee_id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |
| `fk_employment_details_department` | `department_uni_id` | `public.departments`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_employment_details_designation` | `designation_id` | `public.designations`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_employment_details_shift` | `shift_id` | `public.employee_shifts`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `employment_details_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX employment_details_pkey ON public.employment_details USING btree (id)` |
| `idx_employment_reporting_to` | `btree` | NO | NO | `reporting_to` | `CREATE INDEX idx_employment_reporting_to ON public.employment_details USING btree (reporting_to) WHERE ((reporting_to IS NOT NULL) AND (reporting_to <> ''::text))` |

---

### favorite_reports
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `5` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('favorite_reports_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `user_id` | `bigint` | NO | - | - | - |
| `report_id` | `bigint` | NO | - | **FK** &rarr; `report_metadata.id` | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | - | - |

**Primary Key:** `favorite_reports_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_favorite_reports_report` | `report_id` | `public.report_metadata`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `favorite_reports_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX favorite_reports_pkey ON public.favorite_reports USING btree (id)` |
| `idx_user_report` | `btree` | YES | NO | `user_id`, `report_id`, `company_id` | `CREATE UNIQUE INDEX idx_user_report ON public.favorite_reports USING btree (user_id, report_id, company_id)` |

---

### favourite_menus
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `7` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('favourite_menus_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `name` | `character varying(255)` | NO | - | - | - |
| `url` | `character varying(255)` | YES | - | - | - |
| `location` | `character varying(255)` | NO | - | - | - |
| `status` | `boolean` | YES | `true` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `favourite_menus_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `favourite_menus_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX favourite_menus_pkey ON public.favourite_menus USING btree (id)` |

---

### global_currencies
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `12` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('global_currencies_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `code` | `character varying(3)` | NO | - | UNIQUE | - |
| `name` | `character varying(50)` | YES | - | - | - |
| `symbol` | `character varying(10)` | YES | - | - | - |
| `country` | `character varying(50)` | YES | - | - | - |
| `locale` | `character varying(20)` | YES | - | - | - |
| `decimal_separator` | `character varying(1)` | YES | - | - | - |
| `group_separator` | `character varying(1)` | YES | - | - | - |
| `max_decimals` | `bigint` | YES | - | - | - |
| `is_active` | `boolean` | YES | `true` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `global_currencies_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `global_currencies_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX global_currencies_pkey ON public.global_currencies USING btree (id)` |
| `idx_global_currencies_code` | `btree` | YES | NO | `code` | `CREATE UNIQUE INDEX idx_global_currencies_code ON public.global_currencies USING btree (code)` |

---

### global_locales
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `7` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('global_locales_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `code` | `character varying(20)` | NO | - | UNIQUE | - |
| `label` | `character varying(50)` | YES | - | - | - |
| `example` | `character varying(50)` | YES | - | - | - |
| `is_active` | `boolean` | YES | `true` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `global_locales_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `global_locales_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX global_locales_pkey ON public.global_locales USING btree (id)` |
| `idx_global_locales_code` | `btree` | YES | NO | `code` | `CREATE UNIQUE INDEX idx_global_locales_code ON public.global_locales USING btree (code)` |

---

### holidays
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `13` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('holidays_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `holiday_name` | `character varying(255)` | NO | - | - | - |
| `from_date` | `date` | NO | - | - | - |
| `to_date` | `date` | NO | - | - | - |
| `status` | `character varying(50)` | NO | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | - | - |
| `branch_id` | `bigint` | YES | - | - | - |
| `day_name` | `character varying(20)` | YES | - | - | - |
| `holiday_type` | `character varying(20)` | YES | - | - | - |
| `description` | `text` | YES | - | - | - |
| `location` | `character varying(255)` | NO | - | - | - |

**Primary Key:** `holidays_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `holidays_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX holidays_pkey ON public.holidays USING btree (id)` |

---

### insurance_custom_fields
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `10` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('insurance_custom_fields_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `policy_type_id` | `bigint` | NO | - | **FK** &rarr; `insurance_policy_types.id` | - |
| `field_name` | `character varying(100)` | NO | - | - | - |
| `field_type` | `character varying(30)` | YES | `'Text'::character varying` | - | - |
| `placeholder` | `character varying(200)` | YES | - | - | - |
| `is_required` | `boolean` | YES | `false` | - | - |
| `sort_order` | `bigint` | YES | `0` | - | - |
| `options` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `insurance_custom_fields_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_insurance_policy_types_custom_fields` | `policy_type_id` | `public.insurance_policy_types`(`id`) | `CASCADE` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_icf_policy_type` | `btree` | NO | NO | `policy_type_id`, `sort_order` | `CREATE INDEX idx_icf_policy_type ON public.insurance_custom_fields USING btree (policy_type_id, sort_order)` |
| `insurance_custom_fields_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX insurance_custom_fields_pkey ON public.insurance_custom_fields USING btree (id)` |
| `uq_custom_field_name` | `btree` | YES | NO | `policy_type_id`, `field_name` | `CREATE UNIQUE INDEX uq_custom_field_name ON public.insurance_custom_fields USING btree (policy_type_id, field_name)` |

---

### insurance_policy_types
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `29` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('insurance_policy_types_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | NO | - | - | - |
| `name` | `character varying(100)` | NO | - | - | - |
| `code` | `character varying(30)` | YES | - | - | - |
| `type` | `character varying(50)` | NO | - | - | - |
| `provider` | `character varying(150)` | YES | - | - | - |
| `policy_number` | `character varying(80)` | YES | - | - | - |
| `coverage_amount` | `numeric(15,2)` | YES | `0` | - | - |
| `description` | `text` | YES | - | - | - |
| `status` | `character varying(20)` | YES | `'Draft'::character varying` | - | - |
| `is_default` | `boolean` | YES | `false` | - | - |
| `target_companies` | `jsonb` | YES | `'[]'::jsonb` | - | - |
| `target_branches` | `jsonb` | YES | `'[]'::jsonb` | - | - |
| `target_departments` | `jsonb` | YES | `'[]'::jsonb` | - | - |
| `employment_type` | `character varying(50)` | YES | `'All'::character varying` | - | - |
| `min_salary` | `numeric(15,2)` | YES | `0` | - | - |
| `min_experience` | `bigint` | YES | `0` | - | - |
| `gender_scope` | `character varying(20)` | YES | `'Any'::character varying` | - | - |
| `age_min` | `bigint` | YES | `18` | - | - |
| `age_max` | `bigint` | YES | `65` | - | - |
| `company_contrib_pct` | `numeric(6,2)` | YES | `80` | - | - |
| `employee_contrib_pct` | `numeric(6,2)` | YES | `20` | - | - |
| `deduction_frequency` | `character varying(20)` | YES | `'Monthly'::character varying` | - | - |
| `renewal_frequency` | `character varying(20)` | YES | `'12 Months'::character varying` | - | - |
| `notification_schedule` | `jsonb` | YES | - | - | - |
| `notification_recipients` | `jsonb` | YES | - | - | - |
| `predefined_fields` | `jsonb` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `insurance_policy_types_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_ipt_company_status` | `btree` | NO | NO | `company_id`, `status` | `CREATE INDEX idx_ipt_company_status ON public.insurance_policy_types USING btree (company_id, status)` |
| `idx_ipt_created` | `btree` | NO | NO | `created_at` | `CREATE INDEX idx_ipt_created ON public.insurance_policy_types USING btree (created_at)` |
| `insurance_policy_types_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX insurance_policy_types_pkey ON public.insurance_policy_types USING btree (id)` |
| `uq_policy_type_name_company` | `btree` | YES | NO | `company_id`, `name` | `CREATE UNIQUE INDEX uq_policy_type_name_company ON public.insurance_policy_types USING btree (company_id, name)` |

---

### issued_letters
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `9` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('issued_letters_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | YES | - | - | - |
| `template_name` | `text` | YES | - | - | - |
| `letter_content` | `text` | YES | - | - | - |
| `issued_by` | `character varying(255)` | NO | - | - | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `created_at` | `timestamp without time zone` | YES | `CURRENT_TIMESTAMP` | - | - |
| `updated_at` | `timestamp without time zone` | YES | `CURRENT_TIMESTAMP` | - | - |

**Primary Key:** `issued_letters_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_issued_letters_branch` | `branch_id` | `public.branches`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_issued_letters_company` | `company_id` | `public.companies`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `issued_letters_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX issued_letters_pkey ON public.issued_letters USING btree (id)` |

---

### leave_applications
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `23` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('leave_applications_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | NO | - | - | - |
| `leave_type_id` | `bigint` | NO | - | **FK** &rarr; `leaves.id` | - |
| `from_date` | `timestamp with time zone` | NO | - | - | - |
| `from_session` | `character varying(20)` | YES | - | - | - |
| `to_date` | `timestamp with time zone` | NO | - | - | - |
| `to_session` | `character varying(20)` | YES | - | - | - |
| `applying_to` | `text` | NO | - | - | - |
| `cc` | `text` | YES | - | - | - |
| `contact` | `text` | YES | - | - | - |
| `reason` | `text` | YES | - | - | - |
| `attach_file` | `text` | YES | - | - | - |
| `status` | `character varying(50)` | YES | `'Pending'::character varying` | - | - |
| `cancelled_at` | `timestamp with time zone` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `no_of_days` | `numeric(5,2)` | YES | - | - | - |
| `comp_off_days` | `numeric(5,2)` | YES | `0` | - | - |
| `cancel_reason` | `text` | YES | - | - | - |
| `applied_by` | `character varying(50)` | YES | - | - | - |
| `leave_category` | `character varying(20)` | YES | - | - | - |
| `approved_at` | `timestamp without time zone` | YES | - | - | - |
| `approved_by` | `character varying(50)` | YES | - | - | - |

**Primary Key:** `leave_applications_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_leave_applications_leave_type` | `leave_type_id` | `public.leaves`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_leave_apps_created_desc` | `btree` | NO | NO | `created_at` | `CREATE INDEX idx_leave_apps_created_desc ON public.leave_applications USING btree (created_at DESC)` |
| `idx_leave_apps_emp_status` | `btree` | NO | NO | `employee_id`, `status` | `CREATE INDEX idx_leave_apps_emp_status ON public.leave_applications USING btree (employee_id, status)` |
| `idx_leave_apps_updated_desc` | `btree` | NO | NO | `updated_at` | `CREATE INDEX idx_leave_apps_updated_desc ON public.leave_applications USING btree (updated_at DESC)` |
| `leave_applications_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX leave_applications_pkey ON public.leave_applications USING btree (id)` |

---

### leave_assigns
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `5` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `department` | `text` | YES | - | - | - |
| `designation` | `text` | YES | - | - | - |
| `gender` | `text` | YES | - | - | - |
| `leave_type_and_counts` | `jsonb` | YES | - | - | - |
| `id` | `bigint` | NO | `nextval('leave_assigns_id_seq'::regclass)` | AUTO_INCREMENT | - |

---

### leave_grants
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `22` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('leave_grants_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `leave_type_id` | `bigint` | YES | - | **FK** &rarr; `leaves.id` | - |
| `employee_id` | `text` | YES | - | - | - |
| `start_date` | `timestamp with time zone` | YES | - | - | - |
| `start_session` | `text` | YES | - | - | - |
| `end_date` | `timestamp with time zone` | YES | - | - | - |
| `end_session` | `text` | YES | - | - | - |
| `granted` | `numeric` | YES | `0` | - | - |
| `availed` | `numeric` | YES | `0` | - | - |
| `applied` | `numeric` | YES | `0` | - | - |
| `leave_deduction` | `numeric` | YES | `0` | - | - |
| `lapsed` | `numeric` | YES | `0` | - | - |
| `balance` | `numeric` | YES | `0` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `year` | `bigint` | YES | - | - | - |
| `reason` | `text` | YES | - | - | - |
| `attach_file` | `text` | YES | - | - | - |
| `expire_date` | `timestamp with time zone` | YES | - | - | - |
| `days` | `numeric` | YES | `0` | - | - |
| `transaction_type` | `character varying(50)` | YES | - | - | - |
| `status` | `character varying(20)` | YES | `'Approved'::character varying` | - | - |

**Primary Key:** `leave_grants_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_leave_grants_leave_type` | `leave_type_id` | `public.leaves`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_employee_leave` | `btree` | YES | NO | `leave_type_id`, `employee_id` | `CREATE UNIQUE INDEX idx_employee_leave ON public.leave_grants USING btree (leave_type_id, employee_id)` |
| `leave_grants_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX leave_grants_pkey ON public.leave_grants USING btree (id)` |

---

### leaves
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `7` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('leaves_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `leave_type` | `text` | NO | - | - | - |
| `leave_quota` | `bigint` | NO | - | - | - |
| `status` | `text` | YES | - | - | - |
| `remaining` | `bigint` | YES | - | - | - |
| `company_id` | `integer` | YES | - | - | - |
| `branch_id` | `integer` | YES | - | - | - |

**Primary Key:** `leaves_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `leaves_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX leaves_pkey ON public.leaves USING btree (id)` |

---

### menus
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `18` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `integer` | NO | `nextval('menus_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `menu_name` | `character varying(100)` | NO | - | - | - |
| `parent_id` | `bigint` | YES | - | **FK** &rarr; `menus.id` | - |
| `is_active` | `boolean` | YES | `true` | - | - |
| `sort_order` | `integer` | YES | `0` | - | - |
| `created_at` | `timestamp without time zone` | YES | `now()` | - | - |
| `updated_at` | `timestamp without time zone` | YES | `now()` | - | - |
| `display_name` | `character varying(100)` | YES | - | - | - |
| `menu_key` | `character varying(100)` | YES | - | UNIQUE | - |
| `route_path` | `character varying(255)` | YES | - | - | - |
| `icon_key` | `character varying(100)` | YES | - | - | - |
| `menu_type` | `character varying(20)` | NO | `'sidebar'::character varying` | - | - |
| `employee_section` | `character varying(100)` | YES | - | - | - |
| `employee_icon` | `character varying(100)` | YES | - | - | - |
| `employee_tab_id` | `character varying(100)` | YES | - | - | - |
| `employee_tab_label` | `character varying(150)` | YES | - | - | - |
| `employee_tab_url` | `character varying(255)` | YES | - | - | - |
| `employee_tab_menus` | `character varying(500)` | YES | - | - | - |

**Primary Key:** `menus_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `menus_parent_id_fkey` | `parent_id` | `public.menus`(`id`) | `CASCADE` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_menus_menu_key` | `btree` | YES | NO | `menu_key` | `CREATE UNIQUE INDEX idx_menus_menu_key ON public.menus USING btree (menu_key)` |
| `menus_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX menus_pkey ON public.menus USING btree (id)` |

---

### menus_bak_20260824
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `8` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `integer` | YES | - | - | - |
| `menu_name` | `character varying(100)` | YES | - | - | - |
| `parent_id` | `bigint` | YES | - | - | - |
| `is_active` | `boolean` | YES | - | - | - |
| `sort_order` | `integer` | YES | - | - | - |
| `created_at` | `timestamp without time zone` | YES | - | - | - |
| `updated_at` | `timestamp without time zone` | YES | - | - | - |
| `display_name` | `character varying(100)` | YES | - | - | - |

---

### monthly_attendance_summaries
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `10` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('monthly_attendance_summaries_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | NO | - | - | - |
| `month` | `bigint` | NO | - | - | - |
| `year` | `bigint` | NO | - | - | - |
| `total_expected_hrs` | `numeric` | YES | - | - | - |
| `total_actual_hrs` | `numeric` | YES | - | - | - |
| `company_id` | `bigint` | NO | - | **FK** &rarr; `companies.id` | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `monthly_attendance_summaries_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_monthly_attendance_summaries_branch` | `branch_id` | `public.branches`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_monthly_attendance_summaries_company` | `company_id` | `public.companies`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_monthly_attendance_summaries_employee_id` | `btree` | NO | NO | `employee_id` | `CREATE INDEX idx_monthly_attendance_summaries_employee_id ON public.monthly_attendance_summaries USING btree (employee_id)` |
| `monthly_attendance_summaries_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX monthly_attendance_summaries_pkey ON public.monthly_attendance_summaries USING btree (id)` |

---

### notification_attendances
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `12` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('notification_attendances_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `sub_company_id` | `bigint` | YES | - | - | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `employee_id` | `text` | YES | - | - | - |
| `title` | `character varying(255)` | NO | - | - | - |
| `message` | `text` | NO | - | - | - |
| `is_read` | `boolean` | YES | `false` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `title_key` | `character varying(64)` | NO | `''::character varying` | - | - |
| `message_key` | `character varying(64)` | NO | `''::character varying` | - | - |

**Primary Key:** `notification_attendances_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_notification_attendances_branch` | `branch_id` | `public.branches`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_notification_attendances_company` | `company_id` | `public.companies`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `notification_attendances_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX notification_attendances_pkey ON public.notification_attendances USING btree (id)` |

---

### notifications
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `8` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('notifications_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | NO | - | - | - |
| `title` | `character varying(255)` | NO | - | - | - |
| `reference_type` | `character varying(50)` | YES | - | - | - |
| `reference_id` | `bigint` | YES | - | - | - |
| `is_read` | `boolean` | YES | `false` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `notifications_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_notifications_employee_id` | `btree` | NO | NO | `employee_id` | `CREATE INDEX idx_notifications_employee_id ON public.notifications USING btree (employee_id)` |
| `notifications_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX notifications_pkey ON public.notifications USING btree (id)` |

---

### org_chart_audit_logs
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `8` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `integer` | NO | `nextval('org_chart_audit_logs_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | YES | - | - | - |
| `actor_user_id` | `bigint` | YES | - | - | - |
| `action` | `character varying(50)` | YES | - | - | - |
| `employee_ids` | `text` | YES | - | - | - |
| `manager_id` | `character varying(50)` | YES | - | - | - |
| `details` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `org_chart_audit_logs_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `org_chart_audit_logs_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX org_chart_audit_logs_pkey ON public.org_chart_audit_logs USING btree (id)` |

---

### org_chart_version_nodes
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `8` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `integer` | NO | `nextval('org_chart_version_nodes_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `version_id` | `bigint` | YES | - | **FK** &rarr; `org_chart_versions.id` | - |
| `employee_id` | `text` | YES | - | - | - |
| `reports_to_id` | `text` | YES | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `designation_name` | `text` | YES | - | - | - |
| `department_name` | `text` | YES | - | - | - |
| `role_category` | `text` | YES | - | - | - |
| `action_type` | `character varying(20)` | YES | `'NoChange'::character varying` | - | - |

**Primary Key:** `org_chart_version_nodes_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_org_chart_version_nodes_reports_to_profile` | `reports_to_id` | `public.employee_profiles`(`employee_id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_org_chart_versions_nodes` | `version_id` | `public.org_chart_versions`(`id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |
| `org_chart_version_nodes_version_id_fkey` | `version_id` | `public.org_chart_versions`(`id`) | `CASCADE` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_org_chart_version_nodes_version_id` | `btree` | NO | NO | `version_id` | `CREATE INDEX idx_org_chart_version_nodes_version_id ON public.org_chart_version_nodes USING btree (version_id)` |
| `org_chart_version_nodes_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX org_chart_version_nodes_pkey ON public.org_chart_version_nodes USING btree (id)` |

---

### org_chart_versions
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `15` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `integer` | NO | `nextval('org_chart_versions_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `version_number` | `character varying(20)` | YES | - | - | - |
| `effective_date` | `timestamp with time zone` | YES | - | - | - |
| `review_date` | `timestamp with time zone` | YES | - | - | - |
| `next_review_date` | `timestamp with time zone` | YES | - | - | - |
| `status` | `character varying(20)` | YES | `'Draft'::character varying` | - | - |
| `key_changes` | `text` | YES | - | - | - |
| `rejection_reason` | `text` | YES | - | - | - |
| `is_live` | `boolean` | YES | `false` | - | - |
| `company_id` | `bigint` | YES | - | - | - |
| `branch_id` | `bigint` | YES | - | - | - |
| `approved_by_id` | `text` | YES | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `document_owner_id` | `text` | YES | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `org_chart_versions_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_org_chart_versions_approved_by` | `approved_by_id` | `public.employee_profiles`(`employee_id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_org_chart_versions_document_owner` | `document_owner_id` | `public.employee_profiles`(`employee_id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_org_chart_versions_version_number` | `btree` | NO | NO | `version_number` | `CREATE INDEX idx_org_chart_versions_version_number ON public.org_chart_versions USING btree (version_number)` |
| `org_chart_versions_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX org_chart_versions_pkey ON public.org_chart_versions USING btree (id)` |

---

### password_reset_tokens
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `6` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('password_reset_tokens_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `email` | `text` | YES | - | - | - |
| `token` | `text` | YES | - | - | - |
| `expires_at` | `timestamp with time zone` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `category_id` | `bigint` | YES | - | **FK** &rarr; `categories.id` | - |

**Primary Key:** `password_reset_tokens_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_password_reset_tokens_category` | `category_id` | `public.categories`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `password_reset_tokens_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX password_reset_tokens_pkey ON public.password_reset_tokens USING btree (id)` |

---

### password_set_up_tokens
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `9` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('password_set_up_tokens_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `email` | `text` | NO | - | - | - |
| `token` | `text` | NO | - | UNIQUE | - |
| `expires_at` | `timestamp with time zone` | NO | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | - | - |
| `branch_id` | `bigint` | YES | - | - | - |
| `category` | `text` | YES | - | - | - |
| `category_id` | `text` | YES | - | - | - |

**Primary Key:** `password_set_up_tokens_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_password_set_up_tokens_token` | `btree` | YES | NO | `token` | `CREATE UNIQUE INDEX idx_password_set_up_tokens_token ON public.password_set_up_tokens USING btree (token)` |
| `password_set_up_tokens_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX password_set_up_tokens_pkey ON public.password_set_up_tokens USING btree (id)` |

---

### payment_modes
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `7` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `employee_no` | `text` | YES | - | - | - |
| `payment_type` | `text` | YES | - | - | - |
| `bank_name` | `text` | YES | - | - | - |
| `bank_branch` | `text` | YES | - | - | - |
| `account_number` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

---

### permission_applies
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `21` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('permission_applies_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | YES | - | - | - |
| `branch_id` | `bigint` | YES | - | - | - |
| `employee_id` | `text` | YES | - | - | - |
| `permission_type_id` | `bigint` | YES | - | **FK** &rarr; `permission_types.id` | - |
| `from_time` | `time without time zone` | YES | - | - | - |
| `to_time` | `time without time zone` | YES | - | - | - |
| `reason` | `text` | YES | - | - | - |
| `remarks` | `text` | YES | - | - | - |
| `apply_to_employee_id` | `text` | YES | - | - | - |
| `add_cc` | `text` | YES | - | - | - |
| `status` | `character varying(20)` | YES | `'Pending'::character varying` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `date` | `date` | YES | - | - | - |
| `cancel_reason` | `text` | YES | - | - | - |
| `cancelled_at` | `timestamp with time zone` | YES | - | - | - |
| `applied_by_employee_id` | `text` | YES | - | - | - |
| `is_on_behalf` | `boolean` | YES | `false` | - | - |
| `approved_at` | `timestamp without time zone` | YES | - | - | - |
| `approved_by` | `character varying(50)` | YES | - | - | - |

**Primary Key:** `permission_applies_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_permission_applies_permission_type` | `permission_type_id` | `public.permission_types`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_permission_applies_emp_status` | `btree` | NO | NO | `employee_id`, `status` | `CREATE INDEX idx_permission_applies_emp_status ON public.permission_applies USING btree (employee_id, status)` |
| `permission_applies_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX permission_applies_pkey ON public.permission_applies USING btree (id)` |

---

### permission_types
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `9` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('permission_types_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `name` | `character varying(100)` | NO | - | - | - |
| `max_count` | `bigint` | YES | `0` | - | - |
| `max_hours` | `bigint` | YES | `0` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `status` | `text` | YES | - | - | - |

**Primary Key:** `permission_types_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_permission_types_branch` | `branch_id` | `public.branches`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_permission_types_company` | `company_id` | `public.companies`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `permission_types_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX permission_types_pkey ON public.permission_types USING btree (id)` |

---

### policy_acknowledgments
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `4` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('policy_acknowledgments_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `policy_id` | `bigint` | YES | - | **FK** &rarr; `company_policies.id` | - |
| `employee_id` | `bigint` | YES | - | - | - |
| `acknowledged_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `policy_acknowledgments_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_policy_acknowledgments_policy` | `policy_id` | `public.company_policies`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `policy_acknowledgments_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX policy_acknowledgments_pkey ON public.policy_acknowledgments USING btree (id)` |

---

### policy_categories
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `7` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('policy_categories_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `name` | `character varying(100)` | NO | - | - | - |
| `description` | `text` | NO | - | - | - |
| `company_id` | `bigint` | NO | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `deleted_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `policy_categories_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_policy_categories_deleted_at` | `btree` | NO | NO | `deleted_at` | `CREATE INDEX idx_policy_categories_deleted_at ON public.policy_categories USING btree (deleted_at)` |
| `policy_categories_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX policy_categories_pkey ON public.policy_categories USING btree (id)` |

---

### regularization_types
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `9` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('regularization_types_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `reason` | `character varying(100)` | NO | - | - | - |
| `max_count` | `bigint` | YES | `0` | - | - |
| `max_hours` | `bigint` | YES | `0` | - | - |
| `status` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `regularization_types_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_regularization_types_branch` | `branch_id` | `public.branches`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_regularization_types_company` | `company_id` | `public.companies`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `regularization_types_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX regularization_types_pkey ON public.regularization_types USING btree (id)` |

---

### regularizations
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `14` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('regularizations_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `character varying(50)` | NO | - | - | - |
| `company_id` | `bigint` | NO | - | - | - |
| `branch_id` | `bigint` | YES | - | - | - |
| `applying_to` | `character varying(50)` | NO | - | - | - |
| `cc` | `text` | YES | - | - | - |
| `shift_id` | `bigint` | NO | - | **FK** &rarr; `employee_shifts.id` | - |
| `from_time` | `timestamp with time zone` | YES | - | - | - |
| `to_time` | `timestamp with time zone` | YES | - | - | - |
| `reason` | `text` | YES | - | - | - |
| `status` | `character varying(20)` | YES | `'Pending'::character varying` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `date` | `date` | YES | - | - | - |

**Primary Key:** `regularizations_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_regularizations_shift` | `shift_id` | `public.employee_shifts`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `regularizations_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX regularizations_pkey ON public.regularizations USING btree (id)` |

---

### report_histories
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `9` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('report_histories_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `report_id` | `bigint` | NO | - | **FK** &rarr; `report_metadata.id` | - |
| `user_id` | `bigint` | NO | - | - | - |
| `report_name` | `character varying(100)` | YES | - | - | - |
| `category` | `character varying(50)` | YES | - | - | - |
| `output_type` | `character varying(20)` | YES | - | - | - |
| `parameters` | `text` | YES | - | - | - |
| `generated_at` | `timestamp with time zone` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | - | - |

**Primary Key:** `report_histories_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_report_histories_report` | `report_id` | `public.report_metadata`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `report_histories_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX report_histories_pkey ON public.report_histories USING btree (id)` |

---

### report_metadata
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `5` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('report_metadata_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `report_name` | `character varying(100)` | NO | - | - | - |
| `category` | `character varying(50)` | NO | - | - | - |
| `description` | `text` | YES | - | - | - |
| `icon` | `character varying(50)` | YES | - | - | - |

**Primary Key:** `report_metadata_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_report_name` | `gin` | NO | NO | `report_name` | `CREATE INDEX idx_report_name ON public.report_metadata USING gin (report_name gin_trgm_ops)` |
| `report_metadata_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX report_metadata_pkey ON public.report_metadata USING btree (id)` |

---

### report_settings
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `5` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('report_settings_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `key` | `character varying(50)` | YES | - | - | - |
| `value` | `character varying(255)` | YES | - | - | - |
| `description` | `character varying(255)` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | - | - |

**Primary Key:** `report_settings_pkey` (`id`)

#### Unique Constraints
| Constraint Name | Columns |
| :--- | :--- |
| `idx_report_settings_key` | `key`, `company_id` |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_report_settings_key` | `btree` | YES | NO | `key`, `company_id` | `CREATE UNIQUE INDEX idx_report_settings_key ON public.report_settings USING btree (key, company_id)` |
| `report_settings_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX report_settings_pkey ON public.report_settings USING btree (id)` |

---

### reporting_structures
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `5` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `integer` | NO | `nextval('reporting_structures_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | YES | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `reports_to_id` | `text` | YES | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `role` | `text` | YES | - | - | - |
| `total_people` | `bigint` | YES | - | - | - |

**Primary Key:** `reporting_structures_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_employee` | `employee_id` | `public.employee_profiles`(`employee_id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |
| `fk_reporting_structures_reports_to_profile` | `reports_to_id` | `public.employee_profiles`(`employee_id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |
| `fk_reports_to` | `reports_to_id` | `public.employee_profiles`(`employee_id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `reporting_structures_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX reporting_structures_pkey ON public.reporting_structures USING btree (id)` |

---

### resignations
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `25` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('resignations_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | YES | - | - | - |
| `sub_company_id` | `bigint` | YES | - | - | - |
| `branch_id` | `bigint` | YES | - | - | - |
| `employee_id` | `text` | YES | - | - | - |
| `employee_name` | `text` | YES | - | - | - |
| `department` | `text` | YES | - | - | - |
| `designation` | `text` | YES | - | - | - |
| `reporting_to` | `text` | YES | - | - | - |
| `preferred_last_working_date` | `date` | NO | - | - | - |
| `confirm_last_working_date` | `date` | YES | - | - | - |
| `reason` | `text` | NO | - | - | - |
| `resignation_document` | `text` | YES | - | - | - |
| `manager_remarks` | `text` | YES | - | - | - |
| `hr_remarks` | `text` | YES | - | - | - |
| `status` | `character varying(50)` | YES | `'Pending Manager Approval'::character varying` | - | - |
| `submitted_at` | `timestamp with time zone` | YES | - | - | - |
| `approved_at` | `timestamp with time zone` | YES | - | - | - |
| `rejected_at` | `timestamp with time zone` | YES | - | - | - |
| `rejected_reason` | `text` | YES | - | - | - |
| `is_withdrawn` | `boolean` | YES | `false` | - | - |
| `withdrawn_at` | `timestamp with time zone` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `notice_period_end_date` | `date` | YES | - | - | - |

**Primary Key:** `resignations_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `resignations_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX resignations_pkey ON public.resignations USING btree (id)` |

---

### role_menu_custom_order
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `6` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('role_menu_custom_order_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `role_id` | `bigint` | NO | - | **FK** &rarr; `roles.id` | - |
| `menu_id` | `bigint` | NO | - | **FK** &rarr; `menus.id` | - |
| `custom_sort_order` | `integer` | NO | `0` | - | - |
| `created_at` | `timestamp with time zone` | NO | `now()` | - | - |
| `updated_at` | `timestamp with time zone` | NO | `now()` | - | - |

**Primary Key:** `role_menu_custom_order_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `role_menu_custom_order_menu_id_fkey` | `menu_id` | `public.menus`(`id`) | `CASCADE` | `NO ACTION` | NOT DEFERRABLE |
| `role_menu_custom_order_role_id_fkey` | `role_id` | `public.roles`(`id`) | `CASCADE` | `NO ACTION` | NOT DEFERRABLE |

#### Unique Constraints
| Constraint Name | Columns |
| :--- | :--- |
| `role_menu_custom_order_role_id_menu_id_key` | `role_id`, `menu_id` |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `role_menu_custom_order_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX role_menu_custom_order_pkey ON public.role_menu_custom_order USING btree (id)` |
| `role_menu_custom_order_role_id_menu_id_key` | `btree` | YES | NO | `role_id`, `menu_id` | `CREATE UNIQUE INDEX role_menu_custom_order_role_id_menu_id_key ON public.role_menu_custom_order USING btree (role_id, menu_id)` |

---

### role_menu_custom_orders
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `4` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('role_menu_custom_orders_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `role_id` | `bigint` | NO | - | - | - |
| `menu_id` | `bigint` | NO | - | - | - |
| `custom_sort_order` | `bigint` | YES | `0` | - | - |

**Primary Key:** `role_menu_custom_orders_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `role_menu_custom_orders_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX role_menu_custom_orders_pkey ON public.role_menu_custom_orders USING btree (id)` |

---

### role_privileges
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `13` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('role_privileges_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `role_id` | `bigint` | YES | - | **FK** &rarr; `roles.id` | - |
| `menu_id` | `bigint` | YES | - | **FK** &rarr; `menus.id` | - |
| `can_read` | `boolean` | YES | - | - | - |
| `can_write` | `boolean` | YES | - | - | - |
| `can_delete` | `boolean` | YES | - | - | - |
| `can_import` | `boolean` | YES | - | - | - |
| `can_export` | `boolean` | YES | - | - | - |
| `allow_all` | `boolean` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `vendor_id` | `bigint` | YES | - | **FK** &rarr; `vendor_users.id` | - |
| `can_edit` | `boolean` | YES | - | - | - |

**Primary Key:** `role_privileges_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_role_privileges_branch` | `branch_id` | `public.branches`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_role_privileges_company` | `company_id` | `public.companies`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_role_privileges_menu` | `menu_id` | `public.menus`(`id`) | `CASCADE` | `NO ACTION` | NOT DEFERRABLE |
| `fk_role_privileges_vendor` | `vendor_id` | `public.vendor_users`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_roles_role_privileges` | `role_id` | `public.roles`(`id`) | `CASCADE` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `role_privileges_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX role_privileges_pkey ON public.role_privileges USING btree (id)` |

---

### role_privileges_bak_20260824
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `13` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | YES | - | - | - |
| `role_id` | `bigint` | YES | - | - | - |
| `menu_id` | `bigint` | YES | - | - | - |
| `can_read` | `boolean` | YES | - | - | - |
| `can_write` | `boolean` | YES | - | - | - |
| `can_delete` | `boolean` | YES | - | - | - |
| `can_import` | `boolean` | YES | - | - | - |
| `can_export` | `boolean` | YES | - | - | - |
| `allow_all` | `boolean` | YES | - | - | - |
| `company_id` | `bigint` | YES | - | - | - |
| `branch_id` | `bigint` | YES | - | - | - |
| `vendor_id` | `bigint` | YES | - | - | - |
| `can_edit` | `boolean` | YES | - | - | - |

---

### roles
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `8` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('roles_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `role_name` | `character varying(100)` | NO | - | UNIQUE | - |
| `system_key` | `character varying(100)` | NO | - | UNIQUE | - |
| `status` | `character varying(20)` | NO | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `is_admin` | `boolean` | NO | `false` | - | - |
| `menu_view` | `character varying(20)` | YES | `'admin'::character varying` | - | - |

**Primary Key:** `roles_pkey` (`id`)

#### Unique Constraints
| Constraint Name | Columns |
| :--- | :--- |
| `uni_roles_role_name` | `role_name` |
| `uni_roles_system_key` | `system_key` |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `roles_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX roles_pkey ON public.roles USING btree (id)` |
| `uni_roles_role_name` | `btree` | YES | NO | `role_name` | `CREATE UNIQUE INDEX uni_roles_role_name ON public.roles USING btree (role_name)` |
| `uni_roles_system_key` | `btree` | YES | NO | `system_key` | `CREATE UNIQUE INDEX uni_roles_system_key ON public.roles USING btree (system_key)` |

---

### salary_components
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `12` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('salary_components_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | NO | - | - | - |
| `code` | `character varying(20)` | NO | - | - | - |
| `name` | `character varying(50)` | NO | - | - | - |
| `group` | `character varying(50)` | YES | - | - | - |
| `calculation_strategy` | `character varying(50)` | YES | - | - | - |
| `strategy_value` | `character varying(150)` | YES | - | - | - |
| `is_taxable` | `boolean` | YES | `true` | - | - |
| `is_active` | `boolean` | YES | `true` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `is_system` | `boolean` | YES | `false` | - | - |

**Primary Key:** `salary_components_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_comp_code` | `btree` | YES | NO | `company_id`, `code` | `CREATE UNIQUE INDEX idx_comp_code ON public.salary_components USING btree (company_id, code)` |
| `idx_comp_name` | `btree` | YES | NO | `company_id`, `name` | `CREATE UNIQUE INDEX idx_comp_name ON public.salary_components USING btree (company_id, name)` |
| `salary_components_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX salary_components_pkey ON public.salary_components USING btree (id)` |

---

### salary_revisions
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `18` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('salary_revisions_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `bigint` | NO | - | - | - |
| `company_id` | `bigint` | NO | - | - | - |
| `revision_type` | `character varying(30)` | NO | - | - | - |
| `previous_ctc` | `numeric(15,2)` | YES | `NULL::numeric` | - | - |
| `new_ctc` | `numeric(15,2)` | NO | - | - | - |
| `hike_type` | `character varying(15)` | YES | `NULL::character varying` | - | - |
| `hike_value` | `numeric(10,2)` | YES | `NULL::numeric` | - | - |
| `effective_date` | `date` | NO | - | - | - |
| `reason` | `text` | YES | - | - | - |
| `status` | `character varying(20)` | NO | `'draft'::character varying` | - | - |
| `created_at` | `timestamp with time zone` | YES | `CURRENT_TIMESTAMP` | - | - |
| `updated_at` | `timestamp with time zone` | YES | `CURRENT_TIMESTAMP` | - | - |
| `structure_id` | `bigint` | YES | - | - | - |
| `template_id` | `bigint` | YES | - | - | - |
| `approved_by` | `bigint` | YES | - | - | - |
| `approved_at` | `timestamp with time zone` | YES | - | - | - |
| `remarks` | `text` | YES | - | - | - |

**Primary Key:** `salary_revisions_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_salary_revisions_company_id` | `btree` | NO | NO | `company_id` | `CREATE INDEX idx_salary_revisions_company_id ON public.salary_revisions USING btree (company_id)` |
| `idx_salary_revisions_effective_date` | `btree` | NO | NO | `effective_date` | `CREATE INDEX idx_salary_revisions_effective_date ON public.salary_revisions USING btree (effective_date)` |
| `idx_salary_revisions_employee_id` | `btree` | NO | NO | `employee_id` | `CREATE INDEX idx_salary_revisions_employee_id ON public.salary_revisions USING btree (employee_id)` |
| `idx_salary_revisions_status` | `btree` | NO | NO | `status` | `CREATE INDEX idx_salary_revisions_status ON public.salary_revisions USING btree (status)` |
| `salary_revisions_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX salary_revisions_pkey ON public.salary_revisions USING btree (id)` |

---

### salary_structure_components
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `7` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('salary_structure_components_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `structure_id` | `bigint` | NO | - | **FK** &rarr; `salary_structures.id` | - |
| `component_id` | `bigint` | NO | - | **FK** &rarr; `salary_components.id` | - |
| `percentage` | `numeric(6,2)` | YES | - | - | - |
| `flat_amount` | `numeric(15,2)` | YES | - | - | - |
| `has_override` | `boolean` | YES | `false` | - | - |
| `calculation_strategy` | `character varying(50)` | YES | - | - | - |

**Primary Key:** `salary_structure_components_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_salary_structure_components_component` | `component_id` | `public.salary_components`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_salary_structures_components` | `structure_id` | `public.salary_structures`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_salary_structure_components_structure_id` | `btree` | NO | NO | `structure_id` | `CREATE INDEX idx_salary_structure_components_structure_id ON public.salary_structure_components USING btree (structure_id)` |
| `salary_structure_components_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX salary_structure_components_pkey ON public.salary_structure_components USING btree (id)` |

---

### salary_structures
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `10` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('salary_structures_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | NO | - | - | - |
| `name` | `character varying(50)` | NO | - | - | - |
| `code` | `character varying(20)` | YES | - | - | - |
| `description` | `text` | YES | - | - | - |
| `effective_date` | `date` | YES | - | - | - |
| `is_active` | `boolean` | YES | `true` | - | - |
| `is_default` | `boolean` | YES | `false` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `salary_structures_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_struct_code` | `btree` | YES | NO | `company_id`, `code` | `CREATE UNIQUE INDEX idx_struct_code ON public.salary_structures USING btree (company_id, code)` |
| `idx_struct_name` | `btree` | YES | NO | `company_id`, `name` | `CREATE UNIQUE INDEX idx_struct_name ON public.salary_structures USING btree (company_id, name)` |
| `salary_structures_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX salary_structures_pkey ON public.salary_structures USING btree (id)` |

---

### save_templates
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `9` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('save_templates_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `template_name` | `text` | YES | - | - | - |
| `template_type` | `text` | YES | - | - | - |
| `template_content` | `text` | YES | - | - | - |
| `status` | `boolean` | NO | `true` | - | - |
| `created_at` | `timestamp without time zone` | YES | `CURRENT_TIMESTAMP` | - | - |
| `updated_at` | `timestamp without time zone` | YES | `CURRENT_TIMESTAMP` | - | - |

**Primary Key:** `save_templates_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_save_templates_branch` | `branch_id` | `public.branches`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_save_templates_company` | `company_id` | `public.companies`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `save_templates_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX save_templates_pkey ON public.save_templates USING btree (id)` |

---

### sessions
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `11` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('sessions_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `token` | `text` | YES | - | UNIQUE | - |
| `user_id` | `bigint` | YES | - | **FK** &rarr; `user_crenditals.id` | - |
| `vendor_user_id` | `bigint` | YES | - | **FK** &rarr; `vendor_users.id` | - |
| `branch_login_id` | `bigint` | YES | - | **FK** &rarr; `branch_logins.id` | - |
| `category_id` | `bigint` | NO | - | **FK** &rarr; `categories.id` | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `expires_at` | `timestamp with time zone` | YES | - | - | - |
| `is_verified` | `boolean` | YES | `false` | - | - |
| `employee_login_id` | `bigint` | YES | - | **FK** &rarr; `users.id` | - |
| `active_company_id` | `bigint` | YES | - | **FK** &rarr; `company_infos.id` | - |

**Primary Key:** `sessions_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_sessions_active_company` | `active_company_id` | `public.company_infos`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_sessions_branch_login` | `branch_login_id` | `public.branch_logins`(`id`) | `CASCADE` | `NO ACTION` | NOT DEFERRABLE |
| `fk_sessions_category` | `category_id` | `public.categories`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_sessions_employee_login` | `employee_login_id` | `public.users`(`id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |
| `fk_sessions_user` | `user_id` | `public.user_crenditals`(`id`) | `CASCADE` | `NO ACTION` | NOT DEFERRABLE |
| `fk_sessions_vendor_user` | `vendor_user_id` | `public.vendor_users`(`id`) | `CASCADE` | `NO ACTION` | NOT DEFERRABLE |

#### Unique Constraints
| Constraint Name | Columns |
| :--- | :--- |
| `uni_sessions_token` | `token` |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `sessions_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX sessions_pkey ON public.sessions USING btree (id)` |
| `uni_sessions_token` | `btree` | YES | NO | `token` | `CREATE UNIQUE INDEX uni_sessions_token ON public.sessions USING btree (token)` |

---

### signatures
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `9` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('signatures_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `deleted_at` | `timestamp with time zone` | YES | - | - | - |
| `employee_id` | `text` | YES | - | UNIQUE | - |
| `first_name` | `text` | YES | - | - | - |
| `last_name` | `text` | YES | - | - | - |
| `designation` | `text` | YES | - | - | - |
| `signature` | `text` | YES | - | - | - |

**Primary Key:** `signatures_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_signatures_deleted_at` | `btree` | NO | NO | `deleted_at` | `CREATE INDEX idx_signatures_deleted_at ON public.signatures USING btree (deleted_at)` |
| `idx_signatures_employee_id` | `btree` | YES | NO | `employee_id` | `CREATE UNIQUE INDEX idx_signatures_employee_id ON public.signatures USING btree (employee_id)` |
| `signatures_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX signatures_pkey ON public.signatures USING btree (id)` |

---

### statutory_infos
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `7` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `employee_no` | `text` | YES | - | - | - |
| `pan_number` | `text` | YES | - | - | - |
| `pf_number` | `text` | YES | - | - | - |
| `uan_number` | `text` | YES | - | - | - |
| `esi_number` | `text` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

---

### user_crenditals
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `14` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('user_crenditals_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `first_name` | `text` | NO | - | - | - |
| `last_name` | `text` | NO | - | - | - |
| `email` | `text` | NO | - | UNIQUE | - |
| `phone_number` | `text` | NO | - | - | - |
| `status` | `text` | YES | `'pending'::text` | - | - |
| `company_id` | `bigint` | YES | - | **FK** &rarr; `companies.id` | - |
| `password` | `text` | YES | - | - | - |
| `login_url` | `text` | NO | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `login_id` | `text` | YES | - | - | - |
| `category_id` | `bigint` | YES | - | **FK** &rarr; `categories.id` | - |
| `role_id` | `bigint` | YES | - | **FK** &rarr; `roles.id` | - |

**Primary Key:** `user_crenditals_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_user_crenditals_category` | `category_id` | `public.categories`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |
| `fk_user_crenditals_company` | `company_id` | `public.companies`(`id`) | `CASCADE` | `NO ACTION` | NOT DEFERRABLE |
| `fk_user_crenditals_role` | `role_id` | `public.roles`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Unique Constraints
| Constraint Name | Columns |
| :--- | :--- |
| `uni_user_crenditals_email` | `email` |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `uni_user_crenditals_email` | `btree` | YES | NO | `email` | `CREATE UNIQUE INDEX uni_user_crenditals_email ON public.user_crenditals USING btree (email)` |
| `user_crenditals_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX user_crenditals_pkey ON public.user_crenditals USING btree (id)` |

---

### user_favourite_menus
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `5` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('user_favourite_menus_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `user_id` | `bigint` | NO | - | **FK** &rarr; `users.id` | - |
| `menu_id` | `bigint` | NO | - | **FK** &rarr; `favourite_menus.id` | - |
| `starred` | `boolean` | YES | `true` | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `user_favourite_menus_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_user_favourite_menus_favourite_menu` | `menu_id` | `public.favourite_menus`(`id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |
| `fk_user_favourite_menus_user` | `user_id` | `public.users`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `user_favourite_menus_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX user_favourite_menus_pkey ON public.user_favourite_menus USING btree (id)` |

---

### users
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `13` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('users_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `email` | `text` | YES | - | - | - |
| `employee_id` | `text` | YES | - | - | - |
| `password` | `text` | NO | - | - | - |
| `status` | `text` | YES | `'pending'::text` | - | - |
| `role_id` | `bigint` | YES | - | **FK** &rarr; `roles.id` | - |
| `category_id` | `bigint` | NO | - | **FK** &rarr; `categories.id` | - |
| `company_id` | `bigint` | NO | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `branch_id` | `bigint` | YES | - | **FK** &rarr; `branches.id` | - |
| `change_password` | `boolean` | YES | `true` | - | - |
| `language` | `character varying(5)` | YES | - | - | - |

**Primary Key:** `users_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_users_branch` | `branch_id` | `public.branches`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_users_category` | `category_id` | `public.categories`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_users_role` | `role_id` | `public.roles`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `users_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX users_pkey ON public.users USING btree (id)` |

---

### vendor_users
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `7` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('vendor_users_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `email` | `text` | NO | - | UNIQUE | - |
| `password` | `text` | NO | - | - | - |
| `role_id` | `bigint` | NO | - | **FK** &rarr; `roles.id` | - |
| `category_id` | `bigint` | NO | - | **FK** &rarr; `categories.id` | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `vendor_users_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_vendor_users_category` | `category_id` | `public.categories`(`id`) | `SET NULL` | `CASCADE` | NOT DEFERRABLE |
| `fk_vendor_users_role` | `role_id` | `public.roles`(`id`) | `NO ACTION` | `NO ACTION` | NOT DEFERRABLE |

#### Unique Constraints
| Constraint Name | Columns |
| :--- | :--- |
| `uni_vendor_users_email` | `email` |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `uni_vendor_users_email` | `btree` | YES | NO | `email` | `CREATE UNIQUE INDEX uni_vendor_users_email ON public.vendor_users USING btree (email)` |
| `vendor_users_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX vendor_users_pkey ON public.vendor_users USING btree (id)` |

---

### web_login_access_activities
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `9` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('web_login_access_activities_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `web_login_access_id` | `bigint` | NO | - | - | - |
| `employee_id` | `character varying(50)` | NO | - | - | - |
| `action` | `character varying(30)` | NO | - | - | - |
| `details` | `text` | YES | - | - | - |
| `actor_id` | `bigint` | YES | - | - | - |
| `actor_type` | `character varying(20)` | YES | - | - | - |
| `actor_name` | `character varying(120)` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |

**Primary Key:** `web_login_access_activities_pkey` (`id`)

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_web_login_access_activities_actor_id` | `btree` | NO | NO | `actor_id` | `CREATE INDEX idx_web_login_access_activities_actor_id ON public.web_login_access_activities USING btree (actor_id)` |
| `idx_web_login_access_activities_employee_id` | `btree` | NO | NO | `employee_id` | `CREATE INDEX idx_web_login_access_activities_employee_id ON public.web_login_access_activities USING btree (employee_id)` |
| `idx_web_login_access_activities_web_login_access_id` | `btree` | NO | NO | `web_login_access_id` | `CREATE INDEX idx_web_login_access_activities_web_login_access_id ON public.web_login_access_activities USING btree (web_login_access_id)` |
| `web_login_access_activities_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX web_login_access_activities_pkey ON public.web_login_access_activities USING btree (id)` |

---

### web_login_accesses
**Schema:** `public` | **Type:** `BASE TABLE` | **Columns:** `10` | **Description:** N/A

#### Columns
| Column | Data Type | Nullable | Default | Constraints / Attributes | Description |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `id` | `bigint` | NO | `nextval('web_login_accesses_id_seq'::regclass)` | **PK**, AUTO_INCREMENT | - |
| `employee_id` | `text` | NO | - | **FK** &rarr; `employee_profiles.employee_id` | - |
| `status` | `enum(status_enum)` | YES | `'rejected'::status_enum` | - | - |
| `effective_from` | `timestamp with time zone` | NO | - | - | - |
| `effective_to` | `timestamp with time zone` | YES | - | - | - |
| `created_at` | `timestamp with time zone` | YES | - | - | - |
| `updated_at` | `timestamp with time zone` | YES | - | - | - |
| `deleted_at` | `timestamp with time zone` | YES | - | - | - |
| `working_type` | `enum(working_type_enum)` | YES | `'WORK_FROM_HOME'::working_type_enum` | - | - |
| `reason` | `text` | YES | - | - | - |

**Primary Key:** `web_login_accesses_pkey` (`id`)

#### Foreign Keys
| Constraint Name | Source Columns | Referenced Table & Columns | ON DELETE | ON UPDATE | Deferrability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `fk_employee_profiles_web_login_access` | `employee_id` | `public.employee_profiles`(`employee_id`) | `CASCADE` | `CASCADE` | NOT DEFERRABLE |

#### Indexes
| Index Name | Method | Unique | Primary | Columns / Expression | Definition |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `idx_web_login_accesses_deleted_at` | `btree` | NO | NO | `deleted_at` | `CREATE INDEX idx_web_login_accesses_deleted_at ON public.web_login_accesses USING btree (deleted_at)` |
| `idx_web_login_accesses_employee_id` | `btree` | NO | NO | `employee_id` | `CREATE INDEX idx_web_login_accesses_employee_id ON public.web_login_accesses USING btree (employee_id)` |
| `web_login_accesses_pkey` | `btree` | YES | YES | `id` | `CREATE UNIQUE INDEX web_login_accesses_pkey ON public.web_login_accesses USING btree (id)` |

---

## 3. Functions & Procedures

| Function Name | Schema | Language | Result Type | Arguments |
| :--- | :--- | :--- | :--- | :--- |
| `gin_extract_query_trgm` | `public` | `c` | `internal` | `text, internal, smallint, internal, internal, internal, internal` |
| `gin_extract_value_trgm` | `public` | `c` | `internal` | `text, internal` |
| `gin_trgm_consistent` | `public` | `c` | `boolean` | `internal, smallint, text, integer, internal, internal, internal, internal` |
| `gin_trgm_triconsistent` | `public` | `c` | `"char"` | `internal, smallint, text, integer, internal, internal, internal` |
| `gtrgm_compress` | `public` | `c` | `internal` | `internal` |
| `gtrgm_consistent` | `public` | `c` | `boolean` | `internal, text, smallint, oid, internal` |
| `gtrgm_decompress` | `public` | `c` | `internal` | `internal` |
| `gtrgm_distance` | `public` | `c` | `double precision` | `internal, text, smallint, oid, internal` |
| `gtrgm_in` | `public` | `c` | `gtrgm` | `cstring` |
| `gtrgm_options` | `public` | `c` | `void` | `internal` |
| `gtrgm_out` | `public` | `c` | `cstring` | `gtrgm` |
| `gtrgm_penalty` | `public` | `c` | `internal` | `internal, internal, internal` |
| `gtrgm_picksplit` | `public` | `c` | `internal` | `internal, internal` |
| `gtrgm_same` | `public` | `c` | `internal` | `gtrgm, gtrgm, internal` |
| `gtrgm_union` | `public` | `c` | `gtrgm` | `internal, internal` |
| `set_limit` | `public` | `c` | `real` | `real` |
| `show_limit` | `public` | `c` | `real` | - |
| `show_trgm` | `public` | `c` | `text[]` | `text` |
| `similarity` | `public` | `c` | `real` | `text, text` |
| `similarity_dist` | `public` | `c` | `real` | `text, text` |
| `similarity_op` | `public` | `c` | `boolean` | `text, text` |
| `strict_word_similarity` | `public` | `c` | `real` | `text, text` |
| `strict_word_similarity_commutator_op` | `public` | `c` | `boolean` | `text, text` |
| `strict_word_similarity_dist_commutator_op` | `public` | `c` | `real` | `text, text` |
| `strict_word_similarity_dist_op` | `public` | `c` | `real` | `text, text` |
| `strict_word_similarity_op` | `public` | `c` | `boolean` | `text, text` |
| `word_similarity` | `public` | `c` | `real` | `text, text` |
| `word_similarity_commutator_op` | `public` | `c` | `boolean` | `text, text` |
| `word_similarity_dist_commutator_op` | `public` | `c` | `real` | `text, text` |
| `word_similarity_dist_op` | `public` | `c` | `real` | `text, text` |
| `word_similarity_op` | `public` | `c` | `boolean` | `text, text` |

---

## 4. Sequences

| Sequence Name | Schema | Data Type | Start Value | Min Value | Max Value | Increment | Cycle |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `ask_hr_activities_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `ask_hr_admin_configs_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `ask_hr_email_logs_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `ask_hrs_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `attendance_cycles_id_seq` | `public` | `integer` | 1 | 1 | 2147483647 | 1 | NO |
| `attendance_device_employee_mapping_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `attendance_devices_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `attendance_events_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `attendance_finalization_deductions_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `attendance_logs_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `attendance_punches_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `attendance_sync_audit_logs_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `attendances_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `basic_rehire_infos_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `branch_logins_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `branches_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `bulk_import_logs_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `categories_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `companies_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `company_infos_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `company_policies_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `ctc_templates_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `daily_quotes_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `departments_id_seq` | `public` | `integer` | 1 | 1 | 2147483647 | 1 | NO |
| `designations_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `email_logs_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `email_otps_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_addresses_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_code_history_id_seq` | `public` | `integer` | 1 | 1 | 2147483647 | 1 | NO |
| `employee_document_activities_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_document_categories_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_document_files_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_document_types_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_documents_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_educations_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_family_members_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_insurance_enrollments_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_monthly_summaries_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_number_series_id_seq` | `public` | `integer` | 1 | 1 | 2147483647 | 1 | NO |
| `employee_off_boardings_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_permissions_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_personal_details_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_profiles_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_salaries_id_seq` | `public` | `integer` | 1 | 1 | 2147483647 | 1 | NO |
| `employee_separations_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_shifts_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_statutory_and_bank_details_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employee_web_login_requests_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `employment_details_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `favorite_reports_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `favourite_menus_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `global_currencies_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `global_locales_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `holidays_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `insurance_custom_fields_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `insurance_policy_types_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `issued_letters_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `leave_applications_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `leave_assigns_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `leave_grants_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `leaves_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `menus_id_seq` | `public` | `integer` | 1 | 1 | 2147483647 | 1 | NO |
| `monthly_attendance_summaries_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `notification_attendances_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `notifications_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `org_chart_audit_logs_id_seq` | `public` | `integer` | 1 | 1 | 2147483647 | 1 | NO |
| `org_chart_version_nodes_id_seq` | `public` | `integer` | 1 | 1 | 2147483647 | 1 | NO |
| `org_chart_versions_id_seq` | `public` | `integer` | 1 | 1 | 2147483647 | 1 | NO |
| `password_reset_tokens_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `password_set_up_tokens_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `permission_applies_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `permission_types_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `policy_acknowledgments_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `policy_categories_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `regularization_types_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `regularizations_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `report_histories_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `report_metadata_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `report_settings_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `reporting_structures_id_seq` | `public` | `integer` | 1 | 1 | 2147483647 | 1 | NO |
| `resignations_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `role_menu_custom_order_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `role_menu_custom_orders_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `role_privileges_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `roles_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `salary_components_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `salary_revisions_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `salary_structure_components_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `salary_structures_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `save_templates_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `sessions_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `signatures_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `user_crenditals_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `user_favourite_menus_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `users_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `vendor_users_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `web_login_access_activities_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |
| `web_login_accesses_id_seq` | `public` | `bigint` | 1 | 1 | 9223372036854775807 | 1 | NO |

---

## 5. Relationship Topology & Dependency Analysis

### One-to-One Relationships (2)
| Source Table | Source Columns | Target Table | Target Columns | FK Constraint Name |
| :--- | :--- | :--- | :--- | :--- |
| `branch_logins` | `branch_id` | `branches` | `id` | `fk_branch_logins_branch` |
| `company_infos` | `company_id` | `companies` | `id` | `fk_company_infos_company` |

### Many-to-Many Junction Tables (1)
| Junction Table | Entity A Table | Entity A FK Columns | Entity B Table | Entity B FK Columns |
| :--- | :--- | :--- | :--- | :--- |
| `user_favourite_menus` | `favourite_menus` | `menu_id` | `users` | `user_id` |

### Isolated Tables (No Incoming or Outgoing Foreign Keys) (39)
`ask_hr_activities`, `ask_hr_admin_configs`, `ask_hr_email_logs`, `ask_hrs`, `attendance_device_employee_mapping`, `attendance_devices`, `attendance_punches`, `attendance_sync_audit_logs`, `basic_rehire_infos`, `bulk_import_logs`, `countries`, `daily_quotes`, `email_logs`, `employee_document_activities`, `employee_insurance_enrollments`, `employee_monthly_summaries`, `employee_number_series`, `employee_off_boardings`, `employee_positions`, `employee_salaries`, `employee_separations`, `employee_web_login_requests`, `global_currencies`, `global_locales`, `holidays`, `leave_assigns`, `menus_bak_20260824`, `notifications`, `org_chart_audit_logs`, `password_set_up_tokens`, `payment_modes`, `report_settings`, `resignations`, `role_menu_custom_orders`, `role_privileges_bak_20260824`, `salary_revisions`, `signatures`, `statutory_infos`, `web_login_access_activities`

### Tables Without Outgoing Foreign Keys (51)
`ask_hr_activities`, `ask_hr_admin_configs`, `ask_hr_email_logs`, `ask_hrs`, `attendance_device_employee_mapping`, `attendance_devices`, `attendance_punches`, `attendance_sync_audit_logs`, `basic_rehire_infos`, `branches`, `bulk_import_logs`, `categories`, `companies`, `countries`, `daily_quotes`, `email_logs`, `employee_document_activities`, `employee_document_categories`, `employee_insurance_enrollments`, `employee_monthly_summaries`, `employee_number_series`, `employee_off_boardings`, `employee_positions`, `employee_salaries`, `employee_separations`, `employee_web_login_requests`, `favourite_menus`, `global_currencies`, `global_locales`, `holidays`, `insurance_policy_types`, `leave_assigns`, `leaves`, `menus_bak_20260824`, `notifications`, `org_chart_audit_logs`, `password_set_up_tokens`, `payment_modes`, `policy_categories`, `report_metadata`, `report_settings`, `resignations`, `role_menu_custom_orders`, `role_privileges_bak_20260824`, `roles`, `salary_components`, `salary_revisions`, `salary_structures`, `signatures`, `statutory_infos`, `web_login_access_activities`
