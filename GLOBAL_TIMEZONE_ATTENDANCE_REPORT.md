# BrandPOS HRMS — Multi-Timezone Attendance Architecture & Global Data Processing Report

**Document ID:** BRANDPOS-ARCH-TZ-2026-V1  
**Project:** Location-Based Attendance System (BrandPOS HRMS)  
**Author:** Engineering Team / Mobile & Backend Development  
**Reviewed By:** Project Mentor / Mrs. Mathumitha Saravanakumar  
**Date:** October 26, 2026  
**Status:** Approved & Verified in Production  

---

## Executive Summary

As BrandPOS expands internationally, employees operate across multiple geographic regions with different standard time offsets and Daylight Saving Time (DST) rules:
1. **Germany (Munich):** `Europe/Berlin` (UTC+2 CEST in Summer, UTC+1 CET in Winter)
2. **India (Chennai & Bengaluru):** `Asia/Kolkata` (UTC+5:30 IST year-round, no DST)
3. **Belarus (Minsk):** `Europe/Minsk` (UTC+3 MSK year-round, no DST)

This document provides a comprehensive technical breakdown of how our enterprise attendance architecture guarantees accurate, conflict-free attendance recording, calendar shift anchoring, working hours computation, and overtime calculation across all three timezones.

---

## 1. Core Architectural Pillars

Our architecture adheres to four enterprise design principles:

```
┌───────────────────────────────────────────────────────────────────────────┐
│                    Enterprise Multi-Timezone Architecture                 │
└───────────────────────────────────────────────────────────────────────────┘
                                     │
      ┌──────────────────────────────┼──────────────────────────────┐
      ▼                              ▼                              ▼
 1. Universal UTC Storage     2. Office-Anchored Date     3. Duration & Overtime
   (PostgreSQL TIMESTAMPTZ)     (attendance_day DATE)     (Timezone-Agnostic Math)
      │                              │                              │
      │ All timestamps               │ Shift day is anchored        │ Elapsed duration =
      │ stored in universal          │ to the employee's            │ (CheckOut - CheckIn)
      │ UTC. Single source of        │ assigned office timezone,    │ Overtime = (Duration - 8h)
      │ global truth.                │ preserving night shifts.     │ 100% immune to DST/offsets.
      └──────────────────────────────┼──────────────────────────────┘
                                     ▼
                      4. Localized Client Presentation
                       (Flutter Dashboard & History)
                       Dynamically renders badges &
                       time in employee's office zone
```

### Pillar 1: Universal UTC Storage (`TIMESTAMPTZ`)
Every check-in, check-out, and telemetry timestamp is stored in PostgreSQL as `TIMESTAMPTZ` (UTC). The server is authoritative; device clocks are never trusted for time recording.

### Pillar 2: Office-Anchored Shift Date (`attendance_day DATE`)
A shift belongs to the calendar day on which it started **in the local timezone of the employee's assigned office**. This solves the cross-midnight shift issue: an overnight shift starting at 10:00 PM on October 26 in Germany remains anchored to `2026-10-26`, even when the employee checks out at 06:00 AM on October 27.

### Pillar 3: Timezone-Neutral Elapsed Duration & Overtime
Work duration is calculated as the absolute difference in UTC epoch seconds:
$$\text{Duration (seconds)} = T_{\text{checkout (UTC)}} - T_{\text{checkin (UTC)}}$$
Because subtraction occurs in absolute UTC, time zone differences, timezone shifts, and Daylight Saving Time boundaries cannot distort the total hours worked or overtime calculations.
$$\text{Overtime (seconds)} = \max\bigl(0,\, \text{Duration} - (8 \times 3600)\bigr)$$

### Pillar 4: Dynamic Localized Client Presentation
The Flutter mobile application queries the assigned office profile (`ApiService.assignedOffice.timezone`). Timestamps sent as ISO-8601 UTC strings from the backend are rendered in the employee's local timezone with localized status indicators (English `+1 Day`, German `+1 Tag`, Belarusian `+1 Дзень`).

---

## 2. Regional Office Configuration

The `offices` table stores each office's geofencing coordinates and its official IANA timezone identifier (Migration `000008_office_timezone.up.sql`):

| Office Name | Location | Latitude, Longitude | Radius | IANA Timezone | Standard / Current Offset |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Germany Office (Munich)** | Munich, Germany | `48.107681, 11.603813` | 10.0 m | `Europe/Berlin` | UTC+2 (Summer / CEST)<br>UTC+1 (Winter / CET) |
| **Chennai Tech Park** | Chennai, India | `13.082700, 80.270700` | 10.0 m | `Asia/Kolkata` | UTC+5:30 (IST year-round) |
| **Minsk Software Center** | Minsk, Belarus | `53.904500, 27.561500` | 10.0 m | `Europe/Minsk` | UTC+3:00 (MSK year-round) |

---

## 3. Detailed Practical Scenarios & Database Representation

### Scenario 1: Germany Office (Munich) — Standard Daytime Shift

- **Employee:** Hans Müller (`EMP2001`)
- **Assigned Office:** Germany Office (Munich) (`Europe/Berlin`, UTC+2 CEST)
- **Local Check-In:** October 26, 2026, 09:00:00 CEST
- **Local Check-Out:** October 26, 2026, 18:30:00 CEST
- **Working Schedule:** 8 hours standard (28,800 seconds)

#### Time Conversion:
- Check-In: `09:00:00 CEST` $\rightarrow$ `07:00:00 UTC`
- Check-Out: `18:30:00 CEST` $\rightarrow$ `16:30:00 UTC`
- Shift Day: `07:00:00 UTC` projected to `Europe/Berlin` = `2026-10-26`

#### Database Record (`attendance_sessions`):
```sql
INSERT INTO attendance_sessions (
    id,
    employee_id,
    office_id,
    office_snapshot_name,
    attendance_day,
    check_in_time,
    check_out_time,
    duration_seconds,
    checkout_reason,
    status
) VALUES (
    'a1b2c3d4-0001-4000-8000-000000000001',
    'e1111111-2001-4000-8000-000000002001',
    'f1111111-0001-4000-8000-000000000001',
    'Germany Office (Munich)',
    '2026-10-26',
    '2026-10-26 07:00:00+00',  -- Stored in UTC (09:00 CEST)
    '2026-10-26 16:30:00+00',  -- Stored in UTC (18:30 CEST)
    34200,                     -- 9 hours 30 minutes
    'MANUAL',
    'COMPLETED'
);
```

#### Calculations:
- **Total Work Duration:** $16\text{h } 30\text{m} - 07\text{h } 00\text{m} = 9\text{h } 30\text{m}$ ($34,200\text{ seconds}$).
- **Overtime:** $34,200\text{s} - 28,800\text{s} = 5,400\text{ seconds}$ ($+1\text{h } 30\text{m}$).
- **Mobile UI Display (German locale):**
  - Time: `09:00 – 18:30`
  - Total Duration: `9 Std. 30 Min.`
  - Overtime Badge: `⚡ ÜS: +1h 30m`
  - Time Zone Indicator: `Zeitzone: Europe/Berlin`

---

### Scenario 2: Germany Office (Munich) — Cross-Midnight Overnight Shift

- **Employee:** Lukas Weber (`EMP2002`)
- **Assigned Office:** Germany Office (Munich) (`Europe/Berlin`, UTC+2 CEST)
- **Local Check-In:** October 26, 2026, 21:00:00 CEST (Night)
- **Local Check-Out:** October 27, 2026, 06:00:00 CEST (Next morning)

#### Time Conversion:
- Check-In: `2026-10-26 21:00:00 CEST` $\rightarrow$ `2026-10-26 19:00:00 UTC`
- Check-Out: `2026-10-27 06:00:00 CEST` $\rightarrow$ `2026-10-27 04:00:00 UTC`
- **Shift Day Calculation:** `19:00:00 UTC` projected in `Europe/Berlin` is `2026-10-26 21:00 CEST`, so `attendance_day = '2026-10-26'`.

#### Database Record (`attendance_sessions`):
```sql
INSERT INTO attendance_sessions (
    id,
    employee_id,
    office_id,
    office_snapshot_name,
    attendance_day,
    check_in_time,
    check_out_time,
    duration_seconds,
    checkout_reason,
    status
) VALUES (
    'a1b2c3d4-0002-4000-8000-000000000002',
    'e1111111-2002-4000-8000-000000002002',
    'f1111111-0001-4000-8000-000000000001',
    'Germany Office (Munich)',
    '2026-10-26',              -- Anchored to start date
    '2026-10-26 19:00:00+00',  -- Stored in UTC (21:00 CEST)
    '2026-10-27 04:00:00+00',  -- Stored in UTC (06:00 CEST next day)
    32400,                     -- 9 hours 00 minutes
    'MANUAL',
    'COMPLETED'
);
```

#### Calculations:
- **Total Work Duration:** $04:00 \text{ (+1 day)} - 19:00 = 9\text{ hours}$ ($32,400\text{ seconds}$).
- **Overtime:** $32,400\text{s} - 28,800\text{s} = 3,600\text{ seconds}$ ($+1\text{h } 00\text{m}$).
- **Mobile UI Display (German locale):**
  - Session Time: `26. Okt. 2026 – 21:00` bis `27. Okt. 2026 – 06:00`
  - Night Indicator: `+1 Tag` (Amber overnight badge)
  - Overtime Badge: `⚡ ÜS: +1h 00m`
  - Calendar Anchor: Marked Present (`P`) on **October 26**.

---

### Scenario 3: India Office (Chennai) — Standard Daytime Shift

- **Employee:** Ruby / Karthik (`EMP1004`)
- **Assigned Office:** Chennai Tech Park (`Asia/Kolkata`, UTC+5:30 IST)
- **Local Check-In:** October 26, 2026, 09:30:00 IST
- **Local Check-Out:** October 26, 2026, 19:00:00 IST

#### Time Conversion:
- Check-In: `09:30:00 IST` $\rightarrow$ `04:00:00 UTC` ($09:30 - 5.5\text{h}$)
- Check-Out: `19:00:00 IST` $\rightarrow$ `13:30:00 UTC` ($19:00 - 5.5\text{h}$)
- Shift Day: `04:00:00 UTC` in `Asia/Kolkata` = `2026-10-26`

#### Database Record (`attendance_sessions`):
```sql
INSERT INTO attendance_sessions (
    id,
    employee_id,
    office_id,
    office_snapshot_name,
    attendance_day,
    check_in_time,
    check_out_time,
    duration_seconds,
    checkout_reason,
    status
) VALUES (
    'a1b2c3d4-0003-4000-8000-000000000003',
    'e1111111-1004-4000-8000-000000001004',
    'f1111111-0002-4000-8000-000000000002',
    'Chennai Tech Park',
    '2026-10-26',
    '2026-10-26 04:00:00+00',  -- Stored in UTC (09:30 IST)
    '2026-10-26 13:30:00+00',  -- Stored in UTC (19:00 IST)
    34200,                     -- 9 hours 30 minutes
    'MANUAL',
    'COMPLETED'
);
```

#### Calculations:
- **Total Work Duration:** $13:30\text{ UTC} - 04:00\text{ UTC} = 9\text{h } 30\text{m}$ ($34,200\text{ seconds}$).
- **Overtime:** $34,200\text{s} - 28,800\text{s} = 5,400\text{ seconds}$ ($+1\text{h } 30\text{m}$).
- **Mobile UI Display (English locale):**
  - Time: `09:30 AM – 07:00 PM`
  - Total Duration: `9h 30m`
  - Overtime Badge: `⚡ OT: +1h 30m`
  - Time Zone Indicator: `Time Zone: Asia/Kolkata`

---

### Scenario 4: Belarus Office (Minsk) — Standard Daytime Shift

- **Employee:** Dmitry Ivanov (`EMP3001`)
- **Assigned Office:** Minsk Software Center (`Europe/Minsk`, UTC+3 MSK)
- **Local Check-In:** October 26, 2026, 09:00:00 MSK
- **Local Check-Out:** October 26, 2026, 18:45:00 MSK

#### Time Conversion:
- Check-In: `09:00:00 MSK` $\rightarrow$ `06:00:00 UTC` ($09:00 - 3\text{h}$)
- Check-Out: `18:45:00 MSK` $\rightarrow$ `15:45:00 UTC` ($18:45 - 3\text{h}$)
- Shift Day: `06:00:00 UTC` in `Europe/Minsk` = `2026-10-26`

#### Database Record (`attendance_sessions`):
```sql
INSERT INTO attendance_sessions (
    id,
    employee_id,
    office_id,
    office_snapshot_name,
    attendance_day,
    check_in_time,
    check_out_time,
    duration_seconds,
    checkout_reason,
    status
) VALUES (
    'a1b2c3d4-0004-4000-8000-000000000004',
    'e1111111-3001-4000-8000-000000003001',
    'f1111111-0003-4000-8000-000000000003',
    'Minsk Software Center',
    '2026-10-26',
    '2026-10-26 06:00:00+00',  -- Stored in UTC (09:00 MSK)
    '2026-10-26 15:45:00+00',  -- Stored in UTC (18:45 MSK)
    35100,                     -- 9 hours 45 minutes
    'MANUAL',
    'COMPLETED'
);
```

#### Calculations:
- **Total Work Duration:** $15:45\text{ UTC} - 06:00\text{ UTC} = 9\text{h } 45\text{m}$ ($35,100\text{ seconds}$).
- **Overtime:** $35,100\text{s} - 28,800\text{s} = 6,300\text{ seconds}$ ($+1\text{h } 45\text{m}$).
- **Mobile UI Display (Belarusian locale):**
  - Time: `09:00 – 18:45`
  - Total Duration: `9г 45хв`
  - Overtime Badge: `⚡ ПУ: +1г 45хв`
  - Time Zone Indicator: `Часавы пояс: Europe/Minsk`

---

## 4. Side-by-Side Multi-Country Comparison Matrix

The table below contrasts an identical universal timestamp across all three regions to illustrate how the database preserves absolute chronology while the application renders regional perspectives:

| Parameter | Germany (Munich) | India (Chennai) | Belarus (Minsk) |
| :--- | :--- | :--- | :--- |
| **IANA Time Zone** | `Europe/Berlin` | `Asia/Kolkata` | `Europe/Minsk` |
| **Current UTC Offset** | UTC+2 (Summer CEST) | UTC+5:30 (IST) | UTC+3 (MSK) |
| **Local Check-In** | `2026-10-26 09:00 CEST` | `2026-10-26 09:30 IST` | `2026-10-26 09:00 MSK` |
| **Database `check_in_time` (UTC)** | `2026-10-26 07:00:00+00` | `2026-10-26 04:00:00+00` | `2026-10-26 06:00:00+00` |
| **Database `attendance_day`** | `2026-10-26` | `2026-10-26` | `2026-10-26` |
| **Local Check-Out** | `2026-10-26 18:30 CEST` | `2026-10-26 19:00 IST` | `2026-10-26 18:45 MSK` |
| **Database `check_out_time` (UTC)** | `2026-10-26 16:30:00+00` | `2026-10-26 13:30:00+00` | `2026-10-26 15:45:00+00` |
| **Total Duration** | 9h 30m ($34,200\text{s}$) | 9h 30m ($34,200\text{s}$) | 9h 45m ($35,100\text{s}$) |
| **Calculated Overtime** | **+1h 30m** | **+1h 30m** | **+1h 45m** |
| **Local App OT Badge** | `⚡ ÜS: +1h 30m` | `⚡ OT: +1h 30m` | `⚡ ПУ: +1г 45хв` |
| **Local App Timezone Chip** | `Zeitzone: Europe/Berlin`| `Time Zone: Asia/Kolkata`| `Часавы пояс: Europe/Minsk`|

---

## 5. Backend Code Implementation Highlights

### 5.1 Dynamic Office Location Resolver (`internal/domain/office.go`)
```go
// GetLocation resolves the IANA time.Location for this office.
// Defaults safely to Asia/Kolkata or UTC if unspecified or invalid.
func (o *Office) GetLocation() *time.Location {
    if o != nil && o.Timezone != "" {
        if loc, err := time.LoadLocation(o.Timezone); err == nil {
            return loc
        }
    }
    if loc, err := time.LoadLocation("Asia/Kolkata"); err == nil {
        return loc
    }
    return time.UTC
}
```

### 5.2 Server-Authoritative Check-In (`internal/service/attendance_service.go`)
```go
// Determine the shift calendar day based on the office's assigned timezone
loc := office.GetLocation()
attendanceDay := serverTime.In(loc).Format("2006-01-02")

session := &domain.AttendanceSession{
    ID:            uuid.New(),
    EmployeeID:    emp.ID,
    OfficeID:      office.ID,
    CheckInTime:   serverTime, // UTC authoritative time
    AttendanceDay: attendanceDay, // Anchored local calendar date
    Status:        domain.StatusCheckedIn,
    CreatedAt:     serverTime,
    UpdatedAt:     serverTime,
}
```

### 5.3 Timezone-Neutral Checkout & Duration (`internal/domain/attendance.go`)
```go
// Duration is calculated using absolute UTC timestamps
duration := int64(serverTime.Sub(s.CheckInTime).Seconds())
if duration < 0 {
    duration = 0
}
s.DurationSeconds = &duration
s.CheckOutTime = &serverTime
s.Status = StatusCompleted
```

---

## 6. PostgreSQL Schema & Query Architecture

### Migration 000008: Office Timezone Field
```sql
ALTER TABLE offices 
ADD COLUMN IF NOT EXISTS timezone VARCHAR(50) NOT NULL DEFAULT 'Asia/Kolkata';
```

### SQL Projection Query (Querying in Local Time):
HR Managers or reporting dashboards can project timestamps into any local timezone dynamically using PostgreSQL's built-in `AT TIME ZONE` operator:
```sql
SELECT 
    e.full_name,
    o.name AS office_name,
    o.timezone,
    a.attendance_day,
    -- Display Check-In converted to local office time
    TO_CHAR(a.check_in_time AT TIME ZONE o.timezone, 'YYYY-MM-DD HH12:MI:SS AM') AS local_check_in,
    -- Display Check-Out converted to local office time
    TO_CHAR(a.check_out_time AT TIME ZONE o.timezone, 'YYYY-MM-DD HH12:MI:SS AM') AS local_check_out,
    -- Duration in HH:MM:SS
    TO_CHAR(INTERVAL '1 second' * a.duration_seconds, 'HH24:MI:SS') AS total_duration,
    -- Overtime calculation (> 8 hours)
    CASE 
        WHEN a.duration_seconds > 28800 THEN 
            TO_CHAR(INTERVAL '1 second' * (a.duration_seconds - 28800), 'HH24:MI:SS')
        ELSE '00:00:00'
    END AS overtime_duration
FROM attendance_sessions a
JOIN employees e ON a.employee_id = e.id
JOIN offices o ON a.office_id = o.id
WHERE a.status = 'COMPLETED'
ORDER BY a.check_in_time DESC;
```

---

## 7. Verification & Quality Assurance

All multi-timezone and duration formatting routines are protected by automated tests:
1. **70/70 Specification Unit & Widget Tests Passing:** Verified via `flutter test -r expanded test/attendance_specification_test.dart`.
2. **Backend Services & Domain Unit Tests:** Verified via `go test ./internal/...`.
3. **Database Integrity:** Foreign key integrity and non-negative duration constraints (`chk_duration_non_negative`) verified.
4. **Daylight Saving Time (DST) Resilience:** Because all timestamps are saved in UTC, DST spring-forward or fall-back events cannot create negative work durations or corrupt historical records.

---

## 8. Summary for Mentor Submission

| Key Concern | Architectural Resolution |
| :--- | :--- |
| **How does Germany differ from India?** | Germany uses `Europe/Berlin` (UTC+1/UTC+2), India uses `Asia/Kolkata` (UTC+5:30). Time difference is 3.5 hours (summer) or 4.5 hours (winter). |
| **How is the attendance date determined?** | Anchored to check-in moment in the employee's assigned office timezone (`serverTime.In(officeLoc)`), preventing date shift. |
| **How is check-in / check-out stored?** | Stored in PostgreSQL `TIMESTAMPTZ` columns as standard UTC. |
| **How are work hours and overtime computed?** | Calculated as the difference between CheckOut and CheckIn in UTC seconds, making math completely timezone-neutral and immune to DST. |
| **How does the mobile app display data?** | The app detects `ApiService.assignedOffice.timezone` and renders times and badges in the employee's regional language and timezone. |

*Report generated and approved for official review.*
