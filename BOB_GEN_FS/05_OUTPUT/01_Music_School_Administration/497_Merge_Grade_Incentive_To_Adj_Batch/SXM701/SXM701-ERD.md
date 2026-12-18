# Merge Grade Incentive To Adj Batch
## Entity Relationship Diagram (Business View)

> **Module:** Merge Grade Incentive To Adj Batch (SXM701)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** STCPRH, STCPRHL1, SXMGIDL2, SGMTRD, MENUCTL, MENUPRF, SCHUAL, SCHUALL1, SXM701FM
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

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Adjustment Batch Header | STCPRH | Batch number | Merge target validation (exists / NEW / period / type 7) |
| Adjustment Batch Header List | STCPRHL1 | Payment month + school | Pre-selects an own NEW type-7 batch on startup |
| Exam Grade Incentive Detail List L2 | SXMGIDL2 | Period key (0) -> exam period | Supplies "From Exam Period" and gates creation |
| Teacher Payroll Processing Day | SGMTRD | Year/month | Payment-month rollover decision |
| User Menu Profile | MENUPRF | User profile | Internal user number |
| User School Access | SCHUAL / SCHUALL1 | User + school | Default school; merge-time access gate |
| Screen Control | MENUCTL | Control record | Screen text |
| Merge Screen | SXM701FM | -- | Display file (SCRN1, SCRN2 window) |

## 2. ERD Diagrams

### Figure 4 -- Merge to Adjustment Batch (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADJUSTMENT_BATCH_HEADER ||--o{ ADJUSTMENT_BATCH_DETAIL : "contains"
    ADJUSTMENT_BATCH_HEADER_LIST ||--|| ADJUSTMENT_BATCH_HEADER : "indexes"
    EXAM_GRADE_INCENTIVE_DETAIL_LIST_L2 }o--|| ADJUSTMENT_BATCH_HEADER : "merged into"
    TEACHER_PAYROLL_PROCESSING_DAY ||--|| ADJUSTMENT_BATCH_HEADER : "sets payment month"
    USER_MENU_PROFILE ||--o{ USER_SCHOOL_ACCESS : "owns"
    USER_SCHOOL_ACCESS ||--o{ ADJUSTMENT_BATCH_HEADER : "accesses"
    ADJUSTMENT_BATCH_HEADER {
        number BatchNumber
        number PaymentMonth
        number SchoolNumber
        string Status
        string TransactionType
        string Creator
    }
    EXAM_GRADE_INCENTIVE_DETAIL_LIST_L2 {
        number PeriodKey
        number ExamPeriod
    }
    TEACHER_PAYROLL_PROCESSING_DAY {
        number YearMonth
        number ProcessingDay
    }
    USER_SCHOOL_ACCESS {
        number UserNumber
        number SchoolNumber
    }
```

## 3. Entity Definitions

### 3.1 Adjustment Batch Header (STCPRH, via STCPRHL1)

Definitions staged in _SUBPROGRAMS (STCPRH.pf, STCPRHL1.lf). Fields referenced here:

| Field | Type | Business meaning |
|---|---|---|
| (batch key) | numeric | Batch number -- CHAIN key on STCPRH |
| STPMTH | packed(6) | Payment year/month of the batch |
| STRNUM | numeric | School number of the batch |
| STPTYP | char(1) | Transaction type ('7' = Exam Grade Incentive) |
| STPSTS | char(1) | Status ('N' = NEW) |
| STPCID | numeric | Creator user number |
| STPBAM | numeric | Batch amount (pre-selection requires 0) |
| STPNUM | numeric | Batch number within the header list |

### 3.2 Exam Grade Incentive Detail List L2 (SXMGIDL2)

| Field | Type | Business meaning |
|---|---|---|
| SGIPYM | packed(6) | Period key; the record keyed 0 holds the current generation target |
| SGIEYM | packed(6) | Exam year/month ("From Exam Period") |

Definition not staged; full layout Unable to determine from source code.

### 3.3 Teacher Payroll Processing Day (SGMTRD)

| Field | Type | Business meaning |
|---|---|---|
| (key) | packed(6) | Year/month |
| SGMPRD | numeric | Processing day -- day of month payroll is processed |

Staged in _SUBPROGRAMS.

### 3.4 User Identity and Access (MENUPRF, SCHUAL, SCHUALL1)

MENUPRF maps the user profile to the internal user number (MENUSR). SCHUALL1 (access flag
'Y' row) gives the default school number (STRNUM -> WTRNUM). SCHUAL is the per-school
access record keyed (user, school) checked before the merge. Staged in _SUBPROGRAMS.

## 4. Relationship Descriptions

- One **Adjustment Batch Header** groups the batch's detail lines (detail file not touched
  directly by this program; SXM702 does the merge writing).
- The **Adjustment Batch Header List** indexes headers by (payment month, school) and is
  scanned for the user's own NEW type-7 batch.
- The **Exam Grade Incentive Detail List L2** supplies the exam period that SXM702 merges
  from, into the batch's payment month.
- The **Processing Day** decides whether the payment month is the current or next month.

## 5. Key Design Notes

1. Pre-selection is a sequential scan (SETLL/READE) with a four-part test -- not a keyed
   read.
2. The same ERR,8 text serves two different failures (cancelled creation; missing school
   access).
3. The +88 arithmetic rolls December to January.
4. The program never writes; STC543 creates the batch header and SXM702 performs the merge.

## 6. Known Gaps and Migration Notes

- SXMGIDL2 definition not staged; SXM702 (merge writer) not staged.
- ERR,6 message text mismatch (names student leave relief for a type-7 check).
- STCPRH/STCPRHL1/SGMTRD/MENUPRF/SCHUAL/SCHUALL1 definitions staged in _SUBPROGRAMS.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SXM701 (S497) from staged source |