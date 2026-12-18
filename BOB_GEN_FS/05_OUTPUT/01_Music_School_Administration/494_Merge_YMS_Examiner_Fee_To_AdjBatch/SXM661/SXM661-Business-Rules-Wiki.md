# Merge YMS Examiner Fee To AdjBatch
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Merge YMS Examiner Fee To AdjBatch** module in plain business language. It is written for school administration, education department, and finance/payroll users -- no RPG or AS/400 technical knowledge is required.

- **Module:** Merge YMS Examiner Fee To AdjBatch (S494)
- **Primary program:** SXM661 (controller CLP: SXM661CL)
- **Purpose:** Merge YMS examiner fee pay for a chosen exam period into a teacher payroll adjustment batch, so examiner fees are paid together with the regular teacher payroll run.

---

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

---

## 1. System Overview

Examiners who conduct Yamaha Music School examinations are paid examiner fees. Instead of paying them separately, the school can merge the YMS (Yamaha Music School) examiner fee pay for an exam period into the teacher payroll system as a **teacher payroll adjustment batch**. This module is the front screen for that merge:

1. The user selects or searches for a **new** teacher payroll adjustment batch.
2. The user (or the system) creates a new adjustment batch of type "Examiner Fee" if one does not exist.
3. The user confirms the exam period to be merged.
4. The system validates everything and hands the merge job to a companion processor.

The merge processor itself is the companion program **SXM662** (called with school number, target payroll period, exam period, and batch number). Its internal behaviour is not part of this module's staged source.

---

## 2. How to Access This Module

- Access the module through the YMS examination menu. The controller program **SXM661CL** performs the authority check and then starts the SXM661 screen.
- Screen SXM661 shows the title "Merge YMS Examiner Fee Pay To Adjustment", the current date and time, the target **Teacher Payroll Yr/Mth** (display only), an input field for the **Payroll Batch Number**, and an input field for the **Exam Period** (YYYYMM).
- Command keys:
  - **Cmd01** = Return (exit the module)
  - **Cmd03** = Search Batch# (find an existing batch)
  - **Cmd07** = Accept / confirm the created batch (in the creation popup window)
  - **Cmd09** = Crt New Batch# (create a new adjustment batch)
  - **Enter** = execute the merge after validation
- A popup window (Screen 2) confirms the number of the newly created teacher adjustment batch.

---

## 3. User Stories

| ID | Title |
|---|---|
| US-001 | Merge examiner fees into a new adjustment batch |
| US-002 | Search for an existing adjustment batch to merge into |
| US-003 | Control which batch periods and batch types may receive examiner fees |
| US-004 | See clear messages when a merge cannot proceed |

Full detail in `SXM661-User-Stories.md`.

---

## 4. Business Rules

### BR-001: Authority check before the module starts
The controller CLP checks the signed-on education user against the school user authority rules (program name SXM661) before starting the screen. If the check fails, the module does not start.
*Source: SXM661CL.CLP lines 20-29 (RTVUSRPRF + CALL SGM580, PRGNM 'SXM661', exit unless CANCOD = 'OK').*

### BR-002: The merge target period is the next payroll period after the processing day
The module reads the teacher payroll processing dates for the current month. When today's day-of-month has reached or passed the payroll processing day, the merge targets the NEXT teacher payroll period (year/month incremented, rolling over December to January of the following year). Otherwise the current period remains the target.
*Source: SXM661.RPG lines 48-66 (CHAIN SGMTRD, comparison of today's day with the payroll processing day, month carry logic).*

### BR-003: A payroll batch number is mandatory
If no payroll batch number is entered, the merge is refused with the message "Payroll Batch# must not be BLANK!".
*Source: SXM661.RPG lines 120-124 (blank batch check, error 01).*

### BR-004: A new batch can be created from this screen
Cmd09 creates a new teacher adjustment batch through the standard batch-creation routine, forced to adjustment type "3" (Examiner Fee) and the current payroll period, flagged as new ('A'). The created batch number is shown in a confirmation window (Cmd07 to continue).
*Source: SXM661.RPG lines 94-117 (Cmd09 handler, CALL STC543 with ADJTYP '3', NEWFLG 'A'); SXM661FM.DSPF lines 69-84 (SCRN2 window).*

### BR-005: An existing batch can be searched and selected
Cmd03 calls the standard payroll batch search routine for the user's school and current period; the returned batch number is then validated.
*Source: SXM661.RPG lines 80-91 (Cmd03 handler, CALL STC544).*

### BR-006: Only a NEW batch is eligible
The selected batch must have transaction status 'N' (new/unapproved). Any other status is refused with "Batch# is not 'NEW Adjustment Batch', access not allowed!".
*Source: SXM661.RPG lines 202-206 (CHKACC subroutine, STPSTS <> 'N', error 02).*

### BR-007: The batch must belong to the current payroll period
The selected batch's payroll month must equal the computed target payroll period. Otherwise the merge is refused with "Payroll Batch selected is not for current Payroll Period."
*Source: SXM661.RPG lines 208-212 (CHKACC subroutine, STPMTH <> WYYMM, error 04).*

### BR-008: The user must have authority for the batch's school
The module re-checks the signed-on user's authority for the school number stored on the batch header. If the check fails, the merge is refused with "You have no authority to access the Payroll Batch!".
*Source: SXM661.RPG lines 216-225 (CHKACC subroutine, CALL SGM527, error 03).*

### BR-009: Only an Examiner Fee batch is eligible
The selected batch must be of payroll transaction type '3' (Examiner Fee). Any other type is refused with "Payroll Batch is NOT for Examiner Fee, Merge not allowed."
*Source: SXM661.RPG lines 227-231 (CHKACC subroutine, STPTYP <> '3', error 05).*

### BR-010: The batch must exist
If the entered batch number does not exist on the teacher payroll transaction header, the merge is refused with "Payroll Batch does not exist."
*Source: SXM661.RPG lines 195-200 (CHKACC subroutine, CHAIN STCPRH not found, error 08).*

### BR-011: The exam period is mandatory and must be valid
The exam period (YYYYMM) must be entered, must form a valid first-of-month date, and must fall within the allowed year range. Violations produce "Exam Period must not be blank." or "Exam Period not valid."
*Source: SXM661.RPG lines 129-167 (blank check error 06; CALL SGM525 date validity error 07; CALL DAT506 year range check).*

### BR-012: The merge itself is performed by the companion processor
After all checks pass and the user presses Enter, the module calls SXM662 with the school number, target payroll period, exam period, and batch number to perform the actual merge of YMS examiner fee records into the batch. The merge algorithm lives in SXM662.
*Source: SXM661.RPG lines 171-180 (NEXTS tag, CALL SXM662). SXM662 is not staged: Unable to determine from source code.*

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start module via SXM661CL authority check] --> B[Read payroll processing dates and compute target payroll period]
    B --> C[Show merge screen with date, target period, batch no, exam period]
    C --> D{Command key}
    D -->|Cmd01| Z[Exit]
    D -->|Cmd03 Search Batch| E[Call batch search STC544]
    E --> F{Batch found}
    F -->|no| C
    F -->|yes| G[Validate batch CHKACC]
    G --> C
    D -->|Cmd09 Create New Batch| H[Create adjustment batch type 3 via STC543]
    H --> I[Show created batch number window Cmd07]
    I --> C
    D -->|Enter| J{All checks pass}
    J -->|blank batch or invalid exam period| K[Show error message]
    K --> C
    J -->|pass| L[Call SXM662 merge processor with school, period, exam period, batch]
    L --> C
```

---

## 6. Validation Rules

| # | Check | Message on failure |
|---|---|---|
| 1 | School user authority at start (SGM580) | Module does not start |
| 2 | Payroll batch number not blank | Payroll Batch# must not be BLANK! |
| 3 | Batch exists on payroll transaction header | Payroll Batch does not exist. |
| 4 | Batch status = 'N' (new) | Batch# is not 'NEW Adjustment Batch', access not allowed! |
| 5 | Batch month = computed target payroll period | Payroll Batch selected is not for current Payroll Period. |
| 6 | User authority for the batch's school (SGM527) | You have no authority to access the Payroll Batch ! |
| 7 | Batch type = '3' (Examiner Fee) | Payroll Batch is NOT for Examiner Fee, Merge not allowed. |
| 8 | Exam period not blank | Exam Period must not be blank. |
| 9 | Exam period forms a valid date (SGM525) | Exam Period not valid. |
| 10 | Exam period within allowed year range (DAT506) | Exam Period not valid. |

---

## 7. Data Entities

| Business Entity | Physical File | Purpose |
|---|---|---|
| Payroll Transaction Header (batch header) | STCPRH | Teacher payroll batch header: number, school, month, type, status, amount, approval/processing stamps |
| Payroll Processing Dates | SGMTRD | Per month: payroll processing day and royalty processing day |
| Menu Control | MENUCTL | Standard menu-control fields used on the screen |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM661CL | Controller CLP -- authority check then call SXM661 | Available (staged) |
| SGM580 | School user authority check | Available (CTLSRC) |
| DAT508 | Get system date with century | Available (_SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY/YMD) | Available (_SUBPROGRAMS) |
| DAT506 | Date year-range validation | Available (_SUBPROGRAMS) |
| STC544 | Payroll batch number search | Available (_SUBPROGRAMS) |
| STC543 | Payroll batch creation | Available (_SUBPROGRAMS) |
| SGM525 | Date validity check | Available (_SUBPROGRAMS) |
| SGM527 | User authority for a school | Available (_SUBPROGRAMS) |
| SXM662 | Merge processor (does the actual merge) | **Not found** in staging |

### Database Files Used

| File | Type | Use |
|---|---|---|
| MENUCTL | DISK, input | Menu control record referenced by the screen |
| SGMTRD | DISK, keyed | Read payroll processing day for the current month |
| STCPRH | DISK, keyed | Validate the selected payroll batch header |
| SXM661FMCF | WORKSTN | Display file interface (SXM661FM) |

---

## 9. Security and Authorization

- **Entry authority:** SXM661CL calls SGM580 (school user authority check) with the signed-on user profile and program name SXM661. If the result code is not 'OK', the CLP ends without starting the screen.
- **In-session authority:** inside the screen, SGM527 re-checks the signed-on user's authority for the school stored on the selected batch before the merge proceeds.
- Both checks must pass; there is no path to the merge call without them.

---

## 10. Error Messages

All messages are shown in red on the screen (line 19, column 11):

| Code | Message |
|---|---|
| 01 | Payroll Batch# must not be BLANK ! |
| 02 | Batch# is not 'NEW Adjustment Batch', access not allowed! |
| 03 | You have no authority to access the Payroll Batch ! |
| 04 | Payroll Batch selected is not for current Payroll Period. |
| 05 | Payroll Batch is NOT for Examiner Fee, Merge not allowed. |
| 06 | Exam Period must not be blank. |
| 07 | Exam Period not valid. |
| 08 | Payroll Batch does not exist. |

---

## 11. Known Gaps and Business Risks

- **SXM662 not staged:** the actual merge algorithm (which examiner fee records are selected, how amounts are computed, what records are written) cannot be documented. Behaviour of the merge step: Unable to determine from source code.
- **STC543 batch creation:** the creation logic lives in the shared batch-creation program; this module only supplies the parameters (type 3, new flag, current period).
- **SGMTRD chain anomaly:** the source reads the processing-date record and, on the *not-found* branch, copies the payroll processing day; on the *found* branch it raises an error message (code 05). This appears inverted relative to intent; documented verbatim -- see Functional Specification Technical Observations.
- Screen SXM661FM was last touched 2016-02-02 (TAYLH); program created 13 Nov 2015.

---

## 12. Considerations for Modernisation

- The merge step depends on a companion program (SXM662) whose source is not in the staging mirror; obtain its source before migrating this module.
- The batch-status, batch-type, and period checks are business controls that must be preserved exactly when replacing the screen.
- Error handling is a single red message line; a modern UI could present per-field inline validation.
- Date logic (processing-day rollover) is a candidate for a shared "next payroll period" service.