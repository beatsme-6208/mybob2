# Licensee/Satellite PayLst - Email

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Licensee/Satellite PayLst - Email module (SFC809CL/SFC809) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners,
and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite PayLst - Email (S680) |
| Primary Program | SFC809 |
| Controller | SFC809CL |
| Batch job program | SFC809JQ (submitted as job PAY_LIST) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Licensee/Satellite payroll |
| Primary Users | Licensee/satellite administration users (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC809CL.CLP, SFC809.RPG, SFC809FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (with the standard entry access check) |
| Epic 2: Choosing the Criteria | US-002, US-003 | Licensee/satellite id range, teacher payroll year/month |
| Epic 3: E-mail Delivery Option | US-004 | The gated PDF e-mail delivery request |
| Epic 4: Accepting or Cancelling | US-005 | Accept after full validation, or cancel |
| Epic 5: Job Submission | US-006 | Controller submission of the batch pay list job and announcement |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Licensee/Satellite PayLst - Email" (S No 680; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SFC809').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SFC809CL |

---

## Epic 1: Access

---

### US-001 | Open the Licensee/Satellite PayLst - Email Selection Screen

**As a** licensee/satellite administration user,
**I want to** open the "Licensee/Satellite Teacher Payroll List" selection
screen,
**so that** I can arrange the monthly teacher pay list run for the
licensees/satellites I look after.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SFC809'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then the screen shows the program reference
  'SFC809', the title "Licensee/Satellite Teacher Payroll List", the current
  date, the labels "Id From.....:", "Id To.......:" and
  "Teacher Payroll YYYYMM.:", the legends 'Cmd 01 = Return' and
  'Cmd 07 = Accept Print', and -- if I have an e-mail address in the employee
  master -- the "Additional Feature:" block with its pink captions explaining
  PDF delivery by e-mail attachment.
- Given my user number is known in the menu profile file and I am authorized
  for one or more licensee/satellite ids, then the Id From and Id To fields
  arrive pre-filled with my first and last authorized ids and their
  descriptions.
- Given the clock time is shown, note a source defect: the "Time.:" area is
  never filled by the program and always displays blank (see Known Gaps).
- Given I am on the screen, then nothing is printed or sent until I press
  Cmd 07 (Accept Print) with a fully valid selection.

**Business Rules Covered:** BR-001 (entry access check), BR-002 (user number
resolution), BR-003 (id range defaulting), BR-009 (PDF option offering) --
Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Licensee/Satellite Teacher Payroll List -- selection screen
(record SCRN1, 24 rows by 80 columns). (green-screen title: 'Licensee/
Satellite Teacher Payroll List')

Header row 1 shows the program reference 'SFC809' at column 3, a control line
at column 18, "Date.:" at column 63 and the current system date with century
at column 70 (dd/mm/yyyy display). Row 2 shows the reverse-video title at
column 18, "Time.:" at column 63 and a time area at column 70 (never filled,
see Known Gaps). The red error line is at row 20; a second control line sits
at row 21. Command labels: 'Cmd 01 = Return' at row 22 column 2 and 'Cmd 07 =
Accept Print' at row 22 column 59 (red).

---

## Epic 2: Choosing the Criteria

---

### US-002 | Choose the Authorized Licensee/Satellite Id Range

**As a** licensee/satellite administration user,
**I want to** specify a from/to range of licensee/satellite ids that the pay
list should cover,
**so that** the run includes exactly the outlets I am responsible for.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen opens for a user with authorized ids, then Id From holds
  the lowest authorized id, Id To the highest, and the two descriptions
  beside them come from the licensee/satellite master.
- Given I clear Id From (or leave it zero) and accept, then "Licensee/
  Satellite Id From must be entered." is shown and the field is locked; the
  same rule and message pattern apply to Id To ("Licensee/Satellite Id To
  must be entered.").
- Given I enter an id I am not authorized for, then "You are not authorised
  to access this Id.Pls check." is shown and the field is locked.
- Given I enter an id that does not exist in the licensee/satellite master,
  then "Licensee/Satellite Id not valid Id." is shown, the field is locked,
  and its description is cleared.
- Given I enter Id To lower than Id From, then both fields are locked and the
  range message is shown (source text "Licensee/Satellite Id To must >=
  Licensee/Satellite Id To." -- the intended rule is Id To must be greater
  than or equal to Id From; the wording is a source defect).
- Given both ids pass, then their descriptions on the screen are refreshed
  from the master before the screen continues.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006 (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** Licensee/Satellite Teacher Payroll List -- selection screen
(green-screen title: 'Licensee/Satellite Teacher Payroll List'). "Id
From.....:" at row 7 column 18 with the 3-digit id field at row 7 column 32
(zero-suppressed) and a 40-character description output at column 36; "Id
To.......:" at row 9 column 18 with the id field at row 9 column 32 and its
description at column 36. Locked fields display reverse video.

---

### US-003 | Choose the Teacher Payroll Year/Month

**As a** licensee/satellite administration user,
**I want to** choose the teacher payroll year and month the pay list covers,
**so that** the run reports exactly one payroll period that actually exists.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the year/month blank and accept, then "Printing Year / Month
  must not be blank !" is shown and the field is locked.
- Given I enter a value that cannot form a real calendar month (its month
  part is not a valid month for the first of that month), then "Year/Month
  must be in YYYYMM format." is shown and the field is locked.
- Given the year is outside the allowed range, then the message supplied by
  the shared year-range utility is shown and the field is locked.
- Given I enter a year/month later than the current one, then "Payroll YYYYMM
  not allow for future month !" is shown and the field is locked.
- Given no payroll/royalty records exist for that month for any licensee
  within my id range, then "Payroll/Royalty records not found, please check !"
  is shown and the year/month field is locked.
- Given the month passes all of the above, then it is accepted and, on
  Accept, passed to the batch job as the payroll period.

**Business Rules Covered:** BR-007, BR-008, BR-011 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Licensee/Satellite Teacher Payroll List -- selection screen
(green-screen title: 'Licensee/Satellite Teacher Payroll List'). "Teacher
Payroll YYYYMM.:" label at row 11 column 18 with the 6-digit field at row 11
column 43 (zero-suppressed, blank-allowed). Note: the label says YYYYMM but
the field holds six digits (the program reads it as a year-with-century plus
two-digit month when building the first-of-month date).

---

## Epic 3: E-mail Delivery Option

---

### US-004 | Optionally Request PDF E-mail Delivery of the Pay List

**As a** licensee/satellite administration user with an e-mail address,
**I want to** mark the run so the pay list is delivered as a PDF e-mail
attachment,
**so that** I and the teachers receive the pay list electronically.

**Priority:** P1 -- Should Have | **Confidence:** Low (the actual PDF creation
and e-mail sending happen in the batch job SFC809JQ, which is not staged)

#### Acceptance Criteria

- Given I have an e-mail address registered in the employee master (checked
  through my user profile's staff number), then the screen offers the
  "Additional Feature:" block: a one-character flag field with the pink
  captions "To receive report in PDF format through E-mail attachment" and
  "To both sender and Teacher who has email address".
- Given I do not have a registered e-mail address, then the flag is
  protected (I cannot type in it) and the pink captions are hidden; I cannot
  request e-mail delivery.
- Given I mark the flag with anything other than X and accept, then "Please
  select by 'X' only." is shown and the flag field is locked.
- Given I mark the flag with X and accept, then the flag reaches the batch
  job as a parameter; what the batch job then does -- PDF conversion,
  sending, recipient resolution for the sender and the teachers -- is
  Unable to determine from source code (SFC809JQ not staged).

**Business Rules Covered:** BR-009, BR-010, BR-016 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Licensee/Satellite Teacher Payroll List -- selection screen
(green-screen title: 'Licensee/Satellite Teacher Payroll List'). "Additional
Feature:" caption (underlined yellow) at row 13 column 18, shown only when
the e-mail gate is open; the flag field at row 14 column 18; the pink caption
lines at rows 14-15 columns 21-22.

---

## Epic 4: Accepting or Cancelling

---

### US-005 | Accept the Selection or Cancel the Run

**As a** licensee/satellite administration user,
**I want to** accept my selection to start the pay list run, or return to
discard it,
**so that** I control whether the job is submitted.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given every validation has passed and I press Cmd 07 (Accept Print, F7),
  then the screen closes and the selections (Id From, Id To, year/month, PDF
  flag) are handed to the controller for job submission.
- Given I press Cmd 07 while any validation is failing, then the relevant
  error is shown with the affected field(s) locked; Accept takes effect only
  after a pass in which every check succeeds.
- Given I press Cmd 01 (Return, F1) at any time, then the module closes, no
  job is submitted, and no temporary data is left behind (this module uses
  no working files).
- Given I press Enter or any other key, then all validations still run first
  (errors may appear), and afterwards the screen simply re-displays; only
  Cmd 07 accepts. As-coded behaviour, reported as-is.

**Business Rules Covered:** BR-012, BR-015 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Licensee/Satellite Teacher Payroll List -- selection screen
(green-screen title: 'Licensee/Satellite Teacher Payroll List'). Command
labels at row 22: 'Cmd 01 = Return' at column 2, 'Cmd 07 = Accept Print' at
column 59 (red). The error line (red, high intensity) is at row 20; affected
fields show reverse video with a position cursor until the error is cleared.

---

## Epic 5: Job Submission

---

### US-006 | Have the Pay List Job Submitted and Announced Automatically

**As a** licensee/satellite administration user,
**I want to** the accepted selection to be turned into a batch job
automatically,
**so that** I do not need any further steps and I am informed that the job
has been queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the batch program
SFC809JQ is not staged; listing content, PDF creation and mail sending
cannot be documented)

#### Acceptance Criteria

- Given the module accepted my selection, then the controller looks up the
  configured job queue name from system option 8228 (via the shared
  option-lookup program) and submits the batch program SFC809JQ as batch job
  PAY_LIST on that queue, passing the id range, the year/month, and the PDF
  flag (all as character values).
- Given the job is submitted, then it always runs immediately -- this module
  offers no scheduling option -- and a confirmation message about the
  submitted job is displayed (shared job-queue message program, message
  source 'SFC809JQ').
- Given the job runs, then it produces the licensee/satellite teacher pay
  list for the requested ids and period and, when the PDF flag is set,
  delivers it as a PDF e-mail attachment to the sender and to teachers with
  e-mail addresses; every detail of production and sending is Unable to
  determine from source code (SFC809JQ not staged).
- Given the option lookup or the submission fails, then the controller has
  no error handling of its own; I only see what the job-queue message
  program subsequently reports (as-coded behaviour).

**Business Rules Covered:** BR-013, BR-014, BR-016 (Business Rules Wiki,
section 4)

#### User Interface

None -- the submission happens after the screen closes; the user returns to
the menu and sees the job-queued announcement.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Batch job not staged | SFC809JQ (job PAY_LIST) is not in staging; listing layout, PDF creation, e-mail sending, teacher address lookup, and send-failure handling cannot be documented. | US-004, US-006 |
| Master file definitions not staged | SFCMST, SFRUAL and SFLPRD definitions are not in staging; their full layouts and data rules cannot be documented. | US-002, US-003 |
| Time field never filled | The "Time.:" value area on the screen is never written by the program (clock time goes into a different variable name) and always displays blank. | US-001 |
| Message 09 misworded | The id-order message says "Id To must >= Id To"; "From" is meant. | US-002 |
| Dead message 11 | "Teacher# is not valid." exists in the message table but this screen has no teacher-number field and the program never shows it. | US-002, US-003 |
| Enter runs validations | Plain Enter runs the full validation set (including the payroll-existence scan) before re-displaying; errors can appear without an accept attempt. | US-005 |
| No submission error handling | No check after the option-8228 lookup or the SBMJOB; a failed submission surfaces only through the job-queue message program. | US-006 |
| PDF gate checks the requester only | Only the requesting user's e-mail address gates the option; teacher-side address presence is (if at all) handled in the unstaged batch job. | US-004 |
| Option 8228 undocumented | The job queue name comes from system option 8228; its maintenance is outside this module's source. | US-006 |

---

## Considerations for Modernisation

1. **Recover or rebuild SFC809JQ** so the pay list layout and the PDF e-mail
   pipeline (mail service, recipients, retries) are documented before
   replatforming.
2. **Fix the screen cosmetics**: fill or remove the Time area, correct
   message 09, delete dead message 11.
3. **Validate on accept only**, so a plain Enter never produces error
   messages.
4. **Unify identity resolution** between the controller check (SGM580) and
   the screen's menu-profile lookup (MENUPRF).
5. **Add error handling** around the job-queue lookup and the job submission,
   and align the job name with the program name for operations.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SFC809CL_LicenseeSatellite_PayLst_Email\SFC809FM.DSPF*
