# Extract TRM Students With Exit Rsn
## Entity Relationship Diagram (Business View)

> **Module:** Extract TRM Students With Exit Rsn (SST100CL / SST100 / SST101JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** TBLSTR, SGMCCU, SGMCCTL3, SGMCLSL1, WRKDLC, WRKDPT, WRKDBS, WRKDBT, WRKSCN, WRKSST, MENUPRF, MENUCTL, SGMRSN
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

The interactive SST100 program opens the school master (TBLSTR), the course unit
reference (SGMCCU), the course-by-base reference (SGMCCTL3), the class schedule list
(SGMCLSL1), the exit reason master (SGMRSN), and three multi-select work files
(WRKDLC = selected schools, WRKDPT = selected courses, WRKDBS = selected exit
reasons). It also opens the system control file (MENUCTL) for the screen header and
the user preference file (MENUPRF) to resolve the logged-in user.

The batch program SST101 reuses the school, course-unit, course-by-base and class
schedule references plus the user preference and work files, and writes its output
rows into the terminated-data work file (WRKDBT) with school number, class number,
student course code and item number. The downstream report programs SST102/SST103/
SST104 read that file and write the scan (WRKSCN), summary (WRKSST) and output
(WORKF999) files; their own reference files are Unable to determine from source code.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | STRNUM | Validate selected school; expand to all authorised schools |
| Course Unit Reference | SGMCCU | SGUNUM | Existence check of a class's course unit before include |
| Course By Base | SGMCCTL3 | SGBNUM | Expand base to its course codes when no course selected |
| Course Control | SGMCCTL1 | SGCNUM | Validate selected course code |
| Class Schedule List | SGMCLSL1 | (WSTORE, class) | Source of the classes that overlap the termination window |
| Exit Reason Master | SGMRSN | (reason code) | Validate selected exit reason(s) |
| Selected Schools (work) | WRKDLC | WSTORE | Multi-selected / single school list |
| Selected Courses (work) | WRKDPT | ASNUM | Multi-selected / single course list |
| Selected Exit Reasons (work) | WRKDBS | (member) | Multi-selected exit reason list |
| Terminated Data (work) | WRKDBT | WTRNUM | Batch-built list of school/class rows to report on |
| Scan File (work) | WRKSCN | (member) | Intermediate scan list (SST102; source not staged) |
| Summary File (work) | WRKSST | (member) | Intermediate summary list (SST103; source not staged) |
| Output File (work) | WORKF999 | (member) | Final CSV output rows |
| User Preference | MENUPRF | USERID | Resolve logged-in user to internal user number |
| System Control | MENUCTL | (chained on key 1) | Screen header text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names. The
> interactive program only touches reference and work files; the actual terminated
> student detail is produced by the unstaged downstream programs and is therefore
> shown as an unresolved dependency.

### Figure 1 -- Selection, Class Overlap and Terminated-Data Extraction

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
    }
    COURSE_BY_BASE {
        int base_number
        int course_code FK
        int major_flag
    }
    CLASS_SCHEDULE {
        int school_number FK
        int class_number
        int course_unit FK
        int course_code FK
        int class_start_date
        int class_end_date
    }
    EXIT_REASON_MASTER {
        string reason_code PK
        string reason_description
    }
    SELECTED_SCHOOLS {
        int school_number
    }
    SELECTED_COURSES {
        int course_code
    }
    SELECTED_EXIT_REASONS {
        string reason_code
    }
    TERMINATED_DATA {
        int school_number
        int class_number
        int student_course_code
        int item_number
    }
    TERMINATED_STUDENT_DETAIL {
        int school_number
        int class_number
        string student_number
        string exit_reason
    }

    SCHOOL_MASTER ||--o{ CLASS_SCHEDULE : "has classes in"
    COURSE_CONTROL ||--o{ CLASS_SCHEDULE : "assigned to"
    COURSE_BY_BASE ||--o{ COURSE_CONTROL : "expands base to"
    SCHOOL_MASTER ||--o{ SELECTED_SCHOOLS : "user selects"
    COURSE_CONTROL ||--o{ SELECTED_COURSES : "user selects"
    EXIT_REASON_MASTER ||--o{ SELECTED_EXIT_REASONS : "user selects"
    CLASS_SCHEDULE ||--o{ TERMINATED_DATA : "overlaps window builds"
    TERMINATED_DATA ||--o{ TERMINATED_STUDENT_DETAIL : "reported by (not staged)"
```

---

## 3. Entity Definitions

- **SCHOOL_MASTER** (TBLSTR): One row per school/store. Validated when a single
  school is typed; read in sequence when no school is selected so the user's
  authorised schools can be expanded (via SGM527).
- **COURSE_CONTROL** (SGMCCTL1): One row per course code, with its description.
  Used to validate a typed course code.
- **COURSE_BY_BASE** (SGMCCTL3): Maps a course base to its individual course
  codes. When no course is selected, bases with a non-zero major flag are
  expanded to their course codes.
- **CLASS_SCHEDULE** (SGMCLSL1): One row per scheduled class, carrying the school,
  class number, course unit, course code, and class start/end dates. The overlap
  test against the termination month window is performed against these dates.
- **EXIT_REASON_MASTER** (SGMRSN): One row per termination exit reason, with its
  description. Validated when an exit reason is typed or multi-selected.
- **SELECTED_SCHOOLS / SELECTED_COURSES / SELECTED_EXIT_REASONS** (WRKDLC /
  WRKDPT / WRKDBS): Multi-member work files holding the user's current
  selection (or "blank = all authorised").
- **TERMINATED_DATA** (WRKDBT): Batch-built list of school/class rows that
  overlap the termination window, written by SST101.
- **TERMINATED_STUDENT_DETAIL**: The final per-student termination rows with exit
  reason. Produced by SST102/SST103/SST104 which are not staged; field list is
  Unable to determine from source code.

---

## 4. Relationship Descriptions

- A school **has** many classes (CLASS_SCHEDULE.school_number references
  SCHOOL_MASTER).
- A course code is **assigned to** a class; the class's course unit must exist in
  COURSE_UNIT before the row is accepted.
- A course base **expands to** its course codes via COURSE_BY_BASE; only bases
  with a non-zero major flag are expanded during the "all courses" default.
- The user **selects** schools, courses and exit reasons into the three
  multi-member work files.
- A class **builds** a TERMINATED_DATA row when its end date is not before the
  From-month day-1 and its start date is not after the To-month day-31, and its
  course unit and course code both resolve.
- TERMINATED_DATA **feeds** the downstream per-student report; that step is
  Unable to determine from source code because SST102-SST104 are not staged.

---

## 5. Key Design Notes

- The module is a selection-and-schedule front end for a batch extraction. No
  permanent master file is written; all intermediates are multi-member work files
  that are created, used and zapped within one run.
- "Blank = all" is the default scope: a blank school expands to all authorised
  schools and a blank course expands to all standard course codes. This keeps the
  screen short while letting power users narrow the run.
- The overlap test uses inclusive month boundaries: From-month day-1 and
  To-month day-31, so any class touching the window is captured.

---

## 6. Known Gaps and Migration Notes

- SST102, SST103 and SST104 (report build) and SGM713 (multi exit-reason select)
  are not staged. Their physical files, keys and field lists are Unable to
  determine from source code.
- DEV567/DEV568/DEV584 (email/file path setup) and SMLFTPC1 (FTP delivery) are
  shared utilities not staged here; their internals are out of scope.
- The scan (WRKSCN) and summary (WRKSST) work files are referenced by the CL
  controller but only read/written by the unstaged programs, so their structure is
  not documented here.
