# Exam Royalty Summary By Exam Ctr
## Entity Relationship Diagram (Business View)

> **Module:** Exam Royalty Summary By Exam Ctr (SXM672CL / SXM672 + batch chain SXM673JQ / SXM673)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (mirror), BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SXMEPR, TBLSTR, SFCSTR, MENUCTL (none of the first three staged)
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

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Payment Record | SXMEPR | Unable to determine from source code | Period + Facility Id + Centre + Exam Code + Exam Level (OPNQRYF key order in SXM673JQ) | Primary data source for the report; read-only, filtered by period, facility scope, and non-zero royalty candidate count |
| YMS School Master | TBLSTR | Unable to determine from source code | School/Centre Number (chained on SXPSTR when facility id = 0) | Centre short name and description for YMS records |
| Satellite School Master | SFCSTR | Unable to determine from source code | Facility Id + Centre Number (KLIST SXPFID+SXPSTR) | Centre short name and description for satellite records |
| System Control | MENUCTL | Unable to determine from source code | Control number | Screen/report header text; control 8228 supplies the batch job queue |

Note: unlike the sibling Examiner Payment Summary (SXM691), this module does NOT read the
exam master lookup -- the exam code is printed as stored.

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attributes shown are only those confirmed from usage in
> the staged programs; full layouts are not staged.

---

### Figure 4 -- Core Structure: Payment Records and School Masters

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_PAYMENT_RECORD {
        numeric ExamPeriod "SXPPER, yyyymm"
        numeric FacilityId "SXPFID, 0=YMS 100+=satellite"
        numeric CentreNumber "SXPSTR"
        string ExamCode "SXPEXC, printed as stored"
        numeric ExamLevel "SXPELV, bands 11-13 and 6-10"
        numeric RoyaltyCount "SXPYSC, selection requires non-zero"
        numeric RoyaltyAmount "SXPYTT"
        string CurrencyCode "SXPYCR, printed per band"
    }
    YMS_SCHOOL_MASTER {
        numeric CentreNumber "key, chained on SXPSTR"
        string SchoolName "STRNAM"
        string SchoolShortName "STSHRT"
    }
    SATELLITE_SCHOOL_MASTER {
        numeric FacilityId "part of key"
        numeric CentreNumber "part of key"
        string LocationDescription "SFLOCD"
        string SchoolShortName "SFLOSN"
    }
    SYSTEM_CONTROL {
        numeric ControlNumber "8228 = batch job queue"
    }
    EXAM_PAYMENT_RECORD }o--|| YMS_SCHOOL_MASTER : "facility 0 records resolve centre name"
    EXAM_PAYMENT_RECORD }o--|| SATELLITE_SCHOOL_MASTER : "facility 100+ records resolve centre name"
    SYSTEM_CONTROL ||--|| EXAM_PAYMENT_RECORD : "control 8228 supplies job queue for the batch print"
```

> **Rendering note:** relationship lines reflect CHAIN/READ usage confirmed in SXM673.RPG
> (TBLSTR chain when SXPFID=0; SFCSTR chain on SXPFID+SXPSTR otherwise) and the MENU16
> control-8228 lookup in SXM672CL.CLP. All entity contents beyond the listed fields are
> Unable to determine from source code.

---

## 3. Entity Definitions

### 3.1 Exam Payment Record (SXMEPR)

**Purpose:** The central data store. Each record holds royalty candidate counts and royalty
amounts for an exam period at an exam centre, per exam level. Read-only in this module;
the batch program reads it through an OPNQRYF overlay restricted to the chosen period,
facility scope, and non-zero royalty candidate count.

> **Gap:** the SXMEPR file definition is not staged. Fields below are confirmed from usage
> only; the complete layout is Unable to determine from source code.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Exam Period | SXPPER | Numeric (6) | Year/month of the exam records (selection key) |
| Facility Id | SXPFID | Numeric (3) | 0 = YMS school, >= 100 = satellite school (selection key) |
| Centre Number | SXPSTR | Numeric | Exam centre / school number within the facility (selection key) |
| Exam Code | SXPEXC | Character (8) | Exam identifier (selection key; printed as stored) |
| Exam Level | SXPELV | Numeric | Exam level; bands 11-13 and 6-10 drive the two count/amount columns (selection key) |
| Royalty Candidate Count | SXPYSC | Numeric | Selection requires non-zero; accumulated per band |
| Royalty Amount | SXPYTT | Numeric | Accumulated per band when non-zero |
| Currency Code | SXPYCR | Character (3) | Printed beside each band amount |

### 3.2 YMS School Master (TBLSTR)

**Purpose:** Supplies the centre short name and description for records with facility id 0.
Chained on the centre number field (SXPSTR). Not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| School Name | STRNAM | Character | Printed as Centre Description |
| School Short Name | STSHRT | Character | Printed as Exam Centre |

### 3.3 Satellite School Master (SFCSTR)

**Purpose:** Supplies the centre short name and description for satellite records. Chained
on Facility Id + Centre Number. Not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Location Description | SFLOCD | Character | Printed as Centre Description |
| School Short Name | SFLOSN | Character | Printed as Exam Centre |

### 3.4 System Control (MENUCTL)

**Purpose:** Screen header/footer text for the interactive screen and the report header
(REFFLD RMENUCTL/CTLCTR in SXM673RP). System control number 8228 holds the batch job queue
name, read by the controller via MENU16. File definition not staged; usage patterns staged
in the module sources.

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Payment Record | YMS School Master | SXMEPR -> TBLSTR | Many-to-one | Confirmed (usage) | Facility id 0 records chain the YMS school master on the centre number; miss = blank names. |
| R-002 | Exam Payment Record | Satellite School Master | SXMEPR -> SFCSTR | Many-to-one | Confirmed (usage) | Other records chain the satellite school master on facility id + centre number; miss = blank names. |
| R-003 | System Control | Exam Payment Record (batch) | MENUCTL/MENU16 -> SXMEPR job | n/a (configuration) | Confirmed | Control 8228 supplies the job queue for the batch print of the payment records. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Two-stage execution | Interactive (SXM672) only collects and validates; all data reading and printing happens in batch job SXM673JQ. |
| OPNQRYF filtering | Period, facility scope, and "royalty count non-zero" are enforced by a query overlay on SXMEPR (share *YES), keyed on facility, centre, exam, level. |
| Level bands | Band A = exam level 11-13, band B = exam level 6-10, total band = every record with a non-zero royalty amount; band business meanings not documented in source. |
| Currency carry | Band currency comes from the contributing record; sub-total/grand-total currency is set from the last record of a non-zero-amount group only. |
| No exam-name lookup | The exam code prints as stored; no exam master chain exists in SXM673. |
| No writes | Neither stage writes to any database file; the printer file is the only output. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Primary file definitions not staged | SXMEPR, TBLSTR, SFCSTR have no staged definitions. | Layouts, keys, and field semantics must be recovered from the live system before migration. |
| Band semantics unprovable | Meanings of exam levels 11-13 / 6-10 and of the currency codes are not in the staged source. | Confirm with the business before re-implementation. |
| SGM525 not staged | The date-format validator is absent from the mirror. | Period-validation rules partially unverifiable. |
| Stale header in SXM673 | Header says "Program Name : SXM656" (copy/paste remnant). | Documentation hygiene only. |
| Job queue dependency | Control 8228 content is environment data, not source. | Migration must carry the control table value. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Payment records and school masters (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SXM672 from staged source (Business View v2) |

---

*End of SXM672 ERD -- Business View v2.0*
*Confirmed from local staged sources: SXM672.RPG, SXM672CL.CLP, SXM673.RPG, SXM673JQ.CLP, SXM673RP.PRTF*
*Document standard: Business View v2 | December 2026*