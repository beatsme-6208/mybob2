# Generate Exam Grade Incentive Rec
## Entity Relationship Diagram (Business View)

> **Module:** Generate Exam Grade Incentive Rec (SXM699CL / SXM699)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SXMGIT, SXMGIDL1, SGMEXML1, MENUCTL, SXM699FM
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
| Exam Grade Incentive Rate | SXMGIT | Exam code + rate validity window | Source of rate records; window filter decides which exams are eligible for the period |
| Exam Grade Incentive Detail List L1 | SXMGIDL1 | Exam period + exam code | "Already generated?" filter -- a hit suppresses the exam from the selection list |
| Exam Master | SGMEXML1 | Exam code | Resolves internal exam number and exam name for display and for the generation call |
| Screen Control | MENUCTL | Control record | Header/footer text for the screen |
| Selection Screen | SXM699FM | -- | Display file (SCRN1/SCRN2/SCRN3) |

## 2. ERD Diagrams

### Figure 4 -- Exam Grade Incentive Generation (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE_INCENTIVE_RATE ||--o{ EXAM_GRADE_INCENTIVE_DETAIL_LIST : "rates apply to"
    EXAM_MASTER ||--o{ EXAM_GRADE_INCENTIVE_RATE : "priced by"
    EXAM_MASTER ||--o{ EXAM_GRADE_INCENTIVE_DETAIL_LIST : "incentivised by"
    EXAM_GRADE_INCENTIVE_DETAIL_LIST ||--|| GENERATED_INCENTIVE_RECORD : "excludes exams with"
    EXAM_MASTER {
        string ExamCode
        string ExamName
        string InternalExamNumber
    }
    EXAM_GRADE_INCENTIVE_RATE {
        string ExamCode
        number StartMonth
        number EndMonth
        number PerStudentPercent
        number PerStudentAmount
    }
    EXAM_GRADE_INCENTIVE_DETAIL_LIST {
        number ExamPeriod
        string ExamCode
    }
    GENERATED_INCENTIVE_RECORD {
        note "written by SXM700CL -- not staged"
    }
```

## 3. Entity Definitions

### 3.1 Exam Grade Incentive Rate (SXMGIT)

Definition not staged in this folder; fields below are those referenced by the staged
program logic.

| Field | Type | Business meaning |
|---|---|---|
| SGTEXM | char(8) | Exam code the rate applies to |
| SGTSYM | packed(6) | Rate validity start month (YYYYMM) |
| SGTEYM | packed(6) | Rate validity end month (YYYYMM); 0 = open-ended |
| SGTPRA | packed(5,2) | Per-student incentive percentage (displayed in companion enquiry SXM716) |
| SGTPSA | packed(5,2) | Per-student incentive amount (displayed in companion enquiry SXM716) |
| SGTUDT | packed(8) | Last update date (displayed in companion enquiry SXM716) |

### 3.2 Exam Grade Incentive Detail List L1 (SXMGIDL1)

| Field | Type | Business meaning |
|---|---|---|
| (key part 1) | packed(6) | Exam period (YYYYMM) -- matched against the entered period |
| (key part 2) | char(8) | Exam code -- matched against the rate record's exam code |

A chain HIT means an incentive record already exists for that period + exam, so the exam is
excluded from the selection subfile. Full field list: Unable to determine from source code
(file definition not staged).

### 3.3 Exam Master (SGMEXML1)

| Field | Type | Business meaning |
|---|---|---|
| SGTEXM (key) | char(8) | Exam code |
| SXMNUM | numeric | Internal exam number -- passed to the generation program |
| SXMNAM | char(40) | Exam name -- shown in the subfile |

### 3.4 Screen Control (MENUCTL) and Selection Screen (SXM699FM)

MENUCTL supplies the CTLCTR/CTLSCR text records. SXM699FM defines SCRN1 (Exam Period
input, subfile control, 11 rows/page), SCRN2 (subfile row: Sel, exam code, exam name,
hidden internal exam number) and SCRN3 (command footer and red error line).

## 4. Relationship Descriptions

- An **Exam Grade Incentive Rate** belongs to one **Exam Master** entry (by exam code) and
  defines a validity window in months.
- The entered **exam period** must fall inside a rate's window (start month <= period, and
  end month = 0 or >= period) for the exam to be offered.
- The **Exam Grade Incentive Detail List L1** records which (period, exam) combinations
  already have generated records; those combinations are excluded from the list.
- When the user accepts, the internal exam number (from **Exam Master**) and the period are
  handed to the generation program SXM700CL, which creates the **Generated Incentive
  Record** -- its structure is Unable to determine from source code (program not staged).

## 5. Key Design Notes

1. The rate master is read sequentially with a window filter -- not keyed access.
2. The exclusion filter is a negative chain (write row only on MISS) -- inverted logic that
   is easy to misread during migration.
3. Rows are capped at 50 in both the Select-All and generation loops.
4. The program itself never writes to the database; SXM700CL does all writes.

## 6. Known Gaps and Migration Notes

- SXMGIT, SXMGIDL1 and SGMEXML1 file definitions are not staged in this folder; field
  lists above are limited to fields the staged program actually references. Full layouts:
  Unable to determine from source code.
- SXM700CL and the generated-record file it writes are not staged.
- The companion detail-list granularities (SXMGIDL2 by period, SXMGIDL3 by teacher) are
  used by sibling modules SXM701 and SXM711 -- see those ERDs.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SXM699 (S496) from staged source |