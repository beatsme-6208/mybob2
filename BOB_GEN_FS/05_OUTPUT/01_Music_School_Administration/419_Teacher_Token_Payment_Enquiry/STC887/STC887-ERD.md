# Teacher Token Payment Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Token Payment Enquiry (STC887)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCTPH (+ views STCTPHL1, STCTPDL1), STCPRD, STCMST, MENUPRF, SCHUALL1, GLCNTL, SYSEMP, MENUCTL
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

Nine database files are accessed by the STC887 module, all read-only. The central
entities are the **Token Payment Header** (one record per teacher per process month)
and the **Payment Detail / Payment Record** pair used to compute the displayed paid
amount.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Token Payment Header | STCTPH (teacher-keyed view STCTPHL1) | SCSRC | Teacher# + Process Yr/Mth (via views); base keyed file, full definition not staged | Central -- the listed records |
| Token Payment Detail | STCTPDL1 (logical; base not staged) | SCSRC | Teacher# + Process Yr/Mth | Detail records per teacher/month |
| Payment Record | STCPRD | SCSRC | Batch# + Sequence# (KPRD) | Payment code + amount for the paid-amount sum |
| Teacher Master | STCMST | SCSRC | Teacher# | Name parts (ARR004) and school number |
| User Profile | MENUPRF | SCSRC | User profile name | Internal user number |
| School User All-List | SCHUALL1 | SCSRC | User# | Default school |
| General Control | GLCNTL | SCSRC | (first record) | Company number |
| Employee Master | SYSEMP | SCSRC | Company# + Staff# | User email address |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header/footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Token Payment Positions and Reference Data

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_PAYMENT_HEADER {
        numeric TeacherNumber
        numeric ProcessYearMonth
        numeric EntitledTokenAmount
        numeric TokenPercent
        numeric AvgHours3Months
        numeric CommissionAmount
        numeric StartMonth
        numeric EndMonth
    }
    PAYMENT_DETAIL {
        numeric TeacherNumber
        numeric ProcessYearMonth
        string DetailKeyBatch
        numeric DetailKeySequence
    }
    PAYMENT_RECORD {
        string BatchNumber
        numeric SequenceNumber
        string PaymentCode
        numeric PaymentAmount
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string SchoolNumber
        string FirstName
        string LastName
        string OtherNames
    }
    SCHOOL_USER {
        numeric UserNumber PK
        numeric DefaultSchool
    }
    EMPLOYEE_MASTER {
        numeric CompanyNumber
        numeric StaffNumber
        string EmailAddress
    }
    TOKEN_PAYMENT_HEADER ||--o{ PAYMENT_DETAIL : "has detail records"
    PAYMENT_DETAIL }o--|| PAYMENT_RECORD : "chains by batch and sequence"
    TOKEN_PAYMENT_HEADER }o--|| TEACHER_MASTER : "teacher"
    TOKEN_PAYMENT_HEADER }o--|| SCHOOL_USER : "school authority check"
    EMPLOYEE_MASTER ||--|| TOKEN_PAYMENT_HEADER : "owner context at start-up"
```

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where known, data
type, and a note. Fields marked "Unable to determine from source code" are not provable
from the staged sources.

---

### 3.1 Token Payment Header (STCTPH / STCTPHL1)

**Purpose:** One record per teacher per process month; the entity being listed. Access
patterns: SETGT *HIVAL + READP at start-up (latest process month); keyed position +
READE via the teacher-keyed view STCTPHL1 (teacher + month) or sequential READE on the
base file from the entered month.

> **Gap:** STCTPH and STCTPHL1 file definitions are not staged. Fields below are used
> by STC887 and inferred from names. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STPTCH | Numeric 5,0 | Key (via STCTPHL1) | Listed; chained against Teacher Master |
| Process Year/Month | STPPYM | Numeric 6,0 | Key (via STCTPHL1) | MM/YYYY on screen; defaults to latest |
| Entitled Token Amount | STPETA | Numeric 7,2 | -- | Eligibility filter field; grand-total accumulator source |
| Token Percent | STPTRA | Numeric 4,2 | -- | Displayed with % edit |
| 3-Month Avg Hours | STPAHR | Numeric 5,2 | -- | Displayed |
| Commission Amount | STPACA | Numeric 7,2 | -- | Displayed, $ edit |
| Start Month / End Month | STPSYM / STPEYM | Numeric 6,0 | -- | Hidden; passed to viewer programs |
| Join / Quarter Dates | STJDAT / STQDAT | Numeric 8,0 | -- | Hidden row keys |
| Payment Code Date / Time | STPCDT / STPCTI | Numeric | -- | Hidden row keys |
| Threshold Hours | STPTHR | Numeric 5,2 | -- | Hidden |
| Commission % | STPPCA | Numeric 7,2 | -- | Hidden |
| School Number | STCSTR | Numeric 3,0 | -- | School-authority check input (special case 150) |

---

### 3.2 Payment Detail (STCTPDL1) and Payment Record (STCPRD)

**Purpose:** Per listed header record, the detail logical (keyed by teacher + month)
is read forward; each detail chains the Payment Record file (batch + sequence). Only
details whose payment code is 'M' add their amount to the displayed paid amount.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number / Process Month | (view keys) | Numeric | Key of STCTPDL1 | STCTPDL1 definition not staged |
| Batch Number / Sequence | STDBTH / STDBSQ | Character 8 / Numeric | Key of STCPRD (KPRD) | Chain into payment record |
| Payment Code | STPPCF | Character 1 | -- | 'M' contributes to paid amount |
| Payment Amount | STPAMT | Numeric | -- | Added to the paid amount when code = 'M' |

STCPRD has a staged copy: `01_SOURCE_FILE\_SUBPROGRAMS\STCPRD.pf`.

---

### 3.3 Teacher Master (STCMST)

**Purpose:** Register of teachers. Chained by teacher number for the three name parts
(First 12, Last 16, Other 16 -- assembled by ARR004 into a 40-char name) and the school
number for the authority check. On chain failure the row lists with a blank name and
the authority check is bypassed (as written).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STPTCH (match) | Numeric 5,0 | PK | Chain target |
| School Number | STCSTR (record) | Numeric 3,0 | -- | SGM527 authority input |
| First / Last / Other Name | STFNAM / STLNAM / STONAM | Char 12 / 16 / 16 | -- | ARR004 inputs |

---

### 3.4 Start-Up Context Files: MENUPRF, SCHUALL1, GLCNTL, SYSEMP

| Entity | File | Purpose | Key fields used |
|---|---|---|---|
| User Profile | MENUPRF | IBM i profile name -> internal user number (0 if not found) | Profile name -> MENUSR |
| School User All-List | SCHUALL1 | Default school for the internal user number | User# -> STRNUM |
| General Control | GLCNTL | Company number from the first record | GLCMP# |
| Employee Master | SYSEMP | Email address for the 'P' PDF selection | Company# + Staff# -> EMPMAL |

MENUPRF, SCHUALL1 and GLCNTL have staged copies in `_SUBPROGRAMS\`; SYSEMP is not
staged.

---

### 3.5 System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | SCRN1 row 1 (REFFLD) |
| Screen Title | CTLSCR | Character 78 | SCRN3 row 22 (REFFLD) |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign key
constraints.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Token Payment Header | Payment Detail | STCTPH -> STCTPDL1 | One-to-many | Confirmed | Detail logical positioned at (teacher, month) for each listed row. |
| R-002 | Payment Detail | Payment Record | STCTPDL1 -> STCPRD | Many-to-one | Confirmed | Each detail chains the payment record (batch + sequence); code 'M' amounts sum to the paid amount. |
| R-003 | Token Payment Header | Teacher Master | STCTPH -> STCMST | Many-to-one | Confirmed (with bypass quirk) | Name assembly + school number; on chain failure the authority check is bypassed and the name is blank (as written). |
| R-004 | Token Payment Header | School access authority | STCTPH -> SGM527 | Record-level gate | Confirmed | Per-record SGM527 check (special case: school 150 with default school 150). |
| R-005 | Employee Master | Token Payment context | SYSEMP | One-to-one at start-up | Confirmed | Email address resolved once per run for the 'P' selection. |
| R-006 | System Control | Screen text | MENUCTL | n/a | Confirmed | Header/footer text via REFFLD. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Two search modes | Teacher-keyed view (teacher + month) vs sequential from month on the base file, selected by indicator 71. |
| Default to latest | Start-up positions STCTPH at *HIVAL and READP backwards for the latest process month. |
| Paid amount | Summed per row from STCTPDL1 + STCPRD, payment code 'M' only. |
| Grand total | GTPETA accumulates after the authority check; reset on every reload. |
| Authority gate | SGM527 per record; unauthorised records silently skipped; school-150 special case. |
| Read-only module | All files opened IF; no writes, no batch, no delete. |
| Chain-failure bypass | STCMST chain failure skips BOTH authority check and name assembly (as written). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Core file definitions not staged | STCTPH, STCTPHL1, STCTPDL1, SYSEMP not staged; field meanings inferred. | Migration risk -- recover from live system |
| Viewer programs not staged | STC892, STC895, STC891CL behaviour undocumentable. | Migration completeness risk |
| Chain-failure bypass | Teacher-master lookup failure bypasses the authority check. | Data-confidentiality risk |
| No page-limit test | LDSFLE has no visible page-full test against the 12-row page. | Behaviour verification needed |
| Shared utilities | DAT506, DAT507, DAT508, SGM525, SGM527, ARR004, STC501 are external dependencies. | Deployment dependency |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Token payment positions and reference data (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for STC887 from staged source; business-term entity names per Business View v2 mandate |

---

*End of STC887 ERD -- Business View v2.0*
*Field names confirmed from local reads of staged sources: STC887.RPG, STC887FM.DSPF, STCPRD.pf, SCHUALL1.lf, MENUPRF.pf, GLCNTL.pf, ARR004.rpg*
*STCTPH / STCTPHL1 / STCTPDL1 / SYSEMP layouts inferred from RPG usage (file sources not staged)*
*Document standard: Business View v2 | December 2026*