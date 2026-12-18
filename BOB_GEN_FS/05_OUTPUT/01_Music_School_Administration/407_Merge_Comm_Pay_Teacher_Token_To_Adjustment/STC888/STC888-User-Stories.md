# Merge Comm Pay Tchr Token To Adj
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Merge Comm Pay Tchr Token
To Adj module (STC888CL/STC888) from the perspective of the people who use it. Stories are
written in plain business language, grouped by theme, so that business stakeholders, product
owners, and testers can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Merge Comm Pay Tchr Token To Adj |
| Primary Program | STC888 |
| Controller | STC888CL |
| Menu | Music School Administration -- Teacher Payroll/Adjustment (option number not confirmed from source) |
| Parameters | GRP='YMS', PYT='C' |
| Business Area | Music School Administration -- Teacher Payroll / Adjustment |
| Primary Users | School administration users, payroll administrators |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC888CL.CLP, STC888.RPG, STC888FM.DSPF (staged) |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open and use the module |
| Epic 2: Merging Token Payments | US-002, US-003, US-004 | Selecting a batch and merging token payments into it |
| Epic 3: Error Guidance | US-005 | Clear messages when the merge cannot proceed |

---

## How to Access This Module

This module is accessed from the Teacher Payroll/Adjustment area of the Music School
Administration menu. Access is subject to the School User security check described in
US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Payroll/Adjustment | (option number not confirmed from source) | STC888CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to Merge Comm Pay Tchr Token To Adj

**As a** School Administration user,
**I want to** be sure that only authorised staff can open the merge module,
**so that** teacher payroll adjustment batches are protected from unauthorised merging.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity against
  the list of registered School Users, then only users with a School User account and access
  level 1 or higher are allowed in. Everyone else is turned away before the screen is shown.
- Given an authorised user passes the access check, then the merge screen (SCRN1) opens with
  the payroll process month pre-filled.
- Given a user attempts to merge a batch, then the system re-checks school access to that
  specific batch (SGM527) before allowing the merge.

**Business Rules Covered:** BR-001 (access check), BR-007 (batch school access)

---

## Epic 2: Merging Token Payments

---

### US-002 | See the Correct Payroll Process Month Automatically

**As a** Payroll Administrator,
**I want** the module to work out the current payroll process month for me,
**so that** I cannot accidentally merge token payments into the wrong period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module, when the system starts up, then it reads the school's Teacher
  Payroll Processing Day and shows the correct payroll process month (current month, or next
  month when today has reached the processing day) on the screen.
- Given the processing day record is missing for my school, then the message "Payroll process
  month not found." is shown and the merge cannot proceed.

**Business Rules Covered:** BR-002 (process month derivation)

---

### US-003 | Select an Existing Batch or Create a New Adjustment Batch

**As a** Payroll Administrator,
**I want to** pick an existing NEW adjustment batch from the batch search or create a new
one from this screen,
**so that** the merged token payments land in the right batch.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd03 (SearchBatch#), then the shared batch search (STC544) opens and the
  batch number I pick is kept on the screen.
- Given I press Cmd09 (CrtNewBatch#), when the create program (STC543) succeeds with
  adjustment type '5', then the confirmation window SCRN2 is shown ("You have created Teacher
  Adjustment", the new Batch# is displayed, "Cmd 07 = to Continue") and returning continues
  on SCRN1 with the new batch number.
- Given I press Cmd01 (Return), then the module closes and I return to the menu.

**Business Rules Covered:** BR-003 (batch selection / new batch creation)

---

### US-004 | Merge Token Payments Only When Everything Checks Out

**As a** Payroll Administrator,
**I want** the system to fully validate the batch and the token payment records before
merging,
**so that** the adjustment batch only ever receives legitimate, unprocessed token payments
for the current period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a batch number and press Cmd07 (Accept), when the batch exists, has status
  'N' (NEW), belongs to the current payroll period, passes my school access check, and is a
  Token Pay batch, then the system proceeds to the token record checks.
- Given the token process month has payment records that are not yet processed, then their
  school/year/month identify the merge target.
- Given all checks pass and I have pressed Cmd07, then the merge program STC889 is called
  with my user number, the process month, the target school/year/month, the batch number,
  and the group/pay-type parameters ('YMS'/'C').
- Given I press Enter instead of Cmd07, then the screen is re-validated and re-displayed
  without merging.
- The internal behaviour of STC889: Unable to determine from source code (not staged).

**Business Rules Covered:** BR-004 through BR-010

---

## Epic 3: Error Guidance

---

### US-005 | Clear Error Guidance When the Merge Cannot Proceed

**As a** Payroll Administrator,
**I want** specific messages when my merge is rejected,
**so that** I know exactly what to correct (batch number, batch state, period, or authority).

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the batch number is blank, then "Payroll Batch# must not be BLANK !" is shown.
- Given the batch does not exist, then "Payroll Batch does not exist." is shown; if it is not
  in NEW status, "Batch# is not 'NEW Adjustment Batch', access not allowed!" is shown.
- Given the batch is for a different period, then "Payroll Batch selected is not for current
  Payroll Period." is shown; if it is not a Token Pay batch, "Payroll Batch is NOT for Token
  Pay, Merge not allowed." is shown.
- Given I have no school access to the batch, then "You have no authority to access the
  Payroll Batch !" is shown.
- Given the token process month is blank or invalid, then "Token Pay Process Month must not
  be blank." or "Token Pay Process Month not valid." is shown.
- Given no token payment record exists for the month, then "Token payment record not found
  for the process month." is shown; if the record is already processed, "Token payment
  record processed, pls check." is shown.
- Given any error is shown, then the screen is re-displayed with my entered values for
  correction.

**Business Rules Covered:** BR-004 through BR-009 (error messages)

---

## Known Gaps and Business Risks

| Gap | Impact on these stories |
|---|---|
| STC889 (merge program) not staged | US-004 cannot be verified beyond the hand-off point; the actual write behaviour is unknown. |
| STCTPH/STCTPD file definitions not staged | Data-level verification of the token record checks is not possible from staging. |
| Shared RPG across three variants | US-002 to US-004 describe the 'YMS'/'C' variant; fixed-pay and Lic/Sat variants differ only by CLP parameters. |

---

## Considerations for Modernisation

1. **One parameterised merge service** instead of three CLP variants around one RPG.
2. **Show batch status meaning** on the screen (e.g. the batch's current status and what
   states allow merging) to reduce "not NEW" confusion.
3. **Prevent past-period merges in the UI** by graying out batch search results outside the
   current period.
4. **Standardise error message wording** across the merge family.

---

*End of STC888 User Stories (Business View v2.0)*
*Traced to local staged source: STC888CL.CLP, STC888.RPG, STC888FM.DSPF*
*Document standard: Business View v2 | December 2026*