# SXM661 -- Merge YMS Examiner Fee To AdjBatch
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File | Status | Mermaid source |
|---|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.1 and 9A |

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

---

## 1. Executive Summary

SXM661 provides the screen-driven front end for merging YMS (Yamaha Music School) examiner fee pay into a teacher payroll adjustment batch. The user selects or creates a new adjustment batch of type '3' (Examiner Fee) for the current target payroll period, enters the exam period, and the system validates the batch (existence, new status, period, school authority, type) before delegating the actual merge to the companion processor SXM662.

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SXM661.RPG | 245 | 01_SOURCE_FILE\SXM661_Merge_YMS_Examiner_Fee_To_AdjBatch\SXM661.RPG |
| SXM661CL.CLP | 31 | 01_SOURCE_FILE\SXM661_Merge_YMS_Examiner_Fee_To_AdjBatch\SXM661CL.CLP |
| SXM661FM.DSPF | 84 | 01_SOURCE_FILE\SXM661_Merge_YMS_Examiner_Fee_To_AdjBatch\SXM661FM.DSPF |

### 1.2 Scope

This module documents SXM661 (screen, validation, batch selection/creation) and SXM661CL (authority wrapper). The merge algorithm inside SXM662 is out of scope -- SXM662 is not staged: Unable to determine from source code.

---

## 2. Program Overview

### 2.1 SXM661CL.CLP (controller)

Retrieves the signed-on user profile, calls SGM580 (school user authority check) with PRGNM 'SXM661', minimum level 1, and receives a cancel code. If the cancel code is not 'OK' the CLP ends without starting the screen. Otherwise it calls SXM661 passing the 5-digit user/school number.

### 2.2 SXM661.RPG (main program)

Operational RPG program. Files: MENUCTL (input disk), SGMTRD (keyed input disk), STCPRH (keyed input disk), and workstation file SXM661FMCF. Logic:

- Computes the target payroll period from the payroll processing day (SGMTRD) with month carry.
- Main screen loop: handles Cmd01 (exit), Cmd03 (search batch via STC544), Cmd09 (create new batch via STC543 with type '3' and new flag), and Enter (validate + merge).
- Subroutine CHKACC validates the selected batch: exists, status 'N', month matches target period, user authority for the school (SGM527), type '3'.
- Exam period validation: not blank, valid date (SGM525), within year range (DAT506).
- On success calls SXM662 with school number, target period, exam period, batch number.

### 2.3 SXM661FM.DSPF (display file)

Two records:
- **SCRN1** -- main screen. Title "SXM661 / Merge YMS Examiner Fee Pay To Adjustment", date/time display, read-only "Teacher Payroll Yr/Mth", input "Payroll Batch Number", input "Exam Period" (YYYYMM). Function keys: CF01 return, CF03 search batch, CF07 accept, CF09 create new batch. Red error line at row 19.
- **SCRN2** -- popup window "You have created Teacher Adjustment / Batch# : ..." showing the new batch number; CF07 continues.

---

## 3. Functional Specification

### 3.1 Start-up and period computation
Reads the system date (DAT508, converted by DAT507). Chains SGMTRD on the current month to obtain the payroll processing day. If today's day-of-month is greater than or equal to the processing day, the target payroll period is the next month (December rolls over to January of the following year). The target period is displayed read-only.

### 3.2 Main screen (SCRN1)
Displays date/time, target period, and two inputs (batch number, exam period). Handles command keys:
- **Cmd01**: end program.
- **Cmd03**: call STC544 (payroll batch search) for the user's school and current month; if a batch number is returned, validate it (CHKACC).
- **Cmd09**: create a new adjustment batch via STC543 with adjustment type '3', new flag 'A', and the target period; show SCRN2 popup with the created batch number (Cmd07 to continue).
- **Enter**: validate batch (CHKACC) and exam period, then call SXM662 to merge.

### 3.3 Batch validation (CHKACC subroutine)
1. Batch number blank -> error 01.
2. Chain STCPRH on the batch number; not found -> error 08.
3. Status not 'N' -> error 02.
4. Batch month not equal to target period -> error 04.
5. SGM527 user authority check for the batch's school; not authorised -> error 03.
6. Transaction type not '3' -> error 05.

### 3.4 Exam period validation
Blank -> error 06. Otherwise build a first-of-month date from the YYYYMM value and convert formats (DAT507); SGM525 date validity check fails -> error 07; DAT506 year-range check fails -> error 07 path (error message from DAT506).

### 3.5 Merge execution
After all checks pass, call SXM662 with: school/user number, target payroll period (YYYYMM), exam period (YYYYMM), batch number. SXM662 is not staged -- the merge content: Unable to determine from source code.

---

## 4. Logical Application Structure

Single-program screen module with two subroutines (main loop, CHKACC validation) and delegation to shared utilities (date services, batch search/creation, authority checks) and the SXM662 merge processor.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The module starts under CLP authority control, computes the target period, then loops on the main screen. Command keys drive search/create; Enter drives validation and merge. All failures loop back to the screen with a red error message.

### 5.2 Process Flow Diagram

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

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Period roll | today's day >= payroll processing day | target period = next month (with year carry) |
| Batch found after search | returned batch number not zero | run CHKACC |
| Batch number blank on Enter | batch number = 0 | error 01 |
| Batch exists | STCPRH chain found | continue; else error 08 |
| Batch status | status = 'N' | continue; else error 02 |
| Batch month | month = target period | continue; else error 04 |
| School authority | SGM527 returns 'Y' | continue; else error 03 |
| Batch type | type = '3' | continue; else error 05 |
| Exam period blank | exam period = 0 | error 06 |
| Exam period valid | SGM525 and DAT506 pass | continue to merge; else error 07 |

---

## 7. State Transitions

The module does not change batch status itself. It only reads batches in status 'N' and hands the merge to SXM662. Batch status transitions (new -> approved -> processed) are owned by the payroll batch maintenance programs, outside this module.

---

## 8. Business Rules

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

## 9. User Stories

### US-001 | Merge examiner fees into a new adjustment batch

**As a** finance/payroll user,
**I want to** create a new teacher payroll adjustment batch of type Examiner Fee and merge the YMS examiner fees for a chosen exam period into it,
**So that** examiner fees are paid together with the regular teacher payroll run.

**Acceptance Criteria:**
- Pressing Cmd09 creates a new adjustment batch through the standard batch-creation routine, forced to adjustment type '3' (Examiner Fee) and the current target payroll period.
- A confirmation window shows the newly created batch number; Cmd07 closes it.
- The target payroll period shown on the screen is computed from the school's payroll processing dates: when today's day has reached/passed the processing day, the period rolls to the next month (December rolls to January of the next year).
- After entering the batch number and the exam period (YYYYMM) and pressing Enter, all validation rules run; on success the merge is delegated to the companion processor SXM662 (school number, target period, exam period, batch number).
- The merge algorithm inside SXM662 is not in the staged source: Unable to determine from source code.

### US-002 | Search for an existing adjustment batch to merge into

**As a** finance/payroll user,
**I want to** search for an existing payroll batch number instead of typing it,
**So that** I can merge examiner fees into the right batch without transcription errors.

**Acceptance Criteria:**
- Pressing Cmd03 opens the standard payroll batch search for the user's school and current period (STC544).
- When a batch is returned, it is validated immediately (existence, status, period, school authority, type) and any failure is shown as a message.
- Cmd01 exits the module at any time.

### US-003 | Control which batch periods and batch types may receive examiner fees

**As a** payroll administrator,
**I want** the system to refuse merges into batches that are not new, not for the current payroll period, or not of Examiner Fee type,
**So that** examiner fee amounts are never mixed into the wrong payroll batch.

**Acceptance Criteria:**
- A batch whose status is not 'N' (new) is refused with "Batch# is not 'NEW Adjustment Batch', access not allowed!".
- A batch whose payroll month does not equal the computed target period is refused with "Payroll Batch selected is not for current Payroll Period."
- A batch whose transaction type is not '3' (Examiner Fee) is refused with "Payroll Batch is NOT for Examiner Fee, Merge not allowed."
- A batch number that does not exist on the payroll transaction header is refused with "Payroll Batch does not exist."
- The signed-on user's authority for the batch's school is re-checked; failure shows "You have no authority to access the Payroll Batch !".

### US-004 | See clear messages when a merge cannot proceed

**As a** school administration user,
**I want** every refusal to show a plain-language message on the screen,
**So that** I can correct the input immediately.

**Acceptance Criteria:**
- Eight distinct messages cover all refusal reasons (blank batch number; not-new batch; no authority; wrong period; wrong type; blank exam period; invalid exam period; batch does not exist).
- Messages appear in red on the screen and the module stays open for correction.
- The exam period must not be blank and must be a valid first-of-month date within the allowed year range (checked via SGM525 and DAT506).

---

## 9A. Embedded ERD (Business View)

> **Module:** Merge YMS Examiner Fee To AdjBatch (SXM661CL / SXM661)
> **System:** Yamaha Music (Asia) AS/400
> **Physical Files:** STCPRH, SGMTRD, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Payroll Transaction Header | STCPRH | Batch Number | The teacher payroll adjustment batch the examiner fees are merged into; validated on status, period, school authority, and type |
| Payroll Processing Dates | SGMTRD | Processing Yr/Mth | Per-month payroll/royalty processing day; drives computation of the target payroll period |
| Menu Control | MENUCTL | (control record) | Standard menu-control fields referenced by the screen |

### 9A.2 Entity Definitions

#### 9A.2.1 Payroll Transaction Header (STCPRH)

Teacher payroll batch header -- unique key on Batch Number. This module reads it to validate the selected batch.

| Field | Type | Business meaning |
|---|---|---|
| Batch Number (STPNUM) | 8-digit number, PK | Teacher payroll batch number |
| School Number (STRNUM) | 3-digit number | Store/school the batch belongs to |
| Payroll Month (STPMTH) | 6-digit number | Payroll period of the batch, YYYYMM |
| Batch Amount (STPBAM) | 9,2 decimal | Total amount of the payroll batch |
| Transaction Type (STPTYP) | 1 character | Payroll transaction type; '3' = Examiner Fee |
| Transaction Status (STPSTS) | 1 character | 'N' = new/unapproved; other values = approved/processed |
| Created Date/Time/By | 8 + 6 + 5 | Creation stamp |
| Approved Date/Time/By | 8 + 6 + 5 | Approval stamp |
| Processed Date/Time/By | 8 + 6 + 5 | Processing stamp |

#### 9A.2.2 Payroll Processing Dates (SGMTRD)

Per-month processing calendar, keyed on Processing Yr/Mth.

| Field | Type | Business meaning |
|---|---|---|
| Processing Yr/Mth (SGMYMN) | 6-digit number, PK | Year/month the dates apply to |
| Payroll Processing Day (SGMPRD) | 2-digit number | Day of month the payroll is processed |
| Royalty Processing Day (SGMRYD) | 2-digit number | Day of month royalties are processed |
| Description (SGMDSC) | 60 characters | Free-text description |
| Creation / Update stamps | date/time/user | Audit fields |

#### 9A.2.3 Menu Control (MENUCTL)

Standard menu-control record shared by all menu screens. Referenced by the screen for control fields; no module-specific fields.

| Field | Type | Business meaning |
|---|---|---|
| Menu control fields | per MENUCTL definition | Standard control record referenced by the display file |

### 9A.3 Relationship Descriptions

- **PAYROLL_PROCESSING_DATES -> PAYROLL_TRANSACTION_HEADER:** each processing-date month defines whether the current day has passed the payroll processing day, which selects the target payroll period that a new/selected adjustment batch must belong to.
- **PAYROLL_TRANSACTION_HEADER -> EXAM_FEE_PAY_RECORDS:** the merge processor (SXM662) attaches YMS examiner fee pay records for the chosen exam period to the selected adjustment batch. Cardinality: one batch header receives many fee records (structure of the fee records: Unable to determine from source code -- SXM662 not staged).

### 9A.4 Key Design Notes

- STCPRH is accessed by CHAIN on the batch number only; no other key use in this module.
- SGMTRD is accessed by CHAIN on the current month (YYYYMM of the system date).
- The batch header's School Number is reused for the in-session authority check (SGM527), not re-entered by the user.
- The screen (SXM661FM) offers two inputs: Payroll Batch Number and Exam Period (YYYYMM); the target Teacher Payroll Yr/Mth is display-only.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    PAYROLL_PROCESSING_DATES ||--o{ PAYROLL_TRANSACTION_HEADER : "defines period for"
    PAYROLL_TRANSACTION_HEADER ||--o{ EXAM_FEE_PAY_RECORDS : "receives merge of"
    PAYROLL_TRANSACTION_HEADER {
        string BatchNumber PK
        string SchoolNumber
        string PayrollMonth
        decimal BatchAmount
        string TransactionType
        string TransactionStatus
        string CreatedDate
        string ApprovedDate
        string ProcessedDate
    }
    PAYROLL_PROCESSING_DATES {
        string ProcessingYearMonth PK
        string PayrollProcessingDay
        string RoyaltyProcessingDay
        string Description
    }
    EXAM_FEE_PAY_RECORDS {
        string SchoolNumber
        string ExamPeriod
        string TargetPayrollBatch
        decimal Amount
    }
```

Note: EXAM_FEE_PAY_RECORDS is a business view of the records written by the companion merge processor SXM662. Its physical structure and behaviour are not in the staged source: Unable to determine from source code.

---

## 10. Validation Rules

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

## 11. Business Objects

| Object | Description |
|---|---|
| Teacher Payroll Adjustment Batch | Payroll batch of type Examiner Fee that receives merged fee amounts |
| Exam Period | YYYYMM period whose examiner fee pay is merged |
| Target Payroll Period | Computed next/next payroll month based on the processing day |

---

## 12. Database Analysis

### 12.1 STCPRH -- Teacher Payroll Transaction Header

Keyed file, unique on batch number. Read-only in this module (CHAIN for validation). Fields: see 9A.2.1.

> **Figure 4 -- ERD (batch header focus)**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    PAYROLL_PROCESSING_DATES ||--o{ PAYROLL_TRANSACTION_HEADER : "defines period for"
    PAYROLL_TRANSACTION_HEADER ||--o{ EXAM_FEE_PAY_RECORDS : "receives merge of"
    PAYROLL_TRANSACTION_HEADER {
        string BatchNumber PK
        string SchoolNumber
        string PayrollMonth
        decimal BatchAmount
        string TransactionType
        string TransactionStatus
    }
```

### 12.2 SGMTRD -- Teacher Payroll/Royalty Processing Dates File

Keyed on processing year/month. Read-only: supplies the payroll processing day used for period computation. Fields: see 9A.2.2.

### 12.3 MENUCTL -- Menu Control

Input disk file referenced by the screen for standard control fields.

---

## 13. Data Flow

1. Signed-on user -> SXM661CL -> SGM580 authority check.
2. System date -> period computation via SGMTRD.
3. User input (batch number, exam period) -> validation against STCPRH and SGM527.
4. Validated parameters (school number, target period, exam period, batch number) -> SXM662 merge processor.

---

## 14. User Interface Analysis

### 14.1 Screen 1 (SCRN1) -- Merge YMS Examiner Fee Pay To Adjustment

| Field | Position | Behaviour |
|---|---|---|
| Date | row 1 col 71 | System date with century, display only |
| Time | row 2 col 71 | System time, display only |
| Teacher Payroll Yr/Mth | row 8 col 40 | Computed target period, display only |
| Payroll Batch Number | row 12 col 40 | Input, zero-suppressed 8-digit |
| Exam Period | row 10 col 40 | Input, YYYYMM, underlined |
| Error message | row 19 col 11 | Red message line |
| Cmd line | rows 22-23 | Cmd01 Return, Cmd03 Search Batch#, Cmd07 Accept, Cmd09 Crt New Batch# |

### 14.2 Screen 2 (SCRN2) -- Created Batch Confirmation Window

Popup window showing "You have created Teacher Adjustment" and the new batch number (display only). Cmd07 closes the window and returns to the main screen.

---

## 15. Reports

No reports are produced by this module.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority check (CLP) | BIBASSRC/CTLSRC |
| DAT508 | Get system date with century | _SUBPROGRAMS |
| DAT507 | Date format conversion | _SUBPROGRAMS |
| DAT506 | Date year-range validation | _SUBPROGRAMS |
| STC544 | Payroll batch search | _SUBPROGRAMS |
| STC543 | Payroll batch creation | _SUBPROGRAMS |
| SGM525 | Date validity check | _SUBPROGRAMS |
| SGM527 | User authority for a school | _SUBPROGRAMS |
| SXM662 | Merge processor | Not found in staging |

### 16.2 Display Files

| File | Records | Use |
|---|---|---|
| SXM661FM | SCRN1, SCRN2 | Main merge screen + created-batch window |

---

## 17. Error Handling

All error paths set an indicator and load one of eight predefined messages into the red message line, then return to the main screen. Indicators 21 (batch-level errors) and 22 (exam-period errors) drive the highlight/protection attributes on the batch and exam-period fields.

---

## 18. Security

- Entry: SGM580 school user authority check in SXM661CL (PRGNM 'SXM661', MINLVL 1); module does not start unless the cancel code is 'OK'.
- In-session: SGM527 checks the user's authority for the school on the selected batch before the merge.
- No other security paths exist.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[YMS Examination Menu] --> CLP[SXM661CL controller]
    CLP --> AUTH[SGM580 authority check]
    CLP --> MAIN[SXM661 main screen]
    MAIN --> D1[DAT508 and DAT507 date services]
    MAIN --> D2[DAT506 year range check]
    MAIN --> SRCH[STC544 batch search]
    MAIN --> CRT[STC543 batch creation]
    MAIN --> DV[SGM525 date validity]
    MAIN --> AC[SGM527 school authority]
    MAIN --> MRG[SXM662 merge processor not staged]
```

| Level | Program | Role |
|---|---|---|
| 0 | SXM661CL | Controller / authority wrapper |
| 1 | SXM661 | Main screen and validation |
| 2 | SGM580, DAT508, DAT507, DAT506, STC544, STC543, SGM525, SGM527, SXM662 | Services and merge processor |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM661CL] --> RPG[SXM661]
    RPG --> DSPF[SXM661FM display file]
    RPG --> F1[(STCPRH)]
    RPG --> F2[(SGMTRD)]
    RPG --> F3[(MENUCTL)]
    RPG --> P1[SGM580]
    RPG --> P2[DAT508 DAT507 DAT506]
    RPG --> P3[STC544 STC543]
    RPG --> P4[SGM525 SGM527]
    RPG --> P5[SXM662]
```

---

## 21. Logical Architecture

Presentation layer: SXM661FM (two records). Control layer: SXM661CL authority wrapper. Application layer: SXM661 (period computation, validation, delegation). Integration layer: shared utilities plus the SXM662 merge processor. Data layer: STCPRH, SGMTRD, MENUCTL.

---

## 22. Diagram Index

| Figure | Section | File |
|---|---|---|
| fig1_process_flow | 5.2 | diagrams/fig1_process_flow.jpg |
| fig2_component_graph | 20 | diagrams/fig2_component_graph.jpg |
| fig3_call_hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| fig4_erd | 9A.5, 12.1 | diagrams/fig4_erd.jpg |

---

## 23. Technical Observations

### 23.1 Code Complexity

Low-to-moderate: single loop with command-key dispatch and one validation subroutine. The period computation (processing-day rollover with month carry) is the most delicate logic.

### 23.2 Notable Patterns

- Standard command-key menu screen pattern (Cmd01/03/07/09) shared across the YMS family.
- Error text table coded in O-spec positions 1-60 with message codes 01-08.
- Indicators 21/22 gate field protection and highlight per error class.

### 23.3 Missing Documentation

- SXM662 is not staged in the mirror; merge behaviour: Unable to determine from source code.
- No specification exists for adjustment type codes beyond type '3' = Examiner Fee (inferred from the message text and the forced ADJTYP parameter).

### 23.4 Commented-out / removed code

- No commented-out (column 7 '-') executable code was found in SXM661.RPG.
- Anomaly (not commented code): in the SGMTRD chain (lines 48-54), the NOT-found branch copies SGMPRD into the processing day while the FOUND branch raises error message 05 ("Payroll Batch is NOT for Examiner Fee, Merge not allowed"). This appears inverted relative to business intent (a missing processing-date record should normally be the error). Documented verbatim from source; business impact depends on SXM662, which is not staged.
- File header comment block contains stray separator characters typical of fixed-format sources; no logic impact.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Description | Availability |
|---|---|---|
| STCPRH | Teacher Payroll Transaction Header | Available (staged definition) |
| SGMTRD | Teacher Payroll/Royalty Processing Dates File | Available (staged definition) |
| MENUCTL | Menu Control | Available (CTLSRC) |
| SXM661FMCF | Workstation file (SXM661FM) | Available (staged display file) |

### A.2 Programs

| Program | Availability |
|---|---|
| SXM661 | Available |
| SXM661CL | Available |
| SGM580 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available (_SUBPROGRAMS) |
| DAT506 | Available (_SUBPROGRAMS) |
| STC543 | Available (_SUBPROGRAMS) |
| STC544 | Available (_SUBPROGRAMS) |
| SGM525 | Available (_SUBPROGRAMS) |
| SGM527 | Available (_SUBPROGRAMS) |
| SXM662 | **Not found** |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM661FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

11 programs referenced (10 available, 1 not found: SXM662). 3 database files plus 1 workstation file.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SXM661.RPG | 245 | 01_SOURCE_FILE\SXM661_Merge_YMS_Examiner_Fee_To_AdjBatch\SXM661.RPG |
| SXM661CL.CLP | 31 | 01_SOURCE_FILE\SXM661_Merge_YMS_Examiner_Fee_To_AdjBatch\SXM661CL.CLP |
| SXM661FM.DSPF | 84 | 01_SOURCE_FILE\SXM661_Merge_YMS_Examiner_Fee_To_AdjBatch\SXM661FM.DSPF |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Built fresh from staged sources per S401-S450 sections 1-8 and S451-S500 batch instructions |

---

## Appendix D: Program Call Matrix

### SXM661CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Authority check (PRGNM 'SXM661') | BIBASSRC/CTLSRC |
| SXM661 | Start main program with school/user number | staged (this module) |

### SXM661.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | Get system date with century | _SUBPROGRAMS |
| DAT507 | Date conversion (DMY<->YMD) | _SUBPROGRAMS |
| DAT506 | Exam period year-range check | _SUBPROGRAMS |
| STC544 | Batch search (Cmd03) | _SUBPROGRAMS |
| STC543 | Batch creation (Cmd09, type '3') | _SUBPROGRAMS |
| SGM525 | Exam period date validity | _SUBPROGRAMS |
| SGM527 | School authority re-check (CHKACC) | _SUBPROGRAMS |
| SXM662 | Merge examiner fees into batch | Not found |