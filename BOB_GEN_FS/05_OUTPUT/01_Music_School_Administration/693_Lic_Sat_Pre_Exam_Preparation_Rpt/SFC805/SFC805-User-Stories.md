# Lic/Sat Pre-Exam Preparation Rpt

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Lic/Sat
Pre-Exam Preparation Rpt module (SFC805CL/SFC805) from the perspective of the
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
| Module | Lic/Sat Pre-Exam Preparation Rpt (S693) |
| Primary Program | SFC805 |
| Controller | SFC805CL |
| Display file | SFC805FM |
| Batch job program | SFC805JQ -- submitted by SBMJOB after accept; not staged, so the report content is Unable to determine from source code |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Licensee/Satellite (franchise) examination preparation |
| Primary Users | School users (school user group 'SCH', minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC805CL.CLP, SFC805.RPG, SFC805FM.DSPF (staged) |

---

## Story Map Overview

The 4 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (with the standard entry access check and franchise gate) |
| Epic 2: Choosing the Criteria | US-002 | Exam centre, examination period, examination code and the report-type selection |
| Epic 3: Selecting and Accepting | US-003 | Accept to submit the report job, or return without submitting |
| Epic 4: Report Generation | US-004 | The batch job generates the pre-exam preparation report |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Lic/Sat Pre-Exam Preparation Rpt" (S No 693; option number not confirmed from
source). Entry is protected by the standard school-user access check (user
group 'SCH', minimum access level 1, program name 'SFC805').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SFC805CL |

---

## Epic 1: Access

---

### US-001 | Open the Lic/Sat Pre-Exam Preparation Rpt Selection Screen

**As a** school administration user,
**I want to** open the "Lic/Sat Pre-Exam Preparation Rpt" selection screen,
**so that** I can prepare the pre-exam preparation report for a Licensee/
Satellite exam centre.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SFC805'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then the screen shows the program reference
  'SFC805', the title "Print Lic/Sat Pre Exam Preparation-Rpt", the current
  date in the header (the time area is displayed blank as coded), the
  "Exam Centre.......:", "Examination Period:" and "Examination Code..:"
  fields, and the legends 'Cmd 01 = Return', 'Cmd 02 = Srch Store',
  'Cmd 03 = Srch Exam Code' and 'Cmd 07 = Accept'.
- Given the screen opens, then the current system date is shown in the header
  (filled by the shared date program DATE10).
- Given my institution does not hold a qualifying franchise school record,
  note the gate: the two report-type selection options ("Summary Report By
  Examination Candidates" and "Summary Report By Teaching Teachers") are shown
  only when the institution's school scan finds a franchise record flagged as
  a franchise (flag 'Y') with the school code 150; otherwise those options are
  not displayed. The business meaning of the flag and code 150 is Unable to
  determine from source code.
- Given I am on the screen, then nothing is submitted until I press Cmd 07
  (Accept) with all validations passing.

**Business Rules Covered:** BR-001 (entry access check), BR-002 (interactive
screen, report as a batch job), BR-003 (header date), BR-004 (franchise gate)
-- Business Rules Wiki section 4

#### User Interface

**Screen:** Lic/Sat Pre-Exam Preparation Rpt -- selection screen (record
SCRN1, 24 rows by 80 columns). (green-screen title: 'Print Lic/Sat Pre Exam
Preparation-Rpt')

Row 1 shows the program reference 'SFC805' at column 3, a control line at
column 18, "Date:" at column 65 and the current date with century at column 71
(dd/mm/yyyy). Row 2 shows the reverse-video title at column 18 and "Time:" at
column 65 with the time area at column 71. Row 4 shows "To Print Listing For:".
Row 5 carries the exam-centre field with its name; row 7 the examination
period (with "( YYYYMM )"); row 9 the examination code and its name. Row 12
shows "'X' To Select Report To Print:"; row 14 the "Summary Report By
Examination Candidates" option; row 16 the "Summary Report By Teaching
Teachers" option. The red error line is at row 19; a second control line sits
at row 21. Command legends: 'Cmd 01 = Return' at row 22 column 2,
'Cmd 02 = Srch Store' at row 22 column 31, 'Cmd 03 = Srch Exam Code' at row 22
column 57 and 'Cmd 07 = Accept' at row 23 column 31.

---

## Epic 2: Choosing the Criteria

---

### US-002 | Choose the Exam Centre, Period, Exam Code and Report Type

**As a** school administration user,
**I want to** choose the exam centre, the examination period, the examination
code and which report(s) to print,
**so that** the pre-exam preparation report targets exactly the examination
I mean.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen is open, then the exam centre is optional: leaving it blank
  means the report covers all exam centres (the centre name shows "Blank for
  all Exam Centre" and no error is raised).
- Given I press Cmd 02 (Srch Store), then the school-enquiry program SFC667
  opens; if it returns a centre, the centre name is shown beside the field; if
  it returns nothing, the field is simply blanked. (What SFC667 itself presents
  is outside this module's staged members.)
- Given I enter or select an exam centre that is not in the franchise master,
  then "Exam centre does not exist, please check." is shown and the centre
  field is locked.
- Given I enter or select an exam centre for which my institution is not
  authorized, then "You are not authorised to access this exam centre." is
  shown and the centre field is locked.
- Given I leave the examination period blank, then "Exam Period must not be
  blank." is shown and the period field is locked.
- Given I enter a period that does not form a real calendar month, then
  "Invalid date keyed in." is shown and the period field is locked.
- Given I enter both a centre and a period for which no candidate exists,
  then "No candidate found for this PERIOD." is shown and the period field is
  locked (this check is skipped when the centre is blank).
- Given I leave the examination code blank, then "Examination Code must not be
  blank." is shown and the code field is locked.
- Given I press Cmd 03 (Srch Exam Code), then the exam-code selection program
  SXM505 opens; when it returns a code, the exam number and name are shown.
  (What SXM505 itself presents is Unable to determine from source code -- not
  staged.)
- Given I enter an exam code that is not in the exam master, then
  "Examination Code not found, please check." is shown and the code field is
  locked.
- Given I mark no report type, then "Please select by 'X' only." is shown and
  both option fields are locked; given I mark a report option with anything
  other than X, then the same message is shown and that option field is
  locked.

**Business Rules Covered:** BR-005 (centre optional, exists, authorized),
BR-006 (Cmd 02 school search), BR-007 (Cmd 03 exam-code search), BR-008
(period mandatory and valid), BR-009 (candidate exists), BR-010 (code
mandatory and exists), BR-011 (report-type selection) -- Business Rules Wiki
section 4

#### User Interface

**Fields:** 'Exam Centre.......:' with the 3-digit centre at row 5 column 35
(zero-decimal) and the centre name at column 41 (pink); 'Examination Period:'
with the 6-digit period at row 7 column 35 and "( YYYYMM )" at column 43;
'Examination Code..:' with the 8-character code at row 9 column 35, the exam
number at column 44 and the exam name at row 10 column 35 (pink). The report
type options are "'X' To Select Report To Print:" (row 12), "Summary Report By
Examination Candidates" (row 14, one-character X field at column 15) and
"Summary Report By Teaching Teachers" (row 16, one-character X field at column
15). Error text appears on the red line at row 19.

---

## Epic 3: Selecting and Accepting

---

### US-003 | Accept to Submit the Report Job, or Return

**As a** school administration user,
**I want to** accept my chosen criteria to have the report job submitted, or
return without submitting,
**so that** I control exactly when the pre-exam preparation report is
generated.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given all criteria are valid and I press Cmd 07 (Accept), then the chosen
  report type is determined and returned to the controller: candidates only
  maps to type 1, teachers only to type 2, and both to type 3.
- Given I press Cmd 07 with a validation failure still present, then the
  error is shown, the affected field is locked, and the screen re-displays
  without submitting anything.
- Given I press Cmd 01 (Return) at any time, then the module ends with the
  cancel outcome and no job is submitted.
- Given all criteria are valid and I press any other key, then the screen
  simply re-displays.

**Business Rules Covered:** BR-012 (Cmd 07 returns the chosen report type;
Cmd 01 cancels), BR-011 (report-type mapping) -- Business Rules Wiki section 4

#### User Interface

The 'Cmd 07 = Accept' legend is at row 23 column 31 and 'Cmd 01 = Return' at
row 22 column 2.

---

## Epic 4: Report Generation

---

### US-004 | Have the Pre-Exam Preparation Report Generated in Batch

**As a** school administration user,
**I want the pre-exam preparation report to be generated in batch after I
accept,
**so that** the report for the chosen examination centre, period, exam and
report type is produced without blocking my session.

**Priority:** P1 -- Should Have | **Confidence:** Low-Medium (the report
generator SFC805JQ is not staged)

#### Acceptance Criteria

- Given I accept with valid criteria, then the controller resolves the job
  queue configured for the menu (menu option 8228 via the menu-option program
  MENU16) and submits the batch job SFC805JQ to that job queue, passing the
  institution number, exam centre, examination period, exam number and report
  type as the job's parameters.
- Given the job is submitted, then the controller calls the shared
  job-queue announcer MSGJOBQ for 'SFC805JQ' to report the submitted job's
  queue status.
- Given the report itself is required, note the gap: SFC805JQ is not staged,
  so how the report is filtered, laid out and spooled for each report type is
  Unable to determine from source code.
- Given I returned from the screen (Cmd 01), then no job is submitted at all.

**Business Rules Covered:** BR-013 (job queue resolution, SBMJOB submission,
MSGJOBQ announcement; report content not staged) -- Business Rules Wiki
section 4

#### User Interface

No further screen: the report is generated by the batch job after the screen
is accepted. The only on-screen feedback staged here is the MSGJOBQ
job-queue announcement for the submitted job.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Stories |
|---|---|---|
| Report generator not staged | SFC805JQ (the batch job that assembles, filters, lays out and spools the pre-exam preparation report) is not staged; every aspect of the report content is Unable to determine from source code | US-004 |
| Exam-code search not staged | SXM505 (Cmd 03 exam-code selection) is not staged; the screen it presents cannot be documented | US-002 |
| Master file definitions not staged | SFCMST, SFRUAL, SXMEAPL2 and SGMEXML1 layouts are not in staging; field lists beyond the names referenced by this program cannot be documented | US-002 |
| Franchise gate constants opaque | The franchise flag value 'Y' and the school code 150 that enable the report-type selection are not explained in the staged source; their business meaning is Unable to determine from source code | US-001 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set before re-display; errors can appear without an accept attempt | US-002 |
| Period first-of-month construction overlaps | As staged, the date-build subfields overlap so that writing day 01 overwrites the year-month digits; under literal column semantics the derived date would be invalid and every period rejected. The identical idiom exists in the working sibling module SST959 (S690), so this is most likely a staging artifact; runtime behaviour is Unable to determine from source code | US-002 |
| Job-queue status unchecked | The controller submits the job and calls MSGJOBQ but does not check whether the submission succeeded | US-003 |

---

## Considerations for Modernisation

1. **Recover or rebuild SFC805JQ** (and, if needed, SXM505) so the report
   pipeline -- selection filters, report layout, spool destination and the two
   report variants (by candidates / by teachers) -- is documented before any
   replacement is scoped.
2. **Run accept-only validations on accept**, so a plain Enter never produces
   error messages.
3. **Document or remove the franchise gate constants** (the franchise flag
   value 'Y' and the school code 150) or derive them from a maintained
   configuration.
4. **Check the job submission result** (SBMJOB) and surface a failed
   submission to the user.
5. **Replace the shared date utilities** (DATE10, DAT507, SGM525) and the
   overlapping-subfield date construction with native IBM i date handling.
6. **Stage the master file definitions** (SFCMST, SFRUAL, SXMEAPL2, SGMEXML1)
   so the field-level behaviour of the checks can be fully documented.

---
