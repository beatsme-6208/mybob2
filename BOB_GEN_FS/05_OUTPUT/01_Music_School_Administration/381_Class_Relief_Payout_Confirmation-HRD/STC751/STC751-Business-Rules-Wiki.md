# Class Relief Payout Confirmation-HRD
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business rules and functional behaviour of the Class Relief
Payout Confirmation-HRD module (STC751) in the Yamaha Music (Asia) AS/400 School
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

This module allows an authorised HR user to confirm or un-confirm approved Class Relief
Payout records for a given payroll year/month. The user searches by Teacher Number and/or
Payroll Batch Number. For Class Relief batches (type 1), processing is delegated to
SST221 (un-confirm) and SST222 (confirm). For Student Leave Application batches (type 6,
added February 2026), processing is delegated to STC791 (un-confirm) and STC792 (confirm).

The module shares the same screen layout and payroll month calculation logic as STC793
(Teacher Adjustment Confirmation-HR) but operates on class relief records rather than
teacher adjustment records.

| Property | Value |
|---|---|
| Module Name | Class Relief Payout Confirmation-HRD |
| Primary Program | STC751 |
| Controller | STC751CL |
| Screen File | STC751FM (DDS) |
| DDS Record Formats | SCRN1 (search and action prompt) |
| Primary Database Files | STCPRD (adjustment detail), STCPRH (adjustment header), STCPRDL3 (adjustment detail logical) |
| Related Files | MENUCTL, STCMST (teacher master), SGMTRD (payroll processing date), STCLPR (class payroll) |
| Business Area | Music School Administration -- Teacher Payroll / Class Relief |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu system. The user must
have a School Administration user profile at minimum access level 1 to proceed.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Unable to determine from source code | STC751CL |

---

## 3. User Stories

### US-001 | Authenticate as School User

**As a** school administration staff member,
**I want to** be verified as an authorised school user before accessing the module,
**so that** only staff with appropriate access can confirm or un-confirm class relief payout records.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I attempt to open the module, when my school user profile does not meet minimum access level 1, then the system exits silently.
- Given my profile meets minimum level 1, the system proceeds to display SCRN1.

**Business Rules Covered:** BR-001

#### User Interface
No screen is shown for the SGM580 check.

---

### US-002 | Search Un-confirmed Class Relief Records by Teacher

**As an** HR administrator,
**I want to** search for un-confirmed approved class relief payout records for a specific teacher in the current payroll month,
**so that** I can confirm those records as part of the HR approval process.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I enter a valid Teacher Number and press Cmd 02, then the system validates the teacher exists and is not quit.
- Given valid un-confirmed records exist for the teacher in the payroll month, then the appropriate sub-program (STC791 for type 6, SST221 for type 1) is called.
- Given the teacher does not exist or has quit, then an error is shown.
- Given no approved un-confirmed records exist, then an error "Teacher does not have any adj rec need to be Confirmed." is shown.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-007

#### User Interface
SCRN1 (green-screen title: 'HR Confirmation Of ClassRelief Payout', DDS record format: SCRN1)
- Fields: Teacher# (5-digit, cyan), Teacher Name (40-char display), Payroll Yr/Mth (6-digit, yellow, read-only), Payroll Batch# (8-digit, cyan)
- Cmd 02 = Search Un-confirm Records (blue, row 22)

---

### US-003 | Search Confirmed Class Relief Records by Teacher

**As an** HR administrator,
**I want to** search for already-confirmed class relief records for a specific teacher,
**so that** I can review or un-confirm them if a correction is needed.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria
- Given I enter a valid Teacher Number and press Cmd 03, then the system validates the teacher and scans for confirmed records.
- Given confirmed records exist, the appropriate sub-program (STC792 for type 6, SST222 for type 1) is called.
- Given no confirmed records exist, then an error "Teacher does not have any confirmed rec." is shown.

**Business Rules Covered:** BR-002, BR-003, BR-005

#### User Interface
SCRN1 -- same screen. Cmd 03 = Search Confirm Records (green, row 22).

---

### US-004 | Search Class Relief Records by Payroll Batch Number

**As an** HR administrator,
**I want to** search for class relief records using a Payroll Batch Number,
**so that** I can process an entire approved class relief batch at once.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I enter a Payroll Batch Number and press a search key, then the system validates the batch header exists and is a class relief or student leave application type (type 1 or 6).
- Given the batch type is not 1 or 6, then an error "This is not Class Relief Adjustment batch." is shown.
- Given the batch is valid but not approved or not in the current payroll month, then an error is shown.
- Given the batch is valid and all teachers in it are active, the appropriate sub-program is called based on batch type.
- Given any teacher in the batch has quit, then an error is shown.

**Business Rules Covered:** BR-006, BR-008, BR-009, BR-010

#### User Interface
SCRN1 -- Payroll Batch# field (8-digit, row 11, cyan).

---

### US-005 | Return to Menu

**As an** HR administrator,
**I want to** exit the module at any time without making changes,
**so that** I can return to the main menu.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I am on SCRN1, when I press F1 (Return), then the module exits.

**Business Rules Covered:** BR-001 (exit path)

#### User Interface
SCRN1 -- F1 = Return (row 22, white).

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** The controller validates school user authority (SGM580, group SCH, minimum level 1) before the display program is loaded. If not authorised, the module exits silently.

**Business Impact:** Only valid school user profiles at level 1 or above can access this module.

**Source:** Enforced by the controller.

---

### BR-002: Teacher Number Must Exist

**Rule:** When a Teacher Number is entered, the system looks it up in the teacher master. If not found, an error is shown.

**Business Impact:** Only registered teachers can have their class relief records processed.

**Source:** Enforced in the main program after Teacher Number entry.

---

### BR-003: Teacher Must Not Be Quit

**Rule:** If a teacher's quit date is set and falls on or before the current date, an error "Teacher already quitted." is shown. The teacher's records cannot be processed.

**Business Impact:** Class relief payout cannot be confirmed for teachers who have left.

**Source:** Enforced after the teacher master lookup (added August 2019).

---

### BR-004: Teacher Must Have Approved Un-confirmed Class Relief Records

**Rule:** Cmd 02 requires at least one approved, un-confirmed class relief record for the teacher in the current payroll month (STPPCF blank, STPAPP 'A' or blank, batch status 'A', batch month = PYYMM).

**Business Impact:** Cmd 02 is blocked if no eligible records exist.

**Source:** Enforced in the Cmd 02 processing block.

---

### BR-005: Teacher Must Have Confirmed Class Relief Records (for Cmd 03)

**Rule:** Cmd 03 requires at least one confirmed record (STPAPP='C') for the current payroll month with batch status 'A'.

**Business Impact:** Cmd 03 is blocked if no confirmed records exist.

**Source:** Enforced in the Cmd 03 processing block.

---

### BR-006: Payroll Batch Must Be a Class Relief Type

**Rule:** When a Payroll Batch Number is entered, the batch type must be 1 (Class Relief) or 6 (Student Leave Application). Any other type is rejected with error "This is not Class Relief Adjustment batch."

**Business Impact:** Only class relief and student leave application batches can be processed through this module.

**Source:** Enforced in the batch validation block; type 6 added February 2026.

---

### BR-007: Payroll Processing Date Must Be Set Up

**Rule:** The payroll processing date must exist in SGMTRD for the current payroll year/month. If missing, an error is shown and the module cannot proceed.

**Business Impact:** The payroll processing date is required to calculate the effective payroll month.

**Source:** Enforced in the initialisation section.

---

### BR-008: At Least One of Teacher Number or Payroll Batch Number Must Be Entered

**Rule:** If both Teacher Number and Payroll Batch Number are zero, an error "Please enter Teacher# or Payroll Batch#." is shown.

**Business Impact:** A search requires at least one identifier.

**Source:** Enforced before any further validation.

---

### BR-009: Payroll Batch Header Must Exist

**Rule:** When a Payroll Batch Number is entered, the batch header (STCPRH) must exist. If not found, an error is shown.

**Business Impact:** The batch must exist before processing.

**Source:** Enforced in the batch validation block.

---

### BR-010: Batch-Only Search Requires All Teachers to Be Active

**Rule:** When searching by Batch Number only (Teacher Number is zero), each teacher in the batch is validated. If any teacher is missing from the teacher master or has quit, an error is shown.

**Business Impact:** Batch processing cannot proceed if any teacher in the batch has quit or is missing.

**Source:** Enforced in the batch-only validation block (added August 2019).

---

### BR-011: Sub-program Selection Based on Batch Type

**Rule:** For Cmd 02 (un-confirm): batch type 6 -> STC791; batch type 1 -> SST221. For Cmd 03 (confirm): batch type 6 -> STC792; batch type 1 -> SST222. The correct sub-program is selected automatically based on the batch type stored in the batch header.

**Business Impact:** Class Relief (type 1) and Student Leave Application (type 6) have different processing programs. The user does not need to know which sub-program to call.

**Source:** Enforced in Cmd 02 and Cmd 03 dispatch blocks (type 6 path added February 2026).

---

## 5. Process Flow

1. The user selects the Class Relief Payout Confirmation-HRD option from the menu.
2. The controller validates school user authority (SGM580, level 1). If not authorised, exits.
3. SCRN1 is displayed. The system retrieves the current payroll year/month from SGMTRD.
4. The effective payroll month is calculated: if the current date >= processing day AND class payroll records for the current month are processed, the month is advanced.
5. The user enters a Teacher Number (optional) and/or a Payroll Batch Number (optional).
6. If neither is entered, error "Please enter Teacher# or Payroll Batch#." is shown.
7. If Teacher Number is entered: teacher master lookup; if not found or quit, error shown. Teacher name displayed.
8. If Payroll Batch Number is entered: batch header validation; type must be 1 or 6; month and status checked.
9. If batch-only search (Teacher Number = zero): each teacher in the batch is validated for existence and active status.
10. Cmd 02 (KB): checks for un-confirmed approved records; if none, error shown. If found, dispatches to STC791 (type 6) or SST221 (type 1). Returns to SCRN1.
11. Cmd 03 (KC): checks for confirmed records; if none, error shown. If found, dispatches to STC792 (type 6) or SST222 (type 1). Returns to SCRN1.
12. F1 (Return): module exits.

---

## 6. Validation Rules

| ID | Validation | What Happens if It Fails |
|---|---|---|
| V-001 | School user authority minimum level 1 | Module exits silently |
| V-002 | Payroll processing date must exist in SGMTRD | Error "Teacher Payroll Processing Day not being set up !"; module loops on SCRN1 |
| V-003 | At least one of Teacher# or Batch# must be entered | Error "Please enter Teacher# or Payroll Batch#." |
| V-004 | Teacher Number must exist in teacher master | Error "Teacher is not exist, please check !" |
| V-005 | Teacher must not have quit date on or before today | Error "Teacher already quitted." |
| V-006 | Teacher must have approved un-confirmed records (Cmd 02) | Error "Teacher does not have any adj rec need to be Confirmed." |
| V-007 | Payroll batch header must exist | Error "Payroll batch# not found in leave adjustment." |
| V-008 | Payroll batch type must be 1 or 6 | Error "This is not Class Relief Adjustment batch." |
| V-009 | Payroll batch must be approved and in current payroll month | Error "Payroll batch# not approved or not in payroll month." |
| V-010 | Teacher must have confirmed records (Cmd 03) | Error "Teacher does not have any confirmed rec." |
| V-011 | Batch-only: all teachers in batch must be active | Error "One of the teacher in batch missing.Pls check." or "One of the teacher quitted.Not allow by batch# only." |

---

## 7. Data Entities

### 7.1 Teacher

| Business Field | Description | Rule |
|---|---|---|
| Teacher Number | Unique 5-digit identifier | Must exist in teacher master (STCMST) |
| Teacher Name | Built from name components | Displayed read-only on SCRN1 |
| Quit Date | Date the teacher left | If set and <= today, teacher is blocked |

### 7.2 Class Relief Adjustment Record

Represents an individual class relief or student leave application payout line.

| Business Field | Description | Rule |
|---|---|---|
| Confirmation Flag | HRD confirmation status (blank, 'A', 'C') | Blank = eligible for Cmd 02; 'C' = eligible for Cmd 03 |
| Prior Confirmation Flag | Marks records already processed in a previous cycle | Records with this set are excluded from Cmd 02 search |

### 7.3 Payroll Batch

| Business Field | Description | Rule |
|---|---|---|
| Batch Number | Unique 8-digit identifier | Must exist in STCPRH |
| Batch Type | 1 = Class Relief, 6 = Student Leave Application | Only types 1 and 6 are accepted |
| Batch Month | Payroll year/month | Must match current effective payroll month |
| Batch Status | Approval status | Must be 'A' |

### 7.4 Payroll Processing Date

| Business Field | Description | Rule |
|---|---|---|
| Processing Date | Day-of-month cutoff for payroll month rollover | Must be set up in SGMTRD; absence blocks the module |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check | Available (MMSRC) |
| DAT508 | Get current system date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| SST508 | Build teacher full name from components | Not staged |
| STC791 | Un-confirm processing for Student Leave Application batches (type 6) | Not staged |
| STC792 | Confirm processing for Student Leave Application batches (type 6) | Not staged |
| SST221 | Un-confirm processing for Class Relief batches (type 1) | Not staged |
| SST222 | Confirm processing for Class Relief batches (type 1) | Not staged |

### Database Files Used

| File | Purpose |
|---|---|
| MENUCTL | Session context (read at key=1) |
| STCMST | Teacher master -- validates teacher number and retrieves quit date and name fields |
| SGMTRD | Payroll processing date -- provides day-of-month cutoff |
| STCPRH | Payroll batch header -- validates batch existence, type, month, status |
| STCPRDL3 | Adjustment detail logical file -- scanned by teacher number |
| STCPRD | Adjustment detail physical -- scanned by batch number |
| STCLPR | Class payroll -- checks if current month payroll is fully processed |

---

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Access the module | School user, minimum level 1 (SGM580 group SCH) | Checked by controller |
| Search and confirm/un-confirm | Same school user authority | No additional HRD register check |

---

## 10. Error Messages

| Message | When Shown |
|---|---|
| Teacher# must not be BLANK ! | Defined; code path not found in staged source (see Known Gaps) |
| Teacher is not exist, please check ! | Teacher Number not found in teacher master |
| Teacher has no MC/HL/LV Leave records ! | Defined; code path not found in staged source (see Known Gaps) |
| Teacher Payroll Processing Day not being set up ! | SGMTRD has no record for current payroll year/month |
| Teacher does not have MC/HL/LV adjustment rec. | Defined; code path not found in staged source |
| Payroll batch# not approved or not in payroll month. | Batch found but not approved or wrong month |
| Payroll batch# not found in leave adjustment. | STCPRH header not found for entered batch number |
| Please enter Teacher# or Payroll Batch#. | Both Teacher# and Batch# are zero |
| Payroll batch# header not found.Pls check. | STCPRH not found in teacher-based batch scan |
| Batch not in approved status or rec not found. | Defined; code path not found in staged source |
| Teacher does not have any adj rec need to be Confirmed. | Cmd 02: no un-confirmed approved records found |
| Teacher does not have any confirmed rec. | Cmd 03: no confirmed records found |
| This is not Class Relief Adjustment batch. | Batch type is not 1 or 6 |
| Teacher already quitted. | Teacher quit date is set and <= current date |
| One of the teacher in batch missing.Pls check. | Batch-only: a teacher in the batch does not exist in STCMST |
| One of the teacher quitted.Not allow by batch# only. | Batch-only: a teacher in the batch has quit |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| STC791/STC792 not staged | Student Leave Application un-confirm/confirm processing programs not staged. Logic unknown. | US-002, US-003, US-004 |
| SST221/SST222 not staged | Class Relief un-confirm/confirm processing programs not staged. Logic unknown. | US-002, US-003, US-004 |
| SST508 not staged | Teacher name building utility not staged. | US-002 |
| ERR,1/ERR,3/ERR,5/ERR,10 unused | Multiple error messages defined but no code path found in staged source for messages 01, 03, 05, 10. Possible dead code from earlier design. | All |
| Commented-out Cmd 02/03 blocks | The RPG source contains commented-out earlier implementations of Cmd 02 and Cmd 03 (calling STC754, STC763, STC764). These represent superseded designs. | US-002, US-003 |
| Payroll processing date dependency | If SGMTRD is not maintained, the module blocks entirely. | All stories |
| Type 6 (Student Leave) added Feb 2026 | Type 6 path is recent. Business should confirm that SST221/222 and STC791/792 are deployed and tested. | US-002, US-003 |

---

## 12. Considerations for Modernisation

1. The batch type dispatch logic (type 1 -> SST221/SST222, type 6 -> STC791/STC792) is hard-coded. A routing table would allow new batch types without program changes.
2. Four separate sub-programs (SST221, SST222, STC791, STC792) for two actions (confirm/un-confirm) across two batch types could be consolidated into one component with explicit action/type parameters.
3. The payroll month rollover logic should be externalised as a named service.
4. The commented-out earlier design (STC754, STC763, STC764) represents technical debt. These references should be removed from the source once the current design is validated.
5. ROLLUP/ROLLDOWN keys defined in the DDS without a subfile -- same as STC793. The original design intent should be clarified.
6. The screen title "HR Confirmation Of ClassRelief Payout" does not reflect the Student Leave Application (type 6) path added in 2026. Screen text should be updated.

---

*End of Business Rules Wiki*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC751_Class_Relief_Payout_Confirmation_HRD\*
