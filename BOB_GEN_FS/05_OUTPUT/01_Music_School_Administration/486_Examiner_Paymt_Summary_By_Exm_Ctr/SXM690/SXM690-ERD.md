# Examiner Paymt Summary By Exm Ctr
## Entity Relationship Diagram (Business View)

> **Module:** Examiner Paymt Summary By Exm Ctr (SXM690CL / SXM690 + batch chain SXM691JQ / SXM691)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (mirror), BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SXMEPR, SGMEXML1, TBLSTR, SFCSTR, MENUCTL (none of the first four staged)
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
| Exam Payment Record | SXMEPR | Unable to determine from source code | Period + Facility Id + Centre + Exam Code + Exam Level (OPNQRYF key order in SXM691JQ) | Primary data source for the report; read-only, filtered by period and facility scope |
| Exam Master Lookup | SGMEXML1 | Unable to determine from source code | Exam Code (inferred from CHAIN usage) | Resolves exam code to printed exam name |
| YMS School Master | TBLSTR | Unable to determine from source code | School/Centre Number (chained on SXPSTR when facility id = 0) | Centre short name and description for YMS records |
| Satellite School Master | SFCSTR | Unable to determine from source code | Facility Id + Centre Number (KLIST SXPFID+SXPSTR) | Centre short name and description for satellite records |
| System Control | MENUCTL | Unable to determine from source code | Control number | Screen header text (interactive + batch); control 8228 supplies the batch job queue |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attributes shown are only those confirmed from usage in
> the staged programs; full layouts are not staged.

---

### Figure 4 -- Core Structure: Payment Records, Exam and School Masters

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_PAYMENT_RECORD {
        numeric ExamPeriod "SXPPER, yyyymm"
        numeric FacilityId "SXPFID, 0=YMS 100+=satellite"
        numeric CentreNumber "SXPSTR"
        string ExamCode "SXPEXC"
        numeric ExamLevel "SXPELV"
        numeric CandidateCount "SXPTCN"
        string PaymentAddedFlag "SXPPAD, Y adds amount"
        numeric FeeAmount "SXPFTT"
    }
    EXAM_MASTER_LOOKUP {
        string ExamCode "key, chained"
        string ExamName "SXMNAM, printed"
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
    EXAM_PAYMENT_RECORD }o--|| EXAM_MASTER_LOOKUP : "exam code resolves to exam name"
    EXAM_PAYMENT_RECORD }o--|| YMS_SCHOOL_MASTER : "facility 0 records resolve centre name"
    EXAM_PAYMENT_RECORD }o--|| SATELLITE_SCHOOL_MASTER : "facility 100+ records resolve centre name"
    SYSTEM_CONTROL ||--|| EXAM_PAYMENT_RECORD : "control 8228 supplies job queue for the batch print"
```

> **Rendering note:** relationship lines reflect CHAIN/READ usage confirmed in SXM691.RPG
> (SGMEXML1 chain on exam code; TBLSTR chain when SXPFID=0; SFCSTR chain on
> SXPFID+SXPSTR otherwise) and the MENU16 control-8228 lookup in SXM690CL.CLP. All entity
> contents beyond the listed fields are Unable to determine from source code.

---

## 3. Entity Definitions

### 3.1 Exam Payment Record (SXMEPR)

**Purpose:** The central data store. Each record holds one examiner payment amount for an
exam period at an exam centre. Read-only in this module; the batch program reads it
through an OPNQRYF overlay restricted to the chosen period and facility scope.

> **Gap:** the SXMEPR file definition is not staged. Fields below are confirmed from
> usage only; the complete layout is Unable to determine from source code.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Exam Period | SXPPER | Numeric (6) | Year/month of the exam records (selection key) |
| Facility Id | SXPFID | Numeric (3) | 0 = YMS school, >= 100 = satellite school (selection key) |
| Centre Number | SXPSTR | Numeric | Exam centre / school number within the facility (selection key) |
| Exam Code | SXPEXC | Character (8) | Exam identifier (selection key, report column) |
| Exam Level | SXPELV | Numeric | Exam level (selection key; not printed) |
| Candidate Count | SXPTCN | Numeric | Count accumulated into the candidates total |
| Payment-Added Flag | SXPPAD | Character (1) | 'Y' = the record's fee amount counts toward the paid amount |
| Fee Amount | SXPFTT | Numeric | Paid amount added when the flag is 'Y' |

### 3.2 Exam Master Lookup (SGMEXML1)

**Purpose:** Resolves the exam code to the exam name printed on detail lines. A chain miss
leaves the printed description blank (no error). Not staged; key layout: Unable to
determine from source code.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Exam Code | (chained field) | Character | Lookup key (inferred) |
| Exam Name | SXMNAM | Character | Printed as Exam Description |

### 3.3 YMS School Master (TBLSTR)

**Purpose:** Supplies the centre short name and description for records with facility id
0. Chained on the centre number field (SXPSTR). Not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| School Name | STRNAM | Character | Printed as Centre Description |
| School Short Name | STSHRT | Character | Printed as Exam Centre |

### 3.4 Satellite School Master (SFCSTR)

**Purpose:** Supplies the centre short name and description for satellite records. Chained
on Facility Id + Centre Number. Not staged.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Location Description | SFLOCD | Character | Printed as Centre Description |
| School Short Name | SFLOSN | Character | Printed as Exam Centre |

### 3.5 System Control (MENUCTL)

**Purpose:** Screen header/footer text for the interactive screen and the report header
(REFFLD RMENUCTL/CTLCTR in SXM691RP). System control number 8228 holds the batch job queue
name, read by the controller via MENU16. Staged in _SUBPROGRAMS (MENUCTL file usage); the
file definition itself is not staged.

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Payment Record | Exam Master Lookup | SXMEPR -> SGMEXML1 | Many-to-one | Confirmed (usage) | Each record's exam code chains the exam master for the printed name; miss = blank description. |
| R-002 | Exam Payment Record | YMS School Master | SXMEPR -> TBLSTR | Many-to-one | Confirmed (usage) | Facility id 0 records chain the YMS school master on the centre number. |
| R-003 | Exam Payment Record | Satellite School Master | SXMEPR -> SFCSTR | Many-to-one | Confirmed (usage) | Other records chain the satellite school master on facility id + centre number. |
| R-004 | System Control | Exam Payment Record (batch) | MENUCTL/MENU16 -> SXMEPR job | n/a (configuration) | Confirmed | Control 8228 supplies the job queue for the batch print of the payment records. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Two-stage execution | Interactive (SXM690) only collects and validates; all data reading and printing happens in batch job SXM691JQ. |
| OPNQRYF filtering | Scope and period are enforced by a query overlay on SXMEPR (share *YES), keyed on facility, centre, exam, level. |
| School-type split | Facility id 0 vs >= 100 distinguishes YMS from satellite schools; the two school masters are chained accordingly. |
| Conditional amount accumulation | Paid amount only accumulates when the payment-added flag is 'Y'; candidate counts always accumulate. |
| No interactive writes | Neither stage writes to any database file; the printer file is the only output. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Primary file definitions not staged | SXMEPR, SGMEXML1, TBLSTR, SFCSTR have no staged definitions. | Layouts, keys, and field semantics must be recovered from the live system before migration. |
| SGM525 not staged | The date-format validator is absent from the mirror. | Period-validation rules partially unverifiable. |
| Field meaning inference | SXPPAD/SXPFTT semantics are inferred from accumulation logic in SXM691. | Confirm against file layout before re-implementation. |
| Job queue dependency | Control 8228 content is environment data, not source. | Migration must carry the control table value. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Payment records, exam and school masters (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SXM690 from staged source (Business View v2) |

---

*End of SXM690 ERD -- Business View v2.0*
*Confirmed from local staged sources: SXM690.RPG, SXM690CL.CLP, SXM691.RPG, SXM691JQ.CLP, SXM691RP.PRTF*
*Document standard: Business View v2 | December 2026*