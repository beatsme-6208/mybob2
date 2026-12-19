# Print LMS Course Unit Book List
## Entity Relationship Diagram (Business View)

> **Module:** Print LMS Course Unit Book List (SGM737, called directly from the S605 menu; the S585 menu used SBMPGM, Parameter 1 = SGM737)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SLMCCBL1, SLMCCT, MENUCTL (input); SGM737RP (printer output, not staged)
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

This is a print-only module. The report data source is the **LMS Course Unit Book**
register in its keyed report form (SLMCCBL1), read in full and unfiltered. The LMS Course
Unit register (SLMCCT) is chained per record to resolve the description. The menu control
file supplies the report header text. The output goes to the printer file SGM737RP, whose
definition is not staged; the report layout is "Unable to determine from source code."

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS Course Unit Book | SLMCCBL1 | LMS Course Unit ID (+ report file key) | Report data source -- entire population read in ID order |
| LMS Course Unit | SLMCCT | LMS Course Unit ID | Reference -- description for each printed line |
| System Control | MENUCTL | Control Key (1) | Report header text (school name / screen title) |
| Report Output | SGM737RP | (printer file) | Printed list; definition not staged |

---

## 2. ERD Diagrams

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LMS_COURSE_UNIT {
        char LmsCourseUnitId PK
        char Description
    }
    LMS_COURSE_UNIT_BOOK {
        char LmsCourseUnitId PK
        num StartMonth
        char BookNumber
        char Blueprint
        char Status
    }
    SYSTEM_CONTROL {
        num ControlKey PK
        char ScreenTitle
    }
    LMS_COURSE_UNIT ||--o{ LMS_COURSE_UNIT_BOOK : "has book records"
    LMS_COURSE_UNIT_BOOK }o--o| LMS_COURSE_UNIT : "description resolved from"
    SYSTEM_CONTROL ||--o{ LMS_COURSE_UNIT_BOOK : "labels the report header"
```

> **Scope note:** The only data relationship used by the report is the book-to-unit
> description lookup. The printed output (SGM737RP) is an output artifact, not a database
> entity.

---

## 3. Entity Definitions

Field types below are inferred from usage in the staged RPG; the physical file
definitions (PF/LF) for SLMCCBL1, SLMCCT, and MENUCTL are not staged in this module
folder.

### 3.1 LMS Course Unit Book (SLMCCBL1)

**Purpose:** The keyed report source for the LMS Course Unit Book register. Each record
carries a book number, a blueprint description, a start month, and a status. The report
prints every record. The "L1" naming indicates a keyed (likely logical) file over the
book register -- the interactive enquiry module SGM735 uses the physical register SLMCCB
directly, whereas this report reads SLMCCBL1. Whether SLMCCBL1 applies any selection or
ordering beyond the base register is "Unable to determine from source code" (definition
not staged).

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID | Character 8 | Identifies the LMS course unit the book belongs to; the report is listed in this order |
| Start Month | Numeric 2,0 | Month the book applies from |
| Book Number | Character 2 | Short book identifier |
| Blueprint | Character 40 | Free-text description of the book material |
| Status | Character 1 | Status code, printed as stored (no translation) |

### 3.2 LMS Course Unit (SLMCCT)

**Purpose:** The register of LMS course units; chained read-only by each book record's LMS
Course Unit ID to resolve the Description on the printed line. A failed lookup leaves the
description blank.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID | Character 8 | Key used for the description lookup |
| Description | Character 33 | Description shown on the printed line |

### 3.3 System Control (MENUCTL)

**Purpose:** Shared screen header store; chained once at report start (key 1, error 99)
to fill the report header text areas.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | Numeric 1,0 | Fixed value 1 for this chain |
| Screen Title / School Name | Character 40+78 | Header text shown on the report header |

### 3.4 Report Output (SGM737RP)

**Purpose:** Printer file receiving the report (F-spec entry 01). The six values placed
on each detail line are provable from the staged RPG (LMS Course Unit ID, description,
start month, book number, blueprint, status); column positions, headings, and captions
are "Unable to determine from source code" (definition not staged).

---

## 4. Relationship Descriptions

| From | To | Relationship | How it is used |
|---|---|---|---|
| LMS Course Unit | LMS Course Unit Book | One-to-many | Each LMS Course Unit can have several book records (different start month / book number combinations). The report prints book records and resolves each line's description from its parent unit. |
| LMS Course Unit Book | LMS Course Unit | Many-to-one (optional lookup) | Chained per record; a missing unit record leaves the printed description blank. |
| LMS Course Unit Book | Report Output | One-to-many (read) | Every book record produces exactly one detail line, in ID order. |
| System Control | Report Output | Display-only | Chained at report start; supplies the header text. Not a data relationship. |

---

## 5. Key Design Notes

1. **Report-file source, not the physical register.** Unlike the interactive enquiry
   (SGM735 on SLMCCB), this report reads SLMCCBL1, a keyed report file. The two modules
   can therefore show different populations if the report file applies selection or
   ordering.
2. **Read-only module.** All three input files are read only; the report writes to the
   printer file exclusively.
3. **Unfiltered full extract.** The report is a complete dump of whatever SLMCCBL1
   exposes, including inactive records; the status code is printed as-is.
4. **Code-to-text translation is absent.** The report does not call the table lookup
   utility; codes are printed exactly as stored.
5. **Optional description lookup.** The SLMCCT chain is non-mandatory: a missing match
   prints a blank description rather than an error.

---

## 6. Known Gaps and Migration Notes

- The definitions of SLMCCBL1, SLMCCT, and MENUCTL are not staged in this module folder;
  field types above are inferred from the staged RPG usage. The full key structure of
  SLMCCBL1 and any fields beyond those used by the report are "Unable to determine from
  source code."
- Whether SLMCCBL1 is a logical file over SLMCCB (or another object), and whether it
  filters or re-orders records, is "Unable to determine from source code." Migration
  must stage the file definition to confirm the printed population matches the physical
  register.
- The report's output specification section and the SGM737RP printer file definition are
  not staged; the printed layout is "Unable to determine from source code." Migration
  will need the complete report member to reproduce the layout exactly.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Original document set for menu S585 (SBMPGM driver entry) |
| 2.1 | December 2026 | Copied+adapted from S585 set for menu S605; S-No metadata updated to S605; entry-point difference documented in the module header (S605 menu calls SGM737 directly; S585 menu used the SBMPGM driver, Parameter 1 = SGM737); data model unchanged |

---

*End of SGM737 ERD (Business View v2.1)*
*Document standard: Business View v2 | December 2026*
