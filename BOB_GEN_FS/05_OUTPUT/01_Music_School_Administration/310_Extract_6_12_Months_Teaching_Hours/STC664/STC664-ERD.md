# Extract 6/12 Months Teaching Hours
## Entity Relationship Diagram (Business View)

> **Module:** Extract 6/12 Months Teaching Hours (STC664CL / STC664)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (as applicable)
> **Physical Files:** WRKDLC, WRKDPT (work), TBLSTR, SGMBSE, MENUPRF, MENUCTL, SCHUAL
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

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Selected School (run scope) | WRKDLC | School Number | Write -- single school selections stored for the batch job (multi-member) |
| Selected Course Base (run scope) | WRKDPT | Base Number | Write -- single course-base selections stored for the batch job (multi-member) |
| School Master | TBLSTR | School Number | Read -- school existence and name |
| Base Master | SGMBSE | Base Number | Read -- course-base existence and name |
| User Profile Mapping | MENUPRF | IBM i user profile | Read -- maps profile to school user number |
| System Control | MENUCTL | Position 1 | Read -- screen header text |
| School User Authority (conditional) | SCHUAL | User + School | Conditionally read -- sales-team/staff access check (comment markers in staged source) |

---

## 2. ERD Diagrams

### Figure 1 -- Run Scope Structure

> **Figure 1 -- Run Scope Structure**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SELECTED_SCHOOL_RUN_SCOPE {
        num SchoolNumber PK
        char SelectedFlag
    }
    SELECTED_COURSE_BASE_RUN_SCOPE {
        num BaseNumber PK
        num DeptNumber
        num SubDeptNumber
        num ClassNumber
        num SubClassNumber
    }
    SCHOOL_MASTER {
        num SchoolNumber PK
        char SchoolName
    }
    BASE_MASTER {
        num BaseNumber PK
        char BaseName
    }
    SELECTED_SCHOOL_RUN_SCOPE }o--|| SCHOOL_MASTER : "validates against"
    SELECTED_COURSE_BASE_RUN_SCOPE }o--|| BASE_MASTER : "validates against"
```

### Figure 2 -- User and System Context

> **Figure 2 -- User and System Context**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER_PROFILE_MAPPING {
        char IbmProfile PK
        num SchoolUserNumber FK
    }
    SCHOOL_USER_AUTHORITY {
        num SchoolUserNumber FK
        num SchoolNumber FK
    }
    SYSTEM_CONTROL {
        char SystemNameCentred
        char ScreenTitle
    }
    USER_PROFILE_MAPPING ||--o{ SCHOOL_USER_AUTHORITY : "authorises for"
```

---

## 3. Entity Definitions

### 3.1 Selected School (WRKDLC) -- run scope work file

**Purpose:** Multi-member work file holding the schools selected for THIS run. The
controller creates a fresh member per run and overrides the file to it; the batch job
STC665JQ reads it. Single typed selections are written here by STC664 (skip if already
present); multi-selections are written directly by the shared school multi-selection
utility (SST632).

| Business Field | Type | Business meaning |
|---|---|---|
| Store/School Number | Numeric 3,0 | The selected school |

Full record layout not staged; only the school number is provable from STC664 usage.

### 3.2 Selected Course Base (WRKDPT) -- run scope work file

**Purpose:** Multi-member work file holding the course bases selected for this run.
Single typed selections are written here (department/sub-department/class/sub-class
sub-fields zeroed); multi-selections are written by the course-base multi-selection.

| Business Field | Type | Business meaning |
|---|---|---|
| Base Number | Numeric | The selected course base |
| Dept / Sub-Dept / Class / Sub-Class | Numeric | Sub-scope parts, zeroed for whole-base selection |

Full record layout not staged; provable from STC664 usage only.

### 3.3 School Master (TBLSTR) and Base Master (SGMBSE)

**Purpose:** Reference directories. TBLSTR validates the typed school number and
supplies its name for display; SGMBSE validates the typed course base number and
supplies its name.

### 3.4 User Profile Mapping (MENUPRF), School User Authority (SCHUAL), System Control (MENUCTL)

**Purpose:** MENUPRF maps the IBM i profile to the school user number used by the
authority check. SCHUAL (sales-team/staff access file) is conditionally referenced --
its file definition is commented out in the staged source. MENUCTL supplies header text.

---

## 4. Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys are
visible from the staged sources.

| ID | From | To | Type | Description |
|---|---|---|---|---|
| R-001 | Selected School (run scope) | School Master | Many-to-one | Typed school must exist; multi-select writes are the utility's responsibility |
| R-002 | Selected Course Base (run scope) | Base Master | Many-to-one | Typed base must exist |
| R-003 | User Profile Mapping | School User Authority | One-to-many | Authority rows per user per school (conditional check) |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Multi-member isolation | WRKDPT/WRKDLC are shared physical files; per-run members keep concurrent runs apart. Cancel zaps the member. |
| Identical structure to STC673 | Same work files, same multi-selection utilities, same job-queue pick (option 9322); only the parameter set differs (6/12-month option instead of joined/terminated date filters). |
| Flag semantics changed in 2024 | Blank selection used to set flag 'A' (all); the 24076 change sets 'N' instead. The flags (MTRNUM/MCRBSE) plus the option go to the batch job as parameters. |
| Work files are update + auto-lock | Both work files are opened as update files with auto-lock ('A' in F-spec). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Work-file DDS not staged | WRKDPT/WRKDLC layouts beyond the provable fields are unknown. | Migration must confirm against live DDS |
| Batch job not staged | STC665JQ (consumer of the work members) not found; how it reads members and computes the 6/12-month hours is undocumented. | Core business output cannot be documented from staging |
| SCHUAL ambiguity | File definition commented out in staged source; authority-check state partially ambiguous. | Authority behaviour needs live confirmation |
| SST681 not staged | Course-base multi-selection utility not found; its writes to WRKDPT are assumed from the screen flag pattern. | Unable to determine from source code |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 1, Figure 2 | ERD -- run scope structure and user/system context |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD, Business View v2 (business-term entity names) |

---

*End of STC664 ERD -- Business View v2.0*
*Field meanings derived from local read of 01_SOURCE_FILE\STC664_Extract_6_12_Months_Teaching_Hours\STC664.RPG, STC664CL.CLP and STC664FM.DSPF*
