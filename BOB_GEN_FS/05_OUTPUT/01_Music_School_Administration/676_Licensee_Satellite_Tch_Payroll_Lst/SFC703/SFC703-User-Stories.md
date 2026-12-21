# Licensee/Satellite Tch Payroll Lst

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Licensee/Satellite Tch Payroll Lst module (SFC703CL/SFC703) from the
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
| Module | Licensee/Satellite Tch Payroll Lst (S676) |
| Primary Program | SFC703 |
| Controller | SFC703CL |
| Batch report generator | SFC704JQ (submitted as job SFC704JQ; source not staged) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Licensee/Satellite (franchise) teacher payroll |
| Primary Users | School administration users in charge of franchise payroll (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC703CL.CLP, SFC703.RPG, SFC703FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (with the standard entry access check and the user's authorized Id pre-fill) |
| Epic 2: Choosing the Criteria | US-002, US-003, US-004, US-005 | Licensee/Satellite Id range, payroll month, optional teacher, optional PDF-by-e-mail flag |
| Epic 3: Accepting or Cancelling | US-006 | Accept after full validation (including the payroll-data existence check), or cancel |
| Epic 4: Job Submission | US-007 | Controller submission of the batch payroll job and announcement |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Licensee/Satellite Tch Payroll Lst" (S No 676; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SFC703').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SFC703CL |

---

## Epic 1: Access

---

### US-001 | Open the Licensee/Satellite Teacher Payroll Selection Screen

**As a** school administration user in charge of franchise payroll,
**I want to** open the "Licensee/Satellite Teacher Payroll List" screen,
**so that** I can arrange a licensee/satellite teacher payroll listing run.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SFC703'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then the screen shows the program reference
  'SFC703', the title "Licensee/Satellite Teacher Payroll List", the header
  date (with century) at the top right, my authorized Licensee/Satellite Id range pre-filled into
  Id From (first authorized Id) and Id To (last authorized Id) with the
  franchise descriptions beside them, an empty Teacher Payroll YYYYMM field,
  Teacher# 0 with the hint "Blank for all", and the command help line.
- Given my sign-on profile has an e-mail address (checked by the shared
  e-mail check program), then the "Additional Feature" block -- option box
  and the explanation "To receive report in PDF format through E-mail
  attachment" -- is displayed; otherwise it is not displayed at all.
- Given I am on the screen, then nothing is printed until I press Cmd 07
  (Accept Print) with a fully valid selection.

**Business Rules Covered:** BR-001 (entry access check), BR-002 (user number
resolution), BR-003 (Id pre-fill), BR-016 (e-mail-gated option) -- Business
Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Licensee/Satellite Tch Payroll Lst -- selection screen (record
SCRN1, 24 rows by 80 columns). (green-screen title: 'Licensee/Satellite
Teacher Payroll List')

Header row 1 shows the program reference 'SFC703' at column 2, a control line
at column 18, "Date.:" at column 63 and the current system date at column 70
(dd/mm/yyyy display). Row 2 shows the title " Licensee/Satellite Teacher
Payroll List" at column 18, "Time.:" at column 63 and an underlined yellow
time display area at column 70. Command labels: 'Cmd 01 = Return' at row 22
column 2 and
'Cmd 07 = Accept Print' at row 22 column 59 (red). The red error line is at
row 20.

---

## Epic 2: Choosing the Criteria

---

### US-002 | Choose the Licensee/Satellite Id Range

**As a** school administration user,
**I want to** set the Id From and Id To range of Licensee/Satellite
(franchise) Ids the payroll list must cover,
**so that** the run reports exactly the licensees and satellites I am
responsible for.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave Id From at 0 and press Cmd 07, then
  "Licensee/Satellite Id From must be entered." is shown and the field is
  locked; the same applies to Id To with "Licensee/Satellite Id To must be
  entered.".
- Given I enter an Id that is not on my authorized Licensee/Satellite list,
  then "You are not authorised to access this Id.Pls check." is shown and
  that Id field is locked. (Only the two entered endpoints are checked; the
  screen does not check the Ids lying between them -- see Known Gaps.)
- Given I enter an Id that does not exist in the Licensee/Satellite master,
  then "Licensee/Satellite Id not valid Id." is shown and that field is
  locked; when the Id exists, its description is displayed beside the field.
- Given I enter an Id To lower than my Id From, then
  "Licensee/Satellite Id To must >= Licensee/Satellite Id To." is shown
  (verbatim -- the source text repeats "Id To") and both Id fields are
  locked.

**Business Rules Covered:** BR-003 to BR-010 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Licensee/Satellite Tch Payroll Lst -- selection screen (green-screen
title: 'Licensee/Satellite Teacher Payroll List'). "Id From.....:" label at
row 7 column 18 with the 3-digit Id From field at row 7 column 32 (zero
suppression) and a 40-character description area at column 36;
"Id To.......:" label at row 9 column 18 with the Id To field at row 9
column 32 and its description area at column 36.

---

### US-003 | Choose the Payroll Month

**As a** school administration user,
**I want to** enter the Teacher Payroll YYYYMM month the listing must cover,
**so that** the payroll list reports the month I am closing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the month at 0 and press Cmd 07, then "Printing Year / Month
  must not be blank !" is shown and the field is locked.
- Given I enter a value that cannot form a real calendar month (for example
  a month number above 12), then "Year/Month must be in YYYYMM format." is
  shown and the field is locked.
- Given the year is outside the allowed range, then the message supplied by
  the shared year-range program is shown and the field is locked.
- Given I enter a month later than the current system month, then "Payroll
  YYYYMM not allow for future month !" is shown and the field is locked; the
  current month is accepted.

**Business Rules Covered:** BR-011, BR-012, BR-013, BR-014 (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** Licensee/Satellite Tch Payroll Lst -- selection screen (green-screen
title: 'Licensee/Satellite Teacher Payroll List'). "Teacher Payroll
YYYYMM.:" label at row 11 column 18 with the 6-digit month field at row 11
column 43 (zero suppression).

---

### US-004 | Optionally Narrow the Run to One Teacher

**As a** school administration user,
**I want to** optionally enter a Teacher#,
**so that** the payroll listing can be produced for a single teacher instead
of every teacher in the Id range.

**Priority:** P1 -- Should Have | **Confidence:** Low for the downstream
effect (the batch job SFC704JQ is not staged; how it uses the Teacher# is
Unable to determine from source code)

#### Acceptance Criteria

- Given I leave Teacher# at 0, then the description beside the field reads
  "Blank for all" (meaning all teachers).
- Given I enter a Teacher# that does not exist in the teacher master, then
  "Teacher# is not valid." is shown and the field is locked.
- Given I enter a valid Teacher#, then the teacher's alias name is displayed
  beside the field. (The name column is 44 characters wide and the screen
  area 40 characters, so a long alias name is displayed truncated.)
- Given I enter a Teacher#, then the screen's "payroll data exists" check
  still only tests the month and Id range -- it does not verify that the
  specific teacher has payroll records; the outcome of such a run is
  Unable to determine from source code.

**Business Rules Covered:** BR-015, BR-018 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Licensee/Satellite Tch Payroll Lst -- selection screen (green-screen
title: 'Licensee/Satellite Teacher Payroll List'). "Teacher#....:" label at
row 13 column 18 with the 5-digit Teacher# field at row 13 column 32 (zero
suppression) and the 40-character name/hint area at row 13 column 39.

---

### US-005 | Opt to Receive the Report as a PDF E-mail Attachment

**As a** school administration user with an e-mail address on file,
**I want to** mark the Additional Feature flag,
**so that** the payroll report comes to me as a PDF file attached to an
e-mail instead of only as a spool on the print queue.

**Priority:** P1 -- Should Have | **Confidence:** Low for the downstream
effect (the flag is passed to the batch job SFC704JQ; the e-mailing itself
is Unable to determine from source code)

#### Acceptance Criteria

- Given my sign-on profile has an e-mail address (checked against the
  employee master when the screen starts), then the "Additional Feature:"
  block with the explanation "To receive report in PDF format through
  E-mail attachment" is displayed and the option box can be typed.
- Given my profile has no e-mail address, then the whole block is not
  displayed and the option cannot be used.
- Given I mark the box with anything other than 'X', then "Please select by
  'X' only." is shown and the box is locked.
- Given I mark it with 'X' and accept, then the flag is passed to the batch
  job; what the job then does (PDF conversion, addressee) is Unable to
  determine from source code.

**Business Rules Covered:** BR-016, BR-017 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Licensee/Satellite Tch Payroll Lst -- selection screen (green-screen
title: 'Licensee/Satellite Teacher Payroll List'). "Additional Feature:"
label at row 15 column 18 (pink, underlined, only when the e-mail check
passes), 1-character option box at row 17 column 18, explanation "To receive
report in PDF format through E-mail attachment" at row 17 column 20.

---

## Epic 3: Accepting or Cancelling

---

### US-006 | Accept the Selection or Cancel the Run

**As a** school administration user,
**I want to** accept my selection to start the payroll listing run, or
return to discard it,
**so that** I control whether the payroll job is submitted.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a payroll/royalty record exists for the chosen month within the
  chosen Id range and I press Cmd 07 (Accept Print), then the screen closes
  and the selections (Id From, Id To, month, Teacher#, flag) are handed to
  the controller for job submission.
- Given no payroll/royalty record exists for the month within the Id range,
  then "Payroll/Royalty records not found, please check !" is shown and the
  month field is locked; the job is not submitted.
- Given I press Cmd 07 while any validation is failing, then the screen
  re-displays the relevant error with the affected field(s) locked; Accept
  is processed only after a pass in which every check succeeds. (Validations
  also run when I press plain Enter without a function key.)
- Given I press Cmd 01 (Return) at any time, then the module closes, no job
  is submitted, and no temporary data is left behind (this module writes no
  files).

**Business Rules Covered:** BR-018, BR-019, BR-020 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Licensee/Satellite Tch Payroll Lst -- selection screen (green-screen
title: 'Licensee/Satellite Teacher Payroll List'). Command labels at row 22:
'Cmd 01 = Return' at column 2, 'Cmd 07 = Accept Print' at column 59 (red).
The error line (red, high intensity) is at row 20; affected fields are shown
reverse video and locked until the error is cleared.

---

## Epic 4: Job Submission

---

### US-007 | Have the Payroll Job Submitted and Announced Automatically

**As a** school administration user,
**I want to** the accepted selection to be turned into a batch job
automatically,
**so that** I do not need any further steps and I am informed that the job
has been queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the payroll listing
program SFC704JQ is not staged; report contents, layout, teacher filtering
and e-mail behaviour cannot be documented)

#### Acceptance Criteria

- Given the module accepted my selection, then the controller looks up the
  configured print job queue name from system option 8228 (via the shared
  option-lookup program) and submits the batch payroll listing program
  SFC704JQ as batch job SFC704JQ on that queue, passing Id From, Id To, the
  month, the Teacher# and the Additional Feature flag as character values.
- Given the job is submitted, then a confirmation message about the
  submitted job is displayed (shared job-queue message program, message
  source 'SFC704JQ').
- Given this module offers no schedule date or time, then the job is always
  released to the job queue for immediate processing.
- Given the job runs, then it produces the Licensee/Satellite teacher
  payroll listing for the requested month, Id range and (optionally)
  teacher; report contents, layout, and the PDF e-mail behaviour: Unable to
  determine from source code (SFC704JQ not staged).
- Given the listing covers salary data, then whether the listing is
  restricted to exactly the licensees I am authorized for (not just the two
  endpoints I typed) is: Unable to determine from source code (no user
  identity is passed to the job; the batch program is not staged).

**Business Rules Covered:** BR-019, BR-021 (Business Rules Wiki, section 4)

#### User Interface

None -- the submission happens after the screen closes; the user returns to
the menu and sees the job-queued announcement.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Payroll job not staged | SFC704JQ is not in staging; payroll report contents, layout, teacher filtering and PDF e-mail behaviour cannot be documented. The entire report-generation half of the module is Unable to determine from source code. | US-007 |
| Range-endpoint-only authorization | Only the typed Id From and Id To are checked against my authorized list; Ids between them are not individually checked on the screen, and no user identity reaches the batch job. | US-002, US-007 |
| Users not in the profile table | The screen resolves my internal user number from the user profile table by my sign-on profile; if the profile is absent, the number is 0 and no Id can pass the authorization check ("You are not authorised..."). | US-001, US-002 |
| Payroll data files not defined in staging | SFRUAL (user access), SFCMST (franchise master) and SFLPRD (monthly payroll data) definitions are not staged; only the fields the program uses can be attested. | US-002, US-006 |
| Data-existence check ignores the teacher filter | The "payroll/royalty records not found" check tests only month + Id range; a single-teacher run is not pre-checked for that teacher's records. | US-004, US-006 |
| Message 09 typo | "Licensee/Satellite Id To must >= Licensee/Satellite Id To." repeats Id To (should read Id From); the check logic itself is correct. Reported as-is. | US-002 |
| Option 8228 undocumented | The job queue for the payroll job comes from system option 8228; the option's description is not staged. | US-007 |

---

## Considerations for Modernisation

1. **Recover or rebuild SFC704JQ** (the batch payroll listing generator,
   including the PDF/e-mail path of the Additional Feature flag) so the
   end-to-end behaviour is known.
2. **Enforce the full range authorization** (every Id in the range against
   the user's authorized list, or pass the authorized Id list to the job)
   and **pass the user identity to the batch job** for server-side scoping
   and audit.
3. **Replace the shared date utilities** (DAT508, DAT507, SGM525, DAT506)
   and the SGM670 e-mail check with native platform services.
4. **Fix message 09 text** and stage the SFRUAL, SFCMST and SFLPRD file
   definitions.
5. **Pre-check the teacher filter** when a Teacher# is entered, or remove
   the assumption that the generic existence check covers it.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SFC703CL_LicenseeSatellite_Tch_Payroll_Lst\SFC703FM.DSPF*
