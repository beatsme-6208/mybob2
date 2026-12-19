# New Term Course Enrolement Download
## Entity Relationship Diagram (Business View)

> **Module:** Term Course Enrolment Download (SST996CL / SST996 / SST998JQ / SST999 / SST998)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** TBLSTR, SGMCCTL1, WRKDLC, WRKDPT, MENUPRF, MENUCTL, WRKDBT, SGMBSE, SGMCCU, WORKF999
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

The interactive SST996 program opens the school master (TBLSTR), the course
control (SGMCCTL1), the two multi-select work files (WRKDLC = selected schools,
WRKDPT = selected course codes), and the user/system control files (MENUPRF,
MENUCTL). It validates the single selections and the report month; on accept it
expands a blank school selection to the user's authorised schools (SGM527 per
school in TBLSTR) and a blank course selection to all course codes in
SGMCCTL1.

The background job first calls SST999 (source not found) to build the course
build list (WRKDBT) for the report month and scope. The report program SST998
then reads each WRKDBT row and joins it against the school master (TBLSTR), the
course base (SGMBSE) and the course unit reference (SGMCCU), and writes one
detail row per course per school to the output file (WORKF999). The same file
is exported as both the message file and the CSV attachment.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | STRNUM | Validate selected school; expand blank to authorised schools; short name |
| Course Control | SGMCCTL1 | SGCNUM | Validate selected course code; expand blank to all course codes |
| Selected Schools (work) | WRKDLC | WSTORE | Single / multi / authorised-schools list |
| Selected Course Codes (work) | WRKDPT | ASNUM | Single / multi / all course-code list |
| Course Build List (work) | WRKDBT | (member) | Per-course-per-school rows for the report month, built by SST999 (source not found) |
| Course Base | SGMBSE | (base key) | Course base name per row |
| Course Unit | SGMCCU | WITEMN | Level and group/individual type per row |
| Report Output (work) | WORKF999 | (member) | Final detail rows (999 columns); source of message + CSV |
| User Preference | MENUPRF | USERID | Resolve logged-in user to internal user number |
| System Control | MENUCTL | (chained on key 1) | Screen header text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names. The
> course build list is built by SST999, which is not staged, so its build rules
> are shown as an unresolved dependency.

### Figure 1 -- Selection, Course Build and Report Enrichment

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER {
        int school_number PK
        string school_name
        string short_name
    }
    COURSE_CONTROL {
        int course_code PK
        string course_description
        int base_number
    }
    SELECTED_SCHOOLS {
        int school_number
    }
    SELECTED_COURSE_CODES {
        int course_code
    }
    COURSE_BUILD_LIST {
        int school_number FK
        int base_key
        int course_unit_item FK
        string course
        int peak_flag
        int max_students
        int active_students
        int class_number
        int actual_start_date
        int actual_end_date
    }
    COURSE_BASE {
        int base_key PK
        string base_name
    }
    COURSE_UNIT {
        int unit_item PK
        int level
        string group_individual_type
    }
    REPORT_OUTPUT {
        int school_number
        string course
        int level
        int max_students
        int active_students
        int class_number
        int actual_start_date
        int actual_end_date
    }

    SCHOOL_MASTER ||--o{ SELECTED_SCHOOLS : "user selects or authorised expansion"
    COURSE_CONTROL ||--o{ SELECTED_COURSE_CODES : "user selects or all expansion"
    SCHOOL_MASTER ||--o{ COURSE_BUILD_LIST : "has courses in month"
    COURSE_CONTROL ||--o{ COURSE_BUILD_LIST : "scoped course"
    COURSE_BUILD_LIST ||--o| COURSE_BASE : "references base name"
    COURSE_BUILD_LIST ||--o| COURSE_UNIT : "level and type"
    COURSE_BUILD_LIST ||--o{ REPORT_OUTPUT : "writes detail row"
```

---

## 3. Entity Definitions

- **SCHOOL_MASTER** (TBLSTR): One row per school/store. Validated when a single
  school is typed (existence check only); read in sequence when no school is
  selected so the user's authorised schools can be expanded (via SGM527); read
  in SST998 to supply the school short name.
- **COURSE_CONTROL** (SGMCCTL1): One row per course code with its description.
  Validated when a single course is typed; read in sequence when no course is
  selected so all course codes can be expanded.
- **SELECTED_SCHOOLS / SELECTED_COURSE_CODES** (WRKDLC / WRKDPT): Multi-member
  work files holding the user's current selection, the authorised-schools
  expansion, or the all-course-codes expansion.
- **COURSE_BUILD_LIST** (WRKDBT): The per-run list of course rows per school for
  the report month, built by SST999 (source not found). Fields observed in use:
  school number, base key fields, course unit item number, course (WSTELH),
  peak flag (WSTELF: P/N/S), max students (WCJTCH), active students (WITAMT),
  class number (WCLNUM), actual start date (WSMCSD), actual end date (WSMCED).
- **COURSE_BASE** (SGMBSE): One row per course base; supplies the base name for
  each output row.
- **COURSE_UNIT** (SGMCCU): One row per course unit item; supplies the level and
  the group/individual type for each output row.
- **REPORT_OUTPUT** (WORKF999): 999-column fixed detail rows written by SST998
  (title row, header row, one row per course per school). Exported as both the
  message file and the CSV attachment.
- **USER_PREFERENCE** (MENUPRF): Resolves the logged-in user ID to the internal
  user number (used by the SGM527 authorization expansion).
- **SYSTEM_CONTROL** (MENUCTL): Screen header text.

---

## 4. Relationship Descriptions

- A school **has** course rows in the report month (COURSE_BUILD_LIST.school
  number references SCHOOL_MASTER).
- A course code from the course control **scopes** a course build row.
- The user **selects** schools and course codes into the two multi-member work
  files; a blank school expands to the authorised schools and a blank course
  expands to all course codes.
- A course build row **references** its course base (COURSE_BASE) for the base
  name and its course unit (COURSE_UNIT) for level and group/individual type.
- The course build list **writes** one REPORT_OUTPUT row per course per school.

---

## 5. Key Design Notes

- The module is a selection-and-schedule front end for a single-month batch
  extraction. No permanent master file is written; all intermediates are
  multi-member work files created and zapped within one run.
- "Blank = all" is the default scope, but with authorization: a blank school
  expands to the user's authorised schools (SGM527 active in the accept step),
  while a blank course expands to all course codes.
- The report is per course per school (not per student or per class enrolment
  event); counts (max/active) are carried on the build rows produced by
  SST999.
- The message file and the CSV attachment are two formatted exports of the same
  output member (WORKF999).

---

## 6. Known Gaps and Migration Notes

- SST999 (course build list) is not staged. Its selection rules and any
  additional physical files it uses are Unable to determine from source code.
- SST997 (multi-course-code selection screen) is not staged; its screen and
  behaviour are Unable to determine from source code.
- DEV567/DEV568/DEV584 (email/file path setup) and SMLFTPC1 (FTP delivery) are
  shared utilities not staged here; their internals are out of scope.
- The full field list of WRKDBT is not documented here because only the fields
  read by SST998 are observable from staged source.
- MBRGET/ADDMBR/ZAPMBR (work-file member management) are referenced by the CL
  controllers but their source was not found in the searched libraries.
