# Lic/Sat Exam Application Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

User stories for the "Lic/Sat Exam Application Listing" module (menu S692),
program SFC802 with controller SFC802CL. Every story is traceable to the
staged source listed in the metadata below.

## Metadata

| Item | Value |
|---|---|
| Module | S692 -- Lic/Sat Exam Application Listing |
| Primary Program | SFC802 (selection screen, RPG) |
| Controller | SFC802CL (CL) |
| Menu | Lic/Sat Exam Application Listing |
| Access Level | No in-program access check (no SGM580/GETUSR call in the controller); menu and IBM i object authority plus the in-program school authorisation check |
| Source Files | SFC802CL.CLP (53 lines), SFC802.RPG (282 lines), SFC802FM.DSPF (89 lines) |
| Batch report program | SFC803 (named by SBMJOB; source not staged) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Opening the selection screen | US-001 |
| Epic 2: Choosing the selection criteria | US-002, US-003, US-004 |
| Epic 3: Validation and authorisation | US-005, US-006, US-007 |
| Epic 4: Sorting order and accepting | US-008, US-009, US-010 |
| Epic 5: Report job feedback | US-011 |

## How to Access This Module

Select "Lic/Sat Exam Application Listing" from the menu. The controller
calls the selection screen. The screen shows the exam centre, examination
period (YYYYMM) and examination code fields, the description fields filled
by the search helpers, and a single-choice sorting order group. Cmd 01 =
Return, Cmd 02 = Srch Exam Centre, Cmd 03 = Srch Exam Code, Cmd 07 = Accept.

## Epic 1: Opening the selection screen

### US-001 | See the selection screen with date and user header

As a user preparing a licensee/satellite exam application listing, I want to
see the selection screen with the current date and time and the standard
system screen header, so that I know where I am and can start entering
criteria.

Acceptance criteria:
- The screen opens with the title lines from the system control record and
  the screen name, and the current date with century and time of day at the
  top right. (SFC802.RPG: CHAIN MENUCTL key 1; CALL DATE10; TIME.)
- The exam centre, examination period and examination code fields start
  empty, and the sorting order group shows no option marked. (SFC802FM.DSPF
  record SCRN1.)
- The command key legend shows Cmd 01 = Return, Cmd 02 = Srch Exam Centre,
  Cmd 03 = Srch Exam Code, Cmd 07 = Accept. (SFC802FM.DSPF literals.)
- The program resolves my internal user number from the menu profile file at
  start. (SFC802.RPG: CHAIN MENUPRF by user profile.)

## Epic 2: Choosing the selection criteria

### US-002 | Pick the exam centre by search

As a user, I want to pick the exam centre through the Franchise School
Search, so that I do not have to remember centre numbers.

Acceptance criteria:
- Pressing Cmd 02 opens the Franchise School Search; choosing a school puts
  its centre number in the exam centre field. (SFC802.RPG: CALL SFC667.)
- Aborting the search leaves the screen with a blank centre description and
  no error. (SFC802.RPG: zero-centre branch.)
- A centre the search returns is verified against the exam centre master
  before the screen re-displays; an unknown centre is stopped with
  "Exam centre does not exist, please check." (SFC802.RPG: CHAIN SFCMST;
  note the staged branch inversion, see Known Gaps.)

### US-003 | Pick the examination code by search

As a user, I want to pick the examination code through the exam code search,
so that I can see the examination description next to the code.

Acceptance criteria:
- Pressing Cmd 03 opens the exam code search; choosing an exam code puts the
  code in the examination code field. (SFC802.RPG: CALL SXM505.)
- Aborting the search clears the examination description and re-displays the
  screen without error. (SFC802.RPG: blank-code branch.)
- A chosen code is looked up in the exam code master and its internal exam
  number and description are used for the listing. (SFC802.RPG: CHAIN
  SGMEXML1; note the staged branch inversion, see Known Gaps.)

### US-004 | Enter the examination period

As a user, I want to enter the examination period as a year/month, so that
the listing is scoped to one exam cycle.

Acceptance criteria:
- The period field accepts a 6-digit year/month and shows a ( YYYYMM ) hint
  beside it. (SFC802FM.DSPF: period field, literal.)
- A valid period builds the first day of the month, which is date-checked
  before accept is allowed to pass. (SFC802.RPG: first-of-month build,
  CALL DAT507, CALL SGM525.)

## Epic 3: Validation and authorisation

### US-005 | Be stopped when a selection is missing or invalid

As a user, I want a clear on-screen message when something I need is missing
or wrong, so that I do not submit a bad listing request.

Acceptance criteria:
- No exam centre: "Exam centre must not be blank." and the centre field is
  locked. (message 01, indicator 21)
- No examination period: "Exan period must not be blank." (sic) and the
  period field is locked. (message 04, indicator 22)
- Not a valid year/month: "Invalid date keyed in." and the period field is
  locked. (message 06, indicator 22)
- No examination code: "Examination Code must not be blank." and the code
  field is locked. (message 07, indicator 23)
- Code not in the exam code master: "Examination Code not found, please
  check." and the code field is locked. (message 08, indicator 23)
- Each failure re-displays the screen with my other entries still there.
  (GOTO START pattern)

### US-006 | Be stopped when the school is not mine to report on

As a user, I want to be able to list applications only for schools I am
authorised for, so that I do not pull other schools' candidate data.

Acceptance criteria:
- The program checks the licensee user access list for a row pairing my
  internal user number with the chosen centre. (SFC802.RPG: CHAIN SFRUAL by
  key list user number + centre.)
- When the check fails I get "You are not authorised to access this school."
  and the centre field is locked. (message 03, indicator 21)
- Note: in the staged source this gate's branches are inverted (see Known
  Gaps); the effective live behaviour is Unable to determine from source
  code.

### US-007 | Be told when no candidate applications exist

As a user, I want to know when the chosen centre and period have no exam
applications, so that I do not submit a listing that will print nothing.

Acceptance criteria:
- The program checks the exam application register for at least one
  application under the centre/period key. (SFC802.RPG: SETLL/READE
  SXMEAPL2 by centre/period key list.)
- With none present I get "No candidate found for this period." and the
  period field is locked. (message 05, indicator 22)
- Note: in the staged source this check's found/not-found handling is
  inverted (see Known Gaps); the effective live behaviour is Unable to
  determine from source code.

## Epic 4: Sorting order and accepting

### US-008 | Choose the report sorting order

As a user, I want to choose how the listing is sorted, so that I can find
candidates the way I need them.

Acceptance criteria:
- Exactly one of the three options can be active: By Teaching Teacher#, By
  Examination Grade, By Exam Application#. (SFC802FM.DSPF radio group,
  indicators 24/25/26.)
- Marking none, two, or all three gives "Please select one Report Sorting
  Order only." with the offending option line(s) highlighted. (message 09.)
- The chosen option is carried to the report job as sort code 1 (teacher
  number), 2 (examination grade) or 3 (application number). (SFC802.RPG:
  SEL set to '1'/'2'/'3'.)

### US-009 | Submit the listing as a background report job

As a user, I want the listing to run as a background job after I confirm, so
that the screen is not tied up while the report is built.

Acceptance criteria:
- Submission happens only when all validations pass and the accept key
  (Cmd 07 / Enter) is pressed. (SFC802.RPG accept gate.)
- The controller resolves the report job queue from system option 8228
  through the shared options utility and submits "CALL SFC803" with the
  centre, period, examination code and sorting code. (SFC802CL.CLP: CALL
  MENU16, SBMJOB.)
- The selection values are converted to character form before submission.
  (SFC802CL.CLP CHGVAR conversions.)

### US-010 | Cancel without submitting

As a user, I want to leave the screen without submitting a report, so that I
can abandon a request that is no longer needed.

Acceptance criteria:
- Pressing Cmd 01 (F1) at any time returns to the menu; no job is submitted
  and no message is raised. (SFC802.RPG: return key 'KA'; SFC802CL.CLP:
  KEY1 'KA' end branch.)

## Epic 5: Report job feedback

### US-011 | See the status of the submitted report job

As a user, I want confirmation of what happened to my report job, so that I
know it was accepted and where to find the output.

Acceptance criteria:
- Immediately after submission the controller displays the job status message
  for job name SFC803JQ via the shared job status utility. (SFC802CL.CLP:
  CALL MSGJOBQ PARM('SFC803JQ').)

## Known Gaps and Business Risks

- The staged SFC802.RPG has its found/not-found handlers swapped in every
  master-file check (centre master, exam code master, school access list,
  application register, menu profile). The intended rules are documented
  above; whether the live program behaves as staged or as intended: Unable
  to determine from source code.
- The report program SFC803, the exam code search SXM505 and the DDS for
  SFCMST / SGMEXML1 / SXMEAPL2 / SFRUAL are not staged; anything depending
  on them (report layout, search behaviour, field-level master detail) is
  Unable to determine from source code.
- No in-program access check in the controller (family deviation); see the
  Business Rules Wiki section 9.

## Considerations for Modernisation

- One-screen selection with a single "validate and submit" action instead of
  the GOTO/TAG loop; structured validation returning all failures at once.
- Standard access check in the controller and a shared batch submission
  utility (queue option, SBMJOB, status message) instead of per-module
  hard-coding.
- Online status for the report job instead of a one-shot message.
