# Exam Grade Subjects Master Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Exam Grade Subjects Master Maintenance (SXM586CL / SXM586)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMGRD (referenced as GRDTBL), MENUCTL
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

The SXM586 module is READ-ONLY: it never writes, updates, or deletes any record. Two
database files are actually accessed. The central entity is the **Examination Grade
Record** (SGMGRD, referenced as GRDTBL -- the same grade master maintained by the
sibling module SXM507); **System Control** (MENUCTL) supplies screen text. A third file
(SGMGRDL1) is declared but never referenced, and the grade-subject records themselves
are owned by the companion maintenance program SXM583 (not staged) -- shown here as a
context entity only.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Grade Record | SGMGRD (GRDTBL) | SCSRC | Grade code (8 chars, chain field) | Read-only lookup: chain / read / readp / setll / setgt |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |
| Grade Subject Detail (context only) | (unknown -- owned by SXM583) | -- | -- | NOT accessed by this module; maintenance happens in SXM583 |
| Exam Grade Subject Link (declared, unused) | SGMGRDL1 | SCSRC | -- | F-spec declared (IF/K) but never referenced -- vestigial |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Grade Lookup and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE {
        string GradeCode PK
        numeric GradeNumber
        string GradeName
        string GradeDescription
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    GRADE_SUBJECT_DETAIL {
        string GradeNumber FK
        string SubjectCode FK
        string DetailAttributes
    }
    EXAM_GRADE ||--o{ GRADE_SUBJECT_DETAIL : "grade selected for subject maintenance"
    SYSTEM_CONTROL ||--o{ EXAM_GRADE : "screen header for"
```

> **Rendering note:** GRADE_SUBJECT_DETAIL is shown for context only -- SXM586 does NOT
> open it; the companion program SXM583 (not staged) owns that access. All relationships
> are application-level lookups, not stored constraints. Attributes of
> GRADE_SUBJECT_DETAIL: Unable to determine from source code.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Examination Grade Record (SGMGRD, referenced as GRDTBL)

**Purpose:** The read-only lookup file for this module: examination grade records,
chained by grade code (the screen's SHRTNM field, 8 chars) and stepped through with
READ / READP / SETLL / SETGT for roll-key paging. Opened IF (read-only) and renamed
GRDTBL.

> **Gap:** the SGMGRD file source is not staged. Full record layout and key definition:
> Unable to determine from source code. The fields below are provable from SXM586.RPG
> usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | (chain field -- not directly named) | Character 8 (inferred) | PK (inferred) | The screen's Exam Grade Code (SHRTNM) chains against it |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Loaded into GRDNUM (6Y0, EDTCDE(Z)) |
| Grade Name | SXMGNM | Character (inferred) | -- | Loaded into the description field by the Cmd03 and roll paths |
| Grade Description | SXMGDS | Character 40 (inferred) | -- | Loaded into GRDDSC by the Enter, Cmd02, and roll paths |

---

### 3.2 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Accessed as a
single control record (chain on key 1). Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 18) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

---

### 3.3 Grade Subject Detail (context entity -- owned by SXM583, NOT accessed here)

**Purpose:** The grade-subject records that the module's users ultimately maintain are
added, changed, and deleted by the companion program SXM583 (Cmd07 handoff, passing the
grade number and the internal user number). SXM586 opens NO grade-subject file. The file
name, layout, and key: Unable to determine from source code (SXM583 is not staged).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| (all) | (unknown) | -- | -- | Unable to determine from source code |

---

### 3.4 Exam Grade Subject Link (SGMGRDL1 -- declared, unused)

**Purpose:** The program declares file SGMGRDL1 (IF/K, F-spec line 10) but never
references it anywhere in the body -- a leftover from the sibling module template. Its
purpose: Unable to determine from source code.

---

## 4. Relationship Descriptions

All relationships are **application-level only**. There are no database-level foreign key
constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Grade Record | Grade Subject Detail (context) | SGMGRD -> (SXM583's file) | Application-level handoff | Inferred (SXM583 not staged) | The selected grade's number is passed to SXM583, which maintains the subjects attached to that grade. No stored relationship visible from this source. |
| R-002 | Examination Grade Record | System Control | SGMGRD -> MENUCTL | n/a (screen header) | Confirmed | The screen displays the centred system name and footer from System Control. Read at program startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | No WRIT / UPDAT / DELE operations exist in SXM586; only the grade master and MENUCTL are read. |
| Grade code key | Records are chained by the 8-char grade code (SHRTNM); the grade number (SXMGNU, 6-digit numeric) is a separate attribute displayed as GRDNUM. |
| Two description sources | Enter / Cmd02 / roll paths load SXMGDS (description); the Cmd03 path loads SXMGNM (name) into the same field -- the two paths can show different text. |
| Handoff model | Cmd07 (and Cmd02 when found) calls SXM583(GRDNUM, INNUMB); the grade-subject edit UI lives entirely inside SXM583. |
| User number passthrough | INNUMB (from the controller) is forwarded to SXM583 for audit stamping there; SXM586 does no stamping itself. |
| Roll navigation | Roll-Up/Down step one grade record via READ / SETLL+READ and READP / SETGT *HIVAL + READP against the grade master. |
| Rename quirk | The file is renamed GRDTBL; most references use GRDTBL, but the roll-up block (line 126) references the original name SGMGRD -- a source quirk; the effective file is the same. |
| Vestigial items | SGMGRDL1 declared unused; CHUSR commented out; indicators 14/33 set at startup but not referenced by the display file; SCODE and TTIME have no visible declaration (no D-spec section in the staged source). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Companion programs not staged | SXM530 (grade-subject search), SXM508 (grade search), SXM583 (grade-subject maintenance -- all editing), SXM531 (listing print) are called but not staged. | Migration risk -- the real business logic for this module's purpose lives in SXM583 |
| File definitions not staged | SGMGRD layout is inferred from usage only; the grade-subject file(s) owned by SXM583 are not visible. | Migration risk -- files must be recovered or rebuilt from the live system |
| No database-level referential integrity | R-001 is application-level handoff only. | Data integrity risk |
| Shared utilities | DATE10 and SBMPGM are external shared programs required for screen date and print submission. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Grade Lookup and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM586 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM586 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: MENUCTL.pf*
*SGMGRD layout partially inferred from SXM586.RPG (file source not staged)*
*Document standard: Business View v2 | December 2026*