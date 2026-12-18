# Maintain Relief Teacher Fee Code
## Entity Relationship Diagram (Business View)

> **Module:** Maintain Relief Teacher Fee Code (STC708CL / STC708)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** STC708FM, STCRTF, STCMST, SGMCCT, SGMCCTL1, TBLFLD, MENUCTL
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
| Relief Teacher Fee Code | STCRTF | STRTC# + STRCRS + STCTYP + STRSDT | The record to be maintained (read-only here) |
| Teacher | STCMST | STCNUM | Validates teacher; name components for display |
| Course | SGMCCT | SGCNUM (default key) / SGCSNM (key CRSTBL) | Resolves course short name to number and description |
| Course (extended) | SGMCCTL1 | (Unable to determine from source code) | Opened by the program, not referenced in visible logic |
| Code Table | TBLFLD | TBLNAM + TBLVAL | Validates course type (partition SGUTYP) |
| Menu Control | MENUCTL | (record 1) | Screen and system titles |

## 2. ERD Diagrams

### Figure 1 -- Entity Relationship Diagram

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER ||--o{ RELIEF_TEACHER_FEE_CODE : "has fee code per course and month"
    COURSE ||--o{ RELIEF_TEACHER_FEE_CODE : "referenced by"
    CODE_TABLE ||--o{ RELIEF_TEACHER_FEE_CODE : "validates course type in"

    TEACHER {
        number TeacherNumber
        string FirstName
        string LastOrMaidenName
    }
    COURSE {
        number CourseNumber
        string CourseShortName
        string CourseDescription
        char RecordStatus
    }
    RELIEF_TEACHER_FEE_CODE {
        number TeacherNumber
        number CourseNumber
        char CourseType
        string CourseCode
        string CommissionCode
        date StartDate
    }
    CODE_TABLE {
        string PartitionName
        string CodeValue
        string Description
        char IsActive
    }
```

Note: STCRTF has no staged DDS; its fields and key are derived from the
RPG usage (key list, roll reads and field copies).

## 3. Entity Definitions

### 3.1 Relief Teacher Fee Code (STCRTF)

No staged DDS; fields below are those referenced by the RPG program.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| STRTC# | 5 0 (numeric) | Teacher number -- key part 1 |
| STRCRS / STCNUM | 6 0 (numeric) | Course number -- key part 2 (both names are copied to the screen in the two roll paths) |
| STCTYP | 1 (alpha) | Course type -- key part 3 |
| STCCDE | 8 (alpha) | Course (short name) code on the record |
| STRSDT | 8 0 (YYYYMMDD) | Start / effective date -- key part 4 |

The commission-code field of the record is referenced only in commented-out
code (see STC708 Technical Observations).

### 3.2 Teacher (STCMST)

| Field | Type | Business meaning |
|---|---|---|
| STCNUM | 5 0 | Teacher number -- key |
| STFNAM | 12 | First name (surname) |
| STLNAM | 16 | Middle or last name |
| STONAM | 16 | Last or maiden name |

Name components are assembled into the display name by SST508.

### 3.3 Course (SGMCCT)

| Field | Type | Business meaning |
|---|---|---|
| SGCNUM | 6 0 | Course number -- default key |
| SGBNUM | 3 0 | Course base number |
| SGCDSC | 40 | Course description (displayed) |
| SGCSNM | 8 | Course short name -- key of the CRSTBL key rename |
| SGCTYP | 2 | Course type |
| SGCSTS | 1 | Record status (A=Active, I=Inactive) |

Only the fields relevant to this module are listed; the staged DDS contains
the full course master layout.

### 3.4 Code Table (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| TBLNAM | 6 | Partition name (SGUTYP for this module) -- key part 1 |
| TBLVAL | 6 | Code value -- key part 2 |
| TBLDSC | 35 | Description (displayed) |
| TBLYN | 1 | Active flag ("Y" required for a valid type) |

### 3.5 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40 | System name |
| CTLCTR | 40 | System name centered (screen header) |
| CTLSHT | 10 | Short name |
| CTLSCR | 78 | Screen name / command text line |
| CTLUS1..CTLUS5 | 10 | Fastpath user values |

## 4. Relationship Descriptions

- **TEACHER to RELIEF_TEACHER_FEE_CODE**: one teacher can have fee-code
  records for many courses, course types and effective months; the key
  (teacher, course, type, effective date) must be unique.
- **COURSE to RELIEF_TEACHER_FEE_CODE**: the fee-code record references a
  course by number; the course short name keyed by the user is resolved to
  the course number through the course master.
- **CODE_TABLE to RELIEF_TEACHER_FEE_CODE**: the course type on the record
  is validated against the active values of the SGUTYP partition; the
  default character "?" resolves to the partition default.

## 5. Key Design Notes

- STCRTF is opened read-only (IF) by this module; the program never writes
  to it. All updates happen in the maintenance program STC709 (Not found).
- The course master is accessed through two keys: the default key (course
  number) for name display and the CRSTBL key rename (course short name)
  for the user's keyed code.
- MENUCTL is opened, record 1 is chained, and the file is closed again --
  it is a one-record control file.

## 6. Known Gaps and Migration Notes

- STCRTF has no staged DDS; field lengths beyond the key fields are
  Unable to determine from source code.
- SGMCCTL1 is opened but unused in the visible logic; its role is Unable to
  determine from source code.
- When migrating, the read-only selection screen and the STC709 maintenance
  screen should be combined, and the double course master keying simplified
  to a single searchable course field.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation of staged source |
