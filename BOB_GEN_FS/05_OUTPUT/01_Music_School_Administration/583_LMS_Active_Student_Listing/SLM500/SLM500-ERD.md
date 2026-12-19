# LMS Active Student Listing
## Entity Relationship Diagram (Business View)

> **Module:** LMS Active Student Listing (SLM500CL / SLM500)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** MENUCTL, OPTIONX (via DAT506)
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

The staged SLM500/SLM500CL source is a selection-and-submission module: it validates
criteria and submits the report job. The only database files the staged source touches are
the screen header store and the option store (the latter via the year-range utility). The
LMS active student data consumed by the report lives in SLM501JQ, which is **not staged**;
its tables cannot be listed from source code.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| System Control | MENUCTL | Control Key (1) | Screen header text on SCRN1 |
| System Option | OPTIONX | Option Number | Valid year range (9911/9912) read by the year range utility; report job queue option 8228 resolved via MENU16 |
| School User | SCHUSR | User Number | Used indirectly by the SGM580 auth gate (chained by SGM580, not by SLM500) |

---

## 2. ERD Diagrams

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_CONTROL {
        num ControlKey PK
        char ScreenTitle
    }
    SYSTEM_OPTION {
        num OptionNumber PK
        char OptionValue
    }
    SCHOOL_USER {
        num UserNumber PK
        char UserName
        num AccessLevel
    }
    SYSTEM_OPTION ||--o{ SYSTEM_CONTROL : "configures (year range, job queue)"
    SCHOOL_USER ||--o{ SYSTEM_CONTROL : "access gate (via SGM580)"
```

> **Scope note:** The report data entities (the LMS active student records listed by
> SLM501JQ) are not shown because SLM501JQ is not staged. Any statement about them is
> "Unable to determine from source code."

---

## 3. Entity Definitions

Field types below are inferred from usage in the staged source; the physical file
definitions are not staged in this module folder.

### 3.1 System Control (MENUCTL)

**Purpose:** Shared screen header store; chained once by SLM500 with key 1 to fill the
screen title and school name areas on SCRN1.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | Numeric 1,0 | Fixed value 1 for this chain |
| Screen Title / School Name | Character 40+78 | Header text shown on SCRN1 |

### 3.2 System Option (OPTIONX)

**Purpose:** System configuration store. The staged module reads it in two ways: the
year-range utility (DAT506) chains it for option numbers 9911 (from year) and 9912 (to
year); the CL controller resolves option 8228 (report job queue) through the MENU16
utility.

| Field | Type | Business meaning |
|---|---|---|
| Option Number | Numeric 4,0 | Configuration item identifier (9911, 9912, 8228) |
| Option Value | Character 10 | Configured value (year or job queue name) |

### 3.3 School User (SCHUSR)

**Purpose:** Register of school users. Not chained by SLM500 itself, but used by the SGM580
authentication gate called from the CL controller.

| Field | Type | Business meaning |
|---|---|---|
| User Number | Numeric 5,0 | Unique school user identifier |
| User Name | Character 30 | Display name |
| Access Level | Numeric 1,0 | Checked against the minimum level (1) for this module |

---

## 4. Relationship Descriptions

| From | To | Relationship | How it is used |
|---|---|---|---|
| System Option | System Control | Configuration | Option values (year range, job queue) configure how the module validates input and where it sends jobs. |
| School User | System Control | Access gate | The SGM580 gate verifies the caller is a School User with at least access level 1 before any screen appears. |
| Selection criteria | Report job | Data handoff | The validated Year/Month (6 chars) and Excel flag (1 char) are the only data passed from this module to SLM501JQ; the job's own data sources are not provable from staged source. |

---

## 5. Key Design Notes

1. **Thin interactive layer.** SLM500/SLM500CL intentionally hold no report data; all
   selection criteria are validated interactively and handed to a background job.
2. **Configuration-driven behaviour.** The job queue (option 8228) and the valid year
   range (options 9911/9912) are data, not code -- administrators can change them without
   recompiling.
3. **Report job boundary.** SLM501JQ is the point where the actual LMS active student data
   is read; it is outside the staged source for this module.
4. **No writes.** The staged module writes no database records; it only reads reference
   and configuration files.

---

## 6. Known Gaps and Migration Notes

- The physical file definitions for MENUCTL and OPTIONX are not staged in this module
  folder; field types above are inferred from staged source usage.
- The tables, keys, and selection logic of the report job SLM501JQ are "Unable to
  determine from source code." A complete ERD for this business area requires the SLM501JQ
  source.
- Migration should preserve the option-number configuration items (8228, 9911, 9912) or
  map them to named configuration.

---

*End of SLM500 ERD (Business View v2.0)*
*Document standard: Business View v2 | December 2026*
