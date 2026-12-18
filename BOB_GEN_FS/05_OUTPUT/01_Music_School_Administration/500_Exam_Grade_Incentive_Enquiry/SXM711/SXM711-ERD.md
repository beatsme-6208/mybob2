# Exam Grade Incentive Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Exam Grade Incentive Enquiry (SXM711)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SXMGIDL2, SXMGIDL3, STCMST, STCPRD, MENUCTL, MENUPRF, SCHUALL1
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
| Exam Grade Incentive Detail L2 (pay month) | SXMGIDL2 | Pay period | List source in pay-month mode; startup latch |
| Exam Grade Incentive Detail L3 (teacher) | SXMGIDL3 | Teacher | List source in teacher mode |
| Teacher Master | STCMST | Teacher number | Teacher name for summary rows |
| Teacher Payroll Detail | STCPRD | Branch + sequence | Paid amount (payment code 'M') |
| Screen Control | MENUCTL | Control record | Screen text |
| User Menu Profile | MENUPRF | User profile | Internal user number |
| User School Access | SCHUALL1 | User | Default school (EDU special case) |

## 2. ERD Diagrams

### Figure 4 -- Teacher Incentive Summary (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ INCENTIVE_DETAIL_PAY_MONTH : "earns"
    TEACHER_MASTER ||--o{ INCENTIVE_DETAIL_TEACHER : "earns"
    INCENTIVE_DETAIL_PAY_MONTH ||--o{ INCENTIVE_DETAIL_TEACHER : "same detail family"
    INCENTIVE_DETAIL_TEACHER }o--|| TEACHER_PAYROLL_DETAIL : "paid via"
    TEACHER_PAYROLL_DETAIL {
        string PaymentCode
        number Amount
    }
    INCENTIVE_DETAIL_PAY_MONTH {
        number PayPeriod
        number TeacherNumber
        number SchoolCode
        number Amount
        string Status
    }
    INCENTIVE_DETAIL_TEACHER {
        number TeacherNumber
        number PayPeriod
        number SchoolCode
        number Amount
        string Status
    }
    TEACHER_MASTER {
        number TeacherNumber
        string TeacherName
    }
```

## 3. Entity Definitions

### 3.1 Exam Grade Incentive Detail Lists (SXMGIDL2 / SXMGIDL3)

Definitions not staged; fields referenced by the staged program:

| Field | Type | Business meaning |
|---|---|---|
| SGIPYM | packed(6) | Pay period (YYYYMM) of the incentive |
| SGITCH | packed(5) | Teacher number |
| SGITSC | packed(3) | School code of the incentive (0 = skipped) |
| SGIBCH / SGIBSQ | packed(10)/packed(6) | Branch / sequence keys -- used to chain the payroll detail |
| SGIPAM | packed | Per-record incentive amount (summed into the group payable) |
| SGISTS | char(1) | Record status ('V' = voided, skipped) |

SXMGIDL3 is keyed on teacher (read with READE positioned on the teacher); SXMGIDL2 is read
sequentially in pay-month mode. The program renames SXMGIDL3 to RSXMGID.

### 3.2 Teacher Master (STCMST)

| Field | Type | Business meaning |
|---|---|---|
| (teacher key) | packed(5) | Teacher number -- CHAIN key |
| (name parts) | char | Resolved to a display name; fallback name built by SST508 |

Definition not staged in this folder.

### 3.3 Teacher Payroll Detail (STCPRD)

| Field | Type | Business meaning |
|---|---|---|
| STPPCF | char(1) | Payment code ('M' = the paid incentive component) |
| STPAMT | packed | Paid amount |
| (key) | -- | Chained on the incentive record's branch/sequence keys |

Definition staged in _SUBPROGRAMS.

### 3.4 Reference Files

MENUCTL, MENUPRF, SCHUALL1 -- screen text, user number, default school. Staged in
_SUBPROGRAMS.

## 4. Relationship Descriptions

- One **Teacher Master** entry relates to many **Incentive Detail** records in both list
  files (same detail family, different access keys).
- Each incentive detail's branch/sequence keys point at the **Teacher Payroll Detail**
  record that carries the paid amount (payment code 'M').
- Summary rows aggregate detail records per (teacher, pay month); footer totals aggregate
  all shown rows.

## 5. Key Design Notes

1. Two list files, one aggregation routine -- the read source switches on the search key.
2. Aggregation is break-based: groups flush when the (teacher, pay month) key changes or
   the list ends (trailing flush included).
3. The paid amount is a SINGLE-HIT chain -- only one payroll detail record can contribute.
4. School access filtering happens per record, silently.

## 6. Known Gaps and Migration Notes

- SXMGIDL2 / SXMGIDL3 / STCMST definitions are not staged.
- SXM712 / SXM713 (the detail views reached from row selection) are not staged.
- The single-hit paid-amount chain may under-report if multiple paid details can exist per
  group -- Unable to determine from source code.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SXM711 (S500) from staged source |