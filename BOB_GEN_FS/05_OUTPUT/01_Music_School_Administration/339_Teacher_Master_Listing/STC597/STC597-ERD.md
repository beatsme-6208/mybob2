# Teacher Master Listing
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document shows the entities used by the Teacher Master Listing module (STC597) in
business terms, with the physical file name shown in parentheses. The module is a
minimal report selection screen: it validates the entered course base against the
course base master and passes the base number to a background batch job (STC502). It
reads two reference files and writes nothing. There are no work files in this module.

All entity descriptions are traced to the staged source files (STC597CL.CLP,
STC597.RPG, STC597FM.DSPF) and the staged course base master definition (SGMBSE.pf).
The teacher master (STCMST) and the report program (STC502) are not part of this
module's staged files; the report's internal data use is "Unable to determine from
source code."

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagram](#2-erd-diagram)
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
| Course Base Master | SGMBSE | SGBNUM (3N) | The entered Teachers Base is validated against it; short name echoed after a search |
| System Control | MENUCTL | Control number (1) | Screen header text; read once, never updated |

No selection work files exist in this module: the chosen base travels to the report
job as a single job parameter, not as queued rows.

---

## 2. ERD Diagram

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_BASE_MASTER ||--|| USER_SESSION : "the selected base is passed to the report job"
    SYSTEM_CONTROL ||--|| USER_SESSION : "provides screen header"
    USER_SESSION ||--o{ TEACHER_RECORD : "the base scope of the background listing (produced by STC502, not staged)"

    COURSE_BASE_MASTER {
        n course_base_number PK
        n sub_base_number
        n category_number
        n sub_category_number
        a course_base_short_name
        a course_base_description
    }
    SYSTEM_CONTROL {
        n control_number PK
        a centre_title
        a screen_footer
    }
    USER_SESSION {
        a user_id
        n user_number
        n access_level
        n selected_base_number
    }
    TEACHER_RECORD {
        n teacher_number PK
        a teacher_name
        n course_base_number FK
    }
```

---

## 3. Entity Definitions

### 3.1 Course Base Master (SGMBSE)

**Purpose:** Reference list of course bases. Read-only in this module (chained by base
number for validation and after the Cmd02 search).

| Field | Type | Business meaning |
|---|---|---|
| SGBNUM | 3N | Course base number (key) -- the only value passed to the report job |
| SGBSBS | 3N | Sub-base number (search parameters, zeroed before the search) |
| SGBCAT | 3N | Category number (search parameter, zeroed before the search) |
| SGBSCT | 3N | Sub-category number (search parameter, zeroed before the search) |
| SGBSNM | 8A | Course base short name (echoed beside the field after a search) |
| SGBBSD | 40A | Course base description (not displayed by this module) |

### 3.2 System Control (MENUCTL)

**Purpose:** System-wide screen header data. Opened, chained once (control number 1)
and closed at program start; never updated.

| Field | Type | Business meaning |
|---|---|---|
| (control number) | 1N | Row key (1 = active header) |
| CTLCTR | 40A | Centre title displayed on screen row 1 |
| CTLSCR | 78A | Screen footer / instruction row |

### 3.3 Teacher Records (carried by STC502, not staged)

**Purpose:** The background report STC502 produces the teacher master listing for the
passed base number. STC502 and the teacher master (STCMST) it presumably reads are not
in this module's staged source; the exact data use is "Unable to determine from source
code." The entity is shown to record the intended scope of the report, not as a file
accessed by STC597.

---

## 4. Relationship Descriptions

| From | To | Relationship | How it is used |
|---|---|---|---|
| Course Base Master | User Session (screen) | One base is selected | The entered/searched base number is chained for validation; only that number leaves the module |
| System Control | User Session (screen) | One header row drives the screen | Chained once at start; the file is closed before the screen loop |
| User Session | Teacher Records (report) | One base scope per job | The base number (3 characters) is passed to STC502 via SBMJOB; the listing rows are produced by the background job, not this module |

---

## 5. Key Design Notes

1. **No master data is updated.** The module only chains SGMBSE and MENUCTL.
2. **No work files.** Unlike the sibling report modules (STC591/STC626/STC595), the
   selection travels as a single job parameter; there is nothing to create, override or
   clean up.
3. **MENUCTL is closed before the screen loop** (OPEN/CHAIN/CLOSE in the start-up
   section) rather than left open for the session.
4. **Search scope is display-only.** The search program SGM539 can return sub-base,
   category and sub-category values, but only the base number is re-validated and
   passed on; the deeper levels are used for the short-name echo only.
5. **Minimal entity footprint.** Two read-only reference files make this the simplest
   module in the S336-S340 batch.

---

## 6. Known Gaps and Migration Notes

| Area | Note |
|---|---|
| STC502 not staged | The report program that consumes the base number is not in the staged source; its files and layout cannot be documented. |
| Teacher entity inferred | The TEACHER_RECORD entity represents the report's intended scope; the physical teacher file and its fields were not verified for this module. |
| No month dimension | The listing is always current-state; a historical variant would need a month parameter and a point-in-time data source. |
| Migration | A modern design would keep the single-parameter pattern (it is clean), but should add scope preview (teacher count per base) and explicit confirmation of the silent auth-failure path. |

---

## Diagram File Index

| Figure | File | Source | Status |
|---|---|---|---|
| Figure 1 -- ERD | diagrams/fig4_erd.jpg | mermaid block in section 2 (this document) | To be rendered separately |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 ERD built from staged source (STC597 batch S339) |

---

*End of STC597 ERD (Business View v2.0)*
*Entities traced to local source: STC597.RPG F-specs and staged file definition SGMBSE.pf*
*Document standard: Business View v2 | December 2026*
