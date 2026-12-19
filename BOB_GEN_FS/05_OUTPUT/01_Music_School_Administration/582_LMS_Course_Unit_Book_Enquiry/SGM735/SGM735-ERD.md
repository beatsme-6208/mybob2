# LMS Course Unit Book Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** LMS Course Unit Book Enquiry (SGM735CL / SGM735)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SLMCCB, SLMCCT, SCHUSR, MENUCTL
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

Four database files are accessed by the SGM735 module. The central entity is the
**LMS Course Unit Book** register (SLMCCB), read-only in this module. The other files
provide reference data for the listing rows and the detail screen.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS Course Unit Book | SLMCCB | LMS Course Unit ID (+ start month / book number) | Central register -- positioned, paged, and detailed by SGM735 |
| LMS Course Unit | SLMCCT | LMS Course Unit ID | Reference -- description for listing rows and the detail screen |
| School User | SCHUSR | User Number | Reference -- last-updated-by name on the detail screen |
| System Control | MENUCTL | Control Key (1) | Reference -- screen header text |

---

## 2. ERD Diagrams

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LMS_COURSE_UNIT_BOOK {
        char LmsCourseUnitId PK
        num StartMonth PK
        char BookNumber PK
        char Blueprint
        char Status
        num LastUpdatedDate
        num LastUpdatedTime
        num LastUpdatedBy FK
    }
    LMS_COURSE_UNIT {
        char LmsCourseUnitId PK
        char Description
    }
    SCHOOL_USER {
        num UserNumber PK
        char UserName
    }
    SYSTEM_CONTROL {
        num ControlKey PK
        char ScreenTitle
    }
    LMS_COURSE_UNIT ||--o{ LMS_COURSE_UNIT_BOOK : "has book records"
    LMS_COURSE_UNIT_BOOK }o--o| SCHOOL_USER : "last updated by"
    LMS_COURSE_UNIT_BOOK }o--o| SYSTEM_CONTROL : "screen header"
```

---

## 3. Entity Definitions

Field types below are inferred from usage in the staged RPG and display file; the physical
file definitions (PF/LE) for SLMCCB, SLMCCT, SCHUSR and MENUCTL are not staged in this
module folder.

### 3.1 LMS Course Unit Book (SLMCCB)

**Purpose:** The register of book entries for LMS course units. Each record carries a book
number, a blueprint description, a start month, and a status, plus audit fields. Read-only
in this module.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID | Character 8 | Identifies the LMS course unit the book belongs to; search and listing key |
| Start Month | Numeric 2,0 | Month the book applies from; part of the row identity |
| Book Number | Character 2 | Short book identifier; part of the row identity; returned in selection mode |
| Blueprint | Character 40 | Free-text description of the book material |
| Status | Character 1 | A active / I inactive; text resolved from shared table partition SZSTSF |
| Last Updated Date | Numeric 8,0 | YYYYMMDD; displayed as DD/MM/YYYY |
| Last Updated Time | Numeric 6,0 | HHMMSS |
| Last Updated By | Numeric 5,0 | School user number; name resolved from the school user register |

### 3.2 LMS Course Unit (SLMCCT)

**Purpose:** The register of LMS Course Unit links; used read-only here to resolve the
Description column on the listing rows and on the detail screen.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID | Character 8 | Key used for the description lookup |
| Description | Character 33 | Description shown in the Description column and on the detail |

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
| LMS Course Unit | LMS Course Unit Book | One-to-many | Each LMS Course Unit can have several book records (different start month / book number combinations). The module lists book records and resolves each row's description from its parent unit. |
| LMS Course Unit Book | School User | Many-to-one (optional) | The Last Updated By user number is looked up in the school user register to fetch the display name. A missing match leaves the name blank. |
| LMS Course Unit Book | System Control | Display-only | Chained at program start; supplies the header text. Not a data relationship. |

---

## 5. Key Design Notes

1. **Read-only module.** No entity is created, updated, or deleted by SGM735; all
   relationships are lookups for display.
2. **Row identity is composite in effect.** Because several book records share the same
   LMS Course Unit ID, the detail screen re-matches on blueprint, status, start month, and
   book number to guarantee the exact row is displayed.
3. **Optional lookups.** The LMS Course Unit and school user lookups are non-mandatory:
   the program tolerates a missing match by displaying blanks.
4. **Code-to-text translation outside the schema.** Status text comes from a shared table
   partition (SZSTSF) via the table lookup utility.
5. **Dates stored as plain numeric** (YYYYMMDD) and converted at display time by a shared
   date utility.

---

## 6. Known Gaps and Migration Notes

- The physical file definitions for SLMCCB, SLMCCT, SCHUSR and MENUCTL are not staged in
  this module folder; field types above are inferred from the staged RPG and display file
  usage. Any statement about the exact composite key structure of SLMCCB or additional
  fields is "Unable to determine from source code."
- Migration should preserve the optional-lookup semantics (blanks, not errors) when the
  referenced records do not exist.
- The shared table partition SZSTSF is external to the database files in this module and
  must be included in any migration scope for the detail screen to display status text.

---

*End of SGM735 ERD (Business View v2.0)*
*Document standard: Business View v2 | December 2026*
