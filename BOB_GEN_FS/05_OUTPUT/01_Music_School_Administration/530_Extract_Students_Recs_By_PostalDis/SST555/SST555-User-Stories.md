# Extract Students Recs By Postal Dis
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user-facing behaviour of the Extract Students Recs By Postal Dis
module (SST555) as user stories with acceptance criteria, in plain business language. Each
story references the business rules it covers (BR-xxx, from the companion Business Rules
Wiki).

All behaviour is traced to the staged source in
`01_SOURCE_FILE\SST555_Extract_Students_By_PostalDist\` (the primary, uppercase-extension
copy). Areas the source does not support are marked "Unable to determine from source code."

---

## Table of Contents

- [US-001: Open the Module and Pass the Access Checks](#us-001-open-the-module-and-pass-the-access-checks)
- [US-002: Choose How the Records Are Grouped](#us-002-choose-how-the-records-are-grouped)
- [US-003: Scope the Extract to Schools](#us-003-scope-the-extract-to-schools)
- [US-004: Choose the Intake Period, Record Status, and Postal Sectors](#us-004-choose-the-intake-period-record-status-and-postal-sectors)
- [US-005: Receive the Extracted Data by E-Mail](#us-005-receive-the-extracted-data-by-e-mail)

---

## US-001: Open the Module and Pass the Access Checks

**As a** authorised school administration user,
**I want to** open the Extract Students Recs By Postal Dis module from the menu and be
checked for access and for a valid e-mail address,
**so that** only users who can be e-mailed the result can run the extract.

**Priority:** P0 -- Must Have | **Confidence:** High

### Acceptance Criteria

- Given I have school access at level 1 or above (school code 'SCH'), when I select the menu
  option, then the selection screen (SCRN1) opens.
- Given I do not have school access at level 1 or above, when I select the menu option, then
  the program ends without showing any screen (BR-001).
- Given I have no e-mail address in the employee master, when I open the screen and try to
  accept, then the system shows "You do not have email address in employee master." and the
  screen is redisplayed (BR-002).
- Given I have an e-mail address, then no e-mail-related error is shown.
- Given I enter a school that I am not authorised for, when I return the screen, then the
  staged source performs NO authorization check for that school (the former check is
  commented out, BR-003) -- the school only has to exist (BR-005).

**Business Rules Covered:** BR-001 (SGM580 authentication), BR-002 (e-mail address gate),
BR-003 (store authorization disabled), BR-005 (school existence)

### User Interface

**Screen:** SCRN1 (SST555FM; identifier 'SST555' at row 2 col 2; title " Student Report
Printing By Postal-Code " at row 2 col 18; date/time top right; footer row 23; error line
row 22; command keys "Cmd 01 = Return" (row 24 col 2) and "Cmd 07 = Accept" (row 24 col 65,
highlighted red)). Authentication and the e-mail check show no screen of their own -- the
e-mail failure is shown on the ERROR line of SCRN1.

---

## US-002: Choose How the Records Are Grouped

**As a** school administration user,
**I want to** choose one grouping for the student records -- by Course Base, by Course
Code, or by Course Unit -- with the system taking me to the matching selection screen,
**so that** the extract is organised the way I need it.

**Priority:** P0 -- Must Have | **Confidence:** High

### Acceptance Criteria

- Given I mark X against "Course Base", when I accept, then the base/school selection screen
  (SST558) opens for me to choose the base scope (BR-011).
- Given I mark X against "Course Code", when I accept, then the course selection screen
  (SST640) opens (BR-011).
- Given I mark X against "Course Unit", when I accept, then the course unit selection screen
  (SST559) opens (BR-011).
- Given I mark anything other than X (or blank) in a dimension box, when I return the
  screen, then the system shows "Please select by 'X' !" and highlights that box.
- Given I mark none of the three dimension boxes, or two or more of them, when I return the
  screen, then the system shows "Please select only One from the THREE listed !" and
  highlights the marked box(es).
- Given I back out of the dimension selection screen without completing it, then the main
  selection screen is simply redisplayed with no error.

**Business Rules Covered:** BR-004 (exactly one dimension, X only), BR-011 (dimension drives
picker and writer)

### User Interface

**Screen:** SCRN1. The three dimension boxes are at row 5 (Course Base), row 6 (Course
Code), and row 7 (Course Unit), col 9 -- one character each, with the labels to their right.
The offending box is highlighted when a validation fails.

---

## US-003: Scope the Extract to Schools

**As a** school administration user,
**I want to** restrict the extract to a single school I type in, or to several schools via
the multi-school picker,
**so that** the extract covers only the schools I need.

**Priority:** P0 -- Must Have | **Confidence:** High

### Acceptance Criteria

- Given I type a school number that exists in the store master and return the screen, then
  the store short name is displayed next to the School field and the school is written to
  the per-run store selection (BR-005).
- Given I type a school number that does not exist and return the screen, then the system
  shows "School specified is not exist, please check !" and highlights the School field.
- Given I leave the School field blank and accept, then the multi-school picker (SST632)
  opens automatically (BR-006).
- Given the multi-school picker opens and I select one or more schools, then processing
  continues to the writers.
- Given the multi-school picker opens and I select no school, then the system shows "No
  School being selected, please check !" and returns me to the main screen with the School
  field highlighted.
- Given the screen field text, when I leave the School field blank, then the extract is
  scoped by the picker selection, never by "all schools" (the field text reads "( Blank to
  SELECT authorised Schools )").

**Business Rules Covered:** BR-005 (single school must exist, written to per-run file),
BR-006 (multi-school picker forced when blank)

### User Interface

**Screen:** SCRN1. The School field is at row 9 col 27 (3 digits), the label "For
School......:" at col 9, the hint "( Blank to SELECT authorised Schools )" at col 32, and
the store short name displays at row 10 col 27. No F-key on this screen opens a school
picker directly -- the picker is invoked by the program when the field is left blank.

---

## US-004: Choose the Intake Period, Record Status, and Postal Sectors

**As a** school administration user,
**I want to** give the student intake period, choose active, inactive, or both student
records, and choose either all postal sectors or a hand-picked set,
**so that** the extract covers exactly the records I need.

**Priority:** P0 -- Must Have | **Confidence:** High

### Acceptance Criteria

- Given I leave the From Yr/Mth blank, when I return the screen, then the system shows
  "Student Intake From Date must not be blank !" and highlights the From field.
- Given I type a value that is not a real month (for example 202613) in From Yr/Mth, when I
  return the screen, then the system shows "Intake From Date is not valid !" and highlights
  the From field.
- Given I type a month outside the allowed year range, when I return the screen, then the
  system shows the range error message and highlights the field.
- Given I leave the To Yr/Mth blank, when I return the screen, then the system shows
  "Student Intake To Date must not be blank !" and highlights the To field.
- Given I type an invalid month or an out-of-range month in To Yr/Mth, when I return the
  screen, then the system shows "Intake To Date is not valid !" (or the range message) and
  highlights the To field.
- Given I type a To Yr/Mth earlier than the From Yr/Mth, when I return the screen, then the
  system shows "Student Intake To Date cannot be earlier that From Date !" and highlights
  both month fields.
- Given the Students Records field defaults to A, then the extract covers active students by
  default -- active meaning the student end date is on or after the first day of the To
  Yr/Mth (BR-009).
- Given I clear the Students Records field (blank), then the extract covers both active and
  inactive students; the screen shows a pink note advising to specify a school in that case
  (advisory only -- not enforced by the code).
- Given I type anything other than blank, A, or I in Students Records, when I return the
  screen, then the system shows "Please input 'A' or 'I' only !" and highlights the field.
- Given I leave both printing selections unmarked, or mark both, when I return the screen,
  then the system shows "Please select either one of the Printing Selection !" and
  highlights both boxes.
- Given I mark "Print All Postal Sector", then every postal sector in the postal table is
  used for the extract.
- Given I mark "To Select Postal Sector", when I accept, then the sector selection screen
  (SST556) opens for me to pick the sectors (BR-012).
- Given I back out of the sector selection screen without completing it, then the main
  selection screen is simply redisplayed with no error.

**Business Rules Covered:** BR-007 (From month), BR-008 (To month, ordering), BR-009
(record status), BR-010 (exactly one printing selection), BR-012 (all vs selected sectors)

### User Interface

**Screen:** SCRN1. From Yr/Mth is at row 12 col 27 and To Yr/Mth at row 12 col 47 (each 6
digits, YYYYMM; "(YYYYMM)" hint at col 54). Students Records is at row 14 col 27 (one
character) with the legend at col 29 ("Blank=Both active and inactive"; "A=Active (Student
End Date >= 1st day of To Yr/Mth)" row 15; "I=Inactive (Student End Date <1st day of To
Yr/Mth)" row 16) and the pink advisory note at row 17. The printing selections are at row 19
(Print All Postal Sector) and row 20 (To Select Postal Sector), col 9, with labels at col 11.
The offending field is highlighted when a validation fails.

---

## US-005: Receive the Extracted Data by E-Mail

**As a** school administration user,
**I want to** have the background extract job start immediately after I accept and e-mail
me the result CSV,
**so that** I receive the data without manual file handling.

**Priority:** P0 -- Must Have | **Confidence:** Medium (writers, final step, and email
helpers not staged)

### Acceptance Criteria

- Given I press Cmd07 with a valid selection, then the dimension selection, (if needed) the
  multi-school picker, (if needed) the sector selection, and the record writer run in
  sequence, and ONE background job (named SST555JQ) is submitted immediately -- this module
  has no scheduled-run option (BR-013).
- Given the job is submitted, then a job queue notification message identifying the job as
  "SST555JQ" is sent for me when the job completes (BR-015).
- Given the target job queue name is maintained in the menu system (option value 8228), then
  the job is placed on that queue without any change to this module (BR-014).
- Given the job runs, then the final extract step (SST562, not staged) is called with my To
  Yr/Mth, and the e-mail message file and CSV stream file are built from the per-run work
  members (BR-017, BR-019).
- Given the extract produced no records, then no e-mail is sent and the job cleans up and
  ends (BR-018).
- Given records were produced, then the CSV is e-mailed as an attachment to a recipient
  resolved from menu configuration (options 200/214); the exact e-mail mechanics are Unable
  to determine from source code (SMLFTPC1 not staged).
- Given I receive the CSV, then it is PC-ASCII with LF line endings and uses the ENQ
  (control) character as the field separator rather than a comma (BR-019).
- Given the e-mail arrives, then its body includes the standard note explaining the
  house-type codes (H=HDB, A=Aptment, C/K=Bldg,Condo, U=Walkup, S=Landed, B/G/P/W=Refer
  SingPost).
- Given I press Cmd01 (Return) at any point before the writers finish, then nothing is
  submitted and my per-run selection members are removed (BR-020).

**Business Rules Covered:** BR-013 (immediate single job), BR-014 (queue from menu 8228),
BR-015 (completion notification), BR-016 (per-run members), BR-017 (SST562 final step),
BR-018 (no e-mail when no data), BR-019 (stream files and e-mail), BR-020 (cancel cleanup)

### User Interface

No screen is shown while the job runs. The user returns to the menu after the writers
complete and the job is submitted. The CSV arrives as an e-mail attachment; the completion
message arrives on the user's job queue.
