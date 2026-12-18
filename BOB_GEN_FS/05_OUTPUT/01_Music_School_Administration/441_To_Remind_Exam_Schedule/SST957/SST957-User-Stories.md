# To Remind Exam Schedule
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the To Remind Exam
Schedule module (SST957CL/SST957) from the perspective of the people who use it. Stories
are written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | To Remind Exam Schedule |
| Primary Program | SST957 |
| Controller | SST957CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users, school administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST957CL.CLP, SST957.RPG, SST957FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Finding Exam Schedules | US-002, US-003 | Filtering, searching, and browsing the schedule listing |
| Epic 3: Reviewing and Selecting | US-004, US-005 | Viewing detail and selecting a batch for the SMS reminder |
| Epic 4: Sending the Reminder | US-006 | Controller batch submission of the SMS chain |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu.
Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SST957CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to the Exam Schedule Reminder

**As a** School administration user,
**I want to** be sure that only authorised staff can open the exam schedule reminder,
**so that** exam schedules and candidate information are only visible to authorised staff.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (program type 'SCH'), then only users with
  a School User account and access level 1 or higher are allowed in.
- Given an authorised user passes the access check, then the internal user number is
  resolved from the user profile and the schedule screen opens.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.
- Given a user is authorised overall but not for a particular school, then schedule rows
  for that school never appear in the listing (they are skipped silently), and entering
  that school as the Exam Centre filter raises the "not authorised" error.

**Business Rules Covered:** BR-001, BR-002, BR-003, BR-009, BR-010

#### User Interface

No screen is presented during the access check. The check runs silently before any screen
is displayed. (Green-screen title: 'Send SMS To Remind Exam Schedule', DDS record formats
SCRN1/SCRN2/SCRN3.)

---

## Epic 2: Finding Exam Schedules

---

### US-002 | List Upcoming Exam Schedules for a Period

**As a** Exam administration user,
**I want to** list the exam schedule entries for an exam period, optionally narrowed by
exam code and exam centre,
**so that** I can see which exam batches are coming up and which ones need an SMS
reminder.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module, then the Exam Period field defaults to the current year-month,
  and the listing shows scheduled rows (status 'S') whose exam date falls between the 1st
  and the 31st of that month, for schools I am authorised for.
- Given each listed row, then the screen shows the selection flag, exam date
  (day/month/year), exam code, exam name, exam centre short name, batch number, start
  time, end time, and the number of candidates in that batch.
- Given I enter a different Exam Period and press Enter, then the period is validated
  (not blank; valid calendar period; allowed year range) and the listing is reloaded from
  the new period's 1st.
- Given the period is blank, then "Exam Period must not be blank." is shown and the field
  is highlighted.
- Given I enter an Exam Code that does not exist in the exam master, then "Exam Code does
  not exist, please check." is shown and the field is highlighted.
- Given I enter an Exam Centre that does not exist, then "Exam centre not valid, please
  check." is shown; given it exists but I am not authorised for it, then "You are not
  authorised to access this exam centre records." is shown.
- Given I change any field and press Enter, then the listing is reloaded with the new
  criteria (change detection).

**Business Rules Covered:** BR-004, BR-005, BR-006, BR-007, BR-008, BR-009, BR-010,
BR-011, BR-019

#### User Interface

**Screen:** Send SMS To Remind Exam Schedule (SCRN1 control record plus SCRN2 subfile,
11 rows per page). Search fields: Exam Period (YYYYMM, row 4), Exam Code (row 5), Exam
Centre (row 6). Subfile columns (row 9/10): X (Sel), Date, Exam Code, Description,
Centre, Batch#, Start time, End time, No.Of candidates. Error line at row 21 (red).

---

### US-003 | Search the Exam Code

**As a** Exam administration user,
**I want to** look up the exam code from a search screen instead of remembering it,
**so that** I can narrow the schedule listing to one exam.

**Priority:** P1 -- Should Have | **Confidence:** Medium (search program SXM505 not
available in staging)

#### Acceptance Criteria

- Given I press Cmd02 (Search Exam), then the exam code search program (SXM505) opens.
- Given I pick an exam code, then the Exam Code field is filled, the exam name is resolved
  from the exam master, and the listing reloads from the new criteria.
- Given I cancel the search without picking anything, then nothing changes and the screen
  redisplays.
- Given the search program's layout and search criteria: Unable to determine from source
  code (SXM505 not staged).

**Business Rules Covered:** BR-012, BR-019

#### User Interface

The 'Cmd 02 = Search Exam' label is shown at row 24, column 2. The search opens its own
screen (SXM505).

---

## Epic 3: Reviewing and Selecting

---

### US-004 | View Schedule Detail for a Row

**As a** Exam administration user,
**I want to** view the detail of a scheduled exam batch directly from the list,
**so that** I can check its content before deciding to send the SMS reminder.

**Priority:** P1 -- Should Have | **Confidence:** Medium (detail program SXM542 not
available in staging)

#### Acceptance Criteria

- Given I key 'I' in the Sel column of a listed row and press Enter, then the exam
  schedule detail viewer (SXM542) opens for that row's batch number, with the course base
  number resolved from the exam master and a "cannot select" option flag.
- Given the viewer returns, then the Sel flag on that row is cleared automatically.
- Given I key any value other than 'X', 'I', or blank in the Sel column, then the value is
  cleared on the row and "Please key in X=SELECT and I=VIEW Detail only." is shown.
- Given the behaviour inside the detail viewer: Unable to determine from source code
  (SXM542 not staged). Note: three parameters passed to the viewer (report time, from
  date, to date) are never assigned by this module.

**Business Rules Covered:** BR-013, BR-014

#### User Interface

The Sel column is the first subfile column ('X' header at row 7/8). The on-screen help
'''I'' - View Details' is shown at row 23, column 31.

---

### US-005 | Select a Schedule Batch for the SMS Reminder

**As a** Exam administration user,
**I want to** mark the exam schedule batch I want to remind by SMS,
**so that** the system sends the reminder for that batch.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key 'X' in the Sel column of the row for the batch I want, then the row stays
  marked.
- Given I press Cmd07 (Accept) with at least one 'X'-marked row, then the batch number of
  the FIRST 'X'-marked row (top-most) is returned and the module ends with status 'OK'.
- Given I press Cmd07 (Accept) with no 'X'-marked row, then the module returns to the
  screen without sending anything.
- Given I mark several rows 'X', then only the top-most marked row is used; the others are
  ignored (one batch per run).
- Given I press Cmd01 (Return) at any time, then the module ends without selecting
  anything and nothing is sent.

**Business Rules Covered:** BR-013, BR-015, BR-016, BR-018

#### User Interface

The 'Cmd 07 = Accept' label is shown at row 23, column 64; '''X'' - Sel rec to send SMS'
help text at row 24, column 31.

---

## Epic 4: Sending the Reminder

---

### US-006 | Batch SMS Reminder Submission and Cleanup

**As a** Exam administration user,
**I want to** the selected batch to be handed to the SMS sending chain automatically
after I accept,
**so that** the reminder is dispatched in the background without further steps.

**Priority:** P0 -- Must Have | **Confidence:** Low (sending programs SST958 and SST895
not staged)

#### Acceptance Criteria

- Given the module ends with status 'OK' (a batch was selected), then the controller
  obtains a new member name, creates members in the three work files (WRKLBL, WRKLBLL1,
  WRKFIL), overrides those files to the new member, and calls the SMS sending program
  SST958 with the selected batch number.
- Given SST958 returns 'OK', then the controller calls SST895 with the message-source
  variables.
- Given the module ended without status 'OK', then the controller ends immediately and no
  work files or SMS chain are touched.
- Given the chain finishes (or SST958 fails), then all file overrides are removed and the
  three work-file members are zeroed.
- Given the content of the SMS and the internal behaviour of SST958 / SST895 / MBRGET /
  ADDMBR / ZAPMBR: Unable to determine from source code (none of these programs is
  staged).

**Business Rules Covered:** BR-017, BR-018

#### User Interface

None -- the submission happens after the screen closes; the user returns to the menu.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| SMS sending chain not staged | SST958, SST895, MBRGET, ADDMBR, ZAPMBR and the work files are not in staging. What the SMS contains cannot be documented. | US-006 |
| Search and detail programs not staged | SXM505 (exam code search) and SXM542 (schedule detail) are actively called but their source is unavailable. | US-003, US-004 |
| One batch per run | Only the top-most 'X'-marked row is sent; multi-select is silently ignored. | US-005 |
| Exam data files not staged | SXMSDHL3, SXMSDD, SGMEXM, SGMEXML1 layouts are not staged; only the fields this module touches are known. | US-002 |
| Unassigned detail-viewer parameters | Three parameters passed to SXM542 are never assigned, so the viewer receives indeterminate values. | US-004 |
| Duplicate END label in the controller | The staged controller contains two END labels; the cleanup path should be verified against the live system. | US-006 |
| Minimum access level hardcoded | The level-1 gate is fixed in the controller source. | US-001 |

---

## Considerations for Modernisation

1. **Support true multi-select** so several batches can be queued for one SMS run.
2. **Assign or remove the detail-viewer parameters** (report time, from date, to date).
3. **Recover or rebuild the SMS chain** (SST958, SST895, MBRGET, ADDMBR, ZAPMBR) before
   any migration.
4. **Make the access level and the 1st-to-31st period window configurable.**
5. **Replace shared date utilities** (DATE10, DAT507, SGM525, DAT506) with native date
   handling.
6. **Clean up the controller** (duplicate END label, unused variables) and give change
   detection its own indicator.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SST957_To_Remind_Exam_Schedule\SST957FM.DSPF*