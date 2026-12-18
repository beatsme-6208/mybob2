# Merge YMS Examiner Fee To AdjBatch
## Entity Relationship Diagram (Business View)

> **Module:** Merge YMS Examiner Fee To AdjBatch (SXM661CL / SXM661)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** STCPRH, SGMTRD, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Payroll Transaction Header | STCPRH | Batch Number | The teacher payroll adjustment batch the examiner fees are merged into; validated on status, period, school authority, and type |
| Payroll Processing Dates | SGMTRD | Processing Yr/Mth | Per-month payroll/royalty processing day; drives computation of the target payroll period |
| Menu Control | MENUCTL | (control record) | Standard menu-control fields referenced by the screen |

---

## 2. ERD Diagrams

### Figure 4 -- Business Entity Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    PAYROLL_PROCESSING_DATES ||--o{ PAYROLL_TRANSACTION_HEADER : "defines period for"
    PAYROLL_TRANSACTION_HEADER ||--o{ EXAM_FEE_PAY_RECORDS : "receives merge of"
    PAYROLL_TRANSACTION_HEADER {
        string BatchNumber PK
        string SchoolNumber
        string PayrollMonth
        decimal BatchAmount
        string TransactionType
        string TransactionStatus
        string CreatedDate
        string ApprovedDate
        string ProcessedDate
    }
    PAYROLL_PROCESSING_DATES {
        string ProcessingYearMonth PK
        string PayrollProcessingDay
        string RoyaltyProcessingDay
        string Description
    }
    EXAM_FEE_PAY_RECORDS {
        string SchoolNumber
        string ExamPeriod
        string TargetPayrollBatch
        decimal Amount
    }
```

Note: EXAM_FEE_PAY_RECORDS is a business view of the records written by the companion merge processor SXM662. Its physical structure and behaviour are not in the staged source: Unable to determine from source code.

---

## 3. Entity Definitions

### 3.1 Payroll Transaction Header (STCPRH)

Teacher payroll batch header -- unique key on Batch Number. This module reads it to validate the selected batch.

| Field | Type | Business meaning |
|---|---|---|
| Batch Number (STPNUM) | 8-digit number, PK | Teacher payroll batch number |
| School Number (STRNUM) | 3-digit number | Store/school the batch belongs to |
| Payroll Month (STPMTH) | 6-digit number | Payroll period of the batch, YYYYMM |
| Batch Amount (STPBAM) | 9,2 decimal | Total amount of the payroll batch |
| Transaction Type (STPTYP) | 1 character | Payroll transaction type; '3' = Examiner Fee |
| Transaction Status (STPSTS) | 1 character | 'N' = new/unapproved; other values = approved/processed |
| Created Date/Time/By | 8 + 6 + 5 | Creation stamp |
| Approved Date/Time/By | 8 + 6 + 5 | Approval stamp |
| Processed Date/Time/By | 8 + 6 + 5 | Processing stamp |

### 3.2 Payroll Processing Dates (SGMTRD)

Per-month processing calendar, keyed on Processing Yr/Mth.

| Field | Type | Business meaning |
|---|---|---|
| Processing Yr/Mth (SGMYMN) | 6-digit number, PK | Year/month the dates apply to |
| Payroll Processing Day (SGMPRD) | 2-digit number | Day of month the payroll is processed |
| Royalty Processing Day (SGMRYD) | 2-digit number | Day of month royalties are processed |
| Description (SGMDSC) | 60 characters | Free-text description |
| Creation / Update stamps | date/time/user | Audit fields |

### 3.3 Menu Control (MENUCTL)

Standard menu-control record shared by all menu screens. Referenced by the screen for control fields; no module-specific fields.

| Field | Type | Business meaning |
|---|---|---|
| Menu control fields | per MENUCTL definition | Standard control record referenced by the display file |

---

## 4. Relationship Descriptions

- **PAYROLL_PROCESSING_DATES -> PAYROLL_TRANSACTION_HEADER:** each processing-date month defines whether the current day has passed the payroll processing day, which selects the target payroll period that a new/selected adjustment batch must belong to.
- **PAYROLL_TRANSACTION_HEADER -> EXAM_FEE_PAY_RECORDS:** the merge processor (SXM662) attaches YMS examiner fee pay records for the chosen exam period to the selected adjustment batch. Cardinality: one batch header receives many fee records (structure of the fee records: Unable to determine from source code -- SXM662 not staged).

---

## 5. Key Design Notes

- STCPRH is accessed by CHAIN on the batch number only; no other key use in this module.
- SGMTRD is accessed by CHAIN on the current month (YYYYMM of the system date).
- The batch header's School Number is reused for the in-session authority check (SGM527), not re-entered by the user.
- The screen (SXM661FM) offers two inputs: Payroll Batch Number and Exam Period (YYYYMM); the target Teacher Payroll Yr/Mth is display-only.

---

## 6. Known Gaps and Migration Notes

- SXM662 (merge processor) is not staged -- the fee-record entity is inferred from the call parameters (school number, target payroll period, exam period, batch number) and cannot be detailed. Unable to determine from source code.
- STC543/STC544 (batch creation / search) own further files not described here; they are shared utilities documented in their own modules.
- Migration: the status/type/period/authority checks are the integrity controls protecting the payroll batch and must be re-implemented exactly.

---

## Diagram File Index

| Figure | File | Source in this doc |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | Section 2, Figure 4 mermaid block (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD from staged sources SXM661.RPG, SXM661CL.CLP, SXM661FM.DSPF, SGMTRD.pf, STCPRH.pf |