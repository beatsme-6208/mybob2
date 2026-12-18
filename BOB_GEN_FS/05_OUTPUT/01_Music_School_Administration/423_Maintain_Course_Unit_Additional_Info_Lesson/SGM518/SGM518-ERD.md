# Maintain CourseUnit AddnInfo-Lessn
## Entity Relationship Diagram (Business View)

> **Module:** Maintain CourseUnit AddnInfo-Lessn (SGM518CL / SGM518)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SGM518FM, SGMCCA, SGMCCU (via logical file SGMCCUL1), GLCNTL, OPTIONS, SCHUSR, MENUCTL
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
| Course Unit Additional Info | SGMCCA | SGANUM | The maintained record (lessons/month, age from/to, audit) |
| Course Unit | SGMCCU | SGUNUM (physical) / SGUSNM (logical file SGMCCUL1) | Validation, number/description resolution, paging |
| G/L Control | GLCNTL | (single record) | Supplies the company number |
| System Option | OPTIONS | CTLQS# | 8430 = max lessons/month (8433 retired) |
| School User | SCHUSR | SCHNUM | Resolves audit user numbers to names |
| Menu Control | MENUCTL | (record 1) | Screen and system titles |

## 2. ERD Diagrams

### Figure 1 -- Entity Relationship Diagram

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_UNIT ||--o| COURSE_UNIT_ADDITIONAL_INFO : "extended by"
    SCHOOL_USER }o--o{ COURSE_UNIT_ADDITIONAL_INFO : "creates and updates"
    SYSTEM_OPTION ||--o{ COURSE_UNIT_ADDITIONAL_INFO : "limits lessons per month"

    COURSE_UNIT {
        number CourseUnitNumber
        string ShortName
        string Description
        number CourseNumber
        char ClassType
        number MaximumSize
        number MinimumSize
    }
    COURSE_UNIT_ADDITIONAL_INFO {
        number CourseUnit
        number NoOfLessonsPerMonth
        number AgeFrom
        number AgeTo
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
    SYSTEM_OPTION {
        number OptionNumber
        number NumericValue
    }
```

## 3. Entity Definitions

### 3.1 Course Unit Additional Info (SGMCCA)

| Field | Type | Business meaning |
|---|---|---|
| SGANUM | 6 0 | Course unit number -- key |
| SGALE# | 2 0 | No. of lessons per month (maintained here) |
| SGAAFR | 5 2 | Age from (written zero by this program) |
| SGAATO | 5 2 | Age to (written zero by this program) |
| SGACDT | 8 0 | Created date |
| SGACTI | 6 0 | Created time |
| SGACID | 5 0 | Created by (user number) |
| SGAUDT | 8 0 | Updated date |
| SGAUTI | 6 0 | Updated time |
| SGAUID | 5 0 | Updated by (user number) |

### 3.2 Course Unit (SGMCCU)

SGM518 does not open SGMCCU directly; it uses the logical file SGMCCUL1,
which re-keys the course unit master by the short name (SGUSNM).

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | 6 0 | Course unit number (physical key) |
| SGCNUM | 6 0 | Course number |
| SGULVL | 2 0 | Level number |
| SGUTYP | 1 | Class type |
| SGUDSC | 40 | Description (displayed) |
| SGUSNM | 8 | Short name (SGMCCUL1 key; the user's "Course Unit Code") |
| SGUMAX | 3 0 | Maximum size |
| SGUMIN | 3 0 | Minimum size |

Only the fields relevant to this module are listed; the staged DDS
contains the full course unit master layout.

### 3.3 G/L Control (GLCNTL)

| Field | Type | Business meaning |
|---|---|---|
| GLCMP# | (per staged DDS) | G/L company number taken from the single record |

### 3.4 System Option (OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| CTLQS# | 4S 0 | Question/option number (8430 for this module) -- key |
| CTLQNV | 10S 3 | Numeric value (max lessons per month) |

Option 8433 (minimum lessons) is retired (commented out, revision 24014).

### 3.5 School User (SCHUSR)

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | 5 0 | User number -- key |
| SCHNAM | 30 | User name (shown in the audit trail) |

### 3.6 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40 | System name |
| CTLCTR | 40 | System name centered (screen header) |
| CTLSHT | 10 | Short name |
| CTLSCR | 78 | Screen name / command text line |
| CTLUS1..CTLUS5 | 10 | Fastpath user values |

## 4. Relationship Descriptions

- **COURSE_UNIT to COURSE_UNIT_ADDITIONAL_INFO**: at most one additional-
  info record per course unit; the program creates it on first use (with
  age fields zeroed) and updates the lessons value afterwards.
- **SCHOOL_USER to COURSE_UNIT_ADDITIONAL_INFO**: the creating and updating
  users are stored as user numbers that resolve to names in the school
  user master at display time.
- **SYSTEM_OPTION to COURSE_UNIT_ADDITIONAL_INFO**: option 8430 caps the
  lessons-per-month value accepted by the module.

## 5. Key Design Notes

- SGMCCA is the only file opened for update; it carries a created/updated
  audit pair matching the system-wide pattern.
- The course unit master is accessed through the logical file SGMCCUL1
  (key = short name) rather than the physical file, because the user works
  with the short name ("Course Unit Code").
- The company number is read once from GLCNTL (single-record file); it is
  not used further in the visible logic.

## 6. Known Gaps and Migration Notes

- The staged RPG has no D-specification section; local fields are inferred
  from usage.
- The search programs SGM551/SGM519 are Not found in staging.
- When migrating, the additional-info record could be merged into the
  course unit master (it is a 1:1 extension), and the lessons limit could
  be validated against the master's maximum size if business rules allow.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation of staged source |
