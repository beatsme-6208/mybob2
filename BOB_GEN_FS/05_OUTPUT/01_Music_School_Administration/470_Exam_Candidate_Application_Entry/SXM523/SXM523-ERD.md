# Exam Candidate Application Entry
## Entity Relationship Diagram (Business View)

> **Module:** Exam Candidate Application Entry (SXM523CL / SXM523)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMEAP, SSTMST, SXMCAN, GMGRD, TBLFLD, MENUCTL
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

Six database files are accessed by the SXM523 module. The central entity is the
**Examination Application** record (SXMEAP); this program only reads it -- all writes
happen in the detail program SXM525, which is not staged. The other files supply
candidate names (student or external), the exam grade name, the type description, and
screen headers.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Application | SXMEAP | Unable to determine from source code (not staged) | Exam Application# (inferred from chained usage) | Central entity; read for existence check, roll-key browsing, and view parameters; maintained by SXM525 (not staged) |
| Student Master | SSTMST | Not staged | Student Number (inferred) | Name parts for type-'1' (student) applications; read-only |
| Exam Candidate | SXMCAN | Not staged | Candidate Reference# (inferred) | Name parts + candidate type sub-code (Crestar check) for external applications; read-only |
| Exam Grade Master | GMGRD | Not staged | Grade Number (inferred) | Grade name for the subjects-taken view; read-only |
| Field Description | TBLFLD | Not staged | Table Name + Value (inferred) | Candidate type description under table 'STTYPE'; read-only |
| System Control | MENUCTL | CTLSRC (staged in _SUBPROGRAMS) | Key 1 | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms.

---

### Figure 4 -- Core Structure: Applications, Candidate Sources, and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_APPLICATION {
        numeric ApplicationNumber PK
        numeric CandidateReference
        string CandidateType
        string ApplicationStatus
        numeric GradeNumber
    }
    STUDENT_MASTER {
        numeric StudentNumber PK
        string FirstName
        string LastName
        string OtherName
    }
    EXAM_CANDIDATE {
        numeric CandidateReference PK
        string FirstName
        string LastName
        string OtherName
        string CandidateSubType
    }
    EXAM_GRADE_MASTER {
        numeric GradeNumber PK
        string GradeName
    }
    FIELD_DESCRIPTION {
        string TableName PK
        string TableValue PK
        string TableDescription
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_APPLICATION }o--o| STUDENT_MASTER : "student applicant when type 1"
    EXAM_APPLICATION }o--o| EXAM_CANDIDATE : "external applicant otherwise"
    EXAM_APPLICATION }o--o| EXAM_GRADE_MASTER : "graded per"
    EXAM_APPLICATION }o--|| FIELD_DESCRIPTION : "typed per STTYPE table"
    SYSTEM_CONTROL ||--o{ EXAM_APPLICATION : "screen header for"
```

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources. Only fields actually used by SXM523 are listed.

---

### 3.1 Examination Application (SXMEAP)

**Purpose:** Register of examination applications. This program reads it only: chained
by Exam Application# for existence checks, and read sequentially for roll-key browsing.
All record maintenance happens in SXM525 (not staged).

> **Gap:** the SXMEAP physical file source is not staged. The fields below are those
> provable from SXM523.RPG usage only. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Application# | SXEAP# | Numeric 8,0 (inferred) | PK (inferred) | The on-screen key; chained and set-positioned by it |
| Candidate Reference# | SXNUMB | Numeric 8,0 (inferred) | -- | Points to Student Master (type '1') or Exam Candidate (other types) |
| Candidate Type | SXTYPE | Character 1 (inferred) | -- | '1' = student; other non-blank = external; 'O' seen on the post-detail refresh |
| Application Status | SXESTS | Character 1 (inferred) | -- | 'C' sets the view flag passed to SXM537 |
| Exam Grade Number | SXGRDN | Numeric (inferred) | -- | Chained to GMGRD for the grade name in the subjects-taken view |

---

### 3.2 Student Master (SSTMST)

**Purpose:** Register of school students. Read-only; chained by student number for
type-'1' applications.

> **Gap:** the SSTMST file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | Unable to determine from source code | Numeric 8,0 (inferred) | PK (inferred) | Chain key from the application's candidate reference |
| First Name | SSFNAM | Character (inferred) | -- | Name part; concatenated by SST508 |
| Last Name | SSLNAM | Character (inferred) | -- | Name part; concatenated by SST508 |
| Other Name | SSONAM | Character (inferred) | -- | Name part; concatenated by SST508 |

---

### 3.3 Exam Candidate (SXMCAN)

**Purpose:** Register of non-student exam candidates. Read-only; chained by candidate
reference number for external applications.

> **Gap:** the SXMCAN file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Candidate Reference# | Unable to determine from source code | Numeric 8,0 (inferred) | PK (inferred) | Chain key from the application's candidate reference |
| First Name | SXCFNA | Character (inferred) | -- | Name part; concatenated by SST508 |
| Last Name | SXCLNA | Character (inferred) | -- | Name part; concatenated by SST508 |
| Other Name | SXCONA | Character (inferred) | -- | Name part; concatenated by SST508 |
| Candidate Sub-Type | SXNTYP | Character 1 (inferred) | -- | 'C' = Crestar; blocks maintenance (BR-007) |

---

### 3.4 Exam Grade Master (GMGRD)

**Purpose:** Register of exam grades. Read-only; chained by grade number for the
subjects-taken view.

> **Gap:** the GMGRD file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | Unable to determine from source code | Numeric (inferred) | PK (inferred) | Chain key from the application's grade number |
| Grade Name | SXMGNM | Character 8 | -- | Shown in the subjects-taken view call |

---

### 3.5 Field Description (TBLFLD)

**Purpose:** Generic lookup of table descriptions by table name + value. Read-only;
used with table name 'STTYPE' to resolve the candidate type description.

> **Gap:** the TBLFLD file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name | TBLNAM | Character 6 | Key part 1 (inferred) | 'STTYPE' for candidate types |
| Table Value | TBLVAL | Character 6 | Key part 2 (inferred) | The type code |
| Table Description | TBLDSC | Character 35 (inferred) | -- | Shown beside the type field |

---

### 3.6 System Control (MENUCTL)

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
| R-001 | Examination Application | Student Master | SXMEAP -> SSTMST | Many-to-one (conditional: type '1'), read-only | Confirmed | Student applications resolve their name from the Student Master. |
| R-002 | Examination Application | Exam Candidate | SXMEAP -> SXMCAN | Many-to-one (conditional: other types), read-only | Confirmed | External applications resolve their name and Crestar sub-type from the Exam Candidate file. |
| R-003 | Examination Application | Exam Grade Master | SXMEAP -> GMGRD | Many-to-one, read-only | Confirmed | The application's grade number resolves to the grade name for the subjects-taken view. |
| R-004 | Examination Application | Field Description | SXMEAP -> TBLFLD | Many-to-one, read-only | Confirmed | The candidate type value is resolved to a description under table 'STTYPE'. |
| R-005 | Examination Application | System Control | SXMEAP -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read at program startup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Router program | SXM523 performs no application writes; it validates keys, resolves display data, and delegates maintenance to SXM525 (not staged). |
| Type-driven name resolution | Type '1' -> Student Master; any other non-blank type -> Exam Candidate file; the post-detail refresh uses the same split ('O' for the candidate branch). |
| Crestar sentinel | Candidate sub-type 'C' blocks maintenance with a fixed message; the check runs on the validation/accept path only. |
| No add gate | Cmd09 is unconditional for authorised users (contrast with SXM522's store-150 scan). |
| View flag | Application status 'C' is passed to SXM537 as a single-character flag. |
| Roll wrap-around | Roll up/down use SETLL+READ and SETGT+READP with *HIVAL/*ZERO sentinels. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Detail program not staged | SXM525 (all application maintenance) has no staged source. | Migration risk -- the write-side rules are undocumented |
| View and search programs not staged | SXM537 (subjects-taken view) and SXM536 (application search) have no staged source. | Those behaviours are documented from call interfaces only |
| Central file definition not staged | SXMEAP source is absent; full layout and key definition cannot be confirmed. | File must be recovered or rebuilt from the live system |
| Reference files not staged | SSTMST, SXMCAN, GMGRD, TBLFLD definitions are absent; key layouts are inferred. | Lookup logic can be inferred but full layouts cannot |
| No database-level referential integrity | R-001 to R-004 are application-enforced. | Data-integrity risk for direct database operations |
| Shared utility dependencies | SGM580, SST508, DATE10, DAT507, SXM525, SXM536, SXM537 are external programs. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Applications, candidate sources, and reference files (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SXM523 from staged source (Business View v2) |

---

*End of SXM523 ERD -- Business View v2.0*
*SXMEAP/SSTMST/SXMCAN/GMGRD/TBLFLD partially inferred from SXM523.RPG usage (file sources not staged); MENUCTL staged in _SUBPROGRAMS*
*Document standard: Business View v2 | December 2026*