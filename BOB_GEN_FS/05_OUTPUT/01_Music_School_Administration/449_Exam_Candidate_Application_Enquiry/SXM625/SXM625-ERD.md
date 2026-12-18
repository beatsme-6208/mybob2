# Exam Candidate Application Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Exam Candidate Application Enquiry (SXM625CL / SXM625)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SSTMST, SXMCAN, TBLFLD, MENUCTL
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

Four database files are accessed by the SXM625 module. The central entities are the two
candidate masters: the **Student Master** (SSTMST) and the **Non-Student / Candidate
Master** (SXMCAN). Which one applies depends on the Candidate Type. The other files are
read-only reference data (business table STTYPE, screen header).

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Student Master | SSTMST | Staged in _SUBPROGRAMS | Student Number | Candidate records for Type '1'; chain + roll browse; read-only |
| Non-Student / Candidate Master | SXMCAN | Staged in _SUBPROGRAMS | Candidate Number | Candidate records for other types; chain + roll browse; read-only |
| Business Table Field | TBLFLD | Staged in _SUBPROGRAMS | Table Name + Value | Table 'STTYPE': candidate type codes, descriptions, active flags |
| System Control | MENUCTL | CTLSRC (staged in _SUBPROGRAMS) | Key 1 | Screen header text |
| Examination Application Data | Unknown (via SXM624) | Not staged | Unknown | The actual application records queried after the handoff |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms.

---

### Figure 4 -- Core Structure: Candidate Masters and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STUDENT_MASTER {
        numeric StudentNumber PK
        string NamePart1
        string NamePart2
        string NamePart3
    }
    NON_STUDENT_CANDIDATE_MASTER {
        numeric CandidateNumber PK
        string NamePart1
        string NamePart2
        string NamePart3
    }
    CANDIDATE_TYPE_TABLE {
        string TableValue
        string TypeDescription
        string ActiveFlag
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_APPLICATION_DATA {
        string UnknownLayout "via SXM624, not staged"
    }
    STUDENT_MASTER ||--o{ EXAM_APPLICATION_DATA : "applications of student candidates"
    NON_STUDENT_CANDIDATE_MASTER ||--o{ EXAM_APPLICATION_DATA : "applications of non-student candidates"
    CANDIDATE_TYPE_TABLE ||--o{ STUDENT_MASTER : "type 1 describes"
    CANDIDATE_TYPE_TABLE ||--o{ NON_STUDENT_CANDIDATE_MASTER : "other types describe"
    SYSTEM_CONTROL ||--o{ STUDENT_MASTER : "screen header for"
```

> **Rendering note:** the lines to EXAM_APPLICATION_DATA are application-level links
> inferred from the handoff to SXM624 (which receives the Candidate Ref# and Type); the
> application data layout is Unable to determine from source code (SXM624 not staged).

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources. Only fields actually used by SXM625 are listed.

---

### 3.1 Student Master (SSTMST)

**Purpose:** Register of students. For Candidate Type '1' the Candidate Ref# is the
Student Number; the record must exist for validation to pass, and its three name parts
are assembled into the display name by SST508. Read-only in this module.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SSTMST.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | SSNUMB | Numeric | PK | The Candidate Ref# for Type '1'; roll-browse key |
| Name Part 1 (Surname) | SSFNAM | Character (inferred) | -- | SST508 input |
| Name Part 2 | SSLNAM | Character (inferred) | -- | SST508 input |
| Name Part 3 | SSONAM | Character (inferred) | -- | SST508 input |

(The staged SSTMST contains many further fields -- address, contacts, dates -- none of
which are used by SXM625.)

---

### 3.2 Non-Student / Candidate Master (SXMCAN)

**Purpose:** Register of non-student candidates / payees. For any other Candidate Type
the Candidate Ref# is the Candidate Number, resolved here. Its three name parts feed
SST508. Read-only in this module.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SXMCAN.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Candidate Number | SXNUMB | Numeric | PK | The Candidate Ref# for non-student types; roll-browse key |
| Name Part 1 | SXCFNA | Character (inferred) | -- | SST508 input |
| Name Part 2 | SXCLNA | Character (inferred) | -- | SST508 input |
| Name Part 3 | SXCONA | Character (inferred) | -- | SST508 input |

> **Note:** a source-header modification of 14 Feb 2011 records the SXMCAN address
> fields changing from 30 to 40 characters (standardised address input); the program
> was recompiled for that change.

---

### 3.3 Business Table Field (TBLFLD) -- Table STTYPE

**Purpose:** Generic business-table storage. Table 'STTYPE' holds the Candidate Type
codes and their descriptions (TDESC on screen) and the active flag (TBLYN) used by
TBLF04. Read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name | TBLNAM | Character 6 | Key 1 | 'STTYPE' |
| Table Value | TBLVAL | Character 6 | Key 2 | The candidate type code |
| Table Description | TBLDSC | Character 35 | -- | Shown as the type description |
| Active Flag | TBLYN | Character 1 | -- | 'Y' = valid type (TBLF04) |

---

### 3.4 System Control (MENUCTL)

**Purpose:** Provides the centred system name. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | SCRN1 header |
| Screen Title | CTLSCR | Character 78 | SCRN1 footer line |

---

### 3.5 Examination Application Data (via SXM624) -- NOT STAGED

**Purpose:** The examination application records that SXM624 queries after receiving
the Candidate Ref# and Type.

> **Gap:** SXM624 is not staged. Its files, keys, and screens: Unable to determine from
> source code.

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**. No database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Candidate lookup (screen) | Student Master | SCRN1 -> SSTMST | Many-to-one lookup | Confirmed | Type '1': the Candidate Ref# chains SSTMST and is browsed by the Roll keys. |
| R-002 | Candidate lookup (screen) | Non-Student / Candidate Master | SCRN1 -> SXMCAN | Many-to-one lookup | Confirmed | Other types: the Candidate Ref# chains SXMCAN and is browsed by the Roll keys. |
| R-003 | Candidate Type | Business Table Field | SCRN1 -> TBLFLD | Many-to-one lookup | Confirmed | The type code and its description come from table STTYPE; '?' prompts the table values. |
| R-004 | Candidate | Examination Application Data | (via SXM624) | Many-to-one (inferred) | Not determinable | SXM624 receives the Candidate Ref# and Type; the application data it reads is Unknown (program not staged). |
| R-005 | Candidate lookup (screen) | System Control | SCRN1 -> MENUCTL | n/a (screen header) | Confirmed | Header text read at program startup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Type-selective resolution | One Candidate Ref# field serves two masters: SSTMST for type '1', SXMCAN otherwise. The type is part of the identity. |
| Validation only on the Enter path | The Cmd02/Cmd03 search paths chain (student path) or take the returned name parts (payee path) and hand off without the Enter-path existence check; the student search path does not branch on a chain miss. |
| Roll browsing with wrap-around | Roll-down before the first record wraps to the highest key value (*HIVAL). |
| Name assembly is shared | SST508 assembles the display name from three name parts for both masters. |
| Handoff is minimal | SXM624 receives only the Candidate Ref# and Type; the extra parameters and the SXM582 follow-up call are commented out. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Handoff program not staged | SXM624 (and the payee search SXM524) are absent from staging. | The application enquiry and the payee search cannot be modelled from staging alone. |
| Candidate master names | Name-part field names inferred from usage; staged file copies confirm the three name fields per master. | Low risk; verify full layouts on the live system. |
| Work fields not visibly defined | CMDKEY and ADDFLG are referenced by the program but their definitions are not visible in the staged source (they behave as program work fields; CMDKEY is blanked at the handoff point, which makes the post-handoff CMDKEY checks unreachable). | Behaviour is documented as traced; field provenance is Unable to determine from source code. |
| No database-level referential integrity | R-001 to R-004 are application-enforced. | Data-integrity risk for direct database operations. |
| Shared utility dependencies | SST501, SST508, TBLF03, TBLF04, DATE10, DAT507 are external shared programs. | Deployment dependency on utility libraries. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Candidate masters, type table, and reference files (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SXM625 from staged source (Business View v2) |

---

*End of SXM625 ERD -- Business View v2.0*
*SSTMST, SXMCAN, TBLFLD, MENUCTL layouts confirmed from staged copies; application data via SXM624 not determinable (not staged)*
*Document standard: Business View v2 | December 2026*
