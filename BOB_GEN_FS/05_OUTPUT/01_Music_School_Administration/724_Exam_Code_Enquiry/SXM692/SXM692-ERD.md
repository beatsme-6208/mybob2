# Exam Code Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Exam Code Enquiry (SXM692CL / SXM692)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMEXML1, MENUCTL; display file SXM692FM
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

The program reads one keyed database logical file and one shared control file, and
writes screen records to one work-station display file. The examination master
logical is the central entity: the program positions it on the incoming search
code, then reads it sequentially, and each record produces one row of the on-screen
list (examination name + converted update date). The system control file is read
once at start-up; its record is not visibly used. The display file definition is
not staged, so the screen entity is documented only from the record format names
and work-field usage in the source.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Master Logical | SGMEXML1 | SCSRC (inferred) | Position by the 8-char search code (set-position); key definition not staged -- sibling programs chain it on the examination name | Central -- source of every listed row; supplies exam name and update date |
| System Control | MENUCTL | CTLSRC | Chain key 1 (literal) | Read once at start-up; record not visibly used -- probable template residue |
| Exam Code Enquiry Screen | SXM692FM (display file) | -- | -- | Output -- SCRN1 control record, SCRN2 list rows, SCRN3 footer/labels; display file definition not staged |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Examination Master Logical, System Control, and Enquiry Screen

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER_LOGICAL {
        string ExamName
        date ExamUpdateDateYMD
        string SearchCodeKey
    }
    SYSTEM_CONTROL {
        numeric ControlKey
    }
    EXAM_CODE_ENQUIRY_SCREEN {
        string SearchCode
        string ControlRecord
        string ListRow
        string FooterLabels
    }
    EXAM_MASTER_LOGICAL ||--o{ EXAM_CODE_ENQUIRY_SCREEN : "each record read loads one screen row"
    SYSTEM_CONTROL ||--|| EXAM_CODE_ENQUIRY_SCREEN : "read at start-up, record not visibly used"
```

> **Rendering note:** all relationships are application-level reads inside SXM692;
> their join keys are inferred from RPG usage because the file definitions and the
> display file definition are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 Examination Master Logical (SGMEXML1)

**Purpose:** Keyed logical over the examination master data. The program positions
it on the incoming 8-character search code, then reads records sequentially from
that position; each record produces one row of the on-screen list. At most 15 rows
per load (page size 15).

> **Gap:** the SGMEXML1 file source is not staged. Fields below are provable from
> SXM692.rpg usage only. Full record layout and key definition: Unable to determine
> from source code. Sibling programs in the SXM exam family chain the same logical
> on the examination name, and sibling program SXM506 reads the examination master
> physical file directly with the same update-date field name -- both suggest the
> logical sits over the examination master; inference, not provable from staged
> source.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Name | SXMNAM | Character (inferred) | -- | Moved to the display name field for each loaded row |
| Exam Update Date | SXMUDT | Numeric 8,0 (inferred, YMD) | -- | Converted to DMY by DAT507 for display |
| Search Code | (position factor) | Character 8 (inferred) | -- | The set-position factor; what key segment it matches: Unable to determine from source code |
| (other fields) | -- | -- | -- | Unable to determine from source code |

### 3.2 System Control (MENUCTL)

**Purpose:** Shared control file. Opened, chained on key value 1, and closed during
initialisation. The found indicator is never tested and no field of the record is
moved by any visible operation. Sibling interactive programs use this file for
screen header/footer text; here the read appears to be template residue.
Source: shared control file, Available (CTLSRC). Full field usage in this module:
Unable to determine from source code.

### 3.3 Exam Code Enquiry Screen (SXM692FM, display file)

**Purpose:** The interactive output. The program writes three record types: the
control record (written on clear/new-search and on every screen display cycle),
the list rows (one per loaded examination record, written with relative-record
addressing for the on-screen list), and a footer/labels record written before every
screen display. The program also maps two positions of the display-file information
area to a subfile-location work field and re-syncs the list start position from it
after each display. The display file member is not staged, so the record format
layouts, field positions, and command key definitions: Unable to determine from
source code.

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Master Logical | Exam Code Enquiry Screen | SGMEXML1 -> SXM692FM | One-to-many control flow | Confirmed (usage) | Each examination record read produces one list row (examination name + converted update date) between the control-record writes. |
| R-002 | System Control | Exam Code Enquiry Screen | MENUCTL -> (none visible) | Read-only, no visible effect | Confirmed (usage) | Record chained at start-up on key 1; no field is moved; probable template residue. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Position-and-scroll enquiry | Set-position on the search code, then sequential reads of up to 15 records per load; position state (relative-record position, saved position, start position) tracked across screens. |
| Read-only | No database file is written; the only output is screen records. |
| Date conversion | Update dates converted from YMD to DMY per record via shared utility DAT507. |
| No batch submission | The enquiry runs inside the job the menu starts; there is no SBMJOB, no job queue reference, no batch engine. |
| No authority check | Neither controller nor program contains an auth call; access rests on menu and object authority. |
| Source anomalies | Duplicate unconditional branch back to the display loop head; unused load-loop tag; start-up reads (control record, system date) with no visible effect. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SGMEXML1 and MENUCTL layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| Display file not staged | SXM692FM member absent; screen layout and command keys undocumented. | Screen fidelity requires live comparison |
| Logical-over-physical not provable | The relationship between SGMEXML1 and the examination master physical file is inferred from family usage, not staged. | Migration mapping needs live confirmation |
| No database-level referential integrity | R-001..R-002 are application-enforced. | Data integrity risk |
| Controller staged, no auth | SXM692CL is a thin wrapper; the calling menu is not staged. | Menu-level control: Unable to determine from source code |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Examination Master Logical, System Control, Exam Code Enquiry Screen (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM692 (module S724) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM692 ERD -- Business View v2.0, module S724.*