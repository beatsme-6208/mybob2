# Exam Subjects Master Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Exam Subjects Master Maintenance (SXM529CL / SXM529)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMMSJ, SXMESJ, SCHUSR, MENUCTL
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

Four database files are accessed by the SXM529 module. The central entity is the
**Examination Subject Record** (SXMMSJ -- the maintained rows, keyed by subject code).
The **Application Subject Detail** (SXMESJ) supplies the in-use check that gates the
delete function; **School User** (SCHUSR) supplies audit names; **System Control**
(MENUCTL) supplies screen text.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Subject Record | SXMMSJ | SCSRC | Subject code (8 chars) -- keyed, UF | Central -- chain / update / write / delete; roll paging |
| Application Subject Detail | SXMESJ | SCSRC | Subject code (scan field SXSSJC) | Read-only usage check (added under change marker 04057): in-use subjects cannot be deleted |
| School User | SCHUSR | SCSRC | User number (5-digit) -- keyed | Creation-by / update-by names for the audit display |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Subject Records, Usage Check, and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SUBJECT {
        string SubjectCode PK
        string SubjectDescription
        string RecordStatus
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    APPLICATION_SUBJECT_DETAIL {
        string SubjectCode
        string DetailAttributes
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    APPLICATION_SUBJECT_DETAIL ||--o{ EXAM_SUBJECT : "usage check gates delete for"
    SCHOOL_USER ||--o{ EXAM_SUBJECT : "audit stamp by"
    SYSTEM_CONTROL ||--o{ EXAM_SUBJECT : "screen header for"
```

> **Rendering note:** all three relationships are application-level lookups, not stored
> constraints. APPLICATION_SUBJECT_DETAIL attributes beyond the subject-code scan field
> are Unable to determine from source code (the file is not staged).

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Examination Subject Record (SXMMSJ)

**Purpose:** The central data store: examination subject records. Opened UF (update,
write, delete) and keyed by subject code. Fields provable from SXM529.RPG usage only.

> **Gap:** the SXMMSJ file source is not staged. Full record layout and key definition:
> Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Subject Code | SXMSBJ | Character 8 | PK (inferred) | Chain key; the screen's Subject Code |
| Subject Description | SXMSDS | Character 40 (inferred) | -- | 40-char screen field |
| Record Status | SXMSST | Character 1 (inferred) | -- | 'A' = Active, 'I' = Inactive |
| Creation Date | SXMCDT | Numeric 8,0 (inferred) | -- | YMD; set on write |
| Creation Time | SXMCTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on write |
| Creation By | SXMCID | Numeric 5,0 (inferred) | -- | Internal user number; set on write |
| Update Date | SXMUDT | Numeric 8,0 (inferred) | -- | YMD; set on update and write |
| Update Time | SXMUTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on update and write |
| Update By | SXMUID | Numeric 5,0 (inferred) | -- | Internal user number; set on update and write |

---

### 3.2 Application Subject Detail (SXMESJ)

**Purpose:** Read-only usage-check file (F-spec added under change marker 04057). The
record-load subroutine scans it from the beginning (SETLL *LOVAL + READ loop) for a
record whose subject code (SXSSJC) equals the current subject code; a match sets the
in-use indicator (61), which hides the Delete key/label and blocks the delete block.

> **Gap:** the SXMESJ file source is not staged, and the module that owns/maintains it
> is not identifiable from staged source. Full record layout: Unable to determine from
> source code. Only the scan field is provable.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Subject Code (scan field) | SXSSJC | Character 8 (inferred) | -- | Compared against the current subject code |
| Other attributes | (unknown) | -- | -- | Unable to determine from source code |

---

### 3.3 School User (SCHUSR)

**Purpose:** Supplies user names for the creation-by / update-by audit display.
Read-only; chained by user number.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chained on the record's creation-by / update-by value |
| User Name | SCHNAM | Character 30 | -- | Displayed as Created-by / Updated-by name |

---

### 3.4 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on both
screens. Accessed as a single control record (chain on key 1). Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Application Subject Detail | Examination Subject Record | SXMESJ -> SXMMSJ | Application-level check | Confirmed | When a subject record is loaded, SXMESJ is scanned for the same subject code; a match marks the subject in use and suppresses delete. No stored relationship. |
| R-002 | School User | Examination Subject Record | SCHUSR -> SXMMSJ | Application-level lookup | Confirmed | Creation-by / update-by user numbers are resolved to names for display; the numbers themselves are stamped from the calling user. |
| R-003 | Examination Subject Record | System Control | SXMMSJ -> MENUCTL | n/a (screen header) | Confirmed | The screens display the centred system name and footer from System Control. Read at program startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Subject code key | Records are keyed by the 8-char subject code (SXMSBJ); no auto-assignment -- the code is keyed by the user (add mode). |
| Status domain | Record status restricted to 'A' (Active) / 'I' (Inactive); blank or other -> ERR,2. |
| Add vs update | On save: record exists -> UPDAT (update stamp only); not exists -> WRIT (creation + update stamps); add mode guards the duplicate check (ERR,7). |
| Audit model | Dates are YMD numerics converted from the screen date (DMY from DAT508) via DAT507; times from TIME; user ids from the controller parameter. |
| Field protection by mode | Indicator 14 (add mode) makes the subject code input-capable; DSPATR(PR) otherwise. Indicator 33 is set/cleared but not referenced by the display file. |
| Usage-gated delete | Indicator 61 (subject in use per SXMESJ scan) hides the CF24 key and Delete label and conditions the delete block. |
| Roll navigation | Roll-Up/Down step one record via READ/SETLL+READ / READP+SETGT *HIVAL+READP against SXMMSJ. |
| Indicator reuse | Indicators 88/89 serve both as roll-key indicators (display file) and as CHAIN result indicators in the record-load subroutine. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Subject and detail file definitions not staged | SXMMSJ and SXMESJ sources are absent from staging. Full layouts and key definitions cannot be confirmed; SXMESJ's owning module is unknown. | Migration risk -- files must be recovered or rebuilt from the live system |
| Companion programs not staged | SXM588 (subject search) and SXM587 (listing print) are called but not staged. | Dependency risk |
| No database-level referential integrity | R-001 is application-enforced. The usage check reads SXMESJ at load time only; a concurrent use after load would not be caught. | Data integrity risk |
| Delete without confirmation | Cmd24 deletes immediately when offered; no prompt in source. | Operational risk |
| Shared utilities | DAT508, DAT507, SBMPGM, DEV500 are external shared programs required for screen date, date conversion, print submission, and prompting. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Subject Records, Usage Check, and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM529 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM529 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: SCHUSR.pf, MENUCTL.pf*
*SXMMSJ / SXMESJ layouts partially inferred from SXM529.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*