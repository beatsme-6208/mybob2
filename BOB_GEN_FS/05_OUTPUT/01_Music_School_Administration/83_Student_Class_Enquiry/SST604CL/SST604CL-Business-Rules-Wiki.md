# Student Class Enquiry
## Business Rules Wiki

**Module:** Student Class Enquiry
**Primary Program:** SST604CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This is a read-only enquiry module displaying a student's class enrolment history and details. The CLP calls SST604 directly with no SGM580 authentication, passing MTDFLG='M' (modify mode disabled in standalone call) and blank parameters for student number, class number, and start date. When called from other programs, those parameters may be pre-populated to pre-select a student or class.

| Program | Type | Purpose |
|---|---|---|
| SST604CL | CL Controller | No auth; calls SST604 with student number, class number, start date, MTDFLG='M' |
| SST604 | RPG OPM | Main subfile class enquiry (many modules call this as a sub-program) |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST604CL |

No SGM580 authentication. MTDFLG='M' passed — allows modify mode if student is not inactive.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | View Student Class Enrolment History | P0 |
| US-002 | View Class Details and Payment Status | P1 |
| US-003 | Access Linked Enquiry Functions | P2 |

---

## Section 4: Business Rules

### BR-001: No SGM580 Authentication in CLP
SST604CL does not call SGM580. Direct call.

### BR-002: MTDFLG='M' Passed From CLP
MTDFLG='M' is passed to SST604 from the standalone CLP. When SST604 is called from other programs (e.g. SST512 with MTDFLG='I' or 'S'), the flag controls display mode.

### BR-003: Inactive Membership Blocks Access (Added 27/07/2022)
If ECMMBR EMBSTS='I' or 'J' (manually inactive), access is blocked unless the user has special authority SST604A in SCHPAL.

### BR-004: Subfile Displays Student Movement Records
The subfile (SCRN2) loads student movement records (SSTMTM) with class, teacher, school, start/end dates, payment status indicators (FOC, Discount, GIRO), and other attributes.

### BR-005: FOC/Discount Student Indicators (Added 27/05/2003)
If the student has FOC or discounted class status, indicators are shown in the subfile. The check considers both class start date and system date to determine the current status.

### BR-006: GIRO Status Displayed (Added 17/02/2004)
GIRO status and start month are displayed in the subfile for GIRO students.

### BR-007: LMS Email Displayed (Added 14/04/2025)
LMS email field (*IN15) added to subfile display logic.

### BR-008: e-Statement Email Displayed (Added 01/08/2025)
e-Statement LAST sent date (*IN17) displayed; renamed from e-statement to e-statement LAST sent on 27/10/2025.

### BR-009: Bad Debt Amount Displayed (Added 03/08/2021)
If a bad debt amount exists, it is displayed. Cmd 12 added to view bad debt detail.

### BR-010: Bounced/Invalid Cheque Enquiry (Cmd 11, Added 07/10/2003)
Cmd 11 opens bounced/invalid cheque enquiry. Changed from just bounced cheque to include invalid cheque on 02/10/2009.

### BR-011: Other Membership Numbers Displayed (Added 30/06/2016)
SSFRA (Hometeam membership) displayed in the enquiry.

### BR-012: NRIC Shows Last 4 Characters Only (Added 15/07/2019)
Only the last 4 characters of NRIC are displayed for privacy.

### BR-013: Deposit Amount Displayed (Added 14/05/2004)
Student deposit amount is shown. Added to subfile on 14/09/2004.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST604CL called] --> B[Call SST604 STUDENT=0 CLASS=0 STARTDT=0 MTDFLG=M]
    B --> C[Get user from MENUPRF]
    C --> D[Check SCHPAL SST604A special authority]
    D --> E[Display SCRN1 student selection]
    E --> F{Input}
    F -- Cmd01=Exit --> G[End]
    F -- Student# entered --> H[Load SCRN2 subfile from SSTMTM]
    H --> I{EMBSTS=I or J and no special auth}
    I -- Yes --> J[Block access]
    I -- No --> K[Display subfile with class history]
    K --> L{Option on row}
    L -- Cmd 11 --> M[Bounced/Invalid chq enquiry]
    L -- Cmd 12 --> N[Bad debt enquiry]
    L -- Row option --> O[Sub-enquiry or detail]
    M --> K
    N --> K
    O --> K
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field | Rule | Notes |
|---|---|---|
| Membership status | EMBSTS='I' or 'J' blocks without SST604A | Added 27/07/2022 |
| NRIC | Display last 4 chars only | Added 15/07/2019 |

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | No SGM580; direct call |
| View inactive member | Requires SST604A in SCHPAL |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Student Master | SSTMST | Read | Student Number |
| Student Movement | SSTMTM | Read | Student + Class |
| Class Master | SGMCLS | Read | Class Number |
| Global Membership | ECMMBR | Read | Member Number |
| Menu User Profile | MENUPRF | Read | User ID |
| Special Access | SCHPAL | Read | Program 'SST604A' |
| Other Membership | SSTMSY | Read | Student Number |
| Student Discount | SSTDSH | Read | Student Number |
| Payment Master | SPMPSY | Read | - |
| Screen Header | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

Full error messages require complete source analysis (ERR array 10 elements x 60 chars).

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM663 | On demand class enquiry (Cmd from class row) | Available |
| SST609 | Student payment enquiry | Available |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| No authentication | Any direct caller or terminal user can invoke |
| MTDFLG behaviour requires complete RPG analysis | Modify mode vs enquiry mode distinctions not fully documented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
