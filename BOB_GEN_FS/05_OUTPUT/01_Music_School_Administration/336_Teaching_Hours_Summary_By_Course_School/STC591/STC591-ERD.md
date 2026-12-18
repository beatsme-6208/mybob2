# Teaching Hrs Summary by Crse/Sch
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document shows the entities used by the Teaching Hrs Summary by Crse/Sch module
(STC591) in business terms, with the physical file name shown in parentheses. The module
is a report selection screen: it reads two reference tables (school master, course
control), validates the user's entries against them, and queues the selected scope into
two per-user selection work files. It does not update any master data.

All entity descriptions are traced to the staged source files (STC591CL.CLP, STC591.RPG,
STC591FM.DSPF) and the staged file definitions (TBLSTR.pf, SGMCCTL1.lf, WRKDLC.pf,
WRKDPT.pf).

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | STRNUM (3N) | Validated when a single school is entered; read in full when the school field is blank |
| Course Control | SGMCCTL1 (logical over SGMCCT) | SGCSNM (8A) | Validated when a single course code is entered; read in full when the course field is blank |
| School Selection Work File | WRKDLC (multi-member; staged definition WRKDLC, member WRKDL C) | WSTORE (3N) | Per-user queued schools for the report |
| Course Selection Work File | WRKDPT (multi-member) | ASNUM + 4 level fields + user number (6-part) | Per-user queued course codes for the report |
| System Control | MENUCTL | Control number (1) | Screen header text; read once, never updated |

---

## 2. ERD Diagrams

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ SCHOOL_SELECTION : "school is queued for the report"
    COURSE_CONTROL ||--o{ COURSE_SELECTION : "course is queued for the report"
    SYSTEM_CONTROL ||--|| USER_SESSION : "provides screen header"

    SCHOOL_MASTER {
        n school_number PK
        a school_name
        a short_name
    }
    COURSE_CONTROL {
        a course_short_name PK
        n course_number
        a course_description
    }
    SCHOOL_SELECTION {
        a scope_flag
        n queued_school
    }
    COURSE_SELECTION {
        a scope_flag
        n queued_course
    }
    SYSTEM_CONTROL {
        n control_number PK
        a centre_title
        a screen_footer
    }
    USER_SESSION {
        a user_id
        a member_name
    }
```

Note: the selection work files hold one row per queued school / course. The "scope flag"
is the MTRNUM (school) / MCRSCD (course) indicator written with the queued rows ('Y' =
specific list, 'A' = all, 'N' = none/multi handled by the selection program).

---

## 3. Entity Definitions

### 3.1 School Master (TBLSTR)

**Purpose:** The master list of all schools/stores in the system. Read-only in this
module. A single entered school number is chained against it; when the school field is
blank, the whole table is read and every school is queued for the report.

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | 3N | School number (key) |
| STRNAM | A | School name (displayed beside the entered number) |
| (other master fields) | A | Not used by this module (see staged TBLSTR.pf for the full list) |

---

### 3.2 Course Control (SGMCCTL1)

**Purpose:** The course control table, accessed through the logical file SGMCCTL1 keyed by
course short name (SGCSNM). Read-only in this module. A single entered course code is
chained against it; when the course field is blank, the whole table is read and every
course is queued for the report.

| Field | Type | Business meaning |
|---|---|---|
| SGCSNM | 8A | Course code / short name (key) |
| SGCNUM | 3N | Internal course number (queued to the work file) |
| SGCDSC | A | Course description (displayed beside the entered code) |

---

### 3.3 School Selection Work File (WRKDLC)

**Purpose:** Temporary, per-user store of the schools selected for the report. The
controller creates a named member per session (staged definition file WRKDLC, member
name WRKDL C) and deletes it on cancel. Multi-member keyed by the queued school.

| Field | Type | Business meaning |
|---|---|---|
| MTRNUM | 1A | Selection scope flag ('Y' single list, 'A' all schools, 'N' none) |
| WSTORE | 3N | Queued school number (key) |

The full staged definition (WRKDLC.pf) carries additional charge-related fields
(WDEPT, WCHARG, WCAMTD, WCAMTT, WCAMTO) inherited from the file's original delivery-charge
use; this module writes only the key field.

---

### 3.4 Course Selection Work File (WRKDPT)

**Purpose:** Temporary, per-user store of the course codes selected for the report. One
member per session; created and deleted by the controller.

| Field | Type | Business meaning |
|---|---|---|
| MCRSCD | 1A | Selection scope flag ('Y' list, 'N' none) |
| ASNUM | 3N | Queued course number |
| IDEPT, ISDEPT, ICLAS, ISCLAS | 3N each | Level fields (dept / sub-dept / class / sub-class); written as zero by this module |

The staged definition (WRKDPT.pf) is a 6-part-keyed file (ASNUM, IDEPT, ISDEPT, ICLAS,
ISCLAS, INUMBR); this module writes ASNUM with all level fields zero.

---

### 3.5 System Control (MENUCTL)

**Purpose:** System-wide screen header data. Chained once at program start with control
number 1; never updated.

| Field | Type | Business meaning |
|---|---|---|
| (control number) | 1N | Row key (1 = active header) |
| CTLCTR | 40A | Centre title displayed on screen row 1 |
| CTLSCR | 78A | Screen footer / instruction row |

---

## 4. Relationship Descriptions

| From | To | Relationship | How it is used |
|---|---|---|---|
| School Master | School Selection Work File | One school may be queued | A single entered school, or every school when blank, is written to the per-user work file member |
| Course Control | Course Selection Work File | One course may be queued | A single entered course, or every course when blank, is written to the per-user work file member |
| System Control | User Session (screen) | One header row drives the screen | Chained at start; supplies the screen centre title and footer |

The batch report program (STC594JQ) later reads the queued members -- it is not staged, so
its exact use of the work files is "Unable to determine from source code."

---

## 5. Key Design Notes

1. **No master data is updated.** This module only reads reference tables and writes
   temporary selection rows.
2. **Multi-member isolation.** Each user session works on its own named member of the two
   work files; the member name is passed to the batch job so the report reads exactly that
   user's selections.
3. **Blank = all semantics.** A blank scope field causes the entire reference table to be
   copied into the work file at accept time.
4. **Inherited work file layout.** WRKDLC's staged definition carries fields from its
   original delivery-charge purpose; only the key field is meaningful here.
5. **Key alignment for the batch job.** WRKDPT rows written by this module always use zero
   level fields, so the batch report can chain by course number alone.

---

## 6. Known Gaps and Migration Notes

| Area | Note |
|---|---|
| STC594JQ not staged | The consumer of the queued selections is not in the staged source; its exact data needs are "Unable to determine from source code." |
| WRKDLC member naming | The controller uses member name WRKDL C inside file WRKDLC; the staged definition is for the file, not that member. |
| WRKDPT key width | The 6-part key includes a final user-number field (INUMBR, referenced from INVMST); confirm the report reads it consistently. |
| Multi-selection programs | SFC766 (multi school) and SST640 (multi course) write directly to these work files; SFC766 is not staged. |
| Migration | A modern design would replace the per-member work files with a per-session table or call parameters (see BR wiki, section 12). |

---

## Diagram File Index

| Figure | File | Source | Status |
|---|---|---|---|
| Figure 1 -- ERD | diagrams/fig4_erd.jpg | mermaid block in section 2 (this document) | To be rendered separately |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 ERD built from staged source (STC591 batch S336) |

---

*End of STC591 ERD (Business View v2.0)*
*Entities traced to local source: STC591.RPG F-specs and staged file definitions TBLSTR.pf, SGMCCTL1.lf, WRKDLC.pf, WRKDPT.pf*
*Document standard: Business View v2 | December 2026*
