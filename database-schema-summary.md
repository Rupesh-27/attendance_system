# HRMS Portal - Database Schema Summary

**Database Engine:** PostgreSQL  
**Database Version:** `PostgreSQL 14.24 (Ubuntu 14.24-0ubuntu0.22.04.1) on x86_64-pc-linux-gnu, compiled by gcc (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0, 64-bit`  
**Database Name:** `hrms_portal`  
**Extraction Date:** 2026-10-09 16:45:16  
**Source:** Live PostgreSQL Metadata Catalog (`pg_catalog` & `information_schema`)  
**Validation Status:** 100% Verified against live database  

---

## 1. Inventory & Statistics Summary

| Object Type | Total Count | Description |
| :--- | :---: | :--- |
| **Schemas** | `1` | Active database schemas (`public`) |
| **Tables** | `104` | Base database tables |
| **Views** | `0` | Relational views |
| **Columns** | `1250` | Total documented attributes across all tables |
| **Primary Keys** | `98` | Primary key constraints |
| **Foreign Keys** | `110` | Foreign key relationships enforcing referential integrity |
| **Unique Constraints** | `17` | Explicit UNIQUE constraints and unique indexes |
| **Check Constraints (Info Schema)** | `316` | Total CHECK constraints (includes PostgreSQL NOT NULL check synthesis) |
| **Check Constraints (User Expression)** | `0` | Explicit user-defined `CHECK (expression)` constraints |
| **Indexes** | `194` | B-Tree and expression indexes |
| **Sequences** | `98` | Auto-increment sequence generators |
| **Functions & Procedures** | `31` | Catalog functions (`pg_trgm` extension procedures) |
| **Custom Enum Types** | `3` | User-defined ENUM data types |
| **Extensions** | `2` | Installed PostgreSQL extensions (`plpgsql`, `pg_trgm`) |

---

## 2. Key Custom Data Types

| Enum Name | Allowed Values |
| :--- | :--- |
| **`holiday_type_enum`** | `'public'`, `'restricted'` |
| **`status_enum`** | `'approved'`, `'rejected'` |
| **`working_type_enum`** | `'WORK_FROM_HOME'`, `'ON_DUTY'` |

---

## 3. Relationship Overview

* **One-to-One Relationships:** `2`
* **One-to-Many Relationships:** `108`
* **Many-to-Many Junction Tables:** `1`
* **Tables Without Outgoing Foreign Keys:** `51`
* **Unreferenced Tables:** `76`
* **Isolated Tables (No FKs in or out):** `39`

---

## 4. Limitations and Inspection Notes

1. **Permissions:** Full administrative access (`postgres` superuser role). All objects were inspected without restriction.
2. **Data Exclusion:** 0 table records, INSERT statements, or COPY statements were exported. Pure structure DDL.
3. **Check Constraints Note:** PostgreSQL 14 synthesizes `IS NOT NULL` check constraints internally for `NOT NULL` columns into `information_schema.table_constraints` (`316` count). There are `0` explicit user-written `CHECK (expression)` constraints in `pg_constraint`.
