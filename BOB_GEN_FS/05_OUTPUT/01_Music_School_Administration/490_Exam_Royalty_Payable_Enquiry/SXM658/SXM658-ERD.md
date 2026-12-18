# Exam Royalty Payable Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Exam Royalty Payable Enquiry (SXM658CL / SXM658)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMRYT, SGMGRDL1, SGMGRD, SCHUSR, MENUCTL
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

Five database files are accessed by the SXM658 module. The central entity is the
**Exam Royalty** record set (SXMRYT), keyed by grade number + effective date and read
per grade; the listing is driven by the **Exam Grade Master Listing** file (SGMGRDL1)
read in sequence. The remaining files are read-only references.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Royalty | SXMRYT | SCSRC | Grade number + effective start date | Central -- one row per surviving royalty record; re-chained for the detail popup |
| Exam Grade Master Listing | SGMGRDL1 | SCSRC | Grade number (keyed; renamed record format) | Listing driver -- SETLL at the entered grade code, then sequential reads |
| Exam Grade Master | SGMGRD | SCSRC | Grade number | Detail-popup grade description |
| Staff/User File | SCHUSR | -- (staged in _SUBPROGRAMS) | User id | Create/update audit-trail names |
| System Control | MENUCTL | CTLSRC | (chain on key) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Royalty Records, Grade Listing, and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_ROYALTY {
        numeric GradeNumber PK
        numeric EffectiveStartDate PK
        numeric EffectiveEndDate
        numeric RoyaltyRate
        string SyllabusChar
        string ChargeType
        string CurrencyCode
        numeric GradeLevel
        numeric CreateUserId
        numeric UpdateUserId
    }
    EXAM_GRADE_MASTER_LIST {
        numeric GradeNumber PK
        string GradeDescription
        string GradeShortName
    }
    EXAM_GRADE_MASTER {
        numeric GradeNumber PK
        string GradeDescription
    }
    STAFF_USER {
        string UserId PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_GRADE_MASTER_LIST ||--o{ EXAM_ROYALTY : "carries rates"
    EXAM_GRADE_MASTER }o--o| EXAM_ROYALTY : "description source"
    STAFF_USER ||--o{ EXAM_ROYALTY : "audit trail names"
    SYSTEM_CONTROL ||--o{ EXAM_ROYALTY : "screen header for"
```

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Exam Royalty (SXMRYT)

**Purpose:** One record per royalty rate entry for an exam grade. Read-only; read
sequentially per grade (SETLL by grade number + READE) for listing, and chained by
grade number + effective date for the detail popup.

> **Gap:** the SXMRYT file source is not staged. The fields below are those provable
> from SXM658.RPG usage and the display file only. Full record layout: Unable to
> determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXYGRN | Numeric 6 | PK part (chain key; SETLL/READE key) | Returned to the caller on 'X' selection |
| Effective Start Date | SXYEDT | Numeric 8 | PK part (chain key) | YMD; shown as DMY via DAT507 |
| Effective End Date | SXYNDT | Numeric 8 | -- | Zero = open-ended (treated as 99999999 for filtering) |
| Royalty Rate / Amount | SXYAMT | Numeric 6, 2 decimals | -- | Rate column; edit code 3 (commas) |
| Syllabus Character | SXYSYL | Character 1 | -- | Syllabus column / popup |
| Charge Type | SXYTYP | Character 1 | -- | Type column; description via TBLF04 in popup |
| Currency Code | SXYCUR | Character 3 | -- | Currency column / popup |
| Grade Level | SXYLVL | Numeric 2 | -- | Popup "Grade Level" |
| Create User Id | SXYCID | Numeric 5 | -- | Popup audit; name via SCHUSR |
| Create Date / Time | SXYCDT / SXYCTI | Numeric 8 / 6 | -- | DMY conversion via DAT507 |
| Update User Id | SXYUID | Numeric 5 | -- | Popup audit; name via SCHUSR |
| Update Date / Time | SXYUDT / SXYUTI | Numeric 8 / 6 | -- | DMY conversion via DAT507 |

---

### 3.2 Exam Grade Master Listing (SGMGRDL1)

**Purpose:** Exam grade master used as the sequential listing driver. Opened with a
renamed record format; chained by grade code for the starting point and read forward
from there. Supplies the grade number and description shown on each row.

> **Gap:** the SGMGRDL1 file source is not staged. Fields below are provable from usage.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXMGNU | Numeric 6 | PK (inferred) | SETLL/READ key; displayed as the Grade column |
| Grade Description | SXMGDS | Character 25 | -- | Description column (25 chars) |
| Grade Short Name | SXMGNM | Character 8 | -- | Short name shown red in the row / popup |

---

### 3.3 Exam Grade Master (SGMGRD)

**Purpose:** Grade master keyed by grade number; used in the detail popup to resolve
the grade description (blank when the grade record is missing).

> **Gap:** the SGMGRD file source is not staged. Fields below are provable from usage.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXYGRN (chain key from royalty record) | Numeric 6 | PK (inferred) | Chain key |
| Grade Description | SXMGDS | Character 25 | -- | Popup "Exam Grade Code" area description |
| Grade Short Name | SXMGNM | Character 8 | -- | Popup short name |

---

### 3.4 Staff/User File (SCHUSR)

**Purpose:** Resolves user ids to names for the create/update audit trail on the detail
popup. Read-only (chained by user id, twice). Source:
`01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Id | (chain key) | Numeric 5 | PK (inferred) | = SXYCID / SXYUID from the royalty record |
| User Name | SCHNAM | Character 25 | -- | Popup create/update names; blank when the id is missing |

---

### 3.5 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the
screens. Read-only (chained). Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged
copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN3 row 23 / SCRN4 row 21 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Grade Master Listing | Exam Royalty | SGMGRDL1 -> SXMRYT | One-to-many, read-only | Confirmed | For each grade read in sequence, its royalty records are read forward (SETLL/READE by grade number); one subfile row per surviving record. |
| R-002 | Exam Royalty | Exam Grade Master | SXMRYT -> SGMGRD | Many-to-one, read-only, best effort | Confirmed | Detail popup resolves the grade description from the record's grade number; missing grade record leaves blanks. |
| R-003 | Exam Royalty | Staff/User File | SXMRYT -> SCHUSR | Many-to-one, read-only, best effort | Confirmed | Creator id and updater id resolve names (twice per popup); missing ids leave blanks. |
| R-004 | Exam Royalty | System Control | SXMRYT -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read once at startup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Composite key | Exam Royalty is keyed grade number + effective start date; the detail popup re-chains on exactly this pair (ROYKEY). |
| Open-ended validity | End date zero means "still open"; the loader substitutes 99999999 for filtering, so open records never expire under the Active filter. |
| Listing driver | The grade master listing file drives the load: SETLL at the entered grade code, sequential reads forward; the royalty file is nested inside. |
| Status filter at record level | The A/I/blank filter compares each record's date range against the session's system date (resolved once at startup). |
| Mode-gated selection | 'X' return works only in method mode (flag 'M', indicator 11); menu mode silently clears marks. |
| Dual-purpose parameters | QXMGNU / QXYEDT are output-only in menu mode and become the return values in method mode. |
| Read-only | No file is opened for update; the module writes nothing. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SXMRYT / SGMGRDL1 / SGMGRD file definitions not staged | The central entity and both grade files are absent from staging. Full layout, key definition, and record length cannot be confirmed. | Migration risk -- files must be recovered or rebuilt from the live system |
| Active filter one-sided | The not-yet-started check (YXYEDT after today) is commented out (marker 22036); 'A' hides only expired records. | Business rule must be confirmed before migration |
| Charge-type lookup literal | DSPDTL moves the quoted literal 'SXYTYP' into the TBLF04 table-name parameter instead of the field value; the description may never resolve. | Verify against live system before migration |
| Detail-screen grade code never set | YXYGRD has no move in the staged source; the popup field always shows zero. | UI defect candidate; verify against production |
| Subfile capacity | Loader writes without a page cap; subfile holds 14 rows (13 displayed). Overflow behaviour not coded; no roll key declared despite "Roll Keys to Page" text. | Migration risk for high-volume grades |
| Method-mode callers unknown | Which programs invoke SXM658 with flag 'M' cannot be proven from staged source. | Interface contract must be located before migration |
| No database-level referential integrity | R-001 to R-003 are application-enforced. | Data integrity risk |
| Shared date utilities | DAT508 and DAT507 are external shared programs required for date retrieval and conversion. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Royalty records, Grade listing, and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM658 (module S490) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |
| 2.1 | December 2026 | copy+adapt of S453 set (S-No 453 -> 490) |

---

*End of SXM658 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: SCHUSR.pf, MENUCTL.pf; SXMRYT/SGMGRDL1/SGMGRD layouts partially inferred from SXM658.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*
*Provenance: copy+adapt of the S453 document set (S-No 453 -> 490) per rule 10.1, December 2026*
