# Active Student Extract And Download
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the Active Student Extract And Download module
(SST888). Each story states the user role, the capability requested, the business value, the
priority, and testable acceptance criteria traced to the business rules in
`SST888-Business-Rules-Wiki.md`.

**Primary user:** A school administration user with a valid IBM i profile who can reach the
menu option for this module. The staged source performs no program-level authentication and
no school-scoping check (BR-001), so the only access gate is the menu and IBM i object
authority.

---

## Table of Contents

1. [US-001 Open the Module and Scope It to My Schools](#us-001)
2. [US-002 Filter by Course Unit and Choose the Report Month](#us-002)
3. [US-003 Schedule the Extract for Later](#us-003)
4. [US-004 Have the Detail and/or Summary CSV E-Mailed to Me](#us-004)
5. [US-005 Be Notified When the Job Finishes](#us-005)

---

<a name="us-001"></a>
## US-001: Open the Module and Scope It to My Schools

**As a** school administration user,
**I want to** open the Active Student Extract And Download module from the menu and scope the
extract to the school(s) I am interested in -- either a single school number or several via
the multi-school picker,
**so that** the extract covers only the schools I need.

**Priority:** P0 -- Must Have | **Confidence:** High

### Acceptance Criteria

- Given I have a user profile that can reach the Active Student Extract And Download menu
  option, when I select the option, then the selection screen (SCRN1) opens immediately --
  no authentication screen, no access-level prompt (the staged source performs no SGM580 or
  GETUSR check).
- Given I have no authority to run the module, when I select the menu option, then access is
  denied by the menu or by IBM i object authority (the module source performs no check of its
  own).
- Given the screen is open, when I look at it, then the Report Month is already filled in
  with the current system month and I see the school, course unit, two report checkboxes, and
  optional run-at date/time fields.
- Given I type a single school number that exists in the store master and return the screen,
  then the store name is displayed next to the School field.
- Given I type a single school number that does not exist in the store master and return the
  screen, then the system shows "School code does not exist." and highlights the School field.
- Given I press Cmd02 (Multi School), then the multi-school picker opens; if I select one or
  more stores, the School field is write-protected and shows "Multi-selected".
- Given I did NOT use the multi-school picker and leave the School field blank, then the
  extract is unfiltered by school at this level (the field text reads "(Blank = all
  authorised schools)").
- Given the sales-team school check, when I inspect the staged source, then it is commented
  out (BR-001): any user who can reach the menu and run the program can extract for ANY
  school -- there is no per-store restriction in force.

**Business Rules Covered:** BR-001 (no program-level auth; sales-team check disabled),
BR-002 (single school must exist), BR-003 (multi-school picker)

### User Interface

**Screen:** SCRN1 (SST888FM; green-screen identifier 'SST888' at row 1 col 3; title
'Active Student Extract And Download' at row 2). The School field is at row 4 col 18 (3
digits); the store name displays at col 23. Cmd02 (Multi School) is the picker key; when
multi-selected the field is write-protected. Cmd01 returns to the menu without submitting
anything (the controller removes the per-run selection members).

---

<a name="us-002"></a>
## US-002: Filter by Course Unit and Choose the Report Month

**As a** school administration user,
**I want to** optionally narrow the extract to a course unit (single or several) and to choose
which month's data to extract, with the system rejecting impossible combinations,
**so that** the extract covers exactly the population and period I need.

**Priority:** P0 -- Must Have | **Confidence:** High

### Acceptance Criteria

- Given I type a single course unit number that exists and whose course exists, when I return
  the screen, then the unit description is displayed next to the Course Unit field.
- Given I type a course unit number that does not exist, when I return the screen, then the
  system shows "Course unit does not exist." and highlights the Course Unit field.
- Given I type a course unit that exists but whose course is not in the course master, when I
  return the screen, then the system shows "Course code does not exist for course unit
  selected." and highlights the Course Unit field.
- Given I press Cmd04 (Multi Course Unit), then the multi-course-unit picker opens; if I
  select one or more units, the Course Unit field is write-protected and shows
  "Multi-selected".
- Given I leave the Report Month blank, when I return the screen, then the system shows
  "Report month must not be blank !" and highlights the month field.
- Given I type a value that is not a real month (for example 202613), when I return the
  screen, then the system shows "Report month must be in YYYYMM format." and highlights the
  month field.
- Given I type a month outside the allowed year range, when I return the screen, then the
  system shows the range error message and highlights the month field.
- Given I leave both report checkboxes unmarked, when I return the screen, then the system
  shows "At least one report must be selected." and highlights both report fields.
- Given I type something other than X (or blank) in a report box, when I return the screen,
  then the system shows "Please use 'X' only" and highlights that report field.
- Given I mark X in at least one report box (1. Details By Course, Course Unit, School and/or
  2. Summary By Course Unit, School) and everything else is valid, then no report-selection
  error is shown.

**Business Rules Covered:** BR-004 (single course unit must exist and have a course), BR-005
(multi course-unit picker), BR-006 (month mandatory, pre-filled), BR-007 (valid year-month),
BR-008 (year range), BR-009 (at least one report, X only)

### User Interface

**Screen:** SCRN1. The Course Unit field is at row 6 col 18 (8 characters); the unit
description displays at col 28. The Report Month field is at row 8 col 18 (6 digits, YYYYMM)
and opens pre-filled with the current system month. The two report checkboxes are at row 11
(Details) and row 12 (Summary), col 22, each one character; the labels are to their right.
The offending field is highlighted when a validation fails.

---

<a name="us-003"></a>
## US-003: Schedule the Extract for Later

**As a** school administration user,
**I want to** optionally specify a run-at date and time for the extract job, with the system
checking the values are real and not in the past,
**so that** I can prepare the request now and have the extract run automatically later.

**Priority:** P1 -- Should Have | **Confidence:** High

### Acceptance Criteria

- Given I leave both Run at Date and Run at Time blank, then the job is submitted to run
  immediately.
- Given I enter a Run at Date but leave the Run at Time zero, when I return the screen, then
  the system shows "Run at Time can only be 0 if the Run at Date is blank."
- Given I enter a Run at Time but leave the Run at Date blank, when I return the screen, then
  the system shows "Invalid Run at Date entered."
- Given I enter an impossible date (for example 31/02), when I return the screen, then the
  system shows "Invalid Run at Date entered." and highlights the date field.
- Given I enter a date before today, when I return the screen, then the system shows
  "Run at Date cannot be before Current Date." and highlights the date field.
- Given I enter a date outside the allowed year range, when I return the screen, then the
  system shows the range error message and highlights the date field.
- Given I enter a time with minutes or seconds above 59, when I return the screen, then the
  system shows "Invalid Run at Time entered." (Note: as staged, the minutes/seconds checks are
  anomalous and would reject most run-at times -- see BR-014 source note.)
- Given I choose today as the run-at date but a time that has already passed, when I return
  the screen, then the system shows "Invalid Run at Time entered." and highlights the time
  field.
- Given I enter a valid future date and time, then the background job is scheduled to start at
  that date and time.

**Business Rules Covered:** BR-010 (date/time pairing), BR-011 (valid date), BR-012 (year
range), BR-013 (not before today), BR-014 (valid, not-yet-past time), BR-022 (scheduled or
immediate submission)

### User Interface

**Screen:** SCRN1. Run at Date is at row 16 col 23 (DD/MM/YYYY); Run at Time is at row 18
col 23 (HH:MM:SS). Both are optional. The offending field is highlighted when its validation
fails.

---

<a name="us-004"></a>
## US-004: Have the Detail and/or Summary CSV E-Mailed to Me

**As a** school administration user,
**I want to** select the detail report and/or the summary report and have each CSV assembled
for my chosen scope and month and e-mailed once the job finishes,
**so that** I receive the data without manual file handling.

**Priority:** P0 -- Must Have | **Confidence:** Medium (extractor and email helpers not staged)

### Acceptance Criteria

- Given I mark the Details report, then the job builds a per-student detail CSV with 26
  columns: Student#, Sch, Base, Course, CrseUnit, Level, Type, Crse Fee, Str Date, Entry
  Sts, End Date, Exit Sts, BirthDate, Age, Postal, Day, StrTime, EndTime, Tchr#, Teacher
  Name, Tchr JDate, Class#, No. Of Hrs, Tuition Fee, Unit Description, and Sch#.
- Given I mark the Summary report, then the job also builds a summary CSV (layout defined by
  the unstaged writer SST115 -- Unable to determine from source code).
- Given a report is selected, then one background job (SST889JQ) is submitted that produces
  the selected report(s); the detail report is written by SST889 and the summary report by a
  nested call to SST889J2.
- Given the detail report runs, then one CSV row is produced per record in the per-run student
  work file (there is no zero-skip test; every extracted student produces a row).
- Given the extracted student's school exists in the store master, then the "Sch" column shows
  the store short name; given the base exists in the base master, then the "Base" column shows
  the base name; given the exit status exists in the movement table, then the "Exit Sts"
  column shows the status text.
- Given I receive the detail CSV today, then several columns are predictably blank or zero
  (Level, Type, Crse Fee, Tuition Fee, Entry Sts, Day, StrTime, EndTime, Tchr#, Teacher
  Name, Tchr JDate, Unit Description) because the lookups that fill them are commented out
  (BR-025); the live-valued columns are Student#, Sch, Base, Course, CrseUnit, Str Date, End
  Date, Exit Sts, BirthDate, Age, Postal, Class#, Sch#, and No. Of Hrs (computed from the
  class start/end times, truncated to whole hours).
- Given a report produces no records, then no e-mail is sent for that report and processing
  moves on (or ends) -- the no-data guard (CPF2817) skips delivery for that report.
- Given records are produced, then the CSV is e-mailed as an attachment to a recipient resolved
  from menu configuration (options 200/214). The exact e-mail mechanics are Unable to
  determine from source code (SMLFTPC1 is not staged).
- Given I select both reports, then I receive two separate e-mails (one per report).

**Business Rules Covered:** BR-015 (selections written to per-run work files), BR-016 (single
background job, both reports), BR-017 (detail built from per-run student work file), BR-018
(summary uses a second writer), BR-019 (no e-mail when no data), BR-020 (CSV e-mailed via
configured target), BR-024 (unused keyed query files), BR-025 (dead detail CSV columns),
BR-026 (legacy *CGIRX output)

### User Interface

No screen is shown while the job runs. The user returns to the menu after pressing Cmd07. The
CSV(s) arrive as e-mail attachment(s).

---

<a name="us-005"></a>
## US-005: Be Notified When the Job Finishes

**As a** school administration user,
**I want to** receive a job queue message when the background extract job completes,
**so that** I know the extract has finished and whether e-mail(s) were expected.

**Priority:** P0 -- Must Have | **Confidence:** High

### Acceptance Criteria

- Given I press Cmd07 with a valid selection, then ONE background job (named SST889JQ) is
  submitted.
- Given the job is submitted, then a job queue notification message identifying the job as
  "SST889JQ" is sent for me when the job completes.
- Given the target job queue name is maintained in the menu system (option value 9322), then
  the job is placed on that queue without any change to this module. Note this option value
  (9322) differs from the enrolment-download modules, which use 8228.
- Given a run-at date was entered, then the job does not start until that date and time; given
  no run-at date, then the job starts immediately.

**Business Rules Covered:** BR-021 (job queue from menu option 9322), BR-022 (scheduled or
immediate submission), BR-023 (completion notification)

### User Interface

No screen is shown while the job runs. The user returns to the menu after pressing Cmd07. The
completion message arrives on the user's job queue.

---

*End of SST888 User Stories (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST888_Active_Student_Extract_Download\SST888FM.DSPF*
*Business rules referenced from SST888-Business-Rules-Wiki.md*
*Document standard: Business View v2 | December 2026*
