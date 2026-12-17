# Process Student Referral Payment
## Business Rules Wiki

**Module:** Process Student Referral Payment
**Primary Program:** SST517CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This module processes the confirmation and payout of student referral commissions. It determines the processing month based on the teacher payroll date (SGMTRD), prints a report for authorisation, and passes the data to HRD for entry into the EASYPAY payroll system. Processing is only allowed for the current or previous month, subject to the teacher payroll day cutoff.

| Program | Type | Purpose |
|---|---|---|
| SST517CL | CL Controller | SGM580 auth (SCH, min level 1); calls SST517 with user number |
| SST517 | RPG OPM | Main 105-line program; determines referral processing month; calls SST518 |
| SST518 | RPG OPM | Processes referral payout and prints report |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST517CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SST517'). Terminates if CANCOD != 'OK'.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and Determine Referral Processing Month | P0 |
| US-002 | Confirm Referral Payout and Print Report | P0 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 called with group 'SCH', minimum level 1, program name 'SST517'. Terminates if CANCOD != 'OK'.

### BR-002: Teacher Payroll Date Must Exist for the Current Month
SGMTRD is chained using the current year/month (CURYM). If not found, ERR,01 ("Payroll Date is not exist in TABLE, please check !") is shown.

### BR-003: Processing Month Follows Teacher Payroll Day Cutoff
If the current system day (TEMDD) is greater than the payroll day (PDAY), the processing month (REFMTH) is pushed to the NEXT month. Otherwise, the current month is used.

### BR-004: Month Rollover Handles Year Boundary
If the calculated next month (MTH) exceeds 12, REFMTH is adjusted by adding 88 (i.e. REFMTH + 88 gives the first month of next year in YYYYMM format).

### BR-005: Cmd 07 Triggers Actual Payout Processing
Cmd 07 (Cmd KG on SCRN1) calls SST518 with user number and processing month (REFMTH) to perform the actual payout and print the report.

### BR-006: Report Is Intended for HRD/EASYPAY Payroll Entry
The header states: "To Confirm Student Referral Payout and print report for authorisation and HRD to key into monthly payroll, EASYPAY."

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST517CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[End]
    C -- Yes --> E[SST517 called]
    E --> F[Get current date DAT508 - convert DAT507]
    F --> G[Chain SGMTRD with CURYM]
    G --> H{SGMTRD found}
    H -- No --> I[ERR,01 - display SCRN1 error]
    H -- Yes --> J{Current day TEMDD > payroll day PDAY}
    J -- Yes --> K[REFMTH = next month - handle year rollover]
    J -- No --> L[REFMTH = current month]
    K --> M[Display SCRN1]
    L --> M
    M --> N{Command}
    N -- Cmd01=Exit --> O[End]
    N -- Cmd07=Process --> P[Call SST518 with INNUMB and REFMTH]
    P --> M
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field | Rule | Error |
|---|---|---|
| Payroll date | SGMTRD must have record for current year/month | ERR,01: Payroll Date is not exist in TABLE |

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Teacher Payroll Date | SGMTRD | Read | Year/Month |
| Screen Header | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

| Number | Text | Trigger |
|---|---|---|
| ERR,01 | Payroll Date is not exist in TABLE, please check ! | SGMTRD chain fails for CURYM |

---

## Section 10: External Interfaces

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| SST518 | Referral payout processor and report printer | Available |
| DAT507 | Date format conversion | Available (CTLSRC) |
| DAT508 | Get current date | Available (CTLSRC) |
| SGMTRD | Teacher payroll dates table | Available |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| Full SST518 logic not analysed | Report content and payout rules not documented here |
| Year rollover uses +88 arithmetic | Unusual technique; risk of incorrect month if YYYYMM format assumptions change |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
