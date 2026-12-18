# Comm. Teacher Deployment Hours Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Comm. Teacher Deployment
Hours Maintenance module (STC883CL/STC883) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand the
underlying technical system.

---

## Metadata

| Field | Value |
|---|---|
| Module | Comm. Teacher Deployment Hours Maintenance |
| Primary Program | STC883 |
| Controller | STC883CL |
| Menu | Music School Administration -- "Comm. Teacher Deployment Hrs Mtd" |
| Business Area | Music School Administration |
| Primary Users | School administration users, education department users |
| Restriction | "Only for YMS schools" (program header note) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001, US-006 | Controlling who can open this module and which data is visible |
| Epic 2: Finding and Reviewing Deployment Data | US-002, US-003 | Locating and inspecting deployment records |
| Epic 3: Maintaining Deployment Records | US-004, US-005 | Voiding and creating deployment records |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | "Comm. Teacher Deployment Hrs Mtd" | STC883CL |

Access is subject to the School User security check described in US-001.

---

## Epic 1: Access and Security

### US-001 | Secure Access to Comm. Teacher Deployment Hours Maintenance

**As a** school administration user,
**I want to** be sure that only authorised school staff can open this module,
**so that** community teacher deployment data is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member selects the menu option, when the system checks the profile against
  the registered School Users, then only users with a School User account and access level
  1 or higher are allowed in. Everyone else is turned away before any screen is shown, with
  no error message.
- Given an authorised user passes the check, then the list screen opens with the current
  system month pre-filled.

**Business Rules Covered:** BR-001, BR-002

---

### US-006 | Trust That Only Relevant Teachers and Schools Appear

**As a** school administration user,
**I want to** the module to show only community (non-contract) teachers' deployments at
schools I am authorised for,
**so that** the list I work with is complete for my responsibility and free of other
schools' data.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given a teacher has a teaching contract covering the searched month, then that teacher's
  deployment records do not appear in the list.
- Given a deployment record belongs to a school I am not authorised for, then that record
  does not appear in the list (silently excluded).
- Given I try to create a record for a school I am not authorised for, then the system
  blocks it with "You are not authorised to access this school."

**Business Rules Covered:** BR-005, BR-006, BR-011

---

## Epic 2: Finding and Reviewing Deployment Data

### US-002 | Find Deployment Hours for a Month, Teacher, School, or Day

**As a** school administration user,
**I want to** list deployment records for a teaching month, optionally narrowed by teacher,
school, or day,
**so that** I can review exactly the deployments I am responsible for.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the current system year-month is pre-filled in the Teaching
  Month field.
- Given I leave the month blank and press Enter, then the system shows "Month must not be
  blank."
- Given I enter an invalid month, then the system shows "Month must be in YYYYMM format."
  (and a month outside the allowed year range is rejected by the year-range check).
- Given I enter a teacher number that does not exist, then the system shows "Teacher Number
  not exist, please check." and does not run the search.
- Given I press Cmd02, then the shared Teacher Search popup opens and the selected teacher
  number fills the Teacher# filter.
- Given valid filters, then the list shows matching deployment rows with teacher number,
  teacher name, base name, day code and description, school, Peak/Non-Peak/Sat/Sun type,
  start/end times, and total hours.
- Given I page with the roll keys, then more matching rows load page by page.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006, BR-007

---

### US-003 | View the Detail of a Deployment Hours Record

**As a** school administration user,
**I want to** open a full detail view of a listed deployment record,
**so that** I can verify the teacher, availability envelope, time band, hour type, and
audit trail before acting on it.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type 'I' in the Select column of a row and press Enter, then the detail screen
  opens showing: teacher number and name, teacher joined/quit dates, month, teaching day
  and description, YMS school number and name, start/end times, total hours, peak type and
  description, LA peak/non-peak/total hours from the teacher's availability record, and the
  create/update audit trail with user names.
- Given the teacher has no availability record covering the month, then the LA hour figures
  show zero/blank.
- Given I press Cmd01 on the detail screen, then I return to the list unchanged.

**Business Rules Covered:** BR-007, BR-019, BR-020

---

## Epic 3: Maintaining Deployment Records

### US-004 | Void a Current or Future Deployment Hours Record

**As a** school administration user,
**I want to** void a deployment record for the current or a future month,
**so that** cancelled teaching assignments are removed from the system.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the record's month is the current system month or later, then the detail screen
  shows "Cmd 24 = Void" and pressing it deletes the record immediately.
- Given the record's month is in the past, then the Void key is not available.
- There is no confirmation prompt; the delete is immediate.

**Business Rules Covered:** BR-018

---

### US-005 | Create a New Community Teacher Deployment Hours Record

**As a** school administration user,
**I want to** create a deployment record for a community teacher with full validation,
**so that** the teacher's monthly teaching assignment is recorded correctly and clashes
cannot occur.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 on the list screen, then the add screen opens with the current system
  year pre-filled in the (display-only) month field.
- Given I enter a teacher number that is zero or does not exist, then I get "Teacher Number
  cannot be zero." or "Teacher Number not exist, please check."
- Given the teacher has no availability record covering the month, then the system shows
  "Teacher is not start teaching yet,not allow to crt rec."
- Given the teacher has a contract covering the month, then the system shows "Teacher is
  fixed pay teacher, not allow to create rec."
- Given the school does not exist in the school directory, then "School does not exist." is
  shown; if the school exists but I am not authorised for it, "You are not authorised to
  access this school." is shown.
- Given the day code is blank or invalid, then "Please enter valid day code." is shown.
  Typing the prompt character in the day field fetches a default day code from the
  reference table.
- Given the start or end time is blank, not in HH:MM format, or the end is not after the
  start, then the corresponding error (ERR,7 / ERR,8 / ERR,9 / ERR,17) is shown.
- Given the computed total hours is not positive, then "Total Hours must be > 0." is shown.
- Given the start time is outside the school's opening hours, then "Start time not within
  operation hour." is shown; the end time must also fall within an opening hour slot and
  both times must resolve to the same Peak/Non-Peak/Sat/Sun type, otherwise
  "End time not within operation hour." / "Str Time & End Time must be same Hr
  type-Pk/NPk/Sat/Sun." is shown.
- Given an identical record already exists, then "Teacher deployment hours record already
  exist." is shown.
- Given a new time band overlaps an existing band for the same teacher/month/day, then
  "Teacher deployment hours clashes with others." is shown.
- Given all checks pass and I press Cmd07, then the record is written with the creation and
  update audit trail set to the current date/time and my school user number, and the time
  fields are cleared so another record can be entered.
- Given I press Cmd01 on the add screen, then nothing is written and I return to the list.

**Business Rules Covered:** BR-008, BR-009, BR-010, BR-011, BR-012, BR-013, BR-014, BR-015,
BR-016, BR-017

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No confirmation on void | Void deletes immediately with no prompt and no undo. | US-004 |
| Past months cannot be voided | Void is only offered for current-or-future months; corrections to past records are not possible from this screen. | US-004 |
| Authority filtering is silent | Records for schools the user cannot access simply disappear from the list. | US-006 |
| Utility availability unconfirmed | The date validator, year-range check, date retrieval, and time arithmetic utilities were not found in local staging; their exact behaviour beyond the call sites could not be verified. | US-002, US-005 |
| Peak-type window quirk | Peak-type derivation compares opening periods against the current year's first/last day window rather than the searched month. | US-005 |
| New records limited to current month | The month on the add screen is fixed to the current system year-month; no back-dated or forward planning entries are possible. | US-005 |

---

## Considerations for Modernisation

1. **Add a void confirmation dialog** and consider soft-delete for audit history.
2. **Show hidden-record counts** when school authority filters rows out of the list.
3. **Allow configurable months** for record creation if forward deployment planning is needed.
4. **Make the access level configurable** instead of the hard-coded level 1.
5. **Consolidate the peak-type derivation** into one reusable check with distinct messages
   for start-time and end-time failures.
6. **Replace shared date/time utilities** with native RPG built-in functions.

---

*Document standard: Business View v2 | Source session: December 2026*
*Traced to local source: 01_SOURCE_FILE\STC883_Comm_Teacher_Deployment_Hours_Maintenance\*