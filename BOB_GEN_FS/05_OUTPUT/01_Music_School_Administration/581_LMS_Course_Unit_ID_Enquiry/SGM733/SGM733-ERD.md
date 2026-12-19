# LMS Course Unit ID Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** LMS Course Unit ID Enquiry (SGM733CL / SGM733)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SLMCCT, SGMCCUL1, SCHUSR, MENUCTL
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

Four database files are accessed by the SGM733 module. The central entity is the
**LMS Course Unit** register (SLMCCT), read-only in this module. The other files provide
reference data for the detail screen.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS Course Unit | SLMCCT | LMS Course Unit ID | Central register -- positioned, paged, and detailed by SGM733 |
| Course Unit Master | SGMCCUL1 | Course Unit Abbreviation | Reference -- description and unit number on the detail screen |
| School User | SCHUSR | User Number | Reference -- last-updated-by name on the detail screen |
| System Control | MENUCTL | Control Key (1) | Reference -- screen header text |

---

## 2. ERD Diagrams

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LMS_COURSE_UNIT {
        char LmsCourseUnitId PK
        char Description
        char Abbreviation
        char CourseUnitRef FK
        char ClassType
        char Status
        num LastUpdatedDate
        num LastUpdatedTime
        num LastUpdatedBy FK
    }
    COURSE_UNIT_MASTER {
        char CourseUnitRef PK
        char UnitDescription
        num UnitNumber
    }
    SCHOOL_USER {
        num UserNumber PK
        char UserName
    }
    SYSTEM_CONTROL {
        num ControlKey PK
        char ScreenTitle
    }
    LMS_COURSE_UNIT }o--o| COURSE_UNIT_MASTER : "described by"
    LMS_COURSE_UNIT }o--o| SCHOOL_USER : "last updated by"
    LMS_COURSE_UNIT }o--o| SYSTEM_CONTROL : "screen header"
```

---

## 3. Entity Definitions

Field types below are inferred from usage in the staged RPG and display file; the physical
file definitions (PF/LE) for SLMCCT, SGMCCUL1, SCHUSR and MENUCTL are not staged in this
module folder.

### 3.1 LMS Course Unit (SLMCCT)

**Purpose:** The register of LMS Course Unit links. Each record connects an LMS course
unit ID to a parent course unit (by abbreviation) and an LMS class type, with a status and
audit fields. Read-only in this module.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID | Character 8 | Unique identifier; search and listing key |
| Description | Character 33 | Description of the LMS course unit |
| Abbreviation | Character 8 | Abbreviation of the unit |
| Course Unit Reference | Character 8 | Abbreviation of the parent course unit (looked up in the course unit master) |
| LMS Class Type | Character 10 | Class type code; text resolved from shared table partition SLCCTY |
| Status | Character 1 | A active / I inactive; text resolved from shared table partition SZSTSF |
| Last Updated Date | Numeric 8,0 | YYYYMMDD; displayed as DD/MM/YYYY |
| Last Updated Time | Numeric 6,0 | HHMMSS |
| Last Updated By | Numeric 5,0 | School user number; name resolved from the school user register |

### 3.2 Course Unit Master (SGMCCUL1)

**Purpose:** Master list of course units; used read-only to resolve the description and
unit number for the course unit referenced by an LMS Course Unit.

| Field | Type | Business meaning |
|---|---|---|
| Course Unit Reference | Character 8 | Abbreviation used as the lookup key by this module |
| Unit Description | Character 40 | Full description of the course unit, shown on the detail screen |
| Unit Number | Numeric 6,0 | Numeric unit identifier, shown on the detail screen |

### 3.3 School User (SCHUSR)

**Purpose:** Register of school users; used read-only to resolve the last-updated-by user
number into a display name.

| Field | Type | Business meaning |
|---|---|---|
| User Number | Numeric 5,0 | Unique school user identifier |
| User Name | Character 30 | Display name shown as Last Updated By |

### 3.4 System Control (MENUCTL)

**Purpose:** Shared screen header store; chained once with key 1 to fill the screen title
areas.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | Numeric 1,0 | Fixed value 1 for this chain |
| Screen Title | Character 40+78 | Header text shown at the top and bottom of the screens |

---

## 4. Relationship Descriptions

| From | To | Relationship | How it is used |
|---|---|---|---|
| LMS Course Unit | Course Unit Master | Many-to-one (optional) | The Course Unit Reference on each LMS Course Unit is looked up in the course unit master to fetch the description and unit number for the detail screen. A missing match leaves those areas blank. |
| LMS Course Unit | School User | Many-to-one (optional) | The Last Updated By user number is looked up in the school user register to fetch the display name. A missing match leaves the name blank. |
| LMS Course Unit | System Control | Display-only | Chained at program start; supplies the header text. Not a data relationship. |

---

## 5. Key Design Notes

1. **Read-only module.** No entity is created, updated, or deleted by SGM733; all
   relationships are lookups for display.
2. **Optional lookups.** Both the course unit master and school user lookups are
   non-mandatory: the program tolerates a missing match by displaying blanks.
3. **Code-to-text translation outside the schema.** Class type and status text come from
   shared table partitions (SLCCTY, SZSTSF) via the table lookup utility, not from
   database files named in this module.
4. **Dates stored as plain numeric** (YYYYMMDD) and converted at display time by a shared
   date utility.

---

## 6. Known Gaps and Migration Notes

- The physical file definitions for SLMCCT, SGMCCUL1, SCHUSR and MENUCTL are not staged in
  this module folder; field types above are inferred from the staged RPG and display file
  usage. Any statement about key structures or additional fields is "Unable to determine
  from source code."
- Migration should preserve the optional-lookup semantics (blanks, not errors) when the
  referenced records do not exist.
- The shared table partitions SLCCTY and SZSTSF are external to the database files in this
  module and must be included in any migration scope for the detail screen to display text.

---

*End of SGM733 ERD (Business View v2.0)*
*Document standard: Business View v2 | December 2026*
