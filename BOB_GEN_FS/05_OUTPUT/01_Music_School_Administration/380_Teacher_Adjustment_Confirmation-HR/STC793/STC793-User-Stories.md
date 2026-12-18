# Teacher Adjustment Confirmation-HR
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document presents the user stories for the Teacher Adjustment Confirmation-HR module
(STC793). It is written in business language for business owners, product owners, and
test teams. No RPG field names, indicator numbers, or opcodes appear in this document.

Screen references follow the convention: (green-screen title: '...', DDS record format: SCRNx).

---

## Metadata

| Property | Value |
|---|---|
| Module | Teacher Adjustment Confirmation-HR |
| Primary Program | STC793 |
| Controller | STC793CL |
| Menu | Music School Administration |
| Business Area | Teacher Payroll -- Adjustment Confirmation |
| Primary Users | HR Department administrators |
| Document Version | 2.0 |
| Generated | December 2026 |

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authenticate school user |
| Epic 2: Search Un-confirmed Records | US-002 | Find and process un-confirmed approved adjustments |
| Epic 3: Search Confirmed Records | US-003 | Find and process already-confirmed adjustments |
| Epic 4: Batch Number Search | US-004 | Search and process adjustments by payroll batch number |
| Epic 5: Navigation | US-005 | Return to menu |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Unable to determine from source code | STC793CL |

---

## Epic 1: Access and Security

Standard school user authentication is required. No additional HRD register check is applied (unlike the Print Approved Adjustments module).

---

### US-001 | Verify School User Authority

**As a** school administration system user,
**I want to** be authenticated as an authorised school user before the module loads,
**so that** only staff with a valid school user profile can access teacher adjustment confirmation functions.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I attempt to open the module, when my school user profile does not meet minimum access level 1, then the system exits immediately without displaying any screen.
- Given my profile meets minimum level 1, the system proceeds to display SCRN1 with the current payroll year/month.

**Business Rules Covered:** BR-001 (School user authority at minimum level 1)

#### User Interface
No screen is presented for this check. The controller silently returns to the menu if authority is insufficient.

---

## Epic 2: Search Un-confirmed Records

---

### US-002 | Search Un-confirmed Adjustment Records by Teacher Number

**As an** HR administrator,
**I want to** search for un-confirmed approved payroll adjustment records for a specific teacher in the current payroll month,
**so that** I can confirm those adjustments as part of the HR approval process.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I am on SCRN1, when I enter a valid Teacher Number and press Cmd 02 (Search Un-confirm Records), then the system validates the teacher exists and is not quit.
- Given the teacher exists and is active, when the system scans adjustment records, then at least one approved, un-confirmed record must exist for the current payroll month.
- Given valid un-confirmed records exist, when I press Cmd 02, then program STC794 is called to display those records.
- Given the teacher does not exist, then an error "Teacher is not exist, please check." is shown.
- Given the teacher has a quit date on or before today, then an error "Teacher already quitted." is shown.
- Given no approved un-confirmed records exist for the teacher in the payroll month, then an error "Teacher does not have any adj rec need to be Confirmed." is shown.
- Given the payroll processing date is not set up in the system, then an error "Teacher Payroll Processing Day not being set up." is shown and the module cannot proceed.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-007

**Key Dependency:** STC794 (un-confirm processing) is not staged. Its screen layout and update logic are unknown.

#### User Interface
SCRN1 (green-screen title: 'HR Confirm/Unconfirm Tchr/Examiner Adj', DDS record format: SCRN1)
- Mode: Search Prompt
- Fields:
  - Teacher# (5-digit, editable, cyan, row 9): enter teacher number
  - Teacher Name (40-char, read-only, row 9): populated after validation
  - Payroll Yr/Mth (6-digit, yellow, read-only, row 7): current payroll month
  - Payroll Batch# (8-digit, editable, cyan, row 11): optional batch number
- Action key: Cmd 02 = Search Un-confirm Records (blue, row 22)

---

## Epic 3: Search Confirmed Records

---

### US-003 | Search Confirmed Adjustment Records by Teacher Number

**As an** HR administrator,
**I want to** search for already-confirmed adjustment records for a specific teacher,
**so that** I can review them or un-confirm them if a correction is needed.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria
- Given I enter a valid Teacher Number and press Cmd 03 (Search Confirm Records), then the system validates the teacher and scans for confirmed records.
- Given confirmed records exist for the teacher in the payroll month with approved status, when I press Cmd 03, then program STC795 is called to display those records.
- Given no confirmed records exist, then an error "Teacher does not have any confirmed rec." is shown.
- Given the teacher does not exist or has quit, then the same errors apply as in US-002.

**Business Rules Covered:** BR-002, BR-003, BR-005

**Key Dependency:** STC795 (confirm/un-confirm processing) is not staged. Its logic is unknown.

#### User Interface
SCRN1 -- same screen as US-002. Action key: Cmd 03 = Search Confirm Records (green, row 22).

---

## Epic 4: Batch Number Search

---

### US-004 | Search and Process Adjustments by Payroll Batch Number

**As an** HR administrator,
**I want to** search for adjustment records using a Payroll Batch Number,
**so that** I can confirm or un-confirm all records in an approved adjustment batch at once.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I enter a Payroll Batch Number (without a Teacher Number) and press a search key, then the system validates the batch header exists.
- Given the batch header does not exist, then an error "Payroll batch# not found. Pls check." is shown.
- Given the batch type is not a recognised adjustment type (not 2, 3, 4, 5, or 7), then an error "This is not teacher/examiner/Incentive Adj Batch." is shown.
- Given the batch is not approved or does not belong to the current payroll month, then an error "Payroll batch# not approved or not in payroll month." is shown.
- Given the batch is valid but any teacher in the batch has quit, then an error "One of the teacher quitted. Not allow by batch# only." is shown.
- Given the batch is valid and all teachers are active, when I press Cmd 02, then STC794 is called.
- Given neither Teacher Number nor Batch Number is entered, then an error "Please enter Teacher# or Payroll Batch#." is shown.

**Business Rules Covered:** BR-006, BR-008, BR-009, BR-010

**Key Dependency:** STC794 is not staged. Valid adjustment batch types are: 2 (teacher adj), 3 (examiner adj), 4 (incentive adj, added April 2023), 5 (token incentive, added October 2024), 7 (exam grade incentive, added April 2026).

#### User Interface
SCRN1 -- Payroll Batch# field (8-digit, row 11, cyan). Can be used alone or combined with Teacher#.

---

## Epic 5: Navigation

---

### US-005 | Return to Menu

**As an** HR administrator,
**I want to** exit the module at any time without making changes,
**so that** I can return to the main menu.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I am on SCRN1, when I press F1 (Return), then the module exits immediately.

**Business Rules Covered:** BR-001 (exit path)

#### User Interface
SCRN1 -- F1 = Return (row 22, white).

---

## Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| STC794 not staged | Un-confirm processing program unavailable for review. Confirmation logic unknown. | US-002, US-004 |
| STC795 not staged | Confirm/un-confirm processing program unavailable for review. | US-003 |
| SST508 not staged | Teacher name building utility not staged; name display on SCRN1 may not function if utility is unavailable. | US-002 |
| ERR,1 and ERR,3 code paths not found | "Teacher# must not be BLANK" and "Teacher does not have teacher/examiner/Incentive Adj" are defined but no RPG code path was found triggering them. Business should verify intended behaviour. | US-002 |
| Payroll processing date dependency | If SGMTRD is not maintained, the module cannot determine the payroll month and blocks entirely. | All stories |
| Batch type codes hard-coded | Types 2, 3, 4, 5, 7 are hard-coded. New adjustment types require a program change. | US-004 |

---

## Considerations for Modernisation

1. The batch type validation list (types 2, 3, 4, 5, 7) is hard-coded. A configuration table would allow new types without program changes.
2. STC794 and STC795 are separate sub-programs for un-confirm and confirm. Modern design would use a single component with explicit state/action parameters.
3. The payroll month rollover logic (SGMTRD + STCLPR) should become a named payroll period service, not embedded RPG calculation.
4. Teacher name construction via SST508 should be a shared service layer call.
5. ROLLUP/ROLLDOWN keys are defined in the DDS but no subfile is present. The original design intent should be clarified before modernisation.
6. SCRN1 serves as both a search screen and a launch point for sub-programs. A modern UI would show search results inline and allow selection before invoking the confirmation action.

---

*End of User Stories*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC793_Teacher_Adjustment_Confirmation_HRD\*
