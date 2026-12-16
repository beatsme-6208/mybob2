# Teacher Payroll/Royalty Dates Maintenance
## Entity Relationship Document (ERD)

**Module:** Teacher Payroll/Royalty Processing Dates Maintenance
**Primary Program:** SGM599CL / SGM599
**CSV S No:** 13
**Standard:** Business View v2
**Date:** December 2026

---

## 1. Overview

The central entity is the Payroll/Royalty Processing Dates record (physical file: SGMTRD), keyed by year-month. It is protected from modification by the Teacher Payroll Adjustment Records (physical file accessed via STCPRHL1). School user access and the screen header are provided by SCHUSR and MENUCTL respectively.

---

## 2. Entity Relationship Diagram

```mermaid
erDiagram
    PayrollRoyaltyProcessingDates {
        int YearMonth PK
        int TeacherPayrollDay
        int RoyaltyProcessingDay
        string Description
        date CreatedDate
        date UpdatedDate
    }

    TeacherPayrollAdjustmentRecord {
        int YearMonth PK
        int AdjustmentSequence PK
        string ProcessingStatus
    }

    SchoolUserAccess {
        int UserNumber PK
        string UserName
    }

    ScreenHeaderControl {
        int ControlKey PK
        string SchoolName
    }

    PayrollRoyaltyProcessingDates ||--o{ TeacherPayrollAdjustmentRecord : "protects via month key"
    SchoolUserAccess ||--o{ PayrollRoyaltyProcessingDates : "audit name resolution"
    ScreenHeaderControl ||--o{ PayrollRoyaltyProcessingDates : "header text"
```

**Diagram 4 -- ERD:**

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

*Figure 4: ERD -- Payroll/Royalty Processing Dates with Teacher Adjustment and access entities.*

---

## 3. Entity Descriptions

### 3.1 Payroll/Royalty Processing Dates (physical file: SGMTRD)

**Business Purpose:** Defines the specific day of month for teacher payroll and royalty processing for each calendar month. One record per month.

| Business Name | Type | Notes |
|---|---|---|
| Year-Month | 6-digit number (YYYYMM) | Primary key |
| Teacher Payroll Day | 2-digit number | Day of month for payroll processing |
| Royalty Processing Day | 2-digit number | Day of month for royalty processing |
| Description | 60 characters | Optional description |
| Audit fields | Date/Time/User | Created and updated date, time, user |

---

### 3.2 Teacher Payroll Adjustment Records (accessed via STCPRHL1)

**Business Purpose:** Records teacher payroll adjustment entries by month. If any exist for a given month, the processing date record for that month becomes read-only and cannot be deleted.

**Relationship:** One-to-many -- one processing date record may be referenced by many adjustment records for the same month.

---

### 3.3 School User Access (physical file: SCHUSR)

**Business Purpose:** Used to resolve the creator/updater user number to a full name for display on Screen 2.

---

### 3.4 Screen Header Control (physical file: MENUCTL)

**Business Purpose:** Provides the school name displayed in the screen header.

---

## 4. Relationships Summary

| Relationship | Type | Description |
|---|---|---|
| PayrollRoyaltyProcessingDates to TeacherPayrollAdjustmentRecord | One-to-many | Adjustment records lock the processing date record from change/delete |

---

## 5. Database Design Findings

| # | Finding |
|---|---|
| F-001 | The year-month key is stored as a 6-digit packed number (YYYYMM). There is no date data type used. This is a Y2K-era design that requires explicit conversion for every date operation. |
| F-002 | The add check (only one record per month) is enforced application-side only. There is no UNIQUE key constraint visible from the DDS, so a concurrent add by two users could bypass this check. |
| F-003 | The lock guard (STCPRHL1) uses a key-chained read on SCHYR. If no record is found (indicator 87 ON), no lock is applied. The logic sets indicator 13 ON when adjustment records are found, protecting the fields. |
| F-004 | Day of month is stored as a 2-digit number (1-31). There is no field for the resulting full date -- it is computed at display time by concatenating the year-month with the day and calling DAT507. |
