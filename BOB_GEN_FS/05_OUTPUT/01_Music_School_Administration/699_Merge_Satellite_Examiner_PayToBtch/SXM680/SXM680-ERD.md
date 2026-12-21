# Merge Satellite Examiner PayToBtch
## Entity Relationship Diagram (Business View)

> **Module:** Merge Satellite Examiner PayToBtch (SXM680)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** STCPRH, SGMTRD, MENUCTL, OPTIONS, SXM680FM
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
| Adjustment Batch Header | STCPRH | Batch number | Merge target validation (exists / NEW / period / type 3) |
| Teacher Payroll Processing Day | SGMTRD | Year/month | Payroll-period roll-forward decision at startup |
| Examiner Fee Source Data | (read by SXM681; file unknown) | Unable to determine from source code | Records merged into the batch |
| System Control Questions | OPTIONS | Question number | Valid year range for the exam period (via DAT506) |
| Sales Team/Staff Record | TBLSTX (via SGM527; DDS not staged) | Unable to determine from source code | School-authority check before merge |
| Screen Control | MENUCTL | Control record | Screen text |
| Merge Screen | SXM680FM | -- | Display file (SCRN1, SCRN2 window) |

## 2. ERD Diagrams

### Figure 4 -- Merge to Adjustment Batch (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADJUSTMENT_BATCH_HEADER ||--o{ ADJUSTMENT_BATCH_DETAIL : "contains"
    EXAMINER_FEE_SOURCE_DATA }o--|| ADJUSTMENT_BATCH_HEADER : "merged into by SXM681"
    TEACHER_PAYROLL_PROCESSING_DAY ||--|| ADJUSTMENT_BATCH_HEADER : "sets payroll period"
    SYSTEM_CONTROL_QUESTIONS ||--|| EXAMINER_FEE_SOURCE_DATA : "limits exam year range"
    SALES_TEAM_STAFF_RECORD ||--o{ ADJUSTMENT_BATCH_HEADER : "authorises school access"
    ADJUSTMENT_BATCH_HEADER {
        number BatchNumber
        number SchoolNumber
        number PayrollMonth
        string Status
        string TransactionType
        string Creator
    }
    TEACHER_PAYROLL_PROCESSING_DAY {
        number YearMonth
        number PayrollProcessingDay
    }
    EXAMINER_FEE_SOURCE_DATA {
        string Layout unknown, SXM681 not staged
    }
    SYSTEM_CONTROL_QUESTIONS {
        number QuestionNumber
        string Description
    }
```

## 3. Entity Definitions

### 3.1 Adjustment Batch Header (STCPRH)

Definition staged in _SUBPROGRAMS (STCPRH.pf). "Teacher Payroll Transaction Header", one
record per batch, UNIQUE keyed on the batch number. Fields referenced here:

| Field | Type | Business meaning |
|---|---|---|
| STPNUM | packed(8,0) | Teacher Payroll Batch Number -- CHAIN key |
| STRNUM | packed(3,0) | School number of the batch |
| STPMTH | packed(6,0) | Teacher Payroll Month, YYYYMM -- must equal the current payroll period |
| STPBAM | packed(9,2) | Batch amount (maintained by the merge program) |
| STPTYP | char(1) | Payroll Transaction Type ('3' = Examiner Fee) |
| STPSTS | char(1) | Transaction Status ('N' = NEW) |
| STPCID | char(5) | Created By |
| STPCDT / STPCTI | -- | Created Date / Time |
| STPAID / STPADT / STPATI | -- | Approved By / Date / Time |
| STPPDT / STPPTI | -- | Processed Date / Time |

### 3.2 Teacher Payroll Processing Day (SGMTRD)

Definition staged in _SUBPROGRAMS (SGMTRD.pf). "Teacher Payroll/Royalty Processing Dates
File", keyed on the processing year/month.

| Field | Type | Business meaning |
|---|---|---|
| SGMYMN | packed(6,0) | Processing Yr/Mth -- CHAIN key |
| SGMPRD | packed(2,0) | Payroll Processing Day -- day of month; payroll period rolls forward when today is at or past this day |
| SGMRYD | packed(2,0) | Royalty Processing Day |

### 3.3 Examiner Fee Source Data (SXM681)

The satellite examiner fee records that SXM681 merges into the batch. SXM681 is not
staged; file name and layout: Unable to determine from source code.

### 3.4 System Control Questions (OPTIONS, via DAT506)

Definition staged in _SUBPROGRAMS (OPTIONS.pf). A question-style control table
(question number, description, status, numeric/alpha values). DAT506 (staged) chains it
and reads the from-year and to-year out of the record layout to validate that the exam
period's year is within range; its message text ("Year MUST be within ... and ...") is
taken from the same record.

### 3.5 Sales Team/Staff Record (TBLSTX, via SGM527)

SGM527 (staged) performs the school-authority check; its change history states the check
reads the sales team/staff file (TBLSTX) only. The TBLSTX definition is not staged;
layout: Unable to determine from source code.

### 3.6 Screen Control (MENUCTL) and Merge Screen (SXM680FM)

MENUCTL (staged) supplies the centered system name and screen name shown at the top of
SCRN1; its chain fail indicator is set but never tested in SXM680. SXM680FM (staged in
this folder) defines SCRN1 (24x80 workstation record with KEEP) and the SCRN2 10x40
confirmation window.

## 4. Relationship Descriptions

- One **Adjustment Batch Header** groups the batch's detail lines (STCPRD-style detail
  files are not touched directly by SXM680; SXM681 performs the merge writing).
- The **Teacher Payroll Processing Day** record for the current month decides whether the
  payroll period shown on the screen is the current month or the next month.
- The **Examiner Fee Source Data** is merged by SXM681 from the exam period into the
  batch's payroll period (behaviour: Unable to determine from source code).
- The **System Control Questions** table supplies the valid year range checked against the
  user-entered exam period.
- The **Sales Team/Staff Record** authorises the user for the batch's school before the
  merge.

## 5. Key Design Notes

1. SXM680 itself never writes to any file: creation is delegated to STC543 and merging to
   SXM681.
2. The batch header is chained (not set/relative reads) on every validation pass; the
   same five-part check runs twice on the Accept path.
3. The exam period is validated by building the first day of its month and reusing the
   generic date (SGM525) and year-range (DAT506) utilities.
4. The +88 arithmetic rolls December to January in the payroll-period calculation.

## 6. Known Gaps and Migration Notes

- SXM681 (merge writer) is not staged; the Examiner Fee Source Data entity is therefore
  undefined.
- TBLSTX (school-authority source inside SGM527) is not staged.
- The SXM680.RPG staged member carries no D-specs; work-field definitions (including the
  school number) are Unable to determine from source code.
- STCPRH, SGMTRD, MENUCTL, OPTIONS, and the utility programs are staged in
  _SUBPROGRAMS.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SXM680 (S699) from staged source |
