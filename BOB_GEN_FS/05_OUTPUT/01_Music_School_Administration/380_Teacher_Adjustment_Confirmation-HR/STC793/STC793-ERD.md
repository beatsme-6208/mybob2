# Teacher Adjustment Confirmation-HR
## Entity Relationship Diagram (Business View) -- Version 2

> **Module:** Teacher Adjustment Confirmation-HR (STC793CL / STC793)
> **Menu:** Music School Administration -- Teacher Payroll
> **Area:** Music School Administration
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** MENUCTL, STCMST, SGMTRD, STCPRH, STCPRDL3, STCPRD, STCLPR
> **Document Standard:** Business View v2 -- entity names show both business term and table name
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

| Entity (Business Name) | Physical File | Library | Role |
|---|---|---|---|
| MenuControl_MENUCTL | MENUCTL | BIBASSRC/SCSRC | Session context -- provides school name for display |
| TeacherMaster_STCMST | STCMST | BIBASSRC/SCSRC | Teacher validation -- checks existence and quit date |
| PayrollProcessingDate_SGMTRD | SGMTRD | BIBASSRC/SCSRC | Payroll period control -- provides processing day for month rollover |
| AdjustmentBatchHeader_STCPRH | STCPRH | BIBASSRC/SCSRC | Payroll batch header -- validates batch existence, type, month, status |
| AdjustmentDetail_STCPRDL3 | STCPRDL3 (logical over STCPRD) | BIBASSRC/SCSRC | Adjustment detail by teacher -- scanned to find approved/confirmed records |
| AdjustmentDetail_STCPRD | STCPRD | BIBASSRC/SCSRC | Adjustment detail by batch -- scanned when searching by batch number only |
| ClassPayroll_STCLPR | STCLPR | BIBASSRC/SCSRC | Class payroll -- used to determine if current month payroll is fully processed |

---

## 2. ERD Diagrams

```mermaid
erDiagram
    TeacherMaster_STCMST {
        int TeacherNumber PK
        string TeacherFirstName
        string TeacherLastName
        int QuitDate
    }

    AdjustmentBatchHeader_STCPRH {
        int BatchNumber PK
        int PayrollMonth FK
        string BatchType
        string BatchStatus
    }

    AdjustmentDetail_STCPRD {
        int BatchNumber PK
        int LineNumber PK
        int TeacherNumber FK
        string ConfirmationFlag
        string PriorConfirmFlag
    }

    PayrollProcessingDate_SGMTRD {
        int PayrollYearMonth PK
        int ProcessingDay
    }

    ClassPayroll_STCLPR {
        int PayrollYearMonth PK
        string ProcessedFlag
    }

    TeacherMaster_STCMST ||--o{ AdjustmentDetail_STCPRD : "teacher has adjustments"
    AdjustmentBatchHeader_STCPRH ||--o{ AdjustmentDetail_STCPRD : "batch contains details"
    PayrollProcessingDate_SGMTRD ||--o{ AdjustmentBatchHeader_STCPRH : "month controls batch validity"
```

---

## 3. Entity Definitions

### 3.1 MenuControl_MENUCTL

**Purpose:** Opened at startup (key=1) to retrieve session control data, specifically the
school name (CTLCTR) used for SCRN1 display.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Session Key | Key=1 | Numeric | PK | Fixed key; always read with key=1 |
| School Name | CTLCTR | Character | -- | Displayed in reverse image at top of SCRN1 |

---

### 3.2 TeacherMaster_STCMST

**Purpose:** Validates that a teacher number exists and retrieves the teacher's quit date
and name fields for display and business rule enforcement.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (key field) | Numeric(5) | PK | Entered by user on SCRN1 |
| First Name | STFNAM | Character(12) | -- | Used by SST508 to build display name |
| Last Name | STLNAM | Character(16) | -- | Used by SST508 to build display name |
| Other Name | STONAM | Character(16) | -- | Used by SST508 to build display name |
| Quit Date | STQDAT | Numeric(8) | -- | If non-zero and <= current date, teacher is blocked |

---

### 3.3 PayrollProcessingDate_SGMTRD

**Purpose:** Provides the day-of-month cutoff for determining whether the current date has
passed the payroll processing date, which triggers advancement to the next payroll month.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payroll Year/Month | (key field = CURYM) | Numeric(6) | PK | YYYYMM; keyed on current year/month |
| Processing Day | SGMPRD | Numeric(2) | -- | Day of month; compared to current day |

---

### 3.4 AdjustmentBatchHeader_STCPRH

**Purpose:** Contains the header record for each payroll adjustment batch. Used to
validate batch existence, type, month, and approval status.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | STPNUM | Numeric(8) | PK | Entered by user; also referenced from STCPRD |
| Payroll Month | STPMTH | Numeric(6) | -- | Must match PYYMM (current payroll month) |
| Batch Type | STPTYP | Character(1) | -- | Must be '2','3','4','5', or '7' |
| Batch Status | STPSTS | Character(1) | -- | Must be 'A' (approved) |

---

### 3.5 AdjustmentDetail_STCPRDL3 / AdjustmentDetail_STCPRD

**Purpose:** Adjustment detail records represent individual pay adjustment lines. STCPRDL3
is a logical file keyed on Teacher Number; STCPRD is the physical file keyed on Batch
Number. Both are scanned to find records meeting the confirmation criteria.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | STPNUM | Numeric(8) | PK (STCPRD) | Links to STCPRH |
| Teacher Number | STCNUM | Numeric(5) | PK (STCPRDL3) | Links to STCMST |
| Prior Confirmation Flag | STPPCF | Character(1) | -- | Blank = eligible for Cmd 02 search |
| HRD Approval Flag | STPAPP | Character(1) | -- | 'A'=approved, 'C'=confirmed, blank=not yet |

---

### 3.6 ClassPayroll_STCLPR

**Purpose:** Used during payroll month determination. If payroll records for the current
month have been fully processed (status 'C'), the payroll month is advanced.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payroll Year/Month | (key field = PYYMM) | Numeric(6) | PK | Scanned to check for processed records |
| Processed Flag | STCPRF | Character(1) | -- | 'C' = processed; triggers month advance |

---

## 4. Relationship Descriptions

### 4.1 TeacherMaster_STCMST --> AdjustmentDetail_STCPRD

- **From:** TeacherMaster_STCMST (Teacher Number)
- **To:** AdjustmentDetail_STCPRD (Teacher Number -- STCNUM)
- **Cardinality:** One-to-many (one teacher may have many adjustment detail records)
- **How enforced:** When batch-only search is used, detail records are read from STCPRD and each STCNUM is validated against STCMST.

### 4.2 AdjustmentBatchHeader_STCPRH --> AdjustmentDetail_STCPRD

- **From:** AdjustmentBatchHeader_STCPRH (Batch Number -- STPNUM)
- **To:** AdjustmentDetail_STCPRD (Batch Number -- STPNUM)
- **Cardinality:** One-to-many (one batch header contains many detail lines)
- **How enforced:** Detail records (STCPRDL3) reference STPNUM, which is validated against STCPRH.

### 4.3 PayrollProcessingDate_SGMTRD --> AdjustmentBatchHeader_STCPRH (indirect)

- **From:** PayrollProcessingDate_SGMTRD (Payroll Year/Month)
- **To:** AdjustmentBatchHeader_STCPRH (Payroll Month)
- **Cardinality:** Indirect control relationship -- the processing date determines the effective payroll month used to filter batches.
- **Status:** Inferred relationship -- requires database-owner validation.

---

## 5. Key Design Notes

1. STCPRDL3 is a logical file over STCPRD keyed on Teacher Number. The program uses a RENAME (KRENAMETCPRDL3) to allow both logical and physical views to be open simultaneously.
2. The payroll month is not simply the current calendar month -- it is calculated based on SGMTRD (processing day) and STCLPR (processed status). This makes the effective payroll month a derived value, not a stored one.
3. All database access in STC793 is read-only. Actual updates are performed by STC794 (un-confirm) and STC795 (confirm), which are not staged.
4. STCPRD is conditionally included in the F-specs (indicator 29010 on the F-spec line), suggesting this file is only used under specific conditions (batch-only search path added August 2019).

---

## 6. Known Gaps and Migration Notes

| Gap | Impact | Recommendation |
|---|---|---|
| STC794 and STC795 not staged | Update logic for confirmation and un-confirmation is unknown | Stage and document STC794/STC795 before migration |
| STCPRD/STCPRDL3 DDL not staged | Full field list is derived from RPG usage only | Obtain DDL from AS/400 before modernisation |
| SGMTRD physical file not staged | Processing date field (SGMPRD) derived from RPG context only | Obtain SGMTRD DDL |
| STCLPR not fully documented | Only STCPRF field observed; other fields unknown | Obtain STCLPR DDL |
| No FK constraints | All relationships are enforced by application code only | Add declarative constraints during modernisation |

---

*End of Entity Relationship Diagram*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC793_Teacher_Adjustment_Confirmation_HRD\*
