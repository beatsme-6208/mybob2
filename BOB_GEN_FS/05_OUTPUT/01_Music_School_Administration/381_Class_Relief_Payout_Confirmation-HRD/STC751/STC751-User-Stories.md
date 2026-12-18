# Class Relief Payout Confirmation-HRD
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document presents the user stories for the Class Relief Payout Confirmation-HRD
module (STC751). It is written in business language for business owners, product owners,
and test teams. No RPG field names, indicator numbers, or opcodes appear in this document.

Screen references follow the convention: (green-screen title: '...', DDS record format: SCRNx).

---

## Metadata

| Property | Value |
|---|---|
| Module | Class Relief Payout Confirmation-HRD |
| Primary Program | STC751 |
| Controller | STC751CL |
| Menu | Music School Administration |
| Business Area | Teacher Payroll -- Class Relief Payout Confirmation |
| Primary Users | HR Department administrators |
| Document Version | 2.0 |
| Generated | December 2026 |

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authenticate school user |
| Epic 2: Search Un-confirmed Records | US-002 | Find and process un-confirmed class relief records |
| Epic 3: Search Confirmed Records | US-003 | Find and process already-confirmed class relief records |
| Epic 4: Batch Number Search | US-004 | Search and process records by payroll batch number |
| Epic 5: Navigation | US-005 | Return to menu |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Unable to determine from source code | STC751CL |

---

## Epic 1: Access and Security

---

### US-001 | Verify School User Authority

**As a** school administration system user,
**I want to** be authenticated as an authorised school user before the module loads,
**so that** only staff with a valid school user profile can access class relief payout confirmation.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I attempt to open the module, when my school user profile does not meet minimum access level 1, then the system exits silently.
- Given my profile meets minimum level 1, the system displays SCRN1 with the current payroll year/month.

**Business Rules Covered:** BR-001

#### User Interface
No screen is presented for this check.

---

## Epic 2: Search Un-confirmed Records

---

### US-002 | Search Un-confirmed Class Relief Records by Teacher

**As an** HR administrator,
**I want to** search for un-confirmed approved class relief payout records for a specific teacher,
**so that** I can confirm those records for the current payroll month.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I enter a valid Teacher Number and press Cmd 02 (Search Un-confirm Records), then the system validates the teacher exists and is not quit.
- Given valid un-confirmed records exist for the teacher in the payroll month, then the system calls the appropriate sub-program: STC791 for Student Leave Application batches (type 6), SST221 for Class Relief batches (type 1).
- Given the teacher does not exist, then an error "Teacher is not exist, please check !" is shown.
- Given the teacher has quit, then an error "Teacher already quitted." is shown.
- Given no approved un-confirmed records exist for the teacher, then an error "Teacher does not have any adj rec need to be Confirmed." is shown.
- Given the payroll processing date is not set up, then an error "Teacher Payroll Processing Day not being set up !" is shown.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-007, BR-011

**Key Dependency:** STC791 and SST221 (un-confirm processing programs) are not staged. Their logic is unknown.

#### User Interface
SCRN1 (green-screen title: 'HR Confirmation Of ClassRelief Payout', DDS record format: SCRN1)
- Mode: Search Prompt
- Fields: Teacher# (5-digit, editable, cyan, row 9), Teacher Name (40-char, read-only), Payroll Yr/Mth (6-digit, yellow, read-only, row 7), Payroll Batch# (8-digit, editable, cyan, row 11)
- Action key: Cmd 02 = Search Un-confirm Records (blue, row 22)

---

## Epic 3: Search Confirmed Records

---

### US-003 | Search Confirmed Class Relief Records by Teacher

**As an** HR administrator,
**I want to** search for already-confirmed class relief records for a specific teacher,
**so that** I can review them or un-confirm them if a correction is needed.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria
- Given I enter a valid Teacher Number and press Cmd 03 (Search Confirm Records), then the system validates the teacher and scans for confirmed records.
- Given confirmed records exist in the payroll month, then the system calls STC792 (type 6) or SST222 (type 1).
- Given no confirmed records exist, then an error "Teacher does not have any confirmed rec." is shown.
- Given the teacher does not exist or has quit, then the same errors apply as in US-002.

**Business Rules Covered:** BR-002, BR-003, BR-005, BR-011

**Key Dependency:** STC792 and SST222 are not staged.

#### User Interface
SCRN1 -- same screen. Action key: Cmd 03 = Search Confirm Records (green, row 22).

---

## Epic 4: Batch Number Search

---

### US-004 | Search Class Relief Records by Payroll Batch Number

**As an** HR administrator,
**I want to** search for class relief records using a Payroll Batch Number,
**so that** I can process an entire approved batch at once.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I enter a Payroll Batch Number and press a search key, then the system validates the batch header exists.
- Given the batch type is not 1 (Class Relief) or 6 (Student Leave Application), then an error "This is not Class Relief Adjustment batch." is shown.
- Given the batch is not approved or not in the current payroll month, then an error is shown.
- Given the batch is valid and all teachers are active, then the appropriate sub-program is called.
- Given any teacher in the batch has quit or is missing, then an error is shown.
- Given neither Teacher Number nor Batch Number is entered, then an error "Please enter Teacher# or Payroll Batch#." is shown.

**Business Rules Covered:** BR-006, BR-008, BR-009, BR-010, BR-011

**Key Dependency:** Valid batch types: 1 = Class Relief, 6 = Student Leave Application (added February 2026).

#### User Interface
SCRN1 -- Payroll Batch# field (8-digit, row 11, cyan).

---

## Epic 5: Navigation

---

### US-005 | Return to Menu

**As an** HR administrator,
**I want to** exit the module at any time without making changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I am on SCRN1, when I press F1 (Return), then the module exits.

**Business Rules Covered:** BR-001 (exit path)

#### User Interface
SCRN1 -- F1 = Return (row 22, white).

---

## Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| STC791/STC792 not staged | Student Leave Application un-confirm/confirm programs not staged. Processing logic unknown. | US-002, US-003, US-004 |
| SST221/SST222 not staged | Class Relief un-confirm/confirm programs not staged. Processing logic unknown. | US-002, US-003, US-004 |
| SST508 not staged | Teacher name building utility not staged. | US-002 |
| ERR,1/ERR,3/ERR,5/ERR,10 undefined paths | Several error messages defined but no code path found in staged source. Business should verify intended behaviour. | All |
| Commented-out earlier design | Superseded Cmd 02/03 implementations (STC754, STC763, STC764) are present as comments in the source. These represent old designs and should be removed. | US-002, US-003 |
| Type 6 path (Feb 2026) | Student Leave Application batch type added recently. Business should confirm STC791/792 are deployed. | US-002, US-003 |
| Screen title mismatch | Screen title "HR Confirmation Of ClassRelief Payout" does not reflect the Student Leave Application (type 6) path. | US-004 |

---

## Considerations for Modernisation

1. The batch type dispatch (type 1 vs type 6) is hard-coded. A routing configuration table would allow new types without program changes.
2. Four sub-programs (SST221, SST222, STC791, STC792) for two actions (confirm/un-confirm) across two types could be consolidated.
3. Payroll month rollover logic should be externalised as a named service.
4. Commented-out code blocks (earlier STC754/763/764 design) should be removed before modernisation.
5. Screen title should be updated to reflect all supported batch types.
6. ROLLUP/ROLLDOWN keys without a subfile should be clarified -- either implement a subfile list or remove the keys.

---

*End of User Stories*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC751_Class_Relief_Payout_Confirmation_HRD\*
