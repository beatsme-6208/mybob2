# Student Class Act Cnt & GIRO Sts

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Student
Class Act Cnt & GIRO Sts module (SST969CL/SST969) from the perspective of the
people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Student Class Act Cnt & GIRO Sts (S664) |
| Primary Program | SST969 |
| Controller | SST969CL |
| Batch report generator | SST970JQ (submitted as job SST970JQ) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Student Class Activity / GIRO and Direct Debit Status |
| Primary Users | School administration users (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST969CL.CLP, SST969.RPG, SST969FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (entry access check, fresh scratch selection list) |
| Epic 2: Choosing the School Scope | US-002, US-003 | One school, several schools (multi-select), or all authorized schools |
| Epic 3: Choosing the Period | US-004 | Year and month for the listing |
| Epic 4: Scheduling | US-005 | Run now or schedule for a later date and time |
| Epic 5: Executing or Cancelling | US-006, US-007 | Accept, job submission and announcement; cancel with cleanup |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Student Class Act Cnt & GIRO Sts" (S No 664; option number not confirmed from
source). Entry is protected by the standard school-user access check (user
group 'SCH', minimum access level 1, program name 'SST969').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SST969CL |

---

## Epic 1: Access

---

### US-001 | Open the Student Class Act Count & GIRO Status Selection Screen

**As a** school administration user,
**I want to** open the "Student Class Act Count & GIRO Sts- List" screen,
**so that** I can arrange a run of the class active-count and GIRO/direct-debit
status listing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SST969'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then a fresh, private school-selection list
  for this run is created before the screen opens (a new member of the
  school-selection work file, visible only to this run and named to the
  report job later).
- Given the entry check passes, then the screen shows the program reference
  'SST969', the title "Student Class Act Count & GIRO Sts- List", the current
  system date (day/month/year) in the header, an empty School field whose
  name area reads "(Blank = all authorised schools)", an empty Year/Month
  field (format hint "(YYYYMM)"), and empty Run at Date "(DD/MM/YYYY)" and
  Run at Time "(HH:MM:SS)" fields.
- Given I am on the screen, then nothing is printed and no job is submitted
  until I press Cmd 07 (Accept Print) with a fully valid selection.

**Business Rules Covered:** BR-001 (entry access check), BR-002 (fresh
selection list), BR-003 (screen context) -- Business Rules Wiki sections 4
and 9

#### User Interface

**Screen:** Student Class Act Count & GIRO Status -- selection screen (record
SCRN1, 24 rows by 80 columns). (green-screen identifier: 'SST969' at row 1
column 3)

Header row 1 shows a control line at column 18, "Date.:" at column 63 and the
current system date (underline, yellow) at column 70. Row 2 shows the title
"Student Class Act Count & GIRO Sts- List" at column 18 and "Time.:" at
column 63 (the adjacent time field is defined on the screen but never
assigned by the staged program, so it displays blank). Command labels: 'Cmd
01 = Return' at row 22 column 2, 'Cmd 07 = Accept Print' at row 22 column 59
(green) and 'Cmd 02 = Multi School' at row 23 column 2. The highlighted error
line is at row 20 column 11; a second control line sits at row 21.

---

## Epic 2: Choosing the School Scope

---

### US-002 | Choose One School or Leave the Choice Open

**As a** school administration user,
**I want to** enter a single school number, or leave the field blank for every
school I am authorized for,
**so that** the listing covers exactly the schools I am responsible for.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave School blank, then the name area keeps reading "(Blank = all
  authorised schools)", on accept nothing is added to the school-selection
  list, and the report job is told the scope is "all authorized schools"
  (flag 'N'); whether the unstaged report program truly limits rows to my
  authorized schools is: Unable to determine from source code.
- Given I enter a school number that does not exist in the school (store)
  table, then "School selected does not exist." is shown, the School field is
  highlighted and the cursor is placed on it; Accept is blocked until
  corrected.
- Given I enter an existing school that I am not authorized for, then "You
  are not authorised to access this school." is shown and the School field is
  highlighted (the check runs against the school access authority data).
- Given I enter an existing school I am authorized for, then the school's name
  is displayed next to the number, and on accept that school is recorded in
  the run's school-selection list and the scope flag becomes 'Y'.

**Business Rules Covered:** BR-004, BR-005, BR-006, BR-007, BR-018 (Business
Rules Wiki, section 4)

#### User Interface

**Screen:** Student Class Act Count & GIRO Status -- selection screen
(green-screen identifier: 'SST969'). "School.............:" at row 6 column
10; the 3-digit school number field at row 6 column 31 (zero-suppressed,
underlined for entry); the 40-character school name area at row 6 column 36
(pink). On error the school field reverses and the cursor is placed on it; in
multi-select mode (see US-003) the field is hidden and protected.

---

### US-003 | Multi-Select Several Schools

**As a** school administration user,
**I want to** mark several schools at once on a selection screen,
**so that** one listing run can cover a group of schools instead of one.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 02 (Multi School), then the standard school
  multi-selection screen opens, listing the schools I am authorized for.
- Given I mark schools there and accept, then the marked schools are written
  into this run's school-selection list, my screen returns with the School
  field hidden and protected, the name area reading "Multi-selected", and the
  scope flag set to 'Y'.
- Given I accept the multi-selection without marking any school, or return
  from it, then the selection list is cleared, the School field is restored
  for normal entry, the name area again reads "(Blank = all authorised
  schools)" and the scope flag is 'N'.
- Given I am in multi-select mode, then the single-school existence and
  authority checks are skipped (the multi-selection utility performs its own
  authority checks, including an active-school check).
- Given any screen re-display, then the multi-select mode stays in effect
  until I press Cmd 02 again and leave without a selection or press Cmd 01.

**Business Rules Covered:** BR-007, BR-008 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the shared multi-school selection screen of the multi-selection
utility (SST632/SST632FM, staged in _SUBPROGRAMS), invoked from Cmd 02 of the
selection screen (label 'Cmd 02 = Multi School' at row 23 column 2).

---

## Epic 3: Choosing the Period

---

### US-004 | Choose the Year and Month for the Listing

**As a** school administration user,
**I want to** choose the year and month the listing reports on,
**so that** the class active-count and GIRO status run covers exactly the
period I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave Year/Month blank and press Cmd 07, then "Year/Month must not
  be blank." is shown, the field is highlighted and the cursor placed on it.
- Given I enter a value that cannot form a real calendar month (for example a
  month number above 12), then "Year/Month must be in YYYYMM format." is
  shown and the field is highlighted.
- Given the year is outside the allowed range, then the message supplied by
  the shared year-range program is shown and the field is highlighted.
- Given I enter a valid year/month, then it is accepted and, on Accept, is
  passed to the report job as the reporting period.

**Business Rules Covered:** BR-009, BR-010, BR-011 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Student Class Act Count & GIRO Status -- selection screen
(green-screen identifier: 'SST969'). "Year/Month.........:" at row 8 column
10; the 6-digit field at row 8 column 31 (displayed with a slash mask
"    /  ") and the format hint "(YYYYMM)" at row 8 column 40. On error the
field reverses and the cursor is placed on it.

---

## Epic 4: Scheduling

---

### US-005 | Run Immediately or Schedule the Run

**As a** school administration user,
**I want to** either run the listing now or schedule it for a later date and
time,
**so that** the report is produced at a time that suits the month-end or
collection process.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time blank (the way the screen
  opens -- neither field is pre-filled), then no schedule validation runs
  and, on Accept, the job is submitted immediately.
- Given I enter a Run at Time but leave the Run at Date blank, then "Invalid
  Run at Date entered." is shown and the date field is highlighted.
- Given I enter a Run at Date that is not a real calendar date, then
  "Invalid Run at Date entered." is shown and the date field is highlighted;
  given the date is outside the allowed year range, then the message
  supplied by the shared year-range program is shown and the date field is
  highlighted.
- Given I enter a Run at Date earlier than today, then "Run at Date cannot be
  before Current Date." is shown and the date field is highlighted; today and
  later dates are accepted.
- Given I enter a Run at Date but leave the Run at Time at 0, then "Run at
  Time can only be 0 if the Run at Date is blank." is shown and the time
  field is highlighted.
- Given I enter a Run at Time after 23:59:59, or a minute or second component
  greater than 59, then "Invalid Run at Time entered." is shown and the time
  field is highlighted.
- Given the Run at Date is today and the Run at Time is not after the current
  system time, then "Invalid Run at Time entered." is shown and the time
  field is highlighted.
- Given a valid date and time were entered, then the job is submitted with
  those schedule attributes; in every other accepted case it is released to
  the job queue immediately.

**Business Rules Covered:** BR-012 to BR-017, BR-020 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Student Class Act Count & GIRO Status -- selection screen
(green-screen identifier: 'SST969'). "Run at Date.........:" at row 14 column
10 with the 8-digit field at row 14 column 32 (mask "  /  /    ") and the
format hint "(DD/MM/YYYY)" at column 44; "Run at Time.........:" at row 16
column 10 with the 6-digit field at row 16 column 32 (mask "  :  :  ") and
the format hint "(HH:MM:SS)" at column 44. On error the field reverses, is
underlined and the cursor is placed on it.

---

## Epic 5: Executing or Cancelling

---

### US-006 | Accept the Selection and Have the Job Submitted and Announced

**As a** school administration user,
**I want to** accept my selection and have the report job queued for me
automatically,
**so that** the listing is produced without further steps and I see that the
job has been queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the report program
SST970JQ is not staged; report contents and layout cannot be documented)

#### Acceptance Criteria

- Given every validation has passed and I press Cmd 07 (Accept Print), then
  the screen closes; if I had entered a single school, it is recorded in this
  run's school-selection list (once only) and the multi-selection flag is
  set to 'Y'; if School was blank, nothing is written and the flag remains
  'N'; if I had multi-selected, the marked schools are already in the list.
- Given the module accepted my selection, then the controller looks up the
  configured print job queue name from system option 8228 (shared option
  lookup) and submits the batch listing program SST970JQ as batch job
  SST970JQ on that queue, passing the multi-selection flag, the year/month
  (as text) and the run's selection-list member name.
- Given I gave a valid Run at Date and Run at Time, then the job is scheduled
  to start at that date and time; otherwise it is released to the job queue
  for immediate processing (verified against the controller source: the
  scheduled branch requires both values).
- Given the job is submitted, then a confirmation message about the submitted
  job is displayed (shared job-queue message program, message source
  'SST970JQ').
- Given the job runs, then it produces the class active-count and
  GIRO/direct-debit status listing for the requested year/month and school
  scope; the report contents, layout and source files: Unable to determine
  from source code (SST970JQ not staged).
- Given the run was accepted, then this run's selection-list member is not
  deleted by the controller (the batch job needs it; any later cleanup is
  inside the unstaged batch job).

**Business Rules Covered:** BR-018, BR-019, BR-020, BR-021 (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** Student Class Act Count & GIRO Status -- selection screen.
Command label 'Cmd 07 = Accept Print' at row 22 column 59 (green). The
submission itself happens after the screen closes; the user returns to the
menu and sees the job-queued announcement.

---

### US-007 | Cancel the Run Without Leaving Scratch Data

**As a** school administration user,
**I want to** press Return at any time and walk away,
**so that** an abandoned request leaves no scratch data and submits no job.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return) at any time, then the screen closes, the
  controller deletes this run's member of the school-selection work file and
  ends; no job is submitted.
- Given I had already multi-selected schools and then press Cmd 01, then the
  member holding those marked schools is deleted with the same cleanup
  (deleting the member discards the marked schools).
- Given the cancel path is taken, then the file override installed for the
  run is removed before the member deletion.

**Business Rules Covered:** BR-002, BR-022 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Student Class Act Count & GIRO Status -- selection screen.
Command label 'Cmd 01 = Return' at row 22 column 2. No confirmation prompt
exists in the staged source.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Report program not staged | SST970JQ is not in staging; report contents, layout, underlying class/GIRO data files, and whether the listing is restricted to the user's authorized schools cannot be documented. | US-006 |
| Blank-scope authorization unverifiable | "Blank = all authorised schools" carries no filter in the staged screen source; enforcement must live in the unstaged batch job. | US-002, US-006 |
| Accepted runs leave their member behind | Cleanup on cancel is complete (Cmd 01 deletes the member), but after an accepted run the member survives for the batch job; post-run cleanup is inside the unstaged SST970JQ: Unable to determine from source code. | US-006, US-007 |
| Staged date utilities are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their standard system-date fetch/conversion behaviour is inferred, not verifiable. | US-001, US-004, US-005 |
| User number defaults to 0 | A signed-in profile without a menu-profile row yields internal user number 0 for the authority check; the resulting behaviour is Unable to determine from source code. | US-001, US-002 |
| Unused header time field | The header "Time.:" field is displayed but never assigned by the staged program, so the header clock shows blank. As-coded behaviour. | US-001 |
| Option 8228 undocumented | The job queue for the listing job comes from system option 8228; the option's description is not staged. | US-006 |

---

## Considerations for Modernisation

1. **Recover or rebuild SST970JQ** (the batch report generator) so the
   end-to-end report behaviour, including GIRO/direct-debit status logic and
   school scoping, is known.
2. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505,
   DAT506, DAT507, SGM525, IDATE) with native IBM i date/time handling.
3. **Retire the member-per-run scratch list** (MBRGET/ADDMBR/ZAPMBR member
   roll) in favour of a session table or job parameter; this also removes the
   leftover-member issue after accepted runs.
4. **Clarify the blank-scope authorization model** and make the
   "all authorized schools" restriction explicit and testable.
5. **Keep the paired schedule rules** (both date and time or neither, not in
   the past, same-day time in the future) -- they are consistent and map
   directly onto a modern scheduler form.
6. **Clean up dead artefacts**: the unused store key list in the school check,
   the unassigned header Time field, and the unused print portion of the
   display file.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SST969CL_Student_Class_Act_Cnt_GIRO_Sts\SST969FM.DSPF*
