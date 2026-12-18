# Tchr Hrs Summary by Tchr Sch Bse
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document shows the entities used by the Tchr Hrs Summary by Tchr Sch Bse module
(STC626) in business terms, with the physical file name shown in parentheses. The module
is a report selection screen: it reads three reference tables (school master, course
base master, user preference), validates the user's entries, and queues the selected
scope into two per-user selection work files. It does not update any master data.

The intended school-authorisation table (SCHUAL) is shown as a relationship that is
commented out in the staged source -- see section 6.

All entity descriptions are traced to the staged source files (STC626CL.CLP,
STC626.RPG, STC626FM.DSPF) and the staged file definitions (TBLSTR.pf, SGMBSE.pf,
MENUPRF.pf, WRKDLC.pf, WRKDPT.pf).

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
| Course Base Master | SGMBSE | SGBNUM (3N) | Validated when a single course base is entered; read in full (top-level bases only) when blank |
| User Preference | MENUPRF | MENPRF (10A, user ID) | Chained at start-up to resolve the user number |
| School Selection Work File | WRKDLC (multi-member) | WSTORE (3N) | Per-user queued schools for the report |
| Course Selection Work File | WRKDPT (multi-member) | ASNUM + 4 level fields + user number (6-part) | Per-user queued course bases for the report |
| System Control | MENUCTL | Control number (1) | Screen header text; read once, never updated |
| School Authorisation (intended) | SCHUAL | user number + school | Commented out in staged source (05/03/2012 change) -- see section 6 |

---

## 2. ERD Diagrams

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ SCHOOL_SELECTION : "school is queued for the report"
    COURSE_BASE_MASTER ||--o{ COURSE_SELECTION : "top-level course base is queued for the report"
    USER_PREFERENCE ||--|| USER_SESSION : "resolves the user number"
    SCHOOL_AUTHORIZATION ||--o{ SCHOOL_MASTER : "intended per-user school restriction (commented out in staged source)"
    SYSTEM_CONTROL ||--|| USER_SESSION : "provides screen header"

    SCHOOL_MASTER {
        n school_number PK
        a school_name
    }
    COURSE_BASE_MASTER {
        n course_base_number PK
        n sub_base_number
        n category_number
        n sub_category_number
        a course_base_description
    }
    USER_PREFERENCE {
        a user_id PK
        n user_number
    }
    SCHOOL_SELECTION {
        a scope_flag
        n queued_school
    }
    COURSE_SELECTION {
        a scope_flag
        n queued_course_base
    }
    SYSTEM_CONTROL {
        n control_number PK
        a centre_title
        a screen_footer
    }
    SCHOOL_AUTHORIZATION {
        n user_number PK
        n school_number PK
    }
    USER_SESSION {
        a user_id
        n user_number
        a member_name
    }
```

---

## 3. Entity Definitions

### 3.1 School Master (TBLSTR)

**Purpose:** The master list of all schools/stores. Read-only. A single entered school
number is chained against it; when the school field is blank, the whole table is read for
queueing (subject to the authorisation defect -- see section 6).

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | 3N | School number (key) |
| STRNAM | A | School name (displayed beside the entered number) |

---

### 3.2 Course Base Master (SGMBSE)

**Purpose:** The course base master. Read-only. A single entered course base is chained
by its number; when blank, the table is read in sequence and only top-level bases
(sub-base = 0 AND category = 0 AND sub-category = 0) are queued.

| Field | Type | Business meaning |
|---|---|---|
| SGBNUM | 3N | Course base number (key) |
| SGBSBS | 3N | Sub-base number (0 = top level) |
| SGBCAT | 3N | Category number (0 = top level) |
| SGBSCT | 3N | Sub-category number (0 = top level) |
| SGBBSD | 40A | Course base description (displayed beside the entered number) |
| SGBSTS | 1A | Status (not used by this module) |

---

### 3.3 User Preference (MENUPRF)

**Purpose:** Per-user preference table. Chained once at start-up by the signed-on user ID
to obtain the user number (MENUSR) used by the school authorisation logic.

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | 10A | User profile name (key) |
| MENUSR | 5N | Numeric user number (taken on hit; 0 on miss) |

---

### 3.4 School Selection Work File (WRKDLC)

**Purpose:** Temporary, per-user store of the schools selected for the report. The
controller creates a named member per session and deletes it on cancel. Multi-member
file keyed by the queued school.

| Field | Type | Business meaning |
|---|---|---|
| (selection flag) | 1A | 'Y' single list, 'A' all schools, 'N' none |
| WSTORE | 3N | Queued school number (key) |

The staged definition (WRKDLC.pf) carries additional charge-related fields inherited
from the file's original delivery-charge use; this module writes only the key field.

---

### 3.5 Course Selection Work File (WRKDPT)

**Purpose:** Temporary, per-user store of the course bases selected for the report. One
member per session; created and deleted by the controller.

| Field | Type | Business meaning |
|---|---|---|
| (selection flag) | 1A | 'Y' list |
| ASNUM | 3N | Queued course base number (written from SGBNUM) |
| IDEPT, ISDEPT, ICLAS, ISCLAS | 3N each | Level fields; written as zero by this module |

---

### 3.6 System Control (MENUCTL)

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
| School Master | School Selection Work File | One school may be queued | A single entered school, or every school when blank, is (intended to be) written to the per-user work file member -- see section 6 for the defect |
| Course Base Master | Course Selection Work File | One top-level base may be queued | A single entered base, or every top-level base when blank, is written to the per-user work file member |
| User Preference | User Session | One preference row per user | Chained by user ID at start-up to resolve the user number |
| School Authorisation (intended) | School Master | A user is restricted to certain schools | Intended by the 05/03/2012 change via SCHUAL + SGM527; commented out in the staged source |
| System Control | User Session (screen) | One header row drives the screen | Chained at start; supplies the screen centre title and footer |

The batch report program (STC627JQ) later reads the queued members -- it is not staged,
so its exact use of the work files is "Unable to determine from source code."

---

## 5. Key Design Notes

1. **No master data is updated.** This module only reads reference tables and writes
   temporary selection rows.
2. **Multi-member isolation.** Each user session works on its own named member of the
   two work files; the member name is passed to the batch job.
3. **Blank = all semantics.** A blank scope field causes the reference table to be read
   at accept time; for course bases, only top-level rows (all three classification
   fields zero) are queued.
4. **User number resolution.** The user number is resolved from MENUPRF even though its
   active consumer (the SCHUAL check) is commented out in the staged source.
5. **Inherited work file layout.** WRKDLC's staged definition carries fields from its
   original delivery-charge purpose; only the key field is meaningful here.

---

## 6. Known Gaps and Migration Notes

| Area | Note |
|---|---|
| DEFECTIVE authorisation design (SCHUAL) | The 05/03/2012 change ("Include check for sales team/staff file for user access stores") commented out the SCHUAL F-spec (STC626.RPG line 17) and both CHAIN SCHUAL + CALL SGM527 blocks (lines 295-301, 372-378), but left the two active tests on the result variable OUTCDA (lines 302, 379). OUTCDA is defined nowhere in the active source, so: (a) the staged source cannot compile as-is; (b) the single-school path would always reject with "You are not authorised to access this school."; (c) the all-schools queue would write no rows. The live behaviour of the deployed program is "Unable to determine from source code." |
| SCHUAL file not staged | The school authorisation table itself has no staged definition; its keys (user number + school) are inferred from the commented CHAIN code. |
| STC627JQ not staged | The consumer of the queued selections is not in the staged source. |
| SST681 not staged | The multi-course-base selector is not staged; the work file rows it writes are inferred from the UNLCK WRKDPT after the call. |
| Migration | A modern design would replace the per-member work files with a per-session table or call parameters and re-implement the school authorisation cleanly (see BR wiki, section 12). |

---

## Diagram File Index

| Figure | File | Source | Status |
|---|---|---|---|
| Figure 1 -- ERD | diagrams/fig4_erd.jpg | mermaid block in section 2 (this document) | To be rendered separately |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 ERD built from staged source (STC626 batch S337) |

---

*End of STC626 ERD (Business View v2.0)*
*Entities traced to local source: STC626.RPG F-specs and staged file definitions TBLSTR.pf, SGMBSE.pf, MENUPRF.pf, WRKDLC.pf, WRKDPT.pf*
*Document standard: Business View v2 | December 2026*
