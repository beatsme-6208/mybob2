# Teacher Letter Of Appointment Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Letter Of Appointment Maintenance (STC653CL / STC653)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCLAP, STCMST, SCHUSR, MENUPRF, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

Five database files are accessed by the STC653 module. The central entity is the
**Teacher Letter Of Appointment** record (STCLAP), which this module reads, writes,
and deletes directly. The other files are read-only reference stores used for
validation, name resolution, audit stamping, and the screen header.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Teacher Letter Of Appointment | STCLAP | SCSRC | 2-part key: Teacher Number, LA Effective Date (YMD); scans positioned by Teacher Number only | Central -- browsed (roll keys), existence-checked, written (insert and update), deleted (Cmd24) |
| Teacher Master | STCMST | SCSRC | Teacher Number (STCNUM) | Validation of teacher number; source of the three name parts and the joined/quit dates |
| School User | SCHUSR | SCSRC | Internal User Number | Resolves the creating/updating user names shown on the maintenance screen |
| Menu User Preference | MENUPRF | SCSRC | OS User ID (QUSER) | Source of the internal user number stamped on every write (0 when not found) |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Letter Of Appointment And Reference Masters

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LETTER_OF_APPOINTMENT {
        numeric TeacherNumber FK
        numeric LAEffectiveDate
        numeric LAEndDate
        numeric LASignedDate
        decimal PeakHours
        decimal NonPeakHours
        numeric CreatedBy FK
        numeric CreatedDate
        numeric CreatedTime
        numeric UpdatedBy FK
        numeric UpdatedDate
        numeric UpdatedTime
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleLastName
        string OtherName
        numeric JoinedDate
        numeric QuitDate
    }
    SCHOOL_USER {
        numeric InternalNumber PK
        string UserName
    }
    MENU_USER_PREFERENCE {
        string OsUserId PK
        numeric InternalNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    LETTER_OF_APPOINTMENT }o--|| TEACHER_MASTER : "held by teacher"
    LETTER_OF_APPOINTMENT }o--o| SCHOOL_USER : "created by"
    LETTER_OF_APPOINTMENT }o--o| SCHOOL_USER : "updated by"
    MENU_USER_PREFERENCE ||--o{ LETTER_OF_APPOINTMENT : "supplies audit user number"
    SYSTEM_CONTROL ||--o{ LETTER_OF_APPOINTMENT : "screen header for"
```

> **Rendering note:** the two "created by / updated by" lines both point to the School
> User store; the record stores internal user numbers, and the names are resolved at
> display time (blank if the user no longer exists). The Menu User Preference store
> supplies the internal user number at start-up (zero when the OS user has no
> record).

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where known, data
type, key designation, and a note. Fields marked "Unable to determine from source
code" are not provable from the staged sources.

---

### 3.1 Teacher Letter Of Appointment (STCLAP)

**Purpose:** The central data store. Each record registers a teacher's letter of
appointment: from an effective date, optionally to an end date, with an optional
signed date and the weekly teaching hours split into peak and non-peak. STC653 reads,
writes, and deletes this file directly.

> **Gap:** the STCLAP physical file source is not staged. The fields below are those
> provable from STC653.RPG usage only. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | Part 1 (from CHAIN/SETLL usage) | References Teacher Master (STCMST) |
| LA Effective Date | STLAED | Numeric 8,0 (YYYYMMDD) | Part 2 (from CHAIN usage) | Displayed DD/MM/YYYY via DAT507 |
| LA End Date | STLAND | Numeric 8,0 (YYYYMMDD) | -- | Blank/0 = open-ended (treated as 99999999 in period tests) |
| LA Signed Date | STLAPD | Numeric 8,0 (YYYYMMDD) | -- | Optional; must precede the end date |
| Peak Hours | STLPKH | Numeric 7,2 | -- | 0 to 60 |
| Non-Peak Hours | STLNPH | Numeric 7,2 | -- | 0 to 60; total with peak at most 60 |
| Created By | STLCID | Numeric 5,0 | -- | Internal user number; name via School User |
| Created Date | STLCDT | Numeric 8,0 (YYYYMMDD) | -- | Displayed DD/MM/YYYY |
| Created Time | STLCTI | Numeric 6,0 (HHMMSS) | -- | -- |
| Updated By | STLUID | Numeric 5,0 | -- | Internal user number; name via School User |
| Updated Date | STLUDT | Numeric 8,0 (YYYYMMDD) | -- | Displayed DD/MM/YYYY |
| Updated Time | STLUTI | Numeric 6,0 (HHMMSS) | -- | -- |

Key note: the program chains by (Teacher Number, LA Effective Date) and positions
the active-LA and clash scans by Teacher Number only. The physical key definition is
inferred from these usages; the file definition itself is not staged.

---

### 3.2 Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only in this module; used to validate the
teacher number, resolve the display name (three name parts assembled by SST508), and
show the joined and quit dates on the maintenance screen.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK | Chained for validation |
| First Name | STFNAM | Char 12 | -- | Name part 1 for SST508 |
| Middle / Last Name | STLNAM | Char 16 | -- | Name part 2 for SST508 |
| Other Name | STONAM | Char 16 | -- | Name part 3 for SST508 |
| Joined Date | STJDAT | Numeric 8,0 (YYYYMMDD) | -- | Displayed DD/MM/YYYY on SCRN2 (green) |
| Quit Date | STQDAT | Numeric 8,0 (YYYYMMDD) | -- | Displayed DD/MM/YYYY on SCRN2 (green) |

(Staged layout: 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf)

---

### 3.3 School User (SCHUSR)

**Purpose:** Register of school user accounts. Read-only in this module; used to
resolve the creating/updating user names displayed on the maintenance screen (blank
if the user no longer exists).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Internal User Number | (chained key) | Numeric 5,0 | PK | Matches STLCID / STLUID |
| User Name | SCHNAM | Char 40 | -- | Displayed on SCRN2 |

(Staged layout: 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf)

---

### 3.4 Menu User Preference (MENUPRF)

**Purpose:** Maps an OS user ID to an internal user number and menu preferences.
Read-only in this module; used at start-up to obtain the internal user number that is
stamped on every write. When the OS user has no record, the number used is zero.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| OS User ID | (chained key = QUSER) | Char 10 | PK | The current IBM i user ID |
| Internal User Number | MENUSR | Numeric 5,0 | -- | Stamped as STLCID/STLUID on writes |

(Staged layout: 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf)

---

### 3.5 System Control (MENUCTL)

**Purpose:** Provides the centred system name (CTLCTR) and the screen title (CTLSCR)
shown on both screens. Read at program start-up; no writes.

(Staged layout: 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf)

---

## 4. Relationship Descriptions

| ID | Source Entity | Target Entity | Physical Path | Cardinality | Status | Evidence |
|---|---|---|---|---|---|---|
| R-001 | Letter Of Appointment | Teacher Master | STCLAP -> STCMST | Many-to-one, read-only | Confirmed | STC653 chains the Teacher Master by Teacher Number on both screens and during browse; name assembled by SST508; joined/quit dates displayed. |
| R-002 | Letter Of Appointment | School User | STCLAP (STLCID, STLUID) -> SCHUSR | Many-to-one, read-only | Confirmed | Creating and updating user names resolved by chaining SCHUSR at display time; blank when the user no longer exists. |
| R-003 | Menu User Preference | Letter Of Appointment | MENUPRF -> (internal user number stamped on) STCLAP | One-to-many, read (indirect) | Confirmed | At start-up the internal user number is read from MENUPRF by OS user ID and stamped on every write; zero when not found. |
| R-004 | System Control | (screen header) | MENUCTL | n/a (screen header) | Confirmed | Both screens display the centred system name and screen title from System Control. Read at program start-up. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| 2-part composite lookup key | The LA record is addressed by Teacher Number + LA Effective Date (YMD). The same teacher can therefore carry several LA records distinguished by effective date, and the no-clash rule (application-enforced) keeps them a clean timeline. |
| Writes and deletes in this module | STC653 writes STCLAP directly (UPDATR, WRITER, DELET). It is the only module in this batch that performs deletes. There is no commit control (COMMIT) in the staged source. |
| Application-enforced invariants | The no-active-duplicate and no-clash rules are enforced in code (SETLL/READ scan), not by database constraints (the file definition is not staged, so database keys cannot be confirmed). |
| Open-ended dates by zero/blank | A zero end date is treated as open-ended; period tests substitute 99999999 for it. |
| Sequential browse | Roll keys use SETOF/READ and SETOF/READP (sequential access) with manual repositioning at the ends -- fine for small files, O(n) per reposition for large ones. |
| Dates converted at runtime | All stored dates are 8-digit YYYYMMDD numerics; DAT507 converts to/from the DD/MM/YYYY screen format. The system date comes from DAT508 (converted once at start-up). |
| Audit by internal number | The record stores internal user numbers, not user IDs; names are looked up at display time, so the display degrades gracefully if a user account is removed. The number itself can be 0 (no MENUPRF record). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCLAP file definition not staged | The physical file source for the central entity is absent from staging. Full layout, all key definitions, and record length cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| No commit control visible | The staged source has no COMMIT statements; the insert/update/delete run in the default unit of work, but the transaction boundary cannot be fully confirmed without the build definition. | Needs confirmation before migration |
| No database-level referential integrity | R-001 to R-003 are application-enforced. Direct database operations can create LA records with invalid teacher references. | Data integrity risk |
| No access gate and user-0 audit | The module has no SGM580 check and stamps writes with user 0 when the OS user has no MENUPRF record. | Security and audit-attribution risk; see Business Rules Wiki BR-001/BR-002 |
| Clash scan is O(n) per save | The clash check scans all LA records of the same teacher on every save. | Performance risk if LA history grows very large |
| Shared date and lookup utilities | DAT507, DAT508, DAT506, SGM525, SST508, DEV500 are external shared programs required for date handling, lookups, and lock handling. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Letter Of Appointment and reference masters (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder
> once the image has been rendered from the Mermaid source above.

---

*Document standard: Business View v2 | Source session: December 2026*
*Field names and types traced to staged source: STC653.RPG plus staged reference layouts (STCMST.pf, SCHUSR.pf, MENUPRF.pf, MENUCTL.pf)*
