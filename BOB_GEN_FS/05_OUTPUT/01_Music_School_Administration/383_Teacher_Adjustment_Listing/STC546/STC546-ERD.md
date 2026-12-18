# Teacher Adjustment Listing
## Entity Relationship Diagram (Business View) -- Version 2

> **Module:** Teacher Adjustment Listing (STC546CL / STC546)
> **Menu:** Music School Administration -- Teacher Payroll
> **Area:** Music School Administration
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** MENUCTL, TBLSTR, TBLFLD, SCHUSR, STCPRH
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
| MenuControl_MENUCTL | MENUCTL | BIBASSRC/SCSRC | Session context -- school name for display |
| SchoolStore_TBLSTR | TBLSTR | BIBASSRC/SCSRC | School/store short name lookup by school number |
| TableField_TBLFLD | TBLFLD | BIBASSRC/SCSRC | Status description lookup (table 'STPSTS') |
| SchoolUser_SCHUSR | SCHUSR | BIBASSRC/SCSRC | User name lookup by internal user number (creator and approver) |
| AdjustmentBatchHeader_STCPRH | STCPRH | BIBASSRC/SCSRC | Core entity -- adjustment batch header data |

---

## 2. ERD Diagrams

```mermaid
erDiagram
    AdjustmentBatchHeader_STCPRH {
        int BatchNumber PK
        int SchoolNumber FK
        int PayrollMonth
        string BatchStatus
        string BatchType
        decimal TotalAmount
        int CreatorUserId FK
        int ApproverUserId FK
        int CreatedDate
        int ApprovedDate
    }

    SchoolStore_TBLSTR {
        int SchoolNumber PK
        string SchoolShortName
    }

    TableField_TBLFLD {
        string TableName PK
        string CodeValue PK
        string CodeDescription
    }

    SchoolUser_SCHUSR {
        int UserInternalNumber PK
        string UserName
    }

    AdjustmentBatchHeader_STCPRH }|--|| SchoolStore_TBLSTR : "school name lookup"
    AdjustmentBatchHeader_STCPRH }|--o| TableField_TBLFLD : "status description"
    AdjustmentBatchHeader_STCPRH }|--o| SchoolUser_SCHUSR : "creator name"
    AdjustmentBatchHeader_STCPRH }|--o| SchoolUser_SCHUSR : "approver name"
```

---

## 3. Entity Definitions

### 3.1 MenuControl_MENUCTL

**Purpose:** Read at startup (key=1) for school name display on SCRN1.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Session Key | Key=1 | Numeric | PK | Fixed |
| School Name | CTLCTR | Character(40) | -- | Reverse image display |

---

### 3.2 SchoolStore_TBLSTR

**Purpose:** Provides the short name for the school number associated with the batch.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric(3) | PK | From STCPRH |
| School Short Name | STSHRT | Character(8) | -- | Displayed on SCRN1 next to school number |

---

### 3.3 TableField_TBLFLD

**Purpose:** Provides human-readable description for the batch status code (table 'STPSTS').

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name | FLD1 | Character(6) | PK | 'STPSTS' for batch status |
| Code Value | FLD2 | Character(6) | PK | Batch status code (STPSTS) |
| Code Description | TBLDSC | Character(35) | -- | Displayed as SDSC on SCRN1 |

---

### 3.4 SchoolUser_SCHUSR

**Purpose:** Provides user display names for two roles: batch creator (STPCID) and batch approver (STPAID). Read twice per batch lookup.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Internal Number | (key) | Numeric(5) | PK | STPCID or STPAID |
| User Name | SCHNAM | Character(40) | -- | Displayed as CRENAM or APRNAM |

---

### 3.5 AdjustmentBatchHeader_STCPRH

**Purpose:** The core data entity for this module. Provides all batch header information displayed on SCRN1 and the batch type used for report program routing.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | (key = BATCH#) | Numeric(8) | PK | Entered by user |
| School Number | STRNUM | Numeric(3) | -- | FK to TBLSTR |
| Payroll Month | STPMTH | Numeric(6) | -- | YYYYMM; displayed |
| Batch Status | STPSTS | Character(1) | -- | FK to TBLFLD STPSTS |
| Batch Type | STPTYP | Character(1) | -- | 1-7; determines report program |
| Total Batch Amount | STPBAM | Numeric(9,2) | -- | Displayed with sign |
| Creator User ID | STPCID | Numeric(5) | -- | FK to SCHUSR |
| Creation Date | STPCDT | Numeric(8) | -- | YMD; converted to DMY for display |
| Creation Time | STPCTI | Numeric(6) | -- | Displayed as HH:MM:SS |
| Approver User ID | STPAID | Numeric(5) | -- | FK to SCHUSR |
| Approval Date | STPADT | Numeric(8) | -- | YMD; converted to DMY for display |
| Approval Time | STPATI | Numeric(6) | -- | Displayed as HH:MM:SS |

---

## 4. Relationship Descriptions

### 4.1 AdjustmentBatchHeader_STCPRH --> SchoolStore_TBLSTR

- **Cardinality:** Many-to-one (many batches may belong to the same school)
- **How enforced:** CHAIN TBLSTR with STRNUM from STCPRH.

### 4.2 AdjustmentBatchHeader_STCPRH --> TableField_TBLFLD

- **Cardinality:** Many-to-one (many batches may have the same status)
- **How enforced:** CHAIN TBLFLD with composite key (STPSTS table + STPSTS value).

### 4.3 AdjustmentBatchHeader_STCPRH --> SchoolUser_SCHUSR (two relationships)

- **Creator:** CHAIN SCHUSR with STPCID -> CRENAM.
- **Approver:** CHAIN SCHUSR with STPAID -> APRNAM.
- **Cardinality:** Many-to-one for each.

---

## 5. Key Design Notes

1. STC546 is a pure confirmation/parameter screen. It does not update any database files.
2. All report generation is handled by the CLP controller (STC546CL) after the display program returns with XCMDKY='KG'. The RPG has no knowledge of which report program runs.
3. SCHUSR is read twice per batch: once for the creator and once for the approver. If either user is not found, the name field is left blank (no error).
4. The batch type label (DESC, 8 chars) is set in RPG by a series of IFEQ comparisons and is display-only -- it has no effect on report routing (routing is done in the CLP).
5. TBLSTR is not conditionally accessed -- it is always read regardless of whether the school number is found.

---

## 6. Known Gaps and Migration Notes

| Gap | Impact | Recommendation |
|---|---|---|
| STCPRH DDL not staged | Full field list derived from RPG usage and DDS only | Obtain DDL from AS/400 |
| SCHUSR DDL not staged | User name field (SCHNAM) confirmed from RPG; full structure unknown | Obtain DDL |
| TBLSTR DDL not staged | Short name field (STSHRT) confirmed; full structure unknown | Obtain DDL |
| All report programs not staged | Cannot verify report output for any adjustment type | Stage all 7 report programs |
| No FK constraints | All entity relationships are application-code only | Add constraints during modernisation |

---

*End of Entity Relationship Diagram*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC546_Teacher_Adjustment_Listing\*
