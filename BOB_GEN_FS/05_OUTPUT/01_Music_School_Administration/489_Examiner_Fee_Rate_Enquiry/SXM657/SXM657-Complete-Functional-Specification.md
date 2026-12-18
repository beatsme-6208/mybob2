# SXM657 -- Examiner Fee Rate Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.1 and Section 9A |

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

The Examiner Fee Rate Enquiry module (S489) lets authorised School Users review the
examiner fee rates maintained per exam grade. The controller (SXM657CL) performs a
School User (SGM580) authentication check with minimum access level 1 before launching
the programme. The list is positioned from a starting Exam Grade code, filtered by
record status (all / currently effective / not currently effective, based on the fee
rate's start and end dates), and shows grade name, grade description, fee-rate start
and end dates, fee amount, and fee type. Each row can be opened in a detail view
(Sel 'I') showing the fee-type description and the full create/update audit trail with
user names resolved from the School User master. When the program is called in
maintenance mode (flag 'M'), a row can be picked (Sel 'X') and the grade number and
fee-rate effective date are returned to the caller.

The module is read-only. The central file (SXMERF) and the grade masters (SGMGRD,
SGMGRDL1) are not staged.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM657CL.CLP | 01_SOURCE_FILE\SXM657_Examiner_Fee_Rate_Enquiry\ | Controller (auth + launch) |
| SXM657.RPG | same folder | Main program |
| SXM657FM.DSPF | same folder | Display file (SCRN1-SCRN4) |

### 1.2 Scope

In scope: authentication gate, list browse, status filtering, grade positioning, detail
view, selection return. Out of scope: full SXMERF/SGMGRD layouts (not staged), the
identity of the maintenance-mode caller.

---

## 2. Program Overview

### 2.1 SXM657CL (Controller, CLP)

Created by TayLH, 26/10/2015 (header comment). Retrieves the user profile (RTVUSRPRF),
calls SGM580 with 'SCH', the user profile, MINLVL=1, the internal user number, the user
level, PRGNM='SXM657', the cancel code, school number, and special level. If the
returned cancel code is not 'OK', the program ends. Otherwise SXM657 is called with
grade 0, effective date 0, and flag 'I'.

### 2.2 SXM657 (RPG)

Program header: created 26/10/2015 TAYLH; modified 15/08/2019 (display of the effective
date changed from YMD to DMY). OPM RPG with a workstation file (SXM657FM), a 5-element
error-message array, and subroutines NEWOPT / LDSFLE / DSPDTL. Opens MENUCTL, SCHUSR,
SXMERF, SGMGRD, SGMGRDL1 -- all input (read-only). PLIST parameters: Grade Number
(6), Effective Date (8), Mode Flag (1: 'I' or 'M'). Flag 'M' turns on the selection
key (indicator 11).

### 2.3 SXM657FM (Display File)

Four record formats: SCRN1 (control, subfile controller for SCRN2), SCRN2 (subfile
row, page size 13, file size 14), SCRN3 (footer/overlay with error line and command
keys), SCRN4 (fee rate detail screen).

---

## 3. Functional Specification

### 3.1 Authentication Gate

SXM657CL retrieves the IBM i user profile and calls SGM580 (School User authority
check) with program name 'SXM657' and minimum level 1. A non-'OK' result ends the
program silently.

### 3.2 Startup and Mode Handling

SXM657 accepts Grade Number, Effective Date, and Mode Flag. Flag 'M' (maintenance
caller) turns on indicator 11, which shows the 'X - Sel Rec' key. The menu controller
always sends grade 0, date 0, flag 'I' (enquiry mode, selection key hidden). The system
date (with century) is retrieved via DAT508 and converted to YYYYMMDD via DAT507 for
filtering.

### 3.3 List Screen (SCRN1/SCRN2/SCRN3)

Search fields: "Start from Exam Grade :" (grade-code entry, with the resolved numeric
grade number displayed beside it) and a Record Status field (blank = all; A = active;
I = inactive). The subfile lists rows: Grade (name), Grade Description, Start Date,
End Date, Examiner Fee Rate ($), Rate Type. The list is built grade by grade: for each
exam grade in order from the positioned start, every fee-rate record attached to that
grade is written if it passes the status filter.

### 3.4 Grade Positioning (NEWOPT)

The entered grade code is chained against the grade lookup view (SGMGRDL1): when found,
the numeric grade number is stored for display and positioning; when not found (or
blank), the number resolves to zero and the list starts from the beginning of the
grade file.

### 3.5 Status Validation and Filter Semantics

On Enter the status value is validated: blank, A, or I; anything else raises "Please
key in A=Active, I-Inactive or Blank only !". Row filtering compares each record's
effective date and end date with the system date (an End Date of 0 is treated as
99999999):

- Status A: skip rows whose start date is after today or whose end date is before today
  (currently effective only).
- Status I: skip rows whose start date is on or before today AND whose end date is on
  or after today (NOT-currently-effective only).
- Blank: keep all rows.

### 3.6 Detail View (Sel 'I')

Chains the fee-rate record on Grade Number + Effective Date, resolves the grade name
and description (SGMGRD), the fee-type description (business table SXFTYP via TBLF04),
the Create By name and Update By name (SCHUSR), and converts all dates with DAT507.
Displays SCRN4; Cmd01 returns to the list.

### 3.7 Selection Return (Sel 'X')

Only when indicator 11 is on (maintenance mode): copying the row's grade number and
fee-rate effective date into the program's parameter fields and ending the program
hands the pick back to the calling maintenance program. The caller's identity is not
determinable from the staged source.

---

## 4. Logical Application Structure

```
SXM657CL
  -> RTVUSRPRF -> SGM580 (auth gate, MINLVL=1, PRGNM='SXM657')
  -> SXM657        (grade 0, date 0, flag 'I')
       startup     : mode flag, date retrieval (DAT508, DAT507)
       NEWOPT      : resolve grade code -> grade number; position SGMGRDL1; clear subfile
       LDSFLE      : nested loops -- READ grades outer, SETLL/READE SXMERF inner,
                     status filter, DAT507 date conversion, WRITESCRN2
       DSPDTL      : detail screen (chains SXMERF/SGMGRD/SCHUSR, TBLF04 SXFTYP)
       selection   : 'I' -> DSPDTL ; 'X' (flag 'M') -> return to caller
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. SXM657CL checks the School User registration (SGM580, MINLVL=1); on failure the
   program ends silently.
2. SXM657 opens in enquiry mode: the selection key is hidden; the list starts from the
   first exam grade.
3. The user can enter a starting Exam Grade, set the status filter (blank/A/I), view a
   row's detail (Sel I), or -- in maintenance mode only -- pick a row (Sel X) which
   returns the grade number and fee-rate effective date and ends the program.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Examiner Fee Rate Enquiry] --> B{SGM580 School User check, minimum level 1, program SXM657}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM657 called with grade 0, date 0, flag I]
    D --> E[Enquiry mode: X-Select key hidden]
    E --> F[SCRN1 opens, list positioned at first grade]
    F --> G{User action}
    G -- Cmd01 Return --> H[Exit module]
    G -- Enter with status --> I{Status blank, A, or I?}
    I -- no --> J[Error: Please key in A=Active, I-Inactive or Blank only] --> F
    I -- yes --> K[Reload list from entered grade with filter] --> F
    G -- Enter with grade code --> L[Resolve grade number, reposition list] --> F
    G -- Sel I --> M[Open detail screen SCRN4 with type description and audit trail] --> F
    G -- Sel X in maintenance mode --> N[Return grade number and effective date to caller and end]
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Controller auth | SGM580 returns CANCOD <> 'OK' | Program ends silently |
| Mode | Flag = 'M' | SETON 11 (show 'X - Sel Rec' key); else key hidden |
| Grade positioning | Grade code CHAIN SGMGRDL1 hit | INCDE = resolved grade number |
| Grade positioning | CHAIN miss or blank code | INCDE = 0; list starts from the beginning |
| Status validity | Status not blank/A/I | ERR,1 "Please key in A=Active, I-Inactive or Blank only !", indicator 22 |
| Row filter (A) | Start > today OR End < today | Row skipped (not currently effective) |
| Row filter (I) | Start <= today AND End >= today | Row skipped (currently effective) |
| Open-ended end date | End Date = 0 | Treated as 99999999 for filtering |
| Selection | Sel = 'I' | Detail screen |
| Selection | Sel = 'X' AND indicator 11 on | Return grade number + effective date to caller, end |

---

## 7. State Transitions

None. The module is a read-only enquiry; it does not change any business record state.

---

## 8. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only registered School Users with access level 1 or higher can open this
module. The controller retrieves the IBM i user profile and calls SGM580 with the
program name 'SXM657' and minimum level 1 before launching SXM657. If the check fails,
the program ends silently.

Source: SXM657CL.CLP lines 9, 16, 23-26.

### BR-002: Enquiry Mode Versus Maintenance-Selection Mode

**Rule:** The program accepts a mode flag: 'I' (enquiry, the menu path) or 'M' (called
by a maintenance program). In 'M' mode the 'X - Sel Rec' key is shown and selecting a
row returns the grade number and the fee-rate effective date to the caller before
ending. In 'I' mode the 'X' key is hidden.

Source: SXM657.RPG lines 27, 49-52, 98-106; SXM657CL.CLP line 6.

### BR-003: Starting Exam Grade Positions the List

**Rule:** The entered Exam Grade code is looked up in the grade lookup view; when found
the numeric grade number is displayed and the list is positioned at that grade; when
not found (or blank) the resolved number shows zero and the list starts from the
beginning.

Source: SXM657.RPG lines 124-136.

### BR-004: Record Status Filter Must Be Blank, A, or I

**Rule:** Only blank (all), A (active), or I (inactive) are accepted; any other value
is rejected with "Please key in A=Active, I-Inactive or Blank only !".

Source: SXM657.RPG lines 67-73, 287-288.

### BR-005: Status Filter Semantics (Currently Effective Versus Not)

**Rule:** End Date 0 means open-ended (treated as 99999999 for filtering). A shows
records effective today (start <= today AND end >= today); I shows only records NOT
currently effective; blank shows all.

Source: SXM657.RPG lines 158-177.

### BR-006: List Rows Combine Grade and Fee-Rate Data

**Rule:** The list is built grade by grade: every fee-rate record of each grade, from
the positioned start, is listed with grade name, description, start/end dates, amount,
and type. Dates stored YYYYMMDD are displayed DD/MM/YYYY (change of 19 Aug 2015 per
the source header).

Source: SXM657.RPG lines 141-205, 179-194.

### BR-007: Detail View (Sel 'I') Shows the Full Rate Record and Audit Trail

**Rule:** The detail chains the fee-rate record on Grade Number + Effective Date and
shows the grade code/name/description, start/end dates, amount, fee type with
description (SXFTYP via TBLF04), and both audit trails with names resolved from the
School User master.

Source: SXM657.RPG lines 209-282.

### BR-008: Open-Ended End Dates Are Stored as Zero

**Rule:** End Date = 0 means open-ended; for filtering 0 is treated as 99999999. The
exact on-screen rendering of a zero date: Unable to determine from source code.

Source: SXM657.RPG lines 159-163, 186-191.

### BR-009: The List Is Loaded in a Single Pass

**Rule:** The load routine reads every grade from the positioned start and every
qualifying fee-rate record in one pass. No explicit row cap exists in the load routine;
the subfile page size is 13. Roll-key paging beyond the loaded pass: Unable to
determine from source code (no roll-key handler in the mainline).

Source: SXM657.RPG lines 141-205; SXM657FM.DSPF lines 32-33.

### BR-010: Read-Only Module

**Rule:** The module performs no database writes. The 'X' selection only copies values
into the program's parameter fields in memory.

Source: SXM657.RPG (all file opens are input-only).

---

## 9. User Stories

### US-001 | Secure Access to the Examiner Fee Rate Enquiry

**As a** Examination Administration user,
**I want to** have my School User registration verified before the enquiry opens,
**so that** only authorised users can review examiner fee information.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM657CL, then the controller
  retrieves my user profile and calls SGM580 with program name 'SXM657' and minimum
  access level 1.
- Given my registration passes, then SXM657 is called (grade 0, date 0, flag 'I') and
  the screen opens.
- Given my registration fails, then the program ends silently and I return to the menu.
- Given the access level: hardcoded at 1 in the controller.

### US-002 | Browse Examiner Fee Rates with Status Filtering and a Starting Grade

**As a** Examination Administration user,
**I want to** page through examiner fee rates per exam grade and filter them by record
status,
**so that** I can review currently effective, future, and expired fee rates separately.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the list is displayed: each row shows Grade (name), Grade Description, Start
  Date, End Date, Examiner Fee Rate ($), and Rate Type.
- Given I enter a starting Exam Grade code and press Enter: the numeric grade number is
  displayed and the list is positioned at that grade; unknown/blank codes start the list
  from the beginning without an error.
- Given status A: only currently effective fee rates are shown (open-ended counts as
  effective indefinitely).
- Given status I: only NOT-currently-effective rates are shown.
- Given blank status: all rates are shown.
- Given any other status: "Please key in A=Active, I-Inactive or Blank only !" is
  shown.
- Given the list load: grades are read in order from the positioned start and all
  qualifying fee-rate records of each grade are written in a single pass (page size 13).

### US-003 | View the Detail of One Fee-Rate Record

**As a** Examination Administration user,
**I want to** open a full detail view of one fee-rate record,
**so that** I can see the fee type description and the complete audit trail.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type 'I' on a row and press Enter: the detail screen (SCRN4) opens.
- Given the detail screen: it shows Exam Grade code and name/description, Fee Rate Start
  and End Dates, the fee amount, Fee Rate Type with description (SXFTYP), Create By
  (name) with date/time, and Update By (name) with date/time.
- Given Cmd01 on the detail screen: I return to the list.

### US-004 | Return a Selected Fee Rate to a Calling Program

**As a** Maintenance-program user (indirect),
**I want to** pick a fee-rate row so the calling program receives the grade number and
the fee-rate effective date,
**so that** the calling screen can continue with the picked rate.

**Priority:** P2 -- Nice to Have | **Confidence:** Medium (caller not identified)

#### Acceptance Criteria

- Given flag 'M' (maintenance mode) and I type 'X' on a row: the program returns the
  grade number and fee-rate effective date to the caller and ends.
- Given the menu path (flag 'I'): the 'X' key is hidden.
- Given the calling program's identity: Unable to determine from source code.

---

## 9A. Embedded ERD (Business View)

> **Module:** Examiner Fee Rate Enquiry (SXM657CL / SXM657)
> **Physical Files:** SXMERF, SGMGRD, SGMGRDL1, SCHUSR, MENUCTL

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examiner Fee Rate | SXMERF | Not staged | Grade Number + Effective Date | Central; browsed per grade; detail chained on full key; read-only |
| Exam Grade Master | SGMGRD | Not staged | Grade Number | Grade Name and Grade Description |
| Exam Grade Lookup View | SGMGRDL1 | Not staged | Grade Code (inferred) | Code lookup and positioned browse over SGMGRD |
| School User Master | SCHUSR | _SUBPROGRAMS | School User Number | Create/Update By name resolution |
| System Control | MENUCTL | CTLSRC (_SUBPROGRAMS) | Key 1 | Screen header/footer |

### 9A.2 Entity Definitions

#### 9A.2.1 Examiner Fee Rate (SXMERF)

**Purpose:** One examiner fee rate per exam grade with effective date, optional end
date (0 = open-ended), amount, type, and full create/update audit fields. Read-only.

> **Gap:** file source not staged; fields below are provable from SXM657.RPG usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXFGRN | Numeric 6,0 (inferred) | Key 1 (inferred) | References Exam Grade Master |
| Effective Date | SXFEDT | Numeric 8,0 | Key 2 (inferred) | YYYYMMDD; fee rate start date |
| End Date | SXFNDT | Numeric 8,0 | -- | 0 = open-ended; 99999999 when filtering |
| Fee Amount | SXFEEA | Numeric 7,2 (inferred) | -- | $ display (detail 7Y2, list 5Y2) |
| Fee Type | SXFTYP | Character (inferred) | -- | Validated against business table SXFTYP |
| Created By | SXFCID | Numeric (inferred) | -- | Resolved to a name via SCHUSR |
| Created Date | SXFCDT | Numeric 8,0 (inferred) | -- | Detail screen |
| Created Time | SXFCTI | Numeric 6,0 (inferred) | -- | Detail screen |
| Updated By | SXFUID | Numeric (inferred) | -- | Resolved to a name via SCHUSR |
| Updated Date | SXFUDT | Numeric 8,0 (inferred) | -- | Detail screen |
| Updated Time | SXFUTI | Numeric 6,0 (inferred) | -- | Detail screen |

Key facts: inner browse positions by Grade Number (SETLL/READE); detail chains on
Grade Number + Effective Date; one grade can carry many rate records; no writes.

#### 9A.2.2 Exam Grade Master (SGMGRD)

> **Gap:** file source not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | Unable to determine from source code | Numeric 6,0 (inferred) | PK (inferred) | Chain key; outer-list key |
| Grade Name | SXMGNM | Character 8 | -- | List and detail |
| Grade Description | SXMGDS | Character (inferred) | -- | List and detail |

#### 9A.2.3 Exam Grade Lookup View (SGMGRDL1)

> **Gap:** definition not staged; lookup key inferred from CHAIN-by-code usage.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | Unable to determine from source code | Character | Key (inferred) | On-screen grade value |
| Grade Number | Unable to determine from source code | Numeric 6,0 (inferred) | -- | Resolved number (INCDE) |

#### 9A.2.4 School User Master (SCHUSR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School User Number | Unable to determine from source code | Numeric 5,0 (inferred) | PK (inferred) | Chain key from audit fields |
| School User Name | SCHNAM | Character 30 | -- | Create By / Update By display |

#### 9A.2.5 System Control (MENUCTL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header |
| Screen Title | CTLSCR | Character 78 | Screen footer |

### 9A.3 Relationship Descriptions

All relationships are application-enforced only; no database-level constraints are
provable from the staged sources.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examiner Fee Rate | Exam Grade Master | SXMERF -> SGMGRD | Many-to-one, read-only | Confirmed | Fee rate references a Grade Number |
| R-002 | Exam Grade Lookup View | Exam Grade Master | SGMGRDL1 -> SGMGRD | One-to-one (logical view) | Confirmed (from usage) | Code lookup / positioned browse over grade data |
| R-003 | Examiner Fee Rate | School User Master | SXMERF -> SCHUSR | Many-to-one (conditional) | Confirmed | Create/Update By name resolution |
| R-004 | Examiner Fee Rate | System Control | SXMERF -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text |

### 9A.4 Key Design Notes

- 2-part composite key (Grade Number + Effective Date); one grade, many rate records.
- Read-only module; the 'X' selection returns values in memory only.
- Nested browse: grades outer, fee rates inner; End-Date-zero = open-ended.
- Dates stored YYYYMMDD, displayed DD/MM/YYYY via DAT507.
- Grade-code lookup is best-effort (unknown code -> number 0, list from start).

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINER_FEE_RATE {
        numeric GradeNumber FK
        numeric EffectiveDate
        numeric EndDate
        numeric FeeAmount
        string FeeType
        numeric CreateBy
        numeric CreateDate
        numeric CreateTime
        numeric UpdateBy
        numeric UpdateDate
        numeric UpdateTime
    }
    EXAM_GRADE_MASTER {
        numeric GradeNumber PK
        string GradeName
        string GradeDescription
    }
    EXAM_GRADE_LOOKUP_VIEW {
        string GradeCode
        numeric GradeNumber
    }
    SCHOOL_USER_MASTER {
        numeric SchoolUserNumber PK
        string SchoolUserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_GRADE_LOOKUP_VIEW ||--|| EXAM_GRADE_MASTER : "view over grade master"
    EXAMINER_FEE_RATE }o--|| EXAM_GRADE_MASTER : "priced per exam grade"
    EXAMINER_FEE_RATE }o--o| SCHOOL_USER_MASTER : "created and updated by"
    SYSTEM_CONTROL ||--o{ EXAMINER_FEE_RATE : "screen header for"
```

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM657' | Program ends silently, no screen shown |
| V-002 | SCRN1 | Record Status (Enter) | Must be blank, A, or I | "Please key in A=Active, I-Inactive or Blank only !" |
| V-003 | SCRN1 | Exam Grade code (Enter) | Looked up in SGMGRDL1 for display | Not found: numeric grade shows zero; list starts from the beginning (no error) |

---

## 11. Business Objects

| Object | Type | Notes |
|---|---|---|
| Examiner fee rate record | Business record (SXMERF) | Grade + effective date + end date + amount + type + audit |
| Record status filter | User selection | Blank / A / I against start/end dates |
| Mode flag | Parameter | 'I' enquiry / 'M' maintenance-selection |
| Selection payload | Return values | Grade Number, Effective Date (Sel 'X' path) |

---

## 12. Database Analysis

### 12.1 SXMERF -- Examiner Fee Rates (central)

Read-only. Outer loop positions by grade via SGMGRDL1; inner SETLL/READE reads that
grade's fee rates in Grade Number order. Status filter compares effective/end dates
with the system date (End Date 0 -> 99999999). Detail chains on Grade Number +
Effective Date. File definition not staged; layout above is usage-inferred.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINER_FEE_RATE {
        numeric GradeNumber FK
        numeric EffectiveDate
        numeric EndDate
        numeric FeeAmount
        string FeeType
        numeric CreateBy
        numeric CreateDate
        numeric CreateTime
        numeric UpdateBy
        numeric UpdateDate
        numeric UpdateTime
    }
    EXAM_GRADE_MASTER {
        numeric GradeNumber PK
        string GradeName
        string GradeDescription
    }
    EXAM_GRADE_LOOKUP_VIEW {
        string GradeCode
        numeric GradeNumber
    }
    EXAM_GRADE_LOOKUP_VIEW ||--|| EXAM_GRADE_MASTER : "view over grade master"
    EXAMINER_FEE_RATE }o--|| EXAM_GRADE_MASTER : "priced per exam grade"
```

### 12.2 SGMGRD / SGMGRDL1 / SCHUSR / MENUCTL

Read-only reference files (see Entity Definitions in section 9A). SCHUSR and MENUCTL
have staged definitions; SGMGRD and SGMGRDL1 do not.

---

## 13. Data Flow

1. Controller passes the authenticated user context to SGM580; on 'OK' it calls SXM657
   with grade 0, date 0, flag 'I'.
2. Program reads MENUCTL (header), retrieves the system date (DAT508/DAT507).
3. NEWOPT resolves the entered grade code via SGMGRDL1 and positions the grade file.
4. List load reads grades sequentially and each grade's fee rates from SXMERF,
   filtering by status, converting dates with DAT507.
5. Detail view chains SXMERF (2-part key), SGMGRD, TBLF04 (SXFTYP), and SCHUSR.
6. Sel 'X' writes the row's grade number and effective date back into the program
   parameters (return to caller); no database writes occur anywhere.

---

## 14. User Interface Analysis

### SCRN1 -- Search and List

Header: system name (MENUCTL), current date/time. Fields: "Start from Exam Grade :"
(grade-code entry with resolved numeric grade display) and Record Status (blank = all;
A = active; I = inactive). Subfile columns: Grade, Description, Start Date, End Date,
Examiner Fee Rate ($), Rate Type. Command keys: Cmd01 End; 'I-View Details' hint;
'X-Select Rec' shown only in maintenance mode. Error line on the SCRN3 overlay.

### SCRN4 -- Examiner Fee Rate Detail

Display-only: Exam Grade code and name/description, Fee Rate Start/End Dates,
Examiner Fee Rate amount ($), Fee Rate Type + description, Create By/Date/Time, Update
By/Date/Time. Cmd01 = Return.

---

## 15. Reports

No print function or printer file in the staged source.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (called by SXM657CL) | Available (SCSRC) |
| TBLF04 | Fee-type description lookup (business table SXFTYP) | Available (MMSRC) |
| DAT507 | Date format conversion (YMD->DMY) | Available (CTLSRC) |
| DAT508 | Retrieve current screen date with century | Available (staged in _SUBPROGRAMS) |

### 16.2 Display Files

SXM657FM (SCRN1, SCRN2, SCRN3, SCRN4) -- staged.

---

## 17. Error Handling

One application message: ERR,1 "Please key in A=Active, I-Inactive or Blank only !"
(invalid record status). ERR,2-ERR,5 are declared but never assigned. The controller's
auth failure is silent (no message). No MONMSG; IBM i system messages surface directly.

---

## 18. Security

School User (SGM580) check with MINLVL=1 and PRGNM='SXM657' in the controller; failure
ends the program silently. The module is read-only. Contrast with sibling exam
controllers SXM589CL and SXM546CL, which perform no check.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SXM657CL]
    CLP --> AUTH[SGM580 - School User check]
    CLP --> RPG[SXM657]
    RPG --> TBLF04[TBLF04 - table description]
    RPG --> DAT507[DAT507 - date conversion]
    RPG --> DAT508[DAT508 - screen date]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SXM657CL | Controller with auth gate |
| 1 | SXM657 | Main program |
| 2 | SGM580, TBLF04, DAT507, DAT508 | Utilities and auth |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[SXM657CL] --> RPG[SXM657]
    CLP --> AUTH[SGM580]
    RPG --> DSPF[SXM657FM display]
    RPG --> ERF[(SXMERF)]
    RPG --> GRD[(SGMGRD)]
    RPG --> GRD1[(SGMGRDL1)]
    RPG --> USR[(SCHUSR)]
    RPG --> CTL[(MENUCTL)]
    RPG --> UTIL[TBLF04 / DAT507 / DAT508]
```

---

## 21. Logical Architecture

Presentation: SXM657FM (list + detail). Control: SXM657 (browse, filter, selection
return) behind an SXM657CL authentication gate. Data: read-only access to SXMERF plus
grade masters and user master. Utilities: shared date and table programs. No
persistence layer beyond the IBM i files.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process Flow | Section 5.2 |
| fig2 | Component Dependency | Section 20 |
| fig3 | Call Hierarchy | Section 19 |
| fig4 | ERD | Section 12.1 / 9A.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Moderate: one control loop with indicator-driven handlers (Cmd01, status validation,
reload on change), a nested list-load routine (grades outer, fee rates inner), a detail
routine with multiple chains, and a selection handler gated by indicator 11. No writes.

### 23.2 Notable Patterns

- Controller-level SGM580 auth gate pattern (compare SXM546CL/SXM589CL which lack it).
- Dual-mode program ('I' enquiry / 'M' maintenance selection) gated by indicator 11.
- Open-ended date convention (End Date 0, filter sentinel 99999999).
- Nested keyed browse: sequential grade scan with inner SETLL/READE on the child file.

### 23.3 Missing Documentation

- SXMERF, SGMGRD, SGMGRDL1 file definitions not staged.
- The maintenance-mode caller for the 'M' path is not identifiable from staged source.

### 23.4 Commented-out / removed code

The header modification history records the 15/08/2019 change to display the effective
date in DMY format. No commented-out code blocks were found in the staged SXM657.RPG or
SXM657CL.CLP.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| SXMERF | Physical | Read (nested browse + detail chain) | Not found |
| SGMGRD | Physical | Read | Not found |
| SGMGRDL1 | Logical | Read (lookup + positioned browse) | Not found |
| SCHUSR | Physical | Read | Available (staged in _SUBPROGRAMS) |
| MENUCTL | Physical | Read | Available (CTLSRC; staged in _SUBPROGRAMS) |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (SCSRC) |
| TBLF04 | Available (MMSRC) |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available (staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM657FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

1 CLP + 1 RPG + 1 DSPF staged. 4 callee programs (all Available). 5 database files
(2 Available, 3 Not found).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Staged Path |
|---|---|
| SXM657CL.CLP | 01_SOURCE_FILE\SXM657_Examiner_Fee_Rate_Enquiry\ |
| SXM657.RPG | 01_SOURCE_FILE\SXM657_Examiner_Fee_Rate_Enquiry\ |
| SXM657FM.DSPF | 01_SOURCE_FILE\SXM657_Examiner_Fee_Rate_Enquiry\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S401_S450_DOC_BUILD_INSTRUCTIONS.md |
| 2.1 | December 2026 | Copy+adapt of the S448 set (448_Examiner_Fee_Rate_Enquiry); S-No metadata updated 448 -> 489; FS section 9A Embedded ERD verified present with full content |

---

## Appendix D: Program Call Matrix

### SXM657CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth check (MINLVL=1, PRGNM='SXM657') | BIBASSRC/SCSRC (Available) |
| SXM657 | Main programme (PARM &GRN &EFFDT &FLAG) | 01_SOURCE_FILE\SXM657_Examiner_Fee_Rate_Enquiry\ |

### SXM657.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | Screen date with century | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |
| DAT507 | Date conversion YMD->DMY | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg |
| TBLF04 | SXFTYP fee-type description | Available (MMSRC) |

---

*End of SXM657 Functional Specification -- Business View v2.0*
*Built from staged sources: SXM657CL.CLP, SXM657.RPG, SXM657FM.DSPF*
