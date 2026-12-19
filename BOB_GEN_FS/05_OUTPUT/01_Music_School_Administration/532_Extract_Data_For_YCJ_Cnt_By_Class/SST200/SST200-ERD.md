# Extract Data For YCJ Cnt By Class#
## Entity Relationship Diagram (Business View)

> **Module:** Extract Data For YCJ Cnt By Class# (SST200CL / SST200 / SST201JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** TBLSTR, SGMBSE, SGMCCTL3, SGMCLSL1, SGMCLJL1, SGMCCU, WRKDLC, WRKDPT, WRKDBT, WRKSCN, WRKSCNL2, WORKF999, MENUPRF, MENUCTL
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

The interactive SST200 program opens the school master (TBLSTR), the course base
(SGMBSE), the course-by-base reference (SGMCCTL3), the course control (SGMCCTL1),
and the two multi-select work files (WRKDLC = selected schools, WRKDPT = selected
courses). It also opens MENUCTL (screen header) and MENUPRF (user resolution). This
module has no exit-reason file.

The batch program SST201 reuses the school master, course base, course-by-base,
course unit (SGMCCU), class schedule list (SGMCLSL1) and class schedule detail
(SGMCLJL1) references, and writes its output rows into the class extract work file
(WRKDBT) with school number, class number, class start/end dates, item number and
report year-month. The downstream programs SST202 and SST204 read that file and
write the scan (WRKSCN/WRKSCNL2) and output (WORKF999) files; their own reference
files are Unable to determine from source code.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | STRNUM | Validate selected school; expand to all authorised schools |
| Course Base | SGMBSE | SGBNUM | Source of the user's course bases during "all courses" expansion |
| Course By Base | SGMCCTL3 | SGBNUM | Expand base (major flag non-zero) to its course codes |
| Course Unit Reference | SGMCCU | SGUNUM | Existence check of a class's course unit before include |
| Class Schedule List | SGMCLSL1 | (WSTORE, class) | Source of the classes that overlap the report month |
| Class Schedule Detail | SGMCLJL1 | SCLNUM | Supplies class day, start time and class teacher per class |
| Selected Schools (work) | WRKDLC | WSTORE | Multi-selected / single school list |
| Selected Courses (work) | WRKDPT | ASNUM | Multi-selected / single course list |
| Class Extract (work) | WRKDBT | WTRNUM | Batch-built list of school/class rows for the report month |
| Scan File (work) | WRKSCN / WRKSCNL2 | (member) | Intermediate scan list built by SST202 (source not staged) |
| Output File (work) | WORKF999 | (member) | Final CSV output rows |
| User Preference | MENUPRF | USERID | Resolve logged-in user to internal user number |
| System Control | MENUCTL | (chained on key 1) | Screen header text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names. The
> interactive program only touches reference and work files; the YCJ count data is
> produced by the unstaged downstream programs and is therefore shown as an
> unresolved dependency.

### Figure 1 -- Selection, Class Overlap and Schedule Enrichment

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER {
        int school_number PK
        string school_name
        string short_name
    }
    COURSE_BASE {
        int base_number PK
        string base_name
        int major_flag
    }
    COURSE_BY_BASE {
        int base_number FK
        int course_code
    }
    COURSE_UNIT {
        int unit_number PK
        string unit_description
    }
    CLASS_SCHEDULE {
        int school_number FK
        int class_number
        int course_unit FK
        int course_code
        int class_start_date
        int class_end_date
    }
    CLASS_SCHEDULE_DETAIL {
        int class_number FK
        int schedule_start
        int schedule_end
        string class_day
        int start_time
        int class_teacher
    }
    SELECTED_SCHOOLS {
        int school_number
    }
    SELECTED_COURSES {
        int course_code
    }
    CLASS_EXTRACT {
        int school_number
        int class_number
        int class_start_date
        int class_end_date
        int item_number
        int report_ym
    }
    YCJ_COUNT_DETAIL {
        int school_number
        int class_number
        int ycj_count
    }

    SCHOOL_MASTER ||--o{ CLASS_SCHEDULE : "has classes in"
    COURSE_BASE ||--o{ COURSE_BY_BASE : "expands to course codes"
    COURSE_UNIT ||--o{ CLASS_SCHEDULE : "assigned to"
    CLASS_SCHEDULE ||--o{ CLASS_SCHEDULE_DETAIL : "has schedule detail"
    SCHOOL_MASTER ||--o{ SELECTED_SCHOOLS : "user selects"
    COURSE_BY_BASE ||--o{ SELECTED_COURSES : "user selects"
    CLASS_SCHEDULE ||--o| CLASS_EXTRACT : "overlaps month builds"
    CLASS_SCHEDULE_DETAIL ||--o| CLASS_EXTRACT : "enriches day, time, teacher"
    CLASS_EXTRACT ||--o{ YCJ_COUNT_DETAIL : "counted by (not staged)"
```

---

## 3. Entity Definitions

- **SCHOOL_MASTER** (TBLSTR): One row per school/store. Validated when a single
  school is typed; read in sequence when no school is selected so the user's
  authorised schools can be expanded (via SGM527).
- **COURSE_BASE** (SGMBSE): One row per course base, with a major flag. When no
  course is selected, only bases with a non-zero major flag are expanded.
- **COURSE_BY_BASE** (SGMCCTL3): Maps a course base to its individual course
  codes used during the "all courses" default.
- **COURSE_UNIT** (SGMCCU): One row per course unit; a class's course unit must
  exist before the row is accepted.
- **CLASS_SCHEDULE** (SGMCLSL1): One row per scheduled class, carrying the school,
  class number, course unit, course code and class start/end dates. The overlap
  test against the report month is performed against these dates.
- **CLASS_SCHEDULE_DETAIL** (SGMCLJL1): One row per class schedule detail,
  carrying schedule start/end, class day, start time and class teacher. The batch
  matches the detail whose window covers the report month (falling back to the
  first detail for the class).
- **SELECTED_SCHOOLS / SELECTED_COURSES** (WRKDLC / WRKDPT): Multi-member work
  files holding the user's current selection (or "blank = all authorised").
- **CLASS_EXTRACT** (WRKDBT): Batch-built list of school/class rows that overlap
  the report month, enriched with schedule detail, written by SST201.
- **YCJ_COUNT_DETAIL**: The final per-class YCJ count rows. Produced by SST202 and
  SST204 which are not staged; field list is Unable to determine from source code.

---

## 4. Relationship Descriptions

- A school **has** many classes (CLASS_SCHEDULE.school_number references
  SCHOOL_MASTER).
- A course base **expands to** its course codes via COURSE_BY_BASE; only bases
  with a non-zero major flag are expanded during the "all courses" default.
- A course unit is **assigned to** a class; the unit must exist before the row is
  accepted.
- A class **has** schedule detail (CLASS_SCHEDULE_DETAIL) carrying day, start time
  and class teacher.
- The user **selects** schools and courses into the two multi-member work files.
- A class **builds** a CLASS_EXTRACT row when its end date is not before the
  month's first day and its start date is not after the month's last day, and its
  course unit and course code both resolve.
- CLASS_EXTRACT **feeds** the downstream YCJ count report; that step is Unable to
  determine from source code because SST202/SST204 are not staged.

---

## 5. Key Design Notes

- The module is a selection-and-schedule front end for a single-month batch
  extraction. No permanent master file is written; all intermediates are
  multi-member work files created and zapped within one run.
- "Blank = all" is the default scope: a blank school expands to all authorised
  schools and a blank course expands to all standard course codes (major bases).
- The report month is a single YYYYMM value converted to an inclusive day window
  (day 1 to day 31) for the class overlap test.
- Schedule enrichment prefers the schedule detail record whose own start/end
  window covers the report month; otherwise the first detail record for the class
  is used.

---

## 6. Known Gaps and Migration Notes

- SST202 and SST204 (YCJ count and report build) are not staged. Their physical
  files, keys and field lists are Unable to determine from source code.
- DEV567/DEV568/DEV584 (email/file path setup) and SMLFTPC1 (FTP delivery) are
  shared utilities not staged here; their internals are out of scope.
- The scan work files (WRKSCN/WRKSCNL2) are referenced by the CL controller but
  only read/written by the unstaged programs, so their structure is not documented
  here.
- The specific multi-select programs for school and course in SST200 were not
  re-confirmed from the staged source for this module.
