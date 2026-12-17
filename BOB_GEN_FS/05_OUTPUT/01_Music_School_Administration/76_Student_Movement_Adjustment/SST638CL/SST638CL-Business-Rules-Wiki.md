# Student Movement Adjustment
## Business Rules Wiki

**Module:** Student Movement Adjustment
**Primary Program:** SST638CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This module allows school staff to process adjustments to student movement records. It provides a multi-screen interface for selecting a student's class movement and calculating the adjusted amounts. The CLP controller manages authentication, creates session-specific work files, calls the main RPG program (SST638) and the backend processor (SST995), and submits a background audit job (SPM522JQ) via a job queue. The process loops until the user exits.

| Program | Type | Purpose |
|---|---|---|
| SST638CL | CL Controller | SGM580 auth (SCH, min level 1); manages work files; calls SST638, SST995, SPM522JQ |
| SST638 | RPG OPM | Main 1,642-line interactive program; student movement selection and adjustment |
| SST995 | RPG OPM | Backend processor for movement adjustment (replaced *ST608 on 19/06/2021) |
| SPM522JQ | RPG/CL | Background audit file creation job submitted to job queue |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | SST638CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SST638'). Terminates if CANCOD != 'OK'.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and Select a Student Movement Record | P0 |
| US-002 | Process a Student Movement Adjustment | P0 |
| US-003 | Confirm Adjustment and Submit Background Job | P0 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 called with group 'SCH', minimum level 1, program name 'SST638'. Program terminates if CANCOD != 'OK'.

### BR-002: Session Work Files Are Created per Transaction
Before calling SST638, MBRGET is called to obtain a unique member name (&MBR1). ADDMBR creates a session-specific member of WRKSST. OVRDBF redirects WRKSST to the session member.

### BR-003: Extended Work Files Are Created for Backend Processing (Cmd 07)
When SST638 returns KEY1 = 'KG' (proceed to backend), additional work file members are created: WRKMPY (with logical WRKMPYL1), WRKPAY (with logical WRKPAYL1), WRKSCH, and WRKDBT (with logical WRKDBTL7). All are overridden to the session member.

### BR-004: Backend Processor SST995 Replaced *ST608 on 19/06/2021
Prior to 19/06/2021, the backend processor was *ST608. This was changed to SST995 as documented in the CLP header amendment.

### BR-005: If SST995 Returns KEY2 = 'NK', Processing Ends Without Submitting Job
The background job SPM522JQ is not submitted if SST995 returns a failure indicator (KEY2 = 'NK'). Control goes to ENDALL.

### BR-006: Background Job SPM522JQ Is Submitted to a Configured Job Queue
After successful backend processing, MENU16 is called with option number 9325 to retrieve the job queue name (&CTLQAL). SPM522JQ is submitted to that job queue.

### BR-007: All Work Files Are Cleaned Up After Processing
ZAPMBR is called to clear all work file members (WRKMPYL1, WRKMPY, WRKPAYL1, WRKPAY, WRKDBTL7, WRKDBT, WRKSST) before looping back to START.

### BR-008: Adjustment Transaction Type Is Hardcoded as 29
The RPG source header states "Hardcode Adjust Txn = 29". This is an internal transaction type code used in the movement adjustment processing.

### BR-009: Credit Card Payments Cannot Be Adjusted
Added 28/05/2020: A check prevents adjustment when the payment mode is credit card. Added again on 29/06/2021 for new credit card payment types.

### BR-010: Lesson-Based Adjustment Rules Apply
Adjustments are computed lesson-by-lesson. Date rules govern which lessons can be adjusted based on system month cutoffs (8th = 1st lesson, 15th = 2nd lesson, 22nd/25th/26th = 3rd or last lesson). Rules have been revised multiple times (2007, 2008, 2014, 2020, 2021, 2024, 2026).

### BR-011: Backward Movement Is Controlled by Option 8258
Added 15/07/2004: A system option (option 8258) controls whether backward movement is allowed.

### BR-012: Class Movement Loop Returns to START
After each successful processing cycle (Cmd 07 in SST638), work files are cleared and control returns to START in the CLP for the next transaction.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST638CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[End]
    C -- Yes --> E[START: MBRGET - get unique member name]
    E --> F[ADDMBR WRKSST - OVRDBF to session member]
    F --> G[Call SST638 - interactive movement selection]
    G --> H{KEY1 returned}
    H -- KA=Exit --> I[DLTOVR ZAPMBR WRKSST - End]
    H -- KG=Proceed --> J[Create extended work files WRKMPY WRKPAY WRKSCH WRKDBT]
    J --> K[Call SST995 - backend adjustment processor]
    K --> L{KEY2 returned}
    L -- NK=Fail --> M[DLTOVR - End]
    L -- OK --> N[MENU16 option 9325 - get job queue name]
    N --> O[SBMJOB SPM522JQ to job queue]
    O --> P[ZAPMBR - clear all work files]
    P --> E
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field | Rule | Notes |
|---|---|---|
| User | SGM580 auth check | SCH, min level 1 |
| Payment mode | Credit card payments blocked from adjustment | Added 28/05/2020 |
| Adjustment date | Lesson-based date cutoffs (8th, 15th, 22nd/25th/26th) | Multiple revisions 2007-2026 |
| Movement direction | Backward movement controlled by option 8258 | Added 15/07/2004 |

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |
| Process adjustment | Same as access |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| School User Access | SCHUAL | Read | - |
| School Pay Access | SCHPAL | Read | - |
| System Options | OPTIONS | Read | - |
| Work SST (session) | WRKSST | Read/Update | Session member |
| Audit Log | SPMAUDL4 | Read | - |
| Payment Header | SPMPYH | Read | - |
| Attendance Record | ARTENDL6 | Read | - |
| Store Reference | TBLSTR | Read | Store Number |
| Course Config | SGMCCA / SGMCCT / SGMCCU / SGMCUF | Read | - |
| Reason Code | SGMRSN | Read | - |
| Invoice Header | SPMIVHL2 / SPMIVD | Read | - |
| Payment Master | SSTPYM | Read | - |
| Movement Master | SSTMTM | Read | - |
| Student Master | SSTMST | Read | Student Number |
| Class Master | SGMCLS | Read | Class Number |
| Screen Header | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

Full error message enumeration requires complete source analysis of SST638.rpg (1,642 lines). The ERR array is defined as 40 elements of 68 characters. Known categories from source inspection:
- Class-based errors (ERRMSG/ERRCLS)
- Early/late transaction errors (ERRMSD with transaction dates ERRDAT)
- Transaction type errors (ERRMSN with transaction number ERRTXN)

---

## Section 10: External Interfaces

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| MBRGET | Get unique member name | Not confirmed in BIBASSRC |
| ADDMBR | Create work file member | Not confirmed in BIBASSRC |
| ADDLFMBR | Create logical member | Not confirmed in BIBASSRC |
| ZAPMBR | Clear work file member | Not confirmed in BIBASSRC |
| SST995 | Backend movement adjustment processor | Available |
| SPM522JQ | Background audit job | Available |
| MENU16 | Retrieve option/job queue config | Available |
| WRKSST / WRKMPY / WRKPAY / WRKSCH / WRKDBT | Session work files | Available |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| MBRGET / ADDMBR / ZAPMBR not confirmed in BIBASSRC | Program fails if these utilities unavailable |
| Full validation rules require complete source analysis of 1,642-line RPG | Partial documentation only |
| Lesson computation rules have changed 10+ times | Edge cases possible in current logic |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
