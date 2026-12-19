# Examination Fee Enquiry
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Module:** Examination Fee Enquiry (SXM517CL / SXM517)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SGMGRDL1, SGMEXF, OPTIONS, INVDAT, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

---

## 1. Entity Overview

| Business Entity | Physical File | Key (as used) | Role in this module |
|---|---|---|---|
| Exam Grade | SGMGRDL1 | Exam Grade Code | The list of exam grades the user can search; positions the search |
| Exam Fee Record | SGMEXF | Exam Number | The fee records shown on the subfile (start/end date, fee components, GST flag, status) |
| System Options | OPTIONS | Option key 7503 | Holds the GST control code (CTLQAL) |
| Date Change Table | INVDAT | Record 1 | Current date and century for the GST lookup |
| System Control | MENUCTL | Control key (record 1) | System name for the header and command line |

## 2. ERD Diagram

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE ||--o{ EXAM_FEE_RECORD : "grade has"
    EXAM_FEE_RECORD }o--|| SYSTEM_OPTIONS : "GST code from"
    SYSTEM_OPTIONS ||--|| DATE_CHANGE_TABLE : "rate looked up with"
    SYSTEM_CONTROL ||--|| APPLICATION_SCREEN : "labels"

    EXAM_GRADE {
        string ExamGradeCode "Grade code entered on screen"
        int ExamNumber "Exam number, links to fee records"
        string ExamDescription "Exam description shown per line"
    }
    EXAM_FEE_RECORD {
        int ExamNumber "Exam number (key)"
        int ExamStartDate "Exam/fee start date, YMD"
        int ExamEndDate "Exam/fee end date, YMD, zero means open"
        decimal ExamFee "Exam fee component"
        decimal FacilitatorFee "Facilitator fee component"
        decimal MissingFee "Missing fee component"
        decimal ReCollectionFee "Exam fee re-collection component"
        string GSTInclusiveFlag "N or blank means add GST, Y or A means fee is inclusive"
        string RecordStatus "A active, I inactive"
    }
    SYSTEM_OPTIONS {
        int OptionKey "7503, GST control option"
        string GSTControlCode "CTLQAL, the VAT control code"
    }
    DATE_CHANGE_TABLE {
        int CurrentDate "System date with century"
    }
    APPLICATION_SCREEN {
        string ScreenLabel "Examination Fee Enquiry"
    }
```

## 3. Entity Definitions

### 3.1 Exam Grade (SGMGRDL1)

The physical file definition is not staged; the fields below are the business
meaning of the fields used by the program and display file.

| Field | Type | Business meaning |
|---|---|---|
| Exam Grade Code (GRDCDE) | 8-char | Grade code entered on screen; the CHAIN/SETLL key |
| Exam Number (SXMGNU) | 6-digit | The exam number; links the grade to its fee records |
| Exam Description (SXMGDS) | 33-char | Exam description shown on each subfile line |

The exam grade code is the key used by the search (CHAIN then SETLL).
Whether this file is a per-user list keyed partly on the user number is not
provable from the staged source (see Known Gaps).

### 3.2 Exam Fee Record (SGMEXF)

The physical file definition is not staged; the fields below are the business
meaning of the fields used by the program and display file.

| Field | Type | Business meaning |
|---|---|---|
| Exam Number (SXMGNU) | 6-digit | Key; links the fee record to its exam grade |
| Exam Start Date (SXEEDT) | 8-digit | Exam/fee start date (YYYYMMDD; shown DDMMYYYY) |
| Exam End Date (SXENDT) | 8-digit | Exam/fee end date (YYYYMMDD; zero means open-ended; shown DDMMYYYY) |
| Exam Fee (SXEEXM) | decimal | Exam fee component |
| Facilitator Fee (SXEFAC) | decimal | Facilitator fee component |
| Missing Fee (SXEMIS) | decimal | Missing fee component |
| Re-collection Fee (SXEEXR) | decimal | Exam fee re-collection component |
| GST Inclusive Flag (SXEGST) | 1-char | N or blank: add GST to the displayed fee; Y or A: fee is GST-inclusive (added 19/03/2008) |
| Record Status (SXESTS) | 1-char | A = active, I = inactive (added 19/03/2008) |

### 3.3 System Options (OPTIONS)

Shared control options file. Key 7503 holds the GST control code (CTLQAL);
if absent the VAT code used for the GST lookup is blank.

| Field | Type | Business meaning |
|---|---|---|
| Option Key | 4-digit | 7503 = GST control option |
| GST Control Code (CTLQAL) | 2-char | VAT control code passed to the GST lookup |

### 3.4 Date Change Table (INVDAT)

| Field | Type | Business meaning |
|---|---|---|
| Record 1 key | 1-digit | Key 1 |
| Current Date (DATCUR) | 6-digit | System date (YMD) used for the GST lookup |
| Current Century (DATCEN) | 2-digit | Century (YMD-CENTRY) used for the GST lookup |

### 3.5 System Control (MENUCTL)

Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40-char | System name |
| CTLCTR | 40-char | System name, centred (displayed in the header) |
| CTLSCR | 78-char | Screen control text (displayed on the command line) |

## 4. Relationship Descriptions

- **EXAM_GRADE ||--o{ EXAM_FEE_RECORD ("grade has")**: each exam grade carries
  an exam number; all fee records for that exam number form the list shown on
  the subfile (SETLL SGMEXF by exam number).
- **EXAM_FEE_RECORD }o--|| SYSTEM_OPTIONS ("GST code from")** and
  **SYSTEM_OPTIONS ||--|| DATE_CHANGE_TABLE ("rate looked up with")**: the GST
  control code from OPTIONS key 7503 and the current date/century from
  INVDAT are passed to the GST utility to obtain the rate applied to
  non-GST-inclusive fee records.
- **SYSTEM_CONTROL ||--|| APPLICATION_SCREEN ("labels")**: record 1 of the
  system control file provides the header name and command-line text.

## 5. Key Design Notes

- The displayed fee is derived per record, not stored: the sum of four fee
  components, plus GST when the record's GST-inclusive flag is N or blank.
- "Ended" is derived from the exam end date (non-zero and before the system
  date) rather than stored; it drives both the status filter and the line
  attributes.
- The module is read-only against every file.
- The education user number passed by the CLP is declared in the entry list
  but not referenced in the staged RPG; any per-user scoping of the exam
  grade list would have to happen inside SGMGRDL1, which is not provable from
  the staged source.

## 6. Known Gaps and Migration Notes

- SGMEXF and SGMGRDL1 definitions are not staged; field names, types and keys
  are from the RPG/DSPF usage.
- The full key structure of SGMGRDL1 (whether it includes a user number) is
  not provable from the staged source.
- The content of OPTIONS key 7503 and of the GST tables behind GETGST is not
  staged.
- Migration: the grade/fee structure maps to two related tables
  (exam_grade, exam_fee_record with exam_number as foreign key); the per-line
  fee derivation becomes a SQL expression or a stored computed column; the
  status filter becomes WHERE record_status / end-date predicates.

## Diagram File Index

| Figure | File | Status | Mermaid source location |
|---|---|---|---|
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 2 of this document |

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation generated from staged source (SXM517.RPG, SXM517CL.CLP, SXM517FM.DSPF; MENUCTL.pf definition) for S565 |
