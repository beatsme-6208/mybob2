# Exam Grade Incentive Generate Enq
## Entity Relationship Diagram (Business View)

> **Module:** Exam Grade Incentive Generate Enq (SXM716)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMGIT, SGMEXML1, MENUCTL, MENUPRF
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
| Exam Grade Incentive Rate | SXMGIT | Exam code + rate window | The only business file read; provides every listed row |
| Exam Master | SGMEXML1 | Exam code | Exam name for display and code validation |
| Screen Control | MENUCTL | Control record | Screen text |
| User Menu Profile | MENUPRF | User profile | Internal user number (resolved, not used to filter) |

## 2. ERD Diagrams

### Figure 4 -- Incentive Rate Enquiry (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER ||--o{ EXAM_GRADE_INCENTIVE_RATE : "priced by"
    EXAM_GRADE_INCENTIVE_RATE {
        string ExamCode
        number StartMonth
        number EndMonth
        number PerStudentPercent
        number PerStudentAmount
        number UpdateDate
    }
    EXAM_MASTER {
        string ExamCode
        string ExamName
    }
```

## 3. Entity Definitions

### 3.1 Exam Grade Incentive Rate (SXMGIT)

Definition not staged; fields below are those referenced by the staged program.

| Field | Type | Business meaning |
|---|---|---|
| SGTEXM | char(8) | Exam code |
| SGTSYM | packed(6) | Rate validity start month (YYYYMM) |
| SGTEYM | packed(6) | Rate validity end month (YYYYMM); 0 = open-ended |
| SGTPRA | packed(5,2) | Per-student incentive percentage |
| SGTPSA | packed(5,2) | Per-student incentive amount |
| SGTUDT | packed(8) | Last update date (shown as DDMMYYYY) |

### 3.2 Exam Master (SGMEXML1)

| Field | Type | Business meaning |
|---|---|---|
| SGTEXM (key) | char(8) | Exam code |
| SXMNAM | char(40) | Exam name shown beside the code field and per row |

### 3.3 Reference Files

MENUCTL (screen text) and MENUPRF (user -> internal number) -- both staged in _SUBPROGRAMS.

## 4. Relationship Descriptions

- Each **Exam Grade Incentive Rate** belongs to one **Exam Master** entry (by exam code).
- The enquiry lists rates filtered by exam code (positioned read) and by the status rule
  (window vs current system month for 'A'; the coded inactive rule for 'I').

## 5. Key Design Notes

1. The rate master is read with SETLL/READ (positioned on the exam code when one is
   entered, otherwise from the start).
2. The update date is converted YMD -> DMY per row via DAT507.
3. The user number is resolved but never used to restrict the list -- the enquiry is
   system-wide.

## 6. Known Gaps and Migration Notes

- SXMGIT and SGMEXML1 file definitions are not staged; full layouts Unable to determine
  from source code.
- The status value table 'SZSTSF' is accessed through TBLF03/TBLF04 (Available, MMSRC);
  its content is data, not source.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SXM716 (S499) from staged source |