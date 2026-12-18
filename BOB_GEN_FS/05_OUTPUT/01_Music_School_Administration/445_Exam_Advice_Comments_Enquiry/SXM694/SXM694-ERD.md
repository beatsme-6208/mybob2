# Exam Advice Comments Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Exam Advice Comments Enquiry (SXM694CL / SXM694)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SXMCMM, SGMEXM, SGMEXML1, SCHUSR, MENUCTL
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

Five database files are accessed by the SXM694 module. The central entity is the
**Exam Advice Comment master** (SXMCMM -- the listed rows, read from the start comment
number forward). The **Examination Master** (SGMEXM physical / SGMEXML1 logical)
resolves exam numbers and codes to names. The **School User Master** (SCHUSR) resolves
audit-trail user numbers to names. System Control (MENUCTL) provides screen text.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Advice Comment | SXMCMM | SCSRC | Exam number + comment number + group 1 + group 2 (key field names not staged; the four-field detail chain and the 100222 modification note "Add Group1 & Group2 as part of key" prove the four-field key) | Central -- one subfile row per comment record |
| Examination Master (logical) | SGMEXML1 | SCSRC | Exam code (8 chars) -- keyed logical over SGMEXM (record format RSGMEXM renamed KRENAMEGMEXML1) | Validates the entered exam code; resolves the exam name; supplies the exam number for the comment read |
| Examination Master | SGMEXM | SCSRC | Exam number (numeric) | Chains by exam number at startup (caller pre-fill) and in the detail popup (name resolution) |
| School User Master | SCHUSR | SCSRC | User number (SCHNUM, 5,0) | Resolves created-by / updated-by user numbers to names in the detail popup (best effort) |
| System Control | MENUCTL | CTLSRC | (chain key 1 -- codebase-wide pattern) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Advice Comments, Exam Master, Users, and System Control

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_ADVICE_COMMENT {
        numeric ExamNumberKey
        numeric CommentNumberKey
        string Group1Key
        string Group2Key
        string CommentDescription
        string CommentStatus
        date CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        date UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamCode
        string ExamName
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_ADVICE_COMMENT }o--|| EXAM_MASTER : "belongs to exam"
    EXAM_ADVICE_COMMENT }o--o| SCHOOL_USER : "created by"
    EXAM_ADVICE_COMMENT }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAM_ADVICE_COMMENT : "screen header for"
```

> **Rendering note:** EXAM_ADVICE_COMMENT reaches SCHOOL_USER twice (created-by and
> updated-by user numbers). The comment key field names are not staged; the key shown is
> the program-side evidence: the two-field listing key list (exam number + comment
> number) and the four-field detail chain key (exam number + comment number + group 1 +
> group 2). The comment entity's audit fields (created/updated date, time, by) are the
> fields the detail popup displays.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Exam Advice Comment (SXMCMM)

**Purpose:** The central data store: advice comments attached to an exam, keyed by exam
number + comment number + group 1 + group 2. Read-only in this module: positioned at
(exam number, start comment number) and read forward for the listing; chained by the
full four-field key for the detail popup.

> **Gap:** the SXMCMM file source is not staged. The fields below are those provable
> from SXM694.RPG usage only; the physical key field names and the meanings of the
> group codes and status values are Unable to determine from source code. Full record
> layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number (key) | (program field SXCEX#) | Numeric 6,0 | Key part 1 (inferred) | Returned to the caller on selection; chains SGMEXM for the exam name |
| Comment Number (key) | (program field SXCMM#) | Numeric 6,0 | Key part 2 (inferred) | The listing's comment number column; the "start at" positioning point |
| Group 1 (key) | SXCGP1 | Character 6 | Key part 3 (inferred) | Listing column; translated via TBLF04 table 'SXCGP1' |
| Group 2 (key) | SXCGP2 | Character 6 | Key part 4 (inferred) | Listing column; translated via TBLF04 table 'SXCGP2' |
| Comment Description | SXCDSC | Character (inferred 180) | -- | 53 chars in the listing row; full 180 chars in the detail popup |
| Comment Status | SXCSTS | Character 1 | -- | 'A'/'I' per the screen help (Active/Inactive); meaning beyond that: Unable to determine from source code; translated via TBLF04 table 'SZSTSF' |
| Created Date | SXCCDT | Numeric 8,0 (YMD) | -- | Converted YMD -> DMY for display (DAT507) |
| Created Time | SXCCTI (as staged) | Numeric 6,0 | -- | Displayed HH:MM:SS |
| Created By | SXCCID | Numeric 5,0 | -- | User number; resolved through the School User Master |
| Updated Date | SXCUDT | Numeric 8,0 (YMD) | -- | Converted YMD -> DMY for display (DAT507) |
| Updated Time | SXCUTI (as staged) | Numeric 6,0 | -- | Displayed HH:MM:SS |
| Updated By | SXCUID | Numeric 5,0 | -- | User number; resolved through the School User Master |

---

### 3.2 Examination Master (SGMEXML1 logical over SGMEXM)

**Purpose:** Register of examinations. Read-only. SGMEXML1 (keyed by exam code, record
format RSGMEXM renamed KRENAMEGMEXML1) validates the entered exam code and supplies the
exam name; SGMEXM (keyed by exam number) is chained when the caller passes a non-zero
exam number and in the detail popup.

> **Gap:** neither file source is staged. Fields below are provable from SXM694.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | (staged as SXMNUM in the NEWOPT move; SXCEX#-equivalent) | Numeric 6,0 | PK of SGMEXM (inferred) | Feeds the comment master positioning key |
| Exam Code | SXMSNM | Character 8 | PK of SGMEXML1 (inferred) | The search field; validated on every Enter |
| Exam Name | SXMNAM | Character (inferred 40) | -- | Displayed beside the search field and in the detail popup |

---

### 3.3 School User Master (SCHUSR)

**Purpose:** Register of system users. Read-only. Chained by user number (5,0) to
resolve the created-by / updated-by names in the detail popup (best effort -- a missing
user leaves the name blank).
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy; record format RSCHUSR,
key SCHNUM).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK; chain key (from SXCCID / SXCUID) |
| User Name | SCHNAM | Character 30 | Displayed as Created By / Updated By name |

---

### 3.4 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the
listing screen. Opened, chained once (key 1 -- the codebase-wide pattern), and closed
at startup. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 18, REFFLD) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN3 row 23 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Advice Comment | Examination Master | SXMCMM -> SGMEXM | Many-to-one (by exam number) | Confirmed | Each comment belongs to one exam. The exam master drives the search: the entered exam code resolves (SGMEXML1 chain) to an exam number, which positions the comment read. |
| R-002 | Exam Advice Comment | School User Master | SXMCMM -> SCHUSR | Many-to-one, read-only, best effort (x2) | Confirmed | The created-by and updated-by user numbers (SXCCID / SXCUID) chain SCHUSR for the user names; a missing reference leaves the name blank -- no error. |
| R-003 | Exam Advice Comment | System Control | SXMCMM -> MENUCTL | n/a (screen header) | Confirmed | The screen displays the centred system name and footer from System Control. Read once at program startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Four-field comment key | The detail chain (KCMM1) uses exam number + comment number + group 1 + group 2; the 100222 modification note states "Add Group1 & Group2 as part of key". The listing key list (KCMM) uses only the first two fields. |
| Position-and-read-forward | SETLL at (exam number, start comment number), then READE forward with a program-side status filter (blank filter = all; else record status must equal the filter). |
| No page cap | LDSFLE has no page-size loop; it reads to end of file in one pass. The subfile holds 13 rows (SFLSIZ 13) and displays 12 per page (SFLPAG 12). |
| Two row actions | 'X' = select (returns exam number, comment number, group 1, group 2 and ends); 'I' = enquiry (clears the mark, opens the SCRN4 detail popup). |
| Best-effort lookups | The SGMEXM, SCHUSR, and TBLF04 lookups all degrade silently (blank fields) when the reference is missing. |
| Date utilities | DAT508 supplies the screen date with century; DAT507 converts comment dates YMD -> DMY in the detail popup. (No DATE10 in this module.) |
| Indicator 23 | Set when the caller passes a non-zero exam number -- a cursor-positioning aid at the comment number field (added 2022-03-21). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Comment master definition not staged | SXMCMM source is absent from staging. Key field names, record length, and the meanings of group codes and status values cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| Exam master definitions not staged | SGMEXM/SGMEXML1 sources are absent; layouts are inferred from usage only. | Migration risk |
| Translation tables not staged | TBLF04 table contents (SXCGP1, SXCGP2, SZSTSF) are not in staging. | Group/status descriptions unprovable |
| Controller parameter mismatch | SXM694CL passes 2 of the 4 declared parameters (groups added 100222; CLP not updated). Output-only, so the menu path is unaffected. | Interface contract must be carried over exactly for selection callers |
| No authentication | The module performs no user check; migration must preserve or replace the menu-level protection. | Security review needed |
| No database-level referential integrity | R-001/R-002 are application-enforced. | Data integrity risk |
| Shared utilities | DAT508, DAT507 (CTLSRC utilities) and TBLF04 (MMSRC) are external programs required at runtime. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Advice Comments, Exam Master, School Users, System Control (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM694 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM694 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged source: SCHUSR.pf, MENUCTL.pf*
*SXMCMM / SGMEXM / SGMEXML1 layouts partially inferred from SXM694.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*