# Teacher Class Relief Entry By Class
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Class Relief
Entry By Class module (STC774CL/STC774) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher Class Relief Entry By Class |
| Primary Program | STC774 |
| Controller | STC774CL |
| Menu | Music School Administration -- Teacher Leave / Class Relief area (exact menu option Unable to determine from source code) |
| Access Level | School user, minimum level 1 (SGM580 gate, silent exit) |
| Source Files | STC774CL.CLP, STC774.RPG, STC774FM.DSPF |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics. Each epic covers a distinct
business theme within the Teacher Class Relief Entry By Class module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Identifying the Leave Application Batch | US-002, US-007 | Finding the batch and protecting against invalid inputs |
| Epic 3: Reviewing the Classes Affected | US-003, US-004 | Seeing (and narrowing) the list of classes waiting for relief update |
| Epic 4: Updating the Relief | US-005, US-006 | Setting the relief teacher and committing the selected classes |

---

## How to Access This Module

This module is accessed from the teacher leave / class relief area of the Music School
Administration menu. Access is subject to the school user security check described in
US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Leave / Class Relief area | (exact option Unable to determine from source code) | STC774CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the module and what happens when access is
verified before the screen appears.

---

### US-001 | Secure Access to the Module

**As a** school administration user,
**I want to** be sure that only authorised school staff can open the Teacher Class
Relief Entry By Class module,
**so that** teacher leave and class relief data is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user against the
  registered school users, then only users with a school user account and access level 1
  or higher are allowed in.
- Given an authorised user passes the check: the entry screen opens with the current
  date and time in the header, showing a Leave Application# field and an optional
  Class# field.
- Given an unauthorised user attempts to open the module: the screen never appears and
  the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (access check required)

**Key Dependency:** Requires the school user register to be maintained with up-to-date
user accounts and access levels. If the register is unavailable, no one can open this
module.

#### User Interface

No screen is presented during the access check. If the user passes, the entry screen
opens immediately; if not, the system returns quietly to the calling menu. (green-screen
title: 'Teacher Class Relief Entry By Class', screen id STC774-1, DDS record format:
SCRN0)

---

## Epic 2: Identifying the Leave Application Batch

This epic covers how the user identifies the leave application batch whose class relief
needs updating, and the guards that keep invalid or voided batches out of the process.

---

### US-002 | Identify the Leave Application Batch to Work On

**As a** school administration user,
**I want to** specify the leave application batch I need to work on -- either by typing
its number or by searching for it,
**so that** I can open the list of classes waiting for relief update without having to
remember the exact number.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I know the number: I can type the 8-digit Leave Application# directly and press
  Enter; the system validates it (not blank, exists, not voided) before anything else.
- Given I do not know the number: I can press Cmd02 (Search Leave Application) to open
  the leave application search, select one, and the number is filled in for me; a valid
  selection is accepted, and I then press Cmd07 (Accept) to open the class list.
- Given I cancel the search: I return to the entry screen with the field unchanged and
  no error.
- Given I press Cmd01 (Return) on the entry screen: the module closes and I return to
  the menu.

**Business Rules Covered:** BR-003 (not blank), BR-004 (exists / not voided), BR-005
(Cmd02 opens the search)

#### User Interface

**Screen:** Teacher Class Relief Entry By Class, entry screen (green-screen title:
'Teacher Class Relief Entry By Class', screen id STC774-1, DDS record format: SCRN0).
Leave Application# (Z-edited 8 digits, turquoise) at row 8 column 39; Class# (optional,
Z-edited 8 digits, turquoise) at row 10 column 39 with the note "(Blank for all
classes)". Footer prompts: 'Cmd 01 = Return', 'Cmd 02 = Search Leave Application',
'Cmd 07 = Accept'. Error messages appear at row 19 in red.

---

### US-007 | Be Protected From Invalid Inputs

**As a** school administration user,
**I want to** be stopped with a clear message when the application or class I give does
not exist, is voided, or has nothing to update,
**so that** I never commit a relief update against the wrong or a dead batch.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Enter or Cmd07 with a blank Leave Application#: the error "Leave
  Application# must not be BLANK." is shown and the field is highlighted.
- Given I give an application number that does not exist: the error "Leave Application#
  is not exist, please check." is shown and the field is highlighted.
- Given the application's status is voided: the error "Leave Application batch is
  VOIDED, not allowed to proceed." is shown.
- Given I enter a Class# that does not belong to the application: the error "Class #
  does not exist in this application batch#." is shown and the Class# field is
  highlighted.
- Given I enter a Class# whose records are no longer waiting for relief update: the
  error "This class does not have any rec waiting for relief update." is shown and the
  Class# field is highlighted.
- Given I enter a relief teacher on the relief screen who is blank, unknown, or no
  longer active: the errors "Teacher# cannot be BLANK.", "Teacher# is not valid.", or
  "Teacher is no longer ACTIVE." are shown respectively.

**Business Rules Covered:** BR-003, BR-004, BR-006, BR-009

#### User Interface

**Screen:** Entry screen (DDS record format: SCRN0) and relief screen (DDS record
format: SCRN1). Error messages appear at row 19 (entry screen) or row 21 (relief
screen) in red; the relevant field switches to reverse image with the cursor until the
next screen refresh.

---

## Epic 3: Reviewing the Classes Affected

This epic covers how the user sees the classes of the batch that still need their
relief updated, and how the list can be narrowed to a single class.

---

### US-003 | See Every Class of the Batch Waiting for Relief Update

**As a** school administration user,
**I want to** see the full list of classes in the batch whose relief still needs to be
updated, with the leaving teacher and leave type shown at the top,
**so that** I know exactly what I am about to process, including the times and dates of
each affected class.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd07 (Accept) on a validated application: the relief screen opens,
  showing the leave application number, the leaving teacher's number and full name, and
  the leave type code.
- Given the screen opens: the list shows every relief record of the batch whose status
  is "waiting for relief update" (status A), one row per class, with the class number,
  course reference, affected school, leave date, day, start time, end time, hours, and
  the pay-deduction date.
- Given I am authorised for multiple schools: the list mixes classes from all my
  authorised schools; classes from other schools are silently omitted.
- Given there are more than 12 matching classes: I can page with the Roll keys ("Roll
  Keys to Page").
- Given I press Cmd01 (Return) on the relief screen: I go back to the entry screen
  (the module does not close).
- Given the leaving teacher's name cannot be resolved: a blank name is shown (the
  module continues).
- The leave type description field next to the code is blank at runtime (the lookup was
  disabled in the 070918 modification); only the 2-character code is visible.

**Business Rules Covered:** BR-007 (status A only), BR-008 (school authorisation),
BR-010 (leaving teacher / leave type display), BR-015 (12-row pages)

**Key Dependency:** Depends on the user's authorised-school setup (the per-record
school check). A class whose record has already moved past the "waiting" status no
longer appears.

#### User Interface

**Screen:** Teacher Class Relief Entry By Class, relief screen (green-screen title:
'Teacher Class Relief Entry By Class', screen id STC774-2, DDS record formats: SCRN1
control, SCRN2 subfile rows, SCRN3 footer). Header area: 'Leave Application#:' (row 3,
green), 'Leave Type:' code (row 3, red) with a blank description field, 'Teacher On
Leave..:' number and name (row 4, name in blue), 'Relief Teacher....:' number (row 5,
yellow, underlined) and name (pink), 'Class#............:' (row 6, turquoise) with the
note "(Blank for all classes)". List column headers (rows 7-8, blue): Class, Course,
Affected, Leave Date, Day, Start Time, End Time, Hours, Std, Created Date, Record
status. Footer: 'Cmd 01 = Return', 'X = SelectClassToUpdateRelief', 'Roll Keys to
Page', 'Cmd 07 = Proceed' (pink).

---

### US-004 | Work on a Single Class Only

**As a** school administration user,
**I want to** enter one Class# to narrow the list to that class,
**so that** I can update the relief for a single class without scrolling through the
whole batch.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a valid Class# on the entry screen: the list shows only that class, and
  its row is pre-selected with an "X" (ready for immediate Cmd07).
- Given I enter a Class# that does not belong to the batch: the error "Class # does not
  exist in this application batch#." is shown.
- Given I enter a Class# with no records waiting for relief update: the error "This
  class does not have any rec waiting for relief update." is shown.
- Given I am on the relief screen and change the Class# field: the same validity checks
  apply; the list is re-filtered to that class when the list is re-loaded (Cmd02,
  "change on screen"), and the matching row is pre-selected.
- Given I clear the Class# (0): all classes of the batch are listed again, nothing
  pre-selected.

**Business Rules Covered:** BR-006 (class filter with pre-selection)

#### User Interface

**Screen:** Entry screen (DDS record format: SCRN0, Class# at row 10) and relief screen
(DDS record format: SCRN1, Class# at row 6). The pre-selection "X" appears in the first
column of the matching list row; the footer prompts 'X = SelectClassToUpdateRelief'.

---

## Epic 4: Updating the Relief

This epic covers assigning the relief teacher and committing the relief update for the
selected classes.

---

### US-005 | Set the Relief Teacher for the Batch

**As a** school administration user,
**I want to** enter the relief teacher who will cover the leaving teacher's classes,
**so that** the selected classes are updated with the correct replacement.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a valid relief teacher number: the teacher's full name is displayed
  next to the field (pink), and the screen is ready for selection and Cmd07.
- Given I leave the field blank: the error "Teacher# cannot be BLANK." is shown and the
  field is highlighted.
- Given I enter a number that is not in the teacher register: the error "Teacher# is
  not valid." is shown and the field is highlighted.
- Given the teacher has a quit date on record on or before today: the error "Teacher is
  no longer ACTIVE." is shown and the field is highlighted.

**Business Rules Covered:** BR-009 (relief teacher must be specified and valid)

#### User Interface

**Screen:** Relief screen (DDS record format: SCRN1). 'Relief Teacher....:' label at
row 5 column 2; number field (Z-edited 5 digits, yellow, underlined) at row 5 column
22; resolved name (pink) at row 5 column 31.

---

### US-006 | Update the Relief for the Selected Classes

**As a** school administration user,
**I want to** mark the class rows I want to update with an "X" and press Cmd07
(Proceed),
**so that** the relief for exactly those classes is committed in one pass.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark one or more rows with "X" (and a valid relief teacher is in place) and
  press Cmd07 (Proceed): each marked class is passed, in list order, to the per-class
  relief update program together with the batch number, the row's case sequence, the
  relief teacher, and a payroll flag derived from that row's deduct-pay setting
  (payroll flag 'N' when the row's deduct-pay setting is 'Y', otherwise 'Y').
- Given I mark no rows and press Cmd07: the error "Please select by 'X' the record." is
  shown and nothing is updated.
- Given I leave some rows unmarked: those classes remain in the waiting status and will
  appear in the list again.
- Given the pass has completed: the list is re-loaded; classes whose record is no
  longer in the waiting status drop off the list.
- The detailed data effects of the relief update (what is changed on the record and any
  downstream payroll or schedule effects) happen inside the per-class relief update
  program (STC724), whose source was not available in the staged sources -- the exact
  side effects are Unable to determine from source code until STC724 is reviewed.

**Business Rules Covered:** BR-011 (at least one selection), BR-012 (per-class handover
to STC724), BR-013 (payroll flag derivation), BR-014 (no local data writes)

#### User Interface

**Screen:** Relief screen (DDS record format: SCRN2 for the selection flag). The "X"
selection flag is the first column of each list row (row 9, column 2). The footer shows
'X = SelectClassToUpdateRelief' and 'Cmd 07 = Proceed' (pink, highlighted). There is no
confirmation prompt before the update runs, and no summary is shown of what was updated
before the list reloads.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these when
planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Relief update program STC724 source not available | Everything Cmd07 actually does happens inside STC724, whose source was not found in the staged BIBASSRC sources. The meaning of the payroll flag and the "selection key" parameter, and all data effects, are undocumented in this batch. | US-006 |
| Inverted payroll flag | The payroll flag is 'N' when a row says deduct pay = 'Y' and 'Y' otherwise. Until STC724 is reviewed this inversion cannot be confirmed against business intent. | US-006 |
| Search program STC720 source not available | The Cmd02 search behaviour happens inside STC720, which was not found in the staged sources. | US-002 |
| Leave type description never shown | Only the 2-character leave type code is visible; the description lookup (added in 070918) is commented out at runtime. | US-003 |
| No confirmation before the batch update | Cmd07 processes every marked row with no summary or confirmation; an accidental press updates every marked class. | US-006 |
| User number fallback to zero | If the IBM i profile is not registered in the user preference file, the module runs with user number 0; the visible scope then depends on the school-authority check's handling of that value. | US-001, US-003 |

---

## Considerations for Modernisation

1. **Recover or re-specify STC724 and STC720.** Their sources are missing from the
   source library; the relief update and search flows cannot be migrated without full
   specifications.

2. **Confirm and document the payroll-flag rule.** The deduct-pay to payroll-flag
   inversion should be verified with the business owner and expressed in business terms
   (e.g. "the record keeps the teacher's normal pay" vs "the record is excluded from
   this payroll pass").

3. **Add a confirmation summary.** Before the update runs, show the marked classes, the
   relief teacher, and the payroll flag per row; request confirmation.

4. **Show the leave type description.** Re-enable the (currently commented-out) leave
   type table lookup, or resolve the code from the leave type master at display time.

5. **Pass the authenticated user number down.** The controller already knows the user
   number from the auth check; passing it would remove the user-number-0 fallback for
   unregistered profiles.

6. **Add a per-row result feedback.** After Cmd07, indicate which rows were updated and
   surface any failures from the per-class relief update program.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC774_Teacher_Class_Relief_Entry_By_Class\*
