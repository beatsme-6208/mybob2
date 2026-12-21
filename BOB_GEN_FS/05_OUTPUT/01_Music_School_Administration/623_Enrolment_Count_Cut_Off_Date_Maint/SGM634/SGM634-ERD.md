# Enrolment Count Cut-Off Date Maint
## Entity Relationship Diagram (Business View)
> **Module:** Enrolment Count Cut-Off Date Maint (SGM634CL / SGM634)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SGMPTB, SCHUSR, MENUCTL, SGM634FM (display)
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
| Statement Generation | SGMPTB | Program key + Generation month + Day | Primary table: the maintained enrolment count cut-off dates (program key 'SEN500') |
| School User | SCHUSR | Internal user number | Audit owner: created by / last updated by, name resolution |
| Menu Control | MENUCTL | Control key 1 | System banner values (system name, screen control string) |
| Enrolment Count Program | SEN500 (program, no staged file) | Program ID 'SEN500' | Conceptual consumer of the cut-off date |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STATEMENT_GENERATION }o--|| SCHOOL_USER : "created by"
    STATEMENT_GENERATION }o--|| SCHOOL_USER : "updated by"
    STATEMENT_GENERATION }o--|| ENROLMENT_COUNT_PROGRAM : "cut-off date for"

    STATEMENT_GENERATION {
        string ProgramKey
        string GenerationMonth
        number CutOffDay
        string Remark
        date CreatedDate
        time CreatedTime
        string CreatedBy
        date LastUpdatedDate
        time LastUpdatedTime
        string LastUpdatedBy
    }
    SCHOOL_USER {
        number InternalUserNumber
        string UserName
    }
    ENROLMENT_COUNT_PROGRAM {
        string ProgramId
        string Purpose
    }
    MENU_CONTROL {
        string SystemName
        string CenteredSystemName
        string ScreenControlString
    }
```

## 3. Entity Definitions

### 3.1 Statement Generation (SGMPTB)

Shared generation table; this module maintains the rows for program key 'SEN500'.
Physical file definition is not staged; fields documented from program usage.

| Field | Type | Business meaning |
|---|---|---|
| SPBPGM | Char 8 | Program key; fixed to 'SEN500' in this module (key part 1) |
| SPBIYM | Numeric 6 | Generation month YYYYMM (key part 2) |
| SPBDAY | Numeric 2 | Cut-off day within the generation month, 1 to 31 (key part 3) |
| SPBDSC | Char 40 | Remark maintained by the user |
| SPBCDT | Numeric 8 | Created date (YYYYMMDD), stamped on add |
| SPBCTI | Numeric 6 | Created time, stamped on add |
| SPBCID | Numeric 5 | Created by (internal user number), stamped on add |
| SPBUDT | Numeric 8 | Last updated date (YYYYMMDD), stamped on update |
| SPBUTI | Numeric 6 | Last updated time, stamped on update |
| SPBUID | Numeric 5 | Last updated by (internal user number), stamped on update |

### 3.2 School User (SCHUSR)

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | Numeric 5 | Internal user number (key) |
| SCHNAM | Char 30 | User name (resolved for the "last updated by" display) |

(Additional fields exist in the staged file definition -- password, created/updated
audit -- but are not used by this module.)

### 3.3 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| CTLNAM | Char 40 | System name |
| CTLCTR | Char 40 | Centred system name (shown in the screen banner) |
| CTLSCR | Char 78 | Screen control string (shown at the bottom of the screen) |

### 3.4 Enrolment Count Program (SEN500)

Conceptual entity: the enrolment count program that consumes the maintained cut-off
dates. It is referenced only by its program key 'SEN500'; no staged file or program
source exists for it in this module.

| Field | Type | Business meaning |
|---|---|---|
| Program ID | Char | 'SEN500' -- the enrolment count program key used as the row key |
| Purpose | Text | Consumes the per-month cut-off date (behaviour: Unable to determine from source code.) |

## 4. Relationship Descriptions

- **STATEMENT_GENERATION -- SCHOOL_USER (created by):** each record's creation audit
  holds an internal user number; many records can be created by the same user.
- **STATEMENT_GENERATION -- SCHOOL_USER (updated by):** each record's last-updated
  audit holds an internal user number; the detail screen resolves it to the user's
  name in the school user master.
- **STATEMENT_GENERATION -- ENROLMENT_COUNT_PROGRAM:** every row maintained by this
  module belongs to the enrolment count program key 'SEN500'; one row per generation
  month + day defines that month's cut-off date for the enrolment count.
- **MENU_CONTROL** is a standalone system-wide record read once at start-up for the
  screen banner; it has no data-level relationship to the maintained records.

## 5. Key Design Notes

- The module is a single-table maintenance screen: all reads, writes, updates and
  deletes target SGMPTB rows for the fixed program key 'SEN500'.
- The key is three-part (program key + month + day), so the same month can hold only
  one record per program; a duplicate month + day on add is rejected.
- Entity names in the diagram are business terms; physical file and field names appear
  in the overview table and definitions only, per the Business View v2 standard.
- The shared table is also used by other statement generation modules under their own
  program keys (for example the payment statement generation date module, program
  family SGM631/SGM632/SGM633); this module never touches those rows.
- The detail screen still carries the "Payment Statement Generation Table" title and
  the 'SGM631-2' label from that shared family; the screen 1 title
  ("Enrolment Count Cut-off Date Mtd") is the authoritative name of this module.

## 6. Known Gaps and Migration Notes

- The physical file definition of SGMPTB is not staged; field types and lengths above
  are documented from program usage. Fields beyond those referenced are "Unable to
  determine from source code."
- The enrolment count program (SEN500) and its use of the cut-off date are not staged;
  the consumption behaviour is "Unable to determine from source code."
- The print job (SBM001 driver with listing program SGM633) is not staged; the listing
  layout is "Unable to determine from source code."
- The menu control file (MENUCTL) is a CTLSRC shared utility file; only the banner
  fields are used by this module.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SGM634CL.CLP, SGM634.RPG, SGM634FM.DSPF |
