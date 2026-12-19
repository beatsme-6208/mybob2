# Print LMS Course Unit List
## Entity Relationship Diagram (Business View)

> **Module:** Print LMS Course Unit List (SGM734)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SLMCCT, MENUCTL (input); SGM734RP (printer output, not staged)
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

This is a print-only module with a single business data source: the **LMS Course Unit**
register (SLMCCT), read in full and unfiltered. The menu control file supplies the report
header text. The output goes to the printer file SGM734RP, whose definition is not staged;
the report layout is "Unable to determine from source code."

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS Course Unit | SLMCCT | LMS Course Unit ID | Sole report data source -- entire register read in ID order |
| System Control | MENUCTL | Control Key (1) | Report header text (school name / screen title) |
| Report Output | SGM734RP | (printer file) | Printed list; definition not staged |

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
        char CourseUnitReference
        char LmsClassType
        char Status
    }
    SYSTEM_CONTROL {
        num ControlKey PK
        char ScreenTitle
    }
    SYSTEM_CONTROL ||--o{ LMS_COURSE_UNIT : "labels the report header"
```

> **Scope note:** The only persistent data relationship in this module is the report-to-
> register read. The printed output (SGM734RP) is an output artifact, not a database
> entity.

---

## 3. Entity Definitions

Field types below are inferred from usage in the staged RPG; the physical file definition
(PF) for SLMCCT is not staged in this module folder.

### 3.1 LMS Course Unit (SLMCCT)

**Purpose:** The register of LMS course units. Each record carries the unit identifier,
its description, its abbreviation, its parent course unit reference, its LMS class type,
and its status. The report prints every record.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID | Character 8 | Unique unit identifier; the report is listed in this order |
| Description | Character 33 | Description of the unit |
| Abbreviation | Character 8 | Abbreviation of the unit |
| Course Unit Reference | Character 8 | Abbreviation of the parent course unit |
| LMS Class Type | Character 10 | Class type code, printed as stored (no translation) |
| Status | Character 1 | Status code, printed as stored (no translation) |

### 3.2 System Control (MENUCTL)

**Purpose:** Shared screen header store; chained once at report start (key 1) to fill the
report header text areas.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | Numeric 1,0 | Fixed value 1 for this chain |
| Screen Title / School Name | Character 40+78 | Header text shown on the report header |

### 3.3 Report Output (SGM734RP)

**Purpose:** Printer file receiving the report. Referenced by the report (output file
entry); its DDS definition is not staged. The six values placed on each detail line are
provable from the staged RPG (ID, description, abbreviation, course unit reference, LMS
class type, status); column positions, headings, and captions are "Unable to determine
from source code."

---

## 4. Relationship Descriptions

| From | To | Relationship | How it is used |
|---|---|---|---|
| LMS Course Unit | Report Output | One-to-many (read) | Every register record produces exactly one detail line on the report, in ID order. |
| System Control | Report Output | Display-only | Chained at report start; supplies the header text. Not a data relationship. |

---

## 5. Key Design Notes

1. **Single-source report.** All printed data comes from one register; there are no joins
   or lookups in the report program.
2. **Read-only module.** SLMCCT is positioned and read only; no record is created,
   updated, or deleted.
3. **Unfiltered full extract.** The report is a complete data dump of the register,
   including inactive records; the status code is printed as-is.
4. **Code-to-text translation is absent.** Unlike the enquiry modules, the report does
   not call the table lookup utility; codes are printed exactly as stored.

---

## 6. Known Gaps and Migration Notes

- The physical file definition for SLMCCT is not staged in this module folder; field
  types above are inferred from the staged RPG usage. The full key structure and any
  additional fields are "Unable to determine from source code."
- The report's output specification section and the SGM734RP printer file definition are
  not staged; the printed layout is "Unable to determine from source code." Migration
  will need the complete report member to reproduce the layout exactly.
- The menu control file definition (MENUCTL) is shared with many modules; its PF is not
  staged here.

---

## Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Generated for S584 (584_Print_LMS_Course_Unit_List) |
| 2.0 | December 2026 | Copied+adapted from S584 set for S604; S-No and entry-point metadata updated (S604 menu calls SGM734 directly; S584 entry uses the SBMPGM driver with Parameter 1 = SGM734) |

---

*End of SGM734 ERD (Business View v2.0)*
*Document standard: Business View v2 | December 2026*
