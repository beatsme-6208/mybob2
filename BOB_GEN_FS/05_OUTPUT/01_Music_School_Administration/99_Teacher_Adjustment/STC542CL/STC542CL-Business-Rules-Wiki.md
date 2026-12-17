# Teacher Adjustment
## Business Rules Wiki

**Module:** Teacher Adjustment
**Primary Program:** STC542CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

A multi-screen program for managing teacher payroll adjustment batches. Allows school staff to create, search, amend, and approve teacher pay/royalty adjustment batches. Created by TEECH (modified 02/07/2001), with numerous amendments up to 14/04/2026 (TAYLH). Supports multiple adjustment types (Class Relief=1, Adjustment=2, Examiner Fee=3, Incentive=4, Token Payment=5, Student Leave Relief=6, Grade Incentive=7). Contains a 3-screen interaction (search -> batch header -> batch detail).

| Program | Type | Purpose |
|---|---|---|
| STC542CL | CL Controller | SGM580 auth (SCH, min level 1); calls STC542 with INNBR |
| STC542 | RPG OPM | Main 3-screen adjustment batch controller |
| STC543 | RPG OPM | Add new adjustment batch / detail |
| STC544 | RPG OPM | Search existing adjustment batches |
| STC545 | RPG OPM | View/amend batch detail (non-EDU schools) |
| STC546CL | CL | Print listing |
| STC739 | RPG OPM | View batch details |
| STC861 | RPG OPM | View/amend batch detail (EDU school 150 only) |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | - | STC542CL |

Authentication: SGM580 (SCH, min level 1, program ref 'STC542'). Terminates if CANCOD != 'OK'.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Search for an Existing Adjustment Batch | P0 |
| US-002 | Create a New Adjustment Batch | P1 |
| US-003 | Amend an Existing Adjustment Batch | P2 |
| US-004 | Approve an Adjustment Batch | P3 |
| US-005 | Print Adjustment Batch Listing | P4 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 called with group 'SCH', minimum level 1, program name 'STC542'. Terminates if CANCOD != 'OK'.

### BR-002: Processing Month from SGMTRD
Current payroll month (PYYMM) derived from SGMTRD using current YYYYMM. If current day >= payroll processing day, PYYMM advances to next month. Year rollover: +88 if month > 12. Error 10 if SGMTRD record not found.

### BR-003: Cmd03 Searches Batches (STC544)
Calls STC544 to search for existing batches by school and month.

### BR-004: Cmd09 Creates New Adjustment Batch
Calls STC543 with ADJUST='2' (Adjustment type). If CMDKEY='KG', batch number captured. Otherwise return to start.

### BR-005: Access Authority Check via SGM527
After batch selection, SGM527 checks user authority for the batch's school. Error 07 if not authorised.

### BR-006: Access Level Check via SCHPAL (APPSTS subroutine)
Program 'STC542' checked in SCHPAL. APPFLG set to 'A' if user's access level >= supervisor level (SCHPSL). Error 08 if below create level (SCHPCL). Error 09 if SCHPAL record not found.

### BR-007: Batch Not Allow Modify for Types 1,3,4,5,6,7
If batch type is Class Relief (1), Examiner Fee (3), Incentive (4), Token Payment (5), Student Leave Relief (6), or Grade Incentive (7), ALLOWA is set to 'N' (not allowed to amend detail). Error 13 if amendment attempted.

### BR-008: Past Month Batch Not Modifiable (Approval only)
If PYYMM != WYYMM (current processing month), amendment is not allowed. Error 12. Only current month batches can be amended.

### BR-009: Cmd02 KB -- View/Amend Detail
Calls STC545 (or STC861 for EDU school 150) with batch, PYYMM, school, amounts, flags. If ALLOWA='N', error 13 shown.

### BR-010: Cmd03 KC -- View Batch Details with Approval
STC545 or STC861 called with FLAG='V' (view). Amendment 18/09/2025: if STPMTH < WYYMM, error 15 (past approval period).

### BR-011: Cmd04 KD -- Print Batch Detail (STC739)
Calls STC739 with batch number and INNUMB.

### BR-012: Cmd05 KE -- Print Listing (STC546CL)
Calls STC546CL to print the batch listing.

### BR-013: EDU School 150 Uses STC861
If school number = 150, STC861 is called instead of STC545 for detail view/amend (amendment 19/11/2019 by TAYLH).

### BR-014: Batch Type Labels
Type 1='ClsRelf', 2='Adjment', 3='ExrFee', 4='Inctive', 5='Token', 6='StdRelf', 7='GrdInct'.

### BR-015: Approval Status Control
If batch status != 'N' (i.e., not New), APPOK='A' and indicator 34 set. This controls whether approval action is permitted on screen 2.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[STC542CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[End]
    C -- Yes --> E[STC542 START screen 1]
    E --> F{User action}
    F -- KA Exit --> D
    F -- KC Search STC544 --> G[CHKACC access check]
    G --> H[RTRBTH retrieve batch header STCPRH]
    H --> I[Display screen 2]
    F -- KI Create STC543 --> J{Cmd KG returned}
    J -- No --> E
    J -- Yes --> H
    I --> K{User action screen 2}
    K -- KA Back --> E
    K -- KB Amend STC545 or STC861 --> I
    K -- KC View STC545 or STC861 --> I
    K -- KD Print STC739 --> I
    K -- KE Print STC546CL --> I
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

| Field / Action | Rule |
|---|---|
| Authentication | SGM580, SCH group, level 1 |
| Batch existence | Must exist in STCPRH (error 03) |
| School authority | SGM527 (error 07) |
| Access level | SCHPAL create/supervisor levels (errors 08, 09, 11) |
| Amendment | Only type '2' batches allow amendment; only current month |
| Approval period | Batch month must be >= current payroll month (error 15, amendment 18/09/2025) |

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (SGM580) |
| Batch access | SGM527 school authority check |
| Batch amendment | SCHPAL access level |
| Batch approval | SCHPAL supervisor level (APPFLG = 'A') |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Payroll Batch Header | STCPRH | Read | Batch number |
| Payroll Batch Detail | STCPRD | Read | Batch number |
| School User | SCHUSR | Read | User + school |
| School-User Allocation | SCHUALL1 | Read | User + default school flag |
| School Access Level | SCHPAL | Read | Program 'STC542' |
| Store Reference | TBLSTR | Read | School number |
| Field Description | TBLFLD | Read | Batch status description |
| Teacher Payroll Date | SGMTRD | Read | YYYYMM |
| Screen Control | MENUCTL | Read | Record 1 |

---

## Section 9: Error Messages

| Error | Message |
|---|---|
| ERR 01 | Adjustment Batch Number cannot be zero! |
| ERR 02 | Please specify adjustment YYYYMM! |
| ERR 03 | Batch record not exist, please check! |
| ERR 04 | Adjustment Code not found, please check! |
| ERR 05 | Adjustment Status is not valid, please check! |
| ERR 06 | Adjustment Status cannot be blank! |
| ERR 07 | Batch is not accessible, please check your access school! |
| ERR 08 | You are not allow to access the school Adjustment records! |
| ERR 09 | Program Access Level Control record not being set up! |
| ERR 10 | Teacher Payroll Processing Day not being set up! |
| ERR 11 | Sorry, you are not authorised to Approve the batch! |
| ERR 12 | Sorry, you are not allowed to MAINTAIN records! |
| ERR 13 | Amendment not allow for MC Ref/Exam/Incentive/Token Batch. |
| ERR 14 | Sorry, This is not Teacher Medical Relief Batch, cannot View! |
| ERR 15 | Batch past approval period. Not allow to approve. |

---

## Section 10: External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available |
| SGM527 | School authority check | Available |
| STC543 | Create adjustment batch | Available |
| STC544 | Search batches | Available |
| STC545 | View/amend batch detail (non-EDU) | Available |
| STC546CL | Print listing | Available |
| STC739 | Print batch detail | Available |
| STC861 | View/amend batch detail (EDU school 150) | Available |
| DAT507 / DAT508 | Date utilities | Available (CTLSRC) |

---

## Section 11: Known Gaps

| Gap | Risk |
|---|---|
| Full RPG source not fully analysed | Some screen 2/3 detail logic undocumented |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
