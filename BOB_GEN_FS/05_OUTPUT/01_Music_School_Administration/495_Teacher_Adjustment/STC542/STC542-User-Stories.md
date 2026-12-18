# Teacher Adjustment
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Adjustment
module (STC542CL/STC542) from the perspective of the people who use it. Stories are
written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher Adjustment |
| Primary Program | STC542 |
| Controller | STC542CL |
| Menu | Music School Administration -- Teacher Payroll (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher Payroll |
| Primary Users | Teacher administration users, payroll users, education department approvers |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC542CL.clp, STC542.rpg, STC542FM.dspf (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module and action batches |
| Epic 2: Finding Batches | US-002 | Searching and loading adjustment batches |
| Epic 3: Creating and Actioning Batches | US-003, US-004, US-005 | Adding, maintaining and approving adjustment batches |
| Epic 4: Reviewing Batches | US-006 | Viewing batch detail |
| Epic 5: Reporting | US-007 | Producing the printed listing |

---

## How to Access This Module

This module is accessed from the Teacher Payroll area of the Music School Administration
menu. Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Payroll | (option number not confirmed from source) | STC542CL |

---

## Epic 1: Access and Security

### US-001 | Secure Access to Teacher Adjustment

**As a** Teacher Administration user,
**I want to** be sure that only authorised staff can open the Teacher Adjustment module,
**so that** payroll adjustment batches are protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users, then only users with a School User account
  and access level 1 or higher are allowed in. Everyone else is turned away before the
  screen is shown, with no error message.
- Given an authorised user passes the access check, then the batch entry screen (SCRN1)
  opens and the payroll processing day for the current month is read; if that processing
  day is not set up, the user sees "Teacher Payroll Processing Day not being set up !".
- Given a user loads a batch belonging to a school they have no access to, then the system
  refuses with "Batch is not accessible, please check your access school !".
- Given the Program Access Level Control record for this program has not been set up, then
  the user is refused with "Program Access Level Control record not being set up !".

**Business Rules Covered:** BR-001, BR-002, BR-005, BR-006, BR-007

#### User Interface

No screen is presented during the access check. (green-screen titles: 'STC542-1' /
'STC542-2', DDS record formats: SCRN1 / SCRN2)

---

## Epic 2: Finding Batches

### US-002 | Search and Load an Adjustment Batch

**As a** Teacher Administration user,
**I want to** search for an adjustment batch by store instead of remembering batch numbers,
**so that** I can quickly load a batch and review or action it.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd03 (Srch Adjustm Batch) on the entry screen, then the batch search
  program (STC544) opens, pre-filled with the current year/month.
- Given I pick a batch in the search, then the system checks that the batch header exists
  and that I have access to its school, and if the checks pass the batch header screen
  (SCRN2) opens showing: batch number, payment year/month, store/school with short name,
  status with description, adjustment type, batch total amount, total number of
  adjustments, and the created / approved / processed audit trail with user names.
- Given the batch I picked does not exist, then "Batch record not exist, please check !"
  is shown and I return to the entry screen.
- Given I cancel the search, then I stay on the entry screen.
- Given I type a batch number directly and press Cmd07 (Accept), then the same access
  checks run and the header screen opens.

**Business Rules Covered:** BR-004, BR-005, BR-015, BR-017, BR-018

#### User Interface

**Screen:** Teacher Adjustment (SCRN1). Entry field Adjustment Batch# (row 9). Action
keys: Cmd 01 = Return, Cmd 03 = Srch Adjustm Batch, Cmd 05 = Print, Cmd 07 = Accept,
Cmd 09 = Add Batch.

---

## Epic 3: Creating and Actioning Batches

### US-003 | Add a New Adjustment Batch

**As a** Teacher Administration user,
**I want to** start a new adjustment batch,
**so that** individual teacher adjustments can be grouped and later approved for payroll.

**Priority:** P0 -- Must Have | **Confidence:** High (for this module's part; the add
record program STC543 does the detailed work)

#### Acceptance Criteria

- Given I press Cmd09 (Add Batch) on the entry screen, then the add-record program
  (STC543) opens with the adjustment type preset to "2" (Adjustment) and my user number.
- Given I complete or cancel that program, then control returns: if it signals "Cmd07
  pressed" the module proceeds to the batch action point (loading the new batch into
  STC545/STC861 processing); otherwise I return to the entry screen.
- Given the batch number is still zero when carried forward, then "Adjustment Batch
  Number cannot be zero !" is shown.

**Business Rules Covered:** BR-012

#### User Interface

**Screen:** Teacher Adjustment (SCRN1). 'Cmd 09 = Add Batch' label at row 23, column 63.

---

### US-004 | Maintain Batch Detail

**As a** Teacher Administration user,
**I want to** maintain the detail lines of an adjustment batch while it is still open,
**so that** the batch contains the correct adjustments before approval.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a batch header screen is open and I press Cmd02 (Maint Batch Detail), then the
  action is accepted ONLY if all of these hold: the batch status is "N" (not yet
  approved/processed), the batch type is ordinary Adjustment (type 2), and the batch
  payment month equals the current system month.
- Given the batch is not type 2, then "Amendment not allow for MC Ref/Exam/Incentive/Token
  Batch." is shown and the screen redisplays.
- Given the batch payment month is before the current month, then "Sorry, you are not
  allowed to MAINTAIN records !" is shown and the screen redisplays.
- Given all conditions hold, then the batch detail maintenance program (STC545, or STC861
  when the batch's school is 150 / Education) is called; afterwards the header screen
  redisplays with refreshed totals.

**Business Rules Covered:** BR-009, BR-010, BR-013

#### User Interface

**Screen:** Teacher Adjustment (SCRN2). 'Cmd 02 = Maint Batch Detail' label at row 22,
column 24.

---

### US-005 | Approve a Batch

**As a** payroll approver (education department user),
**I want to** approve a batch once its adjustments are complete,
**so that** the batch can flow into teacher payroll processing.

**Priority:** P0 -- Must Have | **Confidence:** High (with the flagged risk in BR-011)

#### Acceptance Criteria

- Given a batch header screen is open and I press Cmd03 (Approve Batch), then approval
  proceeds only if my user holds the special access level for this program (the approval
  flag); otherwise "Sorry, you are not authorised to Approve the batch !" is shown.
- Given the batch payment month is earlier than the current month, then the message
  "Batch past approval period.Not allow to approve." is displayed -- NOTE: in the current
  source the code that would stop processing after this message is commented out, so the
  action continues. This is a known risk (BR-011).
- Given approval proceeds, then the batch action program (STC545, or STC861 for school 150)
  is called; afterwards the header screen redisplays with refreshed status and audit data.
- Given today is at or past the payroll processing day for the month, then the approval
  window has already rolled to the next month (BR-003), so the current month's batches are
  treated as past period.

**Business Rules Covered:** BR-003, BR-008, BR-011, BR-013

#### User Interface

**Screen:** Teacher Adjustment (SCRN2). 'Cmd 03 = Approve Batch' label at row 22,
column 58 (red).

---

## Epic 4: Reviewing Batches

### US-006 | View Batch Detail

**As a** Teacher Administration user or auditor,
**I want to** view the detail lines of any batch regardless of its type,
**so that** I can check what the batch contains without changing it.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given a batch header screen is open and I press Cmd04 (View Batch Detail), then the
  detail viewer (STC739) opens with the batch number and my user number.
- Given the batch is any transaction type (class relief, adjustment, examiner fee,
  incentive, token, student leave relief, exam grade incentive), then viewing is allowed
  -- the old restriction to Teacher Medical Relief batches was removed in 2011.
- Given I finish in the viewer, then I return to the batch header screen.

**Business Rules Covered:** BR-014

#### User Interface

**Screen:** Teacher Adjustment (SCRN2). 'Cmd 04 = View Batch Detail' label at row 23,
column 24.

---

## Epic 5: Reporting

### US-007 | Print the Adjustment Batch Listing

**As a** Teacher Administration user or Manager,
**I want to** produce a printed listing of the adjustment batches,
**so that** management can review the batches on paper.

**Priority:** P2 -- Nice to Have | **Confidence:** Medium (the listing controller STC546CL
is staged; its report layout was not re-traced for this document)

#### Acceptance Criteria

- Given I press Cmd05 (Print) on the entry screen, then the print controller (STC546CL)
  is called and I return to the entry screen.
- Given the listing runs: its contents and layout are defined inside STC546CL; Unable to
  determine from source code for this document (the controller's own logic was not traced
  line-by-line here).

**Business Rules Covered:** BR-016

#### User Interface

**Screen:** Teacher Adjustment (SCRN1). 'Cmd 05 = Print' label at row 22, column 63.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Past-period approve guard disabled | The stop-code after the "batch past approval period" message is commented out; the approve action continues after the message. | US-005 |
| Approval flag overwritten ('A' then 'V') | The value passed to the action program on the approve path is 'V', not 'A'. Downstream meaning needs confirmation in STC545/STC861. | US-005 |
| Real logic lives in delegated programs | STC543 (add), STC545/STC861 (action), STC739 (view) hold the batch write logic; this module only controls access and routing. | US-003, US-004, US-005, US-006 |
| Maintenance window is narrow | Detail can only be maintained for status "N", type 2, current-month batches. Any later correction requires the dedicated programs elsewhere in the system. | US-004 |
| Minimum access level hardcoded | The entry check level (1) is fixed in the controller source. | US-001 |

---

## Considerations for Modernisation

1. **Make the approve guard explicit.** Decide and code whether past-month approval is
   blocked or allowed; today the message and the behaviour contradict each other.
2. **Unify the action call.** One action program with an explicit action code instead of
   flag overwriting ('A'/'V') and a school-150 special case.
3. **Widen or configure the maintenance window** so legitimate late corrections do not
   require workarounds.
4. **Move access levels into configuration** instead of compiled-in constants.
5. **Recover full documentation of STC543/STC545/STC861/STC739** before migration, since
   they own the batch data.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC542_Teacher_Adjustment\STC542FM.dspf**Provenance: copy+adapt of the S401 Teacher Adjustment (401_Teacher_Adjustment\STC542) document set for module S495 (495_Teacher_Adjustment\STC542); S-No metadata updated; spot-checked against staged STC542 sources December 2026.*
