# Tchr Entitlement Type Entitlement
## Entity Relationship Diagram (Business View)

> **Module:** Tchr Entitlement Type Entitlement (STC707CL / STC707)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** STC707FM, STCEMT, STCMST, STCMSX, SCHUSR, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Teacher Entitlement | STCEMT | STETC# + STETYP + STESDT | The maintained record: entitlement type and period per teacher |
| Teacher | STCMST | STCNUM | Validates teacher existence and active status (quit date) |
| Teacher Extension | STCMSX | STCNUM | Provides the alias name displayed on screen |
| School User | SCHUSR | SCHNUM | Resolves audit user numbers to names |
| Menu Control | MENUCTL | (record 1) | Screen and system titles |

## 2. ERD Diagrams

### Figure 1 -- Entity Relationship Diagram

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER ||--o{ TEACHER_ENTITLEMENT : "has entitlement per type and month"
    TEACHER ||--o| TEACHER_EXTENSION : "extended by"
    SCHOOL_USER }o--o{ TEACHER_ENTITLEMENT : "creates and updates"

    TEACHER {
        number TeacherNumber
        string FirstAndSurname
        string LastOrMaidenName
        date JoinedDate
        date QuitDate
    }
    TEACHER_EXTENSION {
        number TeacherNumber
        string AliasName
        char Citizenship
    }
    TEACHER_ENTITLEMENT {
        number TeacherNumber
        char EntitlementType
        date EffectiveDate
        date EndDate
        number CreatedBy
        date CreatedDate
        time CreatedTime
        number UpdatedBy
        date UpdatedDate
        time UpdatedTime
    }
    SCHOOL_USER {
        number UserNumber
        string UserName
    }
```

Note: STCEMT has no staged DDS; its fields and key are derived from the RPG
usage (keyed chain and update statements) and the screen layout.

## 3. Entity Definitions

### 3.1 Teacher Entitlement (STCEMT)

No staged DDS for this file; fields below are those referenced by the RPG
program. Lengths for the key fields follow the screen fields bound to them.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| STETC# | 5 0 (numeric) | Teacher number -- key part 1 |
| STETYP | 1 (alpha) | Entitlement type (D=Days, H=Hours) -- key part 2 |
| STESDT | 8 0 (YYYYMMDD) | Effective date (keyed as YYYYMM) -- key part 3 |
| STEEDT | 8 0 (YYYYMMDD) | End date (last day of the end month, or 0) |
| STEECM | 5 0 | Created by (user number) |
| STEECD | 8 0 | Created date |
| STEECH | 6 0 | Created time |
| STEEUM | 5 0 | Updated by (user number) |
| STEEUD | 8 0 | Updated date |
| STEEUH | 6 0 | Updated time |

### 3.2 Teacher (STCMST)

| Field | Type | Business meaning |
|---|---|---|
| STCNUM | 5 0 | Teacher number -- key |
| STFNAM | 12 | First name (surname) |
| STLNAM | 16 | Middle or last name |
| STONAM | 16 | Last or maiden name |
| STJDAT | 8 0 | Joined date |
| STQDAT | 8 0 | Quit date (non-zero = not active) |

Only the fields relevant to this module are listed; the staged DDS contains
the full teacher master layout.

### 3.3 Teacher Extension (STCMSX)

| Field | Type | Business meaning |
|---|---|---|
| STCNUM | 5 0 | Teacher number -- key |
| STASNM | 44 | Teacher alias name (displayed on screen) |
| STCITZ | 1 | Citizenship |

### 3.4 School User (SCHUSR)

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | 5 0 | User number -- key |
| SCHNAM | 30 | User name (shown in the audit trail) |

### 3.5 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40 | System name |
| CTLCTR | 40 | System name centered (screen header) |
| CTLSHT | 10 | Short name |
| CTLSCR | 78 | Screen name / command text line |
| CTLUS1..CTLUS5 | 10 | Fastpath user values |

## 4. Relationship Descriptions

- **TEACHER to TEACHER_ENTITLEMENT**: one teacher can hold multiple
  entitlement records -- one per entitlement type (D or H) per effective
  month. The program enforces the one-record-per-key rule by rejecting
  duplicates on the (teacher, type, effective date) key.
- **TEACHER to TEACHER_EXTENSION**: a teacher has at most one extension
  record; the program tolerates its absence (blank alias name).
- **SCHOOL_USER to TEACHER_ENTITLEMENT**: the creating and updating users are
  stored as user numbers that resolve to names in the school user master;
  the resolution is display-only and tolerates missing users (blank name).

## 5. Key Design Notes

- STCEMT is the only file opened for update; the update statement writes
  only the end date and the three update audit fields.
- The audit pair (created by/date/time, updated by/date/time) follows the
  system-wide pattern of storing the school user number plus name, date and
  time, with names resolved at display time from SCHUSR.
- MENUCTL is opened, record 1 is chained, and the file is closed again -- it
  is a one-record control file.

## 6. Known Gaps and Migration Notes

- STCEMT has no staged DDS; field lengths beyond the key fields are
  Unable to determine from source code.
- The add-record program (STC733) is the only writer of new STCEMT records
  and is Not found in staging; its audit field population (STEECM/STEECD/
  STEECH) is therefore not verifiable.
- When migrating, consider replacing the effective-month key with a true
  date range (start/end) per teacher per entitlement type, and a change
  history table instead of last-update fields.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation of staged source |
