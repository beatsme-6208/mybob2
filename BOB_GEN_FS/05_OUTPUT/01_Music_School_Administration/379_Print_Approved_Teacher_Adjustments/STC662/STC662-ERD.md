# Print Approved Teacher Adjustments
## Entity Relationship Diagram (Business View) -- Version 2

> **Module:** Print Approved Teacher Adjustments (STC662CL / STC662)
> **Menu:** Music School Administration -- Teacher Payroll
> **Area:** Music School Administration
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** MENUCTL, TBLFLD, HRDUSR, STCPRHL1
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
| MenuControl_MENUCTL | MENUCTL | BIBASSRC/SCSRC | Provides the current user's internal session number (key = 1) |
| TableField_TBLFLD | TBLFLD | BIBASSRC/SCSRC | General code/description lookup; used to validate Adjustment Status (table 'STPSTS') |
| HRDUser_HRDUSR | HRDUSR | BIBASSRC/SCSRC | HRD user register; keyed on internal user number; controls module access |
| PayrollHeader_STCPRHL1 | STCPRHL1 | BIBASSRC/SCSRC | Payroll header logical file; keyed on Payment Year/Month; validates that data exists before print submission |

---

## 2. ERD Diagrams

```mermaid
erDiagram
    MenuControl_MENUCTL {
        int UserInternalNumber PK
        string SchoolCode
        string UserProfile
    }

    HRDUser_HRDUSR {
        int UserInternalNumber PK
        string HRDAccessFlag
    }

    TableField_TBLFLD {
        string TableName PK
        string CodeValue PK
        string CodeDescription
    }

    PayrollHeader_STCPRHL1 {
        int PaymentYearMonth PK
        string AdjustmentStatus
        string PayrollReference
    }

    MenuControl_MENUCTL ||--o| HRDUser_HRDUSR : "user number checked against"
    MenuControl_MENUCTL ||--o{ PayrollHeader_STCPRHL1 : "year-month drives record lookup"
    TableField_TBLFLD ||--o{ PayrollHeader_STCPRHL1 : "status code validated via STPSTS"
```

---

## 3. Entity Definitions

### 3.1 MenuControl_MENUCTL

**Purpose:** The menu control file is opened at startup to retrieve the internal session
number of the current user. This number is then used to look up the user in the HRD
user register. Only key = 1 is read in this module.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Internal Number | (key field, value=1) | Numeric | PK | Used as lookup key into HRDUSR |
| School Code | Unable to determine from source code | -- | -- | Provides school context for display |
| Other session data | Unable to determine from source code | -- | -- | Additional fields not accessed in this module |

**Key Design Facts:**
- Opened, read (key=1), then immediately closed -- used only to identify the session user.

---

### 3.2 HRDUser_HRDUSR

**Purpose:** The HRD user register controls which users can proceed past the initial HRD
access check. The module reads this file keyed on the internal user number obtained from
MENUCTL. If no record is found, SCRN1 (access warning) is shown.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Internal Number | (key field from MENUCTL) | Numeric | PK | Matched to MENUCTL user number |
| HRD Access Fields | Unable to determine from source code | -- | -- | Further fields not read in this module |

**Key Design Facts:**
- Read-only lookup; not updated by this module.
- If the CHAIN returns "not found", SCRN1 is displayed and the user cannot proceed.

---

### 3.3 TableField_TBLFLD

**Purpose:** A general code/description reference table used throughout the system. This
module queries it with table name 'STPSTS' to validate and describe the Adjustment Status
code entered by the user. The composite key is TableName + CodeValue.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name | TBLNAM | Character(6) | PK | 'STPSTS' for adjustment status codes |
| Code Value | TBLVAL | Character(6) | PK | The status code entered by the user |
| Code Description | TBLDSC | Character(35) | -- | Displayed on SCRN2 next to the status code |

**Key Design Facts:**
- Composite key: TableName + CodeValue.
- Read-only in this module.
- The '?' lookup (TBLF03/TBLF04) also uses this file to present a selection list.

---

### 3.4 PayrollHeader_STCPRHL1

**Purpose:** A logical file over the payroll header physical file, keyed on Payment
Year/Month. The module reads this to confirm that payroll data exists for the period
the user has entered. If no record is found, the print job is not submitted.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payment Year/Month | PYYMM | Numeric(6) | PK | YYYYMM format; entered by user on SCRN2 |
| Adjustment Status | Unable to determine from source code | -- | -- | Status filtering applied by STC663 (not staged) |
| Other header fields | Unable to determine from source code | -- | -- | Not accessed in this module beyond key validation |

**Key Design Facts:**
- Read-only lookup; not updated by this module.
- Used only to guard against submitting a print job for an empty period.
- The underlying physical file name is unable to determine from source code (logical file only staged).

---

## 4. Relationship Descriptions

### 4.1 MenuControl_MENUCTL --> HRDUser_HRDUSR

- **From:** MenuControl_MENUCTL (User Internal Number)
- **To:** HRDUser_HRDUSR (User Internal Number)
- **Cardinality:** One-to-zero-or-one (a session user may or may not be an HRD user)
- **How enforced in code:** The user number read from MENUCTL (key=1) is used directly as the key to chain into HRDUSR. If not found, the HRD warning screen is displayed.

### 4.2 MenuControl_MENUCTL --> PayrollHeader_STCPRHL1

- **From:** MenuControl_MENUCTL (provides the session context -- Payment Year/Month comes from user input, not MENUCTL directly)
- **To:** PayrollHeader_STCPRHL1 (Payment Year/Month)
- **Cardinality:** Indirect -- the user enters a year/month and the system verifies it against STCPRHL1
- **How enforced in code:** The user-entered Payment Year/Month is used to chain into STCPRHL1. If not found, error message 05 is shown.
- **Note:** This is an indirect validation relationship, not a foreign key relationship.

### 4.3 TableField_TBLFLD --> PayrollHeader_STCPRHL1

- **From:** TableField_TBLFLD (CodeValue from table 'STPSTS')
- **To:** PayrollHeader_STCPRHL1 (Adjustment Status)
- **Cardinality:** One-to-many (one status code may apply to many payroll header records)
- **How enforced in code:** The user enters a status code, which is validated against TBLFLD (STPSTS). The validated code is then passed to STC663 for use in the print selection. No database-level FK constraint -- enforced by application logic only.
- **Status:** Inferred relationship -- requires database-owner validation.

---

## 5. Key Design Notes

1. This module has a two-stage access control pattern: SGM580 (school authority) checked by the controller, then HRDUSR (HRD register) checked by the display program. Neither check can be bypassed.
2. MENUCTL is opened, read with a fixed key (1), and immediately closed -- it functions as a session context provider, not a data store for this module.
3. The module passes parameters (Payment Year/Month and Adjustment Status) to STC663 via SBMJOB PARM. No direct database writes occur in STC662.
4. The payroll header check (STCPRHL1) is a guard validation -- it prevents empty print runs but does not select the actual records to print. Record selection is done by STC663.
5. All database access in STC662 is read-only. No updates, deletes, or inserts are performed by this module.

---

## 6. Known Gaps and Migration Notes

| Gap | Impact | Recommendation |
|---|---|---|
| STC663 not staged | The actual report program's file access, record selection, and output format are unknown | Obtain and stage STC663 source before migration |
| HRDUSR physical file not documented | The full field list of HRDUSR is not visible from the staged source | Review HRDUSR DDS/DDL before modernisation |
| STCPRHL1 is a logical file | The underlying physical file name is not determinable from the staged source alone | Identify the base physical file for STCPRHL1 |
| No FK constraints | Relationships between TBLFLD status codes and payroll records are enforced only in application code | Add declarative constraints during modernisation |
| Hard-coded control key 8228 | Job queue selection uses a fixed numeric key -- not visible as a named constant | Document and name this key in the modernised system |

---

*End of Entity Relationship Diagram*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC662_Print_Approved_Teacher_Adjustments\*
