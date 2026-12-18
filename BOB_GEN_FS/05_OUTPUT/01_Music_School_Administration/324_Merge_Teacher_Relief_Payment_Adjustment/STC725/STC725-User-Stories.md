# Merge Teacher Relief Payment Adjustment
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Merge Teacher Relief
Payment Adjustment module (STC725CL/STC725) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Merge Teacher Relief Payment Adjustment |
| Primary Program | STC725 |
| Controller | STC725CL |
| Menu | Music School Administration -- Payroll Adjustment area (exact menu option Unable to determine from source code) |
| Access Level | School user, minimum level 1 (SGM580 gate, silent exit); merge additionally requires an access record for the batch's school |
| Source Files | STC725CL.CLP, STC725.RPG, STC725FM.DSPF |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics. Each epic covers a distinct
business theme within the Merge Teacher Relief Payment Adjustment module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: The Payroll Period | US-002 | Seeing which payroll month is payable |
| Epic 3: Preparing the Adjustment Batch | US-003, US-004 | Finding or creating the batch to merge |
| Epic 4: Merging Into Payroll | US-005, US-006 | Committing the merge and being protected from merging the wrong batch |

---

## How to Access This Module

This module is accessed from the payroll adjustment area of the Music School
Administration menu. Access is subject to the school user security check described in
US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Payroll Adjustment area | (exact option Unable to determine from source code) | STC725CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the module and what happens when access is
verified before the screen appears.

---

### US-001 | Secure Access to the Module

**As a** school administration user,
**I want to** be sure that only authorised school staff can open the Merge Teacher
Relief Payment Adjustment module,
**so that** teacher payroll adjustment data is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user against the
  registered school users, then only users with a school user account and access level 1
  or higher are allowed in.
- Given an authorised user passes the check: the screen opens with the computed payroll
  year/month (display-only), the batch number field, and the on-screen merge warnings.
- Given an unauthorised user attempts to open the module: the screen never appears and
  the user is returned to the previous menu without an error message.
- Given the module is in use: in addition to entry access, merging a batch also
  requires that the user has an access record for the batch's school (see US-006).

**Business Rules Covered:** BR-001 (access check required)

**Key Dependency:** Requires the school user register to be maintained with up-to-date
user accounts and access levels.

#### User Interface

No screen is presented during the access check. If the user passes, the main screen
opens immediately; if not, the system returns quietly to the calling menu. (green-screen
title: ' Merge Teacher Relief Payment Adjustment', DDS record format: SCRN1)

---

## Epic 2: The Payroll Period

This epic covers how the system determines which payroll month the adjustment applies to.

---

### US-002 | See the Payroll Period That Is Currently Payable

**As a** payroll adjustment user,
**I want to** see on the screen which payroll year/month the adjustment applies to,
computed automatically from today's date and the payroll processing day,
**so that** I never merge relief payments against the wrong payroll month.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen opens before the payroll processing day of the current month: the
  "Teacher Payrol Yr/Mth" field shows the current year/month.
- Given the screen opens on or after the payroll processing day: the field shows the
  next year/month (with the December-to-January year roll-over applied, for example
  202512 becomes 202601).
- The field is display-only; it cannot be edited on the screen.
- Given the payroll processing dates for the current month are not set up: the screen
  opens with the error "Payroll payment date for current month not found." and the
  module cannot proceed (Cmd01 exits). The check repeats on every screen refresh, so if
  the record is removed while the screen is open, the error reappears on each refresh.

**Business Rules Covered:** BR-002 (computed payroll month), BR-003 (mandatory payroll
date record), BR-011 (year roll-over)

**Key Dependency:** Requires the teacher payroll processing dates (one record per
processing month) to be maintained. If the current month's record is missing, the module
is unusable until it is created.

#### User Interface

**Screen:** Merge Teacher Relief Payment Adjustment (green-screen title: ' Merge
Teacher Relief Payment Adjustment', DDS record format: SCRN1). 'Teacher Payrol Yr/Mth:'
label at row 8 column 17 with the value (Z-edited 6 digits, pink, display-only) at row 8
column 40 and the format note "( YYYYMM )" in blue.

---

## Epic 3: Preparing the Adjustment Batch

This epic covers how the user obtains the adjustment batch that will be merged -- by
searching for an existing one or creating a new one.

---

### US-003 | Find an Existing Adjustment Batch

**As a** payroll adjustment user,
**I want to** search the adjustment batches of the current month,
**so that** I can pick the class relief batch I prepared earlier without re-creating it.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd03 (Search Batch#): the shared adjustment batch search opens,
  listing batches of the current month whose status is "new" only, each with its type
  description.
- Given I mark a batch with "X" and press Enter: its number is filled into the Payroll
  Batch Number field and is immediately validated (exists, new status, current payroll
  period, my authority, class relief type); the screen re-displays. Note the search
  selection validates only -- it does NOT start a merge (the merge path is the Cmd09
  flow, US-005).
- Given I cancel the search (Cmd01 in the search): the value that was on the screen
  before the search is restored -- on a fresh screen this then produces the error
  "Payroll Batch# must not be BLANK."; if a number was already on screen it is restored
  and re-validated (a known usability defect; see Known Gaps).
- The search lists batches of the current calendar month; if the payroll month has
  already rolled to the next month, found batches will fail the "not for current
  Payroll period" check at merge time.

**Business Rules Covered:** BR-004 (Cmd03 search)

**Key Dependency:** Depends on the shared batch search program (STC544) and on the
adjustment batches that exist for the month.

#### User Interface

**Screen:** Main screen (DDS record format: SCRN1) with the footer prompt 'Cmd 03=
Search Batch#'. The search itself runs in a separate popup program.

---

### US-004 | Create a New Class Relief Adjustment Batch

**As a** payroll adjustment user,
**I want to** create a new class relief adjustment batch for the payable month,
**so that** I have a batch to merge the relief payments into.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 (CrtNewBatch#): the shared batch-creation program opens, where I
  choose one of my authorised schools (or accept my default school).
- Given I confirm the creation: a new batch is created of type "Class Relief", status
  "new", for the computed payroll month, with the next available batch number, and a
  pop-up window appears: "You have created Teacher Adjustment Batch# : <number>" with
  'Cmd 07 = to Continue'.
- Given I press Cmd07 on the pop-up: the new batch number is validated and the merge
  proceeds (US-005).
- Given I cancel the creation: I return to the main screen with no batch number and no
  batch is created.

**Business Rules Covered:** BR-005 (Cmd09 creates a type 1 / status N batch via the
shared program)

**Key Dependency:** Depends on the shared batch-creation program (STC543), the user's
authorised-school setup, and the access-level control records.

#### User Interface

**Screen:** Main screen (DDS record format: SCRN1) with the footer prompt 'Cmd 09=
CrtNewBatch#'; after creation, the confirmation window (DDS record format: SCRN2) shows
the created batch number in yellow with 'Cmd 07 = to Continue' in pink.

---

## Epic 4: Merging Into Payroll

This epic covers the merge itself and the guards that protect against merging the wrong
batch.

---

### US-005 | Merge a Validated Batch Into Payroll

**As a** payroll adjustment user,
**I want to** confirm the newly created adjustment batch on the pop-up window,
**so that** the batch is validated and its relief payments are merged into the payroll
batch for the payable month.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I created a batch with Cmd09 (US-004) and the confirmation window shows the
  created batch number: pressing Cmd07 on the window validates the batch (exists,
  status new, current payroll period, my school authority, class relief type) and then
  calls the merge program with my user number, the payroll month, and the batch number.
- Given the merge completes: I return to the main screen, ready for the next batch.
- The screen reminds me before merging (reverse-image text): "Please Check your leave
  application and relief payment details before you merge relief payment into payment
  batch".
- The screen warns (pink, blinking): "VOID/CHANGE OF PAYMENT ADJUSTMENT - IS NOT ALLOW
  AFTER MERGE" -- merging is treated as a one-way action for the adjustment.
- Note: the main screen's "Cmd 07 = Accept" label has no dedicated action in the
  source; pressing it behaves as Enter (see Known Gaps -- BR-012). The merge is
  initiated only through the Cmd09 creation flow.
- The detailed merge work (what is combined into the payroll batch, validations, audit)
  happens inside the merge program (STC726), whose source was not available in the
  staged sources -- the detailed behaviour is Unable to determine from source code until
  STC726 is reviewed.

**Business Rules Covered:** BR-006 (on-screen warnings), BR-007 (six-part batch
validation), BR-008 (merge delegated to STC726, initiated only by the create flow),
BR-009 (no local data writes), BR-012 (main-screen Cmd07 has no dedicated handler)

#### User Interface

**Screen:** The merge is confirmed on the pop-up window (DDS record format: SCRN2) with
'Cmd 07 = to Continue' in pink. The main screen (DDS record format: SCRN1) shows
'Cmd 07= Accept' in red at row 23 column 30, but that label has no dedicated action in
the source.

---

### US-006 | Be Protected From Merging the Wrong Batch

**As a** payroll adjustment user,
**I want to** be stopped with a specific message when the batch I give is blank, does
not exist, is no longer new, is for another payroll period, is outside my authority, or
is not a class relief batch,
**so that** relief payments are never merged into the wrong payroll batch.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the batch number is blank when the screen falls through to validation (Enter /
  Cmd07, or a search that returned nothing): the error "Payroll Batch# must not be
  BLANK." is shown and the field is highlighted.
- These checks also run when a batch is selected through the Cmd03 search -- in that
  case the selection is validated only; no merge is started.
- Given the batch number does not exist: the error "Payroll Batch# is not EXIST, please
  check." is shown.
- Given the batch is no longer in the "new adjustment batch" status: the error "Batch#
  is not 'NEW Adjustment Batch', access not allowed." is shown.
- Given the batch belongs to a different payroll month than the computed current
  period: the error "Payroll Batch selected is not for current Payroll period." is
  shown.
- Given I have no access record for the batch's school: the error "You have no
  authority to access the Payroll Batch." is shown.
- Given the batch is not a class relief batch (another adjustment type): the error
  "Payroll Batch is NOT for Class Relief, Merge not allowed." is shown.
- In all cases the merge program is NOT called.

**Business Rules Covered:** BR-007 (six-part batch validation, run on the search
selection path and before the merge)

#### User Interface

**Screen:** Main screen (DDS record format: SCRN1). The error message appears at row 20
column 10 in red; the Payroll Batch Number field switches to reverse image with the
cursor placed in it until the next screen refresh.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these when
planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Merge program STC726 source not available | Everything the merge actually does happens inside STC726, whose source was not found in the staged BIBASSRC sources. Its validations, data effects, and whether "no void/change after merge" is enforced are undocumented in this batch. | US-005 |
| One-way merge warning is text only | The "IS NOT ALLOW AFTER MERGE" warning is screen text in this module; enforcement would have to live in the merge program or downstream. | US-005 |
| No main-screen Cmd07 handler; latent re-merge | The main screen's "Cmd 07 = Accept" label has no dedicated action; pressing it behaves as Enter. The "batch created" flag lingers for the life of the program run, so after a create + merge, a plain Enter or Cmd07 can re-run the validation and re-invoke the merge program for the batch still on screen (guarded only if STC726 moves the batch out of status N -- source not staged). | US-005 |
| Search cancellation is a restore, not a no-op | Cancelling the Cmd03 search restores the value that was on the screen before the search; on a fresh screen this produces the "must not be BLANK" error. | US-003 |
| Search period vs merge period | The search lists batches of the current calendar month; the merge requires the computed payroll month. After the payroll processing day the two differ, so search results may be unmergeable. | US-003, US-006 |
| Module unusable without the payroll date record | If the current month's payroll processing date is not set up, the module opens with an error and cannot proceed; the check repeats on every screen refresh. | US-002 |
| Merge authority is an existence check only | The merge gate checks that an access record exists for the user and the batch's school; it does not compare access levels. | US-006 |

---

## Considerations for Modernisation

1. **Recover or re-specify STC726.** The merge program's source is missing from the
   source library; the merge behaviour cannot be migrated or fully documented without
   it.

2. **Fix the search cancellation and period mismatch.** Make cancellation a clean no-op
   (no spurious "must not be BLANK" error) and align the search period with the
   computed payroll month (or show both periods to the user).

3. **Implement (or relabel) the main-screen Cmd07, and reset the create flag.** Give
   the "Cmd 07 = Accept" label a defined behaviour, and clear the "batch created" flag
   after the merge so a later Enter/Cmd07 cannot re-invoke the merge program.

4. **Evaluate the access level at merge time.** Compare the user's access level for the
   batch's school against a required level instead of only checking record existence.

5. **Show batch details on the main screen.** After a search or creation, display the
   batch's type, school, status, and amount so the user can verify before merging.

6. **Add a confirmation step before the merge.** Given the one-way nature of the merge,
   a summary-and-confirm step would guard against an accidental Cmd07 on the
   confirmation window.

7. **Clean up dead code and messages.** Remove the four unused error messages
   (ERR,1, ERR,2, ERR,4, ERR,5); align the program header comment with the menu name.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC725_Merge_Teacher_Relief_Payment_Adjustment\*
