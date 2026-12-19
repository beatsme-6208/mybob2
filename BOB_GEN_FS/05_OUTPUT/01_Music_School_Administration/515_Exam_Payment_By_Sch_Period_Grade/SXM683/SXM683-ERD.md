# Exam Payment By Sch/Period/Grade
## Entity Relationship Diagram (Business View)

> **Module:** Exam Payment By Sch/Period/Grade (SXM683CL / SXM683 / SXM684JQ / SXM684)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SPMPYHL7, SPMPYD, TBLSTR, MENUPRF, SGMEXML1, SGMGRD, SGMEXM, SSTMSX, SPMPAY, SPMPYHL3, WRKDLC, WRKDPT, WRKSRY, WRKSRS, MENUCTL; printers SXM684RP (SCS 132), SXM684R2 (SCS 180)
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

The panel (SXM683) validates the school against the school table and the user's
authorisation, and the exam code against the exam master, then writes the
selections to two temporary work file members (WRKDLC schools, WRKDPT exams).
The batch job (SXM684) expands "all" selections (authorised schools via SGM527,
all exams), scans the receipt header file (SPMPYHL7) in terminal-plus-receipt
order, and for each qualifying receipt reads its detail lines (SPMPYD). Exam
lines are checked against the grade master (SGMGRD) and the exam selection
member, and staged into WRKSRY. The summary report aggregates WRKSRY into WRKSRS
(per school, exam-grade number, grade number) and prints to SXM684RP; the detail
report prints WRKSRY to SXM684R2, resolving payer names from the student master
(SSTMSX) or the payment master (SPMPAY) and receipt dates from the receipt log
(SPMPYHL3). No permanent database records are written; all writes go to the four
temporary work file members, which are deleted after the run.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Receipt Header | SPMPYHL7 | SCSRC | Terminal + receipt number (sequential) | Outer scan: date, school, amount, status |
| Receipt Detail | SPMPYD | SCSRC | Terminal + receipt number (positioned) | Exam lines: grade, amounts, refunds |
| School Table | TBLSTR | SCSRC | School number (chain) | School validation, names, "all authorised" expansion |
| User Profile | MENUPRF | CTLSRC (inferred) | User ID (chain) | Authorisation key (MENUSR) |
| Exam Master | SGMEXML1 | SCSRC | Exam code (chain); exam number (usage) | Exam validation, "all exams" expansion |
| Grade Master | SGMGRD | SCSRC | Grade number (chain) | Grade exists check, grade name/description |
| Exam | SGMEXM | SCSRC | Exam number (chain) | Account-reference check (zero on hit) |
| Student Master | SSTMSX | SCSRC | Student number (chain) | Payer name when student type |
| Payment Master | SPMPAY | SCSRC | Account number (chain) | Payer name when account holder |
| Receipt Log | SPMPYHL3 | SCSRC | Log number (chain) | Receipt date source |
| School Selection Work File | WRKDLC | SCSRC (work file) | School number (chain, usage) | Temporary per-run school selection |
| Exam Selection Work File | WRKDPT | SCSRC (work file) | Exam number (chain, usage) | Temporary per-run exam selection |
| Detail Stage Work File | WRKSRY | SCSRC (work file) | School + exam-grade number + grade number (usage) | Staged receipt lines for the run |
| Summary Stage Work File | WRKSRS | SCSRC (work file) | School + exam-grade number + grade number (chain) | Aggregated totals for the summary |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Report centre title |
| Summary Listing | SXM684RP (printer) | -- | -- | Staged companion; SCS 132-column report |
| Detail Listing | SXM684R2 (printer) | -- | -- | Staged companion; SCS 180-column report |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata block,
> the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Receipts, Selections, Staging, Listings

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL {
        numeric SchoolNumber PK
        string SchoolName
        string SchoolShortName
    }
    USER_PROFILE {
        string UserId PK
        string AuthorisationKey
    }
    EXAM_MASTER {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
    }
    GRADE_MASTER {
        numeric GradeNumber PK
        numeric ExamNumber FK
        string GradeName
        string GradeDescription
    }
    RECEIPT_HEADER {
        numeric Terminal PK
        numeric ReceiptNumber PK
        date HeaderDate
        numeric SchoolNumber FK
        decimal Amount
        char Status
        numeric CheckNumber
        numeric LogNumber
    }
    RECEIPT_DETAIL {
        numeric Terminal FK
        numeric ReceiptNumber FK
        char LineType
        numeric YearMonth
        numeric GradeNumber FK
        decimal Quantity
        decimal Amount
        decimal GSTAmount
        decimal RefundAmount
        decimal RefundGST
    }
    STUDENT {
        numeric StudentNumber PK
        string StudentName
    }
    PAYER_ACCOUNT {
        numeric AccountNumber PK
        string HolderFirstName
        string HolderMiddleInitial
    }
    RECEIPT_LOG {
        numeric LogNumber PK
        date HeaderDate
    }
    SCHOOL_SELECTION {
        numeric SchoolNumber FK
    }
    EXAM_SELECTION {
        numeric ExamNumber FK
        numeric DeptRangeFrom
        numeric DeptRangeTo
        numeric ClassRangeFrom
        numeric ClassRangeTo
    }
    DETAIL_STAGE {
        numeric SchoolNumber FK
        numeric ExamGradeNumber
        numeric GradeNumber
        decimal ExtendedItem
        decimal ExtendedGST
        decimal ExtendedRefund
        numeric PayerNumber
        char PayerType
        numeric ReceiptNumber
    }
    SUMMARY_STAGE {
        numeric SchoolNumber FK
        numeric ExamGradeNumber
        numeric GradeNumber
        decimal ItemTotal
        decimal GSTTotal
    }
    SUMMARY_LISTING {
        string ExamGradeCode
        numeric ExamGradeNumber
        string GradeDescription
        decimal ItemAmount
        decimal GSTAmount
        decimal TotalAmount
    }
    DETAIL_LISTING {
        numeric Sequence
        string ExamGradeCode
        string PayerName
        date ReceiptDate
        decimal ItemAmount
        decimal GSTAmount
        decimal TotalAmount
        decimal RefundAmount
    }
    USER_PROFILE }o--o{ SCHOOL : "authorises schools"
    SCHOOL ||--o{ RECEIPT_HEADER : "has receipts"
    RECEIPT_HEADER ||--o{ RECEIPT_DETAIL : "has lines"
    EXAM_MASTER ||--o{ GRADE_MASTER : "has grades"
    GRADE_MASTER ||--o{ RECEIPT_DETAIL : "grade of exam lines"
    RECEIPT_HEADER |o--o| RECEIPT_LOG : "optional log"
    STUDENT ||--o{ RECEIPT_DETAIL : "payer when student"
    PAYER_ACCOUNT ||--o{ RECEIPT_DETAIL : "payer otherwise"
    SCHOOL ||--o| SCHOOL_SELECTION : "selected for this run"
    EXAM_MASTER ||--o| EXAM_SELECTION : "selected for this run"
    SCHOOL_SELECTION ||--o{ DETAIL_STAGE : "schools kept"
    EXAM_SELECTION ||--o{ DETAIL_STAGE : "exams kept"
    DETAIL_STAGE }o--|| SUMMARY_STAGE : "aggregated per school and grade"
    DETAIL_STAGE ||--o{ DETAIL_LISTING : "prints one line each"
    SUMMARY_STAGE ||--o{ SUMMARY_LISTING : "prints one aggregate line each"
```

> **Rendering note:** keys are inferred from the RPG SETLL/READE/CHAIN usage because
> the physical file definitions are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 Receipt Header (SPMPYHL7)

**Purpose:** Receipt header records, scanned sequentially in terminal-plus-receipt
number order. Provides the receipt date, school, amount (negative = refund
receipt), status, check number and log number.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Terminal | SPHTRM | Numeric (inferred) | PK part 1 | Key with receipt number |
| Receipt Number | SPHNUM | Numeric (inferred) | PK part 2 | Key with terminal |
| Header Date | SPHDAT | Date 8 (YYYYMMDD, inferred) | -- | Receipt date-range filter; source of the receipt year-month |
| School | STNNUM | Numeric 3 (inferred) | -- | Chained to the school selection member |
| Amount | SPHAMT | Numeric (inferred) | -- | Negative = refund receipt, skipped |
| Status | SPTSTS | Character 1 (inferred) | -- | '3' + zero check + zero log enables the year-month |
| Check Number | SPHCDO | Numeric (inferred) | -- | Must be zero for the year-month rule |
| Log Number | SPHLOG | Numeric (inferred) | -- | Carried to the staged line (SCLNUM) |
| Source | SPHSRC | Numeric (inferred) | -- | Carried to the staged line as the payer number (SGBNUM) |

### 3.2 Receipt Detail (SPMPYD)

**Purpose:** Receipt detail lines, read positioned at the header's terminal +
receipt number. Only exam lines (type 'E') with a known grade and a selected exam
are staged.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Terminal / Receipt Number | (key = SPHTRM + SPHNUM) | Numeric (inferred) | PK (inferred) | From the header row |
| Line Type | SPDTYP | Character 1 (inferred) | -- | 'E' = exam line, the only type staged |
| Year Month | SPDYMN | Numeric 6 (inferred) | -- | Printed as the line year-month (SPAIYM) |
| Grade Number | SPDNUM | Numeric 6 (inferred) | -- | Chained to the grade master |
| Quantity | SPDQTY | Numeric (inferred) | -- | Multiplier for the extended amounts |
| Amount / GST | SPDAMT / SPDGST | Numeric (inferred) | -- | Item and GST bases |
| Refund Amount / GST | SPRFAM / SPRFGS | Numeric (inferred) | -- | Deducted from item/GST; refund = sum of both |
| Student Type | STTYPE | Numeric (inferred) | -- | > 0 -> payer resolved from the student master |

### 3.3 School Table (TBLSTR)

**Purpose:** School register. Chained by the panel for the keyed school
(existence + name); read sequentially by the batch job to expand "all authorised
schools" (each row checked with SGM527); chained again at print time for the
short/full name.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3 (inferred) | Chain key (inferred) | Screen field WTRNUM |
| School Name | STRNAM | Character 30 (inferred) | -- | Displayed on the screen and in the headers |
| School Short Name | STSHRT | Character (inferred) | -- | Chained at print time (not shown in the staged printers) |

### 3.4 User Profile (MENUPRF)

**Purpose:** User profile. Chained by user ID at panel start and in the batch
job; supplies the authorisation key (MENUSR, zero when the user row is missing).
The key drives SGM527 school authorisation checks.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User ID | (chain key, from SDS 254:263) | Character 10 (inferred) | Chain key | Running user |
| Authorisation Key | MENUSR | Character 50 (inferred) | -- | Passed to SGM527 as QNUSR# |

### 3.5 Exam Master (SGMEXML1)

**Purpose:** Register of examinations. Chained by the panel by exam code for
validation; read sequentially by the batch job to expand "all exams".

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Code | WXMSNM / SXMNUM (usage) | Character 8 | PK (inferred) | Keyed on the screen or returned by the multi selection |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Written to the exam selection member; matches the detail line's exam |
| Exam Name | SXMNAM | Character 40 (inferred) | -- | Displayed on the screen |

### 3.6 Grade Master (SGMGRD)

**Purpose:** Grade register. Chained by the detail line's grade number: a miss
skips the line; on a hit the grade name and description are printed and the
grade's exam number (SXMNUM) is tested against the exam selection.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SPDNUM / SGUNUM (usage) | Numeric 6 (inferred) | Chain key (inferred) | From the detail line |
| Exam Number | SXMNUM | Numeric 6 (inferred) | -- | Chained to the exam selection member |
| Grade Name | SXMGNM | Character 8 (inferred) | -- | Printed as the exam grade code |
| Grade Description | SXMGDS | Character 40 (inferred) | -- | Printed in the description column |

### 3.7 Exam (SGMEXM)

**Purpose:** Exam file (the panel's exam master is opened as SGMEXM renamed).
Chained in the batch job by the line's exam number; on a hit the printed account
reference is set to zero, on a miss it is blank.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM (usage) | Numeric 6 (inferred) | Chain key (inferred) | From the staged line |

### 3.8 Student Master (SSTMSX)

**Purpose:** Student register. Chained by the payer number when the receipt
carries a student type; supplies the student name.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | STNUMB (usage) | Numeric 8 (inferred) | Chain key (inferred) | From the staged line (SGBNUM) |
| Student Name | SSNAME | Character 26 (inferred) | -- | Printed as the payer name (type '1') |

### 3.9 Payment Master (SPMPAY)

**Purpose:** Payment/account register. Chained by the payer number when the
receipt does not carry a student type; supplies the holder's name parts
(first name and middle initial concatenated).

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Account Number | STNUMB (usage) | Numeric 8 (inferred) | Chain key (inferred) | From the staged line (SGBNUM) |
| Holder Name Parts | SPFRSM / SPMMIM | Character (inferred) | -- | Concatenated to the printed payer name (type '0') |

### 3.10 Receipt Log (SPMPYHL3)

**Purpose:** Receipt log. Chained by the line's log number (SCLNUM = the
header's log number); on a hit the printed receipt date is the log's header
date; on a miss the date falls back to the first day of the receipt year-month.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Log Number | SCLNUM (usage) | Numeric 8 (inferred) | Chain key (inferred) | From the staged line |
| Header Date | SPHDAT | Date 8 (YYYYMMDD, inferred) | -- | Printed receipt date |

### 3.11 School Selection Work File (WRKDLC)

**Purpose:** Temporary per-run staging of the selected schools. The panel writes
the keyed school (single mode); the batch job adds every authorised school when
the flag is 'N'. The batch job chains it by school number to keep or skip a
receipt.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | WSTORE / STRNUM (usage) | Numeric 3 (inferred) | Chain key (inferred) | From the school table |

### 3.12 Exam Selection Work File (WRKDPT)

**Purpose:** Temporary per-run staging of the selected exams. The panel writes
the keyed exam (single mode); the batch job adds every exam when the flag is 'N'.
The batch job chains it by exam number to keep or skip a detail line. Note: the
panel's F-spec declares WRKDPT input-only although it writes records (see the FS
Technical Observations).

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | ASNUM | Numeric 6 (inferred) | Chain key (inferred) | From the exam master |
| Dept Range From / To | IDEPT / ISDEPT | Numeric (inferred) | -- | Zeroed = "all" |
| Class Range From / To | ICLAS / ISCLAS | Numeric (inferred) | -- | Zeroed = "all" |

### 3.13 Detail Stage Work File (WRKSRY)

**Purpose:** Temporary per-run staging of qualifying receipt lines. One record
per staged line: school, exam-grade number (the exam number), grade number,
payer number/type, receipt log number, year-month, extended item/GST/refund
amounts. Read twice: for the summary aggregation and for the detail print.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School | STRNUM | Numeric 3 (inferred) | Usage key 1 | From the receipt header |
| Exam-Grade Number | SGCNUM | Numeric 6 (inferred) | Usage key 2 | The exam number (since 14/03/2016) |
| Grade Number | SGUNUM | Numeric 6 (inferred) | Usage key 3 | From the detail line |
| Payer Number | SGBNUM | Numeric 8 (inferred) | -- | From the header source |
| Payer Type Basis | SPTRPP | Numeric (inferred) | -- | Student type from the detail line |
| Receipt Log Number | SCLNUM | Numeric 8 (inferred) | -- | From the header log number |
| Year Month | SPAIYM | Numeric 6 (inferred) | -- | From the detail line |
| Extended Item / GST / Refund | SPRCAM / SPRTAM / SPARAM | Numeric (inferred) | -- | Quantity-scaled amounts |

### 3.14 Summary Stage Work File (WRKSRS)

**Purpose:** Temporary per-run aggregates of WRKSRY keyed by school, exam-grade
number and grade number: accumulated item (SPRCAX) and GST (SPRTAX) totals; the
printed total is item plus GST.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School | STRNUX | Numeric 3 (inferred) | Chain key 1 | From the staged line |
| Exam-Grade Number | SGCNUX | Numeric 6 (inferred) | Chain key 2 | From the staged line |
| Grade Number | SGUNUX | Numeric 6 (inferred) | Chain key 3 | From the staged line |
| Item / GST Total | SPRCAX / SPRTAX | Numeric (inferred) | -- | Accumulated extended amounts |

### 3.15 System Control (MENUCTL)

**Purpose:** Centre title for the report headers. Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Centre Title | CTLCTR | Character 40 | Report header (both printers) |

### 3.16 Summary Listing (SXM684RP)

**Purpose:** Staged companion printer file (SCS, 132 columns, "Examination
Receipt Summary Listing"). HHDR: program name, centre title, date, user,
"School Examination Receipt Summary-Listing", time, page, school number and name
(the "From/To" and "For Exam Period" lines are present but disabled). HHDR3:
column labels (Exam Grade, Item Number, Description, GL Reference, Item Amount,
GST Amount, Total Amount). HDETL1: exam grade code, exam-grade number, grade
description, account reference, item amount, GST amount, total amount. HSUBTOT:
"School Sub-Total.......:". HPGTOT: "Grand Total............:" with a double rule.

### 3.17 Detail Listing (SXM684R2)

**Purpose:** Staged companion printer file (SCS, 180 columns at 12 CPI, "Exam
Payment Details By Exam Grade"). DHDR: program name, centre title, date, user,
"School Examination Receipt Detail -Listing", time, page, school number and name
(the "From/To" and "For Exam Period" lines are present but disabled). DHDR3:
column labels (Seq#, Exam Grade, Number, Description, Payer Number, Type, Name,
Receipt Number, Date, Yr/Mth, Item Amount, GST Amount, Total Amount,
Refund/Bounce). DDETL1: receipt date, year-month, item, GST, total and refund
amounts, sequence, exam-grade number, exam grade code, grade description, payer
number, payer type, payer name, receipt number. DSUBTOT: "School Sub-Total :".
DPGTOT: "Grand Total :" with a double rule.

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | User Profile | School Table | MENUPRF -> TBLSTR | Many-to-many (authorisation), read-only | Confirmed (usage) | The user's authorisation key (MENUSR) is checked per school by SGM527, on the screen and in the "all authorised" expansion. |
| R-002 | School Table | Receipt Header | TBLSTR -> SPMPYHL7 | One-to-many, read-only | Confirmed (usage) | Receipts carry the school number; the selection chain keeps or skips the receipt. |
| R-003 | Receipt Header | Receipt Detail | SPMPYHL7 -> SPMPYD | One-to-many, read-only | Confirmed (usage) | Detail lines are read positioned at the header's terminal + receipt number. |
| R-004 | Grade Master | Receipt Detail | SGMGRD <- SPMPYD | Many-to-one, read-only | Confirmed (usage) | Each exam line's grade number must exist; the grade supplies the name, description and the exam number. |
| R-005 | Exam Master | Grade Master | SGMEXML1 -> SGMGRD | One-to-many, read-only | Confirmed (usage) | The grade's exam number is the link to the exam selection. |
| R-006 | Receipt Header | Receipt Log | SPMPYHL7 -> SPMPYHL3 | One-to-one (optional), read-only | Confirmed (usage) | When the log number is non-zero, the log's header date is the printed receipt date. |
| R-007 | Student / Payment Master | Receipt Detail | SSTMSX / SPMPAY <- SPMPYD | One-to-many, read-only | Confirmed (usage) | Payer name resolution: student when a student type is carried, otherwise the account holder. |
| R-008 | School / Exam Selection | Detail Stage | WRKDLC / WRKDPT -> WRKSRY | Control flow | Confirmed | Schools and exams not in the selection members are skipped before staging. |
| R-009 | Detail Stage | Summary Stage | WRKSRY -> WRKSRS | Many-to-one (aggregation) | Confirmed | Lines are accumulated per school, exam-grade number and grade number. |
| R-010 | Detail Stage / Summary Stage | Listings | WRKSRY/WRKSRS -> SXM684R2/SXM684RP | Control flow | Confirmed | Staged lines print to the detail listing; aggregates print to the summary listing. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Per-run staging via shared member name | One member name (MBRGET) is added to all four work files; the interactive job creates WRKDLC/WRKDPT, the batch job adds the same name to WRKSRY/WRKSRS, re-ADDMBRs the existing two, and deletes all four afterwards. |
| "All" expansions happen in the batch job | "All authorised schools" is expanded in the batch job against the running user's authorisation (not at screen time); "all exams" is expanded from the exam master. |
| Two-phase staging then two independent reports | All qualifying lines are staged once (WRKSRY); the summary aggregates them into WRKSRS; each report reads the stage independently, so both can run in one batch run. |
| Refunds handled at line level | Refund receipts (negative header amount) are skipped as receipts; their line-level refunds reduce the item/GST of the original receipt's lines and surface as the refund column. |
| No permanent data changes | The only writes are to the four temporary work file members, all removed after the run. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | All database and work file layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| No database-level referential integrity | R-001..R-007 are application-enforced. | Data integrity risk |
| Multi-exam selection path not staged | SXM566 (Cmd03) is absent; how multi exam selections reach WRKDPT cannot be confirmed. | Business-rule risk in reimplementation |
| WRKDPT access inconsistency | The panel's F-spec declares WRKDPT input-only although it writes records. | Compilation/behaviour question in reimplementation |
| Receipt date fallback | Lines from receipts that do not meet the status rule carry a zero year-month (printed 01/00/0000). | Data-quality risk |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: receipts, selections, staging and listings (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM683/SXM684 (module S515) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM683 ERD -- Business View v2.0, module S515.*
