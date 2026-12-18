# Teacher Adjustment Confirmation-HR
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business rules and functional behaviour of the Teacher
Adjustment Confirmation-HR module (STC793) in the Yamaha Music (Asia) AS/400 School
Administration system. It is written in business language for business analysts,
functional consultants, and operations managers.

Where behaviour cannot be directly observed from the supplied source code, this document
states: "Unable to determine from source code." No business rules, field names, or process
steps have been invented beyond what is present in the staged source files.

Screen references use the convention: (green-screen title: '...', DDS record format: SCRNx).

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

This module allows an authorised HR user to confirm or un-confirm approved teacher,
examiner, and incentive payroll adjustment records for a given payroll year/month. The
user searches for adjustments either by Teacher Number or by Payroll Batch Number, then
invokes either the Un-confirm search (Cmd 02) or the Confirm search (Cmd 03) to process
the matching records. Actual confirmation or un-confirmation is performed by sub-programs
STC794 (un-confirm) and STC795 (confirm).

The module also supports Teacher Token Incentive Adjustments (added October 2024) and
Exam Grade Incentive Adjustments (added April 2026).

| Property | Value |
|---|---|
| Module Name | Teacher Adjustment Confirmation-HR |
| Primary Program | STC793 |
| Controller | STC793CL |
| Screen File | STC793FM (DDS) |
| DDS Record Formats | SCRN1 (search and action prompt) |
| Primary Database Files | STCPRD (adjustment detail), STCPRH (adjustment header), STCPRDL3 (adjustment detail logical) |
| Related Files | MENUCTL, STCMST (teacher master), SGMTRD (payroll processing date), STCLPR (class payroll) |
| Business Area | Music School Administration -- Teacher Payroll |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu system. The user must
have a School Administration user profile at minimum access level 1 to proceed.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Unable to determine from source code | STC793CL |

**Step-by-step access:**
1. Log in and navigate to the Music School Administration menu.
2. Select the option for "Teacher Adjustment Confirmation-HR."
3. The system verifies school user authority (minimum level 1 via SGM580).
4. If authorised, SCRN1 is displayed with the current payroll year/month pre-filled.

---

## 3. User Stories

### US-001 | Authenticate as School User

**As a** school administration staff member,
**I want to** be verified as an authorised school user before accessing the module,
**so that** only staff with appropriate access can confirm or un-confirm teacher adjustments.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I attempt to open the module, when my school user profile does not meet minimum access level 1, then the system exits silently without displaying any screen.
- Given my profile meets minimum level 1, the system proceeds to display SCRN1.

**Business Rules Covered:** BR-001

#### User Interface
No screen is shown for the SGM580 check -- access is denied before the display program runs.

---

### US-002 | Search Un-confirmed Adjustment Records by Teacher

**As an** HR administrator,
**I want to** search for un-confirmed approved adjustment records for a specific teacher in the current payroll month,
**so that** I can identify which adjustments are ready to be confirmed.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I am on SCRN1, when I enter a valid Teacher Number and press Cmd 02 (Search Un-confirm Records), then the system validates the teacher exists and is not quit.
- Given the teacher exists and has approved, un-confirmed adjustment records for the payroll month, when I press Cmd 02, then program STC794 is called to display those records.
- Given the teacher exists but has no approved un-confirmed records for the payroll month, when I press Cmd 02, then an error message is shown.
- Given the teacher has already quit (exit date is set and in the past), when I search, then an error "Teacher already quitted." is shown.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-007

#### User Interface
SCRN1 (green-screen title: 'HR Confirm/Unconfirm Tchr/Examiner Adj', DDS record format: SCRN1)
- Mode: Search Prompt
- Fields: Teacher Number (5-digit, editable, cyan), Teacher Name (40-char, read-only display after lookup), Payroll Yr/Mth (6-digit, yellow, read-only display), Payroll Batch# (8-digit, editable, cyan)
- Action key: Cmd 02 = Search Un-confirm Records (blue, row 22)

---

### US-003 | Search Confirmed Adjustment Records by Teacher

**As an** HR administrator,
**I want to** search for already-confirmed adjustment records for a specific teacher,
**so that** I can review or un-confirm them if necessary.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria
- Given I enter a valid Teacher Number and press Cmd 03 (Search Confirm Records), then the system validates the teacher and checks for confirmed records.
- Given confirmed records exist for the teacher in the payroll month, when I press Cmd 03, then program STC795 is called to display those records.
- Given no confirmed records exist, when I press Cmd 03, then an error message is shown.

**Business Rules Covered:** BR-002, BR-003, BR-005

#### User Interface
SCRN1 -- same screen as US-002. Action key: Cmd 03 = Search Confirm Records (green, row 22).

---

### US-004 | Search Adjustments by Payroll Batch Number

**As an** HR administrator,
**I want to** search for adjustment records using a Payroll Batch Number instead of a Teacher Number,
**so that** I can process an entire approved adjustment batch at once.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I enter a Payroll Batch Number (without entering a Teacher Number), when I proceed, then the system validates the batch exists and is an approved teacher/examiner/incentive adjustment type.
- Given the batch exists but is not the correct adjustment type (types 2, 3, 4, 5, or 7), then an error "This is not teacher/examiner/Incentive Adj Batch." is shown.
- Given the batch is valid and approved for the current payroll month, when I press Cmd 02, then STC794 is called.
- Given a Payroll Batch Number is entered and any teacher in the batch has quit, when I press Cmd 02, then an error "One of the teacher quitted. Not allow by batch# only." is shown.
- Given neither Teacher Number nor Batch Number is entered, when I press any action key, then an error "Please enter Teacher# or Payroll Batch#." is shown.

**Business Rules Covered:** BR-006, BR-008, BR-009, BR-010

#### User Interface
SCRN1 -- Payroll Batch# field (8-digit, row 11, cyan). Both Teacher# and Batch# can be entered, but Batch# alone is also valid.

---

### US-005 | Return to Menu

**As an** HR administrator,
**I want to** exit the module at any time,
**so that** I can return to the main menu without making any changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I am on SCRN1, when I press F1 (Return), then the module exits and I am returned to the menu.

**Business Rules Covered:** BR-001 (exit path)

#### User Interface
SCRN1 -- F1 = Return (row 22, white).

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Before the display program is loaded, the controller validates the current user via the school authorisation program (SGM580) with group 'SCH' and minimum access level 1. If the user does not qualify, the module exits without displaying any screen.

**Business Impact:** Only staff with an active school user profile at level 1 or above can access this module.

**Source:** Enforced by the controller program before calling the display program.

---

### BR-002: Teacher Number Must Exist

**Rule:** When a Teacher Number is entered, the system looks it up in the teacher master file. If not found, an error is shown and the user must correct the entry.

**Business Impact:** Only valid, registered teachers can have their adjustments confirmed or un-confirmed.

**Source:** Enforced in the main program when a Teacher Number is entered.

---

### BR-003: Teacher Must Not Be Quit

**Rule:** If a Teacher Number is entered and the teacher's quit date is set and falls on or before the current date, an error "Teacher already quitted." is shown. The teacher's adjustments cannot be processed.

**Business Impact:** Payroll adjustments cannot be confirmed for teachers who have left the organisation.

**Source:** Enforced in the main program after the teacher master lookup (added August 2019).

---

### BR-004: Teacher Must Have Approved Un-confirmed Adjustment Records

**Rule:** When searching for un-confirmed records (Cmd 02), the system scans the adjustment detail records for the teacher. At least one record must exist that: (a) has no prior confirmation flag set (STPPCF is blank), (b) has HRD approval status 'A' (approved) or blank, and (c) belongs to the current payroll month with overall status 'A' (approved). If no such record is found, an error is shown.

**Business Impact:** Cmd 02 is only meaningful when there are adjustments actually awaiting HR confirmation. The system prevents the HR user from invoking the confirmation screen unnecessarily.

**Source:** Enforced in the Cmd 02 processing block before calling STC794.

---

### BR-005: Teacher Must Have Confirmed Adjustment Records (for Cmd 03)

**Rule:** When searching for confirmed records (Cmd 03), the system scans for records where HRD approval status is 'C' (confirmed). At least one such record must exist for the current payroll month with overall status 'A'. If none found, an error is shown.

**Business Impact:** Cmd 03 (un-confirm) is only available when there are records already confirmed. This prevents the HR user from invoking the un-confirm screen unnecessarily.

**Source:** Enforced in the Cmd 03 processing block before calling STC795.

---

### BR-006: Payroll Batch Must Be a Valid Adjustment Type

**Rule:** When a Payroll Batch Number is entered, the system reads the batch header and checks that the batch type is one of the recognised adjustment types: type 2, 3, 4, 5, or 7. Any other type is rejected with error "This is not teacher/examiner/Incentive Adj Batch."

**Business Impact:** Only teacher, examiner, and incentive adjustment batches can be processed through this module. Other batch types (e.g. commission, class relief) are blocked.

**Source:** Enforced in the Cmd 07 (search by batch) processing block; type codes expanded over time (types 4 added April 2023, type 5 October 2024, type 7 April 2026).

---

### BR-007: Payroll Processing Date Must Be Set Up

**Rule:** The system retrieves the payroll processing date from SGMTRD for the current payroll year/month. If no processing date record is found, an error "Teacher Payroll Processing Day not being set up." is shown and the module cannot proceed.

**Business Impact:** The payroll processing date is used to determine whether the payroll month has rolled over to the next month. If this date is missing, the module cannot calculate the correct payroll year/month.

**Source:** Enforced in the initialisation section of the main program.

---

### BR-008: At Least One of Teacher Number or Payroll Batch Number Must Be Entered

**Rule:** If both Teacher Number and Payroll Batch Number are zero/blank when any search key is pressed, an error "Please enter Teacher# or Payroll Batch#." is shown.

**Business Impact:** A search cannot be performed without at least one identifier.

**Source:** Enforced in the main validation block before any further processing.

---

### BR-009: Payroll Batch Header Must Exist

**Rule:** When a Payroll Batch Number is entered, the system reads the payroll batch header (STCPRH). If the header record is not found, an error is shown.

**Business Impact:** The batch must exist in the system before any confirmation action can proceed.

**Source:** Enforced in the batch validation block.

---

### BR-010: When Searching by Batch Number, All Teachers in the Batch Must Be Active

**Rule:** When searching by Payroll Batch Number only (Teacher Number is zero), the system reads all detail records in the batch and checks each teacher's quit status. If any teacher in the batch has quit, an error "One of the teacher quitted. Not allow by batch# only." is shown.

**Business Impact:** A batch containing a quit teacher cannot be processed as a whole batch. The HR user must process remaining teachers individually.

**Source:** Enforced in the batch search block (added August 2019).

---

## 5. Process Flow

1. The user selects the Teacher Adjustment Confirmation-HR option from the menu.
2. The controller validates school user authority (SGM580, minimum level 1). If not authorised, the module exits.
3. SCRN1 is displayed. The system retrieves the current payroll year/month from SGMTRD and uses it as the default.
4. The system determines the effective payroll month: if the current date is on or after the payroll processing day and all class payroll records for the current month have been processed, the payroll month is advanced to the next month.
5. The user enters a Teacher Number (optional) and/or a Payroll Batch Number (optional).
6. If neither is entered, an error is shown and SCRN1 is redisplayed.
7. If Teacher Number is entered: the system looks up the teacher master. If not found, error shown. If found and teacher has quit, error shown.
8. The system then checks whether the teacher has approved adjustment records for the payroll month (scanning STCPRDL3).
9. If Payroll Batch Number is entered: the system validates the batch header (STCPRH) and checks the batch type. Invalid type -> error. Invalid month or status -> error.
10. If the user presses Cmd 02 (Search Un-confirm): the system verifies un-confirmed approved records exist, then calls STC794 to display and process them.
11. If the user presses Cmd 03 (Search Confirm): the system verifies confirmed records exist, then calls STC795 to display and process them.
12. After STC794 or STC795 returns, SCRN1 is redisplayed for further processing.
13. If the user presses F1 (Return), the module exits.

---

## 6. Validation Rules

| ID | Validation | What Happens if It Fails |
|---|---|---|
| V-001 | School user authority minimum level 1 | Module exits silently |
| V-002 | Payroll processing date must exist in SGMTRD for current year/month | Error shown; module cannot proceed past initialisation |
| V-003 | At least one of Teacher# or Payroll Batch# must be entered | Error "Please enter Teacher# or Payroll Batch#." |
| V-004 | Teacher Number must exist in teacher master | Error "Teacher is not exist, please check." |
| V-005 | Teacher must not have a quit date on or before current date | Error "Teacher already quitted." |
| V-006 | Teacher must have approved adjustment records for the payroll month | Error varies by search type (Cmd 02 or Cmd 03) |
| V-007 | Payroll batch header must exist | Error "Payroll batch# header not found. Pls check." |
| V-008 | Payroll batch type must be 2, 3, 4, 5, or 7 | Error "This is not teacher/examiner/Incentive Adj Batch." |
| V-009 | Payroll batch must be approved and in the current payroll month | Error "Payroll batch# not approved or not in payroll month." |
| V-010 | When searching by batch only, all teachers in the batch must be active | Error "One of the teacher quitted. Not allow by batch# only." |

---

## 7. Data Entities

### 7.1 Teacher

The teacher entity stores the core identification and status information for each teacher
registered in the system, including their active/quit status.

| Business Field | Description | Rule |
|---|---|---|
| Teacher Number | Unique 5-digit identifier | Must exist in teacher master (STCMST) |
| Teacher Name | Full name (derived from first, last, other name fields) | Displayed read-only on SCRN1 after lookup |
| Quit Date | Date the teacher left the organisation | If set and on or before current date, teacher is blocked |

### 7.2 Payroll Adjustment Record

Payroll adjustment records represent individual teacher pay adjustments (teacher,
examiner, incentive, token incentive, exam grade incentive types).

| Business Field | Description | Rule |
|---|---|---|
| Adjustment Record | Individual adjustment line within a batch | Must belong to the correct payroll month and have approved status |
| Confirmation Flag | HRD confirmation status (blank=not confirmed, 'A'=approved, 'C'=confirmed) | Used to filter records for Cmd 02 (un-confirmed) and Cmd 03 (confirmed) |
| Prior Confirmation Flag | Indicates record has already been through a previous confirmation cycle | Records with this flag set are excluded from Cmd 02 search |

### 7.3 Payroll Batch

A payroll batch groups adjustment records for submission and processing.

| Business Field | Description | Rule |
|---|---|---|
| Batch Number | Unique 8-digit identifier for the adjustment batch | Must exist in STCPRH; type must be 2, 3, 4, 5, or 7 |
| Batch Type | Category of the batch (teacher adj, examiner adj, incentive types) | Only types 2, 3, 4, 5, 7 are accepted |
| Batch Month | The payroll year/month the batch belongs to | Must match the current payroll month |
| Batch Status | Overall approval status | Must be 'A' (approved) |

### 7.4 Payroll Processing Date

A system-level date that determines when the payroll month rolls over to the next period.

| Business Field | Description | Rule |
|---|---|---|
| Processing Date | Day of month from which payroll is considered to be in the next month | Must be set up in SGMTRD for the current year/month; absence blocks module access |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check | Available (MMSRC) |
| DAT508 | Get current system date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| SST508 | Build teacher full name from name components | Unable to determine from source code (not staged) |
| STC794 | Display and process un-confirmed adjustment records | Unable to determine from source code (not staged) |
| STC795 | Display and process confirmed adjustment records (for un-confirmation) | Unable to determine from source code (not staged) |

### Database Files Used

| File | Purpose |
|---|---|
| MENUCTL | Provides session control data (read at key=1) |
| STCMST | Teacher master -- validates teacher number and retrieves quit date and name fields |
| SGMTRD | Payroll processing date -- provides the day-of-month cutoff for payroll month rollover |
| STCPRH | Payroll batch header -- validates batch existence, type, month, and status |
| STCPRDL3 | Adjustment detail logical file -- scans adjustment records by teacher number |
| STCPRD | Adjustment detail physical file -- scans records by batch number |
| STCLPR | Class payroll file -- used to check whether payroll for the current month has been fully processed |

---

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Access the module | School user, minimum access level 1 (SGM580 group SCH) | Checked by controller before loading display program |
| Search and confirm/un-confirm | Same school user authority | No additional HRD register check (unlike STC662) |

---

## 10. Error Messages

| Message | When Shown |
|---|---|
| Teacher# must not be BLANK. | When Teacher# is entered as zero without a Batch# (note: ERR,1 not directly triggered in staged code -- see Known Gaps) |
| Teacher is not exist, please check. | Teacher Number not found in teacher master |
| Teacher does not have teacher/examiner/Incentive Adj. | Teacher has no adjustment records (note: ERR,3 path not found in staged code -- see Known Gaps) |
| Teacher Payroll Processing Day not being set up. | SGMTRD has no record for the current payroll year/month |
| This is not teacher/examiner/Incentive Adj Batch. | Payroll batch type is not 2, 3, 4, 5, or 7 |
| Payroll batch# not approved or not in payroll month. | Batch found but status is not 'A' or month does not match |
| Payroll batch# not found. Pls check. | STCPRH header record not found for the entered batch number |
| Please enter Teacher# or Payroll Batch#. | Both Teacher# and Batch# are zero/blank |
| Payroll batch# header not found.Pls check. | STCPRH not found when validating teacher-based batch scan |
| Teacher does not have any adj rec need to be Confirmed. | Cmd 02 search found no approved un-confirmed records for teacher |
| Teacher does not have any confirmed rec. | Cmd 03 search found no confirmed records for teacher |
| Teacher already quitted. | Teacher quit date is set and on or before the current date |
| One of the teacher in batch missing.Pls check. | A teacher referenced in the batch does not exist in teacher master |
| One of the teacher quitted.Not allow by batch# only. | A teacher in the batch has quit; batch-only search not allowed |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| STC794 not staged | The un-confirm processing program is not staged. Its confirmation/un-confirmation logic, screen layout, and update behaviour are unknown. | US-002, US-004 |
| STC795 not staged | The confirm processing program is not staged. Its logic and updates are unknown. | US-003 |
| SST508 not staged | The name-building utility is not staged. If unavailable, teacher names will not display on SCRN1. | US-002 |
| ERR,1 and ERR,3 unused paths | "Teacher# must not be BLANK" (ERR,1) and "Teacher does not have teacher/examiner/Incentive Adj" (ERR,3) are defined but no code path was found triggering them in the staged RPG source. | US-002 |
| Payroll month rollover logic | The effective payroll month is calculated using STCLPR and SGMTRD. If SGMTRD is missing, the module blocks entirely. Business should ensure this table is maintained each payroll cycle. | US-002 |
| Batch type codes expanded over time | Type 5 (Token Incentive) added October 2024; type 7 (Exam Grade Incentive) added April 2026. Any future new adjustment types will require a code change to the validation list. | US-004 |

---

## 12. Considerations for Modernisation

1. The batch type code list (2, 3, 4, 5, 7) is hard-coded in the program. A modernised system would hold valid batch types in a configuration table, allowing new types to be added without program changes.
2. The two sub-programs (STC794 for un-confirm, STC795 for confirm) make this module a launcher rather than a processor. Modern design would consolidate the confirmation workflow into a single component with clear state management.
3. The payroll month rollover logic (comparing current date to a processing day, checking STCLPR) is non-trivial and embedded in RPG. This should be externalised as a named payroll period service.
4. Teacher name construction (SST508) is a shared utility that should be a service layer call in a modern system, not a custom RPG CALL.
5. The SCRN1 scroll keys (ROLLUP/ROLLDOWN) are defined in the DDS but no subfile is present. This suggests the screen may have originally been designed for a subfile list that was removed or never implemented.
6. The module conflates search and action on a single screen (SCRN1). A modern UI would separate the search results list from the confirmation action.

---

*End of Business Rules Wiki*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC793_Teacher_Adjustment_Confirmation_HRD\*
