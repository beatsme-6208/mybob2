# Miscellaneous Receipt Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Miscellaneous
Receipt Listing module (SPM796CL/SPM796) from the perspective of the people who
use it. Stories are written in plain business language, grouped by theme, so that
business stakeholders, product owners, and testers can review them without needing
to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Miscellaneous Receipt Listing |
| Primary Program | SPM796 |
| Controller | SPM796CL |
| Batch report generator | SPM797JQ (submitted as job SPM797JQ) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Receipts / Miscellaneous charges |
| Primary Users | School / finance administration users (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM796CL.CLP, SPM796.RPG, SPM796FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (with the standard entry access check) |
| Epic 2: Choosing the Scope and Criteria | US-002, US-003 | School scope, misc code scope (incl. exam grade codes), printing options |
| Epic 3: Scheduling and Accepting | US-004, US-005 | Optional run date/time, Accept, Cancel |
| Epic 4: Job Submission | US-006 | Controller submission of the batch listing job |

---

## How to Access This Module

This module is accessed from the Music School Administration menu. Entry is
protected by the standard school-user access check (user group 'SCH', minimum
access level 1, program name 'SPM796').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SPM796CL |

---

## Epic 1: Access

---

### US-001 | Open the Miscellaneous Receipt Listing Selection Screen

**As a** school or finance administration user,
**I want to** open the "Miscellaneous Receipt Listing Printing" screen and have a
private selection area prepared for my run,
**so that** I can arrange a miscellaneous receipt listing run.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against the
  school user group with minimum access level 1 for program 'SPM796'; if the check
  does not return OK, the module ends immediately (the failure presentation is the
  shared check program's own; the controller itself shows nothing and the screen is
  never opened).
- Given the entry check passes, then the screen shows the program reference
  'SPM796', the title "Miscellaneous Receipt Listing Printing", the current date
  and time, blank Date From / Date To fields, blank Run at Date / Run at Time
  fields, a blank Misc Code field, a blank School field, and the two unmarked
  printing options.
- Given I open the module, then a private selection area is created for me (one
  private member in the schools work file and one in the misc codes work file,
  named from a shared member-name counter); nothing is printed while I am on the
  screen.

**Business Rules Covered:** BR Access and Authorization (Business Rules Wiki,
sections 1 and 2)

#### User Interface

**Screen:** Miscellaneous Receipt Listing Printing (SCRN1, 24 rows by 80 columns).
Header row 1 shows the program reference 'SPM796' at column 18, the date at column
70, the screen title at row 2 column 18, and the time at row 2 column 70. The red
error line is at row 20. Command labels: 'Cmd 01 = Return' and 'Cmd 07 = Accept
Print' at row 22; 'Cmd 02 = Select School' and 'Cmd 04 = Select Misc Code' at row
23.

---

## Epic 2: Choosing the Scope and Criteria

---

### US-002 | Choose the School Scope for the Run

**As a** school or finance administration user,
**I want to** limit the listing to one school I am authorised for, to several
schools via the multi-school selector, or to all my authorised schools by leaving
the field blank,
**so that** the listing covers exactly the schools I intend.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key a school number that exists in the school master, then the school
  name is displayed beside the field and my access to that school is checked; if I
  am not authorised, "You are not authorised to access this school." is shown and
  the school field is locked.
- Given I key a school number that does not exist, then "School selected does not
  exist." is shown and the school field is locked.
- Given I leave the school field blank, then the hint "Blank = all schools" is
  shown and, on Accept, the listing covers every school I am authorised for (the
  school master is scanned and each school is tested against my access rights).
- Given I press Cmd 02 (Select School), then the school multi-selection screen
  opens; only schools I am authorised for can be selected there (per the staged
  SST632 description).
- Given the multi-selection returns with at least one school selected, then the
  School field is blanked, shows "Selected authorised schools", becomes
  write-protected for the rest of the screen session, and the listing will cover
  exactly the schools marked.
- Given the multi-selection is cancelled, then the School field is released, the
  description is cleared, and the scope falls back to all authorised schools.
- Given I press Cmd 03, then the same school selection screen opens (the source
  comment labels this command "Select Nisc Code" [sic], but the code calls the
  school selector; reported as-is -- see Known Gaps).
- Given the School field is write-protected (multi-selected mode), then the
  single-school existence/authorisation checks are skipped.

**Business Rules Covered:** BR School Selection Rules (Business Rules Wiki,
section 4) and the school-authority parts of Access and Authorization (section 2)

#### User Interface

School field at row 10, column 27 (3-digit number, blank-allowed) with the
resolved school name at row 10, column 31. "School....:" label at row 10, column
15. Command labels: 'Cmd 02 = Select School' at row 23, column 2; 'Cmd 04 = Select
Misc Code' at row 23, column 30.

---

### US-003 | Choose the Misc Code Scope and the Printing Options

**As a** school or finance administration user,
**I want to** limit the listing to one misc charge code (or one exam grade
number), to several codes via the multi-code selector, or to all codes by leaving
the field blank, and to choose whether I get the detail listing, the summary
listing, or both,
**so that** the run produces exactly the listings I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key a misc code that exists in the misc charge code master, then its
  description is displayed beside the field.
- Given I key a number that is not a misc code but is an exam grade number, then
  it is accepted as a misc charge receipt, the exam grade description is shown,
  and the listing will include that exam grade (exam grade codes were added to the
  listing scope on 11/11/2014).
- Given I key a number that is neither a misc code nor an exam grade number, then
  "Misc Code does not exist, please check !" is shown and the misc code field is
  locked.
- Given I leave the misc code field blank and did not use the multi-code selector,
  then "PRINT ALL RECORDS" is shown beside the field and, on Accept, the listing
  covers every misc charge code plus every exam grade number.
- Given I press Cmd 04 (Select Misc Code), then the misc code multi-selection
  screen opens. Given it returns with codes selected, then the Misc Code field is
  blanked, shows "Selected MULTIPLE Misc Code", becomes write-protected, and the
  listing will cover exactly the codes marked. Given it is cancelled, then the
  field is released and the scope falls back to all codes.
- Given I mark at least one of the two printing options (Detail Miscellaneous
  Listing / Summary Miscellaneous Listing) with 'X', then the selection is
  accepted; given I mark none, then "Please Select at least one option !" is
  shown and both option fields are locked.
- Given I mark an option with anything other than 'X', then "Please Select by
  'X' only !" is shown and the offending option field is locked.
- Given I mark both options, then both listings are requested (the source imposes
  no restriction on combining them).

**Business Rules Covered:** BR Misc Code Selection Rules (Business Rules Wiki,
section 5) and Printing Option Rules (section 7)

#### User Interface

Misc Code field at row 8, column 27 (6-digit number, zero decimals) with the
resolved description at row 8, column 34; "Misc Code.:" label at row 8, column 15.
Printing options block headed "Printing Options (X)" at row 12: Detail option at
row 13, column 15 with label at column 18; Summary option at row 14, column 15
with label at column 18; hint "X = To Select Option" at row 22, column 30.

---

## Epic 3: Scheduling and Accepting

---

### US-004 | Optionally Schedule the Report Run for a Later Date and Time

**As a** school or finance administration user,
**I want to** give a Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS), or leave
both blank to run now,
**so that** the listing is produced at a time that suits me.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time blank, then no schedule
  validation runs and, on Accept, the job is submitted immediately.
- Given I give a time but no date, then "Invalid Run at Date entered." is shown
  and the date field is locked.
- Given I give a date that is not a real calendar date, then "Invalid Run at Date
  entered." is shown and the date field is locked; given the date is outside the
  allowed year range, then the message supplied by the shared year-range program
  is shown and the date field is locked.
- Given I give a date earlier than today, then "Run at Date cannot be before
  Current Date." is shown and the date field is locked; today and later dates are
  accepted.
- Given I give a date but leave the time blank, then "Run at Time can only be 0 if
  the Run at Date is blank." is shown and the time field is locked.
- Given I give a time after 23:59:59, or a minute or second component greater
  than 59, then "Invalid Run at Time entered." is shown and the time field is
  locked.
- Given the date is today and the time is not after the current system time, then
  "Invalid Run at Time entered." is shown and the time field is locked.
- Given my Date To is later than today, then it is accepted only if I gave a Run
  at Date on or after that Date To; otherwise "Date To not allowed for date Later
  than Schedule Date!" is shown and both date fields and the Run at Date field are
  locked (future date range printing was allowed from 02/02/2009, bounded by the
  schedule date).

**Business Rules Covered:** BR Run At (Scheduling) Rules (Business Rules Wiki,
section 8) and the future-date part of Report Date Range Rules (section 6)

#### User Interface

"To Schedule Running Of Report" at row 16; "Run at Date.........:" label at row 17,
column 15 with the date field at column 37 and the format hint "(dd/mm/yyyy)" at
column 48; "Run at Time.........:" label at row 18, column 15 with the time field
at column 37 and the hint "(hh:mm:ss)" at column 48.

---

### US-005 | Accept the Selection or Cancel the Run

**As a** school or finance administration user,
**I want to** Accept my selection to start the listing run, or Return to discard
it,
**so that** I control whether and when the job is submitted.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given every validation has passed and I press Cmd 07 (Accept Print), then my
  selections are recorded in my private work files -- schools: the keyed school,
  the multi-selected schools (already recorded by the selector), or all schools I
  am authorised for; misc codes: the keyed code or exam grade number (with its
  internal classification of 34 for ordinary misc codes and 32 for exam grade
  numbers), the multi-selected codes (already recorded by the selector), or all
  misc codes plus all exam grade numbers -- and the screen closes for the
  controller to submit the job.
- Given I press Cmd 07 while any validation is failing, then the screen redisplays
  the relevant error and the affected fields locked (Accept is processed only
  after the whole validation chain passes).
- Given I press Cmd 01 (Return) at any time, then the module closes with no
  recording, my two private work-file members are deleted, all file overrides are
  removed, and no job is submitted.
- Given the listing run was accepted, then my private work-file members are kept
  in place for the batch job to read (the controller does not delete them on the
  Accept path; whether the batch job deletes them afterwards: Unable to determine
  from source code -- the batch program is not staged).

**Business Rules Covered:** BR Accept, Submit and Cancel Rules (Business Rules
Wiki, section 9)

#### User Interface

Command labels at row 22: 'Cmd 01 = Return' at column 2, 'Cmd 07 = Accept Print'
at column 59. The error line (red) is at row 20; affected fields are shown
write-protected (locked) until the error is cleared.

---

## Epic 4: Job Submission

---

### US-006 | Have the Report Job Submitted and Announced Automatically

**As a** school or finance administration user,
**I want to** the accepted selection to be turned into a batch job automatically,
**so that** I do not need any further steps and I am informed the job has been
queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the report program SPM797JQ
is not staged; report contents and layout cannot be documented)

#### Acceptance Criteria

- Given the module accepted my selection, then the controller looks up the
  configured print job queue name from system option 8228 (via the shared
  option-lookup program) and submits the batch listing program SPM797JQ as batch
  job SPM797JQ on that queue, passing my internal user number, the date from, the
  date to, the detail/summary flags, and my private work-file member name so the
  batch job reads exactly my selections.
- Given I gave a Run at Date and Run at Time, then the job is scheduled to start
  at that date and time; given I did not, then the job is released to the job
  queue for immediate processing.
- Given the job is submitted, then a confirmation message about the submitted job
  is displayed (shared job-queue message program, message source 'SPM797JQ').
- Given the job runs, then it reads my private work-file member to determine the
  school and misc code scopes; the member is NOT deleted on the Accept path -- it
  is retained for the job.
- Given the report contents and layout (detail listing, summary listing):
  Unable to determine from source code (SPM797JQ not staged).

**Business Rules Covered:** BR Accept, Submit and Cancel Rules (Business Rules
Wiki, section 9)

#### User Interface

None -- the submission happens after the screen closes; the user returns to the
menu and sees the job-queued announcement.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Report program not staged | SPM797JQ is not in staging; report contents, layout, and whether it deletes the private work-file members after the run cannot be documented. | US-005, US-006 |
| Staged RPG missing field definitions | The staged SPM796.RPG does not contain the working-storage field definitions (input specification section absent); where behaviour depends on a field format it is marked Unable to determine. Verify against the live member. | All stories |
| Cmd 03 code/comment mismatch | The source comment labels Cmd 03 "Select Nisc Code" [sic] but the code opens the school selector (same as Cmd 02); the misc-code selector is Cmd 04. | US-002 |
| Menu control record chained but unused | The program chains the menu control file at entry, but no field from it is referenced anywhere in the staged code; its contribution is unknown. | US-001 |
| Legacy sales-team access check disabled | The 11/01/2012 change added a sales team/staff user access file check; in the current source that check is commented out and the live school-authority check is the SGM527 call only. | US-002 |
| Display file declares a print file | The display file declaration includes a print portion, but no output specification in the staged selection program references it; the actual listings are produced by the batch program. | US-001 |
| Option 8228 undocumented | The job queue for the listing job comes from system option 8228; the option's description is not staged. | US-006 |

---

## Considerations for Modernisation

1. **Complete the staged source recovery** (the input specification / field
   definitions of SPM796.RPG) or re-document from the live member before any
   migration planning.
2. **Recover or rebuild SPM797JQ** (the batch report generator) so the end-to-end
   report behaviour is known.
3. **Fix the Cmd 03 code/comment mismatch** (wire it to the intended function or
   correct the screen label and comments).
4. **Decide the fate of the disabled sales-team/staff access check** (SCHUAL):
   re-enable, formally retire, and re-document the school-authority model (SGM527
   only).
5. **Remove or explain the unused MENUCTL chain** and the unused display-file
   print portion.
6. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505, DAT506,
   DAT507, SGM525, IDATE) with native IBM i date/time handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SPM796CL_Miscellaneous_Receipt_Listing\SPM796FM.DSPF*
