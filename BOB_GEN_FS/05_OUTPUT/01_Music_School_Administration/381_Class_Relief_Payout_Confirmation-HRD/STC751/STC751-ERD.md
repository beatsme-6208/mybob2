# Class Relief Payout Confirmation-HRD
## Entity Relationship Diagram (Business View) -- Version 2

> **Module:** Class Relief Payout Confirmation-HRD (STC751CL / STC751)
> **Menu:** Music School Administration -- Teacher Payroll / Class Relief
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
| MenuControl_MENUCTL | MENUCTL | BIBASSRC/SCSRC | Session context |
| TeacherMaster_STCMST | STCMST | BIBASSRC/SCSRC | Teacher validation -- existence and quit date |
| PayrollProcessingDate_SGMTRD | SGMTRD | BIBASSRC/SCSRC | Payroll period control -- processing day for month rollover |
| AdjustmentBatchHeader_STCPRH | STCPRH | BIBASSRC/SCSRC | Batch header -- validates type (1 or 6), month, status |
| ClassReliefDetail_STCPRDL3 | STCPRDL3 (logical over STCPRD) | BIBASSRC/SCSRC | Class relief detail by teacher -- scanned for confirm/un-confirm eligibility |
| ClassReliefDetail_STCPRD | STCPRD | BIBASSRC/SCSRC | Class relief detail by batch -- scanned for batch-only search |
| ClassPayroll_STCLPR | STCLPR | BIBASSRC/SCSRC | Class payroll -- checks if current month is fully processed |

---

## 2. ERD Diagrams

```mermaid
erDiagram
    TeacherMaster_STCMST {
        int TeacherNumber PK
        string FirstName
        string LastName
        int QuitDate
    }

    AdjustmentBatchHeader_STCPRH {
        int BatchNumber PK
        int PayrollMonth
        string BatchType
        string BatchStatus
    }

    ClassReliefDetail_STCPRD {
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

    TeacherMaster_STCMST ||--o{ ClassReliefDetail_STCPRD : "teacher has relief records"
    AdjustmentBatchHeader_STCPRH ||--o{ ClassReliefDetail_STCPRD : "batch contains details"
    PayrollProcessingDate_SGMTRD ||--o{ AdjustmentBatchHeader_STCPRH : "month controls batch validity"
```

---

## 3. Entity Definitions

### 3.1 MenuControl_MENUCTL

**Purpose:** Read at startup (key=1) for session context (school name display).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Session Key | Key=1 | Numeric | PK | Fixed |
| School Name | CTLCTR | Character | -- | Displayed in reverse image on SCRN1 |

---

### 3.2 TeacherMaster_STCMST

**Purpose:** Validates teacher existence and retrieves quit date and name fields.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (key) | Numeric(5) | PK | Entered by user on SCRN1 |
| First Name | STFNAM | Character(12) | -- | Used by SST508 |
| Last Name | STLNAM | Character(16) | -- | Used by SST508 |
| Other Name | STONAM | Character(16) | -- | Used by SST508 |
| Quit Date | STQDAT | Numeric(8) | -- | If <= current date, teacher blocked |

---

### 3.3 PayrollProcessingDate_SGMTRD

**Purpose:** Provides the day-of-month cutoff for payroll month rollover.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payroll Year/Month | (key = CURYM) | Numeric(6) | PK | YYYYMM |
| Processing Day | SGMPRD | Numeric(2) | -- | Day of month for rollover |

---

### 3.4 AdjustmentBatchHeader_STCPRH

**Purpose:** Batch header validation -- type must be 1 (Class Relief) or 6 (Student Leave Application).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | STPNUM | Numeric(8) | PK | Entered by user |
| Payroll Month | STPMTH | Numeric(6) | -- | Must match PYYMM |
| Batch Type | STPTYP | Character(1) | -- | Must be '1' or '6' |
| Batch Status | STPSTS | Character(1) | -- | Must be 'A' |

---

### 3.5 ClassReliefDetail_STCPRDL3 / ClassReliefDetail_STCPRD

**Purpose:** Class relief detail records. STCPRDL3 is a logical file keyed on Teacher Number; STCPRD is the physical file keyed on Batch Number. Both share the same underlying data.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | STPNUM | Numeric(8) | PK (STCPRD) | Links to STCPRH |
| Teacher Number | STCNUM | Numeric(5) | PK (STCPRDL3) | Links to STCMST |
| Prior Confirmation Flag | STPPCF | Character(1) | -- | Blank = eligible for Cmd 02 |
| HRD Approval Flag | STPAPP | Character(1) | -- | 'A'=approved, 'C'=confirmed |

---

### 3.6 ClassPayroll_STCLPR

**Purpose:** Checked conditionally to determine if current month payroll is fully processed, triggering payroll month advance.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payroll Year/Month | (key = PYYMM) | Numeric(6) | PK | Scanned for processed records |
| Processed Flag | STCPRF | Character(1) | -- | 'C' = processed |

---

## 4. Relationship Descriptions

### 4.1 TeacherMaster_STCMST --> ClassReliefDetail_STCPRD

- **Cardinality:** One-to-many (one teacher may have many class relief records)
- **How enforced:** When batch-only search is used, each STCNUM in the batch is validated against STCMST.

### 4.2 AdjustmentBatchHeader_STCPRH --> ClassReliefDetail_STCPRD

- **Cardinality:** One-to-many (one batch header contains many detail lines)
- **How enforced:** Detail records (STCPRDL3) reference STPNUM which is validated against STCPRH.

### 4.3 PayrollProcessingDate_SGMTRD --> AdjustmentBatchHeader_STCPRH (indirect)

- **Cardinality:** Indirect control (processing date determines effective payroll month used to filter batches)
- **Status:** Inferred relationship -- requires database-owner validation.

---

## 5. Key Design Notes

1. STC751 is functionally identical to STC793 except: (a) batch types are 1 and 6 instead of 2/3/4/5/7; (b) sub-programs are SST221/SST222 (Class Relief type 1) and STC791/STC792 (Student Leave type 6).
2. STCPRDL3 is a logical file over STCPRD keyed on Teacher Number. KRENAME (RSTCPRD) is used so both can be open simultaneously.
3. Commented-out code blocks (earlier Cmd 02/03 designs calling STC754, STC763, STC764) are present but inactive.
4. The *IN15/*IN16 flags (SkipSTC791/SkipSST221) determine sub-program routing based on batch type.
5. The payroll month rollover logic uses the same SGMTRD + STCLPR pattern as STC793 (conditional F-specs under indicator 29010).

---

## 6. Known Gaps and Migration Notes

| Gap | Impact | Recommendation |
|---|---|---|
| STC791/STC792 not staged | Student Leave Application processing logic unknown | Stage and document STC791/STC792 |
| SST221/SST222 not staged | Class Relief processing logic unknown | Stage and document SST221/SST222 |
| Commented-out code (STC754/763/764) | Technical debt; old design not removed | Remove before modernisation |
| STCPRD/STCPRDL3 DDL not staged | Field list derived from RPG usage only | Obtain DDL from AS/400 |
| SGMTRD DDL not staged | Processing day field (SGMPRD) derived from RPG context | Obtain DDL |
| No FK constraints | All relationships enforced by application code | Add constraints during modernisation |

---

*End of Entity Relationship Diagram*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC751_Class_Relief_Payout_Confirmation_HRD\*
