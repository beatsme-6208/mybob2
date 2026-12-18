# Medical Reimbursement Generation Date Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Medical Reimbursement
Generation Date Maintenance module (STC826) from the perspective of the people who use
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
| Module | Medical Reimbursement Generation Date Maintenance |
| Primary Program | STC826 |
| Controller | None -- no CLP wrapper; called directly from the menu/job |
| Menu | Music School Administration area (option number Unable to determine from source code) |
| Access Control | None in the staged source; enforced by the calling menu and IBM i object authority |
| Business Area | Music School Administration -- Teacher Medical Reimbursement |
| Primary Users | Payroll administration users, medical reimbursement batch coordinators |
| Source Files | STC826 (RPG, 704 lines), STC826FM (DSPF, 184 lines) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 6 user stories in this document are grouped into 3 epics. Each epic covers a distinct
business theme within the Medical Reimbursement Generation Date Maintenance module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Scheduling Generation Runs | US-001, US-002, US-004 | Adding, amending, and deleting generation-month records |
| Epic 2: Protecting Completed Periods | US-003 | Keeping past months frozen |
| Epic 3: Finding Records and Proving What Changed | US-005, US-006 | Browse/search access and the audit trail |

---

## How to Access This Module

This module is accessed directly from the menu -- No CLP wrapper -- called directly from
the menu/job; authorisation enforced by the calling menu and IBM i object authority. The
exact menu option number is Unable to determine from source code.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration area | (option number Unable to determine from source code) | STC826 |

---

## Epic 1: Scheduling Generation Runs

This epic covers the core maintenance: creating the generation-month record that
parameterises a medical reimbursement batch run, correcting it while the month is still
open, and removing mistaken future records.

---

### US-001 | Schedule a New Generation Month

**As a** payroll administration user,
**I want to** add a new generation month with its run date, entitlement period, teaching
hours months, and quit-date cutoff,
**so that** the medical reimbursement batch for that month has correct parameters to run
with.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 (Add rec) on the search screen: the detail screen opens with a
  blank record and the Generation Yr/Mth field editable.
- Given I enter a generation month that is earlier than the current month and press
  Enter: the message "Generate month must be >= System month." is shown.
- Given I enter a generation month that already has a record and press Enter: the
  message "Generate rec already exist.Pls check." (verbatim) is shown.
- Given I leave the Generation Day blank: "Day number must be entered." is shown.
- Given I enter a day that does not exist in the generation month (for example 31 in
  February): "Day number must within the generate month." (verbatim) is shown.
- Given the generation date (month + day) is on or before today: "Generate date  must be
  >  System date." (verbatim) is shown.
- Given a payroll process date is defined for the generation month and the generation
  date is on or before it: "Generation date must be > Teacher payroll process date." is
  shown.
- Given I enter the entitlement From/To dates: the From month must be after the
  generation month and the To date must be on or after the From date, otherwise the
  matching message is shown.
- Given I enter the teaching-hours From/To months: both must be valid year-months, To
  must be after From, and To must not be later than the generation month.
- Given I enter the quit-date cutoff: it must be a valid date and its month must be on
  or before the teaching-hours From month.
- Given all fields are valid and I press Enter: the new record is created, the
  creation/last-updated audit fields carry my user number and the current date and
  time, an ADD entry is written to the change log, and I return to the search screen.

**Business Rules Covered:** BR-005 (current/future month, no duplicate), BR-006
(generation date rules), BR-007 (entitlement start), BR-008 (entitlement end), BR-009
(teaching hours start), BR-010 (teaching hours end), BR-011 (quit-date cutoff)

#### User Interface

**Screen:** detail screen (green-screen label: 'STC826-2', screen title 'Medical
Reimbursement Generation - Table'). Row 5: Generation Yr/Mth (editable in add mode,
underlined teal; protected in change mode). Row 6: Generation Day. Row 8: Entitlement
From and To (DDMMYYYY). Row 10: Teaching Hrs From and To (YYYYMM) with a '(YYYYMM)'
hint. Row 12: Quit Date Cutoff (DDMMYYYY). Rows 13-14: the on-screen note (verbatim,
sic): "Note: Teachers whose quit date on/before cutoff date will not be include in the
generation batch". Row 21: message line (red). Row 23: 'Cmd 01 = Return'. Cmd09 on the
search screen starts add mode.

---

### US-002 | Amend an Existing Generation Record

**As a** payroll administration user,
**I want to** open an existing generation month and correct its parameters,
**so that** the batch runs with the right entitlement and teaching-hours windows.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a valid existing generation month on the search screen and press Enter:
  the detail screen opens with the record loaded; the Generation Yr/Mth is protected
  (not editable) and all other fields are editable.
- Given I change one or more fields and press Enter with all fields valid: the record is
  updated, the last-updated by/date/time are refreshed to my user number and the current
  date and time, a CHANGE entry with before/after images is written to the change log,
  and I return to the search screen.
- Given I press Enter without changing anything: the record is still re-saved and a
  CHANGE log entry is still written (the system does not detect "no change").
- Given the last-updated user of the record is a registered school user: their user
  number and name are shown in the audit block (rows 18-19).
- Given any field fails a validation rule (the same rules as adding): the matching
  message is shown on the message line and nothing is saved.

**Business Rules Covered:** BR-003, BR-004 (find the record), BR-006 to BR-011 (field
rules), BR-013 (unconditional update), BR-016 (audit refresh)

#### User Interface

**Screen:** detail screen (label 'STC826-2'). The audit block is visible for existing
records: 'Last Updated By..' row 18 (user number, pink; user name, blue), 'Last Updated
Date:' row 19 (date, blue; time, blue). The message line is row 21 (red). 'Cmd 24 =
Delete' appears at row 23, column 65 (red) for editable records.

---

### US-004 | Delete a Mistaken Future Generation Record

**As a** payroll administration user,
**I want to** delete a generation record for a future month that was created in error,
**so that** it does not trigger an unwanted batch run.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I open a record whose generation month is strictly in the future and press
  Cmd24: the record is deleted immediately (no confirmation prompt), a DELETE entry with
  the record's values is written to the change log, the message "Medical Reimbursement
  rec deleted successfully." (a positive message, shown on the red message line) is
  displayed, and I return to the search screen.
- Given I open a record for the current month and press Cmd24: nothing is deleted and no
  message is shown; the delete key is not even displayed for such records.
- Given I open a record for a past month: the delete key is not displayed at all (the
  record is read-only).

**Business Rules Covered:** BR-014 (delete only strictly future months, silent refusal),
BR-015 (DELETE log entry)

#### User Interface

**Screen:** detail screen (label 'STC826-2'). 'Cmd 24 = Delete' legend at row 23, column
65 (red), shown only for editable (current/future-month) records.

---

## Epic 2: Protecting Completed Periods

This epic covers the system's protection of generation months that are already in the
past.

---

### US-003 | Be Sure Past Generation Months Cannot Be Amended

**As a** payroll administration user,
**I want to** see that a generation month that has already passed opens read-only and
cannot be saved over or deleted,
**so that** completed reimbursement runs are never disturbed.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open a record whose generation month is earlier than the current month: every
  field (Generation Day, Entitlement From/To, Teaching Hrs From/To, Quit Date Cutoff) is
  displayed protected (not editable); the delete key is hidden.
- Given I change nothing and press Enter: the screen simply re-displays; no update is
  written and no log entry is created.
- Given the record is for the current month: it is still fully editable (and updatable),
  but it cannot be deleted.

**Business Rules Covered:** BR-012 (past-month lock), BR-014 (delete restriction)

#### User Interface

**Screen:** detail screen (label 'STC826-2'). Locked fields display in protected red
(Generation Day) or protected yellow/blue/green (the other fields); the audit block
remains visible.

---

## Epic 3: Finding Records and Proving What Changed

This epic covers getting to the right record quickly and having a trustworthy history of
what was changed, by whom, and when.

---

### US-005 | Find an Existing Generation Month Quickly

**As a** payroll administration user,
**I want to** type a generation month, browse forward and backward through the existing
months, or use the search enquiry,
**so that** I can reach the record I need without remembering every month on file.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a generation month that exists and press Enter: the detail screen opens
  directly.
- Given I type a generation month that does not exist and press Enter: the message
  "Reimbursement generate rec does not exist.Pls check." (verbatim) is shown.
- Given I press the Roll-Up key on the search screen: the next existing generation month
  is placed in the Generation Month field and the search screen re-displays (at the end
  of the list it wraps back to the first record).
- Given I press the Roll-Back key: the previous existing month is placed in the field
  (at the start of the list it wraps back to the last record).
- Given I press Cmd03 (Search Generate YM): the companion generation table enquiry opens;
  if I select a month there, the detail screen opens for that month; if I select
  nothing, I return to the search screen.
- Given I press Cmd07 (Accept) on the search screen: the screen re-displays and any
  message on the message line is cleared.

**Business Rules Covered:** BR-003 (month validation), BR-004 (record must exist),
BR-017 (browse), BR-018 (search enquiry)

#### User Interface

**Screen:** search screen (green-screen label: 'STC826-1', screen title 'Medical
Reimbursement Generation - Table'). Row 8: 'Generation Month :' with a 6-digit entry
field and a '(YYYYMM)' hint. Row 20: message line (red, highlighted). Row 21: screen
title line. Row 22: 'Cmd 01 = Return', 'Cmd 07 = Accept' (pink), 'Cmd 09 = Add rec'.
Row 23: 'Cmd 03 = Search Generate YM', 'Roll keys to Page' (green).

---

### US-006 | Have Every Change Traced in the Audit Log

**As a** payroll administration user and auditor,
**I want to** have every add, change, and delete recorded with the acting user, the
date and time, the operation, and the before/after values,
**so that** I can reconstruct how a generation month's parameters evolved and who
changed them.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I add a record: a log entry is written identifying the table, the generation
  month, the program, the operation 'ADD', and the record's values.
- Given I change a record: a log entry is written with the operation 'CHANGE', the
  before values (as they were before my save) and the after values (as saved).
- Given I delete a record: a log entry is written with the operation 'DELETE' and the
  deleted record's values.
- Given I open a record: the last-updated user number and name, and the last-updated
  date and time, are shown on screen.
- Note for auditors: for ADD entries the "before" image carries the new record's values
  and the "after" image is blank (the opposite of the change convention); log analysis
  must treat ADD entries accordingly.

**Business Rules Covered:** BR-015 (log entry per operation), BR-016 (audit identity and
timestamps), BR-002 (user number resolution)

#### User Interface

**Screen:** detail screen (label 'STC826-2'), audit block at rows 18-19. The change log
itself has no screen in this module; it is written to the shared change log file.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these
when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No program-level access control | No CLP and no School User check in the staged source; access relies on the calling menu and object authority. | All stories |
| Silent refusal of deletes | Deleting a current/past month does nothing and says nothing. | US-004 |
| No delete confirmation | A future-month record is deleted immediately. | US-004 |
| Unconditional re-save | Every Enter rewrites the record and appends a CHANGE log entry even when nothing changed. | US-002, US-006 |
| Past-month lock is silent | Saving edits on a locked past month is silently discarded. | US-003 |
| STCMRT structure not staged | The table's physical definition (including whether the old email field still exists) could not be confirmed from staged source. | US-001, US-002 |
| Change log structure not staged | The CHGLOG layout is inferred from the logging call only. | US-006 |
| Audit user can be 0 | If the IBM i profile is not registered in the user preference file, audit fields carry user number 0. | US-006 |

---

## Considerations for Modernisation

1. **Add an access check** (controller or in-program School User verification) so this
   maintenance function is protected independently of the menu.
2. **Confirm before deleting** and give explicit feedback when a delete is refused.
3. **Decide the current-month policy** (editable now, not deletable) with the business
   and implement it deliberately rather than by implication.
4. **Save only on actual change** to keep the audit trail meaningful.
5. **Standardise the log image convention** for add/change/delete.
6. **Fix the message wording** typos and spacing.
7. **Replace the shared date utilities** with native date handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC826_Medical_Reimbursement_Gen_Date_Maintenance\STC826FM.DSPF*
