# Exam Candidate Master Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Exam Candidate Master Maintenance (SXM522CL / SXM522)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMCAN, TBLFLD, SCHUALL1, MENUCTL, SCHUAL (commented out)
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

Four active database files are accessed by the SXM522 module. The central entity is the
**Exam Candidate** record (SXMCAN); this program only reads it (existence check and
roll-key browsing) -- all writes happen in the detail program SXM521, which is not
staged. The other files support type-description lookup, the add-authority gate, and
screen headers.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Candidate | SXMCAN | Unable to determine from source code (not staged) | Candidate Reference# (inferred from chained usage) | Central entity; read for existence check and roll-key browsing; maintained by SXM521 (not staged) |
| Field Description | TBLFLD | Not staged | Table Name + Value (inferred) | Resolves the candidate type description under table 'STTYPE'; validates type values via TBLF03/TBLF04 |
| School Access List | SCHUALL1 | Not staged | User Number (+ store number in record) | Scanned at startup for a store-150 record to enable the Add capability |
| System Control | MENUCTL | CTLSRC (staged in _SUBPROGRAMS) | Key 1 | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms.

---

### Figure 4 -- Core Structure: Candidate Records, Lookup Tables, and Access List

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_CANDIDATE {
        numeric CandidateReference PK
        string FirstName
        string LastName
        string OtherName
    }
    FIELD_DESCRIPTION {
        string TableName PK
        string TableValue PK
        string TableDescription
        string ValidFlag
    }
    SCHOOL_ACCESS_LIST {
        numeric UserNumber PK
        numeric StoreNumber PK
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_CANDIDATE }o--|| FIELD_DESCRIPTION : "typed per STTYPE table"
    SCHOOL_ACCESS_LIST ||--o{ EXAM_CANDIDATE : "store 150 enables add of"
    SYSTEM_CONTROL ||--o{ EXAM_CANDIDATE : "screen header for"
```

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources. Only fields actually used by SXM522 are listed.

---

### 3.1 Exam Candidate (SXMCAN)

**Purpose:** Register of non-student exam candidates. This program reads it only:
chained by Candidate Reference# for the existence check, and read sequentially for
roll-key browsing. All record maintenance happens in SXM521 (not staged).

> **Gap:** the SXMCAN physical file source is not staged. The fields below are those
> provable from SXM522.RPG usage only. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Candidate Reference# | SXNUMB | Numeric 8,0 (inferred) | PK (inferred) | The on-screen key; chained and set-positioned by it |
| First Name | SXCFNA | Character (inferred) | -- | Name part; concatenated by SST508 |
| Last Name | SXCLNA | Character (inferred) | -- | Name part; concatenated by SST508 |
| Other Name | SXCONA | Character (inferred) | -- | Name part; concatenated by SST508 |
| Candidate Type | Unable to determine from source code | Character (inferred) | -- | Used by SXM523 on the application side (SXNTYP there); not read by SXM522 |

---

### 3.2 Field Description (TBLFLD)

**Purpose:** Generic lookup of table descriptions by table name + value. Read-only.
Used with table name 'STTYPE' to resolve the candidate type description, and with the
TBLF03/TBLF04 utilities for the '?' value prompt and validation.

> **Gap:** the TBLFLD file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name | TBLNAM | Character 6 | Key part 1 (inferred) | 'STTYPE' for candidate types |
| Table Value | TBLVAL | Character 6 | Key part 2 (inferred) | The type code |
| Table Description | TBLDSC | Character 35 | -- | Shown beside the type field |
| Valid Flag | TBLYN | Character 1 | -- | 'Y' = valid value (used by TBLF04) |

---

### 3.3 School Access List (SCHUALL1)

**Purpose:** List of schools each user may access. Read-only; scanned at startup with
the signed-on user number. When any record shows store number 150, the Add capability is
enabled for the session.

> **Gap:** the SCHUALL1 file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | Unable to determine from source code | Numeric 5,0 (inferred) | Key part 1 (inferred) | Set-positioned and read with the signed-on user number |
| Store Number | STRNUM | Numeric 3,0 (inferred) | Key part 2 (inferred) | Compared against 150 for the add gate |

---

### 3.4 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header |
| Screen Title | CTLSCR | Character 78 | Screen footer line |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**. No database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Candidate | Field Description | SXMCAN -> TBLFLD | Many-to-one, read-only | Confirmed | The candidate type value is resolved to a description under table 'STTYPE'. |
| R-002 | School Access List | Exam Candidate | SCHUALL1 -> SXMCAN | One-to-many (authority source) | Confirmed | A user's store-150 access record enables adding candidate records; the link is behavioural, not a key. |
| R-003 | Exam Candidate | System Control | SXMCAN -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read at program startup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Router program | SXM522 performs no candidate writes; it validates keys and delegates maintenance to SXM521 (not staged). |
| Add gate | Store-150 access (scanned at startup) activates the Add Record key; the key is also indicator-gated in the DSPF. |
| Type fixed at '0' | The Candidate Type field is output-only; the program initialises it to '0' and the payer search keeps it '0'. |
| Name is derived | No stored full name; SST508 concatenates first/last/other parts for display. |
| Roll wrap-around | Roll up/down use SETLL+READ and SETGT+READP with *HIVAL/*ZERO sentinels. |
| Member search removed | The ECM611 global-member search path was commented out in 09/2009. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Detail program not staged | SXM521 (all candidate maintenance) and SXM524 (candidate search) have no staged source. | Migration risk -- the write-side rules are undocumented |
| Central file definition not staged | SXMCAN source is absent; full layout and key definition cannot be confirmed. | File must be recovered or rebuilt from the live system |
| Lookup and access files not staged | TBLFLD and SCHUALL1 definitions are absent; key layouts are inferred. | Lookup logic can be inferred but full layouts cannot |
| SCHUAL declared but commented out | The 03/2007 change replaced the SCHUAL reads with the SCHUALL1 scan. | Dead declaration; verify on the live system |
| No database-level referential integrity | R-001 and R-002 are application-enforced. | Data-integrity risk for direct database operations |
| Shared utility dependencies | SGM580, SST508, TBLF03, TBLF04, DATE10, DAT507, SXM521, SXM524 are external programs. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Candidate records, lookup tables, and access list (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SXM522 from staged source (Business View v2) |

---

*End of SXM522 ERD -- Business View v2.0*
*SXMCAN/TBLFLD/SCHUALL1 partially inferred from SXM522.RPG usage (file sources not staged); MENUCTL staged in _SUBPROGRAMS*
*Document standard: Business View v2 | December 2026*