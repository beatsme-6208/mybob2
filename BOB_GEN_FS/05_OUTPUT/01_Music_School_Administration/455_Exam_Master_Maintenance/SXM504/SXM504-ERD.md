# Exam Master Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Exam Master Maintenance (SXM504CL / SXM504)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMEXML1, SGMEXE, SGMEXM, SGMBSE, SGMEXB, SCHGLR, SCHUSR, MENUCTL, BLFLD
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

The SXM504 module accesses nine database files. The central entities are the
**Examination Master** (written via SGMEXML1's extended record format) and the
**Exam Extension** (SGMEXE, holding status, GST flag, and the exam-period reference
flag). SGMEXM (read-only) supplies the highest-number allocation source. The remaining
files are read-only references; BLFLD is opened but never referenced.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Master (write target) | SGMEXML1 | SCSRC | Exam number / short name | Central -- READ, WRITE (add), UPDATE (edit) via extended record format |
| Exam Extension | SGMEXE | SCSRC | Exam number | Status, GST flag, exam-period reference flag -- READ, WRITE, UPDATE |
| Examination Master (number source) | SGMEXM | SCSRC | Exam number | Read-only; SETGT *HIVAL + READP for next-number allocation |
| Base Master | SGMBSE | -- (staged in _SUBPROGRAMS) | 4-part base key | Base name resolution + save validity |
| Exam Board Table | SGMEXB | SCSRC | Board code | Board description resolution + save validity |
| GL Interface Register | SCHGLR | SCSRC | GL number | GL description + Wave/batch check (must be 2) |
| Staff/User File | SCHUSR | -- (staged in _SUBPROGRAMS) | User id | Audit-trail name display |
| System Control | MENUCTL | CTLSRC | (chain on key) | Screen header and footer text |
| (unnamed reference) | BLFLD | -- | -- | Opened in F-specs but never referenced (residue) |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Exam Masters and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamName
        string ExamCode
        numeric BaseNumber FK
        string BoardCode FK
        numeric GlInterfaceNumber FK
        numeric CreateUserId
        numeric CreateDate
        numeric CreateTime
        numeric UpdateUserId
        numeric UpdateDate
        numeric UpdateTime
    }
    EXAM_EXTENSION {
        numeric ExamNumber PK
        string Status
        string GstFlag
        string PeriodRefFlag
    }
    BASE_MASTER {
        numeric BaseNumber PK
        numeric SubBase
        string Category
        string SubCategory
        string BaseName
    }
    EXAM_BOARD {
        string BoardCode PK
        string BoardDescription
    }
    GL_INTERFACE {
        numeric GlNumber PK
        string GlDescription
        numeric WaveNumber
    }
    STAFF_USER {
        string UserId PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_MASTER ||--|| EXAM_EXTENSION : "extension record"
    BASE_MASTER ||--o{ EXAM_MASTER : "base name"
    EXAM_BOARD ||--o{ EXAM_MASTER : "board name"
    GL_INTERFACE ||--o{ EXAM_MASTER : "GL name and wave"
    STAFF_USER ||--o{ EXAM_MASTER : "audit names"
    SYSTEM_CONTROL ||--o{ EXAM_MASTER : "screen header for"
```

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Examination Master (SGMEXML1 / SGMEXM)

**Purpose:** One record per exam. SGMEXML1 is opened UPDATE-enabled (extended record
format) and is the write/update target; SGMEXM is opened read-only and supplies the
highest-number allocation source (SETGT *HIVAL + READP, +1; 1 when empty).

> **Gap:** the SGMEXML1/SGMEXM file sources are not staged. The fields below are those
> provable from SXM504.RPG usage and the display file only. Full record layout: Unable
> to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM | Numeric 4 | PK (inferred) | Auto-assigned on add (highest + 1); display-resolved on header |
| Exam Name | SXMNAM | Character 40 | -- | Full exam name |
| Exam Code (short name) | SXMSNM | Character 8 | Alt key (inferred) | The on-screen key (SHRTNM chain); add-mode editable |
| Base Number | SGBNUM | Numeric 4 | FK (inferred) | -> Base Master; validated at save when non-zero (with sub-base/category/sub-category) |
| Exam Board Code | SXMBRD | Character 4 | FK (inferred) | -> Exam Board; validated at save when non-blank |
| GL Interface Number | SGLNUM | Numeric 6 | FK (inferred) | -> GL Interface Register; must exist and Wave = 2 at save |
| Create User Id | SXMCID | Numeric 5 | -- | = incoming user-number parameter (0 from menu) |
| Create Date / Time | SXMCDT / SXMCTI | Numeric 8 / 6 | -- | YMD; HHMMSS. NOTE: detail screen's "Creation By" ID display is loaded from SXMCTI (source bug) |
| Update User Id | SXMUID | Numeric 5 | -- | = incoming user-number parameter (0 from menu) |
| Update Date / Time | SXMUDT / SXMUTI | Numeric 8 / 6 | -- | YMD; HHMMSS |

---

### 3.2 Exam Extension (SGMEXE)

**Purpose:** One extension record per exam, opened UPDATE-enabled. Added 2012 (GST
flag) and 2016 (exam-period reference flag).

> **Gap:** the SGMEXE file source is not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXANUM | Numeric 4 | PK (inferred) | = master exam number |
| Status | SXASTS | Character 1 | -- | 'A' written on add |
| GST Flag | SXAGST | Character 1 | -- | 'Y' = with GST, 'N' = without GST (05/12/2012 addition) |
| Exam-Period Reference Flag | SXAPRF | Character 1 | -- | 'Y' written on add (16-Mar-2016 addition: enforce user input exam period when exam fee default is 'Y') |

---

### 3.3 Base Master (SGMBSE)

**Purpose:** Course-structure base register keyed on a four-part base key; supplies the
base name (SGBBSD). Read-only (chained at load and at save). Source:
`01_SOURCE_FILE\_SUBPROGRAMS\SGMBSE.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Base Number | (key part 1) | Numeric 4 | PK part | With sub-base, category, sub-category forms the 4-part key |
| Sub-Base | (key part 2) | -- | PK part | Returned by base search SGM510 |
| Category | (key part 3) | -- | PK part | Returned by base search SGM510 |
| Sub-Category | (key part 4) | -- | PK part | Returned by base search SGM510 |
| Base Name | SGBBSD | Character 40 | -- | Name display; blank when the record is missing |

---

### 3.4 Exam Board Table (SGMEXB)

**Purpose:** Examination board register (maintained by sibling module SXM500); supplies
the board description (SXMDSC). Read-only. Definition not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Board Code | (chain key) | Character 4 | PK (inferred) | = SXMBRD on the master record |
| Board Description | SXMDSC | Character 40 | -- | Name display; blank on miss |

---

### 3.5 GL Interface Register (SCHGLR)

**Purpose:** GL interface register; supplies the description (SGLDSC) and the
Wave/batch number (SGLBCH -- must be 2). Read-only. Definition not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| GL Number | (chain key) | Numeric 6 | PK (inferred) | = SGLNUM on the master record |
| GL Description | SGLDSC | Character 40 | -- | Name display; blank on miss |
| Wave/Batch Number | SGLBCH | Numeric 2 | -- | Must equal 2 at save (ERR 14) |

---

### 3.6 Staff/User File (SCHUSR)

**Purpose:** Resolves user ids to names for the audit-trail display. Read-only
(chained twice: creator, updater). Source:
`01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Id | (chain key) | Numeric 5 | PK (inferred) | = SXMCID / SXMUID |
| User Name | SCHNAM | Character 40 | -- | Creator/updater name display; blank when missing |

---

### 3.7 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Read-only
(chained). Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer row |

---

### 3.8 BLFLD (unused)

**Purpose:** Opened in the F-specs of SXM504 but never referenced anywhere in the
staged code. Unable to determine from source code what it was intended for. Residue of
a removed feature (cf. the removed delete function).

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Master | Exam Extension | SGMEXML1 -> SGMEXE | One-to-one (by exam number) | Confirmed | Add writes both records; edit updates the extension's GST flag when the extension exists; load reads GST flag from the extension (blank when absent). |
| R-002 | Examination Master | Base Master | SGMEXML1 -> SGMBSE | Many-to-one, read-only | Confirmed | Base name resolved on load; save-time validity on the 4-part key (ERR 08). |
| R-003 | Examination Master | Exam Board Table | SGMEXML1 -> SGMEXB | Many-to-one, read-only | Confirmed | Board description resolved on load; save-time validity (ERR 09). |
| R-004 | Examination Master | GL Interface Register | SGMEXML1 -> SCHGLR | Many-to-one, read-only | Confirmed | GL description resolved on load; save-time validity + Wave = 2 check (ERR 10/14). |
| R-005 | Examination Master | Staff/User File | SGMEXML1 -> SCHUSR | Many-to-one (x2), read-only, best effort | Confirmed | Creator/updater ids resolve display names; blanks on miss. (Stored audit ids are always 0 from the menu path.) |
| R-006 | Examination Master | System Control | SGMEXML1 -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read once at startup. |
| R-007 | Examination Master | Examination Master (read copy) | SGMEXML1 <- SGMEXM | Self (number allocation) | Confirmed | Highest-number allocation reads SGMEXM positioned at its high value. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Update-enabled files | SGMEXML1 (extended record format for writes) and SGMEXE: WRITE (add) and UPDATE (edit). No DELETE (removed 30/07/2012). |
| Number allocation | Add mode: SETGT SGMEXM at *HIVAL, READP, add 1 to the found number; file empty -> number 1. |
| Chain indicator convention | OPM RPG III convention used throughout: the CHAIN result indicator turns ON when the record is NOT found (N branches are the FOUND branches). |
| Add-mode indicator | Indicator 33 = add mode: set on Cmd09, makes the code field editable; cleared after a successful write. |
| Wrap-around browse | Roll-Up (88) reads forward with wrap to first at end-of-file; Roll-Down (89) reads backward with wrap to last before start-of-file. |
| Four-part base key | Base validity uses base number + sub-base + category + sub-category; the SGM510 popup returns all four parts. |
| Wave 2 constraint | The GL interface number must reference a SCHGLR record whose Wave/batch = 2 -- a hard business rule (ERR 14). |
| GST flag placement | The GST flag lives on the extension record (SXAGST), not the master; add writes it, edit updates it when the extension exists. |
| Creator-ID display bug | The detail screen's creation-by ID field is loaded from SXMCTI (creation TIME) instead of SXMCID -- documented source bug. |
| DEV500 retry loop | Search-hit-not-found runs the DEV500 prompt: cancel key -> header, any other key -> retry the lookup (loop). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SGMEXML1, SGMEXE, SGMEXM, SGMEXB, SCHGLR are absent from staging. Full layouts, keys, and record lengths cannot be confirmed. | Migration risk -- recover or rebuild from the live system |
| Extended record format | Writes go through an extended record format declared in the F-specs; the exact extension mechanics need the file source to confirm. | Migration risk |
| Popup/print programs not staged | SXM505 (exam search), SXM506 (print), SGM510 (base search), SXM501 (board search), SCH503 (GL search) are called but absent from staging. | Interfaces documented from call parameters only |
| Audit user id always 0 | The controller passes user number 0; stored audit ids cannot identify real users. | Audit/migration data-quality issue |
| Creator-ID display bug | Display loads creation-TIME into the creator-ID field. | Cosmetic data bug to fix during migration |
| Not-found save outside add mode | The write branch can execute without the add flag set (number assignment only happens in add mode). | Guard or remove during migration |
| Unused BLFLD file | Opened, never referenced. | Clean up during migration |
| No database-level referential integrity | R-001..R-005 are application-enforced. | Data integrity risk |
| Shared utilities | DATE10, DAT507, DEV500, SBMPGM are external shared programs. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Exam Masters and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM504 (module S455) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM504 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: SGMBSE.pf, SCHUSR.pf, MENUCTL.pf; SGMEXML1/SGMEXE/SGMEXM/SGMEXB/SCHGLR layouts partially inferred from SXM504.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*